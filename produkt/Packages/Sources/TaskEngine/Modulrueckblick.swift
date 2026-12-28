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
