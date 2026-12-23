import InputKit
import RecognitionKit

@main
struct Probe {
    static let leser = SymbolReader()
    static let ziffern = "0123456789".map(String.init)
    static let operatoren = ["+", "−", "×", "=", "÷"]
    static let folgen = ["15", "51", "01", "304", "8+7=15", "1+5=0"]
    static let leer = StrokeInput(strokes: [])

    static func zeile(_ art: String, _ id: String, _ name: String, _ soll: String?, _ ist: String?) {
        print(art, id, name, soll ?? "_", ist ?? "_", separator: "\t")
    }

    static func abspielen(_ v: Variante) {
        let muster = v.stil.formen.mapValues(v.schreiben)
        precondition(Set(muster.keys) == Set(ziffern + operatoren))
        for name in ziffern + operatoren {
            let tinte = muster[name]!
            let gemischt = leser.suggest(tinte, expected: .digitsAndOperators)
            zeile("gemischt", v.id, name, name, gemischt)
            if gemischt == nil {
                print("befund", v.id, name, Befund.beschreibe(name, tinte), separator: "\t")
            }
            let nurZahl = leser.suggest(tinte, expected: .digits)
            if ziffern.contains(name) {
                if let alt = DigitReader().suggest(tinte) {
                    precondition(nurZahl == String(alt))
                }
                zeile("ziffer", v.id, name, name, nurZahl)
            } else {
                zeile("gesperrt", v.id, name, nil, nurZahl)
            }
        }
        for text in folgen {
            let felder = text.map { muster[String($0)]! }
            let alphabet: ExpectedSymbols = text.allSatisfy(\.isNumber) ? .digits : .digitsAndOperators
            zeile("folge", v.id, text, text, leser.suggest(felder, expected: alphabet))
        }
        let unklar = v.stil.unklar
        for name in unklar.keys.sorted() {
            let bild = v.schreiben(unklar[name]!)
            zeile("unklar", v.id, name, nil, leser.suggest(bild, expected: .digitsAndOperators))
        }
        let eins = muster["1"]!, fuenf = muster["5"]!
        zeile("luecke", v.id, "innen", nil, leser.suggest([eins, leer, fuenf], expected: .digits))
        let strich = v.schreiben(unklar["schraeg"]!)
        zeile("luecke", v.id, "ende", nil, leser.suggest([eins, strich], expected: .digits))
    }

    static func randfaelle() {
        func p(_ x: Double, _ zeit: Double) -> StrokePoint {
            StrokePoint(x: x, y: 47, elapsed: zeit)
        }
        let a = p(3,0), b = p(76,0.8)
        let defekte: [(String, [[StrokePoint]])] = [
            ("zeit_rueckwaerts", [ [a, p(30,1), b] ]),
            ("zeit_zu_lang", [ [a, p(76,31)] ]),
            ("zeit_fehlt", [ [a, p(36,.nan), b] ]),
            ("zeit_negativ", [ [p(3,-1), b] ]),
            ("ort_ungueltig", [ [a, p(.infinity,0.1), b] ]),
            ("zu_viele_punkte", [Array(repeating: a, count: 2048) + [b]]),
            ("zu_viele_striche", Array(repeating: [a,b], count: 4))
        ]
        for (name, striche) in defekte {
            let wert = leser.suggest(StrokeInput(strokes: striche), expected: .digitsAndOperators)
            zeile("defekt", "einmal", name, nil, wert)
        }
        zeile("leer", "einmal", "keine_felder", nil, leser.suggest([], expected: .digits))
        zeile("leer", "einmal", "kein_strich", nil, leser.suggest(leer, expected: .digitsAndOperators))
        zeile("leer", "einmal", "kein_punkt", nil,
              leser.suggest(StrokeInput(strokes: [[]]), expected: .digitsAndOperators))
    }

    // Absichtlich eingesetzte falsche Lesart. Kein zusätzlicher Erkennungsfall.
    static func korrektur() {
        var blatt = SymbolSheet()
        blatt.preview("1")
        precondition(blatt.confirmedText == nil)
        blatt.confirm()
        blatt.add()
        blatt.preview("6")
        precondition(blatt.current.choice == "6" && blatt.confirmedText == nil)
        blatt.choose("5")
        precondition(!blatt.current.previewed && blatt.confirmedText == nil)
        blatt.confirm()
        precondition(blatt.confirmedText == "15")
        blatt.drawingChanged(at: 1)
        blatt.preview(nil)
        blatt.confirm()
        precondition(blatt.confirmedText == nil && blatt.fields[0].confirmed)
    }

    static func main() {
        korrektur()
        randfaelle()
        for stil in Stil.allCases {
            for werkzeug in Werkzeug.allCases {
                for groesse in [36, 92, 165] {
                    for umgekehrt in [false, true] {
                        for luecken in [false, true] {
                            abspielen(Variante(stil: stil, werkzeug: werkzeug, groesse: groesse,
                                              umgekehrt: umgekehrt, luecken: luecken))
                        }
                    }
                }
            }
        }
    }
}
