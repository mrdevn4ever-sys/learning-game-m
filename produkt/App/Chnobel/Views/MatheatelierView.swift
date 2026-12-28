import InputKit
import SwiftUI
import TaskEngine

@MainActor
struct MatheatelierView: View {
    let klasse: Int

    var body: some View {
        List {
            Section {
                Text("Wähle eine Reihe. Du kannst die Zahlen selbst eingeben, einen Tipp holen oder den Weg vergleichen. Das Übungsblatt bleibt bis zum Verlassen der Reihe geöffnet.")
            }
            ForEach(Array(Matheatelier.serien(klasse).enumerated()), id: \.offset) { index, reihe in
                if let erste = reihe.first {
                    NavigationLink {
                        Atelierserie(reihe: reihe)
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
        .navigationTitle("Matheatelier · \(klasse). Klasse")
    }
}

private struct Arbeitsstand {
    var antwort = ""
    var tipp = false
    var weg = false
    var hilfeBenutzt = false
    var schritt = false
    var prüfung: Matheatelier.Abgleich?
    var notiz = Lernnotiz()
}

@MainActor
private struct Atelierserie: View {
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

    init(reihe: [Matheatelier]) {
        self.reihe = reihe
        _blätter = State(initialValue: reihe.map { _ in Arbeitsstand() })
    }

    var body: some View {
        ScrollViewReader { scroll in
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    if reihe.indices.contains(position), blätter.indices.contains(position) {
                        let fall = reihe[position]
                        Text("Aufgabe \(position + 1) von \(reihe.count)")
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
                        Button("Zurück zur vorigen Aufgabe") { wechseln(-1) }
                            .disabled(position == 0).frame(minHeight: 44)
                        if position + 1 < reihe.count {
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
                stand.prüfung = aufgabe.abgleich(stand.antwort)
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
                if stand.schritt { sprung = "zwischen-frage" }
            }.frame(minHeight: 44).accessibilityIdentifier("atelier-zwischen")
            if stand.schritt {
                Zusatzfrage(schritt: aufgabe.hilfe.zwischen, art: "zwischen", ton: ton, sprung: $sprung) {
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
                Zusatzfrage(schritt: aufgabe.hilfe.weiter, art: "weiterdenken", ton: ton, sprung: $sprung, zurück: nil)
            }
            Text(aufgabe.vertiefung).font(.title3)
            ton.taste("Denkfrage hören", aufgabe.vertiefung, "atelier-denkfrage-ton")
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
                prüfung = schritt.prüfen(text)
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
            Text("Du übst hier für dich. Auf deinem Blatt bleibt die erste Aufgabe stehen.").font(.footnote)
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
