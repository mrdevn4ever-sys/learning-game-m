import Foundation

/// Getrennte Ein- und Ausgabe. Die App erhält weder eine Strategie noch Fallnamen.
private struct Schritt: Codable {
    let wahl: String?
    let hilfe, sicher: Bool

    enum CodingKeys: String, CodingKey { case wahl, hilfe, sicher }
    func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(wahl, forKey: .wahl)
        try c.encode(hilfe, forKey: .hilfe)
        try c.encode(sicher, forKey: .sicher)
    }
}

private struct Fall: Decodable {
    let id, gebiet: String
    let paar: String?
    let schritte: [Schritt]
}

private struct Antwort: Encodable {
    let art: String
    let hilfe, sicher: Bool
    let text: String
    let naechste: Int?

    enum CodingKeys: String, CodingKey { case art, hilfe, sicher, text, naechste }
    func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(art, forKey: .art)
        try c.encode(hilfe, forKey: .hilfe)
        try c.encode(sicher, forKey: .sicher)
        try c.encode(text, forKey: .text)
        try c.encode(naechste, forKey: .naechste)
    }
}

private struct Ergebnis: Encodable {
    let id, gebiet: String
    let paar: String?
    let schritte: [Schritt]
    let ausgabe: [Antwort]

    enum CodingKeys: String, CodingKey { case id, gebiet, paar, schritte, ausgabe }
    func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(id, forKey: .id)
        try c.encode(gebiet, forKey: .gebiet)
        try c.encode(paar, forKey: .paar)
        try c.encode(schritte, forKey: .schritte)
        try c.encode(ausgabe, forKey: .ausgabe)
    }
}

private enum Fehler: Error { case eingabe, zug, ausgabe }

@main
struct Lernprobe {
    private static func spielen(_ probe: Fall) throws -> Ergebnis {
        guard let gebiet = Denkgebiet(rawValue: probe.gebiet), probe.schritte.count == 3 else { throw Fehler.eingabe }
        var buch = Denkbuch()
        var ausgabe = [Antwort]()
        func aktuell() -> Denkkennung { buch.kennung(gebiet, ort: "Luzern", klasse: 3) }
        for (n, s) in probe.schritte.enumerated() {
            if s.hilfe {
                let id = aktuell()
                guard buch.anwenden(id, .hilfe, zeit: 100) else { throw Fehler.zug }
            }
            let id = aktuell()
            let index = try s.wahl.map { wahl in
                guard let i = id.aufgabe.antworten.firstIndex(of: wahl) else { throw Fehler.eingabe }
                return i
            }
            guard id.schritt == n, buch.anwenden(id, .antwort(index, sicher: s.sicher), zeit: 100),
                  let b = buch.runde(aktuell()).last else { throw Fehler.zug }
            let ende = aktuell()
            let weiter = buch.anwenden(ende, .weiter, zeit: 100)
            guard weiter || buch.termin(ende) != nil else { throw Fehler.ausgabe }
            ausgabe.append(Antwort(art: b.art.rawValue, hilfe: b.id.hilfen > 0, sicher: b.sicher,
                                   text: b.text, naechste: weiter ? aktuell().schritt : nil))
        }
        return Ergebnis(id: probe.id, gebiet: probe.gebiet, paar: probe.paar, schritte: probe.schritte, ausgabe: ausgabe)
    }

    static func main() throws {
        let daten = FileHandle.standardInput.readDataToEndOfFile()
        let fälle = try JSONDecoder().decode([Fall].self, from: daten)
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        FileHandle.standardOutput.write(try encoder.encode(fälle.map(spielen)))
    }
}
