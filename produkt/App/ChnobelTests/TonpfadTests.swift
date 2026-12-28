import Foundation
import TaskEngine
import Testing
@testable import Chnobel

/// Für Kaltstarts jeden Fall in einem eigenen Testprozess ausführen.
/// Im Gesamtlauf greifen die Fälle nacheinander auf die Tondienste zu.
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

    @Test func abbruchVorSyntheseErzeugtKeineStartbestaetigung() async throws {
        let dienst = Lesestimme()
        let storniert = Task.detached {
            withUnsafeCurrentTask { aufgabe in aufgabe?.cancel() }
            let sprache = await dienst.sprich("Wer malt?", stimmenID: "nicht-verwendet")
            let musik = await dienst.spielen { Data() }
            return [sprache, musik]
        }
        let starts = await storniert.value
        try Task.checkCancellation()
        #expect(starts == [false, false])
    }

    @Test func getrennteSprachspurenFuerAuftragLesetextUndAntworten() async throws {
        let dienst = Lesestimme()
        let namen: [Reisefach: [String]] = [
            .deutsch: ["de-CH", "de-DE"], .englisch: ["en-GB", "en-US"], .franzoesisch: ["fr-CH", "fr-FR"]
        ]
        var stimmen = [Reisefach: String]()
        for (fach, codes) in namen {
            let kennung = await dienst.stimme(für: codes)
            try Task.checkCancellation()
            let id: String = try #require(kennung, "Systemstimme für \(fach.titel) fehlt.")
            stimmen[fach] = id
        }
        let aufgaben: [(String, [Kartenstimme.Teil])] = [
            ("deutsch-1-spur-v1", [.auftrag, .lesetext, .erste, .zweite, .dritte]),
            ("englisch-3-farbe-v1", [.lesetext]), ("franzoesisch-5-menge-v1", [.lesetext])
        ]
        var spuren = Set<Data>()
        for (id, teile) in aufgaben {
            let karte = try #require(ReiseKarten.aktuell.first { $0.id == id })
            for teil in teile {
                let feld = try #require(karte.lesefelder(tipp: false).first { $0.id == teil })
                let stimme = try #require(stimmen[feld.sprache])
                let daten = await dienst.sprachspur(feld.gesprochen, stimmenID: stimme)
                try Task.checkCancellation()
                let spur = try #require(daten)
                try #require(spur.count > 44 && spur.count.isMultiple(of: 2))
                #expect(String(decoding: spur.prefix(4), as: UTF8.self) == "RIFF")
                var bewegt = 0
                for i in stride(from: 44, to: spur.count, by: 2) {
                    let wert = Int16(bitPattern: UInt16(spur[i]) | (UInt16(spur[i + 1]) << 8))
                    if abs(Int(wert)) > 32 { bewegt += 1 }
                }
                #expect(bewegt > 100)
                #expect(!spuren.contains(spur))
                spuren.insert(spur)
            }
        }
        #expect(spuren.count == 7)
    }

    @Test func musikMitZweiStartsOhneStimme() async throws {
        let dienst = Lesestimme()
        let beispiel = try #require(Musikbeispiel.beispiel(id: "musik-1-klang-v1"))
        let ersterStart = await dienst.spielen { beispiel.wav }
        let zweiterStart = await dienst.spielen { beispiel.wav }
        await Task.detached(priority: .medium) { await dienst.stoppe() }.value
        // Ein abgebrochener Wiedergabeauftrag meldet keinen Abspielfehler.
        // Daraus darf keine Startbestätigung entstehen.
        try Task.checkCancellation()
        #expect(ersterStart)
        #expect(zweiterStart)
    }

    /// Für den Einzelversuch einen eigenen Testprozess verwenden. Die
    /// Systemstimmen können auch nach einem Prozesswechsel gepuffert sein.
    @Test func betriebsprobeLesetippUndMusik() async throws {
        let text = Leseprobe.Aufgabe.maus.tipp
        let klang = try #require(Musikbeispiel.beispiel(id: "musik-1-klang-v1"))
        let uhr = ContinuousClock()
        for nr in 1...5 {
            let dienst = Lesestimme()
            let beginn = uhr.now
            let id = try await deutscheStimme(dienst)
            let erster = await dienst.sprich(text, stimmenID: id)
            let einfach = uhr.now
            let wieder = erster ? await dienst.sprich(text, stimmenID: id) : false
            let doppelt = uhr.now
            await Task.detached(priority: .medium) { await dienst.stoppe() }.value
            try Task.checkCancellation()
            try #require(erster && wieder)
            let vorMusik = uhr.now
            let musik = await dienst.spielen { klang.wav }
            let ende = uhr.now
            await Task.detached(priority: .medium) { await dienst.stoppe() }.value
            try Task.checkCancellation()
            try #require(musik)
            Betriebswert.zeit("stimme", nr, beginn.duration(to: einfach))
            Betriebswert.zeit("wiederholen", nr, einfach.duration(to: doppelt))
            Betriebswert.zeit("musik", nr, vorMusik.duration(to: ende))
        }
    }
}

/// Nur im Testziel. Das Protokoll enthält ausschliesslich den Namen der
/// Messung, Plattform, eine laufende Position und eine ganze Zahl.
enum Betriebswert {
    static func zeit(_ art: String, _ nr: Int, _ dauer: Duration) {
        let (s, a) = dauer.components
        let us = s * 1_000_000 + (a + 999_999_999_999) / 1_000_000_000_000
        zeile(art, nr, us)
    }

    static func zeile(_ art: String, _ nr: Int, _ wert: Int64) {
        #if targetEnvironment(simulator)
        let plattform = "simulator"
        #else
        let plattform = "geraet"
        #endif
        print("ChnobelBetrieb1|\(plattform)|\(art)|\(nr)|\(wert)")
    }
}
