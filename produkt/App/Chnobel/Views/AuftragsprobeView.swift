import SwiftUI
import TaskEngine

@MainActor
struct AuftragsprobeView: View {
    @State private var probe: Auftragsprobe
    @State private var ton = Vorleseauftrag()
    @State private var stimme: String?
    @State private var fehlt = false
    @State private var hilfe = 0
    @Environment(\.scenePhase) private var phase
    @Environment(\.dismiss) private var zurück
    @AccessibilityFocusState private var oben: Bool
    @AccessibilityFocusState private var hinweis: Bool

    init(_ wort: Auftragswort) {
        _probe = State(initialValue: Auftragsprobe(wort))
    }

    private var plan: Leseplan { probe.wort.plan }

    private func vorlesen(_ taste: String, _ text: String, _ id: String) -> some View {
        Button {
            guard phase == .active else { return }
            fehlt = false
            ton.sprich(Reisekarte.sprechtext(text, fach: .mathematik), stimmenID: id) { fehlt = true }
        } label: {
            Label(taste, systemImage: "speaker.wave.2")
        }
    }

    private var frage: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(probe.neu ? "2 von 2 · Neue Situation" : "1 von 2 · Ein Beispiel")
                .font(.subheadline.bold()).foregroundStyle(.secondary)
            Text(probe.frage.auftrag)
                .font(.title2.bold())
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(Text(probe.frage.auftrag))
                .accessibilityAddTraits(.isHeader)
                .accessibilityIdentifier("auftrag-frage")
                .accessibilityFocused($oben)
            if let stimme {
                Button {
                    guard phase == .active else { return }
                    fehlt = false
                    let satz = ([probe.frage.auftrag] + probe.frage.auswahl).joined(separator: " … ")
                    ton.sprich(Reisekarte.sprechtext(satz.replacingOccurrences(of: " : ", with: " geteilt durch "), fach: .mathematik), stimmenID: stimme) { fehlt = true }
                } label: {
                    Label("Aufgabe und Auswahl hören", systemImage: "speaker.wave.2")
                }
                Button("Vorlesen stoppen") { ton.stoppe() }
            }
            if fehlt { Text("Der Ton ist nicht verfügbar. Du kannst die Aufgabe hier lesen.") }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(18)
        .background(.background, in: RoundedRectangle(cornerRadius: 18))
    }

    private var auswahl: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Welche Antwort passt zum Auftrag?").font(.headline)
            ForEach(probe.frage.auswahl.indices, id: \.self) { index in
                Button {
                    ton.stoppe()
                    probe.wählen(index)
                } label: {
                    Label(probe.frage.auswahl[index],
                          systemImage: probe.auswahl == index ? "checkmark.circle.fill" : "circle")
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, minHeight: 48, alignment: .leading)
                        .contentShape(Rectangle())
                }
                .accessibilityAddTraits(probe.auswahl == index ? .isSelected : [])
                .accessibilityIdentifier("auftrag-wahl-\(index)")
                .disabled(probe.passt)
            }
            if !probe.passt {
                Button("Auswahl prüfen") {
                    ton.stoppe()
                    probe.prüfen()
                }
                .buttonStyle(.borderedProminent)
                .disabled(probe.auswahl == nil || probe.bestätigt)
                .accessibilityIdentifier("auftrag-pruefen")
            }
        }
    }

    @ViewBuilder private var tipps: some View {
        if !probe.passt {
            VStack(alignment: .leading, spacing: 12) {
                Text("Brauchst du eine Idee?").font(.headline)
                if hilfe >= 1 { Text(plan.ziel) }
                if hilfe >= 2 { Auftragsschritte(plan: plan) }
                if hilfe >= 3 { Text(plan.kontrolle) }
                if let stimme, hilfe > 0 {
                    let teile = [plan.ziel, plan.schritte.joined(separator: ". "), plan.kontrolle]
                    vorlesen("Hilfe hören", teile.prefix(hilfe).joined(separator: ". "), stimme)
                }
                if hilfe < 3 {
                    Button(["Was soll ich tun?", "Zeig die Schritte", "Wie prüfe ich das?"][min(hilfe, 2)]) {
                        hilfe = min(3, hilfe + 1)
                    }.accessibilityIdentifier("auftrag-tipp")
                }
            }
        }
    }

    /// Die kurze Übung bleibt als Ganzes im Baum. Die Frage behält ihr
    /// eigenes Leseziel, auch wenn die lokale Stimme erst später bereit ist.
    var body: some View {
        ScrollViewReader { scroll in
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    frage.id("oben")
                    auswahl
                    if let grund = probe.grund {
                        VStack(alignment: .leading, spacing: 12) {
                            Text(probe.passt ? (probe.mitHilfe || hilfe > 0 ? "Mit Hilfe passt es." : "Das passt zum Auftrag.") :
                                "Schau noch einmal auf das Auftragswort. Versuche die andere Antwort und erkläre deine Wahl.")
                                .font(.headline).accessibilityFocused($hinweis)
                                .accessibilityIdentifier("auftrag-rueckmeldung")
                            Text(grund)
                            if let stimme { vorlesen("Erklärung hören", grund, stimme) }
                            if probe.passt && !probe.neu {
                                Button("Jetzt in einer neuen Situation") {
                                    ton.stoppe()
                                    hilfe = 0
                                    probe.weiter()
                                }.accessibilityIdentifier("auftrag-weiter")
                            } else if probe.passt {
                                Text(plan.kontrolle)
                                Button("Zur eigenen Aufgabe") { zurück() }
                                    .accessibilityIdentifier("auftrag-zurueck")
                            }
                        }
                        .padding(18)
                        .background(.background, in: RoundedRectangle(cornerRadius: 18))
                        .id("ergebnis")
                    }
                    tipps
                }
                .frame(maxWidth: 760, alignment: .leading)
                .padding(18)
                .multilineTextAlignment(.leading)
                .buttonStyle(.bordered)
                .controlSize(.large)
            }
            .background(Color(uiColor: .systemGroupedBackground))
            .onChange(of: probe.bestätigt) {
                if probe.bestätigt {
                    scroll.scrollTo("ergebnis", anchor: .center)
                    hinweis = true
                }
            }
            .onChange(of: probe.neu) {
                scroll.scrollTo("oben", anchor: .top)
                oben = true
            }
        }
        .navigationTitle(probe.wort.rawValue.capitalized)
        .navigationBarTitleDisplayMode(.inline)
        .task {
            let id = await ton.stimme(für: ["de-CH", "de-DE"])
            if !Task.isCancelled { stimme = id; fehlt = id == nil }
        }
        .onDisappear { ton.stoppe() }
        .onChange(of: phase) { if phase != .active { ton.stoppe() } }
    }
}

struct Auftragsschritte: View {
    let plan: Leseplan
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            ForEach(plan.schritte.indices, id: \.self) { index in
                Label(plan.schritte[index], systemImage: "\(index + 1).circle.fill")
                    .accessibilityLabel(Text("Schritt \(index + 1). " + plan.schritte[index]))
            }
        }.padding(.vertical, 6)
    }
}
