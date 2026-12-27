import Foundation

/// Zwei geschlossene, aufrecht geführte Quader im selben vereinfachten
/// Süsswassermodell. 1 Kubikzentimeter verdrängtes Wasser entspricht 1 g.
/// Ohne Aufsaugen, Kippen, Oberflächenspannung und Strömung.
public struct Wasserprobe: Sendable, Equatable {
    public enum Lage: String, CaseIterable, Sendable {
        case oben, mitte, unten

        public var titel: String {
            switch self {
            case .oben: "Schwimmt oben"
            case .mitte: "Schwebt im Wasser"
            case .unten: "Sinkt bis zum Boden"
            }
        }
    }

    public struct Paket: Equatable, Sendable {
        public let masse: Int
        public let raum: Int

        public init?(gramm: Int, kubikzentimeter: Int) {
            guard Wasserprobe.werte.contains(gramm), Wasserprobe.werte.contains(kubikzentimeter) else { return nil }
            masse = gramm
            raum = kubikzentimeter
        }
        fileprivate init(_ g: Int, _ v: Int) { masse = g; raum = v }

        public var lage: Lage { masse < raum ? .oben : (masse > raum ? .unten : .mitte) }

        /// Eingetauchtes Volumen an der gezeigten Endposition.
        public var unterWasser: Int { min(masse, raum) }
        public var sichtbar: Int { raum - unterWasser }
        public var daten: String { "\(masse) g · \(raum) cm³" }

        public var erklärung: String {
            switch lage {
            case .oben:
                "Das Paket kann mehr Wasser verdrängen, als es für sein Gewicht braucht. Schon \(masse) cm³ Wasser wiegen so viel wie das Paket. \(sichtbar) cm³ bleiben über Wasser."
            case .mitte:
                "Das Paket ist genauso schwer wie \(raum) cm³ Wasser. Ganz eingetaucht kann es in der Tiefe bleiben, in der wir es ruhig loslassen."
            case .unten:
                "Das Paket kann höchstens \(raum) cm³ Wasser verdrängen. Dieses Wasser ist leichter als das Paket. Das Paket sinkt."
            }
        }
    }

    public struct Vergleich: Equatable, Sendable {
        public let a, b: Paket
        public let ideeA, ideeB: Lage

        public var rückmeldung: String {
            switch (ideeA == a.lage, ideeB == b.lage) {
            case (true, true): "Beide Vermutungen passen zum Modell. Mit welchem Vergleich kannst du das begründen?"
            case (true, false): "Bei A passt deine Idee. Vergleiche bei B die Masse mit dem Gewicht des verdrängten Wassers."
            case (false, true): "Bei B passt deine Idee. Welche Wassermenge kann A höchstens verdrängen?"
            case (false, false): "Schau auf beide Pakete. Vergleiche jeweils mit gleich viel Wasser, wie das Paket Platz braucht."
            }
        }

        public func nachfragen(_ wahl: Forschervergleich) -> String {
            let trifftA = ideeA == a.lage, trifftB = ideeB == b.lage
            if wahl == .passt && (!trifftA || !trifftB) {
                let stelle = !trifftA ? "A" : "B"
                let vorher = !trifftA ? ideeA : ideeB
                let jetzt = !trifftA ? a.lage : b.lage
                return "Prüfe Paket " + stelle + " noch einmal. Deine Vermutung war «" + vorher.titel +
                    "». Das Modell zeigt «" + jetzt.titel + "». Welchen Teil deiner Idee kannst du behalten?"
            }
            if wahl == .ändern && trifftA && trifftB {
                return "Beide Lagen hast du richtig vorhergesagt. Welche Erklärung würdest du jetzt anders formulieren?"
            }
            if wahl == .offen {
                let p = trifftA && !trifftB ? b : a
                let name = trifftA && !trifftB ? "B" : "A"
                return "Betrachte zuerst " + name + ". Gleich viel Wasser wie das ganze Paket wiegt " +
                    String(p.raum) + " g. Das Paket wiegt " + String(p.masse) +
                    " g. Was ist schwerer oder sind beide gleich schwer?"
            }
            return wahl.frage
        }

        /// Erst nach der eigenen Einschätzung auch die Erklärungen aussprechen.
        public func vorlesetext(_ wahl: Forschervergleich?) -> String {
            guard let wahl else { return rückmeldung }
            let pakete = "A. \(a.erklärung) B. \(b.erklärung)"
            return [rückmeldung, nachfragen(wahl), schluss, pakete].joined(separator: " … ")
        }

        public var schluss: String {
            if a == b { return "Beide Pakete sind gleich eingestellt. Ändere nur einen Wert und vergleiche nochmals." }
            if a.masse == b.masse {
                return "Gleiche Masse, verschieden viel Platz. Bei gleicher Masse ist das grössere Paket im Durchschnitt weniger dicht."
            }
            if a.raum == b.raum {
                return "Gleich viel Platz, verschiedene Massen. Bei gleichem Volumen ist das schwerere Paket dichter."
            }
            let schwer = a.masse > b.masse ? a : b
            let leicht = a.masse > b.masse ? b : a
            if schwer.lage == .oben && leicht.lage == .unten {
                return "Das schwerere Paket schwimmt, das leichtere sinkt. Wie schwer etwas ist, reicht allein als Erklärung nicht aus."
            }
            return "Hier ändern sich Masse und Volumen. Halte einen Wert gleich, um die Wirkung des anderen zu prüfen."
        }
    }

    public static let werte = [40, 60, 80, 100, 120, 140, 160, 180, 200]
    private static let reihe: [(Paket, Paket)] = [
        (Paket(140, 200), Paket(80, 40)),
        (Paket(100, 160), Paket(100, 80)),
        (Paket(60, 120), Paket(120, 120)),
        (Paket(100, 100), Paket(140, 100))
    ]
    public private(set) var nummer = 0
    public private(set) var a: Paket
    public private(set) var b: Paket
    public private(set) var ideeA: Lage?
    public private(set) var ideeB: Lage?
    public private(set) var vergleich: Vergleich?
    public private(set) var davor: Vergleich?
    public private(set) var einschätzung: Forschervergleich?

    public init() { (a, b) = Self.reihe[0] }

    public var frage: String {
        switch nummer {
        case 0: "Sinkt das schwerere Paket immer?"
        case 1: "Beide Pakete sind gleich schwer. Was verändert ihre Grösse?"
        case 2: "Beide brauchen gleich viel Platz. Was macht die zusätzliche Masse aus?"
        default: "Stelle zwei Pakete ein. Was bleibt gleich und was änderst du?"
        }
    }

    public var frei: Bool { nummer == 3 }

    public mutating func einstellen(_ wert: Paket, links: Bool) {
        guard frei, vergleich == nil, wert != (links ? a : b) else { return }
        if links { a = wert } else { b = wert }
        ideeA = nil
        ideeB = nil
    }

    public mutating func vermuten(_ wert: Lage, links: Bool) {
        guard vergleich == nil else { return }
        if links { ideeA = wert } else { ideeB = wert }
    }

    public mutating func eintauchen() {
        guard let ideeA, let ideeB, vergleich == nil else { return }
        vergleich = Vergleich(a: a, b: b, ideeA: ideeA, ideeB: ideeB)
    }

    public mutating func vergleichen(_ wert: Forschervergleich) {
        guard vergleich != nil, einschätzung == nil else { return }
        einschätzung = wert
    }

    public mutating func weiter() {
        guard let vergleich, einschätzung != nil else { return }
        davor = vergleich
        if !frei {
            nummer += 1
            (a, b) = Self.reihe[nummer]
        }
        self.vergleich = nil
        einschätzung = nil
        ideeA = nil
        ideeB = nil
    }
}
