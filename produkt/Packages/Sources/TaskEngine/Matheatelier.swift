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
            return bau("Ein Platz für jeden", "Für \(a) Kinder stehen \(b) Stühle bereit. Wie viele fehlen?",
                       .zahl("Stühle"), a - b, "Lege für jedes Kind einen Punkt. Verbinde jeden Stuhl mit einem Kind.",
                       "Ich zähle von \(b) bis \(a) weiter. Das sind \(a - b) weitere Stühle.",
                       "Ein Kind kommt dazu. Wie viele Stühle fehlen jetzt?", .kette(a, b),
                       hilfe: .stühle(a, b))
        case (1, 1):
            let a = i + 2
            return bau("Schritte zu zweit", "Beginne bei \(a). Springe immer zwei weiter. Was kommt nach \(a), \(a + 2), \(a + 4)?",
                       .zahl("Nächste Zahl"), a + 6, "Zeige jeden Sprung mit zwei Fingern.",
                       "Auf \(a + 4) folgen \(a + 5) und \(a + 6). Ich lande auf \(a + 6).",
                       "Springe zweimal rückwärts. Wo bist du jetzt?",
                       hilfe: .sprünge(a))
        case (1, 2):
            let n = i + 5
            return bau("Zerlegen", "Du siehst 3 von \(n) Steinen. Die übrigen sind unter einem Tuch. Wie viele sind versteckt?",
                       .zahl("Steine"), n - 3, "Lege erst alle Steine. Schiebe dann drei weg.",
                       "Drei und \(n - 3) ergeben \(n). Also sind \(n - 3) unter dem Tuch.",
                       "Verstecke einen Stein mehr. Wie viele bleiben sichtbar?",
                       hilfe: .steine(n))
        case (2, 0):
            let z = 2 + i, e = 8 - i
            return bau("Vom Bündel zur Zahl", "In \(z) Säckchen sind je 10 Perlen. \(e) Perlen liegen daneben. Wie viele sind es?",
                       .zahl("Perlen"), z * 10 + e, "Zähle die Säckchen in Zehnerschritten, dann die einzelnen Perlen.",
                       "\(z) Zehner ergeben \(z * 10). Mit \(e) Einern sind es \(z * 10 + e).",
                       "Öffne ein Säckchen. Was ändert sich an der Anzahl?",
                       hilfe: .perlen(z, e))
        case (2, 1):
            let a = i + 3, b = 10 - i
            return bau("Messen ab einer Marke", "Ein Band liegt auf dem Massstab von der Marke \(a) cm bis zur Marke \(a + b) cm. Wie lang ist es?",
                       .zahl("cm"), b, "Zähle die Abstände zwischen den Strichen.",
                       "Die ersten \(a) cm gehören nicht zum Band. \(a + b) minus \(a) ergibt \(b) cm.",
                       "An welcher Marke endet dasselbe Band, wenn es bei 2 cm beginnt?",
                       hilfe: .strecke(a, b))
        case (2, 2):
            let a = i + 2
            return bau("Spiegelbild", "Links neben einer Spiegelachse liegen \(a) Punkte. Auf der Achse liegt genau einer. Wie viele siehst du insgesamt, wenn die Punkte rechts ergänzt sind?",
                       .zahl("Punkte"), 2 * a + 1, "Der Punkt auf der Faltlinie bleibt beim Falten auf sich selbst.",
                       "Links und rechts liegen je \(a) Punkte. Der Punkt auf der Achse zählt einmal. Zusammen sind es \(2 * a + 1).",
                       "Zeichne eine zweite Anordnung mit gleich vielen Punkten.",
                       hilfe: .spiegel(a))
        case (3, 0):
            let preis = 135 + i * 25, rest = 500 - preis
            return bau("Rückgeld", "Das Heft kostet \(komma(preis)) Franken. Du bezahlst mit 5 Franken. Wie viel bekommst du zurück?",
                       .hundertstel("Franken"), rest, "Rechne alles in Rappen. 1 Franken hat 100 Rappen.",
                       "500 minus \(preis) ergibt \(rest) Rappen. Das sind \(komma(rest)) Franken.",
                       "Welche Münzen könnten dein Rückgeld bilden?",
                       hilfe: .rückgeld(preis))
        case (3, 1):
            let a = i + 3, b = i % 3 + 2
            return bau("Zellen im Garten", "Jedes Kästchen ist ein Beet. Es gibt \(b) Reihen mit je \(a) Beeten. Wie viele Beete sind es?",
                       .zahl("Beete"), a * b, "Zähle die Beete in einer Reihe und dann die Reihen.",
                       "\(b) Reihen mal \(a) Beete ergeben \(a * b) Beete.",
                       "Wie viele Beete kommen bei einer weiteren Spalte dazu?", .rechteck(a, b),
                       hilfe: .beete(a, b))
        case (3, 2):
            let a = i + 2, b = 9 - i, c = i % 3 + 1
            return bau("Abstimmung", "Jede Person hatte eine Stimme. Rot erhält \(a), Blau \(b), Gelb \(c). Wie viele Personen haben abgestimmt?",
                       .zahl("Personen"), a + b + c, "Zähle alle drei Balken zusammen.",
                       "Rot und Blau ergeben \(a + b). Mit Gelb sind es \(a + b + c) Stimmen.",
                       "Eine Stimme wandert von Blau zu Rot. Wie ändert sich die Gesamtzahl?", .wahl([a, b, c]),
                       hilfe: .stimmen(a, b, c))
        case (4, 0):
            let anfang = (7 + i) * 60 + 43, dauer = 22 + 4 * i
            return bau("Fahrplan", "Abfahrt um \(zeit(anfang)) Uhr. Die Fahrt dauert \(dauer) Minuten. Wann kommst du an?",
                       .uhrzeit, anfang + dauer, "Rechne zuerst bis zur nächsten vollen Stunde.",
                       "Nach 17 Minuten ist es \(zeit(anfang + 17)) Uhr. Noch \(dauer - 17) Minuten ergeben \(zeit(anfang + dauer)) Uhr.",
                       "Der Anschluss fährt zehn Minuten danach. Wann ist das?",
                       hilfe: .ankunft(anfang, dauer))
        case (4, 1):
            let a = i + 2, b = 2 + i % 3
            return bau("Alle Kombinationen", "Du kannst \(a) verschiedene Brotsorten und \(b) Aufstriche wählen. Wie viele Kombinationen aus einem Brot und einem Aufstrich gibt es?",
                       .zahl("Kombinationen"), a * b, "Halte eine Brotsorte fest. Wie viele Aufstriche sind möglich?",
                       "Zu jeder der \(a) Sorten passen \(b) Aufstriche. Das ergibt \(a * b) Kombinationen.",
                       "Ein weiterer Aufstrich kommt dazu. Wie viele neue Kombinationen entstehen?",
                       hilfe: .brote(a, b))
        case (4, 2):
            let p = 250 + i * 50
            return bau("Kilogramm und Gramm", "Für einen Auftrag brauchst du 2 kg Ton. Drei Pakete zu je \(p) g liegen bereit. Wie viele Gramm fehlen?",
                       .zahl("g"), 2000 - 3 * p, "Drücke die Zielmenge zuerst in Gramm aus.",
                       "2 kg sind 2 000 g. Drei Pakete ergeben \(3 * p) g. Es fehlen \(2000 - 3 * p) g.",
                       "Wie viele ganze Pakete musst du mindestens noch holen?",
                       hilfe: .ton(p))
        case (5, 0):
            let a = i + 4, b = i % 3 + 2
            return bau("Gleich langer Rand", "Ein Garten ist \(a) m lang und \(b) m breit. Wie viele Meter Zaun brauchst du für den ganzen Rand ohne Lücke?",
                       .zahl("m"), (a + b) * 2, "Gehe mit dem Finger einmal um den Garten. Jede Seitenlänge kommt zweimal vor.",
                       "Zwei Seiten zusammen messen \(a + b) m. Gegenüber sind sie gleich lang. Der ganze Rand misst \(2 * (a + b)) m.",
                       "Zeichne ein anderes Rechteck mit demselben Umfang. Vergleiche die Flächen.", .rechteck(a, b),
                       hilfe: .zaun(a, b))
        case (5, 1):
            let cm = 125 + 13 * i, mehr = 45 + i * 4
            return bau("Längen mit Komma", "Ein Band ist \(komma(cm)) m lang, das zweite \(mehr) cm. Wie lang sind beide zusammen in Metern?",
                       .hundertstel("m"), cm + mehr, "1 m hat 100 cm. Bringe die beiden Angaben auf dieselbe Einheit.",
                       "\(cm) cm und \(mehr) cm sind \(cm + mehr) cm. Das sind \(komma(cm + mehr)) m.",
                       "Wie schreibst du die Gesamtlänge in Millimetern?",
                       hilfe: .band(cm, mehr))
        case (5, 2):
            let m = 6 + i, a = m - 3, b = m + 2, c = m + 1
            return bau("Ausgleichen", "Drei Kisten enthalten \(a), \(b) und \(c) Äpfel. Wie viele sind in jeder, wenn alle gleich viel bekommen?",
                       .zahl("Äpfel"), m, "Die Gesamtzahl bleibt gleich. Verteile sie auf drei Kisten.",
                       "Es sind \(3 * m) Äpfel. Durch drei geteilt sind das \(m). Die zweite Kiste gibt zwei ab, die dritte einen.",
                       "Erfinde eine andere Verteilung mit demselben Mittelwert.",
                       hilfe: .kisten(m))
        case (6, 0):
            let a = i + 2, massstab = (i % 3 + 1) * 5000
            return bau("Massstab", "Auf einer Karte im Massstab 1 zu \(massstab) misst ein Weg \(a) cm. Wie viele Meter sind es in Wirklichkeit?",
                       .zahl("m"), a * massstab / 100, "Ein Zentimeter auf der Karte steht für \(massstab) Zentimeter. Wandle am Schluss in Meter um.",
                       "\(a) mal \(massstab) ergibt \(a * massstab) cm. Je 100 cm sind ein Meter. Der Weg misst \(a * massstab / 100) m.",
                       "Welche Länge hätte derselbe Weg auf einer Karte mit doppelt so grosser Massstabszahl?",
                       zusatz: "Freiwilliger Ausblick auf den 3. Zyklus. Hier rechnest du mit dem Massstab einer Karte.",
                       hilfe: .karte(a, massstab))
        case (6, 1):
            let m = 8 + i, hoch = 40 + i * 4
            return bau("Median und Ausreisser", "Die fünf Werte lauten \(m + 1), \(hoch), \(m - 3), \(m), \(m - 1). Bestimme den Median.",
                       .zahl("Mittlerer Wert"), m, "Ordne die Werte. Streiche jeweils den grössten und kleinsten Wert.",
                       "Geordnet sind es \(m - 3), \(m - 1), \(m), \(m + 1), \(hoch). In der Mitte steht \(m).",
                       "Verdopple nur den grössten Wert. Wie verändern sich Mittelwert und Median?",
                       zusatz: "Freiwillige Zusatzaufgabe. Hier lernst du neben dem Durchschnitt auch den Median kennen.",
                       hilfe: .mitte(m, hoch))
        default:
            let gute = i + 1
            return bau("Zufall im Beutel", "Im Beutel sind \(gute) gestreifte und \(10 - gute) gepunktete Kugeln. Alle werden gleich wahrscheinlich gezogen. Wie gross ist die Chance für eine gestreifte Kugel in Prozent?",
                       .zahl("Prozent"), gute * 10, "Zähle alle Kugeln. Wie viele von 100 entsprechen einem von zehn?",
                       "Von zehn Kugeln sind \(gute) gestreift. Das entspricht \(10 * gute) von 100 und damit \(10 * gute) Prozent.",
                       "Lege nach jedem Zug die Kugel zurück. Müssen bei zehn Zügen genau \(gute) gestreifte kommen?",
                       zusatz: "Freiwillige Zusatzaufgabe. Hier gibst du die Chance auf einen Treffer genau in Prozent an.",
                       hilfe: .kugeln(gute))
        }
    }
}
