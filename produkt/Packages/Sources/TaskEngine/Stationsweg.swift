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

        public func weitereHilfe(_ hilfe: Fragehilfe) -> String {
            switch weg {
            case .hinweis: return hilfe.schritt
            case .ersterSchritt: return hilfe.impuls
            default: return hilfe.impuls + " " + hilfe.schritt
            }
        }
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
        if let hilfe = b.fragehilfe, b.blatt.fragtAktuell {
            if let alt, !alt.passt, alt.blatt.fragestellung == b.blatt.fragestellung {
                let davor = belege.last { $0.id.kanton == id.kanton && $0.id.code == id.code && $0.id.nummer < alt.id.nummer }
                if let davor, !davor.passt, davor.blatt.fragestellung == b.blatt.fragestellung {
                    return Lernschritt(weg: .beispiel,
                        grund: "Du hast es mehrmals versucht. Erkläre die Lösung jemandem in deinen Worten. Was entscheidet zwischen den beiden Antworten?",
                        auftrag: hilfe.vergleich)
                }
                let gleich: Bool
                if case .wahl(let a) = alt.eingabe, case .wahl(let z) = b.eingabe {
                    gleich = alt.blatt.antworten[a] == b.blatt.antworten[z]
                } else { gleich = false }
                return Lernschritt(weg: .ersterSchritt,
                    grund: gleich ? "Du hast zweimal dieselbe Antwort gewählt. Probiere diesen Weg."
                        : "Die letzten beiden Antworten passten noch nicht. Probiere diesen Weg.",
                    auftrag: hilfe.schritt)
            }
            return Lernschritt(weg: .hinweis, grund: hilfe.bezug, auftrag: hilfe.impuls)
        }
        if !b.passt {
            // Gespeicherte Erstfassungen behalten die ursprüngliche Lernidee.
            if alt?.passt == false {
                return Lernschritt(weg: .beispiel,
                    grund: "Rückblick auf den ersten Auftrag. Erkläre das frühere Beispiel Schritt für Schritt.",
                    auftrag: s.beispiel)
            }
            if b.eingabe == .zahl(.anderer) {
                return Lernschritt(weg: .ersterSchritt,
                    grund: "Rückblick auf den ersten Auftrag. Prüfe dort den ersten Schritt.",
                    auftrag: s.schritt)
            }
            return Lernschritt(weg: .hinweis,
                grund: "Dieser Tipp gehört zum ersten Auftrag. Vergleiche ihn mit der Kontrollfrage.",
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

public extension Stationsjournal {
    /// Hilfe für die tatsächlich abgegebene Kontrollfrage. Der erste Auftrag
    /// und die zweite Aufgabe haben jeweils ihre eigenen Angaben und Hilfen.
    struct Fragehilfe: Equatable, Sendable {
        public let impuls, schritt: String
        public let bezug: String
        public let vergleich: String
    }
}

public extension Stationsjournal.Beleg {
    /// Bei eigener Eingabe sind die beiden Möglichkeiten oft noch unbekannt.
    /// Nur den hinterlegten anderen Vorschlag zeigen, nie den Eingabetext.
    var andererVorschlag: String? {
        guard !passt, blatt.fragtAktuell, !blatt.auswahl, arbeitsblatt == nil else { return nil }
        let s = blatt.station
        guard s.antworten.count == 2, s.antworten.indices.contains(s.richtig) else { return nil }
        return s.antworten[1 - s.richtig]
    }

    var fragehilfe: Stationsjournal.Fragehilfe? {
        guard !passt, arbeitsblatt == nil else { return nil }
        let s = blatt.station
        let bezug: String
        switch eingabe {
        case .zahl(.anderer):
            bezug = "Deine Zahl hat einen anderen Wert als beide Vorschläge. Prüfe zuerst, was du zählen oder messen sollst."
        case .zahl(.gegenwert):
            bezug = "Deine Zahl hat denselben Wert wie der andere Vorschlag."
        case .wort:
            bezug = s.bruchfrage ? "Dein Bruch hat den Wert des anderen Vorschlags."
                : "Deine Eingabe passt zum anderen Vorschlag."
        case .wahl:
            bezug = "Vergleiche deine Wahl mit der Frage."
        default: return nil
        }
        let (impuls, schritt) = s.denkanstoss(zur: blatt.fragestellung, bisher: !blatt.abDritterFassung)
        return .init(impuls: impuls, schritt: schritt, bezug: bezug, vergleich: grund)
    }

    /// Die Selbsteinschätzung zur neuen Situation bleibt auch dann sichtbar,
    /// wenn für die Kontrollfrage noch eine andere Empfehlung gilt.
    var zweiteHilfe: String? {
        guard !passt, arbeitsblatt == nil else { return nil }
        let s = blatt.station
        if let weg = eigenerWeg, weg.fertig, weg.form == .offen {
            return "Du hast noch keinen eigenen Versuch gemacht. Zeichne eine Idee zur zweiten Aufgabe oder erkläre sie laut."
        }
        switch (erneuterWeg?.vergleich ?? zweite).angabe {
        case .unsicher: return "Du bist bei der zweiten Aufgabe noch unsicher. " + s.hilfenZumWechsel[0]
        case .üben: return "Du möchtest die zweite Aufgabe üben. " + s.hilfenZumWechsel[1]
        case .offen: return "Die zweite Aufgabe ist noch offen. Zeichne deine Idee oder erkläre sie laut."
        default: return nil
        }
    }
}

extension Lernstation {
    /// Nur den zum Fach gehörenden Vorrat einlesen.
    var fragenhinweis: Fragenhinweis? {
        switch fach {
        case .mathematik: Self.rechenhilfen[code]
        case .deutsch: anlauthilfe ?? Self.deutschhilfen[code]
        case .englisch, .franzoesisch: Self.sprachhilfen[code]
        case .gestalten: Self.bildhilfen[code]
        case .technik: Self.werkhilfen[code]
        case .sport: Self.bewegungshilfen[code]
        case .nmg: Self.naturhilfen[code]
        case .informatik: Self.medienhilfen[code]
        case .musik: Self.musikhilfen[code]
        default: nil
        }
    }

    func denkanstoss(zur wortlaut: String, bisher: Bool = false) -> (String, String) {
        let passend = fach == .deutsch ? deutschhilfe(zur: wortlaut) : fragenhinweis
        let hinweis = bisher ? (Self.frühereHinweise[code] ?? passend) : passend
        if let h = hinweis, h.gehört(zu: self, frage: wortlaut) {
            return (h.impuls, h.schritt)
        }
        switch fach {
        case .mathematik:
            return ("Was ist gesucht?", "Zeichne die Angaben aus der Frage auf. Prüfe die beiden Vorschläge an deiner Zeichnung.")
        case .deutsch where code.hasPrefix("D.4.") || code.hasPrefix("D.5."):
            return ("Welche Stelle ist in den beiden Antworten anders?", "Zeige auf den Unterschied. Lies die Frage noch einmal. Auf welches Merkmal kommt es an?")
        case .deutsch:
            return ("Welches Wort in der Frage hilft dir beim Entscheiden?", "Sag die Frage mit eigenen Worten. Nenne für jede Antwort eine Stelle, die dafür oder dagegen spricht.")
        case .englisch, .franzoesisch:
            return ("Welche Wörter unterscheiden die beiden Antworten?", "Erkläre die Frage auf Deutsch. Vergleiche zuerst die Bedeutung und dann den genauen Wortlaut der Antworten.")
        case .informatik:
            return ("Welche Angabe brauchst du für deine Entscheidung?", "Prüfe beide Vorschläge einzeln. Zeige bei jedem, was nach der Regel oder Angabe in der Frage geschieht.")
        case .nmg:
            return ("Was kannst du aus der Frage sicher wissen?", "Zeige die passende Beobachtung oder Angabe. Was müsstest du bei der anderen Antwort noch wissen?")
        case .musik:
            return ("Auf welches Zeichen oder welchen Klang kommt es an?", "Vergleiche die Beispiele in Gedanken. Zeige den Unterschied mit dem Finger oder beschreibe ihn.")
        case .sport:
            return ("Welche Bewegung oder Regel steht in der Frage?", "Bleib am Platz. Zeichne eine Spielfigur und erkläre mit ihr, welcher Vorschlag zur Frage passt.")
        case .gestalten, .technik:
            return ("Welches Merkmal ist gefragt?", "Zeichne beide Ideen auf Papier. Kreise die Stelle ein, an der du den Unterschied erkennst.")
        default:
            return ("Was ist hier gefragt?", "Erkläre für jeden Vorschlag, welche Angabe dazu passt oder ihm widerspricht.")
        }
    }
}

// Ältere Ereignisse spielen den damaligen Vergleich nach. Die Grundstationen
// und ihre ursprünglichen Lösungen bleiben im Katalog unverändert.
extension Lernstation {
    var frageV2: String {
        switch code {
        case "BS.1.A.1.2c", "MU.1.B.1.2b": frage
        default: frageV3
        }
    }

    var antwortgrundV2: String {
        switch code {
        case "BS.1.A.1.2c", "MA.1.B.1.f", "MU.1.B.1.2b", "NMG.6.1.c", "NMG.9.3.g", "FS2E.6.C.1.c": warum
        default: antwortgrund
        }
    }

    private static let frühereHinweise: [String: Fragenhinweis] = [
        "BS.1.A.1.2c": Fragenhinweis(
            code: "BS.1.A.1.2c", frage: "Tims Herz pocht schon weniger. Er atmet noch genauso schnell wie direkt nach dem Lauf. Was ist zuerst ruhiger geworden?",
            impuls: "Was pocht bei Tim nicht mehr so schnell?",
            schritt: "Zeichne eine Reihe für Herzschläge und eine für Atemzüge. In welcher Reihe werden die Abstände jetzt grösser?",
            antworten: ["Der Atem ist ruhiger geworden.", "Der Herzschlag ist ruhiger geworden."], richtig: 1),
        "D.3.B.1.a": Fragenhinweis(
            code: "D.3.B.1.a", frage: "Ein Kind erzählt vom Ausflug. Welcher Satz sagt auch, wie es sich fühlt?",
            impuls: "Bei welchem Satz spürst du, wie es dem Kind geht?",
            schritt: "Beide Kinder sitzen im Zug. Suche ein Wort für das Gefühl im Bauch.",
            antworten: ["«Ich sitze jetzt im Zug.»", "«Ich sitze im Zug und bin aufgeregt.»"], richtig: 1),
        "MU.1.B.1.2b": Fragenhinweis(
            code: "MU.1.B.1.2b", frage: "Du sprichst «Der Hund bellt» auf drei Schläge und machst auf vier Pause. Wann sagst du «bellt»?",
            impuls: "Wie viele Wörter stehen vor «bellt»?",
            schritt: "Schreibe die drei Wörter unter drei Zahlen. Lass unter der Vier Platz für die Pause.",
            antworten: ["Ich sage es auf Schlag drei.", "Ich sage es auf Schlag vier."], richtig: 0),
        "NMG.9.3.g": Fragenhinweis(
            code: "NMG.9.3.g", frage: "Ein Verein wirbt für die Rückkehr des Markts und zeigt nur alte Bilder voller Stände. Was lässt sich erkennen?",
            impuls: "Welchen Eindruck sollen die vollen Marktstände heute vermitteln?",
            schritt: "Vergleiche den Wunsch des Vereins mit den ausgewählten Bildern. Könnten Fotos von weniger vollen Tagen fehlen?",
            antworten: ["Die Auswahl passt zu seinem heutigen Ziel.", "Die Bilder belegen jeden früheren Markttag."], richtig: 0),
        "FS1F.6.B.1.a": Fragenhinweis(
            code: "FS1F.6.B.1.a", frage: "Welcher Satz beschreibt einen persönlichen Eindruck nach einem französischen Lied?",
            impuls: "Welche Aussage verrät dir, wie sich jemand beim Hören fühlt?",
            schritt: "Stell dir vor, du hörst den Refrain. Achte darauf, welcher Satz etwas über die Lust zum Mitsingen erzählt.",
            antworten: ["Der Refrain macht mir Mut zum Mitsingen.", "Das Lied enthält einen Refrain."], richtig: 0),
    ]
}
