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

    static func main() {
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
