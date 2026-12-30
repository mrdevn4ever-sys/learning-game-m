import SwiftUI
import PencilKit
import CryptoKit
import InputKit
import TaskEngine

@MainActor
struct HausaufgabenView: View {
    private enum Aktion: String, Identifiable {
        case schliessen = "Ohne Speichern schliessen?"
        case öffnen = "Den Entwurf durch das gespeicherte Blatt ersetzen?"
        case neu = "Ein neues Blatt beginnen?"
        case ersetzen = "Das gespeicherte Blatt ersetzen?"
        case löschen = "Das gespeicherte Blatt löschen?"
        case skizze = "Alle Striche auf diesem Blatt entfernen?"
        var id: String { rawValue }
    }

    let profil: Bildprofil
    private let leer: Hausblatt
    @State private var blatt: Hausblatt
    @State private var ursprung: Hausblatt
    @State private var ort: Hausablage?
    @State private var stand: Hausablage.Stand?
    @State private var meldung = ""
    @State private var beschäftigt = false
    @State private var aktion: Aktion?
    @State private var blattID = UUID()
    @State private var sitzung: UUID? = UUID()
    @Environment(\.zeitpause) private var pause
    @State private var bisherigesWort: Auftragswort?
    @State private var bisherigesThema: Lernlektion?
    @State private var wegwahl = Hausblatt.Wegwahl()
    @State private var skizze = FreieSkizze<PKStroke>()
    private var generation: UUID { skizze.fassung }
    private var zeichnung: PKDrawing? {
        skizze.striche.isEmpty ? nil : PKDrawing(strokes: skizze.striche)
    }
    private var darfZeichnen: Bool {
        sichtbar && skizzeOffen && phase == .active && !beschäftigt && aktion == nil
    }
    @State private var skizzeOffen = false
    @AccessibilityFocusState private var skizzenfokus: Bool
    @AccessibilityFocusState private var sachfokus: Bool
    @AccessibilityFocusState private var suchfokus: Suchzeile?
    private enum Suchzeile: String, Hashable {
        case fund = "haus-nachlesen"
        case themen = "haus-vorschlaege"
        case leer = "haus-kein-treffer"
        case frage = "haus-fragehilfe"
    }
    private enum Sprung: Equatable {
        case rechenweg(UUID)
        case skizze(UUID, UUID)
        case suche(UUID, UUID, Suchzeile)
    }
    @State private var sprung: Sprung?
    @State private var fokusziel: Sprung?
    @State private var sichtbar = false
    private var bereit: Sprung? {
        sichtbar && phase == .active && !beschäftigt ? sprung : nil
    }
    @State private var themen: [Lernlektion]?
    @State private var nachlesen: Lernsuche.Hausfund?
    @State private var sucht = false
    @State private var suche = UUID()
    @State private var bildDefekt = false
    @State private var übungswort: Auftragswort?
    @FocusState private var schreibt: String?
    @Environment(\.dismiss) private var schliessen
    @Environment(\.scenePhase) private var phase

    init(kanton: Reisekanton, klasse: Int, profil: Bildprofil) {
        let start = Hausblatt(kanton: kanton, klasse: klasse)
        self.profil = profil
        leer = start
        _blatt = State(initialValue: start)
        _ursprung = State(initialValue: start)
    }

    private var schutz: Hausblatt.Entwurfsschutz {
        blatt.schutz(gegenüber: ursprung, wiederherstellbar: skizze.kannVor)
    }
    private var geändert: Bool { schutz.geändert }
    private var gespeichert: Bool { stand?.blatt != nil || stand?.beschädigt == true }
    private var klasse: String { "\(blatt.kanton.rawValue) · \(blatt.klasse). Klasse" }

    var body: some View {
        NavigationStack {
            ScrollViewReader { liste in
                List {
                    werkzeuge
                    sachfragen
                    ablage
                    auftrag
                    ziel
                    themenwahl
                    entwürfe(liste)
                    sichern
                }
                .onAppear { sichtbar = true }
                .onDisappear {
                    sichtbar = false
                    zeichenflächeAblösen()
                    fokusziel = nil
                    suchfokus = nil
                }
                .task(id: bereit) { [ziel = bereit] in
                    guard let ziel else { return }
                    // Erst nach Rückkehr aus der Aufgabe und nach Einfügen der Zeile.
                    await Task.yield()
                    guard !Task.isCancelled, bereit == ziel else { return }
                    switch ziel {
                    case .rechenweg(let seite):
                        if seite == blattID, blatt.sachweg != nil, blatt.hinweis == nil {
                            liste.scrollTo("haus-sach-weiter", anchor: .center)
                            fokusziel = ziel
                        }
                    case .skizze(let seite, let feld):
                        if seite == blattID, feld == generation, skizzeOffen {
                            liste.scrollTo("haus-skizzenbereich", anchor: .center)
                            fokusziel = ziel
                        }
                    case .suche(let seite, let lauf, let zeile):
                        if suchzielGültig(seite, lauf, zeile) {
                            liste.scrollTo(zeile.rawValue, anchor: .center)
                            fokusziel = ziel
                        }
                    }
                    sprung = nil
                }
            }
            .scrollDismissesKeyboard(.interactively)
            .navigationTitle("Hausaufgaben")
            .navigationDestination(item: $übungswort) { wort in
                AuftragsprobeView(wort).id(wort)
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Schliessen") {
                        schreibt = nil
                        if schutz.rückfrage { aktion = .schliessen } else { beenden() }
                    }.accessibilityIdentifier("haus-schliessen")
                }
                ToolbarItem(placement: .confirmationAction) {
                    if schreibt != nil {
                        Button("Fertig") { schreibt = nil }.accessibilityIdentifier("haus-tastatur")
                    } else {
                        speicherknopf("haus-sichern")
                    }
                }
            }
            .alert(item: $aktion) { entscheidung($0) }
        }
        .modifier(Pausenblatt(profil: profil, fach: .hausaufgaben, blatt: $blatt, ursprung: $ursprung, sitzung: $sitzung,
                             stand: stand, arbeitet: beschäftigt, geändert: geändert,
                             wiederherstellbar: skizze.kannVor, erneut: { laden() },
                             vorbereiten: vorbereiten))
        .disabled(beschäftigt || phase != .active)
        .writingToolsBehavior(.disabled)
        .privacySensitive()
        .task { if ort == nil { laden() } }
        .onChange(of: phase) {
            if phase != .active {
                zeichenflächeAblösen()
                fokusziel = nil
                schreibt = nil
                aktion = nil
            }
            if phase == .background {
                wegwahl.verwerfen()
                if sucht { sucheLöschen() }
            }
        }
        .onChange(of: profil) { wegwahl.verwerfen(); sucheLöschen() }
        .onChange(of: sitzung) { wegwahl.verwerfen() }
        .onChange(of: blatt) { alt, neu in
            wegwahl.prüfen(neu, profil: profil, seite: blattID)
            if alt.auftrag != neu.auftrag || alt.hinweis != neu.hinweis { sucheLöschen() }
            if neu.schlüssel != nil { bisherigesWort = nil }
            if neu.thema != nil { bisherigesThema = nil }
            if geändert { meldung = "" }
        }
        .accessibilityHidden(phase != .active)
        .overlay { if phase != .active { Color(uiColor: .systemBackground).ignoresSafeArea() } }
    }

    private var werkzeuge: some View {
        Section {
            NavigationLink { ZahlenhilfeView() } label: {
                Label("Mit ganzen Zahlen rechnen", systemImage: "plus.forwardslash.minus")
            }.accessibilityIdentifier("haus-zahlen")
            NavigationLink { RechenschritteView() } label: {
                Label("Klammern und Dezimalzahlen", systemImage: "function")
            }.accessibilityIdentifier("haus-terme")
            NavigationLink { RechenwaageView(start: .einstieg) } label: {
                Label("Welche Zahl fehlt?", systemImage: "equal")
            }.accessibilityIdentifier("haus-waage")
            NavigationLink { MesshilfeView() } label: {
                Label("Uhrzeit, Geld und Masse", systemImage: "ruler")
            }.accessibilityIdentifier("haus-messen")
            NavigationLink { BruchwerkstattView() } label: {
                Label("Mit Brüchen rechnen", systemImage: "chart.pie")
            }.accessibilityIdentifier("haus-bruch")
            NavigationLink { ArgumenthilfeView() } label: {
                Label("Eine Meinung begründen", systemImage: "text.bubble")
            }.accessibilityIdentifier("haus-argument")
            NavigationLink { LernsucheView(kanton: blatt.kanton, stufe: blatt.klasse) } label: {
                Label("Ein Wort oder Thema nachschlagen", systemImage: "magnifyingglass")
            }.accessibilityIdentifier("haus-suche")
            NavigationLink { FreieThemen(ort: blatt.kanton, klasse: blatt.klasse) } label: {
                Label("Selbst antworten · ohne Auswahl", systemImage: "text.cursor")
            }.accessibilityIdentifier("haus-frei")
        } header: {
            Text("Direkt üben")
        } footer: {
            Text("Diese Übungen bleiben nur geöffnet, bis du zurückgehst. Nur dein eigenes Blatt unten kannst du speichern.")
        }
    }

    // Nur die geladene Zielzeile setzt den Fokus. Ein erneutes Einblenden
    // beim Scrollen darf den Fokus nicht vom aktuellen Feld wegziehen.
    private func fokussieren(_ ziel: Sprung) async {
        guard fokusziel == ziel else { return }
        await Task.yield()
        guard !Task.isCancelled, fokusziel == ziel else { return }
        fokusziel = nil
        guard phase == .active, sichtbar, !beschäftigt, sprung == nil else { return }
        switch ziel {
        case .rechenweg(let seite):
            if seite == blattID, blatt.sachweg != nil, blatt.hinweis == nil { sachfokus = true }
        case .skizze(let seite, let feld):
            if seite == blattID, feld == generation, skizzeOffen { skizzenfokus = true }
        case .suche(let seite, let lauf, let zeile):
            if suchzielGültig(seite, lauf, zeile) { suchfokus = zeile }
        }
    }

    private func übernehmen(_ weg: Sachweg, nach art: Hausblatt.Wegwahl.Übernahme) -> Bool {
        guard phase == .active, !beschäftigt, aktion == nil,
              wegwahl.übernehmen(weg, nach: art, auf: &blatt, profil: profil, seite: blattID) else { return false }
        sprung = .rechenweg(blattID)
        return true
    }

    private func sachhilfe(_ start: Sachweg?) -> SachhilfeView {
        let id = blattID, lauf = sitzung
        return SachhilfeView(blatt: blatt, start: start, prüfen: { weg in
            wegwahl.übernahme(weg, auf: blatt, profil: profil, seite: id)
        }, merken: { weg, art in
            guard id == blattID, lauf == sitzung else { return false }
            return übernehmen(weg, nach: art)
        })
    }

    private var sachfragen: some View {
        Section {
            if let weg = blatt.sachweg, blatt.hinweis == nil {
                NavigationLink {
                    sachhilfe(weg)
                } label: {
                    Label("Textaufgabe fortsetzen", systemImage: "bookmark.fill")
                }.id("haus-sach-weiter").accessibilityFocused($sachfokus)
                    .accessibilityIdentifier("haus-sach-weiter")
                    .task(id: fokusziel) { await fokussieren(.rechenweg(blattID)) }
                Text(weg.geschichte?.frage ?? "Die Aufgabe aus deinem Blatt")
                Button("Rechenweg vom Entwurf nehmen") { wegwahl.verwerfen(); blatt.sachweg = nil }
                    .accessibilityIdentifier("haus-sach-entfernen")
            }
            NavigationLink {
                sachhilfe(nil)
            } label: {
                Label("Textaufgaben entdecken", systemImage: "text.badge.checkmark")
            }.accessibilityIdentifier("haus-sach")
        } header: {
            Text("Meine Textaufgabe")
        } footer: {
            Text("Mit «Aufs Blatt übernehmen» merkst du dir einen Rechenweg. Speichere danach dein Blatt, wenn du ihn beim nächsten Mal wieder öffnen willst.")
        }
    }

    private var ablage: some View {
        Section {
            if beschäftigt { ProgressView("Blatt prüfen …") }
            if let stand, !beschäftigt, !stand.beschädigt, stand.blatt == nil {
                Text("Für dieses Profil ist noch kein Hausaufgabenblatt gesichert.")
                    .accessibilityIdentifier("haus-ablage-leer")
            }
            if let alt = stand?.blatt, !bildDefekt {
                Button("Gespeichertes Blatt öffnen · \(alt.kanton.rawValue) · \(alt.klasse). Klasse") {
                    if schutz.rückfrage { aktion = .öffnen } else { laden(öffnen: true) }
                }.accessibilityIdentifier("haus-oeffnen")
            }
            if stand?.beschädigt == true || bildDefekt {
                Text("Das Blatt ist beschädigt. Es wird nicht überschrieben. Du kannst es unten ausdrücklich löschen.")
            }
            if stand == nil && !beschäftigt {
                Button("Speicherstand neu prüfen") { laden() }.accessibilityIdentifier("haus-neu-laden")
            }
            if !meldung.isEmpty {
                Text(meldung).accessibilityIdentifier("haus-status")
            }
            if !blatt.leer || blatt != leer || skizze.kannVor {
                Button("Leeres Blatt beginnen") { if schutz.rückfrage { aktion = .neu } else { wechseln(auf: leer) } }
                    .accessibilityIdentifier("haus-neu")
            }
            Text("Schreibe nur deine Aufgabe und deine Ideen auf. Lass Namen, private Angaben und Geheimnisse weg, auch beim Zeichnen.")
        } header: {
            Text("Mein Blatt · \(profil.name) · \(klasse)")
        } footer: {
            Text("Ein Blatt pro Bildprofil, nur auf diesem Gerät. Wer das Profil öffnet, kann dein gespeichertes Blatt lesen. Es erscheint in keinem Bericht.")
        }
    }

    // Nur die manuelle Eingabe kann eine Wiederwahl anbieten. Beim Öffnen
    // eines Blatts sollen nie Vorschläge aus dem anderen Blatt erscheinen.
    private var auftragstext: Binding<String> {
        let id = blattID
        return Binding(get: { blatt.auftrag }, set: { text in
            guard id == blattID, phase == .active, !beschäftigt, aktion == nil, text != blatt.auftrag else { return }
            if let wort = blatt.schlüssel { bisherigesWort = wort }
            if let lektion = blatt.lektion { bisherigesThema = lektion }
            wegwahl.vorÄnderung(blatt, profil: profil, seite: id)
            übungswort = nil
            blatt.auftrag = text
        })
    }

    @ViewBuilder private var wiederwahl: some View {
        if wegwahl.vorgemerkt, blatt.hinweis == nil || blatt.hinweis == .leer {
            if wegwahl.passend(blatt, profil: profil, seite: blattID) != nil {
                Button("Meinen Rechenweg wieder aufs Blatt nehmen") {
                    guard phase == .active, !beschäftigt, aktion == nil,
                          let weg = wegwahl.passend(blatt, profil: profil, seite: blattID) else { return }
                    schreibt = nil
                    _ = übernehmen(weg, nach: .vormerkungErsetzen)
                }.accessibilityIdentifier("haus-sach-wieder")
            } else {
                Text("Dein Rechenweg gehört zum früheren Auftrag. Schreib den Auftrag wieder genau gleich, um den Weg zurückzuholen.")
            }
            Text("Beim Speichern oder Schliessen des Blatts verschwindet der Vorschlag. Das gilt auch, wenn du die App verlässt.")
                .font(.callout)
            Button("Vorgemerkten Rechenweg verwerfen") { wegwahl.verwerfen() }
                .accessibilityIdentifier("haus-sach-verwerfen")
        }
        if blatt.hinweis == nil, bisherigesWort != nil || bisherigesThema != nil {
            Text("Du hast den Auftrag geändert. Was passt noch?").font(.headline)
            if let wort = bisherigesWort, blatt.schlüssel == nil {
                Button("«\(wort.rawValue.capitalized)» wieder wählen") {
                    blatt.schlüssel = wort
                    schreibt = nil
                }.accessibilityIdentifier("haus-wort-wieder")
            }
            if let thema = bisherigesThema, blatt.thema == nil {
                Button("«\(blatt.themenname(thema))» wieder als Thema wählen") {
                    blatt.thema = thema.id
                    schreibt = nil
                }.accessibilityIdentifier("haus-thema-wieder")
            }
            Button("Übrige Vorschläge ausblenden") {
                bisherigesWort = nil
                bisherigesThema = nil
            }.accessibilityIdentifier("haus-wahl-verwerfen")
        }
    }

    private var auftrag: some View {
        Section("1 · Was sollst du tun?") {
            feld("Zum Beispiel «Vergleiche die beiden Strecken»", auftragstext, "haus-auftrag", 160)
            if blatt.sachweg?.eigene == true {
                Text("Wenn du den Auftrag änderst, löst sich dein Rechenweg vom Blatt. Beim gleichen Wortlaut kannst du ihn wieder wählen.")
            }
            if let hinweis = blatt.hinweis, hinweis != .leer {
                Text(hinweis.text).accessibilityIdentifier("haus-schutz")
            }
            let lesart = blatt.lesart
            let unklar = blatt.hinweis == nil && Lernsuche.Rechenweg.unklarerZähler(blatt.auftrag)
            if blatt.hinweis == nil, let waage = Rechenwaage(blatt.auftrag) {
                NavigationLink("Diese Lücke auf der Rechenwaage lösen") {
                    RechenwaageView(start: waage)
                }.accessibilityIdentifier("haus-waage-direkt")
            } else if unklar {
                Text(Lernsuche.Rechenweg.zählerhinweis)
                    .accessibilityIdentifier("haus-zaehler")
            } else if blatt.hinweis == nil, let fehler = Bruchwerkstatt.vergleichsfehler(blatt.auftrag) {
                Text(fehler.rawValue).accessibilityIdentifier("haus-bruchfehler")
            } else if let lesart {
                NavigationLink {
                    List { Rechenlesart(weg: lesart) }
                        .navigationTitle("Was meinst du?").navigationBarTitleDisplayMode(.inline)
                        .privacySensitive().writingToolsBehavior(.disabled)
                } label: {
                    Label(lesart.lesart == .zeit ? "Uhrzeit oder Division?" : "Bruch oder Division?",
                          systemImage: "arrow.triangle.branch").frame(minHeight: 44)
                }.accessibilityIdentifier("haus-lesart")
            } else if blatt.hinweis == nil, blatt.auftrag.utf8.count <= 640, Zahlenhilfe(blatt.auftrag) != nil {
                NavigationLink("Diese Rechnung Schritt für Schritt lösen") {
                    ZahlenhilfeView(start: blatt.auftrag)
                }.accessibilityIdentifier("haus-direkt")
            } else if blatt.hinweis == nil, blatt.auftrag.utf8.count <= 640, let bruch = try? Bruchwerkstatt(blatt.auftrag) {
                NavigationLink("Diese Bruchrechnung öffnen") { BruchwerkstattView(start: bruch) }
            }
            if !unklar, lesart == nil, blatt.hinweis == nil, blatt.auftrag.utf8.count <= 640,
               Rechenschritte(blatt.auftrag) != nil, Zahlenhilfe(blatt.auftrag) == nil {
                NavigationLink("Mit Klammern oder Dezimalzahlen rechnen") {
                    RechenschritteView(start: blatt.auftrag)
                }.accessibilityIdentifier("haus-term-direkt")
            }
            if blatt.hinweis == nil, !blatt.auftrag.isEmpty || blatt.skizze != nil || !blatt.weg.isEmpty {
                NavigationLink("Zwei Zahlen aus meinem Blatt zuordnen") {
                    sachhilfe(Sachweg(klasse: blatt.klasse))
                }.accessibilityIdentifier("haus-sach-eigen")
            }
            wiederwahl
            let wörter = blatt.auftragswörter
            if !wörter.isEmpty {
                Text("Diese Wörter könnten passen. Wähle, womit du beginnen willst.")
                ForEach(wörter, id: \.self) { wort in
                    Button { blatt.schlüssel = wort; schreibt = nil } label: {
                        Label(wort.rawValue.capitalized, systemImage: blatt.schlüssel == wort ? "checkmark.circle.fill" : "circle")
                    }.accessibilityIdentifier("haus-wort-" + wort.rawValue)
                }
            }
            Picker("Auftragswort wählen", selection: $blatt.schlüssel) {
                Text("Offen").tag(nil as Auftragswort?)
                ForEach(Auftragswort.allCases, id: \.self) { wort in
                    Text(wort.rawValue.capitalized).tag(Optional(wort))
                }
            }.pickerStyle(.navigationLink).accessibilityIdentifier("haus-woerter")
        }
    }

    @ViewBuilder private var ziel: some View {
        if let wort = blatt.schlüssel {
            Section(wort.rawValue.capitalized) {
                Text(wort.plan.ziel).font(.headline)
                Auftragsschritte(plan: wort.plan).id("schritte-\(blattID)-\(wort.rawValue)")
                Button {
                    guard phase == .active, !beschäftigt, übungswort == nil, blatt.schlüssel == wort else { return }
                    schreibt = nil
                    übungswort = wort
                } label: {
                    Label("An zwei Beispielen üben", systemImage: "list.bullet.clipboard")
                        .frame(maxWidth: .infinity, minHeight: 48, alignment: .leading)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.borderedProminent)
                .accessibilityHint("Öffnet eine Übung. Dein eigenes Blatt bleibt erhalten.")
                .accessibilityIdentifier("haus-probe")
                Text(wort.plan.kontrolle)
            }
        }
    }

    private var ergebniszeile: Suchzeile? {
        guard !sucht, let themen, blatt.hinweis == nil else { return nil }
        if nachlesen != nil { return .fund }
        return themen.isEmpty ? .leer : .themen
    }

    private func suchzielGültig(_ seite: UUID, _ lauf: UUID, _ zeile: Suchzeile) -> Bool {
        guard seite == blattID, lauf == suche, schreibt == nil else { return false }
        if zeile == .frage { return blatt.hinweis == nil || blatt.hinweis == .leer }
        return ergebniszeile == zeile
    }

    private func suchzeile<Inhalt: View>(_ zeile: Suchzeile, @ViewBuilder inhalt: () -> Inhalt) -> some View {
        let ziel = Sprung.suche(blattID, suche, zeile)
        return inhalt()
            .id(zeile.rawValue)
            .accessibilityIdentifier(zeile.rawValue)
            .accessibilityFocused($suchfokus, equals: zeile)
            .task(id: fokusziel) { await fokussieren(ziel) }
    }

    private func nachschlag(_ fund: Lernsuche.Hausfund?, von zeile: Suchzeile) -> some View {
        let seite = blattID, lauf = suche
        return Hausnachschlag(kanton: blatt.kanton, klasse: blatt.klasse, fund: fund) {
            guard phase == .active, seite == blattID, lauf == suche else { return }
            schreibt = nil
            sprung = .suche(seite, lauf, zeile)
        }
    }

    private var themenwahl: some View {
        Section("2 · Wo brauchst du Hilfe?") {
            if sucht { ProgressView("Suche im Lernmaterial …") }
            if !blatt.auftrag.isEmpty && blatt.hinweis == nil {
                Button("Thema zum Auftrag suchen") { suchen() }
                    .disabled(sucht).accessibilityIdentifier("haus-finden")
                if let nachlesen {
                    suchzeile(.fund) {
                        NavigationLink {
                            nachschlag(nachlesen, von: .fund)
                        } label: {
                            Label(nachlesen.titel, systemImage: "book.pages")
                                .multilineTextAlignment(.leading).frame(minHeight: 44)
                        }
                    }
                    Text("Prüfe, was zu deinem Auftrag passt. Dein Entwurf bleibt hier auf dem Blatt.")
                        .font(.callout)
                }
                if let themen {
                    if themen.isEmpty && nachlesen == nil {
                        suchzeile(.leer) {
                            Text("Ich finde dazu kein sicheres Thema aus deiner Klasse. Wähle es selbst oder frag jemanden, der die Aufgabe kennt.")
                        }
                    } else if !themen.isEmpty {
                        suchzeile(.themen) { Text("Prüfe selbst, welche Lernseite passt.") }
                        ForEach(themen) { l in
                            Button(l.fach.titel + " · " + blatt.themenname(l)) { blatt.thema = l.id }
                                .accessibilityIdentifier("haus-treffer-" + l.id)
                        }
                    }
                }
            }
            suchzeile(.frage) {
                NavigationLink {
                    nachschlag(nil, von: .frage)
                } label: {
                    Label("Eine eigene Frage stellen", systemImage: "questionmark.bubble")
                        .frame(minHeight: 44)
                }
            }
            NavigationLink {
                Hausthemen(blatt: $blatt)
            } label: {
                Label("Alle Fächer · " + klasse, systemImage: "books.vertical")
            }.accessibilityIdentifier("haus-themen")
            if let l = blatt.lektion, blatt.verdecken(l) {
                NavigationLink {
                    LernlektionView(lektion: l, einstieg: .mitmachen, aussageOffen: true)
                } label: {
                    Label(blatt.themenname(l), systemImage: "book").frame(minHeight: 44)
                }.accessibilityIdentifier("haus-aussage-thema")
                Button("Thema abwählen") { blatt.thema = nil }
            } else if let l = blatt.lektion {
                Text(l.fach.titel + " · " + l.titel).font(.headline)
                Hausbeispiel(lektion: l, kanton: blatt.kanton, fragenID: blatt.fragenID).id("beispiel-\(blattID)-\(l.id)")
                if let f = Freifrage.zumThema(l, ort: blatt.kanton) {
                    NavigationLink {
                        FreifrageView.zuhause(f, ort: blatt.kanton, vonHausblatt: true)
                    } label: {
                        Label("Eine Kurzaufgabe aus diesem Abschnitt", systemImage: "pencil.line")
                    }.accessibilityIdentifier("haus-frei-thema")
                }
                Button("Thema abwählen") { blatt.thema = nil }
            } else if blatt.thema != nil {
                Button("Altes Thema entfernen") { blatt.thema = nil }
            }
        }
    }

    private func feld(_ titel: String, _ text: Binding<String>, _ id: String, _ grenze: Int) -> some View {
        let seite = blattID
        let eingabe = Binding<String>(get: { text.wrappedValue }, set: { wert in
            guard seite == blattID, phase == .active, !beschäftigt, aktion == nil else { return }
            text.wrappedValue = wert
            wegwahl.prüfen(blatt, profil: profil, seite: seite)
        })
        return TextField(titel, text: eingabe, axis: .vertical)
            .id("\(seite)-\(id)")
            .lineLimit(1...8).textFieldStyle(.roundedBorder)
            .focused($schreibt, equals: id).autocorrectionDisabled()
            .textInputAutocapitalization(.never)
            .accessibilityLabel(Text(titel)).accessibilityIdentifier(id)
            .accessibilityHint(Text("Bis \(grenze) Zeichen."))
    }

    private func entwürfe(_ liste: ScrollViewProxy) -> some View {
        Section {
            feld("Mein erster Weg", $blatt.weg, "haus-weg", 600)
            Button {
                guard phase == .active, !beschäftigt else { return }
                schreibt = nil
                fokusziel = nil
                skizzeOffen.toggle()
                if skizzeOffen {
                    sprung = .skizze(blattID, generation)
                } else {
                    sprung = nil
                    skizzenfokus = false
                    skizze.wechseln()
                }
            } label: {
                Label(skizzeOffen ? "Meine Skizze zuklappen" : "Meine Skizze öffnen",
                      systemImage: skizzeOffen ? "chevron.up" : "pencil.tip")
                    .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.bordered)
            .accessibilityIdentifier("haus-zeichnen")
            .accessibilityValue(blatt.skizze == nil ? "Noch leer" : "Skizze vorhanden")
            if skizzeOffen {
                Text("Zeichne mit dem Finger oder Stift. Du kannst deine Idee auch in «Mein erster Weg» beschreiben.")
                skizzenfeld.frame(height: 220).id("haus-skizzenbereich")
                strichwerkzeuge
                if blatt.skizze != nil {
                    Button("Skizze entfernen", role: .destructive) { aktion = .skizze }
                        .accessibilityIdentifier("haus-skizze-entfernen")
                }
            }
            if blatt.hinweis == nil, let wort = blatt.schlüssel { Text(wort.plan.kontrolle).font(.headline) }
            if blatt.hinweis == nil && !blatt.weg.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && blatt.fassung.isEmpty {
                Button("Ersten Weg zum Überarbeiten kopieren") {
                    guard phase == .active, !beschäftigt, blatt.fassung.isEmpty, blatt.hinweis == nil else { return }
                    blatt.fassung = blatt.weg
                    schreibt = "haus-fassung"
                }.accessibilityIdentifier("haus-kopie")
            }
            feld("Mein zweiter Weg", $blatt.fassung, "haus-fassung", 600)
            if let hilfe = blatt.erklärhilfe {
                Hauserklärung(hilfe: hilfe) { schreibt = nil }
                    .id(hilfe).id(blattID)
            }
            if let vergleich = blatt.vergleich {
                Text(vergleich).accessibilityIdentifier("haus-vergleich")
                FassungenView(blatt: blatt, kennung: "haus", liste: liste, blattID: blattID) { schreibt = nil }.id(blattID)
            }
            if let schutz = blatt.hinweis, schutz != .leer {
                Text(schutz.text).accessibilityIdentifier("haus-entwurf-schutz")
            } else {
                Text("Zeige, wie du auf die Lösung gekommen bist. Was ist jetzt klarer? Was möchtest du deiner Lehrperson zeigen?")
            }
        } header: {
            Text("3 · Ausprobieren und überarbeiten")
        } footer: {
            Text("Chnobel vergleicht die Wörter. Ob dein Weg oder deine Zeichnung fachlich passt, prüfst du mit jemandem zusammen.")
        }
    }

    private func zeichenflächeAblösen() {
        guard skizzeOffen else { return }
        skizzenfokus = false
        skizze.wechseln()
        if case .skizze? = sprung { sprung = .skizze(blattID, generation) }
        if case .skizze? = fokusziel { fokusziel = nil }
    }

    private var skizzenfeld: some View {
        let id = generation, seite = blattID
        return ZStack {
            AngepasstesZiffernfeld(original: zeichnung, hausaufgabe: true) { bild in
                guard seite == blattID, id == generation, darfZeichnen,
                      bild != (zeichnung ?? PKDrawing()),
                      skizze.zeichnen(bild.strokes, von: id, erlaubt: darfZeichnen) else { return }
                blatt.skizze = bild.strokes.isEmpty ? nil : bild.dataRepresentation()
            }
            .id(id)
            .accessibilityHidden(true)
        }
        .frame(maxWidth: 240, maxHeight: 220)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay {
            RoundedRectangle(cornerRadius: 12).strokeBorder(Color.indigo, lineWidth: 2)
                .allowsHitTesting(false).accessibilityHidden(true)
        }
        // Nur das innere Stiftfeld wechselt. Name und Fokus gehören zum
        // sichtbaren Rahmen, auch wenn der letzte Strich verschwindet.
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Platz für deine eigene Skizze")
        .accessibilityValue(Text(skizze.beschreibung))
        .accessibilityIdentifier("haus-skizze")
        .accessibilityHint("Du kannst auch in «Mein erster Weg» schreiben.")
        .accessibilityFocused($skizzenfokus)
        .task(id: fokusziel) { await fokussieren(.skizze(seite, id)) }
    }

    private var strichwerkzeuge: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(skizze.beschreibung).font(.callout).accessibilityIdentifier("haus-striche")
            ViewThatFits(in: .horizontal) {
                HStack { strichtasten }.fixedSize(horizontal: true, vertical: false)
                VStack(alignment: .leading) { strichtasten }
            }
            .buttonStyle(.bordered)
            if skizze.kannVor {
                Text("Wenn du neu zeichnest, kannst du die zurückgenommenen Striche nicht mehr holen.")
                    .font(.callout).fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    @ViewBuilder private var strichtasten: some View {
        let id = generation
        Button { berichtigen(.zurück, von: id) } label: {
            Label("Strich zurück", systemImage: "arrow.uturn.backward").frame(minHeight: 44)
        }
        .disabled(!darfZeichnen || !skizze.kannZurück).accessibilityIdentifier("haus-strich-zurueck")
        Button { berichtigen(.vor, von: id) } label: {
            Label("Wiederherstellen", systemImage: "arrow.uturn.forward").frame(minHeight: 44)
        }
        .disabled(!darfZeichnen || !skizze.kannVor).accessibilityIdentifier("haus-strich-vor")
    }

    private func berichtigen(_ richtung: FreieSkizze<PKStroke>.Richtung, von id: UUID) {
        guard skizze.berichtigen(richtung, von: id, erlaubt: darfZeichnen) else { return }
        schreibt = nil
        guard let bild = zeichnung else { blatt.skizze = nil; return }
        // Beim Rückweg zum gespeicherten Bild dieselben Daten behalten.
        // Eine erneute Kodierung muss nicht bytegleich ausfallen.
        if let daten = ursprung.skizze, let alt = try? PKDrawing(data: daten),
           bild == PKDrawing(strokes: alt.strokes) {
            blatt.skizze = daten
        } else {
            blatt.skizze = bild.dataRepresentation()
        }
    }

    private func speicherknopf(_ id: String) -> some View {
        Button("Speichern") {
            schreibt = nil
            if gespeichert { aktion = .ersetzen } else { schreiben(löschen: false) }
        }
        .disabled(stand == nil || stand?.beschädigt == true || bildDefekt || blatt.hinweis != nil || !geändert || stand?.blatt == blatt)
        .accessibilityIdentifier(id)
    }

    private var sichern: some View {
        Section("Auf diesem Gerät") {
            if let hinweis = blatt.hinweis { Text(hinweis.text) }
            speicherknopf("haus-speichern")
            if gespeichert {
                Button("Gespeichertes Blatt löschen", role: .destructive) { aktion = .löschen }
                    .accessibilityIdentifier("haus-loeschen")
            }
            if !meldung.isEmpty { Text(meldung).accessibilityIdentifier("haus-status-unten") }
        }
    }

    private func beenden() {
        guard phase == .active, !beschäftigt else { return }
        wegwahl.verwerfen()
        Pausenblatt.abmelden($sitzung, aus: pause, profil: profil, fach: .hausaufgaben)
        schliessen()
    }

    private func entscheidung(_ wahl: Aktion) -> Alert {
        let text: String
        let taste: String
        switch wahl {
        case .ersetzen:
            taste = "Ersetzen"
            text = "Nur das neue Blatt bleibt auf dem Gerät. Wer dein Bildprofil nutzt, kann es öffnen."
        case .löschen:
            taste = "Blatt löschen"
            text = skizze.kannVor && !geändert
                ? "Die gespeicherte Fassung und die zurückgenommenen Striche auf diesem Blatt gehen verloren."
                : "Die gespeicherte Fassung wird entfernt. Ungespeicherte Änderungen bleiben hier offen."
        case .skizze:
            taste = "Skizze leeren"
            text = "Auch zurückgenommene Striche gehen verloren. Eine gespeicherte Fassung bleibt bis zum Speichern oder Löschen erhalten."
        case .öffnen, .neu, .schliessen:
            taste = "Änderungen verwerfen"
            text = schutz.erklärung
        }
        return Alert(title: Text(wahl.rawValue), message: Text(text), primaryButton: .destructive(Text(taste)) {
            guard phase == .active, !beschäftigt else { return }
            switch wahl {
            case .ersetzen: schreiben(löschen: false)
            case .löschen: schreiben(löschen: true)
            case .skizze:
                skizze = FreieSkizze()
                blatt.skizze = nil
            case .schliessen: beenden()
            case .öffnen: laden(öffnen: true)
            case .neu: wechseln(auf: leer)
            }
        }, secondaryButton: .cancel(Text("Abbrechen")))
    }

    private func wechseln(auf neu: Hausblatt) {
        guard vorbereiten(neu) else {
            meldung = "Diese Skizze lässt sich nicht öffnen. Das gespeicherte Blatt bleibt erhalten."
            return
        }
        blatt = neu
        ursprung = neu
    }

    private func vorbereiten(_ neu: Hausblatt) -> Bool {
        var bild: PKDrawing?
        if let daten = neu.skizze {
            do { bild = try PKDrawing(data: daten) }
            catch { return false }
        }
        schreibt = nil
        sucheLöschen()
        wegwahl.verwerfen()
        fokusziel = nil
        sachfokus = false
        skizzenfokus = false
        blattID = UUID()
        // Gesichertes Blatt und freiwillig geöffneter Pausenentwurf nutzen
        // denselben Einstieg. Erst die sichtbare Zeile darf den Fokus setzen.
        sprung = neu.sachweg != nil && neu.hinweis == nil ? .rechenweg(blattID) : nil
        bisherigesWort = nil
        bisherigesThema = nil
        übungswort = nil
        skizzeOffen = false
        skizze = FreieSkizze(striche: bild?.strokes ?? [])
        meldung = ""
        return true
    }

    private func suchen() {
        schreibt = nil
        guard phase == .active, blatt.hinweis == nil, !beschäftigt, !sucht else { return }
        sucheLöschen()
        let id = suche
        sucht = true
        let ort = blatt.kanton, klasse = blatt.klasse, text = blatt.auftrag
        Task {
            let ergebnis = await Task.detached(priority: .userInitiated) {
                let index = Lernsuche(kanton: ort, stufe: klasse)
                var anfrage = Hausblatt(kanton: ort, klasse: klasse)
                anfrage.auftrag = text
                return (anfrage.themenvorschläge(in: index), Lernsuche.Hausfund(anfrage, in: index))
            }.value
            guard id == suche else { return }
            sucht = false
            guard phase != .background, blatt.hinweis == nil,
                  blatt.kanton == ort, blatt.klasse == klasse, blatt.auftrag == text else { return }
            themen = ergebnis.0
            nachlesen = ergebnis.1
            if sichtbar, schreibt == nil, let zeile = ergebniszeile {
                sprung = .suche(blattID, id, zeile)
            }
        }
    }

    private func sucheLöschen() {
        if case .suche? = sprung { sprung = nil }
        if case .suche? = fokusziel { fokusziel = nil }
        suchfokus = nil
        suche = UUID()
        sucht = false
        themen = nil
        nachlesen = nil
    }

    private func laden(öffnen: Bool = false) {
        guard !beschäftigt else { return }
        zeichenflächeAblösen()
        beschäftigt = true
        meldung = ""
        Task {
            defer { beschäftigt = false }
            do {
                let ziel = try Hausablage(basis: Profilverwaltung.basis(), profil: profil) {
                    Data(SHA256.hash(data: $0)).base64EncodedString()
                }
                let aktuellerStand = try await Reiseablage.gemeinsam.hausblatt(ziel)
                ort = ziel
                bildDefekt = false
                if let daten = aktuellerStand.blatt?.skizze {
                    bildDefekt = (try? PKDrawing(data: daten)) == nil
                }
                stand = aktuellerStand
                if öffnen, phase == .active {
                    if let alt = aktuellerStand.blatt { wechseln(auf: alt) }
                    else { meldung = "Das Blatt ist nicht mehr lesbar oder wurde inzwischen gelöscht." }
                }
            } catch {
                stand = nil
                meldung = "Das Blatt ist nicht zugänglich. Prüfe dein Bildprofil. Du kannst hier ohne Speichern arbeiten."
            }
        }
    }

    private func schreiben(löschen: Bool) {
        guard !beschäftigt, phase == .active, let ort, let vorher = stand else { return }
        guard löschen || (geändert && vorher.blatt != blatt) else { return }
        wegwahl.verwerfen()
        zeichenflächeAblösen()
        let neu = blatt
        beschäftigt = true
        Task {
            defer { beschäftigt = false }
            do {
                stand = try await Reiseablage.gemeinsam.hausblatt(ort, ersetzen: löschen ? nil : neu, nach: vorher)
                if löschen {
                    bildDefekt = false
                    if !geändert { wechseln(auf: leer) }
                    else { ursprung = Hausblatt(kanton: blatt.kanton, klasse: blatt.klasse) }
                    meldung = "Gespeichertes Blatt gelöscht."
                } else {
                    ursprung = neu
                    meldung = "Dein Blatt ist auf diesem Gerät gespeichert."
                }
            } catch {
                stand = nil
                meldung = "Speichern oder Löschen nicht bestätigt. Vielleicht hat sich das Blatt oder das Profil geändert. Prüfe oben den Speicherstand. Dein Entwurf ist noch hier."
            }
        }
    }
}

@MainActor
private struct Hausnachschlag: View {
    let kanton: Reisekanton
    let klasse: Int
    let fund: Lernsuche.Hausfund?
    let zumBlatt: () -> Void
    @Environment(\.dismiss) private var zurück

    var body: some View {
        LernsucheView(kanton: kanton, stufe: klasse, einstieg: fund)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Zum Blatt") { zumBlatt(); zurück() }.accessibilityIdentifier("haus-zurueck")
                }
            }
    }
}

@MainActor
private struct Hausthemen: View {
    @Binding var blatt: Hausblatt
    @Environment(\.dismiss) private var zurück

    var body: some View {
        List {
            ForEach(blatt.kanton.fächer(stufe: blatt.klasse), id: \.self) { fach in
                Section {
                    ForEach(Lernmaterial.fachthemen(fach: fach, stufe: blatt.klasse, kanton: blatt.kanton)) { l in
                        Button {
                            blatt.thema = l.id
                            zurück()
                        } label: {
                            Label(blatt.themenname(l), systemImage: blatt.thema == l.id ? "checkmark.circle.fill" : fach.symbol)
                                .frame(minHeight: 44)
                        }.accessibilityIdentifier("haus-thema-" + l.id)
                    }
                } header: { Text(fach.titel) }
            }
        }.navigationTitle("Thema wählen")
    }
}

@MainActor
private struct Hauserklärung: View {
    let hilfe: Hausblatt.Erklärhilfe
    let beginnen: () -> Void
    @State private var offen = false
    @State private var beispiel = false
    @State private var wechseln = false
    @AccessibilityFocusState private var fokus: Stelle?
    private enum Stelle: Hashable { case start, beispiel, wechseln }

    private var hörtext: String {
        var text = hilfe.einstieg + " " + hilfe.frage
        if beispiel { text += " Ein anderes Beispiel. " + hilfe.beispiel }
        if wechseln { text += " " + hilfe.wechsel }
        return text
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Button {
                beginnen()
                offen.toggle()
                beispiel = false
                wechseln = false
                if offen { fokus = .start }
            } label: {
                Label(offen ? "Erklärhilfe schliessen" : "Meinen Weg erklären",
                      systemImage: offen ? "chevron.up" : "bubble.left.and.bubble.right")
                    .multilineTextAlignment(.leading).frame(minHeight: 44)
            }
            .accessibilityValue(offen ? "Geöffnet" : "Geschlossen")
            .accessibilityIdentifier("haus-erklaeren")
            if offen {
                Text(hilfe.einstieg).font(.headline)
                    .accessibilityFocused($fokus, equals: .start)
                    .accessibilityIdentifier("haus-erklaeren-anfang")
                Text(hilfe.frage).accessibilityIdentifier("haus-erklaeren-frage")
                if beispiel {
                    Text("Ein anderes Beispiel").font(.headline).accessibilityAddTraits(.isHeader)
                    Text(hilfe.beispiel).accessibilityFocused($fokus, equals: .beispiel)
                        .accessibilityIdentifier("haus-erklaeren-beispieltext")
                } else {
                    Button("Ein anderes Beispiel anschauen") {
                        beispiel = true
                        fokus = .beispiel
                    }.frame(minHeight: 44).accessibilityIdentifier("haus-erklaeren-beispiel")
                }
                if wechseln {
                    Text(hilfe.wechsel).accessibilityFocused($fokus, equals: .wechseln)
                        .accessibilityIdentifier("haus-erklaeren-wechseltext")
                } else {
                    Button("Anders zeigen") {
                        wechseln = true
                        fokus = .wechseln
                    }.frame(minHeight: 44).accessibilityIdentifier("haus-erklaeren-wechsel")
                }
                if beispiel || wechseln {
                    Button("Noch einmal selbst erklären") {
                        beispiel = false
                        wechseln = false
                        fokus = .start
                    }.frame(minHeight: 44).accessibilityIdentifier("haus-erklaeren-neu")
                }
                Zielton(text: hörtext, fach: .deutsch, freigegeben: true,
                        kennung: "haus-erklaeren-ton", bezeichnung: "Erklärhilfe") {}
                Text("Du kannst laut oder leise üben. Chnobel hört nicht zu und bewertet deinen Weg nicht.")
                    .font(.callout)
            }
        }
        .buttonStyle(.bordered)
    }
}

@MainActor
private struct Hausbeispiel: View {
    let lektion: Lernlektion
    let kanton: Reisekanton
    let fragenID: String?
    @State private var stufe = 0
    @State private var vergleich = false

    var body: some View {
        let l = lektion
        Text("Ein Beispiel von Chnobel. Überlege, was du für deine eigene Aufgabe brauchen kannst.")
        if let start = Lernpfad(fach: l.fach, stufe: l.stufe, kanton: kanton)?.einstieg {
            DisclosureGroup("Was brauche ich für dieses Fach?") {
                Text(start.vorwissen)
                Text(start.frage).font(.headline)
                DisclosureGroup("Einstieg vergleichen") { Text(start.vergleich) }
                if let vorher = start.rückblick, vorher.id != fragenID {
                    NavigationLink("Noch einmal zurück · " + vorher.titel) { LernlektionView(lektion: vorher) }
                }
            }
        }
        DisclosureGroup("Wo fange ich an?") {
            Text(l.wissen)
            DisclosureGroup("Zeig mir ein Beispiel") { Text(l.beispiel) }
        }
        DisclosureGroup {
            Text(l.versuchen).font(.headline)
            if stufe >= 1 { Text(l.tipp) }
            if stufe >= 2 { Text(l.schritt) }
            if stufe >= 3 { Text(l.lösung) }
            if stufe < 3 {
                Button(["Kleine Hilfe", "Ein Schritt", "Beispiel auflösen"][min(stufe, 2)]) {
                    stufe = min(stufe + 1, 3)
                }.accessibilityIdentifier("haus-tipp-weiter")
            }
        } label: {
            Text("Ich brauche einen Tipp zum Üben").accessibilityIdentifier("haus-tipp")
        }
        DisclosureGroup("Kann ich es schon allein?") {
            Text(l.anwenden).font(.headline)
            if vergleich { Text(l.vergleich) }
            else {
                Button("Meinen Versuch vergleichen") { vergleich = true }
                    .accessibilityIdentifier("haus-vergleich-zeigen")
            }
        }
        NavigationLink("Zur Lernseite mit Übungen") { LernlektionView(lektion: l) }
            .accessibilityIdentifier("haus-lernseite")
    }
}

/// Die Rückgabe ändert ausschliesslich den Entwurf. Gesichert wird erst
/// durch die vorhandene, profilgebundene Aktion des Hausaufgabenblatts.
@MainActor
private struct SachhilfeView: View {
    typealias Übernahme = Hausblatt.Wegwahl.Übernahme
    let blatt: Hausblatt
    let prüfen: (Sachweg) -> Übernahme
    let merken: (Sachweg, Übernahme) -> Bool
    @State private var auswahl: Sachweg?
    @State private var seite = UUID()
    @State private var ersetzen: (weg: Sachweg, art: Übernahme)?
    @Environment(\.dismiss) private var zurück
    @Environment(\.scenePhase) private var phase

    init(blatt: Hausblatt, start: Sachweg?, prüfen: @escaping (Sachweg) -> Übernahme,
         merken: @escaping (Sachweg, Übernahme) -> Bool) {
        self.blatt = blatt
        self.prüfen = prüfen
        self.merken = merken
        _auswahl = State(initialValue: start)
    }

    var body: some View {
        Group {
            if let auswahl {
                SachaufgabeView(blatt: blatt, start: auswahl, wechseln: wechseln, übernehmen: übernehmen)
                    .id(seite)
            } else {
                List {
                    Section("Mein Auftrag") {
                        if blatt.hinweis == nil, !blatt.auftrag.isEmpty || blatt.skizze != nil || !blatt.weg.isEmpty {
                            Button("Zwei Zahlen aus meinem Blatt zuordnen") { wechseln(Sachweg(klasse: blatt.klasse)) }
                                .accessibilityIdentifier("sach-eigene")
                        } else {
                            Text("Für deine eigene Textaufgabe kannst du zuerst auf dem Blatt schreiben oder zeichnen.")
                        }
                    }
                    Section("\(blatt.klasse). Klasse · Eine Geschichte wählen") {
                        let geschichten = Sachfrage.angebot(blatt.klasse)
                        if geschichten.isEmpty { Text("Die Geschichten konnten nicht geladen werden.") }
                        ForEach(geschichten) { q in
                            VStack(alignment: .leading, spacing: 8) {
                                Button(q.frage) { wechseln(Sachweg(klasse: q.klasse, aufgabe: q.id)) }
                                    .accessibilityIdentifier("sach-geschichte-" + q.id)
                                Zielton(text: q.frage, fach: .mathematik, freigegeben: true) {}
                            }.buttonStyle(.borderless)
                        }
                    }
                }
            }
        }
        .navigationTitle("Textaufgaben")
        .navigationBarTitleDisplayMode(.inline)
        .privacySensitive()
        .accessibilityHidden(phase != .active)
        .overlay { if phase != .active { Color(uiColor: .systemBackground).ignoresSafeArea() } }
        .onChange(of: phase) { if phase != .active { ersetzen = nil } }
        .alert(ersetzen?.art == .vormerkungErsetzen ? "Vorgemerkten Rechenweg ersetzen?" : "Rechenweg im Entwurf ersetzen?",
               isPresented: Binding(get: { ersetzen != nil }, set: { if !$0 { ersetzen = nil } }),
               presenting: ersetzen) { neu in
            Button("Ersetzen") { zurückgeben(neu.weg, nach: neu.art) }
            Button("Abbrechen", role: .cancel) {}
        } message: { neu in
            if neu.art == .vormerkungErsetzen {
                Text("Der vorgemerkte Weg zum früheren Auftrag verschwindet. Deine Texte und deine Skizze bleiben erhalten.")
            } else {
                Text("Auftrag, Texte und Skizze bleiben erhalten. Der bisherige Rechenweg im Entwurf wird ersetzt.")
            }
        }
    }

    private func wechseln(_ next: Sachweg?) {
        guard phase == .active else { return }
        auswahl = next
        seite = UUID()
    }

    private func übernehmen(_ weg: Sachweg) {
        guard phase == .active else { return }
        let art = prüfen(weg)
        switch art {
        case .gesperrt: return
        case .direkt: zurückgeben(weg, nach: art)
        case .entwurfErsetzen, .vormerkungErsetzen: ersetzen = (weg, art)
        }
    }

    private func zurückgeben(_ weg: Sachweg, nach art: Übernahme) {
        guard phase == .active, merken(weg, art) else { return }
        zurück()
    }
}

@MainActor
private struct SachaufgabeView: View {
    let blatt: Hausblatt
    let wechseln: (Sachweg?) -> Void
    let übernehmen: (Sachweg) -> Void
    @State private var weg: Sachweg
    @State private var links = ""
    @State private var rechts = ""
    @State private var zahl = ""
    @State private var meldung: String?
    @State private var wechsel: Wechsel?
    @Environment(\.scenePhase) private var phase
    @FocusState private var tastatur: String?
    @AccessibilityFocusState private var fokus: Stelle?
    private enum Stelle: Hashable { case frage, hinweis, meldung }
    private enum Wechsel: String, Identifiable {
        case liste, neu, andere
        var id: String { rawValue }
    }

    init(blatt: Hausblatt, start: Sachweg, wechseln: @escaping (Sachweg?) -> Void,
         übernehmen: @escaping (Sachweg) -> Void) {
        self.blatt = blatt
        self.wechseln = wechseln
        self.übernehmen = übernehmen
        _weg = State(initialValue: start)
    }

    var body: some View {
        ScrollViewReader { scroll in
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    auftrag
                    schritte
                    if let meldung {
                        Label(meldung, systemImage: "questionmark.circle")
                            .accessibilityIdentifier("sach-meldung")
                            .accessibilityFocused($fokus, equals: .meldung)
                            .id(Stelle.meldung)
                    }
                    hilfen
                    abschluss
                }
                .font(.title3)
                .buttonStyle(.bordered)
                .controlSize(.large)
                .frame(maxWidth: 680, alignment: .leading)
                .padding(20)
                .frame(maxWidth: .infinity)
            }
            .scrollDismissesKeyboard(.interactively)
            .onChange(of: weg.schritt) {
                scroll.scrollTo(Stelle.frage, anchor: .top)
                fokus = .frage
            }
            .onChange(of: meldung) {
                if meldung != nil {
                    scroll.scrollTo(Stelle.meldung, anchor: .center)
                    fokus = .meldung
                }
            }
            .onChange(of: weg.tipps) {
                scroll.scrollTo(Stelle.hinweis, anchor: .center)
                fokus = .hinweis
            }
        }
        .onChange(of: phase) { if phase != .active { tastatur = nil } }
        .alert(item: $wechsel) { wahl in
            Alert(title: Text("Dieses Beispiel verlassen?"),
                  message: Text("Deine Eingaben auf dieser Seite gehen verloren. Dein Blatt bleibt unverändert."),
                  primaryButton: .default(Text("Weiter")) { umblättern(wahl) },
                  secondaryButton: .cancel(Text("Bleiben")))
        }
    }

    @ViewBuilder private var auftrag: some View {
        if let q = weg.geschichte {
            Text(q.frage).font(.title2.bold()).accessibilityAddTraits(.isHeader)
                .accessibilityIdentifier("sach-text")
            Zielton(text: q.frage, fach: .mathematik, freigegeben: true) {}
        } else {
            Text("Dein Auftrag").font(.title2.bold()).accessibilityAddTraits(.isHeader)
            if !blatt.auftrag.isEmpty { Text(blatt.auftrag) }
            if !blatt.weg.isEmpty { Text("Dein erster Weg").font(.headline); Text(blatt.weg) }
            if let daten = blatt.skizze, let bild = try? PKDrawing(data: daten) {
                Image(uiImage: bild.image(from: CGRect(x: 0, y: 0, width: 240, height: 220), scale: 2))
                    .resizable().scaledToFit().frame(maxWidth: 240)
                    .accessibilityLabel("Deine Skizze vom Blatt")
            }
            Text("Du bestimmst, was die Zahlen bedeuten. Ich prüfe nur deine Rechnung. Den Text und das Bild kann ich nicht beurteilen.")
                .font(.callout).accessibilityIdentifier("sach-grenze")
        }
        Divider()
    }

    @ViewBuilder private var schritte: some View {
        Text(titel).font(.title2.bold()).accessibilityAddTraits(.isHeader)
            .accessibilityFocused($fokus, equals: .frage).id(Stelle.frage)
        switch weg.schritt {
        case .anfang:
            ForEach(Sachweg.Beginn.allCases, id: \.self) { wert in
                Button(wert.text) { weg.anfangen(wert) }
                    .accessibilityIdentifier("sach-anfang-" + wert.rawValue)
            }
        case .modell:
            if let start = weg.beginn {
                Text(start.einstieg).accessibilityIdentifier("sach-einstieg")
                Zielton(text: start.einstieg, fach: .mathematik, freigegeben: true, kennung: "sach-einstieg-ton") {}
            }
            ForEach(Sachmodell.allCases, id: \.self) { m in
                Button { prüfen(weg.zuordnen(m)) } label: {
                    Label(m.titel, systemImage: m.symbol)
                }.accessibilityIdentifier("sach-modell-" + m.rawValue)
            }
        case .zahlen:
            if let m = weg.modell {
                Label(m.titel, systemImage: m.symbol).font(.headline)
                feld(m.zuerst, $links, "sach-links")
                feld(m.dann, $rechts, "sach-rechts")
                if weg.eigene {
                    Text("Wähle zwei ganze Anzahlen von 0 bis 9’999 in derselben Aufgabe. Beim Teilen darf kein Rest bleiben. Schreibe keine Telefonnummern.").font(.callout)
                }
                Button("Zuordnung prüfen") { prüfen(weg.einsetzen(links, rechts)) }
                    .accessibilityIdentifier("sach-zuordnung")
            }
        case .zeichen:
            if let m = weg.modell, let p = weg.paar {
                Text(m.gesucht)
                Text(p.erste + "  □  " + p.zweite + "  =  ?").font(.title.bold().monospacedDigit())
                    .accessibilityLabel(p.erste + " welches Rechenzeichen " + p.zweite)
                ForEach([Zahlenhilfe.Art.plus, .minus, .mal, .teilen], id: \.rawValue) { art in
                    Button(art.rawValue + "  " + name(art)) { prüfen(weg.wählen(art)) }
                        .accessibilityLabel(name(art)).accessibilityIdentifier("sach-zeichen-" + name(art))
                }
            }
        case .ergebnis, .fertig:
            rechnen
        }
    }

    private var titel: String {
        switch weg.schritt {
        case .anfang: "Was hast du schon versucht?"
        case .modell: "Was möchtest du herausfinden?"
        case .zahlen: "Welche Zahl gehört wohin?"
        case .zeichen: "Welches Zeichen passt hier?"
        case .ergebnis: "Rechne in deinem Tempo"
        case .fertig: "Die Rechnung stimmt"
        }
    }

    private func name(_ art: Zahlenhilfe.Art) -> String {
        switch art {
        case .plus: "Plus"
        case .minus: "Minus"
        case .mal: "Mal"
        case .teilen: "Geteilt"
        }
    }

    private func feld(_ titel: String, _ wert: Binding<String>, _ id: String) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(titel).font(.headline)
            TextField("Anzahl", text: wert)
                .textFieldStyle(.roundedBorder).keyboardType(.numbersAndPunctuation)
                .focused($tastatur, equals: id).autocorrectionDisabled()
                .accessibilityLabel(Text(titel)).accessibilityIdentifier(id)
                .onChange(of: wert.wrappedValue) { meldung = nil }
            WertblattTaste(art: .ganz, titel: titel, kennung: id + "-blatt", wert: wert) {
                tastatur = nil
            }
        }
    }

    @ViewBuilder private var rechnen: some View {
        if let h = weg.rechnung {
            Text(h.aufgabe).font(.title.bold().monospacedDigit())
                .accessibilityLabel(Text(Reisekarte.sprechtext(h.aufgabe, fach: .mathematik)))
            if !weg.fertig {
                feld(weg.modell?.gesucht ?? "Deine Zahl", $zahl, "sach-zahl")
                Button("Meine Zahl prüfen") { prüfen(weg.prüfen(zahl)) }
                    .accessibilityIdentifier("sach-pruefen")
                if !weg.aufgedeckt {
                    NavigationLink {
                        ZahlenhilfeView(start: h.aufgabe).onAppear { weg.weiterrechnen() }
                    } label: {
                        Label("In kleinen Schritten rechnen", systemImage: "list.number")
                    }.accessibilityIdentifier("sach-rechenhilfe")
                    Button("Lösung zum Vergleichen zeigen") { tastatur = nil; meldung = nil; weg.zeigen() }
                        .accessibilityIdentifier("sach-zeigen")
                }
            }
            if let text = weg.vergleich, let probe = weg.kontrollfrage {
                VStack(alignment: .leading, spacing: 10) {
                    Text(text).font(.headline.monospacedDigit())
                        .accessibilityLabel(Text(Reisekarte.sprechtext(text, fach: .mathematik)))
                        .accessibilityIdentifier("sach-vergleich")
                    if let q = weg.geschichte { Text("Antworte in einem Satz mit «" + q.einheit + "».") }
                    Text(probe)
                    Text("Gegenrechnung").font(.headline)
                    Text(h.kontrolle).accessibilityLabel(Text(Reisekarte.sprechtext(h.kontrolle, fach: .mathematik)))
                    Text(weg.hilfenAmSchluss).font(.callout).accessibilityIdentifier("sach-hilfen")
                    if let lesetext = weg.vergleichZumHören {
                        Zielton(text: lesetext, fach: .mathematik, freigegeben: true, kennung: "sach-vergleich-ton") {}
                    }
                }.padding(16).background(Color.teal.opacity(0.11), in: RoundedRectangle(cornerRadius: 16))
                if let neu = weg.andere {
                    Button("Andere Geschichte · \(neu.klasse). Klasse") { wechsel = .andere }
                        .accessibilityIdentifier("sach-andere")
                }
            }
        }
    }

    @ViewBuilder private var hilfen: some View {
        if !weg.fertig {
            if weg.tipps < weg.hilfen.count {
                Button("Einen Tipp holen") { tastatur = nil; weg.helfen() }
                    .accessibilityIdentifier("sach-tipp")
            }
            if weg.tipps > 0 {
                let text = weg.hilfen.prefix(weg.tipps).joined(separator: " ")
                Label(text, systemImage: "lightbulb")
                    .accessibilityFocused($fokus, equals: .hinweis).id(Stelle.hinweis)
                    .accessibilityIdentifier("sach-hinweis")
                Zielton(text: text, fach: .mathematik, freigegeben: true) {}
            }
            if let m = weg.modell {
                if weg.bild {
                    Sachbild(modell: m, paar: weg.paar)
                } else {
                    Button("Zeig es mir") { tastatur = nil; weg.darstellen() }
                        .accessibilityIdentifier("sach-bild")
                }
            }
        }
    }

    @ViewBuilder private var abschluss: some View {
        Divider()
        if weg.klasse == blatt.klasse && weg.beginn != nil && (blatt.hinweis == nil || blatt.hinweis == .leer) {
            Button {
                tastatur = nil
                übernehmen(weg)
            } label: {
                Label("Aufs Blatt übernehmen", systemImage: "bookmark")
            }.accessibilityIdentifier("sach-merken")
            Text("Bestätigte Schritte und geöffnete Hilfen kommen auf dein Blatt. Eingaben in noch offenen Feldern gehen verloren. Speichere danach auf dem Blatt.")
                .font(.callout)
        } else if weg.klasse != blatt.klasse {
            Text("Dieses Beispiel aus einer anderen Klasse bleibt nur hier. Dein Blatt gehört zur \(blatt.klasse). Klasse.").font(.callout)
        }
        if weg.beginn != nil {
            Button("Den Weg neu beginnen") { wechsel = .neu }
                .accessibilityIdentifier("sach-neu")
        }
        Button("Andere Aufgabe wählen") { wechsel = .liste }.accessibilityIdentifier("sach-liste")
        Text("Beim Zurückgehen bleibt nur erhalten, was du bereits aufs Blatt übernommen hast. Die Textaufgabe zählt nicht für den Lernstand.")
            .font(.callout).foregroundStyle(.secondary)
    }

    private func prüfen(_ befund: Sachweg.Befund) {
        tastatur = nil
        meldung = befund.meldung
    }

    private func umblättern(_ wahl: Wechsel) {
        guard phase == .active else { return }
        tastatur = nil
        switch wahl {
        case .liste: wechseln(nil)
        case .neu: wechseln(Sachweg(klasse: weg.klasse, aufgabe: weg.aufgabe))
        case .andere:
            if let neu = weg.andere { wechseln(Sachweg(klasse: neu.klasse, aufgabe: neu.id)) }
        }
    }
}

/// Kleine Mengen sind abzählbar. Grössere werden als benannte
/// Platzhalter dargestellt, ohne deren Fläche als Massstab auszugeben.
@MainActor
private struct Sachbild: View {
    let modell: Sachmodell
    let paar: Sachweg.Paar?

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(modell.idee).font(.headline)
            if let p = paar {
                switch modell {
                case .zusammen, .unterschied:
                    reihe(modell.zuerst, p.a, symbol: "circle.fill")
                    reihe(modell.dann, p.b, symbol: "square")
                case .weg, .fehlen:
                    reihe(modell.zuerst, p.a, symbol: "circle")
                    reihe(modell.dann, p.b, symbol: modell == .weg ? "xmark" : "circle.fill")
                case .gruppen:
                    reihe(modell.zuerst, p.a, symbol: "rectangle")
                    reihe(modell.dann, p.b, symbol: "circle.fill")
                case .verteilen, .packen:
                    reihe(modell.zuerst, p.a, symbol: "circle.fill")
                    reihe(modell.dann, p.b, symbol: modell == .verteilen ? "rectangle" : "circle")
                }
            } else {
                Label(modell.zuerst, systemImage: "circle")
                Label(modell.dann, systemImage: "square")
            }
            Label(modell.gesucht, systemImage: "questionmark.diamond")
        }.padding(14).background(Color.indigo.opacity(0.09), in: RoundedRectangle(cornerRadius: 16))
            .accessibilityElement(children: .contain)
            .accessibilityIdentifier("sach-skizze")
    }

    private func reihe(_ titel: String, _ n: Int, symbol: String) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(titel + " · " + Zahlenhilfe.schreiben(n))
            if (1...30).contains(n) {
                ForEach(0..<((n+9)/10), id: \.self) { reihe in
                    HStack(spacing: 3) {
                        ForEach(0..<min(10, n - reihe * 10), id: \.self) { i in
                            Image(systemName: symbol).font(.system(size: 13)).frame(width: 14, height: 16)
                                .padding(.leading, i == 5 ? 5 : 0)
                        }
                    }.accessibilityHidden(true)
                }
            } else if n > 30 {
                Text("\(n/10) Zehner und \(n%10) Einer").font(.callout)
            }
        }
    }
}
