import Foundation

/// Eine kleine Auswahl bleibt während des Übens stabil. Die Auswertung liest
/// nur passende, bereits bestätigte Einträge aus dem vorhandenen Sprachjournal.
public struct Wortrunde: Equatable, Sendable {
    public struct Karte: Equatable, Sendable, Identifiable {
        public let station: Lernstation
        public let wiederholen: Bool
        public var id: String { station.code }
    }

    public struct Ergebnis: Equatable, Sendable, Identifiable {
        public let karte: Karte
        public let wert: Sprachjournal.Abgleich
        public var id: String { karte.id }

        public var rat: String {
            switch wert {
            case .gleich: "Setze den Ausdruck in einen anderen Satz ein."
            case .zeichen: "Schreibe den Ausdruck noch einmal. Prüfe die Zeichen an den Buchstaben."
            case .schreibung: "Schreibe den Ausdruck noch einmal. Prüfe grosse und kleine Buchstaben."
            case .offen: "Vergleiche die Bedeutung im Satz. Ein anderer Wortlaut kann ebenfalls passen."
            case .aufgedeckt: "Decke die Lösung zu. Welcher Ausdruck fällt dir jetzt ein?"
            }
        }

        public func üben(_ richtung: Sprachjournal.Richtung) -> Lückenrunde {
            if wert == .gleich || wert == .offen, let satz = Lückensatz.finden(id) {
                return Lückenrunde(satz)
            }
            return Lückenrunde(karte.station, richtung: richtung, abgleich: wert)
        }
    }

    public let ort: Reisekanton
    public let klasse: Int
    public let fach: Reisefach
    public let richtung: Sprachjournal.Richtung
    public let karten: [Karte]
    private let anfang: [Sprachjournal.Eintrag]

    /// Die Liste kann durch die Suche eingegrenzt sein. Fremde Stationen und
    /// doppelte Vorderseiten werden vor dem Anzeigen ausgeschlossen.
    public init?(journal: Sprachjournal, ort: Reisekanton, klasse: Int, fach: Reisefach,
                 richtung: Sprachjournal.Richtung, auswahl: [Lernstation], jetzt: Int64) {
        guard (1...6).contains(klasse), (1...253_402_300_799).contains(jetzt),
              fach == .englisch || fach == .franzoesisch else { return nil }
        let vorrat = Sprachjournal.vorrat(ort, klasse, fach)
        let codes = Set(auswahl.filter { $0.kanton == ort && $0.fach == fach }.map(\.code))
        let erlaubt = vorrat.filter { codes.contains($0.code) }
        var gesehen = Set<String>()
        var teil = [Karte]()
        for s in journal.sortieren(erlaubt, richtung, jetzt: jetzt) {
            let stand = journal.stand(s, richtung, jetzt: jetzt)
            guard stand == .fällig || stand == .neu else { continue }
            let vorn = Lernstation.schreibform(richtung.aufgabe(s)).lowercased()
            guard !vorn.isEmpty, gesehen.insert(vorn).inserted else { continue }
            teil.append(Karte(station: s, wiederholen: stand == .fällig))
            if teil.count == 5 { break }
        }
        guard !teil.isEmpty else { return nil }
        self.ort = ort
        self.klasse = klasse
        self.fach = fach
        self.richtung = richtung
        karten = teil
        anfang = journal.einträge
    }

    public var einladung: String {
        let anzahl = karten.count
        let titel = anzahl == 1 ? "Eine Karte üben" : "\(anzahl) Karten üben"
        let fällig = karten.filter(\.wiederholen).count
        if fällig == 0 { return titel + " · neu" }
        if fällig == anzahl { return titel + " · wiederholen" }
        return titel + " · \(fällig) fällig, \(anzahl - fällig) neu"
    }

    public func stand(_ journal: Sprachjournal, ort: Reisekanton, klasse: Int,
                      fach: Reisefach, richtung: Sprachjournal.Richtung) -> [Ergebnis]? {
        let liste = journal.einträge
        guard ort == self.ort, klasse == self.klasse, fach == self.fach, richtung == self.richtung,
              liste.count >= anfang.count, liste.count <= anfang.count + karten.count,
              liste.starts(with: anfang) else { return nil }
        var ergebnisse = [Ergebnis]()
        for (karte, e) in zip(karten, liste.dropFirst(anfang.count)) {
            guard e.kanton == ort, e.klasse == klasse, case .karte(let id, let weg, let wert) = e.inhalt,
                  karte.id == id, weg == richtung else { return nil }
            ergebnisse.append(Ergebnis(karte: karte, wert: wert))
        }
        return ergebnisse
    }
}
