import Foundation

/// Pro Bildprofil im geschützten Lesezeichen. Ein erzwungener Neustart
/// verbraucht höchstens den Rest der bereits verbuchten fünf Sekunden.
public struct Reisezeit: Codable, Equatable, Sendable {
    public enum Grenze: Int, CaseIterable, Codable, Sendable {
        case unbegrenzt = 0, fünf = 5, zehn = 10, fünfzehn = 15, dreissig = 30, sechzig = 60
    }

    public var handschrift = true
    public var grenze = Grenze.unbegrenzt
    private var tag: Date?
    private var sekunden: Double = 0

    public init() {}

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        handschrift = try c.decode(Bool.self, forKey: .handschrift)
        grenze = try c.decode(Grenze.self, forKey: .grenze)
        tag = try c.decodeIfPresent(Date.self, forKey: .tag)
        sekunden = try c.decode(Double.self, forKey: .sekunden)
        guard (0...3600).contains(sekunden), tag != nil || sekunden == 0 else {
            throw DecodingError.dataCorruptedError(forKey: .sekunden, in: c, debugDescription: "Ungültige Reisezeit")
        }
    }

    public var rest: TimeInterval? {
        grenze == .unbegrenzt ? nil : max(0, Double(grenze.rawValue * 60) - sekunden)
    }

    /// Die Wanduhr bestimmt ausschliesslich den Tageswechsel. Eine
    /// zurückgestellte Uhr eröffnet kein neues Guthaben.
    public mutating func reservieren(am datum: Date) -> Abschnitt? {
        guard grenze != .unbegrenzt else { return nil }
        var kalender = Calendar(identifier: .gregorian)
        kalender.timeZone = TimeZone(identifier: "Europe/Zurich") ?? .gmt
        let heute = kalender.startOfDay(for: datum)
        if tag.map({ heute > $0 }) ?? true {
            tag = heute
            sekunden = 0
        }
        // Auch bei einer zurückgestellten Uhr gehört die Reservierung zum
        // gespeicherten Tag. Nur so kann eine Pause den Rest zurückbuchen.
        guard let buchungstag = tag, let rest, rest > 0 else { return nil }
        let dauer = min(5, rest)
        let vorher = sekunden
        sekunden += dauer
        return Abschnitt(dauer: dauer, vorher: vorher, tag: buchungstag)
    }

    public struct Abschnitt: Sendable {
        public let dauer: TimeInterval
        fileprivate let vorher: TimeInterval
        fileprivate let tag: Date
    }

    /// Für eine neue Eingabe zählt die verbleibende Lernzeit auch dann,
    /// wenn die Ansicht den Timer noch nicht verarbeitet hat. Der laufende
    /// Abschnitt ist bereits verbucht und kommt deshalb zum Rest hinzu.
    public func eingabeErlaubt(im abschnitt: Abschnitt?, seit beginn: ContinuousClock.Instant?,
                               jetzt: ContinuousClock.Instant = .now) -> Bool {
        guard let rest else { return true }
        guard let abschnitt, let beginn, jetzt >= beginn,
              tag == abschnitt.tag, sekunden == abschnitt.vorher + abschnitt.dauer else { return false }
        return jetzt < beginn.advanced(by: .seconds(abschnitt.dauer + rest))
    }

    /// Nur der laufende Abschnitt kann zurückgebucht werden. Die Dauer
    /// stammt aus der monotonen Prozessuhr, nie aus einer Texteingabe.
    public mutating func pausieren(_ abschnitt: Abschnitt, aktiv: TimeInterval) {
        guard aktiv.isFinite, aktiv >= 0, aktiv < abschnitt.dauer,
              abschnitt.tag == tag, sekunden == abschnitt.vorher + abschnitt.dauer else { return }
        sekunden = abschnitt.vorher + aktiv
    }
}
