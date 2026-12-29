import SwiftUI
import TaskEngine

/// Zeigt ausschliesslich das vorgegebene Vorwissen. Im Lexikon sind
/// weder aufdeckbare Spuren noch Ergebnisse oder persönliche Texte.
struct Sachbeleg: View {
    let station: Lernstation

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(station.begriff ?? station.titel).font(.title2.bold()).accessibilityAddTraits(.isHeader)
                .accessibilityIdentifier("nmg-wort-" + station.code)
            Text(station.wissen).font(.title3).lineSpacing(4)
                .accessibilityIdentifier("nmg-erklaerung-" + station.code)
            Text("Chnobel · \(station.klasse). Klasse · " + station.titel + " · " + station.code)
                .font(.footnote)
            if station.sportplanung { Text(station.planhinweis).font(.callout) }
            Zielton(text: station.wissen, fach: station.fach, freigegeben: true,
                    kennung: "sachbeleg-ton-" + station.code, bezeichnung: "Erklärung zu " + station.titel) {}
                .buttonStyle(.borderless)
        }.padding(.vertical, 6)
    }
}

struct Sachlexikon: View {
    let klasse: Int
    var fach: Reisefach = .nmg
    private var titel: String {
        switch fach {
        case .informatik: "Medien und Daten"
        case .musik: "Musikwörter"
        case .sport: "Sportwörter"
        case .gestalten: "Bildwörter"
        case .technik: "Werkstattwörter"
        default: "Sachlexikon"
        }
    }
    @State private var suche = ""
    @State private var nurKlasse = true
    @Environment(\.scenePhase) private var phase

    var body: some View {
        let text = suche.trimmingCharacters(in: .whitespacesAndNewlines)
        let treffer = Lernstation.liste(fach).filter { s in
            (!nurKlasse || klasse == s.klasse) && (text.isEmpty ||
                (s.begriff ?? "").localizedStandardContains(text) ||
                s.titel.localizedStandardContains(text) || s.code.localizedStandardContains(text))
        }.sorted { ($0.begriff ?? "").localizedStandardCompare($1.begriff ?? "") == .orderedAscending }
        return List {
            Section {
                TextField("Begriff, Titel oder Code", text: $suche)
                    .autocorrectionDisabled().textInputAutocapitalization(.never)
                    .privacySensitive().writingToolsBehavior(.disabled)
                    .accessibilityIdentifier("nmg-lexikon-suche")
                if !suche.isEmpty { Button("Suche leeren") { suche = "" } }
                Toggle("Nur \(klasse). Klasse", isOn: $nurKlasse)
                    .accessibilityIdentifier("nmg-lexikon-klasse")
                Text("Die Erklärung stammt jeweils aus einer Station. Dasselbe Wort kann dir in verschiedenen Themen begegnen.")
                    .font(.callout)
            }
            Section("\(treffer.count) Erklärungen") {
                if treffer.isEmpty { Text("Versuche ein kürzeres Wort oder schau in allen Klassen nach.") }
                ForEach(treffer) { s in
                    DisclosureGroup {
                        Sachbeleg(station: s)
                    } label: {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(s.begriff ?? s.titel).font(.headline)
                            Text("\(s.klasse). Klasse · " + s.bereich).font(.callout)
                        }.frame(minHeight: 44)
                    }.accessibilityIdentifier("nmg-lexikon-" + s.code)
                }
            }
        }.navigationTitle(titel).navigationBarTitleDisplayMode(.inline)
            .scrollDismissesKeyboard(.interactively)
            .onChange(of: phase) { if phase == .background { suche = "" } }
    }
}
