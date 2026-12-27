import Foundation
import Testing
@testable import TaskEngine

struct BewegungsfolgeTests {
    @Test func ersterVergleichBleibtTrotzSpaetererHilfeUndNeustartErhalten() throws {
        let basis = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: basis, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: basis) }
        let speicher = try Reisespeicher(basis: basis, profileID: Bildprofil.fuchs.rawValue) { $0.base64EncodedString() }
        let code = "BS.1.A.1.1a"
        let id = Stationsjournal.Kennung(code, .luzern, 1)
        let s = try #require(Lernstation.finden(code))
        let richtig = try #require(s.folge)
        func schreiben(_ a: Lernreise.Aktion) throws -> Lernreise {
            var h = try speicher.laden()
            let alt = h
            let ok = h.anwenden(a, zeit: Int64(100 + h.schritte.count))
            try #require(ok)
            try speicher.speichern(h, nach: alt)
            let neu = try speicher.laden()
            #expect(h == neu)
            return neu
        }
        @discardableResult
        func schritt(_ aktion: Stationsjournal.Schritt) throws -> Bewegungsfolge {
            let h = try schreiben(.stationV1(id, aktion))
            return try #require(h.stationen.blatt(.luzern, code)?.plan)
        }
        var start = try speicher.laden()
        if start.anwenden(.profil(.luzern, 1), zeit: 100) { _ = try schreiben(.profil(.luzern, 1)) }
        let neu = try schritt(.öffnen)
        let indices = try richtig.map { text in try #require(neu.angebot.firstIndex(of: text)) }
        try schritt(.planen(.legen(indices[1])))
        try schritt(.planen(.zurück))
        try schritt(.planen(.legen(indices[2])))
        try schritt(.planen(.leeren))
        for i in [indices[0], indices[2], indices[1]] { try schritt(.planen(.legen(i))) }
        let alt = try schritt(.planen(.prüfen))
        #expect(alt.erster?.abweichung == 1 && alt.erster?.hilfen == 0)
        try schritt(.hilfe(1))
        let beginn = try schritt(.planen(.verbessern))
        #expect(beginn.entwurf == [richtig[0]])
        for i in indices.dropFirst() { try schritt(.planen(.legen(i))) }
        let neuGelegt = try schritt(.planen(.prüfen))
        #expect(neuGelegt.erster == alt.erster && neuGelegt.letzter?.passt == true)
        #expect(neuGelegt.letzter?.hilfen == 1)
        try schritt(.planen(.angeben(.begleitet)))
        try schritt(.planen(.angeben(nil)))
        try schritt(.zurFrage)
        try schritt(.zurück)
        try schritt(.zurFrage)
        let h = try schreiben(.stationV1(id, .abgeben(.wort(s.richtig))))
        let text = h.bericht()
        #expect(text.contains("Erster Plan") && text.contains("Letzter Plan"))
        #expect(text.contains("Keine Angabe zur Ausführung") && !text.contains(Bewegungsfolge.Angabe.begleitet.text))
        #expect(h.stationen.stand(.luzern, code, jetzt: 200) == .nochmals)
        #expect(h.stationen.stand(.luzern, code, jetzt: 86_600) == .fällig)
        let gewechselt = try schreiben(.profil(.bern, 1))
        #expect(gewechselt.stationen.stand(.bern, code, jetzt: 200) == .neu)
        let zweites = try Reisespeicher(basis: basis, profileID: Bildprofil.hase.rawValue) { $0.base64EncodedString() }
        #expect(try zweites.laden().stationen.belege.isEmpty)
    }

    @Test func falscheReihenfolgeNichtMitFalscherKontrollantwortGleichsetzen() throws {
        let s = try #require(Lernstation.finden("BS.1.A.1.1a"))
        for nr in 1...6 {
            var plan = try #require(Bewegungsfolge(s, versuch: nr))
            for i in [0, 1, 2] { _ = plan.anwenden(.legen(i), hilfen: 0) }
            _ = plan.anwenden(.prüfen, hilfen: 0)
            let erster = try #require(plan.erster)
            let vorher = plan
            for schritt in [Bewegungsfolge.Schritt.leeren, .legen(Int.min), .legen(Int.max), .zurück, .prüfen, .auslassen] {
                let ok = plan.anwenden(schritt, hilfen: 0)
                #expect(!ok && plan == vorher)
            }
            if !erster.passt {
                _ = plan.anwenden(.verbessern, hilfen: 0)
                _ = plan.anwenden(.auslassen, hilfen: 0)
                #expect(plan.ausgelassen && plan.erster == erster && plan.wiederholen)
            }
            _ = plan.anwenden(.angeben(.vorgestellt), hilfen: 0)
            #expect(plan.fertig && !plan.ausführungBeobachtet)
            #expect(plan.bericht.contains("Eigene Angabe"))
        }
        #expect(Bewegungsfolge(s, versuch: 0) == nil)
        #expect(Bewegungsfolge(s, versuch: Int.max) != nil)
    }

    @Test func sportwortOhnePreisgabeDerReihenfolge() throws {
        for k in Reisekanton.allCases {
            let suche = Lernsuche(kanton: k, stufe: 1)
            let antwort = suche.nachschlagen("Was ist ein Signal?")
            #expect(antwort.sachwissen.contains { $0.code == "BS.1.A.1.1a" })
            #expect(suche.nachschlagen("Signal oder Start").sachwissen.isEmpty)
            #expect(suche.nachschlagen("Signal @ privat").sachwissen.isEmpty)
        }
    }
}
