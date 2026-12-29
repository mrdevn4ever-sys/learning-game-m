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

/// Eine Lücke auf einer von zwei Seiten. Nur für das eigene Probieren,
/// ohne Eintrag im Lernstand. Der ursprüngliche Fragetext wird nicht behalten.
public struct Rechenwaage: Sendable, Equatable {
    private struct Seite: Sendable, Equatable {
        let erste: Int?
        let zeichen: Character?
        let zweite: Int?

        var offen: Bool { erste == nil || (zeichen != nil && zweite == nil) }

        init?(_ roh: Substring) {
            let teile = roh.split(omittingEmptySubsequences: false) { "+-−".contains($0) }
            guard (1...2).contains(teile.count) else { return nil }
            var zahlen: [Int?] = []
            for teil in teile {
                let text = teil.trimmingCharacters(in: .whitespacesAndNewlines)
                if ["?", "_", "□"].contains(text) {
                    zahlen.append(nil)
                } else {
                    guard let n = Rechenwaage.zahl(text, stellen: 3) else { return nil }
                    zahlen.append(n)
                }
            }
            guard zahlen.compactMap({ $0 }).count >= zahlen.count - 1 else { return nil }
            erste = zahlen[0]
            zeichen = zahlen.count == 1 ? nil : (roh.contains("+") ? "+" : "−")
            zweite = zahlen.count == 2 ? zahlen[1] : nil
        }

        func text(_ zahl: Int? = nil) -> String {
            let a = (erste ?? zahl).map(String.init) ?? "□"
            guard let zeichen else { return a }
            let b = (zweite ?? zahl).map(String.init) ?? "□"
            return "\(a) \(zeichen) \(b)"
        }

        func wert(_ zahl: Int) -> Int {
            let a = erste ?? zahl, b = zweite ?? zahl
            guard let zeichen else { return a }
            return zeichen == "+" ? a + b : a - b
        }
    }

    public struct Probe: Sendable, Equatable {
        public let links, rechts: Int
        public let eingesetzt, meldung: String
        public var stimmt: Bool { links == rechts }
    }

    private let links, rechts: Seite
    private var fest: Seite { links.offen ? rechts : links }
    private var offen: Seite { links.offen ? links : rechts }
    private var ziel: Int { fest.wert(0) }
    private var abziehen: Bool { offen.zeichen == "−" && offen.zweite == nil }
    private var lösung: Int { abziehen ? offen.wert(0) - ziel : ziel - offen.wert(0) }

    public var aufgabe: String { links.text() + " = " + rechts.text() }
    public var ansage: String { Lernansage.rechnung(aufgabe) }
    public static let format = "Schreibe auf jede Seite eine Zahl oder eine Rechnung mit Plus oder Minus. Setze ein Fragezeichen für genau eine Zahl, zum Beispiel 8 + 4 = ? + 5. Nimm Zahlen bis 999 und insgesamt höchstens sieben Ziffern. Für die Lücke und den Wert jeder Seite geht null oder mehr."

    private static func zahl(_ s: String, stellen: Int) -> Int? {
        guard (1...stellen).contains(s.utf8.count), s.utf8.allSatisfy({ (48...57).contains($0) }) else { return nil }
        return Int(s)
    }

    public init?(_ text: String) {
        guard text.utf8.count <= 96, text.contains("="), Lernsuche.schreibschutz([text]) == nil else { return nil }
        let seiten = text.split(separator: "=", omittingEmptySubsequences: false)
        guard seiten.count == 2, let l = Seite(seiten[0]), let r = Seite(seiten[1]),
              l.offen != r.offen, l.zeichen != nil || r.zeichen != nil else { return nil }
        self.links = l
        self.rechts = r
        guard ziel >= 0, lösung >= 0 else { return nil }
    }

    public var blick: String {
        let wort = links.offen ? "rechts" : "links"
        if offen.zeichen == nil {
            return "Rechne zuerst \(wort). Das Gleichheitszeichen sagt, dass auf beiden Seiten gleich viel steht."
        }
        if abziehen {
            return "Beginne \(wort), auf der Seite ohne Lücke. Wie viel soll nach dem Wegnehmen auf der anderen Seite übrig sein?"
        }
        return "Beginne \(wort), auf der Seite ohne Lücke. Der gleiche Wert muss auch auf der anderen Seite herauskommen. Was passiert dort mit der Zahl in der Lücke?"
    }

    public var schritt: String {
        let start = fest.zeichen == nil ? "Eine Seite zeigt \(ziel)." : "\(fest.text()) = \(ziel)."
        if let a = offen.erste, abziehen {
            return "\(start) Von \(a) soll \(ziel) übrig bleiben. Wie viel nimmst du weg?"
        }
        if let b = offen.zweite, offen.zeichen == "−" {
            return "\(start) Nach dem Wegnehmen von \(b) bleiben \(ziel). Gehe den Schritt rückwärts."
        }
        if let a = offen.erste ?? offen.zweite {
            return "\(start) Du hast schon \(a). Wie viel fehlt bis \(ziel)?"
        }
        return "Rechne \(fest.text()). Setze dein Ergebnis auf der anderen Seite ein und vergleiche."
    }

    public var beispiel: String {
        let weg: String
        if let a = offen.erste, abziehen {
            weg = "\(a) − \(ziel) = \(lösung). So viel nehme ich weg."
        } else if let b = offen.zweite, offen.zeichen == "−" {
            weg = "\(ziel) + \(b) = \(lösung). So viel war es am Anfang."
        } else if let a = offen.erste ?? offen.zweite {
            weg = "\(ziel) − \(a) = \(lösung). So viel ergänze ich."
        } else {
            weg = "Ich setze \(ziel) in die Lücke."
        }
        return "\(weg) Meine Probe ergibt \(links.text(lösung)) = \(rechts.text(lösung)). Auf beiden Seiten erhalte ich \(ziel)."
    }

    public func prüfen(_ eingabe: String) -> Probe? {
        guard eingabe.utf8.count <= 32, eingabe.filter(\.isNumber).count <= 4,
              let n = Zahlenhilfe.zahl(eingabe, vorzeichen: false) else { return nil }
        let l = links.wert(n), r = rechts.wert(n)
        let seite = links.offen ? "links" : "rechts"
        let meldung: String
        if l == r {
            meldung = "Mit \(n) passt es. Auf beiden Seiten erhältst du \(l)."
        } else if offen.zeichen != nil && n == ziel {
            meldung = "\(n) ist der Wert der ganzen Seite ohne Lücke. Rechne auch \(seite) mit der eingesetzten Zahl weiter. Was verändert sich?"
        } else if abziehen {
            meldung = n > lösung ? "Du nimmst \(seite) zu viel weg. Versuche eine kleinere Zahl." :
                "Du nimmst \(seite) zu wenig weg. Versuche eine grössere Zahl."
        } else {
            meldung = n > lösung ? "Der Wert \(seite) ist zu gross. Versuche eine kleinere Zahl." :
                "Der Wert \(seite) ist zu klein. Versuche eine grössere Zahl."
        }
        // Bei einer ungleichen Probe kein falsches Gleichheitszeichen anzeigen oder vorlesen.
        let vergleich = links.text(n) + (l == r ? " = " : " ≠ ") + rechts.text(n)
        return Probe(links: l, rechts: r, eingesetzt: vergleich, meldung: meldung)
    }

    /// Das nächste Blatt dreht die Seiten und braucht eine andere Zahl.
    /// Auch an den Grenzen bleiben die neuen Ausdrücke von Hand eingebbar.
    public var nächste: Self {
        let wert = ziel >= 995 ? 993 : max(6, ziel + 1)
        let teilen = wert > 20 ? 7 : 3
        let bekannt = "\(wert - teilen) + \(teilen)"
        let teil = lösung == wert - 2 ? 3 : 2
        let lücke: String
        if abziehen {
            let mehr = lösung == 2 ? 3 : 2
            lücke = "\(wert + mehr) − □"
        } else if offen.zeichen == "−" {
            let weg = lösung == wert + 2 ? 3 : 2
            lücke = "□ − \(weg)"
        } else {
            lücke = offen.erste == nil ? "\(teil) + □" : "□ + \(teil)"
        }
        return Self(links.offen ? "\(bekannt) = \(lücke)" : "\(lücke) = \(bekannt)") ?? Self.einstieg
    }

    public static let einstieg = Rechenwaage("8 + 4 = □ + 5")!
}
