import Foundation
import InputKit
import RecognitionKit
import TaskEngine

// Synthetische Vorlage für die Ziffern 1 und 6 aus den offenen Erkennertests.
// Die 6 wird absichtlich durch eine andere Zahl ersetzt. Das ist eine
// Bedienprobe und keine Messung der Erkennungsgenauigkeit bei Kindern.
let vorlagen: [[(Double, Double)]] = [
    [(11,34),(45,0),(44,100)],
    [(53,0),(29,12),(5,40),(0,68),(8,90),(26,100),(49,94),(60,76),(57,54),(40,44),(21,44),(4,58)]
]
let leser = SymbolReader()

for faktor in [0.65, 1.0, 1.35, 2.0] {
    let striche = vorlagen.map { punkte in
        StrokeInput(strokes: [punkte.enumerated().map { i, p in
            StrokePoint(x: 30 + p.0 * faktor, y: 30 + p.1 * faktor, elapsed: Double(i * i) / 120)
        }])
    }
    precondition(leser.suggest(striche, expected: .digits) == "16")
    var b = SymbolSheet()
    b.preview(leser.suggest(striche[0], expected: .digits))
    precondition(b.confirmedText == nil)
    b.confirm()
    b.add()
    b.preview(leser.suggest(striche[1], expected: .digits))
    precondition(b.confirmedText == nil && b.current.choice == "6")
    b.choose("5")
    precondition(b.confirmedText == nil)
    b.confirm()
    guard let zahl = Blattzahl(bestätigt: b.confirmedText, ausVorschau: b.fields.map(\.previewed),
                               gezeigteLesart: { leser.suggest(striche[$0], expected: .digits) }) else {
        fatalError("Bestätigte Korrektur fehlt")
    }
    precondition(zahl.text == "15" && zahl.vorschlagKorrigiert && zahl.vorschlagBestätigt)
    b.removeLast()
    b.add()
    b.choose("7")
    b.choose("5")
    b.confirm()
    let tippen = Blattzahl(bestätigt: b.confirmedText, ausVorschau: b.fields.map(\.previewed)) { index in
        index == 0 ? leser.suggest(striche[0], expected: .digits) : nil
    }
    precondition(tippen?.vorschlagKorrigiert == false && tippen?.text == "15")
    for kanton in Reisekanton.allCases {
        var heft = Lernreise()
        if kanton != heft.kanton { precondition(heft.anwenden(.profil(kanton, 1), zeit: 1)) }
        for a: Legeweg.Aktion in [.öffnen(.start), .mengen(8, 7), .daneben,
                                  .bestätigen(Int(zahl.text), zahl.vorschlagKorrigiert ? .korrigiert : .blatt),
                                  .schliessen] {
            precondition(heft.anwenden(.legewegV1(a), zeit: 2))
        }
        let belege = heft.legeeinträge
        precondition(belege.count == 1 && belege[0].kanton == kanton && belege[0].zahl == 15)
        precondition(belege[0].vergleich.zahlPasst == true && belege[0].vergleich.bild == .doppelt(7, 1))
        precondition(heft.bericht().contains("berichtigt") && !heft.bericht().contains("16"))
        precondition(heft.verlauf.isEmpty && heft.fachmerkliste.isEmpty)
    }
}
print("Vier Skalierungen, zwei Kantone. Acht bestätigte Korrekturen mit 7 + 7 + 1. Alle Tastenkontrollen bestanden.")
