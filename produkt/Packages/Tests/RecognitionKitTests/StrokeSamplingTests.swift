import Foundation
import InputKit
import RecognitionKit
import Testing

/// Eigene synthetische Entwicklungsproben. Keine verdeckte Abnahme.
struct StrokeSamplingTests {
    private let reader = SymbolReader()
    private typealias XY = (Double, Double)

    private func stroke(_ positions: [XY]) -> [StrokePoint] {
        positions.enumerated().map { i, p in
            StrokePoint(x: p.0, y: p.1, elapsed: Double(i) / 80)
        }
    }

    // Gleichmässige Winkel, abwechselnd innen und aussen abgetastet.
    private func oval(_ offset: Double = 0) -> [StrokePoint] {
        var positions: [XY] = []
        for i in 0...80 {
            let angle = Double(i) * .pi / 40 + offset
            let d = i == 0 || i == 80 ? 0.0 : (i.isMultiple(of: 2) ? 1.0 : -1.0)
            positions.append((140 + (16 + d) * cos(angle), 90 + (25 + d) * sin(angle)))
        }
        return stroke(positions)
    }

    private func interruptedBar() -> [StrokePoint] {
        var points = [StrokePoint]()
        for i in 0...24 where !(9...11).contains(i) {
            let d = i == 0 || i == 24 ? 0.0 : (i.isMultiple(of: 2) ? -1.5 : 1.5)
            points.append(StrokePoint(x: 2 * Double(i), y: 80 + d, elapsed: Double(i) / 90))
        }
        return points
    }

    @Test func printedOneRequiresStemAndUpstrokeInBothDirections() {
        let stem: [XY] = [(-29, 37), (0, 0), (1, 100)]
        for halfWidth in [36.0, 39.0, 42.0] {
            let base: [XY] = [(-halfWidth, 100), (halfWidth, 100)]
            let left = stroke(stem), right = stroke(base)
            let forward = StrokeInput(strokes: [left, right])
            let backward = StrokeInput(strokes: [stroke(Array(base.reversed())), stroke(Array(stem.reversed()))])
            for sample in [forward, backward] {
                #expect(reader.suggest(sample, expected: .digits) == "1")
                #expect(reader.suggest(sample, expected: .digitsAndOperators) == "1")
            }
            let noUpstroke = StrokeInput(strokes: [stroke(Array(stem.dropFirst())), right])
            let detached = StrokeInput(strokes: [left, stroke([(-halfWidth, 145), (halfWidth, 145)])])
            for sample in [noUpstroke, detached] {
                #expect(reader.suggest(sample, expected: .digitsAndOperators) == nil)
            }
        }
    }

    @Test func denseOvalsPreserveSampleOrderAndRequireConfirmation() {
        for angle in [0.0, 0.53, 2.0, 3.71] {
            let points = oval(angle)
            let ink = StrokeInput(strokes: [points])
            #expect(DigitReader().suggest(ink) == nil)
            #expect(reader.suggest(ink, expected: .digits) == "0")
            #expect(reader.suggest(ink, expected: .digitsAndOperators) == "0")
            #expect(ink.strokes == [points])
            var sheet = SymbolSheet()
            sheet.preview(reader.suggest(ink, expected: .digits))
            #expect(sheet.confirmedText == nil)
            sheet.choose("6")
            #expect(sheet.confirmedText == nil)
            sheet.confirm()
            #expect(sheet.confirmedText == "6")
            sheet.drawingChanged(at: 0)
            #expect(sheet.confirmedText == nil)
        }
    }

    @Test func shortSamplingGapKeepsTheOperatorAlphabetAndFieldBoundaries() {
        let bar = interruptedBar()
        let minus = StrokeInput(strokes: [bar])
        let vertical = stroke([(24, 55), (24, 104)])
        let plus = StrokeInput(strokes: [bar, vertical])
        let zero = StrokeInput(strokes: [oval()])
        for (ink, sign) in [(minus, "−"), (plus, "+")] {
            #expect(reader.suggest(ink, expected: .digitsAndOperators) == sign)
            #expect(reader.suggest(ink, expected: .digits) == nil)
            #expect(reader.suggest([zero, ink, zero], expected: .digitsAndOperators) == "0" + sign + "0")
            #expect(reader.suggest([zero, ink, zero], expected: .digits) == nil)
        }
        let broken = StrokeInput(strokes: [Array(bar.prefix(9)), Array(bar.dropFirst(9))])
        #expect(reader.suggest(broken, expected: .digitsAndOperators) == nil)
        #expect(reader.suggest([zero, broken, zero], expected: .digitsAndOperators) == nil)
    }

    @Test func denseCornersOpenLoopsInvalidTimeAndOverdrawingStayOpen() {
        let box: [XY] = [(0, 0), (31, 0), (31, 50), (0, 50), (0, 0)]
        let diamond: [XY] = [(15, 0), (30, 25), (15, 50), (0, 25), (15, 0)]
        var bad: [[StrokePoint]] = []
        for line in [box, diamond] {
            var fine: [XY] = []
            for (a, b) in zip(line, line.dropFirst()) {
                for i in 0..<20 {
                    let f = Double(i) / 20
                    fine.append((a.0 + f * (b.0 - a.0), a.1 + f * (b.1 - a.1)))
                }
            }
            fine.append(line[0])
            bad.append(stroke(fine))
        }
        bad.append(Array(oval().dropLast(16)))
        var overwritten = interruptedBar()
        overwritten[14] = StrokePoint(x: 5, y: 80, elapsed: overwritten[14].elapsed)
        bad.append(overwritten)
        for value in [Double.nan, .infinity, -1.0, 0.01, 33.0] {
            var invalid = oval()
            invalid[32] = StrokePoint(x: invalid[32].x, y: invalid[32].y, elapsed: value)
            bad.append(invalid)
        }
        bad.append(Array(repeating: oval()[0], count: 2048) + oval())
        for points in bad {
            let ink = StrokeInput(strokes: [points])
            #expect(reader.suggest(ink, expected: .digits) == nil)
            #expect(reader.suggest(ink, expected: .digitsAndOperators) == nil)
        }
    }
}
