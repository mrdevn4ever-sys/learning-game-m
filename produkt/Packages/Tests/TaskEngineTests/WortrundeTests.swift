import Foundation
import Testing
@testable import TaskEngine

struct WortrundeTests {
    private let fach = Reisefach.englisch
    private var alle: [Lernstation] { Lernstation.wortschatz }

    private func start(_ h: Sprachjournal = Sprachjournal(), um zeit: Int64 = 100,
                       auswahl: [Lernstation]? = nil) throws -> Wortrunde {
        try #require(Wortrunde(journal: h, ort: .luzern, klasse: 6, fach: fach, richtung: .verstehen,
                              auswahl: auswahl ?? alle, jetzt: zeit))
    }

    private func buch(_ h: inout Sprachjournal, _ karte: Wortrunde.Karte, _ wert: Sprachjournal.Abgleich,
                      um zeit: Int64 = 100, weg: Sprachjournal.Richtung = .verstehen) throws {
        let ok = h.eintragen(.karte(karte.id, weg, wert), ort: .luzern, klasse: 6,
                              nummer: h.einträge.count + 1, zeit: zeit)
        try #require(ok)
        h.gerätezeit(zeit)
    }

    private func stand(_ plan: Wortrunde, _ h: Sprachjournal) -> [Wortrunde.Ergebnis]? {
        plan.stand(h, ort: .luzern, klasse: 6, fach: fach, richtung: .verstehen)
    }

    @Test func nurAngebotDerKlasseUndEigenesFachAuchBeiGemischterSuche() throws {
        var angeboten = 0
        let h = Sprachjournal()
        for k in Reisekanton.allCases {
            for klasse in 1...6 {
                for f in [Reisefach.englisch, .franzoesisch] {
                    for r in Sprachjournal.Richtung.allCases {
                        let liste = alle.filter { $0.kanton == k && $0.klasse <= klasse && $0.fach == f }
                        let plan = Wortrunde(journal: h, ort: k, klasse: klasse, fach: f, richtung: r,
                                             auswahl: Array(alle.reversed()) + alle, jetzt: 100)
                        if liste.isEmpty {
                            #expect(plan == nil)
                            continue
                        }
                        let p = try #require(plan)
                        let vorn = p.karten.map { Lernstation.schreibform(r.aufgabe($0.station)).lowercased() }
                        #expect(p.karten.count == 5 && Set(vorn).count == 5)
                        #expect(p.karten.allSatisfy { liste.contains($0.station) && !$0.wiederholen })
                        let gleich = Wortrunde(journal: h, ort: k, klasse: klasse, fach: f, richtung: r,
                                              auswahl: liste, jetzt: 100)
                        #expect(gleich == p)
                        angeboten += 1
                    }
                }
            }
        }
        #expect(angeboten == 24)
    }

    @Test func keineRundeOhneAuswahlOderZeit() throws {
        for t in [Int64.min, -1, 0, 253_402_300_800, Int64.max] {
            #expect(Wortrunde(journal: Sprachjournal(), ort: .luzern, klasse: 6, fach: fach,
                             richtung: .verstehen, auswahl: alle, jetzt: t) == nil)
        }
        for k in [0, 7] {
            #expect(Wortrunde(journal: Sprachjournal(), ort: .luzern, klasse: k, fach: fach,
                             richtung: .schreiben, auswahl: alle, jetzt: 100) == nil)
        }
        #expect(Wortrunde(journal: Sprachjournal(), ort: .luzern, klasse: 6, fach: .deutsch,
                         richtung: .verstehen, auswahl: alle, jetzt: 100) == nil)
        #expect(Wortrunde(journal: Sprachjournal(), ort: .luzern, klasse: 6, fach: fach,
                         richtung: .verstehen, auswahl: [], jetzt: 100) == nil)
    }

    @Test func faelligeVorNeuenUndNurBeiPassendemTermin() throws {
        var h = Sprachjournal()
        let p = try start()
        try buch(&h, p.karten[3], .offen)
        try buch(&h, p.karten[1], .aufgedeckt, um: 101)
        try buch(&h, p.karten[0], .gleich, um: 102)
        let vorher = try start(h, um: 86_499)
        #expect(!vorher.karten.contains { $0.wiederholen })
        let heute = try start(h, um: 86_501)
        #expect(heute.karten.filter(\.wiederholen).map(\.id) == [p.karten[3].id, p.karten[1].id])
        #expect(!heute.karten.contains { $0.id == p.karten[0].id })
        #expect(heute.einladung.contains("2 fällig, 3 neu"))
        let danach = try start(h, um: 259_302)
        #expect(danach.karten[2].id == p.karten[0].id)
        #expect(danach.karten[2].wiederholen)
    }

    @Test func alle248KartenInBeidenRichtungenMitPassenderAnschlussaufgabe() throws {
        var anzahl = 0
        let werte: [Sprachjournal.Abgleich] = [.gleich, .zeichen, .schreibung, .aufgedeckt, .offen]
        for s in alle {
            let ort = try #require(s.kanton)
            for r in Sprachjournal.Richtung.allCases {
                let p = try #require(Wortrunde(journal: Sprachjournal(), ort: ort, klasse: s.klasse,
                                              fach: s.fach, richtung: r, auswahl: [s, s], jetzt: 42))
                #expect(p.karten.count == 1 && p.einladung == "Eine Karte üben · neu")
                for wert in werte {
                    var h = Sprachjournal()
                    let ok = h.eintragen(.karte(s.code, r, wert), ort: ort, klasse: s.klasse, nummer: 1, zeit: 43)
                    try #require(ok)
                    h.gerätezeit(43)
                    let fertig = try #require(p.stand(h, ort: ort, klasse: s.klasse, fach: s.fach, richtung: r))
                    let e = try #require(fertig.first)
                    let vorher = h
                    var probe = e.üben(r)
                    if wert == .gleich || wert == .offen {
                        #expect(probe.satz?.code == s.code)
                    } else {
                        #expect(probe.satz == nil)
                        #expect(probe.ziel == r.erwartung(s) && probe.auftrag == r.aufgabe(s))
                    }
                    probe.zeigen()
                    #expect(h == vorher && !e.rat.isEmpty && e.wert == wert)
                    anzahl += 1
                }
            }
        }
        #expect(anzahl == 2_480)
    }

    @Test func nurBestaetigteEintraegeInGenauDerAngebotenenReihenfolge() throws {
        var h = Sprachjournal()
        let p = try start()
        #expect(stand(p, h) == [])
        try buch(&h, p.karten[0], .gleich)
        let a = try #require(stand(p, h))
        #expect(a.map(\.id) == [p.karten[0].id])
        for i in [0, 2, 3, 4] {
            var falsch = h
            try buch(&falsch, p.karten[i], .gleich)
            #expect(stand(p, falsch) == nil)
        }
        var anders = h
        try buch(&anders, p.karten[1], .gleich, weg: .schreiben)
        #expect(stand(p, anders) == nil)
        for i in 1...4 { try buch(&h, p.karten[i], .aufgedeckt) }
        #expect(stand(p, h)?.count == 5)
        try buch(&h, p.karten[0], .gleich)
        #expect(stand(p, h) == nil)
    }

    @Test func keineZurechnungBeiProfilwechselOderAusgetauschtemVerlauf() throws {
        var h = Sprachjournal()
        let k = try start().karten[0]
        try buch(&h, k, .gleich)
        let p = try start(h)
        var anders = Sprachjournal()
        try buch(&anders, k, .aufgedeckt)
        #expect(stand(p, anders) == nil)
        #expect(stand(p, Sprachjournal()) == nil)
        #expect(p.stand(h, ort: .luzern, klasse: 5, fach: fach, richtung: .verstehen) == nil)
        #expect(p.stand(h, ort: .bern, klasse: 6, fach: fach, richtung: .verstehen) == nil)
        #expect(p.stand(h, ort: .luzern, klasse: 6, fach: .franzoesisch, richtung: .verstehen) == nil)
        #expect(p.stand(h, ort: .luzern, klasse: 6, fach: fach, richtung: .schreiben) == nil)
        try buch(&h, p.karten[0], .zeichen)
        #expect(stand(p, h)?.first?.wert == .zeichen)
    }

    @Test func keineFrueheWiederholungAuchBeiSucheNachEinerEinzigenKarte() throws {
        var h = Sprachjournal()
        let k = try start().karten[0]
        try buch(&h, k, .aufgedeckt)
        let auswahl = [k.station]
        #expect(Wortrunde(journal: h, ort: .luzern, klasse: 6, fach: fach, richtung: .verstehen,
                         auswahl: auswahl, jetzt: 86_499) == nil)
        let p = try start(h, um: 86_500, auswahl: auswahl)
        #expect(p.einladung == "Eine Karte üben · wiederholen")
        h.gerätezeit(90)
        #expect(Wortrunde(journal: h, ort: .luzern, klasse: 6, fach: fach, richtung: .verstehen,
                         auswahl: auswahl, jetzt: 900_000) == nil)
    }
}
