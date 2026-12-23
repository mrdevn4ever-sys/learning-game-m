import InputKit

/// Lokale Vorschau. Ein Feld enthält ein Zeichen, nil lässt die Wahl offen.
/// Die geometrischen Toleranzen sind Entwicklungswerte für Punkte auf dem Blatt.
public struct SymbolReader: Sendable {
    public init() {}

    public func suggest(_ input: StrokeInput, expected: ExpectedSymbols) -> String? {
        let digit = DigitReader().suggest(input)
        if expected == .digitsAndOperators, let symbol = Self.operation(input) {
            // Bei zwei möglichen Lesarten bleibt auch die Vorschau offen.
            return digit == nil ? symbol : nil
        }
        return digit.map(String.init)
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

    private static func operation(_ input: StrokeInput) -> String? {
        guard (1...3).contains(input.strokes.count) else { return nil }
        var remaining = 2048
        var marks = [Mark]()
        for points in input.strokes {
            guard points.count <= remaining, let mark = Mark(points) else { return nil }
            remaining -= points.count
            marks.append(mark)
        }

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
