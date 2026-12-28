import SwiftUI
import TaskEngine

/// Die Auswahl bleibt frei. Der Start läuft über dieselbe Warteschlange wie
/// die normalen Fachrunden, inklusive Speichern, Zeitlimit und Fehlerdialog.
@MainActor
struct LernkompassView: View {
    let heft: Lernreise
    private let starten: (Lernreise.Aktion) -> Void
    private let beispiel: (Lernlektion) -> Void
    @State private var offen = false

    init(heft: Lernreise, starten: @escaping (Lernreise.Aktion) -> Void,
         beispiel: @escaping (Lernlektion) -> Void) {
        self.heft = heft
        self.starten = starten
        self.beispiel = beispiel
    }

    var body: some View {
        TimelineView(.periodic(from: .now, by: 300)) { zeit in
            let kompass = Lernkompass(heft: heft, jetzt: Int64(zeit.date.timeIntervalSince1970))
            if let ziel = kompass.vorschlag {
                VStack(alignment: .leading, spacing: 12) {
                    Label(kurzesZiel(ziel), systemImage: "location.north.circle.fill")
                        .font(.headline).accessibilityAddTraits(.isHeader)
                    Text(ziel.thema?.lektion.titel ?? ziel.fach.titel)
                        .font(.title2.bold()).fixedSize(horizontal: false, vertical: true)
                    Text(grund(ziel)).fixedSize(horizontal: false, vertical: true)
                        .accessibilityIdentifier("lernkompass-grund")
                    ViewThatFits(in: .horizontal) {
                        HStack(spacing: 12) { knöpfe(ziel) }.fixedSize(horizontal: true, vertical: false)
                        VStack(alignment: .leading, spacing: 6) { knöpfe(ziel) }
                    }
                    if !kompass.themen.isEmpty {
                        Divider()
                        fortschritt(kompass)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(16)
                .background(.background, in: RoundedRectangle(cornerRadius: 18))
            }
        }
        .onChange(of: heft.stufe) { offen = false }
        .onChange(of: heft.kanton) { offen = false }
    }

    private func kurzesZiel(_ ziel: Lernkompass.Vorschlag) -> String {
        if ziel.grund == .pause { return "Deine offene Runde" }
        return ziel.thema == nil ? "Dein nächster Halt · 3 Karten" : "Dein nächster Halt · 1 Karte"
    }

    private func grund(_ ziel: Lernkompass.Vorschlag) -> String {
        let jung = heft.stufe <= 2
        switch ziel.grund {
        case .pause:
            return jung ? "Hier hast du Pause gemacht." : "Diese Runde ist noch offen. Mach an derselben Stelle weiter."
        case .entdecken:
            return jung ? "Willst du dieses Fach entdecken?" : "Probiere in diesem Fach die Runde mit drei Spielkarten aus. Modulfragen findest du in der Jahresbilanz."
        case .vertiefen:
            return jung ? "Hier warten drei weitere Karten." : "In diesem Fach kannst du die zusätzlichen Karten ausprobieren."
        case .abwechseln:
            return jung ? "Wie wäre es mit einem anderen Fach?" : "Dieses Fach wäre als Abwechslung wieder an der Reihe."
        case .nochEinmal:
            return jung ? "Schau dir das Beispiel an. Versuch es noch einmal." : "Deine letzte Wahl zu diesem Thema hat nicht gepasst. Schau dir den Weg im Beispiel an oder versuche es gleich nochmals."
        case .mitTipp:
            return jung ? "Deine Wahl hat mit Tipp gepasst. Magst du es nochmals versuchen?" : "Bei der letzten passenden Wahl war der Kartentipp offen. Probiere es noch einmal. Der Tipp bleibt erreichbar."
        case .nachAbstand:
            return jung ? "Zeit für eine kleine Wiederholung." : "Nach der Geräteuhr ist es Zeit für eine Wiederholung. Erinnerst du dich noch an den Weg?"
        }
    }

    @ViewBuilder private func knöpfe(_ ziel: Lernkompass.Vorschlag) -> some View {
        Button { starten(ziel.aktion) } label: {
            let titel = ziel.grund == .pause ? "Weiterlernen" : (ziel.thema == nil
                ? "Runde starten" : (ziel.weitereFrage ? "Andere Zahlen" : "Karte wiederholen"))
            Label(titel, systemImage: ziel.fach.symbol)
                .frame(minHeight: 44).multilineTextAlignment(.leading)
        }
        .buttonStyle(.borderedProminent)
        .accessibilityHint(Text(ziel.fach.titel))
        .accessibilityIdentifier("lernkompass-start")
        if let thema = ziel.thema {
            Button { beispiel(thema.lektion) } label: {
                Label("Beispiel öffnen", systemImage: "book.fill").frame(minHeight: 44)
            }
            .buttonStyle(.bordered)
            .accessibilityIdentifier("lernkompass-beispiel")
        }
    }

    private func fortschritt(_ kompass: Lernkompass) -> some View {
        DisclosureGroup(isExpanded: $offen) {
            VStack(alignment: .leading, spacing: 12) {
                Text("\(heft.kanton.rawValue) · \(heft.stufe). Klasse · Aktuelle Spielkarten")
                    .font(.subheadline.bold())
                Text(heft.stufe <= 2
                     ? "Hier siehst du deine Antworten. Du kannst jedes Thema öffnen."
                     : "Hier zählen bestätigte Antworten. Die gleiche Frage bleibt auch bei vertauschten Antworten eine Wiederholung. Ein Tipp gilt nur für die jeweilige Karte.")
                    .font(.callout)
                if kompass.zeitUnklar {
                    Label("Ein Teil der Zeiten ist unklar. Dafür planen wir keinen festen Abstand.",
                          systemImage: "clock.badge.questionmark").font(.callout)
                }
                ForEach(heft.fächer, id: \.self) { fach in
                    let themen = kompass.themen.filter { $0.lektion.fach == fach }
                    if !themen.isEmpty {
                        DisclosureGroup {
                            ForEach(themen) { thema in
                                zeile(thema, üben: kompass.vorschlag?.grund != .pause)
                            }
                        } label: {
                            Label(fach.titel, systemImage: fach.symbol)
                                .font(.headline).frame(minHeight: 44)
                        }
                    }
                }
                Text("Die Geräteuhr hilft nur beim Planen. Eine passende Auswahl zeigt noch nicht, wie du zu deiner Antwort gekommen bist.")
                    .font(.footnote).foregroundStyle(.secondary)
            }
            .padding(.top, 10)
        } label: {
            Label("Meine Themen", systemImage: "map")
                .frame(minHeight: 44).accessibilityIdentifier("lernkompass-stand")
        }
    }

    private func zeile(_ thema: Lernkompass.Thema, üben: Bool) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(thema.lektion.titel).font(.headline)
            Text("Bestätigt \(thema.abgaben) · Davon passend \(thema.passendeWahlen) · Verschiedene Fragen \(thema.verschiedeneFragen)")
                .font(.callout)
            Text(letzteWahl(thema)).font(.callout)
            if thema.fällig {
                Label("Du kannst das Thema wiederholen.", systemImage: "arrow.clockwise")
                    .font(.callout)
            }
            if üben {
                Button { starten(.kompass(thema.letzte.karte.id)) } label: {
                    Label("Eine Karte üben", systemImage: "play.fill").frame(minHeight: 44)
                }
                .accessibilityLabel(Text("Eine Karte üben für " + thema.lektion.titel))
                .accessibilityIdentifier("lernkompass-ueben-" + thema.id)
            }
            Button { beispiel(thema.lektion) } label: {
                Label("Beispiel und eigene Aufgabe", systemImage: "book").frame(minHeight: 44)
            }
            .accessibilityLabel(Text("Beispiel und eigene Aufgabe für " + thema.lektion.titel))
            .accessibilityIdentifier("lernkompass-lesen-" + thema.id)
            Divider()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, 8)
    }

    private func letzteWahl(_ thema: Lernkompass.Thema) -> String {
        var text: String
        switch thema.begegnung {
        case .ersteFrage: text = "Erste Frage."
        case .andereFrage: text = "Andere Frage zum gleichen Thema."
        case .gleicheFrage: text = "Diese Frage kam schon einmal vor."
        }
        text += thema.letzte.passt ? " Die letzte Wahl passte." : " Die letzte Wahl passte noch nicht."
        if thema.letzte.mitTipp { text += " Der Kartentipp war offen." }
        if thema.letzte.tonAngefordert { text += " Vorlesen angefragt." }
        if let sekunden = thema.abstand, sekunden >= 86_400 {
            text += " Mindestens ein Tag Abstand laut Geräteuhr."
        }
        return text
    }
}

@MainActor
struct TageszieleView: View {
    let heft: Lernreise
    let beschäftigt: Bool
    let verfügbar: Bool
    let senden: (Lernreise.Aktion) -> Void

    @State private var wege: [Tagesweg]?
    @State private var fach: Reisefach?
    @State private var wiederholen = false
    @State private var auswahl: String?
    @State private var besuch: Besuch?
    @State private var kurzweg: Tagesweg?
    @State private var beendet: Tagesheft.Kennung?
    @Environment(\.dismiss) private var schliessen
    @Environment(\.scenePhase) private var phase

    private enum Besuch: Identifiable {
        case station(Tagesweg), übung(Tagesweg, Zielweg.Teil?), verlauf(Tagesweg)
        var id: String {
            switch self {
            case .übung(let w, let teil): "übung-" + w.id + "-" + (teil?.rawValue ?? "alle")
            case .verlauf(let w): "verlauf-" + w.id
            case .station(let w): "station-" + w.station.code
            }
        }
    }

    private var aktiv: Tagesheft.Blatt? {
        heft.tagesheft.aktiv(heft.kanton, klasse: heft.stufe)
    }

    var body: some View {
        NavigationStack {
            Group {
                if !verfügbar {
                    ContentUnavailableView("Der letzte Schritt ist nicht bestätigt", systemImage: "exclamationmark.triangle",
                                           description: Text("Schliesse die Tagesziele und öffne die Lernreise neu."))
                } else if let b = aktiv {
                    Tagesauftrag(blatt: b) { schritt in
                        guard aktiv?.id == b.id, !beschäftigt, phase == .active else { return }
                        senden(.tageszielV1(b.id, schritt))
                    }.id(b.id)
                } else if let beendet, let b = heft.tagesheft.blätter.last(where: { $0.id == beendet }) {
                    rückblick(b)
                } else if let wege {
                    TimelineView(.periodic(from: .now, by: 60)) { _ in
                        liste(heft.tagesideen(wege, jetzt: Int64(Date().timeIntervalSince1970)))
                    }
                } else { ProgressView("Aufgaben holen …") }
            }
            .navigationTitle("Mein Tagesziel")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(aktiv == nil ? "Schliessen" : "Pause") { schliessen() }
                        .accessibilityIdentifier("tag-pause")
                }
            }
        }
        .disabled(beschäftigt)
        .interactiveDismissDisabled(beschäftigt)
        .task {
            let ort = heft.kanton, klasse = heft.stufe
            let werte = await Task.detached(priority: .userInitiated) { Tagesweg.angebot(ort, klasse: klasse) }.value
            if !Task.isCancelled { wege = werte }
        }
        .onChange(of: aktiv?.id) { alt, neu in
            beendet = neu == nil ? alt : nil
            auswahl = nil
        }
        .sheet(item: $besuch) { wahl in ziel(wahl) }
        // Die Frage gehört zum gewählten Weg und bleibt vom neu berechneten
        // Vorschlag sowie vom Lebenszyklus der Listenzelle unabhängig.
        .fullScreenCover(item: $kurzweg) { w in
            NavigationStack {
                FreifrageView(frage: w.frage, ort: w.ort, protokoll: heft.freiheft,
                              beschäftigt: beschäftigt, verfügbar: verfügbar && passt(w)) { id, schritt in
                    guard phase == .active, verfügbar, !beschäftigt, passt(w),
                          kurzweg == w, id.ort == w.ort, id.ziel == w.id else { return }
                    senden(.freiversuchV1(id, schritt))
                }
            }
        }
        .privacySensitive()
        .writingToolsBehavior(.disabled)
        .accessibilityHidden(phase != .active)
        .overlay { if phase != .active { Color(uiColor: .systemBackground).ignoresSafeArea() } }
    }

    @ViewBuilder private func ziel(_ wahl: Besuch) -> some View {
        switch wahl {
        case .verlauf(let w):
            MeinZielverlauf(heft: heft, weg: w)
        case .übung(let w, let teil):
            ZielwegeView(heft: heft, beschäftigt: beschäftigt, verfügbar: verfügbar,
                         startziel: w.id, startteil: teil) { aktion in
                guard !beschäftigt, verfügbar, phase == .active, besuch?.id == wahl.id,
                      case .zielwegV1(let id, _) = aktion, id.ziel == w.id else { return }
                senden(aktion)
            }
        case .station(let w):
            StationenView(fach: w.station.fach, heft: heft, beschäftigt: beschäftigt,
                          verfügbar: verfügbar, startcode: w.station.code) { aktion in
                guard !beschäftigt, phase == .active, besuch?.id == wahl.id else { return }
                senden(aktion)
            }
        }
    }

    private func liste(_ alle: [Tagesidee]) -> some View {
        let passend = alle.filter { (fach == nil || $0.weg.frage.fach == fach) && (!wiederholen || $0.fällig) }
        let gewählt = passend.first { $0.id == auswahl } ?? passend.first
        return ScrollViewReader { proxy in
            List {
                Section {
                    Picker("Fach", selection: $fach) {
                        Text("Alle Fächer").tag(nil as Reisefach?)
                        ForEach(heft.fächer, id: \.self) { f in Text(f.titel).tag(Optional(f)) }
                    }.accessibilityIdentifier("tag-fach")
                    Button {
                        wiederholen.toggle()
                    } label: {
                        Label("Nur fällige Wiederholungen",
                              systemImage: wiederholen ? "checkmark.square.fill" : "square")
                            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.bordered)
                    .accessibilityAddTraits(wiederholen ? .isSelected : [])
                    .accessibilityHint(Text(wiederholen ? "Zeigt wieder alle Aufgaben für deine Auswahl."
                                            : "Zeigt nur Aufgaben, die du jetzt wiederholen kannst."))
                    .accessibilityIdentifier("tag-wiederholen")
                } header: {
                    Text("\(heft.kanton.rawValue) · \(heft.stufe). Klasse")
                } footer: {
                    Text("Wähle eine kurze Aufgabe. Du kannst eine Pause machen und auch an einem anderen Tag weiterlernen.")
                }
                if let gewählt {
                    Section(auswahl == gewählt.id ? "Dein Thema" : "Mein Vorschlag") {
                        vorschlag(gewählt).id("tag-oben")
                    }
                } else if alle.isEmpty {
                    Text("Die Tagesziele konnten nicht geladen werden. Die übrigen Bereiche bleiben verfügbar.")
                } else if wiederholen {
                    Text("Für diese Auswahl gibt es gerade keine fälligen Wiederholungen. Du kannst auch frei üben.")
                        .accessibilityIdentifier("tag-leer")
                    Button("Jetzt frei üben") { wiederholen = false }
                        .frame(minHeight: 44)
                        .buttonStyle(.bordered)
                        .accessibilityIdentifier("tag-frei")
                } else {
                    Text("Für dieses Fach gibt es hier noch kein Tagesziel. Wähle ein anderes Fach.")
                }
                if passend.count > 1 {
                    Section("Ein anderes Thema wählen") {
                        ForEach(passend) { idee in
                            Button {
                                auswahl = idee.id
                                proxy.scrollTo("tag-oben", anchor: .top)
                            } label: {
                                VStack(alignment: .leading, spacing: 6) {
                                    Text(idee.weg.frage.fach.titel).font(.caption)
                                    Text(idee.weg.frage.titel).font(.headline)
                                    if idee.fällig { Text("Wiederholen").font(.callout) }
                                }.frame(minHeight: 44, alignment: .leading)
                            }.accessibilityIdentifier("tag-thema-" + idee.id)
                        }
                    }
                }
            }
            .buttonStyle(.borderless)
            .onChange(of: fach) { auswahl = nil }
            .onChange(of: wiederholen) { auswahl = nil }
        }
    }

    private func vorschlag(_ idee: Tagesidee) -> some View {
        let w = idee.weg
        return VStack(alignment: .leading, spacing: 14) {
            Text(w.frage.fach.titel).font(.callout)
            Text(w.frage.titel).font(.title2.bold()).accessibilityAddTraits(.isHeader)
                .accessibilityIdentifier("tag-ziel")
            Text(idee.grund).accessibilityIdentifier("tag-grund")
            kurzaufgabe(w)
            if let kurz = idee.wiederaufnahme {
                weiterüben(w, kurz)
            }
            if idee.tageszielFällig {
                Text("Das Tagesziel ist laut Geräteuhr wieder fällig.")
            } else if let t = idee.tagesfrist {
                Text("Tagesziel wiederholen ab " + Date(timeIntervalSince1970: TimeInterval(t)).formatted())
            } else if idee.tagesfristOffen {
                Text("Die Zeit beim Tagesziel ist unklar. Du kannst frei üben.")
            }
            Text("Empfohlen · " + idee.art.titel).font(.headline)
            ForEach([idee.art, idee.art == .einstieg ? .knacknuss : .einstieg], id: \.rawValue) { art in
                Button {
                    guard phase == .active, aktiv == nil, !beschäftigt else { return }
                    senden(.tageszielV1(heft.tagesheft.nächstes(w, art: art), .beginnen))
                } label: {
                    Label(art.titel, systemImage: art == .einstieg ? "pencil" : "lightbulb")
                        .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                }
                .buttonStyle(.bordered).accessibilityIdentifier("tag-start-" + art.rawValue)
            }
            Text("Das Tagesheft merkt sich Aufgabe, Beispielvergleich und deine freiwillige Angabe. Dein Entwurf wird nicht gespeichert.")
                .font(.callout)
            andereWege(w)
        }
    }

    private func weiterüben(_ w: Tagesweg, _ plan: Tagesidee.Wiederaufnahme) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("Deine letzte abgeschlossene Kurzaufgabe", systemImage: "calendar.badge.clock")
                .font(.headline).accessibilityAddTraits(.isHeader)
            if plan.eigeneFormfrist {
                Text("Für die andere Aufgabe zählt die Abgabe nach deiner Frage zur Antwortform. Die Kurzaufgabe hat einen eigenen Termin.")
                    .font(.callout).accessibilityIdentifier("tag-kurz-formfrist")
            }
            if let ort = plan.belegtIn {
                Text("Die passende Übung ist in " + ort.rawValue + " offen. Schliesse sie dort ab. Hier kannst du inzwischen ein Tagesziel wählen.")
                    .accessibilityIdentifier("tag-kurz-belegt")
                if plan.fällig {
                    Text("Die Wiederholung hier bleibt fällig.")
                }
            } else {
                if plan.fällig {
                    Text("Die andere Aufgabe ist laut Geräteuhr jetzt dran.")
                        .accessibilityIdentifier("tag-kurz-faellig")
                } else if let t = plan.ab {
                    Text("Andere Aufgabe ab " + Date(timeIntervalSince1970: TimeInterval(t)).formatted() +
                         " nach Geräteuhr. Du kannst auch gleich üben.")
                        .accessibilityIdentifier("tag-kurz-termin")
                } else {
                    Text("Der Zeitabstand ist unklar. Du kannst frei üben.")
                        .accessibilityIdentifier("tag-kurz-zeit-offen")
                }
                Text(plan.grund).accessibilityIdentifier("tag-kurz-grund")
                Button {
                    auswahl = w.id
                    besuch = .übung(w, plan.teil)
                } label: {
                    Label("Zum Übungsweg · " + plan.teil.titel, systemImage: plan.teil.symbol)
                        .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.borderedProminent)
                .accessibilityHint("Du siehst zuerst den Vorschlag. Die Aufgabe beginnt erst, wenn du sie öffnest.")
                .accessibilityIdentifier("tag-kurz-anders")
            }
        }
        .padding(12)
        .background(w.frage.fach.farbe.opacity(0.08), in: RoundedRectangle(cornerRadius: 14))
    }

    private func passt(_ w: Tagesweg) -> Bool {
        w.ort == heft.kanton && w.frage.klasse == heft.stufe && heft.fächer.contains(w.frage.fach)
    }

    private func kurzaufgabe(_ w: Tagesweg) -> some View {
        let blatt = heft.freiheft.letztes(w.id, ort: w.ort)
        let hinweis: String
        if let blatt {
            if blatt.fertig {
                hinweis = "Abgeschlossen. Du kannst neu beginnen oder die letzte Lösung ansehen."
            } else if blatt.klärung.offen != nil {
                hinweis = "Deine Rückfrage ist noch offen."
            } else if !blatt.abgaben.isEmpty {
                hinweis = "Die Korrektur ist noch offen. Mach hier weiter."
            } else {
                hinweis = "Die Frage ist offen. Du kannst weiterarbeiten."
            }
        } else {
            hinweis = "Schau zuerst, wie es geht. Du entscheidest, ob du die Frage öffnest."
        }
        return Button {
            guard phase == .active, verfügbar, !beschäftigt, passt(w),
                  besuch == nil, kurzweg == nil else { return }
            auswahl = w.id
            kurzweg = w
        } label: {
            VStack(alignment: .leading, spacing: 5) {
                Label("Selbst antworten · Kurzaufgabe", systemImage: "square.and.pencil")
                    .font(.headline)
                Text(hinweis).font(.callout)
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.bordered)
        .accessibilityLabel("Selbst antworten · Kurzaufgabe")
        .accessibilityValue(Text(hinweis))
        .accessibilityIdentifier("tag-kurz")
    }

    private func andereWege(_ w: Tagesweg) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Divider()
            Text("Zum selben Thema weiterlernen").font(.headline)
            Text(w.verbindung)
            Button { auswahl = w.id; besuch = .station(w) } label: {
                Label(w.station.titel, systemImage: w.station.fach.symbol)
                    .multilineTextAlignment(.leading).frame(minHeight: 44)
            }.accessibilityIdentifier("tag-station")
            Button {
                auswahl = w.id
                besuch = .übung(w, nil)
            } label: {
                Label("Zum Übungsweg mit vier Aufgaben", systemImage: "list.number")
                    .multilineTextAlignment(.leading).frame(minHeight: 44)
            }.accessibilityIdentifier("tag-uebungsweg")
            Button {
                auswahl = w.id
                besuch = .verlauf(w)
            } label: {
                Label("Was ich schon probiert habe", systemImage: "list.bullet.rectangle")
                    .multilineTextAlignment(.leading).frame(minHeight: 44)
            }.accessibilityIdentifier("tag-verlauf")
            Text("Die Kurzaufgabe, die Station und der Übungsweg haben eigene Einträge im Reiseheft.").font(.callout)
        }
    }

    private func rückblick(_ b: Tagesheft.Blatt) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text(b.weg.frage.titel).font(.title2.bold())
                Text(b.status).accessibilityIdentifier("tag-stand")
                if let ab = heft.tagesheft.termin(b, jetzt: Int64(Date().timeIntervalSince1970)) {
                    Text("Mein Vorschlag · Wiederholen ab " + Date(timeIntervalSince1970: TimeInterval(ab)).formatted())
                }
                Button("Zur Themenwahl") { beendet = nil }.frame(minHeight: 44)
                    .accessibilityIdentifier("tag-liste")
                kurzaufgabe(b.weg)
                andereWege(b.weg)
            }.frame(maxWidth: 680, alignment: .leading).padding()
        }
    }
}

@MainActor
private struct Tagesauftrag: View {
    let blatt: Tagesheft.Blatt
    let senden: (Tagesheft.Schritt) -> Void
    @State private var notiz = Lernnotiz()
    @State private var ablegen = false
    @AccessibilityFocusState private var lösung: Bool

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text(blatt.weg.frage.titel).font(.headline)
                Text(blatt.id.art.titel).font(.title.bold()).accessibilityAddTraits(.isHeader)
                if blatt.bekannt { Text("Du hast diese Aufgabe schon einmal gesehen.") }
                Text(blatt.aufgabe).font(.title3).lineSpacing(4)
                    .accessibilityIdentifier("tag-aufgabe")
                Lesefenster(text: blatt.aufgabe, fach: blatt.weg.frage.fach, ort: "tagesziel")
                Zielton(text: blatt.aufgabe + (blatt.vergleich ? " … " + blatt.beispiel : ""),
                        fach: blatt.weg.frage.fach, freigegeben: true, anfragen: {})
                Text("Du kannst laut erklären, schreiben oder zeichnen. Dein Entwurf verschwindet auch bei einer Pause. Lass persönliche Angaben weg.")
                    .font(.callout)
                Lernentwurf(notiz: $notiz, mitSchreibknopf: false)
                if blatt.vergleich {
                    vergleich
                } else {
                    Button("Mit einem Weg vergleichen") { senden(.vergleichen) }
                        .buttonStyle(.borderedProminent).frame(minHeight: 44)
                        .accessibilityIdentifier("tag-vergleichen")
                }
                Divider()
                Button("Ohne Angabe beenden") { ablegen = true }
                    .frame(minHeight: 44).accessibilityIdentifier("tag-ablegen")
            }.frame(maxWidth: 680, alignment: .leading).padding()
        }
        .scrollDismissesKeyboard(.interactively)
        .alert("Dieses Tagesziel beenden?", isPresented: $ablegen) {
            Button("Weiterlernen", role: .cancel) { }
            Button("Beenden") { senden(.ablegen) }.accessibilityIdentifier("tag-beenden")
        } message: {
            Text("Dein Entwurf verschwindet. Es gibt keine Wertung. Du kannst die Aufgabe wieder wählen.")
        }
        .onChange(of: blatt.vergleich) { lösung = blatt.vergleich }
    }

    private var vergleich: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Ein möglicher Weg").font(.headline).accessibilityAddTraits(.isHeader)
            Text(blatt.beispiel).accessibilityIdentifier("tag-vergleich")
                .accessibilityFocused($lösung)
            Text("Was war bei dir ähnlich? Was hast du anders gemacht?")
            Text("Du kannst mit einer eigenen Angabe abschliessen. Die App bewertet deinen Weg nicht.")
                .font(.callout)
            ForEach(Tagesheft.Angabe.allCases, id: \.rawValue) { wert in
                Button(wert.text) { senden(.einschätzen(wert)) }
                    .frame(minHeight: 44).accessibilityIdentifier("tag-angabe-" + wert.rawValue)
            }
        }
        .padding(14).frame(maxWidth: .infinity, alignment: .leading)
        .background(.teal.opacity(0.10), in: RoundedRectangle(cornerRadius: 16))
    }
}

@MainActor
struct Tagesbericht: View {
    let heft: Tagesheft
    var body: some View {
        if !heft.blätter.isEmpty {
            DisclosureGroup("Tagesziele · \(heft.blätter.count) begonnene Aufgaben") {
                Text("Die letzten 20 gewählten Aufgaben. Der Lehrplanverweis gehört zur verbundenen Station. Die Wahl des Tagesziels zeigt keine Bearbeitung der Station und keinen Kompetenzstand.")
                    .font(.callout)
                ForEach(heft.blätter.suffix(20).reversed()) { b in
                    Divider()
                    let t = b.ende ?? b.beginn
                    if t > 0 {
                        Text(b.ende == nil ? "Begonnen" : "Beendet").font(.headline)
                        Text(Date(timeIntervalSince1970: TimeInterval(t)).formatted())
                    } else { Text("Zeit unbekannt") }
                    Text(b.bericht).lineSpacing(4)
                    if let bezug = b.weg.bezug { Text(verbatim: bezug).font(.footnote) }
                }
            }.accessibilityIdentifier("tag-bericht")
        }
    }
}

/// Derselbe, unveränderliche Ausschnitt wie im geschützten Reisebuch.
/// Keine weiteren Profile, Quelladressen oder Eingabetexte.
@MainActor
private struct MeinZielverlauf: View {
    let heft: Lernreise
    let weg: Tagesweg
    @State private var blick: Zielblick?
    @State private var geladen = false
    @Environment(\.dismiss) private var zurück
    @Environment(\.scenePhase) private var phase

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text(weg.frage.titel).font(.title.bold()).accessibilityAddTraits(.isHeader)
                    if let blick {
                        Verlaufseinträge(blick: blick)
                    } else if geladen {
                        Text("Der Rückblick lässt sich gerade nicht laden.")
                    } else { ProgressView("Einträge ordnen …") }
                }
                .frame(maxWidth: 660, alignment: .leading).padding(20)
                .frame(maxWidth: .infinity)
            }
            .navigationTitle("Mein Rückblick").navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Zurück") { zurück() }.accessibilityIdentifier("verlauf-schliessen")
                }
            }
        }
        .task(id: heft) {
            let stand = heft
            let id = weg.id
            let ort = weg.ort
            let stufe = weg.frage.klasse
            let neu = await Task.detached(priority: .userInitiated) {
                stand.zielübersicht(kanton: ort, klasse: stufe).first { $0.id == id }
            }.value
            guard !Task.isCancelled, ort == heft.kanton, stufe == heft.stufe else { return }
            blick = neu
            geladen = true
        }
        .privacySensitive()
        .writingToolsBehavior(.disabled)
        .accessibilityHidden(phase != .active)
        .overlay { if phase != .active { Color(uiColor: .systemBackground).ignoresSafeArea() } }
    }
}

@MainActor
struct Verlaufseinträge: View {
    let blick: Zielblick

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Label(blick.fortschritt, systemImage: "list.number")
                .font(.headline).accessibilityIdentifier("verlauf-teile")
            Text("Die vier Aufgaben gehören zum Übungsweg. Andere Aufgaben stehen einzeln darunter.")
                .font(.callout)
            if blick.hatVerlauf {
                Text("Hier siehst du den letzten Eintrag jeder Art in \(blick.kanton.rawValue). Ein neuer Versuch ersetzt ihn erst, wenn du eine Antwort, eine Angabe oder einen Vergleich bestätigt hast.")
                    .font(.callout)
                ForEach(blick.einträge) { e in
                    VStack(alignment: .leading, spacing: 8) {
                        Text(e.titel).font(.headline).accessibilityAddTraits(.isHeader)
                        Text(e.frage).lineSpacing(4)
                        Text(e.ergebnis).font(.body.weight(.medium))
                            .accessibilityIdentifier("verlauf-ergebnis-" + e.id)
                        if !e.hilfen.isEmpty {
                            Text(e.hilfen).accessibilityIdentifier("verlauf-hilfen-" + e.id)
                        }
                        Text(e.grenze).font(.callout)
                        if e.zeit > 0 {
                            Text("Gerätezeit · " + Date(timeIntervalSince1970: TimeInterval(e.zeit)).formatted())
                                .font(.footnote).foregroundStyle(.secondary)
                        }
                    }
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(14).frame(maxWidth: .infinity, alignment: .leading)
                    .background(blick.ziel.fach.farbe.opacity(0.09), in: RoundedRectangle(cornerRadius: 14))
                }
            } else {
                Text("Hier steht noch kein Eintrag. Du bestimmst, womit du anfängst.")
                    .accessibilityIdentifier("verlauf-leer")
            }
            Text("Wer dir sonst geholfen hat, weiss Chnobel nicht.").font(.callout)
        }
    }
}
