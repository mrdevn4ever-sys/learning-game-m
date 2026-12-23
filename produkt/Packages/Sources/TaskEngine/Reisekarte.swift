/// Aufgaben werden als Auswahl angeboten. Die Rückmeldung betrifft nur die
/// gewählte Option, nie eine praktische Ausführung oder eine Kompetenzstufe.
public struct Reisekarte: Equatable, Sendable, Identifiable {
    public let id: String
    public let fach: Reisefach
    public let stufe: Int
    public let frage: String
    public let antworten: [String]
    public let richtig: Int
    public let tipp: String
    public let grund: String

    public init(id: String, fach: Reisefach, stufe: Int, frage: String, antworten: [String],
                richtig: Int, tipp: String, grund: String) {
        self.id = id
        self.fach = fach
        self.stufe = stufe
        self.frage = frage
        self.antworten = antworten
        self.richtig = richtig
        self.tipp = tipp
        self.grund = grund
    }
}

public enum Reisefach: String, CaseIterable, Codable, Sendable {
    case mathematik, deutsch, englisch, franzoesisch, nmg, informatik, musik, gestalten, technik, sport, bne

    public var titel: String {
        switch self {
        case .mathematik: "Mathematik"
        case .deutsch: "Deutsch"
        case .englisch: "Englisch"
        case .franzoesisch: "Französisch"
        case .nmg: "Natur, Mensch, Gesellschaft"
        case .informatik: "Medien und Informatik"
        case .musik: "Musik"
        case .gestalten: "Bildnerisches Gestalten"
        case .technik: "Textiles und Technisches Gestalten"
        case .sport: "Bewegung und Sport"
        case .bne: "Zusammenleben und Umwelt"
        }
    }
}

public enum Reisekanton: String, CaseIterable, Codable, Sendable {
    case luzern = "Luzern"
    case bern = "Bern"

    public func fächer(stufe: Int) -> [Reisefach] {
        guard (1...6).contains(stufe) else { return [] }
        return Reisefach.allCases.filter { fach in
            switch fach {
            case .englisch: stufe >= (self == .luzern ? 3 : 5)
            case .franzoesisch: stufe >= (self == .bern ? 3 : 5)
            default: true
            }
        }
    }
}
