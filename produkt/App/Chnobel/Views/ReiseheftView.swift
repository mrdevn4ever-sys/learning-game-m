import SwiftUI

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
        guard FileManager.default.fileExists(atPath: url.path) else { return Self() }
        return try JSONDecoder().decode(Self.self, from: Data(contentsOf: url))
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
    @State private var profileChosen = false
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
                    panorama.disabled(!profileChosen)
                    Button { open(.lernreise) } label: {
                        HStack(spacing: 16) {
                            Image(systemName: Station.lernreise.symbol).font(.largeTitle)
                                .accessibilityHidden(true)
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Lernreise").font(.title2.bold())
                                Text("1. bis 6. Klasse · Luzern und Bern").font(.headline)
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
                    .disabled(!profileChosen)
                    Text("Etwas entdecken").font(.title.bold()).accessibilityAddTraits(.isHeader)
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: compact ? 280 : 235), spacing: 18)],
                              alignment: .leading, spacing: 18) {
                        ForEach(Station.allCases.filter { $0 != .lernreise }, id: \.self) { station in
                            page(station)
                        }
                    }.disabled(!profileChosen)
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
                .id(profile.rawValue)
                .navigationTitle(station.title)
                .navigationBarTitleDisplayMode(.inline)
                .toolbar(.visible, for: .navigationBar)
            }
            .task {
                guard !profileChosen else { return }
                do {
                    bookmark = try Lesezeichen.load()
                    loaded = true
                    profileChosen = true
                } catch {
                    warning = "Dein Lesezeichen konnte nicht geladen werden. Wähle dein Bildprofil. Das Lesezeichen bleibt unverändert."
                    profiles = true
                }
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
                    Text(profileChosen ? profile.icon : "👤").font(.title)
                    if !compact { Text(profileChosen ? profile.name : "Profil wählen").font(.headline) }
                    Image(systemName: "chevron.down").font(.footnote.bold())
                }
                .padding(.horizontal, 15).frame(minHeight: 54)
                .background(.white, in: Capsule())
            }
            .accessibilityLabel(profileChosen ? "Bildprofil wechseln, gerade aktiv ist \(profile.name)" : "Bildprofil wählen")
            .accessibilityIdentifier("profil-wechseln")
            .popover(isPresented: $profiles) {
                VStack(alignment: .leading) {
                    Text("Dein Bildprofil").font(.title2.bold()).padding(.bottom, 8)
                    ForEach(Reiseprofil.allCases, id: \.self) { item in
                        Button {
                            bookmark.profil = item
                            profileChosen = true
                            persist()
                            profiles = false
                        } label: {
                            HStack {
                                Text(item.icon).font(.title)
                                Text(item.name).font(.headline)
                                Spacer()
                                if profileChosen && profile == item { Image(systemName: "checkmark") }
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
        guard profileChosen else { return }
        bookmark.seiten[profile] = station
        persist()
        path.append(station)
    }

    private func persist() {
        guard loaded else { return }
        do {
            try bookmark.save()
            warning = nil
        } catch {
            warning = "Dein Lesezeichen konnte nicht gespeichert werden."
        }
    }
}
