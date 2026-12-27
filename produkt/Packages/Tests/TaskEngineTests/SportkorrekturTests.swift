import TaskEngine
import Testing

struct SportkorrekturTests {
    private func vergleichen(_ start: Sportplan, _ eingabe: [Int]) -> Sportplan {
        var runde = start
        for wert in eingabe { runde.wählen(wert) }
        runde.prüfen()
        return runde
    }

    /// Die längste Übereinstimmung mit irgendeiner Lösung bestimmt, was
    /// stehen bleiben darf. Die gemeldete Fehlerstelle kann später liegen.
    private func gegenprobe(_ start: Sportplan, _ eingabe: [Int], _ loesungen: [[Int]]) throws {
        var runde = start
        for wert in eingabe { runde.wählen(wert) }
        runde.verbessern()
        try #require(runde.plan == eingabe && runde.aktuell == nil)
        runde.prüfen()
        let erster = try #require(runde.aktuell)
        try #require(erster.passt == loesungen.contains(eingabe))
        if erster.passt {
            runde.notieren(.vorgestellt)
            runde.verbessern()
            #expect(runde.plan == eingabe && runde.aktuell == erster)
            #expect(runde.notiz == .vorgestellt)
            return
        }

        let laengen = loesungen.map { ziel in
            zip(eingabe, ziel).prefix { $0.0 == $0.1 }.count
        }
        let laenge = try #require(laengen.max())
        let anfang = Array(eingabe.prefix(laenge))
        if [1, 2, 4].contains(start.klasse) { #expect(erster.stelle == laenge) }
        runde.helfen()
        runde.verbessern()
        try #require(runde.plan == anfang, "Klasse \(start.klasse), zweite Runde \(start.zweite), Eingabe \(eingabe)")
        #expect(runde.aktuell == nil && runde.erster == erster && runde.hilfen == 1)
        runde.verbessern()
        #expect(runde.plan == anfang)
        for ziel in loesungen where ziel.starts(with: anfang) {
            let neu = vergleichen(runde, Array(ziel.dropFirst(laenge)))
            #expect(neu.gelungen && neu.plan == ziel && neu.erster == erster)
            #expect(neu.aktuell?.nachVergleich == true && neu.aktuell?.hilfen == 1)
            #expect(neu.vorherigerPlan == start.vorherigerPlan && !neu.ausführungBeobachtet)
        }
    }

    @Test func alle64PassplaeneBehaltenGenauDieFortsetzbarenZonen() throws {
        var start = try #require(Sportplan(klasse: 6))
        let a = [[0, 2, 1], [3, 0, 0]]
        let b = [[0, 3, 1], [1, 3, 1], [3, 0, 0], [3, 1, 0]]
        for (nr, loesungen) in [a, b].enumerated() {
            try #require(start.zweite == (nr == 1))
            for ziel in 0..<4 {
                for deckung in 0..<4 {
                    for blick in 0..<2 {
                        try gegenprobe(start, [ziel, deckung, blick], loesungen)
                    }
                }
            }
            start = vergleichen(start, loesungen[0])
            start.weiter()
        }
    }

    /// Alle Wege auf dem 3×3-Raster, zunächst auch über gesperrte und
    /// bereits besuchte Felder. Die Nachbarschaft ist von Hand aufgelistet.
    private func nachbarwege(start: Int, schritte: Int) -> [[Int]] {
        let nachbarn = [
            [1, 3], [0, 2, 4], [1, 5],
            [0, 4, 6], [1, 3, 5, 7], [2, 4, 8],
            [3, 7], [4, 6, 8], [5, 7]
        ]
        var wege = [[Int]()]
        for _ in 0..<schritte {
            wege = wege.flatMap { weg in
                nachbarn[weg.last ?? start].map { weg + [$0] }
            }
        }
        return wege
    }

    @Test func beideKartenJeKlasseErlaubenAlleUndNurDiePassendenWege() throws {
        for klasse in [3, 5] {
            var start = try #require(Sportplan(klasse: klasse))
            let von = klasse == 3 ? 6 : 8
            let ziel = klasse == 3 ? 2 : 0
            let wege = nachbarwege(start: von, schritte: klasse == 3 ? 4 : 6)
            #expect(wege.count == (klasse == 3 ? 48 : 384))
            for zweite in [false, true] {
                try #require(start.zweite == zweite)
                let sperre = zweite ? 7 : (klasse == 3 ? 3 : 5)
                let posten = klasse == 3 ? (zweite ? [1] : [4]) : (zweite ? [2, 4] : [6, 4])
                let offen = wege.filter { weg in
                    !weg.contains(sperre) && Set([von] + weg).count == weg.count + 1
                }
                let loesungen = offen.filter { weg in
                    weg.last == ziel && weg.filter { posten.contains($0) } == posten
                }
                try #require(loesungen.count == (klasse == 3 ? 2 : 1))
                let angenommen = wege.filter { vergleichen(start, $0).gelungen }
                #expect(angenommen == loesungen)
                for weg in offen { try gegenprobe(start, weg, loesungen) }
                // Auch Sprünge, Sperren und Rückwege an jeder Stelle prüfen.
                for weg in loesungen {
                    for i in weg.indices {
                        for feld in 0..<9 where feld != weg[i] {
                            var abweg = weg
                            abweg[i] = feld
                            try gegenprobe(start, abweg, loesungen)
                        }
                    }
                }
                start = vergleichen(start, loesungen[0])
                start.weiter()
            }
        }
    }

    @Test func hoehenRollenUndSpiegelungBleibenBisZumErstenFehlerStehen() throws {
        let faelle: [(Int, [[Int]], [[Int]])] = [
            (1, [[0, 1, 0, 1], [1, 0, 1, 0]], [[0, 0, 1, 1], [1, 1, 0, 0]]),
            (2, [[1, 1, 1, 0]], [[0, 0, 1, 0]]),
            (4, [[1, 0, 2, 3]], [[1, 3, 0, 2]])
        ]
        for (klasse, a, b) in faelle {
            var start = try #require(Sportplan(klasse: klasse))
            let werte = 0..<(klasse == 4 ? 4 : 2)
            var folgen = [[Int]()]
            for _ in 0..<4 {
                folgen = folgen.flatMap { folge in werte.map { folge + [$0] } }
            }
            for (nr, loesungen) in [a, b].enumerated() {
                try #require(start.zweite == (nr == 1))
                for folge in folgen { try gegenprobe(start, folge, loesungen) }
                start = vergleichen(start, loesungen[0])
                start.weiter()
            }
        }
    }
}
