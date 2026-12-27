import Foundation

extension Matheatelier.Format {
    /// Bewertet den Wert in der gefragten Einheit. Keine Rundung und
    /// keine Annahme darüber, wie das Kind die Zahl berechnet hat.
    public func lesen(_ eingabe: String) -> Int? {
        guard eingabe.utf8.count <= 64 else { return nil }
        let text = eingabe.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        switch self {
        case .uhrzeit:
            return Self.uhr(text)
        case .hundertstel("Franken"):
            return Self.geld(text)
        case .hundertstel(let einheit), .zahl(let einheit):
            let zahl = Self.ohneEinheit(text, Self.schreibweisen(einheit)) ?? text
            guard let wert = Self.dezimal(zahl) else { return nil }
            if case .zahl = self { return wert % 100 == 0 ? wert / 100 : nil }
            return wert
        }
    }

    private static func schreibweisen(_ einheit: String) -> [String] {
        switch einheit {
        case "m": ["m", "meter"]
        case "cm": ["cm", "zentimeter"]
        case "g": ["g", "gramm"]
        case "Prozent": ["%", "prozent"]
        case "Stühle": ["stuhl", "stühle"]
        case "Steine": ["stein", "steine"]
        case "Perlen": ["perle", "perlen"]
        case "Punkte": ["punkt", "punkte"]
        case "Beete": ["beet", "beete"]
        case "Personen": ["person", "personen"]
        case "Kombinationen": ["kombination", "kombinationen"]
        case "Äpfel": ["apfel", "äpfel"]
        default: []
        }
    }

    private static func ohneEinheit(_ text: String, _ suffixe: [String]) -> String? {
        guard let einheit = suffixe.first(where: { text.hasSuffix($0) }) else { return nil }
        return text.dropLast(einheit.count).trimmingCharacters(in: .whitespaces)
    }

    private static func ziffern(_ teil: Substring, bis: Int) -> Int? {
        guard (1...bis).contains(teil.utf8.count), teil.utf8.allSatisfy({ (48...57).contains($0) }) else { return nil }
        return Int(teil)
    }

    /// Bis sechs Stellen. Eine Gruppierung muss genau drei Endziffern
    /// abtrennen. Punkt und Komma bleiben ausschliesslich Dezimalzeichen.
    private static func ganz(_ teil: Substring) -> Int? {
        let gruppen = teil.split(omittingEmptySubsequences: false) { "'’ \u{00A0}\u{202F}\u{2009}".contains($0) }
        if gruppen.count == 1 { return ziffern(teil, bis: 6) }
        guard gruppen.count == 2, gruppen[1].count == 3,
              let vorne = ziffern(gruppen[0], bis: 3),
              let hinten = ziffern(gruppen[1], bis: 3) else { return nil }
        return vorne * 1000 + hinten
    }

    /// Rechnet ausschliesslich in ganzen Hundertsteln.
    private static func dezimal(_ text: String) -> Int? {
        let teile = text.split(omittingEmptySubsequences: false) { $0 == "," || $0 == "." }
        guard (1...2).contains(teile.count), let vor = ganz(teile[0]) else { return nil }
        if teile.count == 1 { return vor * 100 }
        guard let nach = ziffern(teile[1], bis: 2) else { return nil }
        return vor * 100 + (teile[1].count == 1 ? nach * 10 : nach)
    }

    private static func geld(_ text: String) -> Int? {
        let franken = ["franken", "fr.", "fr", "chf"]
        let rappen = ["rappen", "rp.", "rp"]
        if let betrag = ohneEinheit(text, rappen) {
            // 3 Fr. 5 Rp. bedeutet 305 Rappen, 3,5 Fr. hingegen 350.
            for einheit in franken {
                guard let trenner = betrag.range(of: einheit) else { continue }
                let links = betrag[..<trenner.lowerBound].trimmingCharacters(in: .whitespaces)
                let rechts = betrag[trenner.upperBound...].trimmingCharacters(in: .whitespaces)
                guard let fr = ganz(links[...]), let rp = ziffern(rechts[...], bis: 2) else { return nil }
                return fr * 100 + rp
            }
            return ganz(betrag[...])
        }
        if let prefix = franken.first(where: { text.hasPrefix($0) }) {
            return dezimal(text.dropFirst(prefix.count).trimmingCharacters(in: .whitespaces))
        }
        return dezimal(ohneEinheit(text, franken) ?? text)
    }

    private static func uhr(_ text: String) -> Int? {
        let mitUhr = ohneEinheit(text, ["uhr"])
        let teile = (mitUhr ?? text).split(omittingEmptySubsequences: false) { $0 == ":" || $0 == "." }
        guard let stunde = ziffern(teile[0], bis: 2), stunde < 24 else { return nil }
        if teile.count == 1, mitUhr != nil { return stunde * 60 }
        guard teile.count == 2, teile[1].count == 2,
              let minute = ziffern(teile[1], bis: 2), minute < 60 else { return nil }
        return stunde * 60 + minute
    }
}
