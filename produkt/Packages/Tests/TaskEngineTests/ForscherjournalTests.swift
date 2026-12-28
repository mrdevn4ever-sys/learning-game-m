import Foundation
import Testing
@testable import TaskEngine

struct ForscherjournalTests {
    typealias Zug = Forscherjournal.Zug
    typealias Kennung = Forscherjournal.Kennung

    private func fall(_ nr: Int = 1, _ klasse: Int = 1) throws -> Forscherfall {
        try #require(Forscherfall.forschungsfall("spur-\(nr)-\(klasse)-v1"))
    }

    private func schritt(_ h: inout Lernreise, _ id: Kennung, _ zug: Zug,
                         _ zeit: Int64 = 100) throws {
        let b = try #require(h.forschen.blatt(id))
        let ok = h.anwenden(.forschenV1(id, b.schritte + 1, zug), zeit: zeit)
        try #require(ok)
    }

    private func lösen(_ h: inout Lernreise, _ f: Forscherfall, _ zeit: Int64,
                       lösung: Bool = false, folge: Bool = false) throws {
        let id = h.forschen.einstieg(h.kanton, f.id)
        try schritt(&h, id, .aufdecken((f.passend + 1) % 3), zeit)
        if lösung { try schritt(&h, id, .erklärung, zeit) }
        try schritt(&h, id, .vergleichen(f.passend, f.grund), zeit)
        try schritt(&h, id, .weiter, zeit)
        if folge { try schritt(&h, id, .folgehilfe, zeit) }
        try schritt(&h, id, .übertragen(f.folgeindex), zeit)
    }

    @Test func zwoelfBereicheInJederKlasseBeiderKantone() throws {
        let neu = Forscherfall.spuren
        try #require(neu.count == 72)
        #expect(Set(neu.map(\.code)).count == 72)
        let gesamt = neu + Forscherfall.alle
        #expect(Set(gesamt.map(\.id)).count == 108)
        #expect(Set(gesamt.map(\.folgefrage)).count == 108)
        for k in 1...6 {
            for nr in 1...12 {
                let f = try fall(nr, k)
                let s = try #require(Lernstation.finden(f.code))
                #expect(f.klasse == k && f.code.hasPrefix("NMG.\(nr)."))
                #expect(s.befund?.isEmpty == false && s.begriff?.isEmpty == false)
                #expect(!s.wissen.isEmpty && !s.grenze.isEmpty && !s.wechsel.isEmpty && !s.pruefen.isEmpty)
                #expect(s.klasse == k && s.fach == .nmg && !s.parallel && !s.ergänzt)
            }
            for ort in Reisekanton.allCases {
                let gruppe = Forscherfall.forschungsfälle(klasse: k, kanton: ort)
                #expect(gruppe.count == 18)
                #expect(gruppe.filter { $0.fach == .nmg }.count == 14)
                #expect(gruppe.allSatisfy { $0.klasse == k })
            }
        }
    }

    @Test func jedeVermutungMitJederWahlUndBeidenErklaerungen() {
        var zahl = 0
        for f in Forscherfall.spuren + Forscherfall.alle {
            for wahl in [nil, 0, 1, 2] as [Int?] {
                for lösung in [false, true] {
                    var vor = Forscherrunde(f)
                    vor.vermuten(wahl)
                    vor.aufdecken()
                    if lösung { vor.erklären() }
                    for idee in 0...2 {
                        for grund in 0...2 {
                            var r = vor
                            r.deuten(idee)
                            r.begründen(grund)
                            r.vergleichen()
                            let spur: Forscherrunde.Spur = lösung ? .nachErklärung :
                                (wahl == nil ? .ohneVermutung : wahl == idee ? .beibehalten : .geändert)
                            let wert: Forscherrunde.Abgleich = idee == f.passend
                                ? (grund == f.grund ? .beides : .nurIdee)
                                : (grund == f.grund ? .nurGrund : .offen)
                            #expect(r.erster?.spur == spur && r.erster?.abgleich == wert)
                            r.weiter()
                            for vorher in [false, true] {
                                for w in 0...2 {
                                    var z = r
                                    if vorher { z.erklären() }
                                    z.übertragen(w)
                                    z.übertragen((w + 1) % 3)
                                    #expect(z.folge == w && z.folgeErklärt == vorher && z.erster == r.erster)
                                    zahl += 1
                                }
                            }
                        }
                    }
                }
            }
        }
        #expect(zahl == 46_656)
    }

    @Test func gleicherSchlussMitUndOhneVorherigeLoesungImBericht() throws {
        for f in Forscherfall.spuren + Forscherfall.alle {
            for ort in Reisekanton.allCases {
                var h = Lernreise()
                h.anwenden(.profil(ort, f.klasse), zeit: 100)
                try lösen(&h, f, 101)
                try lösen(&h, f, 102, lösung: true)
                try #require(h.forschen.abschlüsse.count == 2)
                let a = h.forschen.abschlüsse[0], b = h.forschen.abschlüsse[1]
                #expect(a.runde.folge == b.runde.folge)
                #expect(a.runde.erster?.spur == .geändert && b.runde.erster?.spur == .nachErklärung)
                #expect(!a.kurzePause && b.kurzePause)
                #expect(a.bericht.contains(Forscherrunde.Spur.geändert.text))
                #expect(!b.bericht.contains(Forscherrunde.Spur.geändert.text))
                #expect(b.bericht.contains(Forscherrunde.Spur.nachErklärung.text))
                #expect(h.weiterlernen.isEmpty && h.verlauf.isEmpty && h.stationen.belege.isEmpty)
            }
        }
    }

    @Test func abweichungLoestPassendeHilfeAusErsterVergleichBleibt() throws {
        let f = try fall()
        for i in 0...2 {
            for g in 0...2 where i != f.passend || g != f.grund {
                var h = Lernreise()
                let id = h.forschen.einstieg(.luzern, f.id)
                try schritt(&h, id, .aufdecken(nil))
                try schritt(&h, id, .vergleichen(i, g))
                let alt = try #require(h.forschen.blatt(id)?.runde.erster)
                #expect(alt.spur == .ohneVermutung && !alt.nachRückmeldung)
                try schritt(&h, id, .überdenken)
                let hürden = (i == f.passend ? 0 : 1) + (g == f.grund ? 0 : 1)
                #expect(h.forschen.blatt(id)?.runde.hilfen == hürden)
                try schritt(&h, id, .erklärung)
                try schritt(&h, id, .vergleichen(f.passend, f.grund))
                try schritt(&h, id, .weiter)
                try schritt(&h, id, .übertragen(f.folgeindex))
                let b = try #require(h.forschen.abschlüsse.last)
                #expect(b.runde.erster == alt && b.vergleiche == 2)
                #expect(b.runde.letzter?.nachRückmeldung == true && b.runde.letzter?.abgleich == .beides)
                #expect(b.runde.letzter?.spur == .nachErklärung && b.kurzePause)
                #expect(b.bericht.contains("nach dem ersten Vergleich"))
                #expect(b.bericht.contains("Keine Vermutung gewählt"))
            }
        }
    }

    @Test func jedeVerfruehteUndDoppelteAktionLaesstDasHeftUnveraendert() throws {
        let f = try fall()
        var h = Lernreise()
        let id = h.forschen.einstieg(.luzern, f.id)
        func ablehnen(_ züge: [Zug]) throws {
            let vorher = h
            let b = try #require(h.forschen.blatt(id))
            for z in züge {
                let ok = h.anwenden(.forschenV1(id, b.schritte + 1, z), zeit: 101)
                #expect(!ok && vorher == h)
            }
        }
        try ablehnen([.aufdecken(-1), .aufdecken(3), .hilfe(1), .erklärung, .vergleichen(1, 1),
                      .folgehilfe, .überdenken, .weiter, .übertragen(0)])
        try schritt(&h, id, .aufdecken(1))
        try ablehnen([.aufdecken(2), .hilfe(0), .hilfe(2), .folgehilfe, .weiter, .übertragen(0),
                      .vergleichen(-1, 2), .vergleichen(2, 3), .vergleichen(Int.max, Int.min)])
        try schritt(&h, id, .hilfe(1))
        try ablehnen([.hilfe(1), .hilfe(3)])
        try schritt(&h, id, .hilfe(2))
        try schritt(&h, id, .erklärung)
        try ablehnen([.erklärung, .hilfe(3)])
        try schritt(&h, id, .vergleichen(f.passend, f.grund))
        try ablehnen([.überdenken, .vergleichen(0, 1), .erklärung, .folgehilfe])
        try schritt(&h, id, .weiter)
        try ablehnen([.weiter, .hilfe(1), .erklärung, .übertragen(-1), .übertragen(3)])
        try schritt(&h, id, .folgehilfe)
        try ablehnen([.folgehilfe])
        try schritt(&h, id, .übertragen(1))
        try ablehnen([.übertragen(1), .übertragen(0), .aufdecken(2), .weiter, .vergleichen(0, 0)])
        #expect(h.forschen.abschlüsse.count == 1)
    }

    @Test func versuchSchrittnummerProfilUndKlasseSindGebunden() throws {
        let f = try fall()
        var h = Lernreise()
        let id = h.forschen.einstieg(.luzern, f.id)
        for nr in [Int.min, 0, 2, Int.max] {
            #expect(h.anwenden(.forschenV1(id, nr, .aufdecken(nil))) == false)
            let falsch = Kennung(.luzern, f.id, nr)
            #expect(h.anwenden(.forschenV1(falsch, 1, .aufdecken(nil))) == false)
        }
        for fremd in [Kennung(.bern, f.id, 1), Kennung(.luzern, "spur-1-2-v1", 1),
                      Kennung(.luzern, "spur-13-1-v1", 1)] {
            #expect(h.anwenden(.forschenV1(fremd, 1, .aufdecken(nil))) == false)
        }
        try schritt(&h, id, .aufdecken(nil))
        #expect(h.anwenden(.forschenV1(id, 1, .hilfe(1))) == false)
        #expect(h.anwenden(.forschenV1(id, 3, .hilfe(1))) == false)
        h.anwenden(.profil(.bern, 1), zeit: 101)
        #expect(h.weiterlernen.isEmpty)
        #expect(h.anwenden(.forschenV1(id, 2, .hilfe(1))) == false)
        #expect(h.forschen.stand(.bern, f.id, jetzt: 150) == .neu)
        try lösen(&h, f, 102)
        h.anwenden(.profil(.luzern, 2), zeit: 103)
        #expect(h.weiterlernen.isEmpty)
        h.anwenden(.profil(.luzern, 1), zeit: 104)
        #expect(h.weiterlernen.first?.weg == .forschen(id))
        #expect(h.forschen.stand(.luzern, f.id, jetzt: 110) == .offen)
        #expect(h.forschen.stand(.bern, f.id, jetzt: 110) == .warten(259_302))
        #expect(h.forschen.einstieg(.bern, f.id).nummer == 2)
    }

    @Test func folgehilfeFalscheWahlUndTippVerkuerzenDieFrist() throws {
        let f = try fall()
        for variante in 0...4 {
            var h = Lernreise()
            let id = h.forschen.einstieg(.luzern, f.id)
            try schritt(&h, id, .aufdecken(f.passend))
            if variante == 0 { try schritt(&h, id, .hilfe(1)) }
            if variante == 1 { try schritt(&h, id, .erklärung) }
            try schritt(&h, id, .vergleichen(f.passend, f.grund))
            try schritt(&h, id, .weiter)
            if variante == 2 { try schritt(&h, id, .folgehilfe) }
            try schritt(&h, id, .übertragen(variante == 3 ? (f.folgeindex+1)%3 : f.folgeindex), 150)
            let ab: Int64 = variante == 4 ? 259_350 : 86_550
            #expect(h.forschen.stand(.luzern, f.id, jetzt: ab - 1) == (variante == 4 ? .warten(ab) : .nochmals))
            #expect(h.forschen.stand(.luzern, f.id, jetzt: ab) == .fällig)
            #expect(h.forschen.abschlüsse.last?.runde.folgeErklärt == (variante == 2))
        }
    }

    @Test func uhrwechselVorUndNachAbgabeUndZeitObergrenze() throws {
        var h = Lernreise()
        let f = try fall()
        try lösen(&h, f, 0)
        #expect(h.forschen.stand(.luzern, f.id, jetzt: 100) == .zeitUnklar)
        let id = h.forschen.einstieg(.luzern, f.id)
        try schritt(&h, id, .aufdecken(nil), 500)
        try schritt(&h, id, .vergleichen(f.passend, f.grund), 300)
        try schritt(&h, id, .weiter, 700)
        try schritt(&h, id, .übertragen(f.folgeindex), 701)
        #expect(h.forschen.stand(.luzern, f.id, jetzt: 702) == .zeitUnklar)
        try lösen(&h, f, 800)
        #expect(h.forschen.stand(.luzern, f.id, jetzt: 799) == .zeitUnklar)
        #expect(h.forschen.stand(.luzern, f.id, jetzt: 801) == .warten(260_000))
        h.anwenden(.profil(.bern, 2), zeit: 600)
        h.anwenden(.profil(.luzern, 1), zeit: 900)
        #expect(h.forschen.stand(.luzern, f.id, jetzt: 1_000) == .zeitUnklar)
        try lösen(&h, f, 253_402_300_790)
        #expect(h.forschen.stand(.luzern, f.id, jetzt: 253_402_300_799) == .zeitUnklar)
    }

    @Test func offeneVorFaelligenUndGetrennteNeustarts() throws {
        var h = Lernreise()
        let f = try fall(), g = try fall(2)
        try lösen(&h, f, 100)
        let gruppe = Forscherfall.forschungsfälle(klasse: 1, kanton: .luzern)
        let k = h.forschen.einstieg(.luzern, g.id)
        try schritt(&h, k, .aufdecken(0), 110)
        let ordnung = h.forschen.sortieren(gruppe, .luzern, jetzt: 300_000)
        #expect(ordnung.first == g && ordnung.dropFirst().first == f)
        let id = h.forschen.einstieg(.luzern, f.id)
        let bereit = try #require(h.forschen.blatt(id))
        #expect(bereit.runde.schritt == .vermuten && bereit.schritte == 0 && id.nummer == 2)
        #expect(bereit.runde.erster == nil && bereit.runde.folge == nil && !bereit.runde.erklärt)
        try schritt(&h, id, .aufdecken(nil), 120)
        #expect(h.weiterlernen.map(\.weg) == [.forschen(id), .forschen(k)])
        #expect(h.forschen.blatt(Kennung(.luzern, f.id, 1)) == nil)
        #expect(h.forschen.abschlüsse.first?.id.nummer == 1)
    }

    @Test func eigenerWegweiserVeraetKeineWahlUndKeinUnfertigerBericht() throws {
        var h = Lernreise()
        let f = try fall(3)
        let id = h.forschen.einstieg(.luzern, f.id)
        try schritt(&h, id, .aufdecken(2))
        try schritt(&h, id, .vergleichen(f.passend, f.grund))
        let weiter = try #require(h.weiterlernen.first)
        #expect(!weiter.hinweis.contains(f.gruende[f.grund]))
        #expect(!weiter.titel.contains(f.beobachtung))
        #expect(h.bericht(teile: [.stationen]) == nil)
        let vergleich = try #require(h.forschen.blatt(id))
        #expect(vergleich.bericht.isEmpty)
        #expect(vergleich.vertiefung == vergleich.hinweis)
        try schritt(&h, id, .weiter)
        let offen = try #require(h.forschen.blatt(id))
        #expect(offen.vertiefung == offen.hinweis)
        try schritt(&h, id, .übertragen(f.folgeindex))
        let fertig = try #require(h.forschen.blatt(id))
        #expect(fertig.vertiefung != fertig.hinweis)
        let text = try #require(h.bericht(teile: [.stationen]))
        #expect(text.contains(f.titel) && text.contains(f.beobachtung) && text.contains(f.grenze))
        #expect(text.contains(f.gruende[f.grund]) && text.contains(f.folgeideen[f.folgeindex]))
        #expect(h.bericht(teile: [.sprachen]) == nil)
        #expect(h.berichtsposten.map(\.id) == [.stationen])
        #expect(h.berichtsposten.first?.anzahl == 1)
    }

    @Test func nachJedemSchrittNeuLadenUndAnderesBildprofilBleibtLeer() throws {
        let basis = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: basis) }
        func speicher(_ profil: Bildprofil) throws -> Reisespeicher {
            try Reisespeicher(basis: basis, profileID: profil.rawValue) { $0.base64EncodedString() }
        }
        let f = try fall()
        let id = Kennung(.luzern, f.id, 1)
        let züge: [Zug] = [.aufdecken(0), .hilfe(1), .erklärung, .vergleichen((f.passend+1)%3, f.grund),
                           .überdenken, .hilfe(2), .vergleichen(f.passend, f.grund), .weiter, .folgehilfe,
                           .übertragen(f.folgeindex)]
        var h = try speicher(.fuchs).laden()
        for (index, zug) in züge.enumerated() {
            let alt = h
            try schritt(&h, id, zug, Int64(index + 1))
            try speicher(.fuchs).speichern(h, nach: alt)
            let neu = try speicher(.fuchs).laden()
            #expect(neu == h)
            let b = try #require(neu.forschen.blatt(id))
            #expect(b.schritte == index + 1)
            #expect(neu.weiterlernen.isEmpty == b.fertig)
            #expect(neu.forschen.abschlüsse.isEmpty == !b.fertig)
            #expect(try speicher(.hase).laden() == Lernreise())
            h = neu
        }
        let b = try #require(h.forschen.abschlüsse.first)
        #expect(b.runde.erster?.spur == .nachErklärung)
        #expect(b.runde.erster?.abgleich == .nurGrund)
        #expect(b.runde.letzter?.abgleich == .beides)
        #expect(b.runde.folgeErklärt && b.kurzePause && b.vergleiche == 2)
        #expect(h.bericht().contains(f.grenze))
    }

    @Test func abschlussBleibtBeimNaechstenVersuchUndDerTransferGetrennt() throws {
        let f = try fall(12)
        var h = Lernreise()
        try lösen(&h, f, 1)
        let vorher = try #require(h.forschen.abschlüsse.first)
        let id = h.forschen.einstieg(.luzern, f.id)
        try schritt(&h, id, .aufdecken(nil))
        try schritt(&h, id, .vergleichen(f.passend, f.grund))
        try schritt(&h, id, .weiter)
        try schritt(&h, id, .folgehilfe)
        try schritt(&h, id, .übertragen(f.folgeindex))
        #expect(h.forschen.abschlüsse.first == vorher)
        #expect(h.forschen.abschlüsse.count == 2)
        let neu = try #require(h.forschen.abschlüsse.last)
        #expect(neu.id.nummer == 2 && neu.runde.erster?.spur == .ohneVermutung)
        #expect(neu.bericht.contains("Erklärung vorher geöffnet"))
        #expect(!vorher.bericht.contains("Erklärung vorher geöffnet"))
        #expect(neu.vertiefung != vorher.vertiefung)
    }

    @Test func keineForscherwahlInOffenerKartenrunde() throws {
        let f = try fall()
        var h = Lernreise()
        let start = h.anwenden(.starten(.mathematik), zeit: 100)
        try #require(start && h.runde != nil)
        let vorher = h
        #expect(h.anwenden(.forschenV1(Kennung(.luzern, f.id, 1), 1, .aufdecken(1)), zeit: 101) == false)
        #expect(h == vorher)
    }
}
