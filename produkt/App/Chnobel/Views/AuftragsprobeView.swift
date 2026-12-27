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

    var body: some View {
        ScrollViewReader { scroll in
            List {
                Section {
                    Text(probe.frage.auftrag)
                        .font(.title2.bold()).accessibilityAddTraits(.isHeader)
                        .accessibilityFocused($oben).id("oben")
                        .accessibilityIdentifier("auftrag-frage")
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
                } header: {
                    Text(probe.neu ? "Neue Situation" : "Ein Beispiel")
                }
                Section("Welche Antwort passt zum Auftrag?") {
                    ForEach(probe.frage.auswahl.indices, id: \.self) { index in
                        Button {
                            ton.stoppe()
                            probe.wählen(index)
                        } label: {
                            Label(probe.frage.auswahl[index],
                                  systemImage: probe.auswahl == index ? "checkmark.circle.fill" : "circle")
                                .frame(minHeight: 44)
                        }
                        .accessibilityAddTraits(probe.auswahl == index ? .isSelected : [])
                        .accessibilityIdentifier("auftrag-wahl-\(index)")
                        .disabled(probe.passt)
                    }
                    if !probe.passt {
                        Button("Auswahl prüfen") {
                            ton.stoppe()
                            probe.prüfen()
                        }.disabled(probe.auswahl == nil || probe.bestätigt)
                            .accessibilityIdentifier("auftrag-pruefen")
                    }
                }
                if let grund = probe.grund {
                    Section {
                        Text(probe.passt ? (probe.mitHilfe || hilfe > 0 ? "Mit Hilfe passt es." : "Das passt zum Auftrag.") :
                            "Schau noch einmal auf das Auftragswort. Versuche die andere Antwort und erkläre deine Wahl.")
                            .font(.headline).accessibilityFocused($hinweis)
                            .accessibilityIdentifier("auftrag-rueckmeldung")
                        Text(grund)
                        if let stimme {
                            vorlesen("Erklärung hören", grund, stimme)
                        }
                        if probe.passt && !probe.neu {
                            Button("Jetzt in einer neuen Situation") {
                                ton.stoppe()
                                hilfe = 0
                                probe.weiter()
                                scroll.scrollTo("oben", anchor: .top)
                                oben = true
                            }.accessibilityIdentifier("auftrag-weiter")
                        } else if probe.passt {
                            Text(plan.kontrolle)
                            Button("Zur eigenen Aufgabe") { zurück() }
                                .accessibilityIdentifier("auftrag-zurueck")
                        }
                    }.id("ergebnis")
                }
                if !probe.passt {
                    Section("Brauchst du eine Idee?") {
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
            .onChange(of: probe.bestätigt) {
                if probe.bestätigt {
                    scroll.scrollTo("ergebnis", anchor: .center)
                    hinweis = true
                }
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
