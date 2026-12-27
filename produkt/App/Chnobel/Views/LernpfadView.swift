import SwiftUI
import TaskEngine

/// Das Durchblättern anderer Klassen ändert weder Bildprofil noch Spielrunde.
@MainActor
struct LernpfadView: View {
    let fach: Reisefach
    let stufe: Int
    let kanton: Reisekanton

    var body: some View {
        if let pfad = Lernpfad(fach: fach, stufe: stufe, kanton: kanton) {
            Jahresweg(pfad: pfad).id(pfad.id)
        } else {
            ContentUnavailableView("Dieser Lernweg ist hier nicht verfügbar", systemImage: "book.closed",
                description: Text("Wähle in der Bibliothek eine andere Klasse oder ein anderes Fach."))
        }
    }
}

@MainActor
private struct Jahresweg: View {
    let pfad: Lernpfad
    @State private var notiz = Lernnotiz()
    @State private var vergleich = false
    @State private var häkchen = Set<String>()
    @State private var vortrag = Vorleseauftrag()
    @State private var stimme: String?
    @State private var fehlenderTon: String?
    @Environment(\.scenePhase) private var phase
    @AccessibilityFocusState private var fokus: Bool

    var body: some View {
        ScrollViewReader { scroll in
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    kopf
                    einstieg
                    ForEach(pfad.abschnitte) { abschnitt in
                        teil(abschnitt)
                    }
                    anwenden
                    if !häkchen.isEmpty {
                        Button("Meine Häkchen entfernen") { häkchen.removeAll() }
                            .frame(minHeight: 44)
                            .accessibilityIdentifier("lernpfad-leeren")
                    }
                }
                .frame(maxWidth: 700, alignment: .leading)
                .padding(20)
                .frame(maxWidth: .infinity)
            }
            .onChange(of: vergleich) {
                if vergleich {
                    scroll.scrollTo("lernpfad-vergleich", anchor: .center)
                    fokus = true
                }
            }
        }
        .background(Color(uiColor: .systemGroupedBackground))
        .navigationTitle("Mein Jahresweg")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            let id = await vortrag.stimme(für: ["de-CH", "de-DE"])
            if !Task.isCancelled { stimme = id }
        }
        .onDisappear { vortrag.stoppe() }
        .onChange(of: phase) { if phase != .active { vortrag.stoppe() } }
    }

    private var kopf: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label(pfad.fach.titel, systemImage: pfad.fach.symbol)
                .font(.title.bold()).accessibilityAddTraits(.isHeader)
            Text("\(pfad.stufe). Klasse · \(pfad.kanton.rawValue)").font(.headline)
            Text("Ein Vorschlag für dein Schuljahr. Du darfst überall anfangen und jederzeit ein Thema wechseln.")
            Text("Setze selbst ein Häkchen, wenn du etwas ausprobiert hast. Die Häkchen bleiben nur auf dieser Seite. Chnobel bewertet deine eigenen Ideen nicht.")
                .font(.callout).foregroundStyle(.secondary)
        }
        .accessibilityIdentifier("lernpfad-kopf")
    }

    private var einstieg: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Das hilft dir beim Start", systemImage: "lightbulb")
                .font(.title2.bold()).accessibilityAddTraits(.isHeader)
            Text(pfad.einstieg.vorwissen)
            Text("Probier es aus").font(.headline)
            Text(pfad.einstieg.frage).font(.title3).lineSpacing(4)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityIdentifier("lernpfad-frage")
            hören("Frage hören", pfad.einstieg.frage)
            Lernentwurf(notiz: $notiz)
            Button(vergleich ? "Beispiel zudecken" : "Mit einem Beispiel vergleichen") {
                vortrag.stoppe()
                vergleich.toggle()
            }
            .buttonStyle(.bordered).frame(minHeight: 44)
            .accessibilityIdentifier("lernpfad-aufdecken")
            if vergleich {
                Text(pfad.einstieg.vergleich).lineSpacing(4)
                    .id("lernpfad-vergleich")
                    .accessibilityFocused($fokus)
                    .accessibilityIdentifier("lernpfad-vergleich")
                hören("Beispiel hören", pfad.einstieg.vergleich)
            }
            if let davor = pfad.einstieg.rückblick {
                Divider()
                Text("Noch einmal anschauen · \(davor.stufe). Klasse").font(.headline)
                link(davor)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.background, in: RoundedRectangle(cornerRadius: 18))
    }

    private func teil(_ abschnitt: Lernpfad.Abschnitt) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(abschnitt.titel).font(.title2.bold()).accessibilityAddTraits(.isHeader)
            ForEach(abschnitt.lektionen) { lektion in link(lektion) }
            Divider()
            Text("Zum Ausprobieren").font(.headline)
            prüfen(abschnitt.prüfpunkt, id: abschnitt.id)
            hören("Aufgabe hören", abschnitt.prüfpunkt)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.background, in: RoundedRectangle(cornerRadius: 18))
    }

    private var anwenden: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Dein eigener Weg", systemImage: "pencil.and.outline")
                .font(.title2.bold()).accessibilityAddTraits(.isHeader)
            Text("Finde eine eigene Lösung. Zeige, sage oder zeichne, wie du darauf gekommen bist.")
            ForEach(pfad.anwendungen) { aufgabe in
                NavigationLink {
                    TransferView(aufgabe: aufgabe)
                } label: {
                    zeile(aufgabe.titel, symbol: "pencil")
                }
                .accessibilityIdentifier("lernpfad-praxis-" + aufgabe.id)
                prüfen(aufgabe.prüfpunkt, id: aufgabe.id)
            }
            Text("Die Beispiele zeigen einen möglichen Weg. Vergleiche deine Idee mit einer anderen Person.")
                .font(.callout).foregroundStyle(.secondary)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.background, in: RoundedRectangle(cornerRadius: 18))
    }

    private func link(_ lektion: Lernlektion) -> some View {
        NavigationLink {
            LernlektionView(lektion: lektion)
        } label: {
            zeile(lektion.titel, symbol: "book")
        }
        .accessibilityIdentifier("lernpfad-lektion-" + lektion.id)
    }

    private func zeile(_ titel: String, symbol: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            Label(titel, systemImage: symbol)
                .multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
            Image(systemName: "chevron.right").accessibilityHidden(true)
        }
        .frame(minHeight: 44).contentShape(Rectangle())
    }

    private func prüfen(_ text: String, id: String) -> some View {
        let markiert = häkchen.contains(id)
        return Button {
            if markiert { häkchen.remove(id) } else { häkchen.insert(id) }
        } label: {
            Label(text, systemImage: markiert ? "checkmark.square.fill" : "square")
                .multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
                .frame(minHeight: 44, alignment: .leading)
        }
        .buttonStyle(.plain)
        .accessibilityValue(markiert ? "Abgehakt" : "Offen")
        .accessibilityHint("Nur für deine eigene Übersicht")
        .accessibilityAddTraits(markiert ? .isSelected : [])
        .accessibilityIdentifier("lernpfad-haken-" + id)
    }

    @ViewBuilder private func hören(_ titel: String, _ text: String) -> some View {
        if let stimme {
            Button {
                guard phase == .active else { return }
                fehlenderTon = nil
                let gesprochen = Reisekarte.sprechtext(text, fach: pfad.fach)
                vortrag.sprich(gesprochen, stimmenID: stimme) { fehlenderTon = text }
            } label: {
                Label(titel, systemImage: "speaker.wave.2").frame(minHeight: 44)
            }
            .accessibilityHint(Text(text))
            if fehlenderTon == text { Tonhinweis() }
        }
    }
}
