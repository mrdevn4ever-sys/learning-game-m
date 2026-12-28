import InputKit
import RecognitionKit
import Testing

struct SymbolReaderTests {
    private typealias Drawing = [[(Double, Double)]]
    private let reader = SymbolReader()
    private let bar: Drawing = [[(2,50),(20,49),(44,51),(63,50),(98,53)]]
    private let plus: Drawing = [[(10,49),(42,52),(90,52)],[(54,9),(52,62),(49,98)]]
    private let cross: Drawing = [[(91,15),(54,51),(23,86)],[(17,8),(62,61),(88,90)]]
    private let equal: Drawing = [[(15,28),(46,29),(96,26)],[(91,69),(68,68),(9,67)]]
    private let division: Drawing = [[(54,13)],[(98,49),(30,52),(6,50)],[(50,81),(53,79),(51,84)]]

    private func ink(_ lines: Drawing, scale: Double = 1, offset: Double = 0) -> StrokeInput {
        StrokeInput(strokes: lines.map { line in
            line.enumerated().map { i, p in
                StrokePoint(x: p.0 * scale + offset, y: p.1 * scale - offset,
                            elapsed: Double(i * i) / 120)
            }
        })
    }

    @Test func operatorsRequireTheMixedAlphabet() {
        let examples: [(Drawing, String)] = [
            (bar, "−"), (plus, "+"), (cross, "×"), (equal, "="), (division, "÷")
        ]
        for (lines, symbol) in examples {
            for order in [lines, Array(lines.reversed())] {
                for mask in 0..<(1 << order.count) {
                    let drawing: Drawing = order.enumerated().map { i, stroke in
                        mask & (1 << i) == 0 ? stroke : Array(stroke.reversed())
                    }
                    for scale in [0.37, 1.0, 1.9] {
                        let sample = ink(drawing, scale: scale, offset: scale * 137)
                        #expect(reader.suggest(sample, expected: .digitsAndOperators) == symbol)
                        #expect(reader.suggest(sample, expected: .digits) == nil)
                    }
                }
            }
        }
    }

    @Test func digitsRemainReadableInBothAlphabets() {
        let shapes: [Drawing] = [
            [[(31,0),(53,9),(63,34),(63,65),(51,94),(32,100),(11,90),(0,62),(1,30),(11,9),(31,0)]],
            [[(11,34),(45,0),(44,100)]],
            [[(1,22),(10,8),(28,0),(53,5),(61,21),(50,44),(2,97),(68,101)]],
            [[(0,14),(17,0),(40,1),(57,14),(54,33),(23,50),(50,55),(61,73),(48,94),(26,100),(2,88)]],
            [[(43,2),(0,64),(78,63)],[(54,29),(52,101)]],
            [[(59,0),(6,0),(4,46),(24,38),(47,41),(63,58),(60,82),(44,96),(22,100),(0,90)]],
            [[(53,0),(29,12),(5,40),(0,68),(8,90),(26,100),(49,94),(60,76),(57,54),(40,44),(21,44),(4,58)]],
            [[(1,0),(71,1),(18,102)],[(15,52),(66,51)]],
            [[(31,51),(5,29),(5,12),(24,1),(43,3),(54,14),(52,30),(31,51),(3,70),(4,89),(22,99),(47,98),(60,82),(52,66),(31,51)]],
            [[(60,28),(46,6),(24,0),(5,13),(1,34),(15,53),(35,54),(57,29),(56,98)]]
        ]
        for (digit, lines) in shapes.enumerated() {
            let sample = ink(lines, scale: 1.35, offset: 30)
            #expect(reader.suggest(sample, expected: .digits) == String(digit))
            #expect(reader.suggest(sample, expected: .digitsAndOperators) == String(digit))
        }
    }

    @Test func fieldOrderAndLeadingZerosSurviveCorrections() {
        let one = ink([[(31,5),(29,80)]])
        let five = ink([[(6,1),(2,44),(18,37),(44,39),(60,60),(57,85),(31,100),(1,90)],[(5,1),(59,2)]])
        let zero = ink([[(30,0),(51,11),(63,34),(62,69),(48,92),(31,100),(9,90),(0,56),(4,25),(16,5),(30,0)]])
        var fields = [one, five]
        #expect(reader.suggest(fields, expected: .digits) == "15")
        fields.swapAt(0, 1)
        #expect(reader.suggest(fields, expected: .digits) == "51")
        fields[0] = zero
        #expect(reader.suggest(fields, expected: .digits) == "01")
        fields = [one, ink(plus), five, ink(equal), zero]
        #expect(reader.suggest(fields, expected: .digitsAndOperators) == "1+5=0")
        #expect(reader.suggest(fields, expected: .digits) == nil)
        fields[1] = ink(bar)
        #expect(reader.suggest(fields, expected: .digitsAndOperators) == "1−5=0")
        #expect(reader.suggest([ink(equal), ink(cross)], expected: .digitsAndOperators) == "=×")
    }

    @Test func inkProposalAndConfirmedTextRemainIndependent() {
        let one = ink([[(19,3),(17,90)]])
        let six = ink([[(53,0),(29,12),(5,40),(0,68),(8,90),(26,100),(49,94),(60,76),(57,54),(40,44),(21,44),(4,58)]])
        var sheet = SymbolSheet()
        sheet.preview(reader.suggest(one, expected: .digitsAndOperators))
        sheet.confirm()
        sheet.add()
        sheet.preview(reader.suggest(six, expected: .digitsAndOperators))
        #expect(sheet.current.choice == "6")
        #expect(sheet.confirmedText == nil)
        sheet.choose("5")
        sheet.confirm()
        #expect(sheet.confirmedText == "15")
        #expect(reader.suggest([one, six], expected: .digitsAndOperators) == "16")
        sheet.add()
        sheet.preview(reader.suggest(ink(plus), expected: .digitsAndOperators))
        #expect(sheet.current.previewed)
        #expect(sheet.confirmedText == nil)
        sheet.confirm()
        #expect(sheet.confirmedText == "15+")
        sheet.drawingChanged(at: 2)
        sheet.preview(reader.suggest(ink([[(12,0),(97,82)]]), expected: .digitsAndOperators))
        sheet.confirm()
        #expect(sheet.current.choice == nil)
        #expect(sheet.confirmedText == nil)
        sheet.removeLast()
        #expect(sheet.confirmedText == "15")
    }

    @Test func incompleteOrUnclearFieldsNeverProducePartialText() {
        let one = ink([[(20,10),(22,94)]])
        let gaps = [ink([]), ink([[]]), ink([[(6,1)]]), ink([[(25,0),(59,92)]])]
        for alphabet in [ExpectedSymbols.digits, .digitsAndOperators] {
            #expect(reader.suggest([], expected: alphabet) == nil)
            for gap in gaps {
                for fields in [[gap], [gap, one], [one, gap], [one, gap, one]] {
                    #expect(reader.suggest(fields, expected: alphabet) == nil)
                }
            }
        }
    }

    @Test func doubtfulCrossingsBarsAndCorrectionsStayOpen() {
        let shapes: [Drawing] = [
            [[(1,1),(14,2)]],
            [[(0,0),(100,40)]],
            [[(0,0),(49,22),(100,0)]],
            [[(0,0),(100,0),(6,0),(100,0)]],
            [[(0,0),(70,0)],[(80,40),(150,40)]],
            [[(0,0),(100,0)],[(0,5),(100,5)]],
            [[(0,0),(100,0)],[(0,96),(100,96)]],
            [[(0,0),(100,0)],[(32,39),(69,39)]],
            [[(0,0),(100,17)],[(0,55),(100,38)]],
            [[(0,0),(100,0)],[(50,0),(50,90)]],
            [[(0,50),(100,50)],[(91,0),(91,100)]],
            [[(0,50),(100,50)],[(10,0),(95,100)]],
            [[(0,0),(100,74)],[(0,9),(100,95)]],
            [[(0,30),(100,70)],[(30,100),(70,0)]],
            [[(0,10),(85,95)],[(50,95),(130,10)]],
            plus + [[(3,2),(9,10)]],
            equal + [[(0,0),(98,99)]],
            bar + bar + bar
        ]
        for (index, lines) in shapes.enumerated() {
            #expect(reader.suggest(ink(lines), expected: .digitsAndOperators) == nil, "Form \(index)")
        }
    }

    @Test func gekreuzteUndBeruehrendeBalkenSindKeinGleichheitszeichen() {
        for abstand in [-2.0, 0.0, 0.5] {
            let form: Drawing = [[(0,0),(80,15),(100,9)],[(0,28),(80,15 + abstand),(100,19)]]
            for reihenfolge in [form, form.reversed().map { Array($0.reversed()) }] {
                for faktor in [0.32, 0.75, 1.0, 2.0] {
                    let feld = ink(reihenfolge, scale: faktor, offset: 227)
                    #expect(reader.suggest(feld, expected: .digitsAndOperators) == nil)
                }
            }
        }
        // Die senkrechten Wertebereiche überlappen, die schrägen
        // Geraden mit gemeinsamer Steigung bleiben aber getrennt.
        let geneigt: Drawing = [[(0,0),(100,19)],[(0,18.5),(100,37.5)]]
        #expect(reader.suggest(ink(geneigt), expected: .digitsAndOperators) == "=")
    }

    @Test func kleineBalkenSindAuchVerkleinertKeineDivisionspunkte() {
        let strich: [(Double, Double)] = [(0,35),(100,35)]
        let punkt: [(Double, Double)] = [(50,60)]
        let varianten: Drawing = [[(45,10),(55,10)], [(45,5),(55,15)], [(45,10),(55,10),(45,10)]]
        for oben in varianten {
            let form: Drawing = [strich, oben, punkt]
            for reihenfolge in [form, form.reversed().map { Array($0.reversed()) }] {
                for faktor in [0.32, 0.75, 1.0, 2.0] {
                    let feld = ink(reihenfolge, scale: faktor, offset: 227)
                    #expect(reader.suggest(feld, expected: .digitsAndOperators) == nil)
                }
            }
        }
        let balken: Drawing = [strich, [(45,10),(55,10)], [(45,60),(55,60)]]
        #expect(reader.suggest(ink(balken), expected: .digitsAndOperators) == nil)
        let punkte: Drawing = [strich, [(50,10),(51,11)], punkt]
        #expect(reader.suggest(ink(punkte), expected: .digitsAndOperators) == "÷")
    }

    @Test func onlyPairedDotsBelongToDivision() {
        let dots: Drawing = [[(51,19)],[(50,83)]]
        for lines in [dots + bar, bar + dots, [dots[0]] + bar + [dots[1]]] {
            #expect(reader.suggest(ink(lines), expected: .digitsAndOperators) == "÷")
        }
        let malformed: [Drawing] = [
            dots, [dots[0]], bar + [dots[1]], bar + dots + [dots[1]],
            [[(0,70),(200,70)],[(90,20),(110,20)],[(90,120),(110,120)]],
            bar + [[(50,82)],[(51,75)]],
            bar + [[(50,2)],[(52,57)]],
            bar + [[(13,20)],[(47,80)]],
            bar + [[(30,17),(70,27)],[(50,85)]],
            bar + [[(45,17),(55,17),(45,17),(55,17),(45,17),(55,17)],[(50,85)]]
        ]
        for lines in malformed {
            #expect(reader.suggest(ink(lines), expected: .digitsAndOperators) == nil)
        }
    }

    @Test func timestampsAreCheckedPerStrokeEvenForDots() {
        let start = StrokePoint(x: 0, y: 50, elapsed: 0)
        let end = StrokePoint(x: 100, y: 50, elapsed: 0.6)
        let lower = StrokePoint(x: 50, y: 81, elapsed: 0)
        for value in [Double.nan, .infinity, -.infinity, -0.01, 30.01] {
            let broken = StrokePoint(x: 50, y: 20, elapsed: value)
            let field = StrokeInput(strokes: [[start, end], [broken], [lower]])
            #expect(reader.suggest(field, expected: .digitsAndOperators) == nil)
        }
        let backward = StrokePoint(x: 50, y: 50, elapsed: 0.7)
        let field = StrokeInput(strokes: [[start, backward, end]])
        #expect(reader.suggest(field, expected: .digitsAndOperators) == nil)
        let late = StrokePoint(x: 100, y: 50, elapsed: 30.01)
        #expect(reader.suggest(StrokeInput(strokes: [[start, late]]), expected: .digitsAndOperators) == nil)
    }

    @Test func rejectNonfiniteCoordinatesAndExcessInk() {
        let start = StrokePoint(x: 0, y: 50, elapsed: 0)
        let end = StrokePoint(x: 100, y: 50, elapsed: 0.6)
        for v in [Double.nan, .infinity, -.infinity, 8193, -8193] {
            for invalid in [StrokePoint(x: v, y: 50, elapsed: 0.2), StrokePoint(x: 50, y: v, elapsed: 0.4)] {
                let field = StrokeInput(strokes: [[start, invalid, end]])
                #expect(reader.suggest(field, expected: .digitsAndOperators) == nil)
            }
        }
        #expect(reader.suggest(ink(plus, offset: 8200), expected: .digitsAndOperators) == nil)
        let dense = Array(repeating: start, count: 2045) + [end]
        let vertical = [StrokePoint(x: 50, y: 0, elapsed: 0), StrokePoint(x: 50, y: 100, elapsed: 0.3)]
        let valid = StrokeInput(strokes: [dense, vertical])
        let overflow = StrokeInput(strokes: [dense, vertical + [vertical[1]]])
        #expect(reader.suggest(valid, expected: .digitsAndOperators) == "+")
        #expect(reader.suggest(overflow, expected: .digitsAndOperators) == nil)
        #expect(reader.suggest(ink(bar, scale: 30), expected: .digitsAndOperators) == nil)
    }
}
