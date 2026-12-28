import SwiftUI
import TaskEngine

@MainActor
struct MedienlaborView: View {
    let heft: Lernreise
    let beschäftigt: Bool
    let verfügbar: Bool
    var startblatt: (kanton: Reisekanton, id: String, nummer: Int)? = nil
    let senden: (Lernreise.Aktion) -> Void
    @State private var einstiegGeprüft = false
    @State private var seite: Medienauftrag?
    @State private var nummer = 0
    @Environment(\.dismiss) private var schliessen
    @Environment(\.scenePhase) private var phase

    private var journal: Laborjournal { heft.laborjournal }

    var body: some View {
        NavigationStack {
            Group {
                if !verfügbar {
                    ContentUnavailableView("Schritt nicht bestätigt", systemImage: "exclamationmark.triangle",
                        description: Text("Schliesse das Labor und lade dein Heft erneut."))
                } else if let a = seite {
                    detail(a)
                } else {
                    übersicht
                }
            }
            .navigationTitle("Medienlabor")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Schliessen") { schliessen() }.accessibilityIdentifier("labor-schliessen")
                }
                if seite != nil {
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Alle Aufträge") { seite = nil }.accessibilityIdentifier("labor-liste")
                    }
                }
            }
        }
        .onAppear(perform: fortsetzen)
        .interactiveDismissDisabled(beschäftigt)
        .disabled(beschäftigt)
        .fontDesign(.rounded)
        .privacySensitive()
        .writingToolsBehavior(.disabled)
        .accessibilityHidden(phase != .active)
        .overlay { if phase != .active { Color(uiColor: .systemBackground).ignoresSafeArea() } }
    }

    private func fortsetzen() {
        guard !einstiegGeprüft else { return }
        einstiegGeprüft = true
        guard verfügbar, let startblatt, startblatt.kanton == heft.kanton,
              let blatt = journal.blatt(startblatt.kanton, startblatt.id),
              blatt.nummer == startblatt.nummer,
              Medienauftrag.angebot(heft.kanton, heft.stufe).contains(blatt.aufgabe) else { return }
        nummer = blatt.nummer
        seite = blatt.aufgabe
    }

    @ViewBuilder private func detail(_ a: Medienauftrag) -> some View {
        let blatt = journal.blatt(heft.kanton, a.id)
        let letzter = journal.letzter(heft.kanton, a.id)
        let beleg = letzter?.blatt.nummer == nummer ? letzter : nil
        if let b = beleg?.blatt ?? blatt, b.nummer == nummer, heft.stufe == a.klasse {
            let direkt = startblatt?.kanton == b.ort && startblatt?.id == a.id && startblatt?.nummer == nummer
            Laborblatt(blatt: b, beleg: beleg, fortsetzung: direkt, senden: { aktion in
                guard verfügbar, !beschäftigt, phase == .active, nummer == b.nummer,
                      seite?.id == a.id, heft.kanton == b.ort, heft.stufe == a.klasse else { return }
                senden(.medienlaborV1(a.id, b.nummer, aktion))
            }, wiederholen: { öffnen(a) })
            .id(a.id + "-\(nummer)")
        } else if beschäftigt {
            ProgressView("Auftrag öffnen …")
        } else {
            Text("Der Auftrag konnte nicht geöffnet werden. Gehe zurück zur Liste.")
        }
    }

    private func öffnen(_ a: Medienauftrag) {
        guard verfügbar, !beschäftigt, phase == .active else { return }
        let nr = journal.nummer(heft.kanton, a.id)
        if journal.blatt(heft.kanton, a.id) == nil { senden(.medienlaborV1(a.id, nr, .öffnen)) }
        nummer = nr
        seite = a
    }

    private var übersicht: some View {
        let auswahl = Medienauftrag.angebot(heft.kanton, heft.stufe)
        return List {
            Section {
                Text("Probiere etwas aus. Vergleiche dann dein Vorgehen mit einem Beispiel. Die Frage dazu kannst du auch ohne Zeichnen beantworten.")
                Text("Das Heft merkt sich offene Aufträge, Tipp, Beispiel, Vorlesewunsch und bestätigte Wahl. Skizze und Übungsgerät verschwinden beim Verlassen des Blatts. Lass persönliche Angaben weg.")
                    .font(.callout)
            } header: { Text("\(heft.kanton.rawValue) · \(heft.stufe). Klasse") }
            if auswahl.isEmpty { Text("Hier ist gerade kein Auftrag verfügbar.") }
            ForEach(auswahl) { a in
                Section {
                    Button {
                        öffnen(a)
                    } label: {
                        VStack(alignment: .leading, spacing: 7) {
                            Label(a.titel, systemImage: a.code.hasPrefix("MI.1") ? "bubble.left.and.bubble.right" : "ipad")
                                .font(.headline)
                            Text(a.ziel).foregroundStyle(.primary)
                            if journal.blatt(heft.kanton, a.id) != nil { Text("Fortsetzen") }
                        }.frame(minHeight: 44)
                    }.accessibilityIdentifier("labor-" + a.code)
                    if let letzter = journal.letzter(heft.kanton, a.id) {
                        Button("Letzte Antwort und neue Aufgabe ansehen") {
                            nummer = letzter.blatt.nummer
                            seite = a
                        }.accessibilityIdentifier("labor-zuletzt-" + a.code)
                            .accessibilityLabel(Text(a.titel + " · Letzte Antwort und neue Aufgabe ansehen"))
                    }
                }
            }
        }
    }
}

@MainActor
private struct Laborblatt: View {
    let blatt: Laborjournal.Blatt
    let beleg: Laborjournal.Beleg?
    let fortsetzung: Bool
    let senden: (Laborjournal.Schritt) -> Void
    let wiederholen: () -> Void

    private enum Ort: Hashable { case auftrag, modell, tipp, beispiel, antwort, vergleich }
    private var a: Medienauftrag { blatt.aufgabe }
    @State private var notiz = Lernnotiz()
    @State private var wahl: Int?
    @State private var vergleich = false
    @State private var rücksprung = 0
    @AccessibilityFocusState private var fokus: Ort?

    private var tontext: String {
        var zeilen = [a.titel, a.ziel, a.wissen, a.auftrag]
        if blatt.tipp { zeilen.append(a.tipp) }
        if blatt.beispiel { zeilen.append(a.beispiel) }
        zeilen += [a.frage] + blatt.auswahl
        if let beleg {
            zeilen += [beleg.ergebnis, beleg.grund]
            if !blatt.beispiel { zeilen.append(a.beispiel) }
            zeilen.append(a.wechsel)
            if vergleich { zeilen.append(a.pruefen) }
        }
        return zeilen.joined(separator: " … ")
    }

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text(a.titel).font(.title.bold()).accessibilityAddTraits(.isHeader)
                        .id(Ort.auftrag).accessibilityFocused($fokus, equals: .auftrag)
                    Text(a.ziel).font(.headline)
                    Text(a.wissen)
                    Zielton(text: tontext, fach: .informatik, freigegeben: beleg != nil || blatt.ton) { senden(.vorlesen) }
                    Label("Dein Auftrag", systemImage: "hand.point.up.left").font(.title2.bold())
                    Text(a.auftrag)
                    if let start = Probegerät(a.code) {
                        Übungsgerät(start: start, rücksprung: rücksprung).id(Ort.modell)
                    }
                    Text("Nutze das Blatt, Papier oder erkläre deinen Weg laut. Was du zeichnest, bleibt nur hier.")
                        .font(.callout)
                    Lernentwurf(notiz: $notiz)
                    hilfen
                    Text(a.frage).font(.title3.bold()).accessibilityIdentifier("labor-frage")
                    if let beleg {
                        auswertung(beleg, proxy)
                    } else {
                        antworten
                    }
                }
                .buttonStyle(.bordered)
                .controlSize(.large)
                .frame(maxWidth: 680, alignment: .leading)
                .padding(20).frame(maxWidth: .infinity)
            }
            .background(Color(uiColor: .systemGroupedBackground))
            .onChange(of: blatt.tipp) { zeigen(.tipp, proxy) }
            .onChange(of: blatt.beispiel) { zeigen(.beispiel, proxy) }
            .onChange(of: beleg != nil, initial: true) {
                if beleg != nil { zeigen(.antwort, proxy) }
                else if fortsetzung && blatt.tipp { zeigen(.tipp, proxy) }
                else if fortsetzung && blatt.beispiel { zeigen(.beispiel, proxy) }
            }
            .onChange(of: vergleich) { if vergleich { zeigen(.vergleich, proxy) } }
        }
    }

    private func zeigen(_ ort: Ort, _ proxy: ScrollViewProxy) {
        proxy.scrollTo(ort, anchor: .top)
        if ort == .modell { rücksprung += 1 } else { fokus = ort }
    }

    @ViewBuilder private var hilfen: some View {
        if blatt.tipp {
            Text(a.tipp).id(Ort.tipp).accessibilityFocused($fokus, equals: .tipp)
                .accessibilityIdentifier("labor-hinweis")
        } else if beleg == nil {
            Button("Einen Tipp holen") { senden(.tipp) }.accessibilityIdentifier("labor-tipp")
        }
        if blatt.beispiel {
            Text(a.beispiel).id(Ort.beispiel).accessibilityFocused($fokus, equals: .beispiel)
                .accessibilityIdentifier("labor-loesung")
        } else if beleg == nil {
            Button("Beispiel zum Vergleichen") { senden(.beispiel) }.accessibilityIdentifier("labor-beispiel")
        }
    }

    @ViewBuilder private var antworten: some View {
        ForEach(blatt.auswahl.indices, id: \.self) { i in
            Button { wahl = i } label: {
                Label(blatt.auswahl[i], systemImage: wahl == i ? "checkmark.circle.fill" : "circle")
                    .frame(minHeight: 44)
            }
            .accessibilityAddTraits(wahl == i ? .isSelected : [])
            .accessibilityIdentifier("labor-wahl-\(i)")
        }
        Button("Antwort bestätigen") {
            if let wahl { senden(.bestätigen(wahl)) }
        }.disabled(wahl == nil).buttonStyle(.borderedProminent).accessibilityIdentifier("labor-pruefen")
        Text("Nur die Wahl wird geprüft. Du kannst deinen Versuch und deine Skizze mit einer vertrauten Person besprechen.")
            .font(.callout)
    }

    @ViewBuilder private func auswertung(_ b: Laborjournal.Beleg, _ proxy: ScrollViewProxy) -> some View {
        Label(b.ergebnis, systemImage: b.passt ? "checkmark.circle" : "magnifyingglass")
            .font(.title3.bold()).id(Ort.antwort).accessibilityFocused($fokus, equals: .antwort)
            .accessibilityIdentifier("labor-ergebnis")
        Text(b.grund).accessibilityIdentifier("labor-grund")
        if !blatt.beispiel {
            Text("Beispiel zum Auftrag").font(.headline)
            Text(a.beispiel)
        }
        Text("Probiere es noch einmal anders").font(.headline)
        Text(a.wechsel)
        Button("Zurück zum Ausprobieren") { zeigen(Probegerät(a.code) == nil ? .auftrag : .modell, proxy) }
        if vergleich {
            Text(a.pruefen).id(Ort.vergleich).accessibilityFocused($fokus, equals: .vergleich)
                .accessibilityIdentifier("labor-kontrolle")
        } else {
            Button("Selbst vergleichen") { vergleich = true }.accessibilityIdentifier("labor-vergleich")
        }
        Button("Zur Übung mit derselben Frage", action: wiederholen).accessibilityIdentifier("labor-wiederholen")
        Text("Die Frage ist schon bekannt. Dein Übungsgerät und deine Skizze werden beim Wechsel zurückgesetzt.")
            .font(.callout)
    }
}

@MainActor
private struct Übungsgerät: View {
    @State private var modell: Probegerät
    @Environment(\.dynamicTypeSize) private var schrift
    let rücksprung: Int
    @AccessibilityFocusState private var anzeigeAktiv: Bool
    private let hilfetext = "Der Filter zeigt nur Karten der gewählten Gruppe. Mit «Alle» siehst du die ganze Sammlung. Wechsle zurück, um zu prüfen, was der Filter ausblendet."

    init(start: Probegerät, rücksprung: Int) {
        _modell = State(initialValue: start)
        self.rücksprung = rücksprung
    }

    private func bedienen(_ taste: Probegerät.Taste) {
        guard modell.tippe(taste) else { return }
        let text = taste == .hilfe ? (modell.hilfe ? hilfetext : "Hilfe geschlossen") : modell.anzeige
        AccessibilityNotification.Announcement(text).post()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label(modell.code == "MI.2.3.g" ? "Kartenliste" : "Übungsgerät", systemImage: "ipad")
                .font(.headline).accessibilityAddTraits(.isHeader)
            if modell.code == "MI.2.3.b" {
                Text("Hier sind nur Spielausweise erlaubt. Es gibt kein echtes Konto.")
                Label("Fuchs · Mond, Baum", systemImage: "moon.stars")
                Label("Hase · Baum, Mond", systemImage: "hare")
            }
            Text(verbatim: modell.anzeige)
                .font(.title3.bold())
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityLabel(Text(verbatim: modell.anzeige))
                .accessibilityIdentifier("labor-anzeige")
                .accessibilityFocused($anzeigeAktiv)
                .onChange(of: rücksprung) { anzeigeAktiv = true }
            let spalten = [GridItem(.adaptive(minimum: schrift.isAccessibilitySize ? 270 : 145))]
            LazyVGrid(columns: spalten, alignment: .leading, spacing: 10) {
                ForEach(modell.tasten, id: \.self) { taste in
                    Button { bedienen(taste) } label: {
                        Text(taste.rawValue).frame(maxWidth: .infinity, minHeight: 44)
                            .contentShape(Rectangle())
                    }
                    .accessibilityAddTraits(taste == modell.filter ? .isSelected : [])
                    .accessibilityValue(Text(taste == .hilfe ? (modell.hilfe ? "Geöffnet" : "Geschlossen") : ""))
                    .accessibilityIdentifier("labor-taste-" + taste.rawValue)
                }
            }
            // Die Filtertasten behalten beim Öffnen der Hilfe ihren Platz.
            if modell.hilfe {
                Text(hilfetext)
                    .accessibilityIdentifier("labor-filterhilfe")
            }
            // Das erste und jedes weitere Zeichen dürfen die bedienten
            // Stempeltasten nicht nach unten schieben.
            if modell.programm == .stempel && !modell.menü {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 40))]) {
                    ForEach(modell.stempel.indices, id: \.self) { i in
                        Image(systemName: modell.stempel[i] == .stern ? "star.fill" : "circle")
                            .font(.title).foregroundStyle(.indigo)
                    }
                }.accessibilityHidden(true)
            }
            Text("«Neu» setzt nur dieses Modell zurück.").font(.footnote)
        }
        .padding(16)
        .background(.background, in: RoundedRectangle(cornerRadius: 18))
    }
}
