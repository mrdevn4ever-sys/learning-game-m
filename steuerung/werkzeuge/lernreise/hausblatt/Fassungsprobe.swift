import Foundation

/// Eine Gegenprobe ohne den Matrixalgorithmus der App. Die kurzen
/// Wortfolgen erlauben das vollständige Aufzählen aller Teilfolgen.
@main
struct Fassungsprobe {
    struct Entwurf {
        let wörter: [String]
        let text: String
        let teilfolgen: Set<[String]>
        init(_ w: [String]) {
            wörter = w
            text = w.joined(separator: "\t ")
            var alle: Set<[String]> = [[]]
            for wort in w {
                let plus = alle.map { $0 + [wort] }
                alle.formUnion(plus)
            }
            teilfolgen = alle
        }
    }

    static func prüfen(_ a: Entwurf, _ b: Entwurf) -> [Fassungsvergleich.Stelle] {
        guard let v = Fassungsvergleich(a.text, b.text) else { fatalError("Entwurf fehlt") }
        precondition(v.alteZahl == a.wörter.count && v.neueZahl == b.wörter.count)
        let länge = a.teilfolgen.intersection(b.teilfolgen).map(\.count).max()!
        var links = a.wörter, rechts = b.wörter
        var i = 0, j = 0, gemeinsam = 0
        for s in v.stellen {
            let x = s.altAb - 1, y = s.neuAb - 1
            precondition(i <= x && j <= y && x - i == y - j)
            precondition(i == 0 && j == 0 || x > i)
            precondition(a.wörter[i..<x].elementsEqual(b.wörter[j..<y]))
            precondition(!s.vorher.isEmpty || !s.nachher.isEmpty)
            gemeinsam += x - i
            i = x + s.vorher.count
            j = y + s.nachher.count
            precondition(a.wörter[x..<i].elementsEqual(s.vorher))
            precondition(b.wörter[y..<j].elementsEqual(s.nachher))
        }
        precondition(a.wörter[i...].elementsEqual(b.wörter[j...]))
        precondition(gemeinsam + a.wörter.count - i == länge)
        for s in v.stellen.reversed() {
            let x = s.altAb - 1, y = s.neuAb - 1
            links.replaceSubrange(x..<(x + s.vorher.count), with: s.nachher)
            rechts.replaceSubrange(y..<(y + s.nachher.count), with: s.vorher)
        }
        precondition(links == b.wörter && rechts == a.wörter)
        precondition(v.stellen.isEmpty == (a.wörter == b.wörter))
        return v.stellen
    }

    /// Offene Probe ohne Text des Kindes. Beide Anordnungen, alle drei
    /// Hilfestände und drei Arten, die Beispielaufgabe zu beenden.
    static func textpaare() {
        let ziele: [(Fassungsvergleich.Art, String, String)] = [
            (.ergänzt, "Welche Farbe sie hat.", "An welchem Tag treffen wir uns?"),
            (.entfernt, "Wie gross der Frosch ist.", "Wie viele Bohnen gehören in jeden Becher?"),
            (.ausgetauscht, "Unten bei den Tischbeinen.", "Ich esse zuerst."),
            (.grossKlein, "«Maus» ist ein Nomen. Es nennt hier ein Tier.", "Beim Tauchen halte ich die Luft an."),
            (.satzzeichen, "Im ersten Satz.", "Heute."),
            (.verneinung, "Etwas ist darin.", "Mindestens eine Figur trägt keinen Hut."),
            (.zahl, "2 Eier.", "1,05 m.")
        ]
        precondition(Set(ziele.map { $0.0 }) == Set(Fassungsvergleich.Art.allCases))
        var anzahl = 0, sätze = Set<String>()
        for (art, kurz, lang) in ziele {
            for jung in [true, false] {
                let antwort = jung ? kurz : lang
                for zuerst in [true, false] {
                    for hilfen in 0...2 {
                        for weg in 0...2 {
                            var p = Änderungsprobe(art: art, jung: jung, zuerst: zuerst)
                            sätze.insert(p.vorher)
                            sätze.insert(p.nachher)
                            precondition(Fassungsvergleich(p.vorher, p.nachher)?.stellen.map(\.art) == [art])
                            let i = zuerst ? 0 : 1
                            precondition(p.auswahl.count == 2 && p.auswahl[i] == antwort && p.auswahl[1 - i] != antwort)
                            for _ in 0..<hilfen { p.helfen() }
                            precondition((p.tipp != nil) == (hilfen >= 1) && (p.bild != nil) == (hilfen >= 2))
                            if weg == 1 {
                                p.wählen(1 - i)
                                precondition(p.stand == .nochmals)
                            }
                            precondition(!p.fertig && p.vergleich == nil && p.weiter == nil)
                            let anfang = p.hörtext
                            if weg == 2 { p.zeigen() } else { p.wählen(i) }
                            precondition(p.fertig && p.hilfen == hilfen)
                            precondition(p.stand == (weg == 2 ? .gezeigt : .gefunden))
                            guard let grund = p.vergleich, let rückweg = p.weiter,
                                  let neu = p.anderesBeispiel() else { fatalError("Rückweg fehlt") }
                            precondition(grund.hasPrefix(antwort) && !anfang.contains(grund))
                            precondition(!anfang.contains(rückweg) && p.hörtext.hasSuffix(rückweg))
                            precondition(neu.art == art && neu.jung != jung && neu.stand == .bereit && neu.hilfen == 0)
                            anzahl += 1
                        }
                    }
                }
            }
        }
        precondition(anzahl == 252 && sätze.count == 28)
        print("TEXTPAARE-V1", ziele.count, sätze.count, anzahl)
    }

    static func main() {
        textpaare()
        let bausteine = ["Rad", "Rad.", "nicht", "7"]
        var alle = [Entwurf](), stufe = [[String]()]
        for _ in 1...4 {
            stufe = stufe.flatMap { anfang in bausteine.map { anfang + [$0] } }
            alle.append(contentsOf: stufe.map(Entwurf.init))
        }
        var paare = 0, geändert = 0
        for a in alle {
            for b in alle {
                let stellen = prüfen(a, b)
                paare += 1
                if !stellen.isEmpty { geändert += 1 }
            }
        }
        let proben: [(String, String, Fassungsvergleich.Art)] = [
            ("mein Rad", "mein rotes Rad", .ergänzt), ("ein rotes Rad", "ein Rad", .entfernt),
            ("blau", "rot", .ausgetauscht), ("Rad", "rad", .grossKlein),
            ("Rad!", "Rad?", .satzzeichen), ("ich fahre", "ich fahre nicht", .verneinung),
            ("7 km", "8 km", .zahl)
        ]
        for (a, b, art) in proben {
            let p = Fassungsvergleich(a + " EigennameXY", b + " EigennameZZ")!
            precondition(p.stellen.allSatisfy { !$0.hörtext.contains("Eigenname") })
            precondition(Fassungsvergleich(a, b)?.stellen.map(\.art) == [art])
        }
        precondition(Set(proben.map { $0.2 }) == Set(Fassungsvergleich.Art.allCases))
        precondition(Fassungsvergleich("Gru\u{308}n", "Grün")?.stellen.isEmpty == true)
        let lang = String(repeating: "a ", count: 300)
        let leer = String(repeating: "b ", count: 300)
        let rand = Fassungsvergleich(lang, leer)!
        precondition(rand.stellen.count == 1 && rand.stellen[0].vorher.count == 300)
        precondition(rand.stellen[0].nachher.count == 300)
        precondition(Fassungsvergleich(lang + "a", leer) == nil)
        print("FASSUNGSPROBE-V1", alle.count, paare, geändert, proben.count, rand.alteZahl)
    }
}
