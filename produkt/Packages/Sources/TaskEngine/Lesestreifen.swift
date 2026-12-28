/// Leseportionen mit den ursprünglichen Wortzwischenräumen und Zeilenumbrüchen.
public struct Lesestreifen: Sendable, Equatable {
    public let teile: [String]

    public init(_ text: String) {
        let wörter = text.split(whereSeparator: \.isWhitespace)
        guard wörter.count > 1 else {
            teile = [text]
            return
        }
        var grenzen = [Int]()
        var geschützt = [Bool](repeating: false, count: wörter.count)
        var anfang = 0
        for i in 1..<wörter.count {
            let links = wörter[i - 1], rechts = wörter[i]
            let lücke = text[links.endIndex..<rechts.startIndex]
            if Self.verbunden(links, rechts) || lücke.contains("\u{00A0}") || lücke.contains("\u{202F}") {
                geschützt[i] = true
                continue
            }
            let ende = links.last { !"»”’\")]}".contains($0) }
            let satz = ende.map { ".!?…".contains($0) } ?? false
            let pause = ende.map { ",:;–—".contains($0) } ?? false
            if lücke.contains(where: \.isNewline) || (satz && i - anfang >= 3) ||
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
        for grenze in grenzen {
            while grenze - anfang > 9 {
                let ziel = anfang + min(7, (grenze - anfang + 1) / 2)
                var schnitt = ziel
                while schnitt > anfang && geschützt[schnitt] { schnitt -= 1 }
                if schnitt - anfang < 4 {
                    var nachher = ziel
                    while nachher < grenze && geschützt[nachher] { nachher += 1 }
                    if schnitt == anfang || nachher - anfang <= 9 { schnitt = nachher }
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
        teile = abschnitte
    }

    private static let einheiten: Set<Substring> = [
        "mm", "cm", "dm", "m", "km", "mm²", "cm²", "dm²", "m²", "km²", "cm³", "dm³", "m³",
        "ha", "mg", "g", "kg", "t", "ml", "cl", "dl", "l", "L", "s", "min", "h", "Uhr",
        "km/h", "m/s", "°", "°C", "%", "‰", "Fr", "Rp", "CHF", "€", "Franken", "Rappen",
        "Sekunden", "Minuten", "Stunden", "Meter", "Zentimeter", "Kilometer", "Gramm", "Liter"
    ]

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
