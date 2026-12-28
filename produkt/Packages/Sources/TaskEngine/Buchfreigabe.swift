import Foundation

/// Einmalige Freigabe zum Lesen für eine Figur und den Einstieg, an dem
/// die Systemabfrage begann. Kein Code, kein persistierter Freigabestatus.
public struct Buchfreigabe: Sendable {
    public struct Anfrage: Equatable, Sendable {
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

        public func gültig(für figur: Bildprofil, jetzt: ContinuousClock.Instant = .now) -> Bool {
            figur == profil && jetzt < ende
        }
    }

    private var offen: Anfrage?
    public private(set) var sitzung: Sitzung?
    public var pausiert: Bool { offen != nil || sitzung != nil }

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
        guard bestätigt, aktiv, stand.löschauftrag == nil,
              anfrage.profil == stand.profil, anfrage.pfad == pfad, anfrage.stand == stand else { return }
        sitzung = Sitzung(id: anfrage.id, profil: stand.profil, ende: jetzt.advanced(by: .seconds(60)), stand: stand)
    }

    public mutating func abbrechen() {
        offen = nil
        sitzung = nil
    }
}
