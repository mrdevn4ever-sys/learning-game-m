import AVFoundation
import Combine
import SwiftUI
import TaskEngine

@MainActor
struct StationenView: View {
    let fach: Reisefach
    let heft: Lernreise
    let beschäftigt: Bool
    let verfügbar: Bool
    var startcode: String? = nil
    var wiederholpunkt: Wiederblick.Punkt? = nil
    @State private var umstieg: Stationsjournal.Kennung?
    var startkennung: Stationsjournal.Kennung? = nil
    var startpaar: Paarjournal.Kennung? = nil
    var paarNachPause: String? = nil
    @State private var paarcode: String?
    @State private var paare = false
    @State private var forscherliste = false
    private struct Nachrichtenziel: Hashable {
        let serie: String
        let kanton: Reisekanton
        let klasse: Int
    }
    @State private var übung: Denkangebot?
    @State private var abstecher: Stationsplus?
    @State private var zahlenauswahl: Zahlenauftrag?
    @State private var lesen: Stationsjournal.Kennung?
    let senden: (Lernreise.Aktion) -> Void
    @State private var seite: Stationsjournal.Kennung?
    @State private var vorgemerkt: Stationsjournal.Kennung?
    private var neuerAbruf: Stationsjournal.Kennung? {
        guard let nr = vorgemerkt, journal.istAktuell(nr),
              let b = journal.letzter(nr.kanton, nr.code),
              b.arbeitsblatt?.weg.abruf == .nachPause else { return nil }
        return nr
    }
    @State private var ungesichert = false
    @State private var schreibtHeft = false
    private var unsichererStand: Bool { !verfügbar && (seite != nil || paarcode != nil) }
    @State private var ziel: Ausgang?
    private enum Ausgang: Identifiable {
        case schliessen, liste, neu(Lernstation)
        case eigenweg(Stationsjournal.Kennung, Stationsjournal.Abruf)
        var id: String {
            switch self {
            case .schliessen: "schliessen"
            case .liste: "liste"
            case .neu(let s): s.code
            case .eigenweg(let nr, let art): "eigenweg-\(nr.code)-\(nr.nummer)-\(art.rawValue)"
            }
        }
    }
    @State private var themen: [Lernstation]?
    @State private var suche = ""
    @FocusState private var sucht: Bool
    @State private var bereich = ""
    @Environment(\.dismiss) private var schliessen
    @Environment(\.scenePhase) private var phase

    private var journal: Stationsjournal { heft.stationen }
    private var hatPaare: Bool { fach == .mathematik || fach == .deutsch }
    private var paarjournal: Paarjournal { fach == .deutsch ? heft.deutschjournal : heft.mathejournal }
    private var paartitel: String { fach == .deutsch ? "Deutsch vertiefen" : "Mathe vertiefen" }
    private var paarID: String { fach == .deutsch ? "deutschpaar-" : "mathepaar-" }
    private var kanton: Reisekanton { heft.kanton }

    var body: some View {
        NavigationStack {
            Group {
                // Dieselbe Ansicht behält den Entwurf, auch wenn die
                // Lernreise einen Schritt nicht speichern konnte.
                if let seite {
                    detail(seite)
                } else if !verfügbar && paarcode == nil {
                    ContentUnavailableView("Schritt nicht bestätigt", systemImage: "exclamationmark.triangle",
                        description: Text("Schliesse die Stationen und lade dein Heft erneut."))
                } else if let themen {
                    if hatPaare, let c = paarcode,
                       let s = themen.first(where: { $0.code == c }),
                       let aufgaben = s.aufgabenpaar {
                        AufgabenpaarView(s: s, inhalt: aufgaben, journal: paarjournal, k: kanton,
                                         verfügbar: verfügbar, senden: senden).id(c)
                    } else if themen.isEmpty {
                        Text("Die Lernstationen konnten nicht geladen werden. Die übrigen Aufgaben bleiben verfügbar.")
                    } else {
                        TimelineView(.periodic(from: .now, by: 60)) { zeit in
                            übersicht(themen, Int64(zeit.date.timeIntervalSince1970))
                        }
                    }
                } else { ProgressView("Lernstationen ordnen …") }
            }
            .navigationTitle(fach == .mathematik ? "Mathe entdecken" : fach.titel + " entdecken")
            .navigationBarTitleDisplayMode(.inline)
            // Der Eintrag wird ausserhalb der periodisch erneuerten Liste
            // am jeweils bestätigten Sprachjournal geprüft.
            .navigationDestination(for: Nachrichtenziel.self) { ziel in
                if ziel.kanton == kanton, ziel.klasse == heft.stufe,
                   let serie = Sprachmittlung.angebot(fach, klasse: heft.stufe, kanton: kanton),
                   serie.id == ziel.serie, let start = Nachrichtenrunde(serie) {
                    SprachmittlungView(start, heft: SprachmittlungView.Heft(
                        journal: heft.sprache, ort: kanton, klasse: heft.stufe,
                        beschäftigt: beschäftigt, verfügbar: verfügbar, eintragen: eintragen
                    )).id(ziel)
                } else {
                    Text("Die Nachrichten haben sich geändert. Gehe zur Liste zurück.")
                }
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Schliessen") { verlassen(.schliessen) }.disabled(schreibtHeft).accessibilityIdentifier("station-schliessen")
                }
                if (paarcode != nil || paare) && verfügbar {
                    ToolbarItem(placement: .confirmationAction) {
                        Button(paarcode == nil ? "Stationen" : "Zur Auswahl") {
                            if paarcode != nil { paarcode = nil } else { paare = false }
                        }.accessibilityIdentifier(paarID + "liste")
                    }
                } else if seite != nil && verfügbar {
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Alle Stationen") { verlassen(.liste) }.disabled(schreibtHeft).accessibilityIdentifier("station-liste")
                    }
                }
            }
        }
        .sheet(isPresented: Binding(get: { umstieg != nil && verfügbar },
                                    set: { if !$0 { umstieg = nil } })) {
            NavigationStack {
                Group {
                    if let nr = umstieg { entscheidung(nr) }
                }
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Zurück") { umstieg = nil }.accessibilityIdentifier("station-wechsel-zurueck")
                    }
                }
            }
            .interactiveDismissDisabled(beschäftigt)
            .disabled(beschäftigt)
            .accessibilityHidden(phase != .active)
            .overlay { if phase != .active { Color(uiColor: .systemBackground).ignoresSafeArea() } }
        }
        .sheet(item: $zahlenauswahl) { q in
            if fach == .mathematik, q.klasse == heft.stufe {
                Zahlenblatt(auftrag: q, heft: heft.zahlenheft, ort: kanton,
                            beschäftigt: beschäftigt, verfügbar: verfügbar) { aktion in
                    guard phase == .active, verfügbar, !beschäftigt, !schreibtHeft, !ungesichert,
                          zahlenauswahl?.id == q.id, übung == nil, abstecher == nil,
                          case .zahlenaufgabeV1(let id, _) = aktion,
                          id.kanton == kanton, id.code == q.code else { return }
                    senden(aktion)
                }.id(kanton.rawValue + q.code)
            } else {
                ContentUnavailableView("Die Auswahl hat sich geändert", systemImage: "arrow.clockwise")
            }
        }
        .sheet(item: $abstecher) { ziel in
            if seite == ziel.von, heft.erreichbar(ziel), let s = Lernstation.finden(ziel.von.code) {
                Zusatzblatt(ziel: ziel, s: s, heft: heft, verfügbar: verfügbar, beschäftigt: beschäftigt) { aktion in
                    guard verfügbar, !beschäftigt, phase == .active, seite == ziel.von,
                          abstecher?.id == ziel.id, heft.erreichbar(ziel) else { return }
                    senden(aktion)
                }.id(ziel.id)
            } else {
                ContentUnavailableView("Die Station hat sich geändert", systemImage: "arrow.clockwise")
            }
        }
        .sheet(item: $übung) { ziel in
            DenkwegeView(heft: heft, beschäftigt: beschäftigt, verfügbar: verfügbar,
                         start: ziel.start, ausStation: true) { k, aktion in
                guard verfügbar, !beschäftigt, phase == .active, seite == ziel.id,
                      übung == ziel, heft.nimmtAn(ziel, k) else { return }
                senden(.denkV1(k, aktion))
            }
        }
        .sheet(isPresented: $forscherliste) {
            Forscherliste(heft: heft, beschäftigt: beschäftigt, verfügbar: verfügbar, fach: .nmg,
                          senden: senden)
        }
        .task {
            guard themen == nil else { return }
            let ort = kanton, klasse = heft.stufe, bereich = fach
            let daten = await Task.detached(priority: .userInitiated) { Lernstation.angebot(ort, klasse, fach: bereich) }.value
            guard !Task.isCancelled, kanton == ort, heft.stufe == klasse, fach == bereich else { return }
            themen = daten
            if let nr = startpaar, hatPaare, nr.kanton == ort,
               daten.contains(where: { $0.code == nr.code }),
               paarjournal.blatt(ort, nr.code)?.id == nr {
                paare = true
                paarcode = nr.code
            } else if let c = paarNachPause, hatPaare,
                      daten.contains(where: { $0.code == c && $0.aufgabenpaar != nil }),
                      paarjournal.fällig(ort, c, jetzt: Int64(Date().timeIntervalSince1970)) {
                paare = true
                paarcode = c
            } else if let nr = startkennung {
                fortsetzen(nr, in: daten)
            } else if let startcode, let ziel = daten.first(where: { $0.code == startcode }) {
                if let p = wiederholpunkt {
                    guard p.weg == .station(startcode), p.fach == fach,
                          heft.verfügbar(p, jetzt: Int64(Date().timeIntervalSince1970)) else { return }
                }
                öffnen(ziel)
            }
        }
        .onChange(of: verfügbar) {
            if !verfügbar { vorgemerkt = nil; umstieg = nil }
        }
        .onChange(of: neuerAbruf) {
            // Die vorige Rückmeldung darf auch während der Sicherung
            // nicht für einen Moment als neue Aufgabe erscheinen.
            if let nr = neuerAbruf { seite = nr; vorgemerkt = nil; umstieg = nil }
        }
        .interactiveDismissDisabled(beschäftigt || ungesichert || schreibtHeft || unsichererStand)
        .alert(item: $ziel) { ausgang in
            Alert(title: Text(ungesichert ? "Ungesicherte Notizen verwerfen?" : "Blatt schliessen?"),
                  message: Text(ungesichert ? "Deine Änderungen im Forscherheft sind noch nicht gesichert." :
                    "Der letzte Schritt wurde nicht bestätigt. Beim Schliessen verschwinden die Eingaben dieses Blatts."),
                  primaryButton: .destructive(Text("Verwerfen")) { verlassen(ausgang, verwerfen: true) },
                  secondaryButton: .cancel(Text("Hier bleiben")))
        }
        .disabled(beschäftigt)
        .fontDesign(.rounded)
        .privacySensitive()
        .writingToolsBehavior(.disabled)
        .accessibilityHidden(phase != .active)
        .overlay { if phase != .active { Color(uiColor: .systemBackground).ignoresSafeArea() } }
    }

    // Ein veralteter Verweis zeigt die Liste, ohne einen Versuch anzulegen.
    private func fortsetzen(_ nr: Stationsjournal.Kennung, in daten: [Lernstation]) {
        guard verfügbar, nr.kanton == kanton, daten.contains(where: { $0.code == nr.code }) else { return }
        guard journal.fortsetzungsziel(kanton, nr.code) == nr else { return }
        seite = nr
    }

    private func öffnen(_ s: Lernstation) { verlassen(.neu(s)) }

    private func verlassen(_ ausgang: Ausgang, verwerfen: Bool = false) {
        guard phase == .active, !beschäftigt, !schreibtHeft else { return }
        // Nach einem Dialog die Zuordnung erneut prüfen. Eine veraltete
        // Wahl darf auch das Kennzeichen für eine offene Notiz nicht löschen.
        if case .eigenweg(let nr, let art) = ausgang {
            guard verfügbar, seite == nr, kanton == nr.kanton, journal.istAktuell(nr),
                  let alt = journal.letzter(kanton, nr.code), alt.blatt.station.klasse == heft.stufe,
                  alt.blatt.station.fach == fach else { return }
            if art == .zuerst {
                guard alt.eigenerWeg == nil, alt.zweite == .verdeckt else { return }
            } else {
                guard journal.abrufBereit(nr, jetzt: Int64(Date().timeIntervalSince1970)) else { return }
            }
        }
        if (ungesichert || unsichererStand) && !verwerfen { ziel = ausgang; return }
        ungesichert = false
        switch ausgang {
        case .eigenweg(let nr, let art):
            senden(.stationV1(nr, .eigenwegV1(art, .beginnen)))
        case .liste: seite = nil; lesen = nil
        case .schliessen: schliessen()
        case .neu(let s):
            guard verfügbar else { return }
            guard let weg = journal.einstieg(s, kanton: kanton, klasse: heft.stufe), s.fach == fach else { return }
            switch weg {
            case .fortsetzen(let nr): seite = nr
            case .wählen(let nr):
                sucht = false
                umstieg = nr
            case .beginnen(let nr):
                senden(.stationV1(nr, s.forschen ? .forschen(UUID()) : .öffnen))
                seite = nr
            }
        }
    }

    @ViewBuilder private func entscheidung(_ nr: Stationsjournal.Kennung) -> some View {
        if let s = Lernstation.finden(nr.code), s.fach == fach,
           journal.einstieg(s, kanton: kanton, klasse: heft.stufe) == .wählen(nr) {
            TimelineView(.periodic(from: .now, by: 30)) { zeit in
                ScrollView {
                    VStack(alignment: .leading, spacing: 18) {
                        Text(s.titel).font(.title.bold()).accessibilityAddTraits(.isHeader)
                        Text("Was möchtest du üben?").font(.title2)
                            .accessibilityIdentifier("station-wechsel-frage")
                        if let ab = journal.zweittermin(nr, jetzt: Int64(zeit.date.timeIntervalSince1970)) {
                            if ab <= Int64(zeit.date.timeIntervalSince1970) {
                                Button("Zweite Aufgabe ohne Lösung") {
                                    guard wechselErlaubt(nr),
                                          journal.abrufBereit(nr, jetzt: Int64(Date().timeIntervalSince1970)) else { return }
                                    vorgemerkt = nr
                                    senden(.stationV1(nr, .eigenwegV1(.nachPause, .beginnen)))
                                }.buttonStyle(.borderedProminent).accessibilityIdentifier("station-wechsel-zweite")
                            } else {
                                Text("Zweite Aufgabe ohne Lösung wieder ab " +
                                     Date(timeIntervalSince1970: TimeInterval(ab)).formatted(date: .abbreviated, time: .standard))
                                    .accessibilityIdentifier("station-wechsel-spaeter")
                            }
                        } else {
                            Text("Der Zeitpunkt für die zweite Aufgabe ist unklar.")
                        }
                        Button("Frühere Antwort und Vergleich ansehen") {
                            guard wechselErlaubt(nr) else { return }
                            lesen = nr
                            seite = nr
                            umstieg = nil
                        }.accessibilityIdentifier("station-wechsel-lesen")
                        Divider()
                        Text("Wenn du die erste Frage neu beginnst, kannst du die zweite Aufgabe aus dem alten Versuch nicht mehr ohne Lösung öffnen.")
                        Button("Erste Frage neu beginnen") {
                            guard wechselErlaubt(nr),
                                  let neu = journal.neuerVersuch(statt: nr, station: s, kanton: kanton, klasse: heft.stufe) else { return }
                            senden(.stationV1(neu, s.forschen ? .forschen(UUID()) : .öffnen))
                            seite = neu
                            umstieg = nil
                        }.accessibilityIdentifier("station-wechsel-erste")
                    }
                    .buttonStyle(.bordered).controlSize(.large)
                    .frame(maxWidth: 680, alignment: .leading).padding(20)
                }
            }
        } else {
            Text("Der Versuch hat sich geändert. Gehe zurück und wähle erneut.")
        }
    }

    private func wechselErlaubt(_ nr: Stationsjournal.Kennung) -> Bool {
        guard phase == .active, verfügbar, !beschäftigt, !schreibtHeft, !ungesichert,
              umstieg == nr, let s = Lernstation.finden(nr.code), s.fach == fach else { return false }
        return journal.einstieg(s, kanton: kanton, klasse: heft.stufe) == .wählen(nr)
    }

    @ViewBuilder private func detail(_ nr: Stationsjournal.Kennung) -> some View {
        let beleg = journal.belege.last { $0.id == nr }
        if let b = beleg?.blatt ?? journal.blatt(kanton, nr.code), b.id == nr,
           nr.kanton == kanton, b.station.klasse == heft.stufe, b.station.fach == fach {
            Stationsblatt(blatt: b, beleg: beleg, nachbar: beleg.flatMap(journal.nachbar),
                          journal: journal, fortsetzung: startkennung == nr || (beleg == nil && b.musik?.wahl != nil),
                          nurSichern: !verfügbar, bewusstLesen: lesen == nr, angebot: heft.denkangebot(nr),
                          übt: übung != nil || abstecher != nil || umstieg != nil || zahlenauswahl != nil,
                          wege: heft.zusatzwege(nr), zahlen: { q in
                guard verfügbar, !beschäftigt, phase == .active, !schreibtHeft, !ungesichert,
                      seite == nr, nr.code == q.code, abstecher == nil, übung == nil else { return }
                zahlenauswahl = q
            }, besuchen: { ziel in
                guard verfügbar, !beschäftigt, phase == .active, !schreibtHeft,
                      seite == nr, nr == ziel.von, abstecher == nil, übung == nil, heft.erreichbar(ziel) else { return }
                abstecher = ziel
            }, ausprobieren: { angebot in
                guard verfügbar, !beschäftigt, !schreibtHeft, phase == .active, seite == nr,
                      übung == nil, heft.denkangebot(nr) == angebot else { return }
                übung = angebot
            }, senden: { schritt in
                guard verfügbar, !beschäftigt, phase == .active, seite == nr, kanton == nr.kanton else { return }
                if case .eigenwegV1(let art, .beginnen) = schritt {
                    verlassen(.eigenweg(nr, art))
                } else {
                    senden(.stationV1(nr, schritt))
                }
            }, öffnen: öffnen, ungesichert: $ungesichert, schreibtHeft: $schreibtHeft).id(nr)
        } else if beschäftigt {
            ProgressView("Station öffnen …")
        } else {
            Text(verfügbar ? "Das Blatt lässt sich nicht öffnen. Gehe zur Liste zurück." :
                 "Schritt nicht bestätigt. Schliesse die Stationen und öffne die Lernreise erneut.")
        }
    }

    private func eintragen(_ inhalt: Sprachjournal.Inhalt) {
        guard !beschäftigt, phase == .active, verfügbar else { return }
        senden(.spracheV1(kanton, heft.stufe, heft.sprache.einträge.count + 1, inhalt))
    }

    @ViewBuilder private var werkangebote: some View {
        let archiv = journal.werkarchiv(kanton, klasse: heft.stufe, fach: fach)
        let bild = fach == .gestalten
        Section(bild ? "Sehen und ausprobieren" : "Entwerfen und erproben") {
            if bild {
                NavigationLink { BildatelierView(klasse: heft.stufe) } label: {
                    Label("Im Bildatelier stempeln", systemImage: "paintpalette")
                }.accessibilityIdentifier("werk-bildatelier")
            } else {
                NavigationLink { BauatelierView(klasse: heft.stufe) } label: {
                    Label("Im Bauatelier planen", systemImage: "ruler")
                }.accessibilityIdentifier("werk-bauatelier")
            }
            NavigationLink { Sachlexikon(klasse: heft.stufe, fach: fach) } label: {
                Label(bild ? "Bildwörter" : "Werkstattwörter", systemImage: "text.book.closed")
            }.accessibilityIdentifier("werk-lexikon")
            Text(bild ? "In jeder Station kannst du auch das Hell-Dunkel-Bild öffnen." :
                    "In jeder Station kannst du auch die Papierbrücke öffnen.")
            Text("Das Heft merkt sich gewählte Ideen, Änderungen, Rasterfelder und eigene Einschätzungen. Die Vergleiche stehen nach der Kontrollfrage auch im Bericht. Es gibt keine Aufnahme.")
                .font(.callout)
        }
        if !archiv.isEmpty {
            Section("Meine Mappe") {
                ForEach(archiv) { alt in
                    Button {
                        seite = alt.id
                    } label: {
                        Label(alt.blatt.station.titel + " · Versuch " + String(alt.id.nummer), systemImage: "folder")
                    }.accessibilityIdentifier("werk-archiv-" + alt.id.code + "-" + String(alt.id.nummer))
                }
            }
        }
    }

    @ViewBuilder private func abrufknopf(_ s: Lernstation, jetzt: Int64) -> some View {
        if let alt = journal.letzter(kanton, s.code), journal.abrufBereit(alt.id, jetzt: jetzt) {
            Button {
                guard phase == .active, verfügbar, !beschäftigt, !schreibtHeft,
                      !ungesichert, seite == nil,
                      journal.abrufBereit(alt.id, jetzt: Int64(Date().timeIntervalSince1970)) else { return }
                vorgemerkt = alt.id
                senden(.stationV1(alt.id, .eigenwegV1(.nachPause, .beginnen)))
            } label: {
                Label(s.titel + " · Zweite Aufgabe ohne Lösung", systemImage: "square.and.pencil")
                    .frame(minHeight: 44)
            }.accessibilityIdentifier("station-abruf-" + s.code)
        }
    }

    @ViewBuilder private func rückblickknopf(_ s: Lernstation) -> some View {
        if let alt = journal.letzter(kanton, s.code) {
            let text = journal.istAktuell(alt.id) && alt.arbeitsblatt != nil
                ? "Zweite Aufgabe fortsetzen" : "Letzte Antwort und zweite Aufgabe"
            Button {
                sucht = false
                seite = alt.id
            } label: {
                Text(s.titel + " · " + text).multilineTextAlignment(.leading).frame(minHeight: 44)
            }
            .accessibilityIdentifier("station-rueckblick-" + s.code)
        }
    }

    private func übersicht(_ alle: [Lernstation], _ jetzt: Int64) -> some View {
        let liste = alle.filter { s in
            guard bereich.isEmpty || s.bereich == bereich else { return false }
            if s.enthält(suche) { return true }
            if !paare, s.fach == .mathematik,
               Zahlenauftrag.finden(s.code)?.titel.localizedStandardContains(suche) == true { return true }
            guard paare, let b = s.aufgabenpaar else { return false }
            if let d = b as? Deutschvertiefung, d.bereich.localizedStandardContains(suche) { return true }
            return [b.ziel, b.auftrag, b.wechsel].contains { $0.localizedStandardContains(suche) }
        }
        let gruppen = Set(alle.map(\.bereich)).sorted()
        let fällig = journal.wiederholen(liste, kanton: kanton, jetzt: jetzt)
        return List {
            Section {
                if paare {
                    Text(paartitel).font(.title2.bold()).accessibilityAddTraits(.isHeader)
                    Text("Wähle zwei Aufgaben zum selben Thema. Nach einer Pause kannst du sie noch einmal lösen.")
                } else if let s = journal.vorschlag(liste, kanton, jetzt: jetzt) {
                    let weiter = journal.fortsetzungsziel(kanton, s.code)
                    let titel = weiter == nil ? journal.stand(kanton, s.code, jetzt: jetzt).titel : "Fortsetzen"
                    Button {
                        guard phase == .active, verfügbar, !beschäftigt, !schreibtHeft,
                              seite == nil, s.fach == fach, s.klasse == heft.stufe,
                              journal.fortsetzungsziel(kanton, s.code) == weiter else { return }
                        if let weiter {
                            guard !ungesichert else { return }
                            fortsetzen(weiter, in: liste)
                        } else {
                            öffnen(s)
                        }
                    } label: {
                        VStack(alignment: .leading, spacing: 8) {
                            Label(titel, systemImage: "signpost.right.fill")
                                .font(.callout.bold())
                            Text(s.titel).font(.title2.bold())
                            Text(s.ziel).foregroundStyle(.primary)
                        }.frame(maxWidth: .infinity, alignment: .leading).padding(.vertical, 8)
                    }.accessibilityIdentifier("station-vorschlag")
                }
                if !paare { Text("Ein Vorschlag für dich. Du darfst auch selbst wählen und jederzeit pausieren.") }
                TextField("Thema, Titel oder Code suchen", text: $suche)
                    .autocorrectionDisabled().textInputAutocapitalization(.never)
                    .focused($sucht).submitLabel(.search)
                    .onSubmit { sucht = false }
                    .accessibilityIdentifier("station-suche")
                if !suche.isEmpty { Button("Suche leeren") { suche = "" } }
                Picker("Bereich", selection: $bereich) {
                    Text("Alles").tag("")
                    ForEach(gruppen, id: \.self) { g in Text(g).tag(g) }
                }
                if hatPaare && !paare {
                    Button {
                        sucht = false
                        paare = true
                    } label: {
                        Label(paartitel + " · \(liste.count) Aufgabenpaare", systemImage: "rectangle.stack")
                            .frame(minHeight: 44)
                    }.accessibilityIdentifier(paarID + "katalog")
                    let anzahl = liste.filter { paarjournal.fällig(kanton, $0.code, jetzt: jetzt) }.count
                    if anzahl > 0 { Text("Nach der Pause wieder bereit · \(anzahl)") }
                }
                if !paare, liste.count == 1, let treffer = liste.first { rückblickknopf(treffer) }
                if liste.isEmpty { Text("Kein Treffer. Versuche ein einzelnes Wort oder wähle «Alles».") }
            } header: { Text("\(kanton.rawValue) · \(heft.stufe). Klasse") }
            if paare {
                Paarauswahl(liste: liste, journal: paarjournal, k: kanton, jetzt: jetzt) {
                    sucht = false
                    paarcode = $0
                }
            }
            if !paare, fach == .mathematik, !liste.isEmpty {
                zahlenbereich(liste, jetzt)
            }
            if !paare && !fällig.isEmpty {
                Section("Jetzt wiederholen · \(fällig.count)") {
                    Text("Hier stehen bekannte Fragen aus deiner Auswahl. Der älteste Termin kommt zuerst.").font(.callout)
                    ForEach(fällig.prefix(3)) { s in
                        Button { öffnen(s) } label: {
                            Label(s.titel, systemImage: "arrow.clockwise").frame(minHeight: 44)
                        }.accessibilityIdentifier("station-faellig-" + s.code)
                        abrufknopf(s, jetzt: jetzt)
                    }
                }
            }
            if fach == .deutsch && !paare {
                Section("Eigene Wege") {
                    if let spur = Lesespur.für(heft.stufe) {
                        NavigationLink {
                            LesespurView(spur: spur)
                        } label: {
                            Label("Zwei Lesarten · " + spur.titel, systemImage: "books.vertical")
                        }.accessibilityIdentifier("deutsch-lesespuren")
                    }
                    Schreibknopf()
                }
            }
            if !paare, suche.isEmpty, bereich.isEmpty,
               let karte = Erklärkarte.werkplatz(fach, klasse: heft.stufe, ort: kanton) {
                Section("Selbst ausprobieren") {
                    Erklärknopf(karte: karte, kennung: "versuch-werkplatz") { sucht = false }
                }
            }
            if fach == .gestalten || fach == .technik { werkangebote }
            if fach == .musik {
                let archiv = journal.klangarchiv(kanton, klasse: heft.stufe)
                if !archiv.isEmpty {
                    Section("Meine Musik") {
                        ForEach(archiv) { alt in
                            Button {
                                seite = alt.id
                            } label: {
                                Label(alt.blatt.station.titel + " · Variante aus Versuch " + String(alt.id.nummer),
                                      systemImage: "music.note")
                            }.accessibilityIdentifier("musik-archiv-" + alt.id.code + "-" + String(alt.id.nummer))
                        }
                    }
                }
                Section("Hören und selbst spielen") {
                    NavigationLink {
                        PulswerkstattView(klasse: heft.stufe)
                    } label: {
                        Label("Rhythmen klopfen und legen", systemImage: "hand.tap")
                    }.accessibilityIdentifier("musik-puls")
                    NavigationLink {
                        Sachlexikon(klasse: heft.stufe, fach: .musik)
                    } label: {
                        Label("Musikwörter", systemImage: "text.book.closed")
                    }.accessibilityIdentifier("musik-lexikon")
                    Text("Das Raster hat acht Plätze für Töne und Striche. Das Heft merkt sich Tonstarts der drei Beispiele, Zeichenhilfe, Wahl und Rasteränderungen. Der Bericht fasst den Vergleich zusammen. Es gibt keine Aufnahme.")
                        .font(.callout)
                }
            }
            if fach == .sport {
                Section("In der Sporthalle am Bildschirm") {
                    if let feld = Taktikfeld(klasse: heft.stufe) {
                        NavigationLink {
                            TaktikfeldView(feld)
                        } label: {
                            Label("Freilaufen · Die Abwehr wechselt", systemImage: "sportscourt")
                        }.accessibilityIdentifier("sport-taktik")
                    }
                    if let runde = Sportplan(klasse: heft.stufe) {
                        NavigationLink {
                            SportplanView(runde)
                        } label: {
                            Label("Zwei Spielpläne · " + runde.angebot.titel, systemImage: "figure.run")
                        }.accessibilityIdentifier("sport-werkstatt")
                    }
                    NavigationLink {
                        Sachlexikon(klasse: heft.stufe, fach: .sport)
                    } label: {
                        Label("Sportwörter", systemImage: "text.book.closed")
                    }.accessibilityIdentifier("sport-lexikon")
                    Text("Die Stationen merken sich deine gelegten Karten, Vergleiche und freiwilligen Angaben. Diese stehen nach der Kontrollfrage auch im Bericht. Niemand muss etwas vormachen. Beim Freilaufen und bei den zwei Spielplänen bleiben deine Züge nur in der offenen Ansicht.")
                        .font(.callout)
                }
            }
            if fach == .informatik {
                Section("Vorhersagen und prüfen") {
                    NavigationLink {
                        Sachlexikon(klasse: heft.stufe, fach: .informatik)
                    } label: {
                        Label("Medien und Daten von A bis Z", systemImage: "text.book.closed")
                    }.accessibilityIdentifier("mi-lexikon")
                    NavigationLink {
                        Forscherarchiv()
                    } label: {
                        Label("Mein Forscherheft", systemImage: "book.closed")
                    }.accessibilityIdentifier("mi-heft")
                    Text("Im selben Heft findest du deine gespeicherten Texte aus Natur, Mensch, Gesellschaft und aus Medien und Informatik. Du kannst auch ohne Speichern mitmachen.")
                        .font(.callout)
                }
            }
            if fach == .nmg {
                Section("Entdecken und festhalten") {
                    Button { forscherliste = true } label: {
                        Label("Forscherfälle mit Lernstand", systemImage: "magnifyingglass.circle")
                    }.accessibilityIdentifier("nmg-forscherliste")
                    NavigationLink {
                        Sachlexikon(klasse: heft.stufe)
                    } label: {
                        Label("Sachlexikon", systemImage: "text.book.closed")
                    }.accessibilityIdentifier("nmg-lexikon")
                    NavigationLink {
                        Forscherarchiv()
                    } label: {
                        Label("Mein Forscherheft", systemImage: "book.closed")
                    }.accessibilityIdentifier("nmg-heft")
                    NavigationLink {
                        WasserprobeView()
                    } label: {
                        Label("Schwimmt das schwere Paket?", systemImage: "drop")
                    }.accessibilityIdentifier("nmg-wasser")
                    ForEach(Forscherfall.auswahl(.nmg, klasse: heft.stufe, kanton: kanton)) { runde in
                        NavigationLink {
                            ForscherView(runde)
                        } label: {
                            Label("Mit Ideen und Gründen · " + runde.titel, systemImage: "magnifyingglass")
                        }.accessibilityIdentifier("nmg-auswahl-" + runde.id)
                    }
                    Text("Eine erste Idee kann sich bestätigen oder ändern. Du darfst auch unsicher bleiben. Deine selbst gesicherten Texte liest du nur im Forscherheft.").font(.callout)
                }
            }
            if fach == .englisch || fach == .franzoesisch {
                Section("Wörter und Nachrichten") {
                    NavigationLink {
                        WortkartenView(ort: kanton, klasse: heft.stufe, fach: fach, journal: heft.sprache,
                                       eintragen: eintragen, bereit: !beschäftigt && verfügbar)
                    } label: {
                        Label("Mein Wortschatz", systemImage: "rectangle.on.rectangle.angled")
                    }.accessibilityIdentifier("sprache-wortschatz")
                    NavigationLink {
                        Satzliste(ort: kanton, klasse: heft.stufe, fach: fach, journal: heft.sprache,
                                  bereit: !beschäftigt && verfügbar, eintragen: eintragen)
                    } label: {
                        Label("Sätze bauen", systemImage: "text.alignleft")
                    }.accessibilityIdentifier("sprache-satzbau")
                    if let serie = Sprachmittlung.angebot(fach, klasse: heft.stufe, kanton: kanton),
                       Nachrichtenrunde(serie) != nil {
                        NavigationLink(value: Nachrichtenziel(serie: serie.id, kanton: kanton, klasse: heft.stufe)) {
                            Label("Zwei Nachrichten · " + serie.titel, systemImage: "envelope")
                        }.accessibilityIdentifier("sprache-nachrichten")
                    }
                    Text("Das Heft merkt sich Tonstart, geöffnete Lesefassungen und Wortkarten in einer Station. Der Wortschatz enthält auch Ausdrücke aus früheren Klassen.").font(.callout)
                }
            }
            ForEach(paare ? [] : gruppen, id: \.self) { g in
                let passend = liste.filter { $0.bereich == g }
                if !passend.isEmpty {
                    Section(g) {
                        ForEach(passend) { s in
                            let stand = journal.stand(kanton, s.code, jetzt: jetzt)
                            Button { öffnen(s) } label: {
                                VStack(alignment: .leading, spacing: 6) {
                                    Text(s.titel).font(.headline)
                                    Text(s.ziel).foregroundStyle(.primary)
                                    Text(stand.titel).font(.callout.bold())
                                    if let zeit = journal.termin(kanton, s.code, jetzt: jetzt), zeit > jetzt {
                                        Text("Erneut ab " + Date(timeIntervalSince1970: TimeInterval(zeit))
                                            .formatted(date: .abbreviated, time: .standard)).font(.footnote)
                                    }
                                }.frame(minHeight: 44).padding(.vertical, 4)
                            }.accessibilityIdentifier("station-" + s.code)
                            if !fällig.prefix(3).contains(where: { $0.code == s.code }) {
                                abrufknopf(s, jetzt: jetzt)
                            }
                            if liste.count > 1 { rückblickknopf(s) }
                        }
                    }
                }
            }
            if paare {
                Section {
                    Text("Das Heft merkt sich deine Schritte, Hilfen und Einschätzungen. Deine Zeichnung und dein Text verschwinden beim Wechsel der Aufgabe oder beim Verlassen. Persönliche Angaben gehören hier nicht hinein.")
                    if fach == .deutsch { Text("Bei Hörstücken bleiben Tonwunsch und Lesefassung im Heft. Deine Stimme wird nicht aufgenommen.") }
                }
            } else {
                Section {
                    Text("Die Geräteuhr erinnert dich nach einem oder drei Tagen an bekannte Fragen. Bei einem unsicheren Zeitpunkt entscheidest du selbst.")
                    Text("Das Heft merkt sich offene Stationen, Hilfen, Vorlesewünsche, das Öffnen von Material und das Ergebnis bestätigter Antworten. Bei der zweiten Aufgabe bleiben Arbeitsform, geöffnete Hilfen, Vergleich und freiwillige Einschätzung im Heft. Deine Eingabe in die Kontrollfrage und Zeichnungen bleiben nur im Blatt. Lass persönliche Angaben weg.")
                    if fach == .deutsch {
                        Text("Das Heft unterscheidet Tonstart und Lesefassung. Im Schreibheft kannst du einen eigenen Text separat sichern.")
                    }
                }
            }
        }.scrollDismissesKeyboard(.interactively)
    }
}

@MainActor
private struct Stationsblatt: View {
    let blatt: Stationsjournal.Blatt
    let beleg: Stationsjournal.Beleg?
    let nachbar: Lernstation?
    let journal: Stationsjournal
    let fortsetzung: Bool
    let nurSichern: Bool
    let bewusstLesen: Bool
    let angebot: Denkangebot?
    let übt: Bool
    let wege: [Stationsplus]
    let zahlen: (Zahlenauftrag) -> Void
    let besuchen: (Stationsplus) -> Void
    let ausprobieren: (Denkangebot) -> Void
    let senden: (Stationsjournal.Schritt) -> Void
    let öffnen: (Lernstation) -> Void
    @Binding var ungesichert: Bool
    @Binding var schreibtHeft: Bool
    @State private var notiz = Lernnotiz()
    @State private var antwort = ""
    @State private var wahl: Int?
    @State private var unklar: Lernstation.Eingabehinweis?
    @State private var hinweisNummer = 0
    @State private var ideeOffen = false
    @State private var frageVertieft = false
    @State private var archivVergleich = false
    @State private var rückblickGewählt = false
    @State private var eingestiegen = Int64(Date().timeIntervalSince1970)
    @State private var eigenerEntwurf = Lernnotiz()
    @State private var forschungKorrigieren = false
    @State private var entwurfNummer = 0
    private var zeigen: Bool { archivVergleich || beleg?.zweite.sichtbar == true }
    @State private var materialOffen = false
    @State private var leselupe = false
    @State private var ton = Vorleseauftrag()
    @State private var stimmenID: String?
    @State private var zielspracheID: String?
    @State private var geprüft = false
    @State private var werkzeugOffen = false
    @State private var rasterSpur: Klangraster.Spur?
    @State private var klanglauf: UUID?
    @State private var geplant: Int?
    @State private var meldung = ""
    @Environment(\.scenePhase) private var phase
    @FocusState private var schreibt: Bool
    @AccessibilityFocusState private var fokus: Ort?
    private enum Ort: Hashable { case start, klang, hilfe, unklar, ergebnis, material, frage, auswahl, zweitauftrag, wechsel, einstieg, idee, vertiefen, fragehilfe }
    private var s: Lernstation { blatt.station }
    private var hilfen: [String] { [s.tipp, s.schritt, s.beispiel] }

    private var gelesen: String {
        if beleg == nil, let mathe = blatt.mathematischerLesetext { return mathe }
        var teile = [s.titel]
        if let beleg {
            teile += [blatt.fragestellung, beleg.ergebnis, beleg.erklärungZumHören]
            if let anderer = beleg.andererVorschlagZumHören { teile.append("Der andere Vorschlag lautet «" + anderer + "».") }
            let plan = journal.nächsterSchritt(beleg.id)
            if let plan, let hilfe = beleg.fragehilfe {
                teile.append(plan.text)
                if frageVertieft { teile.append(plan.weitereHilfe(hilfe)) }
            }
            teile.append(s.wechsel)
            if zeigen {
                teile.append(s.pruefen)
                teile += beleg.einschätzungen
                if let rat = beleg.zweiteHilfe { teile.append(rat) }
            }
            if beleg.passt, let plan { teile.append(plan.text) }
            if let angebot { teile.append(angebot.text) }
            if let erster = wege.first { teile += [erster.taste, erster.hinweis] }
        } else if blatt.prüft {
            teile.append(blatt.fragestellung)
            if blatt.auswahl { teile += blatt.antworten }
        } else {
            teile += [s.ziel, s.wissen, s.auftrag]
            teile.append(contentsOf: hilfen.prefix(blatt.tipps))
        }
        return teile.joined(separator: " … ")
    }

    var body: some View {
        Group {
            if nurSichern && beleg?.arbeitsblatt != nil {
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        Speicherwarnung()
                        Text(s.wechsel).font(.headline)
                        if eigenerEntwurf.hatInhalt {
                            Lernentwurf(notiz: $eigenerEntwurf, mitSchreibknopf: false, schreibgeschützt: true)
                        }
                    }.padding()
                }
            } else if let beleg, journal.istAktuell(beleg.id), let arbeit = beleg.arbeitsblatt {
                eigeneSeite(arbeit)
            } else if let beleg, !nurSichern, !bewusstLesen, !rückblickGewählt, !ungesichert, !schreibtHeft,
                      journal.abrufBereit(beleg.id, jetzt: eingestiegen) {
                abrufwahl
            } else {
                stationsseite
            }
        }
        .onChange(of: phase) {
            if phase != .active {
                anhalten()
                ideeOffen = false
                frageVertieft = false
                if phase == .background { neuerEntwurf() }
            }
        }
        .task(id: klanglauf) {
            guard let lauf = klanglauf else { return }
            await ton.bisTonende()
            guard !Task.isCancelled, lauf == klanglauf else { return }
            klanglauf = nil
            meldung = ""
            rasterSpur = nil
        }
        .onChange(of: übt) {
            if übt { anhalten(); frageVertieft = false; schreibt = false; schreibtEntwurf = false }
        }
        .onChange(of: nurSichern) {
            if nurSichern { anhalten(); schreibt = false; schreibtEntwurf = false }
        }
        .onChange(of: blatt.id) { frageVertieft = false }
        .onChange(of: beleg?.arbeitsblatt != nil) { frageVertieft = false }
        .onDisappear { anhalten(); frageVertieft = false; neuerEntwurf() }
    }

    // Die ganze frühere Seite einschliesslich ihrer Vorleseaufträge
    // entsteht erst, wenn das Kind ausdrücklich den Rückblick wählt.
    private var abrufwahl: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                Text(s.titel).font(.title.bold()).accessibilityAddTraits(.isHeader)
                Text("Möchtest du die zweite Aufgabe zuerst noch einmal versuchen?")
                    .font(.title3).accessibilityIdentifier("station-abruf-frage")
                Button("Zweite Aufgabe ohne Lösung") {
                    senden(.eigenwegV1(.nachPause, .beginnen))
                }.buttonStyle(.borderedProminent).accessibilityIdentifier("station-abruf-beginnen")
                Button("Frühere Antwort und Vergleich ansehen") {
                    rückblickGewählt = true
                }.accessibilityIdentifier("station-abruf-alt")
            }
            .controlSize(.large).buttonStyle(.bordered)
            .frame(maxWidth: 680, alignment: .leading).padding(20)
        }
    }

    private func neuerEntwurf() {
        eigenerEntwurf = Lernnotiz()
        entwurfNummer += 1
    }

    private var stationsseite: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text(s.bereich + " · Versuch \(blatt.id.nummer)").font(.callout)
                    Text(s.titel).font(.title.bold()).accessibilityAddTraits(.isHeader)
                        .accessibilityFocused($fokus, equals: .start).id(Ort.start)
                        .accessibilityIdentifier("station-titel-" + s.code)
                    if nurSichern {
                        Speicherwarnung()
                        if blatt.auswahl, let wahl, blatt.antworten.indices.contains(wahl) {
                            Text("Noch nicht bestätigte Wahl").font(.headline)
                            Text(blatt.antworten[wahl]).accessibilityIdentifier("station-wahl-lesbar")
                        }
                        if !antwort.isEmpty {
                            Text("Deine Eingabe").font(.headline)
                            Text(verbatim: antwort).privacySensitive().accessibilityIdentifier("station-entwurf-lesbar")
                        }
                        if notiz.hatInhalt {
                            Lernentwurf(notiz: $notiz, mitSchreibknopf: false, schreibgeschützt: true)
                        }
                    }
                    if !nurSichern {
                        if beleg == nil, !blatt.prüft, let musik = blatt.musik, !musik.ausgelassen {
                            Button { gehe(.klang, proxy) } label: {
                                Label("Zum Klangraster", systemImage: "music.note.list").frame(minHeight: 44)
                            }.accessibilityIdentifier("station-zum-klang")
                        }
                        if s.musikstation && beleg != nil {
                            Button("Rückmeldung und zweite Aufgabe hören") { nachspielen(gelesen, .deutsch) }
                            Button("Ton stoppen") { anhalten() }
                            if !meldung.isEmpty { Text(meldung).font(.callout) }
                        } else if s.fach == .mathematik || (beleg != nil && !s.fremdsprache) {
                            if !übt {
                                Zielton(text: gelesen, fach: s.fach, freigegeben: beleg != nil || blatt.ton, stoppSignal: hinweisNummer) { senden(.vorlesen) }
                            }
                        } else {
                            sprechleiste
                        }
                    }
                    if s.forschen {
                        Forschertisch(blatt: blatt, nurSichern: nurSichern, ungesichert: $ungesichert,
                                      arbeitet: $schreibtHeft, brauchtKorrektur: $forschungKorrigieren,
                                      senden: { schritt in anhalten(); senden(schritt) }, hören: hören,
                                      beispielton: spurVorlesen)
                    }
                    if !nurSichern {
                        if let beleg { rückmeldung(beleg) }
                        else if blatt.prüft { frage }
                        else if !s.forschen { auftrag }
                        else if blatt.ersteIdee != nil { hilfsweg }
                        if s.fach == .deutsch {
                            Schreibknopf(code: s.code, text: notiz.text, titel: notiz.text.isEmpty ? "Im Schreibheft arbeiten" : "Text im Schreibheft überarbeiten")
                        } else if s.fremdsprache {
                            if notiz.text.isEmpty { Schreibknopf() }
                        } else if s.forschen || s.sportplanung || s.musikstation || s.werkstation {
                            EmptyView()
                        } else if (blatt.material || beleg != nil) && materialOffen {
                            Text("Werkzeug").font(.title2.bold()).accessibilityAddTraits(.isHeader)
                                .accessibilityFocused($fokus, equals: .material).id(Ort.material)
                            MathematerialView(code: s.code)
                        } else {
                            Button {
                                schreibt = false
                                if !blatt.material && beleg == nil { senden(.material) }
                                materialOffen = true
                            } label: {
                                Label("Werkzeug öffnen", systemImage: "ruler")
                            }.accessibilityIdentifier("station-werkzeug")
                        }
                        Lernentwurf(notiz: $notiz, mitSchreibknopf: s.fach != .deutsch && !s.forschen,
                                    tastatur: $schreibtEntwurf)
                        Group {
                            if s.werkstation {
                                Text("Die einzelnen Schritte der Werkmappe bleiben im Heft, auch wenn du etwas änderst oder rückgängig machst. Freie Notizen und der Antworttext verschwinden beim Verlassen.")
                            } else if s.musikstation {
                                Text("Das Heft merkt sich gestartete Beispiele, Zeichenhilfe, Wahl und gelegte Töne. Deine Stimme wird nicht aufgenommen. Skizze und Antworttext verschwinden beim Verlassen.")
                            } else if s.sportplanung {
                                Text("Das Heft merkt sich Karten, Vergleich und freiwillige Angaben. Deine Skizze und der getippte Antworttext verschwinden beim Verlassen.")
                            } else if s.forschen {
                                Text("Du kannst auch zeichnen oder laut erklären. Nur bewusst gesicherte Texte bleiben im Forscherheft. Skizzen werden verworfen.")
                            } else {
                                Text("Zeichne auf Papier oder erkläre deinen Weg laut. Beim Verlassen verschwinden die Skizze und die Eingaben dieses Blatts.")
                            }
                        }.font(.footnote).foregroundStyle(.secondary)
                    }
                }
                .buttonStyle(.bordered).controlSize(.large)
                .frame(maxWidth: 680, alignment: .leading).padding(20).frame(maxWidth: .infinity)
            }
            .background(Color(uiColor: .systemGroupedBackground))
            .scrollDismissesKeyboard(.interactively)
            .task {
                guard s.fach != .mathematik else { return }
                if s.fremdsprache {
                    let ziel = await ton.stimme(für: s.fach.sprachstimmen)
                    guard !Task.isCancelled else { return }
                    zielspracheID = ziel
                }
                let id = await ton.stimme(für: ["de-CH", "de-DE"])
                if !Task.isCancelled { stimmenID = id; geprüft = true }
            }
            .onAppear {
                guard fortsetzung else { return }
                if beleg?.zweite == .verglichen { gehe(.zweitauftrag, proxy) }
                else if beleg == nil && blatt.prüft { gehe(.frage, proxy) }
                else if beleg == nil && !nurSichern, let ort = blatt.musik?.lesestelle(nach: nil) {
                    proxy.scrollTo(ort, anchor: .top)
                }
                else if beleg == nil && blatt.tipps > 0 { gehe(.hilfe, proxy) }
            }
            .onDisappear { anhalten() }
            .onChange(of: phase) { if phase != .active { anhalten() } }
            .onChange(of: nurSichern) {
                if nurSichern { anhalten(); gehe(.start, proxy) }
            }
            .onChange(of: blatt.stimme.nummer) { if !nurSichern { starteTon() } }
            .onChange(of: werkzeugOffen) {
                if werkzeugOffen { proxy.scrollTo("werk-anfang", anchor: .top) }
            }
            .onChange(of: blatt.musik) { alt, neu in
                if !nurSichern && !blatt.prüft && beleg == nil, let ort = neu?.lesestelle(nach: alt) {
                    proxy.scrollTo(ort, anchor: .top)
                }
            }
            .onChange(of: blatt.ersteIdee) {
                if blatt.ersteIdee != nil { proxy.scrollTo("nmg-spur", anchor: .top) }
            }
            .onChange(of: blatt.tipps) { gehe(.hilfe, proxy) }
            .onChange(of: blatt.prüft) {
                unklar = nil
                werkzeugOffen = false
                if beleg == nil { gehe(blatt.prüft ? .frage : .start, proxy) }
            }
            .onChange(of: blatt.auswahl) {
                wahl = nil
                unklar = nil
                if beleg == nil { gehe(blatt.auswahl ? .auswahl : .frage, proxy) }
            }
            .onChange(of: beleg != nil) {
                guard beleg != nil else { gehe(.start, proxy); return }
                // Erst der Beleg bestätigt die Abgabe. Bei einem Fehler
                // vor der Bestätigung bleiben Entwurf und Wahl lesbar.
                wahl = nil
                antwort = ""
                unklar = nil
                if !nurSichern { gehe(.ergebnis, proxy) }
            }
            .onChange(of: frageVertieft) {
                if phase == .active && !nurSichern && !übt && beleg?.fragehilfe != nil {
                    gehe(frageVertieft ? .fragehilfe : .vertiefen, proxy)
                }
            }
            .onChange(of: ideeOffen) {
                if phase == .active && !nurSichern && beleg != nil { gehe(ideeOffen ? .idee : .einstieg, proxy) }
            }
            .onChange(of: hinweisNummer) {
                if unklar != nil && !nurSichern && beleg == nil { gehe(.unklar, proxy) }
            }
            .onChange(of: zeigen) { if zeigen { gehe(.wechsel, proxy) } }
            .onChange(of: (blatt.material || beleg != nil) && materialOffen) {
                if materialOffen { gehe(.material, proxy) }
            }
        }
    }

    @FocusState private var schreibtEntwurf: Bool

    private func gehe(_ ort: Ort, _ proxy: ScrollViewProxy) {
        schreibt = false
        schreibtEntwurf = false
        proxy.scrollTo(ort, anchor: .top)
        fokus = ort
    }

    @ViewBuilder private var auftrag: some View {
        Text(s.ziel).font(.headline)
        VStack(alignment: .leading, spacing: 8) {
            Label("So geht es", systemImage: "lightbulb").font(.headline)
            Text(s.wissen)
        }
        .padding(15).frame(maxWidth: .infinity, alignment: .leading)
        .background(.teal.opacity(0.10), in: RoundedRectangle(cornerRadius: 16))
        if s.sportplanung {
            Label(s.planhinweis, systemImage: "person.2").font(.callout.bold())
                .accessibilityIdentifier("plan-begleitung")
        }
        if s.werkstation {
            Label(s.werkhinweis, systemImage: "person.2").font(.callout.bold())
                .accessibilityIdentifier("werk-begleitung")
        }
        Text("Jetzt du").font(.title2.bold())
        Text(s.auftrag).font(.title3).accessibilityIdentifier("station-auftrag")
            .accessibilityLabel(Text(Reisekarte.sprechtext(s.auftrag, fach: s.fach)))
        Lesefenster(text: s.auftrag, fach: s.fach, ort: "station-auftrag", beimÖffnen: anhalten)
        if let impuls = s.impuls {
            abschnitte(.auftrag)
            vorlage(impuls)
            if let wort = s.wort, let sinn = s.sinn {
                if blatt.worthilfe {
                    Text(wort).font(.headline).environment(\.locale, s.fach.sprachort)
                    Text(sinn).accessibilityIdentifier("station-wort")
                    hören(.wort)
                } else {
                    Button("Wortkarte als Hilfe öffnen") { anhalten(); senden(.worthilfe) }
                        .accessibilityIdentifier("station-worthilfe")
                }
            }
        }
        if let werk = blatt.werk {
            abschnitte(.auftrag)
            WerkspurView(werk: werk, rückblick: false, senden: { zug in anhalten(); senden(.werk(zug)) },
                         werkzeug: $werkzeugOffen)
            hören(.werkzeug)
        }
        if let musik = blatt.musik {
            abschnitte(.auftrag)
            if !musik.ausgelassen {
                Label("Acht Schläge", systemImage: "music.note.list")
                    .font(.title2.bold()).accessibilityAddTraits(.isHeader)
                    .accessibilityFocused($fokus, equals: .klang).id(Ort.klang)
                    .accessibilityIdentifier("station-klang-anfang")
            }
            KlangrasterView(r: musik, code: s.code, zählweise: Klangraster.zählweise(s.code, s.motiv),
                            probe: klangprobe, lesen: klanglesen, senden: { schritt in anhalten(); senden(.musik(schritt)) },
                            spielen: spielen, stoppen: anhalten, meldung: meldung, fortsetzen: fortsetzung,
                            gewählteSpur: rasterSpur)
        }
        if let plan = blatt.plan {
            abschnitte(.auftrag)
            BewegungsfolgeView(plan: plan, senden: { aktion in anhalten(); senden(.planen(aktion)) }, hören: hören)
        }
        if s.code == "MA.2.C.2.d" { FaltbildView() }
        hilfsweg
    }

    @ViewBuilder private var hilfsweg: some View {
        if blatt.tipps > 0 {
            VStack(alignment: .leading, spacing: 10) {
                Text("Hilfe \(blatt.tipps) von 3").font(.headline)
                ForEach(0..<blatt.tipps, id: \.self) { i in Text(hilfen[i]) }
            }
            .padding(14)
            .background(.background, in: RoundedRectangle(cornerRadius: 14))
            .accessibilityElement(children: .combine)
            .accessibilityFocused($fokus, equals: .hilfe).id(Ort.hilfe)
            .accessibilityIdentifier("station-hilfe-\(blatt.tipps)")
            if s.fach != .mathematik {
                ForEach(1..<(blatt.tipps + 1), id: \.self) { i in abschnitte(.hilfe(i)) }
            }
        }
        if blatt.tipps < 3 {
            Button(["Einen Tipp holen", "Ersten Schritt zeigen", "Mit einem Lösungsweg vergleichen"][blatt.tipps]) {
                anhalten()
                senden(.hilfe(blatt.tipps + 1))
            }.accessibilityIdentifier("station-tipp")
        }
        if blatt.plan?.fertig != false && blatt.musik?.fertig != false && blatt.werk?.fertig != false {
            Button("Neue Frage zum Thema") {
                guard !forschungKorrigieren else { return }
                anhalten()
                senden(blatt.frageAufruf)
            }
            .buttonStyle(.borderedProminent).disabled(forschungKorrigieren)
            .accessibilityIdentifier("station-weiter")
            if forschungKorrigieren {
                Text("Prüfe zuerst den Hinweis bei deiner Notiz.")
            }
            Text(s.sportplanung ? "Der Plan und die nächste Frage zählen getrennt. Wie du dich bewegst, kann Chnobel nicht sehen." : "Deinen eigenen Weg besprichst du am besten mit jemandem. Chnobel prüft die nächste Frage.")
                .font(.callout)
        }
    }

    @ViewBuilder private var frage: some View {
        Text(blatt.fragestellung).font(.title2.bold()).accessibilityIdentifier("station-frage")
            .id(Ort.frage).accessibilityFocused($fokus, equals: .frage)
            .accessibilityLabel(Text(Reisekarte.sprechtext(blatt.fragestellung, fach: s.fach)))
        Lesefenster(text: blatt.fragestellung, fach: s.fach, ort: "station-frage", beimÖffnen: anhalten)
        if s.fach != .mathematik { abschnitte(.frage) }
        if blatt.auswahl {
            Text("Wähle eine Antwort").font(.headline).id(Ort.auswahl)
                .accessibilityFocused($fokus, equals: .auswahl)
            ForEach(blatt.antworten.indices, id: \.self) { i in
                Button { wahl = i } label: {
                    Label(blatt.antworten[i], systemImage: wahl == i ? "checkmark.circle.fill" : "circle")
                        .frame(minHeight: 44)
                }
                .accessibilityAddTraits(wahl == i ? .isSelected : [])
                .accessibilityLabel(Text(Reisekarte.sprechtext(
                    blatt.sprechfassung(.antwort(i)) ?? blatt.antworten[i], fach: s.fach)))
                .accessibilityIdentifier(blatt.antwortkennung(i))
                if s.fach != .mathematik { hören(.antwort(i)) }
            }
            Button("Wahl bestätigen") { if let wahl { anhalten(); senden(.abgeben(.wahl(wahl))) } }
                .disabled(wahl == nil).buttonStyle(.borderedProminent).accessibilityIdentifier("station-bestaetigen")
            Button("Wieder selbst schreiben") {
                anhalten()
                senden(.selbstSchreibenV1)
            }.accessibilityIdentifier("station-selbst-schreiben")
        } else {
            if blatt.nachAuswahl {
                Text("Die Auswahl war schon offen. Das steht später bei deiner Antwort.")
                    .font(.callout).accessibilityIdentifier("station-auswahl-gesehen")
            }
            if s.bruchfrage {
                Text("Schreibe einen Bruch mit Schrägstrich, zum Beispiel 2/5. Gleich grosse Anteile zählen gleich.")
            } else if s.hatKurzformen {
                Text("Antworte kurz. Ich kenne auch einzelne Buchstaben, Wörter oder Zahlen. Achte auf die Schreibweise.")
            } else {
            Text(s.zahlenfrage
                 ? "Schreibe nur die Zahl. Punkt und Komma trennen die Nachkommastellen."
                 : (s.forschen || s.sportplanung || s.musikstation || s.werkstation) ? "Antworte kurz. Ich kenne einige Antworten und prüfe den ganzen Text. Die Grossschreibung und der Punkt am Ende sind hier egal."
                 : "Du kannst eine kurze Antwort versuchen. Ich erkenne nur einzelne Formulierungen.")
            }
            TextField("Meine Antwort", text: $antwort, axis: .vertical)
                .textFieldStyle(.roundedBorder).focused($schreibt)
                .autocorrectionDisabled().textInputAutocapitalization(.never)
                .onChange(of: antwort) { unklar = nil }
                .accessibilityIdentifier("station-eingabe")
            Button("Antwort prüfen") {
                schreibt = false
                anhalten()
                switch s.vergleichen(antwort) {
                case .erkannt(let e):
                    unklar = nil
                    senden(.abgeben(e))
                case .offen(let hinweis):
                    unklar = hinweis
                    hinweisNummer += 1
                }
            }.disabled(antwort.isEmpty).buttonStyle(.borderedProminent)
                .accessibilityIdentifier("station-pruefen")
            if let unklar {
                Text(unklar.text)
                    .fixedSize(horizontal: false, vertical: true)
                    .id(Ort.unklar).accessibilityFocused($fokus, equals: .unklar)
                    .accessibilityIdentifier("station-offen")
            }
            Button("Zwei Antworten zur Wahl") {
                schreibt = false
                anhalten()
                senden(blatt.nachAuswahl ? .auswahlWiederZeigenV1 : .auswahlV2(vertauscht: Bool.random()))
            }.accessibilityIdentifier("station-optionen")
        }
        Button("Zurück zum Auftrag") { anhalten(); senden(.zurück) }.accessibilityIdentifier("station-zurueck")
    }

    @ViewBuilder private func einschätzung(_ b: Stationsjournal.Beleg) -> some View {
        if let wert = b.zweite.angabe {
            Text("Deine Einschätzung · " + wert.titel)
                .font(.headline).accessibilityIdentifier("station-zweitwahl")
        } else if journal.istAktuell(b.id) {
            Text("Wie ging es dir mit der zweiten Aufgabe?").font(.headline)
            Text("Deine Wahl ist freiwillig. Sie bleibt im Heft und erscheint im Bericht. Chnobel kann deinen Weg hier nicht prüfen.")
                .font(.callout)
            ForEach(Stationsjournal.Anwendung.allCases, id: \.self) { wert in
                Button(wert.titel) {
                    anhalten()
                    senden(.zweiteAngabe(wert))
                }.frame(minHeight: 44).accessibilityIdentifier("station-zweit-" + wert.rawValue)
            }
        } else {
            Text("Du siehst einen früheren Versuch. Du kannst hier vergleichen, aber keine Einschätzung mehr eintragen.")
        }
    }

    private func lernschritt(_ plan: Stationsjournal.Lernschritt, _ b: Stationsjournal.Beleg) -> some View {
        VStack(alignment: .leading, spacing: 9) {
            Label(b.passt ? "Dein nächster Schritt" : "Hilfe zur Kontrollfrage", systemImage: "signpost.right")
                .font(.headline).accessibilityAddTraits(.isHeader)
            Text(plan.grund).accessibilityIdentifier("station-weg-grund")
            if plan.auftrag != s.wechsel {
                Text(plan.auftrag).font(.body.bold()).accessibilityIdentifier("station-weg-auftrag")
            }
            if s.fremdsprache { nachhören("Nächster Schritt", plan.text) }
            if let hilfe = b.fragehilfe {
                Button {
                    anhalten()
                    frageVertieft.toggle()
                } label: {
                    Label(frageVertieft ? "Hilfe zuklappen" : "Noch eine Hilfe zur Frage",
                          systemImage: frageVertieft ? "chevron.up" : "lightbulb")
                        .frame(minHeight: 44)
                }
                .id(Ort.vertiefen).accessibilityFocused($fokus, equals: .vertiefen)
                .accessibilityIdentifier("station-fragehilfe")
                if frageVertieft {
                    let text = plan.weitereHilfe(hilfe)
                    Text(text).fixedSize(horizontal: false, vertical: true)
                        .id(Ort.fragehilfe).accessibilityFocused($fokus, equals: .fragehilfe)
                        .accessibilityIdentifier("station-fragehilfe-weg")
                    if s.fremdsprache { nachhören("Weitere Hilfe", text) }
                }
            }
            if journal.istAktuell(b.id) {
                TimelineView(.periodic(from: .now, by: 60)) { zeit in
                    termin(b.id, jetzt: Int64(zeit.date.timeIntervalSince1970))
                }
            }
        }
        .padding(14).frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.teal.opacity(0.12), in: RoundedRectangle(cornerRadius: 14))
    }

    @ViewBuilder private func termin(_ id: Stationsjournal.Kennung, jetzt: Int64) -> some View {
        if let ab = journal.termin(id.kanton, id.code, jetzt: jetzt) {
            let datum = Date(timeIntervalSince1970: TimeInterval(ab)).formatted(date: .abbreviated, time: .standard)
            let hinweis = ab <= jetzt ? "Du kannst die Frage jetzt wiederholen." : "Erneut ab " + datum
            Text(hinweis).font(.callout).accessibilityIdentifier("station-termin")
        } else {
            Text("Der Zeitpunkt ist unklar. Du kannst selbst entscheiden, wann du weiterübst.").font(.callout)
        }
    }

    @ViewBuilder private func einstieg(_ karte: Stationsjournal.Rückblick) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Button {
                anhalten()
                ideeOffen.toggle()
            } label: {
                Label(ideeOffen ? "Lernidee schliessen" : "Noch eine Idee anschauen",
                      systemImage: ideeOffen ? "chevron.up" : "lightbulb")
                    .frame(minHeight: 44)
            }
            .id(Ort.einstieg).accessibilityFocused($fokus, equals: .einstieg)
            .accessibilityIdentifier("station-idee-start")
            if ideeOffen {
                Text(karte.titel).font(.headline).accessibilityAddTraits(.isHeader)
                    .id(Ort.idee).accessibilityFocused($fokus, equals: .idee)
                    .accessibilityIdentifier("station-idee-titel")
                Text(karte.idee).accessibilityIdentifier("station-idee-wissen")
                Text(karte.ziel)
                Text(karte.impuls).font(.body.bold())
                Text("Du kannst es laut erklären oder zeichnen. Das wird hier nicht geprüft.").font(.callout)
                if s.fremdsprache {
                    nachhören("Lernidee", karte.text)
                } else {
                    Zielton(text: karte.text, fach: s.fach, freigegeben: true, kennung: "station-idee-ton") {}
                }
                Button("Zurück zu meinem Schritt") {
                    anhalten()
                    ideeOffen = false
                }.frame(minHeight: 44).accessibilityIdentifier("station-idee-zurueck")
            }
        }
        .padding(12).frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.indigo.opacity(0.09), in: RoundedRectangle(cornerRadius: 14))
    }

    private func zusatz(_ weg: Stationsplus) -> some View {
        Button {
            anhalten()
            schreibt = false
            schreibtEntwurf = false
            besuchen(weg)
        } label: {
            VStack(alignment: .leading, spacing: 6) {
                Label(weg.taste, systemImage: "book.pages").font(.headline)
                Text(weg.hinweis).font(.body).foregroundStyle(.primary)
            }
            .multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
        }.disabled(schreibtHeft).accessibilityIdentifier("station-plus-" + weg.kennung)
    }

    @ViewBuilder private func rückmeldung(_ b: Stationsjournal.Beleg) -> some View {
        Text(blatt.fragestellung).font(.headline)
        Label(b.ergebnis, systemImage: b.passt ? "checkmark.circle" : "magnifyingglass")
            .font(.title2.bold()).accessibilityIdentifier("station-ergebnis")
            .id(Ort.ergebnis).accessibilityFocused($fokus, equals: .ergebnis)
        Text(b.erklärung).accessibilityIdentifier("station-grund")
            .accessibilityLabel(Text(b.erklärungZumHören))
        if let anderer = b.andererVorschlag {
            Text("Der andere Vorschlag lautet «" + anderer + "».")
                .accessibilityIdentifier("station-andere-antwort")
                .accessibilityLabel(Text("Der andere Vorschlag lautet «" + (b.andererVorschlagZumHören ?? anderer) + "»."))
        }
        if !b.passt, let plan = journal.nächsterSchritt(b.id) {
            lernschritt(plan, b)
        }
        if let werk = b.blatt.werk {
            Text("Getrennt davon · deine Mappe").font(.headline)
            Text(werk.bericht).accessibilityIdentifier("werk-bericht")
            WerkspurView(werk: werk, rückblick: true, senden: { _ in }, werkzeug: $werkzeugOffen)
        }
        if let musik = b.blatt.musik {
            Text("Getrennt davon · deine Musik").font(.headline)
            Text(musik.bericht).accessibilityIdentifier("klang-bericht")
            if musik.letzter != nil {
                KlangrasterView(r: musik, code: s.code, zählweise: Klangraster.zählweise(s.code, s.motiv),
                                probe: klangprobe, lesen: klanglesen, senden: { _ in }, spielen: spielen, stoppen: anhalten,
                                meldung: meldung, rückblick: true)
            }
        }
        if let plan = b.blatt.plan {
            Text("Getrennt davon · dein Plan").font(.headline)
            Text(plan.bericht).accessibilityIdentifier("plan-bericht")
        }
        if s.fremdsprache {
            nachhören("Rückmeldung", teile: b.hörbareRückmeldeteile)
            Button("Passende Antwort hören") {
                nachspielen(b.passendeAntwortZumHören, s.zielsprache == true ? s.fach : .deutsch)
            }
        }
        DisclosureGroup("Den ursprünglichen Auftrag vergleichen") {
            if let impuls = s.impuls { Text(impuls).italic() }
            if let spur = s.befund { Text(spur) }
            Text(s.auftrag)
            Text(s.beispiel)
        }
        Divider()
        Text("In einer anderen Situation").font(.title2.bold())
            .id(Ort.zweitauftrag).accessibilityFocused($fokus, equals: .zweitauftrag)
            .accessibilityAddTraits(.isHeader)
        Text(s.wechsel)
        if s.fremdsprache { nachhören("Zweite Aufgabe", s.wechsel) }
        if zeigen {
            if s.fremdsprache { nachhören("Kontrolle", s.pruefen) }
            Text(s.pruefen).id(Ort.wechsel).accessibilityFocused($fokus, equals: .wechsel)
                .accessibilityIdentifier("station-kontrolle")
        } else {
            if journal.istAktuell(b.id) {
                Button {
                    anhalten()
                    neuerEntwurf()
                    senden(.eigenwegV1(.zuerst, .beginnen))
                } label: {
                    Label("Zweite Aufgabe selbst versuchen", systemImage: "square.and.pencil")
                }
                .buttonStyle(.borderedProminent).disabled(schreibtHeft)
                .accessibilityIdentifier("station-eigen-start")
                Text("Du kannst über Weiterlernen zurückkommen. Deine Skizze und dein Text bleiben nur auf dem offenen Blatt.")
                    .font(.callout)
            }
            Button("Selbst vergleichen") {
                anhalten()
                if journal.istAktuell(b.id) { senden(.zweiteÖffnen) }
                else { archivVergleich = true }
            }.accessibilityIdentifier("station-vergleich")
        }
        if zeigen {
            if b.erneuterWeg != nil {
                ForEach(b.einschätzungen, id: \.self) { text in
                    Text(text).font(.headline)
                }
            } else if b.ersterWeg?.fertig == true && b.zweite.angabe == nil {
                Text("Verglichen ohne eigene Einschätzung.").accessibilityIdentifier("station-eigen-fertig")
            } else {
                einschätzung(b)
            }
            if let rat = b.zweiteHilfe {
                Label(rat, systemImage: "lightbulb")
                    .accessibilityIdentifier("station-wechselhilfe")
                if s.fremdsprache { nachhören("Hilfe zur zweiten Aufgabe", rat) }
            }
            if let erneut = b.erneuterWeg {
                Text(erneut.bericht).accessibilityIdentifier("station-erneut-bericht")
            }
            if journal.istAktuell(b.id) {
                TimelineView(.periodic(from: .now, by: 60)) { takt in
                    let jetzt = Int64(takt.date.timeIntervalSince1970)
                    if let ab = journal.zweittermin(b.id, jetzt: jetzt) {
                        if ab <= jetzt {
                            Button("Zweite Aufgabe noch einmal ohne Lösung versuchen") {
                                anhalten()
                                neuerEntwurf()
                                senden(.eigenwegV1(.nachPause, .beginnen))
                            }.disabled(schreibtHeft).accessibilityIdentifier("station-eigen-erneut")
                        } else {
                            Text("Zweite Aufgabe wieder ab " + Date(timeIntervalSince1970: TimeInterval(ab))
                                .formatted(date: .abbreviated, time: .standard)).font(.callout)
                                .accessibilityIdentifier("station-zweittermin")
                        }
                    }
                }
            }
        }
        if b.passt, let plan = journal.nächsterSchritt(b.id) {
            lernschritt(plan, b)
        }
        if let angebot {
            VStack(alignment: .leading, spacing: 10) {
                Text("Noch einmal anders").font(.headline).accessibilityAddTraits(.isHeader)
                Text(angebot.grund)
                Text(angebot.verbindung)
                Button {
                    anhalten()
                    schreibt = false
                    schreibtEntwurf = false
                    ausprobieren(angebot)
                } label: {
                    Label(angebot.taste, systemImage: "square.on.square")
                        .multilineTextAlignment(.leading)
                        .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                }
                .disabled(schreibtHeft).accessibilityIdentifier("station-denkangebot")
                Text("Du kommst danach zu diesem Blatt zurück. Deine Antwort bleibt hier.")
                    .font(.callout)
            }.padding(14).background(.indigo.opacity(0.08), in: RoundedRectangle(cornerRadius: 14))
        }
        if let erster = wege.first {
            VStack(alignment: .leading, spacing: 10) {
                Text("Weiterüben").font(.title3.bold()).accessibilityAddTraits(.isHeader)
                zusatz(erster)
                if journal.istAktuell(b.id), !nurSichern, !ungesichert,
                   let karte = Erklärkarte.zurAntwort(s, id: b.id, wege: wege) {
                    Erklärknopf(karte: karte, kennung: "versuch-erklaeren") {
                        anhalten()
                        schreibt = false
                        schreibtEntwurf = false
                    }
                    .id(b.id)
                    .disabled(schreibtHeft)
                    Text("Die Karte ist zum Ausprobieren. Dabei bleibt deine Antwort gleich.")
                        .font(.callout)
                }
                if wege.count > 1 {
                    DisclosureGroup("Weitere Übungen") {
                        ForEach(wege.dropFirst()) { weg in zusatz(weg) }
                    }.accessibilityIdentifier("station-plus-mehr")
                }
                Text("Du kommst danach zu dieser Antwort zurück. Schritte aus der Übung stehen getrennt im Heft.")
                    .font(.callout)
            }.padding(14).background(.blue.opacity(0.08), in: RoundedRectangle(cornerRadius: 14))
        }
        if s.fach == .mathematik, !nurSichern, !ungesichert, let q = Zahlenauftrag.finden(s.code) {
            Button {
                anhalten()
                schreibt = false
                schreibtEntwurf = false
                zahlen(q)
            } label: {
                Label("Neue Frage · Zahl selbst finden", systemImage: "number.square")
                    .multilineTextAlignment(.leading).frame(minHeight: 48)
            }
            .disabled(schreibtHeft)
            .accessibilityIdentifier("station-zahlenaufgabe")
            Text("Diese Aufgabe hat einen eigenen Eintrag im Heft. Die erste Antwort bleibt bestehen.").font(.callout)
        }
        let idee = journal.rückblick(b.id)
        if let idee {
            einstieg(idee)
        }
        if let nachbar, idee == nil || nachbar.code == idee?.code {
            Button("Zum selben Thema · " + nachbar.titel) { öffnen(nachbar) }
                .buttonStyle(.borderedProminent).accessibilityIdentifier("station-nachbar")
        }
        Button("Bekannte Frage erneut üben") { öffnen(s) }.accessibilityIdentifier("station-erneut")
    }
}

extension Stationsblatt {
    @ViewBuilder fileprivate var sprechleiste: some View {
        if geprüft && stimmenID == nil {
            Text("Hier fehlt die deutsche Stimme. Du kannst den Text öffnen oder dir von jemandem vorlesen lassen.").font(.callout)
        }
        if geprüft && s.fremdsprache && zielspracheID == nil {
            Text("Die Stimme für " + s.fach.titel + " fehlt. Lies mit oder bitte jemanden, dir vorzulesen.").font(.callout)
        }
        if rasterSpur == nil && (geplant != nil || !meldung.isEmpty) {
            Button("Ton stoppen") { anhalten() }.accessibilityIdentifier("station-ton-stopp")
            if !meldung.isEmpty {
                Text(meldung).font(.callout).accessibilityIdentifier("station-ton-status")
            }
        }
    }

    fileprivate func spielen(_ spur: Klangraster.Spur?, _ schnell: Bool, _ variante: Bool) {
        guard phase == .active, let r = blatt.musik, !blatt.prüft || beleg != nil else { return }
        anhalten()
        meldung = "Ton wird vorbereitet …"
        if beleg == nil { rasterSpur = spur }
        ton.spielen({
            if let spur { return r.klang(spur) }
            return (variante ? r.variantenklang(schnell: schnell) : r.eigenklang(schnell: schnell)) ?? Data()
        }, gestartet: {
            guard phase == .active else { return }
            klanglauf = UUID()
            meldung = "Wiedergabe gestartet."
            if beleg == nil, let spur, !r.starts.contains(spur) { senden(.musik(.gestartet(spur))) }
        }, fehlt: {
            meldung = "Der Ton konnte nicht starten. Öffne die Zeichen, um die Folgen anzuschauen."
        })
    }

    private var darfVergleichen: Bool {
        phase == .active && !nurSichern && blatt.musik?.letzter != nil && (!blatt.prüft || beleg != nil)
    }

    private func klangprobe(_ frage: Klangfrage, _ zweite: Bool) {
        guard darfVergleichen, blatt.musik?.klangfragen.contains(frage) == true else { return }
        anhalten()
        meldung = "Ton wird vorbereitet …"
        ton.spielen({ frage.klang(zweite: zweite) }, gestartet: {
            guard darfVergleichen else { return }
            klanglauf = UUID()
            let teil = frage.teil == 1 ? "Erste Hälfte" : "Zweite Hälfte"
            meldung = teil + (zweite ? " · Zweite Folge läuft." : " · Erste Folge läuft.")
        }, fehlt: { meldung = "Der Ton fehlt. Öffne die Zeichen zum Vergleichen." })
    }

    private func klanglesen(_ text: String) {
        guard darfVergleichen else { return }
        anhalten()
        guard let id = stimmenID else { meldung = "Deutsche Stimme fehlt. Lies den Text mit."; return }
        meldung = "Bereite die Stimme vor …"
        ton.sprich(text, stimmenID: id, gestartet: {
            guard darfVergleichen else { return }
            klanglauf = UUID()
            meldung = "Die Stimme liest vor."
        }, fehlt: { meldung = "Die Stimme fehlt. Lies den Text mit." })
    }

    private func spurVorlesen(_ probe: Spurvergleich?) {
        anhalten()
        guard phase == .active, beleg == nil, !nurSichern, let probe,
              let text = probe.lesetext(blatt) else { return }
        guard let id = stimmenID else { meldung = "Deutsche Stimme fehlt. Lies den Text mit."; return }
        meldung = "Ton wird vorbereitet …"
        ton.sprich(text, stimmenID: id, gestartet: {
            guard phase == .active, beleg == nil, !nurSichern, probe.passt(blatt) else { return }
            klanglauf = UUID()
            meldung = "Ton gestartet"
        }, fehlt: { meldung = "Der Ton konnte nicht starten." })
    }

    fileprivate func anhalten() {
        guard s.fach != .mathematik else { return }
        klanglauf = nil
        geplant = nil
        rasterSpur = nil
        meldung = ""
        ton.stoppe()
    }

    @ViewBuilder fileprivate func abschnitte(_ p: Stationsstimme.Passage) -> some View {
        let teile = blatt.teile(p)
        if teile.isEmpty { hören(p.ziel) }
        else {
            DisclosureGroup(p.ziel.titel + " in Teilen hören") {
                ForEach(teile.indices, id: \.self) { i in
                    hören(.abschnitt(p, i))
                    Text(teile[i].text).environment(\.locale, teile[i].fach.sprachort)
                }
            }.accessibilityIdentifier("station-teile-" + p.ziel.titel)
        }
    }

    fileprivate func nachhören(_ titel: String, _ text: String) -> some View {
        nachhören(titel, teile: Sprachstück.anweisung(text, fach: s.fach))
    }

    fileprivate func nachhören(_ titel: String, teile: [Sprachstück]) -> some View {
        DisclosureGroup(titel + " hören") {
            ForEach(teile.indices, id: \.self) { i in
                Button { nachspielen(teile[i].text, teile[i].fach) } label: {
                    Label("Teil \(i + 1) · " + teile[i].fach.titel, systemImage: "speaker.wave.2")
                }
            }
        }
    }

    fileprivate func nachspielen(_ text: String, _ fach: Reisefach) {
        guard phase == .active, beleg != nil else { return }
        anhalten()
        guard let id = fach == .deutsch ? stimmenID : zielspracheID else { meldung = "Keine passende Stimme"; return }
        meldung = "Bereite den Ton vor …"
        ton.sprich(text, stimmenID: id, gestartet: {
            klanglauf = UUID()
            meldung = "Ton gestartet"
        }, fehlt: { meldung = "Ton fehlt" })
    }

    fileprivate func hören(_ ziel: Stationsstimme.Ziel) -> some View {
        let titel = ziel == .vorlage && s.hörtext ? "Hörtext" : (ziel == .vorlage && s.forschen ? "Startfrage" : ziel.titel)
        return Button {
            guard phase == .active, beleg == nil, blatt.vorlesetext(ziel) != nil else { return }
            schreibt = false
            anhalten()
            geplant = blatt.stimme.nummer + 1
            meldung = "Bereite den Ton vor …"
            senden(.anfragen(ziel))
        } label: {
            let fach = blatt.passage(ziel)?.fach ?? .deutsch
            Label(titel + " hören" + (s.fremdsprache ? " · " + fach.titel : ""), systemImage: "speaker.wave.2")
        }.disabled(!geprüft).accessibilityIdentifier("station-ton-" + titel)
    }

    /// Erst nach dem Speichern der Anfrage starten. Beim erneuten Öffnen
    /// führt ein alter Journalstand nie von sich aus zur Tonwiedergabe.
    fileprivate func starteTon() {
        guard let nr = geplant, nr == blatt.stimme.nummer, let ziel = blatt.stimme.wartet,
              let text = blatt.sprechfassung(ziel), phase == .active, beleg == nil else { return }
        let fremd = blatt.passage(ziel)?.fach != .deutsch
        guard let id = fremd ? zielspracheID : stimmenID else { tonantwort(nr, .keineStimme); return }
        ton.sprich(text, stimmenID: id, gestartet: { tonantwort(nr, .gestartet) },
                   fehlt: { tonantwort(nr, .ausfall) })
    }

    fileprivate func tonantwort(_ nr: Int, _ status: Stationsstimme.Status) {
        guard geplant == nr, phase == .active else { return }
        geplant = nil
        meldung = status.text
        if status == .gestartet { klanglauf = UUID() }
        senden(.rückmeldung(nr, status))
    }

    @ViewBuilder fileprivate func vorlage(_ impuls: String) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Label(s.hörtext ? "Zum Zuhören" : "Dein Text", systemImage: s.hörtext ? "ear" : "text.book.closed")
                .font(.headline)
            hören(.vorlage)
            if s.hörtext && !blatt.lesefassung {
                Button("Zum Mitlesen öffnen") {
                    anhalten()
                    senden(.lesefassung)
                }.accessibilityIdentifier("station-mitlesen")
                Text("Du kannst den Text auch lesen. Das Heft merkt sich, ob du ihn aufklappst.").font(.callout)
            } else {
                if s.fremdsprache { Sprachbilder(code: s.code) } else { Stationsbild(code: s.code) }
                Text(impuls)
                    .font(leselupe ? .title : .title3)
                    .tracking(leselupe ? 1.1 : 0).lineSpacing(leselupe ? 11 : 5)
                    .fixedSize(horizontal: false, vertical: true)
                    .environment(\.locale, s.fach.sprachort)
                    .accessibilityIdentifier("station-vorlage")
                Toggle("Grössere Schrift und mehr Abstand", isOn: $leselupe)
                    .accessibilityIdentifier("station-lupe")
            }
        }.frame(maxWidth: .infinity, alignment: .leading).padding(14)
            .background(.background, in: RoundedRectangle(cornerRadius: 15))
    }
}

@MainActor
private extension Stationsblatt {
    typealias Arbeitsblatt = Stationsjournal.Beleg.Eigenblatt

    func eintragen(_ arbeit: Arbeitsblatt, _ zug: Stationsjournal.Eigenzug) {
        guard phase == .active else { return }
        anhalten()
        senden(.eigenwegV1(arbeit.weg.abruf, zug))
    }

    func eigeneSeite(_ arbeit: Arbeitsblatt) -> some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text(s.titel).font(.headline)
                    Text(arbeit.titel).font(.title.bold()).accessibilityAddTraits(.isHeader)
                        .id(Ort.zweitauftrag).accessibilityFocused($fokus, equals: .zweitauftrag)
                        .accessibilityIdentifier("eigen-titel")
                    if let begleitung = arbeit.begleitung {
                        Label(begleitung, systemImage: "person.2").font(.callout.bold())
                    }
                    Text(arbeit.auftrag).font(.title3)
                        .accessibilityLabel(Text(Reisekarte.sprechtext(arbeit.auftrag, fach: s.fach)))
                        .accessibilityIdentifier("eigen-auftrag")
                    Lesefenster(text: arbeit.auftrag, fach: s.fach, ort: "eigen-auftrag", beimÖffnen: anhalten)
                    if s.fremdsprache || s.musikstation {
                        sprechleiste
                        nachhören("Dieses Blatt", teile: arbeit.sprechfolge)
                    } else {
                        Zielton(text: arbeit.vorlesen, fach: s.fach, freigegeben: true, kennung: "eigen-ton") {}
                    }
                    ausgang(arbeit)
                    eigenerVersuch(arbeit)
                    if let kontrolle = arbeit.kontrolle {
                        eigenerVergleich(arbeit, kontrolle)
                    }
                }
                .buttonStyle(.bordered).controlSize(.large)
                .frame(maxWidth: 680, alignment: .leading).padding(20).frame(maxWidth: .infinity)
            }
            .background(Color(uiColor: .systemGroupedBackground))
            .scrollDismissesKeyboard(.interactively)
            .task {
                if s.fremdsprache {
                    let ziel = await ton.stimme(für: s.fach.sprachstimmen)
                    guard !Task.isCancelled else { return }
                    zielspracheID = ziel
                }
                if s.fremdsprache || s.musikstation {
                    let id = await ton.stimme(für: ["de-CH", "de-DE"])
                    if !Task.isCancelled { stimmenID = id; geprüft = true }
                }
            }
            .onAppear { gehe(arbeit.kontrolle == nil ? .zweitauftrag : .wechsel, proxy) }
            .onChange(of: arbeit.kontrolle) { if arbeit.kontrolle != nil { gehe(.wechsel, proxy) } }
            .onChange(of: arbeit.weg.hilfen) { gehe(.hilfe, proxy) }
            .onChange(of: arbeit.weg.mitVorlage) { gehe(.material, proxy) }
            .onChange(of: arbeit.weg.form) { gehe(.auswahl, proxy) }
            .onDisappear { anhalten() }
        }
    }

    @ViewBuilder func ausgang(_ arbeit: Arbeitsblatt) -> some View {
        if arbeit.weg.mitVorlage {
            VStack(alignment: .leading, spacing: 9) {
                Text("Das war die erste Aufgabe").font(.headline)
                    .id(Ort.material).accessibilityFocused($fokus, equals: .material)
                    .accessibilityIdentifier("eigen-ausgang")
                if s.fremdsprache { Sprachbilder(code: s.code) }
                if s.fach == .deutsch { Stationsbild(code: s.code) }
                ForEach(arbeit.ausgang.indices, id: \.self) { i in
                    Text(arbeit.ausgang[i]).accessibilityIdentifier("eigen-vorlage-\(i)")
                }
                if let töne = blatt.musik?.zeichenNachVergleich {
                    Text(töne).accessibilityIdentifier("eigen-toene")
                    Button("Tonzeichen vorlesen") { nachspielen(töne, .deutsch) }
                        .frame(minHeight: 44).accessibilityIdentifier("eigen-tonzeichen")
                    Button("Tonfolge anhören") { spielen(.vorlage, false, false) }
                        .accessibilityIdentifier("eigen-klang")
                    Button("Ton stoppen") { anhalten() }
                }
            }
            .padding(14).frame(maxWidth: .infinity, alignment: .leading)
            .background(.background, in: RoundedRectangle(cornerRadius: 14))
        } else if arbeit.weg.form == nil {
            Button(arbeit.weg.hilfen == 2 ? "Erste Aufgabe mit Erklärung ansehen" : "Erste Aufgabe ansehen") {
                eintragen(arbeit, .vorlage)
            }
                .accessibilityIdentifier("eigen-vorlage")
        }
        if !arbeit.hilfen.isEmpty {
            VStack(alignment: .leading, spacing: 8) {
                Text("Deine Hilfen").font(.headline)
                    .id(Ort.hilfe).accessibilityFocused($fokus, equals: .hilfe)
                ForEach(arbeit.hilfen.indices, id: \.self) { i in
                    Text(arbeit.hilfen[i]).accessibilityIdentifier("eigen-hilfe-\(i + 1)")
                }
            }
            .padding(14).frame(maxWidth: .infinity, alignment: .leading)
            .background(.teal.opacity(0.12), in: RoundedRectangle(cornerRadius: 14))
        }
        if arbeit.hilfen.count < 2 && arbeit.weg.form == nil {
            let zweiteHilfe = arbeit.weg.mitVorlage ? "Schritt und Erklärung zur ersten Aufgabe zeigen" : "Einen Schritt ausprobieren"
            Button(arbeit.hilfen.isEmpty ? "Einen Tipp holen" : zweiteHilfe) {
                eintragen(arbeit, .hilfe(arbeit.hilfen.count + 1))
            }.accessibilityIdentifier("eigen-tipp")
        }
    }

    @ViewBuilder func eigenerVersuch(_ arbeit: Arbeitsblatt) -> some View {
        let entscheid = arbeit.weg.form
        if entscheid == nil || (entscheid == .entwurf && eigenerEntwurf.hatInhalt) {
            Text("Nur deine Wahl und die geöffneten Hilfen bleiben im Heft. Beim Verlassen oder im Hintergrund verschwinden Text und Zeichnung. Es gibt keine Aufnahme.")
                .font(.callout)
            Lernentwurf(notiz: $eigenerEntwurf, mitSchreibknopf: false, schreibgeschützt: entscheid != nil,
                        tastatur: $schreibtEntwurf)
                .id(entwurfNummer)
        }
        if let entscheid {
            Text(entscheid.meldung).font(.headline)
                .id(Ort.auswahl).accessibilityFocused($fokus, equals: .auswahl)
                .accessibilityIdentifier("eigen-form")
            if entscheid == .entwurf && !eigenerEntwurf.hatInhalt {
                Text("Dein Entwurf wurde nicht gespeichert. Du kannst deinen Weg auf Papier noch einmal zeigen.")
                    .accessibilityIdentifier("eigen-fluechtig")
            }
            if arbeit.kontrolle == nil {
                Button("Vergleich öffnen") { eintragen(arbeit, .vergleichen) }
                    .buttonStyle(.borderedProminent).accessibilityIdentifier("eigen-vergleichen")
            }
        } else {
            Text("Wie möchtest du weitergehen?").font(.headline).accessibilityAddTraits(.isHeader)
            ForEach(Stationsjournal.Arbeitsform.allCases, id: \.self) { art in
                Button(art.titel) { eintragen(arbeit, .festhalten(art)) }
                    .disabled(art == .entwurf && !eigenerEntwurf.hatInhalt)
                    .frame(minHeight: 44).accessibilityIdentifier("eigen-wahl-" + art.rawValue)
            }
        }
    }

    @ViewBuilder func eigenerVergleich(_ arbeit: Arbeitsblatt, _ kontrolle: String) -> some View {
        Divider()
        Text("Vergleiche deinen Weg").font(.title2.bold())
            .id(Ort.wechsel).accessibilityFocused($fokus, equals: .wechsel)
            .accessibilityAddTraits(.isHeader)
        Text(kontrolle).accessibilityIdentifier("eigen-kontrolle")
        Lesefenster(text: kontrolle, fach: s.fach, ort: "eigen-vergleich", beimÖffnen: anhalten)
        if s.fremdsprache || s.musikstation { nachhören("Vergleich", kontrolle) }
        Text("Das ist deine Einschätzung. Chnobel bewertet deinen Weg hier nicht. Deine Wahl erscheint im Bericht.")
            .font(.callout)
        if !arbeit.weg.angaben.isEmpty {
            ForEach(arbeit.weg.angaben, id: \.self) { wert in
                Button(wert.titel) { eintragen(arbeit, .einschätzen(wert)) }
                    .frame(minHeight: 44).accessibilityIdentifier("eigen-angabe-" + wert.rawValue)
            }
        }
        Button("Ohne Einschätzung abschliessen") { eintragen(arbeit, .ohneAngabe) }
            .accessibilityIdentifier("eigen-fertig")
    }
}

@MainActor
private struct Zusatzblatt: View {
    let ziel: Stationsplus
    let s: Lernstation
    let heft: Lernreise
    let verfügbar: Bool
    let beschäftigt: Bool
    let senden: (Lernreise.Aktion) -> Void
    @Environment(\.dismiss) private var zurück
    @Environment(\.scenePhase) private var phase
    @State private var satz: Satzrunde?
    @State private var fallnummer: Forscherjournal.Kennung?
    @State private var verwerfen = false

    private var ort: Reisekanton { ziel.von.kanton }
    private var bereit: Bool { verfügbar && !beschäftigt && phase == .active }

    private func eintragen(_ inhalt: Sprachjournal.Inhalt) {
        guard bereit else { return }
        switch (aktuellerWeg, inhalt) {
        case (.wort(let r), .karte(let code, let seite, _)) where code == s.code && r == seite: break
        case (.satz, .satzV1(let code, let n, _)) where code == s.code && n == satz?.nummer: break
        default: return
        }
        senden(.spracheV1(ort, s.klasse, heft.sprache.einträge.count + 1, inhalt))
    }

    var body: some View {
        NavigationStack {
            inhalt
                .navigationBarTitleDisplayMode(.inline)
                .safeAreaInset(edge: .bottom) {
                    if !verfügbar {
                        Text("Schritt nicht bestätigt. Öffne die Lernreise erneut und prüfe deinen Stand.")
                            .font(.callout.bold()).padding().background(.regularMaterial)
                    }
                }
        }
        .disabled(beschäftigt)
        .interactiveDismissDisabled(beschäftigt || (!verfügbar && ziel.weg == .paar))
        .alert("Blatt schliessen?", isPresented: $verwerfen) {
            Button("Hier bleiben", role: .cancel) {}
            Button("Verwerfen", role: .destructive) { zurück() }
        } message: {
            Text("Beim Schliessen verschwinden die Eingaben dieses Blatts.")
        }
        .privacySensitive()
        .writingToolsBehavior(.disabled)
        .accessibilityHidden(phase != .active)
        .overlay { if phase != .active { Color(uiColor: .systemBackground).ignoresSafeArea() } }
    }

    @ToolbarContentBuilder private var rückweg: some ToolbarContent {
        ToolbarItem(placement: .cancellationAction) {
            Button("Zur Station") {
                if !verfügbar && ziel.weg == .paar { verwerfen = true }
                else { zurück() }
            }.accessibilityIdentifier("station-plus-zurueck")
        }
    }

    private var aktuellerWeg: Stationsplus.Weg {
        if case .wort = ziel.weg, satz != nil { return .satz }
        return ziel.weg
    }

    @ViewBuilder private var inhalt: some View {
        switch aktuellerWeg {
        case .fallprobe:
            Fallseite(s: s, heft: heft, bereit: bereit, senden: senden)
                .navigationTitle("Neuer Fall").toolbar { rückweg }
        case .paar:
            if let paar = s.aufgabenpaar {
                AufgabenpaarView(s: s, inhalt: paar, journal: s.fach == .deutsch ? heft.deutschjournal : heft.mathejournal,
                                 k: ort, verfügbar: verfügbar, senden: senden)
                    .navigationTitle("Zwei Aufgaben").toolbar { rückweg }
            }
        case .wort(let seite):
            Wortblatt(s: s, richtung: seite, journal: heft.sprache, ort: ort, klasse: s.klasse,
                      bereit: bereit, eintragen: eintragen, zurück: { zurück() }, weiter: {
                guard bereit, heft.zusatzwege(ziel.von).contains(where: { $0.weg == .satz }) else { return }
                satz = heft.sprache.satzbeginn(s)
            }, ausStation: true)
                .navigationTitle("Wortkarte")
        case .satz:
            Group {
                if let satz {
                    Satzblatt(s: s, start: satz, journal: heft.sprache, ort: ort, klasse: s.klasse,
                              bereit: bereit, ausStation: true, eintragen: eintragen) { neu in
                        if let neu { self.satz = neu } else { zurück() }
                    }.id(satz.nummer)
                } else { ProgressView("Satz vorbereiten …") }
            }.onAppear { if satz == nil { satz = heft.sprache.satzbeginn(s) } }
                .navigationTitle("Sätze bauen")
        case .spur(let id):
            let nr = fallnummer ?? heft.forschen.einstieg(ort, id)
            if let b = heft.forschen.blatt(nr), b.runde.fall.code == s.code {
                ForscherView(blatt: b, journal: heft.forschen, senden: { zug in
                    guard bereit else { return }
                    fallnummer = nr
                    senden(.forschenV1(nr, b.schritte + 1, zug))
                }, erneut: { fallnummer = heft.forschen.einstieg(ort, id) })
                    .id(nr).disabled(!verfügbar).toolbar { rückweg }
            }
        case .kurz(let id):
            if let w = Tagesweg.finden(id, ort: ort), w.station == s {
                FreifrageView(frage: w.frage, ort: ort, protokoll: heft.freiheft,
                              beschäftigt: beschäftigt, verfügbar: verfügbar) { nr, zug in
                    guard bereit, nr.ort == ort, nr.ziel == id else { return }
                    senden(.freiversuchV1(nr, zug))
                }
            }
        }
    }
}

@MainActor
private struct Paarauswahl: View {
    let liste: [Lernstation]
    let journal: Paarjournal
    let k: Reisekanton
    let jetzt: Int64
    let öffnen: (String) -> Void

    var body: some View {
        let offen = liste.filter { journal.blatt(k, $0.code) != nil }
        let fällig = liste.filter { journal.fällig(k, $0.code, jetzt: jetzt) }.sorted {
            (journal.termin(k, $0.code, jetzt: jetzt) ?? 0) < (journal.termin(k, $1.code, jetzt: jetzt) ?? 0)
        }
        let andere = liste.filter { journal.blatt(k, $0.code) == nil && !journal.fällig(k, $0.code, jetzt: jetzt) }
        gruppe("Hier warst du", offen)
        gruppe("Nach der Pause", fällig)
        ForEach(Set(andere.map(\.bereich)).sorted(), id: \.self) { name in
            gruppe(name, andere.filter { $0.bereich == name })
        }
    }

    @ViewBuilder private func gruppe(_ titel: String, _ reihe: [Lernstation]) -> some View {
        if !reihe.isEmpty {
            Section(titel) {
                ForEach(reihe) { s in
                    if let b = s.aufgabenpaar {
                        Button { öffnen(s.code) } label: {
                            VStack(alignment: .leading, spacing: 8) {
                                Text(b.ziel).font(.headline)
                                Text(s.code + " · " + s.titel).font(.callout).foregroundStyle(.secondary)
                                if let alt = journal.blatt(k, s.code) { Text(alt.hinweis) }
                                else if let termin = journal.termin(k, s.code, jetzt: jetzt) {
                                    Text(termin <= jetzt ? "Noch einmal lösen" : "Noch einmal ab " +
                                        Date(timeIntervalSince1970: TimeInterval(termin)).formatted(date: .abbreviated, time: .standard))
                                }
                            }.frame(minHeight: 44).padding(.vertical, 6)
                        }.accessibilityIdentifier((s.fach == .deutsch ? "deutschpaar-" : "mathepaar-") + s.code)
                    } else { Text("Aufgaben zu " + s.code + " konnten nicht geladen werden.") }
                }
            }
        }
    }
}

@MainActor
private struct Speicherwarnung: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("Schritt nicht bestätigt", systemImage: "exclamationmark.triangle").font(.headline)
            Text("Du kannst deine Eingabe noch ansehen und abschreiben. Beim Schliessen verschwindet sie. Öffne die Lernreise erneut und prüfe deinen Stand.")
        }.padding().background(.orange.opacity(0.12), in: RoundedRectangle(cornerRadius: 14))
            .accessibilityElement(children: .combine).accessibilityIdentifier("station-speicherwarnung")
    }
}

@MainActor
private struct AufgabenpaarView: View {
    @State private var notiz = Lernnotiz()
    let s: Lernstation
    let inhalt: any Aufgabenpaar
    let journal: Paarjournal
    private var präfix: String { s.fach == .deutsch ? "deutschpaar-" : "mathepaar-" }
    private func paarSchritt(_ id: Paarjournal.Kennung, _ zug: Paarjournal.Schritt) {
        guard verfügbar else { return }
        senden(s.fach == .deutsch ? .deutschpaarV1(id, zug) : .mathepaarV1(id, zug))
    }
    let k: Reisekanton
    var verfügbar = true
    let senden: (Lernreise.Aktion) -> Void
    @AccessibilityFocusState private var fokus: String?

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    Text(inhalt.ziel).font(.title2.bold()).accessibilityAddTraits(.isHeader)
                        .accessibilityFocused($fokus, equals: "anfang").id("anfang")
                    Text(s.bereich + " · " + s.code).font(.callout).foregroundStyle(.secondary)
                    if !verfügbar {
                        Speicherwarnung()
                        if notiz.hatInhalt {
                            Lernentwurf(notiz: $notiz, mitSchreibknopf: false, schreibgeschützt: true)
                        }
                    } else if let b = journal.blatt(k, s.code) {
                        arbeit(b)
                    } else {
                        einstieg
                    }
                }.buttonStyle(.bordered).controlSize(.large)
                    .frame(maxWidth: 680, alignment: .leading).padding()
                    .frame(maxWidth: .infinity)
            }.scrollDismissesKeyboard(.interactively)
                .onChange(of: journal.blatt(k, s.code)) { alt, neu in
                    var ziel = "anfang"
                    if alt?.id.nummer != neu?.id.nummer || (alt?.zweite == nil) != (neu?.zweite == nil) {
                        notiz = Lernnotiz()
                    }
                    if let neu, alt?.id.nummer == neu.id.nummer, (alt?.zweite == nil) == (neu.zweite == nil) {
                        let wahl = neu.aktuell.versuch != nil && (!neu.aktuell.verglichen ||
                            (neu.erste.blick != nil && neu.zweite == nil))
                        if alt?.aktuell.lesefassung == false && neu.aktuell.lesefassung {
                            ziel = "vorlage"
                        } else if alt?.aktuell.hörwunsch != neu.aktuell.hörwunsch {
                            return
                        } else {
                            ziel = wahl ? "wahl" : "text-\(neu.texte(inhalt).count - 1)"
                        }
                    }
                    proxy.scrollTo(ziel, anchor: .top)
                    fokus = ziel
                }
        }
    }

    @ViewBuilder private var einstieg: some View {
        if let alt = journal.letzter(k, s.code) {
            Text("Beide Wege verglichen").font(.headline).accessibilityIdentifier(präfix + "fertig")
            Text(alt.rückblick)
            if let t = journal.termin(k, s.code, jetzt: Int64(Date().timeIntervalSince1970)) {
                Text("Vorschlag für die nächste Übung ab " +
                     Date(timeIntervalSince1970: TimeInterval(t)).formatted(date: .abbreviated, time: .standard))
            } else { Text("Der Zeitpunkt ist unklar. Wähle selbst, wann du wieder üben willst.") }
            Text("Es sind dieselben Aufgaben. Probiere es noch einmal, ohne den Weg nachzuschauen.")
        }
        Text("Zeige deinen Weg auf Papier, auf dem Bildschirm oder mit Worten. Du vergleichst ihn selbst. Es gibt keine Note.")
        Text("Das Heft behält deine Auswahl und die geöffneten Hilfen. Text und Zeichnung verschwinden beim Wechsel oder beim Verlassen.").font(.callout)
        if s.hörtext {
            Text("Du kannst das Stück hören oder zum Lesen öffnen. Das Heft merkt sich deine Wahl. Deine Stimme wird nicht aufgenommen.")
        }
        Button(journal.letzter(k, s.code) == nil ? "Erste Aufgabe starten" : "Noch einmal üben") {
            paarSchritt(journal.nächste(k, s.code), .beginnen)
        }.buttonStyle(.borderedProminent).accessibilityIdentifier(präfix + "start")
    }

    @ViewBuilder private func arbeit(_ b: Paarjournal.Blatt) -> some View {
        let texte = b.texte(inhalt)
        let teil = b.aktuell
        let nummer = b.zweite == nil ? 1 : 2
        Text("Aufgabe \(nummer) von 2").font(.headline)
        ProgressView(value: Double(nummer - 1) + (teil.blick == nil ? 0 : 1), total: 2)
            .accessibilityLabel("Verglichene Aufgaben")
        if let d = inhalt as? Deutschvertiefung {
            vorlage(d, b).id(nummer)
        }
        ForEach(Array(texte.enumerated()), id: \.offset) { i, t in
            let gespräch = b.zweite?.blick != nil && i == texte.count - 1
            let vergleich = teil.verglichen && i == teil.hilfen + 1
            let label = vergleich ? "Ein möglicher Weg" : (i == 0 ? "Deine Aufgabe" : "Hilfe \(i)")
            let titel = gespräch ? "Erzähl deinen Gedanken" : label
            VStack(alignment: .leading, spacing: 10) {
                Label(titel, systemImage: gespräch ? "bubble.left" : vergleich ? "arrow.left.arrow.right" : (i == 0 ? "pencil" : "lightbulb"))
                    .font(.headline)
                Text(t).fixedSize(horizontal: false, vertical: true)
                    .accessibilityLabel(s.fach == .deutsch ? Deutschvertiefung.sprechfassung(t) : t)
            }.frame(maxWidth: .infinity, alignment: .leading).padding()
                .background((vergleich ? Color.green : Color.blue).opacity(0.11), in: RoundedRectangle(cornerRadius: 18))
                .accessibilityElement(children: .combine)
                .accessibilityIdentifier(präfix + (gespräch ? "gespraech" : vergleich ? "weg" : "text-\(i)"))
                .accessibilityFocused($fokus, equals: "text-\(i)").id("text-\(i)")
        }
        Zielton(text: b.ton(inhalt), fach: s.fach, freigegeben: !s.hörtext || teil.hörwunsch,
                kennung: präfix + "ton") { paarSchritt(b.id, .hörtextAnfragen) }
            .id("ton-\(nummer)")
        if !s.hörtext || teil.lesefassung || teil.hörwunsch {
            Paarentwurf(s: s, gesperrt: teil.verglichen, notiz: $notiz).id("idee-\(nummer)")
            entscheidung(b, teil)
        } else {
            Text("Wähle «Vorlesen» oder öffne die Lesefassung. Danach kannst du eine Hilfe holen und deinen Weg vergleichen.")
        }
    }

    @ViewBuilder private func vorlage(_ d: Deutschvertiefung, _ b: Paarjournal.Blatt) -> some View {
        if let stück = b.vorlage(d) {
            VStack(alignment: .leading, spacing: 12) {
                Label(d.hörstück ? "Lesefassung" : d.bereich, systemImage: "text.book.closed")
                    .font(.headline).accessibilityAddTraits(.isHeader)
                Text(stück).font(.title3).fixedSize(horizontal: false, vertical: true)
                    .lineSpacing(5)
                    .accessibilityLabel(Deutschvertiefung.sprechfassung(stück))
                    .accessibilityIdentifier("deutschpaar-vorlage")
                    .accessibilityFocused($fokus, equals: "vorlage")
                    .id("vorlage")
                WortfundView(stück: stück)
                if let feld = Wortwechsel(d, zweite: b.zweite != nil) {
                    WortwechselView(feld: feld, verglichen: b.aktuell.verglichen)
                }
            }.frame(maxWidth: .infinity, alignment: .leading).padding()
                .background(Color.secondary.opacity(0.09), in: RoundedRectangle(cornerRadius: 18))
        } else {
            Label("Hörstück", systemImage: "ear").font(.headline)
            Text("Lies zuerst die Aufgabe. Mit «Vorlesen» hörst du die Aufgabe und das Stück. Du kannst es auch lesen.")
            knopf("Lesefassung öffnen", "lesen", b.id, .lesefassung)
        }
    }

    @ViewBuilder private func entscheidung(_ b: Paarjournal.Blatt, _ t: Paarjournal.Teil) -> some View {
        if let blick = t.blick {
            Text(blick.titel).font(.headline).accessibilityFocused($fokus, equals: "wahl").id("wahl")
            Text(blick.anregung(s.fach))
            if b.zweite == nil {
                Text("Dein Entwurf verschwindet bei der nächsten Aufgabe.").font(.callout)
                knopf("Zur zweiten Aufgabe", "wechsel", b.id, .wechseln)
            } else {
                Text("Beide Einschätzungen bleiben im Heft. Dein Entwurf verschwindet.").font(.callout)
                knopf("Vergleich abschliessen", "abschluss", b.id, .abschliessen)
            }
        } else if t.verglichen {
            Text("Was passt zu deinem Weg? Auch andere Wege können stimmen.").font(.headline)
            ForEach(t.möglich, id: \.rawValue) { blick in
                knopf(blick.titel, blick.rawValue, b.id, .einschätzen(blick))
            }
        } else if let versuch = t.versuch {
            Text(versuch.titel).font(.headline).accessibilityFocused($fokus, equals: "wahl").id("wahl")
            knopf("Beispiel öffnen und vergleichen", "vergleich", b.id, .vergleichen)
            knopf("Meinen Versuch ändern", "aendern", b.id, .ändern)
        } else {
            if t.hilfen < 2 {
                let zweite = b.zweite == nil ? "Zeig mir den ersten Schritt" : "Zeig mir das erste Beispiel"
                knopf(t.hilfen == 0 ? "Gib mir einen Tipp" : zweite,
                      "hilfe-\(t.hilfen + 1)", b.id, .hilfe)
            }
            Text("Wie hast du es versucht?").font(.headline)
            knopf(Paarjournal.Versuch.aufgeschrieben.titel, "papier", b.id, .versuch(.aufgeschrieben))
            knopf(Paarjournal.Versuch.erklärt.titel, "laut", b.id, .versuch(.erklärt))
            knopf(Paarjournal.Versuch.offen.titel, "offen", b.id, .versuch(.offen))
        }
    }

    private func knopf(_ titel: String, _ name: String, _ id: Paarjournal.Kennung,
                       _ schritt: Paarjournal.Schritt) -> some View {
        Button { paarSchritt(id, schritt) } label: {
            Text(titel).fixedSize(horizontal: false, vertical: true).frame(maxWidth: .infinity, minHeight: 44)
        }.accessibilityIdentifier(präfix + name)
    }
}

@MainActor
private struct Paarentwurf: View {
    let s: Lernstation
    let gesperrt: Bool
    @Binding var notiz: Lernnotiz
    var body: some View {
        if s.fach == .mathematik {
            DisclosureGroup("Mit einem Werkzeug ausprobieren") {
                MathematerialView(code: s.code)
            }
        }
        Lernentwurf(notiz: $notiz, mitSchreibknopf: false, schreibgeschützt: gesperrt)
    }
}

@MainActor
private struct WortfundView: View {
    let stück: String
    @State private var anfrage = ""
    @State private var offen = false
    @Environment(\.scenePhase) private var phase
    @FocusState private var schreibt: Bool

    var body: some View {
        DisclosureGroup(isExpanded: $offen) {
            VStack(alignment: .leading, spacing: 12) {
                Text("Die Suche zeigt dir die erste Stelle. Ob deine Antwort passt, besprichst du selbst. Deine Suche wird nicht gespeichert.")
                    .font(.callout)
                TextField("Wort oder Wortfolge", text: $anfrage)
                    .autocorrectionDisabled().textInputAutocapitalization(.never)
                    .focused($schreibt).textFieldStyle(.roundedBorder)
                    .submitLabel(.search).onSubmit { schreibt = false }
                    .accessibilityIdentifier("deutschpaar-wort")
                switch Wortfund.suchen(anfrage, in: stück) {
                case .leer:
                    Text("Tippe ein Wort aus dem Text ein.")
                case .zuLang:
                    Text("Wähle einen kürzeren Ausschnitt mit höchstens 120 Zeichen.")
                case .nichtGefunden:
                    Text("Diese Wortfolge finde ich hier nicht. Suche mit einem einzelnen ganzen Wort und achte auf ä, ö und ü.")
                        .accessibilityIdentifier("deutschpaar-ohne-fund")
                case .gefunden(let fund):
                    Text(fund.anzahl == 1 ? "Einmal gefunden" : "\(fund.anzahl) Mal gefunden")
                        .font(.headline).accessibilityIdentifier("deutschpaar-anzahl")
                    Text("\(fund.davor)\(Text(fund.stelle).bold().underline())\(fund.danach)")
                        .accessibilityLabel("Erste Fundstelle · " + fund.stelle)
                        .accessibilityIdentifier("deutschpaar-fund")
                }
                if !anfrage.isEmpty {
                    Button("Suche löschen") { anfrage = ""; schreibt = false }
                        .accessibilityIdentifier("deutschpaar-leeren")
                }
            }.padding(.vertical, 8)
        } label: {
            Text("Wörter in diesem Text finden").accessibilityIdentifier("deutschpaar-suche")
        }
            .onChange(of: phase) { if phase != .active { anfrage = ""; schreibt = false } }
            .onChange(of: offen) { if !offen { anfrage = ""; schreibt = false } }
    }
}

@MainActor
private struct WortwechselView: View {
    let feld: Wortwechsel
    let verglichen: Bool
    @State private var entwurf: String?

    var body: some View {
        let text = Binding<String>(get: { entwurf ?? feld.start }, set: { entwurf = String($0.prefix(160)) })
        VStack(alignment: .leading, spacing: 10) {
            Label("Ändere den Satz", systemImage: "pencil.line").font(.headline)
            TextField("Deine Fassung", text: text, axis: .vertical)
                .textFieldStyle(.roundedBorder).autocorrectionDisabled()
                .textInputAutocapitalization(.never).disabled(verglichen)
                .accessibilityIdentifier("deutschpaar-bearbeiten")
            if let hinweis = feld.rückmeldung(text.wrappedValue, verglichen: verglichen) {
                Text(hinweis.rawValue).accessibilityIdentifier("deutschpaar-bearbeitungshinweis")
            } else {
                Text("Halte den Finger auf ein Wort, um es auszuwählen. Die Zeile bleibt nur bis zum Wechsel oder Verlassen.").font(.callout)
                if let entwurf, entwurf != feld.start {
                    Button("Ausgangssatz wiederherstellen") { self.entwurf = nil }
                        .accessibilityIdentifier("deutschpaar-zuruecksetzen")
                }
            }
        }.padding(.vertical, 6)
    }
}

@MainActor
struct Fallseite: View {
    let s: Lernstation
    let heft: Lernreise
    let bereit: Bool
    let senden: (Lernreise.Aktion) -> Void

    @State private var auswahl: Int?
    @State private var abgabe: Fallheft.ID?
    @State private var angefordert: Int?
    @State private var unsicher = false
    @State private var angezeigteFrage: Fallheft.ID?
    @State private var nacharbeit = false
    private var nachlesen: Bool {
        angefordert == heft.fallheft.vergleichsnummer && beleg != nil && blatt?.verdeckt == true
    }
    @AccessibilityFocusState private var fokus: Bereich?
    private enum Bereich: Hashable { case frage, hinweis, vergleich }

    private var k: Reisekanton { heft.kanton }
    private var blatt: Fallheft.Blatt? { heft.fallheft.blatt(k, s.code) }
    private var beleg: Fallheft.Beleg? { heft.fallheft.letzter(k, s.code) }

    var body: some View {
        ScrollViewReader { sprung in
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    Label(s.titel, systemImage: "lightbulb").font(.headline)
                    if let e = beleg, (blatt == nil && abgabe == e.blatt.id) || nachlesen {
                        vergleich(e)
                        Button {
                            guard bereit else { return }
                            angefordert = nil
                            abgabe = nil
                            nacharbeit = false
                        } label: {
                            Label("Anderen Fall ansehen", systemImage: "arrow.right.circle")
                                .frame(maxWidth: .infinity, minHeight: 44)
                        }.buttonStyle(.borderedProminent).accessibilityIdentifier("fall-anderer")
                    } else if let b = blatt {
                        if b.verdeckt { start(b) }
                        else { lösen(b) }
                    } else {
                        // Die Uhr zählt ab der ersten bestätigten Anzeige.
                        // Bei einer fehlenden Schreibbestätigung keine Frage verraten.
                        let id = heft.fallheft.nächste(k, s.code)
                        Button("Frage öffnen") { anfordern(id) }
                            .frame(minHeight: 44).accessibilityIdentifier("fall-oeffnen")
                            .task(id: bereit) {
                                guard bereit, angezeigteFrage != id, !Task.isCancelled else { return }
                                anfordern(id)
                            }
                    }
                }
                .frame(maxWidth: 660, alignment: .leading).padding().frame(maxWidth: .infinity)
            }
            .onChange(of: nachlesen) { _, zeigt in
                let ziel: Bereich = zeigt ? .vergleich : .frage
                sprung.scrollTo(ziel, anchor: .top)
                fokus = ziel
            }
            .onChange(of: abgabe) { alt, neu in
                if alt != nil && neu == nil && blatt == nil {
                    sprung.scrollTo(Bereich.frage, anchor: .top)
                    fokus = .frage
                }
            }
            .onChange(of: blatt?.id) { _, id in
                let ziel: Bereich = id == nil ? .vergleich : .frage
                sprung.scrollTo(ziel, anchor: .top)
                fokus = ziel
            }
            .onChange(of: blatt?.gegliedert) { _, neu in
                guard neu == true else { return }
                sprung.scrollTo(Bereich.frage, anchor: .top)
                fokus = .frage
            }
            .onChange(of: blatt?.verdeckt) { _, neu in
                guard neu != nil else { return }
                sprung.scrollTo(Bereich.frage, anchor: .top)
                fokus = .frage
            }
            .onChange(of: blatt?.hilfen) { _, n in
                guard let n, n > 0 else { return }
                sprung.scrollTo(Bereich.hinweis, anchor: .center)
                fokus = .hinweis
            }
        }
        .disabled(!bereit)
        .privacySensitive()
    }

    private func anfordern(_ id: Fallheft.ID) {
        guard bereit, blatt == nil, id == heft.fallheft.nächste(k, s.code) else { return }
        angezeigteFrage = id
        auswahl = nil
        unsicher = false
        nacharbeit = false
        let form = heft.fallheft.nächsteForm(k, s.code)
        senden(.fallprobeV1(id, .frageV3(form, vertauscht: Bool.random())))
    }

    @ViewBuilder private func frage(_ b: Fallheft.Blatt, ort: String) -> some View {
        let f = b.aufgabe
        if b.gegliedert, f.abschnitte.count == 2 {
            VStack(alignment: .leading, spacing: 12) {
                Label("Das weisst du schon", systemImage: "text.alignleft").font(.headline)
                Text(f.abschnitte[0]).fixedSize(horizontal: false, vertical: true)
                Label("Das ist gefragt", systemImage: "questionmark.circle").font(.headline)
                Text(f.abschnitte[1]).font(.title2.bold()).fixedSize(horizontal: false, vertical: true)
            }
            .padding().frame(maxWidth: .infinity, alignment: .leading)
            .background(.teal.opacity(0.10), in: RoundedRectangle(cornerRadius: 16))
            .accessibilityElement(children: .combine).accessibilityAddTraits(.isHeader)
            .accessibilityFocused($fokus, equals: .frage).id(Bereich.frage)
            .accessibilityIdentifier("fall-frage")
        } else {
            Text(f.frage).font(.title2.bold()).accessibilityAddTraits(.isHeader)
                .accessibilityFocused($fokus, equals: .frage).id(Bereich.frage)
                .accessibilityIdentifier("fall-frage")
        }
        Lesefenster(text: b.gegliedert ? f.aufgeteilt : f.frage, fach: .deutsch, ort: ort)
    }

    @ViewBuilder private func start(_ b: Fallheft.Blatt) -> some View {
        if let text = b.orientierung {
            Label(text, systemImage: "signpost.right").font(.callout)
        }
        frage(b, ort: "fall-vorschau")
        Zielton(text: b.vorlesen, fach: .deutsch, freigegeben: true, kennung: "fall-startton") {}
            .id(b.gegliedert)
        Text("Überlege zuerst selbst. Dann kannst du zwei Ideen vergleichen.")
        Button {
            guard bereit, blatt?.id == b.id else { return }
            auswahl = nil
            unsicher = false
            angefordert = nil
            abgabe = nil
            senden(.fallprobeV1(b.id, .ideenV3))
        } label: {
            Label("Ideen zeigen", systemImage: "arrow.right.circle")
                .frame(maxWidth: .infinity, minHeight: 44)
        }.buttonStyle(.borderedProminent).accessibilityIdentifier("fall-start")
        if !b.gegliedert && b.aufgabe.abschnitte.count == 2 {
            Button("Hilfe · Situation und Frage trennen") {
                guard bereit, blatt?.id == b.id else { return }
                senden(.fallprobeV1(b.id, .gliedernV3))
            }.frame(minHeight: 44).accessibilityIdentifier("fall-gliedern")
        }
        if beleg != nil {
            Text("Wenn du die letzte Erklärung jetzt öffnest, zählt das bei diesem Versuch als Hilfe.")
                .font(.callout)
            Button("Letzten Vergleich lesen") {
                guard bereit, blatt?.id == b.id else { return }
                nacharbeit = false
                angefordert = heft.fallheft.vergleichsnummer + 1
                senden(.fallprobeV1(b.id, .rückblickV3))
            }.frame(minHeight: 44).accessibilityIdentifier("fall-nachlesen")
        }
    }

    @ViewBuilder private func lösen(_ b: Fallheft.Blatt) -> some View {
        if let text = b.orientierung {
            Label(text, systemImage: "signpost.right").font(.callout)
                .accessibilityIdentifier("fall-orientierung")
        }
        frage(b, ort: "fall-lesen")
        Zielton(text: b.vorlesen, fach: .deutsch, freigegeben: true, kennung: "fall-ton") {}
            .id("fall-audio-\(b.hilfen)")
        ForEach(0..<2, id: \.self) { i in
            Button {
                guard bereit else { return }
                unsicher = false
                auswahl = i
            } label: {
                HStack(alignment: .firstTextBaseline) {
                    Image(systemName: auswahl == i ? "checkmark.circle.fill" : "circle")
                        .accessibilityHidden(true)
                    Text((i == 0 ? "A. " : "B. ") + b.antworten[i])
                        .multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
                }.frame(maxWidth: .infinity, minHeight: 48, alignment: .leading)
            }
            .buttonStyle(.bordered)
            .accessibilityAddTraits(auswahl == i ? .isSelected : [])
            .accessibilityIdentifier("fall-wahl-\(i)")
        }
        if b.wechselweg {
            Button {
                guard bereit else { return }
                auswahl = nil
                unsicher = true
            } label: {
                Label("Ich bin unsicher", systemImage: unsicher ? "checkmark.circle.fill" : "questionmark.circle")
                    .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
            }.buttonStyle(.bordered).accessibilityAddTraits(unsicher ? .isSelected : [])
                .accessibilityIdentifier("fall-unsicher")
            if unsicher {
                Text("Du kannst einen Hinweis lesen oder ohne Antwort vergleichen. Du kannst dich noch umentscheiden.")
                    .font(.callout)
            }
        }
        if b.hilfen > 0 {
            VStack(alignment: .leading, spacing: 10) {
                ForEach(Array(b.hinweise.enumerated()), id: \.offset) { nummer, text in
                    Label(text, systemImage: nummer == 0 ? "lightbulb" : "book")
                        .fixedSize(horizontal: false, vertical: true)
                }
            }.padding().background(.thinMaterial, in: RoundedRectangle(cornerRadius: 16))
                .accessibilityElement(children: .combine)
                .accessibilityFocused($fokus, equals: .hinweis).id(Bereich.hinweis)
                .accessibilityIdentifier("fall-hinweis")
        }
        if b.hilfen > 0 {
            Lesefenster(text: b.hilfetext, fach: .deutsch, ort: "fall-hilfen")
        }
        if b.hilfen < b.hilfezahl {
            let hilfe = b.fallbezogen
                ? ["Gib mir einen Tipp", "Beide Ideen mit der Frage prüfen", "Lösung mit Erklärung zeigen"]
                : ["Gib mir einen Tipp", "Wissen aus der Station lesen", "Anderes Beispiel aus der Station lesen"]
            Button(hilfe[b.hilfen]) {
                guard bereit else { return }
                senden(.fallprobeV1(b.id, .hilfe(b.hilfen + 1)))
            }.frame(minHeight: 44).accessibilityIdentifier("fall-hilfe")
        }
        abschluss(b)
    }

    private func abschluss(_ b: Fallheft.Blatt) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(unsicher ? "Beim Vergleichen bleibt deine Antwort offen." : "Deine Wahl wird erst beim Prüfen gespeichert.")
                .font(.callout)
            Button {
                guard bereit, blatt?.id == b.id else { return }
                if unsicher && b.wechselweg {
                    abgabe = b.id
                    senden(.fallprobeV1(b.id, .unsicherV2))
                } else if let i = auswahl {
                    abgabe = b.id
                    senden(.fallprobeV1(b.id, .prüfen(i)))
                }
            } label: {
                Text(unsicher ? "Ohne Antwort vergleichen" : "Wahl prüfen")
                    .frame(maxWidth: .infinity, minHeight: 44)
            }.buttonStyle(.borderedProminent).disabled(auswahl == nil && !unsicher)
                .accessibilityIdentifier("fall-pruefen")
        }
    }

    @ViewBuilder private func vergleich(_ e: Fallheft.Beleg) -> some View {
        Label(e.titel, systemImage: e.wahl == nil ? "questionmark.circle" : (e.passt ? "checkmark.circle" : "arrow.left.arrow.right"))
            .font(.title2.bold()).accessibilityAddTraits(.isHeader)
            .accessibilityFocused($fokus, equals: .vergleich).id(Bereich.vergleich)
            .accessibilityIdentifier("fall-vergleich")
        Text(e.blatt.aufgabe.frage).font(.headline)
        if let antwort = e.antwort {
            Text("Deine Wahl").font(.headline)
            Text(antwort).accessibilityIdentifier("fall-deine-wahl")
        }
        if !e.passt {
            Text(e.wahl == nil ? "Das passt zur Frage" : "Passender ist").font(.headline)
            Text(e.blatt.aufgabe.passend)
        }
        Text(e.blatt.aufgabe.erklärung).padding()
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 16))
            .accessibilityIdentifier("fall-erklaerung")
        Zielton(text: e.lesetext, fach: .deutsch,
                freigegeben: true, kennung: "fall-vergleichston") {}
        Lesefenster(text: e.lesetext, fach: .deutsch, ort: "fall-grund")
        if let einordnung = e.einordnung {
            Text(einordnung).accessibilityIdentifier("fall-einordnung")
        }
        if !e.selbständig {
            Button(nacharbeit ? "Denkauftrag schliessen" : "So kannst du weiterdenken") {
                nacharbeit.toggle()
            }.frame(minHeight: 44).accessibilityIdentifier("fall-denken")
            if nacharbeit {
                Text(e.denkauftrag).fixedSize(horizontal: false, vertical: true)
                    .accessibilityIdentifier("fall-denkauftrag")
                Zielton(text: e.denkauftrag, fach: .deutsch, freigegeben: true,
                        kennung: "fall-auftragston", bezeichnung: "Denkauftrag") {}
                Lesefenster(text: e.denkauftrag, fach: .deutsch, ort: "fall-auftrag")
            }
        }
        TimelineView(.periodic(from: .now, by: 30)) { zeit in
            let jetzt = Int64(zeit.date.timeIntervalSince1970)
            switch heft.fallheft.terminstand(k, s.code, jetzt: jetzt) {
            case .warten(let ab):
                Text("Wiederholen ab " + Date(timeIntervalSince1970: TimeInterval(ab))
                    .formatted(date: .abbreviated, time: .standard))
            case .fällig:
                Text("Du kannst den Fall jetzt wiederholen.")
            case .zeitUnklar:
                Text("Die Gerätezeit ist unklar. Du kannst auch ohne Termin weiterüben.")
            case .neu, .offen:
                EmptyView()
            }
        }
        .accessibilityIdentifier("fall-termin")
    }
}

@MainActor
private struct Erklärknopf: View {
    let karte: Erklärkarte
    let kennung: String
    let starten: () -> Void
    @State private var offen = false
    @Environment(\.scenePhase) private var phase

    var body: some View {
        Button {
            guard phase == .active else { return }
            starten()
            offen = true
        } label: {
            Label((karte.praktisch ? "Ausprobieren · " : "Selbst erklären · ") + karte.titel,
                  systemImage: karte.praktisch ? "hand.point.up.left" : "bubble.left.and.text.bubble.right")
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, minHeight: 48, alignment: .leading)
        }
        .accessibilityIdentifier(kennung)
        .sheet(isPresented: $offen) { Erklärblatt(karte).id(karte.id) }
    }
}

@MainActor
private struct Erklärblatt: View {
    @Environment(\.dismiss) private var schliessen
    @Environment(\.scenePhase) private var phase
    @State private var versuch: Erklärversuch
    @State private var ton = Vorleseauftrag()
    @State private var stimme: String?
    @State private var geprüft = false
    @State private var status = ""
    @AccessibilityFocusState private var oben: Bool

    init(_ karte: Erklärkarte) { _versuch = State(initialValue: Erklärversuch(karte)) }

    var body: some View {
        NavigationStack {
            ScrollView {
                inhalt
            }
            .id(versuch.schritt)
            .navigationTitle(versuch.karte.praktisch ? "Ausprobieren" : "Selbst erklären")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Schliessen") { stoppen(); schliessen() }
                        .accessibilityIdentifier("versuch-schliessen")
                }
            }
        }
        .privacySensitive()
        .disabled(phase != .active)
        .accessibilityHidden(phase != .active)
        .overlay { if phase != .active { Color(uiColor: .systemBackground).ignoresSafeArea() } }
        .onChange(of: phase) { if phase != .active { stoppen() } }
        .onDisappear { stoppen() }
        .task {
            let id = await ton.stimme(für: ["de-CH", "de-DE"])
            guard !Task.isCancelled else { return }
            stimme = id
            geprüft = true
        }
    }

    private var inhalt: some View {
        let stand = versuch.schritt
        return VStack(alignment: .leading, spacing: 18) {
            Text(versuch.karte.titel).font(.title2.bold()).accessibilityAddTraits(.isHeader)
            ProgressView(value: Double(stand.rawValue + 1), total: Double(versuch.anzahl))
                .accessibilityLabel("Schritt")
                .accessibilityValue("\(stand.rawValue + 1) von \(versuch.anzahl)")
            Text(versuch.titel).font(.title3.bold()).accessibilityAddTraits(.isHeader)
                .accessibilityIdentifier("versuch-schritt")
                .accessibilityFocused($oben)
            if let vorbereitung = versuch.vorbereitung { Text(vorbereitung).font(.callout) }
            ForEach(Array(versuch.zeilen.enumerated()), id: \.offset) { nr, absatz in
                Text(absatz)
                    .font(.body).fixedSize(horizontal: false, vertical: true)
                    .accessibilityIdentifier("versuch-text-" + String(nr))
            }
            if versuch.kannHelfen {
                Button("Einen Tipp öffnen") { stoppen(); versuch.helfen(von: stand) }
                    .accessibilityIdentifier("versuch-tipp")
            }
            if versuch.kannErinnern {
                Button("Auftrag und ersten Schritt zeigen") { stoppen(); versuch.erinnern() }
                    .accessibilityIdentifier("versuch-auftrag")
            }
            if versuch.musik != nil {
                Button("Tonfolge hören") { spielen(schnell: false) }
                    .accessibilityIdentifier("versuch-melodie")
                Button("Tonfolge schneller hören") { spielen(schnell: true) }
                    .accessibilityIdentifier("versuch-tempo")
            }
            if geprüft && stimme == nil {
                Text("Hier fehlt die deutsche Stimme. Du kannst alle Schritte lesen.")
            } else {
                Button("Diesen Schritt hören", action: sprechen)
                    .disabled(stimme == nil).accessibilityIdentifier("versuch-ton")
            }
            if stimme != nil || versuch.musik != nil {
                Button("Ton stoppen", action: stoppen).accessibilityIdentifier("versuch-stopp")
            }
            if !status.isEmpty { Text(status).font(.callout) }
            if versuch.kannVertiefen {
                Button("Eine neue Idee ausprobieren") { stoppen(); versuch.vertiefen() }
                    .buttonStyle(.borderedProminent).accessibilityIdentifier("versuch-vertiefen")
            }
            Button(versuch.taste) {
                stoppen()
                versuch.weiter(von: stand)
            }
            .buttonStyle(.borderedProminent).accessibilityIdentifier("versuch-weiter")
            if stand != .start {
                Button("Einen Schritt zurück") { stoppen(); versuch.zurück(von: stand) }
                    .accessibilityIdentifier("versuch-zurueck")
            }
            Text("Du vergleichst selbst. Es gibt keine Aufnahme und keinen Eintrag im Heft.")
                .font(.footnote)
        }
        .padding(22).frame(maxWidth: 620, alignment: .leading)
        .buttonStyle(.bordered).controlSize(.large)
        .onAppear { oben = true }
    }

    private func stoppen() {
        ton.stoppe()
        status = ""
    }

    private func spielen(schnell: Bool) {
        guard phase == .active, let r = versuch.musik else { return }
        stoppen()
        status = "Bereite die Folge vor …"
        ton.spielen({
            schnell ? r.klangSchnell : r.klang(.vorlage)
        }, gestartet: { status = "Tonfolge gestartet" },
           fehlt: { status = "Die Folge ist als Zeichen zu sehen." })
    }

    private func sprechen() {
        guard phase == .active, let stimme else { return }
        stoppen()
        status = "Bereite den Ton vor …"
        ton.sprich(versuch.vorlesen, stimmenID: stimme, gestartet: { status = "Ton gestartet" },
                   fehlt: { status = "Ton fehlt. Der Schritt steht auf der Karte." })
    }
}

extension StationenView {
    @ViewBuilder private func zahlenbereich(_ stationen: [Lernstation], _ jetzt: Int64) -> some View {
        let daten = stationen.compactMap { Zahlenauftrag.finden($0.code) }
        let fällig = daten.filter { q in
            guard let b = heft.zahlenheft.letztes(kanton, q.code),
                  let ab = heft.zahlenheft.termin(b.id, jetzt: jetzt) else { return false }
            return ab <= jetzt
        }
        if !daten.isEmpty {
            Section("Zahl selbst finden") {
                if let q = fällig.first {
                    Button {
                        sucht = false
                        zahlenauswahl = q
                    } label: {
                        Label("Wiederholen · " + q.titel, systemImage: "arrow.clockwise")
                            .frame(minHeight: 44)
                    }.accessibilityIdentifier("zahlenaufgabe-faellig")
                }
                DisclosureGroup("Zahlenaufgaben · \(daten.count)") {
                    Text("Jede Aufgabe hat zwei Hilfen und einen eigenen Lösungsweg. Die Eingabe bleibt auf dem Blatt. Dein Heft merkt sich das Ergebnis des Vergleichs.").font(.callout)
                    ForEach(daten) { q in
                        Button {
                            sucht = false
                            zahlenauswahl = q
                        } label: {
                            VStack(alignment: .leading, spacing: 5) {
                                Text(q.titel).font(.headline)
                                Text("Zur Station «" + q.stationstitel + "» · " + q.code).font(.caption)
                                if let b = heft.zahlenheft.letztes(kanton, q.code) {
                                    if !b.fertig {
                                        Text("Fortsetzen")
                                    } else if let ab = heft.zahlenheft.termin(b.id, jetzt: jetzt) {
                                        Text(ab <= jetzt ? "Wiederholen" : "Wieder ab " +
                                            Date(timeIntervalSince1970: TimeInterval(ab)).formatted(date: .abbreviated, time: .standard))
                                    } else { Text("Zeitpunkt offen") }
                                }
                            }.multilineTextAlignment(.leading).frame(minHeight: 44)
                        }.accessibilityIdentifier("zahlenaufgabe-" + q.code)
                    }
                }.accessibilityIdentifier("zahlenaufgabe-liste")
            }
        }
    }
}

@MainActor
struct Zahlenblatt: View {
    let auftrag: Zahlenauftrag
    let heft: Zahlenheft
    let ort: Reisekanton
    let beschäftigt: Bool
    let verfügbar: Bool
    let senden: (Lernreise.Aktion) -> Void
    @Environment(\.dismiss) private var schliessen
    @Environment(\.scenePhase) private var phase
    @State private var eingabe = ""
    @State private var meldung = ""
    @State private var ton = Vorleseauftrag()
    @State private var stimme: String?
    @State private var tonfehler = false
    @State private var wunsch: Zahlenheft.Kennung?
    @State private var letzteLösung = false
    @State private var verwerfen = false
    @FocusState private var schreibt: Bool
    @AccessibilityFocusState private var fokus: Stelle?
    private enum Stelle: Hashable { case oben, tipp, schritt, ergebnis, fehler, ende }
    private var blatt: Zahlenheft.Blatt? { heft.letztes(ort, auftrag.code) }
    private var bereit: Bool { verfügbar && !beschäftigt && phase == .active }
    private var entwurf: Bool { !eingabe.isEmpty && blatt?.sichtbar == false }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text(auftrag.titel).font(.title2.bold()).accessibilityAddTraits(.isHeader)
                        .accessibilityFocused($fokus, equals: .oben)
                    if !verfügbar {
                        Text("Schritt nicht bestätigt. Schliesse die Aufgabe und prüfe dein Heft.").font(.headline)
                    }
                    if let b = blatt, !b.fertig || letzteLösung {
                        arbeit(b)
                    } else {
                        einstieg
                    }
                }
                .frame(maxWidth: 680, alignment: .leading).padding(20)
                .buttonStyle(.bordered).controlSize(.large)
                .disabled(!bereit)
            }
            .id(blatt?.id)
            .navigationTitle("Zahl selbst finden")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Schliessen") {
                        stoppen()
                        if entwurf { verwerfen = true } else { schliessen() }
                    }.disabled(beschäftigt).accessibilityIdentifier("zahlenaufgabe-zu")
                }
            }
        }
        .interactiveDismissDisabled(beschäftigt || entwurf)
        .alert("Eingabe verwerfen?", isPresented: $verwerfen) {
            Button("Weiterarbeiten", role: .cancel) {}
            Button("Verwerfen", role: .destructive) { eingabe = ""; schliessen() }
        } message: { Text("Nur die unbestätigte Zahl verschwindet. Gesicherte Schritte bleiben im Heft.") }
        .privacySensitive()
        .accessibilityHidden(phase != .active)
        .overlay { if phase != .active { Color(uiColor: .systemBackground).ignoresSafeArea() } }
        .task(id: phase) {
            guard phase == .active else { return }
            let id = await ton.stimme(für: ["de-CH", "de-DE"])
            guard !Task.isCancelled else { return }
            stimme = id
            tonfehler = id == nil
        }
        .onReceive(NotificationCenter.default.publisher(for: AVAudioSession.interruptionNotification)
            .receive(on: RunLoop.main)) { _ in stoppen() }
        .onChange(of: phase) {
            if phase != .active { stoppen(); schreibt = false; stimme = nil }
        }
        .onDisappear { stoppen() }
        .onChange(of: blatt) {
            guard let b = blatt else { return }
            if let wunsch, wunsch == b.id, b.vorlesen, !b.sichtbar {
                self.wunsch = nil
                sprechen(b)
            } else {
                stoppen()
            }
        }
        .onChange(of: blatt?.id) {
            letzteLösung = true
            eingabe = ""
            meldung = ""
            fokus = .oben
        }
        .onChange(of: blatt?.hilfen) {
            if let zahl = blatt?.hilfen, zahl > 0 { fokus = zahl == 2 ? .schritt : .tipp }
        }
        .onChange(of: blatt?.abgaben.count) {
            eingabe = ""
            meldung = ""
            if blatt?.abgaben.isEmpty == false { fokus = .ergebnis }
        }
        .onChange(of: blatt?.sichtbar) {
            if blatt?.sichtbar == true {
                letzteLösung = true
                eingabe = ""
                meldung = ""
                fokus = .ergebnis
            }
        }
        .onChange(of: blatt?.fertig) {
            if blatt?.fertig == true { letzteLösung = true; fokus = .ende }
        }
    }

    @ViewBuilder private var einstieg: some View {
        Text("Schreibe eine Zahl. Du hast zwei Versuche. Danach kannst du deinen Weg zeigen.")
        if let b = blatt {
            termin(b)
            Button("Letzte Lösung ansehen") { letzteLösung = true }
        }
        Text("Deine Zahl wird nicht ins Heft geschrieben. Es merkt sich den Vergleich, Hilfen und deine Einschätzung.").font(.callout)
        starttaste
    }

    private var starttaste: some View {
        Button {
            guard bereit, blatt?.fertig != false else { return }
            stoppen()
            senden(.zahlenaufgabeV1(heft.nächste(ort, auftrag.code), .starten))
        } label: {
            Label(blatt == nil ? "Aufgabe starten" : "Erneut ohne Lösung beginnen", systemImage: "pencil")
        }.buttonStyle(.borderedProminent).accessibilityIdentifier("zahlenaufgabe-start")
    }

    @ViewBuilder private func arbeit(_ b: Zahlenheft.Blatt) -> some View {
        Text(auftrag.frage).font(.title3.weight(.medium)).lineSpacing(4)
            .accessibilityIdentifier("zahlenaufgabe-frage")
        if b.hilfen > 0 {
            Text("Tipp · " + auftrag.tipp)
                .accessibilityFocused($fokus, equals: .tipp)
            if b.hilfen == 2 {
                Text("Zweiter Schritt · " + auftrag.schritt).accessibilityFocused($fokus, equals: .schritt)
            }
        }
        if let text = b.rückmeldung {
            Text(text).font(.headline).accessibilityIdentifier("zahlenaufgabe-ergebnis")
                .accessibilityFocused($fokus, equals: .ergebnis)
        }
        if b.sichtbar {
            vergleich(b)
        } else {
            antwort(b)
        }
        Button {
            guard bereit, stimme != nil else { return }
            schreibt = false
            if b.vorlesen || b.sichtbar {
                sprechen(b)
            } else {
                wunsch = b.id
                senden(.zahlenaufgabeV1(b.id, .hören))
            }
        } label: {
            Label("Geöffneten Text hören", systemImage: "speaker.wave.2")
        }.disabled(stimme == nil).accessibilityIdentifier("zahlenaufgabe-ton")
        if tonfehler { Text("Der Ton ist nicht verfügbar. Du kannst den Text mitlesen.") }
        Button("Ton stoppen") { stoppen() }.accessibilityIdentifier("zahlenaufgabe-stopp")
    }

    @ViewBuilder private func antwort(_ b: Zahlenheft.Blatt) -> some View {
        if b.hilfen < 2 {
            Button(b.hilfen == 0 ? "Tipp holen" : "Einen Schritt zeigen") {
                eintragen(.hilfe(b.hilfen + 1), in: b)
            }.accessibilityIdentifier("zahlenaufgabe-hilfe")
        }
        Text("Gib nur die ganze Zahl mit bis zu vier Ziffern ein. Vorlesen und Tipps zählen als Hilfe.").font(.callout)
        TextField("Deine Zahl", text: $eingabe)
            .keyboardType(.numberPad).textFieldStyle(.roundedBorder)
            .focused($schreibt).autocorrectionDisabled()
            .accessibilityIdentifier("zahlenaufgabe-feld")
            .onChange(of: eingabe) { meldung = "" }
        WertblattTaste(art: .ganz, titel: "Deine Zahl", kennung: "zahlenaufgabe-stift", wert: $eingabe) {
            schreibt = false
            stoppen()
        }
        if !meldung.isEmpty {
            Text(meldung).accessibilityFocused($fokus, equals: .fehler)
        }
        Button(b.abgaben.isEmpty ? "Zahl prüfen" : "Korrektur prüfen") {
            guard bereit, blatt == b else { return }
            schreibt = false
            stoppen()
            guard let wert = auftrag.prüfen(eingabe) else {
                meldung = "Schreibe eine bis vier Ziffern ohne Einheit. Dein Versuch bleibt offen."
                fokus = .fehler
                return
            }
            eintragen(.prüfen(b.abgaben.count + 1, wert), in: b)
        }.buttonStyle(.borderedProminent).accessibilityIdentifier("zahlenaufgabe-pruefen")
        Text("Beim Selbstvergleich siehst du die Lösung. Der Eintrag im Feld wird dann verworfen.").font(.callout)
        Button("Ohne weitere Abgabe selbst vergleichen") {
            eintragen(.auflösen, in: b)
        }.accessibilityIdentifier("zahlenaufgabe-vergleichen")
    }

    @ViewBuilder private func vergleich(_ b: Zahlenheft.Blatt) -> some View {
        if b.abgaben.isEmpty {
            Text("Du vergleichst selbst.").font(.headline).accessibilityFocused($fokus, equals: .ergebnis)
        }
        Text(auftrag.lösung).padding().frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.indigo.opacity(0.1), in: RoundedRectangle(cornerRadius: 14))
            .accessibilityIdentifier("zahlenaufgabe-loesung")
        Text("Zeige deinen Weg").font(.headline).accessibilityAddTraits(.isHeader)
        Text(auftrag.zeigen).accessibilityIdentifier("zahlenaufgabe-zeigen")
        if b.fertig {
            if let a = b.angabe {
                Text("Deine Angabe · " + a.text).accessibilityFocused($fokus, equals: .ende)
            }
            termin(b)
            starttaste
        } else {
            Text("Wie ist es dir gelungen? Die App kann deine Erklärung nicht prüfen.").font(.callout)
            ForEach(Zahlenheft.Angabe.allCases, id: \.rawValue) { a in
                Button(a.text) { eintragen(.einschätzen(a), in: b) }
                    .accessibilityIdentifier("zahlenaufgabe-" + a.rawValue)
            }
        }
    }

    private func termin(_ b: Zahlenheft.Blatt) -> some View {
        TimelineView(.periodic(from: .now, by: 60)) { takt in
            let jetzt = Int64(takt.date.timeIntervalSince1970)
            if let ab = heft.termin(b.id, jetzt: jetzt) {
                Text(ab <= jetzt ? "Bereit zum Wiederholen." : "Versuche dieselbe Aufgabe wieder ab " +
                    Date(timeIntervalSince1970: TimeInterval(ab)).formatted(date: .abbreviated, time: .standard) + ". Du kannst auch jetzt üben.")
            } else { Text("Der Zeitpunkt ist offen. Du kannst die Aufgabe wiederholen.") }
        }
    }

    private func eintragen(_ zug: Zahlenheft.Zug, in b: Zahlenheft.Blatt) {
        guard bereit, blatt == b else { return }
        schreibt = false
        stoppen()
        senden(.zahlenaufgabeV1(b.id, zug))
    }

    private func sprechen(_ b: Zahlenheft.Blatt) {
        guard phase == .active, blatt == b, let stimme, let text = auftrag.lesetext(b) else { return }
        tonfehler = false
        ton.sprich(Reisekarte.sprechtext(text, fach: .mathematik), stimmenID: stimme) { tonfehler = true }
    }

    private func stoppen() {
        wunsch = nil
        ton.stoppe()
    }
}
