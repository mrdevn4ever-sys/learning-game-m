import Foundation

/// Eine Rückmeldung für genau eine Abgabe auf der noch sichtbaren Seite.
/// Weder die Zahl noch der daraus gebildete Text gehen in das Journal ein.
/// Die Anzeige hält die Spur ausschliesslich für ihren eigenen Sendevorgang.
public struct Antwortspur: Sendable {
    public struct Hinweis: Sendable, Equatable {
        public let stelle: String?
        public let impuls: String
    }

    struct Vorgabe: Decodable, Sendable {
        let abschnitt: String
        let art: Freifrage.Art
        let frage, format: String
        let passend, abweichend: [String]
        let stelle, impuls: String?
        let variante, erneut: [String: String]
        let weitere: [String]
        let präzisierung: String?
    }

    static func lesen(_ daten: Data) -> [String: Vorgabe] {
        guard let zeilen = try? JSONDecoder().decode([Vorgabe].self, from: daten),
              zeilen.count == 147 else { return [:] }
        var alle = [String: Vorgabe]()
        for v in zeilen {
            guard alle[v.abschnitt] == nil, let f = Freifrage.finden(v.abschnitt), f.entspricht(v),
                  v.präzisierung.map({ (1...150).contains($0.count) }) ?? true else { return [:] }
            if v.art == .zahl {
                guard v.stelle == nil, v.impuls == nil, v.variante.isEmpty else { return [:] }
            } else {
                guard let stelle = v.stelle, !stelle.isEmpty, v.frage.contains(stelle),
                      let impuls = v.impuls, (1...210).contains(impuls.count),
                      v.variante.allSatisfy({ v.abweichend.contains($0.key) && (1...210).contains($0.value.count) })
                    else { return [:] }
            }
            guard v.art == .wort || (v.weitere.isEmpty && v.erneut.isEmpty),
                  v.erneut.values.allSatisfy({ (1...180).contains($0.count) }) else { return [:] }
            let formen = v.passend + v.abweichend + v.weitere + Array(v.erneut.keys)
            guard Set(formen.compactMap { Freifrage.norm($0, v.art) }).count == formen.count else { return [:] }
            alle[v.abschnitt] = v
        }
        return alle
    }

    static let vorgaben = lesen(Data(inhalt.utf8))

    // Ergänzungen aus dem zweiten Wortvergleich. Eine Türe ist hier ein
    // Ersatzteil. Die Form darf weder bei anderen Fragen noch bei einer
    // geänderten Musterlösung oder einer exakten Abschrift durchrutschen.
    static let wortvergleich: [String: (ziel: String, formen: [String])] = [
        "englisch-5-help-zusatz": ("links", ["linkswärts", "linkswaerts"]),
        "nmg-1-pflanze-v1": ("Mittag", ["um die Mittagszeit", "Mittagszeit"]),
        "nmg-2-karte-v1": ("Brunnen", ["an dem Brunnen"]),
        "nmg-4-vergleich-v2": ("Flügellänge", ["Länge eines Flügels", "die Länge eines Flügels", "Laenge eines Fluegels", "die Laenge eines Fluegels"]),
        "nmg-4-richtung-v1": ("Süden", ["gen Süden", "gen Sueden"]),
        "bne-3-platz-v1": ("Bänke", ["Sitzbänke", "die Sitzbänke", "Sitzbaenke", "die Sitzbaenke"]),
        "bne-4-reparatur-v1": ("Tür", ["Türe", "die Türe", "eine Türe", "Tuere", "die Tuere", "eine Tuere", "Autotüre", "die Autotüre", "eine Autotüre", "Autotuere", "die Autotuere", "eine Autotuere"]),
        "gestalten-1-linie-v1": ("gerade", ["linealgerade"]),
        "gestalten-2-spur-v1": ("Herz", ["das Herz"]),
        "technik-1-rollen-v1": ("Stern", ["der Stern"]),
        "sport-5-orientierung-v1": ("unten", ["abwärts", "abwaerts"]),
    ]

    static func weitereForm(_ norm: String, für id: String) -> Bool {
        guard let v = vorgaben[id], v.art == .wort else { return false }
        if v.weitere.contains(where: { Freifrage.norm($0, .wort) == norm }) { return true }
        guard let zusatz = wortvergleich[id], v.passend.first == zusatz.ziel else { return false }
        return zusatz.formen.contains { Freifrage.norm($0, .wort) == norm }
    }

    static func formfrage(_ norm: String, für id: String) -> String? {
        vorgaben[id]?.erneut.first { Freifrage.norm($0.key, .wort) == norm }?.value
    }

    static func hinweisZumAuftrag(_ id: String) -> String? { vorgaben[id]?.präzisierung }

    private let id: Freiheft.Kennung
    private let beginn: Int64
    private let davor: [Freiheft.Abgabe]
    private let befund: Freifrage.Befund
    private let hilfen: Int
    private let vorlesen: Bool
    private let formhinweis: Bool
    private let formhilfe: Bool
    private let hinweis: Hinweis

    public init?(blatt b: Freiheft.Blatt, eingabe: String) {
        guard !b.fertig, b.abgaben.count < 2, b.klärung.offen == nil,
              case .erkannt(let wert) = b.frage.prüfen(eingabe), !wert.passt,
              let norm = Freifrage.norm(eingabe, b.frage.art),
              let v = Self.vorgaben[b.frage.id] else { return nil }
        if v.art == .zahl {
            guard let n = Int(norm), let text = Self.zahl(v.abschnitt, n) else { return nil }
            hinweis = Hinweis(stelle: nil, impuls: text)
        } else {
            guard let wort = v.abweichend.first(where: { Freifrage.norm($0, v.art) == norm }),
                  let text = v.variante[wort] ?? v.impuls else { return nil }
            hinweis = Hinweis(stelle: v.stelle, impuls: text)
        }
        id = b.id
        beginn = b.beginn
        davor = b.abgaben
        befund = wert
        hilfen = b.hilfen
        vorlesen = b.vorlesen
        formhinweis = b.formhinweis
        formhilfe = b.formhilfe
    }

    public func anzeigen(auf b: Freiheft.Blatt) -> Hinweis? {
        guard b.id == id, b.beginn == beginn, !b.selbstVerglichen, !b.wechsel, b.klärung.offen == nil,
              b.abgaben.count == davor.count + 1, b.abgaben.starts(with: davor),
              let a = b.abgaben.last, a.befund == befund, a.hilfen == hilfen, a.vorlesen == vorlesen,
              a.formhinweis == formhinweis, a.formhilfe == formhilfe
            else { return nil }
        return hinweis
    }
}
