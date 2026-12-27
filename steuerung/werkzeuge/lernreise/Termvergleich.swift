import Foundation
import TaskEngine

struct Fall: Decodable {
    let term, grund: String
    let soll: String?
}

struct Abweichung: Error, CustomStringConvertible {
    let description: String
    init(_ text: String) { description = text }
}

func vergleiche(_ f: Fall) throws -> Int {
    guard !f.grund.isEmpty else { throw Abweichung("Ohne Begründung") }
    let lesart = Rechenschritte(f.term)
    guard let ziel = f.soll else {
        guard lesart == nil else { throw Abweichung("Unerwartet gelesen · " + f.term) }
        return 0
    }
    guard let start = lesart, start.prüfen(ziel) == true,
          start.prüfen(ziel.replacingOccurrences(of: ".", with: ",")) == true else {
        throw Abweichung("Sollwert · " + f.term)
    }
    guard let neu = start.übung, neu.aufgabe != start.aufgabe, neu.prüfen(ziel) == false else {
        throw Abweichung("Keine neue Übung · " + f.term)
    }
    var anzahl = 0
    for rechts in [false, true] {
        var rest = start
        while !rest.fertig {
            guard let teil = rechts ? rest.teile.last : rest.teile.first else { throw Abweichung("Offener Schritt") }
            let anders = teil.prüfen("0") == true ? "1" : "0"
            guard rest.ersetzen(teil, durch: anders) == nil,
                  rest.ersetzen(teil, durch: "1,2,3") == nil,
                  let kürzer = rest.ersetzen(teil, durch: teil.ergebnis),
                  kürzer.anzahl == rest.anzahl - 1, kürzer.prüfen(ziel) == true else {
                throw Abweichung("Zwischenschritt · " + f.term)
            }
            rest = kürzer
            anzahl += 1
        }
        let daneben = ziel == "0" ? "1" : "0"
        guard rest.prüfen(daneben) == false && rest.prüfen("1 23") == nil && rest.prüfen("") == nil else {
            throw Abweichung("Gegenantwort · " + f.term)
        }
    }
    return anzahl
}

let liste = try JSONDecoder().decode([Fall].self, from: Data(contentsOf: URL(fileURLWithPath: CommandLine.arguments[1])))
guard liste.count == 64, Set(liste.map(\.term)).count == 64, liste.compactMap(\.soll).count == 48 else {
    throw Abweichung("Unvollständige Reihe")
}
var anzahl = 0
for f in liste {
    do { anzahl += try vergleiche(f) }
    catch { print(error); exit(1) }
}
print("48 Rechnungen, \(anzahl) Teilschritte in zwei Durchgängen und 16 nicht zugelassene Ausdrücke geprüft.")
