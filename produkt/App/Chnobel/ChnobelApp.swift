import SwiftUI
#if DEBUG
import TaskEngine
#endif

@main
struct ChnobelApp: App {
    #if DEBUG
    // Nur ein neuer, isolierter UI-Testordner erhält diese Profilvorgabe.
    init() {
        let argumente = ProcessInfo.processInfo.arguments
        let pause = argumente.contains("--uitest-zeitpause")
        guard argumente.contains("--reiseheft"), pause || argumente.contains("--uitest-ohne-erkennung"),
              let index = argumente.firstIndex(of: "--uitest-store"),
              argumente.indices.contains(index + 1), let id = UUID(uuidString: argumente[index + 1]) else { return }
        do {
            let basis = try Profilverwaltung.basis()
            guard basis.lastPathComponent == "ui-test-" + id.uuidString,
                  try FileManager.default.contentsOfDirectory(atPath: basis.path).isEmpty else { return }
            var zeichen = Reisezeichen()
            if pause {
                zeichen.zeit.grenze = .fünf
                let jetzt = Date()
                for _ in 0..<60 { _ = zeichen.zeit.reservieren(am: jetzt) }
            } else { zeichen.zeit.handschrift = false }
            try zeichen.speichern(in: basis)
        } catch {
            assertionFailure("Das leere Testprofil konnte nicht vorbereitet werden.")
        }
    }
    #endif

    var body: some Scene {
        WindowGroup {
            #if DEBUG
            let arguments = ProcessInfo.processInfo.arguments
            if arguments.contains("--uitest-store") && !arguments.contains("--reiseheft") {
                if arguments.contains("--phase0") {
                    Phase0RootView()
                } else {
                    LegacyNotebookRootView()
                }
            } else {
                ReiseheftView()
            }
            #else
            ReiseheftView()
            #endif
        }
    }
}

@MainActor
struct LegacyNotebookRootView: View {
    @State private var session: NotebookSession?
    @State private var failed = false

    var body: some View {
        Group {
            if let session { NotebookView(session: session) }
            else if failed {
                ContentUnavailableView {
                    Label("Heft nicht geladen", systemImage: "exclamationmark.triangle")
                } description: {
                    Text("Die gespeicherte Seite bleibt unverändert. Ein unbekanntes oder beschädigtes Format wird nicht still ersetzt.")
                } actions: {
                    Button("Erneut laden", action: load).buttonStyle(.borderedProminent)
                }
            } else { ProgressView("Heft öffnen …") }
        }
        .task { if session == nil && !failed { load() } }
    }

    private func load() {
        do {
            let store = try NotebookStore(url: NotebookStore.applicationURL())
            session = try NotebookSession(store: store)
            failed = false
        } catch { failed = true }
    }
}
