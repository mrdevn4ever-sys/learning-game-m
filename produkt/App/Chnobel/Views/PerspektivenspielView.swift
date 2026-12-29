import AVFoundation
import Combine
import SwiftUI
import TaskEngine

@MainActor
struct PerspektivenspielView: View {
    @State private var spiel: Perspektivenspiel
    @State private var vorlesen = Vorleseauftrag()
    @State private var stimme: String?
    @State private var gesucht = false
    @State private var tonFehlt = false
    @Environment(\.scenePhase) private var phase
    @AccessibilityFocusState private var fokus: Stelle?

    private let auswahlHinweis = "Wähle eine Idee. Vergleiche sie danach mit einer anderen."
    private let transferHinweis = "Erzähle oder zeichne deinen Vorschlag. Begründe ihn. Deine Erklärung bleibt bei dir."
    private let vergleichHinweis = "Was ist bei deiner Idee anders? Wer kommt damit gut zurecht? Wem fehlt etwas?"

    private enum Stelle: Hashable { case start, wirkung, auftrag, beispiel, hilfe }
    private var geschichte: Entscheidungsgeschichte { spiel.geschichte }

    init(_ geschichte: Entscheidungsgeschichte) {
        _spiel = State(initialValue: Perspektivenspiel(geschichte))
    }

    var body: some View {
        ScrollViewReader { scroll in
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text(geschichte.titel).font(.title.bold()).accessibilityAddTraits(.isHeader)
                        .accessibilityFocused($fokus, equals: .start).id(Stelle.start)
                    if gesucht && (stimme == nil || tonFehlt) {
                        Label("Kein Ton. Du kannst mit jemandem zusammen lesen.", systemImage: "speaker.slash")
                    }
                    if spiel.anwendung {
                        transfer(scroll)
                    } else {
                        szene(scroll)
                    }
                }
                .font(.title3)
                .frame(maxWidth: 660, alignment: .leading)
                .padding()
                .frame(maxWidth: .infinity)
            }
        }
        .navigationTitle("Du entscheidest")
        .navigationBarTitleDisplayMode(.inline)
        .background(Color(uiColor: .systemGroupedBackground))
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
                Button { vorlesen.stoppe() } label: {
                    Label("Ton stoppen", systemImage: "stop.circle")
                }
            }
        }
    }

    @ViewBuilder private func szene(_ scroll: ScrollViewProxy) -> some View {
        sprechkarte("Die Geschichte", geschichte.szene + " " + geschichte.frage, ziel: nil, zusatz: " " + auswahlHinweis)
        Text(auswahlHinweis)
            .font(.headline)
        ForEach(geschichte.wege.indices, id: \.self) { i in
            let weg = geschichte.wege[i]
            VStack(alignment: .leading, spacing: 6) {
                Button {
                    spiel.wähle(i)
                    zeigen(.wirkung, scroll)
                } label: {
                    Label(weg.text, systemImage: spiel.reihenfolge.contains(i) ? "eye.fill" : "circle")
                        .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                        .multilineTextAlignment(.leading)
                }
                .buttonStyle(.borderedProminent)
                .accessibilityValue(spiel.reihenfolge.contains(i) ? "Schon betrachtet" : "Noch offen")
                .accessibilityAddTraits(spiel.reihenfolge.last == i ? .isSelected : [])
                .accessibilityIdentifier("geschichte-weg-\(i)")
                ton("Idee \(i + 1) hören", weg.text)
            }
        }
        if let folge = spiel.folge {
            let titel = folge.passt ? "So kann es gehen" : "Was bleibt dabei offen?"
            let wahl = "Deine Wahl war «" + folge.text + "» "
            sprechkarte(titel, wahl + folge.folge + " " + folge.weiter, ziel: .wirkung)
            if spiel.kannÜbertragen {
                sprechkarte("Merke dir", geschichte.wissen, ziel: nil)
                Button("Ein neuer Fall") { spiel.übertragen(); zeigen(.auftrag, scroll) }
                    .buttonStyle(.borderedProminent).controlSize(.large)
                    .accessibilityIdentifier("geschichte-transfer")
            } else {
                Button("Noch eine Idee anschauen") { zeigen(.start, scroll) }
                    .frame(minHeight: 44).accessibilityIdentifier("geschichte-nochmal")
            }
        }
        if spiel.hilfen < 2 {
            Button {
                spiel.hilfe()
                zeigen(.hilfe, scroll)
            } label: {
                Label(spiel.hilfen == 0 ? "Gib mir einen Tipp" : "Anders anschauen", systemImage: "lightbulb")
                    .frame(minHeight: 44)
            }.accessibilityIdentifier("geschichte-hilfe")
        }
        if spiel.hilfen > 0 {
            sprechkarte("Tipp", geschichte.hilfe, ziel: spiel.hilfen == 1 ? .hilfe : nil)
        }
        if spiel.hilfen == 2 {
            sprechkarte("Anders anschauen", geschichte.wechsel, ziel: .hilfe)
        }
    }

    @ViewBuilder private func transfer(_ scroll: ScrollViewProxy) -> some View {
        sprechkarte("Ein neuer Fall", geschichte.auftrag, ziel: .auftrag, zusatz: " " + transferHinweis)
        Text(transferHinweis)
        Button(spiel.beispielSichtbar ? "Beispiel schliessen" : "Mit einem Beispiel vergleichen") {
            spiel.vergleichen()
            zeigen(spiel.beispielSichtbar ? .beispiel : .auftrag, scroll)
        }
        .buttonStyle(.borderedProminent).controlSize(.large)
        .accessibilityIdentifier("geschichte-vergleichen")
        if spiel.beispielSichtbar {
            sprechkarte("Ein möglicher Vorschlag", geschichte.beispiel, ziel: .beispiel, zusatz: " " + vergleichHinweis)
            Text(vergleichHinweis)
        }
        Button("Die Ideen noch einmal vergleichen") { spiel.zurück(); zeigen(.start, scroll) }
            .frame(minHeight: 44).accessibilityIdentifier("geschichte-zurueck")
        Button("Geschichte neu starten") { spiel = Perspektivenspiel(geschichte); zeigen(.start, scroll) }
            .frame(minHeight: 44).accessibilityIdentifier("geschichte-neu")
    }

    private func sprechkarte(_ titel: String, _ text: String, ziel: Stelle?, zusatz: String = "") -> some View {
        VStack(alignment: .leading, spacing: 8) {
            if let ziel {
                Text(titel).font(.headline).accessibilityAddTraits(.isHeader)
                    .accessibilityFocused($fokus, equals: ziel).id(ziel)
            } else {
                Text(titel).font(.headline).accessibilityAddTraits(.isHeader)
            }
            if ziel == .wirkung || ziel == .beispiel {
                Text(text).fixedSize(horizontal: false, vertical: true)
                    .accessibilityIdentifier(ziel == .wirkung ? "geschichte-wirkung" : "geschichte-beispiel")
            } else {
                Text(text).fixedSize(horizontal: false, vertical: true)
            }
            ton(titel + " hören", text + zusatz)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 18))
    }

    @ViewBuilder private func ton(_ titel: String, _ text: String) -> some View {
        if let stimme {
            Button {
                guard phase == .active else { return }
                tonFehlt = false
                vorlesen.sprich(text, stimmenID: stimme) { tonFehlt = true }
            } label: {
                Label(titel, systemImage: "speaker.wave.2").font(.body).frame(minHeight: 44)
            }
        }
    }

    private func zeigen(_ ziel: Stelle, _ scroll: ScrollViewProxy) {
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
struct Ratsauswahl: View {
    let klasse: Int
    let ort: Reisekanton
    @Environment(\.lektionszugang) private var zugang

    var body: some View {
        Section("Klassenrat") {
            let fälle = Ratsfall.für(klasse)
            if fälle.isEmpty {
                Text("Die Geschichten konnten nicht geladen werden. Du kannst die übrigen Lernseiten öffnen.")
            } else {
                Text("Lies die Geschichte, prüfe eine Angabe und vergleiche zwei Ideen. Welche Lösung du selbst gut findest, bleibt bei dir.")
            }
            ForEach(fälle) { r in
                NavigationLink {
                    Ratsziel(fall: r, ort: ort).id(ort.rawValue + r.id)
                } label: {
                    VStack(alignment: .leading, spacing: 5) {
                        Text(r.titel).font(.headline)
                        Text(r.thema.titel).font(.callout)
                        if let z = zugang, z.kanton == ort, z.klasse == klasse,
                           let b = z.ratsbuch.letztes(ort, r) {
                            if !b.fertig { Text("Fortsetzen · " + b.weiter) }
                            else { Ratstermin(buch: z.ratsbuch, blatt: b) }
                        }
                    }.frame(minHeight: 48, alignment: .leading)
                }.accessibilityIdentifier("lernen-" + r.id)
            }
        }
    }
}

@MainActor
private struct Ratsziel: View {
    let fall: Ratsfall
    let ort: Reisekanton
    @Environment(\.lektionszugang) private var zugang
    @State private var probe = Ratsbuch()

    var body: some View {
        if let z = zugang, z.kanton == ort, z.klasse == fall.klasse {
            Ratsrunde(fall: fall, buch: z.ratsbuch, ort: ort, beschäftigt: z.beschäftigt,
                      verfügbar: z.bereit, senden: z.speichern)
        } else {
            Ratsrunde(fall: fall, buch: probe, ort: ort, beschäftigt: false, verfügbar: true, flüchtig: true) { a in
                if case .klassenratV1(let id, let zug) = a {
                    _ = probe.anwenden(id, zug, ort: ort, klasse: fall.klasse, zeit: 0)
                }
            }
        }
    }
}

@MainActor
private struct Ratstermin: View {
    let buch: Ratsbuch
    let blatt: Ratsbuch.Blatt

    var body: some View {
        TimelineView(.periodic(from: .now, by: 60)) { takt in
            let jetzt = Int64(takt.date.timeIntervalSince1970)
            if let t = buch.termin(blatt.id, jetzt: jetzt) {
                Text(t <= jetzt ? "Bereit zum Wiederholen" :
                    "Wieder ab " + Date(timeIntervalSince1970: TimeInterval(t)).formatted(date: .abbreviated, time: .shortened))
            } else { Text("Termin offen. Du kannst üben.") }
        }
    }
}

@MainActor
struct Ratsrunde: View {
    let fall: Ratsfall
    let buch: Ratsbuch
    let ort: Reisekanton
    let beschäftigt: Bool
    let verfügbar: Bool
    var flüchtig = false
    let senden: (Lernreise.Aktion) -> Void
    @State private var wahl: Int?
    @State private var zurückschauen = false
    @State private var ton = Vorleseauftrag()
    @State private var stimme: String?
    @State private var tonfehler = false
    @State private var wunsch: Ratsbuch.Kennung?
    @Environment(\.scenePhase) private var phase
    @AccessibilityFocusState private var fokus: Ziel?

    private enum Ziel: Hashable {
        case start, frage, hilfe(Int), meldung, folge(Int), wechsel, beispiel, ende
    }
    private var blatt: Ratsbuch.Blatt? { buch.letztes(ort, fall) }
    private var bereit: Bool { phase == .active && !beschäftigt && verfügbar }

    var body: some View {
        ScrollViewReader { scroll in
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text(fall.titel).font(.title2.bold()).accessibilityAddTraits(.isHeader)
                        .accessibilityFocused($fokus, equals: .start).id(Ziel.start)
                    if flüchtig {
                        Text("Übung ohne Eintrag. Beim Zurückgehen endet diese Runde.").font(.callout)
                    }
                    if !verfügbar {
                        Text("Schritt nicht bestätigt. Schliesse diese Seite und prüfe dein Heft.")
                    }
                    if let b = blatt, !b.fertig || zurückschauen {
                        lesen(b)
                        sachfrage(b)
                        if b.vergleich { ideen(b) }
                        if b.neuerFall { selbst(b) }
                    } else {
                        Text("Zuerst prüfst du eine Angabe in der Geschichte. Dann entdeckst du, was zwei Ideen für andere bedeuten. Am Schluss entscheidest du selbst.")
                        if !flüchtig {
                            Text("Im Heft stehen deine Wahl zur Sachfrage, Hilfen, geöffnete Seiten und deine eigene Angabe. Deine Meinung wird nicht gespeichert.").font(.callout)
                        }
                        if let b = blatt {
                            if !flüchtig { Ratstermin(buch: buch, blatt: b) }
                            Button("Letzte Runde ansehen") { zurückschauen = true }
                        }
                        start
                    }
                }
                .frame(maxWidth: 660, alignment: .leading).padding(20).frame(maxWidth: .infinity)
                .buttonStyle(.bordered).controlSize(.large).disabled(!bereit)
            }
            .onChange(of: blatt) { alt, neu in
                guard let b = neu else { stoppen(); return }
                if alt?.id == b.id, b.vorlesen, alt?.vorlesen != true, !b.vergleich {
                    if wunsch == b.id {
                        wunsch = nil
                        sprechen(b)
                    }
                    return
                }
                stoppen()
                let z: Ziel
                if alt?.id != b.id {
                    wahl = nil
                    zurückschauen = true
                    z = .start
                } else if b.fertig {
                    zurückschauen = true
                    z = .ende
                } else if b.beispiel {
                    z = .beispiel
                } else if b.neuerFall {
                    z = .wechsel
                } else if b.hilfen != alt?.hilfen {
                    z = .hilfe(b.hilfen)
                } else if b.betrachtet.count != alt?.betrachtet.count, let nr = b.betrachtet.last {
                    z = .folge(nr)
                } else {
                    wahl = nil
                    z = .meldung
                }
                guard phase == .active else { return }
                scroll.scrollTo(z, anchor: .top)
                fokus = z
            }
        }
        .navigationTitle("Klassenrat").navigationBarTitleDisplayMode(.inline)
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
        .onDisappear { stoppen() }
        .onChange(of: phase) {
            if phase != .active { stoppen(); stimme = nil }
        }
        .onChange(of: verfügbar) { if !verfügbar { stoppen() } }
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button { stoppen() } label: { Label("Ton stoppen", systemImage: "stop.circle") }
            }
        }
    }

    private var start: some View {
        Button(blatt == nil ? "Geschichte öffnen" : "Neue Runde ohne Lösung") {
            guard bereit, blatt?.fertig != false else { return }
            stoppen()
            senden(.klassenratV1(buch.nächste(ort, fall), .anfangen))
        }.buttonStyle(.borderedProminent).accessibilityIdentifier("rat-start")
    }

    @ViewBuilder private func lesen(_ b: Ratsbuch.Blatt) -> some View {
        Text(fall.szene).font(.title3).lineSpacing(4).accessibilityIdentifier("rat-szene")
        Button {
            guard bereit, stimme != nil, blatt == b else { return }
            stoppen()
            if b.vorlesen || b.vergleich { sprechen(b) }
            else {
                wunsch = b.id
                senden(.klassenratV1(b.id, .hören))
            }
        } label: {
            Label("Geöffnete Texte hören", systemImage: "speaker.wave.2")
        }.disabled(stimme == nil).accessibilityIdentifier("rat-ton")
        if tonfehler { Text("Kein Ton verfügbar. Du kannst alles mitlesen.") }
        if b.hilfen >= 1 {
            Text(fall.tipp).accessibilityFocused($fokus, equals: .hilfe(1)).id(Ziel.hilfe(1))
        }
        if b.hilfen >= 2 {
            Text(fall.schritt).accessibilityFocused($fokus, equals: .hilfe(2)).id(Ziel.hilfe(2))
        }
        if !b.neuerFall && b.hilfen < 2 {
            Button(b.hilfen == 0 ? "Worauf soll ich achten?" : "Anders darstellen") {
                eintragen(.hilfe(b.hilfen + 1), b)
            }.accessibilityIdentifier("rat-hilfe")
        }
    }

    @ViewBuilder private func sachfrage(_ b: Ratsbuch.Blatt) -> some View {
        Text(fall.frage).font(.headline).accessibilityAddTraits(.isHeader)
            .accessibilityFocused($fokus, equals: .frage).id(Ziel.frage)
        let antworten = fall.auswahl(b.id.nr)
        if let text = b.rückmeldung {
            Text(text).font(.headline).accessibilityFocused($fokus, equals: .meldung).id(Ziel.meldung)
                .accessibilityIdentifier("rat-rueckmeldung")
        }
        if b.vergleich {
            Text("Die passende Angabe · " + fall.lösung).font(.headline)
            if let v = b.versuche.last { Text("Deine letzte Wahl · " + antworten[v.wahl]).font(.callout) }
            Text(fall.erklärung).padding().frame(maxWidth: .infinity, alignment: .leading)
                .background(.teal.opacity(0.1), in: RoundedRectangle(cornerRadius: 12))
                .accessibilityIdentifier("rat-erklaerung")
        } else {
            if let v = b.versuche.first { Text("Deine erste Wahl · " + antworten[v.wahl]).font(.callout) }
            ForEach(antworten.indices, id: \.self) { i in
                Button {
                    stoppen()
                    wahl = i
                } label: {
                    Label(antworten[i], systemImage: wahl == i ? "checkmark.circle.fill" : "circle")
                        .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                }.accessibilityAddTraits(wahl == i ? .isSelected : [])
                    .accessibilityIdentifier("rat-antwort-\(i)")
            }
            Button(b.versuche.isEmpty ? "Angabe prüfen" : "Zweite Wahl prüfen") {
                if let wahl { eintragen(.prüfen(b.versuche.count + 1, wahl), b) }
            }.buttonStyle(.borderedProminent).disabled(wahl == nil).accessibilityIdentifier("rat-pruefen")
            Button("Ohne weitere Abgabe zur Erklärung") { eintragen(.auflösen, b) }
                .accessibilityIdentifier("rat-selbst")
        }
    }

    @ViewBuilder private func ideen(_ b: Ratsbuch.Blatt) -> some View {
        Text("Zwei Vorschläge").font(.title3.bold()).accessibilityAddTraits(.isHeader)
        Text("Schau dir beide Folgen an. Öffnen bedeutet nicht zustimmen.").font(.callout)
        ForEach(fall.ideen.indices, id: \.self) { i in
            Text(fall.ideen[i]).font(.headline)
            if b.betrachtet.contains(i) {
                Text(fall.folgen[i]).accessibilityFocused($fokus, equals: .folge(i)).id(Ziel.folge(i))
                    .accessibilityIdentifier("rat-folge-\(i)")
            } else {
                Button("Folge von Idee \(i + 1) ansehen") { eintragen(.anschauen(i), b) }
                    .accessibilityIdentifier("rat-idee-\(i)")
            }
        }
        if b.betrachtet.count == 2 {
            Text(fall.fragen).font(.headline)
            if !b.neuerFall {
                Button("Was ändert sich jetzt?") { eintragen(.wechseln, b) }
                    .buttonStyle(.borderedProminent).accessibilityIdentifier("rat-wechsel")
            }
        }
    }

    @ViewBuilder private func selbst(_ b: Ratsbuch.Blatt) -> some View {
        Text(fall.änderung).font(.title3.bold()).accessibilityFocused($fokus, equals: .wechsel)
            .id(Ziel.wechsel).accessibilityIdentifier("rat-neu")
        if b.beispiel || b.fertig {
            Text("Eine mögliche Lösung").font(.headline)
            Text(fall.beispiel).accessibilityFocused($fokus, equals: .beispiel)
                .id(Ziel.beispiel).accessibilityIdentifier("rat-beispiel")
        } else {
            Button("Ein Beispiel ansehen") { eintragen(.beispiel, b) }.accessibilityIdentifier("rat-hilfebeispiel")
        }
        if let a = b.angabe {
            Text("Deine Angabe · " + a.text).accessibilityFocused($fokus, equals: .ende).id(Ziel.ende)
            if !flüchtig { Ratstermin(buch: buch, blatt: b) }
            start
        } else {
            Text("Sag oder zeichne deine Lösung. Wie ging es dir dabei? Deine Erklärung wird nicht geprüft.")
            ForEach(Ratsbuch.Angabe.allCases, id: \.rawValue) { a in
                Button(a.text) { eintragen(.abschliessen(a), b) }.accessibilityIdentifier("rat-" + a.rawValue)
            }
        }
    }

    private func eintragen(_ zug: Ratsbuch.Zug, _ b: Ratsbuch.Blatt) {
        guard bereit, blatt == b else { return }
        stoppen()
        if case .abschliessen = zug { zurückschauen = true }
        senden(.klassenratV1(b.id, zug))
    }

    private func sprechen(_ b: Ratsbuch.Blatt) {
        guard phase == .active, let stimme, let text = fall.lesetext(b) else { return }
        tonfehler = false
        ton.sprich(text, stimmenID: stimme) { tonfehler = true }
    }

    private func stoppen() {
        wunsch = nil
        ton.stoppe()
    }
}
