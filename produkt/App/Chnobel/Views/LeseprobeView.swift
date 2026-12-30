import AVFoundation
import CryptoKit
import Dispatch
import SwiftUI
import Synchronization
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
    @State private var schreibort: Lesespeicher?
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
            .onChange(of: heft.hilfen.contains(.tipp)) { _, sichtbar in
                if sichtbar && heft.abgabe == nil {
                    scroll.scrollTo(Fokus.tipp, anchor: .center)
                    fokus = .tipp
                }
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
        .toolbar {
            if zustand == .bereit, heft.aufgabe != nil {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(action: stoppeTon) {
                        Label("Ton stoppen", systemImage: "stop.circle")
                            .frame(minWidth: 44, minHeight: 44)
                    }
                    .accessibilityHint("Stoppt auch einen Tipp, der noch vorbereitet wird.")
                    .accessibilityIdentifier("leseprobe-ton-stopp")
                    .disabled(phase != .active || (stimmenGeprüft && stimmenID == nil))
                }
            }
        }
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
        .beiTonunterbruch { stoppeTon() }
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
            if !karte.anlaut {
                Lesefenster(text: karte.text, fach: .deutsch, ort: "leseprobe", beimÖffnen: stoppeTon)
                    .id(karte.rawValue)
            }
            Divider()
            Text(karte.frage)
                .font(.title2.bold())
                .accessibilityAddTraits(.isHeader)
            // Die Stimmenabfrage darf die Karte unter einem bereits
            // aufgesetzten Finger nicht verschieben. Beide Darstellungen
            // belegen von Anfang an denselben Platz, auch bei grosser Schrift.
            let ohneStimme = stimmenGeprüft && stimmenID == nil
            ZStack(alignment: .leading) {
                VStack(alignment: .leading, spacing: 14) {
                    if heft.abgabe == nil {
                        tonwahl(.auftrag, karte: karte)
                        if !karte.anlaut { tonwahl(.lesetext, karte: karte) }
                        tonwahl(.auswahl, karte: karte)
                    }
                }
                .disabled(stimmenID == nil)
                .opacity(ohneStimme ? 0 : 1)
                .accessibilityHidden(ohneStimme)

                Text("Keine deutsche Stimme verfügbar. Du kannst alle Wörter hier lesen.")
                    .foregroundStyle(.secondary)
                    .accessibilityIdentifier("leseprobe-ohne-stimme")
                    .opacity(ohneStimme ? 1 : 0)
                    .accessibilityHidden(!ohneStimme)
                    .allowsHitTesting(false)
            }
            if wiedergabeFehlt && (!heft.hilfen.contains(.tipp) || heft.abgabe != nil) {
                Tonhinweis()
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
            Text(antwort.zugang).font(.callout).fixedSize(horizontal: false, vertical: true)
                .accessibilityIdentifier("leseprobe-zugang")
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
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Image(systemName: "lightbulb").accessibilityHidden(true)
                    Text(karte.tipp)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityIdentifier("leseprobe-tipptext")
                        .accessibilityFocused($fokus, equals: .tipp)
                }
                .id(Fokus.tipp)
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
                    ändern { $0.zeigeTipp() }
                } label: {
                    Label("Tipp", systemImage: "lightbulb")
                        .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                        .contentShape(Rectangle())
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
                    guard let schreibort else { throw Lesespeicher.Fehler.geändert }
                    try schreibort.löschen(zustand == .beschädigt ? nil : heft)
                    laden()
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
            let ort = try speicher()
            schreibort = ort
            heft = try ort.laden()
            zustand = .bereit
        } catch Lesespeicher.Fehler.beschädigt {
            zustand = .beschädigt
        } catch {
            schreibort = nil
            zustand = .fehler
        }
    }

    /// Vorlesen und Rückmeldung erst nach dem lokalen Speichern auslösen.
    @discardableResult
    private func ändern(_ aktion: (inout Leseprobe) -> Void) -> Bool {
        guard zustand == .bereit, let schreibort else { return false }
        var neu = heft
        aktion(&neu)
        do {
            try schreibort.speichern(neu, nach: heft)
            heft = neu
            return true
        } catch {
            stoppeTon()
            zustand = .fehler
            return false
        }
    }

    private func tonwahl(_ ton: Leseprobe.Ton, karte: Leseprobe.Aufgabe) -> some View {
        Button {
            guard phase == .active, karte == heft.aufgabe, heft.abgabe == nil, stimmenID != nil else { return }
            var text: String?
            guard ändern({ text = $0.anfordern(ton) }), let text else { return }
            sprich(text, quelle: ton)
        } label: {
            Label(ton.titel + " hören", systemImage: "speaker.wave.2")
                .frame(minHeight: 44)
        }
        .accessibilityIdentifier("leseprobe-ton-" + ton.rawValue)
        .accessibilityValue(heft.gestarteteTöne.contains(ton) ? "Ton gestartet" : "")
    }

    private func sprich(_ text: String, istTipp: Bool = false, quelle: Leseprobe.Ton? = nil) {
        guard phase == .active, let stimmenID else { return }
        wiedergabeFehlt = false
        if !istTipp { tippStarts = 0 }
        tippWartet = istTipp
        let karte = heft.aufgabe
        vortrag.sprich(text, stimmenID: stimmenID, gestartet: {
            if let quelle, let karte, phase == .active, karte == heft.aufgabe, heft.abgabe == nil,
               !heft.gestarteteTöne.contains(quelle) {
                ändern { $0.wiedergabestart(quelle, karte: karte) }
            }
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
    // AVFoundation kann auch nach dem letzten PCM-Rückruf noch synchron
    // arbeiten. Synthese und Player erhalten getrennte serielle Queues.
    // Die angeforderte Wiedergabe läuft wie die Systemdienste mit normaler
    // Priorität, ohne den Hauptthread oder einen Swift-Worker zu blockieren.
    private final class TonExecutor: SerialExecutor {
        private let queue: DispatchQueue

        init(_ name: String) {
            queue = DispatchQueue(label: name, qos: .default, autoreleaseFrequency: .workItem)
        }

        func enqueue(_ job: consuming ExecutorJob) {
            let aufgabe = UnownedJob(job)
            queue.async(qos: .default, flags: .enforceQoS) {
                aufgabe.runSynchronously(on: self.asUnownedSerialExecutor())
            }
        }
    }

    private nonisolated let arbeit = TonExecutor("ch.chnobel.app.vorlesen")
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
        guard !sprachen.isEmpty else { return nil }
        return wahl(aus: standardstimmen(), für: sprachen)
    }

    /// Ein Schnappschuss pro Eintritt. Nachinstallierte Stimmen werden
    /// beim nächsten Öffnen neu abgefragt. Keine Stimme verlässt den Actor.
    func reisestimmen() -> (deutsch: String?, englisch: String?, französisch: String?) {
        let lokal = standardstimmen()
        guard !Task.isCancelled else { return (nil, nil, nil) }
        return (wahl(aus: lokal, für: ["de-CH", "de-DE"]),
                wahl(aus: lokal, für: ["en-GB", "en-US"]),
                wahl(aus: lokal, für: ["fr-CH", "fr-FR"]))
    }

    private func standardstimmen() -> [AVSpeechSynthesisVoice] {
        guard !Task.isCancelled else { return [] }
        // Schon beim Laden der Stimmen die Referenz auf die Audiositzung
        // auf der Ton-Queue holen. Damit wird weder Ton gestartet noch
        // die Kategorie verändert. Die Aktivierung erfolgt erst beim Hören.
        Self.probe("Sitzung")
        _ = AVAudioSession.sharedInstance()
        guard !Task.isCancelled else { return [] }
        Self.probe("Suche")
        defer { Self.probe("SucheBeendet") }
        return AVSpeechSynthesisVoice.speechVoices().filter {
            $0.quality == .default && $0.voiceTraits.isEmpty
        }
    }

    private func wahl(aus lokal: [AVSpeechSynthesisVoice], für sprachen: [String]) -> String? {
        guard !Task.isCancelled else { return nil }
        for code in sprachen {
            if let gefunden = lokal.first(where: { $0.language == code }) {
                return gefunden.identifier
            }
        }
        return nil
    }

    private var sprecher: Schreiber?
    private var player: AVAudioPlayer?
    private var schlüssel: [String] = []
    fileprivate struct Aufnahme: Sendable {
        var rate: UInt32?
        var daten = Data()
        var letzterEinzelwert = false
        var abschlussGemeldet = false
        var beendet = false
    }

    // Der Systemdienst kann mehr als hundert kurze Puffer liefern, bevor
    // write() zurückkehrt. Die Zahl der Rückrufe darf den Ton nicht kürzen.
    // Die Grenze von 60 Sekunden gilt bereits beim Kopieren. Nur das fertige
    // Ergebnis wechselt einmal von AVFoundation zum wartenden Actor.
    fileprivate final class Abschluss: NSObject, AVSpeechSynthesizerDelegate, Sendable {
        private let spur = Mutex(Aufnahme())
        private let ziel: AsyncStream<Aufnahme>.Continuation

        init(_ ziel: AsyncStream<Aufnahme>.Continuation) { self.ziel = ziel }

        func anfügen(_ block: Abschnitt) {
            let ergebnis: (ungültig: Bool, aufnahme: Aufnahme?) = spur.withLock { ton in
                guard !ton.beendet else { return (false, nil) }
                guard ton.rate == nil || ton.rate == block.rate,
                      ton.daten.count + block.daten.count <= Int(block.rate) * 120 else {
                    ton.beendet = true
                    ton.daten = Data()
                    return (true, nil)
                }
                ton.rate = block.rate
                ton.letzterEinzelwert = block.daten.count == 2
                ton.daten.append(block.daten)
                guard ton.abschlussGemeldet && ton.letzterEinzelwert else { return (false, nil) }
                ton.beendet = true
                return (false, ton)
            }
            if ergebnis.ungültig {
                Lesestimme.probe("FormatOderLaenge")
                ziel.finish()
            } else if let aufnahme = ergebnis.aufnahme {
                Lesestimme.probe("Einzelwert")
                ziel.yield(aufnahme)
                ziel.finish()
            }
        }

        // Abschlussmeldung und letzter Einzelwert kommen aus verschiedenen
        // Rückrufen. Beide Reihenfolgen gelten. Ohne Meldung bleibt ein
        // Einzelwert Nutzsignal. Ein leerer Endpuffer genügt immer allein.
        func fertig(nurNachEinzelwert: Bool = false) {
            let aufnahme: Aufnahme? = spur.withLock { ton in
                guard !ton.beendet else { return nil }
                if nurNachEinzelwert {
                    ton.abschlussGemeldet = true
                    guard ton.letzterEinzelwert else { return nil }
                }
                ton.beendet = true
                return ton
            }
            guard let aufnahme else { return }
            ziel.yield(aufnahme)
            ziel.finish()
        }

        func verwerfen() {
            let aktiv = spur.withLock { ton in
                guard !ton.beendet else { return false }
                ton.beendet = true
                ton.daten = Data()
                return true
            }
            if aktiv { ziel.finish() }
        }

        func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
            Lesestimme.probe("Fertigmeldung")
            fertig(nurNachEinzelwert: true)
        }

        func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) {
            Lesestimme.probe("Abbruch")
            verwerfen()
        }
    }

    // Der Schreiber besitzt sämtliche nicht sendbaren Sprachobjekte. Nur
    // der kopierte Ton wechselt zum Player. Jeder Auftrag hat einen eigenen
    // Abbruchzustand. Die gemeinsame Queue begrenzt synchrone Systemaufrufe.
    fileprivate actor Schreiber {
        private static let arbeit = TonExecutor("ch.chnobel.app.sprachsynthese")
        nonisolated var unownedExecutor: UnownedSerialExecutor {
            Self.arbeit.asUnownedSerialExecutor()
        }
        private var dienst: AVSpeechSynthesizer?
        private var geschlossen = false

        func senden(_ text: String, stimmenID: String, an abschluss: Abschluss) {
            guard !geschlossen, !Task.isCancelled else { return }
            Lesestimme.probe("Stimme")
            guard let stimme = AVSpeechSynthesisVoice(identifier: stimmenID) else { abschluss.verwerfen(); return }
            let satz = AVSpeechUtterance(string: text)
            satz.voice = stimme
            satz.rate = AVSpeechUtteranceDefaultSpeechRate * 0.86
            guard !Task.isCancelled else { return }
            Lesestimme.probe("Synthesizer")
            let dienst = AVSpeechSynthesizer()
            dienst.usesApplicationAudioSession = false
            self.dienst = dienst
            dienst.delegate = abschluss
            guard !Task.isCancelled else { return }
            Lesestimme.probe("Schreiben")
            dienst.write(satz) { @Sendable buffer in
                guard let pcm = buffer as? AVAudioPCMBuffer else { abschluss.verwerfen(); return }
                if pcm.frameLength == 0 {
                    Lesestimme.probe("Endpuffer")
                    abschluss.fertig()
                } else if let block = Abschnitt(pcm) {
                    abschluss.anfügen(block)
                } else {
                    Lesestimme.probe("Format")
                    abschluss.verwerfen()
                }
            }
            Lesestimme.probe("SchreibenBeendet")
        }

        func schliessen(abbrechen: Bool) {
            geschlossen = true
            guard let dienst else { return }
            Lesestimme.probe("Trennen")
            defer { Lesestimme.probe("Getrennt") }
            dienst.delegate = nil
            if abbrechen && dienst.isSpeaking { dienst.stopSpeaking(at: .immediate) }
            self.dienst = nil
        }
    }

    private var lauf: Abschluss?
    private var nummer = 0

    fileprivate struct Abschnitt: Sendable {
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
        // Die Audio-Queue bereitet die Ausgabe vor. Während des
        // Hardwarezugriffs kann die Lesekarte schon geschlossen werden.
        let bereit = !Task.isCancelled && ton.prepareToPlay()
        // play() kann die Hardware selbst anfordern, auch wenn die
        // vorgezogene Vorbereitung vorübergehend nicht möglich war.
        if !bereit && !Task.isCancelled { Self.probe("NichtVorbereitet") }
        Self.probe("Abspielen")
        let gestartet = !Task.isCancelled && ton.play()
        Self.probe(gestartet ? "Gestartet" : "KeinStart")
        guard !Task.isCancelled else {
            if bereit || gestartet { ton.stop() }
            player = nil
            schlüssel = []
            return false
        }
        guard gestartet else { return false }
        player = ton
        schlüssel = kennung
        return true
    }

    func sprich(_ text: String, stimmenID: String) async -> Bool {
        guard !Task.isCancelled else { return false }
        abbrechen()
        let id = nummer
        if let player, schlüssel == [text, stimmenID] {
            Self.probe("Zurueck")
            player.currentTime = 0
            if starten(player, mit: schlüssel) { return true }
            // Der Audioweg kann sich seit der letzten Wiedergabe geändert haben.
            // Ein nicht mehr nutzbarer Player wird unten neu erstellt.
        }
        player = nil
        schlüssel = []
        guard !Task.isCancelled else { return false }
        let spur = await synthetisieren(text, stimmenID: stimmenID, id: id)
        guard id == nummer, !Task.isCancelled else { return false }
        guard let spur else { return false }
        Self.probe("Aufbau")
        guard let neu = try? AVAudioPlayer(data: spur) else { return false }
        return starten(neu, mit: [text, stimmenID])
    }

    /// Derselbe Syntheseweg ohne Player. Der Aufrufer erhält nur die
    /// vollständige Tonspur des aktuellen Auftrags im Arbeitsspeicher.
    func sprachspur(_ text: String, stimmenID: String) async -> Data? {
        guard !Task.isCancelled else { return nil }
        abbrechen()
        player = nil
        schlüssel = []
        let id = nummer
        let daten = await synthetisieren(text, stimmenID: stimmenID, id: id)
        return nummer == id && !Task.isCancelled ? daten : nil
    }

    private func synthetisieren(_ text: String, stimmenID: String, id: Int) async -> Data? {
        guard !Task.isCancelled, nummer == id else { return nil }
        let schreiber = Schreiber()
        sprecher = schreiber
        let (stream, ende) = AsyncStream<Aufnahme>.makeStream(bufferingPolicy: .bufferingOldest(1))
        let abschluss = Abschluss(ende)
        lauf = abschluss
        let schreiben = Task.detached(priority: .medium) {
            await schreiber.senden(text, stimmenID: stimmenID, an: abschluss)
        }
        var fertig = false
        defer {
            schreiben.cancel()
            abschluss.verwerfen()
            if nummer == id {
                lauf = nil
                sprecher = nil
            }
            // Weder eine abgebrochene Lesekarte noch ein fertiger Player
            // müssen auf die Rückkehr des synchronen Schreibaufrufs warten.
            let abbrechen = !fertig
            Task.detached(priority: .medium) {
                await schreiber.schliessen(abbrechen: abbrechen)
            }
        }
        let frist = Task.detached(priority: .medium) {
            try? await Task.sleep(for: .seconds(20))
            if !Task.isCancelled {
                Self.probe("Frist")
                abschluss.verwerfen()
            }
        }
        defer { frist.cancel() }
        guard !Task.isCancelled else { return nil }
        Self.probe("Empfang")
        var iterator = stream.makeAsyncIterator()
        let aufnahme = await iterator.next()
        frist.cancel()
        Self.probe("Empfangen")
        guard nummer == id, !Task.isCancelled else { return nil }
        guard let aufnahme, let rate = aufnahme.rate, aufnahme.daten.count > 2 else {
            Self.probe("Unvollstaendig")
            return nil
        }
        fertig = true
        return wav(aufnahme.daten, rate: rate)
    }

    /// Klang und Sprache teilen einen Player und dieselbe Abbruchlogik.
    func spielen(_ klang: @Sendable () -> Data) -> Bool {
        guard !Task.isCancelled else { return false }
        abbrechen()
        player = nil
        schlüssel = []
        _ = AVAudioSession.sharedInstance()
        guard !Task.isCancelled else { return false }
        let daten = klang()
        guard !Task.isCancelled else { return false }
        guard let neu = try? AVAudioPlayer(data: daten) else { return false }
        return starten(neu, mit: [])
    }

    private func abbrechen() {
        nummer &+= 1
        lauf?.verwerfen()
        lauf = nil
        sprecher = nil
        if let player {
            Self.probe("Stopp")
            player.stop()
            Self.probe("Gestoppt")
        }
    }

    func spieltNoch() -> Bool { player?.isPlaying == true }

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

    func reisestimmen() async -> (deutsch: String?, englisch: String?, französisch: String?) {
        await dienst.reisestimmen()
    }

    func stimme(für sprachen: [String]) async -> String? {
        await dienst.stimme(für: sprachen)
    }

    /// Nur während einer angeforderten Wiedergabe beobachten. Ein Wechsel
    /// der Karte oder der Ansicht bricht die zugehörige SwiftUI-Task ab.
    func bisTonende() async {
        while !Task.isCancelled {
            try? await Task.sleep(for: .milliseconds(200))
            guard !Task.isCancelled else { return }
            if inArbeit.isEmpty {
                let läuft = await dienst.spieltNoch()
                if !läuft && inArbeit.isEmpty { return }
            }
        }
    }

    func bearbeitet(_ text: String, stimmenID: String) -> Bool {
        inArbeit == [text, stimmenID]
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
        auftrag = Task.detached(priority: .medium) { [dienst] in
            let verfügbar = await dienst.sprich(text, stimmenID: stimmenID)
            await fertig(verfügbar)
        }
    }

    func spielen(_ klang: @escaping @Sendable () -> Data, fehlt: @escaping @MainActor @Sendable () -> Void) {
        spielen(klang, gestartet: {}, fehlt: fehlt)
    }

    func spielen(_ klang: @escaping @Sendable () -> Data,
                 gestartet: @escaping @MainActor @Sendable () -> Void,
                 fehlt: @escaping @MainActor @Sendable () -> Void) {
        auftrag?.cancel()
        inArbeit = []
        let fertig: @MainActor @Sendable (Bool) -> Void = { [weak self] verfügbar in
            guard !Task.isCancelled, let self else { return }
            self.auftrag = nil
            if verfügbar { gestartet() } else { fehlt() }
        }
        auftrag = Task.detached(priority: .medium) { [dienst] in
            let start = await dienst.spielen(klang)
            await fertig(start)
        }
    }

    func stoppe() {
        auftrag?.cancel()
        inArbeit = []
        auftrag = Task.detached(priority: .medium) { [dienst] in
            await dienst.stoppe()
        }
    }
}
