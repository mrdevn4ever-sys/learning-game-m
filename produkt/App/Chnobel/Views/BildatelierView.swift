import SwiftUI
import TaskEngine

@MainActor
struct BildatelierView: View {
    let klasse: Int

    var body: some View {
        if let start = Bildatelier(klasse: klasse) {
            Ateliertisch(atelier: start).id(klasse)
        } else {
            Text("Wähle eine Klasse von 1 bis 6.")
        }
    }
}

@MainActor
private struct Ateliertisch: View {
    @State private var atelier: Bildatelier
    @State private var form = Bildatelier.Form.blatt
    @State private var farbe = Bildatelier.Farbe.see
    @State private var spiegeln = false
    @State private var vorne = false
    @State private var radieren = false
    @State private var ton = Vorleseauftrag()
    @State private var stimme: String?
    @State private var gesucht = false
    @State private var tonFehlt = false
    @AccessibilityFocusState private var fokus: Ziel?
    @Environment(\.scenePhase) private var phase
    @Environment(\.dismiss) private var schliessen

    init(atelier: Bildatelier) { _atelier = State(initialValue: atelier) }

    private enum Ziel: Hashable { case auftrag, tafel, hilfe, vergleich }
    private var waagrecht: Bool { atelier.klasse == 4 && atelier.zweite }
    private var richtung: String { waagrecht ? "Oben und unten tauschen" : "Links und rechts tauschen" }
    private var auswahl: String {
        if radieren { return "Radierer · Tippe auf ein Teil, um es wegzunehmen." }
        var titel = form.rawValue + " · " + farbe.rawValue + " mit " + farbe.zeichen
        if spiegeln { titel += " · gespiegelt" }
        if atelier.klasse == 5 { titel += vorne ? " · vorne" : " · hinten" }
        return titel
    }

    var body: some View {
        ScrollViewReader { scroll in
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    auftrag
                    palette
                    tafel
                    aktionen(scroll)
                    if let vergleich = atelier.vergleich {
                        ergebnis(vergleich, scroll)
                    }
                    hilfe(scroll)
                    Text("Dein Bild bleibt nur auf dieser Seite. Beim Verlassen wird es geschlossen.")
                        .font(.callout).foregroundStyle(.secondary)
                }
                .frame(maxWidth: 620, alignment: .leading)
                .padding(.horizontal, 16).padding(.vertical, 20).frame(maxWidth: .infinity)
            }
        }
        .background(Color(uiColor: .systemGroupedBackground))
        .navigationTitle("Bildatelier")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button { ton.stoppe() } label: { Label("Ton stoppen", systemImage: "stop.circle") }
            }
        }
        .task {
            let stimmID = await ton.stimme(für: ["de-CH", "de-DE"])
            guard !Task.isCancelled else { return }
            stimme = stimmID
            gesucht = true
        }
        .onDisappear { ton.stoppe() }
        .onChange(of: phase) { if phase != .active { ton.stoppe() } }
    }

    private var auftrag: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(atelier.angebot.titel).font(.title.bold())
                .accessibilityAddTraits(.isHeader)
                .accessibilityFocused($fokus, equals: .auftrag).id(Ziel.auftrag)
            Label(atelier.zweite ? "Bild 2 von 2" : "Bild 1 von 2", systemImage: "square.on.square")
                .font(.headline).foregroundStyle(.secondary)
            Text(atelier.auftrag).font(.title3).accessibilityIdentifier("bild-auftrag")
            Text("Wähle eine Form und eine Farbe. Tippe dann auf dein Blatt.")
            vorlesen("Auftrag hören", atelier.auftrag + " Wähle eine Form und eine Farbe. Tippe dann auf dein Blatt.")
            if gesucht && stimme == nil {
                Text("Hier fehlt eine Stimme. Du kannst den Text mit jemandem lesen.").font(.callout)
            } else if tonFehlt { Tonhinweis() }
        }
    }

    private var palette: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Deine Stempel").font(.headline).accessibilityAddTraits(.isHeader)
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 118), spacing: 8)], spacing: 8) {
                ForEach(Bildatelier.Form.allCases, id: \.self) { motiv in
                    let an = !radieren && form == motiv
                    Button {
                        form = motiv
                        radieren = false
                    } label: {
                        VStack(spacing: 4) {
                            Druckbild(form: motiv, farbe: farbe, gespiegelt: spiegeln, waagrecht: waagrecht)
                                .frame(width: 44, height: 44)
                            Text(motiv.rawValue).font(.body.bold()).fixedSize(horizontal: false, vertical: true)
                        }
                        .frame(maxWidth: .infinity).padding(6)
                        .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16))
                        .overlay { RoundedRectangle(cornerRadius: 16).stroke(an ? Color.accentColor : .clear, lineWidth: 3) }
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(motiv.rawValue)
                    .accessibilityAddTraits(an ? .isSelected : [])
                    .accessibilityIdentifier("bild-form-" + motiv.rawValue)
                }
            }
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 118), spacing: 8)], spacing: 8) {
                ForEach(Bildatelier.Farbe.allCases, id: \.self) { tonwert in
                    let an = !radieren && farbe == tonwert
                    Button {
                        farbe = tonwert
                        radieren = false
                    } label: {
                        VStack(spacing: 3) {
                            HStack(spacing: 6) {
                                Bildmarke(farbe: tonwert).frame(width: 14, height: 14)
                                Text(tonwert.zeichen).font(.callout)
                            }
                            Text(tonwert.rawValue).font(.body.bold())
                        }
                        .fixedSize(horizontal: false, vertical: true)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity, minHeight: 44).padding(6)
                        .background(tonwert.druckfarbe, in: RoundedRectangle(cornerRadius: 16))
                        .overlay { RoundedRectangle(cornerRadius: 13).inset(by: 4).stroke(an ? Color.white : .clear, lineWidth: 2) }
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(tonwert.rawValue + " mit " + tonwert.zeichen)
                    .accessibilityAddTraits(an ? .isSelected : [])
                    .accessibilityIdentifier("bild-farbe-" + tonwert.rawValue)
                }
            }
            if atelier.klasse == 4 {
                Toggle(richtung, isOn: $spiegeln)
                    .onChange(of: spiegeln) { radieren = false }
                    .frame(minHeight: 44).accessibilityIdentifier("bild-spiegeln")
            }
            if atelier.klasse == 5 {
                Toggle("Vorne auf eine Form stempeln", isOn: $vorne)
                    .onChange(of: vorne) { radieren = false }
                    .frame(minHeight: 44).accessibilityIdentifier("bild-vorne")
                Text(vorne ? "Tippe auf ein gefülltes Feld. Freie Felder brauchen erst eine hintere Form."
                           : "Setze zuerst die hinteren Formen. Für die nächste Schicht wählst du «Vorne».")
                    .font(.callout)
            }
        }
    }

    private var tafel: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(auswahl).font(.headline)
                .accessibilityFocused($fokus, equals: .tafel).id(Ziel.tafel)
                .accessibilityIdentifier("bild-werkzeug")
            VStack(spacing: 3) {
                ForEach(0..<4, id: \.self) { y in
                    if waagrecht && y == 2 { trennlinie.frame(height: 3) }
                    HStack(spacing: 3) {
                        ForEach(0..<4, id: \.self) { x in
                            if x == 2 && (atelier.klasse == 6 || (atelier.klasse == 4 && !waagrecht)) {
                                trennlinie.frame(width: 3)
                            }
                            zelle(4 * y + x)
                        }
                    }
                }
            }
            .padding(8)
            .background(Color(red: 0.85, green: 0.78, blue: 0.64), in: RoundedRectangle(cornerRadius: 15))
            .frame(maxWidth: 404)
            .frame(maxWidth: .infinity)
            vorlesen("Werkzeug hören", auswahl)
            Text(atelier.herkunft.rawValue).font(.callout).accessibilityIdentifier("bild-herkunft")
        }
    }

    private var trennlinie: some View {
        Color(red: 0.19, green: 0.17, blue: 0.26).accessibilityHidden(true)
    }

    private func zelle(_ i: Int) -> some View {
        let feld = atelier.bild[i]
        let leer = feld == nil
        let gesperrt = leer && (radieren || vorne)
        let hinweis = radieren ? "Oberstes Teil entfernen" : vorne ? "Vorne auf eine Form setzen" : "Hier stempeln"
        return Button {
            ton.stoppe()
            if radieren {
                atelier.entfernen(i)
                if atelier.bild.isEmpty { vorne = false; radieren = false }
            }
            else { atelier.setzen(i, form: form, farbe: farbe, gedreht: spiegeln, vorne: vorne) }
        } label: {
            RoundedRectangle(cornerRadius: 8)
                .fill(Color(red: 1, green: 0.98, blue: 0.92))
                .aspectRatio(1, contentMode: .fit)
                .overlay {
                    if let feld {
                        Kachel(feld: feld, waagrecht: waagrecht)
                    } else {
                        Circle().fill(.black.opacity(0.16)).frame(width: 4, height: 4)
                    }
                }
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain).disabled(gesperrt)
        .accessibilityLabel("Zeile \(i / 4 + 1), Spalte \(i % 4 + 1)")
        .accessibilityValue(wortlaut(feld))
        .accessibilityHint(gesperrt ? "Hier fehlt die hintere Form." : (hinweis + ". " + auswahl))
        .accessibilityIdentifier("bild-feld-\(i)")
    }

    private func wortlaut(_ feld: Bildatelier.Feld?) -> String {
        guard let feld else { return "Leer" }
        func text(_ teil: Bildatelier.Stempel) -> String {
            var s = teil.form.rawValue + ", " + teil.farbe.rawValue + " mit " + teil.farbe.zeichen
            if teil.gedreht { s += ", gespiegelt" }
            if teil.vorgegeben { s += ", Vorlage" }
            return s
        }
        if let vorne = feld.vorne { return "Hinten " + text(feld.hinten) + ". Vorne " + text(vorne) }
        return text(feld.hinten)
    }

    @ViewBuilder private func aktionen(_ scroll: ScrollViewProxy) -> some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 158), spacing: 8)], spacing: 8) {
            Button {
                ton.stoppe()
                atelier.zurück()
                if atelier.bild.isEmpty { vorne = false }
            } label: {
                Label("Rückgängig", systemImage: "arrow.uturn.backward").frame(minHeight: 44)
            }
            .disabled(!atelier.kannZurück).accessibilityIdentifier("bild-rueckgaengig")
            Button { radieren.toggle() } label: {
                Label(radieren ? "Stempeln" : "Radierer", systemImage: radieren ? "paintbrush" : "eraser")
                    .frame(minHeight: 44)
            }
            .accessibilityIdentifier("bild-radieren")
            Button { ton.stoppe(); atelier.leeren(); radieren = false; vorne = false } label: {
                Label("Leeres Blatt", systemImage: "rectangle").frame(minHeight: 44)
            }.disabled(atelier.bild.isEmpty).accessibilityIdentifier("bild-leeren")
        }
        Button("Bild vergleichen") {
            atelier.prüfen()
            zeigen(.vergleich, scroll)
        }
        .buttonStyle(.borderedProminent).controlSize(.large)
        .accessibilityIdentifier("bild-pruefen")
    }

    private func ergebnis(_ wert: Bildatelier.Vergleich, _ scroll: ScrollViewProxy) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(wert.text).font(.title3.bold()).accessibilityIdentifier("bild-ergebnis")
                .accessibilityFocused($fokus, equals: .vergleich).id(Ziel.vergleich)
            if wert.stand != .leer {
                Text(wert.herkunft.rawValue)
                if wert.vorlageGeöffnet { Text("Vor dem Vergleich war die Vorlage offen.") }
                if wert.hilfen > 0 { Text("Vor dem Vergleich war eine Hilfe offen.") }
                if wert.nachRückmeldung { Text("Dies ist ein weiterer Vergleich.") }
                Text(atelier.gespräch)
                vorlesen("Vergleich hören", wert.text + " " + wert.herkunft.rawValue + " " + atelier.gespräch)
            }
            Button("Zur Bildfläche") { zeigen(.tafel, scroll) }.frame(minHeight: 44)
            if wert.stand != .leer {
                Button(atelier.zweite ? "Atelier schliessen" : "Zweites Bild beginnen") {
                    ton.stoppe()
                    if atelier.zweite { schliessen() }
                    else {
                        atelier.weiter()
                        zurücksetzen()
                        zeigen(.auftrag, scroll)
                    }
                }
                .buttonStyle(.borderedProminent).controlSize(.large)
                .accessibilityIdentifier("bild-weiter")
            }
        }
        .padding(16).frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 18))
    }

    @ViewBuilder private func hilfe(_ scroll: ScrollViewProxy) -> some View {
        if atelier.hilfen < 2 {
            Button(atelier.hilfen == 0 ? "Gib mir einen Tipp" : "Zeige mir den Anfang") {
                atelier.helfen()
                zeigen(.hilfe, scroll)
            }
            .frame(minHeight: 44).accessibilityIdentifier("bild-hilfe")
        }
        if atelier.hilfen > 0 {
            let text = atelier.tipp + (atelier.hilfen == 2 ? "\n\n" + atelier.teilschritt : "")
            Text(text).accessibilityFocused($fokus, equals: .hilfe).id(Ziel.hilfe)
            vorlesen("Hilfe hören", text)
        }
        Text("Die Vorlage zeigt einen möglichen Weg. Mit «Rückgängig» holst du dein Bild zurück.")
            .font(.callout)
        Button {
            atelier.vorlageLaden()
            zurücksetzen()
            zeigen(.tafel, scroll)
        } label: {
            Label("Vorlage laden", systemImage: "square.on.square").frame(minHeight: 44)
        }.accessibilityIdentifier("bild-vorlage")
    }

    private func zurücksetzen() {
        vorne = false
        spiegeln = false
        radieren = false
        form = .blatt
        farbe = .see
    }

    @ViewBuilder private func vorlesen(_ titel: String, _ text: String) -> some View {
        if let stimme {
            Button {
                guard phase == .active else { return }
                tonFehlt = false
                ton.sprich(text, stimmenID: stimme) { tonFehlt = true }
            } label: { Label(titel, systemImage: "speaker.wave.2").frame(minHeight: 44) }
        }
    }

    private func zeigen(_ ziel: Ziel, _ scroll: ScrollViewProxy) {
        ton.stoppe()
        Task { @MainActor in
            await Task.yield()
            guard phase == .active else { return }
            scroll.scrollTo(ziel, anchor: .top)
            fokus = ziel
        }
    }
}

private extension Bildatelier.Farbe {
    var druckfarbe: Color {
        switch self {
        case .see: Color(red: 0.02, green: 0.35, blue: 0.59)
        case .mohn: Color(red: 0.75, green: 0.16, blue: 0.18)
        case .wald: Color(red: 0.02, green: 0.40, blue: 0.30)
        case .nacht: Color(red: 0.42, green: 0.23, blue: 0.57)
        }
    }
}

private struct Kachel: View {
    let feld: Bildatelier.Feld
    let waagrecht: Bool

    var body: some View {
        GeometryReader { geo in
            let seite = min(geo.size.width, geo.size.height)
            if let teil = feld.vorne {
                // Die Eckmarken bleiben unabhängig vom Umriss der zweiten Form sichtbar.
                papier(feld.hinten, seite: seite, vorne: false)
                papier(teil, seite: seite, vorne: true)
            } else {
                Druckbild(form: feld.hinten.form, farbe: feld.hinten.farbe,
                          gespiegelt: feld.hinten.gedreht, waagrecht: waagrecht)
                    .frame(width: seite * 0.92, height: seite * 0.92)
                    .position(x: seite * 0.5, y: seite * 0.5)
            }
        }
    }

    private func papier(_ teil: Bildatelier.Stempel, seite: CGFloat, vorne: Bool) -> some View {
        let mitte = seite * (vorne ? 0.625 : 0.375)
        return Druckbild(form: teil.form, farbe: teil.farbe, gespiegelt: false, waagrecht: false)
            .frame(width: seite * 0.73, height: seite * 0.73)
            .overlay(alignment: vorne ? .bottomTrailing : .topLeading) {
                Bildmarke(farbe: teil.farbe)
                    .frame(width: seite * 0.13, height: seite * 0.13)
                    .padding(seite * 0.035).background(teil.farbe.druckfarbe, in: Circle())
            }
            .position(x: mitte, y: mitte)
    }
}

private struct Druckbild: View {
    let form: Bildatelier.Form
    let farbe: Bildatelier.Farbe
    let gespiegelt: Bool
    let waagrecht: Bool

    private var punkt: CGPoint {
        switch form {
        case .blatt: CGPoint(x: 0.5, y: 0.49)
        case .fisch: CGPoint(x: 0.56, y: 0.5)
        case .segel: CGPoint(x: 0.35, y: 0.52)
        case .vogel: CGPoint(x: 0.52, y: 0.61)
        }
    }

    var body: some View {
        GeometryReader { geo in
            let seite = min(geo.size.width, geo.size.height)
            Druckform(motiv: form).fill(farbe.druckfarbe)
            Bildmarke(farbe: farbe)
                .frame(width: 0.19 * seite, height: 0.19 * seite)
                .position(x: punkt.x * seite, y: punkt.y * seite)
        }
        .scaleEffect(x: gespiegelt && !waagrecht ? -1 : 1, y: gespiegelt && waagrecht ? -1 : 1)
        .accessibilityHidden(true)
    }
}

private struct Bildmarke: View {
    let farbe: Bildatelier.Farbe

    var body: some View {
        Group {
            switch farbe {
            case .see: Circle().fill(.white)
            case .mohn: Capsule().fill(.white).scaleEffect(x: 1, y: 0.4)
            case .wald: Circle().strokeBorder(.white, lineWidth: 2)
            case .nacht:
                ZStack {
                    Capsule().fill(.white).scaleEffect(x: 1, y: 0.32)
                    Capsule().fill(.white).scaleEffect(x: 0.32, y: 1)
                }
            }
        }.accessibilityHidden(true)
    }
}

/// Eigene Silhouetten. Jede Form ist in beiden Richtungen asymmetrisch.
private struct Druckform: Shape {
    let motiv: Bildatelier.Form

    func path(in rect: CGRect) -> Path {
        var p = Path()
        func punkt(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
            CGPoint(x: rect.minX + x * rect.width / 100, y: rect.minY + y * rect.height / 100)
        }
        switch motiv {
        case .blatt:
            p.move(to: punkt(15, 82))
            p.addCurve(to: punkt(90, 6), control1: punkt(7, 23), control2: punkt(46, 12))
            p.addCurve(to: punkt(22, 85), control1: punkt(94, 57), control2: punkt(80, 87))
            p.addLine(to: punkt(10, 95))
            p.addLine(to: punkt(6, 90))
        case .fisch:
            p.move(to: punkt(26, 44))
            p.addLine(to: punkt(2, 24))
            p.addLine(to: punkt(6, 76))
            p.addLine(to: punkt(26, 57))
            p.addQuadCurve(to: punkt(96, 48), control: punkt(63, 100))
            p.addQuadCurve(to: punkt(62, 24), control: punkt(81, 29))
            p.addLine(to: punkt(44, 6))
            p.addLine(to: punkt(40, 29))
            p.addQuadCurve(to: punkt(26, 44), control: punkt(30, 32))
        case .segel:
            p.move(to: punkt(4, 72))
            p.addLine(to: punkt(97, 72))
            p.addLine(to: punkt(74, 92))
            p.addLine(to: punkt(23, 92))
            p.closeSubpath()
            p.move(to: punkt(51, 4))
            p.addLine(to: punkt(51, 67))
            p.addLine(to: punkt(9, 67))
            p.closeSubpath()
            p.move(to: punkt(56, 18))
            p.addLine(to: punkt(56, 67))
            p.addLine(to: punkt(87, 67))
        case .vogel:
            p.move(to: punkt(4, 63))
            p.addLine(to: punkt(35, 59))
            p.addQuadCurve(to: punkt(17, 10), control: punkt(18, 42))
            p.addQuadCurve(to: punkt(66, 43), control: punkt(55, 18))
            p.addCurve(to: punkt(89, 38), control1: punkt(70, 28), control2: punkt(83, 26))
            p.addLine(to: punkt(99, 44))
            p.addLine(to: punkt(88, 49))
            p.addCurve(to: punkt(39, 77), control1: punkt(82, 77), control2: punkt(61, 96))
            p.addLine(to: punkt(15, 85))
        }
        p.closeSubpath()
        return p
    }
}
