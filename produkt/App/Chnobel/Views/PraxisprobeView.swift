import Accessibility
import SwiftUI
import TaskEngine

@MainActor
struct PraxisprobeView: View {
    let profileID: String

    init(profileID: String = "original") {
        self.profileID = profileID
    }

    var body: some View {
        Berggruss(profileID: profileID).id(profileID)
    }
}

@MainActor
private struct Berggruss: View {
    let profileID: String
    @State private var runde = Praxisprobe()
    @State private var notiz: Praxisprobe.Eintrag?
    @State private var schreibort: Praxisheft?
    @State private var speicherfehler = false
    @State private var loeschen = false
    @Environment(\.horizontalSizeClass) private var breite
    @Environment(\.dynamicTypeSize) private var textgroesse

    private var reihe: AnyLayout {
        breite == .compact || textgroesse.isAccessibilitySize
            ? AnyLayout(VStackLayout(spacing: 12))
            : AnyLayout(HStackLayout(spacing: 12))
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                Label("Berggruss", systemImage: "mountain.2.fill")
                    .font(.largeTitle.bold())
                    .accessibilityAddTraits(.isHeader)
                Text("Grüsse von Gipfel zu Gipfel! Das erste und das letzte Zeichen sind gleich. In der Mitte kommt ein anderes.")
                    .font(.title3)
                folge(runde.plan)
                switch runde.schritt {
                case .planen: planen
                case .ausprobieren: ausprobieren
                case .fertig:
                    Label("Runde beendet", systemImage: "flag.checkered")
                        .font(.title2.bold()).accessibilityAddTraits(.isHeader)
                    Text(rueckmeldung)
                    if let eintrag = runde.eintrag, notiz == eintrag, !speicherfehler {
                        Text("Deine Notiz ist auf diesem iPad gespeichert.")
                    }
                    Button {
                        runde = Praxisprobe()
                    } label: {
                        Label("Neuer Gruss", systemImage: "arrow.counterclockwise")
                    }
                    .buttonStyle(.borderedProminent)
                    .accessibilityIdentifier("praxis-nochmals")
                }
                if speicherfehler {
                    Label("Die Notiz ist gerade nicht verfügbar. Du kannst ohne Notiz weitermachen.",
                          systemImage: "exclamationmark.triangle")
                    Button("Nochmals laden", action: laden).buttonStyle(.bordered)
                } else if let notiz {
                    Divider()
                    Label("Meine letzte Notiz", systemImage: "bookmark.fill")
                        .font(.headline).accessibilityAddTraits(.isHeader)
                    Text(notiz.plan.map(\.titel).joined(separator: " · "))
                    Text("«\(notiz.notiz.titel)»").italic()
                    Button("Notiz löschen", role: .destructive) { loeschen = true }
                        .buttonStyle(.bordered)
                        .confirmationDialog("Notiz löschen?", isPresented: $loeschen, titleVisibility: .visible) {
                            Button("Löschen", role: .destructive) { entfernen() }
                            Button("Behalten", role: .cancel) {}
                        }
                }
            }
            .controlSize(.large)
            .frame(maxWidth: 680, alignment: .leading)
            .padding(24)
            .frame(maxWidth: .infinity)
        }
        .background(Color(uiColor: .systemGroupedBackground))
        .onAppear(perform: laden)
    }

    private func folge(_ plan: [Praxisprobe.Zeichen]) -> some View {
        reihe {
            ForEach(0..<Praxisprobe.anzahl, id: \.self) { index in
                let zeichen = plan.indices.contains(index) ? plan[index] : nil
                VStack(spacing: 10) {
                    Text("\(index + 1)").font(.headline)
                    Image(systemName: zeichen?.symbol ?? "circle.dashed")
                        .font(.largeTitle)
                        .foregroundStyle(zeichen == nil ? Color.secondary : Color.indigo)
                    Text(zeichen?.titel ?? "Noch frei").font(.headline)
                }
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(.background, in: RoundedRectangle(cornerRadius: 20))
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("Zeichen \(index + 1), \(zeichen?.titel ?? "noch frei")")
            }
        }
    }

    private var rueckmeldung: String {
        switch runde.pruefung {
        case .offen: "Tippe drei Zeichen an. Du kannst ein Zeichen mehrmals wählen."
        case .gleicheMitte: "Drei gleiche Zeichen! Nimm zwei zurück und wähle für die Mitte ein anderes."
        case .andererSchluss: "Vergleiche Anfang und Schluss. Nimm das letzte Zeichen zurück und wähle das erste noch einmal."
        case .passend: "Dein Plan passt. Anfang und Schluss sind gleich. Die Mitte ist anders."
        }
    }

    @ViewBuilder private var planen: some View {
        Text(rueckmeldung).font(.headline)
            .accessibilityIdentifier("praxis-feedback")
        reihe {
            ForEach(Praxisprobe.Zeichen.allCases, id: \.self) { zeichen in
                Button {
                    runde.anhaengen(zeichen)
                    AccessibilityNotification.Announcement("Zeichen \(runde.plan.count), \(zeichen.titel)").post()
                } label: {
                    VStack(spacing: 8) {
                        Image(systemName: zeichen.symbol).font(.title)
                        Text(zeichen.titel)
                    }
                    .frame(maxWidth: .infinity, minHeight: 60)
                }
                .accessibilityLabel(zeichen.titel)
                .accessibilityIdentifier("praxis-" + zeichen.rawValue)
            }
        }
        .disabled(runde.plan.count == Praxisprobe.anzahl)
        .buttonStyle(.bordered)
        .tint(.indigo)
        Button {
            runde.zurueck()
        } label: {
            Label("Letztes Zeichen zurücknehmen", systemImage: "arrow.uturn.backward")
        }
        .buttonStyle(.bordered)
        .disabled(runde.plan.isEmpty)
        Button("Plan prüfen") {
            runde.pruefen()
            AccessibilityNotification.Announcement(rueckmeldung).post()
        }
        .buttonStyle(.borderedProminent)
        .disabled(runde.plan.count != Praxisprobe.anzahl)
        .accessibilityIdentifier("praxis-check")
    }

    @ViewBuilder private var ausprobieren: some View {
        Label(rueckmeldung, systemImage: "checkmark.circle.fill").font(.headline)
        Text("Bleib bequem sitzen. Zeige die drei Zeichen langsam mit einer Hand. Oder stell dir die Folge vor.")
        Text("Ich sehe nur deinen Plan. Deine Hände kann ich nicht sehen.")
        Button("Plan ändern") { runde.ueberarbeiten() }.buttonStyle(.bordered)
        Button("Ohne Notiz beenden") { runde.abschliessen(nil) }
            .buttonStyle(.borderedProminent)
            .accessibilityIdentifier("praxis-skip")
        if !speicherfehler {
            Text(notiz == nil ? "Freiwillig auf diesem iPad speichern" : "Letzte Notiz auf diesem iPad ersetzen")
                .font(.headline)
            ForEach(Praxisprobe.Notiz.allCases, id: \.self) { antwort in
                Button {
                    speichern(antwort)
                } label: {
                    Label(antwort.titel, systemImage: "bookmark")
                }
                .buttonStyle(.bordered)
                .accessibilityIdentifier("praxis-" + antwort.rawValue)
            }
        }
    }

    private func heft() throws -> Praxisheft {
        try Praxisheft(basis: NotebookStore.applicationURL().deletingLastPathComponent(),
                       profileID: profileID)
    }

    private func laden() {
        do {
            let ort = try heft()
            notiz = try ort.lesen()
            schreibort = ort
            speicherfehler = false
        } catch {
            schreibort = nil
            speicherfehler = true
        }
    }

    private func speichern(_ antwort: Praxisprobe.Notiz) {
        var fertig = runde
        fertig.abschliessen(antwort)
        guard let eintrag = fertig.eintrag else { return }
        do {
            guard let schreibort else { throw CocoaError(.fileWriteFileExists) }
            try schreibort.aendern(von: notiz, zu: eintrag)
            notiz = eintrag
            runde = fertig
        } catch {
            speicherfehler = true
        }
    }

    private func entfernen() {
        do {
            guard let schreibort else { throw CocoaError(.fileWriteFileExists) }
            try schreibort.aendern(von: notiz, zu: nil)
            laden()
            if runde.eintrag != nil { runde = Praxisprobe() }
        } catch {
            speicherfehler = true
        }
    }
}

private extension Praxisprobe.Zeichen {
    var titel: String {
        switch self {
        case .hand: "Offene Hand"
        case .faust: "Faust"
        case .daumen: "Daumen hoch"
        }
    }

    var symbol: String {
        switch self {
        case .hand: "hand.raised.fill"
        case .faust: "hand.raised.fist.fill"
        case .daumen: "hand.thumbsup.fill"
        }
    }
}

private extension Praxisprobe.Notiz {
    var titel: String {
        switch self {
        case .ausprobiert: "Ich habe den Gruss ausprobiert."
        case .vorgestellt: "Ich habe mir den Gruss vorgestellt."
        }
    }
}
