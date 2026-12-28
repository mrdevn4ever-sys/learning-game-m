import Testing
import TaskEngine

struct SpurwechselTests {
    private enum Fehler: Error { case keinBefund }

    private func öffnen(_ h: inout Freiheft, _ ziel: String = "mathematik-1-paare-zusatz",
                         ort: Reisekanton = .luzern, zeit: Int64 = 10) throws -> Freiheft.Blatt {
        let f = try #require(Freifrage.finden(ziel))
        let id = h.nächste(ziel, ort: ort)
        let ok = h.anwenden(id, .beginnen, ort: ort, klasse: f.klasse, zeit: zeit)
        try #require(ok)
        return try #require(h.letztes(ziel, ort: ort))
    }

    private func weiter(_ h: inout Freiheft, _ b: Freiheft.Blatt, _ aktion: Freiheft.Schritt,
                         zeit: Int64 = 20) throws -> Freiheft.Blatt {
        let ok = h.anwenden(b.id, aktion, ort: b.id.ort, klasse: b.frage.klasse, zeit: zeit)
        try #require(ok)
        return try #require(h.letztes(b.id.ziel, ort: b.id.ort))
    }

    private func befund(_ b: Freiheft.Blatt, _ wert: String) throws -> Freifrage.Befund {
        guard case .erkannt(let e) = b.frage.prüfen(wert) else { throw Fehler.keinBefund }
        return e
    }

    @Test func keineSpurVorBestaetigungOderBeiVerworfenerAbgabe() throws {
        var h = Freiheft()
        let b = try öffnen(&h)
        let spur = try #require(Antwortspur(blatt: b, eingabe: "5"))
        #expect(spur.anzeigen(auf: b) == nil)
        let a = try befund(b, "5")
        let ok = h.anwenden(b.id, .abgeben(a), ort: .bern, klasse: 1, zeit: 20)
        #expect(!ok)
        let gleich = try #require(h.letztes(b.id.ziel, ort: b.id.ort))
        #expect(gleich == b && spur.anzeigen(auf: gleich) == nil)
        let neu = try weiter(&h, b, .abgeben(a))
        let hinweis = try #require(spur.anzeigen(auf: neu))
        #expect(!hinweis.impuls.isEmpty && neu.darfNachfragen)
        #expect(spur.anzeigen(auf: b) == nil)
    }

    @Test func abweichendeBefundeDesselbenVersuchsBleibenGetrennt() throws {
        for (ziel, a, b) in [
            ("mathematik-1-paare-zusatz", "5", "8"),
            ("deutsch-3-wortbau-v1", "Tasche", "die Tasche"),
            ("deutsch-5-bezug-v1", "Wir warten weil der Bus Verspätung hat.", "Wir warten weil, der Bus Verspätung hat.")
        ] {
            var h = Freiheft()
            let blatt = try öffnen(&h, ziel)
            let links = try #require(Antwortspur(blatt: blatt, eingabe: a))
            let rechts = try #require(Antwortspur(blatt: blatt, eingabe: b))
            var kopie = h
            let x = try weiter(&h, blatt, .abgeben(befund(blatt, a)))
            let y = try weiter(&kopie, blatt, .abgeben(befund(blatt, b)))
            #expect(x.id == y.id && x.beginn == y.beginn && x.abgaben != y.abgaben)
            #expect(links.anzeigen(auf: x) != nil && rechts.anzeigen(auf: x) == nil)
            #expect(rechts.anzeigen(auf: y) != nil && links.anzeigen(auf: y) == nil)
        }
    }

    @Test func richtigeUndUnklareEingabenBleibenOhneSpur() throws {
        var h = Freiheft()
        let zahl = try öffnen(&h)
        let genau = try öffnen(&h, "deutsch-2-nomen-zusatz")
        let wort = try öffnen(&h, "deutsch-3-wortbau-v1")
        let vorher = h
        for (blatt, passt, unklar) in [
            (zahl, " 0001 ", ["1 m", "-1", "1,0", "", "10000"]),
            (genau, "Ba\u{0308}ume", ["Bäume.", "bäume", "Baumhaus"]),
            (wort, " DIE   LAMPE! ", ["eine Laterne", "keine Lampe", "Taschenlampe"])
        ] {
            let richtig = try befund(blatt, passt)
            #expect(richtig.passt)
            #expect(Antwortspur(blatt: blatt, eingabe: passt) == nil)
            for roh in unklar {
                if case .erkannt = blatt.frage.prüfen(roh) { Issue.record("Unklare Eingabe bewertet") }
                #expect(Antwortspur(blatt: blatt, eingabe: roh) == nil)
            }
        }
        #expect(h == vorher)
        #expect(h.blätter.allSatisfy { $0.abgaben.isEmpty })
    }

    @Test func berichtigteAntwortEntferntDieErsteSpur() throws {
        var h = Freiheft()
        let b = try öffnen(&h, "deutsch-2-nomen-zusatz")
        let spur = try #require(Antwortspur(blatt: b, eingabe: "Baume"))
        let eins = try weiter(&h, b, .abgeben(befund(b, "Baume")))
        let hinweis = try #require(spur.anzeigen(auf: eins))
        #expect(hinweis.stelle != nil)
        #expect(Antwortspur(blatt: eins, eingabe: "Bäume") == nil)
        let zwei = try weiter(&h, eins, .abgeben(befund(eins, "Bäume")))
        #expect(zwei.fertig && !zwei.wechsel && zwei.abgaben.map(\.befund.passt) == [false, true])
        #expect(spur.anzeigen(auf: zwei) == nil)
        #expect(Antwortspur(blatt: zwei, eingabe: "Baume") == nil)
    }

    @Test func zweimalDieselbeAbweichungBeiGleicherUhrzeit() throws {
        var h = Freiheft()
        let b = try öffnen(&h)
        let a = try befund(b, "5")
        let erste = try #require(Antwortspur(blatt: b, eingabe: "5"))
        let eins = try weiter(&h, b, .abgeben(a))
        let zweite = try #require(Antwortspur(blatt: eins, eingabe: "5"))
        #expect(erste.anzeigen(auf: eins) != nil && zweite.anzeigen(auf: eins) == nil)
        let zwei = try weiter(&h, eins, .abgeben(a))
        #expect(zwei.fertig && zwei.abgaben.count == 2 && zwei.abgaben.first == zwei.abgaben.last)
        #expect(erste.anzeigen(auf: zwei) == nil && zweite.anzeigen(auf: zwei) != nil)
        #expect(Antwortspur(blatt: zwei, eingabe: "5") == nil)
        let gezeigt = try weiter(&h, zwei, .zeigen)
        #expect(zweite.anzeigen(auf: gezeigt) == nil)
        let ende = try weiter(&h, gezeigt, .einschätzen(.versucht))
        #expect(zweite.anzeigen(auf: ende) == nil)
    }

    @Test func derZweiteImpulsBrauchtGenauDieVorherigeAbgabe() throws {
        var h = Freiheft()
        let b = try öffnen(&h)
        let ursprung = h
        let a = try befund(b, "5")
        let z = try befund(b, "8")
        let eins = try weiter(&h, b, .abgeben(a))
        let spur = try #require(Antwortspur(blatt: eins, eingabe: "8"))
        let zwei = try weiter(&h, eins, .abgeben(z), zeit: 40)
        #expect(spur.anzeigen(auf: zwei) != nil)
        for fall in 0...3 {
            var kopie = ursprung
            if fall == 0 { _ = try weiter(&kopie, b, .hilfe(1)) }
            if fall == 1 { _ = try weiter(&kopie, b, .frageHören) }
            let vor = try weiter(&kopie, b, .abgeben(fall == 2 ? z : a), zeit: fall == 3 ? 21 : 20)
            let nach = try weiter(&kopie, vor, .abgeben(z), zeit: 40)
            #expect(nach.id == zwei.id && nach.beginn == zwei.beginn)
            #expect(nach.abgaben.first != zwei.abgaben.first)
            #expect(nach.abgaben.last?.befund == zwei.abgaben.last?.befund)
            #expect(spur.anzeigen(auf: nach) == nil)
        }
    }

    @Test func rueckfrageVerdecktDieSpurUndLaesstKeineNeueZu() throws {
        var h = Freiheft()
        let b = try öffnen(&h)
        let spur = try #require(Antwortspur(blatt: b, eingabe: "5"))
        let eins = try weiter(&h, b, .abgeben(befund(b, "5")))
        let vorher = try #require(spur.anzeigen(auf: eins))
        let offen = try weiter(&h, eins, .rückfrageV1(.öffnen(.auftrag)))
        #expect(spur.anzeigen(auf: offen) == nil)
        #expect(Antwortspur(blatt: offen, eingabe: "8") == nil)
        let gesprochen = try weiter(&h, offen, .rückfrageV1(.vorlesen(.auftrag)))
        #expect(spur.anzeigen(auf: gesprochen) == nil)
        let zurück = try weiter(&h, gesprochen, .rückfrageV1(.auslassen(.auftrag)))
        #expect(spur.anzeigen(auf: zurück) == vorher)
        let zweite = try #require(Antwortspur(blatt: zurück, eingabe: "8"))
        let zwei = try weiter(&h, zurück, .abgeben(befund(b, "8")))
        #expect(spur.anzeigen(auf: zwei) == nil && zweite.anzeigen(auf: zwei) != nil)
    }

    @Test func selbstvergleichVorUndNachErsterAntwort() throws {
        for mitAbgabe in [false, true] {
            var h = Freiheft()
            let b = try öffnen(&h)
            let spur = try #require(Antwortspur(blatt: b, eingabe: "5"))
            if mitAbgabe {
                let eins = try weiter(&h, b, .abgeben(befund(b, "5")))
                #expect(spur.anzeigen(auf: eins) != nil)
            }
            let ende = try weiter(&h, b, .vergleichen)
            #expect(ende.fertig && ende.selbstVerglichen && !ende.wechsel)
            #expect(spur.anzeigen(auf: ende) == nil)
            #expect(Antwortspur(blatt: ende, eingabe: "5") == nil)
        }
    }

    @Test func kantonBeginnUndWiederholungsnummerTrennenDieVersuche() throws {
        var h = Freiheft()
        let b = try öffnen(&h)
        let spur = try #require(Antwortspur(blatt: b, eingabe: "5"))
        let a = try befund(b, "5")
        let luzern = try weiter(&h, b, .abgeben(a))
        let bernStart = try öffnen(&h, ort: .bern)
        let bern = try weiter(&h, bernStart, .abgeben(a))
        #expect(bern.id.nummer == b.id.nummer && bern.beginn == b.beginn)
        #expect(spur.anzeigen(auf: bern) == nil)
        var anderesHeft = Freiheft()
        let start = try öffnen(&anderesHeft, zeit: 11)
        let später = try weiter(&anderesHeft, start, .abgeben(a))
        #expect(später.id == luzern.id && später.abgaben == luzern.abgaben)
        #expect(spur.anzeigen(auf: später) == nil)
        _ = try weiter(&h, luzern, .vergleichen)
        let neu = try öffnen(&h)
        let wiederholt = try weiter(&h, neu, .abgeben(a))
        #expect(wiederholt.beginn == b.beginn && wiederholt.id.nummer == b.id.nummer + 1)
        #expect(spur.anzeigen(auf: wiederholt) == nil)
        #expect(spur.anzeigen(auf: luzern) != nil)
    }

    @Test func impulsUndZahlBleibenAusBerichtUndProfilHeraus() throws {
        let ziel = "mathematik-1-paare-zusatz"
        var hefte = [Lernreise]()
        for zahl in ["9238", "6247"] {
            var h = Lernreise()
            let id = h.freiheft.nächste(ziel, ort: .luzern)
            try #require(h.anwenden(.freiversuchV1(id, .beginnen), zeit: 10) == true)
            let b = try #require(h.freiheft.letztes(ziel, ort: .luzern))
            let spur = try #require(Antwortspur(blatt: b, eingabe: zahl))
            let a = try befund(b, zahl)
            try #require(h.anwenden(.freiversuchV1(id, .abgeben(a)), zeit: 20) == true)
            let e = try #require(h.freiheft.letztes(ziel, ort: .luzern))
            let hinweis = try #require(spur.anzeigen(auf: e))
            #expect(!e.bericht.contains(zahl) && !e.bericht.contains(hinweis.impuls))
            #expect(!h.bericht().contains(zahl) && !h.bericht().contains(hinweis.impuls))
            hefte.append(h)
        }
        #expect(hefte.first == hefte.last)
        #expect(hefte.first?.bericht() == hefte.last?.bericht())
    }
}
