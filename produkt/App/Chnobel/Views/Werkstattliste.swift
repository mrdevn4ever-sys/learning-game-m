import SwiftUI
import TaskEngine

/// Ein Termin ist eine bewusst gewählte Bitte um Wiederholung. Die
/// Fälligkeit steuert nur die Reihenfolge in der aktuellen Klasse.
@MainActor
struct Werkstattliste: View {
    let heft: Lernreise
    let beschäftigt: Bool
    let verfügbar: Bool
    let senden: (Lernreise.Aktion) -> Void
    @Environment(\.dismiss) private var schliessen
    @Environment(\.scenePhase) private var phase
    @State private var auswahl: [Werkstattregister.Angebot]?
    @State private var fehlend = false
    @State private var zeitfrage = false

    var body: some View {
        NavigationStack {
            Group {
                if !verfügbar {
                    ContentUnavailableView("Änderung nicht bestätigt", systemImage: "exclamationmark.triangle",
                                           description: Text("Schliesse das Blatt und lade die Lernreise neu."))
                } else if let auswahl {
                    TimelineView(.periodic(from: .now, by: 60)) { _ in
                        let jetzt = Int64(Date().timeIntervalSince1970)
                        liste(auswahl, heft.werkstattplan(jetzt: jetzt), zeitGültig: heft.werkstattzeitGültig(jetzt))
                    }

                } else {
                    ProgressView("Werkstätten ordnen …")
                }
            }
            .navigationTitle("Meine Werkstätten")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Schliessen") { schliessen() }
                        .accessibilityIdentifier("termine-schliessen")
                        .disabled(beschäftigt)
                }
            }
        }
        .interactiveDismissDisabled(beschäftigt)
        .confirmationDialog("Übungszeiten für dieses Bildprofil neu beginnen?", isPresented: $zeitfrage, titleVisibility: .visible) {
            Button("Neue Uhrzeit verwenden") { senden(.werkstattzeitNeuV1) }
            Button("Abbrechen", role: .cancel) {}
        } message: {
            Text("Die alten Wünsche aller Klassen und Kantone bleiben erhalten. Wähle für sie einen neuen Termin. Die übrigen Heftdaten und das Zeitlimit bleiben gleich.")
        }
        .fontDesign(.rounded)
        .privacySensitive()
        .accessibilityHidden(phase != .active)
        .overlay { if phase != .active { Color(uiColor: .systemBackground).ignoresSafeArea() } }
        .task {
            let kanton = heft.kanton
            let klasse = heft.stufe
            let daten = await Task.detached(priority: .medium) {
                Werkstattregister(kanton)?.angebote.filter { $0.klasse == klasse }
            }.value
            guard !Task.isCancelled else { return }
            auswahl = daten ?? []
            fehlend = daten == nil
        }
    }

    private func liste(_ angebote: [Werkstattregister.Angebot], _ termine: [Werkstatttermin], zeitGültig: Bool) -> some View {
        let gemerkt = Set(termine.map(\.id))
        return List {
            Section {
                Text("Tippe auf eine Aufgabe zum Üben. Wähle darunter, wann du sie noch einmal sehen willst. Du kannst das auch nach dem Üben entscheiden.")
                Text("Die Termine bleiben auf diesem Gerät. Es gibt keine Mitteilung. Dein Wunsch bleibt stehen, bis du ihn änderst oder entfernst.")
                    .font(.callout)
                if fehlend { Text("Die Aufgaben konnten nicht geladen werden. Deine Termine kannst du weiterhin entfernen.") }
                if !zeitGültig {
                    Label("Die Gerätezeit ist unklar. Prüfe die Uhr mit einer erwachsenen Person. Bis dahin zeigen wir keine Fälligkeit an.", systemImage: "clock.badge.questionmark")
                    Button("Die Uhr wurde geprüft") { zeitfrage = true }.frame(minHeight: 44)
                }
            } header: { Text("\(heft.kanton.rawValue) · \(heft.stufe). Klasse") }
            if !termine.isEmpty {
                Section("Vorgemerkt") {
                    ForEach(termine) { t in
                        if let a = angebote.first(where: { $0.id == t.id }) {
                            zeile(a, t, zeitGültig: zeitGültig)
                        } else {
                            VStack(alignment: .leading) {
                                Text("Diese Aufgabe ist hier nicht mehr verfügbar.")
                                Text(verbatim: t.id).font(.caption)
                                entfernen(t.id).disabled(!zeitGültig)
                            }
                        }
                    }
                }
            }
            if angebote.contains(where: { !gemerkt.contains($0.id) }) {
                Section("Zum Ausprobieren") {
                    ForEach(angebote.filter { !gemerkt.contains($0.id) }) { a in
                        zeile(a, nil, zeitGültig: zeitGültig)
                    }
                }
            }
        }
        .disabled(beschäftigt || phase != .active)
        .overlay { if beschäftigt { ProgressView("Wunsch sichern …").padding().background(.regularMaterial, in: Capsule()) } }
    }

    private func zeile(_ a: Werkstattregister.Angebot, _ termin: Werkstatttermin?, zeitGültig: Bool) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            NavigationLink {
                aufgabe(a)
            } label: {
                VStack(alignment: .leading, spacing: 4) {
                    Label(a.titel, systemImage: a.fach.symbol).font(.headline)
                    Text(a.fach.titel + (a.vorgriff ? " · Zum Schnuppern" : "")).font(.callout)
                }.frame(minHeight: 48)
            }
            .accessibilityIdentifier("termine-start-" + a.id)
            .buttonStyle(.borderless)
            if let termin {
                let tag = Date(timeIntervalSince1970: TimeInterval(termin.fälligAb))
                Text(!zeitGültig ? "Zuerst die Uhr prüfen" : termin.uhrUnsicher ? "Termin neu wählen" : termin.fällig ? "Zum Wiederholen bereit" :
                    "Wiederholen ab " + tag.formatted(date: .abbreviated, time: .shortened))
                    .font(.body.bold()).accessibilityIdentifier("termine-datum-" + a.id)
            }
            Menu {
                ForEach([Werkstattabstand.tag, .drei, .woche], id: \.rawValue) { art in
                    Button(art.titel) { senden(.werkstattV1(a.id, art)) }
                        .accessibilityIdentifier("termin-" + art.rawValue)
                }
                if termin != nil { entfernen(a.id) }
            } label: {
                Label(termin == nil ? "Noch einmal üben" : "Termin ändern", systemImage: "calendar")
                    .frame(minHeight: 44)
            }
            .buttonStyle(.borderless)
            .disabled(!zeitGültig)
            .accessibilityLabel((termin == nil ? "Vormerken · " : "Termin ändern · ") + a.titel)
            .accessibilityIdentifier("termine-wahl-" + a.id)
        }.padding(.vertical, 4)
    }

    private func entfernen(_ id: String) -> some View {
        Button(Werkstattabstand.entfernen.titel) { senden(.werkstattV1(id, .entfernen)) }
            .accessibilityIdentifier("termin-entfernen")
    }

    @ViewBuilder private func aufgabe(_ a: Werkstattregister.Angebot) -> some View {
        if let praxis = Praxisangebot.alle.first(where: { $0.id == a.id }) {
            Praxisziel(angebot: praxis)
        } else if let fall = Forscherfall.alle.first(where: { $0.id == a.id }) {
            ForscherView(fall)
        } else if let paar = Sprachmittlung.alle.first(where: { $0.id == a.id }), let start = Nachrichtenrunde(paar) {
            SprachmittlungView(start)
        } else {
            Text("Diese Aufgabe ist nicht mehr verfügbar.")
        }
    }
}
