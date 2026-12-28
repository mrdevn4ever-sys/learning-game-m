import InputKit

/// Die erste Hälfte erfasst die Strichform, die zweite den Zeitpunkt an
/// derselben Stelle. Kein Zeitstempel und keine Zeichnung wird gespeichert.
enum Schriftraster {
    static let breite = 128
    static let vorlagen = DigitReader.vorlagen + rechenzeichen
    static let gewichte = vorlagen.map { spur($0.1) ?? [] }

    private static let rechenzeichen: [(String, StrokeInput)] = {
        typealias Weg = [(Int, Int)]
        let quer: Weg = [(0, 50), (100, 50)]
        let hoch: Weg = [(50, 0), (50, 100)]
        let ab: Weg = [(0, 0), (100, 100)], auf: Weg = [(0, 100), (100, 0)]
        let oben: Weg = [(0, 30), (100, 30)], unten: Weg = [(0, 70), (100, 70)]
        let formen: [(String, [Weg])] = [
            ("+", [quer, hoch]), ("+", [hoch, quer]), ("−", [quer]),
            ("×", [ab, auf]), ("×", [auf, ab]), ("=", [oben, unten]), ("=", [unten, oben]),
            ("÷", [quer, [(50, 12)], [(50, 88)]]), ("÷", [[(50, 12)], quer, [(50, 88)]])
        ]
        return formen.map { zeichen, wege in
            let striche = wege.map { weg in
                weg.enumerated().map { i, ort in
                    StrokePoint(x: Double(ort.0), y: Double(ort.1), elapsed: Double(i))
                }
            }
            return (zeichen, StrokeInput(strokes: striche))
        }
    }()

    static func spur(_ eingabe: StrokeInput) -> [Float]? {
        let linien = eingabe.strokes
        guard (1...3).contains(linien.count), let start = linien.first?.first else { return nil }
        var rest = 2048
        var links = start.x, rechts = start.x, oben = start.y, unten = start.y
        for linie in linien {
            guard let a = linie.first, linie.count <= rest else { return nil }
            rest -= linie.count
            var zeit = a.elapsed
            for p in linie {
                guard abs(p.x) <= 8192, abs(p.y) <= 8192,
                      (0...30).contains(p.elapsed), p.elapsed >= zeit else { return nil }
                links = min(links, p.x)
                rechts = max(rechts, p.x)
                oben = min(oben, p.y)
                unten = max(unten, p.y)
                zeit = p.elapsed
            }
        }
        let länge = max(rechts - links, unten - oben)
        guard (1...16384).contains(länge) else { return nil }
        let mass = 6 / länge
        var bild = [Float](repeating: 0, count: breite)
        func punkt(_ x: Double, _ y: Double, _ zeit: Double) {
            let u = (x - (links + rechts) / 2) * mass + 3.5
            let v = (y - (oben + unten) / 2) * mass + 3.5
            for j in Int(v)...(Int(v) + 1) {
                for i in Int(u)...(Int(u) + 1) {
                    let k = 8 * j + i
                    let farbe = Float((1 - abs(u - Double(i))) * (1 - abs(v - Double(j))))
                    if farbe > bild[k] {
                        bild[k] = farbe
                        bild[k + 64] = farbe * Float(0.30 * (2 * zeit - 1))
                    }
                }
            }
        }
        // PencilKit beginnt bei jedem Absetzen von vorn. Gleiche Zeitwerte
        // liefern nur die Reihenfolge. Zwischen Strichen fehlt absichtlich Tinte.
        for (index, linie) in linien.enumerated() {
            let beginn = linie[0].elapsed
            let dauer = linie[linie.count - 1].elapsed - beginn
            func phase(_ i: Int) -> Double {
                let t = dauer > 0 ? (linie[i].elapsed - beginn) / dauer
                    : Double(i) / Double(max(1, linie.count - 1))
                return (Double(index) + t) / Double(linien.count)
            }
            punkt(linie[0].x, linie[0].y, phase(0))
            for i in linie.indices.dropFirst() {
                let a = linie[i - 1], b = linie[i]
                let dx = b.x - a.x, dy = b.y - a.y
                let n = max(1, Int((3 * mass * max(abs(dx), abs(dy))).rounded(.up)))
                let alt = phase(i - 1), neu = phase(i)
                for j in 1...n {
                    let f = Double(j) / Double(n)
                    punkt(a.x + f * dx, a.y + f * dy, alt + f * (neu - alt))
                }
            }
        }
        let norm = bild.reduce(Float.zero) { $0 + $1 * $1 }.squareRoot()
        guard norm > 0 else { return nil }
        return bild.map { $0 / norm }
    }

    static func vergleich(_ spur: [Float]) -> [Float] {
        gewichte.map { vorlage in
            zip(vorlage, spur).reduce(Float.zero) { $0 + $1.0 * $1.1 }
        }
    }

    /// Skalarprodukte normierter Raster sind Ähnlichkeiten, keine
    /// Wahrscheinlichkeiten. Die zweite Sicht darf nur widersprechen.
    static func widerspruch(_ text: String, _ werte: [Float], _ art: ExpectedSymbols) -> Bool {
        guard werte.count == vorlagen.count, werte.allSatisfy({ $0.isFinite }) else { return false }
        var beste = [String: Float]()
        for ((zeichen, _), wert) in zip(vorlagen, werte) {
            guard art == .digitsAndOperators || Int(zeichen) != nil else { continue }
            beste[zeichen] = max(beste[zeichen] ?? -1, wert)
        }
        guard let eigene = beste[text], let andere = beste.values.max() else { return false }
        return andere >= 0.84 && andere - eigene >= 0.12
    }
}
