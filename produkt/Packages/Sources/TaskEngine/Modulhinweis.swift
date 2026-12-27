import Foundation

/// Antworten werden beim Start gemischt. Vor der Verwendung muss der
/// vollständige Wortlaut der beiden ursprünglichen Optionen noch passen.
struct Modulhinweis: Decodable, Sendable {
    struct Weg: Decodable, Sendable {
        let wahl, text: String
    }
    let id, frage: String
    let wege: [Weg]

    static func lesen(_ daten: Data) -> [String: [String: String]] {
        guard let liste = try? JSONDecoder().decode([Self].self, from: daten), liste.count == 294 else { return [:] }
        var ergebnis = [String: [String: String]]()
        var texte = Set<String>()
        for zeile in liste {
            guard ergebnis[zeile.id] == nil, zeile.id.hasPrefix("modul-v1-A-") || zeile.id.hasPrefix("modul-v1-B-"),
                  let frage = Modulfrage.finden(zeile.id), frage.karte.frage == zeile.frage,
                  zeile.wege.count == 2, frage.karte.richtig == 0,
                  zeile.wege.map(\.wahl) == Array(frage.karte.antworten.dropFirst()) else { return [:] }
            for weg in zeile.wege {
                guard (15...185).contains(weg.text.count), texte.insert(weg.text).inserted,
                      weg.text != frage.karte.grund, weg.text != frage.karte.tipp else { return [:] }
                ergebnis[zeile.id, default: [:]][weg.wahl] = weg.text
            }
        }
        return ergebnis
    }

    static let alle = lesen(Data(inhalt.utf8))
}
