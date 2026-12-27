import Foundation

/// Die fachliche Verknüpfung ist unabhängig von einer persönlichen Notiz.
/// Für die sechs BNE-Fälle bleibt der bestehende Themenbezug massgebend.
public struct Kapitelbezug: Identifiable, Sendable {
    public let aufgabe: Transferaufgabe
    public let ziel, grenze, code: String
    public let aufbau: Primarstufen.Aufbau
    public var id: String { aufgabe.id }

    public var einordnung: String {
        let stufe = String(code.suffix(1))
        if aufgabe.stufe <= 2 && !aufbau.stufen1.contains(stufe) { return "Vorgriff" }
        if aufgabe.stufe >= 3 && !aufbau.stufen2.contains(stufe) { return "Rückgriff" }
        if (3...4).contains(aufgabe.stufe) && code.hasPrefix("MI.2.") { return "Vorgriff" }
        return "Empfehlung"
    }

    public var fundstelle: String {
        let seiten = aufbau.seiten.map { String($0) }.joined(separator: ", ")
        return "\(code) · PDF-Blatt \(seiten) · Ausgabe \(aufbau.ausgabe)"
    }

    private struct Eintrag: Decodable, Sendable {
        let id, ziel, grenze: String
        let LU, BE: String?
    }

    private static let vorgaben = try? JSONDecoder().decode([String: Eintrag].self, from: Data(register.utf8))
    private static let luzern = lesen(.luzern)
    private static let bern = lesen(.bern)

    public static func alle(_ kanton: Reisekanton) -> [Self] {
        (kanton == .luzern ? luzern : bern) ?? []
    }

    public static func für(_ id: String, kanton: Reisekanton) -> Self? {
        alle(kanton).first { $0.id == id }
    }

    private static func lesen(_ kanton: Reisekanton) -> [Self]? {
        guard let plan = Primarstufen.für(kanton), let vorgaben else { return nil }
        var index = [String: Primarstufen.Aufbau]()
        for z in plan.zeilen {
            for stufe in z.stufen {
                guard index.updateValue(z, forKey: z.verweis(stufe)) == nil else { return nil }
            }
        }
        var auswahl = [Self]()
        for klasse in 1...6 {
            for fach in kanton.fächer(stufe: klasse) where fach != .bne {
                for a in Transferaufgabe.angebote(fach, stufe: klasse) {
                    guard let z = vorgaben[a.id], a.id == z.id,
                          !z.ziel.isEmpty, !z.grenze.isEmpty,
                          let code = kanton == .luzern ? z.LU : z.BE,
                          let quelle = index[code], plan.passt(quelle.fach, zu: fach)
                    else { return nil }
                    auswahl.append(Self(aufgabe: a, ziel: z.ziel, grenze: z.grenze, code: code, aufbau: quelle))
                }
            }
        }
        return auswahl
    }
}
