import Foundation

/// Geprüft wird bei einem eigenen Auftrag nur die Rechnung zu den
/// selbst gewählten Rollen. Aus Freitext oder Zeichnung folgt kein Befund.
public struct Sachweg: Equatable, Codable, Sendable {
    public enum Beginn: String, CaseIterable, Codable, Sendable {
        case suchen, zeichnen, rechnen, erklären
        public var text: String {
            switch self {
            case .suchen: "Ich suche noch einen Anfang"
            case .zeichnen: "Ich habe etwas gezeichnet oder gelegt"
            case .rechnen: "Ich habe schon gerechnet"
            case .erklären: "Ich habe schon eine Idee in Worten"
            }
        }
        public var einstieg: String {
            switch self {
            case .suchen: "Was soll am Schluss bekannt sein? Suche unten die passende Frage."
            case .zeichnen: "Zeige auf die Teile deines Bildes. Möchtest du etwas dazulegen, wegnehmen oder vergleichen?"
            case .rechnen: "Decke das Ergebnis kurz zu. Welche Geschichte könnte zu deiner Rechnung passen?"
            case .erklären: "Erzähle, was sich in deiner Geschichte verändert. Was möchtest du herausfinden?"
            }
        }
        public var frage: String {
            switch self {
            case .suchen: "Lies zuerst die Frage am Schluss. Was sollst du herausfinden?"
            case .zeichnen: "Zeige an deiner Skizze, was du schon weisst. Wo wäre Platz für das, was du suchst?"
            case .rechnen: "Was bedeutet jede Zahl in deiner Rechnung? Überlege, ob dein Ergebnis zur Frage passt."
            case .erklären: "Sag deine Idee noch einmal ohne Zahlen. Was passiert mit den Dingen?"
            }
        }
    }

    public enum Schritt: Equatable, Sendable {
        case anfang, modell, zahlen, zeichen, ergebnis, fertig
    }

    public enum Befund: Equatable, Sendable {
        case weiter
        case offen(String)
        case prüfen(String)
        public var meldung: String? {
            switch self {
            case .weiter: nil
            case .offen(let text), .prüfen(let text): text
            }
        }
    }

    public struct Paar: Equatable, Codable, Sendable {
        public let a, b: Int
        public var erste: String { Zahlenhilfe.schreiben(a) }
        public var zweite: String { Zahlenhilfe.schreiben(b) }
    }

    public let klasse: Int
    public let aufgabe: String?
    public private(set) var beginn: Beginn?
    public private(set) var modell: Sachmodell?
    public private(set) var paar: Paar?
    public private(set) var zeichenGewählt = false
    public private(set) var fertig = false
    public private(set) var tipps = 0
    public private(set) var aufgedeckt = false
    public private(set) var bild = false
    public private(set) var rückfrage = false
    public private(set) var rechenhilfe = false

    public init?(klasse: Int, aufgabe: String? = nil) {
        guard (1...6).contains(klasse) else { return nil }
        if let aufgabe, Sachfrage.finden(aufgabe)?.klasse != klasse { return nil }
        self.klasse = klasse
        self.aufgabe = aufgabe
    }

    public var geschichte: Sachfrage? { aufgabe.flatMap(Sachfrage.finden) }
    public var eigene: Bool { aufgabe == nil }
    public var schritt: Schritt {
        if beginn == nil { return .anfang }
        if modell == nil { return .modell }
        if paar == nil { return .zahlen }
        if !zeichenGewählt { return .zeichen }
        return fertig ? .fertig : .ergebnis
    }

    /// Keine Vermutung über den Wortlaut der Aufgabe. Das Kind entscheidet,
    /// welche beiden Anzahlen für diesen einzelnen Schritt gelten sollen.
    static func möglich(_ m: Sachmodell, _ a: Int, _ b: Int) -> Bool {
        guard (0...9999).contains(a), (0...9999).contains(b) else { return false }
        switch m.art {
        case .minus: return a >= b
        case .teilen: return b > 0 && a.isMultiple(of: b)
        case .mal: return a * b <= 999_999
        case .plus: return true
        }
    }

    private func passen(_ modell: Sachmodell, _ a: Int, _ b: Int) -> Bool {
        guard Self.möglich(modell, a, b) else { return false }
        guard let q = geschichte else { return eigene }
        guard q.modell == modell else { return false }
        return q.a == a && q.b == b || modell == .zusammen && q.a == b && q.b == a
    }

    /// Die Dekodierung darf keinen späteren Schritt ohne seine Voraussetzungen
    /// einschleusen. Ein altes Blatt ohne diese optionale Angabe bleibt lesbar.
    public var gültig: Bool {
        guard (1...6).contains(klasse), eigene || geschichte?.klasse == klasse,
              (0...2).contains(tipps), !aufgedeckt || zeichenGewählt,
              !rechenhilfe || zeichenGewählt, !rückfrage || beginn != nil,
              !fertig || zeichenGewählt, !bild || modell != nil else { return false }
        guard beginn != nil else { return modell == nil && paar == nil && !zeichenGewählt && tipps == 0 }
        guard let modell else { return paar == nil && !zeichenGewählt && tipps <= 1 }
        guard eigene || geschichte?.modell == modell else { return false }
        guard let paar else { return !zeichenGewählt }
        return passen(modell, paar.a, paar.b)
    }

    public mutating func anfangen(_ wert: Beginn) {
        guard schritt == .anfang else { return }
        beginn = wert
    }

    public mutating func zuordnen(_ m: Sachmodell) -> Befund {
        guard schritt == .modell, gültig else { return .offen("Starte mit deiner Idee.") }
        if let q = geschichte, m != q.modell {
            rückfrage = true
            if m.art == q.modell.art {
                return .prüfen("Dasselbe Rechenzeichen kann zu verschiedenen Geschichten passen. " + q.hinweis)
            }
            return .prüfen("Du hast gewählt, was du suchen möchtest. Prüfe die Frage noch einmal. " + q.hinweis)
        }
        modell = m
        return .weiter
    }

    /// Nur vollständige ganze Zahlen, auch mit korrekt gruppierten Tausendern.
    private static func anzahl(_ text: String) -> Int? {
        guard text.utf8.count <= 24, let n = Zahlenhilfe.zahl(text, vorzeichen: false),
              n <= 9999 else { return nil }
        return n
    }

    public mutating func einsetzen(_ links: String, _ rechts: String) -> Befund {
        guard schritt == .zahlen, let m = modell, gültig else { return .offen("Wähle zuerst, was gesucht ist.") }
        guard let a = Self.anzahl(links), let b = Self.anzahl(rechts) else {
            return .offen("Schreibe in jedes Feld eine ganze Anzahl von 0 bis 9’999. Für Preise, Masse und Brüche gibt es eigene Hilfen.")
        }
        if let q = geschichte, [a,b].sorted() != q.zahlen.sorted() {
            rückfrage = true
            return .prüfen("Suche die beiden Zahlen im Text. Prüfe, ob du sie genau so eingetragen hast.")
        }
        if let q = geschichte, m != .zusammen, q.a == b && q.b == a {
            rückfrage = true
            return .prüfen("Die beiden Zahlen kommen vor. Passt jede zur Überschrift ihres Feldes? " + q.hinweis)
        }
        guard passen(m, a, b) else {
            switch m.art {
            case .teilen where b == 0: return .offen("Die zweite Anzahl darf beim Teilen nicht null sein.")
            case .teilen: return .offen("Hier bleibt etwas übrig. Nutze für eine Aufgabe mit Rest die Hilfe «Mit ganzen Zahlen rechnen».")
            case .minus: return .offen("Hier wäre das Ergebnis kleiner als null. Prüfe die beiden Rollen oder nutze die Zahlenhilfe.")
            default: return .offen("Nimm kleinere Mengen oder öffne die Zahlenhilfe.")
            }
        }
        paar = Paar(a: a, b: b)
        return .weiter
    }

    public mutating func wählen(_ art: Zahlenhilfe.Art) -> Befund {
        guard schritt == .zeichen, let m = modell, gültig else { return .offen("Ordne zuerst beide Zahlen zu.") }
        guard art == m.art else {
            rückfrage = true
            if m == .fehlen && art == .plus {
                return .prüfen("Du kannst vom vorhandenen Wert aus ergänzen. Wie findest du den fehlenden Teil, wenn das Ziel links steht?")
            }
            return .prüfen("Prüfe das Zeichen für die beiden Zahlen in dieser Reihenfolge. " + m.idee)
        }
        zeichenGewählt = true
        return .weiter
    }

    public var rechnung: Zahlenhilfe? {
        guard zeichenGewählt, let m = modell, let paar, gültig else { return nil }
        return Zahlenhilfe(paar.erste + m.art.rawValue + paar.zweite)
    }

    public mutating func prüfen(_ eingabe: String) -> Befund {
        guard schritt == .ergebnis, let rechnung, let s = rechnung.schritte(.direkt)?.first else {
            return .offen("Wähle zuerst das Rechenzeichen.")
        }
        switch s.prüfen(eingabe) {
        case .offen: return .offen("Ich kann die Zahl so noch nicht lesen. Schreibe nur das Ergebnis in ganzen Zahlen.")
        case .abweichung(_, let probe):
            rückfrage = true
            if probe.art == .stellenwert { return .prüfen("Die Zahl passt noch nicht. Prüfe die Reihenfolge der Ziffern und die Nullen.") }
            if probe.art == .auftrag { return .prüfen("Prüfe das Rechenzeichen und die Reihenfolge der Zahlen.") }
            return .prüfen("Das Ergebnis passt noch nicht zur Rechnung. Versuche einen kleineren Schritt oder zeichne die Mengen.")
        case .passt:
            fertig = true
            return .weiter
        }
    }

    public var kontrollfrage: String? {
        guard gültig, fertig || aufgedeckt, let m = modell else { return nil }
        return geschichte?.probe ?? "Lies deinen Auftrag noch einmal. " + m.gesucht + " Passt deine Zahl dazu? Nenne auch die Einheit."
    }

    public var vergleich: String? {
        guard fertig || aufgedeckt, let r = rechnung, let paar else { return nil }
        let wert = r.art == .teilen ? Zahlenhilfe.schreiben(paar.a / paar.b) : r.ergebnis
        return r.aufgabe + " = " + wert
    }

    public var andere: Sachfrage? {
        guard gültig, fertig || aufgedeckt, let m = modell, let paar else { return nil }
        if let q = geschichte { return q.andere }
        return Sachfrage.ähnlich(m, klasse: klasse, a: paar.a, b: paar.b)
    }

    public var hilfen: [String] {
        guard let beginn else { return [] }
        var texte = [geschichte?.hinweis ?? beginn.frage]
        if let m = modell { texte.append(m.idee) }
        return texte
    }

    public mutating func helfen() {
        if tipps < hilfen.count { tipps += 1 }
    }
    public mutating func darstellen() {
        if modell != nil { bild = true }
    }
    public mutating func weiterrechnen() {
        if schritt == .ergebnis { rechenhilfe = true }
    }
    public mutating func zeigen() {
        if schritt == .ergebnis { aufgedeckt = true }
    }
    /// Alle protokollierten Hilfen, ohne eine unbekannte Reihenfolge oder Nutzung zu ergänzen.
    public var hilfenAmSchluss: String {
        var sätze = [String]()
        if tipps == 1 { sätze.append("Du hast einen Tipp geöffnet.") }
        if tipps == 2 { sätze.append("Du hast beide Tipps geöffnet.") }
        if bild { sätze.append("Du hast das Bild geöffnet.") }
        if rückfrage { sätze.append("Nach einem Versuch gab es eine Rückfrage.") }
        if rechenhilfe { sätze.append("Du hast die Zahlenhilfe geöffnet. Welche Schritte du dort angeschaut hast, bleibt offen.") }
        if aufgedeckt { sätze.append("Du hast die Lösung zum Vergleichen geöffnet.") }
        return sätze.isEmpty ? "Du hast hier keinen Tipp und kein Bild geöffnet." : sätze.joined(separator: " ")
    }

    public var vergleichZumHören: String? {
        guard let vergleich, let kontrollfrage, let rechnung else { return nil }
        var teile = [vergleich + "."]
        if let geschichte { teile.append("Antworte in einem Satz mit «" + geschichte.einheit + "».") }
        teile += [kontrollfrage, "Gegenrechnung.", rechnung.kontrolle + ".", hilfenAmSchluss]
        return teile.joined(separator: " ")
    }

    /// Kurzfassung für ältere Aufrufer. Das Arbeitsblatt benutzt die vollständige Liste.
    public var hilfetext: String {
        if aufgedeckt { return "Du hast die Lösung zum Vergleichen geöffnet." }
        if rechenhilfe { return "Du hast die Zahlenhilfe geöffnet. Welche Schritte du dort angeschaut hast, bleibt offen." }
        if rückfrage { return "Nach einem Versuch gab es eine Rückfrage." }
        if tipps > 0 || bild { return "Du hast bei dieser Aufgabe eine Hilfe geöffnet." }
        return "Du hast hier keinen Tipp und kein Bild geöffnet."
    }
}
