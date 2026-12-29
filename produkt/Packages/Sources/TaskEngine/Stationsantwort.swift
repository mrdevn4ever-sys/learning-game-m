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

    // Ausschliesslich Wertfragen zum Anteil des ganzen Bilds. Die Eingabe
    // bleibt exakt, damit z. B. ein gerundetes 0,167 kein Sechstel wird.
    private static func anteilsform(_ text: String) -> String {
        let namen = [
            "ein viertel": "1/4", "zwei achtel": "2/8", "drei achtel": "3/8",
            "ein sechstel": "1/6", "ein drittel": "1/3", "ein halb": "1/2",
            "die hälfte": "1/2", "hälfte": "1/2", "vier achtel": "4/8",
            "fünf achtel": "5/8", "¼": "1/4", "⅜": "3/8", "⅙": "1/6",
            "⅓": "1/3", "½": "1/2", "⅝": "5/8"
        ]
        var wort = text.lowercased()
        if wort.last == "." { wort.removeLast() }
        if let bruch = namen[wort] { return bruch }
        if text.hasPrefix("0,") || text.hasPrefix("0.") {
            let ziffern = text.dropFirst(2)
            if (1...5).contains(ziffern.utf8.count),
               ziffern.utf8.allSatisfy({ (48...57).contains($0) }) {
                return String(ziffern) + "/1" + String(repeating: "0", count: ziffern.utf8.count)
            }
        }
        return text.replacingOccurrences(of: "⁄", with: "/")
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
        if fach == .mathematik { return mathematischeAntwort(text) }
        guard let (a, links, b, rechts) = kurzformen, antworten == [a, b] else { return nil }
        let kandidat = Self.schreibform(text)
        guard links.contains(kandidat) != rechts.contains(kandidat) else { return nil }
        return .wort(links.contains(kandidat) ? 0 : 1)
    }

    private enum Form {
        case rechnung, anteil, punkt, einheit
    }

    /// Vor der Auswertung die beiden Einträge im Katalog binden. Ein
    /// gleiches Ergebnis macht noch keine gleichwertige Rechengeschichte.
    private var matheform: Form? {
        guard fach == .mathematik else { return nil }
        if bruchfrage { return .anteil }
        let paar: [String], form: Form
        switch code {
        case "MA.1.C.2.g":
            paar = ["Die Hälfte.", "Fünf Achtel."]
            form = .anteil
        case "MA.2.C.4.d":
            paar = ["(2, 7)", "(5, 4)"]
            form = .punkt
        case "MA.2.C.4.f":
            paar = ["Erst 4, dann 7", "Erst 7, dann 4"]
            form = .punkt
        case "MA.3.A.1.h":
            paar = ["cm²", "cm"]
            form = .einheit
        default:
            guard let eintrag = Self.rechnungen[code] else { return nil }
            paar = eintrag
            form = .rechnung
        }
        return antworten == paar ? form : nil
    }

    private static let rechnungen = [
        "MA.1.A.1.b": ["3 + 2 = 5", "3 − 2 = 1"],
        "MA.1.A.1.d": ["15 : 5", "15 − 5"],
        "MA.1.A.3.d": ["631 − 285 = 346", "631 − 285 = 356"],
        "MA.1.A.4.c": ["26 + 53 = 79", "26 + 27 = 53"],
        "MA.1.A.4.f": ["8 · 46", "8 · 23"],
        "MA.1.B.2.c": ["3 + 7", "7 + 7 + 7"],
        "MA.1.B.2.d": ["7 · 8 = 56", "7 · 56 = 392"],
        "MA.1.C.1.b": ["6 + 2 = 8", "6 + 8 = 14"],
        "MA.1.C.1.d": ["4 · 8", "8 · 6"],
        "MA.1.C.2.d": ["5 + 2", "5 · 2"],
        "MA.1.C.2.h": ["2 · x + 12", "2 · x + 6"]
    ]

    /// Lücken zwischen Ziffern nicht einfach wegnehmen. Das kleine x darf
    /// nur zwischen Zahlen als Malzeichen stehen, nie statt der Variablen.
    private func kompakt(_ text: String) -> String? {
        guard text.utf8.count <= 96 else { return nil }
        var wert = ""
        var lücke = false
        for z in text {
            if z.isNewline { return nil }
            if z.isWhitespace { lücke = true; continue }
            if lücke && z.isNumber && wert.last?.isNumber == true { return nil }
            lücke = false
            switch z {
            case "−": wert.append("-")
            case "×", "·": wert.append("*")
            case "÷", "/": wert.append(":")
            case "x" where code != "MA.1.C.2.h": wert.append("*")
            default: wert.append(z)
            }
        }
        if code == "MA.1.C.2.h", wert.hasPrefix("2x") {
            wert = "2*" + wert.dropFirst()
        }
        return wert
    }

    func mathematischeAntwort(_ text: String) -> Eingabe? {
        guard let form = matheform else { return nil }
        switch form {
        case .rechnung:
            guard let eingabe = kompakt(text) else { return nil }
            if code == "MA.1.C.2.h" {
                // Hier ist ausdrücklich ein gleichwertiger Term ohne Klammern
                // gefragt. Keine Vertauschung bei den anderen Rechengeschichten.
                for (i, zahl) in ["12", "6"].enumerated() {
                    for produkt in ["2x", "2*x", "x*2", "x+x"] {
                        if eingabe == zahl + "+" + produkt || eingabe == produkt + "+" + zahl {
                            return .wort(i)
                        }
                    }
                }
            }
            guard let i = antworten.firstIndex(where: { kompakt($0) == eingabe }) else { return nil }
            return .wort(i)
        case .anteil:
            let werte = code == "MA.1.C.2.g" ? ["1/2", "5/8"] : antworten
            let bruch = Self.anteilsform(text)
            guard let x = Self.anteil(bruch) else { return nil }
            for (i, zeile) in werte.enumerated() {
                if let y = Self.anteil(zeile), x.z * y.n == x.n * y.z { return .wort(i) }
            }
        case .punkt:
            guard let wert = kompakt(text) else { return nil }
            let paare = code == "MA.2.C.4.d" ? ["(2,7)", "(5,4)"] : ["(4,7)", "(7,4)"]
            if let i = paare.firstIndex(of: wert) { return .wort(i) }
        case .einheit:
            if ["cm^2", "Quadratzentimeter"].contains(text) { return .wort(0) }
            if text == "Zentimeter" { return .wort(1) }
        }
        return nil
    }

    /// Nur diese Antwortpaare haben weitere, redaktionell verglichene Formen.
    /// Keine allgemeine Entfernung von Akzenten, Verneinungen oder Satzzeichen.
    func sprachform(_ text: String) -> Eingabe? {
        switch code {
        case "FS1E.5.E.2.a" where antworten == ["Ein kleines i", "Ein grosses I"]:
            if text == "I" { return .wort(1) }
            if text == "i" { return .wort(0) }
        case "FS2E.2.B.1.b" where antworten == ["Salad", "soup"]:
            if text == "salad" { return .wort(0) }
        default: break
        }
        guard varianten?.isEmpty == false else { return nil }
        let paar: [String], formen: [String], ziel: Int
        switch code {
        case "FS1E.3.A.1.b":
            paar = ["It’s new.", "It’s blue."]
            formen = ["It is blue."]
            ziel = 1
        case "FS2E.3.A.1.b":
            paar = ["No, it's my turn.", "Yes, it's your turn."]
            formen = ["Yes, it is your turn."]
            ziel = 1
        case "FS2E.3.A.1.c":
            paar = ["Sure, I can add the names.", "Sure, I can draw the map."]
            formen = ["Yes, I will add the names."]
            ziel = 0
        case "FS2F.3.C.1.b":
            paar = ["Comment ça s’appelle ?", "Combien ça coûte ?"]
            formen = ["Ça s’appelle comment ?", "Comment est-ce que ça s’appelle ?"]
            ziel = 0
        case "FS2F.3.A.1.c":
            paar = ["Il reste deux places ?", "Il reste deux minutes ?"]
            formen = ["Reste-t-il deux places ?"]
            ziel = 0
        case "FS1F.6.C.1.c":
            paar = ["Où a lieu votre fête ?", "Quand a lieu votre fête ?"]
            formen = ["Votre fête a lieu quand ?"]
            ziel = 1
        default: return nil
        }
        guard richtig == ziel, antworten == paar,
              formen.contains(where: { Self.schreibform($0) == text }) else { return nil }
        return .umschreibung
    }

    /// Nur eine Anzeigehilfe, keine Abgabe. Enthält weder Eingabetext
    /// noch Antwortschlüssel. Sie verschwindet bei der nächsten Änderung.
    public enum Eingabehinweis: Sendable, Equatable {
        case leer, länge, zahl, trennung, ohneEinheit, ergebnis
        case bruch, nullUnten, rechnung, gleichung, punkt, einheit
        case schreibung, sprache, kurz, sachantwort, wortlaut

        public var text: String {
            let rat = switch self {
            case .leer: "Schreibe zuerst eine Antwort ins Feld."
            case .länge: "Die Eingabe ist zu lang. Versuche es mit einer kurzen Antwort."
            case .zahl: "Schreibe eine Zahl in Ziffern. Lass die Abstände weg. Vor der Zahl darf ein Minus stehen."
            case .trennung: "Setze nur einen Punkt oder ein Komma zwischen die Ziffern. Schreibe grosse Zahlen ohne Trennzeichen."
            case .ohneEinheit: "Hier brauche ich nur die Zahl. Prüfe zuerst die Einheit in der Frage. Lass dann die Buchstaben und Zeichen weg."
            case .ergebnis: "Rechne zuerst auf dem Blatt. Schreibe hier nur das Ergebnis als Zahl."
            case .bruch: "Schreibe oben und unten je eine ganze Zahl. Setze einen Schrägstrich dazwischen. Prüfe, ob du denselben Anteil auch anders schreiben kannst."
            case .nullUnten: "Unten im Bruch steht, in wie viele gleich grosse Teile das Ganze geteilt ist. Diese Zahl muss grösser als null sein."
            case .rechnung: "Schreibe die Rechnung in der Reihenfolge der Geschichte. Prüfe die Zahlen und das Rechenzeichen."
            case .gleichung: "Schreibe die Rechnung und das Ergebnis mit einem Gleichheitszeichen dazwischen. Prüfe beide Seiten."
            case .punkt: "Schreibe beide Zahlen in Klammern und setze ein Komma dazwischen. Prüfe, welche Richtung zuerst kommt."
            case .einheit: "Schreibe nur die Einheit. Überlege, ob du eine Länge oder eine Fläche angibst."
            case .schreibung: "Prüfe Gross- und Kleinbuchstaben, Striche und Punkte über Buchstaben sowie das Satzzeichen am Schluss."
            case .sprache: "Lies noch einmal, in welcher Sprache du antworten sollst. Prüfe, ob ein Wort oder ein ganzer Satz gefragt ist."
            case .kurz: "Schau, ob du nur einen Buchstaben, ein Wort oder eine kurze Antwort brauchst. Achte auf die Schreibweise."
            case .sachantwort: "Deine Idee kann passen, auch wenn ich sie nicht erkenne. Nenne nur das Gefragte oder vergleiche die beiden Antworten."
            case .wortlaut: "Ich erkenne nur bestimmte Formulierungen. Versuche es mit den Wörtern der Frage oder schau dir die Auswahl an."
            }
            return "Die Frage bleibt offen. " + rat
        }
    }

    public enum Eingabevergleich: Sendable, Equatable {
        case erkannt(Eingabe)
        case offen(Eingabehinweis)
    }

    public func vergleichen(_ roh: String) -> Eingabevergleich {
        guard roh.utf8.count <= 600 else { return .offen(.länge) }
        let text = roh.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return .offen(.leer) }
        if let e = lesen(roh) { return .erkannt(e) }
        if zahlenfrage {
            let teile = text.split(omittingEmptySubsequences: false) { $0 == "x" || $0 == "X" }
            if teile.count > 1 && teile.allSatisfy({ Self.zahl(String($0).trimmingCharacters(in: .whitespaces)) != nil }) {
                return .offen(.ergebnis)
            }
            if text.contains(where: { $0.isLetter || "%‰°".contains($0) }) { return .offen(.ohneEinheit) }
            if text.dropFirst().contains(where: { "+−-×·*/=:÷".contains($0) }) { return .offen(.ergebnis) }
            if text.contains(where: { ".,'’".contains($0) || $0.isWhitespace }) { return .offen(.trennung) }
            return .offen(.zahl)
        }
        switch matheform {
        case .anteil:
            let teile = text.split(omittingEmptySubsequences: false) { $0 == "/" || $0 == "⁄" }
            if teile.count == 2 {
                let unten = teile[1].trimmingCharacters(in: .whitespaces)
                if !unten.isEmpty && unten.allSatisfy({ $0 == "0" }) { return .offen(.nullUnten) }
            }
            return .offen(.bruch)
        case .punkt: return .offen(.punkt)
        case .einheit: return .offen(.einheit)
        case .rechnung: return .offen(antworten.allSatisfy { $0.contains("=") } ? .gleichung : .rechnung)
        case nil: break
        }
        if fremdsprache {
            let formen = antworten + (varianten ?? [])
            let form = Self.schreibform(text)
            let ähnlich = formen.contains {
                let muster = Self.schreibform($0)
                return muster.compare(form, options: [.caseInsensitive, .diacriticInsensitive]) == .orderedSame ||
                    muster.trimmingCharacters(in: .punctuationCharacters) == form.trimmingCharacters(in: .punctuationCharacters)
            }
            return .offen(ähnlich ? .schreibung : .sprache)
        }
        if hatKurzformen { return .offen(.kurz) }
        return .offen(forschen || sportplanung || musikstation || werkstation ? .sachantwort : .wortlaut)
    }
}
