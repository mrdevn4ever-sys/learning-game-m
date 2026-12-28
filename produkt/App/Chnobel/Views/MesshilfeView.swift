import InputKit
import SwiftUI
import TaskEngine

/// Kurze Zahlenangaben bleiben auf dieser Seite. Das Vorlesen verwendet nur
/// die geprüfte Aufgabe und sichtbare Hinweise, nie den eingetippten Rohtext.
@MainActor
struct MesshilfeView: View {
    @State private var blattOffen = false
    @State private var eingabe = Messhilfe.Eingabe(.dauer)
    @State private var aufgabe: Messhilfe?
    @State private var nummer: Int?
    @State private var problem: String?
    @State private var antwort = ""
    @State private var status: Messhilfe.Abgleich?
    @State private var bedeutung: Messhilfe.Deutung.Wahl?
    @State private var stufe = 0
    @State private var bild = false
    @State private var folge = false
    @State private var ton = Vorleseauftrag()
    @State private var stimme: String?
    @State private var tonFehlt = false
    @State private var ziel = "oben"
    @State private var verschiebung = 0
    @FocusState private var schreibt: String?
    @AccessibilityFocusState private var fokus: String?
    @Environment(\.scenePhase) private var phase

    var body: some View {
        ScrollViewReader { scroll in
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    if let aufgabe {
                        bearbeiten(aufgabe)
                    } else {
                        formular
                    }
                }
                .frame(maxWidth: 680, alignment: .leading)
                .padding(20)
                .frame(maxWidth: .infinity)
            }
            .scrollDismissesKeyboard(.interactively)
            .onChange(of: verschiebung) {
                scroll.scrollTo(ziel, anchor: ziel == "oben" ? .top : .center)
                fokus = ziel
            }
        }
        .navigationTitle("Geld, Zeit und Masse")
        .navigationBarTitleDisplayMode(.inline)
        .background(Color(uiColor: .systemGroupedBackground))
        .privacySensitive()
        .opacity(phase == .active ? 1 : 0)
        .accessibilityHidden(phase != .active)
        .task {
            let id = await ton.stimme(für: ["de-CH", "de-DE"])
            guard !Task.isCancelled else { return }
            stimme = id
            tonFehlt = id == nil
        }
        .onChange(of: phase) {
            if phase != .active { ton.stoppe() }
            if phase == .background { leeren() }
        }
        .environment(\.wertblattOffen, $blattOffen)
        .onDisappear {
            ton.stoppe()
            if !blattOffen { leeren() }
        }
    }

    private var formular: some View {
        VStack(alignment: .leading, spacing: 14) {
            titel("Was möchtest du rechnen?")
            Picker("Aufgabe", selection: Binding(get: { eingabe.art }, set: { art in
                eingabe = Messhilfe.Eingabe(art)
                problem = nil
                schreibt = nil
            })) {
                ForEach(Messhilfe.Art.allCases, id: \.self) { art in
                    Text(art.titel).tag(art)
                }
            }
            .pickerStyle(.menu)
            .frame(minHeight: 44)
            .accessibilityIdentifier("mess-art")

            felder
            taste("Beispiel einsetzen", "beispiel", "square.and.pencil") {
                schreibt = nil
                eingabe = eingabe.andere()
                problem = nil
            }
            haupttaste("Meine Aufgabe ansehen", "start") { beginnen() }
            if let problem {
                hinweis(problem, "fehler")
                vorlesen(problem)
            }
            Text("Gib nur die Zahlen deiner Aufgabe ein. Deine Eingaben verschwinden, wenn du diese Seite verlässt oder zu einer anderen App wechselst.")
                .font(.callout)
            taste("Eingaben löschen", "leeren", "eraser") { leeren() }
        }
        .onChange(of: eingabe) {
            problem = nil
            ton.stoppe()
        }
    }

    @ViewBuilder private var felder: some View {
        switch eingabe.art {
        case .dauer, .ankunft:
            feld("Startzeit", "08:15", "eins", $eingabe.eins)
            if eingabe.art == .dauer {
                feld("Endzeit", "09:20", "zwei", $eingabe.zwei)
                Text("Wann endet der Weg?").font(.headline)
                ForEach([false, true], id: \.self) { tag in
                    let gewählt = eingabe.morgen == tag
                    taste(tag ? "Am nächsten Tag" : "Am selben Tag", tag ? "morgen" : "heute",
                          gewählt ? "checkmark.circle.fill" : "circle") {
                        schreibt = nil
                        eingabe.morgen = tag
                    }
                    .accessibilityAddTraits(gewählt ? .isSelected : [])
                }
            } else {
                feld("Dauer in Minuten", "75", "zwei", $eingabe.zwei)
            }
            Text("Uhrzeiten von 00:00 bis 23:59. Jeder Tag hat hier 24 Stunden.").font(.callout)
        case .wechsel, .zusammen:
            let kasse = eingabe.art == .wechsel
            feld(kasse ? "Preis in Franken" : "Erster Preis in Franken", "3.50", "eins", $eingabe.eins)
            feld(kasse ? "Du gibst in Franken" : "Zweiter Preis in Franken", "5", "zwei", $eingabe.zwei)
            Text("Für drei Franken und fünf Rappen schreibst du 3.05 oder 3,05.").font(.callout)
        case .laenge, .gewicht, .inhalt:
            einheiten("Von", "von", $eingabe.von)
            feld("Menge in \(eingabe.von.name) (\(eingabe.von.rawValue))", "12", "eins", $eingabe.eins)
            einheiten("In welche Einheit?", "nach", $eingabe.nach)
            Text("Schreibe die Zahl mit Komma oder Punkt. Wähle die Einheiten mit den Tasten.").font(.callout)
        }
    }

    private func einheiten(_ titel: String, _ id: String, _ wert: Binding<Messhilfe.Einheit>) -> some View {
        VStack(alignment: .leading) {
            Text(titel).font(.headline)
            Picker(titel, selection: wert) {
                ForEach(eingabe.art.einheiten, id: \.self) { e in
                    Text("\(e.name) (\(e.rawValue))").tag(e)
                }
            }
            .pickerStyle(.menu)
            .frame(minHeight: 44)
            .accessibilityIdentifier("mess-" + id)
        }
    }

    /// Ausschliesslich die Einheit und die Rolle des Felds entscheiden über
    /// die Tasten. Auch eine falsche Antwort lässt sich vollständig eintragen.
    private func schreibart(_ id: String) -> Stellenblatt.Art {
        if id == "antwort", let aufgabe, let nummer, aufgabe.schritte.indices.contains(nummer) {
            switch aufgabe.schritte[nummer].schreibart {
            case .ganz: return .ganz
            case .geld: return .geld
            case .uhr: return .uhr
            case .mass: return .mass
            }
        }
        switch eingabe.art {
        case .dauer: return .uhr
        case .ankunft: return id == "eins" ? .uhr : .ganz
        case .wechsel, .zusammen: return .geld
        case .laenge, .gewicht, .inhalt: return .mass
        }
    }

    private func feld(_ name: String, _ beispiel: String, _ id: String, _ wert: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(name).font(.headline)
            TextField(name, text: wert, prompt: Text(beispiel))
                .keyboardType(.numbersAndPunctuation)
                .autocorrectionDisabled()
                .textInputAutocapitalization(.never)
                .textFieldStyle(.roundedBorder)
                .font(.title3.monospacedDigit())
                .frame(minHeight: 44)
                .focused($schreibt, equals: id)
                .accessibilityLabel(name)
                .accessibilityIdentifier("mess-" + id)
            WertblattTaste(art: schreibart(id), titel: name, kennung: "mess-blatt-" + id, wert: wert) {
                schreibt = nil
                ton.stoppe()
            }
        }
    }

    @ViewBuilder private func bearbeiten(_ a: Messhilfe) -> some View {
        titel(folge ? "Jetzt du" : a.art.titel)
        Text(a.frage).font(.title3).lineSpacing(4)
            .accessibilityLabel(gesprochen(a.frage))
            .accessibilityIdentifier("mess-frage")
        if let nummer, a.schritte.indices.contains(nummer) {
            schritt(a, nummer)
        } else {
            Text("Wo bist du auf deinem Weg?").font(.headline)
            taste("Ich habe schon ein Ergebnis", "direkt", "checkmark.circle") {
                wählen(a.schritte.count - 1)
            }
            taste("Ich möchte Schritt für Schritt rechnen", "schritte", "list.number") {
                wählen(0)
            }
            taste("Ich möchte es anders sehen", "bild", "eye") {
                wählen(0)
                bild = true
            }
            vorlesen(a.frage + " Wo bist du auf deinem Weg?")
        }
        Divider()
        taste("Angaben ändern", "aendern", "pencil") {
            aufgabe = nil
            wählen(nil)
        }
        taste("Neue eigene Aufgabe", "neu", "plus") { leeren() }
    }

    @ViewBuilder private func schritt(_ a: Messhilfe, _ i: Int) -> some View {
        let s = a.schritte[i]
        let ende = i == a.schritte.count - 1
        let gelöst = status?.passend == true
        let enthüllt = stufe == 3 || gelöst
        Text("Schritt \(i + 1) von \(a.schritte.count)").font(.subheadline)
        Text(s.frage).font(.headline).accessibilityLabel(gesprochen(s.frage))
        feld("Dein Wert · \(s.einheit)", s.einheit, "antwort", $antwort)
            .onChange(of: antwort) { status = nil; ton.stoppe() }
            .onSubmit { prüfen(s) }
        if ende, let deutung = a.deutung {
            wahlfeld(deutung)
        }
        if s.einheit == "Tageswechsel" {
            Text("Gib 0 für denselben Tag oder 1 für den nächsten Tag ein.")
        }
        haupttaste("Wert prüfen", "pruefen") { prüfen(s) }
        if let status { hinweis(status.text, "status") }
        if enthüllt || stufe > 0 {
            VStack(alignment: .leading, spacing: 10) {
                if stufe >= 1 { Text(s.tipp) }
                if stufe >= 2 { Text(s.ansatz).accessibilityLabel(gesprochen(s.ansatz)) }
                if enthüllt { Text(s.lösung).bold().accessibilityLabel(gesprochen(s.lösung)) }
            }
            .accessibilityElement(children: .combine)
            .accessibilityFocused($fokus, equals: "hilfe")
            .id("hilfe")
        }
        if enthüllt {
            haupttaste(ende ? "Andere Aufgabe selbst versuchen" : "Nächster Schritt", "weiter") {
                if ende {
                    eingabe = eingabe.andere()
                    beginnen(folge: true)
                } else {
                    wählen(i + 1)
                }
            }
        } else {
            let nächsterTipp = ["Einen Tipp holen", "Rechnung vorbereiten", "Diesen Schritt zeigen"]
            taste(nächsterTipp[stufe], "hilfe", "lightbulb") {
                stufe = min(3, stufe + 1)
                zeige("hilfe")
            }
        }
        taste(bild ? "Darstellung schliessen" : "Anders zeigen", "anders", "eye") {
            bild.toggle()
            if bild { zeige("darstellung") }
        }
        if bild { darstellung(a) }
        let entscheidung = ende ? a.deutung.map { [$0.frage] + $0.auswahl.map(\.text) } : nil
        let sprechteile: [String?] = [a.frage, s.frage, s.einheit, entscheidung?.joined(separator: " "), status?.text,
                                      stufe >= 1 ? s.tipp : nil, stufe >= 2 ? s.ansatz : nil, enthüllt ? s.lösung : nil,
                                      bild ? ([a.regel] + a.bild).joined(separator: ". ") : nil]
        vorlesen(sprechteile.compactMap { $0 }.joined(separator: " "))
        if i > 0 {
            taste("Einen Schritt zurück", "zurueck", "arrow.backward") { wählen(i - 1) }
        }
        taste("Meinen Weg wählen", "weg", "arrow.triangle.branch") { wählen(nil) }
    }

    private func wahlfeld(_ deutung: Messhilfe.Deutung) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(deutung.frage).font(.headline)
            ForEach(deutung.auswahl, id: \.self) { wahl in
                let gewählt = bedeutung == wahl
                taste(wahl.text, "satz-" + wahl.rawValue, gewählt ? "checkmark.circle.fill" : "circle") {
                    schreibt = nil
                    ton.stoppe()
                    if bedeutung != wahl { status = nil; bedeutung = wahl }
                }
                .accessibilityAddTraits(gewählt ? .isSelected : [])
            }
        }
    }

    private func darstellung(_ a: Messhilfe) -> some View {
        let münzen = a.art == .wechsel || a.art == .zusammen
        let leiter = !a.art.einheiten.isEmpty
        return VStack(alignment: .leading, spacing: 10) {
            Text(münzen ? "Gleich viel Geld" : leiter ? "Einheitenleiter" : "Zeitstrahl")
                .font(.headline)
            Text(a.regel)
            ForEach(a.bild.indices, id: \.self) { i in
                VStack(alignment: .leading, spacing: 4) {
                    if münzen, let anzahl = Int(a.bild[i].prefix(while: \.isNumber)), (1...10).contains(anzahl) {
                        HStack(spacing: 4) {
                            ForEach(0..<anzahl, id: \.self) { _ in
                                Circle().stroke(lineWidth: 2).frame(width: 15, height: 15)
                            }
                        }
                        .accessibilityHidden(true)
                    } else if i != 0 {
                        Image(systemName: "arrow.down").accessibilityHidden(true)
                    }
                    Text(a.bild[i]).font(.title3.monospacedDigit())
                        .accessibilityLabel(gesprochen(a.bild[i]))
                }
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16))
        .accessibilityElement(children: .combine)
        .accessibilityFocused($fokus, equals: "darstellung")
        .id("darstellung")
    }

    private func gesprochen(_ text: String) -> String {
        var satz = Reisekarte.sprechtext(text, fach: .mathematik)
            .replacingOccurrences(of: "→", with: "ergibt")
            .replacingOccurrences(of: " Rp.", with: " Rappen")
            .replacingOccurrences(of: "1 Fr.", with: "ein Franken")
        for e in Messhilfe.Einheit.allCases {
            satz = satz.replacingOccurrences(of: #"\b"# + e.rawValue + #"\b"#,
                                             with: e.name, options: .regularExpression)
        }
        return satz
    }

    @ViewBuilder private func vorlesen(_ text: String) -> some View {
        if let stimme {
            taste("Vorlesen", "vorlesen", "speaker.wave.2") {
                guard phase == .active else { return }
                tonFehlt = false
                ton.sprich(gesprochen(text), stimmenID: stimme) { tonFehlt = true }
            }
            taste("Vorlesen stoppen", "stopp", "stop.circle") { ton.stoppe() }
        }
        if tonFehlt { Tonhinweis() }
    }

    private func titel(_ text: String) -> some View {
        Text(text).font(.title2.bold())
            .accessibilityAddTraits(.isHeader)
            .accessibilityFocused($fokus, equals: "oben")
            .id("oben")
    }

    private func hinweis(_ text: String, _ id: String) -> some View {
        Text(text).font(.body.weight(.medium))
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityIdentifier("mess-" + id)
            .accessibilityFocused($fokus, equals: id)
            .id(id)
    }

    private func taste(_ name: String, _ id: String, _ symbol: String, aktion: @escaping () -> Void) -> some View {
        Button(action: aktion) {
            Label(name, systemImage: symbol)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .frame(minHeight: 44)
        }
        .accessibilityIdentifier("mess-" + id)
    }

    private func haupttaste(_ name: String, _ id: String, aktion: @escaping () -> Void) -> some View {
        Button(action: aktion) {
            Text(name).font(.headline)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, minHeight: 44)
        }
        .buttonStyle(.borderedProminent)
        .accessibilityIdentifier("mess-" + id)
    }

    private func zeige(_ ort: String) {
        ton.stoppe()
        schreibt = nil
        ziel = ort
        verschiebung += 1
    }

    private func beginnen(folge: Bool = false) {
        do {
            aufgabe = try eingabe.aufgabe()
            self.folge = folge
            problem = nil
            wählen(nil)
        } catch {
            problem = (error as? Messhilfe.Fehler)?.hilfe ?? "Prüfe bitte die Angaben."
            zeige("fehler")
        }
    }

    private func wählen(_ index: Int?) {
        nummer = index
        bedeutung = nil
        antwort = ""
        status = nil
        stufe = 0
        bild = false
        zeige("oben")
    }

    private func prüfen(_ s: Messhilfe.Schritt) {
        if let a = aufgabe, nummer == a.schritte.count - 1 {
            status = a.abschliessen(antwort, mit: bedeutung)
        } else {
            status = s.prüfen(antwort)
        }
        zeige("status")
    }

    private func leeren() {
        eingabe = Messhilfe.Eingabe(eingabe.art)
        aufgabe = nil
        folge = false
        problem = nil
        wählen(nil)
    }
}
