import Foundation

/// Flüchtige Striche auf einem freien Blatt. Ohne Aufgabenbezug, Erkennung
/// oder Journal. Nur die Zeichenfläche der aktuellen Fassung darf schreiben.
public struct FreieSkizze<Strich> {
    public private(set) var fassung = UUID()
    public private(set) var striche: [Strich] = []
    private var entfernt: [Strich] = []

    public init() {}

    /// Beim Öffnen zählen die einzelnen sichtbaren Striche. Verworfene
    /// Striche und Meldungen der vorigen Fläche gehören nicht zum Blatt.
    public init(striche: [Strich]) {
        self.striche = striche
    }

    public enum Richtung { case zurück, vor }

    /// Eine noch sichtbare Taste darf keine andere Blattfassung ändern.
    @discardableResult
    public mutating func berichtigen(_ richtung: Richtung, von quelle: UUID, erlaubt: Bool) -> Bool {
        guard erlaubt, quelle == fassung else { return false }
        switch richtung {
        case .zurück: return zurück()
        case .vor: return vor()
        }
    }

    public var kannZurück: Bool { !striche.isEmpty }
    public var kannVor: Bool { !entfernt.isEmpty }
    public var beschreibung: String {
        switch striche.count {
        case 0: "Leeres Blatt"
        case 1: "1 Strich"
        default: "\(striche.count) Striche"
        }
    }

    /// Der Aufrufer meldet nur tatsächliche Änderungen. Eine laufende
    /// Geste darf von derselben Zeichenfläche mehrfach gemeldet werden.
    @discardableResult
    public mutating func zeichnen(_ neu: [Strich], von quelle: UUID, erlaubt: Bool) -> Bool {
        guard erlaubt, quelle == fassung else { return false }
        striche = neu
        entfernt.removeAll()
        return true
    }

    @discardableResult
    public mutating func zurück() -> Bool {
        guard let letzter = striche.popLast() else { return false }
        entfernt.append(letzter)
        wechseln()
        return true
    }

    @discardableResult
    public mutating func vor() -> Bool {
        guard let letzter = entfernt.popLast() else { return false }
        striche.append(letzter)
        wechseln()
        return true
    }

    /// Auch beim Schliessen der Zeichenfläche keine verspäteten
    /// Änderungen der vorherigen Ansicht übernehmen.
    public mutating func wechseln() {
        fassung = UUID()
    }
}
