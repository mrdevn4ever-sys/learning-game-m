import Foundation
import Testing
import TaskEngine

struct JahresablageTests {
    /// Pro Test ein isolierter Ordner. Für jeden neuen Schritt wird ein
    /// frischer Dateizugriff geöffnet und das gesamte Journal neu abgespielt.
    private struct Probe {
        let basis = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        var heft = Lernreise()

        func ort(_ profil: String = "hase") throws -> Reisespeicher {
            try Reisespeicher(basis: basis, profileID: profil) { $0.base64EncodedString() }
        }

        func entfernen() { try? FileManager.default.removeItem(at: basis) }

        mutating func weiter(_ aktion: Lernreise.Aktion, zeit: Int64 = 100) throws {
            var neu = heft
            try #require(neu.anwenden(aktion, zeit: zeit) == true)
            try ort().speichern(neu, nach: heft)
            heft = try ort().laden()
            try #require(heft == neu)
        }

        mutating func jahr(_ id: Jahresmappe.Kennung, _ schritt: Jahresmappe.Schritt, zeit: Int64 = 100) throws {
            try weiter(.jahresauftragV1(id, schritt), zeit: zeit)
        }
    }

    private func auftrag() throws -> Jahresauftrag {
        try #require(Jahresauftrag.finden("jahr-v1-mathematik-1-praxis-v1"))
    }

    @Test func jahresblattNachJedemSchrittBisZumZweitenVersuchWiederherstellen() throws {
        var p = Probe()
        defer { p.entfernen() }
        let a = try auftrag()
        let id = Jahresmappe.Kennung(.luzern, a.id, 1)
        try p.jahr(id, .öffnen)
        try p.jahr(id, .hilfe(1))
        let entwurf = try #require(p.heft.jahresmappe.letzter(a, in: .luzern))
        #expect(entwurf.phase == .arbeiten && entwurf.hilfe == 1)
        #expect(entwurf.weg == nil && entwurf.abgabe == nil)
        try p.jahr(id, .vorgehen(.legen, nil))
        try p.jahr(id, .wählen(1 - a.richtig))
        let offen = try #require(p.heft.jahresmappe.letzter(a, in: .luzern))
        #expect(offen.wahl == 1 - a.richtig && offen.passt == nil)
        try p.jahr(id, .wählen(a.richtig))
        try p.jahr(id, .bestätigen, zeit: 130)
        try p.jahr(id, .einschätzen(.unsicher), zeit: 180)
        #expect(p.heft.jahresmappe.empfehlung(id, jetzt: 86_580) == .fällig)
        try p.jahr(id, .übertragen, zeit: 86_580)
        let wechsel = try #require(p.heft.jahresmappe.letzter(a, in: .luzern))
        #expect(wechsel.phase == .übertragen && wechsel.abstand == 86_400)
        #expect(wechsel.passt == true && wechsel.abgabe == 130)
        #expect(wechsel.angabe == .unsicher && wechsel.rückblick == nil)
        try p.jahr(id, .vergleichen, zeit: 86_590)
        try p.jahr(id, .rückblick(.üben), zeit: 86_600)
        let fertig = try #require(p.heft.jahresmappe.letzter(a, in: .luzern))
        #expect(fertig.phase == .fertig && fertig.rückblick == .üben)
        let neu = p.heft.jahresmappe.nächsteKennung(a, in: .luzern)
        #expect(neu.nummer == 2)
        try p.jahr(neu, .öffnen, zeit: 86_650)
        #expect(p.heft.jahresmappe.blätter.count == 2)
        #expect(p.heft.jahresmappe.blätter.first == fertig)
        let start = try #require(p.heft.jahresmappe.letzter(a, in: .luzern))
        #expect(start.hilfe == 0 && start.wahl == nil && start.angabe == nil && start.rückblick == nil)
    }

    @Test func jahresblattUndPausierteModulrundeBehaltenEigeneAntworten() throws {
        var p = Probe()
        defer { p.entfernen() }
        let a = try auftrag()
        let id = Jahresmappe.Kennung(.luzern, a.id, 1)
        try p.weiter(.klassenmathe)
        try p.weiter(.wählen(0))
        try p.weiter(.prüfen)
        try p.weiter(.weiter)
        try p.weiter(.beenden)
        let spiel = try #require(p.heft.pausen.first)
        let bilanz = try #require(Jahresbilanz(heft: p.heft, fach: .mathematik))
        try p.weiter(bilanz.start)
        try p.weiter(.tipp)
        try p.weiter(.wählen(1))
        let modul = try #require(p.heft.runde)
        #expect(modul.istModultest)
        try p.weiter(.beenden)
        let antworten = p.heft.verlauf
        try p.jahr(id, .öffnen)
        try p.jahr(id, .vorgehen(.zeichnen, nil))
        try p.jahr(id, .wählen(a.richtig))
        try p.jahr(id, .bestätigen)
        #expect(p.heft.verlauf == antworten && p.heft.kapitelnotizen.isEmpty)
        #expect(p.heft.pausen == [spiel, modul])
        let mappe = p.heft.jahresmappe.blätter
        try p.weiter(.fortsetzen(modul.nummer))
        #expect(p.heft.runde == modul)
        try p.weiter(.prüfen)
        #expect(p.heft.verlauf.count == 2 && p.heft.verlauf.last?.mitTipp == true)
        #expect(p.heft.verlauf.last?.wahl == 1 && p.heft.verlauf.last?.karte == modul.karte)
        try p.weiter(.beenden)
        try p.weiter(.fortsetzen(spiel.nummer))
        #expect(p.heft.runde == spiel && p.heft.jahresmappe.blätter == mappe)
    }

    @Test func jahresblattNachKantonswechselGetrenntFortsetzen() throws {
        var p = Probe()
        defer { p.entfernen() }
        let a = try auftrag()
        let lu = Jahresmappe.Kennung(.luzern, a.id, 1)
        let be = Jahresmappe.Kennung(.bern, a.id, 1)
        try p.jahr(lu, .öffnen)
        try p.jahr(lu, .vorgehen(.zeichnen, nil))
        try p.jahr(lu, .wählen(a.richtig))
        let vorher = try #require(p.heft.jahresmappe.letzter(a, in: .luzern))
        try p.weiter(.profil(.bern, 1))
        #expect(p.heft.jahresmappe.letzter(a, in: .bern) == nil)
        var fremd = p.heft
        #expect(fremd.anwenden(.jahresauftragV1(lu, .bestätigen)) == false)
        #expect(fremd == p.heft)
        try p.jahr(be, .öffnen)
        try p.jahr(be, .vorgehen(.erzählen, nil))
        try p.jahr(be, .wählen(1 - a.richtig))
        try p.jahr(be, .bestätigen)
        try p.weiter(.profil(.luzern, 1))
        #expect(p.heft.jahresmappe.letzter(a, in: .luzern) == vorher)
        try p.jahr(lu, .bestätigen)
        #expect(p.heft.jahresmappe.letzter(a, in: .bern)?.passt == false)
        #expect(p.heft.jahresmappe.letzter(a, in: .luzern)?.passt == true)
        #expect(p.heft.jahresmappe.blätter.count == 2)
    }

    @Test func jahresexportVerbirgtOffeneUndVerworfeneWahl() async throws {
        var p = Probe()
        defer { p.entfernen() }
        let a = try auftrag()
        let id = Jahresmappe.Kennung(.luzern, a.id, 1)
        let ablage = Reiseablage.gemeinsam
        try p.jahr(id, .öffnen)
        try p.jahr(id, .vorgehen(.planen, nil))
        let vorWahl = try await ablage.bericht(p.ort(), erwartet: p.heft)
        try p.jahr(id, .wählen(1 - a.richtig))
        let offen = try await ablage.bericht(p.ort(), erwartet: p.heft)
        #expect(offen == vorWahl)
        #expect(!offen.contains(a.frage))
        for antwort in a.antworten { #expect(!offen.contains(antwort)) }
        try p.jahr(id, .wählen(a.richtig))
        try p.jahr(id, .bestätigen, zeit: 110)
        try p.jahr(id, .einschätzen(.unsicher), zeit: 120)
        let text = try await ablage.bericht(p.ort(), erwartet: p.heft)
        #expect(text.contains(a.frage) && text.contains(a.antworten[a.richtig]))
        #expect(text.contains("1970-01-01T00:01:50Z"))
        #expect(text.contains(Jahresmappe.Vorgehen.planen.text))
        #expect(text.contains(Jahresmappe.Eindruck.unsicher.text))
        #expect(text.contains("ungeprüft"))
        for ausgelassen in [a.antworten[1 - a.richtig], a.auftrag, a.beispiel, a.wechsel, a.probe, "hase"] {
            #expect(!text.contains(ausgelassen))
        }
    }

    @Test func jahresablageVerwirftKonkurrierendeWahlUndGesperrteAltsitzung() async throws {
        var p = Probe()
        defer { p.entfernen() }
        let a = try auftrag()
        let id = Jahresmappe.Kennung(.luzern, a.id, 1)
        let alt = try p.ort()
        let vogel = try p.ort("vogel")
        let ablage = Reiseablage.gemeinsam
        try p.jahr(id, .öffnen)
        let erstes = p.heft
        try vogel.speichern(erstes, nach: Lernreise())
        try p.jahr(id, .vorgehen(.zeichnen, nil))
        let basis = try alt.laden()
        var konkurrenz = basis
        try #require(konkurrenz.anwenden(.jahresauftragV1(id, .wählen(0)), zeit: 110) == true)
        try p.jahr(id, .wählen(1), zeit: 111)
        #expect(throws: Reisespeicher.Fehler.geändert) { try alt.speichern(konkurrenz, nach: basis) }
        #expect(throws: Reisespeicher.Fehler.geändert) { try alt.löschen(basis) }
        await #expect(throws: Reisespeicher.Fehler.geändert) {
            _ = try await ablage.bericht(alt, erwartet: basis)
        }
        let aktuell = p.heft
        #expect(try alt.laden() == aktuell)
        try await ablage.löschen(p.ort(), erwartet: aktuell)
        await #expect(throws: Reisespeicher.Fehler.geändert) {
            _ = try await ablage.bericht(alt, erwartet: aktuell)
        }
        // Auch wenn dieselben ersten Schritte erneut ausgeführt werden,
        // darf die alte Sitzung den neuen Versuch nicht verändern.
        #expect(throws: Reisespeicher.Fehler.geändert) { try alt.speichern(erstes, nach: Lernreise()) }
        let frisch = try p.ort()
        #expect(try frisch.laden() == Lernreise())
        try frisch.speichern(erstes, nach: Lernreise())
        try frisch.speichern(basis, nach: erstes)
        #expect(throws: Reisespeicher.Fehler.geändert) { try alt.speichern(konkurrenz, nach: basis) }
        #expect(throws: Reisespeicher.Fehler.geändert) { try alt.löschen(basis) }
        #expect(try frisch.laden() == basis)
        #expect(try vogel.laden() == erstes)
    }
}

extension JahresablageTests {
    @Test func zweiterTippBleibtNachJedemNeuladenAnDenVersuchGebunden() throws {
        var p = Probe()
        defer { p.entfernen() }
        let a = try auftrag()
        let id = Jahresmappe.Kennung(.luzern, a.id, 1)
        for s in [Jahresmappe.Schritt.öffnen, .vorgehen(.zeichnen, nil), .wählen(1), .bestätigen,
                  .einschätzen(.passt), .übertragen, .wechselhilfe(1)] {
            try p.jahr(id, s)
        }
        let eins = try #require(p.heft.jahresmappe.blätter.last)
        #expect(eins.wechselTipps.count == 1 && eins.weitererVergleich == nil)
        #expect(eins.wechselTipps.first?.contains("Häufchen") == true)
        try p.jahr(id, .wechselhilfe(2))
        let zwei = try #require(p.heft.jahresmappe.blätter.last)
        #expect(zwei.wechselTipps.count == 2 && zwei.weitererVergleich == nil && zwei.hilfe == 0)
        try p.jahr(id, .vergleichen)
        #expect(p.heft.jahresmappe.blätter.last?.weitererVergleich?.contains("gemischter Rest") == true)
        try p.jahr(id, .rückblick(.passt))
        let fertig = try #require(p.heft.jahresmappe.blätter.last)
        #expect(fertig.passt == false && fertig.bericht.contains("Tipp und Teilschritt geöffnet"))
        let anderes = try p.ort("vogel").laden()
        #expect(anderes.jahresmappe.blätter.isEmpty)
    }

    @Test func hilfeNachKantonswechselNurImUrspruenglichenBlatt() throws {
        var p = Probe()
        defer { p.entfernen() }
        let a = try auftrag()
        let lu = Jahresmappe.Kennung(.luzern, a.id, 1)
        let be = Jahresmappe.Kennung(.bern, a.id, 1)
        for s in [Jahresmappe.Schritt.öffnen, .vorgehen(.legen, nil), .wählen(0), .bestätigen, .einschätzen(.passt),
                  .übertragen, .wechselhilfe(1)] { try p.jahr(lu, s) }
        try p.weiter(.profil(.bern, 1))
        try p.jahr(be, .öffnen)
        #expect(p.heft.jahresmappe.letzter(a, in: .bern)?.wechselhilfe == 0)
        try p.weiter(.profil(.luzern, 1))
        try p.jahr(lu, .wechselhilfe(2))
        #expect(p.heft.jahresmappe.letzter(a, in: .luzern)?.wechselhilfe == 2)
        #expect(p.heft.jahresmappe.letzter(a, in: .bern)?.phase == .arbeiten)
    }
}
