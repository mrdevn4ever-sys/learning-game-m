import Foundation

/// Drittes, eigenständiges Beispiel nach einer Wortkarte. Die Markierung
/// enthält genau den Ausdruck in der Schreibweise, die im Satz nötig ist.
public struct Lückensatz: Sendable, Equatable {
    public let code, davor, ausdruck, danach, deutsch, tipp: String
    public var beispiel: String { davor + ausdruck + danach }
    public var aufgabe: String { davor + "____" + danach }

    private struct Zeile: Decodable {
        let code, satz, deutsch, tipp: String
    }

    private static let alle: [String: Self] = lesen(texte)

    static func lesen(_ daten: String) -> [String: Self] {
        guard let zeilen = try? JSONDecoder().decode([Zeile].self, from: Data(daten.utf8)),
              zeilen.count == 248 else { return [:] }
        var result = [String: Self]()
        var sätze = Set<String>()
        for z in zeilen {
            let paare = z.satz.components(separatedBy: "[")
            guard paare.count == 2, !paare[0].contains("]") else { return [:] }
            let rechts = paare[1].components(separatedBy: "]")
            guard rechts.count == 2, result[z.code] == nil,
                  let station = Lernstation.finden(z.code), station.fremdsprache,
                  let wort = station.wort, let paar = Satzbau.finden(z.code),
                  !z.tipp.isEmpty, !z.deutsch.isEmpty,
                  !Lernstation.schreibform(paare[0] + rechts[1]).isEmpty,
                  Lernstation.schreibform(wort).lowercased() == Lernstation.schreibform(rechts[0]).lowercased()
            else { return [:] }
            let l = Self(code: z.code, davor: paare[0], ausdruck: rechts[0], danach: rechts[1],
                         deutsch: z.deutsch, tipp: z.tipp)
            let text = Lernstation.schreibform(l.beispiel).lowercased()
            guard sätze.insert(text).inserted, [false, true].allSatisfy({
                text != Lernstation.schreibform(paar.teile(zweiter: $0).joined(separator: " ")).lowercased()
            }) else { return [:] }
            result[z.code] = l
        }
        return result
    }

    public static func finden(_ code: String) -> Self? { alle[code] }

    public var starthilfe: String {
        let teile = ausdruck.split(whereSeparator: \.isWhitespace).filter { $0.contains(where: \.isLetter) }
        let länge = teile.count == 1 ? "Ein Wort" : "\(teile.count) Wörter"
        let ende = ausdruck.hasSuffix("?") ? " Das Fragezeichen gehört in die Lücke." : ""
        let start = ausdruck.first.map { " Beginne mit «\($0)»." } ?? ""
        return länge + " gesucht." + start + ende
    }
}

/// Liefert ausschliesslich einen Ort im vorgegebenen Text. Keine
/// Wiederholung des Freitexts in Hinweisen, Audio oder Journal.
public enum Schreibstelle {
    /// Vergleicht die Schreibweise nur mit bekannten Beispielen. Eine
    /// ähnliche Eingabe wird dadurch nie als Treffer gewertet.
    static func nähe(_ text: String, zu ziel: String) -> Int {
        let a = Lernstation.schreibform(text), b = Lernstation.schreibform(ziel)
        if a == b { return 0 }
        if a.lowercased() == b.lowercased() { return 1 }
        let optionen: String.CompareOptions = [.caseInsensitive, .diacriticInsensitive]
        if a.folding(options: optionen, locale: nil) == b.folding(options: optionen, locale: nil) { return 2 }
        let w = a.split(separator: " "), z = b.split(separator: " ")
        guard w.count == z.count else { return 4 }
        let anders = zip(w, z).filter { $0.0 != $0.1 }
        guard anders.count == 1, let (x, y) = anders.first,
              min(x.count, y.count) >= 2, unterschied(String(x), String(y)) != nil else { return 4 }
        return 3
    }

    private static func unterschied(_ a: String, _ b: String) -> String? {
        let start = zip(a, b).prefix(while: { $0.0 == $0.1 }).count
        let x = a.dropFirst(start), y = b.dropFirst(start)
        let ende = zip(x.reversed(), y.reversed()).prefix(while: { $0.0 == $0.1 }).count
        let ist = x.dropLast(ende), soll = y.dropLast(ende)
        if ist.count == 2, soll.count == 2, ist.elementsEqual(soll.reversed()) {
            return "Schau auf die Reihenfolge der beiden nächsten Zeichen."
        }
        guard max(ist.count, soll.count) == 1 else { return nil }
        if ist == "'" || soll == "'" { return "Prüfe den Apostroph. Wo sind Wörter zusammengezogen?" }
        if ist.isEmpty { return "Im Beispiel steht an dieser Stelle noch ein Zeichen." }
        if soll.isEmpty { return "Hier steht in deiner Fassung ein Zeichen mehr." }
        return "Vergleiche hier die beiden einzelnen Zeichen."
    }

    static func zumAusdruck(_ text: String, ziel: String, alternative: String?) -> String? {
        if let andere = alternative, nähe(text, zu: andere) < nähe(text, zu: ziel),
           let tipp = hinweis(text, ziel: andere) {
            return "Beim zweiten möglichen Ausdruck · " + tipp
        }
        return hinweis(text, ziel: ziel)
    }

    public static func zumSatz(_ text: String, ziel: String, fach: Reisefach) -> String? {
        guard let befund = Satzrunde.prüfen(text, mit: ziel, fach: fach), befund != .vorlage else { return nil }
        switch befund {
        case .verneinung:
            let paar = " " + (text + " " + ziel).lowercased() + " "
            if fach == .franzoesisch {
                if paar.contains(" plus ") {
                    return "Prüfe die Verneinung. «Ne … plus» heisst «nicht mehr». Passt das zum Satz?"
                }
                return "Prüfe die Verneinung. Stehen «ne» oder «n’» und «pas» an den passenden Stellen?"
            }
            if paar.contains("can’t") || paar.contains("can't") || paar.contains("cannot") {
                return "Prüfe die Verneinung. «Can» und «can’t» klingen ähnlich. Kann jemand etwas oder nicht?"
            }
            return "Prüfe die Verneinung. Ändert sich der Sinn durch «not» oder «never»?"
        case .ende:
            if Lernstation.schreibform(text).hasSuffix(" ."), ziel.hasSuffix(".") {
                return "Schau auf das Satzzeichen. Der Punkt gehört direkt ans letzte Wort."
            }
            return befund.text
        case .folge: return "Die Reihenfolge weicht ab. Vergleiche den ersten Teil und schau dann, wo das Verb steht."
        case .kürzer, .länger: return befund.text
        default: return hinweis(text, ziel: ziel) ?? befund.text
        }
    }

    public static func hinweis(_ eingabe: String, ziel: String) -> String? {
        guard eingabe.utf8.count <= 1024, ziel.utf8.count <= 1024 else { return nil }
        let ist = Lernstation.schreibform(eingabe)
        let soll = Lernstation.schreibform(ziel)
        guard ist.contains(where: { $0.isLetter || $0.isNumber }),
              soll.contains(where: { $0.isLetter || $0.isNumber }), ist != soll else { return nil }
        let a = ist.split(separator: " "), b = soll.split(separator: " ")
        let gemeinsam = zip(a, b).prefix(while: { $0.0 == $0.1 }).count
        if gemeinsam == a.count { return "Schau ans Ende. Im Beispiel geht es nach deiner Eingabe noch weiter." }
        if gemeinsam == b.count { return "Vergleiche den Schluss. Das Beispiel endet früher." }
        let nummer = gemeinsam + 1
        let teil = "Wort \(nummer)"
        let x = String(a[gemeinsam]), y = String(b[gemeinsam])
        let stelle = zip(x, y).prefix(while: { $0.0 == $0.1 }).count + 1
        let ort = teil + ", Zeichen \(stelle)"
        if x.lowercased() == y.lowercased() {
            return ort + " · Schau auf die Gross- und Kleinschreibung."
        }
        if x.folding(options: [.diacriticInsensitive, .caseInsensitive], locale: nil) ==
           y.folding(options: [.diacriticInsensitive, .caseInsensitive], locale: nil) {
            return ort + " · Vergleiche die Buchstaben und ihre kleinen Zeichen."
        }
        if a.sorted() == b.sorted() { return teil + " · Ab hier ändert sich die Reihenfolge. Sprich beide Fassungen langsam." }
        if a.count != b.count {
            return "Ab " + teil + " unterscheiden sich die Texte. Zähle die Wörter und prüfe die Abstände."
        }
        if let tipp = unterschied(x, y) { return ort + " · " + tipp }
        if x.count >= 3, y.count >= 3, stelle > 1,
           abs(x.count - y.count) <= 1, x.dropFirst(stelle).suffix(1) == y.dropFirst(stelle).suffix(1) {
            return ort + " · Hier beginnt der Unterschied. Vergleiche auch den Rest des Wortes."
        }
        return teil + " sieht im Beispiel anders aus. Passt die Bedeutung in diesem Satz?"
    }
}

/// Eine lokale Übung nach dem ersten Vergleich. Es gibt bewusst keine
/// Aktion für das Reiseheft und keinen Rückschluss auf selbstständiges Können.
public struct Lückenrunde: Equatable, Sendable {
    public enum Abschluss: Equatable, Sendable { case gleich, anders, nachgeschaut }
    public let satz: Lückensatz?
    public let ziel, auftrag, tipp: String
    public let sprache: Reisefach
    public let ganzerSatz: Bool
    private var auftragsfach: Reisefach?
    public private(set) var hilfen = 0
    public private(set) var hinweis: String?
    public private(set) var ende: Abschluss?

    public init(_ l: Lückensatz) {
        satz = l
        ziel = l.ausdruck
        auftrag = l.deutsch
        tipp = Lückenvariante.für(l) == nil ? l.tipp
            : "Tipp zur Wortkarte · " + l.tipp + " Auch eine andere Form kann passen."
        sprache = l.code.prefix(4).last == "E" ? .englisch : .franzoesisch
        ganzerSatz = false
    }

    public init(_ s: Lernstation, richtung: Sprachjournal.Richtung, abgleich: Sprachjournal.Abgleich) {
        satz = nil
        ziel = richtung.erwartung(s)
        auftrag = richtung.aufgabe(s)
        auftragsfach = s.fach
        sprache = richtung == .verstehen ? .deutsch : s.fach
        ganzerSatz = false
        switch abgleich {
        case .zeichen: tipp = "Achte besonders auf kleine Zeichen über und unter den Buchstaben."
        case .schreibung: tipp = "Welche Buchstaben sind gross? Denke an die genaue Form auf der Karte."
        default: tipp = "Sprich den Ausdruck langsam. Welche Wörter hörst du?"
        }
    }

    public init(_ r: Satzrunde, fach: Reisefach) {
        satz = nil
        ziel = r.vorlage
        auftrag = r.ziel
        sprache = fach
        ganzerSatz = true
        tipp = r.hinweisZurWiederholung
    }

    public var starthilfe: String {
        if let satz {
            return Lückenvariante.für(satz) == nil ? satz.starthilfe
                : "Für den Ausdruck auf der Karte · " + satz.starthilfe
        }
        let worte = ziel.split(whereSeparator: \.isWhitespace).filter { $0.contains(where: \.isLetter) }
        let anzahl = worte.count == 1 ? "Ein Wort" : "\(worte.count) Wörter"
        return anzahl + " im Beispiel. Es beginnt mit «" + String(ziel.prefix(1)) + "»."
    }

    public var variante: Lückenvariante? {
        guard ende == .anders, let satz else { return nil }
        return Lückenvariante.für(satz)
    }

    public var weitererSatz: String? {
        guard let satz, let variante else { return nil }
        return satz.davor + variante.alternative + satz.danach
    }

    public var lesetext: String { satz?.beispiel ?? ziel }
    public var titel: String { satz == nil ? "Noch einmal aus dem Kopf" : "Setze den Ausdruck ein" }

    public func möglich(_ text: String) -> Bool {
        ende == nil && !ziel.isEmpty && text.utf8.count <= (ganzerSatz ? 1024 : 600)
            && (!ganzerSatz || text.count <= 240) && text.contains { $0.isLetter || $0.isNumber }
    }

    public mutating func helfen() {
        guard ende == nil, hilfen < 2 else { return }
        hilfen += 1
    }

    public mutating func ändern() {
        if ende == nil { hinweis = nil }
    }

    public mutating func vergleichen(_ text: String) {
        guard möglich(text) else { return }
        if Lernstation.schreibform(text) == Lernstation.schreibform(ziel) {
            ende = .gleich
            hinweis = nil
        } else if let satz, let v = Lückenvariante.für(satz),
                  Lernstation.schreibform(text) == Lernstation.schreibform(v.alternative) {
            ende = .anders
            hinweis = nil
        } else if let satz, let zeichen = mitgeschrieben(text, in: satz) {
            hinweis = "Das Zeichen «" + String(zeichen) + "» steht schon hinter der Lücke. Schreibe nur den fehlenden Teil."
        } else if let satz, ganz(text, in: satz) {
            hinweis = "Du hast den ganzen Beispielsatz geschrieben. Trage nur den Teil für die Lücke ein."
        } else {
            hinweis = ganzerSatz
                ? Schreibstelle.zumSatz(text, ziel: ziel, fach: sprache)
                : Schreibstelle.zumAusdruck(text, ziel: ziel, alternative: satz.flatMap { Lückenvariante.für($0)?.alternative })
        }
    }

    private func mitgeschrieben(_ text: String, in l: Lückensatz) -> Character? {
        guard let zeichen = l.danach.first(where: { !$0.isWhitespace }), ".!?,:;".contains(zeichen) else { return nil }
        let ist = Lernstation.schreibform(text)
        guard ist.last == zeichen else { return nil }
        let kern = Lernstation.schreibform(String(ist.dropLast()))
        if kern == Lernstation.schreibform(l.ausdruck) { return zeichen }
        if let andere = Lückenvariante.für(l), kern == Lernstation.schreibform(andere.alternative) { return zeichen }
        return nil
    }

    private func ganz(_ text: String, in l: Lückensatz) -> Bool {
        let ganz = Lernstation.schreibform(text)
        if ganz == Lernstation.schreibform(l.beispiel) { return true }
        guard let v = Lückenvariante.für(l) else { return false }
        return ganz == Lernstation.schreibform(l.davor + v.alternative + l.danach)
    }

    public mutating func zeigen() {
        guard ende == nil else { return }
        hinweis = nil
        ende = .nachgeschaut
    }
}

extension Sprachjournal {
    /// Eine frühere gleiche Karte reicht für die Bestätigung eines neuen
    /// Versuchs nicht aus. Auch der Zugriff aus einer höheren Klasse zählt.
    public func bestätigt(_ wert: Inhalt, an stelle: Int, ort: Reisekanton, klasse: Int) -> Bool {
        guard einträge.indices.contains(stelle) else { return false }
        let e = einträge[stelle]
        return e.kanton == ort && e.klasse == klasse && e.inhalt == wert
    }
}

extension Sprachjournal {
    /// Beim zweiten Satz verrät die Liste den gesuchten Ausdruck weder
    /// durch die Zeile noch indirekt durch ein Suchergebnis.
    public func satztreffer(_ s: Lernstation, suche: String, jetzt: Int64) -> Bool {
        if suche.isEmpty { return true }
        let felder = satzstand(s, jetzt: jetzt) == .offen
            ? [s.code, s.bereich]
            : [s.code, s.bereich, s.wort ?? "", s.sinn ?? "", s.titel]
        return felder.contains { $0.localizedStandardContains(suche) }
    }
}

extension Lückenrunde {
    public var auftragssprache: Reisefach {
        if sprache != .deutsch { return .deutsch }
        return auftragsfach ?? .deutsch
    }

    /// Der Lückentext wird aus dem sichtbaren Rahmen gebildet. Die Stimme
    /// bekommt weder den gesuchten Ausdruck noch einen eigenen Entwurf.
    public var hörlücke: String? {
        guard ende == nil, let satz else { return nil }
        return satz.davor + (sprache == .englisch ? "… blank …" : "… un blanc …") + satz.danach
    }
}

/// Ein Satz nach dem Vergleich. Nur feste Katalogtexte sind abspielbar.
/// Der Entwurf lebt ausschliesslich im Schreibfeld der offenen Ansicht.
public struct Satzdiktat: Equatable, Sendable {
    public enum Ergebnis: Sendable, Equatable { case getroffen, mitLesen, aufgedeckt }
    public let fach: Reisefach
    private let original: String
    private let teile: [String]
    public private(set) var teil: Int?
    public private(set) var gelesen = false
    public private(set) var sichtbar = false
    public private(set) var hinweis: String?
    public private(set) var ende: Ergebnis?

    public var anzahl: Int { teile.count }
    public var abschnitt: String {
        guard let teil else { return "Ganzer Satz" }
        return "Teil \(teil + 1) von \(anzahl)"
    }
    public var hörtext: String { teil.map { teile[$0] } ?? original }
    public var lesetext: String? { ende != nil ? original : sichtbar ? hörtext : nil }

    private init?(code: String, original: String, teile: [String]) {
        guard let station = Lernstation.finden(code), station.fremdsprache,
              (2...7).contains(teile.count),
              teile.allSatisfy({ $0.contains(where: \.isLetter) }),
              Lernstation.schreibform(teile.joined(separator: " ")) == Lernstation.schreibform(original)
        else { return nil }
        fach = station.fach
        self.original = original
        self.teile = teile
    }

    public static func nach(_ r: Satzrunde) -> Self? {
        guard r.ergebnis != nil, Satzbau.finden(r.karte.code) == r.karte else { return nil }
        return Self(code: r.karte.code, original: r.vorlage, teile: r.teile)
    }

    public static func nach(_ r: Lückenrunde) -> Self? {
        guard r.ende != nil, let l = r.satz, Lückensatz.finden(l.code) == l else { return nil }
        let ausdruck = r.variante?.alternative ?? l.ausdruck
        var teile = [String]()
        let anfang = l.davor.trimmingCharacters(in: .whitespacesAndNewlines)
        if !anfang.isEmpty { teile.append(anfang) }
        if let i = l.danach.firstIndex(where: { $0.isLetter || $0.isNumber }) {
            let nach = String(l.danach[..<i]).trimmingCharacters(in: .whitespacesAndNewlines)
            teile.append(ausdruck + nach)
            teile.append(String(l.danach[i...]))
        } else {
            teile.append(ausdruck + l.danach)
        }
        return Self(code: l.code, original: l.davor + ausdruck + l.danach, teile: teile)
    }

    public mutating func wählen(_ index: Int?) {
        guard ende == nil, index != teil else { return }
        if let index, !teile.indices.contains(index) { return }
        teil = index
        sichtbar = false
    }

    public mutating func lesen() {
        guard ende == nil else { return }
        sichtbar.toggle()
        if sichtbar { gelesen = true }
    }

    public static func eingabehinweis(_ text: String) -> String? {
        guard !text.isEmpty else { return nil }
        if text.utf8.count > 1024 || text.count > 240 { return "Dein Satz ist zu lang. Kürze ihn auf höchstens 240 Zeichen." }
        if !text.contains(where: { $0.isLetter || $0.isNumber }) { return "Schreibe auch Buchstaben oder Zahlen." }
        return nil
    }

    public func möglich(_ text: String) -> Bool {
        ende == nil && !text.isEmpty && Self.eingabehinweis(text) == nil
    }

    public mutating func ändern() {
        if ende == nil { hinweis = nil }
    }

    public mutating func prüfen(_ text: String) {
        guard möglich(text) else { return }
        sichtbar = false
        if Lernstation.schreibform(text) == Lernstation.schreibform(original) {
            abschliessen(gelesen ? .mitLesen : .getroffen)
        } else {
            hinweis = Schreibstelle.zumSatz(text, ziel: original, fach: fach)
        }
    }

    public mutating func zeigen() {
        guard ende == nil else { return }
        abschliessen(.aufgedeckt)
    }

    private mutating func abschliessen(_ wert: Ergebnis) {
        sichtbar = false
        teil = nil
        hinweis = nil
        ende = wert
    }

    public var rückmeldung: String? {
        switch ende {
        case .getroffen: return "Dein Wortlaut stimmt mit dem Beispiel überein."
        case .mitLesen: return "Du hast Text eingeblendet. Dein Wortlaut stimmt jetzt mit dem Beispiel überein."
        case .aufgedeckt: return "Du hast den Satz nachgeschaut."
        case nil: return nil
        }
    }
}
