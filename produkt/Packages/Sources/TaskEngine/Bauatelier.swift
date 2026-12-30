import CoreDomain

/// Verglichen werden Pläne auf dem Bildschirm. Alle Prüfwerte sind erfundene
/// Beobachtungen für die jeweilige Aufgabe. Es werden keine Gerätewerte erfasst.
public struct Bauatelier: Sendable {
    public static let angebote: [Praxisangebot] = [
        .init(fach: .technik, klasse: 1, code: "TTG.1.B.1.2a", titel: "Ein Fuss für das Schild",
              ziel: "Zwei Füsse bei gleicher Last vergleichen und eine Verbesserung wählen.",
              grenze: "Vorgegebene Beobachtungen zu Faltungen. Die App prüft die Auswahl im Plan. Die Standfestigkeit eines gebauten Schildes bleibt offen."),
        .init(fach: .technik, klasse: 2, code: "TTG.1.A.1.a", titel: "Die Post steht Kopf",
              ziel: "Bei einer Papierhülle zeigen, wie Rand und Öffnung mit der Lage der Karte zusammenhängen.",
              grenze: "Der Entwurf zeigt gewählte Verschlüsse. Aus der gleichen Aussenansicht folgt kein Herstellungsverfahren. Eine eigene Erklärung bleibt beim Kind."),
        .init(fach: .technik, klasse: 3, code: "TTG.1.B.1.1b", titel: "Der zweite Webstreifen",
              ziel: "Eine fremde Webidee mit dem eigenen Plan vergleichen und einzelne Kreuzungen überarbeiten.",
              grenze: "Zu sehen sind Änderungen der digitalen Kreuzungen. Ob das Kind einen Unterschied selbst erklärt oder tatsächlich weben kann, bleibt offen."),
        .init(fach: .technik, klasse: 4, code: "TTG.1.A.1.b", titel: "Welches Rad dreht mit?",
              ziel: "Kontakt und Drehrichtung an benachbarten Zahnrädern in einem Plan untersuchen.",
              grenze: "Die Anordnung und die vorausgesagte Drehung sind sichtbar. Reibung, Zahnform und der Bau eines funktionierenden Getriebes bleiben offen."),
        .init(fach: .technik, klasse: 5, code: "TTG.2.A.1.b", titel: "Zwei Taschen auf einem Stoff",
              ziel: "Zuschnittideen gleicher Fläche nach Platz und Musterrichtung ordnen.",
              grenze: "Die App vergleicht zwei rechteckige Flächen und die gewählten Richtungen mit dem Raster. Sie beobachtet weder eine freie Skizze noch den Zuschnitt."),
        .init(fach: .technik, klasse: 6, code: "TTG.3.B.1.a", titel: "Reparieren oder ersetzen?",
              ziel: "Materialproben, Testdauer und Aufwand bei einer Entscheidung für die Schultasche abwägen.",
              grenze: "Erfundene Vergleichsdaten zu Zeit, Material und Testdauer. Der Plan belegt keine reale Reparatur, keine Lebensdauer und keine gesamte Umweltbilanz.")
    ]

    public struct Feld: Sendable {
        public let titel: String
        public let werte: [String]
        fileprivate init(_ titel: String, _ werte: [String]) { self.titel = titel; self.werte = werte }
    }
    public enum Notiz: String, Sendable, CaseIterable {
        case erklärt = "Ich habe meinen Plan erklärt."
        case gedacht = "Ich habe es mir vorgestellt."
        case probiert = "Ich habe es auch ausserhalb der App ausprobiert."
    }
    public struct Probe: Equatable, Sendable {
        public let plan: [Int]
        public let ausVorlage: Set<Int>
        public let hilfen: Int
        public let probeGesehen: Bool
        public let nachRückmeldung: Bool
        public let prüfstelle: Int?
        public var passt: Bool { prüfstelle == nil }
        public let text: String

        public var herkunft: String {
            let wahl: String
            switch ausVorlage.count {
            case 0: wahl = "Alle Felder wurden hier gewählt."
            case plan.count: wahl = "Alle Felder stammen aus dem geladenen Plan."
            default: wahl = "\(ausVorlage.count) von \(plan.count) Feldern stammen noch aus dem geladenen Plan."
            }
            let zusatz = nachRückmeldung ? " Dies war ein weiterer Vergleich." : ""
            let hilfe = hilfen == 3 ? " Der Beispielplan war offen." : (hilfen > 0 ? " Eine Hilfe war offen." : "")
            let probe = probeGesehen ? " Die Anleitung zum Ausprobieren war offen." : ""
            return wahl + hilfe + probe + zusatz
        }
    }

    public let angebot: Praxisangebot
    public var klasse: Int { angebot.klasse }
    public private(set) var zweite = false
    public private(set) var ersteProbe: Probe?
    public private(set) var aktuell: Probe?
    public private(set) var hilfen = 0
    public private(set) var probeOffen = false
    public private(set) var probeGesehen = false
    public private(set) var notiz: Notiz?
    public private(set) var fertig = false
    public var ausführung: Truth { .unknown }
    public var belastbarkeit: Truth { .unknown }
    public var werkzeuggebrauch: Truth { .unknown }

    private struct Entwurf: Sendable, Equatable {
        var wahl: [Int?]
        var vorlage: Set<Int> = []
        init(_ anzahl: Int) { wahl = Array(repeating: nil, count: anzahl) }
    }
    private var entwurf = Entwurf(0)
    private var verlauf: [Entwurf] = []

    public init?(klasse: Int) {
        guard let angebot = Self.angebote.first(where: { $0.klasse == klasse }) else { return nil }
        self.angebot = angebot
        self.entwurf = Entwurf(felder.count)
    }

    public var felder: [Feld] {
        switch klasse {
        case 1:
            let füsse = ["Kurz gefaltet", "Weit gefaltet"] + (zweite ? ["Mittelweit gefaltet"] : [])
            return [.init("Erster Fuss", füsse), .init("Zweiter Fuss", füsse),
                    .init("Mein Vorschlag für das Schild", ["Erster Fuss", "Zweiter Fuss"])]
        case 2:
            let rand = ["Offen", "Falten", "Kleben"]
            return [.init("Boden", rand), .init("Deckel", rand)]
        case 3:
            return (1...anzahlFäden).map { Feld("Kreuzung \($0)", ["Darüber", "Darunter"]) }
        case 4:
            let pfeile = ["Im Uhrzeigersinn", "Gegen den Uhrzeigersinn"]
            return [.init("Start am linken Rad", pfeile), .init("Abstand zum letzten Rad", ["Lücke", "Zähne greifen"]),
                    .init("Meine Vermutung für das letzte Rad", pfeile + ["Bleibt stehen"])]
        case 5:
            let band = ["Oben", "Mitte", "Unten"]
            let richtung = ["Spitze nach oben", "Spitze nach unten"]
            return [.init("Reihe der Tasche A", band), .init("Richtung auf A", richtung),
                    .init("Reihe der Tasche B", band), .init("Richtung auf B", richtung)]
        default:
            return [.init("Mein Ziel nach der Probe", ["So wenig neues Material wie möglich", "So wenig Arbeitszeit wie möglich"]),
                    .init("Mein Vorschlag", ["Mit Reststoff flicken", "Mit neuem Stoff flicken", "Tasche ersetzen"])]
        }
    }

    public var anzahlFäden: Int { zweite ? 6 : 4 }
    public var obererFaden: [Int] { (0..<anzahlFäden).map { ($0 + (zweite ? 1 : 0)) % 2 } }
    public var fremderFaden: [Int] {
        var reihe = obererFaden.map { 1 - $0 }
        for i in (zweite ? [1, 4] : [2]) { reihe[i] = 1 - reihe[i] }
        return reihe
    }
    public struct Materialtest: Sendable {
        public let minuten, neu, runden: Int
        public var text: String { "\(minuten) Minuten, \(neu) g neuer Stoff, \(runden) Testrunden" }
    }
    public var proben: [Materialtest] {
        [.init(minuten: 24, neu: 0, runden: 11), .init(minuten: 16, neu: 20, runden: 20),
         .init(minuten: 8, neu: 240, runden: 25)]
    }
    public var minimum: Int { zweite ? 18 : 10 }

    public var auftrag: String {
        switch klasse {
        case 1: zweite
            ? "Jetzt steht das Schild auf einem kleinen Brett. Vergleiche zwei verschiedene Füsse. Einer soll ganz aufs Brett passen und stehen bleiben. Wenn keiner passt, ändere eine Falte."
            : "Das Schild hat einen Stern. Vergleiche zwei verschiedene Füsse. Nimm den, der bei unserer Probe stehen bleibt."
        case 2: zweite
            ? "Die Karte soll auch kopfüber in der Hülle bleiben. Plane den Boden und den Deckel für beide Lagen."
            : "Die Hülle steht aufrecht. Die Karte soll drinbleiben. Oben soll eine neue Karte hineinpassen."
        case 3: "Plane die zweite Reihe mit \(anzahlFäden) Kreuzungen. Alle Fäden wechseln sich ab. Wo die erste Reihe darüber liegt, muss die zweite darunter liegen und umgekehrt. Vergleiche mit dem Entwurf der anderen Gruppe."
        case 4: "Lege \(zweite ? "drei" : "zwei") Zahnräder in eine Reihe. Das linke Rad soll das letzte Rad antreiben. Entscheide, wie der Antrieb startet. Sage voraus, wie sich das letzte Rad dreht."
        case 5: "Plane zwei gleich grosse Taschen. Jede braucht eine ganze Reihe vom Stoff. Auf beiden Taschen soll die Spitze \(zweite ? "nach unten" : "nach oben") zeigen."
        default: "Der Boden einer Schultasche ist gerissen. Wähle ein Ziel und einen Weg. Die Tasche muss in unserer erfundenen Probe mindestens \(minimum) Runden schaffen. Bei gleicher Last vergleichen wir die Zeit und den neuen Stoff."
        }
    }

    public var wissen: String {
        switch klasse {
        case 1: zweite
            ? "Noch einmal mit gleicher Last. Kurz gefaltet kippt das Schild. Mittelweit steht es auf dem Brett. Weit steht es, aber der Fuss ragt über den Rand."
            : "Unsere erfundene Probe mit gleich schweren Schildern. Weit gefaltet steht das Schild. Kurz gefaltet kippt es."
        case 2: "Beide Seiten der Hülle sind zu. Eine Falte oder ein Klebestreifen schliesst im Plan den ganzen Rand. Von vorn sehen beide gleich aus."
        case 3: "Ein Webband kreuzt die senkrechten Fäden. Darüber heisst, dass du das Band vorne siehst. Darunter verschwindet es hinter dem Faden."
        case 4: "Unsere Räder haben gleich grosse Zähne. Das mittlere Rad ist bei drei Rädern schon mit dem ersten verbunden. Es gibt keine zweite Kraftquelle."
        case 5: "Das Muster hat eine Richtung. Wenn du ein Teil drehst, dreht auch die Spitze. An jeder Reihe gibt es Platz für genau eine Tasche."
        default: "In jeder Runde wird die Tasche mit derselben Last gehoben. Mehr bestandene Runden zeigen nur, was in dieser Probe gelungen ist. Die Zeit beim Ersatz schliesst das Umpacken ein."
        }
    }

    public var frage: String {
        switch klasse {
        case 1: zweite
            ? "Warum reicht es auf dem kleinen Brett nicht, dass das Schild steht? Zeige, wo der Fuss endet."
            : "Was würdest du am kippenden Fuss verändern? Sage, was bei der Probe gleich blieb."
        case 2: "Erkläre, wie du die Hülle geschlossen hast. Kann jemand von vorne sehen, wie du das gemacht hast?"
        case 3: "An welchen Stellen weicht dein Plan vom fremden Streifen ab? Wie würdest du dort weiterweben?"
        case 4: "Zeige mit einem Finger, wie sich die Zähne an der Berührung vorbeibewegen. Was passiert bei einer Lücke?"
        case 5: "Was bleibt von deiner Stoffbahn übrig? Wo könntest du beide Taschen noch platzieren?"
        default: "Was ändert sich, wenn die Zeit statt des Stoffs zählt? Welche Folgen der Herstellung fehlen in den Testdaten?"
        }
    }

    /// Anregungen mit Papier oder einer Bewegung. Das Öffnen wird beim Vergleich genannt.
    /// Ob jemand den Versuch gemacht hat, bleibt in jedem Fall unbekannt.
    public var handprobe: String {
        switch klasse {
        case 1: zweite
            ? "Lege zwei Stifte als Brettränder auf den Tisch. Zeige mit einem Finger, wo jeder Fuss endet. Passt er ganz dazwischen? Prüfe dann in den Angaben, ob er steht."
            : "Falte bei zwei gleichen Blättern unten je einen Fuss. Mache einen schmal, den anderen breit. Stelle sie nebeneinander. Was bleibt beim Vergleichen gleich?"
        case 2: zweite
            ? "Falte ein Papier um eine kleine Karte. Halte nur die Seiten fest. Drehe die Hülle über dem Tisch um. Zeige, welcher Rand die Karte nun halten müsste."
            : "Falte ein Papier um eine kleine Karte. Halte die Hülle aufrecht. Schiebe die Karte von oben hinein. Zeige mit dem Finger, wo sie stoppt oder herausrutscht."
        case 3: zweite
            ? "Zeichne sechs senkrechte Linien auf Papier. Fahre langsam mit dem Finger quer darüber. Sage an jeder Kreuzung, ob das Band vorne oder hinten liegt. Wo weicht die andere Gruppe ab?"
            : "Lege vier Papierstreifen nebeneinander. Führe zwei weitere Streifen nacheinander quer hindurch. Vergleiche die beiden Reihen an jeder Kreuzung."
        case 4: zweite
            ? "Zeichne drei Kreise nebeneinander. Fahre den ersten mit dem Finger nach. Markiere an beiden Kontaktstellen die Bewegung mit je einem Pfeil. Wie läuft der Rand des letzten Kreises?"
            : "Zeichne zwei Kreise, die sich an einer Stelle berühren. Fahre mit einem Finger am linken Kreis entlang. Wechsle am Berührungspunkt ohne Richtungswechsel auf den anderen Kreis. Was ändert sich?"
        case 5: zweite
            ? "Drehe beide Papierstücke mit den Pfeilen um eine halbe Drehung. Lege sie erneut in drei Reihen. Kannst du die freie Reihe wechseln und die Richtung behalten?"
            : "Zeichne drei gleich breite Reihen. Nimm zwei gleich grosse Papierstücke, die je eine Reihe bedecken. Zeichne auf jedes einen Pfeil. Wo passen beide hin, ohne sich zu verdecken?"
        default: zweite
            ? "Notiere die drei Wege auf Papier. Decke alle Wege unter 18 Testrunden ab. Markiere nun die kleinste Zeit und die kleinste Stoffmenge getrennt. Ist es derselbe Weg?"
            : "Schreibe für jeden Weg eine Zeile mit Minuten, Gramm und Runden. Prüfe zuerst die geforderten 10 Runden. Decke dann die Spalte ab, die nicht zu deinem Ziel gehört."
        }
    }

    public mutating func probieren() {
        guard !fertig else { return }
        probeOffen.toggle()
        probeGesehen = true
    }

    public var hilfetexte: [String] {
        switch klasse {
        case 1: ["Schau auf die Füsse. Welcher reicht weiter nach aussen?",
                 zweite ? "Prüfe beides. Der Fuss braucht Halt und Platz." : "Nimm einmal kurz und einmal weit. Suche das Schild, das stehen bleibt."]
        case 2: zweite
            ? ["Wohin rutscht die Karte, wenn du die Hülle umdrehst?",
               "Prüfe beide Lagen. Welcher Rand ist jeweils unten und muss die Karte aufhalten?"]
            : ["Welcher Rand stoppt die Karte, wenn du sie von oben einsteckst?",
               "Stell die Hülle aufrecht hin. Wo hält die Karte an und wo muss eine weitere hineinpassen?"]
        case 3: ["Betrachte nur die erste Spalte.", "Sprich die obere Reihe langsam. Tausche bei jeder Kreuzung darüber und darunter."]
        case 4: ["Berühren sich die Zahnräder?", "Bei jedem Kontakt kehrt die Richtung um. Zeichne für jedes Rad einen kleinen Drehpfeil in die Luft."]
        case 5: ["Vergleiche erst die beiden Reihen.", "Lege Tasche A oben und B unten. Drehe beide Spitzen in die gewünschte Richtung."]
        default: ["Streiche zuerst alles, was zu wenige Runden schafft.", "Vergleiche bei den übrigen Wegen nur die Spalte, die zu deinem Ziel passt. Null Gramm bedeutet, dass du keinen neuen Stoff brauchst."]
        }
    }

    public var beispiel: [Int] {
        switch klasse {
        case 1: zweite ? [2, 1, 0] : [0, 1, 1]
        case 2: zweite ? [1, 2] : [1, 0]
        case 3: obererFaden.map { 1 - $0 }
        case 4: zweite ? [0, 1, 0] : [0, 1, 1]
        case 5: zweite ? [2, 1, 0, 1] : [0, 0, 2, 0]
        default: zweite ? [0, 1] : [0, 0]
        }
    }
    public var wahl: [Int?] { entwurf.wahl }
    public var zurückMöglich: Bool { !fertig && !verlauf.isEmpty }
    public var vollständig: Bool { !wahl.contains(nil) }

    public var stand: String {
        "\(wahl.compactMap { $0 }.count) von \(wahl.count) Feldern gewählt"
    }

    public var nächstesFeld: Int? {
        fertig ? nil : wahl.firstIndex(of: nil)
    }

    public func wahltext(_ i: Int) -> String? {
        guard wahl.indices.contains(i) else { return nil }
        let feld = felder[i]
        let text = Self.zeile(feld, wahl[i])
        return entwurf.vorlage.contains(i) ? text + " Aus der Vorlage." : text
    }

    private static func zeile(_ feld: Feld, _ wert: Int?) -> String {
        guard let wert, feld.werte.indices.contains(wert) else { return feld.titel + " noch frei." }
        return feld.titel + " · " + feld.werte[wert] + "."
    }

    public func beschreibung(_ plan: [Int?]) -> String {
        felder.enumerated().map { i, feld in
            Self.zeile(feld, plan.indices.contains(i) ? plan[i] : nil)
        }.joined(separator: " ")
    }

    public var ersterPlan: String? {
        guard let ersteProbe else { return nil }
        return beschreibung(ersteProbe.plan.map { Optional($0) })
    }

    public struct Vergleich: Sendable, Equatable, Identifiable {
        public let id: Int
        public let feld, vorher, jetzt: String
        public let vorherGeladen, jetztGeladen: Bool
        public var verändert: Bool { vorher != jetzt }
        public var text: String {
            let quelle = jetztGeladen ? "aus der Vorlage" : "hier gewählt"
            return "\(feld) · vorher «\(vorher)», jetzt «\(jetzt)» (\(quelle))."
        }
        public var herkunft: String {
            let alt = vorherGeladen ? "aus der Vorlage" : "hier gewählt"
            let neu = jetztGeladen ? "aus der Vorlage" : "hier gewählt"
            return "Zuerst \(alt), jetzt \(neu)."
        }
    }

    /// Vergleiche nur bestätigte Pläne desselben Auftrags. Der erste
    /// Stand bleibt auch bei erneutem Laden und Rückgängigmachen erhalten.
    public var vergleich: [Vergleich] {
        guard let ersteProbe, let aktuell, aktuell.nachRückmeldung else { return [] }
        return felder.enumerated().map { i, feld in
            Vergleich(id: i, feld: feld.titel, vorher: feld.werte[ersteProbe.plan[i]],
                      jetzt: feld.werte[aktuell.plan[i]], vorherGeladen: ersteProbe.ausVorlage.contains(i),
                      jetztGeladen: aktuell.ausVorlage.contains(i))
        }
    }

    public var änderung: String? {
        let alle = vergleich
        guard !alle.isEmpty else { return nil }
        let änderungen = alle.filter { $0.verändert }.map(\.text)
        guard !änderungen.isEmpty else { return "Dein Plan sieht wieder aus wie beim ersten Vergleich." }
        return "Seit dem ersten Vergleich. " + änderungen.joined(separator: " ")
    }

    /// Die vereinfachte Ansicht der Papierhülle zeigt keine verdeckte
    /// Herstellungstechnik. Die Wahl im Plan bleibt davon getrennt.
    public enum Rand: Sendable { case unbekannt, offen, zu }
    public var aussenansicht: [Rand] {
        guard klasse == 2 else { return [] }
        return wahl.map { wert in
            guard let wert else { return .unbekannt }
            return wert == 0 ? .offen : .zu
        }
    }

    private mutating func ersetzen(_ neu: Entwurf) {
        guard !fertig && neu != entwurf else { return }
        if verlauf.count == 64 { verlauf.removeFirst() }
        verlauf.append(entwurf)
        entwurf = neu
        aktuell = nil
        notiz = nil
    }

    public mutating func wählen(_ feld: Int, _ wert: Int) {
        guard !fertig, wahl.indices.contains(feld), felder[feld].werte.indices.contains(wert),
              wahl[feld] != wert else { return }
        var neu = entwurf
        neu.wahl[feld] = wert
        neu.vorlage.remove(feld)
        ersetzen(neu)
    }

    public mutating func zurück() {
        guard !fertig, let alt = verlauf.popLast() else { return }
        entwurf = alt
        aktuell = nil
        notiz = nil
        // Sichtbare Hilfen und der erste Vergleich werden nicht zurückgenommen.
    }

    public mutating func helfen() {
        if !fertig { hilfen = min(3, hilfen + 1) }
    }

    public mutating func laden() {
        guard !fertig && hilfen == 3 else { return }
        var neu = Entwurf(felder.count)
        neu.wahl = beispiel
        neu.vorlage = Set(felder.indices)
        ersetzen(neu)
    }

    public mutating func prüfen() {
        guard !fertig, aktuell == nil, vollständig else { return }
        let plan = wahl.compactMap { $0 }
        let (stelle, text) = auswerten(plan)
        let probe = Probe(plan: plan, ausVorlage: entwurf.vorlage, hilfen: hilfen,
                          probeGesehen: probeGesehen, nachRückmeldung: ersteProbe != nil,
                          prüfstelle: stelle, text: text)
        if ersteProbe == nil { ersteProbe = probe }
        aktuell = probe
    }

    public mutating func berichten(_ notiz: Notiz?) {
        guard !fertig, aktuell != nil else { return }
        self.notiz = notiz
    }

    public mutating func weiter() {
        guard !fertig, aktuell != nil else { return }
        if zweite {
            probeOffen = false
            fertig = true
        } else {
            zweite = true
            verlauf = []
            entwurf = Entwurf(felder.count)
            ersteProbe = nil
            aktuell = nil
            hilfen = 0
            probeGesehen = false
            probeOffen = false
            notiz = nil
        }
    }

    /// Das erste Feld, an dem das Kind den Entwurf prüfen kann. Andere
    /// Wege bleiben wählbar. Ein passender Plan hat keine offene Stelle.
    private func auswerten(_ plan: [Int]) -> (Int?, String) {
        switch klasse {
        case 1:
            if plan[0] == plan[1] { return (1, "Beide Füsse sind gleich. Falte einen im Plan anders.") }
            if zweite && plan[0] != 2 && plan[1] != 2 {
                return (0, "Keiner der beiden Füsse passt. Der kurze kippt. Der weite ragt über das Brett. Ändere eine Falte und prüfe Halt und Platz.")
            }
            let fuss = plan[plan[2]]
            if fuss == 0 { return (2, "Beim kurzen Fuss kippt das Schild in unserer Probe. Welche Falte reicht weiter?") }
            if zweite && fuss == 1 { return (2, "Der weite Fuss steht, ragt aber über das Brett. Suche eine kürzere Falte mit Halt.") }
            return (nil, zweite ? "Der mittlere Fuss steht in der Probe ganz auf dem Brett." : "In der Probe bleibt das Schild auf dem weiten Fuss stehen.")
        case 2:
            if plan[0] == 0 { return (0, "Der Boden ist offen. Dort kann die Karte schon aufrecht herausrutschen.") }
            if zweite && plan[1] == 0 { return (1, "Drehe die Hülle in Gedanken. Der offene Deckel zeigt nun nach unten.") }
            if !zweite && plan[1] != 0 { return (1, "Oben ist kein Platz zum Einstecken. Wo soll eine zweite Karte hinein?") }
            return (nil, zweite ? "Die Karte bleibt im Modell in beiden Lagen drin. Beide Ränder sind zu." : "Die Karte bleibt im Modell unten drin. Oben ist Platz zum Einstecken.")
        case 3:
            let stellen = obererFaden
            if let i = stellen.indices.first(where: { plan[$0] == stellen[$0] }) {
                return (i, "Bei Kreuzung \(i + 1) liegen beide Reihen gleich. Tausche hier oben und unten.")
            }
            let orte = stellen.indices.filter { plan[$0] != fremderFaden[$0] }.map { String($0 + 1) }
            return (nil, "Alle Kreuzungen wechseln. Vom fremden Entwurf unterscheidet sich dein Plan hier · " + orte.joined(separator: " und ") + ".")
        case 4:
            if plan[1] == 0 {
                let ausgang = plan[2] == 2 ? "Du hast den Stillstand vorausgesagt." : "Das letzte Rad bleibt stehen."
                return (1, ausgang + " Die Lücke unterbricht den Antrieb. Wie kommt die Drehung bis ans Ende?")
            }
            let rechts = zweite ? plan[0] : 1 - plan[0]
            if plan[2] != rechts { return (2, "Die Räder greifen. Gehe beim linken Rad los und wechsle die Richtung bei jeder Berührung.") }
            return (nil, zweite ? "Bei zwei Kontakten kehrt sich die Richtung zweimal um. Die äusseren Räder drehen gleich herum." :
                    "Das erste Rad nimmt das zweite an der Berührung mit. Beide drehen entgegengesetzt.")
        case 5:
            if plan[0] == plan[2] { return (2, "Deine Taschen liegen übereinander. Nutze zwei verschiedene Reihen.") }
            if let i = [1, 3].first(where: { plan[$0] != (zweite ? 1 : 0) }) {
                return (i, "Die Fläche reicht. Prüfe die Spitze auf Tasche \(i == 1 ? "A" : "B").")
            }
            return (nil, "Beide Taschen liegen getrennt, beide Spitzen zeigen in die gewünschte Richtung. Eine ganze Reihe bleibt übrig.")
        default:
            let daten = proben
            let gewählt = daten[plan[1]]
            guard gewählt.runden >= minimum else {
                return (1, "Der Weg erreicht \(gewählt.runden) Runden. Für den Auftrag sind mindestens \(minimum) nötig.")
            }
            let wege = daten.filter { $0.runden >= minimum }
            if plan[0] == 0 {
                guard gewählt.neu == wege.map(\.neu).min() else { return (1, "Auch eine Lösung mit weniger neuem Stoff schafft genug Runden. Vergleiche die Grammzahlen.") }
                return (nil, "Von den passenden Wegen braucht dieser mit \(gewählt.neu) g am wenigsten neuen Stoff. Dafür brauchst du \(gewählt.minuten) Minuten.")
            }
            guard gewählt.minuten == wege.map(\.minuten).min() else { return (1, "Ein anderer Weg erreicht das Ziel in weniger Minuten. Vergleiche die Zeiten.") }
            return (nil, "Ersetzen dauert hier nur \(gewählt.minuten) Minuten. Dafür fallen \(gewählt.neu) g neuer Stoff an. Das ist der höchste Materialbedarf im Vergleich.")
        }
    }
}

