import Foundation

extension Lernstation {
    // In diesen beiden Kontrollfragen ist der Anteil gefragt. Keine
    // Übertragung auf Angaben zur Schreibweise oder zum Kürzen.
    public var bruchfrage: Bool {
        (code == "MA.1.A.3.f" && antworten == ["2/8", "3/8"]) ||
        (code == "MA.1.C.1.g" && antworten == ["1/6", "1/3"])
    }

    private static func anteil(_ text: String) -> (z: Int, n: Int)? {
        guard text.utf8.count <= 32 else { return nil }
        let teile = text.split(separator: "/", omittingEmptySubsequences: false)
        func zahlwort(_ teil: Substring) -> Int? {
            let ziffern = teil.trimmingCharacters(in: .whitespaces)
            guard (1...6).contains(ziffern.utf8.count),
                  ziffern.utf8.allSatisfy({ (48...57).contains($0) }) else { return nil }
            return Int(ziffern)
        }
        guard teile.count == 2, let z = zahlwort(teile[0]), let n = zahlwort(teile[1]), n > 0 else { return nil }
        return (z, n)
    }

    /// Jede Kurzform braucht das zugehörige Antwortpaar. Reihenfolge und
    /// Zuordnung werden am Katalog geprüft, nie an den gemischten Tasten.
    private var kurzformen: (String, [String], String, [String])? {
        switch code {
        case "D.1.A.1.c":
            return ("Er ruft quer durch den Saal.", ["rufen", "laut", "Er ruft"],
                    "Er flüstert Mia den Satz zu.", ["flüstern", "flüstert", "Er flüstert", "leise", "ganz leise"])
        case "D.1.A.1.d":
            return ("Im Wort «Tisch».", ["Tisch"],
                    "Im Wort «Flasche».", ["Flasche"])
        case "D.1.B.1.a":
            return ("Unter das Haus.", ["unter das Haus", "unter dem Haus"],
                    "Über das Dach.", ["über das Haus", "über dem Haus", "über das Dach", "über dem Dach"])
        case "D.2.A.1.a":
            return ("LARA", ["Lara"],
                    "MARA", ["Mara"])
        case "D.2.A.1.d":
            return ("Die Fahne.", ["Fahne", "die Fahne"],
                    "Die Fahrt.", ["Fahrt", "die Fahrt"])
        case "D.2.A.1.e":
            return ("Tasse Tee.", ["Tasse Tee"],
                    "Becher Milch.", ["Becher Milch"])
        case "D.2.B.1.b":
            return ("In der Hülse.", ["in einer Hülse", "in der Hülse"],
                    "Neben der Hülse.", ["neben einer Hülse", "neben der Hülse"])
        case "D.4.A.1.c":
            return ("Den Buchstaben M wie bei Mond.", ["M"],
                    "Den Buchstaben N wie bei Nest.", ["N"])
        case "D.4.D.1.a":
            return ("Das Kind schleicht.", ["schleicht"],
                    "Das Kind hüpft.", ["hüpft"])
        case "D.4.F.1.a":
            return ("Mit einem grossen D.", ["D", "Das", "Das Rad dreht sich."],
                    "Mit einem kleinen d.", ["d", "das", "das Rad dreht sich."])
        case "D.4.F.1.b":
            return ("Ich schreibe die vier Buchstaben S, c, h und t.", ["Scht"],
                    "Ich schreibe die beiden Buchstaben S und t.", ["St"])
        case "D.4.F.1.c":
            return ("Zwischen «Stifte» und dem Wort «und».", ["nach Stifte", "Nach Stifte", "vor und"],
                    "Zwischen «Hefte» und «Stifte».", ["nach Hefte", "Nach Hefte", "vor Stifte"])
        case "D.5.C.1.a":
            return ("Mund.", ["Mund"],
                    "Haus.", ["Haus"])
        case "D.5.C.1.b":
            return ("Vier Wörter.", ["4", "vier", "vier Wörter", "4 Wörter"],
                    "Drei Wörter.", ["3", "drei", "drei Wörter", "3 Wörter"])
        case "D.5.D.1.a":
            return ("Müde.", ["müde", "Müde"],
                    "Gähnt.", ["gähnt", "Gähnt"])
        case "D.5.D.1.b":
            return ("Mond und Licht", ["Mond, Licht", "Mond + Licht"],
                    "Mond und Lampe", ["Mond, Lampe", "Mond + Lampe"])
        case "D.5.E.1.a":
            return ("Das O wie in Ofen.", ["O"],
                    "Das N wie in Nase.", ["N"])
        case "D.5.E.1.b":
            return ("Ich schreibe S und dann p.", ["Sp"],
                    "Ich schreibe S, c, h und dann p.", ["Schp"])
        default: return nil
        }
    }

    public var hatKurzformen: Bool {
        guard let (a, _, b, _) = kurzformen else { return false }
        return antworten == [a, b]
    }

    func kurzeAntwort(_ text: String) -> Eingabe? {
        if bruchfrage, let x = Self.anteil(text) {
            // Sechs Stellen je Teil, daher auch bei der grössten Eingabe exakt.
            for (i, zeile) in antworten.enumerated() {
                if let y = Self.anteil(zeile), x.z * y.n == x.n * y.z { return .wort(i) }
            }
        }
        guard let (a, links, b, rechts) = kurzformen, antworten == [a, b] else { return nil }
        let kandidat = Self.schreibform(text)
        guard links.contains(kandidat) != rechts.contains(kandidat) else { return nil }
        return .wort(links.contains(kandidat) ? 0 : 1)
    }
}
