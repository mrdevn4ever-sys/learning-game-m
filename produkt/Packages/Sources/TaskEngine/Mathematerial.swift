import Foundation

/// Freies Material. Die Eigenschaften beziehen sich ausschliesslich auf
/// den aktuellen Entwurf, nicht auf den Urheber oder einen Leistungsstand.
public struct Kästchenblatt: Equatable, Sendable {
    public private(set) var belegt: Set<Int> = []
    private var folge: [Set<Int>] = []
    public var kannZurück: Bool { !folge.isEmpty }
    public init() {}

    public enum Zug: Equatable, Sendable {
        case feld(Int), rechts, spiegeln, leeren, zurück
    }

    @discardableResult
    public mutating func anwenden(_ zug: Zug) -> Bool {
        var neu = belegt
        switch zug {
        case .feld(let i):
            guard (0..<64).contains(i) else { return false }
            if !neu.insert(i).inserted { neu.remove(i) }
        case .rechts:
            neu = Set(belegt.map { ($0 % 8) * 8 + (7 - $0 / 8) })
        case .spiegeln:
            neu = Set(belegt.map { ($0 / 8) * 8 + (7 - $0 % 8) })
        case .leeren:
            neu.removeAll()
        case .zurück:
            guard let alt = folge.popLast() else { return false }
            belegt = alt
            return true
        }
        if neu != belegt {
            if folge.count >= 128 { folge.removeFirst() }
            folge.append(belegt)
            belegt = neu
        }
        return true
    }

    public var rand: Int {
        belegt.reduce(0) { summe, i in
            var n = 4
            if i % 8 < 7 && belegt.contains(i + 1) { n -= 2 }
            if belegt.contains(i + 8) { n -= 2 }
            return summe + n
        }
    }
}

public struct Gartenvergleich: Equatable, Sendable {
    public struct Beet: Equatable, Sendable {
        public private(set) var breite = 3
        public private(set) var höhe = 2
        public init() {}
        @discardableResult
        public mutating func setzen(_ x: Int, _ y: Int) -> Bool {
            guard (1...10).contains(x), (1...10).contains(y) else { return false }
            breite = x
            höhe = y
            return true
        }
        public var fläche: Int { breite * höhe }
        public var umfang: Int { 2 * (breite + höhe) }
        public var rechnung: String {
            "Rand · 2 mal (\(breite) + \(höhe)) = \(umfang) m. Fläche · \(breite) mal \(höhe) = \(fläche) m²."
        }
    }

    public var a = Beet()
    public var b = Beet()
    public init() {}
    public var gegenbeispiel: Bool { a.umfang == b.umfang && a.fläche != b.fläche }
    public var zaun: Bool { gegenbeispiel && a.umfang == 20 }
    public var vergleich: String {
        if a.umfang != b.umfang {
            return "Die Ränder sind \(a.umfang) m und \(b.umfang) m lang. Vergleiche erst zwei Gärten mit gleich langem Zaun."
        }
        if !gegenbeispiel {
            let gleich = a.breite == b.breite ? "Die Seiten sind gleich gewählt." : "Die Seiten sind nur vertauscht. Stell dir eine Vierteldrehung vor."
            return gleich + " Die Flächen sind gleich gross. Ob das immer gilt, ist noch offen."
        }
        return "Beide brauchen \(a.umfang) m Zaun. Innen liegen \(a.fläche) und \(b.fläche) Quadratmeter. Dieses Paar widerlegt «immer gleich viel Fläche»."
    }

    /// Freie Suche mit Paaren, die im angezeigten Modell wirklich einstellbar sind.
    public static func paare(umfang: Int) -> [Beet] {
        var liste = [Beet]()
        for x in 1...10 {
            for y in x...10 {
                var beet = Beet()
                if beet.setzen(x, y), beet.umfang == umfang { liste.append(beet) }
            }
        }
        return liste
    }
}

public struct Sprungtabelle: Equatable, Sendable {
    public static let namen = ["A", "B", "C", "D", "E"]
    public private(set) var werte = [Int?](repeating: nil, count: 5)
    public init() {}
    @discardableResult
    public mutating func eintragen(_ text: String, bei i: Int) -> Bool {
        guard werte.indices.contains(i) else { return false }
        // Bei einer unlesbaren Änderung darf kein früherer Wert in der
        // sortierten Tabelle stehen bleiben.
        werte[i] = nil
        if text.isEmpty { return true }
        guard text.utf8.count <= 3, text.utf8.allSatisfy({ (48...57).contains($0) }),
              let n = Int(text), (0...100).contains(n) else { return false }
        werte[i] = n
        return true
    }

    public var reihenfolge: [Int]? {
        guard !werte.contains(nil) else { return nil }
        return werte.indices.sorted { i, j in
            let a = werte[i] ?? 0, b = werte[j] ?? 0
            return a == b ? i < j : a < b
        }
    }
}

public struct Spielgeld: Equatable, Sendable {
    public static let werte = [1, 2, 5, 10, 20, 50]
    public private(set) var stücke: [Int] = []
    public init() {}
    @discardableResult
    public mutating func legen(_ wert: Int) -> Bool {
        guard Self.werte.contains(wert), stücke.count < 40 else { return false }
        stücke.append(wert)
        return true
    }
    public mutating func zurück() { _ = stücke.popLast() }
    public var betrag: Int { stücke.reduce(0, +) }
}

public struct Lernuhr: Equatable, Sendable {
    public private(set) var zeit = 480
    public init() {}
    public mutating func ändern(_ minuten: Int) {
        zeit = (zeit + minuten % 1440 + 1440) % 1440
    }
    public var stunde: Int { zeit / 60 }
    public var minute: Int { zeit % 60 }
    public var kleinerZeiger: Double { Double(zeit % 720) / 2 }
    public var grosserZeiger: Double { Double(minute * 6) }
    public var text: String { "\(stunde):" + (minute < 10 ? "0" : "") + "\(minute) Uhr" }
}
