import Foundation

/// Ein offener Rechenversuch. Die Auswahl einer Darstellungsform ist frei.
/// Freie Ziffernentwürfe und Rohhandschrift bleiben auf der Oberfläche.
public struct Legeweg: Equatable, Sendable {
    public enum Aufgabe: String, Sendable, Codable, CaseIterable {
        case start, wechsel, zug, kleiner, anschluss

        public var runde: Legeprobe.Runde {
            switch self {
            case .start: .knöpfe
            case .wechsel: .wechsel
            case .zug: .zug
            case .kleiner: .punkte
            case .anschluss: .anschluss
            }
        }

        public var titel: String {
            let (a, b) = runde.mengen
            return self == .zug ? "Plätze im Zug" : "\(a) + \(b)"
        }

        public var hinweis: String {
            let (a, b) = runde.mengen
            return "Zeige zuerst \(a) und dann \(b). Prüfe beide Gruppen. Wie möchtest du weiterzählen?"
        }

        public var beispiel: String {
            let (a, b) = runde.mengen
            let dazu = 10 - a
            let anzahl = dazu == 1 ? "ein Viereck" : "\(dazu) Vierecke"
            let rest = b - dazu
            return "Bei \(a) Kreisen ist oben noch Platz für \(dazu). Ich nehme \(anzahl) von unten. Oben sind es jetzt zehn, unten bleiben \(rest). Zusammen sind es \(10 + rest). Du darfst einen anderen Weg zeigen."
        }
    }

    public enum Eingabe: String, Sendable, Codable {
        case ohneZahl, tastatur, blatt, vorschlag, korrigiert, nachBlattBearbeitet

        public var text: String {
            switch self {
            case .ohneZahl: "Keine Zahl bestätigt."
            case .tastatur: "Zahl im Eingabefeld bestätigt."
            case .blatt: "Zahl vom Rechenblatt übernommen."
            case .nachBlattBearbeitet: "Die Eingabe wurde nach der Übernahme vom Rechenblatt bearbeitet."
            case .vorschlag: "Mindestens ein Ziffernvorschlag wurde bestätigt."
            case .korrigiert: "Mindestens ein Ziffernvorschlag wurde vor der Abgabe berichtigt."
            }
        }
    }

    public enum Aktion: Sendable, Codable, Equatable {
        case öffnen(Aufgabe), schliessen, nochmals, bereitstellen
        case mengen(Int, Int), hoch, runter, daneben, zurück
        case tipp, vormachen, vorlesen
        case bestätigen(Int?, Eingabe)
    }

    public struct Eintrag: Equatable, Sendable {
        public let aufgabe: Aufgabe
        public let kanton: Reisekanton
        public let zeit: Int64
        public let zahl: Int?
        public let eingabe: Eingabe
        public let bild: Legeprobe
        public let tipp: Bool
        public let vorgezeigt: Bool
        public let vorlesen: Bool
        public let hilfeZuvor: Bool
        public let bereitgestellt: Bool
        public let nachTipp: Bool?
        public let nachBeispiel: Bool?

        public var vergleich: Legeprobe.Vergleich { bild.prüfen(zahl.map { String($0) } ?? "") }

        public var rückfrage: String {
            if vergleich.bild == .mengenPrüfen {
                return "Zeige die beiden Mengen noch einmal. Wie viele Kreise und wie viele Vierecke brauchst du?"
            }
            if vergleich.zahlPasst == false {
                switch vergleich.bild {
                case .frei: return "Zeige die beiden Mengen noch einmal. Vergleiche sie dann mit deiner Zahl."
                case .zehn(let rest): return "Zähle bei zehn weiter. Wie viel kommt mit \(rest) noch dazu?"
                case .doppelt(let menge, let rest): return "Du hast zweimal \(menge) und \(rest) daneben. Hast du alle gezählt?"
                default: return "Beide Mengen passen. Zähle weiter, wenn du von der ersten zur zweiten Gruppe kommst."
                }
            }
            switch vergleich.bild {
            case .frei: return "Magst du auch zeigen, wie du darauf gekommen bist?"
            case .doppelt(_, _): return "Woher kommen die Plättchen neben deinen beiden Gruppen?"
            case .zehn(let rest): return "Wie hast du die Zehn gefüllt? Erkläre, warum \(rest) übrig bleiben."
            default: return "Erzähle, wie du die Kreise und die Vierecke zusammengezählt hast."
            }
        }

        /// Beschreibe ausschliesslich die bestätigte Zahl und das letzte
        /// sichtbare Bild. Kein Urteil über eine gedachte Strategie.
        public var text: String {
            var teile = [String]()
            if let zahl {
                teile.append(vergleich.zahlPasst == true ? "Die bestätigte Zahl \(zahl) stimmt." :
                    "Die bestätigte Zahl \(zahl) passt noch nicht zur Aufgabe.")
            }
            teile.append(eingabe.text)
            switch vergleich.bild {
            case .frei: teile.append("Kein Rechenweg mit Plättchen sichtbar.")
            case .mengenPrüfen: teile.append("Die gelegten Ausgangsmengen weichen vom Auftrag ab.")
            case .gelegt: teile.append("Beide Ausgangsmengen passen. Die Gruppen blieben im letzten Bild unverändert.")
            case .zehn(let rest): teile.append("Ein Zehner und \(rest) weitere Plättchen sind sichtbar.")
            case .doppelt(let menge, let rest): teile.append("Zwei gleich grosse Gruppen und ein Rest sind sichtbar. \(menge) + \(menge) + \(rest).")
            case .anders: teile.append("Im Bild liegen \(bild.oben) oben, \(bild.unten) unten und \(bild.daneben) daneben.")
            }
            if bereitgestellt { teile.append("Die App hat in diesem Versuch auf Wunsch beide Ausgangsmengen bereitgestellt.") }
            if tipp {
                teile.append("Der Tipp wurde angefordert.")
                if let nachTipp {
                    teile.append(nachTipp ? "Die letzte Verschiebung folgte auf den Tipp." : "Die letzte Verschiebung lag vor dem Tipp.")
                }
            }
            if vorgezeigt {
                teile.append("Ein Beispiel wurde angefordert. Darin wird der Weg über die Zehn vorgezeigt.")
                if let nachBeispiel {
                    teile.append(nachBeispiel ? "Die letzte Verschiebung folgte auf die Anforderung des Beispiels." :
                        "Die letzte Verschiebung lag vor der Anforderung des Beispiels.")
                }
            }
            if hilfeZuvor { teile.append("In diesem Profil war bei derselben Aufgabe schon früher eine Hilfe angefordert.") }
            if !tipp && !vorgezeigt { teile.append("Für diese Abgabe wurde weder Tipp noch Beispiel angefordert.") }
            if vorlesen { teile.append("Vorlesen wurde vor der Abgabe angefragt.") }
            teile.append("Andere Hilfen und die Wahl des Denkwegs bleiben offen.")
            return teile.joined(separator: " ")
        }
    }

    public let aufgabe: Aufgabe
    public private(set) var bild: Legeprobe
    public private(set) var tipp = false
    public private(set) var vorgezeigt = false
    public private(set) var vorlesen = false
    public private(set) var abgabe: Eintrag?
    public private(set) var bereitgestellt = false
    private var nachTipp: Bool?
    private var nachBeispiel: Bool?
    let hilfeZuvor: Bool

    init(aufgabe: Aufgabe, hilfeZuvor: Bool) {
        self.aufgabe = aufgabe
        self.bild = Legeprobe(aufgabe.runde)
        self.hilfeZuvor = hilfeZuvor
    }

    mutating func ändern(_ aktion: Aktion, kanton: Reisekanton, zeit: Int64) -> Bool {
        guard abgabe == nil else { return false }
        let alt = self
        switch aktion {
        case .öffnen, .schliessen, .nochmals: return false
        case .bereitstellen:
            guard !bild.mengenPassen else { return false }
            let (a, b) = aufgabe.runde.mengen
            bild.lege(kreise: a, ecken: b)
            bereitgestellt = true
        case .mengen(let a, let b):
            guard bild.kreise != a || bild.ecken != b else { return false }
            bild.lege(kreise: a, ecken: b)
        case .hoch: bild.hoch()
        case .runter: bild.runter()
        case .daneben: bild.abtrennen()
        case .zurück: bild.zurücklegen()
        case .tipp: tipp = true
        case .vormachen: vorgezeigt = true
        case .vorlesen: vorlesen = true
        case .bestätigen(let zahl, let eingabe):
            if let zahl {
                guard (0...99).contains(zahl), eingabe != .ohneZahl else { return false }
            } else {
                guard eingabe == .ohneZahl, bild.kreise + bild.ecken > 0 else { return false }
            }
            abgabe = Eintrag(aufgabe: aufgabe, kanton: kanton, zeit: zeit, zahl: zahl, eingabe: eingabe,
                              bild: bild, tipp: tipp, vorgezeigt: vorgezeigt, vorlesen: vorlesen,
                              hilfeZuvor: hilfeZuvor, bereitgestellt: bereitgestellt,
                              nachTipp: nachTipp, nachBeispiel: nachBeispiel)
        }
        if bild != alt.bild {
            let verschoben = bild.verschoben != 0 || bild.daneben != 0
            nachTipp = verschoben ? tipp : nil
            nachBeispiel = verschoben ? vorgezeigt : nil
        }
        return self != alt
    }
}

/// Die freie Wahl bleibt bei jedem Vorschlag erhalten. Ein Tag ist ein
/// Abstand laut Geräteuhr. Eine Sitzung oder ein Lernerfolg folgt daraus nicht.
public struct Legevorschlag: Equatable, Sendable {
    public let aufgabe: Legeweg.Aufgabe
    public let grund: String
    public let nachPause: Bool

    public init?(heft: Lernreise, jetzt: Int64 = Int64(Date().timeIntervalSince1970), uhrUnsicher: Bool = false) {
        guard heft.stufe == 1 else { return nil }
        let alle = heft.legeeinträge.filter { $0.kanton == heft.kanton }
        var ziel = Legeweg.Aufgabe.start
        var text = "Zeige deine Idee mit einer Zahl, mit Plättchen oder mit beidem."
        var pause = false
        if let start = alle.last(where: { $0.aufgabe == .start }), let letzte = alle.last {
            var vorher: Int64 = 0
            let startIndex = heft.legeeinträge.lastIndex { $0.kanton == heft.kanton && $0.aufgabe == .start }
            var anker = false
            var index = 0
            for s in heft.schritte {
                if s.zeit == 0 || s.zeit < vorher { anker = false }
                if case .legewegV1(.bestätigen) = s.aktion {
                    if index == startIndex && s.zeit == start.zeit && s.zeit > 0 { anker = true }
                    index += 1
                }
                vorher = s.zeit
            }
            let zeitKlar = anker && !uhrUnsicher && (1...253_402_300_799).contains(jetzt) && jetzt >= vorher
            let erneut = zeitKlar && jetzt - start.zeit >= 86_400
            let einstieg = start.vergleich
            if letzte.vergleich.bild == .mengenPrüfen || letzte.vergleich.zahlPasst == false {
                ziel = letzte.aufgabe == .kleiner ? .start : .kleiner
                text = "Vergleiche zuerst die beiden Mengen mit der Frage. Versuche dazu eine andere Rechnung."
            } else if einstieg.bild == .mengenPrüfen || einstieg.zahlPasst == false ||
                        (einstieg.zahlPasst == nil && einstieg.bild != .zehn(5) && einstieg.bild != .doppelt(7, 1)) {
                ziel = .start
                text = "Zu dieser Rechnung ist noch eine Frage offen. Zeige die Mengen oder gib deine Zahl ein."
            } else if erneut && letzte.aufgabe != .zug {
                ziel = .zug
                pause = true
                text = "Seit der Aufgabe mit 8 und 7 ist laut Geräteuhr mindestens ein Tag vergangen. Probiere eine Geschichte."
            } else if letzte.aufgabe == .start {
                ziel = .wechsel
                text = start.vorgezeigt || start.tipp ? "Du hast eine Hilfe geöffnet. Hier kommt eine neue Rechnung mit leerem Blatt." :
                    "Probiere eine andere Rechnung. Du darfst deinen Weg wechseln."
            } else if letzte.aufgabe == .wechsel {
                ziel = .anschluss
                text = "Was ändert sich, wenn andere Zahlen dastehen? Wähle selbst, wie du zählst."
            } else {
                ziel = .start
                text = "Hier kannst du nochmals zeigen, wie du 8 und 7 zusammenzählst."
            }
            if !zeitKlar { text += " Der Zeitabstand ist unklar." }
        }
        aufgabe = ziel
        grund = text
        nachPause = pause
    }
}
