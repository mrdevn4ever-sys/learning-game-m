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
            guard eingabe.contains(where: { $0.isLetter || $0.isNumber }) else { return .leer }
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

        public var hilfetext: String {
            var teile = [zugang.rawValue + "."]
            if hilfen == 1 { teile.append("Eine Hilfe war vorher offen.") }
            if hilfen == 2 { teile.append("Zwei Hilfen waren vorher offen.") }
            if hilfen == 3 { teile.append("Drei Hilfen waren vorher offen.") }
            if nachBeispiel { teile.append("Du hast das Beispiel vorher geöffnet.") }
            if nachRückmeldung { teile.append("Das war ein weiterer Versuch.") }
            return teile.joined(separator: " ")
        }
    }

    public let serie: Sprachmittlung
    public private(set) var nummer = 0
    public var aktuell: Sprachmittlung.Meldung { serie.meldungen[nummer] }
    public private(set) var lesefassung = false
    public private(set) var gestartet = false
    public private(set) var hilfen = 0
    public private(set) var wortschatz = false
    public private(set) var beispiel = false
    private var geöffneteBeispiele = Set<Int>()
    public var beispielVorherGeöffnet: Bool { geöffneteBeispiele.contains(nummer) }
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
    public mutating func zeigen() {
        beispiel = true
        geöffneteBeispiele.insert(nummer)
    }

    /// Derselbe Zweierblock bleibt geöffnet. Nur die zuvor angesehenen
    /// Beispiele begleiten die Wiederholung, getrennt je Nachricht.
    public mutating func wiederholen() {
        nummer = 0
        vorher = nil
        zurücksetzen()
    }

    private mutating func zurücksetzen() {
        erste = nil
        letzte = nil
        vorgang = nil
        lesefassung = false
        gestartet = false
        hilfen = 0
        wortschatz = false
        beispiel = false
    }

    @discardableResult public mutating func prüfen(_ text: String) -> Versuch? {
        guard zugang != .ohneTon else { return nil }
        let ergebnis = aktuell.vergleichen(text)
        guard ergebnis != .leer && ergebnis != .zuLang else { return nil }
        let wert = Versuch(stand: ergebnis, zugang: zugang, hilfen: hilfen + (wortschatz ? 1 : 0),
                           nachRückmeldung: letzte != nil, nachBeispiel: beispielVorherGeöffnet)
        if erste == nil { erste = wert }
        letzte = wert
        return wert
    }

    @discardableResult public mutating func weiter() -> Bool {
        guard nummer == 0 && (letzte != nil || beispiel) else { return false }
        vorher = erste
        nummer = 1
        zurücksetzen()
        return true
    }

    /// Nur nach einer Abgabe. Für die Zusatzübung genügen Befund und
    /// Katalogstelle. Sie kann den Erstvergleich nicht überschreiben.
    public func nachhören(folge: Int) -> Hörspur? {
        guard let letzte else { return nil }
        return Hörspur(serie, nummer, letzte.stand, folge)
    }
}

/// Eine Aussage einzeln mit dem Wortlaut der Nachricht abgleichen.
/// Quellen und Auswahltexte stammen ausschliesslich aus dem Aufgabensatz.
public struct Hörspur: Sendable, Equatable {
    struct Fund: Equatable, Sendable {
        let quelle, grund, passend, anders: String
        init(_ quelle: String, _ grund: String, _ passend: String, _ anders: String) {
            self.quelle = quelle
            self.grund = grund
            self.passend = passend
            self.anders = anders
        }
    }
    private static let belege: [String: [Fund]] = [
        "englisch-3-post-v1-0": [
            Fund("red bag", "«Red» gehört zu «bag». Also ist die Tasche rot. Blau ist das Buch.", "rote Tasche", "blaue Tasche"),
            Fund("blue book", "Direkt vor «book» steht «blue». Die Farbe des Buchs ist blau.", "blaues Buch", "rotes Buch")
        ],
        "englisch-3-post-v1-1": [
            Fund("green pencil", "Der grüne Gegenstand ist der Stift. Rot gehört zum Buch.", "grüner Stift", "roter Stift"),
            Fund("red book", "Diesmal steht «red» bei «book». In der ersten Nachricht war das Buch noch blau.", "rotes Buch", "blaues Buch")
        ],
        "franzoesisch-3-post-v1-0": [
            Fund("un ballon bleu", "Die Farbe folgt im Satz dem Ball. «Bleu» bedeutet blau.", "ein blauer Ball", "ein roter Ball"),
            Fund("un livre rouge", "«Rouge» steht bei «livre». Deshalb ist das Buch rot.", "ein rotes Buch", "ein blaues Buch")
        ],
        "franzoesisch-3-post-v1-1": [
            Fund("un crayon vert", "«Vert» beschreibt den Stift. Er ist grün.", "ein grüner Stift", "ein roter Stift"),
            Fund("un ballon rouge", "Der Ball ist diesmal rot. «Vert» gehört zum Stift.", "ein roter Ball", "ein grüner Ball")
        ],
        "englisch-4-post-v1-0": [
            Fund("Sorry, I mean thirteen rolls", "Die Person verbessert sich. Es gilt «thirteen», also dreizehn. Dreissig war die erste Zahl.", "13 Brötchen", "30 Brötchen"),
            Fund("two apples", "«Two» nennt die Anzahl der Äpfel. Die Korrektur davor betrifft die Brötchen.", "zwei Äpfel", "drei Äpfel")
        ],
        "englisch-4-post-v1-1": [
            Fund("four pears", "Vier gehört zu den Birnen. Die spätere Korrektur ändert nur die Anzahl der Taschen.", "vier Birnen", "fünf Birnen"),
            Fund("Sorry, I mean fifteen bags", "Nach der Korrektur gilt «fifteen», also fünfzehn. Fünfzig war die erste Zahl.", "15 Taschen", "50 Taschen")
        ],
        "franzoesisch-4-post-v1-0": [
            Fund("deux pommes", "«Deux» bedeutet zwei. Nimm diese Zahl für die Äpfel.", "zwei Äpfel", "vier Äpfel"),
            Fund("quatre poires", "Bei den Birnen steht «quatre», also vier.", "vier Birnen", "zwei Birnen")
        ],
        "franzoesisch-4-post-v1-1": [
            Fund("six oranges", "Die erste Zahl nennt sechs Orangen. Die drei gehören zu den Äpfeln.", "6 Orangen", "3 Orangen"),
            Fund("trois pommes", "«Trois» nennt drei Äpfel. Sechs ist die Zahl der Orangen.", "3 Äpfel", "6 Äpfel")
        ],
        "englisch-5-post-v1-0": [
            Fund("Walk past the library", "Gehe an der Bibliothek vorbei. Die Brücke ist gesperrt.", "an der Bibliothek vorbei", "über die Brücke"),
            Fund("to get to the park", "Der Park ist das Ziel. An der Bibliothek gehst du nur vorbei.", "zum Park", "zur Brücke")
        ],
        "englisch-5-post-v1-1": [
            Fund("go past the station", "Du gehst am Bahnhof vorbei. Die Strasse am See ist gesperrt.", "am Bahnhof vorbei", "am See vorbei"),
            Fund("To reach the museum", "Das Museum ist hier das Ziel, obwohl es in der Nachricht zuerst genannt wird.", "zum Museum", "zum Bahnhof")
        ],
        "franzoesisch-5-post-v1-0": [
            Fund("mercredi", "Der Trefftag ist Mittwoch. Dienstag wäre «mardi».", "Mittwoch", "Dienstag"),
            Fund("à seize heures", "«Seize» bedeutet sechzehn. Das Wort «heures» zeigt, dass es um die Uhrzeit geht.", "16 Uhr", "6 Uhr"),
            Fund("six enfants", "Bei den Kindern steht «six», also sechs. Sechzehn gehört zur Uhrzeit.", "6 Kinder", "16 Kinder")
        ],
        "franzoesisch-5-post-v1-1": [
            Fund("sept enfants", "«Sept» gehört zur Kinderzahl. Es kommen sieben Kinder.", "7 Kinder", "17 Kinder"),
            Fund("vendredi", "Jetzt ist der Trefftag Freitag. Mittwoch war der Tag in der ersten Nachricht.", "Freitag", "Mittwoch"),
            Fund("à dix-sept heures", "Bei «heures» steht «dix-sept». Das bedeutet siebzehn Uhr. Sieben ist die Kinderzahl.", "17 Uhr", "7 Uhr")
        ],
        "englisch-6-post-v1-0": [
            Fund("eight forty instead of eight fourteen", "Vor «instead of» steht die neue Abfahrt. «Forty» bedeutet vierzig Minuten. Die vierzehn Minuten gelten nicht mehr.", "8.40 Uhr", "8.14 Uhr"),
            Fund("platform three", "Die Zahl bei «platform» bezeichnet das Gleis. Gehe zu Gleis drei.", "Gleis 3", "Gleis 4")
        ],
        "englisch-6-post-v1-1": [
            Fund("Platform five", "«Five» gehört zum Gleis. Das ist Gleis fünf.", "Gleis 5", "Gleis 3"),
            Fund("The new departure time is nine fifty", "Die neue Abfahrt ist um neun Uhr fünfzig. Neun Uhr fünfzehn war die vorige Zeit.", "9.50", "9.15")
        ],
        "franzoesisch-6-post-v1-0": [
            Fund("Mardi", "«Mardi» ist Dienstag. Mittwoch wäre «mercredi».", "Dienstag", "Mittwoch"),
            Fund("à seize heures", "«Seize» nennt sechzehn Uhr. Sechs Uhr wäre «six heures».", "16 Uhr", "6 Uhr"),
            Fund("devant la bibliothèque", "Das Treffen ist vor der Bibliothek. Der Bahnhof ist zu weit weg.", "vor der Bibliothek", "vor dem Bahnhof")
        ],
        "franzoesisch-6-post-v1-1": [
            Fund("devant la gare", "Diesmal ist der Treffpunkt vor dem Bahnhof. Die Bibliothek ist geschlossen.", "vor dem Bahnhof", "vor der Bibliothek"),
            Fund("jeudi", "Der Trefftag ist Donnerstag. Dienstag war in der ersten Nachricht genannt.", "Donnerstag", "Dienstag"),
            Fund("à dix-sept heures", "«Dix-sept» bedeutet siebzehn. Sieben Uhr wäre «sept heures».", "17 Uhr", "7 Uhr")
        ]
    ]

    private let felder: [Fund]
    private let titel, tipps: [String]
    private let folge: Int
    private let einstieg: String
    public var start: String { platz == 0 ? einstieg : "Prüfe auch die nächste Angabe." }
    public let sprachfach: Reisefach
    public let nachricht: String
    private let beispiel: String
    public var muster: String? { fertig ? beispiel : nil }
    public private(set) var platz = 0
    public private(set) var wahl: Int?
    public private(set) var geprüft = false
    public private(set) var hilfe = false
    public private(set) var verbessert = false

    init?(_ s: Sprachmittlung, _ nr: Int, _ stand: Sprachmittlung.Vergleich, _ folge: Int) {
        guard let sprache = Reisefach(rawValue: s.fach), s.meldungen.indices.contains(nr),
              let liste = Self.belege[s.id + "-" + String(nr)],
              let quelle = Sprachmittlung.alle.first(where: { $0.id == s.id }),
              quelle.fach == s.fach, quelle.meldungen.indices.contains(nr) else { return nil }
        let m = quelle.meldungen[nr]
        guard m.ton == s.meldungen[nr].ton, m.teile.count == liste.count, (2...3).contains(liste.count),
              zip(m.teile, liste).allSatisfy({ t, f in
                  m.ton.contains(f.quelle) && t.formen.contains(f.passend) &&
                  t.verwechselt.contains(f.anders) && f.passend != f.anders
              }) else { return nil }
        let zuerst: [Int]
        switch stand {
        case .leer, .zuLang: return nil
        case .teilweise(let fehlt):
            guard !fehlt.isEmpty, fehlt.count < liste.count, fehlt == Array(Set(fehlt)).sorted(),
                  fehlt.allSatisfy(liste.indices.contains) else { return nil }
            zuerst = fehlt
            einstieg = "Prüfe zuerst, was beim Vergleich noch gefehlt hat."
        case .vergleichen(let i):
            guard liste.indices.contains(i) else { return nil }
            zuerst = [i]
            einstieg = "Beginne mit der Angabe, die du noch einmal prüfen kannst."
        case .reihenfolge:
            guard m.reihenfolge else { return nil }
            zuerst = []
            einstieg = "Baue den Weg neu auf. Was kommt unterwegs und wo kommst du an?"
        case .offen:
            zuerst = []
            einstieg = "Deine Formulierung bleibt offen. Vergleiche jede Angabe einzeln."
        case .passend:
            zuerst = []
            einstieg = "Erkennst du auch, welche Wörter jede Angabe belegen?"
        }
        let besuch = zuerst + liste.indices.filter { !zuerst.contains($0) }
        felder = besuch.map { liste[$0] }
        titel = besuch.map { m.teile[$0].name }
        tipps = besuch.map { m.teile[$0].hilfe }
        sprachfach = sprache
        nachricht = m.ton
        beispiel = m.beispiel
        self.folge = folge & 7
    }

    public var anzahl: Int { felder.count }
    public var fertig: Bool { platz == anzahl }
    public var name: String? { fertig ? nil : titel[platz] }
    private var richtig: Int { (folge >> platz) & 1 }
    public var möglichkeiten: [String] {
        guard !fertig else { return [] }
        let f = felder[platz]
        return richtig == 0 ? [f.passend, f.anders] : [f.anders, f.passend]
    }
    public var tipp: String? { !fertig && hilfe && !geprüft ? tipps[platz] : nil }
    public var passt: Bool { !fertig && geprüft && wahl == richtig }
    public var beleg: String? { !fertig && geprüft ? felder[platz].quelle : nil }
    public var begründung: String? {
        guard !fertig, geprüft else { return nil }
        let vorne = passt ? (verbessert ? "Jetzt passt es. " : "Das passt. ") : "Schau nochmals hin. "
        return vorne + felder[platz].grund
    }

    public mutating func helfen(bei nr: Int) {
        if !fertig, !geprüft, nr == platz { hilfe = true }
    }
    public mutating func wählen(_ i: Int, bei nr: Int) {
        guard !fertig, !geprüft, nr == platz, (0...1).contains(i) else { return }
        wahl = i
    }
    public mutating func prüfen(bei nr: Int) {
        if !fertig, nr == platz, wahl != nil { geprüft = true }
    }
    public mutating func weiter(bei nr: Int) {
        guard !fertig, nr == platz, geprüft else { return }
        if passt { platz += 1; verbessert = false; hilfe = false }
        else { verbessert = true }
        geprüft = false
        wahl = nil
    }
}
