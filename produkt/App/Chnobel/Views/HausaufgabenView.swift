import SwiftUI
import PencilKit
import CryptoKit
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
    @State private var generation = UUID()
    @State private var zeichnung: PKDrawing?
    @State private var themen: [Lernlektion]?
    @State private var sucht = false
    @State private var suche = UUID()
    @State private var bildDefekt = false
    @FocusState private var schreibt: String?
    @Environment(\.dismiss) private var schliessen
    @Environment(\.scenePhase) private var phase
    @Environment(\.handschriftAktiv) private var handschrift

    init(kanton: Reisekanton, klasse: Int, profil: Bildprofil) {
        let start = Hausblatt(kanton: kanton, klasse: klasse)
        self.profil = profil
        leer = start
        _blatt = State(initialValue: start)
        _ursprung = State(initialValue: start)
    }

    private var geändert: Bool {
        ursprung != blatt && (!ursprung.leer || !blatt.leer)
    }
    private var gespeichert: Bool { stand?.blatt != nil || stand?.beschädigt == true }
    private var klasse: String { "\(blatt.kanton.rawValue) · \(blatt.klasse). Klasse" }

    var body: some View {
        NavigationStack {
            List {
                werkzeuge
                ablage
                auftrag
                ziel
                themenwahl
                entwürfe
                sichern
            }
            .scrollDismissesKeyboard(.interactively)
            .navigationTitle("Hausaufgaben")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Schliessen") {
                        schreibt = nil
                        if geändert { aktion = .schliessen } else { schliessen() }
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
        .disabled(beschäftigt)
        .writingToolsBehavior(.disabled)
        .privacySensitive()
        .interactiveDismissDisabled(geändert || beschäftigt)
        .task { if ort == nil { laden() } }
        .onChange(of: phase) { if phase != .active { schreibt = nil } }
        .onChange(of: blatt) { alt, neu in
            if alt.auftrag != neu.auftrag || alt.hinweis != neu.hinweis { sucheLöschen() }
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
        } header: {
            Text("Direkt üben")
        } footer: {
            Text("Diese Übungen bleiben nur geöffnet, bis du zurückgehst. Nur dein eigenes Blatt unten kannst du speichern.")
        }
    }

    private var ablage: some View {
        Section {
            if beschäftigt { ProgressView("Blatt prüfen …") }
            if let alt = stand?.blatt, !bildDefekt {
                Button("Gespeichertes Blatt öffnen · \(alt.kanton.rawValue) · \(alt.klasse). Klasse") {
                    if geändert { aktion = .öffnen } else { laden(öffnen: true) }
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
            if !blatt.leer || blatt != leer {
                Button("Leeres Blatt beginnen") { if geändert { aktion = .neu } else { wechseln(auf: leer) } }
                    .accessibilityIdentifier("haus-neu")
            }
            Text("Schreibe nur deine Aufgabe und deine Ideen auf. Lass Namen, private Angaben und Geheimnisse weg, auch beim Zeichnen.")
        } header: {
            Text("Mein Blatt · \(profil.name) · \(klasse)")
        } footer: {
            Text("Ein Blatt pro Bildprofil, nur auf diesem Gerät. Wer das Profil öffnet, kann dein gespeichertes Blatt lesen. Es erscheint in keinem Bericht.")
        }
    }

    private var auftrag: some View {
        Section("1 · Was sollst du tun?") {
            feld("Zum Beispiel «Vergleiche die beiden Strecken»", $blatt.auftrag, "haus-auftrag", 160)
            if let hinweis = blatt.hinweis, hinweis != .leer {
                Text(hinweis.text).accessibilityIdentifier("haus-schutz")
            }
            if blatt.auftrag.utf8.count <= 640, Zahlenhilfe(blatt.auftrag) != nil {
                NavigationLink("Diese Rechnung Schritt für Schritt lösen") {
                    ZahlenhilfeView(start: blatt.auftrag)
                }.accessibilityIdentifier("haus-direkt")
            } else if blatt.auftrag.utf8.count <= 640, let bruch = try? Bruchwerkstatt(blatt.auftrag) {
                NavigationLink("Diese Bruchrechnung öffnen") { BruchwerkstattView(start: bruch) }
            }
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
                Auftragsschritte(plan: wort.plan)
                NavigationLink {
                    AuftragsprobeView(wort).id(wort)
                } label: {
                    Label("An zwei Beispielen üben", systemImage: "list.bullet.clipboard")
                }.accessibilityIdentifier("haus-probe")
                Text(wort.plan.kontrolle)
            }
        }
    }

    private var themenwahl: some View {
        Section("2 · Wo brauchst du Hilfe?") {
            if sucht { ProgressView("Suche im Lernmaterial …") }
            if !blatt.auftrag.isEmpty && blatt.hinweis == nil {
                Button("Thema zum Auftrag suchen") { suchen() }
                    .disabled(sucht).accessibilityIdentifier("haus-finden")
                if let themen {
                    if themen.isEmpty {
                        Text("Ich finde dazu kein sicheres Thema aus deiner Klasse. Wähle es selbst oder frag jemanden, der die Aufgabe kennt.")
                    } else {
                        Text("Prüfe selbst, welche Lernseite passt.")
                        ForEach(themen) { l in
                            Button(l.fach.titel + " · " + l.titel) { blatt.thema = l.id }
                        }
                    }
                }
            }
            NavigationLink {
                Hausthemen(blatt: $blatt)
            } label: {
                Label("Alle Fächer · " + klasse, systemImage: "books.vertical")
            }.accessibilityIdentifier("haus-themen")
            if let l = blatt.lektion {
                Text(l.fach.titel + " · " + l.titel).font(.headline)
                Hausbeispiel(lektion: l, kanton: blatt.kanton).id(l.id)
                Button("Thema abwählen") { blatt.thema = nil }
            } else if blatt.thema != nil {
                Button("Altes Thema entfernen") { blatt.thema = nil }
            }
        }
    }

    private func feld(_ titel: String, _ text: Binding<String>, _ id: String, _ grenze: Int) -> some View {
        TextField(titel, text: text, axis: .vertical)
            .lineLimit(1...8).textFieldStyle(.roundedBorder)
            .focused($schreibt, equals: id).autocorrectionDisabled()
            .textInputAutocapitalization(.never)
            .accessibilityLabel(Text(titel)).accessibilityIdentifier(id)
            .accessibilityHint(Text("Bis \(grenze) Zeichen."))
    }

    private var entwürfe: some View {
        Section {
            feld("Mein erster Weg", $blatt.weg, "haus-weg", 600)
            if handschrift {
                DisclosureGroup("Meine Skizze") {
                    Text("Zeichne hier mit dem Finger oder Stift. Du kannst deine Idee auch in Worten erklären.")
                    let id = generation
                    Ziffernfeld(original: zeichnung) { bild in
                        guard id == generation, phase == .active, !beschäftigt else { return }
                        zeichnung = bild
                        blatt.skizze = bild.strokes.isEmpty ? nil : bild.dataRepresentation()
                    }.id(id).frame(width: 240, height: 220)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                        .accessibilityLabel("Platz für deine eigene Skizze")
                    if blatt.skizze != nil {
                        Button("Skizze entfernen", role: .destructive) { aktion = .skizze }
                    }
                }.accessibilityIdentifier("haus-zeichnen")
            } else if blatt.skizze != nil {
                Text("Deine gespeicherte Skizze bleibt erhalten. Handschrift ist gerade ausgeschaltet.")
            }
            if let wort = blatt.schlüssel { Text(wort.plan.kontrolle).font(.headline) }
            feld("Mein zweiter Weg", $blatt.fassung, "haus-fassung", 600)
            if let vergleich = blatt.vergleich {
                Text(vergleich).accessibilityIdentifier("haus-vergleich")
            }
            Text("Zeige, wie du auf die Lösung gekommen bist. Was ist jetzt klarer? Was möchtest du deiner Lehrperson zeigen?")
        } header: {
            Text("3 · Ausprobieren und überarbeiten")
        } footer: {
            Text("Chnobel vergleicht die Wörter. Ob dein Weg oder deine Zeichnung fachlich passt, prüfst du mit jemandem zusammen.")
        }
    }

    private func speicherknopf(_ id: String) -> some View {
        Button("Speichern") {
            schreibt = nil
            if gespeichert { aktion = .ersetzen } else { schreiben(löschen: false) }
        }
        .disabled(stand == nil || stand?.beschädigt == true || bildDefekt || blatt.hinweis != nil || !geändert)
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

    private func entscheidung(_ wahl: Aktion) -> Alert {
        let text: String
        let taste: String
        switch wahl {
        case .ersetzen:
            taste = "Ersetzen"
            text = "Nur das neue Blatt bleibt auf dem Gerät. Wer dein Bildprofil nutzt, kann es öffnen."
        case .löschen:
            taste = "Blatt löschen"
            text = "Die gespeicherte Fassung wird entfernt. Ungespeicherte Änderungen bleiben hier offen."
        case .skizze:
            taste = "Skizze leeren"
            text = "Auf dem Gerät bleibt die alte Fassung bis zum Speichern oder Löschen erhalten."
        case .öffnen, .neu, .schliessen:
            taste = "Änderungen verwerfen"
            text = "Ungespeicherte Änderungen gehen verloren. Ein gespeichertes Blatt bleibt auf dem Gerät."
        }
        return Alert(title: Text(wahl.rawValue), message: Text(text), primaryButton: .destructive(Text(taste)) {
            guard phase == .active, !beschäftigt else { return }
            switch wahl {
            case .ersetzen: schreiben(löschen: false)
            case .löschen: schreiben(löschen: true)
            case .skizze: generation = UUID(); zeichnung = nil; blatt.skizze = nil
            case .schliessen: schliessen()
            case .öffnen: laden(öffnen: true)
            case .neu: wechseln(auf: leer)
            }
        }, secondaryButton: .cancel(Text("Abbrechen")))
    }

    private func wechseln(auf neu: Hausblatt) {
        var bild: PKDrawing?
        if let daten = neu.skizze {
            do { bild = try PKDrawing(data: daten) }
            catch {
                meldung = "Diese Skizze lässt sich nicht öffnen. Das gespeicherte Blatt bleibt erhalten."
                return
            }
        }
        sucheLöschen()
        generation = UUID()
        zeichnung = bild
        blatt = neu
        ursprung = neu
        meldung = ""
    }

    private func suchen() {
        schreibt = nil
        let id = UUID()
        suche = id
        themen = nil
        sucht = true
        let anfrage = blatt
        Task {
            let kandidaten = await Task.detached(priority: .userInitiated) {
                anfrage.themenvorschläge(in: Lernsuche(kanton: anfrage.kanton, stufe: anfrage.klasse))
            }.value
            guard id == suche else { return }
            themen = kandidaten
            sucht = false
        }
    }

    private func sucheLöschen() {
        suche = UUID()
        sucht = false
        themen = nil
    }

    private func laden(öffnen: Bool = false) {
        guard !beschäftigt else { return }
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
        let neu = blatt
        beschäftigt = true
        Task {
            defer { beschäftigt = false }
            do {
                stand = try await Reiseablage.gemeinsam.hausblatt(ort, ersetzen: löschen ? nil : neu, nach: vorher)
                if löschen {
                    bildDefekt = false
                    if !geändert { wechseln(auf: leer) }
                    else { ursprung = leer }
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
                            Label(l.titel, systemImage: blatt.thema == l.id ? "checkmark.circle.fill" : fach.symbol)
                                .frame(minHeight: 44)
                        }.accessibilityIdentifier("haus-thema-" + l.id)
                    }
                } header: { Text(fach.titel) }
            }
        }.navigationTitle("Thema wählen")
    }
}

@MainActor
private struct Hausbeispiel: View {
    let lektion: Lernlektion
    let kanton: Reisekanton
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
                if let vorher = start.rückblick {
                    NavigationLink("Noch einmal zurück · " + vorher.titel) { LernlektionView(lektion: vorher) }
                }
            }
        }
        DisclosureGroup("Wo fange ich an?") {
            Text(l.wissen)
            DisclosureGroup("Zeig mir ein Beispiel") { Text(l.beispiel) }
        }
        DisclosureGroup("Ich brauche einen Tipp zum Üben") {
            Text(l.versuchen).font(.headline)
            if stufe >= 1 { Text(l.tipp) }
            if stufe >= 2 { Text(l.schritt) }
            if stufe >= 3 { Text(l.lösung) }
            if stufe < 3 {
                Button(["Kleine Hilfe", "Ein Schritt", "Beispiel auflösen"][min(stufe, 2)]) {
                    stufe = min(stufe + 1, 3)
                }
            }
        }
        DisclosureGroup("Kann ich es schon allein?") {
            Text(l.anwenden).font(.headline)
            if vergleich { Text(l.vergleich) }
            else { Button("Meinen Versuch vergleichen") { vergleich = true } }
        }
        NavigationLink("Zur Lernseite mit Übungen") { LernlektionView(lektion: l) }
            .accessibilityIdentifier("haus-lernseite")
    }
}
