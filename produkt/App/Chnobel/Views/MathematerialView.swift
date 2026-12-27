import Accessibility
import SwiftUI
import TaskEngine

/// Alle Modelle sind nur Teil des geöffneten Blatts. Zahlen der Modelle
/// können weder die Kontrollfrage ausfüllen noch eine Abgabe auslösen.
@MainActor
struct MathematerialView: View {
    let code: String
    @State private var auswahl: Werkzeug
    @State private var raster = Kästchenblatt()
    @State private var garten = Gartenvergleich()
    @State private var reihe = 1
    @State private var sprünge = Sprungtabelle()
    @State private var eingaben = Array(repeating: "", count: 5)
    @State private var sortiert = false
    @State private var säulen = [0, 0, 0, 0]
    @State private var geld = Spielgeld()
    @State private var uhr = Lernuhr()

    private enum Werkzeug: String, CaseIterable {
        case punkte = "Punktefeld", reihe = "Rechenreihe", tabelle = "Wertetabelle"
        case raster = "Kästchenblatt", garten = "Zwei Rechtecke", säulen = "Säulendiagramm"
        case geld = "Spielgeld", uhr = "Zeigeruhr"
    }

    init(code: String) {
        self.code = code
        let passend: Werkzeug
        switch code {
        case "MA.1.B.3.e", "MA.1.A.2.b", "MA.1.A.3.c", "MA.1.A.4.d", "MA.1.A.4.e", "MA.1.B.2.d": passend = .reihe
        case "MA.1.B.3.f", "MA.3.A.3.e": passend = .tabelle
        case "MA.3.A.1.b", "MA.3.A.1.d", "MA.3.B.1.b", "MA.3.A.2.d": passend = .geld
        case "MA.3.A.1.e", "MA.3.A.2.b", "MA.3.B.1.c", "MA.3.B.1.d", "MA.3.A.2.g": passend = .uhr
        case "MA.3.C.1.a", "MA.3.C.1.b", "MA.3.C.1.c", "MA.3.B.1.e",
             "MA.3.C.1.d", "MA.3.C.1.e", "MA.3.C.1.f": passend = .säulen
        case "MA.2.A.3.c", "MA.2.A.3.d", "MA.2.B.1.e", "MA.2.B.1.f", "MA.2.B.1.g",
             "MA.1.B.1.f", "MA.3.A.2.c", "MA.2.A.3.e", "MA.2.B.2.d": passend = .garten
        case "MA.3.A.1.h", "MA.3.A.2.a", "MA.1.A.3.f", "MA.1.C.1.g", "MA.3.C.3.c",
             "MA.1.C.2.g", "MA.3.A.3.f", "MA.3.B.2.b": passend = .raster
        default: passend = code.hasPrefix("MA.2") ? .raster : .punkte
        }
        _auswahl = State(initialValue: passend)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Picker("Werkzeug", selection: $auswahl) {
                ForEach(Werkzeug.allCases, id: \.self) { w in Text(w.rawValue).tag(w) }
            }
            .pickerStyle(.menu)
            .accessibilityIdentifier("material-auswahl")
            Text(auswahl.rawValue).font(.headline).accessibilityAddTraits(.isHeader)
            switch auswahl {
            case .punkte: PunktefeldView(mitZehnern: true)
            case .reihe: rechenreihe
            case .tabelle: tabelle
            case .raster: blatt
            case .garten: GartenView(entwurf: $garten, zaun: false)
            case .säulen: diagramm
            case .geld: spielgeld
            case .uhr: zeigeruhr
            }
            Text("Beim Verlassen der Station werden deine Modelle geleert. Ihre Werte werden nicht als Antwort übernommen.")
                .font(.footnote).foregroundStyle(.secondary)
        }
        .padding(14)
        .background(.background, in: RoundedRectangle(cornerRadius: 18))
    }

    @ViewBuilder private var blatt: some View {
        Text("Tippe auf Kästchen. Jede Seite zählt eine Einheit. Auch der Rand eines Lochs zählt mit.")
        ScrollView(.horizontal) {
            Grid(horizontalSpacing: 1, verticalSpacing: 1) {
                ForEach(0..<8, id: \.self) { y in
                    GridRow {
                        ForEach(0..<8, id: \.self) { x in
                            let i = 8 * y + x
                            let aktiv = raster.belegt.contains(i)
                            Button {
                                raster.anwenden(.feld(i))
                            } label: {
                                ZStack {
                                    Rectangle().fill(aktiv ? Color.indigo : Color.secondary.opacity(0.10))
                                    if aktiv { Image(systemName: "circle.fill").foregroundStyle(.white).font(.caption) }
                                }.frame(width: 44, height: 44)
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel("Zeile \(y + 1), Spalte \(x + 1)")
                            .accessibilityValue(aktiv ? "Belegt" : "Leer")
                            .accessibilityIdentifier("raster-\(i)")
                        }
                    }
                }
            }
        }
        Text("Kästchen · \(raster.belegt.count)   Rand · \(raster.rand)").font(.headline)
            .accessibilityIdentifier("raster-zahlen")
        Button("Eine Vierteldrehung nach rechts") { raster.anwenden(.rechts) }
            .accessibilityIdentifier("raster-drehen")
        Button("Links und rechts spiegeln") { raster.anwenden(.spiegeln) }
        Button("Zurück") { raster.anwenden(.zurück) }.disabled(!raster.kannZurück)
        Button("Blatt leeren") { raster.anwenden(.leeren) }.disabled(raster.belegt.isEmpty)
    }

    @ViewBuilder private var rechenreihe: some View {
        Text("Welche Zahl kommt als Nächstes? Sage sie vor dem Tippen voraus.")
        ForEach(1..<(reihe + 1), id: \.self) { n in
            HStack(spacing: 12) {
                Kästchenbild(x: n, y: n, farbe: .teal).frame(width: 60, height: 60)
                Text("\(n) · \(n) = \(n * n)").font(.headline.monospacedDigit())
                    .accessibilityLabel("\(n) mal \(n) gleich \(n * n)")
            }
        }
        if reihe < 10 {
            Button("Weiter") {
                reihe += 1
                AccessibilityNotification.Announcement("\(reihe) mal \(reihe) gleich \(reihe * reihe)").post()
            }.accessibilityIdentifier("reihe-weiter")
        }
        Button("Reihe neu beginnen") { reihe = 1 }
    }

    @ViewBuilder private var tabelle: some View {
        Text("Trage für A bis E ganze Zahlen von 0 bis 100 ein. Gleiche Werte bleiben in der Reihenfolge der Buchstaben.")
        ForEach(0..<5, id: \.self) { i in
            let name = Sprungtabelle.namen[i]
            HStack {
                Text(name).font(.headline)
                TextField("Zahl für " + name, text: $eingaben[i])
                    .keyboardType(.numberPad).textFieldStyle(.roundedBorder)
                    .accessibilityIdentifier("tabelle-" + name)
                    .onChange(of: eingaben[i]) {
                        sortiert = false
                        sprünge.eintragen(eingaben[i], bei: i)
                    }
                if !eingaben[i].isEmpty && sprünge.werte[i] == nil {
                    Label("Prüfen", systemImage: "exclamationmark.triangle")
                }
            }
        }
        Button("Nach Wert sortieren") { sortiert = true }
            .disabled(sprünge.reihenfolge == nil).accessibilityIdentifier("tabelle-sortieren")
        if sortiert, let folge = sprünge.reihenfolge {
            ForEach(folge, id: \.self) { i in
                if let n = sprünge.werte[i] {
                    let name = Sprungtabelle.namen[i]
                    Text("\(name) · \(n)").font(.headline)
                    GeometryReader { g in
                        Capsule().fill(.teal).frame(width: g.size.width * CGFloat(n) / 100)
                    }.frame(height: 10).accessibilityHidden(true)
                }
            }
        }
    }

    @ViewBuilder private var diagramm: some View {
        Text("Jeder Baustein zählt eins. Stelle die vier Werte unten ein.")
        HStack(alignment: .bottom, spacing: 8) {
            ForEach(0..<4, id: \.self) { i in
                VStack(spacing: 3) {
                    ForEach((1...12).reversed(), id: \.self) { h in
                        RoundedRectangle(cornerRadius: 2)
                            .fill(h <= säulen[i] ? Color.teal : Color.secondary.opacity(0.1))
                            .frame(height: 10)
                    }
                    Text(Sprungtabelle.namen[i]).font(.headline)
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("Säule " + Sprungtabelle.namen[i])
                .accessibilityValue(String(säulen[i]))
            }
        }.frame(maxWidth: 380)
        ForEach(0..<4, id: \.self) { i in
            Stepper("\(Sprungtabelle.namen[i]) · \(säulen[i])", value: $säulen[i], in: 0...12)
                .frame(minHeight: 44).accessibilityIdentifier("saeule-\(i)")
        }
    }

    @ViewBuilder private var spielgeld: some View {
        Text("Lege Franken zusammen. Wie erreichst du den gleichen Betrag mit anderen Stücken?")
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 115))]) {
            ForEach(Spielgeld.werte, id: \.self) { n in
                Button {
                    geld.legen(n)
                } label: {
                    Label("\(n) Fr.", systemImage: n <= 5 ? "circle" : "rectangle")
                        .frame(minHeight: 44)
                }
                .accessibilityLabel("\(n) Franken dazulegen")
                .disabled(geld.stücke.count >= 40)
            }
        }
        if !geld.stücke.isEmpty {
            Text(geld.stücke.map { String($0) }.joined(separator: " + ")).monospacedDigit()
            DisclosureGroup("Betrag prüfen") { Text("\(geld.betrag) Franken").font(.title3.bold()) }
            Button("Letztes Stück zurücknehmen") { geld.zurück() }
            Button("Alles weglegen") { geld = Spielgeld() }
        }
    }

    @ViewBuilder private var zeigeruhr: some View {
        Text("Kurzer Zeiger für die Stunden, langer Zeiger für die Minuten. Nach Mitternacht geht es bei 0 Uhr weiter.")
        ZStack {
            Circle().stroke(.primary, lineWidth: 2)
            ForEach(1..<13, id: \.self) { n in
                let winkel = Double(n) * Double.pi / 6
                Text(String(n)).font(.system(size: 16, weight: .bold))
                    .offset(x: CGFloat(101 * sin(winkel)), y: CGFloat(-101 * cos(winkel)))
            }
            Capsule().fill(.primary).frame(width: 8, height: 58).offset(y: -29)
                .rotationEffect(.degrees(uhr.kleinerZeiger))
            Capsule().fill(.indigo).frame(width: 4, height: 88).offset(y: -44)
                .rotationEffect(.degrees(uhr.grosserZeiger))
            Circle().fill(.primary).frame(width: 11, height: 11)
        }.frame(width: 240, height: 240)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Uhr · " + uhr.text)
        Stepper("Stunde · \(uhr.stunde)", onIncrement: { uhr.ändern(60) }, onDecrement: { uhr.ändern(-60) })
        Stepper("Minuten · \(uhr.minute)", onIncrement: { uhr.ändern(1) }, onDecrement: { uhr.ändern(-1) })
        Stepper("Viertelstunde", onIncrement: { uhr.ändern(15) }, onDecrement: { uhr.ändern(-15) })
        Text(uhr.text).font(.title3.bold().monospacedDigit())
    }
}

private struct Kästchenbild: View {
    let x, y: Int
    let farbe: Color

    var body: some View {
        Canvas { ctx, size in
            let z = min(size.width, size.height) / 10
            for i in 0..<10 {
                for j in 0..<10 {
                    let rect = CGRect(x: CGFloat(i) * z, y: CGFloat(9 - j) * z, width: z, height: z)
                    if i < x && j < y {
                        ctx.fill(Path(rect.insetBy(dx: 0.6, dy: 0.6)), with: .color(farbe.opacity(0.5)))
                    }
                    ctx.stroke(Path(rect), with: .color(.secondary.opacity(0.5)), lineWidth: 0.65)
                }
            }
            let rand = CGRect(x: 0, y: CGFloat(10 - y) * z, width: CGFloat(x) * z, height: CGFloat(y) * z)
            ctx.stroke(Path(rand), with: .color(.primary), lineWidth: 2)
        }.accessibilityHidden(true)
    }
}

@MainActor
struct GartenView: View {
    @Binding var entwurf: Gartenvergleich
    let zaun: Bool
    @State private var zeigen = false
    @State private var idee: Bool?
    @Environment(\.dynamicTypeSize) private var schrift

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Ein Kästchen ist 1 Meter breit und 1 Meter hoch. Stelle die beiden Gärten ein. Der dunkle Rand ist der Zaun.")
            if zaun { Text("Jeder Garten soll genau 20 Meter Zaun brauchen.").font(.headline) }
            let layout = schrift.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 15))
                : AnyLayout(HStackLayout(alignment: .center, spacing: 18))
            layout {
                beet("A", $entwurf.a, .teal)
                beet("B", $entwurf.b, .orange)
            }
            Text("Sind bei gleichem Umfang die Flächen immer gleich gross?").font(.headline)
            Button("Ja, immer") { idee = true; zeigen = false }
                .accessibilityAddTraits(idee == true ? .isSelected : [])
            Button("Ein Gegenbeispiel ist möglich") { idee = false; zeigen = false }
                .accessibilityAddTraits(idee == false ? .isSelected : [])
            Button("Beide Entwürfe vergleichen") { zeigen = true }
                .buttonStyle(.borderedProminent)
                .accessibilityIdentifier("garten-vergleichen")
            if let idee {
                Text(idee ? "Meine Vermutung · immer gleich gross" : "Meine Vermutung · ein Gegenbeispiel ist möglich")
                    .font(.headline)
            }
            if zeigen {
                Text(entwurf.vergleich).accessibilityIdentifier("garten-ergebnis")
                if entwurf.gegenbeispiel {
                    if idee == true { Text("Überdenke dein «immer». Welcher Wert ist verschieden?") }
                    if idee == false { Text("Erkläre an deinem Paar, warum ein Beispiel genügt.") }
                    if zaun && !entwurf.zaun { Text("Suche jetzt ein Paar mit je 20 Metern Zaun.") }
                }
                if zaun && entwurf.zaun {
                    DisclosureGroup("Alle Paare zum Prüfen") {
                        Text("Wähle zuerst die kürzere Seite. Beide Seiten zusammen müssen 10 m lang sein. Tauschen zählt als Drehen.")
                        ForEach(Gartenvergleich.paare(umfang: 20), id: \.breite) { b in
                            Text("\(b.breite) m mal \(b.höhe) m · \(b.fläche) m²")
                        }
                    }
                }
            }
        }
        .buttonStyle(.bordered)
        .onChange(of: entwurf) { zeigen = false }
    }

    private func beet(_ name: String, _ beet: Binding<Gartenvergleich.Beet>, _ farbe: Color) -> some View {
        let b = beet.wrappedValue
        return VStack(alignment: .leading, spacing: 8) {
            Text("Garten " + name).font(.headline)
            Kästchenbild(x: b.breite, y: b.höhe, farbe: farbe)
                .aspectRatio(1, contentMode: .fit).frame(maxWidth: 210)
            Text("Breite · \(b.breite) m")
            Stepper("Breite von \(name) · \(b.breite) Meter", value: Binding(
                get: { beet.wrappedValue.breite }, set: { x in
                    var neu = beet.wrappedValue
                    if neu.setzen(x, neu.höhe) { beet.wrappedValue = neu }
                }), in: 1...10)
                .labelsHidden().accessibilityLabel("Breite von " + name)
                .accessibilityValue("\(b.breite) Meter").frame(minHeight: 44)
            Text("Höhe · \(b.höhe) m")
            Stepper("Höhe von \(name) · \(b.höhe) Meter", value: Binding(
                get: { beet.wrappedValue.höhe }, set: { y in
                    var neu = beet.wrappedValue
                    if neu.setzen(neu.breite, y) { beet.wrappedValue = neu }
                }), in: 1...10)
                .labelsHidden().accessibilityLabel("Höhe von " + name)
                .accessibilityValue("\(b.höhe) Meter").frame(minHeight: 44)
            if zeigen { Text(b.rechnung).font(.callout) }
        }.frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct FaltbildView: View {
    var body: some View {
        HStack(spacing: 14) {
            ForEach(0..<3, id: \.self) { n in
                Canvas { ctx, size in
                    let w = min(size.width, size.height) - 6
                    guard w > 0 else { return }
                    let mitte = 3 + w / 2
                    let rand = CGRect(x: 3, y: 3, width: w, height: w)
                    let unten = CGRect(x: 3, y: mitte, width: w, height: w / 2)
                    let blatt = n == 2 ? unten : rand
                    ctx.fill(Path(blatt), with: .color(.teal.opacity(n == 2 ? 0.5 : 0.18)))
                    ctx.stroke(Path(blatt), with: .color(.primary), lineWidth: 2)
                    if n != 2 {
                        var linie = Path()
                        linie.move(to: CGPoint(x: 3, y: mitte))
                        linie.addLine(to: CGPoint(x: 3 + w, y: mitte))
                        ctx.stroke(linie, with: .color(.primary), style: StrokeStyle(lineWidth: 1.5, dash: [5, 4]))
                    }
                    if n == 1 {
                        var p = Path()
                        p.move(to: CGPoint(x: mitte, y: 4))
                        p.addCurve(to: CGPoint(x: mitte, y: w), control1: CGPoint(x: w * 0.94, y: w * 0.2),
                                   control2: CGPoint(x: w * 0.94, y: w * 0.8))
                        p.addLine(to: CGPoint(x: mitte + w * 0.18, y: w * 0.98))
                        p.move(to: CGPoint(x: mitte, y: w))
                        p.addLine(to: CGPoint(x: mitte + w * 0.04, y: w * 0.83))
                        ctx.stroke(p, with: .color(.indigo), lineWidth: 3)
                    }
                }.aspectRatio(1, contentMode: .fit)
            }
        }
        .frame(maxWidth: 510)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Erstens ein Quadrat mit waagrechter Linie in der Mitte. Zweitens führt der Pfeil vom oberen zum unteren Rand. Drittens liegen diese Ränder aufeinander. Das Blatt ist halb so hoch.")
    }
}
