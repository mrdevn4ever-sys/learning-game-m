import Foundation

/// Die Wortpositionen beziehen sich auf die beiden aktuellen Texte. Kein
/// Archiv, kein semantisches Urteil und keine automatische Textänderung.
public struct Fassungsvergleich: Equatable, Sendable {
    public enum Art: String, CaseIterable, Sendable {
        case ergänzt = "Etwas ergänzt"
        case entfernt = "Etwas weggelassen"
        case ausgetauscht = "Wörter ausgetauscht"
        case grossKlein = "Gross und klein"
        case satzzeichen = "Satzzeichen"
        case verneinung = "Mögliche Verneinung"
        case zahl = "Zahlen und Zeichen"

        public var frage: String {
            switch self {
            case .ergänzt: "Was erfährt man erst jetzt? Lies den Satz einmal mit und einmal ohne den neuen Teil."
            case .entfernt: "Versteht jemand den Satz auch ohne diesen Teil? Welche Angabe braucht die Person?"
            case .ausgetauscht: "Welche Formulierung sagt genauer, was du meinst? Lies auch den Satz davor."
            case .grossKlein: "Steht das Wort am Satzanfang? Ist es ein Nomen? Prüfe die Schreibweise in deiner Sprache."
            case .satzzeichen: "Ist es eine Frage, eine Aussage oder ein Ausruf? Wo machst du beim Lesen eine Pause?"
            case .verneinung: "Eine Verneinung kann den Sinn umdrehen. Was gilt im ersten Text? Was gilt jetzt?"
            case .zahl: "Was zählt oder misst du hier? Prüfe die Zahl, das Zeichen und die Einheit am Auftrag."
            }
        }

        /// Nur ein festes Beispiel zur beobachteten Textänderung.
        public var beispiel: String {
            switch self {
            case .ergänzt: "«Ein Boot» wird zu «ein rotes Boot». Nun kenne ich auch die Farbe."
            case .entfernt: "Aus «zwei grüne Stifte» wird «zwei Stifte». Die Farbe fehlt. Brauche ich sie für die Aufgabe?"
            case .ausgetauscht: "«Das Kind geht» und «das Kind schleicht» zeigen unterschiedliche Arten, sich zu bewegen."
            case .grossKlein: "In «Wir lesen» ist «lesen» ein Verb. In «Das Lesen macht Spass» wird es wie ein Nomen gebraucht."
            case .satzzeichen: "«Du kommst.» ist eine Aussage. «Du kommst?» fragt nach. Sprich beides laut."
            case .verneinung: "«Alle sind da» und «Nicht alle sind da» sagen Verschiedenes. Im zweiten Satz fehlt mindestens eine Person."
            case .zahl: "«Drei Schachteln» nennt die Anzahl der Schachteln. «Drei Stifte pro Schachtel» nennt den Inhalt einer Schachtel."
            }
        }
    }

    public struct Stelle: Equatable, Sendable {
        /// Die Positionen beginnen bei eins. Eine leere Seite markiert eine Lücke.
        public let altAb, neuAb: Int
        public let vorher, nachher: [String]
        public let art: Art
        public var altOrt: String { Self.ort(altAb, vorher.count) }
        public var neuOrt: String { Self.ort(neuAb, nachher.count) }
        public var hörtext: String {
            art.rawValue + ". Vorher. " + altOrt + ". Jetzt. " + neuOrt + ". " + art.frage
        }
        private static func ort(_ ab: Int, _ anzahl: Int) -> String {
            if anzahl == 0 { return ab == 1 ? "Lücke am Anfang" : "Lücke nach Wort \(ab - 1)" }
            if anzahl == 1 { return "Wort \(ab)" }
            return "Wörter \(ab) bis \(ab + anzahl - 1)"
        }
    }

    public let stellen: [Stelle]
    public let alteZahl, neueZahl: Int

    private static func merkmal(_ a: [String], _ b: [String]) -> Art {
        func teile(_ wörter: [String]) -> [String] {
            wörter.flatMap { $0.lowercased().split { !$0.isLetter && !$0.isNumber }.map(String.init) }
        }
        let nein: Set<String> = ["nein", "nie", "niemals", "nicht", "kein", "keine", "keines", "keiner", "keinen",
                                 "keinem", "weder", "niemand", "nichts", "not", "never", "no", "pas", "jamais"]
        if teile(a).filter(nein.contains) != teile(b).filter(nein.contains) { return .verneinung }
        func zahlen(_ wörter: [String]) -> [String] {
            // Nur Satzschluss am Rand abtrennen. Im Wort können Punkt,
            // Komma und Doppelpunkt zum Wert oder zur Rechenaufgabe gehören.
            let rand = CharacterSet(charactersIn: ".!?,;«»„“”()")
            return wörter.compactMap { wort in
                let kern = wort.trimmingCharacters(in: rand)
                guard kern.contains(where: { $0.isNumber || "+−=×÷%".contains($0) })
                    || ["-", "/", "<", ">"].contains(kern) else { return nil }
                return kern
            }
        }
        if zahlen(a) != zahlen(b) { return .zahl }
        if a.isEmpty { return .ergänzt }
        if b.isEmpty { return .entfernt }
        if a.map({ $0.lowercased() }) == b.map({ $0.lowercased() }) { return .grossKlein }
        func kern(_ wörter: [String]) -> [String] {
            wörter.map { String($0.filter { !$0.isPunctuation }) }.filter { !$0.isEmpty }
        }
        if kern(a) == kern(b), (a + b).allSatisfy({ !$0.contains(where: { $0.isSymbol }) }) {
            return .satzzeichen
        }
        return .ausgetauscht
    }

    init?(_ vorher: String, _ nachher: String) {
        guard vorher.utf8.count <= 2400, nachher.utf8.count <= 2400,
              vorher.count <= 600, nachher.count <= 600 else { return nil }
        let a = vorher.split(whereSeparator: \.isWhitespace).map(String.init)
        let b = nachher.split(whereSeparator: \.isWhitespace).map(String.init)
        guard !a.isEmpty, !b.isEmpty else { return nil }
        alteZahl = a.count
        neueZahl = b.count

        // Anker sind möglichst viele unveränderte Wörter in gleicher Folge.
        // Höchstens 300 Wörter pro Feld. Bei Gleichstand zuerst im alten
        // Text weitersuchen, damit gleiche Eingaben dieselben Stellen zeigen.
        let spalten = b.count + 1
        var gleich = [Int](repeating: 0, count: (a.count + 1) * spalten)
        for i in a.indices.reversed() {
            for j in b.indices.reversed() {
                let p = i * spalten + j
                gleich[p] = a[i] == b[j] ? 1 + gleich[p + spalten + 1] : max(gleich[p + spalten], gleich[p + 1])
            }
        }
        var liste = [Stelle]()
        var i = 0, j = 0
        while i < a.count || j < b.count {
            if i < a.count, j < b.count, a[i] == b[j] { i += 1; j += 1; continue }
            let links = i, rechts = j
            while i < a.count || j < b.count {
                if i == a.count { j = b.count; break }
                if j == b.count { i = a.count; break }
                if a[i] == b[j] { break }
                let p = i * spalten + j
                if gleich[p + spalten] >= gleich[p + 1] { i += 1 } else { j += 1 }
            }
            let alt = Array(a[links..<i]), neu = Array(b[rechts..<j])
            liste.append(Stelle(altAb: links + 1, neuAb: rechts + 1, vorher: alt, nachher: neu, art: Self.merkmal(alt, neu)))
        }
        stellen = liste
    }
}
