import SwiftUI
import TaskEngine

@MainActor
struct ForscherView: View {
    @State private var runde: Forscherrunde
    @State private var vorlesen = Vorleseauftrag()
    @State private var stimme: String?
    @State private var gesucht = false
    @State private var wissenskarte = false
    private struct Beleg: Identifiable {
        let id = UUID()
        let wert: Forscherprobe
    }
    @State private var beleg: Beleg?
    @State private var papier: Papierauftrag?
    @State private var tonFehlt = false
    @AccessibilityFocusState private var fokus: Ziel?
    @Environment(\.scenePhase) private var phase
    private enum Ziel: Hashable { case oben, hinweis, erklaerung }
    private var fall: Forscherfall { runde.fall }

    private let blatt: Forscherjournal.Blatt?
    private let journal: Forscherjournal?
    private let senden: ((Forscherjournal.Zug) -> Void)?
    private let erneut: (() -> Void)?

    init(_ fall: Forscherfall) {
        _runde = State(initialValue: Forscherrunde(fall))
        blatt = nil
        journal = nil
        senden = nil
        erneut = nil
    }

    init(blatt: Forscherjournal.Blatt, journal: Forscherjournal, senden: @escaping (Forscherjournal.Zug) -> Void,
         erneut: @escaping () -> Void) {
        self.blatt = blatt
        self.journal = journal
        self.senden = senden
        self.erneut = erneut
        _runde = State(initialValue: blatt.runde)
    }

    private func übernehmen(_ b: Forscherjournal.Blatt, _ scroll: ScrollViewProxy) {
        let alt = runde
        runde = b.runde
        if alt.schritt == .beobachten && runde.schritt == .beobachten {
            // Nur in der sichtbaren Ansicht behalten. Die noch nicht
            // verglichene Wahl ist kein gespeicherter erster Vergleich.
            if let i = alt.idee { runde.deuten(i) }
            if let g = alt.grund { runde.begründen(g) }
        }
        if runde.schritt != alt.schritt { zeigen(.oben, scroll) }
        else if runde.hilfen > alt.hilfen { zeigen(.hinweis, scroll) }
        else { zeigen(.erklaerung, scroll) }
    }

    private func ausführen(_ zug: Forscherjournal.Zug, _ scroll: ScrollViewProxy) {
        guard phase == .active else { return }
        vorlesen.stoppe()
        if let senden {
            senden(zug)
            return
        }
        // Die frei zugänglichen Beispiele im Lernmaterial bleiben flüchtig.
        switch zug {
        case .aufdecken: runde.aufdecken()
        case .hilfe:
            runde.helfen()
            zeigen(.hinweis, scroll)
            return
        case .erklärung, .folgehilfe:
            runde.erklären()
            zeigen(.erklaerung, scroll)
            return
        case .vergleichen: runde.vergleichen()
        case .überdenken: runde.überdenken()
        case .weiter: runde.weiter()
        case .übertragen(let i): runde.übertragen(i)
        }
        zeigen(.oben, scroll)
    }

    private var schritt: String {
        switch runde.schritt {
        case .vermuten: "1 von 5 · Vermuten"
        case .beobachten: "2 von 5 · Aufdecken"
        case .vergleichen: "3 von 5 · Vergleichen"
        case .übertragen: "4 von 5 · Ein neuer Fall"
        case .rückblick: "5 von 5 · Zurückschauen"
        }
    }

    var body: some View {
        ScrollViewReader { scroll in
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text(schritt).font(.headline).foregroundStyle(.secondary)
                        .accessibilityAddTraits(.isHeader)
                        .accessibilityFocused($fokus, equals: .oben).id(Ziel.oben)
                    if blatt != nil {
                        Text("Forscherfälle · Im Heft ab dem Aufdecken").font(.callout)
                        Text(fall.ziel).font(.headline)
                    } else {
                        Text("Übung ohne Eintrag im Heft").font(.callout)
                    }
                    if gesucht && stimme == nil {
                        Text("Keine passende Stimme gefunden. Du kannst mit jemandem zusammen lesen.").font(.callout)
                    } else if tonFehlt { Tonhinweis() }
                    switch runde.schritt {
                    case .vermuten: vermuten(scroll)
                    case .beobachten: beobachten(scroll)
                    case .vergleichen: vergleichen(scroll)
                    case .übertragen: neuerFall(scroll)
                    case .rückblick: rückblick(scroll)
                    }
                }
                .font(.title3).frame(maxWidth: 660, alignment: .leading)
                .padding(20).frame(maxWidth: .infinity)
            }
            .onChange(of: blatt?.schritte) {
                if let blatt { übernehmen(blatt, scroll) }
            }
        }
        .background(Color(uiColor: .systemGroupedBackground))
        .sheet(item: $papier) { blatt in PapierblattView(blatt) }
        .sheet(item: $beleg) { eintrag in
            ForscherprobeView(probe: eintrag.wert, mitHeft: blatt != nil)
        }
        .navigationTitle(fall.titel)
        .navigationBarTitleDisplayMode(.inline)
        .task {
            let id = await vorlesen.stimme(für: ["de-CH", "de-DE"])
            guard !Task.isCancelled else { return }
            stimme = id
            gesucht = true
        }
        .onDisappear { vorlesen.stoppe() }
        .onChange(of: phase) { if phase != .active { vorlesen.stoppe() } }
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button { vorlesen.stoppe() } label: { Label("Ton stoppen", systemImage: "stop.circle") }
            }
        }
    }

    @ViewBuilder private func arbeitsweise(_ a: Forscherjournal.Auftrag) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("Probiere es diesmal so", systemImage: "lightbulb")
                .font(.headline).accessibilityAddTraits(.isHeader)
            Text(a.text).accessibilityIdentifier("forschen-auftrag")
            ton("Auftrag hören", a.text)
        }.padding(14).frame(maxWidth: .infinity, alignment: .leading)
            .background(.teal.opacity(0.12), in: RoundedRectangle(cornerRadius: 16))
    }

    @ViewBuilder private func vermuten(_ scroll: ScrollViewProxy) -> some View {
        if let a = blatt?.auftrag { arbeitsweise(a) }
        if fall.vorgriff { Text("Zum Schnuppern · Das kommt auch in einer höheren Klasse vor.").font(.callout) }
        karte("Was denkst du?", fall.vorwissen + "\n\n" + fall.einstieg + " " + fall.frage)
        Text("Du darfst raten oder gleich aufdecken. Hier gibt es kein Richtig oder Falsch.").font(.headline)
        wahl(fall.vermutungen, runde.vermutung, "vermuten") { i in
            runde.vermuten(runde.vermutung == i ? nil : i)
        }
        Button("Aufdecken") { ausführen(.aufdecken(runde.vermutung), scroll) }
            .buttonStyle(.borderedProminent).controlSize(.large).accessibilityIdentifier("forschen-aufdecken")
    }

    @ViewBuilder private func beobachten(_ scroll: ScrollViewProxy) -> some View {
        karte("Die neue Spur", fall.einstieg + "\n\n" + fall.beobachtung + "\n\n" + fall.frage)
        if let a = blatt?.auftrag, a != .übertragen, runde.letzter == nil { arbeitsweise(a) }
        if let letzter = runde.letzter { Text(letzter.abgleich.text).font(.headline) }
        if let i = runde.vermutung {
            Text("Zuerst vermutet · " + fall.vermutungen[i]).font(.callout)
        }
        if runde.hilfen < 2 {
            Button(runde.hilfen == 0 ? "Gib mir einen Tipp" : "Zeig mir einen anderen Weg") {
                ausführen(.hilfe(runde.hilfen + 1), scroll)
            }.frame(minHeight: 44).accessibilityIdentifier("forschen-hilfe")
        }
        if runde.hilfen > 0 {
            karte("Tipp", fall.hilfe + (runde.hilfen > 1 ? "\n\n" + fall.darstellung : ""))
                .id(Ziel.hinweis).accessibilityFocused($fokus, equals: .hinweis)
        }
        erklärung(scroll)
        Text("Welche Idee passt jetzt am besten?").font(.headline)
        wahl(fall.vermutungen, runde.idee, "deuten") { runde.deuten($0) }
        Text("Welcher Grund spricht am stärksten dafür?").font(.headline)
        wahl(fall.gruende, runde.grund, "begruenden") { runde.begründen($0) }
        Button("Idee und Grund vergleichen") {
            if let i = runde.idee, let g = runde.grund { ausführen(.vergleichen(i, g), scroll) }
        }
            .buttonStyle(.borderedProminent).controlSize(.large)
            .disabled(runde.idee == nil || runde.grund == nil)
            .accessibilityIdentifier("forschen-vergleichen")
    }

    @ViewBuilder private func vergleichen(_ scroll: ScrollViewProxy) -> some View {
        if let wert = runde.letzter {
            Text(wert.abgleich.text).font(.title2.bold()).accessibilityIdentifier("forschen-rueckmeldung")
            karte("Deine Wahl", fall.vermutungen[wert.idee] + "\n" + fall.gruende[wert.grund],
                  zusätzlich: wert.abgleich.text + " " + wert.hilfetext)
            if !wert.nachRückmeldung { Text(wert.spur.text).accessibilityIdentifier("forschen-spur") }
            else { Text("Dies war ein weiterer Vergleich nach einer Rückmeldung.") }
            Text(wert.hilfetext).accessibilityIdentifier("forschen-hilfen")
            if wert.abgleich != .beides {
                Button("Mit Hilfe noch einmal überlegen") {
                    ausführen(.überdenken, scroll)
                }.buttonStyle(.borderedProminent).controlSize(.large).accessibilityIdentifier("forschen-nochmal")
            }
            erklärung(scroll)
            Button("Einen neuen Fall lösen") { ausführen(.weiter, scroll) }
                .buttonStyle(.borderedProminent).controlSize(.large).accessibilityIdentifier("forschen-weiter")
        }
    }

    @ViewBuilder private func erklärung(_ scroll: ScrollViewProxy) -> some View {
        if runde.erklärt || runde.letzter?.abgleich == .beides {
            karte("So passt es zusammen", fall.erklaerung)
                .id(Ziel.erklaerung).accessibilityFocused($fokus, equals: .erklaerung)
        } else {
            Button("Lösung und Erklärung anschauen") {
                ausführen(.erklärung, scroll)
            }.frame(minHeight: 44).accessibilityIdentifier("forschen-loesung")
        }
    }

    @ViewBuilder private func neuerFall(_ scroll: ScrollViewProxy) -> some View {
        karte("Was passt hier?", fall.folgefrage)
        if blatt?.auftrag == .übertragen { arbeitsweise(.übertragen) }
        Text("Wähle eine Antwort. Danach siehst du die Erklärung.").font(.headline)
        wahl(fall.folgeideen, nil, "folgen") { i in
            ausführen(.übertragen(i), scroll)
        }
        if runde.folgeErklärt {
            karte("So kannst du es herausfinden", fall.folgegrund)
                .id(Ziel.erklaerung).accessibilityFocused($fokus, equals: .erklaerung)
        } else {
            Button("Erst die Erklärung anschauen") {
                ausführen(.folgehilfe, scroll)
            }.frame(minHeight: 44).accessibilityIdentifier("forschen-folgehilfe")
        }
    }

    @ViewBuilder private func rückblick(_ scroll: ScrollViewProxy) -> some View {
        if let i = runde.folge, let vorher = runde.erster {
            let passt = i == fall.folgeindex
            Text(passt ? "Deine Wahl passt zur neuen Geschichte." : "Schau noch einmal, was sich in der Geschichte geändert hat.")
                .font(.title2.bold())
            Text("Deine Wahl · " + fall.folgeideen[i])
            if !passt { Text("Passend ist · " + fall.folgeideen[fall.folgeindex]) }
            Text(fall.folgegrund).accessibilityIdentifier("forschen-folgegrund")
            if runde.folgeErklärt { Text("Du hast vorher die Erklärung geöffnet.") }
            ton("Erklärung hören", "Deine Wahl. " + fall.folgeideen[i] + ". "
                + (passt ? "Das passt. " : "Passend ist. " + fall.folgeideen[fall.folgeindex] + ". ")
                + (runde.folgeErklärt ? "Die Erklärung war vorher offen. " : "") + fall.folgegrund)
            Button {
                guard phase == .active, beleg == nil, let übung = Forscherprobe(runde, vertauscht: .random()) else { return }
                vorlesen.stoppe()
                beleg = Beleg(wert: übung)
            } label: {
                Label("Zwei Hinweise vergleichen", systemImage: "magnifyingglass").frame(minHeight: 44)
            }
            .buttonStyle(.borderedProminent).accessibilityIdentifier("forschen-belege")
            if let blatt = Papierauftrag(fall) {
                Button {
                    guard phase == .active, papier == nil, beleg == nil else { return }
                    vorlesen.stoppe()
                    papier = blatt
                } label: {
                    Label("Papierauftrag · " + blatt.titel, systemImage: "pencil.and.outline")
                        .multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
                        .frame(minHeight: 44)
                }.buttonStyle(.bordered).accessibilityIdentifier("forschen-papier")
            }
            karte("Dein erster Vergleich", vorher.spur.text + " " + vorher.abgleich.text
                  + " " + vorher.hilfetext).accessibilityIdentifier("forschen-erster")
            karte("Das war die erste Spur", fall.erklaerung)
            if let blatt {
                karte("Zum Weiterdenken", blatt.vertiefung)
                    .accessibilityIdentifier("forschen-denkfrage")
                TimelineView(.periodic(from: .now, by: 60)) { zeit in
                    let jetzt = Int64(zeit.date.timeIntervalSince1970)
                    let plan = journal?.termin(blatt.id.ort, blatt.id.fallID, jetzt: jetzt)
                    Text(plan?.hinweis(jetzt: jetzt) ?? "Die Zeit ist unklar. Du kannst weiter üben.")
                        .font(.headline).accessibilityIdentifier("forschen-abstand")
                    if let t = plan, t.ab > jetzt {
                        Text("Wieder ab " + Date(timeIntervalSince1970: TimeInterval(t.ab))
                            .formatted(date: .abbreviated, time: .shortened))
                            .font(.callout).accessibilityIdentifier("forschen-termin")
                    }
                }
                Text("Dein erster Vergleich bleibt im Heft. Die Spur stammt aus der Geschichte. Wie du selbst erklärst, besprecht ihr miteinander.")
                if fall.id.hasPrefix("spur-"), let s = Lernstation.finden(fall.code) {
                    Button(wissenskarte ? "Wissenskarte schliessen" : "Wissenskarte öffnen") {
                        vorlesen.stoppe()
                        wissenskarte.toggle()
                    }
                    .frame(minHeight: 44).accessibilityIdentifier("forschen-wissen")
                    if wissenskarte {
                        karte(s.begriff ?? s.titel, s.wissen)
                        if let befund = s.befund { karte(s.titel, befund) }
                        karte("Wie weit reicht das Beispiel?", s.grenze)
                        Text("Verbinde die Karte mit deiner Geschichte. Was ist ähnlich, was ist anders?")
                            .font(.headline).accessibilityIdentifier("forschen-verbinden")
                    }
                    karte("Mach es selbst", s.wechsel)
                    DisclosureGroup("Ein Beispiel dazu anschauen") {
                        karte("Zum Vergleichen", s.pruefen)
                    }
                    Text("Aus der Lernstation «" + s.titel + "» · " + s.code)
                        .font(.callout).accessibilityIdentifier("forschen-quelle")
                    Text("Die eigene Aufgabe wird nicht bewertet oder gespeichert.").font(.footnote)
                }
            } else {
                Text("Erkläre mit deinen Worten, woran du es erkannt hast. Diese Runde bleibt auf dieser Seite.")
            }
            Button("Noch einmal forschen") {
                vorlesen.stoppe()
                if let erneut { erneut() }
                else {
                    runde = Forscherrunde(fall)
                    zeigen(.oben, scroll)
                }
            }.buttonStyle(.borderedProminent).controlSize(.large).accessibilityIdentifier("forschen-neu")
        }
    }

    @ViewBuilder private func wahl(_ liste: [String], _ gewählt: Int?, _ id: String,
                                   aktion: @escaping (Int) -> Void) -> some View {
        ton("Alle drei Möglichkeiten hören", liste.enumerated().map { "Nummer \($0.offset + 1). \($0.element)" }.joined(separator: ". "))
        ForEach(liste.indices, id: \.self) { i in
            Button {
                vorlesen.stoppe()
                aktion(i)
            } label: {
                Label("\(i + 1). " + liste[i], systemImage: gewählt == i ? "checkmark.circle.fill" : "circle")
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
            }
            .buttonStyle(.bordered).accessibilityAddTraits(gewählt == i ? .isSelected : [])
            .accessibilityIdentifier("\(id)-\(i)")
        }
    }

    private func karte(_ titel: String, _ text: String, zusätzlich: String = "") -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(titel).font(.title2.bold()).accessibilityAddTraits(.isHeader)
            Text(text).lineSpacing(5)
            ton("Vorlesen", zusätzlich + " " + titel + ". " + text)
        }
        .padding(16).frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 18))
    }

    @ViewBuilder private func ton(_ titel: String, _ text: String) -> some View {
        if let stimme {
            Button {
                guard phase == .active else { return }
                tonFehlt = false
                vorlesen.sprich(text, stimmenID: stimme) { tonFehlt = true }
            } label: { Label(titel, systemImage: "speaker.wave.2").font(.body).frame(minHeight: 44) }
        }
    }

    private func zeigen(_ ziel: Ziel, _ scroll: ScrollViewProxy) {
        vorlesen.stoppe()
        Task { @MainActor in
            await Task.yield()
            guard phase == .active else { return }
            scroll.scrollTo(ziel, anchor: .top)
            fokus = ziel
        }
    }
}

@MainActor
struct Forscherliste: View {
    let heft: Lernreise
    let beschäftigt: Bool
    let verfügbar: Bool
    let senden: (Lernreise.Aktion) -> Void
    @State private var auswahl: Forscherjournal.Kennung?
    @State private var fach: Reisefach?
    @State private var suche = ""
    @State private var fällige = false
    @State private var papierliste = false
    @State private var papier: Papierauftrag?
    @Environment(\.dismiss) private var schliessen
    @Environment(\.scenePhase) private var phase

    init(heft: Lernreise, beschäftigt: Bool, verfügbar: Bool,
         start: Forscherjournal.Kennung? = nil, fach: Reisefach? = nil,
         senden: @escaping (Lernreise.Aktion) -> Void) {
        self.heft = heft
        self.beschäftigt = beschäftigt
        self.verfügbar = verfügbar
        self.senden = senden
        _auswahl = State(initialValue: start)
        _fach = State(initialValue: fach)
    }

    private var ort: Reisekanton { heft.kanton }
    private var journal: Forscherjournal { heft.forschen }

    var body: some View {
        NavigationStack {
            Group {
                if let id = auswahl, id.ort == ort, let b = journal.blatt(id), b.runde.fall.klasse == heft.stufe {
                    ForscherView(blatt: b, journal: journal, senden: { zug in
                        guard phase == .active, !beschäftigt, verfügbar else { return }
                        senden(.forschenV1(id, b.schritte + 1, zug))
                    }, erneut: { auswahl = journal.einstieg(ort, id.fallID) })
                    .id(id)
                    .disabled(!verfügbar)
                } else {
                    TimelineView(.periodic(from: .now, by: 60)) { zeit in
                        liste(Int64(zeit.date.timeIntervalSince1970))
                    }.navigationTitle("Forscherfälle").navigationBarTitleDisplayMode(.inline)
                }
            }
            .safeAreaInset(edge: .bottom) {
                if !verfügbar {
                    Text("Der letzte Schritt ist nicht bestätigt. Öffne die Lernreise erneut und prüfe deinen Stand.")
                        .font(.callout.bold()).padding().background(.regularMaterial)
                } else if beschäftigt {
                    ProgressView("Sichern …").padding().background(.regularMaterial)
                }
            }
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button(auswahl == nil ? "Schliessen" : "Alle Fälle") {
                        if auswahl == nil { schliessen() } else { auswahl = nil }
                    }.accessibilityIdentifier("fall-liste")
                }
            }
        }
        .sheet(item: $papier) { z in PapierblattView(z) }
        .onChange(of: heft.stufe) { papier = nil }
        .onChange(of: ort) { papier = nil }
        .interactiveDismissDisabled(beschäftigt)
        .disabled(beschäftigt)
        .privacySensitive()
        .writingToolsBehavior(.disabled)
        .accessibilityHidden(phase != .active)
        .overlay { if phase != .active { Color(uiColor: .systemBackground).ignoresSafeArea() } }
    }

    private func liste(_ jetzt: Int64) -> some View {
        let alle = Forscherfall.forschungsfälle(klasse: heft.stufe, kanton: ort)
        let treffer = alle.filter { f in
            let passt = suche.isEmpty || [f.titel, f.code, f.rubrik, f.ziel]
                .contains { $0.localizedStandardContains(suche) }
            return (fach == nil || fach == f.fach) && passt
        }
        let (liste, hinweis) = journal.auswahl(treffer, ort, jetzt: jetzt, nurFällige: fällige)
        return List {
            Section {
                Text("\(ort.rawValue) · \(heft.stufe). Klasse").font(.headline)
                Toggle("Papieraufträge ohne Eintrag", isOn: $papierliste)
                    .accessibilityIdentifier("fall-papierliste")
                if papierliste {
                    Text("Erzähle, schreibe oder zeichne. Suche auch nach der Nummer auf deinem Blatt. Dein Heft und deine Termine bleiben gleich.")
                        .accessibilityIdentifier("fall-papierinfo")
                } else {
                    Text("Du darfst zuerst raten. Decke eine Spur auf und prüfe, welche Idee dazu passt. Im zweiten Fall ändert sich etwas.")
                    Text("Ab dem Aufdecken merkt sich dein Heft deine Wahl, Hilfen und Vergleiche. Offene Fälle stehen vor fälligen. Du kannst auch ohne Vermutung beginnen.").font(.callout)
                }
                Picker("Fach", selection: $fach) {
                    Text("Alle Fächer").tag(nil as Reisefach?)
                    ForEach([Reisefach.nmg, .deutsch, .informatik], id: \.self) { f in
                        Text(f.titel).tag(Optional(f))
                    }
                }.accessibilityIdentifier("fall-fach")
                TextField("Titel, Thema oder Code suchen", text: $suche)
                    .autocorrectionDisabled().textInputAutocapitalization(.never)
                    .accessibilityIdentifier("fall-suche")
                if !suche.isEmpty { Button("Suche leeren") { suche = "" } }
                if !papierliste {
                    Toggle("Fortsetzen und heute wiederholen", isOn: $fällige)
                        .accessibilityIdentifier("fall-faellig")
                }
            }
            if papierliste {
                papierzeilen
            } else {
                Section("\(liste.count) von \(alle.count) Fällen") {
                    if let hinweis { Text(hinweis).accessibilityIdentifier("fall-auswahl-hinweis") }
                    ForEach(journal.sortieren(liste, ort, jetzt: jetzt)) { f in
                        let stand = journal.stand(ort, f.id, jetzt: jetzt)
                        Button {
                            auswahl = journal.einstieg(ort, f.id)
                        } label: {
                            VStack(alignment: .leading, spacing: 6) {
                                Text(f.titel).font(.headline)
                                Text(f.rubrik + " · " + f.ziel).foregroundStyle(.primary)
                                Text(stand.titel + " · " + f.code).font(.callout.bold())
                                if stand == .offen, let b = journal.letzter(ort, f.id) {
                                    Text(b.hinweis).font(.callout)
                                }
                                if let t = journal.termin(ort, f.id, jetzt: jetzt), t.ab > jetzt {
                                    let zeit = t.ab
                                    Text("Wieder ab " + Date(timeIntervalSince1970: TimeInterval(zeit))
                                        .formatted(date: .abbreviated, time: .shortened)).font(.footnote)
                                }
                            }.frame(minHeight: 44, alignment: .leading).padding(.vertical, 4)
                        }.accessibilityIdentifier("fall-" + f.id)
                        .disabled(!verfügbar)
                    }
                }
            }
        }.scrollDismissesKeyboard(.interactively)
    }

    @ViewBuilder private var papierzeilen: some View {
        let aufträge = Papierauftrag.auswahl(ort, klasse: heft.stufe, fach: fach, suche: suche)
        Section("Papieraufträge · \(aufträge.count)") {
            if aufträge.isEmpty {
                Text("Kein Auftrag passt. Prüfe die Klasse, das Fach oder deinen Suchbegriff.")
            }
            ForEach(aufträge) { p in
                Button {
                    guard phase == .active, verfügbar, !beschäftigt else { return }
                    papier = p
                } label: {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(p.nummer + " · " + p.titel).font(.headline)
                        Text(p.geschichte + " · " + p.code).font(.callout).foregroundStyle(.primary)
                    }.frame(minHeight: 44, alignment: .leading)
                }.disabled(!verfügbar).accessibilityIdentifier("papier-fall-" + p.id)
            }
        }
    }
}

@MainActor
private struct ForscherprobeView: View {
    @State var probe: Forscherprobe
    let mitHeft: Bool
    @Environment(\.dismiss) private var schliessen
    @Environment(\.scenePhase) private var phase
    @AccessibilityFocusState private var fokus: String?

    var body: some View {
        NavigationStack {
            ScrollViewReader { scroll in
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        Text(probe.frage).font(.title2.bold()).accessibilityAddTraits(.isHeader)
                            .id("frage").accessibilityFocused($fokus, equals: "frage")
                            .accessibilityIdentifier("beleg-frage")
                        if !probe.tippOffen && !probe.geprüft {
                            Text(probe.auftrag).accessibilityIdentifier("beleg-auftrag")
                            ton(probe.frage + " " + probe.auftrag, "Frage", "frage")
                        } else {
                            ton(probe.frage, "Frage", "frage")
                        }
                        if let text = probe.hinweis {
                            ergebnis(text)
                        } else {
                            auswahl
                        }
                        Text(mitHeft ? "Nur zum Üben. Dein erster Vergleich und dein Plan bleiben gleich."
                                     : "Nur zum Üben. Diese Aufgabe bleibt ohne Eintrag im Heft.")
                            .font(.footnote).accessibilityIdentifier("beleg-heft")
                    }
                    .buttonStyle(.bordered).controlSize(.large).frame(maxWidth: 640, alignment: .leading)
                    .padding().frame(maxWidth: .infinity)
                }
                .onChange(of: probe) { alt, neu in
                    guard alt.geprüft != neu.geprüft || alt.tippOffen != neu.tippOffen else { return }
                    let ziel = neu.geprüft ? "antwort" : (alt.geprüft ? "frage" : "tipp")
                    scroll.scrollTo(ziel, anchor: .top)
                    fokus = ziel
                }
            }
            .navigationTitle("Hinweise vergleichen").navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Schliessen") { schliessen() }.accessibilityIdentifier("beleg-zu")
                }
            }
        }
        .privacySensitive()
        .accessibilityHidden(phase != .active)
        .overlay { if phase != .active { Color(uiColor: .systemBackground).ignoresSafeArea() } }
    }

    private func ton(_ text: String, _ titel: String, _ id: String) -> some View {
        Zielton(text: text, fach: .deutsch, freigegeben: phase == .active,
                kennung: "beleg-ton-" + id, bezeichnung: titel) {}
    }

    @ViewBuilder private var auswahl: some View {
        ForEach(probe.angebote.indices, id: \.self) { i in
            Button {
                if phase == .active { probe.wählen(i) }
            } label: {
                Label(probe.angebote[i], systemImage: i == probe.wahl ? "checkmark.circle.fill" : "circle")
                    .multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
            }
            .accessibilityLabel(Text(probe.angebote[i]))
            .accessibilityAddTraits(probe.wahl == i ? .isSelected : [])
            .accessibilityIdentifier("beleg-wahl-" + String(i))
        }
        ton("Eins. " + probe.angebote.joined(separator: " Zwei. "), "Beide Hinweise", "wahl")
        if let tipp = probe.tipp {
            Text(tipp).font(.headline).id("tipp").accessibilityFocused($fokus, equals: "tipp")
                .accessibilityIdentifier("beleg-tipp")
            ton(tipp, "Tipp", "tipp")
        } else {
            Button("Worauf achte ich?") { if phase == .active { probe.helfen() } }
                .accessibilityIdentifier("beleg-hilfe")
        }
        Button("Meine Wahl prüfen") { if phase == .active { probe.prüfen() } }
            .buttonStyle(.borderedProminent).disabled(probe.wahl == nil).accessibilityIdentifier("beleg-pruefen")
    }

    @ViewBuilder private func ergebnis(_ text: String) -> some View {
        if let i = probe.wahl {
            Text(text).font(.headline).accessibilityIdentifier("beleg-ergebnis")
                .id("antwort").accessibilityFocused($fokus, equals: "antwort")
            Text("Deine Wahl · " + probe.angebote[i])
            let beide = "Deine Wahl. " + probe.angebote[i] + " Der andere Hinweis. " + probe.angebote[1 - i]
            Text("Der andere Hinweis · " + probe.angebote[1 - i]).accessibilityIdentifier("beleg-anderer")
            ton(beide, "Beide Hinweise", "vergleich")
            ton(text, "Erklärung", "ergebnis")
            if probe.stimmt {
                let auftrag = "Erkläre in einem Satz, warum der andere Hinweis weniger hilft."
                Text(auftrag)
                ton(auftrag, "Auftrag", "begründen")
                Button("Zurück zum Fall") { schliessen() }.accessibilityIdentifier("beleg-fertig")
            } else {
                Button("Beide noch einmal vergleichen") { if phase == .active { probe.erneut() } }
                    .accessibilityIdentifier("beleg-erneut")
            }
        }
    }
}

@MainActor
private struct PapierblattView: View {
    @State private var weg: Papierweg
    @State private var notiz = Lernnotiz()
    @State private var sitzung = UUID()
    @State private var verwerfen = false
    @AccessibilityFocusState private var fokus: String?
    @FocusState private var tippt: Bool
    @Environment(\.dismiss) private var schliessen
    @Environment(\.scenePhase) private var phase

    init(_ blatt: Papierauftrag) { _weg = State(initialValue: Papierweg(blatt)) }

    private var hatEntwurf: Bool {
        !notiz.text.isEmpty || notiz.skizze.kannZurück || notiz.skizze.kannVor
    }

    private var entwurf: Binding<Lernnotiz> {
        let id = sitzung
        return Binding(get: {
            guard sitzung == id, phase == .active else { return Lernnotiz() }
            return notiz
        }, set: { neu in
            guard sitzung == id, phase == .active, !verwerfen else { return }
            notiz = neu
        })
    }

    private func leeren() {
        sitzung = UUID()
        tippt = false
        verwerfen = false
        notiz = Lernnotiz()
        weg = Papierweg(weg.blatt)
        fokus = nil
    }

    private func ton(_ text: String, _ titel: String, _ id: String) -> some View {
        Zielton(text: text, fach: .deutsch, freigegeben: phase == .active && !verwerfen,
                kennung: "papier-ton-" + id, bezeichnung: titel) {}
    }

    private func zeige(_ id: String, _ scroll: ScrollViewProxy) {
        tippt = false
        scroll.scrollTo(id, anchor: .top)
        fokus = id
    }

    var body: some View {
        NavigationStack {
            ScrollViewReader { scroll in
                ScrollView {
                    VStack(alignment: .leading, spacing: 14) {
                        Text(weg.blatt.titel).font(.title2.bold()).accessibilityAddTraits(.isHeader)
                            .id("oben").accessibilityFocused($fokus, equals: "oben")
                            .accessibilityIdentifier("papier-titel")
                        Text(weg.blatt.aufgabe).font(.title3).accessibilityIdentifier("papier-auftrag")
                        ton(weg.blatt.aufgabe, "Auftrag", "auftrag")
                        Text("Erzähle, zeige deine Idee oder nutze Papier. Du kannst auch hier schreiben und zeichnen. Lass private Angaben weg. Beim Schliessen und beim Wechseln der App verschwindet dein Entwurf.")
                            .font(.callout).accessibilityIdentifier("papier-datenschutz")
                        Lernentwurf(notiz: entwurf, mitSchreibknopf: false, tastatur: $tippt,
                                    anschluss: true, papier: true)
                            .id(sitzung)
                        selbstkontrolle
                        Text("Du entscheidest selbst. Keine Note und kein Eintrag im Heft.")
                            .font(.footnote).accessibilityIdentifier("papier-ohne")
                        Text(weg.blatt.geschichte + " · " + weg.blatt.code).font(.caption)
                    }
                    .buttonStyle(.bordered).controlSize(.large)
                    .frame(maxWidth: 640, alignment: .leading).padding().frame(maxWidth: .infinity)
                }
                .scrollDismissesKeyboard(.interactively)
                .onChange(of: Papierweg.hilferuf(notiz.text)) { _, hinweis in
                    guard phase == .active, !verwerfen, hinweis != nil else { return }
                    // Tastatur und Einfügeposition bleiben beim Kind.
                    scroll.scrollTo("papier-schutz", anchor: .center)
                }
                .onChange(of: weg) { _, neu in
                    guard phase == .active, !verwerfen else { return }
                    if neu.wunsch == nil {
                        zeige("oben", scroll)
                    } else {
                        zeige(neu.gemeinsam ? "vergleich" : "frage", scroll)
                    }
                }
            }
            .navigationTitle("Papierauftrag " + weg.blatt.nummer)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Schliessen") {
                        guard phase == .active else { return }
                        tippt = false
                        if hatEntwurf { verwerfen = true }
                        else { schliessen() }
                    }.accessibilityIdentifier("papier-zu")
                }
            }
        }
        .interactiveDismissDisabled(hatEntwurf)
        .privacySensitive()
        .writingToolsBehavior(.disabled)
        .accessibilityHidden(phase != .active)
        .disabled(phase != .active)
        .overlay { if phase != .active { Color(uiColor: .systemBackground).ignoresSafeArea() } }
        .onChange(of: phase) { if phase != .active { leeren() } }
        .onDisappear { leeren() }
        .alert("Entwurf verwerfen?", isPresented: $verwerfen) {
            Button("Weiterarbeiten", role: .cancel) {}
            Button("Verwerfen und schliessen", role: .destructive) {
                leeren()
                schliessen()
            }.accessibilityIdentifier("papier-verwerfen")
        } message: {
            Text("Dein Text und deine Striche verschwinden.")
        }
    }

    @ViewBuilder private var selbstkontrolle: some View {
        if let frage = weg.frage, let anleitung = weg.anleitung {
            Text(anleitung).font(.headline).accessibilityAddTraits(.isHeader)
                .id("frage").accessibilityFocused($fokus, equals: "frage")
                .accessibilityIdentifier("papier-weg")
            Text(frage).font(.title3).accessibilityIdentifier("papier-frage")
            ton(anleitung + " " + frage, "Rückfrage", "frage")
            Button(weg.gemeinsam ? "Hinweis ausblenden" : "Hinweis für Erwachsene ansehen") {
                guard phase == .active, !verwerfen else { return }
                tippt = false
                weg.umschalten()
            }.accessibilityIdentifier("papier-aufdecken")
            if let inhalt = weg.vergleich {
                Text("Für Erwachsene · Eine mögliche Beobachtung")
                    .font(.headline).accessibilityAddTraits(.isHeader)
                    .id("vergleich").accessibilityFocused($fokus, equals: "vergleich")
                Text(inhalt).accessibilityIdentifier("papier-beobachtung")
                ton(inhalt, "Mögliche Beobachtung", "beobachtung")
                Text("Besprecht zusammen, was zu deiner Idee passt. Andere Wege sind möglich.").font(.callout)
            }
            Button("An meiner Idee weiterarbeiten") {
                guard phase == .active, !verwerfen else { return }
                tippt = false
                weg.weiterarbeiten()
            }.buttonStyle(.borderedProminent).accessibilityIdentifier("papier-aendern")
        } else {
            Button("Ich habe es ausprobiert") {
                guard phase == .active, !verwerfen else { return }
                tippt = false
                weg.öffnen(.zeigen)
            }.buttonStyle(.borderedProminent).accessibilityIdentifier("papier-zeigen")
            Button("Ich möchte eine Hilfe") {
                guard phase == .active, !verwerfen else { return }
                tippt = false
                weg.öffnen(.hilfe)
            }.accessibilityIdentifier("papier-hilfe")
        }
    }
}
