/// Sieben offene Gegenproben. Die App speichert ausschliesslich Handlungen.
/// Eine angenommene Ursache kommt weder im Journal noch in der Auswahl vor.
public enum Denkgebiet: String, CaseIterable, Codable, Sendable {
    case menge, stelle, gleich, bruch, laut, wasser, schleife
}

public struct Denkaufgabe: Sendable {
    public let frage, auftrag, tipp, teilschritt, weg: String
    public let antworten: [String]
    let ziel: Int
    let vergleich: [String]

    init(_ frage: String, _ auftrag: String, _ antworten: [String], _ ziel: Int,
         _ tipp: String, _ teilschritt: String, _ weg: String, _ vergleich: [String]) {
        self.frage = frage
        self.auftrag = auftrag
        self.antworten = antworten
        self.ziel = ziel
        self.tipp = tipp
        self.teilschritt = teilschritt
        self.weg = weg
        self.vergleich = vergleich
    }
}

public struct Denkkennung: Hashable, Codable, Sendable {
    public let gebiet: Denkgebiet
    public let ort: String
    public let klasse, lauf, schritt, hilfen: Int
    public let abgegeben: Bool
    public var aufgabe: Denkaufgabe { gebiet.aufgaben[schritt] }
}

public enum Denkaktion: Equatable, Codable, Sendable {
    case hilfe, antwort(Int?, sicher: Bool), weiter, nochmals
}

public struct Denkbeleg: Equatable, Sendable {
    public enum Art: String, Sendable { case passend, abweichend, offen }
    public let id: Denkkennung
    public let wahl: Int?
    public let sicher: Bool
    public let zeit: Int64
    let nachPause: Bool
    public var art: Art {
        guard let wahl else { return .offen }
        return wahl == id.aufgabe.ziel ? .passend : .abweichend
    }

    public var text: String {
        var satz: String
        switch art {
        case .passend: satz = "Das passt."
        case .abweichend: satz = "Das passt hier noch nicht."
        case .offen: satz = "Du lässt die Wahl offen."
        }
        if id.hilfen > 0 { satz += " Du hast den Tipp geöffnet." }
        if !sicher { satz += " Du hast «unsicher» gewählt." }
        if art == .offen {
            satz += " Deine Angabe gilt für das Offenlassen. Es gibt keine Wertung."
        }
        if id.hilfen >= 2 { satz += " Der Zwischenschritt war sichtbar." }
        if id.hilfen == 3 { satz += " Der Lösungsweg war sichtbar." }
        if let wahl { satz += " " + id.aufgabe.vergleich[wahl] }
        return satz + " " + id.aufgabe.weg
    }

    /// Hier steht nur der Auftrag zur kommenden Darstellung. Die Erklärung
    /// und die Zahlen der letzten Aufgabe bleiben bei ihrem Ergebnis.
    public var anschluss: String {
        let fragen = id.gebiet.aufgaben
        let weiter = id.schritt + 1
        guard fragen.indices.contains(weiter) else { return "" }
        let auftrag = fragen[weiter].auftrag
        if art == .offen { return "Nimm dir Zeit. " + auftrag }
        if art == .abweichend, let wahl {
            switch (id.gebiet, id.schritt) {
            case (.menge, 0):
                return wahl == 0 ? "Prüfe am Ende jeder Reihe, ob noch ein Plättchen frei ist."
                    : "Markiere jedes gezählte Plättchen, damit es nur einmal zählt."
            case (.menge, 1):
                return wahl == 0 ? "Zähle im neuen Feld nur die besetzten Plätze."
                    : "Überprüfe deine Anzahl mit den Lücken im neuen Feld."
            case (.stelle, 0):
                return wahl == 1 ? "Zeichne drei Felder, auch wenn eine Sorte fehlt."
                    : "Zeige auf die Einer. Wo stehen sie in deiner Zahl?"
            case (.stelle, 1):
                return wahl == 0 ? "Beginne diesmal beim grössten Stellenwert."
                    : "Prüfe die Stelle zwischen Hundertern und Einern."
            case (.gleich, 0):
                return wahl == 0 ? "Suche auf der Waage nur den Inhalt des Beutels."
                    : "Was bleibt im Gleichgewicht, wenn du auf beiden Seiten gleich viel wegnimmst?"
            case (.gleich, 1):
                return wahl == 0 ? "Setze die Zahl links ein und prüfe die ganze linke Seite."
                    : "Was steht auf der Seite mit der Lücke schon da?"
            case (.bruch, 0):
                return wahl == 0 ? "Prüfe, wie lang jetzt ein einziges Stück von jedem Streifen ist."
                    : "Vergleiche die ersten Trennlinien. Verwende den gleichen Startpunkt."
            case (.bruch, 1):
                return wahl == 1 ? "Schau auf die neue Länge des ersten Streifens."
                    : "Vergleiche diesmal zwei Längen in Zentimetern."
            case (.laut, 0):
                return wahl == 0 ? "Prüfe, welche Buchstaben vor dem ersten Vokal zusammengehören."
                    : "Beginne beim ersten Buchstaben des neuen Wortes."
            case (.laut, 1):
                return wahl == 0 ? "Schau diesmal vom letzten Vokal bis zum Wortende."
                    : "Prüfe, ob mehrere Buchstaben am Ende zusammengehören."
            case (.wasser, 0):
                return wahl == 0 ? "Suche im Protokoll den Gegenstand an der Wasseroberfläche."
                    : "Suche im Protokoll getrennt nach oben und unten."
            case (.wasser, 1):
                return wahl == 0 ? "Vergleiche den Gegenstand vor und nach dem Umformen."
                    : "Nenne zuerst, was bei beiden Versuchen gleich bleibt."
            case (.schleife, 0):
                return wahl == 0 ? "Markiere den Anfang jeder ganzen Runde."
                    : "Fahre nach einer Klammer mit der nächsten Runde fort."
            case (.schleife, 1):
                return wahl == 0 ? "Spiele die neuen Befehle langsam in der angegebenen Reihenfolge."
                    : "Spiele jede Klammer bis zum Ende."
            default: return auftrag
            }
        }
        if id.hilfen > 0 { return "Probiere es zuerst ohne Tipp. " + auftrag }
        if !sicher { return "Prüfe deine Idee noch einmal. " + auftrag }
        return "Erkläre, was sich an der nächsten Aufgabe ändert."
    }

    public var bericht: String {
        let antwort = wahl.map { "«" + id.aufgabe.antworten[$0] + "»" } ?? "offen"
        let ergebnis = art == .passend ? "passend" : art == .abweichend ? "abweichend" : "keine Wertung"
        let hilfe = ["kein Tipp geöffnet", "Tipp geöffnet", "bis zum Zwischenschritt", "bis zum Lösungsweg"][id.hilfen]
        let sicherheit: String
        if wahl == nil {
            sicherheit = sicher ? "Offenlassen ausdrücklich bestätigt. Keine Einschätzung zu einer Lösung." :
                "Die Option «offen» wurde unsicher gewählt. Keine Einschätzung zu einer Lösung."
        } else {
            sicherheit = sicher ? "sicher gewählt" : "unsicher gewählt"
        }
        let zeitpunkt = id.lauf == 1 ? "erste Runde" :
            nachPause ? "wiederholt nach mindestens 24 Stunden Gerätezeit" : "erneut gezeigt, Zeitabstand unklar"
        return "\(id.ort) · Klasse \(id.klasse) · \(id.gebiet.titel) · \(zeitpunkt) · \(id.schritt + 1)/3 · Auswahl \(antwort) · \(ergebnis) · Aktuelle Aufgabe: \(hilfe) · \(sicherheit) · Rückblick und weitere Hilfen unbekannt."
    }
}

public struct Denkbuch: Equatable, Sendable {
    private struct Ort: Hashable, Sendable {
        let gebiet: Denkgebiet
        let ort: String
        let klasse: Int
    }
    private struct Seite: Equatable, Sendable {
        var letzteZeit: Int64 = 0
        var abschnitt = 0
        var nachPause = false
        var lauf = 1
        var schritt = 0
        var hilfen = 0
        var belege = [Denkbeleg]()
        var abgegeben: Bool { belege.count == schritt + 1 }
    }

    private var seiten = [Ort: Seite]()
    private var uhr: Int64?
    private var letzteGrenze: Int64 = 0
    private var abschnitt = 0

    mutating func gerätezeit(_ t: Int64) {
        guard !seiten.isEmpty else { return }
        if t == 0 || t < (uhr ?? 0) {
            abschnitt += 1
            letzteGrenze = max(letzteGrenze, uhr ?? 0)
        }
        uhr = t
    }

    public func fertig(_ id: Denkkennung) -> Bool {
        id.abgegeben && id.schritt == 2 && runde(id).count == 3
    }

    /// Technisch zulässiger Neustart und belegbarer Zeitabstand sind getrennt.
    /// Bei einem Uhrbruch darf erst einen vollen Gerätetag nach der letzten
    /// hohen Zeit wieder ein Vorschlag erscheinen. Der Zeitbeleg bleibt offen.
    public func vorschlagAb(_ id: Denkkennung, jetzt: Int64) -> Int64? {
        if let normal = frist(id, jetzt: jetzt) { return normal }
        guard (1...253_402_300_799).contains(jetzt), jetzt >= (uhr ?? 0),
              let ab = termin(id), letzteGrenze <= 253_402_300_799 - 86_400 else { return nil }
        return max(ab, letzteGrenze + 86_400)
    }

    /// Die automatische Startseite und die Übersicht folgen demselben
    /// Termin. Das freiwillige Üben im Rückblick hat eine eigene Regel.
    public func wiederholungFällig(_ id: Denkkennung, jetzt: Int64) -> Bool {
        guard id == kennung(id.gebiet, ort: id.ort, klasse: id.klasse),
              let ab = vorschlagAb(id, jetzt: jetzt) else { return false }
        return jetzt >= ab
    }

    public func frist(_ id: Denkkennung, jetzt: Int64) -> Int64? {
        let ort = Ort(gebiet: id.gebiet, ort: id.ort, klasse: id.klasse)
        guard (1...253_402_300_799).contains(jetzt), jetzt >= (uhr ?? 0),
              seiten[ort]?.abschnitt == abschnitt else { return nil }
        return termin(id)
    }

    public private(set) var belege = [Denkbeleg]()
    public init() {}

    /// Ein bestätigtes Offenlassen ist ein Eintrag ohne Antwort.
    /// Der Gesamtstand schliesst auch die in der Vorschau ausgeblendeten Einträge ein.
    public var berichtstitel: String {
        let n = belege.count
        return "Noch einmal anders · " + (n == 1 ? "1 Eintrag" : "\(n) Einträge")
    }

    public var berichtszahlen: String {
        let offen = belege.lazy.filter { $0.wahl == nil }.count
        return "\(belege.count - offen) mit Antwort · \(offen) offengelassen"
    }

    public var berichtsauszug: ArraySlice<Denkbeleg> { belege.suffix(20) }

    public var berichtsumfang: String {
        let n = berichtsauszug.count
        return n == belege.count ? "Alle Einträge sind sichtbar." :
            "Hier siehst du die letzten \(n) von \(belege.count) Einträgen."
    }

    public func kennung(_ gebiet: Denkgebiet, ort: String, klasse: Int) -> Denkkennung {
        let s = seiten[Ort(gebiet: gebiet, ort: ort, klasse: klasse)] ?? Seite()
        return Denkkennung(gebiet: gebiet, ort: ort, klasse: klasse, lauf: s.lauf,
                            schritt: s.schritt, hilfen: s.hilfen, abgegeben: s.abgegeben)
    }

    public func letzteZeit(_ id: Denkkennung) -> Int64 {
        seiten[Ort(gebiet: id.gebiet, ort: id.ort, klasse: id.klasse)]?.letzteZeit ?? 0
    }

    public func runde(_ id: Denkkennung) -> [Denkbeleg] {
        guard let s = seiten[Ort(gebiet: id.gebiet, ort: id.ort, klasse: id.klasse)],
              s.lauf == id.lauf else { return [] }
        return s.belege
    }

    public func termin(_ id: Denkkennung) -> Int64? {
        guard fertig(id), let ende = runde(id).last, ende.zeit <= 253_402_300_799 - 86_400 else { return nil }
        return ende.zeit + 86_400
    }

    @discardableResult
    public mutating func anwenden(_ id: Denkkennung, _ aktion: Denkaktion, zeit: Int64) -> Bool {
        guard (1...253402300799).contains(zeit), (1...6).contains(id.klasse),
              id == kennung(id.gebiet, ort: id.ort, klasse: id.klasse) else { return false }
        let ort = Ort(gebiet: id.gebiet, ort: id.ort, klasse: id.klasse)
        // Den Abschnitt beim ersten eigenen Schritt binden. Ein Uhrwechsel
        // mitten im Durchlauf darf durch die letzte Antwort nicht verschwinden.
        var s = seiten[ort] ?? Seite(abschnitt: abschnitt)
        guard zeit >= s.letzteZeit else { return false }
        let epoche = abschnitt + (zeit < (uhr ?? 0) ? 1 : 0)
        switch aktion {
        case .hilfe:
            guard !s.abgegeben, s.hilfen < 3 else { return false }
            s.hilfen += 1
        case .antwort(let wahl, let sicher):
            guard !s.abgegeben else { return false }
            if let wahl, !id.aufgabe.antworten.indices.contains(wahl) { return false }
            let b = Denkbeleg(id: id, wahl: wahl, sicher: sicher, zeit: zeit,
                              nachPause: s.nachPause && s.abschnitt == epoche)
            s.belege.append(b)
            belege.append(b)
        case .weiter:
            guard s.abgegeben, s.schritt < 2 else { return false }
            s.schritt += 1
            s.hilfen = 0
        case .nochmals:
            guard let ab = termin(id), zeit >= ab else { return false }
            s = Seite(abschnitt: epoche, nachPause: frist(id, jetzt: zeit) != nil, lauf: s.lauf + 1)
        }
        s.letzteZeit = zeit
        seiten[ort] = s
        gerätezeit(zeit)
        return true
    }
}
