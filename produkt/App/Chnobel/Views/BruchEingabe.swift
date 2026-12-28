import InputKit
import SwiftUI

/// Erst nach der Übernahme darf das normale Zahlenfeld geändert werden.
/// Der Bestätigungsschritt der Aufgabe bleibt davon getrennt.
@MainActor
struct BruchEingabe: View {
    @Binding var eingabe: String
    let aufgabe: Bool

    var body: some View {
        WertblattTaste(art: aufgabe ? .bruchaufgabe : .bruchwert,
                       titel: aufgabe ? "die Bruchaufgabe" : "deinen Rechenschritt",
                       kennung: aufgabe ? "bruch-blatt-aufgabe" : "bruch-blatt-schritt",
                       wert: $eingabe, beginnen: {})
            .buttonStyle(.bordered)
    }
}
