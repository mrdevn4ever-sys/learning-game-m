import Foundation

/// Die Beobachtung ist ein vorgegebenes Stück der Geschichte.
/// Daraus folgt keine Aussage über einen selbst ausgeführten Versuch.
public struct Forscherfall: Decodable, Sendable, Identifiable, Equatable {
    public let id, code, titel, ziel, vorwissen, einstieg, frage: String
    public let klasse, passend, grund, folgeindex: Int
    public let vermutungen, gruende, folgeideen: [String]
    public let beobachtung, hilfe, darstellung, erklaerung, folgefrage, folgegrund, grenze: String

    public var fach: Reisefach {
        if code.hasPrefix("NMG.") { return .nmg }
        if code.hasPrefix("MI.") { return .informatik }
        return .deutsch
    }
    public var vorgriff: Bool { code.hasPrefix("MI.2.") && (3...4).contains(klasse) }
    public static let alle = (try? JSONDecoder().decode([Self].self, from: Data(inhalt.utf8))) ?? []

    public static func auswahl(_ fach: Reisefach, klasse: Int, kanton: Reisekanton) -> [Self] {
        guard kanton.fächer(stufe: klasse).contains(fach) else { return [] }
        return alle.filter { $0.klasse == klasse && $0.fach == fach }
    }
}

public struct Forscherrunde: Sendable, Equatable {
    public enum Schritt: Sendable { case vermuten, beobachten, vergleichen, übertragen, rückblick }
    public enum Spur: Sendable {
        case ohneVermutung, beibehalten, geändert, nachErklärung
        public var text: String {
            switch self {
            case .ohneVermutung: "Beim Aufdecken war keine Vermutung ausgewählt."
            case .beibehalten: "Nach dem Aufdecken hast du deine Vermutung beibehalten."
            case .geändert: "Nach dem Aufdecken hast du eine andere Idee gewählt. Die Erklärung war noch zu."
            case .nachErklärung: "Die Erklärung war vor deinem Vergleich schon offen."
            }
        }
    }
    public enum Abgleich: Sendable {
        case beides, nurIdee, nurGrund, offen
        public var text: String {
            switch self {
            case .beides: "Deine Idee und der gewählte Grund passen zusammen zur neuen Spur."
            case .nurIdee: "Die Idee passt. Welcher Grund spricht gerade für diese Idee?"
            case .nurGrund: "Der gewählte Grund ist wichtig. Welche der drei Ideen stützt er?"
            case .offen: "Schau noch einmal auf die neue Spur. Was erfährst du erst beim Aufdecken?"
            }
        }
    }
    public struct Vergleich: Equatable, Sendable {
        public let idee, grund, hilfen: Int
        public let spur: Spur
        public let abgleich: Abgleich
        public let nachRückmeldung: Bool
    }

    public let fall: Forscherfall
    public private(set) var schritt: Schritt = .vermuten
    public private(set) var vermutung: Int?
    public private(set) var idee: Int?
    public private(set) var grund: Int?
    public private(set) var hilfen = 0
    public private(set) var erklärt = false
    public private(set) var erster: Vergleich?
    public private(set) var letzter: Vergleich?
    public private(set) var folge: Int?
    public private(set) var folgeErklärt = false

    public init(_ fall: Forscherfall) { self.fall = fall }

    public mutating func vermuten(_ wahl: Int?) {
        guard schritt == .vermuten else { return }
        if let wahl, !fall.vermutungen.indices.contains(wahl) { return }
        vermutung = wahl
    }

    public mutating func aufdecken() {
        guard schritt == .vermuten else { return }
        schritt = .beobachten
    }

    public mutating func deuten(_ wahl: Int) {
        guard schritt == .beobachten, fall.vermutungen.indices.contains(wahl) else { return }
        idee = wahl
    }

    public mutating func begründen(_ wahl: Int) {
        guard schritt == .beobachten, fall.gruende.indices.contains(wahl) else { return }
        grund = wahl
    }

    public mutating func helfen() {
        guard schritt == .beobachten else { return }
        hilfen = min(2, hilfen + 1)
    }

    public mutating func erklären() {
        if schritt == .beobachten || schritt == .vergleichen { erklärt = true }
        if schritt == .übertragen { folgeErklärt = true }
    }

    public mutating func vergleichen() {
        guard schritt == .beobachten, let idee, let grund else { return }
        let abgleich: Abgleich = switch (idee == fall.passend, grund == fall.grund) {
        case (true, true): .beides
        case (true, false): .nurIdee
        case (false, true): .nurGrund
        case (false, false): .offen
        }
        let spur: Spur
        if erklärt { spur = .nachErklärung }
        else if let vermutung { spur = vermutung == idee ? .beibehalten : .geändert }
        else { spur = .ohneVermutung }
        let vergleich = Vergleich(idee: idee, grund: grund, hilfen: hilfen,
                                  spur: spur, abgleich: abgleich, nachRückmeldung: erster != nil)
        if erster == nil { erster = vergleich }
        letzter = vergleich
        schritt = .vergleichen
    }

    /// Die zur Rückmeldung passende Stütze wird sichtbar. Das Kind
    /// entscheidet neu. Der frühere Vergleich bleibt unverändert.
    public mutating func überdenken() {
        guard schritt == .vergleichen, let letzter else { return }
        if letzter.abgleich == .offen { hilfen = 2 }
        else if letzter.abgleich != .beides { hilfen = max(1, hilfen) }
        idee = nil
        grund = nil
        schritt = .beobachten
    }

    public mutating func weiter() {
        guard schritt == .vergleichen else { return }
        schritt = .übertragen
    }

    public mutating func übertragen(_ wahl: Int) {
        guard schritt == .übertragen, fall.folgeideen.indices.contains(wahl) else { return }
        folge = wahl
        schritt = .rückblick
    }
}
