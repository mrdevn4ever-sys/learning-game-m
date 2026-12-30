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

    @Test func beispielErstNachDerSpurUndNurFuerDiesesBlatt() throws {
        let id = Stationsjournal.Kennung("NMG.1.1.a", .luzern, 1)
        var reise = Lernreise()
        _ = reise.anwenden(.profil(.luzern, 1), zeit: 100)
        let token = UUID()
        try #require(reise.anwenden(.stationV1(id, .forschen(token)), zeit: 100) == true)
        let verdeckt = try #require(reise.stationen.blatt(.luzern, id.code))
        #expect(Spurvergleich(verdeckt, befundZweitens: false, planZweitens: false) == nil)
        try #require(reise.anwenden(.stationV1(id, .aufdecken(.notiz)), zeit: 101) == true)
        let offen = try #require(reise.stationen.blatt(.luzern, id.code))
        let probe = try #require(Spurvergleich(offen, befundZweitens: true, planZweitens: false))
        #expect(probe.lesetext(verdeckt) == nil)
        let fremd = try blatt(.bern)
        #expect(probe.passt(fremd) == false)
        var neu = Lernreise()
        _ = neu.anwenden(.profil(.luzern, 1), zeit: 100)
        try #require(neu.anwenden(.stationV1(id, .forschen(UUID())), zeit: 100) == true)
        try #require(neu.anwenden(.stationV1(id, .aufdecken(.notiz)), zeit: 101) == true)
        let anders = try #require(neu.stationen.blatt(.luzern, id.code))
        #expect(probe.lesetext(anders) == nil)
        try #require(reise.anwenden(.stationV1(id, offen.frageAufruf), zeit: 102) == true)
        let prüfung = try #require(reise.stationen.blatt(.luzern, id.code))
        #expect(probe.lesetext(prüfung) == nil)
        #expect(Spurvergleich(prüfung, befundZweitens: true, planZweitens: true) == nil)
    }

    @Test func erfundeneBeispieleFuerJedeForschungsstationInBeidenKantonen() throws {
        let liste = Lernstation.liste(.nmg) + Lernstation.liste(.informatik)
        try #require(liste.count == 392 && Set(liste.map(\.code)).count == 392)
        try #require(Spurvergleich.beispiele.count == 41)
        var benutzt = Set<String>()
        for s in liste {
            let fall = try #require(Spurvergleich.beispiel(s))
            benutzt.insert(fall.id)
            #expect(fall.spur != s.befund)
            #expect(fall.erkannt != fall.idee && fall.abweg != fall.plan)
            for k in Reisekanton.allCases {
                var buch = Stationsjournal()
                let id = Stationsjournal.Kennung(s.code, k, 1)
                let ok = buch.anwenden(id, .forschen(UUID()), kanton: k, klasse: s.klasse, zeit: 100)
                try #require(ok)
                let auf = buch.anwenden(id, .aufdecken(.ausgelassen), kanton: k, klasse: s.klasse, zeit: 101)
                try #require(auf)
                let b = try #require(buch.blatt(k, s.code))
                let vorher = buch
                for i in 0...1 {
                    for j in 0...1 {
                        var p = try #require(Spurvergleich(b, befundZweitens: i == 1, planZweitens: j == 1))
                        #expect(p.antworten[i] == fall.erkannt)
                        #expect(p.tipp == nil && p.rückmeldung == nil)
                        #expect(p.lesetext(b)?.contains(fall.plan) == false)
                        p.wählen(i)
                        p.prüfen()
                        try #require(p.passtZurFrage)
                        p.weiter()
                        try #require(p.schritt == .untersuchen)
                        #expect(p.antworten[j] == fall.plan)
                        #expect(p.lesetext(b)?.contains(fall.grund) == false)
                        p.wählen(j)
                        p.prüfen()
                        try #require(p.rückmeldung == fall.grund)
                        p.weiter()
                        #expect(p.schritt == .anwenden && p.antworten.isEmpty)
                        let quelle = try #require(s.befund)
                        #expect(p.zurückZumBlatt(b)?.hasPrefix(quelle) == true)
                        #expect(p.lesetext(b)?.contains(fall.grund) == false)
                    }
                }
                #expect(buch == vorher)
            }
        }
        #expect(benutzt.count == 41)
        #expect(Lernstation.liste(.mathematik).allSatisfy { Spurvergleich.beispiel($0) == nil })
    }

    @Test func erstNachEigenemVersuchDieNaechsteFrageUndDenGrundAnzeigen() throws {
        for urteil in Forschervergleich.allCases {
            var buch = Stationsjournal()
            let id = Stationsjournal.Kennung("NMG.1.1.a", .luzern, 1)
            for zug: Stationsjournal.Schritt in [.forschen(UUID()), .aufdecken(.ohneText), .einschätzen(urteil)] {
                let ok = buch.anwenden(id, zug, kanton: .luzern, klasse: 1, zeit: 100)
                try #require(ok)
            }
            let b = try #require(buch.blatt(.luzern, id.code))
            var notiz = Forschernotiz(b)
            #expect(notiz.notieren(.erklärung, "Privater Entwurf im Heft", bei: b) == true)
            var p = try #require(Spurvergleich(b, befundZweitens: false, planZweitens: true))
            for i in [0, 1] {
                let anfang = p
                p.wählen(-1)
                p.wählen(2)
                p.prüfen()
                p.weiter()
                #expect(p == anfang)
                #expect(p.zurückZumBlatt(b) == nil)
                #expect(p.lesetext(b)?.contains(notiz.erklärung) == false)
                p.wählen(1 - i)
                p.prüfen()
                #expect(!p.passtZurFrage && p.rückmeldung != nil)
                let gesehen = p
                p.helfen()
                p.wählen(i)
                p.prüfen()
                #expect(p == gesehen)
                p.weiter()
                #expect(p.schritt == anfang.schritt && p.auswahl == nil)
                #expect(p.tipp != nil && p.rückmeldung == nil)
                p.wählen(i)
                p.prüfen()
                #expect(p.passtZurFrage)
                p.weiter()
                #expect(p.auswahl == nil && p.tipp == nil)
            }
            let ende = p
            p.wählen(1)
            p.helfen()
            p.prüfen()
            p.weiter()
            #expect(p == ende)
            let text = try #require(p.lesetext(b))
            #expect(!text.contains(notiz.erklärung))
            switch urteil {
            case .passt: #expect(text.contains("zu deiner Idee passen"))
            case .ändern: #expect(text.contains("verändert"))
            case .offen: #expect(text.contains("Wie würdest du es prüfen"))
            }
        }
    }

}
