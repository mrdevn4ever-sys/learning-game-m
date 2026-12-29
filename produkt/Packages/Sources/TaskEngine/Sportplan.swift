import Foundation

/// 6 Klassen, je zwei Situationen. Nur die gelegten Positionen werden
/// verglichen. Die freiwillige Beschreibung einer Ausführung bleibt separat.
public struct Sportplan: Sendable {
    public static let angebote: [Praxisangebot] = [
        .init(fach: .sport, klasse: 1, code: "BS.3.C.1.2a", titel: "Wolke und Wiese",
              ziel: "Eine Folge aus gegensätzlichen Höhen planen.",
              grenze: "Das Kind ordnet Hoch und Tief. Die tatsächliche Bewegung bleibt unbekannt."),
        .init(fach: .sport, klasse: 2, code: "BS.4.A.1.b", titel: "Wer hat die Fahne?",
              ziel: "Bei einem vereinbarten Zeichen die Spielrolle wechseln und sonst beibehalten.",
              grenze: "Die Wahl zeigt die Anwendung der Spielregel im Plan. Das Mitspielen in der Gruppe wird nicht beobachtet."),
        .init(fach: .sport, klasse: 3, code: "BS.1.A.1.3d", titel: "Quer über den Pausenplatz",
              ziel: "Auf einem Schulplan einen Posten trotz einer Sperrung erreichen.",
              grenze: "Geprüft wird nur die Route auf dem Modellplan. Orientierung beim Laufen bleibt offen."),
        .init(fach: .sport, klasse: 4, code: "BS.3.B.1.1e", titel: "Tanz im Spiegel",
              ziel: "In einem Bewegungsplan zuerst die Seite und dann die Höhe verändern.",
              grenze: "Die Folge zeigt die geplante Variation. Bewegungsqualität und Ausdruck bleiben offen."),
        .init(fach: .sport, klasse: 5, code: "BS.1.A.1.3e", titel: "Posten im Quartier",
              ziel: "Auf dem Ortsplan zwei Posten in der richtigen Reihenfolge verbinden.",
              grenze: "Die Karte ist erfunden. Der geplante Weg belegt keine Orientierung beim Laufen im Freien."),
        .init(fach: .sport, klasse: 6, code: "BS.4.B.1.4c", titel: "Ein Pass durch vier Zonen",
              ziel: "Mit einer einzigen Änderung ein freies Ziel und einen offenen Passweg herstellen.",
              grenze: "Das Modell prüft Ziel, Deckung und Blickrichtung auf einer Linie. Ein gelungener Pass auf dem Spielfeld bleibt offen.")
    ]

    public enum Notiz: String, Sendable, CaseIterable {
        case ausprobiert = "Ausprobiert"
        case vorgestellt = "Vorgestellt"
    }

    public struct Vergleich: Equatable, Sendable {
        public let plan: [Int]
        public let hilfen: Int
        public let nachVergleich: Bool
        public let stelle: Int?
        public let text: String
        public var passt: Bool { stelle == nil }
    }

    public struct Karte: Sendable {
        public let namen: [String]
        public let start, ziel, sperre: Int
        public let posten: [Int]

        public func merkmal(_ i: Int) -> String {
            guard namen.indices.contains(i) else { return "" }
            if i == start { return "Start" }
            if i == ziel { return "Ziel" }
            if i == sperre { return "Gesperrt" }
            if let nr = posten.firstIndex(of: i) { return "Posten \(nr + 1)" }
            return ""
        }

        var text: String {
            let reihe = ([start] + posten + [ziel]).map { namen[$0] }.joined(separator: ", dann ")
            return "Vom Start bis zum Ziel gilt \(reihe). Gesperrt ist das Feld «\(namen[sperre])»."
        }

        func prüfen(_ plan: [Int]) -> (Int, String)? {
            var vorher = start
            var besucht = Set([start])
            var erreicht = 0
            for (index, feld) in plan.enumerated() {
                if !namen.indices.contains(feld) { return (index, "Dieses Feld gibt es nicht.") }
                let name = namen[feld]
                if feld == sperre { return (index, "Das Feld «\(name)» ist gesperrt. Wo kommst du daran vorbei?") }
                if besucht.contains(feld) { return (index, "Am Feld «\(name)» warst du schon.") }
                if abs(vorher / 3 - feld / 3) + abs(vorher % 3 - feld % 3) != 1 {
                    return (index, "«\(namen[vorher])» und «\(name)» teilen keine Seite. Gehe nur ein Feld weiter.")
                }
                if feld == ziel && index + 1 < plan.count { return (index, "Du erreichst das Ziel zu früh. Dort endet der Weg.") }
                if posten.contains(feld) {
                    guard erreicht < posten.count && posten[erreicht] == feld else {
                        return (index, "Besuche die Posten der Reihe nach. Welches Feld fehlt vor «\(name)»?")
                    }
                    erreicht += 1
                }
                besucht.insert(feld)
                vorher = feld
            }
            if erreicht != posten.count { return (plan.count - 1, "Auf der Strecke fehlt «\(namen[posten[erreicht]])».") }
            if vorher != ziel { return (plan.count - 1, "Dein Weg endet bei «\(namen[vorher])». Suche den Weg bis «\(namen[ziel])».") }
            return nil
        }
    }

    public struct Spielfeld: Equatable, Sendable {
        public let ball, ziel, deckung: Int
        /// Die Blickrichtung ist immer von links nach rechts. Das Spielfeld
        /// ist hier eine Reihe. Jeder Ort zwischen Ball und Ziel zählt mit.
        public var frei: Bool {
            ball != ziel && !(min(ball, ziel)...max(ball, ziel)).contains(deckung)
        }
        public var drehen: Bool { ziel < ball }
        public var beschreibung: String {
            "Ball in Zone \(ball + 1), Ziel in Zone \(ziel + 1), Deckung in Zone \(deckung + 1)."
        }
    }

    public let angebot: Praxisangebot
    public var klasse: Int { angebot.klasse }
    public private(set) var zweite = false
    public private(set) var plan = [Int]()
    public private(set) var hilfen = 0
    public private(set) var erster: Vergleich?
    public private(set) var aktuell: Vergleich?
    public private(set) var notiz: Notiz?
    public private(set) var vorherigerPlan: Vergleich?
    public private(set) var ersteNotiz: Notiz?
    public private(set) var fertig = false
    public var gelungen: Bool { aktuell?.passt == true }
    public var ausführungBeobachtet: Bool { false }

    public init?(klasse: Int) {
        guard let angebot = Self.angebote.first(where: { $0.klasse == klasse }) else { return nil }
        self.angebot = angebot
    }

    public var länge: Int { klasse == 5 ? 6 : klasse == 6 ? 3 : 4 }

    public var karte: Karte? {
        if klasse == 3 {
            return Karte(namen: ["Tor", "Bank", "Halle", "Kiosk", "Baum", "Wiese", "Schule", "Uhr", "Mauer"],
                         start: 6, ziel: 2, sperre: zweite ? 7 : 3, posten: zweite ? [1] : [4])
        }
        if klasse == 5 {
            return Karte(namen: ["Platz", "Bibliothek", "Park", "Markt", "Brunnen", "Café", "Post", "Brücke", "Bahnhof"],
                         start: 8, ziel: 0, sperre: zweite ? 7 : 5, posten: zweite ? [2, 4] : [6, 4])
        }
        return nil
    }

    public var startfeld: Spielfeld? {
        guard klasse == 6 else { return nil }
        return zweite ? Spielfeld(ball: 2, ziel: 3, deckung: 3) : Spielfeld(ball: 1, ziel: 3, deckung: 2)
    }

    public var spielfeld: Spielfeld? {
        guard let startfeld else { return nil }
        return Spielfeld(ball: startfeld.ball, ziel: plan.first ?? startfeld.ziel,
                         deckung: plan.count >= 2 ? plan[1] : startfeld.deckung)
    }

    public var signale: [String] {
        if klasse == 2 { return zweite ? ["Kreis", "Stern", "Kreis", "Kreis"] : ["Stern", "Kreis", "Kreis", "Stern"] }
        if klasse == 4 { return zweite ? ["Links hoch", "Rechts hoch", "Links tief", "Rechts tief"] :
                                        ["Rechts tief", "Rechts hoch", "Links hoch", "Links tief"] }
        return []
    }

    public var auftrag: String {
        if let karte {
            return karte.text + " Tippe nach dem Start \(länge) Felder an. Gehe immer ein Feld nach oben, unten, links oder rechts. Besuche jedes Feld höchstens einmal."
        }
        if let startfeld {
            return startfeld.beschreibung + " Blick nach rechts. Verschiebe genau eine Figur, Ziel oder Deckung. Bestätige auch die unveränderte Zone. Der Ball bleibt liegen. Ziel und Deckung brauchen je eine andere Zone als der Ball. Am Ziel und unterwegs darf keine Deckung stehen. Entscheide, ob du dich vor dem Pass drehen musst."
        }
        switch klasse {
        case 1: return zweite
            ? "Vier Bilder. Zeige zweimal dieselbe Höhe. Dann zeige zweimal das Gegenteil."
            : "Vier Bilder. Wechsle jedes Mal zwischen hoch und tief. Du darfst selbst anfangen."
        case 2: return (zweite
            ? "Zuerst hat der Hase die Fahne. Nur beim Kreis wird gewechselt."
            : "Zuerst hat der Fuchs die Fahne. Nur beim Stern wird gewechselt.")
            + " Wer hat die Fahne nach jedem Zeichen? " + signale.joined(separator: ", ") + "."
        case 4: return (zweite
            ? "Tausche bei jedem Schritt nur hoch und tief. Behalte die Seite bei."
            : "Tausche bei jedem Schritt nur links und rechts. Behalte die Höhe bei.")
            + " Die Vorlage lautet " + signale.joined(separator: ", ") + "."
        default: return ""
        }
    }

    public var nächsteFrage: String {
        if gelungen { return "Du hast deinen Plan verglichen." }
        if aktuell != nil { return "Schau dir den Vergleich an und ändere deinen Plan." }
        if plan.count == länge { return "Jetzt kannst du den Plan prüfen." }
        if klasse == 6 { return ["Wo steht das Ziel jetzt?", "Wo steht die Deckung jetzt?", "Wie spielst du ab?"][plan.count] }
        if !signale.isEmpty { return "Bild \(plan.count + 1) · " + signale[plan.count] }
        return "Schritt \(plan.count + 1) von \(länge)"
    }

    public func optionen(_ schritt: Int) -> [String] {
        if let karte { return karte.namen }
        switch klasse {
        case 1: return ["Hoch", "Tief"]
        case 2: return ["Fuchs", "Hase"]
        case 4: return ["Links hoch", "Links tief", "Rechts hoch", "Rechts tief"]
        case 6: return schritt == 2 ? ["Direkt nach rechts", "Erst drehen, dann nach links"] :
            ["Zone 1", "Zone 2", "Zone 3", "Zone 4"]
        default: return []
        }
    }

    public func lesbar(_ werte: [Int]) -> String {
        werte.enumerated().compactMap { i, wert -> String? in
            let liste = optionen(i)
            guard liste.indices.contains(wert) else { return nil }
            let rolle = klasse == 6 ? (i == 0 ? "Ziel " : i == 1 ? "Deckung " : "") : ""
            return rolle + liste[wert]
        }.joined(separator: " · ")
    }

    public var tipp: String {
        switch klasse {
        case 1: zweite ? "Denke an zwei Paare." : "Was ist das Gegenteil vom letzten Bild?"
        case 2: "Zeige auf das Tier mit der Fahne. Dein Finger bleibt beim gleichen Tier, bis das Wechselzeichen kommt."
        case 3, 5: "Wo liegen Start und Posten? Suche einen Weg um die Sperre."
        case 4: zweite ? "Schau auf das zweite Wort in jedem Bild." : "Das erste Wort nennt die Seite."
        default: "Steht der Ball allein in seiner Zone? Fahre mit dem Finger vom Ball zum Ziel. Liegt die Deckung dazwischen oder am Ziel?"
        }
    }

    public var teilschritt: String {
        switch klasse {
        case 1: zweite ? "Nach hoch kommt hier noch einmal hoch. Du kannst auch tief beginnen." : "Auf hoch folgt tief. Auf tief folgt hoch."
        case 2: "Beim ersten Zeichen wechselt die Fahne. Vergleiche das zweite Zeichen mit dem ersten."
        case 3: zweite ? "Gehe zuerst zum Kiosk. Plane von der Bank aus rückwärts." : "Von der Schule aus ist nur die Uhr frei."
        case 4: zweite ? "Aus links hoch wird links tief." : "Aus rechts tief wird links tief."
        case 5: zweite ? "An der Brücke kommst du nicht durch. Suche zuerst den Weg zum Park." : "Vom Bahnhof über die Brücke kommst du zur Post."
        default: "Eine Möglichkeit ist, die Deckung stehen zu lassen und nur das Ziel auf die andere Seite des Balls zu stellen."
        }
    }

    public var beispiel: String {
        let werte: [Int] = switch klasse {
        case 1: zweite ? [1, 1, 0, 0] : [0, 1, 0, 1]
        case 2: zweite ? [0, 0, 1, 0] : [1, 1, 1, 0]
        case 3: zweite ? [3, 0, 1, 2] : [7, 4, 5, 2]
        case 4: zweite ? [1, 3, 0, 2] : [1, 0, 2, 3]
        case 5: zweite ? [5, 2, 1, 4, 3, 0] : [7, 6, 3, 4, 1, 0]
        default: zweite ? [3, 1, 0] : [0, 2, 1]
        }
        return lesbar(werte)
    }

    public mutating func wählen(_ wert: Int) {
        guard !fertig, !gelungen, plan.count < länge, optionen(plan.count).indices.contains(wert) else { return }
        plan.append(wert)
        aktuell = nil
    }

    public mutating func zurück() {
        guard !fertig, !gelungen, !plan.isEmpty else { return }
        plan.removeLast()
        aktuell = nil
    }

    public mutating func leeren() {
        guard !fertig, !gelungen else { return }
        plan.removeAll()
        aktuell = nil
    }

    public mutating func helfen() {
        guard !fertig, !gelungen else { return }
        hilfen = min(3, hilfen + 1)
    }

    public mutating func prüfen() {
        guard !fertig, plan.count == länge, aktuell == nil else { return }
        let (stelle, text) = beurteilen()
        let ergebnis = Vergleich(plan: plan, hilfen: hilfen, nachVergleich: erster != nil, stelle: stelle, text: text)
        if erster == nil { erster = ergebnis }
        aktuell = ergebnis
    }

    /// Die erste beanstandete Stelle kann schon durch eine frühere
    /// Entscheidung unvermeidbar geworden sein. Bewahre dann nur einen
    /// Anfang, den man nach den Spielregeln tatsächlich ergänzen kann.
    /// Zeigt die tatsächliche Rücknahme schon vor der Entscheidung.
    public var weiterplanen: String? {
        guard let stelle = aktuell?.stelle, !fertig else { return nil }
        var neu = self
        neu.verbessern()
        let n = neu.plan.count
        let ab = n == 0 ? "Du beginnst wieder bei Schritt 1."
            : (n == 1 ? "Schritt 1 bleibt stehen." : "Die ersten \(n) Schritte bleiben stehen.")
                + " Du machst bei Schritt \(n + 1) weiter."
        return (n < stelle ? "Mit der Wahl bei Schritt \(n + 1) ist keine passende Fortsetzung mehr möglich. " : "") + ab
    }

    public mutating func verbessern() {
        guard !fertig, let fehler = aktuell?.stelle else { return }
        plan = Array(plan.prefix(fehler))
        aktuell = nil
        if karte != nil || startfeld != nil {
            while !plan.isEmpty && !ergänzbar() { plan.removeLast() }
        }
    }

    private func ergänzbar() -> Bool {
        if plan.count == länge { return beurteilen().0 == nil }
        for wert in optionen(plan.count).indices {
            if let karte {
                let von = plan.last ?? karte.start
                guard wert != karte.sperre, wert != karte.start, !plan.contains(wert),
                      abs(von / 3 - wert / 3) + abs(von % 3 - wert % 3) == 1 else { continue }
            }
            var weiter = self
            weiter.plan.append(wert)
            if weiter.ergänzbar() { return true }
        }
        return false
    }

    public mutating func notieren(_ wahl: Notiz?) {
        if gelungen && !fertig { notiz = wahl }
    }

    public mutating func weiter() {
        guard gelungen, !fertig else { return }
        if zweite { fertig = true; return }
        vorherigerPlan = aktuell
        ersteNotiz = notiz
        zweite = true
        plan = []
        hilfen = 0
        erster = nil
        aktuell = nil
        notiz = nil
    }

    private func beurteilen() -> (Int?, String) {
        if let karte {
            if let fehler = karte.prüfen(plan) { return fehler }
            return (nil, "Dein Weg führt über alle Posten zum Ziel. Alle Schritte verbinden offene Nachbarfelder.")
        }
        if let start = startfeld, let ende = spielfeld {
            if ende.ziel == start.ball { return (0, "Das Ziel steht beim Ball. Lege das Ziel in eine andere Zone.") }
            if ende.deckung == start.ball { return (1, "Der Ball selbst darf in diesem Spiel nicht gedeckt sein.") }
            if (ende.ziel != start.ziel) == (ende.deckung != start.deckung) {
                return (1, "Vergleiche die beiden Figuren mit dem Start. Genau eine davon soll den Platz wechseln.")
            }
            if !ende.frei {
                return (1, ende.ziel == ende.deckung ? "Die Deckung steht am Ziel." : "Die Deckung steht zwischen Ball und Ziel.")
            }
            if ende.drehen != (plan[2] == 1) {
                return (2, "Die Strecke ist frei. Du blickst nach rechts. Auf welcher Seite liegt das Ziel?")
            }
            let blick = ende.drehen ? "Links vom Ball braucht es zuerst eine Drehung." : "Rechts vom Ball passt der direkte Pass."
            return (nil, "Eine Figur hat den Platz gewechselt. Ziel und Weg sind frei. " + blick)
        }
        switch klasse {
        case 1:
            for i in 1..<plan.count {
                let anders = !zweite || i == 2
                if (plan[i] != plan[i - 1]) != anders {
                    return (i, anders ? "Hier fehlt der Wechsel zwischen hoch und tief." : "Hier sollen beide Bilder gleich hoch sein.")
                }
            }
            return (nil, zweite ? "Du hast zwei Paare mit gegensätzlichen Höhen gelegt." : "Du hast die Höhe nach jedem Bild gewechselt.")
        case 2:
            let wechseln = zweite ? "Kreis" : "Stern"
            var tier = zweite ? 1 : 0
            for i in plan.indices {
                if signale[i] == wechseln { tier = 1 - tier }
                if plan[i] != tier {
                    return (i, signale[i] == wechseln ? "Bei diesem Zeichen wechselt die Fahne zum anderen Tier." : "Hier bleibt die Fahne beim gleichen Tier.")
                }
            }
            return (nil, "Bei jedem Wechselzeichen geht die Fahne weiter. Sonst bleibt sie, wo sie ist.")
        default:
            let namen = optionen(0)
            for i in plan.indices {
                guard let vorlage = namen.firstIndex(of: signale[i]) else { return (i, "Die Vorlage fehlt.") }
                let linksGleich = vorlage / 2 == plan[i] / 2
                let höheGleich = vorlage % 2 == plan[i] % 2
                if linksGleich != zweite { return (i, zweite ? "Behalte die Seite bei." : "Tausche links und rechts.") }
                if höheGleich == zweite { return (i, zweite ? "Wechsle die Höhe." : "Behalte die Höhe bei.") }
            }
            return (nil, zweite ? "Die Seite bleibt. Jeder Schritt wechselt die Höhe gegenüber der Vorlage." : "Die Höhe bleibt. Jede Seite ist gespiegelt.")
        }
    }
}
