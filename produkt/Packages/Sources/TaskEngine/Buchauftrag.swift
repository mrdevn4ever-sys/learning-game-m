import Foundation

/// Die Minute beginnt mit der bestätigten Systemabfrage. Ein verspäteter
/// Dialog oder ein alter Timer gilt nie für ein neu geöffnetes Blatt.
public struct Einstellungszeit: Identifiable, Sendable {
    public let id = UUID()
    public let ende: ContinuousClock.Instant
    private let stand: Reisezeichen

    public init?(stand: Reisezeichen, jetzt: ContinuousClock.Instant = .now) {
        guard stand.löschauftrag == nil else { return nil }
        self.stand = stand
        ende = jetzt.advanced(by: .seconds(60))
    }

    public func gültig(für aktuell: Reisezeichen, offen: UUID?, aktiv: Bool,
                       jetzt: ContinuousClock.Instant = .now) -> Bool {
        aktiv && offen == id && jetzt < ende && aktuell == stand
    }
}

/// Kurzlebige, einmalige Erlaubnis für genau einen Auftrag. Die Ansicht
/// widerruft sie auch dann, wenn die Ablage noch auf andere Arbeit wartet.
public final class Buchauftrag: Sendable {
    public enum Zweck: Equatable, Sendable {
        case export(Set<Berichtsteil>), zurücksetzen, beschädigt
    }

    public let zweck: Zweck
    public let ende: ContinuousClock.Instant
    let profil: Bildprofil
    let stand: Reisezeichen
    /// Der einzige veränderbare Wert liegt hinter derselben Foundation-Sperre.
    /// Die Referenz wird nie veröffentlicht und die Aktion darf nicht warten.
    private final class Einmal: @unchecked Sendable {
        private let sperre = NSLock()
        private var offen = true

        func abbrechen() { sperre.withLock { offen = false } }

        func ausführen(_ aktion: () throws -> Void) throws {
            try sperre.withLock {
                guard offen else { throw Reisespeicher.Fehler.geändert }
                offen = false
                try aktion()
            }
        }
    }

    private let erlaubnis = Einmal()
    private let sitzung: Buchfreigabe.Sitzung

    public init?(profil: Bildprofil, zweck: Zweck, sitzung: Buchfreigabe.Sitzung?,
                 jetzt: ContinuousClock.Instant = .now) {
        if case .export(let teile) = zweck, teile.isEmpty { return nil }
        guard let sitzung, sitzung.gültig(für: profil, jetzt: jetzt) else { return nil }
        self.sitzung = sitzung
        ende = sitzung.ende
        self.profil = profil
        self.zweck = zweck
        stand = sitzung.stand
    }

    public func abbrechen() { erlaubnis.abbrechen() }

    /// Ausschliesslich nach der separaten Systembestätigung aufrufen.
    /// Der endgültige Dateizugriff und der Abbruch sind gegeneinander gesperrt.
    func einmal(für figur: String, zweck: Zweck, _ ausführen: () throws -> Void) throws {
        try erlaubnis.ausführen {
            try sitzung.verwenden {
                guard !Task.isCancelled, profil.rawValue == figur,
                      self.zweck == zweck else {
                    throw Reisespeicher.Fehler.geändert
                }
                try ausführen()
            }
        }
    }
}

/// Kopien des Dateidokuments teilen genau denselben widerrufbaren Puffer.
/// Eine bereits vom System übernommene Datei lässt sich damit nicht zurückholen.
public final class Berichtsübergabe: @unchecked Sendable {
    private let sperre = NSLock()
    private let ende: ContinuousClock.Instant
    private let sitzung: Buchfreigabe.Sitzung?
    private var inhalt: Data?

    public init(text: String, ende: ContinuousClock.Instant) {
        self.ende = ende
        sitzung = nil
        inhalt = Data(text.utf8)
    }

    public init(text: String, sitzung: Buchfreigabe.Sitzung) {
        self.sitzung = sitzung
        ende = sitzung.ende
        inhalt = Data(text.utf8)
    }

    public func schliessen() { sperre.withLock { inhalt = nil } }

    public func mitDaten<T>(_ kopieren: (Data) -> T) throws -> T {
        try sperre.withLock {
            guard let daten = inhalt, ContinuousClock.now < ende else {
                inhalt = nil
                throw CocoaError(.userCancelled)
            }
            guard let sitzung else { return kopieren(daten) }
            do {
                return try sitzung.verwenden { kopieren(daten) }
            } catch {
                inhalt = nil
                throw CocoaError(.userCancelled)
            }
        }
    }
}
