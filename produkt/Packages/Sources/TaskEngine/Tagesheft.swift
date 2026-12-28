import Foundation

/// Pro Kanton und Klasse bleibt genau ein selbst gewählter Auftrag offen.
/// Kein täglicher Zwang. Auch nach einem Datumswechsel bleibt die Arbeit erhalten.
public struct Tagesheft: Sendable, Equatable {
    public struct Kennung: Sendable, Codable, Hashable {
        public let ort: Reisekanton
        public let ziel: String
        public let nummer: Int
        public let art: Tagesweg.Art
    }
    public enum Angabe: String, Sendable, Codable, CaseIterable {
        case erklärt, üben, unsicher
        public var text: String {
            switch self {
            case .erklärt: "Ich konnte meinen Weg erklären."
            case .üben: "Ich möchte das weiter üben."
            case .unsicher: "Ich bin noch unsicher."
            }
        }
    }
    public enum Schritt: Sendable, Equatable, Codable {
        case beginnen, vergleichen, ablegen
        case einschätzen(Angabe)
    }
    public struct Blatt: Sendable, Equatable, Identifiable {
        public let id: Kennung
        public let weg: Tagesweg
        public let beginn: Int64
        public let bekannt: Bool
        public fileprivate(set) var vergleich = false
        public fileprivate(set) var ende: Int64?
        public fileprivate(set) var angabe: Angabe?
        fileprivate let epoche: Int
        fileprivate var beibehaltenerTermin: Int64?
        public var aufgabe: String { weg.aufgabe(id.art) }
        public var beispiel: String { weg.beispiel(id.art) }
        public var status: String {
            if let angabe { return "Eigene Angabe · " + angabe.text }
            if ende != nil { return "Ohne eigene Angabe beendet." }
            return "Noch offen."
        }
        public var bericht: String {
            let f = weg.frage
            return ["Tagesziel · \(id.ort.rawValue) · \(f.klasse). Klasse · \(f.fach.titel) · \(f.titel)",
                    "\(id.art.titel) · " + aufgabe,
                    bekannt ? "Dieser Auftrag war im Tagesheft schon einmal offen." : "",
                    vergleich ? "Beispielweg geöffnet." : "Beispielweg blieb zu.", status,
                    "Die App prüft die eigene Ausführung nicht. Die Verbindung zur Station belegt keine dortige Arbeit."]
                .filter { !$0.isEmpty }.joined(separator: "\n")
        }
    }

    private struct Auswahl: Hashable, Sendable {
        let ort: Reisekanton
        let klasse: Int
    }
    private struct Bezug: Hashable, Sendable {
        let ort: Reisekanton
        let ziel: String
    }
    public private(set) var blätter = [Blatt]()
    private var offen = [Auswahl: Int]()
    private var zuletzt = [Bezug: Int]()
    private var schonGezeigt = Set<String>()
    private var zeit: Int64?
    private var epoche = 0

    public init() {}

    public func aktiv(_ ort: Reisekanton, klasse: Int) -> Blatt? {
        offen[Auswahl(ort: ort, klasse: klasse)].map { blätter[$0] }
    }
    public func nächstes(_ weg: Tagesweg, art: Tagesweg.Art) -> Kennung {
        Kennung(ort: weg.ort, ziel: weg.id, nummer: blätter.count + 1, art: art)
    }
    public func letzterEintrag(_ ort: Reisekanton, ziel: String) -> Blatt? {
        zuletzt[Bezug(ort: ort, ziel: ziel)].map { blätter[$0] }
    }

    /// Eine eigene Angabe kann zu einem Übungsvorschlag führen. Ein bloss
    /// geöffnetes oder abgelegtes Blatt ersetzt keine frühere Angabe.
    public func termin(_ b: Blatt, jetzt: Int64) -> Int64? {
        guard let ende = b.ende, let wert = b.angabe, b.beginn > 0, b.epoche == epoche,
              letzterEintrag(b.id.ort, ziel: b.id.ziel) == b,
              (1...253_402_300_799).contains(jetzt), ende > 0, jetzt >= (zeit ?? ende) else { return nil }
        let neu = ende + (wert == .erklärt ? 259_200 : 86_400)
        let ab = min(neu, b.beibehaltenerTermin ?? neu)
        return ab <= 253_402_300_799 ? ab : nil
    }

    mutating func gerätezeit(_ t: Int64) {
        if t == 0 || t < (zeit ?? 0) { epoche += 1 }
        zeit = t
    }

    mutating func anwenden(_ id: Kennung, _ schritt: Schritt, ort: Reisekanton, klasse: Int, zeit t: Int64) -> Bool {
        guard id.ort == ort, id.ziel.utf8.count <= 100,
              let w = Tagesweg.finden(id.ziel, ort: ort), w.frage.klasse == klasse else { return false }
        let gruppe = Auswahl(ort: ort, klasse: klasse)
        if schritt == .beginnen {
            guard offen[gruppe] == nil, id == nächstes(w, art: id.art) else { return false }
            let takt = epoche + ((t == 0 || t < (zeit ?? 0)) ? 1 : 0)
            let bekannt = !schonGezeigt.insert(w.aufgabe(id.art)).inserted
            offen[gruppe] = blätter.count
            blätter.append(Blatt(id: id, weg: w, beginn: t, bekannt: bekannt, epoche: takt))
            return true
        }
        guard let i = offen[gruppe], blätter[i].id == id else { return false }
        switch schritt {
        case .beginnen: return false
        case .vergleichen:
            guard !blätter[i].vergleich else { return false }
            blätter[i].vergleich = true
            return true
        case .ablegen:
            break
        case .einschätzen(let wert):
            guard blätter[i].vergleich else { return false }
            // Erst ein ab dem Termin begonnenes Blatt löst die Erinnerung
            // ab. Eine frühere Einschätzung kann die Frist nur verkürzen.
            if let vorher = letzterEintrag(ort, ziel: id.ziel),
               let ab = termin(vorher, jetzt: t), blätter[i].beginn < ab {
                blätter[i].beibehaltenerTermin = ab
            }
            blätter[i].angabe = wert
            zuletzt[Bezug(ort: ort, ziel: id.ziel)] = i
        }
        blätter[i].ende = t
        offen.removeValue(forKey: gruppe)
        return true
    }
}
