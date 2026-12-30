import SwiftUI
import TaskEngine

@MainActor
struct ZahlenhilfeView: View {
    @Environment(\.scenePhase) private var phase
    @State private var blattOffen = false
    @State private var rechnung: Zahlenhilfe?
    @State private var eingabe = ""
    @State private var ungültig = false
    @State private var weg: Zahlenhilfe.Weg?
    @State private var plan = [Zahlenhilfe.Schritt]()
    @State private var zeilen = [String]()
    @State private var lösungGezeigt = false
    @State private var ton = Vorleseauftrag()
    @State private var stimme: String?
    @State private var gesucht = false
    @State private var fehler = false
    @FocusState private var schreibt: Bool
    @AccessibilityFocusState private var oben: Bool
    @State private var seite = 0

    init(start: String = "") {
        _rechnung = State(initialValue: Zahlenhilfe(start))
    }

    var body: some View {
        ScrollViewReader { scroll in
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    let titel = rechnung?.aufgabe ?? "Was möchtest du rechnen?"
                    Text(titel).font(.title.bold().monospacedDigit())
                        .accessibilityLabel(Text(gesprochen(titel)))
                        .accessibilityAddTraits(.isHeader)
                        .accessibilityFocused($oben)
                        .id("zahlhilfe-oben")
                    if gesucht && stimme == nil {
                        Text("Keine Stimme gefunden. Lies zusammen mit jemandem.").font(.callout)
                    } else if fehler { Tonhinweis() }
                    if let h = rechnung {
                        if let weg {
                            if plan.isEmpty {
                                eigenerWeg(h)
                            } else if zeilen.count < plan.count {
                                schritt(h, weg, plan[zeilen.count])
                            } else {
                                abschluss(h)
                            }
                            Button("Anderen Weg ausprobieren") { neu(h) }
                                .accessibilityIdentifier("zahlhilfe-wechsel")
                        } else {
                            wahl(h)
                        }
                        Button("Neue Rechnung eingeben") { neu(nil) }
                            .accessibilityIdentifier("zahlhilfe-neu")
                    } else {
                        start
                    }
                    Text("Deine Zahlen bleiben hier. Beim Verlassen wird die Rechnung verworfen. Sie zählt nicht für deinen Lernstand.")
                        .font(.callout).foregroundStyle(.secondary)
                }
                .font(.title3)
                .buttonStyle(.bordered)
                .controlSize(.large)
                .frame(maxWidth: 650, alignment: .leading)
                .padding(20)
                .frame(maxWidth: .infinity)
            }
            .onChange(of: seite) {
                scroll.scrollTo("zahlhilfe-oben", anchor: .top)
                oben = true
            }
        }
        .background(Color(uiColor: .systemGroupedBackground))
        .privacySensitive()
        .navigationTitle("Meine Rechnung")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button { ton.stoppe() } label: { Label("Ton stoppen", systemImage: "stop.circle") }
            }
        }
        .task {
            let id = await ton.stimme(für: ["de-CH", "de-DE"])
            guard !Task.isCancelled else { return }
            stimme = id
            gesucht = true
        }
        .environment(\.wertblattOffen, $blattOffen)
        .onDisappear {
            ton.stoppe()
            if !blattOffen { neu(nil) }
        }
        .onChange(of: phase) {
            if phase != .active { ton.stoppe() }
            if phase == .background { neu(nil) }
        }
    }

    private func neu(_ h: Zahlenhilfe?, mit w: Zahlenhilfe.Weg? = nil) {
        rechnung = h
        weg = w
        zeilen = []
        lösungGezeigt = false
        plan = []
        if let h, let w { plan = h.schritte(w) ?? [] }
        wechseln()
    }

    private func wechseln() {
        ton.stoppe()
        schreibt = false
        eingabe = ""
        ungültig = false
        seite += 1
    }

    private func gesprochen(_ s: String) -> String {
        Reisekarte.sprechtext(s, fach: .mathematik)
    }

    @ViewBuilder private func hören(_ s: String) -> some View {
        if let stimme {
            Button {
                fehler = false
                ton.sprich(gesprochen(s), stimmenID: stimme) { fehler = true }
            } label: { Label("Vorlesen", systemImage: "speaker.wave.2") }
        }
    }

    @ViewBuilder private func feld(_ titel: String, id: String, weiter: @escaping () -> Void) -> some View {
        TextField(titel, text: $eingabe)
            .accessibilityLabel(Text(titel))
            .accessibilityIdentifier("zahlhilfe-" + id)
            .keyboardType(.numbersAndPunctuation)
            .textFieldStyle(.roundedBorder)
            .frame(minHeight: 44)
            .autocorrectionDisabled()
            .focused($schreibt)
            .onChange(of: eingabe) { ungültig = false }
            .onSubmit(weiter)
        WertblattTaste(art: id == "eingabe" ? .rechnung : .ganz, titel: titel,
                       kennung: "zahlhilfe-blatt-" + id, wert: $eingabe) {
            schreibt = false
            ton.stoppe()
        }
    }

    private func beginnen() {
        schreibt = false
        if let h = Zahlenhilfe(eingabe) { neu(h) } else { ungültig = true }
    }

    @ViewBuilder private var start: some View {
        Text("Gib zwei Zahlen von 0 bis 999'999 ein. Dazwischen gehört ein Zeichen wie +, −, × oder ÷. Für Mal geht auch * und für Teilen auch : oder /. Teile nur durch Zahlen grösser als 0.")
        hören("Schreibe deine Rechnung mit zwei ganzen Zahlen auf. Wähle danach Rechenwege anschauen. Oder tippe unten auf eine Beispielrechnung.")
        feld("Deine Rechnung", id: "eingabe", weiter: beginnen)
        let unklar = Lernsuche.Rechenweg.unklarerZähler(eingabe)
        if ungültig {
            if unklar {
                Text(Lernsuche.Rechenweg.zählerhinweis)
                    .accessibilityIdentifier("zahlhilfe-zaehler")
                let grenze = "Kürze den Bruch, wenn nötig und möglich. In der Bruchwerkstatt darf oben höchstens 99 und unten höchstens 24 stehen."
                Text(grenze).font(.callout)
                hören("Für Tausender brauchst du hier ein Hochkomma. Meinst du eine ganze Zahl und einen Bruch? Setze ein Plus dazwischen. " + grenze)
                NavigationLink("Zur Bruchwerkstatt") { BruchwerkstattView() }
            } else if Rechenschritte(eingabe) != nil {
                Text("Diese Rechnung kannst du unten bei den Rechenschritten öffnen.")
            } else {
                Text("Das kann ich noch nicht lesen. Schreibe zum Beispiel 9151-2966. Lass Wörter und das Gleichheitszeichen weg.")
            }
        }
        Button("Rechenwege anschauen") { beginnen() }
            .buttonStyle(.borderedProminent)
            .accessibilityIdentifier("zahlhilfe-beginnen")
        NavigationLink {
            RechenschritteView(start: unklar || Rechenschritte(eingabe) == nil ? "" : eingabe)
        } label: {
            Label("Klammern, Kommazahlen und mehrere Schritte", systemImage: "list.number")
        }.accessibilityIdentifier("zahlhilfe-terme")
        Text("Oder probiere ein Beispiel").font(.headline)
        Group {
            beispiel("9'151 − 2'966", "minus")
            beispiel("1'012 − 998", "abstand")
            beispiel("156 + 48", "plus")
            beispiel("42 × 19", "mal")
            beispiel("50 ÷ 6", "teilen")
        }
    }

    private func beispiel(_ text: String, _ id: String) -> some View {
        Button(text) { neu(Zahlenhilfe(text)) }
            .accessibilityLabel(Text(gesprochen(text)))
            .accessibilityIdentifier("zahlhilfe-bsp-" + id)
    }

    @ViewBuilder private func wahl(_ h: Zahlenhilfe) -> some View {
        Text("Welcher Weg passt für dich?").font(.headline)
        ForEach(h.wege, id: \.rawValue) { w in
            VStack(alignment: .leading) {
                Button(h.titel(w)) { neu(h, mit: w) }
                    .accessibilityHint(Text(h.beschreibung(w)))
                    .accessibilityIdentifier("zahlhilfe-" + w.rawValue)
                Text(h.beschreibung(w)).font(.body)
            }
        }
        hören(h.aufgabe + ". " + h.wege.map { h.titel($0) + ". " + h.beschreibung($0) }.joined(separator: " "))
        stellen(h)
    }

    private func übernehmen(_ h: Zahlenhilfe) {
        schreibt = false
        guard let eigenerPlan = h.schritte(.selbst, eigenerTeil: eingabe) else { ungültig = true; return }
        plan = eigenerPlan
        wechseln()
    }

    @ViewBuilder private func eigenerWeg(_ h: Zahlenhilfe) -> some View {
        Text(h.beschreibung(.selbst))
        feld(h.art == .teilen ? "Ganze Gruppen" : "Erster Teil", id: "teil") { übernehmen(h) }
        if ungültig {
            Text(h.art == .teilen ? "Wähle mindestens eine ganze Gruppe und nur so viele, wie hineinpassen." :
                 "Schreibe eine ganze Zahl von 0 bis 999'999.")
        }
        Button("So möchte ich rechnen") { übernehmen(h) }.accessibilityIdentifier("zahlhilfe-übernehmen")
        hören(h.beschreibung(.selbst))
        stellen(h)
    }

    @ViewBuilder private func schritt(_ h: Zahlenhilfe, _ w: Zahlenhilfe.Weg, _ s: Zahlenhilfe.Schritt) -> some View {
        Text("Schritt \(zeilen.count + 1) von \(plan.count) · \(h.titel(w))").font(.headline)
        ZahlenhilfeAntwort(s: s, vorlesen: { hören($0) }, stoppen: { ton.stoppe() }) { gleichung, gezeigt in
            lösungGezeigt = lösungGezeigt || gezeigt
            zeilen.append(gleichung)
            wechseln()
        }
        .id(seite)
        stellen(h)
        if !zeilen.isEmpty {
            DisclosureGroup("Bisherige Schritte") { rechenweg }
        }
    }

    private var rechenweg: some View {
        ForEach(zeilen.indices, id: \.self) { i in
            Text(zeilen[i]).monospacedDigit().accessibilityLabel(Text(gesprochen(zeilen[i])))
        }
    }

    @ViewBuilder private func abschluss(_ h: Zahlenhilfe) -> some View {
        let text = h.aufgabe + " = " + h.ergebnis
        Text(text).font(.title2.bold()).accessibilityLabel(Text(gesprochen(text)))
        if lösungGezeigt { Text("Mindestens eine Schrittlösung wurde eingeblendet.") }
        Text("So passen die Schritte zusammen").font(.headline)
        rechenweg
        Text("Probe").font(.headline)
        Text(h.kontrolle)
            .accessibilityIdentifier("zahlhilfe-probe")
        hören(text + ". Probe. " + h.kontrolle)
        Button("Mit neuen Zahlen versuchen") { neu(h.folge) }
            .buttonStyle(.borderedProminent)
            .accessibilityIdentifier("zahlhilfe-folge")
    }

    private func stellen(_ h: Zahlenhilfe) -> some View {
        DisclosureGroup("Zeig mir die Stellenwerte") {
            stellenbild(h.a)
            Divider()
            stellenbild(h.b)
        }.accessibilityIdentifier("zahlhilfe-stellen")
    }

    private func stellenbild(_ zahl: Int) -> some View {
        let stellen = ["Einer", "Zehner", "Hunderter", "Tausender", "Zehntausender", "Hunderttausender"]
        let ziffern = String(zahl).compactMap(\.wholeNumberValue)
        return VStack(alignment: .leading, spacing: 10) {
            Text(Zahlenhilfe.schreiben(zahl)).font(.headline)
            ForEach(ziffern.indices, id: \.self) { i in
                let ziffer = ziffern[i]
                Text("\(ziffer) \(stellen[ziffern.count - i - 1])")
                HStack(spacing: 5) {
                    ForEach(0..<9, id: \.self) { n in
                        if n < ziffer { Circle().fill(Color.accentColor) } else { Circle().stroke() }
                    }
                }.frame(maxWidth: 210, maxHeight: 18).accessibilityHidden(true)
            }
        }.frame(maxWidth: .infinity, alignment: .leading)
    }
}

@MainActor
private struct ZahlenhilfeAntwort<Ton: View>: View {
    let s: Zahlenhilfe.Schritt
    let vorlesen: (String) -> Ton
    let stoppen: () -> Void
    let weiter: (String, Bool) -> Void
    @State private var antwort = ""
    @State private var rückmeldung: Zahlenhilfe.Prüfung?
    @State private var stufe = 0
    @State private var test = ""
    @State private var antwortTest: String?
    @FocusState private var schreibt: Ort?
    @AccessibilityFocusState private var fokus: Ort?
    private enum Ort: Hashable { case hilfe, antwort, probe }

    init(s: Zahlenhilfe.Schritt, vorlesen: @escaping (String) -> Ton,
         stoppen: @escaping () -> Void, weiter: @escaping (String, Bool) -> Void) {
        self.stoppen = stoppen
        self.s = s
        self.vorlesen = vorlesen
        self.weiter = weiter
    }

    private func prüfen() {
        schreibt = nil
        rückmeldung = s.prüfen(antwort)
        test = ""
        antwortTest = nil
        fokus = .antwort
    }

    private func löschen() {
        rückmeldung = nil
        test = ""
        antwortTest = nil
    }

    var body: some View {
        let text = s.frage + " " + s.rechnung + " = ?"
        Text(s.frage).font(.title2.bold())
            .accessibilityLabel(Text(Reisekarte.sprechtext(s.frage, fach: .mathematik)))
        Text(s.rechnung + " = ?").font(.title2.monospacedDigit())
            .accessibilityLabel(Text(Reisekarte.sprechtext(s.rechnung + " = ?", fach: .mathematik)))
        TextField("Meine Zahl", text: $antwort)
            .keyboardType(.numbersAndPunctuation)
            .textFieldStyle(.roundedBorder)
            .autocorrectionDisabled()
            .frame(minHeight: 44)
            .focused($schreibt, equals: .antwort)
            .onSubmit { prüfen() }
            .onChange(of: antwort) { löschen() }
            .accessibilityLabel("Meine Zahl für diesen Schritt")
            .accessibilityIdentifier("zahlhilfe-wert")
        WertblattTaste(art: .vorzeichen, titel: "Meine Zahl", kennung: "zahlhilfe-blatt-wert", wert: $antwort) {
            stoppen()
            schreibt = nil
        }
        if let rückmeldung, case .passt(let gleichung) = rückmeldung {
            Label("Diese Zahl passt.", systemImage: "checkmark.circle")
                .accessibilityFocused($fokus, equals: .antwort)
            Button("Weiter") { weiter(gleichung, stufe == 3) }
                .buttonStyle(.borderedProminent)
                .accessibilityIdentifier("zahlhilfe-weiter")
        } else {
            Button("Zahl prüfen") { prüfen() }
                .buttonStyle(.borderedProminent)
                .accessibilityIdentifier("zahlhilfe-pruefen")
            if let rückmeldung {
                switch rückmeldung {
                case .offen(let probe) where probe.nurHinweis:
                    Text(probe.frage)
                        .accessibilityFocused($fokus, equals: .antwort)
                        .accessibilityIdentifier("zahlhilfe-eingabehinweis")
                    vorlesen(probe.frage)
                    Button("Meine Zahl eingeben") {
                        stoppen()
                        schreibt = .antwort
                    }.frame(minHeight: 44).accessibilityIdentifier("zahlhilfe-zum-wert")
                case .offen(let probe):
                    gegenfrage("Diese Eingabe ist nicht eindeutig. Schreibe nur die Zahl.", probe)
                case .abweichung(let wert, let probe):
                    gegenfrage("\(wert) passt hier noch nicht. Prüfe zuerst, ob du genau diese Zahl schreiben wolltest.", probe)
                case .passt: EmptyView()
                }
            }
            if stufe < 3 {
                Button(["Gib mir einen Tipp", "Erkläre mir den Schritt", "Zeige die Lösung für diesen Schritt"][stufe]) {
                    schreibt = nil
                    stufe = min(3, stufe + 1)
                    fokus = .hilfe
                }.accessibilityIdentifier("zahlhilfe-tipp")
            }
        }
        if stufe > 0 {
            Text("Hilfe \(stufe) von 3 · \(s.strategie)").font(.headline)
            Text(s.hilfen[stufe - 1])
                .accessibilityLabel(Text(Reisekarte.sprechtext(s.hilfen[stufe - 1], fach: .mathematik)))
                .accessibilityFocused($fokus, equals: .hilfe)
        }
        vorlesen(text + (stufe == 0 ? "" : " " + s.hilfen[stufe - 1]))
        DisclosureGroup("Als Bild anschauen") {
            let bild = s.bild
            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 8) {
                    Text(bild.links).frame(maxWidth: .infinity)
                    VStack(spacing: 4) {
                        Text(bild.mitte)
                        Image(systemName: bild.rückwärts ? "arrow.left" : "arrow.right")
                            .font(.title.bold())
                    }.frame(maxWidth: .infinity)
                    Text(bild.rechts).frame(maxWidth: .infinity)
                }.monospacedDigit().multilineTextAlignment(.center).accessibilityHidden(true)
                Text(bild.vorlesen)
                    .accessibilityLabel(Text(Reisekarte.sprechtext(bild.vorlesen, fach: .mathematik)))
                vorlesen(bild.vorlesen)
            }
            .padding(.vertical, 10)
        }.accessibilityIdentifier("zahlhilfe-bild")
    }

    @ViewBuilder private func gegenfrage(_ hinweis: String, _ probe: Zahlenhilfe.Probe) -> some View {
        Text(hinweis).accessibilityFocused($fokus, equals: .antwort)
        VStack(alignment: .leading, spacing: 12) {
            Text("Kurze Zwischenfrage").font(.headline)
            Text(probe.frage)
                .accessibilityLabel(Text(Reisekarte.sprechtext(probe.frage, fach: .mathematik)))
                .accessibilityIdentifier("zahlhilfe-gegenfrage")
            TextField("Zahl zur Zwischenfrage", text: $test)
                .keyboardType(.numbersAndPunctuation)
                .textFieldStyle(.roundedBorder)
                .autocorrectionDisabled()
                .frame(minHeight: 44)
                .focused($schreibt, equals: .probe)
                .onChange(of: test) { antwortTest = nil }
                .onSubmit { vergleichen(probe) }
                .accessibilityLabel("Meine Zahl zur Zwischenfrage")
                .accessibilityIdentifier("zahlhilfe-gegentest")
            WertblattTaste(art: .vorzeichen, titel: "Zwischenfrage", kennung: "zahlhilfe-blatt-gegentest", wert: $test) {
                stoppen()
                schreibt = nil
            }
            Button("Zwischenfrage prüfen") { vergleichen(probe) }
                .accessibilityIdentifier("zahlhilfe-gegenpruefen")
            if let antwortTest {
                Text(antwortTest)
                    .accessibilityLabel(Text(Reisekarte.sprechtext(antwortTest, fach: .mathematik)))
                    .accessibilityFocused($fokus, equals: .probe)
            }
            Button("Weg der Zwischenfrage zeigen") {
                schreibt = nil
                antwortTest = probe.erklärung
                fokus = .probe
            }.accessibilityIdentifier("zahlhilfe-gegenweg")
            vorlesen(probe.frage + " " + (antwortTest ?? ""))
        }
        .padding()
        .background(.background, in: RoundedRectangle(cornerRadius: 14))
    }

    private func vergleichen(_ probe: Zahlenhilfe.Probe) {
        schreibt = nil
        if let passt = probe.prüfen(test) {
            antwortTest = passt ? "Das passt. " + probe.erklärung + " Prüfe jetzt oben deine Rechnung."
                : "Schau noch einmal. Probier die Zwischenfrage erneut oder lass dir ihren Weg zeigen."
        } else {
            antwortTest = "Schreibe nur eine ganze Zahl in das Feld."
        }
        fokus = .probe
    }
}

/// Das Blatt wertet nur vorgelegte Zahlen aus. Entwürfe und Hilfen werden
/// weder ins Journal noch in einen Elternbericht übernommen.
@MainActor
struct RechenschritteView: View {
    private enum Feld { case rechnung, teil, wert }
    private enum Abschnitt: Equatable { case wählen, rechnen, weiter, ende }
    private enum Hilfe: Int { case keine, tipp, probe }

    @Environment(\.scenePhase) private var phase
    @State private var ausdruck: String
    @State private var stand: [Rechenschritte]
    @State private var schritte = [String]()
    @State private var eigeneWahl = ""
    @State private var optionen = false
    @State private var auswahl: Rechenschritte.Teil?
    @State private var antwort = ""
    @State private var aufgedeckterSchritt = false
    @State private var abschnitt = Abschnitt.wählen
    @State private var hilfe = Hilfe.keine
    @State private var geholfen = false
    @State private var gezeigt = false
    @State private var meldung = ""
    @State private var notiz = Lernnotiz()
    @FocusState private var fokus: Feld?
    @AccessibilityFocusState private var kopf: Bool
    @AccessibilityFocusState private var rückmeldung: Bool
    @State private var seite = 0

    init(start: String = "") {
        let wert = Rechenschritte(start)
        _stand = State(initialValue: wert.map { [$0] } ?? [])
        _ausdruck = State(initialValue: wert?.aufgabe ?? "")
    }

    var body: some View {
        ScrollViewReader { scroll in
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    if let r = stand.last, let original = stand.first {
                        if abschnitt == .ende {
                            fertig(original)
                        } else {
                            titel(r.aufgabe)
                            if abschnitt == .wählen { wahl(r) }
                            else { rechnen(r) }
                            if !schritte.isEmpty {
                                DisclosureGroup("Bisherige Schritte") { bisher }
                                Button("Letzten Schritt zurücknehmen") { zurück() }
                                    .accessibilityIdentifier("term-zurueck")
                            }
                            Lernentwurf(notiz: $notiz, mitSchreibknopf: false)
                        }
                        Button("Rechnung ändern") { beginnen(nil, text: original.aufgabe) }
                            .accessibilityIdentifier("term-aendern")
                        Button("Neue Rechnung eingeben") { beginnen(nil) }
                            .accessibilityIdentifier("term-neu")
                    } else { eingabe }
                    Text("Lass persönliche Angaben weg. Deine Rechnung und Skizze bleiben nur auf diesem Blatt, bis du es verlässt. Sie zählen nicht zum Lernstand.")
                        .font(.callout).foregroundStyle(.secondary)
                }
                .font(.title3)
                .controlSize(.large)
                .buttonStyle(.bordered)
                .frame(maxWidth: 680, alignment: .leading)
                .padding(20).frame(maxWidth: .infinity)
            }
            .scrollDismissesKeyboard(.interactively)
            .onChange(of: seite) {
                scroll.scrollTo("term-kopf", anchor: .top)
                kopf = true
            }
            .onChange(of: meldung) {
                if !meldung.isEmpty {
                    scroll.scrollTo("term-rueckmeldung", anchor: .center)
                    rückmeldung = true
                }
            }
        }
        .navigationTitle("Rechenschritte")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if fokus != nil {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Tastatur schliessen") { fokus = nil }
                }
            }
        }
        .background(Color(uiColor: .systemGroupedBackground))
        .privacySensitive()
        .writingToolsBehavior(.disabled)
        .onChange(of: phase) { if phase != .active { fokus = nil } }
        .accessibilityHidden(phase != .active)
        .overlay { if phase != .active { Color(uiColor: .systemBackground).ignoresSafeArea() } }
    }

    private func titel(_ text: String) -> some View {
        Text(text).font(.title.bold().monospacedDigit())
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityLabel(Text(gesprochen(text)))
            .accessibilityAddTraits(.isHeader)
            .accessibilityFocused($kopf)
            .id("term-kopf")
    }

    private func gesprochen(_ text: String) -> String {
        // Die Stimme darf Nullen unmittelbar nach dem Komma nicht übergehen.
        var satz = ""
        var komma = false
        for zeichen in text {
            if komma, let i = zeichen.wholeNumberValue, i < 10 {
                let wörter = ["null", "eins", "zwei", "drei", "vier", "fünf", "sechs", "sieben", "acht", "neun"]
                satz += " " + wörter[i]
            } else {
                komma = zeichen == "," && satz.last?.isNumber == true
                if komma { satz += " Komma" }
                else { satz.append(zeichen) }
            }
        }
        let s = satz.replacingOccurrences(of: "(", with: " Klammer auf ")
            .replacingOccurrences(of: ")", with: " Klammer zu ")
            .replacingOccurrences(of: "−", with: " minus ")
        return Reisekarte.sprechtext(s, fach: .mathematik)
    }

    private func ton(_ text: String) -> some View {
        Zielton(text: gesprochen(text), fach: .mathematik, freigegeben: true) {}
    }

    @ViewBuilder private func feld(_ titel: String, id: String, wert: Binding<String>,
                      art: Feld, senden: @escaping () -> Void) -> some View {
        TextField(titel, text: wert)
            .textFieldStyle(.roundedBorder)
            .frame(minHeight: 44)
            .keyboardType(.numbersAndPunctuation)
            .autocorrectionDisabled()
            .textInputAutocapitalization(.never)
            .accessibilityLabel(Text(titel))
            .accessibilityIdentifier("term-" + id)
            .focused($fokus, equals: art)
            .onSubmit(senden)
            .onChange(of: wert.wrappedValue) { meldung = "" }
        WertblattTaste(art: art == .wert ? .zwischenwert : .rechnung, titel: titel,
                       kennung: "term-blatt-" + id, wert: wert) {
            fokus = nil
        }
    }

    @ViewBuilder private var nachricht: some View {
        if !meldung.isEmpty {
            Text(meldung).font(.headline)
                .accessibilityFocused($rückmeldung).accessibilityIdentifier("term-meldung")
                .id("term-rueckmeldung")
        }
    }

    @ViewBuilder private var eingabe: some View {
        titel("Was möchtest du ausrechnen?")
        Text("Schreibe deine Rechnung mit +, −, × oder ÷. Für Mal geht auch * und für Teilen der Doppelpunkt. Setze Klammern wie auf deinem Blatt.")
        feld("Deine Rechnung", id: "eingabe", wert: $ausdruck, art: .rechnung, senden: öffnen)
        Button("Rechnung öffnen", action: öffnen).buttonStyle(.borderedProminent)
            .accessibilityIdentifier("term-beginnen")
        nachricht
        Text("Komma und Punkt bedeuten hier dasselbe. Für Tausender verwende 1'000. Ich kann bis zu sechs Ziffern vor und sechs nach dem Komma sowie acht Rechenzeichen lesen.")
            .font(.callout)
        ton("Schreibe eine Rechnung oder wähle ein Beispiel aus. Du kannst mit Klammern und Kommazahlen rechnen. " + meldung)
        Text("Oder probiere ein Beispiel").font(.headline)
        beispiel("2 + 3 × 4", id: "folge")
        beispiel("(2 + 3) × 4", id: "klammer")
        beispiel("(1,25 + 2,75) × (9 − 6)", id: "komma")
        beispiel("1'000 − 5 ÷ 2", id: "teilen")
    }

    private func beispiel(_ text: String, id: String) -> some View {
        Button(text) { beginnen(Rechenschritte(text)) }
            .accessibilityLabel(Text(gesprochen(text)))
            .accessibilityIdentifier("term-bsp-" + id)
    }

    @ViewBuilder private func wahl(_ r: Rechenschritte) -> some View {
        Text("Wie weit bist du schon?").font(.headline)
        Button("Ich habe ein Ergebnis für die ganze Rechnung") { wählen(nil) }
            .accessibilityIdentifier("term-direkt")
        if r.anzahl > 1 {
            Text("Welche zwei Zahlen möchtest du zuerst verbinden? Schreibe die Teilrechnung wie oben, mit dem Zeichen dazwischen.")
            feld("Meine Teilrechnung", id: "teilfeld", wert: $eigeneWahl, art: .teil) { prüfenWahl(r) }
            Button("Diesen Schritt prüfen") { prüfenWahl(r) }
                .accessibilityIdentifier("term-waehlen")
            nachricht
            if !optionen {
                Button("Mögliche Schritte anzeigen") {
                    fokus = nil
                    geholfen = true
                    optionen = true
                }.accessibilityIdentifier("term-optionen")
            } else {
                Text(r.regel)
                Text("Wähle einen der nächsten Schritte. Die Nummer gibt an, an welcher Stelle das Rechenzeichen von links steht.")
                    .font(.callout)
                ForEach(Array(r.teile.enumerated()), id: \.element.id) { i, teil in
                    let nummer = r.position(teil) ?? teil.id
                    Button("Zeichen \(nummer) · \(teil.aufgabe)") { wählen(teil) }
                        .accessibilityLabel(Text("Rechenzeichen \(nummer). " + gesprochen(teil.aufgabe)))
                        .accessibilityIdentifier("term-teil-\(i)")
                }
            }
        } else {
            Text("Jetzt bleibt eine Teilrechnung.").font(.headline)
            if let t = r.teile.first {
                Button("Letzten Schritt rechnen") { wählen(t) }
                    .accessibilityIdentifier("term-teil-0")
            }
        }
        ton(angabe(r))
    }

    private func angabe(_ r: Rechenschritte) -> String {
        var s = r.aufgabe + ". Wie weit bist du schon? Du kannst das ganze Ergebnis prüfen."
        if r.anzahl > 1 {
            s += " Oder schreibe eine Teilrechnung mit zwei Zahlen. " + meldung
            if optionen { s += " " + r.regel + " " + r.teile.map(\.aufgabe).joined(separator: ". ") }
        }
        return s
    }

    @ViewBuilder private func rechnen(_ r: Rechenschritte) -> some View {
        let aufgabe = auswahl?.aufgabe ?? r.aufgabe
        if auswahl != nil {
            Text("Dein Schritt · " + aufgabe).font(.headline)
                .accessibilityLabel(Text("Dein Schritt. " + gesprochen(aufgabe)))
        }
        if abschnitt == .weiter {
            nachricht
            Button("Mit diesem Wert weiter") { übernehmen(r) }
                .buttonStyle(.borderedProminent).accessibilityIdentifier("term-weiter")
            Button("Wert ändern") {
                meldung = ""
                aufgedeckterSchritt = false
                abschnitt = .rechnen
            }
                .accessibilityIdentifier("term-korrigieren")
            ton(meldung)
        } else {
            feld(auswahl == nil ? "Mein Ergebnis" : "Mein Zwischenwert",
                 id: "antwort", wert: $antwort, art: .wert) { prüfen(r) }
            Button("Zahl prüfen") { prüfen(r) }.buttonStyle(.borderedProminent)
                .accessibilityIdentifier("term-pruefen")
            nachricht
            hilfen(r)
            ton(aufgabe + ". Welche Zahl erhältst du? " + meldung + " " + hilfetext(r))
        }
        Button("Anderen Weg wählen") { zurückZurWahl() }
            .accessibilityIdentifier("term-wechsel")
    }

    @ViewBuilder private func hilfen(_ r: Rechenschritte) -> some View {
        if hilfe == .keine {
            Button("Einen Hinweis holen") {
                fokus = nil
                geholfen = true
                hilfe = .tipp
            }.accessibilityIdentifier("term-hinweis")
        } else {
            Text(hilfetext(r)).accessibilityLabel(Text(gesprochen(hilfetext(r))))
            if hilfe == .tipp {
                Button("Zeig es mir anders") { hilfe = .probe }
                    .accessibilityIdentifier("term-zeigen")
            } else {
                Button(auswahl == nil ? "Den Lösungsweg aufdecken" : "Diese Teillösung aufdecken") {
                    fokus = nil
                    gezeigt = true
                    if let t = auswahl {
                        aufgedeckterSchritt = true
                        meldung = "Aufgedeckt · " + t.aufgabe + " = " + t.ergebnis
                        abschnitt = .weiter
                    } else {
                        abschnitt = .ende
                        meldung = ""
                        seite += 1
                    }
                }.accessibilityIdentifier("term-loesung")
            }
        }
    }

    private func hilfetext(_ r: Rechenschritte) -> String {
        guard hilfe != .keine else { return "" }
        if let t = auswahl {
            return hilfe == .tipp ? t.tipp : t.tipp + " Prüfe mit der Lücke. " + t.probe
        }
        if hilfe == .tipp { return r.regel }
        guard let t = r.teile.first else { return "" }
        return r.regel + " Ein möglicher Anfang ist " + t.aufgabe + ". " + t.tipp
    }

    @ViewBuilder private var bisher: some View {
        ForEach(schritte.indices, id: \.self) { i in
            Text(schritte[i]).monospacedDigit().accessibilityLabel(Text(gesprochen(schritte[i])))
        }
    }

    @ViewBuilder private func fertig(_ original: Rechenschritte) -> some View {
        let zeile = original.aufgabe + " = " + original.ergebnis
        titel("Am Ziel")
        Text(zeile).font(.title2.bold().monospacedDigit())
            .accessibilityLabel(Text(gesprochen(zeile))).accessibilityIdentifier("term-fertig")
        if gezeigt {
            Text("Du hast mindestens eine Lösung aufgedeckt.")
        } else {
            Text("Der Zahlenwert stimmt." + (geholfen ? " Du hast eine Hilfe geöffnet." : ""))
        }
        if !schritte.isEmpty {
            Text("Verwendete Schritte").font(.headline)
            bisher
        }
        DisclosureGroup("Einen ganzen Beispielweg vergleichen") {
            ForEach(Array(original.beispiel.enumerated()), id: \.offset) { _, zeile in
                Text(zeile).accessibilityLabel(Text(gesprochen(zeile)))
            }
        }
        ton(zeile + ". Versuche jetzt eine andere Rechnung.")
        if let neu = original.übung {
            Button("Mit neuen Zahlen üben") { beginnen(neu) }
                .buttonStyle(.borderedProminent).accessibilityIdentifier("term-ueben")
        }
    }

    private func öffnen() {
        fokus = nil
        do { beginnen(try Rechenschritte.lesen(ausdruck)) }
        catch { meldung = error.text }
    }

    private func beginnen(_ r: Rechenschritte?, text: String = "") {
        stand = r.map { [$0] } ?? []
        ausdruck = r?.aufgabe ?? text
        schritte = []
        geholfen = false
        gezeigt = false
        notiz = Lernnotiz()
        zurückZurWahl()
    }

    private func zurückZurWahl() {
        abschnitt = .wählen
        auswahl = nil
        aufgedeckterSchritt = false
        eigeneWahl = ""
        antwort = ""
        optionen = false
        meldung = ""
        hilfe = .keine
        fokus = nil
        seite += 1
    }

    private func wählen(_ t: Rechenschritte.Teil?) {
        auswahl = t
        abschnitt = .rechnen
        meldung = ""
        fokus = nil
        seite += 1
    }

    private func prüfenWahl(_ r: Rechenschritte) {
        fokus = nil
        let treffer = r.passend(eigeneWahl)
        if treffer.count == 1 { wählen(treffer[0]); return }
        if treffer.count > 1 {
            meldung = "Dieser Schritt kommt mehrfach vor. Wähle in der Liste die Stelle."
            optionen = true
            geholfen = true
        } else {
            meldung = "Ich kann den Schritt hier nicht eindeutig zuordnen. Prüfe die Klammern und die Reihenfolge. Andere Rechenwege kannst du auf der Skizze zeigen."
        }
    }

    private func prüfen(_ r: Rechenschritte) {
        fokus = nil
        if let t = auswahl {
            if t.prüfen(antwort) == true {
                meldung = "Der Wert passt. " + t.aufgabe + " = " + t.ergebnis
                abschnitt = .weiter
            } else { meldung = t.rückmeldung(antwort) }
        } else if r.prüfen(antwort) == true {
            meldung = ""
            abschnitt = .ende
            seite += 1
        } else { meldung = r.rückmeldung(antwort) }
    }

    private func übernehmen(_ r: Rechenschritte) {
        guard abschnitt == .weiter, let t = auswahl,
              let neu = r.ersetzen(t, durch: aufgedeckterSchritt ? t.ergebnis : antwort) else { return }
        schritte.append(t.aufgabe + " = " + t.ergebnis)
        stand.append(neu)
        zurückZurWahl()
        if neu.fertig { abschnitt = .ende }
    }

    private func zurück() {
        guard stand.count > 1, !schritte.isEmpty else { return }
        stand.removeLast()
        schritte.removeLast()
        zurückZurWahl()
    }
}

/// Die Zahlen stammen aus einer syntaktisch geprüften Gleichung. Keine
/// Nutzereingaben oder Lösungswege an das Lernjournal weiterreichen.
@MainActor
struct RechenwaageView: View {
    @Environment(\.scenePhase) private var phase
    @State private var auftrag: Rechenwaage
    @State private var zahl = ""
    @State private var versuch: Rechenwaage.Probe?
    @State private var fehler = false
    @State private var stufe = 0
    @State private var notiz = Lernnotiz()
    @FocusState private var schreibt: Bool
    @AccessibilityFocusState private var fokus: String?
    @State private var ziel: String?

    init(start: Rechenwaage) {
        _auftrag = State(initialValue: start)
    }

    var body: some View {
        ScrollViewReader { scroll in
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text(auftrag.aufgabe).font(.largeTitle.bold()).monospacedDigit()
                        .accessibilityLabel(Text(auftrag.ansage))
                        .accessibilityAddTraits(.isHeader)
                        .accessibilityIdentifier("waage-aufgabe")
                        .accessibilityFocused($fokus, equals: "oben").id("oben")
                    Text("Welche Zahl passt in die Lücke? Die beiden Seiten sollen gleich viel ergeben.")
                    Zielton(text: auftrag.ansage + ". Welche Zahl passt in die Lücke? Beide Seiten sollen gleich viel ergeben.",
                            fach: .mathematik, freigegeben: true, kennung: "waage-auftrag-ton") {}
                        .id(auftrag.aufgabe)
                    TextField("Zahl für die Lücke", text: $zahl)
                        .textFieldStyle(.roundedBorder).keyboardType(.numberPad)
                        .autocorrectionDisabled().focused($schreibt)
                        .onSubmit { prüfen() }
                        .onChange(of: zahl) { versuch = nil; fehler = false }
                        .accessibilityIdentifier("waage-zahl")
                    WertblattTaste(art: .ganz, titel: "Zahl für die Lücke", kennung: "waage-blatt",
                                   wert: $zahl) { schreibt = false }
                    Button("Beide Seiten prüfen") { prüfen() }
                        .buttonStyle(.borderedProminent).disabled(zahl.isEmpty)
                        .accessibilityIdentifier("waage-pruefen")
                    if fehler {
                        Text("Schreibe nur die Zahl mit bis zu vier Ziffern. Auch null ist möglich.")
                            .accessibilityIdentifier("waage-fehler")
                            .accessibilityFocused($fokus, equals: "probe").id("probe")
                    }
                    if let versuch {
                        vergleich(versuch)
                        Button("Andere Zahl einsetzen") {
                            zahl = ""
                            self.versuch = nil
                            schreibt = true
                            ziel = "oben"
                        }.accessibilityIdentifier("waage-aendern")
                    }
                    if stufe > 0 {
                        let text = stufe == 1 ? auftrag.blick : (stufe == 2 ? auftrag.schritt : auftrag.beispiel)
                        Text(text).lineSpacing(4)
                            .accessibilityLabel(Text(Lernansage.rechnung(text)))
                            .accessibilityIdentifier("waage-hilfe")
                            .accessibilityFocused($fokus, equals: "hilfe").id("hilfe")
                        Zielton(text: Lernansage.rechnung(text), fach: .mathematik,
                                freigegeben: true, kennung: "waage-hilfe-ton") {}.id(text)
                    }
                    if stufe < 3 {
                        Button(stufe == 0 ? "Worauf muss ich achten?" : (stufe == 1 ? "Einen Schritt zeigen" : "Lösung mit Probe zeigen")) {
                            guard stufe < 3 else { return }
                            schreibt = false
                            stufe += 1
                            ziel = "hilfe"
                        }.accessibilityIdentifier("waage-tipp")
                    }
                    if versuch?.stimmt == true || stufe == 3 {
                        Button("Mit anderen Zahlen üben") {
                            auftrag = auftrag.nächste
                            leeren()
                            ziel = "oben"
                        }.accessibilityIdentifier("waage-weiter")
                    }
                    Lernentwurf(notiz: $notiz, mitSchreibknopf: false)
                    Text("Eigene Aufgabe in der Fragehilfe oder im Hausaufgabenblatt")
                        .font(.headline)
                    Text(Rechenwaage.format)
                        .font(.callout).foregroundStyle(.secondary)
                    Text("Dein Versuch hier zählt nicht für den Lernstand.")
                        .font(.callout).foregroundStyle(.secondary)
                }
                .font(.title3).controlSize(.large).buttonStyle(.bordered)
                .frame(maxWidth: 650, alignment: .leading).padding(20)
                .frame(maxWidth: .infinity)
            }
            .onChange(of: ziel) {
                guard phase == .active, let ort = ziel else { return }
                scroll.scrollTo(ort, anchor: .top)
                fokus = ort
                ziel = nil
            }
        }
        .navigationTitle("Rechenwaage").navigationBarTitleDisplayMode(.inline)
        .privacySensitive().writingToolsBehavior(.disabled)
        .accessibilityHidden(phase != .active)
        .overlay { if phase != .active { Color(uiColor: .systemBackground).ignoresSafeArea() } }
        .onChange(of: phase) {
            if phase != .active { schreibt = false }
            if phase == .background { leeren() }
        }
    }

    private func prüfen() {
        guard phase == .active else { return }
        schreibt = false
        versuch = auftrag.prüfen(zahl)
        fehler = versuch == nil
        ziel = "probe"
    }

    private func leeren() {
        schreibt = false
        zahl = ""
        versuch = nil
        stufe = 0
        fehler = false
        notiz = Lernnotiz()
    }

    @ViewBuilder private func vergleich(_ probe: Rechenwaage.Probe) -> some View {
        let werte = "Links \(probe.links), rechts \(probe.rechts)."
        let gesprochen = Lernansage.rechnung(probe.eingesetzt + ". " + werte + " " + probe.meldung)
        VStack(alignment: .leading, spacing: 12) {
            Text(probe.eingesetzt).font(.title2.bold())
            if min(probe.links, probe.rechts) >= 0 {
                let grenze = max(1, max(probe.links, probe.rechts))
                balken("Links", wert: probe.links, grenze: grenze)
                balken("Rechts", wert: probe.rechts, grenze: grenze)
            } else {
                Text(werte)
            }
            Text(probe.meldung).fixedSize(horizontal: false, vertical: true)
        }
        .padding().background(.background, in: RoundedRectangle(cornerRadius: 18))
        .accessibilityElement(children: .ignore).accessibilityLabel(Text(gesprochen))
        .accessibilityIdentifier("waage-vergleich")
        .accessibilityFocused($fokus, equals: "probe").id("probe")
        Zielton(text: gesprochen, fach: .mathematik, freigegeben: true,
                kennung: "waage-vergleich-ton") {}.id(gesprochen)
    }

    private func balken(_ name: String, wert: Int, grenze: Int) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(name + " · " + String(wert)).bold().monospacedDigit()
            GeometryReader { raum in
                Capsule().fill(.secondary.opacity(0.15))
                    .overlay(alignment: .leading) {
                        Capsule().fill(Color.accentColor)
                            .frame(width: raum.size.width * CGFloat(wert) / CGFloat(grenze))
                    }
            }.frame(height: 16)
        }
    }
}
