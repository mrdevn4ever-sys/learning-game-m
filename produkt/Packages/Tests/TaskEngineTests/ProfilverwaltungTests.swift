import Foundation
import Synchronization
import Testing
@testable import TaskEngine

@MainActor
struct ProfilverwaltungTests {
    private func ordner() throws -> URL {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        return url
    }

    @Test func altesLesezeichenBleibtLesbarUndVeralteteAnsichtVerliert() throws {
        let basis = try ordner()
        defer { try? FileManager.default.removeItem(at: basis) }
        let alt = #"{"profil":"hase","seiten":["hase","lesen","original","rechnen"],"wege":["hase","zug"]}"#
        try Data(alt.utf8).write(to: basis.appendingPathComponent("lesezeichen-v1.json"))
        var zeichen = try Reisezeichen.laden(in: basis)
        #expect(zeichen.profil == .hase)
        #expect(zeichen.seiten[.fuchs] == .rechnen)
        #expect(zeichen.weg == .zug)
        #expect(!zeichen.wechselGeschützt)
        var zweitesFenster = zeichen
        zeichen.familienschutz = true
        try zeichen.speichern(in: basis)
        #expect(zeichen.wechselGeschützt)
        #expect(throws: Reisezeichen.Fehler.self) { try zweitesFenster.speichern(in: basis) }
        #expect(throws: Reisezeichen.Fehler.self) {
            try zweitesFenster.zumLöschenVormerken(in: basis, erwartet: .hase)
        }
        #expect(try Reisezeichen.laden(in: basis) == zeichen)
    }

    @Test func einZeitlimitSchuetztAuchDenRueckweg() throws {
        var zeichen = Reisezeichen()
        zeichen.zeit.grenze = .fünf
        zeichen.profil = .vogel
        #expect(zeichen.zeit.grenze == .unbegrenzt)
        #expect(zeichen.wechselGeschützt)
        zeichen.profil = .fuchs
        zeichen.zeit.grenze = .unbegrenzt
        #expect(!zeichen.wechselGeschützt)
    }

    @Test func gespeicherteSpielstaendeSindNachDemLoeschenWiederLeer() async throws {
        let basis = try ordner()
        defer { try? FileManager.default.removeItem(at: basis) }
        var zeichen = Reisezeichen()
        zeichen.profil = .hase
        try zeichen.speichern(in: basis)
        let id = zeichen.profil.rawValue
        let reise = try Reisespeicher(basis: basis, profileID: id) { $0.base64EncodedString() }
        let lese = try Lesespeicher(basis: basis, profileID: id) { $0.base64EncodedString() }
        let praxis = try Praxisheft(basis: basis, profileID: id)
        var heft = Lernreise()
        heft.anwenden(.klassenmathe)
        try reise.speichern(heft, nach: Lernreise())
        var karte = Leseprobe()
        karte.zeigeTipp()
        try lese.speichern(karte, nach: Leseprobe())
        var plan = Praxisprobe()
        for zeichen in [Praxisprobe.Zeichen.hand, .faust, .hand] { plan.anhaengen(zeichen) }
        plan.pruefen()
        plan.abschliessen(.vorgestellt)
        let notiz = try #require(plan.eintrag)
        try praxis.aendern(von: nil, zu: notiz)
        #expect(try reise.laden() == heft)
        #expect(try lese.laden() == karte)
        #expect(try praxis.lesen() == notiz)
        try zeichen.zumLöschenVormerken(in: basis, erwartet: .hase)
        _ = try await Reiseablage.gemeinsam.profildatenEntfernen(in: basis, erwartet: zeichen) { _ in }
        #expect(try reise.laden() == Lernreise())
        #expect(try lese.laden() == Leseprobe())
        #expect(try praxis.lesen() == nil)
    }

    @Test func verspaeteterErsterSchrittDarfGeloeschtesJournalNichtNeuAnlegen() async throws {
        let basis = try ordner()
        defer { try? FileManager.default.removeItem(at: basis) }
        let alt = try Reisespeicher(basis: basis, profileID: "original") { $0.base64EncodedString() }
        let andere = try Reisespeicher(basis: basis, profileID: "hase") { $0.base64EncodedString() }
        var ersterSchritt = Lernreise()
        ersterSchritt.anwenden(.klassenmathe)
        var zeichen = Reisezeichen()
        try zeichen.zumLöschenVormerken(in: basis, erwartet: .fuchs)
        let queue = Reiseablage.gemeinsam
        _ = try await queue.profildatenEntfernen(in: basis, erwartet: zeichen) { _ in }
        await #expect(throws: Reisespeicher.Fehler.geändert) {
            try await queue.sichern(alt, neu: ersterSchritt, nach: Lernreise())
        }
        try await queue.sichern(andere, neu: ersterSchritt, nach: Lernreise())
        let neu = try Reisespeicher(basis: basis, profileID: "original") { $0.base64EncodedString() }
        try await queue.sichern(neu, neu: ersterSchritt, nach: Lernreise())
        try await queue.löschen(neu, erwartet: ersterSchritt)
        await #expect(throws: Reisespeicher.Fehler.geändert) {
            try await queue.sichern(neu, neu: ersterSchritt, nach: Lernreise())
        }
        #expect(try neu.laden() == Lernreise())
        #expect(try andere.laden() == ersterSchritt)
    }

    private func dateien(_ profil: Bildprofil, in basis: URL) -> [URL] {
        let id = profil.rawValue
        let hex: String = switch profil {
        case .fuchs: "6f726967696e616c"
        case .hase: "68617365"
        case .vogel: "766f67656c"
        }
        let archiv = profil == .fuchs ? basis : basis.appendingPathComponent(id)
        return ["Lernreise/" + id, "Leseprobe/" + id, "Praxisprobe/" + hex].map {
            basis.appendingPathComponent($0 + ".json")
        } + ["phase0.store", "phase0.store-shm", "phase0.store-wal", "phase0.store-journal", "checkpoint-id"].map {
            archiv.appendingPathComponent($0)
        }
    }

    @Test func nurGewaehltesProfilMitAllenHeftseitenEntfernen() async throws {
        #expect(Set(Bildprofil.allCases) == [.fuchs, .hase, .vogel])
        for profil in Bildprofil.allCases {
            try await prüfeLöschung(ziel: profil)
        }
    }

    private func prüfeLöschung(ziel: Bildprofil) async throws {
        let basis = try ordner()
        defer { try? FileManager.default.removeItem(at: basis) }
        var zeichen = Reisezeichen()
        var testdaten = [URL: Data]()
        for figur in Bildprofil.allCases {
            zeichen.profil = figur
            zeichen.weg = .schiff
            zeichen.seiten[figur] = .zeigen
            zeichen.zeit.grenze = .zehn
            for url in dateien(figur, in: basis) { testdaten[url] = Data(UUID().uuidString.utf8) }
        }
        for name in ["notebook.store", "notebook.store-wal", "Lernreise/hase.json.bak", "vogel/anderes"] {
            testdaten[basis.appendingPathComponent(name)] = Data("unverändert".utf8)
        }
        for (url, daten) in testdaten {
            try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
            try daten.write(to: url)
        }
        zeichen.profil = ziel
        zeichen.familienschutz = true
        try zeichen.speichern(in: basis)
        let ziele = dateien(ziel, in: basis)
        let marke = try #require(ziele.last)
        let id = try String(contentsOf: marke, encoding: .utf8)
        let konten: Set<String> = [ziele[3].path, "heft.v1." + ziel.rawValue + "." + id]
        let protokoll = Mutex<Set<String>>([])
        try zeichen.zumLöschenVormerken(in: basis, erwartet: ziel)
        #expect(try Reisezeichen.laden(in: basis).löschauftrag == ziel)
        let neu = try await Reiseablage.gemeinsam.profildatenEntfernen(in: basis, erwartet: zeichen) { konto in
            protokoll.withLock { _ = $0.insert(konto) }
        }
        #expect(protokoll.withLock { $0 } == konten)
        #expect(try Reisezeichen.laden(in: basis) == neu)
        #expect(neu.löschauftrag == nil)
        #expect(neu.familienschutz)
        #expect(neu.profil == ziel)
        #expect(neu.zeit == Reisezeit())
        #expect(neu.weg == nil)
        #expect(neu.seiten[ziel] == nil)
        for figur in Bildprofil.allCases where figur != ziel {
            var andere = neu
            andere.profil = figur
            #expect(andere.zeit.grenze == .zehn)
            #expect(andere.weg == .schiff)
            #expect(andere.seiten[figur] == .zeigen)
        }
        for (url, daten) in testdaten {
            if ziele.contains(url) { #expect(!FileManager.default.fileExists(atPath: url.path)) }
            else { #expect(try Data(contentsOf: url) == daten) }
        }
    }

    @Test func abbruchImSchluesselbundErlaubtNurBestaetigteWiederaufnahme() async throws {
        let basis = try ordner()
        defer { try? FileManager.default.removeItem(at: basis) }
        var zeichen = Reisezeichen()
        zeichen.seiten[.fuchs] = .lesen
        try zeichen.speichern(in: basis)
        let marke = basis.appendingPathComponent("checkpoint-id")
        let id = UUID().uuidString
        try Data(id.utf8).write(to: marke)
        let archiv = basis.appendingPathComponent("phase0.store")
        try Data("Test".utf8).write(to: archiv)
        #expect(throws: Reisezeichen.Fehler.self) { try zeichen.zumLöschenVormerken(in: basis, erwartet: .vogel) }
        await #expect(throws: Reisezeichen.Fehler.self) {
            _ = try await Reiseablage.gemeinsam.profildatenEntfernen(in: basis, erwartet: zeichen) { _ in }
        }
        #expect(try Data(contentsOf: archiv) == Data("Test".utf8))
        try zeichen.zumLöschenVormerken(in: basis, erwartet: .fuchs)
        await #expect(throws: CocoaError.self) {
            _ = try await Reiseablage.gemeinsam.profildatenEntfernen(in: basis, erwartet: zeichen) { konto in
                if konto.hasPrefix("heft.") { throw CocoaError(.fileWriteNoPermission) }
            }
        }
        #expect(!FileManager.default.fileExists(atPath: archiv.path))
        #expect(try String(contentsOf: marke, encoding: .utf8) == id)
        var geladen = try Reisezeichen.laden(in: basis)
        #expect(geladen.löschauftrag == .fuchs)
        #expect(throws: Reisezeichen.Fehler.self) { try geladen.speichern(in: basis) }
        try geladen.zumLöschenVormerken(in: basis, erwartet: .fuchs)
        let neu = try await Reiseablage.gemeinsam.profildatenEntfernen(in: basis, erwartet: geladen) { _ in }
        #expect(neu.löschauftrag == nil)
        #expect(neu.seiten[.fuchs] == nil)
        #expect(!FileManager.default.fileExists(atPath: marke.path))
    }

    @Test func fremdePfadeUndUnklareAnkerStoppenVorErsterAenderung() throws {
        let basis = try ordner()
        defer { try? FileManager.default.removeItem(at: basis) }
        var zeichen = Reisezeichen()
        let fremd = basis.appendingPathComponent("hase", isDirectory: true)
        try FileManager.default.createDirectory(at: fremd, withIntermediateDirectories: true)
        let ziel = basis.appendingPathComponent("Lernreise")
        try FileManager.default.createSymbolicLink(at: ziel, withDestinationURL: fremd)
        #expect(throws: Reisezeichen.Fehler.self) { try zeichen.zumLöschenVormerken(in: basis, erwartet: .fuchs) }
        try FileManager.default.removeItem(at: ziel)
        try Data("fremder Anker".utf8).write(to: basis.appendingPathComponent("checkpoint-id"))
        #expect(throws: Reisezeichen.Fehler.self) { try zeichen.zumLöschenVormerken(in: basis, erwartet: .fuchs) }
        #expect(try Reisezeichen.laden(in: basis) == Reisezeichen())
    }
}
