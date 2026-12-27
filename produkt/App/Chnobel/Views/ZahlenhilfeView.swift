import SwiftUI
import TaskEngine

@MainActor
struct ZahlenhilfeView: View {
    @Environment(\.scenePhase) private var phase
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
        .onDisappear { neu(nil) }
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

    private func feld(_ titel: String, id: String, weiter: @escaping () -> Void) -> some View {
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
    }

    private func beginnen() {
        schreibt = false
        if let h = Zahlenhilfe(eingabe) { neu(h) } else { ungültig = true }
    }

    @ViewBuilder private var start: some View {
        Text("Gib zwei Zahlen von 0 bis 999'999 ein. Dazwischen gehört ein Zeichen wie +, −, × oder ÷. Für Mal geht auch * und für Teilen auch : oder /. Teile nur durch Zahlen grösser als 0.")
        hören("Schreibe deine Rechnung mit zwei ganzen Zahlen auf. Wähle danach Rechenwege anschauen. Oder tippe unten auf eine Beispielrechnung.")
        feld("Deine Rechnung", id: "eingabe", weiter: beginnen)
        if ungültig { Text("Das kann ich noch nicht lesen. Schreibe zum Beispiel 9151-2966. Lass Wörter und das Gleichheitszeichen weg.") }
        Button("Rechenwege anschauen") { beginnen() }
            .buttonStyle(.borderedProminent)
            .accessibilityIdentifier("zahlhilfe-beginnen")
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
        ZahlenhilfeAntwort(s: s, vorlesen: { hören($0) }) { gleichung, gezeigt in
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
    let weiter: (String, Bool) -> Void
    @State private var antwort = ""
    @State private var rückmeldung: Zahlenhilfe.Prüfung?
    @State private var stufe = 0
    @State private var test = ""
    @State private var antwortTest: String?
    @FocusState private var schreibt: Ort?
    @AccessibilityFocusState private var fokus: Ort?
    private enum Ort: Hashable { case hilfe, antwort, probe }

    init(s: Zahlenhilfe.Schritt, vorlesen: @escaping (String) -> Ton, weiter: @escaping (String, Bool) -> Void) {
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
            Button("Zwischenfrage prüfen") { vergleichen(probe) }
                .accessibilityIdentifier("zahlhilfe-gegenpruefen")
            if let antwortTest {
                Text(antwortTest)
                    .accessibilityLabel(Text(Reisekarte.sprechtext(antwortTest, fach: .mathematik)))
                    .accessibilityFocused($fokus, equals: .probe)
            }
            vorlesen(probe.frage + " " + (antwortTest ?? ""))
        }
        .padding()
        .background(.background, in: RoundedRectangle(cornerRadius: 14))
    }

    private func vergleichen(_ probe: Zahlenhilfe.Probe) {
        schreibt = nil
        if let passt = probe.prüfen(test) {
            antwortTest = (passt ? "Das passt. " : "Schau noch einmal. ") + probe.erklärung +
                (passt ? " Prüfe jetzt oben deine Rechnung." : " Probier die Zwischenfrage noch einmal.")
        } else {
            antwortTest = "Schreibe nur eine ganze Zahl in das Feld."
        }
        fokus = .probe
    }
}
