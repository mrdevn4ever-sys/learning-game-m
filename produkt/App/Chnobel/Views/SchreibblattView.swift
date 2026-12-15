import InputKit
import PencilKit
import RecognitionKit
import SwiftUI

/// Freie Einzelziffern ohne Aufgabenbezug. Weder Zeichnung noch Lesart verlassen diese Seite.
@MainActor
struct SchreibblattView: View {
    @State private var drawing = PKDrawing()
    @State private var suggestion: Int?
    @State private var chosen: Int?
    @State private var previewed = false
    @State private var confirmed = false
    @State private var page = UUID()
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
                Label("Deine Ziffer", systemImage: "pencil.tip").font(.largeTitle.bold())
                    .accessibilityAddTraits(.isHeader)
                Text("Schreibe eine Ziffer mit dem Finger oder dem Stift ins Feld. Du kannst auch direkt eine Taste wählen.")
                    .font(.title3)
                layout {
                    writingArea
                    keypad
                }
                if confirmed, let chosen {
                    Label("Du hast die Ziffer \\(chosen) gewählt.", systemImage: "checkmark.circle.fill")
                        .font(.title2.bold())
                        .accessibilityIdentifier("blatt-bestaetigt")
                }
                Text("Hier wird nichts bewertet. Wenn du das Blatt verlässt, verschwindet deine Zeichnung.")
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
            Ziffernfeld { value in
                drawing = value
                suggestion = nil
                chosen = nil
                previewed = false
                confirmed = false
            }
            .id(page)
            .frame(maxWidth: .infinity)
            .frame(height: 280)
            .clipShape(RoundedRectangle(cornerRadius: 20))
            .overlay {
                RoundedRectangle(cornerRadius: 20).stroke(.secondary, style: StrokeStyle(lineWidth: 2, dash: [7]))
                    .allowsHitTesting(false)
            }
            .accessibilityLabel("Zeichenfeld für eine Ziffer")
            .accessibilityIdentifier("blatt-feld")
            Button {
                suggestion = Self.read(drawing)
                chosen = suggestion
                previewed = true
                confirmed = false
            } label: {
                Label("Ziffer lesen", systemImage: "eye").frame(minHeight: 44)
            }
            .disabled(drawing.strokes.isEmpty)
            .accessibilityIdentifier("blatt-lesen")
            Button("Neues Blatt") {
                drawing = PKDrawing()
                suggestion = nil
                chosen = nil
                previewed = false
                confirmed = false
                page = UUID()
            }
            .frame(minHeight: 44)
            .accessibilityIdentifier("blatt-neu")
        }
    }

    private var keypad: some View {
        VStack(alignment: .leading, spacing: 14) {
            if previewed {
                if let suggestion {
                    Text("Ich lese vielleicht \\(suggestion). Stimmt das?")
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
                        chosen = number
                        confirmed = false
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
            Button("Das meine ich") { confirmed = true }
                .buttonStyle(.borderedProminent).controlSize(.large)
                .keyboardShortcut(.defaultAction)
                .disabled(chosen == nil || confirmed)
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
    let changed: (PKDrawing) -> Void

    func makeUIView(context: Context) -> PKCanvasView {
        let view = PKCanvasView()
        view.overrideUserInterfaceStyle = .light
        view.backgroundColor = .white
        view.drawingPolicy = .anyInput
        view.tool = PKInkingTool(.pen, color: .black, width: 7)
        view.isScrollEnabled = false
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
