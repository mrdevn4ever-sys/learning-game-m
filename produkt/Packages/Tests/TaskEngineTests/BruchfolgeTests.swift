import Testing
import TaskEngine

struct BruchfolgeTests {
    @Test func gleicheRechnungErgibtDieselbeNeueUebung() throws {
        let alt = try Bruchwerkstatt("Wie viel ist ¼ + ⅓?")
        let neu = alt.folge
        #expect(neu == alt.folge)
        #expect(try Bruchwerkstatt("1/4 + 1/3").folge == neu)
        #expect(neu.gleichung == "2/5 + 1/2 = 9/10")
        #expect(neu.schritte.map(\.antwort) == ["10", "4", "5", "9"])
        #expect(alt.gleichung == "1/4 + 1/3 = 7/12")
    }

    @Test func jederNennerUndJedeRechenartBleibenUebbar() throws {
        var anzahl = 0
        for m in 1...24 {
            for n in 1...24 {
                for op in ["+", "−", "×", "÷", "?"] {
                    let alt = try Bruchwerkstatt("1/\(m) \(op) 1/\(n)")
                    let neu = alt.folge
                    try prüfe(alt, neu)
                    let l = neu.links.nenner
                    let r = neu.rechts.nenner
                    #expect((m == 1) == (l == 1))
                    #expect((n == 1) == (r == 1))
                    #expect((m % n == 0) == (l % r == 0))
                    #expect((n % m == 0) == (r % l == 0))
                    #expect(teilerfremd(m, n) == teilerfremd(l, r))
                    #expect(übersichtlich(m, n) == übersichtlich(l, r))
                    #expect(neu.folge != alt)
                    anzahl += 1
                }
            }
        }
        #expect(anzahl == 2_880)
    }

    @Test func nullVorzeichenUndGrenzwerte() throws {
        let zahlen = [-99, -1, 0, 1, 99]
        for (m, n) in [(1, 1), (1, 24), (24, 1), (2, 2), (12, 24), (24, 23)] {
            for x in zahlen {
                for y in zahlen {
                    for op in ["+", "−", "×", "÷", "?"] where !(op == "÷" && y == 0) {
                        let alt = try Bruchwerkstatt("\(x)/\(m) \(op) \(y)/\(n)")
                        let neu = alt.folge
                        try prüfe(alt, neu)
                        let wechsel = op == "?" && (x < 0) != (y < 0)
                        #expect((neu.links.zähler < 0) == ((wechsel ? y : x) < 0))
                        #expect((neu.rechts.zähler < 0) == ((wechsel ? x : y) < 0))
                        if op == "+" || op == "−" {
                            let vorher = try #require(alt.ergebnis)
                            let nachher = try #require(neu.ergebnis)
                            #expect((nachher.zähler < 0) == (vorher.zähler < 0))
                        }
                        #expect(neu.folge != alt)
                    }
                }
            }
        }
    }

    @Test func mehrereRundenOhneRuecksprung() throws {
        for text in ["1/4 + 1/4", "0/2 + 0/2", "3/4 − 2/3", "1/2 − 1/2", "−2/3 × 0",
                     "2 ÷ 3/4", "−99/23 ÷ (−99/24)", "2/1 − 2", "0/1 × 0", "−3/1 + 1",
                     "1/2 ? 1/3", "1/4 ? 2/6", "−1/2 ? 1/2", "−2/1 ? (−1)"] {
            var aktuell = try Bruchwerkstatt(text)
            var reihe = [String]()
            for _ in 0..<30 {
                let neu = aktuell.folge
                try prüfe(aktuell, neu)
                #expect(!reihe.suffix(5).contains(neu.aufgabe), "\(text) → \(neu.aufgabe)")
                reihe.append(neu.aufgabe)
                aktuell = neu
            }
        }
    }

    @Test func vergleichWechseltAuchZwischenGleichUndUngleich() throws {
        for text in ["2/4 ? 1/2", "−3/4 ? (−2/3)", "2/1 ? 2", "0 ? 0/8", "1/23 ? 1/24"] {
            let a = try Bruchwerkstatt(text)
            let zeichen = [a, a.folge, a.folge.folge].compactMap { $0.schritte.last?.antwort }
            #expect(Set(zeichen) == ["<", "=", ">"])
        }
    }

    private func teilerfremd(_ a: Int, _ b: Int) -> Bool {
        !(2...24).contains { a % $0 == 0 && b % $0 == 0 }
    }

    private func übersichtlich(_ a: Int, _ b: Int) -> Bool {
        (1...36).contains { $0 % a == 0 && $0 % b == 0 }
    }

    private func prüfe(_ alt: Bruchwerkstatt, _ neu: Bruchwerkstatt) throws {
        #expect(alt.art == neu.art)
        #expect(alt.aufgabe != neu.aufgabe)
        #expect(try Bruchwerkstatt(neu.aufgabe) == neu)
        #expect(!neu.schritte.isEmpty)
        for schritt in neu.schritte {
            #expect(schritt.prüfe(schritt.antwort) == .passt)
        }
        let a = neu.links.zähler
        let b = neu.rechts.zähler
        let m = neu.links.nenner
        let n = neu.rechts.nenner
        #expect((1...24).contains(m) && (1...24).contains(n))
        #expect((1...99).contains(abs(a)) && (1...99).contains(abs(b)))

        // Ungekürzte Kreuzprodukte statt gerundeter Dezimalzahlen.
        let z: Int
        let d: Int
        switch neu.art {
        case .vergleichen:
            #expect(neu.ergebnis == nil)
            #expect(neu.schritte.last?.antwort != alt.schritte.last?.antwort)
            #expect(neu.schritte.last?.antwort == (a * n == b * m ? "=" : a * n < b * m ? "<" : ">"))
            return
        case .plus: (z, d) = (a * n + b * m, m * n)
        case .minus: (z, d) = (a * n - b * m, m * n)
        case .mal: (z, d) = (a * b, m * n)
        case .geteilt: (z, d) = (a * n, m * b)
        }
        let vorher = try #require(alt.ergebnis)
        let nachher = try #require(neu.ergebnis)
        #expect(nachher == nachher.gekürzt)
        #expect(nachher.zähler * d == z * nachher.nenner)
        #expect(vorher.zähler * d != z * vorher.nenner)
    }
}
