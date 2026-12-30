import Foundation

/// Zwei kurze Schreibaufträge für das offene Blatt. Keine Auswertung von
/// Überzeugungskraft, Wahrheit, Verfasser oder persönlicher Einstellung.
/// Die Fassung gehört ausschliesslich zur Ansicht, nie zum Reisejournal.
public struct Argumenthilfe: Sendable {
    public enum Teil: String, CaseIterable, Sendable {
        case meinung, grund, beispiel, einwand

        public var titel: String {
            switch self {
            case .meinung: "Meine Meinung"
            case .grund: "Mein Grund"
            case .beispiel: "Ein Beispiel"
            case .einwand: "Eine andere Sicht"
            }
        }

        public var frage: String {
            switch self {
            case .meinung: "Was schlägst du vor?"
            case .grund: "Was spricht dafür?"
            case .beispiel: "Wann könnte das passieren?"
            case .einwand: "Wer könnte anders denken? Freiwillig."
            }
        }

        public var tipp: String {
            switch self {
            case .meinung: "Stell dir vor, die Klasse stimmt ab. Was soll sich ändern oder gleich bleiben?"
            case .grund: "Frage bei deiner Meinung «Warum?». Erkläre einen Vorteil oder eine Folge."
            case .beispiel: "Mach aus dem Grund eine kleine Szene. Was ist an einem bestimmten Tag zu sehen oder zu hören?"
            case .einwand: "Tausche den Platz. Was wäre für jemanden mit einem anderen Wunsch schwierig?"
            }
        }

        public var anfang: String {
            switch self {
            case .meinung: "Ich finde, wir sollten …"
            case .grund: "Das hilft uns, weil …"
            case .beispiel: "Zum Beispiel könnte …"
            case .einwand: "Andere möchten aber …"
            }
        }
    }

    public enum Thema: String, CaseIterable, Sendable {
        case eigen = "Eigene Frage"
        case pause = "Zeit auf dem Pausenplatz"
        case bücher = "Bücher für die Klasse"
        case garten = "Platz im Schulgarten"
    }

    public struct Auftrag: Sendable {
        public let frage: String
        private let sätze: [Teil: String]

        fileprivate init(_ frage: String, _ meinung: String, _ grund: String, _ beispiel: String, _ einwand: String) {
            self.frage = frage
            sätze = [.meinung: meinung, .grund: grund, .beispiel: beispiel, .einwand: einwand]
        }
        public func idee(_ teil: Teil) -> String { sätze[teil] ?? "" }
    }

    public enum Befund: Equatable, Sendable {
        case leer, ohneWort, satzanfang, wiederholt(Teil), verneinung(Teil)
        case satzvergleich(Teil, hier: Int, dort: Int, verneinung: Bool)
        case wortfolgeWieImBeispiel, verneinungZumBeispiel, signal(String), offen

        public func hinweis(_ teil: Teil) -> String {
            switch self {
            case .leer: return teil == .einwand ? "Dieses Feld ist freiwillig." : "Hier steht noch kein Text. " + teil.frage
            case .ohneWort: return "Ich finde hier keine Buchstaben. Möchtest du deine Idee mit Worten erklären?"
            case .satzanfang: return "Hier steht der Satzanfang aus der Hilfe. Wie geht er mit deinen Worten weiter?"
            case .wiederholt(let anderes):
                return "Die Wörter stehen in derselben Reihenfolge wie bei «\(anderes.titel)». " + teil.frage
            case .verneinung(let anderes):
                return "Bei «\(anderes.titel)» ist ein Wort wie «nicht» anders. Soll der Sinn unterschiedlich sein?"
            case .satzvergleich(let anderes, let hier, let dort, let verneinung):
                let ort = "Vergleiche Satz \(hier) mit Satz \(dort) bei «\(anderes.titel)». "
                let vergleich = verneinung
                    ? "Bis auf Wörter wie «nicht» ist die Wortfolge gleich. Was ändert sich dadurch? "
                    : "Die Wörter stehen in derselben Reihenfolge. "
                switch teil {
                case .meinung: return ort + vergleich + "Wo wird dein Vorschlag am deutlichsten?"
                case .grund: return ort + vergleich + "Welche Stelle erklärt, warum dein Vorschlag helfen könnte?"
                case .beispiel: return ort + vergleich + "Was kann man in deiner Szene sehen oder hören?"
                case .einwand: return ort + vergleich + "Welchen Grund könnte die andere Person nennen?"
                }
            case .wortfolgeWieImBeispiel:
                return "Die Wörter stehen in derselben Reihenfolge wie im geöffneten Beispiel. Findest du noch eine eigene Formulierung?"
            case .verneinungZumBeispiel:
                return "Ein Wort wie «nicht» unterscheidet diesen Text vom geöffneten Beispiel. Was ändert sich dadurch?"
            case .signal(let wort):
                return "Ich finde das Wort «\(wort)». " + teil.frage
            case .offen:
                return teil.tipp
            }
        }
    }

    public enum Änderung: String, Equatable, Sendable {
        case gleich = "Unverändert"
        case neu = "Neu"
        case entfernt = "Entfernt"
        case form = "Gleiche Wortfolge, andere Schreibweise oder Zeichen"
        case verneinung = "Verneinung verändert. Was bedeutet der Satz jetzt?"
        case anders = "Wortfolge verändert"
    }

    private struct Blatt: Sendable {
        var texte = [Teil: String]()
        var früher: [Teil: String]?
        var hilfen = [Teil: Int]()
        var vorDemSchreiben = [Teil: [Teil: Int]]()
        var geprüft = false
        var schutz: Hausblatt.Hinweis?
    }

    public let thema: Thema
    public private(set) var folge = false
    private var erstes = Blatt()
    private var zweites = Blatt()
    private var blatt: Blatt {
        get { folge ? zweites : erstes }
        set { if folge { zweites = newValue } else { erstes = newValue } }
    }

    public init(thema: Thema = .eigen) { self.thema = thema }

    public var auftrag: Auftrag {
        switch (thema, folge) {
        case (.eigen, false):
            Auftrag("Wähle eine Frage aus deiner Aufgabe. Wie entscheidest du dich? Die Hilfe zeigt ein anderes Thema aus dem Schulalltag.",
                    "Ich möchte einen Spieletausch in der Klasse.",
                    "Dann können wir viele Spiele ausprobieren.",
                    "Am Freitag könnte ein Legespiel gegen ein Kartenspiel getauscht werden.",
                    "Einige möchten ihr Lieblingsspiel lieber behalten.")
        case (.eigen, true):
            Auftrag("Vor dem Schulhaus ist eine Fläche frei. Was soll dort entstehen? Begründe deine Wahl für eine andere Klasse.",
                    "Ich schlage einen Platz zum Zeichnen vor.",
                    "Dort können viele zusammen ein grosses Bild gestalten.",
                    "Zum Beispiel könnte jede Gruppe ein Stück einer langen Kreideschlange zeichnen.",
                    "Wer dort Fangen spielt, braucht auch Platz.")
        case (.pause, false):
            Auftrag("Soll es auf dem Pausenplatz eine ruhige Ecke geben? Erkläre deinen Vorschlag.",
                    "Ich wünsche mir eine Ruhezone.",
                    "Dort könnten wir einander besser zuhören.",
                    "Bei einem Gespräch auf der Bank müssten wir dann weniger laut sprechen.",
                    "Für Ballspiele wäre etwas weniger Platz übrig.")
        case (.pause, true):
            Auftrag("Im Schulhaus gibt es nur einen freien Raum. In der Mittagspause möchten einige darin tanzen und andere lesen. Welche Regel schlägst du vor?",
                    "Ich würde den Raum an verschiedenen Tagen anders nutzen.",
                    "So hätte jede Gruppe Zeit für ihren Wunsch.",
                    "Am Montag könnte Musik laufen und am Dienstag wäre Lesetag.",
                    "Manche Kinder bleiben nur montags zum Mittagessen.")
        case (.bücher, false):
            Auftrag("Die Klasse darf ein Buch kaufen. Soll es eine Geschichte oder ein Sachbuch sein?",
                    "Ich würde ein Sachbuch über Tiere kaufen.",
                    "Damit könnten wir unsere Fragen zu Tieren nachschlagen.",
                    "Wenn wir Federn im Hof finden, könnten wir die Bilder im Buch vergleichen.",
                    "Einige wollen lieber eine Geschichte zum Vorlesen.")
        case (.bücher, true):
            Auftrag("Die Bibliothek hat noch ein freies Regal. Soll es für Rätselhefte oder für Comics sein? Begründe deinen Vorschlag in einer kurzen Nachricht.",
                    "Ich würde Comics ins Regal stellen.",
                    "Die Bilder können beim Verstehen helfen.",
                    "An einem gezeichneten Gesicht kann man manchmal sehen, wie sich die Figur fühlt.",
                    "Wer lieber knobelt, würde sich über Rätsel freuen.")
        case (.garten, false):
            Auftrag("Was soll in das letzte Beet des Schulgartens kommen? Begründe deine Wahl.",
                    "Wir könnten Kräuter pflanzen.",
                    "Damit hätten wir verschiedene Düfte zum Vergleichen.",
                    "Eine Gruppe könnte den Duft von Minze beschreiben und eine andere den von Rosmarin.",
                    "Einige möchten lieber bunte Blumen sehen.")
        case (.garten, true):
            Auftrag("Für das Gartenfest ist nur noch ein Tisch frei. Welche Idee für diesen Tisch würdest du dem Festteam vorstellen?",
                    "Ich würde einen Tisch für Pflanzenschilder einrichten.",
                    "So könnten Gäste bei der Beschriftung des Gartens helfen.",
                    "Zum Beispiel könnte eine Gruppe kleine Schilder für die Bohnen malen.",
                    "Das Team für das Buffet braucht vielleicht auch noch Platz.")
        }
    }

    /// Jeder Teil kann für sich eine Bitte um Hilfe sein. Zusätzlich
    /// den späteren Lesetext prüfen, auch wenn «hilf» und «mir» getrennt sind.
    public var schutz: Hausblatt.Hinweis? { blatt.schutz }

    public var geprüft: Bool { blatt.geprüft }
    public var hatVergleich: Bool { blatt.früher != nil }
    public var hatText: Bool { blatt.texte.values.contains { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty } }
    public var hatEntwürfe: Bool {
        !erstes.texte.isEmpty || !zweites.texte.isEmpty || erstes.früher != nil || zweites.früher != nil
    }

    public func text(_ teil: Teil) -> String { blatt.texte[teil] ?? "" }
    public func vorher(_ teil: Teil) -> String? { blatt.früher.map { $0[teil] ?? "" } }

    /// Überlange Eingaben werden nicht automatisch gekürzt und übernommen.
    @discardableResult public mutating func ändern(_ teil: Teil, _ wert: String) -> Bool {
        guard wert.utf8.count <= 1_024, wert.count <= 240 else { return false }
        let alt = text(teil)
        if wert == alt { return true }
        // Eine erst später geöffnete Hilfe ändert die Beobachtung zu
        // einer schon geschriebenen Wortfolge auch nach einem Punkt nicht.
        if wert.isEmpty {
            blatt.texte[teil] = nil
            blatt.vorDemSchreiben[teil] = nil
        } else {
            if Self.wörter(alt) != Self.wörter(wert) {
                let offen = blatt.hilfen
                blatt.vorDemSchreiben[teil] = offen
            }
            blatt.texte[teil] = wert
        }
        let teile = Teil.allCases.map { text($0) }
        blatt.schutz = Lernsuche.schreibschutz(teile + [teile.joined(separator: " ")])
        blatt.geprüft = false
        return true
    }

    public mutating func prüfen() { blatt.geprüft = schutz == nil }
    public mutating func wechseln() { folge.toggle() }

    public mutating func merken() {
        guard hatText, schutz == nil else { return }
        blatt.früher = blatt.texte
    }

    public mutating func verwerfen() { self = Self(thema: thema) }

    public func stufe(_ teil: Teil) -> Int { blatt.hilfen[teil] ?? 0 }
    public mutating func helfen(_ teil: Teil) {
        blatt.hilfen[teil] = min(3, stufe(teil) + 1)
    }

    public func hilfe(_ teil: Teil) -> [String] {
        Array([teil.tipp, teil.anfang, "Eine Möglichkeit. " + auftrag.idee(teil)].prefix(stufe(teil)))
    }

    private static let nein: Set<String> = ["nicht", "nie", "kein", "keine", "keinen", "keinem", "keiner", "keines", "niemals"]
    private static func wörter(_ text: String) -> [String] {
        text.lowercased().split { !$0.isLetter && !$0.isNumber }.map(String.init)
    }
    private static func verneint(_ a: [String], _ b: [String]) -> Bool {
        let ohne = a.filter { !nein.contains($0) }
        return !ohne.isEmpty && a != b && ohne == b.filter { !nein.contains($0) }
    }

    // Nur einfache Satzgrenzen. Zitate, Datumsangaben und Abkürzungen
    // können Satznummern verfälschen. Im Zweifel bleibt der normale Tipp.
    private static func sätze(_ text: String) -> [[String]] {
        guard !text.contains(where: { "«»„“”\"…".contains($0) }) else { return [] }
        var liste = [[String]]()
        var start = text.startIndex
        for i in text.indices where ".!?".contains(text[i]) {
            let danach = text.index(after: i)
            guard danach == text.endIndex || text[danach].isWhitespace else { continue }
            let satz = wörter(String(text[start..<i]))
            guard let ende = satz.last else { return [] }
            if text[i] == ".", danach != text.endIndex,
               ende.count == 1 || ende.last?.isNumber == true || ["dr", "nr", "bzw", "usw", "ca"].contains(ende) {
                return []
            }
            liste.append(satz)
            start = danach
        }
        let rest = wörter(String(text[start...]))
        if !rest.isEmpty { liste.append(rest) }
        return liste
    }

    private func satzvergleich(_ teil: Teil) -> Befund? {
        let hier = Self.sätze(text(teil))
        var wiederholung: Befund?
        for anderes in Teil.allCases where anderes != teil {
            let dort = Self.sätze(text(anderes))
            guard hier.count > 1 || dort.count > 1 else { continue }
            for (i, a) in hier.enumerated() {
                guard a.filter({ !Self.nein.contains($0) && $0.contains(where: \.isLetter) }).count >= 3 else { continue }
                for (j, b) in dort.enumerated() {
                    if Self.verneint(a, b) {
                        return .satzvergleich(anderes, hier: i + 1, dort: j + 1, verneinung: true)
                    }
                    if a == b && wiederholung == nil {
                        wiederholung = .satzvergleich(anderes, hier: i + 1, dort: j + 1, verneinung: false)
                    }
                }
            }
        }
        return wiederholung
    }

    public func änderung(_ teil: Teil) -> Änderung? {
        guard schutz == nil, let alt = vorher(teil) else { return nil }
        let neu = text(teil)
        if alt == neu { return .gleich }
        let leerAlt = alt.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        let leerNeu = neu.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        if leerAlt && leerNeu { return .gleich }
        if leerAlt { return .neu }
        if leerNeu { return .entfernt }
        let a = Self.wörter(alt), b = Self.wörter(neu)
        if a == b { return .form }
        return Self.verneint(a, b) ? .verneinung : .anders
    }

    public func befund(_ teil: Teil) -> Befund? {
        guard geprüft else { return nil }
        let wert = text(teil).trimmingCharacters(in: .whitespacesAndNewlines)
        if wert.isEmpty { return .leer }
        guard wert.contains(where: \.isLetter) else { return .ohneWort }
        let w = Self.wörter(wert)
        for anderes in Teil.allCases where anderes != teil {
            let daneben = Self.wörter(text(anderes))
            if w == daneben { return .wiederholt(anderes) }
            if Self.verneint(w, daneben) { return .verneinung(anderes) }
        }
        let offen = blatt.vorDemSchreiben[teil] ?? [:]
        for anderes in Teil.allCases {
            guard let stufe = offen[anderes], stufe >= 2 else { continue }
            if w == Self.wörter(anderes.anfang) { return .satzanfang }
            if stufe == 3 {
                let idee = Self.wörter(auftrag.idee(anderes))
                if w == idee { return .wortfolgeWieImBeispiel }
                if Self.verneint(w, idee) { return .verneinungZumBeispiel }
            }
        }
        if let vergleich = satzvergleich(teil) { return vergleich }
        let signale: [String]
        switch teil {
        case .meinung: signale = ["finde", "möchte", "sollten", "soll", "schlage"]
        case .grund: signale = ["weil", "denn", "nämlich", "daher", "darum"]
        case .beispiel: signale = ["beispielsweise", "etwa", "beispiel"]
        case .einwand: signale = ["aber", "jedoch", "andererseits", "trotzdem"]
        }
        if let signal = signale.first(where: w.contains) { return .signal(signal) }
        return .offen
    }
}
