import Foundation

/// Die zweite Frage bleibt an genau den Wortlaut der ursprünglichen
/// Kapitelaufgabe gebunden. Jede der drei Hilfen ist freiwillig.
public struct Kapitelschritt: Sendable, Equatable {
    public let id, frage, tipp, schritt, beispiel, prüfpunkt: String

    static func lesen(_ text: String) -> [String: Self]? {
        var liste = [String: Self]()
        for zeile in text.split(whereSeparator: \.isNewline) {
            let f = zeile.split(separator: "|", omittingEmptySubsequences: false).map(String.init)
            guard f.count == 6, liste[f[0]] == nil, !f[0].isEmpty,
                  Set(f.dropFirst()).count == 5,
                  f.dropFirst().allSatisfy({ (15...400).contains($0.count) &&
                      $0 == $0.trimmingCharacters(in: .whitespacesAndNewlines) }) else { return nil }
            liste[f[0]] = Self(id: f[0], frage: f[1], tipp: f[2], schritt: f[3], beispiel: f[4], prüfpunkt: f[5])
        }
        return liste.count == 64 ? liste : nil
    }

    private static let katalog = lesen(inhalt)

    public static func für(_ a: Transferaufgabe) -> Self? {
        guard let s = katalog?[a.id], s.frage == a.weiter else { return nil }
        return s
    }
}

public enum Kapitelhilfe: Int, Sendable, Equatable, Codable, CaseIterable {
    case tipp = 1, schritt, beispiel

    public var text: String {
        switch self {
        case .tipp: "Tipp"
        case .schritt: "Tipp und erster Schritt"
        case .beispiel: "Tipp, erster Schritt und Beispiel"
        }
    }
}

/// Der Entwurf bleibt beim Wechsel der ersten Selbstauskunft erreichbar.
/// Eine zugeklappte Hilfe bleibt eine bereits geöffnete Hilfe.
public struct Kapitelversuch: Sendable, Equatable {
    public private(set) var begonnen = false
    public private(set) var sichtbar: Kapitelhilfe?
    public private(set) var genutzt: Kapitelhilfe?
    public init() {}

    public var nächste: Kapitelhilfe? {
        guard begonnen else { return nil }
        return Kapitelhilfe(rawValue: (sichtbar?.rawValue ?? 0) + 1)
    }

    public mutating func beginnen() { begonnen = true }

    public mutating func weiter() {
        guard let stufe = nächste else { return }
        sichtbar = stufe
        if (genutzt?.rawValue ?? 0) < stufe.rawValue { genutzt = stufe }
    }

    public mutating func zudecken() { sichtbar = nil }

    public func zeigt(_ hilfe: Kapitelhilfe) -> Bool {
        (sichtbar?.rawValue ?? 0) >= hilfe.rawValue
    }
}

public extension Transfervergleich {
    /// Bei der nächsten Handlung zählt, was das Kind noch sieht.
    /// Die zuvor geöffneten Hilfen bleiben für den Eintrag vermerkt.
    func vorschlag(zu aufgabe: Transferaufgabe, tippOffen: Bool, beispielOffen: Bool) -> String? {
        switch einschätzung {
        case .gestützt:
            let zudecken = switch (tippOffen, beispielOffen) {
            case (true, true): "Decke den Tipp und das Beispiel zu. "
            case (true, false): "Decke den Tipp zu. "
            case (false, true): "Decke das Beispiel zu. "
            case (false, false): ""
            }
            return zudecken + "Zeig den entscheidenden Schritt noch einmal. " + aufgabe.prüfpunkt
        case .offen:
            switch (tippOffen, beispielOffen) {
            case (true, true): return "Decke das Beispiel zu. Probiere den ersten Schritt mit dem Tipp."
            case (true, false): return "Lies den Tipp noch einmal. Was kannst du als Erstes tun?"
            case (false, true): return "Suche im Beispiel den ersten Schritt. Decke das Beispiel zu und probiere es selbst."
            case (false, false): return "Lies noch einmal die Frage. Öffne den Tipp oder lass dir beim ersten Schritt helfen."
            }
        default: return vorschlag(zu: aufgabe)
        }
    }
}

/// Eine einzelne Frage zum ersten Auftrag. Weder die Antwort noch ein Entwurf
/// werden erfasst. Der zweite Auftrag hat weiterhin seine eigenen Hilfen.
public extension Transferaufgabe {
    var fragetipp: String? {
        switch (id, titel) {
        case ("mathematik-1-praxis-v1", "Zwei Wege zur nächsten Zehn"):
            "Lege erst nur die roten Kreise. Wie viele Plätze in den beiden Reihen sind noch frei?"
        case ("deutsch-1-praxis-v1", "Die Reimkiste"):
            "Sag Haus ganz langsam. Was hörst du, wenn du das erste Geräusch weglässt?"
        case ("nmg-1-praxis-v1", "Wer gehört zusammen?"):
            "Stell dir die Ente vor. Wer passt zu ihr im Wasser? Wer passt zu ihr wegen der Federn?"
        case ("informatik-1-praxis-v1", "Bring den Käfer heim"):
            "Halte den Finger nach zwei Pfeilen an. Wo ist das Haus von hier aus?"
        case ("musik-1-praxis-v1", "Töne mit Schwänzchen"):
            "Tippe mit dem Finger jeden Ton mit. Bei welchem bleibt dein Finger länger liegen?"
        case ("gestalten-1-praxis-v1", "Der müde und der wilde Wind"):
            "Fahre mit dem Finger ganz sanft über das Papier. Wie bewegt er sich bei einem Windstoss?"
        case ("technik-1-praxis-v1", "Das kleine Papierhaus"):
            "Schau auf den Tisch. Wo berührt das gefaltete Blatt den Tisch, wenn du es loslässt?"
        case ("sport-1-praxis-v1", "Zwei freie Inseln"):
            "Stell deinen Finger auf den Start. In welche Richtungen kommst du um den Stein herum?"
        case ("bne-1-praxis-v1", "Drei Rollen für vier"):
            "Lege für jedes Kind einen Knopf hin. Welcher Knopf hat in der ersten Runde noch keine Rolle?"
        case ("mathematik-2-praxis-v1", "Neun aus dem Vorrat"):
            "Zeichne die einzelnen Stäbchen neben die Bündel. Reichen sie schon zum Wegnehmen?"
        case ("deutsch-2-praxis-v1", "Zwei blaue Mützen"):
            "Stell dir vor, beide Mützen liegen vor dir. Woran erkennst du nur die erste?"
        case ("nmg-2-praxis-v1", "Wohin ist das Eis?"):
            "Fahre mit dem Finger um den Eiswürfel. Was siehst du jetzt dort, wo vorher der Teller trocken war?"
        case ("informatik-2-praxis-v1", "Die Zauberflocken"):
            "Du hast eine Waage. Welchen Teil der Aufschrift kannst du damit prüfen?"
        case ("musik-2-praxis-v1", "Wie laut ist der Puls?"):
            "Stell dir bei jedem Ton einen Punkt vor. In welcher Folge brauchst du verschieden grosse Punkte für die Lautstärke?"
        case ("gestalten-2-praxis-v1", "Die Überraschung am Rand"):
            "Folge der Schnur von der Hand weg. Was bleibt ausserhalb deines ersten Bildes?"
        case ("technik-2-praxis-v1", "Post für den Bären"):
            "Lege die Karte auf dein Blatt. Wo könnte sie beim Umdrehen herausrutschen?"
        case ("sport-2-praxis-v1", "Wer ist jetzt dran?"):
            "Leg einen Stein zu A. Bei welchem Signal wandert er zu B und bei welchem bleibt er liegen?"
        case ("bne-2-praxis-v1", "Ruhig oder laut?"):
            "Zeichne für jede Minute ein Kästchen. Wann braucht die Lesegruppe besonders viel Ruhe?"
        case ("mathematik-3-praxis-v1", "Teilen ist nicht immer gleich"):
            "Zeichne sechs leere Kreise. Was bedeutet die Sechs, wenn du stattdessen immer sechs Punkte einkreist?"
        case ("deutsch-3-praxis-v1", "Der fehlende Schritt"):
            "Dein Finger ist bei der Bank. Welche Angabe fehlt, damit er den Brunnen findet?"
        case ("englisch-3-praxis-v1", "Pack the bag"):
            "Zeichne für jeden Gegenstand ein leeres Feld. Welche Farbe hörst du zusammen mit dem ersten Gegenstand?"
        case ("franzoesisch-3-praxis-v1", "Bonjour à deux"):
            "Stell eine Figur für Lou auf. Wer spricht zuerst und wen stellt Lou danach vor?"
        case ("nmg-3-praxis-v1", "Der wandernde Schatten"):
            "Markiere den Fuss des Stabs in beiden Bildern. Wo liegt jeweils die Spitze des Schattens?"
        case ("informatik-3-praxis-v1", "Treppenroboter"):
            "Zeichne die Pfeile für eine einzige Runde. Auf welchem Feld beginnt die nächste Runde?"
        case ("musik-3-praxis-v1", "Der wiederkehrende Ruf"):
            "Zeige mit der Hand, ob der Anfang steigt oder fällt. Wann passt dieselbe Handbewegung wieder?"
        case ("gestalten-3-praxis-v1", "Wer steht vorne?"):
            "Fahre am Rand des vorderen Bildteils entlang. Welche Linie verschwindet dahinter?"
        case ("technik-3-praxis-v1", "Fehler im Papierband"):
            "Lies die zweite Reihe von links. Wo liegen zum ersten Mal zwei Streifen nacheinander gleich?"
        case ("sport-3-praxis-v1", "Übergabe im Feld"):
            "Zeige auf den Anfang und das Ende der Wechselzone. Wo müssen beide Finger beim Wechsel sein?"
        case ("bne-3-praxis-v1", "Der Apfel reist mit"):
            "Stell dir vor, ein Buch drückt gegen den Apfel. Was schützt ihn auf dem Weg?"
        case ("mathematik-4-praxis-v1", "Nah dran oder weit weg?"):
            "Markiere 598 und 603 auf einem leeren Zahlenstrahl. Welche runde Zahl liegt dazwischen?"
        case ("deutsch-4-praxis-v1", "Das trockene Heft"):
            "Unterstreiche nur, was du über Miras Schuhe und ihr Heft liest. Was davon musst du dir noch erklären?"
        case ("englisch-4-praxis-v1", "A busy café"):
            "Höre auf die Pause in der Bestellung. Welche Zahl nennt die Person nach der Korrektur?"
        case ("franzoesisch-4-praxis-v1", "Au marché"):
            "Lege vier Plättchen bereit. Wie viele kannst du nach der Antwort am Stand schon den Äpfeln zuordnen?"
        case ("nmg-4-praxis-v1", "Warum wächst die Bohne?"):
            "Zeichne für jeden Topf eine Spalte. Welche Bedingungen sind bei A und B verschieden?"
        case ("informatik-4-praxis-v1", "Das verrutschte Kreuz"):
            "Male erst das gewünschte Pluszeichen. Wie sieht die mittlere Reihe aus, wenn du sie von links nach rechts liest?"
        case ("musik-4-praxis-v1", "Platz auf Schlag drei"):
            "Klopfe vier gleich lange Schläge. Wie viel Zeit bleibt zwischen dem Beginn des dritten und des vierten?"
        case ("gestalten-4-praxis-v1", "Der Ball verschwindet"):
            "Wähle für den Ball ein kleines Erkennungszeichen. In welchen Bildern wäre es zu sehen?"
        case ("technik-4-praxis-v1", "Zwei Räder greifen ineinander"):
            "Lege den Finger ganz rechts an das linke Rad. Wohin bewegt sich dieser Punkt zu Beginn der Drehung?"
        case ("sport-4-praxis-v1", "Pass durch die Lücke"):
            "Fahre beide Passlinien von A aus nach. Auf welcher Linie triffst du auf D?"
        case ("bne-4-praxis-v1", "Ein Fest für alle"):
            "Zeichne den Weg des Gastes zu beiden Räumen. Welcher Preis gehört zu einem Raum, den alle erreichen?"
        case ("mathematik-5-praxis-v1", "Wer hat mehr Kuchen?"):
            "Lege die gleich langen Streifen links bündig aneinander. Wo enden die beiden Markierungen?"
        case ("deutsch-5-praxis-v1", "Stimmen aus dem Quartier"):
            "Welche Zahl steht im Tagebuch? Was genau hat die Person dort gezählt?"
        case ("englisch-5-praxis-v1", "The closed bridge"):
            "Streiche die gesperrte Brücke in deiner Skizze. Welche Station erreichst du vom Bahnhof aus noch?"
        case ("franzoesisch-5-praxis-v1", "Une invitation"):
            "Lege je ein Feld für Tag, Kinderzahl und Uhrzeit an. Nach welcher Information musst du zusätzlich fragen?"
        case ("nmg-5-praxis-v1", "Vorher und heute"):
            "Suche den Weg auf beiden Plänen. Was siehst du jeweils westlich davon?"
        case ("informatik-5-praxis-v1", "Die Grenzzahl"):
            "Setze genau zehn Punkte ein. Was zeigen die beiden Programme an dieser Grenze?"
        case ("musik-5-praxis-v1", "Ein Ruf kehrt zurück"):
            "Gib dem ersten Ruf ein Zeichen. Wann hörst du genau diesen Ruf wieder?"
        case ("gestalten-5-praxis-v1", "Ein Wald auf der Bühne"):
            "Kneife die Augen ein wenig zusammen. Welche Stelle fällt dir auf deiner Bühne zuerst auf?"
        case ("technik-5-praxis-v1", "Streifen im Stoff"):
            "Markiere die Musterrichtung mit einem Pfeil. Wohin zeigt er, wenn du das Teil drehst?"
        case ("sport-5-praxis-v1", "Eine Lücke entsteht"):
            "Ziehe die gerade Verbindung von A nach B. Welche Felder dieser Reihe kann D mit einem Schritt erreichen?"
        case ("bne-5-praxis-v1", "Die Klassenreise"):
            "Berechne zuerst die Kosten für zehn Kinder. Wie viel Geld bliebe für die anderen zehn?"
        case ("mathematik-6-praxis-v1", "Gleicher Durchschnitt?"):
            "Decke die äusseren Werte jeder geordneten Reihe ab. Welche zwei Zahlen liegen jeweils in der Mitte?"
        case ("deutsch-6-praxis-v1", "Ein Vorschlag im Klassenrat"):
            "Stell dir vor, du betreust den Hof. Welche Sorge steckt im Einwand?"
        case ("englisch-6-praxis-v1", "A change of plan"):
            "Notiere die erste und die geänderte Abfahrt getrennt. Mit welcher musst du die Ankunft vergleichen?"
        case ("franzoesisch-6-praxis-v1", "Changer le rendez-vous"):
            "Zeichne zwei Felder für Zeit und Ort. Welche Angabe schlägst du selbst vor und nach welcher wirst du gefragt?"
        case ("nmg-6-praxis-v1", "Drei heisse Tage"):
            "Trage auf einer Zeitlinie ein, wie lange jeweils gemessen wurde. Worüber geben nur drei Tage Auskunft?"
        case ("informatik-6-praxis-v1", "Wen hat die Umfrage erreicht?"):
            "Zeichne einen Kreis für die ganze Schule. Wo darin liegen die Personen, die tatsächlich gefragt wurden?"
        case ("musik-6-praxis-v1", "Dasselbe Motiv in anderem Gewand"):
            "Klopfe den Puls beider Fassungen mit. Was kannst du über das Tempo sagen, ohne schon auf die Tonhöhen zu achten?"
        case ("gestalten-6-praxis-v1", "Das Plakat aus der Ferne"):
            "Halte das Plakat weiter weg. Welche Information kannst du als Erstes noch lesen?"
        case ("technik-6-praxis-v1", "Reparieren oder ersetzen?"):
            "Markiere die nötige Zahl an Belastungen. Welche Möglichkeiten erreichen diese Marke?"
        case ("sport-6-praxis-v1", "Alle kommen an den Ball"):
            "Zeichne zuerst nur den ersten Pass. Wen erreicht A, wenn D den direkten Weg zu B sperrt?"
        case ("bne-6-praxis-v1", "Ein Platz, zwei Wünsche"):
            "Stell dir vor, du gehörst zur kleineren Gruppe. Woran würdest du merken, dass dein Wunsch berücksichtigt wird?"
        case ("mathematik-1-zug-v1", "Plätze im Zug"):
            "Zeichne zehn Plätze und besetze acht davon. Wie viele Plätze sind für Kinder aus dem zweiten Wagen noch frei?"
        case ("mathematik-5-garten-v1", "Der Zaun um den Garten"):
            "Zeichne den Zaun und markiere gleich lange Seiten mit derselben Farbe. Wie viel Zaun brauchst du für eine Länge und eine Breite zusammen?"
        default: nil
        }
    }
}

/// Der Zustand gilt nur beim aktuellen Besuch. Die Anzeige kann zugehen,
/// ohne dass sich die bereits gesehene Hilfe aus der Vorschau entfernt.
public struct KapitelFragetipp: Equatable, Sendable {
    public private(set) var sichtbar = false
    public private(set) var geöffnet = false

    public init() {}

    public mutating func wechseln(für aufgabe: Transferaufgabe) {
        guard aufgabe.fragetipp != nil else { return }
        sichtbar.toggle()
        if sichtbar { geöffnet = true }
    }

    public mutating func zudecken() { sichtbar = false }
}
