import Combine
import CryptoKit
import LocalAuthentication
import Security
import UniformTypeIdentifiers
import SwiftUI
import TaskEngine

extension Reisefach {
    var symbol: String {
        switch self {
        case .mathematik: "plus.forwardslash.minus"
        case .deutsch: "book.fill"
        case .englisch: "bubble.left.fill"
        case .franzoesisch: "bubble.right.fill"
        case .nmg: "leaf.fill"
        case .informatik: "chevron.left.forwardslash.chevron.right"
        case .musik: "music.note"
        case .gestalten: "paintpalette.fill"
        case .technik: "scissors"
        case .sport: "figure.run"
        case .bne: "globe.europe.africa.fill"
        }
    }

    var farbe: Color {
        switch self {
        case .mathematik, .technik, .musik: .orange
        case .deutsch, .gestalten, .franzoesisch: .purple
        case .englisch, .informatik, .sport: .blue
        case .nmg, .bne: .teal
        }
    }
}

@MainActor
struct LernreiseView: View {
    enum Auftrag {
        case lernen(() -> Void)
        case lesen(Buchfreigabe.Sitzung, vorEntfernung: () -> Bool, schliessen: () -> Void)
    }

    let profil: Reiseprofil
    let basis: URL?
    let auftrag: Auftrag
    var reisewunsch: Reiseweg? = nil
    var rechenstart: Rechenstart? = nil
    var eingabeErlaubt: @MainActor () -> Bool = { false }
    @State private var rechenwahlErledigt = false
    @State private var ausflug = false
    @State private var verdeckt = false
    private var sitzung: Buchfreigabe.Sitzung? {
        if case .lesen(let wert, _, _) = auftrag { return wert }
        return nil
    }

    private func schliessen() {
        guard case .lesen(_, _, let ende) = auftrag else { return }
        verdeckt = true
        abbrechen()
        exportieren = false
        export?.schliessen()
        export = nil
        löschen = false
        ende()
    }
    private enum Laden { case start, bereit, beschädigt, fehler }
    private enum Fokus: Hashable { case titel, profil, fächer, tipp, antwort }
    @State private var vorlesegruppe = Vorlesegruppe()
    @State private var heft = Lernreise()
    @State private var schreibort: Reisespeicher?
    @State private var status = Laden.start
    @State private var ladeID = UUID()
    private var ladeauftrag: UUID? {
        status == .start && sichtbar && !verdeckt && phase == .active ? ladeID : nil
    }
    @State private var löschen = false
    private enum Freigabe { case exportieren, löschen }
    @State private var vertiefung = false
    @State private var schreiben = false
    @State private var nurRechnung = false
    @State private var lernstart: Lernstart?
    @State private var hausaufgaben = false
    @State private var schreibheftOffen = false
    @Environment(\.zeitpause) private var zeitpause
    @State private var tagesziel = false
    @State private var zielwege = false
    @State private var übungsziel: String?
    @State private var bilder = false
    @State private var einstieg: Weiterstelle?
    @State private var wiederholung: Wiederblick.Punkt?
    private enum Stationsfach: String, Identifiable, CaseIterable {
        case deutsch, mathe, englisch, franzoesisch, nmg, informatik, sport, musik, gestalten, technik
        var id: String { rawValue }
        var taste: String { self == .mathe ? "lernreise-stationen" : "lernreise-" + rawValue }
        var name: String {
            switch self {
            case .musik: "Musik hören und gestalten"
            case .sport: "Bewegung und Sport planen"
            case .gestalten, .technik: fach.titel
            case .mathe: "Mathe entdecken"
            default: fach.titel + " entdecken"
            }
        }
        var fach: Reisefach {
            switch self {
            case .deutsch: .deutsch
            case .nmg: .nmg
            case .informatik: .informatik
            case .sport: .sport
            case .musik: .musik
            case .gestalten: .gestalten
            case .technik: .technik
            case .mathe: .mathematik
            case .englisch: .englisch
            case .franzoesisch: .franzoesisch
            }
        }
    }
    @State private var denkwege = false
    @State private var kartendenken: Kartenanschluss?
    @State private var stationen: Stationsfach?
    private var schreibrahmen: Schreibrahmen { Schreibrahmen(kanton: heft.kanton, klasse: heft.stufe, profil: profil) }
    @State private var medienlabor = false
    @State private var werkstattliste = false
    @State private var forscherliste = false
    @State private var kapitel: Transferaufgabe?
    @State private var kapitelFehler = false
    @State private var freifrage: Freifrage?
    @State private var jahresauftrag: Jahresauftrag?
    @State private var beschäftigt = false
    @State private var profilwechsel = false
    @State private var meldung = ""
    @State private var meldungZeigen = false
    @State private var posten = [Berichtsposten]()
    @State private var ausgewählt = Set<Berichtsteil>()
    @State private var schaden: Reisespeicher.Schaden?
    @State private var sicherung: Buchauftrag?
    @State private var export: Reisedokument?
    @State private var exportieren = false
    @State private var sichtbar = false
    @State private var abfrage: LAContext?
    @State private var vortrag = Vorleseauftrag()
    @State private var kartenton = Kartenstimme.Wiedergabe()
    @State private var stimmenID: String?
    @State private var kartenstimmen = [Reisefach: String]()
    @State private var wiedergabeFehlt = false
    @State private var geprüft = false
    @Environment(\.scenePhase) private var phase
    @Environment(\.dynamicTypeSize) private var schrift
    @AccessibilityFocusState private var fokus: Fokus?

    private enum Seite: Equatable { case auswahl, karte(String), ziel, legen(Bool) }
    private var seite: Seite {
        if let blatt = heft.legeweg { return .legen(blatt.abgabe != nil) }
        guard let runde = heft.runde else { return .auswahl }
        if let karte = runde.karte { return .karte(karte.id) }
        return .ziel
    }

    /// Erst das aktuelle Profil laden. Keine bestehende Aufgabe für den
    /// Wechsel schliessen und keine Klasse im Hintergrund umstellen.
    @ViewBuilder private func rechenwahl(_ einstieg: Rechenstart) -> some View {
        if let aktion = einstieg.öffnen(in: heft) {
            VStack(alignment: .leading, spacing: 12) {
                Label("Dein Rechenblatt", systemImage: "square.on.circle")
                    .font(.title2.bold()).accessibilityAddTraits(.isHeader)
                Text("Du beginnst mit einem leeren Blatt. Deine Zahl vom Startblatt wird nicht übernommen.")
                Button("Mit " + einstieg.ziel.titel + " beginnen") {
                    guard sichtbar, phase == .active, !verdeckt, !beschäftigt,
                          sitzung == nil, !rechenwahlErledigt,
                          einstieg.öffnen(in: heft) == aktion else { return }
                    stoppen()
                    ändern(aktion)
                }
                .buttonStyle(.borderedProminent).controlSize(.large)
                .accessibilityIdentifier("rechenstart-oeffnen")
                Button("Lieber etwas anderes") { rechenwahlErledigt = true }
                    .frame(minHeight: 44).accessibilityIdentifier("rechenstart-lassen")
            }
            .padding(16).frame(maxWidth: .infinity, alignment: .leading)
            .background(.background, in: RoundedRectangle(cornerRadius: 20))
        } else {
            Text(heft.legeweg != nil || heft.runde != nil
                 ? "Hier ist noch eine Aufgabe offen. Du kannst an dieser Stelle weitermachen."
                 : "Das Rechenblatt findest du in der 1. Klasse. Du kannst deine Klasse hier selbst wählen.")
                .font(.headline).fixedSize(horizontal: false, vertical: true)
                .accessibilityIdentifier("rechenstart-bestehend")
        }
    }

    private func reiseinhalt(_ scroll: ScrollViewProxy) -> some View {
        VStack(alignment: .leading, spacing: 18) {
            switch status {
            case .start:
                ProgressView("Lernreise laden …")
                    .accessibilityIdentifier("lernreise-laedt")
            case .bereit:
                if sitzung == nil, let rechenstart, !rechenwahlErledigt {
                    rechenwahl(rechenstart)
                }
                if let sitzung {
                    if phase == .active && !verdeckt && sitzung.gültig(für: profil) {
                        bericht
                    }
                } else if let blatt = heft.legeweg {
                    LegewegView(weg: blatt, senden: { aktion, text in
                        stoppen()
                        ändern(.legewegV1(aktion), danach: text)
                    }, hören: vorlesen, ton: stimmenID != nil, fehlt: wiedergabeFehlt, stoppen: stoppen)
                } else if let runde = heft.runde {
                    if let karte = runde.karte { aufgabe(runde, karte) }
                    else { ziel(runde) }
                } else {
                    auswahl(scroll)
                }
            case .beschädigt, .fehler:
                Label("Lernreise nicht verfügbar", systemImage: "exclamationmark.triangle")
                    .font(.title2.bold())
                Text(status == .beschädigt
                     ? "Die gespeicherten Karten passen nicht zu diesem Heft. Sie bleiben erhalten."
                     : "Der letzte Schritt ist unklar. Lade zuerst deinen gespeicherten Stand.")
                Button("Erneut laden") {
                    guard sichtbar, phase == .active, !verdeckt, !beschäftigt else { return }
                    ladeID = UUID()
                    status = .start
                }
                .buttonStyle(.borderedProminent)
                .accessibilityIdentifier(status == .beschädigt ? "lernreise-schaden-laden" : "lernreise-fehler-laden")
                if status == .beschädigt {
                    if case .lernen(let öffnen) = auftrag {
                        Text("Lass das Heft von einer erwachsenen Person im Reisebuch prüfen.")
                        Button("Reisebuch für Erwachsene", action: öffnen)
                            .frame(minHeight: 48)
                            .accessibilityIdentifier("lernreise-schaden-reisebuch")
                    } else if let schaden, phase == .active, !verdeckt,
                              sitzung?.gültig(für: profil) == true {
                        switch schaden.schutz {
                        case .anderesProfil:
                            Text("Dieses Heft gehört zu einem anderen Bildprofil. Prüfe die gewählte Figur. Die Datei bleibt unverändert.")
                                .accessibilityIdentifier("lernreise-anderes-profil")
                        case .andereFassung:
                            Text("Diese App kann das Heft nicht lesen. Öffne es mit der passenden App-Version. Setze das Profil dafür nicht zurück.")
                                .accessibilityIdentifier("lernreise-andere-fassung")
                        case .beschädigt:
                            Text("Die Datei ist unvollständig oder ihre Prüfsumme stimmt nicht. Beim Zurücksetzen gehen die gespeicherten Schritte verloren.")
                            löschenKnopf
                        }
                    }
                }
            }
        }
        .disabled(beschäftigt)
        .fontDesign(.rounded)
        .frame(maxWidth: heft.runde == nil ? 950 : 700, alignment: .leading)
        .padding(22)
        .frame(maxWidth: .infinity)
        .id(Fokus.titel)
    }

    private var rollen: some View {
        ScrollViewReader { scroll in
            ScrollView {
                reiseinhalt(scroll)
            }
            .onChange(of: seite) {
                stoppen()
                scroll.scrollTo(Fokus.titel, anchor: .top)
                fokus = .titel
            }
            .onChange(of: heft.runde.map { $0.abgabe != nil }) { alt, neu in
                if alt == false && neu == true {
                    scroll.scrollTo(Fokus.antwort, anchor: .center)
                    fokus = .antwort
                }
            }
            .onChange(of: heft.runde?.tipp) { alt, neu in
                if alt == false && neu == true && heft.runde?.abgabe == nil {
                    scroll.scrollTo(Fokus.tipp, anchor: .center)
                    fokus = .tipp
                }
            }
        }
    }

    private var rahmen: some View {
        rollen
            .background(Color(uiColor: .systemGroupedBackground))
            .navigationTitle((sitzung == nil ? "Lernreise · " : "Reisebuch · ") + profil.name)
            .toolbar {
                if sitzung != nil {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Schliessen") { schliessen() }
                            .disabled(beschäftigt)
                            .accessibilityIdentifier("reisebuch-schliessen")
                    }
                } else if status == .bereit, heft.runde?.karte != nil {
                    // Das Heft sperrt neue Antworten während der Sicherung.
                    // Die laufende oder vorgemerkte Stimme bleibt stoppbar.
                    ToolbarItem(placement: .topBarTrailing) {
                        Button(action: stoppen) {
                            Label("Ton stoppen", systemImage: "stop.circle")
                                .frame(minWidth: 44, minHeight: 44)
                        }
                        .accessibilityLabel("Ton stoppen")
                        .accessibilityIdentifier("karte-ton-stopp")
                    }
                }
            }
            .interactiveDismissDisabled(sitzung != nil && beschäftigt)
            .accessibilityHidden(phase != .active)
            .overlay { if phase != .active { Color(uiColor: .systemBackground).ignoresSafeArea() } }
    }

    private var stimmenSuchen: Bool { sichtbar && phase == .active && sitzung == nil }

    private func stimmenLeeren() {
        geprüft = false
        stimmenID = nil
        kartenstimmen = [:]
    }

    private func phaseGeändert() {
        if phase != .active {
            if status == .start { ladeID = UUID() }
            stoppen()
            stimmenLeeren()
            if sitzung != nil {
                verdeckt = true
                // Während der zweiten Systemabfrage bleibt die Ansicht
                // verdeckt. Sie darf danach nicht erneut sichtbar werden.
                if abfrage == nil && !exportieren { schliessen() }
            }
        }
        if phase == .background {
            abbrechen()
            schliessen()
            löschen = false
            exportieren = false
            export?.schliessen()
            export = nil
        }
    }

    private func zeitgrenze() async {
        guard let sitzung else { return }
        do { try await Task.sleep(until: sitzung.ende, clock: .continuous) } catch { return }
        if !Task.isCancelled { schliessen() }
    }

    private var lebenszyklus: some View {
        rahmen
            .onAppear {
                sichtbar = true
                if let sitzung, !sitzung.gültig(für: profil) { schliessen(); return }
            }
            .task(id: ladeauftrag) { [id = ladeauftrag] in
                if let id { await laden(id) }
            }
            .task(id: stimmenSuchen) {
                guard stimmenSuchen, !Task.isCancelled else { return }
                let stimmen = await vortrag.reisestimmen()
                guard !Task.isCancelled, stimmenSuchen else { return }
                stimmenID = stimmen.deutsch
                var neu = [Reisefach: String]()
                neu[.deutsch] = stimmen.deutsch
                neu[.englisch] = stimmen.englisch
                neu[.franzoesisch] = stimmen.französisch
                kartenstimmen = neu
                geprüft = true
            }
            .onDisappear {
                sichtbar = false
                if status == .start { ladeID = UUID() }
                abbrechen()
                stoppen()
                stimmenLeeren()
            }
            .onChange(of: phase) { phaseGeändert() }
            .task(id: sitzung?.id) { await zeitgrenze() }
    }

    private var dialoge: some View {
        lebenszyklus
            .confirmationDialog("Alle Lernreisekarten von " + profil.name + " löschen?",
                                isPresented: $löschen, titleVisibility: .visible) {
                Button("Lernreise löschen", role: .destructive) {
                    geschützt(.löschen)
                }
                Button("Behalten", role: .cancel) {}
            } message: {
                Text("Alle Fächer, Pausen, Antworten, Lektionschecks, Ausflüge, Reiseseiten, Tagesziele, gemerkte Matheaufgaben, Übungswege, Forscherfälle, Bildrunden, Plättchenwege, Übungstermine und Kapitelangaben der Lernreise dieses Bildprofils werden gelöscht. Das Hausaufgabenblatt, das Schreibheft, das Forscherheft, die anderen Heftseiten und externe Berichte bleiben erhalten.")
            }
            .fullScreenCover(isPresented: $schreiben) {
                if let karte = heft.runde?.karte, karte.fach == .mathematik {
                    rechenblatt(karte)
                } else {
                    Button("Zurück zur Lernreise") { schreiben = false }
                }
            }
    }

    @ViewBuilder private func rechenblatt(_ karte: Reisekarte) -> some View {
        let auswahl = karte.antworten
        let frage = karte.sprechtext(karte.frage)
        if !nurRechnung, let art = Rechenwahl.stellen(unter: auswahl) {
            Wertblatt(art == .uhr ? .uhr : .geld, titel: karte.frage, titelGesprochen: frage,
                      vorschau: { text in
                guard let i = Rechenwahl.index(für: text, als: art, unter: auswahl) else { return nil }
                return auswahl[i]
            }) { text in
                guard let i = Rechenwahl.index(für: text, als: art, unter: auswahl) else { return }
                vomBlatt(i, für: karte)
            }
        } else {
            Rechenblatt(frage: karte.frage, frageGesprochen: frage, auswahl: auswahl) { index in
                vomBlatt(index, für: karte)
            }
        }
    }

    private func vomBlatt(_ index: Int, für karte: Reisekarte) {
        guard schreiben, phase == .active, heft.runde?.karte == karte,
              heft.runde?.abgabe == nil, karte.antworten.indices.contains(index) else { return }
        ändern(.wählen(index))
    }

    private var lektionszugang: Lektionszugang? {
        guard heft.runde == nil, heft.legeweg == nil, sitzung == nil else { return nil }
        let aktuell: Lektionsweg?
        if case .lernweg(let weg)? = lernstart, phase == .active, status == .bereit, heft.verfügbar(weg) {
            aktuell = weg
        } else { aktuell = nil }
        return Lektionszugang(heft: heft.lektionen, atelier: heft.atelier, ratsbuch: heft.ratsbuch, kanton: heft.kanton, klasse: heft.stufe,
                              beschäftigt: beschäftigt, bereit: status == .bereit, aktuellerWeg: aktuell) { aktion in
            guard phase == .active, !beschäftigt, lernstart != nil else { return }
            ändern(aktion)
        }
    }

    private var lernseiten: some View {
        dialoge
            .sheet(item: $lernstart) { start in
                // Nur das präsentierende Heft schliesst das Blatt. Die Lernseiten
                // im NavigationStack bleiben unabhängig von der Präsentation.
                VStack(spacing: 0) {
                    LernmaterialView(start: start, kanton: heft.kanton, stufe: heft.stufe)
                        .environment(\.lektionszugang, lektionszugang)
                        .environment(\.schreibrahmen, schreibrahmen)
                    Divider()
                    HStack {
                        Spacer()
                        Button { lernstart = nil } label: {
                            Label("Schliessen", systemImage: "xmark.circle")
                                .font(.headline).frame(minHeight: 44)
                        }
                        .disabled(beschäftigt)
                        .accessibilityIdentifier("lernen-schliessen")
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 4)
                }
                .interactiveDismissDisabled(beschäftigt)
                .presentationDetents([.large])
            }
            .sheet(item: $kartendenken) { angebot in
                DenkwegeView(heft: heft, beschäftigt: beschäftigt, verfügbar: status == .bereit,
                             start: angebot.start, ausKompass: true) { id, schritt in
                    guard phase == .active, status == .bereit, !beschäftigt, sitzung == nil,
                          kartendenken == angebot, heft.nimmtAn(angebot, id) else { return }
                    ändern(.denkV1(id, schritt))
                }
            }
            .sheet(isPresented: $denkwege) {
                DenkwegeView(heft: heft, beschäftigt: beschäftigt, verfügbar: status == .bereit) { id, schritt in
                    guard phase == .active, denkwege, !beschäftigt else { return }
                    ändern(.denkV1(id, schritt))
                }
            }
            .sheet(item: $stationen) { wahl in
                StationenView(fach: wahl.fach, heft: heft, beschäftigt: beschäftigt, verfügbar: status == .bereit) { aktion in
                    guard phase == .active, stationen == wahl, !beschäftigt else { return }
                    ändern(aktion)
                }.environment(\.schreibrahmen, schreibrahmen)
            }
    }

    private func weiter(_ stelle: Weiterstelle) {
        guard sitzung == nil, phase == .active, status == .bereit, !beschäftigt,
              heft.weiterlernen.contains(stelle) else { return }
        stoppen()
        switch stelle.weg {
        case .satz(let code, _):
            let plan = Wiederblick(heft, jetzt: Int64(Date().timeIntervalSince1970))
            if let p = plan.punkte.first(where: { $0.weg == .satz(code) && $0.fortsetzen }) {
                auswählen(p)
            }
        case .runde(let n): ändern(.fortsetzen(n))
        case .tag: tagesziel = true
        case .bild: bilder = true
        case .ausflug: ausflug = true
        case .jahr(let id): jahresauftrag = Jahresauftrag.finden(id.aufgabe)
        case .frei(let id): freifrage = Freifrage.finden(id.ziel)
        case .fallprobe, .denk, .ziel, .station, .forschen, .deutschpaar, .mathepaar, .zahlenaufgabe, .klassenrat, .medienfolge, .labor: einstieg = stelle
        }
    }

    private func senden(_ aktion: Lernreise.Aktion, aus stelle: Weiterstelle) {
        guard phase == .active, !beschäftigt, einstieg == stelle,
              heft.kanton == stelle.kanton, heft.stufe == stelle.klasse else { return }
        ändern(aktion)
    }

    private func fallseite(_ code: String, schliessen: @escaping () -> Void,
                           senden: @escaping (Lernreise.Aktion) -> Void) -> some View {
        NavigationStack {
            Group {
                if let s = Lernstation.finden(code) {
                    Fallseite(s: s, heft: heft, bereit: status == .bereit && phase == .active && !beschäftigt,
                              senden: senden)
                }
            }
            .navigationTitle("Neuer Fall").navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Schliessen", action: schliessen).disabled(beschäftigt)
                        .accessibilityIdentifier("fall-schliessen")
                }
            }
            .safeAreaInset(edge: .bottom) {
                if status != .bereit {
                    Text("Öffne die Lernreise erneut und prüfe deinen Stand.").padding().background(.regularMaterial)
                }
            }
        }
        .privacySensitive()
        .interactiveDismissDisabled(beschäftigt)
        .accessibilityHidden(phase != .active)
        .overlay { if phase != .active { Color(uiColor: .systemBackground).ignoresSafeArea() } }
    }

    @ViewBuilder private func wiederaufnahme(_ stelle: Weiterstelle) -> some View {
        switch stelle.weg {
        case .fallprobe(let id):
            fallseite(id.code, schliessen: { einstieg = nil }) { senden($0, aus: stelle) }
        case .denk(let id):
            DenkwegeView(heft: heft, beschäftigt: beschäftigt, verfügbar: status == .bereit, start: id) { k, aktion in
                senden(.denkV1(k, aktion), aus: stelle)
            }
        case .ziel(let id):
            ZielwegeView(heft: heft, beschäftigt: beschäftigt, verfügbar: status == .bereit,
                         startkennung: id) { senden($0, aus: stelle) }
        case .forschen(let id):
            Forscherliste(heft: heft, beschäftigt: beschäftigt, verfügbar: status == .bereit, start: id) {
                senden($0, aus: stelle)
            }
        case .deutschpaar(let id):
            StationenView(fach: .deutsch, heft: heft, beschäftigt: beschäftigt, verfügbar: status == .bereit,
                          startpaar: id) { senden($0, aus: stelle) }
        case .klassenrat(let id):
            NavigationStack {
                Group {
                    if id.kanton == heft.kanton, id.klasse == heft.stufe, let r = Ratsfall.finden(id.klasse, id.thema) {
                        Ratsrunde(fall: r, buch: heft.ratsbuch, ort: heft.kanton, beschäftigt: beschäftigt,
                                  verfügbar: status == .bereit) { senden($0, aus: stelle) }
                    } else {
                        ContentUnavailableView("Runde nicht verfügbar", systemImage: "questionmark.circle")
                    }
                }
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Schliessen") { einstieg = nil }.disabled(beschäftigt)
                    }
                }
            }
            .interactiveDismissDisabled(beschäftigt)
        case .zahlenaufgabe(let id):
            if let auftrag = Zahlenauftrag.finden(id.code), id.kanton == heft.kanton, auftrag.klasse == heft.stufe {
                Zahlenblatt(auftrag: auftrag, heft: heft.zahlenheft, ort: heft.kanton,
                            beschäftigt: beschäftigt, verfügbar: status == .bereit) { aktion in
                    senden(aktion, aus: stelle)
                }
            } else {
                ContentUnavailableView("Zahlenaufgabe nicht verfügbar", systemImage: "questionmark.circle")
            }
        case .mathepaar(let id):
            StationenView(fach: .mathematik, heft: heft, beschäftigt: beschäftigt, verfügbar: status == .bereit,
                          startpaar: id) { senden($0, aus: stelle) }
        case .station(let id, let fach):
            StationenView(fach: fach, heft: heft, beschäftigt: beschäftigt, verfügbar: status == .bereit,
                          startkennung: id) { senden($0, aus: stelle) }
        case .medienfolge(let id):
            MedienlaborView(heft: heft, beschäftigt: beschäftigt, verfügbar: status == .bereit,
                            startfolge: id) { senden($0, aus: stelle) }
        case .labor(let id, let nr):
            MedienlaborView(heft: heft, beschäftigt: beschäftigt, verfügbar: status == .bereit,
                            startblatt: (stelle.kanton, id, nr)) { senden($0, aus: stelle) }
        default: EmptyView()
        }
    }

    private var fortsetzung: some View {
        lernseiten.sheet(item: $einstieg) { stelle in
            wiederaufnahme(stelle).environment(\.schreibrahmen, schreibrahmen)
        }
        .sheet(item: $wiederholung) { p in
            wiederholen(p)
                .environment(\.schreibrahmen, schreibrahmen)
                .interactiveDismissDisabled(beschäftigt)
                .privacySensitive()
        }
    }

    private var bildseiten: some View {
        fortsetzung
            .sheet(isPresented: $ausflug) {
                Luzernfahrt(heft: heft, wunsch: reisewunsch, beschäftigt: beschäftigt, verfügbar: status == .bereit,
                            stimme: stimmenID != nil, tonfehler: wiedergabeFehlt, lesen: vorlesen, stoppen: stoppen) { aktion in
                    guard phase == .active, ausflug, !beschäftigt else { return }
                    stoppen()
                    ändern(aktion)
                }
            }
            .sheet(isPresented: $bilder) {
                BildwegView(heft: heft, beschäftigt: beschäftigt, verfügbar: status == .bereit) { aktion in
                    guard phase == .active, bilder, !beschäftigt else { return }
                    ändern(aktion)
                }
            }
    }

    private var weitereWerkstätten: some View {
        bildseiten
            .sheet(isPresented: $medienlabor) {
                MedienlaborView(heft: heft, beschäftigt: beschäftigt, verfügbar: status == .bereit) { aktion in
                    guard phase == .active, medienlabor, !beschäftigt else { return }
                    ändern(aktion)
                }.environment(\.schreibrahmen, schreibrahmen)
            }
            .sheet(isPresented: $tagesziel) {
                TageszieleView(heft: heft, beschäftigt: beschäftigt, verfügbar: status == .bereit) { aktion in
                    guard phase == .active, tagesziel, !beschäftigt else { return }
                    ändern(aktion)
                }.environment(\.schreibrahmen, schreibrahmen)
            }
            .sheet(isPresented: $zielwege) {
                ZielwegeView(heft: heft, beschäftigt: beschäftigt, verfügbar: status == .bereit, startziel: übungsziel) { aktion in
                    guard phase == .active, zielwege, !beschäftigt else { return }
                    ändern(aktion)
                }.environment(\.schreibrahmen, schreibrahmen)
            }
            .sheet(isPresented: $hausaufgaben) {
                HausaufgabenView(kanton: heft.kanton, klasse: heft.stufe, profil: profil)
            }
            .sheet(isPresented: $forscherliste) {
                Forscherliste(heft: heft, beschäftigt: beschäftigt, verfügbar: status == .bereit) { aktion in
                    guard phase == .active, forscherliste, !beschäftigt else { return }
                    ändern(aktion)
                }
            }
            .sheet(isPresented: $werkstattliste) {
                Werkstattliste(heft: heft, beschäftigt: beschäftigt, verfügbar: status == .bereit) { aktion in
                    guard phase == .active, werkstattliste, !beschäftigt else { return }
                    ändern(aktion)
                }
            }
    }

    private var werkstätten: some View {
        weitereWerkstätten
            .sheet(item: $freifrage) { frage in
                NavigationStack {
                    FreifrageView(frage: frage, ort: heft.kanton, protokoll: heft.freiheft,
                                  beschäftigt: beschäftigt, verfügbar: status == .bereit) { id, schritt in
                        guard phase == .active, freifrage?.id == id.ziel, !beschäftigt else { return }
                        ändern(.freiversuchV1(id, schritt))
                    }
                }
                .interactiveDismissDisabled(beschäftigt)
            }
            .sheet(item: $jahresauftrag) { aufgabe in
                JahresblattView(aufgabe: aufgabe, heft: heft, beschäftigt: beschäftigt, verfügbar: status == .bereit) { kennung, schritt in
                    guard jahresauftrag?.id == kennung.aufgabe, phase == .active, !beschäftigt else { return }
                    ändern(.jahresauftragV1(kennung, schritt))
                }
            }
            .sheet(item: $kapitel) { aufgabe in
                kapitelblatt(aufgabe)
            }
    }

    var body: some View {
        werkstätten
            .environment(\.vorlesegruppe, vorlesegruppe)
            .onDisappear { vorlesegruppe.stoppen() }
            .fileExporter(isPresented: $exportieren, document: export, contentType: .plainText,
                          defaultFilename: "Chnobel-Lernreise") { ergebnis in
                export?.schliessen()
                export = nil
                if case .failure = ergebnis { melde("Der Bericht konnte nicht exportiert werden.") }
                else if verdeckt { schliessen() }
            }
            .onChange(of: exportieren) { _, offen in
                if !offen {
                    export?.schliessen()
                    export = nil
                    if verdeckt && !meldungZeigen { schliessen() }
                }
            }
            .alert("Lernreise", isPresented: $meldungZeigen) {
                Button("OK", role: .cancel) { if verdeckt { schliessen() } }
            } message: { Text(meldung) }
    }

    private func kapitelblatt(_ aufgabe: Transferaufgabe) -> some View {
        NavigationStack {
            TransferView(aufgabe: aufgabe) { angabe in
                guard kapitel?.id == angabe.id, phase == .active, !beschäftigt else { return }
                ändern(.kapitelfrageV1(angabe))
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Schliessen") { kapitel = nil }
                        .accessibilityIdentifier("kapitel-schliessen")
                }
            }
        }
        .fontDesign(.rounded)
        .disabled(beschäftigt)
        .interactiveDismissDisabled(beschäftigt)
        .alert("Der Eintrag konnte nicht bestätigt werden.", isPresented: $kapitelFehler) {
            Button("OK", role: .cancel) { if verdeckt { schliessen() } }
        } message: {
            Text("Dein Entwurf ist noch auf dieser Seite. Nach dem Schliessen kannst du den gespeicherten Stand im Heft prüfen.")
        }
        .accessibilityHidden(phase != .active)
        .overlay {
            if phase != .active { Color(uiColor: .systemBackground).ignoresSafeArea() }
        }
    }

    private func lernwegÖffnen(_ weg: Lektionsweg, _ zumAbschnitt: Bool) {
        guard phase == .active, status == .bereit, !beschäftigt, sitzung == nil,
              lernstart == nil, !zielwege, kartendenken == nil, heft.verfügbar(weg) else { return }
        stoppen()
        if zumAbschnitt {
            übungsziel = weg.abschnitt.id
            zielwege = true
        } else {
            lernstart = .lernweg(weg)
        }
    }

    private func auswählen(_ p: Wiederblick.Punkt) {
        let jetzt = Int64(Date().timeIntervalSince1970)
        guard phase == .active, sitzung == nil, status == .bereit, !beschäftigt,
              wiederholung == nil, heft.verfügbar(p, jetzt: jetzt) else { return }
        stoppen()
        switch p.weg {
        case .lektion(let id):
            if let e = heft.lektionen.letzter(heft.kanton, id) { lernstart = .wiedersehen(e) }
        case .zuggeschichte: ändern(.legewegV1(.öffnen(.zug)))
        case .karte(let id): ändern(.kompass(id))
        case .kurz(let id): freifrage = Freifrage.finden(id)
        case .jahr(let id): jahresauftrag = Jahresauftrag.finden(id.aufgabe)
        case .modul, .modulpause:
            if let aktion = heft.modulaktion(p, jetzt: jetzt) { ändern(aktion) }
        case .atelier(let z): lernstart = .atelier(z)
        case .fallprobe, .denk, .station, .paar, .wort, .satz, .nachricht, .forschen, .übungsweg, .tag, .anwendung: wiederholung = p
        }
    }

    private func schritt(_ aktion: Lernreise.Aktion, für p: Wiederblick.Punkt) {
        guard phase == .active, !beschäftigt, status == .bereit, sitzung == nil, wiederholung == p,
              heft.kanton == p.kanton, heft.stufe == p.klasse else { return }
        ändern(aktion)
    }

    @ViewBuilder private func wiederholen(_ p: Wiederblick.Punkt) -> some View {
        switch p.weg {
        case .fallprobe(let code):
            fallseite(code, schliessen: { wiederholung = nil }) { schritt($0, für: p) }
        case .denk(let id):
            DenkwegeView(heft: heft, beschäftigt: beschäftigt, verfügbar: status == .bereit, start: id) { k, aktion in
                schritt(.denkV1(k, aktion), für: p)
            }
        case .tag(let id):
            TageszieleView(heft: heft, startziel: id, beschäftigt: beschäftigt,
                           verfügbar: status == .bereit) { schritt($0, für: p) }
        case .anwendung(let id, let teil):
            ZielwegeView(heft: heft, beschäftigt: beschäftigt, verfügbar: status == .bereit,
                         startziel: id, startteil: teil) { schritt($0, für: p) }
        case .übungsweg(let id):
            ZielwegeView(heft: heft, beschäftigt: beschäftigt, verfügbar: status == .bereit,
                         startziel: id) { schritt($0, für: p) }
        case .station(let code):
            StationenView(fach: p.fach, heft: heft, beschäftigt: beschäftigt, verfügbar: status == .bereit,
                          startcode: code, wiederholpunkt: p) { schritt($0, für: p) }
        case .paar(let code):
            StationenView(fach: p.fach, heft: heft, beschäftigt: beschäftigt, verfügbar: status == .bereit,
                          paarNachPause: code) { schritt($0, für: p) }
        case .forschen(let id):
            Forscherliste(heft: heft, beschäftigt: beschäftigt, verfügbar: status == .bereit,
                          start: heft.forschen.einstieg(p.kanton, id)) { schritt($0, für: p) }
        case .wort, .satz, .nachricht:
            NavigationStack {
                sprachwiederholung(p)
                    .toolbar {
                        ToolbarItem(placement: .cancellationAction) {
                            Button("Schliessen") { wiederholung = nil }
                                .disabled(beschäftigt).accessibilityIdentifier("rueckblick-schliessen")
                        }
                    }
            }.accessibilityHidden(phase != .active)
            .writingToolsBehavior(.disabled)
            .overlay { if phase != .active { Color(uiColor: .systemBackground).ignoresSafeArea() } }
        default:
            Button("Zurück zur Lernreise") { wiederholung = nil }
        }
    }

    @ViewBuilder private func sprachwiederholung(_ p: Wiederblick.Punkt) -> some View {
        let eintragen: @MainActor (Sprachjournal.Inhalt) -> Void = { inhalt in
            schritt(.spracheV1(p.kanton, p.klasse, heft.sprache.einträge.count + 1, inhalt), für: p)
        }
        if status != .bereit {
            Text("Bitte schliesse die Seite und lade das Heft erneut. Der letzte Schritt ist unklar.")
        } else if case .wort(let code, let r) = p.weg {
            WortkartenView(ort: p.kanton, klasse: p.klasse, fach: p.fach, journal: heft.sprache,
                           eintragen: eintragen, bereit: !beschäftigt, einstieg: (code, r))
                .disabled(beschäftigt)
        } else if case .nachricht(let id, let nr) = p.weg,
                  let serie = Sprachmittlung.angebot(p.fach, klasse: p.klasse, kanton: p.kanton),
                  serie.id == id, let start = Nachrichtenrunde(serie, einzeln: nr) {
            SprachmittlungView(start, heft: SprachmittlungView.Heft(
                journal: heft.sprache, ort: p.kanton, klasse: p.klasse,
                beschäftigt: beschäftigt, verfügbar: status == .bereit, eintragen: eintragen
            )).id(p.id)
        } else if case .satz(let code) = p.weg {
            Satzliste(ort: p.kanton, klasse: p.klasse, fach: p.fach, journal: heft.sprache,
                      bereit: !beschäftigt, eintragen: eintragen, startcode: code)
                .disabled(beschäftigt)
        }
    }

    private var einleitung: String {
        Lernansage.lernreise(stufe: heft.stufe, geprüft: geprüft, mitStimme: stimmenID != nil)
    }

    private func abschnitt(_ titel: String, _ symbol: String) -> some View {
        Label(titel, systemImage: symbol)
            .font(.title2.bold()).accessibilityAddTraits(.isHeader)
            .padding(.top, 6)
    }

    private func angebot(_ titel: String, _ symbol: String, _ id: String, farbe: Color = .blue,
                         aktion: @escaping () -> Void) -> some View {
        Button {
            guard phase == .active, !beschäftigt, status == .bereit, sitzung == nil else { return }
            stoppen()
            aktion()
        } label: {
            HStack(alignment: .center, spacing: 12) {
                Image(systemName: symbol)
                    .font(.title3.bold()).frame(width: 40, height: 40)
                    .background(farbe.opacity(0.18), in: RoundedRectangle(cornerRadius: 12))
                    .accessibilityHidden(true)
                Text(titel).font(.headline)
                    .fixedSize(horizontal: false, vertical: true)
                    .multilineTextAlignment(.leading)
                Spacer(minLength: 0)
            }
            .padding(12)
            .frame(maxWidth: .infinity, minHeight: 72, alignment: .leading)
            .background(.background, in: RoundedRectangle(cornerRadius: 16))
            .overlay { RoundedRectangle(cornerRadius: 16).stroke(farbe.opacity(0.34), lineWidth: 1) }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(titel)
        .accessibilityIdentifier(id)
    }

    private var direkt: some View {
        Reiseraster(gross: schrift.isAccessibilitySize) {
            angebot("Stell eine Frage", "magnifyingglass", "lernreise-suche", farbe: .teal) { lernstart = .suche }
            angebot(zeitpause?.wrappedValue.wartet(profil: profil, fach: .hausaufgaben) == true
                    ? "Hausaufgaben · Entwurf nach der Pause" : "Hausaufgaben",
                    "pencil.and.list.clipboard", "lernreise-hausaufgaben", farbe: .purple) {
                hausaufgaben = true
            }
            angebot("Lernen mit Beispielen", "books.vertical.fill", "lernreise-material") { lernstart = .bibliothek }
            angebot(zeitpause?.wrappedValue.wartet(profil: profil, fach: .deutsch) == true
                    ? "Schreibheft · Entwurf nach der Pause" : "Schreibheft",
                    "square.and.pencil", "lernreise-schreibheft", farbe: .indigo) {
                schreibheftOffen = true
            }
        }
        .sheet(isPresented: $schreibheftOffen) {
            SchreibheftView(rahmen: schreibrahmen, code: "Schreibheft", text: "")
        }
    }

    private var entdecken: some View {
        Group {
            abschnitt("Etwas entdecken", "safari")
            Reiseraster(gross: schrift.isAccessibilitySize, minimum: 318) {
                Button {
                    stoppen()
                    bilder = true
                } label: {
                    BilderEinstieg(weiter: heft.bildheft.runde(.init(heft.kanton, heft.stufe)) != nil)
                        .frame(maxWidth: .infinity, minHeight: 56, alignment: .leading)
                }.buttonStyle(.bordered).accessibilityIdentifier("lernreise-bilder")
                reiseknopf
            }
            Reiseraster(gross: schrift.isAccessibilitySize) {
                angebot("Forscherfälle", "magnifyingglass.circle", "lernreise-forschen", farbe: .teal) {
                    forscherliste = true
                }
                angebot("Meine Übungswege", "signpost.right.and.left.fill", "lernreise-ziele") { übungsziel = nil; zielwege = true }
                angebot("Noch einmal anders", "arrow.triangle.2.circlepath", "lernreise-denkwege", farbe: .indigo) {
                    denkwege = true
                }
                angebot("Medienlabor", "rectangle.on.rectangle", "lernreise-labor", farbe: .purple) { medienlabor = true }
            }
        }
    }

    private var klassenangabe: String { "\(heft.kanton.rawValue) · \(heft.stufe). Klasse" }

    private var fachangebote: some View {
        let fächer = heft.fächer
        return Group {
            abschnitt("Fächer und Themen", "square.grid.2x2")
                .accessibilityValue(Text(klassenangabe))
                .accessibilityIdentifier("lernreise-fachbereich")
                .accessibilityFocused($fokus, equals: .fächer)
                .id(Fokus.fächer)
            Reiseraster(gross: schrift.isAccessibilitySize) {
                ForEach(Stationsfach.allCases.filter { fächer.contains($0.fach) }) { f in
                    angebot(f.name, f.fach.symbol, f.taste, farbe: f.fach.farbe) {
                        stationen = f
                    }
                }
                angebot(Reisefach.bne.titel, Reisefach.bne.symbol, "lernreise-bne", farbe: Reisefach.bne.farbe) {
                    lernstart = .zusammenleben
                }
            }
        }
    }

    private var wiederwahl: some View {
        Wiederleiste(heft: heft, ton: lernstimmen, öffnen: auswählen, werkstätten: {
            stoppen()
            werkstattliste = true
        }, karten: {
            stoppen()
            starten(nil)
        })
        .id("blick-\(heft.kanton.rawValue)-\(heft.stufe)")
        .disabled(beschäftigt || phase != .active)
    }

    private var starttipps: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(einleitung).fixedSize(horizontal: false, vertical: true)
            Button {
                guard phase == .active, !beschäftigt, status == .bereit, sitzung == nil, lernstart == nil else { return }
                stoppen()
                lernstart = .hörwahl
            } label: {
                Label(geprüft && stimmenID != nil ? "Fächer hören" : "Fächer durchblättern", systemImage: "headphones")
                    .font(.headline)
                    .frame(maxWidth: .infinity, minHeight: 44)
            }
            .buttonStyle(.bordered).disabled(beschäftigt || phase != .active)
            .accessibilityIdentifier("lernreise-hoerwahl")
            if stimmenID != nil {
                Reiseraster(gross: schrift.isAccessibilitySize, minimum: 198) {
                    Button { vorlesen(einleitung) } label: {
                        Label("Hilfe hören", systemImage: "speaker.wave.2").frame(minHeight: 44)
                    }.accessibilityIdentifier("lernreise-startton")
                    Button(action: stoppen) {
                        Label("Ton stoppen", systemImage: "stop.circle").frame(minHeight: 44)
                    }.accessibilityIdentifier("lernreise-startstopp")
                }
            }
            if wiedergabeFehlt { Tonhinweis() }
        }
    }

    private var reiseknopf: some View {
        let offen = heft.album.offen(heft.kanton, heft.stufe) != nil
        let buch = !heft.album.seiten(heft.kanton, heft.stufe).isEmpty
        return Button {
            stoppen()
            ausflug = true
        } label: {
            Label(offen ? "Weiter nach Luzern" : buch ? "Meine Reiseseiten · Luzern" : "Mit Zug oder Schiff nach Luzern",
                  systemImage: "map").font(.headline).fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, minHeight: 56, alignment: .leading)
        }.buttonStyle(.bordered).accessibilityIdentifier("lernreise-ausflug")
    }

    private var zielknopf: some View {
        Button {
            stoppen()
            tagesziel = true
        } label: {
            let offen = heft.tagesheft.aktiv(heft.kanton, klasse: heft.stufe) != nil
            Label(offen ? "Mein Tagesziel fortsetzen" : "Mein Tagesziel", systemImage: "target")
                .font(.headline).fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
        }.buttonStyle(.borderedProminent).accessibilityIdentifier("lernreise-tagesziel")
    }

    private var termineKnopf: some View {
        Button {
            stoppen()
            werkstattliste = true
        } label: {
            TimelineView(.periodic(from: .now, by: 60)) { _ in
                let bereit = heft.werkstattplan().filter(\.fällig).count
                Label(bereit > 0 ? "Meine Werkstätten · \(bereit) zum Wiederholen" : "Meine Werkstätten",
                      systemImage: "calendar")
                    .font(.headline).frame(minHeight: 44)
            }
        }.buttonStyle(.bordered).accessibilityIdentifier("lernreise-termine")
    }

    private var rechnenOben: Bool {
        !vertiefung && heft.stufe == 1 &&
            heft.legeeinträge.last?.kanton == heft.kanton &&
            (rechenstart == nil || rechenwahlErledigt)
    }

    private var rechenangebot: some View {
        LegeangebotView(heft: heft) { aufgabe in
            stoppen()
            ändern(.legewegV1(.öffnen(aufgabe)))
        }
    }

    private func auswahl(_ scroll: ScrollViewProxy) -> some View {
        Group {
            Label("Wohin geht die Reise?", systemImage: "map.fill").font(.largeTitle.bold())
                .accessibilityAddTraits(.isHeader).accessibilityFocused($fokus, equals: .titel)
            if rechnenOben { rechenangebot }
            starttipps
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 18) { einstellungen(scroll) }.fixedSize(horizontal: true, vertical: false)
                VStack(alignment: .leading) { einstellungen(scroll) }
            }
            if profilwechsel {
                ProgressView("Die Auswahl wird gespeichert …")
                    .accessibilityIdentifier("lernreise-profilwechsel")
            }
            Text(sprachen).font(.callout).foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityValue(Text(klassenangabe))
                .accessibilityIdentifier("lernreise-sprachen")
                .accessibilityFocused($fokus, equals: .profil)
                .onChange(of: klassenangabe) {
                    // Erst der bestätigte Heftstand ändert den Hinweis.
                    if phase == .active && sichtbar { fokus = .profil }
                }
            direkt
            Weiterwahl(stellen: heft.weiterlernen, ton: lernstimmen, öffnen: weiter)
                .id("weiter-\(heft.kanton.rawValue)-\(heft.stufe)")
                .disabled(beschäftigt || phase != .active)
            wiederwahl
            Reiseraster(gross: schrift.isAccessibilitySize, minimum: 300) {
                zielknopf
                termineKnopf
            }
            Lektionsliste(heft: heft, ton: lernstimmen, abschnitt: { lernwegÖffnen($0, true) }) { eintrag in
                stoppen()
                lernstart = .wiedersehen(eintrag)
            }
            .id("checks-\(heft.kanton.rawValue)-\(heft.stufe)")
            .disabled(beschäftigt || phase != .active)
            entdecken
            fachangebote
            abschnitt("Üben und prüfen", "checklist")
            if !vertiefung {
                PrüfheftView(heft: heft, ton: lernstimmen, üben: { id in
                    stoppen()
                    übungsziel = id
                    zielwege = true
                }, starten: { stoppen(); ändern($0) }, lernen: { lektion in
                    stoppen()
                    if let e = heft.lektionen.wiedereinstieg(lektion, kanton: heft.kanton, klasse: heft.stufe) {
                        lernstart = .wiedersehen(e)
                    } else { lernstart = .aufgabe(lektion) }
                }, anwenden: { aufgabe in
                    stoppen()
                    kapitel = aufgabe
                }, prüfen: { aufgabe in
                    stoppen()
                    jahresauftrag = aufgabe
                }, frei: { frage in
                    stoppen()
                    freifrage = frage
                })
                .id("pruefheft-\(heft.kanton.rawValue)-\(heft.stufe)")
            }
            if !vertiefung && heft.stufe == 1 && !rechnenOben &&
                (rechenstart == nil || rechenwahlErledigt) { rechenangebot }
            if !heft.pausen.isEmpty {
                Text("Letzte Pausen").font(.title2.bold()).accessibilityAddTraits(.isHeader)
                if heft.pausen.count > 3 {
                    Text("Weitere Pausen findest du bei der jeweiligen Klasse und dem Fach.")
                        .font(.callout)
                }
                ForEach(heft.pausen.suffix(3).reversed(), id: \.nummer) { r in
                    Button {
                        ändern(.fortsetzen(r.nummer))
                    } label: {
                        let titel = r.wiederholung ? "Wiederholen" :
                            (r.istModultest ? "Modultest · " : (r.vertiefung ? "Vertiefen · " : "")) + (r.karten.first?.fach.titel ?? "Karten")
                        Label("\(titel) · \(r.kanton.rawValue), \(r.stufe). Klasse · Karte \(r.index + 1) von \(r.karten.count)",
                              systemImage: "play.circle.fill")
                            .multilineTextAlignment(.leading).frame(minHeight: 44)
                    }
                    .accessibilityIdentifier("lernreise-pause-\(r.nummer)")
                }
            }
            if !heft.fachmerkliste.isEmpty || heft.pause(fach: nil) != nil {
                Button { starten(nil) } label: {
                    Label("Wiederholen", systemImage: "arrow.clockwise.circle.fill").frame(minHeight: 44)
                }
                .buttonStyle(.borderedProminent).accessibilityIdentifier("lernreise-wiederholen")
                Text("Hier wiederholst du Spielkarten mit Tipp oder mit einer anderen als der passenden Antwort. Modulfragen findest du in «Lernchecks und Jahresbilanz».")
                    .font(.callout).foregroundStyle(.secondary)
            }
            Button {
                vertiefung.toggle()
            } label: {
                Label(vertiefung ? "Zurück zu allen Fächern" : "Vertiefen · weitere Karten",
                      systemImage: vertiefung ? "square.grid.2x2" : "square.stack.3d.up.fill")
                    .font(.headline).frame(minHeight: 44)
            }
            .buttonStyle(.bordered).accessibilityIdentifier("lernreise-wechsel")
            if vertiefung {
                Text("Vertiefen").font(.title2.bold()).accessibilityAddTraits(.isHeader)
                Text("Wähle eines dieser Fächer für drei zusätzliche Karten. Deine erste Runde bleibt erhalten.")
            }
            abschnitt("Mit drei Karten spielen", "rectangle.stack")
            Reiseraster(gross: schrift.isAccessibilitySize, minimum: 212) {
                ForEach(vertiefung ? heft.vertiefungsfächer : heft.fächer, id: \.self) { fach in
                    fachKnopf(fach)
                }
            }
            Group {
                LernkompassView(heft: heft, ton: lernstimmen, weiter: lernwegÖffnen, starten: { ändern($0) }, beispiel: { lektion in
                    stoppen()
                    lernstart = .aufgabe(lektion)
                }, anschluss: { angebot in
                    guard phase == .active, status == .bereit, !beschäftigt, sitzung == nil,
                          kartendenken == nil, heft.nimmtAn(angebot, angebot.start) else { return }
                    stoppen()
                    kartendenken = angebot
                })
            }
            Divider()
            if case .lernen(let öffnen) = auftrag {
                Button {
                    stoppen()
                    öffnen()
                } label: {
                    Label("Reisebuch für Erwachsene", systemImage: "lock.fill")
                        .font(.headline).frame(minHeight: 44)
                }.accessibilityIdentifier("lernreise-reisebuch")
            }
        }
    }

    @ViewBuilder private var berichtSichern: some View {
        let umfang = Berichtsposten.vorschau(posten, für: ausgewählt)
        if posten.isEmpty {
            Text("Wenn ein Eintrag im Reisebuch vorliegt, kannst du hier einen Bericht sichern.")
                .foregroundStyle(.secondary)
        } else {
            DisclosureGroup {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Wähle die Bereiche für die Textdatei. Jeder gewählte Bereich umfasst alle gespeicherten Einträge dieses Profils aus allen Klassen und beiden Kantonen. Die Filter bei den Lernzielen gelten nur für die Ansicht.")
                        .font(.callout)
                    ForEach(posten) { eintrag in
                        Toggle(isOn: Binding(get: { ausgewählt.contains(eintrag.id) }, set: { wert in
                            if wert { ausgewählt.insert(eintrag.id) }
                            else { ausgewählt.remove(eintrag.id) }
                        })) {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(eintrag.id.rawValue).font(.headline)
                                if eintrag.id == .stationen {
                                    Text("Enthält auch abgeschlossene Forscherfälle und «Noch einmal anders» mit Auswahl, Hilfen und Selbsteinschätzung.")
                                        .font(.callout)
                                }
                                if eintrag.id == .sprachen {
                                    Text("Beim Satzbau enthält die Datei das Beispiel, den Vergleich, die Art der Eingabe und die Zahl der geöffneten Hilfen. Sie zeigt auch, ob Satzteile eingeblendet waren. Eigene Sätze werden nicht exportiert.")
                                        .font(.callout)
                                }
                                Text(eintrag.anzahl == 1 ? "1 Eintrag" : "\(eintrag.anzahl) Einträge")
                                    .foregroundStyle(.secondary)
                            }
                            .fixedSize(horizontal: false, vertical: true)
                        }
                        .frame(minHeight: 48)
                        Divider()
                    }
                    Button(ausgewählt.count == posten.count ? "Auswahl leeren" : "Alle Bereiche auswählen") {
                        if ausgewählt.count == posten.count { ausgewählt.removeAll() }
                        else { ausgewählt = Set(posten.map(\.id)) }
                    }
                    .frame(minHeight: 44)
                    .accessibilityIdentifier("lernreise-alle-bereiche")
                    if ausgewählt.contains(.jahr) {
                        Text("Bei Jahresaufträgen sind auch geöffnete Blätter, Hilfen, eigene Angaben, Lesefassung, Tonstatus, bestätigte Kontrollfragen, Vergleich und Wiedereinstieg möglich.")
                    }
                    Text("Je nach Bereich stehen Aufgaben, Zeiten, Hilfen, Vorlesewünsche, Antworten, Arbeitsschritte, eigene Angaben und offene Termine in der Datei. Freie Eingabetexte, Skizzen, vollständige Bildraster, Tonaufnahmen und Profilnamen bleiben draussen.")
                    Text("Für das Sichern ist eine neue Gerätefreigabe nötig. Eine Kopie bleibt am gewählten Ort bestehen, auch nach dem Löschen in der App.")
                    Text("\(ausgewählt.count) von \(posten.count) Bereichen ausgewählt")
                        .font(.headline)
                    if let umfang {
                        Text(umfang)
                            .fixedSize(horizontal: false, vertical: true)
                            .accessibilityIdentifier("lernreise-berichtsumfang")
                    } else if !ausgewählt.isEmpty {
                        Text("Die Auswahl ist nicht mehr aktuell. Leere die Auswahl und wähle die Bereiche erneut.")
                    }
                    Button("Bericht sichern") { geschützt(.exportieren) }
                        .frame(minHeight: 44)
                        .buttonStyle(.borderedProminent)
                        .disabled(ausgewählt.isEmpty || umfang == nil)
                        .accessibilityIdentifier("lernreise-export")
                }
                .padding(.vertical, 10)
            } label: {
                Label("Bericht zusammenstellen", systemImage: "doc.text")
                    .font(.headline).frame(minHeight: 48)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .accessibilityIdentifier("lernreise-berichtsauswahl")
        }
    }

    private var bericht: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Dieses Reisebuch schliesst nach einer Minute und beim Verlassen der App.")
                .font(.callout)
            berichtSichern
            FamilienzieleView(heft: heft)
            if !heft.album.ausflüge.isEmpty {
                DisclosureGroup("Nach Luzern · bestätigte Wahlen") {
                    Text("Die Halte und Zeiten gehören zum Spiel. Eine gespeicherte Reise ist keine Leistungsstufe.")
                    ForEach(Array(heft.album.ausflüge.compactMap(\.bericht).suffix(20).reversed().enumerated()),
                            id: \.offset) { _, eintrag in
                        Text(eintrag).fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
            Lektionsbericht(heft: heft.lektionen)
            Denkbericht(buch: heft.denkbuch)
            if !heft.atelier.blätter.isEmpty {
                DisclosureGroup("Matheatelier · gemerkte Vergleiche") {
                    Text("Die letzten 20 gemerkten Blätter. Nur die geprüften Zahlenfelder zählen hier. Der eigene Rechenweg und weitere Hilfe bleiben offen. Wähle «Lernstationen», um alle gemerkten Blätter zu exportieren.")
                    ForEach(Array(heft.atelier.blätter.suffix(20).reversed().enumerated()), id: \.offset) { _, b in
                        Text(b.bericht).fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
            Bildbericht(heft: heft.bildheft)
            FragequellenView()
            BildquellenView()
            Tagesbericht(heft: heft.tagesheft)
            Freibericht(heft: heft)
            if !heft.jahresmappe.blätter.isEmpty {
                Jahresbericht(mappe: heft.jahresmappe)
            }
            familienbericht
            if !heft.alleVormerkungen.isEmpty {
                Text("Frei gewählte Übungstermine im Bildprofil · \(heft.alleVormerkungen.count). Sie geben keine Auskunft über gelöste Aufgaben oder das Behalten.")
            }
            if !heft.sprache.einträge.isEmpty {
                DisclosureGroup("Wortkarten, Sätze und Nachrichten · \(heft.sprache.einträge.count) Einträge") {
                    Text("Bis zu 20 Einträge. Beim Satzbau siehst du das Beispiel, den Vergleich, die Art der Eingabe, die Zahl der geöffneten Hilfen und ob Satzteile eingeblendet waren. Eigene Sätze stehen nicht im Heft. Ein Tonstart belegt kein Zuhören.")
                    ForEach(Array(heft.sprache.einträge.suffix(20).reversed().enumerated()), id: \.offset) { _, e in
                        if e.zeit > 0 { Text(Date(timeIntervalSince1970: TimeInterval(e.zeit)).formatted()) }
                        Text(e.bericht)
                    }
                }
            }
            if !heft.forschen.abschlüsse.isEmpty {
                DisclosureGroup("Forscherfälle · \(heft.forschen.abschlüsse.count) abgeschlossene Runden") {
                    Text("Bis zu 20 Einträge. Die Beobachtung stammt aus einer Geschichte. Eine Auswahl belegt keine eigene praktische Durchführung.")
                    ForEach(Array(heft.forschen.abschlüsse.suffix(20).reversed().enumerated()), id: \.offset) { _, b in
                        if b.zeit > 0 { Text(Date(timeIntervalSince1970: TimeInterval(b.zeit)).formatted()) }
                        Text(b.bericht)
                    }
                }.accessibilityIdentifier("eltern-forschen")
            }
            if !heft.deutschjournal.einträge.isEmpty {
                DisclosureGroup("Deutsch vertiefen · \(heft.deutschjournal.einträge.count) Aufgabenpaare") {
                    Text("Die letzten 20 abgeschlossenen Paare. Die Einschätzungen stammen vom Kind. Die Tonanfrage sagt nichts über Wiedergabe oder Hörverstehen aus. Textsuche, freie Notizen und Zeichnungen bleiben ausserhalb des Journals. Wähle «Lernstationen», um alle abgeschlossenen Deutschpaare zu exportieren.")
                    ForEach(Array(heft.deutschjournal.einträge.suffix(20).reversed().enumerated()), id: \.offset) { _, e in
                        if e.zeit > 0 { Text(Date(timeIntervalSince1970: TimeInterval(e.zeit)).formatted()) }
                        if let b = Deutschvertiefung.finden(e.blatt.id.code) {
                            Text(b.ziel).bold()
                            Text(e.rückblick)
                            Text(b.stoff2)
                            Text(b.wechsel)
                            Text("Zum Besprechen").font(.headline)
                            Text(b.rueckfrage)
                            Text(b.grenze).font(.callout)
                        }
                    }
                }.accessibilityIdentifier("eltern-deutschpaar")
            }
            if !heft.ratsbuch.blätter.isEmpty {
                DisclosureGroup("Klassenrat · \(heft.ratsbuch.blätter.count) Runden") {
                    Text("Die letzten 20 Runden. Die Wahl zur Sachfrage, Hilfen und eigene Angaben bleiben getrennt. Wenn du «Lernstationen» auswählst, enthält die Datei alle Klassenratsrunden.")
                    ForEach(Array(heft.ratsbuch.blätter.suffix(20).reversed())) { b in
                        Divider()
                        if b.beginn > 0 { Text(Date(timeIntervalSince1970: TimeInterval(b.beginn)).formatted()) }
                        Text(b.bericht)
                    }
                }.accessibilityIdentifier("eltern-klassenrat")
            }
            if !heft.zahlenheft.blätter.isEmpty {
                DisclosureGroup("Zahlenaufgaben · \(heft.zahlenheft.blätter.count) Versuche") {
                    Text("Die letzten 20 begonnenen Versuche. Wenn du «Lernstationen» auswählst, enthält die Datei alle begonnenen Zahlenaufgaben. Das Heft speichert den Vergleich, die benutzten Hilfen und die eigene Einschätzung. Aus einem Treffer kann man den gesuchten Wert ableiten.")
                    ForEach(Array(heft.zahlenheft.blätter.suffix(20).reversed())) { b in
                        if b.beginn > 0 { Text(Date(timeIntervalSince1970: TimeInterval(b.beginn)).formatted()) }
                        if let q = Zahlenauftrag.finden(b.id.code) {
                            Text(q.frage).font(.headline)
                        }
                        Text(b.bericht)
                    }
                }.accessibilityIdentifier("eltern-zahlenaufgaben")
            }
            if !heft.mathejournal.einträge.isEmpty {
                DisclosureGroup("Mathe vertiefen · \(heft.mathejournal.einträge.count) Aufgabenpaare") {
                    Text("Die letzten 20 Vergleiche. Die Aussagen stammen vom Kind. Die App kennt die geöffneten Hilfen, prüft aber keine eigenen Rechnungen oder Zeichnungen. Die Pause richtet sich nach der Gerätezeit beim Start. Wähle «Lernstationen», um alle abgeschlossenen Mathepaare zu exportieren.")
                    ForEach(Array(heft.mathejournal.einträge.suffix(20).reversed().enumerated()), id: \.offset) { _, e in
                        if e.zeit > 0 { Text(Date(timeIntervalSince1970: TimeInterval(e.zeit)).formatted()) }
                        if let b = Mathevertiefung.finden(e.blatt.id.code) {
                            Text(b.ziel).bold()
                            Text(e.rückblick)
                            Text(b.wechsel)
                            Text("Zum Besprechen").font(.headline)
                            Text(b.rueckfrage)
                            Text(b.grenze).font(.callout)
                        }
                    }
                }.accessibilityIdentifier("eltern-mathepaar")
            }
            if !heft.stationen.belege.isEmpty {
                DisclosureGroup("Lernstationen · \(heft.stationen.belege.count) bestätigte Antworten") {
                    Text("Bis zu 20 Kontrollfragen. Das Heft prüft weder die eigene Zeichnung noch die Erklärung oder die zweite Aufgabe. Einschätzungen zur ersten Idee und zur zweiten Aufgabe stammen vom Kind. Auch das Öffnen des zweiten Vergleichs steht im Bericht. Im Sport wird der Plan verglichen. Die Bewegung bleibt unbeobachtet. Bei Musik erscheinen Rhythmuswahl und Rastervergleich. Hören und Aufführung bleiben offen. Beim Gestalten erscheinen gewählte Ideen, Änderungen, eigene Einschätzungen und Vergleiche.")
                    ForEach(Array(heft.stationen.belege.suffix(20).reversed().enumerated()), id: \.offset) { _, b in
                        if b.zeit > 0 { Text(Date(timeIntervalSince1970: TimeInterval(b.zeit)).formatted()) }
                        Text(b.bericht)
                    }
                }
            }
            if !heft.medienmappe.blätter.isEmpty {
                DisclosureGroup("Medienlabor · \(heft.medienmappe.blätter.count) Kartenrunden") {
                    Text("Die letzten 20 begonnenen Runden. Wenn du «Medienlabor» auswählst, enthält die Datei alle begonnenen Kartenrunden. Vorlesen ist eine Anfrage, die eigene Angabe bleibt ungeprüft.")
                    ForEach(Array(heft.medienmappe.blätter.suffix(20).reversed())) { b in
                        Divider()
                        if b.beginn > 0 { Text(Date(timeIntervalSince1970: TimeInterval(b.beginn)).formatted()) }
                        Text(b.bericht)
                    }
                }.accessibilityIdentifier("eltern-medienfolgen")
            }
            if !heft.laborjournal.belege.isEmpty {
                DisclosureGroup("Medienlabor · \(heft.laborjournal.belege.count) bestätigte Antworten") {
                    Text("Bis zu 20 Verständnisfragen. Die praktische Ausführung bleibt offen.")
                    ForEach(Array(heft.laborjournal.belege.suffix(20).reversed().enumerated()), id: \.offset) { _, b in
                        if b.zeit > 0 { Text(Date(timeIntervalSince1970: TimeInterval(b.zeit)).formatted()) }
                        Text(b.bericht)
                    }
                }
            }
            if !heft.zieljournal.belege.isEmpty { ZielberichtView(journal: heft.zieljournal) }
            if !heft.kapitelnotizen.isEmpty { kapitelbericht }
            if !heft.legeeinträge.isEmpty { legebericht }
            LernzielregisterView(kanton: heft.kanton, stufe: heft.stufe)
                .id("\(heft.kanton.rawValue)-\(heft.stufe)")
            if heft.verlauf.isEmpty { Text("Hier erscheinen deine bestätigten Auswahlantworten.") }
            else {
                Text("Bis zu 20 Antworten aus allen Klassen und Kantonen mit Erklärungen und Hilfen.")
                    .foregroundStyle(.secondary)
                ForEach(Array(heft.verlauf.suffix(20).reversed().enumerated()), id: \.offset) { _, eintrag in
                    zeile(eintrag, datum: true)
                }
            }
            Divider()
            Label("Zurücksetzen", systemImage: "lock.fill").font(.headline)
            Text("Das Löschen braucht eine neue Gerätefreigabe. Bereits gesicherte Berichte bleiben erhalten.")
                .font(.body)
            löschenKnopf
        }
        .padding(.vertical, 12)
        .privacySensitive()
        .accessibilityIdentifier("lernreise-elternbericht")
    }

    private var kapitelbericht: some View {
        DisclosureGroup("Kapitelaufgaben · Selbstauskünfte") {
            VStack(alignment: .leading, spacing: 12) {
                Text("Die letzten 20 eigenen Angaben. Die App hat die Ausführung und den Inhalt nicht geprüft.")
                ForEach(Array(heft.kapitelnotizen.suffix(20).reversed().enumerated()), id: \.offset) { _, notiz in
                    Divider()
                    Text("\(notiz.kanton.rawValue) · \(notiz.aufgabe.stufe). Klasse · \(notiz.aufgabe.fach.titel)")
                    Text(notiz.aufgabe.titel).font(.headline)
                    if notiz.zeit > 0 {
                        Text(Date(timeIntervalSince1970: TimeInterval(notiz.zeit)), style: .date)
                    } else { Text("Zeit offen") }
                    Text("Selbstauskunft · «" + notiz.angabe.art.text + "»")
                    Text(notiz.angabe.hilfen)
                    if let bezug = Kapitelbezug.für(notiz.aufgabe.id, kanton: notiz.kanton) {
                        Kapitelzeile(bezug: bezug)
                    } else if let thema = Lehrplanbezug.für(notiz.aufgabe.id, kanton: notiz.kanton) {
                        DisclosureGroup("Thema und Aussagegrenze") {
                            Text(thema.ziel)
                            Text(thema.grenze)
                            ForEach(thema.quellen, id: \.self) { q in
                                Text(verbatim: q.url).font(.footnote).fixedSize(horizontal: false, vertical: true)
                            }
                        }
                    }
                    Text("Zum Besprechen · " + notiz.aufgabe.weiter).font(.callout)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .accessibilityIdentifier("lernreise-kapitelbericht")
    }

    private var legebericht: some View {
        DisclosureGroup("Rechenwege · letzte 20 Einträge") {
            VStack(alignment: .leading, spacing: 10) {
                ForEach(Array(heft.legeeinträge.suffix(20).reversed().enumerated()), id: \.offset) { _, eintrag in
                    Divider()
                    Text(eintrag.aufgabe.titel + " · " + eintrag.kanton.rawValue).font(.headline)
                    if eintrag.zeit > 0 {
                        Text(Date(timeIntervalSince1970: TimeInterval(eintrag.zeit)), style: .date)
                    } else { Text("Zeit offen") }
                    Text(eintrag.aufgabe.runde.auftrag)
                    Text(eintrag.text)
                    Text("Zum Besprechen · " + eintrag.rückfrage).font(.callout)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .accessibilityIdentifier("lernreise-legebericht")
    }

    @ViewBuilder private var familienbericht: some View {
        let kompass = Lernkompass(heft: heft)
        if !kompass.themen.isEmpty {
            DisclosureGroup("Zu Hause üben · \(heft.kanton.rawValue) · \(heft.stufe). Klasse") {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Die Auswahl zeigt keinen Lösungsweg. Weitere Hilfe ausserhalb der Karte bleibt unbekannt.")
                    if kompass.zeitUnklar {
                        Text("Zeitangaben sind teilweise unklar. Für diese Antworten gibt es keinen verlässlichen Abstand.")
                    }
                    ForEach(kompass.themen) { thema in
                        Divider()
                        Text(thema.lektion.fach.titel + " · " + thema.lektion.titel)
                            .font(.headline)
                        Text("Kartentipp geöffnet \(thema.mitTipp) · Vorlesen angefragt \(thema.mitVorlesewunsch)")
                        if let a = thema.letzteOhneKartentipp {
                            Text("Letzte Wahl ohne Kartentipp").font(.subheadline.bold())
                            Text(a.karte.frage)
                            Text("«" + a.karte.antworten[a.wahl] + "»" + (a.passt ? " passte." : " passte noch nicht."))
                            if a.tonAngefordert { Text("Vorlesen wurde angefragt.") }
                        } else {
                            Text("Bei jeder bestätigten Antwort war der Kartentipp beim Prüfen offen.")
                        }
                        Text("Gemeinsam ausprobieren").font(.subheadline.bold())
                        Text(thema.lektion.anwenden)
                        DisclosureGroup("Beispiel zum Vergleichen") { Text(thema.lektion.vergleich) }
                    }
                }
                .padding(.vertical, 12)
            }
        }
    }

    private var sprachen: String {
        if heft.stufe < 3 { return "Ab der 3. Klasse kommt die erste Fremdsprache dazu." }
        if heft.stufe >= 5 { return "Du kannst Englisch und Französisch entdecken." }
        return heft.kanton == .luzern ? "Englisch · Französisch ab der 5. Klasse"
                                      : "Französisch · Englisch ab der 5. Klasse"
    }

    @ViewBuilder private func einstellungen(_ scroll: ScrollViewProxy) -> some View {
        Menu {
            ForEach(Reisekanton.allCases, id: \.self) { ort in
                Button(ort.rawValue) { ändern(.profil(ort, heft.stufe)) }
                    .accessibilityAddTraits(heft.kanton == ort ? .isSelected : [])
            }
        } label: {
            Label(heft.kanton.rawValue, systemImage: "mappin.and.ellipse").frame(minHeight: 44)
        }
        .buttonStyle(.bordered).accessibilityIdentifier("lernreise-kanton")
        Menu {
            ForEach(1...6, id: \.self) { stufe in
                Button("\(stufe). Klasse") { ändern(.profil(heft.kanton, stufe)) }
                    .accessibilityAddTraits(heft.stufe == stufe ? .isSelected : [])
            }
        } label: {
            Label("\(heft.stufe). Klasse", systemImage: "graduationcap.fill").frame(minHeight: 44)
        }
        .buttonStyle(.bordered).accessibilityIdentifier("lernreise-klasse")
        Button {
            guard phase == .active, !beschäftigt, status == .bereit, sitzung == nil else { return }
            stoppen()
            scroll.scrollTo(Fokus.fächer, anchor: .top)
            fokus = .fächer
        } label: {
            Label("Zu den Fächern", systemImage: "square.grid.2x2")
                .multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
                .frame(minHeight: 44)
        }
        .buttonStyle(.bordered)
        .accessibilityValue(Text(klassenangabe))
        .accessibilityIdentifier("lernreise-zu-faechern")
    }

    private func fachKnopf(_ fach: Reisefach) -> some View {
        let fortsetzen = heft.passendePause(fach: fach, vertiefung: vertiefung) != nil
        return Button { starten(fach) } label: {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Image(systemName: fach.symbol).font(.title2)
                        .frame(width: 48, height: 48)
                        .background(fach.farbe.opacity(0.21), in: RoundedRectangle(cornerRadius: 15))
                    Spacer()
                    Image(systemName: fortsetzen ? "play.circle.fill" : "arrow.up.right")
                        .foregroundStyle(.secondary)
                }
                .accessibilityHidden(true)
                Text(fach.titel).font(.title3.bold())
                Text(fortsetzen ? "Weiterlernen" : "3 Karten").font(.callout).foregroundStyle(.secondary)
            }
            .multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
            .padding(18).frame(maxWidth: .infinity, minHeight: 155, alignment: .topLeading)
            .background(.background, in: RoundedRectangle(cornerRadius: 22))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain).accessibilityIdentifier((vertiefung ? "lernreise-vertiefen-" : "lernreise-fach-") + fach.rawValue)
    }

    @ViewBuilder
    private func aufgabe(_ runde: Lernreise.Runde, _ karte: Reisekarte) -> some View {
        Label((runde.istModultest ? "Modultest · " : (runde.vertiefung ? "Vertiefen · " : "")) + karte.fach.titel, systemImage: karte.fach.symbol)
            .font(.title2.bold()).accessibilityFocused($fokus, equals: .titel)
        Text("Karte \(runde.index + 1) von \(runde.karten.count) · \(runde.stufe). Klasse · \(runde.kanton.rawValue)")
            .font(.headline).accessibilityIdentifier("lernreise-stand")
        ProgressView(value: Double(runde.index + 1), total: Double(runde.karten.count))
            .tint(.teal).accessibilityHidden(true)
        Kartenkopf(karte: karte, runde: runde, stimmen: kartenstimmen, bereit: geprüft,
                   fehlt: wiedergabeFehlt, tonStoppen: stoppen, abspielen: { feld, id in
                       karteHören(feld, stimme: id, in: runde)
                   })
            .id(karte.id)
        ForEach(karte.antworten.indices, id: \.self) { i in
            wahlKnopf(runde, karte, i)
        }
        if runde.tipp {
            Label(karte.tipp, systemImage: "lightbulb.fill")
                .font(.headline).fixedSize(horizontal: false, vertical: true)
                .id(Fokus.tipp).accessibilityFocused($fokus, equals: .tipp)
                .accessibilityIdentifier("lernreise-hilfe")
            if (karte.fach == .englisch || karte.fach == .franzoesisch), Modulfrage.finden(karte.id) != nil {
                lernstimmen.tasten("Tipp hören", karte.tipp, karte)
            }
        }
        if let antwort = runde.abgabe {
            VStack(alignment: .leading, spacing: 12) {
                Label(rückmeldung(antwort), systemImage: antwort.passt ? "checkmark.circle.fill" : "magnifyingglass")
                    .font(.title2.bold()).accessibilityFocused($fokus, equals: .antwort)
                    .accessibilityIdentifier("lernreise-feedback")
                Text(karte.grund).font(.title3).fixedSize(horizontal: false, vertical: true)
                    .accessibilityLabel(Text(karte.sprechtext(karte.grund)))
            }
            .frame(maxWidth: .infinity, alignment: .leading).padding(20)
            .background(.background, in: RoundedRectangle(cornerRadius: 18)).id(Fokus.antwort)
            if let frage = Modulfrage.finden(karte.id) {
                if !antwort.passt, let kurs = Grundkurs.finden(frage.abschnitt) {
                    GrundkursKnopf(kurs: kurs, kennung: "modul-grundlage", stoppen: stoppen)
                        .id("vorübung-" + karte.id)
                }
                lernstimmen.tasten("Erklärung hören", karte.grund, karte)
                GegenfrageView(frage: frage, antwort: antwort, ton: lernstimmen)
                    .id(karte.id)
            } else if let tipp = ReiseMathe.rückfrage(karte, wahl: antwort.wahl) {
                Text(tipp).font(.title3).fixedSize(horizontal: false, vertical: true)
                    .accessibilityLabel(Text(karte.sprechtext(tipp)))
                    .accessibilityIdentifier("lernreise-rechenspur")
                lernstimmen.tasten("Deine Wahl prüfen", tipp, karte)
            }
            if let pause = heft.pauseVorNächsterKarte {
                Text("Die nächste Karte hast du in einer anderen Runde angefangen. Deine Antwort hier bleibt gespeichert.")
                Button {
                    stoppen()
                    ändern(.pausenwechselV1(von: runde.nummer, zu: pause.nummer))
                } label: {
                    Label("Angefangene Karte fortsetzen", systemImage: "play.circle.fill").frame(minHeight: 44)
                }
                .buttonStyle(.borderedProminent).controlSize(.large)
                .keyboardShortcut(.defaultAction).accessibilityIdentifier("lernreise-pausenwechsel")
            } else {
                Button(runde.index + 1 == runde.karten.count ? "Runde abschliessen" : "Nächste Karte") {
                    stoppen()
                    ändern(.weiter)
                }
                .buttonStyle(.borderedProminent).controlSize(.large)
                .keyboardShortcut(.defaultAction).accessibilityIdentifier("lernreise-weiter")
            }
        } else {
            if karte.fach == .mathematik {
                let art = Rechenwahl.stellen(unter: karte.antworten)
                Button {
                    stoppen()
                    nurRechnung = false
                    schreiben = true
                } label: {
                    Label(art == .uhr ? "Uhrzeit schreiben" : (art == .geld ? "Franken und Rappen schreiben" : "Auf dem Blatt rechnen"),
                          systemImage: "pencil.and.scribble").frame(minHeight: 44)
                }
                .accessibilityIdentifier("lernreise-schreiben")
                if art != nil {
                    Button {
                        stoppen()
                        nurRechnung = true
                        schreiben = true
                    } label: {
                        Label("Rechnung ausprobieren", systemImage: "plus.forwardslash.minus").frame(minHeight: 44)
                    }
                    .accessibilityIdentifier("lernreise-rechnung")
                }

            }
            if !runde.tipp {
                Button {
                    stoppen()
                    ändern(.tipp)
                } label: {
                    Label("Tipp zeigen", systemImage: "lightbulb").frame(minHeight: 44)
                }.accessibilityIdentifier("lernreise-tipp")
            }
            Button("Auswahl prüfen") {
                stoppen()
                ändern(.prüfen)
            }
            .disabled(runde.wahl == nil)
            .buttonStyle(.borderedProminent).controlSize(.large)
            .keyboardShortcut(.defaultAction).accessibilityIdentifier("lernreise-pruefen")
        }
        if let frage = Modulfrage.finden(karte.id) {
            if let hilfe = frage.hilfe {
                if runde.tipp || runde.abgabe != nil {
                    DisclosureGroup("Ein anderer Fall zum Vergleichen") {
                        VStack(alignment: .leading, spacing: 12) {
                            Text(hilfe.beispiel)
                                .accessibilityLabel(Text(karte.sprechtext(hilfe.beispiel)))
                                .accessibilityIdentifier("modul-beispiel")
                            lernstimmen.tasten("Beispiel vorlesen", hilfe.beispiel, karte)
                        }.onDisappear { stoppen() }
                    }.id(karte.id + "-beispiel").frame(minHeight: 44)
                }
                Text("Aus dem Abschnitt · " + hilfe.seite.titel).font(.callout)
                beispielKnopf(runde, hilfe.seite)
            }
            if runde.abgabe == nil {
                Button("Frage ohne Antwort überspringen") {
                    stoppen()
                    ändern(.modulAuslassenV1)
                }.frame(minHeight: 44).accessibilityIdentifier("modul-auslassen")
            }
        } else if let lektion = Lernmaterial.zurKarte(karte) {
            beispielKnopf(runde, lektion)
        }
        Button {
            stoppen()
            ändern(.beenden)
        } label: {
            Label("Pause und zurück zu den Fächern", systemImage: "pause.circle").frame(minHeight: 44)
        }.accessibilityIdentifier("lernreise-pausieren")
    }

    private var lernstimmen: Lernstimmen {
        Lernstimmen(stimmen: kartenstimmen, geprüft: geprüft, fehlt: wiedergabeFehlt, stoppen: stoppen) { text, id in
            guard phase == .active, sichtbar, !beschäftigt, sitzung == nil,
                  !vortrag.bearbeitet(text, stimmenID: id) else { return }
            stoppen()
            vortrag.sprich(text, stimmenID: id) { wiedergabeFehlt = true }
        }
    }

    private func beispielKnopf(_ runde: Lernreise.Runde, _ lektion: Lernlektion) -> some View {
        let mitTipp = runde.abgabe == nil && !runde.tipp
        return Button {
            stoppen()
            if mitTipp { ändern(.tipp, lernhilfe: lektion) }
            else { lernstart = .aufgabe(lektion) }
        } label: {
            Label(mitTipp ? "Beispiel mit Tipp öffnen" : "Beispiel anschauen", systemImage: "book.fill")
                .frame(minHeight: 44)
        }
        .accessibilityHint(mitTipp ? "Öffnet die Lernseite und merkt den Tipp für diese Karte." : "Öffnet die Lernseite.")
        .accessibilityIdentifier("lernreise-beispiel")
    }

    private func wahlKnopf(_ runde: Lernreise.Runde, _ karte: Reisekarte, _ i: Int) -> some View {
        let plätze: [Kartenstimme.Teil] = [.erste, .zweite, .dritte]
        let ansage = karte.lesefelder(tipp: false).first { $0.id == plätze[i] }?.gesprochen
            ?? karte.sprechtext(karte.antworten[i])
        let gewählt = runde.wahl == i
        let passt = runde.abgabe != nil && karte.richtig == i
        return Button { ändern(.wählen(i)) } label: {
            let layout = schrift.isAccessibilitySize
                ? AnyLayout(VStackLayout(alignment: .leading, spacing: 8))
                : AnyLayout(HStackLayout(spacing: 12))
            layout {
                HStack(spacing: 8) {
                    Image(systemName: gewählt ? "largecircle.fill.circle" : "circle")
                    if passt { Image(systemName: "checkmark.seal.fill") }
                }
                .accessibilityHidden(true)
                Text(karte.antworten[i])
                    .fixedSize(horizontal: false, vertical: true).multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .font(.title3.bold())
            .padding(.horizontal, 18).padding(.vertical, 12).frame(minHeight: 62)
            .background(.background, in: RoundedRectangle(cornerRadius: 18))
            .overlay {
                RoundedRectangle(cornerRadius: 18)
                    .strokeBorder(gewählt ? Color.accentColor : Color.secondary.opacity(0.3),
                                  lineWidth: gewählt ? 3 : 1)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain).disabled(runde.abgabe != nil)
        .accessibilityLabel(Text(ansage + (passt ? ". Passende Antwort" : "")))
        .accessibilityAddTraits(gewählt ? .isSelected : [])
        .keyboardShortcut(KeyEquivalent(Character(String(i + 1))), modifiers: [])
        .accessibilityIdentifier("lernreise-wahl-\(i)")
    }

    private func rückmeldung(_ antwort: Lernreise.Antwort) -> String {
        if antwort.passt { return antwort.mitTipp ? "Deine Auswahl passt. Beim Prüfen war der Tipp offen." : "Deine Auswahl passt." }
        return "Hier passt «" + antwort.karte.antworten[antwort.karte.richtig] + "»."
    }

    @ViewBuilder private func ziel(_ runde: Lernreise.Runde) -> some View {
        Label(runde.ausgelassen > 0 ? "Deine Runde" : "Am Ziel!", systemImage: "flag.checkered")
            .font(.largeTitle.bold()).accessibilityAddTraits(.isHeader)
            .accessibilityFocused($fokus, equals: .titel).accessibilityIdentifier("lernreise-ziel")
        if runde.ausgelassen > 0 {
            Text("Übersprungen · \(runde.ausgelassen). Bestätigte Antworten · \(runde.antworten.count).")
                .accessibilityIdentifier("modul-anzahl")
            Text("Übersprungene Fragen zählen nicht als Antwort.")
        } else {
            Text("Du hast alle Antworten dieser Runde bestätigt. Hier kannst du sie nochmals anschauen.")
        }
        Button("Zurück zu den Fächern") { ändern(.beenden) }
            .buttonStyle(.borderedProminent).controlSize(.large)
            .keyboardShortcut(.defaultAction).accessibilityIdentifier("lernreise-ende")
        anschlussfragen()
        ForEach(runde.antworten, id: \.karte.id) { antwort in zeile(antwort, datum: false) }
    }

    @ViewBuilder private func anschlussfragen() -> some View {
        let angebote = heft.modulangebote
        if !angebote.isEmpty {
            Text("Was möchtest du noch üben?").font(.title2.bold()).accessibilityAddTraits(.isHeader)
            ForEach(angebote) { angebot in
                modulangebot(angebot)
            }
        }
    }

    private func modulangebot(_ angebot: Lernreise.Modulangebot) -> some View {
        let offen = angebot.anlass == .übersprungen
        let kennung = offen ? "modul-nachlesen-" : "modul-beispiel-nachher-"
        let titel = angebot.wiederholung ? "Andere Frage wiederholen" : "Andere Frage ausprobieren"
        return VStack(alignment: .leading, spacing: 12) {
            Text(angebot.titel).font(.headline).accessibilityAddTraits(.isHeader)
            Text(angebot.hinweis)
            if let beispiel = heft.nachlesen(angebot) {
                Button {
                    guard sichtbar, phase == .active, status == .bereit, !beschäftigt,
                          sitzung == nil, lernstart == nil, let seite = heft.nachlesen(angebot) else { return }
                    stoppen()
                    lernstart = .aufgabe(seite)
                } label: {
                    Label("Beispiel · " + beispiel.titel, systemImage: "book")
                        .multilineTextAlignment(.leading).frame(minHeight: 44)
                }
                .accessibilityHint("Öffnet das Beispiel zur letzten Frage in diesem Thema. Danach kommst du hierher zurück.")
                .accessibilityIdentifier(kennung + angebot.id)
            }
            Button {
                guard sichtbar, phase == .active, status == .bereit, !beschäftigt,
                      sitzung == nil, lernstart == nil, let aktion = heft.modulwechsel(angebot) else { return }
                stoppen()
                ändern(aktion)
            } label: {
                Label(titel, systemImage: "arrow.right.circle")
                    .multilineTextAlignment(.leading).frame(minHeight: 44)
            }
            .buttonStyle(.bordered)
            .accessibilityLabel(Text(titel + " · " + angebot.titel))
            .accessibilityHint("Beginnt eine neue Runde mit einer Frage zu diesem Thema.")
            .accessibilityIdentifier("modul-andere-" + angebot.id)
            lernstimmen.deutsch("Hinweis hören", angebot.titel + ". " + angebot.hinweis, id: "modul-weg-" + angebot.id)
        }
        .padding(16).frame(maxWidth: .infinity, alignment: .leading)
        .background(.background, in: RoundedRectangle(cornerRadius: 18))
    }

    private func zeile(_ a: Lernreise.Antwort, datum: Bool) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            if datum {
                Text("\(a.karte.fach.titel) · \(a.kanton.rawValue) · \(a.karte.stufe). Klasse")
                if a.zeit == 0 { Text("Zeit unbekannt").foregroundStyle(.secondary) }
                else {
                    Text(Date(timeIntervalSince1970: TimeInterval(a.zeit)), style: .date)
                        .foregroundStyle(.secondary)
                }
            }
            let felder = a.karte.lesefelder(tipp: false)
            let frage = Text(a.karte.frage).font(.headline)
            if let auftrag = felder.first(where: { $0.id == .auftrag }),
               let lesetext = felder.first(where: { $0.id == .lesetext }) {
                frage.accessibilityRepresentation {
                    VStack {
                        Text(auftrag.gesprochen).accessibilityAddTraits(.isHeader)
                        Text(lesetext.gesprochen)
                    }
                }
                if !datum {
                    Lesefenster(text: lesetext.text, fach: lesetext.sprache,
                                ort: "rueckblick-" + a.karte.id, beimÖffnen: stoppen)
                }
            } else {
                frage.accessibilityLabel(Text(a.karte.sprechtext(a.karte.frage)))
            }
            Text("Deine Wahl war «" + a.karte.antworten[a.wahl] + "».")
            Text(rückmeldung(a)).font(.headline)
            Text(a.karte.grund).accessibilityLabel(Text(a.karte.sprechtext(a.karte.grund)))
            if !datum, !felder.isEmpty {
                ModulantwortTon(a: a, ton: lernstimmen)
                lernstimmen.tasten("Erklärung hören", a.karte.grund, a.karte)
            }
            if a.mitTipp { Label("Tipp geöffnet", systemImage: "lightbulb") }
            if a.tonAngefordert {
                Label("Vorlesen gewählt", systemImage: "speaker.wave.2")
                Text(a.vorlesebericht).font(.callout)
            }
        }
        .font(.body).frame(maxWidth: .infinity, alignment: .leading)
        .padding(16).background(.background, in: RoundedRectangle(cornerRadius: 18))
    }

    private var löschenKnopf: some View {
        Button("Lernreise zurücksetzen", role: .destructive) { löschen = true }
            .frame(minHeight: 44).accessibilityIdentifier("lernreise-loeschen")
    }

    private func starten(_ fach: Reisefach?) {
        stoppen()
        let extra = fach != nil && vertiefung
        if let runde = heft.passendePause(fach: fach, vertiefung: extra) { ändern(.fortsetzen(runde.nummer)) }
        else if let fach, extra { ändern(.zusatzrunde(fach)) }
        else if fach == .mathematik { ändern(.klassenmathe) }
        else if let fach { ändern(.fachrunde(fach)) }
        else { ändern(.fachwiederholenV2) }
    }

    /// Die Ansicht kann während des Lesens verschwinden oder eine neue
    /// Freigabe bekommen. Ein späteres Ergebnis darf dann nichts verändern.
    private func laden(_ id: UUID) async {
        guard !Task.isCancelled, ladeauftrag == id else { return }
        do {
            guard let basis else { throw Reisezeichen.Fehler.prüfung }
            let (ort, daten) = try await Reiseablage.gemeinsam.öffnen(
                in: basis, für: profil, freigabe: sitzung
            ) { Data(SHA256.hash(data: $0)).base64EncodedString() }
            guard !Task.isCancelled, ladeauftrag == id else { return }
            if let sitzung, !sitzung.gültig(für: profil) { schliessen(); return }
            schreibort = ort
            ausgewählt.removeAll()
            posten = []
            switch daten {
            case .bereit(let geladen):
                schaden = nil
                heft = geladen
                if sitzung != nil { posten = geladen.berichtsposten }
                vertiefung = heft.runde?.vertiefung ?? false
                status = .bereit
            case .beschädigt(let befund):
                schaden = befund
                status = .beschädigt
            }
        } catch {
            guard !Task.isCancelled, ladeauftrag == id else { return }
            schreibort = nil
            schaden = nil
            status = .fehler
        }
    }

    /// Erst lokal sichern, dann die bestätigte Rückmeldung zeigen.
    private func ändern(_ aktion: Lernreise.Aktion, danach: String? = nil, lernhilfe: Lernlektion? = nil,
                        ton: (Kartenstimme.Bezug, String, String)? = nil) {
        // Auch ein noch sichtbares Blatt kann nach dem Zeitstopp einen
        // Tastendruck liefern. Bereits angenommene Sicherungen laufen weiter.
        guard sitzung == nil, phase == .active, eingabeErlaubt(),
              status == .bereit, !beschäftigt, let ort = schreibort else {
            if case .kapitelfrageV1 = aktion { kapitelFehler = true }
            return
        }
        let alt = heft
        var neu = alt
        guard neu.anwenden(aktion) else {
            if case .kapitelfrageV1 = aktion { kapitelFehler = true }
            return
        }
        // Auch die Übernahme aus dem Schreibblatt führt über diesen Weg.
        // Eine ungültige oder bereits gewählte Antwort unterbricht nichts.
        if case .wählen = aktion { stoppen() }
        if case .profil = aktion {
            stoppen()
            profilwechsel = true
        }
        if let ton { kartenton.vormerken(ton.0) }
        beschäftigt = true
        Task { @MainActor [neu] in
            defer {
                profilwechsel = false
                beschäftigt = false
            }
            do {
                try await Reiseablage.gemeinsam.sichern(ort, neu: neu, nach: alt)
                heft = neu
                if neu.legeweg != nil || neu.runde != nil || alt.legeweg != nil || alt.runde != nil {
                    rechenwahlErledigt = true
                }
                if case .kapitelfrageV1 = aktion { kapitel = nil }
                if let r = neu.runde, !r.wiederholung { vertiefung = r.vertiefung }
                if let danach, sichtbar { vorlesen(danach) }
                if let ton { tonStarten(ton.0, text: ton.1, stimme: ton.2) }
                if let lernhilfe, sichtbar, phase == .active { lernstart = .aufgabe(lernhilfe) }
            } catch {
                stoppen()
                status = .fehler
                if case .kapitelfrageV1 = aktion { kapitelFehler = true }
            }
        }
    }

    private func melde(_ text: String) {
        meldung = text
        meldungZeigen = true
    }

    private func abbrechen() {
        sicherung?.abbrechen()
        sicherung = nil
        abfrage?.invalidate()
        abfrage = nil
    }

    private func geschützt(_ aktion: Freigabe) {
        guard !beschäftigt, sichtbar, phase == .active, abfrage == nil, !verdeckt else { return }
        guard let freigabe = sitzung, freigabe.gültig(für: profil) else { schliessen(); return }
        guard let ort = schreibort else { return }
        let erwartet: Reisespeicher.Lesestand
        let zweck: Buchauftrag.Zweck
        if status == .beschädigt, let schaden, schaden.schutz == .beschädigt, aktion == .löschen {
            erwartet = .beschädigt(schaden)
            zweck = .beschädigt
        } else {
            guard status == .bereit, schaden == nil else { return }
            erwartet = .bereit(heft)
            zweck = aktion == .löschen ? .zurücksetzen : .export(ausgewählt)
        }
        guard let aufgabe = Buchauftrag(profil: profil, zweck: zweck, sitzung: freigabe) else { return }
        sicherung = aufgabe
        let kontext = LAContext()
        abfrage = kontext
        beschäftigt = true
        Task { @MainActor in
            defer {
                if abfrage === kontext { abbrechen() }
                beschäftigt = false
            }
            let zweck = switch aktion {
            case .exportieren: "Bericht der Lernreise sichern"
            case .löschen: "Lernreise löschen"
            }
            let erlaubt = await Gerätecode.erlaubt(zweck, kontext: kontext)
            // Der Systemdialog kann die App kurz inaktiv machen. Ein Wechsel
            // in den Hintergrund entwertet die Anfrage auch nach der Rückkehr.
            for _ in 0..<20 where phase == .inactive && abfrage === kontext {
                try? await Task.sleep(for: .milliseconds(50))
            }
            guard sichtbar, abfrage === kontext, sicherung === aufgabe,
                  phase == .active, ContinuousClock.now < aufgabe.ende else {
                if sitzung != nil { schliessen() }
                return
            }
            if let sitzung, !sitzung.gültig(für: profil) { schliessen(); return }
            guard erlaubt else {
                melde("Der Gerätecode wurde nicht bestätigt. Die Lernreise bleibt unverändert.")
                return
            }
            do {
                switch aktion {
                case .löschen:
                    // Die vorherige Kinderansicht darf auch bei Sitzungsende
                    // während des Wartens keinen veralteten Stand zeigen.
                    if case .lesen(_, let vorbereiten, _) = auftrag, !vorbereiten() { schliessen(); return }
                    try await Reiseablage.gemeinsam.entfernen(ort, erwartet: erwartet, auftrag: aufgabe)
                    schaden = nil
                    schliessen()
                case .exportieren:
                    guard case .bereit(let stand) = erwartet else { return }
                    let text = try await Reiseablage.gemeinsam.ausgeben(ort, erwartet: stand, auftrag: aufgabe)
                    guard sichtbar, abfrage === kontext, phase == .active else { schliessen(); return }
                    guard let sitzung, sitzung.gültig(für: profil) else { schliessen(); return }
                    export = Reisedokument(text: text, sitzung: sitzung)
                    exportieren = true
                }
            } catch {
                status = .fehler
                if verdeckt { melde("Aktion nicht bestätigt. Lade den Stand erneut.") }
            }
        }
    }

    private func karteHören(_ feld: Kartenstimme.Feld, stimme: String, in runde: Lernreise.Runde) {
        guard phase == .active, sichtbar, !beschäftigt, heft.runde == runde, let karte = runde.karte else { return }
        var text = feld.gesprochen
        if let abgabe = runde.abgabe, feld.id == .ganzeKarte {
            text += " " + karte.sprechtext(rückmeldung(abgabe) + " " + karte.grund)
        }
        if vortrag.bearbeitet(text, stimmenID: stimme) { return }
        stoppen()
        if runde.abgabe != nil {
            vortrag.sprich(text, stimmenID: stimme) { wiedergabeFehlt = true }
        } else if let bezug = runde.bezug(feld.id) {
            ändern(.kartentonV1(bezug, .anfragen), ton: (bezug, text, stimme))
        }
    }

    private func tonStarten(_ bezug: Kartenstimme.Bezug, text: String, stimme: String) {
        guard sichtbar, phase == .active, kartenton.erlaubt(bezug, in: heft) else { return }
        vortrag.sprich(text, stimmenID: stimme, gestartet: {
            tonAntwort(bezug, start: true)
        }, fehlt: {
            tonAntwort(bezug, start: false)
        })
    }

    private func tonAntwort(_ bezug: Kartenstimme.Bezug, start: Bool) {
        guard phase == .active, sichtbar, !beschäftigt, kartenton.erlaubt(bezug, in: heft) else { return }
        kartenton.stoppen()
        wiedergabeFehlt = !start
        ändern(.kartentonV1(bezug, .rückmeldung(gestartet: start)))
    }

    private func vorlesen(_ text: String) {
        guard phase == .active, let stimmenID else { return }
        wiedergabeFehlt = false
        vortrag.sprich(text, stimmenID: stimmenID) {
            if self.stimmenID == stimmenID { wiedergabeFehlt = true }
        }
    }

    private func stoppen() {
        kartenton.stoppen()
        wiedergabeFehlt = false
        vortrag.stoppe()
    }
}

/// Die gedruckte Fassung bleibt unverändert. Mit VoiceOver sind Auftrag
/// und Lerntext einzeln erreichbar. Die Wahl wird erst unten bestätigt.
@MainActor
private struct Kartenkopf: View {
    let karte: Reisekarte
    let runde: Lernreise.Runde
    let stimmen: [Reisefach: String]
    let bereit: Bool
    let fehlt: Bool
    let tonStoppen: () -> Void
    let abspielen: (Kartenstimme.Feld, String) -> Void
    @State private var auswahl = false

    var body: some View {
        let felder = karte.lesefelder(tipp: runde.tipp)
        VStack(alignment: .leading, spacing: 12) {
            frage(felder)
            Lesefenster(text: karte.frage, fach: karte.fach, ort: "karte", beimÖffnen: tonStoppen).id(karte.id)
            if let auftrag = felder.first {
                taste(auftrag)
                DisclosureGroup(isExpanded: $auswahl) {
                    VStack(alignment: .leading, spacing: 10) {
                        lesefassung(felder)
                        ForEach(felder.dropFirst()) { feld in taste(feld) }
                        if bereit && felder.contains(where: { stimmen[$0.sprache] == nil }) {
                            Text("Für einzelne Teile fehlt eine Stimme. Du kannst sie auf der Karte lesen.")
                                .font(.callout).accessibilityIdentifier("karte-stimme-fehlt")
                        }
                        if runde.abgabe == nil && !runde.kartenstimme.einträge.isEmpty {
                            Text(runde.kartenstimme.bericht).font(.callout)
                                .accessibilityIdentifier("karte-tonstand")
                        }
                    }
                } label: {
                    Label("Einzeln hören", systemImage: "list.bullet").frame(minHeight: 44)
                        .accessibilityIdentifier("karte-einzeln")
                }
                if let ganz = felder.last, ganz.id == .ganzeKarte, !auswahl {
                    taste(ganz)
                }
                if !bereit { Text("Stimmen werden gesucht.").font(.callout) }
                if fehlt { Tonhinweis() }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20).background(karte.farbeHintergrund, in: RoundedRectangle(cornerRadius: 24))
    }

    @ViewBuilder private func frage(_ felder: [Kartenstimme.Feld]) -> some View {
        let text = Text(karte.frage).font(.title.bold()).lineSpacing(5)
            .fixedSize(horizontal: false, vertical: true)
        if let auftrag = felder.first, let wort = felder.first(where: { $0.id == .lesetext }) {
            text.accessibilityRepresentation {
                VStack {
                    Text(auftrag.gesprochen).accessibilityAddTraits(.isHeader).accessibilityIdentifier("lernreise-frage")
                    Text(wort.gesprochen).accessibilityIdentifier("karte-lesetext")
                }
            }
        } else {
            text.accessibilityLabel(Text(karte.sprechtext(karte.frage)))
                .accessibilityAddTraits(.isHeader).accessibilityIdentifier("lernreise-frage")
        }
    }

    @ViewBuilder private func lesefassung(_ felder: [Kartenstimme.Feld]) -> some View {
        if let auftrag = felder.first, let wort = felder.first(where: { $0.id == .lesetext }) {
            Text(auftrag.text).font(.headline).accessibilityIdentifier("karte-auftrag-text")
            Text(wort.text).accessibilityLabel(Text(wort.gesprochen))
                .accessibilityIdentifier("karte-lesen-text")
            DisclosureGroup("Frage im Wortlaut") { Text(karte.frage) }.frame(minHeight: 44)
        }
        Text("Die Antwortknöpfe zum Auswählen findest du unter der Karte.").font(.callout)
    }

    private func taste(_ feld: Kartenstimme.Feld) -> some View {
        let id = stimmen[feld.sprache]
        let titel = feld.id == .ganzeKarte ? "Karte hören" : feld.id.titel + " hören"
        return Button {
            if let id { abspielen(feld, id) }
        } label: {
            Label(titel, systemImage: "speaker.wave.2.fill")
                .multilineTextAlignment(.leading).frame(minHeight: 44)
        }
        .disabled(id == nil)
        .accessibilityValue(id != nil ? feld.sprache.titel : (bereit ? "Keine Stimme verfügbar" : "Wird geladen"))
        .accessibilityIdentifier("karte-ton-" + feld.id.rawValue)
    }
}

private extension Reisekarte {
    var farbeHintergrund: Color { fach.farbe.opacity(0.12) }
}

enum Gerätecode {
    @MainActor static func erlaubt(_ zweck: String, kontext: LAContext) async -> Bool {
        guard let schutz = SecAccessControlCreateWithFlags(nil, kSecAttrAccessibleWhenPasscodeSetThisDeviceOnly,
                                                            .devicePasscode, nil) else { return false }
        return await withCheckedContinuation { antwort in
            kontext.evaluateAccessControl(schutz, operation: .useItem, localizedReason: zweck) { ok, fehler in
                antwort.resume(returning: ok && fehler == nil)
            }
        }
    }
}

private struct Reisedokument: FileDocument {
    static var readableContentTypes: [UTType] { [.plainText] }
    private let puffer: Berichtsübergabe

    init(text: String, sitzung: Buchfreigabe.Sitzung) {
        puffer = Berichtsübergabe(text: text, sitzung: sitzung)
    }

    init(configuration: ReadConfiguration) throws {
        throw CocoaError(.fileReadUnsupportedScheme)
    }

    func schliessen() { puffer.schliessen() }

    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        try puffer.mitDaten { FileWrapper(regularFileWithContents: $0) }
    }
}

@MainActor
private struct Weiterwahl: View {
    let stellen: [Weiterstelle]
    let ton: Lernstimmen
    let öffnen: (Weiterstelle) -> Void
    @State private var mehr = false
    @State private var suche = ""
    @State private var fach: Reisefach?

    var body: some View {
        if let erste = stellen.first {
            let fächer = Weiterstelle.fächer(in: stellen)
            let treffer = Weiterstelle.sichtbar(stellen, ausgeklappt: mehr, suche: suche, fach: fach)
            let oben = !mehr || stellen.count == 1 || (suche.isEmpty && fach == nil)
            VStack(alignment: .leading, spacing: 10) {
                Label("Hier weitermachen", systemImage: "bookmark.fill")
                    .font(.headline).accessibilityAddTraits(.isHeader)
                if oben { knopf(erste, kennung: "weiter-zuletzt") }
                if stellen.count > 1 {
                    Button {
                        ton.stoppen()
                        mehr.toggle()
                        if !mehr { zurücksetzen() }
                    } label: {
                        Label(mehr ? "Weniger zeigen" : "Weitere offene Aufgaben (\(stellen.count - 1))",
                              systemImage: mehr ? "chevron.up" : "chevron.down")
                            .frame(minHeight: 44)
                    }
                    .accessibilityIdentifier("weiter-mehr")
                    .accessibilityValue(mehr ? "Aufgeklappt" : "Zugeklappt")
                    if mehr { liste(treffer.dropFirst(oben ? 1 : 0), zuletzt: erste, fächer: fächer) }
                }
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 18))
            .onChange(of: stellen) {
                ton.stoppen()
                if stellen.count <= 1 { zurücksetzen(); mehr = false }
                else if let fach, !fächer.contains(fach) { self.fach = nil }
            }
            .onChange(of: suche) { ton.stoppen() }
            .onChange(of: fach) { ton.stoppen() }
        }
    }

    private func zurücksetzen() {
        suche = ""
        fach = nil
    }

    @ViewBuilder private func liste(_ weitere: ArraySlice<Weiterstelle>, zuletzt: Weiterstelle,
                                   fächer: [Reisefach]) -> some View {
        if fächer.count > 1 || (!fächer.isEmpty && stellen.contains(where: { $0.fach == nil })) {
            Menu {
                Button("Alle Fächer") { fach = nil }
                ForEach(fächer, id: \.self) { f in
                    Button(f.titel) { fach = f }
                        .accessibilityIdentifier("weiter-fach-" + f.rawValue)
                }
            } label: {
                Label(fach?.titel ?? "Alle Fächer", systemImage: "line.3.horizontal.decrease.circle")
                    .frame(minHeight: 44)
            }
            .accessibilityIdentifier("weiter-fach")
        }
        TextField("Titel, Teil oder Fach suchen", text: $suche)
            .textFieldStyle(.roundedBorder)
            .textInputAutocapitalization(.never)
            .autocorrectionDisabled()
            .writingToolsBehavior(.disabled)
            .frame(minHeight: 44)
            .accessibilityIdentifier("weiter-suche")
        if weitere.isEmpty {
            Text("Dazu ist gerade keine Aufgabe offen.")
                .accessibilityIdentifier("weiter-leer")
        }
        if !suche.isEmpty || fach != nil {
            Button("Alle zeigen") { zurücksetzen() }.frame(minHeight: 44)
                .accessibilityIdentifier("weiter-alle")
        }
        LazyVStack(alignment: .leading, spacing: 8) {
            ForEach(weitere) { stelle in
                knopf(stelle, kennung: stelle.id == zuletzt.id ? "weiter-zuletzt" : "weiter-" + stelle.id)
            }
        }
    }

    @ViewBuilder private func knopf(_ stelle: Weiterstelle, kennung: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Button { öffnen(stelle) } label: {
                VStack(alignment: .leading, spacing: 6) {
                    Label(stelle.titel, systemImage: "play.circle.fill").font(.headline)
                    Text(stelle.hinweis).font(.callout).foregroundStyle(.primary)
                }
                .fixedSize(horizontal: false, vertical: true)
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, minHeight: 48, alignment: .leading)
                .padding(.vertical, 4)
            }
            .buttonStyle(.bordered)
            .accessibilityLabel(stelle.bedienlabel)
            .accessibilityHint("An dieser Stelle weitermachen.")
            .accessibilityIdentifier(kennung)
            if ton.stimmen[.deutsch] != nil {
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 16) { vorlesen(stelle, kennung) }.fixedSize(horizontal: true, vertical: false)
                    VStack(alignment: .leading) { vorlesen(stelle, kennung) }
                }
            } else if ton.geprüft && kennung == "weiter-zuletzt" {
                Text("Deutsche Stimme fehlt. Du kannst hier mitlesen.").font(.callout)
                    .accessibilityIdentifier("weiter-ton-fehlt")
            }
        }
    }

    @ViewBuilder private func vorlesen(_ stelle: Weiterstelle, _ kennung: String) -> some View {
        ton.taste("Titel hören", stelle.ansage, .deutsch)
            .accessibilityLabel("Titel hören. " + stelle.ansage)
            .accessibilityIdentifier(kennung + "-ton")
        Button("Ton stoppen", action: ton.stoppen)
            .frame(minHeight: 44).accessibilityIdentifier(kennung + "-stopp")
        if ton.fehlt { Tonhinweis() }
    }
}

/// Die Kinderseite bleibt von der geschützten Erwachsenenansicht getrennt.
/// Nur abgeschlossene und ausdrücklich übernommene Seiten kommen ins Album.
@MainActor
private struct Luzernfahrt: View {
    let heft: Lernreise
    let wunsch: Reiseweg?
    let beschäftigt, verfügbar, stimme, tonfehler: Bool
    let lesen: (String) -> Void
    let stoppen: () -> Void
    let senden: (Lernreise.Aktion) -> Void
    @Environment(\.scenePhase) private var phase
    @Environment(\.dismiss) private var schliessen
    @Environment(\.dynamicTypeSize) private var grösse
    @State private var seite: Int?
    @AccessibilityFocusState private var fokus: Ziel?
    private enum Ziel: Hashable { case kopf, hilfe, wahl(Int), ergebnis, ort, eintrag }
    private var blatt: Ausflug? { heft.album.offen(heft.kanton, heft.stufe) }
    private var seiten: [Ausflug] { heft.album.seiten(heft.kanton, heft.stufe) }
    private var rückblick: Ausflug? { seiten.first { $0.nummer == seite } }
    private var ziel: Ziel {
        if !verfügbar || rückblick != nil { return .kopf }
        if blatt?.ort != nil { return .eintrag }
        if blatt?.vorgemerkt != nil { return .ort }
        if blatt?.fahrt?.halt?.bestätigt == true { return .ergebnis }
        if let i = blatt?.fahrt?.halt?.wahl { return .wahl(i) }
        if blatt?.fahrt?.halt?.hilfe == true { return .hilfe }
        return .kopf
    }
    private var titel: String {
        if !verfügbar { return "Bitte öffne die Lernreise erneut." }
        if let rückblick { return rückblick.seitentitel }
        if let f = blatt?.fahrt { return "\(f.weg.name) · Halt \(f.position + 1) von 3" }
        return blatt?.angekommen == true ? "Willkommen in Luzern!" : "Meine Reise nach Luzern"
    }

    var body: some View {
        NavigationStack {
            ScrollViewReader { scroll in
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        Text(titel).font(.title.bold()).accessibilityAddTraits(.isHeader)
                            .accessibilityIdentifier("ausflug-titel").id(Ziel.kopf)
                            .accessibilityFocused($fokus, equals: .kopf)
                        if !verfügbar {
                            Text("Der letzte Schritt konnte nicht bestätigt werden.")
                                .accessibilityIdentifier("ausflug-speicherfehler")
                        } else if let rückblick {
                            buchseite(rückblick)
                        } else if let f = blatt?.fahrt, let h = f.halt {
                            unterwegs(f, h)
                        } else {
                            übersicht
                        }
                    }
                    .disabled(beschäftigt || !verfügbar || phase != .active)
                    .frame(maxWidth: 720, alignment: .leading).padding(20)
                    .frame(maxWidth: .infinity)
                }
                .onChange(of: ziel, initial: true) {
                    scroll.scrollTo(ziel, anchor: .top)
                    fokus = ziel
                }
                .onChange(of: blatt?.fahrt?.halt?.hilfe) { alt, neu in
                    // Ein neu geöffneter Tipp hat Vorrang vor der bereits
                    // gewählten Zahl. Beim Wiedereinstieg gilt die Wahl.
                    guard alt == false, neu == true, blatt?.fahrt?.halt?.wahl != nil else { return }
                    scroll.scrollTo(Ziel.hilfe, anchor: .top)
                    fokus = .hilfe
                }
                .onChange(of: blatt?.seitentitel) {
                    guard ziel == .eintrag else { return }
                    scroll.scrollTo(Ziel.eintrag, anchor: .top)
                    fokus = .eintrag
                }
                .onChange(of: titel) {
                    guard ziel == .kopf else { return }
                    scroll.scrollTo(Ziel.kopf, anchor: .top)
                    fokus = .kopf
                }
                .onChange(of: blatt?.nummer) { alt, neu in
                    if let alt, neu == nil, seiten.contains(where: { $0.nummer == alt }) { seite = alt }
                }
                .onChange(of: seite) {
                    stoppen()
                    scroll.scrollTo(Ziel.kopf, anchor: .top)
                    fokus = .kopf
                }
            }
            .background(Color(uiColor: .systemGroupedBackground))
            .fontDesign(.rounded).navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(blatt == nil ? "Schliessen" : "Pause") {
                        stoppen()
                        schliessen()
                    }.disabled(beschäftigt).accessibilityIdentifier("ausflug-schliessen")
                }
                ToolbarItem(placement: .primaryAction) {
                    Button("Stopp", action: stoppen).accessibilityLabel("Vorlesen stoppen")
                        .accessibilityIdentifier("ausflug-stopp")
                }
            }
        }
        .interactiveDismissDisabled(beschäftigt)
        .privacySensitive().opacity(phase == .active ? 1 : 0)
        .accessibilityHidden(phase != .active)
        .onChange(of: phase) { if phase != .active { stoppen() } }
        .onDisappear { stoppen() }
    }

    private func zug(_ schritt: Ausflug.Schritt) {
        guard verfügbar, !beschäftigt, phase == .active else { return }
        senden(.ausflugV1(heft.kanton, heft.stufe, heft.album.revision, schritt))
    }

    private func symbol(_ weg: Ausflug.Weg) -> Reiseweg { weg == .zug ? .zug : .schiff }

    @ViewBuilder private func ton(_ text: String) -> some View {
        if stimme {
            Button { stoppen(); lesen(text) } label: {
                Label("Vorlesen", systemImage: "speaker.wave.2").frame(minHeight: 44)
            }.buttonStyle(.bordered).accessibilityIdentifier("ausflug-vorlesen")
        }
        if !stimme || tonfehler {
            Text("Der Ton ist gerade nicht verfügbar. Du kannst alles hier mitlesen.")
                .font(.callout).fixedSize(horizontal: false, vertical: true)
        }
    }

    private func wahl(_ text: String, bild: String, aktiv: Bool, id: String,
                      aktion: @escaping () -> Void) -> some View {
        Button(action: aktion) {
            HStack(alignment: .center, spacing: 12) {
                Image(systemName: bild).font(.title2)
                Text(text).font(.headline).fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                Image(systemName: aktiv ? "checkmark.circle.fill" : "circle")
            }
            .padding(12).frame(minHeight: 52).contentShape(Rectangle())
            .background(.background, in: RoundedRectangle(cornerRadius: 15))
            .overlay {
                RoundedRectangle(cornerRadius: 15)
                    .strokeBorder(aktiv ? Color.accentColor : Color.secondary.opacity(0.35), lineWidth: aktiv ? 3 : 1)
            }
        }
        .multilineTextAlignment(.leading).buttonStyle(.plain).accessibilityLabel(Text(Lernansage.fahrplan(text)))
        .accessibilityAddTraits(aktiv ? .isSelected : []).accessibilityIdentifier(id)
    }

    private var wege: [Ausflug.Weg] { wunsch == .schiff ? [.schiff, .zug] : [.zug, .schiff] }

    @ViewBuilder private var übersicht: some View {
        let info = blatt?.kartenansage ?? "Wähle den Zug oder das Schiff. Drei Halte führen nach Luzern. Jeder Weg zählt, auch mit Tipp. Die Fahrpläne gehören zum Spiel."
        LuzernPanorama(weg: blatt?.vorgemerkt.map { symbol($0) } ?? wunsch)
            .aspectRatio(2.65, contentMode: .fit).clipShape(RoundedRectangle(cornerRadius: 18))
            .accessibilityHidden(true)
        if let blatt, blatt.angekommen {
            ankunft(blatt)
        } else {
            Text(info)
            ton(info)
        }
        ForEach(wege, id: \.self) { weg in
            let f = blatt?.fahrten.first { $0.weg == weg }
            if f?.fertig != true {
                let prefix = f != nil ? "Weiter mit dem " : (blatt?.angekommen == true ? "Auch mit dem " : "Mit dem ")
                let orte = Fahrplan.karten(weg, klasse: heft.stufe).map(\.ort).joined(separator: " · ")
                Button { zug(.fahren(weg)) } label: {
                    VStack(alignment: .leading, spacing: 6) {
                        Label(prefix + weg.name, systemImage: symbol(weg).symbol).font(.title3.bold())
                        Text(orte).font(.callout).fixedSize(horizontal: false, vertical: true)
                    }.frame(maxWidth: .infinity, minHeight: 50, alignment: .leading).padding(8)
                }
                .buttonStyle(.bordered).multilineTextAlignment(.leading)
                .accessibilityIdentifier("ausflug-fahren-" + weg.rawValue)
            }
        }
        if let blatt, !blatt.angekommen, blatt.fahrten.contains(where: \.fertig) {
            Text("Du bist in Luzern. Bring auch die angefangene Fahrt zu Ende. Dann kannst du beide Wege vergleichen.")
        }
        if !seiten.isEmpty {
            Text("Mein Reisebuch").font(.title2.bold()).accessibilityAddTraits(.isHeader)
            ForEach(seiten, id: \.nummer) { s in
                Button { seite = s.nummer } label: {
                    Label("Seite \(s.nummer) · " + s.seitentitel, systemImage: "book")
                        .frame(minHeight: 46).multilineTextAlignment(.leading)
                }.buttonStyle(.bordered).accessibilityIdentifier("ausflug-seite-\(s.nummer)")
            }
        }
    }

    @ViewBuilder private func ankunft(_ a: Ausflug) -> some View {
        Text(a.kartenansage).font(.headline)
        ton(a.kartenansage)
        ForEach(a.fahrten, id: \.weg) { f in
            wahl(f.weg == .zug ? "Den Zug ins Buch nehmen" : "Das Schiff ins Buch nehmen",
                 bild: symbol(f.weg).symbol,
                 aktiv: a.vorgemerkt == f.weg, id: "ausflug-merken-" + f.weg.rawValue) {
                zug(.vormerken(f.weg))
            }
        }
        if a.vorgemerkt != nil {
            Text("Was möchtest du in Luzern entdecken?").font(.headline).id(Ziel.ort)
                .accessibilityFocused($fokus, equals: .ort)
            ForEach(a.ortswahl, id: \.self) { ort in
                wahl(ort.name, bild: "mappin", aktiv: a.ort == ort, id: "ausflug-ort-" + ort.rawValue) {
                    zug(.ort(ort))
                }
            }
            if let ort = a.ort {
                Text(a.seitentitel).font(.headline).id(Ziel.eintrag)
                    .accessibilityFocused($fokus, equals: .eintrag)
                Text(ort.idee)
                Button("Seite ins Reisebuch eintragen") { zug(.eintragen) }
                    .buttonStyle(.borderedProminent).controlSize(.large)
                    .accessibilityIdentifier("ausflug-eintragen")
            }
        }
    }

    @ViewBuilder private func einzelton(_ text: String?, _ titel: String, _ id: String) -> some View {
        if stimme, let text {
            Button {
                guard phase == .active, !beschäftigt else { return }
                lesen(text)
            } label: {
                Image(systemName: "speaker.wave.2.fill").frame(width: 44, height: 44)
            }
            .buttonStyle(.bordered)
            .accessibilityLabel(Text(titel))
            .accessibilityIdentifier("ausflug-ton-" + id)
        }
    }

    @ViewBuilder private func auftrag(_ h: Ausflug.Halt) -> some View {
        if h.zeilen.count > 1 {
            VStack(alignment: .leading, spacing: 6) {
                ForEach(h.zeilen.indices, id: \.self) { i in
                    HStack(spacing: 8) {
                        Text(h.zeilen[i])
                            .font(i == h.zeilen.count - 1 ? .title3.bold() : .body)
                            .monospacedDigit()
                            .fixedSize(horizontal: false, vertical: true)
                            .accessibilityLabel(Text(Lernansage.fahrplan(h.zeilen[i])))
                            .accessibilityIdentifier(i == h.zeilen.count - 1 ? "ausflug-frage" : "ausflug-zeile-\(i)")
                        Spacer(minLength: 0)
                        einzelton(h.ansage(.zeile(i)), "Zeile \(i + 1) hören", "zeile-\(i)")
                    }
                    if i < h.zeilen.count - 1 { Divider() }
                }
            }
            .padding().background(.background, in: RoundedRectangle(cornerRadius: 14))
        } else {
            Text(h.aufgabe.frage).font(.title3.weight(.medium))
                .accessibilityLabel(Text(Lernansage.fahrplan(h.aufgabe.frage)))
                .fixedSize(horizontal: false, vertical: true).accessibilityIdentifier("ausflug-frage")
        }
        if stimme {
            Button { if let frage = h.ansage(.frage) { lesen(frage) } } label: {
                Label("Nur die Frage hören", systemImage: "speaker.wave.1").frame(minHeight: 44)
            }.buttonStyle(.bordered).accessibilityIdentifier("ausflug-ton-frage")
        }
        ton(Lernansage.fahrplan(h.lesetext))
    }

    private func werkzeug(_ material: Reisematerial, frage: String, probe: Reiseprobe?, id: String) -> some View {
        let name: String
        if probe != nil { name = "Eine neue Aufgabe lösen" }
        else if id == "ausflug-material" { name = material.zeiten.isEmpty ? "Mit Bildern legen" : "Mit der Uhr rechnen" }
        else { name = material.zeiten.isEmpty ? "Noch einmal mit Bildern legen" : "Noch einmal mit der Uhr rechnen" }
        return NavigationLink {
            Reisewerkstatt(material: material, frage: frage, probe: probe,
                            stimme: stimme, tonfehler: tonfehler, lesen: lesen, stoppen: stoppen)
        } label: {
            Label(name, systemImage: probe == nil ? (material.zeiten.isEmpty ? "square.grid.3x3" : "clock") : "ticket")
                .font(.headline).frame(maxWidth: .infinity, minHeight: 48, alignment: .leading)
                .multilineTextAlignment(.leading)
        }.buttonStyle(.bordered).accessibilityIdentifier(id)
    }

    @ViewBuilder private func unterwegs(_ f: Ausflug.Fahrt, _ h: Ausflug.Halt) -> some View {
        strecke(f)
        auftrag(h)
        if h.hilfe {
            Label(h.aufgabe.tipp, systemImage: "lightbulb.fill")
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityLabel(Text(Lernansage.fahrplan(h.aufgabe.tipp)))
                .accessibilityIdentifier("ausflug-hilfe").id(Ziel.hilfe)
                .accessibilityFocused($fokus, equals: .hilfe)
            einzelton(h.ansage(.tipp), "Tipp hören", "tipp")
            if !h.bestätigt, let material = Reiseprobe.hilfe(f, klasse: heft.stufe) {
                werkzeug(material, frage: h.aufgabe.frage, probe: nil, id: "ausflug-material")
            }
        } else if !h.bestätigt {
            Button("Tipp öffnen") { zug(.tipp) }.buttonStyle(.bordered).controlSize(.large)
                .accessibilityIdentifier("ausflug-tipp")
        }
        ForEach(h.aufgabe.antworten.indices, id: \.self) { i in
            HStack(spacing: 8) {
                wahl(h.aufgabe.antworten[i], bild: "\(i + 1).circle", aktiv: h.wahl == i, id: "ausflug-wahl-\(i)") {
                    zug(.wählen(i))
                }
                .keyboardShortcut(KeyEquivalent(Character(String(i + 1))), modifiers: [])
                .disabled(h.bestätigt)
                einzelton(h.ansage(.antwort(i)), "Antwort \(i + 1) hören", "antwort-\(i)")
            }
        }
        if let text = h.rückmeldung {
            Text(text).font(.headline).fixedSize(horizontal: false, vertical: true)
                .accessibilityLabel(Text(Lernansage.fahrplan(text)))
                .accessibilityIdentifier("ausflug-antwort").id(Ziel.ergebnis)
                .accessibilityFocused($fokus, equals: .ergebnis)
            einzelton(h.ansage(.ergebnis), "Eigene Wahl und Erklärung hören", "ergebnis")
            if let original = f.nachlegen(klasse: heft.stufe, halt: f.position) {
                werkzeug(original, frage: h.aufgabe.frage, probe: nil, id: "ausflug-nachlegen")
            }
            if let nächste = Reiseprobe.für(f, klasse: heft.stufe, halt: f.position) {
                werkzeug(nächste.material, frage: nächste.frage, probe: nächste, id: "ausflug-neu")
            }
            Button(f.position == 2 ? "Fahrt abschliessen" : "Zum nächsten Halt") { zug(.weiter) }
                .buttonStyle(.borderedProminent).controlSize(.large).keyboardShortcut(.defaultAction)
                .accessibilityIdentifier("ausflug-weiter")
        } else {
            if let wahl = h.wahl, let text = h.offeneWahl {
                Text("Deine Wahl · " + text).font(.headline)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityLabel(Text("Deine Wahl. " + Lernansage.fahrplan(text)))
                    .accessibilityIdentifier("ausflug-offen").id(Ziel.wahl(wahl))
                    .accessibilityFocused($fokus, equals: .wahl(wahl))
                Text("Du kannst deine Wahl oben noch ändern.").font(.callout)
            }
            Button("Wahl prüfen") { zug(.prüfen) }
                .buttonStyle(.borderedProminent).controlSize(.large).keyboardShortcut(.defaultAction)
                .disabled(h.wahl == nil).accessibilityIdentifier("ausflug-pruefen")
        }
        Button("Zur Karte · Weg wechseln") { zug(.zurKarte) }
            .buttonStyle(.bordered).controlSize(.large).accessibilityIdentifier("ausflug-karte")
    }

    private func strecke(_ f: Ausflug.Fahrt) -> some View {
        let verlauf = f.halte.map { $0.aufgabe.ort }.joined(separator: ", dann ")
        let jetzt = f.halt.map { ". Jetzt in " + $0.aufgabe.ort } ?? ". Angekommen"
        let reihe = grösse.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 10)) :
            AnyLayout(HStackLayout(alignment: .top, spacing: 5))
        return reihe {
            ForEach(f.halte.indices, id: \.self) { i in
                if i > 0 {
                    Image(systemName: grösse.isAccessibilitySize ? "arrow.down" : "arrow.right")
                        .foregroundStyle(.secondary)
                }
                let hier = i == f.position
                VStack(spacing: 5) {
                    Image(systemName: hier ? symbol(f.weg).symbol : i < f.position ? "checkmark.circle" : "circle")
                        .font(.title2)
                    Text(f.halte[i].aufgabe.ort).font(.callout.weight(hier ? .bold : .regular))
                        .fixedSize(horizontal: false, vertical: true)
                }
                .multilineTextAlignment(.center).frame(maxWidth: .infinity)
            }
        }
        .padding(14).background(.background, in: RoundedRectangle(cornerRadius: 16))
        .accessibilityElement(children: .ignore).accessibilityLabel("Spielroute. " + verlauf + jetzt)
    }

    @ViewBuilder private func buchseite(_ a: Ausflug) -> some View {
        if let f = a.buchfahrt, let ort = a.ort {
            LuzernPanorama(weg: symbol(f.weg)).aspectRatio(2.65, contentMode: .fit)
                .clipShape(RoundedRectangle(cornerRadius: 18)).accessibilityHidden(true)
            Label("Seite \(a.nummer) · Mein Reisebuch", systemImage: "bookmark.fill").font(.headline)
                .accessibilityIdentifier("ausflug-buch")
            strecke(f)
            Text(ort.idee).font(.title3)
            ton(a.seitentitel + ". " + ort.idee)
            Button("Alle Reisen zeigen") { seite = nil }.buttonStyle(.borderedProminent)
                .controlSize(.large).accessibilityIdentifier("ausflug-alle")
            ForEach(f.halte.indices, id: \.self) { i in
                let h = f.halte[i]
                if let w = h.wahl, let antwort = h.rückmeldung {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(h.aufgabe.ort).font(.headline)
                        Text(h.aufgabe.frage).accessibilityLabel(Text(Lernansage.fahrplan(h.aufgabe.frage)))
                        Text("Meine Wahl · " + h.aufgabe.antworten[w])
                            .accessibilityLabel(Text("Meine Wahl. " + Lernansage.fahrplan(h.aufgabe.antworten[w])))
                        if h.hilfe {
                            Label(h.aufgabe.tipp, systemImage: "lightbulb.fill")
                                .accessibilityLabel(Text(Lernansage.fahrplan(h.aufgabe.tipp)))
                        }
                        Text(antwort).accessibilityLabel(Text(Lernansage.fahrplan(antwort)))
                        Button("Halt \(i + 1) vorlesen") { stoppen(); lesen(Lernansage.fahrplan(h.lesetext)) }
                            .buttonStyle(.bordered).controlSize(.large).disabled(!stimme)
                        if let original = f.nachlegen(klasse: a.klasse, halt: i) {
                            werkzeug(original, frage: h.aufgabe.frage, probe: nil, id: "ausflug-buch-nachlegen-\(i)")
                        }
                        if let nächste = Reiseprobe.für(f, klasse: a.klasse, halt: i) {
                            werkzeug(nächste.material, frage: nächste.frage, probe: nächste, id: "ausflug-buch-neu-\(i)")
                        }
                    }.padding().frame(maxWidth: .infinity, alignment: .leading)
                        .background(.background, in: RoundedRectangle(cornerRadius: 15))
                }
            }
        }
    }
}

/// Frei ausprobieren, ohne den ursprünglichen Halt oder das Album zu ändern.
@MainActor
private struct Reisewerkstatt: View {
    @Environment(\.scenePhase) private var phase
    @Environment(\.dismiss) private var zurück
    @AccessibilityFocusState private var fokus: String?
    @State private var material: Reisematerial
    @State private var probe: Reiseprobe?
    let frage: String
    let stimme, tonfehler: Bool
    let lesen: (String) -> Void
    let stoppen: () -> Void

    init(material: Reisematerial, frage: String, probe: Reiseprobe?,
         stimme: Bool, tonfehler: Bool, lesen: @escaping (String) -> Void, stoppen: @escaping () -> Void) {
        _material = State(initialValue: material)
        _probe = State(initialValue: probe)
        self.frage = frage
        self.stimme = stimme
        self.tonfehler = tonfehler
        self.lesen = lesen
        self.stoppen = stoppen
    }

    var body: some View {
        ScrollViewReader { scroll in
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text(frage).font(.title3.bold()).monospacedDigit()
                        .accessibilityAddTraits(.isHeader)
                        .accessibilityLabel(Text(Lernansage.fahrplan(frage)))
                        .accessibilityIdentifier("fahrt-auftrag")
                        .id("frage").accessibilityFocused($fokus, equals: "frage")
                    if stimme {
                        hören("Frage hören", frage, "frage")
                    }
                    if !stimme || tonfehler {
                        Text("Der Ton ist gerade nicht verfügbar. Du kannst alles mitlesen.")
                    }
                    if material.zeiten.isEmpty { zählbild } else { uhr }
                    Button {
                        stoppen()
                        material.leeren()
                    } label: {
                        Label("Hilfsmittel zurücksetzen", systemImage: "arrow.counterclockwise")
                            .frame(minHeight: 44)
                    }.accessibilityIdentifier("fahrt-leeren")
                    if let probe { versuchen(probe) }
                    Text("Hier kannst du ausprobieren. Dein Halt und dein Reisebuch bleiben gleich. Beim Zurückgehen wird diese Übung geschlossen.")
                        .font(.callout).foregroundStyle(.secondary)
                    Button {
                        stoppen()
                        zurück()
                    } label: {
                        Label("Zurück zur Reise", systemImage: "arrow.backward").frame(minHeight: 44)
                    }.buttonStyle(.bordered).accessibilityIdentifier("fahrt-zurueck")
                }
                .frame(maxWidth: 680, alignment: .leading).padding()
                .frame(maxWidth: .infinity)
                .disabled(phase != .active)
            }
            .onChange(of: stand) {
                guard phase == .active else { return }
                let ziel = stand == 0 ? "frage" : "ergebnis"
                scroll.scrollTo(ziel, anchor: .top)
                fokus = ziel
            }
        }
        .navigationTitle(probe == nil ? "Ausprobieren" : "Neue Aufgabe")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button("Stopp", action: stoppen)
                    .accessibilityLabel("Vorlesen stoppen").accessibilityIdentifier("fahrt-stopp")
            }
        }
        .onAppear { stoppen() }
        .onDisappear { stoppen() }
        .onChange(of: phase) { if phase != .active { stoppen() } }
    }

    private var stand: Int {
        if probe?.fertig == true { return 2 }
        return probe?.hinweis == nil ? 0 : 1
    }

    private func hören(_ titel: String, _ text: String, _ id: String) -> some View {
        Button {
            guard phase == .active else { return }
            lesen(Lernansage.fahrplan(text))
        } label: {
            Label(titel, systemImage: "speaker.wave.2").frame(minHeight: 44)
        }
        .buttonStyle(.bordered)
        .accessibilityIdentifier("fahrt-ton-" + id)
    }

    private var zählbild: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(material.bildanleitung).font(.headline)
            ForEach(material.gruppen.indices, id: \.self) { i in
                let gruppe = material.gruppen[i]
                let anfang = material.gruppen.prefix(i).reduce(0) { $0 + $1.zahl }
                if gruppe.zahl == 1 {
                    punkt(gruppe, anfang, 0)
                } else {
                    Text(gruppe.name).font(.headline)
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 56), spacing: 8)], spacing: 8) {
                        ForEach(0..<gruppe.zahl, id: \.self) { j in
                            punkt(gruppe, anfang + j, j)
                        }
                    }
                }
            }
            Text(material.bildstand)
                .font(.headline).fixedSize(horizontal: false, vertical: true)
                .accessibilityIdentifier("fahrt-anzahl")
            if stimme {
                hören("Bilder hören", material.bildansage, "bilder")
            }
        }
        .padding(12).background(.background, in: RoundedRectangle(cornerRadius: 16))
    }

    private func punkt(_ gruppe: Reisematerial.Gruppe, _ id: Int, _ stelle: Int) -> some View {
        let an = material.markiert.contains(id)
        let name = gruppe.zahl == 1 ? "\(id + 1). " + gruppe.name : gruppe.name + ". Bild \(stelle + 1)"
        return Button {
            stoppen()
            material.markieren(id)
        } label: {
            HStack(spacing: 6) {
                if gruppe.symbol.count == 1 {
                    Text(gruppe.symbol).font(.title2)
                } else {
                    Image(systemName: gruppe.symbol).font(.title2)
                        .foregroundStyle(gruppe.name == "Rot" ? Color.red : gruppe.name == "Gelb" ? Color.yellow : Color.primary)
                }
                if gruppe.zahl == 1 {
                    Text(gruppe.name).font(.headline)
                    Spacer(minLength: 0)
                    Image(systemName: an ? "checkmark.circle.fill" : "circle")
                }
            }
            .frame(maxWidth: .infinity, minHeight: 54)
            .padding(.horizontal, gruppe.zahl == 1 ? 10 : 0)
            .background(an ? Color.accentColor.opacity(0.16) : Color.secondary.opacity(0.08),
                        in: RoundedRectangle(cornerRadius: 12))
            .overlay(alignment: .topTrailing) {
                if an && gruppe.zahl > 1 {
                    Image(systemName: material.wegnahme ? "minus.circle.fill" : "checkmark.circle.fill")
                        .font(.body.bold()).background(.background, in: Circle()).padding(2)
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text(material.bildname(id) ?? name))
        .accessibilityAddTraits(an ? .isSelected : [])
        .accessibilityIdentifier("fahrt-bild-\(id)")
    }

    private var zeittext: String {
        let abstand = material.jetzt - material.start
        let richtung = abstand < 0 ? "früher" : "später"
        let dauer = abs(abstand) == 1 ? "1 Minute" : "\(abs(abstand)) Minuten"
        let ort = Reisematerial.uhr(material.jetzt)
        return abstand == 0 ? "Start bei " + ort : "\(ort) · \(dauer) \(richtung)"
    }

    private var uhr: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Wähle eine Startzeit aus der Aufgabe. Gehe in Minuten vor und zurück.").font(.headline)
            ForEach(material.zeiten, id: \.self) { minute in
                let zeit = Reisematerial.uhr(minute)
                Button {
                    stoppen()
                    material.beginnen(minute)
                } label: {
                    Label(zeit, systemImage: material.start == minute ? "checkmark.circle.fill" : "circle")
                        .font(.headline.monospacedDigit()).frame(minHeight: 44)
                }
                .accessibilityLabel(Text(Lernansage.fahrplan(zeit)))
                .accessibilityHint("Beginnt bei dieser Zeit von vorn.")
                .accessibilityAddTraits(material.start == minute ? .isSelected : [])
                .accessibilityIdentifier("fahrt-uhr-\(minute)")
            }
            Text(zeittext).font(.title2.bold()).monospacedDigit()
                .accessibilityLabel(Text(Lernansage.fahrplan(zeittext)))
                .accessibilityIdentifier("fahrt-zeit")
            if stimme { hören("Zeit hören", zeittext, "uhr") }
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 96), spacing: 10)], spacing: 10) {
                ForEach([1, -1, 5, -5, 10, -10, 60, -60], id: \.self) { sprung in
                    zeitsprung(sprung)
                }
            }
            Button {
                stoppen()
                material.zurück()
            } label: {
                Label("Letzten Schritt zurücknehmen", systemImage: "arrow.uturn.backward")
                    .frame(minHeight: 44)
            }.disabled(material.schritte.isEmpty).accessibilityIdentifier("fahrt-schritt-zurueck")
            if material.schritte.count == 120 {
                Text("Alle Schritte sind belegt. Gehe zurück oder wähle eine neue Startzeit.")
            }
        }
        .padding(12).background(.background, in: RoundedRectangle(cornerRadius: 16))
    }

    private func zeitsprung(_ sprung: Int) -> some View {
        let vor = sprung > 0
        let wort = abs(sprung) == 1 ? "Minute" : "Minuten"
        return Button {
            stoppen()
            material.gehen(sprung)
        } label: {
            Text((vor ? "+" : "−") + String(abs(sprung))).font(.headline.monospacedDigit())
                .frame(maxWidth: .infinity, minHeight: 46)
        }
        .buttonStyle(.bordered)
        .disabled(material.schritte.count >= 120 || !(0..<1440).contains(material.jetzt + sprung))
        .accessibilityLabel(Text("\(abs(sprung)) \(wort) " + (vor ? "vorwärts" : "zurück")))
        .accessibilityIdentifier("fahrt-sprung-\(sprung)")
    }

    private func ändern(_ aktion: Reiseprobe.Aktion) {
        guard phase == .active, var aktuell = probe, aktuell.ausführen(aktion) else { return }
        stoppen()
        if case .neu = aktion { material = aktuell.material }
        probe = aktuell
    }

    @ViewBuilder private func versuchen(_ p: Reiseprobe) -> some View {
        Divider()
        Text("Was passt?").font(.title3.bold())
        ForEach(p.antworten.indices, id: \.self) { i in
            let gewählt = i == p.wahl
            let text = Lernansage.fahrplan(p.antworten[i])
            HStack(spacing: 8) {
                Button {
                    ändern(.wählen(i))
                } label: {
                    Label(p.antworten[i], systemImage: gewählt ? "checkmark.circle.fill" : "\(i + 1).circle")
                        .font(.headline).frame(maxWidth: .infinity, minHeight: 48, alignment: .leading)
                }
                .buttonStyle(.bordered).disabled(p.fertig)
                .accessibilityLabel(Text(text))
                .accessibilityAddTraits(gewählt ? .isSelected : [])
                .accessibilityIdentifier("fahrt-wahl-\(i)")
                if stimme {
                    Button { lesen("Antwort \(i + 1). " + text) } label: {
                        Image(systemName: "speaker.wave.2").frame(width: 44, height: 44)
                    }
                    .accessibilityLabel("Antwort \(i + 1) hören")
                    .accessibilityIdentifier("fahrt-ton-antwort-\(i)")
                }
            }
        }
        if !p.fertig {
            Button(p.ersterVersuch == nil ? "Wahl prüfen" : "Noch einmal prüfen") { ändern(.prüfen) }
                .buttonStyle(.borderedProminent).controlSize(.large)
                .disabled(p.wahl == nil).accessibilityIdentifier("fahrt-pruefen")
        }
        if let text = p.erklärung ?? p.hinweis {
            Text(text).font(.headline).fixedSize(horizontal: false, vertical: true)
                .accessibilityLabel(Text(Lernansage.fahrplan(text)))
                .accessibilityIdentifier(p.fertig ? "fahrt-weg" : "fahrt-tipp")
                .id("ergebnis").accessibilityFocused($fokus, equals: "ergebnis")
            if stimme { hören(p.fertig ? "Erklärung hören" : "Hinweis hören", text, "antwort") }
            if p.fertig {
                Button("Neu versuchen") { ändern(.neu) }.buttonStyle(.bordered).controlSize(.large)
                    .accessibilityIdentifier("fahrt-neu")
            } else {
                Text("Wähle oben noch einmal eine Antwort.")
            }
        }
    }
}

@MainActor
private struct Lektionsliste: View {
    let heft: Lernreise
    let ton: Lernstimmen
    let abschnitt: (Lektionsweg) -> Void
    let öffnen: (Lektionsheft.Eintrag) -> Void
    @State private var offen = false
    @State private var anzahl = 5

    var body: some View {
        if heft.lektionen.revision > 0 {
            TimelineView(.periodic(from: .now, by: 60)) { zeit in
                let liste = heft.lektionen.plan(heft.kanton, heft.stufe, jetzt: Int64(zeit.date.timeIntervalSince1970))
                if !liste.isEmpty {
                    VStack(alignment: .leading, spacing: 12) {
                        Button {
                            ton.stoppen()
                            offen.toggle()
                            anzahl = 5
                        } label: {
                            Label("Meine Lektionschecks · \(liste.count)",
                                  systemImage: offen ? "chevron.up" : "bookmark")
                                .multilineTextAlignment(.leading).font(.headline).frame(minHeight: 44)
                        }
                        .accessibilityValue(offen ? "Geöffnet" : "Geschlossen")
                        .accessibilityIdentifier("lektionscheck-liste")
                        if let erste = liste.first, erste.fällig {
                            Text("Jetzt wiederholen · " + erste.eintrag.lektion.titel).font(.headline)
                        }
                        if offen {
                            let info = "Hier steht deine letzte Angabe zu jeder Seite. Du kannst jederzeit üben. Die Tipps sind beim Start wieder zu."
                            Text(info)
                            ton.deutsch("Lektionschecks hören", info, id: "lektionscheck-liste")
                            ForEach(liste.prefix(anzahl)) { punkt in
                                vorschlag(punkt)
                            }
                            if anzahl < liste.count {
                                Button("Weitere Seiten zeigen") { anzahl += 5 }
                                    .frame(minHeight: 44).accessibilityIdentifier("lektionscheck-mehr")
                            }
                        }
                    }
                    .padding(14).frame(maxWidth: .infinity, alignment: .leading)
                    .background(.background, in: RoundedRectangle(cornerRadius: 18))
                    .privacySensitive()
                }
            }
        }
    }

    private func vorschlag(_ punkt: Lektionsheft.Vorschlag) -> some View {
        let e = punkt.eintrag
        return VStack(alignment: .leading, spacing: 8) {
            Divider()
            Text(e.lektion.fach.titel + " · " + e.lektion.titel)
                .font(.headline).accessibilityAddTraits(.isHeader)
            Text("Deine Angabe · " + e.angabe.text)
            Text(punkt.einstiegstext)
            if let ab = punkt.termin {
                Text("Wiederholen ab " + Date(timeIntervalSince1970: TimeInterval(ab)).formatted(date: .abbreviated, time: .standard))
                    .font(.callout)
            }
            Text(punkt.text).font(.callout)
            ton.deutsch("Einschätzung hören · " + e.lektion.titel, punkt.ansage, id: "lektionscheck-lese-" + punkt.id)
            Button {
                ton.stoppen()
                öffnen(e)
            } label: {
                Label(e.angabe.einstieg.titel, systemImage: "book")
                    .multilineTextAlignment(.leading).frame(minHeight: 44)
            }
            .accessibilityLabel(e.angabe.einstieg.titel + " · " + e.lektion.titel)
            .accessibilityIdentifier("lektionscheck-start-" + punkt.id)
            .buttonStyle(.bordered)
            if let weg = Lektionsweg(eintrag: e, heft: heft.lektionen) {
                Abschnittstaste(weg: weg, id: "lektionscheck-abschnitt-" + punkt.id) { abschnitt(weg) }
            }
        }
    }
}

@MainActor
private struct Lektionsbericht: View {
    let heft: Lektionsheft
    var body: some View {
        if !heft.einträge.isEmpty {
            VStack(alignment: .leading, spacing: 10) {
                Text("Lektionschecks · \(heft.revision)").font(.headline).accessibilityAddTraits(.isHeader)
                Text("Freiwillige Angaben nach dem Vergleich. Sie verändern das Ergebnis der Lernfragen nicht.")
                if heft.revision > 20 { Text("Hier siehst du die letzten 20. Wenn du Lektionschecks auswählst, enthält die Datei alle Lektionschecks.") }
                ForEach(heft.einträge.suffix(20).reversed()) { e in
                    Divider()
                    if e.zeit > 0 {
                        Text(Date(timeIntervalSince1970: TimeInterval(e.zeit)).formatted())
                    } else {
                        Text("Zeit offen")
                    }
                    Text(e.bericht)
                }
            }.privacySensitive()
        }
    }
}

/// Erst beim Aufklappen werden die aktuellen Fristen aus den Heften gelesen.
/// Die Navigation legt selbst weder ein Ergebnis noch einen neuen Termin an.
@MainActor
private struct Wiederleiste: View {
    let heft: Lernreise
    let ton: Lernstimmen
    let öffnen: (Wiederblick.Punkt) -> Void
    let werkstätten: () -> Void
    let karten: () -> Void
    @State private var offen = false
    @State private var fach: Reisefach?
    @State private var anzahl = 6
    @Environment(\.scenePhase) private var phase
    @Environment(\.timeZone) private var zeitzone
    @State private var anker = Date()

    private struct Wechsel: Equatable {
        let anker: Date
        let ab: Int64?
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Button {
                ton.stoppen()
                offen.toggle()
                fach = nil
                anzahl = 6
            } label: {
                HStack(spacing: 12) {
                    Image(systemName: "arrow.clockwise.circle.fill").font(.title2)
                    Text("Heute wiederholen").font(.headline)
                    Spacer(minLength: 4)
                    Image(systemName: offen ? "chevron.up" : "chevron.down")
                }
                .frame(maxWidth: .infinity, minHeight: 48, alignment: .leading)
                .contentShape(Rectangle())
            }
            .accessibilityLabel("Heute wiederholen")
            .accessibilityValue(offen ? "Geöffnet" : "Geschlossen")
            .accessibilityIdentifier("rueckblick-oeffnen")
            if offen {
                TimelineView(.periodic(from: anker, by: 60)) { _ in
                    let plan = Wiederblick(heft, jetzt: Int64(Date().timeIntervalSince1970))
                    let ab = phase == .active ? plan.nächsterWechsel : nil
                    liste(plan)
                        .task(id: Wechsel(anker: anker, ab: ab)) {
                            guard let ab else { return }
                            let rest = Date(timeIntervalSince1970: TimeInterval(ab)).timeIntervalSinceNow
                            if rest > 0 {
                                do { try await Task.sleep(for: .seconds(rest)) } catch { return }
                            }
                            guard !Task.isCancelled, phase == .active, offen else { return }
                            anker = Date()
                        }
                }
                .onChange(of: phase) { _, neu in
                    if neu == .active { anker = Date() }
                }
                .onReceive(NotificationCenter.default.publisher(for: UIApplication.significantTimeChangeNotification)) { _ in
                    anker = Date()
                }
            }
        }
        .padding(.horizontal, 16).padding(.vertical, 5)
        .background(.background, in: RoundedRectangle(cornerRadius: 17))
        .privacySensitive()
    }

    private func vorschau(_ termin: Wiederblick.Ausblick) -> String {
        let format = Date.FormatStyle(date: .long, time: .standard, locale: Locale(identifier: "de_CH"), timeZone: zeitzone)
        let datum = Date(timeIntervalSince1970: TimeInterval(termin.ab)).formatted(format)
        return "Wieder üben ab " + datum + " · " + termin.bezeichnung
    }

    @ViewBuilder private func liste(_ plan: Wiederblick) -> some View {
        let wahl = plan.fachwahl(heft.fächer, gewählt: fach)
        let aktiv = wahl.aktiv
        let punkte = plan.bereich(aktiv)
        let anwendungen = plan.anwendungen.filter { aktiv == nil || $0.fach == aktiv }
        let nachher = plan.ausblick(aktiv).map { vorschau($0) }
        let ansage = plan.ansage(aktiv) + (nachher.map { " " + $0 + "." } ?? "")
        if wahl.filterZeigen {
            Menu {
                Button("Alle Fächer") { ton.stoppen(); fach = nil; anzahl = 6 }
                ForEach(wahl.fächer, id: \.self) { f in
                    Button(f.titel) { ton.stoppen(); fach = f; anzahl = 6 }
                }
            } label: {
                Label(aktiv?.titel ?? "Alle Fächer", systemImage: "line.3.horizontal.decrease.circle")
                    .frame(minHeight: 44)
            }.accessibilityIdentifier("rueckblick-filter")
        }
        ton.deutsch("Übersicht hören", ansage, id: "rueckblick-plan")
        if let nachher {
            Label(nachher, systemImage: "calendar")
                .font(.callout)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityIdentifier("rueckblick-ausblick")
        }
        if plan.zeitUnklar {
            Text("Bei einigen Aufgaben ist die Uhrzeit unklar. Dafür zeigen wir keinen Termin. Du kannst jederzeit üben.")
                .font(.callout).accessibilityIdentifier("rueckblick-uhr")
        }
        if plan.kartenpause {
            Button("Pausierte Wiederholung fortsetzen", action: karten)
                .frame(minHeight: 44).accessibilityIdentifier("rueckblick-pause")
        }
        if let weg = plan.werkstattWeg {
            Button(weg, action: werkstätten)
                .frame(minHeight: 44).accessibilityIdentifier("rueckblick-werk")
        }
        if punkte.isEmpty && anwendungen.isEmpty {
            Text(plan.leerhinweis(aktiv))
                .accessibilityIdentifier("rueckblick-leer")
        } else {
            Text("Du entscheidest, was du noch einmal übst. Bei «Weiter» kannst du eine angefangene Aufgabe beenden.")
                .font(.callout)
            ForEach(punkte.prefix(anzahl)) { p in
                Button { öffnen(p) } label: {
                    HStack(alignment: .top, spacing: 12) {
                        Image(systemName: p.fach.symbol)
                            .frame(width: 32, height: 32)
                            .background(p.fach.farbe.opacity(0.16), in: Circle()).accessibilityHidden(true)
                        VStack(alignment: .leading, spacing: 4) {
                            Text(p.titel).font(.headline)
                            Text(p.aktion + " · " + p.fach.titel + " · " + p.art)
                                .font(.callout)
                        }
                    }
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, minHeight: 48, alignment: .leading)
                }
                .buttonStyle(.bordered).accessibilityIdentifier("rueckblick-" + p.id)
                ton.deutsch("Vorschlag hören · " + p.titel + " · " + p.art, p.ansage, id: "rueckblick-lese-" + p.id)
            }
            if !anwendungen.isEmpty {
                Text("Mit einer anderen Aufgabe ausprobieren").font(.headline).accessibilityAddTraits(.isHeader)
                ForEach(anwendungen.prefix(anzahl)) { p in
                    Button { öffnen(p) } label: {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(p.titel).font(.headline)
                            Text(p.aktion + " · " + p.fach.titel + " · " + p.art)
                                .font(.callout)
                        }.multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
                            .frame(maxWidth: .infinity, minHeight: 48, alignment: .leading)
                    }.buttonStyle(.bordered).accessibilityIdentifier("rueckblick-" + p.id)
                    ton.deutsch("Vorschlag hören · " + p.titel + " · " + p.art, p.ansage, id: "rueckblick-lese-" + p.id)
                }
            }
            if anzahl < max(punkte.count, anwendungen.count) {
                Button("Mehr zeigen") { anzahl += 6 }
                    .frame(minHeight: 44).accessibilityIdentifier("rueckblick-mehr")
            }
        }
        Divider().padding(.bottom, 8)
    }
}

/// Auch in einem schmalen Fenster gibt es nur eine vertikale Scrollfläche.
/// Die grösste natürliche Höhe einer Zeile bestimmt den Abstand zur nächsten.
struct Reiseraster: Layout {
    let gross: Bool
    var minimum: CGFloat = 224
    var heft = false

    private func zeilen(_ breite: CGFloat?, _ felder: Subviews) -> (grösse: CGSize, rahmen: [CGRect]) {
        let art: Reisefelder.Art = heft ? .heft : .lernreise(minimum: minimum)
        return Reisefelder.messen(art, breite: breite, gross: gross, anzahl: felder.count) { i, platz in
            felder[i].sizeThatFits(ProposedViewSize(width: platz, height: nil)).height
        }
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        zeilen(proposal.width, subviews).grösse
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let rahmen = zeilen(bounds.width, subviews).rahmen
        for i in subviews.indices {
            let feld = rahmen[i]
            subviews[i].place(at: CGPoint(x: bounds.minX + feld.minX, y: bounds.minY + feld.minY),
                              anchor: .topLeading, proposal: ProposedViewSize(feld.size))
        }
    }
}
