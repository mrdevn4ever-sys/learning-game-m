import Foundation

/// Rohwerte und das Format der Wörterbücher müssen auch für vorhandene
/// Lesezeichen erhalten bleiben. Keine frei wählbaren Pfadbestandteile.
public enum Bildprofil: String, CaseIterable, Codable, Sendable {
    case fuchs = "original", hase, vogel
}
public enum Heftseite: String, CaseIterable, Codable, Sendable {
    case rechnen, lesen, zeigen, schreiben, lernreise
}
public enum Heftroute: String, CaseIterable, Codable, Sendable {
    case zug, schiff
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
            return zeichen
        } catch CocoaError.fileReadNoSuchFile { return Self() }
    }

    /// Auf dem Hauptakteur darf eine alte Ansicht keine neuere aufheben.
    @MainActor public mutating func speichern(in basis: URL) throws {
        let alt = try Self.laden(in: basis)
        guard alt.revision == revision else { throw Fehler.konflikt }
        guard löschauftrag == nil, alt.löschauftrag == nil else { throw Fehler.auftrag }
        try schreiben(in: basis)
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
        _ = try auftrag.prüfen()
        if löschauftrag == nil {
            var neu = self
            neu.löschauftrag = profil
            try neu.schreiben(in: basis)
            self = neu
        }
    }

    fileprivate mutating func abschliessen(in basis: URL) throws {
        guard löschauftrag == profil, try Self.laden(in: basis) == self else { throw Fehler.konflikt }
        seiten[profil] = nil
        wege?[profil] = nil
        vorgaben?[profil] = nil
        löschauftrag = nil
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
    private var archiv: URL { ordner.appendingPathComponent("phase0.store") }

    private var dateien: [URL] {
        let id = profil.rawValue
        let hex = id.utf8.map { String(format: "%02x", $0) }.joined()
        return [
            basis.appendingPathComponent("Lernreise").appendingPathComponent(id + ".json"),
            basis.appendingPathComponent("Leseprobe").appendingPathComponent(id + ".json"),
            Hausablage.datei(in: basis, profil: profil),
            Hausablage.datei(in: basis, profil: profil, fach: .deutsch),
            Forschermappe.ziel(in: basis, profil: profil),
            basis.appendingPathComponent("Praxisprobe").appendingPathComponent(hex + ".json")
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

    func prüfen() throws -> String? {
        guard try vorhanden(basis, typ: .typeDirectory) else { throw Reisezeichen.Fehler.dateityp }
        for ziel in dateien + [marke] {
            _ = try vorhanden(ziel.deletingLastPathComponent(), typ: .typeDirectory)
            _ = try vorhanden(ziel, typ: .typeRegular)
        }
        guard try vorhanden(marke, typ: .typeRegular) else { return nil }
        let id = try String(contentsOf: marke, encoding: .utf8)
        guard UUID(uuidString: id)?.uuidString == id else { throw Reisezeichen.Fehler.anker }
        return "heft.v1." + profil.rawValue + "." + id
    }

    private func entfernen(_ url: URL) throws {
        if try vorhanden(url, typ: .typeRegular) { try FileManager.default.removeItem(at: url) }
        guard try !vorhanden(url, typ: .typeRegular) else { throw Reisezeichen.Fehler.prüfung }
    }

    func ausführen(ankerEntfernen: (String) throws -> Void) throws {
        let konto = try prüfen()
        let journal = basis.appendingPathComponent("Lernreise").appendingPathComponent(profil.rawValue + ".json")
        Reisespeicher.entwerten(journal)
        for url in dateien { try entfernen(url) }
        // Frühe Stände verwendeten den Pfad als Konto. Erst wenn beide Anker
        // geprüft entfernt sind, darf der einzige Verweis darauf verschwinden.
        try ankerEntfernen(archiv.path)
        if let konto { try ankerEntfernen(konto) }
        guard try prüfen() == konto else { throw Reisezeichen.Fehler.konflikt }
        for url in dateien where try vorhanden(url, typ: .typeRegular) { throw Reisezeichen.Fehler.prüfung }
        try entfernen(marke)
    }
}

extension Reiseablage {
    /// Dieselbe Warteschlange wie für das Lernreisejournal. Ein nach einem
    /// Fehler noch offener Auftrag bleibt im geschützten Lesezeichen erhalten.
    public func profildatenEntfernen(in basis: URL, erwartet: Reisezeichen,
        ankerEntfernen: @Sendable (String) throws -> Void) throws -> Reisezeichen {
        var neu = try Reisezeichen.laden(in: basis)
        guard neu == erwartet, neu.löschauftrag == neu.profil else { throw Reisezeichen.Fehler.auftrag }
        let auftrag = Profilauftrag(basis: basis, profil: neu.profil)
        hausgenerationen[Forschermappe.ziel(in: basis, profil: neu.profil)] = UUID()
        for fach in Hausablage.Fach.allCases {
            hausgenerationen[Hausablage.datei(in: basis, profil: neu.profil, fach: fach)] = UUID()
        }
        try auftrag.ausführen(ankerEntfernen: ankerEntfernen)
        try neu.abschliessen(in: basis)
        return neu
    }
}
