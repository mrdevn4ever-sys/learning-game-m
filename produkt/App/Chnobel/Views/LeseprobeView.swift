import AVFoundation
import SwiftUI
import TaskEngine

@MainActor
struct LeseprobeView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.scenePhase) private var phase
    @AccessibilityFocusState private var fokus: Fokus?
    @State private var heft = Leseprobe()
    @State private var sprecher = AVSpeechSynthesizer()
    @State private var stimme: AVSpeechSynthesisVoice?

    private enum Fokus: Hashable { case titel, tipp, antwort }
    private let farbe = Color.indigo

    init() {}

    var body: some View {
        ScrollViewReader { scroll in
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    if let karte = heft.aufgabe {
                        seite(karte)
                    } else {
                        ende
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
        .onAppear {
            let stimmen = AVSpeechSynthesisVoice.speechVoices().filter {
                $0.quality == .default && $0.voiceTraits.isEmpty
            }
            stimme = stimmen.first { $0.language == "de-CH" }
                ?? stimmen.first { $0.language == "de-DE" }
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
            if stimme != nil {
                Button {
                    sprich(karte.auftrag)
                } label: {
                    Label(karte.anlaut ? "Wörter hören" : "Frage hören", systemImage: "speaker.wave.2")
                        .frame(minHeight: 44)
                }
                if !karte.anlaut && heft.abgabe == nil {
                    Button {
                        if let text = heft.lesetextAnfordern() { sprich(text) }
                    } label: {
                        Label("Text vorlesen lassen", systemImage: "text.bubble")
                            .frame(minHeight: 44)
                    }
                }
            } else {
                Text("Keine deutsche Stimme verfügbar. Du kannst alle Wörter hier lesen.")
                    .foregroundStyle(.secondary)
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.background, in: RoundedRectangle(cornerRadius: 22))

        ForEach(Array(karte.wörter.enumerated()), id: \.offset) { index, wort in
            let gewählt = heft.auswahl == wort
            Button {
                heft.wähle(wort)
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
                .id(Fokus.antwort)
                .accessibilityFocused($fokus, equals: .antwort)
            if stimme != nil {
                Button { sprich(antwort.rückmeldung) } label: {
                    Label("Antwort hören", systemImage: "speaker.wave.2").frame(minHeight: 44)
                }
            }
            if !passt {
                Button {
                    stoppeTon()
                    heft.erneut()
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
                    .accessibilityFocused($fokus, equals: .tipp)
            }
            Button {
                heft.zeigeTipp()
                sprich(karte.tipp)
                fokus = .tipp
            } label: {
                Label("Tipp", systemImage: "lightbulb").frame(minHeight: 44)
            }
            Button {
                stoppeTon()
                heft.prüfe()
                fokus = .antwort
            } label: {
                Label("Prüfen", systemImage: "checkmark")
                    .font(.title3.bold())
                    .frame(maxWidth: .infinity, minHeight: 50)
            }
            .buttonStyle(.borderedProminent)
            .keyboardShortcut(.defaultAction)
            .disabled(!heft.darfPrüfen)
        }
        Button {
            stoppeTon()
            heft.weiter()
        } label: {
            Label(heft.abgabe == nil ? "Überspringen" : (nummer == karten.count ? "Fertig" : "Weiter"),
                  systemImage: "arrow.right.circle")
                .font(.headline)
                .frame(maxWidth: .infinity, minHeight: 48)
        }
        .buttonStyle(.bordered)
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
            Button {
                heft = Leseprobe()
            } label: {
                Label("Noch eine Runde", systemImage: "arrow.counterclockwise").frame(minHeight: 44)
            }
            .buttonStyle(.borderedProminent)
            Button { dismiss() } label: {
                Label("Zurück", systemImage: "chevron.left").frame(minHeight: 44)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 40)
    }

    private func sprich(_ text: String) {
        guard let stimme else { return }
        stoppeTon()
        let satz = AVSpeechUtterance(string: text)
        satz.voice = stimme
        satz.rate = AVSpeechUtteranceDefaultSpeechRate * 0.86
        sprecher.speak(satz)
    }

    private func stoppeTon() {
        sprecher.stopSpeaking(at: .immediate)
    }
}
