import Foundation
import Testing
@testable import TaskEngine

struct TagesimpulsTests {
    private let ziel = "mathematik-1-paare-zusatz"

    private func station(_ h: inout Lernreise, _ id: Stationsjournal.Kennung,
                         _ schritt: Stationsjournal.Schritt, zeit: Int64 = 100) throws {
        let ok = h.anwenden(.stationV1(id, schritt), zeit: zeit)
        try #require(ok, "\(schritt)")
    }

    private func kontrollfrage(_ h: inout Lernreise, _ w: Tagesweg,
                               passend: Bool = true) throws -> Stationsjournal.Kennung {
        let id = h.stationen.nächste(w.ort, w.station.code)
        let i = try #require(w.station.antworten.indices.first { ($0 == w.station.richtig) == passend })
        for s: Stationsjournal.Schritt in [.öffnen, .zurFrage, .auswahl, .abgeben(.wahl(i))] {
            try station(&h, id, s)
        }
        return id
    }

    @Test func offeneHilfenUndAbschlussOhneAngabeLassenDenTagesvorschlagStehen() throws {
        let w = try #require(Tagesweg.finden(ziel, ort: .luzern))
        var h = Lernreise()
        let id = try kontrollfrage(&h, w)
        let vorher = h.tagesideen([w], jetzt: 100)
        #expect(vorher.first?.art == .knacknuss)
        for s: Stationsjournal.Eigenzug in [.beginnen, .vorlage, .hilfe(1), .festhalten(.offen),
                                           .vergleichen, .ohneAngabe] {
            try station(&h, id, .eigenwegV1(.zuerst, s))
            #expect(h.tagesideen([w], jetzt: 100) == vorher)
        }
        #expect(h.stationen.termin(.luzern, id.code, jetzt: 100) == 86_500)
    }

    @Test func erstDieBestaetigteAngabeFolgtDemModultestAuchBeiGleicherUhrzeit() throws {
        let w = try #require(Tagesweg.finden(ziel, ort: .luzern))
        let m = try #require(Modulfrage.paar(ziel).first)
        for alterVergleich in [false, true] {
            var h = Lernreise()
            let id = try kontrollfrage(&h, w)
            try #require(h.anwenden(.modultestV1(.mathematik, [m.id]), zeit: 100) == true)
            let karte = try #require(h.runde?.karte)
            for a: Lernreise.Aktion in [.wählen(karte.richtig), .prüfen, .beenden] {
                try #require(h.anwenden(a, zeit: 100) == true)
            }
            let vorher = h.tagesideen([w], jetzt: 100)
            #expect(vorher.first?.anlass == .modul && vorher.first?.art == .knacknuss)
            if alterVergleich {
                try station(&h, id, .zweiteÖffnen)
                #expect(h.tagesideen([w], jetzt: 100) == vorher)
                try station(&h, id, .zweiteAngabe(.unsicher))
            } else {
                for s: Stationsjournal.Eigenzug in [.beginnen, .festhalten(.papier), .vergleichen] {
                    try station(&h, id, .eigenwegV1(.zuerst, s))
                    #expect(h.tagesideen([w], jetzt: 100) == vorher)
                }
                try station(&h, id, .eigenwegV1(.zuerst, .einschätzen(.unsicher)))
            }
            let neu = try #require(h.tagesideen([w], jetzt: 100).first)
            #expect(neu.anlass == .station && neu.art == .einstieg)
            #expect(neu.grund.contains(Stationsjournal.Anwendung.unsicher.titel))
            #expect(h.stationen.belege.count == 1 && h.verlauf.count == 1)
            let daten = try JSONEncoder().encode(h.schritte)
            var kopie = Lernreise()
            for s in try JSONDecoder().decode([Lernreise.Schritt].self, from: daten) {
                try #require(kopie.anwenden(s.aktion, zeit: s.zeit) == true)
            }
            #expect(kopie == h)
            #expect(kopie.tagesideen([w], jetzt: 100).first == neu)
            try #require(kopie.anwenden(.profil(.bern, 1), zeit: 101) == true)
            let anderer = try #require(Tagesweg.finden(ziel, ort: .bern))
            #expect(kopie.tagesideen([w, anderer], jetzt: 101).first?.anlass == .start)
        }
    }

    @Test func nachDerPauseZaehlenDieAngabeUndDieHilfenDesJeweiligenVersuchs() throws {
        let w = try #require(Tagesweg.finden(ziel, ort: .luzern))
        var h = Lernreise()
        let id = try kontrollfrage(&h, w)
        for s: Stationsjournal.Eigenzug in [.beginnen, .hilfe(1), .festhalten(.papier),
                                           .vergleichen, .einschätzen(.üben)] {
            try station(&h, id, .eigenwegV1(.zuerst, s))
        }
        let ab = try #require(h.stationen.zweittermin(id, jetzt: 100))
        let vorher = h.tagesideen([w], jetzt: ab)
        #expect(vorher.first?.art == .einstieg)
        for hilfe in [false, true] {
            var neu = h
            try station(&neu, id, .eigenwegV1(.nachPause, .beginnen), zeit: ab)
            if hilfe { try station(&neu, id, .eigenwegV1(.nachPause, .hilfe(1)), zeit: ab) }
            for s: Stationsjournal.Eigenzug in [.festhalten(.erklärt), .vergleichen] {
                try station(&neu, id, .eigenwegV1(.nachPause, s), zeit: ab)
            }
            #expect(neu.tagesideen([w], jetzt: ab) == vorher)
            try station(&neu, id, .eigenwegV1(.nachPause, .einschätzen(.passt)), zeit: ab)
            let idee = try #require(neu.tagesideen([w], jetzt: ab).first)
            #expect(idee.art == (hilfe ? .einstieg : .knacknuss))
            #expect(idee.grund.contains("nach der Pause") && idee.grund.contains(Stationsjournal.Anwendung.passt.titel))
            #expect(neu.stationen.termin(.luzern, id.code, jetzt: ab) == ab)
        }
    }

    @Test func eigeneAngabeErsetztKeineAbweichendeKontrollantwort() throws {
        let w = try #require(Tagesweg.finden(ziel, ort: .luzern))
        var h = Lernreise()
        let id = try kontrollfrage(&h, w, passend: false)
        for s: Stationsjournal.Eigenzug in [.beginnen, .festhalten(.papier), .vergleichen, .einschätzen(.passt)] {
            try station(&h, id, .eigenwegV1(.zuerst, s))
        }
        let idee = try #require(h.tagesideen([w], jetzt: 100).first)
        #expect(idee.art == .einstieg && idee.grund.contains("anderen Antwort"))
        #expect(idee.grund.contains(Stationsjournal.Anwendung.passt.titel))
        #expect(h.stationen.belege.first?.passt == false)
    }

    @Test func ungueltigeAnzeigezeitMachtKeineWortkarteFaellig() throws {
        let s = try #require(Lernstation.finden("FS1E.1.A.1.a"))
        var h = Lernreise()
        try #require(h.anwenden(.profil(.luzern, 6), zeit: 100) == true)
        for r in Sprachjournal.Richtung.allCases {
            let inhalt = Sprachjournal.Inhalt.karte(s.code, r, r == .verstehen ? .gleich : .aufgedeckt)
            let nr = h.sprache.einträge.count + 1
            try #require(h.anwenden(.spracheV1(.luzern, 6, nr, inhalt), zeit: 100) == true)
            for zeit: Int64 in [.min, -1, 0, 99, 253_402_300_800, .max] {
                #expect(h.sprache.stand(s, r, jetzt: zeit) == .zeitUnklar)
            }
            let ab: Int64 = r == .verstehen ? 259_300 : 86_500
            #expect(h.sprache.stand(s, r, jetzt: ab - 1) != .fällig)
            #expect(h.sprache.stand(s, r, jetzt: ab) == .fällig)
            #expect(h.sprache.stand(s, r, jetzt: 253_402_300_799) == .fällig)
        }
    }
}
