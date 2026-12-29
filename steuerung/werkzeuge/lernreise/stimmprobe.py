"""Einzelprobe mit synthetischem Sprachdienst. Kein AVFoundation-Nachweis."""
from pathlib import Path
import subprocess
from tempfile import TemporaryDirectory

ROOT = Path(__file__).resolve().parents[3]
QUELLE = ROOT / "produkt/App/Chnobel/Views/LeseprobeView.swift"
TEXT = QUELLE.read_text(encoding="utf-8")
anfang = "actor Lesestimme {"
if TEXT.count(anfang) != 1:
    raise ValueError("Sprachdienst fehlt oder ist nicht eindeutig")
actor = TEXT[TEXT.index(anfang):]

# Beide Methoden unverändert aus der Wortkarte verwenden. Nur die umliegende
# SwiftUI-Ansicht und die Apple-Tondienste werden hier durch Testdaten ersetzt.
karte = (QUELLE.parent / "WortkartenView.swift").read_text(encoding="utf-8")
sprechen = "    private func sprechen(_ text: String?) {"
stoppen = '    private func stoppen() { ton.stoppe(); wiedergabe = nil; status = "" }'
if karte.count(sprechen) != 1 or karte.count(stoppen) != 1:
    raise ValueError("Wortkartensteuerung nicht eindeutig")
methoden = karte[karte.index(sprechen):karte.index(stoppen, karte.index(sprechen)) + len(stoppen)]

mock='''
import Foundation
import Dispatch
import Synchronization
final class AVSpeechSynthesisVoice {
    enum Quality { case `default`, enhanced }
    let identifier: String
    var language: String { String(identifier.prefix(5)) }
    var voiceTraits: [Int] { identifier.hasSuffix("-privat") ? [1] : [] }
    var quality: Quality { identifier.hasSuffix("-extra") ? .enhanced : .default }
    static let abrufe = Mutex(0)
    static let angebot = Mutex(["de-DE", "de-CH-privat", "de-CH-extra", "de-CH", "en-US", "fr-FR"])
    static func speechVoices() -> [AVSpeechSynthesisVoice] {
        abrufe.withLock { $0 += 1 }
        return angebot.withLock { $0 }.compactMap {
            AVSpeechSynthesisVoice(identifier: $0)
        }
    }
    init?(identifier: String) {
        guard !identifier.isEmpty else { return nil }
        self.identifier = identifier
    }
}
let AVSpeechUtteranceDefaultSpeechRate = Float(0.5)
final class AVSpeechUtterance {
    var voice: AVSpeechSynthesisVoice?
    var rate: Float = 0
    let string: String
    init(string: String) { self.string = string }
}
class AVAudioBuffer {}
final class AVAudioPCMBuffer: AVAudioBuffer {
    struct Format {
        let channelCount = 1
        let sampleRate: Double
    }
    let format: Format
    let frameLength: UInt32
    let floatChannelData: UnsafePointer<UnsafeMutablePointer<Float>>?
    var int16ChannelData: UnsafePointer<UnsafeMutablePointer<Int16>>? { nil }
    init(_ ptr: UnsafePointer<UnsafeMutablePointer<Float>>?, rate: Double = 22050, anzahl: UInt32 = 4) {
        format = Format(sampleRate: rate)
        frameLength = ptr == nil ? 0 : anzahl
        floatChannelData = ptr
    }
}
protocol AVSpeechSynthesizerDelegate: AnyObject {
    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance)
    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance)
}
final class AVSpeechSynthesizer {
    static let schreibpause = DispatchSemaphore(value: 0)
    static let zurückgekehrt = Mutex(false)
    static let abbrüche = Mutex([(stopps: Int, texte: [String], stimme: String?)]())
    weak var delegate: AVSpeechSynthesizerDelegate?
    enum Grenze { case immediate }
    var usesApplicationAudioSession = true
    var isSpeaking = false
    var offen: (@Sendable (AVAudioBuffer) -> Void)?
    var stopps = 0
    var texte: [String] = []
    var stimmen: [AVSpeechSynthesisVoice] = []
    func write(_ satz: AVSpeechUtterance, toBufferCallback callback: @escaping @Sendable (AVAudioBuffer) -> Void) {
        precondition(!isSpeaking && !usesApplicationAudioSession)
        stimmen.append(satz.voice!)
        texte.append(satz.string)
        isSpeaking = true
        if satz.string == "warten" { offen = callback; return }
        liefern(callback, text: satz.string)
        if satz.string == "späte Rückkehr" {
            precondition(Self.schreibpause.wait(timeout: .now() + 4) == .success)
            Self.zurückgekehrt.withLock { $0 = true }
        }
    }
    func liefern(_ callback: @Sendable (AVAudioBuffer) -> Void, text: String) {
        if text == "60 Sekunden" || text == "zu lang" {
            var samples = [Float](repeating: 0.25, count: 8000)
            samples.withUnsafeMutableBufferPointer { start in
                var basis = start.baseAddress!
                withUnsafePointer(to: &basis) { ptr in
                    for _ in 0..<60 { callback(AVAudioPCMBuffer(ptr, rate: 8000, anzahl: 8000)) }
                    if text == "zu lang" { callback(AVAudioPCMBuffer(ptr, rate: 8000, anzahl: 1)) }
                }
            }
            callback(AVAudioPCMBuffer(nil))
            isSpeaking = false
            return
        }
        var daten: [Float] = [-1, 0, 1, 0.25]
        daten.withUnsafeMutableBufferPointer { werte in
            var start = werte.baseAddress!
            withUnsafePointer(to: &start) { pointer in
                if text == "Schnellfolge" {
                    for _ in 0..<4096 { callback(AVAudioPCMBuffer(pointer)) }
                    return
                }
                if text == "frühe Meldung" {
                    callback(AVAudioPCMBuffer(pointer))
                    delegate?.speechSynthesizer(self, didFinish: AVSpeechUtterance(string: text))
                    callback(AVAudioPCMBuffer(pointer, anzahl: 1))
                    return
                }
                if text == "abgebrochen" || text == "nur Einzelwert" || text == "mit Abschluss" {
                    if text != "nur Einzelwert" { callback(AVAudioPCMBuffer(pointer)) }
                    callback(AVAudioPCMBuffer(pointer, anzahl: 1))
                    return
                }
                if text == "Zwischenwert" { callback(AVAudioPCMBuffer(pointer, anzahl: 1)) }
                callback(AVAudioPCMBuffer(pointer))
                if text == "Formatwechsel" { callback(AVAudioPCMBuffer(pointer, rate: 48000)) }
                if text == "defekt" { callback(AVAudioBuffer()) }
            }
        }
        if text == "frühe Meldung" { isSpeaking = false; return }
        if text == "abgebrochen" {
            delegate?.speechSynthesizer(self, didCancel: AVSpeechUtterance(string: text))
        } else if text == "mit Abschluss" || text == "nur Einzelwert" {
            delegate?.speechSynthesizer(self, didFinish: AVSpeechUtterance(string: text))
        } else {
            callback(AVAudioPCMBuffer(nil))
            if text == "Schnellfolge" { callback(AVAudioPCMBuffer(nil)) }
        }
        isSpeaking = false
    }
    @discardableResult func stopSpeaking(at: Grenze) -> Bool {
        precondition(isSpeaking)
        stopps += 1
        isSpeaking = false
        Self.abbrüche.withLock { $0.append((stopps, texte, stimmen.first?.identifier)) }
        return true
    }
}
final class AVAudioSession: Sendable {
    private static let sitzung = AVAudioSession()
    static func sharedInstance() -> AVAudioSession { sitzung }
}
final class AVAudioPlayer {
    enum Schritt: Sendable { case aufbau, zurücksetzen, vorbereiten, start, stopp }
    // Die neun synthetischen Abbrüche laufen nacheinander. Ein eigener
    // Beobachter pro Versuch registriert auch kurz gestartete Player.
    typealias Beobachtung = @Sendable (Schritt) -> Void
    static let beobachter = Mutex<Beobachtung?>(nil)
    static var beobachte: Beobachtung? { beobachter.withLock { $0 } }
    let daten: Data
    var currentTime: Double = 0 {
        didSet { Self.beobachte?(.zurücksetzen) }
    }
    var läuft = false
    var isPlaying: Bool { läuft }
    var stopps = 0
    var starts = 0
    var ausfall = false
    init(data: Data) throws {
        daten = data
        Self.beobachte?(.aufbau)
    }
    var vorbereitet = false
    var vorbereitungVersucht = false
    var vorbereitungFehlt = false
    func prepareToPlay() -> Bool {
        precondition(!läuft && currentTime == 0)
        Self.beobachte?(.vorbereiten)
        vorbereitungVersucht = true
        vorbereitet = !vorbereitungFehlt
        return vorbereitet
    }
    func play() -> Bool {
        precondition(vorbereitungVersucht && (vorbereitet || vorbereitungFehlt) && !läuft && currentTime == 0)
        vorbereitungVersucht = false
        if ausfall { return false }
        läuft = true
        starts += 1
        Self.beobachte?(.start)
        return true
    }
    func stop() {
        vorbereitungVersucht = false
        vorbereitet = false
        if läuft {
            stopps += 1
            Self.beobachte?(.stopp)
        }
        läuft = false
    }
}
'''
test='''
extension Lesestimme {
    // Werte direkt im Actor lesen. Die Autoclosure der Vorbedingung
    // bekommt nur den fertigen Bool und keine Referenz auf den Player.
    private func prüfen(_ erfüllt: Bool, zeile: UInt = #line) {
        precondition(erfüllt, line: zeile)
    }

    func pruefen() async {
        let deutsch = stimme(für: ["de-CH", "de-DE"])
        let franzoesisch = stimme(für: ["fr-CH", "fr-FR"])
        let englisch = stimme(für: ["en-GB", "en-US"])
        prüfen(deutsch == "de-CH" && franzoesisch == "fr-FR" && englisch == "en-US")
        prüfen(stimme(für: []) == nil && stimme(für: ["it-CH"]) == nil)
        let bestand = AVSpeechSynthesisVoice.angebot.withLock { $0 }
        let anfang = AVSpeechSynthesisVoice.abrufe.withLock { $0 }
        let reise = reisestimmen()
        prüfen(reise.deutsch == deutsch && reise.englisch == englisch && reise.französisch == franzoesisch)
        prüfen(AVSpeechSynthesisVoice.abrufe.withLock { $0 } == anfang + 1)
        AVSpeechSynthesisVoice.angebot.withLock { $0 = ["fr-FR", "de-DE", "en-US", "en-GB", "fr-CH"] }
        let nachInstallation = reisestimmen()
        prüfen(nachInstallation.deutsch == "de-DE" && nachInstallation.englisch == "en-GB" && nachInstallation.französisch == "fr-CH")
        AVSpeechSynthesisVoice.angebot.withLock { $0 = ["de-CH-privat", "en-GB-extra", "it-CH"] }
        let keine = reisestimmen()
        prüfen(keine.deutsch == nil && keine.englisch == nil && keine.französisch == nil)
        prüfen(AVSpeechSynthesisVoice.abrufe.withLock { $0 } == anfang + 3)
        AVSpeechSynthesisVoice.angebot.withLock { $0 = bestand }
        print("REISESTIMMEN-V1 3 3 9")
        let leer = await sprich("nichts", stimmenID: "")
        prüfen(!leer)
        prüfen(sprecher == nil)
        prüfen(player == nil)
        let ohnePlayer = await sprachspur("Tipp", stimmenID: "de-CH")
        prüfen(ohnePlayer?.count == 52)
        prüfen(ohnePlayer?.prefix(4) == Data("RIFF".utf8))
        prüfen(player == nil && sprecher == nil && lauf == nil)
        let kaputt = await sprachspur("defekt", stimmenID: "de-CH")
        prüfen(kaputt == nil && player == nil && sprecher == nil && lauf == nil)
        let erster = await sprich("Tipp", stimmenID: "de-CH")
        guard let a = player else { fatalError() }
        prüfen(erster)
        prüfen(a.stopps == 0)
        prüfen(a.läuft)
        prüfen(a.starts == 1)
        prüfen(a.daten.count == 52)
        prüfen(a.daten.prefix(4) == Data("RIFF".utf8))
        prüfen(a.daten.suffix(8) == Data([1,128,0,0,255,127,255,31]))
        a.currentTime = 0.5
        let zweiter = await sprich("Tipp", stimmenID: "de-CH")
        prüfen(zweiter)
        prüfen(player === a)
        prüfen(a.stopps == 1)
        prüfen(a.starts == 2)
        a.vorbereitungFehlt = true
        let nachFehlstart = await sprich("Tipp", stimmenID: "de-CH")
        prüfen(nachFehlstart && a.starts == 3 && a.stopps == 2 && a.läuft)
        a.läuft = false
        let dritter = await sprich("Frage", stimmenID: "de-DE")
        guard let b = player else { fatalError() }
        prüfen(dritter)
        prüfen(b !== a)
        prüfen(a.stopps == 2)
        prüfen(schlüssel == ["Frage","de-DE"])
        stoppe()
        stoppe()
        prüfen(!b.läuft)
        prüfen(b.stopps == 1)
        prüfen(player == nil)
        prüfen(schlüssel.isEmpty)
        let klang = spielen { Data("Testklang".utf8) }
        guard let ton = player else { fatalError() }
        prüfen(klang)
        prüfen(ton.daten == Data("Testklang".utf8))
        prüfen(ton.läuft)
        prüfen(schlüssel.isEmpty)
        let nachKlang = await sprich("Frage", stimmenID: "de-DE")
        prüfen(nachKlang)
        prüfen(ton.stopps == 1)
        prüfen(!ton.läuft)
        prüfen(player !== ton)
        prüfen(player?.läuft == true)
        guard let ersterPlayer = player else { fatalError() }
        ersterPlayer.ausfall = true
        let erholt = await sprich("Frage", stimmenID: "de-DE")
        prüfen(erholt)
        prüfen(player !== ersterPlayer)
        prüfen(ersterPlayer.stopps == 1)
        prüfen(player?.läuft == true)
        prüfen(schlüssel == ["Frage", "de-DE"])
        stoppe()
        // Die gesamte Aufnahme kommt synchron im Aufruf von write().
        // Auch bei einem doppelten Endpuffer darf nur ein Player starten.
        let lang = await sprich("Schnellfolge", stimmenID: "de-CH")
        prüfen(lang && player?.starts == 1)
        let block: [UInt8] = [1,128,0,0,255,127,255,31]
        prüfen(player?.daten.dropFirst(44) == Data(Array(repeating: block, count: 4096).joined()))
        stoppe()
        // Alle Puffer sind da, doch write() kehrt erst nach dem zweiten
        // bestätigten Start zurück. Kein Start darf auf diesen Aufruf warten.
        let ersterStart = await sprich("späte Rückkehr", stimmenID: "de-CH")
        prüfen(ersterStart && player?.läuft == true && player?.starts == 1)
        let wiederholt = await sprich("späte Rückkehr", stimmenID: "de-CH")
        prüfen(wiederholt && player?.läuft == true && player?.starts == 2)
        prüfen(!AVSpeechSynthesizer.zurückgekehrt.withLock { $0 })
        AVSpeechSynthesizer.schreibpause.signal()
        stoppe()
        let grenze = await sprich("60 Sekunden", stimmenID: "de-CH")
        prüfen(AVSpeechSynthesizer.zurückgekehrt.withLock { $0 })
        prüfen(grenze && player?.daten.count == 960044)
        stoppe()
        let zuLang = await sprich("zu lang", stimmenID: "de-CH")
        prüfen(!zuLang && player == nil)
        for text in ["mit Abschluss", "Zwischenwert", "frühe Meldung"] {
            let ok = await sprich(text, stimmenID: "de-CH")
            prüfen(ok && player?.läuft == true && player?.daten.count == 54)
            let samples = text == "Zwischenwert" ? [1,128] + block : block + [1,128]
            prüfen(player?.daten.dropFirst(44) == Data(samples))
            stoppe()
        }
        for text in ["Formatwechsel", "defekt", "abgebrochen", "nur Einzelwert"] {
            let ok = await sprich(text, stimmenID: "de-CH")
            prüfen(!ok)
            prüfen(player == nil)
        }
        let laufend = Task { await sprich("warten", stimmenID: "de-CH") }
        while !(await wartet()) { await Task.yield() }
        guard let alt = sprecher else { fatalError() }
        let neu = await sprich("Tipp", stimmenID: "de-CH")
        let alterStart = await laufend.value
        // Nur die neue Frage hat einen Player gestartet. Die alte Synthese
        // wird durch den Auftragswechsel beendet, ohne die Task zu stornieren.
        prüfen(neu && player?.starts == 1 && schlüssel == ["Tipp", "de-CH"])
        prüfen(!laufend.isCancelled && !alterStart)
        while !(await alt.istGeschlossen()) { await Task.yield() }
        let abbrüche = AVSpeechSynthesizer.abbrüche.withLock { $0 }
        prüfen(abbrüche.count == 1)
        prüfen(abbrüche.first?.stopps == 1)
        prüfen(abbrüche.first?.texte == ["warten"])
        prüfen(abbrüche.first?.stimme == "de-CH")
        prüfen(player?.läuft == true)
        let fehlt = await sprich("ignorieren", stimmenID: "")
        prüfen(!fehlt)
        prüfen(player == nil)
        prüfen(schlüssel.isEmpty)
        prüfen(sprecher == nil)
    }
    func abgebrochen() async {
        withUnsafeCurrentTask { $0?.cancel() }
        let alt = await sprich("alt", stimmenID: "de-CH")
        let musik = spielen { fatalError("Abgebrochener Auftrag hat Musik angefordert") }
        prüfen(Task.isCancelled && !alt && !musik)
        prüfen(player == nil && sprecher == nil && lauf == nil && schlüssel.isEmpty)
    }

    enum Weg: Sendable { case sprache, wiederholung, klang }

    // Die Attrappe bricht den Auftrag im gewählten synchronen Aufruf ab.
    // Die unabhängige Aufzeichnung sieht auch kurz gestartete, verworfene Player.
    func abbruch(_ weg: Weg, bei punkt: AVAudioPlayer.Schritt) async {
        if weg == .wiederholung {
            let bereit = await sprich("Tipp", stimmenID: "de-CH")
            prüfen(bereit && player?.läuft == true)
        }
        let (folge, protokoll) = AsyncStream<AVAudioPlayer.Schritt>.makeStream()
        let beobachten: @Sendable (AVAudioPlayer.Schritt) -> Void = { schritt in
            protokoll.yield(schritt)
            if schritt == punkt { withUnsafeCurrentTask { $0?.cancel() } }
        }
        let auftrag = Task.detached { [self] in
            AVAudioPlayer.beobachter.withLock { aktiv in
                precondition(aktiv == nil)
                aktiv = beobachten
            }
            defer { AVAudioPlayer.beobachter.withLock { $0 = nil } }
            if weg == .klang { return await self.spielen { Data("Klang".utf8) } }
            return await self.sprich("Tipp", stimmenID: "de-CH")
        }
        let bestätigt = await auftrag.value
        protokoll.finish()
        var ist = [AVAudioPlayer.Schritt]()
        for await schritt in folge { ist.append(schritt) }
        var soll: [AVAudioPlayer.Schritt] = weg == .wiederholung ? [.stopp, .zurücksetzen] : [.aufbau]
        if punkt == .vorbereiten || punkt == .start { soll.append(.vorbereiten) }
        if punkt == .start { soll += [.start, .stopp] }
        // Der Beobachter zeichnet auch einen innerhalb von play() abgebrochenen
        // Start und den zwingenden Stopp auf. Kein Abbruch bestätigt den Start.
        prüfen(auftrag.isCancelled && !bestätigt)
        prüfen(ist == soll)
        prüfen(player == nil && schlüssel.isEmpty && sprecher == nil && lauf == nil)
    }
}
extension Lesestimme.Schreiber {
    func istGeschlossen() -> Bool { geschlossen && dienst == nil }
    func wartet() -> Bool { dienst?.offen != nil }
    func fortsetzen() {
        guard let s = dienst, let callback = s.offen else { fatalError() }
        s.offen = nil
        s.liefern(callback, text: "warten")
    }
}
extension Lesestimme {
    func wartet() async -> Bool {
        guard let sprecher else { return false }
        return await sprecher.wartet()
    }
    func fortsetzen() async {
        guard let sprecher else { fatalError() }
        await sprecher.fortsetzen()
    }
    func starts() -> Int { player?.starts ?? 0 }
    func tonAusgelaufen() { player?.läuft = false }
}

extension Vorleseauftrag {
    func musikStart() async {
        var bestätigt = 0
        var fehler = 0
        for anzahl in 1...2 {
            spielen({ Data("Klang".utf8) }, gestartet: { bestätigt += 1 }, fehlt: { fehler += 1 })
            await auftrag?.value
            precondition(bestätigt == anzahl && fehler == 0)
        }
        spielen({ Data("Klang".utf8) }, gestartet: { bestätigt += 1 }, fehlt: { fehler += 1 })
        let alt = auftrag
        stoppe()
        await alt?.value
        await auftrag?.value
        let rest = await dienst.starts()
        precondition(bestätigt == 2 && fehler == 0 && rest == 0)
    }

    func rueckmeldung() async {
        var starts = 0
        var fehler = 0
        let ok: @MainActor @Sendable () -> Void = { starts += 1 }
        let fehlt: @MainActor @Sendable () -> Void = { fehler += 1 }
        for _ in 0..<2 {
            sprich("warten", stimmenID: "de-CH", gestartet: ok, fehlt: fehlt)
        }
        while !(await dienst.wartet()) { await Task.yield() }
        precondition(starts == 0 && fehler == 0)
        await dienst.fortsetzen()
        await auftrag?.value
        precondition(starts == 1 && fehler == 0)
        sprich("warten", stimmenID: "de-CH", gestartet: ok, fehlt: fehlt)
        await auftrag?.value
        precondition(starts == 2 && fehler == 0)
        sprich("defekt", stimmenID: "de-CH", gestartet: ok, fehlt: fehlt)
        await auftrag?.value
        precondition(starts == 2 && fehler == 1)
        sprich("warten", stimmenID: "de-CH", gestartet: ok, fehlt: fehlt)
        while !(await dienst.wartet()) { await Task.yield() }
        let alt = auftrag
        stoppe()
        await auftrag?.value
        await alt?.value
        precondition(starts == 2 && fehler == 1)
    }

    func doppeltipp() async {
        let fehler: @MainActor @Sendable () -> Void = { fatalError("Falsche Fehlermeldung") }
        sprich("warten", stimmenID: "de-CH", fehlt: fehler)
        while !(await dienst.wartet()) { await Task.yield() }
        let original = auftrag
        sprich("warten", stimmenID: "de-CH", fehlt: fehler)
        precondition(original == auftrag && original?.isCancelled == false)
        await dienst.fortsetzen()
        await original?.value
        let ersteZahl = await dienst.starts()
        precondition(ersteZahl == 1 && auftrag == nil && inArbeit.isEmpty)
        sprich("warten", stimmenID: "de-CH", fehlt: fehler)
        await auftrag?.value
        let wiederholt = await dienst.starts()
        precondition(wiederholt == 2)
        sprich("warten", stimmenID: "de-DE", fehlt: fehler)
        while !(await dienst.wartet()) { await Task.yield() }
        let pausiert = auftrag
        stoppe()
        await auftrag?.value
        await pausiert?.value
        let nachPause = await dienst.starts()
        precondition(nachPause == 0 && inArbeit.isEmpty)
        sprich("warten", stimmenID: "de-CH", fehlt: fehler)
        while !(await dienst.wartet()) { await Task.yield() }
        let verworfen = auftrag
        sprich("Andere Frage", stimmenID: "de-CH", fehlt: fehler)
        await auftrag?.value
        await verworfen?.value
        let neueFrage = await dienst.starts()
        precondition(neueFrage == 1 && inArbeit.isEmpty)
        stoppe()
        await auftrag?.value
    }
}

@MainActor
private struct Wortkartenprobe {
    // Wie die SwiftUI-Ansicht bleibt die Karte ein Werttyp. Die vier
    // veränderlichen Felder können auch die Rückrufe der Ansicht ablesen.
    @MainActor @propertyWrapper
    private final class Feld<T> {
        var wrappedValue: T
        init(wrappedValue: T) { self.wrappedValue = wrappedValue }
    }
    private enum Phase { case active, inactive }
    @Feld private var phase = Phase.active
    @Feld private var stimme: String? = "de-CH"
    @Feld private var status = ""
    @Feld private var wiedergabe: UUID? = nil
    private let ton = Vorleseauftrag()
''' + methoden + '''

    func starten() async {
        sprechen("warten")
        await ton.aufBeginnWarten()
        let zuerst = ton.letzterAuftrag
        let id = wiedergabe
        precondition(id != nil)
        sprechen("warten")
        precondition(zuerst != nil && zuerst == ton.letzterAuftrag && zuerst?.isCancelled == false)
        precondition(status == "Ton wird vorbereitet …")
        precondition(wiedergabe == id)
        await ton.weiter()
        await zuerst?.value
        let a = await ton.startzahl()
        precondition(a == 1 && status == "Ton gestartet")

        // Gleicher Text nach dem ersten Start muss erneut abspielbar sein.
        sprechen("warten")
        await ton.letzterAuftrag?.value
        let b = await ton.startzahl()
        precondition(b == 2 && status == "Ton gestartet")
        precondition(wiedergabe != nil && wiedergabe != id)
        await ton.endePrüfen()

        stimme = "fr-FR"
        sprechen("warten")
        await ton.aufBeginnWarten()
        let vorher = ton.letzterAuftrag
        sprechen("Andere Frage")
        await vorher?.value
        await ton.letzterAuftrag?.value
        let c = await ton.startzahl()
        precondition(vorher?.isCancelled == true && c == 1 && status == "Ton gestartet")

        sprechen("warten")
        await ton.aufBeginnWarten()
        let offen = ton.letzterAuftrag
        phase = .inactive
        stoppen()
        await offen?.value
        await ton.letzterAuftrag?.value
        sprechen("Noch einmal")
        let d = await ton.startzahl()
        precondition(offen?.isCancelled == true && d == 0 && status.isEmpty)
        precondition(wiedergabe == nil)

        phase = .active
        stimme = nil
        sprechen("Ohne Stimme")
        await ton.letzterAuftrag?.value
        let e = await ton.startzahl()
        precondition(e == 0 && status == "Keine passende Stimme. Lies den Ausdruck selbst.")
        precondition(wiedergabe == nil)
    }
}

extension Vorleseauftrag {
    fileprivate var letzterAuftrag: Task<Void, Never>? { auftrag }
    fileprivate func weiter() async { await dienst.fortsetzen() }
    fileprivate func startzahl() async -> Int { await dienst.starts() }
    fileprivate func endePrüfen() async {
        let davor = await dienst.spieltNoch()
        precondition(davor)
        await dienst.tonAusgelaufen()
        await bisTonende()
        let danach = await dienst.spieltNoch()
        precondition(!danach)
    }
    fileprivate func aufBeginnWarten() async {
        while !(await dienst.wartet()) { await Task.yield() }
    }
}

@main struct Probe {
    static func main() async {
        let dienst = Lesestimme()
        await dienst.pruefen()
        let vortrag = Vorleseauftrag()
        await vortrag.doppeltipp()
        await vortrag.rueckmeldung()
        await vortrag.musikStart()
        await Wortkartenprobe().starten()
        print("Wortkarte mit Doppeltipp, Wiederholung, Sprachwechsel, Abbruch und fehlender Stimme bestanden")
        print("Reine Synthese, defekte Tonspur, zwei bestätigte Musikstarts und Abbruch ohne falsche Rückmeldung bestanden")
        withExtendedLifetime(vortrag) {}
        await Task.detached { await dienst.abgebrochen() }.value
        for weg in [Lesestimme.Weg.sprache, .wiederholung, .klang] {
            await dienst.abbruch(weg, bei: weg == .wiederholung ? .zurücksetzen : .aufbau)
            await dienst.abbruch(weg, bei: .vorbereiten)
            await dienst.abbruch(weg, bei: .start)
        }
        print("Abbruch vor der Synthese, Ersatz ohne Task-Abbruch und neun Abbrüche ohne Startbestätigung bestanden")
        print("4096 synchrone Puffer bytegenau, doppelter Endpuffer, 60 Sekunden und ein Sample über der Grenze bestanden")
        print("Zwei bestätigte Starts vor der Rückkehr des blockierten Schreibaufrufs bestanden")
        print("Puffer mit Einzelwert, Abschluss in beiden Reihenfolgen und neun Abbrüche bei Aufbau, Zurücksetzen, Vorbereitung und Start von Sprache und Klang bestanden")
        print("Sprachwahl, bestätigte Starts, Doppeltipp, verzögerte Synthese, Wechsel zwischen Musik und Sprache, Wiederholen, Abbrechen, Ende, Stimmenwechsel, fehlende Stimme, getrennte Sitzung, WAV und defekte Puffer bestanden")
    }
}
'''
if __name__ == "__main__":
    with TemporaryDirectory(prefix="sprachausgabe-") as d:
        datei = Path(d) / "Stimme.swift"
        tool = Path(d) / "probe"
        datei.write_text(mock + actor + test, encoding="utf-8")
        for modus in ("-Onone", "-O"):
            print("Sprachprobe mit", modus, flush=True)
            subprocess.run(["swiftc", modus, "-swift-version", "6", "-parse-as-library",
                            "-strict-concurrency=complete", "-warnings-as-errors",
                            datei, "-o", tool], check=True)
            subprocess.run([tool], check=True, timeout=15)
