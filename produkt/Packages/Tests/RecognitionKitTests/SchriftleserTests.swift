import InputKit
@testable import RecognitionKit
import Testing

@MainActor
struct SchriftleserTests {
    private func linie(_ mitte: Double = 0.5, x: Double = 0, mass: Double = 1) -> StrokeInput {
        StrokeInput(strokes: [[StrokePoint(x: x, y: 0, elapsed: 0),
                               StrokePoint(x: x, y: 50 * mass, elapsed: mitte),
                               StrokePoint(x: x, y: 100 * mass, elapsed: 1)]])
    }

    @Test func zeitUndFormGetrennt() throws {
        let a = try #require(Schriftraster.spur(linie(0.1)))
        let b = try #require(Schriftraster.spur(linie(0.9)))
        #expect(a.count == 128)
        #expect(a.prefix(64) == b.prefix(64))
        #expect(a.suffix(64) != b.suffix(64))
        #expect(a == Schriftraster.spur(linie(0.1, x: -200, mass: 2)))
    }

    @Test func rasterVerbindetKeineStriche() throws {
        let a = StrokePoint(x: 0, y: 0, elapsed: 1)
        let b = StrokePoint(x: 100, y: 0, elapsed: 0)
        let bild = try #require(Schriftraster.spur(StrokeInput(strokes: [[a], [b]])))
        for i in 0..<8 {
            #expect(bild[i * 8 + 3] == 0)
            #expect(bild[i * 8 + 4] == 0)
        }
        #expect(Schriftraster.spur(StrokeInput(strokes: [[a,b]])) == nil)
    }

    @Test func leereEntarteteUndUngueltigeFelder() {
        let p = StrokePoint(x: 10, y: 10, elapsed: 0)
        let formen = [StrokeInput(strokes: []), StrokeInput(strokes: [[]]), StrokeInput(strokes: [[p,p]]),
                      linie(.nan), linie(.infinity), linie(-1), linie(32), linie(x: .nan), linie(x: 8193),
                      linie(mass: .infinity), StrokeInput(strokes: [[p],[p],[p],[p]]),
                      StrokeInput(strokes: [Array(repeating: p, count: 2049)])]
        for form in formen {
            #expect(Schriftraster.spur(form) == nil)
            #expect(Schriftleser.vorschlag(form, expected: .digitsAndOperators) == nil)
        }
    }

    @Test func alleVorlagenAusEigenenPfaden() {
        #expect(Set(Schriftraster.vorlagen.map { $0.0 }) == Set(SymbolSheet.symbols))
        for (i, v) in Schriftraster.gewichte.enumerated() {
            #expect(v.count == 128)
            let werte = Schriftraster.vergleich(v)
            #expect(abs(werte[i] - 1) < 0.0001)
            #expect(!Schriftraster.widerspruch(Schriftraster.vorlagen[i].0, werte, .digitsAndOperators))
        }
    }

    @Test func deutlicherWiderspruchUndKnappesErgebnis() {
        let werte: [Float] = Schriftraster.vorlagen.map { $0.0 == "7" ? 0.97 : 0.35 }
        #expect(Schriftraster.widerspruch("1", werte, .digits))
        #expect(!Schriftraster.widerspruch("7", werte, .digits))
        #expect(!Schriftraster.widerspruch("1", werte.map { max(0.92,$0) }, .digits))
        #expect(!Schriftraster.widerspruch("1", werte.map { $0 / 2 }, .digits))
        #expect(!Schriftraster.widerspruch("1", [], .digits))
        #expect(!Schriftleser.gleichwertig(werte.map { _ in Float.nan }, werte))
        #expect(!Schriftleser.gleichwertig([], []))
    }

    @Test func operatorenBleibenAusZiffernHeraus() {
        let werte: [Float] = Schriftraster.vorlagen.map { $0.0 == "+" ? 1 : 0 }
        #expect(Schriftraster.widerspruch("4", werte, .digitsAndOperators))
        #expect(!Schriftraster.widerspruch("4", werte, .digits))
        for (symbol, form) in Schriftraster.vorlagen where Int(symbol) == nil {
            #expect(Schriftleser.vorschlag(form, expected: .digits) == nil)
            #expect(Schriftleser.vorschlag(form, expected: .digitsAndOperators) == symbol)
        }
    }

    @Test func keineErweiterungDerLesarten() {
        for (_, form) in Schriftraster.vorlagen {
            for art in [ExpectedSymbols.digits, .digitsAndOperators] {
                let alt = SymbolReader().suggest(form, expected: art)
                let neu = Schriftleser.vorschlag(form, expected: art)
                #expect(neu == nil || neu == alt)
            }
        }
    }

    @Test func korrekturUndBestaetigungGetrennt() {
        var blatt = SymbolSheet()
        blatt.preview(Schriftleser.vorschlag(linie(), expected: .digits))
        #expect(blatt.current.choice == "1")
        #expect(blatt.confirmedText == nil)
        blatt.choose("0")
        blatt.confirm()
        blatt.add()
        blatt.preview(Schriftleser.vorschlag(linie(), expected: .digits))
        #expect(blatt.confirmedText == nil)
        blatt.confirm()
        #expect(blatt.confirmedText == "01")
        blatt.drawingChanged(at: 0)
        #expect(blatt.confirmedText == nil)
    }

    @Test func netzAusFestenGewichten() {
        let daten = Schreibnetz.daten()
        #expect(daten == Schreibnetz.daten())
        #expect(daten.count > Schriftraster.gewichte.count * 128 * 4)
        #expect(Array(daten.prefix(2)) == [8, 1])
    }

    @Test func nativeBerechnungOderPortableReferenz() async throws {
        let bereit = await Schriftleser.vorbereiten()
        #if canImport(CoreML)
        try #require(bereit)
        for spur in Schriftraster.gewichte {
            let werte = try #require(Schriftleser.ausführen(spur))
            #expect(Schriftleser.gleichwertig(werte, Schriftraster.vergleich(spur)))
        }
        #else
        #expect(!bereit)
        #expect(Schriftleser.ausführen(Schriftraster.gewichte[0]) == nil)
        #endif
        #expect(Schriftleser.vorschlag(linie(), expected: .digits) == "1")
    }
}
