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
}
