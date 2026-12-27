import Foundation

/// Die verknüpfte Lernseite stammt aus genau demselben Abschnitt wie A oder B.
/// Frage, Hilfsbeispiel und Rückfragen sind eigene Inhalte.
struct Modultransfer: Decodable, Sendable {
    let abschnitt, basis, frage, richtig, falsch1, falsch2: String
    let tipp, grund, anschluss, vergleich, beispiel, hinweis1, hinweis2: String

    static func lesen(_ daten: Data) -> [String: Self] {
        guard let satz = try? JSONDecoder().decode([Self].self, from: daten),
              satz.count == 147, Set(satz.map(\.frage)).count == satz.count else { return [:] }
        var liste = [String: Self]()
        for t in satz {
            let optionen = [t.richtig, t.falsch1, t.falsch2]
            let hilfen = [t.tipp, t.grund, t.anschluss, t.vergleich, t.beispiel, t.hinweis1, t.hinweis2]
            guard liste[t.abschnitt] == nil, !t.abschnitt.isEmpty, t.basis == "A" || t.basis == "B",
                  (1...240).contains(t.frage.count), Set(optionen).count == 3,
                  optionen.allSatisfy({ (1...105).contains($0.count) }),
                  Set(hilfen).count == hilfen.count, !hilfen.contains(t.frage),
                  hilfen.allSatisfy({ (1...225).contains($0.count) }) else { return [:] }
            liste[t.abschnitt] = t
        }
        return liste
    }

    static let alle = lesen(Data(inhalt.utf8))
}

extension Modulfrage {
    static let anwendungen: [String: Self] = {
        var fragen = [String: Self]()
        for t in Modultransfer.alle.values {
            let id = "modul-v1-C-" + t.abschnitt
            guard let quelle = finden("modul-v1-" + t.basis + "-" + t.abschnitt),
                  let hilfe = quelle.hilfe, hilfe.beispiel != t.beispiel else { return [:] }
            let k = Reisekarte(id: id, fach: quelle.karte.fach, stufe: quelle.karte.stufe,
                               frage: t.frage, antworten: [t.richtig, t.falsch1, t.falsch2],
                               richtig: 0, tipp: t.tipp, grund: t.grund)
            fragen[id] = Self(abschnitt: t.abschnitt, variante: "C", karte: k,
                              anschluss: t.anschluss, vergleich: t.vergleich,
                              titel: quelle.titel, lektion: hilfe.seite)
        }
        return fragen
    }()

    public static func familie(_ abschnitt: String) -> [Self] {
        ["A", "B", "C"].compactMap { finden("modul-v1-\($0)-" + abschnitt) }
    }

    /// Die Lage der Antwortknöpfe ändert sich bei der Ziehung. Entscheidend
    /// ist der Text der bestätigten Wahl. Der Hinweis ist keine Diagnose.
    public func prüfschritt(für antwort: Lernreise.Antwort) -> String? {
        let k = antwort.karte
        guard k.id == id, k.frage == karte.frage, k.fach == karte.fach, k.stufe == karte.stufe,
              k.antworten.indices.contains(antwort.wahl), k.antworten.indices.contains(k.richtig),
              k.antworten[k.richtig] == karte.antworten[karte.richtig], !antwort.passt,
              k.antworten.sorted() == karte.antworten.sorted() else { return nil }
        let text = k.antworten[antwort.wahl]
        if variante != "C" { return Modulhinweis.alle[id]?[text] }
        guard let t = Modultransfer.alle[abschnitt] else { return nil }
        switch text {
        case t.falsch1: return t.hinweis1
        case t.falsch2: return t.hinweis2
        default: return nil
        }
    }
}
