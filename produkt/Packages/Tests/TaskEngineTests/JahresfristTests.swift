import Foundation
import Testing
@testable import TaskEngine

struct JahresfristTests {
    private typealias S = Jahresmappe.Schritt
    private typealias K = Jahresmappe.Kennung
    private let tag: Int64 = 86_400

    private func schritte(_ h: inout Lernreise, _ id: K, _ züge: [S], _ t: Int64) throws {
        for zug in züge {
            try #require(h.anwenden(.jahresauftragV1(id, zug), zeit: t) == true)
        }
    }

    private func aufgabe() throws -> Jahresauftrag {
        try #require(Jahresauftrag.finden("jahr-v1-mathematik-1-praxis-v1"))
    }

    @discardableResult
    private func pause(_ h: inout Lernreise, _ a: Jahresauftrag, _ t: Int64,
                       kurz: Bool = false) throws -> K {
        let id = h.jahresmappe.nächsteKennung(a, in: h.kanton)
        try schritte(&h, id, [.öffnen, .vorgehen(.zeichnen, nil), .wählen(a.richtig), .bestätigen,
                             .einschätzen(kurz ? .unsicher : .passt)], t)
        return id
    }

    @Test func alleJahresauftraegeBeiBeidenFristenUndImWiederblick() throws {
        var anzahl = 0
        for k in Reisekanton.allCases {
            for a in Jahresauftrag.alle where k.fächer(stufe: a.stufe).contains(a.fach) {
                for kurz in [true, false] {
                    var h = Lernreise()
                    h.anwenden(.profil(k, a.stufe), zeit: 50)
                    let id = try pause(&h, a, 100, kurz: kurz)
                    let ab = 100 + (kurz ? tag : 3 * tag)
                    #expect(h.jahresmappe.termin(id, jetzt: 100) == ab)
                    #expect(Wiederblick(h, jetzt: ab - 1).punkte.isEmpty)
                    let ziel = try #require(Wiederblick(h, jetzt: ab).punkte.first)
                    #expect(ziel.weg == .jahr(id) && ziel.fach == a.fach && ziel.titel == a.titel)
                    var rechtzeitig = h
                    try schritte(&h, id, [.übertragen], ab - 1)
                    try schritte(&rechtzeitig, id, [.übertragen], ab)
                    #expect(!h.verfügbar(ziel, jetzt: ab))
                    try schritte(&h, id, [.vergleichen, .rückblick(.passt)], ab + 1)
                    try schritte(&rechtzeitig, id, [.vergleichen, .rückblick(.passt)], ab + 1)
                    #expect(h.jahresmappe.blätter.last?.frühGeübt == true)
                    #expect(h.jahresmappe.empfehlung(id, jetzt: ab + 1) == .fällig)
                    #expect(Wiederblick(h, jetzt: ab + 1).punkte.map(\.weg) == [.jahr(id)])
                    #expect(rechtzeitig.jahresmappe.empfehlung(id, jetzt: ab + 1) == nil)
                    #expect(Wiederblick(rechtzeitig, jetzt: ab + 1).punkte.isEmpty)
                    anzahl += 1
                }
            }
        }
        #expect(anzahl == 248)
    }

    @Test func frueherNeustartVerkuerztOderBehaeltUndPuenktlicherErsetzt() throws {
        let a = try aufgabe()
        for kurz in [true, false] {
            var h = Lernreise()
            let id = try pause(&h, a, 100, kurz: kurz)
            let ab = 100 + (kurz ? tag : 3 * tag)
            try schritte(&h, id, [.übertragen, .vergleichen, .rückblick(.unsicher)], 101)
            let zweite = try pause(&h, a, 200, kurz: !kurz)
            let soll = kurz ? ab : 200 + tag
            #expect(h.jahresmappe.empfehlung(id, jetzt: ab) == nil)
            #expect(h.jahresmappe.termin(zweite, jetzt: 201) == soll)
            try schritte(&h, zweite, [.übertragen, .vergleichen, .rückblick(.offen)], 201)
            let dritte = try pause(&h, a, 205)
            #expect(h.jahresmappe.termin(dritte, jetzt: 205) == soll)
            try schritte(&h, dritte, [.übertragen, .vergleichen, .rückblick(.passt)], 210)
            let punkt = try #require(Wiederblick(h, jetzt: soll).punkte.first)
            let vierte = try pause(&h, a, soll)
            #expect(!h.verfügbar(punkt, jetzt: soll))
            #expect(h.jahresmappe.termin(vierte, jetzt: soll) == soll + 3 * tag)
        }
    }

    @Test func uebernahmeUeberNeustartMitWechselZwischenBeidenKantonen() throws {
        var h = Lernreise()
        let a = try aufgabe()
        let id = try pause(&h, a, 100, kurz: true)
        try schritte(&h, id, [.übertragen, .vergleichen, .rückblick(.passt)], 200)
        h.anwenden(.profil(.bern, 1), zeit: 205)
        let andere = try pause(&h, a, 210)
        #expect(Wiederblick(h, jetzt: 100 + tag).punkte.isEmpty)
        let daten = try JSONEncoder().encode(h.schritte)
        var neu = Lernreise()
        for s in try JSONDecoder().decode([Lernreise.Schritt].self, from: daten) {
            try #require(neu.anwenden(s.aktion, zeit: s.zeit) == true)
        }
        #expect(neu == h)
        neu.anwenden(.profil(.luzern, 1), zeit: 220)
        #expect(Wiederblick(neu, jetzt: 100 + tag).punkte.map(\.weg) == [.jahr(id)])
        #expect(neu.jahresmappe.termin(andere, jetzt: 220) == 210 + 3 * tag)
        let beleg = try #require(a.nachweis(.luzern))
        #expect(neu.bericht().contains(beleg.einordnung))
        let zusatz = try #require(a.zusatzfrage)
        #expect(!neu.bericht().contains(zusatz.beispiel))
    }

    @Test func ruecksprungLoestDieUebernahmeOhneVerlustDerAngaben() throws {
        var h = Lernreise()
        let a = try aufgabe()
        let id = try pause(&h, a, 100, kurz: true)
        try schritte(&h, id, [.übertragen, .vergleichen, .rückblick(.offen)], 120)
        h.anwenden(.profil(.bern, 1), zeit: 20)
        h.anwenden(.profil(.luzern, 1), zeit: 200)
        #expect(h.jahresmappe.empfehlung(id, jetzt: tag + 200) == .zeitOffen)
        #expect(Wiederblick(h, jetzt: tag + 200).zeitUnklar)
        let neu = try pause(&h, a, 220)
        #expect(h.jahresmappe.termin(neu, jetzt: 221) == 220 + 3 * tag)
        #expect(h.jahresmappe.blätter.first?.rückblick == .offen)
    }

    @Test func auftraegeNachWahlHilfeUndSelbstauskunft() throws {
        let a = try aufgabe()
        for art in 0...3 {
            var h = Lernreise()
            let id = h.jahresmappe.nächsteKennung(a, in: .luzern)
            try schritte(&h, id, [.öffnen], 1)
            if art == 2 { try schritte(&h, id, [.hilfe(1)], 2) }
            try schritte(&h, id, [.vorgehen(.legen, nil), .wählen(art == 0 ? 1 - a.richtig : a.richtig)], 3)
            #expect(h.jahresmappe.blätter.last?.übungsweg == nil)
            try schritte(&h, id, [.bestätigen, .einschätzen(art == 1 ? .unsicher : .passt)], 4)
            let soll: [Jahresmappe.Blatt.Übungsweg] = [.vergleichen, .mitHilfe, .selbstVersuchen, .weiterdenken]
            #expect(h.jahresmappe.blätter.last?.übungsweg == soll[art])
        }
    }
}
