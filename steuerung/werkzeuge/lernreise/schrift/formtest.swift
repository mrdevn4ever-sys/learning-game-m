import Foundation
import InputKit
import RecognitionKit
#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#endif

// Offene, künstlich gezeichnete Referenz aus Formen.swift. Beide Leser
// bekommen dieselben Felder. Ein erwartetes Nein ist kein gelesener Treffer.
private enum Eingabe {
    case einzeln(StrokeInput)
    case folge([StrokeInput])
}

private struct Fall {
    let art: String
    let variante: String
    let name: String
    let soll: String?
    let eingabe: Eingabe
    let alphabet: ExpectedSymbols

    init(_ art: String, _ variante: String, _ name: String, _ soll: String?,
         _ eingabe: Eingabe, _ alphabet: ExpectedSymbols) {
        self.art = art
        self.variante = variante
        self.name = name
        self.soll = soll
        self.eingabe = eingabe
        self.alphabet = alphabet
    }

    var id: String { [art, variante, name].joined(separator: "/") }
}

private struct Zahlen: Encodable {
    var richtig = 0
    var offen = 0
    var falsch = 0
    var abgelehnt = 0

    mutating func erfasse(_ wert: String?, soll: String?) {
        if let wert {
            if wert == soll { richtig += 1 } else { falsch += 1 }
        } else if soll == nil {
            abgelehnt += 1
        } else {
            offen += 1
        }
    }
}

private struct Vergleich: Encodable {
    var faelle = 0
    var alt = Zahlen()
    var neu = Zahlen()
    var zuwachs = 0
    var verlust = 0

    mutating func erfasse(soll: String?, vorher: String?, jetzt: String?) {
        faelle += 1
        alt.erfasse(vorher, soll: soll)
        neu.erfasse(jetzt, soll: soll)
        guard let soll else { return }
        if vorher != soll && jetzt == soll { zuwachs += 1 }
        if vorher == soll && jetzt != soll { verlust += 1 }
    }
}

private struct Ergebnis: Encodable {
    var gesamt = Vergleich()
    var nachArt = [String: Vergleich]()
    var fehler = 0
    var beispiele = [String]()

    mutating func melde(_ text: String) {
        fehler += 1
        if beispiele.count < 10 { beispiele.append(text) }
    }
}

@main
@MainActor
struct Formtest {
    private static let ziffern = "0123456789".map(String.init)
    private static let operatoren = ["+", "−", "×", "=", "÷"]
    private static let folgen = ["15", "51", "01", "304", "8+7=15", "1+5=0"]
    private static let leer = StrokeInput(strokes: [])
    private static let umfang = [
        "gemischt": 720, "ziffer": 480, "gesperrt": 240, "folge": 288,
        "unklar": 240, "luecke": 96, "defekt": 7, "leer": 3
    ]

    private static func randfaelle() -> [Fall] {
        func p(_ x: Double, _ zeit: Double) -> StrokePoint {
            StrokePoint(x: x, y: 47, elapsed: zeit)
        }
        let a = p(3, 0), b = p(76, 0.8)
        let defekte: [(String, [[StrokePoint]])] = [
            ("zeit_rueckwaerts", [[a, p(30, 1), b]]),
            ("zeit_zu_lang", [[a, p(76, 31)]]),
            ("zeit_fehlt", [[a, p(36, .nan), b]]),
            ("zeit_negativ", [[p(3, -1), b]]),
            ("ort_ungueltig", [[a, p(.infinity, 0.1), b]]),
            ("zu_viele_punkte", [Array(repeating: a, count: 2048) + [b]]),
            ("zu_viele_striche", Array(repeating: [a, b], count: 4))
        ]
        var reihe = [Fall]()
        for (name, striche) in defekte {
            let bild = StrokeInput(strokes: striche)
            reihe.append(Fall("defekt", "einmal", name, nil, .einzeln(bild), .digitsAndOperators))
        }
        reihe.append(Fall("leer", "einmal", "keine_felder", nil, .folge([]), .digits))
        reihe.append(Fall("leer", "einmal", "kein_strich", nil, .einzeln(leer), .digitsAndOperators))
        reihe.append(Fall("leer", "einmal", "kein_punkt", nil,
                          .einzeln(StrokeInput(strokes: [[]])), .digitsAndOperators))
        return reihe
    }

    private static func ergaenze(_ v: Variante, in reihe: inout [Fall]) {
        let muster = v.stil.formen.mapValues(v.schreiben)
        let unklar = v.stil.unklar
        precondition(Set(muster.keys) == Set(ziffern + operatoren), "Formen fehlen in \(v.id)")
        precondition(Set(unklar.keys) == ["schraeg", "doppelstrich", "abgesetzt", "winkel", "abgebrochen"],
                     "Unklare Formen verändert in \(v.id)")
        for name in ziffern + operatoren {
            let tinte = muster[name]!
            reihe.append(Fall("gemischt", v.id, name, name, .einzeln(tinte), .digitsAndOperators))
            if ziffern.contains(name) {
                reihe.append(Fall("ziffer", v.id, name, name, .einzeln(tinte), .digits))
            } else {
                reihe.append(Fall("gesperrt", v.id, name, nil, .einzeln(tinte), .digits))
            }
        }
        for text in folgen {
            let felder = text.map { muster[String($0)]! }
            let alphabet: ExpectedSymbols = text.allSatisfy(\.isNumber) ? .digits : .digitsAndOperators
            reihe.append(Fall("folge", v.id, text, text, .folge(felder), alphabet))
        }
        for name in unklar.keys.sorted() {
            let bild = v.schreiben(unklar[name]!)
            reihe.append(Fall("unklar", v.id, name, nil, .einzeln(bild), .digitsAndOperators))
        }
        let eins = muster["1"]!, fuenf = muster["5"]!
        let strich = v.schreiben(unklar["schraeg"]!)
        reihe.append(Fall("luecke", v.id, "innen", nil, .folge([eins, leer, fuenf]), .digits))
        reihe.append(Fall("luecke", v.id, "ende", nil, .folge([eins, strich]), .digits))
    }

    private static func referenz() -> [Fall] {
        var reihe = randfaelle()
        for stil in Stil.allCases {
            for werkzeug in Werkzeug.allCases {
                for groesse in [36, 92, 165] {
                    for umgekehrt in [false, true] {
                        for luecken in [false, true] {
                            let v = Variante(stil: stil, werkzeug: werkzeug, groesse: groesse,
                                             umgekehrt: umgekehrt, luecken: luecken)
                            ergaenze(v, in: &reihe)
                        }
                    }
                }
            }
        }
        return reihe
    }

    // Leere Einzelfelder unverändert an beide Leser geben. Eine Folge
    // wird nur übernommen, wenn jedes Feld eine Lesart liefert.
    private static func lesen(_ fall: Fall, mit leser: (StrokeInput, ExpectedSymbols) -> String?) -> String? {
        switch fall.eingabe {
        case .einzeln(let tinte):
            return leser(tinte, fall.alphabet)
        case .folge(let felder):
            guard !felder.isEmpty else { return nil }
            var text = ""
            for feld in felder {
                let lesart = leser(feld, fall.alphabet)
                guard !feld.strokes.isEmpty, !feld.strokes.contains(where: { $0.isEmpty }),
                      let zeichen = lesart, !zeichen.isEmpty else { return nil }
                text += zeichen
            }
            return text
        }
    }

    // Wie in Probe.swift zählt die Korrektur nicht als zusätzlicher Lesefall.
    private static func korrektur() {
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

    static func main() throws {
        korrektur()
        let faelle = referenz()
        let alt = SymbolReader()
        var ausgabe = Ergebnis()
        var ids = Set<String>()
        for fall in faelle {
            if !ids.insert(fall.id).inserted { ausgabe.melde("Doppelte Kennung \(fall.id)") }
            let vorher = lesen(fall) { alt.suggest($0, expected: $1) }
            let jetzt = lesen(fall) { Schriftleser.lesen($0, expected: $1) }
            ausgabe.gesamt.erfasse(soll: fall.soll, vorher: vorher, jetzt: jetzt)
            ausgabe.nachArt[fall.art, default: Vergleich()].erfasse(soll: fall.soll, vorher: vorher, jetzt: jetzt)
            var abweichung = ""
            if fall.art == "ziffer", case .einzeln(let tinte) = fall.eingabe,
               let ziffer = DigitReader().suggest(tinte),
               vorher != String(ziffer) || jetzt != String(ziffer) {
                abweichung = " DigitReader=\(ziffer)"
            }
            if (vorher != nil && vorher != fall.soll) || (jetzt != nil && jetzt != fall.soll)
                || (vorher == fall.soll && jetzt != fall.soll) || !abweichung.isEmpty {
                ausgabe.melde("\(fall.id) soll=\(fall.soll ?? "_") alt=\(vorher ?? "_") neu=\(jetzt ?? "_")\(abweichung)")
            }
        }
        if ids.count != 2074 || ausgabe.nachArt.mapValues(\.faelle) != umfang {
            ausgabe.melde("Erwartet sind genau 2074 eindeutige Fälle in acht Arten.")
        }
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys, .withoutEscapingSlashes]
        var json = try encoder.encode(ausgabe)
        json.append(10)
        FileHandle.standardOutput.write(json)
        if ausgabe.fehler > 0 {
            let details = ausgabe.beispiele.joined(separator: "\n")
            FileHandle.standardError.write(Data("Gegenprobe fehlgeschlagen (\(ausgabe.fehler))\n\(details)\n".utf8))
            exit(EXIT_FAILURE)
        }
    }
}
