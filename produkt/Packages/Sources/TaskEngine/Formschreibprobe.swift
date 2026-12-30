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

    /// Eine Meldung und ihre Tipps teilen sich die Feldfassung. Der zuletzt
    /// angeforderte Leseschritt hat Vorrang, auch wenn die Tastatur nachläuft.
    public enum Leseziel: Hashable, Sendable {
        case aufgabe, eingabe, antwort, vergleich, hilfe(Int)
    }

    public struct Lesewunsch: Equatable, Sendable {
        public let fassung: UUID
        public let ziel: Leseziel
    }

    public private(set) var lesewunsch: Lesewunsch?

    private mutating func zeige(_ ziel: Leseziel) {
        lesewunsch = Lesewunsch(fassung: fassung, ziel: ziel)
    }

    public func erlaubt(_ wunsch: Lesewunsch, aktiv: Bool) -> Bool {
        aktiv && wunsch.fassung == fassung && wunsch == lesewunsch
    }

    public private(set) var stand = Stand.bereit
    public var kannVergleichen: Bool { stand == .offen || stand == .passt }
    public var rückmeldung: String? {
        switch stand {
        case .bereit: nil
        case .geschützt(let text), .form(let text): text
        case .offen:
            "Diese Antwort kann ich hier nicht bestätigen. Probiere es erneut oder vergleiche deinen Weg. Hier wird nichts gewertet." + (formspur.map { " " + $0 } ?? "")
        case .passt:
            "Dein Eintrag passt zu diesem Beispiel. " + weiterdenken
        case .verglichen:
            "Eine passende Antwort ist «" + daten.loesungen[0] + "». " + daten.grund
        }
    }

    // Nur die Form der Eingabe beschreiben. Der Text des Kindes und
    // die Lösung fliessen weder in die Meldung noch in die Sprachausgabe.
    private var formspur: String?

    private func zeichenhinweis(_ s: String) -> String? {
        guard art == .genau else { return nil }
        switch daten.abschnitt {
        case "informatik-4-pixel-v2":
            if s.contains(where: \.isWhitespace) { return "Schreibe die vier Ziffern direkt nebeneinander." }
            if !s.allSatisfy({ $0 == "0" || $0 == "1" }) { return "Für jedes Licht brauchst du eine Null oder eine Eins." }
            if s.count != 4 { return "Zähle die vier Lichter ab. Für jedes brauchst du eine Stelle, auch für ein ausgeschaltetes Licht." }
        case "informatik-6-schleifen-v1":
            if s.contains(where: \.isWhitespace) { return "Lass zwischen den Buchstaben keinen Abstand." }
            if s.contains(where: \.isLowercase) { return "Im Programm stehen Grossbuchstaben. Prüfe jede Stelle." }
        case "deutsch-2-nomen-zusatz":
            if s.first?.isLowercase == true { return "Schau den ersten Buchstaben an. Ein Nomen beginnt mit einem Grossbuchstaben." }
            if s.hasSuffix(".") { return "Hier fehlt ein Wort. Lass den Punkt am Ende weg." }
        case "deutsch-5-bezug-v1":
            if !s.contains(",") { return "In deinem Satz fehlt ein Komma. Wo beginnt die Begründung?" }
            if !s.hasSuffix(".") { return "Prüfe am Ende des Satzes, ob der Schlusspunkt da ist." }
        default: break
        }
        return nil
    }

    private func zahlenform(_ roh: String) -> String {
        let s = roh.trimmingCharacters(in: .whitespacesAndNewlines)
        let ziffern = s.prefix(while: { $0.isASCII && $0.isNumber })
        let rest = s.dropFirst(ziffern.count).trimmingCharacters(in: .whitespacesAndNewlines)
        if !ziffern.isEmpty && ["cm", "m", "mm", "km", "kg", "g", "l", "ml", "Fr.", "Fr", "Rp.", "Rp"].contains(rest) {
            return "Hinter der Zahl steht eine Einheit. Lass sie weg und schreibe nur die Ziffern."
        }
        if !ziffern.isEmpty, let op = rest.first, "+−-×·÷:*/=".contains(op),
           rest.dropFirst().contains(where: \.isNumber) {
            return "Du hast einen Rechenweg eingetragen. Rechne zu Ende und schreibe nur das Ergebnis ins Feld."
        }
        if !ziffern.isEmpty, let trennung = rest.first, ",.".contains(trennung),
           rest.count > 1, rest.dropFirst().allSatisfy(\.isNumber) {
            return "Hier brauchst du eine ganze Zahl. Prüfe deine Rechnung, bevor du die Zahl ohne Komma oder Punkt schreibst."
        }
        return "Nutze eine bis vier Ziffern. Lass die Einheit weg."
    }

    private var weiterdenken: String {
        switch stufe {
        case 2: "Du hast beide Tipps geöffnet. Welchen Weg würdest du einem anderen Kind zeigen? Erkläre ihn in eigenen Worten."
        case 1: "Du hast einen Tipp geöffnet. Wie kommst du von diesem Tipp zu deiner Antwort?"
        default: "Schau dir an, wie du zur Antwort kommst."
        }
    }

    public var hörteile: [Sprachstück] {
        // Hier gibt es nur feste Redaktionstexte und die Schutzmeldung.
        let text = rückmeldung ?? (frage + " " + format)
        // Die geöffneten Tipps folgen in derselben Wiedergabeauswahl. Dadurch
        // können Tipp und Sprachbeispiel nicht in getrennten Playern starten.
        let basis = Formlesetext.teile(text, id: daten.abschnitt, fach: fach)
        return basis + tipps.map { Sprachstück(text: $0, fach: .deutsch) }
    }

    /// Ein neues Feld nach dem Prüfen, Schliessen oder Zurücksetzen entwertet
    /// nachlaufende Tastaturmeldungen. Die Eingabe bleibt ausschliesslich in der Ansicht.
    public private(set) var fassung = UUID()
    private var stufe = 0
    // Der Wortlaut bleibt nach dem Öffnen derselbe, auch beim Verbessern.
    // Vor dem ersten Tipp verfällt die Auswahl schon beim nächsten Zeichen.
    private var denkfrage: String?
    public var tipps: [String] {
        var offen = Array((Self.hilfen[daten.abschnitt] ?? []).prefix(stufe))
        if !offen.isEmpty, let denkfrage { offen[0] = denkfrage }
        return offen
    }
    public var nächsteHilfe: Int? {
        guard stand == .offen, stufe < (Self.hilfen[daten.abschnitt]?.count ?? 0) else { return nil }
        return stufe + 1
    }
    public var kannErneut: Bool {
        if case .form = stand { return true }
        return stand == .offen
    }

    public mutating func helfen(_ nummer: Int, von id: UUID, aktiv: Bool) {
        guard aktiv, id == fassung, nummer == nächsteHilfe else { return }
        stufe = nummer
        zeige(.hilfe(nummer))
    }

    public mutating func ändern(_ text: inout String, auf neu: String, von id: UUID, aktiv: Bool) {
        guard aktiv, id == fassung, stand != .verglichen else { return }
        // Einen langen eingefügten Text nie kürzen und als Antwort einsetzen.
        // Auch hier haben die bisherigen Schutzmeldungen Vorrang.
        if neu.utf8.count > 320 || neu.count > 80 {
            prüfen(neu)
            text = ""
            return
        }
        guard text != neu else { return }
        text = neu
        if stufe == 0 { denkfrage = nil }
        formspur = nil
        lesewunsch = nil
        stand = .bereit
    }

    public mutating func kontrollieren(_ text: inout String, von id: UUID, aktiv: Bool) {
        guard aktiv, id == fassung, stand != .verglichen,
              !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        prüfen(text)
        if case .geschützt = stand { text = "" }
    }

    public mutating func erneut(_ text: inout String, von id: UUID, aktiv: Bool) {
        guard aktiv, id == fassung, kannErneut else { return }
        text = ""
        überarbeiten(von: id, aktiv: aktiv)
    }

    /// Das Feld behält den Eintrag in der Ansicht. Die Übung kennt nur die
    /// neue Fassung und bereits geöffnete Hilfen. Späte Eingaben laufen ins Leere.
    public mutating func überarbeiten(von id: UUID, aktiv: Bool) {
        guard aktiv, id == fassung, kannErneut else { return }
        stand = .bereit
        formspur = nil
        if stufe == 0 { denkfrage = nil }
        fassung = UUID()
        zeige(.eingabe)
    }

    public mutating func vonVorn(_ text: inout String, von id: UUID, aktiv: Bool) {
        guard aktiv, id == fassung, stand == .verglichen else { return }
        text = ""
        neu()
        zeige(.aufgabe)
    }

    public mutating func neu() {
        stand = .bereit
        fassung = UUID()
        stufe = 0
        denkfrage = nil
        formspur = nil
        lesewunsch = nil
    }

    public mutating func prüfen(_ text: String) {
        guard stand != .verglichen else { return }
        formspur = nil
        if stufe == 0 { denkfrage = nil }
        fassung = UUID()
        defer {
            if case .geschützt = stand {
                stufe = 0
                denkfrage = nil
            }
            zeige(.antwort)
        }
        guard text.utf8.count <= 2048 else {
            let anfang = String(decoding: text.utf8.prefix(2048), as: UTF8.self)
            if Lernsuche.schreibschutz([anfang]) == .hilfe {
                stand = .geschützt(Hausblatt.Hinweis.hilfe.text)
            } else {
                stand = .geschützt("Der lange Text wurde entfernt. Schreibe höchstens 80 Zeichen und lass persönliche Angaben weg.")
            }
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
            stand = .form(art == .zahl ? zahlenform(text) : "Schreibe zuerst deine Antwort.")
            return
        }
        stand = daten.loesungen.contains { Freifrage.norm($0, art) == wert } ? .passt : .offen
        if stand == .offen {
            formspur = zeichenhinweis(wert)
            if stufe == 0 && art == .zahl {
                denkfrage = Self.denkfragen[daten.abschnitt]?[wert]
            }
        }
    }

    public mutating func vergleichen() {
        guard kannVergleichen else { return }
        fassung = UUID()
        stand = .verglichen
        zeige(.vergleich)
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

extension Formschreibprobe {
    /// Ein Zahlenwert ist nur Anlass für eine Rückfrage. Keine Zuschreibung
    /// einer Strategie und keine Übernahme des eingetippten Texts.
    static let denkfragen: [String: [String: String]] = [
        "mathematik-1-paare-zusatz": [
            "4": "Wie viele Enten gibt es insgesamt? Welche davon haben schon einen Platz und müssen nicht mehr warten?",
            "6": "Ein Platz im Boot gehört zu einer der Enten. Gibt es dadurch mehr Enten am Ufer?"
        ],
        "ma-1-doppelt": [
            "2": "Öffne erst eine Hand und dann die andere. Hast du die Murmeln aus beiden Händen gezählt?",
            "3": "Lege zu jeder Murmel aus einer Hand eine aus der anderen. Bleibt bei gleich vielen Murmeln eine übrig?"
        ],
        "mathematik-2-zehner-zusatz": [
            "9": "Eine Schachtel zählt als eine Packung. Wie viele Kreiden stecken in jeder Packung?",
            "60": "Neben den vollen Schachteln liegen auch lose Kreiden. An welcher Stelle zählst du sie dazu?"
        ],
        "ma-2-doppelt": [
            "9": "Zeige auf eine ganze Reihe. Welche Knöpfe liegen noch in der anderen?",
            "11": "Die Anzahl der Reihen sagt dir, wie oft du dieselbe Menge brauchst. Wie viele Knöpfe legt Lea bei jeder Reihe dazu?"
        ],
        "mathematik-2-spiegel-zusatz": [
            "2": "Zeichne vom Punkt bis zur Achse einen Strich. Wie viele ganze Kästchen ist er lang?",
            "6": "Leg den Finger auf die Spiegelachse. Misst du von hier oder vom ersten Punkt aus?"
        ],
        "ma-3-reihen": [
            "6": "Decke eine Schale ab. Wie viele weitere Schalen mit derselben Menge siehst du noch?",
            "11": "Schalen und Nüsse sind verschiedene Dinge. Welche Menge kommt bei jeder weiteren Schale dazu?"
        ],
        "ma-3-summe": [
            "37": "Lege die Einer beider Gruppen zusammen. Kannst du daraus noch einen ganzen Zehner machen?",
            "48": "Du kannst mit einem Gast mehr bis zum nächsten Zehner rechnen. Wie nimmst du diesen zusätzlichen Gast wieder weg?"
        ],
        "mathematik-3-raster-zusatz": [
            "11": "Eine Reihe enthält schon mehrere Plättchen. Welche Menge wiederholt sich in jeder Reihe?",
            "16": "Fahre alle Reihen von oben nach unten ab. Gibt es nach der zweiten Reihe noch eine?"
        ],
        "mathematik-4-schaetzen-zusatz": [
            "4100": "Markiere die Mitte zwischen den benachbarten Hundertern. Auf welcher Seite der Mitte liegt die Zahl?",
            "4160": "Beim Runden auf Hunderter schaust du auf die Zehner. Welche Stellen müssen am Ende null sein?"
        ],
        "ma-4-reihen": [
            "15": "Zählst du die Reihen und Löcher zusammen oder die Löcher in jeder einzelnen Reihe?",
            "28": "Halte eine Hälfte des Bretts zu. Wie viele Löcher kommen dazu, wenn du die Hand wegnimmst?"
        ],
        "ma-5-teilen": [
            "12": "Eine der gleich grossen Gruppen ist erst ein Fünftel. Wie viele dieser Gruppen sollen gefüllt sein?",
            "24": "Markiere in einem Streifen die gefüllten Teile. Fragst du gerade nach den leeren oder den gefüllten Beuteln?"
        ],
        "ma-5-umfang": [
            "25": "Fahre eine Breite und eine Höhe ab. Bist du schon wieder am Startpunkt?",
            "144": "Zeige mit dem Finger, wo das Band klebt. Bedeckt es das Bild oder folgt es nur dem Rand?"
        ],
        "ma-5-reihen": [
            "22": "Nummeriere die Zahlen ab der Startzahl. Welcher Wert steht auf dem vierten Feld und was kommt als Nächstes?",
            "34": "Zähle die Startzahl als erste Stelle. Wie viele Sprünge liegen bis zur fünften Stelle dazwischen?"
        ],
        "mathematik-5-komma-zusatz": [
            "60": "Der Minutenzeiger hat eine ganze Runde geschafft. Wo steht er nach den zusätzlichen Minuten?",
            "108": "Schau auf den Minutenzeiger. Wie viele Minuten vergehen bei einer ganzen Runde?"
        ],
        "ma-6-mittelwert": [
            "15": "Der mittlere Wert in der sortierten Liste ist nicht immer der Durchschnitt. Wie viele Punkte gäbe es bei drei solchen Spielen zusammen?",
            "42": "Du brauchst einen Wert pro Spiel. Wie verteilst du die gemeinsame Punktzahl gleichmässig auf alle Spiele?"
        ],
        "mathematik-6-plaene-zusatz": [
            "7": "Der Plan ist verkleinert. Welche Strecke in Metern steht für jeden einzelnen Zentimeter?",
            "11": "Zentimeter auf dem Plan und Meter auf dem Weg kannst du nicht zusammenzählen. Wie viele gleiche Wegstücke sind eingezeichnet?"
        ],
        "ma-6-reihen": [
            "750": "Schreibe die Platznummern über die Werte. Steht dein Wert unter der fünften oder der sechsten Nummer?",
            "1000": "Der Start gehört zur Folge. Wie viele Übergänge brauchst du von der ersten bis zur sechsten Stelle?"
        ],
        "ma-6-preise": [
            "20": "Unterscheide den Rabatt vom Preis an der Kasse. Welcher Betrag bleibt nach dem Abzug übrig?",
            "55": "Ein Prozent ist ein Hundertstel des Preises. Entspricht ein Prozent bei diesem Rucksack wirklich einem ganzen Franken?"
        ]
    ]

    /// Zuerst eine Denkfrage, dann eine zweite Darstellung für genau dieses Beispiel.
    /// Keine Auswertung einer vermuteten Fehlerursache aus der Kindereingabe.
    static let hilfen: [String: [String]] = [
        "mathematik-1-paare-zusatz": [
            "Jede Ente braucht einen Platz. Welche Enten warten noch?",
            "Zeige für jede Ente einen Finger. Klappe für jeden Platz im Boot einen Finger ein. Zähle die übrigen Finger."
        ],
        "ma-1-doppelt": [
            "Zähle die Murmeln der zweiten Hand weiter, wo du bei der ersten aufgehört hast.",
            "Zeige an jeder Hand so viele Finger, wie Murmeln darin liegen. Zähle alle gezeigten Finger."
        ],
        "mathematik-2-zehner-zusatz": [
            "Eine volle Schachtel ist ein Zehner. Die losen Kreiden sind Einer.",
            "Zeichne pro Schachtel einen langen Strich und pro loser Kreide einen Punkt. Lies zuerst die Zehner und dann die Einer."
        ],
        "ma-2-doppelt": [
            "Die zweite Reihe hat gleich viele Knöpfe wie die erste. Verdopple die Länge einer Reihe in Knöpfen.",
            "Zeichne neun Punkte nebeneinander. Setze unter jeden Punkt einen zweiten. Zähle in Paaren."
        ],
        "mathematik-2-spiegel-zusatz": [
            "Der Spiegelpunkt liegt auf der anderen Seite. Der Abstand zur Achse bleibt gleich.",
            "Fahre vom Punkt gerade zur Achse. Gehe genauso viele Kästchen in derselben Richtung weiter."
        ],
        "ma-3-reihen": [
            "Nimm für jede Schale eine gleich grosse Portion. Zähle die Nüsse in Sechserschritten.",
            "Male fünf Kreise und setze in jeden sechs Punkte. Zähle erst die Punkte in zwei Kreisen und dann die übrigen dazu."
        ],
        "ma-3-summe": [
            "Beide Gruppen fahren mit. Ergänze die zweite Gruppe im Kopf auf zwanzig und gleiche am Schluss aus.",
            "Starte auf dem Zahlenstrahl bei 28. Springe einen Zehner nach rechts und gehe dann noch neun Einer weiter."
        ],
        "mathematik-3-raster-zusatz": [
            "Jede Reihe bringt gleich viele Plättchen dazu. Wie viel hast du nach der zweiten Reihe, wie viel nach der letzten?",
            "Male acht Punkte in eine Zeile. Setze unter jeden Punkt zwei weitere und zähle die Punkte spaltenweise."
        ],
        "mathematik-4-schaetzen-zusatz": [
            "Zwischen welchen vollen Hunderten liegt die Zahl? Die Zehnerstelle hilft dir, das nähere zu erkennen.",
            "Zeichne einen Strich von 4100 bis 4300. Markiere die Mitte und trage die gegebene Zahl ein. Welche Hundertermarke ist näher?"
        ],
        "ma-4-reihen": [
            "Zerlege die acht Reihen in zwei Hälften. Bestimme die Löcher einer Hälfte und verdopple.",
            "Stelle dir acht Reihen mit je fünf dunklen und zwei hellen Löchern vor. Zähle beide Farben getrennt und rechne zusammen."
        ],
        "ma-5-teilen": [
            "Teile alle Beutel zuerst in fünf gleich grosse Gruppen. Wie viele sind in einer Gruppe?",
            "Zeichne einen Streifen mit fünf gleichen Feldern. Verteile 60 auf die Felder. Färbe drei davon und addiere nur deren Werte."
        ],
        "ma-5-umfang": [
            "Das Band läuft an jeder Kante entlang. Wie oft kommt die Breite vor, wie oft die Höhe?",
            "Fahre am Rand eines Blatts entlang. Sage bei jedem Richtungswechsel die Länge der nächsten Seite und zähle mit."
        ],
        "ma-5-reihen": [
            "Die Startzahl besetzt schon die erste Stelle. Wie viele Sprünge brauchst du ab dem letzten bekannten Wert?",
            "Zeichne fünf Felder. Trage die drei bekannten Zahlen ein. Gehe von Feld zu Feld immer sechs weiter."
        ],
        "mathematik-5-komma-zusatz": [
            "Wandle zuerst die ganze Stunde in Minuten um und zähle dann die einzelnen Minuten dazu.",
            "Denke an den Minutenzeiger. Er läuft eine volle Runde mit 60 Minuten und dann noch acht Striche weiter."
        ],
        "ma-6-mittelwert": [
            "Sammle zuerst alle Punkte. Verteile sie danach gleichmässig auf die drei Spiele.",
            "Zeichne für jedes Spiel einen Stapel aus Strichen. Verschiebe Striche vom höchsten zum kleinsten Stapel, bis alle gleich hoch sind."
        ],
        "mathematik-6-plaene-zusatz": [
            "Jeder Zentimeter bedeutet dieselbe Strecke in Metern. Wie oft brauchst du diese Strecke?",
            "Zeichne sieben gleich lange Teilstücke aneinander. Schreibe zu jedem die Meterzahl und zähle sie zusammen."
        ],
        "ma-6-reihen": [
            "Die erste Zahl steht schon da. Addiere nur für jeden Übergang zur nächsten Stelle.",
            "Zeichne sechs Haltestellen. Schreibe bei der ersten 250 hin. Springe von Halt zu Halt erst 100 und dann 25 weiter."
        ],
        "ma-6-preise": [
            "Der Rabatt ist ein Viertel des Preises. Gesucht ist der Betrag, der nach dem Abzug bleibt.",
            "Teile einen Streifen für 80 Franken in vier gleich teure Stücke. Streiche ein Stück und zähle den Wert der übrigen zusammen."
        ],
        "deutsch-1-laute-zusatz": [
            "Zieh den Anfang beider Wörter lang. Wie klingt er?",
            "Zeige auf den Anfang von jedem Wort. Male ihn mit dem Finger in die Luft."
        ],
        "deutsch-1-silben-v1": [
            "Sag den Namen der Frucht langsam. Welche kleinen Stücke hörst du?",
            "Hebe für jeden Klatscher einen Finger. Zähle am Ende die Finger, die du hochhältst."
        ],
        "deutsch-2-nomen-zusatz": [
            "Sag das Wort nach «vier» laut. Ändert sich der Laut in der Mitte?",
            "Ein Kind hat einen Ball. Stell dir vier Kinder mit je einem Ball vor. Sag erst «ein Ball» und dann «vier …»."
        ],
        "deutsch-2-ablauf-v1": [
            "Lina hat das Blatt schon. Der Stern fehlt noch. Was tut Lina dazwischen?",
            "Zeige für jeden Schritt auf einen anderen Finger. Welches Tunwort gehört zum zweiten Finger?"
        ],
        "deutsch-3-verb-v1": [
            "Nino ist allein. Wie klingt das Verb, wenn jetzt nur ein Kind ein Buch vor sich hat?",
            "Sprich das Verb der Reihe nach mit «ich», «du» und «er». Welche Form kannst du auch hinter Nino setzen?"
        ],
        "deutsch-3-perspektive-v1": [
            "Du redest mit beiden Kindern zugleich. Welches Fürwort passt zu «seid»?",
            "Halte für Lea und Jo je einen Finger hoch. Ruf beiden zu, dass sie dran sind. Lass dabei die Namen weg."
        ],
        "deutsch-3-wortbau-v1": [
            "Welcher Wortteil nennt die Frucht? Was bleibt übrig, wenn du ihn weglässt?",
            "Vergleiche «Birnenbaum» mit dem langen Wort aus der Frage. Decke den gleichen Anfang mit dem Finger ab. Welche Enden bleiben?"
        ],
        "deutsch-4-hinweis-v1": [
            "Suche den Satz über den Tee. Welches Wort darin beschreibt die Tasse genauer?",
            "Stell dir die Tasse mit Tee vor. Ergänze «Die Tasse ist …». So hörst du die Farbe in der Grundform."
        ],
        "deutsch-4-zeit-v1": [
            "Welches Wort zeigt dir, dass du die Zeitform wechseln musst? In die Lücke passt nur ein Verb.",
            "Stell dir zwei Karten vor. Auf einer steht «heute trinkt er», auf der anderen «gestern … er». Achte auf den Laut in der Mitte des Verbs."
        ],
        "deutsch-5-fakten-zusatz": [
            "Welche Angabe könnte jemand auf der Wiese durch Nachzählen prüfen?",
            "Ordne die beiden Sätze im Kopf in zwei Spalten ein. Eine ist für Beobachtungen, die andere für Vermutungen. Wo findest du die Zahl?"
        ],
        "deutsch-5-bezug-v1": [
            "Wo beginnt die Begründung? Trenne dort die beiden Satzteile. Denk auch ans Satzende.",
            "Stell dir zwei Papierstreifen vor. Einer nennt die Handlung, der andere den Grund. Welche Zeichen gehören zwischen die Streifen und ganz ans Ende?"
        ],
        "deutsch-6-quellen-zusatz": [
            "Welche Nachricht ändert den Treffpunkt ausdrücklich? Prüfe, wann sie geschrieben wurde.",
            "Stell dir beide Nachrichten als Zettel vor. Lege den neueren über den älteren. Welcher Raum bleibt sichtbar?"
        ],
        "deutsch-6-sicht-v1": [
            "Welches Wort lässt offen, ob die Spur wirklich von der Katze stammt?",
            "Stell dir jedes Wort auf einer Karte vor. Nimm eine Karte weg und ordne den Rest neu. Wann klingt der Satz wie eine sichere Behauptung?"
        ],
        "englisch-3-farbe-v1": [
            "Sprich den Satz mit der Tasche laut. Braucht das Farbwort vor dem Nomen eine Endung?",
            "Vergleiche «Die Tasche ist blau» mit «die blaue Tasche». Was passiert am Wortende? Probiere es nun mit der Farbe des Schals."
        ],
        "englisch-3-gruss-v1": [
            "Denk an drei Uhr. Welcher Teil des Tages liegt zwischen Mittag und Abend?",
            "Denk dir zwei Wortkarten. Auf die erste kommt der Anfang aus der Frage, auf die zweite die Tageszeit. Lies beide zusammen auf Englisch."
        ],
        "englisch-4-zahl-v1": [
            "Welches englische Zahlwort steht direkt vor dem Wort für Pinguine?",
            "Fahre in Gedanken eine Zahlenreihe entlang. Zähle dabei auf Englisch. Halte an, wenn du das Zahlwort der Pinguine hörst."
        ],
        "englisch-4-lage-v1": [
            "Welches kurze Wort im englischen Satz verrät dir, wo die Enten sind?",
            "Eine Hand ist die Brücke. Zeige mit zwei Fingern der anderen Hand, wo die Enten sind. Sprich dazu den deutschen Satz."
        ],
        "englisch-5-help-zusatz": [
            "Lies die Wörter nach dem Komma. Welcher Teil der Anweisung beschreibt die Richtung?",
            "Stell dir die Kreuzung wie ein Pluszeichen vor. Dein Finger kommt von unten. Welchen Weg nimmt er nach der englischen Anweisung?"
        ],
        "englisch-5-days-zusatz": [
            "Suche in der Nachricht den Namen eines Tages. Welche Endung haben englische Wochentage gemeinsam?",
            "Sprich die englischen Wochentage ab Montag und zähle an den Fingern mit. Stoppe beim gesuchten Tag. Gehe auf Deutsch bis zur gleichen Stelle."
        ],
        "englisch-6-ausnahme-v1": [
            "Suche den Wochentag, der in beiden Sätzen vorkommt. Welche Fütterungszeit gehört dazu?",
            "Stell dir den Futterplan für die Woche vor. Wo ersetzt du die übliche Uhrzeit durch die andere? Nenne diesen Tag auf Deutsch."
        ],
        "englisch-6-zeitfolge-v1": [
            "Achte auf das Bindewort zwischen den Handlungen. Die Reihenfolge im Satz kann dich täuschen.",
            "Denke dir jede Handlung als Bild. Ordne die Bilder nach der Zeit. Suche für das erste Bild die genaue Verbform im englischen Satz."
        ],
        "franzoesisch-3-gruss-v1": [
            "Sag das letzte Wort langsam. Klingt es ähnlich wie ein deutsches Wort für jemanden aus der Familie?",
            "Stell dir ein Bild der Familie vor. Zoé zeigt auf den Mann und sagt «Das ist mein …». Wie sagst du den Satz auf Deutsch?"
        ],
        "franzoesisch-3-animaux-zusatz": [
            "Die Farbe kennst du schon. Welches Wort auf dem Schild nennt das Tier?",
            "Denk dir für jedes Wort eine Karte. Lege den Begleiter und die Farbe weg. Sprich das übrige Wort laut. Erkennst du das Tier?"
        ],
        "franzoesisch-4-gout-zusatz": [
            "Auf welcher Seite von «aber» verneint Lina etwas? Suche die Frucht im anderen Teil.",
            "Denk dir für jede Frucht eine Karte. Male für «mag ich» ein lachendes Gesicht dazu, für «mag ich nicht» ein trauriges. Welche Karte lächelt?"
        ],
        "franzoesisch-4-ecole-zusatz": [
            "Welcher Auftrag kommt vor dem Wort für «dann»? Suche dort den Namen eines Gegenstands.",
            "Stell dir die Wörter des ersten Auftrags auf einzelnen Karten vor. Lege das Tunwort und den Begleiter weg. Welche Karte bleibt?"
        ],
        "franzoesisch-4-semaine-zusatz": [
            "Die Ausflüge können im Text anders geordnet sein als im Jahr. Welche beiden Monatsnamen erkennst du?",
            "Blättere im Kopf vom Januar an durch den Kalender. Bei welchem der beiden Ausflüge hältst du zuerst an?"
        ],
        "franzoesisch-5-menge-v1": [
            "Welches Zahlwort gehört zu den Tomaten? Vergleiche die Enden der beiden Zahlwörter genau.",
            "Stell dir zwei Schilder für die Gemüsebeete vor. Lies die Zahl beim Tomatenbeet laut. Wo hörst du sie beim Zählen auf Französisch?"
        ],
        "franzoesisch-5-ville-zusatz": [
            "Stell dir vor, du hältst die Schnur. Wohin geht dein Blick, wenn du den Drachen sehen willst?",
            "Zeichne mit dem Finger den Weg der Schnur von deiner Hand bis zum Drachen. Ergänze dabei den Ruf «Schau nach …»."
        ],
        "franzoesisch-6-verneinung-v1": [
            "In welchem Satz umschliessen zwei kleine Wörter das Verb und verneinen die Abfahrt?",
            "Stell dir beide Tage auf einer Anzeigetafel vor. Streiche den Tag ohne Abfahrt. Lies den anderen Tag auf Deutsch und lass die Uhrzeit weg."
        ],
        "franzoesisch-6-meteo-zusatz": [
            "Welcher Teil des Satzes erklärt, warum der Hund sich versteckt? Suche dort das Verb zum Wetter.",
            "Stell dir einen kurzen Film vor. Du siehst, wie der Hund sich versteckt. Welches Geräusch erklärt das? Ergänze «Es …» mit einem Verb."
        ],
        "nmg-1-sinn-v1": [
            "Im Stall schlafen zwei Tiere. Eines ist das Schaf. Suche das andere.",
            "Male einen Stall und einen Teich. Zeige für jedes Tier auf seinen Ort. Wer ist beim Schaf?"
        ],
        "nmg-1-pflanze-v1": [
            "Finde den Satz mit dem Nebel. Welches Wort kommt gleich nach «Am»?",
            "Male den See einmal mit Nebel und einmal bei klarer Luft. Sag zu jedem Bild die Tageszeit."
        ],
        "nmg-2-wasser-v1": [
            "Gehe die Uhrzeiten der Reihe nach durch. Halte an, sobald du Enten im Teich siehst.",
            "Schreib jede Uhrzeit auf eine Karte. Male dort Enten dazu, wo sie im Teich sind. Welche Karte zeigt zuerst Enten?"
        ],
        "nmg-2-karte-v1": [
            "Dreh am Hafen um. An welchem Ort bist du kurz vor dem Hafen vorbeigekommen?",
            "Schreib die Orte des Hinwegs nebeneinander. Setze den Finger auf den Hafen und gehe einen Ort zurück."
        ],
        "nmg-3-schatten-v1": [
            "Wie viel fehlt von der Schneehöhe am Freitag bis zur Höhe am Montag?",
            "Zeichne für jeden Tag eine Säule mit einem Kästchen pro Zentimeter. Beginne beide auf derselben Linie. Wie viele Kästchen ragen oben heraus?"
        ],
        "nmg-3-beruf-v1": [
            "Suche im ersten Satz nach dem, was die Maurerin bekommt. Das Wort soll mehrere Stücke bezeichnen.",
            "Zeichne einen Pfeil von der Ziegelei zur Maurerin. Schreib über den Pfeil den Namen der Lieferung in der Mehrzahl."
        ],
        "nmg-3-zeit-v1": [
            "Suche den Satz mit der Fähre. Welche Jahreszahl gehört zu diesem Bild?",
            "Male auf eine Karte die Fähre und auf eine andere die Brücke. Schreib zu jedem Bild das Jahr aus dem Text."
        ],
        "nmg-4-vergleich-v2": [
            "Material und Durchmesser bleiben gleich. Was ändert Lina am Rohr, bevor sie die Töne vergleicht?",
            "Zeichne zwei gleich breite Rohre. Lass sie am selben Strich beginnen und an verschiedenen Stellen enden. Was misst du von Ende zu Ende?"
        ],
        "nmg-4-richtung-v1": [
            "Das letzte Wegstück zum Hof gehst du auf dem Rückweg zuerst. In welche Richtung gehst du es jetzt?",
            "Zeichne den Hinweg mit zwei Pfeilen. Markiere oben Norden. Fahre vom Hof aus das letzte Stück rückwärts nach und benenne die Himmelsrichtung."
        ],
        "nmg-4-gemeinde-v1": [
            "Wer kümmert sich um die Einladungen? Das hilft dir bei der Frage nach den Gästen.",
            "Schreib die beiden Gruppen nebeneinander. Zeichne unter jede Gruppe, was sie tut. Zu welcher Gruppe passt ein Briefumschlag?"
        ],
        "nmg-5-quellen-v1": [
            "Die Jahreszahlen zeigen dir die Reihenfolge. Suche für jedes Jahr die Zahl der Läden.",
            "Markiere auf einem Zahlenstrahl, wie viele Läden es damals gab und wie viele es später waren. Wie weit liegen die Markierungen auseinander?"
        ],
        "nmg-5-versuch-v1": [
            "Prüfe für jede Pause, ob die Zahl wirklich über zehn liegt. Ein einziges Gegenbeispiel genügt.",
            "Schreib die drei Tage nebeneinander. Setze nur dort einen Haken, wo es mehr als zehn Velos sind. Schreib den Tag ohne Haken ganz aus."
        ],
        "nmg-5-arbeit-v1": [
            "Starte mit dem Geld, das die Weberin bekommt. Welche Ausgabe bezahlt sie davon?",
            "Zeichne einen Streifen für den Anteil der Weberin. Schraffiere darin die Kosten für das Garn. Wie viel ist der freie Teil wert?"
        ],
        "nmg-6-versuchgrenze-v1": [
            "Teile in jedem Park die Zahl der Zapfen durch die Zahl der Bäume. Vergleiche dann die beiden Mittelwerte.",
            "Lege eine Tabelle mit einer Zeile pro Park an. Trage Zapfen, Bäume und Zapfen pro Baum ein. Vergleiche die Werte der letzten Spalte."
        ],
        "nmg-6-mitreden-v1": [
            "Das Fest beginnt schon vor dem Wechsel in den Saal. Wann wird der Platz für die Anwohner frei?",
            "Markiere Beginn, Wechsel und Ende auf einer Zeitleiste. Zähle nur die Stundenabschnitte zwischen dem Wechsel und dem Ende."
        ],
        "informatik-1-muster-v2": [
            "Schau auf die ersten drei Lichter. Wo beginnt die gleiche Gruppe wieder?",
            "Male die erste Gruppe in eine Reihe. Male die nächsten Lichter genau darunter. Schau über die leere Stelle."
        ],
        "informatik-1-sortieren-v1": [
            "Stell dir die beiden Dinge vor. Bei welchem kannst du oben und unten Ecken zählen?",
            "Male für jede Ecke einen Punkt. Mach für jedes Ding eine eigene Reihe. Welche Reihe hat acht Punkte?"
        ],
        "informatik-1-vertiefung-ton-v1": [
            "Achte auf das Geräusch beim Start. Was tut die Maus, bevor sie losflitzt?",
            "Male die Maus beim Start und dann beim Flitzen. Zeige auf das erste Bild und sprich den Satz mit der Lücke."
        ],
        "informatik-2-medium-v1": [
            "Suche zuerst das letzte Zeichen. Schau dann nach, welche Farbe zu ihm gehört.",
            "Schreib A, B und C auf drei Karten. Male auf jede Karte den passenden Farbpunkt. Schau auf die letzte Karte."
        ],
        "informatik-2-zeichen-v1": [
            "Gesucht sind einzelne Buchstaben. Wie viele stecken in einer Gruppe?",
            "Schreib «A B C» dreimal untereinander. Tippe jeden Buchstaben beim Zählen einmal an."
        ],
        "informatik-3-schleife-v1": [
            "Achte darauf, wann der Roboter geht und wann er sich dreht. Was davon sollst du zählen?",
            "Zeichne für jeden Schritt einen Strich und für jede Drehung einen Kreis. Zeichne die Gruppe insgesamt dreimal. Zähle nur die Striche."
        ],
        "informatik-3-quelle-v2": [
            "Lara erzählt die Nachricht weiter. Von welcher Stelle hat sie selbst die Nachricht bekommen?",
            "Zeichne drei Kästchen und verbinde sie mit Pfeilen. In die Mitte kommt Lara, ans Ende die Klasse. Wer steht am Anfang?"
        ],
        "informatik-4-pixel-v2": [
            "Hier zählt jede Stelle. Auch ein ausgeschaltetes Licht braucht ein Zeichen.",
            "Zeichne vier Felder in einer Reihe. Trage in jedes Feld oben den Zustand des Lichts und unten die passende Ziffer ein. Lies die Ziffern ohne Lücken."
        ],
        "informatik-4-verzweigung-v1": [
            "Im Namen der Form steckt die Anzahl ihrer Ecken. Wie ändert sich die Anzahl durch die neue Ecke?",
            "Zeichne ein Fünfeck. Radiere eine Seite aus. Setze knapp ausserhalb einen Punkt und verbinde ihn mit den beiden offenen Enden. Zähle die Ecken."
        ],
        "informatik-4-daten-v1": [
            "Die Namen beginnen gleich. Welche Endung gehört zu einer Datei, die du anhören kannst?",
            "Schreib beide Namen untereinander. Markiere die Endungen. Ordne ein Bild und ein Ohr zu. Welcher ganze Name gehört zum Ohr?"
        ],
        "informatik-5-testfall-v1": [
            "Prüfe nach jedem Schritt, ob die Figur so weit gekommen ist wie geplant. Gesucht ist die Schrittnummer.",
            "Schreib die Schrittnummern in eine Reihe. Trage darunter die erwarteten und dann die angezeigten Zahlen ein. Wo unterscheiden sie sich zum ersten Mal?"
        ],
        "informatik-5-beleg-v1": [
            "Die Aufrufe vom Testgerät sind in der Gesamtzahl enthalten. Welche Aufrufe sollst du weglassen?",
            "Zeichne einen Streifen für alle Aufrufe. Markiere den Teil vom Testgerät. Wie viele Aufrufe gehören in den übrigen Teil?"
        ],
        "informatik-6-ausschnitt-v1": [
            "Die Achse beginnt erst bei 50. Lies die beiden Monatswerte ab und vergleiche sie direkt.",
            "Markiere beide Monatswerte auf demselben Zahlenstrahl. Wie gross ist der Abstand zwischen den Markierungen?"
        ],
        "informatik-6-bedingung-v1": [
            "Achte auf «grösser als». Was gilt, wenn die Eingabe genau dem Grenzwert entspricht?",
            "Zeichne unter die Frage «Grösser als 20?» zwei Pfeile für Ja und Nein. Schreib zu jedem Pfeil den passenden Befehl. Folge nur einem Pfeil."
        ],
        "informatik-6-schleifen-v1": [
            "Welcher Teil wird zweimal geschrieben? Was kommt nur einmal ganz am Ende?",
            "Lege für jede Wiederholung eine Karte und für den Schluss eine weitere. Schreib die Zeichen darauf und lies die Karten ohne Lücken."
        ],
        "bne-1-reden-v1": [
            "Ein Kind hört zu. Welches Kind erzählt vom Hund?",
            "Male für jedes Kind einen Kopf. Zeichne beim Zuhören ein Ohr und beim Erzählen eine Sprechblase. Wer hat die Sprechblase?"
        ],
        "bne-1-nochmal-v1": [
            "Achte auf das Wort «frei». Welche Farbe hörst du im selben Satz?",
            "Male die beiden Bänder. Zeige auf das freie Band und sag nur seine Farbe."
        ],
        "bne-2-wunsch-v1": [
            "Achte auf Tims Satz. Welches Wort steht gleich nach «möchte»?",
            "Male für Pia und Tim je eine Sprechblase. Schreib die Wünsche hinein. Decke Pias Blase ab und sprich Tims Wunsch."
        ],
        "bne-2-tausch-v1": [
            "Einige Kinder behalten ihr Buch. Zähle nur die Kinder, die ihr Buch weitergeben.",
            "Lege für jedes Kind einen Stein hin. Schiebe die Steine der Kinder zur Seite, die ihr Buch behalten. Zähle die übrigen Steine."
        ],
        "bne-3-verpackung-v1": [
            "Vergleiche die Anzahl der Schalen an beiden Tagen. Gesucht ist der Tag mit der kleineren Anzahl.",
            "Schreib die beiden Tageskürzel untereinander. Mach neben jedes Kürzel einen Strich pro Schale. Schreib den Tag mit der kürzeren Reihe ganz aus."
        ],
        "bne-3-platz-v1": [
            "Sprich zuerst «ein Beet» und dann «drei …». Wie klingt das Wort am Ende, wenn es mehrere sind?",
            "Male links ein Beet und rechts drei. Benenne beide Bilder und schreib das fehlende Wort unter die rechte Zeichnung."
        ],
        "bne-4-nachfragen-zusatz": [
            "Suche den Satz über die Reparaturgruppe. Welcher Raum wird dort genannt?",
            "Zeichne zwei Türen mit den Raumnamen aus dem Text. Lege einen Zettel für die Reparaturgruppe an die passende Tür. Lies das Türschild."
        ],
        "bne-4-wege-v1": [
            "Suche das Datum der Velobörse. Welche Zahl steht zwischen den beiden Punkten?",
            "Schreib die Monate der Reihe nach auf und nummeriere sie. Suche in der Liste die Monatszahl aus dem Datum der Velobörse."
        ],
        "bne-4-reparatur-v1": [
            "Im Text steht das fehlende Teil in der Mehrzahl. Wie nennst du genau eines davon?",
            "Zeichne beide fehlenden Teile. Decke eines ab und sage «Am Rucksack fehlt eine …». Schreib nur das Nomen auf."
        ],
        "bne-5-vergleich-v1": [
            "Beide Werkstätten bieten dieselbe Arbeit an. Bei welcher musst du weniger bezahlen?",
            "Zeichne für jede Werkstatt einen Balken mit einem Kästchen pro Franken. Beginne beide am selben Strich. Welche Farbe gehört zum kürzeren Balken?"
        ],
        "bne-5-zweck-v1": [
            "Die Samen werden mit einem Teil des gesammelten Geldes bezahlt. Wie viel bleibt danach?",
            "Markiere auf einem Zahlenstrahl den Preis der Samen und den gesammelten Betrag. Wie viel musst du vom Preis bis zum gesammelten Betrag dazuzählen?"
        ],
        "bne-6-konflikt-v1": [
            "Rechne die ganze Zeit zuerst in Minuten aus. Wie teilst du diese Dauer gleichmässig auf beide Gruppen auf?",
            "Zeichne eine Zeitleiste von 13.10 Uhr bis 15.00 Uhr. Markiere die nächste volle Stunde. Wie viele Minuten vergehen vor dieser Marke und wie viele danach?"
        ],
        "bne-6-quellen-zusatz": [
            "Für beide Klassen zusammen brauchst du die beiden Papiermengen. In welcher Einheit sind sie angegeben?",
            "Zeichne für jede Klasse einen Streifen mit einem Kästchen pro Kilogramm. Lege die Streifen hintereinander. Wie viele Kästchen sind es zusammen?"
        ],
        "musik-1-klang-v1": [
            "Die Pause ist still. Zähle nur die Töne davor und danach.",
            "Tippe für jedes «ding» mit einem Finger auf den Tisch. Halte in der Pause still und zähle danach weiter."
        ],
        "musik-1-paar-v2": [
            "Höre auf den Laut am Ende. Welcher Vogel singt mit einem i?",
            "Sage beide Vogelrufe leise. Zeige dabei auf den jeweiligen Namen. Wiederhole nun nur den gehörten Ruf."
        ],
        "musik-2-tempo-v1": [
            "Das Tempo ändert sich. Ändert sich auch die Zahl der Klatscher?",
            "Male für jeden langsamen Klatscher einen Punkt. Tippe dieselben Punkte jetzt schneller der Reihe nach an."
        ],
        "musik-2-saite-v1": [
            "Es zählen sowohl die hohen als auch die tiefen Töne.",
            "Male für jeden tiefen Ton unten einen Punkt und für jeden hohen oben einen. Zähle alle Punkte."
        ],
        "musik-3-melodie-v1": [
            "Übersetze Ton für Ton. Der Anfang und das Ende klingen gleich.",
            "Zeichne für jeden Ton einen Pfeil nach oben oder unten. Ersetze die Pfeile der Reihe nach durch die passenden Buchstaben."
        ],
        "musik-3-lautstaerke-v1": [
            "Gesucht ist das Tempo. Wie verändert sich das Wort «schnell», wenn du zwei Tempi vergleichst?",
            "Sprich den Satz «Ich laufe schnell, du läufst noch …». Setze das fehlende Wort im Musiksatz ein."
        ],
        "musik-4-puls-v1": [
            "Jeder neue Takt bringt gleich viele Schläge dazu.",
            "Zeichne drei Kästchen. Tippe in jedem viermal mit dem Finger und zähle über die Grenzen hinweg weiter."
        ],
        "musik-4-vertiefung-zeichen-v1": [
            "Der Stern steht höher als die Linie. Suche für den Punkt das Gegenstück zu «über».",
            "Ziehe einen Strich und setze den Punkt auf die tiefere Seite. Beschreibe den Ort des Punktes mit einem Wort."
        ],
        "musik-5-werte-v1": [
            "Die erste Note dauert länger als jede der folgenden. Zähle Schläge und keine Notenköpfe.",
            "Zeichne für die lange Note zwei Striche nebeneinander. Füge für jede kurze Note einen Strich an und zähle alle."
        ],
        "musik-5-begriffe-v2": [
            "Auch der erste Durchgang gehört zu den drei Durchgängen.",
            "Male acht Taktfelder. Setze für jedes Spielen einen Punkt ins passende Feld. Zähle alle Punkte."
        ],
        "musik-6-aufnahme-v2": [
            "Die stillen Spuren gehören am Anfang dazu. Nimm sie danach weg.",
            "Male für jede Aufnahme einen Balken. Streiche die beiden stillen Balken. Zähle nur die übrigen."
        ],
        "musik-6-tempozahl-v2": [
            "Wie oft passen 15 Sekunden in eine Minute? Teile die Schläge entsprechend auf.",
            "Zeichne eine Uhr mit vier gleich grossen Vierteln. Verteile die 72 Schläge gleichmässig. Lies ein Viertel ab."
        ],
        "gestalten-1-linie-v1": [
            "Gesucht ist ein Wort, das beschreibt, wie die Linie aussieht.",
            "Schreibe den Anfang «well» auf ein Kärtchen und die Endung «ig» auf ein anderes. Schiebe die Kärtchen zusammen und lies."
        ],
        "gestalten-1-form-v1": [
            "Die runden Formen und die eckigen zählen beide.",
            "Zeichne die Kreise links und die Quadrate rechts. Tippe jede Form genau einmal an und zähle mit."
        ],
        "gestalten-2-bildteil-v2": [
            "Suche das Ding, das auf jeder Seite einen Nachbarn hat.",
            "Zeichne drei Felder nebeneinander. Trage die Dinge in der genannten Reihenfolge ein. Lies das mittlere Feld."
        ],
        "gestalten-2-spur-v1": [
            "Ein Rechteck kann auch ungleich lange Seiten haben. Welcher besondere Name passt, wenn alle gleich lang sind?",
            "Zeichne ein Kästchen auf Karopapier nach. Prüfe mit der Ecke eines Blattes die Winkel und vergleiche die Seitenlängen."
        ],
        "gestalten-3-vertiefung-spielzeug-v1": [
            "Das Teil vorne kann ein Stück des hinteren Teils verdecken.",
            "Halte eine Hand vor einen Stift. Welcher Teil im Bild übernimmt die Rolle der Hand?"
        ],
        "gestalten-3-vertiefung-schablone-v2": [
            "Jedes Tupfen erzeugt eine ganze Gruppe von Punkten.",
            "Zeichne für jede Stelle einen Rahmen. Setze in jeden Rahmen so viele Punkte, wie die Schablone Löcher hat. Zähle alle."
        ],
        "gestalten-4-sicht-v1": [
            "Vergleiche jedes neue Bild mit dem vorigen. Welches zeigt am wenigsten Schattenlänge?",
            "Zeichne einen Balken pro Bild und mache jeden etwas kürzer. Nummeriere von links nach rechts. Lies die Nummer am kürzesten Balken."
        ],
        "gestalten-4-vertiefung-himmel-v1": [
            "Suche das Ding, das leuchtet. Das Wort «heller» beschreibt es.",
            "Lies «Ein heller …» und halte dann an. Schreibe nur das Nomen, das in die Lücke passt."
        ],
        "gestalten-5-tiefe-v1": [
            "Gefragt ist der Höhenunterschied. Wie viel fehlt dem kleineren Haus bis zur Höhe des grösseren?",
            "Zeichne beide Höhen vom gleichen Boden aus. Markiere am langen Strich das Ende des kurzen. Miss nur den Rest."
        ],
        "gestalten-5-druck-v1": [
            "Nach einer halben Drehung zeigt die Spitze in die entgegengesetzte Richtung.",
            "Male einen Pfeil zum unteren Blattrand. Drehe das Papier zweimal um eine Vierteldrehung. Wohin zeigt die Spitze jetzt?"
        ],
        "gestalten-5-vertiefung-film-v1": [
            "Jede Sekunde braucht eine eigene Gruppe von Bildern.",
            "Zeichne drei Filmstreifen mit je zwölf Feldern. Zähle die Felder aller Streifen zusammen."
        ],
        "gestalten-6-vertiefung-plakate-v1": [
            "Vergleiche die Zahl vorher mit der Zahl nachher. Wie viel fehlt bis zur alten Zahl?",
            "Starte bei 27. Springe bis zum nächsten Zehner und dann bis 42. Zähle die Längen beider Sprünge zusammen."
        ],
        "gestalten-6-perspektive-v2": [
            "Die kleinere Breite steckt in der grösseren. Gesucht ist der Unterschied.",
            "Lege in Gedanken einen 2 cm langen Streifen an den Anfang eines 19 cm langen Streifens. Wie viel vom langen bleibt frei?"
        ],
        "technik-1-stoff-v1": [
            "Suche den Satz mit dem Wort «näht». Wer steht am Anfang dieses Satzes?",
            "Stelle dir eine Nadel neben dem Stoff vor. Zeige auf den Namen, der zu dieser Arbeit gehört."
        ],
        "technik-1-rollen-v1": [
            "Der Name der Form verrät, wie viele Ecken sie hat.",
            "Setze drei Punkte, die nicht auf einer Linie liegen. Verbinde sie zu einer geschlossenen Form. Wie nennst du sie?"
        ],
        "technik-2-plan-v1": [
            "In beiden Reihen gibt es gleich viele Kästchen. Verdopple die Zahl einer Reihe.",
            "Zeige für jede Reihe eine offene Hand. Zähle alle ausgestreckten Finger beider Hände."
        ],
        "technik-2-vertiefung-bahn-v1": [
            "Vergleiche die Höhe am Start und am Ziel. In welche Richtung bewegt sich die Kugel?",
            "Fahre mit dem Finger vom Boden zur Tischplatte. Ergänze «hin» mit dem Gegenteil von «ab»."
        ],
        "technik-2-faden-v1": [
            "Achte auf das Wort «zuletzt». Die Farbe danach ist gesucht.",
            "Male eine Linie mit drei Abschnitten. Folge dem Faden vom ersten bis zum letzten Abschnitt und nenne nur die Farbe am Ende."
        ],
        "technik-3-weben-v1": [
            "Je zwei Schritte bilden ein Paar. In jedem Paar geht der Faden einmal unten durch.",
            "Zeichne sechs Bögen abwechselnd nach oben und unten. Beginne oben. Zähle nur die unteren Bögen."
        ],
        "technik-3-messen-v2": [
            "Das Band beginnt nicht bei null. Ziehe den Anfangswert vom Endwert ab.",
            "Zeichne einen Zahlenstrahl. Springe von 8 bis zum nächsten Zehner und von dort bis 42. Addiere die Sprunglängen."
        ],
        "technik-3-modell-v2": [
            "Jede weitere Reihe braucht genauso viele Steine wie die erste.",
            "Zeichne sechs Steine nebeneinander. Setze auf jeden noch zwei Steine. Zähle die Steine spaltenweise."
        ],
        "technik-4-vertiefung-rad-v1": [
            "Das Fachwort setzt sich aus den beiden genannten Wortteilen zusammen.",
            "Schreibe «gegen» und «sinnig» auf getrennte Kärtchen. Lege sie in dieser Reihenfolge aneinander und lies ohne Lücke."
        ],
        "technik-4-schnitt-v1": [
            "Die Faltkante hält die Blätter zusammen. Wo sind die freien Ränder?",
            "Halte das Blatt mit der rechten Hand am Falz fest. Mit welcher Hand könntest du die gegenüberliegende Seite öffnen?"
        ],
        "technik-4-vergleich-v1": [
            "Vergleiche die beiden Lasten. Wie viele Klötze bleiben ohne Partner?",
            "Zeichne für jede Brücke eine Reihe mit ihren Klötzen. Verbinde die Paare von Reihe zu Reihe. Zähle die einzelnen Klötze."
        ],
        "technik-5-vertiefung-stoff-v1": [
            "Multipliziere den Stoffbedarf einer Tasche mit der Anzahl Taschen.",
            "Zeichne acht Beutel. Markiere in jedem die vier benötigten Teile und zähle alle Markierungen."
        ],
        "technik-5-vertiefung-gummi-v1": [
            "Gesucht ist nur der Zuwachs. Vergleiche die Länge vor und nach dem Dehnen.",
            "Markiere auf einem Massstab 11 und 19. Zähle die Zwischenräume von der ersten bis zur zweiten Marke."
        ],
        "technik-6-test-v1": [
            "Wie viele Reihen aus Zentimeterquadraten passen auf die Platte? Wie viele Quadrate liegen in einer Reihe?",
            "Zeichne ein Raster mit zwölf Spalten und neun Reihen. Du kannst erst zehn Spalten zählen und dann die zwei übrigen ergänzen."
        ],
        "technik-6-vertiefung-wechsel-v1": [
            "Die Fahrten für das zweite Rad kommen zu denen für das erste dazu.",
            "Zeichne für jedes Rad einen Kreis. Mache für jede Fahrt einen Strich in seinem Kreis. Zähle die Striche beider Kreise."
        ],
        "sport-1-richtung-v2": [
            "Der Ball ist von beiden Reifen gleich weit entfernt. Wie nennt man diesen Ort?",
            "Zeichne den linken und den rechten Reifen und setze den Ball genau dazwischen. Ergänze «links, …, rechts»."
        ],
        "sport-1-punkte-v2": [
            "Behalte die ersten Punkte und zähle die neuen dazu.",
            "Zeige die Punkte der ersten Runde an der einen Hand und die der zweiten an der anderen. Zähle beide Hände zusammen."
        ],
        "sport-1-folge-v1": [
            "Suche das Wort gleich rechts von «Rennen» in der Folge.",
            "Tippe die Wörter der Reihe nach an. Halte ein Wort nach dem Rennen an und lies dort."
        ],
        "sport-2-signal-v1": [
            "Gesucht ist das Kind innen. Achte auf den Unterschied zwischen «im» und «vor».",
            "Zeichne einen Kreis. Setze die Namen an die beschriebenen Orte. Lies nur den Namen innerhalb der Linie."
        ],
        "sport-2-muster-v1": [
            "Bei jedem Durchgang zählen nur die beiden Schritte.",
            "Male für jeden Durchgang zwei Fussabdrücke und einen Stern für den Sprung. Zähle nur die Abdrücke."
        ],
        "sport-3-staffel-v2": [
            "Verteile die Kinder der Reihe nach auf alle Gruppen. Jede Gruppe bekommt gleich viele.",
            "Zeichne drei Kreise und verteile zwölf Punkte reihum. Zähle danach die Punkte in nur einem Kreis."
        ],
        "sport-3-bogen-v2": [
            "Du gehst durch beide Reihen. Zähle am Ende der ersten Reihe weiter.",
            "Male erst die Bögen der vorderen Reihe und dahinter die der zweiten. Tippe jeden einmal an und zähle mit."
        ],
        "sport-4-vertiefung-freilauf-v1": [
            "Jedes Feld ist entweder frei oder besetzt. Ziehe die belegten von allen Feldern ab.",
            "Zeige zehn Finger. Klappe für jedes besetzte Feld einen ein. Wie viele Finger bleiben gestreckt?"
        ],
        "sport-4-choreo-v1": [
            "Jede ganze Tanzfolge trägt gleich viele Bewegungen bei.",
            "Male pro Durchgang eine Reihe aus vier Punkten. Tippe alle Reihen im Takt durch und zähle fortlaufend."
        ],
        "sport-4-zeit-v1": [
            "Wandle die ganze Minute zuerst in Sekunden um. Was kommt dann noch dazu?",
            "Stelle dir den Sekundenzeiger vor. Er macht eine Runde mit 60 Schritten und geht danach noch fünf Schritte weiter."
        ],
        "sport-5-taktik-v1": [
            "Streiche beim Lesen die Felder, die schon besetzt sind.",
            "Zeichne drei Felder und schreibe die Namen hinein. Lege auf jedes besetzte Feld eine Münze. Welcher Name bleibt frei?"
        ],
        "sport-5-orientierung-v1": [
            "Orientiere dich an den vier Himmelsrichtungen. Auf welcher Seite geht die Sonne unter?",
            "Zeichne eine Windrose mit Norden oben und Osten rechts. Markiere die Seite gegenüber von Osten. Dort liegt die Garderobe."
        ],
        "sport-5-rhythmus-v2": [
            "Zähle zuerst die Schläge der ganzen Folgen. Die Pause kommt nur einmal dazu.",
            "Male vier Kästchen mit je acht Strichen. Setze nach dem letzten Kästchen zwei einzelne Striche dazu. Zähle alle."
        ],
        "sport-6-teilung-v2": [
            "Fülle eine Kiste nach der anderen. Auch für einen Rest brauchst du Platz.",
            "Zeichne für jeden Ball einen Punkt. Kreise immer vier zusammen. Prüfe, ob du für die letzten Punkte noch eine Kiste brauchst."
        ],
        "sport-6-vergleich-v1": [
            "Gesucht ist der Abstand der Punktzahlen. Wie viel fehlt der kleineren bis zur grösseren?",
            "Springe auf dem Zahlenstrahl von 16 zu 20 und dann zu 23. Addiere die beiden Sprunglängen."
        ],
        "sport-6-vertiefung-folge-v1": [
            "Ein Schritt zählt als eine Bewegung. Auch jeder Sprung zählt.",
            "Male für jede Wiederholung zwei Punkte und einen Stern. Zähle zum Schluss sowohl die Punkte als auch die Sterne."
        ],
    ]
}
