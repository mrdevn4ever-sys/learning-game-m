import SwiftUI
import LocalAuthentication
import TaskEngine

extension EnvironmentValues {
    @Entry var handschriftAktiv: Bool = true
}

enum Reiseprofil: String, CaseIterable, Codable {
    case fuchs = "original", hase = "hase", vogel = "vogel"

    var name: String {
        switch self {
        case .fuchs: "Fuchs"
        case .hase: "Hase"
        case .vogel: "Vogel"
        }
    }

    var icon: String {
        switch self {
        case .fuchs: "🦊"
        case .hase: "🐰"
        case .vogel: "🐦"
        }
    }
}

enum Reiseweg: String, CaseIterable, Codable, Sendable {
    case zug, schiff

    var title: String { self == .zug ? "Zug" : "Schiff" }
    var symbol: String { self == .zug ? "tram.fill" : "ferry.fill" }
    var prompt: String {
        switch self {
        case .zug: "Dein Zug rollt über die Brücke. Wie klingen seine Räder?"
        case .schiff: "Dein Schiff zieht Wellen. Wie schaukelt es auf dem See?"
        }
    }
}

private enum Station: String, CaseIterable, Codable {
    case rechnen, lesen, zeigen, schreiben, lernreise

    var title: String {
        switch self {
        case .lernreise: "Lernreise"
        case .rechnen: "8 + 7"
        case .lesen: "Laute und Lesen"
        case .zeigen: "Berggruss"
        case .schreiben: "Schreibblatt"
        }
    }

    var prompt: String {
        switch self {
        case .lernreise: "Wähle deine Klasse und ein Fach."
        case .rechnen: "Lege die Plättchen auf deine Art."
        case .lesen: "Entdecke Laute und Wörter."
        case .schreiben: "Schreibe mit dem Finger oder Stift."
        case .zeigen: "Erfinde einen Gruss mit deinen Händen."
        }
    }

    var symbol: String {
        switch self {
        case .lernreise: "map.fill"
        case .rechnen: "circle.grid.3x3.fill"
        case .lesen: "book.fill"
        case .zeigen: "hand.wave.fill"
        case .schreiben: "pencil.tip"
        }
    }

    var color: Color {
        switch self {
        case .lernreise: Color(red: 0.73, green: 0.89, blue: 0.97)
        case .rechnen: Color(red: 0.99, green: 0.82, blue: 0.42)
        case .lesen: Color(red: 0.57, green: 0.84, blue: 0.74)
        case .schreiben: Color(red: 0.78, green: 0.76, blue: 0.98)
        case .zeigen: Color(red: 1, green: 0.71, blue: 0.59)
        }
    }
}

private struct Lesezeichen: Codable {
    var profil: Reiseprofil = .fuchs
    var seiten: [Reiseprofil: Station] = [:]
    // Frühere Lesezeichen enthalten nur Profil und Seite.
    private var wege: [Reiseprofil: Reiseweg]?

    private var vorgaben: [Reiseprofil: Reisezeit]?

    var zeit: Reisezeit {
        get { vorgaben?[profil] ?? Reisezeit() }
        set {
            if vorgaben == nil { vorgaben = [:] }
            vorgaben?[profil] = newValue
        }
    }

    var weg: Reiseweg? {
        get { wege?[profil] }
        set {
            if wege == nil { wege = [:] }
            wege?[profil] = newValue
        }
    }

    @MainActor private static func file() throws -> URL {
        let directory = try NotebookStore.applicationURL().deletingLastPathComponent()
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        var folder = directory
        var flags = URLResourceValues()
        flags.isExcludedFromBackup = true
        try folder.setResourceValues(flags)
        return directory.appendingPathComponent("lesezeichen-v1.json")
    }

    @MainActor static func load() throws -> Self {
        let url = try file()
        do { return try JSONDecoder().decode(Self.self, from: Data(contentsOf: url)) }
        catch CocoaError.fileReadNoSuchFile { return Self() }
    }

    @MainActor func save() throws {
        try JSONEncoder().encode(self).write(to: Self.file(), options: [.atomic, .completeFileProtection])
    }
}

@MainActor
struct ReiseheftView: View {
    @State private var bookmark = Lesezeichen()
    @State private var path: [Station] = []
    @State private var profiles = false
    @State private var loaded = false
    @Environment(\.scenePhase) private var phase
    @State private var anfrage: LAContext?
    @State private var eltern = false
    @State private var entwurf = Reisezeit()
    @State private var abschnitt: Reisezeit.Abschnitt?
    @State private var beginn: ContinuousClock.Instant?
    private var erschöpft: Bool { abschnitt == nil && bookmark.zeit.rest == 0 }
    private var bereit: Bool { loaded && !erschöpft && anfrage == nil && !eltern }
    @State private var warning: String?
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.horizontalSizeClass) private var width
    private let ink = Color(red: 0.065, green: 0.21, blue: 0.23)
    private let paper = Color(red: 0.985, green: 0.97, blue: 0.93)
    private var compact: Bool { width == .compact || typeSize.isAccessibilitySize }
    private var profile: Reiseprofil { bookmark.profil }

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    header
                    if let warning {
                        Label(warning, systemImage: "exclamationmark.circle")
                    }
                    if !loaded {
                        Button("Erneut laden", action: laden).buttonStyle(.bordered)
                    } else if erschöpft {
                        ContentUnavailableView("Für heute ist Pause", systemImage: "moon.stars.fill",
                            description: Text("Deine Seite wartet morgen auf dich."))
                            .accessibilityIdentifier("reisezeit-pause")
                    } else {
                        angebote
                    }
                    Button(action: entsperren) {
                        Label("Für Erwachsene", systemImage: "lock.fill").frame(minHeight: 48)
                    }
                    .disabled(!loaded || anfrage != nil)
                    .accessibilityIdentifier("reise-erwachsene")
                }
                .frame(maxWidth: 1120)
                .padding(compact ? 18 : 34)
                .frame(maxWidth: .infinity)
            }
            .foregroundStyle(ink)
            .fontDesign(.rounded)
            .background(paper.ignoresSafeArea())
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: Station.self) { station in
                Group {
                    switch station {
                    case .lernreise: LernreiseView(profil: profile)
                    case .rechnen: Phase0RootView(profile: profile)
                    case .lesen: LeseprobeView(profileID: profile.rawValue)
                    case .schreiben: SchreibblattView()
                    case .zeigen: PraxisprobeView(profileID: profile.rawValue)
                    }
                }
                .environment(\.handschriftAktiv, bookmark.zeit.handschrift)
                .disabled(!bereit)
                .id(profile.rawValue)
                .navigationTitle(station.title)
                .navigationBarTitleDisplayMode(.inline)
                .toolbar(.visible, for: .navigationBar)
            }
        }
        .task { if !loaded { laden() } }
        .task(id: beginn) {
            guard let start = beginn, let abschnitt else { return }
            let ziel = start.advanced(by: .seconds(abschnitt.dauer))
            do { try await Task.sleep(until: ziel, clock: .continuous) }
            catch { return }
            guard !Task.isCancelled, beginn == start else { return }
            beginn = nil
            self.abschnitt = nil
            starten()
        }
        .onChange(of: phase) { _, neu in
            if neu == .background {
                anfrage?.invalidate()
                anfrage = nil
                eltern = false
            }
            if neu == .active { starten() } else { pausieren() }
        }
        .task(id: erschöpft) {
            while erschöpft && !Task.isCancelled {
                do { try await Task.sleep(for: .seconds(30)) } catch { return }
                if erschöpft { starten() }
            }
        }
        .sheet(isPresented: $eltern, onDismiss: starten) { einstellungen }
    }

    @ViewBuilder private var angebote: some View {
        panorama
        Button { open(.lernreise) } label: {
            HStack(spacing: 16) {
                Image(systemName: Station.lernreise.symbol).font(.largeTitle)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 4) {
                    Text("Lernreise").font(.title2.bold())
                    Text("1. bis 6. Klasse · Luzern und Bern").font(.headline)
                    Text("Lernmaterial und Aufgaben").font(.subheadline)
                }
                Spacer()
                Image(systemName: "chevron.right").accessibilityHidden(true)
            }
            .multilineTextAlignment(.leading)
            .padding(20)
            .background(Station.lernreise.color, in: RoundedRectangle(cornerRadius: 22))
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("station-lernreise")

        Text("Etwas entdecken").font(.title.bold()).accessibilityAddTraits(.isHeader)
        LazyVGrid(columns: [GridItem(.adaptive(minimum: compact ? 280 : 235), spacing: 18)],
                  alignment: .leading, spacing: 18) {
            ForEach(Station.allCases.filter { $0 != .lernreise }, id: \.self) { station in
                page(station)
            }
        }
    }

    private var header: some View {
        HStack {
            Label("Chnobel", systemImage: "book.closed.fill").font(.title.bold())
                .accessibilityAddTraits(.isHeader)
            Spacer()
            Button { profiles = true } label: {
                HStack {
                    Text(loaded ? profile.icon : "👤").font(.title)
                    if !compact { Text(loaded ? profile.name : "Profil wählen").font(.headline) }
                    Image(systemName: "chevron.down").font(.footnote.bold())
                }
                .padding(.horizontal, 15).frame(minHeight: 54)
                .background(.white, in: Capsule())
            }
            .accessibilityLabel(loaded ? "Bildprofil wechseln, gerade aktiv ist \(profile.name)" : "Bildprofil wählen")
            .disabled(!loaded || anfrage != nil)
            .accessibilityIdentifier("profil-wechseln")
            .popover(isPresented: $profiles) {
                VStack(alignment: .leading) {
                    Text("Dein Bildprofil").font(.title2.bold()).padding(.bottom, 8)
                    ForEach(Reiseprofil.allCases, id: \.self) { item in
                        Button {
                            profiles = false
                            guard item != profile, phase == .active, anfrage == nil, !eltern else { return }
                            pausieren()
                            guard loaded else { return }
                            bookmark.profil = item
                            persist()
                            starten()
                        } label: {
                            HStack {
                                Text(item.icon).font(.title)
                                Text(item.name).font(.headline)
                                Spacer()
                                if loaded && profile == item { Image(systemName: "checkmark") }
                            }.frame(minHeight: 58).contentShape(Rectangle())
                        }
                        .accessibilityIdentifier("profil-" + item.rawValue)
                    }
                }
                .padding(24).frame(idealWidth: 300)
                .foregroundStyle(.primary).background(.background)
            }
        }
        .buttonStyle(.plain)
    }

    private var routeButtons: some View {
        ForEach(Reiseweg.allCases, id: \.self) { weg in
            let selected = bookmark.weg == weg
            Button {
                bookmark.weg = weg
                persist()
            } label: {
                HStack(spacing: 7) {
                    Image(systemName: weg.symbol)
                    Text(weg.title)
                    Image(systemName: selected ? "checkmark.circle.fill" : "circle")
                }
                .font(.headline)
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .frame(minHeight: 48)
                .background(selected ? Station.rechnen.color : Color.white, in: Capsule())
                .overlay(Capsule().strokeBorder(ink.opacity(selected ? 1 : 0.3), lineWidth: 2))
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Mit dem " + weg.title + " nach Luzern")
            .accessibilityAddTraits(selected ? .isSelected : [])
            .accessibilityIdentifier("reiseweg-" + weg.rawValue)
        }
    }

    private var panorama: some View {
        VStack(spacing: 0) {
            if compact { LuzernPanorama(weg: bookmark.weg).aspectRatio(2.65, contentMode: .fit) }
            VStack(alignment: .leading, spacing: 16) {
                Text("Auf nach Luzern!").font(.system(.largeTitle, design: .rounded, weight: .heavy))
                    .accessibilityAddTraits(.isHeader)
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 10) { routeButtons }
                        .fixedSize(horizontal: true, vertical: false)
                    VStack(alignment: .leading, spacing: 10) { routeButtons }
                }
                Text(bookmark.weg?.prompt ?? "Wie möchtest du reisen? Du kannst jederzeit wechseln.")
                    .font(.body)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityIdentifier("reiseweg-impuls")
                let last = bookmark.seiten[profile]
                Button { open(last ?? .rechnen) } label: {
                    Label(last.map { "Weiterlernen · " + $0.title } ?? "Mit Rechnen starten",
                          systemImage: "arrow.right.circle.fill")
                        .font(.headline).multilineTextAlignment(.leading)
                        .padding(.horizontal, 18).padding(.vertical, 15)
                        .foregroundStyle(.white).background(ink, in: RoundedRectangle(cornerRadius: 16))
                }
                .buttonStyle(.plain).accessibilityIdentifier("weiterlernen")
            }
            .frame(maxWidth: compact ? .infinity : 330, alignment: .leading)
            .padding(compact ? 22 : 32)
            .frame(maxWidth: .infinity, minHeight: compact ? 0 : 315, alignment: .leading)
            .background {
                if !compact {
                    LuzernPanorama(weg: bookmark.weg)
                    LinearGradient(stops: [
                        .init(color: paper, location: 0), .init(color: paper, location: 0.32),
                        .init(color: .clear, location: 0.57)
                    ], startPoint: .leading, endPoint: .trailing)
                }
            }
        }
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 30, style: .continuous))
    }

    private func page(_ station: Station) -> some View {
        Button { open(station) } label: {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Image(systemName: station.symbol).font(.title)
                        .frame(width: 62, height: 62)
                        .background(station.color, in: RoundedRectangle(cornerRadius: 19))
                    Spacer()
                    Image(systemName: "arrow.up.right").font(.title3.bold())
                }
                Text(station.title).font(.title2.bold())
                Text(station.prompt).font(.body).lineLimit(nil).fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
            }
            .multilineTextAlignment(.leading)
            .padding(22).frame(maxWidth: .infinity, minHeight: 215, alignment: .topLeading)
            .background(.white, in: RoundedRectangle(cornerRadius: 24))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("station-" + station.rawValue)
    }

    private func open(_ station: Station) {
        guard bereit, phase == .active else { return }
        bookmark.seiten[profile] = station
        persist()
        if loaded { path.append(station) }
    }

    private func persist() {
        guard loaded else { return }
        do {
            try bookmark.save()
            warning = nil
        } catch {
            sperren("Dein Lesezeichen konnte nicht gespeichert werden.")
        }
    }

    private func laden() {
        do {
            bookmark = try Lesezeichen.load()
            loaded = true
            warning = nil
            starten()
        } catch {
            sperren("Das Lesezeichen ist nicht lesbar. Es bleibt unverändert.")
        }
    }

    private func sperren(_ grund: String) {
        loaded = false
        anfrage?.invalidate()
        anfrage = nil
        eltern = false
        profiles = false
        path = []
        abschnitt = nil
        beginn = nil
        warning = grund
    }

    private func starten() {
        guard loaded, phase == .active, !eltern, abschnitt == nil,
              bookmark.zeit.grenze != .unbegrenzt else { return }
        guard let neu = bookmark.zeit.reservieren(am: Date()) else {
            path = []
            return
        }
        // Erst dauerhaft verbuchen, dann das Profil freigeben.
        persist()
        guard loaded else { return }
        abschnitt = neu
        beginn = .now
    }

    private func pausieren() {
        guard let start = beginn, let lauf = abschnitt else { return }
        let dauer = start.duration(to: .now).components
        let aktiv = Double(dauer.seconds) + Double(dauer.attoseconds) / 1e18
        bookmark.zeit.pausieren(lauf, aktiv: aktiv)
        abschnitt = nil
        beginn = nil
        persist()
        if erschöpft { path = [] }
    }

    private func entsperren() {
        guard loaded, !eltern, anfrage == nil, phase == .active, path.isEmpty else { return }
        let kontext = LAContext()
        let gewählt = profile
        anfrage = kontext
        Task { @MainActor in
            defer {
                if anfrage === kontext { anfrage = nil }
                kontext.invalidate()
            }
            let ok = await Gerätecode.erlaubt("Einstellungen für " + gewählt.name, kontext: kontext)
            for _ in 0..<20 where phase == .inactive && anfrage === kontext {
                try? await Task.sleep(for: .milliseconds(50))
            }
            guard anfrage === kontext, gewählt == profile, phase == .active, loaded else { return }
            guard ok else {
                warning = "Der Gerätecode wurde nicht bestätigt. Die Einstellungen bleiben unverändert."
                return
            }
            pausieren()
            guard loaded else { return }
            entwurf = bookmark.zeit
            eltern = true
        }
    }

    private var einstellungen: some View {
        NavigationStack {
            Form {
                Section("Schreibblatt") {
                    Toggle("Handschrift erkennen", isOn: $entwurf.handschrift)
                        .accessibilityIdentifier("reise-handschrift")
                    Text("Freies Zeichnen und die Eingabe mit Tasten bleiben möglich.")
                }
                Section("Tägliche Zeit im Reiseheft") {
                    Picker("Zeitlimit", selection: $entwurf.grenze) {
                        ForEach(Reisezeit.Grenze.allCases, id: \.self) { wert in
                            Text(wert == .unbegrenzt ? "Ohne Limit" : "\(wert.rawValue) Minuten").tag(wert)
                        }
                    }.accessibilityIdentifier("reise-limit")
                    if let rest = entwurf.rest {
                        Text("Heute noch \(Int(ceil(rest / 60))) Minuten.")
                    }
                    Text("Es zählt die aktive Zeit mit diesem Bildprofil. Im Hintergrund und in den Einstellungen pausiert die Uhr. Bei einem abrupten Ende können bis zu fünf Sekunden zusätzlich zählen.")
                    Text("Der Tag wechselt um Mitternacht Schweizer Zeit. Eine vorgestellte Geräteuhr kann das Limit umgehen. Andere Bildprofile bleiben zugänglich. Wer den Gerätecode kennt, kann diese Einstellungen ändern.")
                }
            }
            .navigationTitle("Einstellungen · " + profile.name)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Abbrechen") { eltern = false }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Sichern") {
                        guard eltern, loaded, phase == .active else { return }
                        bookmark.zeit = entwurf
                        persist()
                        eltern = false
                    }
                }
            }
        }
        .disabled(phase != .active)
        .task {
            do { try await Task.sleep(for: .seconds(60)) } catch { return }
            eltern = false
        }
    }
}
