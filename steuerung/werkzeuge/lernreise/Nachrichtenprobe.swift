import Foundation
import TaskEngine

// Separates Prüfprogramm. Keine Zweitantwort wird mit der App ausgeliefert.
// Pro Nachricht zwei sinngetreue Fassungen und eine mit genau einer Abweichung.
guard CommandLine.arguments.count == 3 else { fatalError("Pfad zu post-zweitantworten.json und post-wechsel.json fehlt.") }
var antworten = try JSONDecoder().decode([String: [String]].self, from:
    Data(contentsOf: URL(fileURLWithPath: CommandLine.arguments[1])))
var getroffen = 0
var hinweise = 0
var falschBestätigt = 0
var weitere = try JSONDecoder().decode([String: [String]].self, from:
    Data(contentsOf: URL(fileURLWithPath: CommandLine.arguments[2])))
var zusätzlich = 0
var verwechselt = 0
for reihe in Sprachmittlung.alle {
    for (nummer, meldung) in reihe.meldungen.enumerated() {
        let id = "\(reihe.id)-\(nummer)"
        guard let drei = antworten.removeValue(forKey: id), drei.count == 3, Set(drei).count == 3,
              drei.allSatisfy({ !$0.isEmpty }) else { fatalError("Fehlende Antwort zu \(id)") }
        guard let paar = weitere.removeValue(forKey: id), paar.count == 2, paar[0] != paar[1],
              paar.allSatisfy({ !$0.isEmpty }) else { fatalError("Fehlendes Gegenpaar.") }
        if meldung.vergleichen(paar[0]) == .passend { zusätzlich += 1 }
        else { print(id, "weiterer Wortlaut offen") }
        if meldung.vergleichen(paar[1]) == .passend { verwechselt += 1 }
        for (i, text) in drei.enumerated() {
            let stand = meldung.vergleichen(text)
            switch (i, stand) {
            case (0...1, .passend): getroffen += 1
            case (2, .vergleichen): hinweise += 1
            case (2, .passend): falschBestätigt += 1
            default: print(id, i, stand)
            }
        }
    }
}
guard antworten.isEmpty else { fatalError("Antworten ohne zugehörige Nachricht.") }
print("Passend \(getroffen)/32 · gezielter Hinweis \(hinweise)/16 · falsch bestätigt \(falschBestätigt)/16")
print("Zweite Reihe · passend \(zusätzlich)/16 · falsch bestätigt \(verwechselt)/16")
if !weitere.isEmpty || falschBestätigt != 0 || getroffen != 32 || hinweise != 16
    || verwechselt != 0 || zusätzlich != 16 { exit(1) }
