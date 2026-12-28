import SwiftUI
import TaskEngine

@MainActor
struct WerkspurView: View {
    let werk: Werkspur
    let rückblick: Bool
    let senden: (Werkspur.Zug) -> Void
    @State private var idee: Int?
    @State private var grund: Werkspur.Grund?
    @Binding var werkzeug: Bool
    @State private var ändern = false

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            if !rückblick {
                Text("Meine Werkmappe").font(.title2.bold()).accessibilityAddTraits(.isHeader)
                Text("Du kannst auf Papier skizzieren und jemandem deine Idee erklären. Das Heft merkt sich deine Auswahl. Beides darf unterschiedlich aussehen.")
                    .font(.callout)
            }
            if !werk.schritte.isEmpty { verlauf }
            if !rückblick && !werk.beendet {
                if werk.schritte.isEmpty {
                    Text("Wie möchtest du anfangen? Beide Vorschläge sind möglich.").font(.headline)
                    ForEach(werk.ideen.indices, id: \.self) { i in
                        Button(werk.ideen[i]) { senden(.beginnen(i)) }
                            .accessibilityIdentifier("werk-idee-\(i)")
                    }
                    Button("Ohne Eintrag zur Frage") { senden(.auslassen) }
                        .accessibilityIdentifier("werk-auslassen")
                } else {
                    vergleichen
                }
            }
            if !rückblick && werk.beendet {
                Text(werk.schritte.isEmpty ? "Du hast die Planung ausgelassen." : "Deine Planung ist in der Mappe.")
                    .accessibilityIdentifier("werk-fertig")
            }
            werkzeuge
                .id("werk-anfang")
        }
        .padding(16).frame(maxWidth: .infinity, alignment: .leading)
        .background(.background, in: RoundedRectangle(cornerRadius: 18))
    }

    @ViewBuilder private var verlauf: some View {
        Text(werk.merkmal).font(.headline).accessibilityIdentifier("werk-merkmal")
        ForEach(werk.schritte.indices, id: \.self) { i in
            VStack(alignment: .leading, spacing: 6) {
                Text(i == 0 ? "Anfang" : "Überarbeitung \(i)").font(.headline)
                Text(werk.text(werk.schritte[i]))
            }.padding(12).frame(maxWidth: .infinity, alignment: .leading)
                .background(.teal.opacity(0.11), in: RoundedRectangle(cornerRadius: 12))
                .accessibilityElement(children: .combine).accessibilityIdentifier("werk-plan-\(i)")
        }
    }

    @ViewBuilder private var vergleichen: some View {
        if !ändern {
            Text("Schau auf deinen Entwurf. " + werk.merkmal).font(.headline)
            ForEach(Werkspur.Blick.allCases, id: \.rawValue) { b in
                Button { senden(.einschätzen(b)) } label: {
                    Label(b.rawValue, systemImage: werk.aktuell?.blick == b ? "checkmark.circle.fill" : "circle")
                }.accessibilityAddTraits(werk.aktuell?.blick == b ? .isSelected : [])
                    .disabled(werk.aktuell?.blick == b)
                    .accessibilityIdentifier("werk-blick-" + b.rawValue)
            }
        }
        if werk.aktuell?.blick != nil {
            Text(werk.hinweis).font(.headline).accessibilityIdentifier("werk-hinweis")
            if ändern {
                überarbeitung
            } else {
                Button("Eine Änderung planen") {
                    idee = nil
                    grund = nil
                    ändern = true
                }.accessibilityIdentifier("werk-aendern")
                Button("Planung abschliessen") { senden(.beenden) }
                    .accessibilityIdentifier("werk-abschliessen")
            }
        }
    }

    @ViewBuilder private var überarbeitung: some View {
        Text("Was behältst du bei? Was willst du ändern? Du darfst auch bei deiner Idee bleiben und ein Detail ändern.")
        ForEach(werk.ideen.indices, id: \.self) { i in
            Button { idee = i } label: {
                Label(werk.ideen[i], systemImage: idee == i ? "checkmark.circle.fill" : "circle")
            }.accessibilityAddTraits(idee == i ? .isSelected : [])
                .accessibilityIdentifier("werk-neu-\(i)")
        }
        Text("Warum änderst du etwas? Erzähle es und wähle einen passenden Satz.").font(.headline)
        ForEach(Werkspur.Grund.allCases, id: \.rawValue) { g in
            Button { grund = g } label: {
                Label(g.rawValue, systemImage: g == grund ? "checkmark.circle.fill" : "circle")
            }.accessibilityAddTraits(grund == g ? .isSelected : [])
                .accessibilityIdentifier("werk-grund-" + g.rawValue)
        }
        Button("Änderung übernehmen") {
            guard let idee, let grund else { return }
            senden(.ändern(idee, grund))
            ändern = false
        }.buttonStyle(.borderedProminent).disabled(idee == nil || grund == nil)
            .accessibilityIdentifier("werk-uebernehmen")
        Button("Bei meinem Plan bleiben") { ändern = false }
    }

    private func werkzeugknopf(_ titel: String, _ id: String) -> some View {
        Button {
            werkzeug.toggle()
        } label: {
            HStack {
                Text(titel).font(.headline).multilineTextAlignment(.leading)
                Spacer(minLength: 8)
                Image(systemName: werkzeug ? "chevron.up" : "chevron.down").accessibilityHidden(true)
            }
            .frame(maxWidth: .infinity, minHeight: 44)
            .contentShape(Rectangle())
        }
        .accessibilityValue(Text(werkzeug ? "Geöffnet" : "Geschlossen"))
        .accessibilityHint(Text(werkzeug ? "Werkzeug schliessen" : "Werkzeug zeigen"))
        .accessibilityIdentifier(id)
    }

    @ViewBuilder private var werkzeuge: some View {
        if let bild = werk.bild, !rückblick || bild.begonnen {
            VStack(alignment: .leading, spacing: 12) {
                werkzeugknopf(rückblick ? "Mein Hell-Dunkel-Bild" : "Zusatz · Hell und Dunkel", "werk-kontrast")
                if werkzeug {
                    KontrasttafelView(tafel: bild, rückblick: rückblick, senden: { senden(.bild($0)) })
                }
            }
        }
        if let falten = werk.falten, !rückblick || !falten.reihe.isEmpty {
            VStack(alignment: .leading, spacing: 12) {
                werkzeugknopf(rückblick ? "Meine Papierbrücke" : "Zusatz · Papierbrücke", "werk-bruecke")
                if werkzeug {
                    FaltprobeView(probe: falten, rückblick: rückblick, senden: { senden(.falten($0)) })
                }
            }
        }
    }
}
