import InputKit
import SwiftUI

/// Die Werkstatt zeigt das Blatt oberhalb der ganzen Liste. Die Eingabe
/// gehört entweder zur Aufgabe oder zum gerade geöffneten Zwischenschritt.
@MainActor
struct BruchEingabe: View {
    struct Ziel: Identifiable {
        let id = UUID()
        let art: Stellenblatt.Art
        let titel: String
        let eingabe: Binding<String>
    }

    @Binding var eingabe: String
    let aufgabe: Bool
    @Binding var ziel: Ziel?
    let beginnen: () -> Void
    @Environment(\.scenePhase) private var phase

    private var titel: String { aufgabe ? "die Bruchaufgabe" : "deinen Rechenschritt" }

    var body: some View {
        Button {
            guard phase == .active, ziel == nil else { return }
            beginnen()
            ziel = Ziel(art: aufgabe ? .bruchaufgabe : .bruchwert, titel: titel, eingabe: $eingabe)
        } label: {
            Label("Mit Stift, Finger oder Tasten", systemImage: "pencil.tip")
                .multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                .contentShape(Rectangle())
        }
        .buttonStyle(.bordered)
        .accessibilityLabel("Schreibblatt für " + titel)
        .accessibilityHint("Erst beim Übernehmen ersetzt du den Eintrag.")
        .accessibilityIdentifier(aufgabe ? "bruch-blatt-aufgabe" : "bruch-blatt-schritt")
    }
}
