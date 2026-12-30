import Foundation
import Testing
@testable import TaskEngine

struct WortterminTests {
    @Test func leereAuswahlUnterscheidetZeitSucheUndRichtung() throws {
        let s = try #require(Lernstation.finden("FS1E.1.A.1.a"))
        var h = Lernreise()
        try schritt(&h, .profil(.luzern, s.klasse), 100)
        try karte(&h, s, .schreiben, .gleich, 200)
        #expect(h.sprache.leereAuswahl([s], richtung: .schreiben, jetzt: 199).contains("unklar"))
        #expect(h.sprache.leereAuswahl([], richtung: .schreiben, jetzt: 199).contains("Kein Treffer"))
        #expect(h.sprache.leereAuswahl([s], richtung: .verstehen, jetzt: 199).contains("gerade"))
        #expect(h.sprache.leereAuswahl([s], richtung: .schreiben, jetzt: 200).contains("gerade"))
    }

    private let tag: Int64 = 86_400

    private func schritt(_ h: inout Lernreise, _ aktion: Lernreise.Aktion, _ zeit: Int64) throws {
        let ok = h.anwenden(aktion, zeit: zeit)
        try #require(ok, "\(aktion) um \(zeit)")
    }

    private func karte(_ h: inout Lernreise, _ s: Lernstation, _ r: Sprachjournal.Richtung,
                       _ wert: Sprachjournal.Abgleich, _ zeit: Int64) throws {
        let a = Lernreise.Aktion.spracheV1(h.kanton, h.stufe, h.sprache.einträge.count + 1,
                                         .karte(s.code, r, wert))
        try schritt(&h, a, zeit)
    }

    @Test func alleWortkartenMitZweiRichtungenUndAllenVergleichspaaren() throws {
        // Unabhängiger Kalender mit festen Fristen. Die zweite Abgabe liegt
        // nach zwölf Stunden oder eine Sekunde vor, auf oder nach dem Termin.
        let werte: [Sprachjournal.Abgleich] = [.gleich, .schreibung, .zeichen, .offen, .aufgedeckt]
        let start: Int64 = 1_000
        var geprüft = 0
        let liste = Lernstation.wortschatz
        try #require(Set(liste.map(\.code)).count == 248)
        for s in liste {
            let k = try #require(s.kanton)
            var grund = Lernreise()
            try schritt(&grund, .profil(k, s.klasse), start)
            for r in Sprachjournal.Richtung.allCases {
                let andere: Sprachjournal.Richtung = r == .verstehen ? .schreiben : .verstehen
                for a in werte {
                    var erst = grund
                    try karte(&erst, s, r, a, start)
                    let ersterTermin: Int64 = a == .gleich ? 260_200 : 87_400
                    for b in werte {
                        let abstand: Int64 = b == .gleich ? 259_200 : 86_400
                        let früh: Int64 = a == .gleich && b != .gleich ? 130_600 : ersterTermin
                        let plan: [(Int64, Int64, Bool)] = [
                            (44_200, früh, a != .gleich || b != .gleich),
                            (ersterTermin - 1, ersterTermin, a != .gleich || b != .gleich),
                            (ersterTermin, ersterTermin + abstand, b != .gleich),
                            (ersterTermin + 1, ersterTermin + 1 + abstand, b != .gleich)
                        ]
                        for (jetzt, fällig, nochmals) in plan {
                            var h = erst
                            try karte(&h, s, r, b, jetzt)
                            let davor: Stationsjournal.Stand = nochmals ? .nochmals : .warten(fällig)
                            let stand = h.sprache.stand(s, r, jetzt: fällig - 1)
                            let amTermin = h.sprache.stand(s, r, jetzt: fällig)
                            guard stand == davor, amTermin == .fällig,
                                  h.sprache.stand(s, andere, jetzt: fällig) == .neu else {
                                Issue.record("\(s.code) · \(r) · \(a) → \(b) um \(jetzt) · vor \(fällig) \(stand), dann \(amTermin)")
                                return
                            }
                            geprüft += 1
                        }
                    }
                }
            }
        }
        #expect(geprüft == 49_600)
    }

    @Test func mehrereFrueheVergleicheErhaltenDasErsteKurzeFenster() throws {
        let s = try #require(Lernstation.finden("FS1E.1.A.1.a"))
        var h = Lernreise()
        try schritt(&h, .profil(.luzern, 6), 100)
        try karte(&h, s, .schreiben, .gleich, 100)
        try karte(&h, s, .schreiben, .zeichen, 200)
        try karte(&h, s, .schreiben, .gleich, 200)
        try karte(&h, s, .schreiben, .aufgedeckt, 201)
        try karte(&h, s, .schreiben, .gleich, 86_599)
        #expect(h.sprache.einträge.count == 5)
        #expect(h.sprache.stand(s, .schreiben, jetzt: 86_599) == .nochmals)
        #expect(h.sprache.stand(s, .schreiben, jetzt: 86_600) == .fällig)
        try karte(&h, s, .schreiben, .gleich, 86_600)
        #expect(h.sprache.stand(s, .schreiben, jetzt: 86_600) == .warten(345_800))
        #expect(h.sprache.stand(s, .schreiben, jetzt: 345_800) == .fällig)
    }

    @Test func gleicheFristBeiAbweichungAmZweitenTagBleibtKurz() throws {
        let s = try #require(Lernstation.finden("FS1E.1.A.1.a"))
        var h = Lernreise()
        try schritt(&h, .profil(.luzern, 6), 123)
        try karte(&h, s, .verstehen, .gleich, 123)
        try karte(&h, s, .verstehen, .offen, 123 + 2 * tag)
        #expect(h.sprache.stand(s, .verstehen, jetzt: 123 + 2 * tag) == .nochmals)
        #expect(h.sprache.stand(s, .verstehen, jetzt: 123 + 3 * tag) == .fällig)
    }

    @Test func rueckblickWechseltKantonKlasseUndRichtungOhneDoppelung() throws {
        let s = try #require(Lernstation.finden("FS1E.1.A.1.a"))
        var h = Lernreise()
        try schritt(&h, .profil(.luzern, s.klasse), 100)
        try karte(&h, s, .verstehen, .schreibung, 100)
        try karte(&h, s, .schreiben, .gleich, 101)
        try schritt(&h, .profil(.luzern, 6), 102)
        try karte(&h, s, .verstehen, .gleich, 103)
        let termin = 100 + tag
        #expect(Wiederblick(h, jetzt: termin - 1).punkte.isEmpty)
        let liste = Wiederblick(h, jetzt: termin).punkte
        #expect(liste.map(\.weg) == [.wort(s.code, .verstehen)])
        let p = try #require(liste.first)
        #expect(p.klasse == 6 && p.kanton == .luzern)
        try schritt(&h, .profil(.bern, 6), termin)
        #expect(!h.verfügbar(p, jetzt: termin))
        #expect(Wiederblick(h, jetzt: termin).punkte.isEmpty)
        try schritt(&h, .profil(.luzern, 6), termin)
        #expect(h.verfügbar(p, jetzt: termin))
        try karte(&h, s, .verstehen, .gleich, termin)
        #expect(!h.verfügbar(p, jetzt: termin))
        let w = Wiederblick(h, jetzt: 101 + 3 * tag)
        #expect(w.punkte.map(\.weg) == [.wort(s.code, .schreiben)])
    }

    @Test func nachZeitwechselNurDieNeuGeuebteRichtungPlanen() throws {
        let s = try #require(Lernstation.finden("FS1E.1.A.1.a"))
        var h = Lernreise()
        try schritt(&h, .profil(.luzern, 6), 999)
        try karte(&h, s, .verstehen, .offen, 1_000)
        try karte(&h, s, .schreiben, .aufgedeckt, 1_001)
        try schritt(&h, .werkstattzeitNeuV1, 500)
        #expect(Wiederblick(h, jetzt: 200_000).zeitUnklar)
        #expect(Wiederblick(h, jetzt: 200_000).punkte.isEmpty)
        try karte(&h, s, .verstehen, .gleich, 501)
        #expect(h.sprache.stand(s, .verstehen, jetzt: 87_400) == .warten(259_701))
        #expect(h.sprache.stand(s, .schreiben, jetzt: 259_701) == .zeitUnklar)
        #expect(Wiederblick(h, jetzt: 259_701).punkte.map(\.weg) == [.wort(s.code, .verstehen)])
    }

    @Test func zeitgrenzenOhneUnbelegteFaelligkeit() throws {
        let s = try #require(Lernstation.finden("FS1E.1.A.1.a"))
        let maxZeit: Int64 = 253_402_300_799
        var h = Lernreise()
        try schritt(&h, .profil(.luzern, 6), 0)
        try karte(&h, s, .verstehen, .offen, 0)
        #expect(h.sprache.stand(s, .verstehen, jetzt: tag) == .zeitUnklar)
        try karte(&h, s, .verstehen, .gleich, 1)
        #expect(h.sprache.stand(s, .verstehen, jetzt: tag) == .warten(259_201))
        try karte(&h, s, .verstehen, .gleich, maxZeit - 3 * tag)
        #expect(h.sprache.stand(s, .verstehen, jetzt: maxZeit - 1) == .warten(maxZeit))
        #expect(h.sprache.stand(s, .verstehen, jetzt: maxZeit) == .fällig)
        try karte(&h, s, .verstehen, .gleich, maxZeit)
        #expect(h.sprache.stand(s, .verstehen, jetzt: maxZeit) == .zeitUnklar)
        #expect(h.sprache.stand(s, .verstehen, jetzt: Int64.max) == .zeitUnklar)
        #expect(h.sprache.stand(s, .verstehen, jetzt: Int64.min) == .zeitUnklar)
    }

    @Test func abgelehnteSchritteAendernWederUhrNochTermin() throws {
        let s = try #require(Lernstation.finden("FS1E.1.A.1.a"))
        var h = Lernreise()
        try schritt(&h, .profil(.luzern, 6), 100)
        try karte(&h, s, .verstehen, .gleich, 100)
        let vorher = h
        let wert = Sprachjournal.Inhalt.karte(s.code, .verstehen, .aufgedeckt)
        for a in [Lernreise.Aktion.spracheV1(.luzern, 6, 1, wert),
                  .spracheV1(.luzern, 6, 3, wert), .spracheV1(.bern, 6, 2, wert),
                  .spracheV1(.luzern, 5, 2, wert)] {
            let ok = h.anwenden(a, zeit: 50)
            #expect(!ok)
            #expect(h == vorher)
        }
        #expect(h.sprache.stand(s, .verstehen, jetzt: 100) == .warten(259_300))
    }

    @Test func neuerLesevorgangStelltBeideTermineAusDenAktionenWiederHer() throws {
        let basis = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: basis) }
        func speicher(_ id: String) throws -> Reisespeicher {
            try Reisespeicher(basis: basis, profileID: id) { $0.base64EncodedString() }
        }
        let s = try #require(Lernstation.finden("FS1E.1.A.1.a"))
        let züge: [Lernreise.Aktion] = [
            .profil(.luzern, 6),
            .spracheV1(.luzern, 6, 1, .karte(s.code, .verstehen, .offen)),
            .spracheV1(.luzern, 6, 2, .karte(s.code, .schreiben, .gleich)),
            .spracheV1(.luzern, 6, 3, .karte(s.code, .verstehen, .gleich)),
            .spracheV1(.luzern, 6, 4, .karte(s.code, .schreiben, .zeichen))
        ]
        var h = try speicher("original").laden()
        for (i, a) in züge.enumerated() {
            let alt = h
            try schritt(&h, a, 100 + Int64(i))
            try speicher("original").speichern(h, nach: alt)
            let neu = try speicher("original").laden()
            #expect(neu == h)
            h = neu
        }
        #expect(h.sprache.stand(s, .verstehen, jetzt: 86_500) == .nochmals)
        #expect(h.sprache.stand(s, .verstehen, jetzt: 86_501) == .fällig)
        #expect(h.sprache.stand(s, .schreiben, jetzt: 86_503) == .nochmals)
        #expect(h.sprache.stand(s, .schreiben, jetzt: 86_504) == .fällig)
        let anderes = try speicher("hase").laden()
        #expect(anderes == Lernreise())
    }

    @Test func listeWechseltSekundengenauZurFaelligenRundeJeRichtung() throws {
        let a = try #require(Lernstation.finden("FS1E.1.A.1.a"))
        let b = try #require(Lernstation.finden("FS1E.1.A.1.b"))
        let auswahl = [a, b]
        var h = Lernreise()
        try schritt(&h, .profil(.luzern, 6), 100)
        try karte(&h, a, .schreiben, .aufgedeckt, 101)
        try karte(&h, a, .verstehen, .gleich, 108)
        try karte(&h, b, .verstehen, .aufgedeckt, 117)
        try karte(&h, b, .verstehen, .gleich, 151)
        let j = h.sprache
        #expect(j.nächsterWechsel(auswahl, richtung: .verstehen, jetzt: 150) == nil)
        #expect(j.nächsterWechsel(auswahl, richtung: .schreiben, jetzt: 151) == 86_501)
        #expect(j.nächsterWechsel(auswahl, richtung: nil, jetzt: 151) == nil)
        #expect(j.nächsterWechsel([a], richtung: .verstehen, jetzt: 151) == 259_308)
        #expect(j.nächsterWechsel(auswahl, richtung: .verstehen, jetzt: 86_516) == 86_517)
        #expect(j.wiederAb(b, richtung: .verstehen, jetzt: 86_516) == 86_517)
        #expect(j.wiederAb(b, richtung: .verstehen, jetzt: 86_517) == nil)
        #expect(j.nächsterWechsel(auswahl, richtung: .verstehen, jetzt: 86_517) == 259_308)
        #expect(j.nächsterWechsel(auswahl, richtung: .verstehen, jetzt: 259_308) == nil)

        func runde(_ jetzt: Int64) -> Wortrunde? {
            Wortrunde(journal: j, ort: .luzern, klasse: 6, fach: .englisch,
                      richtung: .verstehen, auswahl: auswahl, jetzt: jetzt)
        }
        #expect(runde(86_516) == nil)
        let plan = try #require(runde(86_517))
        #expect(plan.karten.map(\.id) == [b.code])
        #expect(plan.karten.first?.wiederholen == true)
        try schritt(&h, .werkstattzeitNeuV1, 110)
        #expect(h.sprache.nächsterWechsel(auswahl, richtung: .verstehen, jetzt: 160) == nil)
    }
}
