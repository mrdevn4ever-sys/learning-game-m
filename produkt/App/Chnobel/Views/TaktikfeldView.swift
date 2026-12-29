import SwiftUI
import TaskEngine

@MainActor
struct TaktikfeldView: View {
    @State private var feld: Taktikfeld
    @Environment(\.dynamicTypeSize) private var schrift
    @State private var liste = false
    @State private var ton = Vorleseauftrag()
    @State private var stimmenID: String?
    @State private var fehlt = false
    @Environment(\.scenePhase) private var phase
    @AccessibilityFocusState private var fokus: Ort?
    private enum Ort: Hashable { case beginn, antwort, tipp }

    init(_ runde: Taktikfeld) { _feld = State(initialValue: runde) }

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text(feld.zweite ? "2 · Die Abwehr reagiert" : "1 · Mach dich frei")
                        .font(.title.bold()).accessibilityAddTraits(.isHeader)
                        .id(Ort.beginn).accessibilityFocused($fokus, equals: .beginn)
                        .accessibilityIdentifier("taktik-runde")
                    Text(feld.anweisung).fixedSize(horizontal: false, vertical: true)
                        .accessibilityIdentifier("taktik-auftrag")
                    vorlesen("Auftrag hören", feld.anweisung)
                    if fehlt { Text("Die Stimme ist gerade nicht verfügbar. Du kannst alle Texte auch lesen.").font(.callout) }
                    Text("Auf dem Bildschirm planst du den Lauf. Wie du auf dem Platz spielst, bleibt offen. Beim Verlassen verschwinden beide Pläne.").font(.callout)
                    if let vorher = feld.vorWechsel {
                        Text("Dein erster Weg · " + feld.spur(vorher.weg)).font(.headline)
                            .accessibilityIdentifier("taktik-alt")
                    }
                    legende
                    if !schrift.isAccessibilitySize {
                        Button(liste ? "Spielfeld zeigen" : "Felder als Liste") { liste.toggle() }
                            .accessibilityIdentifier("taktik-liste")
                    }
                    if liste || schrift.isAccessibilitySize {
                        if !liste { Text("Bei dieser Schriftgrösse sind die Felder als Liste angeordnet.") }
                        Text("A ist die linke Spalte. Die oberste Reihe heisst 1.")
                            .accessibilityIdentifier("taktik-listenanfang")
                        ForEach(feld.felder, id: \.self) { i in taste(i, alsListe: true) }
                    } else {
                        brett
                    }
                    Text(feld.spur(feld.weg)).font(.title3.bold().monospacedDigit())
                        .accessibilityIdentifier("taktik-spur")
                    Text("Noch \(feld.rest) von \(feld.budget) Schritten").font(.headline)
                    if let meldung = feld.rückmeldung {
                        Text(meldung).font(.headline).padding(14)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(.indigo.opacity(0.12), in: RoundedRectangle(cornerRadius: 14))
                            .accessibilityIdentifier("taktik-antwort").id(Ort.antwort)
                            .accessibilityFocused($fokus, equals: .antwort)
                        vorlesen("Rückmeldung hören", meldung)
                    }
                    if feld.gelöst { vergleich } else { steuern }
                }
                .padding(18).frame(maxWidth: 660, alignment: .leading).frame(maxWidth: .infinity)
                .buttonStyle(.bordered).controlSize(.large)
            }
            .onChange(of: feld.zweite) {
                proxy.scrollTo(Ort.beginn, anchor: .top)
                fokus = .beginn
            }
            .onChange(of: feld.meldung) {
                if feld.meldung != nil {
                    proxy.scrollTo(Ort.antwort, anchor: .center)
                    fokus = .antwort
                }
            }
            .onChange(of: feld.hilfe) {
                if feld.hilfe > 0 { proxy.scrollTo(Ort.tipp, anchor: .center); fokus = .tipp }
            }
        }
        .navigationTitle("Freilaufen").navigationBarTitleDisplayMode(.inline)
        .task {
            let wert = await ton.stimme(für: ["de-CH", "de-DE"])
            guard !Task.isCancelled else { return }
            stimmenID = wert
            fehlt = wert == nil
        }
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button { ton.stoppe() } label: { Label("Ton stoppen", systemImage: "stop.circle") }
                    .accessibilityIdentifier("taktik-stopp")
            }
        }
        .onChange(of: feld) { ton.stoppe() }
        .onChange(of: phase) { if phase != .active { ton.stoppe() } }
        .onDisappear { ton.stoppe() }
    }

    @ViewBuilder private func vorlesen(_ titel: String, _ text: String) -> some View {
        if let stimmenID {
            Button {
                guard phase == .active else { return }
                ton.stoppe()
                fehlt = false
                ton.sprich(Reisekarte.sprechtext(text, fach: .sport), stimmenID: stimmenID) { fehlt = true }
            } label: {
                Label(titel, systemImage: "speaker.wave.2").frame(minHeight: 44)
            }.accessibilityIdentifier("taktik-ton-" + titel)
        }
    }

    private var legende: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("Start", systemImage: "figure.run")
            Label("Team mit Ball", systemImage: "soccerball")
            Label("Abwehr", systemImage: "shield.lefthalf.filled")
            Text(liste || schrift.isAccessibilitySize ? "Deine Schritte sind nummeriert. Du bekommst eine Rückmeldung zum Pass." : "Deine Schritte sind nummeriert. Der gestrichelte Pass erscheint bei einem freien Weg.").font(.callout)
        }
    }

    private var brett: some View {
        ZStack {
            VStack(spacing: 0) {
                ForEach(0..<feld.breite, id: \.self) { zeile in
                    HStack(spacing: 0) {
                        ForEach(0..<feld.breite, id: \.self) { spalte in
                            taste(zeile * feld.breite + spalte, alsListe: false)
                        }
                    }.frame(maxHeight: .infinity)
                }
            }
            if feld.gelöst {
                GeometryReader { geo in
                    let mass = geo.size.width / CGFloat(feld.breite)
                    let b = feld.breite, ball = feld.ball, ende = feld.ort
                    Path { p in
                        for i in [ball, ende] {
                            let punkt = CGPoint(x: (CGFloat(i % b) + 0.5) * mass, y: (CGFloat(i / b) + 0.5) * mass)
                            if i == ball { p.move(to: punkt) } else { p.addLine(to: punkt) }
                        }
                    }.stroke(.primary.opacity(0.72), style: StrokeStyle(lineWidth: 3, dash: [6, 6]))
                }.allowsHitTesting(false).accessibilityHidden(true)
            }
        }
        .aspectRatio(1, contentMode: .fit).frame(maxWidth: 460)
        .padding(6).background(.teal.opacity(0.12), in: RoundedRectangle(cornerRadius: 18))
        .frame(maxWidth: .infinity)
    }

    private func taste(_ i: Int, alsListe: Bool) -> some View {
        let dort = i == feld.ort
        let gesperrt = feld.deckung.contains(i)
        let schritt = feld.weg.firstIndex(of: i)
        let hintergrund: Color = gesperrt ? .orange : (dort || schritt != nil ? .teal : .secondary)
        return Button { feld.gehen(i) } label: {
            Group {
                if alsListe {
                    Text(feld.beschreibung(i)).frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                } else {
                    VStack(spacing: 2) {
                        Text(feld.name(i)).font(.caption.bold()).lineLimit(1).minimumScaleFactor(0.6)
                        if i == feld.ball { Image(systemName: "soccerball") }
                        else if gesperrt { Image(systemName: "shield.lefthalf.filled") }
                        else if i == feld.start { Image(systemName: "figure.run") }
                        else if let schritt { Text(String(schritt + 1)).font(.headline.bold()) }
                        else { Image(systemName: "circle").font(.caption2) }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            }
            .foregroundStyle(.primary)
            .background(hintergrund.opacity(gesperrt || dort ? 0.35 : 0.12), in: RoundedRectangle(cornerRadius: 9))
            .overlay { if dort { RoundedRectangle(cornerRadius: 9).stroke(.primary, lineWidth: 2) } }
            .contentShape(Rectangle()).padding(2)
        }
        .buttonStyle(.plain).disabled(feld.gelöst)
        .accessibilityLabel(feld.beschreibung(i))
        .accessibilityIdentifier("taktik-" + feld.name(i))
    }

    @ViewBuilder private var steuern: some View {
        Button("Pass prüfen") { feld.prüfen() }
            .buttonStyle(.borderedProminent).disabled(feld.weg.isEmpty || feld.aktuell != nil)
            .accessibilityIdentifier("taktik-pruefen")
        Button("Ein Feld zurück") { feld.zurück() }
            .disabled(feld.weg.isEmpty).accessibilityIdentifier("taktik-zurueck")
        Button("Zurück zum Start") { feld.zurück(alles: true) }
            .disabled(feld.weg.isEmpty).accessibilityIdentifier("taktik-leeren")
        if feld.hilfe < 3 {
            Button(["Linie finden", "Nächsten Schritt zeigen", "Möglichen Weg zeigen"][feld.hilfe]) { feld.helfen() }
                .accessibilityIdentifier("taktik-hilfe")
        }
        if let tipp = feld.tipp {
            Text(tipp).font(.headline).id(Ort.tipp).accessibilityFocused($fokus, equals: .tipp)
                .accessibilityIdentifier("taktik-tipp")
            vorlesen("Hinweis hören", tipp)
        }
    }

    @ViewBuilder private var vergleich: some View {
        if let alt = feld.vorWechsel, let start = feld.vorWechselErster {
            verlauf("Vor dem Wechsel", start, alt)
        }
        if let erster = feld.erster, let ende = feld.aktuell {
            verlauf(feld.zweite ? "Nach dem Wechsel" : "Dein Pass", erster, ende)
        }
        if feld.zweite {
            Text("Welcher Teil deines ersten Wegs geht immer noch? Zeige, wo du wegen der Abwehr anders geplant hast.")
                .accessibilityIdentifier("taktik-vergleich")
        } else {
            Button("Die Abwehr wechselt") { feld.wechseln() }
                .buttonStyle(.borderedProminent).accessibilityIdentifier("taktik-wechsel")
        }
    }

    private func verlauf(_ titel: String, _ erster: Taktikfeld.Vergleich, _ ende: Taktikfeld.Vergleich) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(titel).font(.headline)
            Text("Erster Vergleich · " + feld.spur(erster.weg) + " · Hilfen \(erster.hilfe)")
            if let hinweis = erster.hinweis {
                Text(hinweis)
                Text("Überarbeitet · " + feld.spur(ende.weg) + " · Hilfen \(ende.hilfe)")
            }
        }
    }
}
