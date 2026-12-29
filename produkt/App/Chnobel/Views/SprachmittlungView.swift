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
    private struct Übung: Identifiable {
        let id = UUID()
        let spur: Hörspur
    }
    @State private var übung: Übung?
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
                        if runde.beispielVorherGeöffnet && !runde.beispiel {
                            Text("Du hast dieses Beispiel schon geöffnet. Probiere es jetzt mit eigenen Worten.")
                                .font(.callout).accessibilityIdentifier("post-beispiel-bekannt")
                        }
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
        .writingToolsBehavior(.disabled)
        .privacySensitive()
        .accessibilityHidden(phase != .active)
        .overlay { if phase != .active { Color(uiColor: .systemBackground).ignoresSafeArea() } }
        .sheet(item: $übung, onDismiss: {
            if phase == .active && vergleich != nil { fokus = .antwort }
        }) { wert in
            HörspurView(spur: wert.spur, mitHeft: eintragen != nil)
        }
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
        .onDisappear {
            stoppen()
            // Eine bildschirmfüllende Hörprobe verdeckt das Formular nur vorübergehend.
            if übung == nil { entwurf = "" }
        }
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
            Text("Das Heft merkt sich pro Nachricht den ersten Vergleich dieser Runde, Hilfen, Tonstart und Mitlesen. Ein schon geöffnetes Beispiel zählt auch bei «Noch einmal üben».").font(.callout)
        }
        TextField("Deine Nachricht", text: $entwurf, axis: .vertical)
            .focused($schreibt).lineLimit(2...5)
            .autocorrectionDisabled().privacySensitive().writingToolsBehavior(.disabled)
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
                Text(gezeigt.hilfetext).font(.subheadline).accessibilityIdentifier("post-hilfen")
                Button {
                    guard phase == .active, übung == nil, let spur = runde.nachhören(folge: .random(in: 0..<8)) else { return }
                    stoppen()
                    schreibt = false
                    übung = Übung(spur: spur)
                } label: {
                    Label("Angaben einzeln prüfen", systemImage: "ear").frame(minHeight: 44)
                }.accessibilityIdentifier("post-einzeln")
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
            Text("Hier siehst du den ersten Vergleich dieser Runde. Ob du alles gehört hast oder wie du sprichst, kann Chnobel daraus nicht sagen.")
            Button("Noch einmal üben") {
                stoppen()
                runde.wiederholen()
                vorwissen = false
                ende = false
                bewegen(.start, scroll)
            }.frame(minHeight: 44).accessibilityIdentifier("post-wiederholen")
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("post-ende")
    }

    @ViewBuilder private func ersterVergleich(_ titel: String, _ versuch: Nachrichtenrunde.Versuch?) -> some View {
        Text(titel).font(.headline)
        if let versuch {
            Text(versuch.hilfetext)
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

@MainActor
private struct HörspurView: View {
    @State var spur: Hörspur
    let mitHeft: Bool
    @Environment(\.dismiss) private var zurück
    @Environment(\.scenePhase) private var phase
    @AccessibilityFocusState private var fokus: String?

    var body: some View {
        NavigationStack {
            ScrollViewReader { scroll in
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        if let name = spur.name {
                            Text("Angabe \(spur.platz + 1) von \(spur.anzahl) · " + name)
                                .font(.title2.bold()).accessibilityAddTraits(.isHeader)
                                .id("anfang").accessibilityFocused($fokus, equals: "anfang")
                                .accessibilityIdentifier("hoerspur-angabe")
                            Text(spur.start)
                            Zielton(text: name + ". " + spur.start, fach: .deutsch, freigegeben: true,
                                    kennung: "hoerspur-ton-auftrag", bezeichnung: "Auftrag") {}
                            original(spur.nachricht, "Nachricht", "nachricht")
                            auswahl(spur.platz).id(spur.platz)
                        } else {
                            Text("Alle Angaben verglichen").font(.title2.bold())
                                .id("anfang").accessibilityFocused($fokus, equals: "anfang")
                                .accessibilityIdentifier("hoerspur-ende")
                            Text("Gib die Nachricht nun in eigenen Worten weiter. Vergleiche danach mit einer Möglichkeit.")
                            if let muster = spur.muster {
                                DisclosureGroup("Ein möglicher Wortlaut") {
                                    Text(muster).padding(.top, 8)
                                    Zielton(text: muster, fach: .deutsch, freigegeben: true,
                                            kennung: "hoerspur-muster", bezeichnung: "Beispiel") {}
                                }
                            }
                            Button("Zurück zu deinem Text") { zurück() }.accessibilityIdentifier("hoerspur-text")
                        }
                        Text(mitHeft ? "Diese Übung ändert deinen ersten Vergleich im Heft nicht."
                                     : "Du übst hier ohne Eintrag ins Heft. Dein Text bleibt auf der Nachrichtenseite.")
                            .font(.footnote).foregroundStyle(.secondary)
                            .accessibilityIdentifier("hoerspur-heft")
                    }.buttonStyle(.bordered).controlSize(.large)
                        .frame(maxWidth: 620, alignment: .leading)
                        .padding().frame(maxWidth: .infinity)
                }.onChange(of: spur) { alt, neu in
                    guard alt.geprüft != neu.geprüft || alt.platz != neu.platz || alt.hilfe != neu.hilfe else { return }
                    let ort = neu.geprüft ? "grund" : (neu.tipp != nil && !alt.hilfe ? "tipp" : "anfang")
                    scroll.scrollTo(ort, anchor: .top)
                    fokus = ort
                }
            }.navigationTitle("Genau hinhören").navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Schliessen") { zurück() }.accessibilityIdentifier("hoerspur-zu")
                    }
                }
        }
        .privacySensitive()
        .accessibilityHidden(phase != .active)
        .overlay { if phase != .active { Color(uiColor: .systemBackground).ignoresSafeArea() } }
    }

    @ViewBuilder private func original(_ text: String, _ titel: String, _ id: String) -> some View {
        Text(text).font(.title3).environment(\.locale, spur.sprachfach.sprachort)
            .accessibilityIdentifier("hoerspur-" + id)
        Zielton(text: text, fach: spur.sprachfach, freigegeben: true,
                kennung: "hoerspur-ton-" + id, originalsprache: true, bezeichnung: titel) {}
    }

    @ViewBuilder private func auswahl(_ nr: Int) -> some View {
        if let grund = spur.begründung, let beleg = spur.beleg {
            Text(grund).font(.headline).id("grund").accessibilityFocused($fokus, equals: "grund")
                .accessibilityIdentifier("hoerspur-grund")
            original(beleg, "Die Stelle in der Nachricht", "beleg")
            Zielton(text: grund, fach: .deutsch, freigegeben: true,
                    kennung: "hoerspur-ton-grund", bezeichnung: "Erklärung") {}
            Button(spur.passt ? (nr + 1 == spur.anzahl ? "Selbst weitergeben" : "Nächste Angabe") : "Noch einmal wählen") {
                if phase == .active { spur.weiter(bei: nr) }
            }.buttonStyle(.borderedProminent).accessibilityIdentifier("hoerspur-weiter")
        } else {
            let ideen = spur.möglichkeiten
            ForEach(ideen.indices, id: \.self) { i in
                Button {
                    if phase == .active { spur.wählen(i, bei: nr) }
                } label: {
                    Label(ideen[i], systemImage: spur.wahl == i ? "checkmark.circle.fill" : "circle")
                        .multilineTextAlignment(.leading).frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                }.accessibilityLabel(Text(ideen[i]))
                    .accessibilityAddTraits(spur.wahl == i ? .isSelected : [])
                    .accessibilityIdentifier("hoerspur-wahl-" + String(i))
            }
            Zielton(text: "Was passt? Eins. " + ideen.joined(separator: ". Zwei. "),
                    fach: .deutsch, freigegeben: true, kennung: "hoerspur-ton-wahl", bezeichnung: "Beide Angaben") {}
            if let tipp = spur.tipp {
                Text(tipp).id("tipp").accessibilityFocused($fokus, equals: "tipp")
                    .accessibilityIdentifier("hoerspur-tipp")
                Zielton(text: tipp, fach: .deutsch, freigegeben: true,
                        kennung: "hoerspur-ton-tipp", bezeichnung: "Tipp") {}
            } else {
                Button("Worauf achte ich?") { spur.helfen(bei: nr) }.accessibilityIdentifier("hoerspur-hilfe")
            }
            Button("Angabe prüfen") { if phase == .active { spur.prüfen(bei: nr) } }
                .disabled(spur.wahl == nil).buttonStyle(.borderedProminent).accessibilityIdentifier("hoerspur-pruefen")
        }
    }
}
