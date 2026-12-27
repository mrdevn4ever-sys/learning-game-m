import SwiftUI
import TaskEngine

@MainActor
struct StationenView: View {
    let heft: Lernreise
    let beschäftigt: Bool
    let verfügbar: Bool
    let senden: (Lernreise.Aktion) -> Void
    @State private var seite: Stationsjournal.Kennung?
    @State private var themen: [Lernstation]?
    @State private var suche = ""
    @State private var bereich = ""
    @Environment(\.dismiss) private var schliessen
    @Environment(\.scenePhase) private var phase

    private var journal: Stationsjournal { heft.stationen }
    private var kanton: Reisekanton { heft.kanton }

    var body: some View {
        NavigationStack {
            Group {
                if !verfügbar {
                    ContentUnavailableView("Schritt nicht bestätigt", systemImage: "exclamationmark.triangle",
                        description: Text("Schliesse die Stationen und lade dein Heft erneut."))
                } else if let seite {
                    detail(seite)
                } else if let themen {
                    if themen.isEmpty {
                        Text("Die Lernstationen konnten nicht geladen werden. Die anderen Matheaufgaben bleiben verfügbar.")
                    } else {
                        TimelineView(.periodic(from: .now, by: 60)) { zeit in
                            übersicht(themen, Int64(zeit.date.timeIntervalSince1970))
                        }
                    }
                } else { ProgressView("Lernstationen ordnen …") }
            }
            .navigationTitle("Mathe entdecken")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Schliessen") { schliessen() }.accessibilityIdentifier("station-schliessen")
                }
                if seite != nil {
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Alle Stationen") { seite = nil }.accessibilityIdentifier("station-liste")
                    }
                }
            }
        }
        .task {
            guard themen == nil else { return }
            let ort = kanton, klasse = heft.stufe
            let daten = await Task.detached(priority: .userInitiated) { Lernstation.angebot(ort, klasse) }.value
            if !Task.isCancelled { themen = daten }
        }
        .interactiveDismissDisabled(beschäftigt)
        .disabled(beschäftigt)
        .fontDesign(.rounded)
        .privacySensitive()
        .writingToolsBehavior(.disabled)
        .accessibilityHidden(phase != .active)
        .overlay { if phase != .active { Color(uiColor: .systemBackground).ignoresSafeArea() } }
    }

    private func öffnen(_ s: Lernstation) {
        guard !beschäftigt, phase == .active, verfügbar else { return }
        let nr = journal.nächste(kanton, s.code)
        if journal.blatt(kanton, s.code) == nil { senden(.stationV1(nr, .öffnen)) }
        seite = nr
    }

    @ViewBuilder private func detail(_ nr: Stationsjournal.Kennung) -> some View {
        let zuletzt = journal.letzter(kanton, nr.code)
        let beleg = zuletzt?.id == nr ? zuletzt : nil
        if let b = beleg?.blatt ?? journal.blatt(kanton, nr.code), b.id == nr {
            Stationsblatt(blatt: b, beleg: beleg, nachbar: beleg.flatMap(journal.nachbar),
                          senden: { schritt in
                guard !beschäftigt, phase == .active, seite == nr else { return }
                senden(.stationV1(nr, schritt))
            }, öffnen: öffnen).id(nr)
        } else if beschäftigt {
            ProgressView("Station öffnen …")
        } else {
            Text("Das Blatt lässt sich nicht öffnen. Gehe zur Liste zurück.")
        }
    }

    private func übersicht(_ alle: [Lernstation], _ jetzt: Int64) -> some View {
        let liste = alle.filter { (bereich.isEmpty || $0.bereich == bereich) && $0.enthält(suche) }
        let gruppen = Set(alle.map(\.bereich)).sorted()
        return List {
            Section {
                if let s = journal.vorschlag(liste, kanton, jetzt: jetzt) {
                    Button {
                        öffnen(s)
                    } label: {
                        VStack(alignment: .leading, spacing: 8) {
                            Label(journal.stand(kanton, s.code, jetzt: jetzt).titel, systemImage: "signpost.right.fill")
                                .font(.callout.bold())
                            Text(s.titel).font(.title2.bold())
                            Text(s.ziel).foregroundStyle(.primary)
                        }.frame(maxWidth: .infinity, alignment: .leading).padding(.vertical, 8)
                    }.accessibilityIdentifier("station-vorschlag")
                }
                Text("Ein Vorschlag für dich. Du darfst auch selbst wählen und jederzeit pausieren.")
                TextField("Thema oder Titel suchen", text: $suche)
                    .autocorrectionDisabled().textInputAutocapitalization(.never)
                    .accessibilityIdentifier("station-suche")
                if !suche.isEmpty { Button("Suche leeren") { suche = "" } }
                Picker("Bereich", selection: $bereich) {
                    Text("Alles").tag("")
                    ForEach(gruppen, id: \.self) { g in Text(g).tag(g) }
                }
                if liste.isEmpty { Text("Kein Treffer. Versuche ein einzelnes Wort oder wähle «Alles».") }
            } header: { Text("\(kanton.rawValue) · \(heft.stufe). Klasse") }
            ForEach(gruppen, id: \.self) { g in
                let passend = liste.filter { $0.bereich == g }
                if !passend.isEmpty {
                    Section(g) {
                        ForEach(passend) { s in
                            let stand = journal.stand(kanton, s.code, jetzt: jetzt)
                            Button { öffnen(s) } label: {
                                VStack(alignment: .leading, spacing: 6) {
                                    Text(s.titel).font(.headline)
                                    Text(s.ziel).foregroundStyle(.primary)
                                    Text(stand.titel).font(.callout.bold())
                                    if case .warten(let zeit) = stand {
                                        Text("Erneut ab " + Date(timeIntervalSince1970: TimeInterval(zeit))
                                            .formatted(date: .abbreviated, time: .shortened)).font(.footnote)
                                    }
                                }.frame(minHeight: 44).padding(.vertical, 4)
                            }.accessibilityIdentifier("station-" + s.code)
                            if let alt = journal.letzter(kanton, s.code) {
                                Button("Letzte Antwort und zweite Aufgabe") { seite = alt.id }
                                    .accessibilityLabel(Text(s.titel + " · Letzte Antwort und zweite Aufgabe"))
                                    .accessibilityIdentifier("station-rueckblick-" + s.code)
                            }
                        }
                    }
                }
            }
            Section {
                Text("Die Geräteuhr erinnert dich nach einem oder drei Tagen an bekannte Fragen. Bei einem unsicheren Zeitpunkt entscheidest du selbst.")
                Text("Das Heft merkt sich offene Stationen, Hilfen, Vorlesewünsche, das Öffnen von Material und das Ergebnis bestätigter Antworten. Die Zeichnung, die Werkzeugwerte und dein getippter Text bleiben nur im Blatt. Lass persönliche Angaben weg.")
            }
        }.scrollDismissesKeyboard(.interactively)
    }
}

@MainActor
private struct Stationsblatt: View {
    let blatt: Stationsjournal.Blatt
    let beleg: Stationsjournal.Beleg?
    let nachbar: Lernstation?
    let senden: (Stationsjournal.Schritt) -> Void
    let öffnen: (Lernstation) -> Void
    @State private var notiz = Lernnotiz()
    @State private var antwort = ""
    @State private var wahl: Int?
    @State private var unklar = false
    @State private var zeigen = false
    @State private var materialOffen = false
    @FocusState private var schreibt: Bool
    @Environment(\.handschriftAktiv) private var handschrift
    @AccessibilityFocusState private var fokus: Ort?
    private enum Ort: Hashable { case start, hilfe, unklar, material, frage, auswahl, wechsel }
    private var s: Lernstation { blatt.station }
    private var hilfen: [String] { [s.tipp, s.schritt, s.beispiel] }

    private var gelesen: String {
        var teile = [s.titel]
        if let beleg {
            teile += [s.frage, beleg.ergebnis, beleg.erklärung, s.wechsel]
            if zeigen { teile.append(s.pruefen) }
        } else if blatt.prüft {
            teile.append(s.frage)
            if blatt.auswahl { teile += blatt.antworten }
        } else {
            teile += [s.ziel, s.wissen, s.auftrag]
            teile.append(contentsOf: hilfen.prefix(blatt.tipps))
        }
        return teile.joined(separator: " … ")
    }

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text(s.bereich + " · Versuch \(blatt.id.nummer)").font(.callout)
                    Text(s.titel).font(.title.bold()).accessibilityAddTraits(.isHeader)
                        .accessibilityFocused($fokus, equals: .start).id(Ort.start)
                    Zielton(text: gelesen, fach: .mathematik, freigegeben: beleg != nil || blatt.ton) { senden(.vorlesen) }
                    if let beleg { rückmeldung(beleg) }
                    else if blatt.prüft { frage }
                    else { auftrag }
                    if (blatt.material || beleg != nil) && materialOffen {
                        Text("Werkzeug").font(.title2.bold()).accessibilityAddTraits(.isHeader)
                            .accessibilityFocused($fokus, equals: .material).id(Ort.material)
                        MathematerialView(code: s.code)
                    } else {
                        Button {
                            schreibt = false
                            if !blatt.material && beleg == nil { senden(.material) }
                            materialOffen = true
                        } label: {
                            Label("Werkzeug öffnen", systemImage: "ruler")
                        }.accessibilityIdentifier("station-werkzeug")
                    }
                    if handschrift { Lernentwurf(notiz: $notiz) }
                    Text("Zeichne auf Papier oder erkläre deinen Weg laut. Beim Verlassen verschwinden Zeichnung, Werkzeugwerte und Eingabetext.")
                        .font(.footnote).foregroundStyle(.secondary)
                }
                .buttonStyle(.bordered).controlSize(.large)
                .frame(maxWidth: 680, alignment: .leading).padding(20).frame(maxWidth: .infinity)
            }
            .background(Color(uiColor: .systemGroupedBackground))
            .scrollDismissesKeyboard(.interactively)
            .onChange(of: blatt.tipps) { gehe(.hilfe, proxy) }
            .onChange(of: blatt.prüft) { gehe(.start, proxy) }
            .onChange(of: blatt.auswahl) { gehe(.auswahl, proxy) }
            .onChange(of: beleg != nil) { gehe(.start, proxy) }
            .onChange(of: unklar) { if unklar { gehe(.unklar, proxy) } }
            .onChange(of: zeigen) { if zeigen { gehe(.wechsel, proxy) } }
            .onChange(of: (blatt.material || beleg != nil) && materialOffen) {
                if materialOffen { gehe(.material, proxy) }
            }
        }
    }

    private func gehe(_ ort: Ort, _ proxy: ScrollViewProxy) {
        schreibt = false
        proxy.scrollTo(ort, anchor: .top)
        fokus = ort
    }

    @ViewBuilder private var auftrag: some View {
        Text(s.ziel).font(.headline)
        VStack(alignment: .leading, spacing: 8) {
            Label("So geht es", systemImage: "lightbulb").font(.headline)
            Text(s.wissen)
        }
        .padding(15).frame(maxWidth: .infinity, alignment: .leading)
        .background(.teal.opacity(0.10), in: RoundedRectangle(cornerRadius: 16))
        Text("Jetzt du").font(.title2.bold())
        Text(s.auftrag).font(.title3).accessibilityIdentifier("station-auftrag")
            .accessibilityLabel(Text(Reisekarte.sprechtext(s.auftrag, fach: .mathematik)))
        if s.code == "MA.2.C.2.d" { FaltbildView() }
        if blatt.tipps > 0 {
            VStack(alignment: .leading, spacing: 10) {
                Text("Hilfe \(blatt.tipps) von 3").font(.headline)
                ForEach(0..<blatt.tipps, id: \.self) { i in Text(hilfen[i]) }
            }
            .padding(14)
            .background(.background, in: RoundedRectangle(cornerRadius: 14))
            .accessibilityElement(children: .combine)
            .accessibilityFocused($fokus, equals: .hilfe).id(Ort.hilfe)
            .accessibilityIdentifier("station-hilfe-\(blatt.tipps)")
        }
        if blatt.tipps < 3 {
            Button(["Einen Tipp holen", "Ersten Schritt zeigen", "Mit einem Lösungsweg vergleichen"][blatt.tipps]) {
                senden(.hilfe(blatt.tipps + 1))
            }.accessibilityIdentifier("station-tipp")
        }
        Button("Neue Frage zum Thema") { senden(.zurFrage) }
            .buttonStyle(.borderedProminent).accessibilityIdentifier("station-weiter")
        Text("Deinen eigenen Weg besprichst du am besten mit jemandem. Chnobel prüft die nächste Frage.")
            .font(.callout)
    }

    @ViewBuilder private var frage: some View {
        Text(s.frage).font(.title2.bold()).accessibilityIdentifier("station-frage")
            .accessibilityLabel(Text(Reisekarte.sprechtext(s.frage, fach: .mathematik)))
        if blatt.auswahl {
            Text("Wähle eine Antwort").font(.headline).id(Ort.auswahl)
                .accessibilityFocused($fokus, equals: .auswahl)
            ForEach(blatt.antworten.indices, id: \.self) { i in
                Button { wahl = i } label: {
                    Label(blatt.antworten[i], systemImage: wahl == i ? "checkmark.circle.fill" : "circle")
                        .frame(minHeight: 44)
                }
                .accessibilityAddTraits(wahl == i ? .isSelected : [])
                .accessibilityLabel(Text(Reisekarte.sprechtext(blatt.antworten[i], fach: .mathematik)))
                .accessibilityIdentifier("station-wahl-\(i)")
            }
            Button("Wahl bestätigen") { if let wahl { senden(.abgeben(.wahl(wahl))) } }
                .disabled(wahl == nil).buttonStyle(.borderedProminent).accessibilityIdentifier("station-bestaetigen")
        } else {
            Text(s.zahlenfrage
                 ? "Schreibe nur die Zahl. Punkt und Komma trennen die Nachkommastellen."
                 : "Du kannst eine kurze Antwort versuchen. Ich erkenne nur einzelne Formulierungen.")
            TextField("Meine Antwort", text: $antwort, axis: .vertical)
                .textFieldStyle(.roundedBorder).focused($schreibt)
                .autocorrectionDisabled().textInputAutocapitalization(.never)
                .onChange(of: antwort) { unklar = false }
                .accessibilityIdentifier("station-eingabe")
            Button("Antwort prüfen") {
                schreibt = false
                if let e = s.lesen(antwort) { senden(.abgeben(e)) }
                else { unklar = true }
            }.disabled(antwort.isEmpty).buttonStyle(.borderedProminent)
                .accessibilityIdentifier("station-pruefen")
            if unklar {
                Text("Ich kann diese Eingabe nicht sicher vergleichen. Die Frage bleibt offen. Versuche es noch einmal oder wähle eine Antwort.")
                    .id(Ort.unklar).accessibilityFocused($fokus, equals: .unklar)
                    .accessibilityIdentifier("station-offen")
            }
            Button("Zwei Antworten zur Wahl") {
                schreibt = false
                senden(.auswahl)
            }.accessibilityIdentifier("station-optionen")
        }
        Button("Zurück zum Auftrag") { senden(.zurück) }.accessibilityIdentifier("station-zurueck")
    }

    @ViewBuilder private func rückmeldung(_ b: Stationsjournal.Beleg) -> some View {
        Text(s.frage).font(.headline)
        Label(b.ergebnis, systemImage: b.passt ? "checkmark.circle" : "magnifyingglass")
            .font(.title2.bold()).accessibilityIdentifier("station-ergebnis")
        Text(b.erklärung).accessibilityIdentifier("station-grund")
        DisclosureGroup("Den ursprünglichen Auftrag vergleichen") {
            Text(s.auftrag)
            Text(s.beispiel)
        }
        Divider()
        Text("In einer anderen Situation").font(.title2.bold())
        Text(s.wechsel)
        if zeigen {
            Text(s.pruefen).id(Ort.wechsel).accessibilityFocused($fokus, equals: .wechsel)
                .accessibilityIdentifier("station-kontrolle")
        } else {
            Button("Selbst vergleichen") { zeigen = true }.accessibilityIdentifier("station-vergleich")
        }
        if let nachbar {
            Button("Zum selben Thema · " + nachbar.titel) { öffnen(nachbar) }
                .buttonStyle(.borderedProminent).accessibilityIdentifier("station-nachbar")
        }
        Button("Bekannte Frage erneut üben") { öffnen(s) }.accessibilityIdentifier("station-erneut")
    }
}
