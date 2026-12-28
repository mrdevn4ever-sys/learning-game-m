import Foundation
import InputKit
import RecognitionKit

// Der Prozess erhält nur das Alphabet und die Messpunkte. Die Kennung
// des Falls, Aufgaben und Vergleichswerte bleiben im Prüfprogramm.
private enum Lesefehler: Error { case eingabe, feld, folge, bestaetigung }

// Zusatzvergleich mit dem Pfad des Schreibblatts. Das ältere Programm
// in bewegung/Eingang.swift bleibt unverändert.
@MainActor
private struct AppLeser {
    func suggest(_ feld: StrokeInput, expected: ExpectedSymbols) -> String? {
        Schriftleser.lesen(feld, expected: expected)
    }

    func suggest(_ felder: [StrokeInput], expected: ExpectedSymbols) -> String? {
        guard !felder.isEmpty else { return nil }
        var text = ""
        for feld in felder {
            guard let wert = suggest(feld, expected: expected) else { return nil }
            text += wert
        }
        return text
    }
}

private struct Eingabe: Decodable {
    let ziffern: Bool
    let felder: [[[[Double]]]]

    @MainActor func lesen() throws -> String {
        guard (1...SymbolSheet.maximumFields).contains(felder.count) else { throw Lesefehler.eingabe }
        let leser = AppLeser()
        let art: ExpectedSymbols = ziffern ? .digits : .digitsAndOperators
        let spuren = try felder.map { feld in
            StrokeInput(strokes: try feld.map { strich in
                try strich.map { p in
                    guard p.count == 3 else { throw Lesefehler.feld }
                    return StrokePoint(x: p[0], y: p[1], elapsed: p[2])
                }
            })
        }
        let ganz = leser.suggest(spuren, expected: art)
        var blatt = SymbolSheet()
        for (index, spur) in spuren.enumerated() {
            if index > 0 { blatt.add() }
            let wert = leser.suggest(spur, expected: art)
            blatt.preview(wert)
            guard blatt.confirmedText == nil, !blatt.current.confirmed,
                  blatt.active == index, blatt.current.choice == wert else { throw Lesefehler.bestaetigung }
            guard wert != nil else {
                blatt.confirm()
                guard ganz == nil, blatt.confirmedText == nil, !blatt.current.confirmed else {
                    throw Lesefehler.folge
                }
                return "_"
            }
            // Ausdrückliche Testhandlung. Keine Auswertung einer Schülerantwort.
            blatt.confirm()
        }
        guard let text = blatt.confirmedText, ganz == text else { throw Lesefehler.folge }
        return text
    }
}

@main @MainActor struct Blätter {
    static func main() throws {
        let decoder = JSONDecoder()
        while let zeile = readLine() {
            let daten = Data(zeile.utf8)
            let keys = (try JSONSerialization.jsonObject(with: daten) as? [String: Any])?.keys
            guard let keys, Set(keys) == ["ziffern", "felder"] else { throw Lesefehler.eingabe }
            let wert = try decoder.decode(Eingabe.self, from: daten)
            print(try wert.lesen())
        }
    }
}
