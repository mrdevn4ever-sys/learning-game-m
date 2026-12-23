import Foundation
import Testing
@testable import TaskEngine

struct LernreiseTests {
    @Test func fremdsprachenNachKantonUndKlasse() {
        for stufe in 1...6 {
            let lu = Reisekanton.luzern.fächer(stufe: stufe)
            let be = Reisekanton.bern.fächer(stufe: stufe)
            #expect(lu.contains(.englisch) == (stufe >= 3))
            #expect(be.contains(.englisch) == (stufe >= 5))
            #expect(lu.contains(.franzoesisch) == (stufe >= 5))
            #expect(be.contains(.franzoesisch) == (stufe >= 3))
            #expect(lu.count == be.count)
        }
        #expect(Reisekanton.bern.fächer(stufe: 0).isEmpty)
        #expect(Reisekanton.luzern.fächer(stufe: 7).isEmpty)
    }

    @Test func jedeFachrundeBisZumZielUndAlleWahlmoeglichkeiten() throws {
        for ort in Reisekanton.allCases {
            for stufe in 1...6 {
                for fach in ort.fächer(stufe: stufe) {
                    var heft = Lernreise()
                    heft.anwenden(.profil(ort, stufe))
                    try #require(heft.anwenden(.starten(fach)) == true)
                    for i in 0..<3 {
                        let karte = try #require(heft.runde?.karte)
                        #expect(karte.stufe == stufe)
                        #expect(karte.fach == fach)
                        let original = try #require(fach == .mathematik
                            ? ReiseMathe.karte(stufe: stufe, seed: UInt64(i))
                            : ReiseKarten.alle.first { $0.id == karte.id })
                        let ziel = original.antworten[original.richtig]
                        for wahl in 0..<3 {
                            var probe = heft
                            probe.anwenden(.wählen(wahl))
                            #expect(probe.runde?.abgabe == nil)
                            #expect(probe.verlauf.count == i)
                            probe.anwenden(.prüfen)
                            #expect(probe.runde?.abgabe?.passt == (karte.antworten[wahl] == ziel))
                        }
                        heft.anwenden(.wählen(karte.richtig))
                        heft.anwenden(.prüfen)
                        heft.anwenden(.weiter)
                    }
                    #expect(heft.runde?.fertig == true)
                    #expect(heft.verlauf.count == 3)
                    #expect(heft.merkliste.isEmpty)
                    heft.anwenden(.beenden)
                    #expect(heft.runde == nil)
                    #expect(heft.pausen.isEmpty)
                }
            }
        }
    }

    @Test func nurBestaetigteAntwortenUndKeineDoppelteWirkung() throws {
        var heft = Lernreise()
        for aktion: Lernreise.Aktion in [.prüfen, .wählen(0), .weiter, .wiederholen, .tipp, .beenden,
                                        .profil(.bern, 7), .starten(.englisch), .fortsetzen(1)] {
            #expect(heft.anwenden(aktion) == false)
        }
        #expect(heft == Lernreise())
        heft.anwenden(.starten(.mathematik))
        #expect(heft.anwenden(.wählen(-1)) == false)
        #expect(heft.anwenden(.wählen(3)) == false)
        #expect(heft.anwenden(.prüfen) == false)
        #expect(heft.anwenden(.weiter) == false)
        #expect(heft.anwenden(.profil(.bern, 6)) == false)
        let k = try #require(heft.runde?.karte)
        heft.anwenden(.wählen((k.richtig + 1) % 3))
        heft.anwenden(.wählen(k.richtig))
        heft.anwenden(.tipp)
        heft.anwenden(.vorlesen)
        #expect(heft.verlauf.isEmpty)
        heft.anwenden(.prüfen, zeit: 123)
        let alt = heft
        for aktion: Lernreise.Aktion in [.prüfen, .wählen(1), .vorlesen, .tipp] {
            #expect(heft.anwenden(aktion) == false)
        }
        #expect(heft == alt)
        #expect(heft.verlauf.count == 1)
        #expect(heft.verlauf.first?.passt == true)
        #expect(heft.verlauf.first?.mitTipp == true)
        #expect(heft.verlauf.first?.tonAngefordert == true)
        #expect(heft.verlauf.first?.zeit == 123)
        heft.anwenden(.weiter)
        #expect(heft.runde?.wahl == nil)
        #expect(heft.runde?.tipp == false)
        #expect(heft.runde?.ton == false)
        #expect(heft.runde?.abgabe == nil)
    }

    @Test func pausenBehaltenAntwortenUndKanton() throws {
        var heft = Lernreise()
        heft.anwenden(.profil(.bern, 3))
        heft.anwenden(.starten(.franzoesisch))
        heft.anwenden(.tipp)
        heft.anwenden(.wählen(1))
        let vorher = try #require(heft.runde)
        heft.anwenden(.beenden)
        #expect(heft.anwenden(.starten(.franzoesisch)) == false)
        heft.anwenden(.profil(.luzern, 3))
        #expect(heft.anwenden(.starten(.franzoesisch)) == false)
        heft.anwenden(.starten(.englisch))
        heft.anwenden(.beenden)
        #expect(heft.pausen.count == 2)
        #expect(heft.anwenden(.fortsetzen(99)) == false)
        heft.anwenden(.fortsetzen(vorher.nummer))
        #expect(heft.runde == vorher)
        #expect(heft.kanton == .bern)
        #expect(heft.pausen.count == 1)
        #expect(heft.verlauf.isEmpty)
    }

    @Test func wiederholenNachTippOderUnpassenderWahlOhneSprachuebertrag() throws {
        var heft = Lernreise()
        heft.anwenden(.profil(.bern, 3))
        heft.anwenden(.starten(.franzoesisch))
        var ids = [String]()
        for n in 0..<3 {
            let karte = try #require(heft.runde?.karte)
            ids.append(karte.id)
            if n == 1 { heft.anwenden(.tipp) }
            heft.anwenden(.wählen((karte.richtig + (n == 0 ? 1 : 0)) % 3))
            heft.anwenden(.prüfen)
            heft.anwenden(.weiter)
        }
        heft.anwenden(.beenden)
        #expect(heft.merkliste.map(\.id) == Array(ids.prefix(2)))
        heft.anwenden(.profil(.luzern, 3))
        #expect(heft.merkliste.isEmpty)
        #expect(heft.verlauf.count == 3)
        #expect(heft.anwenden(.wiederholen) == false)
        heft.anwenden(.profil(.bern, 3))
        heft.anwenden(.wiederholen)
        #expect(heft.runde?.karten.map(\.id) == Array(ids.prefix(2)))
        for _ in 0..<2 {
            let karte = try #require(heft.runde?.karte)
            let original = try #require(heft.verlauf.first { $0.karte.id == karte.id }?.karte)
            #expect(karte.antworten[karte.richtig] == original.antworten[original.richtig])
            heft.anwenden(.wählen(karte.richtig))
            heft.anwenden(.prüfen)
            heft.anwenden(.weiter)
        }
        #expect(heft.merkliste.isEmpty)
        #expect(heft.verlauf.count == 5)
        #expect(heft.verlauf.first?.passt == false)
    }

    @Test func fortlaufendeMatheaufgabenJeKlasse() throws {
        var heft = Lernreise()
        for (klasse, seed) in [(1,0), (2,0), (1,3), (1,6)] {
            heft.anwenden(.profil(.bern, klasse))
            heft.anwenden(.starten(.mathematik))
            for n in seed..<(seed + 3) {
                let karte = try #require(heft.runde?.karte)
                #expect(karte.id == "ma-v1-\(klasse)-\(n)")
                heft.anwenden(.wählen(0))
                heft.anwenden(.prüfen)
                heft.anwenden(.weiter)
            }
            heft.anwenden(.beenden)
        }
    }

    @Test @MainActor func fortsetzungNachJedemSchrittMitProfiltrennungUndLoeschung() throws {
        let basis = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: basis) }
        let fuchs = try Reisespeicher(basis: basis, profileID: "original") { $0.base64EncodedString() }
        let hase = try Reisespeicher(basis: basis, profileID: "hase") { $0.base64EncodedString() }
        var heft = try fuchs.laden()
        for a: Lernreise.Aktion in [.profil(.bern, 4), .starten(.franzoesisch), .wählen(2), .tipp, .vorlesen, .prüfen,
                                    .beenden, .profil(.luzern, 1), .starten(.mathematik), .beenden,
                                    .fortsetzen(1), .weiter, .wählen(0), .prüfen, .weiter, .wählen(1),
                                    .prüfen, .weiter, .beenden, .wiederholen] {
            let alt = heft
            try #require(heft.anwenden(a) == true)
            try fuchs.speichern(heft, nach: alt)
            #expect(try fuchs.laden() == heft)
            #expect(try hase.laden() == Lernreise())
        }
        let alt = heft
        heft.anwenden(.wählen(1))
        try fuchs.speichern(heft, nach: alt)
        #expect(throws: Reisespeicher.Fehler.geändert) { try fuchs.speichern(heft, nach: alt) }
        #expect(throws: Reisespeicher.Fehler.geändert) { try fuchs.löschen(alt) }
        #expect(throws: Reisespeicher.Fehler.geändert) { try fuchs.löschen(nil) }
        var neu = Lernreise()
        neu.anwenden(.starten(.musik))
        try hase.speichern(neu, nach: Lernreise())
        try fuchs.löschen(heft)
        #expect(try fuchs.laden() == Lernreise())
        #expect(try hase.laden() == neu)
    }

    @Test @MainActor func fremderUndBeschaedigterStandWirdNichtErsetzt() throws {
        let basis = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: basis) }
        #expect(throws: Reisespeicher.Fehler.profil) {
            _ = try Reisespeicher(basis: basis, profileID: "../original") { _ in "" }
        }
        let fuchs = try Reisespeicher(basis: basis, profileID: "original") { $0.base64EncodedString() }
        let vogel = try Reisespeicher(basis: basis, profileID: "vogel") { $0.base64EncodedString() }
        var neu = Lernreise()
        neu.anwenden(.starten(.deutsch))
        try fuchs.speichern(neu, nach: Lernreise())
        let pfad = basis.appendingPathComponent("Lernreise")
        let datei = pfad.appendingPathComponent("vogel.json")
        try FileManager.default.copyItem(at: pfad.appendingPathComponent("original.json"), to: datei)
        #expect(throws: Reisespeicher.Fehler.beschädigt) { _ = try vogel.laden() }
        try Data([0xff]).write(to: datei)
        #expect(throws: Reisespeicher.Fehler.beschädigt) { _ = try vogel.laden() }
        #expect(throws: Reisespeicher.Fehler.geändert) { try vogel.speichern(neu, nach: Lernreise()) }
        #expect(try Data(contentsOf: datei) == Data([0xff]))
        try vogel.löschen(nil)
        #expect(try vogel.laden() == Lernreise())
        #expect(try fuchs.laden() == neu)
    }
}

struct ReiseablageTests {
    @Test func zweiGleichzeitigeSchritteVerlierenKeinenBestaetigtenStand() async throws {
        let basis = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: basis) }
        let ort = try Reisespeicher(basis: basis, profileID: "vogel") { $0.base64EncodedString() }
        let anfang = Lernreise()
        let akzeptiert = await withTaskGroup(of: Bool.self, returning: Int.self) { gruppe in
            for fach: Reisefach in [.mathematik, .deutsch] {
                gruppe.addTask {
                    var neu = anfang
                    neu.anwenden(.starten(fach))
                    do {
                        try await Reiseablage.gemeinsam.sichern(ort, neu: neu, nach: anfang)
                        return true
                    } catch { return false }
                }
            }
            var anzahl = 0
            for await ok in gruppe where ok { anzahl += 1 }
            return anzahl
        }
        #expect(akzeptiert == 1)
        let gespeichert = try await Reiseablage.gemeinsam.laden(ort)
        #expect(gespeichert.runde != nil)
        try await Reiseablage.gemeinsam.löschen(ort, erwartet: gespeichert)
        let gelöscht = try await Reiseablage.gemeinsam.laden(ort)
        #expect(gelöscht == anfang)
    }
}

struct ReiseberichtTests {
    @Test func nurBestaetigteWahlenMitHerkunftUndEnthaltung() throws {
        var heft = Lernreise()
        heft.anwenden(.starten(.mathematik))
        let karte = try #require(heft.runde?.karte)
        heft.anwenden(.wählen((karte.richtig + 1) % 3))
        heft.anwenden(.tipp)
        heft.anwenden(.vorlesen)
        #expect(!heft.bericht().contains(karte.id))
        heft.anwenden(.prüfen, zeit: 10)
        heft.anwenden(.weiter)
        let text = heft.bericht()
        #expect(text.contains("Hier passt «10»."))
        #expect(text.contains("1970-01-01T00:00:10Z"))
        #expect(text.contains("Tipp geöffnet."))
        #expect(text.contains("Vorlesen angefordert."))
        #expect(text.contains("Luzern · 1. Klasse · Mathematik · " + karte.id))
        #expect(!text.contains("ma-v1-1-1"))
        #expect(!text.contains("Die Wahl passt."))
    }
}

struct KlassenfolgeTests {
    @Test func regulaereRundenVermeidenVorgriffeOhneLuecken() throws {
        // Die Positionen stammen aus dem öffentlichen, reproduzierbaren v1-Generator.
        let perioden = [5, 7, 9, 10, 10, 11]
        let auslassen: [Set<Int>] = [[], [2], [0,2,5], [0,2,3,4,6], [], [0]]
        for klasse in 1...6 {
            let periode = perioden[klasse - 1]
            let sperre = auslassen[klasse - 1]
            let erwartet = (0..<300).filter { !sperre.contains($0 % periode) }
            var buch = Lernreise()
            buch.anwenden(.profil(.luzern, klasse))
            var i = 0
            for _ in 0..<30 {
                let start = buch.anwenden(.klassenmathe)
                try #require(start)
                for _ in 0..<3 {
                    let karte = try #require(buch.runde?.karte)
                    #expect(karte.id == "ma-v1-\(klasse)-\(erwartet[i])")
                    #expect(!karte.frage.contains("Rabatt"))
                    if klasse < 5 { #expect(!karte.frage.contains("Minuten")) }
                    i += 1
                    buch.anwenden(.wählen(karte.richtig))
                    buch.anwenden(.prüfen)
                    buch.anwenden(.weiter)
                }
                buch.anwenden(.beenden)
            }
            #expect(buch.verlauf.count == 90)
        }
    }

    @Test func alteUndNeueRundenBleibenNachNeustartGetrennt() throws {
        let basis = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: basis) }
        let ort = try Reisespeicher(basis: basis, profileID: "original") { $0.base64EncodedString() }
        var heft = Lernreise()
        let aktionen: [Lernreise.Aktion] = [.profil(.bern, 6), .starten(.mathematik), .beenden,
            .profil(.luzern, 6), .klassenmathe, .wählen(2), .tipp, .beenden, .fortsetzen(1)]
        for a in aktionen {
            let alt = heft
            let ok = heft.anwenden(a)
            try #require(ok)
            try ort.speichern(heft, nach: alt)
        }
        var neu = try ort.laden()
        #expect(neu == heft)
        #expect(neu.runde?.karte?.frage.contains("Rabatt") == true)
        neu.anwenden(.beenden)
        neu.anwenden(.fortsetzen(2))
        #expect(neu.runde?.karte?.id == "ma-v1-6-3")
        #expect(neu.runde?.tipp == true)
        #expect(neu.runde?.wahl == 2)
    }
}

struct ReisezugangTests {
    @Test func exportVerweigertAlteUndGeloeschteStaende() async throws {
        let basis = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: basis) }
        let ort = try Reisespeicher(basis: basis, profileID: "vogel") { $0.base64EncodedString() }
        let ablage = Reiseablage.gemeinsam
        var heft = Lernreise()
        for a: Lernreise.Aktion in [.klassenmathe, .wählen(1), .prüfen] {
            let alt = heft
            heft.anwenden(a)
            try await ablage.sichern(ort, neu: heft, nach: alt)
        }
        let fest = heft
        let text = try await ablage.bericht(ort, erwartet: fest)
        #expect(text == fest.bericht())
        heft.anwenden(.weiter)
        try await ablage.sichern(ort, neu: heft, nach: fest)
        await #expect(throws: Reisespeicher.Fehler.geändert) {
            _ = try await ablage.bericht(ort, erwartet: fest)
        }
        try await ablage.löschen(ort, erwartet: heft)
        await #expect(throws: Reisespeicher.Fehler.geändert) {
            _ = try await ablage.bericht(ort, erwartet: fest)
        }
    }

    @Test func hoerbareRechenzeichenLueckenUndEinheiten() throws {
        let k = try #require(ReiseMathe.karte(stufe: 1, seed: 0))
        #expect(k.sprechtext("2'000 + □ = 3'000.") == "2000 plus Lücke gleich 3000.")
        #expect(k.sprechtext("3 × 4 − 2 ÷ 2 = 11") == "3 mal 4 minus 2 geteilt durch 2 gleich 11")
        #expect(k.sprechtext("25 % von Fr. 3.20") == "25 Prozent von 3 Franken und 20 Rappen")
        #expect(k.sprechtext("3/4 des Weges") == "3 von 4 Teilen des Weges")
        #expect(k.sprechtext("12 m², 8 m, 9 km, 10 min") == "12 Quadratmeter, 8 Meter, 9 Kilometer, 10 Minuten")
        #expect(k.sprechtext("Um 13:45 Uhr") == "Um 13 Uhr 45")
        let d = try #require(ReiseKarten.alle.first { $0.fach == .deutsch })
        #expect(d.sprechtext("□ = +") == "□ = +")
    }

    @Test func vorlesenBewahrtSichtbareReihenfolgeOhneLoesung() throws {
        var buch = Lernreise()
        buch.anwenden(.klassenmathe)
        let k = try #require(buch.runde?.karte)
        let a = k.antworten
        #expect(k.vorlesetext == "6 plus 4 gleich wie viel? Antwort 1. \(a[0]). Antwort 2. \(a[1]). Antwort 3. \(a[2]).")
        for stufe in 1...6 {
            for seed in 0...25 {
                let karte = try #require(ReiseMathe.karte(stufe: stufe, seed: UInt64(seed)))
                let wortlaut = karte.vorlesetext
                #expect(wortlaut.allSatisfy { !"□+−÷×=%²/".contains($0) })
                #expect(!wortlaut.contains(karte.grund))
            }
        }
    }
}
