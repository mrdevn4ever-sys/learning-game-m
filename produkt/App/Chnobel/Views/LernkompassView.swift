import Combine
import SwiftUI
import TaskEngine

/// Die Auswahl bleibt frei. Der Start läuft über dieselbe Warteschlange wie
/// die normalen Fachrunden, inklusive Speichern, Zeitlimit und Fehlerdialog.
@MainActor
struct LernkompassView: View {
    let heft: Lernreise
    private let starten: (Lernreise.Aktion) -> Void
    private let beispiel: (Lernlektion) -> Void
    private let anschluss: (Kartenanschluss) -> Void
    @State private var offen = false

    private let ton: Lernstimmen
    private let weiter: (Lektionsweg, Bool) -> Void
    @State private var auswahlOffen = Set<Reisefach>()
    @State private var moduleOffen = false

    init(heft: Lernreise, ton: Lernstimmen, weiter: @escaping (Lektionsweg, Bool) -> Void,
         starten: @escaping (Lernreise.Aktion) -> Void,
         beispiel: @escaping (Lernlektion) -> Void, anschluss: @escaping (Kartenanschluss) -> Void) {
        self.heft = heft
        self.starten = starten
        self.ton = ton
        self.weiter = weiter
        self.beispiel = beispiel
        self.anschluss = anschluss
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
                    let themaText = ziel.thema.map { $0.lektion.titel + ". " } ?? ""
                    ton.deutsch("Vorschlag hören", kurzesZiel(ziel) + ". " + ziel.fach.titel + ". "
                                 + themaText + grund(ziel), id: "lernkompass")
                    if let thema = ziel.thema, let weg = Lektionsweg(thema: thema, heft: heft.lektionen) {
                        wegwahl(weg, id: "lernkompass-startweg", abschnitt: false)
                    }
                    let module = heft.modulLernwege
                    if !module.isEmpty { Divider(); modulangebote(module) }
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
        .onChange(of: heft.stufe) { schliessen() }
        .onChange(of: heft.kanton) { schliessen() }
        .privacySensitive()
    }

    private func schliessen() {
        offen = false
        moduleOffen = false
        auswahlOffen.removeAll()
        ton.stoppen()
    }

    private func modulangebote(_ liste: [Lektionsweg]) -> some View {
        DisclosureGroup(isExpanded: $moduleOffen) {
            Text("Hier stehen Themen aus Modulfragen mit Tipp oder einer abweichenden Antwort. Es zählt die letzte bestätigte Wahl zur jeweiligen Lernseite.")
                .font(.callout)
            ForEach(liste, id: \.lektion.id) { weg in
                VStack(alignment: .leading, spacing: 8) {
                    Text(weg.lektion.fach.titel + " · " + weg.lektion.titel).font(.headline)
                    wegwahl(weg, id: "lernkompass-modul-" + weg.lektion.id, abschnitt: true)
                    Divider()
                }
            }
        } label: {
            Label("Nach dem Modultest", systemImage: "book.closed")
                .frame(minHeight: 44).accessibilityValue(moduleOffen ? "Geöffnet" : "Geschlossen")
                .accessibilityIdentifier("lernkompass-module")
        }.onChange(of: moduleOffen) { if !moduleOffen { ton.stoppen() } }
    }

    private func wegwahl(_ weg: Lektionsweg, id: String, abschnitt: Bool) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(weg.grund).fixedSize(horizontal: false, vertical: true)
                .accessibilityIdentifier(id + "-grund")
            Button { weiter(weg, false) } label: {
                Label("Weiter mit «" + weg.einstieg.titel + "»", systemImage: "book.pages")
                    .multilineTextAlignment(.leading).frame(minHeight: 44)
            }.accessibilityLabel(Text("Weiter mit «" + weg.einstieg.titel + "» · " + weg.lektion.titel))
                .accessibilityIdentifier(id)
            if abschnitt {
                Abschnittstaste(weg: weg, id: id + "-abschnitt") { weiter(weg, true) }
            }
            ton.deutsch("Weg hören · " + weg.lektion.titel, weg.ansage, id: id)
        }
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
            return jung ? "Schau dir das Beispiel an. Versuch es noch einmal." : "Deine letzte bestätigte Antwort zu diesem Thema passte noch nicht. Schau dir den Weg im Beispiel an oder versuche es gleich nochmals."
        case .mitTipp:
            return jung ? "Deine Wahl passte. Beim Prüfen war der Tipp offen. Magst du es nochmals versuchen?" : "Deine letzte bestätigte Antwort passte. Beim Prüfen war der Kartentipp offen. Probiere es noch einmal. Der Tipp bleibt erreichbar."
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
                        DisclosureGroup(isExpanded: Binding(get: { auswahlOffen.contains(fach) }, set: { auf in
                            if auf { auswahlOffen.insert(fach) }
                            else { auswahlOffen.remove(fach); ton.stoppen() }
                        })) {
                            ForEach(themen) { thema in
                                zeile(thema, üben: kompass.vorschlag?.grund != .pause)
                            }
                        } label: {
                            Label(fach.titel, systemImage: fach.symbol)
                                .font(.headline).frame(minHeight: 44)
                                .accessibilityValue(auswahlOffen.contains(fach) ? "Geöffnet" : "Geschlossen")
                                .accessibilityIdentifier("lernkompass-fach-" + fach.rawValue)
                        }
                    }
                }
                Text("Die Geräteuhr hilft nur beim Planen. Eine passende Auswahl zeigt noch nicht, wie du zu deiner Antwort gekommen bist.")
                    .font(.footnote).foregroundStyle(.secondary)
            }
            .padding(.top, 10)
        } label: {
            Label("Meine Themen", systemImage: "map")
                .frame(minHeight: 44).accessibilityValue(offen ? "Geöffnet" : "Geschlossen")
                .accessibilityIdentifier("lernkompass-stand")
        }.onChange(of: offen) { if !offen { ton.stoppen() } }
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
            if let weg = Lektionsweg(thema: thema, heft: heft.lektionen) {
                wegwahl(weg, id: "lernkompass-weiter-" + thema.id, abschnitt: true)
            }
            if let angebot = thema.anschluss(im: heft.denkbuch) {
                Text(angebot.auftrag).font(.callout)
                Button { anschluss(angebot) } label: {
                    Label(angebot.taste, systemImage: "arrow.triangle.2.circlepath").frame(minHeight: 44)
                }
                .accessibilityHint("Öffnet drei Aufgaben im eigenen Heft. Deine Spielkarte bleibt unverändert.")
                .accessibilityIdentifier("lernkompass-denken-" + thema.id)
                ton.deutsch("Zusatzfrage hören · " + thema.lektion.titel, angebot.auftrag, id: "lernkompass-denken-" + thema.id)
            }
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
        text += thema.letzte.passt ? " Die letzte bestätigte Antwort passte." : " Die letzte bestätigte Antwort passte noch nicht."
        if thema.letzte.mitTipp { text += " Beim Prüfen war der Kartentipp offen." }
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
    var startziel: String? = nil
    let beschäftigt: Bool
    let verfügbar: Bool
    let senden: (Lernreise.Aktion) -> Void

    @State private var wege: [Tagesweg]?
    @State private var fach: Reisefach?
    @AccessibilityFocusState private var fokus: Fokus?
    private enum Fokus: Hashable { case leer, thema }
    @State private var wiederholen = false
    @State private var auswahl: String?
    @State private var besuch: Besuch?
    @State private var kurzweg: Tagesweg?
    @State private var beendet: Tagesheft.Kennung?
    @State private var zeitanker = Date()

    // Nach einer Änderung der Gerätezeit kann der Termin gleich bleiben,
    // obwohl die Wartezeit neu berechnet werden muss.
    private struct Terminwechsel: Equatable {
        let ab: Int64?
        let anker: Date
    }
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
                    Tagesauftrag(blatt: b, pause: { schliessen() }) { schritt in
                        guard aktiv?.id == b.id, !beschäftigt, phase == .active else { return }
                        senden(.tageszielV1(b.id, schritt))
                    }.id(b.id)
                } else {
                    TimelineView(.periodic(from: zeitanker, by: 60)) { _ in
                        let jetzt = Int64(Date().timeIntervalSince1970)
                        if let beendet, let b = heft.tagesheft.blätter.last(where: { $0.id == beendet }) {
                            let frist = Tagesfrist(heft.tagesheft, ort: b.id.ort, ziel: b.id.ziel, jetzt: jetzt)
                            aktualisieren(rückblick(b, frist: frist), ab: frist.nächsterWechsel)
                        } else if let wege {
                            let alle = heft.tagesideen(wege, jetzt: jetzt)
                            let plan = Tagesauswahl(alle, fach: fach, wiederholen: wiederholen,
                                                    auswahl: auswahl, jetzt: jetzt)
                            aktualisieren(liste(plan, geladen: !alle.isEmpty), ab: plan.nächsterWechsel)
                        } else { ProgressView("Aufgaben holen …") }
                    }
                    .onChange(of: phase) { _, neu in
                        if neu == .active { zeitanker = Date() }
                    }
                    .onReceive(NotificationCenter.default.publisher(for: UIApplication.significantTimeChangeNotification)) { _ in
                        zeitanker = Date()
                    }
                }
            }
            .navigationTitle("Mein Tagesziel")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                if aktiv == nil || !verfügbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Schliessen") { schliessen() }
                            .accessibilityIdentifier("tag-pause")
                    }
                }
            }
        }
        .disabled(beschäftigt)
        .interactiveDismissDisabled(beschäftigt || (aktiv != nil && verfügbar))
        .task {
            let ort = heft.kanton, klasse = heft.stufe
            let werte = await Task.detached(priority: .userInitiated) { Tagesweg.angebot(ort, klasse: klasse) }.value
            if !Task.isCancelled {
                if let startziel, werte.contains(where: { $0.id == startziel }) { auswahl = startziel }
                wege = werte
            }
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

    private func aktualisieren<Inhalt: View>(_ ansicht: Inhalt, ab: Int64?) -> some View {
        let termin = phase == .active ? ab : nil
        return ansicht.task(id: Terminwechsel(ab: termin, anker: zeitanker)) {
            guard let termin else { return }
            let rest = Date(timeIntervalSince1970: TimeInterval(termin)).timeIntervalSinceNow
            if rest > 0 {
                do { try await Task.sleep(for: .seconds(rest)) } catch { return }
            }
            guard !Task.isCancelled, phase == .active else { return }
            zeitanker = Date()
        }
    }

    @ViewBuilder private func ziel(_ wahl: Besuch) -> some View {
        switch wahl {
        case .verlauf(let w):
            MeinZielverlauf(heft: heft, weg: w)
        case .übung(let w, let teil):
            ZielwegeView(heft: heft, beschäftigt: beschäftigt, verfügbar: verfügbar,
                         startziel: w.id, startteil: teil) { aktion in
                guard !beschäftigt, verfügbar, phase == .active, besuch?.id == wahl.id,
                      case .zielwegV2(let id, _) = aktion, id.ziel == w.id else { return }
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

    private var fachwahl: some View {
        Menu {
            Button("Alle Fächer") { fach = nil }
                .accessibilityAddTraits(fach == nil ? .isSelected : [])
            ForEach(heft.fächer, id: \.self) { f in
                Button(f.titel) { fach = f }
                    .accessibilityAddTraits(fach == f ? .isSelected : [])
            }
        } label: {
            Label(fach?.titel ?? "Alle Fächer", systemImage: "line.3.horizontal.decrease.circle")
                .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
        }
        .buttonStyle(.bordered)
        .accessibilityHint("Wähle ein Fach für dein Tagesziel.")
        .accessibilityIdentifier("tag-fach")
    }

    @ViewBuilder private func leereAuswahl(_ plan: Tagesauswahl, geladen: Bool) -> some View {
        if let text = plan.hinweis {
            if geladen {
                Text(text)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityIdentifier("tag-leer")
                    .accessibilityFocused($fokus, equals: .leer)
                    .id("tag-leerstand")
            } else {
                Label(text, systemImage: "exclamationmark.triangle")
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityIdentifier("tag-ladefehler")
                    .accessibilityFocused($fokus, equals: .leer)
                    .id("tag-leerstand")
            }
        }
        if let termin = plan.nächste {
            let zeit = Date(timeIntervalSince1970: TimeInterval(termin))
            Text("Nächste Wiederholung laut Geräteuhr ab " +
                 zeit.formatted(date: .abbreviated, time: .standard))
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityIdentifier("tag-naechster-termin")
        }
        if wiederholen && plan.freiesÜbenMöglich {
            Button("Jetzt frei üben") { wiederholen = false }
                .frame(minHeight: 44)
                .buttonStyle(.bordered)
                .accessibilityIdentifier("tag-frei")
        }
        if geladen && !plan.freiesÜbenMöglich && (!wiederholen || plan.ausserhalb == 0) {
            Button("Alle Fächer zeigen") { fach = nil }
                .frame(minHeight: 44)
                .buttonStyle(.bordered)
                .accessibilityIdentifier("tag-alle-faecher")
        }
        if wiederholen && plan.ausserhalb > 0 {
            Button {
                fach = nil
            } label: {
                Text(plan.ausserhalb == 1 ? "Ein fälliges Thema aus einem anderen Fach zeigen" :
                     "\(plan.ausserhalb) fällige Themen aus anderen Fächern zeigen")
                    .frame(minHeight: 44).multilineTextAlignment(.leading)
            }
            .buttonStyle(.bordered)
            .accessibilityIdentifier("tag-andere-faecher")
        }
    }

    private func liste(_ plan: Tagesauswahl, geladen: Bool) -> some View {
        let passend = plan.passend
        return ScrollViewReader { proxy in
            List {
                Section {
                    fachwahl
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
                if let gewählt = plan.gewählt {
                    Section(auswahl == gewählt.id ? "Dein Thema" : "Mein Vorschlag") {
                        vorschlag(gewählt).id("tag-oben")
                    }
                } else {
                    Section { leereAuswahl(plan, geladen: geladen) }
                }
                if passend.count > 1 {
                    Section("Ein anderes Thema wählen") {
                        ForEach(passend) { idee in
                            Button {
                                auswahl = idee.id
                                proxy.scrollTo("tag-oben", anchor: .top)
                                fokus = .thema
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
            // Der Filter ändert keine Wahl. Gibt es gerade keinen Treffer,
            // kommt das selbst ausgesuchte Thema beim freien Üben zurück.
            .onChange(of: plan.gewählt == nil) { _, leer in
                guard phase == .active, kurzweg == nil, besuch == nil else { return }
                if leer {
                    proxy.scrollTo("tag-leerstand", anchor: .center)
                    fokus = .leer
                } else {
                    proxy.scrollTo("tag-oben", anchor: .top)
                    fokus = .thema
                }
            }
        }
    }

    private func vorschlag(_ idee: Tagesidee) -> some View {
        let w = idee.weg
        return VStack(alignment: .leading, spacing: 14) {
            Text(w.frage.fach.titel).font(.callout)
            Text(w.frage.titel).font(.title2.bold()).accessibilityAddTraits(.isHeader)
                .accessibilityIdentifier("tag-ziel")
                .accessibilityFocused($fokus, equals: .thema)
            Text(idee.grund).accessibilityIdentifier("tag-grund")
            if let blick = idee.modulblick {
                Tageswahlhilfe(blick: blick).id(blick)
            }
            kurzaufgabe(w)
            if let kurz = idee.wiederaufnahme {
                weiterüben(w, kurz)
            }
            tagesfrist(idee.frist)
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
            if let hinweis = plan.hinweisZurFormfrist {
                Text(hinweis)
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
                    Text("Andere Aufgabe ab " + Date(timeIntervalSince1970: TimeInterval(t)).formatted(date: .abbreviated, time: .standard) +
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

    @ViewBuilder private func tagesfrist(_ frist: Tagesfrist) -> some View {
        if frist.fällig {
            Text("Das Tagesziel ist laut Geräteuhr wieder fällig.")
        } else if let t = frist.ab {
            Text("Tagesziel wiederholen ab " + Date(timeIntervalSince1970: TimeInterval(t)).formatted(date: .abbreviated, time: .standard))
        } else if frist.zeitOffen {
            Text("Die Zeit beim Tagesziel ist unklar. Du kannst frei üben.")
        }
    }

    private func rückblick(_ b: Tagesheft.Blatt, frist: Tagesfrist) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text(b.weg.frage.titel).font(.title2.bold())
                Text(b.status).accessibilityIdentifier("tag-stand")
                if b.angabe == nil && (frist.ab != nil || frist.zeitOffen) {
                    Text("Für die Wiederholung zählt deine frühere Einschätzung.")
                }
                tagesfrist(frist)
                Button("Zur Themenwahl") { beendet = nil }.frame(minHeight: 44)
                    .accessibilityIdentifier("tag-liste")
                kurzaufgabe(b.weg)
                andereWege(b.weg)
            }.frame(maxWidth: 680, alignment: .leading).padding()
        }
    }
}

@MainActor
private struct Tageswahlhilfe: View {
    let blick: Tagesidee.Modulblick
    @Environment(\.scenePhase) private var phase
    @State private var offen = false
    @AccessibilityFocusState private var frage: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Button {
                guard phase == .active else { return }
                offen.toggle()
            } label: {
                Label(offen ? "Hinweis zudecken" : "Meine letzte Wahl prüfen",
                      systemImage: offen ? "chevron.up" : "chevron.down")
                    .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
            }
            .buttonStyle(.bordered)
            .accessibilityIdentifier("tag-modul-taste")
            if offen && phase == .active {
                Text(blick.frage)
                    .font(.headline)
                    .accessibilityIdentifier("tag-modul-frage")
                    .accessibilityFocused($frage)
                    .onAppear { frage = true }
                Text("Damals gewählt · " + blick.wahl)
                    .accessibilityIdentifier("tag-modul-wahl")
                Text(blick.schritt)
                    .accessibilityIdentifier("tag-modul-hinweis")
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .privacySensitive()
        .onDisappear { offen = false }
        .onChange(of: phase) { _, neu in
            if neu != .active { offen = false }
        }
    }
}

@MainActor
private struct Tagesauftrag: View {
    let blatt: Tagesheft.Blatt
    let pause: () -> Void
    let senden: (Tagesheft.Schritt) -> Void
    private enum Abschluss {
        case pause, ablegen, angabe(Tagesheft.Angabe)

        var taste: String {
            switch self {
            case .pause: "Entwurf verwerfen und pausieren"
            case .ablegen: "Beenden"
            case .angabe: "Entwurf verwerfen und abschliessen"
            }
        }
    }
    @State private var notiz = Lernnotiz()
    @State private var abschluss: Abschluss?
    @State private var heftOffen = false
    @State private var tonstopp = 0
    @FocusState private var tastatur: Bool
    @Environment(\.scenePhase) private var phase
    @Environment(\.schreibrahmen) private var rahmen
    @AccessibilityFocusState private var lösung: Bool

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text(blatt.weg.frage.titel).font(.headline)
                Text(blatt.id.art.titel).font(.title.bold()).accessibilityAddTraits(.isHeader)
                if blatt.bekannt { Text("Dieser Auftrag war im Tagesheft schon einmal offen.") }
                Text(blatt.aufgabe).font(.title3).lineSpacing(4)
                    .accessibilityIdentifier("tag-aufgabe")
                Lesefenster(text: blatt.aufgabe, fach: blatt.weg.frage.fach, ort: "tagesziel")
                Zielton(text: blatt.aufgabe + (blatt.vergleich ? " … " + blatt.beispiel : ""),
                        fach: blatt.weg.frage.fach, freigegeben: true, stoppSignal: tonstopp, anfragen: {})
                Text("Du kannst laut erklären, schreiben oder zeichnen. Lass persönliche Angaben weg. Bei einer Pause bleibt die Aufgabe offen. Der Entwurf hier verschwindet.")
                    .font(.callout)
                Lernentwurf(notiz: $notiz, mitSchreibknopf: false, kopieAnzeigen: true, tastatur: $tastatur)
                schreibweg
                if blatt.vergleich {
                    vergleich
                } else {
                    Button("Mit einem Weg vergleichen") { senden(.vergleichen) }
                        .buttonStyle(.borderedProminent).frame(minHeight: 44)
                        .accessibilityIdentifier("tag-vergleichen")
                }
                Divider()
                Button("Ohne Angabe beenden") { anfragen(.ablegen) }
                    .frame(minHeight: 44).accessibilityIdentifier("tag-ablegen")
            }.frame(maxWidth: 680, alignment: .leading).padding()
        }
        .scrollDismissesKeyboard(.interactively)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Pause") { anfragen(.pause) }.accessibilityIdentifier("tag-pause")
            }
        }
        .alert(hatEntwurf ? "Diesen Entwurf verwerfen?" : "Dieses Tagesziel beenden?",
               isPresented: Binding(get: { abschluss != nil }, set: { if !$0 { abschluss = nil } }),
               presenting: abschluss) { wahl in
            Button("Weiterlernen", role: .cancel) { }.accessibilityIdentifier("tag-bleiben")
            Button(wahl.taste, role: .destructive) { abschliessen(wahl) }
                .accessibilityIdentifier("tag-beenden")
        } message: { _ in
            if hatEntwurf {
                Text("Der Text und die Zeichnung hier gehen verloren. Ein gesichertes Blatt im Schreibheft bleibt erhalten.")
            } else {
                Text("Es gibt keine Wertung. Du kannst die Aufgabe wieder wählen.")
            }
        }
        .onChange(of: phase) { _, neu in
            if neu != .active { abschluss = nil; tastatur = false }
        }
        .onChange(of: blatt.vergleich) { lösung = blatt.vergleich }
    }

    private var hatEntwurf: Bool { notiz.hatInhalt || notiz.skizze.kannVor }

    private func anfragen(_ wahl: Abschluss) {
        guard phase == .active, !heftOffen, abschluss == nil else { return }
        tastatur = false
        tonstopp += 1
        if case .ablegen = wahl { abschluss = wahl }
        else if hatEntwurf { abschluss = wahl }
        else { abschliessen(wahl) }
    }

    private func abschliessen(_ wahl: Abschluss) {
        guard phase == .active, !heftOffen else { return }
        switch wahl {
        case .pause: pause()
        case .ablegen: senden(.ablegen)
        case .angabe(let wert): senden(.einschätzen(wert))
        }
    }

    @ViewBuilder private var schreibweg: some View {
        if let rahmen, rahmen.kanton == blatt.id.ort, rahmen.klasse == blatt.weg.frage.klasse {
            let leer = notiz.text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            Text("Nur Text kannst du im Schreibheft sichern. Es gibt dort ein Blatt pro Bildprofil. Wer dein Profil öffnet, kann es lesen.")
                .font(.callout)
            Button {
                guard phase == .active, abschluss == nil else { return }
                tastatur = false
                tonstopp += 1
                heftOffen = true
            } label: {
                Label(leer ? "Im Schreibheft nachsehen" : "Text ins Schreibheft mitnehmen",
                      systemImage: "square.and.pencil").frame(minHeight: 44)
            }
            .buttonStyle(.bordered)
            .accessibilityIdentifier("tag-schreibheft")
            .sheet(isPresented: $heftOffen) {
                SchreibheftView(rahmen: rahmen, code: "Schreibheft", text: leer ? "" : notiz.text) { wert in
                    guard phase == .active, heftOffen, abschluss == nil, blatt.ende == nil,
                          self.rahmen?.profil == rahmen.profil, self.rahmen?.kanton == blatt.id.ort,
                          self.rahmen?.klasse == blatt.weg.frage.klasse else { return false }
                    notiz.text = wert
                    return true
                }
            }
        }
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
                Button(wert.text) { anfragen(.angabe(wert)) }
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
                            Text((e.id == "station" ? "Gerätezeit der Kontrollfrage · " : "Gerätezeit · ") + Date(timeIntervalSince1970: TimeInterval(e.zeit)).formatted())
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

@MainActor
struct Denkbericht: View {
    let buch: Denkbuch

    var body: some View {
        if !buch.belege.isEmpty {
            DisclosureGroup(buch.berichtstitel) {
                Text(buch.berichtszahlen)
                    .accessibilityIdentifier("denk-bericht-anzahl")
                Text(buch.berichtsumfang)
                Text("Die Selbsteinschätzung stammt vom Kind. Ursache, Hören und eigenes Vorgehen bleiben offen. Eine Wiederholung enthält dieselben Fragen.")
                ForEach(Array(buch.berichtsauszug.reversed().enumerated()), id: \.offset) { _, b in
                    Text(Date(timeIntervalSince1970: TimeInterval(b.zeit)).formatted())
                    Text(b.bericht)
                }
            }
        }
    }
}

@MainActor
struct DenkwegeView: View {
    let heft: Lernreise
    let beschäftigt, verfügbar: Bool
    let senden: (Denkkennung, Denkaktion) -> Void
    let ausStation: Bool
    let ausKompass: Bool
    @State private var gebiet: Denkgebiet?
    @State private var rückblick: Denkkennung?
    @State private var verdeckt: Denkkennung?
    @State private var zeitHinweis: Denkkennung?
    @Environment(\.dismiss) private var schliessen
    @Environment(\.scenePhase) private var phase

    init(heft: Lernreise, beschäftigt: Bool, verfügbar: Bool, start: Denkkennung? = nil,
         ausStation: Bool = false, ausKompass: Bool = false,
         senden: @escaping (Denkkennung, Denkaktion) -> Void) {
        self.ausStation = ausStation
        self.ausKompass = ausKompass
        self.heft = heft
        self.beschäftigt = beschäftigt
        self.verfügbar = verfügbar
        self.senden = senden
        _gebiet = State(initialValue: start?.gebiet)
    }

    private func stand(_ g: Denkgebiet) -> Denkkennung {
        heft.denkbuch.kennung(g, ort: heft.kanton.rawValue, klasse: heft.stufe)
    }

    private func nachPause(_ id: Denkkennung, sicher: Bool, fällig: Bool) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text(sicher ? "Noch einmal üben" : "Zeitabstand unklar").font(.title.bold()).accessibilityAddTraits(.isHeader)
                if !fällig || zeitHinweis == id {
                    Text("Die Uhrzeit hat sich geändert. Prüfe die Gerätezeit. Deine bisherigen Einträge bleiben verdeckt.")
                        .accessibilityIdentifier("denk-zeit")
                } else {
                    Text("Du kannst die drei Aufgaben erneut ausprobieren. Deine bisherigen Einträge bleiben zuerst verdeckt.")
                }
                Button {
                    guard heft.denkbuch.wiederholungFällig(id, jetzt: Int64(Date().timeIntervalSince1970)) else {
                        verdeckt = id
                        zeitHinweis = id
                        return
                    }
                    zeitHinweis = nil
                    senden(id, .nochmals)
                } label: {
                    Label("Ohne Rückblick beginnen", systemImage: "arrow.clockwise")
                        .frame(maxWidth: .infinity, minHeight: 44)
                }.buttonStyle(.borderedProminent).accessibilityIdentifier("denk-neu").disabled(!fällig)
                Button { rückblick = id } label: {
                    Label("Früheren Versuch ansehen", systemImage: "book")
                        .frame(maxWidth: .infinity, minHeight: 44)
                }.buttonStyle(.bordered).accessibilityIdentifier("denk-rueckblick")
                Text("Du entscheidest. Es gibt keine Note.").font(.callout)
            }.padding().frame(maxWidth: 680)
        }
    }

    private var auswahl: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text("Eine Idee, drei Versuche").font(.title2.bold()).accessibilityAddTraits(.isHeader)
                Text("Du entscheidest, womit du anfängst. Als Nächstes siehst du die Idee in einer anderen Aufgabe. Wie du gedacht hast, weisst du selbst am besten.")
                ForEach(Denkgebiet.allCases, id: \.self) { g in
                    let id = stand(g)
                    let fertig = heft.denkbuch.fertig(id)
                    let zahl = id.schritt + (id.abgegeben ? 1 : 0)
                    let ort = fertig ? "Rückblick und Wiederholung" : "\(zahl) von 3 abgegeben"
                    Button {
                        rückblick = nil
                        verdeckt = nil
                        zeitHinweis = nil
                        gebiet = g
                    } label: {
                        HStack {
                            VStack(alignment: .leading, spacing: 5) {
                                Text(g.titel).font(.headline)
                                Text(ort).font(.callout)
                            }
                            Spacer()
                            Image(systemName: "chevron.right")
                        }
                        .multilineTextAlignment(.leading).padding(8).frame(minHeight: 52)
                    }.buttonStyle(.bordered).accessibilityLabel(g.titel).accessibilityValue(ort)
                }
                Text("Im Reisebuch siehst du, was du gewählt oder offengelassen hast. Dort steht auch, welche Tipps du bis zur Abgabe geöffnet hast. Beim zusätzlichen Beispiel bleibt deine Wahl auf diesem Bildschirm.")
                    .font(.callout)
            }.padding().frame(maxWidth: 680)
        }
    }

    var body: some View {
        NavigationStack {
            Group {
                if !verfügbar {
                    Text("Deine letzte Änderung konnte nicht bestätigt werden. Schliesse diese Seite und prüfe den Hinweis im Reiseheft.").padding()
                } else if let g = gebiet {
                    let id = stand(g)
                    TimelineView(.periodic(from: .now, by: 30)) { uhr in
                        if Int64(uhr.date.timeIntervalSince1970) < heft.denkbuch.letzteZeit(id) {
                            Text("Die Uhr zeigt eine frühere Zeit als beim letzten Versuch. Prüfe die Gerätezeit.").padding()
                        } else if rückblick != id && (verdeckt == id || heft.denkbuch.wiederholungFällig(id, jetzt: Int64(uhr.date.timeIntervalSince1970))) {
                            let zeit = Int64(uhr.date.timeIntervalSince1970)
                            nachPause(id, sicher: heft.denkbuch.frist(id, jetzt: zeit) != nil,
                                      fällig: heft.denkbuch.wiederholungFällig(id, jetzt: zeit))
                                .onAppear { verdeckt = id }
                        } else {
                            Denkseite(id: id, buch: heft.denkbuch, ausStation: ausStation, ausKompass: ausKompass,
                                      senden: { senden(id, $0) }, zurück: {
                                if ausStation || ausKompass { schliessen() } else { gebiet = nil }
                            })
                                .id("\(id.ort)-\(id.klasse)-\(g.rawValue)-\(id.lauf)-\(id.schritt)-\(id.abgegeben)")
                        }
                    }
                } else {
                    auswahl
                }
            }
            .disabled(beschäftigt || phase != .active)
            .navigationTitle(gebiet?.titel ?? "Noch einmal anders")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                if gebiet != nil && !ausStation && !ausKompass {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Themen") { gebiet = nil }.disabled(beschäftigt)
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(ausKompass ? "Zu meinen Themen" : (ausStation ? "Zur Station" : "Schliessen")) { schliessen() }.disabled(beschäftigt)
                        .accessibilityIdentifier("denk-schliessen")
                }
            }
        }
        .interactiveDismissDisabled(beschäftigt)
        .presentationDetents([.large])
    }
}

@MainActor
private struct Denkseite: View {
    let id: Denkkennung
    let buch: Denkbuch
    let ausStation, ausKompass: Bool
    let senden: (Denkaktion) -> Void
    let zurück: () -> Void
    @State private var auswahl: Int?
    @State private var offen = false
    @State private var beobachtet = false
    @Environment(\.scenePhase) private var phase
    @AccessibilityFocusState private var fokus: Bool
    private var a: Denkaufgabe { id.aufgabe }

    @State private var vortrag = Vorleseauftrag()
    @State private var stimme: String?
    @State private var fehlt = false
    @State private var gestartet: String?
    @State private var wartet: String?
    private var ansage: Denkansage? { buch.ansage(id, beobachtet: beobachtet) }
    @State private var extraOffen = false
    @State private var extraTipp = false
    @State private var schrittOffen = false
    @State private var schrittWahl: Int?
    @AccessibilityFocusState private var schrittFokus: Bool
    @AccessibilityFocusState private var beispielFokus: Bool
    @State private var extraWahl: Int?
    @State private var frühere: Denkkennung?
    @AccessibilityFocusState private var extraFokus: Bool

    private func bestätigen(_ aktion: Denkaktion) {
        stoppen()
        senden(aktion)
    }

    private func stoppen() {
        wartet = nil
        gestartet = nil
        vortrag.stoppe()
    }

    @ViewBuilder private func vorlesen(_ text: String?, _ titel: String, _ name: String) -> some View {
        if let stimme, let text, !text.isEmpty {
            Button {
                guard phase == .active, !vortrag.bearbeitet(text, stimmenID: stimme) else { return }
                fehlt = false
                gestartet = nil
                wartet = name
                vortrag.sprich(text, stimmenID: stimme, gestartet: {
                    wartet = nil
                    gestartet = name
                }, fehlt: {
                    wartet = nil
                    fehlt = true
                })
            } label: {
                Label(titel, systemImage: "speaker.wave.2")
                    .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading).contentShape(Rectangle())
            }
            .accessibilityIdentifier("denk-ton-" + name)
            if wartet == name || gestartet == name {
                if wartet == name { Text("Die Stimme wird vorbereitet …").font(.callout) }
                taste("Ton stoppen", aktion: stoppen).buttonStyle(.bordered)
                    .accessibilityIdentifier("denk-stopp-" + name)
            }
        }
    }

    private func wahl(_ nummer: Int?) -> some View {
        let aktiv = nummer.map { auswahl == $0 } ?? offen
        let titel = nummer.map { a.antworten[$0] } ?? "Ich lasse es offen"
        return Button {
            auswahl = nummer
            offen = nummer == nil
        } label: {
            HStack(spacing: 10) {
                Image(systemName: aktiv ? "checkmark.circle.fill" : "circle")
                Text(titel).multilineTextAlignment(.leading)
                Spacer()
            }.frame(maxWidth: .infinity, minHeight: 44)
        }
        .buttonStyle(.bordered)
        .accessibilityLabel(Text(nummer.flatMap { n -> String? in
            guard let t = ansage, t.antworten.indices.contains(n) else { return nil }
            return t.antworten[n]
        } ?? titel))
        .accessibilityAddTraits(aktiv ? .isSelected : [])
        .accessibilityIdentifier(nummer.map { "denk-wahl-" + String($0) } ?? "denk-offen")
    }

    private func taste(_ titel: String, aktion: @escaping () -> Void) -> some View {
        Button(action: aktion) {
            Text(titel).frame(maxWidth: .infinity, minHeight: 44).contentShape(Rectangle())
        }
    }

    @ViewBuilder private var hilfen: some View {
        if id.hilfen > 0 {
            let teile = ansage?.hilfen ?? []
            let texte = [a.tipp, a.teilschritt, a.weg]
            ForEach(teile.indices, id: \.self) { i in
                Text(texte[i]).font(i == 0 ? .headline : .body)
                    .accessibilityLabel(Text(teile[i]))
            }
            vorlesen(teile.joined(separator: " "), "Hilfe hören", "hilfe")
        }
        if id.hilfen < 3 {
            let titel = ["Tipp öffnen", "Einen Schritt zeigen", "Lösungsweg zeigen"][id.hilfen]
            taste(titel) { bestätigen(.hilfe) }
        }
    }

    private var frage: some View {
        VStack(alignment: .leading, spacing: 12) {
            if let vorher = buch.runde(id).last {
                Text(vorher.anschluss)
                    .padding(12).background(.indigo.opacity(0.10), in: RoundedRectangle(cornerRadius: 12))
            }
            if id.gebiet == .wasser && id.schritt == 0 && !beobachtet {
                Text(Denkansage.vermutung)
                vorlesen(ansage?.auftrag, "Auftrag hören", "frage")
                taste("Beobachtung ansehen") { beobachtet = true }.buttonStyle(.borderedProminent)
            } else {
                Text(a.frage).font(.title3.bold())
                    .accessibilityLabel(Text(ansage?.frageAmBildschirm ?? a.frage))
                if let wort = ansage?.wort, let reihe = ansage?.buchstaben {
                    Text(wort).font(.largeTitle.bold()).accessibilityLabel(Text(reihe))
                }
                Denkbild(id: id)
                vorlesen(ansage?.auftrag, "Aufgabe hören", "frage")
                hilfen
                vorlesen(ansage?.angebote, "Möglichkeiten hören", "wahl")
                ForEach(a.antworten.indices, id: \.self) { wahl($0) }
                wahl(nil)
                if auswahl != nil || offen {
                    Text(offen ? "Möchtest du die Frage offenlassen? Gib an, wie sicher du bei dieser Entscheidung bist. Es gibt keine Wertung." :
                         "Wie sicher fühlst du dich bei deiner Wahl?").font(.headline)
                    taste("Sicher abgeben") { bestätigen(.antwort(auswahl, sicher: true)) }
                        .buttonStyle(.borderedProminent)
                    taste("Unsicher abgeben") { bestätigen(.antwort(auswahl, sicher: false)) }
                        .buttonStyle(.bordered).accessibilityIdentifier("denk-unsicher")
                }
            }
        }
    }

    private func frühereAufgabe(_ blatt: Denkvergleich) -> some View {
        let nr = blatt.id.schritt + 1
        return DisclosureGroup(isExpanded: Binding(get: { frühere == blatt.id }, set: { auf in
            stoppen()
            frühere = auf ? blatt.id : nil
        })) {
            VStack(alignment: .leading, spacing: 10) {
                Text(blatt.id.aufgabe.frage).font(.headline)
                Text(blatt.wahl)
                Text(blatt.text)
                Text(blatt.id.aufgabe.auftrag)
                Denkbild(id: blatt.id)
                vorlesen(blatt.ansage, "Aufgabe \(nr) und Rückmeldung hören", "alt-\(nr)")
            }.frame(maxWidth: .infinity, alignment: .leading)
        } label: {
            Text("Aufgabe \(nr) mit Rückmeldung ansehen").frame(minHeight: 44)
        }
    }

    private func klappe(_ titel: String, symbol: String, kennung: String, offen: Bool,
                        aktion: @escaping () -> Void) -> some View {
        Button(action: aktion) {
            HStack(spacing: 12) {
                Label(titel, systemImage: symbol).font(.headline).multilineTextAlignment(.leading)
                Spacer(minLength: 4)
                Image(systemName: offen ? "chevron.up" : "chevron.down")
                    .foregroundStyle(Color.accentColor).accessibilityHidden(true)
            }
            .frame(maxWidth: .infinity, minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text(titel))
        .accessibilityValue(Text(offen ? "Geöffnet" : "Geschlossen"))
        .accessibilityIdentifier(kennung)
    }

    private func schrittSchliessen() {
        schrittOffen = false
        schrittWahl = nil
    }

    @ViewBuilder private func zwischenschritt(_ s: Denkbeispiel.Zwischenschritt, scroll: ScrollViewProxy) -> some View {
        klappe("Einen Schritt ausprobieren", symbol: "square.on.square",
               kennung: "denk-schritt-oeffnen", offen: schrittOffen) {
            stoppen()
            if schrittOffen { schrittSchliessen() } else { schrittOffen = true }
        }
        if schrittOffen {
            VStack(alignment: .leading, spacing: 12) {
                Text(s.frage).font(.headline)
                    .accessibilityIdentifier("denk-schritt-frage")
                vorlesen(s.ansage, "Zwischenschritt und Möglichkeiten hören", "schritt")
                ForEach(s.antworten.indices, id: \.self) { i in
                    Button {
                        stoppen()
                        if schrittWahl == i { schrittFokus = true }
                        schrittWahl = i
                    } label: {
                        Label(s.antworten[i], systemImage: schrittWahl == i ? "record.circle" : "circle")
                            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                            .multilineTextAlignment(.leading)
                    }
                    .buttonStyle(.bordered)
                    .accessibilityLabel(Text(s.wahlansagen[i]))
                    .accessibilityAddTraits(schrittWahl == i ? .isSelected : [])
                    .accessibilityIdentifier("denk-schritt-wahl-\(i)")
                }
                if let text = s.rückmeldung(schrittWahl) {
                    Text(text).accessibilityFocused($schrittFokus)
                        .accessibilityIdentifier("denk-schritt-grund")
                    vorlesen(text, "Hinweis zum Zwischenschritt hören", "schrittvergleich")
                }
                taste("Zurück zum Beispiel") {
                    stoppen()
                    schrittSchliessen()
                    scroll.scrollTo("denk-extra-frage", anchor: .top)
                    beispielFokus = true
                }
                .accessibilityIdentifier("denk-schritt-zurueck")
            }
            .padding(.leading, 8)
            .onChange(of: schrittWahl) {
                if schrittWahl != nil { schrittFokus = true }
            }
        }
    }

    @ViewBuilder private func ausprobieren(_ x: Denkbeispiel, scroll: ScrollViewProxy) -> some View {
        klappe("Ein neues Beispiel ausprobieren", symbol: "lightbulb",
               kennung: "denk-extra-oeffnen", offen: extraOffen) {
            stoppen()
            extraOffen.toggle()
            if !extraOffen {
                schrittSchliessen()
                extraWahl = nil
                extraTipp = false
            }
        }
        if extraOffen {
            VStack(alignment: .leading, spacing: 12) {
                Text(x.grund)
                Text("Probiere jede Möglichkeit aus. Deine Wahl hier wird nicht gespeichert.").font(.callout)
                Text(x.frage).font(.headline).accessibilityFocused($beispielFokus)
                    .accessibilityIdentifier("denk-extra-frage").id("denk-extra-frage")
                if schrittOffen {
                    vorlesen(x.grund + " " + x.frage, "Beispielfrage hören", "beispielfrage")
                } else {
                    vorlesen(x.ansage, "Beispiel und Möglichkeiten hören", "extra")
                }
                if extraTipp {
                    Text(x.tipp)
                    vorlesen(x.tipp, "Diesen Tipp hören", "extratipp")
                } else {
                    taste("Tipp zum Beispiel") {
                        stoppen()
                        extraTipp = true
                    }
                }
                zwischenschritt(x.schritt, scroll: scroll)
                if !schrittOffen {
                    ForEach(x.antworten.indices, id: \.self) { i in
                        Button {
                            stoppen()
                            if extraWahl == i { extraFokus = true }
                            extraWahl = i
                        } label: {
                            Label(x.antworten[i], systemImage: extraWahl == i ? "record.circle" : "circle")
                                .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                                .multilineTextAlignment(.leading)
                        }.buttonStyle(.bordered)
                            .accessibilityLabel(Text(x.wahlansagen[i]))
                            .accessibilityAddTraits(extraWahl == i ? .isSelected : [])
                            .accessibilityIdentifier("denk-extra-\(i)")
                    }
                    if let text = x.rückmeldung(extraWahl) {
                        Text(text).accessibilityFocused($extraFokus).accessibilityIdentifier("denk-extra-vergleich")
                        vorlesen(text, "Vergleich hören", "extravergleich")
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .onChange(of: extraWahl) {
                if extraWahl != nil { extraFokus = true }
            }
        }
    }

    @ViewBuilder private func ergebnis(_ beleg: Denkbeleg, scroll: ScrollViewProxy) -> some View {
        Text("Deine Rückmeldung " + beleg.text)
            .padding().background(.teal.opacity(0.10), in: RoundedRectangle(cornerRadius: 14))
        vorlesen(ansage?.rückmeldung, "Rückmeldung hören", "beleg")
        Text(a.frage).accessibilityLabel(Text(ansage?.frageAmBildschirm ?? a.frage))
        if let i = beleg.wahl { Text("Deine Wahl · " + a.antworten[i]).font(.headline) }
        Text("Zum Ausprobieren").font(.headline)
        Text(a.auftrag)
        Denkbild(id: id)
        if buch.fertig(id) {
            if id.gebiet == .wasser {
                Text("Vergleiche deine Vermutung mit der Beobachtung. Wie würdest du deine Regel jetzt formulieren?")
            }
            if let beispiel = buch.beispiel(id) { ausprobieren(beispiel, scroll: scroll) }
            ForEach(buch.rückblick(id)) { blatt in frühereAufgabe(blatt) }
            TimelineView(.periodic(from: .now, by: 30)) { uhr in
                let jetzt = Int64(uhr.date.timeIntervalSince1970)
                if let termin = buch.frist(id, jetzt: jetzt) {
                    Text("Nach einem Tag kannst du dieselben drei Aufgaben wiederholen. Die Uhr des Geräts bestimmt den Zeitpunkt.")
                    if jetzt >= termin {
                        taste("Nach der Pause wiederholen") { bestätigen(.nochmals) }.buttonStyle(.bordered)
                    } else {
                        Text("Wieder ab " + Date(timeIntervalSince1970: Double(termin)).formatted(date: .abbreviated, time: .standard))
                    }
                } else {
                    Text("Die Zeit ist unklar. Du kannst die drei Aufgaben im Rückblick ansehen.")
                    if let ab = buch.termin(id), jetzt >= ab {
                        taste("Erneut ausprobieren") { bestätigen(.nochmals) }.buttonStyle(.bordered)
                    }
                }
            }
            taste(ausKompass ? "Zurück zu meinen Themen" : (ausStation ? "Zurück zum Stationsblatt" : "Zur Übersicht"), aktion: zurück).buttonStyle(.borderedProminent)
        } else {
            taste("Anders probieren") { bestätigen(.weiter) }.buttonStyle(.borderedProminent)
                .accessibilityIdentifier("denk-weiter")
        }
    }

    var body: some View {
        ScrollViewReader { scroll in
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text("Runde \(id.lauf) · Aufgabe \(id.schritt + 1) von 3")
                        .font(.headline).foregroundStyle(.secondary)
                        .accessibilityAddTraits(.isHeader).accessibilityFocused($fokus)
                        .accessibilityIdentifier("denk-stand")
                    if fehlt {
                        Text("Gerade ist kein Ton verfügbar. Alle Aufgaben und Hinweise sind auch als Text da.")
                            .font(.callout).accessibilityIdentifier("denk-ton-fehlt")
                    }
                    if id.abgegeben, let b = buch.runde(id).last { ergebnis(b, scroll: scroll) }
                    else { frage }
                }.padding().frame(maxWidth: 680, alignment: .leading)
            }
        }
        .onAppear { fokus = true }
        .task {
            let id = await vortrag.stimme(für: ["de-CH", "de-DE"])
            guard !Task.isCancelled else { return }
            stimme = id
            fehlt = id == nil
        }
        .privacySensitive()
        .opacity(phase == .active ? 1 : 0)
        .accessibilityHidden(phase != .active)
        .onDisappear { stoppen() }
        .onChange(of: beobachtet) { stoppen() }
        .onChange(of: id) { stoppen() }
        .onChange(of: phase) {
            if phase != .active {
                stoppen()
                auswahl = nil
                offen = false
                extraWahl = nil
                extraOffen = false
                extraTipp = false
                schrittSchliessen()
                frühere = nil
            }
        }
    }
}

/// Zum Ausprobieren. Markierungen sind flüchtig und lösen keine Abgabe aus.
@MainActor
private struct Denkbild: View {
    let id: Denkkennung
    @State private var marken = Set<Int>()
    @State private var hunderter = 0
    @State private var einer = 0
    @State private var probe = 0
    @State private var zeigeWortteil = false
    private var schritt: Int { id.schritt }

    init(id: Denkkennung) {
        self.id = id
        if id.abgegeben && id.gebiet == .stelle && id.schritt == 0 {
            _hunderter = State(initialValue: 3)
            _einer = State(initialValue: 4)
        }
    }

    private func punkte(_ plätze: Range<Int>) -> some View {
        HStack(spacing: 1) {
            ForEach(plätze, id: \.self) { n in
                if schritt == 2 && [2, 6, 9].contains(n) {
                    Circle().strokeBorder(.secondary, style: StrokeStyle(lineWidth: 2, dash: [3]))
                        .frame(width: 32, height: 32).frame(width: 44, height: 44)
                        .accessibilityElement().accessibilityLabel("Leer")
                } else {
                    Button {
                        if !marken.insert(n).inserted { marken.remove(n) }
                    } label: {
                        Circle().fill(.indigo).frame(width: 34, height: 34)
                            .overlay { if marken.contains(n) { Image(systemName: "checkmark").foregroundStyle(.white) } }
                            .frame(width: 44, height: 44).contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Plättchen")
                    .accessibilityValue(marken.contains(n) ? "markiert" : "frei")
                }
            }
        }
    }

    private var zählen: some View {
        VStack(alignment: .leading) {
            Text("Tippe beim Zählen auf jedes Plättchen. Tippe nochmals, um den Haken wegzunehmen.").font(.callout)
            if id.abgegeben {
                Text("Neu markiert · " + String(marken.count)).font(.headline)
                Button("Alle Haken entfernen") { marken.removeAll() }.disabled(marken.isEmpty)
            }
            Group {
                VStack(alignment: .leading, spacing: 3) {
                    switch schritt {
                    case 0:
                        ViewThatFits(in: .horizontal) {
                            punkte(0..<7).fixedSize()
                            VStack(alignment: .leading) {
                                punkte(0..<5)
                                punkte(5..<7)
                            }
                        }
                    case 1:
                        punkte(0..<4)
                        punkte(4..<7)
                    default:
                        punkte(0..<5)
                        punkte(5..<10)
                    }
                }
            }
        }
    }

    private func material(_ titel: String, _ anzahl: Int, _ gross: Bool) -> some View {
        VStack(alignment: .leading) {
            Text(titel).font(.headline)
            HStack(spacing: 5) {
                if anzahl == 0 { Text("leer").foregroundStyle(.secondary) }
                ForEach(0..<anzahl, id: \.self) { _ in
                    if gross {
                        VStack(spacing: 1) {
                            ForEach(0..<10, id: \.self) { _ in
                                HStack(spacing: 1) {
                                    ForEach(0..<10, id: \.self) { _ in
                                        Rectangle().fill(.indigo).frame(width: 3, height: 3)
                                    }
                                }
                            }
                        }
                    } else {
                        Rectangle().fill(.teal).frame(width: 9, height: 9)
                    }
                }
            }.frame(minHeight: 40)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(anzahl) \(titel)")
    }

    private var legen: some View {
        VStack(alignment: .leading) {
            if schritt == 0 {
                if id.abgegeben { Text("Das Beispiel ist neu gelegt. Verändere die Anzahl und lies die Zahl.") }
                Stepper("Hunderter legen", value: $hunderter, in: 0...5)
                    .accessibilityValue(String(hunderter))
                material("Hunderter", hunderter, true)
                material("Zehner", 0, false)
                Stepper("Einer legen", value: $einer, in: 0...5)
                    .accessibilityValue(String(einer))
                material("Einer", einer, false)
                if id.abgegeben {
                    Text("Jetzt gelegt · " + String(hunderter * 100 + einer)).font(.title2.bold())
                    Button("Beispiel wiederherstellen") {
                        hunderter = 3
                        einer = 4
                    }
                }
                Text("Die App vergleicht nur die gewählte Zahl.").font(.callout)
            } else if schritt == 1 {
                material("Einer", 4, false)
                material("Hunderter", 3, true)
            } else {
                material("Hunderter", 5, true)
                material("Zehner", 0, false)
                material("Einer", 2, false)
            }
        }
    }

    private func streifen(_ länge: Int, _ teile: Int) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("\(länge) cm · \(teile) gleiche Teile")
            GeometryReader { platz in
                HStack(spacing: 0) {
                    ForEach(0..<teile, id: \.self) { n in
                        Rectangle().fill(n == 0 ? Color.indigo : Color.indigo.opacity(0.08))
                            .overlay { Rectangle().strokeBorder(.primary) }
                    }
                }.frame(width: platz.size.width * CGFloat(länge) / 25)
            }.frame(height: 34)
        }.accessibilityElement(children: .combine)
    }

    private var waage: some View {
        VStack(spacing: 0) {
            HStack(alignment: .bottom) {
                Text("12").frame(maxWidth: .infinity).padding(.vertical, 9)
                    .background(.indigo.opacity(0.13), in: RoundedRectangle(cornerRadius: 9))
                Text("5 + ?").frame(maxWidth: .infinity).padding(.vertical, 9)
                    .background(.teal.opacity(0.13), in: RoundedRectangle(cornerRadius: 9))
            }
            Rectangle().frame(height: 4)
            Image(systemName: "triangle.fill").font(.title)
        }.font(.title.bold()).accessibilityElement(children: .ignore)
            .accessibilityLabel("Waage im Gleichgewicht. Links zwölf, rechts fünf und ein Beutel.")
    }

    @ViewBuilder var body: some View {
        switch id.gebiet {
        case .menge: zählen
        case .stelle: legen
        case .gleich:
            if schritt == 1 && (!id.abgegeben || probe == 0) { waage }
            if let text = id.waagenprobe(probe) {
                VStack(alignment: .leading, spacing: 10) {
                    Stepper(value: $probe, in: 0...(schritt == 1 ? 5 : 20)) {
                        Text((schritt == 1 ? "Auf jeder Seite wegnehmen · " : "Im Kästchen · ") + String(probe))
                    }.accessibilityValue(String(probe))
                    Text(text).accessibilityIdentifier("denk-gleich-probe")
                    if schritt != 1 {
                        ForEach(id.aufgabe.antworten, id: \.self) { zahl in
                            Button(zahl + " einsetzen") { probe = Int(zahl) ?? 0 }
                                .frame(minHeight: 44)
                        }
                    }
                }
            }
        case .bruch:
            streifen([25, 15, 12][schritt], schritt == 0 ? 5 : 3)
            streifen(25, schritt == 0 ? 3 : 5)
            Text("Vergleiche jeweils das erste, ausgefüllte Stück.").font(.callout)
        case .schleife:
            VStack(alignment: .leading) {
                Text(schritt == 2 ? "2 Runden" : "3 Runden").font(.headline)
                Text(schritt == 2 ? "Klatschen → Stampfen" : "Schritt → Drehung")
                    .font(.title2).padding().overlay { RoundedRectangle(cornerRadius: 12).stroke(.indigo, lineWidth: 2) }
                if !id.befehle.isEmpty {
                    let befehle = id.befehle
                    Stepper("Befehle anzeigen", value: $probe, in: 0...befehle.count)
                        .accessibilityValue(String(probe))
                    ForEach(0..<min(probe, befehle.count), id: \.self) { i in
                        Text("Runde \(i / 2 + 1) · Befehl \(i + 1) · " + befehle[i])
                    }
                }
            }
        case .wasser:
            if schritt == 1 {
                VStack(spacing: 0) {
                    Text("Holzplatte").padding(6).background(.orange.opacity(0.24))
                    Rectangle().fill(.blue).frame(height: 3)
                    Text("Glaskugel").padding(.top, 30).padding(.bottom, 5)
                        .frame(maxWidth: .infinity).background(.cyan.opacity(0.15))
                }.accessibilityElement(children: .ignore)
                    .accessibilityLabel("Holzplatte an der Wasseroberfläche, Glaskugel am Boden.")
            }
        case .laut:
            if id.abgegeben {
                if schritt == 0 {
                    Stepper("Für jeden Laut einen Stein legen", value: $probe, in: 0...6)
                        .accessibilityValue(String(probe))
                    HStack(spacing: 6) {
                        ForEach(0..<probe, id: \.self) { _ in
                            Circle().fill(.indigo).frame(width: 24, height: 24)
                        }
                    }.accessibilityElement(children: .ignore).accessibilityLabel("\(probe) Steine")
                    Text("Zum Vergleichen · Sch – a – l").font(.headline)
                } else {
                    Toggle("Nur die gesuchte Gruppe zeigen", isOn: $zeigeWortteil)
                    Text(schritt == 1 ? (zeigeWortteil ? "Sch…" : "Schumo") : (zeigeWortteil ? "…sch" : "Fisch"))
                        .font(.largeTitle.bold())
                        .accessibilityLabel(zeigeWortteil ? "S, C, H" : (schritt == 1 ? "Schumo" : "Fisch"))
                }
            }
        }
    }
}

@MainActor
struct Abschnittstaste: View {
    let weg: Lektionsweg
    let id: String
    let öffnen: () -> Void

    var body: some View {
        Button(action: öffnen) {
            Label("Im Abschnitt üben · " + weg.abschnitt.titel, systemImage: "signpost.right")
                .multilineTextAlignment(.leading).frame(minHeight: 44)
        }
        .accessibilityHint("Zeigt vier Übungsaufgaben zum ganzen Abschnitt. Dort können auch andere Themen vorkommen.")
        .accessibilityIdentifier(id)
    }
}
