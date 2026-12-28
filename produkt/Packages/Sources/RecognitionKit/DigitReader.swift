import InputKit

/// Geometrische Vorschau für genau ein Ziffernfeld. Keine automatische Übernahme.
/// Koordinaten in Punkten (y nach unten), Zeit in Sekunden je Strich.
/// Die festen Toleranzen sind Entwicklungswerte, keine Wahrscheinlichkeiten.
public struct DigitReader: Sendable {
    public init() {}

    public func suggest(_ input: StrokeInput) -> Int? {
        read(input).digit
    }

    /// Eine zweite Messung darf nur einen bislang unpassenden Linienverlauf
    /// prüfen. Ungültige Eingaben und konkurrierende Lesarten bleiben offen.
    func read(_ input: StrokeInput, mitRundemFuss: Bool = false) -> (digit: Int?, canDenoise: Bool) {
        guard let ink = Self.normalise(input) else { return (nil, false) }

        // Alle mehrteiligen Ziffern im Katalog bilden eine zusammenhängende
        // Form. Bei zwei oder drei Strichen genügt ein Nachbar je Strich,
        // bei grösseren Mengen würde das keine Verbindung garantieren.
        if ink.count > 1 {
            for i in ink.indices {
                guard ink.indices.contains(where: { $0 != i && ink[i].near(ink[$0]) }) else {
                    return (nil, false)
                }
            }
        }

        // Mehrere Schreibweisen derselben Ziffer sind keine konkurrierenden Lesarten.
        var scores = Array(repeating: Double.infinity, count: 10)
        for model in Self.models where model.strokes.count == ink.count {
            let distance = model.distance(to: ink)
            scores[model.digit] = min(scores[model.digit], distance)
        }
        if mitRundemFuss && ink.count == 1 {
            scores[9] = min(scores[9], Self.neunMitRundemFuss.distance(to: ink))
        }
        guard let best = scores.indices.min(by: { scores[$0] < scores[$1] }),
              scores[best] <= 0.115 else { return (nil, true) }
        guard scores.indices.allSatisfy({ $0 == best || scores[$0] - scores[best] > 0.045 })
        else { return (nil, false) }
        return (best, false)
    }

    /// Zweite Ansicht nur für einen bislang offenen einzelnen Bogen.
    /// Neigungsvarianten bleiben an dieselben Modelle, Abstandsschranken
    /// und die ursprüngliche Strichreihenfolge gebunden.
    func schleife(_ input: StrokeInput) -> Int? {
        guard input.strokes.count == 1, let roh = input.strokes.first, roh.count >= 12,
              let linie = Self.normalise(input)?.first, (2.1...4.6).contains(linie.length),
              let links = roh.map(\.x).min(), let rechts = roh.map(\.x).max(),
              let oben = roh.map(\.y).min(), let unten = roh.map(\.y).max(),
              (0.36...0.95).contains((rechts - links) / (unten - oben)) else { return nil }
        var möglich = Set<Int>()
        for neigung in [-0.25, -0.125, 0.0, 0.125, 0.25] {
            let punkte = roh.map { p in
                StrokePoint(x: p.x + neigung * (p.y - (oben + unten) / 2), y: p.y, elapsed: p.elapsed)
            }
            if let n = read(StrokeInput(strokes: [punkte]), mitRundemFuss: true).digit { möglich.insert(n) }
        }
        if linie.schliesstAcht { möglich.insert(8) }
        guard möglich.count == 1, let n = möglich.first, [0, 6, 8, 9].contains(n) else { return nil }
        return n
    }

    private static func normalise(_ input: StrokeInput) -> [Line]? {
        let strokes = input.strokes
        guard (1...3).contains(strokes.count),
              strokes.allSatisfy({ (2...2048).contains($0.count) }),
              strokes.reduce(0, { $0 + $1.count }) <= 2048 else { return nil }

        var left = Double.infinity, right = -Double.infinity
        var top = Double.infinity, bottom = -Double.infinity
        for stroke in strokes {
            var previous = 0.0
            for p in stroke {
                guard abs(p.x) <= 8192, abs(p.y) <= 8192,
                      (previous...30).contains(p.elapsed) else { return nil }
                previous = p.elapsed
                left = min(left, p.x)
                right = max(right, p.x)
                top = min(top, p.y)
                bottom = max(bottom, p.y)
            }
        }

        let height = bottom - top
        guard (18...2048).contains(height), right - left <= 1.05 * height else { return nil }
        let centre = (left + right) / 2
        var ink = [Line]()
        for stroke in strokes {
            let points = stroke.map { Point(x: ($0.x - centre) / height, y: ($0.y - top) / height) }
            guard let line = Line(points) else { return nil }
            ink.append(line)
        }
        return ink
    }

    private struct Point: Sendable {
        let x, y: Double

        func distance(to p: Self) -> Double {
            let dx = p.x - x, dy = p.y - y
            return (dx * dx + dy * dy).squareRoot()
        }
    }

    /// Gleiche Abstände entlang der Linie verhindern, dass langsame Abschnitte
    /// mit vielen Messpunkten die restliche Form überstimmen.
    private struct Line: Sendable {
        let samples: [Point]
        let length: Double
        let endGap: Double

        init?(_ points: [Point]) {
            guard let first = points.first, let last = points.last else { return nil }
            var distances = [0.0]
            var total = 0.0
            for (a, b) in zip(points, points.dropFirst()) {
                total += a.distance(to: b)
                distances.append(total)
            }
            guard (0.14...5.0).contains(total) else { return nil }
            length = total
            endGap = first.distance(to: last)
            var result = [first]
            var index = 1
            for i in 1..<32 {
                let target = total * Double(i) / 32
                while distances[index] < target { index += 1 }
                let a = points[index - 1], b = points[index]
                let fraction = (target - distances[index - 1]) / (distances[index] - distances[index - 1])
                result.append(Point(x: a.x + fraction * (b.x - a.x), y: a.y + fraction * (b.y - a.y)))
            }
            samples = result + [last]
        }

        // Ein Rechteck oder eine Raute kann einer ovalen Linie im Mittel
        // nahe kommen. Auch die einzelnen Radien müssen zum Oval passen.
        var isOval: Bool {
            let radius = samples.map { abs($0.x) }.max() ?? 0
            guard radius >= 0.20 else { return false }
            return samples.allSatisfy { point in
                let x = point.x / radius, y = 2 * point.y - 1
                return (0.66...1.30).contains(x * x + y * y)
            }
        }

        func near(_ other: Line) -> Bool {
            samples.contains { a in
                other.samples.contains { a.distance(to: $0) <= 0.115 }
            }
        }

        // Der letzte Strich einer Acht kann ein kurzes Stück des
        // Anfangs nachfahren. Beide Enden müssen auf der Gegenspur im
        // mittleren Bereich liegen. Ein frei auslaufendes Ende bleibt offen.
        var schliesstAcht: Bool {
            let a = samples[0], b = samples[32]
            guard (2.45...4.6).contains(length), (0.10...0.29).contains(endGap),
                  abs(a.y - 0.5) < 0.15, abs(b.y - 0.5) < 0.15,
                  abs(a.x) < 0.23, abs(b.x) < 0.23 else { return false }
            for n in 1...3 {
                guard a.distance(to: samples[32 - n]) <= 0.085,
                      b.distance(to: samples[n]) <= 0.085 else { continue }
                let abdeckung = (0...n).allSatisfy {
                    samples[$0].distance(to: samples[32 - n + $0]) <= 0.085
                }
                guard abdeckung else { continue }
                for rest in [samples.dropLast(n), samples.dropFirst(n)] {
                    for neigung in [0.0, -0.20, 0.20] {
                        let punkte = rest.enumerated().map { i, p in
                            StrokePoint(x: 100 * (p.x + neigung * (p.y - 0.5)),
                                        y: 100 * p.y, elapsed: Double(i) / 100)
                        }
                        if DigitReader().suggest(StrokeInput(strokes: [punkte])) == 8 { return true }
                    }
                }
            }
            return false
        }

        var hasLoopAtEnd: Bool {
            // Bei einer Sechs oder Neun trifft ein Ende die eigene Linie.
            (7...19).contains { i in
                samples[i].distance(to: samples[32]) < 0.13 ||
                samples[32 - i].distance(to: samples[0]) < 0.13
            }
        }

        func distance(to ink: Line) -> Double {
            let closed = endGap < 0.01
            if closed && ink.endGap > 0.12 { return .infinity }
            if !closed && abs(endGap - ink.endGap) > 0.25 { return .infinity }
            let ratio = ink.length / length
            guard (0.68...1.38).contains(ratio) else { return .infinity }

            // Geschlossene Formen dürfen an jeder Stelle beginnen.
            let count = closed ? 32 : 33
            var best = Double.infinity
            for offset in 0..<(closed ? 32 : 1) {
                for reverse in [false, true] {
                    var sum = 0.0, worst = 0.0
                    for i in 0..<count {
                        let j = (offset + (reverse ? count - 1 - i : i)) % count
                        let d = samples[i].distance(to: ink.samples[j])
                        sum += d * d
                        worst = max(worst, d)
                    }
                    let rms = (sum / Double(count)).squareRoot()
                    best = min(best, max(rms, worst * 0.53) + abs(ratio - 1) * 0.08)
                }
            }
            return best
        }
    }

    private struct Model: Sendable {
        let digit: Int
        let strokes: [Line]

        /// Eigene Stützpunkte auf einem Raster von 100 Einheiten Höhe.
        init(_ digit: Int, _ lines: [(Int, Int)]...) {
            self.digit = digit
            strokes = lines.map { line in
                Line(line.map { Point(x: Double($0.0) / 100, y: Double($0.1) / 100) })!
            }
        }

        func distance(to ink: [Line]) -> Double {
            if digit == 0 && !ink[0].isOval { return .infinity }
            if (digit == 6 || digit == 9) && !ink[0].hasLoopAtEnd { return .infinity }
            if digit == 1 && strokes[0].samples.allSatisfy({ $0.x == 0 }) {
                // Die einfache Eins ohne Aufstrich muss fast senkrecht sein.
                // Ein enges Zickzack hat ebenfalls wenig Gesamtbreite,
                // legt aber seitlich einen langen Weg zurück.
                let samples = ink[0].samples
                guard samples.allSatisfy({ abs($0.x) <= 0.09 }) else { return .infinity }
                // Zwei versetzte Messreihen mit je doppeltem Abstand.
                // Dadurch zählt ein Zittern von einem Abtastpunkt zum
                // nächsten weniger, ein mehrfacher Knick bleibt sichtbar.
                let sideways = zip(samples, samples.dropFirst(2)).reduce(0.0) { result, pair in
                    result + abs(pair.0.x - pair.1.x) / 2
                }
                guard sideways <= 0.52 else { return .infinity }
            }
            // Auch der am wenigsten passende Strich muss zur Ziffer gehören.
            // Höchstens drei Striche, also maximal sechs Reihenfolgen.
            switch ink.count {
            case 1:
                return strokes[0].distance(to: ink[0])
            case 2:
                return min(
                    max(strokes[0].distance(to: ink[0]), strokes[1].distance(to: ink[1])),
                    max(strokes[0].distance(to: ink[1]), strokes[1].distance(to: ink[0]))
                )
            case 3:
                var best = Double.infinity
                for i in ink.indices {
                    for j in ink.indices where i != j {
                        best = min(best, max(strokes[0].distance(to: ink[i]),
                                             strokes[1].distance(to: ink[j]),
                                             strokes[2].distance(to: ink[3 - i - j])))
                    }
                }
                return best
            default: return .infinity
            }
        }
    }

    // Der Abstrich läuft als Bogen nach links aus. Nur als zusätzliche
    // Schreibweise der zweiten Ansicht, mit derselben Schleifenprüfung.
    private static let neunMitRundemFuss = Model(9, [
        (29,23),(25,10),(13,2),(-2,0),(-18,6),(-28,21),(-29,36),(-20,50),
        (-4,56),(12,52),(25,40),(29,24),(29,51),(26,71),(16,89),(0,99),(-16,100),(-28,93)
    ])

    // Eigene offene Stützpunkte für den Rastervergleich. Keine Inhalte
    // aus den getrennten Bewegungsproben oder aus Kinderprofilen.
    static var vorlagen: [(String, StrokeInput)] {
        (models + schulschrift + [neunMitRundemFuss]).map { form in
            let spuren = form.strokes.map { linie in
                linie.samples.enumerated().map { index, punkt in
                    StrokePoint(x: 100 * punkt.x, y: 100 * punkt.y, elapsed: Double(index) / 32)
                }
            }
            return (String(form.digit), StrokeInput(strokes: spuren))
        }
    }

    // Eigene weitere Formen für die zweite Sicht. Die gewohnten
    // Abstandsschranken gelten auch für diese zusätzlichen Linien.
    private static let schulschrift = [
        // Offene Vier mit fast senkrechter erster Linie und höherem Stamm.
        Model(4, [(-16,0),(-36,62),(36,62)], [(16,14),(16,100)]),
        Model(4, [(-21,0),(-34,68),(34,68)], [(12,21),(12,100)]),
        // Fünf mit abgesetztem Dach und tiefer reichendem Abstrich.
        Model(5, [(-17,0),(-30,48),(-14,42),(4,41),(21,47),(29,61),(26,81),(13,96),
                  (-4,100),(-20,95),(-30,86)], [(-18,0),(30,0)]),
        // Sieben mit kleinem Anstrich und gebogenem Fuss, mit und ohne Querbalken.
        Model(7, [(-31,16),(-31,0),(31,0),(9,32),(-8,65),(-15,100)], [(-22,50),(22,50)]),
        Model(7, [(-31,16),(-31,0),(31,0),(9,32),(-8,65),(-15,100)]),
        // Ein ovaler Kopf und ein separater, leicht geneigter Abstrich.
        // Nur Rasterhilfe. Die Geometrie prüft beide Teile in Schreibformen.
        Model(9, [(30,30),(24,12),(7,0),(-10,2),(-24,14),(-30,32),(-24,50),
                  (-9,59),(10,58),(25,46),(30,30)], [(30,5),(18,100)])
    ]

    static func druckschrift(_ eingabe: StrokeInput) -> String? {
        guard let linien = normalise(eingabe), linien.count <= 2 else { return nil }
        if linien.count == 2 && !linien[0].near(linien[1]) { return nil }
        var werte: [Int: Double] = [:]
        for form in schulschrift where form.digit != 9 && form.strokes.count == linien.count {
            werte[form.digit] = min(werte[form.digit] ?? .infinity, form.distance(to: linien))
        }
        guard let erste = werte.min(by: { $0.value < $1.value }), erste.value <= 0.115,
              werte.allSatisfy({ $0.key == erste.key || $0.value - erste.value > 0.045 })
        else { return nil }
        return String(erste.key)
    }

    private static let models = [
        Model(0, [(0,0),(18,7),(30,24),(33,50),(29,77),(17,94),(0,100),(-18,94),(-30,75),(-33,50),(-30,25),(-18,6),(0,0)]),
        Model(1, [(0,0),(0,100)]),
        Model(1, [(-19,32),(19,0),(19,100)]),
        Model(1, [(-26,32),(5,0),(5,100)], [(-23,100),(26,100)]),
        // Druckschrift mit mittigem Stamm, Aufstrich und breitem Standfuss.
        Model(1, [(-33,33),(0,0),(0,100)], [(-33,100),(33,100)]),
        Model(2, [(-33,23),(-25,8),(-8,0),(12,2),(27,14),(28,31),(16,49),(-33,100),(33,100)]),
        Model(3, [(-30,13),(-12,1),(11,0),(26,12),(26,29),(13,43),(-7,48),(14,50),(29,63),(30,81),(15,96),(-7,100),(-30,89)]),
        Model(4, [(4,0),(-37,64),(37,64)], [(16,32),(16,100)]),
        Model(4, [(16,0),(-36,65),(36,65)], [(16,0),(16,100)]),
        Model(4, [(16,100),(16,0),(-36,65),(36,65)]),
        Model(4, [(4,0),(-37,64)], [(-37,64),(37,64)], [(16,32),(16,100)]),
        Model(5, [(30,0),(-24,0),(-29,44),(-9,37),(12,39),(29,54),(31,74),(19,92),(-4,100),(-31,89)]),
        Model(5, [(-24,0),(-29,44),(-9,37),(12,39),(29,54),(31,74),(19,92),(-4,100),(-31,89)], [(-24,0),(30,0)]),
        Model(6, [(23,0),(-3,13),(-25,38),(-31,68),(-24,90),(-6,100),(15,96),(30,80),(29,58),(15,45),(-6,44),(-28,58)]),
        Model(7, [(-34,0),(34,0),(-16,100)]),
        Model(7, [(-34,0),(34,0),(-16,100)], [(-16,50),(31,50)]),
        Model(8, [(0,49),(-25,30),(-26,14),(-13,2),(6,0),(23,10),(25,26),(0,49),(-27,67),(-30,85),(-14,99),(9,100),(28,88),(30,71),(0,49)]),
        Model(9, [(29,30),(17,6),(-5,0),(-24,10),(-31,28),(-23,49),(-2,56),(19,49),(29,30),(23,66),(5,89),(-15,100)]),
        Model(9, [(28,26),(15,4),(-6,0),(-25,10),(-30,29),(-20,49),(0,54),(23,42),(28,26),(28,100)])
    ]
}
