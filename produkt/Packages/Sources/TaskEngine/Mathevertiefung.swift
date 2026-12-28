import Foundation

/// Zusätzliche, offene Aufgaben zu den bestehenden Angeboten. Keine
/// Musterlösung wird als Antwortschlüssel für eine freie Arbeit verwendet.
public struct Mathevertiefung: Decodable, Sendable, Equatable, Identifiable {
    public let code, ziel, auftrag, tipp, schritt, weg, wechsel, vergleich, grenze: String
    public let bruecke, rueckfrage: String
    public var id: String { code }

    /// Die Klasse und die Stufe allein belegen keinen gemeinsamen Lerninhalt.
    /// Pro Paar auch die konkrete Tätigkeit des anschliessenden Tagesziels prüfen.
    var anschluss: (ziel: String, grund: String)? {
        switch code {
        case "MA.1.A.3.b":
            ("mathematik-2-zehner-zusatz", "Du zerlegst eine Zahl in Zehner und Einer. Wie hilft dir das beim nächsten Zehner?")
        case "MA.3.C.1.c":
            ("mathematik-3-raster-zusatz", "Prüfe bei jedem Balken, wie viel ein Kästchen bedeutet.")
        case "MA.1.A.2.f":
            ("mathematik-4-schaetzen-zusatz", "Vergleiche die Abstände zu den Nachbarmarken vor dem Runden.")
        case "MA.3.C.1.f":
            ("ma-6-mittelwert", "Prüfe, was ein veränderter Einzelwert mit dem Durchschnitt macht.")
        case "MA.3.A.3.f":
            ("mathematik-6-plaene-zusatz", "Vergleiche Anteile jetzt an Flächen. Beachte, wie gross das Ganze ist.")
        case "MA.3.C.3.f":
            ("ma-6-preise", "Was gehört zu einem Stück? Probiere das auch mit Preisen.")
        default: nil
        }
    }

    static func laden(_ teile: [String], zu stationen: [Lernstation]) -> [String: Self] {
        let decoder = JSONDecoder()
        var ergebnis = [String: Self]()
        let codes = Set(stationen.map(\.code))
        guard codes.count == stationen.count else { return [:] }
        for teil in teile {
            guard let reihe = try? decoder.decode([Self].self, from: Data(teil.utf8)),
                  !reihe.isEmpty else { return [:] }
            for b in reihe {
                let texte = [b.auftrag, b.tipp, b.schritt, b.weg, b.wechsel, b.vergleich, b.ziel, b.grenze,
                             b.bruecke, b.rueckfrage]
                guard codes.contains(b.code), ergebnis[b.code] == nil,
                      Set(texte).count == texte.count, b.bruecke.count <= 200, b.rueckfrage.count <= 200,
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
