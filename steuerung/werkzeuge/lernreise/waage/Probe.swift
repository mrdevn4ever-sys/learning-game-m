import Foundation
import TaskEngine

@main
struct Waagenprobe {
    // Die Gleichung wird unabhängig von der App aus drei Zahlen gebaut.
    // Die erwartete Einsetzung wird vor dem Lesen der Aufgabe bestimmt.
    static func prüfen(_ start: Int) -> Int {
        let a = start / 10_000
        let b = start / 100 % 100
        let c = start % 100
        let total = a + b
        let seite = "\(a) + \(b)"
        let form: String
        let gesucht: Int
        if c > total {
            form = "\(c) − ?"
            gesucht = c - total
        } else {
            switch (a + c) % 3 {
            case 0:
                form = "? + \(c)"
                gesucht = total - c
            case 1:
                form = "\(c) + ?"
                gesucht = total - c
            default:
                form = "? − \(c)"
                gesucht = total + c
            }
        }
        let links = (a + b + c).isMultiple(of: 2)
        let text = links ? "\(form) = \(seite)" : "\(seite) = \(form)"
        guard let w = Rechenwaage(text), let klar = w.prüfen(String(gesucht)),
              klar.stimmt, klar.links == total, klar.rechts == total,
              klar.eingesetzt.contains(" = "),
              let daneben = w.prüfen(String(gesucht + 1)), !daneben.stimmt,
              abs(daneben.links - daneben.rechts) == 1,
              (links ? daneben.rechts : daneben.links) == total,
              daneben.eingesetzt.contains(" ≠ ") else { fatalError("Eingabe \(start)") }
        let neu = w.nächste
        let teile = neu.aufgabe.components(separatedBy: " = ")
        guard teile.count == 2, teile[links ? 1 : 0].contains("□"),
              neu.prüfen(String(gesucht))?.stimmt == false else { fatalError("Wechsel \(start)") }
        // Geradengleichung aus zwei Einsetzungen in die sichtbaren Terme.
        // Differenz muss Steigung +1 oder -1 und genau eine Nullstelle haben.
        func wert(_ term: String, _ x: Int) -> Int {
            let zeile = term.split(separator: " ")
            guard zeile.count == 3 else { fatalError("Aufbau \(start)") }
            func zahl(_ s: Substring) -> Int {
                if s == "□" { return x }
                guard let n = Int(s), (0...999).contains(n) else { fatalError("Zahl \(start)") }
                return n
            }
            let l = zahl(zeile[0]), r = zahl(zeile[2])
            if zeile[1] == "+" { return l + r }
            if zeile[1] == "−" { return l - r }
            fatalError("Operator \(start)")
        }
        let versatz = wert(teile[0], 0) - wert(teile[1], 0)
        let steigung = wert(teile[0], 1) - wert(teile[1], 1) - versatz
        let lücke = -versatz * steigung
        guard abs(steigung) == 1, (0...9999).contains(lücke), lücke != gesucht,
              wert(teile[0], lücke) == wert(teile[1], lücke),
              neu.prüfen(String(lücke))?.stimmt == true else { fatalError("Neue Zahl \(start)") }
        return gesucht == 0 ? 1 : 0
    }

    static func main() {
        guard CommandLine.arguments.count == 2, let teil = Int(CommandLine.arguments[1]),
              (0..<4).contains(teil) else { fatalError("Teil") }
        var null = 0, anzahl = 0
        for i in stride(from: teil, to: 1_000_000, by: 4) {
            null += prüfen(i)
            anzahl += 1
        }
        precondition(anzahl == 250_000)
        print("RECHENWAAGE-V1", teil, anzahl, null)
    }
}
