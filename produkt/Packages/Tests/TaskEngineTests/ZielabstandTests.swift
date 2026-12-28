import Foundation
import Testing
@testable import TaskEngine

struct ZielabstandTests {
    private let ziel = "ma-1-doppelt"
    private let tag: Int64 = 86_400

    private func setze(_ h: inout Lernreise, _ aktion: Lernreise.Aktion, _ zeit: Int64 = 100) throws {
        let ok = h.anwenden(aktion, zeit: zeit)
        try #require(ok, "\(aktion)")
    }

    private func beginne(_ h: inout Lernreise, _ teil: Zielweg.Teil, _ zeit: Int64 = 100) throws -> Zielkennung {
        let id = h.zieljournal.nächste(ziel, teil)
        try setze(&h, .zielwegV1(id, .beginnen), zeit)
        return id
    }

    @Test func beideKantoneErreichenJedesEigeneBlattDesselbenZiels() throws {
        let weg = try #require(Zielweg.finden(ziel))
        let anderes = try #require(Zielweg.finden("nmg-1-sinn-v1"))
        for erster in Reisekanton.allCases {
            let zweiter: Reisekanton = erster == .bern ? .luzern : .bern
            for a in Zielweg.Teil.allCases {
                for b in Zielweg.Teil.allCases where a != b {
                    var h = Lernreise()
                    if erster != h.kanton { try setze(&h, .profil(erster, 1)) }
                    let eins = try beginne(&h, a)
                    try setze(&h, .profil(zweiter, 1))
                    let zwei = try beginne(&h, b)
                    try setze(&h, .zielwegV1(zwei, .tipp))
                    let vorher = h
                    for (ort, id) in [(erster, eins), (zweiter, zwei)] {
                        let plan = h.zieljournal.empfehlung(ziel, jetzt: 110, kanton: ort)
                        let heute = try #require(h.zieljournal.tagesziel([anderes, weg], jetzt: 110, kanton: ort))
                        #expect(heute.id == ziel && heute.wahl == plan)
                        #expect(plan.teil == id.teil)
                        let v = try #require(h.zieljournal.spur(ziel).offen[plan.teil])
                        #expect(v.id == id && v.kanton == ort)
                        #expect(v.tipps == (ort == zweiter ? 1 : 0))
                    }
                    #expect(h == vorher && h.zieljournal.belege.isEmpty)
                    #expect(h.weiterlernen.map(\.weg) == [.ziel(zwei)])
                    try setze(&h, .profil(erster, 1))
                    #expect(h.weiterlernen.map(\.weg) == [.ziel(eins)])
                }
            }
        }
    }

    @Test func eigenePauseBleibtNachSpeichernUndLadenBeimRichtigenVersuch() throws {
        let basis = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: basis) }
        let ort = try Reisespeicher(basis: basis, profileID: "original") { $0.base64EncodedString() }
        var h = Lernreise()
        let lu = try beginne(&h, .einstieg)
        try setze(&h, .profil(.bern, 1))
        let be = try beginne(&h, .üben)
        try setze(&h, .zielwegV1(be, .tipp))
        var neu = Lernreise()
        for schritt in h.schritte {
            let alt = neu
            try setze(&neu, schritt.aktion, schritt.zeit)
            try ort.speichern(neu, nach: alt)
            neu = try ort.laden()
        }
        #expect(neu == h)
        let plan = neu.zieljournal.empfehlung(ziel, jetzt: 120, kanton: neu.kanton)
        #expect(neu.zieljournal.nächste(ziel, plan.teil) == be)
        #expect(neu.zieljournal.versuch(be)?.tipps == 1)
        #expect(neu.zieljournal.versuch(lu)?.tipps == 0)
        try setze(&neu, .zielwegV1(be, .abgeben(.tastatur(.alternative))), 120)
        #expect(neu.zieljournal.belege.map(\.id) == [be])
        #expect(neu.zieljournal.versuch(lu) == h.zieljournal.versuch(lu))
        try setze(&neu, .profil(.luzern, 1), 121)
        #expect(neu.zieljournal.empfehlung(ziel, jetzt: 121, kanton: .luzern).teil == .einstieg)
        #expect(neu.weiterlernen.map(\.weg) == [.ziel(lu)])
    }

    @Test func fremdePauseHatKeinenVorrangUndBlockierterTeilIstKeinTagesziel() throws {
        let weg = try #require(Zielweg.finden(ziel))
        let anderes = try #require(Zielweg.finden("nmg-1-sinn-v1"))
        var h = Lernreise()
        _ = try beginne(&h, .üben)
        try setze(&h, .profil(.bern, 1))
        let journal = h.zieljournal
        #expect(journal.empfehlung(ziel, jetzt: 101, kanton: .bern).teil == .einstieg)
        #expect(journal.tagesziel([anderes, weg], jetzt: 101, kanton: .bern)?.id == anderes.id)
        #expect(journal.empfehlung(ziel, jetzt: 101).teil == .üben)
        try setze(&h, .profil(.luzern, 1))
        _ = try beginne(&h, .einstieg)
        try setze(&h, .profil(.bern, 1))
        #expect(h.zieljournal.tagesziel([weg], jetzt: 101, kanton: .bern) == nil)
        #expect(h.zieljournal.tagesziel([weg, anderes], jetzt: 101, kanton: .bern)?.id == anderes.id)
    }

    @Test func eigeneZusatzfrageBleibtNebenAnderenBlaetternErreichbarOhneTerminwechsel() throws {
        let weg = try #require(Zielweg.finden(ziel))
        var h = Lernreise()
        let übung = try beginne(&h, .üben)
        try setze(&h, .zielwegV1(übung, .abgeben(.tastatur(.ziel))))
        let t = 100 + tag
        let anker = try beginne(&h, .anwenden, t)
        try setze(&h, .zielwegV1(anker, .abgeben(.tastatur(.ziel))), t)
        try setze(&h, .zielwegV1(übung, .probeV1(.öffnen(.wechsel))), t)
        try setze(&h, .zielwegV1(übung, .probeV1(.tipp(.wechsel))), t)
        try setze(&h, .profil(.bern, 1), t)
        let bern = try beginne(&h, .üben, t)
        try setze(&h, .profil(.luzern, 1), t)
        _ = try beginne(&h, .wiederholen, t)
        let journal = h.zieljournal
        let plan = journal.empfehlung(ziel, jetzt: t, kanton: .luzern)
        let heute = try #require(journal.tagesziel([weg], jetzt: t, kanton: .luzern))
        #expect(plan.teil == .wiederholen && plan.ab == t + 3 * tag)
        #expect(heute.wahl.teil == übung.teil && heute.hinweis.contains("Zusatzfrage"))
        #expect(heute.wahl.ab == plan.ab && !heute.wahl.fällig)
        #expect(journal.fortsetzen(ziel, kanton: .luzern) == übung)
        #expect(journal.fortsetzen(ziel, kanton: .bern) == nil)
        let dort = try #require(journal.tagesziel([weg], jetzt: t, kanton: .bern))
        #expect(dort.wahl.teil == bern.teil && !dort.hinweis.contains("Zusatzfrage"))
        try setze(&h, .zielwegV1(übung, .probeV1(.auslassen(.wechsel))), t + tag)
        let später = try #require(h.zieljournal.tagesziel([weg], jetzt: t + tag, kanton: .luzern))
        #expect(später.wahl.teil == .wiederholen && später.wahl.ab == plan.ab)
        #expect(h.zieljournal.versuch(bern) == journal.versuch(bern))
    }
}
