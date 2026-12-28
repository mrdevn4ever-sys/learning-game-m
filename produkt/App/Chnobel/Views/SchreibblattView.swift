import InputKit
import PencilKit
import RecognitionKit
import SwiftUI
import TaskEngine

/// Eine oder zwei freie Ziffern ohne Aufgabenbezug. Weder Zeichnung noch Lesart verlassen diese Seite.
@MainActor
struct SchreibblattView: View {
    private struct Ink {
        let id = UUID()
        var drawing: PKDrawing?
        var hatTinte = false
    }

    @State private var sheet = DigitSheet()
    @State private var rechnen = false
    @Environment(\.handschriftAktiv) private var handschrift
    @State private var pages = [Ink(), Ink()]
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.horizontalSizeClass) private var width

    private var layout: AnyLayout {
        width == .compact || typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .center, spacing: 18))
            : AnyLayout(HStackLayout(alignment: .top, spacing: 28))
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Label("Dein Schreibblatt", systemImage: "pencil.tip").font(.largeTitle.bold())
                    .accessibilityAddTraits(.isHeader)
                Text("Schreibe mit dem Finger oder Stift ins Feld oder tippe eine Ziffer an. Bestätige jede Ziffer einzeln.")
                    .font(.title3)
                layout {
                    writingArea
                    keypad
                }
                if let text = sheet.confirmedText {
                    Text(text.count == 1 ? "Du hast die Ziffer \(text) gewählt." : "Deine Ziffern: \(text)")
                        .font(.title2.bold())
                        .accessibilityIdentifier("blatt-bestaetigt")
                }
                Button {
                    rechnen = true
                } label: {
                    Label("Zahlen und Rechenzeichen", systemImage: "plus.forwardslash.minus").frame(minHeight: 44)
                }.buttonStyle(.bordered).accessibilityIdentifier("blatt-rechnen")
                Text("Hier wird nichts bewertet. Wenn du das Blatt verlässt, verschwinden deine Zeichnungen.")
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: 860, alignment: .leading)
            .padding(24)
            .fontDesign(.rounded)
        }
        .background(Color(uiColor: .systemGroupedBackground))
        .fullScreenCover(isPresented: $rechnen) { Rechenblatt() }
        .onChange(of: handschrift) { _, aktiv in
            guard !aktiv else { return }
            let vorher = sheet.active
            for i in sheet.fields.indices where sheet.fields[i].previewed {
                sheet.drawingChanged(at: i)
            }
            sheet.select(vorher)
        }
    }

    private var writingArea: some View {
        VStack(spacing: 14) {
            HStack(alignment: .top, spacing: 12) {
                field(at: 0)
                if sheet.fields.count == 2 {
                    field(at: 1)
                } else {
                    Button { sheet.addSecond() } label: {
                        VStack(spacing: 12) {
                            Image(systemName: "plus.circle").font(.largeTitle)
                            Text("Zweite Ziffer").font(.headline)
                            Text("Wenn du magst").font(.callout)
                        }
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: .infinity, minHeight: 220)
                        .background(.background, in: RoundedRectangle(cornerRadius: 20))
                    }
                    .buttonStyle(.borderless)
                    .disabled(!sheet.current.confirmed)
                    .accessibilityIdentifier("blatt-zweite")
                }
            }
            ZeichenLesetaste(titel: "Ziffer lesen", bestätigt: sheet.current.confirmed) {
                guard let original = pages[sheet.active].drawing else { return }
                guard handschrift else { return }
                let reading = Self.read(original)
                sheet.preview(reading)
            }
            .id("lesen-" + pages[sheet.active].id.uuidString)
            .disabled(!handschrift || !pages[sheet.active].hatTinte)
            .accessibilityIdentifier("blatt-lesen")
            if !handschrift {
                Text("Das Lesen der Handschrift ist ausgeschaltet. Du kannst zeichnen und mit den Tasten wählen.")
            }
            Button("Feld leeren") {
                let index = sheet.active
                pages[index] = Ink()
                sheet.drawingChanged(at: index)
            }
            .disabled(!pages[sheet.active].hatTinte && sheet.current.choice == nil)
            .frame(minHeight: 44)
            .accessibilityIdentifier("blatt-leeren")
            Button("Neues Blatt") {
                pages = [Ink(), Ink()]
                sheet = DigitSheet()
            }
            .frame(minHeight: 44)
            .accessibilityIdentifier("blatt-neu")
        }
        .frame(maxWidth: .infinity)
    }

    private func field(at index: Int) -> some View {
        let field = sheet.fields[index]
        let selected = index == sheet.active
        let id = pages[index].id
        let title = index == 0 ? "Erste Ziffer" : "Zweite Ziffer"
        return VStack(spacing: 8) {
            AngepasstesZiffernfeld(original: pages[index].drawing) { value in
                // Ein alter Canvas kann beim Leeren noch eine Änderung melden.
                guard pages.indices.contains(index), pages[index].id == id, pages[index].drawing != value else { return }
                // Keine Strichlisten während der Geste für die Aktualisierung
                // der Schaltflächen erstellen. Erst «Ziffer lesen» benötigt sie.
                pages[index].drawing = value
                pages[index].hatTinte = !value.bounds.isEmpty
                sheet.drawingChanged(at: index)
            }
            .id(id)
            .frame(maxWidth: 220, maxHeight: 220)
            .clipShape(RoundedRectangle(cornerRadius: 20))
            .overlay {
                RoundedRectangle(cornerRadius: 20)
                    .stroke(selected ? Color.indigo : Color.secondary,
                            style: StrokeStyle(lineWidth: selected ? 3 : 2, dash: selected ? [] : [7]))
                    .allowsHitTesting(false)
            }
            .accessibilityLabel("Zeichenfeld für die " + (index == 0 ? "erste" : "zweite") + " Ziffer")
            .accessibilityIdentifier(index == 0 ? "blatt-feld" : "blatt-feld-2")
            Button { sheet.select(index) } label: {
                VStack {
                    Text(title)
                    Label(field.choice.map(String.init) ?? "—",
                          systemImage: field.confirmed ? "checkmark.circle.fill" : "pencil")
                        .font(.title3.bold())
                }
                .frame(maxWidth: .infinity, minHeight: 48)
            }
            .buttonStyle(.bordered)
            .accessibilityLabel(title + ", " + (field.choice.map(String.init) ?? "leer"))
            .accessibilityValue(field.confirmed ? "Bestätigt" : "Noch offen")
            .accessibilityHint("Zum Ändern auswählen")
            .accessibilityAddTraits(selected ? .isSelected : [])
            .accessibilityIdentifier("blatt-feldwahl-" + String(index + 1))
        }
        .frame(maxWidth: .infinity)
    }

    private var keypad: some View {
        let chosen = sheet.current.choice
        return VStack(alignment: .leading, spacing: 14) {
            if sheet.fields.count == 2 {
                Text(sheet.active == 0 ? "Erste Ziffer ändern" : "Zweite Ziffer wählen")
                    .font(.headline)
                Text("Tippe zum Ändern unter ein Feld.")
                    .font(.callout)
                    .foregroundStyle(.secondary)
            }
            if sheet.current.previewed && !sheet.current.confirmed {
                if let suggestion = chosen {
                    Text("Ich lese vielleicht \(suggestion). Stimmt das?")
                        .accessibilityIdentifier("blatt-vorschlag")
                } else {
                    Text("Ich bin mir nicht sicher. Welche Ziffer meinst du?")
                }
            }
            Text(chosen.map { "Deine Wahl: " + String($0) } ?? "Wähle eine Ziffer")
                .font(.title2.bold())
                .accessibilityIdentifier("blatt-wahl")
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 3), spacing: 10) {
                ForEach([1,2,3,4,5,6,7,8,9,0], id: \.self) { number in
                    Button {
                        sheet.choose(number)
                    } label: {
                        Text(String(number)).font(.title2.bold())
                            .frame(maxWidth: .infinity, minHeight: 50)
                            .background(.background, in: RoundedRectangle(cornerRadius: 14))
                            .overlay {
                                if chosen == number {
                                    RoundedRectangle(cornerRadius: 14).stroke(Color.indigo, lineWidth: 3)
                                }
                            }
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(chosen == number ? .isSelected : [])
                    .accessibilityIdentifier("blatt-ziffer-" + String(number))
                    .keyboardShortcut(KeyEquivalent(Character(String(number))), modifiers: [])
                }
            }
            Button("Das meine ich") { sheet.confirm() }
                .buttonStyle(.borderedProminent).controlSize(.large)
                .keyboardShortcut(.defaultAction)
                .disabled(chosen == nil || sheet.current.confirmed)
                .accessibilityIdentifier("blatt-bestaetigen")
        }
        .padding(18)
        .frame(maxWidth: .infinity)
        .background(Color.indigo.opacity(0.07), in: RoundedRectangle(cornerRadius: 22))
    }

    private static func read(_ drawing: PKDrawing) -> Int? {
        guard let daten = eingabe(drawing),
              let text = SymbolReader().suggest(daten, expected: .digits) else { return nil }
        return Int(text)
    }

    static func eingabe(_ drawing: PKDrawing, punkte: Bool = false) -> StrokeInput? {
        let strokes = drawing.strokes
        guard (1...3).contains(strokes.count) else { return nil }
        var remaining = 2048
        var samples: [[StrokePoint]] = []
        for stroke in strokes {
            let path = stroke.path
            guard path.count >= (punkte ? 1 : 2), path.count <= remaining else { return nil }
            remaining -= path.count
            samples.append(path.map { point in
                let p = point.location.applying(stroke.transform)
                return StrokePoint(x: Double(p.x), y: Double(p.y), elapsed: point.timeOffset)
            })
        }
        return StrokeInput(strokes: samples)
    }
}

/// Eine bestätigte Korrektur bleibt beim erneuten Antippen erhalten.
/// Erst die ausdrückliche Wahl im Dialog erstellt eine neue Vorschau.
struct ZeichenLesetaste: View {
    let titel: String
    let bestätigt: Bool
    let lesen: () -> Void
    @State private var rückfrage = false

    var body: some View {
        Button {
            if bestätigt { rückfrage = true } else { lesen() }
        } label: {
            Label(titel, systemImage: "eye").frame(minHeight: 44)
        }
        .alert("Bestätigte Wahl ändern?", isPresented: $rückfrage) {
            Button("Meine Wahl behalten", role: .cancel) { }
            Button("Neu lesen") { lesen() }
        } message: {
            Text("Wenn du die Zeichnung neu liest, musst du dieses Feld nochmals bestätigen.")
        }
    }
}

/// Pro Zeichen bleibt die Zeichenfläche im selben Koordinatensystem.
/// Nur die Darstellung wird gleichmässig skaliert. Das gilt auch beim
/// Wechsel in ein anderes Feld und nach dem Drehen im geteilten Fenster.
struct AngepasstesZiffernfeld: View {
    let original: PKDrawing?
    var breit = false
    var hausaufgabe = false
    let changed: (PKDrawing) -> Void

    var body: some View {
        let breite: CGFloat = hausaufgabe ? 240 : (breit ? 320 : 220)
        let höhe: CGFloat = breit ? 200 : 220
        GeometryReader { platz in
            let faktor = min(platz.size.width / breite, platz.size.height / höhe)
            Ziffernfeld(original: original, changed: changed)
                .frame(width: breite, height: höhe)
                .scaleEffect(faktor)
                .position(x: platz.size.width / 2, y: platz.size.height / 2)
        }
        .aspectRatio(breite / höhe, contentMode: .fit)
    }
}

struct Ziffernfeld: UIViewRepresentable {
    let original: PKDrawing?
    let changed: (PKDrawing) -> Void

    func makeUIView(context: Context) -> PKCanvasView {
        let view = PKCanvasView()
        view.isAccessibilityElement = true
        view.overrideUserInterfaceStyle = .light
        view.backgroundColor = .white
        view.drawingPolicy = .anyInput
        view.tool = PKInkingTool(.pen, color: .black, width: 7)
        view.isScrollEnabled = false
        if let original { view.drawing = original }
        view.delegate = context.coordinator
        return view
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(leer: original?.bounds.isEmpty ?? true, changed: changed)
    }

    func updateUIView(_ uiView: PKCanvasView, context: Context) {
        context.coordinator.changed = changed
    }

    static func dismantleUIView(_ uiView: PKCanvasView, coordinator: Coordinator) {
        uiView.delegate = nil
        coordinator.changed = { _ in }
    }

    @MainActor
    final class Coordinator: NSObject, PKCanvasViewDelegate {
        var changed: (PKDrawing) -> Void

        private var wechsel: Strichwechsel

        init(leer: Bool, changed: @escaping (PKDrawing) -> Void) {
            wechsel = Strichwechsel(leer: leer)
            self.changed = changed
        }

        func canvasViewDrawingDidChange(_ canvasView: PKCanvasView) {
            let zeichnung = canvasView.drawing
            guard wechsel.übernehmen(leer: zeichnung.bounds.isEmpty) else { return }
            changed(zeichnung)
        }
    }
}

/// Die Striche bleiben in dieser Ansicht. Nach Bestätigung übernimmt die
/// Lernkarte eine Position oder das freie Plättchenblatt eine kurze Zahl.
@MainActor
struct Rechenblatt: View {
    var frage: String? = nil
    var frageGesprochen: String? = nil
    var auswahl: [String] = []
    var übernehmen: ((Int) -> Void)? = nil
    var zahlÜbernehmen: ((String, Bool, Bool) -> Void)? = nil

    init(frage: String? = nil, frageGesprochen: String? = nil, auswahl: [String] = [],
         übernehmen: ((Int) -> Void)? = nil) {
        self.frage = frage
        self.frageGesprochen = frageGesprochen
        self.auswahl = auswahl
        self.übernehmen = übernehmen
    }

    init(frage: String? = nil, frageGesprochen: String? = nil,
         zahlÜbernehmen: @escaping (String, Bool, Bool) -> Void) {
        self.frage = frage
        self.frageGesprochen = frageGesprochen
        self.zahlÜbernehmen = zahlÜbernehmen
    }

    private struct Feld {
        let id = UUID()
        var original: PKDrawing?
        var zifferGezeigt = false
    }

    @State private var blatt = SymbolSheet()
    @State private var felder = (0..<SymbolSheet.maximumFields).map { _ in Feld() }
    @Environment(\.dismiss) private var schliessen
    @Environment(\.handschriftAktiv) private var handschrift
    @Environment(\.dynamicTypeSize) private var grösse
    @Environment(\.horizontalSizeClass) private var breite

    // Keine zweite Kopie der vorgeschlagenen Zahl. Bei der Übernahme nur
    // zuvor tatsächlich angezeigte Lesarten derselben Zeichnung vergleichen.
    private var blattzahl: Blattzahl? {
        Blattzahl(bestätigt: blatt.confirmedText, ausVorschau: blatt.fields.map(\.previewed)) { i in
            guard handschrift, felder[i].zifferGezeigt, let bild = felder[i].original,
                  let daten = SchreibblattView.eingabe(bild, punkte: true) else { return nil }
            return SymbolReader().suggest(daten, expected: .digits)
        }
    }

    private var layout: AnyLayout {
        breite == .compact || grösse.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 16))
            : AnyLayout(HStackLayout(alignment: .top, spacing: 18))
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 15) {
                    if let frage {
                        Text(frage).font(.title3.bold()).accessibilityLabel(Text(frageGesprochen ?? frage))
                    }
                    Text(zahlÜbernehmen == nil
                         ? "Schreibe ein Zeichen pro Feld oder tippe es an. Du kannst jedes Feld nochmals öffnen."
                         : "Schreibe oder tippe eine Ziffer pro Feld. Bestätige jede Ziffer. Du kannst ein zweites Feld hinzufügen.")
                    feldauswahl
                    if let text = blatt.confirmedText {
                        Text(text).font(.title.bold().monospacedDigit())
                            .accessibilityLabel(text.map { wort(String($0)) }.joined(separator: ", "))
                            .accessibilityIdentifier("zeichen-folge")
                        if let zahlÜbernehmen {
                            Button("Zahl ins Feld übernehmen") {
                                guard let zahl = blattzahl, zahl.text == text else { return }
                                zahlÜbernehmen(zahl.text, zahl.vorschlagBestätigt, zahl.vorschlagKorrigiert)
                                schliessen()
                            }
                            .buttonStyle(.borderedProminent).controlSize(.large)
                            .accessibilityIdentifier("zeichen-zahl-uebernehmen")
                            Text("Du kannst die Zahl dort noch ändern. Erst beim Prüfen vergleichst du dein Ergebnis.")
                        } else if let übernehmen {
                            if let index = Rechenwahl.index(für: text, unter: auswahl) {
                                Button("«" + auswahl[index] + "» auswählen") {
                                    übernehmen(index)
                                    schliessen()
                                }
                                .buttonStyle(.borderedProminent).controlSize(.large)
                                .accessibilityIdentifier("zeichen-uebernehmen")
                                Text("Auf der Karte kannst du deine Auswahl ändern und prüfen.")
                            } else {
                                Text("Du kannst weiterzeichnen oder auf der Karte selbst eine Antwort wählen.")
                            }
                        }
                    }
                    layout {
                        tasten
                        zeichnung
                    }
                    Button("Letztes Feld entfernen") {
                        felder[blatt.fields.count - 1] = Feld()
                        blatt.removeLast()
                    }.disabled(blatt.fields.count == 1).frame(minHeight: 44)
                    Text("Beim Schliessen verschwinden deine Zeichnungen. Das Blatt bewertet keine Rechnungen.")
                        .font(.callout).foregroundStyle(.secondary)
                }
                .fontDesign(.rounded).padding(18)
            }
            .background(Color(uiColor: .systemGroupedBackground))
            .onChange(of: handschrift) { _, aktiv in
                guard !aktiv else { return }
                // Auch bei einer Änderung im offenen Blatt keine neue
                // Auswertung. Die Zeichnungen und Tastenwahl bleiben sichtbar.
                let vorher = blatt.active
                for i in blatt.fields.indices {
                    felder[i].zifferGezeigt = false
                    if blatt.fields[i].previewed { blatt.drawingChanged(at: i) }
                }
                blatt.select(vorher)
            }
            .navigationTitle("Rechenblatt")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Schliessen") { schliessen() }.accessibilityIdentifier("zeichen-schliessen")
                }
            }
        }
    }

    private var feldauswahl: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: grösse.isAccessibilitySize ? 90 : 52))],
                  alignment: .leading, spacing: 8) {
            ForEach(0..<blatt.fields.count, id: \.self) { i in
                feldKnopf(i)
            }
            if blatt.fields.count < (zahlÜbernehmen == nil ? SymbolSheet.maximumFields : 2) {
                Button { blatt.add() } label: {
                    Image(systemName: "plus.square.dashed").font(.title2).frame(minWidth: 44, minHeight: 56)
                }
                .disabled(blatt.confirmedText == nil)
                .accessibilityLabel("Nächstes Feld").accessibilityIdentifier("zeichen-weiter")
            }
        }
    }

    private func feldKnopf(_ i: Int) -> some View {
        let feld = blatt.fields[i]
        let aktiv = i == blatt.active
        let name = "Feld \(i + 1), " + (feld.choice.map(wort) ?? "leer")
        let farbe: Color = aktiv ? .indigo : .secondary
        return Button { blatt.select(i) } label: {
            VStack(spacing: 3) {
                Text(feld.choice ?? "·").font(.title2.bold())
                Image(systemName: feld.confirmed ? "checkmark.circle.fill" : "pencil")
            }.frame(maxWidth: .infinity, minHeight: 56)
        }
        .buttonStyle(.bordered).tint(farbe)
        .overlay {
            if aktiv {
                RoundedRectangle(cornerRadius: 10).strokeBorder(Color.indigo, lineWidth: 3)
                    .allowsHitTesting(false)
            }
        }
        .accessibilityLabel(Text(name))
        .accessibilityValue(Text(feld.confirmed ? "Bestätigt" : "Offen"))
        .accessibilityAddTraits(aktiv ? .isSelected : [])
        .accessibilityIdentifier("zeichen-feld-\(i)")
    }

    private var zeichnung: some View {
        let i = blatt.active
        let id = felder[i].id
        return VStack(spacing: 10) {
            Text("Feld \(i + 1) von \(blatt.fields.count)").font(.headline)
            AngepasstesZiffernfeld(original: felder[i].original, breit: true) { wert in
                guard i == blatt.active, felder.indices.contains(i), id == felder[i].id,
                      wert != felder[i].original else { return }
                felder[i].original = wert
                felder[i].zifferGezeigt = false
                blatt.drawingChanged(at: i)
            }
            .id(id).frame(maxWidth: 320, maxHeight: 200)
            .clipShape(RoundedRectangle(cornerRadius: 18))
            .overlay { RoundedRectangle(cornerRadius: 18).strokeBorder(Color.indigo, lineWidth: 2).allowsHitTesting(false) }
            .accessibilityLabel("Schreibfeld \(i + 1)").accessibilityIdentifier("zeichen-stift")
            if handschrift {
                ZeichenLesetaste(titel: "Zeichen lesen", bestätigt: blatt.current.confirmed) {
                    guard handschrift, i == blatt.active, id == felder[i].id, let bild = felder[i].original else { return }
                    let daten = SchreibblattView.eingabe(bild, punkte: true)
                    let art: ExpectedSymbols = zahlÜbernehmen == nil ? .digitsAndOperators : .digits
                    blatt.preview(daten.flatMap { SymbolReader().suggest($0, expected: art) })
                    felder[i].zifferGezeigt = blatt.current.choice != nil
                }
                .id("lesen-" + id.uuidString)
                .disabled(felder[i].original?.bounds.isEmpty != false)
                .frame(minHeight: 44).accessibilityIdentifier("zeichen-lesen")
            } else {
                Text("Das Lesen der Handschrift ist ausgeschaltet. Du kannst die Tasten benutzen.")
            }
            Button("Feld leeren") {
                guard i == blatt.active, id == felder[i].id else { return }
                felder[i] = Feld()
                blatt.drawingChanged(at: i)
            }.frame(minHeight: 44).accessibilityIdentifier("zeichen-leeren")
        }
        .frame(maxWidth: .infinity)
    }

    private func wort(_ zeichen: String) -> String {
        switch zeichen {
        case "+": "plus"
        case "−": "minus"
        case "×": "mal"
        case "÷": "geteilt durch"
        case "=": "gleich"
        default: zeichen
        }
    }

    private func taste(_ zeichen: String) -> KeyEquivalent {
        let kürzel = ["−": "-", "×": "*", "÷": "/"]
        return KeyEquivalent(Character(kürzel[zeichen] ?? zeichen))
    }

    private var tasten: some View {
        VStack(alignment: .leading, spacing: 12) {
            if blatt.current.previewed && !blatt.current.confirmed {
                Text(blatt.current.choice.map { "Ich lese vielleicht " + wort($0) + ". Stimmt das?" }
                     ?? "Was meinst du? Wähle ein Zeichen.")
            } else {
                Text(blatt.current.choice.map { "Gewählt · " + wort($0) } ?? "Wähle ein Zeichen").font(.headline)
            }
            // Alle Tasten liegen von Anfang an im Bedienungsbaum, auch
            // wenn der untere Teil des Blatts gerade ausser Sicht liegt.
            if zahlÜbernehmen != nil {
                tastenreihe(["1", "2", "3"])
                tastenreihe(["4", "5", "6"])
                tastenreihe(["7", "8", "9"])
                tastenreihe(["0"])
            } else if grösse.isAccessibilitySize {
                tastenreihe(["1", "2", "3"])
                tastenreihe(["4", "5", "6"])
                tastenreihe(["7", "8", "9"])
                tastenreihe(["0", "+", "−"])
                tastenreihe(["×", "÷", "="])
            } else {
                tastenreihe(["1", "2", "3", "+", "−"])
                tastenreihe(["4", "5", "6", "×", "÷"])
                tastenreihe(["7", "8", "9", "0", "="])
            }
            Button("Das meine ich") { blatt.confirm() }
                .buttonStyle(.borderedProminent).controlSize(.large)
                .disabled(blatt.current.choice == nil || blatt.current.confirmed)
                .keyboardShortcut(.defaultAction).accessibilityIdentifier("zeichen-bestaetigen")
        }.frame(maxWidth: .infinity)
    }

    private func tastenreihe(_ zeichen: [String]) -> some View {
        HStack(spacing: 8) {
            ForEach(zeichen, id: \.self) { wert in
                Button {
                    blatt.choose(wert)
                } label: {
                    Text(wert).font(.title2.bold()).minimumScaleFactor(0.7)
                        .frame(maxWidth: .infinity, minHeight: 52)
                        .background(.background, in: RoundedRectangle(cornerRadius: 12))
                        .overlay {
                            if blatt.current.choice == wert {
                                RoundedRectangle(cornerRadius: 12).strokeBorder(Color.indigo, lineWidth: 3)
                                    .allowsHitTesting(false)
                            }
                        }
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain).accessibilityLabel(Text(wort(wert)))
                .accessibilityAddTraits(blatt.current.choice == wert ? .isSelected : [])
                .accessibilityIdentifier("zeichen-taste-" + wert)
                .keyboardShortcut(taste(wert), modifiers: [])
            }
        }
    }
}
