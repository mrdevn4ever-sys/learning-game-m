import Foundation
import Testing
@testable import TaskEngine

struct FruehesUebenTests {
    private let tag: Int64 = 86_400
    private let ende: Int64 = 253_402_300_799
    private let ziel = "mathematik-1-paare-zusatz"
    private let code = "MA.1.A.4.a"

    private func aktionen(_ h: inout Lernreise, _ schritte: [Lernreise.Aktion], _ zeit: Int64) throws {
        for a in schritte {
            try #require(h.anwenden(a, zeit: zeit) == true)
        }
    }

    private func kurz(_ h: inout Lernreise, _ von: Int64, _ bis: Int64) throws {
        let id = h.freiheft.nächste(ziel, ort: h.kanton)
        try aktionen(&h, [.freiversuchV1(id, .beginnen)], von)
        try aktionen(&h, [.freiversuchV1(id, .vergleichen)], bis)
    }

    @Test func kurzaufgabeTeiltFristMitTageszielUndWiederblick() throws {
        for k in Reisekanton.allCases {
            let w = try #require(Tagesweg.finden(ziel, ort: k))
            let ab = 100 + tag
            var h = Lernreise()
            h.anwenden(.profil(k, 1), zeit: 50)
            try kurz(&h, 60, 100)
            try kurz(&h, 120, 150)
            #expect(h.freiheft.hinweis(ziel, ort: k, jetzt: 150).contains("bleibt"))
            #expect(h.tagesideen([w], jetzt: 150).first?.wiederaufnahme?.ab == ab)
            #expect(Wiederblick(h, jetzt: ab - 1).punkte.isEmpty)
            try kurz(&h, ab - 1, ab + 1)
            let info = h.freiheft.hinweis(ziel, ort: k, jetzt: ab + 1)
            #expect(info.contains("jetzt dran") && !info.contains("mindestens ein Tag"))
            let p = try #require(Wiederblick(h, jetzt: ab + 1).punkte.first)
            #expect(p.weg == .kurz(ziel))
            let plan = try #require(h.tagesideen([w], jetzt: ab + 1).first?.wiederaufnahme)
            #expect(plan.ab == ab && plan.fällig)
            try kurz(&h, ab + 2, ab + 3)
            #expect(!h.verfügbar(p, jetzt: ab + 3))
            #expect(h.tagesideen([w], jetzt: ab + 3).first?.wiederaufnahme?.ab == ab + 3 + tag)
        }
    }

    @Test func kurzantwortBeiOffenerKorrekturMitProfilwechselUndNeustart() throws {
        var h = Lernreise()
        try kurz(&h, 100, 100)
        let w = try #require(Tagesweg.finden(ziel, ort: .luzern))
        let id = h.freiheft.nächste(ziel, ort: .luzern)
        guard case .erkannt(let falsch) = w.frage.prüfen("5"),
              case .erkannt(let richtig) = w.frage.prüfen("1") else {
            Issue.record("Kurzantwort nicht verfügbar")
            return
        }
        try aktionen(&h, [.freiversuchV1(id, .beginnen), .freiversuchV1(id, .abgeben(falsch)), .profil(.bern, 1)], 200)
        try kurz(&h, 210, 220)
        try aktionen(&h, [.profil(.luzern, 1)], 230)
        let ab = tag + 100
        #expect(h.tagesideen([w], jetzt: ab).first?.wiederaufnahme?.ab == ab)
        #expect(Wiederblick(h, jetzt: ab).punkte.isEmpty)
        let daten = try JSONEncoder().encode(h.schritte)
        var neu = Lernreise()
        for s in try JSONDecoder().decode([Lernreise.Schritt].self, from: daten) {
            try aktionen(&neu, [s.aktion], s.zeit)
        }
        #expect(neu == h)
        try aktionen(&neu, [.freiversuchV1(id, .abgeben(richtig))], ab)
        #expect(neu.tagesideen([w], jetzt: ab).first?.wiederaufnahme?.ab == ab)
        #expect(Wiederblick(neu, jetzt: ab).punkte.map(\.weg) == [.kurz(ziel)])
        try aktionen(&neu, [.profil(.bern, 1)], ab + 1)
        #expect(Wiederblick(neu, jetzt: ab + 1).punkte.isEmpty)
        #expect(Wiederblick(neu, jetzt: tag + 220).punkte.map(\.weg) == [.kurz(ziel)])
    }

    @Test func formuebungMitAbgabeHatEigenenTransferterminInAllenTageswegen() throws {
        var anzahl = 0
        for k in Reisekanton.allCases {
            for klasse in 1...6 {
                for w in Tagesweg.angebot(k, klasse: klasse) {
                    var h = Lernreise()
                    h.anwenden(.profil(k, klasse), zeit: 50)
                    let wert = try #require(Antwortspur.vorgaben[w.id]?.passend.first)
                    guard case .erkannt(let ok) = w.frage.prüfen(wert) else {
                        Issue.record("Passende Antwort fehlt")
                        continue
                    }
                    for zeit: Int64 in [100, 200, 300] {
                        let id = h.freiheft.nächste(w.id, ort: k)
                        try aktionen(&h, [.freiversuchV1(id, .beginnen)], zeit)
                        if zeit != 100 { try aktionen(&h, [.freiversuchV1(id, .formhilfeV1)], zeit) }
                        try aktionen(&h, [.freiversuchV1(id, .abgeben(ok))], zeit)
                    }
                    let b = try #require(h.freiheft.letztes(w.id, ort: k))
                    #expect(h.freiheft.nächsterTag(b, jetzt: 300) == 100 + tag)
                    #expect(h.freiheft.anwendungAb(b, jetzt: 300) == 200 + tag)
                    let plan = try #require(h.tagesideen([w], jetzt: 100 + tag).first?.wiederaufnahme)
                    #expect(plan.eigeneFormfrist && !plan.fällig && plan.ab == 200 + tag)
                    #expect(h.tagesideen([w], jetzt: 200 + tag).first?.wiederaufnahme?.fällig == true)
                    anzahl += 1
                }
            }
        }
        #expect(anzahl == 285)
    }

    @Test func anfrageOhneAntwortUndSpaetererWechselZwischenBeidenFristen() throws {
        var h = Lernreise()
        let w = try #require(Tagesweg.finden(ziel, ort: .luzern))
        guard case .erkannt(let ok) = w.frage.prüfen("1") else {
            Issue.record("Billettaufgabe fehlt")
            return
        }
        try kurz(&h, 100, 100)
        let a = h.freiheft.nächste(ziel, ort: .luzern)
        try aktionen(&h, [.freiversuchV1(a, .beginnen), .freiversuchV1(a, .formhilfeV1),
                          .freiversuchV1(a, .vergleichen)], 110)
        #expect(h.tagesideen([w], jetzt: 110).first?.wiederaufnahme?.eigeneFormfrist == false)
        let b = h.freiheft.nächste(ziel, ort: .luzern)
        try aktionen(&h, [.freiversuchV1(b, .beginnen), .freiversuchV1(b, .formhilfeV1),
                          .freiversuchV1(b, .abgeben(ok))], 200)
        #expect(Wiederblick(h, jetzt: tag + 100).punkte.map(\.weg) == [.kurz(ziel)])
        try kurz(&h, 100 + tag, 110 + tag)
        #expect(Wiederblick(h, jetzt: tag + 200).punkte.isEmpty)
        #expect(h.tagesideen([w], jetzt: tag + 200).first?.wiederaufnahme?.fällig == true)
        try kurz(&h, tag + 201, tag + 202)
        #expect(h.tagesideen([w], jetzt: tag + 202).first?.wiederaufnahme?.ab == 110 + 2 * tag)
        h.anwenden(.profil(.bern, 1), zeit: 50)
        h.anwenden(.profil(.luzern, 1), zeit: 100)
        #expect(h.tagesideen([w], jetzt: tag + 202).first?.wiederaufnahme?.ab == nil)
    }

    @Test func kurzaufgabeUhrsprungUndLetzteDarstellbareFrist() throws {
        var h = Lernreise()
        try kurz(&h, 100, 120)
        try kurz(&h, 150, 130)
        #expect(h.freiheft.hinweis(ziel, ort: .luzern, jetzt: 200).contains("unklar"))
        try kurz(&h, 300, 310)
        #expect(Wiederblick(h, jetzt: 120 + tag).punkte.isEmpty)
        try kurz(&h, ende - tag, ende - tag)
        try kurz(&h, ende - 1, ende)
        #expect(Wiederblick(h, jetzt: ende).punkte.map(\.weg) == [.kurz(ziel)])
        try kurz(&h, ende, ende)
        #expect(Wiederblick(h, jetzt: ende).zeitUnklar)
    }

    @Test func wiederholterFehlerTippUndMaterialAnDerStation() throws {
        let arten: [[Stationsjournal.Schritt]] = [[], [.hilfe(1)], [.material]]
        for k in Reisekanton.allCases {
            for kurz in [true, false] {
                for art in arten {
                    var h = Lernreise()
                    h.anwenden(.profil(k, 1), zeit: 100)
                    let a = h.stationen.nächste(k, code)
                    try aktionen(&h, [.stationV1(a, .öffnen), .stationV1(a, .zurFrage),
                                      .stationV1(a, .abgeben(.zahl(kurz ? .anderer : .passend)))], 100)
                    let ab = 100 + (kurz ? tag : 3 * tag)
                    let b = h.stationen.nächste(k, code)
                    try aktionen(&h, [.stationV1(b, .öffnen)], ab - 1)
                    let rest = art + [.zurFrage, .abgeben(.zahl(art.isEmpty ? .anderer : .passend))]
                    try aktionen(&h, rest.map { .stationV1(b, $0) }, ab + 1)
                    #expect(h.stationen.termin(k, code, jetzt: ab + 1) == ab)
                    #expect(h.stationen.stand(k, code, jetzt: ab + 1) == .fällig)
                    #expect(Wiederblick(h, jetzt: ab + 1).punkte.map(\.weg) == [.station(code)])
                }
            }
        }
    }

    private func karte(_ h: inout Lernreise, um t: Int64) throws -> Reisekarte {
        try aktionen(&h, [.fachrunde(.deutsch)], t)
        let erste = try #require(h.runde?.karte)
        while let k = h.runde?.karte {
            try aktionen(&h, [.wählen(k.richtig), .prüfen, .weiter], t)
        }
        try aktionen(&h, [.beenden], t)
        return erste
    }

    @Test func frueheHilfeUndFehlerVerschiebenKeinenKartentermin() throws {
        for ort in Reisekanton.allCases {
            for tipp in [false, true] {
                for start in [100, ende - tag] {
                    var h = Lernreise()
                    h.anwenden(.profil(ort, 1), zeit: start)
                    let k = try karte(&h, um: start)
                    try aktionen(&h, [.kompass(k.id)], start + 1)
                    let neu = try #require(h.runde?.karte)
                    if tipp { try aktionen(&h, [.tipp], start + 1) }
                    let wahl = tipp ? neu.richtig : (neu.richtig + 1) % 3
                    try aktionen(&h, [.wählen(wahl), .prüfen, .weiter, .beenden], start + 1)
                    let ab = start + tag
                    let vor = try #require(Lernkompass(heft: h, jetzt: ab - 1).themen.first { $0.id == k.id })
                    #expect(vor.fälligAb == ab && !vor.fällig && vor.intervallInTagen == 1)
                    #expect(Lernkompass(heft: h, jetzt: ab).themen.first { $0.id == k.id }?.fällig == true)
                }
            }
        }
    }

    @Test func ersteAnzeigeVorDerKartenpauseZaehltAuchBeiTippUndFehler() throws {
        for tipp in [false, true] {
            var h = Lernreise()
            let k = try karte(&h, um: 100)
            let ab = 100 + tag
            try aktionen(&h, [.kompass(k.id)], ab - 1)
            let r = try #require(h.runde)
            let neu = try #require(r.karte)
            try aktionen(&h, [.beenden], ab - 1)
            try aktionen(&h, [.fortsetzen(r.nummer)], ab + 5)
            if tipp { try aktionen(&h, [.tipp], ab + 5) }
            let wahl = tipp ? neu.richtig : (neu.richtig + 1) % 3
            try aktionen(&h, [.wählen(wahl), .prüfen, .weiter, .beenden], ab + 5)
            let z = try #require(Lernkompass(heft: h, jetzt: ab + 5).themen.first { $0.id == k.id })
            #expect(z.fälligAb == ab && z.fällig && z.abstand == tag - 1)
            try aktionen(&h, [.kompass(k.id), .tipp], ab + 6)
            let frisch = try #require(h.runde?.karte)
            try aktionen(&h, [.wählen(frisch.richtig), .prüfen, .weiter, .beenden], ab + 6)
            let nach = try #require(Lernkompass(heft: h, jetzt: ab + 6).themen.first { $0.id == k.id })
            #expect(nach.fälligAb == ab + 6 + tag && !nach.fällig)
        }
    }
}
