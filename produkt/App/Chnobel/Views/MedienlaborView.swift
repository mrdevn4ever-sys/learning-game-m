import SwiftUI
import TaskEngine

@MainActor
struct MedienlaborView: View {
    let heft: Lernreise
    let beschäftigt: Bool
    let verfügbar: Bool
    var startblatt: (kanton: Reisekanton, id: String, nummer: Int)? = nil
    var startfolge: Medienmappe.Kennung? = nil
    @State private var karte: Medienmappe.Kennung?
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
                } else if let karte {
                    kartenblatt(karte)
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
                if seite != nil || karte != nil {
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Alle Aufträge") {
                            seite = nil
                            karte = nil
                        }.accessibilityIdentifier("labor-liste")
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
        if let id = startfolge, verfügbar, id.kanton == heft.kanton, let a = Medienfolge.finden(id.code),
           heft.stufe == a.klasse, heft.medienmappe.letztes(id.kanton, id.code)?.id == id {
            karte = id
            return
        }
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
            if auswahl.isEmpty && Medienfolge.angebot(heft.kanton, heft.stufe).isEmpty {
                Text("Hier ist gerade kein Auftrag verfügbar.")
            }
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
            kartenauswahl
        }
    }

    @ViewBuilder private func kartenblatt(_ id: Medienmappe.Kennung) -> some View {
        if let a = Medienfolge.finden(id.code), heft.kanton == id.kanton, heft.stufe == a.klasse,
           let b = heft.medienmappe.letztes(id.kanton, id.code), b.id == id {
            Medienkartenblatt(a: a, b: b, senden: { zug in
                guard verfügbar, !beschäftigt, phase == .active, karte == id else { return }
                senden(.medienfolgeV1(id, zug))
            }, neu: { neu(a) }).id(id)
        } else if beschäftigt { ProgressView("Karten laden …") }
        else { Text("Die Karten sind nicht verfügbar. Öffne die Übersicht erneut.") }
    }

    private func neu(_ a: Medienfolge) {
        guard verfügbar, !beschäftigt, phase == .active, heft.stufe == a.klasse,
              heft.medienmappe.letztes(heft.kanton, a.code)?.fertig != false else { return }
        let id = heft.medienmappe.nächste(heft.kanton, a.code)
        karte = id
        senden(.medienfolgeV1(id, .start))
    }

    private var kartenauswahl: some View {
        Section("Karten zuordnen") {
            Text("Lege drei Karten passend hin. Das Heft merkt sich die Plätze, Hilfen, die Vorleseanfrage vor der Lösung und deine Versuche. Am Schluss kannst du selbst etwas ausprobieren.")
            ForEach(Medienfolge.angebot(heft.kanton, heft.stufe)) { a in
                let b = heft.medienmappe.letztes(heft.kanton, a.code)
                Button {
                    if let b { karte = b.id } else { neu(a) }
                } label: {
                    VStack(alignment: .leading, spacing: 7) {
                        Label(a.titel, systemImage: "rectangle.stack").font(.headline)
                        Text(a.auftrag).foregroundStyle(.primary)
                        if let b {
                            if b.fertig {
                                Text("Vergleich öffnen")
                                Kartentermin(mappe: heft.medienmappe, id: b.id)
                            } else { Text("Fortsetzen · " + b.nächsterSchritt) }
                        }
                    }.frame(minHeight: 44)
                }
                .accessibilityIdentifier("folge-" + a.code)
                if b?.fertig == true {
                    Button("Neu üben · " + a.titel) { neu(a) }
                        .accessibilityIdentifier("folge-neu-" + a.code)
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

@MainActor
private struct Kartentermin: View {
    let mappe: Medienmappe
    let id: Medienmappe.Kennung

    var body: some View {
        TimelineView(.periodic(from: .now, by: 60)) { zeit in
            let jetzt = Int64(zeit.date.timeIntervalSince1970)
            if let t = mappe.termin(id, jetzt: jetzt) {
                Text(t <= jetzt ? "Bereit zum Wiederholen" :
                    "Wieder ab " + Date(timeIntervalSince1970: TimeInterval(t)).formatted(date: .abbreviated, time: .shortened))
            } else {
                Text("Termin offen. Du kannst üben.")
            }
        }
    }
}

@MainActor
private struct Medienkartenblatt: View {
    let a: Medienfolge
    let b: Medienmappe.Blatt
    let senden: (Medienmappe.Zug) -> Void
    let neu: () -> Void

    private typealias Ort = Medienmappe.Blatt.Ort
    @AccessibilityFocusState private var fokus: Ort?
    @Environment(\.scenePhase) private var phase

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text(a.titel).font(.title.bold()).accessibilityAddTraits(.isHeader)
                        .id(Ort.titel).accessibilityFocused($fokus, equals: .titel)
                    Text(a.szene).font(.title3).lineSpacing(3)
                    Text(a.auftrag).font(.headline)
                    Zielton(text: a.lesetext(b) ?? "", fach: .informatik, freigegeben: b.vergleich || b.ton,
                            kennung: "folge-ton", bezeichnung: "Offene Karten und Texte") { senden(.hören) }
                    if b.einstieg != .titel {
                        Button(b.vergleich ? "Zum Vergleich und zur Änderung" : "Zur aktuellen Stelle") {
                            zeigen(b.einstieg, proxy)
                        }.accessibilityIdentifier("folge-zur-stelle")
                    }
                    hilfe
                    belegung
                    if b.vergleich {
                        lösung
                    } else {
                        wählen
                    }
                    Button("Zum Auftrag und zum Vorlesen") { zeigen(.titel, proxy) }
                        .accessibilityIdentifier("folge-zum-auftrag")
                }
                .buttonStyle(.bordered)
                .controlSize(.large)
                .frame(maxWidth: 680, alignment: .leading)
                .padding(20).frame(maxWidth: .infinity)
            }
            .background(Color(uiColor: .systemGroupedBackground))
            .onChange(of: b, initial: true) { alt, neu in
                if neu.fertig && !alt.fertig { zeigen(.ende, proxy) }
                else if neu.beispiel != alt.beispiel { zeigen(.beispiel, proxy) }
                else if neu.übertragen != alt.übertragen { zeigen(.wechsel, proxy) }
                else if neu.vergleich != alt.vergleich || neu.versuche != alt.versuche { zeigen(.meldung, proxy) }
                else if neu.hilfen != alt.hilfen { zeigen(neu.hilfen == 2 ? .schritt : .hilfe, proxy) }
                else if neu.karten != alt.karten { zeigen(neu.frei == nil ? .prüfen : .platz, proxy) }
                else if neu == alt { zeigen(neu.einstieg, proxy) }
            }
        }
    }

    private func zeigen(_ ort: Ort, _ proxy: ScrollViewProxy) {
        Task { @MainActor in
            await Task.yield()
            guard phase == .active else { return }
            proxy.scrollTo(ort, anchor: .top)
            fokus = ort
        }
    }

    @ViewBuilder private var hilfe: some View {
        if b.hilfen >= 1 {
            Text(a.tipp).padding(12).background(.yellow.opacity(0.14), in: RoundedRectangle(cornerRadius: 12))
                .id(Ort.hilfe).accessibilityFocused($fokus, equals: .hilfe)
        }
        if b.hilfen >= 2 {
            Text(a.schritt).id(Ort.schritt).accessibilityFocused($fokus, equals: .schritt)
                .accessibilityIdentifier("folge-teilschritt")
        }
        if !b.vergleich && b.hilfen < 2 {
            Button(b.hilfen == 0 ? "Gib mir einen Tipp" : "Anders darstellen") { senden(.hilfe(b.hilfen + 1)) }
                .accessibilityIdentifier("folge-hilfe")
        }
    }

    private var belegung: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(b.vergleich ? "Deine Karten" : "Drei Plätze · eine Karte bleibt übrig").font(.headline)
            ForEach(a.plätze.indices, id: \.self) { p in
                VStack(alignment: .leading, spacing: 6) {
                    Text("\(p + 1) · " + a.plätze[p]).font(.headline)
                    if let k = b.karten[p] {
                        let name = a.anzeige(k, nr: b.id.nr)
                        Text(name)
                        if !b.vergleich {
                            Button("Karte zurücklegen") { senden(.entfernen(p, k)) }
                                .accessibilityLabel(Text(a.plätze[p] + " · " + name + " · Karte zurücklegen"))
                                .accessibilityIdentifier("folge-zurueck-\(p)")
                        }
                    } else { Text("Frei") }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(12)
                .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 12))
            }
            if let m = b.meldung {
                Text(m).font(.headline).id(Ort.meldung).accessibilityFocused($fokus, equals: .meldung)
                    .accessibilityIdentifier("folge-meldung")
            }
        }
    }

    @ViewBuilder private var wählen: some View {
        if let p = b.frei {
            Text("Was gehört zu «" + a.plätze[p] + "»?").font(.headline)
                .id(Ort.platz).accessibilityFocused($fokus, equals: .platz)
            ForEach(0..<4, id: \.self) { k in
                if !b.karten.contains(k) {
                    Button { senden(.legen(p, k)) } label: {
                        VStack(alignment: .leading, spacing: 6) {
                            Text(a.anzeige(k, nr: b.id.nr))
                                .fixedSize(horizontal: false, vertical: true)
                            if a.code == "MI.2.1.b" {
                                let n = ["Ein Punkt": 1, "Zwei Punkte": 2, "Drei Punkte": 3, "Vier Punkte": 4]
                                HStack(spacing: 6) {
                                    ForEach(0..<(n[a.anzeige(k, nr: b.id.nr)] ?? 0), id: \.self) { _ in
                                        Circle().frame(width: 12, height: 12)
                                    }
                                }.accessibilityHidden(true)
                            }
                        }.frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                    }.accessibilityIdentifier("folge-karte-\(k)")
                }
            }
        } else {
            Text(b.nächsterSchritt).font(.headline).id(Ort.prüfen).accessibilityFocused($fokus, equals: .prüfen)
            Button(b.versuche.isEmpty ? "Zuordnung prüfen" : "Neue Zuordnung prüfen") {
                senden(.prüfen(b.versuche.count + 1))
            }.disabled(!b.prüfbar).buttonStyle(.borderedProminent).accessibilityIdentifier("folge-pruefen")
        }
        Button("Ohne weitere Prüfung zur Lösung") { senden(.zeigen) }.accessibilityIdentifier("folge-zeigen")
    }

    @ViewBuilder private var lösung: some View {
        Text("So passt es").font(.title2.bold()).accessibilityAddTraits(.isHeader)
        ForEach(a.zuordnung, id: \.self) { zeile in Text(zeile) }
        Text(a.grund).accessibilityIdentifier("folge-grund")
        if b.übertragen {
            Text(a.wechsel).font(.headline).id(Ort.wechsel).accessibilityFocused($fokus, equals: .wechsel)
                .accessibilityIdentifier("folge-wechsel")
            if b.beispiel {
                Text(a.beispiel).id(Ort.beispiel).accessibilityFocused($fokus, equals: .beispiel)
                    .accessibilityIdentifier("folge-beispiel")
            } else if !b.fertig {
                Button("Eine Möglichkeit ansehen") { senden(.beispiel) }.accessibilityIdentifier("folge-idee")
            }
            Text("Deine eigene Arbeit bleibt bei dir. Das Heft merkt sich deine Angabe und prüft nur die Karten.")
            if let wert = b.angabe {
                Text("Deine Angabe · " + wert.text).id(Ort.ende).accessibilityFocused($fokus, equals: .ende)
                    .accessibilityIdentifier("folge-ende")
                Button("Noch einmal mit gemischten Karten", action: neu).accessibilityIdentifier("folge-neu")
            } else {
                ForEach(Medienmappe.Angabe.allCases, id: \.rawValue) { wert in
                    Button(wert.text) { senden(.abschliessen(wert)) }
                        .accessibilityIdentifier("folge-angabe-" + wert.rawValue)
                }
            }
        } else {
            Button("Selber ausprobieren") { senden(.wechseln) }
                .buttonStyle(.borderedProminent).accessibilityIdentifier("folge-weiter")
        }
    }
}
