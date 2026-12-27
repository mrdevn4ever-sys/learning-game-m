import TaskEngine
import Foundation

struct Weg: Encodable {
    let kanton: String
    let klasse: Int
    let fach: String
    let titel: String
    let abschnitte: [String]
    let lektionen: [String]
    let anwendungen: [String]
    let wortpaare: Int
}

var wege = [Weg]()
for ort in Reisekanton.allCases {
    for klasse in 1...6 {
        for fach in ort.fächer(stufe: klasse) {
            guard let pfad = Lernpfad(fach: fach, stufe: klasse, kanton: ort) else {
                fatalError("Kein Weg für \(ort.rawValue) \(klasse) \(fach.rawValue)")
            }
            let ids = pfad.abschnitte.flatMap { $0.lektionen }.map(\.id)
            let seiten = Lernmaterial.fachthemen(fach: fach, stufe: klasse, kanton: ort)
            precondition(ids.sorted() == seiten.map(\.id).sorted() && Set(ids).count == ids.count)
            let anwendungen = pfad.anwendungen.map(\.id)
            precondition(!anwendungen.isEmpty)
            let anzahl = ids.reduce(0) { $0 + Wortschatz.für($1).count }
            wege.append(Weg(kanton: ort == .luzern ? "LU" : "BE", klasse: klasse, fach: fach.rawValue,
                            titel: fach.titel, abschnitte: pfad.abschnitte.map(\.id), lektionen: ids,
                            anwendungen: anwendungen, wortpaare: anzahl))
        }
    }
}
let karten = ReiseKarten.aktuell + ReiseVertiefung.aktuell
let atelier = (1...6).flatMap { Matheatelier.serien($0) }.flatMap { $0 }.map(\.id)
struct Bestand: Encodable {
    let wege: [Weg]
    let karten: [String]
    let atelier: [String]
}
let ergebnis = Bestand(wege: wege, karten: karten.map(\.id), atelier: atelier)
FileHandle.standardOutput.write(try JSONEncoder().encode(ergebnis))
