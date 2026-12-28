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
                        if let stimme {
                            Button {
                                guard phase == .active else { return }
                                fehlt = false
                                ton.sprich(fall.frage, stimmenID: stimme) { fehlt = true }
                            } label: { Label("Aufgabe hören", systemImage: "speaker.wave.2") }
                            .frame(minHeight: 44)
                            if fehlt { Tonhinweis() }
                        }
                        Atelierskizze(bild: fall.bild)
                        Atelierantwort(aufgabe: fall, stand: $blätter[position], stoppen: { ton.stoppe() }).id(fall.id)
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
            .onChange(of: position) {
                scroll.scrollTo("anfang", anchor: .top)
                beginn = true
            }
        }
        .navigationTitle(reihe.first?.titel ?? "Matheatelier")
        .navigationBarTitleDisplayMode(.inline)
        .background(Color(uiColor: .systemGroupedBackground))
        .task {
            let id = await ton.stimme(für: ["de-CH", "de-DE"])
            if !Task.isCancelled { stimme = id }
        }
        .onChange(of: phase) { if phase != .active { ton.stoppe() } }
        .onDisappear { ton.stoppe() }
        .privacySensitive()
    }

    private func wechseln(_ delta: Int) {
        guard reihe.indices.contains(position + delta) else { return }
        ton.stoppe()
        fehlt = false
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

private struct Atelierantwort: View {
    let aufgabe: Matheatelier
    @Binding var stand: Arbeitsstand
    let stoppen: () -> Void

    private var schreibart: Stellenblatt.Art {
        switch aufgabe.format {
        case .uhrzeit: .uhr
        case .hundertstel("Franken"): .geld
        case .hundertstel: .mass
        case .zahl: .ganz
        }
    }
    @FocusState private var schreiben: Bool
    @AccessibilityFocusState private var ergebnis: Bool

    private var platz: String {
        switch aufgabe.format {
        case .uhrzeit: "Zum Beispiel 14:08"
        case .hundertstel: "Zum Beispiel 2,05"
        case .zahl: "Ganze Zahl"
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Deine Antwort · " + aufgabe.format.vorgabe).font(.headline)
            TextField(platz, text: Binding(get: { stand.antwort }, set: {
                stand.antwort = String($0.prefix(65))
                stand.prüfung = nil
            }))
            .keyboardType(.default).textInputAutocapitalization(.never)
            .autocorrectionDisabled().textFieldStyle(.roundedBorder).focused($schreiben)
            .accessibilityLabel(aufgabe.format.vorgabe)
            .accessibilityIdentifier("atelier-antwort")
            WertblattTaste(art: schreibart, titel: aufgabe.format.vorgabe, kennung: "atelier-blatt",
                           wert: Binding(get: { stand.antwort }, set: { wert in
                               stand.antwort = wert
                               stand.prüfung = nil
                           })) {
                schreiben = false
                stoppen()
            }
            Button("Eingabe prüfen") {
                schreiben = false
                stand.prüfung = aufgabe.abgleich(stand.antwort)
                ergebnis = true
            }.frame(minHeight: 44).buttonStyle(.borderedProminent)
                .accessibilityIdentifier("atelier-prüfen")
            if let prüfung = stand.prüfung {
                Text(antwort(prüfung)).font(.headline).fixedSize(horizontal: false, vertical: true)
                    .accessibilityFocused($ergebnis).accessibilityIdentifier("atelier-rückmeldung")
                if prüfung == .passt {
                    Text(aufgabe.vertiefung).font(.title3)
                }
            }
            Lernentwurf(notiz: $stand.notiz)
            Button(stand.tipp ? "Tipp zudecken" : "Tipp öffnen") {
                stand.tipp.toggle()
                stand.hilfeBenutzt = true
            }.frame(minHeight: 44)
            if stand.tipp { Text(aufgabe.tipp).fixedSize(horizontal: false, vertical: true) }
            Button(stand.weg ? "Rechenweg zudecken" : "Rechenweg vergleichen") {
                stand.weg.toggle()
                stand.hilfeBenutzt = true
            }.frame(minHeight: 44).buttonStyle(.bordered)
            if stand.weg {
                Text(aufgabe.weg).font(.title3).fixedSize(horizontal: false, vertical: true)
                    .accessibilityIdentifier("atelier-weg")
            }
        }.padding(14).background(.background, in: RoundedRectangle(cornerRadius: 16))
    }

    private func antwort(_ prüfung: Matheatelier.Abgleich) -> String {
        switch prüfung {
        case .leer: "Trage zuerst deine Antwort ein."
        case .format: "Prüfe Schreibweise und Einheit. Du kannst auch nur den Wert eintragen. " + platz + "."
        case .prüfen: "Der Wert passt noch nicht. Prüfe noch einmal die Frage und die Einheit."
        case .passt: "Der Wert passt. Wie hast du ihn gefunden?"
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
