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
    // Leeres Journal vor und nach einer Löschung hat denselben Dateiinhalt.
    // Diese nur im Prozess gültige Kennung trennt die beiden Schreibsitzungen.
    // Jede Abfrage und jede Änderung am privaten Wörterbuch hält denselben
    // NSLock. Nur die kopierte UUID wird nach aussen gegeben. Die eigentlichen
    // Speicheroperationen aller Fenster sind in Reiseablage serialisiert.
    private final class Sitzungen: @unchecked Sendable {
        private let sperre = NSLock()
        private var kennungen = [String: UUID]()

        func lesen(_ datei: URL) -> UUID? {
            let pfad = datei.standardizedFileURL.path
            return sperre.withLock { kennungen[pfad] }
        }

        func entwerten(_ datei: URL) {
            let pfad = datei.standardizedFileURL.path
            sperre.withLock { kennungen[pfad] = UUID() }
        }
    }

    private static let generationen = Sitzungen()
    private let generation: UUID?

    static func entwerten(_ datei: URL) {
        generationen.entwerten(datei)
    }

    private var gültig: Bool {
        Self.generationen.lesen(datei) == generation
    }

    public init(basis: URL, profileID: String, prüfsumme: @escaping @Sendable (Data) -> String) throws {
        guard ["original", "hase", "vogel"].contains(profileID) else { throw Fehler.profil }
        profil = profileID
        let ziel = basis.appendingPathComponent("Lernreise", isDirectory: true)
            .appendingPathComponent(profileID + ".json")
        datei = ziel
        generation = Self.generationen.lesen(ziel)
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

    public func laden() throws -> Lernreise {
        guard let roh = try bytes() else { return Lernreise() }
        let decoder = JSONDecoder()
        guard let hülle = try? decoder.decode(Hülle.self, from: roh),
              hülle.summe == prüfsumme(hülle.daten),
              let daten = try? decoder.decode(Inhalt.self, from: hülle.daten),
              daten.profil == profil, daten.version == version else { throw Fehler.beschädigt }
        var buch = Lernreise()
        for schritt in daten.schritte {
            guard buch.runde?.karte?.id == schritt.karte,
                  buch.anwenden(schritt.aktion, zeit: schritt.zeit) else { throw Fehler.beschädigt }
        }
        guard try kodieren(buch) == roh else { throw Fehler.beschädigt }
        return buch
    }

    public func speichern(_ neu: Lernreise, nach alt: Lernreise) throws {
        guard gültig, neu.schritte.count == alt.schritte.count + 1, neu.schritte.starts(with: alt.schritte),
              try bytes() == kodieren(alt), let roh = try kodieren(neu) else { throw Fehler.geändert }
        var ordner = datei.deletingLastPathComponent()
        try FileManager.default.createDirectory(at: ordner, withIntermediateDirectories: true)
        #if os(iOS)
        var flags = URLResourceValues()
        flags.isExcludedFromBackup = true
        try ordner.setResourceValues(flags)
        #endif
        try roh.write(to: datei, options: [.atomic, .completeFileProtection])
    }

    /// Die aufrufende Ansicht verlangt eine Bestätigung. Bei Konflikten
    /// bleibt ein neuerer Stand erhalten. nil gilt nur für unlesbare Inhalte.
    public func löschen(_ erwartet: Lernreise?) throws {
        guard gültig else { throw Fehler.geändert }
        if let erwartet {
            guard try bytes() == kodieren(erwartet) else { throw Fehler.geändert }
            if erwartet.schritte.isEmpty { Self.entwerten(datei); return }
        } else {
            do { _ = try laden(); throw Fehler.geändert }
            catch Fehler.beschädigt { }
        }
        try FileManager.default.removeItem(at: datei)
        Self.entwerten(datei)
    }
}

/// Eine gemeinsame Warteschlange für alle Fenster. Datei, Journal und
/// Prüfsumme werden ausserhalb der Oberfläche gelesen und neu berechnet.
public actor Reiseablage {
    public static let gemeinsam = Reiseablage()
    var hausgenerationen = [URL: UUID]()
    private init() {}

    public func laden(_ ort: Reisespeicher) throws -> Lernreise { try ort.laden() }

    public func sichern(_ ort: Reisespeicher, neu: Lernreise, nach alt: Lernreise) throws {
        try ort.speichern(neu, nach: alt)
    }

    /// Einen gelöschten oder in einem anderen Fenster geänderten Stand nie
    /// über den noch sichtbaren alten Bericht weitergeben.
    public func bericht(_ ort: Reisespeicher, erwartet: Lernreise) throws -> String {
        let aktuell = try ort.laden()
        guard aktuell == erwartet else { throw Reisespeicher.Fehler.geändert }
        return aktuell.bericht()
    }

    public func löschen(_ ort: Reisespeicher, erwartet: Lernreise?) throws {
        try ort.löschen(erwartet)
    }
}
