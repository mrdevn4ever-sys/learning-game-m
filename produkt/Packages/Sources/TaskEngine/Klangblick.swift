import Foundation

/// Nur gespeicherte oder gerade sichtbare Raster vergleichen. Die Klasse
/// bewertet weder die Gestaltung noch eine gesungene oder geklatschte Folge.
public struct Klangblick: Equatable, Sendable {
    typealias Ton = Klangraster.Ton
    public let unterschiede: [String]
    public let auftrag: String?
    public var text: String {
        let liste = unterschiede.isEmpty ? ["Alle acht Plätze stimmen mit der Vorlage überein."] : unterschiede
        return (liste + [auftrag].compactMap { $0 }).joined(separator: " ")
    }

    static func wechsel(_ a: Ton, _ b: Ton, _ platz: Int, _ art: Klangraster.Zählweise? = nil) -> String {
        let start = "Schlag \(platz) · "
        if art != nil {
            if a == .pause { return start + "In der ersten Folge steht ein Strich. In der zweiten beginnt hier \(b.name)." }
            if b == .pause { return start + "In der ersten Folge beginnt \(a.name). In der zweiten steht hier ein Strich, also kein neuer Einsatz." }
        }
        if a == .pause { return start + "Aus der Pause wird \(b.name)." }
        if b == .pause { return start + "Statt \(a.name) ist hier eine Pause." }
        let richtung = b.hertz > a.hertz ? "höher" : "tiefer"
        return start + "\(b.name) klingt \(richtung) als \(a.name)."
    }

    init(_ a: [Ton], _ b: [Ton], code: String?, art: Klangraster.Zählweise? = nil) {
        let lesart = art ?? code.flatMap { Klangraster.zählweise($0, a.map(\.rawValue).joined()) }
        unterschiede = a.indices.compactMap { a[$0] == b[$0] ? nil : Self.wechsel(a[$0], b[$0], $0 + 1, lesart) }
        auftrag = code.flatMap { Self.impuls($0, a, b) }
    }

    private static func impuls(_ code: String, _ a: [Ton], _ b: [Ton]) -> String? {
        let anfang = a.prefix(4) == b.prefix(4)
        let ende = a.suffix(4) == b.suffix(4)
        switch (code, a.map(\.rawValue).joined()) {
        case ("MU.1.B.1.1c", "CDE-DCE-"):
            guard anfang && b[7] == .pause else { return "Lass den Anfang und beide Pausen stehen. Arbeite an den Plätzen fünf bis sieben." }
            if let i = (4...6).first(where: { ![Ton.c, .d, .e].contains(b[$0]) }) {
                return "Wähle für Schlag \(i + 1) einen Ton aus C, D und E."
            }
            if let i = (4...6).first(where: { a[$0] == b[$0] }) {
                return "Auf Schlag \(i + 1) steht noch der alte Ton. Welcher andere Ton aus C, D und E passt für dich?"
            }
            return "Alle drei Schlusstöne sind neu und liegen zwischen C und E. Singe beide Wege auf «la»."
        case ("MU.2.B.1.b", "DG-EFCC-"):
            guard anfang else { return "Vergleiche zuerst die Plätze eins bis vier. Sie sollen gleich bleiben." }
            return ende ? "Welchen Platz ab fünf möchtest du verändern?" : "Die ersten vier Schläge bleiben gleich. Spiele beide Folgen vor. Bis wohin erkennt jemand den Anfang?"
        case ("MU.4.B.1.2a", "E-GDEF-C"):
            for start in [0, 4] {
                let alt = start == 0 ? 1 : 6
                let neu = (start..<(start + 4)).filter { b[$0] == .pause }
                guard neu.count == 1, abs(neu[0] - alt) == 1 else {
                    let teil = start == 0 ? "ersten" : "zweiten"
                    return "Lass in der \(teil) Hälfte genau eine Pause. Schiebe sie von Platz \(alt + 1) einen Schritt nach links oder rechts."
                }
            }
            return "Beide Pausen sind um einen Platz gewandert. Klatsche wieder auf zwei und vier."
        case ("MU.4.B.1.2b", "EC-DFFGE"):
            if b[1] != .g { return "Setze auf Schlag zwei ein G. Wie ändert sich die Richtung von E aus?" }
            if let i = a.indices.first(where: { $0 != 1 && a[$0] != b[$0] }) {
                return "Auf Schlag zwei steht G. Vergleiche auch Schlag \(i + 1). Dort soll die Vorlage bleiben."
            }
            return "Nur der zweite Ton wechselt. Von E nach C geht es abwärts, von E nach G aufwärts."
        case ("MU.5.A.1.c", "CDG--ECD"):
            if ende { return "Wie soll die Fahrt nach dem Halt klingen? Probiere in der zweiten Hälfte eine Änderung." }
            return anfang ? "Der Anfang bleibt gleich. Was erzählt die neue zweite Hälfte über deine Fahrt?" : "Du hast beide Hälften verändert. Wie klingt die Weiterfahrt mit dem alten Anfang?"
        case ("MU.5.C.1.a", "CD-EGC-D"):
            if b[7] == .pause { return "Jetzt endet die Folge mit einer Pause. Welchen Ton möchtest du am Schluss summen?" }
            return b[7] == .d ? "Der letzte Ton ist noch D. Suche einen anderen Schlusston." : "Jetzt endet die Folge auf \(b[7].name). Wie fühlt sich dieser Schluss im Vergleich zu D an?"
        default: return nil
        }
    }
}

/// Kurze freiwillige Hörvergleiche nach der ersten Abgabe. Kein Eintrag
/// im Lernstand. Beide Tonfolgen lassen sich auch als Zeichen lesen.
public struct Klangfrage: Equatable, Sendable {
    public let erste, zweite: [Klangraster.Ton]
    private let art: Klangraster.Zählweise?
    public let stelle: Int
    public let teil: Int
    public var frage: String { "Zähle hier von eins bis vier. Auf welchem Schlag unterscheiden sich die beiden Folgen zum ersten Mal?" }
    public var bilder: String {
        func zeile(_ töne: [Klangraster.Ton]) -> String {
            töne.enumerated().map { i, t in
                String(i + 1) + " " + (t == .pause ? (art?.strich ?? t.name) : t.name)
            }.joined(separator: ", ")
        }
        return "Erste Folge · " + zeile(erste) + ".\nZweite Folge · " + zeile(zweite) + "."
    }
    public func klang(zweite wahl: Bool) -> Data { Klangraster.wav(wahl ? zweite : erste, schnell: false) }
    public func antwort(_ n: Int) -> String? {
        guard (1...4).contains(n) else { return nil }
        if n == stelle { return "Genau. " + Klangblick.wechsel(erste[n - 1], zweite[n - 1], n, art) }
        if n < stelle {
            return "Bis einschliesslich Schlag \(n) sind beide gleich. Zähle weiter und vergleiche den nächsten Platz."
        }
        if erste[n - 1] != zweite[n - 1] {
            return "Hier hörst du auch einen Unterschied. Wo beginnt die Verschiebung? Prüfe den Schlag davor."
        }
        return "Auf Schlag \(n) steht zweimal dasselbe. Suche den ersten Unterschied weiter vorne."
    }

    fileprivate init?(_ töne: [Klangraster.Ton], teil: Int, art: Klangraster.Zählweise?) {
        self.art = art
        let start = (teil - 1) * 4
        let a = Array(töne[start..<(start + 4)])
        let klingend = a.indices.filter { a[$0] != .pause }
        guard !klingend.isEmpty else { return nil }
        let seed = töne.enumerated().reduce(teil) { $0 + ($1.offset + 1) * Int($1.element.rawValue.utf8.first ?? 0) }
        let grenzen = (0..<3).filter { (a[$0] == .pause) != (a[$0 + 1] == .pause) }
        var b = a
        if teil == 2 && !grenzen.isEmpty {
            let i = grenzen[seed % grenzen.count]
            b.swapAt(i, i + 1)
            stelle = i + 1
        } else {
            let i = klingend[seed % klingend.count]
            let auswahl = Klangraster.Ton.allCases.filter { $0 != a[i] && $0 != .pause }
            b[i] = auswahl[(seed / 3) % auswahl.count]
            stelle = i + 1
        }
        erste = a
        zweite = b
        self.teil = teil
    }
}

public extension Klangraster {
    var klangfragen: [Klangfrage] {
        guard letzter != nil, !bearbeitet else { return [] }
        return [1, 2].compactMap { Klangfrage(spur(.vorlage), teil: $0, art: lesart) }
    }
    var nachbau: Klangblick? {
        guard let letzter, !bearbeitet else { return nil }
        return Klangblick(spur(.vorlage), letzter.felder, code: nil, art: lesart)
    }
    func gestaltung(_ code: String) -> Klangblick? {
        guard letzter != nil, let töne = gestaltet ? folge : variante else { return nil }
        return Klangblick(spur(.vorlage), töne, code: code, art: lesart)
    }
    enum Zählweise: Equatable, Sendable {
        case noten, silben
        public var strich: String { "Kein neuer Einsatz" }
        public var hinweis: String {
            switch self {
            case .noten: "Hier dauert die Note noch an. Setze einen Strich und zähle weiter."
            case .silben: "Halte die Silbe «ta» weiter. Setze einen Strich für den zweiten Platz."
            }
        }
        public var text: String {
            switch self {
            case .noten: "Klatsche am Anfang jeder Note. Zähle bei einem Strich weiter. Die halbe Note dauert vier Schritte, die Viertelnote zwei, jede Achtelnote einen. Die App spielt nur die Anfänge."
            case .silben: "Lies immer zwei Felder zusammen. Bei zwei Buchstaben sprichst du «ti-ti». Bei einem Buchstaben mit Strich hältst du «ta» über beide Felder. Die App ist beim Strich still, deine Stimme klingt weiter."
            }
        }
    }
    static func zählweise(_ code: String, _ motiv: String?) -> Zählweise? {
        switch (code, motiv) {
        case ("MU.6.B.1.c", "E---G-DC"): .noten
        case ("MU.6.A.1.1f", "EFD-G-CE"): .silben
        default: nil
        }
    }
}
