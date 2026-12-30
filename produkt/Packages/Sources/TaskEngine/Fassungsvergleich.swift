import Foundation

/// Die Wortpositionen beziehen sich auf die beiden aktuellen Texte. Kein
/// Archiv, kein semantisches Urteil und keine automatische Textänderung.
public struct Fassungsvergleich: Equatable, Sendable {
    public enum Art: String, CaseIterable, Sendable {
        case ergänzt = "Etwas ergänzt"
        case entfernt = "Etwas weggelassen"
        case ausgetauscht = "Wörter ausgetauscht"
        case grossKlein = "Gross und klein"
        case satzzeichen = "Satzzeichen"
        case verneinung = "Mögliche Verneinung"
        case zahl = "Zahlen und Zeichen"

        public var frage: String {
            switch self {
            case .ergänzt: "Was erfährt man erst jetzt? Lies den Satz einmal mit und einmal ohne den neuen Teil."
            case .entfernt: "Versteht jemand den Satz auch ohne diesen Teil? Welche Angabe braucht die Person?"
            case .ausgetauscht: "Welche Formulierung sagt genauer, was du meinst? Lies auch den Satz davor."
            case .grossKlein: "Steht das Wort am Satzanfang? Ist es ein Nomen? Prüfe die Schreibweise in deiner Sprache."
            case .satzzeichen: "Ist es eine Frage, eine Aussage oder ein Ausruf? Wo machst du beim Lesen eine Pause?"
            case .verneinung: "Eine Verneinung kann den Sinn umdrehen. Was gilt im ersten Text? Was gilt jetzt?"
            case .zahl: "Was zählt oder misst du hier? Prüfe die Zahl, das Zeichen und die Einheit am Auftrag."
            }
        }

        /// Nur ein festes Beispiel zur beobachteten Textänderung.
        public var beispiel: String {
            switch self {
            case .ergänzt: "«Ein Boot» wird zu «ein rotes Boot». Nun kenne ich auch die Farbe."
            case .entfernt: "Aus «zwei grüne Stifte» wird «zwei Stifte». Die Farbe fehlt. Brauche ich sie für die Aufgabe?"
            case .ausgetauscht: "«Das Kind geht» und «das Kind schleicht» zeigen unterschiedliche Arten, sich zu bewegen."
            case .grossKlein: "In «Wir lesen» ist «lesen» ein Verb. In «Das Lesen macht Spass» wird es wie ein Nomen gebraucht."
            case .satzzeichen: "«Du kommst.» ist eine Aussage. «Du kommst?» fragt nach. Sprich beides laut."
            case .verneinung: "«Alle sind da» und «Nicht alle sind da» sagen Verschiedenes. Im zweiten Satz fehlt mindestens eine Person."
            case .zahl: "«Drei Schachteln» nennt die Anzahl der Schachteln. «Drei Stifte pro Schachtel» nennt den Inhalt einer Schachtel."
            }
        }
    }

    public struct Stelle: Equatable, Sendable {
        /// Die Positionen beginnen bei eins. Eine leere Seite markiert eine Lücke.
        public let altAb, neuAb: Int
        public let vorher, nachher: [String]
        public let art: Art
        public var altOrt: String { Self.ort(altAb, vorher.count) }
        public var neuOrt: String { Self.ort(neuAb, nachher.count) }
        public var hörtext: String {
            art.rawValue + ". Vorher. " + altOrt + ". Jetzt. " + neuOrt + ". " + art.frage
        }
        private static func ort(_ ab: Int, _ anzahl: Int) -> String {
            if anzahl == 0 { return ab == 1 ? "Lücke am Anfang" : "Lücke nach Wort \(ab - 1)" }
            if anzahl == 1 { return "Wort \(ab)" }
            return "Wörter \(ab) bis \(ab + anzahl - 1)"
        }
    }

    public let stellen: [Stelle]
    public let alteZahl, neueZahl: Int

    private static func merkmal(_ a: [String], _ b: [String], zwischenZahlen: Bool = false) -> Art {
        // Nur mögliche Signalwörter. «plus» und «personne» allein sind zu
        // mehrdeutig. Bei «don't» und «do not» bleibt das Signal dasselbe.
        let nein: Set<String> = [
            "nein", "nie", "niemals", "nicht", "kein", "keine", "keines", "keiner", "keinen",
            "keinem", "weder", "niemand", "nichts", "not", "never", "no", "nobody", "nothing",
            "pas", "jamais", "non", "rien", "aucun", "aucune"
        ]
        let kurz: Set<String> = [
            "can't", "cannot", "couldn't", "didn't", "doesn't", "don't", "hadn't", "hasn't",
            "haven't", "isn't", "aren't", "wasn't", "weren't", "mightn't", "mustn't", "needn't",
            "shan't", "shouldn't", "won't", "wouldn't", "oughtn't", "ain't"
        ]
        func signale(_ wörter: [String]) -> [String] {
            var fund = [String]()
            for wort in wörter {
                let text = wort.lowercased().replacingOccurrences(of: "’", with: "'")
                    .replacingOccurrences(of: "ʼ", with: "'")
                for teil in text.split(whereSeparator: { !$0.isLetter && !$0.isNumber && $0 != "'" }) {
                    let form = String(teil).trimmingCharacters(in: CharacterSet(charactersIn: "'"))
                    if kurz.contains(form) {
                        fund.append("not")
                    } else {
                        // Auch nach einem französischen Apostroph, etwa «j'ai».
                        fund += form.split(separator: "'").map(String.init).filter(nein.contains)
                    }
                }
            }
            return fund
        }
        if signale(a) != signale(b) { return .verneinung }
        func zahlen(_ wörter: [String]) -> [String] {
            // Nur Satzschluss am Rand abtrennen. Im Wort können Punkt,
            // Komma und Doppelpunkt zum Wert oder zur Rechenaufgabe gehören.
            let rand = CharacterSet(charactersIn: ".!?,;«»„“”()")
            return wörter.compactMap { wort in
                let kern = wort.trimmingCharacters(in: rand)
                guard kern.contains(where: { $0.isNumber || "+−=×÷%±≠≤≥≈".contains($0) })
                    || ["-", "/", "<", ">"].contains(kern)
                    || (zwischenZahlen && [":", "·", "∙", "⋅", "*", "x", "X", "–"].contains(kern))
                    else { return nil }
                return kern
            }
        }
        if zahlen(a) != zahlen(b) { return .zahl }
        if a.isEmpty { return .ergänzt }
        if b.isEmpty { return .entfernt }
        if a.map({ $0.lowercased() }) == b.map({ $0.lowercased() }) { return .grossKlein }
        func kern(_ wörter: [String]) -> [String] {
            wörter.map { String($0.filter { !$0.isPunctuation }) }.filter { !$0.isEmpty }
        }
        if kern(a) == kern(b), (a + b).allSatisfy({ !$0.contains(where: { $0.isSymbol }) }) {
            return .satzzeichen
        }
        return .ausgetauscht
    }

    init?(_ vorher: String, _ nachher: String) {
        guard vorher.utf8.count <= 2400, nachher.utf8.count <= 2400,
              vorher.count <= 600, nachher.count <= 600 else { return nil }
        let a = vorher.split(whereSeparator: \.isWhitespace).map(String.init)
        let b = nachher.split(whereSeparator: \.isWhitespace).map(String.init)
        guard !a.isEmpty, !b.isEmpty else { return nil }
        alteZahl = a.count
        neueZahl = b.count

        // Anker sind möglichst viele unveränderte Wörter in gleicher Folge.
        // Höchstens 300 Wörter pro Feld. Bei Gleichstand zuerst im alten
        // Text weitersuchen, damit gleiche Eingaben dieselben Stellen zeigen.
        let spalten = b.count + 1
        var gleich = [Int](repeating: 0, count: (a.count + 1) * spalten)
        for i in a.indices.reversed() {
            for j in b.indices.reversed() {
                let p = i * spalten + j
                gleich[p] = a[i] == b[j] ? 1 + gleich[p + spalten + 1] : max(gleich[p + spalten], gleich[p + 1])
            }
        }
        var liste = [Stelle]()
        var i = 0, j = 0
        while i < a.count || j < b.count {
            if i < a.count, j < b.count, a[i] == b[j] { i += 1; j += 1; continue }
            let links = i, rechts = j
            while i < a.count || j < b.count {
                if i == a.count { j = b.count; break }
                if j == b.count { i = a.count; break }
                if a[i] == b[j] { break }
                let p = i * spalten + j
                if gleich[p + spalten] >= gleich[p + 1] { i += 1 } else { j += 1 }
            }
            let alt = Array(a[links..<i]), neu = Array(b[rechts..<j])
            let zwischenZahlen = links > 0 && i < a.count
                && a[links - 1].contains(where: { $0.isNumber }) && a[i].contains(where: { $0.isNumber })
            liste.append(Stelle(altAb: links + 1, neuAb: rechts + 1, vorher: alt, nachher: neu, art: Self.merkmal(alt, neu, zwischenZahlen: zwischenZahlen)))
        }
        stellen = liste
    }
}

/// Die Probe arbeitet nur mit festen Texten. Aus dem eigenen Blatt kommt
/// ausschliesslich die Art der Änderung und die Klassenstufe für den Einstieg.
public struct Änderungsprobe: Equatable, Sendable {
    public enum Stand: Equatable, Sendable {
        case bereit, nochmals, gefunden, gezeigt
    }

    struct Paar: Equatable, Sendable {
        let vorher, nachher, frage, antwort, anders, tipp, bild, grund, weiter: String
        let lesehilfe: String?
    }

    public let art: Fassungsvergleich.Art
    public let jung: Bool
    private let paar: Paar
    private let passend: Int
    public let auswahl: [String]
    public private(set) var stand = Stand.bereit
    public private(set) var hilfen = 0

    public init(art: Fassungsvergleich.Art, klasse: Int) {
        self.init(art: art, jung: klasse <= 2, zuerst: Bool.random())
    }

    init(art: Fassungsvergleich.Art, jung: Bool, zuerst: Bool) {
        self.art = art
        self.jung = jung
        let p = Self.beispiel(art, jung)
        paar = p
        passend = zuerst ? 0 : 1
        auswahl = zuerst ? [p.antwort, p.anders] : [p.anders, p.antwort]
    }

    public var vorher: String { paar.vorher }
    public var nachher: String { paar.nachher }
    public var frage: String { paar.frage }
    public var lesehilfe: String? { paar.lesehilfe }
    public var fertig: Bool { stand == .gefunden || stand == .gezeigt }
    public var tipp: String? { hilfen > 0 ? paar.tipp : nil }
    public var bild: String? { hilfen > 1 ? paar.bild : nil }
    public var vergleich: String? { fertig ? paar.antwort + " – " + paar.grund : nil }
    public var weiter: String? { fertig ? paar.weiter : nil }

    public var meldung: String? {
        switch stand {
        case .bereit: nil
        case .nochmals: "Das passt hier noch nicht. Vergleiche die beiden Zeilen noch einmal."
        case .gefunden: "Deine Wahl passt zum Beispiel."
        case .gezeigt: "Hier siehst du eine passende Antwort."
        }
    }

    public var hörtext: String {
        var teile = ["Vorher. " + vorher, "Jetzt. " + nachher]
        if let lesehilfe { teile.append(lesehilfe) }
        teile.append(frage)
        if !fertig { teile.append("Erste Antwort. " + auswahl[0] + " Zweite Antwort. " + auswahl[1]) }
        for s in [meldung, tipp, bild, vergleich, weiter].compactMap({ $0 }) { teile.append(s) }
        return teile.joined(separator: " ")
    }

    public mutating func helfen() {
        guard !fertig, hilfen < 2 else { return }
        hilfen += 1
    }

    public mutating func wählen(_ index: Int) {
        guard !fertig, auswahl.indices.contains(index) else { return }
        stand = index == passend ? .gefunden : .nochmals
    }

    public mutating func zeigen() {
        if !fertig { stand = .gezeigt }
    }

    /// Nach dem Vergleich ist ein neuer Versuch mit einem zweiten Paar möglich.
    public func anderesBeispiel() -> Self? {
        guard fertig else { return nil }
        return Self(art: art, jung: !jung, zuerst: Bool.random())
    }

    static func beispiel(_ art: Fassungsvergleich.Art, _ jung: Bool) -> Paar {
        switch (art, jung) {
        case (.ergänzt, true):
            Paar(vorher: "Die Ente trägt eine Mütze.",
                 nachher: "Die Ente trägt eine rote Mütze.",
                 frage: "Was erfährst du erst jetzt über die Mütze?",
                 antwort: "Welche Farbe sie hat.",
                 anders: "Wie gross sie ist.",
                 tipp: "Welches Wort ist neu? Was sagt es über die Mütze?",
                 bild: "Stell dir eine grosse und eine kleine Mütze vor. Können beide zum neuen Satz passen?",
                 grund: "Das Wort «rote» nennt die Farbe. Eine kleine und eine grosse Mütze können beide rot sein.",
                 weiter: "Was zeigt dein neues Wort genauer?",
                 lesehilfe: nil)
        case (.ergänzt, false):
            Paar(vorher: "Wir treffen uns vor dem Museum.",
                 nachher: "Wir treffen uns am Samstag vor dem Museum.",
                 frage: "Welche Frage beantwortet nur die zweite Nachricht?",
                 antwort: "An welchem Tag treffen wir uns?",
                 anders: "An welchem Ort treffen wir uns?",
                 tipp: "Welche Angabe kanntest du schon vorher?",
                 bild: "Stell dir einen Stadtplan und einen Kalender vor. Wo würdest du die neue Angabe eintragen?",
                 grund: "Der Ort steht schon in der ersten Nachricht. Erst «am Samstag» nennt den Tag.",
                 weiter: "Welche Frage beantwortet dein neuer Teil?",
                 lesehilfe: nil)
        case (.entfernt, true):
            Paar(vorher: "Der kleine Frosch hüpft.",
                 nachher: "Der Frosch hüpft.",
                 frage: "Was steht im zweiten Satz nicht mehr über den Frosch?",
                 antwort: "Wie gross der Frosch ist.",
                 anders: "Was der Frosch tut.",
                 tipp: "Welches Wort fehlt jetzt?",
                 bild: "Lass erst einen winzigen und dann einen riesigen Frosch hüpfen. Zu welchem Satz passen beide?",
                 grund: "Das Wort «kleine» fehlt. Dass der Frosch hüpft, steht noch da.",
                 weiter: "Was zeigt dein Text noch, wenn du das Wort weglässt?",
                 lesehilfe: nil)
        case (.entfernt, false):
            Paar(vorher: "Lege drei Bohnen in jeden Becher.",
                 nachher: "Lege Bohnen in jeden Becher.",
                 frage: "Welche Frage kannst du nur mit dem ersten Auftrag beantworten?",
                 antwort: "Wie viele Bohnen gehören in jeden Becher?",
                 anders: "Wie viele Becher stehen bereit?",
                 tipp: "Worauf bezieht sich das weggelassene Wort?",
                 bild: "Zeichne zwei Becher. Trage für jeden Auftrag Punkte als Bohnen ein. Wo kannst du die Menge frei wählen?",
                 grund: "Das Wort «drei» gibt die Menge pro Becher an. Wie viele Becher bereitstehen, sagen beide Aufträge nicht.",
                 weiter: "Welche Angabe braucht jemand, um deinen Weg genau nachzumachen?",
                 lesehilfe: nil)
        case (.ausgetauscht, true):
            Paar(vorher: "Der Ball liegt auf dem Tisch.",
                 nachher: "Der Ball liegt unter dem Tisch.",
                 frage: "Wo suchst du den Ball jetzt?",
                 antwort: "Unten bei den Tischbeinen.",
                 anders: "Oben auf der Tischplatte.",
                 tipp: "Welches kleine Wort verrät den Ort?",
                 bild: "Deine flache Hand ist der Tisch. Zeige mit der anderen Faust, wo der Ball zuerst und wo er jetzt liegt.",
                 grund: "Aus «auf» wird «unter». Der Ball liegt jetzt unter der Tischplatte.",
                 weiter: "Was würdest du für dein neues Wort anders zeigen?",
                 lesehilfe: nil)
        case (.ausgetauscht, false):
            Paar(vorher: "Wir laufen vor dem Essen zum See.",
                 nachher: "Wir laufen nach dem Essen zum See.",
                 frage: "Womit beginnst du nach dem neuen Plan?",
                 antwort: "Ich esse zuerst.",
                 anders: "Ich laufe zuerst zum See.",
                 tipp: "Vergleiche die beiden Wörter direkt vor «dem Essen».",
                 bild: "Eine Hand spielt das Essen vor, die andere das Laufen. Zeige die Reihenfolge für beide Pläne.",
                 grund: "«Nach dem Essen» bedeutet, dass wir zuerst essen und dann zum See laufen.",
                 weiter: "Was ändert sich an deiner Aussage, wenn du das alte Wort wieder einsetzt?",
                 lesehilfe: nil)
        case (.grossKlein, true):
            Paar(vorher: "Meine maus schläft.",
                 nachher: "Meine Maus schläft.",
                 frage: "Warum braucht «Maus» hier ein grosses M?",
                 antwort: "«Maus» ist ein Nomen. Es nennt hier ein Tier.",
                 anders: "Das Wort steht am Satzanfang.",
                 tipp: "Welches Wort steht ganz vorne?",
                 bild: "Stell dir vor, du zeigst auf ein Tier. Ergänze «Das ist die …» mit dem geänderten Wort.",
                 grund: "«Maus» ist ein Nomen. Es nennt ein Tier. Am Satzanfang steht «Meine».",
                 weiter: "Welches Wort in deinem Satz nennt ein Tier, einen Menschen oder ein Ding?",
                 lesehilfe: "Im ersten Satz beginnt «maus» mit einem kleinen m, im zweiten mit einem grossen M.")
        case (.grossKlein, false):
            Paar(vorher: "Beim schwimmen trage ich eine Brille.",
                 nachher: "Beim Schwimmen trage ich eine Brille.",
                 frage: "Wo wird eine Tätigkeit ebenfalls wie ein Nomen gebraucht?",
                 antwort: "Beim Tauchen halte ich die Luft an.",
                 anders: "Wir tauchen im See.",
                 tipp: "«Beim» ist die Kurzform von «bei dem». Was steht direkt danach?",
                 bild: "Schreibe «bei dem» und «wir» auf zwei Zettel. Lege abwechselnd einen vor «tauchen». Wo bezeichnest du die Tätigkeit selbst?",
                 grund: "«Beim Tauchen» nennt wie «beim Schwimmen» die Tätigkeit. In «Wir tauchen» ist «tauchen» das Verb.",
                 weiter: "Welches Wort vor der geänderten Stelle hilft dir bei der Gross- und Kleinschreibung?",
                 lesehilfe: "Zuerst steht ein kleines s am Anfang von «schwimmen», jetzt ein grosses S.")
        case (.satzzeichen, true):
            Paar(vorher: "Das Eis ist weg?",
                 nachher: "Das Eis ist weg.",
                 frage: "In welchem Satz fragt jemand, ob das Eis weg ist?",
                 antwort: "Im ersten Satz.",
                 anders: "Im zweiten Satz.",
                 tipp: "Schau ganz ans Ende jedes Satzes.",
                 bild: "Zeichne beide Schlusszeichen in die Luft. Bei welchem Zeichen wartest du auf eine Antwort?",
                 grund: "Das Fragezeichen macht den ersten Satz zur Frage. Der zweite Satz teilt etwas mit.",
                 weiter: "Möchtest du mit deinem Satz etwas fragen oder etwas erzählen?",
                 lesehilfe: "Am Ende des ersten Satzes steht ein Fragezeichen, am Ende des zweiten ein Punkt.")
        case (.satzzeichen, false):
            Paar(vorher: "Heute nicht, morgen!",
                 nachher: "Heute, nicht morgen!",
                 frage: "Auf den Zetteln geht es um eine Fahrt. Wann fahren wir laut dem zweiten Zettel?",
                 antwort: "Heute.",
                 anders: "Morgen.",
                 tipp: "Auf welcher Seite des Kommas steht «nicht»?",
                 bild: "Falte jeden Zettel gedanklich beim Komma. Welche Zeitangabe steht auf derselben Hälfte wie «nicht»?",
                 grund: "Auf dem zweiten Zettel gehört «nicht» zu «morgen». Die Fahrt soll heute stattfinden.",
                 weiter: "Welche Wörter gehören in deinem Satz zusammen? Wo trennst du sie?",
                 lesehilfe: "Zuerst steht das Komma nach «nicht», jetzt nach «Heute».")
        case (.verneinung, true):
            Paar(vorher: "Die Kiste ist leer.",
                 nachher: "Die Kiste ist nicht leer.",
                 frage: "Was passt jetzt zur Kiste?",
                 antwort: "Etwas ist darin.",
                 anders: "Sie ist ganz leer.",
                 tipp: "Was macht das neue Wort mit «leer»?",
                 bild: "Stell dir zwei Kisten vor. In einer liegt ein Stein, in der anderen ist nichts. Zeige für jeden Satz die passende Kiste.",
                 grund: "«Nicht leer» heisst, dass etwas in der Kiste ist. Was es ist, bleibt offen.",
                 weiter: "Was bedeutet dein Satz mit und ohne das Wort zum Verneinen?",
                 lesehilfe: nil)
        case (.verneinung, false):
            Paar(vorher: "Im Spiel tragen alle Figuren Hüte.",
                 nachher: "Im Spiel tragen nicht alle Figuren Hüte.",
                 frage: "Was weisst du nach dem zweiten Satz sicher?",
                 antwort: "Mindestens eine Figur trägt keinen Hut.",
                 anders: "Keine Figur trägt einen Hut.",
                 tipp: "Gibt es einen Unterschied zwischen «nicht alle» und «keine»?",
                 bild: "Zeichne drei Figuren. Probiere verschiedene Anzahlen von Hüten aus. Welche Bilder passen zum zweiten Satz?",
                 grund: "Schon eine Figur ohne Hut genügt für «nicht alle». Die anderen Figuren können Hüte tragen.",
                 weiter: "Für wen oder was gilt die Verneinung in deinem Text genau?",
                 lesehilfe: nil)
        case (.zahl, true):
            Paar(vorher: "Im Nest sind 3 Eier.",
                 nachher: "Im Nest sind 5 Eier.",
                 frage: "Wie viele Eier sind im zweiten Satz mehr im Nest als im ersten?",
                 antwort: "2 Eier.",
                 anders: "5 Eier.",
                 tipp: "Gesucht ist der Unterschied zwischen den beiden Anzahlen.",
                 bild: "Zeichne die Eier in zwei Reihen. Verbinde jedes Ei oben mit einem Ei unten. Welche bleiben allein?",
                 grund: "Von 3 bis 5 fehlen 2 Eier. Im zweiten Satz sind es insgesamt 5 Eier.",
                 weiter: "Was zählt die Zahl in deinem Text?",
                 lesehilfe: nil)
        case (.zahl, false):
            Paar(vorher: "Das Band ist 1,5 m lang.",
                 nachher: "Das Band ist 1,05 m lang.",
                 frage: "Welche der beiden Längen ist kürzer?",
                 antwort: "1,05 m.",
                 anders: "1,5 m.",
                 tipp: "An welcher Stelle nach dem Komma steht jeweils die 5?",
                 bild: "Zeichne zwei gleich lange Meterstreifen. Teile den einen in Zehntel und den anderen in Hundertstel. Markiere jeweils fünf Teile.",
                 grund: "1,05 m sind 1 m und 5 cm. 1,5 m sind 1 m und 50 cm. 5 cm sind kürzer als 50 cm.",
                 weiter: "Welche Stelle oder welches Zeichen verändert den Wert in deiner Rechnung?",
                 lesehilfe: "Lies die Stellen nach dem Komma einzeln. Zuerst hörst du fünf, jetzt null fünf.")
        }
    }
}
