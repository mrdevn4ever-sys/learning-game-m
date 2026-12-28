// Offene Rechenprobe mit 24 × 24 Nennerpaaren und 19 × 19 Zählerpaaren.
// Pro Nennerpaar entfallen 19 Divisionen durch null. Übrig bleiben
// 24 × 24 × (5 × 19 × 19 − 19) = 1’028’736 unterschiedliche Eingaben.
//
// Separater Linux-Lauf ab der Wurzel des Repositorys mit swiftc im PATH (Swift 6.2).
// Die beiden Bruchdateien werden in einem eigenen Modul kompiliert.
/*
set -eu
T=$(mktemp -d)
swiftc -O -swift-version 6 -module-cache-path "$T/Mod" -parse-as-library \
  -emit-library -emit-module -module-name TaskEngine -emit-module-path "$T/TaskEngine.swiftmodule" \
  -o "$T/libTaskEngine.so" produkt/Packages/Sources/TaskEngine/Bruchwerkstatt.swift \
  produkt/Packages/Sources/TaskEngine/Bruchfolge.swift
swiftc -O -swift-version 6 -module-cache-path "$T/Mod" -I "$T" -L "$T" -lTaskEngine \
  -o "$T/Bruchreihen" steuerung/werkzeuge/lernreise/Bruchreihen.swift
LD_LIBRARY_PATH="$T${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}" "$T/Bruchreihen"
*/
import TaskEngine

let zahlen = [-99, -75, -49, -25, -24, -19, -6, -3, -1, 0, 1, 3, 6, 19, 24, 25, 49, 75, 99]
var anzahl = 0
for m in 1...24 {
    for n in 1...24 {
        for x in zahlen {
            for y in zahlen {
                for op in ["+", "-", "*", "÷", "?"] where !(y == 0 && op == "÷") {
                    let alt = try Bruchwerkstatt("\(x)/\(m) \(op) \(y)/\(n)")
                    let f = alt.folge
                    let a = f.links.zähler, b = f.rechts.zähler
                    let l = f.links.nenner, r = f.rechts.nenner
                    func prüfe(_ stimmt: Bool, _ grund: String) {
                        guard stimmt else {
                            fatalError("\(grund) bei \(alt.aufgabe) → \(f.aufgabe)")
                        }
                    }
                    prüfe(f.art == alt.art && (l == 1) == (m == 1) && (r == 1) == (n == 1),
                          "Rechenart oder Lage ganzer Zahlen geändert")
                    prüfe((1...99).contains(abs(a)) && (1...99).contains(abs(b)), "Zähler ausserhalb der Grenzen")
                    prüfe((1...24).contains(l) && (1...24).contains(r), "Nenner ausserhalb der Grenzen")
                    prüfe((l % r == 0) == (m % n == 0) && (r % l == 0) == (n % m == 0),
                          "Andere Erweiterung benötigt")
                    if op == "?" {
                        prüfe((x * n - y * m).signum() != (a * r - b * l).signum(), "Vergleichszeichen wiederholt")
                        let soll = a * r < b * l ? "<" : a * r > b * l ? ">" : "="
                        prüfe(f.ergebnis == nil && f.schritte.last?.antwort == soll, "Falsches Vergleichszeichen")
                    } else {
                        prüfe((x < 0) == (a < 0) && (y < 0) == (b < 0), "Vorzeichen der Zahlen verändert")
                        let z: Int, d: Int
                        switch op {
                        case "+": (z, d) = (a * r + b * l, r * l)
                        case "-": (z, d) = (a * r - b * l, r * l)
                        case "*": (z, d) = (a * b, r * l)
                        case "÷": (z, d) = (a * r, b * l)
                        default: fatalError("Unbekannte Operation \(op)")
                        }
                        guard let neu = f.ergebnis, let vorher = alt.ergebnis else {
                            fatalError("Fehlendes Ergebnis bei \(alt.aufgabe) → \(f.aufgabe)")
                        }
                        prüfe(z * neu.nenner == neu.zähler * d, "Falscher Wert der neuen Aufgabe")
                        prüfe(z * vorher.nenner != vorher.zähler * d, "Gleiches Ergebnis")
                        if op == "+" || op == "-" {
                            prüfe((vorher.zähler < 0) == (neu.zähler < 0), "Vorzeichen des Ergebnisses verändert")
                        }
                    }
                    if m == 1 && n == 1 { prüfe(f.folge != alt, "Zweierzyklus bei ganzen Zahlen") }
                    anzahl += 1
                }
            }
        }
    }
}
guard anzahl == 1_028_736 else { fatalError("Unvollständige Probe mit \(anzahl) Eingaben") }
print("\(anzahl) Ausgangsaufgaben mit Folgeaufgabe geprüft, keine Abweichung.")
