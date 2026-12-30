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
        if denkbuch.fertig(start) { titel = "Zur fertigen Runde" }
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
    public let schritt: Zwischenschritt

    // Vorlesetaste und VoiceOver verwenden dieselbe Reihenfolge und dieselben Satzgrenzen.
    private static func satz(_ text: String) -> String {
        if text.hasSuffix(".") || text.hasSuffix("?") || text.hasSuffix("!") { return text }
        return text + "."
    }

    /// Nur auf dem offenen Beispielblatt. Kein dritter Wert neben den
    /// bestätigten und den offengelassenen Antworten des Denkbuchs.
    public struct Zwischenschritt: Equatable, Sendable {
        public let frage: String
        public let antworten: [String]
        fileprivate let ziel: Int
        fileprivate let hinweise: [String]

        public var wahlansagen: [String] {
            ["Erste Möglichkeit. " + Denkbeispiel.satz(antworten[0]),
             "Zweite Möglichkeit. " + Denkbeispiel.satz(antworten[1])]
        }

        public var ansage: String {
            ([frage] + wahlansagen).joined(separator: " ")
        }

        public func rückmeldung(_ wahl: Int?) -> String? {
            guard let wahl, antworten.indices.contains(wahl) else { return nil }
            return (wahl == ziel ? "Das passt. " : "Prüfe den Schritt noch einmal. ") + hinweise[wahl]
        }
    }

    private init(_ grund: String, _ frage: String, _ tipp: String, _ antworten: [String],
                 _ ziel: Int, _ vergleich: [String], _ probe: String, _ schritt: Zwischenschritt) {
        self.grund = grund
        self.frage = frage
        self.tipp = tipp
        self.antworten = antworten
        self.ziel = ziel
        self.vergleich = vergleich
        self.probe = probe
        self.schritt = schritt
    }

    public var wahlansagen: [String] {
        antworten.enumerated().map { "Wahl \($0.offset + 1). " + Self.satz($0.element) }
    }

    public var ansage: String {
        ([grund, frage] + wahlansagen).joined(separator: " ")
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
                 "Zeige vier Finger. Spreize sie und schliesse die Lücken. Es bleiben vier.",
                 Zwischenschritt(frage: "Male für jede Murmel einen Punkt. Was passiert beim Zusammenschieben mit der Zahl der Punkte?",
                                 antworten: ["Sie bleibt gleich.", "Sie wird kleiner."], ziel: 0,
                                 hinweise: ["Jede Murmel hat weiter ihren eigenen Punkt. Nur die Abstände werden kleiner.",
                                            "Schiebe die Punkte näher zusammen. Ist dabei ein Punkt verschwunden?"]))
        case (.menge, false):
            Self(grund, "Von acht Stühlen sind zwei leer. Ein Kind wechselt auf einen leeren Stuhl. Wie viele sind danach besetzt?",
                 "Was passiert mit dem alten Platz des Kindes?", ["Sechs", "Sieben", "Fünf"], 0,
                 ["Ein Platz wird frei und einer besetzt.", "Es kommt kein Kind dazu.", "Kein Kind geht weg."],
                 "Markiere sechs von acht Kreisen. Versetze genau eine Markierung. Es bleiben sechs.",
                 Zwischenschritt(frage: "Ein Kind steht auf und hat sich noch nicht wieder gesetzt. Wie viele Stühle sind in diesem Moment leer?",
                                 antworten: ["Zwei", "Drei"], ziel: 1,
                                 hinweise: ["Zwei Stühle waren schon vorher leer. Der alte Platz kommt kurz dazu.",
                                            "Zu den zwei freien Plätzen kommt der eben verlassene Platz. Beim Hinsetzen fällt einer wieder weg."]))
        case (.stelle, true):
            Self(grund, "Zwei Hunderter, kein Zehner und sechs Einer. Wie schreibst du die Zahl?",
                 "Zeichne für jede Stelle ein Feld.", ["260", "26", "206"], 2,
                 ["Hier steht die Sechs bei den Zehnern.", "Hier fehlen die Hunderter.", "Die Null hält die Zehnerstelle frei."],
                 "Zweihundert und sechs Einer ergeben 206.",
                 Zwischenschritt(frage: "Zeichne drei Felder für Hunderter, Zehner und Einer. In welchem Feld liegt kein Plättchen?",
                                 antworten: ["Bei den Einern", "Bei den Zehnern"], ziel: 1,
                                 hinweise: ["Für die Einer brauchst du sechs Plättchen. Schau auf das mittlere Feld.",
                                            "Halte die Stelle des leeren mittleren Felds mit einer Null frei."]))
        case (.stelle, false):
            Self(grund, "Du hast 406. Nimm einen Einer weg und lege einen Zehner dazu. Welche Zahl hast du jetzt?",
                 "Nimm zuerst eins weg. Lege danach zehn dazu.", ["416", "415", "405"], 1,
                 ["Bei 416 wurde der Einer behalten.", "Zehn dazu und eins weg ergibt neun mehr.", "Nun fehlt noch der neue Zehner."],
                 "Aus 406 werden zuerst 405 und dann 415.",
                 Zwischenschritt(frage: "Lege 406 mit Plättchen. Nimm zuerst einen Einer weg. Welche Zahl liegt jetzt da?",
                                 antworten: ["405", "396"], ziel: 0,
                                 hinweise: ["Die vier Hunderter bleiben liegen. Ergänze jetzt einen Zehner.",
                                            "Bei 396 fehlen zehn. Entferne nur ein Plättchen bei den Einern."]))
        case (.gleich, true):
            Self(grund, "Auf einer Waage liegen links neun Würfel, rechts vier. Wie viele gleiche Würfel fehlen rechts?",
                 "Zähle von vier weiter bis neun.", ["Fünf", "Neun", "Dreizehn"], 0,
                 ["Fünf gleichen den Unterschied aus.", "Vier liegen schon rechts.", "Dreizehn ist die Zahl aller Würfel vor dem Ergänzen."],
                 "Vier und fünf sind zusammen neun. Jetzt liegen auf jeder Seite neun.",
                 Zwischenschritt(frage: "Links liegen neun gleiche Würfel, rechts vier. Lege rechts einen dazu. Sind beide Seiten jetzt gleich schwer?",
                                 antworten: ["Ja", "Nein"], ziel: 1,
                                 hinweise: ["Zähle rechts nach. Vier und eins sind erst fünf. Links liegen immer noch neun.",
                                            "Rechts liegen jetzt fünf. Zähle bis neun weiter. Den ersten zusätzlichen Würfel musst du mitzählen."]))
        case (.gleich, false):
            Self(grund, "Beide Seiten sind gleich viel wert. Links steht acht plus zwei, rechts fünf plus eine verdeckte Zahl. Welche Zahl ist verdeckt?",
                 "Beide Seiten sollen denselben Wert haben.", ["Zehn", "Drei", "Fünf"], 2,
                 ["Zehn ist der ganze Wert einer Seite.", "Fünf und drei wären erst acht.", "Die Hälfte von zehn fehlt."],
                 "Acht und zwei ergeben zehn. Fünf und fünf ergeben ebenfalls zehn.",
                 Zwischenschritt(frage: "Decke die rechte Seite ab. Welchen Wert hat die linke Seite mit acht plus zwei?",
                                 antworten: ["Zehn", "Sechs"], ziel: 0,
                                 hinweise: ["Das ist der Wert der ganzen Seite. Auf der anderen Seite ist ein Teil davon schon zu sehen.",
                                            "Sechs erhältst du, wenn du zwei abziehst. Zähle von acht aus zwei Schritte vorwärts."]))
        case (.bruch, true):
            Self(grund, "Zwei Bänder sind je zwölf Zentimeter lang. Was ist länger, eine Hälfte des ersten Bandes oder ein Viertel des zweiten?",
                 "Teile das eine Band in Hälften und das andere in Viertel.", ["Ein Viertel", "Eine Hälfte", "Beide Stücke sind gleich lang"], 1,
                 ["Ein Viertel ist nur eines von vier Stücken.", "Eine Hälfte umfasst zwei Viertel.", "Die ganzen Bänder sind gleich lang. Vergleiche je ein abgeschnittenes Stück."],
                 "Eine Hälfte misst sechs Zentimeter. Ein Viertel misst drei.",
                 Zwischenschritt(frage: "Falte ein Band von zwölf Zentimetern genau in der Mitte. Wie lang ist eine Hälfte?",
                                 antworten: ["Drei Zentimeter", "Sechs Zentimeter"], ziel: 1,
                                 hinweise: ["Zwei Stücke zu je drei Zentimetern ergeben erst sechs. Das Band ist doppelt so lang.",
                                            "Zwei solche Stücke füllen das ganze Band. Vergleiche nun mit vier gleich langen Teilen."]))
        case (.bruch, false):
            Self(grund, "Vergleiche ein Viertel von 24 Zentimetern und ein Drittel von 18 Zentimetern. Was ist länger?",
                 "Berechne zuerst beide Längen.", ["Das Viertel", "Das Drittel", "Beide sind gleich lang"], 2,
                 ["Das längere Band wird in mehr Teile geteilt.", "Das kürzere Band wird in weniger Teile geteilt.", "Die verschiedenen Aufteilungen gleichen sich aus."],
                 "24 geteilt durch vier und 18 geteilt durch drei geben beide sechs Zentimeter.",
                 Zwischenschritt(frage: "Teile das längere Band von 24 Zentimetern in vier gleich lange Stücke. Wie lang ist eines davon?",
                                 antworten: ["Sechs Zentimeter", "Acht Zentimeter"], ziel: 0,
                                 hinweise: ["Vier Stücke zu je sechs Zentimetern ergeben 24. Teile jetzt die 18 Zentimeter durch drei.",
                                            "Drei Stücke zu je acht Zentimetern ergeben schon 24. Du brauchst vier gleich lange Stücke."]))
        case (.laut, true):
            Self(grund, "Welches Wort beginnt mit demselben Laut wie Schule?",
                 "Sprich zuerst nur den Anfang von Schule.", ["Schuh", "Sonne", "Haus"], 0,
                 ["Beide Wörter beginnen mit dem Laut sch.", "Sonne beginnt mit einem anderen Laut.", "Haus beginnt mit einem Hauch."],
                 "Sprich Schule und Schuh langsam. Bei beiden bilden die ersten drei Buchstaben denselben Laut.",
                 Zwischenschritt(frage: "Sprich Schule und Schale langsam. Was hörst du am Anfang?",
                                 antworten: ["Den gleichen Laut", "Zwei verschiedene Laute"], ziel: 0,
                                 hinweise: ["Beide Wörter beginnen gleich. Vergleiche jetzt diesen Laut mit dem Anfang der drei Wörter in der Aufgabe.",
                                            "Die Vokale sind verschieden. Höre noch einmal auf den Laut vor dem ersten Vokal."]))
        case (.laut, false):
            Self(grund, "In welchem Wort hörst du den ersten Laut von Schaf ganz am Ende?",
                 "Ziehe nur den letzten Laut jedes Wortes in die Länge.", ["Schal", "Tisch", "Tasse"], 1,
                 ["Bei Schal hörst du ihn am Anfang.", "Tisch endet mit dem gesuchten Laut.", "Tasse endet mit einem kurzen Vokal."],
                 "Vergleiche den Anfang von Schaf mit dem Ende von Tisch. In beiden Fällen steht dort die Gruppe S, C, H.",
                 Zwischenschritt(frage: "Sprich Schaf und Busch. Wo hörst du in Busch den Anfangslaut von Schaf?",
                                 antworten: ["Am Anfang", "Am Ende"], ziel: 1,
                                 hinweise: ["Busch beginnt mit einem B. Ziehe den Laut nach dem U in die Länge.",
                                            "Der Laut nach dem U klingt wie der Anfang von Schaf. Prüfe jetzt das Ende jedes angebotenen Wortes."]))
        case (.wasser, true):
            Self(grund, "Im Protokoll steht, dass ein grosses Holzstück oben blieb und ein kleiner Stein sank. Was wurde beobachtet?",
                 "Suche zuerst das Wort für das Ding, das oben blieb.", ["Beide sanken", "Der Stein blieb oben", "Das Holzstück blieb oben"], 2,
                 ["Das Holzstück blieb an der Oberfläche.", "Der Stein lag unten.", "Das steht so im Protokoll."],
                 "Über andere Hölzer und Steine sagt dieser Versuch allein noch nichts aus.",
                 Zwischenschritt(frage: "Im Protokoll steht, dass der kleine Stein sank. Wo zeichnest du ihn ein, wenn er ganz nach unten gesunken ist?",
                                 antworten: ["Am Boden", "An der Oberfläche"], ziel: 0,
                                 hinweise: ["Der Stein ist unten. Suche jetzt im Protokoll die Beobachtung zum Holzstück.",
                                            "Die Oberfläche ist oben. Lies noch einmal, was mit dem Stein passiert ist."]))
        case (.wasser, false):
            Self(grund, "Eine Knetkugel sinkt. Ein Boot aus demselben Stück Knete schwimmt. Was passt zum Versuch?",
                 "Unterscheide, was gleich blieb und was anders wurde.", ["Die Form änderte sich", "Es kam Knete dazu", "Jedes Boot schwimmt"], 0,
                 ["Das gleiche Stück wurde umgeformt.", "Es blieb die gleiche Menge Knete.", "Beobachtet wurde nur dieses Boot."],
                 "Die hohle Form kann mehr Wasser verdrängen, bevor Wasser hineinläuft. Das kann bei gleicher Masse zum Schwimmen reichen.",
                 Zwischenschritt(frage: "Die Knetkugel wird ohne Reste zum Boot geformt. Was bleibt dabei gleich?",
                                 antworten: ["Die Form", "Die Menge Knete"], ziel: 1,
                                 hinweise: ["Vergleiche die runde Kugel mit dem hohlen Boot. Ihre Umrisse sehen verschieden aus.",
                                            "Es ist das gleiche Stück. Suche jetzt die Aussage über die beobachtete Veränderung."]))
        case (.schleife, true):
            Self(grund, "Wiederhole zweimal die Folge Klatschen, Winken. Was machst du an dritter Stelle?",
                 "Beginne nach dem zweiten Befehl wieder von vorn.", ["Winken", "Klatschen", "Aufhören"], 1,
                 ["Winken ist der zweite Befehl jeder Runde.", "Damit beginnt die zweite Runde.", "Eine Runde fehlt noch."],
                 "Klatschen, Winken, Klatschen, Winken. Das dritte Zeichen ist Klatschen.",
                 Zwischenschritt(frage: "Spiele nur die erste Runde mit Klatschen und Winken. Wie viele Befehle hast du ausgeführt?",
                                 antworten: ["Zwei", "Vier"], ziel: 0,
                                 hinweise: ["Nach zwei Befehlen ist eine Runde fertig. Der dritte Befehl beginnt die nächste Runde.",
                                            "Nach vier Befehlen wären beide Runden fertig. Zähle nur bis zum ersten Winken."]))
        case (.schleife, false):
            Self(grund, "Zuerst einmal winken. Dann dreimal die Folge Klatschen, Stampfen. Was kommt an fünfter Stelle?",
                 "Das Winken gehört nicht zur Wiederholung.", ["Winken", "Klatschen", "Stampfen"], 2,
                 ["Gewinkt wird nur am Anfang.", "Geklatscht wird an zweiter, vierter und sechster Stelle.", "Hier endet die zweite Runde."],
                 "Winken, Klatschen, Stampfen, Klatschen, Stampfen, Klatschen, Stampfen.",
                 Zwischenschritt(frage: "Winke einmal. Spiele dann nur eine Runde mit Klatschen und Stampfen. An welcher Stelle bist du nach dem Stampfen?",
                                 antworten: ["An der zweiten", "An der dritten"], ziel: 1,
                                 hinweise: ["Das Winken am Anfang zählt mit. Danach folgen zwei Befehle.",
                                            "Das Winken zählt einmal. Setze die zweite Runde an den Stellen vier und fünf fort."]))
        }
    }
}

public extension Denkbuch {
    func beispiel(_ id: Denkkennung) -> Denkbeispiel? {
        guard id == kennung(id.gebiet, ort: id.ort, klasse: id.klasse),
              fertig(id) else { return nil }
        let belege = runde(id)
        let grund: String
        let einfach: Bool
        let offen = belege.filter { $0.art == .offen }
        let anders = belege.filter { $0.art == .abweichend }
        if !offen.isEmpty || !anders.isEmpty {
            var teile = [String]()
            if !offen.isEmpty {
                let aufgaben = offen.map { String($0.id.schritt + 1) }
                let welche = aufgaben.count == 3 ? "alle drei Aufgaben" :
                    (aufgaben.count == 1 ? "Aufgabe " : "die Aufgaben ") + aufgaben.joined(separator: " und ")
                teile.append("Du hast " + welche + " offengelassen. Dafür gibt es keine Wertung.")
            }
            if let b = anders.first {
                teile.append("Bei Aufgabe \(b.id.schritt + 1) war deine Wahl anders. " + b.id.aufgabe.auftrag)
            } else if let b = offen.first {
                teile.append("Tipp zu Aufgabe \(b.id.schritt + 1) · " + b.id.aufgabe.tipp)
            }
            grund = teile.joined(separator: " ")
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
