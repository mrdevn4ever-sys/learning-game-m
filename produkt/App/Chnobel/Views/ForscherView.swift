import SwiftUI
import TaskEngine

@MainActor
struct ForscherView: View {
    @State private var runde: Forscherrunde
    @State private var vorlesen = Vorleseauftrag()
    @State private var stimme: String?
    @State private var gesucht = false
    @State private var tonFehlt = false
    @AccessibilityFocusState private var fokus: Ziel?
    @Environment(\.scenePhase) private var phase
    private enum Ziel: Hashable { case oben, hinweis, erklaerung }
    private var fall: Forscherfall { runde.fall }

    init(_ fall: Forscherfall) { _runde = State(initialValue: Forscherrunde(fall)) }

    private var schritt: String {
        switch runde.schritt {
        case .vermuten: "1 von 5 · Vermuten"
        case .beobachten: "2 von 5 · Aufdecken"
        case .vergleichen: "3 von 5 · Vergleichen"
        case .übertragen: "4 von 5 · Ein neuer Fall"
        case .rückblick: "5 von 5 · Zurückschauen"
        }
    }

    var body: some View {
        ScrollViewReader { scroll in
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text(schritt).font(.headline).foregroundStyle(.secondary)
                        .accessibilityAddTraits(.isHeader)
                        .accessibilityFocused($fokus, equals: .oben).id(Ziel.oben)
                    if gesucht && stimme == nil {
                        Text("Keine passende Stimme gefunden. Du kannst mit jemandem zusammen lesen.").font(.callout)
                    } else if tonFehlt { Tonhinweis() }
                    switch runde.schritt {
                    case .vermuten: vermuten(scroll)
                    case .beobachten: beobachten(scroll)
                    case .vergleichen: vergleichen(scroll)
                    case .übertragen: neuerFall(scroll)
                    case .rückblick: rückblick(scroll)
                    }
                }
                .font(.title3).frame(maxWidth: 660, alignment: .leading)
                .padding(20).frame(maxWidth: .infinity)
            }
        }
        .background(Color(uiColor: .systemGroupedBackground))
        .navigationTitle(fall.titel)
        .navigationBarTitleDisplayMode(.inline)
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
                Button { vorlesen.stoppe() } label: { Label("Ton stoppen", systemImage: "stop.circle") }
            }
        }
    }

    @ViewBuilder private func vermuten(_ scroll: ScrollViewProxy) -> some View {
        if fall.vorgriff { Text("Zum Schnuppern · Das kommt auch in einer höheren Klasse vor.").font(.callout) }
        karte("Was denkst du?", fall.vorwissen + "\n\n" + fall.einstieg + " " + fall.frage)
        Text("Du darfst raten oder gleich aufdecken. Hier gibt es kein Richtig oder Falsch.").font(.headline)
        wahl(fall.vermutungen, runde.vermutung, "vermuten") { i in
            runde.vermuten(runde.vermutung == i ? nil : i)
        }
        Button("Aufdecken") { runde.aufdecken(); zeigen(.oben, scroll) }
            .buttonStyle(.borderedProminent).controlSize(.large).accessibilityIdentifier("forschen-aufdecken")
    }

    @ViewBuilder private func beobachten(_ scroll: ScrollViewProxy) -> some View {
        karte("Die neue Spur", fall.einstieg + "\n\n" + fall.beobachtung + "\n\n" + fall.frage)
        if let letzter = runde.letzter { Text(letzter.abgleich.text).font(.headline) }
        if let i = runde.vermutung {
            Text("Zuerst vermutet · " + fall.vermutungen[i]).font(.callout)
        }
        if runde.hilfen < 2 {
            Button(runde.hilfen == 0 ? "Gib mir einen Tipp" : "Zeig mir einen anderen Weg") {
                runde.helfen()
                zeigen(.hinweis, scroll)
            }.frame(minHeight: 44)
        }
        if runde.hilfen > 0 {
            karte("Tipp", fall.hilfe + (runde.hilfen > 1 ? "\n\n" + fall.darstellung : ""))
                .id(Ziel.hinweis).accessibilityFocused($fokus, equals: .hinweis)
        }
        erklärung(scroll)
        Text("Welche Idee passt jetzt am besten?").font(.headline)
        wahl(fall.vermutungen, runde.idee, "deuten") { runde.deuten($0) }
        Text("Welcher Grund spricht am stärksten dafür?").font(.headline)
        wahl(fall.gruende, runde.grund, "begruenden") { runde.begründen($0) }
        Button("Idee und Grund vergleichen") { runde.vergleichen(); zeigen(.oben, scroll) }
            .buttonStyle(.borderedProminent).controlSize(.large)
            .disabled(runde.idee == nil || runde.grund == nil)
            .accessibilityIdentifier("forschen-vergleichen")
    }

    @ViewBuilder private func vergleichen(_ scroll: ScrollViewProxy) -> some View {
        if let wert = runde.letzter {
            Text(wert.abgleich.text).font(.title2.bold()).accessibilityIdentifier("forschen-rueckmeldung")
            karte("Deine Wahl", fall.vermutungen[wert.idee] + "\n" + fall.gruende[wert.grund],
                  zusätzlich: wert.abgleich.text)
            if !wert.nachRückmeldung { Text(wert.spur.text).accessibilityIdentifier("forschen-spur") }
            else { Text("Dies war ein weiterer Vergleich nach einer Rückmeldung.") }
            if wert.hilfen > 0 { Text("Vor diesem Vergleich war eine Hilfe geöffnet.") }
            if wert.abgleich != .beides {
                Button("Mit Hilfe noch einmal überlegen") {
                    runde.überdenken()
                    zeigen(.oben, scroll)
                }.buttonStyle(.borderedProminent).controlSize(.large)
            }
            erklärung(scroll)
            Button("Einen neuen Fall lösen") { runde.weiter(); zeigen(.oben, scroll) }
                .buttonStyle(.borderedProminent).controlSize(.large).accessibilityIdentifier("forschen-weiter")
        }
    }

    @ViewBuilder private func erklärung(_ scroll: ScrollViewProxy) -> some View {
        if runde.erklärt || runde.letzter?.abgleich == .beides {
            karte("So passt es zusammen", fall.erklaerung)
                .id(Ziel.erklaerung).accessibilityFocused($fokus, equals: .erklaerung)
        } else {
            Button("Lösung und Erklärung anschauen") {
                runde.erklären()
                zeigen(.erklaerung, scroll)
            }.frame(minHeight: 44)
        }
    }

    @ViewBuilder private func neuerFall(_ scroll: ScrollViewProxy) -> some View {
        karte("Was passt hier?", fall.folgefrage)
        Text("Wähle eine Antwort. Danach siehst du die Erklärung.").font(.headline)
        wahl(fall.folgeideen, nil, "folgen") { i in
            runde.übertragen(i)
            zeigen(.oben, scroll)
        }
        if runde.folgeErklärt {
            karte("So kannst du es herausfinden", fall.folgegrund)
                .id(Ziel.erklaerung).accessibilityFocused($fokus, equals: .erklaerung)
        } else {
            Button("Erst die Erklärung anschauen") {
                runde.erklären()
                zeigen(.erklaerung, scroll)
            }.frame(minHeight: 44)
        }
    }

    @ViewBuilder private func rückblick(_ scroll: ScrollViewProxy) -> some View {
        if let i = runde.folge, let vorher = runde.erster {
            let passt = i == fall.folgeindex
            Text(passt ? "Deine Wahl passt zur neuen Geschichte." : "Prüfe die beiden Ideen noch einmal.")
                .font(.title2.bold())
            Text("Deine Wahl · " + fall.folgeideen[i])
            if !passt { Text("Passend ist · " + fall.folgeideen[fall.folgeindex]) }
            Text(fall.folgegrund).accessibilityIdentifier("forschen-folgegrund")
            if runde.folgeErklärt { Text("Du hast vorher die Erklärung geöffnet.") }
            ton("Erklärung hören", fall.folgegrund)
            karte("Dein erster Vergleich", vorher.spur.text + " " + vorher.abgleich.text
                  + (vorher.hilfen > 0 ? " Eine Hilfe war dabei." : ""))
            karte("Das war die erste Spur", fall.erklaerung)
            Text("Erkläre mit deinen Worten, woran du es erkannt hast. Diese Runde bleibt auf dieser Seite.")
            Button("Noch einmal forschen") {
                runde = Forscherrunde(fall)
                zeigen(.oben, scroll)
            }.buttonStyle(.borderedProminent).controlSize(.large)
        }
    }

    @ViewBuilder private func wahl(_ liste: [String], _ gewählt: Int?, _ id: String,
                                   aktion: @escaping (Int) -> Void) -> some View {
        ton("Alle drei Möglichkeiten hören", liste.enumerated().map { "Nummer \($0.offset + 1). \($0.element)" }.joined(separator: ". "))
        ForEach(liste.indices, id: \.self) { i in
            Button {
                vorlesen.stoppe()
                aktion(i)
            } label: {
                Label("\(i + 1). " + liste[i], systemImage: gewählt == i ? "checkmark.circle.fill" : "circle")
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
            }
            .buttonStyle(.bordered).accessibilityAddTraits(gewählt == i ? .isSelected : [])
            .accessibilityIdentifier("\(id)-\(i)")
        }
    }

    private func karte(_ titel: String, _ text: String, zusätzlich: String = "") -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(titel).font(.title2.bold()).accessibilityAddTraits(.isHeader)
            Text(text).lineSpacing(5)
            ton("Vorlesen", zusätzlich + " " + titel + ". " + text)
        }
        .padding(16).frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 18))
    }

    @ViewBuilder private func ton(_ titel: String, _ text: String) -> some View {
        if let stimme {
            Button {
                guard phase == .active else { return }
                tonFehlt = false
                vorlesen.sprich(text, stimmenID: stimme) { tonFehlt = true }
            } label: { Label(titel, systemImage: "speaker.wave.2").font(.body).frame(minHeight: 44) }
        }
    }

    private func zeigen(_ ziel: Ziel, _ scroll: ScrollViewProxy) {
        vorlesen.stoppe()
        Task { @MainActor in
            await Task.yield()
            guard phase == .active else { return }
            scroll.scrollTo(ziel, anchor: .top)
            fokus = ziel
        }
    }
}
