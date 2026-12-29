/// Zwei Freilaufpläne in einem begrenzten Modell. Eine freie Passlinie kann
/// horizontal oder vertikal verlaufen. Das zweite Feld hängt vom ersten Plan ab.
public struct Taktikfeld: Sendable, Equatable {
    public struct Vergleich: Equatable, Sendable {
        public let weg: [Int]
        public let hilfe: Int
        public let hinweis: String?
        public var passt: Bool { hinweis == nil }
    }

    public let klasse, breite, ball, start, budget: Int
    public private(set) var deckung: Set<Int>
    public private(set) var weg = [Int]()
    public private(set) var hilfe = 0
    public private(set) var erster: Vergleich?
    public private(set) var aktuell: Vergleich?
    public private(set) var vorWechsel: Vergleich?
    public private(set) var vorWechselErster: Vergleich?
    public private(set) var meldung: String?

    /// Ein abgewiesener Zug ändert den geprüften Weg nicht.
    public var rückmeldung: String? {
        guard let meldung, let hinweis = aktuell?.hinweis, meldung != hinweis else { return meldung }
        return meldung + " Zum bisherigen Pass. " + hinweis
    }

    public var ort: Int { weg.last ?? start }
    public var zweite: Bool { vorWechsel != nil }
    public var gelöst: Bool { aktuell?.passt == true }
    public var felder: Range<Int> { 0..<(breite * breite) }
    public var rest: Int { budget - weg.count }
    public var anweisung: String {
        var s = "Laufe vom Start " + name(start) + " zu einem freien Feld. Von dort soll dein Team dir den Ball aus " + name(ball) + " zupassen."
        if let alt = vorWechsel?.weg.last {
            s = "Die Abwehr steht jetzt auch auf deinem bisherigen Ziel " + name(alt) + ". Finde einen neuen Weg. " + s
        }
        return s + " Du hast höchstens \(budget) Schritte. Gehe nur nach oben, unten, links oder rechts. Besuche jedes Feld nur einmal. Betritt weder den Ball noch die Abwehr. Der Pass geht gerade in einer Reihe oder Spalte, ohne Abwehr dazwischen."
    }

    public init?(klasse: Int) {
        self.klasse = klasse
        switch klasse {
        case 1: (breite, ball, start, deckung, budget) = (3, 0, 4, [], 2)
        case 2: (breite, ball, start, deckung, budget) = (3, 8, 0, [4], 3)
        case 3: (breite, ball, start, deckung, budget) = (4, 3, 12, [6], 4)
        case 4: (breite, ball, start, deckung, budget) = (4, 12, 3, [9, 10], 5)
        case 5: (breite, ball, start, deckung, budget) = (4, 0, 15, [3, 5, 10], 6)
        case 6: (breite, ball, start, deckung, budget) = (5, 4, 20, [6, 12, 15, 18], 7)
        default: return nil
        }
    }

    public func name(_ i: Int) -> String {
        guard felder.contains(i) else { return "Ausserhalb" }
        return ["A", "B", "C", "D", "E"][i % breite] + String(i / breite + 1)
    }

    public func beschreibung(_ i: Int) -> String {
        let titel = name(i)
        if i == ball { return titel + " · Ball" }
        if deckung.contains(i) { return titel + " · Abwehr" }
        if i == start { return titel + (weg.isEmpty ? " · Start, hier bist du" : " · Start") }
        if let n = weg.firstIndex(of: i) { return titel + " · Schritt \(n + 1)" + (i == ort ? ", hier bist du" : "") }
        return titel + " · frei"
    }

    public func spur(_ route: [Int]) -> String {
        ([start] + route).map(name).joined(separator: " → ")
    }

    private func sperre(_ i: Int) -> String? {
        guard felder.contains(i) else { return "Bleibe im Spielfeld." }
        if i == ball { return "Dort steht dein Team mit dem Ball. Suche einen Ort zum Annehmen." }
        if deckung.contains(i) { return "Auf \(name(i)) steht die Abwehr. Weiche auf ein freies Feld aus." }
        if i == start || weg.contains(i) { return "Du warst schon auf \(name(i)). Nimm den letzten Schritt zurück oder suche einen neuen Weg." }
        if rest == 0 {
            return aktuell == nil
                ? "Deine Schritte sind aufgebraucht. Prüfe den Pass oder nimm einen Schritt zurück."
                : "Deine Schritte sind aufgebraucht. Nimm einen Schritt zurück und ändere deinen Weg."
        }
        if abs(i % breite - ort % breite) + abs(i / breite - ort / breite) != 1 {
            return "Von \(name(ort)) führt kein einzelner Schritt nach \(name(i)). Die beiden Felder müssen eine Seite teilen."
        }
        return nil
    }

    private func passhindernis(_ i: Int) -> String? {
        guard i / breite == ball / breite || i % breite == ball % breite else {
            return "Von \(name(ball)) nach \(name(i)) wäre der Pass schräg. Suche dieselbe Reihe oder Spalte wie der Ball."
        }
        let sprung = i / breite == ball / breite ? 1 : breite
        for p in stride(from: min(i, ball) + sprung, to: max(i, ball), by: sprung) where deckung.contains(p) {
            return "Dein Ziel ist frei, aber die Abwehr auf \(name(p)) steht zwischen dir und dem Ball."
        }
        return nil
    }

    /// Nur nach ausdrücklichem Wunsch. Kürzester ergänzbarer Weg ohne
    /// Wiederbetreten einer Zone, auch bei bereits gelegtem Teilweg.
    var fortsetzung: [Int]? {
        if !weg.isEmpty && passhindernis(ort) == nil { return [] }
        var queue = [(ort, [Int]())]
        var gesehen = Set(weg).union(deckung).union([start, ball])
        var n = 0
        while n < queue.count {
            let (von, bisher) = queue[n]
            n += 1
            if bisher.count == rest { continue }
            for i in felder where !gesehen.contains(i) {
                if abs(i % breite - von % breite) + abs(i / breite - von / breite) != 1 { continue }
                gesehen.insert(i)
                let neu = bisher + [i]
                if passhindernis(i) == nil { return neu }
                queue.append((i, neu))
            }
        }
        return nil
    }

    public var tipp: String? {
        guard hilfe > 0 else { return nil }
        if hilfe == 1 { return "Folge vom Ball aus jeder Reihe und Spalte bis zur ersten Abwehr oder zum Spielfeldrand. Welches freie Feld auf dieser Linie kannst du erreichen?" }
        guard let route = fortsetzung else {
            var probe = self
            while !probe.weg.isEmpty {
                probe.zurück()
                if let neu = probe.fortsetzung {
                    let n = weg.count - probe.weg.count
                    let anfang = n == 1 ? "Nimm einen Schritt zurück" : "Nimm \(n) Schritte zurück"
                    let rückweg = anfang + " bis " + name(probe.ort) + "."
                    if hilfe == 2 { return rückweg + " Suche dort eine freie Passlinie." }
                    let pfad = ([probe.ort] + neu).map(name).joined(separator: " → ")
                    return rückweg + (neu.isEmpty ? " Von dort ist der Pass frei." : " Versuche dann diesen Weg · " + pfad + ".")
                }
            }
            return "Beginne noch einmal am Start und prüfe die Passlinie."
        }
        guard let erster = route.first else { return "Von hier ist die Passlinie frei. Prüfe deinen Plan." }
        if hilfe == 2 { return "Ein möglicher nächster Schritt ist \(name(erster))." }
        return "Eine mögliche Fortsetzung ab hier · " + ([ort] + route).map(name).joined(separator: " → ")
    }

    public mutating func gehen(_ i: Int) {
        guard !gelöst else { return }
        if let fehler = sperre(i) { meldung = fehler; return }
        weg.append(i)
        meldung = nil
        aktuell = nil
    }

    public mutating func zurück(alles: Bool = false) {
        guard !gelöst, !weg.isEmpty else { return }
        if alles { weg.removeAll() } else { weg.removeLast() }
        aktuell = nil
        meldung = nil
    }

    public mutating func helfen() {
        if !gelöst, hilfe < 3 { hilfe += 1 }
    }

    public mutating func prüfen() {
        guard !gelöst, !weg.isEmpty, aktuell == nil else { return }
        let v = Vergleich(weg: weg, hilfe: hilfe, hinweis: passhindernis(ort))
        if erster == nil { erster = v }
        aktuell = v
        meldung = v.hinweis ?? "Freier Pass von \(name(ball)) nach \(name(ort)). Wie erkennst du, dass der Weg offen ist?"
    }

    public mutating func wechseln() {
        guard !zweite, gelöst else { return }
        vorWechsel = aktuell
        vorWechselErster = erster
        deckung.insert(ort)
        weg.removeAll()
        (hilfe, erster, aktuell, meldung) = (0, nil, nil, nil)
    }
}
