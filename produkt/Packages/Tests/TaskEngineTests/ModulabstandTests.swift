import Testing
import TaskEngine

struct ModulabstandTests {
    private let ziel = "ma-1-doppelt"
    private let tag: Int64 = 86_400
    private let beide = [Jahresbilanz.Auswahl.grundpaar, .mitAnwendung]

    private func bilanz(_ h: Lernreise, _ zeit: Int64,
                        _ auswahl: Jahresbilanz.Auswahl = .mitAnwendung) throws -> Jahresbilanz {
        try #require(Jahresbilanz(heft: h, fach: .mathematik, jetzt: zeit, auswahl: auswahl))
    }

    private func stand(_ h: Lernreise, _ zeit: Int64,
                       _ auswahl: Jahresbilanz.Auswahl = .mitAnwendung) throws -> Jahresbilanz.Abschnitt {
        let b = try bilanz(h, zeit, auswahl)
        return try #require(b.abschnitte.first { $0.id == ziel })
    }

    private func öffnen(_ h: inout Lernreise, _ variante: String, _ zeit: Int64,
                        _ auswahl: Jahresbilanz.Auswahl = .mitAnwendung) throws {
        let start = try #require(try bilanz(h, zeit, auswahl).einzelfrage(ziel))
        try #require(h.anwenden(start, zeit: zeit) == true)
        try #require(h.runde?.karte?.id == "modul-v1-" + variante + "-" + ziel)
    }

    private func bestätigen(_ h: inout Lernreise, _ zeit: Int64) throws {
        let karte = try #require(h.runde?.karte)
        try #require(h.anwenden(.wählen(karte.richtig), zeit: zeit) == true)
        try #require(h.anwenden(.prüfen, zeit: zeit) == true)
    }

    private func abschliessen(_ h: inout Lernreise, _ zeit: Int64) throws {
        try bestätigen(&h, zeit)
        try #require(h.anwenden(.weiter, zeit: zeit) == true)
        try #require(h.runde?.fertig == true)
        try #require(h.anwenden(.beenden, zeit: zeit) == true)
    }

    private func nachA() throws -> Lernreise {
        var h = Lernreise()
        try öffnen(&h, "A", 90)
        try abschliessen(&h, 100)
        return h
    }

    @Test func spaeteBestaetigungZaehltAbErsterAnzeigeAuchNachFortsetzen() throws {
        let fällig = 100 + tag
        for auswahl in beide {
            for pause in [false, true] {
                var h = try nachA()
                try öffnen(&h, "B", 101, auswahl)
                if pause {
                    try #require(h.anwenden(.beenden, zeit: 102) == true)
                    let weiter = try bilanz(h, fällig, auswahl).start
                    try #require(h.anwenden(weiter, zeit: fällig) == true)
                }
                let offen = try stand(h, fällig, auswahl)
                #expect(offen.abgaben == 1 && offen.abstand == nil)
                try abschliessen(&h, fällig)
                let b = try stand(h, fällig, auswahl)
                #expect(b.abgaben == 2 && b.letzte?.zeit == fällig && b.abstand == 1)
                #expect(b.hinweis.contains("Weniger als ein Tag") && !b.hinweis.contains("Mindestens ein Tag"))
                if auswahl == .mitAnwendung {
                    #expect(b.plan?.fälligAb == fällig && b.plan?.fällig == true)
                    #expect(b.empfehlung == .nachPause)
                }
            }
        }
    }

    @Test func verlaengerungBrauchtEinenVollenTagSeitDerLetztenBestaetigung() throws {
        let fällig = 100 + tag
        var basis = try nachA()
        try öffnen(&basis, "B", 101)
        try abschliessen(&basis, fällig - 1)
        #expect(try stand(basis, fällig).plan?.fällig == true)
        // C erreicht den Termin von A in allen drei Fällen. Erst der Abstand
        // zwischen der Bestätigung von B und dem Öffnen von C verlängert ihn.
        for abstand in [1, tag - 1, tag] {
            var h = basis
            try öffnen(&h, "C", fällig - 1 + abstand)
            let ende = abstand == 1 ? fällig : fällig + tag
            try abschliessen(&h, ende)
            let c = try stand(h, ende)
            let tage = abstand == tag ? 3 : 1
            #expect(c.abstand == abstand && c.plan?.tage == tage)
            #expect(c.plan?.fälligAb == ende + Int64(tage) * tag)
            #expect(c.hinweis.contains("Mindestens ein Tag") == (abstand == tag))
        }
    }

    @Test func uhrwechselInDerPauseLaesstDenAbstandOffen() throws {
        let ende = 100 + tag
        for wechsel: Int64 in [0, 99] {
            var h = try nachA()
            try öffnen(&h, "B", 101)
            let nummer = try #require(h.runde?.nummer)
            try #require(h.anwenden(.beenden, zeit: 102) == true)
            try #require(h.anwenden(.profil(.bern, 1), zeit: wechsel) == true)
            try #require(h.anwenden(.fortsetzen(nummer), zeit: ende) == true)
            try abschliessen(&h, ende)
            for auswahl in beide {
                let b = try stand(h, ende, auswahl)
                #expect(b.abgaben == 2 && b.abstand == nil)
                #expect(b.hinweis.contains("Zeitabstand ist unklar"))
            }
        }
    }

    @Test func dieselbeKarteInBernErsetztNichtDieErsteAnzeigeInLuzern() throws {
        var h = try nachA()
        try öffnen(&h, "B", 101)
        let nummer = try #require(h.runde?.nummer)
        try #require(h.anwenden(.beenden, zeit: 102) == true)
        try #require(h.anwenden(.profil(.bern, 1), zeit: 103) == true)
        let fällig = 100 + tag
        try öffnen(&h, "B", fällig, .grundpaar)
        try abschliessen(&h, fällig)
        let bern = try stand(h, fällig)
        #expect(bern.abgaben == 1 && bern.abstand == nil)
        try #require(h.anwenden(.fortsetzen(nummer), zeit: fällig + 1) == true)
        try abschliessen(&h, fällig + 2)
        for auswahl in beide {
            let luzern = try stand(h, fällig + 2, auswahl)
            #expect(luzern.abgaben == 2 && luzern.abstand == 1)
            #expect(luzern.ausAnderemKanton?.zeit == fällig)
        }
        #expect(try stand(h, fällig + 2).plan?.fälligAb == fällig)
    }

    @Test func folgekarteZaehltErstAbWeiterOderAuslassen() throws {
        let fällig = 100 + tag
        for schritt in [Lernreise.Aktion.weiter, .modulAuslassenV1] {
            var h = try nachA()
            let start = try bilanz(h, 101).start
            try #require(h.anwenden(start, zeit: 101) == true)
            try #require(h.runde?.karten.count == 2)
            if schritt == .weiter { try bestätigen(&h, 102) }
            try #require(h.anwenden(schritt, zeit: fällig) == true)
            try #require(h.runde?.karte?.id == "modul-v1-B-" + ziel)
            try abschliessen(&h, fällig + 5)
            for auswahl in beide {
                let b = try stand(h, fällig + 5, auswahl)
                #expect(b.abstand == tag && b.hinweis.contains("Mindestens ein Tag"))
            }
            let b = try stand(h, fällig + 5)
            #expect(b.plan?.tage == 3 && b.plan?.fälligAb == fällig + 5 + 3 * tag)
        }
    }
}
