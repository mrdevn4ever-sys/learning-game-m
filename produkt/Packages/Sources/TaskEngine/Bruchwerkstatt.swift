import Foundation

/// Lokale Rechenhilfe für zwei Brüche. Nur Zahlen und die gewählte
/// Rechenart bleiben im Modell. Alle Schritte verwenden ganze Zahlen.
public struct Bruchwerkstatt: Sendable, Equatable {
    public enum Fehler: String, Error, Sendable {
        case schreibweise = "Schreibe zwei Zahlen mit einem Rechenzeichen dazwischen, zum Beispiel 1/4 + 1/3. Mindestens eine Zahl muss ein Bruch sein."
        case bruchstriche = "Welche Zahlen gehören zusammen? Wenn du zwei Brüche teilen möchtest, setze das Zeichen ÷ dazwischen. Zum Beispiel 1/2 ÷ 3/4."
        case vergleich = "Möchtest du vergleichen oder rechnen? Zum Vergleichen schreibst du zum Beispiel «Vergleiche 1/2 und 3/4». Für eine Rechnung lasse «Vergleiche» weg."
        case zuGross = "Nimm Zahlen bis 99 und Nenner von 1 bis 24. Setze ein Minus vor den Bruch."
        case nennerNull = "Unter dem Bruchstrich darf keine Null stehen. Du kannst ein Ganzes nicht in null gleiche Teile zerlegen."
        case divisionDurchNull = "Der zweite Bruch ist null. Durch null kannst du nicht teilen. Wähle einen anderen zweiten Bruch."
    }

    public struct Bruch: Sendable, Equatable {
        public let zähler: Int
        public let nenner: Int
        fileprivate init(_ z: Int, _ n: Int) {
            zähler = n < 0 ? -z : z
            nenner = abs(n)
        }
        public var text: String {
            let zahl = String(zähler).replacingOccurrences(of: "-", with: "−")
            return nenner == 1 ? zahl : "\(zahl)/\(nenner)"
        }
        public var gesprochen: String {
            let wert = (zähler < 0 ? "minus " : "") + String(abs(zähler))
            return nenner == 1 ? wert : "\(wert) durch \(nenner)"
        }
        public var gekürzt: Bruch {
            let teiler = Self.ggt(zähler, nenner)
            return Bruch(zähler / teiler, nenner / teiler)
        }
        fileprivate static func ggt(_ a: Int, _ b: Int) -> Int {
            var x = abs(a)
            var y = abs(b)
            while y != 0 { (x, y) = (y, x % y) }
            return x
        }
    }

    public enum Rechenart: String, Sendable {
        case plus = "+", minus = "−", mal = "×", geteilt = "÷", vergleichen = "?"
        public var gesprochen: String {
            switch self {
            case .plus: "plus"
            case .minus: "minus"
            case .mal: "mal"
            case .geteilt: "geteilt durch"
            case .vergleichen: "verglichen mit"
            }
        }
    }

    public struct Schritt: Sendable, Equatable {
        public enum Rückmeldung: Sendable, Equatable { case leer, ungültig, anders, kürzen, passt }
        fileprivate enum Ziel: Sendable, Equatable {
            case zahl(Int), bruch(Bruch), zeichen(String)
        }
        public let titel: String
        public let frage: String
        public let tipp: String
        public let erklärung: String
        fileprivate let ziel: Ziel
        let blick: Blick
        enum Blick: Sendable, Equatable {
            case vielfache(Int, Int)
            case erweitern(Bruch, Int)
            case vergleich(Int, Int, Int)
            case zähler(Int, Int, Rechenart, Int)
            case kehrwert(Bruch)
            case produkt(Int, Int, oben: Bool)
            case kürzen(Bruch)
        }
        public var istVergleich: Bool {
            if case .zeichen = ziel { return true }
            return false
        }
        public var antwort: String {
            switch ziel {
            case .zahl(let zahl): Bruch(zahl, 1).text
            case .bruch(let bruch): bruch.text
            case .zeichen(let zeichen): zeichen
            }
        }
        public func prüfe(_ eingabe: String) -> Rückmeldung {
            guard eingabe.utf8.count <= 64 else { return .ungültig }
            let text = eingabe.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !text.isEmpty else { return .leer }
            if case .zeichen(let zeichen) = ziel {
                guard ["<", ">", "="].contains(text) else { return .ungültig }
                return zeichen == text ? .passt : .anders
            }
            // Ergebniszähler können grösser sein als die Ausgangszahlen.
            var leser = Leser(text)
            guard let zahl = try? leser.bruch(grenze: 99_999, nenner: 99_999), leser.ende else { return .ungültig }
            if case .zahl(let soll) = ziel {
                guard leser.anzahlBrüche == 0 else { return .ungültig }
                return zahl.zähler == soll ? .passt : .anders
            }
            guard case .bruch(let soll) = ziel, zahl.gekürzt == soll else { return .anders }
            return zahl == soll ? .passt : .kürzen
        }
    }

    public let links: Bruch
    public let rechts: Bruch
    public let art: Rechenart
    public let schritte: [Schritt]
    public let ergebnis: Bruch?
    public var aufgabe: String {
        let a = links.nenner == 1 && rechts.nenner == 1 ? links.text + "/1" : links.text
        let b = rechts.zähler < 0 ? "(\(rechts.text))" : rechts.text
        return "\(a) \(art.rawValue) \(b)"
    }
    public var gesprochen: String { "\(links.gesprochen) \(art.gesprochen) \(rechts.gesprochen)" }
    public var gleichnamig: (links: Bruch, rechts: Bruch)? {
        guard art != .mal && art != .geteilt, links.nenner != rechts.nenner else { return nil }
        let n = links.nenner / Bruch.ggt(links.nenner, rechts.nenner) * rechts.nenner
        return (Bruch(links.zähler * (n / links.nenner), n), Bruch(rechts.zähler * (n / rechts.nenner), n))
    }
    public var gleichung: String {
        if let ergebnis { return "\(aufgabe) = \(ergebnis.text)" }
        return "\(links.text) \(schritte.last?.antwort ?? "?") \(rechts.text)"
    }

    public init(_ eingabe: String) throws(Fehler) {
        guard eingabe.utf8.count <= 160 else { throw .schreibweise }
        var text = eingabe.lowercased().trimmingCharacters(in: .whitespacesAndNewlines)
        let vergleich = text.hasPrefix("vergleiche ")
        for anfang in ["wie viel ist ", "wieviel ist ", "was ist ", "vergleiche "] where text.hasPrefix(anfang) {
            text.removeFirst(anfang.count)
            break
        }
        if text.last == "?" {
            text.removeLast()
            text = text.trimmingCharacters(in: .whitespacesAndNewlines)
        }
        if text.last == "=" { text.removeLast() }
        var leser = Leser(text)
        let a = try leser.bruch()
        let slash = leser.nimm("/")
        let operation = slash ? Rechenart.geteilt : try leser.operation(vergleich: vergleich)
        let klammer = leser.nimm("(")
        let b = try leser.bruch()
        if klammer && !leser.nimm(")") { throw .schreibweise }
        guard leser.ende, leser.anzahlBrüche > 0, !slash || leser.anzahlBrüche == 2 else { throw .schreibweise }
        if vergleich && operation != .vergleichen { throw .vergleich }
        // Nur ein klar abgesetzter Strich kann zugleich mit anderen
        // Schrägstrichen die Division zweier Brüche bezeichnen.
        if slash && !klammer && text.filter({ $0 == "/" }).count > 1 {
            let teile = text.split(whereSeparator: \.isWhitespace)
            guard teile.count == 3, teile[1] == "/" else { throw .bruchstriche }
        }
        if operation == .geteilt && b.zähler == 0 { throw .divisionDurchNull }
        links = a
        rechts = b
        art = operation
        let plan = Self.rechnen(a, operation, b)
        schritte = plan.0
        ergebnis = plan.1
    }

    private static func rechnen(_ a: Bruch, _ art: Rechenart, _ b: Bruch) -> ([Schritt], Bruch?) {
        var weg = [Schritt]()
        let roh: Bruch
        switch art {
        case .plus, .minus, .vergleichen:
            let n = a.nenner / Bruch.ggt(a.nenner, b.nenner) * b.nenner
            weg.append(Schritt(titel: "Gleich grosse Stücke",
                frage: "Welche kleinste positive Zahl lässt sich durch \(a.nenner) und \(b.nenner) ohne Rest teilen?",
                tipp: "Zähle in Schritten von \(max(a.nenner, b.nenner)). Prüfe jedes Mal, ob auch der kleinere Nenner passt.",
                erklärung: "Teile beide gleich langen Streifen in je \(n) gleiche Teile. Jetzt hat jedes Stück dieselbe Grösse.",
                ziel: .zahl(n), blick: .vielfache(a.nenner, b.nenner)))
            for bruch in [a, b] where bruch.nenner != n {
                let faktor = n / bruch.nenner
                let z = bruch.zähler * faktor
                weg.append(Schritt(titel: "Erweitern",
                    frage: "Welcher Zähler fehlt?  \(bruch.text) = ?/\(n)",
                    tipp: "Teile jedes Stück in \(faktor) kleinere Teile. Multipliziere auch die obere Zahl mit \(faktor).",
                    erklärung: "\(bruch.text) = \(Bruch(z, n).text). Es gibt mehr Stücke. Die gefärbte Länge bleibt gleich.",
                    ziel: .zahl(z), blick: .erweitern(bruch, n)))
            }
            let x = a.zähler * (n / a.nenner)
            let y = b.zähler * (n / b.nenner)
            if art == .vergleichen {
                let zeichen = x == y ? "=" : x < y ? "<" : ">"
                weg.append(Schritt(titel: "Vergleichen", frage: "Wie verhält sich \(a.text) zu \(b.text)?",
                    tipp: "Schau bei gleichem Nenner nur noch auf die Zähler. Auf der Zahlengeraden liegt der kleinere Wert weiter links.",
                    erklärung: "Beide Nenner sind jetzt \(n). Vergleiche die Zähler. \(x) \(zeichen) \(y).",
                    ziel: .zeichen(zeichen), blick: .vergleich(x, y, n)))
                return (weg, nil)
            }
            let z = art == .plus ? x + y : x - y
            roh = Bruch(z, n)
            let rechts = y < 0 ? "(\(y))" : String(y)
            weg.append(Schritt(titel: "Zähler rechnen",
                frage: "Welcher Zähler entsteht?  \(x) \(art.rawValue) \(rechts) = ?",
                tipp: "Der Nenner bleibt \(n). Er beschreibt die Grösse der Stücke.",
                erklärung: "\(x) \(art.rawValue) \(rechts) ergibt \(z). Der Bruch ist \(roh.text).",
                ziel: .zahl(z), blick: .zähler(x, y, art, n)))
        case .mal, .geteilt:
            let faktor = art == .geteilt ? Bruch(b.nenner, b.zähler) : b
            if art == .geteilt {
                weg.append(Schritt(titel: "Den zweiten Bruch umdrehen",
                    frage: "Was ist der gekürzte Kehrwert von \(b.text)?",
                    tipp: "Vertausche Zähler und Nenner. Das Vorzeichen bleibt. Beim Malnehmen muss zusammen 1 entstehen.",
                    erklärung: "Gesucht ist die Zahl in ? × \(b.text) = \(a.text). Multipliziere beide Seiten mit \(faktor.gekürzt.text). Links wird \(b.text) × \(faktor.gekürzt.text) zu 1. So bleibt dort nur die gesuchte Zahl.",
                    ziel: .bruch(faktor.gekürzt), blick: .kehrwert(b)))
            }
            let zweiter = art == .geteilt ? faktor.gekürzt : faktor
            let n = a.nenner * zweiter.nenner
            let z = a.zähler * zweiter.zähler
            roh = Bruch(z, n)
            weg.append(Schritt(titel: "Nenner mal Nenner",
                frage: "Rechne \(a.text) × \(zweiter.text). Wie viel ist \(a.nenner) × \(zweiter.nenner)?",
                tipp: "Zerlege jedes der \(a.nenner) Stücke nochmals in \(zweiter.nenner) gleiche Teile. Eine ganze Zahl hat den Nenner 1.",
                erklärung: "Das Ganze besteht nun aus \(n) gleich grossen Teilen.",
                ziel: .zahl(n), blick: .produkt(a.nenner, zweiter.nenner, oben: false)))
            weg.append(Schritt(titel: "Zähler mal Zähler",
                frage: "Wie viel ist \(a.zähler) × \(zweiter.zähler)?",
                tipp: "Multipliziere die beiden oberen Zahlen. Ist eine davon null, ergibt das null. Sonst wird das Ergebnis bei genau einem Minus negativ.",
                erklärung: "Über dem Nenner \(n) steht \(z). Das ergibt \(roh.text).", ziel: .zahl(z),
                blick: .produkt(a.zähler, zweiter.zähler, oben: true)))
        }
        let wert = roh.gekürzt
        if roh != wert {
            let teiler = Bruch.ggt(roh.zähler, roh.nenner)
            weg.append(Schritt(titel: "Kürzen", frage: "Wie schreibst du \(roh.text) vollständig gekürzt?",
                tipp: "Teile die obere und die untere Zahl jeweils durch \(teiler).",
                erklärung: "\(roh.text) = \(wert.text). Die Stücke sind zusammengefasst. Der Wert bleibt gleich.",
                ziel: .bruch(wert), blick: .kürzen(roh)))
        }
        return (weg, wert)
    }

    /// Liest die ganze Eingabe. Kein Überspringen fremder Wörter,
    /// mehrdeutiger Zahlengruppen, zusätzlicher Operationen oder Restzeichen.
    /// Erst nach der normalen Längen- und Formprüfung aufrufen.
    static func lesbareZahl(_ text: String) -> Bruch? {
        guard text.utf8.count <= 64 else { return nil }
        var leser = Leser(text)
        guard let zahl = try? leser.bruch(grenze: 99_999, nenner: 99_999), leser.ende else { return nil }
        return zahl
    }

    /// Nur für den vollständig als Zahlenvergleich erkennbaren Auftrag.
    /// Namen, Zusätze und Fragen mit Begriffen behalten ihre eigene Behandlung.
    public static func vergleichsfehler(_ text: String) -> Fehler? {
        guard text.utf8.count <= 160, Lernsuche.schreibschutz([text]) == nil,
              text.contains(where: { "/⁄∕½⅓⅔¼¾⅕⅖⅗⅘⅙⅚⅛⅜⅝⅞".contains($0) }),
              text.range(of: #"(?i)^\s*vergleiche\s+[-−0-9/⁄∕½⅓⅔¼¾⅕⅖⅗⅘⅙⅚⅛⅜⅝⅞\s]+(?:und|mit|oder)\s+[-−0-9/⁄∕½⅓⅔¼¾⅕⅖⅗⅘⅙⅚⅛⅜⅝⅞\s]+\??\s*$"#,
                         options: .regularExpression) != nil else { return nil }
        do { _ = try Self(text); return nil }
        catch { return error }
    }

    /// Nur ein einzelnes Bruchzeichen auflösen. Bei «1½» würde ein
    /// Ersetzen mitten im Text aus einer gemischten Zahl 11/2 machen.
    static func einzelbruch(_ text: String) -> String {
        if text.count == 1, let zeichen = text.first, let (a, b) = Leser.kurz[zeichen] {
            return String(a) + "/" + String(b)
        }
        return text.replacingOccurrences(of: "⁄", with: "/").replacingOccurrences(of: "∕", with: "/")
    }

    private struct Leser {
        private var rest: ArraySlice<Character>
        private(set) var anzahlBrüche = 0
        init(_ text: String) { rest = Array(text)[...] }
        var ende: Bool { rest.allSatisfy(\.isWhitespace) }
        mutating func nimm(_ zeichen: Character) -> Bool {
            while rest.first?.isWhitespace == true { rest.removeFirst() }
            guard rest.first == zeichen else { return false }
            rest.removeFirst()
            return true
        }

        mutating func operation(vergleich: Bool) throws(Fehler) -> Rechenart {
            if nimm("+") { return .plus }
            if nimm("−") || nimm("-") { return .minus }
            if nimm("×") || nimm("*") || nimm("·") || nimm("x") { return .mal }
            if nimm("÷") || nimm(":") { return .geteilt }
            if nimm("<") || nimm("=") || nimm(">") || nimm("?") { return .vergleichen }
            if vergleich && rest.starts(with: "mit") && rest.dropFirst(3).first?.isWhitespace == true {
                rest = rest.dropFirst(3)
                return .vergleichen
            }
            if rest.starts(with: "oder") { rest = rest.dropFirst(4); return .vergleichen }
            if rest.starts(with: "und") { rest = rest.dropFirst(3); return .vergleichen }
            throw .schreibweise
        }

        mutating func bruch(grenze: Int = 99, nenner: Int = 24) throws(Fehler) -> Bruch {
            let vorzeichen = nimm("−") || nimm("-") ? -1 : 1
            while rest.first?.isWhitespace == true { rest.removeFirst() }
            if let c = rest.first, let wert = Self.kurz[c] {
                rest.removeFirst()
                anzahlBrüche += 1
                return Bruch(vorzeichen * wert.0, wert.1)
            }
            let z = try zahl(grenze)
            guard nimm("/") || nimm("⁄") || nimm("∕") else { return Bruch(vorzeichen * z, 1) }
            anzahlBrüche += 1
            let n = try zahl(nenner)
            if n == 0 { throw .nennerNull }
            return Bruch(vorzeichen * z, n)
        }

        private mutating func zahl(_ grenze: Int) throws(Fehler) -> Int {
            while rest.first?.isWhitespace == true { rest.removeFirst() }
            let ziffern = rest.prefix { $0.isASCII && $0.isNumber }
            guard !ziffern.isEmpty else { throw .schreibweise }
            guard ziffern.count <= 5, let zahl = Int(String(ziffern)), zahl <= grenze else { throw .zuGross }
            rest = rest.dropFirst(ziffern.count)
            return zahl
        }

        static let kurz: [Character: (Int, Int)] = [
            "½": (1, 2), "⅓": (1, 3), "⅔": (2, 3), "¼": (1, 4), "¾": (3, 4),
            "⅕": (1, 5), "⅖": (2, 5), "⅗": (3, 5), "⅘": (4, 5), "⅙": (1, 6), "⅚": (5, 6),
            "⅛": (1, 8), "⅜": (3, 8), "⅝": (5, 8), "⅞": (7, 8)
        ]
    }
}
