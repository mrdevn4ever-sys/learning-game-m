import Testing
@testable import TaskEngine

struct TaktikTests {
    @Test func rueckwegNachZweiSchrittenImZweitenFeld() throws {
        var f = try #require(Taktikfeld(klasse: 1))
        f.gehen(1)
        f.prüfen()
        f.wechseln()
        f.gehen(5)
        f.gehen(2)
        #expect(f.fortsetzung == nil)
        f.helfen()
        f.helfen()
        #expect(f.tipp?.contains("2 Schritte zurück bis B2") == true)
        #expect(f.tipp?.contains("A2") == false)
        f.helfen()
        let vorher = f
        #expect(f.tipp?.contains("B2 → A2") == true)
        #expect(f == vorher)
        f.zurück()
        f.zurück()
        f.gehen(3)
        f.prüfen()
        #expect(f.gelöst)
    }

    @Test func keinVerweisAufGesperrtenPassNachFehler() throws {
        var f = try #require(Taktikfeld(klasse: 1))
        f.gehen(5)
        f.gehen(8)
        f.gehen(7)
        #expect(f.meldung?.contains("Prüfe den Pass") == true)
        f.prüfen()
        let alt = f.erster
        f.gehen(7)
        #expect(f.rückmeldung?.contains("zurück") == true)
        #expect(f.rückmeldung?.contains("Prüfe den Pass") == false)
        #expect(f.aktuell == alt && f.erster == alt)
    }

    private func nachbarn(_ i: Int, _ n: Int) -> [Int] {
        var liste = [Int]()
        if i % n > 0 { liste.append(i - 1) }
        if i % n < n - 1 { liste.append(i + 1) }
        if i >= n { liste.append(i - n) }
        if i < n * (n - 1) { liste.append(i + n) }
        return liste
    }

    /// Unabhängig von der Linienprüfung im Modell. Von der Ballposition
    /// aus vier Strahlen bauen, an der ersten Abwehr jeweils stoppen.
    private func sichtbar(_ feld: Taktikfeld) -> Set<Int> {
        var ziele = Set<Int>()
        let n = feld.breite
        for delta in [-n, -1, 1, n] {
            var i = feld.ball
            while nachbarn(i, n).contains(i + delta) && !feld.deckung.contains(i + delta) {
                i += delta
                ziele.insert(i)
            }
        }
        return ziele
    }

    private func alleWege(_ f: Taktikfeld, _ ziele: Set<Int>) throws -> [[Int]] {
        var richtig = [[Int]]()
        if !f.weg.isEmpty {
            var test = f
            test.prüfen()
            try #require(test.gelöst == ziele.contains(f.ort))
            if test.gelöst { richtig.append(f.weg) }
            #expect(test.erster?.hilfe == 0)
        }
        if f.rest > 0 {
            for i in nachbarn(f.ort, f.breite) where i != f.ball && i != f.start && !f.weg.contains(i) && !f.deckung.contains(i) {
                var neu = f
                neu.gehen(i)
                try #require(neu.weg == f.weg + [i])
                richtig += try alleWege(neu, ziele)
            }
        }
        let tipp = f.fortsetzung
        #expect((tipp == nil) == richtig.isEmpty)
        if let tipp {
            #expect(richtig.contains(f.weg + tipp))
            #expect(richtig.map(\.count).min() == f.weg.count + tipp.count)
        }
        return richtig
    }

    @Test func alleSechsFelderUndJedeMoeglicheReaktionDerAbwehr() throws {
        #expect(Taktikfeld(klasse: 0) == nil && Taktikfeld(klasse: 7) == nil)
        for k in 1...6 {
            let f = try #require(Taktikfeld(klasse: k))
            let erste = try alleWege(f, sichtbar(f))
            #expect(erste.count == [6, 4, 10, 19, 8, 8][k - 1])
            let ziele = Set(erste.compactMap(\.last))
            #expect(ziele.count >= 2)
            for ziel in ziele {
                var neu = f
                let route = try #require(erste.first(where: { $0.last == ziel }))
                for i in route { neu.gehen(i) }
                neu.prüfen()
                try #require(neu.gelöst)
                let erfolgreich = neu
                neu.zurück(alles: true)
                neu.helfen()
                neu.gehen(neu.start)
                #expect(neu == erfolgreich)
                neu.wechseln()
                #expect(neu.vorWechsel == erfolgreich.aktuell && neu.vorWechselErster == erfolgreich.erster)
                #expect(neu.deckung == f.deckung.union([ziel]))
                #expect(neu.weg.isEmpty && !neu.gelöst && neu.hilfe == 0)
                neu.gehen(ziel)
                #expect(neu.weg.isEmpty && neu.meldung?.contains("Abwehr") == true)
                let zweite = try alleWege(neu, sichtbar(neu))
                try #require(!zweite.isEmpty && zweite.allSatisfy { $0.last != ziel })
                for i in zweite[0] { neu.gehen(i) }
                neu.prüfen()
                let stand = neu
                neu.wechseln()
                #expect(neu == stand && neu.gelöst)
            }
        }
    }

    @Test func keinSprungKeinDoppelbesuchUndKeinEingriffInDenErstenVergleich() throws {
        var f = try #require(Taktikfeld(klasse: 2))
        f.prüfen()
        f.wechseln()
        #expect(f.erster == nil && !f.zweite)
        for i in [Int.min, -1, 0, 2, 4, 8, 9, Int.max] {
            f.gehen(i)
            #expect(f.weg.isEmpty && f.meldung != nil)
        }
        f.gehen(1)
        f.gehen(0)
        #expect(f.weg == [1])
        f.prüfen()
        let erster = try #require(f.erster)
        #expect(erster.hinweis?.contains("schräg") == true)
        for _ in 0..<5 { f.helfen() }
        #expect(f.hilfe == 3 && f.tipp?.contains("C1") == true)
        f.gehen(2)
        f.gehen(5)
        f.gehen(2)
        #expect(f.weg == [1, 2, 5])
        f.zurück()
        f.prüfen()
        #expect(f.erster == erster && f.aktuell?.hilfe == 3 && f.gelöst)
        f.wechseln()
        #expect(f.vorWechselErster == erster)
        f.gehen(1)
        #expect(f.fortsetzung == nil)
        f.zurück(alles: true)
        #expect(f.fortsetzung != nil)
    }

    @Test func freiesZielMitVerstellterPasslinie() throws {
        var f = try #require(Taktikfeld(klasse: 1))
        f.gehen(1)
        f.prüfen()
        f.wechseln()
        f.gehen(5)
        f.gehen(2)
        f.prüfen()
        #expect(!f.gelöst && f.meldung?.contains("B1") == true)
        f.gehen(8)
        #expect(f.weg == [5, 2])
        f.zurück(alles: true)
        f.gehen(3)
        f.prüfen()
        #expect(f.gelöst)
    }

    @Test func abgewiesenerZugLaesstDenPasshinweisLesbar() throws {
        var f = try #require(Taktikfeld(klasse: 2))
        f.gehen(1)
        f.prüfen()
        let vorher = try #require(f.aktuell?.hinweis)
        #expect(f.rückmeldung == vorher)
        f.gehen(4)
        let text = try #require(f.rückmeldung)
        #expect(text.contains(vorher) && text != vorher)
        #expect(f.aktuell == f.erster)
        f.zurück()
        #expect(f.rückmeldung == nil && f.aktuell == nil)
    }
}
