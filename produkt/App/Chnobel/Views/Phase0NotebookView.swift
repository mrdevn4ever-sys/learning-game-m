import EvidenceKit
import SwiftUI

@MainActor
struct Phase0RootView: View {
    @State private var session:Phase0Session?
    @State private var failed=false
    @State private var legacy=false
    var body:some View {
        Group {
            if legacy { LegacyNotebookRootView() }
            else if let session { Phase0NotebookView(session:session) }
            else if failed {
                ContentUnavailableView {
                    Label("Heft nicht geladen",systemImage:"exclamationmark.triangle")
                } description: {
                    Text("Die gespeicherte Seite bleibt unverändert. Ohne gültigen geschützten Checkpoint wird sie nicht als leeres Heft ersetzt.")
                } actions: { Button("Erneut laden",action:load) }
            } else { ProgressView("Heft öffnen …") }
        }
        .task { if session == nil && !failed { load() } }
        .safeAreaInset(edge:.bottom) {
            if !legacy { Button("Früheres Entwicklungsheft ausdrücklich öffnen") { legacy=true }.font(.footnote) }
        }
    }
    private func load() {
        do {
            let original=try NotebookStore.applicationURL()
            let url=original.deletingLastPathComponent().appendingPathComponent("phase0.store")
            let vault=Phase0KeychainCheckpoint(account:url.path)
            let store=try Phase0ArchiveStore(url:url,candidate:Phase0Session.candidate,checkpoints:vault)
            session=try Phase0Session(store:store); failed=false
        } catch { failed=true }
    }
}

@MainActor
struct Phase0NotebookView:View {
    @Bindable var session:Phase0Session
    private var testControls:Bool {
        #if DEBUG
        ProcessInfo.processInfo.arguments.contains("--phase0-test-controls")
        #else
        false
        #endif
    }
    var body:some View {
        ScrollView {
            VStack(alignment:.leading,spacing:18) {
                Text("Chnobel · 8 + 7").font(.largeTitle.bold())
                Text("Synthetisches Entwicklungsheft. Die Handschrifterkennung ist ausgeschaltet.").font(.footnote)
                if session.requiresNewContext {
                    Text("Die letzte bestätigte Seite ist sichtbar. Eine neuere Speichergrenze ist unklar. Fahre in einem neuen Versuch fort.").accessibilityIdentifier("phase0-uncertain-commit")
                }
                HStack(alignment:.top) {
                    ForEach(["left","right","spare"],id:\.self) { zone in
                        VStack {
                            let count=session.positions.values.filter { $0 == zone }.count
                            Text("\(zone == "left" ? "A" : zone == "right" ? "B" : "Ablage"): \(count) Plättchen")
                                .accessibilityIdentifier("phase0-count-" + zone)
                            LazyVGrid(columns:[GridItem(.adaptive(minimum:48))]) {
                                ForEach(Array(session.material.enumerated()),id:\.offset) { index,item in
                                    let id=item["itemId"].text
                                    if session.positions[id] == zone {
                                        Button { session.select(id) } label: {
                                            Image(systemName:session.selected.contains(id) ? "checkmark.circle.fill":"circle.fill")
                                                .font(.title).frame(minWidth:44,minHeight:44)
                                        }
                                        .accessibilityLabel("Plättchen \(index + 1), \(zone == "left" ? "A" : zone == "right" ? "B" : "Ablage")")
                                        .accessibilityIdentifier("phase0-item-\(index)")
                                        .disabled(!session.canEdit)
                                    }
                                }
                            }
                            Button("Hier ablegen") { session.place(zone) }
                                .accessibilityIdentifier("phase0-place-" + zone).disabled(!session.canEdit)
                        }.frame(maxWidth:.infinity)
                    }
                }
                HStack {
                    Button("Hinweis") { session.help() }.accessibilityIdentifier("phase0-help")
                    Button("App zeigt vor") { session.demo() }.accessibilityIdentifier("phase0-demo")
                    Button("Rückgängig") { session.undo() }.accessibilityIdentifier("phase0-undo")
                }.buttonStyle(.bordered).disabled(!session.canEdit)
                if let text=session.visibleHelp { Text(text).accessibilityIdentifier("phase0-help-text").accessibilityLabel(text) }
                #if DEBUG
                if testControls && ProcessInfo.processInfo.arguments.contains("--phase0-hidden-hint-mutation") {
                    Text("Lege zwei Plättchen von B nach A, damit dort zehn liegen.")
                        .accessibilityIdentifier("phase0-unlogged-hint")
                }
                #endif
                Text("Antwort: \(session.draft.isEmpty ? "—":session.draft)")
                    .font(.title2).accessibilityIdentifier("phase0-draft")
                LazyVGrid(columns:Array(repeating:GridItem(.flexible()),count:5)) {
                    ForEach(0..<10,id:\.self) { digit in
                        Button(String(digit)) { session.digit(digit) }
                            .frame(minWidth:44,minHeight:44).buttonStyle(.bordered)
                            .accessibilityIdentifier("phase0-digit-\(digit)").disabled(!session.canEdit)
                    }
                }
                HStack {
                    Button("Eingabe leeren") { session.clear() }.accessibilityIdentifier("phase0-clear")
                    Button("Zahl übernehmen") { session.submit() }.accessibilityIdentifier("phase0-submit")
                    Button("Versuch abgeben") { session.finish() }.accessibilityIdentifier("phase0-finish")
                    Button("Abbrechen") { session.finish(aborted:true) }.accessibilityIdentifier("phase0-abort")
                }.buttonStyle(.borderedProminent).disabled(!session.canEdit)
                if let error=session.errorText { Text(error).foregroundStyle(.red).accessibilityIdentifier("phase0-error") }
                VStack(alignment:.leading) {
                    Text("Bericht").font(.title2)
                    if session.report.claims.isEmpty { Text("Noch keine Leistungsbehauptung belegt.").accessibilityIdentifier("phase0-no-claim") }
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
                Button("Neuer Versuch") { session.newAttempt() }.accessibilityIdentifier("phase0-new")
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
            }.padding(24).controlSize(.large)
        }
    }
}

private extension Phase0JSON {
    var selfIdentity:String { self["claimId"].text }
}
