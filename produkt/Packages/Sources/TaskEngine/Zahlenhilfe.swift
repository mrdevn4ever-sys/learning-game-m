import Foundation

/// Flüchtige Hilfe zu einer selbst eingegebenen Rechnung. Ein passendes
/// Zwischenergebnis belegt genau diese Gleichung. Kein Eintrag im Lernheft.
public struct Zahlenhilfe: Equatable, Sendable {
    public enum Art: String, Sendable {
        case plus = "+", minus = "−", mal = "×", teilen = "÷"
    }
    public enum Weg: String, Sendable {
        case runden, ergänzen, zerlegen, selbst, gruppen, direkt
    }
    public enum Hinweis: String, Sendable {
        case eingabe, stellenwert, auftrag, rechnen
    }

    public let a, b: Int
    public let art: Art

    public static func schreiben(_ n: Int) -> String {
        let ziffern = String(n.magnitude)
        var s = n < 0 ? "−" : ""
        for (i, z) in ziffern.enumerated() {
            if i > 0 && (ziffern.count - i) % 3 == 0 { s.append("'") }
            s.append(z)
        }
        return s
    }

    /// Nur vollständige Dreiergruppen. «1 2», Dezimalpunkte, beliebige
    /// Satzzeichen und verdeckte Zeichen werden nie stillschweigend entfernt.
    static func zahl(_ roh: String, vorzeichen: Bool) -> Int? {
        guard roh.utf8.count <= 48 else { return nil }
        var text = roh.trimmingCharacters(in: .whitespaces)
        let negativ = text.first == "-" || text.first == "−"
        if vorzeichen && (negativ || text.first == "+") { text.removeFirst() }
        let trennung: Set<Character> = ["'", "’", " ", "\u{00a0}", "\u{202f}", "\u{2009}"]
        let teile = text.split(omittingEmptySubsequences: false) { trennung.contains($0) }
        guard let erstes = teile.first, !erstes.isEmpty,
              teile.count == 1 || (erstes.count <= 3 && teile.dropFirst().allSatisfy { $0.count == 3 }) else { return nil }
        let ziffern = teile.joined()
        // Das Antwortblatt hat bis zu 15 Felder für Ziffern. Führende
        // Nullen ändern den Wert nicht. Operanden behalten ihre Grenze.
        guard ziffern.utf8.count <= (vorzeichen ? 15 : 12),
              ziffern.drop(while: { $0 == "0" }).utf8.count <= 12,
              ziffern.utf8.allSatisfy({ (48...57).contains($0) }),
              let wert = Int(ziffern) else { return nil }
        return negativ ? -wert : wert
    }

    /// Maximal sechs Stellen pro Operand. Auch das grösste Produkt passt
    /// vollständig in zwölf Stellen. Für Brüche gibt es die Bruchwerkstatt.
    public init?(_ text: String) {
        guard text.utf8.count <= 80 else { return nil }
        let s = text.trimmingCharacters(in: .whitespaces)
        let ops: [Character: Art] = ["+": .plus, "-": .minus, "−": .minus, "×": .mal,
                                     "x": .mal, "X": .mal, "*": .mal, "·": .mal,
                                     "÷": .teilen, ":": .teilen, "/": .teilen]
        let zeichen = s.indices.filter { ops[s[$0]] != nil }
        guard zeichen.count == 1, let i = zeichen.first, let art = ops[s[i]],
              let a = Self.zahl(String(s[..<i]), vorzeichen: false),
              let b = Self.zahl(String(s[s.index(after: i)...]), vorzeichen: false),
              (0...999_999).contains(a), (0...999_999).contains(b),
              art != .teilen || b > 0 else { return nil }
        // «3 200/400» kann auch drei Ganze und 200 Vierhundertstel
        // bedeuten. Nur der Abstand direkt am Schrägstrich ist eindeutig.
        if s[i] == "/" {
            let links = s[..<i].trimmingCharacters(in: .whitespaces)
            guard !links.contains(where: \.isWhitespace) else { return nil }
        }
        self.init(a, art, b)
    }

    private init(_ a: Int, _ art: Art, _ b: Int) {
        self.a = a
        self.b = b
        self.art = art
    }

    public var aufgabe: String { ausdruck(a, art, b) }
    private var wert: Int {
        switch art {
        case .plus: a + b
        case .minus: a - b
        case .mal: a * b
        case .teilen: a / b
        }
    }

    public var ergebnis: String {
        Self.schreiben(wert) + (art == .teilen ? " Rest " + Self.schreiben(a % b) : "")
    }
    public var kontrolle: String {
        switch art {
        case .plus: ausdruck(wert, .minus, b) + " = " + Self.schreiben(a)
        case .minus: ausdruck(wert, .plus, b) + " = " + Self.schreiben(a)
        case .mal where b != 0: ausdruck(wert, .teilen, b) + " = " + Self.schreiben(a)
        case .mal: ausdruck(b, .mal, a) + " = 0"
        case .teilen: ausdruck(wert, .mal, b) + " + " + Self.schreiben(a % b) + " = " + Self.schreiben(a)
        }
    }

    private var rund: Int? {
        guard [.plus, .minus].contains(art), b > 1 else { return nil }
        for schritt in [100_000, 10_000, 1_000, 100, 10] {
            let ziel = ((b + schritt - 1) / schritt) * schritt
            let abstand = ziel - b
            if abstand > 0 && abstand <= max(4, schritt / 4) && ziel <= b * 2 { return ziel }
        }
        return nil
    }
    private var sprung: Int? {
        guard art == .minus, a - b >= 2 else { return nil }
        for schritt in [100_000, 10_000, 1_000, 100, 10] {
            let ziel = (b / schritt + 1) * schritt
            if ziel < a { return ziel }
        }
        return b + (a - b) / 2
    }

    public var wege: [Weg] {
        var w = [Weg]()
        if art == .minus && a >= b && (a - b <= 20 || a - b <= a / 10) { w.append(.ergänzen) }
        if rund != nil && (art == .plus || a < b || a >= (rund ?? b)) { w.append(.runden) }
        if art == .teilen { w.append(.gruppen) }
        if art != .teilen && b > 1 { w.append(.zerlegen) }
        if sprung != nil && !w.contains(.ergänzen) { w.append(.ergänzen) }
        if art != .teilen || a >= b { w.append(.selbst) }
        w.append(.direkt)
        return w
    }

    public func titel(_ weg: Weg) -> String {
        switch weg {
        case .runden: "Erst mit \(Self.schreiben(rund ?? b)) rechnen"
        case .ergänzen: "Vom kleineren Wert aus ergänzen"
        case .zerlegen: art == .mal ? "Ein Punktefeld aufteilen" : "In Teile zerlegen"
        case .selbst: art == .teilen ? "Eigene Anzahl Gruppen wählen" : "Meinen ersten Teil wählen"
        case .gruppen: "Ganze Gruppen bilden"
        case .direkt: "Ich habe schon ein Ergebnis"
        }
    }

    public func beschreibung(_ weg: Weg) -> String {
        switch weg {
        case .runden:
            "Die zweite Zahl liegt nahe an einer runden Zahl. Gleiche den Unterschied im nächsten Schritt aus."
        case .ergänzen:
            sprung == nil ? "Suche, wie viel von der zweiten Zahl bis zur ersten fehlt." :
                "Die Differenz ist die Länge des Wegs zwischen beiden Zahlen. Mache zwei Sprünge."
        case .zerlegen:
            art == .mal ? "Verteile die Spalten auf zwei Felder. Die Zahl der Reihen bleibt gleich." :
                "Rechne mit einem Teil der zweiten Zahl. Danach nimmst du den Rest."
        case .selbst:
            art == .teilen ? "Wie viele ganze Gruppen mit je \(Self.schreiben(b)) willst du zuerst wegnehmen?" :
                "Wie viel von \(Self.schreiben(b)) nimmst du zuerst? Du kannst auch mehr nehmen und danach ausgleichen."
        case .gruppen: "Zähle ganze Gruppen. Prüfe danach, wie viele Dinge übrig bleiben."
        case .direkt: "Prüfe dein Ergebnis und vergleiche es mit der Gegenrechnung. Dein Weg bleibt offen."
        }
    }

    public struct Probe: Equatable, Sendable {
        public let art: Hinweis
        public let frage, erklärung: String
        fileprivate let soll: Int?
        public var nurHinweis: Bool { soll == nil }

        public func prüfen(_ text: String) -> Bool? {
            guard let soll, let n = Zahlenhilfe.zahl(text, vorzeichen: true) else { return nil }
            return n == soll
        }
    }

    /// Ein vereinfachtes Sprung- oder Gruppenbild ohne den gesuchten Wert.
    public struct Bild: Equatable, Sendable {
        public let links, mitte, rechts, vorlesen: String
        public let rückwärts: Bool
    }

    /// Eine Zahl kann zu einem Zwischenhalt oder einem Sprung in die
    /// Gegenrichtung passen. Der tatsächlich benutzte Weg bleibt offen.
    fileprivate struct Ausgleich: Equatable, Sendable {
        let ersterAbzug, abzug, halt: Int

        func probe(_ n: Int) -> Probe? {
            let differenz = ersterAbzug - abzug
            guard n == halt || n == halt - differenz else { return nil }
            let länger = differenz > 0
            let zu = länger ? "zu lang" : "zu kurz"
            let richtung = länger ? "rechts" : "links"
            let vergleich = "Vergleiche den ersten Sprung um \(Zahlenhilfe.schreiben(ersterAbzug)) nach links mit dem Abzug von \(Zahlenhilfe.schreiben(abzug))."
            if n == halt {
                let sprung = länger ? 30 : 20
                let abstand = länger ? 2 : 8
                return Probe(art: .rechnen,
                    frage: "Ein Sprung um \(Zahlenhilfe.schreiben(ersterAbzug)) nach links führt zu dieser Zahl. Bei 73 − 28 springst du zuerst \(sprung) zurück. Um wie viel ist der Sprung \(zu)?",
                    erklärung: "Der Abstand zwischen \(sprung) und 28 ist \(abstand). Zum Ausgleich gehst du \(abstand) nach \(richtung). \(vergleich)",
                    soll: abstand)
            }
            let sprung = länger ? "30 nach links bis 43" : "20 nach links bis 53"
            let rechnung = länger ? "43 + 2 = 45" : "53 − 8 = 45"
            return Probe(art: .auftrag,
                frage: "Prüfe die Richtung beim Ausgleichen. Bei 73 − 28 springst du zuerst \(sprung). Wo landest du nach dem Ausgleich?",
                erklärung: "Der erste Sprung war \(zu). Gehe nach \(richtung). \(rechnung). \(vergleich)",
                soll: 45)
        }
    }

    public struct Schritt: Equatable, Sendable {
        public let bild: Bild
        public let frage, rechnung, strategie: String
        public let hilfen: [String]
        fileprivate let soll: Int
        fileprivate let art: Art
        fileprivate let gegenwert: Int?
        fileprivate let ausgleich: Ausgleich?
        fileprivate let tauschstellen: [Int]

        private func tauschprobe(_ abstand: Int) -> Probe? {
            guard tauschstellen.contains(abstand) else { return nil }
            let gross: String, klein: String
            switch abstand {
            case 10: (gross, klein) = ("Zehner", "Einer")
            case 100: (gross, klein) = ("Hunderter", "Zehner")
            case 1_000: (gross, klein) = ("Tausender", "Hunderter")
            case 10_000: (gross, klein) = ("Zehntausender", "Tausender")
            case 100_000: (gross, klein) = ("Hunderttausender", "Zehntausender")
            default: return nil
            }
            let vor = soll == 4 ? "sechs" : "fünf"
            let nach = soll == 4 ? "Fünf" : "Vier"
            return Probe(art: .stellenwert,
                frage: "In einem Beispiel liegen \(vor) \(gross) und zwei \(klein). Nimm sechs \(klein) weg. Tausche dafür einen \(gross) in zehn \(klein). Wie viele ganze \(gross) bleiben?",
                erklärung: "\(nach) \(gross) bleiben. Nach dem Tausch gibt es zwölf \(klein). Sechs davon gehen weg. Prüfe auch oben, wie viele \(gross) nach dem Tauschen bleiben.",
                soll: soll == 4 ? 5 : 4)
        }

        /// Eine ähnliche Zahl kann viele Ursachen haben. Die Rückfrage prüft
        /// ausschliesslich eine neue Eingabe an einem kleinen Vergleichsfall.
        public func prüfen(_ text: String) -> Prüfung {
            guard let n = Zahlenhilfe.zahl(text, vorzeichen: true) else {
                if text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    return .offen(Probe(art: .eingabe,
                        frage: "Tippe auf «Meine Zahl». Gib deine Zahl ein oder schreibe sie auf dem Blatt.",
                        erklärung: "", soll: nil))
                }
                if soll.magnitude < 100 {
                    let beispiel = soll.magnitude == 7 ? 5 : 7
                    return .offen(Probe(art: .eingabe, frage: "Schreibe die Zahl \(beispiel).",
                        erklärung: "Tippe die Ziffer \(beispiel) ins Feld.", soll: beispiel))
                }
                if soll == 405 {
                    return .offen(Probe(art: .eingabe, frage: "Schreibe die Zahl 302 noch einmal.",
                        erklärung: "Lass den Zehnerplatz nicht weg. Schreibe dort eine Null.", soll: 302))
                }
                return .offen(Probe(art: .eingabe, frage: "Schreibe die Zahl 405 noch einmal.",
                    erklärung: "Nur Ziffern eingeben. Der mittlere Platz bleibt mit einer Null besetzt.", soll: 405))
            }
            if n == soll { return .passt(gleichung) }
            let s = String(soll.magnitude), e = String(n.magnitude)
            let probe: Probe
            let gleicheZiffern = e.sorted() == s.sorted() || (e != s && e.filter({ $0 != "0" }) == s.filter({ $0 != "0" }))
            if n > 0, !gleicheZiffern, let ausgleichsprobe = ausgleich?.probe(n) {
                probe = ausgleichsprobe
            } else if n == gegenwert || n == -soll {
                switch art {
                case .plus:
                    probe = Probe(art: .auftrag, frage: "Du hast 9 Steine. 3 kommen dazu. Wie viele sind es jetzt?",
                                  erklärung: "Dazulegen vergrössert die Menge. 9 + 3 = 12.", soll: 12)
                case .minus:
                    probe = Probe(art: .auftrag, frage: "Du hast 9 Steine. Du nimmst 3 weg. Wie viele bleiben?",
                                  erklärung: "Wegnehmen verkleinert die Menge. 9 − 3 = 6.", soll: 6)
                case .mal:
                    probe = Probe(art: .auftrag, frage: "Wie viele Punkte haben 3 Reihen zu je 4 Punkten?",
                                  erklärung: "Drei gleich grosse Reihen geben 4 + 4 + 4 = 12.", soll: 12)
                case .teilen:
                    probe = Probe(art: .auftrag, frage: "Wie viele ganze Zweiergruppen gibt es bei 7 Steinen?",
                                  erklärung: "Drei Paare verbrauchen 6 Steine. Einer bleibt übrig.", soll: 3)
                }
            } else if gleicheZiffern {
                if soll.magnitude < 100 {
                    if soll.magnitude == 13 {
                        probe = Probe(art: .stellenwert, frage: "Ein Zehner und vier Einer. Welche Zahl ist das?",
                                      erklärung: "Ein Zehner ist zehn. Vier dazu ergeben vierzehn.", soll: 14)
                    } else {
                        probe = Probe(art: .stellenwert, frage: "Ein Zehner und drei Einer. Welche Zahl ist das?",
                                      erklärung: "Ein Zehner ist zehn. Drei dazu ergeben dreizehn.", soll: 13)
                    }
                } else if soll.magnitude == 406 {
                    probe = Probe(art: .stellenwert, frage: "Welche Zahl hat 3 Hunderter, keinen Zehner und 7 Einer?",
                                  erklärung: "300 + 0 + 7 = 307. Die Null hält den Platz für die Zehner frei.", soll: 307)
                } else {
                    probe = Probe(art: .stellenwert, frage: "Welchen Wert haben 4 Hunderter, kein Zehner und 6 Einer zusammen?",
                                  erklärung: "400 + 0 + 6 = 406. Auch ohne Zehner braucht es die Null in der Mitte.", soll: 406)
                }
            } else if let tausch = tauschprobe(n - soll) {
                probe = tausch
            } else {
                switch art {
                case .plus:
                    probe = Probe(art: .rechnen, frage: "Wie viel ist 8 + 5?", erklärung: "Mit 2 kommst du auf 10. Es bleiben 3. Zusammen sind es 13.", soll: 13)
                case .minus:
                    probe = Probe(art: .rechnen, frage: "Wie viel ist 15 − 7?", erklärung: "Ziehe 5 bis zur 10 ab, dann noch 2. Es bleiben 8.", soll: 8)
                case .mal:
                    probe = Probe(art: .rechnen, frage: "Wie viel ist 6 × 7?", erklärung: "5 × 7 gibt 35. Eine weitere Siebnerreihe gibt 42.", soll: 42)
                case .teilen:
                    probe = Probe(art: .rechnen, frage: "Wie viele ganze Dreiergruppen passen in 14?",
                                  erklärung: "4 × 3 = 12. Für eine fünfte Gruppe fehlen Steine.", soll: 4)
                }
            }
            // Bei einer Rechenfrage darf die Gegenprobe nicht dieselbe
            // Rechnung oder denselben Zielwert nochmals vorgeben.
            if probe.soll == soll && (probe.art == .rechnen || probe.art == .auftrag) {
                let anders: Probe
                switch art {
                case .plus:
                    anders = Probe(art: probe.art, frage: "Zu 6 roten Perlen kommen 5 gelbe. Wie viele sind es?",
                        erklärung: "Zuerst vier bis zur Zehn, dann eine weitere. Das gibt elf.", soll: 11)
                case .minus:
                    anders = Probe(art: probe.art, frage: "Von 12 Muscheln gehen 5 weg. Wie viele bleiben?",
                        erklärung: "Zwei weg bis zur Zehn und noch drei weg. Sieben bleiben.", soll: 7)
                case .mal:
                    anders = Probe(art: probe.art, frage: "Wie viele Punkte haben 4 Reihen zu je 5?",
                        erklärung: "Zwei Reihen haben zehn Punkte. Verdopple das für vier Reihen. Das gibt zwanzig.", soll: 20)
                case .teilen:
                    anders = Probe(art: probe.art, frage: "Wie viele volle Paare entstehen bei 11 Perlen?",
                        erklärung: "Zehn Perlen machen fünf Paare. Eine Perle bleibt übrig.", soll: 5)
                }
                return .abweichung(Zahlenhilfe.schreiben(n), anders)
            }
            return .abweichung(Zahlenhilfe.schreiben(n), probe)
        }

        fileprivate var gleichung: String { rechnung + " = " + Zahlenhilfe.schreiben(soll) }
    }

    public enum Prüfung: Equatable, Sendable {
        case passt(String), offen(Probe), abweichung(String, Probe)
    }

    private func ausdruck(_ x: Int, _ op: Art, _ y: Int) -> String {
        let rechts = Self.schreiben(y)
        return Self.schreiben(x) + " " + op.rawValue + " " + (y < 0 ? "(\(rechts))" : rechts)
    }

    private func schritt(_ frage: String, _ x: Int, _ op: Art, _ y: Int, _ ziel: Int,
                         _ tipp: String, _ teil: String, ergänzen: Bool = false, ersterAbzug: Int? = nil) -> Schritt {
        let wert = Self.schreiben(ziel)
        let rechnung = ausdruck(x, op, y)
        let gegenwert: Int
        let strategie: String
        let bild: Bild
        let von = Self.schreiben(x), schritt = Self.schreiben(y)
        switch op {
        case .plus:
            gegenwert = x - y
            strategie = "Vorwärts springen"
            bild = Bild(links: von, mitte: schritt, rechts: "?",
                        vorlesen: "Starte bei \(von). Gehe \(schritt) nach rechts. Wo landest du?", rückwärts: false)
        case .minus where ergänzen:
            gegenwert = x + y
            strategie = "Den Sprung finden"
            bild = Bild(links: schritt, mitte: "?", rechts: von,
                        vorlesen: "Starte bei \(schritt). Wie weit ist es nach rechts bis \(von)?", rückwärts: false)
        case .minus:
            gegenwert = x + y
            strategie = "Zurückspringen"
            bild = Bild(links: "?", mitte: schritt, rechts: von,
                        vorlesen: "Starte bei \(von). Gehe \(schritt) nach links. Wo landest du?", rückwärts: true)
        case .mal:
            gegenwert = x + y
            strategie = "Gleich grosse Reihen"
            bild = Bild(links: "\(von) Reihen", mitte: "je \(schritt)", rechts: "? Punkte",
                        vorlesen: "\(von) Reihen mit je \(schritt) Punkten. Wie viele Punkte gibt es?", rückwärts: false)
        case .teilen:
            gegenwert = x % y
            strategie = "Ganze Gruppen"
            bild = Bild(links: "\(von) Dinge", mitte: "je \(schritt)", rechts: "? Gruppen",
                        vorlesen: "Packe jeweils \(schritt) der \(von) Dinge zusammen. Wie viele volle Gruppen entstehen?", rückwärts: false)
        }
        let hinweis = op == .teilen ? "Es passen \(wert) ganze Gruppen hinein. \(wert) × \(Self.schreiben(y)) = \(Self.schreiben(ziel * y))."
                                    : rechnung + " = " + wert
        let ausgleich: Ausgleich?
        if art == .minus, ziel >= 1_000, let ersterAbzug, ersterAbzug > 0, ersterAbzug < a, ersterAbzug != b {
            ausgleich = Ausgleich(ersterAbzug: ersterAbzug, abzug: b, halt: a - ersterAbzug)
        } else { ausgleich = nil }
        // Eine Stelle muss nur dann etwas an die kleineren Stellen abgeben,
        // wenn der gesamte Rest darunter zum Abziehen nicht reicht.
        let tauschstellen: [Int]
        if art == .minus, op == .minus, !ergänzen, x >= 1_000, ziel > 0 {
            tauschstellen = [10, 100, 1_000, 10_000, 100_000].filter { x % $0 < y % $0 }
        } else { tauschstellen = [] }
        return Schritt(bild: bild, frage: frage, rechnung: op == .teilen ? "Ganze Gruppen bei \(rechnung)" : rechnung,
                       strategie: strategie, hilfen: [tipp, teil, hinweis], soll: ziel, art: op, gegenwert: gegenwert,
                       ausgleich: ausgleich, tauschstellen: tauschstellen)
    }

    private func direkt() -> Schritt {
        let x = Self.schreiben(a), y = Self.schreiben(b)
        switch art {
        case .plus: return schritt("Wie gross ist die Summe?", a, art, b, wert,
                                   "Zähle den zweiten Wert zum ersten.", "Beginne bei \(x) und springe um \(y) nach rechts.")
        case .minus: return schritt("Wie gross ist die Differenz?", a, art, b, wert,
                                     "Achte auf die Reihenfolge.", "Von \(x) geht es um \(y) nach links. Unterhalb von null brauchst du ein Minus.",
                                     ersterAbzug: rund)
        case .mal: return schritt("Wie viele Punkte sind es zusammen?", a, art, b, wert,
                                   "Gleich grosse Reihen kannst du zusammenzählen.", "Nimm \(x) Reihen mit je \(y) Punkten.")
        case .teilen: return schritt("Wie viele ganze Gruppen passen in \(x)?", a, art, b, wert,
                                     "Zähle nur vollständige Gruppen.", "Finde das grösste Vielfache von \(y), das höchstens \(x) ist.")
        }
    }

    public func schritte(_ weg: Weg, eigenerTeil: String = "") -> [Schritt]? {
        guard wege.contains(weg) else { return nil }
        let x = Self.schreiben(a), y = Self.schreiben(b)
        if art == .teilen {
            let q = wert, gruppen = Self.schreiben(q)
            var plan = [Schritt]()
            if weg == .selbst {
                guard let erste = Self.zahl(eigenerTeil, vorzeichen: false), (1...q).contains(erste) else { return nil }
                let menge = erste * b, rest = a - menge
                plan.append(schritt("Wie viele Dinge sind in deinen ersten Gruppen?", erste, .mal, b, menge,
                    "Die Gruppen sind gleich gross.", "Jede deiner \(Self.schreiben(erste)) Gruppen enthält \(y) Dinge."))
                plan.append(schritt("Wie viele Dinge sind noch lose?", a, .minus, menge, rest,
                    "Lass die ersten Gruppen beiseite.", "Von \(x) bleiben nach dem Packen \(x) − \(Self.schreiben(menge)) übrig."))
                plan.append(schritt("Wie viele weitere ganze Gruppen passen?", rest, .teilen, b, q - erste,
                    "Zähle nur ganze Gruppen.", "Vergleiche Vielfache von \(y) mit \(Self.schreiben(rest))."))
                plan.append(schritt("Wie viele Gruppen sind es zusammen?", erste, .plus, q - erste, q,
                    "Denke an die ersten Gruppen.", "Zähle die beiden Gruppenzahlen zusammen."))
            } else {
                plan.append(direkt())
            }
            if weg != .direkt {
                plan.append(schritt("Wie viele Dinge sind in allen ganzen Gruppen?", q, .mal, b, q * b,
                    "Für den Rest musst du zuerst die verteilte Menge kennen.", "Jede der \(gruppen) Gruppen enthält \(y) Dinge."))
            }
            plan.append(schritt("Wie viele Dinge bleiben als Rest?", a, .minus, q * b, a % b,
                "Der Rest muss kleiner sein als \(y).", "Ziehe die Menge aus den \(gruppen) Gruppen von \(x) ab."))
            return plan
        }

        if weg == .direkt { return [direkt()] }
        if weg == .ergänzen {
            guard let zwischen = sprung else {
                return [schritt("Wie weit ist es von \(y) bis \(x)?", a, .minus, b, wert,
                    "Beginne bei der zweiten Zahl.", "Finde die Lücke in \(y) + □ = \(x).", ergänzen: true)]
            }
            let z = Self.schreiben(zwischen)
            return [
                schritt("Wie weit ist es von \(y) bis \(z)?", zwischen, .minus, b, zwischen - b,
                    "Starte bei der kleineren Zahl.", "Suche die Lücke in \(y) + □ = \(z).", ergänzen: true),
                schritt("Wie weit ist es von \(z) bis \(x)?", a, .minus, zwischen, a - zwischen,
                    "Jetzt startest du am Zwischenhalt.", "Suche die Lücke in \(z) + □ = \(x).", ergänzen: true),
                schritt("Wie lang sind beide Sprünge zusammen?", zwischen - b, .plus, a - zwischen, wert,
                    "Beide Sprünge gehen in dieselbe Richtung.", "Zähle ihre Längen zusammen. Kontrolliere mit \(y) + □ = \(x).")
            ]
        }

        let teil: Int
        if weg == .selbst {
            guard let n = Self.zahl(eigenerTeil, vorzeichen: false), n <= 999_999 else { return nil }
            teil = n
        } else if weg == .runden, let rund {
            teil = rund
        } else {
            var basis = 1
            while basis <= b / 10 { basis *= 10 }
            let kopf = b / basis * basis
            teil = kopf == b ? b / 2 : kopf
        }
        let t = Self.schreiben(teil), unterschied = abs(teil - b)
        let delta = Self.schreiben(unterschied)
        let zuViel = teil > b
        let korrektur: Art = (art == .minus) != zuViel ? .minus : .plus
        let erstwert = art == .mal ? a * teil : (art == .plus ? a + teil : a - teil)
        let ersteFrage = art == .mal ? "Wie viele Punkte hat das erste Feld?" :
            "Wo endet der erste Sprung?"
        let anfang = schritt(ersteFrage, a, art, teil, erstwert,
            "Nimm zuerst \(t) statt \(y).",
            art == .mal ? "Jede der \(x) Reihen hat im ersten Feld \(t) Punkte." :
                "Rechne ab \(x) mit \(t). Merke dir, ob du damit mehr oder weniger als \(y) nimmst.")
        if unterschied == 0 { return [anfang] }
        var plan = [anfang]
        let grund = zuViel ? "Darum musst du den Überschuss wieder rückgängig machen." :
            "Darum fehlt noch ein Teil."
        plan.append(schritt("Wie gross ist der Unterschied zwischen \(t) und \(y)?",
            max(teil, b), .minus, min(teil, b), unterschied,
            "Vergleiche die beiden Zahlen.", "Suche den Abstand von \(Self.schreiben(min(teil, b))) bis \(Self.schreiben(max(teil, b)))."))
        if art == .mal {
            plan.append(schritt("Wie viele Punkte gehören zu den \(delta) Spalten Unterschied?", a, .mal,
                unterschied, a * unterschied, "Jede Spalte hat \(x) Punkte.", "Zähle \(delta) gleich grosse Spalten."))
        }
        let zusatz = art == .mal ? a * unterschied : unterschied
        let mass = zuViel ? "zu viel." : "zu wenig."
        let begründung = art == .mal ? "Das erste Feld hat \(delta) Spalten " + mass :
            "Der erste Sprung ist um \(delta) " + (zuViel ? "zu lang." : "zu kurz.")
        plan.append(schritt("Wie lautet das Ergebnis nach dem Ausgleich?", erstwert, korrektur, zusatz, wert,
            begründung + " " + grund,
            (korrektur == .minus ? "Ziehe \(Self.schreiben(zusatz)) ab." : "Gib \(Self.schreiben(zusatz)) dazu.") + " So stimmt es wieder mit \(aufgabe) überein.",
            ersterAbzug: teil))
        return plan
    }

    /// Eine rechnerische Nachbaraufgabe, kein Startwert und keine Ziehung.
    /// Beim Teilen bleiben Teiler und Art des Rests erhalten, wenn möglich.
    public var folge: Zahlenhilfe {
        if art == .teilen {
            if a + b <= 999_999 { return Self(a + b, art, b) }
            if a >= b { return Self(a - b, art, b) }
            return Self(a - 1, art, b)
        }
        if art == .minus {
            if a > b { return Self(a + (a == 999_999 ? -1 : 1), art, b) }
            if a < b { return Self(a, art, b + (b == 999_999 ? -1 : 1)) }
            return Self(a == 999_999 ? a : a + 1, art, b == 999_999 ? b - 1 : b)
        }
        if art == .mal && b == 0 { return Self(a, art, 2) }
        return Self(a + (a == 999_999 ? -1 : 1), art, b)
    }
}
