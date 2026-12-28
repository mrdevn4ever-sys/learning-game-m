import Foundation
import Testing
@testable import TaskEngine

@MainActor
struct ForscherheftTests {
    private let ablage = Reiseablage.gemeinsam
    private let dateien = FileManager.default

    private func ordner() throws -> URL {
        let u = dateien.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        try dateien.createDirectory(at: u, withIntermediateDirectories: true)
        return u
    }

    private func ort(_ u: URL, _ p: Bildprofil = .fuchs) -> Forschermappe {
        Forschermappe(basis: u, profil: p) { $0.base64EncodedString() }
    }

    private func blatt(_ k: Reisekanton = .luzern) throws -> Stationsjournal.Blatt {
        var h = Lernreise()
        _ = h.anwenden(.profil(k, 1), zeit: 100)
        let id = Stationsjournal.Kennung("NMG.1.1.a", k, 1)
        _ = h.anwenden(.stationV1(id, .forschen(UUID())), zeit: 100)
        return try #require(h.stationen.blatt(k, id.code))
    }

    private func notiz(_ k: Reisekanton = .luzern) throws -> Forschernotiz {
        let b = try blatt(k)
        var n = Forschernotiz(b)
        n.notieren(.vermutung, "Vielleicht am Schal.", bei: b)
        return n
    }

    @Test func dieDreiFelderUeberdauernNeustartsGetrenntVomBericht() async throws {
        let u = try ordner()
        defer { try? dateien.removeItem(at: u) }
        let m = ort(u)
        let id = Stationsjournal.Kennung("NMG.1.1.a", .luzern, 1)
        let s = try Reisespeicher(basis: u, profileID: Bildprofil.fuchs.rawValue) { $0.base64EncodedString() }
        func schritt(_ a: Stationsjournal.Schritt) throws -> Stationsjournal.Blatt {
            var h = try s.laden()
            let alt = h
            let ok = h.anwenden(.stationV1(id, a), zeit: 100)
            try #require(ok)
            try s.speichern(h, nach: alt)
            let neu = try s.laden()
            #expect(neu == h)
            return try #require(neu.stationen.blatt(.luzern, id.code))
        }
        var h = try s.laden()
        let leer = h
        if h.anwenden(.profil(.luzern, 1), zeit: 100) { try s.speichern(h, nach: leer) }
        let b = try schritt(.forschen(UUID()))
        var n = Forschernotiz(b)
        #expect(n.hinweis != nil)
        #expect(n.notieren(.beobachtung, "Noch verdeckt", bei: b) == false)
        #expect(n.notieren(.erklärung, "Noch verdeckt", bei: b) == false)
        #expect(n.notieren(.vermutung, "Die Ohrfarben", bei: b) == true)
        let start = try await ablage.forscherheft(m)
        _ = try await ablage.forscherheft(m, notiz: n, nach: start)
        let offen = try schritt(.aufdecken(.notiz))
        let gespeicherte = try await ablage.forscherheft(ort(u))
        #expect(gespeicherte.eintrag(id) == n && n.gehört(zu: offen))
        #expect(n.notieren(.vermutung, "Nachträglich geändert", bei: offen) == false)
        #expect(n.notieren(.beobachtung, "Einmal braun, einmal weiss.", bei: offen) == true)
        #expect(n.notieren(.erklärung, "Einmal braun, einmal weiss.", bei: offen) == true)
        #expect(n.denkfrage?.contains("beiden letzten") == true)
        #expect(n.notieren(.erklärung, "Die Ohrfarben", bei: offen) == true)
        #expect(n.denkfrage?.contains("stützt") == true)
        let passt = try schritt(.einschätzen(.passt))
        #expect(n.notieren(.erklärung, "Die beiden Farben genügen mir.", bei: passt) == true)
        #expect(n.denkfrage == nil)
        _ = try await ablage.forscherheft(m, notiz: n, nach: gespeicherte)
        let erneut = try await ablage.forscherheft(ort(u))
        #expect(erneut.blätter == [n])
        let prüfung = try schritt(.zurFrage)
        #expect(n.notieren(.erklärung, "Anders", bei: prüfung) == false)
        let geladen = try s.laden()
        let daten = try JSONEncoder().encode(geladen.schritte)
        for text in [n.vermutung, n.beobachtung, n.erklärung] {
            #expect(!geladen.bericht().contains(text))
            #expect(!String(decoding: daten, as: UTF8.self).contains(text))
        }
        let neu = try blatt()
        #expect(neu.id == n.id && neu.start == n.start && !n.gehört(zu: neu))
    }

    @Test func nachReisekonfliktNurDieOffeneForschernotizSichern() async throws {
        let u = try ordner()
        defer { try? dateien.removeItem(at: u) }
        let m = ort(u)
        let s = try Reisespeicher(basis: u, profileID: Bildprofil.fuchs.rawValue) { $0.base64EncodedString() }
        let leer = try s.laden()
        var reise = leer
        if reise.anwenden(.profil(.luzern, 1), zeit: 100) { try s.speichern(reise, nach: leer) }
        let alt = reise
        let id = Stationsjournal.Kennung("NMG.1.1.a", .luzern, 1)
        let start = reise.anwenden(.stationV1(id, .forschen(UUID())), zeit: 101)
        try #require(start)
        try s.speichern(reise, nach: alt)
        let b = try #require(reise.stationen.blatt(.luzern, id.code))
        var entwurf = Forschernotiz(b)
        let notiert = entwurf.notieren(.vermutung, "Die Ohren sind verschieden.", bei: b)
        try #require(notiert)
        let vorher = try await ablage.forscherheft(m)
        var anderesFenster = try s.laden()
        let geöffnet = anderesFenster.anwenden(.stationV1(id, .aufdecken(.ohneText)), zeit: 102)
        try #require(geöffnet)
        try s.speichern(anderesFenster, nach: reise)
        var lokal = reise
        let versucht = lokal.anwenden(.stationV1(id, .aufdecken(.notiz)), zeit: 103)
        try #require(versucht)
        #expect(throws: Reisespeicher.Fehler.geändert) {
            try s.speichern(lokal, nach: reise)
        }
        let nochLeer = try await ablage.forscherheft(m)
        #expect(nochLeer.blätter.isEmpty)
        _ = try await ablage.forscherheft(m, notiz: entwurf, nach: vorher)
        let archiv = try await ablage.forscherheft(ort(u))
        #expect(archiv.blätter == [entwurf])
        let danach = try s.laden()
        #expect(danach == anderesFenster)
        #expect(danach.stationen.blatt(.luzern, id.code)?.ersteIdee == .ohneText)
        #expect(!danach.bericht().contains(entwurf.vermutung))
        let daten = try JSONEncoder().encode(danach.schritte)
        #expect(!String(decoding: daten, as: UTF8.self).contains(entwurf.vermutung))
    }

    @Test func schreibschutzVorDemSperrenJedesFeldsPruefenUndAufheben() throws {
        var h = Lernreise()
        _ = h.anwenden(.profil(.luzern, 1), zeit: 100)
        let id = Stationsjournal.Kennung("NMG.1.1.a", .luzern, 1)
        _ = h.anwenden(.stationV1(id, .forschen(UUID())), zeit: 100)
        let start = try #require(h.stationen.blatt(.luzern, id.code))
        var n = Forschernotiz(start)
        #expect(!n.brauchtKorrektur && n.hinweis != nil)
        n.notieren(.vermutung, "Meine Adresse", bei: start)
        #expect(n.brauchtKorrektur && n.hinweis != nil)
        n.notieren(.vermutung, "", bei: start)
        #expect(!n.brauchtKorrektur)
        n.notieren(.vermutung, "Ich sehe zwei Ohren", bei: start)
        #expect(!n.brauchtKorrektur && n.hinweis == nil)
        _ = h.anwenden(.stationV1(id, .aufdecken(.notiz)), zeit: 101)
        let offen = try #require(h.stationen.blatt(.luzern, id.code))
        try #require(offen.ersteIdee == .notiz)
        n.notieren(.beobachtung, "Mein Name", bei: offen)
        n.notieren(.erklärung, "Meine Schule", bei: offen)
        #expect(n.brauchtKorrektur)
        n.notieren(.beobachtung, "Ein Ohr ist braun.", bei: offen)
        #expect(n.brauchtKorrektur)
        n.notieren(.erklärung, "Die Farben sind verschieden.", bei: offen)
        #expect(!n.brauchtKorrektur && n.hinweis == nil)
        #expect(n.vermutung == "Ich sehe zwei Ohren")
    }

    @Test func privatangabenUndUeberlaengeAbweisen() async throws {
        let u = try ordner()
        defer { try? dateien.removeItem(at: u) }
        let b = try blatt()
        var n = Forschernotiz(b)
        #expect(n.notieren(.vermutung, String(repeating: "a", count: 400), bei: b) == true)
        #expect(n.notieren(.vermutung, String(repeating: "a", count: 401), bei: b) == false)
        #expect(n.vermutung.count == 400)
        n.notieren(.vermutung, "Meine Adresse ist privat", bei: b)
        #expect(n.hinweis != nil)
        let m = ort(u)
        let leer = try await ablage.forscherheft(m)
        await #expect(throws: Hausablage.Fehler.inhalt) {
            try await ablage.forscherheft(m, notiz: n, nach: leer)
        }
        #expect(!dateien.fileExists(atPath: Forschermappe.ziel(in: u, profil: .fuchs).path))
    }

    @Test func nurGleicheStationImGleichenKantonErsetzenUndEinzelnLoeschen() async throws {
        let u = try ordner()
        defer { try? dateien.removeItem(at: u) }
        let m = ort(u)
        let lu = try notiz(), be = try notiz(.bern), neu = try notiz()
        let leer = try await ablage.forscherheft(m)
        let eins = try await ablage.forscherheft(m, notiz: lu, nach: leer)
        let zwei = try await ablage.forscherheft(m, notiz: be, nach: eins)
        let ersetzt = try await ablage.forscherheft(m, notiz: neu, nach: zwei)
        #expect(ersetzt.blätter == [neu, be])
        await #expect(throws: Hausablage.Fehler.konflikt) {
            try await ablage.forscherheft(m, notiz: nil, entfernen: lu.id, nach: zwei)
        }
        await #expect(throws: Hausablage.Fehler.inhalt) {
            try await ablage.forscherheft(m, notiz: nil, nach: ersetzt)
        }
        let nurBE = try await ablage.forscherheft(m, notiz: nil, entfernen: neu.id, nach: ersetzt)
        #expect(nurBE.blätter == [be])
        _ = try await ablage.forscherheft(m, notiz: nil, entfernen: be.id, nach: nurBE)
        #expect(!dateien.fileExists(atPath: Forschermappe.ziel(in: u, profil: .fuchs).path))
        await #expect(throws: Hausablage.Fehler.konflikt) {
            try await ablage.forscherheft(m, notiz: lu, nach: leer)
        }
    }

    @Test func wechselUndProfildatenLoeschenSperrenAlteFenster() async throws {
        let u = try ordner()
        defer { try? dateien.removeItem(at: u) }
        let m = ort(u), anderes = ort(u, .hase)
        let lu = try notiz(), be = try notiz(.bern)
        let leer = try await ablage.forscherheft(m)
        let alt = try await ablage.forscherheft(m, notiz: lu, nach: leer)
        var z = try Reisezeichen.laden(in: u)
        z.profil = .hase
        try z.speichern(in: u)
        await #expect(throws: Hausablage.Fehler.profil) { try await ablage.forscherheft(m) }
        let leer2 = try await ablage.forscherheft(anderes)
        #expect(leer2.blätter.isEmpty)
        await #expect(throws: Hausablage.Fehler.konflikt) {
            try await ablage.forscherheft(anderes, notiz: lu, nach: alt)
        }
        _ = try await ablage.forscherheft(anderes, notiz: be, nach: leer2)
        z.profil = .fuchs
        try z.speichern(in: u)
        try z.zumLöschenVormerken(in: u, erwartet: .fuchs)
        await #expect(throws: Hausablage.Fehler.profil) { try await ablage.forscherheft(m) }
        z = try await ablage.profildatenEntfernen(in: u, erwartet: z) { _ in }
        #expect(!dateien.fileExists(atPath: Forschermappe.ziel(in: u, profil: .fuchs).path))
        await #expect(throws: Hausablage.Fehler.konflikt) {
            try await ablage.forscherheft(m, notiz: lu, nach: alt)
        }
        z.profil = .hase
        try z.speichern(in: u)
        let rest = try await ablage.forscherheft(anderes)
        #expect(rest.blätter == [be])
    }

    @Test func beschaedigtesHeftNurBewusstEntfernenUndLinksAblehnen() async throws {
        let u = try ordner()
        defer { try? dateien.removeItem(at: u) }
        let m = ort(u)
        let pfad = Forschermappe.ziel(in: u, profil: .fuchs)
        let leer = try await ablage.forscherheft(m)
        let n = try notiz()
        let alt = try await ablage.forscherheft(m, notiz: n, nach: leer)
        let bytes = Data("kaputt".utf8)
        try bytes.write(to: pfad)
        await #expect(throws: Hausablage.Fehler.konflikt) {
            try await ablage.forscherheft(m, notiz: n, nach: alt)
        }
        let defekt = try await ablage.forscherheft(m)
        #expect(defekt.beschädigt && defekt.blätter.isEmpty)
        await #expect(throws: Hausablage.Fehler.inhalt) {
            try await ablage.forscherheft(m, notiz: n, nach: defekt)
        }
        #expect(try Data(contentsOf: pfad) == bytes)
        _ = try await ablage.forscherheft(m, notiz: nil, nach: defekt)
        let fremd = u.appendingPathComponent("fremd")
        try bytes.write(to: fremd)
        try dateien.createSymbolicLink(at: pfad, withDestinationURL: fremd)
        await #expect(throws: Hausablage.Fehler.datei) { try await ablage.forscherheft(m) }
        #expect(try Data(contentsOf: fremd) == bytes)
    }
}
