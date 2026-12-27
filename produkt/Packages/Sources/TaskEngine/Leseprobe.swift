import CoreDomain
import Foundation

/// Lokale Übung. Eine Wortwahl belegt weder Entziffern noch Hörverstehen
/// oder Aussprache. Auch VoiceOver kann den Lesetext zugänglich machen.
public struct Leseprobe: Sendable, Equatable {
    public enum Aufgabe: String, CaseIterable, Sendable, Codable {
        case maus, schiff, reise, picknick

        public var anlaut: Bool { self == .maus || self == .schiff }

        public var text: String {
            switch self {
            case .maus: "Maus"
            case .schiff: "Schiff"
            case .reise: "Lina fährt im Zug. Sami fährt im Bus. Vera fährt im Boot."
            case .picknick: "Ali packt den Apfel ein. Noa trägt das Brot. Mia nimmt die Nüsse mit."
            }
        }

        public var frage: String {
            switch self {
            case .maus, .schiff: "Welches Wort klingt am Anfang gleich?"
            case .reise: "Wer fährt im Boot?"
            case .picknick: "Wer trägt das Brot?"
            }
        }

        public var wörter: [String] {
            switch self {
            case .maus: ["Haus", "Mond", "Fisch"]
            case .schiff: ["Schuh", "Sonne", "Fisch"]
            case .reise: ["Sami", "Lina", "Vera"]
            case .picknick: ["Mia", "Noa", "Ali"]
            }
        }

        /// Wiederholbarer Auftrag. Der Lesetext hat eine eigene, bewusste Vorleseaktion.
        public var auftrag: String {
            if anlaut {
                return "Sag das Wort leise mit. \(text). \(frage)"
            }
            return "Lies den Text. \(frage) Wähle einen Namen."
        }

        public var tipp: String {
            switch self {
            case .maus: "Zieh den ersten Laut von Maus in die Länge. Deine Lippen bleiben zuerst zusammen."
            case .schiff: "Sag Schiff ganz langsam. Hör auf den ersten Laut. Drei Buchstaben gehören hier zusammen."
            case .reise: "Suche das Wort «Boot». Schau an den Anfang dieses Satzes."
            case .picknick: "Suche das Wort «Brot». Lies den ganzen Satz noch einmal."
            }
        }

        fileprivate var lösung: String {
            switch self {
            case .maus: "Mond"
            case .schiff: "Schuh"
            case .reise: "Vera"
            case .picknick: "Noa"
            }
        }

        fileprivate var grund: String {
            switch self {
            case .maus: "Maus und Mond beginnen beide mit dem Laut, den wir mit M schreiben."
            case .schiff: "Schiff und Schuh beginnen mit demselben Laut. Wir schreiben dafür Sch."
            case .reise: "Im letzten Satz steht «Vera fährt im Boot.»"
            case .picknick: "Im zweiten Satz steht «Noa trägt das Brot.»"
            }
        }
    }

    public enum Hilfe: Hashable, Sendable {
        case tipp, vorlesenAngefordert, rückmeldung, auftragAngefordert, auswahlAngefordert
    }

    public enum Ton: String, CaseIterable, Codable, Sendable {
        case auftrag, lesetext, auswahl

        public var titel: String {
            switch self {
            case .auftrag: "Auftrag"
            case .lesetext: "Lesetext"
            case .auswahl: "Antwortmöglichkeiten"
            }
        }
        fileprivate var merkmal: Hilfe {
            switch self {
            case .auftrag: .auftragAngefordert
            case .lesetext: .vorlesenAngefordert
            case .auswahl: .auswahlAngefordert
            }
        }
    }

    public struct Abgabe: Sendable, Equatable {
        public let aufgabe: Aufgabe
        public let wort: String
        public let hilfen: Set<Hilfe>
        public let gestarteteTöne: Set<Ton>

        /// Nur die Bestätigung des Players. Zuhören, selbstständiges Lesen
        /// und die Nutzung anderer Bedienungshilfen sind nicht beobachtbar.
        public var zugang: String {
            let teile = Ton.allCases.compactMap { ton -> String? in
                guard hilfen.contains(ton.merkmal) else { return nil }
                return ton.titel + (gestarteteTöne.contains(ton)
                    ? " – Ton gestartet" : " – angefordert, Start offen")
            }
            let art = teile.isEmpty ? "Kein getrennter Vorlesewunsch vermerkt." : teile.joined(separator: ". ") + "."
            return art + " Die Wortwahl zeigt nicht, was du selbst gelesen oder gehört hast."
        }

        public var passt: Truth {
            ClaimRule(
                id: "leseprobe.\(aufgabe.rawValue).wortwahl.v1",
                required: [wort == aufgabe.lösung ? .yes : .no]
            ).decision
        }

        public var rückmeldung: String {
            if passt == .yes { return "«\(wort)» passt. \(aufgabe.grund)" }
            if aufgabe == .maus && wort == "Haus" {
                return "Haus und Maus klingen am Ende gleich. Vergleiche den Anfang."
            }
            if aufgabe == .schiff && wort == "Fisch" {
                return "Bei Fisch hörst du den gesuchten Laut am Ende. Wo hörst du ihn am Anfang?"
            }
            if aufgabe.anlaut {
                return "«\(wort)» beginnt anders als «\(aufgabe.text)». Sag beide Wörter langsam."
            }
            return "Der Satz mit «\(wort)» passt noch nicht. \(aufgabe.tipp)"
        }
    }

    // Lokale Aktionen einer einzelnen Runde. Keine gespeicherte Bewertung
    // wird als Beleg übernommen. Jede Antwort entsteht beim Abspielen neu.
    fileprivate enum Aktion: Codable, Equatable, Sendable {
        case wahl(String), tipp, vorlesen, prüfen, erneut, weiter
        case auftragHören, auswahlHören, tonstart(Ton)
    }

    fileprivate struct Schritt: Codable, Equatable, Sendable {
        let karte: Aufgabe
        let aktion: Aktion
    }

    fileprivate private(set) var schritte: [Schritt] = []
    public private(set) var aufgabe: Aufgabe? = .maus
    public private(set) var auswahl: String?
    public private(set) var hilfen: Set<Hilfe> = []
    public private(set) var gestarteteTöne: Set<Ton> = []
    public private(set) var abgaben: [Abgabe] = []
    public private(set) var abgabe: Abgabe?

    public init() {}

    public var passt: Truth { abgabe?.passt ?? .unknown }
    public var darfPrüfen: Bool { auswahl != nil && abgabe == nil }

    public mutating func wähle(_ wort: String) {
        guard let aufgabe, abgabe == nil, aufgabe.wörter.contains(wort) else { return }
        schritte.append(.init(karte: aufgabe, aktion: .wahl(wort)))
        auswahl = auswahl == wort ? nil : wort
    }

    public mutating func zeigeTipp() {
        guard let aufgabe, abgabe == nil, hilfen.insert(.tipp).inserted else { return }
        schritte.append(.init(karte: aufgabe, aktion: .tipp))
    }

    public mutating func lesetextAnfordern() -> String? {
        anfordern(.lesetext)
    }

    public mutating func anfordern(_ ton: Ton) -> String? {
        guard let aufgabe, abgabe == nil else { return nil }
        let text: String
        let aktion: Aktion
        switch ton {
        case .auftrag:
            text = aufgabe.auftrag
            aktion = .auftragHören
        case .lesetext:
            guard !aufgabe.anlaut else { return nil }
            text = aufgabe.text
            aktion = .vorlesen
        case .auswahl:
            text = aufgabe.wörter.joined(separator: ". ") + "."
            aktion = .auswahlHören
        }
        if hilfen.insert(ton.merkmal).inserted {
            schritte.append(.init(karte: aufgabe, aktion: aktion))
        }
        return text
    }

    public mutating func wiedergabestart(_ ton: Ton, karte: Aufgabe) {
        guard aufgabe == karte, abgabe == nil, hilfen.contains(ton.merkmal),
              gestarteteTöne.insert(ton).inserted else { return }
        schritte.append(.init(karte: karte, aktion: .tonstart(ton)))
    }

    public mutating func prüfe() {
        guard let aufgabe, let auswahl, darfPrüfen else { return }
        schritte.append(.init(karte: aufgabe, aktion: .prüfen))
        let antwort = Abgabe(aufgabe: aufgabe, wort: auswahl, hilfen: hilfen, gestarteteTöne: gestarteteTöne)
        abgaben.append(antwort)
        abgabe = antwort
    }

    public mutating func erneut() {
        guard let aufgabe, passt == .no else { return }
        schritte.append(.init(karte: aufgabe, aktion: .erneut))
        // Rückmeldungen können Hinweise enthalten. Ein neuer Anlauf ist kein Erstversuch.
        hilfen.insert(.rückmeldung)
        auswahl = nil
        abgabe = nil
    }

    public mutating func weiter() {
        guard let aufgabe, let index = Aufgabe.allCases.firstIndex(of: aufgabe) else { return }
        schritte.append(.init(karte: aufgabe, aktion: .weiter))
        self.aufgabe = Aufgabe.allCases.dropFirst(index + 1).first
        hilfen.removeAll()
        gestarteteTöne.removeAll()
        auswahl = nil
        abgabe = nil
    }
}

/// Ein lokaler Spielstand je Profil. Die Prüfsumme erkennt beschädigte
/// Bytes. Sie ist kein Nachweis für die Urheberschaft einer Handlung.
@MainActor
public struct Lesespeicher {
    public enum Fehler: Error { case profil, beschädigt, geändert }

    private struct Inhalt: Codable {
        let version: String
        let profil: String
        let schritte: [Leseprobe.Schritt]
    }

    private struct Datei: Codable {
        let inhalt: Data
        let prüfsumme: String
    }

    private let version = "leseprobe-wortwahl-v1"
    private let profil: String
    private let ordner: URL
    private let datei: URL
    private let sitzung: Heftsitzung
    private let prüfsumme: (Data) -> String

    public init(basis: URL, profileID: String, prüfsumme: @escaping (Data) -> String) throws {
        guard (1...64).contains(profileID.utf8.count),
              profileID.allSatisfy({ "abcdefghijklmnopqrstuvwxyz0123456789-_".contains($0) })
        else { throw Fehler.profil }
        profil = profileID
        ordner = basis.appendingPathComponent("Leseprobe", isDirectory: true)
        datei = ordner.appendingPathComponent(profileID + ".json")
        sitzung = Heftsitzung(basis: basis, profil: profileID, datei: datei)
        self.prüfsumme = prüfsumme
    }

    private func daten() throws -> Data? {
        do { return try Data(contentsOf: datei) }
        catch CocoaError.fileReadNoSuchFile { return nil }
    }

    private func kodieren(_ heft: Leseprobe) throws -> Data {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        let inhalt = try encoder.encode(Inhalt(version: version, profil: profil, schritte: heft.schritte))
        return try encoder.encode(Datei(inhalt: inhalt, prüfsumme: prüfsumme(inhalt)))
    }

    public func laden() throws -> Leseprobe {
        try sitzung.prüfen()
        guard let roh = try daten() else { return Leseprobe() }
        let decoder = JSONDecoder()
        guard let hülle = try? decoder.decode(Datei.self, from: roh),
              prüfsumme(hülle.inhalt) == hülle.prüfsumme,
              let stand = try? decoder.decode(Inhalt.self, from: hülle.inhalt),
              stand.version == version, stand.profil == profil, !stand.schritte.isEmpty
        else { throw Fehler.beschädigt }

        var heft = Leseprobe()
        for schritt in stand.schritte {
            guard heft.aufgabe == schritt.karte else { throw Fehler.beschädigt }
            switch schritt.aktion {
            case .wahl(let wort): heft.wähle(wort)
            case .tipp: heft.zeigeTipp()
            case .vorlesen: _ = heft.lesetextAnfordern()
            case .auftragHören: _ = heft.anfordern(.auftrag)
            case .auswahlHören: _ = heft.anfordern(.auswahl)
            case .tonstart(let ton): heft.wiedergabestart(ton, karte: schritt.karte)
            case .prüfen: heft.prüfe()
            case .erneut: heft.erneut()
            case .weiter: heft.weiter()
            }
        }
        // Auch wirkungslose Aktionen, unbekannte Felder und Duplikate ablehnen.
        guard try kodieren(heft) == roh else { throw Fehler.beschädigt }
        return heft
    }

    public func speichern(_ neu: Leseprobe, nach alt: Leseprobe) throws {
        guard !neu.schritte.isEmpty, neu.schritte.starts(with: alt.schritte) else { throw Fehler.geändert }
        let erwartet = try alt.schritte.isEmpty ? nil : kodieren(alt)
        let roh = try kodieren(neu)
        try sitzung.ändern(beiKonflikt: Fehler.geändert) {
            guard try daten() == erwartet else { throw Fehler.geändert }
            var ziel = ordner
            try FileManager.default.createDirectory(at: ziel, withIntermediateDirectories: true)
            #if os(iOS)
            var werte = URLResourceValues()
            werte.isExcludedFromBackup = true
            try ziel.setResourceValues(werte)
            #endif
            try roh.write(to: datei, options: [.atomic, .completeFileProtection])
        }
    }

    /// Nur nach Rückfrage aufrufen. nil bezeichnet einen nicht lesbaren Stand.
    public func löschen(_ erwartet: Leseprobe?) throws {
        let vergleich = try daten()
        if let erwartet {
            guard try laden() == erwartet else { throw Fehler.geändert }
        } else {
            do {
                _ = try laden()
                throw Fehler.geändert
            } catch Fehler.beschädigt { }
        }
        try sitzung.ändern(beiKonflikt: Fehler.geändert, entwerten: true) {
            guard try daten() == vergleich else { throw Fehler.geändert }
            if vergleich != nil { try FileManager.default.removeItem(at: datei) }
        }
    }
}
