import SwiftUI
import TaskEngine

@MainActor
struct BruchwerkstattView: View {
    @Environment(\.scenePhase) private var phase
    @FocusState private var schreibt: Bool
    @AccessibilityFocusState private var eingabefokus: Bool
    @State private var rückkehr: Int?
    @State private var eingabe: String
    @State private var rechnung: Bruchwerkstatt?
    @State private var fehler: Bruchwerkstatt.Fehler?
    @State private var versuch = 0
    @State private var schreibziel: BruchEingabe.Ziel?
    @State private var abschnitt = ""
    @State private var sprung = 0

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
                        .accessibilityFocused($eingabefokus)
                        .id("bruch-start")
                        .task(id: rückkehr) {
                            guard let ziel = rückkehr else { return }
                            await Task.yield()
                            guard !Task.isCancelled, phase == .active, ziel == versuch, rückkehr == ziel,
                                  rechnung == nil, schreibziel == nil, eingabe.isEmpty, !schreibt else { return }
                            eingabefokus = true
                            rückkehr = nil
                        }
                    BruchEingabe(eingabe: $eingabe, aufgabe: true, ziel: $schreibziel) { schreibt = false }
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
                    Bruchweg(rechnung: rechnung, schreibziel: $schreibziel, neu: anzeigen) { ziel in
                        abschnitt = ziel
                        sprung += 1
                    }.id("bruch-weg-\(versuch)")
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
            .onChange(of: sprung) {
                let anfrage = sprung, durchgang = versuch
                let ort = abschnitt
                Task { @MainActor in
                    // Die neue Zeile wird nach dem Entfernen der Erklärung aufgebaut.
                    await Task.yield()
                    guard phase == .active, rechnung != nil, anfrage == sprung,
                          durchgang == versuch, ort == abschnitt else { return }
                    scroll.scrollTo(ort, anchor: .top)
                }
            }
            .onChange(of: versuch) {
                guard phase == .active else { return }
                if rechnung != nil {
                    scroll.scrollTo("bruch-bild", anchor: .top)
                } else {
                    // Erst zum leeren Feld zurück. Nur ein bewusstes Antippen öffnet
                    // die Tastatur. Eine neue Beispielwahl bleibt sofort erreichbar.
                    scroll.scrollTo("bruch-start", anchor: .top)
                    rückkehr = versuch
                }
            }
        }
        .sheet(item: $schreibziel) { ziel in
            Wertblatt(ziel.art, titel: ziel.titel) { text in
                guard phase == .active, schreibziel?.id == ziel.id else { return }
                ziel.eingabe.wrappedValue = text
            }
        }
        .navigationTitle("Bruchwerkstatt")
        .navigationBarTitleDisplayMode(.inline)
        .onChange(of: phase) {
            if phase != .active { rückkehr = nil; eingabefokus = false }
            if phase == .background { leeren() }
        }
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
        rückkehr = nil
        eingabefokus = false
        schreibziel = nil
        schreibt = false
        eingabe = ""
        fehler = nil
        rechnung = nil
    }

    private func anzeigen(_ neu: Bruchwerkstatt) {
        rückkehr = nil
        eingabefokus = false
        schreibziel = nil
        schreibt = false
        fehler = nil
        eingabe = neu.aufgabe
        rechnung = neu
        versuch += 1
    }

    private func beginnen(_ text: String) {
        do {
            anzeigen(try Bruchwerkstatt(text))
        } catch {
            // Die ursprüngliche Eingabe bleibt für eine Korrektur erhalten.
            rechnung = nil
            fehler = error
        }
    }
}

/// Die Startwahl ist freiwillig und beeinflusst nur den ersten Hinweis.
private enum Bruchstart: String, CaseIterable {
    case offen, streifen, nenner, selbst

    var titel: String {
        switch self {
        case .offen: "Ich suche noch einen Anfang."
        case .streifen: "Ich habe Streifen eingeteilt."
        case .nenner: "Ich habe einen gemeinsamen Nenner gesucht."
        case .selbst: "Ich möchte direkt rechnen."
        }
    }

    func hinweis(_ rechnung: Bruchwerkstatt) -> String {
        switch self {
        case .offen:
            return "Beginne mit der ersten Zahl. Der Nenner sagt, in wie viele gleiche Teile du ein Ganzes teilst. Der Zähler sagt, wie viele Teile du nimmst. Eine ganze Zahl hat den Nenner 1."
        case .streifen:
            switch rechnung.art {
            case .mal:
                return "Nimm einen Streifen für ein Ganzes. Teile jedes Stück des ersten Streifens in so viele gleich grosse Stücke, wie der zweite Nenner angibt."
            case .geteilt:
                return "Schau auf den zweiten Streifen. Wie oft passt seine markierte Länge in die erste? Beim Rechnen hilft der Kehrwert der zweiten Zahl. Achte auch auf die Vorzeichen."
            default:
                return "Vergleiche die Grösse je eines Stücks. Bei gleich langen Ganzen sind die Stücke gleich gross, sobald beide Streifen gleich viele Teile haben. Achte auch auf die Vorzeichen."
            }
        case .nenner:
            switch rechnung.art {
            case .mal: return "Zum Malnehmen dürfen die Nenner verschieden bleiben. Multipliziere die Nenner miteinander und die Zähler miteinander."
            case .geteilt: return "Zum Teilen brauchst du keinen gemeinsamen Nenner. Suche den Kehrwert der zweiten Zahl. Mit welcher Zahl musst du sie multiplizieren, damit 1 herauskommt?"
            default:
                if rechnung.links.nenner == rechnung.rechts.nenner {
                    return "Die Stücke sind schon gleich gross. Lies die beiden Nenner noch einmal und nutze die gemeinsame Zahl."
                }
                return "Zähle in Schritten des grösseren Nenners. Halte bei der ersten Zahl an, die du auch durch den kleineren Nenner ohne Rest teilen kannst."
            }
        case .selbst:
            return "Schau dir die erste Frage an. Du kannst jeden Schritt prüfen oder bei Bedarf einen Tipp öffnen."
        }
    }
}

@MainActor
private struct Bruchweg: View {
    let rechnung: Bruchwerkstatt
    @Binding var schreibziel: BruchEingabe.Ziel?
    let neu: (Bruchwerkstatt) -> Void
    let zeige: (String) -> Void
    @State private var spuren = [Bruchspur]()
    @State private var erweitert = false
    @State private var eingeteilt = false
    @State private var start: Bruchstart?
    private var nummer: Int { spuren.count }

    var body: some View {
        bild
        if nummer == 0 { einstieg }
        if rechnung.schritte.indices.contains(nummer) {
            schritt(nummer)
        } else {
            ergebnis
        }
        if nummer > 0 { rückblick }
    }

    private var bild: some View {
        Section {
            Text(rechnung.aufgabe).font(.title.bold())
                .accessibilityLabel(Text(rechnung.gesprochen))
                .accessibilityIdentifier("bruch-aufgabe")
                .id("bruch-bild")
            Text("Ein ganzer Streifen ist immer gleich lang. Unten steht, in wie viele gleich grosse Teile du ihn teilst. Oben steht, wie viele Teile du nimmst.")
            if nummer > 0 && rechnung.gleichnamig != nil {
                unterteilen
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
    }

    private var unterteilen: some View {
        Button {
            erweitert.toggle()
            if erweitert { eingeteilt = true }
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

    private var einstieg: some View {
        Section {
            Text("Was hast du schon versucht?").font(.headline).accessibilityAddTraits(.isHeader)
                .accessibilityIdentifier("bruch-startfrage")
            Text("Du kannst eine Idee wählen oder gleich mit der Aufgabe anfangen. Deine Wahl bleibt nur in dieser Rechnung.")
                .font(.callout)
            ForEach(Bruchstart.allCases, id: \.rawValue) { weg in
                Button {
                    start = start == weg ? nil : weg
                    if start != nil { zeige("bruch-starthilfe") }
                } label: {
                    Label(weg.titel, systemImage: start == weg ? "checkmark.circle.fill" : "circle")
                        .frame(minHeight: 44)
                }
                .accessibilityAddTraits(start == weg ? .isSelected : [])
                .accessibilityIdentifier("bruch-start-" + weg.rawValue)
            }
            if let start {
                Text(start.hinweis(rechnung)).lineSpacing(4).accessibilityIdentifier("bruch-starthilfe")
                    .id("bruch-starthilfe")
            }
        }
    }

    private func schritt(_ index: Int) -> some View {
        Section {
            SchrittProbieren(schritt: rechnung.schritte[index], index: index, letzter: index + 1 == rechnung.schritte.count,
                             schreibziel: $schreibziel) { stand in
                guard nummer == index, let beendet = stand.abgeschlossen(eingeteilt: eingeteilt),
                      let ziel = beendet.weiter(nach: index, in: rechnung) else { return }
                spuren.append(beendet)
                eingeteilt = erweitert
                switch ziel {
                case .ergebnis: zeige("bruch-schluss")
                case .einteilung: zeige("bruch-einteilung")
                case .schritt(let nächster): zeige("bruch-schritt-\(nächster)")
                }
            }.id("bruch-teil-\(index)")
        } header: {
            Text("Schritt \(index + 1) von \(rechnung.schritte.count)")
        }
    }

    private var ergebnis: some View {
        Section("Dein Ergebnis") {
            Text(rechnung.gleichung).font(.title2.bold())
                .accessibilityIdentifier("bruch-ergebnis").id("bruch-schluss")
            if let ergebnis = rechnung.ergebnis {
                WerkstattStreifen(titel: "Ergebnis", bruch: ergebnis)
            }
            Text("Erkläre mit deinen Worten, warum der Rechenweg funktioniert.")
            Text("Deine Schritte bis zum Ergebnis").font(.headline).accessibilityAddTraits(.isHeader)
            Text(Bruchspur.zusammenfassung(spuren)).lineSpacing(4)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityIdentifier("bruch-bilanz")
            Text("Ein Schritt kann in mehreren Zeilen vorkommen. Wenn du nach einem Tipp richtig rechnest, zählen beide Beobachtungen.")
                .font(.callout)
            Button("Noch einmal probieren") { neu(rechnung) }
                .frame(minHeight: 44).accessibilityIdentifier("bruch-nochmals")
            Button("Mit anderen Zahlen probieren") { neu(rechnung.folge) }
                .frame(minHeight: 44).accessibilityIdentifier("bruch-folge")
        }
    }

    private var rückblick: some View {
        Section("Bisheriger Weg") {
            ForEach(spuren.indices, id: \.self) { i in
                let schritt = rechnung.schritte[i]
                DisclosureGroup("Schritt \(i + 1) · " + schritt.titel) {
                    Text(schritt.erklärung)
                    Text(spuren[i].text).font(.callout)
                }
            }
        }
    }
}

@MainActor
private struct SchrittProbieren: View {
    let schritt: Bruchwerkstatt.Schritt
    let index: Int
    let letzter: Bool
    @Binding var schreibziel: BruchEingabe.Ziel?
    let weiter: (Bruchspur) -> Void
    @State private var eingabe = ""
    @State private var meldung: Bruchwerkstatt.Schritt.Rückmeldung?
    @State private var tippOffen = false
    @State private var spur = Bruchspur()
    @AccessibilityFocusState private var fokus: Bool
    @State private var ersterAufruf = true
    @FocusState private var schreibt: Bool

    var body: some View {
        Text(schritt.titel).font(.headline)
            .id("bruch-schritt-\(index)")
            .accessibilityAddTraits(.isHeader)
            .accessibilityFocused($fokus)
            .onAppear {
                guard ersterAufruf else { return }
                ersterAufruf = false
                fokus = true
            }
        Text(schritt.frage).font(.title3).accessibilityIdentifier("bruch-frage")
        if !spur.fertig {
            if schritt.istVergleich {
                vergleich("<", "Die erste Zahl ist kleiner", "kleiner")
                vergleich("=", "Beide sind gleich gross", "gleich")
                vergleich(">", "Die erste Zahl ist grösser", "groesser")
            } else {
                zahl
            }
            rückmeldung
            hilfen
        } else {
            erklärung
        }
    }

    private var antwort: Binding<String> {
        Binding(get: { eingabe }, set: { neu in
            if eingabe != neu { meldung = nil }
            eingabe = neu
        })
    }

    @ViewBuilder private var zahl: some View {
        TextField("Dein Zwischenergebnis", text: antwort)
            .textFieldStyle(.roundedBorder)
            .frame(minHeight: 44)
            .focused($schreibt)
            .autocorrectionDisabled()
            .privacySensitive()
            .submitLabel(.done)
            .onSubmit { prüfen(eingabe) }
            .accessibilityIdentifier("bruch-antwort")
        BruchEingabe(eingabe: antwort, aufgabe: false, ziel: $schreibziel) { schreibt = false }
        Button("Schritt prüfen") { prüfen(eingabe) }
            .frame(minHeight: 44)
            .accessibilityIdentifier("bruch-pruefen")
    }

    private func vergleich(_ zeichen: String, _ text: String, _ id: String) -> some View {
        Button(zeichen + "   " + text) { prüfen(zeichen) }
            .frame(minHeight: 44)
            .accessibilityLabel(Text(text))
            .accessibilityAddTraits(eingabe == zeichen ? .isSelected : [])
            .accessibilityIdentifier("bruch-zeichen-" + id)
    }

    private func prüfen(_ wert: String) {
        schreibt = false
        guard let befund = spur.prüfen(wert, bei: schritt) else { return }
        eingabe = wert
        meldung = befund
    }

    @ViewBuilder private var rückmeldung: some View {
        if let meldung {
            switch meldung {
            case .leer:
                Text("Gib zuerst eine Zahl ein oder öffne den Tipp.")
            case .ungültig:
                Text("Schau, ob eine ganze Zahl oder ein Bruch gefragt ist. Schreibe nur die Zahl.")
            case .anders:
                let wahl = schritt.istVergleich ? "Du hast «\(eingabe)» gewählt. " : ""
                Text(wahl + schritt.hinweis(zu: eingabe)).lineSpacing(4)
                    .accessibilityIdentifier("bruch-hinweis")
            case .kürzen:
                Text(schritt.hinweis(zu: eingabe)).lineSpacing(4)
                    .accessibilityIdentifier("bruch-kuerzen")
            case .passt: EmptyView()
            }
        }
    }

    @ViewBuilder private var hilfen: some View {
        Button {
            schreibt = false
            tippOffen.toggle()
            if tippOffen { spur.tippGesehen() }
        } label: {
            Label(tippOffen ? "Tipp schliessen" : "Ein Tipp", systemImage: "lightbulb")
                .frame(minHeight: 44)
        }.accessibilityIdentifier("bruch-tipp")
        if tippOffen {
            Text(schritt.tipp).lineSpacing(4).accessibilityIdentifier("bruch-tipptext")
        }
        Button("Diesen Schritt zeigen") {
            schreibt = false
            spur.aufdecken()
        }
        .frame(minHeight: 44)
        .accessibilityIdentifier("bruch-zeigen")
    }

    @ViewBuilder private var erklärung: some View {
        Label(spur.gezeigt ? "So geht dieser Schritt" : "Das stimmt",
              systemImage: spur.gezeigt ? "lightbulb" : "checkmark.circle")
            .font(.headline)
        Text(schritt.erklärung).accessibilityIdentifier("bruch-erklaerung")
        Button(letzter ? "Ergebnis ansehen" : "Nächster Schritt") { weiter(spur) }
            .buttonStyle(.borderedProminent)
            .frame(minHeight: 44)
            .accessibilityIdentifier("bruch-weiter")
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
