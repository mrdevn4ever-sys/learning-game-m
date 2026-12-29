import Testing
@testable import TaskEngine

struct TagesfolgeTests {
    private let ziel = "mathematik-1-paare-zusatz"

    @Test func offeneWiederholungErhaeltDenKurzbefundDesJeweiligenKantons() throws {
        var h = Lernreise()
        for ort in Reisekanton.allCases {
            if h.kanton != ort { try #require(h.anwenden(.profil(ort, 1), zeit: 10) == true) }
            let w = try #require(Tagesweg.finden(ziel, ort: ort))
            #expect(h.tagesideen([w], jetzt: 10).first?.anlass == .start)
            let id = h.freiheft.nächste(ziel, ort: ort)
            guard case .erkannt(let richtig) = w.frage.prüfen("1") else {
                Issue.record("Billettaufgabe fehlt")
                return
            }
            try #require(h.anwenden(.freiversuchV1(id, .beginnen), zeit: 10) == true)
            try #require(h.anwenden(.freiversuchV1(id, .abgeben(richtig)), zeit: 10) == true)
            let vorher = h.tagesideen([w], jetzt: 10)
            #expect(vorher.first?.anlass == .kurz && vorher.first?.art == .knacknuss)

            let neu = h.freiheft.nächste(ziel, ort: ort)
            for s: Freiheft.Schritt in [.beginnen, .frageHören, .hilfe(1)] {
                try #require(h.anwenden(.freiversuchV1(neu, s), zeit: 10) == true)
                #expect(h.tagesideen([w], jetzt: 10) == vorher)
            }
            try #require(h.anwenden(.freiversuchV1(neu, .vergleichen), zeit: 10) == true)
            let danach = try #require(h.tagesideen([w], jetzt: 10).first)
            #expect(danach.art == .einstieg && danach.grund.contains("selbst verglichen"))
        }
    }

    @Test func nurBestaetigteRueckfrageOderEigeneAngabeVerdraengtNeuereStation() throws {
        let w = try #require(Tagesweg.finden(ziel, ort: .luzern))
        guard case .erkannt(let falsch) = w.frage.prüfen("5") else {
            Issue.record("Erster Versuch fehlt")
            return
        }
        for eigeneAngabe in [false, true] {
            var h = Lernreise()
            let id = h.freiheft.nächste(ziel, ort: .luzern)
            try #require(h.anwenden(.freiversuchV1(id, .beginnen), zeit: 30) == true)
            try #require(h.anwenden(.freiversuchV1(id, .abgeben(falsch)), zeit: 30) == true)
            let station = h.stationen.nächste(.luzern, w.station.code)
            for s: Stationsjournal.Schritt in [.öffnen, .zurFrage, .auswahl, .abgeben(.wahl(w.station.richtig))] {
                try #require(h.anwenden(.stationV1(station, s), zeit: 30) == true)
            }
            let vorher = h.tagesideen([w], jetzt: 30)
            #expect(vorher.first?.anlass == .station && vorher.first?.art == .knacknuss)

            if eigeneAngabe {
                try #require(h.anwenden(.freiversuchV1(id, .rückfrageV1(.angeben(.eingabe))), zeit: 30) == true)
            } else {
                for s: Klärung.Schritt in [.öffnen(.auftrag), .vorlesen(.auftrag), .auslassen(.auftrag),
                                           .öffnen(.grundlage)] {
                    try #require(h.anwenden(.freiversuchV1(id, .rückfrageV1(s)), zeit: 30) == true)
                    #expect(h.tagesideen([w], jetzt: 30) == vorher)
                }
                let schritt = Freiheft.Schritt.rückfrageV1(.bestätigen(.grundlage, 0))
                try #require(h.anwenden(.freiversuchV1(id, schritt), zeit: 30) == true)
            }
            let danach = try #require(h.tagesideen([w], jetzt: 30).first)
            #expect(danach.anlass == .kurz && danach.art == .einstieg)
        }
    }

    private func ersteKurzantwort(zeit: Int64 = 70) throws -> Lernreise {
        let f = try #require(Freifrage.finden(ziel))
        var h = Lernreise()
        let id = h.freiheft.nächste(ziel, ort: .luzern)
        guard case .erkannt(let wert) = f.prüfen("1") else {
            Issue.record("Kurzantwort fehlt")
            return h
        }
        try #require(h.anwenden(.freiversuchV1(id, .beginnen), zeit: zeit) == true)
        try #require(h.anwenden(.freiversuchV1(id, .abgeben(wert)), zeit: zeit) == true)
        return h
    }

    @Test func offeneKorrekturUndLetzterAbschlussBleibenGetrennt() throws {
        let w = try #require(Tagesweg.finden(ziel, ort: .luzern))
        var h = try ersteKurzantwort()
        let vorher = try #require(h.tagesideen([w], jetzt: 86_470).first?.wiederaufnahme)
        let id = h.freiheft.nächste(ziel, ort: .luzern)
        guard case .erkannt(let falsch) = w.frage.prüfen("5"),
              case .erkannt(let richtig) = w.frage.prüfen("1") else {
            Issue.record("Billettaufgabe fehlt")
            return
        }
        try #require(h.anwenden(.freiversuchV1(id, .beginnen), zeit: 86_471) == true)
        try #require(h.anwenden(.freiversuchV1(id, .abgeben(falsch)), zeit: 86_472) == true)
        let offen = try #require(h.tagesideen([w], jetzt: 86_472).first)
        #expect(offen.grund.contains("Korrektur ist noch offen") && offen.art == .einstieg)
        #expect(offen.wiederaufnahme == vorher && vorher.grund.contains("passte"))
        try #require(h.anwenden(.freiversuchV1(id, .abgeben(richtig)), zeit: 86_473) == true)
        let danach = try #require(h.tagesideen([w], jetzt: 86_473).first)
        #expect(!danach.grund.contains("noch offen") && !danach.fällig)
        #expect(danach.wiederaufnahme?.ab == 172_873 && danach.wiederaufnahme?.teil == .wiederholen)
        #expect(danach.wiederaufnahme?.grund.contains("wich ab") == true)
    }

    @Test func andereFreieAnwendungZaehltAuchNachFreigabeImZweitenKanton() throws {
        var h = try ersteKurzantwort()
        let w = try #require(Tagesweg.finden(ziel, ort: .luzern))
        try #require(h.anwenden(.profil(.bern, 1), zeit: 80) == true)
        let fremd = h.zieljournal.nächste(ziel, .anwenden)
        try #require(h.anwenden(.zielwegV1(fremd, .beginnen), zeit: 81) == true)
        try #require(h.anwenden(.profil(.luzern, 1), zeit: 82) == true)
        let plan = try #require(h.tagesideen([w], jetzt: 86_470).first?.wiederaufnahme)
        #expect(plan.teil == .wiederholen && plan.fällig && plan.belegtIn == nil)
        let hier = h.zieljournal.nächste(ziel, plan.teil)
        try #require(h.anwenden(.zielwegV1(hier, .beginnen), zeit: 86_470) == true)
        try #require(h.anwenden(.zielwegV1(hier, .abgeben(.tastatur(.ziel))), zeit: 86_471) == true)
        #expect(h.tagesideen([w], jetzt: 86_471).first?.wiederaufnahme == nil)
        try #require(h.anwenden(.profil(.bern, 1), zeit: 86_472) == true)
        try #require(h.anwenden(.zielwegV1(fremd, .abgeben(.tastatur(.ziel))), zeit: 86_473) == true)
        try #require(h.anwenden(.profil(.luzern, 1), zeit: 86_474) == true)
        #expect(h.tagesideen([w], jetzt: 86_474).first?.wiederaufnahme == nil)
    }

    @Test func wennBeideAnwendungenBelegtSindBleibtDerKantonErkennbar() throws {
        var h = try ersteKurzantwort()
        let w = try #require(Tagesweg.finden(ziel, ort: .luzern))
        try #require(h.anwenden(.profil(.bern, 1), zeit: 80) == true)
        for teil in [Zielweg.Teil.anwenden, .wiederholen] {
            let id = h.zieljournal.nächste(ziel, teil)
            try #require(h.anwenden(.zielwegV1(id, .beginnen), zeit: 81) == true)
        }
        try #require(h.anwenden(.profil(.luzern, 1), zeit: 82) == true)
        let plan = try #require(h.tagesideen([w], jetzt: 86_470).first?.wiederaufnahme)
        #expect(plan.belegtIn == .bern && plan.fällig)
        #expect(h.zieljournal.spur(ziel).offen.count == 2)
    }

    @Test func fristZaehltAbBeginnUndErstEineBestaetigteAbgabeBeendetSie() throws {
        let w = try #require(Tagesweg.finden(ziel, ort: .luzern))
        var h = try ersteKurzantwort()
        let plan = try #require(h.tagesideen([w], jetzt: 86_470).first?.wiederaufnahme)
        #expect(plan.teil == .anwenden && plan.fällig)
        let alt = h.zieljournal.nächste(ziel, plan.teil)
        try #require(h.anwenden(.zielwegV1(alt, .beginnen), zeit: 86_469) == true)
        try #require(h.anwenden(.zielwegV1(alt, .abgeben(.tastatur(.ziel))), zeit: 86_471) == true)
        #expect(h.tagesideen([w], jetzt: 86_471).first?.wiederaufnahme == plan)
        let neu = h.zieljournal.nächste(ziel, plan.teil)
        for s: Zielweg.Schritt in [.beginnen, .tipp] {
            try #require(h.anwenden(.zielwegV1(neu, s), zeit: 86_472) == true)
            #expect(h.tagesideen([w], jetzt: 86_472).first?.wiederaufnahme == plan)
        }
        try #require(h.anwenden(.zielwegV1(neu, .abgeben(.tastatur(.alternative))), zeit: 86_473) == true)
        let ende = try #require(h.tagesideen([w], jetzt: 86_473).first)
        #expect(ende.wiederaufnahme == nil && !ende.fällig && ende.anlass == .übung)
        #expect(ende.art == .einstieg && h.zieljournal.belege.last?.passt == false)
        #expect(h.freiheft.blätter.count == 1 && h.tagesheft.blätter.isEmpty)
    }

    @Test func tageseinschaetzungGleicheFrageUndKantonswechselErsetzenKeinenTransfer() throws {
        var h = try ersteKurzantwort()
        let w = try #require(Tagesweg.finden(ziel, ort: .luzern))
        let nr = h.tagesheft.nächstes(w, art: .knacknuss)
        for s: Tagesheft.Schritt in [.beginnen, .vergleichen, .einschätzen(.erklärt)] {
            try #require(h.anwenden(.tageszielV1(nr, s), zeit: 80) == true)
        }
        let neu = h.freiheft.nächste(ziel, ort: .luzern)
        try #require(h.anwenden(.freiversuchV1(neu, .beginnen), zeit: 81) == true)
        let plan = try #require(h.tagesideen([w], jetzt: 86_470).first)
        #expect(plan.fällig && !plan.tageszielFällig && plan.ab == 86_470 && plan.tagesfrist == 259_280)
        try #require(h.anwenden(.profil(.bern, 1), zeit: 86_470) == true)
        let id = h.zieljournal.nächste(ziel, .anwenden)
        try #require(h.anwenden(.zielwegV1(id, .beginnen), zeit: 86_470) == true)
        try #require(h.anwenden(.zielwegV1(id, .abgeben(.tastatur(.ziel))), zeit: 86_471) == true)
        try #require(h.anwenden(.profil(.luzern, 1), zeit: 86_472) == true)
        #expect(h.tagesideen([w], jetzt: 86_472).first?.wiederaufnahme == plan.wiederaufnahme)
        let id2 = h.zieljournal.nächste(ziel, .anwenden)
        try #require(h.anwenden(.zielwegV1(id2, .beginnen), zeit: 86_473) == true)
        try #require(h.anwenden(.zielwegV1(id2, .abgeben(.tastatur(.ziel))), zeit: 86_474) == true)
        let danach = try #require(h.tagesideen([w], jetzt: 86_474).first)
        #expect(!danach.fällig && danach.wiederaufnahme == nil && danach.ab == 259_280)
        #expect(h.tagesideen([w], jetzt: 259_280).first?.tageszielFällig == true)
    }

    @Test func vorDemRuecksprungBegonneneAufgabeBleibtAuchBeiErneutErreichterUhrzeitAlt() throws {
        let w = try #require(Tagesweg.finden(ziel, ort: .luzern))
        guard case .erkannt(let antwort) = w.frage.prüfen("1") else {
            Issue.record("Billettaufgabe nicht gefunden")
            return
        }
        for erstSpäterAbgeben in [false, true] {
            var h = Lernreise()
            let alt = h.zieljournal.nächste(ziel, .anwenden)
            try #require(h.anwenden(.zielwegV1(alt, .beginnen), zeit: 90_000) == true)
            if !erstSpäterAbgeben {
                try #require(h.anwenden(.zielwegV1(alt, .abgeben(.tastatur(.ziel))), zeit: 90_001) == true)
            }
            let id = h.freiheft.nächste(ziel, ort: .luzern)
            try #require(h.anwenden(.freiversuchV1(id, .beginnen), zeit: 70) == true)
            try #require(h.anwenden(.freiversuchV1(id, .abgeben(antwort)), zeit: 70) == true)
            #expect(h.tagesideen([w], jetzt: 86_469).first?.fällig == false)
            #expect(h.tagesideen([w], jetzt: 86_470).first?.fällig == true)
            if erstSpäterAbgeben {
                try #require(h.anwenden(.zielwegV1(alt, .abgeben(.tastatur(.ziel))), zeit: 90_001) == true)
            }
            let plan = try #require(h.tagesideen([w], jetzt: 90_001).first)
            #expect(plan.wiederaufnahme?.fällig == true && plan.ab == 86_470)
            let neu = h.zieljournal.nächste(ziel, .anwenden)
            try #require(h.anwenden(.zielwegV1(neu, .beginnen), zeit: 90_002) == true)
            try #require(h.anwenden(.zielwegV1(neu, .abgeben(.tastatur(.ziel))), zeit: 90_003) == true)
            #expect(h.tagesideen([w], jetzt: 90_003).first?.wiederaufnahme == nil)
        }
    }

    @Test func spaetereUebernahmeAusAnderemKantonOeffnetKeineErledigteFrist() throws {
        let w = try #require(Tagesweg.finden(ziel, ort: .luzern))
        for vorherErledigt in [false, true] {
            var h = try ersteKurzantwort()
            if vorherErledigt {
                let erster = h.zieljournal.nächste(ziel, .anwenden)
                try #require(h.anwenden(.zielwegV1(erster, .beginnen), zeit: 86_470) == true)
                try #require(h.anwenden(.zielwegV1(erster, .abgeben(.tastatur(.ziel))), zeit: 86_471) == true)
            }
            let vorher = h.tagesideen([w], jetzt: 86_471).first?.wiederaufnahme
            #expect((vorher == nil) == vorherErledigt)
            try #require(h.anwenden(.profil(.bern, 1), zeit: 86_472) == true)
            let id = h.zieljournal.nächste(ziel, .anwenden)
            try #require(h.anwenden(.zielwegV1(id, .beginnen), zeit: 86_473) == true)
            try #require(h.anwenden(.profil(.luzern, 1), zeit: 86_474) == true)
            try #require(h.anwenden(.zielwegV1(id, .abgeben(.tastatur(.ziel))), zeit: 86_475) == true)
            #expect(h.zieljournal.belege.last?.versuch.kanton == .bern)
            #expect(h.zieljournal.belege.last?.kanton == .luzern)
            #expect(h.tagesideen([w], jetzt: 86_475).first?.wiederaufnahme == vorher)
        }
    }

    @Test func ohneVerlaesslicheUhrKeineKurzfristUndKeinVermeintlicherAbstand() throws {
        let w = try #require(Tagesweg.finden(ziel, ort: .luzern))
        for zeit: Int64 in [0, 253_402_300_799] {
            let h = try ersteKurzantwort(zeit: zeit)
            let plan = try #require(h.tagesideen([w], jetzt: 253_402_300_799).first)
            #expect(plan.zeitOffen && !plan.fällig && plan.ab == nil)
        }
        var h = try ersteKurzantwort()
        for zeit: Int64 in [Int64.min, 69, Int64.max] {
            #expect(h.tagesideen([w], jetzt: zeit).first?.zeitOffen == true)
        }
        try #require(h.anwenden(.profil(.bern, 1), zeit: 10) == true)
        try #require(h.anwenden(.profil(.luzern, 1), zeit: 11) == true)
        let plan = try #require(h.tagesideen([w], jetzt: 180_000).first)
        #expect(plan.zeitOffen && plan.ab == nil && !plan.fällig)
    }

    @Test func letzteAbgabeStattOeffnungOderUhrBestimmtDieZwanzigEintraege() throws {
        var h = Lernreise()
        let langeOffen = h.freiheft.nächste(ziel, ort: .luzern)
        try #require(h.anwenden(.freiversuchV1(langeOffen, .beginnen), zeit: 200) == true)
        for _ in 0..<21 {
            let id = h.freiheft.nächste("ma-1-doppelt", ort: .luzern)
            try #require(h.anwenden(.freiversuchV1(id, .beginnen), zeit: 201) == true)
            try #require(h.anwenden(.freiversuchV1(id, .vergleichen), zeit: 201) == true)
        }
        #expect(h.kurzberichte.count == 21)
        try #require(h.anwenden(.freiversuchV1(langeOffen, .vergleichen), zeit: 0) == true)
        #expect(h.kurzberichte.count == 22 && h.kurzberichte.last?.id == langeOffen)
        #expect(h.kurzberichte.suffix(20).first?.id.nummer == 3)
        #expect(Set(h.kurzberichte.map(\.id)).count == 22)
    }

    @Test func stationBehaeltIhrenBelegBisZurNaechstenAbgabe() throws {
        var h = Lernreise()
        let w = try #require(Tagesweg.finden(ziel, ort: .luzern))
        let s = w.station
        let id = h.stationen.nächste(.luzern, s.code)
        for a: Stationsjournal.Schritt in [.öffnen, .zurFrage, .auswahl, .abgeben(.wahl(s.richtig))] {
            try #require(h.anwenden(.stationV1(id, a), zeit: 40) == true)
        }
        let vorher = h.tagesideen([w], jetzt: 40)
        #expect(vorher.first?.anlass == .station && vorher.first?.art == .knacknuss)
        let neu = h.stationen.nächste(.luzern, s.code)
        for a: Stationsjournal.Schritt in [.öffnen, .hilfe(1), .zurFrage, .auswahl] {
            try #require(h.anwenden(.stationV1(neu, a), zeit: 50) == true)
            #expect(h.tagesideen([w], jetzt: 50) == vorher)
        }
        let blatt = try #require(h.stationen.blatt(.luzern, s.code))
        let anders = try #require(blatt.antworten.firstIndex { $0 != s.antworten[s.richtig] })
        try #require(h.anwenden(.stationV1(neu, .abgeben(.wahl(anders))), zeit: 50) == true)
        let danach = try #require(h.tagesideen([w], jetzt: 50).first)
        #expect(danach.anlass == .station && danach.art == .einstieg)
    }

    @Test func einAmTerminNeuBegonnenerZweiterWegBleibtVorrangig() throws {
        let w = try #require(Tagesweg.finden(ziel, ort: .luzern))
        for teil in [Zielweg.Teil.anwenden, .wiederholen] {
            var h = try ersteKurzantwort()
            let id = h.zieljournal.nächste(ziel, teil)
            try #require(h.anwenden(.zielwegV1(id, .beginnen), zeit: 86_470) == true)
            let plan = try #require(h.tagesideen([w], jetzt: 86_470).first?.wiederaufnahme)
            #expect(plan.teil == teil && plan.fällig && plan.belegtIn == nil)
            let p = try #require(Wiederblick(h, jetzt: 86_470).anwendungen.first)
            #expect(p.fortsetzen && p.weg == .anwendung(ziel, teil))
        }
    }

    @Test func alteZusatzfrageBleibtErreichbarUndGibtAndereAnwendungFrei() throws {
        var h = try ersteKurzantwort()
        let w = try #require(Tagesweg.finden(ziel, ort: .luzern))
        let id = h.zieljournal.nächste(ziel, .anwenden)
        for s: Zielweg.Schritt in [.beginnen, .abgeben(.tastatur(.ziel)), .probeV1(.öffnen(.wechsel))] {
            try #require(h.anwenden(.zielwegV1(id, s), zeit: 75) == true)
        }
        let plan = try #require(h.tagesideen([w], jetzt: 86_470).first?.wiederaufnahme)
        #expect(plan.teil == .wiederholen && plan.fällig)
        #expect(h.zieljournal.offeneFrage(ziel, .anwenden, kanton: .luzern) == id)
        #expect(h.zieljournal.offeneFrage(ziel, .anwenden, kanton: .bern) == nil)
    }
}
