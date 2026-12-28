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
        if id.hilfen >= 2 { satz += " Der Zwischenschritt war sichtbar." }
        if id.hilfen == 3 { satz += " Der Lösungsweg war sichtbar." }
        if let wahl { satz += " " + id.aufgabe.vergleich[wahl] }
        return satz + " " + id.aufgabe.weg
    }

    /// Der Auftrag variiert, die Vergleichsfrage und ihr Massstab bleiben gleich.
    public var anschluss: String {
        if art == .offen { return "Nimm dir Zeit. " + id.aufgabe.auftrag }
        if art == .abweichend, let wahl { return id.aufgabe.vergleich[wahl] + " " + id.aufgabe.auftrag }
        if id.hilfen > 0 { return "Probiere es zuerst ohne Tipp. " + id.aufgabe.auftrag }
        if !sicher { return "Prüfe deine Idee noch einmal. " + id.aufgabe.auftrag }
        return "Erkläre, was sich an der nächsten Aufgabe ändert."
    }

    public var bericht: String {
        let antwort = wahl.map { "«" + id.aufgabe.antworten[$0] + "»" } ?? "offen"
        let ergebnis = art == .passend ? "passend" : art == .abweichend ? "abweichend" : "keine Wertung"
        let hilfe = ["kein Tipp geöffnet", "Tipp geöffnet", "bis zum Zwischenschritt", "bis zum Lösungsweg"][id.hilfen]
        let sicherheit = sicher ? "sicher gewählt" : "unsicher gewählt"
        let zeitpunkt = id.lauf == 1 ? "erste Runde" : "wiederholt nach mindestens 24 Stunden Gerätezeit"
        return "\(id.ort) · Klasse \(id.klasse) · \(id.gebiet.titel) · \(zeitpunkt) · \(id.schritt + 1)/3 · Auswahl \(antwort) · \(ergebnis) · \(hilfe) · \(sicherheit)"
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
        var lauf = 1
        var schritt = 0
        var hilfen = 0
        var belege = [Denkbeleg]()
        var abgegeben: Bool { belege.count == schritt + 1 }
    }

    private var seiten = [Ort: Seite]()
    public private(set) var belege = [Denkbeleg]()
    public init() {}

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
        guard id.abgegeben, id.schritt == 2, let ende = runde(id).last else { return nil }
        return ende.zeit + 86_400
    }

    @discardableResult
    public mutating func anwenden(_ id: Denkkennung, _ aktion: Denkaktion, zeit: Int64) -> Bool {
        guard (1...253402300799).contains(zeit), (1...6).contains(id.klasse),
              id == kennung(id.gebiet, ort: id.ort, klasse: id.klasse) else { return false }
        let ort = Ort(gebiet: id.gebiet, ort: id.ort, klasse: id.klasse)
        var s = seiten[ort] ?? Seite()
        guard zeit >= s.letzteZeit else { return false }
        switch aktion {
        case .hilfe:
            guard !s.abgegeben, s.hilfen < 3 else { return false }
            s.hilfen += 1
        case .antwort(let wahl, let sicher):
            guard !s.abgegeben else { return false }
            if let wahl, !id.aufgabe.antworten.indices.contains(wahl) { return false }
            let b = Denkbeleg(id: id, wahl: wahl, sicher: sicher, zeit: zeit)
            s.belege.append(b)
            belege.append(b)
        case .weiter:
            guard s.abgegeben, s.schritt < 2 else { return false }
            s.schritt += 1
            s.hilfen = 0
        case .nochmals:
            guard let ab = termin(id), zeit >= ab else { return false }
            s = Seite(lauf: s.lauf + 1)
        }
        s.letzteZeit = zeit
        seiten[ort] = s
        return true
    }
}
