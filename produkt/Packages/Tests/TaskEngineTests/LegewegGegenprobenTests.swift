import TaskEngine
import Testing

/// Offene Gegenproben mit festen Erwartungen aus den Aufgaben. Die
/// Sollwerte werden weder aus dem Plättchenbild noch aus dem Bericht erzeugt.
struct LegewegGegenprobenTests {
    private func ausführen(_ h: inout Lernreise, _ aktionen: [Legeweg.Aktion],
                           zeit: Int64 = 100) throws {
        for aktion in aktionen {
            try #require(h.anwenden(.legewegV1(aktion), zeit: zeit) == true)
        }
    }

    private func eintrag(_ aktionen: [Legeweg.Aktion]) throws -> Legeweg.Eintrag {
        var h = Lernreise()
        try ausführen(&h, [.öffnen(.start)] + aktionen)
        try #require(h.legeeinträge.count == 1)
        let e = try #require(h.legeweg?.abgabe)
        #expect(h.legeeinträge.first == e)
        #expect(e.aufgabe == .start && e.kanton == .luzern && e.zeit == 100)
        #expect(h.verlauf.isEmpty && h.kapitelnotizen.isEmpty)
        return e
    }

    @Test func gleicheZahlBelegtWederDasBildNochDieEingabeart() throws {
        for art: Legeweg.Eingabe in [.tastatur, .blatt, .vorschlag, .korrigiert] {
            let e = try eintrag([.bestätigen(15, art)])
            #expect(e.zahl == 15 && e.eingabe == art)
            #expect(e.vergleich.zahlPasst == true && e.vergleich.bild == .frei)
            #expect(!e.vorgezeigt && !e.tipp)
            #expect(e.text.contains("berichtigt") == (art == .korrigiert))
        }
    }

    @Test func berichtigungIstGenauEineAbgabeUndKeineFalscheVorantwort() throws {
        var h = Lernreise()
        try ausführen(&h, [.öffnen(.start), .bestätigen(15, .korrigiert)])
        let belegt = try #require(h.legeeinträge.first)
        #expect(belegt.zahl == 15 && belegt.vergleich.zahlPasst == true)
        #expect(belegt.eingabe == .korrigiert && belegt.text.contains("berichtigt"))
        let vorher = h
        for aktion: Legeweg.Aktion in [.bestätigen(16, .tastatur), .bestätigen(15, .korrigiert),
                                      .mengen(8, 7), .hoch, .zurück, .tipp, .vormachen, .öffnen(.zug)] {
            #expect(h.anwenden(.legewegV1(aktion), zeit: 101) == false)
            #expect(h == vorher)
        }
        try ausführen(&h, [.schliessen], zeit: 102)
        #expect(h.legeweg == nil && h.legeeinträge == [belegt])
        #expect(!h.bericht().contains("16"))
    }

    @Test func gleicheVierzehnUnterschiedlicheAusgangsmengen() throws {
        let ohneBild = try eintrag([.bestätigen(14, .tastatur)])
        let zweiSiebener = try eintrag([.mengen(7, 7), .bestätigen(14, .tastatur)])
        let achtUndSieben = try eintrag([.mengen(8, 7), .bestätigen(14, .tastatur)])
        let geordnet = try eintrag([.mengen(8, 7), .hoch, .hoch, .bestätigen(14, .tastatur)])
        for e in [ohneBild, zweiSiebener, achtUndSieben, geordnet] {
            #expect(e.vergleich.zahlPasst == false)
        }
        #expect(ohneBild.vergleich.bild == .frei)
        #expect(zweiSiebener.vergleich.bild == .mengenPrüfen)
        #expect(achtUndSieben.vergleich.bild == .gelegt)
        #expect(geordnet.vergleich.bild == .zehn(5))
        let andereZahl = try eintrag([.mengen(7, 7), .bestätigen(15, .tastatur)])
        #expect(andereZahl.vergleich.zahlPasst == true && andereZahl.vergleich.bild == .mengenPrüfen)
    }

    @Test func andererWegUndFehlendeZahlBleibenSichtbar() throws {
        let doppelt = try eintrag([.mengen(8, 7), .daneben, .bestätigen(15, .tastatur)])
        #expect(doppelt.vergleich.bild == .doppelt(7, 1) && doppelt.vergleich.zahlPasst == true)
        let ohneZahl = try eintrag([.mengen(8, 7), .hoch, .hoch, .bestätigen(nil, .ohneZahl)])
        #expect(ohneZahl.zahl == nil && ohneZahl.vergleich.zahlPasst == nil)
        #expect(ohneZahl.vergleich.bild == .zehn(5) && ohneZahl.text.contains("Zehner"))
        let unten = try eintrag([.mengen(8, 7), .runter, .runter, .runter, .bestätigen(15, .tastatur)])
        #expect(unten.vergleich.bild == .zehn(5) && unten.vergleich.zahlPasst == true)
        let offen = try eintrag([.mengen(8, 7), .hoch, .bestätigen(nil, .ohneZahl)])
        #expect(offen.vergleich.bild == .anders && offen.vergleich.zahlPasst == nil)
    }

    @Test func vorzeigenVerlegtKeineEigenenPlaettchenUndZurueckBehaeltDieHilfe() throws {
        var h = Lernreise()
        try ausführen(&h, [.öffnen(.start), .mengen(8, 7), .hoch])
        let vorher = try #require(h.legeweg?.bild)
        try ausführen(&h, [.vormachen])
        #expect(h.legeweg?.bild == vorher && h.legeeinträge.isEmpty)
        try ausführen(&h, [.zurück, .hoch, .hoch, .bestätigen(15, .tastatur)])
        let demo = try #require(h.legeweg?.abgabe)
        let tipp = try eintrag([.mengen(8, 7), .tipp, .hoch, .hoch, .bestätigen(15, .tastatur)])
        let frei = try eintrag([.mengen(8, 7), .hoch, .hoch, .bestätigen(15, .tastatur)])
        for e in [demo, tipp, frei] {
            #expect(e.vergleich.bild == .zehn(5) && e.vergleich.zahlPasst == true)
            #expect(e.text.contains("Zehner"))
        }
        #expect(demo.vorgezeigt && demo.text.contains("vorgezeigt"))
        #expect(tipp.tipp && tipp.text.contains("Tipp") && !tipp.vorgezeigt)
        #expect(!frei.tipp && !frei.vorgezeigt)
        #expect(demo.text != frei.text && tipp.text != frei.text)
    }

    @Test func ungueltigeAngabenHinterlassenKeineSpur() throws {
        var h = Lernreise()
        try ausführen(&h, [.öffnen(.start)])
        let ursprung = h
        for aktion: Legeweg.Aktion in [.mengen(-1, 7), .mengen(8, 11), .bestätigen(-1, .tastatur),
                                      .bestätigen(100, .blatt), .bestätigen(15, .ohneZahl),
                                      .bestätigen(nil, .ohneZahl), .bestätigen(nil, .tastatur),
                                      .bestätigen(nil, .blatt), .bestätigen(nil, .vorschlag),
                                      .bestätigen(nil, .korrigiert)] {
            #expect(h.anwenden(.legewegV1(aktion), zeit: 101) == false)
            #expect(h == ursprung)
        }
        try ausführen(&h, [.mengen(8, 7), .schliessen], zeit: 102)
        #expect(h.legeeinträge.isEmpty && h.legeweg == nil)
        for zahl in [0, 99] {
            let e = try eintrag([.bestätigen(zahl, .tastatur)])
            #expect(e.zahl == zahl && e.vergleich.zahlPasst == false)
        }
    }

    @Test func neueDarstellungUndProfilUebernehmenKeineVorbelegung() throws {
        var h = Lernreise()
        try ausführen(&h, [.öffnen(.start), .mengen(8, 7), .vormachen, .hoch, .hoch,
                          .bestätigen(15, .blatt), .schliessen])
        try #require(h.anwenden(.profil(.bern, 1), zeit: 101) == true)
        let fälle: [(Legeweg.Aufgabe, Int, Int, Int)] = [
            (.wechsel, 9, 6, 15), (.zug, 8, 5, 13), (.kleiner, 7, 5, 12), (.anschluss, 8, 6, 14)
        ]
        for (aufgabe, a, b, soll) in fälle {
            try ausführen(&h, [.öffnen(aufgabe)], zeit: 103)
            let aktiv = try #require(h.legeweg)
            #expect(aktiv.abgabe == nil && aktiv.bild.oben == 0 && aktiv.bild.unten == 0)
            try ausführen(&h, [.mengen(a, b), .bestätigen(soll, .tastatur), .schliessen], zeit: 103)
            let e = try #require(h.legeeinträge.last)
            #expect(e.aufgabe == aufgabe && e.kanton == .bern)
            #expect(!e.tipp && !e.vorgezeigt)
            #expect(e.vergleich.zahlPasst == true && e.vergleich.bild == .gelegt)
        }
        #expect(h.legeeinträge.count == 5 && h.legeeinträge.first?.kanton == .luzern)
        try #require(h.anwenden(.profil(.bern, 2), zeit: 104) == true)
        #expect(h.anwenden(.legewegV1(.öffnen(.start)), zeit: 105) == false)
    }

    @Test func zweiGleicheGruppenOhneErfundenenRest() throws {
        for (aufgabe, menge) in [(Legeweg.Aufgabe.kleiner, 6), (.anschluss, 7)] {
            for zahl in [nil, menge * 2, menge * 2 - 1] as [Int?] {
                var h = Lernreise()
                try ausführen(&h, [.öffnen(aufgabe), .bereitstellen, .runter,
                                    .bestätigen(zahl, zahl == nil ? .ohneZahl : .tastatur)])
                let e = try #require(h.legeeinträge.last)
                #expect(e.vergleich.bild == .doppelt(menge, 0))
                #expect(e.text.contains("\(menge) + \(menge)."))
                for s in [e.vergleich.text, e.rückfrage, e.text] {
                    #expect(!s.contains("Rest") && !s.contains("daneben") && !s.contains("noch 0"))
                }
            }
        }
    }

    @Test func nebenGruppeNichtBeimZaehlenUeberspringen() throws {
        for n in 1...8 {
            let davor = [Legeweg.Aktion.mengen(8, 7)] + Array(repeating: .daneben, count: n)
            let e = try eintrag(davor + [.bestätigen(15 - n, .tastatur)])
            #expect(e.rückfrage.contains("zusammen sind es \(15 - n).") && e.rückfrage.contains("daneben"))
            let f = try eintrag(davor + [.bestätigen(1, .tastatur)])
            #expect(f.rückfrage.contains("daneben") && !f.rückfrage.contains("zusammen sind es"))
            let ok = try eintrag(davor + [.bestätigen(15, .tastatur)])
            #expect(ok.vergleich.zahlPasst == true && !ok.rückfrage.contains("Zähle sie dazu"))
        }
    }

    @Test func hilfebilderBleibenGetrenntUndVollstaendig() throws {
        let soll: [(Legeweg.Aufgabe, Int, Int, Int, Int, Int)] = [
            (.start, 8, 7, 7, 1, 1), (.wechsel, 9, 6, 6, 3, 3), (.zug, 8, 5, 5, 3, 3),
            (.kleiner, 7, 5, 6, 0, 1), (.anschluss, 8, 6, 7, 0, 1)
        ]
        for (aufgabe, a, b, gleich, rest, markiert) in soll {
            for hilfe in Legeweg.Hilfe.allCases {
                var h = Lernreise()
                try ausführen(&h, [.öffnen(aufgabe), .mengen(a, b), .hoch])
                let alt = try #require(h.legeweg?.bild)
                try ausführen(&h, [.hilfe(hilfe)])
                #expect(h.legeweg?.bild == alt && h.legeeinträge.isEmpty)
                #expect(h.anwenden(.legewegV1(.hilfe(hilfe)), zeit: 100) == false)
                let p = hilfe.vorlage(aufgabe), m = hilfe.umrandet(aufgabe)
                #expect(p.oben + p.unten + p.daneben == a + b)
                if hilfe == .paarbeispiel {
                    #expect(p.oben == gleich && p.unten == gleich && p.daneben == rest)
                    #expect(hilfe.text(aufgabe).contains("= \(a + b).") && m.oben + m.unten == 0)
                } else {
                    #expect(p.oben == a && p.unten == b && p.daneben == 0)
                    #expect(m.oben == (hilfe == .gleich ? markiert : 0))
                    #expect(m.unten == (hilfe == .zehn ? 10 - a : 0))
                    #expect(!hilfe.text(aufgabe).contains("\(a + b)"))
                }
                try ausführen(&h, [.bestätigen(nil, .ohneZahl)])
                let e = try #require(h.legeeinträge.last)
                #expect(e.mitHilfe && e.hilfen == [hilfe] && e.vorDemZug == [])
                #expect(e.text.contains("nach der letzten noch sichtbaren Verschiebung"))
                #expect(!e.text.contains("weder Tipp") && e.bild == alt)
                try ausführen(&h, [.nochmals, .bestätigen(a + b, .tastatur)])
                #expect(h.legeeinträge.last?.hilfeZuvor == true)
            }
        }
    }

    @Test func ruecknahmeErhaeltHilfeUndDieZeitDesWirksamenZugs() throws {
        var h = Lernreise()
        try ausführen(&h, [.öffnen(.start)])
        #expect(h.anwenden(.legewegV1(.rückgängig), zeit: 100) == false)
        try ausführen(&h, [.mengen(8, 7), .hilfe(.gleich), .daneben, .hilfe(.zehn),
                            .tipp, .vormachen, .daneben, .zurück, .rückgängig, .rückgängig,
                            .bestätigen(15, .tastatur)])
        let e = try #require(h.legeeinträge.last)
        #expect(e.bild.daneben == 1 && e.rücknahmen == 2)
        #expect(e.hilfen == [.gleich, .zehn] && e.vorDemZug == [.gleich])
        #expect(e.nachTipp == false && e.nachBeispiel == false)
        #expect(e.text.contains("zur Zehn nach der letzten") && e.text.contains("Gruppen vor der letzten"))
        #expect(h.anwenden(.legewegV1(.rückgängig), zeit: 100) == false)
        try ausführen(&h, [.nochmals])
        #expect(h.legeweg?.kannRückgängig == false)
        try ausführen(&h, [.bereitstellen, .rückgängig, .mengen(8, 7), .hilfe(.zehn), .hoch, .hoch,
                            .bestätigen(nil, .ohneZahl)])
        let neu = try #require(h.legeeinträge.last)
        #expect(neu.bereitgestellt && neu.bild.oben == 10 && neu.vorDemZug == [.zehn])
        #expect(neu.text.contains("zur Zehn vor der letzten"))
    }

    @Test func jederMaterialzugIstEinzelnUmkehrbar() throws {
        for a in Legeweg.Aufgabe.allCases {
            let (oben, unten) = a.runde.mengen
            for zug: Legeweg.Aktion in [.hoch, .runter, .daneben] {
                var h = Lernreise()
                try ausführen(&h, [.öffnen(a)])
                var bilder = [Legeprobe]()
                func material(_ aktion: Legeweg.Aktion) throws {
                    bilder.append(try #require(h.legeweg?.bild))
                    try ausführen(&h, [aktion])
                }
                try material(.mengen(1, 0))
                try material(.bereitstellen)
                let anzahl = zug == .hoch ? 10 - oben : (zug == .runter ? 10 - unten : oben)
                for _ in 0..<anzahl { try material(zug) }
                #expect(h.anwenden(.legewegV1(zug), zeit: 100) == false)
                try material(.zurück)
                try material(.mengen(2, 2))
                for bild in bilder.reversed() {
                    try ausführen(&h, [.rückgängig])
                    #expect(h.legeweg?.bild == bild)
                }
                #expect(h.legeweg?.kannRückgängig == false && h.legeeinträge.isEmpty)
            }
        }
    }
}
