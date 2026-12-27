import TaskEngine
import Testing

struct LegeprobeTests {
    @Test func zahlUndWegBleibenGetrennt() {
        var p = Legeprobe(.knöpfe)
        #expect(p.prüfen("15").zahlPasst == true)
        #expect(p.prüfen("15").bild == .frei)
        #expect(p.prüfen("1 5").zahlPasst == nil)
        #expect(p.prüfen("15a").zahlPasst == nil)
        p.lege(kreise: 7, ecken: 7)
        #expect(p.prüfen("14").bild == .mengenPrüfen)
        #expect(p.prüfen("15").zahlPasst == true)
        p.hoch()
        #expect(p.verschoben == 0)
        p.lege(kreise: 8, ecken: 7)
        #expect(p.prüfen("14").zahlPasst == false)
        #expect(p.prüfen("14").bild == .gelegt)
        p.abtrennen()
        #expect(p.prüfen("15").bild == .doppelt(7, 1))
        p.zurücklegen()
        p.hoch()
        p.hoch()
        #expect(p.prüfen("").bild == .zehn(5))
        #expect(p.prüfen("").zahlPasst == nil)
    }

    @Test func jedeVerschiebungBehaeltAllePlaettchen() {
        for runde in Legeprobe.Runde.allCases {
            var p = Legeprobe(runde)
            #expect(p.oben == 0 && p.unten == 0)
            let (a, b) = runde.mengen
            p.lege(kreise: a, ecken: b)
            for richtung in 0...2 {
                p.zurücklegen()
                for _ in 0...12 {
                    switch richtung {
                    case 0: p.hoch()
                    case 1: p.runter()
                    default: p.abtrennen()
                    }
                    #expect((0...10).contains(p.oben))
                    #expect((0...10).contains(p.unten))
                    #expect(p.oben + p.unten + p.daneben == a + b)
                }
                if richtung < 2 { #expect(p.prüfen(String(a + b)).bild == .zehn(a + b - 10)) }
            }
            p.lege(kreise: -1, ecken: 12)
            #expect(p.mengenPassen)
        }
    }
}
