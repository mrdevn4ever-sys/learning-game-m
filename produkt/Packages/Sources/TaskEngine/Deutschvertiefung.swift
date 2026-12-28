import Foundation

/// Gemeinsam ist der Ablauf. Ein Hörstück und ein eigener Text sind keine
/// berechenbare Lösung und werden auch nicht mit einer Musterlösung bewertet.
public protocol Aufgabenpaar: Sendable {
    var code: String { get }
    var ziel: String { get }
    var auftrag: String { get }
    var tipp: String { get }
    var schritt: String { get }
    var weg: String { get }
    var wechsel: String { get }
    var bruecke: String { get }
    var vergleich: String { get }
    var rueckfrage: String { get }
    var grenze: String { get }
}

extension Mathevertiefung: Aufgabenpaar {}

public extension Lernstation {
    var aufgabenpaar: (any Aufgabenpaar)? {
        switch fach {
        case .deutsch: Deutschvertiefung.finden(code)
        case .mathematik: Mathevertiefung.finden(code)
        default: nil
        }
    }
}

public struct Deutschvertiefung: Aufgabenpaar, Decodable, Equatable, Identifiable {
    public let code, ziel, stoff, auftrag, tipp, schritt, weg: String
    public let stoff2, wechsel, bruecke, vergleich, rueckfrage, grenze: String
    public var id: String { code }
    public var hörstück: Bool { code.hasPrefix("D.1.") }
    public func vorlage(zweite: Bool) -> String { zweite ? stoff2 : stoff }

    /// Zeichen einzeln in Leserichtung benennen. Die Anzahl und den
    /// Zahlenwert soll das Kind weiterhin selbst bestimmen.
    public static func sprechfassung(_ text: String) -> String {
        let namen: [Character: String] = ["○": "Kreis", "△": "Dreieck", "□": "Quadrat",
                                         "★": "Stern", "☾": "Mond", "●": "Punkt", "▰": "Block"]
        let sprache = text.replacingOccurrences(of: "☆ ☆ ★", with: "Leerer Stern, leerer Stern, ausgemalter Stern")
            .replacingOccurrences(of: "○ ○ ○ ◉", with: "Ei, Ei, Ei, Ei mit Punkt")
        var satz = ""
        for zeichen in sprache {
            if let wort = namen[zeichen] {
                if let davor = satz.last, !davor.isWhitespace { satz += " " }
                satz += wort
            } else {
                satz.append(zeichen)
            }
        }
        return satz
    }

    public var bereich: String {
        switch code.prefix(4) {
        case "D.1.": "Hören"
        case "D.2.": "Lesen"
        case "D.3.": "Sprechen"
        case "D.4.": "Schreiben"
        case "D.5.": "Sprache erforschen"
        default: "Literatur entdecken"
        }
    }

    static func laden(_ teile: [String], zu stationen: [Lernstation]) -> [String: Self] {
        let codes = Set(stationen.map(\.code))
        guard codes.count == stationen.count else { return [:] }
        var ergebnis = [String: Self]()
        var texte = Set<String>()
        for stück in teile {
            guard let paare = try? JSONDecoder().decode([Self].self, from: Data(stück.utf8)),
                  !paare.isEmpty else { return [:] }
            for b in paare {
                let felder = [b.ziel, b.stoff, b.auftrag, b.tipp, b.schritt, b.weg, b.stoff2, b.wechsel,
                              b.bruecke, b.vergleich, b.rueckfrage, b.grenze]
                guard b.code.hasPrefix("D."), codes.contains(b.code), ergebnis[b.code] == nil,
                      felder.allSatisfy({ !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && $0.count <= 450 }),
                      Set(felder).count == felder.count, b.rueckfrage.hasSuffix("?"), b.ziel.hasPrefix("Du "),
                      texte.insert(b.stoff).inserted, texte.insert(b.stoff2).inserted else { return [:] }
                ergebnis[b.code] = b
            }
        }
        return ergebnis.count == codes.count ? ergebnis : [:]
    }

    private static let index = laden([verstehenV1, ausdruckV1, spracheV1], zu: Lernstation.liste(.deutsch))

    public static func finden(_ code: String) -> Self? { index[code] }
}

/// Liest nur die aktive Vorlage. Treffer beziehen sich auf aufeinanderfolgende
/// Wörter. Grossschreibung und Satzzeichen dürfen abweichen, Umlaute bleiben.
public struct Wortfund: Equatable, Sendable {
    public let davor, stelle, danach: String
    public let anzahl: Int

    public enum Ergebnis: Equatable, Sendable {
        case leer, zuLang, nichtGefunden, gefunden(Wortfund)
    }

    private static func wörter(_ text: String) -> [Substring] {
        text.split { !$0.isLetter && !$0.isNumber }
    }

    public static func suchen(_ eingabe: String, in text: String) -> Ergebnis {
        guard eingabe.count <= 120, text.count <= 450 else { return .zuLang }
        let frage = wörter(eingabe).map { $0.lowercased() }
        guard !frage.isEmpty else { return .leer }
        let worte = wörter(text)
        guard frage.count <= worte.count else { return .nichtGefunden }
        let klein = worte.map { $0.lowercased() }
        let treffer = (0...(worte.count - frage.count)).filter { i in
            klein[i..<(i + frage.count)].elementsEqual(frage)
        }
        guard let beginn = treffer.first else { return .nichtGefunden }
        let von = worte[beginn].startIndex, bis = worte[beginn + frage.count - 1].endIndex
        return .gefunden(Self(davor: String(text[..<von]), stelle: String(text[von..<bis]),
                              danach: String(text[bis...]), anzahl: treffer.count))
    }
}

/// Nur die zwei redaktionell festgelegten Zeilen. Kein Vergleich freier Texte.
public struct Wortwechsel: Equatable, Sendable {
    public let start: String
    private let muster: String

    public init?(_ paar: Deutschvertiefung, zweite: Bool) {
        guard paar.code == "D.4.A.1.e" else { return nil }
        let alt = zweite ? "Bringt bitte rote Hüte mit!" : "Das Turnen ist am Montag im Hof."
        let neu = zweite ? "Bringt bitte bunte Schals mit!" : "Das Turnen ist am Dienstag im Hof."
        guard paar.vorlage(zweite: zweite).contains(alt),
              (zweite ? paar.vergleich : paar.weg).contains(neu) else { return nil }
        start = alt
        muster = neu
    }

    public enum Hinweis: String, Sendable, Equatable {
        case unverändert = "Hier steht noch die erste Fassung. Vielleicht hast du auf Papier gearbeitet."
        case leer = "Das Feld ist leer. Du kannst auch auf Papier vergleichen."
        case gleich = "Der Wortlaut stimmt mit dem Beispiel überein. Wie hast du die Stelle geändert?"
        case abstände = "Die Wörter sind wie im Beispiel. Prüfe noch die Abstände."
        case satzende = "Schau dir das Satzzeichen am Ende an."
        case anders = "Dein Wortlaut ist anders. Vergleiche zuerst die geänderten Wörter und danach den Rest des Satzes."
    }

    public func rückmeldung(_ text: String, verglichen: Bool) -> Hinweis? {
        guard verglichen else { return nil }
        if text == start { return .unverändert }
        if text == muster { return .gleich }
        let teile = text.split(whereSeparator: \.isWhitespace)
        if teile.isEmpty { return .leer }
        if teile.joined(separator: " ") == muster { return .abstände }
        if text == String(muster.dropLast()) { return .satzende }
        return .anders
    }
}
