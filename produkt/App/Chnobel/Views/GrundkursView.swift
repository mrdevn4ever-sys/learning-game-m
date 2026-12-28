import SwiftUI
import TaskEngine

/// Vor dem Einstieg und nach der Abgabe bleibt das Ausprobieren flüchtig.
/// Auf dem Aufgabenblatt geht derselbe Inhalt durch das Reisejournal.
@MainActor
struct GrundkursKnopf: View {
    let kurs: Grundkurs
    let kennung: String
    var stoppen: () -> Void = {}
    @State private var zeigt = false
    @Environment(\.scenePhase) private var phase

    var body: some View {
        Button {
            guard phase == .active else { return }
            stoppen()
            zeigt = true
        } label: {
            Label("Das zuerst üben", systemImage: "rectangle.stack.badge.play")
                .frame(minHeight: 44)
        }
        .buttonStyle(.bordered)
        .accessibilityIdentifier(kennung)
        .accessibilityHint("Ein leichteres Beispiel mit einer eigenen Frage. Die Wahl bleibt nur hier.")
        .sheet(isPresented: $zeigt) { FreieVorübung(kurs: kurs) }
    }
}

@MainActor
private struct FreieVorübung: View {
    @State private var übung: Grundversuch
    @Environment(\.dismiss) private var zurück
    @Environment(\.scenePhase) private var phase

    init(kurs: Grundkurs) {
        var v = Grundversuch(kurs)
        v.anwenden(.öffnen)
        _übung = State(initialValue: v)
    }

    var body: some View {
        NavigationStack {
            ScrollViewReader { scroll in
                ScrollView {
                    VStack(alignment: .leading, spacing: 14) {
                        Text(übung.kurs.titel).font(.title.bold()).accessibilityAddTraits(.isHeader)
                        Text("Du kannst hier ausprobieren. Deine Wahl verschwindet beim Schliessen.")
                            .font(.callout)
                        Grundarbeit(übung: übung, scroll: scroll, gespeichert: false) { schritt in
                            guard phase == .active else { return }
                            if schritt == .zurück { zurück() }
                            else { übung.anwenden(schritt) }
                        }
                    }
                    .frame(maxWidth: 680, alignment: .leading).padding()
                    .frame(maxWidth: .infinity)
                }
            }
            .navigationTitle("Vorübung").navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Schliessen") { zurück() }.accessibilityIdentifier("grund-schliessen")
                }
            }
        }
        .buttonStyle(.bordered)
        .fontDesign(.rounded)
        .privacySensitive()
        .accessibilityHidden(phase != .active)
        .overlay { if phase != .active { Color(uiColor: .systemBackground).ignoresSafeArea() } }
    }
}

@MainActor
struct Grundarbeit: View {
    let übung: Grundversuch
    let scroll: ScrollViewProxy
    let gespeichert: Bool
    let senden: (Grundversuch.Schritt) -> Void
    @AccessibilityFocusState private var fokus: Stelle?
    @Environment(\.scenePhase) private var phase
    private enum Stelle: Hashable { case vergleich, weg }
    private var kurs: Grundkurs { übung.kurs }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Label("Ein kleinerer Schritt", systemImage: "square.stack")
                .font(.title3.bold()).accessibilityAddTraits(.isHeader)
            Text(kurs.beispiel).lineSpacing(4).accessibilityIdentifier("grund-beispiel")
            Text(kurs.frage).font(.headline).accessibilityIdentifier("grund-frage")
            Lesefenster(text: übung.lesetext, fach: kurs.fach, ort: "grund")
            Zielton(text: übung.lesetext, fach: kurs.fach, freigegeben: übung.vorlesen, kennung: "grund-ton") {
                senden(.vorlesen)
            }
            if let text = übung.rückmeldung, let i = übung.wahl {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Deine Wahl · " + übung.möglichkeiten[i])
                    Label(text, systemImage: übung.passt == true ? "checkmark.circle" : "magnifyingglass")
                        .accessibilityIdentifier("grund-rueckmeldung")
                        .accessibilityFocused($fokus, equals: .vergleich)
                }.id(Stelle.vergleich)
            } else {
                auswahl
            }
            if let anders = übung.alternative {
                Label("Zum Nachmachen", systemImage: "hand.point.up.left")
                    .font(.headline).accessibilityAddTraits(.isHeader).id(Stelle.weg)
                Text(anders).lineSpacing(4)
                    .accessibilityIdentifier("grund-anders")
                    .accessibilityFocused($fokus, equals: .weg)
            } else {
                Button("Zeig es mir anders") { senden(.anders) }
                    .frame(minHeight: 44).accessibilityIdentifier("grund-zeigen")
            }
            if gespeichert {
                Text("Diese Vorübung zählt als Hilfe. Deine eigentliche Aufgabe bleibt offen.")
                    .font(.callout).accessibilityIdentifier("grund-getrennt")
            }
            Button(gespeichert ? "Zurück zur Aufgabe" : "Zurück") { senden(.zurück) }
                .frame(minHeight: 44).accessibilityIdentifier("grund-zurueck")
        }
        .fixedSize(horizontal: false, vertical: true)
        .disabled(phase != .active)
        .onChange(of: übung.geprüft) {
            if übung.geprüft { zeigen(.vergleich) }
        }
        .onChange(of: übung.anders) {
            if übung.anders && übung.passt != false { zeigen(.weg) }
        }
    }

    @ViewBuilder private var auswahl: some View {
        ForEach(übung.möglichkeiten.indices, id: \.self) { i in
            Button { senden(.wählen(i)) } label: {
                Label(übung.möglichkeiten[i], systemImage: übung.wahl == i ? "checkmark.circle.fill" : "circle")
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
            }
            .accessibilityAddTraits(übung.wahl == i ? .isSelected : [])
            .accessibilityIdentifier("grund-wahl-\(i)")
        }
        Button("Vorübung prüfen") { senden(.prüfen) }
            .buttonStyle(.borderedProminent).frame(minHeight: 44)
            .disabled(übung.wahl == nil).accessibilityIdentifier("grund-pruefen")
    }

    private func zeigen(_ stelle: Stelle) {
        scroll.scrollTo(stelle, anchor: .top)
        fokus = stelle
    }
}
