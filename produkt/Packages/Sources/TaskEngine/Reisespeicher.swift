import Foundation

/// Ein Journal pro lokalem Bildprofil. Die Prüfsumme erkennt beschädigte
/// Bytes. Nur eine zulässige Folge von Eingaben erzeugt einen Spielstand.
public struct Reisespeicher: Sendable {
    public enum Fehler: Error, Equatable { case profil, beschädigt, geändert }

    private struct Hülle: Codable {
        let daten: Data
        let summe: String
    }

    private struct Inhalt: Codable {
        let profil: String
        let version: String
        let schritte: [Lernreise.Schritt]
    }

    private let profil: String
    private let datei: URL
    private let prüfsumme: @Sendable (Data) -> String
    private let version = "lernreise-v1"
    private let sitzung: Heftsitzung

    public init(basis: URL, profileID: String, prüfsumme: @escaping @Sendable (Data) -> String) throws {
        guard ["original", "hase", "vogel"].contains(profileID) else { throw Fehler.profil }
        profil = profileID
        let ziel = basis.appendingPathComponent("Lernreise", isDirectory: true)
            .appendingPathComponent(profileID + ".json")
        datei = ziel
        sitzung = Heftsitzung(basis: basis, profil: profileID, datei: ziel)
        self.prüfsumme = prüfsumme
    }

    private func bytes() throws -> Data? {
        do { return try Data(contentsOf: datei) }
        catch CocoaError.fileReadNoSuchFile { return nil }
    }

    private func kodieren(_ heft: Lernreise) throws -> Data? {
        guard !heft.schritte.isEmpty else { return nil }
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        let daten = try encoder.encode(Inhalt(profil: profil, version: version, schritte: heft.schritte))
        return try encoder.encode(Hülle(daten: daten, summe: prüfsumme(daten)))
    }

    public enum Schutz: Equatable, Sendable {
        case anderesProfil, andereFassung, beschädigt
    }

    // Der Kopf lässt sich auch bei unbekannten neuen Schritten lesen.
    private struct Kopf: Decodable { let profil: String }

    static func profilkennung(in roh: Data) -> String? {
        let decoder = JSONDecoder()
        guard let hülle = try? decoder.decode(Hülle.self, from: roh) else { return nil }
        return (try? decoder.decode(Kopf.self, from: hülle.daten))?.profil
    }

    /// Eine nicht verstandene Fassung kann intakt sein. Sie darf im
    /// Reisebuch ebenso wenig zurückgesetzt werden wie ein fremdes Heft.
    private func schutz(_ roh: Data) -> Schutz {
        guard let hülle = try? JSONDecoder().decode(Hülle.self, from: roh) else {
            return (try? JSONSerialization.jsonObject(with: roh)) == nil ? .beschädigt : .andereFassung
        }
        if let kennung = Self.profilkennung(in: roh), kennung != profil { return .anderesProfil }
        return hülle.summe == prüfsumme(hülle.daten) ? .andereFassung : .beschädigt
    }

    /// Nur der Speicher darf auf die beim Laden abgelehnten Bytes zugreifen.
    /// Sie werden weder in den Bericht übernommen noch zusätzlich abgelegt.
    public struct Schaden: Sendable {
        public let schutz: Schutz
        fileprivate let datei: URL
        fileprivate let roh: Data
        fileprivate let sitzung: Heftsitzung
    }

    public enum Lesestand: Sendable {
        case bereit(Lernreise)
        case beschädigt(Schaden)
    }

    public func laden() throws -> Lernreise {
        switch try lesen() {
        case .bereit(let heft): return heft
        case .beschädigt: throw Fehler.beschädigt
        }
    }

    fileprivate func lesen() throws -> Lesestand {
        try sitzung.prüfen()
        guard let roh = try bytes() else { return .bereit(Lernreise()) }
        return try stand(roh)
    }

    private func stand(_ roh: Data, abbrechbar: Bool = false) throws -> Lesestand {
        do { return .bereit(try dekodieren(roh, abbrechbar: abbrechbar)) }
        catch Fehler.beschädigt {
            return .beschädigt(Schaden(schutz: schutz(roh), datei: datei, roh: roh, sitzung: sitzung))
        }
    }

    /// Für den Einstieg nur das gerade gewählte Profil lesen. Die Freigabe
    /// zum Lesen des Reisebuchs gilt für genau eine Lesezeichenrevision.
    /// Der lange Wiederaufbau bleibt ausserhalb der Schreibsperre.
    fileprivate func öffnen(in basis: URL, für figur: Bildprofil,
                             freigabe: Buchfreigabe.Sitzung?) throws -> Lesestand {
        func prüfen() throws {
            try Task.checkCancellation()
            let zeichen = try Reisezeichen.laden(in: basis)
            guard zeichen.profil == figur, zeichen.löschauftrag == nil,
                  figur.rawValue == profil else { throw Fehler.geändert }
            if let freigabe {
                guard freigabe.gültig(für: figur), freigabe.stand == zeichen else { throw Fehler.geändert }
            }
        }
        try prüfen()
        let roh = try bytes()
        try Task.checkCancellation()
        let ergebnis: Lesestand
        if let roh { ergebnis = try stand(roh, abbrechbar: true) }
        else { ergebnis = .bereit(Lernreise()) }
        try Task.checkCancellation()
        // Auch eine Löschung eines schon leeren Hefts ändert die Sitzung.
        try sitzung.ändern(beiKonflikt: Fehler.geändert) {
            guard try bytes() == roh else { throw Fehler.geändert }
            try prüfen()
        }
        return ergebnis
    }

    private func dekodieren(_ roh: Data, abbrechbar: Bool = false) throws -> Lernreise {
        let decoder = JSONDecoder()
        guard let hülle = try? decoder.decode(Hülle.self, from: roh),
              hülle.summe == prüfsumme(hülle.daten),
              let daten = try? decoder.decode(Inhalt.self, from: hülle.daten),
              daten.profil == profil, daten.version == version else { throw Fehler.beschädigt }
        var buch = Lernreise()
        for schritt in daten.schritte {
            if abbrechbar { try Task.checkCancellation() }
            guard buch.runde?.karte?.id == schritt.karte,
                  buch.anwenden(schritt.aktion, zeit: schritt.zeit) else { throw Fehler.beschädigt }
        }
        guard try kodieren(buch) == roh else { throw Fehler.beschädigt }
        return buch
    }

    public func speichern(_ neu: Lernreise, nach alt: Lernreise) throws {
        guard neu.schritte.count == alt.schritte.count + 1, neu.schritte.starts(with: alt.schritte),
              let roh = try kodieren(neu) else { throw Fehler.geändert }
        let erwartet = try kodieren(alt)
        try sitzung.ändern(beiKonflikt: Fehler.geändert) {
            guard try bytes() == erwartet else { throw Fehler.geändert }
            var ordner = datei.deletingLastPathComponent()
            try FileManager.default.createDirectory(at: ordner, withIntermediateDirectories: true)
            #if os(iOS)
            var flags = URLResourceValues()
            flags.isExcludedFromBackup = true
            try ordner.setResourceValues(flags)
            #endif
            try roh.write(to: datei, options: [.atomic, .completeFileProtection])
        }
    }

    /// Auch zwei identisch aufgebaute Journale gehören nach einem
    /// Zurücksetzen zu verschiedenen Sitzungen. Vor und nach dem Replay prüfen.
    fileprivate func bericht(_ erwartet: Lernreise, auftrag: Buchauftrag? = nil) throws -> String {
        let vergleich = try kodieren(erwartet)
        func prüfen(abschluss: Bool) throws {
            try sitzung.ändern(beiKonflikt: Fehler.geändert) {
                if let auftrag { try sitzung.abgleichen(auftrag) }
                guard try bytes() == vergleich else { throw Fehler.geändert }
                if abschluss, let auftrag {
                    try auftrag.einmal(für: profil, zweck: auftrag.zweck) {}
                }
            }
        }
        try prüfen(abschluss: false)
        let tatsächlich = try laden()
        guard tatsächlich == erwartet else { throw Fehler.geändert }
        let ausgabe: String
        if let auftrag {
            guard case .export(let teile) = auftrag.zweck,
                  let wert = tatsächlich.bericht(teile: teile) else { throw Fehler.geändert }
            ausgabe = wert
        } else {
            ausgabe = tatsächlich.bericht()
        }
        try prüfen(abschluss: true)
        return ausgabe
    }

    fileprivate func entfernen(_ erwartet: Lesestand, auftrag: Buchauftrag) throws {
        let vergleich: Data?
        let zweck: Buchauftrag.Zweck
        let ursprung: Heftsitzung
        switch erwartet {
        case .bereit(let heft):
            vergleich = try kodieren(heft)
            zweck = .zurücksetzen
            ursprung = sitzung
        case .beschädigt(let schaden):
            guard schaden.schutz == .beschädigt, schaden.datei == datei else { throw Fehler.geändert }
            vergleich = schaden.roh
            zweck = .beschädigt
            ursprung = schaden.sitzung
        }
        try ursprung.ändern(beiKonflikt: Fehler.geändert, entwerten: true) {
            try ursprung.abgleichen(auftrag)
            guard try bytes() == vergleich else { throw Fehler.geändert }
            try auftrag.einmal(für: profil, zweck: zweck) {
                if vergleich != nil { try FileManager.default.removeItem(at: datei) }
            }
        }
    }

    /// Die aufrufende Ansicht verlangt eine Bestätigung. Bei Konflikten
    /// bleibt ein neuerer Stand erhalten. nil gilt nur für einen erkannten Schaden.
    public func löschen(_ erwartet: Lernreise?) throws {
        let vergleich: Data?
        if let erwartet {
            vergleich = try kodieren(erwartet)
        } else {
            guard case .beschädigt(let schaden) = try lesen(),
                  schaden.schutz == .beschädigt else { throw Fehler.geändert }
            vergleich = schaden.roh
        }
        try sitzung.ändern(beiKonflikt: Fehler.geändert, entwerten: true) {
            guard try bytes() == vergleich else { throw Fehler.geändert }
            if vergleich != nil { try FileManager.default.removeItem(at: datei) }
        }
    }
}

/// Eine gemeinsame Warteschlange für alle Fenster. Datei, Journal und
/// Prüfsumme werden ausserhalb der Oberfläche gelesen und neu berechnet.
public actor Reiseablage {
    public static let gemeinsam = Reiseablage()
    var hausgenerationen = [URL: UUID]()
    private init() {}

    /// Der bereits beim Heftstart geprüfte Ordner wird weiterverwendet.
    /// Kein zweites Auflösen von Testoptionen und Ordnern in der Oberfläche.
    public func öffnen(in basis: URL, für figur: Bildprofil, freigabe: Buchfreigabe.Sitzung?,
                       prüfsumme: @escaping @Sendable (Data) -> String) throws
        -> (ort: Reisespeicher, stand: Reisespeicher.Lesestand) {
        try Task.checkCancellation()
        let ort = try Reisespeicher(basis: basis, profileID: figur.rawValue, prüfsumme: prüfsumme)
        return (ort, try ort.öffnen(in: basis, für: figur, freigabe: freigabe))
    }

    public func laden(_ ort: Reisespeicher) throws -> Lernreise { try ort.laden() }

    public func sichern(_ ort: Reisespeicher, neu: Lernreise, nach alt: Lernreise) throws {
        try ort.speichern(neu, nach: alt)
    }

    /// Einen gelöschten oder in einem anderen Fenster geänderten Stand nie
    /// über den noch sichtbaren alten Bericht weitergeben.
    public func bericht(_ ort: Reisespeicher, erwartet: Lernreise) throws -> String {
        try ort.bericht(erwartet)
    }

    public func lesen(_ ort: Reisespeicher) throws -> Reisespeicher.Lesestand {
        try ort.lesen()
    }

    public func ausgeben(_ ort: Reisespeicher, erwartet: Lernreise, auftrag: Buchauftrag) throws -> String {
        defer { auftrag.abbrechen() }
        return try ort.bericht(erwartet, auftrag: auftrag)
    }

    public func entfernen(_ ort: Reisespeicher, erwartet: Reisespeicher.Lesestand, auftrag: Buchauftrag) throws {
        defer { auftrag.abbrechen() }
        try ort.entfernen(erwartet, auftrag: auftrag)
    }

    public func löschen(_ ort: Reisespeicher, erwartet: Lernreise?) throws {
        try ort.löschen(erwartet)
    }
}
