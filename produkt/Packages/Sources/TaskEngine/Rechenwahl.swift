/// Ordnet eine bestätigte Eingabe genau einer sichtbaren Möglichkeit zu.
/// Kein Zugriff auf die Lösung, den Lernstand oder die Striche.
public enum Rechenwahl {
    public enum Stellen: Sendable, Equatable { case uhr, geld }

    /// Für spezielle Stellenblätter müssen alle drei Beschriftungen ein
    /// einheitliches, vollständiges Kartenformat haben. Beispielsweise ist
    /// «Fr. 7» eine Ganzzahlkarte und «Fr. 7.00» eine Rappenkarte.
    public static func stellen(unter optionen: [String]) -> Stellen? {
        guard optionen.count == 3, Set(optionen).count == 3 else { return nil }
        if optionen.allSatisfy({ wert in
            wert.hasSuffix(" Uhr") && beschriftung(String(wert.dropLast(4)), als: .uhr) == wert
        }) { return .uhr }
        if optionen.allSatisfy({ wert in
            wert.hasPrefix("Fr. ") && beschriftung(String(wert.dropFirst(4)), als: .geld) == wert
        }) { return .geld }
        return nil
    }

    public static func index(für text: String?, als art: Stellen, unter optionen: [String]) -> Int? {
        guard let text, stellen(unter: optionen) == art,
              let wert = beschriftung(text, als: art) else { return nil }
        return optionen.firstIndex(of: wert)
    }

    private static func beschriftung(_ text: String, als art: Stellen) -> String? {
        guard !text.isEmpty, text.utf8.count <= 9 else { return nil }
        let teile = text.split(separator: art == .uhr ? ":" : ".", omittingEmptySubsequences: false)
        guard (1...2).contains(teile.count),
              teile.allSatisfy({ !$0.isEmpty && $0.utf8.allSatisfy { (48...57).contains($0) } }),
              let n = Int(teile[0]) else { return nil }
        if teile.count == 2 && teile[1].count != 2 { return nil }
        switch art {
        case .uhr:
            guard teile.count == 2, teile[0].count <= 2, n < 24,
                  let minuten = Int(teile[1]), minuten < 60 else { return nil }
            return (n < 10 ? "0" : "") + String(n) + ":" + String(teile[1]) + " Uhr"
        case .geld:
            guard teile[0].count <= 6 else { return nil }
            return "Fr. " + String(n) + "." + (teile.count == 2 ? String(teile[1]) : "00")
        }
    }

    /// Die Ganzzahleingabe deutet keine Stelle als Minuten oder Rappen.
    public static func index(für text: String?, unter optionen: [String]) -> Int? {
        guard let text, (1...8).contains(text.count),
              text.utf8.allSatisfy({ (48...57).contains($0) }), let n = Int(text) else { return nil }
        let zahl = String(n)
        let gruppiert = zahl.reversed().enumerated().reduce(into: "") { rest, paar in
            if paar.offset > 0 && paar.offset.isMultiple(of: 3) { rest.append("'") }
            rest.append(paar.element)
        }
        let varianten = Set([zahl, String(gruppiert.reversed())])
        let treffer = optionen.indices.filter { i in
            varianten.contains { wert in
                [wert, wert + " m", wert + " m²", wert + " km", wert + " min", "Fr. " + wert].contains(optionen[i])
            }
        }
        return treffer.count == 1 ? treffer.first : nil
    }
}
