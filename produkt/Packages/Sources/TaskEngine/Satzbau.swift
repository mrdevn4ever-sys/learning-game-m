import Foundation

/// Zwei feste Beispiele zur Wortkarte. Die Stufenkennung bezeichnet die
/// Quelle des Ausdrucks. Der Satzvergleich misst keine ganze Sprachkompetenz.
public struct Satzbau: Decodable, Sendable, Equatable {
    public let code, erst, deutsch, tipp, dann, wechsel, frage: String

    public func teile(zweiter: Bool) -> [String] {
        (zweiter ? dann : erst).components(separatedBy: "|")
    }

    public static func finden(_ code: String) -> Self? { karten[code] }

    private static let karten: [String: Self] = {
        var ergebnis = [String: Self]()
        for (profil, block) in [("FS1E", fs1e), ("FS1F", fs1f), ("FS2E", fs2e), ("FS2F", fs2f)] {
            guard let daten = try? JSONDecoder().decode([Self].self, from: Data(block.utf8)),
                  daten.count == 62 else { return [:] }
            for b in daten {
                guard b.code.hasPrefix(profil + "."), ergebnis[b.code] == nil,
                      [b.deutsch, b.tipp, b.wechsel, b.frage].allSatisfy({ !$0.isEmpty }),
                      b.deutsch != b.wechsel, b.erst != b.dann else { return [:] }
                for zweiter in [false, true] {
                    let teile = b.teile(zweiter: zweiter)
                    guard (3...7).contains(teile.count), Set(teile).count == teile.count,
                          teile.allSatisfy({ !$0.isEmpty && $0 == $0.trimmingCharacters(in: .whitespacesAndNewlines) })
                    else { return [:] }
                }
                ergebnis[b.code] = b
            }
        }
        return ergebnis
    }()
}

public struct Satzrunde: Equatable, Sendable {
    public enum Befund: String, Codable, Sendable {
        case vorlage, folge, gross, zeichen, ende, verneinung, kürzer, länger, offen, gezeigt

        public var text: String {
            switch self {
            case .vorlage: "Dein Satz stimmt mit dem Beispiel überein."
            case .folge: "Die Wörter stehen in einer anderen Reihenfolge. Vergleiche, wo das Verb steht."
            case .gross: "Schau auf die grossen und kleinen Buchstaben."
            case .zeichen: "Schau auf die Zeichen über oder unter den Buchstaben. Sie können die Bedeutung ändern."
            case .ende: "Vergleiche das Satzzeichen am Schluss. Ist der Satz eine Frage, eine Aussage oder ein Ausruf?"
            case .verneinung: "Ein Satz enthält eine Verneinung. Meinen beide Sätze dasselbe? Achte auf «not» oder auf «ne … pas»."
            case .kürzer: "Im Beispiel steht ein Wort mehr. Vergleiche, was es am Sinn ändert."
            case .länger: "In deinem Satz steht ein Wort mehr. Was ändert sich dadurch?"
            case .offen: "Du hast es anders formuliert. Auch andere Sätze können passen. Vergleicht die Bedeutung zusammen."
            case .gezeigt: "Du hast das Beispiel nachgeschaut. Lies es und versuche es dann aus dem Kopf."
            }
        }
    }

    /// Ausschliesslich diese Beobachtung wird gespeichert, weder die Folge
    /// der Berührungen noch ein eingegebener oder gesprochener Satz.
    public struct Versuch: Equatable, Codable, Sendable {
        public let befund: Befund
        public let gelegt, teileGesehen: Bool
        public let hilfen: Int

        var plausibel: Bool {
            (0...2).contains(hilfen) && (!gelegt || (teileGesehen && [.vorlage, .folge].contains(befund)))
        }

        var kurzerAbstand: Bool { hilfen > 0 || befund != .vorlage }

        var bericht: String {
            let art = befund == .gezeigt ? "Nachgeschaut" : (gelegt ? "Gelegt" : "Getippt")
            let teile = teileGesehen ? "Satzteile eingeblendet" : "Satzteile nicht eingeblendet"
            return "\(art) · \(teile) · \(hilfen) Hilfen. " + befund.text
        }
    }

    public let karte: Satzbau
    public let nummer: Int
    public let vorher: Versuch?
    public var zweiter: Bool { nummer.isMultiple(of: 2) }
    public var ziel: String { zweiter ? karte.wechsel : karte.deutsch }
    public var teile: [String] { karte.teile(zweiter: zweiter) }
    public var vorlage: String { teile.joined(separator: " ") }

    public private(set) var legen: Bool
    public private(set) var teileGesehen: Bool
    public private(set) var reihe = [Int]()
    public private(set) var hilfen = 0
    public private(set) var ergebnis: Versuch?

    init(_ karte: Satzbau, nummer: Int, vorher: Versuch?) {
        self.karte = karte
        self.nummer = nummer
        self.vorher = vorher
        legen = !nummer.isMultiple(of: 2)
        teileGesehen = legen
    }

    /// Wechselt bei der Wiederholung in fester Folge zwischen den Lagen.
    /// Die zweite Aufgabe zeigt zunächst gar keine Satzteile.
    public var auslage: [Int] {
        let n = teile.count
        let start = 1 + ((nummer - 1) / 2 + (zweiter ? 1 : 0)) % (n - 1)
        var lage = (0..<n).map { (start + $0) % n }
        if n > 3 { lage.swapAt(1, n - 1) }
        return lage
    }

    public var gelegt: String {
        let wörter = teile
        return reihe.map { wörter[$0] }.joined(separator: " ")
    }

    public mutating func wechseln() {
        guard ergebnis == nil else { return }
        legen.toggle()
        if legen { teileGesehen = true }
    }

    public mutating func wählen(_ i: Int) {
        guard ergebnis == nil, legen, teile.indices.contains(i), !reihe.contains(i) else { return }
        reihe.append(i)
    }

    public mutating func zurück() {
        guard ergebnis == nil, legen else { return }
        _ = reihe.popLast()
    }

    public mutating func helfen() {
        guard ergebnis == nil, hilfen < 2 else { return }
        hilfen += 1
    }

    public var ersteHilfe: String {
        guard let vorher else { return karte.tipp }
        let ausdruck = Lernstation.finden(karte.code)?.wort ?? ""
        let rahmen = "Auch hier brauchst du «" + ausdruck + "». "
        switch vorher.befund {
        case .folge: return rahmen + "Welche Wörter gehören zusammen? Sprich sie in Gruppen."
        case .gross: return rahmen + "Prüfe den Satzanfang und die Namen."
        case .zeichen: return rahmen + "Schau auf die kleinen Zeichen an den Buchstaben."
        case .ende: return rahmen + "Welches Zeichen beendet diesmal den Satz?"
        case .verneinung: return rahmen + "Suche im deutschen Satz nach «nicht» oder «kein». Brauchst du eine Verneinung?"
        case .kürzer, .länger: return rahmen + "Gehe die Aussage Stück für Stück durch. Wer macht was?"
        case .offen, .gezeigt: return rahmen + "Lies zuerst den deutschen Satz laut. Was hat sich geändert?"
        case .vorlage:
            return rahmen + (vorlage.hasSuffix("?")
                ? "Diesmal suchst du eine Frage. Wie kannst du sie beginnen?"
                : "Wer spricht oder handelt? Finde den passenden Anfang.")
        }
    }

    public var zweiteHilfe: String {
        "Unser Beispiel beginnt mit «" + teile[0] + "». Sprich erst den Anfang und ergänze dann den Rest."
    }

    public static func vergleichen(_ eingabe: String, mit beispiel: String) -> Befund? {
        guard eingabe.utf8.count <= 1024, eingabe.count <= 240 else { return nil }
        let text = Lernstation.schreibform(eingabe)
        let ziel = Lernstation.schreibform(beispiel)
        guard text.contains(where: { $0.isLetter || $0.isNumber }), !ziel.isEmpty else { return nil }
        if text == ziel { return .vorlage }
        if text.lowercased() == ziel.lowercased() { return .gross }
        if text.folding(options: .diacriticInsensitive, locale: nil) ==
           ziel.folding(options: .diacriticInsensitive, locale: nil) { return .zeichen }
        func ohneEnde(_ s: String) -> String {
            guard let c = s.last, ".!?".contains(c) else { return s }
            return String(s.dropLast())
        }
        let a = ohneEnde(text), b = ohneEnde(ziel)
        if a == b { return .ende }
        let w = a.split(separator: " "), z = b.split(separator: " ")
        if w.sorted() == z.sorted() { return .folge }
        func einsMehr(_ lang: [Substring], _ kurz: [Substring]) -> Bool {
            guard lang.count == kurz.count + 1 else { return false }
            var i = 0
            for wort in lang where i < kurz.count && kurz[i] == wort { i += 1 }
            return i == kurz.count
        }
        func ohneVerneinung(_ teile: [Substring]) -> [Substring] {
            let ohneNot = teile.filter { $0.lowercased() != "not" }
            if ohneNot != teile { return ohneNot }
            guard let ne = teile.firstIndex(where: { $0.lowercased() == "ne" }),
                  let pas = teile.lastIndex(where: { $0.lowercased() == "pas" }), ne + 1 < pas else { return teile }
            return teile.indices.compactMap { $0 == ne || $0 == pas ? nil : teile[$0] }
        }
        if ohneVerneinung(z) == w || ohneVerneinung(w) == z { return .verneinung }
        if einsMehr(z, w) { return .kürzer }
        if einsMehr(w, z) { return .länger }
        return .offen
    }

    public func befund(_ eingabe: String) -> Befund? {
        guard ergebnis == nil else { return nil }
        if !legen { return Self.vergleichen(eingabe, mit: vorlage) }
        guard reihe.count == teile.count else { return nil }
        return reihe == Array(teile.indices) ? .vorlage : .folge
    }

    public mutating func abschliessen(_ eingabe: String, nachschauen: Bool = false) -> Sprachjournal.Inhalt? {
        guard ergebnis == nil, let wert = nachschauen ? Befund.gezeigt : befund(eingabe) else { return nil }
        let v = Versuch(befund: wert, gelegt: legen && !nachschauen, teileGesehen: teileGesehen, hilfen: hilfen)
        ergebnis = v
        return .satzV1(karte.code, nummer, v)
    }
}
