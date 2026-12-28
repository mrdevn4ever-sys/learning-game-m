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

    public var hörteile: [Sprachstück] {
        // Hier gibt es nur feste Redaktionstexte und die Schutzmeldung.
        let text = rückmeldung ?? (frage + " " + format)
        return Formlesetext.teile(text, id: daten.abschnitt, fach: fach)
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

/// Die gleiche Aufgabe kann deutsche und fremdsprachige Zitate enthalten.
/// Die Zuordnung ist an die Aufgabe und den vollständigen Wortlaut gebunden.
enum Formlesetext {
    static let fremd: [String: Set<String>] = [
        "englisch-3-farbe-v1": [
            "Find the black hat."
        ],
        "englisch-3-gruss-v1": [
            "Afternoon",
            "Good",
            "Good afternoon",
            "Good morning",
            "Morning"
        ],
        "englisch-4-zahl-v1": [
            "Penguins",
            "Twenty",
            "We have twelve penguins and two seals.",
            "We need twenty eggs.",
            "penguins",
            "twelve",
            "twenty"
        ],
        "englisch-4-lage-v1": [
            "Next to",
            "On the bridge",
            "The bag is next to the chair.",
            "The ducks are on the bridge."
        ],
        "englisch-5-help-zusatz": [
            "At the crossing, go straight ahead.",
            "Backwards",
            "Move two spaces backwards.",
            "Straight ahead"
        ],
        "englisch-5-days-zusatz": [
            "Concert on Tuesday",
            "Friday",
            "Return the comic on Friday.",
            "Tuesday"
        ],
        "englisch-6-ausnahme-v1": [
            "Except Monday",
            "Except Sunday",
            "The pool opens at nine every day except Monday.",
            "We feed the fish at eight every day except Sunday. On Sunday we feed them at ten."
        ],
        "englisch-6-zeitfolge-v1": [
            "-ed",
            "After",
            "First",
            "First we packed our bags. Then we left.",
            "We danced after we sang a song.",
            "pack",
            "packed",
            "sang"
        ],
        "franzoesisch-3-gruss-v1": [
            "C’est ma tante.",
            "C’est mon oncle.",
            "Ma tante",
            "Mon oncle"
        ],
        "franzoesisch-3-animaux-zusatz": [
            "Cheval",
            "Gris",
            "brun",
            "un cheval brun",
            "un éléphant gris",
            "Éléphant"
        ],
        "franzoesisch-4-gout-zusatz": [
            "Je n’aime pas les fraises, mais j’aime les poires.",
            "J’aime",
            "J’aime les cerises.",
            "J’aime les poires",
            "Mais"
        ],
        "franzoesisch-4-ecole-zusatz": [
            "Ferme ton sac",
            "Ferme ton sac, puis prends ta veste.",
            "Ouvre ton livre.",
            "Puis",
            "Ton",
            "livre",
            "sac",
            "ton livre"
        ],
        "franzoesisch-4-semaine-zusatz": [
            "Mars",
            "avril",
            "janvier",
            "mois de mars",
            "mois d’octobre",
            "octobre"
        ],
        "franzoesisch-5-menge-v1": [
            "Quatorze",
            "Tomates",
            "Vingt",
            "quatorze tomates et quatre concombres",
            "tomates",
            "trois",
            "vingt-trois",
            "vingt-trois ballons"
        ],
        "franzoesisch-5-ville-zusatz": [
            "En haut",
            "Regarde en haut !",
            "Va tout droit."
        ],
        "franzoesisch-6-verneinung-v1": [
            "Il part mardi",
            "Le train ne part pas lundi. Il part mardi à huit heures.",
            "Ne … pas",
            "Pas de cours",
            "Pas de cours mercredi. Le cours a lieu jeudi.",
            "jeudi"
        ],
        "franzoesisch-6-meteo-zusatz": [
            "Il grêle",
            "Il tonne",
            "Je reste à la maison parce qu’il grêle.",
            "Le chien se cache",
            "Le chien se cache parce qu’il tonne."
        ]
    ]

    static func teile(_ s: String, id: String, fach: Reisefach) -> [Sprachstück] {
        var teile = [Sprachstück]()
        var deutsch = ""
        func ergänzen() {
            let wert = deutsch.trimmingCharacters(in: .whitespacesAndNewlines)
            if wert.contains(where: { $0.isLetter || $0.isNumber }) {
                teile.append(Sprachstück(text: wert, fach: .deutsch))
            }
            deutsch = ""
        }
        let stücke = s.split(omittingEmptySubsequences: false) { $0 == "«" || $0 == "»" }
        for (i, inhalt) in stücke.enumerated() {
            let text = String(inhalt)
            if i.isMultiple(of: 2) {
                deutsch += text
            } else if (fach == .englisch || fach == .franzoesisch), fremd[id]?.contains(text) == true {
                ergänzen()
                teile.append(Sprachstück(text: text, fach: fach))
            } else if (id == "informatik-4-pixel-v2" && text == "0110") ||
                        (id == "informatik-6-schleifen-v1" && text == "LALAZ") ||
                        (id == "musik-3-melodie-v1" && text == "THHT") {
                deutsch += text.map { String($0) }.joined(separator: ", ")
            } else {
                deutsch += "«" + text + "»"
            }
        }
        ergänzen()
        return teile
    }
}
