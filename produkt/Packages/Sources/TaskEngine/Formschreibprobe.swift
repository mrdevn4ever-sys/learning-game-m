import Foundation

/// Freiwilliges zweites Beispiel. Dieser Typ hat absichtlich keine Abgabe,
/// keinen Journalzugriff und kein Feld für die Eingabe des Kindes.
public struct Formschreibprobe: Sendable {
    struct Inhalt: Decodable, Sendable {
        let abschnitt: String
        let art: Freifrage.Art
        let bezug, frage: String
        let loesungen: [String]
        let grund: String
    }

    static func lesen(_ text: String) -> [String: Inhalt] {
        guard let alle = try? JSONDecoder().decode([Inhalt].self, from: Data(text.utf8)),
              alle.count == 147, Set(alle.map(\.frage)).count == alle.count else { return [:] }
        var geprüft = [String: Inhalt]()
        for z in alle {
            guard geprüft[z.abschnitt] == nil, let v = Antwortspur.vorgaben[z.abschnitt],
                  let beispiel = Formübung.beispiele[z.abschnitt],
                  z.bezug == v.frage, z.art == v.art,
                  z.frage != v.frage, z.frage != beispiel.frage, z.grund != beispiel.grund,
                  (24...180).contains(z.frage.count), z.frage.hasSuffix("?"),
                  (20...175).contains(z.grund.count), z.grund.hasSuffix("."),
                  (1...12).contains(z.loesungen.count),
                  ([z.frage, z.grund] + z.loesungen).allSatisfy({ s in
                      s == s.trimmingCharacters(in: .whitespacesAndNewlines) &&
                      !s.contains("://") && !s.contains("@") && !s.contains("\n") && !s.contains("\r")
                  }) else { return [:] }
            let alt = v.passend + v.abweichend + v.weitere + Array(v.erneut.keys)
            let belegt = Set((alt + [beispiel.passt, beispiel.anders]).compactMap { Freifrage.norm($0, z.art) })
            let neu = Set(z.loesungen.compactMap { Freifrage.norm($0, z.art) })
            guard neu.count == z.loesungen.count, neu.isDisjoint(with: belegt),
                  z.loesungen.allSatisfy({ Lernsuche.schreibschutz([$0]) == nil }) else { return [:] }
            geprüft[z.abschnitt] = z
        }
        return geprüft
    }

    static let aufgaben = lesen(inhalt)
    private let daten: Inhalt
    public let fach: Reisefach
    public var frage: String { daten.frage }
    public var art: Freifrage.Art { daten.art }
    public var format: String {
        switch art {
        case .zahl: "Schreibe nur die Zahl in Ziffern, ohne Einheit."
        case .wort: "Schreibe nur den gesuchten Ausdruck."
        case .genau: "Achte genau auf die Schreibweise und alle Zeichen."
        }
    }

    init?(für id: String) {
        guard let z = Self.aufgaben[id], let f = Freifrage.finden(id) else { return nil }
        daten = z
        fach = f.fach
    }

    public enum Stand: Equatable, Sendable {
        case bereit, geschützt(String), form(String), offen, passt, verglichen
    }

    public private(set) var stand = Stand.bereit
    public var kannVergleichen: Bool { stand == .offen || stand == .passt }
    public var rückmeldung: String? {
        switch stand {
        case .bereit: nil
        case .geschützt(let text), .form(let text): text
        case .offen:
            "Diese Antwort kann ich hier nicht bestätigen. Probiere es erneut oder vergleiche deinen Weg. Hier wird nichts gewertet."
        case .passt:
            "Dein Eintrag passt zu diesem Beispiel. Schau dir an, wie du zur Antwort kommst."
        case .verglichen:
            "Eine passende Antwort ist «" + daten.loesungen[0] + "». " + daten.grund
        }
    }

    public mutating func neu() { stand = .bereit }

    public mutating func prüfen(_ text: String) {
        guard stand != .verglichen else { return }
        guard text.utf8.count <= 2048 else {
            stand = .geschützt("Der lange Text wurde entfernt. Schreibe höchstens 80 Zeichen und lass persönliche Angaben weg.")
            return
        }
        if let schutz = Lernsuche.schreibschutz([text]) {
            stand = .geschützt(schutz.text)
            return
        }
        guard text.utf8.count <= 320, text.count <= 80 else {
            stand = .geschützt("Der lange Text wurde entfernt. Schreibe höchstens 80 Zeichen.")
            return
        }
        guard let wert = Freifrage.norm(text, art) else {
            stand = .form(art == .zahl ? "Nutze eine bis vier Ziffern. Lass die Einheit weg." : "Schreibe zuerst deine Antwort.")
            return
        }
        stand = daten.loesungen.contains { Freifrage.norm($0, art) == wert } ? .passt : .offen
    }

    public mutating func vergleichen() {
        guard kannVergleichen else { return }
        stand = .verglichen
    }
}
