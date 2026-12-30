import Foundation

/// Eine freiwillige Übung mit anderem Inhalt. Der Freitext des Kindes wird
/// nur zur Auswahl eines festen Hinweises verwendet. Weder die Wahl noch die
/// Eingabe gehören zur gespeicherten Anforderung im Freiheft.
public struct Formübung: Equatable, Sendable, Identifiable {
    struct Beispiel: Decodable, Sendable, Equatable {
        let abschnitt, auftrag, format: String
        let frage, passt, anders, grund: String
    }

    static func lesen(_ text: String) -> [String: Beispiel] {
        guard let liste = try? JSONDecoder().decode([Beispiel].self, from: Data(text.utf8)),
              liste.count == 147, Set(liste.map(\.frage)).count == 147 else { return [:] }
        var aufgaben = [String: Beispiel]()
        for eintrag in liste {
            guard let f = Freifrage.finden(eintrag.abschnitt),
                  aufgaben[f.id] == nil, f.frage == eintrag.auftrag, f.format == eintrag.format,
                  (24...180).contains(eintrag.frage.count), eintrag.frage.hasSuffix("?"),
                  eintrag.frage != f.frage, (20...175).contains(eintrag.grund.count),
                  eintrag.grund.hasSuffix("."), eintrag.grund != f.beispiel,
                  (1...70).contains(eintrag.passt.count), (1...70).contains(eintrag.anders.count),
                  eintrag.passt != eintrag.anders else { return [:] }
            let auswahl = [eintrag.passt, eintrag.anders]
            // Die numerische Prüfung hat auch für jede beliebige andere
            // ganze Zahl einen Befund. Nur die in dieser Aufgabe konkret
            // aufgeführten Antworten sind für das neue Beispiel gesperrt.
            guard let v = Antwortspur.vorgaben[f.id] else { return [:] }
            let wörter = v.passend + v.abweichend + v.weitere + Array(v.erneut.keys)
            let belegt = Set(wörter.compactMap { Freifrage.norm($0, f.art) })
            guard auswahl.compactMap({ Freifrage.norm($0, f.art) }).allSatisfy({
                !belegt.contains($0) && (f.art != .wort || !Antwortspur.weitereForm($0, für: f.id))
            })
            else { return [:] }
            guard (auswahl + [eintrag.frage, eintrag.grund]).allSatisfy({
                $0 == $0.trimmingCharacters(in: .whitespacesAndNewlines) &&
                !$0.contains("://") && !$0.contains("@") && !$0.contains("\n") && !$0.contains("\r")
            }) else { return [:] }
            aufgaben[f.id] = eintrag
        }
        return aufgaben
    }

    static let beispiele = lesen(inhalt)
    private let blatt: Freiheft.Kennung
    private let beginn: Int64
    private let abgaben: [Freiheft.Abgabe]
    private let fall: Beispiel
    public let fach: Reisefach
    public let art: Freifrage.Art
    public let angebote: [String]
    public private(set) var wahl: Int?
    public private(set) var bestätigt = false

    public var id: String { blatt.id + "-" + String(abgaben.count) }
    public var frage: String { fall.frage }
    public var schreibprobe: Formschreibprobe? {
        guard bestätigt else { return nil }
        return Formschreibprobe(für: fall.abschnitt)
    }
    public var hörteile: [Sprachstück] {
        if let rückmeldung {
            return Formlesetext.teile(rückmeldung, id: fall.abschnitt, fach: fach)
        }
        let wörter = angebote.indices.compactMap { i in
            lesart(i).map { "Eingabe " + String(i + 1) + ". «" + $0 + "»" }
        }
        return Formlesetext.teile(([frage] + wörter).joined(separator: " … "), id: fall.abschnitt, fach: fach)
    }

    public var rückmeldung: String? {
        guard bestätigt, let wahl else { return nil }
        let passt = angebote[wahl] == fall.passt
        return (passt ? "Das passt zum Beispiel. " : "Schau die beiden Eingaben noch einmal an. ") + fall.grund
    }

    /// Der richtige Schlüssel und die Erklärung bleiben bis zur Bestätigung verdeckt.
    public func passt(_ platz: Int) -> Bool? {
        guard bestätigt, angebote.indices.contains(platz) else { return nil }
        return angebote[platz] == fall.passt
    }

    public func lesart(_ platz: Int) -> String? {
        guard angebote.indices.contains(platz) else { return nil }
        let wort = angebote[platz]
        if art == .genau ||
            Set(angebote.map { $0.filter { !$0.isWhitespace }.lowercased() }).count == 1 {
            return wort.map { zeichen -> String in
                switch zeichen {
                case " ": return "Leerstelle"
                case ",": return "Komma"
                case ".": return "Punkt"
                case "?": return "Fragezeichen"
                case "!": return "Ausrufezeichen"
                default:
                    if zeichen.isUppercase { return "gross " + String(zeichen) }
                    if zeichen.isLowercase { return "klein " + String(zeichen) }
                    return String(zeichen)
                }
            }.joined(separator: ", ")
        }
        return wort
    }

    public init?(auf b: Freiheft.Blatt, tauschen: Bool = Bool.random()) {
        guard b.formhilfe, !b.fertig, b.klärung.offen == nil,
              let aufgabe = Self.beispiele[b.frage.id] else { return nil }
        blatt = b.id
        beginn = b.beginn
        abgaben = b.abgaben
        fach = b.frage.fach
        art = b.frage.art
        fall = aufgabe
        angebote = tauschen ? [aufgabe.anders, aufgabe.passt] : [aufgabe.passt, aufgabe.anders]
    }

    public func gilt(auf b: Freiheft.Blatt) -> Bool {
        !b.fertig && b.formhilfe && b.id == blatt && b.beginn == beginn &&
        b.abgaben == abgaben && b.klärung.offen == nil
    }

    public mutating func wählen(_ platz: Int) {
        guard !bestätigt, angebote.indices.contains(platz) else { return }
        wahl = platz
    }

    public mutating func prüfen() {
        guard !bestätigt, wahl != nil else { return }
        bestätigt = true
    }
}

public extension Freiheft.Blatt {
    /// Das Kind kann vor der Korrektur um ein anderes Beispiel bitten.
    /// Der Entwurf wird hier nur auf die bestehenden Schutzgrenzen geprüft.
    func darfFormübungNachAngabe(entwurf: String) -> Bool {
        darfNachfragen && klärung.angabe == .eingabe && klärung.offen == nil &&
            frage.formübungZulässig(entwurf)
    }
}

public extension Freifrage {
    var hatFormübung: Bool { Formübung.beispiele[id] != nil }

    fileprivate func formübungZulässig(_ text: String) -> Bool {
        text.utf8.count <= 320 && text.count <= 80 &&
            Lernsuche.schreibschutz([text]) == nil && hatFormübung
    }

    /// Auf Wunsch die Eingabeform oder eine passende Stelle zum Nachlesen zeigen. Kein Herauslösen von
    /// Zahlen, keine automatische Korrektur und keine Bewertung des Inhalts.
    func eingabehinweis(_ text: String) -> String? {
        guard formübungZulässig(text) else { return nil }
        let wert = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !wert.isEmpty else { return nil }
        switch prüfen(wert) {
        case .erkannt: return nil
        case .offen:
            if let frage = Antwortspur.frageZumVergleich(wert, für: id) { return frage }
        case .zurück: break
        }
        switch art {
        case .zahl:
            let istZiffer: (Character) -> Bool = { $0.isASCII && $0.isNumber }
            if wert.allSatisfy(\.isNumber) && !wert.allSatisfy(istZiffer) {
                return "Benutze zum Eingeben die Ziffern 0 bis 9. Andere Zahlzeichen kann ich hier nicht prüfen."
            }
            let rechenzeichen = "+-−×*xX:÷/·="
            let teile = wert.split(omittingEmptySubsequences: false) { rechenzeichen.contains($0) }
                .map { String($0).trimmingCharacters(in: .whitespaces) }
            if let anfang = wert.first, "+-−".contains(anfang), teile.count == 2,
               !teile[1].isEmpty, teile[1].allSatisfy(istZiffer) {
                return "Hier sind nur Ziffern gefragt. Prüfe zuerst, ob das Vorzeichen zu deiner Antwort passt."
            }
            if teile.count >= 2 && teile.allSatisfy({ !$0.isEmpty && $0.allSatisfy(istZiffer) }) {
                return "Prüfe zuerst deine Rechnung. Schreibe in dieses Feld nur das Ergebnis in Ziffern."
            }
            if wert.contains(where: istZiffer), wert.contains(where: { ",.".contains($0) }),
               wert.allSatisfy({ istZiffer($0) || ",.".contains($0) || $0.isWhitespace }) {
                return "Hier passt eine ganze Zahl mit bis zu vier Ziffern. Prüfe die Einheit. Ein Komma oder ein Punkt kann den Wert verändern."
            }
            if wert.allSatisfy(\.isLetter) {
                return "Du hast Buchstaben geschrieben. Für diese Frage brauchst du Ziffern."
            }
            if wert.contains(where: \.isNumber) && wert.contains(where: \.isLetter) {
                return "Du hast Ziffern und Buchstaben geschrieben. Prüfe, ob die Einheit schon im Auftrag steht."
            }
            if wert.contains(where: \.isWhitespace) {
                return "Prüfe die Leerstellen. In dieses Feld gehört eine einzige ganze Zahl."
            }
            if stellenhinweis(wert) != nil {
                if geforderteZiffern == 1 && wert.dropLast().allSatisfy({ $0 == "0" }) {
                    return "Prüfe, ob du vor der letzten Ziffer zusätzliche Nullen geschrieben hast."
                }
                return "Zähle die Stellen von links nach rechts. Vergleiche ihre Anzahl mit der Vorgabe im Auftrag."
            }
            if geforderteZiffern != nil { return "Prüfe die Anzahl der Ziffern und lass andere Zeichen weg." }
            return "Lies noch einmal, was die Zahl angeben soll. In das Feld gehören bis zu vier Ziffern."
        case .genau:
            if let tipp = abschrifthinweis(wert) { return tipp }
            switch id {
            case "deutsch-2-nomen-zusatz":
                return "Prüfe den Wortanfang und schau nach, ob nach dem Nomen noch ein Zeichen steht."
            case "deutsch-5-bezug-v1":
                return "Vergleiche Wort für Wort. Prüfe dann Grossbuchstaben, Komma und Satzende."
            case "informatik-4-pixel-v2":
                return "Prüfe für jede Lampe eine Stelle. Auch die erste und die letzte Stelle zählen."
            default:
                return "Vergleiche die Zeichen einzeln. Achte auf Grossbuchstaben und Leerstellen."
            }
        case .wort:
            if let norm = Self.norm(wert, .wort), Antwortspur.formfrage(norm, für: id) != nil {
                if id == "franzoesisch-5-ville-zusatz" {
                    return "Ich erkenne die Richtung. Lies den Satz laut. Das Wort «nach» steht schon vor der Lücke."
                }
                return "Die Farbe ist erkennbar. Je nachdem, ob das Wort allein oder vor einem Nomen steht, ändert sich die Endung."
            }
            if id == "bne-1-nochmal-v1", let norm = Self.norm(wert, .wort),
               ["rot", "rote", "roter", "roten"].contains(norm) {
                return "Im roten Rahmen ist ein Foto. Suche den Rahmen, in dem noch nichts steckt."
            }
            if id == "deutsch-1-laute-zusatz", wert.count > 1 {
                return "Schau dir das Wort an. Für den ersten Laut brauchst du hier einen einzelnen Buchstaben."
            }
            return "Prüfe an einem anderen Beispiel, wie kurz oder lang die gesuchte Antwort sein soll."
        }
    }

    // Erst nach Schreibschutz und regulärem Vergleich. Geänderte Abstände
    // oder Buchstaben dienen nur der Wahl eines Hinweises. Die eigentliche
    // Eingabe bleibt offen und wird weder ersetzt noch als Abgabe gewertet.
    private func abschrifthinweis(_ wert: String) -> String? {
        guard let v = Antwortspur.vorgaben[id], v.art == .genau, let muster = v.passend.first else { return nil }
        switch id {
        case "deutsch-5-bezug-v1":
            if muster.hasSuffix(".") && (wert == String(muster.dropLast()) ||
                ((wert.last == "!" || wert.last == "?") && wert.dropLast() == muster.dropLast())) {
                return "Schau auf das Satzende. Welches Zeichen verlangt der Auftrag nach dem letzten Wort?"
            }
            if wert.lowercased() == muster.lowercased() {
                if wert.dropFirst() == muster.dropFirst() {
                    return "Vergleiche den ersten Buchstaben mit der Vorlage. Wie beginnt ein Satz?"
                }
                return "Vergleiche die grossen und kleinen Buchstaben Wort für Wort mit der Vorlage. Auch mitten im Satz beginnen Nomen gross."
            }
            let einfach = wert.split(whereSeparator: \.isWhitespace).joined(separator: " ")
            if einfach == muster {
                return "Prüfe die Abstände zwischen den Wörtern. Ein einziges Leerzeichen genügt."
            }
            if einfach.replacingOccurrences(of: " ,", with: ",") == muster {
                return "Prüfe den Abstand vor dem Komma. Es schliesst direkt an das Wort davor an."
            }
            if einfach.replacingOccurrences(of: ",", with: ", ") == muster {
                return "Schau auf den Abstand nach dem Komma. Vor dem nächsten Wort braucht es ein Leerzeichen."
            }
            if einfach.replacingOccurrences(of: " .", with: ".") == muster {
                return "Schau auf den Abstand vor dem Punkt. Der Punkt gehört direkt an das letzte Wort."
            }
        case "informatik-4-pixel-v2":
            let zeichen = wert.filter { !$0.isWhitespace }
            guard zeichen.allSatisfy({ $0.isASCII && $0.isNumber }) else { return nil }
            if zeichen.contains(where: { $0 != "0" && $0 != "1" }) {
                return "Für jede Lampe gibt es zwei Möglichkeiten. Welche beiden Ziffern stehen im ersten Satz für an und aus?"
            }
            if zeichen.count < 4 {
                return "Du hast weniger Ziffern als Lampen. Zeige auf jede Lampe und zähle mit. Auch eine dunkle Lampe braucht eine Stelle."
            }
            if zeichen.count == 4 && zeichen != wert {
                return "Prüfe die Abstände zwischen den Ziffern. Schreibe die vier Stellen für die Lampen direkt nebeneinander."
            }
        case "informatik-6-schleifen-v1":
            let buchstaben = wert.filter { !$0.isWhitespace }
            guard buchstaben.allSatisfy({ $0.isASCII && $0.isLetter }) else { return nil }
            let gross = buchstaben.uppercased()
            guard v.passend.contains(gross) || v.abweichend.contains(gross) else { return nil }
            if wert != buchstaben {
                return "Schau auf die Anzeige. Die Grossbuchstaben stehen direkt nebeneinander. Prüfe die Leerstellen in deiner Eingabe."
            }
            if buchstaben != gross {
                return "Vergleiche die Buchstaben mit denen im Auftrag. Auch mitten in der Anzeige brauchst du Grossbuchstaben."
            }
        default: break
        }
        return nil
    }
}
