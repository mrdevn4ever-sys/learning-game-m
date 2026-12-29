import Foundation

/// Ein eigenes Blatt pro Ausflug. Die Ankunft hängt allein vom gemeinsamen
/// Betrachten der drei Halte ab. Hilfe und Auswahl ändern die Ortswahl nie.
public struct Ausflug: Equatable, Sendable {
    public enum Weg: String, CaseIterable, Codable, Sendable {
        case zug, schiff
        public var name: String { self == .zug ? "Zug" : "Schiff" }
    }

    public enum Ort: String, CaseIterable, Codable, Sendable {
        case brücke, see, turm
        public var name: String {
            switch self {
            case .brücke: "Kapellbrücke"
            case .see: "Seeufer"
            case .turm: "Wasserturm"
            }
        }
        public var idee: String {
            switch self {
            case .brücke: "Zeichne eine Brücke. Wo braucht dein Weg eine Stütze?"
            case .see: "Lege mit dem Finger drei Wellen in die Luft. Welche ist am höchsten?"
            case .turm: "Zeichne einen Turm am Wasser. Wie sieht sein Spiegelbild aus?"
            }
        }
    }

    public enum Schritt: Codable, Equatable, Sendable {
        case fahren(Weg), tipp, wählen(Int), prüfen, weiter, zurKarte
        case vormerken(Weg), ort(Ort), eintragen
    }

    public struct Halt: Equatable, Sendable {
        public let aufgabe: Fahrplan
        public fileprivate(set) var hilfe = false
        public fileprivate(set) var wahl: Int?
        public fileprivate(set) var bestätigt = false

        /// Nur die eigene noch offene Wahl. Keine Lösung und keine
        /// Vermutung über den gewählten Rechenweg.
        public var offeneWahl: String? {
            guard !bestätigt, let wahl, aufgabe.antworten.indices.contains(wahl) else { return nil }
            return aufgabe.antworten[wahl]
        }

        public var rückmeldung: String? {
            guard bestätigt, let wahl else { return nil }
            let start = wahl == aufgabe.richtig ? "Deine Wahl passt." : aufgabe.fehler[wahl]
            return start + " " + aufgabe.erklärung
        }

        public var lesetext: String {
            var teile = [aufgabe.ort, aufgabe.frage] + aufgabe.antworten
            if hilfe { teile.append("Tipp. " + aufgabe.tipp) }
            if let wahl { teile.append("Deine Wahl. " + aufgabe.antworten[wahl]) }
            if let rückmeldung { teile.append(rückmeldung) }
            return teile.joined(separator: ". ")
                .replacingOccurrences(of: #"\b(\d\d):(\d\d)\b"#, with: "$1 Uhr $2", options: .regularExpression)
        }
    }

    public struct Fahrt: Equatable, Sendable {
        public let weg: Weg
        public fileprivate(set) var halte: [Halt]
        public fileprivate(set) var position = 0
        public var fertig: Bool { position == halte.count }
        public var halt: Halt? { fertig ? nil : halte[position] }

        /// Dieselbe Ausgangslage wieder aufbauen, auch bei einer später
        /// aufgeschlagenen Buchseite. Nur bestätigte Halte sind zugänglich.
        public func nachlegen(klasse: Int, halt index: Int) -> Reisematerial? {
            guard halte.indices.contains(index), halte[index].bestätigt,
                  halte.map(\.aufgabe) == Fahrplan.karten(weg, klasse: klasse) else { return nil }
            return Reisematerial(klasse: klasse, weg: weg, halt: index, neu: false,
                                 frage: halte[index].aufgabe.frage)
        }

        fileprivate mutating func ändern(_ schritt: Schritt) -> Bool {
            guard var blatt = halt else { return false }
            if schritt == .weiter {
                guard blatt.bestätigt else { return false }
                position += 1
                return true
            }
            guard !blatt.bestätigt else { return false }
            switch schritt {
            case .tipp:
                guard !blatt.hilfe else { return false }
                blatt.hilfe = true
            case .wählen(let i):
                guard blatt.aufgabe.antworten.indices.contains(i), blatt.wahl != i else { return false }
                blatt.wahl = i
            case .prüfen:
                guard blatt.wahl != nil else { return false }
                blatt.bestätigt = true
            default: return false
            }
            halte[position] = blatt
            return true
        }
    }

    public let kanton: Reisekanton
    public let klasse, nummer: Int
    public private(set) var fahrten = [Fahrt]()
    public private(set) var aktiv: Weg?
    public private(set) var vorgemerkt: Weg?
    public private(set) var ort: Ort?
    public private(set) var eintrag: Int64?
    public var fahrt: Fahrt? { fahrten.first { $0.weg == aktiv } }
    public var buchfahrt: Fahrt? { fahrten.first { $0.weg == vorgemerkt } }
    public var angekommen: Bool { !fahrten.isEmpty && fahrten.allSatisfy(\.fertig) }
    public var ortswahl: [Ort] { angekommen && vorgemerkt != nil && eintrag == nil ? Ort.allCases : [] }
    public var seitentitel: String {
        guard let weg = vorgemerkt, let ort else { return "Nach Luzern" }
        return "Mit dem " + weg.name + " nach Luzern · " + ort.name
    }

    public var hinweis: String {
        guard let fahrt, let halt = fahrt.halt else {
            if angekommen { return "Du bist in Luzern. Wähle deine Seite für das Reisebuch." }
            return "Auf deiner Karte wartet ein angefangener Weg."
        }
        let stand = halt.bestätigt ? "Lies die Erklärung." :
            halt.wahl != nil ? "Deine Wahl ist noch offen." : "Hier geht es weiter."
        return "\(fahrt.weg.name) · Halt \(fahrt.position + 1) von 3. " + stand
    }

    fileprivate mutating func ändern(_ schritt: Schritt, zeit: Int64) -> Bool {
        guard eintrag == nil else { return false }
        if let aktiv, let i = fahrten.firstIndex(where: { $0.weg == aktiv }) {
            if schritt == .zurKarte { self.aktiv = nil; return true }
            guard fahrten[i].ändern(schritt) else { return false }
            if fahrten[i].fertig { self.aktiv = nil }
            return true
        }
        switch schritt {
        case .fahren(let weg):
            if let f = fahrten.first(where: { $0.weg == weg }) {
                guard !f.fertig else { return false }
            } else {
                let karten = Fahrplan.karten(weg, klasse: klasse)
                guard karten.count == 3 else { return false }
                fahrten.append(Fahrt(weg: weg, halte: karten.map { Halt(aufgabe: $0) }))
            }
            aktiv = weg
            vorgemerkt = nil
            ort = nil
        case .vormerken(let weg):
            guard angekommen, vorgemerkt != weg, fahrten.contains(where: { $0.weg == weg }) else { return false }
            vorgemerkt = weg
        case .ort(let ziel):
            guard ortswahl.contains(ziel), ort != ziel else { return false }
            ort = ziel
        case .eintragen:
            guard angekommen, buchfahrt != nil, ort != nil else { return false }
            eintrag = zeit
        default: return false
        }
        return true
    }

    /// Nur bestätigte Wahlen und die ausdrücklich übernommene Seite.
    public var bericht: String? {
        var zeilen = [String]()
        for f in fahrten {
            for h in f.halte where h.bestätigt {
                guard let wahl = h.wahl, let text = h.rückmeldung else { continue }
                zeilen.append(f.weg.name + " · " + h.aufgabe.ort + " · " + h.aufgabe.frage)
                zeilen.append("Gewählt wurde «" + h.aufgabe.antworten[wahl] + "».")
                zeilen.append(h.hilfe ? "Tipp geöffnet." : "Kein Tipp am Halt geöffnet. Andere Hilfen sind unbekannt.")
                zeilen.append(text)
            }
        }
        guard !zeilen.isEmpty else { return nil }
        if eintrag != nil { zeilen.append("Meine Reiseseite · " + seitentitel) }
        let kopf = "\(kanton.rawValue) · \(klasse). Klasse · Ausflug \(nummer) · Spielplan"
        return ([kopf] + zeilen).joined(separator: "\n")
    }
}

public struct Reisealbum: Equatable, Sendable {
    public private(set) var revision = 0
    public private(set) var ausflüge = [Ausflug]()

    public func offen(_ kanton: Reisekanton, _ klasse: Int) -> Ausflug? {
        ausflüge.last { $0.kanton == kanton && $0.klasse == klasse && $0.eintrag == nil }
    }

    public func seiten(_ kanton: Reisekanton, _ klasse: Int) -> [Ausflug] {
        ausflüge.reversed().filter { $0.kanton == kanton && $0.klasse == klasse && $0.eintrag != nil }
    }

    mutating func anwenden(_ schritt: Ausflug.Schritt, kanton: Reisekanton, klasse: Int,
                           stand: Int, zeit: Int64) -> Bool {
        guard revision == stand else { return false }
        if let i = ausflüge.lastIndex(where: { $0.kanton == kanton && $0.klasse == klasse && $0.eintrag == nil }) {
            guard ausflüge[i].ändern(schritt, zeit: zeit) else { return false }
        } else {
            guard case .fahren = schritt else { return false }
            var neu = Ausflug(kanton: kanton, klasse: klasse, nummer: ausflüge.count + 1)
            guard neu.ändern(schritt, zeit: zeit) else { return false }
            ausflüge.append(neu)
        }
        revision += 1
        return true
    }
}
