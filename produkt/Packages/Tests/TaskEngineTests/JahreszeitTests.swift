import Foundation
import Testing
import TaskEngine

struct JahreszeitTests {
    private let id = Jahresmappe.Kennung(.luzern, "jahr-v1-mathematik-1-praxis-v1", 1)

    private func bisZurWahl(beginn: Int64) throws -> Lernreise {
        let aufgabe = try #require(Jahresauftrag.finden(id.aufgabe))
        var heft = Lernreise()
        for schritt: Jahresmappe.Schritt in [.öffnen, .vorgehen(.legen, nil), .wählen(aufgabe.richtig)] {
            try #require(heft.anwenden(.jahresauftragV1(id, schritt), zeit: beginn) == true)
        }
        return heft
    }

    @Test func letzterErreichbarerTerminBeiEinemUndDreiTagen() throws {
        let maximum: Int64 = 253_402_300_799
        var basis = try bisZurWahl(beginn: 100)
        try #require(basis.anwenden(.jahresauftragV1(id, .bestätigen), zeit: 120) == true)
        for angabe in [Jahresmappe.Eindruck.unsicher, .passt] {
            let tage = angabe == .passt ? 3 : 1
            let grenze = maximum - Int64(tage) * 86_400
            var gültig = basis
            try #require(gültig.anwenden(.jahresauftragV1(id, .einschätzen(angabe)), zeit: grenze) == true)
            #expect(gültig.jahresmappe.empfehlung(id, jetzt: grenze) == .inTagen(tage))
            #expect(gültig.jahresmappe.empfehlung(id, jetzt: maximum - 1) == .inTagen(1))
            #expect(gültig.jahresmappe.empfehlung(id, jetzt: maximum) == .fällig)

            var spät = basis
            try #require(spät.anwenden(.jahresauftragV1(id, .einschätzen(angabe)), zeit: grenze + 1) == true)
            #expect(spät.jahresmappe.empfehlung(id, jetzt: grenze + 1) == .zeitOffen)
            #expect(spät.jahresmappe.empfehlung(id, jetzt: maximum) == .zeitOffen)
            try #require(spät.anwenden(.jahresauftragV1(id, .übertragen), zeit: maximum) == true)
            #expect(spät.jahresmappe.blätter.last?.abstand == maximum - grenze - 1)
        }
    }

    @Test func unbekannterBeginnBleibtBisZurBestaetigungOffen() throws {
        var heft = try bisZurWahl(beginn: 0)
        let offen = try #require(heft.jahresmappe.blätter.first)
        #expect(offen.passt == nil)
        #expect(offen.zeitangabe { _ in "Datum" } == "Zeit offen")
        #expect(heft.bericht().contains("Beginn · Zeit offen"))
        #expect(!heft.bericht().contains(offen.aufgabe.frage))

        try #require(heft.anwenden(.jahresauftragV1(id, .bestätigen), zeit: 120) == true)
        let bestätigt = try #require(heft.jahresmappe.blätter.first)
        #expect(bestätigt.zeitangabe { String(Int64($0.timeIntervalSince1970)) } == "120")
        #expect(heft.bericht().contains("Abgabe · 1970-01-01T00:02:00Z"))
    }

    @Test func unbekannteAbgabeVerwendetNichtDenBekanntenBeginn() throws {
        var heft = try bisZurWahl(beginn: 100)
        #expect(heft.bericht().contains("Beginn · 1970-01-01T00:01:40Z"))
        try #require(heft.anwenden(.jahresauftragV1(id, .bestätigen), zeit: 0) == true)
        let bestätigt = try #require(heft.jahresmappe.blätter.first)
        #expect(bestätigt.passt == true)
        #expect(bestätigt.zeitangabe { _ in "Datum" } == "Zeit offen")
        #expect(heft.bericht().contains("Abgabe · Zeit offen"))
        #expect(!heft.bericht().contains("1970-01-01"))
    }
}
