/// Freiwillige Angaben nach dem eigenen Vergleich. Eine geöffnete Lösung,
/// ein Entwurf oder ein Besuch der Seite ist kein Eintrag.
public struct Lektionsheft: Equatable, Sendable {
    public enum Angabe: String, CaseIterable, Sendable, Codable {
        case erklären, schritt, beispiel, ausprobieren

        public var text: String {
            switch self {
            case .erklären: "Ich kann meinen Weg erklären."
            case .schritt: "Ich brauche noch einen Schritt."
            case .beispiel: "Ich bin unsicher."
            case .ausprobieren: "Ich habe nur verglichen."
            }
        }
        public var einstieg: Lernseite.Teil {
            switch self {
            case .erklären, .ausprobieren: .selbst
            case .schritt: .mitmachen
            case .beispiel: .verstehen
            }
        }
        public var vorschlag: String {
            switch self {
            case .erklären: "Versuche die Aufgabe nach einer Pause noch einmal. Erkläre dabei deinen Weg."
            case .schritt: "Beginne mit «Mitmachen». Du kannst den Tipp und dann einen Schritt aufdecken."
            case .beispiel: "Schau dir in «Verstehen» zuerst das Beispiel an. Erkläre den Anfang in eigenen Worten."
            case .ausprobieren: "Starte bei «Selbst probieren». Halte deine Idee fest, bevor du wieder vergleichst."
            }
        }
        public var tage: Int { self == .erklären ? 3 : 1 }
    }

    public struct Eintrag: Sendable, Equatable, Identifiable {
        public let id: Int
        public let kanton: Reisekanton
        public let lektion: Lernlektion
        public let angabe: Angabe
        public let hilfen: Int
        public let zeit: Int64
        fileprivate let epoche: Int
        fileprivate let ab: Int64?

        public var hilfetext: String {
            switch hilfen {
            case 0: "Kein Tipp im Teil «Mitmachen» war bei diesem Besuch bis zu dieser Angabe geöffnet."
            case 1: "Bei diesem Besuch war im Teil «Mitmachen» der Tipp geöffnet."
            case 2: "Bei diesem Besuch waren im Teil «Mitmachen» der Tipp und ein Schritt geöffnet."
            default: "Bei diesem Besuch waren im Teil «Mitmachen» Tipp, Schritt und Lösungsweg geöffnet."
            }
        }

        public var bericht: String {
            ["\(kanton.rawValue) · \(lektion.stufe). Klasse · \(lektion.fach.titel) · \(lektion.titel)",
             "Eigene Angabe · " + angabe.text, hilfetext,
             "Weitere Hilfen sind unbekannt. Die App hat den eigenen Weg nicht geprüft."].joined(separator: "\n")
        }
    }

    public struct Vorschlag: Sendable, Equatable, Identifiable {
        public let eintrag: Eintrag
        public var id: String { eintrag.lektion.id }
        public let termin: Int64?
        public let fällig: Bool
        public var einstiegstext: String {
            if eintrag.angabe == .erklären && (fällig || termin == nil) {
                return "Probiere die Aufgabe erneut. Erkläre dabei deinen Weg."
            }
            return eintrag.angabe.vorschlag
        }
        public var text: String {
            if termin == nil { return "Zeitpunkt unklar. Du kannst jederzeit üben." }
            return fällig ? "Deine Wiederholung ist jetzt dran." : "Du kannst auch schon vor dem Termin üben."
        }
    }

    private struct Schlüssel: Hashable, Sendable {
        let kanton: Reisekanton
        let id: String
    }
    private static let katalog: [Schlüssel: Lernlektion] = {
        var buch = [Schlüssel: Lernlektion]()
        for ort in Reisekanton.allCases {
            for klasse in 1...6 {
                for fach in ort.fächer(stufe: klasse) {
                    for l in Lernmaterial.fachthemen(fach: fach, stufe: klasse, kanton: ort) {
                        buch[Schlüssel(kanton: ort, id: l.id)] = l
                    }
                }
            }
        }
        return buch
    }()

    private var letzte = [Schlüssel: Int]()
    private var epoche = 0
    private var zuletzt: Int64 = 0
    public private(set) var einträge = [Eintrag]()
    public var revision: Int { einträge.count }

    public func aktiv(_ lektion: Lernlektion, kanton: Reisekanton, klasse: Int) -> Bool {
        lektion.stufe == klasse && Self.katalog[Schlüssel(kanton: kanton, id: lektion.id)] == lektion
    }

    public func letzter(_ kanton: Reisekanton, _ id: String) -> Eintrag? {
        letzte[Schlüssel(kanton: kanton, id: id)].map { einträge[$0] }
    }

    public func wiedereinstieg(_ lektion: Lernlektion, kanton: Reisekanton, klasse: Int) -> Eintrag? {
        guard aktiv(lektion, kanton: kanton, klasse: klasse),
              let e = letzter(kanton, lektion.id), e.lektion == lektion else { return nil }
        return e
    }

    mutating func gerätezeit(_ zeit: Int64) {
        if zeit == 0 || zeit < zuletzt { epoche += 1 }
        zuletzt = zeit
    }

    mutating func übernehmen(_ angabe: Angabe, _ id: String, _ hilfen: Int, ort: Reisekanton, klasse: Int,
                             stand: Int, zeit: Int64) -> Bool {
        let key = Schlüssel(kanton: ort, id: id)
        guard stand == revision, (0...3).contains(hilfen), let l = Self.katalog[key],
              l.stufe == klasse else { return false }
        let abschnitt = zeit == 0 || zeit < zuletzt ? epoche + 1 : epoche
        let ziel = zeit + Int64(angabe.tage) * 86_400
        var ab: Int64? = zeit > 0 && zeit >= zuletzt && ziel <= 253_402_300_799 ? ziel : nil
        // Freiwilliges Vergleichen soll eine bevorstehende Erinnerung nie
        // nach hinten verlegen. Es gibt keine Hochstufung durch Wiederholen.
        if let vor = letzter(ort, id), vor.epoche == abschnitt,
           let termin = vor.ab, zeit < termin {
            ab = min(termin, ab ?? termin)
        }
        letzte[key] = revision
        einträge.append(Eintrag(id: revision, kanton: ort, lektion: l, angabe: angabe, hilfen: hilfen,
                               zeit: zeit, epoche: abschnitt, ab: ab))
        return true
    }

    public func plan(_ ort: Reisekanton, _ klasse: Int, jetzt: Int64) -> [Vorschlag] {
        let zeitKlar = (1...253_402_300_799).contains(jetzt) && jetzt >= zuletzt
        let auswahl = letzte.values.compactMap { nr -> Vorschlag? in
            let e = einträge[nr]
            guard e.kanton == ort, e.lektion.stufe == klasse else { return nil }
            let ab = zeitKlar && e.epoche == epoche ? e.ab : nil
            return Vorschlag(eintrag: e, termin: ab, fällig: ab.map { $0 <= jetzt } ?? false)
        }
        return auswahl.sorted { a, b in
            if a.fällig != b.fällig { return a.fällig }
            if let links = a.termin, let rechts = b.termin, links != rechts { return links < rechts }
            if (a.termin == nil) != (b.termin == nil) { return a.termin == nil }
            return a.eintrag.id > b.eintrag.id
        }
    }
}

extension Lektionsheft {
    public static let speicherhinweis = "Im Heft und im Bericht für Erwachsene stehen deine Angabe und die geöffneten Tipps zur Hauptaufgabe bei «Mitmachen». Dein Entwurf und die Übung «Stimmt das?» bleiben auf dieser Seite. Es gibt keine Note."

    public static func ansage(_ wahl: Angabe?) -> String {
        if let wahl {
            return "Du hast gewählt. " + wahl.text + " " + wahl.vorschlag + " " + speicherhinweis
                + " Möchtest du die Angabe ins Heft eintragen?"
        }
        return "Wie ging es dir beim Vergleichen? Du darfst diesen Schritt auslassen. "
            + Angabe.allCases.map(\.text).joined(separator: " ")
    }
}

/// Lokale Übung in der Lektion. Eine Wahl ist erst nach dem Prüfen
/// verbindlich. Die offene Anschlussfrage wird ausschliesslich verglichen.
public struct Aussageprobe: Equatable, Sendable {
    public let id: String
    public let aussage: String
    public let kurzfrage: String
    private let stimmt: Bool
    private let hilfe, begründung, auftrag, muster: String
    public private(set) var wahl: Bool?
    public private(set) var tippOffen = false
    public private(set) var geprüft = false
    public private(set) var verglichen = false

    public var tipp: String? { tippOffen ? hilfe : nil }
    public var passend: Bool? { geprüft ? wahl.map { $0 == stimmt } : nil }
    public var rückmeldung: String? {
        guard let passend else { return nil }
        let status = passend ? "Deine Wahl passt." : "Deine Wahl passt noch nicht."
        let spur = tippOffen ? " Der Tipp war geöffnet." : ""
        return status + spur + (stimmt ? " Die Aussage stimmt. " : " Die Aussage stimmt nicht. ") + begründung
    }
    public var folge: String? { geprüft ? auftrag : nil }
    public var beispiel: String? { verglichen ? muster : nil }

    public mutating func wählen(_ wert: Bool) { if !geprüft { wahl = wert } }
    public mutating func helfen() { if !geprüft { tippOffen = true } }
    public mutating func prüfen() { if wahl != nil { geprüft = true } }
    public mutating func vergleichen() { if geprüft { verglichen.toggle() } }

    public static func für(_ l: Lernlektion) -> Self? {
        guard let fall = katalog[l.id] else { return nil }
        let name = l.fach == .mathematik && l.id.hasPrefix("ma-") ? "ma" : l.fach.rawValue
        return l.id.hasPrefix(name + "-" + String(l.stufe) + "-") ? fall : nil
    }

    static let katalog: [String: Self] = {
        var liste = [String: Self]()
        for zeile in inhalt.split(whereSeparator: \.isNewline) {
            let f = zeile.split(separator: "|", omittingEmptySubsequences: false).map(String.init)
            guard f.count == 8, !f.contains(""), ["0","1"].contains(f[1]), liste[f[0]] == nil else { return [:] }
            liste[f[0]] = Self(id: f[0], aussage: f[2], kurzfrage: f[7], stimmt: f[1] == "1",
                               hilfe: f[3], begründung: f[4], auftrag: f[5], muster: f[6])
        }
        return liste
    }()

    private static let inhalt = #"""
    nmg-4-vergleich-v2|0|Lina vergleicht zwei Papiersorten. Für jede Sorte nimmt sie eine andere Menge Wasser. So kann sie sicher sagen, welche Sorte mehr Wasser aufnimmt.|Was hat sich ausser dem Papier noch geändert?|Auch die Wassermenge ist verschieden. Der Unterschied kann am Papier oder an der Wassermenge liegen.|Wie würdest du mit gleich grossen Papierstücken von vorn anfangen?|Ich nehme gleich viel Wasser, lasse beide Stücke gleich lange darin und vergleiche die aufgenommene Menge.|Wie teste ich, welches Papier mehr Wasser aufnimmt?
    informatik-1-muster-v2|1|Mein Stempel druckt Stern, Kreis, Kreis. Nach zwei Abdrücken kommt beim nächsten Abdruck zuerst ein Stern.|Zeige mit dem Finger, wo ein Abdruck endet.|Jeder Abdruck beginnt mit dem Stern. Auch die beiden Kreise gehören dazu.|Ein anderer Stempel druckt Herz, Stern. Was steht an vierter Stelle?|Herz, Stern, Herz, Stern. Der vierte Platz gehört dem Stern.|Welches Zeichen kommt nach zwei Stempelabdrücken?
    informatik-3-quelle-v2|0|Eine Werbung für einen Stift sagt «Unser Stift schreibt am längsten». Das allein beweist, dass er länger schreibt als alle anderen.|Wer möchte dir den Stift verkaufen?|Die Werbung nennt eine Behauptung. Für den Vergleich fehlen Messungen an den Stiften unter denselben Bedingungen.|Was müsste ein Testbericht dazu zeigen?|Zum Beispiel die Länge der geschriebenen Linien bei gleichem Druck und gleichem Papier für alle verglichenen Stifte.|Beweist eine Werbung, welcher Stift am längsten schreibt?
    informatik-4-pixel-v2|1|Bei 1 male ich aus, bei 0 lasse ich frei. In der Reihe 0 1 0 1 1 sind der zweite, vierte und fünfte Platz farbig.|Gehe von links aus Ziffer für Ziffer weiter.|Drei Einsen stehen an diesen drei Stellen. Die Nullen auf Platz eins und drei bleiben frei.|Welche Reihe färbt nur die beiden äusseren von vier Feldern?|1 0 0 1. Die beiden mittleren Felder bleiben frei.|Welche Kästchen male ich bei 0 1 0 1 1 aus?
    musik-1-paar-v2|0|Ich klatsche, bin still, klatsche und klatsche. Das sind nur drei Plätze, weil die Pause nicht zählt.|Tippe auch dann weiter, wenn du nichts hörst.|Die Pause hat den zweiten Platz. Du hörst drei Klatscher in vier gleich langen Schlägen.|Klatsche zweimal und zeige dann zweimal die offene Hand. Auf welchen Plätzen ist es still?|Beim dritten und vierten Schlag ist es still. Der Puls läuft weiter.|Zählt eine Pause beim Klatschen mit?
    musik-5-begriffe-v2|0|Punktmitte bedeutet Tonanfang, Grösse bedeutet Lautstärke. Grössere Punkte mit gleicher Mitte lassen die Töne früher beginnen.|Was zeigt der Abstand der Punkte?|Die Grösse steht hier für die Lautstärke. Bei gleichen Abständen bleibt die Zeit zwischen zwei Tonanfängen gleich.|Wie zeichnest du gleich laute Töne, die immer rascher aufeinanderfolgen?|Ich lasse die Punkte gleich gross und mache die Abstände immer kleiner.|Beginnt ein Ton früher, wenn der Punkt grösser wird?
    musik-6-tempozahl-v2|1|Ich erhöhe das Tempo von 60 auf 120 Schläge pro Minute. Vier volle Schläge dauern jetzt halb so lange.|Wie viele Schläge passen bei jedem Tempo in eine Sekunde?|Bei 60 dauert ein Schlag eine Sekunde. Bei 120 sind es zwei Schläge pro Sekunde. Vier volle Schläge dauern also zwei statt vier Sekunden.|Wie lange dauern sechs volle Schläge bei 120 Schlägen pro Minute?|Drei Sekunden. Ich teile sechs Schläge durch zwei Schläge pro Sekunde.|Was passiert beim Wechsel von 60 auf 120 Schläge pro Minute?
    musik-6-aufnahme-v2|0|Meine Melodie hat Pausen zwischen den Tönen. Ich beginne jeden Ton zur gleichen Zeit wie zuvor und höre früher auf. Die Pausen bleiben gleich lang.|Zeichne die Töne als Balken mit gleichem Anfang und kürzerem Ende.|Bis zum nächsten Ton bleibt mehr Zeit ohne Klang. Die Lücken wachsen, obwohl die Tonanfänge gleich bleiben.|Wie kannst du eine Lücke verkürzen, ohne den nächsten Ton früher anzufangen?|Ich halte den vorigen Ton länger und lasse seinen Anfang am gleichen Platz.|Was passiert mit den Pausen, wenn ich die Töne kürzer spiele?
    gestalten-2-bildteil-v2|1|Ich verschiebe einen hellen Stern von links nach rechts. Seine Farbe kann gleich bleiben. Trotzdem hat sich mein Bild verändert.|Zeige mit dem Finger, wo der Stern zuerst war und wo er jetzt ist.|Die Lage ist anders. Man kann den Stern verschieben, ohne eine neue Farbe zu nehmen.|Wie veränderst du die Lage einer Sonne, ohne sie grösser zu machen?|Ich lege dieselbe Papiersonne einmal oben und einmal unten auf mein Bild.|Ändert sich mein Bild, wenn ich den Stern verschiebe?
    gestalten-6-perspektive-v2|1|Auf einem Bild verdeckt der rote Koffer einen Teil des blauen. Die sichtbare Kante des roten Koffers ist ein Hinweis, dass er vorne steht.|Welche Kante lässt sich ohne Unterbrechung verfolgen?|Der rote Koffer unterbricht den Umriss des blauen. Die Überdeckung zeigt, wie die beiden im Bild hintereinander angeordnet sind.|Wie stellst du mit zwei Papierformen die umgekehrte Reihenfolge dar?|Ich lege die blaue Form so auf die rote, dass jetzt die blaue Kante durchgehend sichtbar ist.|Welcher Koffer steht im Bild vorne?
    gestalten-6-beleg-v2|0|«Mein Plakat gefällt mir besser» zeigt schon genau, welche Stelle ich wie verändert habe.|Kann eine andere Person die Änderung mit diesem Satz finden?|Der Satz nennt eine Meinung. Es fehlt, was wo vorher zu sehen war und was sich verändert hat.|Wie kannst du eine Veränderung an einer Überschrift beschreiben?|Vorher war die Schrift hellgrau auf Weiss. Jetzt ist sie dunkelblau auf Weiss. Die Buchstaben heben sich stärker ab.|Wie belege ich die Änderung auf meinem Plakat?
    technik-3-messen-v2|0|Mein Papierstreifen ist 21 Zentimeter lang. Ich klebe die Enden 3 Zentimeter übereinander. Einmal um die Schlaufe sind es noch 21 Zentimeter.|Wie oft zählst du die Stelle, an der beide Enden aufeinanderliegen?|Drei Zentimeter liegen doppelt. Beim Umlaufen zählen sie nur einmal. Es bleiben 18 Zentimeter.|Du brauchst 20 Zentimeter Umfang und 2 Zentimeter Überlappung. Wie lang soll der Streifen sein?|22 Zentimeter. Die beiden zusätzlichen Zentimeter brauche ich für die Verbindung.|Wie lang ist die Schlaufe aus einem Streifen von 21 cm?
    technik-3-modell-v2|1|Zwei gleiche Papierbrücken, gleicher Abstand, gleiche Last in der Mitte. Falte ich bei einer die Ränder hoch, kann ich den Durchhang vergleichen.|Was ändert sich zwischen den beiden Brücken?|Die Form verändert sich. Papier, Abstand und Last bleiben gleich. So lässt sich die Durchbiegung vergleichen.|Was würdest du bei jeder Brücke beobachten?|Ich schaue, wie tief sich die Mitte unter derselben Last nach unten biegt.|Wie vergleiche ich zwei Papierbrücken?
    technik-5-muster-v2|0|Der Pfeil der Schablone muss nach oben zeigen. Ich darf sie um eine halbe Drehung drehen, weil der Umriss gleich bleibt.|Verfolge die Pfeilspitze bei einer halben Drehung.|Nach einer halben Drehung zeigt der Pfeil nach unten. Das widerspricht der vereinbarten Richtung.|Wie kannst du die Schablone an eine andere Stelle bringen, ohne die Richtung zu wechseln?|Ich verschiebe sie gerade oder seitlich. Ich lasse den Pfeil nach oben zeigen.|Darf ich die Schablone auf dem Stoff umdrehen?
    technik-5-massstab-v2|1|Am Kartonmodell sehe ich, ob die Klappe aufgeht. Wie schwer die fertige Holzkiste beladen werden darf, bleibt offen.|Welche Eigenschaft kannst du direkt am Modell sehen?|Der Weg der Klappe ist sichtbar. Holz und Karton können sich unter Last verschieden verhalten.|Was könntest du an einem kleinen Modell einer Schublade prüfen?|Ich kann schauen, ob beim Öffnen der Griff an eine andere Schublade stösst.|Was kann ich am Kartonmodell einer Holzkiste testen?
    technik-6-verbrauch-v2|0|Drei Streifen von je 20 cm überlappen an jeder Verbindung um 2 cm. Das fertige Band ist 58 cm lang.|Zeichne die drei Streifen hintereinander und markiere jede Verbindung.|Zwischen den drei Streifen gibt es zwei Verbindungen. Aus 60 Zentimetern werden 56 Zentimeter.|Wie lang wird das Band aus vier solchen Streifen mit denselben Überlappungen?|Vier Streifen ergeben 80 Zentimeter. Drei Verbindungen kosten zusammen 6 Zentimeter. Das Band wird 74 Zentimeter lang.|Wie lang wird ein Band aus drei Streifen mit Überlappung?
    sport-1-richtung-v2|1|Zeichne Ball, Stein und Tor in einer Reihe. Der Stein liegt genau zwischen Ball und Tor. Der gerade Weg zum Tor ist versperrt.|Fahre mit dem Finger gerade vom Ball zum Tor.|Dein Finger trifft den Stein, bevor er beim Tor ist.|Wohin kannst du den Stein auf dem Plan schieben, damit der Weg frei wird?|Ich schiebe ihn neben den Weg. Zwischen Ball und Tor liegt nun nichts mehr.|Was versperrt den geraden Weg vom Ball zum Tor?
    sport-1-punkte-v2|0|Ein Punkt zählt nur, wenn der ganze Ball im Kreis liegt. Mein Ball liegt halb im Kreis. Ich bekomme einen Punkt.|Schau auch auf die andere Hälfte.|Ein Teil des Balls liegt ausserhalb. Für einen Punkt müsste der ganze Ball im Kreis liegen.|Ein zweiter Ball liegt ganz im Kreis. Wie viele Punkte gibt es für beide zusammen?|Einen Punkt. Nur der zweite Ball liegt ganz im Kreis.|Gibt es einen Punkt, wenn nur der halbe Ball im Kreis liegt?
    sport-2-wechsel-v2|1|Mia zeigt vor. Sam macht nach. Nur beim Klatschen tauschen die beiden. Nach zweimal Klatschen zeigt wieder Mia vor.|Tausche nach jedem Klatschen die Rollen.|Nach dem ersten Klatschen zeigt Sam vor. Nach dem zweiten ist Mia wieder dran.|Wer zeigt nach einem weiteren Klatschen vor?|Sam zeigt vor und Mia macht nach.|Wer zeigt nach zweimal Klatschen vor?
    sport-3-staffel-v2|0|Den Staffelstab dürfen wir nur im blauen Feld übergeben. Wir geben ihn schon vor dem Feld weiter. Das passt zur Regel.|Zeichne den Laufweg als Pfeil und markiere darauf den Anfang des blauen Feldes.|Die Übergabe ist zu früh. Beim Weiterreichen soll der Stab schon im blauen Feld sein.|Zeichne ein blaues Feld und markiere darin eine gültige Übergabestelle.|Ich setze mein Kreuz in die Mitte des Feldes. Dort darf der Stab wechseln.|Darf ich den Staffelstab vor dem blauen Feld übergeben?
    sport-3-bogen-v2|1|Vor mir steht ein Baum, rechts ein Brunnen. Auf dem Plan ist der Baum vor meinem Standort und der Brunnen rechts. Beides passt.|Prüfe zuerst vorne und dann rechts.|Beide Orte liegen auf der erwarteten Seite. So kann ich den Plan ausrichten.|Was wäre nach einer halben Drehung deines Körpers links von dir?|Der Brunnen. Was eben noch rechts war, liegt nach der halben Drehung links.|Wie richte ich den Plan mit Baum und Brunnen aus?
    sport-4-beobachtung-v2|0|Ich tanze zwei gleiche Schritte vorwärts. Ersetze ich den zweiten durch einen gleich grossen Schritt zurück, bleibt mein Endpunkt gleich.|Zeichne die zweite Folge mit zwei gleich langen Pfeilen.|In der zweiten Folge komme ich an den Start zurück. In der ersten ende ich zwei Schritte davor.|Wie könntest du bei der ersten Folge nur die Höhe verändern und am selben Punkt enden?|Ich zeichne beide Schritte wieder vorwärts und markiere für den zweiten Schritt eine tiefere Körperhaltung.|Wo lande ich nach einem Schritt vor und einem zurück?
    sport-5-rhythmus-v2|1|Ich kann bei vier gleich langen Schlägen den dritten lauter spielen und trotzdem im selben Tempo bleiben.|Achte getrennt auf Abstände und Lautstärke.|Der Akzent hebt den dritten Schlag hervor. Die Zeit zwischen den Schlägen ändert sich dadurch nicht.|Wie könntest du auf einem Plan einen Akzent auf dem zweiten Schlag zeigen?|Ich zeichne vier Punkte im gleichen Abstand und mache den zweiten grösser.|Kann ich den dritten Schlag betonen und das Tempo halten?
    sport-6-teilung-v2|0|Die Zonen 1 bis 5 liegen in einer Reihe. Ein Pass darf keine gedeckte Zone kreuzen. Nur Zone 3 ist gedeckt. Ich darf von 1 direkt nach 5 passen.|Verfolge den Weg durch jede Zone.|Der Pass kreuzt die gedeckte Zone 3. Das freie Ziel allein genügt nicht.|Welche freie Zone vor der Deckung kannst du von Zone 1 aus erreichen?|Zone 2. Bis dorthin liegt keine Deckung auf dem Weg.|Darf ich über eine gedeckte Zone passen?
    sport-6-plan-v2|1|Ein Pass ist nur erlaubt, wenn Weg und Ziel frei sind. Vorne ist der Weg gedeckt. Nach der Drehung ist rechts beides frei. Ich darf rechts passen.|Prüfe für jede Richtung Weg und Ziel.|Vorne ist eine Deckung im Weg. Zur Seite sind nach der Drehung beide Bedingungen erfüllt.|Was ändert sich, wenn nun auch das Ziel rechts gedeckt wird?|Beide beschriebenen Pässe sind gesperrt. Ich suche eine weitere freie Möglichkeit.|Wohin darf ich nach der Drehung passen?
    deutsch-1-reim-v1|0|«Haus» und «Hand» reimen sich, weil sie beide mit H anfangen.|Höre bei beiden Wörtern auf das Ende.|«Haus» endet auf «aus». Bei «Hand» klingt das Ende anders.|Welches Wort reimt sich auf «Haus», Maus oder Hut?|Maus. Bei Haus und Maus klingt das Ende gleich.|Reimen sich Haus und Hand?
    deutsch-3-wortbau-v1|1|Eine «Gartentür» ist eine Art Tür. Das letzte Wort sagt, was für ein Ding es ist.|Trenne «Garten» und «Tür».|Die Tür ist das Grundwort. Das Wort davor verrät, zu welchem Ort die Tür gehört.|Was ist ein «Türgriff» und woran erkennst du es?|Es ist ein Griff. Das Grundwort «Griff» steht am Ende.|Was sagt die Tür in Gartentür?
    englisch-4-lage-v1|0|«The bag is under the desk.» Die Tasche liegt auf dem Tisch.|Welches englische Wort beschreibt die Lage?|«Under» heisst «unter». Die Tasche liegt unter dem Tisch.|Wie sagst du auf Englisch, dass die Tasche auf dem Tisch liegt?|«The bag is on the desk.» Hier steht «on» für «auf».|Was heisst the bag is under the desk?
    englisch-5-uhr-v1|1|«Half past six» am Morgen bedeutet halb sieben.|Von welcher vollen Stunde ist eine halbe Stunde vergangen?|Seit sechs Uhr sind dreissig Minuten vergangen. Das ist halb sieben.|Wie sagst du «halb neun» auf Englisch?|«Half past eight». Die volle Stunde davor ist acht.|Ist half past six am Morgen halb sieben?
    franzoesisch-4-ort-v1|1|«Le sac est sous la table.» Die Tasche ist unter dem Tisch.|Achte auf das Wort direkt vor «la table».|«Sous» bezeichnet die Lage unter etwas.|Wie sagst du auf Französisch, dass die Tasche auf dem Tisch ist?|«Le sac est sur la table.» Hier bedeutet «sur» auf dem Tisch.|Was bedeutet le sac est sous la table?
    franzoesisch-6-verneinung-v1|0|«Le train ne part pas ce soir.» Der Zug fährt heute Abend ab.|Suche die beiden kleinen Wörter um «part».|«Ne» und «pas» verneinen das Verb. Der Zug fährt heute Abend nicht ab.|Wie lautet der französische Satz, wenn der Zug doch abfährt?|«Le train part ce soir.» Die beiden Wörter für die Verneinung fallen weg.|Fährt der Zug bei le train ne part pas ce soir heute Abend ab?
    nmg-3-schatten-v1|1|Eine Lampe leuchtet von links auf einen undurchsichtigen Würfel. Auf einem Schirm rechts dahinter ist ein Schatten möglich.|Wo trifft das Licht auf den Würfel?|Der Würfel hält einen Teil des Lichts auf. Hinter ihm erreicht weniger Licht den Schirm.|Wie verschiebst du den Schatten auf die andere Seite des Würfels?|Ich stelle die Lampe rechts und den Schirm links vom Würfel auf.|Wo ist der Schatten, wenn die Lampe von links scheint?
    gestalten-2-mischung-v1|0|Ich mische in dieselbe blaue Deckfarbe immer mehr weisse Deckfarbe. Dadurch wird das Blau dunkler.|Stell dir einen winzigen Tropfen Blau in viel Weiss vor.|Weiss hellt das Blau auf. Es entsteht ein hellerer Blauton.|Wie kannst du zwei unterschiedlich helle Blautöne mischen?|In zwei gleich grosse Portionen Blau mische ich unterschiedlich viel Weiss.|Was passiert, wenn ich weisse Deckfarbe in Blau mische?
    bne-2-wunsch-v1|0|Jo sagt «Ich wünsche mir Schatten». Kim sagt «Ich möchte klettern». Beide haben ausdrücklich nach einem Klettergerüst gefragt.|Was hat Jo genau gesagt?|Jo hat Schatten genannt. Wir wissen noch nicht, ob Jo auch klettern möchte.|Was könntest du Jo fragen, ohne eine Antwort vorzugeben?|Zum Beispiel «Was möchtest du im Schatten machen?»|Haben Jo und Kim beide um ein Klettergerüst gebeten?
    bne-4-reparatur-v1|1|Bei einer Tasche ist nur eine Naht offen. Wenn ich sie wieder schliesse und die Tasche weiter nutze, bleibt der übrige Stoff in Gebrauch.|Welcher Teil der Tasche ist noch in Ordnung?|Der Stoff ist intakt. Eine geschlossene Naht kann die Tasche wieder nutzbar machen.|Was kannst du nach der Reparatur prüfen?|Ich schaue, ob die Naht hält und ob durch die Stelle noch etwas herausfällt.|Was bringt es, die Naht meiner Tasche zu flicken?
    ma-1-summe|0|Ich habe acht rote und sieben blaue Knöpfe. Sieben und sieben sind vierzehn. Also sind es insgesamt vierzehn Knöpfe.|Ordne jedem blauen Knopf einen roten zu.|Ein roter Knopf bleibt übrig. Vierzehn und einer sind fünfzehn.|Was bleibt bei sechs roten und fünf blauen Knöpfen nach dem Paaren übrig?|Ein roter Knopf. Die fünf Paare und der einzelne Knopf ergeben elf.|Wie viele Knöpfe sind acht rote und sieben blaue zusammen?
    ma-1-doppelt|1|Vier Punkte oben und vier Punkte unten sind doppelt so viele wie vier Punkte.|Zeige die beiden gleich grossen Gruppen.|Zweimal vier sind acht. Beide Gruppen haben je vier Punkte.|Wie viele Punkte sind zweimal fünf?|Zehn Punkte. Fünf und fünf sind zehn.|Sind vier Punkte oben und vier unten das Doppelte von vier?
    ma-2-ergänzen|1|In meinem Album kleben 43 Bilder. Mit sieben weiteren Bildern erreiche ich genau den nächsten vollen Zehner.|Welche Zahl mit einer Null am Ende kommt direkt nach den Vierzigern?|Der nächste volle Zehner ist 50. Von 43 bis 50 fehlen sieben Bilder.|In einer Schachtel liegen 56 Perlen. Wie viele fehlen bis zum nächsten vollen Zehner und warum?|Bis 60 fehlen vier Perlen. Ich zähle 57, 58, 59, 60.|Wie viele Bilder fehlen von 43 bis zum nächsten Zehner?
    ma-3-summe|1|Vier Hunderter, keine Zehner und sechs Einer ergeben 406.|Wo steht die leere Stelle?|Die Null hält die Zehnerstelle frei. Die Sechs gehört zu den Einern.|Wie schreibst du vier Hunderter, sechs Zehner und keine Einer?|460. Jetzt steht die Null bei den Einern.|Wie schreibe ich vier Hunderter und sechs Einer als Zahl?
    ma-5-ausgleich|0|Beide Seiten einer Waage sind gleich schwer. Ich lege nur links zwei gleich schwere Würfel dazu. Die Waage bleibt im Gleichgewicht.|Vergleiche, was auf beiden Seiten dazukommt.|Nur die linke Seite wird schwerer. Die rechte Seite hat sich nicht verändert.|Wie kannst du das Gleichgewicht wiederherstellen, ohne links etwas wegzunehmen?|Ich lege rechts zwei gleich schwere Würfel dazu. Beide Seiten haben gleich viel Gewicht dazubekommen.|Was passiert, wenn ich nur links Würfel auf die Waage lege?
    mathematik-5-komma-zusatz|1|Ein blaues Band ist 0,8 m lang, ein rotes 0,76 m. Das blaue Band ist 4 cm länger.|Schreibe beide Längen in Zentimetern auf.|Das blaue Band misst 80 cm, das rote 76 cm. Der Unterschied beträgt 4 cm.|Ein Brett misst 1,05 m, ein zweites 1,5 m. Wie erklärst du den Unterschied mit einem Massband?|Ich zeige auf 105 cm und auf 150 cm. Das zweite Brett ist 45 cm länger.|Wie viel länger sind 0,8 Meter als 0,76 Meter?
    bne-1-gefuehle-zusatz|0|Lea gähnt. Jetzt weiss ich sicher, dass sie sich langweilt.|Wann gähnst du manchmal?|Lea könnte auch müde sein. Nur vom Gähnen weiss ich es nicht.|Ben sitzt in der Pause allein. Wie kannst du ihm eine Wahl lassen?|Ich frage «Möchtest du mitspielen oder lieber noch allein sein?»|Weiss ich allein vom Gähnen, dass Lea sich langweilt?
    bne-1-spuren-zusatz|1|Eine Spinne krabbelt unter einen Stein. Ich kann zeigen, wo ich sie zuletzt sah, und den Stein liegen lassen.|Denk an die Stelle, an der die Spinne verschwand.|Ich kann auf den Rand des Steins zeigen. Das Versteck bleibt so, wie es ist.|Ein Vogel fliegt in einen Busch. Wie zeigst du seinen Flug, ohne ihn zu stören?|Ich bleibe stehen und zeichne den Flug bis zum Busch mit dem Finger in die Luft.|Wie zeige ich den Fundort der Spinne, ohne sie zu stören?
    bne-2-ichsatz-zusatz|0|«Du bist so gemein!» In diesem Satz sage ich, was ich mir wünsche.|Was soll das andere Kind als Nächstes tun?|Der Satz beschimpft das Kind. Ein Wunsch fehlt.|Du möchtest beim Erzählen ausreden. Wie sagst du das mit einer Bitte?|«Ich möchte meinen Satz noch fertig sagen. Wartest du bitte kurz?»|Wie sage ich, was ich mir wünsche, ohne zu schimpfen?
    bne-2-namen-zusatz|1|Elena sagt «Bitte nennt mich Ela.» Mit «Hoi Ela!» begrüsse ich sie so, wie sie es möchte.|Hör genau auf Elenas Bitte.|Elena hat selbst den Namen Ela gewählt.|Du hast einen Namen falsch gesagt. Wie kannst du es noch einmal versuchen?|Ich sage «Entschuldige. Magst du mir zeigen, wie ich deinen Namen richtig sage?»|Wie begrüsse ich Elena, wenn sie Ela genannt werden möchte?
    bne-2-licht-zusatz|0|Im Lesezelt ist es dunkel. Nuri braucht die einzige Lampe zum Lesen. Ich kann sie ausschalten und Nuri sieht die Wörter gleich gut.|Woher kommt das Licht auf Nuris Buch?|Ohne die Lampe ist es im Zelt zu dunkel zum Lesen.|Wie könnt ihr beim Lesen Strom sparen und die Wörter trotzdem gut sehen?|Wir können uns tagsüber einen hellen Platz am Fenster suchen und prüfen, ob wir dort ohne Lampe gut lesen können.|Kann ich die einzige Lampe im dunklen Lesezelt ausschalten?
    bne-4-nachfragen-zusatz|1|Mira sagt «Ich komme beim Abschreiben kaum mit.» Mit «Geht dir das Schreiben zu schnell?» prüfe ich, ob ich Mira richtig verstanden habe.|Kann Mira meine Vermutung noch berichtigen?|Die Frage fasst eine mögliche Bedeutung zusammen. Mira kann zustimmen oder etwas anderes erklären.|Jo sagt «Beim Planen hört ihr nur auf die Grossen.» Wie fragst du nach, bevor du eine Lösung vorschlägst?|«Meinst du, dass wir uns auch für deine Vorschläge mehr Zeit nehmen sollen?»|Wie kann ich nachfragen, ob ich Mira richtig verstanden habe?
    bne-4-blueten-zusatz|0|Im Modellgarten blühen nur zwei Pflanzen. Eine blüht im März und April, die andere im Juni und Juli. Von März bis Juli blüht jeden Monat etwas.|Zeichne für jeden Monat ein Feld und markiere die Blütezeiten.|Das Feld für Mai bleibt leer. In diesem Monat blüht keine der beiden Pflanzen.|Auf einem Balkon gibt es nur im Juli und Oktober Blüten. Wann müsste eine weitere Pflanze blühen, damit von Juli bis Oktober kein Monat leer bleibt?|Sie könnte im August und September blühen. Dann ist jeder Monat abgedeckt.|In welchem Monat fehlen im Modellgarten Blüten?
    bne-5-wege-zusatz|1|Ein Lieferwagen fährt zweimal je 3 km hin und 3 km zurück. Ein anderer fährt einmal 5 km hin und 5 km zurück. Der zweite fährt 2 km weniger.|Zeichne für jede Fahrt einen Hinweg und einen Rückweg.|Der erste fährt zweimal 6 km, also 12 km. Der zweite fährt 10 km. Das sind 2 km weniger.|Zwei einzelne Rundfahrten sind je 8 km lang. Eine gemeinsame Rundfahrt ist 13 km lang. Wie lang darf ein Umweg bei der gemeinsamen Fahrt höchstens sein, damit sie nicht länger wird als beide Einzelfahrten zusammen?|Beide Einzelfahrten ergeben 16 km. Mit 3 km Umweg erreicht die gemeinsame Fahrt ebenfalls 16 km.|Welcher Lieferwagen fährt insgesamt weniger Kilometer?
    bne-6-quellen-zusatz|0|Die Saftfirma fragt nur ihren Fanclub. 18 von 20 mögen den Saft. Das beweist, dass 90 Prozent aller Kinder der Schweiz den Saft mögen.|Vergleiche die befragte Gruppe mit der Gruppe in der Behauptung.|Die 90 Prozent gelten für die Befragten. Die Fans einer Firma vertreten nicht automatisch alle Kinder der Schweiz.|Der Schülerrat möchte wissen, wie die ganze Schule das Pausenangebot findet. Wie würdest du die Umfrage planen und das Ergebnis beschreiben?|Ich lade alle Klassen ein, auch Kinder, die das Angebot selten nutzen. Ich nenne die Zahl der Antworten und sage, welcher Anteil der Befragten zufrieden war.|Sagt die Saftumfrage im Fanclub etwas über alle Kinder aus?
    """#
}
