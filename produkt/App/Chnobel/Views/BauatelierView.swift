import SwiftUI
import TaskEngine

@MainActor
struct BauatelierView: View {
    let klasse: Int

    var body: some View {
        if let start = Bauatelier(klasse: klasse) {
            Werkbank(start).id(klasse)
        } else {
            Text("Für diese Klasse gibt es hier keinen Bauplan.")
        }
    }
}

@MainActor
private struct Werkbank: View {
    @State private var runde: Bauatelier
    @State private var stimme: String?
    @State private var gesucht = false
    @State private var fehler = false
    @State private var ton = Vorleseauftrag()
    @Environment(\.scenePhase) private var phase
    @AccessibilityFocusState private var fokus: Ort?
    @Environment(\.dynamicTypeSize) private var grösse
    @Environment(\.horizontalSizeClass) private var breite
    @State private var ziel: Ort = .oben
    @State private var wechsel = 0
    private enum Ort: Hashable { case oben, feld(Int), plan, probe, tipp(Int), bericht, prüfen }
    private var schmal: Bool { breite == .compact || grösse >= .xxLarge }

    init(_ start: Bauatelier) {
        _runde = State(initialValue: start)
    }

    var body: some View {
        ScrollViewReader { seite in
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    Text(runde.fertig ? "Dein letzter Vergleich" : runde.zweite ? "2 von 2 · Neuer Auftrag" : "1 von 2 · Mein Entwurf")
                        .font(.headline).foregroundStyle(.secondary)
                        .accessibilityAddTraits(.isHeader).id(Ort.oben)
                        .accessibilityFocused($fokus, equals: .oben)
                    Text(runde.auftrag).font(.title3.bold()).fixedSize(horizontal: false, vertical: true)
                        .accessibilityIdentifier("bau-auftrag")
                    vorlesen("Auftrag hören", runde.auftrag + " " + runde.wissen)
                    if !runde.fertig {
                        // Das erste Feld steht direkt beim Auftrag. Keine
                        // hohe Skizze oder erst nachgeladene Zeile davor.
                        feldwahl(0)
                        Text(runde.stand).font(.headline).accessibilityIdentifier("bau-stand")
                        Button { zeige(.plan) } label: {
                            Label("Zur Skizze und zur Probe", systemImage: "pencil.and.ruler")
                                .frame(minHeight: 44)
                        }.accessibilityIdentifier("bau-zum-plan")
                        ForEach(runde.felder.indices.dropFirst(), id: \.self) { i in
                            feldwahl(i)
                        }
                    }
                    skizze
                    if !runde.fertig {
                        bearbeiten()
                    }
                    if let ergebnis = runde.aktuell {
                        bericht(ergebnis)
                    }
                    if gesucht && stimme == nil {
                        Text("Keine Stimme gefunden. Lies zusammen mit jemandem.").font(.callout)
                    } else if fehler { Tonhinweis() }
                }
                .font(.title3)
                .frame(maxWidth: 650, alignment: .leading)
                .padding(20)
                .frame(maxWidth: .infinity)
            }
            .onChange(of: wechsel) {
                guard phase == .active else { return }
                seite.scrollTo(ziel, anchor: ziel == .prüfen ? .center : .top)
                fokus = ziel
            }
        }
        .background(Color(uiColor: .systemGroupedBackground))
        .navigationTitle(runde.angebot.titel)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    Button("Auftrag") { zeige(.oben) }
                    if !runde.fertig {
                        ForEach(runde.felder.indices, id: \.self) { i in
                            Button(runde.felder[i].titel) { zeige(.feld(i)) }
                                .keyboardShortcut(KeyEquivalent(Character(String(i + 1))), modifiers: .command)
                        }
                    }
                    Button("Skizze") { zeige(.plan) }
                    if runde.aktuell != nil {
                        Button("Vergleich") { zeige(.bericht) }
                    } else {
                        Button("Zur Prüftaste") { zeige(.prüfen) }
                    }
                } label: { Label("Im Plan springen", systemImage: "list.bullet") }
                .accessibilityIdentifier("bau-sprung")
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button { ton.stoppe() } label: { Label("Ton stoppen", systemImage: "stop.circle") }
            }
        }
        .task {
            let id = await ton.stimme(für: ["de-CH", "de-DE"])
            guard !Task.isCancelled else { return }
            stimme = id
            gesucht = true
        }
        .onDisappear { ton.stoppe() }
        .onChange(of: phase) { if phase != .active { ton.stoppe() } }
    }

    private var skizzenton: String {
        var text = ""
        if runde.klasse == 3 {
            let erste = runde.obererFaden.map { $0 == 0 ? "darüber" : "darunter" }
            let gruppe = runde.fremderFaden.map { $0 == 0 ? "darüber" : "darunter" }
            text = "Erste Reihe. " + erste.joined(separator: ", ") + ". Andere Gruppe. " + gruppe.joined(separator: ", ") + ". "
        } else if runde.klasse == 6 {
            for (i, probe) in runde.proben.enumerated() {
                text += runde.felder[1].werte[i] + ". " + probe.text + ". "
            }
        }
        return text + "Dein Plan. " + runde.beschreibung(runde.wahl)
    }

    private var skizze: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Meine Skizze", systemImage: "pencil.and.ruler").font(.headline)
                .accessibilityAddTraits(.isHeader)
                .accessibilityFocused($fokus, equals: .plan).id(Ort.plan)
            Text(runde.wissen).fixedSize(horizontal: false, vertical: true)
            Bauzeichnung(runde: runde)
            Text(runde.beschreibung(runde.wahl)).font(.callout)
            vorlesen("Skizze hören", skizzenton)
        }
        .padding(16).frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 18))
    }

    private func feldwahl(_ i: Int) -> some View {
        let feld = runde.felder[i]
        let layout = schmal || runde.klasse == 6
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 8))
            : AnyLayout(HStackLayout(alignment: .top, spacing: 8))
        return VStack(alignment: .leading, spacing: 8) {
            Text(feld.titel).font(.headline).accessibilityAddTraits(.isHeader)
                .accessibilityFocused($fokus, equals: .feld(i)).id(Ort.feld(i))
            layout {
                ForEach(feld.werte.indices, id: \.self) { j in
                    let gewählt = runde.wahl[i] == j
                    Button {
                        ton.stoppe()
                        runde.wählen(i, j)
                    } label: {
                        Label(feld.werte[j], systemImage: gewählt ? "checkmark.circle.fill" : "circle")
                            .multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
                            .frame(maxWidth: .infinity, minHeight: 48, alignment: .leading)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.bordered)
                    .accessibilityLabel(Text(feld.titel + ", " + feld.werte[j]))
                    .accessibilityAddTraits(gewählt ? .isSelected : [])
                    .accessibilityIdentifier("bau-feld-\(i)-\(j)")
                }
            }
            if let text = runde.wahltext(i) {
                Text(text).font(.callout).fixedSize(horizontal: false, vertical: true)
                    .accessibilityIdentifier("bau-wahl-\(i)")
                vorlesen("Möglichkeiten hören", feld.titel + ". " + feld.werte.joined(separator: ". ") + ". " + text)
            }
        }
        .padding(12).frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16))
    }

    @ViewBuilder private func bearbeiten() -> some View {
        Button {
            ton.stoppe()
            runde.probieren()
            if runde.probeOffen { zeige(.probe) }
        } label: {
            Label(runde.probeOffen ? "Anleitung schliessen" : "Selbst ausprobieren",
                  systemImage: runde.probeOffen ? "chevron.up" : "hand.point.up.left")
                .frame(minHeight: 44).multilineTextAlignment(.leading)
        }
        .buttonStyle(.bordered).accessibilityIdentifier("bau-probe")
        if runde.probeOffen {
            Text(runde.handprobe).fixedSize(horizontal: false, vertical: true)
                .accessibilityFocused($fokus, equals: .probe).id(Ort.probe)
                .accessibilityIdentifier("bau-probe-text")
            vorlesen("Anleitung hören", runde.handprobe)
        }
        if let i = runde.nächstesFeld {
            Button("Weiter zu «" + runde.felder[i].titel + "»") { zeige(.feld(i)) }
                .frame(minHeight: 44).accessibilityIdentifier("bau-frei")
        }
        Button {
            ton.stoppe()
            let alt = runde.wahl
            runde.zurück()
            if let i = alt.indices.first(where: { alt[$0] != runde.wahl[$0] }) {
                zeige(.feld(i))
            }
        } label: { Label("Rückgängig", systemImage: "arrow.uturn.backward").frame(minHeight: 44) }
            .disabled(!runde.zurückMöglich).accessibilityIdentifier("bau-zurueck")
        if runde.hilfen > 0 {
            VStack(alignment: .leading, spacing: 10) {
                Text("Denkhilfe").font(.headline).accessibilityAddTraits(.isHeader)
                let hilfe = runde.hilfetexte.prefix(runde.hilfen).joined(separator: "\n")
                ForEach(0..<min(runde.hilfen, runde.hilfetexte.count), id: \.self) { i in
                    Text(runde.hilfetexte[i])
                        .accessibilityFocused($fokus, equals: .tipp(i + 1)).id(Ort.tipp(i + 1))
                        .accessibilityIdentifier("bau-tipp-\(i + 1)")
                }
                vorlesen("Hilfe hören", hilfe)
                if runde.hilfen == 3 {
                    let beispiel = runde.beschreibung(runde.beispiel)
                    Text("Ein möglicher Plan").font(.headline)
                        .accessibilityFocused($fokus, equals: .tipp(3)).id(Ort.tipp(3))
                    Text(beispiel)
                    vorlesen("Beispiel hören", beispiel)
                    Button("Vorlage in meine Skizze laden") {
                        runde.laden()
                        zeige(.plan)
                    }.frame(minHeight: 44).accessibilityIdentifier("bau-vorlage")
                }
            }
        }
        if runde.hilfen < 3 {
            Button(["Gib mir einen Tipp", "Zeig mir einen Schritt", "Zeig mir ein Beispiel"][runde.hilfen]) {
                runde.helfen()
                zeige(.tipp(runde.hilfen))
            }.frame(minHeight: 44).accessibilityIdentifier("bau-hilfe")
        }
        if !runde.vollständig { Text("Wähle für jedes Feld eine Möglichkeit.").font(.callout) }
        Button("Plan prüfen") {
            runde.prüfen()
            zeige(.bericht)
        }
        .buttonStyle(.borderedProminent).controlSize(.large)
        .disabled(!runde.vollständig || runde.aktuell != nil)
        .accessibilityIdentifier("bau-pruefen")
        .accessibilityFocused($fokus, equals: .prüfen).id(Ort.prüfen)
    }

    @ViewBuilder private func gegenprobe() -> some View {
        if let erster = runde.ersterPlan {
            Text("Dein erster geprüfter Plan").font(.headline).accessibilityAddTraits(.isHeader)
            Text(erster).fixedSize(horizontal: false, vertical: true)
                .accessibilityIdentifier("bau-erstplan")
            if let änderung = runde.änderung {
                Text(änderung).font(.callout).fixedSize(horizontal: false, vertical: true)
                    .accessibilityIdentifier("bau-aenderung")
                ForEach(runde.vergleich) { zeile in
                    VStack(alignment: .leading, spacing: 5) {
                        Label(zeile.feld, systemImage: zeile.verändert ? "arrow.triangle.2.circlepath" : "equal")
                            .font(.headline)
                        Text("Zuerst · " + zeile.vorher)
                        Text("Jetzt · " + zeile.jetzt)
                        Text(zeile.herkunft).font(.callout)
                    }
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(Text(zeile.feld + ". Zuerst " + zeile.vorher + ". Jetzt " + zeile.jetzt + ". " + zeile.herkunft))
                    .accessibilityIdentifier("bau-vergleich-\(zeile.id)")
                }
            }
        }
    }

    @ViewBuilder private func bericht(_ probe: Bauatelier.Probe) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(probe.text).font(.title2.bold()).accessibilityIdentifier("bau-ergebnis")
                .accessibilityFocused($fokus, equals: .bericht).id(Ort.bericht)
            Text(probe.herkunft).font(.callout)
            if let i = probe.prüfstelle {
                Text("Schau noch einmal bei «" + runde.felder[i].titel + "».")
                    .font(.headline).accessibilityIdentifier("bau-pruefstelle")
            }
            gegenprobe()
            Text(runde.frage)
            vorlesen("Vergleich hören", [probe.text, probe.herkunft, runde.änderung, runde.frage]
                .compactMap { $0 }.joined(separator: " "))
            if !runde.fertig {
                Button(probe.passt ? "Einen anderen Weg ausprobieren" : "Den Plan überarbeiten") {
                    zeige(.feld(probe.prüfstelle ?? 0))
                }.frame(minHeight: 44).accessibilityIdentifier("bau-ueberarbeiten")
                Text("Wenn du magst, erzähle hier von deinem Versuch. Die Notiz bleibt nur bei diesem Plan.")
                    .font(.callout)
                ForEach(Bauatelier.Notiz.allCases, id: \.self) { n in
                    let gewählt = n == runde.notiz
                    Button { runde.berichten(gewählt ? nil : n) } label: {
                        Label(n.rawValue, systemImage: gewählt ? "checkmark.circle.fill" : "circle")
                            .frame(minHeight: 44).multilineTextAlignment(.leading)
                    }.accessibilityAddTraits(gewählt ? .isSelected : [])
                }
            }
            if let n = runde.notiz { Text("Deine eigene Angabe · " + n.rawValue).font(.headline) }
            Text("Hier sehen wir deinen Plan. Was du gebaut hast und wie gut es hält, kann die App nicht prüfen.")
                .font(.callout)
        }
        .padding(16).frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 18))
        if runde.fertig {
            Button("Noch einmal planen") {
                if let neu = Bauatelier(klasse: runde.klasse) { runde = neu }
                zeige(.oben)
            }.buttonStyle(.borderedProminent).controlSize(.large)
            .accessibilityIdentifier("bau-neustart")
        } else {
            Button(runde.zweite ? "Runde abschliessen" : "Einen neuen Auftrag lösen") {
                runde.weiter()
                zeige(.oben)
            }
            .buttonStyle(.borderedProminent).controlSize(.large)
            .accessibilityIdentifier("bau-weiter")
        }
    }

    @ViewBuilder private func vorlesen(_ titel: String, _ text: String) -> some View {
        Button {
            guard phase == .active, let stimme else { return }
            fehler = false
            ton.sprich(text, stimmenID: stimme) { fehler = true }
        } label: {
            ZStack(alignment: .leading) {
                Label(titel, systemImage: "speaker.wave.2").hidden().accessibilityHidden(true)
                Label("Kein Ton", systemImage: "speaker.slash").hidden().accessibilityHidden(true)
                if fehler || (gesucht && stimme == nil) {
                    Label("Kein Ton", systemImage: "speaker.slash")
                } else {
                    Label(titel, systemImage: "speaker.wave.2")
                }
            }.font(.body).frame(minHeight: 44)
        }
        .disabled(phase != .active || stimme == nil)
        .accessibilityLabel(Text(titel))
        .accessibilityHint(Text(fehler ? "Wiedergabe erneut versuchen." : stimme != nil ? "" : gesucht ? "Keine Stimme gefunden." : "Die Stimme wird gesucht."))
    }

    private func zeige(_ ort: Ort) {
        ton.stoppe()
        ziel = ort
        wechsel += 1
    }
}
/// Alle Symbole haben dieselbe Benennung wie die Tasten. Bei der Hülle
/// zeigt der Blick von aussen nur die Kanten. Der Plan benennt das Verfahren.
private struct Bauzeichnung: View {
    let runde: Bauatelier
    @Environment(\.horizontalSizeClass) private var breite
    @Environment(\.dynamicTypeSize) private var grösse
    private var werte: [Int?] { runde.wahl }

    @ViewBuilder var body: some View {
        switch runde.klasse {
        case 1:
            let form = breite == .compact || grösse.isAccessibilitySize
                ? AnyLayout(VStackLayout(spacing: 12))
                : AnyLayout(HStackLayout(spacing: 12))
            form {
                ForEach(0..<2, id: \.self) { i in
                    let breite: CGFloat = werte[i] == 1 ? 100 : werte[i] == 2 ? 68 : 32
                    VStack(spacing: 0) {
                        Image(systemName: werte[2] == i ? "checkmark.circle.fill" : "circle.dotted")
                            .font(.headline).padding(.bottom, 6)
                        Image(systemName: "star.fill").resizable().scaledToFit()
                            .frame(width: 32, height: 32).foregroundStyle(.orange)
                            .frame(width: 58, height: 44).background(.orange.opacity(0.14), in: RoundedRectangle(cornerRadius: 6))
                        Rectangle().fill(.secondary).frame(width: 6, height: 36)
                        if werte[i] == nil { Image(systemName: "questionmark.circle") }
                        else { Capsule().fill(.blue).frame(width: breite, height: 7) }
                        Capsule().fill(.secondary).frame(width: runde.zweite ? 82 : 116, height: 5)
                        Text("\(i + 1)").font(.headline).padding(.top, 6)
                    }.frame(maxWidth: .infinity)
                }
            }
            .accessibilityHidden(true)
        case 2:
            VStack(spacing: 0) {
                kante(runde.aussenansicht[1])
                ZStack {
                    Rectangle().fill(.blue.opacity(0.1))
                    RoundedRectangle(cornerRadius: 6)
                        .fill(Color(uiColor: .secondarySystemGroupedBackground))
                        .padding(12).overlay {
                            Image(systemName: "envelope").resizable().scaledToFit().frame(width: 58, height: 50)
                        }
                    HStack { Rectangle().frame(width: 6); Spacer(); Rectangle().frame(width: 6) }.foregroundStyle(.blue)
                }.frame(height: 106)
                kante(runde.aussenansicht[0])
            }
            .frame(maxWidth: 200)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Von vorne. Boden " + randtext(runde.aussenansicht[0]) + ", Deckel " + randtext(runde.aussenansicht[1]))
            .accessibilityIdentifier("bau-huelle")
        case 3:
            band("Erste Reihe", runde.obererFaden)
            band("Andere Gruppe", runde.fremderFaden)
            band("Meine zweite Reihe", werte)
        case 4:
            HStack(spacing: 0) {
                rad(werte[0])
                if runde.zweite { rad(nil) }
                if werte[1] == 0 { Spacer().frame(width: 32) }
                if werte[1] == nil { Image(systemName: "questionmark").frame(width: 22) }
                rad(werte[2])
            }
            .frame(maxWidth: 310).accessibilityHidden(true)
            Text("Die Pfeile zeigen deine Vermutung.").font(.callout)
        case 5:
            let form = breite == .compact || grösse.isAccessibilitySize
                ? AnyLayout(VStackLayout(spacing: 4))
                : AnyLayout(HStackLayout(spacing: 8))
            VStack(spacing: 3) {
                ForEach(0..<3, id: \.self) { reihe in
                    let a = werte[0] == reihe
                    let b = werte[2] == reihe
                    form {
                        if a { tasche("A", werte[1]) }
                        if a && b { Image(systemName: "exclamationmark.triangle.fill") }
                        if b { tasche("B", werte[3]) }
                        if !a && !b { Text("Frei").foregroundStyle(.secondary) }
                    }
                    .font(.headline).frame(maxWidth: .infinity, minHeight: 48)
                    .background(a && b ? Color.orange.opacity(0.2) : Color.teal.opacity(0.15))
                }
            }
            .frame(maxWidth: 320)
            .accessibilityHidden(true)
        default:
            ForEach(runde.proben.indices, id: \.self) { i in
                let probe = runde.proben[i]
                let weg = runde.felder[1].werte[i]
                VStack(alignment: .leading, spacing: 6) {
                    Label(weg, systemImage: werte[1] == i ? "checkmark.circle.fill" : "circle")
                        .font(.headline)
                    Text(probe.text).font(.callout)
                    ProgressView(value: Double(probe.runden), total: 25)
                        .tint(.teal).accessibilityHidden(true)
                }
                .accessibilityElement(children: .combine)
            }
        }
    }

    private func randtext(_ rand: Bauatelier.Rand) -> String {
        switch rand {
        case .unbekannt: "noch frei"
        case .offen: "offen"
        case .zu: "geschlossen"
        }
    }

    @ViewBuilder private func kante(_ rand: Bauatelier.Rand) -> some View {
        switch rand {
        case .unbekannt: Image(systemName: "questionmark.circle").frame(height: 24)
        case .offen: Text("Offen").font(.callout.bold()).frame(minHeight: 24)
        case .zu: Rectangle().fill(.blue).frame(height: 7)
        }
    }

    private func band(_ titel: String, _ streifen: [Int?]) -> some View {
        let zeile = streifen.map { $0 == nil ? "frei" : $0 == 0 ? "darüber" : "darunter" }.joined(separator: ", ")
        return VStack(alignment: .leading, spacing: 5) {
            Text(titel).font(.headline)
            HStack(spacing: 0) {
                ForEach(streifen.indices, id: \.self) { i in
                    ZStack {
                        if let wert = streifen[i] {
                            RoundedRectangle(cornerRadius: 3).fill(.blue).frame(width: 18, height: 44)
                            Rectangle().fill(.orange).frame(height: 15).zIndex(wert == 0 ? 1 : -1)
                        } else {
                            Image(systemName: "questionmark.circle")
                        }
                    }.frame(maxWidth: .infinity, minHeight: 44)
                }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(titel + ". " + zeile))
    }

    private func rad(_ richtung: Int?) -> some View {
        let pfeil = richtung == 0 ? "arrow.clockwise" : richtung == 1 ? "arrow.counterclockwise" : richtung == 2 ? "pause.fill" : "questionmark"
        return Image(systemName: "gearshape.fill")
            .resizable().scaledToFit().foregroundStyle(.teal)
            .overlay {
                GeometryReader { geo in
                    Image(systemName: pfeil).resizable().scaledToFit().padding(5)
                        .frame(width: geo.size.width * 0.55, height: geo.size.width * 0.55)
                        .background(Color(uiColor: .secondarySystemGroupedBackground), in: Circle())
                        .position(x: geo.size.width / 2, y: geo.size.height / 2)
                }
            }
    }

    private func tasche(_ name: String, _ richtung: Int?) -> some View {
        Label(name, systemImage: richtung == 0 ? "arrow.up" : richtung == 1 ? "arrow.down" : "questionmark")
    }
}
