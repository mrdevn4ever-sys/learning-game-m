import InputKit
import TaskEngine

/// Die Referenzwerte und die Varianten für ungültige Antworten kommen über
/// die Standardeingabe. Aus dem App-Code kommt ausschliesslich der Istwert.
func stellen(_ art: Stellenblatt.Art, _ text: String) -> String {
    var blatt = Stellenblatt(art)
    for (i, c) in text.enumerated() {
        if i > 0 {
            precondition(blatt.canAdd)
            blatt.add()
        }
        blatt.choose(String(c))
        precondition(blatt.confirmedText == nil && !blatt.current.confirmed)
        precondition(blatt.current.choice == String(c))
        blatt.confirm()
    }
    precondition(blatt.confirmedText == text, "Übergabe \(text)")
    return text
}

var aufgaben = 0
var schritte = 0
var unklar = 0
var abweichend = 0
var gleichwertig = 0
while let zeile = readLine() {
    let felder = zeile.split(separator: "\t").map(String.init)
    precondition(felder.count == 3)
    let rechnung = try Bruchwerkstatt(stellen(.bruchaufgabe, felder[0]))
    let erwartet = felder[2].split(separator: ",").map(String.init)
    precondition(rechnung.schritte.count == erwartet.count, zeile)
    precondition((rechnung.ergebnis?.text ?? rechnung.schritte.last?.antwort) == felder[1], zeile)
    for (i, s) in rechnung.schritte.enumerated() {
        let paar = erwartet[i].split(separator: "|").map(String.init)
        precondition((2...3).contains(paar.count))
        let wert = s.istVergleich ? paar[0] : stellen(.bruchwert, paar[0])
        let falsch = s.istVergleich ? paar[1] : stellen(.bruchwert, paar[1])
        var spur = Bruchspur()
        precondition(spur.prüfen("", bei: s) == .leer)
        precondition(spur.prüfen("1/0", bei: s) == .ungültig)
        precondition(!spur.anders && !spur.fertig)
        unklar += 2
        precondition(spur.prüfen(falsch, bei: s) == .anders, "\(zeile), Schritt \(i)")
        precondition(!s.hinweis(zu: falsch).isEmpty && spur.anders && !spur.fertig)
        abweichend += 1
        if paar.count == 3 {
            let roh = stellen(.bruchwert, paar[2])
            precondition(spur.prüfen(roh, bei: s) == .kürzen, "\(zeile), Schritt \(i)")
            precondition(spur.kürzen && !spur.fertig)
            gleichwertig += 1
        }
        precondition(spur.prüfen(wert, bei: s) == .passt && spur.passend, "\(zeile), Schritt \(i)")
        precondition(spur.prüfen(falsch, bei: s) == nil && !spur.gezeigt)
        schritte += 1
    }
    aufgaben += 1
}
print(aufgaben, schritte, abweichend, unklar, gleichwertig)
