/// Legematerial ohne Anbindung an Antworten. Beim Bündeln und Entbündeln
/// ändert sich die Zahl der dargestellten Punkte nie.
public struct Punktefeld: Sendable {
    public private(set) var einer = Set<Int>()
    public private(set) var zehner = 0

    public init() {}

    public var wert: Int { zehner * 10 + einer.count }
    public var kannBündeln: Bool { einer.count >= 10 && zehner < 10 }
    public var kannAuflösen: Bool { zehner > 0 && einer.count <= 10 }

    public mutating func tippen(_ index: Int) {
        guard (0..<20).contains(index) else { return }
        if !einer.insert(index).inserted { einer.remove(index) }
    }
    public mutating func setzen(_ anzahl: Int) {
        guard (0...10).contains(anzahl) else { return }
        zehner = anzahl
    }
    public mutating func bündeln() {
        guard kannBündeln else { return }
        einer.subtract(einer.sorted().suffix(10))
        zehner += 1
    }
    public mutating func auflösen() {
        guard kannAuflösen else { return }
        let frei = (0..<20).filter { !einer.contains($0) }
        einer.formUnion(frei.prefix(10))
        zehner -= 1
    }
}
