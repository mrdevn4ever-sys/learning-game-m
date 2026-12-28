/// Freiwilliger Wechsel aus einem bestätigten Stationsversuch. Ein Angebot
/// vermerkt weder einen Fehlergrund noch eine weitere Antwort.
public struct Denkangebot: Identifiable, Equatable, Sendable {
    public let id: Stationsjournal.Kennung
    public let start: Denkkennung
    public let grund, verbindung, taste: String
    public var text: String { [grund, verbindung, taste].joined(separator: " ") }
}

extension Lernstation {
    /// Der gemeinsame Gedanke ist enger als ein ganzes Fach. Ein unbekannter
    /// Stationscode bekommt nie eine über Titelähnlichkeit erratene Übung.
    var denkziel: (Denkgebiet, String)? {
        switch code {
        case "MA.1.A.1.a", "MA.1.C.2.a":
            (.menge, "Wie kannst du dieselben Dinge anders hinlegen und nochmals zählen?")
        case "MA.1.B.2.a":
            (.menge, "Unterscheide freie und besetzte Plätze in einem neuen Bild.")
        case "MA.1.A.1.e", "MA.1.C.2.e":
            (.stelle, "Lege Zahlen mit einer leeren Zehnerstelle.")
        case "MA.1.B.3.c":
            (.stelle, "Wie erkennst du am Platz einer Ziffer, wie viel sie wert ist?")
        case "MA.1.A.1.b", "MA.1.A.4.b":
            (.gleich, "Finde den fehlenden Teil einer Rechnung mit zwei gleich grossen Seiten.")
        case "MA.1.A.4.a":
            (.gleich, "Wie bringst du zwei Seiten einer Waage ins Gleichgewicht?")
        case "MA.1.A.1.g", "MA.1.C.2.g":
            (.bruch, "Vergleiche ein Stück von jedem Streifen. Was ändert sich, wenn die Streifen verschieden lang sind?")
        case "D.5.A.1.a", "D.3.A.1.a", "D.4.A.1.c":
            (.laut, "Hör auf den Anfang und das Ende eines Wortes. Welche Buchstaben gehören zusammen?")
        case "NMG.3.3.d":
            (.wasser, "Lies ein neues Protokoll. Welche Vermutung kannst du mit einer Beobachtung prüfen?")
        case "NMG.3.4.b", "NMG.6.3.c":
            (.wasser, "Beobachte, was sich ändern kann, wenn du dasselbe Material anders formst.")
        case "MI.2.2.a", "MI.2.2.e":
            (.schleife, "Folge zwei Befehlen der Reihe nach und beginne wieder von vorn.")
        case "MI.2.2.c", "MI.2.2.d", "MI.2.2.f":
            (.schleife, "Übe zuerst eine Wiederholung mit fester Rundenzahl. Wo beginnt die nächste Runde?")
        default: nil
        }
    }
}

public extension Lernreise {
    func denkangebot(_ id: Stationsjournal.Kennung) -> Denkangebot? {
        guard runde == nil, legeweg == nil, kanton == id.kanton,
              stationen.istAktuell(id), let b = stationen.letzter(kanton, id.code),
              b.arbeitsblatt == nil, b.blatt.station.klasse == stufe,
              let (thema, verbindung) = b.blatt.station.denkziel,
              thema.fach == b.blatt.station.fach else { return nil }
        let grund: String
        if !b.passt {
            grund = "Deine Antwort war anders. Du kannst die Idee mit einem anderen Beispiel ausprobieren."
        } else if b.eigenerWeg?.form == .offen {
            grund = "Du hast ohne eigenen Versuch verglichen."
        } else {
            switch (b.erneuterWeg?.vergleich ?? b.zweite).angabe {
            case .üben: grund = "Du möchtest noch einmal üben."
            case .unsicher: grund = "Du bist bei der zweiten Aufgabe noch unsicher."
            case .offen: grund = "Du hast die zweite Aufgabe offengelassen."
            default:
                guard b.hilfeGenutzt || (b.eigenerWeg?.hilfen ?? 0) > 0 else { return nil }
                grund = "Du hattest eine Hilfe geöffnet. Hier kannst du es noch einmal probieren."
            }
        }
        let start = denkbuch.kennung(thema, ort: kanton.rawValue, klasse: stufe)
        let titel: String
        if denkbuch.termin(start) != nil { titel = "Zur fertigen Runde" }
        else if start.abgegeben || start.hilfen > 0 || start.lauf > 1 || start.schritt > 0 {
            titel = "Weiterüben"
        } else { titel = "Ausprobieren" }
        return Denkangebot(id: id, start: start, grund: grund, verbindung: verbindung,
                           taste: titel + " · " + thema.titel)
    }

    /// Vor jeder Eingabe prüfen. Der Startpunkt des Fensters bleibt stabil,
    /// die Kennung der einzelnen Aufgabe ändert sich nach jedem Schritt.
    func nimmtAn(_ angebot: Denkangebot, _ frage: Denkkennung) -> Bool {
        guard let aktuell = denkangebot(angebot.id) else { return false }
        return aktuell.start == frage && angebot.start.gebiet == frage.gebiet &&
            angebot.start.ort == frage.ort && angebot.start.klasse == frage.klasse
    }
}

/// Das zusätzliche Beispiel wird nur auf dem offenen Blatt ausprobiert.
/// Es verändert weder die bestätigte Wahl noch die Wiederholungsfrist.
public struct Denkbeispiel: Equatable, Sendable {
    public let grund, frage, tipp: String
    public let antworten: [String]
    let ziel: Int
    private let vergleich: [String]
    private let probe: String

    private init(_ grund: String, _ frage: String, _ tipp: String, _ antworten: [String],
                 _ ziel: Int, _ vergleich: [String], _ probe: String) {
        self.grund = grund
        self.frage = frage
        self.tipp = tipp
        self.antworten = antworten
        self.ziel = ziel
        self.vergleich = vergleich
        self.probe = probe
    }

    public var ansage: String {
        ([grund, frage] + antworten.enumerated().map { "Wahl \($0.offset + 1). " + $0.element })
            .joined(separator: " ")
    }

    public func rückmeldung(_ wahl: Int?) -> String? {
        guard let wahl, antworten.indices.contains(wahl) else { return nil }
        let ergebnis = wahl == ziel ? "Das passt. " : "Vergleiche noch einmal. "
        return ergebnis + vergleich[wahl] + " " + probe
    }

    fileprivate static func frage(_ g: Denkgebiet, einfach: Bool, grund: String) -> Self {
        switch (g, einfach) {
        case (.menge, true):
            Self(grund, "Vier Murmeln liegen in einer Reihe. Du schiebst sie zu einem Haufen. Wie viele sind es jetzt?",
                 "Berühre beim Zählen jede Murmel nur einmal.", ["Drei", "Vier", "Fünf"], 1,
                 ["Es wurde keine weggenommen.", "Die Lage hat sich geändert.", "Es kam keine neue dazu."],
                 "Zeige vier Finger. Spreize sie und schliesse die Lücken. Es bleiben vier.")
        case (.menge, false):
            Self(grund, "Von acht Stühlen sind zwei leer. Ein Kind wechselt auf einen leeren Stuhl. Wie viele sind danach besetzt?",
                 "Was passiert mit dem alten Platz des Kindes?", ["Sechs", "Sieben", "Fünf"], 0,
                 ["Ein Platz wird frei und einer besetzt.", "Es kommt kein Kind dazu.", "Kein Kind geht weg."],
                 "Markiere sechs von acht Kreisen. Versetze genau eine Markierung. Es bleiben sechs.")
        case (.stelle, true):
            Self(grund, "Zwei Hunderter, kein Zehner und sechs Einer. Wie schreibst du die Zahl?",
                 "Zeichne für jede Stelle ein Feld.", ["260", "26", "206"], 2,
                 ["Hier steht die Sechs bei den Zehnern.", "Hier fehlen die Hunderter.", "Die Null hält die Zehnerstelle frei."],
                 "Zweihundert und sechs Einer ergeben 206.")
        case (.stelle, false):
            Self(grund, "Du hast 406. Ein Einer wird gegen einen Zehner getauscht. Wie viel ist es jetzt?",
                 "Nimm zuerst eins weg. Lege danach zehn dazu.", ["416", "415", "405"], 1,
                 ["Bei 416 wurde der Einer behalten.", "Der Tausch erhöht die Zahl um neun.", "Nun fehlt noch der neue Zehner."],
                 "Aus 406 werden zuerst 405 und dann 415.")
        case (.gleich, true):
            Self(grund, "Auf einer Waage liegen links neun Würfel, rechts vier. Wie viele gleiche Würfel fehlen rechts?",
                 "Zähle von vier weiter bis neun.", ["Fünf", "Neun", "Dreizehn"], 0,
                 ["Fünf gleichen den Unterschied aus.", "Vier liegen schon rechts.", "Dreizehn ist die Zahl aller Würfel vor dem Ergänzen."],
                 "Vier und fünf sind zusammen neun. Jetzt liegen auf jeder Seite neun.")
        case (.gleich, false):
            Self(grund, "Eine Seite zeigt acht plus zwei. Auf der anderen steht fünf plus eine verdeckte Zahl. Welche Zahl ist verdeckt?",
                 "Beide Seiten sollen denselben Wert haben.", ["Zehn", "Drei", "Fünf"], 2,
                 ["Zehn ist der ganze Wert einer Seite.", "Fünf und drei wären erst acht.", "Die Hälfte von zehn fehlt."],
                 "Acht und zwei ergeben zehn. Fünf und fünf ergeben ebenfalls zehn.")
        case (.bruch, true):
            Self(grund, "Zwei Bänder sind je zwölf Zentimeter lang. Was ist länger?",
                 "Teile das eine Band in Hälften und das andere in Viertel.", ["Ein Viertel", "Eine Hälfte", "Beide Stücke sind gleich lang"], 1,
                 ["Ein Viertel ist nur eines von vier Stücken.", "Eine Hälfte umfasst zwei Viertel.", "Die ganzen Bänder sind gleich lang."],
                 "Eine Hälfte misst sechs Zentimeter. Ein Viertel misst drei.")
        case (.bruch, false):
            Self(grund, "Vergleiche ein Viertel von 24 Zentimetern und ein Drittel von 18 Zentimetern. Was ist länger?",
                 "Berechne zuerst beide Längen.", ["Das Viertel", "Das Drittel", "Beide sind gleich lang"], 2,
                 ["Das längere Band wird in mehr Teile geteilt.", "Das kürzere Band wird in weniger Teile geteilt.", "Die verschiedenen Aufteilungen gleichen sich aus."],
                 "24 geteilt durch vier und 18 geteilt durch drei geben beide sechs Zentimeter.")
        case (.laut, true):
            Self(grund, "Welches Wort beginnt mit demselben Laut wie Schule?",
                 "Sprich zuerst nur den Anfang von Schule.", ["Schuh", "Sonne", "Haus"], 0,
                 ["Beide Wörter beginnen mit dem Laut sch.", "Sonne beginnt mit einem anderen Laut.", "Haus beginnt mit einem Hauch."],
                 "Sprich Schule und Schuh langsam. Bei beiden bilden die ersten drei Buchstaben denselben Laut.")
        case (.laut, false):
            Self(grund, "In welchem Wort hörst du den ersten Laut von Schaf ganz am Ende?",
                 "Ziehe nur den letzten Laut jedes Wortes in die Länge.", ["Schal", "Tisch", "Tasse"], 1,
                 ["Bei Schal hörst du ihn am Anfang.", "Tisch endet mit dem gesuchten Laut.", "Tasse endet mit einem kurzen Vokal."],
                 "Vergleiche den Anfang von Schaf mit dem Ende von Tisch. In beiden Fällen steht dort die Gruppe S, C, H.")
        case (.wasser, true):
            Self(grund, "Im Protokoll steht, dass ein grosses Holzstück oben blieb und ein kleiner Stein sank. Was wurde beobachtet?",
                 "Suche zuerst das Wort für das Ding, das oben blieb.", ["Beide sanken", "Der Stein blieb oben", "Das Holzstück blieb oben"], 2,
                 ["Das Holzstück blieb an der Oberfläche.", "Der Stein lag unten.", "Das steht so im Protokoll."],
                 "Über andere Hölzer und Steine sagt dieser Versuch allein noch nichts aus.")
        case (.wasser, false):
            Self(grund, "Eine Knetkugel sinkt. Ein Boot aus demselben Stück Knete schwimmt. Was passt zum Versuch?",
                 "Unterscheide, was gleich blieb und was anders wurde.", ["Die Form änderte sich", "Es kam Knete dazu", "Jedes Boot schwimmt"], 0,
                 ["Das gleiche Stück wurde umgeformt.", "Es blieb die gleiche Menge Knete.", "Beobachtet wurde nur dieses Boot."],
                 "Die hohle Form kann mehr Wasser verdrängen, bevor Wasser hineinläuft. Das kann bei gleicher Masse zum Schwimmen reichen.")
        case (.schleife, true):
            Self(grund, "Wiederhole zweimal die Folge Klatschen, Winken. Was machst du an dritter Stelle?",
                 "Beginne nach dem zweiten Befehl wieder von vorn.", ["Winken", "Klatschen", "Aufhören"], 1,
                 ["Winken ist der zweite Befehl jeder Runde.", "Damit beginnt die zweite Runde.", "Eine Runde fehlt noch."],
                 "Klatschen, Winken, Klatschen, Winken. Das dritte Zeichen ist Klatschen.")
        case (.schleife, false):
            Self(grund, "Zuerst einmal winken. Dann dreimal die Folge Klatschen, Stampfen. Was kommt an fünfter Stelle?",
                 "Das Winken gehört nicht zur Wiederholung.", ["Winken", "Klatschen", "Stampfen"], 2,
                 ["Gewinkt wird nur am Anfang.", "Geklatscht wird an zweiter, vierter und sechster Stelle.", "Hier endet die zweite Runde."],
                 "Winken, Klatschen, Stampfen, Klatschen, Stampfen, Klatschen, Stampfen.")
        }
    }
}

public extension Denkbuch {
    func beispiel(_ id: Denkkennung) -> Denkbeispiel? {
        guard id == kennung(id.gebiet, ort: id.ort, klasse: id.klasse),
              termin(id) != nil else { return nil }
        let belege = runde(id)
        let grund: String
        let einfach: Bool
        if belege.contains(where: { $0.art == .offen }) {
            grund = "Du hast eine Wahl offengelassen. Probier eine kurze Aufgabe dazu."
            einfach = true
        } else if belege.contains(where: { $0.art == .abweichend }) {
            grund = "Eine Wahl war anders. Probiere die Idee mit einem neuen Beispiel."
            einfach = true
        } else if belege.contains(where: { !$0.sicher }) {
            grund = "Deine drei Wahlen passen. Du hast auch unsicher gewählt. Probiere es in Ruhe."
            einfach = true
        } else if belege.contains(where: { $0.id.hilfen > 0 }) {
            grund = "Deine drei Wahlen passen. Du hattest einen Tipp geöffnet. Probiere das neue Beispiel zuerst ohne Tipp."
            einfach = true
        } else {
            grund = "Alle drei Wahlen passen. Was ändert sich bei dieser neuen Aufgabe?"
            einfach = false
        }
        return .frage(id.gebiet, einfach: einfach, grund: grund)
    }
}

/// Kleine Modelle für das bestätigte Blatt. Die Eingaben sind flüchtig.
public extension Denkkennung {
    func waagenprobe(_ zahl: Int) -> String? {
        guard abgegeben, gebiet == .gleich else { return nil }
        if schritt == 1 {
            guard (0...5).contains(zahl) else { return nil }
            let rechts = zahl == 5 ? "nur der Beutel" : (zahl == 4 ? "ein Gewicht und der Beutel" : "\(5 - zahl) Gewichte und der Beutel")
            return "Links sind noch \(12 - zahl) Gewichte. Rechts siehst du \(rechts)."
        }
        guard (0...20).contains(zahl) else { return nil }
        let links = schritt == 0 ? 12 : 6 + zahl
        let rechts = schritt == 0 ? zahl + 5 : 12
        let rechnung = schritt == 0
            ? "Links ist acht plus vier gleich zwölf. Rechts ist \(zahl) plus fünf gleich \(rechts)."
            : "Links ist sechs plus \(zahl) gleich \(links). Rechts ist neun plus drei gleich zwölf."
        if links == rechts { return rechnung + " Beide Seiten sind gleich viel." }
        let seite = links > rechts ? "Links" : "Rechts"
        return rechnung + " \(seite) sind es \(abs(links - rechts)) mehr."
    }

    var befehle: [String] {
        guard abgegeben, gebiet == .schleife else { return [] }
        let paar = schritt == 2 ? ["Klatschen", "Stampfen"] : ["Schritt", "Drehung"]
        return Array(repeating: paar, count: schritt == 2 ? 2 : 3).flatMap { $0 }
    }
}
