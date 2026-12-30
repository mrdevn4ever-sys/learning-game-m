import SwiftUI
import LocalAuthentication
import TaskEngine

extension EnvironmentValues {
    @Entry var handschriftAktiv: Bool = true
    @Entry var zeitpause: Binding<Zeitpause>? = nil
}

typealias Reiseprofil = Bildprofil
typealias Reiseweg = Heftroute
private typealias Station = Heftseite

private extension View {
    /// Auch die Navigationsleiste und die Profilwahl verdecken, ohne die
    /// geöffnete Seite oder ihren Entwurf aus dem Ansichtsbaum zu entfernen.
    func reiseheftVerdecken(_ verdeckt: Bool) -> some View {
        privacySensitive()
            // Den Schutz nur ausserhalb der aktiven Szene auf den
            // gesamten Navigationsbaum anwenden. Die einzelnen Symbole
            // behalten ihre eigenen Sichtbarkeitsregeln.
            .accessibilityHidden(true, isEnabled: verdeckt)
            .allowsHitTesting(!verdeckt)
            .overlay {
                if verdeckt {
                    Color(uiColor: .systemBackground)
                        .ignoresSafeArea()
                        .accessibilityHidden(true)
                        .transition(.identity)
                }
            }
    }
}

extension Bildprofil {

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

extension Heftroute {

    var title: String { self == .zug ? "Zug" : "Schiff" }
    var symbol: String { self == .zug ? "tram.fill" : "ferry.fill" }
    var prompt: String {
        switch self {
        case .zug: "Dein Zug rollt über die Brücke. Wie klingen seine Räder?"
        case .schiff: "Dein Schiff zieht Wellen. Wie schaukelt es auf dem See?"
        }
    }
}

private extension Heftseite {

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

@MainActor
struct ReiseheftView: View {
    private enum Anliegen: Equatable {
        case einstellungen, wechseln(Reiseprofil), löschen
    }

    @State private var bookmark = Reisezeichen()
    @State private var schutz = false
    @State private var bestätigen = false
    @State private var entfernen = false
    @State private var hinweis: String?
    private var unterbrochen: Bool { bookmark.löschauftrag != nil }
    @State private var path: [Station] = []
    @State private var rechenstart: Rechenstart?
    @State private var profiles = false
    @State private var loaded = false
    @State private var basis: URL?
    @State private var erstmalsAktiv = false
    @State private var ladeID = UUID()
    private var ladeauftrag: UUID? {
        !loaded && warning == nil && phase == .active ? ladeID : nil
    }
    @Environment(\.scenePhase) private var phase
    @State private var anfrage: LAContext?
    @State private var frist: Einstellungszeit?
    private var eltern: Bool { frist != nil }
    @State private var zugang = Buchfreigabe()
    @State private var abgewiesen = false
    @State private var entwurf = Reisezeit()
    @State private var abschnitt: Reisezeit.Abschnitt?
    // Beim Ruhezustand des Geräts steht die Lernuhr still. Schon beim
    // Verlassen der aktiven Ansicht schliessen wir den Abschnitt ab.
    @State private var beginn: SuspendingClock.Instant?
    @State private var pause = Zeitpause()
    @State private var pausenkennung = UUID()
    private var wartet: Bool {
        pause.wartet(profil: profile, fach: .hausaufgaben) || pause.wartet(profil: profile, fach: .deutsch)
    }

    /// Ausgehende Blätter können auch nach dem Abbau der Navigation
    /// noch Ereignisse liefern. Sie erhalten keinen Zugriff auf neue Seiten.
    private var zeitpuffer: Binding<Zeitpause>? {
        guard bookmark.zeit.grenze != .unbegrenzt || wartet else { return nil }
        let kennung = pausenkennung
        let kind = profile
        return Binding(get: {
            kennung == pausenkennung && kind == profile ? pause : Zeitpause()
        }, set: { neu in
            guard kennung == pausenkennung, kind == profile, loaded, !unterbrochen, !entfernen else { return }
            pause = neu
        })
    }
    private var erschöpft: Bool { abschnitt == nil && bookmark.zeit.rest == 0 }
    private var bereit: Bool { loaded && !erschöpft && anfrage == nil && !eltern && !zugang.pausiert && !unterbrochen && !entfernen }
    private var lernzeitOffen: Bool {
        bereit && phase == .active && bookmark.zeit.eingabeErlaubt(
            im: abschnitt, aktiv: beginn?.duration(to: SuspendingClock().now))
    }
    @State private var warning: String?
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.horizontalSizeClass) private var width
    private let ink = Color(red: 0.065, green: 0.21, blue: 0.23)
    private let paper = Color(red: 0.985, green: 0.97, blue: 0.93)
    private var compact: Bool { width == .compact || typeSize.isAccessibilitySize }
    private var untereinander: Bool { compact || typeSize >= .xxLarge }
    private var profile: Reiseprofil { bookmark.profil }

    var body: some View {
        // Beim Kaltstart vor der ersten aktiven Szene noch keine verdeckte
        // Navigation aufbauen. Danach den Baum samt Entwürfen behalten.
        Group {
            if erstmalsAktiv || phase == .active {
                reiseheft
            } else {
                Color(uiColor: .systemBackground).ignoresSafeArea().accessibilityHidden(true)
            }
        }
        .onChange(of: phase, initial: true) {
            if phase == .active { erstmalsAktiv = true }
        }
    }

    private var reiseheft: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    header
                    if let warning {
                        Label(warning, systemImage: "exclamationmark.circle")
                    }
                    if !loaded {
                        if warning == nil {
                            ProgressView("Reiseheft öffnen …")
                                .accessibilityIdentifier("reise-laedt")
                        } else {
                            Button("Erneut laden") {
                                ladeID = UUID()
                                warning = nil
                            }.buttonStyle(.bordered).accessibilityIdentifier("reise-erneut-laden")
                        }
                    } else if entfernen {
                        ProgressView("Profildaten werden entfernt …")
                    } else if unterbrochen {
                        Text("Die Löschung von " + profile.name + " wurde unterbrochen. Einige Daten können bereits fehlen. Zum Fortsetzen braucht es den Gerätecode.")
                        Button("Löschung fortsetzen", role: .destructive) { entsperren(.löschen) }
                            .buttonStyle(.bordered).accessibilityIdentifier("profil-loeschung-fortsetzen")
                    } else if erschöpft {
                        ContentUnavailableView("Für heute ist Pause", systemImage: "moon.stars.fill",
                            description: Text(wartet
                                ? "Ein Entwurf wartet in der Lernreise. Er ist nur hier im offenen Reiseheft. Beim Profilwechsel oder Beenden der App geht er verloren."
                                : "Wenn du wieder Lernzeit hast, kannst du deine Seite öffnen."))
                            .accessibilityIdentifier("reisezeit-pause")
                    } else {
                        angebote
                    }
                    Button(action: reisebuchÖffnen) {
                        Label("Reisebuch für Erwachsene", systemImage: "book.closed.fill").frame(minHeight: 48)
                    }
                    .disabled(!loaded || anfrage != nil || unterbrochen || entfernen || zugang.pausiert)
                    .accessibilityIdentifier("reise-bericht")
                    Button { entsperren(.einstellungen) } label: {
                        Label("Für Erwachsene", systemImage: "lock.fill").frame(minHeight: 48)
                    }
                    .disabled(!loaded || anfrage != nil || unterbrochen || entfernen)
                    .accessibilityIdentifier("reise-erwachsene")
                }
                .frame(maxWidth: 1120)
                .padding(compact ? 18 : 34)
                .frame(maxWidth: .infinity)
            }
            .disabled(anfrage != nil || entfernen)
            .foregroundStyle(ink)
            .fontDesign(.rounded)
            .background(paper.ignoresSafeArea())
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: Station.self) { station in
                Group {
                    switch station {
                    case .lernreise:
                        let kind = profile
                        let kennung = pausenkennung
                        LernreiseView(profil: kind, basis: basis, auftrag: .lernen(reisebuchÖffnen),
                                      reisewunsch: bookmark.weg, rechenstart: rechenstart,
                                      eingabeErlaubt: {
                                          kind == profile && kennung == pausenkennung &&
                                              path == [.lernreise] && lernzeitOffen
                                      })
                            .environment(\.zeitpause, zeitpuffer)
                    case .rechnen:
                        let kind = profile
                        Phase0RootView(profile: kind, rechenreise: { ziel in
                            guard kind == profile, path == [.rechnen], lernzeitOffen else { return }
                            bookmark.seiten[kind] = .lernreise
                            persist()
                            guard loaded else { return }
                            rechenstart = ziel
                            path = [.lernreise]
                        })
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
        .reiseheftVerdecken(phase != .active)
        .onChange(of: path) { if path != [.lernreise] { rechenstart = nil } }
        .task(id: ladeauftrag) { [auftrag = ladeauftrag] in
            if let auftrag { await laden(auftrag) }
        }
        .task(id: beginn) {
            guard let start = beginn, let abschnitt else { return }
            let ziel = start.advanced(by: .seconds(abschnitt.dauer))
            do { try await Task.sleep(until: ziel, clock: SuspendingClock()) }
            catch { return }
            guard !Task.isCancelled, beginn == start, phase == .active else { return }
            pausieren(weiter: true)
        }
        .onChange(of: phase) { _, neu in
            if neu != .active && !loaded { ladeID = UUID() }
            if neu == .background {
                zugang.abbrechen()
                abgewiesen = false
                anfrage?.invalidate()
                anfrage = nil
                profiles = false
                schliesseEinstellungen()
            } else if neu == .inactive && anfrage == nil {
                schliesseEinstellungen()
            }
            if neu == .active { starten() } else { pausieren() }
        }
        .task(id: erschöpft) {
            while erschöpft && !Task.isCancelled {
                do { try await Task.sleep(for: .seconds(30)) } catch { return }
                if erschöpft { starten() }
            }
        }
        .sheet(item: $frist, onDismiss: {
            bestätigen = false
            starten()
        }) { zeit in einstellungen(zeit) }
        .sheet(item: Binding<Buchfreigabe.Sitzung?>(get: { zugang.sitzung }, set: { if $0 == nil { zugang.abbrechen() } }),
               onDismiss: starten) { sitzung in
            NavigationStack {
                LernreiseView(profil: profile, basis: basis, auftrag: .lesen(sitzung, vorEntfernung: {
                    guard zugang.sitzung?.id == sitzung.id, profile == sitzung.profil else { return false }
                    path = []
                    return true
                }, schliessen: {
                    guard zugang.sitzung?.id == sitzung.id else { return }
                    zugang.abbrechen()
                }))
            }
            .privacySensitive()
        }
        .alert("Reisebuch bleibt geschlossen", isPresented: $abgewiesen) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Der Gerätecode wurde nicht bestätigt. Ohne eingerichteten Code bleibt der Bericht gesperrt.")
        }
    }

    @ViewBuilder private var angebote: some View {
        // Auch nach dem Drehen bleibt die Lernreise vor der Wegwahl und dem Reisemotiv.
        lernreiseEinstieg
        panorama

        Text("Etwas entdecken").font(.title.bold()).accessibilityAddTraits(.isHeader)
        // Jede Taste behält ihre Identität. Eine geänderte Breite
        // verschiebt nur die Karten und erzeugt keine neuen Zeilengruppen.
        Reiseraster(gross: untereinander, heft: true) {
            ForEach(Station.allCases.filter { $0 != .lernreise }, id: \.self) { station in
                page(station)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var lernreiseEinstieg: some View {
        let stapeln = compact && typeSize >= .xxLarge
        let anordnung = stapeln
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 8))
            : AnyLayout(HStackLayout(spacing: compact ? 10 : 16))
        let karte = RoundedRectangle(cornerRadius: 22)
        return Button { open(.lernreise) } label: {
            anordnung {
                HStack {
                    Image(systemName: Station.lernreise.symbol).font(.largeTitle)
                    if stapeln {
                        Spacer(minLength: 0)
                        Image(systemName: "chevron.right")
                    }
                }
                .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 4) {
                    Text("Lernreise").font(.title2.bold())
                    Text("1. bis 6. Klasse · Luzern und Bern").font(.headline)
                    Text("Lernmaterial und Aufgaben").font(.subheadline)
                }
                .fixedSize(horizontal: false, vertical: true)
                if !stapeln {
                    Spacer(minLength: 0)
                    Image(systemName: "chevron.right").accessibilityHidden(true)
                }
            }
            .multilineTextAlignment(.leading)
            .padding(compact ? 14 : 20)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Station.lernreise.color, in: karte)
            .contentShape(karte)
        }
        .buttonStyle(.plain)
        .accessibilityHint(Text(Station.lernreise.prompt))
        .accessibilityIdentifier("station-lernreise")
    }

    private var header: some View {
        let anordnung = untereinander
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 12))
            : AnyLayout(HStackLayout())
        return anordnung {
            Label("Chnobel", systemImage: "book.closed.fill").font(.title.bold())
                .accessibilityAddTraits(.isHeader)
                .accessibilityIdentifier("heft-titel")
            if !untereinander { Spacer() }
            HStack(spacing: 12) {
                if bereit {
                    Heftbildtaste(weg: .start(weiter: bookmark.seiten[profile] != nil, geschützt: bookmark.wechselGeschützt),
                                  erlaubt: path.isEmpty && !profiles && !abgewiesen)
                }
                profilknopf
            }
        }
        .buttonStyle(.plain)
    }

    private var profilknopf: some View {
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
        .disabled(!loaded || anfrage != nil || unterbrochen || entfernen)
        .accessibilityIdentifier("profil-wechseln")
        .popover(isPresented: $profiles) {
            ScrollView {
                VStack(alignment: .leading) {
                    Text("Dein Bildprofil").font(.title2.bold()).padding(.bottom, 8)
                        .accessibilityAddTraits(.isHeader)
                    Text(bookmark.wechselGeschützt
                         ? "Zum Wechseln brauchst du den Gerätecode."
                         : "Alle können wechseln. Erwachsene können den Wechsel schützen.")
                        .font(.callout).fixedSize(horizontal: false, vertical: true)
                    if wartet {
                        Text("Beim Profilwechsel gehen die Entwürfe aus der Zeitpause verloren. Gesicherte Blätter bleiben.")
                            .font(.callout).fixedSize(horizontal: false, vertical: true)
                    }
                    ForEach(Reiseprofil.allCases, id: \.self) { item in
                        Button {
                            profiles = false
                            guard item != profile, phase == .active, anfrage == nil, !eltern, !zugang.pausiert else { return }
                            if bookmark.wechselGeschützt { entsperren(.wechseln(item)) }
                            else { wechseln(item) }
                        } label: {
                            HStack {
                                Text(item.icon).font(.title)
                                Text(item.name).font(.headline)
                                Spacer()
                                if loaded && profile == item { Image(systemName: "checkmark") }
                            }.frame(minHeight: 58).contentShape(Rectangle())
                        }
                        .accessibilityLabel(Text(item.name))
                        .accessibilityAddTraits(loaded && profile == item ? .isSelected : [])
                        .accessibilityIdentifier("profil-" + item.rawValue)
                    }
                }
                .padding(24).frame(maxWidth: .infinity, alignment: .leading)
            }
            .frame(idealWidth: typeSize.isAccessibilitySize ? 380 : 300, idealHeight: 480)
            .foregroundStyle(.primary).background(.background)
            .reiseheftVerdecken(phase != .active)
        }
    }

    private var routeButtons: some View {
        ForEach(Reiseweg.allCases, id: \.self) { weg in
            let selected = bookmark.weg == weg
            Button {
                guard lernzeitOffen, bookmark.weg != weg else { return }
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
                .contentShape(Capsule())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Mit dem " + weg.title + " nach Luzern")
            .accessibilityAddTraits(selected ? .isSelected : [])
            .accessibilityIdentifier("reiseweg-" + weg.rawValue)
        }
    }

    private var panorama: some View {
        VStack(spacing: 0) {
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
                if bookmark.weg != nil {
                    Text(Heftanleitung.wegZurFahrt)
                        .font(.callout).fixedSize(horizontal: false, vertical: true)
                }
                let last = bookmark.seiten[profile]
                Button { open(last ?? .rechnen) } label: {
                    Label(last.map { "Weiterlernen · " + $0.title } ?? "Mit Rechnen starten",
                          systemImage: "arrow.right.circle.fill")
                        .font(.headline).multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.horizontal, 18).padding(.vertical, 15)
                        .foregroundStyle(.white).background(ink, in: RoundedRectangle(cornerRadius: 16))
                        .contentShape(RoundedRectangle(cornerRadius: 16))
                }
                .buttonStyle(.plain).accessibilityIdentifier("weiterlernen")
            }
            .frame(maxWidth: untereinander ? .infinity : 330, alignment: .leading)
            .padding(untereinander ? 22 : 32)
            .frame(maxWidth: .infinity, minHeight: untereinander ? 0 : 315, alignment: .leading)
            .background {
                if !untereinander {
                    LuzernPanorama(weg: bookmark.weg)
                    LinearGradient(stops: [
                        .init(color: paper, location: 0), .init(color: paper, location: 0.32),
                        .init(color: .clear, location: 0.57)
                    ], startPoint: .leading, endPoint: .trailing)
                }
            }
            if untereinander {
                LuzernPanorama(weg: bookmark.weg).aspectRatio(2.65, contentMode: .fit)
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
        guard lernzeitOffen else { return }
        rechenstart = nil
        bookmark.seiten[profile] = station
        persist()
        if loaded { path.append(station) }
    }

    private func persist() {
        guard loaded else { return }
        do {
            guard let basis else { throw Reisezeichen.Fehler.prüfung }
            try bookmark.speichern(in: basis)
        } catch {
            sperren("Dein Lesezeichen konnte nicht gespeichert werden.")
        }
    }

    #if DEBUG
    /// Im frischen UI-Testordner zwei leere Ablagen mit unterbrochenen
    /// Entwürfen öffnen. Weder die Uhr noch der Gerätecode werden umgangen.
    private func pausenprobe(_ basis: URL) throws {
        let argumente = ProcessInfo.processInfo.arguments
        guard argumente.contains("--reiseheft"), let variante = argumente.firstIndex(of: "--uitest-entwuerfe"),
              let index = argumente.firstIndex(of: "--uitest-store"),
              argumente.indices.contains(index + 1), let id = UUID(uuidString: argumente[index + 1]),
              basis.lastPathComponent == "ui-test-" + id.uuidString,
              try FileManager.default.contentsOfDirectory(atPath: basis.path).isEmpty else { return }
        var probe = Zeitpause()
        probe.freigeben(profil: .fuchs)
        var leer = Hausblatt(kanton: .bern, klasse: 4)
        var haus = leer
        if argumente.dropFirst(variante + 1).first == "sachweg" {
            guard var weg = Sachweg(klasse: haus.klasse, aufgabe: "k4-1a") else { return }
            weg.anfangen(.suchen)
            guard weg.zuordnen(.unterschied) == .weiter else { return }
            haus.sachweg = weg
        } else {
            haus.auftrag = "Zeichne zwei Kreise."
            haus.weg = "Links ist ein Kreis."
        }
        probe.vormerken(profil: .fuchs, fach: .hausaufgaben, id: UUID(), blatt: haus, ursprung: leer)
        leer.auftrag = "Schreibheft"
        var brief = leer
        brief.weg = "Das Boot"
        brief.fassung = "Das rote Boot"
        probe.vormerken(profil: .fuchs, fach: .deutsch, id: UUID(), blatt: brief, ursprung: leer)
        probe.anhalten(profil: .fuchs)
        pause = probe
    }
    #endif

    private func laden(_ auftrag: UUID) async {
        guard !Task.isCancelled, ladeauftrag == auftrag else { return }
        do {
            #if DEBUG
            let argumente = ProcessInfo.processInfo.arguments
            let debug = true
            #else
            let argumente: [String] = []
            let debug = false
            #endif
            let ergebnis = try await Heftleser.gemeinsam.öffnenFürAnzeige(argumente: argumente, debug: debug) { url in
                try Profilverwaltung.vorbereiten(url)
            }
            guard !Task.isCancelled, ladeauftrag == auftrag, phase == .active else { return }
            #if DEBUG
            try pausenprobe(ergebnis.basis)
            #endif
            basis = ergebnis.basis
            bookmark = ergebnis.stand
            loaded = true
            warning = nil
            starten()
        } catch {
            guard !Task.isCancelled, ladeauftrag == auftrag, phase == .active else { return }
            if let fehler = error as? Heftleser.Ladefehler {
                sperren(fehler.rawValue)
            } else {
                sperren("Das Reiseheft konnte nicht geöffnet werden. Versuche es noch einmal.")
            }
        }
    }

    private func zeitpauseLeeren() {
        pausenkennung = UUID()
        pause = Zeitpause()
    }

    private func lernzeitBeenden() {
        pause.anhalten(profil: profile)
        pausenkennung = UUID()
        path = []
    }

    private func sperren(_ grund: String) {
        loaded = false
        basis = nil
        zeitpauseLeeren()
        zugang.abbrechen()
        anfrage?.invalidate()
        anfrage = nil
        schliesseEinstellungen()
        profiles = false
        path = []
        abschnitt = nil
        beginn = nil
        warning = grund
    }

    private var darfStarten: Bool {
        loaded && phase == .active && !eltern && !zugang.pausiert && !unterbrochen && !entfernen &&
            anfrage == nil && abschnitt == nil
    }

    private func starten() {
        guard darfStarten else { return }
        guard bookmark.zeit.grenze != .unbegrenzt else {
            pause.freigeben(profil: profile, mitLimit: false)
            return
        }
        guard let neu = bookmark.zeit.reservieren(am: Date()) else {
            lernzeitBeenden()
            return
        }
        // Erst dauerhaft verbuchen, dann das Profil freigeben.
        persist()
        guard loaded else { return }
        pause.freigeben(profil: profile)
        abschnitt = neu
        beginn = SuspendingClock().now
    }

    private func pausieren(weiter: Bool = false) {
        guard let start = beginn, let lauf = abschnitt else { return }
        let dauer = start.duration(to: SuspendingClock().now).components
        let aktiv = Double(dauer.seconds) + Double(dauer.attoseconds) / 1e18
        bookmark.zeit.pausieren(lauf, aktiv: aktiv, am: Date())
        abschnitt = nil
        beginn = nil
        // Abrechnung und nächste Vorausbuchung gemeinsam sichern. Auch
        // ohne Folgebuchung muss das verbrauchte Guthaben gespeichert sein.
        if weiter && darfStarten && !erschöpft {
            starten()
            return
        }
        persist()
        if loaded && erschöpft { lernzeitBeenden() }
    }

    private func wechseln(_ ziel: Reiseprofil) {
        guard loaded, !unterbrochen, !entfernen, !zugang.pausiert, phase == .active, path.isEmpty else { return }
        pausieren()
        guard loaded else { return }
        warning = nil
        zeitpauseLeeren()
        rechenstart = nil
        bookmark.profil = ziel
        persist()
        starten()
    }

    /// Die Lesezeit wird auch bei ausgeschöpftem Kinderlimit nicht belastet.
    private func reisebuchÖffnen() {
        guard loaded, !entfernen, !eltern, !zugang.pausiert, !unterbrochen,
              phase == .active, anfrage == nil, path.isEmpty || path == [.lernreise] else { return }
        // Erst die Zeit verbuchen. Die Freigabe gehört zur neuen Revision.
        pausieren()
        guard loaded, let auftrag = zugang.anfordern(bookmark, pfad: path) else { starten(); return }
        warning = nil
        let kontext = LAContext()
        anfrage = kontext
        Task { @MainActor in
            defer {
                kontext.invalidate()
                if anfrage === kontext { anfrage = nil }
                starten()
            }
            let ok = await Gerätecode.erlaubt("Reisebuch für " + profile.name + " öffnen", kontext: kontext)
            for _ in 0..<20 where phase == .inactive && anfrage === kontext {
                try? await Task.sleep(for: .milliseconds(50))
            }
            guard anfrage === kontext, loaded else { return }
            guard standPrüfen() else { return }
            zugang.antwort(auftrag, bestätigt: ok, aktiv: phase == .active, stand: bookmark, pfad: path)
            if !ok && phase == .active { abgewiesen = true }
        }
    }

    /// Jede Anfrage ist an genau einen Zweck und das sichtbare Bildprofil
    /// gebunden. Eine Hintergrundphase macht auch einen späten Erfolg ungültig.
    private func entsperren(_ zweck: Anliegen, aus zeit: Einstellungszeit? = nil) {
        guard loaded, !entfernen, !zugang.pausiert, anfrage == nil, phase == .active, path.isEmpty else { return }
        let gewählt = profile
        let grund: String
        switch zweck {
        case .einstellungen:
            guard !eltern, !unterbrochen else { return }
            grund = "Einstellungen für " + gewählt.name
        case .wechseln(let neu):
            guard !eltern, !unterbrochen, neu != gewählt else { return }
            grund = "Bildprofil zu " + neu.name + " wechseln"
        case .löschen:
            guard löschungErlaubt(zeit) else { return }
            grund = "Alle lokalen Heftseiten von " + gewählt.name + " löschen"
        }
        warning = nil
        let kontext = LAContext()
        anfrage = kontext
        Task { @MainActor in
            defer {
                if anfrage === kontext { anfrage = nil }
                kontext.invalidate()
                starten()
            }
            let ok = await Gerätecode.erlaubt(grund, kontext: kontext)
            for _ in 0..<20 where phase == .inactive && anfrage === kontext {
                try? await Task.sleep(for: .milliseconds(50))
            }
            guard anfrage === kontext, gewählt == profile, phase == .active, loaded,
                  path.isEmpty, standPrüfen() else { return }
            if zweck == .löschen && !löschungErlaubt(zeit) { return }
            guard ok else {
                let text = "Der Gerätecode wurde nicht bestätigt. Es wurde nichts geändert."
                if eltern { hinweis = text } else { warning = text }
                return
            }
            switch zweck {
            case .wechseln(let neu):
                wechseln(neu)
            case .einstellungen:
                pausieren()
                guard loaded else { return }
                entwurf = bookmark.zeit
                schutz = bookmark.familienschutz
                hinweis = nil
                bestätigen = false
                frist = Einstellungszeit(stand: bookmark)
            case .löschen:
                guard löschungErlaubt(zeit) else { return }
                await löschen(gewählt, aus: zeit)
            }
        }
    }

    private func standPrüfen() -> Bool {
        if let fehler = bookmark.standfehler(basis: { try Profilverwaltung.basis() }) {
            sperren(fehler.hinweis)
            return false
        }
        return true
    }

    private func schliesseEinstellungen() {
        bestätigen = false
        frist = nil
    }

    private func gültig(_ zeit: Einstellungszeit) -> Bool {
        guard frist?.id == zeit.id else { return false }
        guard zeit.gültig(für: bookmark, offen: frist?.id, aktiv: phase == .active) else {
            schliesseEinstellungen()
            return false
        }
        return true
    }

    private func löschungErlaubt(_ zeit: Einstellungszeit?) -> Bool {
        if let zeit { return !unterbrochen && gültig(zeit) }
        return unterbrochen && !eltern
    }

    private func löschen(_ gewählt: Reiseprofil, aus zeit: Einstellungszeit?) async {
        entfernen = true
        defer { entfernen = false }
        do {
            let basis = try Profilverwaltung.basis()
            guard löschungErlaubt(zeit) else { return }
            try bookmark.zumLöschenVormerken(in: basis, erwartet: gewählt)
            zeitpauseLeeren()
            schliesseEinstellungen()
            bookmark = try await Reiseablage.gemeinsam.profildatenEntfernen(
                in: basis, erwartet: bookmark, ankerEntfernen: Profilverwaltung.ankerEntfernen
            )
            entwurf = Reisezeit()
            warning = "Die lokalen Heftseiten von " + gewählt.name + " wurden gelöscht. Externe Kopien bleiben erhalten."
        } catch {
            sperren("Die Profillöschung konnte nicht bestätigt werden. Lade den Stand erneut. Bereits entfernte Daten lassen sich nicht wiederherstellen.")
        }
    }

    private func einstellungen(_ zeit: Einstellungszeit) -> some View {
        NavigationStack {
            Form {
                if let hinweis { Text(hinweis) }
                Text("Nach einer Minute schliessen die Einstellungen. Sichere deine Änderungen vorher.")
                    .font(.callout)
                Section("Alle Bildprofile") {
                    Toggle("Gerätecode beim Profilwechsel", isOn: $schutz)
                        .accessibilityIdentifier("profil-schutz")
                    Text("Sobald ein Zeitlimit gesetzt ist, erfordert jeder Wechsel den Gerätecode. Das zuletzt aktive Bildprofil öffnet sich beim Start.")
                    Text("Alle, die den Gerätecode kennen, können auch Berichte, Einstellungen und Löschung freigeben. Die App kann Erwachsene und Kinder mit demselben Code nicht unterscheiden.")
                }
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
                    Text("Es zählt die aktive Zeit mit diesem Bildprofil. Im Hintergrund, im Reisebuch und in den Einstellungen pausiert die Uhr. Bei einem abrupten Ende können bis zu fünf Sekunden zusätzlich zählen.")
                    Text("Der Tag wechselt um Mitternacht Schweizer Zeit. Eine vorgestellte Geräteuhr kann das Limit umgehen.")
                    Text("Beim Zeitstopp bleibt je ein zulässiger Entwurf aus Hausaufgaben und Schreibheft vorübergehend im Arbeitsspeicher. Das Kind kann ihn bei neuer Lernzeit öffnen. Beim Profilwechsel oder Beenden der App geht er verloren. Nur ausdrücklich gesicherte Blätter bleiben auf dem Gerät.")
                }
                Section("Lokale Daten · " + profile.name) {
                    Text("Die Heftseiten bleiben auf diesem iPad und sind vom Gerätebackup ausgenommen. Nach dem Löschen oder Verlust des iPads gibt es in der App keine Wiederherstellung. Ein Bericht ist keine Sicherung zum Einlesen.")
                    Text("Externe Berichte bleiben am Speicherort. Lösche diese Kopien dort separat. Die anderen Bildprofile behalten ihre Daten.")
                    Button("Alle Profildaten löschen", role: .destructive) {
                        if gültig(zeit) { bestätigen = true }
                    }
                        .accessibilityIdentifier("profil-loeschen")
                        .confirmationDialog("Alle lokalen Daten von " + profile.name + " unwiderruflich löschen?",
                                            isPresented: $bestätigen, titleVisibility: .visible) {
                            Button("Mit Gerätecode löschen", role: .destructive) { entsperren(.löschen, aus: zeit) }
                            Button("Behalten", role: .cancel) {}
                        } message: {
                            Text("Dazu gehören Lernreise, Hausaufgabenblatt mit Skizze, Schreibheft, Forscherheft, Lesen, Rechenheft mit Entwürfen, Berggruss, Zeitlimit, Handschriftwahl und Lesezeichen. Die Bildfigur bleibt für einen leeren Neustart erhalten.")
                        }
                }
            }
            .navigationTitle("Einstellungen · " + profile.name)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Abbrechen") { if frist?.id == zeit.id { schliesseEinstellungen() } }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Sichern") {
                        guard loaded, anfrage == nil, !entfernen, standPrüfen(), gültig(zeit) else { return }
                        bookmark.familienschutz = schutz
                        bookmark.zeit = entwurf
                        persist()
                        schliesseEinstellungen()
                    }
                }
            }
        }
        .disabled(phase != .active || anfrage != nil || entfernen)
        .accessibilityHidden(phase != .active)
        .overlay { if phase != .active { Color(uiColor: .systemBackground).ignoresSafeArea() } }
        .interactiveDismissDisabled(anfrage != nil || entfernen)
        .privacySensitive()
        .task(id: zeit.id) {
            do { try await Task.sleep(until: zeit.ende, clock: .continuous) } catch { return }
            guard !Task.isCancelled, frist?.id == zeit.id else { return }
            anfrage?.invalidate()
            anfrage = nil
            schliesseEinstellungen()
        }
    }
}

/// Ein bewusster Aufruf öffnet die Bilder. Auf dem Startbildschirm
/// wird weder eine Stimme gesucht noch eine Audiositzung gestartet.
@MainActor
struct Heftbildtaste: View {
    let weg: Heftanleitung
    let erlaubt: Bool
    @State private var offen = false
    @Environment(\.scenePhase) private var phase
    @Environment(\.isEnabled) private var aktiv

    private var verfügbar: Bool { erlaubt && aktiv && phase == .active }

    var body: some View {
        Button {
            if verfügbar { offen = true }
        } label: {
            Image(systemName: "speaker.wave.2.fill")
                .font(.title3.bold()).frame(width: 50, height: 50)
                .foregroundStyle(Color(red: 0.065, green: 0.21, blue: 0.23))
                .background(Color(red: 0.57, green: 0.84, blue: 0.74), in: Circle())
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Anleitung hören und Bilder ansehen")
        .accessibilityIdentifier(weg == .rechnen ? "rechnen-bildhilfe" : "start-bildhilfe")
        .disabled(!verfügbar)
        .onChange(of: verfügbar) { if !verfügbar { offen = false } }
        .onDisappear { offen = false }
        .sheet(isPresented: $offen) {
            if verfügbar {
                Heftbilder(weg: weg)
                    .presentationDragIndicator(.visible)
            }
        }
    }
}

@MainActor
private struct Heftbilder: View {
    let weg: Heftanleitung
    @Environment(\.dismiss) private var schliessen
    @Environment(\.scenePhase) private var phase
    @Environment(\.accessibilityVoiceOverEnabled) private var voiceOver
    @Environment(\.dynamicTypeSize) private var schrift
    @State private var ton = Vorleseauftrag()
    @State private var wiedergabe = Heftwiedergabe()
    #if DEBUG
    // Nur die simulierte fehlende Stimme erhält eine lokale Folgenummer.
    @State private var stummeProben = 0
    #endif
    @State private var sichtbar = false

    private func stopp() {
        wiedergabe.stoppen()
        ton.stoppe()
    }

    private func zu() {
        sichtbar = false
        stopp()
        schliessen()
    }

    private func hören(_ bild: Heftanleitung.Bild) {
        guard sichtbar, phase == .active else { return }
        stopp()
        wiedergabe.wählen(bild)
    }

    private func spielen(_ a: Heftwiedergabe.Auftrag) async {
        guard sichtbar, phase == .active, wiedergabe.auftrag == a, !Task.isCancelled else { return }
        #if DEBUG
        let argumente = ProcessInfo.processInfo.arguments
        if argumente.contains("--uitest-store") && argumente.contains("--bildhilfe-ohne-stimme") {
            if wiedergabe.melde(.stumm, für: a) { stummeProben += 1 }
            return
        }
        #endif
        let stimme = await ton.stimme(für: ["de-CH", "de-DE"])
        guard !Task.isCancelled, sichtbar, phase == .active, wiedergabe.auftrag == a else { return }
        guard let stimme else {
            wiedergabe.melde(.stumm, für: a)
            return
        }
        ton.sprich(a.bild.satz, stimmenID: stimme, gestartet: {
            wiedergabe.melde(.spielt, für: a)
        }, fehlt: {
            wiedergabe.melde(.fehler, für: a)
        })
        await ton.bisTonende()
        guard !Task.isCancelled, sichtbar, phase == .active else { return }
        wiedergabe.melde(.ruhe, für: a)
    }

    var body: some View {
        VStack(spacing: 12) {
            HStack {
                Button(action: zu) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.title).frame(width: 48, height: 48)
                }
                .accessibilityLabel("Anleitung schliessen")
                .accessibilityIdentifier("bildhilfe-zu")
                Spacer(minLength: 4)
                Text("So geht’s").font(.title2.bold()).accessibilityAddTraits(.isHeader)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 4)
                Button(action: stopp) {
                    Image(systemName: "stop.circle.fill")
                        .font(.title).frame(width: 48, height: 48)
                }
                .disabled(wiedergabe.auftrag == nil)
                .accessibilityLabel("Ton stoppen")
                .accessibilityIdentifier("bildhilfe-stopp")
            }
            .padding(.horizontal, 12).padding(.top, 10)
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    switch wiedergabe.stand {
                    case .stumm:
                        Label("Keine deutsche Stimme verfügbar. Die Bilder zeigen dir die Tasten.", systemImage: "speaker.slash")
                            .accessibilityIdentifier("bildhilfe-stumm")
                    case .fehler:
                        Label("Der Ton konnte nicht starten. Tippe das Bild noch einmal an.", systemImage: "speaker.slash")
                            .accessibilityIdentifier("bildhilfe-fehler")
                    case .sucht:
                        ProgressView("Ton wird vorbereitet …").accessibilityIdentifier("bildhilfe-sucht")
                    case .spielt, .ruhe: EmptyView()
                    }
                    Text(Heftanleitung.bildhilfe)
                        .font(.body).fixedSize(horizontal: false, vertical: true)
                    ForEach(weg.bilder) { bild in taste(bild) }
                }
                .padding(.horizontal, 16).padding(.bottom, 22)
            }
        }
        .fontDesign(.rounded)
        .background(Color(uiColor: .systemGroupedBackground))
        .accessibilityAction(.escape) { zu() }
        .accessibilityHidden(phase != .active)
        .onAppear {
            sichtbar = true
            if !voiceOver, let erstes = weg.bilder.first { hören(erstes) }
        }
        .task(id: wiedergabe.auftrag) { [auftrag = wiedergabe.auftrag] in
            if let auftrag { await spielen(auftrag) }
        }
        .onChange(of: voiceOver) { stopp() }
        .onChange(of: phase) { if phase != .active { zu() } }
        .onDisappear { sichtbar = false; stopp() }
    }

    private func beschriftung(_ bild: Heftanleitung.Bild) -> Text {
        guard wiedergabe.ohneTon?.bild == bild else { return Text(verbatim: bild.satz) }
        #if DEBUG
        if stummeProben > 0 {
            return Text(verbatim: bild.satz + " Kein Ton. Versuch " + String(stummeProben))
        }
        #endif
        return Text(verbatim: bild.satz + " Kein Ton.")
    }

    private func taste(_ bild: Heftanleitung.Bild) -> some View {
        let läuft = wiedergabe.auftrag?.bild == bild
        let stumm = wiedergabe.ohneTon?.bild == bild
        let reihe = schrift >= .xxLarge
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 10))
            : AnyLayout(HStackLayout(spacing: 14))
        return Button { hören(bild) } label: {
            reihe {
                HStack(spacing: 6) {
                    ForEach(bild.symbole, id: \.self) { symbol in
                        Image(systemName: symbol).font(.title2.bold())
                            .frame(minWidth: 38, minHeight: 44)
                    }
                }
                .foregroundStyle(Color(red: 0.065, green: 0.21, blue: 0.23))
                .padding(.horizontal, 6)
                .background(Color(red: 0.73, green: 0.89, blue: 0.97), in: RoundedRectangle(cornerRadius: 14))
                VStack(alignment: .leading, spacing: 4) {
                    Text(bild.satz).font(.body).multilineTextAlignment(.leading)
                    if stumm {
                        Label("Kein Ton", systemImage: "speaker.slash.fill")
                            .font(.callout.bold())
                    }
                }
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                Image(systemName: stumm ? "arrow.clockwise" : (läuft ? "waveform" : "speaker.wave.2"))
                    .font(.title3).accessibilityHidden(true)
            }
            .padding(14)
            .background(.background, in: RoundedRectangle(cornerRadius: 19))
            .overlay {
                if läuft { RoundedRectangle(cornerRadius: 19).stroke(.primary, lineWidth: 2) }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(beschriftung(bild))
        .accessibilityHint(stumm ? "Tippe für einen neuen Versuch." : "Tippe zum Anhören.")
        .accessibilityIdentifier("bildhilfe-" + bild.id)
    }
}
