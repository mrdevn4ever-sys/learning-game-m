/// Leseportionen mit den ursprünglichen Wortzwischenräumen und Zeilenumbrüchen.
public struct Lesestreifen: Sendable, Equatable {
    public let teile: [String]

    public init(_ text: String) {
        teile = Self.aufteilen(text, kurz: false)
    }

    private static func aufteilen(_ text: String, kurz: Bool) -> [String] {
        let wörter = text.split(whereSeparator: \.isWhitespace)
        guard wörter.count > 1 else { return [text] }
        var grenzen = [Int]()
        var geschützt = [Bool](repeating: false, count: wörter.count)
        var anfang = 0
        for i in 1..<wörter.count {
            let links = wörter[i - 1], rechts = wörter[i]
            let lücke = text[links.endIndex..<rechts.startIndex]
            let mass = i >= 2 && i + 1 < wörter.count && wörter[i - 2].last?.isNumber == true &&
                rechts.first?.isNumber == true && Self.massfolge(links, wörter[i + 1])
            if mass || Self.verbunden(links, rechts) || lücke.contains("\u{00A0}") || lücke.contains("\u{202F}") {
                geschützt[i] = true
                continue
            }
            let ende = links.last { !"»”’\")]}".contains($0) }
            let satz = ende.map { ".!?…".contains($0) } ?? false
            let pause = ende.map { ",:;–—".contains($0) } ?? false
            if lücke.contains(where: \.isNewline) || (satz && i - anfang >= (kurz ? 2 : 3)) ||
                (pause && i - anfang >= 4 && wörter.count - i >= 3) {
                grenzen.append(i)
                anfang = i
            }
        }
        grenzen.append(wörter.count)

        // Innerhalb langer Sätze einen kurzen Rest vermeiden. Geschützte
        // Rechenausdrücke dürfen auch länger als neun Wörter sein.
        var abschnitte = [String]()
        var start = text.startIndex
        anfang = 0
        let maximum = kurz ? 4 : 9
        for grenze in grenzen {
            while grenze - anfang > maximum {
                let ziel = anfang + min(kurz ? 3 : 7, (grenze - anfang + 1) / 2)
                var schnitt = ziel
                while schnitt > anfang && geschützt[schnitt] { schnitt -= 1 }
                if schnitt - anfang < (kurz ? 2 : 4) {
                    var nachher = ziel
                    while nachher < grenze && geschützt[nachher] { nachher += 1 }
                    if schnitt == anfang || nachher - anfang <= maximum { schnitt = nachher }
                }
                guard schnitt < grenze else { break }
                let bis = wörter[schnitt].startIndex
                abschnitte.append(String(text[start..<bis]))
                start = bis
                anfang = schnitt
            }
            let bis = grenze == wörter.count ? text.endIndex : wörter[grenze].startIndex
            abschnitte.append(String(text[start..<bis]))
            start = bis
            anfang = grenze
        }
        return abschnitte
    }

    private static let einheiten: Set<Substring> = [
        "mm", "cm", "dm", "m", "km", "mm²", "cm²", "dm²", "m²", "km²", "cm³", "dm³", "m³",
        "ha", "mg", "g", "kg", "t", "ml", "cl", "dl", "l", "L", "s", "min", "h", "Uhr",
        "km/h", "m/s", "°", "°C", "%", "‰", "Fr", "Rp", "CHF", "€", "Franken", "Rappen",
        "Sekunde", "Sekunden", "Minute", "Minuten", "Stunde", "Stunden", "Meter", "Zentimeter", "Kilometer", "Gramm", "Liter"
    ]

    /// Eine zusammengesetzte Angabe wie «2 kg 400 g» zusammenlassen.
    /// Ein ganz neuer Satz nach einer Einheit gehört nicht mehr dazu.
    private static func massfolge(_ erste: Substring, _ zweite: Substring) -> Bool {
        let klein = zweite.prefix { !".,;:!?»)]}".contains($0) }
        switch erste {
        case "kg": return klein == "g"
        case "g": return klein == "mg"
        case "km": return klein == "m"
        case "m": return ["dm", "cm", "mm"].contains(klein)
        case "cm": return klein == "mm"
        case "l", "L": return ["dl", "cl", "ml"].contains(klein)
        case "h": return klein == "min"
        case "min": return klein == "s"
        case "Franken", "Fr": return klein == "Rappen" || klein == "Rp"
        case "Stunden", "Stunde": return klein == "Minuten" || klein == "Minute"
        case "Minuten", "Minute": return klein == "Sekunden" || klein == "Sekunde"
        default: return false
        }
    }

    private static func verbunden(_ links: Substring, _ rechts: Substring) -> Bool {
        guard let a = links.last, let b = rechts.first else { return false }
        let operatoren = "+−-·×÷*/=<>≤≥≈→"
        if operatoren.contains(a) || operatoren.contains(b) || "«„“([{".contains(a) ||
            "»”)]}.,!?;:".contains(b) || links == ":" || links == "x" || rechts == "x" { return true }
        if ["z.", "B.", "bzw.", "ca.", "Nr.", "p.", "ex."].contains(links) { return true }
        if b.isNumber && ["CHF", "Fr.", "€", "£", "$"].contains(links) { return true }
        if a.isNumber {
            return b.isNumber || einheiten.contains(rechts.prefix { !".,;:!?»)]}".contains($0) })
        }
        return a == "." && links.dropLast().last?.isNumber == true && b.isLetter
    }

    /// Die Position bezeichnet die kleinste Lesegruppe. Beim blossen
    /// Umschalten bleibt auch die zweite Hälfte eines Abschnitts erreichbar.
    public struct Fenster: Sendable {
        public struct Stelle: Sendable, Equatable {
            public let text: String
            public let index, anzahl, vorher, nachher: Int
        }

        private let lang, kurz: [String]
        private let anfänge, ziel: [Int]
        public var teilbar: Bool { kurz.count > lang.count }

        public init(_ text: String) {
            let teile = Lesestreifen(text).teile
            var gruppen = [String](), starts = [Int](), zuordnung = [Int]()
            for (i, teil) in teile.enumerated() {
                starts.append(gruppen.count)
                for stück in Lesestreifen.aufteilen(teil, kurz: true) {
                    gruppen.append(stück)
                    zuordnung.append(i)
                }
            }
            lang = teile
            kurz = gruppen
            anfänge = starts
            ziel = zuordnung
        }

        public func stelle(_ position: Int, kürzer: Bool) -> Stelle {
            let ort = min(max(0, position), kurz.count - 1)
            if kürzer {
                return Stelle(text: kurz[ort], index: ort, anzahl: kurz.count,
                              vorher: max(0, ort - 1), nachher: min(kurz.count - 1, ort + 1))
            }
            let i = ziel[ort]
            return Stelle(text: lang[i], index: i, anzahl: lang.count,
                          vorher: i > 0 ? anfänge[i - 1] : ort,
                          nachher: i + 1 < lang.count ? anfänge[i + 1] : ort)
        }
    }

    public static func anzeige(_ teil: String, weit: Bool) -> String {
        guard let start = teil.firstIndex(where: { !$0.isWhitespace }),
              let ende = teil.lastIndex(where: { !$0.isWhitespace }) else { return "" }
        let zeile = teil[start...ende]
        guard weit else { return String(zeile) }
        var breit = ""
        for zeichen in zeile {
            breit.append(zeichen)
            if zeichen == " " { breit.append(" ") }
        }
        return breit
    }
}
