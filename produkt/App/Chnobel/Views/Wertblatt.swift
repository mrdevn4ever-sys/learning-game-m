import InputKit
import PencilKit
import RecognitionKit
import SwiftUI

extension EnvironmentValues {
    /// Beim Öffnen eines Blatts im Vollbild darf die darunterliegende
    /// Hausaufgabe ihren Entwurf behalten. Im Hintergrund wird er gelöscht.
    @Entry var wertblattOffen: Binding<Bool>? = nil
}

/// Das Blatt erhält ausschliesslich die Art der Eingabe. Es sieht weder den
/// alten Feldinhalt noch eine Musterlösung. Das Original bleibt bis zum
/// Schliessen in dieser Ansicht. Der Aufrufer erhält nur die bestätigte Folge.
@MainActor
struct WertblattTaste: View {
    let art: Stellenblatt.Art
    let titel: String
    let kennung: String
    @Binding var wert: String
    let beginnen: () -> Void
    @Environment(\.scenePhase) private var phase
    @Environment(\.wertblattOffen) private var sitzung
    @State private var offen = false

    var body: some View {
        Button {
            guard phase == .active else { return }
            beginnen()
            sitzung?.wrappedValue = true
            offen = true
        } label: {
            Label("Mit Stift, Finger oder Tasten", systemImage: "pencil.tip")
                .multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
                .frame(minHeight: 44)
        }
        .accessibilityLabel("Schreibblatt für " + titel)
        .accessibilityHint("Erst beim Übernehmen ersetzt du den Eintrag.")
        .accessibilityIdentifier(kennung)
        .sheet(isPresented: $offen, onDismiss: { sitzung?.wrappedValue = false }) {
            Wertblatt(art, titel: titel) { folge in
                guard offen, phase == .active else { return }
                wert = folge
            }
        }
        .onChange(of: phase) { if phase == .background { offen = false } }
    }
}

@MainActor
struct Wertblatt: View {
    private struct Spur {
        let id = UUID()
        var bild: PKDrawing?
    }

    private enum Ziel: Hashable { case folge, block, stift, vorschau }
    private let titel: String
    private let titelGesprochen: String
    private let vorschau: ((String) -> String?)?
    private let abgeben: (String) -> Void
    @State private var blatt: Stellenblatt
    @State private var spuren = [Spur()]
    @State private var links = false
    @State private var ziel = Ziel.folge
    @State private var sprung = 0
    @AccessibilityFocusState private var fokus: Ziel?
    @Environment(\.dismiss) private var schliessen
    @Environment(\.scenePhase) private var phase
    @Environment(\.handschriftAktiv) private var handschrift
    @Environment(\.dynamicTypeSize) private var grösse
    @Environment(\.horizontalSizeClass) private var breite

    init(_ art: Stellenblatt.Art, titel: String, titelGesprochen: String? = nil,
         vorschau: ((String) -> String?)? = nil, abgeben: @escaping (String) -> Void) {
        self.titel = titel
        self.titelGesprochen = titelGesprochen ?? titel
        self.vorschau = vorschau
        self.abgeben = abgeben
        _blatt = State(initialValue: Stellenblatt(art))
    }

    private var layout: AnyLayout {
        breite == .compact || grösse.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 16))
            : AnyLayout(HStackLayout(alignment: .top, spacing: 18))
    }

    private var anleitung: String {
        switch blatt.art {
        case .uhr: "Erst die Stunden. Dann tippe auf den Doppelpunkt und gib zwei Minutenstellen ein."
        case .geld: "Erst die Franken. Für Rappen tippe auf den Punkt und gib zwei Stellen ein."
        case .mass: "Für Stellen nach dem Komma tippe auf die Kommataste. Die Einheit bleibt im Aufgabenfeld."
        case .ganz: "Schreibe die ganze Zahl ohne Leerzeichen."
        case .vorzeichen: "Für eine negative Zahl setze zuerst das Minus in ein eigenes Feld."
        case .zwischenwert: "Ein Minus kommt ganz nach vorne. Für Nachkommastellen gibt es die Kommataste."
        case .rechnung: "Jedes Zeichen hat ein Feld. Kommas und Klammern wählst du mit den Tasten."
        case .bruchaufgabe: "Setze den Bruchstrich mit der Taste /. Zum Teilen brauchst du ÷, zum Vergleichen das Fragezeichen. Beispiel 1/2 ? 2/3."
        case .bruchwert: "Eine Ziffer pro Feld. Für einen Bruch setze zwischen die Zahlen die Taste /. Ein Minus kommt ganz nach vorne."
        }
    }

    private var trennwort: String? {
        switch blatt.art {
        case .uhr: "Doppelpunkt · Minuten"
        case .geld: "Punkt · Rappen"
        case .mass, .zwischenwert: "Komma · Nachkommastellen"
        default: nil
        }
    }

    private var mitZeichen: Bool {
        blatt.art == .rechnung || blatt.art == .bruchaufgabe ||
            (blatt.active == 0 && (blatt.art == .vorzeichen || blatt.art == .zwischenwert || blatt.art == .bruchwert))
    }

    var body: some View {
        NavigationStack {
            ScrollViewReader { scroll in
                ScrollView {
                    VStack(alignment: .leading, spacing: 14) {
                        Text(titel).font(.title3.bold()).accessibilityLabel(Text(titelGesprochen))
                            .accessibilityAddTraits(.isHeader)
                            .accessibilityIdentifier("wert-ziel")
                        Text(anleitung)
                        übersicht
                        bedienung
                        layout {
                            if links { zeichnung }
                            block
                            if !links { zeichnung }
                        }
                        Button(links ? "Schreibfläche nach rechts oder unten" : "Schreibfläche nach links oder oben") {
                            links.toggle()
                            zeige(.stift)
                        }.frame(minHeight: 44)
                        Text(vorschau == nil
                             ? "Deine Zeichnungen bleiben hier, bis du schliesst oder die App verlässt. Beim Übernehmen ersetzt du das ganze Feld. Prüfen kannst du danach."
                             : "Beim Schliessen oder Verlassen der App verschwinden die Zeichnungen. Du wählst eine Antwort. Ändern und prüfen kannst du sie auf der Karte.")
                            .font(.callout)
                    }.fontDesign(.rounded).padding(18)
                }
                .onChange(of: sprung) {
                    guard phase == .active else { return }
                    let nummer = sprung, ort = ziel
                    Task { @MainActor in
                        await Task.yield()
                        guard phase == .active, nummer == sprung, ort == ziel else { return }
                        scroll.scrollTo(ort, anchor: .top)
                        fokus = ort
                    }
                }
            }
            .navigationTitle("Schreibblatt")
            .navigationBarTitleDisplayMode(.inline)
            .background(Color(uiColor: .systemGroupedBackground))
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Schliessen") { schliessen() }
                        .accessibilityIdentifier("wert-schliessen")
                }
            }
        }
        .privacySensitive()
        .opacity(phase == .active ? 1 : 0)
        .accessibilityHidden(phase != .active)
        .onChange(of: handschrift) {
            if !handschrift { blatt.disablePreview() }
        }
        .onChange(of: phase) {
            if phase != .active { fokus = nil }
            if phase == .background {
                blatt = Stellenblatt(blatt.art)
                spuren = [Spur()]
                schliessen()
            }
        }
    }

    private func zeige(_ ort: Ziel) {
        ziel = ort
        sprung += 1
    }

    private func wort(_ zeichen: String) -> String {
        switch zeichen {
        case "+": "plus"
        case "−": "minus"
        case "×": "mal"
        case "÷": "geteilt durch"
        case "/": "Bruchstrich"
        case "?": "Vergleichen"
        case "(": "Klammer auf"
        case ")": "Klammer zu"
        case ",": "Komma"
        case ".": "Punkt"
        case ":": "Doppelpunkt"
        default: zeichen
        }
    }

    private var übersicht: some View {
        VStack(alignment: .leading, spacing: 10) {
            if let folge = blatt.confirmedText {
                Text(folge).font(.title2.bold().monospacedDigit())
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityLabel(folge.map { wort(String($0)) }.joined(separator: ", "))
                    .accessibilityIdentifier("wert-folge")
                    .accessibilityFocused($fokus, equals: .folge)
                if let vorschau {
                    if let wahl = vorschau(folge) {
                        übernahme(folge, titel: "«" + wahl + "» auswählen")
                    } else {
                        Text("Diesen Wert gibt es auf der Karte nicht. Du kannst die Ziffern ändern oder zur Karte zurückgehen.")
                            .accessibilityIdentifier("wert-keine-wahl")
                    }
                } else {
                    übernahme(folge, titel: "Ins Feld übernehmen")
                }
            } else if let hinweis = blatt.hinweis {
                Text(hinweis).font(.headline)
                    .accessibilityFocused($fokus, equals: .folge)
                    .accessibilityIdentifier("wert-hinweis")
            }
            LazyVGrid(columns: [GridItem(.adaptive(minimum: grösse.isAccessibilitySize ? 96 : 56))],
                      alignment: .leading, spacing: 8) {
                ForEach(blatt.fields.indices, id: \.self) { i in feld(i) }
            }
        }
        .id(Ziel.folge)
    }

    private func übernahme(_ folge: String, titel: String) -> some View {
        Button(titel) {
            guard phase == .active, let text = blatt.confirmedText, text == folge,
                  handschrift || !blatt.fields.contains(where: \.previewed) else { return }
            if let vorschau, vorschau(text) == nil { return }
            abgeben(text)
            schliessen()
        }
        .buttonStyle(.borderedProminent).controlSize(.large)
        .accessibilityIdentifier("wert-uebernehmen")
    }

    private func feld(_ i: Int) -> some View {
        let feld = blatt.fields[i]
        let gewählt = blatt.active == i
        let trenner = blatt.trennung == i
        let vor = trenner ? (trennwort ?? "") + ", " : ""
        let text = feld.choice.map(wort) ?? "leer"
        return Button {
            blatt.select(i)
            zeige(.block)
        } label: {
            VStack(spacing: 3) {
                HStack(spacing: 2) {
                    if trenner { Text(blatt.art == .uhr ? ":" : (blatt.art == .geld ? "." : ",")) }
                    Text(feld.choice ?? "·")
                }.font(.title2.bold())
                Image(systemName: feld.confirmed ? "checkmark.circle.fill" : "pencil")
            }.frame(maxWidth: .infinity, minHeight: 54)
        }
        .buttonStyle(.bordered).tint(gewählt ? Color.indigo : Color.secondary)
        .overlay {
            if gewählt {
                RoundedRectangle(cornerRadius: 10).strokeBorder(Color.indigo, lineWidth: 3)
                    .allowsHitTesting(false)
            }
        }
        .accessibilityLabel("\(vor)Feld \(i + 1), \(text)")
        .accessibilityValue(feld.confirmed ? "Bestätigt" : "Offen")
        .accessibilityAddTraits(gewählt ? .isSelected : [])
        .accessibilityIdentifier("wert-feld-\(i)")
    }

    private func anhängen(trennen: Bool) {
        guard (trennen ? blatt.canSplit : blatt.canAdd) else { return }
        if trennen { blatt.split() } else { blatt.add() }
        spuren.append(Spur())
        zeige(.block)
    }

    private var bedienung: some View {
        VStack(alignment: .leading, spacing: 8) {
            Button("Nächstes Feld") { anhängen(trennen: false) }
                .disabled(!blatt.canAdd).frame(minHeight: 44)
                .accessibilityIdentifier("wert-weiter")
            if let trennwort, blatt.trennung == nil {
                Button(trennwort) { anhängen(trennen: true) }
                    .disabled(!blatt.canSplit).frame(minHeight: 44)
                    .accessibilityIdentifier("wert-trennen")
            }
            if blatt.fields.count > 1 {
                Button("Letztes Feld entfernen") {
                    guard blatt.fields.count > 1 else { return }
                    blatt.removeLast()
                    spuren.removeLast()
                    zeige(.folge)
                }.frame(minHeight: 44).accessibilityIdentifier("wert-entfernen")
            }
        }.buttonStyle(.bordered)
    }


    private var zeichnung: some View {
        let i = blatt.active
        let id = spuren[i].id
        return VStack(alignment: .leading, spacing: 10) {
            Text("Schreibfläche · Feld \(i + 1)").font(.headline)
                .accessibilityFocused($fokus, equals: .stift)
            AngepasstesZiffernfeld(original: spuren[i].bild, breit: true) { bild in
                guard phase == .active, i == blatt.active, spuren.indices.contains(i),
                      spuren[i].id == id, bild != spuren[i].bild else { return }
                spuren[i].bild = bild
                blatt.drawingChanged(at: i)
            }
            .id(id).frame(maxWidth: 320, maxHeight: 200)
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .overlay { RoundedRectangle(cornerRadius: 16).strokeBorder(Color.indigo, lineWidth: 2).allowsHitTesting(false) }
            .accessibilityLabel("Schreibfläche für Feld \(i + 1)")
            .accessibilityHint("Schreibe hier oder wähle ein Zeichen auf dem Tastenfeld.")
            .accessibilityIdentifier("wert-stift")
            if handschrift {
                ZeichenLesetaste(titel: "Zeichen lesen", bestätigt: blatt.current.confirmed) {
                    guard phase == .active, handschrift, i == blatt.active, id == spuren[i].id,
                          let original = spuren[i].bild else { return }
                    let art: ExpectedSymbols = mitZeichen ? .digitsAndOperators : .digits
                    let daten = SchreibblattView.eingabe(original, punkte: true)
                    blatt.preview(daten.flatMap { Schriftleser.lesen($0, expected: art) })
                    zeige(.vorschau)
                }
                .id("lesen-" + id.uuidString)
                .disabled(spuren[i].bild?.bounds.isEmpty != false)
                .frame(minHeight: 44).accessibilityIdentifier("wert-lesen")
            } else {
                Text("Das Lesen der Handschrift ist ausgeschaltet. Du kannst zeichnen und die Tasten benutzen.")
            }
            Button("Feld leeren") {
                guard i == blatt.active, id == spuren[i].id else { return }
                spuren[i] = Spur()
                blatt.drawingChanged(at: i)
            }.frame(minHeight: 44).accessibilityIdentifier("wert-leeren")
            Button("Zum Tastenfeld") { zeige(.block) }.frame(minHeight: 44)
                .accessibilityIdentifier("wert-zu-tasten")
        }.frame(maxWidth: .infinity).id(Ziel.stift)
    }

    private var rückfrage: String {
        let feld = blatt.current
        if let zeichen = feld.choice {
            if feld.confirmed { return "Bestätigt · " + wort(zeichen) }
            return feld.previewed ? "Ich lese vielleicht " + wort(zeichen) + ". Stimmt das?" : "Gewählt · " + wort(zeichen)
        }
        if feld.previewed { return "Was meinst du? Wähle selbst oder schreibe neu." }
        return mitZeichen || blatt.art == .bruchwert ? "Wähle ein Zeichen." : "Wähle eine Ziffer."
    }

    private var block: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Tasten · Feld \(blatt.active + 1)").font(.headline)
                .accessibilityFocused($fokus, equals: .block)
            Text(rückfrage).fixedSize(horizontal: false, vertical: true)
                .accessibilityIdentifier("wert-vorschau").id(Ziel.vorschau)
                .accessibilityFocused($fokus, equals: .vorschau)
            reihe(["1", "2", "3"])
            reihe(["4", "5", "6"])
            reihe(["7", "8", "9"])
            if blatt.art == .rechnung {
                reihe(["0", "+", "−"])
                reihe(["×", "÷", ","])
                reihe(["(", ")"])
            } else if blatt.art == .bruchaufgabe {
                reihe(["0", "/", "?"])
                reihe(["+", "−", "×"])
                reihe(["÷", "(", ")"])
            } else if blatt.art == .bruchwert {
                reihe(mitZeichen ? ["0", "/", "−"] : ["0", "/"])
            } else {
                reihe(mitZeichen ? ["0", "−"] : ["0"])
            }
            Button("Das meine ich") {
                guard handschrift || !blatt.current.previewed else { return }
                blatt.confirm()
                zeige(.folge)
            }
            .buttonStyle(.borderedProminent).controlSize(.large)
            .disabled(blatt.current.choice == nil || blatt.current.confirmed)
            .keyboardShortcut(.defaultAction).accessibilityIdentifier("wert-bestaetigen")
            Button("Zur Schreibfläche") { zeige(.stift) }.frame(minHeight: 44)
                .accessibilityIdentifier("wert-zu-stift")
            Button("Zu allen Feldern") { zeige(.folge) }.frame(minHeight: 44)
        }.frame(maxWidth: .infinity).id(Ziel.block)
    }

    private func kürzel(_ wert: String) -> KeyEquivalent {
        let ersatz = ["−": "-", "×": "*", "÷": blatt.art == .bruchaufgabe ? ":" : "/"]
        return KeyEquivalent(Character(ersatz[wert] ?? wert))
    }

    private func reihe(_ tasten: [String]) -> some View {
        HStack(spacing: 8) {
            ForEach(tasten, id: \.self) { wert in
                let gewählt = blatt.current.choice == wert
                Button { blatt.choose(wert) } label: {
                    Text(wert).font(.title2.bold()).minimumScaleFactor(0.7)
                        .frame(maxWidth: .infinity, minHeight: 50)
                        .background(.background, in: RoundedRectangle(cornerRadius: 12))
                        .overlay {
                            if gewählt {
                                RoundedRectangle(cornerRadius: 12).strokeBorder(Color.indigo, lineWidth: 3)
                                    .allowsHitTesting(false)
                            }
                        }
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain).accessibilityLabel(Text(wort(wert)))
                .accessibilityAddTraits(gewählt ? .isSelected : [])
                .accessibilityIdentifier("wert-taste-" + wert)
                .keyboardShortcut(kürzel(wert), modifiers: [])
            }
        }
    }
}
