/// Vor einem neuen Versuch die noch erreichbare zweite Arbeit schützen.
/// Der Vorschlag ist kein Journalereignis. Ein Abbruch verändert keine Frist.
public extension Stationsjournal {
    enum Einstieg: Equatable, Sendable {
        case fortsetzen(Kennung)
        case wählen(Kennung)
        case beginnen(Kennung)
    }

    func einstieg(_ s: Lernstation, kanton: Reisekanton, klasse: Int) -> Einstieg? {
        guard s.klasse == klasse, s.passt(in: kanton), kanton.fächer(stufe: klasse).contains(s.fach),
              Lernstation.finden(s.code) == s else { return nil }
        if let b = blatt(kanton, s.code) { return .fortsetzen(b.id) }
        if let alt = letzter(kanton, s.code) {
            if alt.arbeitsblatt != nil { return .fortsetzen(alt.id) }
            if alt.zweite.sichtbar, alt.erneuterWeg == nil { return .wählen(alt.id) }
        }
        return .beginnen(nächste(kanton, s.code))
    }

    /// Nach einer Wartezeit und vor jeder Wahl dieselbe Ausgabe erneut prüfen.
    func neuerVersuch(statt alt: Kennung, station: Lernstation, kanton: Reisekanton, klasse: Int) -> Kennung? {
        guard einstieg(station, kanton: kanton, klasse: klasse) == .wählen(alt) else { return nil }
        return nächste(kanton, station.code)
    }
}
