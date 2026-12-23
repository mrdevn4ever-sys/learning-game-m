/// Nach ausdrücklicher Bestätigung einer ganzen Zahl kann eine der sichtbaren
/// Optionen übernommen werden. Kein Zugriff auf die Lösung oder die Striche.
/// Bei Rechnungen, Preisen mit Rappen und Uhrzeiten bleibt die Wahl offen.
public enum Rechenwahl {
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
