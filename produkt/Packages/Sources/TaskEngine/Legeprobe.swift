/// Eigene Eingabe und sichtbare Anordnung getrennt prüfen. Kein Rückschluss
/// auf eine Strategie aus der eingegebenen Zahl. Die Skizze wird nicht gelesen.
public struct Legeprobe: Sendable, Equatable {
    public enum Runde: Int, CaseIterable, Sendable {
        case punkte, knöpfe, wechsel, zug, anschluss
        public var mengen: (Int, Int) {
            switch self {
            case .punkte: (7, 5)
            case .knöpfe: (8, 7)
            case .wechsel: (9, 6)
            case .zug: (8, 5)
            case .anschluss: (8, 6)
            }
        }
        public var auftrag: String {
            switch self {
            case .punkte: "Wie viel sind 7 und 5 zusammen?"
            case .knöpfe: "Wie zählst du 8 und 7 zusammen?"
            case .wechsel: "Zeige jetzt deinen Weg für 9 und 6."
            case .zug: "Eine Gruppe mit 8 Kindern und eine mit 5 Kindern steigen ein. Jedes Kind braucht einen Sitzplatz. Wie viele Plätze brauchen sie zusammen?"
            case .anschluss: "Zeige deinen Weg für 8 und 6. Wie viele sind es zusammen?"
            }
        }
    }

    public enum Bild: Equatable, Sendable {
        case frei, mengenPrüfen, gelegt, zehn(Int), doppelt(Int, Int), anders
    }

    public struct Vergleich: Equatable, Sendable {
        public let zahlPasst: Bool?
        public let bild: Bild
        public var text: String {
            let ergebnis: String
            switch zahlPasst {
            case true: ergebnis = "Deine Zahl stimmt."
            case false: ergebnis = "Prüfe deine Zahl noch einmal."
            case nil: ergebnis = "Wenn du magst, schreibe eine ganze Zahl."
            }
            let bildtext: String
            switch bild {
            case .frei: bildtext = "Magst du zeigen, wie du darauf gekommen bist?"
            case .mengenPrüfen: bildtext = "Vergleiche jede deiner beiden Gruppen mit dem Auftrag."
            case .gelegt: bildtext = "Beide Mengen passen. Zähle sie zusammen oder ordne sie neu."
            case .zehn(let rest): bildtext = "Eine Gruppe hat zehn, daneben liegen \(rest). Was ergibt das zusammen?"
            case .doppelt(let gruppe, 0): bildtext = "Zweimal \(gruppe). Beide Gruppen sind gleich gross."
            case .doppelt(let gruppe, let rest): bildtext = "Zweimal \(gruppe) und noch \(rest). Zeige, woher der Rest kommt."
            case .anders: bildtext = "Dein Bild hat noch alle Plättchen. Erkläre, wie du sie jetzt zählst."
            }
            return ergebnis + " " + bildtext
        }
    }

    public let runde: Runde
    public private(set) var kreise = 0
    public private(set) var ecken = 0
    public private(set) var verschoben = 0
    public private(set) var daneben = 0
    public var oben: Int { kreise + verschoben - daneben }
    public var unten: Int { ecken - verschoben }
    public var mengenPassen: Bool { kreise == runde.mengen.0 && ecken == runde.mengen.1 }
    public var kannHoch: Bool { mengenPassen && daneben == 0 && oben < 10 && unten > 0 }
    public var kannRunter: Bool { mengenPassen && daneben == 0 && unten < 10 && oben > 0 }
    // Nach einem Zug nach unten sind oben weiterhin ausschliesslich
    // Kreise. So ist auch bei 9 + 6 der Weg 7 + 7 + 1 möglich.
    public var kannTrennen: Bool { mengenPassen && verschoben <= 0 && oben > 0 }

    public init(_ runde: Runde) { self.runde = runde }

    public mutating func lege(kreise: Int, ecken: Int) {
        guard (0...10).contains(kreise), (0...10).contains(ecken) else { return }
        self.kreise = kreise
        self.ecken = ecken
        zurücklegen()
    }

    public mutating func hoch() { if kannHoch { verschoben += 1 } }
    public mutating func runter() { if kannRunter { verschoben -= 1 } }
    public mutating func abtrennen() { if kannTrennen { daneben += 1 } }
    public mutating func zurücklegen() { verschoben = 0; daneben = 0 }

    public func prüfen(_ text: String) -> Vergleich {
        let zeichen = text.split(whereSeparator: \.isWhitespace)
        let wert = zeichen.count == 1 && zeichen[0].allSatisfy({ $0.isASCII && $0.isNumber }) ? Int(zeichen[0]) : nil
        let passt = wert.map { $0 == runde.mengen.0 + runde.mengen.1 }
        let stand: Bild
        if kreise + ecken == 0 { stand = .frei }
        else if !mengenPassen { stand = .mengenPrüfen }
        else if verschoben == 0 && daneben == 0 { stand = .gelegt }
        else if daneben == 0 && (oben == 10 || unten == 10) { stand = .zehn(min(oben, unten)) }
        else if oben == unten { stand = .doppelt(oben, daneben) }
        else { stand = .anders }
        return Vergleich(zahlPasst: passt, bild: stand)
    }
}
