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

    /// Die beiden Anfangshilfen zeigen nur die Ausgangslage. Die dritte
    /// Hilfe zeigt die zweite vollständige Rechnung neben dem Zehnerweg.
    public enum Hilfe: String, Sendable, Codable, CaseIterable {
        case zehn, gleich, paarbeispiel

        public var titel: String {
            switch self {
            case .zehn: "Nur den Anfang zur Zehn zeigen"
            case .gleich: "Nur den Anfang für zwei gleiche Gruppen zeigen"
            case .paarbeispiel: "Mit zwei gleichen Gruppen vormachen"
            }
        }

        public func text(_ aufgabe: Aufgabe) -> String {
            let (a, b) = aufgabe.runde.mengen
            let rest = a - b
            let schub = rest / 2
            let gleich = (a + b) / 2
            switch self {
            case .zehn:
                let n = 10 - a
                let was = n == 1 ? "das umrandete Viereck" : "die \(n) umrandeten Vierecke"
                return "Ich sehe oben \(a) Kreise. Für die Zehn fehlen \(n). Schiebe \(was) von unten nach oben. Wie viele bleiben unten?"
            case .gleich:
                if rest.isMultiple(of: 2) {
                    return "Oben sind \(a) Kreise, unten \(b) Vierecke. Schiebe einen Kreis nach unten. Vergleiche die Gruppen. Sind sie gleich gross?"
                }
                let was = rest == 1 ? "den umrandeten Kreis" : "die \(rest) umrandeten Kreise"
                return "Oben sind \(a) Kreise, unten \(b) Vierecke. Lege \(was) daneben. Vergleiche die beiden Gruppen."
            case .paarbeispiel:
                if rest.isMultiple(of: 2) {
                    let zug = schub == 1 ? "einen Kreis" : "\(schub) Kreise"
                    return "Ich schiebe \(zug) von oben nach unten. Jetzt sind beide Gruppen gleich gross. \(gleich) + \(gleich) = \(a + b)."
                }
                let was = rest == 1 ? "einen Kreis" : "\(rest) Kreise"
                let dazu = rest == 1 ? "Dazu kommt noch ein Kreis." : "Dazu kommen noch \(rest) Kreise."
                return "Ich lege von den \(a) Kreisen \(was) daneben. Zweimal \(b) sind \(2 * b). \(dazu) \(b) + \(b) + \(rest) = \(a + b)."
            }
        }

        /// Eine separate Kopie. Nur sichtbare Umrandungen werden angesagt.
        public func vorlage(_ aufgabe: Aufgabe) -> Legeprobe {
            var p = Legeprobe(aufgabe.runde)
            let (a, b) = aufgabe.runde.mengen
            p.lege(kreise: a, ecken: b)
            if self == .paarbeispiel {
                if (a - b).isMultiple(of: 2) {
                    for _ in 0..<((a - b) / 2) { p.runter() }
                } else {
                    for _ in 0..<(a - b) { p.abtrennen() }
                }
            }
            return p
        }

        public func umrandet(_ aufgabe: Aufgabe) -> (oben: Int, unten: Int) {
            let (a, b) = aufgabe.runde.mengen
            switch self {
            case .zehn: return (0, 10 - a)
            case .gleich: return ((a - b).isMultiple(of: 2) ? (a - b) / 2 : a - b, 0)
            case .paarbeispiel: return (0, 0)
            }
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
        case hilfe(Hilfe), rückgängig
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
        public let hilfen: [Hilfe]
        public let vorDemZug: [Hilfe]?
        public let rücknahmen: Int

        public var mitHilfe: Bool { tipp || vorgezeigt || bereitgestellt || !hilfen.isEmpty }

        /// Auch eine andere sichtbare Umordnung ist ein eigener Anlass
        /// zum Weiterfragen. Ein blosses Ausgangsbild genügt hier noch nicht.
        public var anschlussMöglich: Bool {
            guard vergleich.bild != .mengenPrüfen else { return false }
            if let richtig = vergleich.zahlPasst { return richtig }
            return vergleich.bild != .gelegt && vergleich.bild != .frei
        }

        public var vergleich: Legeprobe.Vergleich { bild.prüfen(zahl.map { String($0) } ?? "") }

        public var rückfrage: String {
            if vergleich.bild == .mengenPrüfen {
                let (a, b) = aufgabe.runde.mengen
                let frage: String
                if bild.kreise != a && bild.ecken == b {
                    frage = "Zähle die Kreise. Wie kommst du von \(bild.kreise) auf \(a)?"
                } else if bild.kreise == a && bild.ecken != b {
                    frage = "Zähle die Vierecke. Wie kommst du von \(bild.ecken) auf \(b)?"
                } else {
                    frage = "Zeige zuerst \(a) Kreise und dann \(b) Vierecke."
                }
                if let zahl, zahl == bild.kreise + bild.ecken, vergleich.zahlPasst == false {
                    return "Die \(zahl) passt zu deinem Bild. " + frage
                }
                return frage
            }
            if vergleich.zahlPasst == false {
                if bild.daneben > 0, zahl == bild.oben + bild.unten {
                    return "Oben und unten zusammen sind es \(bild.oben + bild.unten). Wie viele liegen noch daneben? Zähle sie dazu."
                }
                switch vergleich.bild {
                case .frei: return "Zeige die beiden Mengen noch einmal. Vergleiche sie dann mit deiner Zahl."
                case .zehn(let rest): return "Zähle bei zehn weiter. Wie viel kommt mit \(rest) noch dazu?"
                case .doppelt(let menge, 0): return "Zähle zuerst \(menge) und dann noch einmal \(menge). Welche Zahl erreichst du?"
                case .anders where bild.daneben > 0:
                    return "Zähle oben, unten und daneben. Zeige auf jedes Plättchen genau einmal."
                case .doppelt(_, _): return "Hast du auch die Plättchen daneben gezählt?"
                default: return "Zähle weiter, wenn du von der ersten zur zweiten Gruppe kommst."
                }
            }
            switch vergleich.bild {
            case .frei: return "Magst du auch zeigen, wie du darauf gekommen bist?"
            case .doppelt(let menge, 0): return "Wie hast du zwei Gruppen mit je \(menge) Plättchen gemacht?"
            case .anders where bild.daneben > 0:
                return "Wie hast du oben, unten und daneben gezählt? Was bleibt beim Verschieben gleich?"
            case .anders: return "Du hast jetzt \(bild.oben) oben und \(bild.unten) unten. Wie kannst du damit weiterzählen?"
            case .doppelt(_, 1): return "Woher kommt der einzelne Kreis neben den beiden Gruppen?"
            case .doppelt(_, _): return "Woher kommen die Plättchen neben deinen beiden Gruppen?"
            case .zehn(let rest): return "Wie hast du die Zehn gefüllt? Erkläre, warum \(rest) übrig bleiben."
            default: return "Erzähle, wie du die Kreise und die Vierecke zusammengezählt hast."
            }
        }

        /// Ein Satz zur Zahl und eine einzelne Frage. Die ausführliche
        /// Einordnung für das Reisebuch steht getrennt darunter.
        public var kindtext: String {
            if aufgabe == .zug && vergleich.zahlPasst == true {
                return "Deine Zahl stimmt. 13 Plätze reichen genau."
            }
            if vergleich.bild == .frei {
                return vergleich.zahlPasst == true
                    ? "Deine Zahl stimmt. Magst du deinen Weg mit Plättchen zeigen?"
                    : "Prüfe deine Zahl noch einmal."
            }
            let zahltext: String
            switch vergleich.zahlPasst {
            case true: zahltext = "Deine Zahl stimmt. "
            case false: zahltext = "Prüfe deine Zahl noch einmal. "
            case nil: zahltext = ""
            }
            if bild.daneben > 0, vergleich.zahlPasst == false, zahl == bild.oben + bild.unten {
                return "Schau noch einmal auf dein Bild."
            }
            switch vergleich.bild {
            case .mengenPrüfen:
                return vergleich.zahlPasst == true
                    ? "Deine Zahl stimmt. Vergleiche noch dein Bild mit dem Auftrag."
                    : "Vergleiche dein Bild mit dem Auftrag."
            case .gelegt: return zahltext + "Beide Mengen passen."
            case .zehn(let rest): return zahltext + "Eine Gruppe hat zehn, die andere \(rest)."
            case .doppelt(let gruppe, let rest) where rest > 0:
                return zahltext + "Zweimal \(gruppe) und noch \(rest)."
            case .anders: return zahltext + "Dein Bild hat noch alle Plättchen."
            default: return vergleich.text
            }
        }

        public var frageZumBild: String? {
            if vergleich.bild == .frei && vergleich.zahlPasst == true { return nil }
            return rückfrage
        }

        public var ansage: String {
            [kindtext, frageZumBild].compactMap { $0 }.joined(separator: " ")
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
            case .doppelt(let menge, 0): teile.append("Die beiden Gruppen sind gleich gross. \(menge) + \(menge).")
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
            for hilfe in hilfen {
                let name: String = switch hilfe {
                case .zehn: "Anfangshilfe zur Zehn"
                case .gleich: "Anfangshilfe zu gleich grossen Gruppen"
                case .paarbeispiel: "Beispiel mit gleich grossen Gruppen"
                }
                if let vorDemZug {
                    teile.append(name + (vorDemZug.contains(hilfe)
                        ? " vor der letzten noch sichtbaren Verschiebung angefordert."
                        : " nach der letzten noch sichtbaren Verschiebung angefordert."))
                } else {
                    teile.append(name + " angefordert.")
                }
            }
            if rücknahmen > 0 {
                teile.append(rücknahmen == 1 ? "Ein Materialschritt wurde zurückgenommen. Die Zeitangaben zu den Verschiebungen beziehen sich auf das zuletzt sichtbare Bild." : "In diesem Versuch wurden \(rücknahmen) Materialschritte zurückgenommen. Die Zeitangaben zu den Verschiebungen beziehen sich auf das zuletzt sichtbare Bild.")
            }
            if hilfeZuvor { teile.append("In diesem Profil war bei derselben Aufgabe schon früher eine Hilfe angefordert.") }
            if !tipp && !vorgezeigt && hilfen.isEmpty { teile.append("Für diese Abgabe wurde weder Tipp noch Beispiel angefordert.") }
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
    private var vorDemZug: [Hilfe]?
    public private(set) var hilfen: [Hilfe] = []

    private struct Stand: Equatable, Sendable {
        let bild: Legeprobe
        let nachTipp: Bool?
        let nachBeispiel: Bool?
        let vorDemZug: [Hilfe]?
    }

    private var vorher = [Stand]()
    private var rücknahmen = 0
    public var kannRückgängig: Bool { abgabe == nil && !vorher.isEmpty }
    let hilfeZuvor: Bool

    init(aufgabe: Aufgabe, hilfeZuvor: Bool) {
        self.aufgabe = aufgabe
        self.bild = Legeprobe(aufgabe.runde)
        self.hilfeZuvor = hilfeZuvor
    }

    mutating func ändern(_ aktion: Aktion, kanton: Reisekanton, zeit: Int64) -> Bool {
        guard abgabe == nil else { return false }
        let alt = Stand(bild: bild, nachTipp: nachTipp, nachBeispiel: nachBeispiel, vorDemZug: vorDemZug)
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
        case .rückgängig:
            guard let s = vorher.popLast() else { return false }
            bild = s.bild
            nachTipp = s.nachTipp
            nachBeispiel = s.nachBeispiel
            vorDemZug = s.vorDemZug
            rücknahmen += 1
            return true
        case .hilfe(let art):
            guard !hilfen.contains(art) else { return false }
            hilfen.append(art)
            return true
        case .tipp:
            guard !tipp else { return false }
            tipp = true
            return true
        case .vormachen:
            guard !vorgezeigt else { return false }
            vorgezeigt = true
            return true
        case .vorlesen:
            guard !vorlesen else { return false }
            vorlesen = true
            return true
        case .bestätigen(let zahl, let eingabe):
            if let zahl {
                guard (0...99).contains(zahl), eingabe != .ohneZahl else { return false }
            } else {
                guard eingabe == .ohneZahl, bild.kreise + bild.ecken > 0 else { return false }
            }
            abgabe = Eintrag(aufgabe: aufgabe, kanton: kanton, zeit: zeit, zahl: zahl, eingabe: eingabe,
                              bild: bild, tipp: tipp, vorgezeigt: vorgezeigt, vorlesen: vorlesen,
                              hilfeZuvor: hilfeZuvor, bereitgestellt: bereitgestellt,
                              nachTipp: nachTipp, nachBeispiel: nachBeispiel,
                              hilfen: hilfen, vorDemZug: vorDemZug, rücknahmen: rücknahmen)
            return true
        }
        if bild != alt.bild {
            vorher.append(alt)
            let verschoben = bild.verschoben != 0 || bild.daneben != 0
            nachTipp = verschoben ? tipp : nil
            nachBeispiel = verschoben ? vorgezeigt : nil
            vorDemZug = verschoben ? hilfen : nil
            return true
        }
        return false
    }
}

/// Der Wechsel überträgt weder ein Ergebnis noch Material, Hilfen oder
/// eine Zeit vom separaten Startblatt. Klasse und offene Aufgaben bleiben.
public enum Rechenstart: Equatable, Sendable {
    case legen, wechseln

    public var ziel: Legeweg.Aufgabe { self == .wechseln ? .wechsel : .start }

    public func öffnen(in heft: Lernreise) -> Lernreise.Aktion? {
        guard heft.stufe == 1, heft.runde == nil, heft.legeweg == nil else { return nil }
        return .legewegV1(.öffnen(ziel))
    }
}

/// Die freie Wahl bleibt bei jedem Vorschlag erhalten. Ein Tag ist ein
/// Abstand laut Geräteuhr. Eine Sitzung oder ein Lernerfolg folgt daraus nicht.
public struct Legevorschlag: Equatable, Sendable {
    public let aufgabe: Legeweg.Aufgabe
    public let grund: String
    public let nachPause: Bool
    /// Nur wenn der Zeitablauf allein die Geschichte anbieten wird.
    public private(set) var geschichteAb: Int64? = nil
    public let zeitUnklar: Bool
    /// Bindet eine Schaltfläche an die damals letzte Abgabe im Heft.
    public let bezug: Int

    public init?(heft: Lernreise, jetzt: Int64 = Int64(Date().timeIntervalSince1970), uhrUnsicher: Bool = false) {
        guard heft.stufe == 1 else { return nil }
        let alle = heft.legeeinträge
        let ort = heft.kanton
        var ziel = Legeweg.Aufgabe.start
        var text = "Zeige deine Idee mit einer Zahl, mit Plättchen oder mit beidem."
        var pause = false
        var unklar = false
        let letzterIndex = alle.lastIndex { $0.kanton == ort }
        bezug = letzterIndex.map { $0 + 1 } ?? 0
        // Ein Wechsel vom getrennten Startblatt übergibt ausschliesslich
        // die Aufgabenauswahl. Ohne Eintrag zu 8 + 7 kann nur ein echter,
        // bestätigter Versuch zu 9 + 6 eine Frist im Reiseheft beginnen.
        let ersteRechnung = alle.lastIndex { $0.kanton == ort && $0.aufgabe == .start }
        let zweiteRechnung = alle.lastIndex { $0.kanton == ort && $0.aufgabe == .wechsel }
        if let startIndex = ersteRechnung ?? zweiteRechnung, let letzterIndex {
            let start = alle[startIndex], letzte = alle[letzterIndex]
            // Ein Rücksprung beim Bestätigen entwertet auch genau diese
            // Abgabe. Erst ein neuer, lückenloser Versuch kann neu verankern.
            var vorher: Int64 = 0
            var anker = false, versuchKlar = false
            var index = 0
            for s in heft.schritte {
                let klar = s.zeit > 0 && s.zeit >= vorher
                if !klar { anker = false; versuchKlar = false }
                switch s.aktion {
                case .legewegV1(.öffnen), .legewegV1(.nochmals):
                    versuchKlar = klar
                case .legewegV1(.bestätigen):
                    if index == startIndex { anker = versuchKlar && s.zeit == start.zeit }
                    index += 1
                default: break
                }
                vorher = s.zeit
            }
            let tag: Int64 = 86_400
            let grenze: Int64 = 253_402_300_799
            let zeitKlar = anker && !uhrUnsicher && (1...grenze).contains(jetzt) && jetzt >= vorher
            // Eine vorgezogene Geschichte soll nicht kurz darauf noch
            // einmal erscheinen. Auch eine abweichende Ausgangsmenge
            // ohne Zahleingabe ist ein Versuch. Nur die passende, noch
            // nicht umgeordnete Vorlage lässt den bisherigen Termin offen.
            var ab = start.zeit + tag
            var erledigt = false
            var erneut = false
            for e in alle[(startIndex + 1)...] where e.kanton == ort && e.aufgabe == .zug {
                if e.zahl == nil && e.vergleich.bild == .gelegt { continue }
                if e.zeit >= ab && e.anschlussMöglich {
                    erledigt = true
                } else if !e.anschlussMöglich || !erledigt {
                    erledigt = false
                    erneut = true
                    ab = e.zeit + tag
                }
            }
            unklar = !zeitKlar || (!erledigt && ab > grenze)
            if !unklar && !erledigt && jetzt < ab && start.anschlussMöglich
                && (erneut || letzte.anschlussMöglich) {
                geschichteAb = ab
            }
            if !unklar && !erledigt && erneut && jetzt >= ab && start.anschlussMöglich {
                ziel = .zug
                pause = true
                text = "Seit deinem Versuch mit den Sitzplätzen ist laut Geräteuhr mindestens ein Tag vergangen. Möchtest du es noch einmal probieren?"
            } else if !letzte.anschlussMöglich {
                if letzte.vergleich.bild == .gelegt && letzte.zahl == nil {
                    ziel = letzte.aufgabe
                    text = "Beide Mengen sind da. Zähle sie zusammen oder ordne sie für deinen Weg um."
                } else {
                    ziel = letzte.aufgabe == .kleiner ? start.aufgabe : .kleiner
                    text = "Vergleiche zuerst die beiden Mengen mit der Frage. Versuche dazu eine andere Rechnung."
                }
            } else if !start.anschlussMöglich {
                ziel = start.aufgabe
                text = "Bei \(start.aufgabe.titel) ist noch eine Frage offen. Zeige die Mengen oder gib deine Zahl ein."
            } else if !unklar && !erledigt && jetzt >= ab {
                ziel = .zug
                pause = true
                let zahlen = start.aufgabe == .start ? "8 und 7" : "9 und 6"
                text = "Seit der Aufgabe mit \(zahlen) ist laut Geräteuhr mindestens ein Tag vergangen. Probiere eine Geschichte."
            } else if letzte.aufgabe == .start {
                ziel = .wechsel
                text = start.mitHilfe ? "Du hast eine Hilfe genutzt. Hier kommt eine neue Rechnung mit leerem Blatt." :
                    "Probiere eine andere Rechnung. Du darfst deinen Weg wechseln."
            } else if letzte.aufgabe == .wechsel {
                ziel = .anschluss
                text = "Was ändert sich, wenn andere Zahlen dastehen? Wähle selbst, wie du zählst."
            } else {
                ziel = .start
                text = "Hier kannst du nochmals zeigen, wie du 8 und 7 zusammenzählst."
            }
            if unklar { text += " Der Zeitabstand ist unklar." }
        }
        aufgabe = ziel
        grund = text
        nachPause = pause
        zeitUnklar = unklar
    }
}
