/// Ein eigenes Anwendungsbeispiel je datierter Wissenskarte. Nur für
/// die offene Runde. Keine Auswertung als Lernstand oder Behaltenstest.
public struct Wissensprobe: Identifiable, Equatable, Sendable {
    public enum Stand: Equatable, Sendable {
        case offen, nochmals, passend, verbessert, aufgedeckt
    }

    public let karte: Wissenskarte
    public var id: String { karte.id }
    public let frage: String
    public let möglichkeiten: [String]
    public private(set) var wahl: Int?
    public private(set) var stand = Stand.offen
    public private(set) var mitTipp = false
    public private(set) var mitBeleg = false
    private let lösung: Int
    private let hilfe, grund: String

    public init?(_ karte: Wissenskarte, tauschen: Bool = Bool.random()) {
        guard Wissensbibliothek.nachID[karte.id] == karte else { return nil }
        let beispiel: Beispiel
        if let f = Wissensbibliothek.register[karte.id]?.fall {
            beispiel = Beispiel(id: karte.id, frage: f.frage, passend: f.passend,
                                andere: f.andere, tipp: f.tipp, grund: f.grund)
        } else if let alt = Self.beispiele.first(where: { $0.id == karte.id }) {
            beispiel = alt
        } else { return nil }
        self.karte = karte
        frage = beispiel.frage
        möglichkeiten = tauschen ? [beispiel.andere, beispiel.passend] : [beispiel.passend, beispiel.andere]
        lösung = tauschen ? 1 : 0
        hilfe = beispiel.tipp
        grund = beispiel.grund
    }

    public var fertig: Bool { stand != .offen && stand != .nochmals }
    public var tipp: String? { mitTipp && !fertig ? hilfe : nil }
    public var erklärung: String? { stand == .offen ? nil : grund }
    public var antwort: String? { fertig ? möglichkeiten[lösung] : nil }

    public var gegenfrage: String? {
        guard fertig else { return nil }
        return "Was passt an dieser Antwort nicht? «\(möglichkeiten[1 - lösung])» Erkläre es mit eigenen Worten."
    }

    public var meldung: String {
        let hinweis = mitBeleg ? " Der Lesetext zur Quelle war vor der Lösung offen." : ""
        return standtext + hinweis
    }

    public mutating func nachlesen() {
        if !fertig { mitBeleg = true }
    }

    /// Nach der ersten Rückmeldung kann das Kind an der Quelle üben.
    /// Weder ein neuer Versuch noch ein Abschluss der Ausgangsfrage.
    public mutating func zurQuelle(reihenfolge: Int = Int.random(in: 0..<6)) -> Quellenweg? {
        guard stand != .offen, let runde = Quellenweg(karte, reihenfolge: reihenfolge) else { return nil }
        nachlesen()
        return runde
    }

    private var standtext: String {
        switch stand {
        case .offen: return "Wähle eine Antwort."
        case .nochmals: return "Schau noch einmal hin."
        case .passend: return mitTipp ? "Das passt mit dem Tipp." : "Das passt!"
        case .verbessert: return "Du hast deine Idee verbessert."
        case .aufgedeckt: return "Zum Vergleichen aufgedeckt"
        }
    }

    public var lesetext: String {
        var teile = [frage]
        if let antwort {
            teile += [meldung, antwort]
        } else {
            teile += ["Eins. " + möglichkeiten[0], "Zwei. " + möglichkeiten[1]]
            if let tipp { teile += ["Tipp.", tipp] }
            if stand == .nochmals { teile.append(meldung) }
        }
        if let grund = erklärung { teile.append(grund) }
        if let gegenfrage { teile.append(gegenfrage) }
        return teile.joined(separator: "\n")
    }

    public mutating func wählen(_ index: Int) {
        guard !fertig, möglichkeiten.indices.contains(index) else { return }
        wahl = index
    }

    public mutating func helfen() {
        if !fertig { mitTipp = true }
    }

    public mutating func prüfen() {
        guard !fertig, let wahl else { return }
        if wahl == lösung {
            stand = stand == .nochmals ? .verbessert : .passend
        } else {
            stand = .nochmals
            self.wahl = nil
        }
    }

    public mutating func aufdecken() {
        guard !fertig else { return }
        stand = .aufgedeckt
        wahl = nil
    }

    /// Die Begründung wird mündlich geübt. Nur diese Ansicht hält die
    /// aktuelle Hilfe fest. Weder die Erklärung noch ein Urteil über das
    /// Kind werden gespeichert. Der ursprüngliche Versuch bleibt erhalten.
    public struct Erklärhilfe: Identifiable, Equatable, Sendable {
        public enum Schritt: String, Equatable, Sendable {
            case selbst, tipp, anders, vergleich, quelle
        }

        public let id, frage, auftrag, herkunft: String
        private let tipp, erklärung, antwort, grund, beleg: String
        public private(set) var schritt = Schritt.selbst

        fileprivate init(_ p: Wissensprobe, antwort: String) {
            id = p.id
            frage = p.frage
            herkunft = p.karte.herkunft
            tipp = p.hilfe
            erklärung = p.karte.anders
            beleg = p.karte.beleg
            self.antwort = antwort
            grund = p.grund
            let idee = "«" + p.möglichkeiten[1 - p.lösung] + "»"
            let anfang: String
            switch p.stand {
            case .verbessert: anfang = "Du hast deine Wahl geändert. Was passt an der ersten Idee nicht?"
            case .aufgedeckt: anfang = "Du hast die Antwort aufgedeckt. Warum passt diese andere Idee nicht?"
            default: anfang = "Warum passt die andere Idee nicht?"
            }
            auftrag = anfang + "\n\n" + idee + "\n\nSag es in eigenen Worten. Beginne mit «Das passt nicht, weil …»"
        }

        public var titel: String {
            switch schritt {
            case .selbst: "Erkläre es selbst"
            case .tipp: "Ein Tipp zum Beispiel"
            case .anders: "Das Thema anders erklärt"
            case .vergleich: "Vergleiche mit deiner Erklärung"
            case .quelle: "Lies die Stelle zum Thema"
            }
        }

        public var text: String {
            switch schritt {
            case .selbst: auftrag
            case .tipp: tipp + "\n\n" + auftrag
            case .anders: erklärung + "\n\n" + auftrag
            case .vergleich:
                antwort + "\n\n" + grund + "\n\nHast du erklärt, warum die andere Idee nicht passt?"
            case .quelle:
                beleg + "\n\nWelche Wörter helfen dir bei deiner Erklärung? Der Text erklärt das Thema. Das Beispiel stammt von Chnobel."
            }
        }

        public var lesetext: String { frage + "\n" + titel + "\n" + text }

        public mutating func weiter(_ ziel: Schritt) {
            switch (schritt, ziel) {
            case (.selbst, .tipp), (.tipp, .anders), (.selbst, .vergleich),
                 (.tipp, .vergleich), (.anders, .vergleich), (.vergleich, .quelle),
                 (.quelle, .selbst), (.vergleich, .selbst):
                schritt = ziel
            default: break
            }
        }
    }

    public var erklärhilfe: Erklärhilfe? {
        guard let antwort else { return nil }
        return Erklärhilfe(self, antwort: antwort)
    }

    private struct Beispiel: Equatable, Sendable {
        let id, frage, passend, andere, tipp, grund: String
    }

    // Das Quellenregister der beiden Bände bleibt unverändert. Die
    // Übungsfragen sind eigene Beispiele zur jeweils verknüpften Karte.
    private static let beispiele: [Beispiel] = [
        Beispiel(id: "natur-tag",
                 frage: "In Luzern wird es Morgen. Welche Bewegung bringt die Stadt ins Sonnenlicht?",
                 passend: "Die Erde dreht sich um ihre Achse.", andere: "Die Erde wandert um die Sonne.",
                 tipp: "Welche Bewegung dauert ungefähr einen Tag?",
                 grund: "Der Weg um die Sonne dauert ein Jahr. Die tägliche Drehung bringt Luzern ins Licht."),
        Beispiel(id: "natur-jahreszeiten",
                 frage: "Auf der Südhalbkugel ist Sommer. Wie steht die Erde dann zur Sonne?",
                 passend: "Die Südhälfte ist der Sonne zugeneigt.", andere: "Die Nordhälfte ist der Sonne zugeneigt.",
                 tipp: "Welche Hälfte bekommt gerade mehr Sonnenlicht?",
                 grund: "Die Südhälfte hat Sommer, wenn sie zur Sonne geneigt ist und mehr Sonnenlicht bekommt."),
        Beispiel(id: "natur-mond",
                 frage: "Lina sieht über Bern eine schmale Mondsichel. Warum ist nur ein Streifen hell?",
                 passend: "Wir sehen wenig von der hellen Mondhälfte.", andere: "Die Sonne beleuchtet nur einen Streifen.",
                 tipp: "Wohin zeigt die helle Hälfte des Mondes?",
                 grund: "Die Sonne beleuchtet eine Hälfte. Diese zeigt gerade fast ganz von uns weg."),
        Beispiel(id: "natur-verdunstung",
                 frage: "Die kleine Pfütze auf dem glatten Fensterbrett ist ganz getrocknet. Wo ist das Wasser jetzt?",
                 passend: "Es ist als Wasserdampf in der Luft.", andere: "Es liegt unsichtbar auf dem Brett.",
                 tipp: "Muss Wasser kochen, um in die Luft zu gelangen?",
                 grund: "Auch bei Zimmertemperatur kann Wasser verdunsten. Es verlässt das Brett als Gas."),
        Beispiel(id: "natur-kondensation",
                 frage: "Nach dem Duschen beschlägt der kühle Spiegel. Was passiert dort?",
                 passend: "Wasserdampf wird zu kleinen Tropfen.", andere: "Kleine Tropfen werden zu Wasserdampf.",
                 tipp: "Was geschieht mit feuchter Luft am kalten Spiegel?",
                 grund: "Die Luft kühlt ab. Ein Teil des Wasserdampfs wird flüssig und bildet den Beschlag."),
        Beispiel(id: "natur-regen",
                 frage: "Ein grosser und ein winziger Tropfen sind im gleichen Aufwind. Welcher fällt eher aus der Wolke?",
                 passend: "Der grosse Tropfen", andere: "Der winzige Tropfen",
                 tipp: "Welchen Tropfen kann die Luft leichter mit nach oben nehmen?",
                 grund: "Winzige Tropfen bleiben leichter im Aufwind. Der grosse Tropfen fällt schneller."),
        Beispiel(id: "natur-fuchs",
                 frage: "Im Schulgarten wachsen nur Disteln und Löwenzahn. Was fehlt den Raupen des Kleinen Fuchses?",
                 passend: "Blätter von Brennnesseln", andere: "Noch mehr bunte Blüten",
                 tipp: "Fressen Raupen dasselbe wie erwachsene Falter?",
                 grund: "Blüten helfen dem Falter. Die Raupen brauchen Brennnesseln als Futter."),
        Beispiel(id: "natur-raupe",
                 frage: "Im Film streift eine Raupe gerade ihre enge Haut ab. Wann bekommt sie die neue Haut?",
                 passend: "Sie hat sie schon unter der alten Haut.", andere: "Sie bildet sie erst nach dem Abstreifen.",
                 tipp: "Was kommt zum Vorschein, wenn die alte Hülle aufreisst?",
                 grund: "Die neue Haut liegt schon unter der alten. Nach dem Abstreifen hat die Raupe mehr Platz."),
        Beispiel(id: "natur-falter",
                 frage: "Eine Schmetterlingspuppe sieht von aussen ganz ruhig aus. Was geschieht in ihrem Inneren?",
                 passend: "Der Körper wird zum Falter umgebaut.", andere: "Die Raupe wächst und behält ihre Form.",
                 tipp: "Vergleiche eine kriechende Raupe mit einem Tier mit Flügeln.",
                 grund: "In der Puppe werden Körperteile abgebaut und neu gebildet. So entsteht der Falter."),
        Beispiel(id: "natur-licht",
                 frage: "Ein weisses Tuch hängt im dunklen Theater. Der einzige Scheinwerfer geht aus. Was passiert mit dem Tuch?",
                 passend: "Es wird mit dem Raum dunkel.", andere: "Es leuchtet von selbst weiter.",
                 tipp: "Woher kam das Licht auf dem Tuch?",
                 grund: "Das Tuch wirft Licht zurück. Ohne den Scheinwerfer fehlt ihm dieses Licht."),
        Beispiel(id: "natur-schatten",
                 frage: "Zwei kleine Lampen beleuchten dieselbe Wand. Die Puppe verdeckt an einem Fleck nur eine Lampe. Welcher Schatten entsteht dort?",
                 passend: "Ein hellerer Halbschatten", andere: "Ein dunkler Kernschatten",
                 tipp: "Wie viele Lampen muss die Puppe für den dunkelsten Schatten verdecken?",
                 grund: "Im Kernschatten fehlt das Licht beider Lampen. Hier kommt noch Licht von einer an."),
        Beispiel(id: "natur-spiegel",
                 frage: "Ein Lichtstrahl trifft genau senkrecht auf einen flachen Spiegel. Wie läuft er weiter?",
                 passend: "Er läuft auf demselben Weg zurück.", andere: "Er läuft seitlich am Spiegel entlang.",
                 tipp: "Der Strahl kommt genau auf dem Lot an. Wie gross ist der Winkel zum Lot?",
                 grund: "Der Winkel zum Lot ist null. Der zurückgeworfene Strahl läuft deshalb ebenfalls auf dem Lot."),
        Beispiel(id: "kultur-wasserleitung",
                 frage: "In Augusta Raurica erhalten ein Bad und ein Brunnen Wasser vom Turm. Der Zufluss zum Turm fällt aus. Wo fehlt dieses Wasser nach dem Leerlaufen?",
                 passend: "Im Bad und am Brunnen", andere: "Nur im Bad",
                 tipp: "Welche Orte bekamen ihr Wasser vom Turm?",
                 grund: "Auch die Brunnen waren angeschlossen. Vom Turm floss Wasser zu beiden Orten."),
        Beispiel(id: "kultur-hypokaust",
                 frage: "Jan baut den römischen Speisesaal nach. Was strömte zum Heizen zwischen den Bodenpfeilern hindurch?",
                 passend: "Heisse Luft aus dem Heizkanal", andere: "Heisses Wasser aus einem Kessel",
                 tipp: "Was stieg nach dem Weg unter dem Boden in den Wandröhren auf?",
                 grund: "In diesem Saal heizte heisse Luft den Boden. Dafür brauchte sie freie Wege zwischen den Pfeilern."),
        Beispiel(id: "kultur-roemerbad",
                 frage: "Auf dem Plan des Römerbads von Augusta Raurica siehst du einen runden Raum mit Bodenheizung. Welcher Raum ist das?",
                 passend: "Der Raum zum Schwitzen", andere: "Der Raum zum Kaltbaden",
                 tipp: "Welcher Baderaum kam ohne Bodenheizung aus?",
                 grund: "Das Kaltbad hatte keine Bodenheizung. Der runde, beheizte Raum war zum Schwitzen da."),
        Beispiel(id: "kultur-landessprachen",
                 frage: "Rita spricht zu Hause Portugiesisch und in der Schule Italienisch. Welche der beiden Sprachen ist eine Schweizer Landessprache?",
                 passend: "Italienisch", andere: "Portugiesisch",
                 tipp: "Gehe im Kopf die vier Landessprachen durch.",
                 grund: "In der Schweiz sprechen Menschen auch Portugiesisch. Zu den vier Landessprachen gehört Italienisch."),
        Beispiel(id: "kultur-mundart",
                 frage: "Zwei Kinder aus demselben Tal sprechen unterschiedlich Schweizerdeutsch. Wie kann das sein?",
                 passend: "In einem Tal kann es mehrere Dialekte geben.", andere: "Pro Tal gibt es genau einen Dialekt.",
                 tipp: "Müssen alle Menschen einer Gegend gleich sprechen?",
                 grund: "Auch innerhalb einer Gegend können sich Dialekte unterscheiden. Beide Kinder sprechen Schweizerdeutsch."),
        Beispiel(id: "kultur-biel",
                 frage: "Auf Mias Zugbillett steht als Ziel Bienne. Die deutsche Ansage nennt als nächsten Halt Biel. Was passt?",
                 passend: "Mia steigt beim Halt Biel aus.", andere: "Mia fährt zu einer anderen Stadt weiter.",
                 tipp: "Wie heisst Biel auf Französisch?",
                 grund: "Bienne ist der französische Name von Biel. Mia erreicht ihr Ziel beim Halt Biel."),
        Beispiel(id: "kultur-alphorn",
                 frage: "Eine Werkstatt hat keine krumm gewachsene Tanne. Kann sie trotzdem ein gebogenes Alphorn bauen?",
                 passend: "Ja, sie kann Holzstücke zusammenleimen.", andere: "Nein, sie braucht einen gebogenen Stamm.",
                 tipp: "Muss das Holz für die Röhre aus einem Stück bestehen?",
                 grund: "Die Form stammt von einer krummen Tanne. Heute lässt sie sich aus mehreren Holzstücken herstellen."),
        Beispiel(id: "kultur-jodel",
                 frage: "Eine Aufnahme beginnt mit einer Strophe voller Wörter. Danach hörst du Jodelsilben. Was passt dazu?",
                 passend: "Ein Jodellied mit zwei Teilen", andere: "Ein Naturjodel ohne Liedtext",
                 tipp: "Hör auf den Anfang. Werden dort Wörter gesungen?",
                 grund: "Beim Naturjodel hörst du nur Jodelsilben. Die Strophe mit Wörtern gehört hier zum Jodellied."),
        Beispiel(id: "kultur-kuhglocke",
                 frage: "Eine Bäuerin hört ihre Kuh auf der dunklen Weide. Wie hilft ihr die verzierte Glocke beim Suchen?",
                 passend: "Sie folgt dem Klang der Glocke.", andere: "Sie folgt den Bildern auf der Glocke.",
                 tipp: "Was nimmt die Bäuerin auch im Dunkeln wahr?",
                 grund: "Die Bilder sind im Dunkeln schwer zu sehen. Der Klang verrät die Richtung der Kuh."),
        Beispiel(id: "kultur-bildausschnitt",
                 frage: "Ein Foto zeigt nur die linke Hälfte eines Fussballtors. Dort siehst du keinen Ball. Was weisst du sicher?",
                 passend: "Im sichtbaren Teil ist kein Ball zu sehen.", andere: "Im ganzen Tor liegt kein Ball.",
                 tipp: "Welche Hälfte fehlt auf dem Foto?",
                 grund: "Die rechte Hälfte fehlt. Dort könnte ein Ball liegen, auch wenn du ihn links nicht siehst."),
        Beispiel(id: "kultur-klickkoeder",
                 frage: "Welcher Titel zum Sporttag macht neugierig, indem er den Namen der Siegerin verschweigt?",
                 passend: "Du ahnst nie, wer das Rennen gewann!", andere: "Mila gewinnt das Rennen am Sporttag!",
                 tipp: "Bei welchem Titel musst du für den Namen weiterlesen?",
                 grund: "Der Titel mit Mila nennt die Siegerin schon. Der andere lässt ihren Namen offen und lockt so zum Anklicken."),
        Beispiel(id: "kultur-fakt",
                 frage: "Die Klasse misst die Länge eines Lieds mit der Stoppuhr. Die Uhr zeigt drei Minuten. Welche Aussage ist belegt?",
                 passend: "Das Lied dauert drei Minuten.", andere: "Das Lied dauert viel zu lange.",
                 tipp: "Was kann eine Stoppuhr messen?",
                 grund: "Die Uhr belegt die Dauer von drei Minuten. Ob dir das zu lange ist, bleibt deine Meinung."),
        Beispiel(id: "technik-hebel",
                 frage: "An einer Balkenwaage hängen zwei gleich schwere Beutel gleich weit vom Drehpunkt. Du schiebst den linken zur Mitte. Welcher sinkt?",
                 passend: "Der rechte Beutel", andere: "Der linke Beutel",
                 tipp: "Vergleiche die Abstände zum Drehpunkt.",
                 grund: "Der rechte Beutel hängt weiter aussen und dreht den Balken stärker."),
        Beispiel(id: "technik-seilrolle",
                 frage: "Eine Rolle am Bühnenvorhang steigt mit dem Stoff nach oben. Was für eine Rolle ist das?",
                 passend: "Eine lose Rolle", andere: "Eine feste Rolle",
                 tipp: "Beobachte, ob die Rolle ihren Platz wechselt.",
                 grund: "Die lose Rolle steigt mit dem Vorhang. Eine feste Rolle bleibt an ihrem Platz."),
        Beispiel(id: "technik-rampe",
                 frage: "Du ziehst denselben Wagen gleichmässig auf dieselbe Bühne. Du ziehst jeweils entlang der Rampe und ohne Reibung. Bei der zweiten Rampe brauchst du halb so viel Kraft. Wie lang ist sie?",
                 passend: "Doppelt so lang wie vorher", andere: "Halb so lang wie vorher",
                 tipp: "Wie verändert sich die Kraft auf einem längeren Weg?",
                 grund: "Der Wagen gewinnt auf jedem Stück weniger Höhe. Für die halbe Zugkraft brauchst du den doppelten Weg."),
        Beispiel(id: "weltall-sonne",
                 frage: "In einem Film verschmelzen winzige Teilchen im Sonnenkern. Welche Kerne entstehen dabei?",
                 passend: "Heliumkerne", andere: "Wasserstoffkerne",
                 tipp: "Welche Kerne tun sich zusammen?",
                 grund: "Wasserstoffkerne verschmelzen zu Heliumkernen. Dabei wird Energie frei."),
        Beispiel(id: "weltall-mars",
                 frage: "Am Rad eines Marsfahrzeugs klebt rötlicher Staub. Womit hat sich das Eisen darin verbunden?",
                 passend: "Mit Sauerstoff", andere: "Mit Wasserstoff",
                 tipp: "Denk daran, wie die Rostfarbe entsteht.",
                 grund: "Eisen hat sich mit Sauerstoff verbunden. Dabei sind rötliche Stoffe entstanden."),
        Beispiel(id: "weltall-saturn",
                 frage: "Du baust ein bewegliches Modell von Saturn. Wie lässt du die verschiedenen Ringe kreisen?",
                 passend: "Unterschiedlich schnell", andere: "Genau gleich schnell",
                 tipp: "Stell dir vor, du verfolgst je ein Stück in zwei Ringen.",
                 grund: "Die Stücke in verschiedenen Ringen umkreisen Saturn unterschiedlich schnell."),
        Beispiel(id: "wetter-wind",
                 frage: "In Leas Modell strömt die Luft immer gerade zum tieferen Druck. Was kann den Wind auf der Erde ablenken?",
                 passend: "Die Drehung der Erde", andere: "Das Gewicht der Luft allein",
                 tipp: "Überlege, wie sich die Erde selbst bewegt.",
                 grund: "Die Erddrehung beeinflusst die Windrichtung. Das Gewicht der Luft erklärt den Luftdruck."),
        Beispiel(id: "wetter-prognose",
                 frage: "Eine Wetterstation liefert ungenaue Werte. Wie prüft das Team, ob kleine Abweichungen die Vorhersage verändern?",
                 passend: "Mit leicht veränderten Startwerten rechnen", andere: "Mit genau denselben Startwerten rechnen",
                 tipp: "Was muss sich zwischen den Rechnungen ändern?",
                 grund: "Erst mit verschiedenen Startwerten zeigt sich, wie stark kleine Unterschiede wirken."),
        Beispiel(id: "wetter-klima",
                 frage: "Zwei Orte sind im Durchschnitt gleich warm. Was hilft, ihr Klima genauer zu vergleichen?",
                 passend: "Die Zahl der Hitzetage in 30 Jahren", andere: "Die Temperatur gestern am Mittag",
                 tipp: "Auch seltene Hitze gehört zum Klima.",
                 grund: "Viele Jahre zeigen, wie oft es sehr heiss wird. Gestern war nur ein einzelner Tag."),
        Beispiel(id: "erde-gebirge",
                 frage: "In einem Gebirgsmodell schieben sich Gesteinsschichten übereinander. Was geschieht dort mit der Erdkruste?",
                 passend: "Sie wird dicker.", andere: "Sie wird dünner.",
                 tipp: "Stell dir zwei Bücher erst nebeneinander und dann aufeinander vor.",
                 grund: "Wo Schichten übereinanderliegen, wird die Erdkruste dicker und kann sich heben."),
        Beispiel(id: "erde-erdbeben",
                 frage: "Zwei Gesteinsblöcke hängen fest. Die Platten bewegen sich langsam weiter. Was passiert vor dem Rutschen?",
                 passend: "Die Spannung nimmt zu.", andere: "Die Spannung nimmt ab.",
                 tipp: "Die Platten bewegen sich, doch die raue Stelle hält noch fest.",
                 grund: "Solange die Blöcke festhängen, wächst die Spannung. Beim plötzlichen Rutschen wird Energie frei."),
        Beispiel(id: "erde-vulkan",
                 frage: "In einem Vulkan steigt Magma durch einen Riss auf. Welche Eigenschaft kann ihm dabei helfen?",
                 passend: "Es ist leichter als das Gestein ringsum.", andere: "Es ist schwerer als das Gestein ringsum.",
                 tipp: "Vergleiche gleich grosse Mengen Magma und festes Gestein.",
                 grund: "Magma ist oft leichter als das Gestein rundherum. Das erleichtert den Aufstieg."),
        Beispiel(id: "schweiz-foederalismus",
                 frage: "Zwei Gemeinden im selben Kanton lösen eine örtliche Aufgabe verschieden. Wie ist das möglich?",
                 passend: "Gemeinden haben eigene Aufgaben.", andere: "Alle Aufgaben liegen beim Kanton.",
                 tipp: "Denke an die drei Ebenen der Schweiz.",
                 grund: "Auch Gemeinden dürfen über eigene Aufgaben entscheiden. Darum können ihre Lösungen verschieden sein."),
        Beispiel(id: "schweiz-parlament",
                 frage: "Ein Kanton hat viel mehr Einwohner als ein anderer. In welchem Rat zählt das für die Verteilung der Sitze?",
                 passend: "Im Nationalrat", andere: "Im Ständerat",
                 tipp: "Welcher Rat vertritt die Bevölkerung?",
                 grund: "Im Nationalrat zählt die Bevölkerungszahl. Im Ständerat hat jeder Kanton einen oder zwei Sitze."),
        Beispiel(id: "schweiz-abstimmung",
                 frage: "Eine Gruppe möchte einen neuen Satz in der Bundesverfassung vorschlagen. Welcher Weg passt dazu?",
                 passend: "Eine Volksinitiative", andere: "Eine Nationalratswahl",
                 tipp: "Geht es um eine Regel oder um Personen?",
                 grund: "Mit einer Volksinitiative lässt sich eine Änderung der Verfassung vorschlagen. Bei einer Wahl bestimmt man Personen."),
        Beispiel(id: "geschichte-quelle",
                 frage: "Du möchtest wissen, wie Mia früher das Dorffest erlebt hat. Welche Quelle hilft dir eher?",
                 passend: "Mias Brief nach dem Fest", andere: "Die Einladung vor dem Fest",
                 tipp: "Wer konnte schon erzählen, wie das Fest war?",
                 grund: "Im Brief kann Mia von ihrem Erlebnis erzählen. Die Einladung zeigt, was geplant war."),
        Beispiel(id: "geschichte-verfassung",
                 frage: "Ihr spielt die Aufteilung der Macht beim Bund im Jahr 1848 nach. Zwei Gruppen spielen Parlament und Regierung. Wer fehlt?",
                 passend: "Ein Gericht", andere: "Ein Kanton",
                 tipp: "Gesucht ist eine weitere Gruppe mit einer Aufgabe beim Bund.",
                 grund: "Parlament, Regierung und Gericht erhielten verschiedene Aufgaben. Ein Kanton ist eine eigene politische Ebene."),
        Beispiel(id: "geschichte-frauenstimmrecht",
                 frage: "In einer Geschichte stimmt eine Schweizerin über eine Frage des Bundes ab. In welchem Jahr war das schon möglich?",
                 passend: "Im Jahr 1975", andere: "Im Jahr 1965",
                 tipp: "Vergleiche beide Jahre mit dem Jahr des Ja zum Frauenstimmrecht.",
                 grund: "Schweizerinnen erhielten das Stimmrecht beim Bund 1971. Das war nach 1965 und vor 1975."),
        Beispiel(id: "karte-massstab",
                 frage: "Auf einem Plan im Massstab eins zu 50 000 ist eine gerade Brücke zwei Zentimeter lang. Wie lang ist sie in Wirklichkeit?",
                 passend: "1000 Meter", andere: "500 Meter",
                 tipp: "Wie viele Meter bedeutet hier ein Zentimeter?",
                 grund: "500 Meter entsprechen einem Zentimeter. Für die ganze Brücke brauchst du zweimal so viel."),
        Beispiel(id: "karte-hoehe",
                 frage: "Eine Hütte und ein Aussichtspunkt liegen auf derselben Höhenlinie. Was weisst du über die beiden Orte?",
                 passend: "Sie liegen gleich hoch.", andere: "Sie sind gleich weit vom Gipfel entfernt.",
                 tipp: "Welche Angabe bleibt entlang einer Höhenlinie gleich?",
                 grund: "Die Linie verbindet Orte auf gleicher Höhe. Der Abstand zum Gipfel kann verschieden sein."),
        Beispiel(id: "karte-legende",
                 frage: "Auf dem Schulplan steht eine gestrichelte Linie für einen Fussweg und eine durchgezogene für eine Strasse. Welche Linie suchst du für den Fussweg zum Spielplatz?",
                 passend: "Die gestrichelte Linie", andere: "Die durchgezogene Linie",
                 tipp: "Lies beim Wort Fussweg nach, welches Zeichen danebensteht.",
                 grund: "Die durchgezogene Linie bezeichnet hier die Strasse. Der Fussweg hat kleine Lücken."),
        Beispiel(id: "kunst-collage",
                 frage: "Auf deinem Papierbild soll ein Fisch hinter einer Wasserpflanze schwimmen. Wie legst du die Teile?",
                 passend: "Ein Blatt verdeckt einen Teil des Fischs.", andere: "Der Fisch verdeckt einen Teil des Blatts.",
                 tipp: "Welches Stück soll näher bei dir sein?",
                 grund: "Verdeckt der Fisch das Blatt, wirkt er näher. Lege das Blatt über einen Teil des Fischs."),
        Beispiel(id: "kunst-farbkreis",
                 frage: "Du malst eine rote Mohnblume. Welche Farbe wählst du als Gegenfarbe im Malfarbkreis mit Rot, Gelb und Blau als Grundfarben?",
                 passend: "Grün", andere: "Orange",
                 tipp: "Gehe von Rot gerade durch die Kreismitte.",
                 grund: "In diesem Malfarbkreis liegt Grün gegenüber von Rot. Orange liegt gegenüber von Blau."),
        Beispiel(id: "kunst-hochdruck",
                 frage: "Auf einer Druckplatte stehen zwei schmale Streifen hoch. Dazwischen liegt eine tiefe Rille. Wo entsteht der rote Abdruck beim Hochdruck?",
                 passend: "An den beiden Streifen", andere: "In der Rille dazwischen",
                 tipp: "Welche Flächen berühren das Papier zuerst?",
                 grund: "Die Rille liegt tiefer und bleibt ohne Farbe. Die beiden erhöhten Streifen drucken rot."),
        Beispiel(id: "pflanzen-keimung",
                 frage: "Zwei gleiche Samen liegen gleich warm. In einem Topf ist die Erde feucht und luftig, im anderen sind alle Lücken voller Wasser. Wo bekommt der Samen leichter Sauerstoff?",
                 passend: "In der feuchten, luftigen Erde", andere: "In der völlig nassen Erde",
                 tipp: "Wo hat zwischen den Erdkrümeln noch Luft Platz?",
                 grund: "Wasser füllt die Lücken im nassen Topf. Dadurch bleibt dort weniger Luft für den Keimling."),
        Beispiel(id: "pflanzen-bestaeubung",
                 frage: "Ein Windstoss trägt Blütenstaub auf die Narbe einer passenden Blüte. Keine Biene ist zu sehen. Was ist geschehen?",
                 passend: "Die Blüte wurde bestäubt.", andere: "Die Blüte wartet noch auf Bestäubung.",
                 tipp: "Achte darauf, wo der Blütenstaub gelandet ist.",
                 grund: "Der Pollen ist auf der Narbe angekommen. Damit ist die Blüte bestäubt."),
        Beispiel(id: "pflanzen-verbreitung",
                 frage: "Zwei Löwenzahnfrüchtchen fallen aus gleicher Höhe. Eines hat sein Schirmchen verloren. Welches bleibt bei gleichem Wind länger in der Luft?",
                 passend: "Das mit dem Schirmchen", andere: "Das ohne Schirmchen",
                 tipp: "Was bremst den Fall eines Früchtchens?",
                 grund: "Ohne Schirmchen sinkt das Früchtchen schneller. Mit Schirmchen kann es der Wind länger tragen."),
        Beispiel(id: "wald-totholz",
                 frage: "Ein Käfer braucht abgestorbenes Holz zum Leben. Welcher Platz passt in deinem Waldmodell zu ihm?",
                 passend: "Ein alter abgestorbener Stamm", andere: "Eine freie Fläche ohne Holz",
                 tipp: "Suche im Modell das Material, das der Käfer braucht.",
                 grund: "Auf der freien Fläche fehlt dem Käfer das nötige Holz. Der tote Stamm bietet ihm Lebensraum."),
        Beispiel(id: "wald-pilz",
                 frage: "Eine feuchte Stelle liegt ausserhalb der Baumwurzeln. Die Fäden des Partnerpilzes reichen bis dorthin. Was kann der Baum dadurch bekommen?",
                 passend: "Wasser aus dieser Stelle", andere: "Zucker aus dieser Stelle",
                 tipp: "Was nehmen die Pilzfäden aus dem Boden auf?",
                 grund: "Die Fäden können Wasser zum Baum bringen. Den Zucker erhält der Pilz vom Baum."),
        Beispiel(id: "wald-laub",
                 frage: "Unter einem Laubhaufen findest du Asseln und viele kleine Blattstücke. Wie können die Asseln dazu beigetragen haben?",
                 passend: "Sie haben die Blätter zerkleinert.", andere: "Sie haben die Blattstücke zusammengefügt.",
                 tipp: "Wie werden aus einem ganzen Blatt kleine Reste?",
                 grund: "Asseln helfen beim Zerkleinern. Pilze und Bakterien bauen die Reste weiter ab."),
        Beispiel(id: "tierwelt-igel",
                 frage: "Im Herbst hat ein Igel Fett angesammelt. Wie verändert sich dieser Vorrat während des Winterschlafs?",
                 passend: "Er wird langsam kleiner.", andere: "Er bleibt gleich gross.",
                 tipp: "Auch im Schlaf arbeitet der Körper des Igels weiter.",
                 grund: "Der Igel spart Energie, braucht aber weiterhin etwas davon. Diese Energie liefert sein Fettvorrat."),
        Beispiel(id: "tierwelt-schneehase",
                 frage: "Im Herbst werden die Tage kürzer. Auf der Alp liegt noch kein Schnee. Kann das Fell eines Schneehasen schon heller werden?",
                 passend: "Ja, die kürzeren Tage geben das Signal.", andere: "Nein, erst der erste Schnee gibt das Signal.",
                 tipp: "Was verändert sich im Herbst auch ohne Schneefall?",
                 grund: "Die Tageslänge löst den Fellwechsel aus. Deshalb kann der Hase schon vor dem ersten Schnee heller werden."),
        Beispiel(id: "tierwelt-storch",
                 frage: "An zwei Orten ist es gleich kalt. An einem findet der Weissstorch genug Futter, am anderen kaum etwas. Wo kann er eher überwintern?",
                 passend: "Am Ort mit genügend Futter", andere: "Am Ort mit wenig Futter",
                 tipp: "Was wird für den Storch knapp, wenn Schnee die Wiesen bedeckt?",
                 grund: "Wenn Schnee die Nahrung knapp macht, kann der Storch an einen Ort mit mehr erreichbarem Futter ausweichen."),
        Beispiel(id: "stoffe-papier",
                 frage: "Eine Fabrik stellt gleich viel Papier wie bisher her. Diesmal verwendet sie mehr Fasern aus Altpapier. Was ändert sich beim Holzbedarf?",
                 passend: "Sie braucht weniger frisches Holz.", andere: "Sie braucht mehr frisches Holz.",
                 tipp: "Welche Fasern können die gesammelten Papierfasern ersetzen?",
                 grund: "Die alten Fasern ersetzen einen Teil der frischen Holzfasern. Für gleich viel Papier genügt dann weniger Holz."),
        Beispiel(id: "stoffe-glas",
                 frage: "In einer Glasfabrik liegen farblose, braune und grüne Scherben gemischt vor. Welche neuen Flaschen lassen sich aus dieser Mischung herstellen?",
                 passend: "Grüne Glasflaschen", andere: "Farblose Glasflaschen",
                 tipp: "Welche Glassorte kann auch andere Farben aufnehmen?",
                 grund: "Die farbigen Scherben stören bei farblosem Glas. Die Mischung eignet sich für Grünglas."),
        Beispiel(id: "stoffe-mehrweg",
                 frage: "Ein Betrieb wäscht leere Saftflaschen und füllt sie wieder. Ein anderer schmilzt die Flaschen ein und formt neue. Wo bleibt dieselbe Flasche erhalten?",
                 passend: "Beim Waschen und Wiederfüllen", andere: "Beim Einschmelzen und Formen",
                 tipp: "Verfolge eine einzelne Flasche mit ihrer Form.",
                 grund: "Beim Einschmelzen geht die alte Form verloren. Beim Waschen und Wiederfüllen bleibt die Flasche ganz.")
    ]
}
