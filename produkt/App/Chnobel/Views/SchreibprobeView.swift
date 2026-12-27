import SwiftUI
import TaskEngine

@MainActor
struct SchreibprobeView: View {
    let probe: Schreibprobe
    @Binding var eingabe: String
    @Binding var mitHilfe: Bool
    let stimme: String?
    let geprüft: Bool
    let lesen: Vorleseauftrag
    let zeigeAntwort: () -> Void
    @State private var tonFehlt = false
    @Environment(\.scenePhase) private var phase
    @State private var ergebnis: Schreibprobe.Ergebnis?
    @State private var tipp = false
    @State private var muster = false
    @FocusState private var schreibt: Bool
    @AccessibilityFocusState private var antwort: Bool

    var body: some View {
        DisclosureGroup {
            VStack(alignment: .leading, spacing: 14) {
                Text(probe.frage).font(.title3).fixedSize(horizontal: false, vertical: true)
                    .accessibilityIdentifier("schreibprobe-frage")
                Text(probe.genau ? "Achte auch auf Grossschreibung, Abstände und Satzzeichen." :
                    "Verglichen werden die Wörter. Achte auch auf Akzente.")
                    .font(.callout)
                if let satz = probe.höranweisung {
                    if let stimme {
                        Button {
                            guard phase == .active else { return }
                            tonFehlt = false
                            lesen.sprich(satz, stimmenID: stimme) { tonFehlt = true }
                        } label: {
                            Label("Auftrag hören", systemImage: "speaker.wave.2.fill").frame(minHeight: 44)
                        }.accessibilityIdentifier("schreibprobe-hoeren")
                        if tonFehlt { Tonhinweis() }
                    } else if geprüft {
                        Text("Keine deutsche Stimme verfügbar. Lies den Auftrag oder lass ihn dir vorlesen.")
                            .font(.callout)
                    }
                }
                TextField("Dein Text ohne persönliche Angaben", text: Binding(
                    get: { eingabe },
                    set: { wert in
                        // Ein unverändertes Textfeld kann denselben Wert beim
                        // Schliessen der Tastatur erneut melden.
                        let neu = String(wert.prefix(241))
                        guard eingabe != neu else { return }
                        eingabe = neu
                        ergebnis = nil
                        antwort = false
                    }
                ), axis: .vertical)
                    .lineLimit(2...6).textFieldStyle(.roundedBorder).focused($schreibt)
                    .autocorrectionDisabled().textInputAutocapitalization(.never)
                    .accessibilityIdentifier("schreibprobe-text")
                Button("Text vergleichen") {
                    let bisher = ergebnis
                    ergebnis = probe.prüfen(eingabe)
                    schreibt = false
                    if bisher == ergebnis {
                        zeigeAntwort()
                        antwort = true
                    }
                }
                .buttonStyle(.borderedProminent).frame(minHeight: 44)
                .accessibilityIdentifier("schreibprobe-pruefen")
                if let ergebnis {
                    Text(probe.hinweis(ergebnis)).font(.headline).fixedSize(horizontal: false, vertical: true)
                        .accessibilityFocused($antwort)
                        .accessibilityIdentifier("schreibprobe-antwort")
                        .id("schreibprobe-rueckmeldung")
                        .onAppear {
                            zeigeAntwort()
                            antwort = true
                        }
                }
                Button(tipp ? "Tipp zudecken" : "Tipp zum Schreiben") {
                    mitHilfe = true
                    tipp.toggle()
                }.frame(minHeight: 44)
                if tipp { Text(probe.tipp) }
                Button(muster ? "Beispiel zudecken" : "Eine mögliche Antwort zeigen") {
                    mitHilfe = true
                    muster.toggle()
                }.frame(minHeight: 44).accessibilityIdentifier("schreibprobe-mustertaste")
                if muster {
                    Text(probe.muster).font(.title3.bold())
                        .accessibilityIdentifier("schreibprobe-muster")
                    if let weitere = probe.varianten.first {
                        Text("Auch möglich · " + weitere)
                    }
                }
                if mitHilfe { Text("Hier war eine Hilfe offen.").font(.callout) }
                if !eingabe.isEmpty {
                    Schreibknopf(text: eingabe, titel: "Im Schreibheft überarbeiten")
                }
                Text("Du übst für dich. Der Text wird nicht ins Reisebuch geschrieben.")
                    .font(.callout).foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading).padding(.vertical, 12)
        } label: {
            Label("Eigene Wörter schreiben", systemImage: "pencil.line")
                .frame(minHeight: 44).accessibilityIdentifier("schreibprobe-oeffnen")
        }
        .padding(14).background(.background, in: RoundedRectangle(cornerRadius: 18))
        .privacySensitive()
        .onDisappear { lesen.stoppe() }
    }
}
