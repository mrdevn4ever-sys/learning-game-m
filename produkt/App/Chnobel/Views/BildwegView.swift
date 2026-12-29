import SwiftUI
import TaskEngine

/// Die Wörter lassen sich ohne Eintrag erkunden. Die Bildrunde verwendet das
/// Profiljournal und denselben Schreibschutz wie die anderen Lernwege.
@MainActor
struct BildwegView: View {
    let heft: Lernreise
    let beschäftigt: Bool
    let verfügbar: Bool
    let speichern: (Lernreise.Aktion) -> Void
    @Environment(\.dismiss) private var schliessen
    @Environment(\.scenePhase) private var phase
    @Environment(\.dynamicTypeSize) private var grösse
    @Environment(\.horizontalSizeClass) private var breite
    @State private var gruppe: Int?
    @State private var artikel: Bildwort?
    @State private var aufhören = false
    @State private var ton = Vorleseauftrag()
    @State private var stimmen = [Reisefach: String]()
    @State private var bereit = false
    @State private var tonFehlt = false
    @State private var tonNachRevision: Int?
    @State private var nachSpeichern: Sprung?
    @State private var ziel = Sprung.oben
    @State private var wechsel = 0
    @State private var streifen: Satzstreifen?
    @AccessibilityFocusState private var fokus: Sprung?
    private enum Sprung: Hashable { case oben, hilfe, ergebnis, prüfen, fehler, legen, vergleich }

    private var ort: Bildheft.Ort { .init(heft.kanton, heft.stufe) }
    private var runde: Bildheft.Runde? { heft.bildheft.runde(ort) }
    private var sprachen: [Reisefach] { Bildwort.sprachen(ort.kanton, ort.klasse) }
    private var gesperrt: Bool { beschäftigt || !verfügbar || phase != .active }
    private var titel: String {
        if let runde { return runde.spiel.titel }
        if let artikel { return artikel.wort }
        if let gruppe { return Bildwort.gruppen[gruppe] }
        return "Bilder entdecken"
    }

    var body: some View {
        NavigationStack {
            ScrollViewReader { scroll in
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        Text(titel).font(.title.bold()).accessibilityAddTraits(.isHeader)
                            .accessibilityFocused($fokus, equals: .oben).id(Sprung.oben)
                        if !verfügbar {
                            Text("Speichern hat nicht geklappt. Schliesse das Blatt und öffne die Lernreise erneut.")
                                .accessibilityFocused($fokus, equals: .fehler).id(Sprung.fehler)
                                .accessibilityIdentifier("bildweg-fehler")
                        } else if let runde {
                            rundeninhalt(runde)
                        } else if let artikel {
                            wörterbuch(artikel)
                        } else if let gruppe {
                            thema(gruppe)
                        } else {
                            gruppen
                        }
                    }
                    .disabled(gesperrt)
                    .fontDesign(.rounded)
                    .frame(maxWidth: 720, alignment: .leading).padding(18)
                    .frame(maxWidth: .infinity)
                }
                .onAppear {
                    // Auch der erste Aufbau nach einer Pause braucht ein Leseziel.
                    guard verfügbar, let r = runde, !r.fertig else { return }
                    if r.abgabe != nil { springe(.ergebnis) }
                    else if r.hilfe { springe(.hilfe) }
                }
                .onChange(of: wechsel) {
                    // Ein langer Tipp muss auch bei sehr grosser Schrift
                    // von Anfang an lesbar sein. Die Mitte kann unterhalb liegen.
                    scroll.scrollTo(ziel, anchor: ziel == .prüfen ? .center : .top)
                    fokus = ziel
                }
            }
            .background(Color(uiColor: .systemGroupedBackground))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { navigation }
        }
        .interactiveDismissDisabled(beschäftigt)
        .privacySensitive()
        .opacity(phase == .active ? 1 : 0)
        .accessibilityHidden(phase != .active)
        .onChange(of: phase) { if phase != .active { stoppen() } }
        .onDisappear { stoppen() }
        .onChange(of: verfügbar) { if !verfügbar { stoppen(); springe(.fehler) } }
        .onChange(of: heft.bildheft.revision) { _, neu in gespeichert(neu) }
        .task {
            for fach in sprachen {
                let stimme = await ton.stimme(für: fach.sprachstimmen)
                guard !Task.isCancelled else { return }
                stimmen[fach] = stimme
            }
            bereit = true
        }
        .confirmationDialog("Diese Runde abschliessen?", isPresented: $aufhören, titleVisibility: .visible) {
            Button("Runde abschliessen") { senden(.schliessen) }
            Button("Weiterspielen", role: .cancel) {}
        } message: {
            Text("Bestätigte Antworten bleiben im Reisebuch. Offene Aufgaben werden nicht gewertet.")
        }
    }

    @ToolbarContentBuilder private var navigation: some ToolbarContent {
        ToolbarItem(placement: .cancellationAction) {
            Button {
                stoppen()
                schliessen()
            } label: {
                Label(runde == nil || !verfügbar ? "Schliessen" : "Pause",
                      systemImage: runde == nil || !verfügbar ? "xmark.circle" : "pause.circle.fill")
            }.disabled(beschäftigt).accessibilityIdentifier("bildweg-schliessen")
        }
        if !stimmen.isEmpty {
            ToolbarItem(placement: .topBarTrailing) {
                Button { stoppen() } label: {
                    Label("Ton stoppen", systemImage: "stop.circle.fill")
                }.accessibilityIdentifier("bildweg-ton-stopp")
            }
        }
        if runde == nil && gruppe != nil {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    stoppen()
                    if artikel != nil { artikel = nil } else { gruppe = nil }
                    springe(.oben)
                } label: {
                    Label("Zurück", systemImage: "chevron.backward")
                }.accessibilityIdentifier("bildweg-zurueck")
            }
        }
    }

    private func springe(_ ort: Sprung) {
        ziel = ort
        wechsel += 1
    }

    private func stoppen() {
        tonNachRevision = nil
        tonFehlt = false
        ton.stoppe()
    }

    private func senden(_ zug: Bildheft.Zug) {
        guard !gesperrt else { return }
        stoppen()
        switch zug {
        case .vorlesen:
            nachSpeichern = nil
            tonNachRevision = heft.bildheft.revision + 1
        case .hilfe: nachSpeichern = .hilfe
        case .wählen: nachSpeichern = .prüfen
        case .prüfen: nachSpeichern = .ergebnis
        default: nachSpeichern = .oben
        }
        speichern(.bildwegV1(heft.kanton, heft.stufe, heft.bildheft.revision, zug))
    }

    private func gespeichert(_ revision: Int) {
        if tonNachRevision == revision {
            tonNachRevision = nil
            if let runde, runde.vorlesen, let k = runde.karte, runde.abgabe == nil {
                sprich(k.sprechtext, k.spiel.sprache)
            }
            return
        }
        streifen = nil
        springe(nachSpeichern ?? .oben)
        nachSpeichern = nil
    }

    private func sprich(_ text: String, _ sprache: Reisefach) {
        guard phase == .active, let stimme = stimmen[sprache] else { return }
        tonFehlt = false
        ton.sprich(text, stimmenID: stimme) { tonFehlt = true }
    }

    @ViewBuilder private func hörbar(_ text: String, fach: Reisefach, id: String, titel: String,
                                     anfordern: Bool = false) -> some View {
        if stimmen[fach] != nil {
            Button {
                if anfordern { senden(.vorlesen) } else { sprich(text, fach) }
            } label: {
                Label(titel, systemImage: "speaker.wave.2.fill").frame(minHeight: 44)
            }.accessibilityLabel(Text(titel + " · " + fach.titel))
                .accessibilityIdentifier("bildweg-ton-" + id)
        } else if bereit {
            Label("Kein Ton für " + fach.titel + ". Du kannst die Bilder anschauen.",
                  systemImage: "speaker.slash").font(.callout)
        }
    }

    @ViewBuilder private var tonsteuerung: some View {
        if tonFehlt { Tonhinweis() }
    }

    private var spalten: [GridItem] {
        [GridItem(.adaptive(minimum: grösse.isAccessibilitySize ? 230 : 142), spacing: 12)]
    }

    private var gruppen: some View {
        VStack(alignment: .leading, spacing: 14) {
            Label("Tippe auf ein Bild.", systemImage: "hand.tap.fill").font(.headline)
            LazyVGrid(columns: spalten, spacing: 12) {
                ForEach(Bildwort.gruppen.indices, id: \.self) { i in
                    if let wort = Bildwort.alle.first(where: { $0.gruppe == i }) {
                        bildtaste(wort, titel: Bildwort.gruppen[i], id: "gruppe-\(i)") {
                            gruppe = i
                            springe(.oben)
                        }
                    }
                }
            }
            Text("Du kannst Bilder und Wörter anschauen oder sechs Bilder in einer Runde ausprobieren.")
                .font(.callout)
        }
    }

    private func bildtaste(_ wort: Bildwort, titel: String, id: String, aktion: @escaping () -> Void) -> some View {
        Button { stoppen(); aktion() } label: {
            VStack(spacing: 8) {
                Bildmotiv(id: wort.id, seite: 112)
                Text(titel).font(.headline).multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }.padding(10).frame(maxWidth: .infinity, minHeight: 142)
                .background(.background, in: RoundedRectangle(cornerRadius: 18))
                .contentShape(Rectangle())
        }.buttonStyle(.plain).accessibilityLabel(Text(titel)).accessibilityIdentifier("bildweg-" + id)
    }

    private func thema(_ gruppe: Int) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            LazyVGrid(columns: spalten, spacing: 12) {
                ForEach(Bildwort.alle.filter { $0.gruppe == gruppe }) { bild in
                    bildtaste(bild, titel: bild.wort, id: "wort-" + bild.id) {
                        artikel = bild
                        springe(.oben)
                    }
                }
            }
            Label("Mit Bildern spielen", systemImage: "play.circle.fill")
                .font(.title2.bold()).accessibilityAddTraits(.isHeader)
            spielknopf(gruppe, .paar, "square.on.square", "paar")
            spielknopf(gruppe, .menge, "circle.grid.2x2.fill", "menge")
            spielknopf(gruppe, .reihe, "ellipsis.rectangle", "reihe")
            spielknopf(gruppe, .rätsel, "questionmark.circle", "raetsel")
            ForEach(sprachen, id: \.self) { fach in
                spielknopf(gruppe, .wort(fach), "text.bubble", "wort-" + fach.rawValue)
            }
            ForEach(sprachen, id: \.self) { fach in
                spielknopf(gruppe, .satz(fach), "text.quote", "satz-" + fach.rawValue)
            }
            Text("Bei Pause bleiben Auswahl und Hilfe auf dem iPad. Eine Antwort zählt erst nach dem Häkchen. Die freiwillige Satzübung wird geschlossen.")
                .font(.callout)
        }
    }

    private func spielknopf(_ gruppe: Int, _ spiel: Bildheft.Spiel, _ symbol: String, _ id: String) -> some View {
        Button {
            senden(.starten(gruppe, spiel))
        } label: {
            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 10) {
                    Label(spiel.titel, systemImage: symbol).font(.headline)
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer()
                    Image(systemName: "play.fill")
                }.frame(minHeight: 44)
                if spiel == .paar || spiel == .menge || spiel == .reihe {
                    Bildbeispiel(spiel: spiel, gruppe: gruppe)
                }
            }
        }.buttonStyle(.bordered).accessibilityIdentifier("bildweg-start-" + id)
    }

    private func wörterbuch(_ bild: Bildwort) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            Bildmotiv(id: bild.id, seite: 220).frame(maxWidth: .infinity)
                .accessibilityHidden(true)
            Text(bild.merkmal).font(.title3)
            ForEach(sprachen, id: \.self) { fach in
                wortkarte(bild, fach)
            }
            tonsteuerung
            if let gruppe {
                spielknopf(gruppe, .paar, "square.on.square", "paar")
            }
        }
    }

    private func wortkarte(_ bild: Bildwort, _ fach: Reisefach) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(fach.titel).font(.subheadline.bold())
            Text(bild.name(fach)).font(.title2.bold())
                .environment(\.locale, fach.sprachort)
                .accessibilityIdentifier("bildweg-name-" + fach.rawValue)
            if fach == .deutsch && !bild.mehrzahl.isEmpty {
                Text("Mehrzahl · " + bild.mehrzahl)
            }
            hörbar(bild.name(fach), fach: fach, id: "wort-" + fach.rawValue, titel: "Wort hören")
            Text(bild.beispiel(fach)).font(.title3).fixedSize(horizontal: false, vertical: true)
                .environment(\.locale, fach.sprachort)
                .accessibilityIdentifier("bildweg-satz-" + fach.rawValue)
            hörbar(bild.beispiel(fach), fach: fach, id: "satz-" + fach.rawValue, titel: "Satz hören")
        }.padding(16).frame(maxWidth: .infinity, alignment: .leading)
            .background(.background, in: RoundedRectangle(cornerRadius: 18))
    }

    @ViewBuilder private func rundeninhalt(_ r: Bildheft.Runde) -> some View {
        if r.fertig {
            ende(r)
        } else if let k = r.karte {
            Text(r.zweiterDurchgang ? "Noch einmal · Bild \(r.position - 5) von \(r.umfang - 6)"
                 : "Bild \(r.position + 1) von 6")
                .font(.headline).accessibilityIdentifier("bildweg-nummer")
            if let e = r.abgabe {
                auflösung(e)
            } else {
                auftrag(r, k)
            }
            tonsteuerung
            Divider()
            Button {
                stoppen()
                aufhören = true
            } label: {
                Label("Runde beenden", systemImage: "stop.fill").frame(minHeight: 44)
            }.accessibilityIdentifier("bildweg-abbrechen")
        }
    }

    @ViewBuilder private func auftrag(_ r: Bildheft.Runde, _ k: Bildheft.Karte) -> some View {
        Text(k.spiel.auftrag).font(.title3.bold()).fixedSize(horizontal: false, vertical: true)
            .accessibilityIdentifier("bildweg-auftrag")
        if case .wort = k.spiel {
            hörbar(k.spiel.auftrag, fach: .deutsch, id: "anleitung", titel: "Auftrag hören")
        } else if case .satz = k.spiel {
            hörbar(k.spiel.auftrag, fach: .deutsch, id: "anleitung", titel: "Auftrag hören")
        }
        if r.position == 0 || r.hilfe {
            Bildbeispiel(spiel: r.spiel, gruppe: r.gruppe)
        }
        // Der Tipp ersetzt seinen Auslöser unmittelbar beim Auftrag.
        // Erst die gespeicherte Hilfe ändert die Karte und den Fokus.
        if r.hilfe {
            Label(k.tipp, systemImage: "lightbulb.fill")
                .font(.headline).fixedSize(horizontal: false, vertical: true)
                .padding(12).frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.teal.opacity(0.12), in: RoundedRectangle(cornerRadius: 14))
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(Text(k.tipp))
                .accessibilityFocused($fokus, equals: .hilfe).id(Sprung.hilfe)
                .accessibilityIdentifier("bildweg-hinweis")
            hörbar(k.tipp, fach: .deutsch, id: "hinweis", titel: "Tipp hören")
        } else {
            Button { senden(.hilfe) } label: {
                Label("Zeig es mir", systemImage: "lightbulb.fill")
                    .frame(maxWidth: .infinity, minHeight: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.bordered)
            .accessibilityHint("Zeigt einen Tipp direkt bei der Aufgabe.")
            .accessibilityIdentifier("bildweg-hilfe")
        }
        vorlage(k, hilfe: r.hilfe).id("vorlage-\(r.nummer)-\(r.position)")
        hörbar(k.sprechtext, fach: k.spiel.sprache, id: "auftrag",
                titel: k.bildsatz != nil ? "Satz hören" : (k.spiel.sprache == .deutsch && k.spiel != .wort(.deutsch) ? "Auftrag hören" : "Wort hören"),
                anfordern: !r.vorlesen)
        optionen(r, k)
        Button { senden(.prüfen) } label: {
            Label("Meine Wahl prüfen", systemImage: "checkmark.circle.fill").font(.headline)
                .frame(maxWidth: .infinity, minHeight: 48)
        }
        .buttonStyle(.borderedProminent).disabled(r.wahl == nil)
        .accessibilityFocused($fokus, equals: .prüfen).id(Sprung.prüfen)
        .keyboardShortcut(.defaultAction).accessibilityIdentifier("bildweg-pruefen")
        Button { senden(.auslassen) } label: {
            Label("Ohne Antwort weiter", systemImage: "forward.end.fill").frame(minHeight: 44)
        }.accessibilityIdentifier("bildweg-auslassen")
    }

    @ViewBuilder private func vorlage(_ k: Bildheft.Karte, hilfe: Bool) -> some View {
        switch k.spiel {
        case .paar:
            VStack {
                Bildmotiv(id: k.motiv.id, seite: hilfe ? 214 : 136)
                Image(systemName: "arrow.down").font(.title2)
            }.frame(maxWidth: .infinity)
                .accessibilityElement(children: .ignore).accessibilityLabel(Text(k.vorlage))
                .accessibilityIdentifier("bildweg-vorlage")
        case .menge:
            Punkterahmen(anzahl: k.punkte, zählen: hilfe)
        case .reihe:
            Bildreihe(karte: k, gruppiert: hilfe)
                .accessibilityIdentifier("bildweg-muster")
        case .wort(let fach):
            Text(k.vorlage).font(.largeTitle.bold()).fixedSize(horizontal: false, vertical: true)
                .environment(\.locale, fach.sprachort).accessibilityIdentifier("bildweg-lesewort")
        case .satz(let fach):
            Text(k.vorlage).font(.title2.bold()).fixedSize(horizontal: false, vertical: true)
                .environment(\.locale, fach.sprachort).accessibilityIdentifier("bildweg-bildsatz")
        case .rätsel:
            Text(k.vorlage).font(.title2).fixedSize(horizontal: false, vertical: true)
                .accessibilityIdentifier("bildweg-raetsel")
        }
    }

    private func optionen(_ r: Bildheft.Runde, _ k: Bildheft.Karte) -> some View {
        // Alle drei Tasten bleiben auch ausserhalb des sichtbaren
        // Abschnitts für die Tastatur erreichbar.
        let layout = breite == .compact || grösse >= .xxLarge
            ? AnyLayout(VStackLayout(spacing: 12))
            : AnyLayout(HStackLayout(alignment: .top, spacing: 12))
        return layout {
            ForEach(k.auswahl.indices, id: \.self) { i in
                bildwahl(k, i, gewählt: r.wahl == i, hilfe: r.hilfe)
            }
        }
    }

    private func bildwahl(_ k: Bildheft.Karte, _ i: Int, gewählt: Bool, hilfe: Bool) -> some View {
        let option = k.auswahl[i]
        let label: String
        switch k.spiel {
        case .wort, .satz: label = option.bild.merkmal
        default: label = option.beschreibung
        }
        return Button { senden(.wählen(i)) } label: {
            VStack(spacing: 6) {
                Text("Taste \(i + 1)").font(.caption.bold())
                    .fixedSize(horizontal: false, vertical: true)
                Bildmenge(option: option, rahmen: hilfe && k.spiel == .menge)
                    .frame(maxWidth: .infinity, minHeight: 145)
                Image(systemName: gewählt ? "checkmark.circle.fill" : "circle")
                    .font(.title2)
            }
            .padding(10).frame(maxWidth: .infinity)
            .background(.background, in: RoundedRectangle(cornerRadius: 18))
            .overlay {
                if gewählt {
                    RoundedRectangle(cornerRadius: 18).strokeBorder(Color.indigo, lineWidth: 4)
                }
            }.contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .keyboardShortcut(KeyEquivalent(Character(String(i + 1))), modifiers: [])
        .accessibilityLabel(Text(label))
        .accessibilityHint(Text("Mit Taste \(i + 1) wählen. Danach die Wahl prüfen."))
        .accessibilityAddTraits(gewählt ? .isSelected : [])
        .accessibilityIdentifier("bildweg-wahl-\(i)")
    }

    @ViewBuilder private func auflösung(_ eintrag: Bildheft.Eintrag) -> some View {
        let k = eintrag.karte
        let richtig = k.auswahl[k.richtig]
        let gewählt = k.auswahl[eintrag.wahl]
        Label(eintrag.passt ? "Das passt!" : "Schau auf den Unterschied.",
              systemImage: eintrag.passt ? "checkmark.circle.fill" : "magnifyingglass")
            .font(.title2.bold()).accessibilityFocused($fokus, equals: .ergebnis)
            .id(Sprung.ergebnis).accessibilityIdentifier("bildweg-ergebnis")
        if k.spiel == .reihe {
            Bildreihe(karte: k, gruppiert: true)
        } else if k.spiel == .menge {
            mengenvergleich(eintrag, bild: gewählt.bild)
        } else if case .wort(let fach) = k.spiel {
            Text(k.vorlage).font(.title.bold()).fixedSize(horizontal: false, vertical: true)
                .environment(\.locale, fach.sprachort)
                .accessibilityIdentifier("bildweg-wort-auftrag")
            hörbar(k.vorlage, fach: fach, id: "wort-auftrag", titel: "Gesuchtes Wort hören")
        } else if k.spiel == .rätsel {
            Text(k.vorlage).font(.headline)
        }
        if !eintrag.passt {
            vergleich(gewählt, titel: "Deine Wahl", symbol: "hand.tap.fill", rahmen: k.spiel == .menge)
            if case .wort(let fach) = k.spiel, fach != .deutsch {
                Text(gewählt.bild.name(fach)).font(.title3.bold())
                    .environment(\.locale, fach.sprachort)
                    .accessibilityIdentifier("bildweg-wort-gewaehlt")
                hörbar(gewählt.bild.name(fach), fach: fach, id: "wort-gewaehlt", titel: "Wort zu deiner Wahl hören")
            }
        }
        vergleich(richtig, titel: "Das passt dazu", symbol: "checkmark.circle.fill", rahmen: k.spiel == .menge)
        if streifen == nil {
            if let satz = k.bildsatz {
                Text(satz.text).font(.title3.bold()).fixedSize(horizontal: false, vertical: true)
                    .environment(\.locale, k.spiel.sprache.sprachort)
                hörbar(satz.text, fach: k.spiel.sprache, id: "vergleich", titel: "Satz noch einmal hören")
            }
            Text(eintrag.erklärung).fixedSize(horizontal: false, vertical: true)
                .accessibilityIdentifier("bildweg-grund")
            hörbar(eintrag.erklärung, fach: .deutsch, id: "grund", titel: "Erklärung hören")
        }
        if let satz = k.bildsatz {
            streifenaufgabe(satz, k.spiel.sprache)
        }
        if eintrag.hilfe { Label("Hilfe geöffnet", systemImage: "lightbulb.fill").font(.callout) }
        Button { senden(.weiter) } label: {
            Label("Weiter", systemImage: "arrow.right.circle.fill")
                .font(.headline).frame(maxWidth: .infinity, minHeight: 48)
        }.buttonStyle(.borderedProminent).accessibilityIdentifier("bildweg-weiter")
        wortkarte(richtig.bild, k.spiel.sprache)
    }

    private func legen(_ schritt: Satzstreifen.Schritt) {
        guard !gesperrt, var r = streifen, r.tun(schritt) else { return }
        stoppen()
        streifen = r
        switch schritt {
        case .prüfen: springe(.vergleich)
        case .erneut, .vorlage: springe(.legen)
        case .anfügen, .zurück: break
        }
    }

    @ViewBuilder private func streifenaufgabe(_ satz: Bildsatz, _ fach: Reisefach) -> some View {
        if let r = streifen, r.satz == satz {
            VStack(alignment: .leading, spacing: 14) {
                let auftrag = "Baue genau diesen Satz nach. Tippe die drei Teile der Reihe nach an. Hier kannst du üben, ohne etwas zu speichern."
                Text(auftrag).font(.headline).fixedSize(horizontal: false, vertical: true)
                    .accessibilityFocused($fokus, equals: .legen).id(Sprung.legen)
                    .accessibilityIdentifier("streifen-auftrag")
                hörbar(auftrag, fach: .deutsch, id: "streifen-start", titel: "Auftrag hören")
                if let text = r.lesetext {
                    Text(text).font(.title3.bold()).environment(\.locale, fach.sprachort)
                        .accessibilityIdentifier("streifen-vorlage")
                }
                hörbar(satz.text, fach: fach, id: "streifen", titel: "Vorlage hören")
                if !r.fertig {
                    Button(r.offen ? "Vorlage zudecken" : "Vorlage zeigen") { legen(.vorlage) }
                        .frame(minHeight: 44).accessibilityIdentifier("streifen-zeigen")
                    ForEach(r.auswahl.indices, id: \.self) { i in
                        HStack(spacing: 10) {
                            Button { legen(.anfügen(i)) } label: {
                                HStack {
                                    if let platz = r.gelegt.firstIndex(of: i) {
                                        Text("\(platz + 1).").font(.headline)
                                    }
                                    Text(r.auswahl[i]).font(.title3)
                                        .environment(\.locale, fach.sprachort)
                                        .fixedSize(horizontal: false, vertical: true)
                                }.frame(maxWidth: .infinity, minHeight: 48, alignment: .leading)
                            }
                            .buttonStyle(.bordered).disabled(r.gelegt.contains(i))
                            .accessibilityIdentifier("streifen-teil-\(i)")
                            if stimmen[fach] != nil {
                                Button { sprich(r.auswahl[i], fach) } label: {
                                    Image(systemName: "speaker.wave.2").frame(width: 48, height: 48)
                                }
                                .accessibilityLabel("Auswahl \(i + 1) hören")
                                .accessibilityValue(r.gelegt.firstIndex(of: i).map { "An Stelle \($0 + 1)" } ?? "Noch frei")
                                .accessibilityIdentifier("streifen-hoeren-\(i)")
                            }
                        }
                    }
                }
                if !r.gelegt.isEmpty {
                    Text(r.entwurf).font(.title3.bold()).fixedSize(horizontal: false, vertical: true)
                        .environment(\.locale, fach.sprachort).accessibilityIdentifier("streifen-satz")
                    hörbar(r.entwurf, fach: fach, id: "entwurf", titel: "Meine Reihenfolge hören")
                }
                if let meldung = r.meldung {
                    Text(meldung).fixedSize(horizontal: false, vertical: true)
                        .accessibilityFocused($fokus, equals: .vergleich).id(Sprung.vergleich)
                        .accessibilityIdentifier("streifen-vergleich")
                    hörbar(meldung, fach: .deutsch, id: "streifen-vergleich", titel: "Rückmeldung hören")
                    if r.offen && r.versuche > 1 && !r.fertig {
                        ForEach(satz.teile.indices, id: \.self) { i in
                            Text("\(i + 1). " + satz.teile[i]).environment(\.locale, fach.sprachort)
                        }
                    }
                }
                if r.fertig {
                    Button("Neu mischen") { legen(.erneut) }
                        .frame(minHeight: 44).accessibilityIdentifier("streifen-erneut")
                } else {
                    Button { legen(.zurück) } label: {
                        Label("Letzten Teil zurücknehmen", systemImage: "arrow.uturn.backward").frame(minHeight: 44)
                    }.disabled(r.gelegt.isEmpty).accessibilityIdentifier("streifen-zurueck")
                    Button("Mit der Vorlage vergleichen") { legen(.prüfen) }
                        .frame(minHeight: 44).buttonStyle(.borderedProminent)
                        .disabled(r.gelegt.count != 3 || r.meldung != nil)
                        .accessibilityIdentifier("streifen-pruefen")
                }
                Button("Satzübung schliessen") {
                    stoppen()
                    streifen = nil
                    springe(.ergebnis)
                }.frame(minHeight: 44).accessibilityIdentifier("streifen-schliessen")
            }
            .padding(14).frame(maxWidth: .infinity, alignment: .leading)
            .background(.background, in: RoundedRectangle(cornerRadius: 18))
        } else {
            Button {
                stoppen()
                streifen = Satzstreifen(satz)
                springe(.legen)
            } label: {
                Label("Satz nachbauen", systemImage: "text.badge.plus").frame(minHeight: 44)
            }.buttonStyle(.bordered).accessibilityIdentifier("streifen-start")
        }
    }

    private func mengenvergleich(_ eintrag: Bildheft.Eintrag, bild: Bildwort) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Was gehört zusammen?").font(.headline).accessibilityAddTraits(.isHeader)
            Text("Links siehst du die Punkte. Rechts siehst du die Bilder deiner Wahl.")
                .fixedSize(horizontal: false, vertical: true)
            ForEach(Array(eintrag.paare.enumerated()), id: \.offset) { i, paar in
                HStack(spacing: 10) {
                    ZStack {
                        if paar == .bildAllein {
                            Circle().strokeBorder(style: StrokeStyle(lineWidth: 2, dash: [4, 4]))
                                .foregroundStyle(.secondary)
                        } else {
                            Circle().fill(.indigo)
                        }
                    }.frame(width: 23, height: 23)
                    Image(systemName: paar == .zusammen ? "arrow.left.and.right" : "questionmark")
                        .frame(width: 28)
                    if paar == .punktAllein {
                        RoundedRectangle(cornerRadius: 8)
                            .strokeBorder(style: StrokeStyle(lineWidth: 2, dash: [4, 4]))
                            .foregroundStyle(.secondary).frame(width: 46, height: 46)
                    } else {
                        Bildmotiv(id: bild.id, seite: 46).frame(width: 46, height: 46)
                    }
                    Text(paar.beschreibung).fixedSize(horizontal: false, vertical: true)
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(Text("Reihe \(i + 1). " + paar.beschreibung))
                .accessibilityIdentifier("bildweg-paar-\(i)")
            }
        }
        .padding(14).frame(maxWidth: .infinity, alignment: .leading)
        .background(.background, in: RoundedRectangle(cornerRadius: 16))
    }

    private func vergleich(_ option: Bildheft.Wahl, titel: String, symbol: String, rahmen: Bool) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Label(titel, systemImage: symbol).font(.headline)
            Bildmenge(option: option, rahmen: rahmen)
            Text(option.beschreibung)
        }
        .accessibilityElement(children: .combine)
        .padding(12).frame(maxWidth: .infinity, alignment: .leading)
        .background(.background, in: RoundedRectangle(cornerRadius: 16))
    }

    @ViewBuilder private func ende(_ r: Bildheft.Runde) -> some View {
        Label("Geschafft · Runde zu Ende", systemImage: "flag.checkered")
            .font(.title2.bold()).accessibilityIdentifier("bildweg-ende")
        Text("Bestätigt · \(r.antworten.count)   Ohne Antwort · \(r.ausgelassen)")
            .accessibilityIdentifier("bildweg-bilanz")
        Button {
            gruppe = r.gruppe
            artikel = nil
            senden(.schliessen)
        } label: {
            Label("Zu den Bildern", systemImage: "square.grid.2x2").frame(minHeight: 44)
        }.buttonStyle(.borderedProminent).accessibilityIdentifier("bildweg-fertig")
        ForEach(Array(r.antworten.enumerated()), id: \.offset) { _, e in
            let w = e.karte.auswahl[e.karte.richtig]
            HStack(alignment: .center, spacing: 12) {
                Bildmotiv(id: w.bild.id, seite: 62).frame(width: 62, height: 62)
                VStack(alignment: .leading, spacing: 4) {
                    Text(e.karte.spiel == .menge ? w.beschreibung : w.bild.name(e.karte.spiel.sprache))
                    Label(e.passt ? "Wahl passt" : "Noch einmal anschauen",
                          systemImage: e.passt ? "checkmark.circle" : "magnifyingglass").font(.callout)
                    if e.karte.wiederholt { Text("Zweiter Durchgang").font(.callout) }
                }
            }
        }
    }
}

@MainActor
struct Bildbericht: View {
    let heft: Bildheft
    var body: some View {
        if !heft.einträge.isEmpty {
            DisclosureGroup("Bilder entdecken · \(heft.einträge.count) bestätigte Wahlen") {
                Text("Die letzten 20 Wahlen. Bildvergleich, Menge, Muster und Sprache bleiben getrennt. Andere Hilfen sind unbekannt.")
                ForEach(Array(heft.einträge.suffix(20).reversed().enumerated()), id: \.offset) { _, e in
                    if e.zeit > 0 { Text(Date(timeIntervalSince1970: TimeInterval(e.zeit)).formatted()) }
                    Text(e.bericht)
                }
            }
        }
    }
}
