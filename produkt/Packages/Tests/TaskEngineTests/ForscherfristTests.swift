import Foundation
import Testing
@testable import TaskEngine

struct ForscherfristTests {
    @Test func papierauftragOhneAenderungAnJournalUndFrist() throws {
        for ort in Reisekanton.allCases {
            for f in Forscherfall.alle + Forscherfall.spuren {
                var h = Lernreise()
                if h.kanton != ort || h.stufe != f.klasse {
                    let ok = h.anwenden(.profil(ort, f.klasse), zeit: 1)
                    try #require(ok)
                }
                try runde(&h, f, von: 10, bis: 20)
                let alt = h
                let t = try #require(h.forschen.termin(ort, f.id, jetzt: 21))
                let b = try #require(h.forschen.letzter(ort, f.id))
                let papier = try #require(Papierauftrag(b.runde.fall))
                var weg = Papierweg(papier)
                weg.öffnen(.hilfe)
                weg.umschalten()
                weg.weiterarbeiten()
                weg.öffnen(.zeigen)
                weg.umschalten()
                #expect(weg.vergleich != nil && h == alt)
                #expect(h.forschen.termin(ort, f.id, jetzt: 21) == t)
                #expect(h.forschen.letzter(ort, f.id) == b)
            }
        }
    }

    @Test func zeitwarnungNurInBetroffenerAuswahl() throws {
        let f = try fall()
        let g = try #require(Forscherfall.forschungsfall("spur-2-1-v1"))
        var h = Lernreise()
        try runde(&h, f, von: 100, bis: 110)
        let j = h.forschen
        let unklar = j.auswahl([f], .luzern, jetzt: 109, nurFällige: true)
        #expect(unklar.fälle.isEmpty && unklar.hinweis?.contains("unklar") == true)
        #expect(j.auswahl([g], .luzern, jetzt: 109, nurFällige: true).hinweis?.contains("nichts offen") == true)
        #expect(j.auswahl([], .luzern, jetzt: 109, nurFällige: true).hinweis?.contains("Suchbegriff") == true)
        #expect(j.auswahl([f], .luzern, jetzt: 109, nurFällige: false).fälle == [f])
        let zeit = try #require(j.termin(.luzern, f.id, jetzt: 110))
        let blatt = try #require(j.letzter(.luzern, f.id))
        let alt = h
        var probe = try #require(Forscherprobe(blatt.runde, vertauscht: true))
        probe.wählen(0)
        probe.prüfen()
        probe.erneut()
        probe.wählen(1)
        probe.prüfen()
        #expect(probe.stimmt && h == alt)
        #expect(h.forschen.letzter(.luzern, f.id) == blatt)
        #expect(h.forschen.termin(.luzern, f.id, jetzt: 110) == zeit)
        let bereit = j.auswahl([f], .luzern, jetzt: zeit.ab, nurFällige: true)
        #expect(bereit.fälle == [f] && bereit.hinweis == nil)
    }

    private let tag: Int64 = 86_400
    private let ende: Int64 = 253_402_300_799
    private typealias Auftrag = Forscherjournal.Auftrag

    private func fall() throws -> Forscherfall {
        try #require(Forscherfall.forschungsfall("spur-1-1-v1"))
    }

    private func runde(_ h: inout Lernreise, _ f: Forscherfall, von: Int64, bis: Int64,
                       aufgabe: Auftrag = .verändern) throws {
        let id = h.forschen.einstieg(h.kanton, f.id)
        let i = aufgabe == .idee || aufgabe == .beobachten ? (f.passend + 1) % 3 : f.passend
        let g = aufgabe == .begründen || aufgabe == .beobachten ? (f.grund + 1) % 3 : f.grund
        let w = aufgabe == .übertragen ? (f.folgeindex + 1) % 3 : f.folgeindex
        var züge: [Forscherjournal.Zug] = [.aufdecken(nil)]
        if aufgabe == .selbstVersuchen { züge.append(.hilfe(1)) }
        züge += [.vergleichen(i, g), .weiter, .übertragen(w)]
        for (nr, z) in züge.enumerated() {
            let ok = h.anwenden(.forschenV1(id, nr + 1, z), zeit: nr == 0 ? von : bis)
            try #require(ok)
        }
    }

    @Test func alleFaelleBeideProfileVorUndGenauAmTermin() throws {
        var anzahl = 0
        for k in Reisekanton.allCases {
            for f in Forscherfall.spuren + Forscherfall.alle {
                var h = Lernreise()
                h.anwenden(.profil(k, f.klasse), zeit: 100)
                try runde(&h, f, von: 100, bis: 105, aufgabe: .begründen)
                let ab = 105 + tag
                let alt = try #require(h.forschen.termin(k, f.id, jetzt: 105))
                #expect(alt.ab == ab && alt.bald && alt.anlass == .erster)
                try runde(&h, f, von: 110, bis: 112)
                #expect(h.forschen.stand(k, f.id, jetzt: ab - 1) == .nochmals)
                let kurz = try #require(h.forschen.termin(k, f.id, jetzt: ab - 1))
                #expect(kurz.ab == ab && kurz.anlass == .früher)
                #expect(kurz.hinweis(jetzt: ab - 1).contains("bleibt"))
                var kopie = h
                try runde(&h, f, von: ab - 1, bis: ab + 1, aufgabe: .idee)
                #expect(h.forschen.stand(k, f.id, jetzt: ab + 1) == .fällig)
                #expect(h.forschen.termin(k, f.id, jetzt: ab + 1)?.hinweis(jetzt: ab + 1).contains("jetzt dran") == true)
                try runde(&kopie, f, von: ab, bis: ab + 1)
                let neu = try #require(kopie.forschen.termin(k, f.id, jetzt: ab + 1))
                #expect(neu.ab == ab + 1 + 3 * tag && !neu.bald && neu.anlass == .wiederholt)
                anzahl += 1
            }
        }
        #expect(anzahl == 216)
    }

    @Test func neuerAuftragOhneAlteAntwortFuerJedeHuerde() throws {
        let f = try fall()
        #expect(Set(Auftrag.allCases.map(\.text)).count == 6)
        for a in Auftrag.allCases {
            var h = Lernreise()
            let erstes = h.forschen.einstieg(.luzern, f.id)
            #expect(h.forschen.blatt(erstes)?.auftrag == nil)
            try runde(&h, f, von: 100, bis: 101, aufgabe: a)
            let id = h.forschen.einstieg(.luzern, f.id)
            let b = try #require(h.forschen.blatt(id))
            #expect(b.auftrag == a && b.runde == Forscherrunde(f))
            #expect(h.forschen.blatt(h.forschen.einstieg(.bern, f.id))?.auftrag == nil)
            try runde(&h, f, von: 102, bis: 103)
            #expect(h.forschen.blatt(h.forschen.einstieg(.luzern, f.id))?.auftrag == a)
            try runde(&h, f, von: 300_000, bis: 300_010)
            #expect(h.forschen.blatt(h.forschen.einstieg(.luzern, f.id))?.auftrag == .verändern)
        }
    }

    @Test func folgehilfeVerkuerztUndErneuterErfolgVerdraengtDenAuftragNicht() throws {
        let f = try fall()
        var h = Lernreise()
        try runde(&h, f, von: 100, bis: 100)
        let id = h.forschen.einstieg(.luzern, f.id)
        let züge: [Forscherjournal.Zug] = [.aufdecken(nil), .vergleichen(f.passend, f.grund),
                                          .weiter, .folgehilfe, .übertragen(f.folgeindex)]
        for (i, z) in züge.enumerated() {
            try #require(h.anwenden(.forschenV1(id, i + 1, z), zeit: 300) == true)
        }
        let t = try #require(h.forschen.termin(.luzern, f.id, jetzt: 300))
        #expect(t.anlass == .verkürzt && t.ab == 300 + tag && t.bald)
        #expect(t.hinweis(jetzt: 300).contains("einem Tag"))
        try runde(&h, f, von: 301, bis: 310)
        #expect(h.forschen.abschlüsse.last?.auftrag == .übertragen)
        #expect(h.forschen.abschlüsse.last?.kurzePause == false)
        #expect(Wiederblick(h, jetzt: t.ab - 1).punkte.isEmpty)
        let p = try #require(Wiederblick(h, jetzt: t.ab).punkte.first)
        #expect(p.weg == .forschen(f.id))
        try runde(&h, f, von: t.ab, bis: t.ab)
        #expect(!h.verfügbar(p, jetzt: t.ab))
    }

    @Test func teilrundeUeberNeustartUndKontrollierteUhrkorrektur() throws {
        var h = Lernreise()
        let f = try fall()
        try runde(&h, f, von: 100, bis: 100, aufgabe: .beobachten)
        let id = h.forschen.einstieg(.luzern, f.id)
        try #require(h.anwenden(.forschenV1(id, 1, .aufdecken(nil)), zeit: 101) == true)
        #expect(h.forschen.stand(.luzern, f.id, jetzt: tag + 200) == .offen)
        #expect(h.forschen.termin(.luzern, f.id, jetzt: tag + 200) == nil)
        let daten = try JSONEncoder().encode(h.schritte)
        var neu = Lernreise()
        for s in try JSONDecoder().decode([Lernreise.Schritt].self, from: daten) {
            try #require(neu.anwenden(s.aktion, zeit: s.zeit) == true)
        }
        #expect(neu == h && neu.forschen.blatt(id)?.auftrag == .beobachten)
        let rest: [Forscherjournal.Zug] = [.vergleichen(f.passend, f.grund), .weiter, .übertragen(f.folgeindex)]
        for (nr, z) in rest.enumerated() {
            try #require(neu.anwenden(.forschenV1(id, nr + 2, z), zeit: tag + 200) == true)
            try #require(h.anwenden(.forschenV1(id, nr + 2, z), zeit: nr == 0 ? 80 : 200) == true)
        }
        #expect(neu.forschen.stand(.luzern, f.id, jetzt: tag + 200) == .fällig)
        #expect(h.forschen.stand(.luzern, f.id, jetzt: tag + 200) == .zeitUnklar)
        try runde(&h, f, von: 201, bis: 201)
        #expect(h.forschen.stand(.luzern, f.id, jetzt: 202) == .warten(201 + 3 * tag))
    }

    @Test func darstellbarerAlterTerminBeiSehrSpaeterAbgabe() throws {
        let f = try fall()
        var h = Lernreise()
        try runde(&h, f, von: ende - tag, bis: ende - tag, aufgabe: .idee)
        try runde(&h, f, von: ende - 1, bis: ende)
        #expect(h.forschen.stand(.luzern, f.id, jetzt: ende) == .fällig)
        try runde(&h, f, von: ende, bis: ende)
        #expect(h.forschen.stand(.luzern, f.id, jetzt: ende) == .zeitUnklar)
    }
}
