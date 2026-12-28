import Foundation
import Testing
@testable import TaskEngine

struct ZielterminTests: Stationsprobe {
    private let ziel = "ma-1-doppelt"
    private let tag: Int64 = 86_400

    private func plan(_ h: Lernreise, _ zeit: Int64) -> Zieljournal.Empfehlung {
        h.zieljournal.empfehlung(ziel, jetzt: zeit, kanton: h.kanton)
    }

    @discardableResult
    private func antwort(_ h: inout Lernreise, _ teil: Zielweg.Teil, _ zeit: Int64,
                         mitTipp: Bool = false, passend: Bool = true) throws -> Zielweg.Beobachtung {
        let nr = h.zieljournal.nächste(ziel, teil)
        if h.zieljournal.versuch(nr) == nil {
            try #require(h.anwenden(.zielwegV1(nr, .beginnen), zeit: zeit) == true)
        }
        if mitTipp { try #require(h.anwenden(.zielwegV1(nr, .tipp), zeit: zeit) == true) }
        let wert: Zielweg.Fall.Vergleich = passend ? .ziel : .alternative
        try #require(h.anwenden(.zielwegV1(nr, .abgeben(.tastatur(wert))), zeit: zeit) == true)
        return try #require(h.zieljournal.beobachtung(nr))
    }

    @Test func eineSekundeVorDemTerminGeuebtUndDanachMitEchterPause() throws {
        var h = Lernreise()
        try antwort(&h, .üben, 100)
        let ab = 100 + tag
        try antwort(&h, .anwenden, ab - 1)
        #expect(plan(h, ab - 1).ab == ab && !plan(h, ab - 1).fällig)
        #expect(plan(h, ab).fällig)

        let pünktlich = try antwort(&h, .wiederholen, ab)
        #expect(pünktlich.pause == 1 && pünktlich.tage == 1)
        #expect(plan(h, ab).ab == ab + tag)
        let später = try antwort(&h, .anwenden, ab + tag)
        #expect(später.pause == tag && später.tage == 3)
        #expect(plan(h, ab + tag).ab == ab + 4 * tag)
    }

    @Test func spaetesAbsendenErledigtKeineFaelligeUebung() throws {
        var h = Lernreise()
        try antwort(&h, .üben, 100)
        let nr = h.zieljournal.nächste(ziel, .anwenden)
        try #require(h.anwenden(.zielwegV1(nr, .beginnen), zeit: 101) == true)
        let ende = 200 + tag
        let b = try antwort(&h, .anwenden, ende)
        #expect(b.pause == 1 && b.tage == 1)
        #expect(plan(h, ende).ab == 100 + tag && plan(h, ende).fällig)
        let weg = try #require(Zielweg.finden(ziel))
        #expect(h.zieljournal.tagesziel([weg], jetzt: ende)?.wahl.fällig == true)
        var neu = Lernreise()
        for s in h.schritte { try #require(neu.anwenden(s.aktion, zeit: s.zeit) == true) }
        #expect(neu == h && plan(neu, ende) == plan(h, ende))
    }

    @Test func ueberlappendeBlaetterLassenDieDreitagesfristStehen() throws {
        var h = Lernreise()
        let alt = h.zieljournal.nächste(ziel, .wiederholen)
        try #require(h.anwenden(.zielwegV1(alt, .beginnen), zeit: 10) == true)
        try antwort(&h, .üben, 100)
        try antwort(&h, .anwenden, 100 + tag)
        let b = try antwort(&h, .wiederholen, 101 + tag)
        #expect(b.pause == nil && b.tage == 3)
        #expect(plan(h, 101 + tag).ab == 100 + 4 * tag)
    }

    @Test func hilfeUndAbweichungKoennenDenTerminNurVorziehen() throws {
        var h = Lernreise()
        try antwort(&h, .üben, 100)
        try antwort(&h, .anwenden, 100 + tag)
        try antwort(&h, .wiederholen, 110 + tag, mitTipp: true)
        let ab = 110 + 2 * tag
        #expect(plan(h, 110 + tag).ab == ab)
        try antwort(&h, .anwenden, ab - 1, passend: false)
        #expect(plan(h, ab).ab == ab && plan(h, ab).fällig)
    }

    @Test func rueckfrageVerkuerztAbAbgabeUndFruehesUebenErhaeltDieFrist() throws {
        var h = Lernreise()
        try antwort(&h, .üben, 100)
        try antwort(&h, .anwenden, 100 + tag)
        let früh = try antwort(&h, .wiederholen, 110 + tag)
        #expect(plan(h, früh.zeit).ab == 100 + 4 * tag)
        let s = Zielweg.Schritt.probeV1(.einschätzen(.unsicher))
        try #require(h.anwenden(.zielwegV1(früh.id, s), zeit: früh.zeit + 20) == true)
        let ab = früh.zeit + tag
        #expect(plan(h, früh.zeit + 20).ab == ab)
        try antwort(&h, .üben, ab - 1)
        #expect(plan(h, ab).fällig && plan(h, ab).ab == ab)
    }

    @Test func altesBlattVorUhrsprungErledigtKeinenNeuenTermin() throws {
        var h = Lernreise()
        try antwort(&h, .üben, 100)
        try antwort(&h, .anwenden, 101)
        let alt = h.zieljournal.nächste(ziel, .wiederholen)
        try #require(h.anwenden(.zielwegV1(alt, .beginnen), zeit: 500_000) == true)
        try #require(h.anwenden(.profil(.bern, 1), zeit: 10) == true)
        try #require(h.anwenden(.profil(.luzern, 1), zeit: 11) == true)
        #expect(plan(h, 500_000).zeitOffen)
        try antwort(&h, .üben, 200)
        #expect(plan(h, 200).ab == 200 + tag)
        let b = try antwort(&h, .wiederholen, 500_001)
        #expect(b.pause == nil && b.tage == 1)
        #expect(plan(h, b.zeit).ab == 200 + tag && plan(h, b.zeit).fällig)
    }

    @Test func stationsfrageImVerlaufFolgtDerZuerstGezeigtenFassung() throws {
        let wege = Reisekanton.allCases.flatMap { ort in
            (1...6).flatMap { Tagesweg.angebot(ort, klasse: $0) }
        }
        let geändert = wege.filter { $0.station.frage != $0.station.kontrollfrage }
        try #require(!geändert.isEmpty)
        for w in geändert {
            let s = w.station
            for neu in [false, true] {
                var h = Lernreise()
                if h.kanton != w.ort || h.stufe != s.klasse {
                    try #require(h.anwenden(.profil(w.ort, s.klasse), zeit: 10) == true)
                }
                let nr = h.stationen.nächste(w.ort, s.code)
                try vorbereiten(&h, nr, s)
                try setze(&h, nr, neu ? .zurFrageV2 : .zurFrage)
                try setze(&h, nr, .zurück)
                try setze(&h, nr, neu ? .zurFrage : .zurFrageV2)
                try setze(&h, nr, neu ? .auswahlV2(vertauscht: false) : .auswahl)
                try setze(&h, nr, .abgeben(.wahl(s.richtig)))
                let liste = h.zielübersicht(kanton: w.ort, klasse: s.klasse)
                let blick = try #require(liste.first { $0.id == w.id })
                let eintrag = try #require(blick.einträge.first { $0.id == "station" })
                #expect(eintrag.frage == (neu ? s.kontrollfrage : s.frage))
                #expect(eintrag.frage == blick.station?.blatt.fragestellung)
            }
        }
    }
}
