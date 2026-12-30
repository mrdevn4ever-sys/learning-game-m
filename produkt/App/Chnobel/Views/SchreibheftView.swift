import SwiftUI
import TaskEngine
import CryptoKit

struct Schreibrahmen: Sendable {
    let kanton: Reisekanton
    let klasse: Int
    let profil: Bildprofil
}

private struct Schreibschlüssel: EnvironmentKey {
    static let defaultValue: Schreibrahmen? = nil
}

extension EnvironmentValues {
    var schreibrahmen: Schreibrahmen? {
        get { self[Schreibschlüssel.self] }
        set { self[Schreibschlüssel.self] = newValue }
    }
}

struct Schreibknopf: View {
    var code: String = "Schreibheft"
    var text: String = ""
    var titel: String = "Schreibheft öffnen"
    @Environment(\.schreibrahmen) private var rahmen
    @State private var offen = false

    var body: some View {
        if let rahmen {
            Button { offen = true } label: {
                Label(titel, systemImage: "square.and.pencil").frame(minHeight: 44)
            }.accessibilityIdentifier("schreibheft-oeffnen")
            .sheet(isPresented: $offen) {
                SchreibheftView(rahmen: rahmen, code: code, text: text)
            }
        }
    }
}

/// Die Speicherprüfung läuft unabhängig von der Entscheidung über die Pause.
/// Die Eingabefelder darunter sind bis zur Entscheidung gesperrt.
@MainActor
struct Pausenblatt: ViewModifier {
    private struct Meldung: Equatable {
        let id: UUID
        let blatt: Hausblatt
        let ursprung: Hausblatt
    }
    private enum Wahl {
        case öffnen, verwerfen, schliessen

        var titel: String {
            switch self {
            case .öffnen: "Offenen Text ersetzen?"
            case .verwerfen: "Unterbrochenen Entwurf verwerfen?"
            case .schliessen: "Zurück zu deinem Text?"
            }
        }

        var taste: String {
            switch self {
            case .öffnen: "Text ersetzen"
            case .verwerfen: "Entwurf verwerfen"
            case .schliessen: "Zurück"
            }
        }

        var erklärung: String {
            switch self {
            case .öffnen: "Der mitgebrachte Text auf diesem Blatt wird ersetzt. Das gespeicherte Blatt bleibt erhalten."
            case .verwerfen: "Du entfernst nur den Entwurf aus der Pause. Dein offenes Blatt und die gespeicherte Fassung bleiben erhalten."
            case .schliessen: "Dein Text bleibt auf der vorherigen Seite. Der Entwurf aus der Pause bleibt in dieser App zur Auswahl."
            }
        }
    }
    private struct Rückfrage {
        let id: UUID
        let wahl: Wahl
    }
    let profil: Bildprofil
    let fach: Hausablage.Fach
    @Binding var blatt: Hausblatt
    @Binding var ursprung: Hausblatt
    @Binding var sitzung: UUID?
    let stand: Hausablage.Stand?
    let arbeitet: Bool
    let geändert: Bool
    var wiederherstellbar = false
    let erneut: () -> Void
    let vorbereiten: (Hausblatt) -> Bool
    @Environment(\.zeitpause) private var pause
    @Environment(\.scenePhase) private var phase
    @Environment(\.dismiss) private var schliessen
    @State private var rückfrage: Rückfrage?
    @State private var fehler = false

    private var angebot: Zeitpause.Entwurf? {
        pause?.wrappedValue.angebot(profil: profil, fach: fach)
    }
    private var kennung: String {
        fach == .deutsch ? "schreibheft-pause-" : "haus-pause-"
    }

    static func abmelden(_ sitzung: Binding<UUID?>, aus pause: Binding<Zeitpause>?,
                         profil: Bildprofil, fach: Hausablage.Fach) {
        guard let id = sitzung.wrappedValue else { return }
        sitzung.wrappedValue = nil
        guard let pause else { return }
        pause.wrappedValue.vormerken(profil: profil, fach: fach, id: id, blatt: nil, ursprung: nil)
    }

    func body(content: Content) -> some View {
        let offen = angebot
        let meldung = sitzung.map { Meldung(id: $0, blatt: blatt, ursprung: ursprung) }
        return ZStack {
            content
                .disabled(offen != nil)
                .allowsHitTesting(offen == nil)
                .accessibilityHidden(offen != nil)
                .opacity(offen == nil ? 1 : 0)
            if let offen { auswahl(offen) }
        }
        .onAppear { if sitzung == nil { sitzung = UUID() } }
        .onChange(of: meldung, initial: true) {
            guard let pause, let meldung, meldung.id == sitzung, angebot == nil else { return }
            pause.wrappedValue.vormerken(profil: profil, fach: fach, id: meldung.id,
                                        blatt: meldung.blatt, ursprung: meldung.ursprung)
        }
        .onDisappear { Self.abmelden($sitzung, aus: pause, profil: profil, fach: fach) }
        .onChange(of: phase) { if phase != .active { rückfrage = nil } }
        .interactiveDismissDisabled(offen != nil || geändert || wiederherstellbar || arbeitet)
    }

    private func auswahl(_ entwurf: Zeitpause.Entwurf) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                Text("Dein Blatt vor der Pause")
                    .font(.title.bold()).accessibilityAddTraits(.isHeader)
                Text("\(profil.name) · \(entwurf.blatt.kanton.rawValue) · \(entwurf.blatt.klasse). Klasse")
                    .font(.headline)
                if arbeitet {
                    ProgressView("Speicherstand prüfen …")
                } else if stand == nil {
                    Text("Der Speicher ist gerade nicht erreichbar. Dein Entwurf bleibt zur Auswahl.")
                    Button("Speicherstand neu prüfen", action: erneut)
                        .accessibilityIdentifier(kennung + "erneut")
                } else if stand?.blatt == entwurf.blatt {
                    Text("Dieses Blatt ist schon auf dem Gerät gesichert.")
                } else {
                    Text("Der Entwurf ist nur in der laufenden App verfügbar. Ein gespeichertes Blatt bleibt beim Öffnen erhalten.")
                }
                if fehler {
                    Text("Die Skizze lässt sich gerade nicht öffnen. Du kannst es erneut versuchen.")
                        .accessibilityIdentifier(kennung + "fehler")
                }
                Button("Unterbrochenen Entwurf öffnen") {
                    guard phase == .active, !arbeitet, stand != nil else { return }
                    let wahl = Rückfrage(id: entwurf.id, wahl: .öffnen)
                    if wiederherstellbar || (geändert && blatt != entwurf.blatt) { rückfrage = wahl }
                    else { entscheiden(wahl) }
                }
                .buttonStyle(.borderedProminent)
                .disabled(stand == nil)
                .accessibilityIdentifier(kennung + "oeffnen")
                Button("Verwerfen", role: .destructive) {
                    guard phase == .active, !arbeitet else { return }
                    rückfrage = Rückfrage(id: entwurf.id, wahl: .verwerfen)
                }
                .accessibilityIdentifier(kennung + "verwerfen")
                Button("Schliessen") {
                    guard phase == .active, !arbeitet else { return }
                    let wahl = Rückfrage(id: entwurf.id, wahl: .schliessen)
                    if geändert || wiederherstellbar { rückfrage = wahl }
                    else { entscheiden(wahl) }
                }.accessibilityIdentifier(kennung + "schliessen")
            }
            .buttonStyle(.bordered).controlSize(.large)
            .frame(maxWidth: 580, alignment: .leading)
            .padding(24)
        }
        .alert(rückfrage?.wahl.titel ?? "",
               isPresented: Binding(get: { rückfrage != nil }, set: { if !$0 { rückfrage = nil } }),
               presenting: rückfrage) { wahl in
            Button("Abbrechen", role: .cancel) { rückfrage = nil }
                .accessibilityIdentifier(kennung + "abbrechen")
            Button(wahl.wahl.taste, role: wahl.wahl == .schliessen ? nil : .destructive) {
                entscheiden(wahl)
            }.accessibilityIdentifier(kennung + "bestaetigen")
        } message: { wahl in
            if wiederherstellbar && wahl.wahl != .verwerfen {
                Text("Die zurückgenommenen Striche auf dem offenen Blatt gehen verloren. Mit «Abbrechen» kannst du zurück.")
            } else {
                Text(wahl.wahl.erklärung)
            }
        }
    }

    private func entscheiden(_ frage: Rückfrage) {
        guard phase == .active, !arbeitet, let pause, let entwurf = angebot, entwurf.id == frage.id else { return }
        if frage.wahl == .schliessen {
            Self.abmelden($sitzung, aus: pause, profil: profil, fach: fach)
            schliessen()
            return
        }
        if frage.wahl == .öffnen {
            guard stand != nil else { return }
            guard vorbereiten(entwurf.blatt) else { fehler = true; return }
        }
        let neu = frage.wahl == .öffnen ? entwurf.blatt : blatt
        let alt = frage.wahl == .öffnen ? entwurf.ursprung : ursprung
        let basis = stand?.blatt == neu ? neu : alt
        let id = UUID()
        // Auch ein sofortiges Ende der Lernzeit sieht schon die neue Sitzung.
        var p = pause.wrappedValue
        guard p.angebot(profil: profil, fach: fach)?.id == frage.id else { return }
        p.entfernen(profil: profil, fach: fach, id: frage.id)
        p.vormerken(profil: profil, fach: fach, id: id, blatt: neu, ursprung: basis)
        pause.wrappedValue = p
        sitzung = id
        fehler = false
        blatt = neu
        ursprung = basis
    }
}

@MainActor
struct SchreibheftView: View {
    private enum Wunsch: String, Identifiable {
        case schliessen = "Ungesicherte Änderungen verwerfen?"
        case ersetzen = "Das bisherige Blatt im Schreibheft ersetzen?"
        case laden = "Deinen offenen Text durch das gesicherte Blatt ersetzen?"
        case löschen = "Das gesicherte Blatt löschen?"
        case erste = "Den Text im Tagesziel durch die erste Fassung ersetzen?"
        case neue = "Den Text im Tagesziel durch die neue Fassung ersetzen?"
        var id: String { rawValue }
    }
    let rahmen: Schreibrahmen
    @State private var text: Hausblatt
    @State private var alt: Hausblatt
    @State private var ziel: Hausablage?
    @State private var stand: Hausablage.Stand?
    @State private var hinweis = ""
    @State private var wunsch: Wunsch?
    @State private var arbeitet = false
    @State private var plan = false
    @State private var blattID = UUID()
    @State private var sitzung: UUID? = UUID()
    @Environment(\.zeitpause) private var pause
    @Environment(\.scenePhase) private var phase
    @Environment(\.dismiss) private var schliessen
    @FocusState private var fokus: Int?

    private let tagesziel: ((String) -> Bool)?
    private let mitText: Bool

    init(rahmen: Schreibrahmen, code: String, text: String, tagesziel: ((String) -> Bool)? = nil) {
        self.rahmen = rahmen
        self.tagesziel = tagesziel
        mitText = !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        var leer = Hausblatt(kanton: rahmen.kanton, klasse: rahmen.klasse)
        leer.auftrag = code
        _alt = State(initialValue: leer)
        leer.weg = text
        _text = State(initialValue: leer)
    }

    private var geändert: Bool { alt != text }
    private var vorhanden: Bool { stand?.blatt != nil || stand?.beschädigt == true }
    private var leer: Bool {
        [text.weg, text.fassung].allSatisfy { $0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
    }

    var body: some View {
        NavigationStack {
            ScrollViewReader { liste in
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Entwerfen und überarbeiten").font(.title2.bold())
                        Text("Nur auf diesem Gerät. Ein Blatt für dein Bildprofil. Wer dieses Profil öffnet, kann den Text lesen. Lass persönliche Angaben weg. Die Texte kommen nicht in den Bericht.")
                        if stand == nil && !arbeitet {
                            Button("Speicherstand neu prüfen") { Task { await prüfen() } }
                                .accessibilityIdentifier("schreibheft-erneut")
                        }
                        if let gesichert = stand?.blatt {
                            Button("Gesichertes Blatt öffnen · " + bezeichnung(gesichert)) {
                                if geändert { wunsch = .laden } else { laden(gesichert) }
                            }.accessibilityIdentifier("schreibheft-laden")
                        } else if stand?.beschädigt == true {
                            Text("Das gespeicherte Blatt ist nicht lesbar. Es lässt sich nur löschen.")
                        }
                        Text(bezeichnung(text)).font(.headline)
                            .accessibilityIdentifier("schreibheft-klasse")
                        if let s = Lernstation.finden(text.auftrag) {
                            Text(s.auftrag)
                            if !s.hörtext, let impuls = s.impuls { Text(impuls).italic() }
                        }
                        if tagesziel != nil && !geändert && stand?.blatt == text {
                            kopierwahl
                        }
                        feld("Erste Fassung", $text.weg, 1)
                        if text.hinweis == nil && !text.weg.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && text.fassung.isEmpty {
                            Button("Eine Kopie überarbeiten") {
                                text.fassung = text.weg
                                fokus = 2
                            }.accessibilityIdentifier("schreibheft-kopie")
                        }
                        feld("Neue Fassung", $text.fassung, 2)
                        if let vergleich = text.vergleich {
                            Text(vergleich).accessibilityIdentifier("schreibheft-vergleich")
                            FassungenView(blatt: text, kennung: "schreibheft", liste: liste, blattID: blattID) {
                                fokus = nil
                            }.id(blattID)
                        }
                        if leer || text.hinweis == nil {
                            DisclosureGroup("Eine Meinung begründen", isExpanded: $plan) {
                                VStack(alignment: .leading, spacing: 12) {
                                    Text("Schreibe deine Meinung, deinen Grund und ein Beispiel auf je eine Zeile. Ich vergleiche nur die Zeilen. Du prüfst, ob die Gedanken zusammenpassen.")
                                    ForEach(Schreibplan.prüfen(text.fassung.isEmpty ? text.weg : text.fassung), id: \.self) { s in
                                        Text(s)
                                    }
                                }.padding(.vertical, 10)
                            }.accessibilityIdentifier("schreibheft-plan")
                        }
                        if !leer, let grund = text.hinweis { Text(grund.text) }
                        if geändert { Text("Änderungen noch nicht gesichert.").font(.callout.bold()) }
                        if vorhanden {
                            Button("Gesichertes Blatt löschen", role: .destructive) { wunsch = .löschen }
                                .accessibilityIdentifier("schreibheft-loeschen")
                        }
                    }
                    .buttonStyle(.bordered).controlSize(.large)
                    .frame(maxWidth: 680, alignment: .leading).padding(20)
                }
            }
            .scrollDismissesKeyboard(.interactively)
            .navigationTitle("Schreibheft")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Schliessen") {
                        fokus = nil
                        if geändert { wunsch = .schliessen } else { beenden() }
                    }.accessibilityIdentifier("schreibheft-schliessen")
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Sichern") {
                        fokus = nil
                        if vorhanden { wunsch = .ersetzen } else { schreiben(false) }
                    }.disabled(stand == nil || stand?.beschädigt == true || leer || text.hinweis != nil || !geändert || stand?.blatt == text)
                        .accessibilityIdentifier("schreibheft-sichern")
                }
            }
            .safeAreaInset(edge: .bottom) {
                if !hinweis.isEmpty { Text(hinweis).padding().background(.regularMaterial).accessibilityIdentifier("schreibheft-status") }
            }
            .alert(item: $wunsch, content: dialog)
        }
        .modifier(Pausenblatt(profil: rahmen.profil, fach: .deutsch, blatt: $text, ursprung: $alt, sitzung: $sitzung,
                             stand: stand, arbeitet: arbeitet, geändert: geändert, erneut: { Task { await prüfen() } },
                             vorbereiten: { _ in
                                 blattID = UUID()
                                 fokus = nil
                                 plan = false
                                 hinweis = ""
                                 return true
                             }))
        .onChange(of: text) { if stand != nil && geändert { hinweis = "" } }
        .task { await prüfen() }
        .disabled(arbeitet || phase != .active)
        .onChange(of: phase) {
            if phase != .active {
                fokus = nil
                wunsch = nil
            }
        }
        .writingToolsBehavior(.disabled)
        .privacySensitive()
        .accessibilityHidden(phase != .active)
        .overlay { if phase != .active { Color(uiColor: .systemBackground).ignoresSafeArea() } }
    }

    private func kopie(_ neu: Bool) -> String? {
        guard tagesziel != nil, !geändert, stand?.blatt == text else { return nil }
        return text.tageskopie(neueFassung: neu, ort: rahmen.kanton, stufe: rahmen.klasse)
    }

    @ViewBuilder private var kopierwahl: some View {
        if kopie(false) != nil || kopie(true) != nil {
            Text("Passt dieser Text zu deinem Tagesziel? Wähle selbst. Die Zeichnung dort bleibt erhalten.")
                .font(.callout)
            if kopie(false) != nil {
                Button("Erste Fassung ins Tagesziel kopieren") { wählen(false) }
                    .accessibilityIdentifier("schreibheft-tag-erste")
            }
            if kopie(true) != nil {
                Button("Neue Fassung ins Tagesziel kopieren") { wählen(true) }
                    .accessibilityIdentifier("schreibheft-tag-neue")
            }
        } else {
            Text("Für dein Tagesziel kannst du einen freien Text aus derselben Klasse und demselben Kanton verwenden.")
                .font(.callout).accessibilityIdentifier("schreibheft-tag-anderes")
        }
    }

    private func wählen(_ neu: Bool) {
        guard phase == .active, !arbeitet, kopie(neu) != nil else { return }
        if mitText { wunsch = neu ? .neue : .erste }
        else { übertragen(neu) }
    }

    private func übertragen(_ neu: Bool) {
        guard phase == .active, !arbeitet, let wert = kopie(neu) else { return }
        if tagesziel?(wert) == true { beenden() }
        else { hinweis = "Die Aufgabe ist nicht mehr offen. Dein Blatt bleibt gesichert." }
    }

    private func bezeichnung(_ blatt: Hausblatt) -> String {
        let titel = Lernstation.finden(blatt.auftrag)?.titel ?? "Freies Schreiben"
        return "\(blatt.kanton.rawValue) · \(blatt.klasse). Klasse · " + titel
    }

    private func feld(_ titel: String, _ wert: Binding<String>, _ id: Int) -> some View {
        let seite = blattID
        return VStack(alignment: .leading, spacing: 5) {
            Text(titel).font(.headline)
            TextEditor(text: Binding(get: { wert.wrappedValue }, set: { neu in
                guard seite == blattID, phase == .active, !arbeitet, wunsch == nil else { return }
                wert.wrappedValue = neu
            }))
                .id("\(seite)-\(id)")
                .focused($fokus, equals: id).frame(minHeight: 125).padding(6)
                .autocorrectionDisabled().textInputAutocapitalization(.never)
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(.secondary))
                .accessibilityLabel(titel)
                .accessibilityIdentifier("schreibheft-text-\(id)")
            Text("\(wert.wrappedValue.count) von 600 Zeichen").font(.footnote)
        }
    }

    private func beenden() {
        guard phase == .active, !arbeitet else { return }
        Pausenblatt.abmelden($sitzung, aus: pause, profil: rahmen.profil, fach: .deutsch)
        schliessen()
    }

    private func dialog(_ a: Wunsch) -> Alert {
        let taste: Alert.Button
        switch a {
        case .schliessen: taste = .destructive(Text("Verwerfen")) { beenden() }
        case .ersetzen: taste = .destructive(Text("Ersetzen")) { schreiben(false) }
        case .laden: taste = .destructive(Text("Öffnen")) { if let b = stand?.blatt { laden(b) } }
        case .löschen: taste = .destructive(Text("Löschen")) { schreiben(true) }
        case .erste, .neue: taste = .destructive(Text("Text ersetzen")) { übertragen(a == .neue) }
        }
        return Alert(title: Text(a.rawValue), primaryButton: taste, secondaryButton: .cancel(Text("Abbrechen")))
    }

    private func laden(_ b: Hausblatt) {
        var kopie = b
        if let s = Lernstation.finden(b.auftrag), s.klasse == b.klasse, s.fach == .deutsch {
            kopie.auftrag = s.code
        } else { kopie.auftrag = "Schreibheft" }
        blattID = UUID()
        plan = false
        text = kopie
        alt = kopie
        fokus = nil
        hinweis = ""
    }

    private func prüfen() async {
        arbeitet = true
        hinweis = ""
        defer { arbeitet = false }
        do {
            let ort = try Hausablage(basis: Profilverwaltung.basis(), profil: rahmen.profil, fach: .deutsch) {
                Data(SHA256.hash(data: $0)).base64EncodedString()
            }
            stand = try await Reiseablage.gemeinsam.hausblatt(ort)
            ziel = ort
        } catch {
            hinweis = "Der Speicher ist gerade nicht erreichbar. Dein Entwurf bleibt hier geöffnet."
        }
    }

    private func schreiben(_ löschen: Bool) {
        guard !arbeitet, let ziel, let stand, phase == .active else { return }
        guard löschen || (geändert && stand.blatt != text) else { return }
        arbeitet = true
        let neu = text
        Task {
            defer { arbeitet = false }
            do {
                self.stand = try await Reiseablage.gemeinsam.hausblatt(ziel, ersetzen: löschen ? nil : neu, nach: stand)
                if löschen {
                    var leer = Hausblatt(kanton: text.kanton, klasse: text.klasse)
                    leer.auftrag = text.auftrag
                    if !geändert { text = leer }
                    alt = leer
                    hinweis = "Gesichertes Blatt gelöscht."
                } else {
                    alt = neu
                    hinweis = "Beide Felder sind auf diesem Gerät gesichert."
                }
            } catch {
                self.stand = nil
                await prüfen()
                hinweis = "Änderung nicht bestätigt. Prüfe den Speicherstand. Dein Entwurf ist noch geöffnet."
            }
        }
    }
}

@MainActor
struct FassungenView: View {
    let blatt: Hausblatt
    let kennung: String
    let liste: ScrollViewProxy
    let blattID: UUID
    let tastaturSchliessen: () -> Void
    @State private var offen = false
    @State private var index = 0
    @State private var beispiel = false
    @State private var probe: Änderungsprobe?
    @AccessibilityFocusState private var übungsfokus: Übungsziel?
    @Environment(\.scenePhase) private var phase
    @AccessibilityFocusState private var hier: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Button {
                guard phase == .active else { return }
                tastaturSchliessen()
                if probe != nil {
                    zurückZurStelle()
                    return
                }
                index = 0
                beispiel = false
                probe = nil
                übungsfokus = nil
                offen.toggle()
            } label: {
                Label(probe != nil ? "Zurück zu meiner Stelle" : (offen ? "Vergleich schliessen" : "Änderungen ansehen"),
                      systemImage: probe != nil ? "arrow.uturn.backward" : (offen ? "chevron.up" : "text.magnifyingglass"))
                    .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
            }.accessibilityIdentifier(kennung + "-aenderungen")
            if offen, phase == .active, let probe {
                übung(probe)
                Zielton(text: probe.hörtext, fach: .deutsch, freigegeben: true,
                        kennung: kennung + "-probe-ton", bezeichnung: "Übung") {}
                Button("Zurück zu meiner Stelle") { zurückZurStelle() }
                    .accessibilityIdentifier(kennung + "-probe-zurueck")
            } else if offen, phase == .active, let v = blatt.änderungen {
                if v.stellen.indices.contains(index) {
                    stelle(v.stellen[index], gesamt: v.stellen.count)
                } else if v.stellen.isEmpty {
                    Text("Gleich geblieben. Welches Wort könntest du genauer machen?").font(.headline)
                }
                if let wort = blatt.schlüssel {
                    Text(wort.rawValue.capitalized).font(.headline)
                    Text(wort.überarbeiten).accessibilityIdentifier(kennung + "-auftragscheck")
                }
                Text("Du entscheidest, welche Fassung besser zu deinem Auftrag passt.").font(.callout)
            }
        }
        .buttonStyle(.bordered)
        .onChange(of: blatt) { zuklappen() }
        .onChange(of: probe?.jung) {
            guard offen, phase == .active else { return }
            liste.scrollTo(blattID, anchor: .top)
            if probe != nil { übungsfokus = .anfang } else { hier = true }
        }
        .onChange(of: phase) { if phase != .active { zuklappen() } }
        .onDisappear { zuklappen() }
    }

    private func zurückZurStelle() {
        guard phase == .active else { return }
        probe = nil
        übungsfokus = nil
    }

    private func zuklappen() {
        offen = false
        beispiel = false
        probe = nil
        übungsfokus = nil
        index = 0
    }

    @ViewBuilder private func stelle(_ s: Fassungsvergleich.Stelle, gesamt: Int) -> some View {
        Text("Stelle \(index + 1) von \(gesamt) · " + s.art.rawValue)
            .font(.headline).accessibilityAddTraits(.isHeader).accessibilityFocused($hier)
            .accessibilityIdentifier(kennung + "-stelle")
        ausschnitt("Vorher", s.altOrt, s.vorher, "vorher")
        ausschnitt("Jetzt", s.neuOrt, s.nachher, "jetzt")
        Text(s.art.frage).font(.headline).fixedSize(horizontal: false, vertical: true)
            .accessibilityIdentifier(kennung + "-rueckfrage")
        Button(beispiel ? "Beispiel ausblenden" : "An einem Beispiel verstehen") {
            beispiel.toggle()
        }.accessibilityIdentifier(kennung + "-beispiel")
        if beispiel {
            Text(s.art.beispiel).fixedSize(horizontal: false, vertical: true)
                .accessibilityIdentifier(kennung + "-muster")
        }
        Button {
            guard phase == .active else { return }
            tastaturSchliessen()
            probe = Änderungsprobe(art: s.art, klasse: blatt.klasse)
        } label: {
            Label("Selbst ausprobieren", systemImage: "rectangle.on.rectangle")
                .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
        }.accessibilityIdentifier(kennung + "-probe")
        let hilfe = s.hörtext + (beispiel ? " " + s.art.beispiel : "") + (blatt.schlüssel.map { " " + $0.überarbeiten } ?? "")
        Zielton(text: hilfe, fach: .deutsch, freigegeben: true, kennung: kennung + "-hinweis-ton") {}
            .id(index)
        if gesamt > 1 {
            Button("Vorige Stelle") { wechseln(index - 1) }
                .disabled(index == 0).accessibilityIdentifier(kennung + "-vorige")
            Button("Nächste Stelle") { wechseln(index + 1) }
                .disabled(index + 1 == gesamt).accessibilityIdentifier(kennung + "-naechste")
        }
    }

    private enum Übungsziel: Hashable { case anfang, antwort, tipp, bild }

    @ViewBuilder private func übung(_ p: Änderungsprobe) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Zwei Zeilen zum Üben").font(.headline)
                .accessibilityAddTraits(.isHeader).accessibilityFocused($übungsfokus, equals: .anfang)
                .accessibilityIdentifier(kennung + "-probe-titel")
            Text("Nur ein Beispiel. Deine Texte bleiben so, wie sie sind.").font(.callout)
            Text("Vorher").font(.subheadline.bold())
            Text(p.vorher).accessibilityIdentifier(kennung + "-probe-alt")
            Text("Jetzt").font(.subheadline.bold())
            Text(p.nachher).accessibilityIdentifier(kennung + "-probe-neu")
            if let hilfe = p.lesehilfe { Text(hilfe).font(.callout) }
            Text(p.frage).font(.headline).accessibilityIdentifier(kennung + "-probe-frage")
            if !p.fertig {
                ForEach(p.auswahl.indices, id: \.self) { i in
                    Button {
                        guard phase == .active, probe == p else { return }
                        probe?.wählen(i)
                        übungsfokus = .antwort
                    } label: {
                        Text(p.auswahl[i]).multilineTextAlignment(.leading)
                            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                    }.accessibilityIdentifier(kennung + "-probe-wahl-\(i)")
                }
            }
            if let text = p.meldung {
                Text(text).font(.headline)
                    .accessibilityFocused($übungsfokus, equals: .antwort)
                    .accessibilityIdentifier(kennung + "-probe-meldung")
            }
            if let tipp = p.tipp {
                Text(tipp).accessibilityFocused($übungsfokus, equals: .tipp)
                    .accessibilityIdentifier(kennung + "-probe-tipp")
            }
            if let bild = p.bild {
                Text(bild).accessibilityFocused($übungsfokus, equals: .bild)
                    .accessibilityIdentifier(kennung + "-probe-bild")
            }
            if let vergleich = p.vergleich, let weiter = p.weiter {
                Text(vergleich).accessibilityIdentifier(kennung + "-probe-grund")
                Text("Und bei dir?").font(.headline)
                Text(weiter).accessibilityIdentifier(kennung + "-probe-weiter")
                Button(p.jung ? "Kniffligeres Beispiel ausprobieren" : "Einfacheres Beispiel ausprobieren") {
                    guard phase == .active, probe == p, let neu = p.anderesBeispiel() else { return }
                    probe = neu
                }.accessibilityIdentifier(kennung + "-probe-wechsel")
            } else {
                if p.hilfen < 2 {
                    Button(p.hilfen == 0 ? "Ein Tipp" : "Anders ausprobieren") {
                        guard phase == .active, probe == p else { return }
                        probe?.helfen()
                        übungsfokus = p.hilfen == 0 ? .tipp : .bild
                    }.accessibilityIdentifier(kennung + "-probe-hilfe")
                }
                Button("Antwort und Grund zeigen") {
                    guard phase == .active, probe == p else { return }
                    probe?.zeigen()
                    übungsfokus = .antwort
                }.accessibilityIdentifier(kennung + "-probe-zeigen")
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(12)
        .background(Color.accentColor.opacity(0.08), in: RoundedRectangle(cornerRadius: 12))
    }

    private func wechseln(_ i: Int) {
        probe = nil
        übungsfokus = nil
        index = i
        beispiel = false
        hier = true
    }

    private func ausschnitt(_ titel: String, _ ort: String, _ wörter: [String], _ id: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(titel + " · " + ort).font(.subheadline.bold())
            if !wörter.isEmpty {
                Text(verbatim: wörter.joined(separator: " ")).fixedSize(horizontal: false, vertical: true)
                    .privacySensitive()
            }
        }.padding(12).frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.secondary.opacity(0.09), in: RoundedRectangle(cornerRadius: 12))
            .accessibilityElement(children: .combine)
            .accessibilityIdentifier(kennung + "-" + id)
    }
}
