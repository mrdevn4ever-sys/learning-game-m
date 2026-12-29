import Foundation

public enum Werkstattabstand: String, CaseIterable, Codable, Sendable {
    case tag, drei, woche, entfernen
    public var titel: String {
        switch self {
        case .tag: "In 24 Stunden"
        case .drei: "In 3 Tagen"
        case .woche: "In 7 Tagen"
        case .entfernen: "Von der Liste nehmen"
        }
    }
    var sekunden: Int64 {
        switch self {
        case .tag: 86_400
        case .drei: 259_200
        case .woche: 604_800
        case .entfernen: 0
        }
    }
}

/// Ein ausdrücklicher Übungswunsch. Keine Annahme über das Lösen der
/// Aufgabe. Die Fälligkeit wird aus der Uhr beim Anzeigen abgeleitet.
public struct Werkstatttermin: Identifiable, Equatable, Sendable {
    public let id: String
    public let kanton: Reisekanton
    public let klasse: Int
    public let zeit: Int64
    public let abstand: Werkstattabstand
    public var fälligAb: Int64 { zeit + abstand.sekunden }
    public fileprivate(set) var uhrUnsicher = false
    public fileprivate(set) var fällig = false

    init(id: String, kanton: Reisekanton, klasse: Int, zeit: Int64, abstand: Werkstattabstand) {
        self.id = id
        self.kanton = kanton
        self.klasse = klasse
        self.zeit = zeit
        self.abstand = abstand
    }

    func ohneFrist() -> Self {
        var alt = self
        alt.uhrUnsicher = true
        alt.fällig = false
        return alt
    }

    /// Für die Wiedergabe alter Journale bleibt die V1-Auswahl eingefroren,
    /// auch wenn das aktive Lernmaterial später zurückgezogen wird.
    private static let fälle: Set<String> = [
        "deutsch-1-tor-forschen-v1",
        "deutsch-1-buchteam-forschen-v1",
        "deutsch-2-sternenfaden-forschen-v1",
        "deutsch-2-igelprobe-forschen-v1",
        "deutsch-3-blickwinkel-forschen-v1",
        "deutsch-3-probe-forschen-v1",
        "deutsch-4-stimmung-forschen-v1",
        "deutsch-4-zettel-forschen-v1",
        "deutsch-5-spieluhr-forschen-v1",
        "deutsch-5-eis-forschen-v1",
        "deutsch-6-fenster-forschen-v1",
        "deutsch-6-satzkette-forschen-v1",
        "nmg-1-fruchtteller-forschen-v1",
        "nmg-1-badfahrt-forschen-v1",
        "nmg-2-morgenkreis-forschen-v1",
        "nmg-2-hoerspiel-forschen-v1",
        "nmg-3-marktspiel-forschen-v1",
        "nmg-3-hecke-forschen-v1",
        "nmg-4-magnetprobe-forschen-v1",
        "nmg-4-zeitband-forschen-v1",
        "nmg-5-energiekette-forschen-v1",
        "nmg-5-uferplan-forschen-v1",
        "nmg-6-gemeindeteams-forschen-v1",
        "nmg-6-lesezeit-forschen-v1",
        "informatik-1-fuchsfest-forschen-v1",
        "informatik-1-hasen-forschen-v1",
        "informatik-2-bildzeile-forschen-v1",
        "informatik-2-bildermappe-forschen-v1",
        "informatik-3-radioblitz-forschen-v1",
        "informatik-3-saatband-forschen-v1",
        "informatik-4-badifest-forschen-v1",
        "informatik-4-lichtspur-forschen-v1",
        "informatik-5-teichseite-forschen-v1",
        "informatik-5-suchkarten-forschen-v1",
        "informatik-6-plakatprobe-forschen-v1",
        "informatik-6-paketband-forschen-v1"
    ]

    static func erlaubt(_ id: String, _ ort: Reisekanton, _ klasse: Int) -> Bool {
        guard (1...6).contains(klasse), id.utf8.count <= 96 else { return false }
        if fälle.contains(id) {
            return id.split(separator: "-").dropFirst().first.map(String.init) == String(klasse)
        }
        if ["sport", "technik", "gestalten", "musik"].contains(where: {
            id == "\($0)-\(klasse)-praxisweg-v1"
        }) { return true }
        if id == "englisch-\(klasse)-post-v1" { return klasse >= (ort == .luzern ? 3 : 5) }
        if id == "franzoesisch-\(klasse)-post-v1" { return klasse >= (ort == .bern ? 3 : 5) }
        return false
    }
}

public extension Lernreise {
    func werkstattzeitGültig(_ jetzt: Int64) -> Bool {
        jetzt >= spätesteGerätezeit && (1...253_402_300_799).contains(jetzt)
    }

    func werkstattplan(jetzt: Int64 = Int64(Date().timeIntervalSince1970)) -> [Werkstatttermin] {
        let unsicher = !werkstattzeitGültig(jetzt)
        return vormerkungen.compactMap { wert -> Werkstatttermin? in
            guard wert.klasse == stufe && wert.kanton == kanton else { return nil }
            var termin = wert
            termin.uhrUnsicher = unsicher || wert.uhrUnsicher
            termin.fällig = !termin.uhrUnsicher && jetzt >= wert.fälligAb
            return termin
        }.sorted { a, b in
            if a.uhrUnsicher != b.uhrUnsicher { return !a.uhrUnsicher }
            if a.uhrUnsicher { return a.id < b.id }
            return (a.fälligAb, a.id) < (b.fälligAb, b.id)
        }
    }

    var alleVormerkungen: [Werkstatttermin] { vormerkungen }
}
