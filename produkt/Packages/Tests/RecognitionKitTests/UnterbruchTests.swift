import Foundation
import InputKit
@testable import RecognitionKit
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

    @Test func absetzenAnDerSpitzeInBeidenSchreibrichtungen() {
        let formen: [(String, [[StrokePoint]])] = [
            ("1", [linie(81, 52, 119, 20), linie(119, 20, 119, 120)]),
            ("7", [linie(66, 20, 134, 20), linie(134, 20, 84, 120)]),
            ("1", [linie(32, 57, 69, 23), linie(71, 24, 67, 123)]),
            ("7", [linie(23, 15, 91, 17), linie(90, 15, 41, 116)])
        ]
        for (ziffer, linien) in formen {
            let rückwärts = linien.map { spur in
                spur.reversed().enumerated().map { i, p in
                    StrokePoint(x: p.x, y: p.y, elapsed: Double(i) / 120)
                }
            }
            for form in [linien, Array(linien.reversed()), rückwärts, Array(rückwärts.reversed())] {
                let bild = StrokeInput(strokes: form)
                for art in [ExpectedSymbols.digits, .digitsAndOperators] {
                    #expect(Schriftleser.vorschlag(bild, expected: art) == nil)
                    #expect(Schriftleser.lesen(bild, expected: art) == ziffer)
                }
                #expect(bild.strokes == form)
            }
        }
    }

    @Test func eigenerFussUndQuerstrich() {
        let eins = [linie(67, 53, 100, 20), linie(100, 20, 100, 120), linie(67, 120, 133, 120)]
        let sieben = [linie(66, 20, 134, 20), linie(134, 20, 84, 120), linie(84, 70, 131, 70)]
        for (ziffer, linien) in [("1", eins), ("7", sieben)] {
            for form in [linien, Array(linien.reversed())] {
                let bild = StrokeInput(strokes: form)
                for art in [ExpectedSymbols.digits, .digitsAndOperators] {
                    #expect(Schriftleser.lesen(bild, expected: art) == ziffer)
                }
            }
        }
    }

    @Test func einAehnlichesRasterErsetztKeinenKontakt() {
        let kopf = linie(81, 52, 119, 20), dach = linie(66, 20, 134, 20)
        let stab = linie(119, 20, 119, 120), schräg = linie(134, 20, 84, 120)
        for form in [[kopf, linie(127, 20, 127, 120)],
                     [dach, linie(130, 27, 84, 120)],
                     [kopf, stab, linie(86, 111, 145, 111)],
                     [dach, schräg, linie(66, 70, 96, 70)],
                     [dach, schräg, linie(84, 100, 131, 100)]] {
            let bild = StrokeInput(strokes: form)
            #expect(Schriftleser.lesen(bild, expected: .digits) == nil)
            #expect(Schriftleser.lesen(bild, expected: .digitsAndOperators) == nil)
        }
    }

    @Test func kurzeOderUnvollstaendigeSpurenAnDerEcke() {
        let dach = linie(66, 20, 134, 20)
        let stab = linie(134, 20, 84, 120)
        let ohneZeit = dach.map { StrokePoint(x: $0.x, y: $0.y, elapsed: 0) }
        let sprung = Array(dach.prefix(8)) + Array(dach.suffix(8))
        for teil in [linie(66, 20, 134, 20, punkte: 2), ohneZeit, sprung] {
            let bild = StrokeInput(strokes: [teil, stab])
            #expect(Schriftleser.lesen(bild, expected: .digits) == nil)
            #expect(Schriftleser.lesen(bild, expected: .digitsAndOperators) == nil)
        }
    }

    @Test func winkelAlleinErgibtKeineZiffer() {
        let v = [linie(20, 20, 60, 120), linie(60, 120, 100, 20)]
        let ecke = [linie(66, 20, 134, 20), linie(134, 20, 134, 120)]
        let parallel = [linie(80, 20, 80, 120), linie(119, 20, 119, 120)]
        for form in [v, ecke, parallel] {
            let bild = StrokeInput(strokes: form)
            #expect(Schriftleser.lesen(bild, expected: .digits) == nil)
            #expect(Schriftleser.lesen(bild, expected: .digitsAndOperators) == nil)
        }
    }

    @Test func geteilteZifferKorrigierenUndNeuSchreiben() {
        let eins = StrokeInput(strokes: [linie(81, 52, 119, 20), linie(119, 20, 119, 120)])
        let sieben = StrokeInput(strokes: [linie(66, 20, 134, 20), linie(134, 20, 84, 120)])
        var blatt = SymbolSheet()
        blatt.preview(Schriftleser.lesen(eins, expected: .digits))
        #expect(blatt.current.choice == "1" && blatt.confirmedText == nil)
        blatt.confirm()
        blatt.add()
        blatt.preview(Schriftleser.lesen(sieben, expected: .digits))
        #expect(blatt.current.choice == "7" && blatt.confirmedText == nil)
        blatt.choose("2")
        #expect(!blatt.current.previewed && blatt.confirmedText == nil)
        blatt.confirm()
        #expect(blatt.confirmedText == "12")
        blatt.drawingChanged(at: 1)
        #expect(blatt.current.choice == nil && blatt.confirmedText == nil)
        blatt.preview(Schriftleser.lesen(eins, expected: .digits))
        #expect(blatt.confirmedText == nil)
        blatt.confirm()
        #expect(blatt.confirmedText == "11")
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

    @Test func rascherAussetzerUndLangsameLinien() {
        let a = linie(20, 0, 20, 44, punkte: 16)
        let b = linie(20, 56, 20, 100, punkte: 16)
        let zügig = StrokeInput(strokes: [a, b].map { spur in
            spur.map { StrokePoint(x: $0.x, y: $0.y, elapsed: $0.elapsed / 2) }
        })
        #expect(Schriftleser.lesen(zügig, expected: .digits) == "1")
        let langsam = StrokeInput(strokes: [a, b].map { spur in
            spur.map { StrokePoint(x: $0.x, y: $0.y, elapsed: 6 * $0.elapsed) }
        })
        #expect(Schriftleser.lesen(langsam, expected: .digits) == nil)
    }

    private var oval: [StrokePoint] {
        (0...48).map { i in
            let winkel = Double(i) * Double.pi / 24
            return StrokePoint(x: 26 + 26 * cos(winkel), y: 26 + 26 * sin(winkel),
                               elapsed: Double(i) / 80)
        }
    }

    @Test func neunMitEigenemAbstrich() {
        let stab = linie(52, 12, 52, 100)
        for paar in [[oval, stab], [stab, oval]] {
            let neun = StrokeInput(strokes: paar)
            #expect(Schreibformen.lesarten(neun) == ["9"])
            #expect(Schriftleser.lesen(neun, expected: .digits) == "9")
        }
    }

    @Test func nurEinPassenderStabDarfAnsOval() {
        for x in [0.0, 26, 66] {
            let bild = StrokeInput(strokes: [oval, linie(x, 0, x, 100)])
            #expect(!Schreibformen.lesarten(bild).contains("9"))
            #expect(Schriftleser.lesen(bild, expected: .digits) != "9")
        }
    }

    @Test func schleifeMitEchterKreuzung() {
        let weg: [(Double, Double)] = [(4,18),(17,2),(34,0),(52,8),(57,24),
                                        (49,43),(34,57),(12,75),(2,91),(8,100),
                                        (22,82),(0,87),(25,96),(60,94)]
        var punkte: [StrokePoint] = []
        for (a,b) in zip(weg, weg.dropFirst()) {
            for p in linie(a.0, a.1, b.0, b.1, punkte: 6) {
                punkte.append(StrokePoint(x: p.x, y: p.y, elapsed: Double(punkte.count) / 100))
            }
        }
        #expect(Schreibformen.lesarten(StrokeInput(strokes: [punkte])).contains("2"))
        #expect(!Schreibformen.lesarten(StrokeInput(strokes: [Array(punkte.prefix(54))])).contains("2"))
    }

    @Test func druckschriftMitQuerstrichBleibtEindeutig() {
        let vier = StrokeInput(strokes: [
            linie(-20, 0, -35, 65) + linie(-35, 65, 35, 65).map {
                StrokePoint(x: $0.x, y: $0.y, elapsed: 0.6 + $0.elapsed)
            },
            linie(14, 18, 14, 100)
        ])
        for spuren in [vier.strokes, Array(vier.strokes.reversed())] {
            let eingabe = StrokeInput(strokes: spuren)
            #expect(DigitReader.druckschrift(eingabe) == "4")
            #expect(Schriftleser.lesen(eingabe, expected: .digits) == "4")
        }
        let getrennt = StrokeInput(strokes: [vier.strokes[0], linie(60, 18, 60, 100)])
        #expect(DigitReader.druckschrift(getrennt) == nil)
        #expect(Schriftleser.lesen(getrennt, expected: .digits) == nil)
    }

    @Test func diagonaleLinienSindKeineEinsen() {
        for dx in [-80.0, -55, -35, 35, 55, 80] {
            let form = StrokeInput(strokes: [linie(0, 0, dx, 100, punkte: 56)])
            #expect(Schriftleser.lesen(form, expected: .digits) == nil)
        }
    }

    @Test func nullBrauchtAuchGeneigtEineGeschlosseneRundung() {
        let rund = oval.map { p in
            StrokePoint(x: p.x + 0.23 * p.y, y: 1.75 * p.y, elapsed: p.elapsed)
        }
        let ganz = StrokeInput(strokes: [rund])
        #expect(Schriftleser.lesen(ganz, expected: .digits) == "0")
        let offen = StrokeInput(strokes: [Array(rund.dropLast(14))])
        #expect(Schriftleser.lesen(offen, expected: .digits) != "0")
    }

    @Test func geneigtesPlusBrauchtEinenMittigenSchnitt() {
        let quer = linie(0, 38, 100, 62)
        let kreuz = StrokeInput(strokes: [quer, linie(62, 0, 38, 100)])
        #expect(Schriftleser.lesen(kreuz, expected: .digitsAndOperators) == "+")
        #expect(Schriftleser.lesen(kreuz, expected: .digits) == nil)
        let daneben = StrokeInput(strokes: [quer, linie(110, 0, 86, 100)])
        #expect(Schriftleser.lesen(daneben, expected: .digitsAndOperators) != "+")
    }

    @Test func spiegelverkehrteZiffernBleibenEineFrage() {
        let werte: [(String, [(Double, Double)])] = [
            ("2", [(1,22),(10,8),(28,0),(53,5),(61,21),(50,44),(2,97),(68,101)]),
            ("5", [(59,0),(6,0),(4,46),(24,38),(47,41),(63,58),(60,82),(44,96),(22,100),(0,90)])
        ]
        for (ziffer, linie) in werte {
            let strich = linie.enumerated().map { i,p in
                StrokePoint(x: 180 - p.0, y: 20 + p.1, elapsed: Double(i) / 15)
            }
            let eingabe = StrokeInput(strokes: [strich])
            for art in [ExpectedSymbols.digits, .digitsAndOperators] {
                let vorschlag = Schriftleser.lesen(eingabe, expected: art)
                #expect(vorschlag == ziffer)
                var feld = SymbolSheet()
                feld.preview(vorschlag)
                #expect(feld.confirmedText == nil)
                feld.choose("7")
                feld.confirm()
                #expect(feld.confirmedText == "7")
                #expect(eingabe.strokes == [strich])
            }
        }
    }

    @Test func spiegelungErgaenztKeineFehlendenTeile() {
        let dach = linie(10, 15, 75, 15)
        let schraeg = linie(70, 0, 0, 100)
        let leer = StrokeInput(strokes: [[]])
        #expect(Schriftleser.lesen(StrokeInput(strokes: [dach]), expected: .digits) == nil)
        #expect(Schriftleser.lesen(StrokeInput(strokes: [dach]), expected: .digitsAndOperators) == "−")
        #expect(Schriftleser.lesen(StrokeInput(strokes: [schraeg]), expected: .digits) == nil)
        #expect(Schriftleser.lesen(leer, expected: .digits) == nil)
    }
}
