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
    @State private var entwurf = Nachrichtenentwurf()
    private var vergleich: Sprachmittlung.Vergleich? { entwurf.vergleich }
    private struct Übung: Identifiable {
        let id = UUID()
        let spur: Hörspur
    }
    @State private var übung: Übung?
    @State private var wechsel: Postwechsel?
    @State private var ende = false
    @FocusState private var schreibt: Bool
    @AccessibilityFocusState private var fokus: Feld?
    @Environment(\.scenePhase) private var phase
    private enum Feld: Hashable { case start, antwort, rückfrage, ende }

    struct Heft {
        let journal: Sprachjournal
        let ort: Reisekanton
        let klasse: Int
        let beschäftigt: Bool
        let verfügbar: Bool
        let eintragen: @MainActor (Sprachjournal.Inhalt) -> Void
    }

    private let heft: Heft?
    @State private var anfang: Int?

    init(_ start: Nachrichtenrunde, heft: Heft? = nil) {
        self.heft = heft
        _runde = State(initialValue: start)
    }

    /// Nur eingereichte Erstvergleiche belegen einen Platz im Journal.
    /// Auch bei übersprungenem Erstvergleich behält die zweite ihre Nummer.
    private var heftPasst: Bool {
        guard let heft else { return true }
        return heft.verfügbar && !heft.beschäftigt &&
            heft.journal.bestätigt(runde, ab: anfang, ort: heft.ort, klasse: heft.klasse)
    }

    private var weiterErlaubt: Bool {
        heftPasst && (runde.letzte != nil || runde.beispiel)
    }

    var body: some View {
        ScrollViewReader { scroll in
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    if ende && heftPasst {
                        rückblick(scroll)
                    } else {
                        Text(runde.serie.titel).font(.largeTitle.bold())
                            .accessibilityAddTraits(.isHeader)
                            .accessibilityFocused($fokus, equals: .start).id(Feld.start)
                        Label(runde.einzeln ? "Wiederholung · Nachricht \(runde.nummer + 1)" :
                              "Nachricht \(runde.nummer + 1) von 2", systemImage: "envelope")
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
                        if weiterErlaubt { wechselangebot(scroll) }
                    }
                }
                .disabled(!heftPasst)
                .frame(maxWidth: 640, alignment: .leading)
                .padding(20).frame(maxWidth: .infinity)
            }
            .scrollDismissesKeyboard(.interactively)
            .onChange(of: heftPasst) { _, passt in
                if !passt { entwurf.behalten() }
                if passt && vergleich != nil { bewegen(.antwort, scroll) }
            }
        }
        .background(Color(uiColor: .systemGroupedBackground))
        .writingToolsBehavior(.disabled)
        .privacySensitive()
        .accessibilityHidden(phase != .active)
        .overlay { if phase != .active { Color(uiColor: .systemBackground).ignoresSafeArea() } }
        .sheet(item: $übung, onDismiss: {
            if phase == .active && vergleich != nil { fokus = .antwort }
        }) { wert in
            HörspurView(spur: wert.spur, mitHeft: heft != nil, originalSichtbar: { spur in
                guard phase == .active, übung?.id == wert.id, !ende else { return }
                runde.originalGeöffnet(in: spur)
            }) { spur in
                guard übung?.id == wert.id else { return }
                runde.musterGeöffnet(in: spur)
            }
        }
        .sheet(item: $wechsel) { post in PostwechselView(runde: post) }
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
        .beiTonunterbruch { stoppen() }
        .onDisappear {
            stoppen()
            // Eine bildschirmfüllende Hörprobe verdeckt das Formular nur vorübergehend.
            if übung == nil { entwurf = Nachrichtenentwurf() }
        }
        .onChange(of: phase) {
            if phase != .active { stoppen(); schreibt = false; entwurf.behalten() }
        }
    }

    @ViewBuilder private func wechselangebot(_ scroll: ScrollViewProxy) -> some View {
        if let id = entwurf.rückfrage {
            Text("Dein Text wurde noch nicht verglichen. Möchtest du ihn behalten?")
                .font(.headline).id(Feld.rückfrage).accessibilityFocused($fokus, equals: .rückfrage)
                .accessibilityIdentifier("post-rueckfrage")
            Button("Weiterschreiben") {
                guard phase == .active, id == entwurf.rückfrage else { return }
                entwurf.behalten()
                schreibt = true
            }.buttonStyle(.borderedProminent).controlSize(.large).accessibilityIdentifier("post-behalten")
            Button("Text verwerfen und weiter", role: .destructive) {
                wechseln(scroll, verwerfen: id)
            }.buttonStyle(.bordered).controlSize(.large).accessibilityIdentifier("post-verwerfen")
        } else {
            Button(!runde.einzeln && runde.nummer == 0 ? "Eine neue Nachricht" : "Runde beenden") {
                wechseln(scroll)
            }
            .buttonStyle(.borderedProminent).controlSize(.large)
            .accessibilityIdentifier("post-weiter")
        }
    }

    private func wechseln(_ scroll: ScrollViewProxy, verwerfen id: UUID? = nil) {
        guard phase == .active, !ende, weiterErlaubt, übung == nil else { return }
        stoppen()
        schreibt = false
        let ziel = entwurf.wechseln(in: &runde, verwerfen: id)
        switch ziel {
        case .bleiben: return
        case .nachfragen: bewegen(.rückfrage, scroll)
        case .nächste, .ende:
            offen = false
            fehler = false
            ende = ziel == .ende
            bewegen(ende ? .ende : .start, scroll)
        }
    }

    @State private var vorwissen = false

    private var hören: some View {
        VStack(alignment: .leading, spacing: 12) {
            if let stimme {
                Button {
                    guard !wartet, phase == .active else { return }
                    let auftrag = runde.anfordern()
                    wartet = true
                    wiedergabe = auftrag
                    fehler = false
                    ton.sprich(runde.aktuell.ton, stimmenID: stimme, gestartet: {
                        guard phase == .active, auftrag == wiedergabe else { return }
                        wartet = false
                        runde.tonstart(auftrag)
                    }, fehlt: {
                        guard auftrag == wiedergabe else { return }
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
        if heft != nil {
            Text("Das Heft merkt sich pro Nachricht den ersten Vergleich dieser Runde, Hilfen, Tonstart und Mitlesen. Ein schon geöffnetes Beispiel zählt auch bei «Noch einmal üben».").font(.callout)
            Text("Du kannst auch nur das Beispiel lesen. Wenn du deinen Text vergleichst, warte kurz, bis der Eintrag gesichert ist.").font(.callout)
        }
        TextField("Deine Nachricht", text: $entwurf.text, axis: .vertical)
            .focused($schreibt).lineLimit(2...5)
            .autocorrectionDisabled().privacySensitive().writingToolsBehavior(.disabled)
            .textFieldStyle(.roundedBorder)
            .accessibilityIdentifier("post-eingabe")
        Button("Mit der Nachricht vergleichen") {
            guard phase == .active, !ende, heftPasst, runde.zugang != .ohneTon else { return }
            schreibt = false
            stoppen()
            let vergleichswert = entwurf.prüfen(in: &runde)
            if let heft, let v = vergleichswert, !v.nachRückmeldung {
                if anfang == nil { anfang = heft.journal.einträge.count }
                heft.eintragen(.nachricht(runde.serie.id, runde.nummer, v))
            } else {
                bewegen(.antwort, scroll)
            }
        }
        .buttonStyle(.borderedProminent).controlSize(.large)
        .disabled(runde.zugang == .ohneTon)
        .accessibilityIdentifier("post-vergleichen")
        if !heftPasst {
            if heft?.beschäftigt == true {
                ProgressView("Vergleich sichern …").accessibilityIdentifier("post-sichern")
            } else {
                Label("Der Eintrag ist nicht bestätigt. Schliesse die Stationen und lade die Lernreise erneut.",
                      systemImage: "exclamationmark.triangle")
                    .accessibilityIdentifier("post-ausstehend")
            }
        } else if let vergleich {
            Text(runde.aktuell.erkläre(vergleich))
                .font(.headline).accessibilityIdentifier("post-antwort")
                .accessibilityFocused($fokus, equals: .antwort).id(Feld.antwort)
            if vergleich != .leer && vergleich != .zuLang, let gezeigt = runde.letzte {
                Text("Beim letzten Vergleich · " + gezeigt.hilfetext).font(.subheadline).accessibilityIdentifier("post-hilfen")
                Button {
                    guard phase == .active, heftPasst, übung == nil, let spur = runde.nachhören(folge: .random(in: 0..<8)) else { return }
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
            Text(runde.einzeln ? "Deine Wiederholung" : "Deine zwei Nachrichten").font(.title.bold())
                .accessibilityFocused($fokus, equals: .ende).id(Feld.ende)
            if !runde.einzeln { ersterVergleich("Erste Nachricht", runde.vorher, 0) }
            ersterVergleich(runde.einzeln ? "Nachricht \(runde.nummer + 1)" : "Neue Nachricht", runde.erste, runde.nummer)
            Text("Hier siehst du den ersten Vergleich dieser Runde. Ob du alles gehört hast oder wie du sprichst, kann Chnobel daraus nicht sagen.")
            if let post = Postwechsel(runde.serie) {
                Button("Zwei neue Nachrichten weitergeben") { wechsel = post }
                    .frame(minHeight: 44).accessibilityIdentifier("post-wechsel")
            }
            Button("Noch einmal üben") {
                guard phase == .active, ende, heftPasst else { return }
                stoppen()
                runde.wiederholen()
                anfang = nil
                vorwissen = false
                ende = false
                bewegen(.start, scroll)
            }.frame(minHeight: 44).accessibilityIdentifier("post-wiederholen")
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("post-ende")
    }

    @ViewBuilder private func ersterVergleich(_ titel: String, _ versuch: Nachrichtenrunde.Versuch?, _ nr: Int) -> some View {
        Text(titel).font(.headline)
        if let versuch {
            Text(versuch.hilfetext)
            Text(versuch.stand == .passend ? "Die erkannten Angaben passen." : "Der Vergleich ist noch offen.")
            if let heft {
                Sprachfrist(kennung: "post-termin-" + String(nr), unklar: "Die Uhrzeit ist unklar. Du kannst trotzdem üben.") { jetzt in
                    heft.journal.nachrichtentermin(runde.serie.id, nummer: nr, ort: heft.ort, jetzt: jetzt)
                }
            }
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
    let originalSichtbar: (Hörspur) -> Void
    let geöffnet: (Hörspur) -> Void
    @State private var gruppe = Vorlesegruppe()
    @State private var musterOffen = false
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
                                DisclosureGroup("Ein möglicher Wortlaut", isExpanded: Binding(
                                    get: { musterOffen },
                                    set: { offen in
                                        musterOffen = offen
                                        if offen { geöffnet(spur) }
                                        else { gruppe.stoppen() }
                                    }
                                )) {
                                    Text(muster).padding(.top, 8).accessibilityIdentifier("hoerspur-wortlaut")
                                    Zielton(text: muster, fach: .deutsch, freigegeben: true,
                                            kennung: "hoerspur-muster", bezeichnung: "Beispiel") {}
                                }.accessibilityIdentifier("hoerspur-aufklappen")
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
        .environment(\.vorlesegruppe, gruppe)
        .onDisappear { gruppe.stoppen() }
        .privacySensitive()
        .accessibilityHidden(phase != .active)
        .overlay { if phase != .active { Color(uiColor: .systemBackground).ignoresSafeArea() } }
    }

    @ViewBuilder private func original(_ text: String, _ titel: String, _ id: String) -> some View {
        Text(text).font(.title3).environment(\.locale, spur.sprachfach.sprachort)
            .accessibilityIdentifier("hoerspur-" + id)
            .onChange(of: phase, initial: true) { _, neu in
                if neu == .active && id == "nachricht" { originalSichtbar(spur) }
            }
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
                if phase == .active {
                    gruppe.stoppen()
                    spur.weiter(bei: nr)
                }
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
            Button("Angabe prüfen") {
                guard phase == .active else { return }
                gruppe.stoppen()
                spur.prüfen(bei: nr)
            }
                .disabled(spur.wahl == nil).buttonStyle(.borderedProminent).accessibilityIdentifier("hoerspur-pruefen")
        }
    }
}

@MainActor
private struct PostwechselView: View {
    @State var runde: Postwechsel
    @State private var antwortOffen = false
    @State private var stimme: String?
    @State private var tonID: UUID?
    @State private var fehlt = false
    @State private var gruppe = Vorlesegruppe()
    @Environment(\.dismiss) private var schliessen
    @Environment(\.scenePhase) private var phase
    @AccessibilityFocusState private var fokus: String?

    var body: some View {
        NavigationStack {
            ScrollViewReader { seite in
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Neue Nachricht \(runde.nummer + 1) von 2")
                            .font(.title2.bold()).accessibilityAddTraits(.isHeader)
                            .id("anfang").accessibilityFocused($fokus, equals: "anfang")
                            .accessibilityIdentifier("wechsel-nummer")
                        Text(runde.aktuell.auftrag).font(.title3.bold())
                            .accessibilityIdentifier("wechsel-auftrag")
                        Zielton(text: runde.aktuell.auftrag, fach: .deutsch, freigegeben: true,
                                kennung: "wechsel-auftrag-ton", bezeichnung: "Auftrag") {}
                        Text("Höre oder lies die Nachricht. Sag sie dann auf Deutsch weiter oder schreibe sie auf Papier.")
                        originalton
                        Button(runde.lesen ? "Nachricht verdecken" : "Nachricht lesen") {
                            runde.mitlesen()
                        }.accessibilityIdentifier("wechsel-lesen")
                        if let text = runde.lesefassung {
                            Text(text).font(.title3).fixedSize(horizontal: false, vertical: true)
                                .environment(\.locale, runde.fach.sprachort)
                                .accessibilityIdentifier("wechsel-text")
                        }
                        if let tipp = runde.hinweis {
                            Text(tipp).id("tipp").accessibilityFocused($fokus, equals: "tipp")
                                .accessibilityIdentifier("wechsel-tipp")
                            Zielton(text: tipp, fach: .deutsch, freigegeben: true,
                                    kennung: "wechsel-tipp-ton", bezeichnung: "Tipp") {}
                        } else if !runde.aufgedeckt {
                            Button("Worauf achte ich?") { runde.helfen() }.accessibilityIdentifier("wechsel-hilfe")
                        }
                        if let grund = runde.erklärung {
                            Text("Zwei Möglichkeiten").font(.headline).accessibilityAddTraits(.isHeader)
                                .id("beispiele").accessibilityFocused($fokus, equals: "beispiele")
                            ForEach(Array(runde.beispiele.enumerated()), id: \.offset) { i, text in
                                Text(text).font(.title3).accessibilityIdentifier("wechsel-beispiel-\(i)")
                                Zielton(text: text, fach: .deutsch, freigegeben: true,
                                        kennung: "wechsel-ton-\(i)", bezeichnung: "Beispiel \(i + 1)") {}
                            }
                            Text(grund).accessibilityIdentifier("wechsel-grund")
                            Zielton(text: grund, fach: .deutsch, freigegeben: true,
                                    kennung: "wechsel-grund-ton", bezeichnung: "Erklärung") {}
                            Text("Was hast du anders gesagt? Prüft zusammen, ob alle wichtigen Angaben noch stimmen.")
                            if let zugang = runde.zugangBeimVergleich {
                                Text("Vor dem Aufdecken · " + zugang.rawValue + ".")
                                    .font(.callout).accessibilityIdentifier("wechsel-zugang")
                            }
                            if runde.antwort != nil {
                                Button(runde.fach == .englisch ? "Auf Englisch antworten" : "Auf Französisch antworten") {
                                    gruppe.stoppen()
                                    antwortOffen = true
                                }.accessibilityIdentifier("wechsel-antwort")
                            }
                            Button(runde.nummer == 0 ? "Nächste Nachricht" : "Beide nochmals üben") {
                                gruppe.stoppen()
                                runde.wechseln()
                            }.accessibilityIdentifier("wechsel-weiter")
                        } else {
                            Button("Mit zwei Beispielen vergleichen") {
                                gruppe.stoppen()
                                runde.zeigen()
                            }
                                .buttonStyle(.borderedProminent).accessibilityIdentifier("wechsel-zeigen")
                        }
                        Text("Chnobel hört dir nicht zu. Hier vergleichst du selbst. Dein Heft bleibt gleich.")
                            .font(.callout).foregroundStyle(.secondary)
                    }.id(runde.nummer)
                        .buttonStyle(.bordered).controlSize(.large)
                        .frame(maxWidth: 640, alignment: .leading).padding().frame(maxWidth: .infinity)
                }.onChange(of: runde.nummer) {
                    seite.scrollTo("anfang", anchor: .top)
                    fokus = "anfang"
                }.onChange(of: runde.mitTipp) {
                    if runde.mitTipp { seite.scrollTo("tipp", anchor: .center); fokus = "tipp" }
                }.onChange(of: runde.aufgedeckt) {
                    if runde.aufgedeckt { seite.scrollTo("beispiele", anchor: .top); fokus = "beispiele" }
                }
            }
            .navigationTitle("Selbst weitergeben").navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Schliessen") { schliessen() }.accessibilityIdentifier("wechsel-zu")
                }
            }
        }
        .environment(\.vorlesegruppe, gruppe)
        .sheet(isPresented: $antwortOffen) {
            if let aufgabe = runde.antwort { PostantwortView(aufgabe: aufgabe, fach: runde.fach) }
        }
        .task(id: runde.fach) {
            let id = await gruppe.ton.stimme(für: runde.fach.sprachstimmen)
            guard !Task.isCancelled else { return }
            stimme = id
            fehlt = id == nil
        }
        .beiTonunterbruch { anhalten() }
        .onChange(of: phase) { if phase != .active { anhalten() } }
        .onDisappear { anhalten() }
        .disabled(phase != .active)
    }

    @ViewBuilder private var originalton: some View {
        if let stimme {
            Button {
                guard phase == .active, !gruppe.ton.bearbeitet(runde.aktuell.ton, stimmenID: stimme) else { return }
                let id = runde.anfordern()
                tonID = id
                gruppe.wählen(id)
                fehlt = false
                gruppe.ton.sprich(runde.aktuell.ton, stimmenID: stimme, gestartet: {
                    guard phase == .active, gruppe.zuständig == id else { return }
                    runde.tonstart(id)
                }, fehlt: {
                    guard gruppe.zuständig == id else { return }
                    runde.abbrechen()
                    fehlt = true
                })
            } label: {
                Label("Nachricht vorlesen", systemImage: "speaker.wave.2")
            }.accessibilityIdentifier("wechsel-ton")
            Button("Nachricht stoppen") {
                if let tonID { gruppe.stoppen(von: tonID) }
                runde.abbrechen()
            }.accessibilityIdentifier("wechsel-ton-stopp")
        }
        if fehlt {
            Text("Kein Ton verfügbar. Du kannst die Nachricht lesen oder dir vorlesen lassen.")
                .accessibilityIdentifier("wechsel-ton-fehlt")
        }
    }

    private func anhalten() {
        runde.abbrechen()
        gruppe.stoppen()
    }
}

@MainActor
private struct PostantwortView: View {
    let aufgabe: Postwechsel.Antwort
    let fach: Reisefach
    @State private var gruppe = Vorlesegruppe()
    @State private var entwurf = ""
    @State private var mitTipp = false
    @State private var mitBeispielen = false
    @State private var rückfrage = false
    @FocusState private var schreibt: Bool
    @Environment(\.dismiss) private var schliessen
    @Environment(\.scenePhase) private var phase
    @AccessibilityFocusState private var fokus: String?

    var body: some View {
        NavigationStack {
            ScrollViewReader { seite in
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        Text(aufgabe.auftrag).font(.title3.bold()).accessibilityIdentifier("antwort-auftrag")
                        Zielton(text: aufgabe.auftrag, fach: .deutsch, freigegeben: true,
                                kennung: "antwort-auftrag-ton", bezeichnung: "Auftrag") {}
                        Text("Sag deine Antwort laut oder schreibe sie hier. Lass private Angaben weg. Dein Text bleibt auf dieser Seite. Es wird nichts aufgenommen oder verschickt.")
                        TextField("Deine Antwort", text: $entwurf, axis: .vertical)
                            .lineLimit(2...6).focused($schreibt).autocorrectionDisabled()
                            .writingToolsBehavior(.disabled).textFieldStyle(.roundedBorder)
                            .accessibilityIdentifier("antwort-entwurf")
                        if mitTipp {
                            Text(aufgabe.tipp).id("tipp").accessibilityFocused($fokus, equals: "tipp")
                                .accessibilityIdentifier("antwort-tipp")
                        } else if !mitBeispielen {
                            Button("Ein Tipp zum Antworten") {
                                schreibt = false
                                mitTipp = true
                            }.accessibilityIdentifier("antwort-hilfe")
                        }
                        if mitBeispielen {
                            beispiele
                        } else {
                            Button("Meine Antwort selbst vergleichen") {
                                gruppe.stoppen()
                                schreibt = false
                                mitBeispielen = true
                            }.buttonStyle(.borderedProminent).accessibilityIdentifier("antwort-muster")
                        }
                    }.buttonStyle(.bordered).controlSize(.large)
                        .frame(maxWidth: 640, alignment: .leading).padding().frame(maxWidth: .infinity)
                }
                .scrollDismissesKeyboard(.interactively)
                .onChange(of: mitTipp) { if mitTipp { seite.scrollTo("tipp", anchor: .center); fokus = "tipp" } }
                .onChange(of: mitBeispielen) {
                    if mitBeispielen { seite.scrollTo("frage", anchor: .top); fokus = "frage" }
                    else { schreibt = true }
                }
            }
            .navigationTitle(fach == .englisch ? "Auf Englisch antworten" : "Auf Französisch antworten")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Schliessen") {
                        gruppe.stoppen()
                        schreibt = false
                        if entwurf.isEmpty { schliessen() } else { rückfrage = true }
                    }.accessibilityIdentifier("antwort-zu")
                }
            }
            .alert("Deinen Entwurf verwerfen?", isPresented: $rückfrage) {
                Button("Text verwerfen", role: .destructive) {
                    entwurf = ""
                    schliessen()
                }.accessibilityIdentifier("antwort-verwerfen")
                Button("Weiterschreiben", role: .cancel) { schreibt = true }
            }
        }
        .interactiveDismissDisabled(!entwurf.isEmpty)
        .environment(\.vorlesegruppe, gruppe)
        .privacySensitive()
        .accessibilityHidden(phase != .active)
        .overlay { if phase != .active { Color(uiColor: .systemBackground).ignoresSafeArea() } }
        .disabled(phase != .active)
        .onChange(of: phase) { if phase != .active { gruppe.stoppen(); schreibt = false } }
        .onDisappear { gruppe.stoppen(); entwurf = "" }
    }

    @ViewBuilder private var beispiele: some View {
        Text(aufgabe.prüffrage).font(.headline).id("frage").accessibilityFocused($fokus, equals: "frage")
            .accessibilityIdentifier("antwort-fragen")
        Zielton(text: aufgabe.prüffrage, fach: .deutsch, freigegeben: true,
                kennung: "antwort-fragen-ton", bezeichnung: "Zum Vergleichen") {}
        Text("Zwei Möglichkeiten").font(.headline).accessibilityAddTraits(.isHeader)
        ForEach(aufgabe.beispiele.indices, id: \.self) { i in
            Text(aufgabe.beispiele[i]).font(.title3).environment(\.locale, fach.sprachort)
                .accessibilityIdentifier("antwort-beispiel-\(i)")
            Zielton(text: aufgabe.beispiele[i], fach: fach, freigegeben: true,
                    kennung: "antwort-ton-\(i)", originalsprache: true, bezeichnung: "Antwort \(i + 1)") {}
        }
        Text("Andere Wörter können genauso gut passen. Prüfe den Sinn deiner Antwort. Chnobel bewertet sie nicht.")
        Button("Noch einmal selbst formulieren") {
            gruppe.stoppen()
            mitTipp = false
            mitBeispielen = false
        }.accessibilityIdentifier("antwort-verbessern")
    }
}
