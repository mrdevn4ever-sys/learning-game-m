import Foundation
import Testing
@testable import TaskEngine

struct KompassabstandTests {
    private let t: Int64 = 1_800_000_000
    private let tag: Int64 = 86_400

    private func ausführen(_ h: inout Lernreise, _ aktionen: [Lernreise.Aktion], um zeit: Int64) throws {
        for a in aktionen {
            try #require(h.anwenden(a, zeit: zeit) == true)
        }
    }

    private func antworten(_ h: inout Lernreise, um zeit: Int64) throws {
        let k = try #require(h.runde?.karte)
        try ausführen(&h, [.wählen(k.richtig), .prüfen, .weiter], um: zeit)
    }

    @discardableResult
    private func runde(_ h: inout Lernreise, _ start: Lernreise.Aktion, um zeit: Int64) throws -> Reisekarte {
        try ausführen(&h, [start], um: zeit)
        let erste = try #require(h.runde?.karte)
        while h.runde?.karte != nil { try antworten(&h, um: zeit) }
        try ausführen(&h, [.beenden], um: zeit)
        return erste
    }

    private func stand(_ h: Lernreise, _ k: Reisekarte, um zeit: Int64) throws -> Lernkompass.Thema {
        let lektion = try #require(Lernmaterial.zurKarte(k))
        return try #require(Lernkompass(heft: h, jetzt: zeit).themen.first { $0.id == lektion.id })
    }

    @Test func frueheBekannteFrageLaesstDenTerminStehen() throws {
        var h = Lernreise()
        let k = try runde(&h, .fachrunde(.deutsch), um: t)
        try runde(&h, .kompass(k.id), um: t + 23 * 3_600)
        let davor = try stand(h, k, um: t + tag - 1)
        #expect(davor.abgaben == 2 && davor.begegnung == .gleicheFrage)
        #expect(!davor.fällig && davor.fälligAb == t + tag)
        #expect(try stand(h, k, um: t + tag).fällig)

        try runde(&h, .kompass(k.id), um: t + tag)
        let danach = try stand(h, k, um: t + tag)
        #expect(danach.abstand == 3_600 && danach.intervallInTagen == 1)
        #expect(!danach.fällig && danach.fälligAb == t + 2 * tag)
    }

    @Test func anzeigeEntscheidetAuchWennBeideAntwortenGleichzeitigBestaetigtWerden() throws {
        var h = Lernreise()
        let k = try runde(&h, .klassenmathe, um: t)
        var pünktlich = h
        try ausführen(&h, [.kompass(k.id)], um: t + tag - 1)
        let neu = try #require(h.runde?.karte)
        #expect(neu.frage != k.frage)
        // Auch ohne frühzeitige Wahl war die Frage bereits zu sehen.
        try antworten(&h, um: t + tag)
        try ausführen(&h, [.beenden], um: t + tag)
        let früh = try stand(h, k, um: t + tag)
        #expect(früh.abstand == tag - 1 && früh.intervallInTagen == 1)
        #expect(früh.fällig && früh.fälligAb == t + tag)

        let frisch = try runde(&pünktlich, .kompass(k.id), um: t + tag)
        #expect(frisch == neu)
        let passend = try stand(pünktlich, k, um: t + tag)
        #expect(passend.abstand == tag && passend.intervallInTagen == 3)
        #expect(!passend.fällig && passend.fälligAb == t + 4 * tag)
    }

    @Test func pauseProfilwechselUndJournalBehaltenDieErsteAnzeige() throws {
        var h = Lernreise()
        let k = try runde(&h, .klassenmathe, um: t)
        try ausführen(&h, [.kompass(k.id)], um: t + 1)
        let r = try #require(h.runde)
        let karte = try #require(r.karte)
        try ausführen(&h, [.wählen(karte.richtig), .beenden, .profil(.bern, 3)], um: t + 2)
        try runde(&h, .fachrunde(.franzoesisch), um: t + 3)
        try ausführen(&h, [.fortsetzen(r.nummer), .prüfen, .weiter, .beenden], um: t + tag)
        #expect(h.kanton == .luzern && h.stufe == 1)
        let daten = try JSONEncoder().encode(h.schritte)
        #expect(!String(decoding: daten, as: UTF8.self).contains("anzeigeSchritt"))
        var erneut = Lernreise()
        for s in try JSONDecoder().decode([Lernreise.Schritt].self, from: daten) {
            #expect(erneut.runde?.karte?.id == s.karte)
            try ausführen(&erneut, [s.aktion], um: s.zeit)
        }
        #expect(erneut == h)
        let thema = try stand(erneut, k, um: t + tag)
        #expect(thema.abstand == 1 && thema.fällig && thema.intervallInTagen == 1)
    }

    @Test func spaetereKarteZaehltErstAbWeiter() throws {
        var h = Lernreise()
        let k = try runde(&h, .klassenmathe, um: t)
        // Die dritte Karte der zweiten Runde ist wieder eine Summe.
        try ausführen(&h, [.klassenmathe], um: t + 1)
        try antworten(&h, um: t + 2)
        try antworten(&h, um: t + tag)
        let neu = try #require(h.runde?.karte)
        #expect(neu.frage != k.frage && Lernmaterial.zurKarte(neu)?.id == Lernmaterial.zurKarte(k)?.id)
        try antworten(&h, um: t + tag + 5)
        try ausführen(&h, [.beenden], um: t + tag + 5)
        let thema = try stand(h, k, um: t + tag + 5)
        #expect(thema.abstand == tag && thema.intervallInTagen == 3)
        #expect(thema.fälligAb == t + 4 * tag + 5)
    }

    @Test func sortierungNimmtDenFruehestenTerminAuchNachFreiemUeben() throws {
        var h = Lernreise()
        try ausführen(&h, [.fachrunde(.deutsch)], um: t)
        let r = try #require(h.runde)
        for i in r.karten.indices { try antworten(&h, um: t + Int64(i * 10)) }
        try ausführen(&h, [.beenden], um: t + 20)
        try runde(&h, .kompass(r.karten[0].id), um: t + 30)
        let jetzt = t + tag + 30
        let plan = Lernkompass(heft: h, jetzt: jetzt)
        #expect(plan.themen.filter(\.fällig).count == 3)
        #expect(plan.vorschlag?.grund == .nachAbstand)
        #expect(plan.vorschlag?.aktion == .kompass(r.karten[0].id))
        try runde(&h, .kompass(r.karten[0].id), um: jetzt)
        #expect(Lernkompass(heft: h, jetzt: jetzt).vorschlag?.aktion == .kompass(r.karten[1].id))
    }

    @Test func eineSekundeSeitDemUebenIstKeinTagAbstand() throws {
        var h = Lernreise()
        let k = try runde(&h, .klassenmathe, um: t)
        try runde(&h, .kompass(k.id), um: t + tag - 1)
        #expect(try stand(h, k, um: t + tag).fällig)
        try runde(&h, .kompass(k.id), um: t + tag)
        let thema = try stand(h, k, um: t + tag)
        #expect(thema.begegnung == .andereFrage && thema.abstand == 1)
        #expect(!thema.fällig && thema.intervallInTagen == 1 && thema.fälligAb == t + 2 * tag)
        try runde(&h, .kompass(k.id), um: t + 2 * tag)
        #expect(try stand(h, k, um: t + 2 * tag).intervallInTagen == 3)
    }

    @Test func alteAnzeigeVorUhrsprungErfuelltKeineNeueFrist() throws {
        var h = Lernreise()
        let k = try runde(&h, .klassenmathe, um: t)
        try ausführen(&h, [.kompass(k.id), .beenden], um: t + 3 * tag)
        let pause = try #require(h.pausen.last)
        // Die Uhr springt zurück. Eine neue Summe setzt einen neuen Termin.
        try runde(&h, .klassenmathe, um: t + tag)
        #expect(try stand(h, k, um: t + tag).fälligAb == t + 2 * tag)
        try runde(&h, .fortsetzen(pause.nummer), um: t + 4 * tag)
        let thema = try stand(h, k, um: t + 4 * tag)
        #expect(thema.abstand == nil && thema.fälligAb == t + 2 * tag)
        #expect(thema.intervallInTagen == 1 && thema.fällig)
    }

    @Test func unsichereZeitUndNichtDarstellbarerTerminBleibenOffen() throws {
        for zeit in [Int64(0), t, 253_402_300_799] {
            var h = Lernreise()
            try runde(&h, .klassenmathe, um: zeit)
            let plan = Lernkompass(heft: h, jetzt: max(zeit, t), uhrUnsicher: zeit == t)
            #expect(plan.zeitUnklar && plan.vorschlag?.grund != .nachAbstand)
            #expect(plan.themen.allSatisfy { $0.fälligAb == nil && !$0.fällig })
        }
    }

    @Test func tippUndUnpassendeWahlVerkuerzenEineLangeFrist() throws {
        var basis = Lernreise()
        let k = try runde(&basis, .klassenmathe, um: t)
        try runde(&basis, .kompass(k.id), um: t + tag)
        #expect(try stand(basis, k, um: t + tag).fälligAb == t + 4 * tag)
        for tipp in [true, false] {
            var h = basis
            let jetzt = t + 2 * tag
            try ausführen(&h, [.kompass(k.id)], um: jetzt)
            let neu = try #require(h.runde?.karte)
            if tipp { try ausführen(&h, [.tipp], um: jetzt) }
            let wahl = tipp ? neu.richtig : (neu.richtig + 1) % 3
            try ausführen(&h, [.wählen(wahl), .prüfen, .weiter, .beenden], um: jetzt)
            let thema = try stand(h, k, um: jetzt)
            #expect(thema.intervallInTagen == 1 && thema.fälligAb == jetzt + tag)
            #expect(Lernkompass(heft: h, jetzt: jetzt).vorschlag?.grund == (tipp ? .mitTipp : .nochEinmal))
        }
    }

    @Test func fristWaehrendZweiterSchwierigkeitLaesstRaumFuerEinAnderesThema() throws {
        let arten: [(falsch: Bool, tipp: Bool)] = [(true, false), (true, true), (false, true)]
        let ab = t + tag
        var wechsel = 0, wiedergaben = 0, rückkehr = 0
        func abgeben(_ h: inout Lernreise, _ art: (falsch: Bool, tipp: Bool), um zeit: Int64) throws {
            let k = try #require(h.runde?.karte)
            if art.tipp { try ausführen(&h, [.tipp], um: zeit) }
            let wahl = art.falsch ? (k.richtig + 1) % 3 : k.richtig
            try ausführen(&h, [.wählen(wahl), .prüfen, .weiter], um: zeit)
        }
        for ort in Reisekanton.allCases {
            for erste in arten {
                var basis = Lernreise()
                if ort != basis.kanton { try ausführen(&basis, [.profil(ort, 1)], um: t) }
                try ausführen(&basis, [.fachrunde(.deutsch)], um: t)
                let k = try #require(basis.runde?.karte)
                try abgeben(&basis, erste, um: t)
                let andere = try #require(basis.runde?.karte)
                try antworten(&basis, um: t + 60)
                try antworten(&basis, um: t + 120)
                try ausführen(&basis, [.beenden], um: t + 120)
                let start = try #require(Lernkompass(heft: basis, jetzt: ab - 1).vorschlag)
                #expect(start.grund == (erste.falsch ? .nochEinmal : .mitTipp))
                try #require(start.aktion == .kompass(k.id))
                for zweite in arten {
                    for pause in [false, true] {
                        var h = basis
                        try ausführen(&h, [start.aktion], um: ab - 1)
                        if pause {
                            let nr = try #require(h.runde?.nummer)
                            try ausführen(&h, [.beenden], um: ab - 1)
                            #expect(Lernkompass(heft: h, jetzt: ab).vorschlag?.aktion == .fortsetzen(nr))
                            try ausführen(&h, [.fortsetzen(nr)], um: ab)
                        }
                        let ende = pause ? ab + 1 : ab
                        try abgeben(&h, zweite, um: ende)
                        try ausführen(&h, [.beenden], um: ende)
                        let thema = try stand(h, k, um: ende)
                        #expect(thema.letzte.passt == !zweite.falsch && thema.letzte.mitTipp == zweite.tipp)
                        #expect(thema.begegnung == .gleicheFrage && thema.abstand == tag - 1)
                        #expect(thema.fällig && thema.fälligAb == ab)
                        #expect(Wiederblick(h, jetzt: ende).punkte.contains { $0.weg == .karte(k.id) })
                        let plan = Lernkompass(heft: h, jetzt: ende)
                        try #require(plan.vorschlag?.aktion == .klassenmathe)
                        wechsel += 1

                        var geladen = Lernreise()
                        for schritt in h.schritte {
                            let ok = geladen.wiedergeben(schritt)
                            try #require(ok)
                        }
                        try #require(geladen == h)
                        #expect(Lernkompass(heft: geladen, jetzt: ende) == plan)
                        wiedergaben += 1

                        // Die nächste fällige Karte bleibt erreichbar. Sowohl
                        // ein Themenwechsel als auch ein Tag genügen zur Rückkehr.
                        let weiter = Lernkompass(heft: geladen, jetzt: ab + 60)
                        #expect(weiter.vorschlag?.aktion == .kompass(andere.id))
                        #expect(Lernkompass(heft: h, jetzt: ende + tag - 1).vorschlag?.aktion == .kompass(andere.id))
                        #expect(Lernkompass(heft: h, jetzt: ende + tag).vorschlag?.aktion == .kompass(k.id))
                        try runde(&geladen, .kompass(andere.id), um: ab + 60)
                        try #require(Lernkompass(heft: geladen, jetzt: ab + 60).vorschlag?.aktion == .kompass(k.id))
                        try ausführen(&h, [.kompass(k.id)], um: ende)
                        #expect(h.runde?.karte?.id == k.id)
                        rückkehr += 1
                    }
                }
            }
        }
        #expect(wechsel == 36 && wiedergaben == 36 && rückkehr == 36)
        print("KOMPASSWECHSEL-V1", wechsel, wiedergaben, rückkehr)
    }

    @Test func offenerLegewegUnterdruecktDenKartenvorschlagBisZumSchliessen() throws {
        var h = Lernreise()
        try ausführen(&h, [.legewegV1(.öffnen(.start))], um: t)
        #expect(Lernkompass(heft: h, jetzt: t).vorschlag == nil)
        try ausführen(&h, [.legewegV1(.schliessen)], um: t)
        let v = try #require(Lernkompass(heft: h, jetzt: t).vorschlag)
        #expect(v.aktion == .klassenmathe)
        try ausführen(&h, [v.aktion], um: t)
    }
}
