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
    var einstieg: (String, Sprachjournal.Richtung)? = nil
    @State private var geöffnet = false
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

@MainActor
struct Satzliste: View {
    let ort: Reisekanton
    let klasse: Int
    let fach: Reisefach
    let journal: Sprachjournal
    let bereit: Bool
    let eintragen: (Sprachjournal.Inhalt) -> Void
    var startcode: String? = nil
    @State private var geöffnet = false
    @State private var start: Satzrunde?
    @State private var suche = ""
    @State private var wiederholen = false

    var body: some View {
        Group {
            if let start, let s = Lernstation.finden(start.karte.code) {
                Satzblatt(s: s, start: start, nächste: journal.satzbeginn(s), bereit: bereit,
                          eintragen: eintragen, wählen: { self.start = $0 })
                    .id("\(start.karte.code)/\(start.nummer)")
            } else {
                TimelineView(.periodic(from: .now, by: 60)) { zeit in
                    liste(Int64(zeit.date.timeIntervalSince1970))
                }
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
        let auswahl = vorrat.filter { s in
            let stand = journal.satzstand(s, jetzt: jetzt)
            let passt = suche.isEmpty || [s.code, s.wort ?? "", s.sinn ?? "", s.titel]
                .contains { $0.localizedStandardContains(suche) }
            return passt && (!wiederholen || stand == .offen || stand == .fällig)
        }
        return List {
            Section {
                Text("\(fach.titel) · \(ort.rawValue) · bis Klasse \(klasse)").font(.headline)
                Text("Lege einen Satz aus Teilen. Probiere den zweiten aus dem Kopf. Willst du lieber tippen oder legen? Du kannst bei beiden wechseln.")
                TextField("Wort, Bedeutung oder Station suchen", text: $suche)
                    .autocorrectionDisabled().textInputAutocapitalization(.never)
                    .accessibilityIdentifier("satz-suche")
                if !suche.isEmpty { Button("Suche leeren") { suche = "" } }
                Toggle("Fortsetzen und heute wiederholen", isOn: $wiederholen)
                    .accessibilityIdentifier("satz-faellig")
                Text("Nach Hilfe, Nachschauen, einem anderen Wortlaut oder sichtbaren Teilen im zweiten Satz kommst du nach einem Tag wieder dran. Sonst nach drei Tagen.").font(.callout)
            }
            Section("\(auswahl.count) von \(vorrat.count) Satzpaaren") {
                if auswahl.isEmpty {
                    Text(wiederholen ? "In dieser Auswahl ist kein Satz offen oder fällig." : "Kein Treffer. Versuche einen Teil des Wortes.")
                }
                ForEach(journal.satzfolge(auswahl, jetzt: jetzt)) { s in
                    let stand = journal.satzstand(s, jetzt: jetzt)
                    Button {
                        start = journal.satzbeginn(s)
                    } label: {
                        VStack(alignment: .leading, spacing: 5) {
                            Text(s.wort ?? "").font(.title3.bold()).environment(\.locale, fach.sprachort)
                            Text(s.titel + " · \(s.klasse). Klasse").foregroundStyle(.primary)
                            Text(stand == .offen ? "Satz 2 fortsetzen" : stand.titel).font(.callout.bold())
                            if case .warten(let zeit) = stand {
                                Text("Erneut ab " + Date(timeIntervalSince1970: TimeInterval(zeit))
                                    .formatted(date: .abbreviated, time: .shortened)).font(.footnote)
                            }
                        }.frame(minHeight: 44, alignment: .leading).padding(.vertical, 4)
                    }.accessibilityIdentifier("satz-" + s.code)
                }
            }
        }.scrollDismissesKeyboard(.interactively)
    }
}

@MainActor
private struct Satzblatt: View {
    let s: Lernstation
    let nächste: Satzrunde?
    let bereit: Bool
    let eintragen: (Sprachjournal.Inhalt) -> Void
    let wählen: (Satzrunde?) -> Void
    @State private var runde: Satzrunde
    @State private var entwurf = ""
    @State private var ton = Vorleseauftrag()
    @State private var stimme: String?
    @State private var geprüft = false
    @State private var status = ""
    @Environment(\.scenePhase) private var phase
    @FocusState private var schreibt: Bool
    @AccessibilityFocusState private var fokus: String?
    @ScaledMetric(relativeTo: .body) private var mindestbreite: CGFloat = 155

    init(s: Lernstation, start: Satzrunde, nächste: Satzrunde?, bereit: Bool,
         eintragen: @escaping (Sprachjournal.Inhalt) -> Void, wählen: @escaping (Satzrunde?) -> Void) {
        self.s = s
        self.nächste = nächste
        self.bereit = bereit
        self.eintragen = eintragen
        self.wählen = wählen
        _runde = State(initialValue: start)
    }

    var body: some View {
        ScrollViewReader { bild in
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Button("Alle Satzpaare") { wählen(nil) }.accessibilityIdentifier("satz-liste")
                    Text(runde.zweiter ? "Satz 2 von 2" : "Satz 1 von 2")
                        .font(.headline).accessibilityAddTraits(.isHeader).accessibilityIdentifier("satz-nummer")
                    ProgressView(value: (runde.zweiter ? 1.0 : 0.0) + (runde.ergebnis == nil ? 0.0 : 1.0), total: 2.0)
                        .accessibilityLabel("Verglichene Sätze")
                    Text(runde.ziel).font(.title2.bold()).fixedSize(horizontal: false, vertical: true)
                        .accessibilityIdentifier("satz-ziel")
                    if let v = runde.ergebnis {
                        vergleich(v)
                    } else {
                        aufgabe
                    }
                    Text("Wortkarte aus «" + s.titel + "» · " + s.code).font(.footnote)
                }
                .buttonStyle(.bordered).controlSize(.large)
                .frame(maxWidth: 680, alignment: .leading).padding().frame(maxWidth: .infinity)
            }
            .onChange(of: runde.ergebnis) {
                if runde.ergebnis != nil { bild.scrollTo("ergebnis", anchor: .top); fokus = "ergebnis" }
            }
            .onChange(of: runde.hilfen) {
                bild.scrollTo("hilfe", anchor: .center)
                fokus = "hilfe"
            }
        }
        .task {
            let id = await ton.stimme(für: s.fach.sprachstimmen)
            if !Task.isCancelled { stimme = id; geprüft = true }
        }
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
            if entwurf.count > 240 || entwurf.utf8.count > 1024 {
                Text("Dein Satz ist zu lang. Kürze ihn auf höchstens 240 Zeichen.")
            }
        }
        Button(runde.legen ? "Selber schreiben" : "Satzteile zeigen") {
            schreibt = false
            runde.wechseln()
        }.accessibilityIdentifier("satz-modus")
        if runde.hilfen > 0 {
            VStack(alignment: .leading, spacing: 8) {
                Text(runde.ersteHilfe).accessibilityIdentifier("satz-hilfe-1")
                if runde.hilfen > 1 { Text(runde.zweiteHilfe).accessibilityIdentifier("satz-hilfe-2") }
            }.id("hilfe").accessibilityElement(children: .contain).accessibilityFocused($fokus, equals: "hilfe")
        }
        if runde.hilfen < 2 {
            Button(runde.hilfen == 0 ? "Tipp holen" : "Satzanfang zeigen") {
                schreibt = false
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
                Button("Ton stoppen") { satztonBeenden() }
            }
        }.frame(maxWidth: .infinity, alignment: .leading).padding()
            .background(Color.secondary.opacity(0.10), in: RoundedRectangle(cornerRadius: 14))
        if !runde.zweiter { Text(runde.karte.tipp).accessibilityIdentifier("satz-erklaerung") }
        if runde.zweiter {
            Label("Jetzt bist du dran", systemImage: "bubble.left").font(.headline)
            Text(runde.karte.frage).accessibilityIdentifier("satz-frage")
            Text("Sprich deine Idee aus oder schreib sie auf Papier. Besprecht, ob sie zu der Frage passt.")
            if nächste?.nummer == runde.nummer + 1 {
                let stand = v.befund == .vorlage && !v.teileGesehen && v.hilfen == 0 &&
                    runde.vorher?.befund == .vorlage && runde.vorher?.hilfen == 0
                Text(stand ? "Wiederhole das Paar nach drei Tagen." : "Versuch das Paar morgen noch einmal.")
                    .accessibilityIdentifier("satz-wiederholen")
            }
            Button("Weitere Sätze wählen") { wählen(nil) }.buttonStyle(.borderedProminent)
                .accessibilityIdentifier("satz-fertig")
        } else if let nächste, nächste.nummer == runde.nummer + 1 {
            Button("Weiter zum zweiten Satz") { satztonBeenden(); wählen(nächste) }.buttonStyle(.borderedProminent)
                .accessibilityIdentifier("satz-weiter")
        }
        if nächste?.nummer != runde.nummer + 1 {
            Text("Der Eintrag ist noch nicht bestätigt. Prüfe die Meldung im Lernheft.")
        }
    }

    private func abschliessen(_ zeigen: Bool) {
        guard phase == .active, bereit, nächste?.nummer == runde.nummer,
              let ereignis = runde.abschliessen(entwurf, nachschauen: zeigen) else { return }
        schreibt = false
        eintragen(ereignis)
    }

    private func hören() {
        guard phase == .active, runde.ergebnis != nil else { return }
        guard let stimme else {
            status = "Keine passende Stimme verfügbar. Lies das Beispiel selbst oder mit jemandem zusammen."
            return
        }
        let text = runde.vorlage
        guard !ton.bearbeitet(text, stimmenID: stimme) else { return }
        status = "Ton wird vorbereitet …"
        ton.sprich(text, stimmenID: stimme, gestartet: { status = "Ton gestartet" },
                   fehlt: { status = "Ton fehlt. Der Satz bleibt sichtbar." })
    }

    private func satztonBeenden() {
        ton.stoppe()
        status = ""
    }
}
