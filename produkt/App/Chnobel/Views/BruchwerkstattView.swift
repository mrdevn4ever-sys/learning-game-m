import SwiftUI
import TaskEngine

@MainActor
struct BruchwerkstattView: View {
    @Environment(\.scenePhase) private var phase
    @FocusState private var schreibt: Bool
    @State private var eingabe: String
    @State private var rechnung: Bruchwerkstatt?
    @State private var fehler: Bruchwerkstatt.Fehler?
    @State private var versuch = 0

    init(start: Bruchwerkstatt? = nil) {
        _eingabe = State(initialValue: start?.aufgabe ?? "")
        _rechnung = State(initialValue: start)
    }

    var body: some View {
        ScrollViewReader { scroll in
            List {
                Section {
                    TextField("Zum Beispiel 1/4 + 1/3", text: $eingabe)
                        .font(.title3.monospacedDigit())
                        .textFieldStyle(.roundedBorder)
                        .frame(minHeight: 44)
                        .focused($schreibt)
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.never)
                        .privacySensitive()
                        .submitLabel(.go)
                        .onSubmit { beginnen(eingabe) }
                        .onChange(of: eingabe) {
                            if eingabe != rechnung?.aufgabe { rechnung = nil }
                            fehler = nil
                        }
                        .accessibilityLabel("Deine Bruchrechnung")
                        .accessibilityIdentifier("bruch-eingabe")
                        .id("bruch-start")
                    Button("Schritt für Schritt lösen") { beginnen(eingabe) }
                        .disabled(eingabe.isEmpty)
                        .frame(minHeight: 44)
                        .accessibilityIdentifier("bruch-beginnen")
                    if let fehler {
                        Label(fehler.rawValue, systemImage: "questionmark.circle")
                            .accessibilityIdentifier("bruch-fehler")
                    }
                } header: {
                    Text("Deine Rechnung")
                } footer: {
                    Text("Schreibe nur Zahlen und Rechenzeichen. Nimm +, −, × oder ÷. Zum Vergleichen schreibst du zum Beispiel 1/2 ? 2/3. Die obere Zahl darf bis 99 gehen, die untere von 1 bis 24.")
                }

                if let rechnung {
                    Bruchweg(rechnung: rechnung) { mitEinteilung in
                        scroll.scrollTo(mitEinteilung ? "bruch-einteilung" : "bruch-schritt", anchor: .top)
                    }.id(versuch)
                    Button("Neue Rechnung") {
                        leeren()
                        versuch += 1
                    }
                        .frame(minHeight: 44)
                        .accessibilityIdentifier("bruch-neu")
                } else {
                    Section("Probiere ein Beispiel") {
                        beispiel("Zusammenzählen", "1/4 + 1/3")
                        beispiel("Abziehen", "3/4 − 1/6")
                        beispiel("Malnehmen", "1/2 × 3/4")
                        beispiel("Teilen", "3/4 ÷ 1/8")
                        beispiel("Vergleichen", "1/2 ? 3/6")
                    }
                }
            }
            .onChange(of: versuch) {
                if rechnung != nil {
                    scroll.scrollTo("bruch-bild", anchor: .top)
                } else if phase == .active {
                    // Das Feld muss nach dem Entfernen der langen Lösung erst
                    // wieder zum sichtbaren Bereich der Liste gehören.
                    scroll.scrollTo("bruch-start", anchor: .top)
                    schreibt = true
                }
            }
        }
        .navigationTitle("Bruchwerkstatt")
        .navigationBarTitleDisplayMode(.inline)
        .onChange(of: phase) { if phase == .background { leeren() } }
    }

    private func beispiel(_ name: String, _ aufgabe: String) -> some View {
        Button { beginnen(aufgabe) } label: {
            VStack(alignment: .leading, spacing: 4) {
                Text(name).font(.headline)
                Text(aufgabe).font(.title3.monospacedDigit())
            }.frame(minHeight: 54)
        }.accessibilityIdentifier("bruch-beispiel-" + name)
    }

    private func leeren() {
        schreibt = false
        eingabe = ""
        fehler = nil
        rechnung = nil
    }

    private func beginnen(_ text: String) {
        do {
            let neu = try Bruchwerkstatt(text)
            schreibt = false
            fehler = nil
            eingabe = neu.aufgabe
            rechnung = neu
            versuch += 1
        } catch {
            // Die ursprüngliche Eingabe bleibt für eine Korrektur erhalten.
            rechnung = nil
            fehler = error
        }
    }
}

@MainActor
private struct Bruchweg: View {
    let rechnung: Bruchwerkstatt
    let zeigeSchritt: (Bool) -> Void
    @State private var nummer = 0
    @State private var erweitert = false

    var body: some View {
        Section {
            Text(rechnung.aufgabe).font(.title.bold())
                .accessibilityLabel(Text(rechnung.gesprochen))
                .accessibilityIdentifier("bruch-aufgabe")
                .id("bruch-bild")
            Text("Ein ganzer Streifen ist immer gleich lang. Unten steht, in wie viele gleich grosse Teile du ihn teilst. Oben steht, wie viele Teile du nimmst.")
            if nummer > 0 && rechnung.gleichnamig != nil {
                Button {
                    erweitert.toggle()
                } label: {
                    Label(erweitert ? "Zurück zur ersten Einteilung" : "Hilfe · Beide Streifen gleich fein einteilen",
                          systemImage: erweitert ? "arrow.uturn.backward" : "rectangle.split.3x1")
                        .frame(maxWidth: .infinity, minHeight: 48, alignment: .leading)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.bordered)
                .accessibilityLabel(erweitert ? "Gleich fein eingeteilt. Erste Einteilung zeigen" :
                                    "Erste Einteilung. Beide Streifen gleich fein einteilen")
                .accessibilityValue(erweitert ? "1" : "0")
                .accessibilityIdentifier("bruch-erweitern")
                .id("bruch-einteilung")
            }
            if erweitert, let beide = rechnung.gleichnamig {
                WerkstattStreifen(titel: "Erste Zahl", bruch: beide.links)
                WerkstattStreifen(titel: "Zweite Zahl", bruch: beide.rechts)
            } else {
                WerkstattStreifen(titel: "Erste Zahl", bruch: rechnung.links)
                WerkstattStreifen(titel: "Zweite Zahl", bruch: rechnung.rechts)
            }
        } header: {
            Text("So gross sind die Teile")
        }

        if rechnung.schritte.indices.contains(nummer) {
            let schritt = rechnung.schritte[nummer]
            Section {
                SchrittProbieren(schritt: schritt, letzter: nummer + 1 == rechnung.schritte.count) {
                    nummer += 1
                }.id(nummer)
            } header: {
                Text("Schritt \(nummer + 1) von \(rechnung.schritte.count)")
                    .id("bruch-schritt")
            }
            .onChange(of: nummer) { zeigeSchritt(nummer == 1 && rechnung.gleichnamig != nil) }
        } else {
            Section("Dein Ergebnis") {
                Text(rechnung.gleichung).font(.title2.bold())
                    .accessibilityIdentifier("bruch-ergebnis")
                if let ergebnis = rechnung.ergebnis {
                    WerkstattStreifen(titel: "Ergebnis", bruch: ergebnis)
                }
                Text("Erkläre mit deinen Worten, warum der Rechenweg funktioniert.")
                Button("Noch einmal probieren") { nummer = 0; erweitert = false }
                    .frame(minHeight: 44)
            }
        }
        if nummer > 0 {
            Section("Bisheriger Weg") {
                ForEach(0..<nummer, id: \.self) { i in
                    DisclosureGroup(rechnung.schritte[i].titel) { Text(rechnung.schritte[i].erklärung) }
                }
            }
        }
    }
}

@MainActor
private struct SchrittProbieren: View {
    let schritt: Bruchwerkstatt.Schritt
    let letzter: Bool
    let weiter: () -> Void
    @State private var eingabe = ""
    @State private var meldung: Bruchwerkstatt.Schritt.Rückmeldung?
    @State private var gezeigt = false
    @AccessibilityFocusState private var fokus: Bool

    var body: some View {
        Text(schritt.titel).font(.headline)
            .accessibilityAddTraits(.isHeader)
            .accessibilityFocused($fokus)
            .onAppear { fokus = true }
        Text(schritt.frage).font(.title3).accessibilityIdentifier("bruch-frage")
        if !gezeigt && meldung != .passt {
            if schritt.istVergleich {
                vergleich("<", "Die erste Zahl ist kleiner")
                vergleich("=", "Beide sind gleich gross")
                vergleich(">", "Die erste Zahl ist grösser")
            } else {
                TextField("Dein Zwischenergebnis", text: $eingabe)
                    .textFieldStyle(.roundedBorder)
                    .frame(minHeight: 44)
                    .autocorrectionDisabled()
                    .privacySensitive()
                    .submitLabel(.done)
                    .onChange(of: eingabe) { meldung = nil }
                    .onSubmit { meldung = schritt.prüfe(eingabe) }
                    .accessibilityIdentifier("bruch-antwort")
                Button("Schritt prüfen") { meldung = schritt.prüfe(eingabe) }
                    .frame(minHeight: 44)
                    .accessibilityIdentifier("bruch-pruefen")
            }
            if let meldung {
                switch meldung {
                case .leer: Text("Gib zuerst eine Zahl ein oder öffne den Tipp.")
                case .ungültig: Text("Schau, ob eine ganze Zahl oder ein Bruch gefragt ist. Schreibe nur die Zahl.")
                case .anders: Text("Probiere es noch einmal. " + schritt.tipp)
                case .kürzen: Text("Der Wert stimmt. Fasse noch mehr gleich grosse Stücke zusammen, bis der Bruch vollständig gekürzt ist.")
                case .passt: EmptyView()
                }
            }
            DisclosureGroup("Ein Tipp") { Text(schritt.tipp) }
            Button("Diesen Schritt zeigen") { gezeigt = true }
                .frame(minHeight: 44)
                .accessibilityIdentifier("bruch-zeigen")
        } else {
            Label(gezeigt ? "So geht dieser Schritt" : "Das stimmt", systemImage: gezeigt ? "lightbulb" : "checkmark.circle")
                .font(.headline)
            Text(schritt.erklärung).accessibilityIdentifier("bruch-erklaerung")
            Button(letzter ? "Ergebnis ansehen" : "Nächster Schritt", action: weiter)
                .buttonStyle(.borderedProminent)
                .frame(minHeight: 44)
                .accessibilityIdentifier("bruch-weiter")
        }
    }

    private func vergleich(_ zeichen: String, _ text: String) -> some View {
        Button(zeichen + "   " + text) { meldung = schritt.prüfe(zeichen) }
            .frame(minHeight: 44)
            .accessibilityLabel(Text(text))
    }
}

@MainActor
private struct WerkstattStreifen: View {
    let titel: String
    let bruch: Bruchwerkstatt.Bruch
    private var ganze: Int { abs(bruch.zähler) / bruch.nenner }
    private var rest: Int { abs(bruch.zähler) % bruch.nenner }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("\(titel) · \(bruch.text)").font(.headline)
            if bruch.zähler < 0 { Text("Das Minus steht vor der Zahl. Der Streifen zeigt ihren Abstand von null.") }
            if ganze > 0 {
                Text("\(ganze) × ein ganzer Streifen")
                streifen(teile: bruch.nenner)
            }
            if rest > 0 || ganze == 0 {
                Text("\(rest) von \(bruch.nenner) Teilen")
                streifen(teile: rest)
            }
            if bruch.nenner > 36 {
                Text("Bei so vielen Teilen zeigt der Balken die Länge ohne Trennlinien.").font(.callout)
            }
        }
        .padding(.vertical, 6)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text("\(titel). \(bruch.gesprochen). \(ganze) ganze Streifen und \(rest) von \(bruch.nenner) Teilen."))
        .accessibilityIdentifier("bruch-streifen-" + titel)
    }

    private func streifen(teile: Int) -> some View {
        GeometryReader { feld in
            let breite = feld.size.width / CGFloat(bruch.nenner)
            ZStack(alignment: .leading) {
                Rectangle().fill(Color.secondary.opacity(0.1))
                Rectangle().fill(Color.indigo).frame(width: breite * CGFloat(teile))
                if (2...36).contains(bruch.nenner) {
                    Path { linien in
                        for i in 1..<bruch.nenner {
                            let x = CGFloat(i) * breite
                            linien.move(to: CGPoint(x: x, y: 0))
                            linien.addLine(to: CGPoint(x: x, y: feld.size.height))
                        }
                    }.stroke(Color.primary, lineWidth: 1)
                }
                Rectangle().strokeBorder(Color.primary, lineWidth: 1.5)
            }
        }.frame(height: 34)
    }
}
