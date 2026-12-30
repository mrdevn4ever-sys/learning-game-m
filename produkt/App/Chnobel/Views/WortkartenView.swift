import Combine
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

/// Liest den gültigen Termin bei jeder Aktualisierung erneut aus dem Heft.
/// Die Fälligkeit kann zwischen zwei regelmässigen Aktualisierungen liegen.
@MainActor
struct Sprachfrist: View {
    let kennung: String
    var unklar = "Der Zeitpunkt für die Wiederholung ist offen."
    let termin: @MainActor (Int64) -> Sprachjournal.Termin?
    @Environment(\.scenePhase) private var phase
    @Environment(\.calendar) private var kalender
    @State private var anker = Date()

    private struct Wechsel: Equatable {
        let ab: Int64?
        let anker: Date
    }

    var body: some View {
        TimelineView(.periodic(from: anker, by: 60)) { _ in
            let jetzt = Int64(Date().timeIntervalSince1970)
            let wert = termin(jetzt)
            let ab: Int64? = wert.flatMap { $0.ab > jetzt ? $0.ab : nil }
            VStack(alignment: .leading, spacing: 4) {
                Text(wert?.ansage(jetzt: jetzt, kalender: kalender) ?? unklar)
                if let ab {
                    Text("Erneut ab " + Date(timeIntervalSince1970: TimeInterval(ab))
                        .formatted(date: .abbreviated, time: .standard)).font(.callout)
                }
            }
            .accessibilityElement(children: .combine)
            .accessibilityIdentifier(kennung)
            .task(id: Wechsel(ab: phase == .active ? ab : nil, anker: anker)) {
                guard phase == .active, let ab else { return }
                let rest = Date(timeIntervalSince1970: TimeInterval(ab)).timeIntervalSinceNow
                if rest > 0 {
                    do { try await Task.sleep(for: .seconds(rest)) } catch { return }
                }
                guard !Task.isCancelled, phase == .active else { return }
                anker = Date()
            }
        }
        .onChange(of: phase) { _, neu in
            if neu == .active { anker = Date() }
        }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.significantTimeChangeNotification)) { _ in
            anker = Date()
        }
    }
}

/// Neu fällige Karten können die Sortierung, den Filter und den
/// Rundenvorschlag ändern. Die laufende Runde selbst bleibt unverändert.
@MainActor
private struct Sprachliste<Inhalt: View>: View {
    let journal: Sprachjournal
    let vorrat: [Lernstation]
    let richtung: Sprachjournal.Richtung?
    let inhalt: @MainActor (Int64) -> Inhalt
    @Environment(\.scenePhase) private var phase
    @State private var stand = Date()

    private struct Wecker: Equatable {
        let stand: Date
        let ab: Int64?
    }

    var body: some View {
        TimelineView(.periodic(from: stand, by: 60)) { _ in
            let jetzt = Int64(Date().timeIntervalSince1970)
            let ab = journal.nächsterWechsel(vorrat, richtung: richtung, jetzt: jetzt)
            inhalt(jetzt)
                .task(id: Wecker(stand: stand, ab: phase == .active ? ab : nil)) {
                    guard phase == .active, let ab else { return }
                    let rest = Date(timeIntervalSince1970: TimeInterval(ab)).timeIntervalSinceNow
                    if rest > 0 {
                        do { try await Task.sleep(for: .seconds(rest)) } catch { return }
                    }
                    guard !Task.isCancelled, phase == .active else { return }
                    stand = Date()
                }
        }
        .onChange(of: phase) { _, neu in
            if neu == .active { stand = Date() }
        }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.significantTimeChangeNotification)) { _ in
            stand = Date()
        }
    }
}

@MainActor
struct WortkartenView: View {
    let ort: Reisekanton
    let klasse: Int
    let fach: Reisefach
    let journal: Sprachjournal
    let eintragen: @MainActor (Sprachjournal.Inhalt) -> Void
    let bereit: Bool
    @State private var satzcode: String?
    var einstieg: (String, Sprachjournal.Richtung)? = nil
    @State private var geöffnet = false
    @State private var richtung = Sprachjournal.Richtung.verstehen
    @State private var suche = ""
    @State private var auswahl: Lernstation?
    @State private var nurFällige = false
    @State private var runde: Wortrunde?

    var body: some View {
        Group {
            if let satzcode {
                VStack(alignment: .leading) {
                    Button("Zum Wortschatz") { self.satzcode = nil }
                        .frame(minHeight: 44).padding(.horizontal).accessibilityIdentifier("wort-zurueck")
                    Satzliste(ort: ort, klasse: klasse, fach: fach, journal: journal,
                              bereit: bereit, eintragen: eintragen, startcode: satzcode)
                }
            } else if let runde {
                Wortfolge(plan: runde, journal: journal, ort: ort, klasse: klasse, fach: fach,
                          richtung: richtung, bereit: bereit, eintragen: eintragen,
                          beenden: { self.runde = nil })
            } else if let s = auswahl {
                Wortblatt(s: s, richtung: richtung, journal: journal, ort: ort, klasse: klasse,
                          bereit: bereit, eintragen: eintragen, zurück: { auswahl = nil },
                          weiter: { auswahl = nil; satzcode = s.code })
                    .id("\(ort.rawValue)-\(klasse)-\(richtung.rawValue)-\(s.id)")
            } else {
                Sprachliste(journal: journal, vorrat: Sprachjournal.vorrat(ort, klasse, fach),
                             richtung: richtung) { jetzt in liste(jetzt) }
            }
        }.navigationTitle("Mein Wortschatz").navigationBarTitleDisplayMode(.inline)
        .onAppear {
            guard !geöffnet, let (code, seite) = einstieg,
                  let s = Sprachjournal.vorrat(ort, klasse, fach).first(where: { $0.code == code }) else { return }
            geöffnet = true
            richtung = seite
            auswahl = s
        }
    }

    private func liste(_ jetzt: Int64) -> some View {
        let alle = Sprachjournal.vorrat(ort, klasse, fach)
        let treffer = alle.filter { s in
            s.passtZurKarte(suche) || richtung.aufgabe(s).localizedStandardContains(suche)
        }
        let gruppe = treffer.filter { !nurFällige || journal.stand($0, richtung, jetzt: jetzt) == .fällig }
        let geordnet = journal.sortieren(gruppe, richtung, jetzt: jetzt)
        let vorschlag = Wortrunde(journal: journal, ort: ort, klasse: klasse, fach: fach,
                                  richtung: richtung, auswahl: gruppe, jetzt: jetzt)
        return List {
            Section {
                Text("\(fach.titel) · \(ort.rawValue) · bis Klasse \(klasse)").font(.headline)
                Text("Jede Karte zeigt einen Ausdruck aus einem Satz. Entdecke die Bedeutung oder schreibe den Ausdruck selbst. Beide Wege kannst du getrennt wiederholen.")
                Picker("Richtung", selection: $richtung) {
                    ForEach(Sprachjournal.Richtung.allCases, id: \.self) { r in Text(r.titel).tag(r) }
                }.accessibilityIdentifier("wort-richtung")
                    .onChange(of: richtung) { suche = "" }
                TextField("Vorderseite, Thema oder Bereich suchen", text: $suche)
                    .autocorrectionDisabled().textInputAutocapitalization(.never)
                    .privacySensitive().writingToolsBehavior(.disabled)
                    .accessibilityIdentifier("wort-suche")
                if !suche.isEmpty {
                    Button("Suche leeren") { suche = "" }.accessibilityIdentifier("wort-suche-leeren")
                }
                Toggle("Heute wiederholen", isOn: $nurFällige).accessibilityIdentifier("wort-faellig")
                if let vorschlag {
                    Button { if bereit { runde = vorschlag } } label: {
                        Label(vorschlag.einladung, systemImage: "rectangle.stack")
                            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                    }.buttonStyle(.borderedProminent).disabled(!bereit)
                        .accessibilityIdentifier("wort-runde-start")
                    Text("Die Runde nimmt zuerst fällige Karten aus deiner Auswahl. Du kannst jederzeit zur Liste zurück. Nur bestätigte Vergleiche stehen im Heft.").font(.callout)
                }
                Text("Nach dem Aufdecken oder einem anderen Wortlaut kommt die Karte nach einem Tag wieder, bei gleichem Wortlaut nach drei Tagen. Früheres Üben verschiebt den Termin höchstens nach vorne.").font(.callout)
            }
            Section("\(geordnet.count) von \(alle.count) Karten") {
                if geordnet.isEmpty {
                    Text(journal.leereAuswahl(treffer, richtung: richtung, jetzt: jetzt))
                }
                ForEach(geordnet) { s in
                    let stand = journal.stand(s, richtung, jetzt: jetzt)
                    Button {
                        auswahl = s
                    } label: {
                        VStack(alignment: .leading, spacing: 6) {
                            Text(richtung.aufgabe(s)).font(.title3.bold())
                                .environment(\.locale, richtung == .verstehen ? fach.sprachort : Reisefach.deutsch.sprachort)
                            Text("\(s.klasse). Klasse · " + s.bereich + " · " + s.kartenthema).foregroundStyle(.primary)
                            Text(stand.titel).font(.callout.bold())
                            if let zeit = journal.wiederAb(s, richtung: richtung, jetzt: jetzt) {
                                Text("Erneut ab " + Date(timeIntervalSince1970: TimeInterval(zeit))
                                    .formatted(date: .abbreviated, time: .standard)).font(.footnote)
                            }
                        }.frame(minHeight: 44).padding(.vertical, 4)
                    }.accessibilityIdentifier("wort-" + s.code)
                }
            }
        }.scrollDismissesKeyboard(.interactively)
    }
}

@MainActor
private struct Wortfolge: View {
    let plan: Wortrunde
    let journal: Sprachjournal
    let ort: Reisekanton
    let klasse: Int
    let fach: Reisefach
    let richtung: Sprachjournal.Richtung
    let bereit: Bool
    let eintragen: @MainActor (Sprachjournal.Inhalt) -> Void
    let beenden: () -> Void
    @State private var platz = 0
    @State private var übung: Lückenrunde?
    @AccessibilityFocusState private var fokus: Bool

    var body: some View {
        if let liste = plan.stand(journal, ort: ort, klasse: klasse, fach: fach, richtung: richtung),
           liste.count == platz || liste.count == platz + 1 {
            if platz == plan.karten.count {
                if let übung {
                    Nachversuch(start: übung, fach: fach, zurück: { self.übung = nil },
                                rückweg: "Zurück zur Runde")
                } else {
                    rückblick(liste)
                }
            } else {
                let karte = plan.karten[platz]
                let nummer = platz
                VStack(spacing: 0) {
                    Text("Karte \(platz + 1) von \(plan.karten.count) · " +
                         (karte.wiederholen ? "Wiederholen" : "Neu") + " · " + richtung.titel)
                        .font(.headline).accessibilityAddTraits(.isHeader)
                        .accessibilityIdentifier("wort-runde-platz").accessibilityFocused($fokus)
                        .padding(.horizontal).padding(.vertical, 6)
                    Divider()
                    Wortblatt(s: karte.station, richtung: richtung, journal: journal, ort: ort,
                              klasse: klasse, bereit: bereit, eintragen: eintragen, zurück: beenden,
                              fortsetzen: {
                                  guard bereit, platz == nummer, liste.count == nummer + 1 else { return }
                                  platz += 1
                                  fokus = true
                              }, letzte: nummer + 1 == plan.karten.count)
                        .id(karte.id)
                }
            }
        } else {
            VStack(spacing: 16) {
                Text("Dein Heft hat sich geändert. Wähle deine Karten bitte noch einmal.")
                Button("Zur Wortliste", action: beenden).frame(minHeight: 44)
            }.padding()
        }
    }

    private func rückblick(_ liste: [Wortrunde.Ergebnis]) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("Deine Runde · " + richtung.titel).font(.title2.bold())
                    .accessibilityAddTraits(.isHeader).accessibilityIdentifier("wort-runde-titel")
                    .accessibilityFocused($fokus)
                Text("Das hast du auf den Karten verglichen. Du kannst jetzt mit einem Beispiel weiterüben. Die Termine bleiben gleich.")
                Button("Alle Wortkarten", action: beenden).frame(minHeight: 44)
                    .accessibilityIdentifier("wort-runde-ende")
                ForEach(liste) { eintrag in
                    let s = eintrag.karte.station
                    VStack(alignment: .leading, spacing: 8) {
                        Text(richtung.aufgabe(s)).font(.title3.bold())
                            .environment(\.locale, richtung == .verstehen ? fach.sprachort : Reisefach.deutsch.sprachort)
                        Text(eintrag.wert.text).accessibilityIdentifier("wort-runde-wert-" + s.code)
                        Text(eintrag.rat)
                        Button {
                            übung = eintrag.üben(richtung)
                        } label: {
                            Label(eintrag.wert == .gleich || eintrag.wert == .offen
                                  ? "Im Satz üben" : "Ausdruck schreiben", systemImage: "pencil")
                                .frame(minHeight: 44)
                        }.buttonStyle(.bordered).disabled(!bereit)
                            .accessibilityHint(Text("Zur Karte " + richtung.aufgabe(s)))
                            .accessibilityIdentifier("wort-runde-ueben-" + s.code)
                    }.padding().frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color.secondary.opacity(0.08), in: RoundedRectangle(cornerRadius: 16))
                }
            }.frame(maxWidth: 640, alignment: .leading).padding().frame(maxWidth: .infinity)
        }
    }
}

@MainActor
struct Wortblatt: View {
    let s: Lernstation
    let richtung: Sprachjournal.Richtung
    let journal: Sprachjournal
    let ort: Reisekanton
    let klasse: Int
    let bereit: Bool
    let eintragen: @MainActor (Sprachjournal.Inhalt) -> Void
    let zurück: () -> Void
    var weiter: (() -> Void)? = nil
    var fortsetzen: (() -> Void)? = nil
    var letzte = false
    var ausStation = false
    @State private var position: Int?
    @State private var übung: Lückenrunde?
    @State private var unterschied: Bedeutungsrunde?
    private var paar: Wortvergleich? { Wortvergleich.für(s, ort: ort, klasse: klasse) }
    @State private var versuch = ""
    @State private var vergleich: Sprachjournal.Abgleich?
    @State private var ton = Vorleseauftrag()
    @State private var stimme: String?
    @State private var geprüft = false
    @State private var status = ""
    @State private var wiedergabe: UUID?
    @FocusState private var schreibt: Bool
    @AccessibilityFocusState private var ergebnis: Bool
    @Environment(\.scenePhase) private var phase

    private var verstehen: Bool { richtung == .verstehen }

    private var bestätigt: Bool {
        guard bereit, let position, let vergleich else { return false }
        return journal.bestätigt(.karte(s.code, richtung, vergleich), an: position, ort: ort, klasse: klasse)
    }

    private var satzwechsel: some View {
        Button(journal.satzbeginn(s)?.zweiter == true ? "Zweiten Satz fortsetzen" : "Zwei Sätze bauen") {
            guard phase == .active, bestätigt else { return }
            stoppen()
            weiter?()
        }.accessibilityIdentifier("wort-satzbau")
    }

    @ViewBuilder private func ergebnistext(_ vergleich: Sprachjournal.Abgleich) -> some View {
        let bedeutung = vergleich == .aufgedeckt ? nil : paar?.bedeutungshinweis(versuch, richtung: richtung)
        Text(bedeutung ?? vergleich.text).font(.headline).accessibilityFocused($ergebnis)
            .accessibilityIdentifier("wort-rueckmeldung")
        if vergleich != .aufgedeckt {
            Text("Deine Eingabe · " + versuch).privacySensitive()
            if bedeutung != nil {
                Text("Im Heft bleibt der Vergleich mit dem genauen Wortlaut der Karte.").font(.callout)
            } else if let stelle = Schreibstelle.hinweis(versuch, ziel: richtung.erwartung(s)) {
                Label(stelle, systemImage: "text.magnifyingglass")
                    .accessibilityIdentifier("wort-stelle")
            }
        }
        Text(richtung.erwartung(s)).font(.title.bold())
            .environment(\.locale, verstehen ? Reisefach.deutsch.sprachort : s.fach.sprachort)
            .accessibilityIdentifier("wort-hinten")
        if !verstehen { abspielen }
        Sprachfrist(kennung: "wort-termin") { jetzt in
            journal.worttermin(s, richtung, jetzt: jetzt)
        }
        if let fortsetzen {
            Button(letzte ? "Zur Übersicht der Runde" : "Nächste Karte") {
                guard phase == .active, bestätigt else { return }
                stoppen()
                fortsetzen()
            }.buttonStyle(.borderedProminent).accessibilityIdentifier("wort-runde-weiter")
        }
        Text("Im Zusammenhang · " + s.titel).font(.headline).accessibilityIdentifier("wort-titel")
        Text(s.impuls ?? "").font(.title3).environment(\.locale, s.fach.sprachort)
        Button("Ganzen Text hören") { sprechen(s.impuls) }.disabled(!geprüft)
        Text("Sprich den Ausdruck nach. Kannst du ihn in einem anderen Satz brauchen?")
        if let paar {
            Button("Zwei Ausdrücke unterscheiden") {
                guard phase == .active, bestätigt, unterschied == nil else { return }
                stoppen()
                unterschied = Bedeutungsrunde(paar, start: richtung, folge: Int.random(in: 0...7))
            }
            .accessibilityHint("Zwei Fragen zum Üben. Dein Eintrag und der Termin bleiben gleich.")
            .accessibilityIdentifier("wort-unterschied")
        }
        Button("Ausdruck noch einmal schreiben") {
            stoppen()
            übung = Lückenrunde(s, richtung: richtung, abgleich: vergleich)
        }.accessibilityIdentifier("wort-neu")
        if let frage = Lückensatz.finden(s.code) {
            Button("In einem neuen Satz üben") {
                stoppen()
                übung = Lückenrunde(frage)
            }.buttonStyle(.borderedProminent).accessibilityIdentifier("wort-luecke")
        }
        if fortsetzen == nil {
            satzwechsel
            Button(ausStation ? "Zur Station" : "Weitere Karte wählen", action: zurück)
        }
    }

    private var karte: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Button(ausStation ? "Zur Station" : (fortsetzen == nil ? "Alle Wortkarten" : "Runde verlassen"), action: zurück).accessibilityIdentifier("wort-liste")
                Text(s.bereich).font(.headline)
                Text(richtung.aufgabe(s)).font(.largeTitle.bold())
                    .environment(\.locale, verstehen ? s.fach.sprachort : Reisefach.deutsch.sprachort)
                    .accessibilityIdentifier("wort-vorn")
                if verstehen { abspielen }
                if let vergleich {
                    if bestätigt {
                        ergebnistext(vergleich)
                    } else {
                        Text("Der Eintrag ist noch nicht bestätigt. Prüfe die Meldung im Lernheft.")
                            .accessibilityIdentifier("wort-ausstehend")
                    }
                } else {
                    if !verstehen, let anlass = paar?.anlass {
                        Text(anlass).accessibilityIdentifier("wort-zusammenhang")
                    }
                    Text(verstehen ? "Was bedeutet der Ausdruck auf Deutsch?" : "Wie heisst der Ausdruck aus der Station auf " + s.fach.titel + "?")
                    TextField("Mein Versuch", text: $versuch, axis: .vertical)
                        .focused($schreibt).textFieldStyle(.roundedBorder)
                        .autocorrectionDisabled().textInputAutocapitalization(.never)
                        .accessibilityIdentifier("wort-eingabe")
                    if versuch.utf8.count > 600 {
                        Text("Deine Eingabe ist zu lang. Schreibe nur den gesuchten Ausdruck.")
                    } else if !versuch.isEmpty && richtung.vergleich(versuch, mit: s) == nil {
                        Text("Trage auch Buchstaben oder Zahlen ein.")
                            .accessibilityIdentifier("wort-ohne-buchstaben")
                    }
                    Text("Das Heft merkt sich die Karte, die Richtung und das Vergleichsergebnis. Deine Eingabe bleibt auf dieser Seite.").font(.callout)
                    Button("Wortlaut vergleichen") {
                        if let v = richtung.vergleich(versuch, mit: s) { abschliessen(v) }
                    }.disabled(!bereit || richtung.vergleich(versuch, mit: s) == nil)
                        .buttonStyle(.borderedProminent).accessibilityIdentifier("wort-vergleichen")
                    Button("Direkt nachschauen") { abschliessen(.aufgedeckt) }.disabled(!bereit).accessibilityIdentifier("wort-aufdecken")
                }
                if !status.isEmpty {
                    Text(status)
                    if wiedergabe != nil { Button("Ton stoppen") { stoppen() } }
                }
            }.buttonStyle(.bordered).controlSize(.large)
                .frame(maxWidth: 640, alignment: .leading).padding().frame(maxWidth: .infinity)
        }
        .onChange(of: bestätigt) { if bestätigt { ergebnis = true } }
    }

    var body: some View {
        Group {
            if let unterschied, bestätigt, unterschied.paar == paar {
                Bedeutungsprobe(start: unterschied, fach: s.fach, zurück: {
                    self.unterschied = nil
                }, weiter: {
                    guard bestätigt, let l = Lückensatz.finden(s.code) else { return }
                    self.unterschied = nil
                    übung = Lückenrunde(l)
                })
            } else if let übung, bestätigt {
                Nachversuch(start: übung, fach: s.fach, zurück: { self.übung = nil },
                             weiter: weiter)
            } else {
                karte
            }
        }
        .writingToolsBehavior(.disabled)
        .privacySensitive()
        .task(id: wiedergabe) {
            guard let id = wiedergabe else { return }
            await ton.bisTonende()
            if !Task.isCancelled && id == wiedergabe {
                wiedergabe = nil
                status = ""
            }
        }
        .task {
            let id = await ton.stimme(für: s.fach.sprachstimmen)
            if !Task.isCancelled { stimme = id; geprüft = true }
        }
        .onDisappear { stoppen() }
        .onChange(of: phase) { if phase != .active { stoppen(); schreibt = false } }
        .scrollDismissesKeyboard(.interactively)
    }

    private var abspielen: some View {
        Button { sprechen(s.wort) } label: { Label("Ausdruck hören", systemImage: "speaker.wave.2") }
            .disabled(!geprüft).accessibilityIdentifier("wort-ton")
    }

    private func abschliessen(_ wert: Sprachjournal.Abgleich) {
        guard phase == .active, bereit, vergleich == nil, position == nil else { return }
        stoppen()
        schreibt = false
        position = journal.einträge.count
        vergleich = wert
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
        wiedergabe = UUID()
        status = "Ton wird vorbereitet …"
        ton.sprich(text, stimmenID: stimme, gestartet: { status = "Ton gestartet" },
                   fehlt: { wiedergabe = nil; status = "Ton fehlt. Der Text bleibt sichtbar." })
    }

    private func stoppen() { ton.stoppe(); wiedergabe = nil; status = "" }
}


@MainActor
private struct Bedeutungsprobe: View {
    @State private var runde: Bedeutungsrunde
    let fach: Reisefach
    let zurück, weiter: () -> Void
    @Environment(\.scenePhase) private var phase
    @AccessibilityFocusState private var fokus: String?
    @State private var ton = Vorleseauftrag()
    @State private var stimmen = [Reisefach: String]()
    @State private var stimmenGeprüft = false
    @State private var fehlt = false
    @State private var wiedergabe: UUID?

    init(start: Bedeutungsrunde, fach: Reisefach, zurück: @escaping () -> Void, weiter: @escaping () -> Void) {
        _runde = State(initialValue: start)
        self.fach = fach
        self.zurück = zurück
        self.weiter = weiter
    }

    private var ausgang: Reisefach { runde.verstehen ? fach : .deutsch }
    private var ziel: Reisefach { runde.verstehen ? .deutsch : fach }

    var body: some View {
        ScrollViewReader { scroll in
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Button("Zur Wortkarte") { stoppen(); zurück() }
                        .accessibilityIdentifier("unterschied-zurueck")
                    Text("Frage \(runde.nummer) von 2 · " + ziel.titel)
                        .font(.headline).id("frage").accessibilityIdentifier("unterschied-schritt")
                    Text("Welcher Ausdruck passt dazu?")
                    Text(runde.frage).font(.title.bold()).environment(\.locale, ausgang.sprachort)
                        .accessibilityAddTraits(.isHeader).accessibilityFocused($fokus, equals: "frage")
                        .accessibilityIdentifier("unterschied-frage")
                    hörbereich(runde.frage, in: ausgang, titel: "Frage", id: "frage")
                    if let befund = runde.rückmeldung {
                        erklärung(befund)
                    } else {
                        antworten(runde.nummer)
                    }
                    if fehlt { Text("Der Ton fehlt. Du kannst beide Ausdrücke lesen.") }
                    if wiedergabe != nil { Button("Ton stoppen") { stoppen() } }
                    Text("Du übst hier für dich. Dein Eintrag und dein Wiederholungstermin bleiben gleich.")
                        .font(.footnote)
                }
                .frame(maxWidth: 620, alignment: .leading).padding().frame(maxWidth: .infinity)
                .buttonStyle(.bordered).controlSize(.large)
            }
            .onChange(of: runde, initial: true) {
                let ziel = runde.wahl == nil ? "frage" : "vergleich"
                scroll.scrollTo(ziel, anchor: .top)
                fokus = ziel
            }
        }
        .task {
            for sprache in [fach, .deutsch] {
                let stimme = await ton.stimme(für: sprache.sprachstimmen)
                guard !Task.isCancelled else { return }
                stimmen[sprache] = stimme
            }
            stimmenGeprüft = true
        }
        .task(id: wiedergabe) {
            guard let id = wiedergabe else { return }
            await ton.bisTonende()
            if !Task.isCancelled && id == wiedergabe {
                wiedergabe = nil
            }
        }
        .onChange(of: phase) { if phase != .active { stoppen(); fokus = nil } }
        .onDisappear { stoppen() }
    }

    @ViewBuilder private func antworten(_ nummer: Int) -> some View {
        ForEach(0..<2, id: \.self) { i in
            let ausdruck = runde.optionen[i]
            Button {
                guard phase == .active, runde.nummer == nummer, runde.wahl == nil else { return }
                stoppen()
                runde.wählen(i, bei: nummer)
            } label: {
                Text(ausdruck).environment(\.locale, ziel.sprachort)
                    .font(.title3).multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, minHeight: 48, alignment: .leading)
            }.accessibilityIdentifier("unterschied-wahl-\(i)")
            hörbereich(ausdruck, in: ziel, titel: "Antwort \(i + 1)", id: "wahl-\(i)")
        }.id(nummer)
    }

    @ViewBuilder private func erklärung(_ befund: String) -> some View {
        let p = runde.paar
        Text(befund).font(.headline).id("vergleich")
            .accessibilityFocused($fokus, equals: "vergleich")
            .accessibilityIdentifier("unterschied-ergebnis")
        if let wahl = runde.wahl {
            Text("Deine Wahl")
            Text(runde.optionen[wahl]).environment(\.locale, ziel.sprachort)
        }
        zeile(p.wort, deutsch: p.sinn)
        zeile(p.anderes, deutsch: p.bedeutung)
        Text(p.unterschied).font(.title3).accessibilityIdentifier("unterschied-tipp")
        tonknopf(p.unterschied, in: .deutsch, titel: "Erklärung hören")
        if runde.nummer == 1 {
            Button("In die andere Richtung") {
                guard phase == .active else { return }
                stoppen()
                runde.wechseln()
            }.buttonStyle(.borderedProminent).accessibilityIdentifier("unterschied-wechsel")
        } else {
            Button("Im neuen Satz probieren") {
                guard phase == .active else { return }
                stoppen()
                weiter()
            }.buttonStyle(.borderedProminent).accessibilityIdentifier("unterschied-satz")
        }
    }

    private func zeile(_ original: String, deutsch: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(original).font(.headline).environment(\.locale, fach.sprachort)
            Text(deutsch).environment(\.locale, Reisefach.deutsch.sprachort)
        }.accessibilityElement(children: .contain)
    }

    @ViewBuilder private func hörbereich(_ text: String, in sprache: Reisefach, titel: String, id: String) -> some View {
        tonknopf(text, in: sprache, titel: titel + " hören")
        if sprache == fach, let schrift = runde.paar.buchstabieren(text) {
            if stimmen[.deutsch] != nil {
                tonknopf(schrift, in: .deutsch, titel: titel + " buchstabieren")
                    .accessibilityIdentifier("unterschied-schrift-" + id)
            } else if stimmenGeprüft {
                Text(schrift).font(.callout).accessibilityLabel(Text(titel + " buchstabiert. " + schrift))
            }
        }
    }

    @ViewBuilder private func tonknopf(_ text: String, in sprache: Reisefach, titel: String) -> some View {
        if let id = stimmen[sprache] {
            Button {
                guard phase == .active, !ton.bearbeitet(text, stimmenID: id) else { return }
                fehlt = false
                wiedergabe = UUID()
                ton.sprich(text, stimmenID: id) { fehlt = true; wiedergabe = nil }
            } label: {
                Label(titel, systemImage: "speaker.wave.2").frame(minHeight: 44)
            }
        } else if stimmenGeprüft {
            Text(titel + " ist gerade nicht möglich. Die Stimme für " + sprache.titel + " fehlt.")
                .font(.callout)
        }
    }

    private func stoppen() { ton.stoppe(); wiedergabe = nil; fehlt = false }
}

@MainActor
private struct Nachversuch: View {
    let fach: Reisefach
    let zurück: () -> Void
    let weiter: (() -> Void)?
    let rückweg: String
    @State private var runde: Lückenrunde
    @State private var diktat: Diktatauftrag?
    @State private var zweiteStimme: String?
    @State private var eingabe = ""
    @State private var ton = Vorleseauftrag()
    @State private var stimme: String?
    @State private var geprüft = false
    @State private var status = ""
    @State private var wiedergabe: UUID?
    @Environment(\.scenePhase) private var phase
    @FocusState private var schreibt: Bool
    @AccessibilityFocusState private var fokus: String?

    init(start: Lückenrunde, fach: Reisefach, zurück: @escaping () -> Void, weiter: (() -> Void)? = nil,
         rückweg: String = "Zurück zum ersten Vergleich") {
        self.rückweg = rückweg
        self.fach = fach
        self.zurück = zurück
        self.weiter = weiter
        _runde = State(initialValue: start)
    }

    var body: some View {
        nachversuch.fullScreenCover(item: $diktat) { auftrag in
            SatzdiktatView(start: auftrag.start) { self.diktat = nil }
        }
    }

    private var nachversuch: some View {
        ScrollViewReader { seite in
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Button(rückweg) { stoppen(); zurück() }
                        .accessibilityIdentifier("nachversuch-zurueck")
                    Text(runde.titel).font(.title2.bold()).accessibilityAddTraits(.isHeader)
                    Text(runde.auftrag).font(.title3)
                        .environment(\.locale, runde.sprache == .deutsch ? fach.sprachort : Reisefach.deutsch.sprachort)
                        .accessibilityIdentifier("nachversuch-auftrag")
                    if runde.ende == nil {
                        Button("Auftrag hören") { lies(runde.auftrag, in: runde.auftragssprache) }
                            .disabled(!geprüft).accessibilityIdentifier("nachversuch-auftrag-ton")
                    }
                    if let l = runde.satz {
                        Text(l.aufgabe).font(.title.bold()).fixedSize(horizontal: false, vertical: true)
                            .environment(\.locale, fach.sprachort)
                            .accessibilityLabel(Text(l.davor + " Lücke " + l.danach))
                            .accessibilityIdentifier("nachversuch-luecke")
                        if let rahmen = runde.hörlücke {
                            Button("Satz mit Lücke hören") { lies(rahmen, in: fach) }
                                .disabled(!geprüft).accessibilityIdentifier("nachversuch-luecke-ton")
                        }
                    }
                    if let ende = runde.ende {
                        auflösung(ende)
                    } else {
                        if !status.isEmpty {
                            Text(status).accessibilityIdentifier("nachversuch-tonstatus")
                            if wiedergabe != nil { Button("Ton stoppen") { stoppen() } }
                        }
                        schreiben
                    }
                    Text("Hier übst du für dich. Der erste Vergleich im Heft bleibt gleich. Dieser Versuch wird nicht gespeichert.")
                        .font(.callout).foregroundStyle(.secondary)
                }
                .buttonStyle(.bordered).controlSize(.large)
                .frame(maxWidth: 650, alignment: .leading).padding().frame(maxWidth: .infinity)
            }
            .onChange(of: runde.hilfen) {
                seite.scrollTo("hilfe", anchor: .center)
                fokus = "hilfe"
            }
            .onChange(of: runde.hinweis) {
                if runde.hinweis != nil { seite.scrollTo("stelle", anchor: .center); fokus = "stelle" }
            }
            .onChange(of: runde.ende) {
                if runde.ende != nil { seite.scrollTo("ende", anchor: .top); fokus = "ende" }
            }
        }
        .privacySensitive()
        .writingToolsBehavior(.disabled)
        .task(id: wiedergabe) {
            guard let id = wiedergabe else { return }
            await ton.bisTonende()
            if !Task.isCancelled && id == wiedergabe {
                wiedergabe = nil
                status = ""
            }
        }
        .task {
            let id = await ton.stimme(für: runde.sprache.sprachstimmen)
            guard !Task.isCancelled else { return }
            let andere: Reisefach = runde.sprache == .deutsch ? fach : .deutsch
            let zweite = await ton.stimme(für: andere.sprachstimmen)
            if !Task.isCancelled { stimme = id; zweiteStimme = zweite; geprüft = true }
        }
        .onDisappear { stoppen() }
        .onChange(of: phase) { if phase != .active { stoppen() } }
        .disabled(phase != .active)
        .scrollDismissesKeyboard(.interactively)
    }

    @ViewBuilder private var schreiben: some View {
        Text(runde.satz == nil ? "Schreibe das Beispiel auf " + runde.sprache.titel + "."
             : "Schreibe nur den fehlenden Teil auf " + fach.titel + ". Achte auf den Satzanfang.")
        TextField("Mein neuer Versuch", text: $eingabe, axis: .vertical)
            .textFieldStyle(.roundedBorder).focused($schreibt)
            .autocorrectionDisabled().textInputAutocapitalization(.never)
            .accessibilityIdentifier("nachversuch-text")
            .onChange(of: eingabe) {
                if runde.hinweis != nil { ton.stoppe(); wiedergabe = nil; status = "" }
                runde.ändern()
            }
        if !eingabe.isEmpty && !runde.möglich(eingabe) {
            Text(eingabe.contains(where: { $0.isLetter || $0.isNumber })
                 ? "Dein Text ist zu lang. Kürze ihn für diesen Vergleich."
                 : "Trage auch Buchstaben oder Zahlen ein.")
        }
        if let t = runde.hinweis {
            VStack(alignment: .leading, spacing: 6) {
                Label(t, systemImage: "text.magnifyingglass").font(.headline)
                Text("Vergleiche den gesuchten Teil. Auch andere Formulierungen können passen.")
                Button("Hinweis hören") { lies(t, in: .deutsch) }
                    .disabled(!geprüft).accessibilityIdentifier("nachversuch-stelle-ton")
                Button("Ändern") { schreibt = true }.accessibilityIdentifier("nachversuch-aendern")
            }.id("stelle").accessibilityElement(children: .contain)
                .accessibilityFocused($fokus, equals: "stelle").accessibilityIdentifier("nachversuch-stelle")
        }
        Button("Noch einmal vergleichen") {
            guard phase == .active else { return }
            stoppen()
            runde.vergleichen(eingabe)
        }.disabled(!runde.möglich(eingabe)).buttonStyle(.borderedProminent)
            .accessibilityIdentifier("nachversuch-pruefen")
        if runde.hilfen > 0 {
            VStack(alignment: .leading, spacing: 8) {
                Text(runde.tipp).accessibilityIdentifier("nachversuch-tipp")
                if runde.hilfen > 1 { Text(runde.starthilfe).accessibilityIdentifier("nachversuch-start") }
                Button("Hilfe hören") {
                    lies(runde.tipp + (runde.hilfen > 1 ? " " + runde.starthilfe : ""), in: .deutsch)
                }.disabled(!geprüft).accessibilityIdentifier("nachversuch-hilfe-ton")
            }.id("hilfe").accessibilityElement(children: .contain).accessibilityFocused($fokus, equals: "hilfe")
        }
        if runde.hilfen < 2 {
            Button(runde.hilfen == 0 ? "Tipp holen" : "Anfang zeigen") {
                stoppen()
                runde.helfen()
            }.accessibilityIdentifier("nachversuch-hilfe")
        }
        Button("Beispiel zeigen") {
            stoppen()
            runde.zeigen()
        }.accessibilityIdentifier("nachversuch-zeigen")
    }

    @ViewBuilder private func auflösung(_ ende: Lückenrunde.Abschluss) -> some View {
        Text(rückmeldung(ende))
            .font(.headline).id("ende").accessibilityFocused($fokus, equals: "ende")
            .accessibilityIdentifier("nachversuch-ergebnis")
        if !eingabe.isEmpty {
            Text("Deine Eingabe").font(.headline)
            Text(eingabe).environment(\.locale, runde.sprache.sprachort)
        }
        if runde.hilfen > 0 { Text(runde.hilfen == 1 ? "Ein Tipp geöffnet" : "Zwei Tipps geöffnet") }
        if ende == .anders { Text("Mit dem Ausdruck der Karte").font(.headline) }
        Text(runde.lesetext).font(.title2.bold()).environment(\.locale, runde.sprache.sprachort)
            .accessibilityIdentifier("nachversuch-beispiel")
        Button("Beispiel hören") { lies(runde.lesetext) }
            .disabled(!geprüft).accessibilityIdentifier("nachversuch-ton")
        if let v = runde.variante, let beispiel = runde.weitererSatz {
            Text("Mit deinem Ausdruck").font(.headline)
            Text(beispiel).font(.title2.bold()).environment(\.locale, runde.sprache.sprachort)
                .accessibilityIdentifier("nachversuch-variante")
            Button("Zweite Fassung hören") { lies(beispiel) }
                .disabled(!geprüft).accessibilityIdentifier("nachversuch-variante-ton")
            Text(v.vergleich).fixedSize(horizontal: false, vertical: true)
                .accessibilityIdentifier("nachversuch-unterschied")
        }
        if !status.isEmpty {
            Text(status)
            if wiedergabe != nil { Button("Ton stoppen") { stoppen() } }
        }
        if let start = Satzdiktat.nach(runde) {
            Button("Als Diktat üben") { stoppen(); diktat = Diktatauftrag(start: start) }
                .accessibilityIdentifier("nachversuch-diktat")
        }
        if let weiter {
            Button("Zum Satzpaar") { stoppen(); weiter() }
                .accessibilityIdentifier("nachversuch-satzbau")
        }
    }

    private func rückmeldung(_ ende: Lückenrunde.Abschluss) -> String {
        switch ende {
        case .gleich: "Der Wortlaut stimmt jetzt mit dem Beispiel überein."
        case .anders: "Dein Ausdruck steht in unserem zweiten Beispiel. Vergleiche beide Sätze."
        case .nachgeschaut: "Du hast das Beispiel geöffnet."
        }
    }

    private func lies(_ text: String, in sprache: Reisefach? = nil) {
        guard phase == .active else { return }
        let auswahl = (sprache ?? runde.sprache) == runde.sprache ? stimme : zweiteStimme
        guard let stimme = auswahl else { stoppen(); status = "Keine passende Stimme. Der Text bleibt lesbar."; return }
        guard !ton.bearbeitet(text, stimmenID: stimme) else { return }
        wiedergabe = UUID()
        status = "Ton wird vorbereitet …"
        ton.sprich(text, stimmenID: stimme, gestartet: { status = "Ton gestartet" },
                   fehlt: { wiedergabe = nil; status = "Ton fehlt. Der Text bleibt sichtbar." })
    }

    private func stoppen() { ton.stoppe(); wiedergabe = nil; status = ""; schreibt = false }
}

@MainActor
struct Satzliste: View {
    let ort: Reisekanton
    let klasse: Int
    let fach: Reisefach
    let journal: Sprachjournal
    let bereit: Bool
    let eintragen: @MainActor (Sprachjournal.Inhalt) -> Void
    var startcode: String? = nil
    @State private var geöffnet = false
    @State private var start: Satzrunde?
    @State private var suche = ""
    @State private var wiederholen = false

    var body: some View {
        Group {
            if let start, let s = Lernstation.finden(start.karte.code) {
                Satzblatt(s: s, start: start, journal: journal, ort: ort, klasse: klasse, bereit: bereit,
                          eintragen: eintragen, wählen: { self.start = $0 })
                    .id("\(ort.rawValue)/\(klasse)/\(start.karte.code)/\(start.nummer)")
            } else {
                Sprachliste(journal: journal, vorrat: Sprachjournal.vorrat(ort, klasse, fach),
                             richtung: nil) { jetzt in liste(jetzt) }
            }
        }
        .navigationTitle("Sätze bauen").navigationBarTitleDisplayMode(.inline)
        .onAppear {
            guard !geöffnet, let startcode,
                  let s = Sprachjournal.vorrat(ort, klasse, fach).first(where: { $0.code == startcode }) else { return }
            geöffnet = true
            start = journal.satzbeginn(s)
        }
    }

    private func liste(_ jetzt: Int64) -> some View {
        let vorrat = Sprachjournal.vorrat(ort, klasse, fach)
        let treffer = vorrat.filter { s in
            journal.satztreffer(s, suche: suche, jetzt: jetzt)
        }
        let auswahl = treffer.filter { s in
            let stand = journal.satzstand(s, jetzt: jetzt)
            return !wiederholen || stand == .offen || stand == .fällig
        }
        return List {
            Section {
                Text("\(fach.titel) · \(ort.rawValue) · bis Klasse \(klasse)").font(.headline)
                Text("Lege einen Satz aus Teilen. Probiere den zweiten aus dem Kopf. Willst du lieber tippen oder legen? Du kannst bei beiden wechseln.")
                Text("Bei Satz 2 kannst du nach Thema, Bereich oder Stationscode suchen. Das gesuchte Wort bleibt verdeckt.").font(.callout)
                TextField("Wort, Bedeutung oder Station suchen", text: $suche)
                    .privacySensitive().writingToolsBehavior(.disabled)
                    .autocorrectionDisabled().textInputAutocapitalization(.never)
                    .accessibilityIdentifier("satz-suche")
                if !suche.isEmpty { Button("Suche leeren") { suche = "" } }
                Toggle("Fortsetzen und heute wiederholen", isOn: $wiederholen)
                    .accessibilityIdentifier("satz-faellig")
                Text("Nach Hilfe, Nachschauen, einem anderen Wortlaut oder sichtbaren Teilen im zweiten Satz kommst du nach einem Tag wieder dran. Sonst nach drei Tagen. Beginnt das Paar vor dem Termin, bleibt die frühere Wiederholung erhalten.").font(.callout)
            }
            Section("\(auswahl.count) von \(vorrat.count) Satzpaaren") {
                if auswahl.isEmpty {
                    Text(journal.leereAuswahl(treffer, richtung: nil, jetzt: jetzt))
                }
                ForEach(journal.satzfolge(auswahl, jetzt: jetzt)) { s in
                    let stand = journal.satzstand(s, jetzt: jetzt)
                    Button {
                        start = journal.satzbeginn(s)
                    } label: {
                        VStack(alignment: .leading, spacing: 5) {
                            if stand == .offen {
                                Text(s.kartenthema).font(.title3.bold())
                                Text("\(s.klasse). Klasse · " + s.bereich)
                            } else {
                                Text(s.wort ?? "").font(.title3.bold()).environment(\.locale, fach.sprachort)
                                Text(s.titel + " · \(s.klasse). Klasse").foregroundStyle(.primary)
                            }
                            Text(stand == .offen ? "Satz 2 fortsetzen" : stand.titel).font(.callout.bold())
                            if let zeit = journal.wiederAb(s, richtung: nil, jetzt: jetzt) {
                                Text("Erneut ab " + Date(timeIntervalSince1970: TimeInterval(zeit))
                                    .formatted(date: .abbreviated, time: .standard)).font(.footnote)
                            }
                        }.frame(minHeight: 44, alignment: .leading).padding(.vertical, 4)
                    }.accessibilityIdentifier("satz-" + s.code)
                }
            }
        }.scrollDismissesKeyboard(.interactively)
    }
}

@MainActor
struct Satzblatt: View {
    var ausStation = false
    let s: Lernstation
    let journal: Sprachjournal
    let ort: Reisekanton
    let klasse: Int
    @State private var position: Int?
    private var nächste: Satzrunde? { journal.satzbeginn(s) }
    private var bestätigt: Bool {
        guard bereit, let position, let v = runde.ergebnis, nächste?.nummer == runde.nummer + 1 else { return false }
        return journal.bestätigt(.satzV1(s.code, runde.nummer, v), an: position, ort: ort, klasse: klasse)
    }
    let bereit: Bool
    let eintragen: @MainActor (Sprachjournal.Inhalt) -> Void
    let wählen: (Satzrunde?) -> Void
    @State private var runde: Satzrunde
    @State private var neu: Lückenrunde?
    @State private var diktat: Diktatauftrag?
    @State private var deutsch: String?
    @State private var entwurf = ""
    @State private var ton = Vorleseauftrag()
    @State private var stimme: String?
    @State private var geprüft = false
    @State private var status = ""
    @State private var wiedergabe: UUID?
    @Environment(\.scenePhase) private var phase
    @FocusState private var schreibt: Bool
    @AccessibilityFocusState private var fokus: String?
    @ScaledMetric(relativeTo: .body) private var mindestbreite: CGFloat = 155

    init(s: Lernstation, start: Satzrunde, journal: Sprachjournal, ort: Reisekanton, klasse: Int, bereit: Bool, ausStation: Bool = false,
         eintragen: @escaping @MainActor (Sprachjournal.Inhalt) -> Void, wählen: @escaping (Satzrunde?) -> Void) {
        self.ausStation = ausStation
        self.s = s
        self.journal = journal
        self.ort = ort
        self.klasse = klasse
        self.bereit = bereit
        self.eintragen = eintragen
        self.wählen = wählen
        _runde = State(initialValue: start)
    }

    @ViewBuilder var body: some View {
        if let neu, bestätigt {
            Nachversuch(start: neu, fach: s.fach, zurück: { self.neu = nil })
        } else {
            satzansicht.fullScreenCover(item: $diktat) { auftrag in
                SatzdiktatView(start: auftrag.start) { self.diktat = nil }
            }.onChange(of: bestätigt) { if !bestätigt { diktat = nil } }
        }
    }

    private var satzansicht: some View {
        ScrollViewReader { bild in
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Button(ausStation ? "Zur Station" : "Alle Satzpaare") { wählen(nil) }.accessibilityIdentifier("satz-liste")
                    Text(runde.zweiter ? "Satz 2 von 2" : "Satz 1 von 2")
                        .font(.headline).accessibilityAddTraits(.isHeader).accessibilityIdentifier("satz-nummer")
                    ProgressView(value: (runde.zweiter ? 1.0 : 0.0) + (bestätigt ? 1.0 : 0.0), total: 2.0)
                        .accessibilityLabel("Verglichene Sätze")
                    Text(runde.ziel).font(.title2.bold()).fixedSize(horizontal: false, vertical: true)
                        .accessibilityIdentifier("satz-ziel")
                    if runde.ergebnis == nil {
                        Button("Auftrag hören") { sprich(runde.ziel, mit: deutsch) }
                            .disabled(!geprüft).accessibilityIdentifier("satz-auftrag-ton")
                        if !status.isEmpty {
                            Text(status).accessibilityIdentifier("satz-tonstatus")
                            if wiedergabe != nil { Button("Ton stoppen") { satztonBeenden() } }
                        }
                    }
                    if let v = runde.ergebnis {
                        if bestätigt {
                            vergleich(v)
                        } else {
                            Text("Der Eintrag ist noch nicht bestätigt. Prüfe die Meldung im Lernheft.")
                                .accessibilityIdentifier("satz-ausstehend")
                        }
                    } else {
                        aufgabe
                    }
                    if runde.zweiter && !bestätigt {
                        Text("Wortkarte · " + s.kartenthema).font(.footnote)
                    } else { Text("Wortkarte aus «" + s.titel + "» · " + s.kartenthema).font(.footnote) }
                }
                .buttonStyle(.bordered).controlSize(.large)
                .frame(maxWidth: 680, alignment: .leading).padding().frame(maxWidth: .infinity)
            }
            .onChange(of: bestätigt) {
                if bestätigt { bild.scrollTo("ergebnis", anchor: .top); fokus = "ergebnis" }
            }
            .onChange(of: runde.hilfen) {
                bild.scrollTo("hilfe", anchor: .center)
                fokus = "hilfe"
            }
        }
        .task(id: wiedergabe) {
            guard let id = wiedergabe else { return }
            await ton.bisTonende()
            if !Task.isCancelled && id == wiedergabe {
                wiedergabe = nil
                status = ""
            }
        }
        .task {
            let id = await ton.stimme(für: s.fach.sprachstimmen)
            guard !Task.isCancelled else { return }
            let de = await ton.stimme(für: Reisefach.deutsch.sprachstimmen)
            if !Task.isCancelled { stimme = id; deutsch = de; geprüft = true }
        }
        .privacySensitive().writingToolsBehavior(.disabled)
        .onDisappear { satztonBeenden() }
        .onChange(of: phase) { if phase != .active { satztonBeenden(); schreibt = false } }
        .scrollDismissesKeyboard(.interactively)
    }

    @ViewBuilder private var aufgabe: some View {
        if runde.legen {
            bausteine
        } else {
            Text("Schreibe den Satz auf " + s.fach.titel + ". Vergleiche ihn dann mit einem möglichen Beispiel.")
            TextField("Mein Satz", text: $entwurf, axis: .vertical)
                .textFieldStyle(.roundedBorder).focused($schreibt)
                .autocorrectionDisabled().textInputAutocapitalization(.never)
                .accessibilityIdentifier("satz-text")
            if let hinweis = Satzdiktat.eingabehinweis(entwurf) {
                Text(hinweis).accessibilityIdentifier("satz-eingabehinweis")
            }
        }
        Button(runde.legen ? "Selber schreiben" : "Satzteile zeigen") {
            schreibt = false
            satztonBeenden()
            runde.wechseln()
        }.accessibilityIdentifier("satz-modus")
        if runde.hilfen > 0 {
            VStack(alignment: .leading, spacing: 8) {
                Text(runde.ersteHilfe).accessibilityIdentifier("satz-hilfe-1")
                if runde.hilfen > 1 { Text(runde.zweiteHilfe).accessibilityIdentifier("satz-hilfe-2") }
                Button("Hilfe hören") {
                    sprich(runde.ersteHilfe + (runde.hilfen > 1 ? " " + runde.zweiteHilfe : ""), mit: deutsch)
                }.disabled(!geprüft).accessibilityIdentifier("satz-hilfe-ton")
            }.id("hilfe").accessibilityElement(children: .contain).accessibilityFocused($fokus, equals: "hilfe")
        }
        if runde.hilfen < 2 {
            Button(runde.hilfen == 0 ? "Tipp holen" : "Satzanfang zeigen") {
                schreibt = false
                satztonBeenden()
                runde.helfen()
            }.accessibilityIdentifier("satz-hilfe")
        }
        Button("Mit Beispiel vergleichen") { abschliessen(false) }
            .buttonStyle(.borderedProminent).accessibilityIdentifier("satz-pruefen")
            .disabled(!bereit || runde.befund(entwurf) == nil)
        Button("Nur nachschauen") { abschliessen(true) }
            .accessibilityIdentifier("satz-zeigen").disabled(!bereit)
        Text("Das Heft merkt sich deinen Vergleich, die Art der Eingabe, sichtbare Satzteile und Hilfen. Dein eigener Satz bleibt nur auf dieser Seite.")
            .font(.callout)
    }

    @ViewBuilder private var bausteine: some View {
        Text("Tippe die Teile in der Reihenfolge an, in der du sie sagen würdest.")
        Text(runde.reihe.isEmpty ? "Dein Satz" : runde.gelegt)
            .font(.title3.bold()).frame(maxWidth: .infinity, minHeight: 52, alignment: .leading)
            .padding(.horizontal, 12).background(Color.accentColor.opacity(0.12), in: RoundedRectangle(cornerRadius: 14))
            .environment(\.locale, runde.reihe.isEmpty ? Reisefach.deutsch.sprachort : s.fach.sprachort)
            .accessibilityIdentifier("satz-gelegt")
        LazyVGrid(columns: [GridItem(.adaptive(minimum: min(mindestbreite, 230)), spacing: 10)], spacing: 10) {
            ForEach(runde.auslage, id: \.self) { i in
                let benutzt = runde.reihe.contains(i)
                Button { runde.wählen(i) } label: {
                    VStack(spacing: 4) {
                        Text(runde.teile[i]).font(.headline).fixedSize(horizontal: false, vertical: true)
                            .environment(\.locale, s.fach.sprachort)
                        if benutzt { Image(systemName: "checkmark").accessibilityHidden(true) }
                    }.frame(maxWidth: .infinity, minHeight: 44)
                }
                .disabled(benutzt)
                .accessibilityValue(benutzt ? "Schon gelegt" : "Verfügbar")
                .accessibilityIdentifier("satz-teil-\(i)")
            }
        }
        Button { runde.zurück() } label: { Label("Letzten Teil zurücklegen", systemImage: "arrow.uturn.backward") }
            .disabled(runde.reihe.isEmpty).accessibilityIdentifier("satz-zurueck")
    }

    @ViewBuilder private func vergleich(_ v: Satzrunde.Versuch) -> some View {
        Text(v.befund.text).font(.headline)
            .accessibilityIdentifier("satz-befund").accessibilityFocused($fokus, equals: "ergebnis").id("ergebnis")
        if v.befund != .gezeigt {
            Text("Dein Satz").font(.headline)
            Text(v.gelegt ? runde.gelegt : entwurf).font(.title3)
                .environment(\.locale, s.fach.sprachort).accessibilityIdentifier("satz-eigen")
        }
        VStack(alignment: .leading, spacing: 8) {
            Text("Ein Beispiel").font(.headline)
            Text(runde.vorlage).font(.title2.bold()).environment(\.locale, s.fach.sprachort)
                .accessibilityIdentifier("satz-vorlage")
            Button { hören() } label: { Label("Beispiel hören", systemImage: "speaker.wave.2") }
                .disabled(!geprüft).accessibilityIdentifier("satz-ton")
            if !status.isEmpty {
                Text(status)
                if wiedergabe != nil { Button("Ton stoppen") { satztonBeenden() } }
            }
        }.frame(maxWidth: .infinity, alignment: .leading).padding()
            .background(Color.secondary.opacity(0.10), in: RoundedRectangle(cornerRadius: 14))
        if v.befund != .gezeigt,
           let ort = Schreibstelle.zumSatz(v.gelegt ? runde.gelegt : entwurf, ziel: runde.vorlage, fach: s.fach),
           ort != v.befund.text {
            Label(ort, systemImage: "text.magnifyingglass").accessibilityIdentifier("satz-stelle")
        }
        if bestätigt {
            Button("Satz noch einmal schreiben") {
                satztonBeenden()
                neu = Lückenrunde(runde, fach: s.fach)
            }.accessibilityIdentifier("satz-neu")
            if let start = Satzdiktat.nach(runde) {
                Button("Als Diktat üben") {
                    satztonBeenden()
                    diktat = Diktatauftrag(start: start)
                }.accessibilityIdentifier("satz-diktat")
            }
        }
        if !runde.zweiter { Text(runde.karte.tipp).accessibilityIdentifier("satz-erklaerung") }
        if runde.zweiter {
            Label("Jetzt bist du dran", systemImage: "bubble.left").font(.headline)
            Text(runde.karte.frage).accessibilityIdentifier("satz-frage")
            Text("Sprich deine Idee aus oder schreib sie auf Papier. Besprecht, ob sie zu der Frage passt.")
            if bestätigt {
                Sprachfrist(kennung: "satz-wiederholen") { jetzt in
                    journal.satztermin(s, jetzt: jetzt)
                }
            }
            Button(ausStation ? "Zur Station" : "Weitere Sätze wählen") { wählen(nil) }.buttonStyle(.borderedProminent)
                .accessibilityIdentifier("satz-fertig")
        } else if bestätigt, let nächste {
            Button("Weiter zum zweiten Satz") { satztonBeenden(); wählen(nächste) }.buttonStyle(.borderedProminent)
                .accessibilityIdentifier("satz-weiter")
        }
    }

    private func abschliessen(_ zeigen: Bool) {
        guard phase == .active, bereit, position == nil, nächste?.nummer == runde.nummer,
              let ereignis = runde.abschliessen(entwurf, nachschauen: zeigen) else { return }
        schreibt = false
        satztonBeenden()
        position = journal.einträge.count
        eintragen(ereignis)
    }

    private func hören() {
        guard phase == .active, bestätigt else { return }
        sprich(runde.vorlage, mit: stimme)
    }

    private func sprich(_ text: String, mit id: String?) {
        guard phase == .active else { return }
        guard let stimme = id else {
            satztonBeenden()
            status = "Keine passende Stimme verfügbar. Der Text bleibt lesbar."
            return
        }
        guard !ton.bearbeitet(text, stimmenID: stimme) else { return }
        wiedergabe = UUID()
        status = "Ton wird vorbereitet …"
        ton.sprich(text, stimmenID: stimme, gestartet: { status = "Ton gestartet" },
                   fehlt: { wiedergabe = nil; status = "Ton fehlt. Der Satz bleibt sichtbar." })
    }

    private func satztonBeenden() {
        ton.stoppe()
        wiedergabe = nil
        status = ""
    }
}

private struct Diktatauftrag: Identifiable {
    let id = UUID()
    let start: Satzdiktat
}

@MainActor
private struct SatzdiktatView: View {
    let anfang: Satzdiktat
    let zurück: () -> Void
    @State private var spiel: Satzdiktat
    @State private var eingabe = ""
    @State private var verwerfen = false
    @State private var ton = Vorleseauftrag()
    @State private var stimme: String?
    @State private var geprüft = false
    @State private var fehlt = false
    @State private var wiedergabe: UUID?
    @State private var sprung: String?
    @FocusState private var schreibt: Bool
    @AccessibilityFocusState private var fokus: String?
    @Environment(\.scenePhase) private var phase

    init(start: Satzdiktat, zurück: @escaping () -> Void) {
        anfang = start
        self.zurück = zurück
        _spiel = State(initialValue: start)
    }

    var body: some View {
        ScrollViewReader { bild in
            ScrollView {
                VStack(alignment: .leading, spacing: 15) {
                    Button("Zurück zum Vergleich") { verlassen() }
                        .accessibilityIdentifier("diktat-zurueck")
                    Text("Satzdiktat · " + spiel.fach.titel)
                        .font(.title2.bold()).accessibilityAddTraits(.isHeader)
                        .id("start").accessibilityFocused($fokus, equals: "start")
                        .accessibilityIdentifier("diktat-titel")
                    if let text = spiel.rückmeldung {
                        Text(text).font(.headline).id("ergebnis").accessibilityFocused($fokus, equals: "ergebnis")
                            .accessibilityIdentifier("diktat-ergebnis")
                    } else {
                        Text("Höre den Satz oder lies ihn in Teilen. Schreibe den ganzen Satz mit Satzzeichen.")
                        abschnitte
                    }
                    hören
                    if let lesetext = spiel.lesetext {
                        Text(lesetext).font(.title3.bold()).fixedSize(horizontal: false, vertical: true)
                            .environment(\.locale, spiel.fach.sprachort)
                            .id("text").accessibilityFocused($fokus, equals: "text")
                            .accessibilityIdentifier("diktat-lesetext")
                    }
                    if spiel.ende == nil {
                        schreiben
                    } else {
                        if !eingabe.isEmpty {
                            Text("Dein Satz").font(.headline)
                            Text(eingabe).environment(\.locale, spiel.fach.sprachort)
                                .accessibilityIdentifier("diktat-eigen")
                        }
                        Button("Noch einmal verdeckt üben") {
                            leeren()
                            zeige("start")
                        }.accessibilityIdentifier("diktat-neu")
                    }
                    Text("Nur zum Üben. Dein Satz wird beim Verlassen des Diktats oder beim Wechsel der App gelöscht. Das Heft bleibt unverändert.")
                        .font(.callout).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
                }
                .buttonStyle(.bordered).controlSize(.large)
                .frame(maxWidth: 650, alignment: .leading).padding().frame(maxWidth: .infinity)
            }
            .onChange(of: sprung) {
                guard let ziel = sprung else { return }
                sprung = nil
                guard phase == .active else { return }
                bild.scrollTo(ziel, anchor: .top)
                fokus = ziel
            }
        }
        .disabled(phase != .active)
        .privacySensitive().writingToolsBehavior(.disabled).scrollDismissesKeyboard(.interactively)
        .interactiveDismissDisabled()
        .accessibilityAction(.escape) { verlassen() }
        .alert("Diktat verlassen?", isPresented: $verwerfen) {
            Button("Behalten", role: .cancel) {}
            Button("Text löschen und zurück", role: .destructive) { leeren(); zurück() }
        } message: { Text("Dein angefangener Satz wird gelöscht.") }
        .task {
            let id = await ton.stimme(für: spiel.fach.sprachstimmen)
            guard !Task.isCancelled else { return }
            stimme = id
            geprüft = true
        }
        .task(id: wiedergabe) {
            guard let id = wiedergabe else { return }
            await ton.bisTonende()
            if !Task.isCancelled && id == wiedergabe { wiedergabe = nil }
        }
        .onChange(of: phase) { if phase != .active { leeren() } }
        .onDisappear { leeren() }
    }

    @ViewBuilder private var abschnitte: some View {
        Text(spiel.abschnitt).font(.headline)
            .id("abschnitt").accessibilityFocused($fokus, equals: "abschnitt")
            .accessibilityIdentifier("diktat-abschnitt")
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 136), spacing: 8)], spacing: 8) {
            Button("Ganzer Satz") { wähle(nil) }
                .disabled(spiel.teil == nil).accessibilityIdentifier("diktat-ganz")
            ForEach(0..<spiel.anzahl, id: \.self) { i in
                Button("Teil \(i + 1)") { wähle(i) }.disabled(spiel.teil == i)
                    .accessibilityIdentifier("diktat-teil-\(i)")
            }
        }
    }

    @ViewBuilder private var hören: some View {
        if let stimme {
            Button {
                guard phase == .active else { return }
                let text = spiel.hörtext
                guard !ton.bearbeitet(text, stimmenID: stimme) else { return }
                let id = UUID()
                wiedergabe = id
                fehlt = false
                ton.sprich(text, stimmenID: stimme) {
                    if wiedergabe == id { fehlt = true; wiedergabe = nil }
                }
            } label: {
                Label(spiel.teil == nil ? "Satz hören" : "Diesen Teil hören", systemImage: "speaker.wave.2")
            }.accessibilityIdentifier("diktat-ton")
            if wiedergabe != nil {
                Button("Ton stoppen") { stoppen() }.accessibilityIdentifier("diktat-stopp")
            }
        }
        if geprüft && (stimme == nil || fehlt) {
            Text(spiel.ende == nil ? "Kein Ton. Mit «Text einblenden» kannst du auch ohne Ton üben."
                 : "Kein Ton. Der Satz bleibt lesbar.").font(.callout).accessibilityIdentifier("diktat-ton-fehlt")
        }
        if spiel.ende == nil {
            Button(spiel.sichtbar ? "Text verdecken" : "Text einblenden") {
                stoppen()
                spiel.lesen()
                zeige(spiel.sichtbar ? "text" : "abschnitt")
            }.accessibilityIdentifier("diktat-lesen")
        }
    }

    @ViewBuilder private var schreiben: some View {
        TextField("Mein ganzer Satz", text: $eingabe, axis: .vertical)
            .lineLimit(2...7).textFieldStyle(.roundedBorder).focused($schreibt)
            .autocorrectionDisabled().textInputAutocapitalization(.never)
            .accessibilityIdentifier("diktat-text")
            .onChange(of: eingabe) { spiel.ändern() }
        if let grund = Satzdiktat.eingabehinweis(eingabe) {
            Text(grund).accessibilityIdentifier("diktat-eingabehinweis")
        }
        if let text = spiel.hinweis {
            Text(text).font(.headline).fixedSize(horizontal: false, vertical: true)
                .id("hinweis").accessibilityFocused($fokus, equals: "hinweis")
                .accessibilityIdentifier("diktat-hinweis")
            Text("Verglichen wird nur der vorgegebene Satz. Andere Formulierungen können ebenfalls passen.")
                .font(.callout)
            Button("Meinen Satz ändern") { schreibt = true }.accessibilityIdentifier("diktat-aendern")
        }
        Button("Satz vergleichen") {
            stoppen()
            spiel.prüfen(eingabe)
            zeige(spiel.ende == nil ? "hinweis" : "ergebnis")
        }.buttonStyle(.borderedProminent).disabled(!spiel.möglich(eingabe))
            .accessibilityIdentifier("diktat-pruefen")
        Button("Auflösen") {
            stoppen()
            spiel.zeigen()
            zeige("ergebnis")
        }.accessibilityIdentifier("diktat-zeigen")
    }

    private func zeige(_ ziel: String) { sprung = ziel }

    private func verlassen() {
        stoppen()
        if spiel.ende == nil && !eingabe.isEmpty { verwerfen = true }
        else { zurück() }
    }

    private func wähle(_ i: Int?) {
        stoppen()
        fehlt = false
        spiel.wählen(i)
        zeige("abschnitt")
    }

    private func stoppen() {
        ton.stoppe()
        wiedergabe = nil
        schreibt = false
    }

    private func leeren() {
        stoppen()
        verwerfen = false
        fehlt = false
        spiel = anfang
        eingabe = ""
        fokus = nil
        sprung = nil
    }
}
