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
                if let praxis = Werkstattpraxis.für(lektion.id, teil: teil) {
                    Divider()
                    Praxisvergleich(praxis: praxis)
                }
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
        } else if let vergleich = Werkstattvergleich.für(lektion.id, teil: teil, plan: plan) {
            Vergleichsbild(vergleich: vergleich)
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

/// Gleich grosse Vergleichsfelder mit sichtbarem Text und demselben
/// Wortlaut für VoiceOver. Kein Hinweis hängt allein von der Farbe ab.
private struct Vergleichsbild: View {
    let vergleich: Werkstattvergleich

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            zeichnung
                .frame(maxWidth: 510)
                .background(.white, in: RoundedRectangle(cornerRadius: 12))
                .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(.secondary))
                .frame(maxWidth: .infinity)
            Text(vergleich.beschreibung).font(.callout)
                .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(titel))
        .accessibilityValue(Text(vergleich.beschreibung))
        .accessibilityAddTraits(.isImage)
        .accessibilityIdentifier(kennung)
    }

    private var titel: String {
        switch vergleich {
        case .mond: "Drei Mondbilder und deine Schritte"
        case .pfeile: "Vorlage und zwei Pfeilbilder"
        case .schritte: "Zwei gleich lange Schritte"
        case .folge: "Zwei Tanzbilder und deine Beobachtung"
        }
    }

    private var kennung: String {
        switch vergleich {
        case .mond: "werkstatt-mond"
        case .pfeile: "werkstatt-pfeile"
        case .schritte: "werkstatt-schritte"
        case .folge: "werkstatt-tanzbilder"
        }
    }

    @ViewBuilder private var zeichnung: some View {
        switch vergleich {
        case .mond(let schritte): mondbilder(schritte)
        case .pfeile(let a, let b): pfeilbilder(a, b)
        case .schritte(let weg): schrittbilder(weg)
        case .folge(let folge): tanzbilder(folge)
        }
    }

    private func mondbilder(_ schritte: [Werkstattvergleich.Mondschritt?]) -> some View {
        Canvas { ctx, size in
            ctx.scaleBy(x: size.width / 360, y: size.height / 186)
            let hell = Color(red: 0.82, green: 0.88, blue: 0.94)
            let dunkel = Color(red: 0.09, green: 0.17, blue: 0.29)
            func mond(_ x: CGFloat, _ y: CGFloat, _ breite: CGFloat, _ höhe: CGFloat,
                      nacht: Bool = false, rand: Bool = false) {
                let himmel = CGRect(x: x - breite / 2, y: y - höhe / 2, width: breite, height: höhe)
                ctx.fill(Path(roundedRect: himmel, cornerRadius: 6), with: .color(nacht ? dunkel : hell))
                let r = min(breite, höhe) * 0.32
                let kreis = Path(ellipseIn: CGRect(x: x - r, y: y - r, width: 2 * r, height: 2 * r))
                ctx.fill(kreis, with: .color(.white))
                if rand { ctx.stroke(kreis, with: .color(dunkel), lineWidth: 3) }
            }
            mond(60, 47, 108, 78)
            mond(180, 47, 108, 78, nacht: true)
            mond(300, 47, 108, 78, rand: true)
            for (i, schritt) in schritte.enumerated() {
                let x = 60 + CGFloat(i) * 120
                ctx.draw(Text(String(i + 1)).font(.system(size: 16, weight: .bold)).foregroundColor(dunkel),
                         at: CGPoint(x: x, y: 103))
                switch schritt {
                case .anfang: mond(x, 146, 92, 58)
                case .kontur: mond(x, 146, 92, 58, rand: true)
                case .vergleich:
                    mond(x - 27, 146, 50, 58, nacht: true)
                    mond(x + 27, 146, 50, 58, rand: true)
                case nil:
                    ctx.draw(Text("?").font(.system(size: 24, weight: .bold)).foregroundColor(dunkel),
                             at: CGPoint(x: x, y: 146))
                }
            }
        }.aspectRatio(360.0 / 186, contentMode: .fit)
    }

    private func pfeilbilder(_ a: Werkstattvergleich.Pfeil?, _ b: Werkstattvergleich.Pfeil?) -> some View {
        Canvas { ctx, size in
            ctx.scaleBy(x: size.width / 360, y: size.height / 132)
            let motive: [Werkstattvergleich.Pfeil?] = [.vorlage, a, b]
            let namen = ["Vorlage", "A", "B"]
            let tinte = Color(red: 0.10, green: 0.18, blue: 0.29)
            for (i, bild) in motive.enumerated() {
                let x = 60 + CGFloat(i) * 120
                ctx.draw(Text(namen[i]).font(.system(size: 17, weight: .bold)).foregroundColor(tinte),
                         at: CGPoint(x: x, y: 18))
                guard let bild else {
                    ctx.draw(Text("?").font(.system(size: 24, weight: .bold)).foregroundColor(tinte),
                             at: CGPoint(x: x, y: 77))
                    continue
                }
                var umfeld = Path()
                for abstand in bild.linien {
                    let y = 77 + CGFloat(abstand)
                    umfeld.move(to: CGPoint(x: x - 48, y: y))
                    umfeld.addLine(to: CGPoint(x: x + 48, y: y))
                }
                ctx.stroke(umfeld, with: .color(tinte), lineWidth: 3)
                var pfeil = Path()
                pfeil.move(to: CGPoint(x: x - 40, y: 77))
                pfeil.addLine(to: CGPoint(x: x + 40, y: 77))
                pfeil.move(to: CGPoint(x: x + 26, y: 63))
                pfeil.addLine(to: CGPoint(x: x + 40, y: 77))
                pfeil.addLine(to: CGPoint(x: x + 26, y: 91))
                ctx.stroke(pfeil, with: .color(tinte),
                           style: StrokeStyle(lineWidth: CGFloat(bild.strichbreite), lineCap: .round, lineJoin: .round))
            }
        }.aspectRatio(360.0 / 132, contentMode: .fit)
    }

    private func schrittbilder(_ weg: Werkstattvergleich.Schritte) -> some View {
        Canvas { ctx, size in
            ctx.scaleBy(x: size.width / 360, y: size.height / 145)
            let tinte = Color(red: 0.10, green: 0.18, blue: 0.29)
            let spur = Color(red: 0.00, green: 0.32, blue: 0.39)
            let frage = Text("?").font(.system(size: 22, weight: .bold)).foregroundColor(tinte)
            ctx.draw(Text("Start").font(.system(size: 15, weight: .bold)).foregroundColor(tinte),
                     at: CGPoint(x: 192, y: 15))
            for i in -2...2 {
                let x = 192 + 68 * CGFloat(i)
                var gitter = Path()
                gitter.move(to: CGPoint(x: x, y: 29))
                gitter.addLine(to: CGPoint(x: x, y: 131))
                ctx.stroke(gitter, with: .color(tinte.opacity(0.5)), lineWidth: i == 0 ? 2 : 1)
            }
            for i in 0...1 {
                let y: CGFloat = i == 0 ? 50 : 108
                ctx.draw(Text(String(i + 1)).font(.system(size: 17, weight: .bold)).foregroundColor(tinte),
                         at: CGPoint(x: 18, y: y))
                guard let richtung = i == 0 ? weg.erster : weg.zweiter else {
                    ctx.draw(frage, at: CGPoint(x: 40, y: y))
                    continue
                }
                let d = CGFloat(richtung.schritt)
                if i == 1 && weg.erster == nil {
                    // Die Richtung ist gewählt, der Startpunkt aber noch offen.
                    let zeichen = richtung == .links ? "←" : "→"
                    ctx.draw(Text(zeichen + " ?").font(.system(size: 23, weight: .bold)).foregroundColor(tinte),
                             at: CGPoint(x: 90, y: y))
                    continue
                }
                let x = 192 + CGFloat(i == 0 ? 0 : (weg.erster?.schritt ?? 0)) * 68
                let ziel = x + d * 68
                if i == 1 {
                    var anschluss = Path()
                    anschluss.move(to: CGPoint(x: x, y: 55))
                    anschluss.addLine(to: CGPoint(x: x, y: y - 6))
                    ctx.stroke(anschluss, with: .color(spur), style: StrokeStyle(lineWidth: 3, dash: [4, 3]))
                }
                ctx.fill(Path(ellipseIn: CGRect(x: x - 5, y: y - 5, width: 10, height: 10)), with: .color(spur))
                Self.pfeil(&ctx, von: x, bis: ziel, höhe: y, farbe: spur)
            }
        }.aspectRatio(360.0 / 145, contentMode: .fit)
    }

    private func tanzbilder(_ folge: Werkstattvergleich.Folge) -> some View {
        Canvas { ctx, size in
            ctx.scaleBy(x: size.width / 360, y: size.height / 158)
            let tinte = Color(red: 0.10, green: 0.18, blue: 0.29)
            let stoff = Color(red: 0.00, green: 0.35, blue: 0.40)
            ctx.fill(Path(CGRect(x: 16, y: 116, width: 328, height: 2)), with: .color(tinte))
            for (i, haltung) in folge.haltungen.enumerated() {
                let x = 90 + CGFloat(i) * 180
                let tief = haltung == .hocke
                let hüfte: CGFloat = tief ? 86 : 68
                let schulter = hüfte - (tief ? 27 : 33)
                let vor: CGFloat = tief ? 13 : 2
                func zug(_ punkte: [CGPoint], _ farbe: Color, _ breite: CGFloat) {
                    var pfad = Path()
                    pfad.addLines(punkte)
                    ctx.stroke(pfad, with: .color(farbe),
                               style: StrokeStyle(lineWidth: breite, lineCap: .round, lineJoin: .round))
                }
                for seite: CGFloat in [-1, 1] {
                    let knie = x + (tief ? 20 : 2) + seite * 13
                    let fuss = x + seite * 24
                    zug([CGPoint(x: x, y: hüfte), CGPoint(x: knie, y: tief ? 88 : 91),
                         CGPoint(x: fuss, y: 112), CGPoint(x: fuss + 8, y: 112)], tinte, 7)
                    zug([CGPoint(x: x + vor, y: schulter + 2),
                         CGPoint(x: x + vor + seite * 16, y: schulter + 13),
                         CGPoint(x: x + vor + seite * 29, y: schulter + (seite > 0 ? 4 : 20))], tinte, 6)
                }
                zug([CGPoint(x: x, y: hüfte), CGPoint(x: x + vor, y: schulter)], stoff, 15)
                let kopf = CGRect(x: x + vor - 10, y: schulter - 27, width: 20, height: 20)
                ctx.fill(Path(ellipseIn: kopf), with: .color(tinte))
                let d = CGFloat(folge.weg[i].schritt)
                Self.pfeil(&ctx, von: x - d * 34, bis: x + d * 34, höhe: 137, farbe: stoff)
            }
        }.aspectRatio(360.0 / 158, contentMode: .fit)
    }

    private nonisolated static func pfeil(_ ctx: inout GraphicsContext, von x: CGFloat, bis ziel: CGFloat,
                                          höhe y: CGFloat, farbe: Color) {
        let seite: CGFloat = ziel > x ? 1 : -1
        var p = Path()
        p.move(to: CGPoint(x: x, y: y))
        p.addLine(to: CGPoint(x: ziel, y: y))
        p.move(to: CGPoint(x: ziel - 11 * seite, y: y - 8))
        p.addLine(to: CGPoint(x: ziel, y: y))
        p.addLine(to: CGPoint(x: ziel - 11 * seite, y: y + 8))
        ctx.stroke(p, with: .color(farbe), style: StrokeStyle(lineWidth: 4, lineCap: .round, lineJoin: .round))
    }
}

@MainActor
private struct Praxisvergleich: View {
    let praxis: Werkstattpraxis
    @State private var weg: Werkstattpraxis.Weg?
    @Environment(\.scenePhase) private var phase

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Vom Plan zum Versuch").font(.headline).accessibilityAddTraits(.isHeader)
            Text("Du kannst einen der ersten beiden Wege ausprobieren. Vergleiche danach mit dem Beispiel. Die App sieht deinen Versuch nicht.")
                .font(.callout)
            ForEach(Werkstattpraxis.Weg.allCases, id: \.rawValue) { schritt in
                let offen = weg == schritt
                Button { weg = offen ? nil : schritt } label: {
                    Label(schritt.titel, systemImage: offen ? "chevron.up" : "chevron.down")
                        .multilineTextAlignment(.leading)
                        .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.bordered)
                .accessibilityValue(offen ? "Offen" : "Geschlossen")
                .accessibilityIdentifier("praxisweg-" + schritt.rawValue)
                if offen {
                    let teile = praxis.abschnitte(schritt)
                    VStack(alignment: .leading, spacing: 10) {
                        ForEach(teile.indices, id: \.self) { i in
                            Text(teile[i]).font(.body).lineSpacing(3)
                                .accessibilityIdentifier("praxisweg-text-" + schritt.rawValue + "-" + String(i))
                        }
                        Zielton(text: teile.joined(separator: "\n"), fach: .deutsch, freigegeben: true,
                                kennung: "praxisweg-ton-" + schritt.rawValue, anfragen: {})
                    }
                    .id(schritt.rawValue)
                    .padding(.vertical, 6)
                }
            }
        }
        .onChange(of: phase) { if phase == .background { weg = nil } }
    }
}
