import Foundation

/// Kurze offene Sachaufgaben mit festem Kontext und unabhängig eingeblendeter
/// Einheit. Es wird nur die Eingabe im Feld geprüft, kein Verfahren abgeleitet.
public struct Matheatelier: Identifiable, Equatable, Sendable {
    public enum Darstellung: Equatable, Sendable {
        case ohne
        case wahl([Int])
        case rechteck(Int, Int)
        case kette(Int, Int)
    }

    public enum Format: Equatable, Sendable {
        case zahl(String)
        case hundertstel(String)
        case uhrzeit

        public var vorgabe: String {
            switch self {
            case .zahl(let einheit), .hundertstel(let einheit): einheit
            case .uhrzeit: "Uhrzeit · Stunden und Minuten"
            }
        }

        public func zeigen(_ wert: Int) -> String {
            switch self {
            case .zahl: return String(wert)
            case .hundertstel: return "\(wert / 100)," + Self.zwei(wert % 100)
            case .uhrzeit: return Self.zwei(wert / 60) + ":" + Self.zwei(wert % 60)
            }
        }

        private static func zwei(_ zahl: Int) -> String {
            zahl < 10 ? "0" + String(zahl) : String(zahl)
        }

    }

    public enum Abgleich: Equatable, Sendable { case leer, format, passt, prüfen }
    public let id: String
    public let titel: String
    public let frage: String
    public let format: Format
    public let tipp: String
    public let weg: String
    public let vertiefung: String
    public private(set) var zusatzHinweis: String?
    public let bild: Darstellung
    public let nummer: Int
    private let wert: Int
    public let hilfe: Atelierhilfe

    public var lösung: String { format.zeigen(wert) }

    public func abgleich(_ text: String) -> Abgleich {
        if text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return .leer }
        guard let zahl = format.lesen(text) else { return .format }
        return zahl == wert ? .passt : .prüfen
    }

    public static func serien(_ stufe: Int) -> [[Self]] {
        guard (1...6).contains(stufe) else { return [] }
        return (0..<3).map { thema in
            (0..<6).map { i in aufgabe(stufe, thema, i) }
        }
    }

    private static func aufgabe(_ klasse: Int, _ thema: Int, _ i: Int) -> Self {
        func bau(_ titel: String, _ frage: String, _ format: Format, _ wert: Int,
                 _ tipp: String, _ weg: String, _ weiter: String, _ bild: Darstellung = .ohne,
                 zusatz: String? = nil, hilfe: Atelierhilfe) -> Self {
            Self(id: "atelier-\(klasse)-\(thema)-\(i)-v1", titel: titel, frage: frage,
                 format: format, tipp: tipp, weg: weg, vertiefung: weiter, zusatzHinweis: zusatz,
                 bild: bild, nummer: i + 1, wert: wert, hilfe: hilfe)
        }
        func komma(_ wert: Int) -> String { Format.hundertstel("").zeigen(wert) }
        func zeit(_ wert: Int) -> String { Format.uhrzeit.zeigen(wert) }
        switch (klasse, thema) {
        case (1, 0):
            let a = 4 + i, b = 2 + i % 3
            return bau("Ein Platz für jeden", "Für \(a) Kinder stehen \(b) Stühle bereit. Jedes Kind braucht einen Stuhl. Wie viele Stühle fehlen?",
                       .zahl("Stühle"), a - b, "Lege für jedes Kind einen Punkt. Verbinde jeden Stuhl mit einem Kind.",
                       "Ich zähle ab \(b) bis \(a) weiter. Für jeden Schritt fehlt ein Stuhl. Mit \(a - b) neuen und \(b) alten Stühlen haben alle \(a) Kinder Platz.",
                       "Lege für \(a) Kinder und \(b) Stühle Plättchen in zwei Farben. Jetzt kommen ein Kind und ein Stuhl dazu. Fehlen mehr, weniger oder gleich viele Stühle? Zeige die Paare.", .kette(a, b),
                       hilfe: .stühle(a, b))
        case (1, 1):
            let a = i + 2
            return bau("Schritte zu zweit", "Beginne bei \(a). Springe immer zwei weiter. Was kommt nach \(a), \(a + 2), \(a + 4)?",
                       .zahl("Nächste Zahl"), a + 6, "Zeige jeden Sprung mit zwei Fingern.",
                       "Von \(a + 4) gehe ich über \(a + 5) zu \(a + 6). Zur Probe gehe ich zwei Schritte zurück und stehe wieder bei \(a + 4).",
                       "Starte wieder bei \(a). Springe dreimal zwei Felder vorwärts. Starte noch einmal dort und springe zweimal drei Felder. Wo landest du jeweils? Zeichne beide Wege.",
                       hilfe: .sprünge(a))
        case (1, 2):
            let n = i + 5
            return bau("Zerlegen", "Du siehst 3 von \(n) Steinen. Die übrigen sind unter einem Tuch. Wie viele sind versteckt?",
                       .zahl("Steine"), n - 3, "Lege erst alle Steine. Schiebe dann drei weg.",
                       "Ich lege \(n) Steine und schiebe drei zur Seite. Unter das Tuch kommen \(n - 3). Ich zähle nach. Drei und \(n - 3) ergeben \(n).",
                       "Von \(n) Steinen siehst du wieder drei. Verstecke einen davon. Was wird mehr, was wird weniger und was bleibt gleich?",
                       hilfe: .steine(n))
        case (2, 0):
            let z = 2 + i, e = 8 - i
            return bau("Vom Bündel zur Zahl", "In \(z) Säckchen sind je 10 Perlen. \(e) Perlen liegen daneben. Wie viele sind es?",
                       .zahl("Perlen"), z * 10 + e, "Zähle die Säckchen in Zehnerschritten, dann die einzelnen Perlen.",
                       "\(z) Zehner ergeben \(z * 10). Mit \(e) Einern sind es \(z * 10 + e). Zum Prüfen packe ich wieder Zehner. Genau \(e) Perlen bleiben lose.",
                       "Leere alle \(z) Säckchen aus. Ein Kind sagt, nun seien es mehr Perlen. Wie kannst du mit Zehnergruppen prüfen, ob das stimmt?",
                       hilfe: .perlen(z, e))
        case (2, 1):
            let a = i + 3, b = 10 - i
            return bau("Messen ab einer Marke", "Ein Band liegt auf dem Massstab von der Marke \(a) cm bis zur Marke \(a + b) cm. Wie lang ist es?",
                       .zahl("cm"), b, "Zähle die Abstände zwischen den Strichen.",
                       "Die ersten \(a) cm gehören nicht zum Band. \(a + b) minus \(a) ergibt \(b) cm. Zur Probe gehe ich von \(a) um \(b) weiter und erreiche \(a + b).",
                       "Ein anderes Band ist \(b) cm lang und endet bei 15 cm. Wo beginnt es? Gehe am Massstab rückwärts und prüfe dann vorwärts.",
                       hilfe: .strecke(a, b))
        case (2, 2):
            let a = i + 2
            return bau("Spiegelbild", "Links neben einer Spiegelachse liegen \(a) Punkte. Auf der Achse liegt genau einer. Wie viele siehst du insgesamt, wenn die Punkte rechts ergänzt sind?",
                       .zahl("Punkte"), 2 * a + 1, "Der Punkt auf der Faltlinie bleibt beim Falten auf sich selbst.",
                       "Ich falte das Blatt. \(a) Punkte liegen auf ihren Partnern. Das sind \(2 * a) Punkte. Der Punkt auf der Achse zählt nur einmal. Zusammen sind es \(2 * a + 1).",
                       "Zeichne wieder \(a) Punkte links und spiegle sie. Setze diesmal zwei Punkte auf die Achse. Wie viele Punkte siehst du? Prüfe durch Falten.",
                       hilfe: .spiegel(a))
        case (3, 0):
            let preis = 135 + i * 25, rest = 500 - preis
            return bau("Rückgeld", "Das Heft kostet \(komma(preis)) Franken. Du bezahlst mit 5 Franken. Wie viel bekommst du zurück?",
                       .hundertstel("Franken"), rest, "Rechne alles in Rappen. 1 Franken hat 100 Rappen.",
                       "500 minus \(preis) ergibt \(rest) Rappen. Das sind \(komma(rest)) Franken. Heftpreis und Rückgeld müssen wieder 5 Franken ergeben.",
                       "Lege \(komma(rest)) Franken auf zwei Arten mit Münzen. Tausche einzelne Münzen, ohne den Betrag zu ändern. Welche Variante braucht weniger Münzen?",
                       hilfe: .rückgeld(preis))
        case (3, 1):
            let a = i + 3, b = i % 3 + 2
            return bau("Zellen im Garten", "Jedes Kästchen ist ein Beet. Es gibt \(b) Reihen mit je \(a) Beeten. Wie viele Beete sind es?",
                       .zahl("Beete"), a * b, "Zähle die Beete in einer Reihe und dann die Reihen.",
                       "\(b) Reihen mal \(a) Beete ergeben \(a * b) Beete. Ich zähle auch von oben nach unten. Es sind \(a) Spalten mit je \(b) Beeten.",
                       "Zeichne \(b) Reihen mit je \(a) Beeten. Vergleiche eine zusätzliche Reihe mit einer zusätzlichen Spalte. Was bringt mehr neue Beete? Begründe.", .rechteck(a, b),
                       hilfe: .beete(a, b))
        case (3, 2):
            let a = i + 2, b = 9 - i, c = i % 3 + 1
            return bau("Abstimmung", "Jede Person wählte genau eine der drei Farben. Rot erhält \(a), Blau \(b), Gelb \(c). Wie viele Personen haben abgestimmt?",
                       .zahl("Personen"), a + b + c, "Zähle alle drei Balken zusammen.",
                       "Rot und Blau ergeben \(a + b). Mit Gelb sind es \(a + b + c) Stimmen. Jede Stimme gehört genau einer Person. Zur Probe zähle ich zuerst Blau und Gelb, dann Rot.",
                       "Rot hat \(a) Stimmen, Blau \(b), Gelb \(c). Eine Person wechselt von Blau zu Rot. Zeichne die drei Balken neu. Was passiert mit der Summe?", .wahl([a, b, c]),
                       hilfe: .stimmen(a, b, c))
        case (4, 0):
            let anfang = (7 + i) * 60 + 43, dauer = 22 + 4 * i
            return bau("Fahrplan", "Abfahrt um \(zeit(anfang)) Uhr. Die Fahrt dauert \(dauer) Minuten. Wann kommst du an?",
                       .uhrzeit, anfang + dauer, "Rechne zuerst bis zur nächsten vollen Stunde.",
                       "Nach 17 Minuten ist es \(zeit(anfang + 17)) Uhr. Noch \(dauer - 17) Minuten ergeben \(zeit(anfang + dauer)) Uhr. Beide Abschnitte zusammen dauern \(dauer) Minuten.",
                       "Du willst um \(zeit(anfang + dauer)) Uhr ankommen. Heute dauert die Fahrt fünf Minuten länger als die geplanten \(dauer) Minuten. Wann musst du los? Rechne rückwärts.",
                       hilfe: .ankunft(anfang, dauer))
        case (4, 1):
            let a = i + 2, b = 2 + i % 3
            return bau("Alle Kombinationen", "Du kannst \(a) verschiedene Brotsorten und \(b) Aufstriche wählen. Wie viele Kombinationen aus einem Brot und einem Aufstrich gibt es?",
                       .zahl("Kombinationen"), a * b, "Halte eine Brotsorte fest. Wie viele Aufstriche sind möglich?",
                       "Zu jeder der \(a) Sorten passen \(b) Aufstriche. Das ergibt \(a * b) Kombinationen. Ich prüfe in einer Tabelle mit \(a) Zeilen und \(b) Spalten, ob jedes Paar genau einmal vorkommt.",
                       "Bei \(a) Brotsorten und \(b) Aufstrichen ist eine Brotsorte ausverkauft. Wie viele Paare fallen weg? Streiche die passenden Felder in deiner Tabelle.",
                       hilfe: .brote(a, b))
        case (4, 2):
            let p = 250 + i * 50
            return bau("Kilogramm und Gramm", "Für einen Auftrag brauchst du 2 kg Ton. Drei Pakete zu je \(p) g liegen bereit. Wie viele Gramm fehlen?",
                       .zahl("g"), 2000 - 3 * p, "Drücke die Zielmenge zuerst in Gramm aus.",
                       "2 kg sind 2 000 g. Drei Pakete ergeben \(3 * p) g. Es fehlen \(2000 - 3 * p) g. Zusammen mit den drei Paketen ergibt die fehlende Menge wieder 2 kg.",
                       "Du kaufst ganze Pakete zu \(p) g. Erreichst du genau 2 kg? Falls das nicht geht, wie viel bleibt mindestens übrig, wenn du 2 kg verbrauchst?",
                       hilfe: .ton(p))
        case (5, 0):
            let a = i + 4, b = i % 3 + 2
            return bau("Gleich langer Rand", "Ein rechteckiger Garten ist \(a) m lang und \(b) m breit. Wie viele Meter Zaun brauchst du für den ganzen Rand ohne Lücke?",
                       .zahl("m"), (a + b) * 2, "Gehe mit dem Finger einmal um den Garten. Jede Seitenlänge kommt zweimal vor.",
                       "Länge und Breite zusammen messen \(a + b) m. Die gegenüberliegenden Seiten sind gleich lang. Der Rand misst \(2 * (a + b)) m. Auch \(2 * a) m plus \(2 * b) m Zaun ergeben so viel.",
                       "Zeichne ein Rechteck von \(a) m mal \(b) m auf Karopapier. Mache es einen Meter kürzer und einen Meter breiter. Vergleiche Rand und Fläche. Was bleibt gleich?", .rechteck(a, b),
                       hilfe: .zaun(a, b))
        case (5, 1):
            let cm = 125 + 13 * i, mehr = 45 + i * 4
            return bau("Längen mit Komma", "Ein Band ist \(komma(cm)) m lang, das zweite \(mehr) cm. Wie lang sind beide zusammen in Metern?",
                       .hundertstel("m"), cm + mehr, "1 m hat 100 cm. Bringe die beiden Angaben auf dieselbe Einheit.",
                       "\(cm) cm und \(mehr) cm sind \(cm + mehr) cm. Das sind \(komma(cm + mehr)) m. Zur Probe ziehe ich \(mehr) cm ab. Es bleiben \(komma(cm)) m.",
                       "Ein \(komma(cm)) m langes Band und ein \(mehr) cm langes Band sollen zusammen 2 m ergeben. Musst du etwas anfügen oder abschneiden? Wie viele Zentimeter?",
                       hilfe: .band(cm, mehr))
        case (5, 2):
            let m = 6 + i, a = m - 3, b = m + 2, c = m + 1
            return bau("Ausgleichen", "Drei Kisten enthalten \(a), \(b) und \(c) Äpfel. Wie viele sind in jeder, wenn alle gleich viel bekommen?",
                       .zahl("Äpfel"), m, "Die Gesamtzahl bleibt gleich. Verteile sie auf drei Kisten.",
                       "Es sind \(3 * m) Äpfel. Durch drei geteilt sind das \(m). Ich lege zwei Äpfel aus der zweiten und einen aus der dritten Kiste in die erste. Jetzt enthalten alle drei gleich viele.",
                       "Verteile \(3 * m) Äpfel auf drei Kisten. Jede soll eine andere Anzahl enthalten als die beiden anderen. Versuche es auf zwei Arten. Warum bleibt der Mittelwert gleich?",
                       hilfe: .kisten(m))
        case (6, 0):
            let a = i + 2, massstab = (i % 3 + 1) * 5000
            return bau("Massstab", "Auf einer Karte im Massstab 1 zu \(massstab) misst ein Weg \(a) cm. Wie viele Meter sind es in Wirklichkeit?",
                       .zahl("m"), a * massstab / 100, "Ein Zentimeter auf der Karte steht für \(massstab) Zentimeter. Wandle am Schluss in Meter um.",
                       "\(a) mal \(massstab) ergibt \(a * massstab) cm. Je 100 cm sind ein Meter. Der Weg misst \(a * massstab / 100) m. Ich kann auch zuerst umrechnen. Ein Zentimeter auf der Karte steht für \(massstab / 100) m. Also rechne ich \(a) mal \(massstab / 100) m.",
                       "Der Weg ist auf der ersten Karte \(a) cm lang. Auf einer zweiten Karte steht 1 cm für \(2 * massstab / 100) m. Wie lang zeichnest du denselben Weg dort? Begründe.",
                       zusatz: "Freiwilliger Ausblick auf den 3. Zyklus. Hier rechnest du mit dem Massstab einer Karte.",
                       hilfe: .karte(a, massstab))
        case (6, 1):
            let m = 8 + i, hoch = 40 + i * 4
            return bau("Median und Ausreisser", "Die fünf Werte lauten \(m + 1), \(hoch), \(m - 3), \(m), \(m - 1). Bestimme den Median.",
                       .zahl("Mittlerer Wert"), m, "Ordne die Werte. Streiche jeweils den grössten und kleinsten Wert.",
                       "Geordnet sind es \(m - 3), \(m - 1), \(m), \(m + 1), \(hoch). In der Mitte steht \(m). Zur Probe zähle ich zwei kleinere und zwei grössere Werte.",
                       "Ersetze in der ersten Liste den Wert \(hoch) durch \(m - 2). Ordne neu. Wie ändern sich Median und Mittelwert? Warum musst du für den Median keine Summe bilden?",
                       zusatz: "Freiwillige Zusatzaufgabe. Hier lernst du neben dem Durchschnitt auch den Median kennen.",
                       hilfe: .mitte(m, hoch))
        default:
            let gute = i + 1
            let gestreift = gute == 1 ? "Eine Kugel ist gestreift" : "\(gute) Kugeln sind gestreift"
            return bau("Zufall im Beutel", "Im Beutel liegen Kugeln. \(gestreift), \(10 - gute) sind gepunktet. Jede Kugel hat die gleiche Chance, gezogen zu werden. Wie gross ist die Chance für eine gestreifte Kugel in Prozent?",
                       .zahl("Prozent"), gute * 10, "Zähle alle Kugeln. Wie viele von 100 entsprechen einem von zehn?",
                       "Ich stelle mir zehn gleiche Beutel vor. Unter 100 Kugeln wären \(10 * gute) gestreift. Das sind \(10 * gute) Prozent. Die gepunkteten machen \(100 - 10 * gute) Prozent aus. Zusammen sind es 100 Prozent.",
                       "Im Beutel liegen zehn Kugeln. \(gestreift). Du ziehst zehnmal und legst jedes Mal zurück. Könntest du nur gepunktete Kugeln ziehen? Erkläre, was möglich und was sicher ist.",
                       zusatz: "Freiwillige Zusatzaufgabe. Hier gibst du die Chance auf einen Treffer genau in Prozent an.",
                       hilfe: .kugeln(gute))
        }
    }
}

extension Matheatelier {
    /// Zwei unabhängige Versuche auf demselben Blatt. Zur zweiten Behauptung
    /// gibt es für jede Plattenzahl wenigstens zwei verschiedene Formen im Raster.
    public func bauprobe(platten: Bool) -> Bauprobe? {
        guard case .rechteck(let x, let y) = bild, format == .zahl("m") else { return nil }
        let anzahl = [6, 8, 12, 16, 18, 24]
        guard anzahl.indices.contains(nummer - 1) else { return nil }
        return Bauprobe(platten: platten, ziel: platten ? anzahl[nummer - 1] : 2 * (x + y))
    }

    /// Der Vergleich betrifft nur die eingestellten Seiten. Weder der
    /// Entwurf noch die Erklärung ändern den Termin der Zahlenaufgabe.
    public struct Bauprobe: Equatable, Sendable {
        public let platten: Bool
        public let ziel: Int
        public private(set) var verglichen = false
        public var paar = Gartenvergleich() {
            didSet { if paar != oldValue { verglichen = false } }
        }

        fileprivate init(platten: Bool, ziel: Int) {
            self.platten = platten
            self.ziel = ziel
            paar.a.setzen(2, 2)
            paar.b.setzen(2, 2)
        }

        public var auftrag: String {
            if platten {
                return "«Gleich viele Bodenplatten bedeuten immer einen gleich langen Rand.» Das sagt Noa. Lege für jeden Platz genau \(ziel) ganze Platten. Jede ist einen Meter lang und einen Meter breit. Kannst du Noas Satz widerlegen?"
            }
            return "«Bei gleich viel Zaun ist auch die Fläche immer gleich gross.» Das sagt Lea. Baue zwei Gärten mit je \(ziel) Metern Zaun. Ein Kästchen ist ein Quadratmeter. Stimmt Leas Satz?"
        }

        public var tipps: [String] {
            if platten {
                return ["Zähle die Platten innen. Wo würdest du eine Schnur um den Platz legen?",
                        "Verteile die Platten gleichmässig auf \(ziel == 24 ? 3 : 2) Reihen. Mit wie vielen Reihen geht es auch ohne Rest?",
                        "Bei 20 Platten kann ich 2 Reihen zu 10 oder 4 Reihen zu 5 legen. Die Ränder messen 24 und 18 Meter. Wie geht das mit \(ziel) Platten?"]
            }
            return ["Gehe von einer Ecke zur gegenüberliegenden am Rand entlang. Was fehlt noch bis zum Start?",
                    "Für eine Länge und eine Breite hast du \(ziel / 2) Meter. Mache eine Seite länger und die andere um gleich viel kürzer.",
                    "Bei 14 Metern Zaun passen 5 mal 2 und 4 mal 3 Meter. Innen zähle ich 10 und 12 Kästchen. Probiere es jetzt mit \(ziel) Metern Zaun."]
        }

        public mutating func vergleichen() { verglichen = true }

        private func mass(_ beet: Gartenvergleich.Beet) -> Int {
            platten ? beet.fläche : beet.umfang
        }

        public var gegenbeispiel: Bool {
            guard verglichen, mass(paar.a) == ziel, mass(paar.b) == ziel else { return false }
            return platten ? paar.a.umfang != paar.b.umfang : paar.gegenbeispiel
        }

        public var rückmeldung: String? {
            guard verglichen else { return nil }
            let a = paar.a, b = paar.b
            if mass(a) != ziel || mass(b) != ziel {
                let teil = mass(a) == ziel ? "B" : (mass(b) == ziel ? "A" : "A und B")
                let einheit = platten ? "Platten" : "Meter Zaun"
                let regel = platten ? "Zähle die Reihen und die Platten je Reihe." : "Zähle alle vier Seiten."
                return "A hat \(mass(a)), B hat \(mass(b)). Gesucht sind jeweils \(ziel) \(einheit). Ändere \(teil). \(regel)"
            }
            if !gegenbeispiel {
                let grund = a == b ? "Die beiden Formen sind gleich." : "Du hast die Seiten vertauscht. Drehe eines der Rechtecke."
                return "\(grund) Ein solches Paar beweist noch kein «immer». Suche eine andere Form."
            }
            let frage = platten ? "Woher kommt der Unterschied am Rand?" : "Woher kommt der Unterschied im Inneren?"
            return "Dein Paar ist ein Gegenbeispiel. \(frage) Erkläre mit den Zahlen von A und B, warum ein Paar genügt."
        }

        public var begründung: String? {
            guard gegenbeispiel else { return nil }
            let a = paar.a, b = paar.b
            if platten {
                return "Beide Plätze haben \(ziel) Platten. Bei A messen zwei benachbarte Seiten zusammen \(a.breite + a.höhe) Meter, bei B sind es \(b.breite + b.höhe) Meter. Verdoppeln ergibt \(a.umfang) und \(b.umfang) Meter. Schon diese beiden verschiedenen Ränder widerlegen Noas «immer»."
            }
            // Lege das schmalere Rechteck mit der langen Seite waagrecht.
            let (schmal, breit) = a.fläche < b.fläche ? (a, b) : (b, a)
            let x = max(schmal.breite, schmal.höhe), y = min(schmal.breite, schmal.höhe)
            let u = max(breit.breite, breit.höhe), d = x - u
            return "Drehe den schmaleren Garten so, dass die lange Seite unten liegt. Beim Garten mit \(x) mal \(y) Metern nehme ich rechts \(d) mal \(y) Kästchen weg. Oben kommen \(d) mal \(u) Kästchen dazu. Der Zaun bleibt \(ziel) Meter lang. Die Fläche wächst von \(schmal.fläche) auf \(breit.fläche) Quadratmeter. Damit ist Leas «immer» widerlegt."
        }
    }
}
