import Combine
import InputKit
import PencilKit
import SwiftUI
import TaskEngine

private extension View {
    /// Nur ein bereits freigegebenes Schreibheft übernimmt die Klasse des
    /// Materials. Bildprofil, Kanton und Zugang zum Lektionscheck bleiben gleich.
    func schreibklasse(_ klasse: Int) -> some View {
        transformEnvironment(\.schreibrahmen) { rahmen in
            guard let bisher = rahmen, bisher.klasse != klasse else { return }
            rahmen = Schreibrahmen(kanton: bisher.kanton, klasse: klasse, profil: bisher.profil)
        }
    }
}

enum Lernstart: Identifiable {
    case bibliothek, suche, zusammenleben, hörwahl
    case atelier(Atelierplan.Ziel)
    case aufgabe(Lernlektion)
    case wiedersehen(Lektionsheft.Eintrag)
    case lernweg(Lektionsweg)

    var id: String {
        switch self {
        case .atelier(let z): "atelier-\(z.klasse)-\(z.reihe)-\(z.stelle)-\(z.stand)"
        case .bibliothek: "bibliothek"
        case .hörwahl: "hörwahl"
        case .suche: "frage"
        case .zusammenleben: "zusammenleben"
        case .aufgabe(let l): l.id
        case .lernweg(let w): "weg-" + w.lektion.id
        case .wiedersehen(let e): "wieder-\(e.id)"
        }
    }
}

/// Ein eigenes Fenster hält die offene Spielkarte, ihre Wahl und den
/// Scrollstand im Heft intakt. Kein Zugriff auf die Bewertung der Karte.
@MainActor
struct LernmaterialView: View {
    @Environment(\.scenePhase) private var phase
    let start: Lernstart
    let kanton: Reisekanton
    @State private var stufe: Int

    init(start: Lernstart, kanton: Reisekanton, stufe: Int) {
        self.start = start
        self.kanton = kanton
        _stufe = State(initialValue: stufe)
    }

    var body: some View {
        NavigationStack {
            switch start {
            case .atelier(let z):
                if let fall = z.fall, z.klasse == stufe, z.ort == kanton {
                    Atelierserie(reihe: [fall], thema: z.reihe, start: z)
                }
            case .bibliothek: katalog
            case .hörwahl: hörwahl
            case .suche: LernsucheView(kanton: kanton, stufe: stufe)
            case .zusammenleben:
                Themenliste(fach: .bne, stufe: stufe, kanton: kanton,
                             lektionen: Lernmaterial.fachthemen(fach: .bne, stufe: stufe, kanton: kanton))
            case .aufgabe(let l): LernlektionView(lektion: l)
            case .lernweg(let w): LernlektionView(lektion: w.lektion, einstieg: w.einstieg, lernweg: w)
            case .wiedersehen(let e):
                LernlektionView(lektion: e.lektion, einstieg: e.angabe.einstieg)
            }
        }
        .schreibklasse(stufe)
        .fontDesign(.rounded)
        .accessibilityHidden(phase != .active)
        .overlay {
            if phase != .active {
                Color(uiColor: .systemBackground).ignoresSafeArea()
            }
        }
    }

    @ViewBuilder private var hörwahl: some View {
        if let auswahl = Hörwahl(kanton: kanton, stufe: stufe) {
            Hörmenü(auswahl).id(kanton.rawValue + String(stufe))
        } else {
            Text("Wähle eine Klasse von eins bis sechs.")
        }
    }

    private var katalog: some View {
        List {
            Section {
                Picker("Im Lernmaterial blättern", selection: $stufe) {
                    ForEach(1...6, id: \.self) { zahl in
                        Text("\(zahl). Klasse").tag(zahl)
                    }
                }.pickerStyle(.menu).accessibilityIdentifier("lernen-klasse")
            } header: {
                Text("Lernmaterial · \(kanton.rawValue)")
            } footer: {
                Text("Du kannst eine andere Klasse anschauen. Deine Aufgaben bleiben gleich.")
            }
            NavigationLink {
                LernsucheView(kanton: kanton, stufe: stufe)
            } label: {
                Label("Stell eine Frage", systemImage: "magnifyingglass")
                    .font(.headline).frame(minHeight: 44)
            }.accessibilityIdentifier("lernen-suche")
            NavigationLink {
                hörwahl
            } label: {
                Label("Fächer hören", systemImage: "headphones")
                    .font(.headline).frame(minHeight: 44)
            }.accessibilityIdentifier("lernen-hoerwahl")
            Section("Wähle ein Fach") {
                ForEach(kanton.fächer(stufe: stufe), id: \.self) { fach in
                    fachZeile(fach)
                }
            }
        }
        .navigationTitle("Lernen mit Beispielen")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func fachZeile(_ fach: Reisefach) -> some View {
        let themen = Lernmaterial.fachthemen(fach: fach, stufe: stufe, kanton: kanton)
        return NavigationLink {
            Themenliste(fach: fach, stufe: stufe, kanton: kanton, lektionen: themen)
        } label: {
            HStack(spacing: 16) {
                Fachbild(fach: fach)
                VStack(alignment: .leading, spacing: 4) {
                    Text(fach.titel).font(.headline)
                    Text("\(themen.count) Themen").font(.subheadline).foregroundStyle(.secondary)
                }
            }.padding(.vertical, 4)
        }
        .accessibilityIdentifier("lernen-fach-" + fach.rawValue)
    }
}

private struct Fachbild: View {
    let fach: Reisefach
    var body: some View {
        Image(systemName: fach.symbol)
            .font(.title2.bold()).frame(width: 50, height: 50)
            .background(fach.farbe.opacity(0.2), in: RoundedRectangle(cornerRadius: 16))
            .accessibilityHidden(true)
    }
}

struct Heftzeilen: View {
    let kanton: Reisekanton
    let stufe: Int
    let fach: Reisefach

    var body: some View {
        ForEach(Heftfrage.liste(kanton, stufe: stufe, fach: fach)) { eintrag in
            Heftziel(eintrag: eintrag)
        }
    }
}

struct Heftziel: View {
    let eintrag: Heftfrage

    var body: some View {
        NavigationLink {
            LernlektionView(lektion: eintrag.lektion, einstieg: .mitmachen, aussageOffen: true)
        } label: {
            VStack(alignment: .leading, spacing: 6) {
                Text(eintrag.code).font(.subheadline.bold())
                Text(eintrag.frage).fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, minHeight: 48, alignment: .leading)
            .contentShape(Rectangle())
        }
        .accessibilityLabel(Text(eintrag.code + ". " + eintrag.lektion.sprechtext(eintrag.frage)))
        .accessibilityHint("Frage öffnen und einen Tipp holen")
        .accessibilityIdentifier("fragenwahl-" + eintrag.id)
    }
}

private struct Themenliste: View {
    let fach: Reisefach
    let stufe: Int
    let kanton: Reisekanton
    let lektionen: [Lernlektion]
    @State private var fragenOffen = false

    var body: some View {
        List {
            Section("Lernweg") {
                NavigationLink {
                    LernpfadView(fach: fach, stufe: stufe, kanton: kanton)
                } label: {
                    Label("Wo fange ich an?", systemImage: "map").frame(minHeight: 44)
                }.accessibilityIdentifier("lernen-pfad-" + fach.rawValue)
                Button { fragenOffen.toggle() } label: {
                    Label("Eine Frage ausprobieren", systemImage: fragenOffen ? "chevron.up" : "chevron.down")
                        .frame(minHeight: 44)
                }.accessibilityIdentifier("fragenwahl-liste")
                    .accessibilityValue(fragenOffen ? "Geöffnet" : "Geschlossen")
                if fragenOffen {
                    Heftzeilen(kanton: kanton, stufe: stufe, fach: fach)
                }
                if let serie = Sprachmittlung.angebot(fach, klasse: stufe, kanton: kanton),
                   let start = Nachrichtenrunde(serie) {
                    NavigationLink { SprachmittlungView(start) } label: {
                        Label("Hören und weitergeben · " + serie.titel, systemImage: "ear")
                            .frame(minHeight: 44)
                    }.accessibilityIdentifier("lernen-post-" + serie.id)
                }
                if let praxis = Praxisangebot.auswahl(kanton, klasse: stufe).first(where: { $0.fach == fach }) {
                    Praxislink(angebot: praxis, suche: false)
                }
                if fach == .mathematik {
                    NavigationLink { MatheatelierView(klasse: stufe) } label: {
                        Label("Matheatelier", systemImage: "number.square").frame(minHeight: 44)
                    }.accessibilityIdentifier("lernen-atelier")
                }
            }
            let fälle = Forscherfall.auswahl(fach, klasse: stufe, kanton: kanton)
            if !fälle.isEmpty {
                Section("Vermuten und nachforschen") {
                    ForEach(fälle) { fall in
                        NavigationLink { ForscherView(fall) } label: {
                            Label(fall.titel, systemImage: "lightbulb")
                                .frame(minHeight: 44)
                        }.accessibilityIdentifier("forschen-" + fall.id)
                    }
                }
            }
            if fach == .bne {
                Ratsauswahl(klasse: stufe, ort: kanton)
                Section("Du entscheidest") {
                    ForEach(Entscheidungsgeschichte.für(stufe)) { geschichte in
                        NavigationLink {
                            PerspektivenspielView(geschichte)
                        } label: {
                            Label(geschichte.titel, systemImage: "person.2.fill")
                                .frame(minHeight: 44)
                        }
                        .accessibilityIdentifier("lernen-" + geschichte.id)
                    }
                }
            }
            Section("Selbst ausprobieren") {
                ForEach(Transferaufgabe.angebote(fach, stufe: stufe)) { probe in
                    NavigationLink {
                        TransferView(aufgabe: probe)
                    } label: {
                        Label(probe.titel, systemImage: "pencil.and.outline").frame(minHeight: 44)
                    }.accessibilityIdentifier("lernen-transfer-" + probe.id)
                }
            }
            if !fragenOffen {
                Section("Grundlagen") { zeilen(false) }
                if lektionen.contains(where: \.aufbau) {
                    Section("Weiterdenken") { zeilen(true) }
                }
            }
        }
        .navigationTitle("\(fach.titel) · \(stufe). Klasse")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func zeilen(_ aufbau: Bool) -> some View {
        ForEach(lektionen.filter { $0.aufbau == aufbau }) { l in
            NavigationLink {
                LernlektionView(lektion: l)
            } label: {
                VStack(alignment: .leading, spacing: 6) {
                    Text(l.titel).font(.headline)
                    Text(l.wissen).font(.body).foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }.padding(.vertical, 8)
            }
            .accessibilityIdentifier("lernen-thema-" + l.id)
        }
    }
}

@MainActor
struct LernlektionView: View {
    let lektion: Lernlektion
    @Environment(\.lektionszugang) private var zugang
    @State private var seite: Lernseite
    @State private var höchsteHilfe = 0
    @State private var angabe: Lektionsheft.Angabe?
    @State private var erwartet: Int?

    private let lernweg: Lektionsweg?
    @State private var werkstand: Werkstattwechsel?
    @State private var zeitwechsel = false
    @State private var aussageOffen: Bool
    @State private var probeOffen: Bool
    init(lektion: Lernlektion, einstieg: Lernseite.Teil = .verstehen, lernweg: Lektionsweg? = nil,
         aussageOffen: Bool = false) {
        _aussageOffen = State(initialValue: aussageOffen)
        _probeOffen = State(initialValue: aussageOffen && Aussageprobe.für(lektion) != nil)
        self.lernweg = lernweg
        self.lektion = lektion
        var blatt = Lernseite()
        blatt.wechseln(einstieg)
        _seite = State(initialValue: blatt)
    }
    @State private var zusammen = Lernnotiz()
    @State private var allein = Lernnotiz()
    @State private var schreibtext = ""
    @State private var schreibHilfe = false
    @State private var schreibAntwort = 0
    @State private var anweisungsStimme: String?
    @State private var stimme: String?
    @State private var gelesen = Vorleseauftrag()
    @State private var geprüft = false
    @State private var locker = false
    @State private var klangFehlt = false
    @State private var wiedergabeFehlt = false
    @State private var spurOffen = false
    @State private var wortSprung: String?
    @State private var wahlSprung: String?
    @State private var wahlrunde: Lektionswahl?
    @State private var wahldaten = Lernnotiz()
    @State private var wahlsitzung = UUID()
    @Environment(\.scenePhase) private var phase
    @AccessibilityFocusState private var fokus: String?

    /// In einem anderen Profil und nach einer neuen Angabe zur Lernseite
    /// darf der frühere Vorschlag nicht wieder auftauchen.
    private var sichtbarerWeg: Lektionsweg? {
        guard phase == .active, !aussageOffen, let z = zugang, z.bereit,
              let lernweg, lernweg.lektion == lektion, z.aktuellerWeg == lernweg,
              lernweg.einblendbar(auf: seite.teil, zeitwechsel: zeitwechsel) else { return nil }
        return lernweg
    }

    private var werkvorlage: Werkstattwechsel? {
        guard let lernweg = sichtbarerWeg, let z = zugang else { return nil }
        return lernweg.werkfrage(im: z.heft, kanton: z.kanton, klasse: z.klasse)
    }

    private var werkfrage: Werkstattwechsel? {
        guard phase == .active, let vorlage = werkvorlage else { return nil }
        guard var geschlossen = werkstand else { return vorlage }
        geschlossen.zudecken()
        return geschlossen == vorlage ? werkstand : vorlage
    }

    private var lesetext: [String] {
        let stoff = seite.lesestoff(lektion)
        if let frage = werkfrage { return frage.lesestoff + ["Jetzt zur Aufgabe der Lernseite."] + stoff }
        if let frage = sichtbarerWeg?.werkRückfrage { return [frage] + stoff }
        return stoff
    }

    private func werkhilfe(_ teil: Werkstattwechsel.Teil, für stand: Werkstattwechsel) {
        guard var frage = werkfrage, zugang?.beschäftigt == false,
              frage.wechseln(teil, von: stand, aktiv: phase == .active) else { return }
        gelesen.stoppe()
        wiedergabeFehlt = false
        werkstand = frage
    }

    @ViewBuilder private func werkangebot(_ frage: Werkstattwechsel, grund: String) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Eine weitere Frage zur Karte", systemImage: "lightbulb")
                .font(.headline).accessibilityAddTraits(.isHeader)
            Text(grund).font(.title3).tracking(locker ? 1.1 : 0)
                .lineSpacing(locker ? 11 : 4).fixedSize(horizontal: false, vertical: true)
                .accessibilityIdentifier("lernen-weg-grund")
            Text("Erkläre oder zeige deine Idee. Hier wird nichts eingetragen.")
                .font(.callout).fixedSize(horizontal: false, vertical: true)
            Button(frage.tippOffen ? "Tipp zudecken" : "Tipp zur neuen Frage") {
                werkhilfe(.tipp, für: frage)
            }
            .frame(minHeight: 44).buttonStyle(.bordered)
            .accessibilityIdentifier("lernen-werk-tipp-taste")
            if let tipp = frage.tipp {
                block("Ein erster Schritt", tipp, "arrow.turn.down.right", "werk-tipp")
            }
            Button(frage.vergleichOffen ? "Beispiel zudecken" : "Mit einem Beispiel vergleichen") {
                werkhilfe(.vergleich, für: frage)
            }
            .frame(minHeight: 44).buttonStyle(.bordered)
            .accessibilityIdentifier("lernen-werk-vergleich-taste")
            if let vergleich = frage.vergleich {
                block("Ein möglicher Weg", vergleich, "text.book.closed", "werk-vergleich")
            }
        }
        .padding(16).frame(maxWidth: .infinity, alignment: .leading)
        .background(lektion.fach.farbe.opacity(0.11), in: RoundedRectangle(cornerRadius: 18))
        .disabled(zugang?.beschäftigt != false)
    }

    private var texte: [String] {
        var stoff = lesetext
        if let plan = Fachversuch.für(lektion.id, teil: seite.teil) {
            stoff.append(plan.auftrag)
            for feld in plan.felder { stoff.append(feld.titel + ". " + feld.auswahl.joined(separator: ". ")) }
        }
        return stoff
    }
    private var fremdsprache: Bool { lektion.fach == .englisch || lektion.fach == .franzoesisch }

    var body: some View {
        ScrollViewReader { scroll in
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    if aussageOffen, let probe = Aussageprobe.für(lektion) {
                        Text(probe.kurzfrage).font(.title.bold()).accessibilityAddTraits(.isHeader)
                            .accessibilityIdentifier("lernen-titel")
                        AussageprobeView(anfang: probe.beimStart(mitTipp: tippBeimEinstieg), fach: lektion.fach,
                                          ton: lernstimmen, offen: $probeOffen, sprung: $wahlSprung)
                            .id("frage-" + lektion.id)
                        Text("Chnobel · Aussageprobe · " + lektion.id).font(.footnote)
                        Button("Zur ganzen Lernseite mit Erklärung") {
                            gelesen.stoppe()
                            wechseln(.verstehen)
                            aussageOffen = false
                        }.frame(minHeight: 44).accessibilityIdentifier("aussage-lesen")
                    } else if aussageOffen, Lektionswahl.für(lektion, passendZuerst: true) != nil {
                        Text("Eine Frage ausprobieren").font(.title.bold()).accessibilityAddTraits(.isHeader)
                            .accessibilityIdentifier("lernen-titel")
                        wahlkarte(true)
                        if let eintrag = Heftfrage.für(lektion) {
                            Text("Chnobel · " + eintrag.code).font(.footnote)
                                .accessibilityIdentifier("wahl-quelle")
                        }
                        Button("Zur ganzen Lernseite mit Erklärung") {
                            gelesen.stoppe()
                            wechseln(.verstehen)
                            aussageOffen = false
                        }.frame(minHeight: 44).accessibilityIdentifier("wahl-lesen")
                    } else {
                        if seite.teil == .mitmachen && (wahlrunde != nil || probeOffen) {
                            Text("Eine Frage ausprobieren").font(.title.bold())
                                .accessibilityAddTraits(.isHeader).accessibilityFocused($fokus, equals: "titel")
                                .id("kopf")
                        } else { kopf.id("kopf") }
                        abschnitte
                        inhalt
                        navigation
                    }
                }
                .frame(maxWidth: 680, alignment: .leading)
                .padding(20)
                .frame(maxWidth: .infinity)
            }
            .onChange(of: seite.teil) {
                scroll.scrollTo("kopf", anchor: .top)
                fokus = "titel"
            }
            .onChange(of: wahlSprung) {
                guard let ziel = wahlSprung else { return }
                wahlSprung = nil
                if phase == .active && (aussageOffen || seite.teil == .mitmachen) {
                    scroll.scrollTo(ziel, anchor: .top)
                }
            }
            .onChange(of: wortSprung) {
                guard let ziel = wortSprung else { return }
                wortSprung = nil
                if phase == .active, seite.teil == .verstehen { scroll.scrollTo(ziel, anchor: .center) }
            }
            .onChange(of: seite.hilfen) { _, zahl in
                if zahl > 0 {
                    let ziel = "hilfe-\(zahl)"
                    scroll.scrollTo(ziel, anchor: .center)
                    fokus = ziel
                }
            }
            .onChange(of: werkstand) { vorher, neu in
                guard let neu, werkfrage == neu else { return }
                let ziel: String
                if neu.tippOffen && vorher?.tippOffen != true { ziel = "werk-tipp" }
                else if neu.vergleichOffen && vorher?.vergleichOffen != true { ziel = "werk-vergleich" }
                else { return }
                scroll.scrollTo(ziel, anchor: .center)
                fokus = ziel
            }
            .onChange(of: schreibAntwort) {
                scroll.scrollTo("schreibprobe-rueckmeldung", anchor: .center)
            }
            .onChange(of: seite.verglichen) {
                if seite.verglichen {
                    scroll.scrollTo("vergleich", anchor: .center)
                    fokus = "vergleich"
                }
            }
        }
        .background(Color(uiColor: .systemGroupedBackground))
        // Der Rückblick im Jahresweg kann zu einer früheren Klasse führen.
        .schreibklasse(lektion.stufe)
        .navigationTitle(lektion.fach.titel)
        .navigationBarTitleDisplayMode(.inline)
        .beiTonunterbruch { lernstimmen.stoppen() }
        .onDisappear { gelesen.stoppe(); werkstand = nil }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.significantTimeChangeNotification)) { _ in
            guard lernweg?.hatWerkfrage == true else { return }
            zeitwechsel = true
            gelesen.stoppe()
            werkstand = nil
        }
        .onChange(of: sichtbarerWeg) {
            gelesen.stoppe()
            werkstand = nil
        }
        .onChange(of: phase) {
            if phase != .active {
                gelesen.stoppe()
                werkstand = nil
                wahlSprung = nil
                probeOffen = false
                wahlsitzung = UUID()
                wahlrunde = nil
                wahldaten = Lernnotiz()
            }
        }
        .task {
            let sprachen: [String]
            switch lektion.fach {
            case .englisch: sprachen = ["en-GB", "en-US"]
            case .franzoesisch: sprachen = ["fr-CH", "fr-FR"]
            default: sprachen = ["de-CH", "de-DE"]
            }
            let id = await gelesen.stimme(für: sprachen)
            guard !Task.isCancelled else { return }
            stimme = id
            if fremdsprache {
                let deutsch = await gelesen.stimme(für: ["de-CH", "de-DE"])
                guard !Task.isCancelled else { return }
                anweisungsStimme = deutsch
            } else { anweisungsStimme = id }
            geprüft = true
        }
    }

    private var kopf: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 14) {
                Fachbild(fach: lektion.fach)
                VStack(alignment: .leading, spacing: 3) {
                    Text("\(lektion.stufe). Klasse · \(seite.teil.rawValue + 1) von 3")
                        .font(.headline).foregroundStyle(.secondary)
                    Text(lektion.titel).font(.title.bold())
                        .accessibilityAddTraits(.isHeader)
                        .accessibilityFocused($fokus, equals: "titel")
                        .accessibilityIdentifier("lernen-titel")
                }
            }
            ProgressView(value: Double(seite.teil.rawValue + 1), total: 3)
                .tint(.teal).accessibilityHidden(true)
            if let lernweg = sichtbarerWeg {
                if let frage = werkfrage {
                    werkangebot(frage, grund: lernweg.grund)
                } else if !lernweg.hatWerkfrage {
                    Text(lernweg.grund).font(.callout).accessibilityIdentifier("lernen-weg-grund")
                }
            }
            Toggle("Mehr Leseabstand", isOn: $locker)
                .font(.callout).accessibilityIdentifier("lernen-abstand")
            Lesefenster(text: lesetext.joined(separator: "\n"), fach: lektion.fach, ort: "lektion", beimÖffnen: lernstimmen.stoppen)
            if !fremdsprache, let stimme {
                Button {
                    guard phase == .active else { return }
                    let satz = ([lektion.titel, seite.teil.titel] + texte).joined(separator: ". ")
                    wiedergabeFehlt = false
                    gelesen.sprich(lektion.sprechtext(satz), stimmenID: stimme) { wiedergabeFehlt = true }
                } label: {
                    Label("Seite hören", systemImage: "speaker.wave.2.fill").frame(minHeight: 44)
                }.accessibilityIdentifier("lernen-hoeren")
                if wiedergabeFehlt { Tonhinweis() }
            }
            if fremdsprache || stimme != nil || Musikbeispiel.beispiel(id: lektion.id) != nil {
                Button("Ton stoppen") { gelesen.stoppe(); wiedergabeFehlt = false }.frame(minHeight: 44)
                    .accessibilityIdentifier("lernen-ton-stopp")
                if fremdsprache && wiedergabeFehlt { Tonhinweis() }
            }
            if !fremdsprache && stimme == nil && geprüft {
                Text("Keine deutsche Stimme verfügbar. Du kannst die Seite lesen.")
                    .font(.callout).foregroundStyle(.secondary)
            }
        }
    }

    private var abschnitte: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 8) { teile }.fixedSize(horizontal: true, vertical: false)
            VStack(alignment: .leading, spacing: 8) { teile }
        }
    }

    private var teile: some View {
        ForEach(Lernseite.Teil.allCases, id: \.rawValue) { teil in
            Button {
                wechseln(teil)
            } label: {
                Label(teil.titel, systemImage: teil == seite.teil ? "circle.inset.filled" : "circle")
                    .font(.headline).frame(minHeight: 44)
            }
            .buttonStyle(.bordered)
            .accessibilityAddTraits(teil == seite.teil ? .isSelected : [])
            .accessibilityIdentifier("lernen-teil-\(teil.rawValue)")
        }
    }

    private var lernstimmen: Lernstimmen {
        var stimmen = [Reisefach: String]()
        stimmen[.deutsch] = anweisungsStimme
        stimmen[lektion.fach] = stimme
        return Lernstimmen(stimmen: stimmen, geprüft: geprüft, fehlt: wiedergabeFehlt, stoppen: {
            gelesen.stoppe()
            wiedergabeFehlt = false
        }) { text, id in
            guard phase == .active else { return }
            wiedergabeFehlt = false
            gelesen.sprich(text, stimmenID: id) { wiedergabeFehlt = true }
        }
    }

    @ViewBuilder private func block(_ titel: String, _ text: String, _ bild: String, _ id: String) -> some View {
        VStack(alignment: .leading, spacing: 9) {
            Label(titel, systemImage: bild).font(.headline)
            Text(text).tracking(locker ? 1.1 : 0).font(.title3)
                .lineSpacing(locker ? 11 : 4)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityLabel(Text(lektion.sprechtext(text)))
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.background, in: RoundedRectangle(cornerRadius: 18))
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("lernen-" + id)
        .accessibilityFocused($fokus, equals: id)
        .id(id)
        if fremdsprache {
            Lesetasten(titel: titel + " hören", text: text, fach: lektion.fach, ton: lernstimmen)
                .id(lektion.id + "-ton-" + id)
                .accessibilityIdentifier("lernen-ton-" + id)
        }
    }

    @ViewBuilder private var hören: some View {
        if let satz = Sprachbeispiel.beispiel(id: lektion.id) {
            VStack(alignment: .leading, spacing: 10) {
                Label("Hör mal hin", systemImage: "ear").font(.headline)
                Sprachkarten(wörter: Wortschatz.für(lektion.id), fach: lektion.fach,
                             ton: lernstimmen, sprung: $wortSprung)
                    .id(lektion.id + "-wortschatz")
                Hörauftrag(satz: satz, ton: lernstimmen)
                    .id(lektion.id + "-hoerauftrag")
                if let stimme {
                    Text("Höre so oft du möchtest oder lies mit. Vergleiche danach mit der Übersetzung.")
                    Button("Auf " + lektion.fach.titel + " hören") {
                        guard phase == .active else { return }
                        wiedergabeFehlt = false
                        gelesen.sprich(satz.original, stimmenID: stimme) { wiedergabeFehlt = true }
                    }
                    .frame(minHeight: 44).buttonStyle(.bordered)
                    .accessibilityIdentifier("lernen-sprache")
                    if wiedergabeFehlt { Tonhinweis() }
                } else if geprüft {
                    Text("Keine passende Stimme auf diesem Gerät. Lies selbst oder lass dir den Satz vorlesen.")
                        .foregroundStyle(.secondary)
                }
                DisclosureGroup("Mitlesen") {
                    Text(satz.original).font(.title3).fixedSize(horizontal: false, vertical: true)
                        .environment(\.locale, Locale(identifier: lektion.fach == .englisch ? "en_GB" : "fr_CH"))
                        .frame(maxWidth: .infinity, alignment: .leading).padding(.vertical, 10)
                        .accessibilityIdentifier("lernen-original")
                }.padding(.vertical, 5)
                DisclosureGroup("Auf Deutsch") {
                    Text(satz.deutsch).font(.title3).fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .leading).padding(.vertical, 10)
                        .accessibilityIdentifier("lernen-uebersetzung")
                }.padding(.vertical, 5)
            }
            .padding(18).background(.background, in: RoundedRectangle(cornerRadius: 18))
        } else if let klang = Musikbeispiel.beispiel(id: lektion.id) {
            VStack(alignment: .leading, spacing: 10) {
                Label("So klingt es", systemImage: "music.note").font(.headline)
                Text(klang.anleitung).font(.title3)
                Button("Klang abspielen") {
                    guard phase == .active else { return }
                    klangFehlt = false
                    gelesen.spielen({ klang.wav }) {
                        guard phase == .active else { return }
                        klangFehlt = true
                        spurOffen = true
                    }
                }
                .frame(minHeight: 44).buttonStyle(.bordered)
                .accessibilityIdentifier("lernen-klang")
                if klangFehlt { Text("Gerade ist kein Ton verfügbar. Du kannst die Klangspur lesen.") }
                Button(spurOffen ? "Klangspur ausblenden" : "Klangspur lesen") {
                    spurOffen.toggle()
                }
                .frame(minHeight: 44).accessibilityIdentifier("lernen-spur-oeffnen")
                if spurOffen {
                    Text(klang.spur).font(.title3).fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .leading).padding(.vertical, 10)
                        .accessibilityIdentifier("lernen-spur")
                }
            }
            .padding(18).background(.background, in: RoundedRectangle(cornerRadius: 18))
        }
    }

    @ViewBuilder private var werkzeug: some View {
        FachwerkstattView(lektion: lektion, teil: seite.teil)
            .id(lektion.id + "-" + String(seite.teil.rawValue))
        if lektion.fach == .mathematik {
            if lektion.stufe <= 2 && !lektion.id.contains("-spiegel-") && !lektion.id.hasSuffix("-uhr") {
                PunktefeldView(mitZehnern: lektion.stufe == 2)
            }
            if lektion.id.hasSuffix("-anteil") || lektion.id.contains("-streifen-") {
                BrücheVergleichen()
            }
        }
    }

    private var tippBeimEinstieg: Bool {
        guard let z = zugang, z.bereit,
              let e = z.heft.wiedereinstieg(lektion, kanton: z.kanton, klasse: z.klasse) else { return false }
        if let lernweg, !lernweg.berücksichtigt(e) { return false }
        return e.angabe == .schritt || e.angabe == .beispiel
    }

    private func wahlkarte(_ offen: Bool) -> some View {
        LektionswahlView(lektion: lektion, ton: lernstimmen, mitTipp: tippBeimEinstieg,
                          sprung: $wahlSprung, runde: $wahlrunde, notiz: $wahldaten,
                          sitzung: $wahlsitzung)
            .id("wahl-" + lektion.id)
            .onAppear {
                if offen && wahlrunde == nil && phase == .active {
                    wahlrunde = Lektionswahl.für(lektion, mitTipp: tippBeimEinstieg)
                }
            }
    }

    @ViewBuilder private var inhalt: some View {
        switch seite.teil {
        case .verstehen:
            block("So geht es", lektion.wissen, "lightbulb.fill", "wissen")
            block("Ein Beispiel", lektion.beispiel, "book.fill", "beispiel")
            if let kurs = Grundkurs.für(lektion) {
                GrundkursKnopf(kurs: kurs, kennung: "lernen-grundlage", stoppen: { gelesen.stoppe() })
            }
            hören
        case .mitmachen:
            if wahlrunde == nil && !probeOffen {
                block("Du bist dran", lektion.versuchen, "hand.tap.fill", "versuch")
            }
            if let probe = Aussageprobe.für(lektion) {
                AussageprobeView(anfang: probe.beimStart(mitTipp: tippBeimEinstieg), fach: lektion.fach,
                                  ton: lernstimmen, offen: $probeOffen, sprung: $wahlSprung)
                    .id("probe-" + lektion.id)
            } else if Lektionswahl.für(lektion, passendZuerst: true) != nil {
                wahlkarte(false)
            }
            if wahlrunde == nil && !probeOffen {
                werkzeug
                Lernentwurf(notiz: $zusammen).id("begleitet")
                if seite.hilfen >= 1 { block("Tipp", lektion.tipp, "lightbulb", "hilfe-1") }
                if seite.hilfen >= 2 { block("Ein Schritt", lektion.schritt, "arrow.turn.down.right", "hilfe-2") }
                if seite.hilfen >= 3 { block("So kannst du es lösen", lektion.lösung, "checkmark.circle", "hilfe-3") }
                if seite.hilfen < 3 {
                    Button {
                        gelesen.stoppe()
                        seite.aufdecken()
                        höchsteHilfe = max(höchsteHilfe, seite.hilfen)
                    } label: {
                        Label(["Tipp zeigen", "Nächsten Schritt zeigen", "Lösungsweg zeigen"][min(2, seite.hilfen)],
                              systemImage: "lightbulb").frame(minHeight: 44)
                    }
                    .buttonStyle(.bordered).accessibilityIdentifier("lernen-hilfe")
                }
            }
        case .selbst:
            block("Dein eigener Versuch", lektion.anwenden, "pencil", "selbst")
            werkzeug
            Lernentwurf(notiz: $allein).id("eigen")
            if seite.verglichen {
                block("Vergleiche selbst", lektion.vergleich, "checkmark.circle", "vergleich")
            }
            Button(seite.verglichen ? "Vergleich ausblenden" : "Mit Lösung vergleichen") {
                gelesen.stoppe()
                seite.aufdecken()
                if !seite.verglichen { angabe = nil }
            }
            .frame(minHeight: 44).buttonStyle(.borderedProminent)
            .accessibilityIdentifier("lernen-vergleichen")
            if seite.verglichen {
                if let z = zugang, z.heft.aktiv(lektion, kanton: z.kanton, klasse: z.klasse) {
                    Lektionsangabe(zugang: z, lektion: lektion, hilfen: höchsteHilfe, angabe: $angabe,
                                   erwartet: $erwartet, ton: lernstimmen) { gelesen.stoppe() }
                } else {
                    Text("Hier vergleichst du nur. Für einen Eintrag öffne die Seite in deiner Klasse über «Lernen mit Beispielen», wenn keine Runde läuft.")
                        .accessibilityIdentifier("lektionscheck-nachschlagen")
                }
            }
            if let probe = Schreibprobe.aufgabe(lektion.id) {
                SchreibprobeView(probe: probe, eingabe: $schreibtext, mitHilfe: $schreibHilfe,
                                  stimme: anweisungsStimme, geprüft: geprüft, lesen: gelesen,
                                  zeigeAntwort: { schreibAntwort &+= 1 })
                    .id(lektion.id + "-schreiben")
            }
        }
    }

    private func wechseln(_ teil: Lernseite.Teil) {
        gelesen.stoppe()
        wiedergabeFehlt = false
        if teil != seite.teil {
            werkstand = nil
            angabe = nil
            probeOffen = false
            // Beim Zurückblättern keine bereits aufgedeckte Lösung vorlesen.
            // Die eigene Skizze und der Text bleiben beim verdeckten Vergleich.
            if wahlrunde?.phase == .vergleichen { _ = wahlrunde?.ausführen(.verdecken) }
            if wahlrunde?.phase == .begründen { wahlrunde = nil }
        }
        seite.wechseln(teil)
    }

    @ViewBuilder private var navigation: some View {
        if seite.teil != .selbst {
            Button {
                wechseln(seite.teil == .verstehen ? .mitmachen : .selbst)
            } label: {
                Label(seite.teil == .verstehen ? "Mitmachen" : "Selbst probieren", systemImage: "arrow.right")
                    .font(.headline).frame(maxWidth: .infinity, minHeight: 38)
            }
            .buttonStyle(.borderedProminent).accessibilityIdentifier("lernen-weiter")
        } else {
            Text("Du entscheidest, ob du noch einmal üben möchtest. Dieses Beispiel wird nicht bewertet.")
                .foregroundStyle(.secondary)
            Button("Noch einmal anschauen") { wechseln(.verstehen) }
                .frame(minHeight: 44).accessibilityIdentifier("lernen-neu")
        }
    }
}

struct Lernnotiz {
    var text = ""
    var skizze = FreieSkizze<PKStroke>()
    var blatt: PKDrawing? {
        skizze.striche.isEmpty ? nil : PKDrawing(strokes: skizze.striche)
    }
    var hatInhalt: Bool {
        !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || skizze.kannZurück
    }
}

@MainActor
struct Lernentwurf: View {
    @Binding var notiz: Lernnotiz
    var mitSchreibknopf = true
    var kopieAnzeigen = false
    var schreibgeschützt = false
    var tastatur: FocusState<Bool>.Binding? = nil
    enum Abschnitt { case einzeln, ersteIdee, weitereIdee }
    var abschnitt: Abschnitt = .einzeln
    @Environment(\.schreibrahmen) private var schreibrahmen
    var anschluss = false
    var papier = false
    var wahlaufgabe = false
    @State private var zuLang = false
    private var folge: Bool { abschnitt == .weitereIdee }
    private func kennung(_ name: String) -> String {
        if wahlaufgabe { return "wahl-" + name }
        if anschluss { return (folge ? "aussage-zweit-" : "aussage-") + name }
        return (folge ? "weiter-" : "lernen-") + name
    }
    private var titel: String {
        switch abschnitt {
        case .einzeln: wahlaufgabe ? "Zur neuen Frage schreiben oder zeichnen" : "Schreiben oder zeichnen"
        case .ersteIdee: "Dein erster Weg · Schreiben oder zeichnen"
        case .weitereIdee: "Jetzt anders · Schreiben oder zeichnen"
        }
    }
    @FocusState private var lokal: Bool
    @State private var offen = false
    @State private var löschen: UUID?
    @Environment(\.scenePhase) private var phase

    private var schreibbar: Bool { offen && !schreibgeschützt && phase == .active }

    private func tastaturSchliessen() {
        if let tastatur { tastatur.wrappedValue = false } else { lokal = false }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Button {
                tastaturSchliessen()
                if offen { notiz.skizze.wechseln() }
                offen.toggle()
            } label: {
                HStack {
                    Label(titel, systemImage: "pencil.and.outline")
                        .multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 4)
                    Image(systemName: offen ? "chevron.up" : "chevron.down").accessibilityHidden(true)
                }.frame(maxWidth: .infinity, minHeight: 44).contentShape(Rectangle())
            }.buttonStyle(.borderless)
                .accessibilityLabel(Text(titel))
                .accessibilityIdentifier(kennung("entwurf-oeffnen"))
                .accessibilityValue(Text(offen ? "Geöffnet" : "Geschlossen"))
            if !offen { papierHinweis }
            if offen {
                Text(schreibgeschützt ? "Du kannst deinen Entwurf hier nochmals anschauen."
                    : "Tippe deine Idee ein, zeichne sie oder erzähle sie laut. Dieser Entwurf wird nicht automatisch gespeichert.")
                    .font(.callout).foregroundStyle(.secondary)
                TextField(wahlaufgabe ? "Deine Idee zur neuen Frage" : "Deine Idee",
                          text: entwurfstext, axis: .vertical)
                    .textFieldStyle(.roundedBorder)
                    .autocorrectionDisabled()
                    .textInputAutocapitalization(.never)
                    .writingToolsBehavior(.disabled)
                    .focused(tastatur ?? $lokal)
                    .accessibilityIdentifier(kennung("entwurf"))
                    .disabled(schreibgeschützt)
                papierHinweis
                if anschluss || wahlaufgabe {
                    if zuLang {
                        Text("Die Änderung war zu lang. Dein bisheriger Text bleibt hier. Versuche einen kürzeren Satz.")
                            .font(.callout).accessibilityIdentifier(kennung("zu-lang"))
                    }
                    Text("Dein Text · " + String(notiz.text.count) + " von 600 Zeichen")
                        .font(.caption).accessibilityIdentifier(kennung("umfang"))
                }
                if (tastatur ?? $lokal).wrappedValue {
                    Button("Tastatur schliessen") { tastaturSchliessen() }
                        .frame(minHeight: 44).accessibilityIdentifier(kennung("entwurf-fertig"))
                }
                if !anschluss && mitSchreibknopf && schreibrahmen != nil && !notiz.text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    Text("Ins Schreibheft kommt nur dein Text. Dort entscheidest du, ob du ihn sicherst. Die Zeichnung bleibt hier.")
                        .font(.callout)
                    Schreibknopf(text: notiz.text, titel: "Text ins Schreibheft mitnehmen")
                }
                zeichenfläche
                if !schreibgeschützt { werkzeuge }
            }
        }
        .padding(14).background(.background, in: RoundedRectangle(cornerRadius: 18))
        .privacySensitive()
        .onChange(of: notiz.text) { _, text in
            if kopieAnzeigen && !offen && !text.isEmpty { offen = true }
        }
        .onChange(of: schreibgeschützt) {
            notiz.skizze.wechseln()
            löschen = nil
            if schreibgeschützt { tastaturSchliessen() }
        }
        .onChange(of: phase) {
            if phase != .active { löschen = nil; tastaturSchliessen() }
        }
    }

    // Die Rückfrage stammt immer aus dem festen Auftrag. Auch ein Wort
    // aus der Geschichte kann den Vorsichtshinweis auslösen.
    @ViewBuilder private var papierHinweis: some View {
        if papier, let hinweis = Papierweg.hilferuf(notiz.text) {
            Text(hinweis).font(.headline).fixedSize(horizontal: false, vertical: true)
                .id("papier-schutz").accessibilityIdentifier("papier-hilferuf")
            Zielton(text: hinweis, fach: .deutsch, freigegeben: phase == .active,
                    kennung: "papier-ton-schutz", bezeichnung: "Hinweis") {}
        }
    }

    private var entwurfstext: Binding<String> {
        let id = notiz.skizze.fassung
        return Binding(get: { notiz.text }, set: { wert in
            guard schreibbar, löschen == nil, notiz.skizze.fassung == id else { return }
            zuLang = (anschluss || wahlaufgabe) && !Aussageprobe.entwurfZulässig(wert)
            if !zuLang { notiz.text = wert }
        })
    }

    private var zeichenfläche: some View {
        let id = notiz.skizze.fassung
        return AngepasstesZiffernfeld(original: notiz.blatt, breit: true) { wert in
            guard id == notiz.skizze.fassung, schreibbar, löschen == nil,
                  wert != (notiz.blatt ?? PKDrawing()) else { return }
            notiz.skizze.zeichnen(wert.strokes, von: id, erlaubt: schreibbar)
        }
        .id(id)
        .frame(maxWidth: 560, maxHeight: 350)
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .overlay {
            RoundedRectangle(cornerRadius: 14).strokeBorder(Color.secondary, lineWidth: 1)
                .allowsHitTesting(false)
        }
        .accessibilityLabel("Platz zum Zeichnen")
        .accessibilityValue(Text(notiz.skizze.beschreibung))
        .accessibilityIdentifier(kennung("skizze"))
        .allowsHitTesting(schreibbar)
        .disabled(schreibgeschützt)
    }

    private var werkzeuge: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(notiz.skizze.beschreibung).font(.callout)
                .accessibilityIdentifier(kennung("striche"))
            ViewThatFits(in: .horizontal) {
                HStack { richtungen }.fixedSize(horizontal: true, vertical: false)
                VStack(alignment: .leading) { richtungen }
            }
            Button("Entwurf leeren", role: .destructive) {
                guard schreibbar else { return }
                tastaturSchliessen()
                löschen = notiz.skizze.fassung
            }
            .disabled(notiz.text.isEmpty && !notiz.skizze.kannZurück && !notiz.skizze.kannVor)
            .frame(minHeight: 44).accessibilityIdentifier(kennung("leeren"))
            .alert("Entwurf leeren?", isPresented: Binding(
                get: { löschen != nil },
                set: { if !$0 { löschen = nil } }
            ), presenting: löschen) { id in
                Button("Behalten", role: .cancel) { löschen = nil }
                Button("Entwurf löschen", role: .destructive) {
                    guard schreibbar, id == notiz.skizze.fassung else { return }
                    notiz = Lernnotiz()
                    zuLang = false
                    löschen = nil
                }
            } message: { _ in
                Text("Dein Text und alle Striche auf diesem Blatt verschwinden. Das kannst du nicht rückgängig machen.")
            }
        }.buttonStyle(.bordered)
    }

    @ViewBuilder private var richtungen: some View {
        Button {
            guard schreibbar else { return }
            notiz.skizze.zurück()
        } label: {
            Label("Strich zurück", systemImage: "arrow.uturn.backward").frame(minHeight: 44)
        }.disabled(!notiz.skizze.kannZurück).accessibilityIdentifier(kennung("strich-zurueck"))
        Button {
            guard schreibbar else { return }
            notiz.skizze.vor()
        } label: {
            Label("Wiederherstellen", systemImage: "arrow.uturn.forward").frame(minHeight: 44)
        }.disabled(!notiz.skizze.kannVor).accessibilityIdentifier(kennung("strich-vor"))
    }
}

/// Zwei Zehnerfelder zum freien Legen. Die Beschriftung und das Symbol
/// unterscheiden belegte Plätze auch ohne Farbwahrnehmung.
@MainActor
struct PunktefeldView: View {
    let mitZehnern: Bool
    @State private var offen = false
    @State private var feld = Punktefeld()

    var body: some View {
        DisclosureGroup("Mit Punkten rechnen", isExpanded: $offen) {
            VStack(alignment: .leading, spacing: 10) {
                Text("Tippe in ein Feld, um einen Punkt zu legen oder wegzunehmen. Eine volle Reihe hat fünf Punkte.")
                    .font(.body)
                if mitZehnern {
                    Text("Ein Zehner steht für zehn Punkte. Du kannst ihn in einzelne Punkte auflösen.")
                    Stepper("Zehner · \(feld.zehner)", value: Binding(
                        get: { feld.zehner }, set: { feld.setzen($0) }
                    ), in: 0...10)
                    if feld.zehner > 0 {
                        ForEach(0..<feld.zehner, id: \.self) { _ in
                            HStack(spacing: 3) {
                                ForEach(0..<10, id: \.self) { _ in
                                    Circle().fill(Color.indigo).frame(width: 11, height: 11)
                                }
                            }.padding(3).background(Color.indigo.opacity(0.12), in: Capsule())
                        }.accessibilityHidden(true)
                    }
                    Button("Zehner in zehn Punkte auflösen") { feld.auflösen() }
                        .disabled(!feld.kannAuflösen).frame(minHeight: 44)
                    Button("Zehn Punkte bündeln") { feld.bündeln() }
                        .disabled(!feld.kannBündeln).frame(minHeight: 44)
                }
                ForEach(0..<4, id: \.self) { zeile in
                    HStack(spacing: 4) {
                        ForEach(0..<5, id: \.self) { spalte in
                            platz(zeile * 5 + spalte)
                        }
                    }
                    .padding(.bottom, zeile == 1 ? 8 : 0)
                }
                Text("Punkte insgesamt · \(feld.wert)").font(.headline)
                    .accessibilityIdentifier("lernen-anzahl")
                Button("Alle Punkte wegnehmen") { feld = Punktefeld() }
                    .frame(minHeight: 44).disabled(feld.wert == 0)
            }.padding(.top, 12)
        }
        .padding(14).background(.background, in: RoundedRectangle(cornerRadius: 18))
    }

    private func platz(_ nummer: Int) -> some View {
        let aktiv = feld.einer.contains(nummer)
        return Button {
            feld.tippen(nummer)
        } label: {
            Image(systemName: aktiv ? "circle.fill" : "circle")
                .font(.system(size: 30))
                .frame(maxWidth: .infinity, minHeight: 46)
                .background(Color.indigo.opacity(0.10), in: RoundedRectangle(cornerRadius: 8))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text("Platz \(nummer + 1)"))
        .accessibilityValue(Text(aktiv ? "Mit Punkt" : "Leer"))
        .accessibilityIdentifier("lernen-punkt-\(nummer)")
    }
}

/// Zwei gleich lange Streifen mit unabhängig wählbarer Unterteilung.
@MainActor
private struct Bruchstreifen: View {
    let nummer: Int
    @State private var teile: Int
    @State private var markiert: Int

    init(nummer: Int, teile: Int, markiert: Int) {
        self.nummer = nummer
        _teile = State(initialValue: teile)
        _markiert = State(initialValue: markiert)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Streifen \(nummer) · \(markiert) von \(teile) gefärbt")
                .font(.headline).accessibilityAddTraits(.isHeader)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityIdentifier("lernen-bruch-\(nummer)-stand")
            HStack(spacing: 1) {
                ForEach(0..<teile, id: \.self) { index in
                    Rectangle()
                        .fill(index < markiert ? Color.indigo : Color.clear)
                        .border(.primary, width: 1)
                }
            }
            .frame(height: 40).accessibilityHidden(true)
            regler("Teile insgesamt", wert: Binding(get: { teile }, set: { neu in
                markiert = min(neu, markiert)
                teile = neu
            }), bereich: 1...12, anzeige: teile == 1 ? "1 Teil" : "\(teile) Teile", id: "teile")
            regler("gefärbte Teile", wert: $markiert, bereich: 0...teile,
                   anzeige: "\(markiert) von \(teile) gefärbt", id: "gefaerbt")
        }
    }

    private func regler(_ titel: String, wert: Binding<Int>, bereich: ClosedRange<Int>,
                        anzeige: String, id: String) -> some View {
        let text = Text(anzeige).accessibilityHidden(true)
        let taste = Stepper(titel, value: wert, in: bereich)
            .labelsHidden()
            .accessibilityLabel(Text("Streifen \(nummer), \(titel)"))
            .accessibilityValue(Text(anzeige))
            .accessibilityIdentifier("lernen-bruch-\(nummer)-" + id)
            .frame(minHeight: 44)
        return ViewThatFits(in: .horizontal) {
            HStack {
                text.fixedSize()
                Spacer(minLength: 8)
                taste
            }
            VStack(alignment: .leading, spacing: 4) {
                text.fixedSize(horizontal: false, vertical: true)
                taste
            }
        }
    }
}

@MainActor
private struct BrücheVergleichen: View {
    @State private var offen = false

    var body: some View {
        DisclosureGroup(isExpanded: $offen) {
            VStack(alignment: .leading, spacing: 14) {
                Text("Beide Streifen sind gleich lang. Ändere die Anzahl Teile und färbe einige davon. Wann ist gleich viel gefärbt?")
                Bruchstreifen(nummer: 1, teile: 2, markiert: 1)
                Divider()
                Bruchstreifen(nummer: 2, teile: 4, markiert: 2)
            }.padding(.vertical, 10)
        } label: {
            Text("Bruchstreifen ausprobieren")
                .fixedSize(horizontal: false, vertical: true)
                .frame(minHeight: 44)
        }
        .accessibilityIdentifier("lernen-bruchstreifen")
        .padding(14).background(.background, in: RoundedRectangle(cornerRadius: 18))
    }
}

/// Ein Lernversuch bleibt lokal in dieser Ansicht. Es wird keine Note erzeugt.
@MainActor
private struct Sprachkarten: View {
    let wörter: [Wortpaar]
    let fach: Reisefach
    let ton: Lernstimmen
    @Binding var sprung: String?
    @Environment(\.scenePhase) private var phase
    @FocusState private var schreibt: Bool
    @AccessibilityFocusState private var fokus: String?
    @State private var ausgeklappt = false
    @State private var richtung = true
    @State private var position = 0
    @State private var eingabe = ""
    @State private var offen = false
    @State private var prüfung: Wortpaar.Abgleich?

    var body: some View {
        if wörter.indices.contains(position) {
            let wort = wörter[position]
            DisclosureGroup(isExpanded: $ausgeklappt) {
                VStack(alignment: .leading, spacing: 12) {
                    Picker("Gesuchte Sprache", selection: Binding(get: { richtung }, set: { neu in
                        guard phase == .active, neu != richtung else { return }
                        zurücksetzen()
                        richtung = neu
                        zeige("wort-frage")
                    })) {
                        Text("Auf Deutsch").tag(true)
                        Text("Auf " + fach.titel).tag(false)
                    }.pickerStyle(.menu).accessibilityIdentifier("lektion-wort-richtung")
                    Text("Wort \(position + 1) von \(wörter.count)").foregroundStyle(.secondary)
                    Text(richtung ? wort.original : wort.deutsch)
                        .font(.title2.bold())
                        .environment(\.locale, richtung ? fach.sprachort : Reisefach.deutsch.sprachort)
                        .id("wort-frage").accessibilityIdentifier("wort-frage")
                        .accessibilityFocused($fokus, equals: "wort-frage")
                    if richtung || offen {
                        ton.taste("Auf " + fach.titel + " hören", wort.original, fach)
                            .accessibilityIdentifier("lektion-wort-hoeren")
                    }
                    if !richtung || offen {
                        ton.taste("Auf Deutsch hören", wort.deutsch, .deutsch)
                            .accessibilityIdentifier("lektion-wort-deutsch")
                    }
                    eingabefeld(wort, position, richtung)
                    if let prüfung {
                        Text(hinweis(prüfung)).font(.headline)
                            .id("lektion-wort-rueckmeldung").accessibilityIdentifier("lektion-wort-rueckmeldung")
                            .accessibilityFocused($fokus, equals: "lektion-wort-rueckmeldung")
                    }
                    if offen {
                        paar(wort)
                    } else {
                        Button("Wortpaar zeigen") {
                            guard phase == .active else { return }
                            ton.stoppen()
                            schreibt = false
                            prüfung = nil
                            offen = true
                            zeige("wort-paar")
                        }.frame(minHeight: 44).accessibilityIdentifier("lektion-wort-zeigen")
                    }
                    navigation
                }.padding(.vertical, 10)
            } label: {
                Text("Wortschatz üben · \(wörter.count)").frame(minHeight: 44)
            }
            .accessibilityIdentifier("wort-schatz")
            .onChange(of: ausgeklappt) {
                if ausgeklappt { zeige("wort-frage") } else { zurücksetzen() }
            }
            .onChange(of: phase) {
                if phase != .active { zurücksetzen() }
            }
            .onDisappear { zurücksetzen() }
        }
    }

    @ViewBuilder private func eingabefeld(_ wort: Wortpaar, _ nr: Int, _ deutsch: Bool) -> some View {
        TextField(deutsch ? "Auf Deutsch" : "Auf " + fach.titel, text: Binding(get: { eingabe }, set: { neu in
            guard phase == .active, ausgeklappt, nr == position, deutsch == richtung else { return }
            if offen { ton.stoppen() }
            offen = false
            prüfung = nil
            eingabe = neu
        }))
        .autocorrectionDisabled().textInputAutocapitalization(.never)
        .textFieldStyle(.roundedBorder).writingToolsBehavior(.disabled).privacySensitive()
        .focused($schreibt).submitLabel(.done).onSubmit { schreibt = false }
        .accessibilityIdentifier("wort-eingabe")
        if schreibt {
            Button("Tastatur schliessen") { schreibt = false }
                .frame(minHeight: 44).accessibilityIdentifier("lektion-wort-fertig")
        }
        Button("Vergleichen") {
            guard phase == .active, ausgeklappt, nr == position, deutsch == richtung else { return }
            ton.stoppen()
            schreibt = false
            let abgleich = wort.prüfe(eingabe, aufDeutsch: deutsch)
            prüfung = abgleich
            offen = abgleich != .leer
            zeige("lektion-wort-rueckmeldung")
        }.buttonStyle(.borderedProminent).frame(minHeight: 44)
            .accessibilityIdentifier("lektion-wort-vergleichen")
    }

    private func hinweis(_ abgleich: Wortpaar.Abgleich) -> String {
        switch abgleich {
        case .leer: "Schreibe zuerst deine Idee auf oder öffne das Wortpaar."
        case .passend: "Das passt zum Wortpaar."
        case .schreibweise: "Fast gleich. Achte noch auf die Zeichen über den Buchstaben."
        case .vergleichen: "Meine Formulierung ist anders. Prüfe, ob deine Idee dasselbe bedeutet."
        }
    }

    @ViewBuilder private func paar(_ wort: Wortpaar) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(wort.original).environment(\.locale, fach.sprachort)
                .accessibilityFocused($fokus, equals: "wort-paar")
            Text(wort.deutsch).environment(\.locale, Reisefach.deutsch.sprachort)
                .accessibilityIdentifier("lektion-wort-uebersetzung")
        }.font(.headline).accessibilityElement(children: .contain)
            .id("wort-paar").accessibilityIdentifier("wort-paar")
        if !wort.weitereFormen.isEmpty {
            Text("So geht es auch auf Deutsch").font(.subheadline.bold())
            ForEach(wort.weitereFormen, id: \.self) { form in Text(form) }
        }
        if let hilfe = wort.merkhilfe {
            Text(hilfe).accessibilityIdentifier("wort-merkregel")
        }
    }

    private var navigation: some View {
        HStack {
            Button("Zurück") {
                guard phase == .active, position > 0 else { return }
                zurücksetzen()
                position -= 1
                zeige("wort-frage")
            }.disabled(position == 0).frame(minHeight: 44).accessibilityIdentifier("lektion-wort-zurueck")
            Spacer()
            Button(position + 1 < wörter.count ? "Weiter" : "Von vorn") {
                guard phase == .active, !wörter.isEmpty else { return }
                zurücksetzen()
                position = (position + 1) % wörter.count
                zeige("wort-frage")
            }.frame(minHeight: 44).accessibilityIdentifier("lektion-wort-weiter")
        }
    }

    private func zeige(_ ziel: String) {
        sprung = ziel
        fokus = ziel
    }

    private func zurücksetzen() {
        ton.stoppen()
        schreibt = false
        fokus = nil
        sprung = nil
        eingabe = ""
        prüfung = nil
        offen = false
    }
}

/// Zeigt nur Text, den die aktuelle Aufgabe bereits freigegeben hat.
/// Weder eine Antwort noch ein Ereignis im Lernheft wird hier erzeugt.
@MainActor
struct Lesefenster: View {
    let text: String
    let fach: Reisefach
    let ort: String
    var beimÖffnen: () -> Void = {}
    @Environment(\.scenePhase) private var phase
    @Environment(\.vorlesegruppe) private var stimmen
    @AccessibilityFocusState private var zurückAmKnopf: Bool
    @State private var offen = false
    @State private var wahl = Lesewahl()

    var body: some View {
        Button {
            guard phase == .active else { return }
            stimmen?.stoppen()
            beimÖffnen()
            offen = true
        } label: {
            Label("In kleinen Teilen lesen", systemImage: "text.magnifyingglass")
                .multilineTextAlignment(.leading)
                .frame(minHeight: 44)
        }
        .accessibilityIdentifier("lesefenster-" + ort)
        .accessibilityFocused($zurückAmKnopf)
        .sheet(isPresented: $offen, onDismiss: { zurückAmKnopf = true }) {
            Leseausschnitt(fenster: Lesestreifen.Fenster(text), fach: fach, wahl: $wahl).id(text)
        }
        .onChange(of: text) { zurücksetzen() }
        .onChange(of: fach) { zurücksetzen() }
        .onChange(of: ort) { zurücksetzen() }
    }

    private func zurücksetzen() {
        offen = false
        wahl = Lesewahl()
    }
}

/// Nur innerhalb der gerade sichtbaren Aufgabe. Keine Kopie des Lesetexts.
private struct Lesewahl {
    var position = 0
    var kurz = false
    var gross = false
    var weit = true
    var luft = true
}

@MainActor
private struct Leseausschnitt: View {
    let fenster: Lesestreifen.Fenster
    let fach: Reisefach
    @Binding var wahl: Lesewahl
    @Environment(\.dismiss) private var zurück
    @Environment(\.scenePhase) private var phase
    @AccessibilityFocusState private var fokus: Bool
    private var stelle: Lesestreifen.Fenster.Stelle {
        fenster.stelle(wahl.position, kürzer: wahl.kurz)
    }
    private var stand: String { "Teil \(stelle.index + 1) von \(stelle.anzahl)" }

    var body: some View {
        NavigationStack {
            ScrollViewReader { scroll in
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        Text(stand).font(.headline)
                            .accessibilityIdentifier("streifen-position").id("anfang")
                        ProgressView(value: Double(stelle.index + 1), total: Double(stelle.anzahl))
                            .accessibilityHidden(true)
                        ausschnitt
                        if stelle.anzahl > 1 {
                            ViewThatFits(in: .horizontal) {
                                HStack(spacing: 14) { navigation }.fixedSize(horizontal: true, vertical: false)
                                VStack(alignment: .leading, spacing: 12) { navigation }
                            }
                        }
                        Divider()
                        if fenster.teilbar {
                            Toggle("Kürzere Teile", isOn: $wahl.kurz).accessibilityIdentifier("streifen-kurz")
                        }
                        Toggle("Grössere Schrift", isOn: $wahl.gross).accessibilityIdentifier("streifen-gross")
                        Toggle("Mehr Wortabstand", isOn: $wahl.weit).accessibilityIdentifier("streifen-weit")
                        Toggle("Mehr Zeilenabstand", isOn: $wahl.luft).accessibilityIdentifier("streifen-luft")
                    }
                    .frame(maxWidth: 680, alignment: .leading)
                    .padding(20).frame(maxWidth: .infinity)
                }
                .onChange(of: stelle) {
                    scroll.scrollTo("anfang", anchor: .top)
                    fokus = true
                }
            }
            .navigationTitle("Lesefenster").navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Zurück") { zurück() }
                        .accessibilityIdentifier("streifen-schliessen")
                        .keyboardShortcut(.cancelAction)
                }
            }
        }
        .onAppear { fokus = true }
        .privacySensitive()
        .accessibilityHidden(phase != .active)
        .overlay {
            if phase != .active { Color(uiColor: .systemBackground).ignoresSafeArea() }
        }
    }

    private var ausschnitt: some View {
        Text(verbatim: Lesestreifen.anzeige(stelle.text, weit: wahl.weit))
            .font(wahl.gross ? .largeTitle : .title2)
            .fontDesign(.rounded)
            .lineSpacing(wahl.luft ? 12 : 4)
            .fixedSize(horizontal: false, vertical: true)
            .padding(16).frame(maxWidth: .infinity, alignment: .leading)
            .background(.teal.opacity(0.10), in: RoundedRectangle(cornerRadius: 16))
            .accessibilityIdentifier("streifen-teil")
            .accessibilityLabel(Text(Reisekarte.sprechtext(stelle.text, fach: fach)))
            .accessibilityValue(Text(stand))
            .accessibilityFocused($fokus)
            .accessibilityAdjustableAction { richtung in
                switch richtung {
                case .increment: wahl.position = stelle.nachher
                case .decrement: wahl.position = stelle.vorher
                @unknown default: break
                }
            }
            .id(stand)
    }

    @ViewBuilder private var navigation: some View {
        Button { wahl.position = stelle.vorher } label: {
            Label("Vorheriger Teil", systemImage: "chevron.left").frame(minHeight: 44)
        }
        .buttonStyle(.bordered).disabled(stelle.index == 0)
        .keyboardShortcut(.leftArrow, modifiers: .command)
        .accessibilityIdentifier("streifen-zurueck")
        if stelle.index + 1 < stelle.anzahl {
            Button { wahl.position = stelle.nachher } label: {
                Label("Weiter", systemImage: "chevron.right").frame(minHeight: 44)
            }
            .buttonStyle(.borderedProminent).accessibilityIdentifier("streifen-weiter")
            .keyboardShortcut(.rightArrow, modifiers: .command)
        } else {
            Button { wahl.position = 0 } label: {
                Label("Von vorn", systemImage: "arrow.counterclockwise").frame(minHeight: 44)
            }
            .buttonStyle(.bordered).accessibilityIdentifier("streifen-anfang")
        }
    }
}

@MainActor
struct Lektionszugang {
    let heft: Lektionsheft
    let atelier: Atelierplan
    let ratsbuch: Ratsbuch
    let kanton: Reisekanton
    let klasse: Int
    let beschäftigt, bereit: Bool
    let aktuellerWeg: Lektionsweg?
    let speichern: (Lernreise.Aktion) -> Void
}

extension EnvironmentValues {
    @Entry var lektionszugang: Lektionszugang? = nil
}

/// Vorlesen der sichtbaren Lerntexte. Nur die ursprünglichen Kartenfelder
/// gehen über den protokollierten Kartenauftrag. Diese Tasten speichern nichts.
@MainActor
struct Lernstimmen {
    let stimmen: [Reisefach: String]
    let geprüft, fehlt: Bool
    let stoppen: () -> Void
    let sprich: (String, String) -> Void

    @ViewBuilder func deutsch(_ titel: String, _ text: String, id: String) -> some View {
        if stimmen[.deutsch] != nil {
            taste(titel, text, .deutsch).accessibilityIdentifier(id + "-ton")
            Button("Ton stoppen", action: stoppen)
                .frame(minHeight: 44).accessibilityIdentifier(id + "-stopp")
            if fehlt { Tonhinweis() }
        } else if geprüft {
            Text("Deutsche Stimme fehlt. Du kannst hier mitlesen.")
                .font(.callout).accessibilityIdentifier(id + "-ton-fehlt")
        }
    }

    func tasten(_ titel: String, _ text: String, _ karte: Reisekarte) -> some View {
        let fremd = karte.fach == .englisch || karte.fach == .franzoesisch
        return Lesetasten(titel: titel, text: fremd ? text : karte.sprechtext(text), fach: karte.fach, ton: self)
    }

    @ViewBuilder func taste(_ titel: String, _ text: String, _ fach: Reisefach) -> some View {
        if let id = stimmen[fach] {
            Button {
                sprich(text, id)
            } label: {
                Label(titel, systemImage: "speaker.wave.2").multilineTextAlignment(.leading).frame(minHeight: 44)
            }
        } else if geprüft {
            Text(fach.titel + " · Keine Stimme verfügbar. Du kannst mitlesen.").font(.callout)
        }
    }
}

@MainActor
private struct Hörauftrag: View {
    let satz: Sprachbeispiel
    let ton: Lernstimmen
    @Environment(\.scenePhase) private var phase
    @State private var offen = false
    @AccessibilityFocusState private var fokus: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(satz.auftrag).font(.title3).lineSpacing(5)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityIdentifier("hoerauftrag-frage")
            ton.deutsch("Frage hören", satz.auftrag, id: "hoerauftrag-frage")
            Button(offen ? "Hörtipp zudecken" : "Hörtipp öffnen") {
                guard phase == .active else { return }
                ton.stoppen()
                offen.toggle()
            }
            .buttonStyle(.bordered).frame(minHeight: 44)
            .accessibilityFocused($fokus, equals: "taste")
            .accessibilityIdentifier("hoerauftrag-taste")
            if offen {
                Text(satz.hinweis).font(.body).lineSpacing(5)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityFocused($fokus, equals: "tipp")
                    .accessibilityIdentifier("hoerauftrag-tipp")
                ton.deutsch("Hörtipp hören", satz.hinweis, id: "hoerauftrag-tipp")
            }
        }
        .onChange(of: offen) {
            if phase == .active { fokus = offen ? "tipp" : "taste" }
        }
        .onChange(of: phase) {
            if phase != .active { offen = false; fokus = nil }
        }
        .onDisappear { offen = false; fokus = nil }
    }
}

@MainActor
private struct Lesetasten: View {
    let titel, text: String
    let fach: Reisefach
    let ton: Lernstimmen
    @State private var offen = false

    var body: some View {
        let teile = Lesestück.aufteilen(text, fach: fach)
        if teile.count == 1, let stück = teile.first {
            ton.taste(titel, stück.text, stück.fach)
        } else if !teile.isEmpty {
            DisclosureGroup(isExpanded: $offen) {
                VStack(alignment: .leading, spacing: 8) {
                    ForEach(teile.indices, id: \.self) { i in
                        let t = teile[i]
                        Text(t.text).fixedSize(horizontal: false, vertical: true)
                        ton.taste(titel + " · Teil \(i + 1) · " + t.fach.titel, t.text, t.fach)
                    }
                    Button("Ton stoppen", action: ton.stoppen).frame(minHeight: 44)
                        .accessibilityLabel(Text("Ton stoppen · " + titel))
                    if ton.fehlt { Tonhinweis() }
                }
            } label: {
                Label(titel, systemImage: "ear").frame(minHeight: 44)
            }
            .onChange(of: offen) { if !offen { ton.stoppen() } }
        }
    }
}

@MainActor
private struct Lektionsangabe: View {
    let zugang: Lektionszugang
    let lektion: Lernlektion
    let hilfen: Int
    @Binding var angabe: Lektionsheft.Angabe?
    @Binding var erwartet: Int?
    let ton: Lernstimmen
    let stoppen: () -> Void
    @Environment(\.scenePhase) private var phase
    @AccessibilityFocusState private var fokus: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Mein Lektionscheck", systemImage: "bookmark")
                .font(.title3.bold()).accessibilityAddTraits(.isHeader)
            if !zugang.bereit {
                Text("Dein Eintrag ist nicht bestätigt. Schliesse die Seite und lade das Heft neu.")
                    .accessibilityIdentifier("lektionscheck-fehler")
            } else if let erwartet {
                if let e = zugang.heft.letzter(zugang.kanton, lektion.id), e.id == erwartet {
                    Text("Gespeichert · " + e.angabe.text).font(.headline)
                        .accessibilityFocused($fokus).accessibilityIdentifier("lektionscheck-gespeichert")
                    Text(e.angabe.vorschlag)
                    Text(e.hilfetext)
                    ton.deutsch("Eintrag hören", "Gespeichert. " + e.angabe.text + " " + e.angabe.vorschlag + " " + e.hilfetext,
                                id: "lektionscheck-eintrag")
                    Text("Du findest die Seite in der Lernreise unter «Meine Lektionschecks».")
                    if hilfen > e.hilfen {
                        Text("Du hast danach weitere Hilfen aufgedeckt. Sie gehören erst zur nächsten Angabe.")
                    }
                    Button("Neue Angabe vorbereiten") {
                        guard phase == .active, zugang.bereit, !zugang.beschäftigt else { return }
                        stoppen()
                        angabe = nil
                        self.erwartet = nil
                    }.frame(minHeight: 44).accessibilityIdentifier("lektionscheck-erneut")
                    Text("Deine Entwürfe und die bisher geöffneten Hilfen bleiben für diesen Besuch erhalten.")
                        .font(.callout)
                } else if zugang.beschäftigt {
                    ProgressView("Eintrag sichern …")
                } else {
                    Text("Die Angabe konnte nicht bestätigt werden. Öffne die Lektion erneut.")
                }
            } else {
                Text("Wie ging es dir beim Vergleichen? Du darfst diesen Schritt auslassen.")
                ton.deutsch("Möglichkeiten hören", Lektionsheft.ansage(nil), id: "lektionscheck")
                ForEach(Lektionsheft.Angabe.allCases, id: \.self) { wert in
                    let gewählt = angabe == wert
                    Button {
                        stoppen()
                        angabe = wert
                    } label: {
                        Label(wert.text, systemImage: gewählt ? "checkmark.circle.fill" : "circle")
                            .multilineTextAlignment(.leading).frame(minHeight: 44)
                    }.buttonStyle(.bordered)
                        .accessibilityAddTraits(gewählt ? .isSelected : [])
                        .accessibilityIdentifier("lektionscheck-" + wert.rawValue)
                }
                if let angabe {
                    Text(angabe.vorschlag).font(.headline)
                    Text(Lektionsheft.speicherhinweis)
                        .font(.callout)
                    ton.deutsch("Auswahl und Eintrag hören", Lektionsheft.ansage(angabe), id: "lektionscheck-auswahl")
                    Button("Angabe ins Heft eintragen") {
                        guard !zugang.beschäftigt, zugang.bereit, phase == .active, erwartet == nil else { return }
                        stoppen()
                        erwartet = zugang.heft.revision
                        zugang.speichern(.lektionscheckV1(zugang.kanton, zugang.klasse, zugang.heft.revision,
                                                        lektion.id, angabe, hilfen))
                    }
                    .buttonStyle(.borderedProminent).controlSize(.large)
                    .accessibilityIdentifier("lektionscheck-speichern")
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16).background(.background, in: RoundedRectangle(cornerRadius: 18))
        .disabled(zugang.beschäftigt || !zugang.bereit || phase != .active)
        .onChange(of: zugang.heft.revision) { if erwartet != nil { fokus = true } }
        .privacySensitive()
    }
}

/// Freiwillig und ohne Heftschritt. Das Prüfen der Aussage und der
/// Vergleich der anschliessenden eigenen Idee sind zwei getrennte Aktionen.
@MainActor
private struct AussageprobeView: View {
    let anfang: Aussageprobe
    let fach: Reisefach
    let ton: Lernstimmen
    @State private var probe: Aussageprobe
    @Binding var offen: Bool
    @Binding var sprung: String?
    @State private var schliessen = false
    @State private var spiel: Antwortvergleich?
    @State private var erste = Lernnotiz()
    @State private var zweite = Lernnotiz()
    @State private var sitzung = UUID()
    @State private var zurücksetzen = false
    @FocusState private var tippt: Bool
    @FocusState private var ändert: Bool
    @Environment(\.scenePhase) private var phase
    @AccessibilityFocusState private var fokus: String?

    init(anfang: Aussageprobe, fach: Reisefach, ton: Lernstimmen,
         offen: Binding<Bool>, sprung: Binding<String?>) {
        _offen = offen
        _sprung = sprung
        self.anfang = anfang
        self.fach = fach
        self.ton = ton
        _probe = State(initialValue: anfang)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Button {
                unterbrechen()
                if offen {
                    if hatEntwurf {
                        schliessen = true
                        zurücksetzen = true
                    } else { zuklappen() }
                } else {
                    offen = true
                    zeige("aussage-frage")
                }
            } label: {
                Label("Stimmt das?", systemImage: offen ? "chevron.up" : "chevron.down")
                    .font(.headline).frame(minHeight: 44)
            }.accessibilityValue(offen ? "Geöffnet" : "Geschlossen")
                .id("aussage-start").accessibilityFocused($fokus, equals: "aussage-start")
                .accessibilityIdentifier("aussage-start")
            if offen {
                Text("Zum Ausprobieren. Diese Übung bleibt ausserhalb des Hefts.").font(.callout)
                zeile(probe.aussage, "aussage-frage")
                ton.deutsch("So geht es", probe.bedienung, id: "aussage-ablauf")
                if let tipp = probe.tipp { zeile(tipp, "aussage-tipp") }
                if let ergebnis = probe.rückmeldung, let folge = probe.folge {
                    zeile(ergebnis, "aussage-ergebnis")
                    anschluss(folge)
                } else {
                    if !probe.tippOffen {
                        Button("Einen Hinweis holen") {
                            ton.stoppen()
                            probe.helfen()
                            zeige("aussage-tipp")
                        }.frame(minHeight: 44).accessibilityIdentifier("aussage-hilfe")
                    }
                    option(true)
                    option(false)
                    Button("Meine Wahl prüfen") {
                        ton.stoppen()
                        probe.prüfen()
                        zeige("aussage-ergebnis")
                    }.buttonStyle(.borderedProminent).controlSize(.large)
                        .disabled(probe.wahl == nil).accessibilityIdentifier("aussage-pruefen")
                }
                Button("Ton stoppen", action: ton.stoppen)
                    .frame(minHeight: 44).accessibilityIdentifier("aussage-stopp")
                if ton.fehlt { Tonhinweis() }
            }
        }
        .padding(16).frame(maxWidth: .infinity, alignment: .leading)
        .background(.teal.opacity(0.09), in: RoundedRectangle(cornerRadius: 18))
        .disabled(phase != .active)
        .onChange(of: phase) {
            if phase != .active { unterbrechen(); leeren(); offen = false }
        }
        .onDisappear { unterbrechen(); leeren() }
        .alert(schliessen ? "Übung schliessen?" : "Neue Runde beginnen?", isPresented: $zurücksetzen) {
            Button("Behalten", role: .cancel) { schliessen = false }
            Button(schliessen ? "Entwürfe löschen und schliessen" : "Entwürfe löschen und neu beginnen",
                   role: .destructive) {
                if schliessen { zuklappen() } else { neu() }
            }.accessibilityIdentifier("aussage-bestaetigen")
        } message: {
            Text("Deine beiden Entwürfe in dieser Übung verschwinden.")
        }
    }

    private func unterbrechen() {
        tippt = false
        ändert = false
        ton.stoppen()
    }

    private func leeren() {
        sitzung = UUID()
        erste = Lernnotiz()
        zweite = Lernnotiz()
        spiel = nil
        zurücksetzen = false
        schliessen = false
        probe = anfang
    }

    private var hatEntwurf: Bool {
        erste.hatInhalt || zweite.hatInhalt || erste.skizze.kannVor || zweite.skizze.kannVor
    }

    private func zuklappen() {
        leeren()
        offen = false
        zeige("aussage-start")
    }

    private func zeige(_ ziel: String) {
        guard phase == .active else { return }
        fokus = ziel
        sprung = ziel
    }

    private func neu() {
        unterbrechen()
        leeren()
        zeige("aussage-frage")
    }

    private func option(_ wert: Bool) -> some View {
        Button {
            ton.stoppen()
            probe.wählen(wert)
        } label: {
            let symbol = wert ? "checkmark.circle" : "xmark.circle"
            Label(wert ? "Stimmt" : "Stimmt nicht", systemImage: symbol + (probe.wahl == wert ? ".fill" : ""))
                .frame(minHeight: 44)
        }.buttonStyle(.bordered).accessibilityAddTraits(probe.wahl == wert ? .isSelected : [])
            .accessibilityIdentifier(wert ? "aussage-ja" : "aussage-nein")
    }

    @ViewBuilder private func zeile(_ text: String, _ id: String) -> some View {
        let titel: String = switch id {
        case "aussage-frage": "Aussage hören"
        case "aussage-tipp": "Hinweis hören"
        case "aussage-ergebnis": "Begründung hören"
        case "aussage-weiter": "Neue Aufgabe hören"
        case "aussage-beispiel": "Beispielantwort hören"
        case "aussage-kriterium": "Erklärung zum Beispiel hören"
        case "aussage-rueckfrage": "Rückfrage hören"
        case "aussage-offen": "Unvollständige Idee hören"
        case "ideen-text": "Andere Idee hören"
        case "ideen-grund": "Erklärung zur Einordnung hören"
        default: "Text hören"
        }
        let lesetext = Reisekarte.sprechtext(text, fach: fach)
        let fremd = fach == .englisch || fach == .franzoesisch
        Text(text).fixedSize(horizontal: false, vertical: true)
            .accessibilityLabel(Text(lesetext))
            .id(id).accessibilityFocused($fokus, equals: id).accessibilityIdentifier(id)
        Lesetasten(titel: titel, text: fremd ? text : lesetext, fach: fach, ton: ton)
            .id(id + "-ton").accessibilityIdentifier(id + "-ton")
    }
}

@MainActor
private extension AussageprobeView {
    private func entwurf(zweit: Bool) -> Binding<Lernnotiz> {
        let gültig = sitzung
        return Binding(get: {
            guard gültig == sitzung else { return Lernnotiz() }
            return zweit ? zweite : erste
        }, set: { notiz in
            guard gültig == sitzung, phase == .active, offen, probe.geprüft, !zurücksetzen else { return }
            if zweit { zweite = notiz } else { erste = notiz }
        })
    }

    @ViewBuilder func anschluss(_ frage: String) -> some View {
        Text("Deine Idee").font(.headline).accessibilityAddTraits(.isHeader)
        zeile(frage, "aussage-weiter")
        Text("Erzähle, schreibe oder zeichne. Lass Namen und Adressen weg. Beim Schliessen der Übung oder Wechseln der App verschwinden die Entwürfe. Sie werden nicht bewertet.")
            .font(.callout).fixedSize(horizontal: false, vertical: true)
        Lernentwurf(notiz: entwurf(zweit: false), mitSchreibknopf: false, tastatur: $tippt,
                    abschnitt: .ersteIdee, anschluss: true)
            .id(sitzung)
        Button {
            unterbrechen()
            probe.vergleichen()
            zeige(probe.verglichen ? "aussage-beispiel" : "aussage-weiter")
        } label: {
            Label(probe.verglichen ? "Beispiel ausblenden" : "Mit einem Beispiel vergleichen",
                  systemImage: "book").frame(minHeight: 44)
        }.accessibilityIdentifier("aussage-vergleich")
        if let beispiel = probe.beispiel, let grund = probe.hinsehen,
           let lücke = probe.offeneIdee, let frage = probe.rückfrage {
            Text("Eine mögliche Antwort").font(.headline)
            zeile(beispiel, "aussage-beispiel")
            zeile(grund, "aussage-kriterium")
            Text("Eine Idee zum Weiterdenken").font(.headline)
            zeile("In dieser Idee fehlt noch etwas. " + lücke, "aussage-offen")
            zeile(frage, "aussage-rueckfrage")
            if let paar = Heftrechnung.für(probe.id) {
                HeftrechnungView(start: paar, ton: ton, sprung: $sprung, vorbereiten: unterbrechen)
            }
        }
        ideen
        Lernentwurf(notiz: entwurf(zweit: true), mitSchreibknopf: false, tastatur: $ändert,
                    abschnitt: .weitereIdee, anschluss: true)
            .id("neu-" + sitzung.uuidString)
        Button("Aussage neu prüfen") {
            unterbrechen()
            if hatEntwurf {
                schliessen = false
                zurücksetzen = true
            } else { neu() }
        }.frame(minHeight: 44).accessibilityIdentifier("aussage-neu")
    }

    @ViewBuilder private var ideen: some View {
        if let r = spiel {
            VStack(alignment: .leading, spacing: 12) {
                Text("Andere Idee · \(r.nummer) von 3").font(.headline).accessibilityAddTraits(.isHeader)
                Text("Passt die Idee zur neuen Aufgabe? Sie stammt aus dem Lernmaterial.").font(.callout)
                zeile(r.antwort, "ideen-text")
                ton.deutsch("Schritte hören", r.bedienung, id: "ideen-ablauf")
                if let grund = r.erklärung {
                    zeile(grund, "ideen-grund")
                    if r.beendet {
                        Text(r.bedienung).font(.headline).accessibilityIdentifier("ideen-ende")
                    } else {
                        Button {
                            unterbrechen()
                            spiel?.weiter(von: r.nummer)
                            zeige("ideen-text")
                        } label: {
                            Label("Nächste Idee", systemImage: "arrow.right").frame(minHeight: 44)
                        }.accessibilityIdentifier("ideen-weiter")
                    }
                } else {
                    urteil(.passt, "checkmark.circle", r)
                    urteil(.falsch, "xmark.circle", r)
                    urteil(.offen, "questionmark.circle", r)
                    Button("Einordnung prüfen") {
                        unterbrechen()
                        spiel?.prüfen(für: r.nummer)
                        zeige("ideen-grund")
                    }.buttonStyle(.borderedProminent).frame(minHeight: 44)
                        .disabled(r.wahl == nil).accessibilityIdentifier("ideen-pruefen")
                }
            }
            .padding(12).frame(maxWidth: .infinity, alignment: .leading)
            .background(.background, in: RoundedRectangle(cornerRadius: 14))
            .id("idee-" + String(r.nummer))
        } else {
            Button {
                unterbrechen()
                spiel = probe.antworten(Int.random(in: 0..<6))
                zeige("ideen-text")
            } label: {
                Label("Drei andere Ideen prüfen", systemImage: "rectangle.stack").frame(minHeight: 44)
            }.buttonStyle(.bordered).accessibilityIdentifier("ideen-start")
        }
    }

    private func urteil(_ wert: Antwortvergleich.Urteil, _ symbol: String, _ r: Antwortvergleich) -> some View {
        Button {
            unterbrechen()
            spiel?.wählen(wert, für: r.nummer)
        } label: {
            Label(wert.titel, systemImage: symbol + (r.wahl == wert ? ".fill" : ""))
                .multilineTextAlignment(.leading).frame(minHeight: 44)
        }
        .buttonStyle(.bordered)
        .accessibilityAddTraits(r.wahl == wert ? .isSelected : [])
        .accessibilityIdentifier("ideen-" + wert.rawValue)
    }
}

/// Der freiwillige Vergleich hat keine Schreibverbindung zum Reiseheft.
@MainActor
private struct LektionswahlView: View {
    let lektion: Lernlektion
    let ton: Lernstimmen
    let mitTipp: Bool
    @Binding var sprung: String?
    @Binding var runde: Lektionswahl?
    @Binding var notiz: Lernnotiz
    @Binding var sitzung: UUID
    @State private var rückkehr = false
    @State private var löschen = false
    @Environment(\.scenePhase) private var phase
    @AccessibilityFocusState private var fokus: String?
    @FocusState private var schreibt: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Button {
                guard phase == .active else { return }
                if runde == nil {
                    ton.stoppen()
                    runde = Lektionswahl.für(lektion, mitTipp: mitTipp)
                    zeige("wahl-frage")
                } else if notiz.hatInhalt || notiz.skizze.kannVor {
                    ton.stoppen()
                    schreibt = false
                    löschen = true
                } else { beenden() }
            } label: {
                Label("Welche Idee passt?", systemImage: runde == nil ? "chevron.down" : "chevron.up")
                    .font(.headline).frame(minHeight: 44)
            }
            .id("wahl-start")
            .accessibilityValue(runde == nil ? "Geschlossen" : "Geöffnet")
            .accessibilityFocused($fokus, equals: "wahl-start")
            .accessibilityIdentifier("wahl-start")
            if let r = runde {
                Text("Zum Üben ohne Eintrag. Wenn du die Übung schliesst oder die App verlässt, verschwinden Auswahl, Text und Zeichnung.")
                    .font(.callout).fixedSize(horizontal: false, vertical: true)
                switch r.phase {
                case .wählen, .überdenken: auswahl(r)
                case .begründen: erklärung(r)
                case .anwenden, .vergleichen: transfer(r)
                }
                Button("Ton stoppen", action: ton.stoppen)
                    .frame(minHeight: 44).accessibilityIdentifier("wahl-stopp")
                if ton.fehlt { Tonhinweis() }
            }
        }
        .padding(16).frame(maxWidth: .infinity, alignment: .leading)
        .background(.teal.opacity(0.09), in: RoundedRectangle(cornerRadius: 18))
        .disabled(phase != .active).privacySensitive()
        .alert("Übung schliessen?", isPresented: $löschen) {
            Button("Behalten", role: .cancel) {}
            Button("Entwurf löschen und schliessen", role: .destructive) { beenden() }
        } message: {
            Text("Dein Text und deine Zeichnung in dieser Übung verschwinden.")
        }
        .onChange(of: phase) {
            if phase != .active {
                if runde != nil { rückkehr = true }
                schreibt = false
                fokus = nil
                löschen = false
            } else if rückkehr {
                rückkehr = false
                zeige("wahl-start")
            }
        }
        .onDisappear { ton.stoppen(); schreibt = false }
    }

    private func zeige(_ ziel: String) {
        sprung = ziel
        fokus = ziel
    }

    private func leeren() {
        ton.stoppen()
        schreibt = false
        löschen = false
        sitzung = UUID()
        notiz = Lernnotiz()
        runde = nil
        fokus = nil
    }

    private func beenden() {
        leeren()
        if phase == .active { zeige("wahl-start") }
    }

    private func ändern(_ r: Lektionswahl, _ aktion: Lektionswahl.Aktion, zu ziel: String? = nil) {
        guard phase == .active, !löschen, runde == r else { return }
        var neu = r
        guard neu.ausführen(aktion) else { return }
        ton.stoppen()
        schreibt = false
        runde = neu
        if aktion == .prüfen || aktion == .zeigen {
            zeige(neu.phase == .begründen ? "wahl-ergebnis" : "wahl-rueckmeldung")
        } else if let ziel { zeige(ziel) }
    }

    private func wortlaut(_ text: String, _ id: String) -> some View {
        Text(text).fixedSize(horizontal: false, vertical: true)
            .accessibilityLabel(Text(lektion.sprechtext(text)))
            .accessibilityFocused($fokus, equals: id).accessibilityIdentifier(id)
    }

    @ViewBuilder private func zeile(_ text: String, _ id: String, _ titel: String) -> some View {
        wortlaut(text, id).id(id)
        hören(text, titel, id)
    }

    @ViewBuilder private func lesefrage(_ r: Lektionswahl, _ id: String, _ titel: String) -> some View {
        let teile = r.lesefrage
        if let lesetext = teile.lesetext {
            // Zum Anfang des Textes scrollen, den Fokus auf die Frage legen.
            VStack(alignment: .leading, spacing: 12) {
                wortlaut(lesetext, id + "-lesetext")
                wortlaut(teile.frage, id).font(.headline)
                Lesefenster(text: lesetext, fach: .deutsch, ort: id + "-lesetext", beimÖffnen: ton.stoppen)
                hören(teile.frage, titel, id)
                if ton.stimmen[.deutsch] != nil {
                    hören(lesetext, "Lesetext hören", id + "-lesetext")
                }
            }
            .id(id)
        } else {
            zeile(teile.frage, id, titel)
        }
    }

    private func hören(_ text: String, _ titel: String, _ id: String) -> some View {
        let fremd = lektion.fach == .englisch || lektion.fach == .franzoesisch
        return Lesetasten(titel: titel, text: fremd ? text : lektion.sprechtext(text),
                          fach: lektion.fach, ton: ton)
            .id(id + "-ton").accessibilityIdentifier(id + "-ton")
    }

    @ViewBuilder private func auswahl(_ r: Lektionswahl) -> some View {
        lesefrage(r, "wahl-frage", "Frage hören")
        if let text = r.rückmeldung {
            zeile(text, "wahl-rueckmeldung", "Rückmeldung hören")
            if let i = r.ersteWahl {
                Text("Deine erste Wahl").font(.headline)
                zeile(r.antworten[i], "wahl-erste", "Erste Wahl hören")
            }
        }
        if let tipp = r.tipp {
            Text("Tipp").font(.headline)
            zeile(tipp, "wahl-tipp", "Tipp hören")
        } else {
            Button("Tipp anschauen") { ändern(r, .tipp, zu: "wahl-tipp") }
                .frame(minHeight: 44).accessibilityIdentifier("wahl-hilfe")
        }
        ForEach(r.antworten.indices, id: \.self) { i in
            Button { ändern(r, .wählen(i)) } label: {
                Label(r.antworten[i], systemImage: r.wahl == i ? "checkmark.circle.fill" : "circle")
                    .multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
            }
            .buttonStyle(.bordered)
            .accessibilityLabel(Text(lektion.sprechtext(r.antworten[i])))
            .accessibilityAddTraits(r.wahl == i ? .isSelected : [])
            .accessibilityIdentifier("wahl-antwort-\(i)")
            hören(r.antworten[i], "Idee \(i + 1) hören", "wahl-antwort-\(i)")
        }
        Button("Meine Wahl prüfen") { ändern(r, .prüfen) }
            .buttonStyle(.borderedProminent).frame(minHeight: 44)
            .disabled(r.wahl == nil).accessibilityIdentifier("wahl-pruefen")
        if r.phase == .überdenken {
            Button("Ohne zweite Antwort auflösen") { ändern(r, .zeigen) }
                .frame(minHeight: 44).accessibilityIdentifier("wahl-zeigen")
        }
    }

    @ViewBuilder private func erklärung(_ r: Lektionswahl) -> some View {
        if let text = r.rückmeldung, let antwort = r.richtigeAntwort, let grund = r.begründung {
            zeile(text, "wahl-ergebnis", "Ergebnis hören")
            lesefrage(r, "wahl-nochmals", "Frage nochmals hören")
            Text("Das passt").font(.headline)
            zeile(antwort, "wahl-passend", "Passende Idee hören")
            zeile(grund, "wahl-grund", "Begründung hören")
            Button("Jetzt selbst probieren") { ändern(r, .anwenden, zu: "wahl-neu") }
                .buttonStyle(.borderedProminent).frame(minHeight: 44)
                .accessibilityIdentifier("wahl-weiter")
        }
    }

    private var entwurf: Binding<Lernnotiz> {
        let token = sitzung
        return Binding(get: { token == sitzung ? notiz : Lernnotiz() }, set: { wert in
            guard token == sitzung, phase == .active, runde?.neueFrage != nil, !löschen else { return }
            notiz = wert
        })
    }

    @ViewBuilder private func transfer(_ r: Lektionswahl) -> some View {
        if r.neueFrage != nil {
            lesefrage(r, "wahl-neu", "Neue Frage hören")
            Text("Sag oder zeige deinen Weg. Du vergleichst ihn selbst.").font(.callout)
            Lernentwurf(notiz: entwurf, mitSchreibknopf: false, tastatur: $schreibt, wahlaufgabe: true)
                .id(sitzung)
            if let beispiel = r.beispiel {
                Text("Eine mögliche Lösung").font(.headline)
                zeile(beispiel, "wahl-beispiel", "Beispiel hören")
                if let paar = Heftrechnung.für(lektion.id) {
                    HeftrechnungView(start: paar, ton: ton, sprung: $sprung) { schreibt = false }
                }
                Button("Beispiel ausblenden") { ändern(r, .verdecken, zu: "wahl-neu") }
                    .frame(minHeight: 44).accessibilityIdentifier("wahl-verdecken")
            } else {
                Button("Mit einem Beispiel vergleichen") { ändern(r, .vergleichen, zu: "wahl-beispiel") }
                    .buttonStyle(.borderedProminent).frame(minHeight: 44)
                    .accessibilityIdentifier("wahl-vergleichen")
            }
        }
    }
}

/// Zusatzrunde mit eigener Zahleneingabe. Kein Zugriff auf den freien Entwurf.
@MainActor
private struct HeftrechnungView: View {
    let start: Heftrechnung
    let ton: Lernstimmen
    @Binding var sprung: String?
    let vorbereiten: () -> Void
    @State private var runde: Heftrechnung?
    @Environment(\.scenePhase) private var phase
    @AccessibilityFocusState private var fokus: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Button {
                guard phase == .active else { return }
                vorbereiten()
                ton.stoppen()
                runde = runde == nil ? start : nil
                zeige(runde == nil ? "zahl-start" : "zahl-frage")
            } label: {
                Label("Mit neuen Zahlen üben", systemImage: runde == nil ? "chevron.down" : "chevron.up")
                    .font(.headline).frame(minHeight: 48).multilineTextAlignment(.leading)
            }
            .accessibilityValue(runde == nil ? "Geschlossen" : "Geöffnet")
            .id("zahl-start").accessibilityIdentifier("zahl-start")
            .accessibilityFocused($fokus, equals: "zahl-start")
            if let r = runde {
                zeile("Rechenfrage \(r.nummer) von 2. " + r.frage, "zahl-frage", "Rechenfrage hören")
                if r.offen {
                    Text("Tippe deine Zahl ein. Nur diese Zahl wird verglichen. Beim Zuklappen wird sie gelöscht.")
                        .font(.callout).fixedSize(horizontal: false, vertical: true)
                    tasten(r)
                } else if !r.eingabe.isEmpty {
                    Text((r.stand == .gezeigt ? "Zuletzt eingetippt " : "Deine Zahl ") + r.eingabe)
                        .font(.headline).accessibilityIdentifier("zahl-eingabe")
                }
                if let meldung = r.rückmeldung {
                    zeile(meldung, "zahl-antwort", "Rückmeldung hören")
                }
                if let weg = r.weg {
                    zeile(weg, "zahl-weg", "Rechenweg hören")
                    if r.möglich(.weiter) {
                        Button("Zweite Rechenfrage") { ändern(r, .weiter, zu: "zahl-frage") }
                            .buttonStyle(.borderedProminent).frame(minHeight: 48)
                            .accessibilityIdentifier("zahl-weiter")
                    } else {
                        Button("Beide nochmals üben") {
                            guard phase == .active, runde == r else { return }
                            vorbereiten()
                            ton.stoppen()
                            runde = start
                            zeige("zahl-frage")
                        }.frame(minHeight: 48).accessibilityIdentifier("zahl-neu")
                    }
                } else {
                    if r.stand == .nochmals {
                        Button("Meine Zahl ändern") { zeige("zahl-eingabe") }
                            .frame(minHeight: 48).accessibilityIdentifier("zahl-aendern")
                    }
                    if let schritt = r.schritt {
                        zeile(schritt, "zahl-schritt", "Zwischenschritt hören")
                        Button("Rechenweg zeigen") { ändern(r, .vorrechnen, zu: "zahl-antwort") }
                            .frame(minHeight: 48).accessibilityIdentifier("zahl-zeigen")
                    } else {
                        Button("Einen Schritt anschauen") { ändern(r, .schritt, zu: "zahl-schritt") }
                            .frame(minHeight: 48).accessibilityIdentifier("zahl-hilfe")
                    }
                }
            }
        }
        .padding(12).frame(maxWidth: .infinity, alignment: .leading)
        .background(.background, in: RoundedRectangle(cornerRadius: 14))
        .privacySensitive().disabled(phase != .active)
        .onChange(of: phase) {
            if phase != .active { ton.stoppen(); runde = nil; fokus = nil }
        }
        .onDisappear { ton.stoppen(); runde = nil }
    }

    private func zeige(_ id: String) {
        sprung = id
        fokus = id
    }

    private func ändern(_ vorher: Heftrechnung, _ aktion: Heftrechnung.Aktion, zu ziel: String? = nil) {
        guard phase == .active, runde == vorher else { return }
        var neu = vorher
        guard neu.ausführen(aktion) else { return }
        vorbereiten()
        ton.stoppen()
        runde = neu
        if let ziel { zeige(ziel) }
    }

    @ViewBuilder private func zeile(_ text: String, _ id: String, _ titel: String) -> some View {
        let hörtext = Reisekarte.sprechtext(text, fach: .mathematik)
        Text(text).fixedSize(horizontal: false, vertical: true)
            .accessibilityLabel(Text(hörtext))
            .id(id).accessibilityIdentifier(id).accessibilityFocused($fokus, equals: id)
        ton.deutsch(titel, hörtext, id: id)
    }

    private func ziffer(_ n: Int, _ r: Heftrechnung) -> some View {
        Button {
            ändern(r, .ziffer(n))
        } label: {
            Text(String(n)).font(.title2.monospacedDigit())
                .frame(maxWidth: .infinity, minHeight: 48).contentShape(Rectangle())
        }
        .accessibilityLabel("Ziffer \(n)").accessibilityIdentifier("zahl-ziffer-\(n)")
        .disabled(!r.möglich(.ziffer(n)))
    }

    @ViewBuilder private func tasten(_ r: Heftrechnung) -> some View {
        Text("Deine Zahl " + (r.eingabe.isEmpty ? "…" : r.eingabe))
            .font(.title2.bold().monospacedDigit()).fixedSize(horizontal: false, vertical: true)
            .id("zahl-eingabe").accessibilityIdentifier("zahl-eingabe")
            .accessibilityFocused($fokus, equals: "zahl-eingabe")
        Grid(horizontalSpacing: 8, verticalSpacing: 8) {
            ForEach(0..<3, id: \.self) { reihe in
                GridRow {
                    ForEach(1...3, id: \.self) { stelle in ziffer(reihe * 3 + stelle, r) }
                }
            }
            GridRow {
                ziffer(0, r)
                Button { ändern(r, .löschen) } label: {
                    Image(systemName: "delete.left").frame(maxWidth: .infinity, minHeight: 48)
                        .contentShape(Rectangle())
                }
                .gridCellColumns(2).accessibilityLabel("Letzte Ziffer löschen")
                .accessibilityIdentifier("zahl-loeschen").disabled(!r.möglich(.löschen))
            }
        }
        .frame(maxWidth: 440).buttonStyle(.bordered)
        Button("Zahl prüfen") { ändern(r, .prüfen, zu: "zahl-antwort") }
            .buttonStyle(.borderedProminent).frame(minHeight: 48)
            .disabled(!r.möglich(.prüfen)).accessibilityIdentifier("zahl-pruefen")
    }
}

/// Eigener Tonauftrag, ohne Zugriff auf Antworten oder Lernstand.
@MainActor
private struct Hörmenü: View {
    @Environment(\.scenePhase) private var phase
    @Environment(\.accessibilityVoiceOverEnabled) private var voiceOver
    @AccessibilityFocusState private var fokus: Bool
    @State private var wahl: Hörwahl
    @State private var ton = Vorleseauftrag()
    @State private var stimme: String?
    @State private var geprüft = false
    @State private var angefordert = true
    @State private var fehlt = false
    @State private var offen = false

    init(_ start: Hörwahl) {
        _wahl = State(initialValue: start)
    }

    var body: some View {
        ScrollViewReader { scroll in
            ScrollView {
                VStack(spacing: 18) {
                    Text(wahl.eintrag == nil ? "\(wahl.stufe). Klasse" : wahl.fach.titel)
                        .font(.headline).foregroundStyle(.secondary)
                        .id("hoerwahl-kopf")
                    Fachbild(fach: wahl.fach)
                    Text(wahl.name).font(.title.bold())
                        .accessibilityAddTraits(.isHeader)
                        .accessibilityLabel(Text(voiceOver ? "Auswahl" : wahl.name))
                        .accessibilityValue(Text(voiceOver ? wahl.name + ". " + wahl.position : wahl.position))
                        .accessibilityAdjustableAction { richtung in
                            switch richtung {
                            case .increment: gehe(.weiter)
                            case .decrement: gehe(.zurück)
                            @unknown default: break
                            }
                        }
                        .accessibilityFocused($fokus)
                        .accessibilityIdentifier("hoerwahl-name")
                    Text(wahl.position).font(.headline).accessibilityHidden(true)
                    blättern
                    ziel
                    if wahl.eintrag != nil {
                        Button { gehe(.zuDenFächern) } label: {
                            Label("Zurück zu den Fächern", systemImage: "arrow.uturn.backward")
                                .frame(minHeight: 44)
                        }.accessibilityIdentifier("hoerwahl-faecher")
                    }
                    if !geprüft {
                        ProgressView("Stimme suchen …")
                    } else if stimme == nil {
                        Text("Keine deutsche Stimme verfügbar. Du kannst mit den Pfeilen blättern und die Seite öffnen.")
                            .accessibilityIdentifier("hoerwahl-stumm")
                    }
                    if fehlt { Tonhinweis() }
                    Text(wahl.eintrag == nil
                         ? "Mit «Themen» öffnest du das Fach."
                         : "Mit «Lernseite öffnen» kommst du zur Erklärung. Der Zurückpfeil führt wieder hierher.")
                        .font(.callout).fixedSize(horizontal: false, vertical: true)
                }
                .multilineTextAlignment(.center)
                .frame(maxWidth: 540)
                .padding().frame(maxWidth: .infinity)
            }
            .onChange(of: wahl.position) {
                scroll.scrollTo("hoerwahl-kopf", anchor: .top)
            }
        }
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button(action: stoppen) {
                    Label("Ton stoppen", systemImage: "stop.circle").frame(minWidth: 44, minHeight: 44)
                }.accessibilityIdentifier("hoerwahl-stopp")
            }
        }
        .navigationTitle("Fächer hören")
        .navigationBarTitleDisplayMode(.inline)
        .navigationDestination(isPresented: $offen) {
            if let eintrag = wahl.eintrag {
                LernlektionView(lektion: eintrag.lektion)
            }
        }
        .task {
            let id = await ton.stimme(für: ["de-CH", "de-DE"])
            guard !Task.isCancelled else { return }
            stimme = id
            geprüft = true
            if angefordert { vorlesen() }
        }
        .onChange(of: phase) { if phase != .active { stoppen() } }
        .onAppear { if voiceOver { fokus = true } }
        .onChange(of: voiceOver) {
            stoppen()
            if voiceOver && !offen && phase == .active { fokus = true }
        }
        .onDisappear { stoppen() }
    }

    private var blättern: some View {
        HStack(spacing: 12) {
            Button { gehe(.zurück) } label: {
                Image(systemName: "arrow.left").frame(width: 48, height: 48)
            }
            .accessibilityLabel(wahl.eintrag == nil ? "Voriges Fach" : "Voriges Thema")
            .accessibilityIdentifier("hoerwahl-zurueck")
            Button { vorlesen(manuell: true) } label: {
                Image(systemName: "speaker.wave.2.fill").frame(width: 48, height: 48)
            }
            .disabled(stimme == nil)
            .accessibilityLabel("Auswahl vorlesen")
            .accessibilityIdentifier("hoerwahl-hoeren")
            Button { gehe(.weiter) } label: {
                Image(systemName: "arrow.right").frame(width: 48, height: 48)
            }
            .accessibilityLabel(wahl.eintrag == nil ? "Nächstes Fach" : "Nächstes Thema")
            .accessibilityIdentifier("hoerwahl-weiter")
        }
        .font(.system(size: 25, weight: .bold))
        .buttonStyle(.bordered)
    }

    @ViewBuilder private var ziel: some View {
        if wahl.eintrag == nil {
            Button { gehe(.insFach) } label: {
                Label("Themen", systemImage: "folder.fill")
                    .font(.title2.bold()).frame(maxWidth: .infinity, minHeight: 52)
            }.buttonStyle(.borderedProminent).accessibilityIdentifier("hoerwahl-themen")
        } else {
            Button {
                guard phase == .active, !offen else { return }
                stoppen()
                offen = true
            } label: {
                Label("Lernseite öffnen", systemImage: "book.fill")
                    .font(.title2.bold()).frame(maxWidth: .infinity, minHeight: 52)
            }.buttonStyle(.borderedProminent).accessibilityIdentifier("hoerwahl-oeffnen")
        }
    }

    private func gehe(_ schritt: Hörwahl.Schritt) {
        guard phase == .active, !offen, wahl.gehe(schritt) else { return }
        stoppen()
        if voiceOver {
            fokus = true
        } else if geprüft {
            vorlesen()
        } else {
            angefordert = true
        }
    }

    private func vorlesen(manuell: Bool = false) {
        angefordert = false
        guard phase == .active, !offen, manuell || !voiceOver, let stimme else { return }
        let text = wahl.ansage + (wahl.eintrag == nil ? " Die Taste heisst Themen." : " Tippe auf Lernseite öffnen. Der Zurückpfeil führt wieder hierher.")
        guard !ton.bearbeitet(text, stimmenID: stimme) else { return }
        fehlt = false
        ton.sprich(text, stimmenID: stimme) { fehlt = true }
    }

    private func stoppen() {
        angefordert = false
        fehlt = false
        ton.stoppe()
    }
}
