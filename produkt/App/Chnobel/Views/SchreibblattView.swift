import InputKit
import PencilKit
import RecognitionKit
import SwiftUI
import TaskEngine

private enum Blattziel: Hashable {
    case felder, stift(Int), tasten, rückfrage, folge
}

/// Auch zwei Sprünge zum gleichen Feld müssen nach dem nächsten Layout
/// ausgeführt werden, etwa nach einer Korrektur oder einem Seitenwechsel.
private struct Blattsprung: Equatable {
    private(set) var ziel = Blattziel.felder
    private var nummer = 0

    mutating func zeige(_ ort: Blattziel) {
        ziel = ort
        nummer += 1
    }
}

@MainActor
private struct Blattrolle<Inhalt: View>: View {
    let sprung: Blattsprung
    let fokussieren: (Blattziel) -> Void
    let inhalt: (Bool) -> Inhalt
    @Environment(\.horizontalSizeClass) private var breite
    @Environment(\.dynamicTypeSize) private var schrift
    @Environment(\.scenePhase) private var phase

    var body: some View {
        GeometryReader { fenster in
            let schmal = breite == .compact || schrift.isAccessibilitySize || fenster.size.width < 680
            ScrollViewReader { scroll in
                ScrollView {
                    inhalt(schmal)
                        .fontDesign(.rounded)
                        .padding(schmal ? 14 : 20)
                        .frame(maxWidth: .infinity)
                }
                .onChange(of: sprung) {
                    guard phase == .active else { return }
                    scroll.scrollTo(sprung.ziel, anchor: .top)
                    fokussieren(sprung.ziel)
                }
            }
        }
        .background(Color(uiColor: .systemGroupedBackground))
        .privacySensitive()
        .opacity(phase == .active ? 1 : 0)
        .accessibilityHidden(phase != .active)
        .disabled(phase != .active)
    }
}

@MainActor
private func blattanordnung(_ schmal: Bool) -> AnyLayout {
    schmal ? AnyLayout(VStackLayout(alignment: .leading, spacing: 18))
           : AnyLayout(HStackLayout(alignment: .top, spacing: 18))
}

@MainActor
private func blattknopf(_ titel: String, _ kennung: String, _ aktion: @escaping () -> Void) -> some View {
    Button(action: aktion) {
        Text(titel).fixedSize(horizontal: false, vertical: true)
            .frame(minWidth: 44, minHeight: 44)
            .contentShape(Rectangle())
    }
    .accessibilityIdentifier(kennung)
}

private func blattseite(links: Bool, schmal: Bool) -> String {
    if schmal { return links ? "Schreibfläche nach unten" : "Schreibfläche nach oben" }
    return links ? "Schreibfläche nach rechts" : "Schreibfläche nach links"
}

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
    @State private var zuEntfernen: UUID?
    @Environment(\.handschriftAktiv) private var handschrift
    @State private var pages = [Ink(), Ink()]
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.scenePhase) private var phase
    @State private var links = true
    @State private var sprung = Blattsprung()
    @AccessibilityFocusState private var fokus: Blattziel?

    private var anleitung: String {
        handschrift
            ? "Schreibe mit dem Finger oder Stift ins Feld und tippe auf «Ziffer lesen». Du kannst auch direkt eine Ziffer antippen. Bestätige jede Ziffer einzeln."
            : "Wähle eine Ziffer mit den Tasten. Bestätige jede Ziffer einzeln. Du kannst auch ins Feld zeichnen."
    }

    var body: some View {
        Blattrolle(sprung: sprung, fokussieren: { fokus = $0 }) { schmal in
            inhalt(schmal)
        }
        .fullScreenCover(isPresented: $rechnen) { Rechenblatt() }
        .onChange(of: phase) {
            if phase != .active { zuEntfernen = nil }
        }
        .onChange(of: handschrift) { _, aktiv in
            guard !aktiv else { return }
            let vorher = sheet.active
            for i in sheet.fields.indices where sheet.fields[i].previewed {
                sheet.drawingChanged(at: i)
            }
            sheet.select(vorher)
        }
    }

    private func inhalt(_ schmal: Bool) -> some View {
        let layout = blattanordnung(schmal)
        return VStack(alignment: .leading, spacing: 16) {
            Label("Dein Schreibblatt", systemImage: "pencil.tip").font(.largeTitle.bold())
                .accessibilityAddTraits(.isHeader)
                .fixedSize(horizontal: false, vertical: true)
            Text(anleitung).font(.title3)
            Zielton(text: anleitung, fach: .mathematik, freigegeben: true, kennung: "blatt-anleitung-ton") {}
                .buttonStyle(.bordered).controlSize(.large)
            blattknopf(blattseite(links: links, schmal: schmal), "blatt-seite") {
                links.toggle()
                sprung.zeige(.stift(sheet.active))
            }
            übersicht
            if schmal {
                blattknopf(links ? "Direkt zu den Tasten" : "Direkt zur Schreibfläche", "blatt-direkt") {
                    sprung.zeige(links ? .tasten : .stift(sheet.active))
                }
            }
            layout {
                if links { writingArea }
                keypad
                if !links { writingArea }
            }
            Button {
                rechnen = true
            } label: {
                Label("Zahlen und Rechenzeichen", systemImage: "plus.forwardslash.minus")
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(minHeight: 44)
            }.buttonStyle(.bordered).accessibilityIdentifier("blatt-rechnen")
            Text("Hier wird nichts bewertet. Wenn du das Blatt verlässt, verschwinden deine Zeichnungen.")
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: 860, alignment: .leading)
    }

    private var übersicht: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Deine Felder").font(.headline).accessibilityAddTraits(.isHeader)
                .accessibilityFocused($fokus, equals: .felder).id(Blattziel.felder)
            if let text = sheet.confirmedText {
                Text(text.count == 1 ? "Du hast die Ziffer \(text) gewählt." : "Deine Ziffern: \(text)")
                    .font(.title2.bold())
                    .accessibilityIdentifier("blatt-bestaetigt")
                    .accessibilityFocused($fokus, equals: .folge).id(Blattziel.folge)
            }
            if sheet.fields.count == 1 {
                let id = pages[1].id
                Button {
                    guard phase == .active, sheet.fields.count == 1, sheet.current.confirmed,
                          pages[1].id == id else { return }
                    let stift = sheet.current.previewed
                    sheet.addSecond()
                    sprung.zeige(stift ? .stift(sheet.active) : .tasten)
                } label: {
                    Label("Zweite Ziffer", systemImage: "plus.circle")
                        .fixedSize(horizontal: false, vertical: true).frame(minHeight: 44)
                }
                .buttonStyle(.bordered)
                .disabled(!sheet.current.confirmed)
                .accessibilityIdentifier("blatt-zweite")
            }
        }
    }

    private var zweiteEntfernen: some View {
        let id = pages[1].id
        return blattknopf("Zweite Ziffer entfernen", "blatt-zweite-entfernen") {
            guard phase == .active, sheet.fields.count == 2, pages[1].id == id else { return }
            if pages[1].hatTinte || sheet.fields[1].choice != nil {
                zuEntfernen = id
            } else {
                entferneZweite(id)
            }
        }
        .buttonStyle(.bordered)
        .accessibilityHint("Die erste Ziffer und ihre Zeichnung bleiben erhalten.")
        .alert("Zweite Ziffer entfernen?", isPresented: Binding(
            get: { zuEntfernen == id },
            set: { if !$0 && zuEntfernen == id { zuEntfernen = nil } }
        ), presenting: zuEntfernen) { ziel in
            Button("Beide Felder behalten", role: .cancel) {}
            Button("Entfernen", role: .destructive) { entferneZweite(ziel) }
        } message: { _ in
            Text("Die Zeichnung und die Wahl im zweiten Feld verschwinden. Das erste Feld bleibt so, wie es ist.")
        }
    }

    private func entferneZweite(_ id: UUID) {
        guard phase == .active, sheet.fields.count == 2, pages[1].id == id else { return }
        // Auch nach erneutem Hinzufügen gilt kein Ereignis des alten Zeichenfelds mehr.
        pages[1] = Ink()
        sheet.removeSecond()
        if sheet.current.confirmed { sprung.zeige(.folge) }
        else if sheet.current.previewed { sprung.zeige(.rückfrage) }
        else { sprung.zeige(sheet.current.choice == nil ? .stift(0) : .tasten) }
    }

    private var writingArea: some View {
        let layout = blattanordnung(typeSize.isAccessibilitySize)
        let index = sheet.active
        let id = pages[index].id
        return VStack(spacing: 14) {
            layout {
                field(at: 0)
                if sheet.fields.count == 2 { field(at: 1) }
            }
            ZeichenLesetaste(titel: "Ziffer lesen", bestätigt: sheet.current.confirmed) {
                guard phase == .active, sheet.active == index, pages[index].id == id,
                      let original = pages[index].drawing else { return }
                guard handschrift else { return }
                let reading = Self.read(original)
                sheet.preview(reading)
                sprung.zeige(.rückfrage)
            }
            .id("lesen-" + id.uuidString)
            .disabled(!handschrift || !pages[index].hatTinte)
            .accessibilityIdentifier("blatt-lesen")
            if !handschrift {
                Text("Das Lesen der Handschrift ist ausgeschaltet. Du kannst zeichnen und mit den Tasten wählen.")
            }
            blattknopf("Zum Tastenfeld", "blatt-zu-tasten") { sprung.zeige(.tasten) }
            blattknopf("Feld leeren", "blatt-leeren") {
                guard phase == .active, sheet.active == index, pages[index].id == id else { return }
                pages[index] = Ink()
                sheet.drawingChanged(at: index)
                sprung.zeige(.stift(index))
            }
            .disabled(!pages[index].hatTinte && sheet.current.choice == nil)
            blattknopf("Neues Blatt", "blatt-neu") {
                pages = [Ink(), Ink()]
                sheet = DigitSheet()
                sprung.zeige(.stift(0))
            }
        }
        .frame(maxWidth: .infinity)
    }

    private func field(at index: Int) -> some View {
        let field = sheet.fields[index]
        let selected = index == sheet.active
        let id = pages[index].id
        let title = index == 0 ? "Erste Ziffer" : "Zweite Ziffer"
        return VStack(spacing: 8) {
            Text(title).font(.headline).accessibilityAddTraits(.isHeader)
                .accessibilityLabel("Schreibfläche für die " + (index == 0 ? "erste" : "zweite") + " Ziffer")
                .accessibilityFocused($fokus, equals: .stift(index)).id(Blattziel.stift(index))
            AngepasstesZiffernfeld(original: pages[index].drawing) { value in
                // Ein alter Canvas kann beim Leeren noch eine Änderung melden.
                guard phase == .active, sheet.fields.indices.contains(index), pages.indices.contains(index),
                      pages[index].id == id, pages[index].drawing != value else { return }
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
            Button {
                guard phase == .active, sheet.fields.indices.contains(index), pages[index].id == id else { return }
                sheet.select(index)
                sprung.zeige(.tasten)
            } label: {
                VStack {
                    Text("Auswählen").fixedSize(horizontal: false, vertical: true)
                    Label(field.choice.map(String.init) ?? "—",
                          systemImage: field.confirmed ? "checkmark.circle.fill" : "pencil")
                        .font(.title3.bold())
                }
                .frame(maxWidth: .infinity, minHeight: 48)
            }
            .buttonStyle(.bordered)
            .accessibilityLabel(title + ", " + (field.choice.map(String.init) ?? "leer"))
            .accessibilityValue(field.confirmed ? "Bestätigt" : "Noch offen")
            .accessibilityHint("Wählt dieses Feld und führt zum Tastenfeld.")
            .accessibilityAddTraits(selected ? .isSelected : [])
            .accessibilityIdentifier("blatt-feldwahl-" + String(index + 1))
            // Hinzufügen und Entfernen nie an derselben Stelle einblenden.
            if index == 1 { zweiteEntfernen }
        }
        .frame(maxWidth: .infinity)
    }

    @ViewBuilder private var vorschau: some View {
        if let suggestion = sheet.current.choice {
            Text("Ich lese vielleicht \(suggestion). Stimmt das?")
                .accessibilityIdentifier("blatt-vorschlag")
        } else {
            Text("Ich bin mir nicht sicher. Welche Ziffer meinst du?")
                .accessibilityIdentifier("blatt-unklar")
        }
    }

    private var keypad: some View {
        let chosen = sheet.current.choice
        let index = sheet.active
        let id = pages[index].id
        return VStack(alignment: .leading, spacing: 14) {
            Text("Tasten · Feld \(sheet.active + 1)").font(.headline)
                .accessibilityAddTraits(.isHeader)
                .accessibilityFocused($fokus, equals: .tasten).id(Blattziel.tasten)
            if sheet.fields.count == 2 {
                Text("Tippe zum Ändern unter ein Feld.")
                    .font(.callout).foregroundStyle(.secondary)
            }
            if sheet.current.previewed && !sheet.current.confirmed {
                vorschau
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityFocused($fokus, equals: .rückfrage).id(Blattziel.rückfrage)
            }
            Text(chosen.map { "Deine Wahl: " + String($0) } ?? "Wähle eine Ziffer")
                .font(.title2.bold())
                .accessibilityIdentifier("blatt-wahl")
            // Auch ausser Sicht bleiben die Tastaturkürzel aller Ziffern aktiv.
            ForEach([[1, 2, 3], [4, 5, 6], [7, 8, 9], [0]], id: \.self) { reihe in
                HStack(spacing: 10) {
                    ForEach(reihe, id: \.self) { number in
                        ziffer(number)
                    }
                }
            }
            blattknopf("Das meine ich", "blatt-bestaetigen") {
                guard phase == .active, sheet.active == index, pages[index].id == id,
                      handschrift || !sheet.current.previewed else { return }
                sheet.confirm()
                sprung.zeige(sheet.confirmedText == nil ? .felder : .folge)
            }
            .buttonStyle(.borderedProminent).controlSize(.large)
            .keyboardShortcut(.defaultAction)
            .disabled(chosen == nil || sheet.current.confirmed)
            if sheet.current.previewed && !sheet.current.confirmed {
                blattknopf("Zur Rückfrage", "blatt-zu-rueckfrage") { sprung.zeige(.rückfrage) }
            }
            blattknopf("Zur Schreibfläche", "blatt-zu-stift") { sprung.zeige(.stift(sheet.active)) }
            blattknopf("Zu den Feldern", "blatt-zu-feldern") { sprung.zeige(.felder) }
        }
        .padding(14)
        .frame(maxWidth: .infinity)
        .background(Color.indigo.opacity(0.07), in: RoundedRectangle(cornerRadius: 22))
    }

    private func ziffer(_ number: Int) -> some View {
        let gewählt = sheet.current.choice == number
        let index = sheet.active
        let id = pages[index].id
        return Button {
            guard phase == .active, sheet.active == index, pages[index].id == id else { return }
            sheet.choose(number)
        } label: {
            Text(String(number)).font(.title2.bold()).lineLimit(1).minimumScaleFactor(0.7)
                .frame(maxWidth: .infinity, minHeight: 50)
                .background(.background, in: RoundedRectangle(cornerRadius: 14))
                .overlay {
                    if gewählt {
                        RoundedRectangle(cornerRadius: 14).strokeBorder(Color.indigo, lineWidth: 3)
                            .allowsHitTesting(false)
                    }
                }
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(gewählt ? .isSelected : [])
        .accessibilityIdentifier("blatt-ziffer-" + String(number))
        .keyboardShortcut(KeyEquivalent(Character(String(number))), modifiers: [])
    }

    private static func read(_ drawing: PKDrawing) -> Int? {
        guard let daten = eingabe(drawing),
              let text = Schriftleser.lesen(daten, expected: .digits) else { return nil }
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
    @Environment(\.handschriftAktiv) private var erlaubt
    @State private var rückfrage = false

    var body: some View {
        Button {
            if bestätigt { rückfrage = true } else { lesen() }
        } label: {
            Label(titel, systemImage: "eye").frame(minHeight: 44)
        }
        .task(id: erlaubt) {
            if erlaubt { await Schriftleser.vorbereiten() }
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
    private var zahlÜbernehmen: ((Blattzahl) -> Bool)? = nil
    private var alsAuswahl = false
    @State private var nichtÜbernommen = false

    init(frage: String? = nil, frageGesprochen: String? = nil, auswahl: [String] = [],
         übernehmen: ((Int) -> Void)? = nil) {
        self.frage = frage
        self.frageGesprochen = frageGesprochen
        self.auswahl = auswahl
        self.übernehmen = übernehmen
    }

    init(frage: String? = nil, frageGesprochen: String? = nil,
         zahlÜbernehmen: @escaping (String, Bool, Bool) -> Bool) {
        self.frage = frage
        self.frageGesprochen = frageGesprochen
        self.zahlÜbernehmen = { zahlÜbernehmen($0.text, $0.vorschlagBestätigt, $0.vorschlagKorrigiert) }
    }

    init(frage: String, frageGesprochen: String, auswahlZeigen: @escaping (String) -> Bool) {
        self.frage = frage
        self.frageGesprochen = frageGesprochen
        self.alsAuswahl = true
        self.zahlÜbernehmen = { auswahlZeigen($0.text) }
    }

    private struct Feld {
        let id = UUID()
        var original: PKDrawing?
    }

    @State private var blatt = SymbolSheet()
    @State private var felder = (0..<SymbolSheet.maximumFields).map { _ in Feld() }
    @Environment(\.dismiss) private var schliessen
    @Environment(\.handschriftAktiv) private var handschrift
    @Environment(\.dynamicTypeSize) private var grösse
    @Environment(\.scenePhase) private var phase
    @State private var links = false
    @State private var sprung = Blattsprung()
    @AccessibilityFocusState private var fokus: Blattziel?

    // Kein zweiter Aufruf der Erkennung. Nur tatsächlich gezeigte
    // Lesarten derselben Zeichnung heranziehen.
    private var blattzahl: Blattzahl? {
        Blattzahl(bestätigt: blatt.confirmedText, ausVorschau: blatt.fields.map(\.previewed)) { i in
            handschrift ? blatt.fields[i].shownProposal : nil
        }
    }

    private var anleitung: String {
        let eingabe = zahlÜbernehmen == nil ? "ein Zeichen" : "eine Ziffer"
        let start = handschrift
            ? "Schreibe " + eingabe + " pro Feld und tippe auf «Zeichen lesen». Du kannst auch die Tasten benutzen."
            : "Wähle mit den Tasten " + eingabe + " pro Feld."
        return start + " Bestätige jedes Feld einzeln. Mit dem Plus im gestrichelten Kasten fügst du ein Feld hinzu."
    }

    private var darfÜbernehmen: Bool {
        handschrift || !blatt.fields.contains(where: \.previewed)
    }

    var body: some View {
        NavigationStack {
            Blattrolle(sprung: sprung, fokussieren: { fokus = $0 }) { schmal in
                inhalt(schmal)
            }
            .onChange(of: handschrift) { _, aktiv in
                guard !aktiv else { return }
                // Auch bei einer Änderung im offenen Blatt keine neue
                // Auswertung. Die Zeichnungen und Tastenwahl bleiben sichtbar.
                blatt.discardPreviews()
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

    private func inhalt(_ schmal: Bool) -> some View {
        let layout = blattanordnung(schmal)
        return VStack(alignment: .leading, spacing: 15) {
            if let frage {
                Text(frage).font(.title3.bold()).accessibilityLabel(Text(frageGesprochen ?? frage))
            }
            Text(anleitung)
            Zielton(text: anleitung, fach: .mathematik, freigegeben: true, kennung: "zeichen-anleitung-ton") {}
                .buttonStyle(.bordered).controlSize(.large)
            blattknopf(blattseite(links: links, schmal: schmal), "zeichen-seite") {
                links.toggle()
                sprung.zeige(.stift(blatt.active))
            }
            Text("Deine Felder").font(.headline).accessibilityAddTraits(.isHeader)
                .accessibilityFocused($fokus, equals: .felder).id(Blattziel.felder)
            bestätigung
            feldauswahl
            if schmal {
                blattknopf(links ? "Direkt zu den Tasten" : "Direkt zur Schreibfläche", "zeichen-direkt") {
                    sprung.zeige(links ? .tasten : .stift(blatt.active))
                }
            }
            layout {
                if links { zeichnung }
                tasten(schmal)
                if !links { zeichnung }
            }
            blattknopf("Letztes Feld entfernen", "zeichen-entfernen") {
                guard blatt.fields.count > 1 else { return }
                felder[blatt.fields.count - 1] = Feld()
                blatt.removeLast()
                sprung.zeige(.felder)
            }.disabled(blatt.fields.count == 1)
            Text("Beim Schliessen verschwinden deine Zeichnungen. Das Blatt bewertet keine Rechnungen.")
                .font(.callout).foregroundStyle(.secondary)
        }
        .frame(maxWidth: 860, alignment: .leading)
    }

    @ViewBuilder private var bestätigung: some View {
        if let text = blatt.confirmedText {
            Text(text).font(.title.bold().monospacedDigit())
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityFocused($fokus, equals: .folge).id(Blattziel.folge)
                .accessibilityLabel(text.map { wort(String($0)) }.joined(separator: ", "))
                .accessibilityIdentifier("zeichen-folge")
            if let zahlÜbernehmen {
                if blattzahl?.vorschlagKorrigiert == true {
                    Text("Du hast den Vorschlag geändert. Jetzt zählt deine Wahl.")
                        .accessibilityIdentifier("zeichen-berichtigt")
                }
                blattknopf(alsAuswahl ? "Zahl zur Auswahl zeigen" : "Zahl ins Feld übernehmen", "zeichen-zahl-uebernehmen") {
                    guard phase == .active, darfÜbernehmen, let zahl = blattzahl, zahl.text == text else { return }
                    guard zahlÜbernehmen(zahl) else {
                        nichtÜbernommen = true
                        return
                    }
                    schliessen()
                }
                .buttonStyle(.borderedProminent).controlSize(.large)
                if nichtÜbernommen {
                    Text("Deine Zahl bleibt hier. Schliesse das Blatt und schau dir die Aufgabe noch einmal an.")
                        .accessibilityIdentifier("zeichen-nicht-uebernommen")
                } else if alsAuswahl {
                    Text("Du wählst deine Antwort erst bei der Aufgabe. Dort kannst du auch eine andere Zahl tippen.")
                } else {
                    Text("Du kannst die Zahl dort noch ändern. Erst beim Prüfen vergleichst du dein Ergebnis.")
                }
            } else if let übernehmen {
                if let index = Rechenwahl.index(für: text, unter: auswahl) {
                    blattknopf("«" + auswahl[index] + "» auswählen", "zeichen-uebernehmen") {
                        guard phase == .active, darfÜbernehmen, blatt.confirmedText == text else { return }
                        übernehmen(index)
                        schliessen()
                    }
                    .buttonStyle(.borderedProminent).controlSize(.large)
                    Text("Auf der Karte kannst du deine Auswahl ändern und prüfen.")
                } else {
                    Text("Du kannst weiterzeichnen oder auf der Karte selbst eine Antwort wählen.")
                }
            }
        }
    }

    private var feldauswahl: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: grösse.isAccessibilitySize ? 108 : 64))],
                  alignment: .leading, spacing: 8) {
            ForEach(0..<blatt.fields.count, id: \.self) { i in
                feldKnopf(i)
            }
            if blatt.fields.count < (zahlÜbernehmen == nil ? SymbolSheet.maximumFields : 2) {
                Button {
                    let stift = blatt.current.previewed
                    blatt.add()
                    sprung.zeige(stift ? .stift(blatt.active) : .tasten)
                } label: {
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
        return Button {
            blatt.select(i)
            sprung.zeige(.tasten)
        } label: {
            VStack(spacing: 3) {
                Text(feld.choice ?? "·").font(.title2.bold()).lineLimit(1).minimumScaleFactor(0.7)
                Image(systemName: feld.confirmed ? "checkmark.circle.fill" : "pencil")
                    .imageScale(.small)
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
        .accessibilityHint("Wählt dieses Feld und führt zum Tastenfeld.")
        .accessibilityValue(Text(feld.confirmed ? "Bestätigt" : "Offen"))
        .accessibilityAddTraits(aktiv ? .isSelected : [])
        .accessibilityIdentifier("zeichen-feld-\(i)")
    }

    private var zeichnung: some View {
        let i = blatt.active
        let id = felder[i].id
        return VStack(spacing: 10) {
            Text("Feld \(i + 1) von \(blatt.fields.count)").font(.headline)
                .accessibilityAddTraits(.isHeader)
                .accessibilityFocused($fokus, equals: .stift(i)).id(Blattziel.stift(i))
            AngepasstesZiffernfeld(original: felder[i].original, breit: true) { wert in
                guard phase == .active, i == blatt.active, felder.indices.contains(i), id == felder[i].id,
                      wert != felder[i].original else { return }
                felder[i].original = wert
                blatt.drawingChanged(at: i)
            }
            .id(id).frame(maxWidth: 320, maxHeight: 200)
            .clipShape(RoundedRectangle(cornerRadius: 18))
            .overlay { RoundedRectangle(cornerRadius: 18).strokeBorder(Color.indigo, lineWidth: 2).allowsHitTesting(false) }
            .accessibilityLabel("Schreibfeld \(i + 1)").accessibilityIdentifier("zeichen-stift")
            if handschrift {
                ZeichenLesetaste(titel: "Zeichen lesen", bestätigt: blatt.current.confirmed) {
                    guard phase == .active, handschrift, i == blatt.active, id == felder[i].id,
                          let bild = felder[i].original else { return }
                    let daten = SchreibblattView.eingabe(bild, punkte: true)
                    let art: ExpectedSymbols = zahlÜbernehmen == nil ? .digitsAndOperators : .digits
                    blatt.preview(daten.flatMap { Schriftleser.lesen($0, expected: art) })
                    sprung.zeige(.rückfrage)
                }
                .id("lesen-" + id.uuidString)
                .disabled(felder[i].original?.bounds.isEmpty != false)
                .frame(minHeight: 44).accessibilityIdentifier("zeichen-lesen")
            } else {
                Text("Das Lesen der Handschrift ist ausgeschaltet. Du kannst die Tasten benutzen.")
            }
            blattknopf("Zum Tastenfeld", "zeichen-zu-tasten") { sprung.zeige(.tasten) }
            blattknopf("Feld leeren", "zeichen-leeren") {
                guard i == blatt.active, id == felder[i].id else { return }
                felder[i] = Feld()
                blatt.drawingChanged(at: i)
                sprung.zeige(.stift(i))
            }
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

    private func tasten(_ schmal: Bool) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Tasten · Feld \(blatt.active + 1)").font(.headline)
                .accessibilityAddTraits(.isHeader)
                .accessibilityFocused($fokus, equals: .tasten).id(Blattziel.tasten)
            if blatt.current.previewed && !blatt.current.confirmed {
                Text(blatt.current.choice.map { "Ich lese vielleicht " + wort($0) + ". Stimmt das?" }
                     ?? "Was meinst du? Wähle ein Zeichen.")
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityIdentifier("zeichen-vorschlag")
                    .accessibilityFocused($fokus, equals: .rückfrage).id(Blattziel.rückfrage)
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
            } else if schmal {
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
            blattknopf("Das meine ich", "zeichen-bestaetigen") {
                guard phase == .active, handschrift || !blatt.current.previewed else { return }
                blatt.confirm()
                sprung.zeige(blatt.confirmedText == nil ? .felder : .folge)
            }
            .buttonStyle(.borderedProminent).controlSize(.large)
            .disabled(blatt.current.choice == nil || blatt.current.confirmed)
            .keyboardShortcut(.defaultAction)
            if blatt.current.previewed && !blatt.current.confirmed {
                blattknopf("Zur Rückfrage", "zeichen-zu-rueckfrage") { sprung.zeige(.rückfrage) }
            }
            blattknopf("Zur Schreibfläche", "zeichen-zu-stift") { sprung.zeige(.stift(blatt.active)) }
            blattknopf("Zu den Feldern", "zeichen-zu-feldern") { sprung.zeige(.felder) }
        }.frame(maxWidth: .infinity)
    }

    private func tastenreihe(_ zeichen: [String]) -> some View {
        HStack(spacing: 8) {
            ForEach(zeichen, id: \.self) { wert in
                Button {
                    blatt.choose(wert)
                } label: {
                    Text(wert).font(.title2.bold()).lineLimit(1).minimumScaleFactor(0.7)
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
