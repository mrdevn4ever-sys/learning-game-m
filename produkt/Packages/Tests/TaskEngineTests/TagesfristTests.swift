import Testing
@testable import TaskEngine

struct TagesfristTests {
    private let ziel = "mathematik-1-paare-zusatz"
    private let tag: Int64 = 86_400

    private func abschliessen(_ h: inout Lernreise, _ wert: Tagesheft.Angabe,
                              beginn: Int64, ende: Int64? = nil, art: Tagesweg.Art = .einstieg) throws -> Tagesheft.Blatt {
        let w = try #require(Tagesweg.finden(ziel, ort: h.kanton))
        let id = h.tagesheft.nächstes(w, art: art)
        try #require(h.anwenden(.tageszielV1(id, .beginnen), zeit: beginn) == true)
        try #require(h.anwenden(.tageszielV1(id, .vergleichen), zeit: beginn) == true)
        try #require(h.anwenden(.tageszielV1(id, .einschätzen(wert)), zeit: ende ?? beginn) == true)
        return try #require(h.tagesheft.letzterEintrag(id.ort, ziel: ziel))
    }

    @Test func beginnVorAmUndNachDemTerminBeiSpaeterEinschaetzung() throws {
        let ab = 100 + tag
        let ende = ab + 2
        for beginn in [ab - 1, ab, ab + 1] {
            var h = Lernreise()
            let alt = try abschliessen(&h, .unsicher, beginn: 100)
            let neu = try abschliessen(&h, .erklärt, beginn: beginn, ende: ende, art: .knacknuss)
            let erwartet = beginn < ab ? ab : ende + 3 * tag
            #expect(h.tagesheft.termin(neu, jetzt: ende) == erwartet)
            #expect(h.tagesheft.termin(alt, jetzt: ende) == nil)
            #expect(h.tagesheft.blätter.first == alt && neu.angabe == .erklärt)
            let plan = try #require(h.tagesideen([neu.weg], jetzt: ende).first)
            #expect(plan.tagesfrist == erwartet && plan.tageszielFällig == (beginn < ab))
            #expect(plan.art == .knacknuss && plan.anlass == .eigeneAngabe)
        }
    }

    @Test func mehrmalsFruehGeuebtKannDieFristNurVerkuerzen() throws {
        var h = Lernreise()
        let erster = try abschliessen(&h, .erklärt, beginn: 100)
        #expect(h.tagesheft.termin(erster, jetzt: 100) == 100 + 3 * tag)
        let früher = try abschliessen(&h, .üben, beginn: 110, ende: 120)
        let ab = 120 + tag
        #expect(h.tagesheft.termin(früher, jetzt: 120) == ab)
        for wert in Tagesheft.Angabe.allCases {
            let neu = try abschliessen(&h, wert, beginn: 130)
            #expect(h.tagesheft.termin(neu, jetzt: 130) == ab)
            #expect(h.tagesideen([neu.weg], jetzt: ab - 1).first?.fällig == false)
            #expect(h.tagesideen([neu.weg], jetzt: ab).first?.fällig == true)
        }
        let fällig = try abschliessen(&h, .erklärt, beginn: ab)
        #expect(h.tagesheft.termin(fällig, jetzt: ab) == ab + 3 * tag)
    }

    @Test func kantoneUndWiedergabeBehaltenDieEigenenTermine() throws {
        var h = Lernreise()
        _ = try abschliessen(&h, .unsicher, beginn: 100)
        try #require(h.anwenden(.profil(.bern, 1), zeit: 101) == true)
        let bern = try abschliessen(&h, .erklärt, beginn: 102)
        try #require(h.anwenden(.profil(.luzern, 1), zeit: 103) == true)
        let luzern = try abschliessen(&h, .erklärt, beginn: 104)
        var erneut = Lernreise()
        for s in h.schritte {
            try #require(erneut.anwenden(s.aktion, zeit: s.zeit) == true)
        }
        #expect(erneut == h)
        #expect(erneut.tagesheft.termin(bern, jetzt: 104) == 102 + 3 * tag)
        #expect(erneut.tagesheft.termin(luzern, jetzt: 104) == 100 + tag)
    }

    @Test func uhrsprungVorBeginnUndImOffenenBlatt() throws {
        for zeit: Int64 in [0, 90] {
            var h = Lernreise()
            let alt = try abschliessen(&h, .unsicher, beginn: 100)
            let id = h.tagesheft.nächstes(alt.weg, art: .knacknuss)
            try #require(h.anwenden(.tageszielV1(id, .beginnen), zeit: 110) == true)
            try #require(h.anwenden(.profil(.bern, 1), zeit: zeit) == true)
            try #require(h.anwenden(.profil(.luzern, 1), zeit: 120) == true)
            try #require(h.anwenden(.tageszielV1(id, .vergleichen), zeit: 130) == true)
            try #require(h.anwenden(.tageszielV1(id, .einschätzen(.erklärt)), zeit: 140) == true)
            let plan = try #require(h.tagesideen([alt.weg], jetzt: 100 + tag).first)
            #expect(plan.tagesfristOffen && plan.tagesfrist == nil && !plan.fällig)
            let frisch = try abschliessen(&h, .üben, beginn: 150)
            #expect(h.tagesheft.termin(frisch, jetzt: 150) == 150 + tag)
            let zurück = try abschliessen(&h, .erklärt, beginn: 145)
            #expect(h.tagesheft.termin(zurück, jetzt: 145) == 145 + 3 * tag)
        }
    }

    @Test func letzterDarstellbarerTerminBleibtBisZumFaelligenBeginn() throws {
        let ende: Int64 = 253_402_300_799
        var h = Lernreise()
        let erster = try abschliessen(&h, .üben, beginn: ende - tag)
        #expect(h.tagesheft.termin(erster, jetzt: ende) == ende)
        let früh = try abschliessen(&h, .erklärt, beginn: ende - 1)
        #expect(h.tagesheft.termin(früh, jetzt: ende) == ende)
        #expect(h.tagesheft.termin(früh, jetzt: ende + 1) == nil)
        let neu = try abschliessen(&h, .üben, beginn: ende)
        #expect(h.tagesheft.termin(neu, jetzt: ende) == nil)
        #expect(h.tagesideen([neu.weg], jetzt: ende).first?.tagesfristOffen == true)
    }
}
