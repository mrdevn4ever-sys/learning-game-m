import Foundation
import TaskEngine
import Testing
@testable import Chnobel

/// Für Kaltstarts jeden Fall in einem eigenen Testprozess ausführen.
/// Im Gesamtlauf greifen die drei Fälle nacheinander auf die Tondienste zu.
@Suite(.serialized)
struct TonpfadTests {
    private func deutscheStimme(_ dienst: Lesestimme) async throws -> String {
        let auswahl = await dienst.stimme(für: ["de-CH", "de-DE"])
        try Task.checkCancellation()
        let kennung = try #require(auswahl, "Die Probe benötigt eine installierte deutsche Systemstimme.")
        try #require(!kennung.isEmpty)
        return kennung
    }

    @Test func stimmenwahlOhneSynthese() async throws {
        _ = try await deutscheStimme(Lesestimme())
    }

    @Test func lesetippAlsWavOhnePlayer() async throws {
        let dienst = Lesestimme()
        let id = try await deutscheStimme(dienst)
        let spur = await dienst.sprachspur(Leseprobe.Aufgabe.maus.tipp, stimmenID: id)
        try Task.checkCancellation()
        let daten = try #require(spur, "Der Lesetipp lieferte keine Tonspur.")
        let bytes = Array(daten)
        try #require(bytes.count > 44)
        try #require(bytes.count.isMultiple(of: 2))

        // Das App-Format ist ein einzelner PCM-Block mit 16 Bit pro Monosample.
        func u16(_ i: Int) -> Int {
            Int(bytes[i]) | (Int(bytes[i + 1]) << 8)
        }
        func u32(_ i: Int) -> Int {
            u16(i) | (u16(i + 2) << 16)
        }
        #expect(String(decoding: bytes[0..<4], as: UTF8.self) == "RIFF")
        #expect(u32(4) == bytes.count - 8)
        #expect(String(decoding: bytes[8..<16], as: UTF8.self) == "WAVEfmt ")
        #expect(u32(16) == 16)
        #expect(u16(20) == 1)
        #expect(u16(22) == 1)
        let rate = u32(24)
        try #require((8_000...96_000).contains(rate))
        #expect(u32(28) == 2 * rate)
        #expect(u16(32) == 2)
        #expect(u16(34) == 16)
        #expect(String(decoding: bytes[36..<40], as: UTF8.self) == "data")
        #expect(u32(40) == bytes.count - 44)

        // Stille, ein konstanter Pegel oder ein einzelner Impuls reichen nicht.
        let samples = (bytes.count - 44) / 2
        #expect(samples >= rate / 2)
        #expect(samples <= 60 * rate)
        var positiv = 0
        var negativ = 0
        for i in stride(from: 44, to: bytes.count, by: 2) {
            let wert = Int16(truncatingIfNeeded: u16(i))
            if wert > 32 { positiv += 1 }
            if wert < -32 { negativ += 1 }
        }
        #expect(positiv >= rate / 100)
        #expect(negativ >= rate / 100)
    }

    @Test func musikMitZweiStartsOhneStimme() async throws {
        let dienst = Lesestimme()
        let beispiel = try #require(Musikbeispiel.beispiel(id: "musik-1-klang-v1"))
        let ersterStart = await dienst.spielen { beispiel.wav }
        let zweiterStart = await dienst.spielen { beispiel.wav }
        await dienst.stoppe()
        // Ein abgebrochener Wiedergabeauftrag meldet keinen Abspielfehler.
        // Daraus darf keine Startbestätigung entstehen.
        try Task.checkCancellation()
        #expect(ersterStart)
        #expect(zweiterStart)
    }
}
