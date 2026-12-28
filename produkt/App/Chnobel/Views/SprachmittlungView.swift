import SwiftUI
import TaskEngine

/// Kein Mikrofon, kein Textverlauf. Die Lesefassung bleibt nach dem
/// Schliessen als genutzter Zugang für die aktuelle Nachricht markiert.
@MainActor
struct SprachmittlungView: View {
    @State private var runde: Nachrichtenrunde
    @State private var stimme: String?
    @State private var geprüft = false
    @State private var ton = Vorleseauftrag()
    @State private var fehler = false
    @State private var wartet = false
    @State private var wiedergabe: UUID?
    @State private var offen = false
    @State private var entwurf = ""
    @State private var vergleich: Sprachmittlung.Vergleich?
    @State private var ende = false
    @FocusState private var schreibt: Bool
    @AccessibilityFocusState private var fokus: Feld?
    @Environment(\.scenePhase) private var phase
    private enum Feld: Hashable { case start, antwort, ende }

    private let eintragen: ((Sprachjournal.Inhalt) -> Void)?

    init(_ start: Nachrichtenrunde, eintragen: ((Sprachjournal.Inhalt) -> Void)? = nil) {
        self.eintragen = eintragen
        _runde = State(initialValue: start)
    }

    var body: some View {
        ScrollViewReader { scroll in
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    if ende {
                        rückblick(scroll)
                    } else {
                        Text(runde.serie.titel).font(.largeTitle.bold())
                            .accessibilityAddTraits(.isHeader)
                            .accessibilityFocused($fokus, equals: .start).id(Feld.start)
                        Label("Nachricht \(runde.nummer + 1) von 2", systemImage: "envelope")
                            .font(.headline)
                        Text(runde.aktuell.auftrag).font(.title3)
                        if runde.nummer == 0 {
                            DisclosureGroup("Wörter zum Einstieg", isExpanded: Binding(
                                get: { vorwissen },
                                set: { wert in
                                    vorwissen = wert
                                    if wert { runde.einsteigen() }
                                }
                            )) { Text(runde.serie.vorwissen).padding(.vertical, 8) }
                            .frame(minHeight: 44)
                        }
                        hören
                        eingabe(scroll)
                        hilfen
                        if runde.letzte != nil || runde.beispiel {
                            Button(runde.nummer == 0 ? "Eine neue Nachricht" : "Runde beenden") {
                                stoppen()
                                schreibt = false
                                entwurf = ""
                                vergleich = nil
                                offen = false
                                fehler = false
                                if runde.weiter() { bewegen(.start, scroll) }
                                else { ende = true; bewegen(.ende, scroll) }
                            }
                            .buttonStyle(.borderedProminent).controlSize(.large)
                            .accessibilityIdentifier("post-weiter")
                        }
                    }
                }
                .frame(maxWidth: 640, alignment: .leading)
                .padding(20).frame(maxWidth: .infinity)
            }
            .scrollDismissesKeyboard(.interactively)
        }
        .background(Color(uiColor: .systemGroupedBackground))
        .navigationTitle("Hören und weitergeben")
        .navigationBarTitleDisplayMode(.inline)
        .task(id: runde.serie.id) {
            let sprachen = runde.serie.fach == "englisch" ? ["en-GB", "en-US"] : ["fr-CH", "fr-FR"]
            let id = await ton.stimme(für: sprachen)
            guard !Task.isCancelled else { return }
            stimme = id
            geprüft = true
        }
        .task(id: wiedergabe) {
            guard let id = wiedergabe else { return }
            await ton.bisTonende()
            if !Task.isCancelled && id == wiedergabe { wiedergabe = nil }
        }
        .onDisappear { stoppen(); entwurf = "" }
        .onChange(of: phase) { if phase != .active { stoppen(); schreibt = false } }
    }

    @State private var vorwissen = false

    private var hören: some View {
        VStack(alignment: .leading, spacing: 12) {
            if let stimme {
                Button {
                    guard !wartet, phase == .active else { return }
                    let auftrag = runde.anfordern()
                    wartet = true
                    wiedergabe = UUID()
                    fehler = false
                    ton.sprich(runde.aktuell.ton, stimmenID: stimme, gestartet: {
                        guard phase == .active else { return }
                        wartet = false
                        runde.tonstart(auftrag)
                    }, fehlt: {
                        wartet = false
                        wiedergabe = nil
                        runde.abbrechen()
                        fehler = true
                    })
                } label: {
                    Label(wartet ? "Ton wird vorbereitet" : runde.gestartet ? "Noch einmal hören" : "Nachricht hören",
                          systemImage: "speaker.wave.2.fill").frame(minHeight: 44)
                }
                .buttonStyle(.borderedProminent).disabled(wartet).accessibilityIdentifier("post-ton")
                if wartet || wiedergabe != nil {
                    Button("Ton stoppen", action: stoppen).frame(minHeight: 44)
                }
            } else if geprüft {
                Text("Keine passende Stimme gefunden. Du kannst die Nachricht lesen und auf Deutsch weitergeben.")
            } else {
                ProgressView("Stimme suchen …")
            }
            if fehler { Tonhinweis() }
            Button {
                offen.toggle()
                if offen { runde.mitlesen() }
            } label: {
                Label(offen ? "Nachricht zuklappen" : "Nachricht lesen", systemImage: "text.book.closed")
                    .frame(minHeight: 44)
            }
            .accessibilityIdentifier("post-mitlesen")
            if offen {
                Text(runde.aktuell.ton)
                    .font(.title2).lineSpacing(6)
                    .environment(\.locale, Locale(identifier: runde.serie.fach == "englisch" ? "en_GB" : "fr_CH"))
                    .accessibilityIdentifier("post-lesefassung")
            }
            Text(runde.zugang.rawValue).font(.callout)
                .accessibilityIdentifier("post-zugang")
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 18))
    }

    @ViewBuilder private func eingabe(_ scroll: ScrollViewProxy) -> some View {
        Text("Deine kurze Nachricht auf Deutsch").font(.headline)
        Text("Schreibe nur die Angaben aus der Aufgabe. Lass persönliche Daten weg. Dein Text bleibt auf dieser Seite.")
            .font(.callout)
        if eintragen != nil {
            Text("Beim ersten Vergleich pro Nachricht merkt sich das Heft das Ergebnis, geöffnete Hilfen, Tonstart und Mitlesen.").font(.callout)
        }
        TextField("Deine Nachricht", text: $entwurf, axis: .vertical)
            .focused($schreibt).lineLimit(2...5)
            .autocorrectionDisabled().privacySensitive()
            .textFieldStyle(.roundedBorder)
            .onChange(of: entwurf) { vergleich = nil }
            .accessibilityIdentifier("post-eingabe")
        Button("Mit der Nachricht vergleichen") {
            schreibt = false
            stoppen()
            let vergleichswert = runde.prüfen(entwurf)
            vergleich = vergleichswert?.stand ?? runde.aktuell.vergleichen(entwurf)
            if let v = vergleichswert, !v.nachRückmeldung {
                eintragen?(.nachricht(runde.serie.id, runde.nummer, v))
            }
            bewegen(.antwort, scroll)
        }
        .buttonStyle(.borderedProminent).controlSize(.large)
        .disabled(runde.zugang == .ohneTon)
        .accessibilityIdentifier("post-vergleichen")
        if let vergleich {
            Text(runde.aktuell.erkläre(vergleich))
                .font(.headline).accessibilityIdentifier("post-antwort")
                .accessibilityFocused($fokus, equals: .antwort).id(Feld.antwort)
            if vergleich != .leer && vergleich != .zuLang, let gezeigt = runde.letzte {
                Text(gezeigt.zugang.rawValue).font(.subheadline)
                if gezeigt.nachBeispiel { Text("Du hast das Beispiel vorher geöffnet.") }
                else if gezeigt.hilfen > 0 { Text("Du hast vorher eine Hilfe geöffnet.") }
                if gezeigt.nachRückmeldung { Text("Das war ein weiterer Versuch.") }
            }
        }
    }

    @ViewBuilder private var hilfen: some View {
        if runde.hilfen < 2 {
            Button(runde.hilfen == 0 ? "Worauf achte ich?" : "Wie sortiere ich die Angaben?") { runde.helfen() }
                .frame(minHeight: 44).accessibilityIdentifier("post-tipp")
        }
        if runde.hilfen >= 1 { Text(runde.aktuell.tipp) }
        if runde.hilfen >= 2 { Text(runde.aktuell.ordnung) }
        if runde.beispiel {
            Text("Ein möglicher Wortlaut").font(.headline)
            Text(runde.aktuell.beispiel).accessibilityIdentifier("post-muster")
        } else {
            Button("Beispiel zeigen") { runde.zeigen() }
                .frame(minHeight: 44).accessibilityIdentifier("post-beispiel")
        }
    }

    private func rückblick(_ scroll: ScrollViewProxy) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Deine zwei Nachrichten").font(.title.bold())
                .accessibilityFocused($fokus, equals: .ende).id(Feld.ende)
            ersterVergleich("Erste Nachricht", runde.vorher)
            ersterVergleich("Neue Nachricht", runde.erste)
            Text("Hier siehst du den jeweils ersten Vergleich. Ob du alles gehört hast oder wie du sprichst, kann Chnobel daraus nicht sagen.")
            Button("Noch einmal üben") {
                if let neu = Nachrichtenrunde(runde.serie) {
                    runde = neu
                    vorwissen = false
                    ende = false
                    bewegen(.start, scroll)
                }
            }.frame(minHeight: 44)
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("post-ende")
    }

    @ViewBuilder private func ersterVergleich(_ titel: String, _ versuch: Nachrichtenrunde.Versuch?) -> some View {
        Text(titel).font(.headline)
        if let versuch {
            Text(versuch.zugang.rawValue)
            if versuch.nachBeispiel { Text("Beispiel vorher geöffnet") }
            else if versuch.hilfen > 0 { Text("Hilfe vorher geöffnet") }
            Text(versuch.stand == .passend ? "Die erkannten Angaben passen." : "Der Vergleich ist noch offen.")
        } else {
            Text("Kein Text verglichen.")
        }
    }

    private func stoppen() {
        runde.abbrechen()
        ton.stoppe()
        wiedergabe = nil
        wartet = false
    }

    private func bewegen(_ feld: Feld, _ scroll: ScrollViewProxy) {
        Task { @MainActor in
            await Task.yield()
            guard phase == .active else { return }
            scroll.scrollTo(feld, anchor: .top)
            fokus = feld
        }
    }
}
