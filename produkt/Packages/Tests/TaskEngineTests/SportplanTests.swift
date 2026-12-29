import Testing
import TaskEngine

struct SportplanTests {
    @Test func ruecknahmeAnkuendigenBevorDerPlanGeaendertWird() throws {
        for (k, plan, bleibt) in [(3, [7, 8, 5, 2], [7]), (6, [2, 2, 0], [])] {
            var r = lege(try #require(Sportplan(klasse: k)), plan)
            let vorher = r
            let text = try #require(r.weiterplanen)
            #expect(text.contains(k == 3 ? "Wahl bei Schritt 2" : "Wahl bei Schritt 1"))
            #expect(r.plan == vorher.plan && r.aktuell == vorher.aktuell)
            r.verbessern()
            #expect(r.plan == bleibt && r.weiterplanen == nil)
            #expect(r.erster == vorher.erster)
        }
    }

    private func lege(_ start: Sportplan, _ zahlen: [Int]) -> Sportplan {
        var r = start
        for wert in zahlen { r.wählen(wert) }
        r.prüfen()
        return r
    }

    @Test func alleVierZonenBeideBlickrichtungen() throws {
        var start = try #require(Sportplan(klasse: 6))
        for folge in [false, true] {
            #expect(start.zweite == folge)
            let gültig: Set<[Int]> = folge ? [[0, 3, 1], [1, 3, 1], [3, 0, 0], [3, 1, 0]] : [[0, 2, 1], [3, 0, 0]]
            var wege = Set<[Int]>()
            for ziel in 0..<4 {
                for deckung in 0..<4 {
                    for pass in 0..<2 {
                        let variante = [ziel, deckung, pass]
                        let runde = lege(start, variante)
                        let wert = try #require(runde.aktuell)
                        #expect(wert.passt == gültig.contains(variante))
                        if wert.passt { wege.insert(variante) }
                        #expect(!runde.ausführungBeobachtet)
                    }
                }
            }
            #expect(wege == gültig)
            start = lege(start, folge ? [1, 3, 1] : [3, 0, 0])
            start.weiter()
        }
        #expect(start.fertig)
    }

    @Test func wegeZumZielInBeidenPlaenen() throws {
        var r = try #require(Sportplan(klasse: 3))
        let r1 = lege(r, [7, 4, 1, 2])
        let r2 = lege(r, [7, 4, 5, 2])
        #expect(r1.gelungen && r2.gelungen)
        #expect(lege(r, [3, 4, 1, 2]).aktuell?.stelle == 0)
        #expect(lege(r, [7, 5, 4, 2]).aktuell?.stelle == 1)
        #expect(lege(r, [7, 4, 7, 2]).aktuell?.stelle == 2)
        #expect(lege(r, [7, 8, 5, 2]).aktuell?.text.contains("Baum") == true)
        r = r1
        r.weiter()
        #expect(!lege(r, r1.plan).gelungen && !lege(r, r2.plan).gelungen)
        #expect(lege(r, [3, 0, 1, 2]).gelungen)
        #expect(lege(r, [3, 4, 1, 2]).gelungen)
        var stadt = try #require(Sportplan(klasse: 5))
        #expect(lege(stadt, [7, 4, 1, 2, 5, 0]).aktuell?.stelle == 1)
        stadt = lege(stadt, [7, 6, 3, 4, 1, 0])
        #expect(stadt.gelungen)
        stadt.weiter()
        #expect(!lege(stadt, [7, 6, 3, 4, 1, 0]).gelungen)
        #expect(lege(stadt, [5, 2, 1, 4, 3, 0]).gelungen)
    }

    @Test func beideFolgenJederKlasseHilfeUndSelbstauskunftGetrennt() throws {
        let pläne = [
            [[0, 1, 0, 1], [1, 1, 0, 0]],
            [[1, 1, 1, 0], [0, 0, 1, 0]],
            [[7, 4, 5, 2], [3, 0, 1, 2]],
            [[1, 0, 2, 3], [1, 3, 0, 2]],
            [[7, 6, 3, 4, 1, 0], [5, 2, 1, 4, 3, 0]],
            [[0, 2, 1], [3, 1, 0]]
        ]
        for (i, paar) in pläne.enumerated() {
            var start = try #require(Sportplan(klasse: i + 1))
            start.notieren(.ausprobiert)
            start.weiter()
            start.wählen(-1)
            start.wählen(Int.max)
            #expect(start.plan.isEmpty && !start.zweite && start.notiz == nil)
            for (nr, zahlen) in paar.enumerated() {
                #expect(start.plan.isEmpty && start.hilfen == 0 && start.erster == nil)
                #expect(start.beispiel == start.lesbar(zahlen))
                let frei = lege(start, zahlen)
                #expect(frei.gelungen && frei.aktuell?.hilfen == 0)
                for _ in 1...5 { start.helfen() }
                start = lege(start, zahlen)
                #expect(start.gelungen && start.aktuell?.hilfen == 3)
                #expect(frei.aktuell?.text == start.aktuell?.text)
                #expect(frei.aktuell != start.aktuell)
                start.leeren()
                start.zurück()
                #expect(start.plan == zahlen)
                if nr == 0 { start.notieren(.ausprobiert) }
                #expect(!start.ausführungBeobachtet)
                start.weiter()
                #expect(start.ersteNotiz == .ausprobiert && start.notiz == nil)
            }
            #expect(start.fertig && !start.ausführungBeobachtet)
            start.notieren(.vorgestellt)
            #expect(start.notiz == nil)
        }
    }

    @Test func abgeaenderteIdeeBleibtEinWeitererVersuch() throws {
        let r = try #require(Sportplan(klasse: 1))
        var schlecht = lege(r, [1, 0, 1, 1])
        #expect(schlecht.aktuell?.stelle == 3)
        schlecht.weiter()
        schlecht.notieren(.ausprobiert)
        #expect(!schlecht.zweite && schlecht.notiz == nil)
        let zuerst = schlecht.erster
        schlecht.helfen()
        schlecht.zurück()
        #expect(schlecht.aktuell == nil && schlecht.erster == zuerst)
        schlecht.wählen(0)
        schlecht.prüfen()
        #expect(schlecht.gelungen && schlecht.erster == zuerst)
        #expect(schlecht.aktuell?.nachVergleich == true && schlecht.aktuell?.hilfen == 1)
        #expect(Sportplan(klasse: 0) == nil && Sportplan(klasse: 7) == nil)
    }

    @Test func falscheRolleUndHoeheSindVerschiedeneFaelle() throws {
        let rolle = try #require(Sportplan(klasse: 2))
        #expect(lege(rolle, [0, 0, 1, 0]).aktuell?.stelle == 0)
        #expect(lege(rolle, [1, 0, 1, 0]).aktuell?.stelle == 1)
        let spiegel = try #require(Sportplan(klasse: 4))
        #expect(lege(spiegel, [3, 0, 2, 3]).aktuell?.text.contains("links") == true)
        #expect(lege(spiegel, [0, 0, 2, 3]).aktuell?.text.contains("Höhe") == true)
    }

    @Test func ballzoneMussFreiBleiben() throws {
        let start = try #require(Sportplan(klasse: 6))
        #expect(start.auftrag.contains("Ziel und Deckung brauchen je eine andere Zone als der Ball"))
        for weg in [[3, 1, 0], [1, 2, 0]] { #expect(lege(start, weg).aktuell?.passt == false) }
        for weg in [[3, 0, 0], [0, 2, 1]] { #expect(lege(start, weg).aktuell?.passt == true) }
    }
}
