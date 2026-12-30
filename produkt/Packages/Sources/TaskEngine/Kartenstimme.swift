import Foundation

/// Getrennte Vorlesewünsche vor der Wahl. Die Identität bindet die
/// Rückmeldung an Karte, Runde und Versuch. Keine Texte im Ereignis.
public struct Kartenstimme: Sendable, Equatable {
    public enum Teil: String, Sendable, Codable, CaseIterable {
        case auftrag, lesetext, erste, zweite, dritte, tipp, ganzeKarte

        public var titel: String {
            switch self {
            case .auftrag: "Auftrag"
            case .lesetext: "Lesetext"
            case .erste: "Erste Antwort"
            case .zweite: "Zweite Antwort"
            case .dritte: "Dritte Antwort"
            case .tipp: "Tipp"
            case .ganzeKarte: "Ganze Karte"
            }
        }
    }

    public struct Feld: Sendable, Equatable, Identifiable {
        public let id: Teil
        public let text: String
        public let sprache: Reisefach
        fileprivate var mitMesswerten = false
        public var gesprochen: String {
            guard sprache == .deutsch else { return text }
            let lesefassung = mitMesswerten ? Lernansage.dezimalstellen(text) : text
            let satz = lesefassung.replacingOccurrences(of: "…", with: " Lücke ")
            return satz.replacingOccurrences(of: #"\b(\d{1,2})[.:](\d\d) Uhr"#, with: "$1 Uhr $2",
                                             options: .regularExpression)
        }
    }

    public struct Bezug: Sendable, Equatable, Codable {
        public let runde: Int
        public let karte: String
        public let nummer: Int
        public let teil: Teil
    }

    /// Lebt nur in der Ansicht. Ein gespeicherter Vorlesewunsch startet
    /// nach einer Unterbrechung von sich aus keine neue Wiedergabe.
    public struct Wiedergabe: Sendable {
        private var vorgemerkt: Bezug?

        public init() {}

        public mutating func vormerken(_ bezug: Bezug) {
            vorgemerkt = bezug
        }

        public mutating func stoppen() {
            vorgemerkt = nil
        }

        public func erlaubt(_ bezug: Bezug, in heft: Lernreise) -> Bool {
            guard vorgemerkt == bezug, let r = heft.runde, r.abgabe == nil,
                  r.nummer == bezug.runde, r.karte?.id == bezug.karte else { return false }
            return r.kartenstimme.offen == bezug
        }
    }

    public enum Schritt: Sendable, Equatable, Codable {
        case anfragen
        case rückmeldung(gestartet: Bool)
    }

    public struct Eintrag: Sendable, Equatable {
        public let teil: Teil
        public fileprivate(set) var gestartet: Bool?

        public var stand: String {
            switch gestartet {
            case true: "Wiedergabe gestartet"
            case false: "Start fehlgeschlagen"
            case nil: "Anfrage ohne bestätigten Start"
            }
        }
    }

    public private(set) var einträge = [Eintrag]()
    private var offen: Bezug?
    var frühereAnfrage = false

    public var bericht: String { formatieren(antworten: []) }

    fileprivate func formatieren(antworten: [String]) -> String {
        var sätze = [String]()
        if frühereAnfrage { sätze.append("Frühere Anfrage ohne Angabe des Abschnitts.") }
        let plätze: [Teil] = [.erste, .zweite, .dritte]
        for teil in Teil.allCases {
            var schritte = [String]()
            for e in einträge where e.teil == teil && !schritte.contains(e.stand) {
                schritte.append(e.stand)
            }
            guard !schritte.isEmpty else { continue }
            var zeile = teil.titel + " · " + schritte.joined(separator: ", ")
            if let i = plätze.firstIndex(of: teil), antworten.indices.contains(i) {
                zeile += " · «" + antworten[i] + "»"
            }
            sätze.append(zeile + ".")
        }
        if !sätze.isEmpty { sätze.append("Ob zugehört oder selbst gelesen wurde, bleibt offen.") }
        return sätze.joined(separator: " ")
    }

    mutating func unterbrechen() { offen = nil }

    mutating func anwenden(_ schritt: Schritt, bezug: Bezug, runde: Int, karte: Reisekarte, tipp: Bool) -> Bool {
        guard bezug.runde == runde, bezug.karte == karte.id else { return false }
        switch schritt {
        case .anfragen:
            guard bezug.nummer == einträge.count + 1, karte.lesefelder(tipp: tipp).contains(where: { $0.id == bezug.teil })
            else { return false }
            einträge.append(Eintrag(teil: bezug.teil))
            offen = bezug
        case .rückmeldung(let start):
            guard offen == bezug, bezug.nummer == einträge.count, bezug.nummer > 0 else { return false }
            einträge[bezug.nummer - 1].gestartet = start
            offen = nil
        }
        return true
    }

    struct Fassung: Sendable {
        let original, auftrag, text: String
        let antwortsprache: Reisefach
    }

    static let fassungen: [String: Fassung] = {
        var liste = [String: Fassung]()
        for zeile in texte.split(whereSeparator: \.isNewline) {
            let f = zeile.split(separator: "|", omittingEmptySubsequences: false).map(String.init)
            guard f.count == 5, !f[0].isEmpty, !f[1].isEmpty, !f[2].isEmpty,
                  liste[f[0]] == nil, let sprache = Reisefach(rawValue: f[4]),
                  [.deutsch, .englisch, .franzoesisch].contains(sprache) else { return [:] }
            liste[f[0]] = Fassung(original: f[1], auftrag: f[2], text: f[3], antwortsprache: sprache)
        }
        return liste.count == 132 ? liste : [:]
    }()
}

public extension Lernreise.Antwort {
    /// Erst nach der Abgabe steht beim angefragten Platz der Wortlaut
    /// aus genau dieser Runde. Im Journal bleibt nur der Bezug gespeichert.
    var vorlesebericht: String { kartenstimme.formatieren(antworten: karte.antworten) }
}

public extension Lernreise.Runde {
    func bezug(_ teil: Kartenstimme.Teil) -> Kartenstimme.Bezug? {
        guard abgabe == nil, let karte, karte.lesefelder(tipp: tipp).contains(where: { $0.id == teil }) else { return nil }
        return Kartenstimme.Bezug(runde: nummer, karte: karte.id, nummer: kartenstimme.einträge.count + 1, teil: teil)
    }
}

public extension Reisekarte {
    /// Im Sprachfach nie den vollständigen gemischten Satz als deutschen
    /// Auftrag lesen. Die Antworten folgen den tatsächlich sichtbaren Plätzen.
    func lesefelder(tipp offen: Bool) -> [Kartenstimme.Feld] {
        guard antworten.count == 3 else { return [] }
        var felder = [Kartenstimme.Feld]()
        var sprache = Reisefach.deutsch
        let fremd = fach == .englisch || fach == .franzoesisch
        if fach == .deutsch || fremd {
            guard let f = Kartenstimme.fassungen[id], f.original == frage,
                  f.antwortsprache == .deutsch || f.antwortsprache == fach else { return [] }
            felder.append(.init(id: .auftrag, text: f.auftrag, sprache: .deutsch))
            if !f.text.isEmpty { felder.append(.init(id: .lesetext, text: f.text, sprache: fach)) }
            sprache = f.antwortsprache
        } else {
            felder.append(.init(id: .auftrag, text: sprechtext(frage), sprache: .deutsch))
        }
        let komma = id == "deutsch-5-komma-v1" || id == "modul-v1-B-deutsch-5-bezug-v1"
        func mitZeichen(_ text: String) -> String {
            komma ? text.replacingOccurrences(of: ",", with: " Komma") : text
        }
        let plätze: [Kartenstimme.Teil] = [.erste, .zweite, .dritte]
        for (i, text) in antworten.enumerated() {
            felder.append(.init(id: plätze[i], text: mitZeichen(sprechtext(text)), sprache: sprache))
        }
        if !fremd {
            if offen { felder.append(.init(id: .tipp, text: sprechtext(tipp), sprache: .deutsch)) }
            let satz = mitZeichen(vorlesetext) + (offen ? " Tipp. " + sprechtext(tipp) : "")
            felder.append(.init(id: .ganzeKarte, text: satz, sprache: .deutsch))
        }
        if fach.liestMesswerte {
            for i in felder.indices { felder[i].mitMesswerten = true }
        }
        return felder
    }
}
