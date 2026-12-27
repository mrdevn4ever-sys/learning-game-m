import Foundation

/// Kurze Nachrichten mit auswechselbaren Sinnabschnitten. Die App prüft
/// vollständige bekannte Formulierungen. Sie wertet weder Stimme noch
/// Aussprache aus und übernimmt den eingegebenen Text nicht ins Heft.
public struct Sprachmittlung: Decodable, Sendable, Identifiable {
    public let id, fach, titel, ziel, vorwissen: String
    public let stufe: Int
    public let codes: [String: String]
    public let meldungen: [Meldung]

    public struct Teil: Decodable, Sendable {
        public let name, hilfe: String
        public let formen, verwechselt: [String]
    }

    struct Rahmen: Decodable, Sendable {
        let anfang, ende: String
    }

    public struct Meldung: Decodable, Sendable {
        public let ton, auftrag, tipp, ordnung, beispiel: String
        public let teile: [Teil]
        let reihenfolge: Bool
        let rahmen: [Rahmen]

        /// Ein Punkt oder Doppelpunkt innerhalb einer Uhrzeit bleibt erhalten.
        /// Vorzeichen, Brüche, Fragezeichen und Negationen nicht verschlucken.
        private static func wörter(_ text: String) -> [String] {
            let zeichen = Array(text.lowercased().precomposedStringWithCanonicalMapping)
            var t = ""
            for (i, c) in zeichen.enumerated() {
                if c == "." && i > 0 && zeichen[i-1].isNumber && i+1 < zeichen.count && zeichen[i+1].isNumber {
                    t.append(c)
                } else if c == "." || c == "," || c == "!" || c == ";" || c.isWhitespace {
                    t.append(" ")
                } else {
                    t.append(c)
                }
            }
            return t.split(separator: " ").map(String.init)
        }

        public func vergleichen(_ eingabe: String) -> Vergleich {
            guard eingabe.utf8.count <= 1024 && eingabe.count <= 200 else { return .zuLang }
            let wörter = Self.wörter(eingabe)
            guard !wörter.isEmpty else { return .leer }
            var lesarten = Set<Vergleich>()
            let möglichkeiten = teile.map { teil in
                teil.formen.map { (Self.wörter($0), false) } + teil.verwechselt.map { (Self.wörter($0), true) }
            }
            func versuch(_ wörter: ArraySlice<String>, _ start: Int, _ belegt: [Int], _ abweichung: [Int]) {
                if start == wörter.endIndex {
                    if belegt.count != teile.count {
                        if abweichung.isEmpty {
                            lesarten.insert(.teilweise(teile.indices.filter { !belegt.contains($0) }))
                        } else {
                            lesarten.insert(.offen)
                        }
                    } else if abweichung.count == 1 {
                        lesarten.insert(.vergleichen(abweichung[0]))
                    } else if !abweichung.isEmpty {
                        lesarten.insert(.offen)
                    } else if reihenfolge && belegt != Array(teile.indices) {
                        lesarten.insert(.reihenfolge)
                    } else {
                        lesarten.insert(.passend)
                    }
                    return
                }
                let von = start + (start > wörter.startIndex && wörter[start] == "und" ? 1 : 0)
                guard von < wörter.endIndex else { return }
                for i in teile.indices where !belegt.contains(i) {
                    for (teil, abweichend) in möglichkeiten[i] where wörter[von...].starts(with: teil) {
                        versuch(wörter, von + teil.count, belegt + [i], abweichung + (abweichend ? [i] : []))
                    }
                }
            }
            versuch(wörter[...], 0, [], [])
            // Nur ein zur Aufgabe passendes Paar an den beiden Rändern.
            // Dazwischen muss jedes Wort einem Sinnabschnitt zugeordnet sein.
            for rand in rahmen {
                let links = Self.wörter(rand.anfang)
                let rechts = Self.wörter(rand.ende)
                guard wörter.count > links.count + rechts.count,
                      wörter.starts(with: links), wörter.suffix(rechts.count).elementsEqual(rechts)
                else { continue }
                let kern = wörter.dropFirst(links.count).dropLast(rechts.count)
                versuch(kern, kern.startIndex, [], [])
            }
            guard lesarten.count == 1, let einzig = lesarten.first else { return .offen }
            return einzig
        }

        public func erkläre(_ vergleich: Vergleich) -> String {
            switch vergleich {
            case .leer: return "Schreibe zuerst deine Nachricht."
            case .zuLang: return "Bis zu 200 Zeichen passen in den Vergleich. Kürze auf die wichtigsten Angaben."
            case .passend: return "Diese Formulierung gibt die gesuchten Angaben wieder. Verglichen wurden " + teile.map(\.name).joined(separator: " und ") + "."
            case .teilweise(let fehlend):
                let namen = fehlend.compactMap { teile.indices.contains($0) ? teile[$0].name : nil }
                return "Diese Angabe fehlt im Vergleich noch. Ergänze " + namen.joined(separator: " und ") + "."
            case .vergleichen(let i) where teile.indices.contains(i):
                return "Prüfe die Angabe «" + teile[i].name + "» noch einmal. " + teile[i].hilfe
            case .reihenfolge: return "Beide Orte sind dabei. Nenne zuerst die Zwischenstation und dann das Ziel."
            default: return "Diesen Wortlaut kann ich nicht sicher vergleichen. Prüfe deine Angaben am Beispiel oder formuliere sie kürzer."
            }
        }
    }

    public enum Vergleich: Hashable, Sendable, Codable {
        case leer, zuLang, offen, passend, teilweise([Int]), vergleichen(Int), reihenfolge
    }

    public func code(_ kanton: Reisekanton) -> String? { codes[kanton == .luzern ? "LU" : "BE"] }

    public static func angebot(_ fach: Reisefach, klasse: Int, kanton: Reisekanton) -> Self? {
        guard kanton.fächer(stufe: klasse).contains(fach) else { return nil }
        return alle.first { $0.stufe == klasse && $0.fach == fach.rawValue && $0.code(kanton) != nil }
    }

    public static let alle = (try? JSONDecoder().decode([Self].self, from: Data(inhalt.utf8))) ?? []
}

/// Der Zustand der ersten Abgabe wird durch spätere Hilfe oder eine nachträglich
/// geöffnete Lesefassung nicht umgeschrieben. Rohtexte werden nicht gespeichert.
public struct Nachrichtenrunde: Sendable {
    public enum Zugang: String, Sendable, Codable {
        case ohneTon = "Kein Wiedergabestart bestätigt"
        case ton = "Ton gestartet, Lesefassung blieb zu"
        case mitlesen = "Ton gestartet und Lesefassung geöffnet"
        case lesen = "Lesefassung geöffnet, kein Tonstart bestätigt"
    }

    public struct Versuch: Equatable, Sendable, Codable {
        public let stand: Sprachmittlung.Vergleich
        public let zugang: Zugang
        public let hilfen: Int
        public let nachRückmeldung: Bool
        public let nachBeispiel: Bool
    }

    public let serie: Sprachmittlung
    public private(set) var nummer = 0
    public var aktuell: Sprachmittlung.Meldung { serie.meldungen[nummer] }
    public private(set) var lesefassung = false
    public private(set) var gestartet = false
    public private(set) var hilfen = 0
    public private(set) var wortschatz = false
    public private(set) var beispiel = false
    public private(set) var erste: Versuch?
    public private(set) var letzte: Versuch?
    public private(set) var vorher: Versuch?
    private var vorgang: UUID?

    public init?(_ serie: Sprachmittlung) {
        guard serie.meldungen.count == 2 else { return nil }
        self.serie = serie
    }

    public var zugang: Zugang {
        switch (gestartet, lesefassung) {
        case (true, false): .ton
        case (false, true): .lesen
        case (true, true): .mitlesen
        default: .ohneTon
        }
    }

    public mutating func anfordern() -> UUID {
        let anfrage = UUID()
        vorgang = anfrage
        return anfrage
    }
    public mutating func abbrechen() { vorgang = nil }
    public mutating func tonstart(_ anfrage: UUID) {
        guard vorgang == anfrage else { return }
        vorgang = nil
        gestartet = true
    }
    public mutating func mitlesen() { lesefassung = true }
    public mutating func einsteigen() { if nummer == 0 { wortschatz = true } }
    public mutating func helfen() { hilfen = min(2, hilfen + 1) }
    public mutating func zeigen() { beispiel = true }

    @discardableResult public mutating func prüfen(_ text: String) -> Versuch? {
        guard zugang != .ohneTon else { return nil }
        let ergebnis = aktuell.vergleichen(text)
        guard ergebnis != .leer && ergebnis != .zuLang else { return nil }
        let wert = Versuch(stand: ergebnis, zugang: zugang, hilfen: hilfen + (wortschatz ? 1 : 0),
                           nachRückmeldung: letzte != nil, nachBeispiel: beispiel)
        if erste == nil { erste = wert }
        letzte = wert
        return wert
    }

    @discardableResult public mutating func weiter() -> Bool {
        guard nummer == 0 && (letzte != nil || beispiel) else { return false }
        vorher = erste
        erste = nil
        letzte = nil
        nummer = 1
        vorgang = nil
        lesefassung = false
        gestartet = false
        hilfen = 0
        wortschatz = false
        beispiel = false
        return true
    }
}
