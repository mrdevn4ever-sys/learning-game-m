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
                // Verbindungen nur zwischen zwei vollständig erkannten Angaben.
                // Ein «zwar» allein oder eine Verneinung gehört nicht dazu.
                var von = start
                if start > wörter.startIndex, wörter[start] == "und" {
                    von += 1
                    if von < wörter.endIndex, wörter[von] == "zwar" { von += 1 }
                }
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

/// Nur der offene Bildschirm besitzt den Entwurf. Kein Teil des
/// Ereignisprotokolls. Die Rückfrage gilt bis zur nächsten Änderung.
public struct Nachrichtenentwurf: Sendable {
    public enum Wechsel: Equatable, Sendable { case bleiben, nachfragen, nächste, ende }
    public init() {}
    public var text = "" {
        didSet {
            guard text != oldValue else { return }
            vergleich = nil
            behalten()
        }
    }
    public private(set) var vergleich: Sprachmittlung.Vergleich?
    public private(set) var rückfrage: UUID?
    private var seite: UUID?

    public mutating func behalten() {
        rückfrage = nil
        seite = nil
    }

    public mutating func prüfen(in runde: inout Nachrichtenrunde) -> Nachrichtenrunde.Versuch? {
        behalten()
        guard runde.zugang != .ohneTon else { return nil }
        let wert = runde.prüfen(text)
        vergleich = wert?.stand ?? runde.aktuell.vergleichen(text)
        return wert
    }

    public mutating func wechseln(in runde: inout Nachrichtenrunde, verwerfen: UUID? = nil) -> Wechsel {
        guard runde.letzte != nil || runde.beispiel else { return .bleiben }
        if let verwerfen {
            guard verwerfen == rückfrage, seite == runde.seite else { return .bleiben }
        } else if text.contains(where: { !$0.isWhitespace }),
                  vergleich == nil || vergleich == .leer || vergleich == .zuLang {
            rückfrage = UUID()
            seite = runde.seite
            return .nachfragen
        }
        self = Self()
        return runde.weiter() ? .nächste : .ende
    }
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
    public private(set) var einzeln = false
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
    fileprivate var seite = UUID()
    private var vergleichsID: UUID?

    public init?(_ serie: Sprachmittlung) {
        guard serie.meldungen.count == 2 else { return nil }
        self.serie = serie
    }

    public init?(_ serie: Sprachmittlung, einzeln nummer: Int) {
        self.init(serie)
        guard serie.meldungen.indices.contains(nummer) else { return nil }
        self.nummer = nummer
        einzeln = true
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

    private func gehörtDazu(_ spur: Hörspur) -> Bool {
        letzte != nil && spur.vergleichsID == vergleichsID && spur.serieID == serie.id &&
            spur.nummer == nummer && spur.nachricht == aktuell.ton
    }

    /// Erst das eingeblendete Original der Einzelübung zählt. Die bereits
    /// verglichenen Versuche und das Journal bleiben unverändert.
    public mutating func originalGeöffnet(in spur: Hörspur) {
        guard gehörtDazu(spur) else { return }
        mitlesen()
    }

    public mutating func musterGeöffnet(in spur: Hörspur) {
        guard gehörtDazu(spur), spur.muster == aktuell.beispiel else { return }
        geöffneteBeispiele.insert(nummer)
    }

    /// Derselbe Zweierblock bleibt geöffnet. Nur die zuvor angesehenen
    /// Beispiele begleiten die Wiederholung, getrennt je Nachricht.
    public mutating func wiederholen() {
        if !einzeln { nummer = 0 }
        vorher = nil
        zurücksetzen()
    }

    private mutating func zurücksetzen() {
        seite = UUID()
        vergleichsID = nil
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
        vergleichsID = UUID()
        return wert
    }

    @discardableResult public mutating func weiter() -> Bool {
        guard !einzeln && nummer == 0 && (letzte != nil || beispiel) else { return false }
        vorher = erste
        nummer = 1
        zurücksetzen()
        return true
    }

    /// Nur nach einer Abgabe. Für die Zusatzübung genügen Befund und
    /// Katalogstelle. Sie kann den Erstvergleich nicht überschreiben.
    public func nachhören(folge: Int) -> Hörspur? {
        guard let letzte, let vergleichsID else { return nil }
        return Hörspur(serie, nummer, letzte.stand, folge, vergleichsID)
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

    fileprivate let vergleichsID: UUID
    fileprivate let serieID: String
    fileprivate let nummer: Int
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

    init?(_ s: Sprachmittlung, _ nr: Int, _ stand: Sprachmittlung.Vergleich, _ folge: Int, _ id: UUID) {
        vergleichsID = id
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
        serieID = s.id
        nummer = nr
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

/// Zwei neue Mitteilungen zum mündlichen oder schriftlichen Weitergeben.
/// Die App hört nicht mit. Das Kind vergleicht selbst mit zwei Beispielen.
public struct Postwechsel: Sendable, Identifiable {
    public struct Aufgabe: Decodable, Sendable, Equatable {
        let id: String
        let nummer: Int
        public let auftrag, ton, tipp: String
        fileprivate let erst, auch, grund: String
    }

    public var id: String { aufgaben[0].id }
    public let fach: Reisefach
    public private(set) var nummer = 0
    public private(set) var lesen = false
    public private(set) var mitgelesen = false
    public private(set) var tonGestartet = false
    public private(set) var zugangBeimVergleich: Nachrichtenrunde.Zugang?
    private var tonauftrag: UUID?
    public private(set) var mitTipp = false
    public private(set) var aufgedeckt = false
    private let aufgaben: [Aufgabe]
    public var aktuell: Aufgabe { aufgaben[nummer] }
    public var lesefassung: String? { lesen ? aktuell.ton : nil }
    public var hinweis: String? { mitTipp ? aktuell.tipp : nil }
    public var beispiele: [String] { aufgedeckt ? [aktuell.erst, aktuell.auch] : [] }
    public var erklärung: String? { aufgedeckt ? aktuell.grund : nil }

    public init?(_ serie: Sprachmittlung) {
        guard let vorlage = Sprachmittlung.alle.first(where: { $0.id == serie.id }),
              vorlage.fach == serie.fach, vorlage.stufe == serie.stufe,
              vorlage.meldungen.map(\.ton) == serie.meldungen.map(\.ton),
              let fach = Reisefach(rawValue: serie.fach), fach == .englisch || fach == .franzoesisch else { return nil }
        let paar = Self.katalog.filter { $0.id == serie.id }.sorted { $0.nummer < $1.nummer }
        guard paar.map(\.nummer) == [0, 1], paar[0].ton != paar[1].ton,
              paar.allSatisfy({ a in
                  !vorlage.meldungen.contains(where: { $0.ton == a.ton }) && a.erst != a.auch &&
                  [a.auftrag, a.ton, a.tipp, a.erst, a.auch, a.grund].allSatisfy { !$0.isEmpty }
              }) else { return nil }
        self.fach = fach
        aufgaben = paar
    }

    /// Nur der tatsächlich gestartete Originalton zählt. Andere Vorlesetasten,
    /// ein fehlender Ton oder ein später Rückruf wechseln den Zugang nicht.
    public mutating func anfordern() -> UUID {
        let id = UUID()
        tonauftrag = id
        return id
    }

    public mutating func tonstart(_ id: UUID) {
        guard tonauftrag == id else { return }
        tonauftrag = nil
        tonGestartet = true
    }

    public mutating func abbrechen() { tonauftrag = nil }

    public mutating func mitlesen() {
        lesen.toggle()
        if lesen { mitgelesen = true }
    }

    public mutating func helfen() { mitTipp = true }
    public mutating func zeigen() {
        guard !aufgedeckt else { return }
        abbrechen()
        switch (tonGestartet, mitgelesen) {
        case (true, false): zugangBeimVergleich = .ton
        case (false, true): zugangBeimVergleich = .lesen
        case (true, true): zugangBeimVergleich = .mitlesen
        default: zugangBeimVergleich = .ohneTon
        }
        aufgedeckt = true
    }
    public mutating func wechseln() {
        guard aufgedeckt else { return }
        abbrechen()
        tonGestartet = false
        zugangBeimVergleich = nil
        nummer = 1 - nummer
        lesen = false
        mitgelesen = false
        mitTipp = false
        aufgedeckt = false
    }

    private static let katalog = (try? JSONDecoder().decode([Aufgabe].self, from: Data(texte.utf8))) ?? []
    private static let texte = #"""
    [
      {"id":"englisch-3-post-v1","nummer":0,"auftrag":"Welche beiden Sachen habe ich? Sag auch die Farben.","ton":"I have a yellow hat and a blue scarf.","tipp":"Stell dir die beiden Dinge einzeln vor. Welche Farbe hörst du direkt davor?","erst":"Ein gelber Hut und ein blauer Schal.","auch":"Der Schal ist blau, der Hut gelb.","grund":"«Yellow» gehört zu «hat». Beim Schal hörst du «blue scarf»."},
      {"id":"englisch-3-post-v1","nummer":1,"auftrag":"Was soll in die Tasche? Nenne zwei Dinge mit ihren Farben.","ton":"Pack a green ball and a white shirt, please.","tipp":"Du kannst die Gegenstände zeichnen und erst beim zweiten Hören ausmalen.","erst":"Ein grüner Ball und ein weisses Hemd.","auch":"Pack ein weisses Shirt und einen grünen Ball ein.","grund":"«White» beschreibt das Kleidungsstück. Der Ball ist grün."},
      {"id":"franzoesisch-3-post-v1","nummer":0,"auftrag":"Was ist in meiner Tasche? Welche Farben haben die beiden Dinge?","ton":"Dans mon sac, il y a une règle rouge et un cahier bleu.","tipp":"Höre nach jedem Gegenstand noch ein Wort weiter.","erst":"Ein rotes Lineal und ein blaues Heft.","auch":"Das Heft ist blau und das Lineal rot.","grund":"Bei «une règle rouge» steht die Farbe nach dem Lineal. Auch beim Heft kommt die Farbe danach."},
      {"id":"franzoesisch-3-post-v1","nummer":1,"auftrag":"Welche zwei Dinge liegen auf der Bank? Sag auch die Farben.","ton":"Sur le banc, il y a un pull vert et une casquette jaune.","tipp":"Zeige auf deinen Kopf und auf deinen Oberkörper. Was gehört wohin?","erst":"Ein grüner Pullover und eine gelbe Schirmmütze.","auch":"Die Kappe ist gelb und der Pulli grün.","grund":"«Vert» gehört zu «pull». «Jaune» steht bei «casquette»."},
      {"id":"englisch-4-post-v1","nummer":0,"auftrag":"Was brauchen wir zum Essen? Gib die beiden endgültigen Mengen weiter.","ton":"We need sixty cups. Sorry, I mean sixteen cups and three plates.","tipp":"Wenn sich jemand verbessert, streiche die alte Zahl auf deinem Zettel.","erst":"16 Tassen und 3 Teller.","auch":"Wir brauchen drei Teller und sechzehn Tassen.","grund":"«Sorry, I mean» kündigt die Berichtigung an. Aus «sixty» wird «sixteen». Die Teller bleiben bei drei."},
      {"id":"englisch-4-post-v1","nummer":1,"auftrag":"Welche Bestellung gilt am Schluss? Nenne Dinge und Mengen.","ton":"Please bring four pens and eighteen cards. Sorry, I mean eighty cards.","tipp":"Bei welchem Gegenstand hörst du zwei verschiedene Zahlen?","erst":"4 Stifte und 80 Karten.","auch":"Nimm achtzig Karten und vier Stifte mit.","grund":"Bei «four pens» bleibt die Zahl gleich. Für die Karten gilt am Ende «eighty» und damit achtzig."},
      {"id":"franzoesisch-4-post-v1","nummer":0,"auftrag":"Wie viel Obst ist noch da? Nenne beide Früchte mit den Zahlen.","ton":"Il reste cinq bananes et deux oranges.","tipp":"Halte fünf Finger hoch, wenn du «cinq» hörst. Welches Wort folgt?","erst":"5 Bananen und 2 Orangen.","auch":"Wir haben noch zwei Orangen und fünf Bananen.","grund":"«Cinq» steht vor den Bananen und «deux» vor den Orangen."},
      {"id":"franzoesisch-4-post-v1","nummer":1,"auftrag":"Was ist jetzt noch da? Gib die beiden Gemüsesorten mit den Mengen weiter.","ton":"Il y avait huit tomates. Il en reste trois, et il reste six carottes.","tipp":"Zeichne eine Spalte für früher und eine für jetzt.","erst":"Noch 3 Tomaten und 6 Karotten.","auch":"Sechs Rüebli sind noch da und drei Tomaten.","grund":"«Il y avait» erzählt von früher. Das «en» in «il en reste trois» bezieht sich auf die Tomaten."},
      {"id":"englisch-5-post-v1","nummer":0,"auftrag":"Nenne zuerst den Ort, an dem du vorbeigehst, und dann das Ziel.","ton":"The playground is closed. Go past the school to reach the pool.","tipp":"Zeichne einen Pfeil vom Ort hinter «past» hin zum Ziel.","erst":"An der Schule vorbei zum Schwimmbad.","auch":"Geh an der Schule vorbei. Dann kommst du zum Schwimmbad.","grund":"Der Spielplatz ist geschlossen. «Past the school» beschreibt den Weg und «the pool» das Ziel."},
      {"id":"englisch-5-post-v1","nummer":1,"auftrag":"Gib den Weg weiter. Was kommt unterwegs und was am Schluss?","ton":"To get to the zoo, walk past the bakery. The bridge is closed.","tipp":"Am Anfang der Nachricht steht schon, wo du ankommen möchtest.","erst":"An der Bäckerei vorbei zum Zoo.","auch":"Geh zuerst an der Bäckerei vorbei. Dein Ziel ist der Zoo.","grund":"«To get to» kündigt das Ziel an. «Past the bakery» nennt den Ort, den du vorher passierst."},
      {"id":"franzoesisch-5-post-v1","nummer":0,"auftrag":"Gib den Wochentag, die Uhrzeit und die Zahl der Kinder weiter.","ton":"Tu viens mercredi à quinze heures ? Nous serons huit enfants.","tipp":"Schreibe über drei Felder die Wörter Tag, Uhr und Kinder.","erst":"Mittwoch um 15 Uhr. Acht Kinder kommen.","auch":"Wir sind acht Kinder und treffen uns am Mittwoch um drei Uhr nachmittags.","grund":"«Quinze heures» nennt die Uhrzeit. Bei «huit enfants» geht es um die Gruppengrösse."},
      {"id":"franzoesisch-5-post-v1","nummer":1,"auftrag":"Wie viele Kinder treffen sich an welchem Tag und um welche Zeit?","ton":"Nous serons neuf enfants. Finalement, on se voit lundi à dix-huit heures, pas mercredi. Tu viens ?","tipp":"Welche Zahl steht gleich vor «enfants»? Die andere gehört zur Uhr.","erst":"Neun Kinder treffen sich am Montag um 18 Uhr.","auch":"Montag um sechs Uhr abends. Wir sind neun Kinder.","grund":"«Neuf» gehört zu den Kindern. «Pas mercredi» schliesst Mittwoch aus. «Dix-huit heures» bedeutet achtzehn Uhr."},
      {"id":"englisch-6-post-v1","nummer":0,"auftrag":"Die Durchsage gilt für den Vormittag. Gib neue Zeit und Gleis weiter.","ton":"The train leaves at ten thirty instead of ten thirteen. Please go to platform two.","tipp":"«Instead of» heisst «anstatt». Welche Zeit hörst du davor?","erst":"Um 10.30 Uhr auf Gleis 2.","auch":"Der Zug fährt um halb elf ab Gleis zwei.","grund":"Vor «instead of» steht die neue Zeit. Die alte war 10.13 Uhr. «Platform two» nennt das Gleis."},
      {"id":"englisch-6-post-v1","nummer":1,"auftrag":"Es ist früh am Morgen. Schreibe die neue Abfahrtszeit und das Gleis auf.","ton":"Platform six for the seven fifty train. It will now leave at eight ten.","tipp":"Achte auf «now». Welcher Teil der Ansage bleibt unverändert?","erst":"Gleis 6, Abfahrt um 8.10 Uhr.","auch":"Der Zug fährt um zehn nach acht ab Gleis sechs.","grund":"«Seven fifty» war die ursprüngliche Zeit. Jetzt gilt «eight ten». Das Gleis hat sich nicht geändert."},
      {"id":"franzoesisch-6-post-v1","nummer":0,"auftrag":"Sag Tag, Uhrzeit und den genauen Treffpunkt weiter.","ton":"Jeudi à quinze heures devant le musée, ça te va ? La piscine est fermée.","tipp":"Hör auf «devant». Merke dir, vor welchem Gebäude ihr wartet.","erst":"Donnerstag um 15 Uhr vor dem Museum.","auch":"Wir treffen uns vor dem Museum. Am Donnerstag um drei Uhr nachmittags.","grund":"«Devant le musée» bedeutet vor dem Museum. Das Schwimmbad ist geschlossen."},
      {"id":"franzoesisch-6-post-v1","nummer":1,"auftrag":"Wo und wann ist der Treffpunkt? Nenne den Tag, die Zeit und den genauen Ort.","ton":"Le parc est fermé. On avait dit jeudi. Finalement, on se retrouve vendredi à dix-huit heures devant la poste. Tu peux venir ?","tipp":"Die Verabredung kommt nach «finalement». Achte auch auf das Wort vor «la poste».","erst":"Freitag um 18 Uhr vor der Post.","auch":"Wir treffen uns vor der Post, am Freitag um sechs Uhr abends.","grund":"«On avait dit jeudi» erinnert an den alten Plan. Nach «finalement» gilt Freitag um 18 Uhr vor der Post."}
    ]
    """#
}

extension Postwechsel {
    /// Rollenspiel nach der Übertragung. Die Varianten sind Beispiele,
    /// keine Antwortschlüssel. Freie Entwürfe gehören nur der Ansicht.
    public struct Antwort: Sendable {
        public let auftrag, tipp, prüffrage: String
        public let beispiele: [String]

        fileprivate init(_ auftrag: String, _ tipp: String, _ a: String, _ b: String, _ prüffrage: String) {
            self.auftrag = auftrag
            self.tipp = tipp
            self.beispiele = [a, b]
            self.prüffrage = prüffrage
        }
    }

    public var antwort: Antwort? {
        guard aufgedeckt, let paar = Self.antworten[id], paar.indices.contains(nummer) else { return nil }
        return paar[nummer]
    }

    private static let antworten: [String: [Antwort]] = [
        "englisch-3-post-v1": [
            Antwort("Der Schal gefällt dir. Frag freundlich, ob du ihn ausleihen darfst. Nenne seine Farbe.",
                    "«Can I borrow» heisst «Darf ich ausleihen».",
                    "Can I borrow the blue scarf, please?", "Please, can I borrow your blue scarf?",
                    "Weiss dein Gegenüber, welche Farbe der Schal hat? Wie klingt deine Bitte freundlich?"),
            Antwort("Sag freundlich zu und nenne die beiden Sachen mit ihren Farben.",
                    "«Sure» heisst hier «Klar». Danach kannst du die Sachen nennen.",
                    "Sure! A green ball and a white shirt.", "OK, I’ll pack the white shirt and the green ball.",
                    "Hast du jedem Ding die passende Farbe gegeben?")
        ],
        "franzoesisch-3-post-v1": [
            Antwort("Bitte freundlich um das Lineal. Nenne seine Farbe.",
                    "«S’il te plaît» heisst «bitte» bei einem Kind.",
                    "La règle rouge, s’il te plaît !", "Tu me prêtes la règle rouge, s’il te plaît ?",
                    "Hast du das Lineal genannt und danach die Farbe? Wie klingt deine Bitte freundlich?"),
            Antwort("Bedanke dich und sag, dass die Mütze dir gehört. Nenne die Farbe.",
                    "«C’est ma» bedeutet hier «Das ist meine».",
                    "Merci ! C’est ma casquette jaune.", "La casquette jaune, c’est la mienne. Merci !",
                    "Ist klar, dass dir die gelbe Mütze gehört?")
        ],
        "englisch-4-post-v1": [
            Antwort("Frag höflich nach, ob du die berichtigte Zahl der Tassen richtig verstanden hast.",
                    "«Did you say» heisst «Hast du gesagt».",
                    "Sorry, did you say sixteen cups?", "Excuse me, do we need sixteen cups?",
                    "Fragst du nach der neuen Menge? Sprich das Ende von «sixteen» deutlich."),
            Antwort("Sag zu und wiederhole zur Sicherheit die endgültige Bestellung.",
                    "«I’ll bring» bedeutet «Ich bringe mit».",
                    "Sure, I’ll bring four pens and eighty cards.", "OK! Eighty cards and four pens.",
                    "Weiss die andere Person, wie viele Karten und wie viele Stifte du mitbringst?")
        ],
        "franzoesisch-4-post-v1": [
            Antwort("Bitte höflich um eine Banane und beide Orangen.",
                    "«Je voudrais» bedeutet «Ich hätte gern».",
                    "Je voudrais une banane et deux oranges, s’il te plaît.", "Les deux oranges et une banane, s’il te plaît !",
                    "Bestellst du nur eine Banane? Wie machst du deine Bitte freundlich?"),
            Antwort("Bedanke dich und frag nach, ob du die Zahl der übrigen Tomaten richtig verstanden hast.",
                    "«Il reste» sagt, was übrig ist.",
                    "Merci ! Il reste trois tomates ?", "Il reste bien trois tomates ? Merci !",
                    "Fragst du nach der Menge von jetzt oder nach der von früher?")
        ],
        "englisch-5-post-v1": [
            Antwort("Bedanke dich für den Weg und frage, ob du an der Schule vorbeigehen sollst.",
                    "«Do I go past» fragt, ob du an etwas vorbeigehst.",
                    "Thanks! Do I go past the school?", "So I walk past the school, right? Thank you!",
                    "Ist die Schule unterwegs oder dein Ziel?"),
            Antwort("Bestätige den Weg und bedanke dich. Nenne Zwischenstation und Ziel.",
                    "«To get to» erklärt, wohin du möchtest.",
                    "So I walk past the bakery to get to the zoo. Thanks!", "Past the bakery and then to the zoo. Thank you!",
                    "Kommt die Bäckerei vor dem Zoo? Wo hörst du den Dank?")
        ],
        "franzoesisch-5-post-v1": [
            Antwort("Bedanke dich für die Einladung. Sage zu oder ab. Nenne Tag und Zeit.",
                    "«Je viens» heisst «Ich komme». Mit «Je ne peux pas» sagst du, dass du nicht kannst.",
                    "Merci ! Je viens mercredi à quinze heures.", "Merci, mais je ne peux pas venir mercredi à quinze heures.",
                    "Sind Tag und Zeit klar? Kann man hören, ob du kommst?"),
            Antwort("Der Tag hat sich geändert. Bedanke dich und sage für den neuen Termin zu oder ab.",
                    "«Avec plaisir» heisst «sehr gerne». Zum Absagen kannst du mit «Merci, mais» beginnen.",
                    "Avec plaisir, merci ! À lundi à dix-huit heures !", "Merci, mais lundi à dix-huit heures, je ne peux pas.",
                    "Nennst du den neuen Tag und die Uhrzeit? Weiss die Gruppe, ob du dabei bist?")
        ],
        "englisch-6-post-v1": [
            Antwort("Du fragst am Schalter höflich nach. Nenne die neue Abfahrtszeit und das Gleis.",
                    "Mit «Excuse me» kannst du ein Gespräch beginnen.",
                    "Excuse me, does the train leave at ten thirty from platform two?",
                    "Platform two at half past ten, is that right? Thank you!",
                    "Hast du nach der Zeit vor «instead of» gefragt? Ist das Gleis dabei?"),
            Antwort("Jemand hat die Änderung verpasst. Sag freundlich, wann und wo der Zug jetzt abfährt.",
                    "«Now» macht die Änderung deutlich.",
                    "Don’t worry! It now leaves at eight ten from platform six.",
                    "We still have time. The train leaves from platform six at ten past eight.",
                    "Hast du die neue Zeit genannt und das Gleis beibehalten?")
        ],
        "franzoesisch-6-post-v1": [
            Antwort("Bedanke dich für die Einladung. Sage zu oder ab. Nenne Tag, Zeit und Treffpunkt.",
                    "«Merci pour l’invitation» ist ein Dank für die Einladung. Mit «devant» sagst du, wo ihr euch trefft.",
                    "Merci pour l’invitation ! On se retrouve jeudi à quinze heures devant le musée.",
                    "Merci, mais je ne peux pas venir jeudi à quinze heures devant le musée.",
                    "Wissen die anderen, ob du kommst? Stehen Tag, Zeit und der Platz vor dem Gebäude in deiner Antwort?"),
            Antwort("Antworte auf die geänderte Einladung. Bedanke dich und sage für den neuen Termin zu oder ab. Nenne auch den Ort.",
                    "«Vendredi» steht nach «finalement». Was hat sich gegenüber dem ersten Plan geändert?",
                    "Merci ! À vendredi à dix-huit heures devant la poste !",
                    "Merci pour l’invitation, mais je ne peux pas venir vendredi à dix-huit heures devant la poste.",
                    "Gelten in deiner Antwort der neue Tag, die neue Uhrzeit und der neue Ort? Ist deine Entscheidung klar?")
        ]
    ]
}
