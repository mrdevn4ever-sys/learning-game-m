import SwiftUI
import TaskEngine

/// Zusatzversuch zur Lernseite, unabhängig von Spielrunde und Lernjournal.
struct FachwerkstattView: View {
    let lektion: Lernlektion
    let teil: Lernseite.Teil
    @State private var plan: [Int: Int] = [:]
    @State private var ergebnis: Fachversuch.Ergebnis = .offen
    @AccessibilityFocusState private var rückmeldung: Bool

    var body: some View {
        if let versuch = Fachversuch.für(lektion.id, teil: teil) {
            VStack(alignment: .leading, spacing: 14) {
                Label("Probier es hier aus", systemImage: "hand.tap").font(.headline)
                Text(versuch.auftrag).font(.title3)
                vorschau(versuch)
                ForEach(versuch.felder.indices, id: \.self) { i in
                    feld(versuch.felder[i], i)
                }
                switch ergebnis {
                case .offen:
                    Text("Gewählt: \(plan.count) von \(versuch.felder.count)")
                        .foregroundStyle(.secondary)
                case .überdenken(let i):
                    Label("Prüfe «\(versuch.felder[i].titel)» noch einmal. Passt die Wahl zum bisherigen Plan?",
                          systemImage: "arrow.counterclockwise")
                        .accessibilityFocused($rückmeldung)
                case .passend(let grund):
                    Label("Dein Plan passt. \(grund)", systemImage: "checkmark.circle")
                        .accessibilityFocused($rückmeldung)
                }
                Button("Plan prüfen") {
                    ergebnis = versuch.prüfen(plan)
                    rückmeldung = true
                }
                .buttonStyle(.borderedProminent)
                .frame(minHeight: 44)
                .disabled(plan.count != versuch.felder.count)
                .accessibilityIdentifier("werkstatt-pruefen")
                Button("Plan leeren") {
                    plan.removeAll()
                    ergebnis = .offen
                }
                .frame(minHeight: 44).disabled(plan.isEmpty)
                .accessibilityIdentifier("werkstatt-leeren")
            }
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(18).background(.background, in: RoundedRectangle(cornerRadius: 18))
            .accessibilityIdentifier("fachwerkstatt")
        }
    }

    private func feld(_ feld: Fachversuch.Feld, _ i: Int) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(feld.titel).font(.headline)
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 112), spacing: 8)], alignment: .leading) {
                ForEach(feld.auswahl.indices, id: \.self) { j in
                    let aktiv = plan[i] == j
                    Button {
                        plan[i] = j
                        ergebnis = .offen
                    } label: {
                        Label(feld.auswahl[j], systemImage: aktiv ? "checkmark.circle.fill" : "circle")
                            .fixedSize(horizontal: false, vertical: true)
                            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                    }
                    .buttonStyle(.bordered)
                    .accessibilityLabel("\(feld.titel), \(feld.auswahl[j])")
                    .accessibilityAddTraits(aktiv ? .isSelected : [])
                    .accessibilityIdentifier("werkstatt-\(i)-\(j)")
                }
            }
        }
    }

    @ViewBuilder private func vorschau(_ versuch: Fachversuch) -> some View {
        if let bild = Fachvorschau.für(lektion.id, teil: teil, plan: plan) {
            Werkstattbild(bild: bild)
        } else {
            weitereVorschau(versuch)
        }
    }

    @ViewBuilder private func weitereVorschau(_ versuch: Fachversuch) -> some View {
        switch lektion.id {
        case "gestalten-2-bildteil-v2":
            HStack {
                ForEach(0..<2, id: \.self) { i in
                    ZStack(alignment: .bottom) {
                        if let wahl = plan[i] {
                            Circle().fill(.orange).frame(width: 34, height: 34)
                                .offset(x: teil == .mitmachen ? (wahl == 0 ? -18 : 18) : 0,
                                        y: teil == .selbst && wahl == 1 ? -19 : -58)
                        }
                        RoundedRectangle(cornerRadius: 7).fill(.green).frame(height: 36)
                    }
                    .frame(maxWidth: .infinity, minHeight: 100, alignment: .bottom)
                    .background(.blue.opacity(0.12), in: RoundedRectangle(cornerRadius: 8))
                }
            }
            .accessibilityHidden(true)
        case "gestalten-6-perspektive-v2":
            ZStack {
                Circle().fill(.orange)
                    .frame(width: plan[0] == 0 ? 95 : 60, height: plan[0] == 0 ? 95 : 60)
                    .offset(x: -22).zIndex(plan[1] == 0 ? 1 : 0)
                Rectangle().fill(.blue)
                    .frame(width: plan[0] == 1 ? 95 : 60, height: plan[0] == 1 ? 95 : 60)
                    .offset(x: 22)
            }
            .frame(maxWidth: .infinity, minHeight: 110)
            .accessibilityHidden(true)
        case "sport-6-teilung-v2":
            zonen
        case "sport-1-richtung-v2":
            bahnen
        case "sport-1-punkte-v2":
            ziellinien
        case "technik-5-muster-v2":
            zuschnitt
        case "informatik-1-muster-v2", "informatik-4-pixel-v2", "musik-1-paar-v2",
             "sport-5-rhythmus-v2":
            if versuch.felder.count > 2 {
                HStack(spacing: 4) {
                    ForEach(versuch.felder.indices, id: \.self) { i in
                        Group {
                            if let wahl = plan[i] {
                                marke(wahl)
                            } else {
                                Image(systemName: "questionmark")
                            }
                        }
                        .frame(maxWidth: .infinity, minHeight: 45)
                        .background(Color.accentColor.opacity(0.09), in: RoundedRectangle(cornerRadius: 5))
                    }
                }
                .accessibilityHidden(true)
            }
        default: EmptyView()
        }
    }

    @ViewBuilder private func marke(_ wahl: Int) -> some View {
        switch lektion.id {
        case "informatik-1-muster-v2":
            let zeichen = teil == .mitmachen ? ["heart.fill", "leaf.fill"] : ["circle.fill", "star.fill"]
            Image(systemName: zeichen[wahl])
        case "informatik-4-pixel-v2":
            Image(systemName: wahl == 0 ? "square" : "square.fill")
        case "musik-1-paar-v2":
            Image(systemName: wahl == 0 ? "music.note" : "speaker.slash")
        case "sport-5-rhythmus-v2":
            Image(systemName: "shoeprints.fill").font(wahl == 0 ? .caption : .title)
        default: EmptyView()
        }
    }

    private var bahnen: some View {
        HStack(spacing: 16) {
            ForEach(0..<(teil == .mitmachen ? 2 : 1), id: \.self) { bild in
                HStack(spacing: 6) {
                    ForEach(0..<2, id: \.self) { bahn in
                        let blockiert = teil == .mitmachen ? bahn == bild : plan[0] != bahn
                        let gewählt = plan[teil == .mitmachen ? bild : 1] == bahn
                        VStack {
                            Image(systemName: "flag.fill")
                            Image(systemName: blockiert ? "shippingbox.fill" : "arrow.up")
                                .foregroundStyle(blockiert ? Color.orange : Color.primary)
                            Image(systemName: "soccerball").opacity(gewählt ? 1 : 0)
                        }
                        .frame(maxWidth: .infinity, minHeight: 96)
                        .background(Color.accentColor.opacity(0.1), in: RoundedRectangle(cornerRadius: 5))
                        .accessibilityElement(children: .ignore)
                        .accessibilityLabel("Bild \(bild + 1), \(bahn == 0 ? "links" : "rechts"). \(blockiert ? "Kiste" : "Frei"). \(gewählt ? "Ball" : "")")
                    }
                }
            }
        }
    }

    private var ziellinien: some View {
        HStack(spacing: 12) {
            ForEach(0..<2, id: \.self) { bild in
                let linie = teil == .mitmachen ? 0 : (bild == 0 ? 24 : -24)
                ZStack {
                    Rectangle().fill(.primary).frame(height: 3).offset(y: CGFloat(linie))
                    Image(systemName: "soccerball").resizable().scaledToFit()
                        .frame(width: 28, height: 28).background(.background, in: Circle())
                }
                .frame(maxWidth: .infinity, minHeight: 92)
                .background(Color.accentColor.opacity(0.1), in: RoundedRectangle(cornerRadius: 5))
                .overlay(alignment: .topLeading) { Image(systemName: "arrow.up").padding(5) }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("Bild \(bild + 1), Ball \(linie == 0 ? "auf" : (linie > 0 ? "hinter" : "vor")) der Linie.")
            }
        }
    }

    private var zonen: some View {
        let selbst = teil == .selbst
        let deckung = selbst ? (plan[0] == 0 ? 1 : 3) : 4
        let ziele = selbst ? [plan[1] == 0 ? 1 : 4] : plan.values.map { [1, 3, 4][$0] }
        return HStack(spacing: 4) {
            ForEach(1...4, id: \.self) { ort in
                VStack {
                    Text("\(ort)").bold()
                    if ort == 2 { Image(systemName: "soccerball") }
                    if ort == deckung { Image(systemName: "shield.fill") }
                    if ziele.contains(ort) { Image(systemName: "flag.fill") }
                }
                .frame(maxWidth: .infinity, minHeight: 85)
                .background(Color.accentColor.opacity(0.1), in: RoundedRectangle(cornerRadius: 5))
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Ball in Zone 2. Deckung in Zone \(deckung). Ziele: \(ziele.sorted().map { String($0) }.joined(separator: ", ")).")
    }

    private var zuschnitt: some View {
        HStack(spacing: 12) {
            ForEach(0..<(teil == .mitmachen ? 2 : 1), id: \.self) { bild in
                Grid(horizontalSpacing: 3, verticalSpacing: 3) {
                    ForEach(0..<3, id: \.self) { zeile in
                        GridRow {
                            ForEach(0..<3, id: \.self) { spalte in
                                Image(systemName: pfeil(bild, zeile, spalte))
                                    .frame(maxWidth: .infinity, minHeight: 32)
                                    .background(Color.accentColor.opacity(0.08))
                            }
                        }
                    }
                }
            }
        }
        .accessibilityHidden(true)
    }

    private func pfeil(_ bild: Int, _ zeile: Int, _ spalte: Int) -> String {
        if teil == .mitmachen {
            guard let layout = plan[bild] else { return "square" }
            let belegt = layout == 0 ? zeile < 2 && spalte < 2 : zeile != 1 && spalte != 1
            guard belegt else { return "square" }
            let zweiteZeile = layout == 0 ? 1 : 2
            return plan[2] == 1 && zeile == zweiteZeile ? "arrow.down" : "arrow.up"
        }
        let oben = zeile == 0 && (plan[0] == 0 || (plan[0] == 1 && spalte == 0))
        guard oben || (zeile == 1 && plan[1] == spalte) else { return "square" }
        return plan[2] == 0 ? "arrow.down" : "arrow.up"
    }
}

/// Das Bild zeigt auch unvollständige oder widersprüchliche Wahlen.
/// Erst die bestehende Taste «Plan prüfen» gibt eine Rückmeldung.
private struct Werkstattbild: View {
    let bild: Fachvorschau

    var body: some View {
        switch bild {
        case .punktfolge(let folge):
            karte("Punktfolge von links nach rechts", folge.beschreibung,
                  kennung: "werkstatt-punktfolge") {
                punkte(folge)
            }
        case .staffel(let weg):
            karte("Plan der Staffel", weg.beschreibung, kennung: "werkstatt-staffel") {
                laufwege(weg)
            }
        }
    }

    private func karte<Inhalt: View>(_ name: String, _ beschreibung: String, kennung: String,
                                      @ViewBuilder inhalt: () -> Inhalt) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            inhalt()
                .frame(maxWidth: 460)
                .background(.white, in: RoundedRectangle(cornerRadius: 12))
                .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(.secondary))
                .frame(maxWidth: .infinity)
            Text(beschreibung).font(.callout)
                .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(name))
        .accessibilityValue(Text(beschreibung))
        .accessibilityAddTraits(.isImage)
        .accessibilityIdentifier(kennung)
    }

    private func punkte(_ folge: Fachvorschau.Punktfolge) -> some View {
        Canvas { ctx, size in
            ctx.scaleBy(x: size.width / 360, y: size.height / 88)
            let mitte = folge.mitten
            let tinte = Color(red: 0.06, green: 0.18, blue: 0.29)
            // Die Striche unter den Punkten markieren ihre Mitte. Deren
            // Abstände hängen nur von der Zeit ab, nie vom Durchmesser.
            for (i, stärke) in folge.stärken.enumerated() {
                let x = CGFloat(mitte[i] ?? 8) * 40
                if mitte[i] != nil {
                    ctx.fill(Path(CGRect(x: x - 1.5, y: 63, width: 3, height: 12)), with: .color(tinte))
                }
                if let stärke {
                    let r = CGFloat(6 + 4 * stärke.rawValue)
                    let rahmen = CGRect(x: x - r, y: 35 - r, width: 2 * r, height: 2 * r)
                    ctx.fill(Path(ellipseIn: rahmen), with: .color(tinte))
                } else {
                    ctx.draw(Text("?").font(.system(size: 25, weight: .bold)).foregroundColor(tinte),
                             at: CGPoint(x: x, y: 35))
                }
            }
            if folge.schluss == nil {
                var trennung = Path()
                trennung.move(to: CGPoint(x: 260, y: 9))
                trennung.addLine(to: CGPoint(x: 260, y: 79))
                ctx.stroke(trennung, with: .color(tinte), style: StrokeStyle(lineWidth: 2, dash: [5, 4]))
                ctx.draw(Text("?").font(.system(size: 18, weight: .bold)).foregroundColor(tinte),
                         at: CGPoint(x: 320, y: 69))
            }
        }.aspectRatio(360.0 / 88, contentMode: .fit)
    }

    private func laufwege(_ weg: Fachvorschau.Staffel) -> some View {
        Canvas { ctx, size in
            ctx.scaleBy(x: size.width / 360, y: size.height / 156)
            let tinte = Color(red: 0.06, green: 0.18, blue: 0.29)
            let marke = Color(red: 0.59, green: 0.09, blue: 0.30)
            let y: CGFloat = weg.kurve ? 48 : 78
            let start: CGFloat = weg.kurve ? 108 : 78
            let feld = CGRect(x: 204, y: y - 40, width: 90, height: 80)
            ctx.fill(Path(feld), with: .color(.yellow))
            ctx.stroke(Path(feld), with: .color(tinte), lineWidth: 3)

            for versatz: CGFloat in [-17, 17] {
                var bahn = Path()
                bahn.move(to: CGPoint(x: 16, y: start + versatz))
                bahn.addLine(to: CGPoint(x: 110, y: start + versatz))
                bahn.addCurve(to: CGPoint(x: 200, y: y + versatz),
                              control1: CGPoint(x: 152, y: start + versatz),
                              control2: CGPoint(x: 158, y: y + versatz))
                bahn.addLine(to: CGPoint(x: 329, y: y + versatz))
                ctx.stroke(bahn, with: .color(tinte.opacity(0.55)), lineWidth: 3)
            }

            var fahne = Path()
            fahne.move(to: CGPoint(x: 329, y: y + 30))
            fahne.addLine(to: CGPoint(x: 329, y: y - 37))
            fahne.addLine(to: CGPoint(x: 350, y: y - 26))
            fahne.addLine(to: CGPoint(x: 329, y: y - 15))
            ctx.fill(fahne, with: .color(tinte))
            ctx.stroke(fahne, with: .color(tinte), lineWidth: 3)

            let ort: CGFloat = weg.ort == .imFeld ? 249 : 67
            if let wahl = weg.ort {
                let mitte = wahl == .imFeld ? y : start
                let ring = CGRect(x: ort - 18, y: mitte - 30, width: 36, height: 60)
                ctx.stroke(Path(ellipseIn: ring), with: .color(marke), lineWidth: 5)
                ctx.fill(Path(ellipseIn: CGRect(x: ort - 5, y: mitte - 5, width: 10, height: 10)),
                         with: .color(marke))
            }

            if let signal = weg.signal {
                let schild = CGRect(x: 16, y: 16, width: 104, height: 34)
                ctx.fill(Path(roundedRect: schild, cornerRadius: 9), with: .color(tinte))
                ctx.draw(Text(signal.wort).font(.system(size: 20, weight: .bold)).foregroundColor(.white),
                         at: CGPoint(x: schild.midX, y: schild.midY))
            }

            if weg.kurve || weg.richtung != nil {
                // Ohne Ortswahl steht kein Ring auf der Bahn. Bei der
                // Kurve ist die Laufrichtung durch Start und Ziel gegeben.
                let bezug: CGFloat = weg.kurve ? 0 : (weg.ort == nil ? 172 : ort)
                for spur in 0..<2 {
                    let links = !weg.kurve && spur == 1 && weg.richtung == .aufeinanderZu
                    let vorzeichen: CGFloat = links ? -1 : 1
                    let spitze = weg.kurve ? CGFloat(314) : bezug - 24 * vorzeichen
                    let höhe = y + (spur == 0 ? -17 : 17)
                    var pfeil = Path()
                    pfeil.move(to: CGPoint(x: spitze - 27 * vorzeichen, y: höhe))
                    pfeil.addLine(to: CGPoint(x: spitze, y: höhe))
                    pfeil.move(to: CGPoint(x: spitze - 10 * vorzeichen, y: höhe - 8))
                    pfeil.addLine(to: CGPoint(x: spitze, y: höhe))
                    pfeil.addLine(to: CGPoint(x: spitze - 10 * vorzeichen, y: höhe + 8))
                    ctx.stroke(pfeil, with: .color(tinte), style: StrokeStyle(lineWidth: 4, lineCap: .round, lineJoin: .round))
                }
            }
        }.aspectRatio(360.0 / 156, contentMode: .fit)
    }
}
