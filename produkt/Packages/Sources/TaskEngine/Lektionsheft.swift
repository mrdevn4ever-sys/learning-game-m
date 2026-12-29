/// Freiwillige Angaben nach dem eigenen Vergleich. Eine geöffnete Lösung,
/// ein Entwurf oder ein Besuch der Seite ist kein Eintrag.
public struct Lektionsheft: Equatable, Sendable {
    public enum Angabe: String, CaseIterable, Sendable, Codable {
        case erklären, schritt, beispiel, ausprobieren

        public var text: String {
            switch self {
            case .erklären: "Ich kann meinen Weg erklären."
            case .schritt: "Ich brauche noch einen Schritt."
            case .beispiel: "Ich bin unsicher."
            case .ausprobieren: "Ich habe nur verglichen."
            }
        }
        public var einstieg: Lernseite.Teil {
            switch self {
            case .erklären, .ausprobieren: .selbst
            case .schritt: .mitmachen
            case .beispiel: .verstehen
            }
        }
        public var vorschlag: String {
            switch self {
            case .erklären: "Versuche die Aufgabe nach einer Pause noch einmal. Erkläre dabei deinen Weg."
            case .schritt: "Beginne mit «Mitmachen». Du kannst den Tipp und dann einen Schritt aufdecken."
            case .beispiel: "Schau dir in «Verstehen» zuerst das Beispiel an. Erkläre den Anfang in eigenen Worten."
            case .ausprobieren: "Starte bei «Selbst probieren». Halte deine Idee fest, bevor du wieder vergleichst."
            }
        }
        public var tage: Int { self == .erklären ? 3 : 1 }
    }

    public struct Eintrag: Sendable, Equatable, Identifiable {
        public let id: Int
        public let kanton: Reisekanton
        public let lektion: Lernlektion
        public let angabe: Angabe
        public let hilfen: Int
        public let zeit: Int64
        fileprivate let epoche: Int
        fileprivate let ab: Int64?

        public var hilfetext: String {
            switch hilfen {
            case 0: "Kein Tipp im Teil «Mitmachen» bei diesem Besuch bis zur Angabe geöffnet."
            case 1: "Bei diesem Besuch war im Teil «Mitmachen» der Tipp geöffnet."
            case 2: "Bei diesem Besuch waren im Teil «Mitmachen» der Tipp und ein Schritt geöffnet."
            default: "Bei diesem Besuch waren im Teil «Mitmachen» Tipp, Schritt und Lösungsweg geöffnet."
            }
        }

        public var bericht: String {
            ["\(kanton.rawValue) · \(lektion.stufe). Klasse · \(lektion.fach.titel) · \(lektion.titel)",
             "Eigene Angabe · " + angabe.text, hilfetext,
             "Weitere Hilfen sind unbekannt. Die App hat den eigenen Weg nicht geprüft."].joined(separator: "\n")
        }
    }

    public struct Vorschlag: Sendable, Equatable, Identifiable {
        public let eintrag: Eintrag
        public var id: String { eintrag.lektion.id }
        public let termin: Int64?
        public let fällig: Bool
        public var einstiegstext: String {
            if eintrag.angabe == .erklären && (fällig || termin == nil) {
                return "Probiere die Aufgabe erneut. Erkläre dabei deinen Weg."
            }
            return eintrag.angabe.vorschlag
        }
        public var text: String {
            if termin == nil { return "Zeitpunkt unklar. Du kannst jederzeit üben." }
            return fällig ? "Deine Wiederholung ist jetzt dran." : "Du kannst auch schon vor dem Termin üben."
        }
    }

    private struct Schlüssel: Hashable, Sendable {
        let kanton: Reisekanton
        let id: String
    }
    private static let katalog: [Schlüssel: Lernlektion] = {
        var buch = [Schlüssel: Lernlektion]()
        for ort in Reisekanton.allCases {
            for klasse in 1...6 {
                for fach in ort.fächer(stufe: klasse) {
                    for l in Lernmaterial.fachthemen(fach: fach, stufe: klasse, kanton: ort) {
                        buch[Schlüssel(kanton: ort, id: l.id)] = l
                    }
                }
            }
        }
        return buch
    }()

    private var letzte = [Schlüssel: Int]()
    private var epoche = 0
    private var zuletzt: Int64 = 0
    public private(set) var einträge = [Eintrag]()
    public var revision: Int { einträge.count }

    public func aktiv(_ lektion: Lernlektion, kanton: Reisekanton, klasse: Int) -> Bool {
        lektion.stufe == klasse && Self.katalog[Schlüssel(kanton: kanton, id: lektion.id)] == lektion
    }

    public func letzter(_ kanton: Reisekanton, _ id: String) -> Eintrag? {
        letzte[Schlüssel(kanton: kanton, id: id)].map { einträge[$0] }
    }

    public func wiedereinstieg(_ lektion: Lernlektion, kanton: Reisekanton, klasse: Int) -> Eintrag? {
        guard aktiv(lektion, kanton: kanton, klasse: klasse),
              let e = letzter(kanton, lektion.id), e.lektion == lektion else { return nil }
        return e
    }

    mutating func gerätezeit(_ zeit: Int64) {
        if zeit == 0 || zeit < zuletzt { epoche += 1 }
        zuletzt = zeit
    }

    mutating func übernehmen(_ angabe: Angabe, _ id: String, _ hilfen: Int, ort: Reisekanton, klasse: Int,
                             stand: Int, zeit: Int64) -> Bool {
        let key = Schlüssel(kanton: ort, id: id)
        guard stand == revision, (0...3).contains(hilfen), let l = Self.katalog[key],
              l.stufe == klasse else { return false }
        let abschnitt = zeit == 0 || zeit < zuletzt ? epoche + 1 : epoche
        let ziel = zeit + Int64(angabe.tage) * 86_400
        var ab: Int64? = zeit > 0 && zeit >= zuletzt && ziel <= 253_402_300_799 ? ziel : nil
        // Freiwilliges Vergleichen soll eine bevorstehende Erinnerung nie
        // nach hinten verlegen. Es gibt keine Hochstufung durch Wiederholen.
        if let vor = letzter(ort, id), vor.epoche == abschnitt,
           let termin = vor.ab, zeit < termin {
            ab = min(termin, ab ?? termin)
        }
        letzte[key] = revision
        einträge.append(Eintrag(id: revision, kanton: ort, lektion: l, angabe: angabe, hilfen: hilfen,
                               zeit: zeit, epoche: abschnitt, ab: ab))
        return true
    }

    public func plan(_ ort: Reisekanton, _ klasse: Int, jetzt: Int64) -> [Vorschlag] {
        let zeitKlar = (1...253_402_300_799).contains(jetzt) && jetzt >= zuletzt
        let auswahl = letzte.values.compactMap { nr -> Vorschlag? in
            let e = einträge[nr]
            guard e.kanton == ort, e.lektion.stufe == klasse else { return nil }
            let ab = zeitKlar && e.epoche == epoche ? e.ab : nil
            return Vorschlag(eintrag: e, termin: ab, fällig: ab.map { $0 <= jetzt } ?? false)
        }
        return auswahl.sorted { a, b in
            if a.fällig != b.fällig { return a.fällig }
            if let links = a.termin, let rechts = b.termin, links != rechts { return links < rechts }
            if (a.termin == nil) != (b.termin == nil) { return a.termin == nil }
            return a.eintrag.id > b.eintrag.id
        }
    }
}

extension Lektionsheft {
    public static let speicherhinweis = "Im Heft und im Bericht für Erwachsene stehen deine Angabe und die geöffneten Tipps zur Hauptaufgabe bei «Mitmachen». Dein Entwurf und die Übung «Stimmt das?» bleiben auf dieser Seite. Es gibt keine Note."

    public static func ansage(_ wahl: Angabe?) -> String {
        if let wahl {
            return "Du hast gewählt. " + wahl.text + " " + wahl.vorschlag + " " + speicherhinweis
                + " Möchtest du die Angabe ins Heft eintragen?"
        }
        return "Wie ging es dir beim Vergleichen? Du darfst diesen Schritt auslassen. "
            + Angabe.allCases.map(\.text).joined(separator: " ")
    }
}
