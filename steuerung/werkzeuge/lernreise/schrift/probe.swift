import Foundation
import InputKit
import RecognitionKit

private struct Feld: Decodable {
    let id, zeichen, geraet: String
    let stil, variante: Int
    let striche: [[[Double]]]

    var eingabe: StrokeInput {
        precondition((1...3).contains(striche.count) && striche.allSatisfy { !$0.isEmpty })
        return StrokeInput(strokes: striche.map { spur in
            spur.map { p in
                precondition(p.count == 3 && p.allSatisfy { $0.isFinite })
                return StrokePoint(x: p[0], y: p[1], elapsed: p[2])
            }
        })
    }
}

private struct Paar {
    let vorher, nachher: String?
}

private struct Bericht: Encodable {
    let art = "Offene synthetische Wiederholung. Folgen verwenden dieselben Felder mehrfach."
    let spalten = ["n", "vorRichtig", "vorFalsch", "vorOffen", "vorFN", "vorFP",
                   "nachRichtig", "nachFalsch", "nachOffen", "nachFN", "nachFP"]
    let nenner = "Pro Eingabe je ein passendes und ein unpassendes Soll. Offen in beiden enthalten, kein Fehlentscheid."
    // Die beiden Laborszenarien werden erst nach dem Lesen gegenübergestellt.
    let gegensoll = ["0":"8", "1":"7", "2":"3", "3":"2", "4":"9", "5":"6", "6":"5", "7":"1",
                     "8":"0", "9":"4", "+":"×", "−":"=", "×":"+", "=":"−", "÷":"−",
                     "15":"51", "51":"15", "01":"10", "8+7=15":"8+7=51"]
    var zeilen: [String: [Int]] = [:]
    var verwechselt: [String: Int] = [:]
    var simulierteFeldwege = ["bestaetigt": 0, "korrigiert": 0, "tasteNachOffen": 0]
    var leer = 0

    mutating func erfasse(_ paar: Paar, _ text: String, _ quelle: String, _ variante: Int) {
        let art = text.count == 1 ? "Zeichen" : "Folge"
        let luecke = variante < 12 ? "0-11" : (variante < 14 ? "12-13" : "14-15")
        var werte = [1]
        for (phase, lesart) in [("vor", paar.vorher), ("nach", paar.nachher)] {
            // FN = richtiger Inhalt technisch abgelehnt, FP = falscher Inhalt technisch akzeptiert.
            let falsch = lesart != nil && lesart != text
            werte += [lesart == text ? 1 : 0, falsch ? 1 : 0, lesart == nil ? 1 : 0,
                      falsch ? 1 : 0, lesart == gegensoll[text] && lesart != nil ? 1 : 0]
            if let lesart, falsch { verwechselt[phase + "/" + text + "→" + lesart, default: 0] += 1 }
        }
        // Überlappende Aufschlüsselungen, nur die jeweilige Gesamtzeile ist der Nenner.
        for key in [art, art + "/" + text, art + "/" + quelle, art + "/" + quelle + "/" + text,
                    art + "/Varianten/" + luecke] {
            var zeile = zeilen[key] ?? Array(repeating: 0, count: werte.count)
            for i in werte.indices { zeile[i] += werte[i] }
            zeilen[key] = zeile
        }
    }

    // Simulierte Bedienwege pro Feld, getrennt von der technischen Vorschau.
    mutating func spiele(_ paare: [Paar], _ text: String) {
        var blatt = SymbolSheet()
        precondition(paare.count == text.count)
        for (i, zeichen) in text.enumerated() {
            if i > 0 { blatt.add() }
            let wahl = String(zeichen)
            let vorschlag = paare[i].nachher
            blatt.preview(vorschlag)
            precondition(blatt.active == i && blatt.current.choice == vorschlag && blatt.confirmedText == nil)
            if vorschlag == nil {
                blatt.confirm()
                precondition(!blatt.current.confirmed)
                simulierteFeldwege["tasteNachOffen", default: 0] += 1
            } else if vorschlag != wahl {
                simulierteFeldwege["korrigiert", default: 0] += 1
            } else {
                simulierteFeldwege["bestaetigt", default: 0] += 1
            }
            if vorschlag != wahl { blatt.choose(wahl) }
            precondition(!blatt.current.confirmed)
            blatt.confirm()
            precondition(blatt.confirmedText == String(text.prefix(i + 1)))
        }
        // Auch bei fehlerfreier Erkennung muss eine spätere Korrektur möglich sein.
        blatt.select(0)
        blatt.choose(text.first == "0" ? "1" : "0")
        precondition(blatt.confirmedText == nil)
        blatt.confirm()
        precondition(blatt.confirmedText != nil && blatt.confirmedText != text)
        blatt.drawingChanged(at: 0)
        precondition(blatt.current.choice == nil && blatt.confirmedText == nil)
        blatt.choose(String(text.prefix(1)))
        blatt.confirm()
        precondition(blatt.confirmedText == text)
    }
}

@main @MainActor
enum Schriftprobe {
    private static func lesen(_ eingabe: StrokeInput, _ typ: ExpectedSymbols) -> Paar {
        let alt = SymbolReader().suggest(eingabe, expected: typ)
        let neu = Schriftleser.vorschlag(eingabe, expected: typ)
        precondition(neu == nil || neu == alt)
        precondition(Schriftleser.vorschlag(eingabe, expected: typ) == neu)
        let gesehen = Schriftleser.lesen(eingabe, expected: typ)
        precondition(alt == nil || gesehen == neu)
        precondition(gesehen == Schriftleser.lesen(eingabe, expected: typ))
        return Paar(vorher: alt, nachher: gesehen)
    }

    private static func folge(_ teile: [Paar]) -> Paar {
        let alt = teile.compactMap { $0.vorher }
        let neu = teile.compactMap { $0.nachher }
        return Paar(vorher: alt.count == teile.count ? alt.joined() : nil,
                    nachher: neu.count == teile.count ? neu.joined() : nil)
    }

    static func main() throws {
        let felder = try JSONDecoder().decode([Feld].self, from: FileHandle.standardInput.readDataToEndOfFile())
        precondition(felder.count == 960 && Set(felder.map { $0.id }).count == 960)
        var bericht = Bericht()
        var gruppen: [String: [String: StrokeInput]] = [:]
        for feld in felder {
            precondition(["finger", "stift"].contains(feld.geraet) && (0...1).contains(feld.stil))
            precondition((0...15).contains(feld.variante) && SymbolSheet.symbols.contains(feld.zeichen))
            let quelle = feld.geraet + "-" + String(feld.stil)
            let key = quelle + "/" + String(feld.variante)
            precondition(gruppen[key]?[feld.zeichen] == nil)
            let daten = feld.eingabe
            gruppen[key, default: [:]][feld.zeichen] = daten
            let paar = lesen(daten, .digitsAndOperators)
            bericht.erfasse(paar, feld.zeichen, quelle, feld.variante)
            bericht.spiele([paar], feld.zeichen)
        }
        for key in gruppen.keys.sorted() {
            let index = key.split(separator: "/")
            guard let gruppe = gruppen[key], gruppe.count == 15, let variante = Int(index[1]) else {
                preconditionFailure("Unvollständige Eingabegruppe")
            }
            for text in ["15", "51", "01", "8+7=15"] {
                let typ: ExpectedSymbols = text.count == 2 ? .digits : .digitsAndOperators
                let daten = text.compactMap { gruppe[String($0)] }
                precondition(daten.count == text.count)
                let teile = daten.map { lesen($0, typ) }
                let paar = folge(teile)
                precondition(paar.vorher == SymbolReader().suggest(daten, expected: typ))
                bericht.erfasse(paar, text, String(index[0]), variante)
                bericht.spiele(teile, text)
            }
        }
        for typ in [ExpectedSymbols.digits, .digitsAndOperators] {
            for leer in [StrokeInput(strokes: []), StrokeInput(strokes: [[]])] {
                let paar = lesen(leer, typ)
                precondition(paar.vorher == nil && paar.nachher == nil)
                var blatt = SymbolSheet()
                blatt.preview(paar.nachher)
                blatt.confirm()
                blatt.add()
                precondition(blatt.fields.count == 1 && blatt.confirmedText == nil)
                blatt.choose("0")
                blatt.confirm()
                precondition(blatt.confirmedText == "0")
                bericht.leer += 1
            }
        }
        precondition(bericht.zeilen["Zeichen"]?.first == 960 && bericht.zeilen["Folge"]?.first == 256)
        precondition(bericht.simulierteFeldwege.values.reduce(0, +) == 1728)
        let kodierung = JSONEncoder()
        kodierung.outputFormatting = [.sortedKeys, .withoutEscapingSlashes]
        print(String(decoding: try kodierung.encode(bericht), as: UTF8.self))
    }
}
