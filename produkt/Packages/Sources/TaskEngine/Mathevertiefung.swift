import Foundation

/// Zusätzliche, offene Aufgaben zu den bestehenden Angeboten. Keine
/// Musterlösung wird als Antwortschlüssel für eine freie Arbeit verwendet.
public struct Mathevertiefung: Decodable, Sendable, Equatable, Identifiable {
    public let code, ziel, auftrag, tipp, schritt, weg, wechsel, vergleich, grenze: String
    public var id: String { code }

    static func laden(_ teile: [String], zu stationen: [Lernstation]) -> [String: Self] {
        let decoder = JSONDecoder()
        var ergebnis = [String: Self]()
        let codes = Set(stationen.map(\.code))
        guard codes.count == stationen.count else { return [:] }
        for teil in teile {
            guard let reihe = try? decoder.decode([Self].self, from: Data(teil.utf8)),
                  !reihe.isEmpty else { return [:] }
            for b in reihe {
                let texte = [b.auftrag, b.tipp, b.schritt, b.weg, b.wechsel, b.vergleich, b.ziel, b.grenze]
                guard codes.contains(b.code), ergebnis[b.code] == nil,
                      Set(texte).count == texte.count,
                      texte.allSatisfy({ !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && $0.count <= 380 })
                else { return [:] }
                ergebnis[b.code] = b
            }
        }
        return ergebnis.count == codes.count ? ergebnis : [:]
    }

    private static let index = laden([zahlenV1, formenV1, datenV1], zu: Lernstation.liste(.mathematik))

    public static func finden(_ code: String) -> Self? { index[code] }
}
