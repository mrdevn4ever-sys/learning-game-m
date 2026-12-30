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

    private func beginneV2(_ h: inout Lernreise, _ teil: Zielweg.Teil, _ zeit: Int64) throws -> Zielkennung {
        let id = h.zieljournal.nächste(ziel, teil)
        try setze(&h, .zielwegV2(id, .beginnen), zeit)
        return id
    }

    @Test func fremderKantonKannWederNeueNochAlteOffeneAufgabenAendern() throws {
        for ort in Reisekanton.allCases {
            let anderer: Reisekanton = ort == .luzern ? .bern : .luzern
            for teil in Zielweg.Teil.allCases {
                for alt in [false, true] {
                    var h = Lernreise()
                    if h.kanton != ort { try setze(&h, .profil(ort, 1)) }
                    let id: Zielkennung
                    if alt { id = try beginne(&h, teil) }
                    else { id = try beginneV2(&h, teil, 100) }
                    for auswahl in [false, true] {
                        var kopie = h
                        if auswahl { try setze(&kopie, .zielwegV2(id, .auswahl)) }
                        try setze(&kopie, .profil(anderer, 1), 101)
                        let vor = kopie
                        let schritte: [Zielweg.Schritt] = auswahl
                            ? [.tastaturV1, .abgeben(.auswahl(0))]
                            : [.tipp, .darstellung, .vorlesen, .grundlageV1(.öffnen), .auswahl, .abgeben(.tastatur(.ziel)),
                               .abgeben(.schreibblattV1(.ziel))]
                        for schritt in schritte {
                            let ok = kopie.anwenden(.zielwegV2(id, schritt), zeit: 0)
                            #expect(!ok && kopie == vor)
                            if !alt || auswahl {
                                // Auch ein später zugespielter V1-Schritt darf bei einem
                                // neuen oder bereits übernommenen Blatt nichts ändern.
                                let rückgriff = kopie.anwenden(.zielwegV1(id, schritt), zeit: 0)
                                #expect(!rückgriff && kopie == vor)
                            }
                        }
                        try setze(&kopie, .profil(ort, 1), 102)
                        #expect(kopie.weiterlernen.map(\.weg) == [.ziel(id)])
                        if auswahl { try setze(&kopie, .zielwegV2(id, .tastaturV1), 103) }
                        try setze(&kopie, .zielwegV2(id, .abgeben(.tastatur(.ziel))), 104)
                        let b = try #require(kopie.zieljournal.beobachtung(id, kanton: ort))
                        #expect(b.versuch.kanton == ort && b.kanton == ort)
                        #expect(b.versuch.hilfe == auswahl && kopie.weiterlernen.isEmpty)
                        #expect(kopie.zieljournal.imAktuellenAbschnitt(b))
                        var geladen = Lernreise()
                        for schritt in kopie.schritte {
                            let ok = geladen.wiedergeben(schritt)
                            try #require(ok)
                        }
                        #expect(geladen == kopie)
                    }
                }
            }
        }
    }

    @Test func altversuchMitOffenemTippBleibtNachDemLadenAnDenBeginnGebunden() throws {
        let basis = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: basis) }
        let ort = try Reisespeicher(basis: basis, profileID: "original") { $0.base64EncodedString() }
        var alt = Lernreise()
        let id = try beginne(&alt, .üben)
        try setze(&alt, .profil(.bern, 1), 101)
        // Bereits gespeicherte V1-Schritte bleiben in der ursprünglichen Reihenfolge lesbar.
        try setze(&alt, .zielwegV1(id, .tipp), 102)
        var h = Lernreise()
        for s in alt.schritte {
            let vor = h
            try setze(&h, s.aktion, s.zeit)
            try ort.speichern(h, nach: vor)
        }
        h = try ort.laden()
        #expect(h == alt && h.weiterlernen.isEmpty)
        let übernommen = h.anwenden(.zielwegV2(id, .abgeben(.tastatur(.ziel))), zeit: 103)
        #expect(!übernommen && h == alt)
        try setze(&h, .profil(.luzern, 1), 104)
        try ort.speichern(h, nach: alt)
        #expect(h.weiterlernen.map(\.weg) == [.ziel(id)])
        let wiederOffen = h
        try setze(&h, .zielwegV2(id, .abgeben(.tastatur(.ziel))), 105)
        try ort.speichern(h, nach: wiederOffen)
        let geladen = try ort.laden()
        #expect(geladen == h && geladen.weiterlernen.isEmpty)
        let b = try #require(h.zieljournal.beobachtung(id))
        #expect(b.versuch.tipps == 1 && b.versuch.hilfe && b.kanton == .luzern)
    }

    @Test func fehlenderBeginnUndUhrsprungZaehlenWederAlsTerminNochAlsAbstand() throws {
        let fälle: [(Int64, Int64?, Int64)] = [(0, nil, 100), (200, nil, 100), (100, nil, 0),
                                              (100, 90, 110), (100, 0, 110)]
        for (start, dazwischen, ende) in fälle {
            var h = Lernreise()
            let alt = try beginneV2(&h, .üben, start)
            if let dazwischen { try setze(&h, .zielwegV2(alt, .tipp), dazwischen) }
            try setze(&h, .zielwegV2(alt, .abgeben(.tastatur(.ziel))), ende)
            let b = try #require(h.zieljournal.beobachtung(alt))
            #expect(b.passt && b.pause == nil && !h.zieljournal.imAktuellenAbschnitt(b))
            let neu = 200 + tag
            let plan = h.zieljournal.empfehlung(ziel, jetzt: neu)
            #expect(plan.zeitOffen && !plan.fällig && plan.ab == nil)
            let blick = Wiederblick(h, jetzt: neu)
            #expect(blick.zeitUnklar && blick.punkte.isEmpty)
            #expect(!blick.ansage().contains("nichts fällig"))

            var erneut = Lernreise()
            for s in h.schritte { try setze(&erneut, s.aktion, s.zeit) }
            #expect(erneut == h && Wiederblick(erneut, jetzt: neu) == blick)
            let frisch = try beginneV2(&erneut, .anwenden, neu)
            try setze(&erneut, .zielwegV2(frisch, .abgeben(.tastatur(.ziel))), neu)
            let erste = try #require(erneut.zieljournal.beobachtung(frisch))
            #expect(erste.pause == nil && erste.tage == 1)
            #expect(erneut.zieljournal.empfehlung(ziel, jetzt: neu).ab == neu + tag)
            let vorher = Wiederblick(erneut, jetzt: neu + tag - 1)
            #expect(!vorher.zeitUnklar && vorher.punkte.isEmpty)
            let jetzt = Wiederblick(erneut, jetzt: neu + tag)
            #expect(jetzt.punkte.map(\.weg) == [.übungsweg(ziel)])
            let später = try beginneV2(&erneut, .wiederholen, neu + tag)
            try setze(&erneut, .zielwegV2(später, .abgeben(.tastatur(.ziel))), neu + tag)
            let zweite = try #require(erneut.zieljournal.beobachtung(später))
            #expect(zweite.pause == tag && zweite.tage == 3)
        }
    }

    @Test func altesBlattMitTippOderFehlerVerkuerztKeineNeueDreitagesfrist() throws {
        var basis = Lernreise()
        let alt = try beginneV2(&basis, .wiederholen, 500_000)
        let eins = try beginneV2(&basis, .üben, 100)
        try setze(&basis, .zielwegV2(eins, .abgeben(.tastatur(.ziel))), 100)
        let zwei = try beginneV2(&basis, .anwenden, 100 + tag)
        try setze(&basis, .zielwegV2(zwei, .abgeben(.tastatur(.ziel))), 100 + tag)
        let termin = 100 + 4 * tag
        #expect(basis.zieljournal.empfehlung(ziel, jetzt: 100 + tag).ab == termin)
        for tipp in [false, true] {
            var h = basis
            if tipp { try setze(&h, .zielwegV2(alt, .tipp), 101 + tag) }
            let wert: Zielweg.Fall.Vergleich = tipp ? .ziel : .alternative
            try setze(&h, .zielwegV2(alt, .abgeben(.tastatur(wert))), 102 + tag)
            let b = try #require(h.zieljournal.beobachtung(alt))
            #expect(b.passt == tipp && b.versuch.hilfe == tipp && b.pause == nil)
            #expect(h.zieljournal.empfehlung(ziel, jetzt: 102 + tag).ab == termin)
            #expect(Wiederblick(h, jetzt: termin - 1).punkte.isEmpty)
            #expect(Wiederblick(h, jetzt: termin).punkte.map(\.weg) == [.übungsweg(ziel)])
            try setze(&h, .profil(.bern, 1), 90)
            #expect(h.zieljournal.empfehlung(ziel, jetzt: termin).zeitOffen)
        }
    }
}
