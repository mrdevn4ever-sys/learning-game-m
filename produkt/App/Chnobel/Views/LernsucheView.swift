import PencilKit
import SwiftUI
import TaskEngine

/// Die Eingabe ist flüchtig. Nur Lernseiten und feste Hinweise erscheinen
/// als Ergebnisse, auch bei einer unbekannten oder privaten Frage.
@MainActor
struct LernsucheView: View {
    let kanton: Reisekanton
    let stufe: Int
    var einstieg: Lernsuche.Hausfund? = nil
    @Environment(\.scenePhase) private var phase
    @FocusState private var schreibt: Bool
    @AccessibilityFocusState private var hinweisFokus: Int?
    @AccessibilityFocusState private var textFokus: String?
    @State private var lesestart: String?
    @State private var zahlprüfung = 0
    @State private var index: Lernsuche?
    @State private var geladen: String?
    @State private var einstiegOffen = true
    @State private var frage = ""
    @State private var liste = Wissensbibliothek.Frageliste()
    @State private var entdecken = false
    @State private var filterOffen = false
    @State private var listenanker: String?
    @State private var rückweg = Wissensrückweg()
    @State private var vergleichsstart: Fragefaden?
    @State private var vergleichshilfen = Kartenvergleich.Hilfen()
    @State private var zumVergleich: Kartenvergleich.Rückkehr?
    @State private var faden: Fragefaden?
    @State private var vergleich: Kartenvergleich?
    @State private var bild: Bildfund?
    @State private var bildseite = BildfundView.Seite.wörter
    @State private var auswahl = [Fragefaden]()
    @State private var lesefragen = [Lernsuche.Lesefrage]()
    @State private var fortsetzung = false
    private var zeigtAussage: Bool { faden?.istHeftfrage == true }

    private var zeigtKarte: Bool {
        frage.isEmpty && lesefragen.isEmpty && (faden?.karte != nil || fortsetzung || zeigtAussage)
    }
    @State private var ergebnis = Lernsuche.Ergebnis.leer
    @State private var waage: Rechenwaage?
    @State private var bruchaufgabe: Bruchwerkstatt?
    @State private var zählerOffen = false
    @State private var bruchfehler: Bruchwerkstatt.Fehler?
    @State private var nummer = 0
    @State private var karten = [Lernstation]()
    @State private var sachwissen = [Lernstation]()
    @State private var stellen = [Lernsuche.Lesestelle]()
    private var profil: String { "\(kanton.rawValue)-\(stufe)" }

    var body: some View {
        ScrollViewReader { scroll in
            inhalt
                .onChange(of: nummer) {
                    guard phase == .active else { return }
                    if entdecken && listenanker != nil { return }
                    if !lesefragen.isEmpty, frage.isEmpty {
                        scroll.scrollTo("lesefrage-wahl", anchor: .top)
                        textFokus = "lesefrage-wahl"
                        return
                    }
                    if zeigtKarte, faden?.karte != nil, bildseite == .wörter {
                        scroll.scrollTo(zumVergleich == nil ? "wissen-anfang" : "wissen-zum-vergleich", anchor: .top)
                        textFokus = "wissen-anfang"
                        return
                    }
                    switch ergebnis {
                    case .hilfe, .persönlich:
                        scroll.scrollTo(nummer, anchor: .top)
                        hinweisFokus = nummer
                    case .rechnung:
                        scroll.scrollTo("rechnung-start", anchor: .top)
                    default:
                        scroll.scrollTo("suche-start", anchor: .top)
                    }
                }
                .task(id: listenanker) { [ziel = listenanker] in
                    guard let ziel else { return }
                    // Erst nach dem Einfügen der Liste zum sichtbaren Ziel wechseln.
                    await Task.yield()
                    guard !Task.isCancelled, ziel == listenanker else { return }
                    guard listeAktiv, entdecken else { listenanker = nil; return }
                    scroll.scrollTo(ziel, anchor: filterOffen ? .top : .center)
                    await Task.yield()
                    guard !Task.isCancelled, ziel == listenanker else { return }
                    if listeAktiv && entdecken { textFokus = ziel }
                    listenanker = nil
                }
                .onChange(of: lesestart) { _, ziel in
                    guard let ziel else { return }
                    lesestart = nil
                    let treffer = stellen.contains { ziel == "stelle-\(nummer)-\($0.code)" }
                    let auftrag = ziel == "wissen-anfang" && faden?.sicht == .zeigen
                    let karte = zeigtKarte && bildseite == .wörter &&
                        (auftrag || ziel == "wissen-beleg" || ziel == "wissen-probe")
                    guard phase == .active, frage.isEmpty, treffer || karte else { return }
                    scroll.scrollTo(ziel, anchor: .top)
                    textFokus = ziel
                }
                .onChange(of: zahlprüfung) {
                    guard phase == .active, frage.isEmpty, case .rechnung = ergebnis else { return }
                    scroll.scrollTo("lernsuche-zahlhinweis", anchor: .top)
                }
        }
    }

    private var suchfeld: some View {
        Section {
            TextField("Ein Wort, eine Frage oder 12 ÷ 3", text: $frage, axis: .vertical)
                .lineLimit(1...3)
                .focused($schreibt)
                .textFieldStyle(.roundedBorder)
                .autocorrectionDisabled()
                .textInputAutocapitalization(.never)
                .privacySensitive()
                .submitLabel(.search)
                .onSubmit { suchen(frage) }
                .accessibilityIdentifier("lernsuche-frage")
                .id("suche-start")
            if frage.isEmpty, vergleich != nil, let ursprung = vergleichsstart {
                Button {
                    let pfad = rückweg
                    karteZeigen(ursprung)
                    rückweg = pfad
                } label: {
                    Label("Zurück zu «" + ursprung.titel + "»", systemImage: "arrow.backward")
                        .multilineTextAlignment(.leading).frame(minHeight: 44)
                }.accessibilityIdentifier("wissen-vom-vergleich")
            }
            if let faden, bildseite == .wörter {
                VStack(alignment: .leading, spacing: 4) {
                    if let eintrag = faden.wahlfrage {
                        Text(eintrag.code).font(.footnote)
                    } else { Text("Zum Thema «\(faden.titel)» kannst du weiterfragen.").font(.footnote) }
                    if zeigtKarte, let kurz = faden.kurzeRückfrage {
                        Button {
                            guard phase == .active, geladen == profil, zeigtKarte,
                                  self.faden == faden, let index else { return }
                            let fund = index.auskunft(kurz, nach: faden)
                            guard fund.leseursprung == faden, !fund.lesefragen.isEmpty else { return }
                            anzeigen(fund)
                        } label: {
                            Label(kurz, systemImage: "bubble.left")
                                .multilineTextAlignment(.leading).frame(minHeight: 44)
                        }
                        .accessibilityHint("Zeigt die ganze Frage zum Auswählen.")
                        .accessibilityIdentifier("wissen-kurz-weiter")
                    }
                    if frage.isEmpty, let letzte = rückweg.vorher {
                        Button {
                            var pfad = rückweg
                            guard let ziel = pfad.zurück() else { return }
                            karteZeigen(ziel)
                            rückweg = pfad
                        } label: {
                            Label("Zurück zu «" + letzte.titel + "»", systemImage: "arrow.backward")
                                .multilineTextAlignment(.leading).frame(minHeight: 44)
                        }.accessibilityIdentifier("wissen-zurueck")
                    }
                    if frage.isEmpty, let eintrag = liste.start {
                        Button {
                            guard phase == .active, eintrag == liste.start else { return }
                            let vorher = liste
                            zurücksetzen()
                            liste = vorher
                            entdecken = true
                            listenanker = "wissen-start-" + eintrag
                        } label: {
                            Label("Zurück zur Frageliste", systemImage: "list.bullet").frame(minHeight: 44)
                        }.accessibilityIdentifier("wissen-zur-liste")
                    }
                    Button("Thema verlassen") { zurücksetzen() }
                        .frame(minHeight: 44)
                        .accessibilityIdentifier("wissen-verlassen")
                }.buttonStyle(.borderless)
            }
            Button { suchen(frage) } label: {
                Label("Im Lernmaterial suchen", systemImage: "magnifyingglass")
                    .frame(minHeight: 44)
            }
            .disabled(index == nil || frage.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            .accessibilityIdentifier("lernsuche-suchen")
            if let zahl = Lernsuche.Rechenweg.direkt(frage) {
                NavigationLink {
                    ZahlenhilfeView(start: zahl.aufgabe)
                } label: {
                    Label("Als Rechnung öffnen", systemImage: "plus.forwardslash.minus")
                        .frame(minHeight: 44)
                }.accessibilityIdentifier("lernsuche-grosse-rechnung")
            }
        } header: {
            Text("Was möchtest du wissen?")
        } footer: {
            Text("Lass Namen, Adressen und Geheimnisse weg. Chnobel sucht auf diesem Gerät in deinen Fächern. Passende Seiten aus anderen Klassen stehen auch dabei.")
        }
    }

    @ViewBuilder private var ausgabe: some View {
        if bildseite == .wörter, zeigtKarte, let faden {
            if let weg = zumVergleich, weg.gilt(für: faden) {
                Button { vergleichZeigen() } label: {
                    Label("Zurück zum Vergleich", systemImage: "arrow.left.arrow.right")
                        .multilineTextAlignment(.leading).frame(minHeight: 44)
                }
                .accessibilityIdentifier("wissen-zum-vergleich").id("wissen-zum-vergleich")
            }
            FragekarteView(faden: faden, wählen: öffnen, vergleichen: vergleichen,
                            lesestart: $lesestart, textFokus: $textFokus).id("karte-\(nummer)")
        }
        if let bild {
            BildfundView(fund: bild, seite: $bildseite) {
                guard phase == .active, geladen == profil, bild == self.bild,
                      bildseite == .vorschlag, let index else { return }
                if let genau = index.bestätigen(bild) { anzeigen(genau) }
                else { bildseite = .wörter }
            }.id("bildfund-\(nummer)")
        }
        // Beim Raten oder vor der Bestätigung auch die übrigen Antworten
        // verdecken. Der Sachfaden bleibt zum Weiterfragen erhalten.
        if bildseite == .wörter { weitereTreffer }
    }

    private var rückfrage: some View {
        let stand = nummer
        return Section {
            Text(lesefragen.count == 1 ? "Meinst du diese Frage?" : "Welche Frage meinst du?")
                .font(.headline)
                .accessibilityAddTraits(.isHeader)
                .accessibilityFocused($textFokus, equals: "lesefrage-wahl")
                .id("lesefrage-wahl")
            if let start = faden, let karte = start.karte {
                Text("Erst die Frage wählen. Dann schauen wir gemeinsam nach, was im Text steht.")
                Button {
                    guard phase == .active, geladen == profil, stand == nummer, frage.isEmpty,
                          start == faden, !lesefragen.isEmpty else { return }
                    öffnen(start)
                } label: {
                    Label("Zurück zu «" + karte.titel + "»", systemImage: "arrow.backward")
                        .multilineTextAlignment(.leading).frame(minHeight: 44)
                }
                .accessibilityIdentifier("lesefrage-zurueck")
            }
            ForEach(lesefragen, id: \.frage) { v in
                VStack(alignment: .leading, spacing: 10) {
                    Text(v.frage).font(.title3).accessibilityIdentifier("lesefrage-wortlaut")
                    Zielton(text: v.frage, fach: .deutsch, freigegeben: true,
                            kennung: "lesefrage-ton", bezeichnung: v.frage) {}
                        .buttonStyle(.borderless)
                    Button("Ja, diese Frage") {
                        guard phase == .active, geladen == profil, stand == nummer, frage.isEmpty,
                              lesefragen.contains(v), let index, let neu = index.bestätigen(v) else { return }
                        anzeigen(neu)
                    }
                    .buttonStyle(.borderedProminent)
                    .frame(minHeight: 44)
                    .accessibilityLabel(Text("Diese Frage öffnen. " + v.frage))
                    .accessibilityIdentifier("lesefrage-bestaetigen")
                }
            }
        }
    }

    @ViewBuilder private var weitereTreffer: some View {
        if !auswahl.isEmpty {
            Section("Meinst du dieses Thema?") {
                ForEach(auswahl, id: \.vorschlagID) { idee in
                    Button(idee.vorschlag) { öffnen(idee) }
                        .multilineTextAlignment(.leading).frame(minHeight: 44)
                        .accessibilityIdentifier("wissen-vorschlag-" + idee.vorschlagID)
                }
            }
        }
        if !sachwissen.isEmpty {
            Section("Im Sachlexikon") {
                ForEach(sachwissen) { s in
                    VStack(alignment: .leading, spacing: 10) {
                        Sachbeleg(station: s)
                        NachlesenTaste(fund: .init(s), kanton: kanton, stufe: stufe)
                    }
                }
            }
        }
        if !karten.isEmpty {
            Section("Aus deinem Wortschatz") {
                ForEach(karten) { s in
                    VStack(alignment: .leading, spacing: 8) {
                        if let wort = s.wort {
                            Text(wort).font(.title2.bold()).environment(\.locale, s.fach.sprachort)
                                .accessibilityIdentifier("lernsuche-ausdruck-" + s.code)
                            Zielton(text: wort, fach: s.fach, freigegeben: true,
                                    kennung: "wort-ton-" + s.code, originalsprache: true,
                                    bezeichnung: wort + " auf " + s.fach.titel) {}
                                .buttonStyle(.borderless)
                        }
                        if let sinn = s.sinn {
                            Text(sinn).font(.title3)
                            Zielton(text: sinn, fach: .deutsch, freigegeben: true,
                                    kennung: "sinn-ton-" + s.code, bezeichnung: "Bedeutung von " + (s.wort ?? s.titel)) {}
                                .buttonStyle(.borderless)
                        }
                        if let satz = s.impuls {
                            DisclosureGroup("Im Beispiel lesen") {
                                Text(satz).environment(\.locale, s.fach.sprachort)
                                Zielton(text: satz, fach: s.fach, freigegeben: true,
                                        kennung: "satz-ton-" + s.code, originalsprache: true,
                                        bezeichnung: "Beispiel auf " + s.fach.titel + " zu " + (s.wort ?? s.titel)) {}
                                    .buttonStyle(.borderless)
                            }.accessibilityIdentifier("lernsuche-satz-" + s.code)
                        }
                        Text("Chnobel · \(s.fach.titel) · \(s.klasse). Klasse · \(s.titel) · \(s.code)").font(.footnote)
                        NachlesenTaste(fund: .init(s), kanton: kanton, stufe: stufe)
                    }.padding(.vertical, 6)
                }
            }
        }
        if !(zeigtKarte && (ergebnis == .unbekannt || fortsetzung || zeigtAussage)) {
            antwort.id(nummer)
        }
        if !stellen.isEmpty { passendeTexte }
    }

    private var inhalt: some View {
        List {
            suchfeld
            if frage.isEmpty && ergebnis == .leer {
                Section {
                    NavigationLink {
                        BruchwerkstattView()
                    } label: {
                        Label("Brüche zeichnen, vergleichen und rechnen", systemImage: "rectangle.split.3x1")
                            .frame(minHeight: 44)
                    }
                    .accessibilityIdentifier("lernsuche-bruchwerkstatt")
                    NavigationLink {
                        FragenheftView(kanton: kanton, stufe: stufe).id(profil)
                    } label: {
                        Label("Fragenheft · \(stufe). Klasse", systemImage: "book.pages")
                            .frame(minHeight: 44)
                    }.accessibilityIdentifier("lernsuche-heft")
                }
            }
            if index == nil {
                ProgressView("Lernseiten ordnen …")
            } else if frage.isEmpty, let vergleich {
                KartenvergleichView(wahl: vergleich, wechseln: vergleichen, öffnen: öffnen, hilfen: $vergleichshilfen)
                    .id("vergleich-\(nummer)")
            } else if frage.isEmpty {
                ausgabe
            }
            if ergebnis != .leer && frage.isEmpty {
                Button("Neue Frage") { zurücksetzen(); schreibt = true }
                    .frame(minHeight: 44)
                    .accessibilityIdentifier("lernsuche-neu")
            }
        }
        .disabled(einstieg != nil && einstiegOffen)
        .writingToolsBehavior(.disabled)
        .privacySensitive()
        .accessibilityHidden(phase != .active)
        .overlay { if phase != .active { Color(uiColor: .systemBackground).ignoresSafeArea() } }
        .navigationTitle("Fragehilfe")
        .navigationBarTitleDisplayMode(.inline)
        .task(id: profil) {
            guard geladen != profil else { return }
            zurücksetzen()
            geladen = nil
            index = nil
            let k = kanton
            let klasse = stufe
            let katalog = await Task.detached(priority: .medium) {
                Lernsuche.lerntexteOrdnen()
                return Lernsuche(kanton: k, stufe: klasse)
            }.value
            guard !Task.isCancelled, kanton == k, stufe == klasse else { return }
            index = katalog
            geladen = profil
        }
        .onChange(of: geladen) { einstiegPrüfen() }
        .onChange(of: phase) {
            if phase == .background {
                einstiegOffen = false
                zurücksetzen()
            } else { einstiegPrüfen() }
        }
    }

    private func einstiegPrüfen() {
        guard einstiegOffen, geladen == profil, phase == .active else { return }
        einstiegOffen = false
        guard frage.isEmpty, !schreibt, let fund = einstieg?.öffnen(kanton, stufe) else { return }
        anzeigen(fund)
    }

    private var passendeTexte: some View {
        Section {
            ForEach(stellen) { fund in
                Lesetreffer(fund: fund, kanton: kanton, stufe: stufe, anker: "stelle-\(nummer)-\(fund.code)",
                            lesestart: $lesestart, textFokus: $textFokus)
                    .id("stelle-\(nummer)-\(fund.code)")
            }
        } header: {
            Text("Passende Stellen zum Nachlesen")
        } footer: {
            Text("Hier findest du bis zu fünf Texte mit deinen Suchwörtern. Lies nach, welcher Text deine Frage beantwortet. Mit dem Code findest du die Stelle wieder.")
        }
    }

    private var listeAktiv: Bool {
        phase == .active && geladen == profil && frage.isEmpty && ergebnis == .leer
    }

    private var frageliste: some View {
        Section {
            Button {
                guard listeAktiv else { return }
                schreibt = false
                entdecken.toggle()
                filterOffen = false
                textFokus = nil
                listenanker = entdecken ? "wissen-filter" : nil
            } label: {
                Label("Fragen entdecken", systemImage: entdecken ? "chevron.down" : "chevron.right")
                    .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                    .contentShape(Rectangle())
            }
            .accessibilityValue(entdecken ? "Geöffnet" : "Geschlossen")
            .accessibilityIdentifier("wissen-entdecken")
            if entdecken {
                themenfilter
                if !filterOffen {
                    let stand = liste.fassung
                    Button {
                        guard listeAktiv, entdecken, !filterOffen else { return }
                        liste.leselängeWechseln(in: stand)
                    } label: {
                        Label("Kurze Antwort zuerst", systemImage: liste.zuerstKurz ? "checkmark.circle.fill" : "circle")
                            .multilineTextAlignment(.leading).frame(minHeight: 44)
                    }
                    .accessibilityValue(liste.zuerstKurz ? "Ein" : "Aus")
                    .accessibilityIdentifier("wissen-kurzstart")
                    Text(liste.umfang).font(.callout)
                        .accessibilityIdentifier("wissen-umfang")
                    ForEach(liste.themen) { thema in
                        fragengruppe(thema)
                    }
                }
            }
        }
    }

    // Eine eigene Taste bleibt beim Auf- und Zuklappen dieselbe Listenzeile.
    // Auch grosse Schrift darf den gewählten Bereich auf mehrere Zeilen verteilen.
    @ViewBuilder private var themenfilter: some View {
        let stand = liste.fassung
        Button {
            guard listeAktiv, entdecken, stand == liste.fassung else { return }
            filterOffen.toggle()
            textFokus = nil
            listenanker = "wissen-filter"
        } label: {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Themenbereich").font(.callout)
                    Text(liste.bereich.rawValue).font(.headline)
                }.multilineTextAlignment(.leading)
                Spacer()
                Image(systemName: filterOffen ? "chevron.up" : "chevron.down")
                    .accessibilityHidden(true)
            }
            .frame(minHeight: 44).contentShape(Rectangle())
        }
        .buttonStyle(.bordered)
        .accessibilityLabel("Themenbereich")
        .accessibilityValue(Text(liste.bereich.rawValue))
        .accessibilityHint(filterOffen ? "Schliesst die Auswahl." : "Zeigt die Themenbereiche.")
        .accessibilityIdentifier("wissen-filter")
        .accessibilityFocused($textFokus, equals: "wissen-filter")
        .id("wissen-filter")
        if filterOffen {
            ForEach(Wissensbibliothek.Bereich.allCases) { b in
                Button {
                    guard listeAktiv, entdecken, filterOffen, stand == liste.fassung else { return }
                    liste.wählen(b)
                    filterOffen = false
                    textFokus = nil
                    listenanker = "wissen-filter"
                } label: {
                    HStack {
                        Text(b.rawValue).multilineTextAlignment(.leading)
                        Spacer()
                        if b == liste.bereich { Image(systemName: "checkmark").accessibilityHidden(true) }
                    }
                    .frame(minHeight: 44).contentShape(Rectangle())
                }
                .accessibilityLabel(Text(b.rawValue))
                .accessibilityAddTraits(b == liste.bereich ? .isSelected : [])
            }
        }
    }

    @ViewBuilder private func fragengruppe(_ thema: Wissenskarte.Thema) -> some View {
        let stand = liste.fassung
        let offen = liste.offen.contains(thema.id)
        let kopf = "wissen-gruppe-" + thema.id
        Button {
            guard listeAktiv, entdecken, !filterOffen,
                  liste.umschalten(thema.id, in: stand) else { return }
            textFokus = nil
            listenanker = kopf
        } label: {
            Label(thema.titel, systemImage: offen ? "chevron.down" : "chevron.right")
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                .contentShape(Rectangle())
        }
        .accessibilityValue(offen ? "Geöffnet" : "Geschlossen")
        .accessibilityIdentifier(kopf)
        .accessibilityFocused($textFokus, equals: kopf).id(kopf)
        if offen {
            ForEach(thema.karten) { karte in
                let anker = "wissen-start-" + karte.id
                Button {
                    guard listeAktiv, entdecken, !filterOffen,
                          let ziel = liste.lesen(karte.id, thema: thema.id, in: stand) else { return }
                    öffnen(ziel)
                } label: {
                    VStack(alignment: .leading, spacing: 4) {
                        if liste.start == karte.id {
                            Label("Zuletzt geöffnet", systemImage: "bookmark.fill").font(.callout)
                        }
                        Text(karte.frage)
                    }
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                    .contentShape(Rectangle())
                }
                .accessibilityLabel(Text(karte.frage))
                .accessibilityValue(Text(liste.start == karte.id ? "Zuletzt geöffnet" : ""))
                .accessibilityIdentifier(anker)
                .accessibilityFocused($textFokus, equals: anker).id(anker)
            }
        }
    }

    @ViewBuilder private var antwort: some View {
        switch ergebnis {
        case .leer:
            frageliste
            Section("Probier eine Frage aus") {
                beispiel("Warum entsteht ein Schatten?", "sun.max")
                beispiel("Zeig mir die Katze", "cat")
                beispiel("Teilen", "arrow.triangle.branch")
                beispiel("Warum ist ein Viertel kleiner als ein Drittel?", "chart.pie")
                beispiel("48 ÷ 6", "divide")
                beispiel("8 + 4 = ? + 5", "equal")
                beispiel("Ist 7 eine gerade Zahl?", "number")
                beispiel("Was ist ein Merkmal?", "leaf.fill")
                beispiel("Was sind Rollenbilder?", "person.2.fill")
                beispiel("Vermuten und nachforschen", "lightbulb")
                beispiel("Praktisch üben", "hand.tap")
                beispiel("Vergleiche Radius mit Durchmesser", "arrow.left.arrow.right")
                if stufe >= 3 {
                    beispiel("Hören und weitergeben", "ear")
                    beispiel(kanton == .luzern ? "Was bedeutet touch?" : "Was bedeutet un balai?", "character.book.closed")
                }
            }
        case .zuLang:
            Text("Das ist zu viel auf einmal. Stelle eine kurze Frage mit höchstens 160 Zeichen.")
        case .persönlich:
            Text("Lass persönliche Angaben weg. Frage zum Beispiel nach einem Wort aus der Aufgabe.")
                .accessibilityFocused($hinweisFokus, equals: nummer)
                .accessibilityIdentifier("lernsuche-privat")
        case .hilfe:
            Text("Wenn dir etwas Angst macht oder gefährlich sein könnte, sprich jetzt mit einer erwachsenen Person, der du vertraust. Du musst hier nichts dazu schreiben.")
                .accessibilityFocused($hinweisFokus, equals: nummer)
                .accessibilityIdentifier("lernsuche-hilfe")
        case .zeitabhängig:
            Text("Was gerade passiert, kann ich hier nicht prüfen. Schau mit einer erwachsenen Person nach, von welchem Tag und Ort eine Nachricht stammt.")
        case .unbekannt:
            if !lesefragen.isEmpty {
                rückfrage
            } else if let waage {
                Section("Welche Zahl fehlt?") {
                    NavigationLink {
                        RechenwaageView(start: waage)
                    } label: {
                        VStack(alignment: .leading, spacing: 6) {
                            Text(waage.aufgabe).font(.title2.bold())
                                .accessibilityLabel(Text(waage.ansage))
                            Text("Beide Seiten auf der Rechenwaage vergleichen")
                        }.frame(minHeight: 44)
                    }.accessibilityIdentifier("lernsuche-waage")
                }
            } else if zählerOffen {
                Text(Lernsuche.Rechenweg.zählerhinweis)
                    .accessibilityIdentifier("lernsuche-zaehler")
            } else if let bruchfehler {
                Text(bruchfehler.rawValue).accessibilityIdentifier("lernsuche-bruchfehler")
                Zielton(text: bruchfehler.rawValue, fach: .mathematik, freigegeben: true, kennung: "bruchfehler-ton") {}
            } else if let bruchaufgabe {
                Section("Das können wir mit Brüchen lösen") {
                    NavigationLink {
                        BruchwerkstattView(start: bruchaufgabe)
                    } label: {
                        VStack(alignment: .leading, spacing: 6) {
                            Text(bruchaufgabe.aufgabe).font(.title2.bold())
                                .accessibilityLabel(Text(bruchaufgabe.gesprochen))
                            Text("In der Bruchwerkstatt Schritt für Schritt lösen")
                        }.frame(minHeight: 44)
                    }
                    .accessibilityIdentifier("lernsuche-bruchrechnung")
                }
            } else if bild == nil && karten.isEmpty && sachwissen.isEmpty && stellen.isEmpty && auswahl.isEmpty {
                Section("Das weiss ich aus diesen Lernseiten nicht.") {
                    Text("Versuche ein einzelnes Wort. Du kannst auch mit deiner Lehrperson in einem Sachbuch nachsehen und zwei Erklärungen vergleichen.")
                    beispiel("Wasser", "drop")
                }
                .accessibilityIdentifier("lernsuche-offen")
            }
        case .ähnlich where bild != nil || zeigtKarte || !karten.isEmpty || !sachwissen.isEmpty || !stellen.isEmpty: EmptyView()
        case .ähnlich(let wörter):
            Section("Hast du eines dieser Wörter gemeint?") {
                ForEach(wörter, id: \.self) { wort in beispiel(wort, "text.magnifyingglass") }
            }
        case .nachfragen(let treffer):
            Section("Was meinst du genau?") {
                ForEach(treffer) { fund in
                    let fach = fund.lektion.fach.titel
                    let ansage = fund.auswahltitel + ". " + fach + ". Klasse " + String(fund.lektion.stufe) + "."
                    VStack(alignment: .leading, spacing: 8) {
                        Button {
                            öffnen(Fragefaden(fund))
                        } label: {
                            VStack(alignment: .leading, spacing: 5) {
                                Text(fund.auswahltitel).font(.headline)
                                Text("\(fach) · \(fund.lektion.stufe). Klasse").foregroundStyle(.secondary)
                            }.padding(.vertical, 6).frame(minHeight: 44)
                        }
                        .buttonStyle(.borderless)
                        .accessibilityIdentifier("lernsuche-wahl-" + fund.id)
                        Zielton(text: ansage, fach: .deutsch, freigegeben: true,
                                kennung: "lernsuche-wahl-ton-" + fund.id, bezeichnung: fach) {}
                            .buttonStyle(.borderless)
                    }
                }
                Text("Passt nichts davon? Stell eine neue Frage mit einem weiteren Wort aus deiner Aufgabe.")
                    .font(.callout)
            }
        case .gefunden(let treffer):
            Fundstelle(fund: treffer)
            if let faden, faden.seite == treffer {
                Fragewechsel(faden: faden, wählen: öffnen)
            }
        case .werkstatt(let ids):
            werkstätten(ids)
        case .geschichte(let g):
            Section {
                if g.thema == .rollen {
                    Text("Ein Rollenbild ist eine Vorstellung davon, was jemand tun soll. Zum Beispiel denkt jemand, nur Buben dürften trommeln. Du kannst nach den eigenen Wünschen und Fähigkeiten fragen.")
                }
                Text(g.wissen)
                NavigationLink {
                    PerspektivenspielView(g)
                } label: {
                    Label(g.titel, systemImage: "person.2.fill").frame(minHeight: 44)
                }.accessibilityIdentifier("lernsuche-" + g.id)
            } header: {
                Text("Du entscheidest · \(g.klasse). Klasse")
            } footer: {
                Text("Eigene Geschichte von Chnobel · Das Beispiel ist erfunden.")
            }
        case .rechnung(let weg):
            Rechenlesart(weg: weg, zeigeHinweis: { zahlprüfung &+= 1 })
        }
    }

    private func werkstätten(_ ids: [String]) -> some View {
        Section {
            ForEach(ids, id: \.self) { id in
                if let praxis = Praxisangebot.auswahl(kanton, klasse: stufe).first(where: { $0.id == id }) {
                    Praxislink(angebot: praxis, suche: true)
                } else if let fall = Forscherfall.alle.first(where: { $0.id == id }) {
                    NavigationLink { ForscherView(fall) } label: {
                        VStack(alignment: .leading, spacing: 6) {
                            Label(fall.titel, systemImage: "lightbulb").font(.headline)
                            Text(fall.fach.titel + (fall.vorgriff ? " · Zum Schnuppern" : ""))
                        }.frame(minHeight: 44)
                    }.accessibilityIdentifier("lernsuche-" + id)
                } else if let serie = Sprachmittlung.alle.first(where: { $0.id == id }),
                          let runde = Nachrichtenrunde(serie) {
                    NavigationLink { SprachmittlungView(runde) } label: {
                        VStack(alignment: .leading, spacing: 6) {
                            Label(serie.titel, systemImage: "ear").font(.headline)
                            Text(serie.fach == "englisch" ? "Englisch" : "Französisch")
                        }.frame(minHeight: 44)
                    }.accessibilityIdentifier("lernsuche-" + id)
                }
            }
        } header: {
            Text("Zum Ausprobieren · \(stufe). Klasse")
        } footer: {
            Text("Erfundene Beispiele von Chnobel. In deinem Fach findest du sie auch unter Lernmaterial.")
        }
    }

    private func beispiel(_ text: String, _ symbol: String) -> some View {
        Button { suchen(text) } label: {
            Label(text, systemImage: symbol).frame(minHeight: 44)
        }.accessibilityIdentifier("lernsuche-beispiel-" + symbol)
    }

    private func suchen(_ text: String) {
        guard let index else { return }
        anzeigen(index.auskunft(text, nach: faden))
        // Rechnungen werden nur bei direkter Eingabe in der Fragehilfe übernommen.
        if waage == nil && vergleich == nil && bild == nil && ergebnis == .unbekannt && faden == nil && auswahl.isEmpty && lesefragen.isEmpty {
            bruchfehler = Bruchwerkstatt.vergleichsfehler(text)
            zählerOffen = Lernsuche.Rechenweg.unklarerZähler(text)
            bruchaufgabe = try? Bruchwerkstatt(text)
        }
    }

    private func anzeigen(_ fund: Lernsuche.Auskunft) {
        vergleichsstart = nil
        vergleichshilfen = Kartenvergleich.Hilfen()
        let bezug = fund.faden ?? fund.leseursprung
        let selbeFragekarte = faden?.karte != nil && faden?.karte == bezug?.karte
        if !selbeFragekarte || (fund.leseursprung == nil && !fund.fortsetzung && fund.faden?.nachfrage == nil) {
            zumVergleich = nil
            liste = Wissensbibliothek.Frageliste()
            entdecken = false
            filterOffen = false
            listenanker = nil
            rückweg = Wissensrückweg()
        }
        lesestart = nil
        textFokus = nil
        schreibt = false
        frage = ""
        faden = bezug
        vergleich = fund.vergleich
        bild = fund.bild
        bildseite = fund.bild?.istVorschlag == true ? .vorschlag : .wörter
        lesefragen = fund.lesefragen
        auswahl = fund.vorschläge
        fortsetzung = fund.fortsetzung
        ergebnis = fund.antwort
        karten = fund.sprache
        sachwissen = fund.sachwissen
        stellen = fund.stellen
        waage = fund.waage
        bruchfehler = nil
        zählerOffen = false
        bruchaufgabe = nil
        nummer += 1
    }

    private func vergleichen(_ neu: Kartenvergleich) {
        let quelle = faden ?? vergleichsstart
        let vorher = liste
        let pfad = rückweg
        schreibt = false
        zurücksetzen()
        if let quelle, quelle.karte != nil {
            liste = vorher
            vergleichsstart = quelle
            rückweg = pfad
        }
        vergleich = neu
        ergebnis = .unbekannt
    }

    private func vergleichZeigen() {
        guard phase == .active, geladen == profil, frage.isEmpty,
              let weg = zumVergleich, let faden, weg.gilt(für: faden) else { return }
        let vorher = liste
        schreibt = false
        zurücksetzen()
        liste = vorher
        vergleichsstart = weg.start
        rückweg = weg.rückweg
        vergleich = weg.paar
        vergleichshilfen = weg.hilfen
        ergebnis = .unbekannt
    }

    private func öffnen(_ neu: Fragefaden) {
        var weg = zumVergleich
        if let vergleich {
            weg = Kartenvergleich.Rückkehr(vergleich, zu: neu, hilfen: vergleichshilfen,
                                           start: vergleichsstart, rückweg: rückweg)
        }
        var pfad = rückweg
        pfad.wechseln(von: faden ?? vergleichsstart, zu: neu)
        karteZeigen(neu)
        if let weg, weg.gilt(für: neu) { zumVergleich = weg }
        rückweg = pfad
    }

    private func karteZeigen(_ neu: Fragefaden) {
        let vorher = liste
        schreibt = false
        zurücksetzen()
        if neu.karte != nil {
            liste = vorher
        }
        faden = neu
        if let seite = neu.seite, neu.sicht == .kurz {
            ergebnis = .gefunden(seite)
        } else {
            fortsetzung = true
            ergebnis = .unbekannt
        }
    }

    private func zurücksetzen() {
        vergleichsstart = nil
        vergleichshilfen = Kartenvergleich.Hilfen()
        zumVergleich = nil
        liste = Wissensbibliothek.Frageliste()
        filterOffen = false
        listenanker = nil
        rückweg = Wissensrückweg()
        lesestart = nil
        textFokus = nil
        entdecken = false
        faden = nil
        vergleich = nil
        bild = nil
        bildseite = .wörter
        lesefragen = []
        auswahl = []
        fortsetzung = false
        frage = ""
        ergebnis = .leer
        karten = []
        sachwissen = []
        stellen = []
        waage = nil
        bruchfehler = nil
        zählerOffen = false
        bruchaufgabe = nil
        nummer += 1
    }
}

/// Nur der Kopf schaltet den Text um. Quelle und Stimme bleiben eigene
/// Elemente. Bei einer neuen Suche erhält jede Stelle eine neue Identität.
@MainActor
private struct Lesetreffer: View {
    let fund: Lernsuche.Lesestelle
    let kanton: Reisekanton
    let stufe: Int
    let anker: String
    @Binding var lesestart: String?
    let textFokus: AccessibilityFocusState<String?>.Binding
    @State private var offen = false

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Button {
                offen.toggle()
                if offen { lesestart = anker }
            } label: {
                HStack(spacing: 12) {
                    VStack(alignment: .leading, spacing: 5) {
                        Text(fund.titel).font(.headline)
                        Text("\(fund.fach.titel) · \(fund.klasse). Klasse").font(.callout)
                    }
                    .multilineTextAlignment(.leading)
                    Spacer(minLength: 4)
                    Image(systemName: offen ? "chevron.up" : "chevron.down")
                        .foregroundStyle(Color.accentColor).accessibilityHidden(true)
                }
                .frame(maxWidth: .infinity, minHeight: 44)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityValue(Text(offen ? "Geöffnet" : "Geschlossen"))
            .accessibilityHint(Text(offen ? "Text und Quelle schliessen" : "Text und Quelle anzeigen"))
            .accessibilityIdentifier("lernsuche-text-" + fund.code)
            if offen {
                Text(fund.text).font(.title3).lineSpacing(4)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityFocused(textFokus, equals: anker)
                    .accessibilityIdentifier("lernsuche-stelle-" + fund.code)
                Text(fund.quelle).font(.footnote)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityIdentifier("lernsuche-quelle-" + fund.code)
                let sprache: Reisefach = [.englisch, .franzoesisch].contains(fund.fach) ? .deutsch : fund.fach
                Zielton(text: fund.text, fach: sprache, freigegeben: true,
                        kennung: "stelle-ton-" + fund.code, bezeichnung: "Fundstelle " + fund.titel) {}
                    .buttonStyle(.borderless)
                Lesefenster(text: fund.text, fach: sprache, ort: "stelle-" + fund.code)
                    .buttonStyle(.borderless)
                NachlesenTaste(fund: fund, kanton: kanton, stufe: stufe)
            }
        }
    }
}

@MainActor
private struct NachlesenTaste: View {
    let fund: Lernsuche.Lesestelle
    let kanton: Reisekanton
    let stufe: Int
    @State private var offen = false

    var body: some View {
        if let blatt = Lernsuche.Nachleseblatt(fund, kanton: kanton, stufe: stufe) {
            Button { offen = true } label: {
                Label("Mit Beispiel üben", systemImage: "book.pages")
                    .frame(minHeight: 44)
            }
            .buttonStyle(.borderless)
            .accessibilityLabel("Mit Beispiel üben · " + fund.titel)
            .accessibilityIdentifier("nachlesen-" + fund.code)
            .sheet(isPresented: $offen) {
                NavigationStack { NachlesenView(start: blatt) }
            }
        }
    }
}

@MainActor
private struct NachlesenView: View {
    @State private var blatt: Lernsuche.Nachleseblatt
    @State private var ton = Vorleseauftrag()
    @State private var tonmeldung: String?
    @State private var zeichnung: PKDrawing?
    @State private var papier = UUID()
    @State private var zeichnen = false
    @AccessibilityFocusState private var fokus: String?
    @Environment(\.dismiss) private var schliessen
    @Environment(\.scenePhase) private var phase

    init(start: Lernsuche.Nachleseblatt) {
        _blatt = State(initialValue: start)
    }

    var body: some View {
        let seite = blatt.jetzt
        ScrollViewReader { scroll in
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text(seite.titel).font(.title2.bold())
                        .accessibilityAddTraits(.isHeader)
                        .accessibilityFocused($fokus, equals: seite.id)
                        .accessibilityIdentifier("nachlesen-titel")
                        .id(seite.id)
                    if seite.id == "ziel" {
                        Text(blatt.stelle.text).font(.title3)
                        Text("Lies oder höre in deinem Tempo. Wenn ein Auftrag mehrere Kinder braucht, kannst du dir ihre Rollen vorstellen. Hier gibt es keinen Eintrag im Lernheft.")
                            .font(.callout)
                    }
                    Text(seite.text).font(.title3).lineSpacing(4)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityIdentifier("nachlesen-text-" + seite.id)
                    stimmen(seite).id("stimme-" + seite.id)
                    if blatt.mitMusik { musik }
                    schalter(seite)
                    idee
                    Text(blatt.stelle.quelle).font(.footnote)
                }.padding().frame(maxWidth: .infinity, alignment: .leading)
            }
            .onChange(of: blatt.index) {
                musikStoppen()
                scroll.scrollTo(blatt.jetzt.id, anchor: .top)
                fokus = blatt.jetzt.id
            }
        }
        .navigationTitle(blatt.stelle.titel)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Schliessen") { schliessen() }.accessibilityIdentifier("nachlesen-ende")
            }
        }
        .privacySensitive()
        .accessibilityHidden(phase != .active)
        .overlay { if phase != .active { Color(uiColor: .systemBackground).ignoresSafeArea() } }
        .onDisappear { musikStoppen() }
        .beiTonunterbruch { musikStoppen() }
        .onChange(of: phase) {
            if phase != .active { musikStoppen() }
            if phase == .background {
                zeichnung = nil
                papier = UUID()
                schliessen()
            }
        }
    }

    @ViewBuilder private func stimmen(_ seite: Lernsuche.Nachleseblatt.Abschnitt) -> some View {
        let teile = seite.stimmen
        ForEach(teile.indices, id: \.self) { i in
            let stück = teile[i]
            let name = teile.count == 1 ? seite.titel : "Teil \(i + 1) · \(stück.fach.titel)"
            Zielton(text: stück.text, fach: stück.fach, freigegeben: true,
                    kennung: "nachlesen-ton-\(seite.id)-\(i)",
                    originalsprache: stück.fach == .englisch || stück.fach == .franzoesisch,
                    bezeichnung: name) {}
        }
        Lesefenster(text: seite.text, fach: seite.fach, ort: "nachlesen-" + seite.id,
                    beimÖffnen: musikStoppen)
    }

    private func musikStoppen() {
        ton.stoppe()
        tonmeldung = nil
    }

    @ViewBuilder private var musik: some View {
        Button {
            guard phase == .active else { return }
            let kopie = blatt
            ton.stoppe()
            tonmeldung = "Die Folge wird vorbereitet."
            ton.spielen({ kopie.klang() ?? Data() }, gestartet: {
                if phase == .active && blatt.mitMusik { tonmeldung = "Die Folge spielt." }
            }, fehlt: {
                if blatt.mitMusik { tonmeldung = "Der Ton fehlt. Lies die Folge Schlag für Schlag." }
            })
        } label: {
            Label("Tonfolge hören", systemImage: "music.note").frame(minHeight: 44)
        }.accessibilityIdentifier("nachlesen-musik")
        if let tonmeldung { Text(tonmeldung) }
    }

    @ViewBuilder private func schalter(_ seite: Lernsuche.Nachleseblatt.Abschnitt) -> some View {
        if let titel = blatt.nächsterTitel {
            Button(titel) {
                guard phase == .active else { return }
                blatt.blättern(von: seite.id, vorwärts: true)
            }
            .frame(minHeight: 44).buttonStyle(.borderedProminent)
            .accessibilityIdentifier("nachlesen-weiter")
        } else {
            Button("Zurück zur Fundstelle") { schliessen() }
                .frame(minHeight: 44).buttonStyle(.borderedProminent)
                .accessibilityIdentifier("nachlesen-fertig")
        }
        if ["auftrag", "tipp", "schritt"].contains(seite.id) {
            Button("Direkt zur anderen Aufgabe") {
                guard phase == .active else { return }
                blatt.selbstVersuchen(von: seite.id)
            }.frame(minHeight: 44).accessibilityIdentifier("nachlesen-sprung")
        }
        if blatt.index > 0 {
            Button("Einen Schritt zurück") {
                guard phase == .active else { return }
                blatt.blättern(von: seite.id, vorwärts: false)
            }.frame(minHeight: 44).accessibilityIdentifier("nachlesen-zurueck")
        }
    }

    @ViewBuilder private var idee: some View {
        DisclosureGroup("Meine Idee zeichnen", isExpanded: $zeichnen) {
            Text("Ohne Namen zeichnen. Wenn du die Übung schliesst, verschwindet deine Zeichnung.")
            let id = papier
            Ziffernfeld(original: zeichnung) { bild in
                guard id == papier, phase == .active else { return }
                zeichnung = bild
            }
            .id(id).frame(height: 230)
            .accessibilityLabel("Platz für deine Idee")
            .accessibilityIdentifier("nachlesen-skizze")
            Button("Zeichnung leeren") { zeichnung = nil; papier = UUID() }.frame(minHeight: 44)
        }
    }
}

@MainActor
private struct Fundstelle: View {
    let fund: Lernsuche.Treffer

    var body: some View {
        Section {
            Text(fund.titel).font(.title2.bold())
                .accessibilityAddTraits(.isHeader)
                .accessibilityIdentifier("lernsuche-fund")
            if fund.art == .begründung {
                Text("Passt diese Erklärung zu deiner Frage? Prüfe mit dem Beispiel, ob deine Vermutung stimmt.")
                    .foregroundStyle(.secondary)
            }
            Text(fund.erklärung).font(.title3).lineSpacing(5)
                .accessibilityIdentifier("lernsuche-erklaerung")
            Zielton(text: fund.erklärung, fach: Fragefaden(fund).lesefach, freigegeben: true,
                    kennung: "lernsuche-fund-ton", bezeichnung: "Erklärung") {}
                .buttonStyle(.borderless)
            if let original = fund.originalton {
                Text(original).font(.headline).environment(\.locale, fund.lektion.fach.sprachort)
                    .accessibilityIdentifier("lernsuche-original")
                Zielton(text: original, fach: fund.lektion.fach, freigegeben: true,
                        kennung: "lernsuche-original-ton", originalsprache: true,
                        bezeichnung: "Original auf " + fund.lektion.fach.titel) {}
                    .buttonStyle(.borderless)
            }
            if fund.art == .bruchvergleich { Brotvergleich() }
            if fund.art == .bildTeilen {
                Text("Zum Beispiel möchte ein Kind auf dem Klassenfoto nicht im Gruppenchat zu sehen sein. Dann schickst du es nicht weiter.")
            } else if case .wort(let paar) = fund.art {
                if let hilfe = paar.merkhilfe {
                    Text(hilfe).accessibilityIdentifier("lernsuche-merkregel")
                }
                DisclosureGroup("In der anderen Richtung") {
                    Text("Was heisst «\(paar.deutsch)» auf \(fund.lektion.fach.titel)?")
                    Text(paar.original).font(.headline)
                        .environment(\.locale, Locale(identifier: fund.lektion.fach == .englisch ? "en_GB" : "fr_CH"))
                }
            } else if let v = fund.vertiefung {
                DisclosureGroup("Ein Beispiel zum Thema") { Text(v.beispiel).lineSpacing(5) }
            } else if case .kurzantwort = fund.art {
                DisclosureGroup("Ein Beispiel aus der Lernseite «\(fund.lektion.titel)»") {
                    Text(fund.lektion.beispiel).lineSpacing(5)
                }
            } else {
                DisclosureGroup("Zeig mir ein Beispiel") {
                    Text(fund.lektion.beispiel).lineSpacing(5)
                }
            }
            DisclosureGroup("Das kannst du selbst probieren") {
                Text(fund.ziel)
                if let v = fund.vertiefung {
                    DisclosureGroup("Meine Idee vergleichen") { Text(v.probe) }
                }
            }
            NavigationLink {
                LernlektionView(lektion: fund.lektion)
            } label: {
                Label("Zur Lernseite mit Übungen", systemImage: "book")
                    .frame(minHeight: 44)
            }
            .accessibilityIdentifier("lernsuche-lernen")
        } header: {
            Text("\(fund.lektion.fach.titel) · \(fund.lektion.stufe). Klasse")
        } footer: {
            Text("Quelle · " + fund.quelle)
        }
    }
}

@MainActor
private struct Brotvergleich: View {
    @State private var lang = false

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Wer bekommt mehr?").font(.headline)
            Text("Das erste Brot ist 12 cm lang. Drei Kinder teilen es gleich auf.")
            brot(teile: 3, länge: 12)
            Text("Vier andere Kinder teilen das zweite Brot.")
            brot(teile: 4, länge: lang ? 24 : 12)
            Toggle("Mach das zweite Brot doppelt so lang", isOn: $lang)
                .accessibilityIdentifier("lernsuche-brot")
            Text(lang ? "Jetzt ist ein Viertel des langen Brots mit 6 cm grösser als ein Drittel des kurzen Brots mit 4 cm. Achte also immer auf das Ganze." :
                    "Jedes Kind der ersten Gruppe bekommt 4 cm. In der zweiten Gruppe sind es nur 3 cm.")
        }.padding(.vertical, 8)
    }

    private func brot(teile: Int, länge: Int) -> some View {
        GeometryReader { feld in
            HStack(spacing: 0) {
                ForEach(0..<teile, id: \.self) { i in
                    Rectangle()
                        .fill(i == 0 ? Color.indigo : Color.orange.opacity(0.35))
                        .overlay { Rectangle().strokeBorder(Color.primary, lineWidth: 1) }
                        .frame(width: feld.size.width * CGFloat(länge / teile) / 24)
                }
            }
        }
        .frame(height: 38)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(länge) Zentimeter in \(teile) gleiche Stücke. Ein Stück ist \(länge / teile) Zentimeter lang.")
    }
}

@MainActor
struct Rechenlesart: View {
    let weg: Lernsuche.Rechenweg
    var zeigeHinweis: () -> Void = {}
    @State private var division: Bool?
    @State private var text = ""
    @State private var meldung: String?
    @State private var offen = false
    @FocusState private var schreibt: Bool
    @Environment(\.scenePhase) private var phase

    var body: some View {
        if let lesart = weg.lesart {
            Section("Was möchtest du wissen?") {
                Text(weg.original).font(.title.bold()).id("rechnung-start")
                Button(lesart == .bruch ? "Einen Bruch verstehen" : "Eine Uhrzeit lesen") { wählen(false) }
                    .frame(minHeight: 44)
                    .accessibilityAddTraits(division == false ? .isSelected : [])
                    .accessibilityIdentifier("lernsuche-andere-art")
                Button("In ganze Gruppen teilen und den Rest bestimmen") { wählen(true) }
                    .frame(minHeight: 44)
                    .accessibilityAddTraits(division == true ? .isSelected : [])
                    .accessibilityIdentifier("lernsuche-restwahl")
            }.buttonStyle(.borderless)
        }
        if weg.lesart == nil || division == true {
            RechnungProbieren(start: weg, zeigeHinweis: zeigeHinweis).id(weg.aufgabe)
        } else if division == false, let frage = weg.andereFrage, let erklärung = weg.andereErklärung {
            Section {
                Text(frage).font(.headline).accessibilityIdentifier("lernsuche-andere-frage")
                TextField(weg.lesart == .zeit ? "Minuten" : "Dein Wert", text: $text)
                    .textFieldStyle(.roundedBorder).autocorrectionDisabled()
                    .writingToolsBehavior(.disabled).privacySensitive().focused($schreibt)
                    .onChange(of: text) { meldung = nil; offen = false }
                    .accessibilityIdentifier("lernsuche-andere-zahl")
                if weg.lesart == .zeit {
                    WertblattTaste(art: .ganz, titel: "Minuten", kennung: "lesart-minuten", wert: $text) { schreibt = false }
                } else {
                    WertblattTaste(art: .bruchwert, titel: "Bruch", kennung: "lesart-bruch", wert: $text) { schreibt = false }
                    WertblattTaste(art: .mass, titel: "Kommazahl", kennung: "lesart-dezimal", wert: $text) { schreibt = false }
                    Text("Das Schreibblatt bietet neun Stellen nach dem Komma. Für längere Zahlen kannst du die Tastatur oder einen gleichwertigen Bruch nehmen.").font(.footnote)
                }
                Zielton(text: frage, fach: .mathematik, freigegeben: true, kennung: "lesart-frage-ton") {}
                Button("Meine Antwort prüfen") {
                    guard phase == .active else { return }
                    schreibt = false
                    if let passt = weg.andereAntwort(text) {
                        meldung = passt ? "Das passt." : (weg.lesart == .zeit ?
                            "Ergänze die angezeigten Minuten auf 60." : "Vergleiche die Werte genau. Eine gerundete Zahl kann ganz nahe liegen.")
                    } else {
                        meldung = weg.lesart == .zeit ? "Gib eine ganze Anzahl Minuten ein." :
                            "Schreibe eine Zahl oder zwei ganze Zahlen mit einem Bruchstrich. Unten darf keine Null stehen."
                    }
                }.accessibilityIdentifier("lernsuche-andere-pruefen")
                if let meldung { Text(meldung).accessibilityIdentifier("lernsuche-andere-antwort") }
                DisclosureGroup("Erklärung anzeigen", isExpanded: $offen) {
                    Text(erklärung).accessibilityLabel(Text(Lernansage.rechnung(erklärung)))
                    Lesefenster(text: erklärung, fach: .mathematik, ort: "lesart").buttonStyle(.borderless)
                }
            }
        }
    }

    private func wählen(_ neu: Bool) {
        guard phase == .active, neu != division else { return }
        schreibt = false
        text = ""
        meldung = nil
        offen = false
        division = neu
    }
}

@MainActor
private struct RechnungProbieren: View {
    let start: Lernsuche.Rechenweg
    let zeigeHinweis: () -> Void
    @AccessibilityFocusState private var hinweisFokus: Bool
    @State private var neue: Lernsuche.Rechenweg?
    @State private var tipp = ""
    @State private var getrennt = false
    private enum Feld: Hashable { case gruppen, rest }
    @FocusState private var feld: Feld?
    @State private var gruppen = ""
    @State private var rest = ""
    @State private var befund: Lernsuche.Rechenweg.Antwort?
    @State private var offen = false
    @FocusState private var schreibt: Bool
    @Environment(\.scenePhase) private var phase
    private var weg: Lernsuche.Rechenweg { neue ?? start }

    private func wechseln(_ aufgabe: Lernsuche.Rechenweg?) {
        guard phase == .active, let aufgabe else { return }
        schreibt = false
        feld = nil
        neue = aufgabe
        tipp = ""
        gruppen = ""
        rest = ""
        getrennt = false
        befund = nil
        offen = false
    }

    private var eingabeFehlt: Bool { getrennt ? gruppen.isEmpty : tipp.isEmpty }

    private func prüfen() {
        guard phase == .active else { return }
        if eingabeFehlt {
            if getrennt { feld = .gruppen }
            return
        }
        schreibt = false
        feld = nil
        befund = getrennt ? weg.prüfen(gruppen: gruppen, rest: rest) : weg.prüfen(tipp)
        zeigeHinweis()
        hinweisFokus = true
    }

    @ViewBuilder private var werte: some View {
        if weg.division {
            Button(getrennt ? "In einem Feld antworten" : "Gruppen und Rest einzeln eingeben") {
                schreibt = false
                feld = nil
                getrennt.toggle()
                tipp = ""
                gruppen = ""
                rest = ""
                befund = nil
                offen = false
            }.frame(minHeight: 44).accessibilityIdentifier("lernsuche-getrennt")
        }
        if getrennt && weg.division {
            TextField("Ganze Gruppen", text: $gruppen)
                .textFieldStyle(.roundedBorder).focused($feld, equals: .gruppen)
                .privacySensitive().writingToolsBehavior(.disabled)
                .submitLabel(.next)
                .onSubmit { if phase == .active { feld = .rest } }
                .accessibilityIdentifier("lernsuche-gruppen")
                .onChange(of: gruppen) { befund = nil; offen = false }
            WertblattTaste(art: .ganz, titel: "Ganze Gruppen", kennung: "rechnung-gruppen", wert: $gruppen) {
                feld = nil
            }
            TextField("Rest, wenn etwas übrig bleibt", text: $rest)
                .textFieldStyle(.roundedBorder).focused($feld, equals: .rest)
                .privacySensitive().writingToolsBehavior(.disabled)
                .submitLabel(.done).onSubmit { prüfen() }
                .accessibilityIdentifier("lernsuche-rest")
                .onChange(of: rest) { befund = nil; offen = false }
            WertblattTaste(art: .ganz, titel: "Rest", kennung: "rechnung-rest", wert: $rest) { feld = nil }
        } else {
            TextField("Deine Zahl, bei Bedarf mit Rest", text: $tipp)
                .textFieldStyle(.roundedBorder)
                .autocorrectionDisabled()
                .privacySensitive().writingToolsBehavior(.disabled)
                .focused($schreibt).accessibilityIdentifier("lernsuche-zahlenwert")
                .submitLabel(.done).onSubmit { prüfen() }
                .onChange(of: tipp) { befund = nil; offen = false }
            if !weg.division {
                WertblattTaste(art: .vorzeichen, titel: "Ergebnis", kennung: "rechnung-wert", wert: $tipp) {
                    schreibt = false
                }
            }
        }
    }

    var body: some View {
        Section {
            Text(weg.aufgabe).font(.title.bold()).accessibilityIdentifier("lernsuche-rechnung")
                .id(start.lesart == nil ? "rechnung-start" : "rechnung-division")
            if let lösung = weg.lösung, let probe = weg.probe {
                Text("Wie weit bist du schon gekommen? Probiere zuerst selbst.")
                if let schritt = weg.schritt {
                    Rechenschritt(schritt: schritt).id("schritt-" + weg.aufgabe)
                }
                werte
                Button("Ergebnis prüfen", action: prüfen)
                    .disabled(eingabeFehlt).accessibilityIdentifier("lernsuche-zahlpruefen")
                if let befund {
                    let hinweis = befund.meldung(getrennt: getrennt)
                    Text(hinweis).font(.headline).accessibilityIdentifier("lernsuche-zahlhinweis")
                        .accessibilityFocused($hinweisFokus).id("lernsuche-zahlhinweis")
                    Zielton(text: hinweis, fach: .mathematik, freigegeben: true, kennung: "lernsuche-hinweiston") {}
                        .buttonStyle(.borderless)
                }
                DisclosureGroup("Ein Tipp") { Text(weg.hinweis) }.id("tipp-" + weg.aufgabe)
                DisclosureGroup("Mit der Probe vergleichen", isExpanded: $offen) {
                    Text(weg.aufgabe + " = " + lösung).font(.headline).accessibilityIdentifier("lernsuche-lösung")
                    Text("So kannst du es prüfen")
                    Text(probe)
                }
                if let mitRest = weg.mitRest {
                    Button("Noch einmal mit Rest") { wechseln(mitRest) }
                        .accessibilityIdentifier("lernsuche-mitrest")
                }
                Button(weg.mitRest == nil ? "Eine ähnliche Aufgabe" : "Ohne Rest üben") { wechseln(weg.weitere) }
                    .accessibilityIdentifier("lernsuche-fortsetzen")
            } else {
                Text(weg.hinweis)
            }
        } header: {
            Text("Dein Rechenweg")
        } footer: {
            Text("Chnobel · Grundrechenarten mit zwei ganzen Zahlen · Bei Divisionen zeige ich den Rest.")
        }
        if Zahlenhilfe(weg.aufgabe) != nil {
            NavigationLink {
                ZahlenhilfeView(start: weg.aufgabe)
            } label: {
                Label("Andere Rechenwege probieren", systemImage: "arrow.triangle.branch")
                    .frame(minHeight: 44)
            }.accessibilityIdentifier("lernsuche-zahlenhilfe")
        }
    }
}

@MainActor
private struct Rechenschritt: View {
    let schritt: Lernsuche.Rechenweg.Schritt
    @State private var eingabe = ""
    @State private var befund: Lernsuche.Rechenweg.Antwort?

    var body: some View {
        DisclosureGroup("Mit einem Schritt anfangen") {
            Text(schritt.frage)
            TextField("Zwischenergebnis", text: $eingabe)
                .textFieldStyle(.roundedBorder)
                .autocorrectionDisabled()
                .privacySensitive().writingToolsBehavior(.disabled)
                .onChange(of: eingabe) { befund = nil }
            WertblattTaste(art: .vorzeichen, titel: "Zwischenergebnis", kennung: "rechnung-zwischen", wert: $eingabe) {}
            Button("Schritt prüfen") { befund = schritt.prüfen(eingabe) }
                .disabled(eingabe.isEmpty)
            if let befund {
                Text(befund == .passt ? schritt.weiter : befund == .nachrechnen ?
                     "Probiere die kleine Rechnung noch einmal." : befund.text)
            }
        }
    }
}

@MainActor
private struct Wissensschalter: View {
    let titel, kennung: String
    @Binding var offen: Bool

    var body: some View {
        Button { offen.toggle() } label: {
            HStack(spacing: 12) {
                Text(titel).multilineTextAlignment(.leading)
                Spacer(minLength: 4)
                Image(systemName: offen ? "chevron.up" : "chevron.down")
                    .foregroundStyle(Color.accentColor).accessibilityHidden(true)
            }
            .frame(maxWidth: .infinity, minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityValue(Text(offen ? "Geöffnet" : "Geschlossen"))
        .accessibilityHint(Text(offen ? "Inhalt ausblenden" : "Inhalt anzeigen"))
        .accessibilityIdentifier(kennung)
    }
}

@MainActor
private struct WissensprobeView: View {
    @State var probe: Wissensprobe
    @State private var leserunde: Quellenweg?
    @State private var erklärhilfe: Wissensprobe.Erklärhilfe?
    private var tonpause: Int { leserunde != nil || erklärhilfe != nil ? 1 : 0 }
    @State private var belegOffen = false
    let anwenden: () -> Void
    @Environment(\.dismiss) private var schliessen

    private enum Ziel: Hashable { case tipp, meldung, beleg }
    @Environment(\.scenePhase) private var phase
    @AccessibilityFocusState private var fokus: Ziel?

    var body: some View {
        NavigationStack {
            ScrollViewReader { scroll in
                ScrollView {
                    // Der kurze Fall bleibt vollständig aufgebaut. Ein nachträglich
                    // verfügbarer Ton darf die Quellenzeile nicht verdrängen.
                    VStack(alignment: .leading, spacing: 18) {
                        auftrag
                        if let antwort = probe.antwort {
                            ergebnis(antwort)
                        } else {
                            auswahl
                        }
                        if probe.stand != .offen {
                            Button {
                                guard phase == .active, leserunde == nil else { return }
                                leserunde = probe.zurQuelle()
                            } label: {
                                Label("Drei Aussagen zum Text prüfen", systemImage: "text.magnifyingglass")
                                    .multilineTextAlignment(.leading).frame(minHeight: 44)
                            }
                            .buttonStyle(.bordered).accessibilityIdentifier("wissen-fall-leserunde")
                        }
                        Wissensschalter(titel: "Lesetext zur Quelle", kennung: "wissen-fall-herkunft", offen: $belegOffen)
                            .onChange(of: belegOffen) {
                                guard belegOffen else { return }
                                probe.nachlesen()
                                guard phase == .active else { return }
                                scroll.scrollTo(Ziel.beleg, anchor: .top)
                                fokus = .beleg
                            }
                        if belegOffen {
                            Text(probe.karte.beleg).lineSpacing(4).accessibilityIdentifier("wissen-fall-beleg")
                                .accessibilityFocused($fokus, equals: .beleg).id(Ziel.beleg)
                            Lesefenster(text: probe.karte.beleg, fach: .deutsch, ort: "wissen-fall-beleg")
                            Zielton(text: probe.karte.beleg, fach: .deutsch, freigegeben: true,
                                    kennung: "wissen-fall-beleg-ton", bezeichnung: "Lesetext zur Quelle",
                                    stoppSignal: tonpause) {}
                        }
                        if probe.mitBeleg && !probe.fertig {
                            Text("Der Lesetext war als Hilfe offen.").font(.callout)
                                .accessibilityIdentifier("wissen-fall-gelesen")
                        }
                        Text("Eigenes Beispiel von Chnobel zur Quelle dieser Karte. Deine Wahl bleibt nur hier und zählt nicht für deinen Lernstand.")
                            .font(.footnote).foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: 680, alignment: .leading).padding()
                    .frame(maxWidth: .infinity)
                }
                .onChange(of: probe) { vorher, jetzt in
                    let ziel: Ziel
                    if jetzt.mitTipp && !vorher.mitTipp {
                        ziel = .tipp
                    } else if (!vorher.fertig && jetzt.fertig)
                        || (jetzt.stand == .nochmals && jetzt.wahl == nil && vorher.wahl != nil) {
                        ziel = .meldung
                    } else {
                        return
                    }
                    scroll.scrollTo(ziel, anchor: .top)
                    fokus = ziel
                }
            }
            .background(Color(uiColor: .systemGroupedBackground))
            .navigationTitle("Deine Idee")
            .navigationBarTitleDisplayMode(.inline)
            .disabled(phase != .active)
            .sheet(item: $leserunde) { r in
                QuellenwegView(runde: r, zurück: "Zurück zu meiner Idee")
            }
            .sheet(item: $erklärhilfe) { hilfe in
                SelberErklärenView(weg: hilfe)
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Schliessen") { schliessen() }.accessibilityIdentifier("wissen-fall-zu")
                }
            }
        }
    }

    private var auftrag: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(probe.karte.titel).font(.subheadline.bold())
            Text(probe.frage).font(.title3.bold()).lineSpacing(4)
                .accessibilityAddTraits(.isHeader).accessibilityIdentifier("wissen-fall")
            Text(probe.karte.herkunft).font(.footnote)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityIdentifier("wissen-fall-quelle")
            Zielton(text: probe.lesetext, fach: .nmg, freigegeben: true,
                    kennung: "wissen-fall-ton", stoppSignal: tonpause, anfragen: {})
                .buttonStyle(.bordered).id(probe.lesetext)
        }
        .padding(16).frame(maxWidth: .infinity, alignment: .leading)
        .background(.background, in: RoundedRectangle(cornerRadius: 16))
    }

    private var meldung: some View {
        Text(probe.meldung).font(.headline)
            .accessibilityFocused($fokus, equals: .meldung).id(Ziel.meldung)
            .accessibilityIdentifier("wissen-fall-stand")
    }

    private func ergebnis(_ antwort: String) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            meldung
            Text(antwort).font(.title3).accessibilityIdentifier("wissen-fall-antwort")
            begründung
            if let frage = probe.gegenfrage {
                Text(frage).lineSpacing(4).accessibilityIdentifier("wissen-fall-gegenfrage")
            }
            Button {
                guard phase == .active, leserunde == nil else { return }
                erklärhilfe = probe.erklärhilfe
            } label: {
                Label("Erklären üben", systemImage: "text.bubble")
                    .multilineTextAlignment(.leading).frame(minHeight: 44)
            }
            .buttonStyle(.bordered).accessibilityIdentifier("wissen-fall-erklaeren")
            Button { anwenden() } label: {
                Label("Jetzt selbst ausprobieren", systemImage: "hand.draw").frame(minHeight: 44)
            }
            .buttonStyle(.borderedProminent).accessibilityIdentifier("wissen-fall-anwenden")
        }
    }

    @ViewBuilder private var begründung: some View {
        if let grund = probe.erklärung {
            Text(grund).lineSpacing(4).accessibilityIdentifier("wissen-fall-grund")
        }
    }

    private var auswahl: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Welche Antwort passt?").font(.headline).accessibilityAddTraits(.isHeader)
            if probe.stand == .nochmals {
                meldung
                begründung
            }
            if let tipp = probe.tipp {
                Label(tipp, systemImage: "lightbulb")
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityFocused($fokus, equals: .tipp).id(Ziel.tipp)
                    .accessibilityIdentifier("wissen-fall-tipp")
            }
            ForEach(probe.möglichkeiten.indices, id: \.self) { i in
                let gewählt = probe.wahl == i
                Button { probe.wählen(i) } label: {
                    HStack(alignment: .firstTextBaseline, spacing: 12) {
                        Image(systemName: gewählt ? "checkmark.circle.fill" : "circle")
                            .foregroundStyle(Color.accentColor).accessibilityHidden(true)
                        Text(probe.möglichkeiten[i]).multilineTextAlignment(.leading)
                    }
                    .padding(12).frame(maxWidth: .infinity, minHeight: 48, alignment: .leading)
                    .background(.background, in: RoundedRectangle(cornerRadius: 14))
                    .overlay {
                        if gewählt {
                            RoundedRectangle(cornerRadius: 14).strokeBorder(Color.accentColor, lineWidth: 3)
                        }
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(gewählt ? .isSelected : [])
                .accessibilityIdentifier("wissen-fall-wahl-\(i)")
            }
            Button("Antwort prüfen") { probe.prüfen() }
                .buttonStyle(.borderedProminent).frame(minHeight: 44).disabled(probe.wahl == nil)
                .accessibilityIdentifier("wissen-fall-pruefen")
            if !probe.mitTipp {
                Button("Ich brauche einen Tipp") { probe.helfen() }
                    .frame(minHeight: 44).accessibilityIdentifier("wissen-fall-hilfe")
            }
            Button("Lösung zeigen") { probe.aufdecken() }
                .frame(minHeight: 44).accessibilityIdentifier("wissen-fall-loesung")
        }
        .buttonStyle(.bordered).controlSize(.large)
    }
}

/// Der aktive Bezug enthält nur einen festen Fund. Jeder Wechsel baut
/// Vorlesen, Vergleich und Zeichenfläche neu auf.
@MainActor
private struct SelberErklärenView: View {
    @State var weg: Wissensprobe.Erklärhilfe
    @Environment(\.dismiss) private var schliessen
    @Environment(\.scenePhase) private var phase
    @AccessibilityFocusState private var fokus: Bool

    var body: some View {
        NavigationStack {
            ScrollViewReader { scroll in
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        Text(weg.frage).font(.title3.bold()).lineSpacing(4)
                            .accessibilityIdentifier("erklaeren-frage")
                        Text(weg.titel).font(.headline).accessibilityAddTraits(.isHeader)
                            .accessibilityFocused($fokus).id("erklaeren-start")
                        Text(weg.text).font(.body).lineSpacing(4)
                            .accessibilityIdentifier("erklaeren-" + weg.schritt.rawValue)
                        Zielton(text: weg.lesetext, fach: .deutsch, freigegeben: true,
                                kennung: "erklaeren-ton") {}
                            .id(weg.schritt)
                        switch weg.schritt {
                        case .selbst, .tipp, .anders:
                            if weg.schritt == .selbst { schalter("Einen Tipp holen", .tipp) }
                            if weg.schritt == .tipp { schalter("Anders erklären", .anders) }
                            schalter("Mit dem Beispiel vergleichen", .vergleich)
                        case .vergleich:
                            schalter("Ich bin unsicher. Im Text nachlesen", .quelle)
                            schalter("Ohne Hilfe neu erklären", .selbst)
                        case .quelle:
                            schalter("Jetzt selbst erklären", .selbst)
                        }
                        Text(weg.herkunft).font(.footnote).accessibilityIdentifier("erklaeren-herkunft")
                        Text("Du kannst laut oder leise erklären. Chnobel hört nicht zu und bewertet deine Erklärung nicht.")
                            .font(.callout)
                    }
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: 680, alignment: .leading).padding()
                    .frame(maxWidth: .infinity)
                }
                .onChange(of: weg.schritt) {
                    guard phase == .active else { return }
                    scroll.scrollTo("erklaeren-start", anchor: .top)
                    fokus = true
                }
            }
            .navigationTitle("Erklären üben")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Zurück") { schliessen() }.accessibilityIdentifier("erklaeren-zu")
                }
            }
            .disabled(phase != .active)
        }
    }

    private func schalter(_ titel: String, _ ziel: Wissensprobe.Erklärhilfe.Schritt) -> some View {
        Button { weg.weiter(ziel) } label: {
            Text(titel).multilineTextAlignment(.leading).frame(minHeight: 44)
        }
        .buttonStyle(.bordered).accessibilityIdentifier("erklaeren-zu-" + ziel.rawValue)
    }
}

@MainActor
private struct FragekarteView: View {
    let faden: Fragefaden
    let wählen: (Fragefaden) -> Void
    let vergleichen: (Kartenvergleich) -> Void
    @Binding var lesestart: String?
    let textFokus: AccessibilityFocusState<String?>.Binding
    @Environment(\.scenePhase) private var phase
    @State private var zeichnung: PKDrawing?
    @State private var blatt = UUID()
    @State private var quelleOffen = false
    @State private var bildOffen = false
    @State private var vergleichOffen = false
    @State private var probe: Wissensprobe?
    @State private var quellenweg: Quellenweg?
    @State private var alsVermutung = false
    @State private var anwenden = false
    private var tonwechsel: Int { probe != nil || quellenweg != nil ? 1 : 0 }

    var body: some View {
        Section {
            Text(faden.titel).font(.title2.bold()).accessibilityAddTraits(.isHeader)
                .accessibilityIdentifier("wissen-thema")
                .accessibilityFocused(textFokus, equals: "wissen-anfang").id("wissen-anfang")
            Text(faden.text).font(.title3).lineSpacing(4)
                .accessibilityIdentifier("wissen-text-" + faden.sicht.rawValue)
            Lesefenster(text: faden.text, fach: faden.lesefach, ort: "fragehilfe").buttonStyle(.borderless)
            if faden.seite?.art == .bruchvergleich { Brotvergleich() }
            Text(faden.quelle).font(.footnote)
                .accessibilityIdentifier("wissen-quelle")
            if let k = faden.karte, let fenster = faden.quellenfenster {
                Wissensschalter(titel: fenster.titel, kennung: "wissen-herkunft", offen: $quelleOffen)
                if quelleOffen {
                    Text(fenster.text).lineSpacing(4).fixedSize(horizontal: false, vertical: true)
                        .accessibilityIdentifier("wissen-beleg")
                        .accessibilityFocused(textFokus, equals: "wissen-beleg").id("wissen-beleg")
                    Lesefenster(text: fenster.text, fach: .deutsch, ort: "wissen-beleg").buttonStyle(.borderless)
                    Zielton(text: fenster.text, fach: .deutsch, freigegeben: true,
                            kennung: "wissen-beleg-ton", bezeichnung: "Lesetext zur Quelle", stoppSignal: tonwechsel) {}
                        .buttonStyle(.borderless)
                    Button { quellenweg = Quellenweg(k) } label: {
                        Label("Was belegt der Text? Drei Aussagen prüfen", systemImage: "text.magnifyingglass")
                            .multilineTextAlignment(.leading).frame(minHeight: 44)
                    }.buttonStyle(.bordered).accessibilityIdentifier("wissen-beleg-start")
                }
            }
            Zielton(text: faden.text, fach: faden.lesefach, freigegeben: true,
                    bezeichnung: faden.überschrift, stoppSignal: tonwechsel, anfragen: {}).buttonStyle(.borderless)
            if faden.sicht == .zeigen {
                Wissensschalter(titel: "Meine Idee zeichnen", kennung: "wissen-zeichnen", offen: $bildOffen)
                if bildOffen {
                    Text("Zeichne ohne Namen. Du kannst deine Idee auch erzählen. Beim Wechsel verschwindet die Zeichnung.")
                    let id = blatt
                    Ziffernfeld(original: zeichnung) { bild in
                        guard id == blatt, phase == .active else { return }
                        zeichnung = bild
                    }
                        .id(id)
                        .frame(height: 230)
                        .accessibilityLabel("Platz für deine Idee")
                        .accessibilityIdentifier("wissen-skizze")
                    Button("Zeichnung leeren") { zeichnung = nil; blatt = UUID() }
                        .frame(minHeight: 44)
                        .disabled(zeichnung == nil)
                }
            }
            if let vergleich = faden.vergleich {
                Wissensschalter(titel: faden.nachfrage == nil ? "Mit deiner Idee vergleichen" : "Die andere Aufgabe vergleichen",
                                kennung: "wissen-vergleichen", offen: $vergleichOffen)
                if vergleichOffen {
                    let sprache = faden.antwortsprache
                    Text(vergleich).lineSpacing(4).fixedSize(horizontal: false, vertical: true)
                        .accessibilityIdentifier("wissen-probe")
                        .accessibilityFocused(textFokus, equals: "wissen-probe").id("wissen-probe")
                        .environment(\.locale, sprache.sprachort)
                    Zielton(text: vergleich, fach: sprache, freigegeben: true, kennung: "wissen-probe-ton",
                            originalsprache: sprache == .englisch || sprache == .franzoesisch,
                            bezeichnung: "Vergleich auf " + sprache.titel, stoppSignal: tonwechsel) {}
                        .buttonStyle(.borderless)
                }
            }
            if let karte = faden.karte {
                Button { probe = Wissensprobe(karte) } label: {
                    Label("An einem neuen Beispiel üben", systemImage: "questionmark.circle")
                        .frame(minHeight: 44)
                }.accessibilityIdentifier("wissen-fall-start")
            }
            if let seite = faden.seite {
                let prüfen = faden.istHeftfrage
                let start = faden.wahlfrage == nil ? "Aussage prüfen und Tipp holen" : "Ideen prüfen und Tipp holen"
                NavigationLink {
                    LernlektionView(lektion: seite.lektion, einstieg: prüfen ? .mitmachen : .verstehen,
                                    aussageOffen: prüfen)
                } label: {
                    Label(prüfen ? start : "Zur Lernseite mit Übungen",
                          systemImage: "book").frame(minHeight: 44)
                }.accessibilityIdentifier("lernsuche-lernen")
            }
        } header: {
            Text(faden.überschrift)
        }
        .onChange(of: quelleOffen) { lesestart = quelleOffen ? "wissen-beleg" : nil }
        .onChange(of: vergleichOffen) {
            if vergleichOffen { lesestart = "wissen-probe" }
            else if lesestart == "wissen-probe" { lesestart = nil }
        }
        .sheet(item: $quellenweg) { weg in QuellenwegView(runde: weg) }
        .sheet(item: $probe, onDismiss: {
            guard anwenden, phase == .active else { anwenden = false; return }
            anwenden = false
            if faden.sicht == .zeigen {
                // Die bestehende Zeichnung gehört zu diesem Auftrag.
                // Die Ansicht behalten und nur zum Anfang springen.
                vergleichOffen = false
                lesestart = "wissen-anfang"
            } else {
                wählen(faden.wechseln(.zeigen))
            }
        }) { runde in
            WissensprobeView(probe: runde) {
                anwenden = true
                probe = nil
            }
        }
        if faden.wahlfrage == nil { Fragewechsel(faden: faden, wählen: wählen) }
        if let karte = faden.karte {
            if faden.nachfrage != nil {
                Button("Zur Erklärung des Themas") { wählen(Fragefaden(karte)) }
                    .accessibilityIdentifier("wissen-zum-thema")
            }
            Section("Was sagt der Text?") {
                Button { alsVermutung.toggle() } label: {
                    Label(alsVermutung ? "Als direkte Fragen lesen" : "Mit «Stimmt es, dass …?» fragen",
                          systemImage: "arrow.left.arrow.right")
                        .multilineTextAlignment(.leading).frame(minHeight: 44)
                }
                .buttonStyle(.borderless)
                .accessibilityIdentifier("wissen-als-vermutung")
                ForEach(Quellenweg.nachfragen(karte)) { frage in
                    if frage != faden.nachfrage, let neu = faden.nachlesen(frage) {
                        let wortlaut = alsVermutung ? frage.vermutung : frage.frage
                        VStack(alignment: .leading, spacing: 8) {
                            Button { wählen(neu) } label: {
                                Label(wortlaut, systemImage: "text.magnifyingglass")
                                    .multilineTextAlignment(.leading)
                                    .fixedSize(horizontal: false, vertical: true)
                                    .frame(minHeight: 44)
                            }
                            .buttonStyle(.borderless)
                            .accessibilityIdentifier("wissen-nachfrage-" + frage.id)
                            Zielton(text: wortlaut, fach: .deutsch, freigegeben: true,
                                    kennung: "wissen-nachfrage-ton-" + frage.id,
                                    bezeichnung: alsVermutung ? "Vermutung" : "Lesefrage",
                                    stoppSignal: tonwechsel) {}
                                .buttonStyle(.borderless)
                        }
                    }
                }
            }
            Section("Was hängt damit zusammen?") {
                ForEach(karte.verwandte) { nächste in
                    Button { wählen(Fragefaden(nächste, sicht: .warum)) } label: {
                        Label(nächste.frage, systemImage: "arrow.turn.down.right")
                            .frame(minHeight: 44)
                    }
                    .accessibilityIdentifier("wissen-weiter-" + nächste.id)
                }
            }
            Section("Zwei Karten vergleichen") {
                ForEach(karte.verwandte) { nächste in
                    if let paar = Kartenvergleich(karte, nächste) {
                        Button { vergleichen(paar) } label: {
                            Label(nächste.titel, systemImage: "arrow.left.arrow.right")
                                .frame(minHeight: 44)
                        }
                        .accessibilityHint("Mit dieser Karte vergleichen")
                        .accessibilityIdentifier("wissen-paar-" + nächste.id)
                    }
                }
            }
        }
    }
}

@MainActor
private struct FragenheftView: View {
    @State private var wahl: Heftauswahl
    @State private var ton = Vorleseauftrag()
    @State private var stimme: String?
    @State private var fehlt = false
    @Environment(\.scenePhase) private var phase

    init(kanton: Reisekanton, stufe: Int) {
        _wahl = State(initialValue: Heftauswahl(kanton: kanton, stufe: stufe))
    }

    private var anweisung: String {
        "Wähle ein Fach und dann eine Frage. Wenn du die Nummer deiner Frage kennst, tippe auf «Fragennummer eingeben»."
    }

    var body: some View {
        ScrollViewReader { scroll in
            List {
                Section {
                    Text(anweisung).fixedSize(horizontal: false, vertical: true)
                        .accessibilityIdentifier("fragenheft-anleitung")
                    vorlesen("Anleitung hören", anweisung, "anleitung")
                }
                Section {
                    schalter(.nummer, "Fragennummer eingeben", "number.square", "nummer")
                    if wahl.ansicht == .nummer { nummern }
                }
                ForEach(wahl.fächer, id: \.self) { fach in
                    Section {
                        schalter(.fach(fach), fach.titel, fach.symbol, fach.rawValue)
                        if wahl.ansicht == .fach(fach) {
                            Heftzeilen(kanton: wahl.kanton, stufe: wahl.stufe, fach: fach)
                        }
                    }
                }
                Section {
                    Text("Die Nummern sind in beiden Kantonen gleich. Du siehst die Fächer deiner Klasse.")
                    Text("Du kannst auch «Heft \(wahl.stufe) Frage 1» in der Fragehilfe oder auf dem Hausaufgabenblatt eingeben.")
                }.font(.callout)
            }
            .onChange(of: wahl.ansicht) { _, neu in
                guard phase == .active, neu != .fächer else { return }
                scroll.scrollTo(neu, anchor: .top)
            }
        }
        .navigationTitle("Fragenheft · \(wahl.stufe). Klasse")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            let id = await ton.stimme(für: ["de-CH", "de-DE"])
            guard !Task.isCancelled else { return }
            stimme = id
            fehlt = id == nil
        }
        .onChange(of: phase) { if phase != .active { ton.stoppe() } }
        .onDisappear { ton.stoppe() }
    }

    private func schalter(_ ansicht: Heftauswahl.Ansicht, _ titel: String,
                          _ symbol: String, _ kennung: String) -> some View {
        let offen = wahl.ansicht == ansicht
        return Button {
            ton.stoppe()
            wahl.umschalten(ansicht)
        } label: {
            HStack(spacing: 12) {
                Label(titel, systemImage: symbol)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 4)
                Image(systemName: offen ? "chevron.up" : "chevron.down").accessibilityHidden(true)
            }
            .multilineTextAlignment(.leading)
            .frame(maxWidth: .infinity, minHeight: 48, alignment: .leading)
            .contentShape(Rectangle())
        }
        .id(ansicht)
        .accessibilityLabel(Text(titel))
        .accessibilityValue(offen ? "Geöffnet" : "Geschlossen")
        .accessibilityHint(offen ? "Zuklappen" : "Aufklappen")
        .accessibilityIdentifier("fragenheft-" + kennung)
    }

    @ViewBuilder private var nummern: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Frage " + (wahl.ziffern.isEmpty ? "…" : wahl.ziffern))
                .font(.title2.bold().monospacedDigit())
                .accessibilityIdentifier("fragenheft-eingabe")
            Grid(horizontalSpacing: 8, verticalSpacing: 8) {
                ForEach(0..<3, id: \.self) { zeile in
                    GridRow {
                        ForEach(1...3, id: \.self) { stelle in ziffer(3 * zeile + stelle) }
                    }
                }
                GridRow {
                    ziffer(0)
                    Button {
                        ton.stoppe()
                        wahl.löschen()
                    } label: {
                        Image(systemName: "delete.left").frame(maxWidth: .infinity, minHeight: 48)
                            .contentShape(Rectangle())
                    }
                    .gridCellColumns(2)
                    .accessibilityLabel("Letzte Ziffer löschen")
                    .accessibilityIdentifier("fragenheft-loeschen")
                    .keyboardShortcut(.delete, modifiers: [])
                    .disabled(wahl.ziffern.isEmpty)
                }
            }
            .frame(maxWidth: 440)
            .buttonStyle(.bordered)
            Text(wahl.hinweis).fixedSize(horizontal: false, vertical: true)
                .accessibilityIdentifier("fragenheft-hinweis")
            vorlesen("Nummer und Hinweis hören", wahl.hinweis, "nummer")
        }
        if case .gefunden(let eintrag) = wahl.befund {
            Heftziel(eintrag: eintrag)
        }
    }

    private func ziffer(_ n: Int) -> some View {
        Button {
            ton.stoppe()
            wahl.ergänzen(n)
        } label: {
            Text(String(n)).font(.title2.monospacedDigit()).frame(maxWidth: .infinity, minHeight: 48)
                .contentShape(Rectangle())
        }
        .accessibilityLabel("Ziffer \(n)")
        .accessibilityIdentifier("fragenheft-ziffer-\(n)")
        .keyboardShortcut(KeyEquivalent(Character(String(n))), modifiers: [])
        .disabled(!wahl.möglich(n))
    }

    @ViewBuilder private func vorlesen(_ titel: String, _ text: String, _ ort: String) -> some View {
        if let stimme {
            Button {
                guard phase == .active else { return }
                fehlt = false
                ton.sprich(text, stimmenID: stimme) { fehlt = true }
            } label: {
                Label(titel, systemImage: "speaker.wave.2").frame(minHeight: 48)
                    .fixedSize(horizontal: false, vertical: true)
            }.buttonStyle(.borderless).accessibilityIdentifier("fragenheft-ton-" + ort)
            Button("Ton stoppen") { ton.stoppe() }
                .frame(minHeight: 48).buttonStyle(.borderless)
                .accessibilityLabel("Ton stoppen · " + titel)
                .accessibilityIdentifier("fragenheft-stopp-" + ort)
        }
        if fehlt {
            Text("Stimme fehlt. Du kannst die Anleitung lesen oder dir vorlesen lassen.")
                .font(.callout).accessibilityIdentifier("fragenheft-ton-fehlt-" + ort)
        }
    }
}

@MainActor
private struct Fragewechsel: View {
    let faden: Fragefaden
    let wählen: (Fragefaden) -> Void

    var body: some View {
        Section("Mehr dazu") {
            ForEach(faden.weitereSichten, id: \.rawValue) { sicht in
                Button { wählen(faden.wechseln(sicht)) } label: {
                    Label(sicht == .irrtum && faden.nachfrage != nil ? "Zur Frage im Text" : sicht.titel,
                          systemImage: sicht.symbol).frame(minHeight: 44)
                }.accessibilityIdentifier("wissen-sicht-" + sicht.rawValue)
            }
        }
    }
}

@MainActor
private struct Themenwahl: View {
    @Binding var bereich: Wissensbibliothek.Bereich
    let ort: String

    var body: some View {
        Picker("Themenbereich", selection: $bereich) {
            ForEach(Wissensbibliothek.Bereich.allCases) { b in
                Text(b.rawValue).tag(b)
            }
        }
        .pickerStyle(.menu)
        .frame(minHeight: 44)
        .accessibilityIdentifier(ort)
    }
}

/// Nur im bereits authentisierten, zeitlich begrenzten Elternbericht.
/// Die Adressen sind reiner Text und öffnen keinen Browser.
@MainActor
struct FragequellenView: View {
    @State private var bereich = Wissensbibliothek.Bereich.alle

    var body: some View {
        DisclosureGroup("Quellen der Fragehilfe · \(Wissensbibliothek.karten.count) Wissenskarten") {
            Text("Hier stehen alle Karten, unabhängig von der Nutzung. Die Erklärungen, Beispiele und Aufgaben hat Chnobel für Kinder formuliert. Der Stand bezieht sich auf den Quellenabruf.")
                .font(.callout)
            Themenwahl(bereich: $bereich, ort: "wissen-quellen-filter")
            ForEach(Wissensbibliothek.themen(bereich).flatMap(\.karten)) { karte in
                DisclosureGroup {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(karte.herkunft).font(.headline)
                        Text(karte.beleg)
                        Text(verbatim: karte.url).font(.footnote)
                        Text("Kennung · " + karte.id).font(.footnote)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                } label: {
                    Text(karte.frage).frame(minHeight: 44)
                }
            }
        }
        .accessibilityIdentifier("wissen-quellen")
    }
}

@MainActor
private struct KartenvergleichView: View {
    let wahl: Kartenvergleich
    let wechseln: (Kartenvergleich) -> Void
    let öffnen: (Fragefaden) -> Void
    @Binding var hilfen: Kartenvergleich.Hilfen
    @State private var bereichA = Wissensbibliothek.Bereich.alle
    @State private var bereichB = Wissensbibliothek.Bereich.alle

    var body: some View {
        if wahl.eindeutig, let a = wahl.erste.first, let b = wahl.zweite.first {
            Section("Zwei Karten vergleichen") {
                Text(a.titel + " · " + b.titel).font(.title2.bold())
                    .accessibilityAddTraits(.isHeader)
                    .accessibilityIdentifier("paar-titel")
                Button { wechseln(wahl.getauscht) } label: {
                    Label("Reihenfolge tauschen", systemImage: "arrow.up.arrow.down")
                        .frame(minHeight: 44)
                }.accessibilityIdentifier("paar-tauschen")
            }
            if let übung = wahl.aufgabe {
                Section("Erst selbst überlegen") {
                    lesetext(übung.frage, a, "paar-frage")
                    Wissensschalter(titel: "Ein Tipp zu jeder Karte", kennung: "paar-tipps", offen: $hilfen.tipps)
                    if hilfen.tipps {
                        lesetext(a.anders, a, "paar-tipp-eins")
                        lesetext(b.anders, b, "paar-tipp-zwei")
                    }
                    Wissensschalter(titel: "Eine mögliche Antwort", kennung: "paar-auflösen", offen: $hilfen.antwort)
                    if hilfen.antwort {
                        lesetext(übung.lösung, a, "paar-antwort")
                    }
                }
            } else {
                Section("Zwei verschiedene Themen") {
                    Text("Für diese beiden Karten habe ich keine gemeinsame Aufgabe. Erkläre beide einzeln. Was fällt dir auf?")
                        .accessibilityIdentifier("paar-getrennt")
                }
            }
            Vergleichskarte(karte: a, platz: "eins", öffnen: öffnen, belegt: $hilfen.ersterBeleg)
            Vergleichskarte(karte: b, platz: "zwei", öffnen: öffnen, belegt: $hilfen.zweiterBeleg)
            andereKarte(true)
            andereKarte(false)
        } else {
            Section("Was möchtest du vergleichen?") {
                if wahl.gleicheKarte, let k = wahl.erste.first {
                    Text("Beide Begriffe führen zur selben Karte. Lies sie oder wähle eine andere dazu.")
                        .accessibilityIdentifier("paar-gleich")
                    Button(k.titel) { öffnen(Fragefaden(k, sicht: .warum)) }
                        .frame(minHeight: 44).accessibilityIdentifier("paar-einzeln")
                } else {
                    Text("Ich brauche zwei eindeutige Karten. Wähle aus oder frage zum Beispiel «Vergleiche Verdunstung mit Regen».")
                        .accessibilityIdentifier("paar-auswahl")
                }
            }
            auswahl(wahl.erste, zuerst: true)
            auswahl(wahl.zweite, zuerst: false)
        }
    }

    @ViewBuilder private func lesetext(_ text: String, _ karte: Wissenskarte, _ id: String) -> some View {
        let fach = Fragefaden(karte).fach
        Text(text).font(.title3).lineSpacing(4).accessibilityIdentifier(id)
        Lesefenster(text: text, fach: fach, ort: id).buttonStyle(.borderless)
        let abschnitt = id == "paar-frage" ? "Frage" : id == "paar-antwort" ? "Antwort" : "Tipp zu " + karte.titel
        Zielton(text: text, fach: fach, freigegeben: true, kennung: id + "-ton", bezeichnung: abschnitt) {}
            .buttonStyle(.borderless)
    }

    private func nehmen(_ k: Wissenskarte, _ zuerst: Bool, liste: Bool = false) -> some View {
        Button(k.titel) {
            if let neu = wahl.wählen(k, zuerst: zuerst) { wechseln(neu) }
        }
        .multilineTextAlignment(.leading).frame(minHeight: 44)
        .accessibilityIdentifier((zuerst ? "paar-erst-" : "paar-dann-") + (liste ? "liste-" : "") + k.id)
    }

    @ViewBuilder private func auswahl(_ karten: [Wissenskarte], zuerst: Bool) -> some View {
        Section(zuerst ? "Erste Karte" : "Zweite Karte") {
            if karten.isEmpty {
                Text("Diesen Begriff finde ich nicht eindeutig. Wähle eine Karte aus der Liste.")
            } else if karten.count == 1, let k = karten.first {
                Text(k.titel).font(.headline)
            } else {
                ForEach(karten) { k in nehmen(k, zuerst) }
            }
        }
        andereKarte(zuerst)
    }

    private func andereKarte(_ zuerst: Bool) -> some View {
        Section {
            DisclosureGroup(zuerst ? "Erste Karte wählen" : "Zweite Karte wählen") {
                Themenwahl(bereich: zuerst ? $bereichA : $bereichB, ort: zuerst ? "paar-filter-a" : "paar-filter-b")
                ForEach(Wissensbibliothek.themen(zuerst ? bereichA : bereichB)) { thema in
                    DisclosureGroup(thema.titel) {
                        ForEach(thema.karten) { k in nehmen(k, zuerst, liste: true) }
                    }
                }
            }
        }
    }
}

@MainActor
private struct Vergleichskarte: View {
    let karte: Wissenskarte
    let platz: String
    let öffnen: (Fragefaden) -> Void
    @Binding var belegt: Bool

    var body: some View {
        Section(platz == "eins" ? "Erste Karte" : "Zweite Karte") {
            Text(karte.titel).font(.headline).accessibilityAddTraits(.isHeader)
            Text(karte.kurz).font(.title3).lineSpacing(4).accessibilityIdentifier("paar-text-" + platz)
            Lesefenster(text: karte.kurz, fach: Fragefaden(karte).fach, ort: "paar-" + platz)
                .buttonStyle(.borderless)
            Zielton(text: karte.kurz, fach: Fragefaden(karte).fach, freigegeben: true,
                    kennung: "paar-text-ton-" + platz, bezeichnung: "Karte " + karte.titel) {}
                .buttonStyle(.borderless)
            Text(karte.herkunft).font(.footnote).accessibilityIdentifier("paar-quelle-" + platz)
            Wissensschalter(titel: "Was belegt die Quelle?", kennung: "paar-herkunft-" + platz, offen: $belegt)
            if belegt {
                Text(karte.beleg).lineSpacing(4).accessibilityIdentifier("paar-beleg-" + platz)
                Zielton(text: karte.beleg, fach: Fragefaden(karte).fach, freigegeben: true,
                        kennung: "paar-beleg-ton-" + platz, bezeichnung: "Beleg zu " + karte.titel) {}
                    .buttonStyle(.borderless)
            }
            Button(karte.frage) { öffnen(Fragefaden(karte, sicht: .warum)) }
                .multilineTextAlignment(.leading).frame(minHeight: 44)
                .accessibilityIdentifier("paar-weiter-" + platz)
        }
    }
}

@MainActor
private struct QuellenwegView: View {
    @State var runde: Quellenweg
    var zurück = "Zurück zur Wissenskarte"
    @Environment(\.dismiss) private var schliessen
    @Environment(\.scenePhase) private var phase
    private enum Ort: Hashable { case aussage, hilfe, ausgang }
    @AccessibilityFocusState private var fokus: Ort?

    var body: some View {
        NavigationStack {
            ScrollViewReader { scroll in
                ScrollView {
                    VStack(alignment: .leading, spacing: 18) {
                        Text(runde.karte.titel).font(.title2.bold()).accessibilityAddTraits(.isHeader)
                        Text(runde.auftrag)
                        VStack(alignment: .leading, spacing: 10) {
                            Label("Lesetext von Chnobel", systemImage: "book").font(.headline)
                            Text(runde.karte.beleg).font(.title3).lineSpacing(4)
                                .accessibilityIdentifier("beleg-lesetext")
                            Text(runde.karte.herkunft).font(.footnote)
                                .accessibilityIdentifier("beleg-quelle")
                            Lesefenster(text: runde.karte.beleg, fach: .deutsch, ort: "beleg")
                        }
                        .padding(16).frame(maxWidth: .infinity, alignment: .leading)
                        .background(.background, in: RoundedRectangle(cornerRadius: 18))
                        Text(runde.titel).font(.headline).accessibilityAddTraits(.isHeader)
                            .accessibilityFocused($fokus, equals: .aussage).id(Ort.aussage)
                            .accessibilityIdentifier("beleg-nummer")
                        Text(runde.aussage).font(.title3.bold()).fixedSize(horizontal: false, vertical: true)
                            .accessibilityIdentifier("beleg-aussage")
                        Zielton(text: runde.lesetext, fach: .deutsch, freigegeben: true,
                                kennung: "beleg-ton", bezeichnung: runde.zweiteRunde ? "Text und Frage" : "Text und Aussage") {}
                            .id(runde.lesetext)
                        if let stand = runde.ergebnis, let grund = runde.grund {
                            ergebnis(stand, grund)
                        } else {
                            auswahl
                        }
                        Text("Deine Wahl bleibt nur hier. Sie verändert deinen Lernstand nicht.")
                            .font(.footnote).foregroundStyle(.secondary)
                    }
                    .padding().frame(maxWidth: 680, alignment: .leading).frame(maxWidth: .infinity)
                }
                .onChange(of: runde) { vorher, neu in
                    let ort: Ort
                    if vorher.nummer != neu.nummer || vorher.zweiteRunde != neu.zweiteRunde { ort = .aussage }
                    else if neu.fertig || (neu.vorher != nil && neu.wahl == nil && vorher.wahl != nil) { ort = .ausgang }
                    else if vorher.hilfen != neu.hilfen { ort = .hilfe }
                    else { return }
                    scroll.scrollTo(ort, anchor: .top)
                    fokus = ort
                }
            }
            .disabled(phase != .active)
            .background(Color(uiColor: .systemGroupedBackground))
            .navigationTitle("Was belegt der Text?")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Schliessen") { schliessen() }.accessibilityIdentifier("beleg-zu")
                }
            }
        }
    }

    @ViewBuilder private var auswahl: some View {
        if let rückfrage = runde.rückfrage {
            Text(rückfrage).font(.headline).accessibilityFocused($fokus, equals: .ausgang)
                .id(Ort.ausgang).accessibilityIdentifier("beleg-rueckfrage")
        }
        if let spur = runde.spur {
            VStack(alignment: .leading, spacing: 12) {
                Label(spur, systemImage: "lightbulb")
                if let schritt = runde.schritt { Text(schritt) }
            }
            .accessibilityElement(children: .combine)
            .accessibilityFocused($fokus, equals: .hilfe).id(Ort.hilfe)
            .accessibilityIdentifier("beleg-hinweis")
        }
        ForEach(Quellenweg.Urteil.allCases, id: \.rawValue) { urteil in
            let gewählt = runde.wahl == urteil
            Button { runde.wählen(urteil) } label: {
                Label(runde.beschriftung(urteil), systemImage: gewählt ? "checkmark.circle.fill" : "circle")
                    .multilineTextAlignment(.leading).frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
            }
            .buttonStyle(.bordered).accessibilityAddTraits(gewählt ? .isSelected : [])
            .accessibilityIdentifier("beleg-wahl-" + String(urteil.rawValue))
        }
        Button("Meine Wahl prüfen") { runde.prüfen() }.disabled(runde.wahl == nil)
            .buttonStyle(.borderedProminent).frame(minHeight: 44).accessibilityIdentifier("beleg-pruefen")
        Button(runde.hilfen == 0 ? "Textstelle finden" :
                runde.hilfen == 1 ? "Mit einem Satz vergleichen" : "Lösung mit Begründung zeigen") {
            runde.helfen()
        }.frame(minHeight: 44).accessibilityIdentifier("beleg-hilfe")
    }

    @ViewBuilder private func ergebnis(_ stand: String, _ grund: String) -> some View {
        Text(stand).font(.headline).accessibilityFocused($fokus, equals: .ausgang)
            .id(Ort.ausgang).accessibilityIdentifier("beleg-ergebnis")
        Text(grund).lineSpacing(4).accessibilityIdentifier("beleg-grund")
        if runde.weitere {
            Button(runde.zweiteRunde ? "Nächste Frage" : "Nächste Aussage") { runde.weiter() }
                .buttonStyle(.borderedProminent).frame(minHeight: 44).accessibilityIdentifier("beleg-weiter")
        } else {
            if let frage = runde.schlussfrage { Text(frage) }
            if runde.anzahlZumÜben > 0 {
                Button("Als Frage üben") { runde.alsFragenÜben() }
                    .buttonStyle(.bordered).frame(minHeight: 44).accessibilityIdentifier("beleg-nochmals")
            }
            Button(zurück) { schliessen() }
                .buttonStyle(.borderedProminent).frame(minHeight: 44).accessibilityIdentifier("beleg-fertig")
        }
    }
}
