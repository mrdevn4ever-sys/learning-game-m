import Foundation
import Testing
import TaskEngine

struct KlaerjournalTests {
    private let ziel = "mathematik-1-paare-zusatz"

    /// Bei jeder Eingabe liegen Speichern und Wiederaufnahme in getrennten Sitzungen.
    private struct Probe {
        let basis = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        var heft = Lernreise()
        var datei: URL { basis.appendingPathComponent("Lernreise/hase.json") }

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
            #expect(heft.bericht() == neu.bericht())
        }

        mutating func frei(_ id: Freiheft.Kennung, _ schritt: Freiheft.Schritt, zeit: Int64 = 100) throws {
            try weiter(.freiversuchV1(id, schritt), zeit: zeit)
        }

        mutating func frage(_ id: Freiheft.Kennung, _ schritt: Klärung.Schritt, zeit: Int64 = 100) throws {
            try frei(id, .rückfrageV1(schritt), zeit: zeit)
        }

        func blatt(_ id: Freiheft.Kennung) throws -> Freiheft.Blatt {
            let b = try #require(heft.freiheft.letztes(id.ziel, ort: id.ort))
            try #require(b.id == id)
            return b
        }

        func gesperrt(_ id: Freiheft.Kennung, _ schritt: Freiheft.Schritt) throws {
            var probe = heft
            #expect(probe.anwenden(.freiversuchV1(id, schritt), zeit: 0) == false)
            #expect(probe == heft)
            #expect(try ort().laden() == heft)
        }
    }

    /// Die Daten im äusseren JSON sind in Base64 eingebettet.
    /// Nur der dekodierte Inhalt der Hülle zeigt den wirklichen Journaleintrag.
    private struct Hülle: Codable {
        let daten: Data
        let summe: String
    }

    private func befund(_ eingabe: String) throws -> Freifrage.Befund {
        let frage = try #require(Freifrage.finden(ziel))
        guard case .erkannt(let ergebnis) = frage.prüfen(eingabe) else {
            throw Fehler.keineZuordnung
        }
        return ergebnis
    }

    private enum Fehler: Error { case keineZuordnung }

    @Test func nachNeustartBleibenErstversuchRueckfragenUndKorrekturGetrennt() async throws {
        var p = Probe()
        defer { p.entfernen() }
        let id = p.heft.freiheft.nächste(ziel, ort: .luzern)
        try p.frei(id, .beginnen)
        try p.frei(id, .abgeben(befund("0005")), zeit: 110)
        let erst = try #require(try p.blatt(id).abgaben.first)
        #expect(!erst.befund.passt)
        try p.frage(id, .angeben(.auftrag), zeit: 111)
        try p.frage(id, .öffnen(.auftrag), zeit: 112)
        try p.frage(id, .vorlesen(.auftrag), zeit: 113)
        let a = try #require(try p.blatt(id).klärung.offen)
        #expect(a.vorlesen && a.wahl == nil && a.auflösung == nil)
        let offen = try await Reiseablage.gemeinsam.bericht(p.ort(), erwartet: p.heft)
        #expect(offen.contains("1970-01-01T00:01:50Z"))
        #expect(offen.contains(a.frage + " Noch offen. Vorlesen angefragt."))
        #expect(!offen.contains("Gewählt wurde"))
        #expect(!offen.contains("Nach dem Prüfhinweis"))
        let richtig = try #require(a.optionen.firstIndex(of: "Die Kinder ohne Billett"))
        try p.frage(id, .bestätigen(.auftrag, richtig), zeit: 114)
        try p.frage(id, .öffnen(.grundlage), zeit: 115)
        let b = try #require(try p.blatt(id).klärung.offen)
        let anders = try #require(b.optionen.firstIndex(of: "4 Kinder"))
        try p.frage(id, .bestätigen(.grundlage, anders), zeit: 116)
        let zwischenstand = try p.blatt(id)
        #expect(zwischenstand.abgaben == [erst])
        #expect(zwischenstand.darfNachfragen && zwischenstand.abschluss == nil)
        #expect(zwischenstand.klärung.blätter.map(\.passt) == [true, false])
        #expect(zwischenstand.klärung.blätter.map(\.vorlesen) == [true, false])
        #expect(!zwischenstand.vorlesen && zwischenstand.hilfen == 0)
        try p.frei(id, .hilfe(1), zeit: 117)
        try p.frei(id, .abgeben(befund("0001")), zeit: 120)
        let ende = try p.blatt(id)
        #expect(ende.klärung == zwischenstand.klärung)
        #expect(ende.abgaben.first == erst)
        #expect(ende.abgaben.map(\.zeit) == [110, 120])
        #expect(ende.abgaben.map(\.hilfen) == [0, 1])
        #expect(ende.abgaben.map(\.vorlesen) == [false, false])
        #expect(ende.abgaben.last?.befund.passt == true)
        #expect(ende.abschluss == 120 && ende.üben && !ende.darfNachfragen)
        #expect(p.heft.verlauf.isEmpty && p.heft.stationen.belege.isEmpty && p.heft.zieljournal.belege.isEmpty)
        let bericht = try await Reiseablage.gemeinsam.bericht(p.ort(), erwartet: p.heft)
        #expect(bericht.contains("Erster Versuch · Der Eintrag passt hier noch nicht."))
        #expect(bericht.contains("Nach dem Prüfhinweis · Der Eintrag passt zu einer hinterlegten Lösung."))
        #expect(bericht.contains("Eigene Angabe zum ersten Versuch · Ich habe die Frage anders verstanden."))
        #expect(bericht.contains("Gewählt wurde «Die Kinder ohne Billett». Die Wahl passt. Vorlesen angefragt."))
        #expect(bericht.contains("Gewählt wurde «4 Kinder». Die Wahl weicht ab."))
        #expect(bericht.contains("Die Ursache der ersten Abweichung bleibt offen."))
        #expect(!bericht.contains("Passend ist «"))
        let hülle = try JSONDecoder().decode(Hülle.self, from: Data(contentsOf: p.datei))
        let journal = String(decoding: hülle.daten, as: UTF8.self)
        #expect(journal.contains("rückfrageV1"))
        for text in ["0005", "0001", a.frage, b.frage] + a.optionen + b.optionen {
            #expect(!journal.contains(text))
        }
    }

    @Test func eigeneAngabeOhneAuswahlErzeugtKeineWeitereWertung() throws {
        var p = Probe()
        defer { p.entfernen() }
        let id = p.heft.freiheft.nächste(ziel, ort: .luzern)
        try p.frei(id, .beginnen)
        try p.frei(id, .abgeben(befund("5")))
        try p.frage(id, .angeben(.eingabe))
        try p.gesperrt(id, .rückfrageV1(.angeben(.schritt)))
        try p.frei(id, .abgeben(befund("1")))
        try p.gesperrt(id, .rückfrageV1(.öffnen(.auftrag)))
        let b = try p.blatt(id)
        #expect(b.klärung.angabe == .eingabe && b.klärung.blätter.isEmpty)
        #expect(b.abgaben.map(\.befund.passt) == [false, true])
        let bericht = p.heft.bericht()
        #expect(bericht.contains("Ich wollte etwas anderes eingeben."))
        #expect(bericht.contains("Die Ursache der ersten Abweichung bleibt offen."))
        #expect(!bericht.contains("Freiwillige Rückfragen"))
        #expect(!bericht.contains("Gewählt wurde"))
    }

    @Test func unterbrocheneFrageBleibtBeiKantonsKlassenUndZeitwechselErhalten() throws {
        var p = Probe()
        defer { p.entfernen() }
        let lu = p.heft.freiheft.nächste(ziel, ort: .luzern)
        try p.frei(lu, .beginnen)
        try p.frei(lu, .abgeben(befund("5")), zeit: 120)
        try p.frage(lu, .öffnen(.auftrag), zeit: 121)
        try p.frage(lu, .vorlesen(.auftrag), zeit: 122)
        let offen = try p.blatt(lu)
        try p.weiter(.profil(.bern, 1), zeit: 101)
        try p.gesperrt(lu, .rückfrageV1(.bestätigen(.auftrag, 0)))
        let be = p.heft.freiheft.nächste(ziel, ort: .bern)
        try p.frei(be, .beginnen, zeit: 0)
        try p.frei(be, .abgeben(befund("5")), zeit: 0)
        try p.frage(be, .öffnen(.grundlage), zeit: 0)
        try p.frage(be, .auslassen(.grundlage), zeit: 0)
        try p.frei(be, .vergleichen, zeit: 0)
        let vergleich = try p.blatt(be)
        let ausgelassen = try #require(vergleich.klärung.blätter.first)
        #expect(ausgelassen.ausgelassen && ausgelassen.passt == nil && ausgelassen.auflösung == nil)
        #expect(vergleich.selbstVerglichen && vergleich.abschluss == 0 && vergleich.abgaben.count == 1)
        #expect(vergleich.bericht.contains("Ohne Wertung ausgelassen."))
        #expect(!vergleich.bericht.contains("Nach dem Prüfhinweis"))
        #expect(p.heft.bericht().contains("Zeit offen"))
        try p.gesperrt(be, .rückfrageV1(.öffnen(.auftrag)))
        try p.weiter(.profil(.luzern, 2), zeit: 123)
        try p.gesperrt(lu, .rückfrageV1(.auslassen(.auftrag)))
        try p.weiter(.profil(.luzern, 1), zeit: 124)
        #expect(try p.blatt(lu) == offen)
        #expect(p.heft.freiheft.hinweis(ziel, ort: .luzern, jetzt: 86_520).contains("fortsetzen"))
        try p.frage(lu, .bestätigen(.auftrag, 0), zeit: 125)
        try p.frei(lu, .abgeben(befund("1")), zeit: 126)
        #expect(try p.blatt(be) == vergleich)
        #expect(try p.blatt(lu).abgaben.map(\.zeit) == [120, 126])
        #expect(p.heft.freiheft.hinweis(ziel, ort: .luzern, jetzt: 86_526).contains("Lösungsweg"))
    }

    @Test func nurAktuelleOffeneFrageNimmtGenauEineWahlAn() throws {
        var p = Probe()
        defer { p.entfernen() }
        let id = p.heft.freiheft.nächste(ziel, ort: .luzern)
        try p.frei(id, .beginnen)
        try p.gesperrt(id, .rückfrageV1(.angeben(.offen)))
        try p.gesperrt(id, .rückfrageV1(.öffnen(.auftrag)))
        try p.frei(id, .abgeben(befund("5")))
        try p.gesperrt(id, .rückfrageV1(.bestätigen(.auftrag, 0)))
        try p.frage(id, .öffnen(.auftrag))
        let erste = try #require(try p.blatt(id).klärung.offen)
        try p.frage(id, .vorlesen(.auftrag))
        let ungültig: [Klärung.Schritt] = [
            .angeben(.auftrag), .öffnen(.grundlage), .öffnen(.auftrag), .vorlesen(.auftrag),
            .vorlesen(.grundlage), .auslassen(.grundlage), .bestätigen(.grundlage, 0),
            .bestätigen(.auftrag, -1), .bestätigen(.auftrag, 2), .bestätigen(.auftrag, Int.max)
        ]
        for aktion in ungültig { try p.gesperrt(id, .rückfrageV1(aktion)) }
        try p.gesperrt(id, .hilfe(1))
        try p.gesperrt(id, .frageHören)
        try p.gesperrt(id, .abgeben(befund("1")))
        try p.gesperrt(id, .vergleichen)
        try p.frage(id, .bestätigen(.auftrag, 1))
        try p.gesperrt(id, .rückfrageV1(.bestätigen(.auftrag, 0)))
        try p.gesperrt(id, .rückfrageV1(.öffnen(.auftrag)))
        try p.frei(id, .abgeben(befund("5")))
        try p.gesperrt(id, .rückfrageV1(.öffnen(.grundlage)))
        let alt = try p.blatt(id)
        let neu = p.heft.freiheft.nächste(ziel, ort: .luzern)
        try p.frei(neu, .beginnen)
        try p.frei(neu, .abgeben(befund("5")))
        try p.frage(neu, .öffnen(.auftrag))
        let zweite = try #require(try p.blatt(neu).klärung.offen)
        #expect(zweite.optionen == Array(erste.optionen.reversed()))
        try p.gesperrt(id, .rückfrageV1(.bestätigen(.auftrag, 0)))
        try p.gesperrt(id, .rückfrageV1(.auslassen(.auftrag)))
        #expect(try p.blatt(neu).klärung.offen == zweite)
        #expect(p.heft.freiheft.blätter.first == alt)
        try p.frage(neu, .auslassen(.auftrag))
        try p.gesperrt(neu, .rückfrageV1(.bestätigen(.auftrag, 1)))
        try p.frei(neu, .vergleichen)
        let dritt = p.heft.freiheft.nächste(ziel, ort: .luzern)
        try p.frei(dritt, .beginnen)
        try p.frei(dritt, .abgeben(befund("1")))
        try p.gesperrt(dritt, .rückfrageV1(.öffnen(.auftrag)))
    }

    @Test func veraltetesFensterDarfAuslassenNichtMitWahlUeberschreiben() async throws {
        var p = Probe()
        defer { p.entfernen() }
        let id = p.heft.freiheft.nächste(ziel, ort: .luzern)
        try p.frei(id, .beginnen)
        try p.frei(id, .abgeben(befund("5")))
        try p.frage(id, .öffnen(.auftrag))
        let fenster = try p.ort()
        let offen = try fenster.laden()
        var wahl = offen
        let aktion = Lernreise.Aktion.freiversuchV1(id, .rückfrageV1(.bestätigen(.auftrag, 1)))
        try #require(wahl.anwenden(aktion, zeit: 105) == true)
        try p.frage(id, .auslassen(.auftrag), zeit: 105)
        #expect(throws: Reisespeicher.Fehler.geändert) { try fenster.speichern(wahl, nach: offen) }
        await #expect(throws: Reisespeicher.Fehler.geändert) {
            _ = try await Reiseablage.gemeinsam.bericht(fenster, erwartet: offen)
        }
        #expect(try fenster.laden() == p.heft)
        #expect(p.heft.bericht().contains("Ohne Wertung ausgelassen."))
        #expect(!p.heft.bericht().contains("Gewählt wurde"))
    }

    @Test func ungueltigeWahlMitPassenderPruefsummeStopptWiederaufnahme() throws {
        var p = Probe()
        defer { p.entfernen() }
        let id = p.heft.freiheft.nächste(ziel, ort: .luzern)
        try p.frei(id, .beginnen)
        try p.frei(id, .abgeben(befund("5")))
        try p.frage(id, .öffnen(.auftrag))
        try p.frage(id, .bestätigen(.auftrag, 0))
        let hülle = try JSONDecoder().decode(Hülle.self, from: Data(contentsOf: p.datei))
        let journal = String(decoding: hülle.daten, as: UTF8.self)
        let defekt = journal.replacingOccurrences(of: "\"_1\":0", with: "\"_1\":99")
        try #require(defekt != journal)
        let daten = Data(defekt.utf8)
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        let roh = try encoder.encode(Hülle(daten: daten, summe: daten.base64EncodedString()))
        try roh.write(to: p.datei)
        let ort = try p.ort()
        #expect(throws: Reisespeicher.Fehler.beschädigt) { _ = try ort.laden() }
        #expect(throws: Reisespeicher.Fehler.geändert) { try ort.löschen(p.heft) }
        #expect(try Data(contentsOf: p.datei) == roh)
    }
}
