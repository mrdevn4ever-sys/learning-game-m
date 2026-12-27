/// Einzelner Lehrplanbezug einer Reihe in einer der vier praktischen
/// Werkstätten. Die Aufgabe ist Teil des Katalogs, kein Leistungsnachweis.
public struct Praxisangebot: Identifiable, Equatable, Sendable {
    public let fach: Reisefach
    public let klasse: Int
    public let code, titel, ziel, grenze: String
    public var id: String { "\(fach.rawValue)-\(klasse)-praxisweg-v1" }

    public init(fach: Reisefach, klasse: Int, code: String, titel: String, ziel: String, grenze: String) {
        self.fach = fach
        self.klasse = klasse
        self.code = code
        self.titel = titel
        self.ziel = ziel
        self.grenze = grenze
    }
}
