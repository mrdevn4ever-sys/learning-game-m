import SwiftUI
import TaskEngine

@MainActor
struct LesespurView: View {
    let spur: Lesespur
    @State private var idee = [-1, -1]
    @State private var stelle = [-1, -1]
    @State private var zeigen = false
    @State private var lupe = false
    private enum Lesefokus: Hashable { case spur(Int), vergleich }
    @AccessibilityFocusState private var fokus: Lesefokus?

    private var gewählt: [Lesespur.Wahl] {
        (0..<2).map { Lesespur.Wahl(idee[$0], stelle[$0]) }
    }
    private var vergleich: Lesespur.Vergleich? {
        let w = gewählt
        return spur.vergleichen(w[0], w[1])
    }

    var body: some View {
        ScrollViewReader { scroll in
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    Text(spur.titel).font(.largeTitle.bold()).accessibilityAddTraits(.isHeader)
                    Text(spur.frage).font(.title2.bold())
                    Text("Du darfst dir den Text auch anhören. Deine Wahl bleibt auf dieser Seite. Du bekommst dafür keine Note.")
                    Zielton(text: ([spur.titel] + spur.absätze + [spur.frage]).joined(separator: " … "),
                            fach: .deutsch, freigegeben: true) {}
                    Lesefenster(text: spur.absätze.joined(separator: "\n"), fach: .deutsch, ort: "lesespur")
                    Toggle("Grössere Schrift und mehr Abstand", isOn: $lupe)
                    ForEach(spur.absätze.indices, id: \.self) { i in
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Abschnitt \(i + 1)").foregroundStyle(.secondary).font(.headline)
                            Text(spur.absätze[i]).font(lupe ? .title2 : .body)
                                .tracking(lupe ? 1.1 : 0).lineSpacing(lupe ? 11 : 5)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    Divider()
                    Text("Zwei Erklärungen suchen").font(.title2.bold())
                    Text("Wähle für jede Spur eine Idee und eine passende Stelle. Erkläre die Verbindung in eigenen Worten. Auch andere Lesarten sind möglich.")
                    spurwahl(0)
                    spurwahl(1)
                    Button("Spuren vergleichen") { zeigen = true }
                        .buttonStyle(.borderedProminent).disabled(vergleich == nil)
                        .accessibilityIdentifier("lesespur-pruefen")
                    if zeigen, let vergleich {
                        Text(vergleich.text).font(.headline).id("deutung")
                            .accessibilityFocused($fokus, equals: .vergleich)
                            .accessibilityIdentifier("lesespur-vergleich")
                        ForEach(0..<2, id: \.self) { i in
                            Button("Spur \(i + 1) noch einmal ansehen") {
                                scroll.scrollTo(Lesefokus.spur(i), anchor: .top)
                                fokus = .spur(i)
                            }
                            .accessibilityIdentifier("lesespur-zurueck-\(i)")
                        }
                        if let wechsel = spur.blickwechsel(gewählt[0], gewählt[1]) {
                            Deutungsprobe(probe: wechsel, scroll: scroll)
                                .id(idee + stelle)
                        }
                    }
                    Text("Deine Deutung").font(.title2.bold())
                    Text(spur.weiter)
                    Schreibknopf(titel: "Deine Begründung schreiben")
                }
                .frame(maxWidth: 680, alignment: .leading).padding(20).frame(maxWidth: .infinity)
                .buttonStyle(.bordered).controlSize(.large)
            }
            .onChange(of: zeigen) {
                if zeigen { scroll.scrollTo("deutung", anchor: .center); fokus = .vergleich }
            }
            .onChange(of: gewählt) { zeigen = false }
            .onChange(of: spur) {
                zeigen = false
                idee = [-1, -1]
                stelle = [-1, -1]
            }
        }
        .navigationTitle("Lesespuren")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func spurwahl(_ i: Int) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Spur \(i + 1)").font(.title3.bold()).accessibilityAddTraits(.isHeader)
                .id(Lesefokus.spur(i))
                .accessibilityFocused($fokus, equals: .spur(i))
            ForEach(spur.ideen.indices, id: \.self) { n in
                Button { idee[i] = n } label: {
                    Label(spur.ideen[n].gedanke, systemImage: idee[i] == n ? "checkmark.circle.fill" : "circle")
                        .multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
                }.accessibilityAddTraits(idee[i] == n ? .isSelected : [])
                    .accessibilityIdentifier("lesespur-idee-\(i)-\(n)")
            }
            Text("Wo findest du einen Hinweis?")
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 100), spacing: 8)]) {
                ForEach(spur.absätze.indices, id: \.self) { n in
                    Button { stelle[i] = n } label: {
                        Label(String(n + 1), systemImage: stelle[i] == n ? "checkmark.circle.fill" : "circle")
                            .frame(minHeight: 44)
                    }.accessibilityLabel("Abschnitt \(n + 1)")
                        .accessibilityAddTraits(stelle[i] == n ? .isSelected : [])
                        .accessibilityIdentifier("lesespur-text-\(i)-\(n)")
                }
            }
            if spur.absätze.indices.contains(stelle[i]) { Text(spur.absätze[stelle[i]]).italic() }
        }
        .padding(14).background(.teal.opacity(0.09), in: RoundedRectangle(cornerRadius: 14))
    }
}

/// Ein zusätzlicher Satz verändert den Blick auf dieselbe Stelle.
/// Der Vergleich bleibt an die gewählten Spuren dieser Ansicht gebunden.
@MainActor
private struct Deutungsprobe: View {
    let probe: Lesespur.Blickwechsel
    let scroll: ScrollViewProxy
    @State private var satz = 0
    @State private var wahl: Int?
    @State private var offen = false
    @State private var hilfe = false
    private enum Ort: Hashable { case satz, antwort }
    @AccessibilityFocusState private var fokus: Ort?

    private let frage = "Welche Idee stützt der neue Satz stärker? Oder bleibt der Grund offen?"
    private var antwort: String? {
        guard offen, let wahl else { return nil }
        return probe.rückfrage(satz: satz, wahl: wahl)
    }
    private var hörtext: String {
        var teile = ["Aus der Geschichte.", probe.zitat]
        if hilfe { teile += probe.deutungen }
        teile += ["Nur erfunden.", probe.sätze[satz], frage]
        teile += probe.antworten
        if let antwort { teile += [antwort, probe.auftrag] }
        return teile.joined(separator: " … ")
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Eine Stelle, zwei Ideen").font(.title2.bold()).accessibilityAddTraits(.isHeader)
            Text("So steht es in Abschnitt \(probe.abschnitt)").font(.headline)
            Text("«\(probe.zitat)»").accessibilityIdentifier("lesespur-zitat")
            Text("Erzähle die Stelle zweimal. Wie passt sie zu jeder deiner Ideen?")
            DisclosureGroup("Zwei mögliche Erklärungen", isExpanded: $hilfe) {
                ForEach(probe.deutungen.indices, id: \.self) { i in
                    Text(probe.deutungen[i]).frame(maxWidth: .infinity, alignment: .leading).padding(.top, 6)
                }
            }
            .accessibilityIdentifier("lesespur-sichtweisen")
            Divider()
            Text("Nur erfunden · Satz \(satz + 1) von \(probe.sätze.count)")
                .font(.headline).id(Ort.satz).accessibilityAddTraits(.isHeader)
                .accessibilityFocused($fokus, equals: .satz)
            Text("Stell dir vor, direkt danach steht noch dieser Satz.")
            Text("«\(probe.sätze[satz])»").italic().accessibilityIdentifier("lesespur-neu")
            Zielton(text: hörtext, fach: .deutsch, freigegeben: true,
                    kennung: "lesespur-wechsel-ton", bezeichnung: "Stelle und Aufgabe") {}
            Text(frage).font(.headline)
            ForEach(probe.antworten.indices, id: \.self) { i in
                Button {
                    if wahl != i { offen = false; wahl = i }
                } label: {
                    Label(probe.antworten[i], systemImage: wahl == i ? "checkmark.circle.fill" : "circle")
                        .multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
                        .frame(minHeight: 44)
                }
                .accessibilityAddTraits(wahl == i ? .isSelected : [])
                .accessibilityIdentifier("lesespur-deutung-\(i)")
            }
            Button("Eine Erklärung ansehen") { offen = true }
                .buttonStyle(.borderedProminent).disabled(wahl == nil)
                .accessibilityIdentifier("lesespur-einordnen")
            if let antwort {
                Text(antwort).font(.headline).id(Ort.antwort)
                    .accessibilityFocused($fokus, equals: .antwort)
                    .accessibilityIdentifier("lesespur-rueckfrage")
                Text(probe.auftrag)
            }
            Button(satz + 1 == probe.sätze.count ? "Wieder zum ersten Satz" : "Anderen Satz ausprobieren") {
                offen = false
                wahl = nil
                satz = (satz + 1) % probe.sätze.count
            }.accessibilityIdentifier("lesespur-weiter")
        }
        .padding(14).background(.indigo.opacity(0.08), in: RoundedRectangle(cornerRadius: 14))
        .onChange(of: offen) {
            if offen { scroll.scrollTo(Ort.antwort, anchor: .center); fokus = .antwort }
        }
        .onChange(of: satz) { scroll.scrollTo(Ort.satz, anchor: .top); fokus = .satz }
    }
}

struct Stationsbild: View {
    let code: String
    @Environment(\.dynamicTypeSize) private var schrift
    @ViewBuilder var body: some View {
        if code == "D.2.B.1.a" {
            VStack(spacing: 12) {
                HStack(spacing: 28) { Image(systemName: "soccerball"); Image(systemName: "arrow.left") }
                HStack(spacing: 28) { Image(systemName: "book.fill"); Image(systemName: "arrow.right") }
            }
            .font(.largeTitle.bold()).padding().background(.teal.opacity(0.1), in: RoundedRectangle(cornerRadius: 12))
            .accessibilityHidden(true)
        } else if code == "D.2.C.1.a" {
            let layout = schrift.isAccessibilitySize ? AnyLayout(VStackLayout()) : AnyLayout(HStackLayout())
            layout {
                ForEach(0..<3, id: \.self) { i in
                    Hutbild(schritt: i).aspectRatio(1.35, contentMode: .fit)
                        .background(.cyan.opacity(0.12), in: RoundedRectangle(cornerRadius: 14))
                }
            }.accessibilityHidden(true)
        } else if code == "D.2.B.1.d" {
            VStack(spacing: 4) {
                HStack { Image(systemName: "book.fill"); Image(systemName: "car.fill") }.font(.largeTitle)
                Text("Tausch").font(.title.bold()).padding(.horizontal, 24).padding(.vertical, 10)
                    .background(.orange.opacity(0.25), in: RoundedRectangle(cornerRadius: 8))
            }.accessibilityElement(children: .ignore)
                .accessibilityLabel("Ein Buch und ein Spielzeugauto in einer Kiste mit der Aufschrift Tausch.")
        }
    }
}

private struct Hutbild: View {
    let schritt: Int
    var body: some View {
        Canvas { kontext, grösse in
            let faktor = min(grösse.width / 162, grösse.height / 120)
            kontext.scaleBy(x: faktor, y: faktor)
            func oval(_ x: CGFloat, _ y: CGFloat, _ b: CGFloat, _ h: CGFloat, _ farbe: Color) {
                let pfad = Path(ellipseIn: CGRect(x: x, y: y, width: b, height: h))
                kontext.fill(pfad, with: .color(farbe))
            }
            oval(5, 99, 151, 12, .green.opacity(0.42))
            kontext.fill(Path(CGRect(x: 118, y: 56, width: 11, height: 48)), with: .color(.brown))
            oval(98, 35, 51, 46, .green)
            oval(110, 25, 29, 37, .green)
            let fell = Color(red: 0.77, green: 0.58, blue: 0.40)
            oval(11, 83, 17, 17, .white)
            oval(21, 68, 36, 37, fell)
            oval(39, 96, 24, 9, fell)
            oval(33, 41, 12, 27, fell)
            oval(45, 38, 11, 27, fell)
            oval(30, 55, 34, 28, fell)
            oval(50, 61, 6, 7, .black)
            oval(60, 69, 6, 5, .black)
            let x: CGFloat = [45, 81, 124][schritt]
            let y: CGFloat = [43, 21, 29][schritt]
            if schritt == 1 {
                var wind = Path()
                for i in 0...2 {
                    let v = CGFloat(i) * 5
                    wind.move(to: CGPoint(x: 43 + v, y: 28 + v))
                    wind.addLine(to: CGPoint(x: 56 + v, y: 19 + v))
                }
                kontext.stroke(wind, with: .color(.primary), lineWidth: 1.7)
            }
            oval(x - 12, y - 14, 24, 18, .red)
            oval(x - 19, y - 2, 38, 6, .red)
        }
    }
}
