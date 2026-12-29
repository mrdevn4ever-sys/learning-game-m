import SwiftUI
import TaskEngine

/// Die zwei Entwürfe und ihre Vergleichsfassungen gehören nur zu dieser Ansicht.
/// Die Sprachausgabe erhält ausschliesslich feste Aufgaben und Hilfen.
@MainActor
struct ArgumenthilfeView: View {
    private typealias Teil = Argumenthilfe.Teil
    private typealias Thema = Argumenthilfe.Thema
    private enum Abschnitt: Hashable { case oben, prüfen, vergleichen }

    @Environment(\.scenePhase) private var phase
    @FocusState private var schreibt: Teil?
    @AccessibilityFocusState private var fokus: Abschnitt?
    @State private var blatt = Argumenthilfe()
    @State private var generation = 0
    @State private var zuLang: Teil?
    @State private var nächstesThema: Thema?
    @State private var löschen = false
    @State private var ersetzen = false
    @State private var ton = Vorleseauftrag()
    @State private var stimme: String?
    @State private var tonFehlt = false

    var body: some View {
        ScrollViewReader { scroll in
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    kopf(scroll)
                    ForEach(Teil.allCases, id: \.self) { teil in
                        karte(teil, generation)
                    }
                    .id(generation)
                    if let schutz = blatt.schutz {
                        Text(schutz.text)
                            .font(.headline)
                            .accessibilityIdentifier("argument-schutz")
                        hören(nil, hinweis: schutz)
                    } else {
                        lesetext
                        prüfung(scroll)
                        vergleich(scroll)
                    }
                    weiter(scroll)
                }
                .frame(maxWidth: 680, alignment: .leading)
                .padding(20).frame(maxWidth: .infinity)
            }
            .scrollDismissesKeyboard(.interactively)
        }
        .background(Color(uiColor: .systemGroupedBackground))
        .navigationTitle("Eine Meinung begründen")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if stimme != nil {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Vorlesen stoppen", systemImage: "stop.circle") { ton.stoppe() }
                }
            }
        }
        .writingToolsBehavior(.disabled)
        .privacySensitive()
        .accessibilityHidden(phase != .active)
        .overlay {
            if phase != .active { Color(uiColor: .systemBackground).ignoresSafeArea() }
        }
        .task {
            let id = await ton.stimme(für: ["de-CH", "de-DE"])
            guard !Task.isCancelled else { return }
            stimme = id
            tonFehlt = id == nil
        }
        .onChange(of: phase) { if phase != .active { stoppen() } }
        .onDisappear {
            stoppen()
            generation += 1
            blatt.verwerfen()
        }
    }

    private func kopf(_ scroll: ScrollViewProxy) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(blatt.folge ? "Neue Frage, gleicher Weg" : "Was denkst du?")
                .font(.title.bold()).accessibilityAddTraits(.isHeader)
                .accessibilityFocused($fokus, equals: .oben).id(Abschnitt.oben)
            Menu {
                ForEach(Thema.allCases, id: \.self) { thema in
                    Button(thema.rawValue) {
                        guard thema != blatt.thema else { return }
                        stoppen()
                        if blatt.hatEntwürfe {
                            nächstesThema = thema
                            löschen = true
                        } else {
                            wechseln(thema, scroll)
                        }
                    }
                }
            } label: {
                Label(blatt.thema.rawValue, systemImage: "chevron.up.chevron.down")
                    .frame(minHeight: 44)
            }
            .accessibilityHint("Thema wählen")
            .accessibilityIdentifier("argument-thema")
            Text(blatt.auftrag.frage).font(.title3)
            Text("Lass Namen und private Angaben weg. Beim Schliessen dieser Hilfe verschwinden beide Texte und ihre gemerkten Fassungen.")
            if tonFehlt {
                if stimme == nil { Text("Eine deutsche Vorlesestimme fehlt. Alle Hilfen kannst du hier lesen.") }
                else { Tonhinweis() }
            }
            if blatt.schutz == nil { hören(nil) }
        }
        .alert("Beide Texte und alle Fassungen löschen?", isPresented: $löschen) {
            Button("Abbrechen", role: .cancel) { nächstesThema = nil }
            Button("Löschen", role: .destructive) { wechseln(nächstesThema ?? blatt.thema, scroll) }
        } message: {
            Text(nächstesThema == nil ? "Du beginnst von vorn." : "Beim Themenwechsel beginnst du von vorn.")
        }
    }

    private func karte(_ teil: Teil, _ stand: Int) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(teil.titel).font(.headline).accessibilityAddTraits(.isHeader)
            Text(teil.frage)
            TextField(teil.titel, text: Binding(
                get: { blatt.text(teil) },
                set: { neu in
                    guard stand == generation else { return }
                    if !blatt.ändern(teil, neu) { zuLang = teil }
                    else if zuLang == teil { zuLang = nil }
                    if blatt.schutz != nil {
                        ton.stoppe()
                        ersetzen = false
                    }
                }
            ), axis: .vertical)
            .lineLimit(2...6).textFieldStyle(.roundedBorder)
            .autocorrectionDisabled().focused($schreibt, equals: teil)
            .accessibilityLabel(teil.titel).accessibilityIdentifier("argument-" + teil.rawValue)
            if zuLang == teil {
                Text("Das war zu viel auf einmal. Der bisherige Text bleibt stehen. Versuche es mit höchstens 240 Zeichen.")
                    .font(.callout.bold())
            }
            if let schutz = blatt.schutz, schreibt == teil {
                Text(schutz.text).font(.headline)
                    .accessibilityIdentifier("argument-eingabe-schutz")
            }
            if blatt.schutz == nil && blatt.stufe(teil) > 0 {
                Text(blatt.hilfe(teil).joined(separator: "\n"))
                    .accessibilityIdentifier("argument-tipp-" + teil.rawValue)
            }
            if blatt.schutz == nil && blatt.stufe(teil) < 3 {
                let titel = ["Denktipp", "Satzanfang", "Beispiel zeigen"][blatt.stufe(teil)]
                Button(titel) {
                    stoppen()
                    blatt.helfen(teil)
                }
                .accessibilityLabel(titel + " für «" + teil.titel + "»")
                .accessibilityIdentifier("argument-hilfe-" + teil.rawValue)
            }
            if blatt.schutz == nil { hören(teil) }
        }
        .buttonStyle(.bordered).controlSize(.large)
        .padding().frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16))
    }

    @ViewBuilder private func hören(_ teil: Teil?, hinweis: Hausblatt.Hinweis? = nil) -> some View {
        if let stimme {
            Button {
                guard phase == .active, hinweis == blatt.schutz else { return }
                let satz = hinweis?.text ?? teil.map { ([$0.frage] + blatt.hilfe($0)).joined(separator: "\n") } ?? blatt.auftrag.frage
                tonFehlt = false
                ton.sprich(satz, stimmenID: stimme) { tonFehlt = true }
            } label: {
                Label(hinweis != nil ? "Hinweis hören" : (teil == nil ? "Aufgabe hören" : "Frage und offene Hilfen hören"), systemImage: "speaker.wave.2")
                    .frame(minHeight: 44)
            }
            .accessibilityLabel(hinweis != nil ? "Hinweis hören" : teil.map { "Frage und offene Hilfen zu «\($0.titel)» hören" } ?? "Aufgabe hören")
        }
    }

    private var lesetext: some View {
        DisclosureGroup("Als zusammenhängenden Text lesen") {
            VStack(alignment: .leading, spacing: 12) {
                Text(verbatim: Teil.allCases.map { blatt.text($0) }
                    .filter { !$0.isEmpty }.joined(separator: " "))
                Text("Lies deinen Text einmal am Stück. Erklärt dein Grund die Meinung? Macht das Beispiel den Grund sichtbar? Wo brauchst du noch einen Übergang oder einen Punkt?")
                    .font(.callout)
            }
            .padding(.vertical, 8)
        }
        .frame(minHeight: 44).disabled(!blatt.hatText)
        .accessibilityIdentifier("argument-lesetext")
    }

    private func prüfung(_ scroll: ScrollViewProxy) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Button("Text prüfen") {
                stoppen()
                blatt.prüfen()
                zeigen(.prüfen, scroll)
            }
            .buttonStyle(.borderedProminent).controlSize(.large)
            .accessibilityIdentifier("argument-pruefen")
            .id(Abschnitt.prüfen)
            if blatt.geprüft {
                Text("Was fällt an den Wörtern auf?")
                    .font(.headline).accessibilityAddTraits(.isHeader)
                    .accessibilityFocused($fokus, equals: .prüfen)
                Text("Ich vergleiche Wörter. Ob dein Grund passt und ob etwas stimmt, prüfst du selbst oder mit einer anderen Person.")
                ForEach(Teil.allCases, id: \.self) { teil in
                    if let befund = blatt.befund(teil) {
                        Text(teil.titel).bold()
                        Text(befund.hinweis(teil))
                            .accessibilityIdentifier("argument-hinweis-" + teil.rawValue)
                    }
                }
            }
        }
    }

    private func vergleich(_ scroll: ScrollViewProxy) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Zwei Fassungen vergleichen").font(.title2.bold())
                .accessibilityAddTraits(.isHeader)
                .accessibilityFocused($fokus, equals: .vergleichen).id(Abschnitt.vergleichen)
            Text("Merke dir eine Fassung und ändere oben etwas. Unten kannst du beide Fassungen vergleichen, bis du diese Hilfe schliesst.")
            Button(blatt.hatVergleich ? "Gemerkte Fassung ersetzen" : "Fassung merken") {
                stoppen()
                if blatt.hatVergleich { ersetzen = true }
                else {
                    blatt.merken()
                    zeigen(.vergleichen, scroll)
                }
            }
            .disabled(!blatt.hatText).buttonStyle(.bordered).controlSize(.large)
            .accessibilityIdentifier("argument-merken")
            .alert("Gemerkte Fassung ersetzen?", isPresented: $ersetzen) {
                Button("Abbrechen", role: .cancel) {}
                Button("Ersetzen", role: .destructive) { blatt.merken() }
            } message: {
                Text("Die bisherige Vergleichsfassung zu dieser Frage verschwindet.")
            }
            if blatt.hatVergleich {
                ForEach(Teil.allCases, id: \.self) { teil in
                    if let alt = blatt.vorher(teil), let änderung = blatt.änderung(teil) {
                        Divider()
                        Text(teil.titel).font(.headline).accessibilityAddTraits(.isHeader)
                        Text(änderung.rawValue).bold()
                            .accessibilityIdentifier("argument-vergleich-" + teil.rawValue)
                        fassung("Vorher", alt)
                        fassung("Jetzt", blatt.text(teil))
                    }
                }
                Text("Welche Fassung würdest du vorlesen? Erkläre an einer Stelle, weshalb.")
            }
        }
    }

    private func fassung(_ name: String, _ text: String) -> some View {
        VStack(alignment: .leading) {
            Text(name).font(.subheadline.bold())
            Text(verbatim: text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "Noch leer" : text)
        }
        .accessibilityElement(children: .combine)
    }

    private func weiter(_ scroll: ScrollViewProxy) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Divider()
            Text(blatt.folge ? "Deine erste Frage bleibt hier offen." : "Kannst du auch bei einer neuen Frage eine Meinung begründen? Dein erster Text bleibt hier offen.")
            Button(blatt.folge ? "Zurück zur ersten Frage" : "Neue Frage ausprobieren") {
                stoppen()
                generation += 1
                zuLang = nil
                blatt.wechseln()
                zeigen(.oben, scroll)
            }
            .buttonStyle(.borderedProminent).controlSize(.large)
            .accessibilityIdentifier(blatt.folge ? "argument-zurueck" : "argument-weiter")
            Button("Beide Texte löschen", role: .destructive) {
                stoppen()
                nächstesThema = nil
                löschen = true
            }
            .disabled(!blatt.hatEntwürfe).buttonStyle(.bordered).controlSize(.large)
            .accessibilityIdentifier("argument-loeschen")
        }
    }

    private func wechseln(_ thema: Thema, _ scroll: ScrollViewProxy) {
        generation += 1
        blatt = Argumenthilfe(thema: thema)
        nächstesThema = nil
        zuLang = nil
        zeigen(.oben, scroll)
    }

    private func zeigen(_ abschnitt: Abschnitt, _ scroll: ScrollViewProxy) {
        Task { @MainActor in
            await Task.yield()
            guard phase == .active else { return }
            scroll.scrollTo(abschnitt, anchor: .top)
            fokus = abschnitt
        }
    }

    private func stoppen() {
        ton.stoppe()
        schreibt = nil
    }
}
