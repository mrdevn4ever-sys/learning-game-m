/// Die Kennung der Modulfrage bezeichnet weiterhin ihren ursprünglichen
/// Abschnitt. Ein konkreter Fall und die zugehörige Seite werden getrennt
/// nach Frage ausgewählt, auch wenn die Optionen in der Runde gemischt sind.
public extension Modulfrage {
    struct Hilfe: Sendable, Equatable {
        public let seite: Lernlektion
        public let beispiel: String
    }

    var hilfe: Hilfe? {
        if variante == "C", let t = Modultransfer.alle[abschnitt] {
            return Hilfe(seite: lektion, beispiel: t.beispiel)
        }
        return Self.hilfen[id]
    }

    private static let hilfen: [String: Hilfe] = {
        var seiten = [String: [Lernlektion]]()
        for kanton in Reisekanton.allCases {
            for klasse in 1...6 {
                for fach in kanton.fächer(stufe: klasse) {
                    guard let pfad = Lernpfad(fach: fach, stufe: klasse, kanton: kanton) else { return [:] }
                    for ziel in pfad.abschnitte {
                        if let schon = seiten[ziel.id], schon != ziel.lektionen { return [:] }
                        seiten[ziel.id] = ziel.lektionen
                    }
                }
            }
        }
        var hilfen = [String: Hilfe]()
        for zeile in modulbeispiele.split(whereSeparator: \.isNewline) {
            let f = zeile.split(separator: "|", omittingEmptySubsequences: false).map(String.init)
            guard f.count == 3, let frage = finden(f[0]), hilfen[frage.id] == nil,
                  let seite = seiten[frage.abschnitt]?.first(where: { $0.id == f[1] }),
                  !f[2].isEmpty, f[2] != frage.karte.grund else { return [:] }
            hilfen[frage.id] = Hilfe(seite: seite, beispiel: f[2])
        }
        return hilfen.count == seiten.count * 2 ? hilfen : [:]
    }()
}
