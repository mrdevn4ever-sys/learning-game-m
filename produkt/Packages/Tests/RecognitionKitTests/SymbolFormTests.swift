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

    private func feld(_ punkte: [(Double, Double)], neigung: Double, rückwärts: Bool) -> StrokeInput {
        let spur = rückwärts ? Array(punkte.reversed()) : punkte
        let werte = spur.enumerated().map { i, p in
            StrokePoint(x: p.0 + neigung * (p.1 - 50), y: p.1, elapsed: Double(i) / 80)
        }
        return StrokeInput(strokes: [werte])
    }

    @Test func geneigterRingUndKleineUeberschneidungBleibenVorschlaege() {
        let null = ring(0,50,50).map { (0.66 * $0.x, $0.y) }
        let acht: [(Double, Double)] = [
            (50,50),(35,39),(24,25),(26,10),(43,0),(61,2),(74,13),(75,27),
            (63,40),(50,50),(30,63),(21,77),(28,93),(45,100),(66,96),(79,83),
            (75,68),(60,55),(50,50),(35,39)
        ]
        for rückwärts in [false, true] {
            for neigung in [-0.26, 0.26] {
                let kreis = feld(null, neigung: neigung, rückwärts: rückwärts)
                let schleife = feld(acht, neigung: neigung, rückwärts: rückwärts)
                for art in [ExpectedSymbols.digits, .digitsAndOperators] {
                    #expect(leser.suggest(kreis, expected: art) == "0")
                    #expect(leser.suggest(schleife, expected: art) == "8")
                    #expect(leser.suggest([kreis, schleife], expected: art) == "08")
                }
                var blatt = SymbolSheet()
                blatt.preview(leser.suggest(schleife, expected: .digits))
                #expect(blatt.confirmedText == nil)
                blatt.choose("3")
                blatt.confirm()
                #expect(blatt.confirmedText == "3")
            }
        }
    }

    @Test func neunMitRundemFussBrauchtEinenGeschlossenenKopf() {
        let neun: [(Double, Double)] = [
            (80,25),(74,9),(60,1),(44,0),(26,10),(19,25),(21,42),(35,54),
            (53,56),(72,47),(80,27),(79,56),(73,79),(59,95),(40,100),(22,92)
        ]
        let offen = Array(neun.dropFirst(4))
        for neigung in [-0.2, 0.0, 0.2] {
            for rückwärts in [false, true] {
                for art in [ExpectedSymbols.digits, .digitsAndOperators] {
                    let ganz = feld(neun, neigung: neigung, rückwärts: rückwärts)
                    let teil = feld(offen, neigung: neigung, rückwärts: rückwärts)
                    #expect(leser.suggest(ganz, expected: art) == "9")
                    #expect(leser.suggest(teil, expected: art) == nil)
                    #expect(leser.suggest([ganz, teil], expected: art) == nil)
                }
            }
        }
    }

    @Test func offeneBoegenUndSchraegeEckenBleibenOhneLesart() {
        let rand: [(Double, Double)] = [
            (0,0),(25,0),(55,0),(55,25),(55,50),(55,75),(55,100),
            (25,100),(0,100),(0,75),(0,50),(0,25),(0,0)
        ]
        let offen = ring(0,50,50).dropLast(3).map { (0.66 * $0.x, $0.y) }
        for spur in [rand, offen + [(-20, 4), (2, 0)]] {
            for neigung in [-0.25, 0.0, 0.25] {
                for rückwärts in [false, true] {
                    let leer = feld(spur, neigung: neigung, rückwärts: rückwärts)
                    #expect(leser.suggest(leer, expected: .digits) == nil)
                    #expect(leser.suggest(leer, expected: .digitsAndOperators) == nil)
                }
            }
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
