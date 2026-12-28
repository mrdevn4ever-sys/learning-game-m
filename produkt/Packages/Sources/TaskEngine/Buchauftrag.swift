import Foundation
import Synchronization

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
    let stand: Reisezeichen?
    private let offen = Mutex(true)

    public init?(profil: Bildprofil, zweck: Zweck, sitzung: Buchfreigabe.Sitzung?,
                 jetzt: ContinuousClock.Instant = .now) {
        if case .export(let teile) = zweck, teile.isEmpty { return nil }
        if let sitzung {
            guard sitzung.gültig(für: profil, jetzt: jetzt) else { return nil }
            ende = sitzung.ende
        } else {
            // Nur das zuvor als unlesbar erkannte Journal. Eine erneute
            // Gerätefreigabe ist auch auf diesem Weg erforderlich.
            guard zweck == .beschädigt else { return nil }
            ende = jetzt.advanced(by: .seconds(60))
        }
        self.profil = profil
        self.zweck = zweck
        stand = sitzung?.stand
    }

    public func abbrechen() { offen.withLock { $0 = false } }

    /// Ausschliesslich nach der separaten Systembestätigung aufrufen.
    /// Der endgültige Dateizugriff und der Abbruch sind gegeneinander gesperrt.
    func einmal(für figur: String, zweck: Zweck, _ ausführen: () throws -> Void) throws {
        try offen.withLock { gültig in
            guard gültig, !Task.isCancelled, profil.rawValue == figur,
                  self.zweck == zweck, ContinuousClock.now < ende else {
                throw Reisespeicher.Fehler.geändert
            }
            gültig = false
            try ausführen()
        }
    }
}
