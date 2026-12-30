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
            case 0: "Kein Tipp zur Hauptaufgabe im Teil «Mitmachen» war bei diesem Besuch bis zu dieser Angabe geöffnet."
            case 1: "Bei diesem Besuch war im Teil «Mitmachen» zur Hauptaufgabe der Tipp geöffnet."
            case 2: "Bei diesem Besuch waren im Teil «Mitmachen» zur Hauptaufgabe der Tipp und ein Schritt geöffnet."
            default: "Bei diesem Besuch waren im Teil «Mitmachen» zur Hauptaufgabe Tipp, Schritt und Lösungsweg geöffnet."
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
        public var ansage: String {
            let l = eintrag.lektion
            return [l.fach.titel, l.titel, "Deine Angabe", eintrag.angabe.text, text,
                    einstiegstext, "Beginne mit «" + eintrag.angabe.einstieg.titel + "»."].joined(separator: " ")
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
    public static let speicherhinweis = "Im Heft und im Bericht für Erwachsene stehen deine Angabe und die geöffneten Tipps zur Hauptaufgabe bei «Mitmachen». Dein Entwurf, «Stimmt das?», «Welche Idee passt?» und die Rechenfragen bleiben auf dieser Seite. Es gibt keine Note."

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
    private let gegen, unvollständig, nachfrage, beispielgrund, irrtum: String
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

    /// Die Ansage beschreibt nur die Bedienung und die eigene Wahl.
    public var bedienung: String {
        if geprüft {
            return "Höre die neue Frage. Du kannst erst erzählen, schreiben oder zeichnen. Mit dem Buch siehst du eine mögliche Antwort. Mit den drei Karten vergleichst du andere Ideen."
        }
        var text = "Oben steht mit dem Haken «Stimmt», darunter mit dem Kreuz «Stimmt nicht»."
        if let wahl {
            text += wahl ? " Du hast «Stimmt» gewählt." : " Du hast «Stimmt nicht» gewählt."
            text += " Du kannst noch wechseln. Tippe dann auf «Meine Wahl prüfen»."
        } else { text += " Wähle zuerst eine Antwort. Erst dann kannst du prüfen." }
        return text + (tippOffen ? " Der Hinweis ist offen." : " Du kannst vorher einen Hinweis holen.")
    }

    /// Einzig die Einordnung der vorgegebenen Antworten kann geprüft werden.
    /// Eine eigene Notiz ist weder Eingabe dieser Prüfung noch Teil des Hefts.
    public func antworten(_ reihenfolge: Int) -> Antwortvergleich? {
        guard geprüft else { return nil }
        return Antwortvergleich(lektion: id, reihenfolge: reihenfolge,
                                beispiel: muster, grund: beispielgrund,
                                gegen: gegen, irrtum: irrtum,
                                offen: unvollständig, nachfrage: nachfrage)
    }

    public var offeneIdee: String? { verglichen ? unvollständig : nil }
    public var rückfrage: String? { verglichen ? nachfrage : nil }

    public static func entwurfZulässig(_ wert: String) -> Bool {
        wert.utf8.count <= 2400 && wert.count <= 600
    }
    public var hinsehen: String? { verglichen ? beispielgrund : nil }

    public func beimStart(mitTipp: Bool) -> Self {
        var start = self
        if mitTipp { start.helfen() }
        return start
    }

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
            guard f.count == 13, !f.contains(""), ["0","1"].contains(f[1]), liste[f[0]] == nil else { return [:] }
            liste[f[0]] = Self(id: f[0], aussage: f[2], kurzfrage: f[7], stimmt: f[1] == "1",
                               hilfe: f[3], begründung: f[4], auftrag: f[5], muster: f[6],
                               gegen: f[8], unvollständig: f[9], nachfrage: f[10],
                               beispielgrund: f[11], irrtum: f[12])
        }
        return liste
    }()

    private static let inhalt = #"""
    nmg-4-vergleich-v2|0|Lina hat gleich grosse Papierstücke. A bekommt 2 Tropfen, B bekommt 5. Beide saugen alle Tropfen auf. B kann sicher mehr Wasser aufnehmen.|Wie viele Tropfen hat jedes Papier zum Testen bekommen?|A hat nur 2 Tropfen bekommen. Vielleicht könnte A auch 5 aufsaugen. Um das zu prüfen, muss Lina beiden gleich viel Wasser anbieten.|Wie würdest du bei gleich grossen Papierstücken dafür sorgen, dass der Vergleich fair ist?|Ich nehme gleich viel Wasser, lasse beide Stücke gleich lange darin und vergleiche die aufgenommene Menge.|Wie teste ich, welches Papier mehr Wasser aufnimmt?|Ich nehme beim zweiten Papier mehr Wasser.|Ich nehme zwei Schalen.|Wie viel Wasser nimmst du und wie lange bleiben die Stücke darin?|Die Wassermenge und die Zeit bleiben gleich. So lässt sich die Papiersorte vergleichen.|Das erste Papier bekam weniger Wasser. Wie viel es bei gleicher Wassermenge aufnehmen könnte, bleibt offen.
    informatik-1-muster-v2|1|Mia stempelt jedes Mal alle drei Zeichen in dieser Reihenfolge. Stern, Kreis, Kreis. Auch der dritte Abdruck beginnt mit einem Stern.|Zeige mit dem Finger, wo ein Abdruck endet.|Jeder Abdruck beginnt mit dem Stern. Auch die beiden Kreise gehören dazu.|Ein anderer Stempel druckt jedes Mal Herz und Stern. Ich drücke zweimal nebeneinander. Welches Zeichen steht auf Platz vier?|Herz, Stern, Herz, Stern. Der vierte Platz gehört dem Stern.|Welches Zeichen kommt nach zwei Stempelabdrücken?|An vierter Stelle steht ein Herz.|Ich sehe ein Herz und einen Stern.|Was siehst du auf Platz vier, wenn du beide Paare mit dem Finger abzählst?|Bei jedem zweiten Zeichen ist der Stern dran. Vier ist eine gerade Zahl.|Das zweite Paar beginnt mit dem Herz auf Platz drei. Erst dann kommt Platz vier.
    informatik-3-quelle-v2|0|Eine Werbung für einen Stift sagt «Unser Stift schreibt am längsten». Das allein beweist, dass er länger schreibt als alle anderen.|Wer möchte dir den Stift verkaufen?|Die Werbung nennt eine Behauptung. Für den Vergleich fehlen Messungen an den Stiften unter denselben Bedingungen.|Was müsste ein Testbericht dazu zeigen?|Zum Beispiel die Länge der geschriebenen Linien bei gleichem Druck und gleichem Papier für alle verglichenen Stifte.|Beweist eine Werbung, welcher Stift am längsten schreibt?|Die Firma findet ihren Stift gut. Das reicht.|Ich ziehe mit jedem Stift Linien.|Wie machst du den Vergleich fair und was misst du?|Die Länge der Linien ist messbar. Druck und Papier bleiben beim Test gleich.|Ein Lob der Firma sagt noch nichts über die gemessene Länge im Vergleich zu den anderen Stiften.
    informatik-4-pixel-v2|1|Bei 1 male ich aus, bei 0 lasse ich frei. In der Reihe 0 1 0 1 1 sind der zweite, vierte und fünfte Platz farbig.|Gehe von links aus Ziffer für Ziffer weiter.|Drei Einsen stehen an diesen drei Stellen. Die Nullen auf Platz eins und drei bleiben frei.|Welche Reihe färbt nur die beiden äusseren von vier Feldern?|1 0 0 1. Die beiden mittleren Felder bleiben frei.|Welche Kästchen male ich bei 0 1 0 1 1 aus?|0 1 1 0|Am Anfang steht eine Eins.|Welche vier Zahlen brauchst du von links nach rechts?|Die Einsen sind ganz aussen. Die Nullen lassen die Mitte leer.|Hier färben die beiden Einsen genau die Felder in der Mitte.
    musik-1-paar-v2|0|Ich klatsche, bin still, klatsche und klatsche. Das sind nur drei Plätze, weil die Pause nicht zählt.|Tippe auch dann weiter, wenn du nichts hörst.|Die Pause hat den zweiten Platz. Du hörst drei Klatscher in vier gleich langen Schlägen.|Klatsche zweimal und zeige dann zweimal die offene Hand. Nenne die Nummern der stillen Plätze.|Beim dritten und vierten Schlag ist es still. Der Puls läuft weiter.|Zählt eine Pause beim Klatschen mit?|Auf eins und zwei ist es still.|Ich höre zwei Klatscher.|Welche Nummern gehören zu den offenen Händen?|Nach den zwei Klatschern bleiben zwei stille Plätze. Wir zählen weiter.|Auf eins und zwei hörst du das Klatschen. Erst danach siehst du die offene Hand.
    musik-5-begriffe-v2|0|Punktmitte bedeutet Tonanfang, Grösse bedeutet Lautstärke. Grössere Punkte mit gleicher Mitte lassen die Töne früher beginnen.|Was zeigt der Abstand der Punkte?|Die Grösse steht hier für die Lautstärke. Bei gleichen Abständen bleibt die Zeit zwischen zwei Tonanfängen gleich.|Wie zeichnest du gleich laute Töne, die immer rascher aufeinanderfolgen?|Ich lasse die Punkte gleich gross und mache die Abstände immer kleiner.|Beginnt ein Ton früher, wenn der Punkt grösser wird?|Ich mache die Punkte immer grösser und lasse die Abstände gleich.|Ich zeichne gleich grosse Punkte.|Wie zeigst du die kürzer werdende Zeit?|Gleich grosse Punkte stehen für dieselbe Lautstärke. Kleinere Abstände zeigen die schnellere Folge.|Grössere Punkte ändern hier nur die Lautstärke. Für schneller aufeinanderfolgende Töne müssten sich die Punkte näherkommen.
    musik-6-tempozahl-v2|1|Ich erhöhe das Tempo von 60 auf 120 Schläge pro Minute. Vier volle Schläge dauern jetzt halb so lange.|Wie viele Schläge passen bei jedem Tempo in eine Sekunde?|Bei 60 dauert ein Schlag eine Sekunde. Bei 120 sind es zwei Schläge pro Sekunde. Vier volle Schläge dauern also zwei statt vier Sekunden.|Wie lange dauern sechs volle Schläge bei 120 Schlägen pro Minute?|Drei Sekunden. Ich teile sechs Schläge durch zwei Schläge pro Sekunde.|Was passiert beim Wechsel von 60 auf 120 Schläge pro Minute?|Sechs Sekunden, weil ein Schlag eine Sekunde dauert.|Es dauert nur halb so lang.|Wie viele ganze Schläge passen bei Tempo 120 in eine Sekunde?|In jeder Sekunde hörst du zwei Schläge. In drei Sekunden sind es sechs.|Ein Schlag pro Sekunde passt zu Tempo 60. Bei Tempo 120 sind es zwei.
    musik-6-aufnahme-v2|0|Meine Melodie hat Pausen zwischen den Tönen. Ich beginne jeden Ton zur gleichen Zeit wie zuvor und höre früher auf. Die Pausen bleiben gleich lang.|Zeichne die Töne als Balken mit gleichem Anfang und kürzerem Ende.|Bis zum nächsten Ton bleibt mehr Zeit ohne Klang. Die Lücken wachsen, obwohl die Tonanfänge gleich bleiben.|Wie kannst du eine Lücke verkürzen, ohne den nächsten Ton früher anzufangen?|Ich halte den vorigen Ton länger und lasse seinen Anfang am gleichen Platz.|Was passiert mit den Pausen, wenn ich die Töne kürzer spiele?|Ich beende den ersten Ton noch früher.|Ich ändere den ersten Ton.|Soll der erste Ton früher oder später enden, damit die Pause kürzer wird?|Der vorige Ton füllt nun einen Teil der Pause aus. Der nächste Ton beginnt wie zuvor.|Ein früheres Ende lässt noch mehr Zeit bis zum nächsten Ton. Die Pause wird länger.
    gestalten-2-bildteil-v2|1|Ich verschiebe einen hellen Stern von links nach rechts. Seine Farbe kann gleich bleiben. Trotzdem hat sich mein Bild verändert.|Zeige mit dem Finger, wo der Stern zuerst war und wo er jetzt ist.|Die Lage ist anders. Man kann den Stern verschieben, ohne eine neue Farbe zu nehmen.|Wie veränderst du die Lage einer Sonne, ohne sie grösser zu machen?|Ich lege dieselbe Papiersonne einmal oben und einmal unten auf mein Bild.|Ändert sich mein Bild, wenn ich den Stern verschiebe?|Ich lasse die Sonne am selben Platz und male sie grösser.|Ich nehme die Papiersonne in die Hand.|Wie kannst du mit genau derselben Form zwei Lagen zeigen?|Dieselbe Papierform bleibt gleich gross. Nur ihr Platz wechselt.|Hier wechselt die Grösse, aber die Sonne bleibt am selben Ort.
    gestalten-6-perspektive-v2|1|Auf einem Bild verdeckt der rote Koffer einen Teil des blauen. Die sichtbare Kante des roten Koffers ist ein Hinweis, dass er vorne steht.|Welche Kante lässt sich ohne Unterbrechung verfolgen?|Der rote Koffer unterbricht den Umriss des blauen. Die Überdeckung zeigt, wie die beiden im Bild hintereinander angeordnet sind.|Wie stellst du mit zwei Papierformen die umgekehrte Reihenfolge dar?|Ich lege die blaue Form so auf die rote, dass jetzt die blaue Kante durchgehend sichtbar ist.|Welcher Koffer steht im Bild vorne?|Ich lege die rote Form wieder über die blaue.|Ich lege die Formen übereinander.|Welche Farbe hat jetzt die durchgehende Kante?|Die blaue Form verdeckt jetzt einen Teil der roten. So erkennst du, welche vorne liegt.|Wenn Rot wieder oben liegt, bleibt die Reihenfolge wie zuvor.
    gestalten-6-beleg-v2|0|«Mein Plakat gefällt mir besser» zeigt schon genau, welche Stelle ich wie verändert habe.|Kann eine andere Person die Änderung mit diesem Satz finden?|Der Satz nennt eine Meinung. Es fehlt, was wo vorher zu sehen war und was sich verändert hat.|Die Überschrift hat eine neue Farbe. Beschreibe an einem Beispiel die Farbe vorher und nachher. Wie hebt sich die Schrift vom Hintergrund ab?|Vorher war die Schrift hellgrau auf Weiss. Jetzt ist sie dunkelblau auf Weiss. Die Buchstaben heben sich stärker ab.|Wie belege ich die Änderung auf meinem Plakat?|«Sie ist schöner» beschreibt die Farben vorher und nachher ganz genau.|Ich habe die Farbe geändert.|Wie sah die Schrift vorher aus und wie nachher?|Die beiden Farben und der gleich gebliebene Hintergrund machen die Änderung nachvollziehbar.|«Schöner» ist eine Meinung. Welche Stelle sich verändert hat, kann man daraus nicht erkennen.
    technik-3-messen-v2|0|Mein Papierstreifen ist 21 Zentimeter lang. Ich klebe die Enden 3 Zentimeter übereinander. Einmal um die Schlaufe sind es noch 21 Zentimeter.|Wie oft zählst du die Stelle, an der beide Enden aufeinanderliegen?|Drei Zentimeter liegen doppelt. Beim Umlaufen zählen sie nur einmal. Es bleiben 18 Zentimeter.|Du brauchst 20 Zentimeter Umfang und 2 Zentimeter Überlappung. Wie lang soll der Streifen sein?|22 Zentimeter. Die beiden zusätzlichen Zentimeter brauche ich für die Verbindung.|Wie lang ist die Schlaufe aus einem Streifen von 21 cm?|18 cm. Ich ziehe die Überlappung ab.|Die Schlaufe soll 20 cm haben.|Welches Stück des Streifens liegt nach dem Kleben doppelt? Wie rechnest du es zum Umfang dazu?|Nach dem Kleben liegen zwei Zentimeter doppelt. Vom Streifen mit 22 Zentimetern bleiben 20 Zentimeter Umfang.|Bei 18 Zentimetern wird die Schlaufe durch das Kleben noch kleiner. Du brauchst die Überlappung zusätzlich.
    technik-3-modell-v2|1|Zwei gleiche Papierbrücken, gleicher Abstand, gleiche Last in der Mitte. Falte ich bei einer die Ränder hoch, kann ich den Durchhang vergleichen.|Was ändert sich zwischen den beiden Brücken?|Die Form verändert sich. Papier, Abstand und Last bleiben gleich. So lässt sich die Durchbiegung vergleichen.|Was würdest du bei jeder Brücke beobachten?|Ich schaue, wie tief sich die Mitte unter derselben Last nach unten biegt.|Wie vergleiche ich zwei Papierbrücken?|Ich gebe nur der zweiten Brücke eine schwerere Last und vergleiche dann.|Ich schaue auf beide Brücken.|An welcher Stelle beobachtest du die Veränderung bei gleicher Last?|Verglichen wird dieselbe Stelle mit derselben Last. Jetzt ist die Form der Unterschied.|Bei verschiedener Last weisst du nicht, ob die Form oder das Gewicht den Unterschied macht.
    technik-5-muster-v2|0|Der Pfeil der Schablone muss nach oben zeigen. Ich darf sie um eine halbe Drehung drehen, weil der Umriss gleich bleibt.|Verfolge die Pfeilspitze bei einer halben Drehung.|Nach einer halben Drehung zeigt der Pfeil nach unten. Das widerspricht der vereinbarten Richtung.|Wie kannst du die Schablone an eine andere Stelle bringen, ohne die Richtung zu wechseln?|Ich verschiebe sie gerade oder seitlich. Ich lasse den Pfeil nach oben zeigen.|Darf ich die Schablone auf dem Stoff umdrehen?|Ich drehe sie so, dass der Pfeil nach unten zeigt.|Ich lege die Schablone an den Rand.|Wohin zeigt der Pfeil danach?|Beim Verschieben bleibt die Richtung des Pfeils erhalten.|Der Pfeil zeigt danach in die entgegengesetzte Richtung.
    technik-5-massstab-v2|1|Am Kartonmodell sehe ich, ob die Klappe aufgeht. Wie schwer die fertige Holzkiste beladen werden darf, bleibt offen.|Welche Eigenschaft kannst du direkt am Modell sehen?|Der Weg der Klappe ist sichtbar. Holz und Karton können sich unter Last verschieden verhalten.|Was könntest du an einem kleinen Modell einer Schublade prüfen?|Ich kann schauen, ob beim Öffnen der Griff an eine andere Schublade stösst.|Was kann ich am Kartonmodell einer Holzkiste testen?|Am Kartonmodell kann ich die genaue Traglast der späteren Schublade aus Holz messen.|Ich baue die Schublade aus Karton.|Was willst du beim Öffnen am Modell prüfen?|Am Modell kannst du den Weg und den Platz für den Griff beobachten.|Karton und Holz können unterschiedlich viel tragen. Das kleine Modell zeigt die Traglast der fertigen Schublade nicht genau.
    technik-6-verbrauch-v2|0|Drei Streifen von je 20 cm überlappen an jeder Verbindung um 2 cm. Das fertige Band ist 58 cm lang.|Zeichne die drei Streifen hintereinander und markiere jede Verbindung.|Zwischen den drei Streifen gibt es zwei Verbindungen. Aus 60 Zentimetern werden 56 Zentimeter.|Wie lang wird das Band aus vier solchen Streifen mit denselben Überlappungen?|Vier Streifen ergeben 80 Zentimeter. Drei Verbindungen kosten zusammen 6 Zentimeter. Das Band wird 74 Zentimeter lang.|Wie lang wird ein Band aus drei Streifen mit Überlappung?|72 cm, weil vier Streifen vier Verbindungen haben.|Vor dem Kleben sind es 80 cm.|Wie viele Verbindungsstellen liegen zwischen den vier Streifen?|Vier Streifen in einer Reihe haben drei Verbindungen. An jeder fällt zweimal gezählte Länge weg.|Vier Streifen haben in einer Reihe nur drei Verbindungen. Die Rechnung mit vier Verbindungen zieht einmal 2 cm zu viel ab.
    sport-1-richtung-v2|1|Der Ball rollt nur geradeaus. Am Stein bleibt er stehen. Der Stein liegt genau zwischen Ball und Tor. Der Weg zum Tor ist versperrt.|Fahre mit dem Finger gerade vom Ball zum Tor.|Dein Finger trifft den Stein, bevor er beim Tor ist.|Wohin kannst du den Stein auf dem Plan schieben, damit der Weg frei wird?|Ich schiebe ihn neben den Weg. Zwischen Ball und Tor liegt nun nichts mehr.|Was versperrt den geraden Weg vom Ball zum Tor?|Ich schiebe ihn in die Mitte zwischen Ball und Tor.|Ich schiebe den Stein ein Stück.|Ist die gerade Linie zum Tor jetzt frei?|Neben der geraden Linie blockiert der Stein den Weg zum Tor nicht mehr.|In der Mitte der Linie liegt der Stein genau im Weg.
    sport-1-punkte-v2|0|Ein Punkt zählt nur, wenn der ganze Ball im Kreis liegt. Mein Ball liegt halb im Kreis. Ich bekomme einen Punkt.|Schau auch auf die andere Hälfte.|Ein Teil des Balls liegt ausserhalb. Für einen Punkt müsste der ganze Ball im Kreis liegen.|Ein zweiter Ball liegt ganz im Kreis. Wie viele Punkte gibt es für beide zusammen?|Einen Punkt. Nur der zweite Ball liegt ganz im Kreis.|Gibt es einen Punkt, wenn nur der halbe Ball im Kreis liegt?|Zwei Punkte. Jeder Ball berührt den Kreis.|Ich schaue, wo die Bälle liegen.|Welcher Ball liegt ganz im Kreis? Wie viele Punkte gibt es dafür?|Der erste Ball liegt nur halb im Kreis. Nur der zweite erfüllt die ganze Regel.|Berühren reicht nicht. Der ganze Ball muss im Kreis liegen.
    sport-2-wechsel-v2|1|Mia zeigt vor. Sam macht nach. Bei jedem Klatschen tauschen sie die Rollen. Nach zweimal Klatschen zeigt wieder Mia vor.|Tausche nach jedem Klatschen die Rollen.|Nach dem ersten Klatschen zeigt Sam vor. Nach dem zweiten ist Mia wieder dran.|Wer zeigt nach einem weiteren Klatschen vor?|Sam zeigt vor und Mia macht nach.|Wer zeigt nach zweimal Klatschen vor?|Mia zeigt wieder vor.|Die Rollen wechseln.|Nach zweimal Klatschen zeigt Mia vor. Wer macht jetzt nach und übernimmt beim nächsten Klatschen?|Beim dritten Klatschen tauschen die beiden erneut. Jetzt ist Sam an der Reihe.|Nach dem zweiten Klatschen zeigt Mia vor. Beim dritten wechseln die beiden wieder.
    sport-3-staffel-v2|0|Den Staffelstab dürfen wir nur im blauen Feld übergeben. Wir geben ihn schon vor dem Feld weiter. Das passt zur Regel.|Zeichne den Laufweg als Pfeil und markiere darauf den Anfang des blauen Feldes.|Die Übergabe ist zu früh. Beim Weiterreichen soll der Stab schon im blauen Feld sein.|Zeichne ein blaues Feld und markiere darin eine gültige Übergabestelle.|Ich setze mein Kreuz in die Mitte des Feldes. Dort darf der Stab wechseln.|Darf ich den Staffelstab vor dem blauen Feld übergeben?|Ich markiere einen Punkt klar vor dem Feld.|Ich zeichne die blaue Fläche.|Wo genau wird der Stab übergeben?|Die Mitte liegt sicher innerhalb des vereinbarten Feldes.|Das Kreuz liegt noch vor dem Feld. Dort darf der Stab noch nicht wechseln.
    sport-3-bogen-v2|1|Vor mir steht ein Baum, rechts ein Brunnen. Auf dem Plan ist der Baum vor meinem Standort und der Brunnen rechts. Beides passt.|Prüfe zuerst vorne und dann rechts.|Beide Orte liegen auf der erwarteten Seite. So kann ich den Plan ausrichten.|Was wäre nach einer halben Drehung deines Körpers links von dir?|Der Brunnen. Was eben noch rechts war, liegt nach der halben Drehung links.|Wie richte ich den Plan mit Baum und Brunnen aus?|Der Baum steht dann links von mir.|Es ist die andere Seite.|Was war vor der Drehung rechts von dir?|Nach der halben Drehung sind links und rechts vertauscht. Der Brunnen liegt jetzt links.|Der Baum war vor dir. Nach der halben Drehung ist er hinter dir.
    sport-4-beobachtung-v2|0|Ich gehe zwei Schritte vor. Vom selben Start gehe ich einen vor und einen zurück. Bei gleicher Schrittlänge enden beide Wege am selben Ort.|Zeichne die zweite Folge mit zwei gleich langen Pfeilen.|Nach zwei Schritten vor bin ich zwei Schritte vom Start entfernt. Nach einem Schritt vor und einem zurück stehe ich wieder am Start.|Wie könntest du bei der ersten Folge nur die Höhe verändern und am selben Punkt enden?|Ich zeichne beide Schritte wieder vorwärts und markiere für den zweiten Schritt eine tiefere Körperhaltung.|Wo lande ich nach einem Schritt vor und einem zurück?|Ich mache einen Schritt zurück statt nach vorn.|Ich ändere den zweiten Schritt.|Was änderst du an der Höhe? Wo landen deine Füsse?|Die Schritte führen gleich weit nach vorne. Nur die Haltung beim zweiten Schritt ist tiefer.|Ein Schritt zurück ändert die Richtung. Der Endpunkt verschiebt sich.
    sport-5-rhythmus-v2|1|Ich kann bei vier gleich langen Schlägen den dritten lauter spielen und trotzdem im selben Tempo bleiben.|Achte getrennt auf Abstände und Lautstärke.|Der Akzent hebt den dritten Schlag hervor. Die Zeit zwischen den Schlägen ändert sich dadurch nicht.|Wie könntest du auf einem Plan einen Akzent auf dem zweiten Schlag zeigen?|Ich zeichne vier Punkte im gleichen Abstand und mache den zweiten grösser.|Kann ich den dritten Schlag betonen und das Tempo halten?|Ich lasse den zweiten Schlag weg.|Ich markiere einen der vier Punkte.|Welchen Schlag betonst du und wie zeigst du das?|Der grössere zweite Punkt zeigt den Akzent. Die Abstände bleiben gleich.|Beim Weglassen entsteht eine Lücke statt einer Betonung.
    sport-6-teilung-v2|0|Die Zonen 1 bis 5 liegen in einer Reihe. Ein Pass darf keine gedeckte Zone kreuzen. Nur Zone 3 ist gedeckt. Ich darf von 1 direkt nach 5 passen.|Verfolge den Weg durch jede Zone.|Der Pass kreuzt die gedeckte Zone 3. Das freie Ziel allein genügt nicht.|Welche freie Zone vor der Deckung kannst du von Zone 1 aus erreichen?|Zone 2. Bis dorthin liegt keine Deckung auf dem Weg.|Darf ich über eine gedeckte Zone passen?|Zone 4, weil sie frei ist.|Ich wähle eine freie Zone.|Welche erreichst du, bevor der Ball die Deckung trifft?|Zwischen Zone 1 und Zone 2 liegt keine gedeckte Zone.|Ein gerader Pass von Zone 1 nach Zone 4 würde Zone 3 kreuzen. Dort ist die Deckung.
    sport-6-plan-v2|1|Ein Pass ist nur erlaubt, wenn Weg und Ziel frei sind. Vorne ist der Weg gedeckt. Nach der Drehung ist rechts beides frei. Ich darf rechts passen.|Prüfe für jede Richtung Weg und Ziel.|Vorne ist eine Deckung im Weg. Zur Seite sind nach der Drehung beide Bedingungen erfüllt.|Was ändert sich, wenn nun auch das Ziel rechts gedeckt wird?|Beide beschriebenen Pässe sind gesperrt. Ich suche eine weitere freie Möglichkeit.|Wohin darf ich nach der Drehung passen?|Ich passe trotzdem nach rechts, weil der Weg frei ist.|Ich schaue nach vorne.|Was ist vorne versperrt? Was ist rechts gedeckt?|Beim ersten Pass ist der Weg versperrt, beim zweiten das Ziel.|Auch das Ziel muss frei sein. Ein freier Weg allein reicht nicht.
    deutsch-1-reim-v1|0|«Haus» und «Hand» reimen sich, weil sie beide mit H anfangen.|Höre bei beiden Wörtern auf das Ende.|«Haus» endet auf «aus». Bei «Hand» klingt das Ende anders.|Welches Wort reimt sich auf «Haus», Maus oder Hut?|Maus. Bei Haus und Maus klingt das Ende gleich.|Reimen sich Haus und Hand?|Hut, weil es wie Haus mit H beginnt.|Beide sind kurze Wörter.|Sag erst Haus und Maus, dann Haus und Hut. Bei welchem Paar klingt das Ende gleich?|Bei Haus und Maus klingt der ganze Teil ab dem Laut «au» gleich.|Haus und Hut beginnen ähnlich. Die Enden «aus» und «ut» klingen verschieden.
    deutsch-3-wortbau-v1|1|Eine «Gartentür» ist eine Art Tür. Das letzte Wort sagt, was für ein Ding es ist.|Trenne «Garten» und «Tür».|Die Tür ist das Grundwort. Das Wort davor verrät, zu welchem Ort die Tür gehört.|Was ist ein «Türgriff» und woran erkennst du es?|Es ist ein Griff. Das Grundwort «Griff» steht am Ende.|Was sagt die Tür in Gartentür?|Eine besondere Tür. Das erste Wort entscheidet.|Man fasst ihn an.|Welcher Wortteil sagt dir, was für ein Gegenstand es ist?|Der letzte Teil des zusammengesetzten Wortes nennt die Art des Gegenstands.|Eine Tür kann einen Griff haben. Der ganze Ausdruck benennt den Griff.
    englisch-4-lage-v1|0|«The bag is under the desk.» Die Tasche liegt auf dem Tisch.|Welches englische Wort beschreibt die Lage?|«Under» heisst «unter». Die Tasche liegt unter dem Tisch.|Wie sagst du auf Englisch, dass die Tasche auf dem Tisch liegt?|«The bag is on the desk.» Hier steht «on» für «auf».|Was heisst the bag is under the desk?|The bag is under the desk.|The bag is … the desk.|Welches englische Wort zeigt, dass die Tasche auf dem Tisch liegt?|Die Tasche liegt oben auf der Tischplatte. Dafür brauchst du im englischen Satz «on».|«Under» bedeutet unter. So läge die Tasche unter dem Tisch.
    englisch-5-uhr-v1|1|«Half past six» am Morgen bedeutet halb sieben.|Von welcher vollen Stunde ist eine halbe Stunde vergangen?|Seit sechs Uhr sind dreissig Minuten vergangen. Das ist halb sieben.|Wie sagst du «halb neun» auf Englisch?|«Half past eight». Die volle Stunde davor ist acht.|Ist half past six am Morgen halb sieben?|Half past nine.|Half past …|Welche volle Stunde kommt unmittelbar vor halb neun?|Seit acht Uhr ist eine halbe Stunde vergangen. Die volle Stunde acht kommt zuerst.|«Half past nine» ist eine halbe Stunde nach neun. Das wäre halb zehn.
    franzoesisch-4-ort-v1|1|«Le sac est sous la table.» Die Tasche ist unter dem Tisch.|Achte auf das Wort direkt vor «la table».|«Sous» bezeichnet die Lage unter etwas.|Wie sagst du auf Französisch, dass die Tasche auf dem Tisch ist?|«Le sac est sur la table.» Hier heisst «sur» auf und «sur la table» auf dem Tisch.|Was bedeutet le sac est sous la table?|Le sac est sous la table.|Le sac est … la table.|Was heisst hier «auf»?|«Sur» bezeichnet hier die Lage auf der Tischplatte.|«Sous» heisst unter. Der französische Satz legt die Tasche unter den Tisch.
    franzoesisch-6-verneinung-v1|0|«Le train ne part pas ce soir.» Der Zug fährt heute Abend ab.|Suche die beiden kleinen Wörter um «part».|«Ne» und «pas» verneinen das Verb. Der Zug fährt heute Abend nicht ab.|Wie lautet der französische Satz, wenn der Zug doch abfährt?|«Le train part ce soir.» Die beiden Wörter für die Verneinung fallen weg.|Fährt der Zug bei le train ne part pas ce soir heute Abend ab?|Le train ne part pas ce soir.|Le train … ce soir.|Was bleibt zwischen «train» und «ce soir», wenn die Verneinung entfällt?|Der Satz enthält das Verb und keine Verneinung mehr.|«Ne» und «pas» sagen weiterhin, dass der Zug nicht abfährt.
    nmg-3-schatten-v1|1|Eine Lampe leuchtet von links auf einen undurchsichtigen Würfel. Auf einem Schirm rechts dahinter ist ein Schatten möglich.|Wo trifft das Licht auf den Würfel?|Der Würfel hält einen Teil des Lichts auf. Hinter ihm erreicht weniger Licht den Schirm.|Wie verschiebst du den Schatten auf die andere Seite des Würfels?|Ich stelle die Lampe rechts und den Schirm links vom Würfel auf.|Wo ist der Schatten, wenn die Lampe von links scheint?|Ich lasse die Lampe links und den Schirm rechts unverändert stehen.|Ich stelle die Lampe um.|Auf welcher Seite stehen danach die Lampe und der Schirm?|Lampe und Schirm haben die Seiten getauscht. Der Würfel steht dazwischen.|Bleibt alles stehen, bleibt der Schatten auf derselben Seite.
    gestalten-2-mischung-v1|0|Ich mische in dieselbe blaue Deckfarbe immer mehr weisse Deckfarbe. Dadurch wird das Blau dunkler.|Stell dir einen winzigen Tropfen Blau in viel Weiss vor.|Weiss hellt das Blau auf. Es entsteht ein hellerer Blauton.|Wie kannst du zwei unterschiedlich helle Blautöne mischen?|In zwei gleich grosse Portionen Blau mische ich unterschiedlich viel Weiss.|Was passiert, wenn ich weisse Deckfarbe in Blau mische?|Ich nehme zweimal gleich viel Blau und gebe beide Male gleich viel Weiss dazu. So wird eine Mischung heller als die andere.|Ich nehme Blau und Weiss.|Was machst du beim zweiten Mischen anders?|Mehr oder weniger Weiss macht bei gleichem Blau einen sichtbaren Unterschied.|Bei denselben Farben und genau demselben Mischverhältnis entstehen keine zwei verschiedenen Helligkeiten.
    bne-2-wunsch-v1|0|Jo sagt «Ich wünsche mir Schatten». Kim sagt «Ich möchte klettern». Beide haben ausdrücklich nach einem Klettergerüst gefragt.|Was hat Jo genau gesagt?|Jo hat Schatten genannt. Wir wissen noch nicht, ob Jo auch klettern möchte.|Was könntest du Jo fragen, ohne eine Antwort vorzugeben?|Zum Beispiel «Was möchtest du im Schatten machen?»|Haben Jo und Kim beide um ein Klettergerüst gebeten?|Du willst bestimmt ein Klettergerüst, oder?|Ich möchte etwas über Jos Wunsch wissen.|Mit welchen Worten kann Jo frei antworten?|Jo kann selbst sagen, was im Schatten schön wäre.|Die Frage legt Jo schon eine bestimmte Antwort nahe.
    bne-4-reparatur-v1|1|Bei einer Tasche ist nur eine Naht offen. Wenn ich sie wieder schliesse und die Tasche weiter nutze, bleibt der übrige Stoff in Gebrauch.|Welcher Teil der Tasche ist noch in Ordnung?|Der Stoff ist intakt. Eine geschlossene Naht kann die Tasche wieder nutzbar machen.|Was kannst du nach der Reparatur prüfen?|Ich schaue, ob die Naht hält und ob durch die Stelle noch etwas herausfällt.|Was bringt es, die Naht meiner Tasche zu flicken?|Ich schaue nur auf die Farbe der Tasche. Damit weiss ich, dass die Naht hält.|Ich prüfe die Tasche.|Woran merkst du, dass die reparierte Stelle hält?|Die Prüfung zeigt, ob die reparierte Stelle wieder geschlossen ist und hält.|An der Farbe siehst du nicht, ob die Naht hält.
    ma-1-summe|0|Ich habe acht rote und sieben blaue Knöpfe. Sieben und sieben sind vierzehn. Also sind es insgesamt vierzehn Knöpfe.|Ordne jedem blauen Knopf einen roten zu.|Ein roter Knopf bleibt übrig. Vierzehn und einer sind fünfzehn.|Lege immer einen roten und einen blauen Knopf zusammen. Du hast sechs rote und fünf blaue. Welcher Knopf bleibt übrig?|Ein roter Knopf. Die fünf Paare und der einzelne Knopf ergeben elf.|Wie viele Knöpfe sind acht rote und sieben blaue zusammen?|Ein blauer Knopf bleibt übrig.|Ich habe fünf Paare.|Welche Farbe hat der Knopf ohne Partner?|Fünf blaue Knöpfe finden fünf rote Partner. Von sechs roten bleibt einer allein.|Jeder blaue Knopf bekommt einen roten Partner. Es gibt mehr rote Knöpfe.
    ma-1-doppelt|1|Vier Punkte oben und vier Punkte unten sind doppelt so viele wie vier Punkte.|Zeige die beiden gleich grossen Gruppen.|Zweimal vier sind acht. Beide Gruppen haben je vier Punkte.|Wie viele Punkte sind zweimal fünf?|Zehn Punkte. Fünf und fünf sind zehn.|Sind vier Punkte oben und vier unten das Doppelte von vier?|Sieben, weil ich fünf und zwei addiere.|Ich zeichne eine Reihe mit fünf Punkten.|Was passiert, wenn du die Reihe verdoppelst?|Zwei Gruppen mit je fünf Punkten ergeben zusammen zehn.|Zweimal fünf bedeutet fünf plus fünf. Bei fünf plus zwei fehlen noch drei Punkte.
    ma-2-ergänzen|1|In meinem Album kleben 43 Bilder. Mit sieben weiteren Bildern erreiche ich genau den nächsten vollen Zehner.|Welche Zahl mit einer Null am Ende kommt direkt nach den Vierzigern?|Der nächste volle Zehner ist 50. Von 43 bis 50 fehlen sieben Bilder.|In einer Schachtel liegen 56 Perlen. Wie viele fehlen bis zum nächsten vollen Zehner und warum?|Bis 60 fehlen vier Perlen. Ich zähle 57, 58, 59, 60.|Wie viele Bilder fehlen von 43 bis zum nächsten Zehner?|Sechs fehlen, denn die letzte Ziffer ist sechs.|Der nächste Zehner ist 60.|Wie viele Schritte brauchst du von 56 bis 60?|Vier einzelne Schritte führen von 56 bis 60. Die 56 selbst wird nicht als Schritt mitgezählt.|Sechs Einer sind schon da. Die Frage sucht die fehlenden Einer bis zur Zehn.
    ma-3-summe|1|Vier Hunderter, keine Zehner und sechs Einer ergeben 406.|Wo steht die leere Stelle?|Die Null hält die Zehnerstelle frei. Die Sechs gehört zu den Einern.|Wie schreibst du vier Hunderter, sechs Zehner und keine Einer?|460. Jetzt steht die Null bei den Einern.|Wie schreibe ich vier Hunderter und sechs Einer als Zahl?|406|Die Vier steht vorne.|Welche Ziffer schreibst du für die Zehner, welche für die Einer?|Die 6 steht an der Zehnerstelle. Es gibt keine Einer, deshalb steht an der Einerstelle eine 0.|In 406 steht die 6 bei den Einern. Gesucht sind sechs Zehner.
    ma-5-ausgleich|0|Beide Seiten einer Waage sind gleich schwer. Ich lege nur links zwei gleich schwere Würfel dazu. Die Waage bleibt im Gleichgewicht.|Vergleiche, was auf beiden Seiten dazukommt.|Nur die linke Seite wird schwerer. Die rechte Seite hat sich nicht verändert.|Wie kannst du das Gleichgewicht wiederherstellen, ohne links etwas wegzunehmen?|Ich lege rechts zwei Würfel dazu, die zusammen genauso schwer sind wie die beiden neuen Würfel links.|Was passiert, wenn ich nur links Würfel auf die Waage lege?|Ich lege noch zwei gleiche Würfel links dazu.|Ich lege rechts etwas dazu.|Wie schwer muss das sein, was du rechts dazulegst?|Auf beiden Seiten kommt gleich viel Gewicht dazu. Die Waage kann wieder im Gleichgewicht sein.|Weitere Würfel auf der linken Seite machen den Unterschied noch grösser.
    mathematik-5-komma-zusatz|1|Ein blaues Band ist 0,8 m lang, ein rotes 0,76 m. Das blaue Band ist 4 cm länger.|Schreibe beide Längen in Zentimetern auf.|Das blaue Band misst 80 cm, das rote 76 cm. Der Unterschied beträgt 4 cm.|Ein Brett misst 1,05 m, ein zweites 1,5 m. Wie erklärst du den Unterschied mit einem Massband?|Ich zeige auf 105 cm und auf 150 cm. Das zweite Brett ist 45 cm länger.|Wie viel länger sind 0,8 Meter als 0,76 Meter?|Beide sind 105 cm lang, die Null macht keinen Unterschied.|Das zweite Brett ist länger.|Welche zwei Stellen zeigst du in Zentimetern auf dem Massband?|Die beiden Längen stehen in derselben Einheit. Der Abstand zwischen den beiden Markierungen beträgt 45 Zentimeter.|Ein halber Meter misst 50 Zentimeter. Fünf Hundertstel Meter sind nur fünf Zentimeter.
    bne-1-gefuehle-zusatz|0|Lea gähnt. Jetzt weiss ich sicher, dass sie sich langweilt.|Wann gähnst du manchmal?|Lea könnte auch müde sein. Nur vom Gähnen weiss ich es nicht.|Ben sitzt in der Pause allein. Wie kannst du ihm eine Wahl lassen?|Ich frage «Möchtest du mitspielen oder lieber noch allein sein?»|Weiss ich allein vom Gähnen, dass Lea sich langweilt?|Ich entscheide für Ben, dass er mitspielt.|Ich gehe zu Ben.|Wie fragst du Ben so, dass er auch Nein sagen darf?|Ben kann selbst wählen. Beide Antworten sind willkommen.|Wenn jemand anderes entscheidet, hat Ben keine Wahl.
    bne-1-spuren-zusatz|1|Eine Spinne krabbelt unter einen Stein. Ich kann zeigen, wo ich sie zuletzt sah, und den Stein liegen lassen.|Denk an die Stelle, an der die Spinne verschwand.|Ich kann auf den Rand des Steins zeigen. Das Versteck bleibt so, wie es ist.|Ein Vogel fliegt in einen Busch. Wie zeigst du seinen Flug, ohne ihn zu stören?|Ich bleibe stehen und zeichne den Flug bis zum Busch mit dem Finger in die Luft.|Wie zeige ich den Fundort der Spinne, ohne sie zu stören?|Ich zeichne einen Pfeil, der am Busch beginnt und von ihm wegzeigt.|Ich habe gesehen, wo der Vogel hinfliegt.|Wie zeigst du aus der Ferne, von wo der Vogel zum Busch geflogen ist?|Die Bewegung in der Luft zeigt die Richtung, ohne dass du näher zum Vogel gehst.|Der Pfeil beginnt am Ziel und zeigt in die falsche Richtung.
    bne-2-ichsatz-zusatz|0|«Du bist so gemein!» In diesem Satz sage ich, was ich mir wünsche.|Was soll das andere Kind als Nächstes tun?|Der Satz beschimpft das Kind. Ein Wunsch fehlt.|Du möchtest beim Erzählen ausreden. Sage zuerst deinen Wunsch. Stelle dann eine Frage, mit der du um eine kurze Pause bittest.|«Ich möchte meinen Satz noch fertig sagen. Wartest du bitte kurz?»|Wie sage ich, was ich mir wünsche, ohne zu schimpfen?|«Du darfst mich ruhig weiter unterbrechen!»|Ich möchte ausreden.|Um was möchtest du das andere Kind bitten?|Das Kind nennt seinen Wunsch und bittet um eine kurze Pause.|Das erlaubt dem anderen Kind, dich zu unterbrechen. Du möchtest aber erst deinen Satz zu Ende sagen.
    bne-2-namen-zusatz|1|Elena sagt «Bitte nennt mich Ela.» Mit «Hoi Ela!» begrüsse ich sie so, wie sie es möchte.|Hör genau auf Elenas Bitte.|Elena hat selbst den Namen Ela gewählt.|Du hast einen Namen falsch gesagt. Wie kannst du es noch einmal versuchen?|Ich sage «Entschuldige. Magst du mir zeigen, wie ich deinen Namen richtig sage?»|Wie begrüsse ich Elena, wenn sie Ela genannt werden möchte?|Ich sage einfach denselben falschen Namen noch einmal.|Ich entschuldige mich.|Wie kannst du das Kind fragen, wie sein Name klingt?|Das Kind kann seinen Namen selbst vorsprechen. So musst du nicht raten.|Wenn du die falsche Aussprache wiederholst, bleibt der Fehler bestehen.
    bne-2-licht-zusatz|0|Im Lesezelt ist es dunkel. Nuri braucht die einzige Lampe zum Lesen. Ich kann sie ausschalten und Nuri sieht die Wörter gleich gut.|Woher kommt das Licht auf Nuris Buch?|Ohne die Lampe ist es im Zelt zu dunkel zum Lesen.|Wie könnt ihr beim Lesen Strom sparen und die Wörter trotzdem gut sehen?|Wir können uns tagsüber einen hellen Platz am Fenster suchen und prüfen, ob wir dort ohne Lampe gut lesen können.|Kann ich die einzige Lampe im dunklen Lesezelt ausschalten?|Wir schalten im dunklen Zelt die einzige Lampe aus und bleiben an derselben Stelle.|Wir gehen an einen anderen Ort.|Wie prüft ihr dort, ob ihr ohne Lampe lesen könnt?|Am hellen Fenster kann Tageslicht reichen. Ihr prüft, ob ihr die Wörter gut erkennt.|Wenn es im Zelt dunkel bleibt, ist die zweite Bedingung nicht erfüllt.
    bne-4-nachfragen-zusatz|1|Mira sagt «Ich komme beim Abschreiben kaum mit.» Mit «Geht dir das Schreiben zu schnell?» prüfe ich, ob ich Mira richtig verstanden habe.|Kann Mira meine Vermutung noch berichtigen?|Die Frage fasst eine mögliche Bedeutung zusammen. Mira kann zustimmen oder etwas anderes erklären.|Jo sagt «Beim Planen hört ihr nur auf die Grossen.» Wie fragst du nach, bevor du eine Lösung vorschlägst?|«Jo, habe ich dich richtig verstanden? Du hast das Gefühl, wir hören den kleineren Kindern zu wenig zu?»|Wie kann ich nachfragen, ob ich Mira richtig verstanden habe?|Ich lege gleich fest, wer als Nächstes spricht, ohne Jo zu fragen.|Ich möchte Jo besser verstehen.|Wie kannst du Jo mit eigenen Worten fragen, ob du das richtig verstanden hast?|Jo kann sagen, ob die anderen das Anliegen richtig verstanden haben.|Eine neue Reihenfolge ist bereits eine Lösung. Jo konnte das Anliegen noch nicht erklären.
    bne-4-blueten-zusatz|0|Im Modellgarten blühen nur zwei Pflanzen. Eine blüht im März und April, die andere im Juni und Juli. Von März bis Juli blüht jeden Monat etwas.|Zeichne für jeden Monat ein Feld und markiere die Blütezeiten.|Das Feld für Mai bleibt leer. In diesem Monat blüht keine der beiden Pflanzen.|Auf einem Balkon gibt es nur im Juli und Oktober Blüten. Wann müsste eine weitere Pflanze blühen, damit von Juli bis Oktober kein Monat leer bleibt?|Sie könnte im August und September blühen. Dann ist jeder Monat abgedeckt.|In welchem Monat fehlen im Modellgarten Blüten?|Im Juli und August. Dann gibt es keine Lücke mehr.|Auch im August.|Wenn die neue Pflanze nur im August blüht, welcher Monat bleibt frei?|Juli und Oktober sind abgedeckt. Die neue Pflanze schliesst die zwei Lücken dazwischen.|Im September blüht so weiterhin nichts.
    bne-5-wege-zusatz|1|Ein Lieferwagen fährt zweimal je 3 km hin und 3 km zurück. Ein anderer fährt einmal 5 km hin und 5 km zurück. Der zweite fährt 2 km weniger.|Zeichne für jede Fahrt einen Hinweg und einen Rückweg.|Der erste fährt zweimal 6 km, also 12 km. Der zweite fährt 10 km. Das sind 2 km weniger.|Zwei einzelne Rundfahrten sind je 8 km lang. Eine gemeinsame Rundfahrt ist 13 km lang. Wie lang darf ein Umweg bei der gemeinsamen Fahrt höchstens sein, damit sie nicht länger wird als beide Einzelfahrten zusammen?|Beide Einzelfahrten ergeben 16 km. Mit 3 km Umweg erreicht die gemeinsame Fahrt ebenfalls 16 km.|Welcher Lieferwagen fährt insgesamt weniger Kilometer?|4 km, dann ist die gemeinsame Fahrt gleich lang.|Zusammen sind es 16 km.|Wie viel fehlt von 13 km bis 16 km?|Zusammen sind es 16 Kilometer. Jeder zusätzliche Kilometer über drei hinaus macht die gemeinsame Fahrt länger.|Mit vier Kilometern Umweg wären es 17 Kilometer. Das ist ein Kilometer zu viel.
    bne-6-quellen-zusatz|0|Die Saftfirma fragt nur ihren Fanclub. 18 von 20 mögen den Saft. Das beweist, dass 90 Prozent aller Kinder der Schweiz den Saft mögen.|Vergleiche die befragte Gruppe mit der Gruppe in der Behauptung.|Die 90 Prozent gelten für die Befragten. Die Fans einer Firma vertreten nicht automatisch alle Kinder der Schweiz.|Der Schülerrat möchte wissen, wie die ganze Schule das Pausenangebot findet. Wie würdest du die Umfrage planen und das Ergebnis beschreiben?|Ich lade alle Klassen ein, auch Kinder, die das Angebot selten nutzen. Ich nenne die Zahl der Antworten und sage, welcher Anteil der Befragten zufrieden war.|Belegt die Umfrage im Fanclub, wie alle Kinder in der Schweiz den Saft finden?|Ich frage nur Kinder auf dem beliebtesten Spielplatz und sage, so denken alle.|Ich frage Kinder aus der Schule.|Wie erreichst du verschiedene Gruppen und für wen gilt dein Ergebnis?|Alle Klassen können teilnehmen. Der Bericht nennt ausdrücklich die Gruppe, die geantwortet hat.|Du weisst nicht, ob dort alle Gruppen der Schule vertreten sind. Die Antworten zeigen zuerst, was die befragten Kinder denken.
    """#
}

/// Drei fremde Antworten zur selben Frage. Eine unvollständige Idee
/// bekommt eine Rückfrage. Von einer Zeichnung wird nichts abgeleitet.
public struct Antwortvergleich: Sendable, Equatable {
    public enum Urteil: String, CaseIterable, Sendable {
        case passt, falsch, offen
        public var titel: String {
            switch self {
            case .passt: "Das passt"
            case .falsch: "Das passt nicht"
            case .offen: "Da fehlt noch etwas"
            }
        }
    }

    private struct Karte: Equatable, Sendable {
        let antwort: String
        let urteil: Urteil
        let grund: String
    }

    public let lektion: String
    private let karten: [Karte]
    public private(set) var stelle = 0
    public private(set) var wahl: Urteil?
    public private(set) var geprüft = false

    fileprivate init?(lektion: String, reihenfolge: Int, beispiel: String, grund: String,
                      gegen: String, irrtum: String, offen: String, nachfrage: String) {
        let fälle = [Karte(antwort: beispiel, urteil: .passt, grund: grund),
                     Karte(antwort: gegen, urteil: .falsch, grund: irrtum),
                     Karte(antwort: offen, urteil: .offen, grund: nachfrage)]
        let ordnungen = [[0, 1, 2], [0, 2, 1], [1, 0, 2], [1, 2, 0], [2, 0, 1], [2, 1, 0]]
        guard ordnungen.indices.contains(reihenfolge) else { return nil }
        self.lektion = lektion
        karten = ordnungen[reihenfolge].map { fälle[$0] }
    }

    public var nummer: Int { stelle + 1 }
    public var antwort: String { karten[stelle].antwort }
    public var letzte: Bool { stelle + 1 == karten.count }
    public var beendet: Bool { letzte && geprüft }
    public var einordnung: Urteil? { geprüft ? karten[stelle].urteil : nil }
    public var bedienung: String {
        if beendet { return "Alle drei Ideen sind besprochen. Vergleiche sie mit deiner eigenen Idee." }
        if geprüft { return "Tippe auf den Pfeil zur nächsten Idee." }
        let antwort = wahl.map { "Du hast «" + $0.titel + "» gewählt. Du kannst noch wechseln oder deine Wahl prüfen." }
            ?? "Wähle und prüfe dann deine Wahl."
        return "Idee \(nummer) von drei. Oben mit Haken passt sie. In der Mitte mit Kreuz widerspricht sie der Aufgabe. Unten mit Fragezeichen fehlt noch etwas. " + antwort
    }
    public var erklärung: String? {
        guard let einordnung, let wahl else { return nil }
        let vergleich: String
        switch (wahl, einordnung) {
        case let (a, b) where a == b: vergleich = "Du hast die Beispielantwort passend eingeordnet."
        case (.falsch, .offen): vergleich = "Eine fehlende Angabe muss kein Fehler sein."
        case (.offen, .falsch): vergleich = "In dieser Idee steckt schon ein Widerspruch."
        case (.passt, .offen): vergleich = "Wir können noch nicht alles entscheiden."
        case (.passt, .falsch): vergleich = "Prüfe, was der Aufgabe widerspricht."
        default: vergleich = "Diese Beispielantwort ist eine mögliche Lösung."
        }
        let grund = karten[stelle].grund
        switch einordnung {
        case .passt: return vergleich + " Das passt. " + grund
        case .falsch: return vergleich + " Das passt nicht. " + grund
        case .offen: return vergleich + " Da fehlt noch etwas. Frag nach. " + grund
        }
    }

    public mutating func wählen(_ urteil: Urteil, für nr: Int) {
        if nr == nummer && !geprüft { wahl = urteil }
    }
    public mutating func prüfen(für nr: Int) {
        if nr == nummer && wahl != nil { geprüft = true }
    }
    public mutating func weiter(von nr: Int) {
        guard nr == nummer, geprüft, !letzte else { return }
        stelle += 1
        wahl = nil
        geprüft = false
    }
}
