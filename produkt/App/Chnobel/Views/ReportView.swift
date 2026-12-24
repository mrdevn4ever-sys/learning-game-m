import ObservationLog
import SwiftUI

@MainActor
struct ReportView: View {
    @Bindable var session: NotebookSession
    let zurück: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            Button(action: zurück) {
                Label("Zum Ziffernblock", systemImage: "chevron.backward")
                    .frame(maxWidth: .infinity, minHeight: 48, alignment: .leading)
                    .contentShape(Rectangle())
            }
            .padding(.horizontal, 20)
            .accessibilityIdentifier("return-to-number-pad")
            .keyboardShortcut(.cancelAction)
            Divider()
            List {
                Text("Entwicklungsbericht").font(.title2.bold()).accessibilityAddTraits(.isHeader)
                Section("Nur dieser synthetische Versuch") {
                    Text(session.evidence.report.resultText).accessibilityIdentifier("report-result")
                    Text(session.evidence.report.pathText).accessibilityIdentifier("report-path")
                    Text(session.evidence.report.historicalPathText).accessibilityIdentifier("report-historical-path")
                    if let answer = session.state.answer {
                        Text(session.state.answerCurrency == .yes
                             ? "Abgegebene Zahl: \(answer.answer.value)"
                             : "Zuletzt beobachtete Zahl: \(answer.answer.value) · Aktualität offen")
                            .accessibilityIdentifier("report-answer")
                    }
                    Text("Gezeigte Hilfen: \(session.state.supportCount)").accessibilityIdentifier("report-help-count")
                }
                Section("Aussagegrenze") {
                    Text(session.evidence.boundary)
                    Text("Prüfverfahren: none · Geltungsbereich: synthetisch · Status: open")
                    Text("Rollen und Profil sind synthetisch. Dies ist kein gesicherter Erwachsenenbereich.")
                    Text("Lokale Regelversion: \(session.evidence.report.ruleVersion)")
                }
                Section("Lokales Beobachtungsprotokoll") {
                    Text("Ereignisse: \(session.evidence.eventCount)").accessibilityIdentifier("report-event-count")
                    ForEach(session.ledger.events) { event in
                        VStack(alignment: .leading, spacing: 4) {
                            Text("\(event.sequence) · \(event.payload.name)").font(.body.monospaced())
                            Text("Akteur: \(event.actor.rawValue)").font(.caption).foregroundStyle(.secondary)
                            if case .supportPresented(let support) = event.payload {
                                Text(support.text).accessibilityIdentifier("logged-help-\(event.sequence)")
                                Text("\(support.version) · \(support.target) · \(support.kind) · \(support.channel)").font(.caption)
                            }
                        }
                    }
                }
            }
        }
    }
}
