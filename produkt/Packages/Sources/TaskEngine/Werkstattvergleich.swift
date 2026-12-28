/// Die Vorschau zeigt die Aufgabe und den aktuellen Entwurf. Sie wertet
/// nichts aus und ändert die Vorgabe auch bei einer abweichenden Wahl nicht.
public enum Werkstattvergleich: Equatable, Sendable {
    case mond([Mondschritt?])
    case pfeile(Pfeil?, Pfeil?)
    case schritte(Schritte)
    case folge(Folge)

    public static func für(_ id: String, teil: Lernseite.Teil, plan: [Int: Int]) -> Self? {
        switch (id, teil) {
        case ("gestalten-6-beleg-v2", .mitmachen):
            guard let versuch = Fachversuch.für(id, teil: teil) else { return nil }
            // Die drei Listen enthalten dieselben Schritte in anderer Reihenfolge.
            return .mond(versuch.felder.enumerated().map { i, feld -> Mondschritt? in
                guard let j = plan[i], feld.auswahl.indices.contains(j) else { return nil }
                return Mondschritt(rawValue: feld.auswahl[j])
            })
        case ("gestalten-6-beleg-v2", .selbst):
            return .pfeile(Pfeil.wahl(plan[0]), Pfeil.wahl(plan[1]))
        case ("sport-4-beobachtung-v2", .mitmachen):
            return .schritte(Schritte(erster: plan[0].flatMap { Richtung(rawValue: $0) },
                                      zweiter: plan[1].flatMap { Richtung(rawValue: $0) }))
        case ("sport-4-beobachtung-v2", .selbst):
            return .folge(Folge(richtung: plan[0].flatMap { Wahl(rawValue: $0) },
                                höhe: plan[1].flatMap { Wahl(rawValue: $0) }))
        default:
            return nil
        }
    }

    public enum Mondschritt: String, Equatable, Sendable {
        case anfang = "Heller Mond auf hellem Grund"
        case kontur = "Kontur zeichnen"
        case vergleich = "Vergleichen"
    }

    public enum Pfeil: Equatable, Sendable {
        case vorlage, platz, breite

        fileprivate static func wahl(_ index: Int?) -> Self? {
            switch index {
            case 0: .platz
            case 1: .breite
            default: nil
            }
        }

        /// Gleiche Länge und Position für alle drei Zeichnungen.
        public var strichbreite: Int { self == .breite ? 10 : 4 }
        public var linien: [Int] {
            self == .platz ? [-32, -24, 24, 32] : [-32, -24, -16, -8, 8, 16, 24, 32]
        }

        public var beschreibung: String {
            switch self {
            case .vorlage: "Ein schmaler Pfeil nach rechts liegt zwischen acht Linien."
            case .platz: "Vier Linien nahe am Pfeil fehlen. Er bleibt schmal."
            case .breite: "Der Pfeil ist breiter. Alle acht Linien bleiben."
            }
        }
    }

    public enum Richtung: Int, Equatable, Sendable {
        case links, rechts
        public var schritt: Int { self == .links ? -1 : 1 }
        public var name: String { self == .links ? "links" : "rechts" }
    }

    public struct Schritte: Equatable, Sendable {
        public let erster, zweiter: Richtung?
        public var ende: Int? {
            guard let erster, let zweiter else { return nil }
            return erster.schritt + zweiter.schritt
        }
    }

    public enum Wahl: Int, Equatable, Sendable {
        case gleich, geändert
        public var name: String { self == .gleich ? "gleich" : "geändert" }
    }

    public struct Folge: Equatable, Sendable {
        public enum Haltung: Equatable, Sendable { case aufrecht, hocke }
        // Festes Beobachtungsbild, getrennt von den beiden Angaben des Kindes.
        public let weg: [Richtung] = [.rechts, .rechts]
        public let haltungen: [Haltung] = [.aufrecht, .hocke]
        public let richtung, höhe: Wahl?
    }

    public var beschreibung: String {
        switch self {
        case .mond(let schritte):
            let reihe = schritte.enumerated().map { i, wahl in
                "Schritt \(i + 1). " + (wahl?.rawValue ?? "Noch offen") + "."
            }.joined(separator: " ")
            return "Oben von links nach rechts ein heller Mond auf hellem Grund, ein Mond vor dunklem Himmel und einer mit dunklem Rand. Deine Reihenfolge. " + reihe
        case .pfeile(let a, let b):
            return "Links die Vorlage. \(Pfeil.vorlage.beschreibung) In der Mitte A. \(a?.beschreibung ?? "Noch offen.") Rechts B. \(b?.beschreibung ?? "Noch offen.")"
        case .schritte(let weg):
            let eins = weg.erster.map { "nach " + $0.name } ?? "noch offen"
            let zwei = weg.zweiter.map { "nach " + $0.name } ?? "noch offen"
            let ort: String
            switch weg.ende {
            case -2: ort = "Am Ende zwei Felder links vom Start."
            case 0: ort = "Am Ende wieder am Start."
            case 2: ort = "Am Ende zwei Felder rechts vom Start."
            default: ort = "Der Endpunkt ist noch offen."
            }
            return "Schritt eins \(eins). Schritt zwei \(zwei). " + ort
        case .folge(let folge):
            let richtung = folge.richtung?.name ?? "noch offen"
            let höhe = folge.höhe?.name ?? "noch offen"
            return "Bild eins. Die Figur geht aufrecht nach rechts. Bild zwei. Sie geht tief in den Knien nach rechts. Dein Vergleich. Richtung \(richtung). Höhe \(höhe)."
        }
    }
}
