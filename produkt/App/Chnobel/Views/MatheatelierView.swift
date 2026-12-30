import InputKit
import SwiftUI
import TaskEngine

@MainActor
struct MatheatelierView: View {
    let klasse: Int
    @State private var wiederholen: Atelierplan.Ziel?
    @Environment(\.lektionszugang) private var zugang

    var body: some View {
        List {
            Section {
                Text("Wähle eine Reihe. Du kannst die Zahlen selbst eingeben, einen Tipp holen oder den Weg vergleichen. Das Übungsblatt bleibt bis zum Verlassen der Reihe geöffnet.")
            }
            if let zugang, zugang.klasse == klasse {
                Section("Üben mit Pause") {
                    Text("Nach dem Prüfen kannst du einen Vergleich im Reisebuch merken. Bei einem Tipp, einer geöffneten Lösung oder einer abweichenden Zahl kommt schon nach einem Tag eine ähnliche Aufgabe. Sonst sind es drei Tage, mit passendem Zusatz sieben.")
                    ForEach(0..<3, id: \.self) { thema in
                        if let b = zugang.atelier.blatt(zugang.kanton, klasse, thema) {
                            Ateliertermin(b: b, zugang: zugang) { wiederholen = $0 }
                        }
                    }
                }
            }
            ForEach(Array(Matheatelier.serien(klasse).enumerated()), id: \.offset) { index, reihe in
                if let erste = reihe.first {
                    NavigationLink {
                        Atelierserie(reihe: reihe, thema: index)
                    } label: {
                        VStack(alignment: .leading, spacing: 8) {
                            Text(erste.titel).font(.headline)
                            if let zusatz = erste.zusatzHinweis {
                                Text(zusatz).font(.callout).fixedSize(horizontal: false, vertical: true)
                            }
                            Text(erste.frage).fixedSize(horizontal: false, vertical: true)
                            Text("\(reihe.count) Aufgaben · \(erste.format.vorgabe)").foregroundStyle(.secondary)
                        }.padding(.vertical, 8)
                    }.accessibilityIdentifier("atelier-reihe-\(index)")
                }
            }
        }
        // Das Ziel bleibt auch dann auf dem Stapel, wenn das Sichern den
        // ursprünglichen Wiederholungsknopf durch ein neues Datum ersetzt.
        .navigationDestination(item: $wiederholen) { z in
            if let fall = z.fall, z.klasse == klasse, z.ort == zugang?.kanton {
                Atelierserie(reihe: [fall], thema: z.reihe, start: z)
            }
        }
        .navigationTitle("Matheatelier · \(klasse). Klasse")
    }
}

private struct Arbeitsstand {
    var spur: Ateliervergleich
    let beginn = Int64(Date().timeIntervalSince1970)
    var ziel: Atelierplan.Ziel?
    var antwort = ""
    var tipp = false
    var weg = false
    var hilfeBenutzt = false
    var schritt = false
    var prüfung: Matheatelier.Abgleich?
    var notiz = Lernnotiz()
    var zaun: Matheatelier.Bauprobe?
    var platten: Matheatelier.Bauprobe?
    var zaunnotiz = Lernnotiz()
    var plattennotiz = Lernnotiz()
}

@MainActor
struct Atelierserie: View {
    @Environment(\.lektionszugang) private var zugang
    let thema: Int
    let start: Atelierplan.Ziel?
    let reihe: [Matheatelier]
    @State private var position = 0
    @State private var blätter: [Arbeitsstand]
    @State private var ton = Vorleseauftrag()
    @State private var stimme: String?
    @State private var fehlt = false
    @State private var geprüft = false
    @State private var sprung: String?
    @State private var lauf: UUID?

    private var lesen: Atelierlesen {
        Atelierlesen(stimme: stimme, vorlesen: { text, id in
            guard phase == .active, !ton.bearbeitet(text, stimmenID: id) else { return }
            fehlt = false
            lauf = UUID()
            ton.sprich(text, stimmenID: id) { lauf = nil; fehlt = true }
        }, stoppen: stoppen)
    }

    private func stoppen() {
        lauf = nil
        fehlt = false
        ton.stoppe()
    }
    @Environment(\.scenePhase) private var phase
    @AccessibilityFocusState private var beginn: Bool

    init(reihe: [Matheatelier], thema: Int, start: Atelierplan.Ziel? = nil) {
        self.reihe = reihe
        self.thema = thema
        self.start = start
        _blätter = State(initialValue: reihe.map {
            Arbeitsstand(spur: Ateliervergleich($0), zaun: $0.bauprobe(platten: false),
                         platten: $0.bauprobe(platten: true))
        })
    }

    var body: some View {
        ScrollViewReader { scroll in
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    if reihe.indices.contains(position), blätter.indices.contains(position) {
                        let fall = reihe[position]
                        Text(start == nil ? "Aufgabe \(position + 1) von \(reihe.count)" : "Nach der Pause · eine neue Zahlenfrage")
                            .font(.headline).accessibilityAddTraits(.isHeader)
                            .accessibilityFocused($beginn).id("anfang")
                        ProgressView(value: Double(position + 1), total: Double(reihe.count))
                        if let zusatz = fall.zusatzHinweis {
                            Text(zusatz).font(.callout).fixedSize(horizontal: false, vertical: true)
                        }
                        Text(fall.frage).font(.title2.bold()).fixedSize(horizontal: false, vertical: true)
                            .accessibilityIdentifier("atelier-frage")
                        lesen.taste("Aufgabe hören", fall.frage, "atelier-frage-ton")
                        if geprüft && stimme == nil { Text("Keine deutsche Stimme verfügbar. Du kannst mitlesen.") }
                        Atelierskizze(bild: fall.bild)
                        if let motiv = fall.hilfe.bild { Anfangsbild(motiv: motiv) }
                        Atelierantwort(aufgabe: fall, stand: $blätter[position], ton: lesen, sprung: $sprung).id(fall.id)
                        if let zugang, let ziel = blätter[position].ziel {
                            Ateliermerken(stand: blätter[position], ziel: ziel, zugang: zugang, ton: lesen)
                        }
                        if start == nil {
                            Button("Zurück zur vorigen Aufgabe") { wechseln(-1) }
                                .disabled(position == 0).frame(minHeight: 44)
                        }
                        if start != nil {
                            Text("Hier endet dein Übungsblatt. Du kannst es schliessen oder deine Antwort nochmals prüfen.")
                        } else if position + 1 < reihe.count {
                            Button("Nächste Aufgabe") { wechseln(1) }.buttonStyle(.borderedProminent)
                                .frame(minHeight: 44).accessibilityIdentifier("atelier-weiter")
                        } else {
                            rückblick
                        }
                    }
                }.frame(maxWidth: 660, alignment: .leading).padding(18).frame(maxWidth: .infinity)
            }
            .onChange(of: sprung) {
                guard let ziel = sprung else { return }
                sprung = nil
                if phase == .active { scroll.scrollTo(ziel, anchor: .center) }
            }
            .onChange(of: position) {
                scroll.scrollTo("anfang", anchor: .top)
                beginn = true
            }
        }
        .navigationTitle(reihe.first?.titel ?? "Matheatelier")
        .navigationBarTitleDisplayMode(.inline)
        .background(Color(uiColor: .systemGroupedBackground))
        .safeAreaInset(edge: .bottom) {
            if lauf != nil {
                Button("Ton stoppen", action: stoppen)
                    .frame(maxWidth: .infinity, minHeight: 48).background(.regularMaterial)
                    .accessibilityIdentifier("atelier-ton-stopp")
            } else if fehlt {
                Tonhinweis().padding(8).background(.regularMaterial)
            }
        }
        .onAppear {
            guard let zugang else { return }
            for i in reihe.indices where blätter[i].ziel == nil {
                let z = start ?? zugang.atelier.ziel(zugang.kanton, zugang.klasse, thema, i)
                if z?.fall?.id == reihe[i].id { blätter[i].ziel = z }
            }
        }
        .task(id: lauf) {
            guard let id = lauf else { return }
            await ton.bisTonende()
            if !Task.isCancelled, lauf == id { lauf = nil }
        }
        .task {
            let id = await ton.stimme(für: ["de-CH", "de-DE"])
            if !Task.isCancelled { stimme = id; geprüft = true }
        }
        .onChange(of: phase) { if phase != .active { stoppen() } }
        .onDisappear { stoppen() }
        .privacySensitive()
    }

    private func wechseln(_ delta: Int) {
        guard phase == .active, reihe.indices.contains(position + delta) else { return }
        stoppen()
        sprung = nil
        blätter[position].schritt = false
        position += delta
    }

    private var rückblick: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Dein Blatt").font(.title2.bold())
            Text("Du kannst jede Aufgabe nochmals öffnen. Ein passender Wert sagt nur etwas über das Zahlenfeld aus.")
            ForEach(blätter.indices, id: \.self) { i in
                let blatt = blätter[i]
                let stand = blatt.prüfung == .passt ? "Wert passt" : (blatt.prüfung == .prüfen ? "Noch einmal prüfen" : "Offen")
                Button {
                    wechseln(i - position)
                } label: {
                    Text("\(i + 1) · " + stand + (blatt.hilfeBenutzt ? " · Hilfe geöffnet" : ""))
                        .frame(minHeight: 44)
                }
            }
        }
    }
}


@MainActor
private struct Ateliertermin: View {
    let b: Atelierplan.Blatt
    let zugang: Lektionszugang
    let öffnen: (Atelierplan.Ziel) -> Void
    @Environment(\.scenePhase) private var phase

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(b.bericht).fixedSize(horizontal: false, vertical: true)
            TimelineView(.periodic(from: .now, by: 60)) { uhr in
                let jetzt = Int64(uhr.date.timeIntervalSince1970)
                if !zugang.bereit {
                    Text("Änderung nicht bestätigt. Schliesse das Blatt und prüfe die Lernreise.")
                } else if !zugang.atelier.uhrStimmt(b.ziel, jetzt: jetzt) {
                    Text("Die Gerätezeit ist unklar. Du kannst frei üben oder den Termin entfernen.")
                } else if jetzt >= b.ab, b.nächstes.fall != nil {
                    Button {
                        let zeit = Int64(Date().timeIntervalSince1970)
                        guard phase == .active, zugang.bereit, !zugang.beschäftigt,
                              zugang.atelier.fällig(b.ziel.ort, b.ziel.klasse, jetzt: zeit).contains(b) else { return }
                        öffnen(b.nächstes)
                    } label: {
                        Label("Mit anderen Zahlen wiederholen", systemImage: "arrow.clockwise")
                            .frame(minHeight: 44)
                    }.buttonStyle(.borderless).disabled(zugang.beschäftigt)
                        .accessibilityIdentifier("atelier-wiederholen-\(b.ziel.reihe)")
                } else {
                    Text("Wieder ab " + Date(timeIntervalSince1970: Double(b.ab)).formatted(date: .abbreviated, time: .standard) + " laut Geräteuhr.")
                        .accessibilityIdentifier("atelier-termin-\(b.ziel.reihe)")
                }
            }
            Button("Termin entfernen") {
                guard phase == .active, !zugang.beschäftigt, zugang.bereit else { return }
                zugang.speichern(.atelierV1(b.nächstes, .entfernen))
            }.buttonStyle(.borderless).frame(minHeight: 44)
                .disabled(zugang.beschäftigt || !zugang.bereit)
                .accessibilityIdentifier("atelier-entfernen-\(b.ziel.reihe)")
            Text("Das gemerkte Blatt bleibt im Reisebuch.").font(.footnote)
        }
    }
}

@MainActor
private struct Ateliermerken: View {
    let stand: Arbeitsstand
    let ziel: Atelierplan.Ziel
    let zugang: Lektionszugang
    let ton: Atelierlesen
    @Environment(\.scenePhase) private var phase

    var body: some View {
        let plan = zugang.atelier
        let alt = plan.blatt(ziel.ort, ziel.klasse, ziel.reihe)
        let spur = stand.spur
        let jetzt = Int64(Date().timeIntervalSince1970)
        VStack(alignment: .leading, spacing: 10) {
            if !zugang.bereit {
                Text("Das Speichern wurde nicht bestätigt. Prüfe das Reisebuch nach dem Schliessen.")
            } else if let alt, alt.ziel == ziel {
                Text("Für die nächste Übung gemerkt.").font(.headline).accessibilityIdentifier("atelier-gemerkt")
                Text(alt.spur.text)
                Text("Weitere Versuche auf diesem Blatt sind frei. Den Termin findest du im Matheatelier.")
            } else if stand.prüfung == .passt || stand.prüfung == .prüfen {
                Text(spur.anstoss).fixedSize(horizontal: false, vertical: true)
                ton.taste("Vorschlag hören", spur.anstoss, "atelier-vorschlag-ton")
                if !plan.uhrStimmt(ziel, jetzt: jetzt) {
                    Text("Die Gerätezeit ist unklar. Du kannst hier frei weiterüben.")
                } else if plan.möglich(ziel, spur, beginn: stand.beginn, jetzt: jetzt) {
                    let abstand = spur.tage == 1 ? "in einem Tag" : "in \(spur.tage) Tagen"
                    let text = spur.text + " Eine ähnliche Aufgabe kommt " + abstand + " zu «Heute wiederholen»."
                    Text(text).font(.callout).fixedSize(horizontal: false, vertical: true)
                    ton.taste("Vergleich und Termin hören", text, "atelier-termin-ton")
                    Button("Für die nächste Übung merken") {
                        let zeit = Int64(Date().timeIntervalSince1970)
                        guard phase == .active, zugang.bereit, !zugang.beschäftigt,
                              plan.möglich(ziel, spur, beginn: stand.beginn, jetzt: zeit) else { return }
                        ton.stoppen()
                        zugang.speichern(.atelierV1(ziel, .merken(spur, beginn: stand.beginn)))
                    }.buttonStyle(.borderedProminent).frame(minHeight: 44).disabled(zugang.beschäftigt)
                        .accessibilityIdentifier("atelier-merken")
                    Text("Nur dieser Vergleich und dein Termin kommen ins Reisebuch. Deine Zahlen, Notizen und Bilder bleiben auf dem Übungsblatt.").font(.footnote)
                } else if alt != nil {
                    Text("Für diese Reihe gibt es schon einen Termin im Matheatelier. Hier kannst du frei üben.")
                }
            }
        }.fixedSize(horizontal: false, vertical: true)
    }
}

@MainActor
private struct Atelierlesen {
    let stimme: String?
    let vorlesen: (String, String) -> Void
    let stoppen: () -> Void

    @ViewBuilder func taste(_ titel: String, _ text: String, _ id: String) -> some View {
        if let stimme {
            Button { vorlesen(Lernansage.rechnung(text), stimme) } label: {
                Label(titel, systemImage: "speaker.wave.2")
                    .multilineTextAlignment(.leading).frame(minHeight: 44)
            }.accessibilityIdentifier(id)
        }
    }
}

private extension Matheatelier.Format {
    var schreibart: Stellenblatt.Art {
        switch self {
        case .uhrzeit: .uhr
        case .hundertstel("Franken"): .geld
        case .hundertstel: .mass
        case .zahl: .ganz
        }
    }

    var platz: String {
        switch self {
        case .uhrzeit: "Zum Beispiel 14:08"
        case .hundertstel: "Zum Beispiel 2,05"
        case .zahl: "Ganze Zahl"
        }
    }
}

@MainActor
private struct Atelierantwort: View {
    let aufgabe: Matheatelier
    @Binding var stand: Arbeitsstand
    let ton: Atelierlesen
    @Binding var sprung: String?
    @Environment(\.scenePhase) private var phase
    @FocusState private var schreiben: Bool
    @State private var werkstatt: Bool?
    @AccessibilityFocusState private var ergebnis: Bool

    private var wert: Binding<String> {
        Binding(get: { stand.antwort }, set: { text in
            guard phase == .active, stand.antwort != text else { return }
            ton.stoppen()
            stand.antwort = String(text.prefix(65))
            stand.prüfung = nil
            stand.schritt = false
            stand.weg = false
            ergebnis = false
        })
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Deine Antwort · " + aufgabe.format.vorgabe).font(.headline)
            TextField(aufgabe.format.platz, text: wert)
                .keyboardType(.default).textInputAutocapitalization(.never)
                .autocorrectionDisabled().textFieldStyle(.roundedBorder).focused($schreiben)
                .writingToolsBehavior(.disabled).privacySensitive()
                .submitLabel(.done).onSubmit { schreiben = false }
                .accessibilityLabel(aufgabe.format.vorgabe)
                .accessibilityIdentifier("atelier-antwort").id("atelier-antwort")
            WertblattTaste(art: aufgabe.format.schreibart, titel: aufgabe.format.vorgabe,
                           kennung: "atelier-blatt", wert: wert) {
                schreiben = false
                ton.stoppen()
            }
            Button("Eingabe prüfen") {
                guard phase == .active else { return }
                ton.stoppen()
                schreiben = false
                let vergleich = aufgabe.abgleich(stand.antwort)
                stand.prüfung = vergleich
                stand.spur.vergleichen(.frage, vergleich)
                if stand.prüfung == .prüfen { stand.hilfeBenutzt = true }
                ergebnis = true
                sprung = "atelier-rückmeldung"
            }.frame(minHeight: 44).buttonStyle(.borderedProminent)
                .accessibilityIdentifier("atelier-prüfen")
            if let prüfung = stand.prüfung {
                rückmeldung(prüfung)
            }
            Lernentwurf(notiz: $stand.notiz)
            Button(stand.tipp ? "Tipp zudecken" : "Tipp öffnen") {
                ton.stoppen()
                schreiben = false
                stand.tipp.toggle()
                if stand.tipp { stand.spur.öffnen(.tipp) }
                stand.hilfeBenutzt = true
            }.frame(minHeight: 44).accessibilityIdentifier("atelier-tipp-schalter")
            if stand.tipp {
                Text(aufgabe.tipp).fixedSize(horizontal: false, vertical: true)
                ton.taste("Tipp hören", aufgabe.tipp, "atelier-tipp-ton")
            }
            Button(stand.weg ? "Rechenweg zudecken" : "Rechenweg vergleichen") {
                ton.stoppen()
                schreiben = false
                stand.weg.toggle()
                if stand.weg { stand.spur.öffnen(.weg) }
                stand.hilfeBenutzt = true
            }.frame(minHeight: 44).buttonStyle(.bordered)
            if stand.weg {
                Text(aufgabe.weg).font(.title3).fixedSize(horizontal: false, vertical: true)
                    .accessibilityIdentifier("atelier-weg")
                ton.taste("Rechenweg hören", aufgabe.weg, "atelier-weg-ton")
            }
        }
        .padding(14).background(.background, in: RoundedRectangle(cornerRadius: 16))
        .onChange(of: phase) { if phase != .active { schreiben = false } }
    }

    @ViewBuilder private func rückmeldung(_ prüfung: Matheatelier.Abgleich) -> some View {
        let meldung = antwort(prüfung)
        let spur = aufgabe.denkanstoss(stand.antwort)
        Text(meldung).font(.headline).fixedSize(horizontal: false, vertical: true)
            .accessibilityFocused($ergebnis).accessibilityIdentifier("atelier-rückmeldung").id("atelier-rückmeldung")
        if let spur {
            Label(spur, systemImage: "lightbulb").fixedSize(horizontal: false, vertical: true)
                .accessibilityIdentifier("atelier-spur")
        }
        ton.taste("Rückmeldung hören", meldung + " " + (spur ?? ""), "atelier-antwort-ton")
        if prüfung == .prüfen {
            Button(stand.schritt ? "Zwischenschritt schliessen" : "Einen Schritt probieren") {
                ton.stoppen()
                stand.schritt.toggle()
                if stand.schritt { stand.spur.öffnen(.zwischenschritt); sprung = "zwischen-frage" }
            }.frame(minHeight: 44).accessibilityIdentifier("atelier-zwischen")
            if stand.schritt {
                Zusatzfrage(schritt: aufgabe.hilfe.zwischen, art: "zwischen", ton: ton, sprung: $sprung, spur: $stand.spur) {
                    ton.stoppen()
                    stand.schritt = false
                    sprung = "atelier-antwort"
                    schreiben = true
                }
            }
        } else if prüfung == .passt {
            Button(stand.schritt ? "Zusatzaufgabe schliessen" : "Das kann ich auch anders") {
                ton.stoppen()
                stand.schritt.toggle()
                if stand.schritt { sprung = "weiterdenken-frage" }
            }.buttonStyle(.bordered).frame(minHeight: 44).accessibilityIdentifier("atelier-transfer")
            if stand.schritt {
                Zusatzfrage(schritt: aufgabe.hilfe.weiter, art: "weiterdenken", ton: ton, sprung: $sprung, spur: $stand.spur, zurück: nil)
            }
            Text(aufgabe.vertiefung).font(.title3)
            ton.taste("Denkfrage hören", aufgabe.vertiefung, "atelier-denkfrage-ton")
            if let zaun = Binding<Matheatelier.Bauprobe>($stand.zaun),
               let platten = Binding<Matheatelier.Bauprobe>($stand.platten) {
                Paarwerkstatt(probe: zaun, auswahl: $werkstatt, notiz: $stand.zaunnotiz, ton: ton, sprung: $sprung)
                Paarwerkstatt(probe: platten, auswahl: $werkstatt, notiz: $stand.plattennotiz, ton: ton, sprung: $sprung)
            }
        }
    }

    private func antwort(_ prüfung: Matheatelier.Abgleich) -> String {
        switch prüfung {
        case .leer: "Trage zuerst deine Antwort ein."
        case .format: "Prüfe Schreibweise und Einheit."
        case .prüfen: "Der Wert passt noch nicht."
        case .passt: "Der Wert passt. Wie hast du ihn gefunden?"
        }
    }
}

@MainActor
private struct Zusatzfrage: View {
    let schritt: Atelierhilfe.Schritt
    let art: String
    let ton: Atelierlesen
    @Binding var sprung: String?
    @Binding var spur: Ateliervergleich
    let zurück: (() -> Void)?
    @Environment(\.scenePhase) private var phase
    @State private var text = ""
    @State private var prüfung: Matheatelier.Abgleich?
    @State private var weg = false
    @FocusState private var schreibt: Bool
    @AccessibilityFocusState private var fokus: String?

    private var wert: Binding<String> {
        Binding(get: { text }, set: { neu in
            guard phase == .active, neu != text else { return }
            ton.stoppen()
            text = String(neu.prefix(65))
            prüfung = nil
            weg = false
        })
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(zurück == nil ? "Zusatzaufgabe" : "Ein Schritt").font(.headline)
            Text(schritt.frage).font(.title3.bold()).id(art + "-frage")
                .accessibilityFocused($fokus, equals: "frage").accessibilityIdentifier(art + "-frage")
            ton.taste("Frage hören", schritt.frage, art + "-ton")
            Text(schritt.format.vorgabe).font(.headline)
            TextField(schritt.format.platz, text: wert)
                .textFieldStyle(.roundedBorder).autocorrectionDisabled().textInputAutocapitalization(.never)
                .writingToolsBehavior(.disabled).privacySensitive().focused($schreibt)
                .accessibilityLabel(schritt.format.vorgabe).accessibilityIdentifier(art + "-wert")
                .submitLabel(.done).onSubmit { schreibt = false }
            WertblattTaste(art: schritt.format.schreibart, titel: schritt.format.vorgabe,
                           kennung: art + "-blatt", wert: wert) {
                schreibt = false
                ton.stoppen()
            }
            Button("Diese Zahl prüfen") {
                guard phase == .active else { return }
                ton.stoppen()
                schreibt = false
                let ergebnis = schritt.prüfen(text)
                prüfung = ergebnis
                spur.vergleichen(zurück == nil ? .zusatz : .zwischen, ergebnis)
                sprung = art + "-antwort"
                fokus = "antwort"
            }.buttonStyle(.borderedProminent).frame(minHeight: 44).accessibilityIdentifier(art + "-prüfen")
            if let prüfung {
                let meldung = antwort(prüfung)
                Text(meldung).font(.headline).id(art + "-antwort").accessibilityIdentifier(art + "-antwort")
                    .accessibilityFocused($fokus, equals: "antwort")
                ton.taste("Hinweis hören", meldung, art + "-antwort-ton")
                if prüfung == .prüfen || prüfung == .passt {
                    Button(weg ? "Erklärung zudecken" : "Erklärung anschauen") {
                        ton.stoppen()
                        weg.toggle()
                        if weg && zurück == nil { spur.öffnen(.zusatzweg) }
                        if weg { sprung = art + "-weg"; fokus = "weg" }
                    }.frame(minHeight: 44).accessibilityIdentifier(art + "-anzeigen")
                    if weg {
                        Text(schritt.weg).id(art + "-weg").accessibilityIdentifier(art + "-weg")
                            .accessibilityFocused($fokus, equals: "weg")
                        ton.taste("Erklärung hören", schritt.weg, art + "-weg-ton")
                    }
                }
            }
            if let zurück {
                Button("Zur ersten Frage", action: zurück).frame(minHeight: 44)
                    .accessibilityIdentifier("zwischen-zurueck")
            }
            Text("Wenn du zurückgehst, bleibt die erste Aufgabe auf dem Blatt.").font(.footnote)
        }
        .padding(14).background(Color.indigo.opacity(0.08), in: RoundedRectangle(cornerRadius: 16))
        .onAppear { fokus = "frage" }
        .onChange(of: phase) { if phase != .active { schreibt = false } }
    }

    private func antwort(_ prüfung: Matheatelier.Abgleich) -> String {
        switch prüfung {
        case .leer: "Hier fehlt noch deine Zahl."
        case .format: schritt.format.schreibhilfe
        case .prüfen: "Schau noch einmal hin. " + schritt.tipp
        case .passt: zurück == nil ? "Das passt auch bei der neuen Aufgabe." : "Der Schritt passt. Probiere jetzt die erste Frage nochmals."
        }
    }
}

private struct Atelierskizze: View {
    let bild: Matheatelier.Darstellung
    @ViewBuilder var body: some View {
        switch bild {
        case .ohne: EmptyView()
        case .kette(let a, let b):
            VStack(alignment: .leading, spacing: 8) {
                figur("person.fill", a)
                figur("chair.fill", b)
            }.accessibilityHidden(true)
        case .rechteck(let a, let b):
            VStack(spacing: 0) {
                ForEach(0..<b, id: \.self) { _ in
                    HStack(spacing: 0) {
                        ForEach(0..<a, id: \.self) { _ in
                            Rectangle().fill(Color.accentColor.opacity(0.12))
                                .overlay(Rectangle().stroke(.primary, lineWidth: 1)).frame(width: 22, height: 22)
                        }
                    }
                }
            }.accessibilityHidden(true)
        case .wahl(let anzahl):
            VStack(alignment: .leading, spacing: 6) {
                ForEach(anzahl.indices, id: \.self) { i in
                    Text(["Rot", "Blau", "Gelb"][i]).font(.headline)
                    figur(["circle.fill", "diamond.fill", "triangle.fill"][i], anzahl[i])
                }
            }.accessibilityHidden(true)
        }
    }
    private func figur(_ icon: String, _ anzahl: Int) -> some View {
        HStack(spacing: 4) {
            ForEach(0..<anzahl, id: \.self) { _ in
                Image(systemName: icon).resizable().scaledToFit().frame(width: 18, height: 20)
            }
        }
    }
}

/// Die Skizzen zeigen den Ausgangspunkt. Der verdeckte Teil und das
/// Ergebnis bleiben verborgen. Symbole und Umrisse ergänzen die Farbe.
@MainActor
private struct Anfangsbild: View {
    let motiv: Atelierhilfe.Skizze

    @ViewBuilder var body: some View {
        switch motiv {
        case .sprünge(let a):
            HStack(spacing: 5) {
                ForEach(0..<3, id: \.self) { i in
                    Text(String(a + i * 2)).font(.headline).minimumScaleFactor(0.75)
                    Image(systemName: "arrow.right").foregroundStyle(Color.accentColor)
                }
                Text("?").font(.headline)
            }.accessibilityElement(children: .ignore)
                .accessibilityLabel("Zweiersprünge von \(a) über \(a + 2) zu \(a + 4). Eine Landung fehlt.")
        case .tuch(let n):
            VStack(alignment: .leading) {
                Text("Zusammen \(n)").font(.headline)
                HStack {
                    ForEach(0..<3, id: \.self) { _ in Image(systemName: "circle.fill") }
                    Text("?").font(.title2.bold()).frame(width: 84, height: 48)
                        .background(Color.indigo.opacity(0.16), in: RoundedRectangle(cornerRadius: 8))
                }
            }.accessibilityElement(children: .ignore)
                .accessibilityLabel("Insgesamt \(n) Steine. Drei sichtbar, der Rest unter dem Tuch.")
        case .bündel(let z, let e):
            VStack(alignment: .leading, spacing: 8) {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 44))], alignment: .leading) {
                    ForEach(0..<z, id: \.self) { _ in
                        VStack(spacing: 3) {
                            Image(systemName: "bag").font(.body)
                            ForEach(0..<2, id: \.self) { _ in
                                HStack(spacing: 2) {
                                    ForEach(0..<5, id: \.self) { _ in Circle().frame(width: 5, height: 5) }
                                }
                            }
                        }.padding(4).background(Color.indigo.opacity(0.1), in: RoundedRectangle(cornerRadius: 6))
                    }
                }
                HStack(spacing: 6) {
                    ForEach(0..<e, id: \.self) { _ in Circle().frame(width: 10, height: 10) }
                }
            }.accessibilityElement(children: .ignore)
                .accessibilityLabel("\(z) Säckchen mit je zwei Reihen zu fünf Perlen. Daneben \(e) einzelne Perlen.")
        case .massstab(let a, let b):
            VStack(alignment: .leading, spacing: 6) {
                GeometryReader { fläche in
                    let teil = max(0, fläche.size.width - 24) / CGFloat(a + b)
                    ZStack(alignment: .topLeading) {
                        Rectangle().fill(Color.accentColor).frame(width: CGFloat(b) * teil, height: 9)
                            .offset(x: 12 + CGFloat(a) * teil)
                        ForEach(0...(a + b), id: \.self) { i in
                            Rectangle().frame(width: i == a || i == a + b ? 3 : 1, height: i == 0 || i >= a ? 20 : 10)
                                .offset(x: 12 + CGFloat(i) * teil, y: 12)
                        }
                    }.frame(maxWidth: .infinity, alignment: .leading)
                }.frame(height: 36)
                Text("Start bei \(a) cm · Ende bei \(a + b) cm")
            }.accessibilityElement(children: .ignore)
                .accessibilityLabel("Ein Strich pro Zentimeter. Von null bis \(a) liegt kein Band. Das Band reicht von \(a) bis \(a + b).")
        case .achse(let n):
            HStack(spacing: 8) {
                HStack(spacing: 3) {
                    ForEach(0..<n, id: \.self) { _ in Circle().frame(width: 9, height: 9) }
                }.frame(maxWidth: .infinity, alignment: .trailing)
                ZStack {
                    Rectangle().frame(width: 2, height: 54)
                    Circle().frame(width: 11, height: 11)
                }
                Text("?").font(.headline).frame(maxWidth: .infinity, alignment: .leading)
            }.accessibilityElement(children: .ignore)
                .accessibilityLabel("\(n) Punkte links und ein Punkt genau auf der Spiegelachse. Rechts fehlt noch das Spiegelbild.")
        }
    }
}

@MainActor
private struct Paarwerkstatt: View {
    @Binding var probe: Matheatelier.Bauprobe
    @Binding var auswahl: Bool?
    @Binding var notiz: Lernnotiz
    let ton: Atelierlesen
    @Binding var sprung: String?
    @Environment(\.scenePhase) private var phase
    private var offen: Bool { auswahl == probe.platten }
    @State private var stufe = 0
    @State private var erklären = false
    @AccessibilityFocusState private var fokus: String?

    private var id: String { probe.platten ? "atelier-platten" : "atelier-zaun" }
    private var titel: String { probe.platten ? "Gleiche Fläche · zwei Plätze" : "Gleicher Rand · zwei Gärten" }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Button {
                guard phase == .active else { return }
                ton.stoppen()
                let öffnen = !offen
                auswahl = öffnen ? probe.platten : nil
                if öffnen { sprung = id + "-auftrag" }
            } label: {
                Label(titel, systemImage: offen ? "chevron.up" : "chevron.down")
                    .multilineTextAlignment(.leading).frame(minHeight: 44)
            }.accessibilityIdentifier(id).accessibilityValue(offen ? "Geöffnet" : "Geschlossen")
            if offen {
                Text(probe.auftrag).font(.headline).id(id + "-auftrag")
                ton.taste("Behauptung hören", probe.auftrag, id + "-ton")
                form("A", $probe.paar.a)
                form("B", $probe.paar.b)
                vergleich
                hilfe
            }
        }
        .padding(12).background(Color.teal.opacity(0.08), in: RoundedRectangle(cornerRadius: 12))
        .fixedSize(horizontal: false, vertical: true)
    }

    private func form(_ name: String, _ beet: Binding<Gartenvergleich.Beet>) -> some View {
        let seiten = beet.wrappedValue
        return VStack(alignment: .leading, spacing: 6) {
            Text("Rechteck " + name).font(.headline)
            Atelierskizze(bild: .rechteck(seiten.breite, seiten.höhe))
            seite(name, beet, quer: true)
            seite(name, beet, quer: false)
        }
    }

    private func seite(_ name: String, _ beet: Binding<Gartenvergleich.Beet>, quer: Bool) -> some View {
        let art = quer ? "Breite" : "Höhe"
        let wert = Binding<Int>(get: {
            quer ? beet.wrappedValue.breite : beet.wrappedValue.höhe
        }, set: { länge in
            guard phase == .active else { return }
            var b = beet.wrappedValue
            let x = quer ? länge : b.breite, y = quer ? b.höhe : länge
            guard b.setzen(x, y) else { return }
            ton.stoppen()
            erklären = false
            beet.wrappedValue = b
        })
        return Stepper("\(art) von \(name) · \(wert.wrappedValue) m", value: wert, in: 1...10)
            .frame(minHeight: 44).accessibilityLabel(art + " von " + name)
            .accessibilityValue("\(wert.wrappedValue) Meter").accessibilityIdentifier(id + "-" + name + "-" + art)
    }

    @ViewBuilder private var vergleich: some View {
        Button("Meine Rechtecke prüfen") {
            guard phase == .active else { return }
            ton.stoppen()
            probe.vergleichen()
            sprung = id + "-befund"
            fokus = id + "-befund"
        }.frame(minHeight: 44).buttonStyle(.borderedProminent).accessibilityIdentifier(id + "-prüfen")
        if let text = probe.rückmeldung {
            let a = "A · " + probe.paar.a.rechnung
            let b = "B · " + probe.paar.b.rechnung
            Text(text).font(.headline).id(id + "-befund").accessibilityIdentifier(id + "-befund")
                .accessibilityFocused($fokus, equals: id + "-befund")
            Text(a)
            Text(b)
            ton.taste("Vergleich hören", text + " " + a + " " + b, id + "-vergleich-ton")
            if let weg = probe.begründung {
                Text("Erzähle oder zeichne deinen Grund. Nur die Rechtecke werden verglichen. Dein Entwurf bleibt auf diesem Blatt.").font(.callout)
                Lernentwurf(notiz: $notiz, mitSchreibknopf: false, wahlaufgabe: true)
                Button(erklären ? "Erklärung zudecken" : "Mit einer Erklärung vergleichen") {
                    ton.stoppen()
                    erklären.toggle()
                    if erklären { sprung = id + "-weg" }
                }.frame(minHeight: 44).accessibilityIdentifier(id + "-erklären")
                if erklären {
                    Text(weg).id(id + "-weg").accessibilityIdentifier(id + "-weg")
                    ton.taste("Erklärung hören", weg, id + "-weg-ton")
                }
            }
        }
    }

    @ViewBuilder private var hilfe: some View {
        let tipps = probe.tipps
        if stufe > 0 {
            ForEach(0..<min(stufe, tipps.count), id: \.self) { i in
                Text(tipps[i])
                ton.taste("Tipp \(i + 1) hören", tipps[i], id + "-tipp-\(i)-ton")
            }
        }
        Button(stufe == tipps.count ? "Tipps zudecken" : (stufe == 2 ? "Anderes Beispiel zeigen" : "Tipp \(stufe + 1) öffnen")) {
            ton.stoppen()
            stufe = stufe < tipps.count ? stufe + 1 : 0
        }.frame(minHeight: 44).accessibilityIdentifier(id + "-hilfe")
    }
}
