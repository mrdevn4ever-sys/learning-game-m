import AVFoundation
import Foundation
import TaskEngine
import Testing
@testable import Chnobel

/// Für Kaltstarts jeden Fall in einem eigenen Testprozess ausführen.
/// Im Gesamtlauf greifen die Fälle nacheinander auf die Tondienste zu.
@Suite(.serialized)
struct TonpfadTests {
    private func zweiAnsagen(_ texte: [String], sprachen: [String]) async throws {
        let dienst = Lesestimme()
        let auswahl = await dienst.stimme(für: sprachen)
        try Task.checkCancellation()
        let id = try #require(auswahl)
        var verschieden = Set<Data>()
        for text in texte {
            let daten = await dienst.sprachspur(text, stimmenID: id)
            try Task.checkCancellation()
            let spur = try #require(daten)
            try #require(spur.count > 44 && spur.count.isMultiple(of: 2))
            #expect(String(decoding: spur.prefix(4), as: UTF8.self) == "RIFF")
            #expect(String(decoding: spur[8..<12], as: UTF8.self) == "WAVE")
            var hörbar = 0
            for i in stride(from: 44, to: spur.count, by: 2) {
                let wert = Int16(bitPattern: UInt16(spur[i]) | (UInt16(spur[i + 1]) << 8))
                if abs(Int(wert)) > 32 { hörbar += 1 }
            }
            #expect(hörbar > 100)
            verschieden.insert(Data(spur.dropFirst(44)))
        }
        #expect(verschieden.count == 2)
    }

    private func originalUndBeleg(_ fach: Reisefach, _ klasse: Int, _ eingabe: String, _ stelle: String) throws -> [String] {
        let serie = try #require(Sprachmittlung.angebot(fach, klasse: klasse, kanton: .luzern))
        var r = try #require(Nachrichtenrunde(serie))
        r.mitlesen()
        r.prüfen(eingabe)
        var übung = try #require(r.nachhören(folge: 0))
        übung.wählen(0, bei: 0)
        übung.prüfen(bei: 0)
        let beleg = try #require(übung.beleg)
        #expect(beleg == stelle && r.aktuell.ton.contains(beleg))
        return [r.aktuell.ton, beleg]
    }

    @Test func englischeBestellungUndBerichtigung() async throws {
        let texte = try originalUndBeleg(.englisch, 4, "30 Brötchen, zwei Äpfel", "Sorry, I mean thirteen rolls")
        try await zweiAnsagen(texte, sprachen: ["en-GB", "en-US"])
    }

    @Test func franzoesischeEinladungUndGruppengroesse() async throws {
        let texte = try originalUndBeleg(.franzoesisch, 5, "Mittwoch, 16 Uhr", "six enfants")
        try await zweiAnsagen(texte, sprachen: ["fr-CH", "fr-FR"])
    }

    @Test func fragewortUndBindewortGetrenntBuchstabiert() async throws {
        let s = try #require(Lernstation.finden("FS2F.5.D.1.a"))
        let paar = try #require(Wortvergleich.für(s, ort: .luzern, klasse: 6))
        let a = try #require(paar.buchstabieren(paar.wort))
        let b = try #require(paar.buchstabieren(paar.anderes))
        #expect([a, b].contains { $0.contains("Accent grave") })
        #expect([a, b].contains { $0.contains("ohne Akzent") })
        try await zweiAnsagen([a, b], sprachen: ["de-CH", "de-DE"])
    }

    @Test func haltenUndSilbenAlsVerschiedeneAnweisungen() async throws {
        let a = try #require(Klangraster.zählweise("MU.6.B.1.c", "E---G-DC"))
        let b = try #require(Klangraster.zählweise("MU.6.A.1.1f", "EFD-G-CE"))
        #expect(a.text.contains("vier Schritte") && b.text.contains("Stimme klingt weiter"))
        try await zweiAnsagen([a.text, b.text], sprachen: ["de-CH", "de-DE"])
    }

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
        let auswahl = await dienst.reisestimmen()
        try Task.checkCancellation()
        #expect(auswahl.deutsch == stimmen[.deutsch])
        #expect(auswahl.englisch == stimmen[.englisch])
        #expect(auswahl.französisch == stimmen[.franzoesisch])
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

extension TonpfadTests {
    @Test @MainActor func uebergabeZwischenVorlesetasten() async throws {
        let gruppe = Vorlesegruppe()
        let nachricht = UUID()
        let hinweis = UUID()
        let dienst = gruppe.ton
        let angebot = await dienst.stimme(für: ["en-GB", "en-US"])
        let stimme = try #require(angebot)
        try Task.checkCancellation()
        #expect(gruppe.zuständig == nil)
        gruppe.wählen(nachricht)
        // Vor dem ersten Rückruf zur anderen Taste wechseln.
        dienst.sprich("Message", stimmenID: stimme) {}
        #expect(dienst.bearbeitet("Message", stimmenID: stimme))
        gruppe.wählen(hinweis)
        #expect(gruppe.ton === dienst)
        #expect(!dienst.bearbeitet("Message", stimmenID: stimme))
        #expect(gruppe.zuständig == hinweis)
        gruppe.stoppen(von: nachricht)
        #expect(gruppe.zuständig == hinweis)
        gruppe.stoppen(von: hinweis)
        #expect(gruppe.zuständig == nil)
    }

    @Test @MainActor func unterbruchOhneAutomatischenNeustart() {
        let gruppe = Vorlesegruppe()
        let taste = UUID()
        gruppe.wählen(taste)
        let name = AVAudioSession.interruptionNotification
        let beginn = Notification(name: name, object: nil, userInfo: [
            AVAudioSessionInterruptionTypeKey: AVAudioSession.InterruptionType.began.rawValue
        ])
        let ende = Notification(name: name, object: nil, userInfo: [
            AVAudioSessionInterruptionTypeKey: AVAudioSession.InterruptionType.ended.rawValue
        ])
        #expect(Vorlesegruppe.unterbricht(Notification(name: name, object: nil)))
        if Vorlesegruppe.unterbricht(beginn) { gruppe.stoppen() }
        #expect(gruppe.zuständig == nil)
        #expect(!Vorlesegruppe.unterbricht(ende))
        #expect(gruppe.zuständig == nil)
        gruppe.wählen(taste)
        #expect(gruppe.zuständig == taste)
        gruppe.stoppen()
    }

    @Test @MainActor func formtonEndeUndWiederholung() throws {
        var ton = Formton()
        for i in 0...4 {
            ton.tippen(i)
            let erste = try #require(ton.anfrage)
            ton.gestartet(erste)
            #expect(ton.meldeteil == i)
            ton.abschliessen(erste)
            #expect(ton.anfrage == nil && ton.meldeteil == nil)
            ton.tippen(i)
            let wieder = try #require(ton.anfrage)
            #expect(wieder != erste && wieder.teil == i)
            ton.abschliessen(erste, fehler: "Verspätet")
            #expect(ton.anfrage == wieder && ton.meldung.isEmpty)
            ton.abschliessen(wieder, fehler: "Keine Stimme")
            #expect(ton.anfrage == nil && ton.meldeteil == i && ton.meldung == "Keine Stimme")
            ton.tippen(i)
            let neu = try #require(ton.anfrage)
            #expect(neu.teil == i && ton.meldung.isEmpty)
            ton.tippen(i)
            ton.gestartet(neu)
            #expect(ton.anfrage == nil && ton.meldeteil == nil)
        }
    }
}
