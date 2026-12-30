/// Die bestätigte Antwort enthält die damalige Reihenfolge der Knöpfe.
/// Der nächste Fall und unbestätigte Wahlen bleiben hier verborgen.
public struct Modulrückblick: Sendable {
    public let frage: Modulfrage
    public let antwort: Lernreise.Antwort
    public var wahl: String { antwort.karte.antworten[antwort.wahl] }
    public var lösung: String { antwort.karte.antworten[antwort.karte.richtig] }
    public var schritt: String? { frage.prüfschritt(für: antwort) }

    public init?(_ stand: Jahresbilanz.Abschnitt) {
        guard let a = stand.letzte, let f = Modulfrage.finden(a.karte.id),
              f.abschnitt == stand.id, a.karte.antworten.count == 3,
              a.karte.antworten.indices.contains(a.wahl),
              a.karte.antworten.indices.contains(a.karte.richtig) else { return nil }
        frage = f
        antwort = a
    }
}

public extension Lernreise {
    /// Für die Schlussansicht genügt der Abschnitt. Die unbestätigte Wahl,
    /// der Kartentipp und die nächste Frage gehören nicht in diesen Hinweis.
    struct OffenesModulthema: Equatable, Sendable, Identifiable {
        public let id: String
        public let titel: String
        fileprivate let karte: String
        fileprivate let nummer: Int
        fileprivate let ort: Reisekanton
    }

    var offeneModulthemen: [OffenesModulthema] {
        guard let r = runde, r.istModultest, r.fertig, r.ausgelassen > 0,
              r.kanton == kanton, r.stufe == stufe else { return [] }
        // Eine ältere Wahl zur gleichen Frage zählt nur in ihrer eigenen Runde.
        let bestätigt = Set(r.antworten.map { $0.karte.id })
        var themen = [OffenesModulthema]()
        for k in r.karten where !bestätigt.contains(k.id) {
            guard let f = Modulfrage.finden(k.id), let seite = f.hilfe?.seite,
                  seite.stufe == stufe, seite.fach == k.fach, fächer.contains(k.fach) else { return [] }
            themen.append(OffenesModulthema(id: f.abschnitt, titel: f.titel, karte: k.id,
                                             nummer: r.nummer, ort: kanton))
        }
        return themen.count == r.ausgelassen ? themen : []
    }

    /// Die Hilfeseite kann sich bei A, B und C im selben Abschnitt unterscheiden.
    /// Beim Antippen erneut prüfen, ob der Hinweis noch zu dieser Runde gehört.
    func nachlesen(_ thema: OffenesModulthema) -> Lernlektion? {
        guard offeneModulthemen.contains(thema) else { return nil }
        return Modulfrage.finden(thema.karte)?.hilfe?.seite
    }
}
