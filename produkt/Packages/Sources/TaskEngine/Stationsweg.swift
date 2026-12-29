import Foundation

public extension Stationsjournal {
    /// Eigene Angabe zur zweiten Aufgabe. Die Lösung selbst wird weder
    /// gespeichert noch durch die App beurteilt.
    enum Anwendung: String, Codable, Equatable, Sendable, CaseIterable {
        case passt, unsicher, üben, offen

        public var titel: String {
            switch self {
            case .passt: "Mein Weg passt für mich."
            case .unsicher: "Ich bin noch unsicher."
            case .üben: "Ich möchte das noch einmal üben."
            case .offen: "Ich habe es noch nicht versucht."
            }
        }
    }

    enum ZweiteAufgabe: Equatable, Sendable {
        case verdeckt, verglichen, eigeneAngabe(Anwendung)

        public var sichtbar: Bool { self != .verdeckt }
        public var angabe: Anwendung? {
            if case .eigeneAngabe(let wert) = self { return wert }
            return nil
        }

        public var beschreibung: String {
            switch self {
            case .verdeckt: "Keine Angabe zur zweiten Aufgabe."
            case .verglichen: "Vergleich zur zweiten Aufgabe geöffnet. Keine eigene Einschätzung."
            case .eigeneAngabe(let wert):
                "Eigene Einschätzung zur zweiten Aufgabe · \(wert.titel) Die Ausführung bleibt offen."
            }
        }
    }

    struct Lernschritt: Equatable, Sendable {
        public enum Weg: Sendable, Equatable {
            case ersterSchritt, beispiel, hinweis, praktisch, eingeben, erklären, andersAnwenden
        }
        public let weg: Weg
        public let grund: String
        public let auftrag: String
        public var text: String { [grund, auftrag].joined(separator: " ") }
    }

    /// Ein gespeicherter Versuch ist nur veränderbar, solange er der letzte
    /// zu diesem Code ist und noch kein weiterer Versuch begonnen hat.
    func istAktuell(_ id: Kennung) -> Bool {
        blatt(id.kanton, id.code) == nil && letzter(id.kanton, id.code)?.id == id
    }

    func nächsterSchritt(_ id: Kennung) -> Lernschritt? {
        guard let b = belege.last(where: { $0.id == id }) else { return nil }
        guard b.arbeitsblatt == nil else { return nil }
        let s = b.blatt.station
        let alt = belege.last { $0.id.kanton == id.kanton && $0.id.code == id.code && $0.id.nummer < id.nummer }
        if !b.passt {
            if alt?.passt == false {
                return Lernschritt(weg: .beispiel,
                    grund: "Bei den letzten beiden Versuchen wich die Antwort ab. Erkläre das Beispiel Schritt für Schritt.",
                    auftrag: s.beispiel)
            }
            if b.eingabe == .zahl(.anderer) {
                return Lernschritt(weg: .ersterSchritt,
                    grund: "Die Zahl liegt ausserhalb der beiden Antwortmöglichkeiten. Prüfe, welche Grösse gesucht ist.",
                    auftrag: s.schritt)
            }
            return Lernschritt(weg: .hinweis,
                grund: "Die Antwort weicht vom Vergleich ab. Suche mit diesem Tipp nach dem Unterschied.",
                auftrag: s.tipp)
        }
        if let weg = b.eigenerWeg, weg.fertig, weg.form == .offen {
            return Lernschritt(weg: .andersAnwenden,
                grund: "Du hast den Vergleich ohne eigenen Versuch geöffnet. Probier es einmal mit einer Skizze.",
                auftrag: s.wechsel)
        }
        // Das zweite Blatt hat einen eigenen Auftrag mit anderen Angaben.
        // Bei direktem Vergleich bleibt die erste Aufgabe ausdrücklich ein Beispiel.
        if let weg = b.eigenerWeg, weg.fertig, let wahl = weg.vergleich.angabe {
            switch wahl {
            case .unsicher:
                return Lernschritt(weg: .hinweis,
                    grund: "Du bist bei der zweiten Aufgabe noch unsicher. Prüfe diese Stelle.",
                    auftrag: s.hilfenZumWechsel[0])
            case .üben:
                return Lernschritt(weg: .ersterSchritt,
                    grund: "Du möchtest die zweite Aufgabe üben. Probiere diesen Schritt.",
                    auftrag: s.hilfenZumWechsel[1])
            case .offen, .passt: break
            }
        }
        switch (b.erneuterWeg?.vergleich ?? b.zweite).angabe {
        case .unsicher:
            return Lernschritt(weg: .beispiel,
                grund: "Du bist bei der zweiten Aufgabe noch unsicher. " + s.hilfenZumWechsel[0] + " Vergleiche danach mit dem Beispiel aus der ersten Aufgabe.",
                auftrag: s.beispiel)
        case .üben:
            return Lernschritt(weg: .ersterSchritt,
                grund: "Für die zweite Aufgabe kannst du so beginnen. " + s.hilfenZumWechsel[1] + " Zum Vergleichen folgt der erste Schritt der ersten Aufgabe.",
                auftrag: s.schritt)
        case .offen:
            return Lernschritt(weg: .andersAnwenden,
                grund: "Du hast die zweite Aufgabe noch offen gelassen. Versuche sie mit einer Skizze oder erkläre sie laut.",
                auftrag: s.wechsel)
        default: break
        }
        // Ein offener Blick braucht einen Hinweis. Die Fristen gespeicherter
        // V1-Versuche beruhen weiterhin auf der bisherigen Wiederholungsregel.
        if let werk = b.blatt.werk, werk.wiederholen || werk.aktuell?.blick == .offen {
            let grund = werk.schritte.isEmpty
                ? "Du hast den Werkplan ausgelassen. Wähle eine Idee und achte auf dieses Merkmal."
                : werk.hinweis
            return Lernschritt(weg: .praktisch, grund: grund, auftrag: werk.merkmal)
        }
        if let plan = b.blatt.plan, plan.wiederholen {
            let grund: String
            if plan.ausgelassen {
                grund = "Der letzte Plan blieb offen. Lege die drei Karten in eine Reihenfolge."
            } else if plan.letzter?.passt == true {
                grund = "Dein neuer Plan passt jetzt. Erkläre, was du umgestellt hast. Die App hat nur die Karten verglichen."
            } else {
                grund = "Deine Antwort zur Frage passt. Vergleiche auch die Reihenfolge der Bewegungskarten."
            }
            return Lernschritt(weg: .praktisch, grund: grund, auftrag: s.auftrag)
        }
        if let musik = b.blatt.musik, musik.wiederholen {
            let grund: String
            if musik.ausgelassen {
                grund = "Das Klangraster blieb offen. Schau die Zeichen an oder höre die Vorlage."
            } else if musik.letzter?.gleich == true && musik.erster?.gleich == false {
                grund = "Dein neues Raster passt jetzt zur Vorlage. Zeige, welches Feld du verändert hast."
            } else if musik.letzter?.gleich == true {
                grund = "Dein Raster passt. Vergleiche die beiden Beispiele noch einmal, Feld für Feld."
            } else {
                grund = "Deine Antwort zur Frage passt. Vergleiche dein Raster mit der Vorlage."
            }
            return Lernschritt(weg: .praktisch, grund: grund, auftrag: s.auftrag)
        }
        if b.hilfeGenutzt {
            return Lernschritt(weg: .hinweis,
                grund: "Eine Hilfe war geöffnet. Probiere die Aufgabe erneut und öffne den Tipp erst, wenn du ihn brauchst.",
                auftrag: s.auftrag)
        }
        if case .wahl = b.eingabe {
            return Lernschritt(weg: .eingeben, grund: "Deine Auswahl passt. Versuche die Antwort beim nächsten Mal selbst einzugeben.",
                               auftrag: b.blatt.fragestellung)
        }
        if (b.erneuterWeg?.vergleich ?? b.zweite).angabe == .passt {
            return Lernschritt(weg: .erklären,
                grund: "Deine Eingabe passt. Du findest auch deinen zweiten Weg passend. Erkläre jemandem, woran du das erkennst.",
                auftrag: s.ziel)
        }
        return Lernschritt(weg: .andersAnwenden,
            grund: "Deine Eingabe passt. Erprobe die Idee in einer zweiten Situation.", auftrag: s.wechsel)
    }

    /// Bestätigte Abgabe als Anker. Eine spätere Selbsteinschätzung
    /// darf eine bereits fällige Wiederholung nicht nach hinten verschieben.
    func termin(_ k: Reisekanton, _ code: String, jetzt: Int64) -> Int64? {
        guard blatt(k, code) == nil, let b = letzter(k, code),
              zeitGültig(k, code, jetzt: jetzt) else { return nil }
        let ab = b.zeit + (b.frühWiederholen ? 86_400 : 259_200)
        guard ab <= 253_402_300_799 else { return nil }
        return min(ab, b.beibehaltenerTermin ?? ab)
    }

    func wiederholen(_ auswahl: [Lernstation], kanton: Reisekanton, jetzt: Int64) -> [Lernstation] {
        auswahl.compactMap { s -> (Int64, Lernstation)? in
            guard s.passt(in: kanton), letzter(kanton, s.code)?.eigenerWeg?.fertig != false,
                  let zeit = termin(kanton, s.code, jetzt: jetzt), zeit <= jetzt else { return nil }
            return (zeit, s)
        }.sorted { ($0.0, $0.1.code) < ($1.0, $1.1.code) }.map { $0.1 }
    }
}

extension Stationsjournal.Beleg {
    var hilfeGenutzt: Bool { blatt.tipps > 0 || blatt.material || blatt.worthilfe || blatt.nachAuswahl }
    var praxisErneut: Bool {
        blatt.plan?.wiederholen == true || blatt.musik?.wiederholen == true || blatt.werk?.wiederholen == true
    }
    var frühWiederholen: Bool {
        if !passt || hilfeGenutzt || praxisErneut { return true }
        if let weg = ersterWeg, weg.hilfen > 0 || weg.form == .offen { return true }
        if let angabe = zweite.angabe { return angabe != .passt }
        return false
    }
}
