/// Vorschau der Wahl, unabhängig von der Prüfung. Ein offener Eintrag
/// bleibt offen, auch wenn das Kind mit dem zweiten Feld anfängt.
public enum Fachvorschau: Equatable, Sendable {
    case punktfolge(Punktfolge)
    case staffel(Staffel)

    public static func für(_ id: String, teil: Lernseite.Teil, plan: [Int: Int]) -> Self? {
        guard teil == .mitmachen || teil == .selbst else { return nil }
        switch id {
        case "musik-5-begriffe-v2":
            return .punktfolge(Punktfolge(selbst: teil == .selbst, plan: plan))
        case "sport-3-staffel-v2":
            return .staffel(Staffel(kurve: teil == .selbst, plan: plan))
        default:
            return nil
        }
    }

    public struct Punktfolge: Equatable, Sendable {
        public enum Stärke: Int, Equatable, Sendable {
            case leise, mittel, kräftig, sehrKräftig

            public var name: String {
                switch self {
                case .leise: "leise"
                case .mittel: "mittel"
                case .kräftig: "kräftig"
                case .sehrKräftig: "sehr kräftig"
                }
            }
        }

        /// Die ersten beiden Abstände betragen je zwei Einheiten.
        public enum Abstand: Int, Equatable, Sendable {
            case kürzer = 1, gleich = 2, länger = 3
        }

        public let stärken: [Stärke?]
        public let schluss: Abstand?

        fileprivate init(selbst: Bool, plan: [Int: Int]) {
            if selbst {
                switch plan[0] {
                case 0: stärken = [.leise, .mittel, .kräftig, .sehrKräftig]
                case 1: stärken = [.sehrKräftig, .kräftig, .mittel, .leise]
                default: stärken = [nil, nil, nil, nil]
                }
                switch plan[1] {
                case 0: schluss = .kürzer
                case 1: schluss = .länger
                default: schluss = nil
                }
            } else {
                stärken = (0..<4).map { i in plan[i].flatMap { Stärke(rawValue: $0) } }
                schluss = .gleich
            }
        }

        /// Ein noch nicht platzierter vierter Ton steht neben dem Raster.
        public var mitten: [Int?] { [1, 3, 5, schluss.map { 5 + $0.rawValue }] }

        public var beschreibung: String {
            let anfang: String
            if schluss == .gleich {
                anfang = stärken.enumerated().map { i, wert in
                    "Ton \(i + 1) " + (wert?.name ?? "noch offen") + "."
                }.joined(separator: " ")
            } else if let erste = stärken.first, let wert = erste {
                anfang = wert == .leise ? "Die vier Punkte werden grösser." : "Die vier Punkte werden kleiner."
            } else {
                anfang = "Die Punktgrössen sind noch offen."
            }
            let abstand: String
            switch schluss {
            case .gleich: abstand = "Alle Abstände zwischen den Punktmitten sind gleich."
            case .kürzer: abstand = "Der letzte Abstand ist kürzer als die ersten beiden."
            case .länger: abstand = "Der letzte Abstand ist länger als die ersten beiden."
            case nil: abstand = "Der letzte Abstand ist noch offen."
            }
            return anfang + " " + abstand
        }
    }

    public struct Staffel: Equatable, Sendable {
        public enum Ort: Int, Equatable, Sendable { case davor, imFeld }
        public enum Richtung: Int, Equatable, Sendable { case beideRechts, aufeinanderZu }
        public enum Signal: Int, Equatable, Sendable {
            case warten, jetzt

            public var wort: String { self == .warten ? "Warten" : "Jetzt" }
        }

        public let kurve: Bool
        public let ort: Ort?
        public let richtung: Richtung?
        public let signal: Signal?

        fileprivate init(kurve: Bool, plan: [Int: Int]) {
            self.kurve = kurve
            ort = plan[0].flatMap { Ort(rawValue: $0) }
            richtung = kurve ? nil : plan[1].flatMap { Richtung(rawValue: $0) }
            signal = kurve ? plan[1].flatMap { Signal(rawValue: $0) } : nil
        }

        public var beschreibung: String {
            if kurve {
                let ortstext = switch ort {
                case .davor: "Vor der Kurve ist eine Stelle markiert."
                case .imFeld: "Hinter der Kurve ist eine Stelle markiert."
                case nil: "Der gemeinsame Abschnitt ist noch offen."
                }
                let signaltext = signal.map { "Das Signal lautet «\($0.wort)»." } ?? "Das Signal ist noch offen."
                return "Das gelbe Feld mit Rahmen liegt hinter der Kurve. " + ortstext + " " + signaltext
            }
            let ortstext = switch ort {
            case .davor: "Der Wechsel ist vor dem gelben Feld markiert."
            case .imFeld: "Der Wechsel ist im gelben Feld markiert."
            case nil: "Der Ort für den Wechsel ist noch offen."
            }
            let pfeile = switch richtung {
            case .beideRechts: "Beide Pfeile zeigen nach rechts."
            case .aufeinanderZu: "Die Pfeile zeigen aufeinander zu."
            case nil: "Die Laufrichtungen sind noch offen."
            }
            return "Das Ziel liegt rechts vom gelben Feld mit Rahmen. " + ortstext + " " + pfeile
        }
    }
}
