import Foundation

/// Lesefassungen für feste Lerntexte. Die sichtbare Schreibweise, die
/// Antwortprüfung und das gespeicherte Heft bleiben unverändert.
public enum Lernansage {
    /// Auch während der Stimmensuche sind die Bilder und Pfeile bedienbar.
    public static func lernreise(stufe: Int, geprüft: Bool, mitStimme: Bool) -> String {
        if geprüft && mitStimme {
            if stufe <= 2 {
                return "Hast du eine Frage? Tippe auf die Lupe. Mit dem Kopfhörer hörst du die Fächer. Du kannst auch Bilder entdecken oder mit drei Karten spielen. Beim runden Pfeil findest du «Heute wiederholen». Mit dem Lautsprecher hörst du die Vorschläge."
            }
            return "Stelle eine Frage, übe für die Schule oder entdecke ein Fach. Du kannst bei den Spielkarten jederzeit pausieren. Beim runden Pfeil kannst du deine Wiederholungen anhören und auswählen."
        }
        let hinweis = geprüft ? "Keine deutsche Stimme verfügbar. " : ""
        if stufe <= 2 {
            return hinweis + "Eine Frage? Tippe auf die Lupe. Beim Kopfhörer blätterst du mit den Pfeilen durch die Fächer. Entdecke Bilder oder spiele mit drei Karten. Beim runden Pfeil findest du «Heute wiederholen»."
        }
        return hinweis + "Stelle eine Frage oder übe für die Schule. Beim Kopfhörer blätterst du mit den Pfeilen durch Fächer und Themen. Du kannst die Karten pausieren. Beim runden Pfeil wählst du, was du wiederholst."
    }

    private static func ersetze(_ s: String, _ muster: String, _ ziel: String) -> String {
        s.replacingOccurrences(of: muster, with: ziel, options: .regularExpression)
    }

    /// Abkürzungen nur in Sachtexten und auf Reisen auflösen. Keine
    /// Lautschrift erfinden und keine fremdsprachigen Aufgaben umschreiben.
    public static func schweiz(_ text: String) -> String {
        var s = text
        if s.contains("St.") {
            s = ersetze(s, #"\bSt\.\h+(Gallen|Galler|Moritz|Niklaus|Urban|Margrethen|Stephan)\b"#, "Sankt $1")
        }
        if s.contains("HB") { s = ersetze(s, #"\bHB\b"#, "Hauptbahnhof") }
        if s.contains("Bhf.") { s = ersetze(s, #"\bBhf\.(?=\s|$)"#, "Bahnhof") }
        if s.contains("SBB") { s = ersetze(s, #"\bSBB\b"#, "S B B") }
        if s.contains("ÖV") || s.contains("öV") { s = ersetze(s, #"\b[Öö]V\b"#, "Ö V") }
        if s.contains("z.") { s = ersetze(s, #"\bz\.\h*B\."#, "zum Beispiel") }
        if s.contains("Nr.") { s = ersetze(s, #"\bNr\.(?=\h*\d)"#, "Nummer ") }
        return s.replacingOccurrences(of: "Nummer  ", with: "Nummer ")
    }

    /// Ohne «Uhr» ist ein Doppelpunkt nur im Fahrplan automatisch eine Zeit.
    public static func fahrplan(_ text: String) -> String {
        let s = ersetze(schweiz(text), #"\b([01]?\d|2[0-3]):([0-5]\d)(?:\h+Uhr)?\b"#, "$1 Uhr $2")
        return uhrzeit(s)
    }

    private static func uhrzeit(_ text: String) -> String {
        let s = ersetze(text, #"\b0(\d) Uhr\b"#, "$1 Uhr")
        let rund = ersetze(s, #"\bUhr 00\b"#, "Uhr")
        return ersetze(rund, #"\bUhr 0(\d)\b"#, "Uhr $1")
    }

    public static func rechnung(_ text: String) -> String {
        dezimalstellen(kartenfassung(text))
    }

    /// Der Zahlentext bleibt bis zum Vorlesen von der ausdrücklich
    /// gesprochenen Interpunktion in den Sprachübungen unterscheidbar.
    static func dezimalstellen(_ text: String) -> String {
        var s = text
        if s.range(of: #"\d[.,]\d"#, options: .regularExpression) != nil {
            let länge = #"(?:Quadrat|Kubik)?(?:[Mm]illi|[Zz]enti|[Dd]ezi|[Kk]ilo)?[Mm]eter"#
            let einheit = #"(?=\h+(?:"# + länge + #"|Kilogramm|Gramm|Milligramm|(?:Milli|Zenti|Dezi)liter|Liter|Minuten|Stunden|Sekunden|Grad Celsius|Prozent)\b)"#
            for stellen in 1...6 {
                let ziffern = String(repeating: #"(\d)"#, count: stellen)
                let gesprochen = (2...(stellen + 1)).map { "$\($0)" }.joined(separator: " ")
                s = ersetze(s, #"(?<![\w.,])(\d+)[.,]"# + ziffern + einheit, "$1 Komma " + gesprochen)
            }
        }
        return s
    }

    static func kartenfassung(_ text: String) -> String {
        var s = schweiz(text)
        if s.contains("'") || s.contains("’") {
            s = ersetze(s, #"(?<=\d)['’](?=\d{3}(?:\D|$))"#, "")
        }
        if s.contains("Fr.") || s.contains("CHF") || s.contains("Rp.") {
            s = ersetze(s, #"\b(\d+)\h*Fr\.\h*(\d{1,2})\h*Rp\."#, "$1 Franken und $2 Rappen")
            s = ersetze(s, #"\b(?:Fr\.|CHF)\h*(\d+)\.[–—-]"#, "$1 Franken")
            s = ersetze(s, #"\b(?:Fr\.|CHF)\h*(\d+)[.,](\d\d)(?!\d)"#, "$1 Franken und $2 Rappen")
            s = ersetze(s, #"\b(?:Fr\.|CHF)\h*(\d+)(?!\d|[.,]\d)"#, "$1 Franken")
            s = ersetze(s, #"\b(\d+)[.,](\d\d)\h*(?:Fr\.|CHF)(?=\W|$)"#, "$1 Franken und $2 Rappen")
            s = ersetze(s, #"\b(\d+)\h*(?:Fr\.|CHF)(?=\W|$)"#, "$1 Franken")
            s = ersetze(s, #"\b(\d+)\h*Rp\.(?=\W|$)"#, "$1 Rappen")
            s = ersetze(s, #"\b0(\d) Rappen\b"#, "$1 Rappen")
        }
        if s.contains("Uhr") {
            s = uhrzeit(ersetze(s, #"\b([01]?\d|2[0-3])[.:]([0-5]\d)\h+Uhr\b"#, "$1 Uhr $2"))
        }
        if s.contains("(") {
            s = ersetze(s, #"\(([\d□.,\h+×·−÷:/-]+)\)"#, " Klammer auf $1 Klammer zu ")
        }
        if s.contains("·") {
            s = ersetze(s, #"(?<=[\d□)])\h*·\h*(?=[\d□(])"#, " mal ")
            s = ersetze(s, #"Klammer zu\h*·\h*"#, "Klammer zu mal ")
            s = ersetze(s, #"\h*·\h*Klammer auf"#, " mal Klammer auf")
        }
        if s.contains("/") {
            s = ersetze(s, #"(?<![\d/])(\d+)/(\d+)(?![\d/])"#, "$1 von $2 Teilen")
        }
        if s.contains("=") { s = ersetze(s, #"=\h*\?"#, " gleich wie viel?") }
        if s.contains(":") { s = ersetze(s, #"(?<=[\d□])\h+:\h+(?=[\d□])"#, " geteilt durch ") }
        if s.contains("-") {
            s = ersetze(s, #"(?<=[\d□])\h+-\h+(?=[\d□])"#, " minus ")
            s = ersetze(s, #"(^|[ =(])-(?=\d)"#, "$1minus ")
        }
        for (zeichen, wort) in [("≤", "kleiner oder gleich"), ("≥", "grösser oder gleich"),
                                ("≠", "ungleich"), ("□", "Lücke"), ("+", "plus"), ("−", "minus"),
                                ("=", "gleich"), ("÷", "geteilt durch"), ("×", "mal"),
                                ("<", "kleiner als"), (">", "grösser als"), ("%", "Prozent")] where s.contains(zeichen) {
            s = s.replacingOccurrences(of: zeichen, with: " " + wort + " ")
        }
        s = messwerte(s, auchEinzelneSymbole: true)
        s = ersetze(s, #"\h+"#, " ")
        s = ersetze(s, #" +([.,!?])"#, "$1")
        return s.trimmingCharacters(in: .whitespaces)
    }

    /// Für Sachfächer ausschliesslich Masse vorlesen. Satzzeichen, Codes
    /// und Rechenzeichen bleiben hier Teil des ursprünglichen Texts.
    static func messwerte(_ text: String, auchEinzelneSymbole: Bool = false) -> String {
        var s = text
        let zahl = #"(?<![\w.,])(\d+(?:[.,]\d+)?)\h*"#
        if s.contains("²") || s.contains("³") {
            for (einheit, name) in [("cm", "zentimeter"), ("km", "kilometer"), ("mm", "millimeter"),
                                    ("dm", "dezimeter"), ("m", "meter")] {
                for (hoch, wort) in [("²", "Quadrat"), ("³", "Kubik")] where s.contains(einheit + hoch) {
                    let symbol = einheit + hoch + #"(?![\p{L}\p{N}_])"#
                    s = ersetze(s, zahl + symbol, "$1 " + wort + name)
                    if auchEinzelneSymbole { s = ersetze(s, #"\b"# + symbol, wort + name) }
                }
            }
        }
        guard s.contains(where: \.isNumber),
              s.range(of: #"\d(?:\h*[a-zMS°]|-m-)"#, options: .regularExpression) != nil else { return s }
        if s.contains("-m-") {
            s = ersetze(s, #"\b(\d+)-m-(?=\p{L})"#, "$1-Meter-")
        }
        if s.contains("°C") {
            s = ersetze(s, #"(^|[\s(])[−-](?=\d+(?:[.,]\d+)?\h*°C\b)"#, "$1minus ")
        }
        for (einheit, name) in [("km/h", "Kilometer pro Stunde"), ("m/s", "Meter pro Sekunde"),
                                ("°C", "Grad Celsius"), ("cm", "Zentimeter"), ("mm", "Millimeter"),
                                ("dm", "Dezimeter"), ("km", "Kilometer"), ("m", "Meter"),
                                ("kg", "Kilogramm"), ("mg", "Milligramm"), ("g", "Gramm"),
                                ("ml", "Milliliter"), ("cl", "Zentiliter"), ("dl", "Deziliter"),
                                ("l", "Liter"), ("min", "Minuten"), ("h", "Stunden"),
                                ("s", "Sekunden")] where s.contains(einheit) {
            s = ersetze(s, zahl + einheit + #"\b(?![²³]|/\p{L})"#, "$1 " + name)
        }
        s = ersetze(s, #"(?<![\w.,])1 Minuten\b"#, "1 Minute")
        s = ersetze(s, #"(?<![\w.,])1 Stunden\b"#, "1 Stunde")
        s = ersetze(s, #"(?<![\w.,])1 Sekunden\b"#, "1 Sekunde")
        return s
    }
}

/// Die Anleitung kennt nur feste Bedienhandlungen. Sie bekommt weder
/// Zahlen aus einem Versuch noch Ereignisse, Antworten oder ein Profil.
public enum Heftanleitung: Equatable, Sendable {
    case start(weiter: Bool, geschützt: Bool)
    case rechnen

    public static let bildhilfe = "Die Bilder erklären die Tasten. Schliesse die Hilfe mit dem Kreuz. Dann kannst du im Heft loslegen."
    public static let wegZurFahrt = "Im Heft wählst du Zug oder Schiff. In der Lernreise findest du Luzern unter «Etwas entdecken»."

    public struct Bild: Equatable, Sendable, Identifiable {
        public let id: String
        public let symbole: [String]
        public let satz: String

        fileprivate init(_ id: String, _ symbole: [String], _ satz: String) {
            self.id = id
            self.symbole = symbole
            self.satz = satz
        }
    }

    public var bilder: [Bild] {
        switch self {
        case .start(let weiter, let geschützt):
            return [
                Bild("anfang", ["arrow.right.circle.fill"], weiter
                    ? "Schliesse die Hilfe mit dem Kreuz. Der Pfeil im Kreis bringt dich zu deiner letzten Seite."
                    : "Schliesse die Hilfe mit dem Kreuz. Mit dem Pfeil im Kreis kommst du zum Rechnen."),
                Bild("reise", ["tram.fill", "ferry.fill"], Self.wegZurFahrt),
                Bild("faecher", ["map.fill"], "Tippe im Heft auf die Landkarte. Wähle in der Lernreise «Zu den Fächern»."),
                Bild("rechnen", ["circle.grid.3x3.fill"], "Mit den Punkten kannst du rechnen."),
                Bild("lesen", ["book.fill"], "Mit dem offenen Buch kannst du Laute und Wörter entdecken."),
                Bild("gruss", ["hand.wave.fill"], "Mit der Hand kannst du einen Gruss erfinden."),
                Bild("schreiben", ["pencil.tip"], "Beim Stift kannst du schreiben und zeichnen."),
                Bild("tier", ["person.crop.circle"], geschützt
                    ? "Willst du dein Tier wechseln? Tippe auf das Tier und hol eine erwachsene Person dazu."
                    : "Tippe auf dein Tier, wenn du ein anderes wählen möchtest.")
            ]
        case .rechnen:
            return [
                Bild("frage", ["plus"], "Wie viel ist acht plus sieben? Du kannst Plättchen legen oder eine Zahl eintippen."),
                Bild("waehlen", ["circle.fill", "hand.tap", "checkmark.circle.fill"],
                     "Tippe auf ein Plättchen. Ein Häkchen zeigt deine Wahl. Tippe noch einmal, um sie aufzuheben."),
                Bild("legen", ["checkmark.circle.fill", "tray.and.arrow.down"],
                     "Wähle Plättchen aus demselben Feld. Tippe dann auf die Schale im anderen Feld, wo sie hin sollen."),
                Bild("zurueck", ["arrow.uturn.backward"], "Der gebogene Pfeil nimmt den letzten Zug zurück."),
                Bild("eingabe", ["number", "delete.left"], "Tippe deine Zahl unten ein. Die Löschtaste leert die ganze Eingabe."),
                Bild("uebernehmen", ["square.and.arrow.down"], "Tippe auf den Pfeil im Kästchen, um deine Zahl zu übernehmen."),
                Bild("abgabe", ["flag.fill"], "Du bist fertig? Mit der Fahne gibst du deinen Versuch ab."),
                Bild("tipp", ["lightbulb.fill"], "Tippe auf die Glühbirne, wenn du einen Hinweis möchtest."),
                Bild("vormachen", ["eye.fill"], "Beim Auge kann dir die App etwas vorzeigen.")
            ]
        }
    }
}

/// Ein Auftrag gilt nur bis zum nächsten Tippen oder Verlassen. Selbst
/// ein später Rückruf zum selben Bild darf keine neue Ansage verändern.
public struct Heftwiedergabe: Sendable {
    public struct Auftrag: Equatable, Sendable {
        public let bild: Heftanleitung.Bild
        fileprivate let id = UUID()
        fileprivate init(_ bild: Heftanleitung.Bild) { self.bild = bild }
    }

    public enum Stand: Sendable, Equatable {
        case ruhe, sucht, spielt, stumm, fehler
    }

    public private(set) var stand: Stand = .ruhe
    public private(set) var auftrag: Auftrag?
    /// Nur die zuletzt bestätigte fehlende Ansage markiert eine Zeile.
    public private(set) var ohneTon: Auftrag?
    public init() {}

    public mutating func wählen(_ bild: Heftanleitung.Bild) {
        ohneTon = nil
        auftrag = Auftrag(bild)
        stand = .sucht
    }

    @discardableResult
    public mutating func melde(_ neu: Stand, für a: Auftrag) -> Bool {
        guard auftrag == a else { return false }
        switch (stand, neu) {
        case (.sucht, .spielt):
            stand = neu
        case (.sucht, .stumm), (.sucht, .fehler), (.spielt, .ruhe):
            ohneTon = neu == .ruhe ? nil : a
            auftrag = nil
            stand = neu
        default:
            return false
        }
        return true
    }

    public mutating func stoppen() {
        ohneTon = nil
        auftrag = nil
        stand = .ruhe
    }
}
