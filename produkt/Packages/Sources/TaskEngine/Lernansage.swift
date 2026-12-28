import Foundation

/// Lesefassungen für feste Lerntexte. Die sichtbare Schreibweise, die
/// Antwortprüfung und das gespeicherte Heft bleiben unverändert.
public enum Lernansage {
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
        if s.contains(".") || s.contains(",") {
            let einheit = #"(?=\h+(?:Meter|[A-Za-zäöüÄÖÜ]*meter|Kilogramm|Gramm|Milligramm|[A-Za-z]*liter|Liter|Minuten|Stunden|Prozent)\b)"#
            for stellen in 1...3 {
                let ziffern = String(repeating: #"(\d)"#, count: stellen)
                let gesprochen = (2...(stellen + 1)).map { "$\($0)" }.joined(separator: " ")
                s = ersetze(s, #"(?<![\d.,])(\d+)[.,]"# + ziffern + einheit, "$1 Komma " + gesprochen)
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
        if s.contains("²") || s.contains("³") {
            for (einheit, name) in [("cm", "zentimeter"), ("km", "kilometer"), ("mm", "millimeter"),
                                    ("dm", "dezimeter"), ("m", "meter")] {
                for (hoch, wort) in [("²", "Quadrat"), ("³", "Kubik")] where s.contains(einheit + hoch) {
                    s = ersetze(s, #"(?<!\p{L})"# + einheit + hoch, " " + wort + name)
                }
            }
        }
        if s.contains(where: \.isNumber) {
            for (einheit, name) in [("cm", "Zentimeter"), ("mm", "Millimeter"), ("dm", "Dezimeter"),
                                    ("km", "Kilometer"), ("m", "Meter"), ("kg", "Kilogramm"),
                                    ("mg", "Milligramm"), ("g", "Gramm"), ("ml", "Milliliter"),
                                    ("cl", "Zentiliter"), ("dl", "Deziliter"), ("l", "Liter"),
                                    ("min", "Minuten"), ("h", "Stunden")] where s.contains(einheit) {
                s = ersetze(s, #"(\d)\h*"# + einheit + #"\b"#, "$1 " + name)
            }
            s = ersetze(s, #"(?<![\d.,])1 Minuten\b"#, "1 Minute")
            s = ersetze(s, #"(?<![\d.,])1 Stunden\b"#, "1 Stunde")
        }
        s = ersetze(s, #"\h+"#, " ")
        s = ersetze(s, #" +([.,!?])"#, "$1")
        return s.trimmingCharacters(in: .whitespaces)
    }
}
