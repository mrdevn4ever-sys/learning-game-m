import InputKit
import PencilKit
import RecognitionKit
import SwiftUI

/// Eine oder zwei freie Ziffern ohne Aufgabenbezug. Weder Zeichnung noch Lesart verlassen diese Seite.
@MainActor
struct SchreibblattView: View {
    private struct Ink {
        let id = UUID()
        var drawing: PKDrawing?
        var hatTinte = false
    }

    @State private var sheet = DigitSheet()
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
                Text("Hier wird nichts bewertet. Wenn du das Blatt verlässt, verschwinden deine Zeichnungen.")
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: 860, alignment: .leading)
            .padding(24)
            .fontDesign(.rounded)
        }
        .background(Color(uiColor: .systemGroupedBackground))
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
            Button {
                guard let original = pages[sheet.active].drawing else { return }
                let reading = Self.read(original)
                sheet.preview(reading)
            } label: {
                Label("Ziffer lesen", systemImage: "eye").frame(minHeight: 44)
            }
            .disabled(!pages[sheet.active].hatTinte)
            .accessibilityIdentifier("blatt-lesen")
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
            Ziffernfeld(original: pages[index].drawing) { value in
                // Ein alter Canvas kann beim Leeren noch eine Änderung melden.
                guard pages[index].id == id else { return }
                // Keine Strichlisten während der Geste für die Aktualisierung
                // der Schaltflächen erstellen. Erst «Ziffer lesen» benötigt sie.
                pages[index].drawing = value
                pages[index].hatTinte = !value.bounds.isEmpty
                sheet.drawingChanged(at: index)
            }
            .id(id)
            .frame(maxWidth: .infinity)
            .frame(height: 220)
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
            if sheet.current.previewed {
                if let suggestion = chosen {
                    Text("Ich lese vielleicht \(suggestion). Stimmt das?")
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
        let strokes = drawing.strokes
        guard (1...3).contains(strokes.count) else { return nil }
        var remaining = 2048
        var samples: [[StrokePoint]] = []
        for stroke in strokes {
            let path = stroke.path
            guard path.count >= 2, path.count <= remaining else { return nil }
            remaining -= path.count
            samples.append(path.map { point in
                let p = point.location.applying(stroke.transform)
                return StrokePoint(x: Double(p.x), y: Double(p.y), elapsed: point.timeOffset)
            })
        }
        return DigitReader().suggest(StrokeInput(strokes: samples))
    }
}

private struct Ziffernfeld: UIViewRepresentable {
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

    func makeCoordinator() -> Coordinator { Coordinator(changed: changed) }

    func updateUIView(_ uiView: PKCanvasView, context: Context) {
        context.coordinator.changed = changed
    }

    @MainActor
    final class Coordinator: NSObject, PKCanvasViewDelegate {
        var changed: (PKDrawing) -> Void

        init(changed: @escaping (PKDrawing) -> Void) { self.changed = changed }

        func canvasViewDrawingDidChange(_ canvasView: PKCanvasView) {
            changed(canvasView.drawing)
        }
    }
}
