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

    @Test func auftragBuchstabiertUndOffenlassenBleibtOhneWertung() throws {
        var aufträge = 0, buchstabiert = 0, offen = 0, gewählt = 0
        let folgen = ["S, C, H, A, L", "S, C, H, U, M, O", "F, I, S, C, H"]
        for g in Denkgebiet.allCases {
            for nr in 0..<3 {
                for hilfen in 0...3 {
                    let (vor, id) = try aufgabe(g, nr, hilfen: hilfen)
                    let frage = try #require(vor.ansage(id, beobachtet: true))
                    let hinweis = "Buchstaben der Reihe nach. "
                    if g == .laut {
                        let reihe = hinweis + folgen[nr]
                        #expect(frage.buchstaben == reihe)
                        #expect(frage.auftrag.hasSuffix(reihe + ". " + frage.frageAmBildschirm))
                        #expect(frage.auftrag.components(separatedBy: hinweis).count == 2)
                        #expect(frage.auftrag.contains("Das Wort ist erfunden.") == (nr == 1))
                        buchstabiert += 1
                    } else {
                        #expect(frage.buchstaben == nil && !frage.auftrag.contains(hinweis))
                    }
                    if g == .gleich && nr == 1 {
                        #expect(frage.auftrag.contains("Alle Gewichte sind gleich schwer."))
                        #expect(frage.auftrag.contains("Der leere Beutel zählt nicht mit."))
                        #expect(frage.auftrag.contains("Wie viele Gewichte sind im Beutel?"))
                    }
                    aufträge += 1
                    for wahl in [nil, 0, 1, 2] as [Int?] {
                        for sicher in [true, false] {
                            var b = vor
                            try #require(b.anwenden(id, .antwort(wahl, sicher: sicher), zeit: 5) == true)
                            let beleg = try #require(b.belege.last)
                            let nach = try #require(b.ansage(stand(b, g), beobachtet: true))
                            let text = try #require(nach.rückmeldung)
                            #expect(nach.buchstaben == nil && !nach.auftrag.contains(hinweis))
                            #expect(text.contains("Es gibt keine Wertung.") == (wahl == nil))
                            #expect(text.contains("Deine Angabe gilt für das Offenlassen.") == (wahl == nil))
                            if let wahl {
                                #expect(text.hasPrefix("Deine Wahl. " + frage.antworten[wahl] + ". "))
                                if g == .stelle && nr == 2 && wahl == 0 {
                                    #expect(beleg.text.contains("52 hat fünf Zehner und zwei Einer."))
                                }
                                if g == .wasser && nr == 0 && wahl == 0 {
                                    #expect(beleg.anschluss.contains("Wasseroberfläche"))
                                    #expect(!beleg.anschluss.contains("schwerer"))
                                }
                                gewählt += 1
                            } else {
                                #expect(!text.contains("Deine Wahl.") && !text.contains("gewählte Zahl"))
                                #expect(!text.contains("Das passt") && beleg.art == .offen)
                                if g == .gleich && nr == 0 {
                                    #expect(text.contains("Probiere eine Zahl im Kästchen aus"))
                                }
                                offen += 1
                            }
                        }
                    }
                }
            }
        }
        #expect(aufträge == 84 && buchstabiert == 12 && offen == 168 && gewählt == 504)
        print("DENKSTIMME-V1", aufträge, buchstabiert, offen, gewählt)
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

    private func kennung(_ h: Lernreise, _ g: Denkgebiet) -> Denkkennung {
        h.denkbuch.kennung(g, ort: h.kanton.rawValue, klasse: h.stufe)
    }

    private func sende(_ h: inout Lernreise, _ g: Denkgebiet,
                       _ aktion: Denkaktion, zeit: Int64 = 100) throws {
        let k = kennung(h, g)
        let ok = h.anwenden(.denkV1(k, aktion), zeit: zeit)
        try #require(ok)
    }

    private func fertig(_ h: inout Lernreise, _ g: Denkgebiet, zeit: Int64 = 100) throws {
        for nr in 0..<3 {
            try sende(&h, g, .antwort(nil, sicher: false), zeit: zeit)
            if nr < 2 { try sende(&h, g, .weiter, zeit: zeit) }
        }
    }

    @Test func einstiegFolgtDerHilfeUndDerAbgabe() throws {
        var h = Lernreise()
        for nr in 1...3 {
            let alt = h.weiterlernen.first
            try sende(&h, .gleich, .hilfe)
            let punkt = try #require(h.weiterlernen.first)
            #expect(punkt.weg == .denk(kennung(h, .gleich)))
            #expect(h.weiterlernen.count == 1)
            #expect(punkt != alt)
            #expect(punkt.hinweis.contains("Lösungsweg") == (nr == 3))
        }
        let vor = h.weiterlernen
        let k = kennung(h, .gleich)
        let verworfen = h.anwenden(.denkV1(k, .hilfe), zeit: 101)
        #expect(!verworfen)
        #expect(h.weiterlernen == vor)
        try sende(&h, .gleich, .antwort(0, sicher: true))
        let nach = try #require(h.weiterlernen.first)
        #expect(nach.hinweis.contains("Rückmeldung"))
        #expect(!vor.contains(nach))
        try sende(&h, .gleich, .weiter)
        let neu = try #require(h.weiterlernen.first)
        #expect(neu.hinweis.contains("Aufgabe 2 von 3"))
        #expect(neu.weg == .denk(kennung(h, .gleich)))
        #expect(!neu.hinweis.contains("Lösungsweg"))
    }

    @Test func wegweiserGibtWederWahlNochSicherheitPreis() throws {
        for g in Denkgebiet.allCases {
            var a = Lernreise(), b = Lernreise()
            try sende(&a, g, .antwort(0, sicher: true))
            try sende(&b, g, .antwort(nil, sicher: false))
            #expect(a.denkbuch != b.denkbuch)
            #expect(a.weiterlernen == b.weiterlernen)
            #expect(a.weiterlernen.count == 1)
        }
    }

    @Test func siebenFristenInBeidenKantonenUndAllenKlassen() throws {
        for ort in Reisekanton.allCases {
            for stufe in 1...6 {
                var h = Lernreise()
                h.anwenden(.profil(ort, stufe), zeit: 1)
                for g in Denkgebiet.allCases { try fertig(&h, g) }
                #expect(h.weiterlernen.isEmpty)
                #expect(Wiederblick(h, jetzt: 86_499).punkte.isEmpty)
                let fällig = Wiederblick(h, jetzt: 86_500)
                #expect(Set(fällig.punkte.map(\.id)).count == 7)
                #expect(fällig.punkte.count == 7)
                #expect(fällig.bereich(.mathematik).count == 4)
                #expect(fällig.bereich(.deutsch).count == 1)
                #expect(fällig.bereich(.informatik).count == 1)
                #expect(fällig.bereich(.nmg).count == 1)
                for g in Denkgebiet.allCases {
                    let k = kennung(h, g)
                    let p = try #require(fällig.punkte.first { $0.weg == .denk(k) })
                    #expect(p.kanton == ort)
                    #expect(p.klasse == stufe)
                    #expect(p.fach == g.fach)
                    #expect(!p.fortsetzen)
                }
            }
        }
    }

    @Test func nurDerNeuesteLaufIstFaellig() throws {
        var h = Lernreise()
        try fertig(&h, .menge)
        let k = kennung(h, .menge)
        let zuFrüh = h.anwenden(.denkV1(k, .nochmals), zeit: 86_499)
        #expect(!zuFrüh)
        try sende(&h, .menge, .nochmals, zeit: 86_500)
        let neu = kennung(h, .menge)
        #expect(neu.lauf == 2)
        #expect(neu.schritt == 0 && neu.hilfen == 0 && !neu.abgegeben)
        #expect(h.denkbuch.runde(neu).isEmpty)
        #expect(h.denkbuch.belege.count == 3)
        #expect(h.weiterlernen.first?.weg == .denk(neu))
        #expect(Wiederblick(h, jetzt: 86_501).punkte.isEmpty)
        let doppelt = h.anwenden(.denkV1(k, .nochmals), zeit: 86_501)
        #expect(!doppelt)
        try fertig(&h, .menge, zeit: 86_510)
        #expect(h.weiterlernen.isEmpty)
        #expect(Wiederblick(h, jetzt: 172_909).punkte.isEmpty)
        let punkte = Wiederblick(h, jetzt: 172_910).punkte
        #expect(punkte.count == 1)
        #expect(punkte.first?.weg == .denk(kennung(h, .menge)))
    }

    @Test func letzteHandlungSortiertUnabhaengigVonDerGeraetezeit() throws {
        var h = Lernreise()
        try sende(&h, .laut, .hilfe, zeit: 250)
        try sende(&h, .wasser, .hilfe, zeit: 150)
        try sende(&h, .laut, .hilfe, zeit: 250)
        #expect(h.weiterlernen.map(\.weg) == [.denk(kennung(h, .laut)), .denk(kennung(h, .wasser))])
        try fertig(&h, .laut, zeit: 250)
        #expect(h.weiterlernen.map(\.weg) == [.denk(kennung(h, .wasser))])
        #expect(Wiederblick(h, jetzt: 249).zeitUnklar)
        #expect(Wiederblick(h, jetzt: 0).punkte.isEmpty)
        #expect(Wiederblick(h, jetzt: Int64.max).punkte.isEmpty)
    }

    @Test func keinUebertragBeimWechselDerKlasseOderDesKantons() throws {
        var h = Lernreise()
        h.anwenden(.profil(.luzern, 3), zeit: 1)
        try sende(&h, .schleife, .hilfe)
        try fertig(&h, .bruch)
        let offen = h.weiterlernen
        let fällig = Wiederblick(h, jetzt: 90_000).punkte
        for (ort, stufe) in [(Reisekanton.bern, 3), (.luzern, 4)] {
            h.anwenden(.profil(ort, stufe), zeit: 101)
            #expect(h.weiterlernen.isEmpty)
            #expect(Wiederblick(h, jetzt: 90_000).punkte.isEmpty)
            try sende(&h, .schleife, .hilfe, zeit: 102)
            #expect(h.weiterlernen.first?.id != offen.first?.id)
        }
        h.anwenden(.profil(.luzern, 3), zeit: 103)
        #expect(h.weiterlernen == offen)
        #expect(Wiederblick(h, jetzt: 90_000).punkte == fällig)
    }

    @Test func laufendeKartenVerdraengenBeideEinstiege() throws {
        var h = Lernreise()
        try fertig(&h, .stelle)
        try sende(&h, .laut, .hilfe)
        #expect(h.weiterlernen.count == 1)
        #expect(Wiederblick(h, jetzt: 86_501).punkte.count == 1)
        h.anwenden(.starten(.mathematik), zeit: 86_501)
        try #require(h.runde != nil)
        #expect(h.weiterlernen.isEmpty)
        #expect(Wiederblick(h, jetzt: 86_501).punkte.isEmpty)
    }

    @Test func neustartErhaeltWegUndFristNurImEigenenBildprofil() throws {
        let pfad = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: pfad) }
        let speicher = try Reisespeicher(basis: pfad, profileID: "hase") { $0.base64EncodedString() }
        let anderes = try Reisespeicher(basis: pfad, profileID: "vogel") { $0.base64EncodedString() }
        var h = try speicher.laden()
        for aktion in [Denkaktion.hilfe, .antwort(0, sicher: false), .weiter, .antwort(nil, sicher: false),
                       .weiter, .hilfe, .antwort(1, sicher: true), .nochmals, .hilfe] {
            let alt = h
            let zeit: Int64 = h.denkbuch.belege.count == 3 ? 86_501 : 100
            try sende(&h, .wasser, aktion, zeit: zeit)
            try speicher.speichern(h, nach: alt)
            let neu = try speicher.laden()
            #expect(neu.weiterlernen == h.weiterlernen)
            #expect(Wiederblick(neu, jetzt: 90_000) == Wiederblick(h, jetzt: 90_000))
            h = neu
        }
        #expect(kennung(h, .wasser).lauf == 2)
        #expect(h.weiterlernen.first?.weg == .denk(kennung(h, .wasser)))
        let fremd = try anderes.laden()
        #expect(fremd.weiterlernen.isEmpty)
        #expect(Wiederblick(fremd, jetzt: 90_000).punkte.isEmpty)
    }
}
