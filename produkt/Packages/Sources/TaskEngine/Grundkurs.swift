import Foundation

/// Eine leichtere Aufgabe zum Vorwissen des Abschnitts. Ihre Wahl bleibt
/// von der ersten eigentlichen Zielfrage und allen Prüfungen getrennt.
public struct Grundkurs: Identifiable, Equatable, Sendable {
    public let id: String
    public let fach: Reisefach
    public let klasse: Int
    public let titel, vorwissen, beispiel, frage: String
    fileprivate let passend, andere, erklärung, zweiterWeg: String

    public static func finden(_ ziel: String) -> Self? { kurse[ziel] }

    /// Die Zuordnung kommt aus dem tatsächlichen Pfad, nicht aus der
    /// Schreibweise der Kennung. Archivseiten haben keinen neuen Einstieg.
    public static func für(_ seite: Lernlektion) -> Self? {
        guard let ziel = abschnitte[seite.id], let kurs = finden(ziel),
              kurs.klasse == seite.stufe, kurs.fach == seite.fach else { return nil }
        return kurs
    }

    private static let abschnitte: [String: String] = {
        var index = [String: String]()
        for kanton in Reisekanton.allCases {
            for klasse in 1...6 {
                for fach in kanton.fächer(stufe: klasse) {
                    guard let pfad = Lernpfad(fach: fach, stufe: klasse, kanton: kanton) else { return [:] }
                    for a in pfad.abschnitte {
                        for seite in a.lektionen {
                            if let alt = index[seite.id], alt != a.id { return [:] }
                            index[seite.id] = a.id
                        }
                    }
                }
            }
        }
        return index
    }()

    private static let kurse = laden([sprache, welt, praxis])

    static func laden(_ quellen: [String]) -> [String: Self] {
        var liste = [String: Self]()
        var fragen = Set<String>()
        for quelle in quellen {
            guard let zeilen = try? JSONDecoder().decode([[String]].self, from: Data(quelle.utf8))
            else { return [:] }
            for f in zeilen {
                guard f.count == 7, f.allSatisfy({ !$0.isEmpty && $0 == $0.trimmingCharacters(in: .whitespacesAndNewlines) }),
                      let ziel = Zielweg.finden(f[0]), liste[ziel.id] == nil,
                      fragen.insert(f[2]).inserted, f[3] != f[4], f[1] != f[6], f[5] != f[6],
                      !Zielweg.Teil.allCases.contains(where: { ziel.fall($0).frage == f[2] })
                else { return [:] }
                liste[ziel.id] = Self(id: ziel.id, fach: ziel.fach, klasse: ziel.klasse, titel: ziel.titel,
                    vorwissen: ziel.vorwissen, beispiel: f[1], frage: f[2], passend: f[3],
                    andere: f[4], erklärung: f[5], zweiterWeg: f[6])
            }
        }
        return liste.count == 147 ? liste : [:]
    }
}

/// Auf der Lernseite nur flüchtig, während einer Zielaufgabe am einzelnen
/// Versuch gespeichert. Eine geänderte Wahl ist noch keine Bestätigung.
public struct Grundversuch: Equatable, Sendable {
    public enum Schritt: Codable, Equatable, Sendable {
        case öffnen, vorlesen, wählen(Int), prüfen, anders, zurück
    }

    public let kurs: Grundkurs
    public let möglichkeiten: [String]
    public private(set) var offen = false
    public private(set) var wahl: Int?
    public private(set) var geprüft = false
    public private(set) var anders = false
    public private(set) var vorlesen = false

    public init(_ kurs: Grundkurs, nummer: Int = 1) {
        self.kurs = kurs
        // Die Anordnung bleibt während des Versuchs stabil, wechselt
        // beim nächsten Versuch desselben Teils und überlebt einen Neustart.
        let summe = kurs.id.utf8.reduce(0) { ($0 &* 31) &+ Int($1) }
        let links = summe.isMultiple(of: 2) == nummer.isMultiple(of: 2)
        möglichkeiten = links ? [kurs.passend, kurs.andere] : [kurs.andere, kurs.passend]
    }

    public var passt: Bool? {
        guard geprüft, let wahl else { return nil }
        return möglichkeiten[wahl] == kurs.passend
    }

    public var rückmeldung: String? {
        guard let passt else { return nil }
        return (passt ? "Das passt zur Vorübung. " : "Vergleiche die beiden Antworten. ") + kurs.erklärung
    }

    public var alternative: String? { anders ? kurs.zweiterWeg : nil }

    public var lesetext: String {
        var teile = [kurs.beispiel, kurs.frage] + möglichkeiten
        if let rückmeldung { teile.append(rückmeldung) }
        if let alternative { teile.append(alternative) }
        return teile.joined(separator: " … ")
    }

    public var einordnung: String {
        var stand = "Vorübung geöffnet"
        if let passt { stand += passt ? " · Wahl passt" : " · Wahl weicht ab" }
        else { stand += " · keine bestätigte Wahl" }
        if anders { stand += " · zweiter Weg gezeigt" }
        if vorlesen { stand += " · Vorlesen angefragt" }
        return stand
    }

    @discardableResult
    public mutating func anwenden(_ schritt: Schritt) -> Bool {
        guard offen || schritt == .öffnen else { return false }
        switch schritt {
        case .öffnen:
            guard !offen else { return false }
            offen = true
        case .zurück:
            offen = false
        case .vorlesen:
            guard !vorlesen else { return false }
            vorlesen = true
        case .wählen(let i):
            guard !geprüft, möglichkeiten.indices.contains(i), wahl != i else { return false }
            wahl = i
        case .prüfen:
            guard !geprüft, let wahl else { return false }
            geprüft = true
            if möglichkeiten[wahl] != kurs.passend { anders = true }
        case .anders:
            guard !anders else { return false }
            anders = true
        }
        return true
    }
}
