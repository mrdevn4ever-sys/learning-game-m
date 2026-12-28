import InputKit
import RecognitionKit
import TaskEngine

// Offene technische Gegenprobe. Erst bestätigte Texte an die Fachlogik geben.
// Uhr, Geld und Masse verwenden eine Trenntaste, Terme einzelne Zeichen.
func tasten(_ art: Stellenblatt.Art, _ text: String) -> Stellenblatt {
    var blatt = Stellenblatt(art)
    for c in text {
        if art != .rechnung && ":.,".contains(c) {
            precondition(blatt.canSplit)
            blatt.split()
            precondition(blatt.confirmedText == nil)
            continue
        }
        if blatt.current.confirmed {
            precondition(blatt.canAdd)
            blatt.add()
        }
        blatt.choose(String(c))
        precondition(blatt.current.choice == String(c) && blatt.confirmedText == nil)
        blatt.confirm()
    }
    return blatt
}

func eingabe(_ art: Stellenblatt.Art, _ text: String) -> String {
    guard let wert = tasten(art, text).confirmedText, wert == text else {
        fatalError("Zeichenfolge verändert · \(art) · \(text)")
    }
    return wert
}

func uhr(_ n: Int) -> String {
    let h = n / 60, m = n % 60
    return "\(h):" + (m < 10 ? "0" : "") + String(m)
}

for start in 0..<1_440 {
    var e = Messhilfe.Eingabe(.ankunft)
    e.eins = eingabe(.uhr, uhr(start))
    e.zwei = eingabe(.ganz, "37")
    let reise = try e.aufgabe()
    let ende = (start + 37) % 1_440
    let tag: Messhilfe.Deutung.Wahl = start + 37 >= 1_440 ? .morgen : .heute
    let ziel = eingabe(.uhr, uhr(ende))
    precondition(Matheatelier.Format.uhrzeit.lesen(ziel) == ende)
    precondition(reise.abschliessen(ziel, mit: tag).passend)
    precondition(!reise.abschliessen(e.eins, mit: tag).passend)
    precondition(!reise.abschliessen(ziel, mit: tag == .heute ? .morgen : .heute).passend)
}
for zeit in ["0", "12:0", "24:00", "08:60", "9:"] {
    precondition(tasten(.uhr, zeit).confirmedText == nil)
}
for geld in ["1.", "3.5"] { precondition(tasten(.geld, geld).confirmedText == nil) }

for (a, b, summe, rp) in [("0", "0.00", "0.00", "0"), ("0.05", "3.95", "4.00", "400"),
                          ("99999.99", "99999.99", "199999.98", "19999998")] {
    var e = Messhilfe.Eingabe(.zusammen)
    e.eins = eingabe(.geld, a)
    e.zwei = eingabe(.geld, b)
    let kasse = try e.aufgabe()
    precondition(kasse.schritte[2].prüfen(eingabe(.ganz, rp)).passend)
    precondition(kasse.abschliessen(eingabe(.geld, summe), mit: nil).passend)
    precondition(!kasse.abschliessen(eingabe(.geld, "0.01"), mit: nil).passend)
}

// Je eine kleinste Menge (mm, mg, ml) in beiden Schreibweisen.
let gruppen: [(Messhilfe.Art, [(Messhilfe.Einheit, String)])] = [
    (.laenge, [(.mm, "1"), (.cm, "0,1"), (.dm, "0,01"), (.m, "0,001"), (.km, "0,000001")]),
    (.gewicht, [(.mg, "1"), (.g, "0,001"), (.kg, "0,000001"), (.t, "0,000000001")]),
    (.inhalt, [(.ml, "1"), (.cl, "0,1"), (.dl, "0,01"), (.l, "0,001")])
]
var richtungen = 0
for (art, liste) in gruppen {
    for (von, a) in liste {
        for (nach, b) in liste where von != nach {
            var e = Messhilfe.Eingabe(art)
            e.von = von
            e.nach = nach
            e.eins = eingabe(.mass, a)
            let messung = try e.aufgabe()
            precondition(messung.abschliessen(eingabe(.mass, b), mit: nil).passend)
            precondition(!messung.abschliessen(e.eins, mit: nil).passend)
            richtungen += 1
        }
    }
}
precondition(richtungen == 44)

let atelier: [(Int, Int, Stellenblatt.Art, String)] = [
    (2, 0, .ganz, "28"), (3, 0, .geld, "3.65"), (4, 0, .uhr, "08:05"), (5, 1, .mass, "1,70")
]
for (stufe, reihe, art, richtig) in atelier {
    let aufgabe = Matheatelier.serien(stufe)[reihe][0]
    var blatt = tasten(art, richtig)
    precondition(aufgabe.abgleich(blatt.confirmedText!) == .passt)
    let i = blatt.fields.count - 1
    let original = blatt.fields[i].choice!
    blatt.drawingChanged(at: i)
    blatt.preview(nil)
    blatt.confirm()
    precondition(blatt.confirmedText == nil)
    blatt.preview("9") // bewusst eingesetzte künstliche Lesart
    precondition(blatt.confirmedText == nil)
    blatt.confirm()
    precondition(aufgabe.abgleich(blatt.confirmedText!) == .prüfen)
    blatt.disablePreview()
    precondition(blatt.confirmedText == nil && blatt.fields.dropLast().allSatisfy(\.confirmed))
    blatt.choose(original)
    precondition(blatt.confirmedText == nil)
    blatt.confirm()
    precondition(blatt.confirmedText == richtig && aufgabe.abgleich(blatt.confirmedText!) == .passt)
}

let terme = [("(1,5−2)×4", "−0,5", "−2"), ("1÷8+2", "0,125", "2,125"),
             ("999999×999999−1", "999998000001", "999998000000")]
for (text, zwischen, ziel) in terme {
    let start = try Rechenschritte.lesen(eingabe(.rechnung, text))
    let teil = start.teile[0]
    precondition(start.ersetzen(teil, durch: eingabe(.zwischenwert, "0")) == nil)
    let weiter = start.ersetzen(teil, durch: eingabe(.zwischenwert, zwischen))
    precondition(weiter?.anzahl == 1 && weiter?.prüfen(eingabe(.zwischenwert, ziel)) == true)
    precondition(start.prüfen(eingabe(.vorzeichen, "−1")) == false)
}
for text in ["1÷0", "0,000001÷2", "2×", "2×(1+3", "1,,2+3"] {
    precondition(Rechenschritte(eingabe(.rechnung, text)) == nil)
}

// Getrennt von Tastentests und eingesetzten Lesarten. Offene synthetische
// Pfade aus SymbolReaderTests gehen tatsächlich durch den Zeichenerkenner.
// Absichtliche Änderung 1 − 6 zu 1 − 5, keine gemessene Fehllesung.
let vorlagen: [[(Double, Double)]] = [
    [(11,34),(45,0),(44,100)],
    [(2,50),(20,49),(44,51),(63,50),(98,53)],
    [(53,0),(29,12),(5,40),(0,68),(8,90),(26,100),(49,94),(60,76),(57,54),(40,44),(21,44),(4,58)]
]
for faktor in [0.65, 1.0, 1.35, 2.0] {
    var blatt = Stellenblatt(.rechnung)
    for (i, pfad) in vorlagen.enumerated() {
        if i > 0 { blatt.add() }
        let strich = StrokeInput(strokes: [pfad.enumerated().map { n, p in
            StrokePoint(x: 30 + p.0 * faktor, y: 30 + p.1 * faktor, elapsed: Double(n * n) / 120)
        }])
        blatt.preview(SymbolReader().suggest(strich, expected: .digitsAndOperators))
        precondition(blatt.confirmedText == nil && blatt.current.choice == ["1", "−", "6"][i])
        if i == 2 { blatt.choose("5") }
        blatt.confirm()
    }
    precondition(blatt.confirmedText == "1−5")
    let term = try Rechenschritte.lesen(blatt.confirmedText!)
    precondition(term.prüfen(eingabe(.vorzeichen, "−4")) == true)
    precondition(term.prüfen(eingabe(.vorzeichen, "−5")) == false)
    blatt.drawingChanged(at: 1)
    blatt.preview(SymbolReader().suggest(StrokeInput(strokes: []), expected: .digitsAndOperators))
    blatt.confirm()
    precondition(blatt.confirmedText == nil && blatt.fields[2].confirmed)
}
print("Tasten · 1440 Fahrten, 3 Summen, 44 Umrechnungen, 3 Rechnungen und Gegenproben bestanden.")
print("Matheatelier · 4 Korrekturen mit künstlich eingesetzten Lesarten bestanden.")
print("SymbolReader · 4 synthetische Strichfolgen mit Tastenänderung und Leerfeld bestanden.")
