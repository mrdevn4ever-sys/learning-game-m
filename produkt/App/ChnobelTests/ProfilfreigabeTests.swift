import EvidenceKit
import Foundation
import LocalAuthentication
import TaskEngine
import Testing
@testable import Chnobel

@MainActor
struct ProfilfreigabeTests {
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
