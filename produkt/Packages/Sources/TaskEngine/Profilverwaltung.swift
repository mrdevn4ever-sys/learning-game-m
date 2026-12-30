import Foundation

/// Rohwerte und das Format der Wörterbücher müssen auch für vorhandene
/// Lesezeichen erhalten bleiben. Keine frei wählbaren Pfadbestandteile.
public enum Bildprofil: String, CaseIterable, Codable, Sendable {
    case fuchs = "original", hase, vogel
}
public enum Heftseite: String, CaseIterable, Codable, Sendable {
    case rechnen, lesen, zeigen, schreiben, lernreise
}
/// Die Lernreise hat eine eigene Taste. Die vier weiteren Ziele stehen
/// in Leserichtung vollständig im Raster, auch unterhalb des Ausschnitts.
public struct Hefttafel: Equatable, Sendable {
    public static let abstand = 18
    public let zeilen: [[Heftseite]]

    public init(breite: Double, grosseSchrift: Bool) {
        let alle = Heftseite.allCases.filter { $0 != .lernreise }
        let spalten: Int
        if !breite.isFinite || grosseSchrift { spalten = 1 }
        else if breite >= Double(4 * 235 + 3 * Self.abstand) { spalten = 4 }
        else if breite >= Double(2 * 235 + Self.abstand) { spalten = 2 }
        else { spalten = 1 }
        zeilen = stride(from: 0, to: alle.count, by: spalten).map { i in
            Array(alle[i...].prefix(spalten))
        }
    }
}

/// Ein Messdurchgang verwendet für jede Karte genau die Breite, mit der
/// sie anschliessend platziert wird. Die Reihenfolge der Elemente bleibt
/// beim Drehen, im geteilten Fenster und beim Schriftwechsel dieselbe.
public enum Reisefelder {
    public enum Art: Sendable {
        case heft
        case lernreise(minimum: CGFloat)
    }

    public static func messen(_ art: Art, breite: CGFloat?, gross: Bool, anzahl: Int,
                              höhe: (Int, CGFloat) -> CGFloat) -> (grösse: CGSize, rahmen: [CGRect]) {
        let lücke: CGFloat
        let w: CGFloat
        let maximum: Int
        switch art {
        case .heft:
            lücke = CGFloat(Hefttafel.abstand)
            w = breite.flatMap { $0.isFinite ? max(1, $0) : nil } ?? 235
            let tafel = Hefttafel(breite: Double(w), grosseSchrift: gross)
            maximum = tafel.zeilen.first?.count ?? 1
        case .lernreise(let minimum):
            lücke = 12
            let klein = minimum.isFinite ? max(1, minimum) : 224
            w = breite.flatMap { $0.isFinite ? max(1, $0) : nil } ?? klein
            maximum = gross ? 1 : max(1, Int(min(3, (w + lücke) / (klein + lücke))))
        }
        guard anzahl > 0 else { return (CGSize(width: w, height: 0), []) }
        let spalten = min(anzahl, maximum)
        let platz = (w - CGFloat(spalten - 1) * lücke) / CGFloat(spalten)
        var rahmen = [CGRect]()
        var y: CGFloat = 0
        for start in stride(from: 0, to: anzahl, by: spalten) {
            let ende = start + min(spalten, anzahl - start)
            let zeile = (start..<ende).reduce(CGFloat.zero) { bisher, index in
                let wert = höhe(index, platz)
                return wert.isFinite ? max(bisher, wert) : bisher
            }
            if start > 0 { y += lücke }
            for i in start..<ende {
                let x = CGFloat(i - start) * (platz + lücke)
                let ursprung = CGPoint(x: x, y: y)
                let grösse = CGSize(width: platz, height: zeile)
                rahmen.append(CGRect(origin: ursprung, size: grösse))
            }
            y += zeile
        }
        return (CGSize(width: w, height: y), rahmen)
    }
}

public enum Heftroute: String, CaseIterable, Codable, Sendable {
    case zug, schiff
}

/// Selbst ein leeres Heft muss nach der Löschung eine alte Schreibsitzung
/// abweisen. Nur die kurzen Dateizugriffe und die Übergänge im Lesezeichen
/// teilen diese Sperre. Replay, Prüfsummen und Schlüsselbund laufen ausserhalb.
struct Heftsitzung: Sendable {
    /// Das Wörterbuch ist ausschliesslich unter derselben Sperre sichtbar.
    private final class Generationen: @unchecked Sendable {
        private let sperre = NSLock()
        private var werte = [String: UUID]()

        func withLock<T>(_ aktion: (inout [String: UUID]) throws -> T) rethrows -> T {
            try sperre.withLock { try aktion(&werte) }
        }
    }

    private static let generationen = Generationen()
    private let basis: URL
    private let profil: String
    private let pfad: String
    private let generation: UUID?

    init(basis: URL, profil: String, datei: URL) {
        let pfad = datei.standardizedFileURL.path
        self.basis = basis
        self.profil = profil
        self.pfad = pfad
        generation = Self.generationen.withLock { $0[pfad] }
    }

    func prüfen() throws {
        guard try Reisezeichen.laden(in: basis).löschauftrag?.rawValue != profil else {
            throw Reisezeichen.Fehler.auftrag
        }
    }

    /// Hinter einer bereits erteilten Gerätefreigabe muss dieselbe Figur
    /// mit demselben Lesezeichen stehen. Aufruf unter der Schreibsperre.
    func abgleichen(_ auftrag: Buchauftrag) throws {
        let neu = try Reisezeichen.laden(in: basis)
        guard neu.profil.rawValue == profil, neu.löschauftrag == nil,
              auftrag.stand == neu else {
            throw Reisespeicher.Fehler.geändert
        }
    }

    func ändern(beiKonflikt fehler: any Error, entwerten: Bool = false, _ schreiben: () throws -> Void) throws {
        try Self.generationen.withLock { stände in
            guard stände[pfad] == generation else { throw fehler }
            try prüfen()
            try schreiben()
            if entwerten { stände[pfad] = UUID() }
        }
    }

    /// Für Blätter mit eigener Sitzungsprüfung in der Reiseablage.
    static func schreiben(_ aktion: () throws -> Void) throws {
        try generationen.withLock { _ in try aktion() }
    }

    static func wechseln(_ dateien: [URL], _ schreiben: () throws -> Void) throws {
        try generationen.withLock { stände in
            for datei in dateien { stände[datei.standardizedFileURL.path] = UUID() }
            try schreiben()
        }
    }
}

/// Auch ein bei der Vormerkung nachweislich fehlender Anker ist ein
/// gebundener Stand. Ältere Aufträge ohne diesen Eintrag werden nachgetragen.
fileprivate struct Löschanker: Codable, Equatable, Sendable {
    let id: UUID?
}

/// Führt die Ordnerprüfung und den ersten Lesezugriff ausserhalb der
/// Oberfläche aus. Kein Cache und keine Schreibberechtigung für alte Stände.
public actor Heftleser {
    public static let gemeinsam = Heftleser()

    public enum Startfehler: Error { case testkennung }

    /// Eine fehlerhafte Testoption darf nie das normale Heft auswählen.
    /// Als Pfadbestandteil wird ausschliesslich die kanonische UUID verwendet.
    public static func testkennung(in argumente: [String], debug: Bool) throws -> UUID? {
        guard debug else { return nil }
        let option = "--uitest-store"
        var kennung: UUID?
        for i in argumente.indices where argumente[i].hasPrefix(option) {
            guard argumente[i] == option, kennung == nil, argumente.indices.contains(i + 1),
                  let id = UUID(uuidString: argumente[i + 1]),
                  id.uuidString == argumente[i + 1].uppercased() else { throw Startfehler.testkennung }
            kennung = id
        }
        // Der Test kann auch die ganze Store-Option verloren haben.
        // Ohne Kennung darf keine Testvorgabe das normale Heft erreichen.
        if kennung == nil && argumente.contains(where: {
            $0.hasPrefix("--uitest-") || $0 == "--bildhilfe-ohne-stimme" ||
            $0 == "--phase0" || $0.hasPrefix("--phase0-")
        }) {
            throw Startfehler.testkennung
        }
        return kennung
    }

    /// Der App-Build entscheidet über Testargumente wie beim Notizheft.
    /// Bereits der Zugriff auf Application Support kann einen Ordner anlegen.
    public func öffnen(argumente: [String], debug: Bool,
                       vorbereiten: @Sendable (URL) throws -> Void) throws -> (basis: URL, stand: Reisezeichen) {
        try öffnen(argumente: argumente, debug: debug, anwendungsdaten: { try Self.speicherort() }, vorbereiten: vorbereiten)
    }

    private static func speicherort() throws -> URL {
        try FileManager.default.url(for: .applicationSupportDirectory, in: .userDomainMask,
                                    appropriateFor: nil, create: true)
    }

    /// Nur diese Aussagen gehen an die Startansicht. Dateinamen, lokale
    /// Pfade und Dekodierfehler bleiben ausserhalb der Oberfläche.
    public enum Ladefehler: String, Error, Sendable {
        case vorbereitung = "Der Speicherort für dein Reiseheft konnte nicht vorbereitet werden. Versuche es noch einmal."
        case lesen = "Das Lesezeichen ist nicht lesbar. Es bleibt unverändert."
    }

    public func öffnenFürAnzeige(argumente: [String], debug: Bool,
                                 vorbereiten: @Sendable (URL) throws -> Void) throws -> (basis: URL, stand: Reisezeichen) {
        try öffnenFürAnzeige(argumente: argumente, debug: debug, anwendungsdaten: { try Self.speicherort() },
                            vorbereiten: vorbereiten)
    }

    func öffnenFürAnzeige(argumente: [String], debug: Bool, anwendungsdaten: @Sendable () throws -> URL,
                          vorbereiten: @Sendable (URL) throws -> Void) throws -> (basis: URL, stand: Reisezeichen) {
        do {
            return try öffnen(argumente: argumente, debug: debug, anwendungsdaten: {
                try Self.vorbereitung(anwendungsdaten)
            }, vorbereiten: { url in
                try Self.vorbereitung { try vorbereiten(url) }
            })
        } catch let fehler as CancellationError { throw fehler }
        catch let fehler as Startfehler { throw fehler }
        catch let fehler as Ladefehler { throw fehler }
        catch { throw Ladefehler.lesen }
    }

    private static func vorbereitung<T>(_ schritt: () throws -> T) throws -> T {
        do { return try schritt() }
        catch let fehler as CancellationError { throw fehler }
        catch { throw Ladefehler.vorbereitung }
    }

    func öffnen(argumente: [String], debug: Bool, anwendungsdaten: @Sendable () throws -> URL,
                vorbereiten: @Sendable (URL) throws -> Void) throws -> (basis: URL, stand: Reisezeichen) {
        try Task.checkCancellation()
        let id = try Self.testkennung(in: argumente, debug: debug)
        let name = id.map { "ui-test-" + $0.uuidString } ?? "development"
        let basis = try anwendungsdaten().appendingPathComponent("Chnobel", isDirectory: true)
            .appendingPathComponent(name, isDirectory: true)
        let stand = try öffnen(in: basis, vorbereiten: vorbereiten)
        return (basis, stand)
    }

    public func öffnen(in ordner: URL, vorbereiten: @Sendable (URL) throws -> Void) throws -> Reisezeichen {
        try Task.checkCancellation()
        try vorbereiten(ordner)
        try Task.checkCancellation()
        let stand = try Reisezeichen.laden(in: ordner)
        try Task.checkCancellation()
        return stand
    }
}

public struct Reisezeichen: Codable, Equatable, Sendable {
    public enum Fehler: Error { case konflikt, profil, auftrag, dateityp, anker, prüfung }

    public var profil: Bildprofil = .fuchs
    public var seiten: [Bildprofil: Heftseite] = [:]
    private var wege: [Bildprofil: Heftroute]?
    private var vorgaben: [Bildprofil: Reisezeit]?
    private var schützen: Bool?
    private var revision: UUID?
    public private(set) var löschauftrag: Bildprofil?
    fileprivate var löschanker: Löschanker?

    public init() {}

    public var zeit: Reisezeit {
        get { vorgaben?[profil] ?? Reisezeit() }
        set {
            if vorgaben == nil { vorgaben = [:] }
            vorgaben?[profil] = newValue
        }
    }

    public var weg: Heftroute? {
        get { wege?[profil] }
        set {
            if wege == nil { wege = [:] }
            wege?[profil] = newValue
        }
    }

    public var familienschutz: Bool {
        get { schützen ?? false }
        set { schützen = newValue }
    }

    public var wechselGeschützt: Bool {
        familienschutz || vorgaben?.values.contains { $0.grenze != .unbegrenzt } == true
    }

    private static func datei(_ basis: URL) -> URL { basis.appendingPathComponent("lesezeichen-v1.json") }

    public static func laden(in basis: URL) throws -> Self {
        do {
            let zeichen = try JSONDecoder().decode(Self.self, from: Data(contentsOf: datei(basis)))
            guard zeichen.löschauftrag == nil || zeichen.löschauftrag == zeichen.profil else { throw Fehler.profil }
            guard zeichen.löschanker == nil || zeichen.löschauftrag != nil else { throw Fehler.anker }
            return zeichen
        } catch CocoaError.fileReadNoSuchFile { return Self() }
    }

    public enum Standfehler: Equatable, Sendable {
        case laden(Heftleser.Ladefehler)
        case konflikt

        public var hinweis: String {
            switch self {
            case .laden(let fehler): return fehler.rawValue
            case .konflikt: return "Das Lesezeichen ist nicht mehr aktuell. Bitte lade es erneut."
            }
        }
    }

    /// Nur ein lesbarer, vollständig identischer Stand gilt noch. Auch die
    /// Fortsetzung einer Löschung braucht ihren eigenen unveränderten Auftrag.
    /// Die Prüfung erteilt keine Freigabe und ersetzt keine Schreibsperre.
    @MainActor public func standfehler(basis: @MainActor () throws -> URL) -> Standfehler? {
        let ort: URL
        do { ort = try basis() }
        catch { return .laden(.vorbereitung) }
        do {
            var gleich = false
            try Heftsitzung.schreiben { gleich = try Self.laden(in: ort) == self }
            return gleich ? nil : .konflikt
        } catch { return .laden(.lesen) }
    }

    /// Auf dem Hauptakteur darf eine alte Ansicht keine neuere aufheben.
    @MainActor public mutating func speichern(in basis: URL) throws {
        try Heftsitzung.schreiben {
            let alt = try Self.laden(in: basis)
            guard alt.revision == revision else { throw Fehler.konflikt }
            guard löschauftrag == nil, alt.löschauftrag == nil else { throw Fehler.auftrag }
            try schreiben(in: basis)
        }
    }

    private mutating func schreiben(in basis: URL) throws {
        var neu = self
        neu.revision = UUID()
        try JSONEncoder().encode(neu).write(to: Self.datei(basis), options: [.atomic, .completeFileProtection])
        guard try Self.laden(in: basis) == neu else { throw Fehler.prüfung }
        self = neu
    }

    /// Ausschliesslich nach erneuter Elternfreigabe. Ab dem ersten Speichern
    /// wird keine Heftseite freigegeben, bis auch die Abschlussprüfung gelingt.
    @MainActor public mutating func zumLöschenVormerken(in basis: URL, erwartet: Bildprofil) throws {
        guard profil == erwartet else { throw Fehler.profil }
        let aktuell = try Self.laden(in: basis)
        guard aktuell == self else { throw Fehler.konflikt }
        let auftrag = Profilauftrag(basis: basis, profil: profil)
        let id = try auftrag.prüfen()
        if let löschanker {
            guard id == nil || id == löschanker.id else { throw Fehler.anker }
        } else {
            var neu = self
            neu.löschauftrag = profil
            neu.löschanker = Löschanker(id: id)
            try Heftsitzung.wechseln(auftrag.heftdateien) { try neu.schreiben(in: basis) }
            self = neu
        }
    }

    fileprivate mutating func abschliessen(in basis: URL) throws {
        guard löschauftrag == profil, try Self.laden(in: basis) == self else { throw Fehler.konflikt }
        seiten[profil] = nil
        wege?[profil] = nil
        vorgaben?[profil] = nil
        löschauftrag = nil
        löschanker = nil
        try schreiben(in: basis)
    }
}

/// Nur die definierten Speicherorte der ausgewählten Figur. Das Verzeichnis
/// des Fuchses enthält auch andere Figuren sowie ein separates Entwicklungsheft.
private struct Profilauftrag {
    let basis: URL
    let profil: Bildprofil
    private var ordner: URL {
        profil == .fuchs ? basis : basis.appendingPathComponent(profil.rawValue, isDirectory: true)
    }
    private var marke: URL { ordner.appendingPathComponent("checkpoint-id") }
    private var migration: URL { ordner.appendingPathComponent("checkpoint-id.pending") }
    private var archiv: URL { ordner.appendingPathComponent("phase0.store") }

    var heftdateien: [URL] {
        let id = profil.rawValue
        let hex = id.utf8.map { String(format: "%02x", $0) }.joined()
        return [
            basis.appendingPathComponent("Lernreise").appendingPathComponent(id + ".json"),
            basis.appendingPathComponent("Leseprobe").appendingPathComponent(id + ".json"),
            basis.appendingPathComponent("Praxisprobe").appendingPathComponent(hex + ".json")
        ]
    }

    private var dateien: [URL] {
        heftdateien + [
            Hausablage.datei(in: basis, profil: profil),
            Hausablage.datei(in: basis, profil: profil, fach: .deutsch),
            Forschermappe.ziel(in: basis, profil: profil)
        ] + ["", "-wal", "-shm", "-journal"].map { ordner.appendingPathComponent("phase0.store" + $0) }
    }

    /// Fehlende Dateien sind nach einem Abbruch zulässig. Verzeichnisse,
    /// Links oder ein Lesefehler sind kein Beleg für eine erfolgreiche Löschung.
    private func vorhanden(_ url: URL, typ: FileAttributeType) throws -> Bool {
        do {
            let werte = try FileManager.default.attributesOfItem(atPath: url.path)
            guard werte[.type] as? FileAttributeType == typ else { throw Reisezeichen.Fehler.dateityp }
            return true
        } catch CocoaError.fileReadNoSuchFile { return false }
        catch CocoaError.fileNoSuchFile { return false }
    }

    func prüfen() throws -> UUID? {
        guard try vorhanden(basis, typ: .typeDirectory) else { throw Reisezeichen.Fehler.dateityp }
        for ziel in dateien + [marke, migration] {
            _ = try vorhanden(ziel.deletingLastPathComponent(), typ: .typeDirectory)
            _ = try vorhanden(ziel, typ: .typeRegular)
        }
        // Keine Vormerkung für fremde Daten. Vor dem eigentlichen Löschen
        // und bei der Wiederaufnahme wird dieselbe Prüfung erneut ausgeführt.
        let heft = basis.appendingPathComponent("Lernreise").appendingPathComponent(profil.rawValue + ".json")
        if try vorhanden(heft, typ: .typeRegular),
           let kennung = Reisespeicher.profilkennung(in: try Data(contentsOf: heft)),
           kennung != profil.rawValue { throw Reisezeichen.Fehler.profil }
        let quellmarken = try [marke, migration].filter { try vorhanden($0, typ: .typeRegular) }
        guard let quelle = quellmarken.first else { return nil }
        let text = try String(contentsOf: quelle, encoding: .utf8)
        guard quellmarken.count == 1, let id = UUID(uuidString: text), id.uuidString == text
        else { throw Reisezeichen.Fehler.anker }
        return id
    }

    private func entfernen(_ url: URL) throws {
        if try vorhanden(url, typ: .typeRegular) { try FileManager.default.removeItem(at: url) }
        guard try !vorhanden(url, typ: .typeRegular) else { throw Reisezeichen.Fehler.prüfung }
    }

    func ausführen(anker: Löschanker, ankerEntfernen: (String) throws -> Void) throws {
        let aktuell = try prüfen()
        guard aktuell == nil || aktuell == anker.id else { throw Reisezeichen.Fehler.anker }
        for url in dateien { try entfernen(url) }
        // Frühe Stände verwendeten den Pfad als Konto. Erst wenn beide Anker
        // geprüft entfernt sind, darf der einzige Verweis darauf verschwinden.
        try ankerEntfernen(archiv.path)
        if let id = anker.id { try ankerEntfernen("heft.v1." + profil.rawValue + "." + id.uuidString) }
        guard try prüfen() == aktuell else { throw Reisezeichen.Fehler.konflikt }
        for url in dateien where try vorhanden(url, typ: .typeRegular) { throw Reisezeichen.Fehler.prüfung }
        try entfernen(migration)
        try entfernen(marke)
    }
}

extension Reiseablage {
    /// Dieselbe Warteschlange wie für das Lernreisejournal. Ein nach einem
    /// Fehler noch offener Auftrag bleibt im geschützten Lesezeichen erhalten.
    public func profildatenEntfernen(in basis: URL, erwartet: Reisezeichen,
        ankerEntfernen: @Sendable (String) throws -> Void) throws -> Reisezeichen {
        var neu = try Reisezeichen.laden(in: basis)
        guard neu == erwartet, neu.löschauftrag == neu.profil, let anker = neu.löschanker
        else { throw Reisezeichen.Fehler.auftrag }
        let auftrag = Profilauftrag(basis: basis, profil: neu.profil)
        hausgenerationen[Forschermappe.ziel(in: basis, profil: neu.profil)] = UUID()
        for fach in Hausablage.Fach.allCases {
            hausgenerationen[Hausablage.datei(in: basis, profil: neu.profil, fach: fach)] = UUID()
        }
        try auftrag.ausführen(anker: anker, ankerEntfernen: ankerEntfernen)
        // Auch während eines unterbrochenen Auftrags geöffnete Sitzungen sperren.
        try Heftsitzung.wechseln(auftrag.heftdateien) { try neu.abschliessen(in: basis) }
        return neu
    }
}
