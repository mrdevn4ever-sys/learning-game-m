/// Ein Blatt hat vier Zeilen und vier Spalten. Die Regeln vergleichen nur
/// sichtbare Merkmale der Anordnung. Weder Vorlagenähnlichkeit noch ein
/// Tipp auf die Fläche belegen Kreativität oder die Urheberschaft.
public struct Bildatelier: Sendable {
    public static let angebote: [Praxisangebot] = [
        .init(fach: .gestalten, klasse: 1, code: "BG.2.C.2.a", titel: "Ein Band für das Fest",
              ziel: "Eine Form in einem waagrechten Band und dann senkrecht wiederholen.",
              grenze: "Geprüft wird die Wiederholung auf dem Blatt. Eine eigene Bildidee bleibt offen."),
        .init(fach: .gestalten, klasse: 2, code: "BG.2.A.2.1a", titel: "Der kleine Setzkasten",
              ziel: "Aus einer Sammlung Motive wählen und nach Form oder Farbe anordnen.",
              grenze: "Die Motive sind vorgegeben. Das Sammeln im Alltag und die Inspiration bleiben offen."),
        .init(fach: .gestalten, klasse: 3, code: "BG.2.A.2.1c", titel: "Vier Fenster am Hafen",
              ziel: "Bildteile nach zwei Merkmalen ordnen und die beiden Regeln vertauschen.",
              grenze: "Sichtbar ist die Auswahl im Raster. Das selbstständige Sammeln von Bildern bleibt offen."),
        .init(fach: .gestalten, klasse: 4, code: "BG.2.C.2.c", titel: "Spiegel am See",
              ziel: "Eine Anordnung an zwei verschiedenen Achsen spiegeln und auf die Richtung achten.",
              grenze: "Der Vergleich betrifft das digitale Spiegelbild. Eine beabsichtigte Bildwirkung ist nicht ablesbar."),
        .init(fach: .gestalten, klasse: 5, code: "BG.2.C.1.3c", titel: "Was liegt vorne?",
              ziel: "In zwei überlagerten Bildpaaren erst die hintere und dann die vordere Form variieren.",
              grenze: "Kontrolliert wird die Schichtung digitaler Teile. Kleben, Schneiden und die Wirkung der Übergänge bleiben offen."),
        .init(fach: .gestalten, klasse: 6, code: "BG.2.C.1.3d", titel: "Zwei Bilder im Dialog",
              ziel: "Zwei digitale Bildteile mit gleicher Anordnung gestalten und Farbe oder Motiv verändern.",
              grenze: "Der Vergleich erfasst die vereinbarte Variation im Bildpaar. Er bewertet keine gestalterische Qualität.")
    ]

    public enum Form: String, CaseIterable, Sendable {
        case blatt = "Blatt", fisch = "Fisch", segel = "Segelboot", vogel = "Vogel"
    }

    /// Für jede Farbe trägt das Motiv zusätzlich eine andere weisse Marke.
    public enum Farbe: String, CaseIterable, Sendable {
        case see = "Seeblau", mohn = "Mohnrot", wald = "Waldgrün", nacht = "Violett"

        public var zeichen: String {
            switch self {
            case .see: "Punkt"
            case .mohn: "Strich"
            case .wald: "Ring"
            case .nacht: "Kreuz"
            }
        }
    }

    public struct Stempel: Equatable, Sendable {
        public let form: Form
        public let farbe: Farbe
        public let gedreht: Bool
        public let vorgegeben: Bool
    }

    public struct Feld: Equatable, Sendable {
        public let hinten: Stempel
        public let vorne: Stempel?
    }

    public enum Herkunft: String, Sendable {
        case leer = "Die Fläche ist leer."
        case vorlage = "Alle sichtbaren Teile stammen aus der Vorlage."
        case gemischt = "Hier liegen Teile aus der Vorlage und Teile, die auf dem Blatt gesetzt wurden."
        case gesetzt = "Alle sichtbaren Teile wurden auf dem Blatt gesetzt."
    }

    public struct Vergleich: Equatable, Sendable {
        public enum Stand: Equatable, Sendable { case leer, weiterarbeiten, passt }
        public let stand: Stand
        public let text: String
        public let herkunft: Herkunft
        public let hilfen: Int

        public func rückmeldung(_ gespräch: String) -> [String] {
            guard stand != .leer else { return [text] }
            var teile = [text, herkunft.rawValue]
            if vorlageGeöffnet { teile.append("Vor dem Vergleich war die Vorlage offen.") }
            if hilfen == 1 { teile.append("Vor dem Vergleich war eine Hilfe offen.") }
            if hilfen == 2 { teile.append("Vor dem Vergleich waren zwei Hilfen offen.") }
            if nachRückmeldung { teile.append("Dies ist ein weiterer Vergleich.") }
            return teile + [gespräch]
        }
        public let vorlageGeöffnet: Bool
        public let nachRückmeldung: Bool
    }

    public let angebot: Praxisangebot
    public private(set) var zweite = false
    public private(set) var bild = [Int: Feld]()
    public private(set) var hilfen = 0
    public private(set) var vorlageGeöffnet = false
    public private(set) var vergleich: Vergleich?
    public private(set) var erster: Vergleich?
    public private(set) var vorher: Vergleich?
    private var archiv = [[Int: Feld]]()

    public init?(klasse: Int) {
        guard let thema = Self.angebote.first(where: { $0.klasse == klasse }) else { return nil }
        angebot = thema
    }

    public var klasse: Int { angebot.klasse }
    public var kannZurück: Bool { !archiv.isEmpty }

    public var auftrag: String {
        switch klasse {
        case 1:
            zweite ? "Schon wieder ein Fest! Setze dreimal die gleiche Form direkt untereinander. Nutze dafür mindestens zwei Farben."
                   : "Setze dreimal die gleiche Form direkt nebeneinander. Wähle die Farben selbst."
        case 2:
            zweite ? "Sortiere nach Farbe. Lege in eine Spalte mindestens zwei blaue und in eine andere mindestens zwei rote Formen. In diesen Spalten bleiben die Farben getrennt."
                   : "Sortiere nach Form. Setze in eine Zeile mindestens zwei Blätter und in eine andere mindestens zwei Fische. In diesen Zeilen bleiben die Formen getrennt."
        case 3:
            zweite ? "Gestalte ein Quadrat aus vier Feldern. Nimm je Zeile eine andere Farbe und je Spalte eine andere Form."
                   : "Gestalte ein Quadrat aus vier Feldern. Nimm je Zeile eine andere Form und je Spalte eine andere Farbe."
        case 4:
            zweite ? "Gestalte oben ein Bild mit mindestens zwei Motiven. Spiegle es unten wie im Wasser. Achte auf Form, Farbe und Richtung."
                   : "Gestalte links ein Bild mit mindestens zwei Motiven. Spiegle es rechts wie an einer Glaswand. Achte auf Form, Farbe und Richtung."
        case 5:
            zweite ? "Lege in zwei Feldern je zwei Teile übereinander. Hinten bleibt die Form gleich. Vorne wechselt sie. Nimm in jedem Feld zwei verschiedene Farben."
                   : "Lege in zwei Feldern je zwei Teile übereinander. Vorne bleibt die Form gleich. Hinten wechselt sie. Nimm in jedem Feld zwei verschiedene Farben."
        default:
            zweite ? "Gestalte links ein Bild aus mindestens drei Teilen. Wiederhole rechts die Anordnung und Farben. Verändere bei jedem Teil die Form."
                   : "Gestalte links ein Bild aus mindestens drei Teilen. Wiederhole rechts die Anordnung und Formen. Verändere bei jedem Teil die Farbe."
        }
    }

    public var tipp: String {
        switch klasse {
        case 1: zweite ? "Beginne oben. Schau nach unten." : "Beginne am linken Rand. Schau nach rechts."
        case 2: zweite ? "Der Punkt steht für Blau, der Strich für Rot." : "Schau nur auf die Form. Farben darfst du mischen."
        case 3: "Vier Nachbarn bilden ein Fenster. Lege zwei oben und zwei gleich darunter."
        case 4: "Jedes Motiv braucht auf der anderen Seite der Linie einen Partner im gleichen Abstand."
        case 5: "Setze zuerst beide hinteren Teile. Wähle dann «Vorne» und tippe dieselben Felder an."
        default: "Wie bei einer Kopie wandert jedes Motiv zwei Felder nach rechts."
        }
    }

    public var teilschritt: String {
        switch klasse {
        case 1: zweite ? "Setze ein blaues Blatt und direkt darunter ein rotes Blatt. Welche Form fehlt noch?"
                       : "Setze ein Blatt und rechts daneben ein zweites Blatt. Wie geht es weiter?"
        case 2: zweite ? "Fülle die linke Spalte mit blauen Teilen. Welche Farbe braucht die andere Spalte?"
                       : "Fülle die oberste Zeile mit Blättern. Wo ist noch Platz für Fische?"
        case 3: zweite ? "Beginne oben mit einem blauen Blatt und einem blauen Fisch. Wechsle darunter nur die Farbe."
                       : "Beginne oben mit einem blauen und einem roten Blatt. Wechsle darunter nur die Form."
        case 4: zweite ? "Die oberste Zeile trifft auf die unterste. Klappe für den Partner das Motiv nach unten."
                       : "Die äusserste linke Spalte trifft auf die äusserste rechte. Kehre die Richtung um."
        case 5: zweite ? "Beginne mit zwei blauen Fischen hinten. Probiere vorne ein rotes Blatt und eine andere Form."
                       : "Beginne hinten mit einem blauen Fisch und einem grünen Blatt. Wiederhole vorne das rote Segelboot."
        default: zweite ? "Ein rotes Blatt links könnte zu einem roten Segelboot rechts werden."
                       : "Ein rotes Blatt links könnte zu einem blauen Blatt rechts werden."
        }
    }

    public var gespräch: String {
        switch klasse {
        case 1: "Zeige auf dein Band. Mit welcher Form würdest du ein zweites Band machen?"
        case 2: "Welche Dinge würdest du in einem eigenen Setzkasten sammeln?"
        case 3: "Wie verändert sich das Bild, wenn die Fenster ihren Platz tauschen?"
        case 4: "Wo sieht man die Spiegelung am deutlichsten? Erkläre es an einem Teil."
        case 5: "Welche Umrisse kannst du noch erkennen? Was passiert, wenn du die Schichten tauschst?"
        default: "Was verbindet die beiden Bilder? Welcher Unterschied fällt dir zuerst auf?"
        }
    }

    public var herkunft: Herkunft {
        let teile = bild.values.flatMap { [$0.hinten, $0.vorne].compactMap { $0 } }
        guard !teile.isEmpty else { return .leer }
        if teile.allSatisfy(\.vorgegeben) { return .vorlage }
        return teile.contains(where: \.vorgegeben) ? .gemischt : .gesetzt
    }

    public mutating func setzen(_ ort: Int, form: Form, farbe: Farbe, gedreht: Bool = false, vorne: Bool = false) {
        guard (0..<16).contains(ort) else { return }
        let neu = Stempel(form: form, farbe: farbe, gedreht: klasse == 4 && gedreht, vorgegeben: false)
        let alt = bild[ort]
        let bisher = vorne ? alt?.vorne : alt?.hinten
        // Ein wirkungsloser Tipp ändert die Herkunft eines Stempels nicht.
        guard bisher?.form != neu.form || bisher?.farbe != neu.farbe || bisher?.gedreht != neu.gedreht else { return }
        if vorne {
            guard klasse == 5, let alt else { return }
            ändern(ort, Feld(hinten: alt.hinten, vorne: neu))
        } else {
            ändern(ort, Feld(hinten: neu, vorne: alt?.vorne))
        }
    }

    /// Der Radierer nimmt immer zuerst die vorderste sichtbare Schicht weg.
    public mutating func entfernen(_ ort: Int) {
        guard let feld = bild[ort] else { return }
        ändern(ort, feld.vorne == nil ? nil : Feld(hinten: feld.hinten, vorne: nil))
    }

    public mutating func leeren() { ersetzen([:]) }

    public mutating func zurück() {
        guard let vorher = archiv.popLast() else { return }
        bild = vorher
        vergleich = nil
    }

    private mutating func ändern(_ ort: Int, _ wert: Feld?) {
        var neu = bild
        neu[ort] = wert
        ersetzen(neu)
    }

    private mutating func ersetzen(_ neu: [Int: Feld]) {
        guard bild != neu else { return }
        if archiv.count == 64 { archiv.removeFirst() }
        archiv.append(bild)
        bild = neu
        vergleich = nil
    }

    public mutating func helfen() { hilfen = min(2, hilfen + 1) }

    public mutating func vorlageLaden() {
        vorlageGeöffnet = true
        ersetzen(vorlage)
    }

    public mutating func prüfen() {
        let (passt, text) = prüfen(bild)
        let wert = Vergleich(stand: bild.isEmpty ? .leer : (passt ? .passt : .weiterarbeiten),
                             text: bild.isEmpty ? "Wähle eine Form und tippe auf ein Feld." : text,
                             herkunft: herkunft, hilfen: hilfen, vorlageGeöffnet: vorlageGeöffnet,
                             nachRückmeldung: erster != nil)
        vergleich = wert
        if !bild.isEmpty && erster == nil { erster = wert }
    }

    public mutating func weiter() {
        guard !zweite, erster != nil else { return }
        vorher = erster
        zweite = true
        bild = [:]
        archiv = []
        vergleich = nil
        erster = nil
        hilfen = 0
        vorlageGeöffnet = false
    }

    private func prüfen(_ werk: [Int: Feld]) -> (Bool, String) {
        let stempel = werk.mapValues(\.hinten)
        let zeilen = (0..<4).map { z in (0..<4).map { z * 4 + $0 } }
        let spalten = (0..<4).map { s in (0..<4).map { $0 * 4 + s } }
        switch klasse {
        case 1:
            for reihe in zweite ? spalten : zeilen {
                for start in 0...1 {
                    let teile = reihe[start...start + 2].compactMap { stempel[$0] }
                    if teile.count == 3 && Set(teile.map(\.form)).count == 1 &&
                        (!zweite || Set(teile.map(\.farbe)).count >= 2) {
                        return (true, zweite ? "Drei gleiche Formen stehen in mehreren Farben untereinander."
                                             : "Drei gleiche Formen stehen nebeneinander.")
                    }
                }
            }
            return (false, zweite ? "Suche drei Nachbarn untereinander. Ist eine zweite Farbe dabei?"
                                 : "Schau von links nach rechts. Fehlt ein Teil oder wechselt die Form?")
        case 2:
            let gruppen = (zweite ? spalten : zeilen).map { reihe in reihe.compactMap { stempel[$0] } }
                .filter { $0.count >= 2 }
            if zweite {
                let farben = gruppen.map { Set($0.map(\.farbe)) }
                guard farben.contains([.see]) else { return (false, "Suche eine Spalte nur mit blauen Teilen. Es braucht mindestens zwei.") }
                guard farben.contains([.mohn]) else { return (false, "Suche eine andere Spalte mit mindestens zwei roten Teilen und sonst keiner Farbe.") }
                return (true, "Blau und Rot sind in zwei Spalten getrennt. Jede enthält mindestens zwei Teile.")
            }
            let formen = gruppen.map { Set($0.map(\.form)) }
            guard formen.contains([.blatt]) else { return (false, "Suche eine Zeile nur mit Blättern. Es braucht mindestens zwei.") }
            guard formen.contains([.fisch]) else { return (false, "Suche eine andere Zeile mit mindestens zwei Fischen und sonst keiner Form.") }
            return (true, "Blätter und Fische liegen in getrennten Zeilen mit je mindestens zwei Teilen.")
        case 3:
            for i in [0, 1, 2, 4, 5, 6, 8, 9, 10] {
                guard let a = stempel[i], let b = stempel[i + 1], let c = stempel[i + 4], let d = stempel[i + 5] else { continue }
                let e = zweite ? c : b
                let f = zweite ? b : c
                if a.form == e.form && f.form == d.form && a.form != f.form &&
                    a.farbe == f.farbe && e.farbe == d.farbe && a.farbe != e.farbe {
                    return (true, "Im Quadrat wechseln Form und Farbe in den beiden vereinbarten Richtungen.")
                }
            }
            return (false, zweite ? "Haben die zwei Zeilen je eine eigene Farbe und die zwei Spalten je eine eigene Form?"
                                  : "Haben die zwei Zeilen je eine eigene Form und die zwei Spalten je eine eigene Farbe?")
        case 4, 6:
            let spiegel = klasse == 4
            let wasser = spiegel && zweite
            let links = stempel.keys.filter { wasser ? $0 < 8 : $0 % 4 < 2 }.sorted()
            let mindestzahl = spiegel ? 2 : 3
            guard links.count >= mindestzahl else {
                return (false, "Setze \(mindestzahl) oder mehr Teile " + (wasser ? "oberhalb" : "links") + " der Linie.")
            }
            for i in links {
                let j = wasser ? 12 - 4 * (i / 4) + i % 4 : (spiegel ? i + 3 - 2 * (i % 4) : i + 2)
                let ort = "Zeile \(j / 4 + 1), Spalte \(j % 4 + 1)"
                guard let a = stempel[i], let b = stempel[j] else { return (false, "\(ort) braucht einen Partner.") }
                if spiegel {
                    guard a.form == b.form && a.farbe == b.farbe else { return (false, "Prüfe Form und Farbe in \(ort).") }
                    guard a.gedreht != b.gedreht else { return (false, "Spiegle die Richtung in \(ort).") }
                } else if zweite {
                    guard a.form != b.form && a.farbe == b.farbe else { return (false, "\(ort) braucht die gleiche Farbe und eine andere Form.") }
                } else {
                    guard a.form == b.form && a.farbe != b.farbe else { return (false, "\(ort) braucht die gleiche Form und eine andere Farbe.") }
                }
            }
            guard stempel.count == 2 * links.count else { return (false, "In der zweiten Hälfte ist noch ein Teil ohne Partner.") }
            if spiegel { return (true, "Alle Paare stimmen in Farbe und Form überein. Abstand und Richtung passen zur Spiegelachse.") }
            return (true, zweite ? "Die zweite Bildhälfte behält die Farben und wechselt die Formen."
                                 : "Die zweite Bildhälfte behält die Formen und wechselt die Farben.")
        case 5:
            let paare = werk.keys.sorted().filter { i in
                guard let feld = werk[i], let vorne = feld.vorne else { return false }
                return feld.hinten.farbe != vorne.farbe
            }
            guard paare.count >= 2 else { return (false, "Suche zwei Felder mit je zwei Schichten in verschiedenen Farben.") }
            func ort(_ i: Int) -> String { "Zeile \(i / 4 + 1), Spalte \(i % 4 + 1)" }
            var treffend = -1
            var tipp = ""
            for i in paare {
                for j in paare where i < j {
                    guard let a = werk[i], let b = werk[j] else { continue }
                    let hinten = a.hinten.form == b.hinten.form
                    let vorne = a.vorne?.form == b.vorne?.form
                    let gleich = zweite ? hinten : vorne
                    let wechsel = zweite ? !vorne : !hinten
                    if gleich && wechsel {
                        return (true, zweite ? "In zwei Feldern bleibt die hintere Form gleich, die vordere wechselt."
                                             : "In zwei Feldern bleibt die vordere Form gleich, die hintere wechselt.")
                    }
                    let anzahl = (gleich ? 1 : 0) + (wechsel ? 1 : 0)
                    guard anzahl > treffend else { continue }
                    treffend = anzahl
                    let fest = zweite ? "Hinten" : "Vorne"
                    let anders = zweite ? "Vorne" : "Hinten"
                    tipp = "Vergleiche \(ort(i)) und \(ort(j)). "
                    tipp += gleich ? fest + " bleibt die Form schon gleich. " : fest + " brauchst du zweimal dieselbe Form. "
                    tipp += wechsel ? anders + " wechselt die Form schon." : anders + " brauchst du zwei verschiedene Formen."
                }
            }
            return (false, tipp)
        default: return (false, "Hier ist noch kein Vergleich möglich.")
        }
    }

    /// Die Vorlage ist nur eine mögliche Anordnung. Keine Bildähnlichkeitsmessung.
    private var vorlage: [Int: Feld] {
        var teile = [Int: Feld]()
        func setzen(_ i: Int, _ form: Form, _ farbe: Farbe, gespiegelt: Bool = false, darüber: Form? = nil) {
            let a = Stempel(form: form, farbe: farbe, gedreht: gespiegelt, vorgegeben: true)
            let b = darüber.map { Stempel(form: $0, farbe: .mohn, gedreht: false, vorgegeben: true) }
            teile[i] = Feld(hinten: a, vorne: b)
        }
        switch klasse {
        case 1:
            for i in 0..<3 { setzen(zweite ? i * 4 : i, .blatt, i == 1 ? .mohn : .see) }
        case 2:
            setzen(0, .blatt, .see)
            setzen(1, .blatt, zweite ? .mohn : .see)
            setzen(4, .fisch, zweite ? .see : .mohn)
            setzen(5, .fisch, .mohn)
        case 3:
            setzen(0, .blatt, .see)
            setzen(1, zweite ? .fisch : .blatt, zweite ? .see : .mohn)
            setzen(4, zweite ? .blatt : .fisch, zweite ? .mohn : .see)
            setzen(5, .fisch, .mohn)
        case 4:
            setzen(0, .segel, .see)
            setzen(5, .vogel, .wald)
            setzen(zweite ? 12 : 3, .segel, .see, gespiegelt: true)
            setzen(zweite ? 9 : 6, .vogel, .wald, gespiegelt: true)
        case 5:
            setzen(5, .fisch, .see, darüber: .segel)
            setzen(10, zweite ? .fisch : .blatt, .wald, darüber: zweite ? .vogel : .segel)
        default:
            setzen(0, .blatt, .mohn)
            setzen(4, .fisch, .nacht)
            setzen(9, .vogel, .wald)
            setzen(2, zweite ? .segel : .blatt, zweite ? .mohn : .see)
            setzen(6, zweite ? .blatt : .fisch, zweite ? .nacht : .wald)
            setzen(11, zweite ? .fisch : .vogel, zweite ? .wald : .mohn)
        }
        return teile
    }
}
