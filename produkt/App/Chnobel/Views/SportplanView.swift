import SwiftUI
import TaskEngine

@MainActor
struct SportplanView: View {
    @State private var runde: Sportplan
    @State private var stimme: String?
    @State private var dienst = Vorleseauftrag()
    @State private var fehlt = false
    @State private var geladen = false
    @Environment(\.scenePhase) private var phase
    @AccessibilityFocusState private var fokus: Abschnitt?
    private enum Abschnitt: Hashable { case oben, wahl, tipp, antwort }

    init(_ plan: Sportplan) { _runde = State(initialValue: plan) }

    var body: some View {
        ScrollViewReader { scroll in
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    Text(runde.fertig ? "Deine beiden Pläne" : runde.zweite ? "2 von 2 · Neue Idee" : "1 von 2 · Dein Spielplan")
                        .font(.title2.bold()).accessibilityAddTraits(.isHeader)
                        .accessibilityFocused($fokus, equals: .oben).id(Abschnitt.oben)
                    if geladen && stimme == nil {
                        Text("Die Stimme fehlt. Alle Aufgaben kannst du auch zusammen mit jemandem lesen.").font(.callout)
                    } else if fehlt { Tonhinweis() }
                    if runde.fertig {
                        rückblick(scroll)
                    } else {
                        Text(runde.auftrag).lineSpacing(4).accessibilityIdentifier("sportplan-auftrag")
                        vorlesen("Aufgabe hören", runde.auftrag)
                        if let feld = runde.spielfeld { passfeld(feld) }
                        if !runde.signale.isEmpty { bildleiste }
                        if !runde.gelungen { hilfe(scroll) }
                        plan
                        if !runde.gelungen { eingabe(scroll) }
                        if let abgabe = runde.aktuell {
                            antwort(abgabe, scroll)
                        }
                    }
                }
                .font(.title3).frame(maxWidth: 720, alignment: .leading)
                .padding(20).frame(maxWidth: .infinity)
            }
        }
        .background(Color(uiColor: .systemGroupedBackground))
        .navigationTitle(runde.angebot.titel)
        .navigationBarTitleDisplayMode(.inline)
        .task {
            let wert = await dienst.stimme(für: ["de-CH", "de-DE"])
            guard !Task.isCancelled else { return }
            stimme = wert
            geladen = true
        }
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button { dienst.stoppe() } label: { Label("Ton stoppen", systemImage: "stop.circle") }
            }
        }
        .onChange(of: phase) { if phase != .active { dienst.stoppe() } }
        .onDisappear { dienst.stoppe() }
    }

    private var bildleiste: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(runde.klasse == 2 ? "Zeichen" : "Vorlage").font(.headline)
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 120))]) {
                ForEach(runde.signale.indices, id: \.self) { i in
                    let signal = runde.signale[i]
                    VStack {
                        Text("\(i + 1)").font(.caption.bold())
                        Image(systemName: symbol(signal)).font(.title2).accessibilityHidden(true)
                        Text(signal).font(.body)
                    }.padding(8).frame(maxWidth: .infinity)
                    .background(.background, in: RoundedRectangle(cornerRadius: 12))
                    .overlay {
                        if i == runde.plan.count { RoundedRectangle(cornerRadius: 12).stroke(Color.accentColor, lineWidth: 3) }
                    }
                    .accessibilityElement(children: .combine)
                }
            }
        }
    }

    private func symbol(_ wert: String) -> String {
        switch wert {
        case "Hoch": "arrow.up"
        case "Tief": "arrow.down"
        case "Kreis": "circle"
        case "Stern": "star.fill"
        case "Fuchs": "pawprint.fill"
        case "Hase": "hare.fill"
        case "Links tief": "arrow.down.left"
        case "Links hoch": "arrow.up.left"
        case "Rechts tief": "arrow.down.right"
        case "Rechts hoch": "arrow.up.right"
        case "Direkt nach rechts": "arrow.right"
        case "Erst drehen, dann nach links": "arrow.uturn.backward"
        default: "smallcircle.filled.circle"
        }
    }

    private func passfeld(_ feld: Sportplan.Spielfeld) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Blick nach rechts", systemImage: "arrow.right").font(.headline)
            HStack(spacing: 4) {
                ForEach(0..<4, id: \.self) { i in
                    VStack(spacing: 4) {
                        Text("\(i + 1)").font(.body.bold())
                        if i == feld.ball { Image(systemName: "soccerball").font(.title) }
                        if i == feld.ziel { Image(systemName: "flag.fill").foregroundStyle(.teal).font(.title) }
                        if i == feld.deckung { Image(systemName: "shield.lefthalf.filled").foregroundStyle(.orange).font(.title) }
                    }
                    .frame(maxWidth: .infinity, minHeight: 104)
                    .background(.background, in: RoundedRectangle(cornerRadius: 12))
                }
            }.accessibilityHidden(true)
            Text(feld.beschreibung).accessibilityIdentifier("sportplan-feld")
            Label("Fahne · Ziel", systemImage: "flag.fill").font(.callout)
            Label("Schild · Deckung", systemImage: "shield.lefthalf.filled").font(.callout)
        }.padding(14).background(.teal.opacity(0.1), in: RoundedRectangle(cornerRadius: 18))
    }

    private var plan: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Dein Plan · \(runde.plan.count) von \(runde.länge)").font(.headline)
            if !runde.plan.isEmpty {
                Text(runde.lesbar(runde.plan)).accessibilityIdentifier("sportplan-folge")
                vorlesen("Plan hören", runde.lesbar(runde.plan))
            }
        }.padding(14).frame(maxWidth: .infinity, alignment: .leading)
            .background(.background, in: RoundedRectangle(cornerRadius: 16))
    }

    @ViewBuilder private func eingabe(_ scroll: ScrollViewProxy) -> some View {
        Text(runde.nächsteFrage).font(.headline)
            .accessibilityFocused($fokus, equals: .wahl).id(Abschnitt.wahl)
        if let karte = runde.karte {
            ortsplan(karte).disabled(runde.plan.count == runde.länge)
        } else if runde.plan.count < runde.länge {
            let liste = runde.optionen(runde.plan.count)
            vorlesen("Möglichkeiten hören", runde.nächsteFrage + ". " + liste.joined(separator: ". "))
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 148))], spacing: 10) {
                ForEach(liste.indices, id: \.self) { i in
                    Button {
                        dienst.stoppe()
                        runde.wählen(i)
                        fokus = .wahl
                    } label: {
                        Label(liste[i], systemImage: symbol(liste[i]))
                            .frame(maxWidth: .infinity, minHeight: 48)
                            .multilineTextAlignment(.leading)
                    }.buttonStyle(.bordered)
                    .accessibilityIdentifier("sportplan-wahl-\(i)")
                }
            }
        }
        if !runde.plan.isEmpty {
            Button { dienst.stoppe(); runde.zurück(); fokus = .wahl } label: {
                Label("Letzten Schritt entfernen", systemImage: "arrow.uturn.backward")
                    .frame(minHeight: 44)
            }.accessibilityIdentifier("sportplan-zurueck")
            Button("Plan leeren") { dienst.stoppe(); runde.leeren(); fokus = .wahl }.frame(minHeight: 44)
        }
        if runde.plan.count == runde.länge && runde.aktuell == nil {
            Button("Plan vergleichen") {
                runde.prüfen()
                zeigen(.antwort, scroll)
            }
            .buttonStyle(.borderedProminent).controlSize(.large)
            .accessibilityIdentifier("sportplan-pruefen")
        }
    }

    private func ortsplan(_ karte: Sportplan.Karte) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Das Feld mit dem Ring ist dein Standort.").font(.callout)
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 6), count: 3), spacing: 6) {
                ForEach(karte.namen.indices, id: \.self) { i in
                    let hier = (runde.plan.last ?? karte.start) == i
                    let status = karte.merkmal(i)
                    let nr = runde.plan.firstIndex(of: i).map { "Schritt \($0 + 1)" } ?? ""
                    Button {
                        dienst.stoppe()
                        runde.wählen(i)
                        fokus = .wahl
                    } label: {
                        VStack(spacing: 3) {
                            Text(karte.namen[i]).font(.headline)
                            if !status.isEmpty { Text(status).font(.caption.bold()) }
                            if !nr.isEmpty { Text(nr).font(.caption) }
                        }
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(5).frame(maxWidth: .infinity, minHeight: 86)
                        .background(i == karte.sperre ? Color.orange.opacity(0.16) : Color(uiColor: .secondarySystemGroupedBackground),
                                    in: RoundedRectangle(cornerRadius: 12))
                        .overlay {
                            if hier { RoundedRectangle(cornerRadius: 12).stroke(Color.accentColor, lineWidth: 3) }
                        }
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Zeile \(i / 3 + 1), Spalte \(i % 3 + 1), \(karte.namen[i])")
                    .accessibilityValue([status, nr, hier ? "Dein Standort" : ""].filter { !$0.isEmpty }.joined(separator: ", "))
                    .accessibilityIdentifier("sportplan-ort-\(i)")
                }
            }
        }
    }

    @ViewBuilder private func hilfe(_ scroll: ScrollViewProxy) -> some View {
        if runde.hilfen < 3 {
            Button(runde.hilfen == 0 ? "Einen Tipp holen" : runde.hilfen == 1 ? "Einen Schritt zeigen" : "Ein Beispiel anschauen") {
                runde.helfen()
                zeigen(.tipp, scroll)
            }.frame(minHeight: 44).accessibilityIdentifier("sportplan-hilfe")
        }
        if runde.hilfen > 0 {
            let text = runde.tipp + (runde.hilfen > 1 ? "\n\n" + runde.teilschritt : "")
                + (runde.hilfen == 3 ? "\n\nEin Beispiel · " + runde.beispiel : "")
            Text(text).accessibilityFocused($fokus, equals: .tipp).id(Abschnitt.tipp)
            vorlesen("Hilfe hören", text)
        }
    }

    @ViewBuilder private func antwort(_ wert: Sportplan.Vergleich, _ scroll: ScrollViewProxy) -> some View {
        let antwort = (wert.stelle.map { "Schritt \($0 + 1) · " } ?? "") + wert.text
        let gesamt = antwort + (runde.weiterplanen.map { " " + $0 } ?? "")
        Text(gesamt).font(.title3.bold())
            .accessibilityFocused($fokus, equals: .antwort).id(Abschnitt.antwort)
            .accessibilityIdentifier("sportplan-antwort")
        vorlesen("Vergleich hören", gesamt)
        if wert.passt {
            einordnung(wert)
            Text("Nur dein Plan wurde verglichen. Du kannst die Folge im Kopf durchspielen. Eine Angabe dazu ist freiwillig.")
            ForEach(Sportplan.Notiz.allCases, id: \.self) { wahl in
                Button {
                    runde.notieren(runde.notiz == wahl ? nil : wahl)
                } label: {
                    Label(wahl.rawValue, systemImage: runde.notiz == wahl ? "checkmark.circle.fill" : "circle")
                        .frame(minHeight: 44)
                }.accessibilityAddTraits(runde.notiz == wahl ? .isSelected : [])
                .accessibilityIdentifier(wahl == .ausprobiert ? "sportplan-gemacht" : "sportplan-gedacht")
            }
            Button(runde.zweite ? "Beide Pläne ansehen" : "Jetzt ändert sich etwas") {
                runde.weiter()
                zeigen(.oben, scroll)
            }.controlSize(.large).buttonStyle(.borderedProminent)
                .accessibilityIdentifier("sportplan-weiter")
        } else {
            Button("Beim letzten möglichen Schritt weiterplanen") {
                runde.verbessern()
                zeigen(.wahl, scroll)
            }.frame(minHeight: 44).accessibilityIdentifier("sportplan-verbessern")
        }
    }

    @ViewBuilder private func einordnung(_ wert: Sportplan.Vergleich) -> some View {
        if wert.hilfen == 3 { Text("Beim Vergleich war ein Beispiel offen.") }
        else if wert.hilfen > 0 { Text("Beim Vergleich war eine Hilfe offen.") }
        if wert.nachVergleich { Text("Dem Plan ging eine Rückmeldung voraus.") }
    }

    @ViewBuilder private func rückblick(_ scroll: ScrollViewProxy) -> some View {
        if let eins = runde.vorherigerPlan, let zwei = runde.aktuell {
            protokoll("Erster Plan", eins, runde.ersteNotiz)
            protokoll("Zweiter Plan", zwei, runde.notiz)
        }
        Text("Chnobel hat keine Bewegung von dir beobachtet. Deine Angaben bleiben in dieser Runde.")
            .accessibilityIdentifier("sportplan-grenze")
        Button("Neu planen") {
            if let start = Sportplan(klasse: runde.klasse) { runde = start; zeigen(.oben, scroll) }
        }.buttonStyle(.borderedProminent).controlSize(.large)
    }

    private func protokoll(_ titel: String, _ wert: Sportplan.Vergleich, _ notiz: Sportplan.Notiz?) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(titel).font(.headline)
            Text(runde.lesbar(wert.plan))
            Text(wert.text)
            einordnung(wert)
            Text("Deine Angabe · " + (notiz?.rawValue ?? "Keine Angabe"))
        }.padding().frame(maxWidth: .infinity, alignment: .leading)
            .background(.background, in: RoundedRectangle(cornerRadius: 14))
    }

    @ViewBuilder private func vorlesen(_ titel: String, _ text: String) -> some View {
        if let stimme {
            Button {
                guard phase == .active else { return }
                fehlt = false
                dienst.sprich(text, stimmenID: stimme) { fehlt = true }
            } label: { Label(titel, systemImage: "speaker.wave.2").font(.body).frame(minHeight: 44) }
        }
    }

    private func zeigen(_ ziel: Abschnitt, _ scroll: ScrollViewProxy) {
        dienst.stoppe()
        Task { @MainActor in
            await Task.yield()
            guard phase == .active else { return }
            scroll.scrollTo(ziel, anchor: .top)
            fokus = ziel
        }
    }
}
