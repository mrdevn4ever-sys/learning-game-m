import CoreDomain
import RecognitionKit
import SwiftUI

@MainActor
struct NotebookView: View {
    @Bindable var session: NotebookSession
    @State private var showingReport = false
    @State private var confirmingReset = false
    @AccessibilityFocusState private var tastaturFokus: Bool

    var body: some View {
        // Beim Wechsel behält der Ziffernblock seine Geometrie. Der
        // verdeckte Teil bekommt weder Anschläge noch VoiceOver-Fokus.
        ZStack {
            blatt
                .disabled(showingReport)
                .allowsHitTesting(!showingReport)
                .accessibilityHidden(showingReport)
                .opacity(showingReport ? 0 : 1)
            if showingReport {
                ReportView(session: session) {
                    showingReport = false
                    tastaturFokus = true
                }
            }
        }
        .tint(.indigo)
    }

    private var blatt: some View {
        GeometryReader { platz in
            let mitrollen = platz.size.height < 660 || platz.size.width < 560 || schrift >= .xxLarge
            seite(mitrollen: mitrollen)
        }
        .confirmationDialog("Aktuelle synthetische Seite ersetzen?", isPresented: $confirmingReset, titleVisibility: .visible) {
            Button("Neue synthetische Seite", role: .destructive, action: session.startNewAttempt)
        } message: { Text("Material, Eingaben und Protokoll dieser Seite werden lokal ersetzt.") }
        .alert("Nicht gespeichert", isPresented: Binding(get: { session.errorText != nil }, set: { if !$0 { session.errorText = nil } })) {
            Button("Verstanden") { session.errorText = nil }
        } message: { Text(session.errorText ?? "") }
    }

    @Environment(\.dynamicTypeSize) private var schrift
    @AccessibilityFocusState private var aufgabeFokus: Bool

    private var ziffern: some View {
        NumberPadView(session: session, titelFokus: $tastaturFokus) {
            tastaturFokus = false
            showingReport = true
        }
    }

    private func seite(mitrollen: Bool) -> some View {
        VStack(spacing: 0) {
            HStack(spacing: 12) {
                Button { confirmingReset = true } label: {
                    Label("Neues Heft", systemImage: "plus")
                        .frame(minWidth: 44, minHeight: 44)
                        .contentShape(Rectangle())
                }
                .accessibilityIdentifier("new-notebook")
                Spacer()
                Text("Chnobel").font(.headline)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 4)
            Divider()
            ScrollViewReader { liste in
                ScrollView {
                    if mitrollen {
                        Button("Zum Ziffernblock") {
                            liste.scrollTo("heft-ziffern", anchor: .top)
                            tastaturFokus = true
                        }
                        .frame(minHeight: 44)
                        .accessibilityIdentifier("heft-zum-block")
                    }
                    aufgabe.id("heft-aufgabe")
                    if mitrollen {
                        ziffern.id("heft-ziffern")
                        Button("Zur Aufgabe") {
                            liste.scrollTo("heft-aufgabe", anchor: .top)
                            aufgabeFokus = true
                        }
                        .frame(minHeight: 44)
                        .accessibilityIdentifier("heft-zur-aufgabe")
                    }
                }
                .background(Color(uiColor: .systemGroupedBackground))
                .safeAreaInset(edge: .bottom, spacing: 0) {
                    if !mitrollen { ziffern }
                }
            }
        }
    }

    @Environment(\.horizontalSizeClass) private var breite
    private var aufgabe: some View {
        let schmal = breite == .compact || schrift >= .xxLarge
        let zeile = schmal ? AnyLayout(VStackLayout(alignment: .leading, spacing: 8))
            : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: 8))
        return VStack(alignment: .leading, spacing: 20) {
            Text("Synthetisches Profil · Entwicklungsheft")
                .font(.subheadline).foregroundStyle(.secondary)
                .accessibilityIdentifier("synthetic-profile")
            zeile {
                Text("8 + 7").font(.system(.largeTitle, design: .rounded, weight: .bold))
                    .accessibilityLabel("Acht plus sieben").accessibilityIdentifier("task-title")
                    .accessibilityFocused($aufgabeFokus)
                if !schmal { Spacer() }
                Button(action: session.showHelp) { Label("Hilfe", systemImage: "questionmark.circle") }
                    .buttonStyle(.bordered).controlSize(.large)
                    .disabled(session.state.isClosed || session.state.shownSupport != nil)
                    .accessibilityIdentifier("show-help")
            }
            Text("Wähle Plättchen aus. Tippe danach auf «Hier ablegen». Du kannst deinen eigenen Weg legen oder direkt eine Zahl eingeben.")
            if let support = session.state.shownSupport {
                Label(support.text, systemImage: "lightbulb")
                    .padding().frame(maxWidth: .infinity, alignment: .leading)
                    .background(.yellow.opacity(0.15), in: RoundedRectangle(cornerRadius: 16))
                    .accessibilityIdentifier("help-text")
            }
            MaterialBoardView(session: session)
            zeile {
                Button(action: session.undo) { Label("Rückgängig", systemImage: "arrow.uturn.backward") }
                    .disabled(!session.state.canUndo).accessibilityIdentifier("undo")
                if !schmal { Spacer() }
                Button("Runde beenden", action: session.finish)
                    .disabled(session.state.isClosed || session.state.answerCurrency != .yes)
                    .accessibilityIdentifier("finish-attempt")
            }.buttonStyle(.bordered).controlSize(.large)
            VStack(alignment: .leading, spacing: 8) {
                Text(session.evidence.report.resultText).font(.headline).accessibilityIdentifier("result-summary")
                Text(session.evidence.report.pathText).accessibilityIdentifier("path-summary")
                if session.evidence.report.historicalTenWithoutHint == .yes {
                    Text(session.evidence.report.historicalPathText).font(.footnote)
                        .accessibilityIdentifier("historical-path-summary")
                }
                if session.state.isClosed {
                    Text("Diese Runde ist beendet. Deine Seite bleibt gespeichert.")
                        .accessibilityIdentifier("round-finished")
                }
            }.padding().frame(maxWidth: .infinity, alignment: .leading)
                .background(.quaternary.opacity(0.5), in: RoundedRectangle(cornerRadius: 16))
            if DisabledRecognizer().status == .notImplemented {
                Label("Handschrifterkennung ist nicht implementiert und bleibt ausgeschaltet. Nutze den Ziffernblock.", systemImage: "pencil.slash")
                    .font(.footnote).foregroundStyle(.secondary).accessibilityIdentifier("recognition-disabled")
            }
        }.padding(24).frame(maxWidth: 1000)
            .frame(maxWidth: .infinity)
    }
}
