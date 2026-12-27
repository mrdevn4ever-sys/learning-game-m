import SwiftUI
import TaskEngine

@MainActor
struct PulswerkstattView: View {
    let klasse: Int

    var body: some View {
        if let start = Pulswerkstatt(klasse: klasse) {
            Pulsrunde(start).id(start.angebot.id)
        } else {
            Text("Für diese Klasse gibt es hier keine Rhythmusfolge.")
        }
    }
}

@MainActor
private struct Pulsrunde: View {
    @State private var r: Pulswerkstatt
    @State private var ton = Vorleseauftrag()
    @State private var stimme: String?
    @State private var tonfehler = false
    @State private var ursprung: ContinuousClock.Instant = .now
    @Environment(\.scenePhase) private var phase
    @AccessibilityFocusState private var fokus: Abschnitt?
    private enum Abschnitt: Hashable { case kopf, spiel, antwort, hilfe }
    private var legen: Bool { r.weg == .legen }

    init(_ start: Pulswerkstatt) { _r = State(initialValue: start) }

    var body: some View {
        ScrollViewReader { scroll in
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    Text(r.nummer == 0 ? "1 von 2 · Ausprobieren" : "2 von 2 · Ein neues Muster")
                        .font(.headline).foregroundStyle(.secondary)
                        .accessibilityAddTraits(.isHeader).accessibilityFocused($fokus, equals: .kopf)
                        .id(Abschnitt.kopf)
                    beispiel
                    bedienung(scroll)
                    hilfen(scroll)
                    if let vergleich = r.letzter { antwort(vergleich, scroll) }
                }
                .font(.title3).frame(maxWidth: 660, alignment: .leading)
                .padding(20).frame(maxWidth: .infinity)
            }
        }
        .background(Color(uiColor: .systemGroupedBackground))
        .navigationTitle(r.angebot.titel)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button { ton.stoppe() } label: { Label("Ton stoppen", systemImage: "stop.circle") }
            }
        }
        .task {
            let id = await ton.stimme(für: ["de-CH", "de-DE"])
            if !Task.isCancelled { stimme = id }
        }
        .onDisappear { unterbrechen() }
        .onChange(of: phase) { if phase != .active { unterbrechen() } }
    }

    @ViewBuilder private var beispiel: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(r.muster.auftrag)
            Text(r.muster.merkvers).font(.title2.bold())
            if r.angebot.klasse == 5 {
                Notenzeile(punktZuerst: r.nummer == 0)
            }
            Pulsreihe(felder: r.muster.felder, länge: r.muster.felder.count, name: "Beispiel")
            Text(r.muster.raster + " Ein Stern steht für Stark, ein Punkt für Leicht. Ein Strich lässt den Einsatz aus.")
                .font(.body)
            let anleitung = " Ein Stern bedeutet Stark, ein Punkt Leicht, ein Strich Pause. Du kannst im Takt tippen oder ohne Zeitdruck Feld für Feld legen."
            vorlesen("Auftrag vorlesen", r.muster.auftrag + " " + r.muster.merkvers + ". " + r.muster.raster + anleitung, stimme ?? "")
                .disabled(stimme == nil)
        }
        .padding(16).frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 18))
        Picker("Tempo des Beispiels", selection: Binding(
            get: { r.tempo },
            set: { wert in
                ton.stoppe()
                r.wählen(wert)
            }
        )) {
            ForEach(Pulswerkstatt.Tempo.allCases, id: \.self) { tempo in
                Text("\(tempo.rawValue) Schläge pro Minute").tag(tempo)
            }
        }
        .disabled(r.läuft || (!legen && !r.zeichen.isEmpty)).accessibilityIdentifier("puls-tempo")
        Button {
            let vorlage = r.muster
            let tempo = r.tempo
            spielen { vorlage.klang(tempo) }
        } label: {
            Label("Beispiel hören", systemImage: "speaker.wave.2.fill").frame(minHeight: 44)
        }
        .disabled(r.läuft).accessibilityIdentifier("puls-hoeren")
        if tonfehler { Tonhinweis() }
    }

    @ViewBuilder private func bedienung(_ scroll: ScrollViewProxy) -> some View {
        Text(legen ? "Ohne Zeitdruck legen" : "Im eigenen Tempo tippen")
            .font(.title2.bold()).accessibilityAddTraits(.isHeader)
            .accessibilityFocused($fokus, equals: .spiel).id(Abschnitt.spiel)
        Button(legen ? "Zum Tippen wechseln" : "Ohne Zeitdruck legen") {
            ton.stoppe()
            r.wechseln(legen ? .tippen : .legen)
            zeigen(.spiel, scroll)
        }
        .buttonStyle(.bordered).controlSize(.large)
        .accessibilityIdentifier(legen ? "puls-tippen" : "puls-legen")
        Text("Beim Wechsel beginnt die Eingabe von vorn.").font(.callout)
        if legen {
            Text("Lege ein Zeichen pro Feld. Du kannst alle Zeichen in Ruhe wählen. Es braucht keinen Ton.")
        } else {
            Text("Hör erst zu oder lies das Muster. Dann tippe der Reihe nach auf Stark oder Leicht. Bei einem Strich wartest du ein Feld. Ab dem ersten Tipp zählen die Abstände.")
        }
        // Oberhalb der Tasten bleibt die Höhe während des Tippens gleich.
        // Jede Aktion wird beim Auslösen des Buttons gezählt, auch per Tastatur.
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 128), spacing: 12)], alignment: .leading, spacing: 12) {
            tasten
        }
        .disabled(r.vollständig)
        Text(legen ? "\(r.zeichen.count) von \(r.länge) Feldern" : "\(r.zeichen.count) von \(r.länge) Einsätzen")
            .font(.headline).monospacedDigit().accessibilityIdentifier("puls-stand")
        Pulsreihe(felder: r.zeichen, länge: r.länge, name: legen ? "Dein Plan" : "Gedrückte Tasten")
        if !legen {
            Text("Bei den Tasten siehst du nur die Reihenfolge. Für das Tempo vergleichen wir die Zeiten der Tastendrücke.")
                .font(.callout)
        }
        if r.unterbrochen {
            Text("Die Tippfolge wurde unterbrochen. Starte neu oder wechsle zum Legen.")
        }
        if legen {
            Button("Letztes Feld zurück") { ton.stoppe(); r.zurück() }
                .frame(minHeight: 44).disabled(r.zeichen.isEmpty).accessibilityIdentifier("puls-zurueck")
            if r.vollständig && r.zeichen.contains(where: { $0 != .still }) {
                Button {
                    let plan = r
                    spielen { plan.legespur ?? Data() }
                } label: {
                    Label("Deinen Plan hören", systemImage: "play.circle").frame(minHeight: 44)
                }
                .accessibilityIdentifier("puls-eigener-klang")
            }
        }
        Button("Von vorn beginnen") {
            ton.stoppe()
            r.vonVorn()
            zeigen(.spiel, scroll)
        }
        .frame(minHeight: 44).disabled(r.zeichen.isEmpty).accessibilityIdentifier("puls-leeren")
        Button("Muster vergleichen") {
            ton.stoppe()
            r.prüfen()
            zeigen(.antwort, scroll)
        }
        .buttonStyle(.borderedProminent).controlSize(.large)
        .disabled(!r.vollständig || r.letzter != nil).accessibilityIdentifier("puls-pruefen")
    }

    @ViewBuilder private var tasten: some View {
        taste(.stark, "star.fill", "puls-stark")
        taste(.leicht, "circle.fill", "puls-leicht")
        if legen { taste(.still, "minus", "puls-still") }
    }

    private func taste(_ z: Pulswerkstatt.Zeichen, _ bild: String, _ id: String) -> some View {
        Button {
            guard phase == .active else { return }
            if legen {
                ton.stoppe()
                r.legen(z)
            } else {
                let jetzt = ContinuousClock.now
                if r.zeichen.isEmpty {
                    ursprung = jetzt
                    ton.stoppe()
                }
                let zeit = ursprung.duration(to: jetzt).components
                let sekunden = Double(zeit.seconds) + Double(zeit.attoseconds) / 1e18
                r.tippen(z, sekunden: sekunden)
            }
        } label: {
            Label(z.rawValue, systemImage: bild).font(.headline)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, minHeight: 64)
        }
        .buttonStyle(.borderedProminent)
        .accessibilityIdentifier(id)
    }

    @ViewBuilder private func hilfen(_ scroll: ScrollViewProxy) -> some View {
        if r.hilfen < 3 {
            let titel = ["Einen Tipp holen", "Den Anfang zeigen", "Die ganze Folge erklären"][r.hilfen]
            Button(titel) {
                r.helfen()
                zeigen(.hilfe, scroll)
            }
            .frame(minHeight: 44).disabled(r.läuft).accessibilityIdentifier("puls-tipp")
        }
        if r.hilfen > 0 {
            Text(r.hinweis).accessibilityFocused($fokus, equals: .hilfe)
                .id(Abschnitt.hilfe).accessibilityIdentifier("puls-hilfe")
            if let stimme { vorlesen("Hilfe hören", r.hinweis, stimme) }
        }
    }

    @ViewBuilder private func antwort(_ wert: Pulswerkstatt.Vergleich, _ scroll: ScrollViewProxy) -> some View {
        Text(wert.text).font(.headline).accessibilityIdentifier("puls-vergleich")
            .accessibilityFocused($fokus, equals: .antwort).id(Abschnitt.antwort)
        if let stimme { vorlesen("Vergleich hören", wert.text, stimme) }
        Text("Chnobel hört dir nicht zu. Wer gespielt oder gesprochen hat, bleibt offen. Die Runde bleibt auf dieser Seite.")
            .font(.callout)
        if r.nummer == 0 {
            Button("Zum neuen Muster") {
                ton.stoppe()
                r.weiter()
                zeigen(.kopf, scroll)
            }
            .buttonStyle(.borderedProminent).controlSize(.large).accessibilityIdentifier("puls-weiter")
        } else {
            if let vorher = r.vorher, let erster = r.erster {
                DisclosureGroup("Beide ersten Vergleiche") {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Erstes Muster").font(.headline)
                        Text(vorher.text)
                        Text("Neues Muster").font(.headline)
                        Text(erster.text)
                    }.padding(.vertical, 10)
                }
                .frame(minHeight: 44)
            }
            Button("Beide Muster neu beginnen") {
                ton.stoppe()
                if let start = Pulswerkstatt(klasse: r.angebot.klasse) {
                    r = start
                    zeigen(.kopf, scroll)
                }
            }
            .buttonStyle(.borderedProminent).controlSize(.large).accessibilityIdentifier("puls-neu")
        }
    }

    private func vorlesen(_ titel: String, _ text: String, _ id: String) -> some View {
        Button {
            guard phase == .active else { return }
            tonfehler = false
            ton.sprich(text, stimmenID: id) { tonfehler = true }
        } label: {
            Label(titel, systemImage: "speaker.wave.2").font(.body).frame(minHeight: 44)
        }.disabled(r.läuft)
    }

    private func spielen(_ wav: @escaping @Sendable () -> Data) {
        guard phase == .active else { return }
        tonfehler = false
        ton.spielen(wav) { tonfehler = true }
    }

    private func unterbrechen() {
        ton.stoppe()
        r.unterbrechen()
    }

    private func zeigen(_ ziel: Abschnitt, _ scroll: ScrollViewProxy) {
        Task { @MainActor in
            await Task.yield()
            guard phase == .active else { return }
            scroll.scrollTo(ziel, anchor: .top)
            fokus = ziel
        }
    }
}

private struct Pulsreihe: View {
    let felder: [Pulswerkstatt.Zeichen]
    let länge: Int
    let name: String

    var body: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 42), spacing: 4)], alignment: .leading, spacing: 4) {
            ForEach(0..<länge, id: \.self) { i in
                let z = felder.indices.contains(i) ? felder[i] : nil
                let bild = z == .stark ? "star.fill" : z == .leicht ? "circle.fill" : z == .still ? "minus" : "square.dotted"
                Image(systemName: bild).font(.title3)
                    .frame(maxWidth: .infinity, minHeight: 44)
                    .foregroundStyle(z == nil ? Color.secondary : Color.primary)
                    .background(Color.accentColor.opacity(z == .stark ? 0.2 : 0.07), in: RoundedRectangle(cornerRadius: 10))
                    .accessibilityLabel("\(name), Platz \(i + 1), \(z?.rawValue ?? "frei")")
            }
        }
    }
}

/// Eine punktierte Achtel und eine Sechzehntel im ersten oder zweiten Puls.
/// Einzelne Fähnchen statt einer Balkengruppe halten die Werte einzeln lesbar.
private struct Notenzeile: View {
    let punktZuerst: Bool
    @ScaledMetric private var seite: CGFloat = 44

    var body: some View {
        let achtes = [true, false]
        let vier = [false, false, false, false]
        let noten = punktZuerst ? achtes + vier : vier + achtes
        ScrollView(.horizontal) {
            HStack(spacing: 0) {
                ForEach(noten.indices, id: \.self) { i in
                    let punkt = noten[i]
                    if i == (punktZuerst ? 2 : 4) { Divider().frame(height: seite).padding(.horizontal, 6) }
                    Notenwert(punkt: punkt).fill(.primary)
                        .frame(width: seite * 0.72, height: seite)
                        .accessibilityLabel(punkt ? "Punktierte Achtel" : "Sechzehntel")
                }
            }
        }
    }
}

private struct Notenwert: Shape {
    let punkt: Bool

    func path(in rect: CGRect) -> Path {
        let s = rect.height
        var p = Path()
        p.addEllipse(in: CGRect(x: 0.02 * s, y: 0.72 * s, width: 0.36 * s, height: 0.22 * s))
        p.addRect(CGRect(x: 0.34 * s, y: 0.06 * s, width: 0.04 * s, height: 0.77 * s))
        for i in 0..<(punkt ? 1 : 2) {
            let y = (0.06 + CGFloat(i) * 0.21) * s
            p.move(to: CGPoint(x: 0.36 * s, y: y))
            p.addQuadCurve(to: CGPoint(x: 0.63 * s, y: y + 0.35 * s), control: CGPoint(x: 0.72 * s, y: y + 0.11 * s))
            p.addQuadCurve(to: CGPoint(x: 0.36 * s, y: y + 0.1 * s), control: CGPoint(x: 0.61 * s, y: y + 0.18 * s))
            p.closeSubpath()
        }
        if punkt { p.addEllipse(in: CGRect(x: 0.49 * s, y: 0.74 * s, width: 0.09 * s, height: 0.09 * s)) }
        return p
    }
}
