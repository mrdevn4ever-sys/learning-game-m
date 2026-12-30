import AVFoundation
import Combine
import SwiftUI
import TaskEngine
import PencilKit

/// Die Lernreise schreibt jeden Schritt zuerst über dieselbe lokale Ablage
/// wie bei den Karten. Der Ansichtsstatus kennt nur die gewählte Seite.
@MainActor
struct ZielwegeView: View {
    let heft: Lernreise
    let beschäftigt: Bool
    let verfügbar: Bool
    var startziel: String? = nil
    var startteil: Zielweg.Teil? = nil
    var startkennung: Zielkennung? = nil
    let senden: (Lernreise.Aktion) -> Void
    @Environment(\.dismiss) private var schliessen
    @Environment(\.scenePhase) private var phase
    @State private var liste: [Zielweg]?
    @State private var ziel: Zielweg?
    @State private var seite: Zielkennung?
    @State private var fach: Reisefach?
    @State private var sucht = ""
    @AccessibilityFocusState private var kopf: Bool
    @AccessibilityFocusState private var ergebnis: Bool

    private var journal: Zieljournal { heft.zieljournal }
    private var profil: String { "\(heft.kanton.rawValue) · \(heft.stufe). Klasse" }

    var body: some View {
        NavigationStack {
            Group {
                if !verfügbar {
                    ContentUnavailableView("Schritt nicht bestätigt", systemImage: "exclamationmark.triangle",
                        description: Text("Schliesse die Übungswege und lade die Lernreise neu."))
                } else if let liste {
                    if liste.isEmpty {
                        Text("Die Übungen lassen sich nicht laden. Du kannst weiterhin mit den Lernseiten arbeiten.")
                    } else if let ziel {
                        detail(ziel)
                    } else {
                        TimelineView(.periodic(from: .now, by: 60)) { _ in
                            übersicht(liste, jetzt: Int64(Date().timeIntervalSince1970))
                        }
                    }
                } else { ProgressView("Deine Lernziele werden geordnet …") }
            }
            .navigationTitle("Meine Übungswege")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Schliessen") { schliessen() }
                        .accessibilityIdentifier("ziel-schliessen")
                }
                if ziel != nil && (seite != nil || startziel == nil) {
                    ToolbarItem(placement: .confirmationAction) {
                        Button(seite == nil ? "Alle Ziele" : "Zum Ziel") {
                            if seite != nil { seite = nil } else { ziel = nil }
                        }.accessibilityIdentifier("ziel-zurueck")
                    }
                }
            }
        }
        .interactiveDismissDisabled(beschäftigt)
        .disabled(beschäftigt)
        .fontDesign(.rounded)
        .privacySensitive()
        .writingToolsBehavior(.disabled)
        .accessibilityHidden(phase != .active)
        .overlay { if phase != .active { Color(uiColor: .systemBackground).ignoresSafeArea() } }
        .task {
            guard liste == nil else { return }
            let ort = heft.kanton
            let klasse = heft.stufe
            let wege = await Task.detached(priority: .userInitiated) {
                Zielweg.angebot(ort, klasse)
            }.value
            guard !Task.isCancelled, heft.kanton == ort, heft.stufe == klasse else { return }
            if let startkennung {
                fortsetzen(startkennung, in: wege)
            } else if let startziel {
                guard let passendesZiel = wege.first(where: { $0.id == startziel }) else {
                    liste = []
                    return
                }
                ziel = passendesZiel
            }
            liste = wege
        }
    }

    /// Ein Einstieg aus dem Heft darf weder «beginnen» senden noch
    /// zu einem neuen Versuch desselben Ziels springen.
    private func fortsetzen(_ id: Zielkennung, in wege: [Zielweg]) {
        guard verfügbar, let weg = wege.first(where: { $0.id == id.ziel }) else { return }
        if let frage = offeneFrage(id.ziel, id.teil) {
            guard frage == id else { return }
        } else {
            guard journal.versuch(id)?.kanton == heft.kanton else { return }
        }
        ziel = weg
        seite = id
    }

    private func offeneFrage(_ ziel: String, _ teil: Zielweg.Teil) -> Zielkennung? {
        journal.offeneFrage(ziel, teil, kanton: heft.kanton)
    }

    // Ältere Hefte haben einen gemeinsamen Platz pro Teil. Eine im
    // eigenen Kanton geöffnete Zusatzfrage bleibt daneben erreichbar.
    private func andererKanton(_ ziel: String, _ teil: Zielweg.Teil) -> Reisekanton? {
        guard let ort = journal.spur(ziel).offen[teil]?.kanton,
              ort != heft.kanton, offeneFrage(ziel, teil) == nil else { return nil }
        return ort
    }

    private func übersicht(_ alle: [Zielweg], jetzt: Int64) -> some View {
        let wege = alle.filter { weg in
            (fach == nil || fach == weg.fach) && (sucht.isEmpty || weg.titel.localizedCaseInsensitiveContains(sucht)
                || weg.fach.titel.localizedCaseInsensitiveContains(sucht))
        }
        let heute = journal.tagesziel(wege, jetzt: jetzt, modul: heft.verlauf, kanton: heft.kanton)
        let fällig = wege.filter { journal.empfehlung($0.id, jetzt: jetzt, kanton: heft.kanton).fällig }
        return List {
            if let heute {
                Section {
                    Button {
                        ziel = heute.weg
                    } label: {
                        Label(heute.weg.titel, systemImage: heute.weg.fach.symbol)
                            .font(.title3.bold()).frame(minHeight: 44)
                    }.accessibilityIdentifier("ziel-heute")
                    Text(heute.hinweis)
                    Text("Eine Aufgabe reicht für den Anfang. Du kannst ein anderes Ziel wählen und jederzeit pausieren.")
                } header: {
                    Text("Dein Vorschlag · " + profil)
                }
            }
            Section {
                Picker("Fach", selection: $fach) {
                    Text("Alle Fächer").tag(nil as Reisefach?)
                    ForEach(heft.fächer, id: \.self) { fach in
                        Text(fach.titel).tag(Optional(fach))
                    }
                }.accessibilityIdentifier("ziel-fach")
                TextField("Thema suchen", text: $sucht)
                    .autocorrectionDisabled()
                    .accessibilityIdentifier("ziel-suche")
                if !sucht.isEmpty { Button("Suche leeren") { sucht = "" } }
                if wege.isEmpty { Text("Dazu finde ich hier kein Ziel. Versuche ein einzelnes Wort.") }
            } footer: {
                Text("Wir merken uns geöffnete Aufgaben, Hilfen und bestätigte Antworten in deinem Bildprofil. Dein Text und deine Skizzen bleiben nur im offenen Blatt. Lass Namen und private Angaben weg.")
            }
            if !fällig.isEmpty {
                Section("Wiederholen · nach der Geräteuhr") {
                    ForEach(fällig) { weg in
                        Button(weg.titel) { ziel = weg }
                            .accessibilityIdentifier("ziel-faellig-" + weg.id)
                    }
                }
            }
            ForEach(heft.fächer, id: \.self) { fach in
                let auswahl = wege.filter { $0.fach == fach }
                if !auswahl.isEmpty {
                    Section(fach.titel) {
                        ForEach(auswahl) { weg in
                            Button {
                                ziel = weg
                            } label: {
                                VStack(alignment: .leading, spacing: 5) {
                                    Label(weg.titel, systemImage: fach.symbol).font(.headline)
                                    if journal.fortsetzen(weg.id, kanton: heft.kanton) != nil {
                                        Text("Zusatzfrage fortsetzen")
                                    } else if journal.spur(weg.id).offen.values.contains(where: { $0.kanton == heft.kanton }) {
                                        Text("Fortsetzen")
                                    } else if let b = journal.spur(weg.id).letzte {
                                        Text(b.ergebnis).font(.callout)
                                        if b.kanton != heft.kanton { Text("Abgabe in " + b.kanton.rawValue).font(.callout) }
                                    }
                                }.frame(minHeight: 44)
                            }.accessibilityIdentifier("ziel-liste-" + weg.id)
                        }
                    }
                }
            }
        }.scrollDismissesKeyboard(.interactively)
    }

    private func detail(_ weg: Zielweg) -> some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text(weg.fach.titel + " · " + profil).font(.callout)
                    Text(weg.titel).font(.title.bold()).accessibilityAddTraits(.isHeader)
                        .accessibilityFocused($kopf).id("anfang")
                    if let seite {
                        if let b = journal.beobachtung(seite, kanton: heft.kanton) {
                            antwortbereich(weg, b, proxy)
                        } else if let v = journal.versuch(seite), v.kanton == heft.kanton {
                            Zielblatt(weg: weg, versuch: v, scroll: proxy, fortsetzung: startkennung == v.id) { aktion in
                                guard verfügbar, !beschäftigt, phase == .active, self.seite == v.id,
                                      journal.versuch(v.id)?.kanton == heft.kanton else { return }
                                senden(.zielwegV2(v.id, aktion))
                            }.id(v.id)
                        } else if beschäftigt {
                            ProgressView("Aufgabe öffnen …")
                        } else {
                            Text("Dein Schritt wurde nicht bestätigt. Gehe zum Ziel zurück.")
                        }
                    } else {
                        TimelineView(.periodic(from: .now, by: 60)) { _ in
                            auswahl(weg, jetzt: Int64(Date().timeIntervalSince1970))
                        }
                    }
                }
                .buttonStyle(.bordered)
                .controlSize(.large)
                .frame(maxWidth: 680, alignment: .leading)
                .padding(20)
                .frame(maxWidth: .infinity)
            }
            .background(Color(uiColor: .systemGroupedBackground))
            .scrollDismissesKeyboard(.interactively)
            .onChange(of: seite) {
                proxy.scrollTo("anfang", anchor: .top)
                kopf = true
            }
            .onChange(of: journal.belege.count) {
                proxy.scrollTo("rückmeldung", anchor: .top)
                ergebnis = true
            }
        }
    }

    private func starten(_ weg: Zielweg, _ teil: Zielweg.Teil) {
        guard phase == .active, verfügbar, !beschäftigt else { return }
        if let frage = offeneFrage(weg.id, teil) {
            seite = frage
            return
        }
        guard andererKanton(weg.id, teil) == nil else { return }
        let id = journal.nächste(weg.id, teil)
        if journal.versuch(id) == nil { senden(.zielwegV2(id, .beginnen)) }
        seite = id
    }

    @ViewBuilder private func auswahl(_ weg: Zielweg, jetzt: Int64) -> some View {
        let plan = journal.empfehlung(weg.id, jetzt: jetzt, kanton: heft.kanton)
        let spur = journal.spur(weg.id)
        VStack(alignment: .leading, spacing: 14) {
            if let teil = startteil, startziel == weg.id {
                kurzvorschlag(weg, teil, jetzt: jetzt)
                Divider()
            }
            Label("Prüfe, ob das für dich schon stimmt", systemImage: "lightbulb").font(.headline)
            Text(weg.vorwissen)
            if let kurs = Grundkurs.finden(weg.id) {
                GrundkursKnopf(kurs: kurs, kennung: "ziel-grundlage")
            }
            let anzahl = Zielweg.Teil.allCases.filter { spur.letzteAntwort($0, kanton: heft.kanton) != nil }.count
            Label(Zielblick.fortschritt(anzahl), systemImage: "list.bullet")
                .accessibilityIdentifier("ziel-fortschritt")
            if let letzte = spur.letzte, letzte.kanton != heft.kanton {
                Text("Deine letzte Antwort war in " + letzte.kanton.rawValue + ". Sie kann den Vorschlag mitbestimmen.")
                    .font(.callout)
            }
            if let offen = journal.fortsetzen(weg.id, kanton: heft.kanton) {
                Button("Offene Zusatzfrage fortsetzen") { seite = offen }
                    .buttonStyle(.borderedProminent).accessibilityIdentifier("probe-weiter")
            }
            vorschlag(weg, plan, kennung: "ziel-start")
            termin(plan)
            Text("Oder wähle selbst").font(.title3.bold()).accessibilityAddTraits(.isHeader)
            ForEach(Zielweg.Teil.allCases, id: \.self) { teil in
                teilwahl(weg, teil)
                if let b = spur.letzteAntwort(teil, kanton: heft.kanton) {
                    Text(b.ergebnis + " " + b.hilfetext).font(.callout)
                    if let p = journal.rückfrage(b.id, kanton: heft.kanton) {
                        Button(p.offen == nil ? "Rückblick und Zusatzfragen" : "Zusatzfrage fortsetzen") {
                            seite = b.id
                        }.accessibilityIdentifier("probe-rueckblick-" + teil.rawValue)
                    }
                }
            }
            Text("Ein Klick zeigt die Wahl. Ob du etwas erklären, zeichnen oder vormachen kannst, probierst du selbst aus.")
                .font(.callout).foregroundStyle(.secondary)
        }
    }

    @ViewBuilder private func kurzvorschlag(_ weg: Zielweg, _ teil: Zielweg.Teil, jetzt: Int64) -> some View {
        Text("Andere Aufgabe zur Kurzantwort").font(.headline).accessibilityAddTraits(.isHeader)
            .accessibilityIdentifier("ziel-kurz-titel")
        if let ort = andererKanton(weg.id, teil) {
            Text("Dieser Teil ist in " + ort.rawValue + " offen. Dort kannst du ihn fortsetzen.")
                .accessibilityIdentifier("ziel-kurz-belegt")
        } else if let tagesweg = Tagesweg.finden(weg.id, ort: heft.kanton),
                  let plan = heft.tagesideen([tagesweg], jetzt: jetzt).first?.wiederaufnahme,
                  plan.teil == teil {
            let offen = journal.spur(weg.id).offen[teil] != nil || offeneFrage(weg.id, teil) != nil
            Text(plan.grund).accessibilityIdentifier("ziel-kurz-grund")
            if offen {
                Text("Hier ist noch ein Versuch oder eine Rückfrage offen. Erst ein nach der Pause begonnener und abgegebener Versuch zählt für diese Wiederholung.")
            }
            Button {
                starten(weg, teil)
            } label: {
                Label((offen ? "Fortsetzen · " : "Beginnen · ") + teil.titel, systemImage: teil.symbol)
                    .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                    .contentShape(Rectangle())
            }.buttonStyle(.borderedProminent).accessibilityIdentifier("ziel-kurz-anders")
        } else {
            Text("Der Vorschlag ist nicht mehr aktuell. Wähle unten selbst eine Aufgabe oder kehre mit «Schliessen» zum Tagesziel zurück.")
                .accessibilityIdentifier("ziel-kurz-geaendert")
        }
    }

    @ViewBuilder private func teilwahl(_ weg: Zielweg, _ teil: Zielweg.Teil) -> some View {
        if let ort = andererKanton(weg.id, teil) {
            Text(teil.titel + " · Wechsle zu " + ort.rawValue + ", um hier weiterzumachen.")
                .accessibilityIdentifier("ziel-anderer-kanton-" + teil.rawValue)
        } else {
            let offen = journal.spur(weg.id).offen[teil] != nil || offeneFrage(weg.id, teil) != nil
            Button {
                starten(weg, teil)
            } label: {
                Label((offen ? "Fortsetzen · " : "") + teil.titel, systemImage: teil.symbol)
            }.accessibilityIdentifier("ziel-teil-" + teil.rawValue)
        }
    }

    private func hinweis(_ weg: Zielweg, _ plan: Zieljournal.Empfehlung) -> String {
        if let ort = andererKanton(weg.id, plan.teil) {
            return "Du hast diesen Teil in " + ort.rawValue + " angefangen. Dort kannst du ihn fortsetzen."
        }
        return offeneFrage(weg.id, plan.teil) == nil ? plan.grund : "Hier wartet noch deine Zusatzfrage."
    }

    @ViewBuilder private func vorschlag(_ weg: Zielweg, _ plan: Zieljournal.Empfehlung, kennung: String) -> some View {
        Text(hinweis(weg, plan))
        if andererKanton(weg.id, plan.teil) == nil {
            Button {
                starten(weg, plan.teil)
            } label: {
                Label(plan.teil.titel, systemImage: plan.teil.symbol)
            }.buttonStyle(.borderedProminent).accessibilityIdentifier(kennung)
        }
    }

    @ViewBuilder private func termin(_ plan: Zieljournal.Empfehlung) -> some View {
        if plan.zeitOffen {
            Label("Gerätezeit unklar. Der Übungsabstand bleibt offen.", systemImage: "clock.badge.questionmark")
        } else if let ab = plan.ab {
            let datum = Date(timeIntervalSince1970: TimeInterval(ab))
            Label("Wiederholen ab " + datum.formatted(date: .abbreviated, time: .standard),
                  systemImage: "calendar").accessibilityIdentifier("ziel-termin")
            Text("Nach einer passenden Antwort auf eine andere Aufgabe ohne geöffnete Hilfe kann die Pause länger werden. Für die Uhrzeit zählt dein Gerät.")
                .font(.callout).foregroundStyle(.secondary)
        }
    }

    private func probeSenden(_ id: Zielkennung, _ aktion: Zielprobe.Schritt) {
        guard phase == .active, !beschäftigt, verfügbar, seite == id else { return }
        senden(.zielwegV2(id, .probeV1(aktion)))
    }

    @ViewBuilder private func antwortbereich(_ weg: Zielweg, _ b: Zielweg.Beobachtung, _ proxy: ScrollViewProxy) -> some View {
        let prüfung = journal.rückfrage(b.id, kanton: heft.kanton)
        if let blatt = prüfung?.offen {
            ProbeAufgabeView(blatt: blatt, fach: weg.fach, scroll: proxy) { aktion in
                probeSenden(b.id, aktion)
            }.id(blatt.art)
        } else {
            rückmeldung(weg, b)
            if let prüfung {
                ProbeWegView(probe: prüfung) { aktion in
                    probeSenden(b.id, aktion)
                }
                .id(b.id)
                .onAppear {
                    if !prüfung.blätter.isEmpty { proxy.scrollTo("probe-vergleich", anchor: .top) }
                }
            }
        }
    }

    @ViewBuilder private func rückmeldung(_ weg: Zielweg, _ b: Zielweg.Beobachtung) -> some View {
        let fall = weg.fall(b.id.teil)
        let aktuell = journal.spur(weg.id).letzte?.id == b.id
        let plan = journal.empfehlung(weg.id, jetzt: Int64(Date().timeIntervalSince1970),
                                      fortsetzen: false, kanton: heft.kanton)
        Label(b.ergebnis, systemImage: b.passt ? "checkmark.circle" : "magnifyingglass")
            .font(.title3.bold()).accessibilityIdentifier("ziel-ergebnis")
            .accessibilityFocused($ergebnis).id("rückmeldung")
        Text(fall.frage).font(.headline)
        if case .auswahl(let i) = b.eingabe, b.versuch.möglichkeiten.indices.contains(i) {
            Text("Du hast «" + b.versuch.möglichkeiten[i] + "» gewählt.")
        }
        Text(fall.auflösung).accessibilityIdentifier("ziel-grund")
        Text(b.hilfetext).font(.callout)
        let zeigen = !b.passt || (b.id.teil == .einstieg && b.versuch.hilfe)
        if let grund = b.versuch.vorübung, grund.passt == false, let weg = grund.alternative {
            Text("Vorübung · Noch einmal zum Nachmachen").font(.headline)
            Text(weg).accessibilityIdentifier("ziel-voruebung-weg")
        }
        if zeigen {
            Label("Anders erklärt", systemImage: "eye").font(.headline)
            Text(weg.darstellung)
            if let kurs = Grundkurs.finden(weg.id) {
                GrundkursKnopf(kurs: kurs, kennung: "ziel-grundlage-nochmals")
            }
        }
        if aktuell {
            vorschlag(weg, plan, kennung: "ziel-folge")
            termin(plan)
        } else {
            Text("Rückblick auf einen früheren Versuch. Den aktuellen Vorschlag findest du beim Ziel.")
                .accessibilityIdentifier("ziel-frueher")
        }
        Button("Zurück zu diesem Ziel") { seite = nil }.accessibilityIdentifier("ziel-uebersicht")
        let zusatz = journal.rückfrage(b.id, kanton: heft.kanton)?.rückblickZumHören ?? ""
        let grund = b.versuch.vorübung
        let übung = grund?.passt == false ? grund?.alternative ?? "" : ""
        let lesetext = [fall.frage, b.ergebnis, b.hilfetext, fall.auflösung, übung, zeigen ? weg.darstellung : "", aktuell ? hinweis(weg, plan) : "", zusatz]
        Zielton(text: lesetext.joined(separator: " "), fach: weg.fach, freigegeben: true) {}
    }
}

@MainActor
private struct Zielblatt: View {
    let weg: Zielweg
    let versuch: Zielweg.Versuch
    let scroll: ScrollViewProxy
    let fortsetzung: Bool
    let ausführen: (Zielweg.Schritt) -> Void
    @State private var eingabe = Zielentwurf()
    @State private var wahl: Int?
    @State private var offen = false
    @State private var notiz = Lernnotiz()
    @FocusState private var schreibt: Bool
    @AccessibilityFocusState private var fokus: Ort?
    @Environment(\.scenePhase) private var phase
    private enum Ort: Hashable { case tipp, unsicher, bild, optionen, eingabe, vorübung, aufgabe }

    private var fall: Zielweg.Fall { weg.fall(versuch.id.teil) }
    private var eingabeformat: String {
        let regel = fall.ganzeZahlen ? "Schreibe nur die Zahl." : "Du kannst eine kurze Antwort versuchen. Ich erkenne hier nur einzelne vorgegebene Formulierungen."
        return regel + " " + Zielweg.Fall.schreibhilfe(ganzeZahlen: fall.ganzeZahlen)
    }
    private var sichtbar: String {
        var zeilen = [fall.frage]
        if versuch.auswahl { zeilen += versuch.möglichkeiten }
        else { zeilen.append(eingabeformat) }
        if versuch.darstellung { zeilen.append(weg.darstellung) }
        if versuch.tipps > 0 { zeilen.append(fall.tipp) }
        if versuch.tipps > 1 { zeilen.append(fall.schritt) }
        if versuch.tipps > 2 { zeilen.append(fall.auflösung) }
        return zeilen.joined(separator: " … ")
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("\(versuch.id.teil.titel) · Versuch \(versuch.id.nummer)").font(.headline)
            Text(fall.frage).font(.title2.bold()).accessibilityIdentifier("ziel-frage")
                .accessibilityFocused($fokus, equals: .aufgabe).id(Ort.aufgabe)
                .accessibilityLabel(Text(Reisekarte.sprechtext(fall.frage, fach: weg.fach)))
            Lesefenster(text: fall.frage, fach: weg.fach, ort: "ziel")
            Zielton(text: sichtbar, fach: weg.fach, freigegeben: versuch.vorlesen) {
                schreibt = false
                ausführen(.vorlesen)
            }
            if versuch.auswahl { antworten } else { tastatur }
            Lernentwurf(notiz: $notiz)
            vorübung
            hilfen
            Text("Die bestätigte Wahl und geöffnete Hilfen bleiben gespeichert. Beim Zurückgehen verschwinden deine Skizze und deine offene Eingabe.")
                .font(.callout).foregroundStyle(.secondary)
        }
        .onAppear {
            guard fortsetzung else { return }
            if versuch.vorübung?.offen == true { zeigen(.vorübung) }
            else if versuch.tipps > 0 { zeigen(.tipp) }
            else if versuch.darstellung { zeigen(.bild) }
        }
        .onChange(of: versuch.vorübung?.offen) {
            zeigen(versuch.vorübung?.offen == true ? .vorübung : .aufgabe)
        }
        .onChange(of: versuch.tipps) { zeigen(.tipp) }
        .onChange(of: versuch.darstellung) { zeigen(.bild) }
        .onChange(of: versuch.auswahl) {
            wahl = nil
            offen = false
            zeigen(versuch.auswahl ? .optionen : .eingabe)
        }
        .onChange(of: offen) { if offen { zeigen(.unsicher) } }
        .onChange(of: phase) { if phase != .active { schreibt = false } }
    }

    private func zeigen(_ ort: Ort) {
        scroll.scrollTo(ort, anchor: .center)
        fokus = ort
    }

    @ViewBuilder private var antworten: some View {
        Text("Welche Antwort passt?").font(.headline)
            .accessibilityFocused($fokus, equals: .optionen).id(Ort.optionen)
        let liste = versuch.möglichkeiten
        ForEach(liste.indices, id: \.self) { i in
            Button {
                wahl = i
            } label: {
                Label(liste[i], systemImage: wahl == i ? "checkmark.circle.fill" : "circle")
                    .frame(minHeight: 44)
            }
            .accessibilityLabel(Text(Reisekarte.sprechtext(liste[i], fach: weg.fach)))
            .accessibilityAddTraits(wahl == i ? .isSelected : [])
            .accessibilityIdentifier("ziel-wahl-\(i)")
        }
        Button("Meine Wahl bestätigen") {
            if let wahl { ausführen(.abgeben(.auswahl(wahl))) }
        }.disabled(wahl == nil).buttonStyle(.borderedProminent)
            .accessibilityIdentifier("ziel-wahl-pruefen")
        Button("Zur eigenen Eingabe") { ausführen(.tastaturV1) }.accessibilityIdentifier("ziel-zur-tastatur")
    }

    @ViewBuilder private var tastatur: some View {
        Text(eingabeformat)
            .font(.callout)
        TextField("Meine Antwort", text: $eingabe.text, axis: .vertical)
            .textFieldStyle(.roundedBorder)
            .autocorrectionDisabled().textInputAutocapitalization(.never)
            .lineLimit(1...5)
            .focused($schreibt)
            .onChange(of: eingabe) { offen = false }
            .accessibilityFocused($fokus, equals: .eingabe).id(Ort.eingabe)
            .accessibilityHint(Text(eingabeformat))
            .accessibilityIdentifier("ziel-eingabe")
        if fall.ganzeZahlen {
            WertblattTaste(art: .vorzeichen, titel: "Meine Antwort", kennung: "ziel-blatt",
                           wert: $eingabe.blatt) { schreibt = false }
        }
        if versuch.zurückZurEingabe {
            Text("Du hast die Antworten schon gesehen. Das bleibt beim Versuch vermerkt.").font(.callout)
        }
        Button("Meine Eingabe prüfen") {
            schreibt = false
            if let art = eingabe.vergleichen(fall) {
                ausführen(.abgeben(art))
            } else { offen = true }
        }.disabled(eingabe.text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            .buttonStyle(.borderedProminent).accessibilityIdentifier("ziel-eingabe-pruefen")
        if offen {
            let meldung = fall.ganzeZahlen
                 ? "Ich kann hier keine eindeutige ganze Zahl lesen. Prüfe deine Eingabe oder wähle eine Antwort aus."
                 : "Diesen Wortlaut kann ich nicht sicher beurteilen. Deine Antwort bleibt offen. Vergleiche die beiden Vorschläge oder besprich deine Idee."
            Text(meldung + " " + Zielweg.Fall.schreibhilfe(ganzeZahlen: fall.ganzeZahlen, nachOffenerEingabe: eingabe.text))
                .accessibilityFocused($fokus, equals: .unsicher).id(Ort.unsicher)
                .accessibilityIdentifier("ziel-unsicher")
        }
        Button {
            schreibt = false
            ausführen(.auswahl)
        } label: {
            Label("Zwei Antworten zur Wahl", systemImage: "list.bullet")
        }.accessibilityIdentifier("ziel-optionen")
    }

    @ViewBuilder private var vorübung: some View {
        if let v = versuch.vorübung, v.offen {
            VStack(alignment: .leading, spacing: 10) {
                Text("Vorübung").font(.headline).accessibilityAddTraits(.isHeader)
                    .accessibilityFocused($fokus, equals: .vorübung).id(Ort.vorübung)
                Grundarbeit(übung: v, scroll: scroll, gespeichert: true) { schritt in
                    ausführen(.grundlageV1(schritt))
                }
            }
            .padding(14).background(.background, in: RoundedRectangle(cornerRadius: 16))
        } else if Grundkurs.finden(weg.id) != nil {
            Button {
                schreibt = false
                ausführen(.grundlageV1(.öffnen))
            } label: {
                let titel = versuch.vorübung == nil ? "Leichtere Vorübung als Hilfe" : "Vorübung wieder öffnen"
                Label(titel, systemImage: "square.stack").frame(minHeight: 44)
            }.accessibilityIdentifier("ziel-voruebung")
        }
    }

    @ViewBuilder private var hilfen: some View {
        if versuch.darstellung {
            Text(weg.darstellung).padding(14)
                .background(.background, in: RoundedRectangle(cornerRadius: 14))
                .accessibilityFocused($fokus, equals: .bild).id(Ort.bild).accessibilityIdentifier("ziel-bild")
        } else {
            Button {
                schreibt = false
                ausführen(.darstellung)
            } label: {
                Label("Anders erklären", systemImage: "eye")
            }.accessibilityIdentifier("ziel-anders")
        }
        if versuch.tipps > 0 {
            let tipps = [fall.tipp, fall.schritt, fall.auflösung]
            VStack(alignment: .leading, spacing: 10) {
                Text("Hilfe \(versuch.tipps) von 3").font(.headline)
                ForEach(0..<versuch.tipps, id: \.self) { i in Text(tipps[i]) }
            }
            .padding(14)
            .background(.background, in: RoundedRectangle(cornerRadius: 14))
            .accessibilityElement(children: .combine)
            .accessibilityFocused($fokus, equals: .tipp).id(Ort.tipp)
            .accessibilityIdentifier("ziel-hilfe-\(versuch.tipps)")
        }
        if versuch.tipps < 3 {
            let namen = ["Einen Tipp holen", "Ersten Schritt zeigen", "Lösung mit Begründung zeigen"]
            Button(namen[versuch.tipps]) {
                schreibt = false
                ausführen(.tipp)
            }.accessibilityIdentifier("ziel-tipp")
        }
    }
}

/// Ein gemeinsamer Player für die Vorlesetasten einer Lernreise.
/// Nur die Taste mit dem letzten Auftrag darf ihn beim Verschwinden
/// stoppen. Ein später bestätigter früherer Wunsch startet keinen Ton.
@MainActor
final class Vorlesegruppe {
    static func unterbricht(_ meldung: Notification) -> Bool {
        guard let wert = meldung.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt else { return true }
        return wert != AVAudioSession.InterruptionType.ended.rawValue
    }

    private(set) var zuständig: UUID?
    private(set) lazy var ton = Vorleseauftrag()

    func wählen(_ taste: UUID) {
        guard zuständig != taste else { return }
        stoppen()
        zuständig = taste
    }

    func stoppen(von taste: UUID) {
        guard zuständig == taste else { return }
        stoppen()
    }

    func stoppen() {
        guard zuständig != nil else { return }
        zuständig = nil
        ton.stoppe()
    }
}

extension EnvironmentValues {
    @Entry var vorlesegruppe: Vorlesegruppe? = nil
}

extension View {
    /// Nur ein neuer Tastendruck darf die Wiedergabe wieder aufnehmen.
    @MainActor
    func beiTonunterbruch(_ aktion: @escaping @MainActor () -> Void) -> some View {
        onReceive(NotificationCenter.default.publisher(for: AVAudioSession.interruptionNotification)
            .receive(on: RunLoop.main)) { meldung in
            if Vorlesegruppe.unterbricht(meldung) { aktion() }
        }
    }
}

/// Der Vorlesewunsch wird vor der Wiedergabe verbucht. Ein durch einen
/// Neustart wiederhergestellter Wunsch startet niemals automatisch Ton.
@MainActor
struct Zielton: View {
    let text: String
    let fach: Reisefach
    let freigegeben: Bool
    var kennung: String = "ziel-ton"
    var originalsprache = false
    var bezeichnung: String?
    var stoppSignal: Int = 0
    let anfragen: () -> Void
    @Environment(\.vorlesegruppe) private var gemeinsam
    @State private var einzeln = Vorlesegruppe()
    @State private var taste = UUID()
    private var gruppe: Vorlesegruppe { gemeinsam ?? einzeln }
    @State private var stimme: String?
    @State private var fehlt = false
    @State private var wartet = false
    @Environment(\.scenePhase) private var phase

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            if stimme != nil {
                Button {
                    guard phase == .active else { return }
                    gruppe.wählen(taste)
                    if freigegeben { hören() }
                    else { wartet = true; anfragen() }
                } label: {
                    Label(bezeichnung.map { $0 + " vorlesen" } ?? "Vorlesen", systemImage: "speaker.wave.2")
                }.accessibilityIdentifier(kennung)
                Button(bezeichnung.map { $0 + " stoppen" } ?? "Ton stoppen") { stoppen() }
                    .accessibilityIdentifier(kennung + "-stopp")
                if !originalsprache && (fach == .englisch || fach == .franzoesisch) {
                    Text("Die Vorlesestimme spricht Deutsch. Fremde Wörter können anders klingen.").font(.callout)
                }
            }
            if fehlt {
                Text((bezeichnung.map { $0 + " · " } ?? "") + "Kein Ton verfügbar. Du kannst hier lesen oder dir vorlesen lassen.")
                    .font(.callout).accessibilityIdentifier(kennung + "-fehlt")
            }
        }
        .task(id: originalsprache ? fach : .deutsch) {
            stoppen()
            stimme = nil
            fehlt = false
            let id = await gruppe.ton.stimme(für: originalsprache ? fach.sprachstimmen : ["de-CH", "de-DE"])
            guard !Task.isCancelled else { return }
            stimme = id
            fehlt = id == nil
        }
        .onChange(of: freigegeben) {
            if freigegeben && wartet { wartet = false; hören() }
        }
        .onChange(of: text) { stoppen() }
        .onChange(of: stoppSignal) { stoppen() }
        .beiTonunterbruch { stoppen() }
        .onChange(of: phase) { if phase != .active { stoppen() } }
        .onDisappear { stoppen() }
    }

    private func hören() {
        guard phase == .active, gruppe.zuständig == taste, let stimme else { return }
        fehlt = false
        let inhalt = originalsprache ? text : Reisekarte.sprechtext(text, fach: fach)
        gruppe.ton.sprich(inhalt, stimmenID: stimme) {
            if gruppe.zuständig == taste { fehlt = true }
        }
    }

    private func stoppen() {
        wartet = false
        gruppe.stoppen(von: taste)
    }
}

@MainActor
struct ZielberichtView: View {
    let journal: Zieljournal

    var body: some View {
        DisclosureGroup("Übungswege · \(journal.belege.count) bestätigte Antworten") {
            Text("Bis zu 20 Antworten aus allen Klassen und Kantonen. Eine Wahl oder eine passende Eingabe zeigt keine freie Erklärung und keine praktische Ausführung. Andere Hilfen sind unbekannt.")
            ForEach(Array(journal.belege.suffix(20).reversed())) { b in
                VStack(alignment: .leading, spacing: 7) {
                    if b.zeit > 0 { Text(Date(timeIntervalSince1970: TimeInterval(b.zeit)).formatted()).font(.headline) }
                    Text(journal.bericht(b))
                }.padding(.vertical, 8)
            }
        }
    }
}

/// Der offene Teil zeigt nur die gewählte Rückfrage. Weder die
/// Musterlösung noch ein vorher angeklickter Wert werden vorgegeben.
@MainActor
private struct ProbeAufgabeView: View {
    let blatt: Zielprobe.Blatt
    let fach: Reisefach
    let scroll: ScrollViewProxy
    let senden: (Zielprobe.Schritt) -> Void
    @State private var text = Zielentwurf()
    @State private var wahl: Int?
    @State private var unklar = false
    @State private var verlassen = false
    @FocusState private var schreibt: Bool
    @AccessibilityFocusState private var fokus: Ort?
    @Environment(\.scenePhase) private var phase
    @State private var notiz = Lernnotiz()
    private enum Ort: Hashable { case frage, hinweis, wählen, offen, eingabe }

    private var eingabeformat: String {
        let regel = blatt.aufgabe.ganzeZahlen ? "Schreibe nur die Zahl." : "Du kannst eine kurze Antwort eingeben. Ich kenne nur wenige genaue Formulierungen."
        return regel + " " + Zielweg.Fall.schreibhilfe(ganzeZahlen: blatt.aufgabe.ganzeZahlen)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Label(blatt.art.titel, systemImage: blatt.art.symbol)
                .font(.title2.bold()).accessibilityAddTraits(.isHeader)
                .accessibilityFocused($fokus, equals: .frage).id(Ort.frage)
            if blatt.begegnung > 1 { Text("Diese Frage hast du schon einmal geöffnet.") }
            Text(blatt.aufgabe.frage).font(.title3.bold())
                .accessibilityLabel(Text(Reisekarte.sprechtext(blatt.aufgabe.frage, fach: fach)))
                .accessibilityIdentifier("probe-frage")
            Lesefenster(text: blatt.aufgabe.frage, fach: fach, ort: "probe")
            Zielton(text: blatt.auswahl ? blatt.vorlage : blatt.vorlage + " … " + eingabeformat,
                    fach: fach, freigegeben: blatt.vorlesen) {
                schreibt = false
                senden(.vorlesen(blatt.art))
            }
            if blatt.tipp {
                Label(blatt.aufgabe.tipp, systemImage: "lightbulb")
                    .padding().background(.teal.opacity(0.12), in: RoundedRectangle(cornerRadius: 16))
                    .accessibilityFocused($fokus, equals: .hinweis).id(Ort.hinweis)
                    .accessibilityIdentifier("probe-hinweis")
            } else {
                Button("Kleiner Tipp") { schreibt = false; senden(.tipp(blatt.art)) }
                    .accessibilityIdentifier("probe-tipp")
            }
            if blatt.auswahl { optionen } else { eingeben }
            Lernentwurf(notiz: $notiz)
            Text("Lass Namen und private Angaben weg. Wir merken uns den Vergleich und die geöffneten Hilfen. Dein Text und deine Skizze verschwinden beim Verlassen des Blatts.")
                .font(.callout).foregroundStyle(.secondary)
            Button("Frage ohne Antwort auslassen") { schreibt = false; verlassen = true }
                .accessibilityIdentifier("probe-auslassen")
                .confirmationDialog("Diese Frage für diesen Versuch auslassen?", isPresented: $verlassen, titleVisibility: .visible) {
                    Button("Ohne Antwort auslassen") { senden(.auslassen(blatt.art)) }
                    Button("Weiterarbeiten", role: .cancel) {}
                } message: {
                    Text("Wenn du nur eine Pause möchtest, wähle oben «Zum Ziel».")
                }
        }
        .onAppear { zeigen(.frage) }
        .onChange(of: blatt.tipp) { zeigen(.hinweis) }
        .onChange(of: blatt.auswahl) {
            wahl = nil
            unklar = false
            zeigen(blatt.auswahl ? .wählen : .eingabe)
        }
        .onChange(of: unklar) { if unklar { zeigen(.offen) } }
        .onChange(of: phase) { if phase != .active { schreibt = false } }
    }

    private func zeigen(_ ort: Ort) {
        scroll.scrollTo(ort, anchor: .center)
        fokus = ort
    }

    @ViewBuilder private var eingeben: some View {
        Text(eingabeformat)
            .font(.callout)
        TextField("Meine Antwort", text: $text.text, axis: .vertical)
            .textFieldStyle(.roundedBorder).focused($schreibt)
            .autocorrectionDisabled().textInputAutocapitalization(.never).lineLimit(1...5)
            .accessibilityFocused($fokus, equals: .eingabe).id(Ort.eingabe)
            .accessibilityHint(Text(eingabeformat))
            .accessibilityIdentifier("probe-text")
            .onChange(of: text) { unklar = false }
        if blatt.aufgabe.ganzeZahlen {
            WertblattTaste(art: .vorzeichen, titel: "Meine Antwort", kennung: "probe-blatt",
                           wert: $text.blatt) { schreibt = false }
        }
        if blatt.zurückZurEingabe {
            Text("Du hast die Antworten schon gesehen. Das bleibt beim Versuch vermerkt.").font(.callout)
                .accessibilityIdentifier("probe-wechselhinweis")
        }
        Button("Eingabe bestätigen") {
            schreibt = false
            if let wert = text.vergleichen(blatt.aufgabe) { senden(.antwort(blatt.art, wert)) }
            else { unklar = true }
        }.disabled(text.text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            .buttonStyle(.borderedProminent).accessibilityIdentifier("probe-pruefen")
        if unklar {
            let meldung = blatt.aufgabe.ganzeZahlen
                 ? "Ich kann keine eindeutige ganze Zahl lesen. Prüfe deine Eingabe oder wähle unten aus."
                 : "Diese Formulierung kann ich nicht sicher prüfen. Sie bleibt offen. Du kannst neu schreiben oder eine Antwort wählen."
            Text(meldung + " " + Zielweg.Fall.schreibhilfe(ganzeZahlen: blatt.aufgabe.ganzeZahlen, nachOffenerEingabe: text.text))
                .accessibilityFocused($fokus, equals: .offen).id(Ort.offen)
                .accessibilityIdentifier("probe-offen")
        }
        Button("Antworten zur Wahl zeigen") {
            schreibt = false
            senden(.auswahl(blatt.art))
        }.accessibilityIdentifier("probe-optionen")
    }

    @ViewBuilder private var optionen: some View {
        Text("Welche Antwort passt?").font(.headline)
            .accessibilityFocused($fokus, equals: .wählen).id(Ort.wählen)
        let liste = blatt.optionen
        ForEach(liste.indices, id: \.self) { i in
            Button {
                wahl = i
            } label: {
                Label(liste[i], systemImage: wahl == i ? "checkmark.circle.fill" : "circle")
                    .frame(minHeight: 44)
            }.accessibilityAddTraits(wahl == i ? .isSelected : [])
                .accessibilityLabel(Text(Reisekarte.sprechtext(liste[i], fach: fach)))
                .accessibilityIdentifier("probe-wahl-\(i)")
        }
        Button("Wahl bestätigen") {
            if let wahl { senden(.antwort(blatt.art, .auswahl(wahl))) }
        }.disabled(wahl == nil).buttonStyle(.borderedProminent)
            .accessibilityIdentifier("probe-bestaetigen")
        Button("Zur eigenen Eingabe") { senden(.tastatur(blatt.art)) }
            .accessibilityIdentifier("probe-zur-tastatur")
    }
}

@MainActor
private struct ProbeWegView: View {
    let probe: Zielprobe
    let senden: (Zielprobe.Schritt) -> Void
    @State private var angabe: Zielprobe.Angabe?
    @AccessibilityFocusState private var kopf: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Deine Zusatzfragen").font(.title2.bold()).accessibilityAddTraits(.isHeader)
                .accessibilityFocused($kopf).id("probe-vergleich")
            if let b = probe.blätter.last {
                ergebnis(b)
                if probe.blätter.count > 1 {
                    DisclosureGroup("Bisherige Fragen ansehen") {
                        ForEach(Array(probe.blätter.dropLast())) { vorher in
                            ergebnis(vorher)
                            Divider()
                        }
                    }
                }
            }
            if let a = probe.angabe {
                Text("Deine Angabe · " + a.text).accessibilityIdentifier("probe-angabe")
            } else if probe.darfEinschätzen { einschätzen }
            Text(probe.hinweis).accessibilityIdentifier("probe-grund")
            if let art = probe.vorschlag {
                Button {
                    senden(.öffnen(art))
                } label: {
                    Label(art.titel, systemImage: art.symbol).frame(minHeight: 44)
                }.buttonStyle(.borderedProminent).accessibilityIdentifier("probe-start-" + art.rawValue)
                let andere = probe.verfügbar.filter { $0 != art }
                ForEach(andere, id: \.self) { teil in
                    Button(teil.titel) { senden(.öffnen(teil)) }
                        .accessibilityIdentifier("probe-start-" + teil.rawValue)
                }
            }
            Text("Du kannst die Fragen auslassen. Deine erste Antwort bleibt erhalten. Eine einzelne Antwort verrät nicht, wie du auf deine Idee gekommen bist.")
                .font(.callout).foregroundStyle(.secondary)
        }.padding(14).background(.background, in: RoundedRectangle(cornerRadius: 16))
            .onAppear { if !probe.blätter.isEmpty { kopf = true } }
    }

    @ViewBuilder private var einschätzen: some View {
        DisclosureGroup("Wie ging es dir bei der Aufgabe? · freiwillig") {
            ForEach(Zielprobe.Angabe.allCases, id: \.self) { wert in
                Button {
                    angabe = wert
                } label: {
                    Label(wert.text, systemImage: angabe == wert ? "checkmark.circle.fill" : "circle")
                        .frame(minHeight: 44)
                }.accessibilityIdentifier("probe-meinung-" + wert.rawValue)
                    .accessibilityAddTraits(angabe == wert ? .isSelected : [])
            }
            Button("Meine Angabe bestätigen") {
                if let angabe { senden(.einschätzen(angabe)) }
            }.disabled(angabe == nil).accessibilityIdentifier("probe-meinung-speichern")
            Text("Deine Angabe steht dann im Reisebuch. Nur die letzte Übung, Anwendung oder Wiederholung kann den nächsten Termin vorziehen.").font(.callout)
        }.accessibilityIdentifier("probe-meinung")
    }

    @ViewBuilder private func ergebnis(_ b: Zielprobe.Blatt) -> some View {
        Text(b.art.titel).font(.headline)
        Text(b.aufgabe.frage)
        if let ergebnis = b.ergebnis, let lösung = b.erklärung {
            Text(ergebnis).bold().accessibilityIdentifier("probe-ergebnis-" + b.art.rawValue)
            Text(lösung).accessibilityIdentifier("probe-loesung-" + b.art.rawValue)
        } else if b.ausgelassen {
            Text("Ohne Antwort ausgelassen.").accessibilityIdentifier("probe-ausgelassen")
        }
        Text(b.hilfetext).font(.callout).foregroundStyle(.secondary)
    }
}

/// Eigene Filter im Reisebuch. Die Klasse des Kindes und angefangene
/// Aufgaben bleiben beim Nachschauen in einem anderen Jahrgang erhalten.
@MainActor
struct FamilienzieleView: View {
    let heft: Lernreise
    @State private var kanton: Reisekanton
    @State private var klasse: Int
    @State private var fach: Reisefach?
    @State private var nurBesucht = false
    @State private var auswahl: String?
    @State private var geladen: String?
    @State private var zeilen = [Zielblick]()

    init(heft: Lernreise) {
        self.heft = heft
        _kanton = State(initialValue: heft.kanton)
        _klasse = State(initialValue: heft.stufe)
    }

    private var filter: String { "\(kanton.rawValue) · \(klasse). Klasse" }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Label("Lernziele und Ideen für zu Hause", systemImage: "person.2")
                .font(.title2.bold()).accessibilityAddTraits(.isHeader)
            Text("Die Filter gelten nur für diese Lernzielansicht. Sie schränken die exportierte Datei nicht ein. Jede Antwort zählt beim Kanton der Abgabe.")
                .font(.callout)
            Picker("Kanton", selection: $kanton) {
                ForEach(Reisekanton.allCases, id: \.self) { wert in
                    Text(wert.rawValue).tag(wert)
                }
            }.pickerStyle(.segmented).accessibilityIdentifier("familie-kanton")
            Picker("Klasse", selection: $klasse) {
                ForEach(1...6, id: \.self) { stufe in
                    Text("\(stufe). Klasse").tag(stufe)
                }
            }.accessibilityIdentifier("familie-klasse")
            if geladen == filter {
                übersicht
            } else {
                ProgressView("Lernziele werden geordnet …")
            }
        }
        .padding(16)
        .background(.background, in: RoundedRectangle(cornerRadius: 18))
        .task(id: filter) {
            let ort = kanton
            let stufe = klasse
            let schlüssel = filter
            let stand = heft
            fach = nil
            auswahl = nil
            let wert = await Task.detached(priority: .userInitiated) {
                stand.zielübersicht(kanton: ort, klasse: stufe)
            }.value
            guard !Task.isCancelled, filter == schlüssel else { return }
            zeilen = wert
            geladen = schlüssel
        }
    }

    @ViewBuilder private var übersicht: some View {
        let liste = zeilen.filter { (fach == nil || $0.ziel.fach == fach) && (!nurBesucht || $0.hatVerlauf) }
        Picker("Fach", selection: $fach) {
            Text("Alle Fächer").tag(nil as Reisefach?)
            ForEach(kanton.fächer(stufe: klasse), id: \.self) { gebiet in
                Text(gebiet.titel).tag(Optional(gebiet))
            }
        }.accessibilityIdentifier("familie-fach")
        Toggle("Nur Ziele mit Eintrag oder verbundener Stationsantwort", isOn: $nurBesucht)
            .accessibilityIdentifier("familie-belegt")
        if zeilen.isEmpty {
            Text("Die Lernziele konnten nicht geladen werden.")
        } else if liste.isEmpty {
            Text("In dieser Auswahl gibt es noch keinen Eintrag. Schalte den Filter aus, um die Übungen für zu Hause zu sehen.")
        } else {
            let aktiv = liste.first(where: { $0.id == auswahl }) ?? liste.first(where: \.hatVerlauf) ?? liste[0]
            Picker("Lernziel", selection: Binding<String>(get: { aktiv.id }, set: { auswahl = $0 })) {
                ForEach(liste) { eintrag in
                    Text(eintrag.ziel.fach.titel + " · " + eintrag.ziel.titel).tag(eintrag.id)
                }
            }.accessibilityIdentifier("familie-ziel")
            Familienkarte(blick: aktiv).id(filter + aktiv.id)
        }
    }
}

@MainActor
private struct Familienkarte: View {
    let blick: Zielblick

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Divider()
            Label(blick.ziel.fach.titel + " · " + blick.ziel.titel, systemImage: blick.ziel.fach.symbol)
                .font(.headline).accessibilityAddTraits(.isHeader)
            if blick.hatVerlauf {
                DisclosureGroup {
                    Verlaufseinträge(blick: blick)
                    if let text = blick.ersteKurzantwortOhneHilfe {
                        Text("Erste Abgabe ohne vermerkte Hilfsanfrage").font(.headline)
                        Text(text).accessibilityIdentifier("familie-kurz-ohne")
                    }
                } label: {
                    Label("Einträge zu diesem Thema", systemImage: "list.bullet.rectangle")
                        .frame(minHeight: 44).accessibilityIdentifier("familie-eintraege")
                }
            }
            if let b = blick.letzte {
                beobachtung("Letzte Übungsantwort", b)
                if let probe = blick.zusatz, !probe.blätter.isEmpty {
                    zusatz(probe)
                }
                if let eigen = blick.eingetippt {
                    if eigen.id == b.id {
                        Text("Diese Antwort wurde ohne geöffnete Hilfe eingetippt.").font(.subheadline.bold())
                    } else {
                        beobachtung("Zuletzt ohne geöffnete Hilfe eingetippt", eigen)
                    }
                } else {
                    Text("Bisher keine bestätigte Tastatureingabe ohne geöffnete Hilfe.")
                }
                if let blatt = blick.vomSchreibblatt {
                    if blatt.id == b.id {
                        Text("Diese Zahl wurde ohne vermerkte Hilfe vom Schreibblatt übernommen.").font(.subheadline.bold())
                    } else {
                        beobachtung("Zuletzt ohne vermerkte Hilfe vom Schreibblatt übernommen", blatt)
                    }
                    Text("Ob das Kind mit dem Finger, dem Stift oder den Zifferntasten gearbeitet hat, bleibt offen.")
                        .font(.callout).accessibilityIdentifier("familie-schreibblatt")
                }
                if let transfer = blick.anwendung {
                    if transfer.id != b.id && transfer.id != blick.eingetippt?.id && transfer.id != blick.vomSchreibblatt?.id {
                        beobachtung("Letzte Aufgabe in neuer Situation", transfer)
                    }
                } else {
                    Text("Im Teil «In einer neuen Situation» ist noch keine Antwort bestätigt.")
                }
                einschätzung
            } else {
                Text("Noch keine bestätigte Antwort im Übungsweg.")
            }
            if let a = blick.modul {
                Text("Letzte Auswahl im Modultest").font(.subheadline.bold())
                datum(a.zeit)
                Text(a.karte.frage)
                Text(a.passt ? "Die Wahl passte." : "Die Wahl passte noch nicht.")
                Text(a.mitTipp ? "Kartentipp geöffnet" : "Kein Kartentipp geöffnet")
                if a.tonAngefordert { Text("Vorlesen angefordert") }
            }
            Text("Andere Hilfen sind unbekannt. Eine passende Antwort zeigt noch nicht, ob das Kind den Weg selbst erklären oder vormachen kann.")
                .font(.callout).foregroundStyle(.secondary)
            gespräche
            daheim
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    @ViewBuilder private var einschätzung: some View {
        if let angabe = blick.einschätzung, let b = blick.eigeneAngabe {
            Text(b.id == blick.letzte?.id ? "Eigene Angabe zur letzten Antwort" : "Eigene Angabe zu einer früheren Antwort")
                .font(.subheadline.bold())
            Text("«" + angabe.text + "»")
            Text("Zur Abgabe · " + b.id.teil.titel + " · Versuch \(b.id.nummer)").font(.callout)
            datum(b.zeit)
        } else {
            Text("Zum Übungsweg liegt keine eigene Einschätzung vor.")
        }
    }

    private func beobachtung(_ titel: String, _ b: Zielweg.Beobachtung) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(titel).font(.subheadline.bold())
            Text("\(b.id.teil.titel) · Versuch \(b.id.nummer)")
            datum(b.zeit)
            if b.kanton != b.versuch.kanton { Text("Begonnen in " + b.versuch.kanton.rawValue) }
            Text(blick.ziel.fall(b.id.teil).frage)
            Text(b.ergebnis)
            Text(b.hilfetext).font(.callout)
        }
    }

    @ViewBuilder private func datum(_ zeit: Int64) -> some View {
        if zeit > 0 { Text(Date(timeIntervalSince1970: TimeInterval(zeit)).formatted()).font(.callout) }
        else { Text("Gerätezeit unklar").font(.callout) }
    }

    private func zusatz(_ probe: Zielprobe) -> some View {
        DisclosureGroup("Zusatzfragen zur letzten Abgabe") {
            ForEach(probe.blätter) { blatt in
                VStack(alignment: .leading, spacing: 6) {
                    Text(blatt.art.titel).font(.subheadline.bold())
                    Text(blatt.aufgabe.frage)
                    Text(blatt.ergebnis ?? (blatt.ausgelassen ? "Ausgelassen" : "Noch offen"))
                    Text(blatt.hilfetext).font(.callout)
                }.padding(.vertical, 8)
            }
        }
    }

    @ViewBuilder private var gespräche: some View {
        let liste = blick.gespräche
        if !liste.isEmpty {
            Text("Eigene Angaben des Kindes").font(.headline)
            Text("Die App hat diese Angaben nicht überprüft.").font(.callout)
            ForEach(liste) { g in
                VStack(alignment: .leading, spacing: 6) {
                    Text(g.titel).font(.subheadline.bold())
                    Text("«" + g.angabe + "»")
                    Text(g.aufgabe)
                    Text(g.rat).font(.callout.bold()).accessibilityIdentifier("familie-rat-" + g.id)
                    Zielton(text: g.vorlesen, fach: blick.ziel.fach, freigegeben: true,
                            kennung: "familie-ton-" + g.id, bezeichnung: g.titel) {}
                }
                .padding(.vertical, 6)
            }
        }
    }

    @ViewBuilder private var daheim: some View {
        if let idee = blick.daheim {
            VStack(alignment: .leading, spacing: 9) {
                Label("Gemeinsam ausprobieren", systemImage: "house").font(.headline)
                Text(idee.idee).accessibilityIdentifier("familie-idee")
                Text(blick.gemeinsam)
                Text(idee.beobachten).font(.headline).accessibilityIdentifier("familie-beobachten")
                Zielton(text: [idee.idee, blick.gemeinsam, idee.beobachten].joined(separator: " "),
                        fach: blick.ziel.fach, freigegeben: true) {}
            }
            .padding(14)
            .background(blick.ziel.fach.farbe.opacity(0.12), in: RoundedRectangle(cornerRadius: 14))
        } else { Text("Die Übung für zu Hause konnte nicht geladen werden.") }
    }
}
