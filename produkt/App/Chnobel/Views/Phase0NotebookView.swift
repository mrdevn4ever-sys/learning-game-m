import EvidenceKit
import SwiftUI
import TaskEngine

@MainActor
struct Phase0RootView: View {
    var profile: Reiseprofil = .fuchs
    var rechenreise: ((Rechenstart) -> Void)? = nil
    @State private var session:Phase0Session?
    @State private var failed=false
    @State private var diagnostic = ""
    @State private var legacy=false
    var body:some View {
        Group {
            if legacy { LegacyNotebookRootView() }
            else if let session { Phase0NotebookView(session: session, rechenreise: rechenreise) }
            else if failed {
                ContentUnavailableView {
                    Label("Heft nicht geladen",systemImage:"exclamationmark.triangle")
                } description: {
                    Text("Die gespeicherte Seite bleibt unverändert. Ohne gültigen geschützten Checkpoint wird sie nicht als leeres Heft ersetzt.")
                    #if DEBUG
                    if ProcessInfo.processInfo.arguments.contains("--uitest-store") {
                        Text(diagnostic).accessibilityIdentifier("phase0-load-error")
                    }
                    #endif
                } actions: { Button("Erneut laden",action:load) }
            } else { ProgressView("Heft öffnen …") }
        }
        .task { if session == nil && !failed { load() } }
        .safeAreaInset(edge:.bottom) {
            #if DEBUG
            if !legacy && profile == .fuchs && ProcessInfo.processInfo.arguments.contains("--phase0") {
                Button("Früheres Entwicklungsheft ausdrücklich öffnen") { legacy=true }.font(.footnote)
            }
            #endif
        }
    }
    private func load() {
        do {
            let original=try NotebookStore.applicationURL()
            // Der bestehende Heftpfad bleibt beim ersten Bildprofil erhalten.
            var directory = original.deletingLastPathComponent()
            if profile != .fuchs {
                directory.appendPathComponent(profile.rawValue, isDirectory: true)
            }
            let url = directory.appendingPathComponent("phase0.store")
            let store = try Phase0ArchiveStore.open(url: url, candidate: Phase0Session.candidate, profile: profile.rawValue)
            session=try Phase0Session(store:store); failed=false
        } catch {
            failed = true
            #if DEBUG
            // Nur die Fehlerklasse bzw. der Systemcode, nie Dateinamen oder Eingaben.
            switch error {
            case let Phase0ArchiveError.keychainRead(code): diagnostic = "Keychain read " + String(code)
            case let Phase0ArchiveError.keychainWrite(code): diagnostic = "Keychain write " + String(code)
            default: diagnostic = String(describing: type(of: error))
            }
            #endif
        }
    }
}

@MainActor
struct Phase0NotebookView:View {
    @Bindable var session:Phase0Session
    var rechenreise: ((Rechenstart) -> Void)? = nil
    @State private var confirmRestart = false
    @State private var schreibt = false
    @State private var eigeneZahl: String?
    @Environment(\.handschriftAktiv) private var handschrift
    @Environment(\.scenePhase) private var phase
    @AccessibilityFocusState private var wahlFokus: Bool
    @Environment(\.colorScheme) private var farben
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.horizontalSizeClass) private var width
    @ScaledMetric(relativeTo: .title) private var tokenSize: CGFloat = 48
    private var row: AnyLayout {
        width == .compact || typeSize >= .xxLarge
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 12))
            : AnyLayout(HStackLayout(alignment: .top, spacing: 12))
    }
    // Bei der Drehung bleiben alle zehn Tasten im Ansichtsbaum, auch
    // wenn die neue Scrollposition gerade eine Zeile verdeckt.
    private var ziffernblock: some View {
        let spalten = typeSize >= .xxLarge ? 2 : 5
        return VStack(spacing: 8) {
            ForEach(0..<(10 / spalten), id: \.self) { zeile in
                HStack(spacing: 8) {
                    ForEach(0..<spalten, id: \.self) { spalte in
                        let ziffer = zeile * spalten + spalte
                        Button {
                            session.digit(ziffer)
                            if !session.draft.isEmpty { eigeneZahl = nil }
                        } label: {
                            Text(String(ziffer))
                                .font(.title2.bold().monospacedDigit())
                                .frame(maxWidth: .infinity, minHeight: 44)
                                .contentShape(Rectangle())
                        }
                        .accessibilityIdentifier("phase0-digit-\(ziffer)")
                    }
                }
            }
        }
        .buttonStyle(.bordered)
        .controlSize(.regular)
        .disabled(!session.canEdit)
    }

    @ViewBuilder private var schreibprobe: some View {
        if session.canEdit {
            VStack(alignment: .leading, spacing: 10) {
                if let zahl = eigeneZahl {
                    Text("Das steht auf deinem Blatt. Willst du diese Zahl nehmen oder eine andere tippen?")
                    Button {
                        guard phase == .active, zahl == eigeneZahl else { return }
                        if session.chooseNumber(zahl) { eigeneZahl = nil }
                    } label: {
                        Label("Meine Zahl \(zahl) auswählen", systemImage: "checkmark.circle")
                            .frame(minHeight: 48)
                    }
                    .buttonStyle(.borderedProminent)
                    .accessibilityIdentifier("phase0-wahl")
                    .accessibilityFocused($wahlFokus)
                    Button("Zahl vom Blatt verwerfen") { eigeneZahl = nil }
                        .accessibilityIdentifier("phase0-verwerfen")
                } else {
                    Button {
                        guard phase == .active, session.draft.isEmpty, session.canEdit else { return }
                        schreibt = true
                    } label: {
                        Label("Zahl auf dem Blatt schreiben", systemImage: "pencil.line")
                            .frame(minHeight: 48)
                    }
                    .disabled(!session.draft.isEmpty)
                    .accessibilityIdentifier("phase0-schreiben")
                    if !session.draft.isEmpty {
                        Text("Übernimm oder lösche zuerst deine getippte Zahl.")
                    } else {
                        Text(handschrift
                            ? "Schreibe eine Ziffer pro Feld. Du prüfst jeden Vorschlag selbst."
                            : "Die Handschrifterkennung ist ausgeschaltet. Du kannst zeichnen und die Tasten benutzen.")
                    }
                }
            }
            .privacySensitive()
            .buttonStyle(.bordered)
            .fullScreenCover(isPresented: $schreibt, onDismiss: { wahlFokus = eigeneZahl != nil }) {
                Rechenblatt(frage: "Wie viel ist 8 + 7?", frageGesprochen: "Wie viel ist acht plus sieben?",
                             auswahlZeigen: { zahl in
                    guard phase == .active, session.canEdit, session.draft.isEmpty,
                          schreibt, eigeneZahl == nil else { return false }
                    eigeneZahl = zahl
                    return true
                })
            }
        }
    }

    private var lastAnswer: Int? {
        guard session.report.facts["answer.activity"].text == "wahr" else { return nil }
        return session.events.last { $0["type"].text == "answer.committed" }?["payload"]["value"].integer
    }
    private func canPlace(in zone: String) -> Bool {
        let positions = session.positions
        guard session.canEdit, let id = session.selected.first, let start = positions[id], start != zone else { return false }
        return session.selected.allSatisfy { positions[$0] == start }
    }
    private var zweiSiebener: Bool {
        let felder = session.positions.values
        return felder.filter { $0 == "left" }.count == 7 &&
            felder.filter { $0 == "right" }.count == 7 &&
            felder.filter { $0 == "spare" }.count == 1
    }

    /// Das Kurzblatt bleibt vollständig in seiner eigenen Ablage. Ausser
    /// der gewählten Aufgabe gelangt nichts in die Lernreise.
    private var anschluss: Rechenstart? {
        guard rechenreise != nil, !session.requiresNewContext, session.errorText == nil,
              !confirmRestart, !schreibt, eigeneZahl == nil, session.draft.isEmpty, session.selected.isEmpty else { return nil }
        if session.events.count == 1 && session.canEdit { return .legen }
        guard session.closed, session.report.facts["attempt.submitted"].text == "wahr",
              session.report.facts["observation.valid"].text == "wahr",
              session.report.facts["observation.complete"].text == "wahr" else { return nil }
        let belege = session.report.claims.map { $0["claimId"].text }
        if belege.contains("attempt.result.deviation") { return .legen }
        if belege.contains("attempt.result.correct") { return .wechseln }
        if lastAnswer == nil && (zweiSiebener || belege.contains("attempt.ten") || belege.contains("attempt.ten.guided")
            || session.activeMoves.contains(where: { $0["actor"].text == "app" })) { return .wechseln }
        return .legen
    }

    @ViewBuilder private var weitereAufgabe: some View {
        if let ziel = anschluss, let rechenreise {
            VStack(alignment: .leading, spacing: 10) {
                if session.closed {
                    if zweiSiebener {
                        Text("Zweimal sieben und ein Plättchen in der Ablage. Woher kommt das einzelne Plättchen?")
                    } else if ziel == .legen {
                        Text("Zeige die beiden Mengen noch einmal. Wie viele gehören zu jeder Gruppe?")
                    } else if session.activeMoves.isEmpty {
                        Text("Magst du bei der nächsten Rechnung zeigen, wie du zählst?")
                    } else {
                        Text("Probiere es mit anderen Zahlen. Du kannst deinen Weg wechseln.")
                    }
                }
                Button {
                    guard anschluss == ziel else { return }
                    rechenreise(ziel)
                } label: {
                    Label(ziel == .wechseln ? "Weiter zu 9 + 6" : "8 + 7 mit Kreisen und Vierecken",
                          systemImage: "square.on.circle")
                        .frame(minHeight: 48)
                }
                .buttonStyle(.borderedProminent)
                .accessibilityIdentifier("phase0-lernreise")
                Text("In der Lernreise für die 1. Klasse kannst du auch schreiben. Dieses Blatt bleibt hier. Ein offenes Spiel oder Rechenblatt geht vor.")
                    .font(.callout).fixedSize(horizontal: false, vertical: true)
            }
            .privacySensitive()
        }
    }

    private var testControls:Bool {
        #if DEBUG
        ProcessInfo.processInfo.arguments.contains("--phase0-test-controls")
        #else
        false
        #endif
    }
    var body:some View {
        let board = session.positions
        let material = Array(session.material.enumerated())
        let cellSize = max(48, tokenSize)
        ScrollView {
            VStack(alignment:.leading,spacing:18) {
                HStack(spacing: 12) {
                    Text("Wie viel ist 8 + 7?")
                        .font(.largeTitle.bold()).accessibilityAddTraits(.isHeader)
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                    if session.canEdit {
                        Heftbildtaste(weg: .rechnen, erlaubt: !confirmRestart)
                    }
                }
                Text("Wähle Plättchen aus einem Feld. Tippe dann auf den Knopf im Zielfeld. Du kannst auch direkt eine Zahl eingeben.")
                    .font(.title3)
                if session.requiresNewContext {
                    Text("Du siehst den letzten sicheren Stand. Wähle «Neuer Versuch», um weiterzumachen.").accessibilityIdentifier("phase0-uncertain-commit")
                }
                row {
                    ForEach(["left","right","spare"],id:\.self) { zone in
                        VStack {
                            let field = zone == "left" ? "A" : zone == "right" ? "B" : "Ablage"
                            let destination = zone == "spare" ? "In die Ablage legen" : "In Feld \(field) ablegen"
                            let count = board.values.filter { $0 == zone }.count
                            Text("\(field): \(count) Plättchen")
                                .font(.headline).accessibilityIdentifier("phase0-count-" + zone)
                            LazyVGrid(columns: [GridItem(.adaptive(minimum: cellSize), spacing: 8)], spacing: 8) {
                                ForEach(material, id: \.offset) { index, item in
                                    let id=item["itemId"].text
                                    if board[id] == zone {
                                        Button { session.select(id) } label: {
                                            Image(systemName:session.selected.contains(id) ? "checkmark.circle.fill":"circle.fill")
                                                .font(.title)
                                                .frame(minWidth: cellSize, minHeight: cellSize)
                                                .contentShape(Rectangle())
                                        }
                                        .accessibilityLabel("Plättchen \(index + 1), \(field)")
                                        .accessibilityAddTraits(session.selected.contains(id) ? .isSelected : [])
                                        .accessibilityIdentifier("phase0-item-\(index)")
                                        .disabled(!session.canEdit)
                                    }
                                }
                            }
                            Button { session.place(zone) } label: {
                                Label(destination, systemImage: "tray.and.arrow.down")
                                    .fixedSize(horizontal: false, vertical: true)
                                    .frame(maxWidth: .infinity, minHeight: 44)
                                    .contentShape(Rectangle())
                            }
                            .accessibilityIdentifier("phase0-place-" + zone).disabled(!canPlace(in: zone))
                        }
                        .padding(12).frame(maxWidth: .infinity)
                        .background(.background, in: RoundedRectangle(cornerRadius: 22))
                    }
                }
                row {
                    Button("Hinweis", systemImage: "lightbulb.fill") { session.help() }.accessibilityIdentifier("phase0-help")
                    Button("App zeigt vor", systemImage: "eye.fill") { session.demo() }.disabled(!session.canDemonstrate).accessibilityIdentifier("phase0-demo")
                    Button("Rückgängig", systemImage: "arrow.uturn.backward") { session.undo() }.disabled(session.activeMoves.isEmpty).accessibilityIdentifier("phase0-undo")
                }.buttonStyle(.bordered).disabled(!session.canEdit)
                if let text=session.visibleHelp { Text(text).accessibilityIdentifier("phase0-help-text").accessibilityLabel(text) }
                #if DEBUG
                if testControls && ProcessInfo.processInfo.arguments.contains("--phase0-hidden-hint-mutation") {
                    Text("Lege zwei Plättchen von B nach A, damit dort zehn liegen.")
                        .accessibilityIdentifier("phase0-unlogged-hint")
                }
                #endif
                if let lastAnswer {
                    Label("Übernommene Zahl: \(lastAnswer)", systemImage: "pencil")
                        .font(.headline).accessibilityIdentifier("phase0-saved-number")
                }
                Text("Antwort: \(session.draft.isEmpty ? "—":session.draft)")
                    .font(.title2).accessibilityIdentifier("phase0-draft")
                schreibprobe
                ziffernblock
                row {
                    Button("Eingabe leeren", systemImage: "delete.left") { session.clear(); eigeneZahl = nil }.accessibilityIdentifier("phase0-clear")
                    Button("Zahl übernehmen", systemImage: "square.and.arrow.down") { session.submit() }.disabled(session.draft.isEmpty).accessibilityIdentifier("phase0-submit")
                    Button("Versuch abgeben", systemImage: "flag.fill") { session.finish() }.disabled(eigeneZahl != nil || !session.draft.isEmpty || session.events.count == 1).accessibilityIdentifier("phase0-finish")
                    Button("Abbrechen", systemImage: "xmark.circle") { session.finish(aborted:true) }.accessibilityIdentifier("phase0-abort")
                }.buttonStyle(.borderedProminent)
                    .tint(Color(red: 0.025, green: 0.37, blue: 0.40))
                    .disabled(!session.canEdit)
                if session.canEdit && !session.draft.isEmpty {
                    Text("Wähle «Zahl übernehmen», bevor du abgibst.").font(.callout)
                }
                if let error=session.errorText { Text(error).foregroundStyle(.red).accessibilityIdentifier("phase0-error") }
                VStack(alignment:.leading) {
                    Text("Deine Rückmeldung").font(.title2.bold())
                    if session.report.claims.isEmpty { Text("Hier ist noch keine Rückmeldung möglich.").accessibilityIdentifier("phase0-no-claim") }
                    ForEach(session.report.claims,id:\.selfIdentity) { claim in
                        Text(claim["text"].text).accessibilityIdentifier("phase0-claim-" + claim["claimId"].text)
                    }
                    Text("Zielhilfe: \(session.report.facts["support.ten.received"].text)")
                        .accessibilityIdentifier("phase0-help-state")
                    Text("Protokollierte Hilfen: \(session.report.value["witnesses"]["supportEventIds"].elements.count)")
                        .accessibilityIdentifier("phase0-logged-help-count")
                    Text("Antwortaktivität: \(session.report.facts["answer.activity"].text)")
                        .accessibilityIdentifier("phase0-answer-activity")
                }
                .padding(18).frame(maxWidth: .infinity, alignment: .leading)
                .background(.background, in: RoundedRectangle(cornerRadius: 22))
                weitereAufgabe
                Button("Neuer Versuch", systemImage: "arrow.clockwise") {
                    if session.canEdit && (eigeneZahl != nil || !session.draft.isEmpty || session.events.count > 1) {
                        confirmRestart = true
                    } else { session.newAttempt() }
                }
                .accessibilityIdentifier("phase0-new")
                .sheet(isPresented: $confirmRestart) {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 22) {
                            Label("Neu beginnen?", systemImage: "book.closed")
                                .font(.title.bold())
                                .accessibilityAddTraits(.isHeader)
                            Text("Bei einem neuen Versuch verschwinden deine Zahl und die gelegten Plättchen von dieser Seite.")
                                .font(.title3)
                            Button("Weiterarbeiten", role: .cancel) {
                                confirmRestart = false
                            }
                            .buttonStyle(.borderedProminent)
                            .keyboardShortcut(.cancelAction)
                            .accessibilityIdentifier("phase0-keep-page")
                            Button("Neu beginnen", role: .destructive) {
                                confirmRestart = false
                                session.newAttempt()
                            }
                            .buttonStyle(.bordered)
                            .accessibilityIdentifier("phase0-confirm-new")
                        }
                        .controlSize(.large)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(28)
                    }
                    .fontDesign(.rounded)
                    .presentationDetents([.medium, .large])
                    .presentationDragIndicator(.visible)
                }
                #if DEBUG
                if testControls {
                    Text("Expliziter synthetischer Testadapter; keine echte Erkennung.")
                    Text(session.events.map { $0["type"].text + ":" + $0["actor"].text }.joined(separator:" · "))
                        .accessibilityIdentifier("phase0-event-trace")
                    Button("Synthetische Lesart 16 auf 15 berichtigen") { session.syntheticCorrection() }
                        .accessibilityIdentifier("phase0-synthetic-correction")
                    Button("Synthetische Lücke") { session.syntheticGap() }.accessibilityIdentifier("phase0-gap")
                }
                #endif
            }.frame(maxWidth: 980).padding(24).controlSize(.large).fontDesign(.rounded)
        }
        .onChange(of: session.events.first?["streamId"].text) { _, _ in eigeneZahl = nil }
        .onChange(of: session.canEdit) { _, aktiv in
            if !aktiv { eigeneZahl = nil }
        }
        .onChange(of: phase) { _, neu in
            if neu == .background { eigeneZahl = nil }
        }
        .onDisappear { if !schreibt { eigeneZahl = nil } }
        .background(Color(uiColor: .systemGroupedBackground))
        .tint(farben == .dark ? Color.teal : Color(red: 0.025, green: 0.40, blue: 0.43))

    }
}

private extension Phase0JSON {
    var selfIdentity:String { self["claimId"].text }
}
