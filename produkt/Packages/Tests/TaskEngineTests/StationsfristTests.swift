import Foundation
import Testing
@testable import TaskEngine

struct StationsfristTests {
    private typealias ID = Stationsjournal.Kennung
    private typealias Schritt = Stationsjournal.Schritt
    private let code = "MA.1.A.4.a"
    private let tag: Int64 = 86_400

    private func setze(_ h: inout Lernreise, _ id: ID, _ schritte: [Schritt], _ zeit: Int64) throws {
        for s in schritte {
            let ok = h.anwenden(.stationV1(id, s), zeit: zeit)
            try #require(ok, "\(id) · \(s)")
        }
    }

    @discardableResult
    private func zahl(_ h: inout Lernreise, _ zeit: Int64, passend: Bool = true) throws -> ID {
        let id = h.stationen.nächste(h.kanton, code)
        try setze(&h, id, [.öffnen, .zurFrage, .abgeben(.zahl(passend ? .passend : .anderer))], zeit)
        return id
    }

    @Test func mehrfachFruehGeuebtBehaeltDenEinOderDreitagesAbstand() throws {
        for passend in [true, false] {
            var h = Lernreise()
            try zahl(&h, 100, passend: passend)
            let ab = 100 + (passend ? 3 * tag : tag)
            let erster = try #require(h.stationen.letzter(.luzern, code))
            for zeit in [200, ab - 1] {
                try zahl(&h, zeit)
                #expect(h.stationen.termin(.luzern, code, jetzt: zeit) == ab)
                #expect(h.stationen.stand(.luzern, code, jetzt: zeit) == .warten(ab))
            }
            #expect(h.stationen.stand(.luzern, code, jetzt: ab) == .fällig)
            try zahl(&h, ab)
            #expect(h.stationen.termin(.luzern, code, jetzt: ab) == ab + 3 * tag)
            #expect(h.stationen.belege.first == erster)
            #expect(h.stationen.belege.map(\.zeit) == [100, 200, ab - 1, ab])
        }
    }

    @Test func ersteOeffnungEntscheidetAuchBeiSpaeterAbgabe() throws {
        let s = try #require(Lernstation.finden(code))
        let ab = 100 + 3 * tag
        let ende = ab + 10
        for start in [ab - 1, ab, ab + 1] {
            var h = Lernreise()
            try zahl(&h, 100)
            let id = h.stationen.nächste(.luzern, code)
            try setze(&h, id, [.öffnen], start)
            #expect(h.stationen.stand(.luzern, code, jetzt: ende) == .offen)
            #expect(h.stationen.wiederholen([s], kanton: .luzern, jetzt: ende).isEmpty)
            try setze(&h, id, [.zurFrageV2, .zurück, .zurFrageV2, .abgeben(.zahl(.passend))], ende)
            let b = try #require(h.stationen.letzter(.luzern, code))
            #expect(b.blatt.start == start && b.zeit == ende)
            #expect(h.stationen.termin(.luzern, code, jetzt: ende) == (start < ab ? ab : ende + 3 * tag))
            #expect(h.stationen.wiederholen([s], kanton: .luzern, jetzt: ende) == (start < ab ? [s] : []))
        }
    }

    @Test func passendeWahlUndVorlesenBleibenVonHilfeUndAbweichungGetrennt() throws {
        let s = try #require(Lernstation.finden(code))
        let fälle: [([Schritt], Bool, Bool)] = [
            ([], true, false), ([.vorlesen], true, false), ([.hilfe(1)], true, true),
            ([.material], true, true), ([], false, true)
        ]
        for (vorher, passt, kurz) in fälle {
            var h = Lernreise()
            try zahl(&h, 100)
            let id = h.stationen.nächste(.luzern, code)
            try setze(&h, id, [.öffnen] + vorher + [.zurFrageV2, .auswahlV2(vertauscht: true)], 200)
            let b = try #require(h.stationen.blatt(.luzern, code))
            let i = try #require(b.antworten.firstIndex { ($0 == s.antworten[s.richtig]) == passt })
            try setze(&h, id, [.abgeben(.wahl(i))], 210)
            let ab = kurz ? 210 + tag : 100 + 3 * tag
            #expect(h.stationen.letzter(.luzern, code)?.passt == passt)
            #expect(h.stationen.termin(.luzern, code, jetzt: 210) == ab)
            #expect(h.stationen.stand(.luzern, code, jetzt: ab - 1) == (kurz ? .nochmals : .warten(ab)))
            #expect(h.stationen.stand(.luzern, code, jetzt: ab) == .fällig)
        }
    }

    @Test func vorschlagUndWiederholungenOrdnenNachTerminDannCode() throws {
        let a = try #require(Lernstation.finden(code))
        let b = try #require(Lernstation.finden("MA.1.A.1.b"))
        for zeit: Int64 in [100, 200] {
            var h = Lernreise()
            try zahl(&h, 100)
            let id = h.stationen.nächste(.luzern, b.code)
            try setze(&h, id, [.öffnen, .zurFrage, .auswahl, .abgeben(.wahl(b.richtig))], zeit)
            try zahl(&h, 300)
            let jetzt = 300 + 3 * tag
            let folge = zeit == 100 ? [b, a] : [a, b]
            for liste in [[a, b], [b, a]] {
                #expect(h.stationen.wiederholen(liste, kanton: .luzern, jetzt: jetzt) == folge)
                #expect(h.stationen.vorschlag(liste, .luzern, jetzt: jetzt) == folge.first)
            }
        }
    }

    @Test func ruecksprungBeimOffenenBlattTrenntDenAltenTermin() throws {
        for wechsel: Int64 in [0, 90, 201] {
            var h = Lernreise()
            try zahl(&h, 100)
            let id = h.stationen.nächste(.luzern, code)
            try setze(&h, id, [.öffnen], 200)
            try #require(h.anwenden(.profil(.bern, 1), zeit: wechsel) == true)
            try zahl(&h, 210, passend: false)
            try #require(h.anwenden(.profil(.luzern, 1), zeit: 220) == true)
            try setze(&h, id, [.zurFrageV2, .abgeben(.zahl(.passend))], 230)
            let basis: Int64 = wechsel < 200 ? 230 : 100
            let ab = basis + 3 * tag
            #expect(h.stationen.termin(.luzern, code, jetzt: 230) == ab)
            #expect(h.stationen.termin(.bern, code, jetzt: 230) == 210 + tag)
        }
    }

    @Test func spaetereUnsicherheitKannDieBeibehalteneFristNurVerkuerzen() throws {
        let ab = 100 + 3 * tag
        for zeit in [200, ab - 1] {
            var h = Lernreise()
            try zahl(&h, 100)
            let id = try zahl(&h, zeit)
            #expect(h.stationen.termin(.luzern, code, jetzt: zeit) == ab)
            try setze(&h, id, [.zweiteÖffnen, .zweiteAngabe(.unsicher)], ab + 10)
            #expect(h.stationen.termin(.luzern, code, jetzt: ab + 10) == min(ab, zeit + tag))
            #expect(h.stationen.stand(.luzern, code, jetzt: ab + 10) == .fällig)
            #expect(h.stationen.zweittermin(id, jetzt: ab + 10) == ab + 10 + tag)
        }
    }

    @Test func erneuterAbrufWartetAufKontrollterminUndEinenTagSeitVergleich() throws {
        let ab = 100 + 3 * tag
        for vergleich in [300, ab + 10] {
            for direkt in [true, false] {
                var h = Lernreise()
                try zahl(&h, 100)
                let id = try zahl(&h, 200)
                if direkt {
                    try setze(&h, id, [.zweiteÖffnen], vergleich)
                    try setze(&h, id, [.zweiteAngabe(.passt)], vergleich + 1)
                } else {
                    for zug: Stationsjournal.Eigenzug in [.beginnen, .festhalten(.papier), .vergleichen] {
                        try setze(&h, id, [.eigenwegV1(.zuerst, zug)], vergleich)
                    }
                    try setze(&h, id, [.eigenwegV1(.zuerst, .einschätzen(.passt))], vergleich + 1)
                }
                let neu = max(ab, vergleich + tag)
                #expect(h.stationen.termin(.luzern, code, jetzt: vergleich + 1) == ab)
                #expect(h.stationen.zweittermin(id, jetzt: vergleich + 1) == neu)
                let anfang = Schritt.eigenwegV1(.nachPause, .beginnen)
                let vorher = h
                #expect(h.anwenden(.stationV1(id, anfang), zeit: neu - 1) == false)
                #expect(h == vorher)
                try setze(&h, id, [anfang], neu)
                #expect(h.stationen.stand(.luzern, code, jetzt: neu) == .offen)
                #expect(h.stationen.termin(.luzern, code, jetzt: neu) == ab)
            }
        }
    }

    @Test func forschungsblattErhaeltDieFristNachNeustartMitBeidenFragefassungen() throws {
        let basis = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: basis) }
        func speicher(_ profil: String) throws -> Reisespeicher {
            try Reisespeicher(basis: basis, profileID: profil) { $0.base64EncodedString() }
        }
        var h = Lernreise()
        func weiter(_ a: Lernreise.Aktion, _ zeit: Int64) throws {
            let alt = h
            try #require(h.anwenden(a, zeit: zeit) == true)
            try speicher("hase").speichern(h, nach: alt)
            let geladen = try speicher("hase").laden()
            try #require(geladen == h)
            h = geladen
        }
        try weiter(.profil(.luzern, 2), 90)
        let s = try #require(Lernstation.finden("MI.1.2.a"))
        let ab = 100 + 3 * tag
        for nr in 1...2 {
            let id = ID(s.code, .luzern, nr)
            let start = nr == 1 ? 100 : ab - 1
            let ende = nr == 1 ? 100 : ab + 1
            try weiter(.stationV1(id, .forschen(UUID())), start)
            for zug: Schritt in [.aufdecken(.ohneText), .einschätzen(.ändern),
                                 nr == 1 ? .zurFrage : .zurFrageV2,
                                 nr == 1 ? .auswahl : .auswahlV2(vertauscht: true)] {
                try weiter(.stationV1(id, zug), ende)
            }
            let b = try #require(h.stationen.blatt(.luzern, s.code))
            let i = try #require(b.antworten.firstIndex(of: s.antworten[s.richtig]))
            try weiter(.stationV1(id, .abgeben(.wahl(i))), ende)
            #expect(h.stationen.termin(.luzern, s.code, jetzt: ende) == ab)
        }
        #expect(h.stationen.stand(.luzern, s.code, jetzt: ab + 1) == .fällig)
        #expect(try speicher("vogel").laden().stationen.belege.isEmpty)
    }
}
