import InputKit
import RecognitionKit
import Testing

@Suite
@MainActor
struct UnterbruchTests {
    private func linie(_ x: Double, _ y: Double, _ bisX: Double, _ bisY: Double,
                       punkte: Int = 30) -> [StrokePoint] {
        (0..<punkte).map { i in
            let anteil = Double(i) / Double(punkte - 1)
            return StrokePoint(x: x + (bisX - x) * anteil, y: y + (bisY - y) * anteil,
                               elapsed: 0.5 * anteil)
        }
    }

    @Test func einsErstNachBestaetigung() {
        let spur = StrokeInput(strokes: [linie(50, 0, 50, 49), linie(50, 51, 50, 100)])
        #expect(Schriftleser.vorschlag(spur, expected: .digits) == nil)
        let lesart = Schriftleser.lesen(spur, expected: .digits)
        #expect(lesart == "1")
        var blatt = SymbolSheet()
        blatt.preview(lesart)
        #expect(blatt.current.previewed && !blatt.current.confirmed)
        #expect(blatt.confirmedText == nil)
        blatt.confirm()
        #expect(blatt.confirmedText == "1")
    }

    @Test func minusNurBeiRechenzeichen() {
        let spur = StrokeInput(strokes: [linie(0, 50, 49, 50), linie(51, 50, 100, 50)])
        #expect(Schriftleser.vorschlag(spur, expected: .digitsAndOperators) == nil)
        #expect(Schriftleser.lesen(spur, expected: .digits) == nil)
        var blatt = SymbolSheet()
        blatt.preview(Schriftleser.lesen(spur, expected: .digitsAndOperators))
        #expect(blatt.current.choice == "−")
        #expect(blatt.confirmedText == nil)
        blatt.choose("+")
        #expect(blatt.confirmedText == nil)
        blatt.confirm()
        #expect(blatt.confirmedText == "+")
    }

    @Test func abstandTrenntZiffernUndTeilstuecke() {
        let links = linie(15, 0, 15, 100)
        let rechts = linie(85, 0, 85, 100)
        for eins in [links, rechts] {
            #expect(Schriftleser.lesen(StrokeInput(strokes: [eins]), expected: .digits) == "1")
        }
        for paar in [[links, rechts],
                     [linie(50, 0, 50, 30), linie(50, 70, 50, 100)],
                     [linie(0, 50, 30, 50), linie(70, 50, 100, 50)]] {
            let spur = StrokeInput(strokes: paar)
            #expect(Schriftleser.lesen(spur, expected: .digits) == nil)
            #expect(Schriftleser.lesen(spur, expected: .digitsAndOperators) == nil)
        }
    }

    @Test func endpunkteAlleinGenuegenNicht() {
        let eins = StrokeInput(strokes: [linie(50, 0, 50, 49, punkte: 2),
                                         linie(50, 51, 50, 100, punkte: 2)])
        let minus = StrokeInput(strokes: [linie(0, 50, 49, 50, punkte: 2),
                                          linie(51, 50, 100, 50, punkte: 2)])
        #expect(Schriftleser.lesen(eins, expected: .digits) == nil)
        #expect(Schriftleser.lesen(minus, expected: .digitsAndOperators) == nil)
    }

    @Test func kreuzungenUndParallelenBleibenErhalten() {
        let plus = StrokeInput(strokes: [linie(0, 50, 100, 50), linie(50, 0, 50, 100)])
        let mal = StrokeInput(strokes: [linie(10, 10, 90, 90), linie(10, 90, 90, 10)])
        let gleich = StrokeInput(strokes: [linie(0, 35, 100, 35), linie(0, 65, 100, 65)])
        for (spur, zeichen) in [(plus, "+"), (mal, "×"), (gleich, "=")] {
            #expect(Schriftleser.vorschlag(spur, expected: .digitsAndOperators) == zeichen)
            #expect(Schriftleser.lesen(spur, expected: .digitsAndOperators) == zeichen)
            #expect(Schriftleser.lesen(spur, expected: .digits) == nil)
        }
    }

    @Test func leereUndBeschaedigteSpurenBleibenOffen() {
        let oben = linie(50, 0, 50, 49)
        let unten = linie(50, 51, 50, 100)
        var faelle: [[[StrokePoint]]] = [[], [[]], [oben, []], [[], unten]]
        for fehler in [StrokePoint(x: .nan, y: 75, elapsed: 0.25),
                       StrokePoint(x: 50, y: .infinity, elapsed: 0.25),
                       StrokePoint(x: 50, y: 75, elapsed: .nan),
                       StrokePoint(x: 50, y: 75, elapsed: 0.01)] {
            var defekt = unten
            defekt[14] = fehler
            faelle.append([oben, defekt])
        }
        for fall in faelle {
            let spur = StrokeInput(strokes: fall)
            #expect(Schriftleser.lesen(spur, expected: .digits) == nil)
            #expect(Schriftleser.lesen(spur, expected: .digitsAndOperators) == nil)
        }
    }
}
