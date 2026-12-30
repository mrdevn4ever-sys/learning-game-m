import Foundation

/// Nur die Bestätigung des Players belegt einen Start. Die Kennung laufender
/// Anfragen ist flüchtig. Der Bericht enthält weder Texte noch Tonaufnahmen.
public struct Kapitelton: Sendable {
    public struct Beleg: Codable, Equatable, Sendable {
        public fileprivate(set) var start = false
        public fileprivate(set) var ausfall = false
        public fileprivate(set) var ungeklärt = false
        public fileprivate(set) var ohneStimme = false

        var gültig: Bool {
            let angefragt = start || ausfall || ungeklärt
            return ohneStimme != angefragt
        }

        public var anzeige: String {
            if ohneStimme { return "Für dieses Beispiel fehlt die Stimme. Öffne «Mitlesen»." }
            // Ein früherer Versuch sagt nichts über einen weiteren ohne Rückmeldung.
            if ungeklärt && (start || ausfall) {
                var sätze = [String]()
                if start { sätze.append("Bei einem Versuch ist der Ton gestartet.") }
                if ausfall { sätze.append("Ein Tonstart hat nicht geklappt.") }
                sätze.append("Bei einem weiteren Versuch ist unklar, ob der Ton gestartet ist.")
                return sätze.joined(separator: " ")
            }
            if start && ausfall { return "Der Ton ist gestartet. Ein anderer Versuch hat nicht geklappt." }
            if start { return "Ton gestartet" }
            if ausfall { return "Der Ton ist nicht gestartet." }
            return "Der Tonstart wurde nicht bestätigt."
        }

        public var text: String {
            if ohneStimme { return "Hörbeispiel · Keine passende Stimme verfügbar." }
            var teile = [String]()
            if start { teile.append("Ton gestartet") }
            if ausfall { teile.append("Start fehlgeschlagen") }
            if ungeklärt { teile.append("Anfrage ohne bestätigtes Ergebnis") }
            let grenze = start ? " Ob das Kind zugehört oder den Inhalt verstanden hat, bleibt offen." : ""
            return "Hörbeispiel · " + teile.joined(separator: " · ") + "." + grenze
        }
    }

    public init() {}
    private var beleg = Beleg()
    private var anfrage: UUID?
    public var wartet: Bool { anfrage != nil }

    public var stand: Beleg? {
        var kopie = beleg
        if wartet { kopie.ungeklärt = true }
        return kopie.gültig ? kopie : nil
    }

    public mutating func stimmeFehlt() {
        guard anfrage == nil, stand == nil else { return }
        beleg.ohneStimme = true
    }

    public mutating func beginnen() -> UUID? {
        guard !wartet, !beleg.ohneStimme else { return nil }
        let id = UUID()
        anfrage = id
        return id
    }

    public mutating func antwort(_ id: UUID, gestartet: Bool) {
        guard anfrage == id else { return }
        anfrage = nil
        if gestartet { beleg.start = true } else { beleg.ausfall = true }
    }

    public mutating func unterbrechen() {
        guard wartet else { return }
        anfrage = nil
        beleg.ungeklärt = true
    }
}

extension Transferaufgabe {
    public struct Sprechstück: Equatable, Sendable {
        public let text: String
        public let sprache: Reisefach
    }

    /// In den acht redaktionellen Sprachaufgaben stehen die fremdsprachigen
    /// Teile der Anleitung in Guillemets. «ab» ist die deutsche Übersetzung.
    /// Die Kennzeichnung betrifft nur diese festen Texte, keine Kindereingaben.
    public func sprechstücke(_ text: String) -> [Sprechstück] {
        guard hörtext != nil else { return [.init(text: text, sprache: .deutsch)] }
        var teile = [Sprechstück]()
        func anhängen(_ s: Substring, _ sprache: Reisefach) {
            if s.isEmpty { return }
            if let letzter = teile.last, letzter.sprache == sprache {
                teile[teile.count - 1] = .init(text: letzter.text + s, sprache: sprache)
            } else {
                teile.append(.init(text: String(s), sprache: sprache))
            }
        }
        var rest = text[...]
        while let a = rest.firstIndex(of: "«"), let b = rest[a...].firstIndex(of: "»") {
            anhängen(rest[..<a], .deutsch)
            let zitat = rest[a...b]
            anhängen(zitat, zitat == "«ab»" ? .deutsch : fach)
            rest = rest[rest.index(after: b)...]
        }
        anhängen(rest, .deutsch)
        return teile
    }
}
