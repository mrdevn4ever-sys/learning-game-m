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

public extension Lernreise {
    struct Modulangebot: Identifiable, Equatable, Sendable {
        public enum Anlass: Equatable, Sendable {
            case übersprungen, anders, andersMitTipp, passendMitTipp
        }
        public let id: String
        public let titel: String
        public let anlass: Anlass
        public let wiederholung: Bool
        let aktion: Aktion

        public var hinweis: String {
            switch anlass {
            case .übersprungen: return "Du hast die Frage übersprungen. Schau dir zuerst ein Beispiel an oder probiere eine andere Frage."
            case .anders: return "Deine Wahl passte noch nicht. Was fällt dir beim Beispiel auf?"
            case .andersMitTipp: return "Auch mit dem Tipp war die Frage knifflig. Schau dir den Weg am Beispiel an."
            case .passendMitTipp: return "Deine Wahl passte mit dem Tipp. Möchtest du es bei der nächsten Frage ohne Tipp probieren?"
            }
        }
    }

    /// V1 hängt nur von der fertigen Runde und der Reihenfolge im Heft ab.
    /// Die letzte Auswahl einer übersprungenen Karte spielt keine Rolle.
    internal func modulwechselV1(_ vorher: String) -> Modulangebot? {
        guard let r = runde, r.fertig, r.istModultest, r.kanton == kanton, r.stufe == stufe,
              let karte = r.karten.first(where: { $0.id == vorher }), modulpause(karte.fach) == nil,
              let f = Modulfrage.finden(vorher) else { return nil }
        let anlass: Modulangebot.Anlass
        if let a = r.antworten.first(where: { $0.karte.id == vorher }) {
            guard !a.passt || a.mitTipp else { return nil }
            anlass = a.passt ? .passendMitTipp : (a.mitTipp ? .andersMitTipp : .anders)
        } else {
            anlass = .übersprungen
        }
        let familie = Modulfrage.familie(f.abschnitt)
        let ids = Set(familie.map(\.id))
        var zuletzt = [String: Int]()
        for nr in modulspuren.indices.reversed() {
            let id = modulspuren[nr].id
            if ids.contains(id), zuletzt[id] == nil { zuletzt[id] = nr }
            if zuletzt.count == ids.count { break }
        }
        guard familie.count == 3, let nächste = Modulplan.nächsteV1(familie, zuletzt: zuletzt),
              nächste.id != vorher else { return nil }
        return Modulangebot(id: f.abschnitt, titel: f.titel, anlass: anlass,
                            wiederholung: zuletzt[nächste.id] != nil,
                            aktion: .modulwechselV1(von: r.nummer, vorher: vorher, nächste: nächste.id))
    }

    var modulangebote: [Modulangebot] {
        guard let r = runde, r.fertig, r.istModultest else { return [] }
        return r.karten.compactMap { modulwechselV1($0.id) }
    }

    func modulwechsel(_ angebot: Modulangebot) -> Aktion? {
        guard case .modulwechselV1(_, let vorher, _) = angebot.aktion,
              modulwechselV1(vorher) == angebot else { return nil }
        return angebot.aktion
    }

    func nachlesen(_ angebot: Modulangebot) -> Lernlektion? {
        guard case .modulwechselV1(_, let vorher, _)? = modulwechsel(angebot),
              let f = Modulfrage.finden(vorher), let seite = f.hilfe?.seite,
              seite.stufe == stufe, seite.fach == f.karte.fach, fächer.contains(seite.fach) else { return nil }
        return seite
    }
}
