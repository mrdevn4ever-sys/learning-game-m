import Foundation
import Testing
@testable import TaskEngine

struct HeftSchutzTests {
    private struct Hülle: Codable {
        var daten: Data
        var summe: String
    }

    private struct Probe {
        let basis = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        func datei(_ figur: Bildprofil = .fuchs) -> URL {
            basis.appendingPathComponent("Lernreise").appendingPathComponent(figur.rawValue + ".json")
        }
        func speicher(_ figur: Bildprofil = .fuchs) throws -> Reisespeicher {
            try Reisespeicher(basis: basis, profileID: figur.rawValue) { $0.base64EncodedString() }
        }
        func anlegen(_ figur: Bildprofil = .fuchs) throws -> Lernreise {
            var heft = Lernreise()
            let angenommen = heft.anwenden(.profil(.bern, 4), zeit: 100)
            try #require(angenommen)
            try speicher(figur).speichern(heft, nach: Lernreise())
            return heft
        }
        func abräumen() { try? FileManager.default.removeItem(at: basis) }
    }

    private func bestätigung() throws -> Buchauftrag {
        let stand = Reisezeichen()
        var freigabe = Buchfreigabe()
        let anfrage = freigabe.anfordern(stand, pfad: [])
        let offen = try #require(anfrage)
        freigabe.antwort(offen, bestätigt: true, aktiv: true, stand: stand, pfad: [])
        return try #require(Buchauftrag(profil: .fuchs, zweck: .beschädigt, sitzung: freigabe.sitzung))
    }

    @Test func fuchsLesen() async throws { try await eigenesHeftBleibtLesbar(.fuchs) }
    @Test func haseLesen() async throws { try await eigenesHeftBleibtLesbar(.hase) }
    @Test func vogelLesen() async throws { try await eigenesHeftBleibtLesbar(.vogel) }

    private func eigenesHeftBleibtLesbar(_ figur: Bildprofil) async throws {
        let p = Probe()
        defer { p.abräumen() }
        let heft = try p.anlegen(figur)
        let ort = try p.speicher(figur)
        guard case .bereit(let gelesen) = try await Reiseablage.gemeinsam.lesen(ort) else {
            Issue.record("Eigenes Heft als Schaden gemeldet")
            return
        }
        #expect(gelesen == heft)
        #expect(throws: Reisespeicher.Fehler.geändert) { try ort.löschen(nil) }
        #expect(try ort.laden() == heft)
    }

    private enum Fall: Sendable {
        case fremdesProfil, neueVersion, unbekannteAktion, abgebrochen, falscheSumme

        var schutz: Reisespeicher.Schutz {
            switch self {
            case .fremdesProfil: .anderesProfil
            case .neueVersion, .unbekannteAktion: .andereFassung
            case .abgebrochen, .falscheSumme: .beschädigt
            }
        }
    }

    // Ausgangspunkt ist immer ein vom Produkt selbst geschriebenes Heft.
    private func muster(_ fallart: Fall, in p: Probe) throws -> Data {
        if fallart == .fremdesProfil {
            _ = try p.anlegen(.hase)
            return try Data(contentsOf: p.datei(.hase))
        }
        if fallart == .abgebrochen { return Data("{".utf8) }
        var hülle = try JSONDecoder().decode(Hülle.self, from: Data(contentsOf: p.datei()))
        if fallart == .falscheSumme {
            hülle.summe = "ungültig"
        } else {
            let objekt = try JSONSerialization.jsonObject(with: hülle.daten)
            var inhalt = try #require(objekt as? [String: Any])
            if fallart == .neueVersion {
                inhalt["version"] = "lernreise-v999"
            } else {
                var schritte = try #require(inhalt["schritte"] as? [[String: Any]])
                try #require(schritte.count == 1)
                schritte[0]["aktion"] = ["neueAufgabeV999": ["stufe": 4]]
                inhalt["schritte"] = schritte
            }
            hülle.daten = try JSONSerialization.data(withJSONObject: inhalt, options: [.sortedKeys])
            hülle.summe = hülle.daten.base64EncodedString()
        }
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        return try encoder.encode(hülle)
    }

    @Test func fremdesProfilBewahren() async throws { try await nurEchterSchadenIstLöschbar(.fremdesProfil) }
    @Test func neueVersionBewahren() async throws { try await nurEchterSchadenIstLöschbar(.neueVersion) }
    @Test func unbekannteAktionBewahren() async throws { try await nurEchterSchadenIstLöschbar(.unbekannteAktion) }
    @Test func abbruchErkennen() async throws { try await nurEchterSchadenIstLöschbar(.abgebrochen) }
    @Test func falscheSummeErkennen() async throws { try await nurEchterSchadenIstLöschbar(.falscheSumme) }

    private func nurEchterSchadenIstLöschbar(_ fallart: Fall) async throws {
        let p = Probe()
        defer { p.abräumen() }
        _ = try p.anlegen()
        let roh = try muster(fallart, in: p)
        try roh.write(to: p.datei(), options: .atomic)
        let ort = try p.speicher()
        let stand = try await Reiseablage.gemeinsam.lesen(ort)
        guard case .beschädigt(let schaden) = stand else {
            Issue.record("Fremdes oder unlesbares Heft als eigenes geladen")
            return
        }
        #expect(schaden.schutz == fallart.schutz)
        let auftrag = try bestätigung()
        if fallart.schutz == .beschädigt {
            try await Reiseablage.gemeinsam.entfernen(ort, erwartet: stand, auftrag: auftrag)
            #expect(!FileManager.default.fileExists(atPath: p.datei().path))
            #expect(try p.speicher().laden() == Lernreise())
        } else {
            #expect(throws: Reisespeicher.Fehler.geändert) { try ort.löschen(nil) }
            #expect(try Data(contentsOf: p.datei()) == roh)
            await #expect(throws: Reisespeicher.Fehler.geändert) {
                try await Reiseablage.gemeinsam.entfernen(ort, erwartet: stand, auftrag: auftrag)
            }
            #expect(try Data(contentsOf: p.datei()) == roh)
        }
    }

    @Test func intakteErsatzdatei() async throws { try await alteBestätigungGiltNichtFürErsatzdatei(wiederLesbar: true) }
    @Test func defekteErsatzdatei() async throws { try await alteBestätigungGiltNichtFürErsatzdatei(wiederLesbar: false) }

    private func alteBestätigungGiltNichtFürErsatzdatei(wiederLesbar: Bool) async throws {
        let p = Probe()
        defer { p.abräumen() }
        let heft = try p.anlegen()
        let ersatz = wiederLesbar ? try Data(contentsOf: p.datei()) : Data("[".utf8)
        let ort = try p.speicher()
        try Data("{".utf8).write(to: p.datei(), options: .atomic)
        let stand = try await Reiseablage.gemeinsam.lesen(ort)
        guard case .beschädigt(let schaden) = stand else {
            Issue.record("Der ursprüngliche Schaden blieb unerkannt")
            return
        }
        try #require(schaden.schutz == .beschädigt)
        let auftrag = try bestätigung()
        try ersatz.write(to: p.datei(), options: .atomic)
        await #expect(throws: Reisespeicher.Fehler.geändert) {
            try await Reiseablage.gemeinsam.entfernen(ort, erwartet: stand, auftrag: auftrag)
        }
        #expect(try Data(contentsOf: p.datei()) == ersatz)
        if wiederLesbar { #expect(try ort.laden() == heft) }
    }

    @Test @MainActor func fremdeDateiVerhindertVormerkung() throws {
        let p = Probe()
        defer { p.abräumen() }
        let fremd = try p.anlegen(.hase)
        let roh = try Data(contentsOf: p.datei(.hase))
        try roh.write(to: p.datei(), options: .atomic)
        var stand = Reisezeichen()
        try stand.speichern(in: p.basis)
        let vorher = stand
        #expect(throws: Reisezeichen.Fehler.profil) {
            try stand.zumLöschenVormerken(in: p.basis, erwartet: .fuchs)
        }
        #expect(stand == vorher)
        #expect(try Reisezeichen.laden(in: p.basis) == vorher)
        #expect(try p.speicher(.hase).laden() == fremd)
        #expect(try Data(contentsOf: p.datei()) == roh)
    }

    @Test @MainActor func fremdeDateiNachVormerkungStopptVorErsterLoeschung() async throws {
        let p = Probe()
        defer { p.abräumen() }
        _ = try p.anlegen(.hase)
        _ = try p.anlegen()
        let eigen = try Data(contentsOf: p.datei())
        let fremd = try Data(contentsOf: p.datei(.hase))
        var stand = Reisezeichen()
        try stand.zumLöschenVormerken(in: p.basis, erwartet: .fuchs)
        try fremd.write(to: p.datei(), options: .atomic)
        let ablage = Reiseablage.gemeinsam
        do {
            _ = try await ablage.profildatenEntfernen(in: p.basis, erwartet: stand) { _ in
                Issue.record("Anker unerwartet entfernt")
            }
            Issue.record("Fremdes Heft nicht erkannt")
        } catch Reisezeichen.Fehler.profil { }
        #expect(try Data(contentsOf: p.datei()) == fremd)
        #expect(try Reisezeichen.laden(in: p.basis) == stand)
        try eigen.write(to: p.datei(), options: .atomic)
        let fertig = try await ablage.profildatenEntfernen(in: p.basis, erwartet: stand) { _ in }
        #expect(fertig.löschauftrag == nil)
        #expect(!FileManager.default.fileExists(atPath: p.datei().path))
        #expect(try Data(contentsOf: p.datei(.hase)) == fremd)
    }

    @Test func rueckkehrSchreibtDieErsteFassungAuchNachGezeigterAuswahl() throws {
        let code = "MU.1.B.1.2b"
        let id = Stationsjournal.Kennung(code, .luzern, 1)
        for fassung: Stationsjournal.Schritt in [.zurFrage, .zurFrageV2, .zurFrageV3] {
            var heft = Lernreise()
            func sende(_ zug: Stationsjournal.Schritt) throws {
                let ok = heft.anwenden(.stationV1(id, zug), zeit: 101)
                try #require(ok)
            }
            let gewählt = heft.anwenden(.profil(.luzern, 2), zeit: 100)
            try #require(gewählt)
            try sende(.öffnen)
            try sende(.musik(.auslassen))
            let start = try #require(heft.stationen.blatt(.luzern, code))
            #expect(start.frageAufruf == .zurFrageV3)
            try sende(fassung)
            try sende(.auswahlV2(vertauscht: true))
            let frage = try #require(heft.stationen.blatt(.luzern, code))
            try sende(.zurück)
            let pause = try #require(heft.stationen.blatt(.luzern, code))
            #expect(pause.frageAufruf == fassung)
            try sende(pause.frageAufruf)
            let offen = try #require(heft.stationen.blatt(.luzern, code))
            #expect(offen.fragestellung == frage.fragestellung)
            #expect(offen.auswahl && offen.antworten == frage.antworten)
            try sende(.abgeben(.wahl(0)))
            let beleg = try #require(heft.stationen.letzter(.luzern, code))
            #expect(beleg.blatt.frageAufruf == fassung)
        }
    }

    @Test @MainActor func leseEinstiegBleibtBeimAktivenProfil() async throws {
        let p = Probe()
        defer { p.abräumen() }
        var zeichen = Reisezeichen()
        for figur in Bildprofil.allCases {
            let soll = try p.anlegen(figur)
            zeichen.profil = figur
            try zeichen.speichern(in: p.basis)
            for gewünscht in Bildprofil.allCases {
                do {
                    let ergebnis = try await Reiseablage.gemeinsam.öffnen(in: p.basis, für: gewünscht, freigabe: nil) {
                        $0.base64EncodedString()
                    }
                    #expect(gewünscht == figur)
                    guard case .bereit(let ist) = ergebnis.stand else {
                        Issue.record("Eigener Stand abgelehnt")
                        continue
                    }
                    #expect(ist == soll)
                    #expect(try ergebnis.ort.laden() == soll)
                } catch Reisespeicher.Fehler.geändert {
                    #expect(gewünscht != figur)
                }
            }
        }
    }

    private static func freigabe(_ stand: Reisezeichen, jetzt: ContinuousClock.Instant = .now) throws -> Buchfreigabe.Sitzung {
        var zugang = Buchfreigabe()
        let anfrage = zugang.anfordern(stand, pfad: [])
        let frage = try #require(anfrage)
        zugang.antwort(frage, bestätigt: true, aktiv: true, stand: stand, pfad: [], jetzt: jetzt)
        return try #require(zugang.sitzung)
    }

    @Test @MainActor func leserechteNachWechselZurueckZurSelbenFigurVerfallen() async throws {
        let p = Probe()
        defer { p.abräumen() }
        _ = try p.anlegen()
        var stand = Reisezeichen()
        try stand.speichern(in: p.basis)
        let früher = try Self.freigabe(stand)
        stand.profil = .vogel
        try stand.speichern(in: p.basis)
        stand.profil = .fuchs
        try stand.speichern(in: p.basis)
        let abgelaufen = try Self.freigabe(stand, jetzt: ContinuousClock.now.advanced(by: .seconds(-61)))
        for alt in [früher, abgelaufen] {
            do {
                _ = try await Reiseablage.gemeinsam.öffnen(in: p.basis, für: .fuchs, freigabe: alt) { _ in
                    Issue.record("Vor dem Prüfen der Freigabe wurde eine Prüfsumme berechnet")
                    return ""
                }
                Issue.record("Alte Leseberechtigung noch wirksam")
            } catch Reisespeicher.Fehler.geändert {}
        }
        let erlaubt = try Self.freigabe(stand)
        let ergebnis = try await Reiseablage.gemeinsam.öffnen(in: p.basis, für: .fuchs, freigabe: erlaubt) {
            $0.base64EncodedString()
        }
        guard case .bereit = ergebnis.stand else { Issue.record("Lesen nach neuer Freigabe fehlgeschlagen"); return }
    }

    @Test func leseabbruchVorUndBeimWiederaufbauVeraendertKeineDatei() async throws {
        let p = Probe()
        defer { p.abräumen() }
        let soll = try p.anlegen()
        let basis = p.basis
        let vorher = try Data(contentsOf: p.datei())
        for sofort in [false, true] {
            let arbeit = Task {
                if sofort { withUnsafeCurrentTask { $0?.cancel() } }
                return try await Reiseablage.gemeinsam.öffnen(in: basis, für: .fuchs, freigabe: nil) { daten in
                    if sofort { Issue.record("Prüfsumme trotz vorherigem Abbruch") }
                    withUnsafeCurrentTask { $0?.cancel() }
                    return daten.base64EncodedString()
                }
            }
            do {
                _ = try await arbeit.value
                Issue.record("Trotz Abbruch ein Ergebnis übergeben")
            } catch is CancellationError {}
            #expect(try Data(contentsOf: p.datei()) == vorher)
        }
        let neu = try await Reiseablage.gemeinsam.öffnen(in: basis, für: .fuchs, freigabe: nil) { $0.base64EncodedString() }
        guard case .bereit(let ist) = neu.stand else { Issue.record("Neustart gesperrt"); return }
        #expect(ist == soll)
    }

    @Test func dateiwechselBeimLesenWirdWederAlsErfolgNochAlsSchadenAusgegeben() async throws {
        let p = Probe()
        defer { p.abräumen() }
        _ = try p.anlegen()
        let ziel = p.datei()
        let fremd = try muster(.fremdesProfil, in: p)
        do {
            _ = try await Reiseablage.gemeinsam.öffnen(in: p.basis, für: .fuchs, freigabe: nil) { daten in
                do { try fremd.write(to: ziel, options: .atomic) }
                catch { Issue.record("Dateitausch im Test fehlgeschlagen") }
                return daten.base64EncodedString()
            }
            Issue.record("Das inzwischen ersetzte Heft wurde ausgegeben")
        } catch Reisespeicher.Fehler.geändert {}
        #expect(try Data(contentsOf: ziel) == fremd)
        let neu = try await Reiseablage.gemeinsam.öffnen(in: p.basis, für: .fuchs, freigabe: nil) { $0.base64EncodedString() }
        guard case .beschädigt(let schaden) = neu.stand else { Issue.record("Fremde Datei geöffnet"); return }
        #expect(schaden.schutz == .anderesProfil)
    }

    @Test @MainActor func lesestartBeiVorgemerkterLoeschungStopptVorDenKarten() async throws {
        let p = Probe()
        defer { p.abräumen() }
        _ = try p.anlegen()
        let vorher = try Data(contentsOf: p.datei())
        var stand = Reisezeichen()
        try stand.speichern(in: p.basis)
        try stand.zumLöschenVormerken(in: p.basis, erwartet: .fuchs)
        do {
            _ = try await Reiseablage.gemeinsam.öffnen(in: p.basis, für: .fuchs, freigabe: nil) { _ in
                Issue.record("Karten trotz Löschauftrag gelesen")
                return ""
            }
            Issue.record("Löschauftrag übergangen")
        } catch Reisespeicher.Fehler.geändert {}
        #expect(try Data(contentsOf: p.datei()) == vorher)
    }

    @Test func leeresHeftWirdDurchDenEinstiegNichtAngelegt() async throws {
        let p = Probe()
        defer { p.abräumen() }
        try FileManager.default.createDirectory(at: p.basis, withIntermediateDirectories: true)
        let neu = try await Reiseablage.gemeinsam.öffnen(in: p.basis, für: .fuchs, freigabe: nil) { $0.base64EncodedString() }
        guard case .bereit(let heft) = neu.stand else { Issue.record("Kein leeres Heft"); return }
        #expect(heft == Lernreise())
        let inhalt = try FileManager.default.contentsOfDirectory(atPath: p.basis.path)
        #expect(inhalt.isEmpty)
    }

    @Test func einstiegMeldetAlleSchutzartenOhneDieDateiZuErsetzen() async throws {
        for art: Fall in [.abgebrochen, .falscheSumme, .fremdesProfil, .neueVersion, .unbekannteAktion] {
            let p = Probe()
            defer { p.abräumen() }
            _ = try p.anlegen()
            let vorher = try muster(art, in: p)
            try vorher.write(to: p.datei(), options: .atomic)
            let neu = try await Reiseablage.gemeinsam.öffnen(in: p.basis, für: .fuchs, freigabe: nil) { $0.base64EncodedString() }
            guard case .beschädigt(let befund) = neu.stand else { Issue.record("Schutzart fehlt"); continue }
            #expect(befund.schutz == art.schutz)
            #expect(try Data(contentsOf: p.datei()) == vorher)
        }
    }
}
