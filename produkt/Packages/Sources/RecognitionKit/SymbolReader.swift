import InputKit

/// Lokale Vorschau. Ein Feld enthält ein Zeichen, nil lässt die Wahl offen.
/// Die geometrischen Toleranzen sind Entwicklungswerte für Punkte auf dem Blatt.
public struct SymbolReader: Sendable {
    public init() {}

    public func suggest(_ input: StrokeInput, expected: ExpectedSymbols) -> String? {
        guard let marks = Self.marks(input) else { return nil }
        let (digit, erneut) = DigitReader().read(input)
        if expected == .digitsAndOperators, let symbol = Self.operation(marks, original: input) {
            // Bei zwei möglichen Lesarten bleibt auch die Vorschau offen.
            return digit == nil ? symbol : nil
        }
        if let digit { return String(digit) }
        if Self.gestapelteOvale(input) { return "8" }
        let geglaettet = StrokeInput(strokes: input.strokes.map(Self.gerade))
        if geglaettet != input {
            let eins = input.strokes.count == 2 && DigitReader().suggest(geglaettet) == 1
            if expected == .digitsAndOperators, let neu = Self.marks(geglaettet), let symbol = Self.operation(neu, original: input) {
                return eins ? nil : symbol
            }
            if eins { return "1" }
        }
        if let wert = Self.nachAbtastung(input, expected, zifferErneut: erneut) { return wert }
        guard erneut, let bogen = DigitReader().schleife(input) else { return nil }
        return String(bogen)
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

    // Nur für bislang offene Felder. Die Originalpunkte haben die Zeit-,
    // Koordinaten- und Mengengrenzen von marks bereits durchlaufen.
    private static func nachAbtastung(_ input: StrokeInput, _ expected: ExpectedSymbols,
                                     zifferErneut: Bool) -> String? {
        let linien = input.strokes.map(ergänzen)
        guard linien.reduce(0, { $0 + $1.count }) <= 2048 else { return nil }
        var lesart: String?
        if zifferErneut {
            let kurven = StrokeInput(strokes: linien.map(kurve))
            if kurven.strokes != linien {
                if let ziffer = DigitReader().suggest(kurven), ziffer != 1 || linien.count == 2 {
                    lesart = String(ziffer)
                }
                if gestapelteOvale(input, leselinien: kurven) {
                    guard lesart == nil || lesart == "8" else { return nil }
                    lesart = "8"
                }
            }
        }
        if expected == .digitsAndOperators, linien != input.strokes {
            let geraden = StrokeInput(strokes: linien.map(gerade))
            if let neu = marks(geraden), let symbol = operation(neu, original: input) {
                return lesart == nil ? symbol : nil
            }
        }
        return lesart
    }

    // Die Mittelung über die Nachbarpunkte soll auf beiden Seiten
    // vergleichbar viel Zeit erfassen. Kurze Aussetzer in einem sonst
    // regelmässigen Takt werden auf dem vorhandenen Geradensegment
    // unterteilt. Keine Verbindung über einen abgehobenen Stift hinweg.
    private static func ergänzen(_ spur: [StrokePoint]) -> [StrokePoint] {
        guard spur.count >= 12 else { return spur }
        let abstände = zip(spur, spur.dropFirst()).map { $1.elapsed - $0.elapsed }.sorted()
        let takt = abstände[abstände.count / 2]
        guard takt > 0, abstände[0] >= 0.8 * takt, let längster = abstände.last,
              längster > 1.5 * takt, längster <= 4.2 * takt else { return spur }
        var ergebnis = [spur[0]]
        for (a, b) in zip(spur, spur.dropFirst()) {
            let dauer = b.elapsed - a.elapsed
            let schritte = Int((dauer / takt).rounded())
            guard abs(dauer / takt - Double(schritte)) <= 0.2,
                  ergebnis.count + schritte <= 2048 else { return spur }
            for i in 1..<schritte {
                let f = Double(i) / Double(schritte)
                ergebnis.append(StrokePoint(x: a.x + f * (b.x - a.x),
                                            y: a.y + f * (b.y - a.y), elapsed: a.elapsed + f * dauer))
            }
            ergebnis.append(b)
        }
        return ergebnis
    }

    // Eng benachbarte Punkte einer Kurve mitteln. Anfang, Ende und
    // ausgeprägte Richtungswechsel bleiben an ihrem ursprünglichen Ort.
    private static func kurve(_ spur: [StrokePoint]) -> [StrokePoint] {
        guard spur.count >= 12 else { return spur }
        let takt = (spur[spur.count - 1].elapsed - spur[0].elapsed) / Double(spur.count - 1)
        guard takt > 0 else { return spur }
        for (a, b) in zip(spur, spur.dropFirst()) {
            guard (0.5...1.5).contains((b.elapsed - a.elapsed) / takt) else { return spur }
        }
        var neu = spur
        for i in 1..<(spur.count - 1) {
            let p = spur[i]
            let breite = min(i, spur.count - i - 1, 2)
            let gruppe = spur[(i - breite)...(i + breite)]
            let x = gruppe.reduce(0.0) { $0 + $1.x } / Double(gruppe.count)
            let y = gruppe.reduce(0.0) { $0 + $1.y } / Double(gruppe.count)
            guard abs(p.x - x) <= 2.5, abs(p.y - y) <= 2.5 else { continue }
            neu[i] = StrokePoint(x: x, y: y, elapsed: p.elapsed)
        }
        return neu
    }

    // Zwei einzeln geschriebene Schleifen dürfen sich nur in der Mitte berühren.
    // Beide müssen nach einer reinen Achsenskalierung die Ovalprüfung bestehen.
    private static func gestapelteOvale(_ input: StrokeInput, leselinien: StrokeInput? = nil) -> Bool {
        guard input.strokes.count == 2 else { return false }
        var ovale = [(x: Double, oben: Double, unten: Double, breite: Double)]()
        for (i, spur) in input.strokes.enumerated() {
            let xs = spur.map(\.x), ys = spur.map(\.y)
            guard spur.count >= 9, let links = xs.min(), let rechts = xs.max(),
                  let oben = ys.min(), let unten = ys.max() else { return false }
            let w = rechts - links, h = unten - oben
            guard (14...1100).contains(h), (0.65...1.65).contains(w/h) else { return false }
            // Grösse, Lage und Abstand der beiden Ringe bleiben auch bei
            // einer zweiten Messung an die Originalstriche gebunden.
            let oval = (leselinien?.strokes[i] ?? spur).map { p in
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

    private static func operation(_ marks: [Mark], original: StrokeInput) -> String? {
        switch marks.count {
        case 1:
            return marks[0].horizontal ? "−" : nil
        case 2:
            let a = marks[0], b = marks[1]
            guard a.straight, b.straight else { return nil }
            if a.horizontal && b.horizontal {
                guard a.formsEquals(with: b) else { return nil }
                // Auch nach dem Glätten müssen die beiden ursprünglichen
                // Spuren getrennt bleiben. Gemeinsame Neigung herausrechnen.
                let slope = (a.dy / a.dx + b.dy / b.dx) / 2
                let upper = a.y < b.y ? 0 : 1
                let pivot = a.x
                func level(_ p: StrokePoint) -> Double { p.y - slope * (p.x - pivot) }
                let lowerEdge = original.strokes[upper].reduce(-Double.infinity) { max($0, level($1)) }
                let upperEdge = original.strokes[1 - upper].reduce(Double.infinity) { min($0, level($1)) }
                return upperEdge - lowerEdge > 0.02 * max(a.length, b.length) ? "=" : nil
            }
            guard a.crossesNearMiddle(of: b) else { return nil }
            if (a.horizontal && b.vertical) || (a.vertical && b.horizontal) { return "+" }
            if a.diagonal && b.diagonal { return "×" }
            return nil
        case 3:
            guard let index = marks.firstIndex(where: { $0.horizontal }) else { return nil }
            let bar = marks[index]
            let dots = marks.indices.filter { $0 != index }
            guard bar.hasDivisionDots(marks[dots[0]], marks[dots[1]]),
                  dots.allSatisfy({ bar.compactDot(original.strokes[$0]) }) else { return nil }
            return "÷"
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

        // Die Mindestlänge für einen Rechenstrich ist absolut. Eine
        // verkleinerte Linie wird dadurch noch nicht zum Divisionspunkt.
        // Für die Form zählt die Breite relativ zum Balken. Auch ein
        // Hin- und Rückstrich kann dieselben beiden Endpunkte haben.
        func compactDot(_ points: [StrokePoint]) -> Bool {
            guard let first = points.first else { return false }
            var left = first, right = first, top = first, bottom = first
            for p in points {
                if p.x < left.x { left = p }
                if p.x > right.x { right = p }
                if p.y < top.y { top = p }
                if p.y > bottom.y { bottom = p }
            }
            let wide = right.x - left.x >= bottom.y - top.y
            let start = wide ? left : top
            let end = wide ? right : bottom
            let u = end.x - start.x, v = end.y - start.y
            let squared = u * u + v * v
            if squared <= 0.0025 * length * length { return true }
            return points.contains { p in
                abs((p.x - start.x) * v - (p.y - start.y) * u) > 0.15 * squared
            }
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
