import Foundation

/// Kurze Hausaufgaben mit selbst gewählten Teilschritten. Der Baum bleibt
/// lokal. Ein geprüfter Wert trifft keine Aussage über den Weg zum Ergebnis.
public struct Rechenschritte: Equatable, Sendable {
    public enum Fehler: Error, Equatable, Sendable {
        case umfang, form, zahl, zuGross, null, genauigkeit, bruch

        public var text: String {
            switch self {
            case .bruch: "Meinst du einen Bruch? Öffne dafür die Bruchwerkstatt. Zum Teilen verwende hier ÷ oder den Doppelpunkt."
            case .umfang: "Schreibe höchstens acht Rechenzeichen und vier Klammern ineinander. Teile eine längere Rechnung auf."
            case .form: "Schau auf die Zeichen und Klammern. Schreibe zum Beispiel (2 + 3) × 4. Lass Wörter und das Gleichheitszeichen weg. Setze negative Zahlen nach einem Zeichen in Klammern."
            case .zahl: "Schreibe bis zu sechs Ziffern vor und sechs nach dem Komma. Auch ein Punkt geht als Komma. Gruppiere Tausender wie in 1'234."
            case .zuGross: "Ein Schritt wird zu gross. Ich kann hier bis zu zwölf Ziffern vor dem Komma vergleichen."
            case .null: "Du teilst in einem Schritt durch null. Das geht nicht. Prüfe den Teil nach dem Geteiltzeichen."
            case .genauigkeit: "Ein Schritt braucht mehr als sechs Nachkommastellen. Ich runde hier nicht. Versuche es bei Brüchen mit der Bruchwerkstatt."
            }
        }
    }

    public struct Teil: Equatable, Identifiable, Sendable {
        public let id: Int
        fileprivate let links, rechts, wert: Int128
        fileprivate let art: Zeichen

        public var aufgabe: String {
            inKlammern(links) + " " + art.rawValue + " " + inKlammern(rechts)
        }
        public var ergebnis: String { darstellen(wert) }
        public func prüfen(_ text: String) -> Bool? { eingabe(text).map { $0 == wert } }

        public var tipp: String {
            switch art {
            case .plus: "Schreibe die Zahlen untereinander. Die Einer stehen unter den Einern und die Kommas unter den Kommas."
            case .minus: "Achte auf die Reihenfolge. Bei welcher Zahl beginnst du? Wird die Zahl grösser oder kleiner?"
            case .mal: "Zerlege einen Faktor in zwei einfachere Zahlen. Multipliziere beide Teile mit dem anderen Faktor und zähle die Ergebnisse zusammen."
            case .teilen: "Prüfe deine Idee rückwärts. Mit der zweiten Zahl malgenommen muss sie die erste Zahl ergeben."
            }
        }

        public var probe: String {
            let a = inKlammern(links), b = inKlammern(rechts)
            switch art {
            case .plus: return "□ − \(b) = \(a)"
            case .minus: return "□ + \(b) = \(a)"
            case .mal where rechts != 0: return "□ ÷ \(b) = \(a)"
            case .mal where links != 0: return "□ ÷ \(a) = \(b)"
            case .mal: return "Stell dir leere Schachteln vor. Wie viel ist darin?"
            case .teilen: return "□ × \(b) = \(a)"
            }
        }

        public func rückmeldung(_ text: String) -> String {
            Rechenschritte.hinweis(text, ziel: wert, sonst: "Dieser Wert passt noch nicht. Prüfe das Rechenzeichen und beide Zahlen.")
        }
    }

    /// Millionstel. Die Grenze pro Wert liegt unter 10^18. Damit liegt
    /// auch das grösste unskalierte Produkt unter 10^36 und passt in Int128.
    private static let eins: Int128 = 1_000_000
    private static let grenze: Int128 = 1_000_000_000_000_000_000
    private static let räume = Set(" \u{00A0}\u{202F}\u{2009}")
    private static let trenner = räume.union(["'", "’"])
    private let baum: Ausdruck

    public var aufgabe: String { baum.text }
    public var ergebnis: String { Self.darstellen(baum.wert) }
    public var teile: [Teil] { baum.teile }
    public var anzahl: Int { baum.anzahl }
    public var fertig: Bool { anzahl == 0 }

    public init?(_ text: String) {
        guard let wert = try? Self.lesen(text) else { return nil }
        self = wert
    }

    public static func lesen(_ text: String) throws(Fehler) -> Self {
        try lesen(text, stellen: 6)
    }

    private init(_ ausdruck: Ausdruck) { baum = ausdruck }

    private static func lesen(_ text: String, stellen: Int) throws(Fehler) -> Self {
        guard text.utf8.count <= 320, text.count <= 160 else { throw .umfang }
        guard !text.contains("/") else { throw .bruch }
        var parser = Leser(s: Array(text), stellen: stellen)
        let baum = try parser.ausdruck(ab: 1, tiefe: 0, vorzeichen: true)
        guard parser.fertig, baum.anzahl > 0 else { throw .form }
        return Self(baum)
    }

    /// Die eigene Teilrechnung muss in dieser Reihenfolge im aktuellen
    /// Baum vorkommen. Bei identischen Teilen entscheidet die Position.
    public func passend(_ text: String) -> [Teil] {
        guard let neu = try? Self.lesen(text, stellen: 12), neu.anzahl == 1,
              let paar = neu.teile.first else { return [] }
        return teile.filter { $0.links == paar.links && $0.rechts == paar.rechts && $0.art == paar.art }
    }

    /// Nummer im momentan sichtbaren Ausdruck. Nach dem Zusammenfassen
    /// einer Klammer sind die ursprünglichen Zeichen links davon entfallen.
    public func position(_ teil: Teil) -> Int? {
        guard teile.contains(teil), let i = baum.zeichen.firstIndex(of: teil.id) else { return nil }
        return i + 1
    }

    public func ersetzen(_ teil: Teil, durch text: String) -> Self? {
        guard teile.contains(teil), teil.prüfen(text) == true else { return nil }
        return Self(baum.ersetzen(teil.id))
    }

    public func prüfen(_ text: String) -> Bool? { Self.eingabe(text).map { $0 == baum.wert } }

    public func rückmeldung(_ text: String) -> String {
        Self.hinweis(text, ziel: baum.wert, sonst: "Das passt noch nicht. Prüfe zuerst die Klammern und danach die Reihenfolge der Zeichen.")
    }

    private static func hinweis(_ text: String, ziel: Int128, sonst: String) -> String {
        guard let wert = eingabe(text) else {
            return "Ich kann das nicht sicher lesen. Schreibe eine Zahl mit bis zu zwölf Stellen vor und sechs nach dem Komma. Verwende für Tausender ein Zeichen wie in 1'234."
        }
        if wert == ziel { return "Der Zahlenwert stimmt." }
        if wert == -ziel { return "Der Betrag passt. Prüfe noch das Vorzeichen." }
        if wert * 10 == ziel || ziel * 10 == wert {
            return "Das passt noch nicht. Schau dir die Einerstelle und die Position des Kommas an."
        }
        return sonst
    }

    public var regel: String {
        "Rechne zuerst innerhalb der Klammern. Auf jeder Ebene kommen Mal und Geteilt vor Plus und Minus. Bei gleich starken Zeichen in einer Reihe gehst du von links nach rechts."
    }

    /// Vollständiger Beispielweg nur auf ausdrücklichen Wunsch. Jeder
    /// angezeigte Schritt wird über denselben exakten Vergleich gekürzt.
    public var beispiel: [String] {
        var aktuell = self
        var liste = [String]()
        while let teil = aktuell.teile.first, let neu = aktuell.ersetzen(teil, durch: teil.ergebnis) {
            liste.append(teil.aufgabe + " = " + teil.ergebnis)
            aktuell = neu
        }
        return liste
    }

    /// Dieselbe Struktur nach Möglichkeit mit geänderten Zahlen. Auch
    /// die Variante wird vollständig gelesen, ohne Rundung oder Division
    /// durch null. Die festen Ausweichbeispiele haben verschiedene Werte.
    public var übung: Self? {
        for stelle in 0...anzahl {
            for änderung in [Self.eins, -Self.eins, Self.eins * 2, Self.eins / 10] {
                let vorschlag = baum.variante(stelle, änderung)
                if let neu = Self(vorschlag), neu.baum.wert != baum.wert { return neu }
            }
        }
        for fall in ["(12 + 3) ÷ 5", "2 × (4,5 + 1)"] {
            if let neu = Self(fall), neu.baum.wert != baum.wert { return neu }
        }
        return nil
    }

    private static func darstellen(_ wert: Int128) -> String {
        let ganz = Zahlenhilfe.schreiben(Int(abs(wert) / eins))
        let vorzeichen = wert < 0 ? "−" : ""
        let rest = abs(wert) % eins
        guard rest != 0 else { return vorzeichen + ganz }
        var stellen = String(String(eins + rest).dropFirst())
        while stellen.last == "0" { stellen.removeLast() }
        return vorzeichen + ganz + "," + stellen
    }

    private static func inKlammern(_ wert: Int128) -> String {
        wert < 0 ? "(" + darstellen(wert) + ")" : darstellen(wert)
    }

    private static func eingabe(_ text: String) -> Int128? {
        guard text.utf8.count <= 96 else { return nil }
        var s = Array(text)[...]
        while let c = s.first, räume.contains(c) { s = s.dropFirst() }
        while let c = s.last, räume.contains(c) { s = s.dropLast() }
        let negativ = s.first == "−" || s.first == "-"
        if negativ || s.first == "+" { s = s.dropFirst() }
        guard let wert = zahl(s, stellen: 12) else { return nil }
        return negativ ? -wert : wert
    }

    private static func zahl(_ s: ArraySlice<Character>, stellen: Int) -> Int128? {
        let teile = s.split(omittingEmptySubsequences: false) { $0 == "." || $0 == "," }
        guard teile.count == 1 || teile.count == 2 else { return nil }
        let gruppen = teile[0].split(omittingEmptySubsequences: false) { trenner.contains($0) }
        guard let erste = gruppen.first, !erste.isEmpty,
              gruppen.count == 1 || (erste.first != "0" && erste.count <= 3 && gruppen.dropFirst().allSatisfy({ $0.count == 3 }))
        else { return nil }
        let ganz = String(gruppen.joined())
        guard ganz.utf8.count <= stellen, ganz.utf8.allSatisfy({ (48...57).contains($0) }),
              let z = Int128(ganz) else { return nil }
        if teile.count == 1 { return z * eins }
        let nach = String(teile[1])
        guard (1...6).contains(nach.utf8.count), nach.utf8.allSatisfy({ (48...57).contains($0) }),
              let n = Int128(nach + String(repeating: "0", count: 6 - nach.utf8.count)) else { return nil }
        return z * eins + n
    }

    fileprivate enum Zeichen: String, Equatable, Sendable {
        case plus = "+", minus = "−", mal = "×", teilen = "÷"

        init?(_ c: Character) {
            switch c {
            case "+": self = .plus
            case "-", "−": self = .minus
            case "*", "·", "×", "x", "X": self = .mal
            case ":", "÷": self = .teilen
            default: return nil
            }
        }
        var rang: Int { self == .plus || self == .minus ? 1 : 2 }

        func rechne(_ a: Int128, _ b: Int128) throws(Fehler) -> Int128 {
            let wert: Int128
            switch self {
            case .plus: wert = a + b
            case .minus: wert = a - b
            case .mal:
                let ganz = a * b
                guard ganz % eins == 0 else { throw .genauigkeit }
                wert = ganz / eins
            case .teilen:
                guard b != 0 else { throw .null }
                let ganz = a * eins
                guard ganz % b == 0 else { throw .genauigkeit }
                wert = ganz / b
            }
            guard abs(wert) < grenze else { throw .zuGross }
            return wert
        }
    }

    private indirect enum Ausdruck: Equatable, Sendable {
        case zahl(Int128)
        case klammer(Ausdruck)
        case paar(Int, Zeichen, Ausdruck, Ausdruck, Int128)

        var wert: Int128 {
            switch self {
            case .zahl(let z), .paar(_, _, _, _, let z): z
            case .klammer(let a): a.wert
            }
        }
        var anzahl: Int {
            switch self {
            case .zahl: 0
            case .klammer(let a): a.anzahl
            case .paar(_, _, let l, let r, _): l.anzahl + 1 + r.anzahl
            }
        }
        var zeichen: [Int] {
            switch self {
            case .zahl: []
            case .klammer(let a): a.zeichen
            case .paar(let id, _, let l, let r, _): l.zeichen + [id] + r.zeichen
            }
        }
        var text: String { variante(-1, 0) }

        func variante(_ stelle: Int, _ änderung: Int128) -> String {
            switch self {
            case .zahl(let n):
                return inKlammern(stelle == 0 ? n + änderung : n)
            case .klammer(let a):
                return "(" + a.variante(stelle, änderung) + ")"
            case .paar(_, let op, let l, let r, _):
                let links = l.variante(stelle, änderung)
                let rechts = r.variante(stelle - l.anzahl - 1, änderung)
                return links + " " + op.rawValue + " " + rechts
            }
        }

        var teile: [Teil] {
            switch self {
            case .zahl: []
            case .klammer(let a): a.teile
            case .paar(let id, let op, .zahl(let l), .zahl(let r), let z):
                [Teil(id: id, links: l, rechts: r, wert: z, art: op)]
            case .paar(_, _, let l, let r, _): l.teile + r.teile
            }
        }

        func ersetzen(_ id: Int) -> Ausdruck {
            switch self {
            case .zahl: return self
            case .klammer(let a):
                let neu = a.ersetzen(id)
                if case .zahl = neu { return neu }
                return .klammer(neu)
            case .paar(let nummer, let op, let l, let r, let z):
                if nummer == id { return .zahl(z) }
                return .paar(nummer, op, l.ersetzen(id), r.ersetzen(id), z)
            }
        }
    }

    private struct Leser {
        let s: [Character]
        let stellen: Int
        var position = 0
        var nummer = 0
        var fertig: Bool { position == s.count }
        var zeichen: Character? { fertig ? nil : s[position] }

        mutating func weiter() {
            while let c = zeichen, räume.contains(c) { position += 1 }
        }

        mutating func ausdruck(ab rang: Int, tiefe: Int, vorzeichen: Bool) throws(Fehler) -> Ausdruck {
            var links = try wert(tiefe, vorzeichen)
            weiter()
            while let c = zeichen, let op = Zeichen(c), op.rang >= rang {
                nummer += 1
                guard nummer <= 8 else { throw .umfang }
                let id = nummer
                position += 1
                let rechts = try ausdruck(ab: op.rang + 1, tiefe: tiefe, vorzeichen: false)
                let z = try op.rechne(links.wert, rechts.wert)
                links = .paar(id, op, links, rechts, z)
                weiter()
            }
            return links
        }

        mutating func wert(_ tiefe: Int, _ vorzeichen: Bool) throws(Fehler) -> Ausdruck {
            weiter()
            if zeichen == "(" {
                guard tiefe < 4 else { throw .umfang }
                position += 1
                let a = try ausdruck(ab: 1, tiefe: tiefe + 1, vorzeichen: true)
                guard zeichen == ")" else { throw .form }
                position += 1
                if case .zahl = a { return a }
                return .klammer(a)
            }
            let negativ = zeichen == "-" || zeichen == "−"
            if vorzeichen && (negativ || zeichen == "+") { position += 1 }
            let start = position
            while let c = zeichen, Zeichen(c) == nil, c != "(", c != ")" { position += 1 }
            var ende = position
            while ende > start && räume.contains(s[ende - 1]) { ende -= 1 }
            guard start < ende else { throw .form }
            guard let n = zahl(s[start..<ende], stellen: stellen) else { throw .zahl }
            return .zahl(negativ ? -n : n)
        }
    }
}
