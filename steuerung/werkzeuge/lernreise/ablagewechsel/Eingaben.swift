import Foundation
import TaskEngine

// Dieselben Eingaben in zwei getrennten Prozessen. Dem Swift-Programm
// werden weder Lösungsschlüssel noch erwartete Hinweise übergeben.
private struct Auftrag: Decodable {
    let nr: Int
    let quelle, code, eingabe: String
}

private struct Ergebnis: Encodable {
    let nr: Int
    let urteil: String
    let schreibvergleich: Bool
    let eingabehilfe: Bool
}

private enum Fehler: Error {
    case eingabe(Int), zustand(Int)
}

private func station(_ a: Auftrag) throws -> Ergebnis {
    guard let s = Lernstation.finden(a.code) else { throw Fehler.eingabe(a.nr) }
    let gelesen = s.lesen(a.eingabe)
    let hilfe: Bool
    #if HEUTE
    switch s.vergleichen(a.eingabe) {
    case .erkannt(let e):
        guard e == gelesen else { throw Fehler.zustand(a.nr) }
        hilfe = false
    case .offen(let grund):
        guard gelesen == nil, grund.text.hasPrefix("Die Frage bleibt offen. "),
              grund.text.count > 30 else { throw Fehler.zustand(a.nr) }
        hilfe = true
    }
    #else
    hilfe = false
    #endif
    let wert: String
    switch gelesen {
    case .wort(let i):
        guard s.antworten.indices.contains(i), !s.zahlenfrage else { throw Fehler.zustand(a.nr) }
        wert = i == s.richtig ? "passt" : "weicht"
    case .umschreibung:
        guard s.varianten?.isEmpty == false else { throw Fehler.zustand(a.nr) }
        wert = "passt"
    case .zahl(let zahl):
        guard s.zahlenfrage else { throw Fehler.zustand(a.nr) }
        wert = zahl == .passend ? "passt" : "weicht"
    case .wahl: throw Fehler.zustand(a.nr)
    case nil: wert = "offen"
    }
    return Ergebnis(nr: a.nr, urteil: wert, schreibvergleich: false, eingabehilfe: hilfe)
}

private func freifrage(_ a: Auftrag) throws -> Ergebnis {
    guard let f = Freifrage.finden(a.code) else { throw Fehler.eingabe(a.nr) }
    let wert: String
    switch f.prüfen(a.eingabe) {
    case .erkannt(let b): wert = b.passt ? "passt" : "weicht"
    case .offen, .zurück: wert = "offen"
    }
    let vergleich = f.schreibvergleich(a.eingabe) != nil
    guard !vergleich || wert == "passt" else { throw Fehler.zustand(a.nr) }
    return Ergebnis(nr: a.nr, urteil: wert, schreibvergleich: vergleich, eingabehilfe: false)
}

@main
enum Eingaben {
    static func main() throws {
        let decoder = JSONDecoder()
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys, .withoutEscapingSlashes]
        var n = 0
        while let zeile = readLine() {
            n += 1
            let a = try decoder.decode(Auftrag.self, from: Data(zeile.utf8))
            guard n == a.nr else { throw Fehler.eingabe(n) }
            let e: Ergebnis
            switch a.quelle {
            case "mathe", "sprachen", "hefte": e = try station(a)
            case "heft": e = try freifrage(a)
            default: throw Fehler.eingabe(n)
            }
            var roh = try encoder.encode(e)
            roh.append(10)
            try FileHandle.standardOutput.write(contentsOf: roh)
        }
        guard n > 0 else { throw Fehler.eingabe(0) }
    }
}
