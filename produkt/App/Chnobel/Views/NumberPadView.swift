import SwiftUI

@MainActor
struct NumberPadView: View {
    @Bindable var session: NotebookSession
    let titelFokus: AccessibilityFocusState<Bool>.Binding
    let berichtÖffnen: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass

    var body: some View {
        let layout = horizontalSizeClass == .compact || typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(spacing: 8))
            : AnyLayout(HStackLayout(alignment: .bottom, spacing: 12))
        let schmal = horizontalSizeClass == .compact || typeSize >= .xxLarge
        let kopf = schmal ? AnyLayout(VStackLayout(alignment: .leading, spacing: 6))
            : AnyLayout(HStackLayout(spacing: 8))
        VStack(spacing: 8) {
            kopf {
                Text("Ziffernblock").font(.headline).accessibilityIdentifier("number-pad-title")
                    .accessibilityFocused(titelFokus)
                if !schmal { Spacer(minLength: 4) }
                Button(action: berichtÖffnen) {
                    Label("Bericht", systemImage: "list.bullet.rectangle")
                        .labelStyle(.titleAndIcon)
                        .padding(.horizontal, 8)
                        .frame(minWidth: 44, minHeight: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .foregroundStyle(.tint)
                .accessibilityIdentifier("show-report")
                if !schmal { Spacer(minLength: 4) }
                Text(session.draft.text.isEmpty ? "Antwort: —" : "Antwort: \(session.draft.text)")
                    .font(.title3.monospacedDigit()).accessibilityIdentifier("answer-draft")
            }
            layout {
                Grid(horizontalSpacing: 8, verticalSpacing: 8) {
                    ForEach(0..<3, id: \.self) { zeile in
                        GridRow {
                            ForEach(1...3, id: \.self) { spalte in digitButton(zeile * 3 + spalte) }
                        }
                    }
                    GridRow {
                        Button(action: session.deleteDigit) {
                            Image(systemName: "delete.left").frame(maxWidth: .infinity, minHeight: 48)
                        }.accessibilityLabel("Letzte Ziffer löschen").accessibilityIdentifier("digit-delete")
                        digitButton(0)
                        Button(action: session.clearDigits) {
                            ViewThatFits(in: .horizontal) {
                                Text("Leeren").fixedSize()
                                Image(systemName: "xmark.circle")
                            }
                            .frame(maxWidth: .infinity, minHeight: 48)
                            .contentShape(Rectangle())
                        }.accessibilityLabel("Leeren").accessibilityIdentifier("digit-clear")
                    }
                }.buttonStyle(.bordered)
                .disabled(session.state.isClosed)
                Button(action: session.submit) {
                    Label("Abgeben", systemImage: "checkmark")
                        .labelStyle(.titleAndIcon).frame(minWidth: 90, minHeight: 48)
                }
                .buttonStyle(.borderedProminent).controlSize(.large)
                .disabled(session.draft.value == nil || session.state.isClosed)
                .accessibilityIdentifier("submit-answer")
            }
        }
        .padding(.horizontal, 20).padding(.vertical, 12)
        .frame(maxWidth: typeSize.isAccessibilitySize ? .infinity : 760)
        .frame(maxWidth: .infinity)
        .background(.regularMaterial)
    }

    private func digitButton(_ digit: Int) -> some View {
        Button { session.digit(digit) } label: {
            Text(String(digit)).font(.title2.monospacedDigit()).frame(maxWidth: .infinity, minHeight: 48)
        }
        .keyboardShortcut(KeyEquivalent(Character(String(digit))), modifiers: [])
        .accessibilityLabel("Ziffer \(digit)")
        .accessibilityIdentifier("digit-\(digit)")
    }
}
