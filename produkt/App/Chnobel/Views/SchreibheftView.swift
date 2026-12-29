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

@MainActor
private struct SchreibheftView: View {
    private enum Wunsch: String, Identifiable {
        case schliessen = "Ungesicherte Änderungen verwerfen?"
        case ersetzen = "Das bisherige Blatt im Schreibheft ersetzen?"
        case laden = "Deinen offenen Text durch das gesicherte Blatt ersetzen?"
        case löschen = "Das gesicherte Blatt löschen?"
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
    @Environment(\.scenePhase) private var phase
    @Environment(\.dismiss) private var schliessen
    @FocusState private var fokus: Int?

    init(rahmen: Schreibrahmen, code: String, text: String) {
        self.rahmen = rahmen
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
                        FassungenView(blatt: text, kennung: "schreibheft") { fokus = nil }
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
            .scrollDismissesKeyboard(.interactively)
            .navigationTitle("Schreibheft")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Schliessen") {
                        fokus = nil
                        if geändert { wunsch = .schliessen } else { schliessen() }
                    }.accessibilityIdentifier("schreibheft-schliessen")
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Sichern") {
                        fokus = nil
                        if vorhanden { wunsch = .ersetzen } else { schreiben(false) }
                    }.disabled(stand == nil || stand?.beschädigt == true || leer || text.hinweis != nil)
                        .accessibilityIdentifier("schreibheft-sichern")
                }
            }
            .safeAreaInset(edge: .bottom) {
                if !hinweis.isEmpty { Text(hinweis).padding().background(.regularMaterial).accessibilityIdentifier("schreibheft-status") }
            }
            .alert(item: $wunsch, content: dialog)
        }
        .onChange(of: text) { if stand != nil && geändert { hinweis = "" } }
        .task { await prüfen() }
        .disabled(arbeitet || phase != .active)
        .onChange(of: phase) {
            if phase != .active {
                fokus = nil
                wunsch = nil
            }
        }
        .interactiveDismissDisabled(arbeitet || geändert)
        .writingToolsBehavior(.disabled)
        .privacySensitive()
        .accessibilityHidden(phase != .active)
        .overlay { if phase != .active { Color(uiColor: .systemBackground).ignoresSafeArea() } }
    }

    private func bezeichnung(_ blatt: Hausblatt) -> String {
        let titel = Lernstation.finden(blatt.auftrag)?.titel ?? "Freies Schreiben"
        return "\(blatt.kanton.rawValue) · \(blatt.klasse). Klasse · " + titel
    }

    private func feld(_ titel: String, _ wert: Binding<String>, _ id: Int) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(titel).font(.headline)
            TextEditor(text: Binding(get: { wert.wrappedValue }, set: { neu in
                guard phase == .active, !arbeitet, wunsch == nil else { return }
                wert.wrappedValue = neu
            }))
                .focused($fokus, equals: id).frame(minHeight: 125).padding(6)
                .autocorrectionDisabled().textInputAutocapitalization(.never)
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(.secondary))
                .accessibilityLabel(titel)
                .accessibilityIdentifier("schreibheft-text-\(id)")
            Text("\(wert.wrappedValue.count) von 600 Zeichen").font(.footnote)
        }
    }

    private func dialog(_ a: Wunsch) -> Alert {
        let taste: Alert.Button
        switch a {
        case .schliessen: taste = .destructive(Text("Verwerfen")) { schliessen() }
        case .ersetzen: taste = .destructive(Text("Ersetzen")) { schreiben(false) }
        case .laden: taste = .destructive(Text("Öffnen")) { if let b = stand?.blatt { laden(b) } }
        case .löschen: taste = .destructive(Text("Löschen")) { schreiben(true) }
        }
        return Alert(title: Text(a.rawValue), primaryButton: taste, secondaryButton: .cancel(Text("Abbrechen")))
    }

    private func laden(_ b: Hausblatt) {
        var kopie = b
        if let s = Lernstation.finden(b.auftrag), s.klasse == b.klasse, s.fach == .deutsch {
            kopie.auftrag = s.code
        } else { kopie.auftrag = "Schreibheft" }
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
    let tastaturSchliessen: () -> Void
    @State private var offen = false
    @State private var index = 0
    @State private var beispiel = false
    @Environment(\.scenePhase) private var phase
    @AccessibilityFocusState private var hier: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Button {
                guard phase == .active else { return }
                tastaturSchliessen()
                index = 0
                beispiel = false
                offen.toggle()
            } label: {
                Label(offen ? "Vergleich schliessen" : "Änderungen ansehen",
                      systemImage: offen ? "chevron.up" : "text.magnifyingglass")
                    .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
            }.accessibilityIdentifier(kennung + "-aenderungen")
            if offen, phase == .active, let v = blatt.änderungen {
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
        .onChange(of: phase) { if phase != .active { zuklappen() } }
        .onDisappear { zuklappen() }
    }

    private func zuklappen() {
        offen = false
        beispiel = false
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

    private func wechseln(_ i: Int) {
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
