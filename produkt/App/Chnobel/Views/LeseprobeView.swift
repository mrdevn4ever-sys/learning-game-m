import AVFoundation
import CryptoKit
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
    @State private var sprecher = Lesestimme()
    @State private var tonAuftrag: Task<Void, Never>?
    @State private var stimmenID: String?
    @State private var stimmenGeprüft = false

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
            let identifier = await Task.detached(priority: .utility) { () -> String? in
                let stimmen = AVSpeechSynthesisVoice.speechVoices().filter {
                    $0.quality == .default && $0.voiceTraits.isEmpty
                }
                let lokal = stimmen.first { $0.language == "de-CH" }
                    ?? stimmen.first { $0.language == "de-DE" }
                return lokal?.identifier
            }.value
            guard !Task.isCancelled else { return }
            stimmenID = identifier
            stimmenGeprüft = true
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
                if stimmenID != nil {
                    Button { sprich(karte.tipp) } label: {
                        Label("Tipp hören", systemImage: "speaker.wave.2").frame(minHeight: 44)
                    }
                    .accessibilityIdentifier("leseprobe-tipp-hoeren")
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

    private func sprich(_ text: String) {
        guard phase == .active, let stimmenID else { return }
        tonAuftrag?.cancel()
        let ausgabe = sprecher
        let meldeFehlendeStimme: @MainActor @Sendable () -> Void = {
            guard !Task.isCancelled, self.stimmenID == stimmenID else { return }
            self.stimmenID = nil
        }
        tonAuftrag = Task.detached(priority: .utility) {
            let verfügbar = await ausgabe.sprich(text, stimmenID: stimmenID)
            if !verfügbar { await meldeFehlendeStimme() }
        }
    }

    private func stoppeTon() {
        tonAuftrag?.cancel()
        let ausgabe = sprecher
        tonAuftrag = Task.detached(priority: .utility) {
            await ausgabe.stoppe()
        }
    }
}

/// Der Systemdienst für Sprache kann beim ersten Zugriff synchron warten.
/// Der Actor behält alle AVFoundation-Objekte und führt Start und Stopp
/// seriell aus. Ein überholter Auftrag darf keinen neueren Ton unterbrechen.
actor Lesestimme {
    private var sprecher: AVSpeechSynthesizer?
    private var letzteStimme: AVSpeechSynthesisVoice?

    private func stimme(für id: String) -> AVSpeechSynthesisVoice? {
        if let letzteStimme, letzteStimme.identifier == id { return letzteStimme }
        letzteStimme = AVSpeechSynthesisVoice(identifier: id)
        return letzteStimme
    }

    private func ausgabe() -> AVSpeechSynthesizer {
        if let sprecher { return sprecher }
        let neu = AVSpeechSynthesizer()
        // Die App hat weder eigene Aufnahmen noch eine gemeinsame Tonspur.
        // Das System koordiniert die Sprachsitzung und Unterbrechungen.
        neu.usesApplicationAudioSession = false
        sprecher = neu
        return neu
    }

    func sprich(_ text: String, stimmenID: String) -> Bool {
        guard !Task.isCancelled else { return true }
        stoppe()
        guard let stimme = stimme(für: stimmenID) else { return false }
        guard !Task.isCancelled else { return true }
        let dienst = ausgabe()
        let satz = AVSpeechUtterance(string: text)
        satz.voice = stimme
        satz.rate = AVSpeechUtteranceDefaultSpeechRate * 0.86
        if !Task.isCancelled { dienst.speak(satz) }
        return true
    }

    func stoppe() {
        guard !Task.isCancelled, let sprecher, sprecher.isSpeaking else { return }
        sprecher.stopSpeaking(at: .immediate)
    }
}
