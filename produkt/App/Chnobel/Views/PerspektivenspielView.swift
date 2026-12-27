import SwiftUI
import TaskEngine

@MainActor
struct PerspektivenspielView: View {
    @State private var spiel: Perspektivenspiel
    @State private var vorlesen = Vorleseauftrag()
    @State private var stimme: String?
    @State private var gesucht = false
    @State private var tonFehlt = false
    @Environment(\.scenePhase) private var phase
    @AccessibilityFocusState private var fokus: Stelle?

    private let auswahlHinweis = "Wähle eine Idee. Vergleiche sie danach mit einer anderen."
    private let transferHinweis = "Erzähle oder zeichne deinen Vorschlag. Begründe ihn. Deine Erklärung bleibt bei dir."
    private let vergleichHinweis = "Was ist bei deiner Idee anders? Wer kommt damit gut zurecht? Wem fehlt etwas?"

    private enum Stelle: Hashable { case start, wirkung, auftrag, beispiel, hilfe }
    private var geschichte: Entscheidungsgeschichte { spiel.geschichte }

    init(_ geschichte: Entscheidungsgeschichte) {
        _spiel = State(initialValue: Perspektivenspiel(geschichte))
    }

    var body: some View {
        ScrollViewReader { scroll in
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text(geschichte.titel).font(.title.bold()).accessibilityAddTraits(.isHeader)
                        .accessibilityFocused($fokus, equals: .start).id(Stelle.start)
                    if gesucht && (stimme == nil || tonFehlt) {
                        Label("Kein Ton. Du kannst mit jemandem zusammen lesen.", systemImage: "speaker.slash")
                    }
                    if spiel.anwendung {
                        transfer(scroll)
                    } else {
                        szene(scroll)
                    }
                }
                .font(.title3)
                .frame(maxWidth: 660, alignment: .leading)
                .padding()
                .frame(maxWidth: .infinity)
            }
        }
        .navigationTitle("Du entscheidest")
        .navigationBarTitleDisplayMode(.inline)
        .background(Color(uiColor: .systemGroupedBackground))
        .task {
            let id = await vorlesen.stimme(für: ["de-CH", "de-DE"])
            guard !Task.isCancelled else { return }
            stimme = id
            gesucht = true
        }
        .onDisappear { vorlesen.stoppe() }
        .onChange(of: phase) { if phase != .active { vorlesen.stoppe() } }
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button { vorlesen.stoppe() } label: {
                    Label("Ton stoppen", systemImage: "stop.circle")
                }
            }
        }
    }

    @ViewBuilder private func szene(_ scroll: ScrollViewProxy) -> some View {
        sprechkarte("Die Geschichte", geschichte.szene + " " + geschichte.frage, ziel: nil, zusatz: " " + auswahlHinweis)
        Text(auswahlHinweis)
            .font(.headline)
        ForEach(geschichte.wege.indices, id: \.self) { i in
            let weg = geschichte.wege[i]
            VStack(alignment: .leading, spacing: 6) {
                Button {
                    spiel.wähle(i)
                    zeigen(.wirkung, scroll)
                } label: {
                    Label(weg.text, systemImage: spiel.reihenfolge.contains(i) ? "eye.fill" : "circle")
                        .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                        .multilineTextAlignment(.leading)
                }
                .buttonStyle(.borderedProminent)
                .accessibilityValue(spiel.reihenfolge.contains(i) ? "Schon betrachtet" : "Noch offen")
                .accessibilityAddTraits(spiel.reihenfolge.last == i ? .isSelected : [])
                .accessibilityIdentifier("geschichte-weg-\(i)")
                ton("Idee \(i + 1) hören", weg.text)
            }
        }
        if let folge = spiel.folge {
            let titel = folge.passt ? "So kann es gehen" : "Was bleibt dabei offen?"
            let wahl = "Deine Wahl war «" + folge.text + "» "
            sprechkarte(titel, wahl + folge.folge + " " + folge.weiter, ziel: .wirkung)
            if spiel.kannÜbertragen {
                sprechkarte("Merke dir", geschichte.wissen, ziel: nil)
                Button("Ein neuer Fall") { spiel.übertragen(); zeigen(.auftrag, scroll) }
                    .buttonStyle(.borderedProminent).controlSize(.large)
                    .accessibilityIdentifier("geschichte-transfer")
            } else {
                Button("Noch eine Idee anschauen") { zeigen(.start, scroll) }
                    .frame(minHeight: 44).accessibilityIdentifier("geschichte-nochmal")
            }
        }
        if spiel.hilfen < 2 {
            Button {
                spiel.hilfe()
                zeigen(.hilfe, scroll)
            } label: {
                Label(spiel.hilfen == 0 ? "Gib mir einen Tipp" : "Anders anschauen", systemImage: "lightbulb")
                    .frame(minHeight: 44)
            }.accessibilityIdentifier("geschichte-hilfe")
        }
        if spiel.hilfen > 0 {
            sprechkarte("Tipp", geschichte.hilfe, ziel: spiel.hilfen == 1 ? .hilfe : nil)
        }
        if spiel.hilfen == 2 {
            sprechkarte("Anders anschauen", geschichte.wechsel, ziel: .hilfe)
        }
    }

    @ViewBuilder private func transfer(_ scroll: ScrollViewProxy) -> some View {
        sprechkarte("Ein neuer Fall", geschichte.auftrag, ziel: .auftrag, zusatz: " " + transferHinweis)
        Text(transferHinweis)
        Button(spiel.beispielSichtbar ? "Beispiel schliessen" : "Mit einem Beispiel vergleichen") {
            spiel.vergleichen()
            zeigen(spiel.beispielSichtbar ? .beispiel : .auftrag, scroll)
        }
        .buttonStyle(.borderedProminent).controlSize(.large)
        .accessibilityIdentifier("geschichte-vergleichen")
        if spiel.beispielSichtbar {
            sprechkarte("Ein möglicher Vorschlag", geschichte.beispiel, ziel: .beispiel, zusatz: " " + vergleichHinweis)
            Text(vergleichHinweis)
        }
        Button("Die Ideen noch einmal vergleichen") { spiel.zurück(); zeigen(.start, scroll) }
            .frame(minHeight: 44).accessibilityIdentifier("geschichte-zurueck")
        Button("Geschichte neu starten") { spiel = Perspektivenspiel(geschichte); zeigen(.start, scroll) }
            .frame(minHeight: 44).accessibilityIdentifier("geschichte-neu")
    }

    private func sprechkarte(_ titel: String, _ text: String, ziel: Stelle?, zusatz: String = "") -> some View {
        VStack(alignment: .leading, spacing: 8) {
            if let ziel {
                Text(titel).font(.headline).accessibilityAddTraits(.isHeader)
                    .accessibilityFocused($fokus, equals: ziel).id(ziel)
            } else {
                Text(titel).font(.headline).accessibilityAddTraits(.isHeader)
            }
            if ziel == .wirkung || ziel == .beispiel {
                Text(text).fixedSize(horizontal: false, vertical: true)
                    .accessibilityIdentifier(ziel == .wirkung ? "geschichte-wirkung" : "geschichte-beispiel")
            } else {
                Text(text).fixedSize(horizontal: false, vertical: true)
            }
            ton(titel + " hören", text + zusatz)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 18))
    }

    @ViewBuilder private func ton(_ titel: String, _ text: String) -> some View {
        if let stimme {
            Button {
                guard phase == .active else { return }
                tonFehlt = false
                vorlesen.sprich(text, stimmenID: stimme) { tonFehlt = true }
            } label: {
                Label(titel, systemImage: "speaker.wave.2").font(.body).frame(minHeight: 44)
            }
        }
    }

    private func zeigen(_ ziel: Stelle, _ scroll: ScrollViewProxy) {
        vorlesen.stoppe()
        Task { @MainActor in
            await Task.yield()
            guard phase == .active else { return }
            scroll.scrollTo(ziel, anchor: .top)
            fokus = ziel
        }
    }
}
