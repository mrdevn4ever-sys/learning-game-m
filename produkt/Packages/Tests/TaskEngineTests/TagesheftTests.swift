import Foundation
import Testing
import TaskEngine

struct TagesheftTests {
    private let ziel = "mathematik-1-paare-zusatz"

    private struct Hülle: Codable {
        let daten: Data
        let summe: String
    }

    /// Jede Aktion geht durch den echten Dateispeicher. Für das erneute
    /// Einlesen wird pro Schritt eine neue Sitzung des Bildprofils angelegt.
    private struct Probe {
        let basis = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        var heft = Lernreise()
        var datei: URL { basis.appendingPathComponent("Lernreise/hase.json") }

        func ort(_ profil: String = "hase") throws -> Reisespeicher {
            try Reisespeicher(basis: basis, profileID: profil) { $0.base64EncodedString() }
        }

        func entfernen() { try? FileManager.default.removeItem(at: basis) }

        func schreiben(_ daten: Data) throws {
            let encoder = JSONEncoder()
            encoder.outputFormatting = [.sortedKeys]
            let roh = try encoder.encode(Hülle(daten: daten, summe: daten.base64EncodedString()))
            try FileManager.default.createDirectory(at: datei.deletingLastPathComponent(), withIntermediateDirectories: true)
            try roh.write(to: datei)
        }

        func journal() throws -> Data {
            try JSONDecoder().decode(Hülle.self, from: Data(contentsOf: datei)).daten
        }

        mutating func weiter(_ aktion: Lernreise.Aktion, _ zeit: Int64 = 100) throws {
            var neu = heft
            try #require(neu.anwenden(aktion, zeit: zeit) == true)
            try ort().speichern(neu, nach: heft)
            heft = try ort().laden()
            try #require(heft == neu)
            #expect(heft.bericht() == neu.bericht())
        }

        mutating func tag(_ id: Tagesheft.Kennung, _ s: Tagesheft.Schritt, _ zeit: Int64 = 100) throws {
            try weiter(.tageszielV1(id, s), zeit)
        }

        func gesperrt(_ id: Tagesheft.Kennung, _ s: Tagesheft.Schritt) throws {
            var neu = heft
            #expect(neu.anwenden(.tageszielV1(id, s), zeit: 0) == false)
            #expect(neu == heft)
            #expect(try ort().laden() == heft)
        }
    }

    @Test func tagesberichtNachNeustartEnthaeltNurAusdruecklicheAngabe() async throws {
        var p = Probe()
        defer { p.entfernen() }
        let w = try #require(Tagesweg.finden(ziel, ort: .luzern))
        let id = p.heft.tagesheft.nächstes(w, art: .knacknuss)
        try p.tag(id, .beginnen)
        let offen = p.heft.bericht()
        #expect(offen.contains("Beginn · 1970-01-01T00:01:40Z"))
        #expect(offen.contains("Noch offen.") && offen.contains("Beispielweg blieb zu."))
        #expect(!offen.contains("Eigene Angabe ·") && !offen.contains("Noch keine bestätigten Antworten."))
        try p.gesperrt(id, .einschätzen(.erklärt))
        try p.tag(id, .vergleichen, 110)
        try p.gesperrt(id, .vergleichen)
        #expect(p.heft.bericht().contains("Beispielweg geöffnet."))
        #expect(p.heft.tagesheft.letzterEintrag(.luzern, ziel: ziel) == nil)
        try p.tag(id, .einschätzen(.erklärt), 120)
        let b = try #require(p.heft.tagesheft.letzterEintrag(.luzern, ziel: ziel))
        #expect(b.ende == 120 && b.angabe == .erklärt && b.vergleich && !b.bekannt)
        #expect(p.heft.tagesheft.aktiv(.luzern, klasse: 1) == nil)
        #expect(p.heft.tagesheft.termin(b, jetzt: 120) == 259_320)
        #expect(p.heft.verlauf.isEmpty && p.heft.stationen.belege.isEmpty && p.heft.freiheft.blätter.isEmpty)
        let text = try await Reiseablage.gemeinsam.bericht(p.ort(), erwartet: p.heft)
        for teil in ["Ende · 1970-01-01T00:02:00Z", "Knacknuss", w.aufgabe(.knacknuss),
                     "Eigene Angabe · Ich konnte meinen Weg erklären.", "Die App prüft die eigene Ausführung nicht.",
                     "Die Verbindung zur Station belegt keine dortige Arbeit."] {
            #expect(text.contains(teil))
        }
        for teil in ["hase", w.beispiel(.knacknuss), w.aufgabe(.einstieg), w.frage.frage, w.station.frage] {
            #expect(!text.contains(teil))
        }
        let daten = try p.journal()
        let roh = String(decoding: daten, as: UTF8.self)
        for teil in [w.aufgabe(.knacknuss), w.beispiel(.knacknuss), w.verbindung, w.frage.frage, w.station.code] {
            #expect(!roh.contains(teil))
        }
        let journal = try #require(JSONSerialization.jsonObject(with: daten) as? [String: Any])
        let schritte = try #require(journal["schritte"] as? [[String: Any]])
        #expect(schritte.count == 3)
        for schritt in schritte {
            let aktion = try #require(schritt["aktion"] as? [String: Any])
            let vorgang = try #require(aktion["tageszielV1"] as? [String: Any])
            let kennung = try #require(vorgang["_0"] as? [String: Any])
            #expect(Set(kennung.keys) == ["ort", "ziel", "nummer", "art"])
            #expect(kennung["ziel"] as? String == ziel)
            #expect(kennung["art"] as? String == "knacknuss")
        }
    }

    @Test func tageszielErgaenztAelteresJournalOhneUmschreibenBeimLesen() throws {
        var p = Probe()
        defer { p.entfernen() }
        // Feste frühere Journalform ohne Tagesziele oder abgeleitete Tagesdaten.
        let alt = #"{"profil":"hase","schritte":[{"aktion":{"profil":{"_0":"Bern","_1":2}},"zeit":80}],"version":"lernreise-v1"}"#
        try p.schreiben(Data(alt.utf8))
        p.heft = try p.ort().laden()
        #expect(try p.journal() == Data(alt.utf8))
        #expect(p.heft.kanton == .bern && p.heft.stufe == 2 && p.heft.tagesheft.blätter.isEmpty)
        let w = try #require(Tagesweg.finden("ma-2-doppelt", ort: .bern))
        let id = p.heft.tagesheft.nächstes(w, art: .einstieg)
        try p.tag(id, .beginnen)
        try p.tag(id, .ablegen)
        #expect(p.heft.bericht().contains("Tagesziel · Bern · 2. Klasse"))
        #expect(p.heft.bericht().contains("Ohne eigene Angabe beendet."))
        #expect(p.heft.tagesheft.letzterEintrag(.bern, ziel: w.id) == nil)
        #expect(p.heft.tagesheft.blätter.first?.vergleich == false)
    }

    @Test func tageszielPauseUeberKlassenKantonUndTageswechsel() throws {
        var p = Probe()
        defer { p.entfernen() }
        let lu = try #require(Tagesweg.finden(ziel, ort: .luzern))
        let be = try #require(Tagesweg.finden(ziel, ort: .bern))
        let lu2 = try #require(Tagesweg.finden("ma-2-doppelt", ort: .luzern))
        let a = p.heft.tagesheft.nächstes(lu, art: .einstieg)
        try p.tag(a, .beginnen)
        try p.tag(a, .vergleichen)
        let offen = try #require(p.heft.tagesheft.aktiv(.luzern, klasse: 1))
        try p.gesperrt(p.heft.tagesheft.nächstes(lu, art: .knacknuss), .beginnen)
        try p.gesperrt(p.heft.tagesheft.nächstes(lu2, art: .einstieg), .beginnen)
        try p.weiter(.profil(.luzern, 2))
        try p.gesperrt(a, .ablegen)
        let b = p.heft.tagesheft.nächstes(lu2, art: .knacknuss)
        try p.tag(b, .beginnen)
        try p.weiter(.profil(.bern, 1))
        try p.gesperrt(a, .einschätzen(.erklärt))
        try p.gesperrt(p.heft.tagesheft.nächstes(lu, art: .einstieg), .beginnen)
        let c = p.heft.tagesheft.nächstes(be, art: .einstieg)
        try p.tag(c, .beginnen)
        #expect(p.heft.tagesheft.aktiv(.bern, klasse: 1)?.bekannt == true)
        try p.weiter(.profil(.luzern, 1), 605_000)
        #expect(p.heft.tagesheft.aktiv(.luzern, klasse: 1) == offen)
        try p.tag(a, .einschätzen(.unsicher), 605_100)
        #expect(p.heft.tagesheft.aktiv(.luzern, klasse: 2)?.id == b)
        #expect(p.heft.tagesheft.aktiv(.bern, klasse: 1)?.id == c)
        #expect(p.heft.tagesheft.letzterEintrag(.bern, ziel: ziel) == nil)
        #expect(p.heft.tagesheft.letzterEintrag(.luzern, ziel: ziel)?.angabe == .unsicher)
    }

    @Test func tageszielSpieleUndPausenBleibenGetrennt() throws {
        var p = Probe()
        defer { p.entfernen() }
        let w = try #require(Tagesweg.finden(ziel, ort: .luzern))
        let id = p.heft.tagesheft.nächstes(w, art: .einstieg)
        try p.weiter(.klassenmathe)
        try p.gesperrt(id, .beginnen)
        try p.weiter(.beenden)
        try p.tag(id, .beginnen)
        let bilanz = try #require(Jahresbilanz(heft: p.heft, fach: .mathematik))
        try p.weiter(bilanz.start)
        try p.weiter(.tipp)
        try p.gesperrt(id, .vergleichen)
        try p.weiter(.beenden)
        let pausen = p.heft.pausen
        #expect(pausen.count == 2)
        try p.weiter(.legewegV1(.öffnen(.start)))
        try p.gesperrt(id, .ablegen)
        try p.weiter(.legewegV1(.schliessen))
        try p.tag(id, .vergleichen)
        let modul = try #require(pausen.last)
        try p.weiter(.fortsetzen(modul.nummer))
        try p.gesperrt(id, .einschätzen(.erklärt))
        #expect(p.heft.runde == modul)
        try p.weiter(.beenden)
        try p.tag(id, .ablegen)
        #expect(p.heft.pausen == pausen && p.heft.verlauf.isEmpty)
    }

    @Test func tageszielOhneAngabeVerdraengtKeineFristUndAlteKennungBleibtGesperrt() throws {
        var p = Probe()
        defer { p.entfernen() }
        let w = try #require(Tagesweg.finden(ziel, ort: .luzern))
        let a = p.heft.tagesheft.nächstes(w, art: .einstieg)
        let andereArt = p.heft.tagesheft.nächstes(w, art: .knacknuss)
        try p.tag(a, .beginnen)
        try p.gesperrt(andereArt, .vergleichen)
        try p.gesperrt(a, .beginnen)
        try p.tag(a, .vergleichen)
        try p.tag(a, .einschätzen(.üben), 300)
        let erster = try #require(p.heft.tagesheft.letzterEintrag(.luzern, ziel: ziel))
        try p.gesperrt(andereArt, .beginnen)
        let b = p.heft.tagesheft.nächstes(w, art: .knacknuss)
        try p.tag(b, .beginnen, 400)
        try p.gesperrt(a, .einschätzen(.erklärt))
        try p.tag(b, .vergleichen, 410)
        try p.tag(b, .ablegen, 420)
        let ende = try #require(p.heft.tagesheft.blätter.last)
        #expect(!ende.bekannt && ende.vergleich && ende.ende == 420 && ende.angabe == nil)
        #expect(p.heft.tagesheft.termin(ende, jetzt: 420) == nil)
        #expect(p.heft.tagesheft.letzterEintrag(.luzern, ziel: ziel) == erster)
        #expect(p.heft.tagesheft.termin(erster, jetzt: 420) == 86_700)
        try p.gesperrt(b, .einschätzen(.erklärt))
        let c = p.heft.tagesheft.nächstes(w, art: .knacknuss)
        try p.tag(c, .beginnen, 430)
        #expect(p.heft.tagesheft.aktiv(.luzern, klasse: 1)?.bekannt == true)
        try p.tag(c, .vergleichen, 440)
        try p.tag(c, .einschätzen(.erklärt), 450)
        #expect(p.heft.tagesheft.termin(erster, jetzt: 450) == nil)
        #expect(p.heft.tagesheft.blätter.first == erster)
    }

    @Test func tageszielZeitfehlerBleibtNachNeuladenUndFremdaktionWirksam() throws {
        var p = Probe()
        defer { p.entfernen() }
        let w = try #require(Tagesweg.finden(ziel, ort: .luzern))
        let a = p.heft.tagesheft.nächstes(w, art: .knacknuss)
        try p.tag(a, .beginnen)
        try p.tag(a, .vergleichen, 110)
        try p.tag(a, .einschätzen(.unsicher), 120)
        let b = try #require(p.heft.tagesheft.letzterEintrag(.luzern, ziel: ziel))
        #expect(p.heft.tagesheft.termin(b, jetzt: 119) == nil)
        #expect(p.heft.tagesheft.termin(b, jetzt: 120) == 86_520)
        try p.gesperrt(a, .ablegen)
        #expect(p.heft.tagesheft.termin(b, jetzt: 86_520) == 86_520)
        try p.weiter(.profil(.bern, 1), 119)
        try p.weiter(.profil(.luzern, 1), 86_520)
        #expect(p.heft.tagesheft.termin(b, jetzt: 86_520) == nil)
        let c = p.heft.tagesheft.nächstes(w, art: .einstieg)
        try p.tag(c, .beginnen, 86_521)
        try p.tag(c, .vergleichen, 86_522)
        try p.tag(c, .einschätzen(.üben), 86_523)
        let frisch = try #require(p.heft.tagesheft.letzterEintrag(.luzern, ziel: ziel))
        #expect(p.heft.tagesheft.termin(frisch, jetzt: 86_524) == 172_923)
        try p.weiter(.profil(.bern, 2), 0)
        #expect(p.heft.tagesheft.termin(frisch, jetzt: 172_923) == nil)
    }

    @Test func tageszielGleichlautendeKennungIstKeinFremderTermin() throws {
        var p = Probe()
        defer { p.entfernen() }
        let w = try #require(Tagesweg.finden(ziel, ort: .luzern))
        let id = p.heft.tagesheft.nächstes(w, art: .einstieg)
        try p.tag(id, .beginnen)
        let a = p.heft
        try p.tag(id, .vergleichen, 120)
        let b = p.heft
        try p.tag(id, .einschätzen(.erklärt), 130)
        let vogel = try p.ort("vogel")
        try vogel.speichern(a, nach: Lernreise())
        try vogel.speichern(b, nach: a)
        var anders = b
        try #require(anders.anwenden(.tageszielV1(id, .einschätzen(.unsicher)), zeit: 200) == true)
        try vogel.speichern(anders, nach: b)
        let fremd = try p.ort("vogel").laden().tagesheft
        let eigen = p.heft.tagesheft
        let x = try #require(eigen.letzterEintrag(.luzern, ziel: ziel))
        let y = try #require(fremd.letzterEintrag(.luzern, ziel: ziel))
        #expect(x.id == y.id && x != y)
        #expect(eigen.termin(x, jetzt: 300) == 259_330)
        #expect(fremd.termin(y, jetzt: 300) == 86_600)
        #expect(eigen.termin(y, jetzt: 300) == nil)
        #expect(fremd.termin(x, jetzt: 300) == nil)
    }

    @Test func tageszielZweitesFensterUndLoeschgenerationBleibenGeschuetzt() async throws {
        var p = Probe()
        defer { p.entfernen() }
        let w = try #require(Tagesweg.finden(ziel, ort: .luzern))
        let id = p.heft.tagesheft.nächstes(w, art: .knacknuss)
        try p.tag(id, .beginnen)
        let alt = try p.ort()
        let offen = p.heft
        var zurück = offen
        try #require(zurück.anwenden(.tageszielV1(id, .ablegen), zeit: 200) == true)
        try p.tag(id, .vergleichen, 200)
        #expect(throws: Reisespeicher.Fehler.geändert) { try alt.speichern(zurück, nach: offen) }
        let ablage = Reiseablage.gemeinsam
        await #expect(throws: Reisespeicher.Fehler.geändert) {
            _ = try await ablage.bericht(alt, erwartet: offen)
        }
        try await ablage.löschen(p.ort(), erwartet: p.heft)
        #expect(!FileManager.default.fileExists(atPath: p.datei.path))
        let neu = try p.ort()
        #expect(try neu.laden() == Lernreise())
        try neu.speichern(offen, nach: Lernreise())
        #expect(throws: Reisespeicher.Fehler.geändert) { try alt.speichern(zurück, nach: offen) }
        #expect(throws: Reisespeicher.Fehler.geändert) { try alt.löschen(offen) }
        #expect(try neu.laden() == offen)
    }

    @Test func tageszielDefektesJournalMitAndererVersuchsnummerBleibtGesperrt() throws {
        var p = Probe()
        defer { p.entfernen() }
        let w = try #require(Tagesweg.finden(ziel, ort: .luzern))
        let id = p.heft.tagesheft.nächstes(w, art: .einstieg)
        try p.tag(id, .beginnen)
        try p.tag(id, .vergleichen)
        let original = String(decoding: try p.journal(), as: UTF8.self)
        let defekt = original.replacingOccurrences(of: "\"nummer\":1", with: "\"nummer\":2")
        try #require(defekt != original)
        let daten = Data(defekt.utf8)
        try p.schreiben(daten)
        let ort = try p.ort()
        #expect(throws: Reisespeicher.Fehler.beschädigt) { _ = try ort.laden() }
        #expect(throws: Reisespeicher.Fehler.geändert) { try ort.löschen(p.heft) }
        #expect(try p.journal() == daten)
    }
}
