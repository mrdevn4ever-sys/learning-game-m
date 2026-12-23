import InputKit

/// Lokale Vorschau. Ein Feld enthält ein Zeichen, nil lässt die Wahl offen.
/// Die geometrischen Toleranzen sind Entwicklungswerte für Punkte auf dem Blatt.
public struct SymbolReader: Sendable {
    public init() {}

    public func suggest(_ input: StrokeInput, expected: ExpectedSymbols) -> String? {
        guard let marks = Self.marks(input) else { return nil }
        let digit = DigitReader().suggest(input)
        if expected == .digitsAndOperators, let symbol = Self.operation(marks) {
            // Bei zwei möglichen Lesarten bleibt auch die Vorschau offen.
            return digit == nil ? symbol : nil
        }
        if let digit { return String(digit) }
        if Self.gestapelteOvale(input) { return "8" }
        let geglaettet = StrokeInput(strokes: input.strokes.map(Self.gerade))
        guard geglaettet != input else { return nil }
        // Der Aufstrich und der Fuss müssen weiterhin zur bisherigen Eins passen.
        let eins = input.strokes.count == 2 && DigitReader().suggest(geglaettet) == 1
        if expected == .digitsAndOperators, let neu = Self.marks(geglaettet), let symbol = Self.operation(neu) {
            return eins ? nil : symbol
        }
        return eins ? "1" : nil
    }

    /// Kein Überspringen von Lücken und keine Zahlenumwandlung, auch bei führenden Nullen.
    public func suggest(_ fields: [StrokeInput], expected: ExpectedSymbols) -> String? {
        guard !fields.isEmpty else { return nil }
        var text = ""
        for field in fields {
            guard let symbol = suggest(field, expected: expected) else { return nil }
            text += symbol
        }
        return text
    }

    // Zwei einzeln geschriebene Schleifen dürfen sich nur in der Mitte berühren.
    // Beide müssen nach einer reinen Achsenskalierung die Ovalprüfung bestehen.
    private static func gestapelteOvale(_ input: StrokeInput) -> Bool {
        guard input.strokes.count == 2 else { return false }
        var ovale = [(x: Double, oben: Double, unten: Double, breite: Double)]()
        for spur in input.strokes {
            let xs = spur.map(\.x), ys = spur.map(\.y)
            guard spur.count >= 9, let links = xs.min(), let rechts = xs.max(),
                  let oben = ys.min(), let unten = ys.max() else { return false }
            let w = rechts - links, h = unten - oben
            guard (14...1100).contains(h), (0.65...1.65).contains(w/h) else { return false }
            let oval = spur.map { p in
                StrokePoint(x: 66 * (p.x - links) / w, y: 100 * (p.y - oben) / h, elapsed: p.elapsed)
            }
            guard DigitReader().suggest(StrokeInput(strokes: [oval])) == 0 else { return false }
            ovale.append(((links + rechts) / 2, oben, unten, w))
        }
        ovale.sort { $0.oben < $1.oben }
        let a = ovale[0], b = ovale[1]
        let h = b.unten - a.oben
        return h <= 2048 && (-0.04...0.08).contains((a.unten - b.oben) / h) &&
            abs(a.x - b.x) <= 0.12 * h && (0.55...1.38).contains(a.breite / b.breite) &&
            (0.56...1.40).contains((a.unten - a.oben) / (b.unten - b.oben))
    }

    // Nur dichte, fast gerade Spuren glätten. Die Endpunkte bleiben unverändert.
    private static func gerade(_ spur: [StrokePoint]) -> [StrokePoint] {
        guard spur.count >= 12, let a = spur.first, let b = spur.last else { return spur }
        let dx = b.x - a.x, dy = b.y - a.y
        let laenge = (dx*dx + dy*dy).squareRoot()
        guard (18...130).contains(laenge) else { return spur }
        var maximum = 0.0
        var neu = spur
        for i in spur.indices {
            let p = spur[i]
            let lage = ((p.x - a.x) * dx + (p.y - a.y) * dy) / laenge
            guard lage >= maximum - 3, abs((p.x-a.x)*dy - (p.y-a.y)*dx) <= 3.5 * laenge else { return spur }
            maximum = max(maximum, lage)
            guard i > 0, i < spur.count - 1 else { continue }
            let gruppe = spur[max(0,i-2)...min(spur.count-1,i+2)]
            let x = gruppe.reduce(0.0) { $0 + $1.x } / Double(gruppe.count)
            let y = gruppe.reduce(0.0) { $0 + $1.y } / Double(gruppe.count)
            guard abs(p.x - x) <= 2.5, abs(p.y - y) <= 2.5 else { return spur }
            neu[i] = StrokePoint(x: x, y: y, elapsed: p.elapsed)
        }
        return neu
    }

    private static func marks(_ input: StrokeInput) -> [Mark]? {
        guard (1...3).contains(input.strokes.count) else { return nil }
        var remaining = 2048
        var marks = [Mark]()
        for points in input.strokes {
            guard points.count <= remaining, let mark = Mark(points) else { return nil }
            remaining -= points.count
            marks.append(mark)
        }

        return marks
    }

    private static func operation(_ marks: [Mark]) -> String? {
        switch marks.count {
        case 1:
            return marks[0].horizontal ? "−" : nil
        case 2:
            let a = marks[0], b = marks[1]
            guard a.straight, b.straight else { return nil }
            if a.horizontal && b.horizontal {
                return a.formsEquals(with: b) ? "=" : nil
            }
            guard a.crossesNearMiddle(of: b) else { return nil }
            if (a.horizontal && b.vertical) || (a.vertical && b.horizontal) { return "+" }
            if a.diagonal && b.diagonal { return "×" }
            return nil
        case 3:
            guard let index = marks.firstIndex(where: { $0.horizontal }) else { return nil }
            var marks = marks
            let bar = marks.remove(at: index)
            return bar.hasDivisionDots(marks[0], marks[1]) ? "÷" : nil
        default:
            return nil
        }
    }

    private struct Mark {
        let x, y: Double
        let dx, dy: Double
        let length, span, travel: Double
        let straight: Bool

        init?(_ points: [StrokePoint]) {
            guard let first = points.first, let last = points.last else { return nil }
            var left = first.x, right = first.x, top = first.y, bottom = first.y
            var previous = first
            var path = 0.0
            for point in points {
                // PencilKit misst die Zeit ab Beginn des jeweiligen Strichs.
                guard abs(point.x) <= 8192, abs(point.y) <= 8192,
                      (0...30).contains(point.elapsed), point.elapsed >= previous.elapsed
                else { return nil }
                left = min(left, point.x)
                right = max(right, point.x)
                top = min(top, point.y)
                bottom = max(bottom, point.y)
                let u = point.x - previous.x, v = point.y - previous.y
                path += (u * u + v * v).squareRoot()
                previous = point
            }

            let u = last.x - first.x, v = last.y - first.y
            let distance = (u * u + v * v).squareRoot()
            // Hin- und Herfahren sowie Bögen nicht auf ihre Endpunkte reduzieren.
            let isLine = (18...2048).contains(distance) && path <= 1.20 * distance &&
                points.allSatisfy { p in
                    abs((p.x - first.x) * v - (p.y - first.y) * u) <= 0.08 * distance * distance
                }
            straight = isLine
            dx = u
            dy = v
            length = distance
            travel = path
            span = max(right - left, bottom - top)
            x = isLine ? (first.x + last.x) / 2 : (left + right) / 2
            y = isLine ? (first.y + last.y) / 2 : (top + bottom) / 2
        }

        var horizontal: Bool { straight && abs(dy) <= 0.20 * abs(dx) }
        var vertical: Bool { straight && abs(dx) <= 0.20 * abs(dy) }
        var diagonal: Bool { straight && min(abs(dx), abs(dy)) >= 0.60 * max(abs(dx), abs(dy)) }

        func formsEquals(with other: Mark) -> Bool {
            let width = max(length, other.length)
            return min(length, other.length) >= 0.68 * width &&
                abs(dy / dx - other.dy / other.dx) <= 0.18 &&
                abs(other.x - x) <= 0.20 * width &&
                (0.18...0.75).contains(abs(other.y - y) / width)
        }

        func crossesNearMiddle(of other: Mark) -> Bool {
            let area = abs(dx * other.dy - dy * other.dx)
            guard area >= 0.85 * length * other.length,
                  min(length, other.length) >= 0.55 * max(length, other.length) else { return false }
            // Schnittpunkt in der mittleren Hälfte beider Strecken, unabhängig von der Strichrichtung.
            let u = other.x - x, v = other.y - y
            return abs(u * other.dy - v * other.dx) <= 0.25 * area &&
                abs(u * dy - v * dx) <= 0.25 * area
        }

        func hasDivisionDots(_ a: Mark, _ b: Mark) -> Bool {
            for dot in [a, b] {
                guard !dot.straight, dot.span <= 0.13 * length, dot.travel <= 0.42 * length,
                      abs(dot.x - x) <= 0.15 * length,
                      (0.16...0.65).contains(abs(dot.y - y) / length) else { return false }
            }
            return (a.y - y) * (b.y - y) < 0 &&
                abs((a.y - y) + (b.y - y)) <= 0.20 * length &&
                abs(a.x - b.x) <= 0.16 * length
        }
    }
}
