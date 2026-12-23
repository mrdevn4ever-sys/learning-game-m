import AVFoundation
import CryptoKit
import Dispatch
import SwiftUI
import TaskEngine

@MainActor
struct LeseprobeView: View {
    let profileID: String

    var body: some View {
        Leserunde(profileID: profileID).id(profileID)
    }
}

@MainActor
private struct Leserunde: View {
    let profileID: String
    private enum Zustand { case laden, bereit, beschädigt, fehler }
    @State private var zustand = Zustand.laden
    @State private var neustart = false
    @Environment(\.dismiss) private var dismiss
    @Environment(\.scenePhase) private var phase
    @AccessibilityFocusState private var fokus: Fokus?
    @State private var heft = Leseprobe()
    @State private var vortrag = Vorleseauftrag()
    @State private var stimmenID: String?
    @State private var wiedergabeFehlt = false
    @State private var stimmenGeprüft = false
    @State private var tippStarts = 0
    @State private var tippWartet = false
    @State private var vorgemerkterTipp: Leseprobe.Aufgabe?

    private var tippStatus: String {
        if tippWartet { return "Ton wird vorbereitet" }
        if tippStarts > 1 { return "Tipp erneut gestartet" }
        return tippStarts == 1 ? "Tipp gestartet" : ""
    }

    private enum Fokus: Hashable { case titel, tipp, antwort }
    private let farbe = Color.indigo

    var body: some View {
        ScrollViewReader { scroll in
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    switch zustand {
                    case .laden:
                        ProgressView("Lesekarte laden …")
                    case .bereit:
                        if let karte = heft.aufgabe {
                            seite(karte)
                            Divider()
                            neustartKnopf
                        } else {
                            ende
                        }
                    case .beschädigt, .fehler:
                        Label("Lesekarte nicht verfügbar", systemImage: "exclamationmark.triangle")
                            .font(.title2.bold())
                        Text(zustand == .beschädigt
                             ? "Die gespeicherte Runde passt nicht. Sie bleibt erhalten, bis du sie löschst."
                             : "Der letzte Schritt ist nicht bestätigt. Lade die gespeicherte Runde erneut.")
                        Button("Erneut laden", action: laden).buttonStyle(.borderedProminent)
                        if zustand == .beschädigt { neustartKnopf }
                    }
                }
                .fontDesign(.rounded)
                .frame(maxWidth: 680)
                .padding()
                .frame(maxWidth: .infinity)
                .id("leseprobe")
            }
            .onChange(of: heft.aufgabe) {
                scroll.scrollTo("leseprobe", anchor: .top)
                fokus = .titel
            }
            .onChange(of: heft.abgabe != nil) { _, bestätigt in
                if bestätigt {
                    scroll.scrollTo(Fokus.antwort, anchor: .center)
                } else {
                    scroll.scrollTo("leseprobe", anchor: .top)
                }
            }
        }
        .background(Color(uiColor: .systemGroupedBackground))
        .navigationTitle("Laute und Lesen")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { laden() }
        .task {
            // Nur die Kennung der installierten Standardstimme verlässt die Suche.
            // Der erste Bildschirm bleibt während der Systemabfrage bedienbar.
            let identifier = await vortrag.stimme(für: ["de-CH", "de-DE"])
            guard !Task.isCancelled else { return }
            stimmenID = identifier
            stimmenGeprüft = true
            // Beim ersten Öffnen kann die Stimmenliste länger brauchen als
            // das Kind bis zum Tipp. Nur die noch geöffnete Karte darf sprechen.
            if let karte = vorgemerkterTipp {
                vorgemerkterTipp = nil
                tippWartet = false
                guard identifier != nil, heft.aufgabe == karte,
                      heft.hilfen.contains(.tipp), heft.abgabe == nil,
                      zustand == .bereit, phase == .active else { return }
                sprich(karte.tipp, istTipp: true)
            }
        }
        .onDisappear { stoppeTon() }
        .onChange(of: phase) { if phase != .active { stoppeTon() } }
    }

    @ViewBuilder
    private func seite(_ karte: Leseprobe.Aufgabe) -> some View {
        let karten = Leseprobe.Aufgabe.allCases
        let nummer = (karten.firstIndex(of: karte) ?? 0) + 1
        Label("Karte \(nummer) von \(karten.count)", systemImage: karte.anlaut ? "ear" : "book")
            .font(.headline)
            .accessibilityFocused($fokus, equals: .titel)
        ProgressView(value: Double(nummer), total: Double(karten.count))
            .tint(farbe)
            .accessibilityHidden(true)

        VStack(alignment: .leading, spacing: 14) {
            Text(karte.anlaut ? "Sag die Wörter leise mit." : "Lies den Text.")
                .font(.headline)
            Text(karte.text)
                .font(karte.anlaut ? .largeTitle.bold() : .title2.weight(.medium))
                .lineSpacing(6)
                .accessibilityIdentifier("leseprobe-text")
            Divider()
            Text(karte.frage)
                .font(.title2.bold())
                .accessibilityAddTraits(.isHeader)
            if stimmenID != nil {
                Button {
                    sprich(karte.auftrag)
                } label: {
                    Label(karte.anlaut ? "Wörter hören" : "Frage hören", systemImage: "speaker.wave.2")
                        .frame(minHeight: 44)
                }
                if !karte.anlaut && heft.abgabe == nil {
                    Button {
                        if ändern({ _ = $0.lesetextAnfordern() }) { sprich(karte.text) }
                    } label: {
                        Label("Text vorlesen lassen", systemImage: "text.bubble")
                            .frame(minHeight: 44)
                    }
                }
                if wiedergabeFehlt && (!heft.hilfen.contains(.tipp) || heft.abgabe != nil) {
                    Tonhinweis()
                }
            } else if stimmenGeprüft {
                Text("Keine deutsche Stimme verfügbar. Du kannst alle Wörter hier lesen.")
                    .foregroundStyle(.secondary)
                    .accessibilityIdentifier("leseprobe-ohne-stimme")
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.background, in: RoundedRectangle(cornerRadius: 22))

        ForEach(Array(karte.wörter.enumerated()), id: \.offset) { index, wort in
            let gewählt = heft.auswahl == wort
            Button {
                ändern { $0.wähle(wort) }
            } label: {
                HStack {
                    Image(systemName: gewählt ? "checkmark.circle.fill" : "circle")
                        .foregroundStyle(gewählt ? farbe : Color.secondary)
                        .accessibilityHidden(true)
                    Text(wort)
                    Spacer()
                }
                .font(.title2.bold())
                .padding(.horizontal)
                .frame(minHeight: 60)
                .background(.background, in: RoundedRectangle(cornerRadius: 16))
                .overlay {
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(gewählt ? farbe : Color.secondary, lineWidth: gewählt ? 3 : 1)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityAddTraits(gewählt ? .isSelected : [])
            .accessibilityIdentifier("leseprobe-wahl-\(index)")
            .keyboardShortcut(KeyEquivalent(Character(String(index + 1))), modifiers: [])
            .disabled(heft.abgabe != nil)
        }

        if let antwort = heft.abgabe {
            let passt = antwort.passt == .yes
            Label(antwort.rückmeldung, systemImage: passt ? "checkmark.seal" : "magnifyingglass")
                .font(.title3.bold())
                .accessibilityIdentifier("leseprobe-antwort")
                .id(Fokus.antwort)
                .accessibilityFocused($fokus, equals: .antwort)
            if stimmenID != nil {
                Button { sprich(antwort.rückmeldung) } label: {
                    Label("Antwort hören", systemImage: "speaker.wave.2").frame(minHeight: 44)
                }
            }
            if !passt {
                Button {
                    stoppeTon()
                    guard ändern({ $0.erneut() }) else { return }
                    fokus = .titel
                } label: {
                    Label("Noch einmal versuchen", systemImage: "arrow.counterclockwise")
                        .frame(minHeight: 44)
                }
                .buttonStyle(.borderedProminent)
            }
        } else {
            if heft.hilfen.contains(.tipp) {
                Label(karte.tipp, systemImage: "lightbulb")
                    .accessibilityIdentifier("leseprobe-tipptext")
                    .accessibilityFocused($fokus, equals: .tipp)
                if !stimmenGeprüft || stimmenID != nil {
                    Button {
                        guard phase == .active else { return }
                        if stimmenGeprüft {
                            sprich(karte.tipp, istTipp: true)
                        } else {
                            vorgemerkterTipp = karte
                            tippWartet = true
                        }
                    } label: {
                        Label("Tipp hören", systemImage: tippWartet ? "hourglass" : "speaker.wave.2")
                            .frame(minHeight: 44)
                    }
                    .accessibilityIdentifier("leseprobe-tipp-hoeren")
                    .accessibilityValue(Text(tippStatus))
                    if wiedergabeFehlt { Tonhinweis() }
                }
            } else {
                Button {
                    stoppeTon()
                    guard ändern({ $0.zeigeTipp() }) else { return }
                    fokus = .tipp
                } label: {
                    Label("Tipp", systemImage: "lightbulb").frame(minHeight: 44)
                }
                .accessibilityIdentifier("leseprobe-tipp")
            }
            Button {
                stoppeTon()
                guard ändern({ $0.prüfe() }) else { return }
                fokus = .antwort
            } label: {
                Label("Prüfen", systemImage: "checkmark")
                    .font(.title3.bold())
                    .frame(maxWidth: .infinity, minHeight: 50)
            }
            .buttonStyle(.borderedProminent)
            .accessibilityIdentifier("leseprobe-pruefen")
            .keyboardShortcut(.defaultAction)
            .disabled(!heft.darfPrüfen)
        }
        Button {
            stoppeTon()
            ändern { $0.weiter() }
        } label: {
            Label(heft.abgabe == nil ? "Überspringen" : (nummer == karten.count ? "Fertig" : "Weiter"),
                  systemImage: "arrow.right.circle")
                .font(.headline)
                .frame(maxWidth: .infinity, minHeight: 48)
        }
        .buttonStyle(.bordered)
        .accessibilityIdentifier("leseprobe-weiter")
    }

    private var ende: some View {
        VStack(spacing: 20) {
            Image(systemName: "flag.checkered")
                .font(.largeTitle)
                .foregroundStyle(farbe)
                .accessibilityHidden(true)
            Text("Die Runde ist zu Ende.")
                .font(.title.bold())
                .accessibilityFocused($fokus, equals: .titel)
            neustartKnopf
            Button { dismiss() } label: {
                Label("Zurück", systemImage: "chevron.left").frame(minHeight: 44)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 40)
    }

    private var neustartKnopf: some View {
        Button {
            stoppeTon()
            neustart = true
        } label: {
            Label("Runde löschen und neu starten", systemImage: "arrow.counterclockwise")
                .frame(minHeight: 44)
        }
        .accessibilityIdentifier("leseprobe-neu")
        .confirmationDialog("Diese Leserunde mit allen Antworten löschen?",
                            isPresented: $neustart, titleVisibility: .visible) {
            Button("Löschen", role: .destructive) {
                do {
                    try speicher().löschen(zustand == .beschädigt ? nil : heft)
                    heft = Leseprobe()
                    zustand = .bereit
                    fokus = .titel
                } catch {
                    zustand = .fehler
                }
            }
            Button("Behalten", role: .cancel) {}
        }
    }

    private func speicher() throws -> Lesespeicher {
        let basis = try NotebookStore.applicationURL().deletingLastPathComponent()
        return try Lesespeicher(basis: basis, profileID: profileID) {
            Data(SHA256.hash(data: $0)).base64EncodedString()
        }
    }

    private func laden() {
        do {
            heft = try speicher().laden()
            zustand = .bereit
        } catch Lesespeicher.Fehler.beschädigt {
            zustand = .beschädigt
        } catch {
            zustand = .fehler
        }
    }

    /// Vorlesen und Rückmeldung erst nach dem lokalen Speichern auslösen.
    @discardableResult
    private func ändern(_ aktion: (inout Leseprobe) -> Void) -> Bool {
        guard zustand == .bereit else { return false }
        var neu = heft
        aktion(&neu)
        do {
            try speicher().speichern(neu, nach: heft)
            heft = neu
            return true
        } catch {
            stoppeTon()
            zustand = .fehler
            return false
        }
    }

    private func sprich(_ text: String, istTipp: Bool = false) {
        guard phase == .active, let stimmenID else { return }
        wiedergabeFehlt = false
        if !istTipp { tippStarts = 0 }
        tippWartet = istTipp
        vortrag.sprich(text, stimmenID: stimmenID, gestartet: {
            guard istTipp else { return }
            tippWartet = false
            tippStarts += 1
        }, fehlt: {
            tippWartet = false
            tippStarts = 0
            if self.stimmenID == stimmenID { wiedergabeFehlt = true }
        })
    }

    private func stoppeTon() {
        vorgemerkterTipp = nil
        tippStarts = 0
        tippWartet = false
        wiedergabeFehlt = false
        vortrag.stoppe()
    }
}

/// Ein Abspielfehler sagt nichts darüber aus, ob die installierte Stimme
/// beim nächsten Versuch angesprochen werden kann.
struct Tonhinweis: View {
    var body: some View {
        Text("Der Ton konnte nicht starten. Tippe noch einmal auf die Vorlesetaste oder lies den Text.")
            .font(.callout).foregroundStyle(.secondary)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityIdentifier("vorlesen-erneut")
    }
}

/// Die Systemstimme liefert zuerst PCM. Nur die fertige, kurze Tonspur
/// gelangt in den Player. Wiederholen braucht keine zweite Synthese.
/// Keine Sprachdatei wird geschrieben. Beim Verlassen wird die Spur verworfen.
actor Lesestimme {
    // Sprachsynthese und Audioaufbau können synchron auf den Systemdienst
    // warten. Eine eigene serielle Queue behält über jedes await hinweg
    // dieselbe Priorität und belegt keinen kooperativen Swift-Worker.
    private final class TonExecutor: SerialExecutor {
        private let queue = DispatchQueue(label: "ch.chnobel.app.vorlesen", qos: .background,
                                          autoreleaseFrequency: .workItem)

        func enqueue(_ job: consuming ExecutorJob) {
            let aufgabe = UnownedJob(job)
            queue.async(qos: .background, flags: .enforceQoS) {
                aufgabe.runSynchronously(on: self.asUnownedSerialExecutor())
            }
        }
    }

    private nonisolated let arbeit = TonExecutor()
    nonisolated var unownedExecutor: UnownedSerialExecutor { arbeit.asUnownedSerialExecutor() }

    // Nur feste Ereignisnamen der synthetischen Probe, ohne Stimme, Text,
    // Profil oder Eingaben. Release-Builds protokollieren keine Tondaten.
    private nonisolated static func probe(_ schritt: StaticString) {
        #if DEBUG
        guard ProcessInfo.processInfo.arguments.contains("--uitest-store") else { return }
        NSLog("ChnobelTon %@", schritt.description)
        #endif
    }

    // Auch die Abfrage der installierten Stimmen kann synchron warten.
    // Nur die ausgewählte Kennung verlässt die serielle Audio-Queue.
    func stimme(für sprachen: [String]) -> String? {
        guard !Task.isCancelled, !sprachen.isEmpty else { return nil }
        Self.probe("Suche")
        defer { Self.probe("SucheBeendet") }
        let lokal = AVSpeechSynthesisVoice.speechVoices().filter {
            $0.quality == .default && $0.voiceTraits.isEmpty
        }
        for code in sprachen {
            if let gefunden = lokal.first(where: { $0.language == code }) {
                return gefunden.identifier
            }
        }
        return nil
    }

    private var sprecher: AVSpeechSynthesizer?
    private var player: AVAudioPlayer?
    private var schlüssel: [String] = []
    private enum Ereignis: Sendable { case daten(Abschnitt), fertig, gesprochen }

    // Ein einzelnes Sample kann Nutzsignal sein. Es reicht allein nie
    // für eine Freigabe der Aufnahme. Manche Stimmen melden das Ende
    // separat über das Delegate, ohne einen leeren Puffer zu schicken.
    private final class Abschluss: NSObject, AVSpeechSynthesizerDelegate {
        let ziel: AsyncStream<Ereignis>.Continuation
        init(_ ziel: AsyncStream<Ereignis>.Continuation) { self.ziel = ziel }
        func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
            Lesestimme.probe("Fertigmeldung")
            if case .dropped = ziel.yield(.gesprochen) { ziel.finish() }
        }
        func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) {
            Lesestimme.probe("Abbruch")
            ziel.finish()
        }
    }
    private var lauf: AsyncStream<Ereignis>.Continuation?
    private var nummer = 0

    private struct Abschnitt: Sendable {
        let rate: UInt32
        let daten: Data

        // AVFoundation besitzt den Puffer nur bis zur Rückkehr des Callbacks.
        // Nur kopierte, einkanalige Samples verlassen diesen Aufruf.
        init?(_ buffer: AVAudioPCMBuffer) {
            let hz = buffer.format.sampleRate
            let count = Int(buffer.frameLength)
            guard buffer.format.channelCount == 1, (8_000...96_000).contains(hz),
                  hz.rounded() == hz, (1...192_000).contains(count) else { return nil }
            rate = UInt32(hz)
            if let start = buffer.int16ChannelData?.pointee {
                daten = Data(bytes: start, count: count * 2)
            } else if let start = buffer.floatChannelData?.pointee {
                var werte = [Int16]()
                werte.reserveCapacity(count)
                for i in 0..<count {
                    guard start[i].isFinite else { return nil }
                    werte.append(Int16(max(-1, min(1, start[i])) * 32767).littleEndian)
                }
                daten = werte.withUnsafeBytes { Data($0) }
            } else { return nil }
        }
    }

    private func wav(_ bytes: Data, rate: UInt32) -> Data {
        var spur = Data()
        func wort<T: FixedWidthInteger>(_ zahl: T) {
            withUnsafeBytes(of: zahl.littleEndian) { spur.append(contentsOf: $0) }
        }
        spur.append(contentsOf: "RIFF".utf8)
        wort(UInt32(bytes.count + 36))
        spur.append(contentsOf: "WAVEfmt ".utf8)
        wort(UInt32(16))
        wort(UInt16(1))
        wort(UInt16(1))
        wort(rate)
        wort(rate * 2)
        wort(UInt16(2))
        wort(UInt16(16))
        spur.append(contentsOf: "data".utf8)
        wort(UInt32(bytes.count))
        spur.append(bytes)
        return spur
    }

    // Aufbau, Zurückspulen und play() können synchron warten. Ein währenddessen
    // abgebrochener Auftrag darf keinen Ton hinterlassen. Wie bei der Synthese
    // ist Abbruch kein Fehler. Der Auftrag verwirft die Rückmeldung in diesem Fall.
    private func starten(_ ton: AVAudioPlayer, mit kennung: [String]) -> Bool {
        Self.probe("Player")
        let gestartet = !Task.isCancelled && ton.play()
        Self.probe(gestartet ? "Gestartet" : "KeinStart")
        guard !Task.isCancelled else {
            if gestartet { ton.stop() }
            player = nil
            schlüssel = []
            return true
        }
        guard gestartet else { return false }
        player = ton
        schlüssel = kennung
        return true
    }

    func sprich(_ text: String, stimmenID: String) async -> Bool {
        guard !Task.isCancelled else { return true }
        abbrechen()
        let id = nummer
        if let player, schlüssel == [text, stimmenID] {
            player.currentTime = 0
            if starten(player, mit: schlüssel) { return true }
            // Der Audioweg kann sich seit der letzten Wiedergabe geändert haben.
            // Ein nicht mehr nutzbarer Player wird unten neu erstellt.
        }
        player = nil
        schlüssel = []
        guard !Task.isCancelled else { return true }
        Self.probe("Stimme")
        guard let stimme = AVSpeechSynthesisVoice(identifier: stimmenID) else { return false }
        let satz = AVSpeechUtterance(string: text)
        satz.voice = stimme
        satz.rate = AVSpeechUtteranceDefaultSpeechRate * 0.86
        Self.probe("Synthesizer")
        let dienst = AVSpeechSynthesizer()
        dienst.usesApplicationAudioSession = false
        sprecher = dienst
        let (stream, ende) = AsyncStream<Ereignis>.makeStream(bufferingPolicy: .bufferingOldest(128))
        lauf = ende
        let abschluss = Abschluss(ende)
        dienst.delegate = abschluss
        var fertig = false
        defer {
            dienst.delegate = nil
            withExtendedLifetime(abschluss) {}
            ende.finish()
            if nummer == id {
                lauf = nil
                if !fertig && dienst.isSpeaking { dienst.stopSpeaking(at: .immediate) }
                sprecher = nil
            }
        }
        let frist = Task.detached {
            try? await Task.sleep(for: .seconds(20))
            if !Task.isCancelled {
                Self.probe("Frist")
                ende.finish()
            }
        }
        defer { frist.cancel() }
        guard !Task.isCancelled else { return true }
        Self.probe("Schreiben")
        dienst.write(satz) { @Sendable buffer in
            guard let pcm = buffer as? AVAudioPCMBuffer else { ende.finish(); return }
            if pcm.frameLength == 0 {
                Self.probe("Endpuffer")
                ende.yield(.fertig)
                ende.finish()
            } else if let block = Abschnitt(pcm) {
                if case .dropped = ende.yield(.daten(block)) {
                    Self.probe("Ueberlauf")
                    ende.finish()
                }
            } else {
                Self.probe("Format")
                ende.finish()
            }
        }
        var rate: UInt32?
        var daten = Data()
        var abgeschlossen = false
        var einzelnesSample = false
        for await ereignis in stream {
            guard nummer == id, !Task.isCancelled else { return true }
            switch ereignis {
            case .fertig:
                fertig = true
            case .gesprochen:
                abgeschlossen = true
            case .daten(let block):
                guard rate == nil || rate == block.rate,
                      daten.count + block.daten.count <= Int(block.rate) * 120 else { return false }
                if rate == nil { Self.probe("Daten") }
                rate = block.rate
                einzelnesSample = block.daten.count == 2
                if einzelnesSample { Self.probe("Einzelwert") }
                daten.append(block.daten)
            }
            if fertig || (abgeschlossen && einzelnesSample) {
                fertig = true
                break
            }
        }
        guard nummer == id, !Task.isCancelled else { return true }
        guard fertig, let rate, daten.count > 2 else { Self.probe("Unvollstaendig"); return false }
        Self.probe("Aufbau")
        guard let neu = try? AVAudioPlayer(data: wav(daten, rate: rate)) else { return false }
        return starten(neu, mit: [text, stimmenID])
    }

    /// Klang und Sprache teilen einen Player und dieselbe Abbruchlogik.
    func spielen(_ klang: @Sendable () -> Data) -> Bool {
        guard !Task.isCancelled else { return true }
        abbrechen()
        player = nil
        schlüssel = []
        let daten = klang()
        guard !Task.isCancelled else { return true }
        guard let neu = try? AVAudioPlayer(data: daten) else { return false }
        return starten(neu, mit: [])
    }

    private func abbrechen() {
        nummer &+= 1
        lauf?.finish()
        lauf = nil
        if let sprecher, sprecher.isSpeaking { sprecher.stopSpeaking(at: .immediate) }
        sprecher = nil
        player?.stop()
    }

    func stoppe() {
        guard !Task.isCancelled else { return }
        abbrechen()
        player = nil
        schlüssel = []
    }
}

/// Eine Instanz pro Seite. Während die Stimme noch arbeitet, lässt ein
/// zweites Tippen auf denselben Text die laufende Synthese ungestört.
/// Nach dem Start der Wiedergabe ist Wiederholen sofort wieder möglich.
@MainActor
final class Vorleseauftrag {
    private let dienst = Lesestimme()
    private var auftrag: Task<Void, Never>?
    private var inArbeit: [String] = []

    func stimme(für sprachen: [String]) async -> String? {
        await dienst.stimme(für: sprachen)
    }

    func sprich(_ text: String, stimmenID: String, fehlt: @escaping @MainActor @Sendable () -> Void) {
        sprich(text, stimmenID: stimmenID, gestartet: {}, fehlt: fehlt)
    }

    func sprich(_ text: String, stimmenID: String,
                gestartet: @escaping @MainActor @Sendable () -> Void,
                fehlt: @escaping @MainActor @Sendable () -> Void) {
        let schlüssel = [text, stimmenID]
        guard inArbeit != schlüssel else { return }
        auftrag?.cancel()
        inArbeit = schlüssel
        let fertig: @MainActor @Sendable (Bool) -> Void = { [weak self] verfügbar in
            guard !Task.isCancelled, let self else { return }
            self.inArbeit = []
            self.auftrag = nil
            if verfügbar { gestartet() } else { fehlt() }
        }
        auftrag = Task.detached(priority: .background) { [dienst] in
            let verfügbar = await dienst.sprich(text, stimmenID: stimmenID)
            await fertig(verfügbar)
        }
    }

    func spielen(_ klang: @escaping @Sendable () -> Data, fehlt: @escaping @MainActor @Sendable () -> Void) {
        auftrag?.cancel()
        inArbeit = []
        auftrag = Task.detached(priority: .background) { [dienst] in
            let hörbar = await dienst.spielen(klang)
            if !Task.isCancelled && !hörbar {
                await MainActor.run { if !Task.isCancelled { fehlt() } }
            }
        }
    }

    func stoppe() {
        auftrag?.cancel()
        inArbeit = []
        auftrag = Task.detached(priority: .background) { [dienst] in
            await dienst.stoppe()
        }
    }
}
