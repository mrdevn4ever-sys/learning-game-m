import Foundation
import Testing
@testable import TaskEngine

struct DenkansageTests {
    private func stand(_ b: Denkbuch, _ g: Denkgebiet) -> Denkkennung {
        b.kennung(g, ort: "Luzern", klasse: 2)
    }

    private func aufgabe(_ g: Denkgebiet, _ nummer: Int, hilfen: Int = 0) throws -> (Denkbuch, Denkkennung) {
        var buch = Denkbuch()
        for _ in 0..<nummer {
            let k = stand(buch, g)
            try #require(buch.anwenden(k, .antwort(nil, sicher: false), zeit: 1) == true)
            let nach = stand(buch, g)
            try #require(buch.anwenden(nach, .weiter, zeit: 1) == true)
        }
        for _ in 0..<hilfen {
            let k = stand(buch, g)
            try #require(buch.anwenden(k, .hilfe, zeit: 1) == true)
        }
        return (buch, stand(buch, g))
    }

    @Test func hoerbareGleichungOhneVorweggenommeneWahl() throws {
        let (b, k) = try aufgabe(.gleich, 0)
        let t = try #require(b.ansage(k, beobachtet: false))
        #expect(t.auftrag == "8 plus 4 gleich Kästchen plus 5. Welche Zahl fehlt im Kästchen?")
        #expect(t.antworten == ["12", "7", "17"])
        #expect(!t.auftrag.contains("7"))
        #expect(t.angebote == "Wahl 1. 12. Wahl 2. 7. Wahl 3. 17. Du darfst die Wahl auch offen lassen.")
    }

    @Test func bruchMitVerschiedenemGanzen() throws {
        let (b, k) = try aufgabe(.bruch, 1)
        let t = try #require(b.ansage(k, beobachtet: true))
        #expect(t.frageAmBildschirm == "Was ist länger, ein Drittel von 15 Zentimetern oder ein Fünftel von 25 Zentimetern?")
        #expect(t.antworten == ["gleich lang", "ein Drittel von 15 Zentimetern", "ein Fünftel von 25 Zentimetern"])
        #expect(!t.auftrag.contains("beide fünf"))
    }

    @Test func lautOhneWortvortragBisZurBestaetigung() throws {
        for n in 0...2 {
            let wort = ["Schal", "Schumo", "Fisch"][n]
            for stufe in 0...3 {
                let (b, k) = try aufgabe(.laut, n, hilfen: stufe)
                let t = try #require(b.ansage(k, beobachtet: false))
                #expect(t.wort == wort)
                let zeichen = try #require(t.buchstaben)
                #expect(zeichen.hasSuffix(wort.uppercased().map { String($0) }.joined(separator: ", ")))
                let texte = [t.auftrag, t.frageAmBildschirm, zeichen, t.angebote ?? ""] + t.hilfen
                for text in texte {
                    #expect(!text.lowercased().contains(wort.lowercased()))
                }
                if n == 1 {
                    #expect(t.frageAmBildschirm == "Lies das Wort. Suche die Buchstaben für den ersten Laut.")
                }
                if n == 2 && stufe == 1 {
                    #expect(t.hilfen == ["Sprich das Wort langsam. Was hörst du nach dem i?"])
                }
            }
        }
    }

    @Test func wasserVermutungOhneVerdeckteBeobachtung() throws {
        for stufe in 0...3 {
            let (b, k) = try aufgabe(.wasser, 0, hilfen: stufe)
            let vor = try #require(b.ansage(k, beobachtet: false))
            #expect(vor.auftrag == Denkansage.vermutung)
            #expect(vor.hilfen.isEmpty)
            #expect(vor.angebote == nil)
            #expect(vor.rückmeldung == nil)
            #expect(!vor.auftrag.contains("schwimmt"))
            let nach = try #require(b.ansage(k, beobachtet: true))
            #expect(nach.auftrag.contains("schwimmt"))
            #expect(nach.hilfen.count == stufe)
            #expect(nach.antworten.count == 3)
        }
    }

    @Test func alleHilfestufenOhneFremdeLoesung() throws {
        var zahl = 0
        for g in Denkgebiet.allCases {
            for n in 0..<3 {
                for h in 0...3 {
                    let (buch, id) = try aufgabe(g, n, hilfen: h)
                    let vor = buch
                    let s = try #require(buch.ansage(id, beobachtet: true))
                    #expect(s.hilfen.count == h)
                    #expect(s.antworten.count == 3)
                    #expect(Set(s.antworten).count == 3)
                    #expect(s.rückmeldung == nil)
                    #expect(!s.auftrag.contains(id.aufgabe.weg))
                    #expect(!s.auftrag.contains(id.aufgabe.tipp))
                    #expect(!s.auftrag.contains(id.aufgabe.teilschritt))
                    #expect(s.auftrag.hasSuffix(s.frageAmBildschirm))
                    #expect(buch == vor)
                    let alles = ([s.auftrag] + s.antworten + s.hilfen).joined(separator: " ")
                    #expect(!alles.contains(where: { "□+−÷×=%²/[]".contains($0) }))
                    zahl += 1
                }
            }
        }
        #expect(zahl == 84)
    }

    @Test func bestaetigteWahlenUndVeralteteAnsagen() throws {
        var zahl = 0
        for g in Denkgebiet.allCases {
            for n in 0..<3 {
                for h in 0...3 {
                    let (vor, k) = try aufgabe(g, n, hilfen: h)
                    for w in [nil, 0, 1, 2] as [Int?] {
                        for sicher in [false, true] {
                            var b = vor
                            try #require(b.anwenden(k, .antwort(w, sicher: sicher), zeit: 4) == true)
                            #expect(b.ansage(k, beobachtet: true) == nil)
                            let nach = try #require(b.ansage(stand(b, g), beobachtet: false))
                            let text = try #require(nach.rückmeldung)
                            #expect(nach.angebote == nil)
                            #expect(nach.hilfen.isEmpty)
                            #expect(nach.wort == nil)
                            #expect(text.contains("Du lässt die Wahl offen.") == (w == nil))
                            #expect(text.contains("Das passt.") == (w == k.aufgabe.ziel))
                            #expect(text.contains("unsicher") == !sicher)
                            #expect(text.contains("Tipp geöffnet") == (h > 0))
                            zahl += 1
                        }
                    }
                }
            }
        }
        #expect(zahl == 672)
    }

    @Test func keinSprungZurNaechstenHilfe() throws {
        let (vor, id) = try aufgabe(.gleich, 1)
        var b = vor
        b.anwenden(id, .hilfe, zeit: 2)
        #expect(b.ansage(id, beobachtet: true) == nil)
        let neu = stand(b, .gleich)
        #expect(vor.ansage(neu, beobachtet: true) == nil)
        #expect(b.ansage(neu, beobachtet: true)?.hilfen.count == 1)
    }
}
