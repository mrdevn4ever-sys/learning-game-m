import SwiftUI
import TaskEngine

extension Reisefach {
    var sprachstimmen: [String] {
        switch self {
        case .englisch: ["en-GB", "en-US"]
        case .franzoesisch: ["fr-CH", "fr-FR"]
        default: ["de-CH", "de-DE"]
        }
    }
    var sprachort: Locale { Locale(identifier: sprachstimmen[0]) }
}

@MainActor
struct WortkartenView: View {
    let ort: Reisekanton
    let klasse: Int
    let fach: Reisefach
    let journal: Sprachjournal
    let eintragen: (Sprachjournal.Inhalt) -> Void
    @State private var richtung = Sprachjournal.Richtung.verstehen
    @State private var suche = ""
    @State private var auswahl: Lernstation?
    @State private var nurFällige = false

    var body: some View {
        Group {
            if let s = auswahl {
                Wortblatt(s: s, richtung: richtung, eintragen: eintragen, zurück: { auswahl = nil })
                    .id(s.id)
            } else {
                TimelineView(.periodic(from: .now, by: 60)) { datum in
                    liste(Int64(datum.date.timeIntervalSince1970))
                }
            }
        }.navigationTitle("Mein Wortschatz").navigationBarTitleDisplayMode(.inline)
    }

    private func liste(_ jetzt: Int64) -> some View {
        let alle = Sprachjournal.vorrat(ort, klasse, fach)
        let gruppe = alle.filter { s in
            (suche.isEmpty || richtung.aufgabe(s).localizedStandardContains(suche)
                || s.bereich.localizedStandardContains(suche) || s.code.localizedStandardContains(suche)) && (!nurFällige || journal.stand(s, richtung, jetzt: jetzt) == .fällig)
        }
        let geordnet = journal.sortieren(gruppe, richtung, jetzt: jetzt)
        return List {
            Section {
                Text("\(fach.titel) · \(ort.rawValue) · bis Klasse \(klasse)").font(.headline)
                Text("Jede Karte zeigt einen Ausdruck aus einem Satz. Entdecke die Bedeutung oder schreibe den Ausdruck selbst. Beide Wege kannst du getrennt wiederholen.")
                Picker("Richtung", selection: $richtung) {
                    ForEach(Sprachjournal.Richtung.allCases, id: \.self) { r in Text(r.titel).tag(r) }
                }.accessibilityIdentifier("wort-richtung")
                TextField("Vorderseite oder Bereich suchen", text: $suche)
                    .autocorrectionDisabled().textInputAutocapitalization(.never)
                    .accessibilityIdentifier("wort-suche")
                if !suche.isEmpty { Button("Suche leeren") { suche = "" } }
                Toggle("Heute wiederholen", isOn: $nurFällige).accessibilityIdentifier("wort-faellig")
                Text("Fällige Karten stehen oben. Nach dem Aufdecken oder einer Abweichung kommen sie nach einem Tag wieder, bei gleichem Wortlaut nach drei Tagen.").font(.callout)
            }
            Section("\(geordnet.count) von \(alle.count) Karten") {
                if geordnet.isEmpty {
                    Text(nurFällige ? "In dieser Auswahl ist heute nichts fällig." : "Kein Treffer. Versuche ein kürzeres Wort.")
                }
                ForEach(geordnet) { s in
                    let stand = journal.stand(s, richtung, jetzt: jetzt)
                    Button {
                        auswahl = s
                    } label: {
                        VStack(alignment: .leading, spacing: 6) {
                            Text(richtung.aufgabe(s)).font(.title3.bold())
                                .environment(\.locale, richtung == .verstehen ? fach.sprachort : Reisefach.deutsch.sprachort)
                            Text("\(s.klasse). Klasse · " + s.bereich).foregroundStyle(.primary)
                            Text(stand.titel).font(.callout.bold())
                            if case .warten(let zeit) = stand {
                                Text("Erneut ab " + Date(timeIntervalSince1970: TimeInterval(zeit))
                                    .formatted(date: .abbreviated, time: .shortened)).font(.footnote)
                            }
                        }.frame(minHeight: 44).padding(.vertical, 4)
                    }.accessibilityIdentifier("wort-" + s.code)
                }
            }
        }.scrollDismissesKeyboard(.interactively)
    }
}

@MainActor
private struct Wortblatt: View {
    let s: Lernstation
    let richtung: Sprachjournal.Richtung
    let eintragen: (Sprachjournal.Inhalt) -> Void
    let zurück: () -> Void
    @State private var versuch = ""
    @State private var vergleich: Sprachjournal.Abgleich?
    @State private var ton = Vorleseauftrag()
    @State private var stimme: String?
    @State private var geprüft = false
    @State private var status = ""
    @FocusState private var schreibt: Bool
    @AccessibilityFocusState private var ergebnis: Bool
    @Environment(\.scenePhase) private var phase

    private var verstehen: Bool { richtung == .verstehen }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Button("Alle Wortkarten", action: zurück).accessibilityIdentifier("wort-liste")
                Text(s.bereich).font(.headline)
                Text(richtung.aufgabe(s)).font(.largeTitle.bold())
                    .environment(\.locale, verstehen ? s.fach.sprachort : Reisefach.deutsch.sprachort)
                    .accessibilityIdentifier("wort-vorn")
                if verstehen { abspielen }
                if let vergleich {
                    Text(vergleich.text).font(.headline).accessibilityFocused($ergebnis)
                        .accessibilityIdentifier("wort-rueckmeldung")
                    if vergleich != .aufgedeckt { Text("Deine Eingabe · " + versuch) }
                    Text(richtung.erwartung(s)).font(.title.bold())
                        .environment(\.locale, verstehen ? Reisefach.deutsch.sprachort : s.fach.sprachort)
                        .accessibilityIdentifier("wort-hinten")
                    if !verstehen { abspielen }
                    Text("Im Zusammenhang · " + s.titel).font(.headline).accessibilityIdentifier("wort-titel")
                    Text(s.impuls ?? "").font(.title3).environment(\.locale, s.fach.sprachort)
                    Button("Ganzen Text hören") { sprechen(s.impuls) }.disabled(!geprüft)
                    Text("Sprich den Ausdruck nach. Kannst du ihn in einem anderen Satz brauchen?")
                    Button("Weitere Karte wählen", action: zurück).buttonStyle(.borderedProminent)
                } else {
                    Text(verstehen ? "Was bedeutet der Ausdruck auf Deutsch?" : "Wie heisst der Ausdruck aus der Station auf " + s.fach.titel + "?")
                    TextField("Mein Versuch", text: $versuch, axis: .vertical)
                        .focused($schreibt).textFieldStyle(.roundedBorder)
                        .autocorrectionDisabled().textInputAutocapitalization(.never)
                        .accessibilityIdentifier("wort-eingabe")
                    Text("Das Heft merkt sich die Karte, die Richtung und das Vergleichsergebnis. Deine Eingabe bleibt auf dieser Seite.").font(.callout)
                    Button("Wortlaut vergleichen") {
                        if let v = richtung.vergleich(versuch, mit: s) { abschliessen(v) }
                    }.disabled(richtung.vergleich(versuch, mit: s) == nil)
                        .buttonStyle(.borderedProminent).accessibilityIdentifier("wort-vergleichen")
                    Button("Direkt nachschauen") { abschliessen(.aufgedeckt) }.accessibilityIdentifier("wort-aufdecken")
                }
                if !status.isEmpty {
                    Text(status)
                    Button("Ton stoppen") { stoppen() }
                }
            }.buttonStyle(.bordered).controlSize(.large)
                .frame(maxWidth: 640, alignment: .leading).padding().frame(maxWidth: .infinity)
        }
        .task {
            let id = await ton.stimme(für: s.fach.sprachstimmen)
            if !Task.isCancelled { stimme = id; geprüft = true }
        }
        .onDisappear { stoppen() }
        .onChange(of: phase) { if phase != .active { stoppen() } }
        .scrollDismissesKeyboard(.interactively)
    }

    private var abspielen: some View {
        Button { sprechen(s.wort) } label: { Label("Ausdruck hören", systemImage: "speaker.wave.2") }
            .disabled(!geprüft).accessibilityIdentifier("wort-ton")
    }

    private func abschliessen(_ wert: Sprachjournal.Abgleich) {
        guard phase == .active, vergleich == nil else { return }
        stoppen()
        schreibt = false
        vergleich = wert
        ergebnis = true
        eintragen(.karte(s.code, richtung, wert))
    }

    private func sprechen(_ text: String?) {
        guard phase == .active, let text else { return }
        guard let stimme else {
            stoppen()
            status = "Keine passende Stimme. Lies den Ausdruck selbst."
            return
        }
        guard !ton.bearbeitet(text, stimmenID: stimme) else { return }
        status = "Ton wird vorbereitet …"
        ton.sprich(text, stimmenID: stimme, gestartet: { status = "Ton gestartet" },
                   fehlt: { status = "Ton fehlt. Der Text bleibt sichtbar." })
    }

    private func stoppen() { ton.stoppe(); status = "" }
}
