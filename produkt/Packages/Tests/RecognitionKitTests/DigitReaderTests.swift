import InputKit
import RecognitionKit
import Testing

struct DigitReaderTests {
    typealias Drawing = [[(Double, Double)]]
    private let reader = DigitReader()

    private func ink(_ lines: Drawing, scale: Double = 1) -> StrokeInput {
        StrokeInput(strokes: lines.map { line in
            line.enumerated().map { i, p in
                StrokePoint(x: 12 + scale * p.0, y: 23 + scale * p.1, elapsed: Double(i) / 60)
            }
        })
    }

    @Test func examplesAndDrawingDirection() {
        let examples: [(Int, Drawing)] = [
            (0, [[(60,50),(58,76),(42,97),(23,99),(5,84),(0,53),(6,19),(21,1),(40,2),(56,21),(60,48)]]),
            (1, [[(30,0),(33,28),(31,74),(29,100)]]),
            (1, [[(8,35),(43,3),(40,105)]]),
            (2, [[(2,17),(19,2),(38,0),(55,12),(56,35),(5,97),(64,99)]]),
            (3, [[(1,15),(18,2),(39,3),(53,14),(50,34),(24,49),(43,54),(59,71),(54,87),(37,100),(17,99),(0,89)]]),
            (4, [[(45,2),(0,68),(76,65)],[(52,32),(51,100)]]),
            (4, [[(44,0),(1,68)],[(0,67),(71,65)],[(50,33),(51,100)]]),
            (4, [[(58,100),(56,0),(2,66),(72,68)]]),
            (5, [[(63,4),(9,1),(4,41),(33,38),(54,44),(64,65),(57,87),(34,99),(8,95),(0,86)]]),
            (5, [[(10,0),(6,42),(25,36),(48,42),(60,62),(57,83),(40,98),(18,99),(2,90)],[(7,2),(59,0)]]),
            (6, [[(48,0),(19,21),(3,50),(5,82),(21,99),(45,97),(61,79),(54,51),(31,45),(8,59)]]),
            (7, [[(0,1),(65,3),(20,99)]]),
            (7, [[(0,1),(65,3),(20,99)],[(20,51),(62,50)]]),
            (8, [[(28,1),(9,7),(5,26),(30,50),(56,69),(58,86),(39,99),(19,97),(1,83),(7,67),(30,50),(54,26),(51,10),(28,1)]]),
            (9, [[(56,25),(45,5),(22,0),(4,13),(0,33),(17,54),(39,52),(57,26),(55,101)]])
        ]
        for (digit, lines) in examples {
            #expect(reader.suggest(ink(lines)) == digit, "Ziffer \(digit)")
            let reversed: Drawing = lines.reversed().map { Array($0.reversed()) }
            #expect(reader.suggest(ink(reversed, scale: 1.55)) == digit, "Rückwärts \(digit)")
        }
    }

    @Test func fehlenderAnschlussUndZickzackBleibenOffen() {
        let getrennt: [Drawing] = [
            [[(41,0),(8,51)],[(0,75),(74,75)],[(45,40),(45,100)]],
            [[(0,33),(33,0),(33,83)],[(0,100),(66,100)]],
            [[(0,0),(16,20),(0,40),(16,60),(0,80),(16,100)]]
        ]
        for form in getrennt {
            for richtung in [form, form.reversed().map { Array($0.reversed()) }] {
                for faktor in [0.4, 1.0, 2.1] {
                    let feld = ink(richtung, scale: faktor)
                    #expect(reader.suggest(feld) == nil)
                    #expect(SymbolReader().suggest(feld, expected: .digits) == nil)
                    #expect(SymbolReader().suggest(feld, expected: .digitsAndOperators) == nil)
                }
            }
        }
    }

    @Test func schmaleEinsMitFeinerSeitlicherBewegungBleibtLesbar() {
        let abweichung = [0.0, 0.75, 0.0, -0.75]
        let strich: [(Double, Double)] = (0...32).map { i in
            (13 + abweichung[i % 4], Double(i) * 1.125)
        }
        for richtung in [strich, Array(strich.reversed())] {
            for faktor in [0.75, 1.0, 2.5] {
                let feld = ink([richtung], scale: faktor)
                #expect(reader.suggest(feld) == 1)
                #expect(SymbolReader().suggest(feld, expected: .digitsAndOperators) == "1")
            }
        }
    }

    @Test func kurzeLueckenAnDerNahtSindKeineAbgesetztenStriche() {
        let vier: Drawing = [[(41,0),(5,63)],[(0,65),(74,65)],[(54,35),(54,100)]]
        let eins: Drawing = [[(0,33),(33,0),(33,97)],[(0,100),(66,100)]]
        for (zeichnung, ziffer) in [(vier, 4), (eins, 1)] {
            for masstab in [0.4, 1.0, 2.1] {
                #expect(reader.suggest(ink(zeichnung, scale: masstab)) == ziffer)
            }
        }
    }

    @Test func gapsAmbiguityAndExtraStrokes() {
        let examples: [Drawing] = [
            [[(0,0),(100,0)]],
            [[(0,100),(29,0)]],
            [[(0,0),(70,0),(70,100)]],
            [[(0,0),(0,100),(65,100)]],
            [[(0,0),(62,0),(62,100),(0,100),(0,0)]],
            [[(30,0),(60,50),(30,100),(0,50),(30,0)]],
            [[(30,0),(9,12),(0,53),(15,91),(36,100),(56,84),(61,43),(54,12)]],
            [[(0,0),(62,98)],[(0,98),(62,0)]],
            [[(32,1),(30,99)],[(0,50),(60,50)]],
            [[(0,0),(0,100)],[(52,0),(51,100)]],
            [[(0,0),(0,100)],[(10,10),(11,12)]],
            [[(0,0),(0,100),(0,0),(0,100),(0,0),(0,100),(0,0)]],
            [[(0,0),(100,100),(0,20),(80,80),(90,10),(0,60)]],
            [[(0,16),(52,0),(25,100)]],
            [[(48,0),(19,21),(3,50),(5,82),(21,99),(45,97),(61,79),(54,51),(31,45)]],
            [[(0,0),(0,17)]],
            [[(0,0),(0,3000)]]
        ]
        for (i, lines) in examples.enumerated() {
            #expect(reader.suggest(ink(lines)) == nil, "Gegenprobe \(i)")
        }
    }

    @Test func malformedInputAndLimits() {
        let a = StrokePoint(x: 0, y: 0, elapsed: 0)
        let b = StrokePoint(x: 0, y: 100, elapsed: 1)
        let bad = [Double.nan, .infinity, -.infinity, 10_000, -10_000]
        for value in bad {
            for invalid in [StrokePoint(x: value, y: 50, elapsed: 0.5),
                            StrokePoint(x: 0, y: value, elapsed: 0.5),
                            StrokePoint(x: 0, y: 50, elapsed: value)] {
                #expect(reader.suggest(StrokeInput(strokes: [[a, invalid, b]])) == nil)
            }
        }
        let strokes: [[[StrokePoint]]] = [
            [], [[]], [[a]], [[a, a]], [[a, b], []], [[b, a]],
            [[a, StrokePoint(x: 0, y: 100, elapsed: 30.01)]],
            Array(repeating: [a, b], count: 4),
            [Array(repeating: a, count: 2048) + [b]]
        ]
        for lines in strokes { #expect(reader.suggest(StrokeInput(strokes: lines)) == nil) }
        let dense = Array(repeating: a, count: 2047) + [b]
        #expect(reader.suggest(StrokeInput(strokes: [dense])) == 1)
    }
}
