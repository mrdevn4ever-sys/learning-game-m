import Foundation

/// Das eingegebene Ergebnis kann zu einer Zwischenzahl passen. Das zeigt
/// keine Ursache und sagt nichts über den vom Kind gewählten Rechenweg.
public struct Atelierhilfe: Sendable, Equatable {
    public enum Skizze: Sendable, Equatable {
        case sprünge(Int), tuch(Int), bündel(Int, Int), massstab(Int, Int), achse(Int)
    }

    public struct Schritt: Sendable, Equatable {
        public let frage: String
        public let format: Matheatelier.Format
        public let tipp: String
        public let weg: String
        private let wert: Int

        init(_ frage: String, _ format: Matheatelier.Format, _ wert: Int, _ tipp: String, _ weg: String) {
            self.frage = frage
            self.format = format
            self.wert = wert
            self.tipp = tipp
            self.weg = weg
        }

        public var lösung: String { format.zeigen(wert) }

        public func prüfen(_ text: String) -> Matheatelier.Abgleich {
            if text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return .leer }
            guard let n = format.lesen(text) else { return .format }
            return n == wert ? .passt : .prüfen
        }
    }

    struct Spur: Equatable, Sendable {
        let zahl: Int
        let text: String
    }

    public let zwischen: Schritt
    public let weiter: Schritt
    public let bild: Skizze?
    let spuren: [Spur]
    let rückfrage: String
    fileprivate let mittelwertInHundertsteln: Int?

    private init(_ erste: Schritt, _ zweite: Schritt, _ frage: String,
                 _ werte: [(Int, String)], bild: Skizze? = nil, mittelwertInHundertsteln: Int? = nil) {
        zwischen = erste
        weiter = zweite
        self.bild = bild
        self.mittelwertInHundertsteln = mittelwertInHundertsteln
        rückfrage = frage
        spuren = werte.map { Spur(zahl: $0.0, text: $0.1) }
    }
}

extension Matheatelier {
    public func denkanstoss(_ eingabe: String) -> String? {
        let ergebnis = abgleich(eingabe)
        if ergebnis == .format || ergebnis == .prüfen,
           let mittelwert = hilfe.mittelwertInHundertsteln,
           Format.hundertstelOhneEinheit(eingabe) == mittelwert {
            return "Diese Zahl passt zum Durchschnitt. Dafür teilst du die Summe durch fünf. Für den Median ordnest du die Zahlen von klein nach gross. Welche Zahl hat zwei kleinere links und zwei grössere rechts?"
        }
        switch ergebnis {
        case .passt, .leer: return nil
        case .format:
            if format == .hundertstel("m"), let cm = Format.zahl("cm").lesen(eingabe),
               eingabe.lowercased().contains("m"), cm == format.lesen(lösung) {
                return "Als Zentimeter passt die Länge. Gesucht sind Meter. Je 100 Zentimeter ergeben einen Meter."
            }
            return format.schreibhilfe
        case .prüfen:
            guard let n = format.lesen(eingabe) else { return nil }
            return hilfe.spuren.first { $0.zahl == n }?.text ?? hilfe.rückfrage
        }
    }
}

extension Matheatelier.Format {
    public var schreibhilfe: String {
        switch self {
        case .uhrzeit: "Schreibe die Stunden, einen Doppelpunkt und zwei Ziffern für die Minuten. Die Minuten reichen von 00 bis 59."
        case .hundertstel("Franken"): "Schreibe Franken und Rappen mit einem Komma. Für einen Betrag nur in Rappen schreibe «Rp.» dahinter."
        case .hundertstel: "Schreibe die Länge in Metern. Die ersten beiden Stellen nach dem Komma sind die Zentimeter."
        case .zahl: "Gib eine ganze Zahl ein. Die gefragte Einheit steht über dem Feld."
        }
    }
}

extension Atelierhilfe {
    static func stühle(_ a: Int, _ b: Int) -> Self {
        let frei = a - b
        return Self(
            Schritt("Die Stühle sind besetzt. Wie viele Kinder sitzen schon?", .zahl("Kinder"), b,
                    "Auf jedem Stuhl sitzt ein Kind.", "Für jeden der \(b) Stühle zähle ich ein Kind."),
            Schritt("Noch ein Kind kommt. Die \(b) Stühle bleiben. Wie viele Stühle fehlen für \(a + 1) Kinder?",
                    .zahl("Stühle"), frei + 1, "Für das neue Kind fehlt noch ein Stuhl.",
                    "Von \(b) bis \(a + 1) sind es \(frei + 1) Schritte. So viele Stühle fehlen."),
            "Zeige auf die Kinder ohne Platz. Zähle nur diese Kinder.",
            [(a + b, "So viele Kinder und Stühle gibt es zusammen. Paare je ein Kind mit einem Stuhl."),
             (a, "Das ist die Anzahl aller Kinder. Einige sitzen schon."),
             (b, "So viele Stühle stehen schon da. Für wen fehlt noch einer?")])
    }

    static func sprünge(_ a: Int) -> Self {
        Self(
            Schritt("Du stehst bei \(a + 4). Welche Zahl kommt nach nur einem Schritt?", .zahl("Zahl"), a + 5,
                    "Zähle um eins weiter.", "Direkt nach \(a + 4) kommt \(a + 5). Das ist erst die Hälfte des Sprungs."),
            Schritt("Du stehst bei \(a + 6). Springe zweimal um drei vorwärts. Wo landest du?", .zahl("Zahl"), a + 12,
                    "Gehe bei jedem Sprung drei Felder weiter.", "Der erste Sprung führt zu \(a + 9), der zweite zu \(a + 12)."),
            "Tippe für jeden Sprung zweimal auf den Tisch. Beginne bei der letzten Zahl.",
            [(a + 5, "Das ist der erste Schritt nach \(a + 4). Ein Sprung hat zwei Schritte."),
             (a + 4, "Dort stehst du vor dem letzten Sprung."),
             (a + 8, "Beginne wieder bei \(a + 4). Tippe für jeden Schritt einmal. Wie viele Schritte hat ein Sprung?")], bild: .sprünge(a))
    }

    static func steine(_ n: Int) -> Self {
        Self(
            Schritt("Du nimmst von \(n) Steinen erst einen weg. Wie viele bleiben?", .zahl("Steine"), n - 1,
                    "Gehe eine Zahl zurück.", "Ein Stein weniger als \(n) sind \(n - 1)."),
            Schritt("Jetzt sind von \(n) Steinen vier sichtbar. Wie viele sind unter dem Tuch?", .zahl("Steine"), n - 4,
                    "Ein Stein mehr ist zu sehen. Unter dem Tuch ist einer weniger.",
                    "Von \(n) nehme ich vier weg. Es bleiben \(n - 4)."),
            "Drei sind schon zu sehen. Zähle weiter bis zur Gesamtzahl. Jeder Schritt zählt einen verdeckten Stein.",
            [(n, "Das sind alle Steine. Drei davon liegen vor dem Tuch."),
             (3, "Drei sind sichtbar. Suche die Steine, die du nicht siehst."),
             (n + 3, "Die drei sichtbaren Steine gehören schon zur Gesamtzahl.")], bild: .tuch(n))
    }

    static func perlen(_ z: Int, _ e: Int) -> Self {
        Self(
            Schritt("Wie viele Perlen stecken allein in \(z) vollen Säckchen?", .zahl("Perlen"), z * 10,
                    "Zähle je Säckchen zehn weiter.", "\(z) Zehner sind \(z * 10) Perlen."),
            Schritt("Ein Säckchen wird geöffnet. Wie viele einzelne Perlen liegen nun neben den übrigen Säckchen?",
                    .zahl("Perlen"), e + 10, "Zehn kommen zu den einzelnen Perlen.",
                    "Vorher lagen \(e) daneben. Jetzt sind es zehn mehr, also \(e + 10)."),
            "Zähle zuerst in Zehnerschritten. Wechsle bei den losen Perlen zu Einerschritten.",
            [(z + e, "So viele Säckchen und einzelne Perlen siehst du. In jedem Säckchen stecken zehn Perlen."),
             (z * 10, "Die vollen Säckchen sind gezählt. Was liegt noch daneben?"),
             (e * 10 + z, "Zeige auf die Zehner. Welche Ziffer gehört zu den Säckchen?")], bild: .bündel(z, e))
    }

    static func strecke(_ a: Int, _ b: Int) -> Self {
        Self(
            Schritt("Wie lang ist das Stück von 0 bis zur Startmarke \(a)?", .zahl("cm"), a,
                    "Beginne bei null. Dieses Stück ist vor dem Band.", "Vor dem Band liegen \(a) Zentimeter."),
            Schritt("Dasselbe Band beginnt nun bei 2 cm. Bei welcher Marke endet es?", .zahl("cm"), b + 2,
                    "Gehe von der neuen Startmarke die Länge des Bandes weiter.",
                    "Die Startmarke ist 2. Von dort gehe ich \(b) Zentimeter weiter bis \(b + 2)."),
            "Zeige auf den ersten und den letzten Strich des Bandes. Zähle die Lücken dazwischen.",
            [(a + b, "Das ist die Endmarke. Das Band beginnt erst bei \(a) cm. Nimm das Stück davor weg."),
             (b + 1, "So viele Striche berührt das Band. Zwischen zwei Strichen liegt nur ein Abstand."),
             (a, "Hier beginnt das Band. Wie weit ist es von dort bis zu seinem Ende?")], bild: .massstab(a, b))
    }

    static func spiegel(_ a: Int) -> Self {
        Self(
            Schritt("Links liegen \(a) Punkte. Wie viele neue Punkte kommen rechts dazu?", .zahl("Punkte"), a,
                    "Zu jedem linken Punkt gehört genau ein rechter.", "Rechts entstehen \(a) neue Spiegelpunkte."),
            Schritt("Nun kommt links ein Punkt dazu. Du spiegelst auch ihn. Wie viele Punkte siehst du insgesamt?",
                    .zahl("Punkte"), 2 * a + 3, "Ein neuer Punkt hat einen Spiegelpartner.",
                    "Links und rechts liegen jetzt je \(a + 1) Punkte. Mit dem Punkt in der Mitte sind es \(2 * a + 3)."),
            "Finde alle Paare. Welcher Punkt bleibt auf der Faltlinie allein?",
            [(2 * a, "Damit hast du die beiden Seiten. Auf der Faltlinie liegt noch ein Punkt."),
             (2 * a + 2, "Falte ein Blatt an der Achse. Bleibt der Punkt auf der Falte an seiner Stelle? Wie oft zählst du ihn?"),
             (a + 1, "Links und in der Mitte liegen so viele Punkte. Ergänze noch die rechte Seite.")], bild: .achse(a))
    }

    static func rückgeld(_ p: Int) -> Self {
        let preis = Matheatelier.Format.hundertstel("Franken").zeigen(p)
        let neu = Matheatelier.Format.hundertstel("Franken").zeigen(400 - p)
        return Self(
            Schritt("Wie viele Rappen sind \(preis) Franken?", .zahl("Rappen"), p,
                    "Jeder ganze Franken zählt hundert Rappen.", "Ich zähle ganze Franken in Hundertern und die restlichen Rappen dazu. Das gibt \(p) Rappen."),
            Schritt("Du bezahlst dasselbe Heft mit 4 Franken. Wie viel bekommst du zurück?", .hundertstel("Franken"), 400 - p,
                    "Du gibst einen Franken weniger. Wie ändert sich dein Rückgeld?",
                    "400 Rappen minus \(p) Rappen sind \(400 - p) Rappen. Du bekommst \(neu) Franken."),
            "Addiere den Preis und dein Rückgeld. Kommen genau fünf Franken heraus?",
            [(p, "Das ist der Preis des Heftes. Ergänze ihn auf fünf Franken."),
             ((500 - p) * 100, "Diese Zahl passt als Anzahl Rappen. Schreibe «Rp.» dazu oder rechne sie in Franken um."),
             (p + 500, "Das ist Preis und Bezahlung zusammen. Gesucht ist der Unterschied.")])
    }

    static func beete(_ a: Int, _ b: Int) -> Self {
        Self(
            Schritt("Wie viele Beete liegen in genau einer Spalte?", .zahl("Beete"), b,
                    "Fahre von oben nach unten durch die erste Spalte.", "Jede der \(b) Reihen trägt ein Beet zur Spalte bei."),
            Schritt("Rechts kommt eine ganze Spalte dazu. Wie viele Beete gibt es jetzt?", .zahl("Beete"), (a + 1) * b,
                    "Jede Reihe wächst um ein Beet.", "Jetzt sind es \(b) Reihen mit je \(a + 1) Beeten. Insgesamt sind das \((a + 1) * b)."),
            "Verfolge mit dem Finger jede Reihe. Zähle immer um eine volle Reihe weiter.",
            [(a + b, "Das ist die Summe aus Reihen und Beeten je Reihe. Jede Reihe enthält mehrere Beete."),
             (a, "Das ist eine Reihe. Zähle alle gleich langen Reihen."),
             (b, "So viele Reihen gibt es. Wie viele Beete sind in jeder?")])
    }

    static func stimmen(_ a: Int, _ b: Int, _ c: Int) -> Self {
        let gesamt = a + b + c
        return Self(
            Schritt("Wie viele Stimmen haben Rot und Blau zusammen?", .zahl("Stimmen"), a + b,
                    "Lege die ersten beiden Balken hintereinander.", "Rot hat \(a), Blau hat \(b). Zusammen sind das \(a + b)."),
            Schritt("Zwei weitere Personen stimmen zum ersten Mal ab. Beide wählen Gelb. Wie viele Stimmen haben alle Farben jetzt zusammen?",
                    .zahl("Stimmen"), gesamt + 2, "Alle bisherigen Stimmen bleiben. Lege zwei neue Plättchen zu Gelb.",
                    "Die bisherigen \(gesamt) Stimmen und zwei neue ergeben \(gesamt + 2)."),
            "Jede Person zählt genau einmal. Sind alle drei Farben in deiner Summe?",
            [(a + b, "Das sind Rot und Blau zusammen. Gelb gehört auch dazu."),
             (a + c, "Das sind Rot und Gelb zusammen. Prüfe noch Blau."),
             (b + c, "Das sind Blau und Gelb zusammen. Prüfe noch Rot.")])
    }

    static func ankunft(_ start: Int, _ dauer: Int) -> Self {
        let ende = start + dauer
        return Self(
            Schritt("Wie viele Minuten fehlen ab Minute 43 bis zur vollen Stunde?", .zahl("Minuten"), 17,
                    "Ergänze 43 auf 60.", "Sieben Minuten bis 50 und zehn weitere bis 60 ergeben 17 Minuten."),
            Schritt("Der Anschluss fährt zehn Minuten nach der Ankunft. Wann fährt er?", .uhrzeit, ende + 10,
                    "Starte bei deiner Ankunftszeit.", "Zehn Minuten nach \(Matheatelier.Format.uhrzeit.zeigen(ende)) Uhr ist es \(Matheatelier.Format.uhrzeit.zeigen(ende + 10)) Uhr."),
            "Die Stunde hat 60 Minuten. Rechne bis zur vollen Stunde und fahre mit der restlichen Zeit weiter.",
            [(start, "Zu dieser Zeit fährst du erst ab. Die ganze Fahrzeit kommt noch dazu."),
             (start + 17, "Das ist die nächste volle Stunde. Ein Teil der Fahrt bleibt noch übrig."),
             (start + 17 + dauer, "Ab der vollen Stunde brauchst du nur die Restzeit. Die ersten 17 Minuten sind schon vergangen.")])
    }

    static func brote(_ a: Int, _ b: Int) -> Self {
        Self(
            Schritt("Du wählst nur die erste Brotsorte. Wie viele verschiedene Aufstriche kannst du dazu nehmen?",
                    .zahl("Kombinationen"), b, "Lege für jeden Aufstrich eine Karte.", "Jeder der \(b) Aufstriche passt einmal zum ersten Brot."),
            Schritt("Ein neuer Aufstrich kommt dazu. Wie viele Kombinationen sind jetzt insgesamt möglich?",
                    .zahl("Kombinationen"), a * (b + 1), "Zu jeder Brotsorte gibt es eine Möglichkeit mehr.",
                    "Für \(a) Brotsorten stehen je \(b + 1) Aufstriche bereit. Das ergibt \(a * (b + 1)) Kombinationen."),
            "Zeichne eine Tabelle. Nimm eine Zeile je Brot und eine Spalte je Aufstrich. Jedes Feld steht für ein Paar.",
            [(a + b, "Das ist die Summe der beiden Sortenzahlen. Prüfe, wie viele Paare jede Brotsorte bildet."),
             (b, "Das reicht für eine Brotsorte. Auch die anderen lassen sich mit jedem Aufstrich verbinden."),
             (a, "So viele Brotsorten gibt es. Zu jeder kannst du mehr als einen Aufstrich wählen.")])
    }

    static func ton(_ p: Int) -> Self {
        let fehlt = 2000 - 3 * p
        let pakete = (fehlt + p - 1) / p
        let nachschub = pakete == 1 ? "Ein weiteres Paket reicht." : "Du brauchst \(pakete) weitere Pakete."
        return Self(
            Schritt("Wie viele Gramm wiegen die drei vorhandenen Pakete?", .zahl("g"), 3 * p,
                    "Nimm das Gewicht eines Pakets dreimal.", "Dreimal \(p) Gramm ergeben \(3 * p) Gramm."),
            Schritt("Du erhältst nur ganze Pakete zu \(p) Gramm. Wie viele brauchst du zusätzlich mindestens?", .zahl("Pakete"), pakete,
                    "Lege ganze Pakete dazu, bis du mindestens zwei Kilogramm hast.",
                    "\(nachschub) Damit hast du \((pakete + 3) * p) Gramm. Mit einem Paket weniger wären es nur \((pakete + 2) * p) Gramm."),
            "Wie viel fehlt von den drei Paketen bis zu 2 000 Gramm?",
            [(3 * p, "So viel wiegt der Ton, der schon bereitliegt. Gesucht ist, was noch fehlt."),
             (2000 - p, "Das wäre die fehlende Menge nach einem Paket. Drei Pakete sind schon da."),
             (2000, "Das ist die Zielmenge in Gramm. Zeichne einen Balken für 2 kg, markiere die drei Pakete und suche die Lücke.")])
    }

    static func zaun(_ a: Int, _ b: Int) -> Self {
        Self(
            Schritt("Wie lang sind eine lange und eine kurze Seite zusammen?", .zahl("m"), a + b,
                    "Gehe vom Start bis zur gegenüberliegenden Ecke.", "Eine Länge und eine Breite ergeben \(a + b) Meter."),
            Schritt("Der Garten wird einen Meter länger. Die Breite bleibt gleich. Wie lang ist der neue Zaun?", .zahl("m"), 2 * (a + b + 1),
                    "Welche beiden Seiten werden länger?", "Die beiden langen Seiten wachsen um je einen Meter. Der Zaun misst nun \(2 * (a + b + 1)) Meter."),
            "Gehe einmal am äusseren Rand entlang, bis du wieder am Start bist. Zähle vier Seiten.",
            [(a * b, "Die Zahl passt zur Fläche in Quadratmetern. Fahre mit dem Finger am Zaun entlang. Zähle die Randstücke statt der Kästchen."),
             (a + b, "Damit erreichst du die gegenüberliegende Ecke. Zwei Seiten fehlen bis zum Start."),
             (2 * a, "Das sind die beiden langen Seiten. Auch die beiden kurzen Seiten brauchen Zaun.")])
    }

    static func band(_ cm: Int, _ mehr: Int) -> Self {
        Self(
            Schritt("Wie viele Zentimeter misst das erste Band?", .zahl("cm"), cm,
                    "Ein Meter hat hundert Zentimeter.", "Ein Meter und \(cm - 100) Zentimeter ergeben \(cm) Zentimeter."),
            Schritt("Wie viele Millimeter messen beide Bänder zusammen?", .zahl("mm"), 10 * (cm + mehr),
                    "Jeder Zentimeter besteht aus zehn Millimetern.", "\(cm + mehr) Zentimeter mal zehn ergeben \(10 * (cm + mehr)) Millimeter."),
            "Bringe beide Längen auf Zentimeter. Wie viele ganze Meter stecken in der Summe?",
            [(100 * (cm + mehr), "Diese Zahl passt zu den Zentimetern. Je 100 Zentimeter ergeben einen Meter. Wie viele ganze Meter kannst du bündeln?"),
             (cm + 100 * mehr, "Die zweite Länge ist in Zentimetern angegeben. Teile sie vor dem Addieren durch hundert."),
             (cm, "Das ist die Länge des ersten Bandes. Das zweite kommt noch dazu.")])
    }

    static func kisten(_ m: Int) -> Self {
        Self(
            Schritt("Wie viele Äpfel stecken insgesamt in den drei Kisten?", .zahl("Äpfel"), 3 * m,
                    "Zähle den Inhalt aller drei Kisten zusammen.", "\(m - 3) plus \(m + 2) plus \(m + 1) ergibt \(3 * m)."),
            Schritt("Sechs weitere Äpfel kommen dazu. Alle verteilen sich gleich auf die drei Kisten. Wie viele liegen jetzt in jeder?", .zahl("Äpfel"), m + 2,
                    "Teile zuerst die sechs neuen Äpfel auf drei Kisten auf.", "Jede Kiste erhält zwei weitere Äpfel. In jeder liegen nun \(m + 2)."),
            "Lege von den vollen Kisten so lange in die erste um, bis in allen gleich viele liegen.",
            [(3 * m, "Das sind alle Äpfel zusammen. Verteile sie auf drei gleich grosse Gruppen."),
             (m + 2, "So viele liegen anfangs in der vollsten Kiste. Von dort kannst du Äpfel abgeben."),
             (m - 3, "So viele sind anfangs in der ersten Kiste. Sie bekommt noch Äpfel dazu.")])
    }

    static func karte(_ a: Int, _ faktor: Int) -> Self {
        let meter = a * faktor / 100
        return Self(
            Schritt("Wie viele Meter in Wirklichkeit zeigt ein Zentimeter auf der Karte?", .zahl("m"), faktor / 100,
                    "Je hundert Zentimeter sind ein Meter.", "\(faktor) Zentimeter entsprechen \(faktor / 100) Metern."),
            Schritt("Ein zweiter Weg ist auf derselben Karte einen Zentimeter länger. Wie lang ist er in Wirklichkeit?", .zahl("m"), meter + faktor / 100,
                    "Ein weiterer Zentimeter auf der Karte steht wieder für die gleiche Strecke.",
                    "\(a + 1) mal \(faktor / 100) Meter ergeben \(meter + faktor / 100) Meter."),
            "Zeichne für jeden Kartenzentimeter einen Strich. Wie viele Meter in Wirklichkeit gehören zu jedem Strich?",
            [(a * faktor, "Das ist die wirkliche Strecke in Zentimetern. Gefragt sind Meter."),
             (faktor / 100, "So viele Meter zeigt ein Zentimeter auf der Karte. Wie viele Zentimeter misst der Weg?"),
             (a * faktor / 1000, "Von Zentimetern zu Metern geht es in Hundertergruppen. Prüfe die Anzahl Nullen.")])
    }

    static func mitte(_ m: Int, _ hoch: Int) -> Self {
        let werte = [m - 3, m - 1, m, m + 1, hoch]
        // Ein Fünftel ist genau zwanzig Hundertstel.
        let durchschnitt = werte.reduce(0, +) * 20
        return Self(
            Schritt("Welcher der fünf Werte ist der kleinste?", .zahl("Zahl"), m - 3,
                    "Beginne die geordnete Reihe ganz links.", "\(m - 3) ist kleiner als jeder andere Wert der Liste."),
            Schritt("Nur der grösste Wert verdoppelt sich auf \(hoch * 2). Welcher Wert liegt jetzt in der Mitte der geordneten Liste?",
                    .zahl("Zahl"), m, "Bleibt der grösste Wert an derselben Stelle?",
                    "Geordnet sind es \(m - 3), \(m - 1), \(m), \(m + 1), \(hoch * 2). Der Median bleibt \(m)."),
            "Ordne die Werte von klein nach gross. Bei fünf Werten gibt es zwei links und zwei rechts vom Median.",
            [(m - 3, "Diese Zahl steht im Text an dritter Stelle. Wo steht sie, wenn du die Werte der Grösse nach ordnest?"),
             (hoch, "Das ist der grösste Wert. Welcher steht nach dem Sortieren an dritter Stelle?"),
             (m - 1, "In der geordneten Reihe steht dieser Wert an zweiter Stelle. Gehe einen Platz weiter.")],
            mittelwertInHundertsteln: durchschnitt)
    }

    static func kugeln(_ g: Int) -> Self {
        let anteil = g == 1 ? "Eine Kugel von zwanzig ist gestreift." : "\(g) von zwanzig Kugeln sind gestreift."
        return Self(
            Schritt("Wie viele Kugeln sind insgesamt im Beutel?", .zahl("Kugeln"), 10,
                    "Zähle beide Muster zusammen.", "\(g) plus \(10 - g) sind zehn Kugeln."),
            Schritt("Zu den zehn Kugeln kommen zehn gepunktete. Wie gross ist die Chance auf eine gestreifte Kugel jetzt in Prozent?",
                    .zahl("Prozent"), 5 * g, "Wie oft passen zwanzig Kugeln in hundert?",
                    "\(anteil) Auf hundert hochgerechnet sind das \(5 * g) Prozent."),
            "Stelle dir zehn gleiche Beutel vor. Wie viele gestreifte Kugeln sind dann unter hundert Kugeln?",
            [(g, "Die Zahl sagt, wie viele von zehn Kugeln gestreift sind. Für Prozent brauchst du hundert Kugeln. Wie viele gleiche Zehnergruppen sind das?"),
             ((10 - g) * 10, "Das ist die Chance für eine gepunktete Kugel. Welcher Anteil bleibt für gestreifte?"),
             (100, "Hundert Prozent würde bedeuten, dass alle Kugeln gestreift sind. Prüfe beide Muster.")])
    }
}
