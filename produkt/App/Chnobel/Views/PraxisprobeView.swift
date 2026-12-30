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
    @State private var übt = false
    @AccessibilityFocusState private var übungsknopf: Bool
    @Environment(\.scenePhase) private var phase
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
                Text(Praxisprobe.auftrag)
                    .font(.title3)
                if !übt {
                    Zielton(text: runde.planansage, fach: .deutsch, freigegeben: true,
                            kennung: "praxis-ton", bezeichnung: "Berggruss") {}
                }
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
        .sheet(isPresented: $übt, onDismiss: { übungsknopf = phase == .active }) {
            Musterblatt()
        }
        .onChange(of: phase) {
            if phase != .active { übt = false }
        }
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

    private var rueckmeldung: String { runde.planhinweis }

    @ViewBuilder private var planen: some View {
        Text(rueckmeldung).font(.headline)
            .accessibilityIdentifier("praxis-feedback")
        Button {
            if phase == .active { übt = true }
        } label: {
            Label("Mit Bildern üben", systemImage: "star.fill")
        }
        .buttonStyle(.bordered)
        .accessibilityFocused($übungsknopf)
        .accessibilityHint("Öffnet eine Übung. Deine gewählten Zeichen bleiben erhalten.")
        .accessibilityIdentifier("praxis-muster")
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
            AccessibilityNotification.Announcement(rueckmeldung).post()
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
        Text(Praxisprobe.versuch)
        Text(Praxisprobe.grenze)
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

private extension Bergmuster.Zeichen {
    var bild: String {
        switch self {
        case .sonne: "sun.max.fill"
        case .mond: "moon.fill"
        case .stern: "star.fill"
        }
    }
}

@MainActor
private struct Musterblatt: View {
    @State private var muster = Bergmuster()
    @Environment(\.scenePhase) private var phase
    @Environment(\.dismiss) private var schliessen
    @Environment(\.dynamicTypeSize) private var schrift
    @AccessibilityFocusState private var fokus: Ziel?
    private enum Ziel: Hashable { case titel, befund, tipp, bild }

    var body: some View {
        NavigationStack {
            ScrollViewReader { liste in
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        Text(muster.titel).font(.title.bold()).accessibilityAddTraits(.isHeader)
                            .id("anfang").accessibilityFocused($fokus, equals: .titel)
                            .accessibilityIdentifier("muster-titel")
                        if muster.phase == .ergänzen {
                            Text("Mein Beispiel").font(.headline)
                            bilder(muster.vorbild, name: "Beispiel")
                        }
                        Text(muster.auftrag)
                        Zielton(text: muster.hörtext, fach: .deutsch, freigegeben: true,
                                kennung: "muster-ton", bezeichnung: "Muster") {}
                        Text("Deine Reihe").font(.headline)
                        bilder(muster.plan, name: "Deine Reihe")
                        Text(muster.rückmeldung).font(.headline)
                            .accessibilityFocused($fokus, equals: .befund)
                            .accessibilityIdentifier("muster-befund")
                        if muster.phase == .fertig {
                            Button("Zu meinem Gruss") { schliessen() }
                                .buttonStyle(.borderedProminent)
                                .accessibilityIdentifier("muster-fertig")
                        } else {
                            tasten
                        }
                        Text("Nur zum Üben. Dein Gruss und deine Notiz bleiben gleich.").font(.callout)
                    }
                    .frame(maxWidth: 630, alignment: .leading).padding(20)
                    .frame(maxWidth: .infinity)
                }
                .onChange(of: muster.phase) {
                    liste.scrollTo("anfang", anchor: .top)
                    fokus = .titel
                }
            }
            .navigationTitle("Mit Bildern üben")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Zurück") { schliessen() }
                        .accessibilityIdentifier("muster-zurueck")
                }
            }
        }
        .controlSize(.large)
        .disabled(phase != .active)
    }

    private var reihe: AnyLayout {
        schrift.isAccessibilitySize ? AnyLayout(VStackLayout(spacing: 10)) : AnyLayout(HStackLayout(spacing: 10))
    }

    private func bilder(_ zeichen: [Bergmuster.Zeichen], name: String) -> some View {
        reihe {
            ForEach(0..<3, id: \.self) { i in
                let z = zeichen.indices.contains(i) ? zeichen[i] : nil
                VStack(spacing: 6) {
                    Image(systemName: z?.bild ?? "circle.dashed").font(.largeTitle)
                    Text(z?.rawValue ?? "Frei")
                }
                .frame(maxWidth: .infinity, minHeight: 66)
                .padding(.vertical, 8)
                .background(Color.indigo.opacity(0.09), in: RoundedRectangle(cornerRadius: 16))
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("\(name), Platz \(i + 1), \(z?.rawValue ?? "frei")")
            }
        }
    }

    @ViewBuilder private var tasten: some View {
        if muster.befund != .passt {
            reihe {
                ForEach(Bergmuster.Zeichen.allCases, id: \.self) { zeichen in
                    Button {
                        guard phase == .active, muster.darfWählen else { return }
                        muster.wählen(zeichen)
                        AccessibilityNotification.Announcement("Platz \(muster.plan.count), \(zeichen.rawValue)").post()
                    } label: {
                        VStack {
                            Image(systemName: zeichen.bild).font(.title)
                            Text(zeichen.rawValue)
                        }.frame(maxWidth: .infinity, minHeight: 58)
                    }
                    .accessibilityLabel(zeichen.rawValue)
                    .accessibilityIdentifier("muster-" + zeichen.rawValue.lowercased())
                }
            }
            .disabled(!muster.darfWählen)
            .buttonStyle(.bordered)
        }
        Button {
            muster.zurück()
            AccessibilityNotification.Announcement(muster.rückmeldung).post()
        } label: {
            Label("Letztes Bild zurücknehmen", systemImage: "arrow.uturn.backward")
        }.disabled(!muster.darfZurück).buttonStyle(.bordered)
            .accessibilityIdentifier("muster-weg")
        if muster.befund == .passt {
            Button(muster.phase == .ergänzen ? "Selbst eine Reihe legen" : "Weiter zum Gruss") {
                muster.weiter()
            }.buttonStyle(.borderedProminent).accessibilityIdentifier("muster-weiter")
        } else {
            Button("Reihe prüfen") {
                muster.prüfen()
                fokus = .befund
            }.buttonStyle(.borderedProminent).disabled(!muster.darfPrüfen)
                .accessibilityIdentifier("muster-pruefen")
            if muster.darfHelfen {
                Button {
                    muster.helfen()
                    fokus = muster.tipps == 1 ? .tipp : .bild
                } label: {
                    Label(muster.tipps == 0 ? "Worauf achte ich?" : "Mit einem Zug vorstellen",
                          systemImage: muster.tipps == 0 ? "lightbulb" : "tram.fill")
                }.buttonStyle(.bordered).accessibilityIdentifier("muster-hilfe")
            }
        }
        if let tipp = muster.hinweis {
            Text(tipp).accessibilityFocused($fokus, equals: .tipp)
                .accessibilityIdentifier("muster-tipp")
        }
        if let bild = muster.bildhilfe {
            HStack {
                ForEach(0..<3, id: \.self) { i in
                    Image(systemName: i == 1 ? "rectangle.split.3x1.fill" : "tram.fill")
                        .font(.largeTitle)
                        .foregroundStyle(i == 1 ? Color.primary : Color.red)
                        .frame(maxWidth: .infinity)
                }
            }.accessibilityHidden(true)
            Text(bild).accessibilityFocused($fokus, equals: .bild)
                .accessibilityIdentifier("muster-zug")
        }
    }
}
