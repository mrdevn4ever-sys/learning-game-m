import CoreDomain

/// Lokale Übung. Eine Wortwahl belegt weder Entziffern noch Hörverstehen
/// oder Aussprache. Auch VoiceOver kann den Lesetext zugänglich machen.
public struct Leseprobe: Sendable {
    public enum Aufgabe: String, CaseIterable, Sendable {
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
                return "Sag die Wörter leise mit. \(text). \(frage) \(wörter.joined(separator: ". "))."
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
        case tipp, vorlesenAngefordert, rückmeldung
    }

    public struct Abgabe: Sendable {
        public let aufgabe: Aufgabe
        public let wort: String
        public let hilfen: Set<Hilfe>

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

    public private(set) var aufgabe: Aufgabe? = .maus
    public private(set) var auswahl: String?
    public private(set) var hilfen: Set<Hilfe> = []
    public private(set) var abgaben: [Abgabe] = []
    public private(set) var abgabe: Abgabe?

    public init() {}

    public var passt: Truth { abgabe?.passt ?? .unknown }
    public var darfPrüfen: Bool { auswahl != nil && abgabe == nil }

    public mutating func wähle(_ wort: String) {
        guard abgabe == nil, aufgabe?.wörter.contains(wort) == true else { return }
        auswahl = auswahl == wort ? nil : wort
    }

    public mutating func zeigeTipp() {
        guard aufgabe != nil, abgabe == nil else { return }
        hilfen.insert(.tipp)
    }

    public mutating func lesetextAnfordern() -> String? {
        guard let aufgabe, !aufgabe.anlaut, abgabe == nil else { return nil }
        hilfen.insert(.vorlesenAngefordert)
        return aufgabe.text
    }

    public mutating func prüfe() {
        guard let aufgabe, let auswahl, darfPrüfen else { return }
        let antwort = Abgabe(aufgabe: aufgabe, wort: auswahl, hilfen: hilfen)
        abgaben.append(antwort)
        abgabe = antwort
    }

    public mutating func erneut() {
        guard passt == .no else { return }
        // Rückmeldungen können Hinweise enthalten. Ein neuer Anlauf ist kein Erstversuch.
        hilfen.insert(.rückmeldung)
        auswahl = nil
        abgabe = nil
    }

    public mutating func weiter() {
        guard let aufgabe, let index = Aufgabe.allCases.firstIndex(of: aufgabe) else { return }
        self.aufgabe = Aufgabe.allCases.dropFirst(index + 1).first
        hilfen.removeAll()
        auswahl = nil
        abgabe = nil
    }
}
