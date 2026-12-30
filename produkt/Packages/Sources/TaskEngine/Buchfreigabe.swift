import Foundation

/// Einmalige Freigabe zum Lesen für eine Figur und den Einstieg, an dem
/// die Systemabfrage begann. Kein Code, kein persistierter Freigabestatus.
public struct Buchfreigabe: Sendable {
    /// Alle Kopien einer Anfrage teilen ihren Widerruf. Eine neue Anfrage
    /// erhält eine eigene Sperre. Der Zustand wird nur unter dieser gelesen
    /// oder geändert und nie im Lesezeichen abgelegt.
    fileprivate final class Zugriff: @unchecked Sendable, Equatable {
        private enum Zustand { case angefragt, erteilt, beendet }
        private var zustand = Zustand.angefragt
        private let sperre = NSRecursiveLock()

        static func == (a: Zugriff, b: Zugriff) -> Bool { a === b }

        var beendet: Bool { sperre.withLock { zustand == .beendet } }
        var erteilt: Bool { sperre.withLock { zustand == .erteilt } }

        func antwort(_ erlaubt: Bool) -> Bool {
            sperre.withLock {
                guard zustand == .angefragt else { return false }
                zustand = erlaubt ? .erteilt : .beendet
                return erlaubt
            }
        }

        func abbrechen() { sperre.withLock { zustand = .beendet } }

        /// Nur den kurzen letzten Dateizugriff unter die Sperre nehmen.
        /// Bei einer Rückfrage aus dem Kopiervorgang darf derselbe Thread
        /// die Freigabe nochmals lesen.
        func verwenden<T>(bis ende: ContinuousClock.Instant, _ aktion: () throws -> T) throws -> T {
            try sperre.withLock {
                guard zustand == .erteilt, ContinuousClock.now < ende else {
                    throw Reisespeicher.Fehler.geändert
                }
                return try aktion()
            }
        }
    }

    public struct Anfrage: Equatable, Sendable {
        fileprivate let zugriff = Zugriff()
        fileprivate let id = UUID()
        fileprivate let profil: Bildprofil
        fileprivate let pfad: [Heftseite]
        fileprivate let stand: Reisezeichen
    }
    public struct Sitzung: Identifiable, Sendable {
        public let id: UUID
        public let profil: Bildprofil
        public let ende: ContinuousClock.Instant
        let stand: Reisezeichen
        fileprivate let zugriff: Zugriff

        func verwenden<T>(_ aktion: () throws -> T) throws -> T {
            try zugriff.verwenden(bis: ende, aktion)
        }

        public func gültig(für figur: Bildprofil, jetzt: ContinuousClock.Instant = .now) -> Bool {
            figur == profil && jetzt < ende && zugriff.erteilt
        }
    }

    private var offen: Anfrage?
    private var freigabe: Sitzung?
    public var sitzung: Sitzung? {
        guard let freigabe, freigabe.zugriff.erteilt else { return nil }
        return freigabe
    }
    public var pausiert: Bool { offen?.zugriff.beendet == false || sitzung != nil }

    public init() {}

    public mutating func anfordern(_ stand: Reisezeichen, pfad: [Heftseite]) -> Anfrage? {
        guard !pausiert, stand.löschauftrag == nil, pfad.isEmpty || pfad == [.lernreise] else { return nil }
        let neu = Anfrage(profil: stand.profil, pfad: pfad, stand: stand)
        offen = neu
        return neu
    }

    /// Eine verspätete Antwort darf auch keine neuere Abfrage beenden.
    public mutating func antwort(_ anfrage: Anfrage, bestätigt: Bool, aktiv: Bool,
                                 stand: Reisezeichen, pfad: [Heftseite],
                                 jetzt: ContinuousClock.Instant = .now) {
        guard offen == anfrage else { return }
        offen = nil
        let erlaubt = bestätigt && aktiv && stand.löschauftrag == nil &&
            anfrage.profil == stand.profil && anfrage.pfad == pfad && anfrage.stand == stand
        guard anfrage.zugriff.antwort(erlaubt) else { return }
        freigabe = Sitzung(id: anfrage.id, profil: stand.profil, ende: jetzt.advanced(by: .seconds(60)),
                           stand: stand, zugriff: anfrage.zugriff)
    }

    public mutating func abbrechen() {
        offen?.zugriff.abbrechen()
        freigabe?.zugriff.abbrechen()
        offen = nil
        freigabe = nil
    }
}
