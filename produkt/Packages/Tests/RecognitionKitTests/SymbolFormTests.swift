import InputKit
import RecognitionKit
import Testing

struct SymbolFormTests {
    private let leser = SymbolReader()

    private func ring(_ x: Double, _ y: Double, _ r: Double) -> [StrokePoint] {
        let rand: [(Double,Double)] = [
            (1,0), (0.88,0.5), (0.5,0.86), (0,1), (-0.5,0.86), (-0.86,0.5),
            (-1,0), (-0.87,-0.5), (-0.5,-0.87), (0,-1), (0.5,-0.87), (0.87,-0.5), (1,0)
        ]
        return rand.enumerated().map { i, p in
            StrokePoint(x: x + r*p.0, y: y + r*p.1, elapsed: Double(i)/50)
        }
    }

    @Test func stackedClosedLoopsAreOneEightInEitherOrder() {
        let oben = ring(41,23,21), unten = ring(40,69,26)
        for striche in [[oben,unten],[unten,oben]] {
            let feld = StrokeInput(strokes: striche)
            #expect(DigitReader().suggest(feld) == nil)
            #expect(leser.suggest(feld, expected: .digits) == "8")
            #expect(leser.suggest(feld, expected: .digitsAndOperators) == "8")
        }
    }

    @Test func detachedOverlappingClippedAndInvalidLoopsStayOpen() {
        let oben = ring(41,23,21)
        for unten in [ring(41,23,21), ring(98,24,21), ring(41,94,22), ring(66,69,26),
                      ring(41,49,21), ring(41,45,3), Array(ring(40,69,26).dropLast(2)),
                      Array(ring(40,69,26).reversed())] {
            let feld = StrokeInput(strokes: [oben,unten])
            #expect(leser.suggest(feld, expected: .digitsAndOperators) == nil)
        }
    }

    private func quer(_ amplitude: Double) -> [StrokePoint] {
        (0...24).map { i in
            let schwankung = (i == 0 || i == 24) ? 0 : (i.isMultiple(of: 2) ? amplitude : -amplitude)
            return StrokePoint(x: Double(i)+8, y: 20+schwankung, elapsed: Double(i)/60)
        }
    }

    @Test func fineJitterCanBeSmoothedWithoutOpeningTheDigitAlphabet() {
        let feld = StrokeInput(strokes: [quer(0.9)])
        #expect(leser.suggest(feld, expected: .digitsAndOperators) == "−")
        #expect(leser.suggest(feld, expected: .digits) == nil)
        let senkrecht = [StrokePoint(x: 20, y: 8, elapsed: 0), StrokePoint(x: 20, y: 32, elapsed: 0.3)]
        let kreuz = StrokeInput(strokes: [quer(0.9), senkrecht])
        #expect(leser.suggest(kreuz, expected: .digitsAndOperators) == "+")
    }

    @Test func oneNeedsItsUpstrokeEvenWhenTheFootIsSmoothed() {
        let fuss = quer(0.9).map { StrokePoint(x: $0.x, y: $0.y + 20, elapsed: $0.elapsed) }
        let linie = [StrokePoint(x: 8, y: 12, elapsed: 0), StrokePoint(x: 22, y: 0, elapsed: 0.1),
                     StrokePoint(x: 22, y: 40, elapsed: 0.4)]
        let eins = StrokeInput(strokes: [linie, fuss])
        #expect(DigitReader().suggest(eins) == nil)
        #expect(leser.suggest(eins, expected: .digits) == "1")
        #expect(leser.suggest(StrokeInput(strokes: [Array(linie.dropFirst()), fuss]), expected: .digits) == nil)
    }

    @Test func zigzagsOverdrawingAndTimingErrorsCannotBeSmoothedAway() {
        var zeit = quer(0.9)
        zeit[12] = StrokePoint(x: 20, y: 20, elapsed: 0)
        var rueckweg = quer(0.9)
        rueckweg[12] = StrokePoint(x: 12, y: 20, elapsed: 0.2)
        for spur in [zeit, rueckweg, quer(4.1)] {
            #expect(leser.suggest(StrokeInput(strokes: [spur]), expected: .digitsAndOperators) == nil)
        }
    }
}
