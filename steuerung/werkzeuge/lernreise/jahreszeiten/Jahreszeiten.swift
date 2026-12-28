import TaskEngine

// Offene Gegenprobe gegen beide Versionen, nur über öffentliche Heftaktionen.
// Der Beginn der zweiten Aufgabe entscheidet, nicht ihr Abschluss.
@main struct Jahreszeiten {
    static let tag: Int64 = 86_400
    typealias K = Jahresmappe.Kennung
    typealias S = Jahresmappe.Schritt

    static func zug(_ h: inout Lernreise, _ id: K, _ t: Int64, _ schritte: [S]) {
        for schritt in schritte { precondition(h.anwenden(.jahresauftragV1(id, schritt), zeit: t)) }
    }

    static func pause(_ h: inout Lernreise, _ a: Jahresauftrag, _ t: Int64, _ art: Int) -> K {
        let id = h.jahresmappe.nächsteKennung(a, in: h.kanton)
        zug(&h, id, t, [.öffnen])
        if art == 1 { zug(&h, id, t, [.hilfe(1)]) }
        zug(&h, id, t, [.vorgehen(.zeichnen, nil), .wählen(art == 2 ? 1 - a.richtig : a.richtig),
                        .bestätigen, .einschätzen(art == 3 ? .unsicher : .passt)])
        return id
    }

    static func main() {
        var fälle = 0, fehler = 0, neu = 0, verschoben = 0
        for k in Reisekanton.allCases {
            for a in Jahresauftrag.alle where k.fächer(stufe: a.stufe).contains(a.fach) {
                for art in 0...3 {
                    var basis = Lernreise()
                    _ = basis.anwenden(.profil(k, a.stufe), zeit: 50)
                    let id = pause(&basis, a, 100, art)
                    let ab = 100 + (art == 0 ? 3 * tag : tag)
                    precondition(basis.jahresmappe.empfehlung(id, jetzt: ab - 1) == .inTagen(1))
                    precondition(basis.jahresmappe.empfehlung(id, jetzt: ab) == .fällig)
                    for start in [200, ab - 1, ab, ab + 1] {
                        var h = basis
                        zug(&h, id, start, [.übertragen])
                        let ende = start == 200 ? 201 : ab + 2
                        zug(&h, id, ende, [.vergleichen, .rückblick(.passt)])
                        let fällig = h.jahresmappe.empfehlung(id, jetzt: max(ab, ende))
                        let erwartet: Jahresmappe.Empfehlung? = start < ab ? .fällig : nil
                        if fällig != erwartet { fehler += 1 }
                        fälle += 1
                        if start == 200 {
                            for variante in [0, 3] {
                                var n = h
                                let id2 = pause(&n, a, 202, variante)
                                let grenze = min(ab, 202 + (variante == 0 ? 3 * tag : tag))
                                let davor = n.jahresmappe.empfehlung(id2, jetzt: grenze - 1)
                                let danach = n.jahresmappe.empfehlung(id2, jetzt: grenze)
                                if davor != .inTagen(1) || danach != .fällig { verschoben += 1 }
                                neu += 1
                            }
                        }
                    }
                }
            }
        }
        precondition(fälle == 1984 && neu == 992)
        print("JAHRESZEIT-V1 \(fälle) \(fehler) \(neu) \(verschoben)")
    }
}
