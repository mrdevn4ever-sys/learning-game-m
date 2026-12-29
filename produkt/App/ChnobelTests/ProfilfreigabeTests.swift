import CryptoKit
import EvidenceKit
import Foundation
import LocalAuthentication
import Synchronization
import TaskEngine
import Testing
@testable import Chnobel

@MainActor
struct ProfilfreigabeTests {
    @MainActor private final class UnterbrocheneÜbernahme: Phase0CheckpointStorage {
        var daten: Data?
        var abbruch = true
        var übernahmen = 0

        func read() throws -> Data? {
            if abbruch, daten != nil { throw Phase0ArchiveError.checkpointUnavailable }
            return daten
        }

        func reserve(_ marker: Phase0OpeningReservation, replacing: Data?) throws {
            // Eine laufende Übernahme darf niemals eine neue Eröffnung beginnen.
            throw Phase0ArchiveError.foreignCheckpoint
        }

        func publish(_ data: Data) throws {
            übernahmen += 1
            daten = data
        }
    }

    @Test func migrationsabbruchVerwendetBeimNeustartGenauDenselbenAnker() throws {
        let basis = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        defer { try? FileManager.default.removeItem(at: basis) }
        let archiv = basis.appendingPathComponent("phase0.store")
        let marker = basis.appendingPathComponent("checkpoint-id")
        let geplant = basis.appendingPathComponent("checkpoint-id.pending")
        let alt = MemoryPhase0Checkpoint()
        let neu = UnterbrocheneÜbernahme()
        do {
            let store = try Phase0ArchiveStore(url: archiv, candidate: Phase0Session.candidate, checkpoints: alt)
            let session = try Phase0Session(store: store)
            session.digit(7)
            #expect(session.draft == "7")
        }
        var anfragen = [String]()
        func öffnen() throws -> Phase0ArchiveStore {
            try Phase0ArchiveStore.open(url: archiv, candidate: Phase0Session.candidate, profile: "original") { name in
                if name == archiv.path { return alt }
                anfragen.append(name)
                return neu
            }
        }
        #expect(throws: Phase0ArchiveError.self) { try öffnen() }
        let id = try String(contentsOf: geplant, encoding: .utf8)
        let konto = "heft.v1.original." + id
        #expect(!FileManager.default.fileExists(atPath: marker.path))
        #expect(anfragen == [konto])
        #expect(neu.daten == alt.data)
        neu.abbruch = false
        let wieder = try öffnen()
        #expect(try wieder.load()?.snapshot.draft == "7")
        #expect(anfragen == [konto, konto])
        #expect(neu.übernahmen == 1)
        #expect(try String(contentsOf: marker, encoding: .utf8) == id)
        #expect(!FileManager.default.fileExists(atPath: geplant.path))
    }

    @Test func vorgemerkteLoeschungSperrtOffenesUndNeuesRechenheft() async throws {
        let basis = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        defer { try? FileManager.default.removeItem(at: basis) }
        let ordner = basis.appendingPathComponent("vogel", isDirectory: true)
        let archiv = ordner.appendingPathComponent("phase0.store")
        let vault = MemoryPhase0Checkpoint()
        func öffnen() throws -> Phase0ArchiveStore {
            try Phase0ArchiveStore.open(url: archiv, candidate: Phase0Session.candidate, profile: "vogel") { _ in vault }
        }
        var zeichen = Reisezeichen()
        zeichen.profil = .vogel
        do {
            let store = try öffnen()
            let session = try Phase0Session(store: store)
            let vorher = try #require(vault.data)
            try zeichen.speichern(in: basis)
            try zeichen.zumLöschenVormerken(in: basis, erwartet: .vogel)
            #expect(throws: Phase0ArchiveError.self) { try öffnen() }
            #expect(throws: Phase0ArchiveError.self) { try store.load() }
            #expect(throws: Phase0ArchiveError.self) { try store.save(request: session.request, draft: "9") }
            #expect(vault.data == vorher)
        }
        let id = try String(contentsOf: ordner.appendingPathComponent("checkpoint-id"), encoding: .utf8)
        let konten = Mutex(Set<String>())
        _ = try await Reiseablage.gemeinsam.profildatenEntfernen(in: basis, erwartet: zeichen) { name in
            konten.withLock { _ = $0.insert(name) }
        }
        let erwartet: Set<String> = [archiv.path, "heft.v1.vogel." + id]
        #expect(konten.withLock { $0 } == erwartet)
        #expect(!FileManager.default.fileExists(atPath: archiv.path))
    }

    @Test func abgebrocheneFreigabeErlaubtKeineAktion() async {
        let kontext = LAContext()
        kontext.interactionNotAllowed = true
        kontext.invalidate()
        let erlaubt = await Gerätecode.erlaubt("Abbruchprobe", kontext: kontext)
        #expect(!erlaubt)
    }

    @Test func rechenentwurfImTemporaerenProfilWirdEntfernt() async throws {
        let basis = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        defer { try? FileManager.default.removeItem(at: basis) }
        let ordner = basis.appendingPathComponent("hase", isDirectory: true)
        let archiv = ordner.appendingPathComponent("phase0.store")
        let marker = ordner.appendingPathComponent("checkpoint-id")
        do {
            let store = try Phase0ArchiveStore.open(url: archiv, candidate: Phase0Session.candidate,
                                                    profile: "hase") { _ in MemoryPhase0Checkpoint() }
            let session = try Phase0Session(store: store)
            session.digit(7)
            #expect(session.draft == "7")
            #expect(try store.load() != nil)
        }
        let id = try String(contentsOf: marker, encoding: .utf8)
        var zeichen = Reisezeichen()
        zeichen.profil = .hase
        zeichen.seiten[.hase] = .rechnen
        try zeichen.speichern(in: basis)
        try zeichen.zumLöschenVormerken(in: basis, erwartet: .hase)
        // Nur der künstliche Speicher wird verwendet. Kein Systemschlüsselbund.
        let neu = try await Reiseablage.gemeinsam.profildatenEntfernen(in: basis, erwartet: zeichen) { name in
            #expect(name == "heft.v1.hase." + id || name == archiv.path)
        }
        #expect(neu.seiten[.hase] == nil)
        #expect(!FileManager.default.fileExists(atPath: archiv.path))
        #expect(!FileManager.default.fileExists(atPath: marker.path))
    }
}

@MainActor
struct AblagemessungTests {
    @Test func betriebsprobeReiseheft() async throws {
        let fm = FileManager.default
        let basis = fm.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        try fm.createDirectory(at: basis, withIntermediateDirectories: false)
        defer { try? fm.removeItem(at: basis) }
        let profil = Bildprofil.fuchs.rawValue
        let datei = basis.appendingPathComponent("Lernreise", isDirectory: true)
            .appendingPathComponent(profil + ".json")
        func speicher() throws -> Reisespeicher {
            try Reisespeicher(basis: basis, profileID: profil) {
                Data(SHA256.hash(data: $0)).base64EncodedString()
            }
        }

        let dienst = Reiseablage.gemeinsam
        let ort = try speicher()
        var heft = try await dienst.laden(ort)
        try #require(heft == Lernreise())
        try #require(!fm.fileExists(atPath: datei.path))
        var züge = [Lernreise.Aktion]()
        for i in 0..<20 {
            züge.append(i.isMultiple(of: 2) ? .klassenmathe : .fachrunde(.deutsch))
            for j in 0..<3 {
                züge.append(contentsOf: [.wählen(j % 2), .prüfen, .weiter])
            }
            züge.append(.beenden)
        }
        züge += [.klassenmathe, .tipp, .wählen(1), .beenden]
        try #require(züge.count == 224)
        let uhr = ContinuousClock()
        var zeiten = [Duration]()
        var anfang = 0
        for (i, zug) in züge.enumerated() {
            try Task.checkCancellation()
            var neu = heft
            let erlaubt = neu.anwenden(zug, zeit: 1_750_000_000 + Int64(i))
            try #require(erlaubt)
            let start = uhr.now
            try await dienst.sichern(ort, neu: neu, nach: heft)
            zeiten.append(start.duration(to: uhr.now))
            heft = neu
            if i == 0 { anfang = try Data(contentsOf: datei).count }
        }
        let info = try datei.resourceValues(forKeys: [.isRegularFileKey, .fileSizeKey])
        let bytes = try #require(info.fileSize)
        let inhalt = try Data(contentsOf: datei)
        try #require(info.isRegularFile == true && anfang > 0 && bytes > anfang)
        try #require(bytes == inhalt.count && heft.verlauf.count == 60)
        var laden = [Duration]()
        var wieder = Lernreise()
        for _ in 1...5 {
            try Task.checkCancellation()
            let start = uhr.now
            wieder = try await dienst.laden(speicher())
            laden.append(start.duration(to: uhr.now))
            try #require(wieder == heft)
        }
        let pause = try #require(wieder.pause(fach: .mathematik))
        try #require(pause.tipp && pause.wahl == 1 && pause.abgabe == nil)
        try #require(wieder.weiterlernen.first?.weg == Weiterstelle.Weg.runde(pause.nummer))
        let fortgesetzt = wieder.anwenden(.fortsetzen(pause.nummer), zeit: 1_750_000_224)
        try #require(fortgesetzt && wieder.runde == pause)
        try await dienst.sichern(speicher(), neu: wieder, nach: heft)
        let offen = try await dienst.laden(speicher())
        try #require(offen == wieder && offen.verlauf.count == 60)
        try #require(offen.weiterlernen.isEmpty)
        try Task.checkCancellation()
        for (i, zeit) in zeiten.enumerated() { Betriebswert.zeit("sichern", i + 1, zeit) }
        for (i, zeit) in laden.enumerated() { Betriebswert.zeit("lesen", i + 1, zeit) }
        Betriebswert.zeile("datei", 1, Int64(bytes))
    }
}
