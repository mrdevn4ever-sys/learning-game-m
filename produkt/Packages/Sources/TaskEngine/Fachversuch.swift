/// Ein frei veränderbarer Plan, getrennt von der bewerteten Spielrunde.
/// Geprüft werden nur die gewählten Felder. Handlungen ausserhalb des
/// Bildschirms und die offene Begründung bleiben beim Kind.
public struct Fachversuch: Sendable {
    public struct Feld: Sendable {
        public let titel: String
        public let auswahl: [String]

        fileprivate init(_ titel: String, _ auswahl: [String]) {
            self.titel = titel
            self.auswahl = auswahl
        }
    }

    public enum Ergebnis: Equatable, Sendable {
        case offen
        case überdenken(Int)
        case passend(String)
    }

    public let auftrag: String
    public let felder: [Feld]
    // Bei mehreren Lösungen erklärt der Text genau die gewählte Fassung.
    // Eine Wahl ist weder eine Selbstauskunft noch eine beobachtete Ausführung.
    private let wege: [(wahl: [Int], grund: String)]

    public func prüfen(_ plan: [Int: Int]) -> Ergebnis {
        guard plan.count == felder.count, felder.indices.allSatisfy({ i in
            guard let wert = plan[i] else { return false }
            return felder[i].auswahl.indices.contains(wert)
        }) else { return .offen }

        // Erst wenn keine zulässige Fortsetzung mehr möglich ist, bekommt
        // das Kind einen Hinweis auf das betroffene Feld.
        var möglich = wege
        for i in felder.indices {
            möglich = möglich.filter { $0.wahl[i] == plan[i] }
            if möglich.isEmpty { return .überdenken(i) }
        }
        guard möglich.count == 1, let weg = möglich.first else { return .offen }
        return .passend(weg.grund)
    }

    public static func für(_ id: String, teil: Lernseite.Teil) -> Fachversuch? {
        guard teil != .verstehen else { return nil }
        let selbst = teil == .selbst
        switch id {
        case "nmg-4-vergleich-v2":
            if !selbst {
                return Fachversuch(
                    auftrag: "Teste Wärme bei zwei gleichen Töpfen. Wähle nur einen Unterschied.",
                    felder: [
                        Feld("Temperatur", ["Gleich", "Anders"]),
                        Feld("Wasser", ["Gleich", "Anders"])
                    ], wege: [
                        ([1, 0], "Nur die Temperatur ändert sich. Eine andere Wassermenge könnte das Ergebnis ebenfalls verändern.")
                    ])
            }
            return Fachversuch(
                auftrag: "Teste die Wassermenge. Beide Pflanzen wachsen gleich viel. Was lässt sich sagen?",
                felder: [
                    Feld("Licht und Wärme", ["Beides gleich halten", "Beides verändern"]),
                    Feld("Die zwei Wassermengen", ["Wasser wirkt nie", "Gleicher Zuwachs im Test"])
                ], wege: [
                    ([0, 1], "Licht und Wärme bleiben gleich. Der gleiche Zuwachs gilt nur für diese beiden Wassermengen unter diesen Bedingungen.")
                ])
        case "informatik-1-muster-v2":
            if !selbst {
                return Fachversuch(
                    auftrag: "Lege Herz, Blatt zweimal. Prüfe auch das letzte Bild.",
                    felder: [
                        Feld("Platz 1", ["Herz", "Blatt"]),
                        Feld("Platz 2", ["Herz", "Blatt"]),
                        Feld("Platz 3", ["Herz", "Blatt"]),
                        Feld("Platz 4", ["Herz", "Blatt"])
                    ], wege: [
                        ([0, 1, 0, 1], "Auf Herz folgt Blatt. Genau dieses Paar kommt noch einmal.")
                    ])
            }
            return Fachversuch(
                auftrag: "Erfinde ein Paar aus zwei verschiedenen Bildern. Lege es dann ein zweites Mal.",
                felder: [
                    Feld("Start", ["Kreis", "Stern"]),
                    Feld("Danach", ["Kreis", "Stern"]),
                    Feld("Wieder von vorne", ["Kreis", "Stern"]),
                    Feld("Schluss", ["Kreis", "Stern"])
                ], wege: [
                    ([0, 1, 0, 1], "Kreis, Stern und noch einmal Kreis, Stern. Das zweite Paar hat dieselbe Reihenfolge."),
                    ([1, 0, 1, 0], "Stern, Kreis und noch einmal Stern, Kreis. Das zweite Paar hat dieselbe Reihenfolge.")
                ])
        case "informatik-3-quelle-v2":
            if !selbst {
                return Fachversuch(
                    auftrag: "Der Laden wirbt mit «Die feinsten Gipfeli». Die Liste zeigt 2 Franken. Prüfe den Preis.",
                    felder: [
                        Feld("Wer wirbt?", ["Laden", "Kundin"]),
                        Feld("Was ist das Ziel?", ["Zeit melden", "Zum Kauf anregen"]),
                        Feld("Wo steht der Betrag?", ["Werbespruch", "Heutige Preisliste"])
                    ], wege: [
                        ([0, 1, 1], "Der Laden will verkaufen. Die 2 Franken kannst du in der heutigen Preisliste prüfen.")
                    ])
            }
            return Fachversuch(
                auftrag: "Der Schiffsplan der Reederei nennt Steg 4. Ein Gast schreibt «Ein Traum!». Prüfe den Abfahrtsort.",
                felder: [
                    Feld("Quelle für den Steg", ["Gast", "Reederei"]),
                    Feld("Beleg", ["Fahrplan von heute", "Bewertung des Gastes"])
                ], wege: [
                    ([1, 0], "Der heutige Fahrplan der Reederei nennt Steg 4. Der Gast beschreibt sein Erlebnis.")
                ])
        case "informatik-4-pixel-v2":
            if !selbst {
                return Fachversuch(
                    auftrag: "Fülle nach Code 101. Eine Eins bedeutet gefüllt.",
                    felder: [
                        Feld("Pixel 1", ["Leer", "Gefüllt"]),
                        Feld("Pixel 2", ["Leer", "Gefüllt"]),
                        Feld("Pixel 3", ["Leer", "Gefüllt"])
                    ], wege: [
                        ([1, 0, 1], "Die beiden Einsen füllen das erste und das letzte Feld. In der Mitte steht die Null für ein leeres Feld.")
                    ])
            }
            return Fachversuch(
                auftrag: "Ändere 0110. Vertausche die Ziffern an Platz zwei und vier. Lege das neue Bild.",
                felder: [
                    Feld("Pixel 1", ["Leer", "Gefüllt"]),
                    Feld("Pixel 2", ["Leer", "Gefüllt"]),
                    Feld("Pixel 3", ["Leer", "Gefüllt"]),
                    Feld("Pixel 4", ["Leer", "Gefüllt"])
                ], wege: [
                    ([0, 0, 1, 1], "Nach dem Tausch steht die Eins von Platz zwei auf Platz vier. Dein neues Bild zeigt 0011.")
                ])
        case "musik-1-paar-v2":
            if !selbst {
                return Fachversuch(
                    auftrag: "Lege die erste Vierergruppe der Spur ins Raster. Es klingt zweimal, wird still und klingt nochmals.",
                    felder: [
                        Feld("Schritt 1", ["Ton", "Still"]),
                        Feld("Schritt 2", ["Ton", "Still"]),
                        Feld("Schritt 3", ["Ton", "Still"]),
                        Feld("Schritt 4", ["Ton", "Still"])
                    ], wege: [
                        ([0, 0, 1, 0], "In deinem Raster bleibt Platz drei still. Davor stehen zwei Töne und danach noch einer.")
                    ])
            }
            return Fachversuch(
                auftrag: "Erfinde vier Schläge mit genau einer Pause. Lege sie an eine andere Stelle als in der ersten Gruppe, also nicht auf Platz drei.",
                felder: [
                    Feld("Schritt 1", ["Ton", "Still"]),
                    Feld("Schritt 2", ["Ton", "Still"]),
                    Feld("Schritt 3", ["Ton", "Still"]),
                    Feld("Schritt 4", ["Ton", "Still"])
                ], wege: [
                    ([1, 0, 0, 0], "Deine Pause steht am Anfang. Dann folgen drei Töne."),
                    ([0, 1, 0, 0], "Deine Pause steht an zweiter Stelle. Ein Ton davor, zwei danach."),
                    ([0, 0, 0, 1], "Deine Pause steht am Ende. Davor stehen drei Töne.")
                ])
        case "musik-5-begriffe-v2":
            if !selbst {
                return Fachversuch(
                    auftrag: "Zeichne die zweite Fassung in vier Stärken. Jeder Ton ist stärker als der vorige.",
                    felder: [
                        Feld("Ton 1", ["Leise", "Mittel", "Kräftig", "Sehr kräftig"]),
                        Feld("Ton 2", ["Leise", "Mittel", "Kräftig", "Sehr kräftig"]),
                        Feld("Ton 3", ["Leise", "Mittel", "Kräftig", "Sehr kräftig"]),
                        Feld("Ton 4", ["Leise", "Mittel", "Kräftig", "Sehr kräftig"])
                    ], wege: [
                        ([0, 1, 2, 3], "Jeder Punkt ist grösser als der davor. Der Abstand bleibt gleich.")
                    ])
            }
            return Fachversuch(
                auftrag: "Zeige eine leiser werdende Folge, die zum Schluss schneller wird.",
                felder: [
                    Feld("Punkte", ["Grösser", "Kleiner"]),
                    Feld("Abstand am Schluss", ["Kürzer", "Länger"])
                ], wege: [
                    ([1, 0], "Die kleineren Punkte stehen für leisere Töne. Der kürzere Abstand am Schluss steht für ein schnelleres Tempo.")
                ])
        case "musik-6-tempozahl-v2":
            if !selbst {
                return Fachversuch(
                    auftrag: "Das zweite Beispiel klingt doppelt so schnell. Lege dieselbe Figur kurz, kurz, lang in Pulsschlägen.",
                    felder: [
                        Feld("Ton 1", ["Ein Puls", "Zwei Pulse"]),
                        Feld("Ton 2", ["Ein Puls", "Zwei Pulse"]),
                        Feld("Ton 3", ["Ein Puls", "Zwei Pulse"])
                    ], wege: [
                        ([0, 0, 1], "Die ersten zwei Töne brauchen je einen Schlag, der letzte zwei. Das Verhältnis bleibt auch im schnelleren Tempo gleich.")
                    ])
            }
            return Fachversuch(
                auftrag: "Erfinde drei Töne für vier Schläge. Im halben Tempo soll die Figur dieselben vier Schläge belegen.",
                felder: [
                    Feld("Ton 1", ["Ein Puls", "Zwei Pulse"]),
                    Feld("Ton 2", ["Ein Puls", "Zwei Pulse"]),
                    Feld("Ton 3", ["Ein Puls", "Zwei Pulse"])
                ], wege: [
                    ([0, 0, 1], "Der dritte Ton dauert zwei Schläge. Mit den beiden kurzen davor sind es auch im halben Tempo vier."),
                    ([0, 1, 0], "Der zweite Ton dauert zwei Schläge. Mit je einem davor und danach sind es auch im halben Tempo vier."),
                    ([1, 0, 0], "Der erste Ton dauert zwei Schläge. Mit den beiden kurzen danach sind es auch im halben Tempo vier.")
                ])
        case "musik-6-aufnahme-v2":
            if !selbst {
                return Fachversuch(
                    auftrag: "Zähle die Zeit ab dem ersten Ton der ersten Gruppe. In der zweiten Gruppe beginnt Ton zwei bei 3,6 Sekunden und endet bei 3,8. Ton drei beginnt bei 4,2. Markiere die Lücke.",
                    felder: [
                        Feld("Beginn", ["3,6 Sekunden", "3,8 Sekunden"]),
                        Feld("Ende", ["4,2 Sekunden", "4,8 Sekunden"])
                    ], wege: [
                        ([1, 0], "Vom Ende bei 3,8 Sekunden bis zum nächsten Einsatz bei 4,2 Sekunden sind es vier Zehntelsekunden.")
                    ])
            }
            return Fachversuch(
                auftrag: "Fünf Töne sollen zuerst als zwei plus drei und dann als drei plus zwei erklingen. Verkürze je einen Ton.",
                felder: [
                    Feld("Erste Fassung", ["Ton 2", "Ton 3"]),
                    Feld("Zweite Fassung", ["Ton 2", "Ton 3"])
                ], wege: [
                    ([0, 1], "In der ersten Fassung planst du die Lücke nach Ton zwei, in der zweiten nach Ton drei.")
                ])
        case "gestalten-2-bildteil-v2":
            if !selbst {
                return Fachversuch(
                    auftrag: "Lass die Sonne zuerst links und dann rechts leuchten.",
                    felder: [
                        Feld("Bild A", ["Links", "Rechts"]),
                        Feld("Bild B", ["Links", "Rechts"])
                    ], wege: [
                        ([0, 1], "Die Sonne wechselt von links nach rechts. Welcher Hügel fällt dir jetzt auf?")
                    ])
            }
            return Fachversuch(
                auftrag: "Zeige in einem Bild die ganze Sonne und im anderen nur die obere Hälfte.",
                felder: [
                    Feld("Bild A", ["Hoch", "Tief"]),
                    Feld("Bild B", ["Hoch", "Tief"])
                ], wege: [
                    ([0, 1], "In Bild A steht die Sonne hoch. In Bild B verdeckt der Berg ihre untere Hälfte."),
                    ([1, 0], "In Bild A verdeckt der Berg die untere Hälfte der Sonne. In Bild B steht sie hoch.")
                ])
        case "gestalten-6-perspektive-v2":
            if !selbst {
                return Fachversuch(
                    auftrag: "Der Kreis soll vor dem Quadrat wirken. Nutze dafür die Grösse und die sichtbare Kante.",
                    felder: [
                        Feld("Grössere Form", ["Kreis", "Quadrat"]),
                        Feld("Liegt vorne", ["Kreis", "Quadrat"])
                    ], wege: [
                        ([0, 0], "Der Kreis ist grösser und sein Rand bleibt bei der Überdeckung sichtbar.")
                    ])
            }
            return Fachversuch(
                auftrag: "Lass das Quadrat durch beide Merkmale näher wirken.",
                felder: [
                    Feld("Grössere Form", ["Kreis", "Quadrat"]),
                    Feld("Liegt vorne", ["Kreis", "Quadrat"])
                ], wege: [
                    ([1, 1], "Das Quadrat ist grösser und liegt vor dem Kreis. Sein ganzer Rand bleibt sichtbar. So kann es näher wirken.")
                ])
        case "gestalten-6-beleg-v2":
            if !selbst {
                return Fachversuch(
                    auftrag: "Prüfe die Sichtbarkeit eines hellen Mondes. Ordne Ausgangspunkt, Veränderung und Kontrolle.",
                    felder: [
                        Feld("Anfang", ["Heller Mond auf hellem Grund", "Kontur zeichnen", "Vergleichen"]),
                        Feld("Nächster Schritt", ["Vergleichen", "Kontur zeichnen", "Heller Mond auf hellem Grund"]),
                        Feld("Schluss", ["Kontur zeichnen", "Heller Mond auf hellem Grund", "Vergleichen"])
                    ], wege: [
                        ([0, 1, 2], "Im Plan kommt die Kontur nach dem hellen Mond. Erst dann kannst du beide Fassungen vergleichen.")
                    ])
            }
            return Fachversuch(
                auftrag: "Ein Pfeil verschwindet zwischen Linien. Teste in zwei Einzelversuchen mehr Platz und mehr Breite.",
                felder: [
                    Feld("Fassung A", ["Linien entfernen", "Pfeil verbreitern"]),
                    Feld("Fassung B", ["Linien entfernen", "Pfeil verbreitern"])
                ], wege: [
                    ([0, 1], "In A bekommt der Pfeil mehr Platz, in B wird er breiter. Welche Änderung hilft dir beim Erkennen?"),
                    ([1, 0], "In A wird der Pfeil breiter, in B bekommt er mehr Platz. Welche Änderung hilft dir beim Erkennen?")
                ])
        case "technik-3-messen-v2":
            if !selbst {
                return Fachversuch(
                    auftrag: "Probe A ist biegsam und bleibt gleich lang. B ist biegsam und dehnbar. Plane eine feste Schlaufe.",
                    felder: [
                        Feld("Band", ["A", "B"]),
                        Feld("Enden beim Vergleich", ["Verschieden weit überlappen", "Gleich weit überlappen"])
                    ], wege: [
                        ([0, 1], "Band A bleibt gleich lang. Wenn die Enden gleich weit überlappen, kannst du die Schlaufen vergleichen.")
                    ])
            }
            return Fachversuch(
                auftrag: "Eine dehnbare Schlaufe soll wieder in ihre Ausgangsform zurückkehren.",
                felder: [
                    Feld("Probe", ["Steifes Band", "Elastisches Band"]),
                    Feld("Nach Loslassen prüfen", ["Alte Länge erreicht", "Farbe verändert"])
                ], wege: [
                    ([1, 0], "Du wählst das elastische Band und die Länge als Merkmal. Erst nach dem Loslassen kannst du die Länge erneut messen.")
                ])
        case "technik-3-modell-v2":
            if !selbst {
                return Fachversuch(
                    auftrag: "Untersuche nur die Wirkung einer Längsfalte.",
                    felder: [
                        Feld("Papierform", ["Gleich", "Verschieden"]),
                        Feld("Knopf und Abstand", ["Gleich", "Verschieden"])
                    ], wege: [
                        ([1, 0], "Nur die Form ändert sich. Derselbe Knopf und derselbe Abstand machen den Vergleich fair.")
                    ])
            }
            return Fachversuch(
                auftrag: "Prüfe zwei verschiedene Randhöhen. Vergleiche, wie stark die Mitte nachgibt.",
                felder: [
                    Feld("Randhöhe", ["Gleich", "Verschieden"]),
                    Feld("Last platzieren", ["Jeweils in der Mitte", "Einmal am Rand"]),
                    Feld("Beobachtung", ["Farbe des Papiers", "Durchbiegung"])
                ], wege: [
                    ([1, 0, 1], "Bei beiden Randhöhen planst du die Last in der Mitte. Miss dort, wie weit sich das Papier unter derselben Last senkt.")
                ])
        case "technik-5-muster-v2":
            if !selbst {
                return Fachversuch(
                    auftrag: "Prüfe zwei Pläne mit vier quadratischen Teilen auf neun Feldern. Alle Pfeile müssen nach oben zeigen.",
                    felder: [
                        Feld("Plan A", ["Block oben links", "Vier Ecken"]),
                        Feld("Plan B", ["Block oben links", "Vier Ecken"]),
                        Feld("Pfeile", ["Nach oben", "Abwechselnd"])
                    ], wege: [
                        ([0, 1, 0], "In A liegt der Block oben links, in B sind die Ecken belegt. Bei beiden bleiben fünf Felder frei. Alle Pfeile zeigen nach oben."),
                        ([1, 0, 0], "In A sind die Ecken belegt, in B liegt der Block oben links. Bei beiden bleiben fünf Felder frei. Alle Pfeile zeigen nach oben.")
                    ])
            }
            return Fachversuch(
                auftrag: "Spare unten rechts vier verbundene Felder als Quadrat aus. Belege vier andere Felder mit Pfeilen nach oben.",
                felder: [
                    Feld("Obere Reihe", ["Alle drei", "Nur links"]),
                    Feld("Mittlere Reihe", ["Links", "Mitte", "Rechts"]),
                    Feld("Richtung", ["Abwärts", "Aufwärts"])
                ], wege: [
                    ([0, 0, 1], "Drei Teile oben und eines links in der Mitte lassen unten rechts ein ganzes Quadrat frei. Alle Pfeile zeigen nach oben.")
                ])
        case "technik-5-massstab-v2":
            if !selbst {
                return Fachversuch(
                    auftrag: "Eine Bank braucht austauschbare Füsse. Vergleiche zwei Verbindungen.",
                    felder: [
                        Feld("Erster Versuch", ["Feste Klebung", "Stecklasche"]),
                        Feld("Prüfung", ["Fuss wechseln", "Echte Traglast bestimmen"])
                    ], wege: [
                        ([1, 0], "Mit der Stecklasche kannst du den Fuss auswechseln. Wie viel Gewicht eine echte Bank trägt, bleibt offen.")
                    ])
            }
            return Fachversuch(
                auftrag: "Prüfe, ob zwei Laschen das Wackeln vermindern.",
                felder: [
                    Feld("Unterschied", ["Zahl der Laschen", "Papier und Sitzbreite"]),
                    Feld("Belastung", ["Verschieden", "Gleich"])
                ], wege: [
                    ([0, 1], "Nur die Zahl der Laschen ändert sich. Die Last bleibt gleich. Wie stark das Modell wackelt, zeigt erst der Versuch.")
                ])
        case "technik-6-verbrauch-v2":
            if !selbst {
                return Fachversuch(
                    auftrag: "Zwei gleich lange Stücke bilden 50 cm mit 6 cm Überlappung.",
                    felder: [
                        Feld("Je Stück", ["25 cm", "28 cm", "31 cm"]),
                        Feld("Überlappung abziehen", ["Einmal", "Zweimal"])
                    ], wege: [
                        ([1, 0], "Zweimal 28 cm sind 56 cm. Ziehst du die gemeinsame Strecke von 6 cm einmal ab, bleiben 50 cm.")
                    ])
            }
            return Fachversuch(
                auftrag: "Drei Reste von 20, 20 und 22 cm liegen in einer Reihe. Jede Verbindung überlappt 6 cm.",
                felder: [
                    Feld("Verbindungen", ["Eine", "Zwei", "Drei"]),
                    Feld("Fertige Länge", ["44 cm", "50 cm", "56 cm"])
                ], wege: [
                    ([1, 1], "Zwei Überlappungen von je 6 cm verkürzen 62 cm um insgesamt 12 cm. Im Plan bleiben 50 cm.")
                ])
        case "sport-1-richtung-v2":
            if !selbst {
                return Fachversuch(
                    auftrag: "Wo rollt der Ball durch? Erst steht die Kiste links, dann rechts.",
                    felder: [
                        Feld("Kiste links", ["Links", "Rechts"]),
                        Feld("Kiste rechts", ["Links", "Rechts"])
                    ], wege: [
                        ([1, 0], "Ist die Kiste links, ist rechts frei. Steht sie rechts, ist links frei.")
                    ])
            }
            return Fachversuch(
                auftrag: "Beide Bahnen sind zu. Nimm eine Kiste weg und schicke den Ball durch die freie Bahn.",
                felder: [
                    Feld("Kiste wegnehmen", ["Links", "Rechts"]),
                    Feld("Ball rollen", ["Links", "Rechts"])
                ], wege: [
                    ([0, 0], "Du planst den Weg links. Nimmst du dort die Kiste weg, ist die linke Bahn frei."),
                    ([1, 1], "Du planst den Weg rechts. Nimmst du dort die Kiste weg, ist die rechte Bahn frei.")
                ])
        case "sport-1-punkte-v2":
            if !selbst {
                return Fachversuch(
                    auftrag: "Zuerst zählt nur ganz dahinter. Danach zählt auch die Linie. Prüfe den Ball auf der Linie.",
                    felder: [
                        Feld("Zuerst", ["Zählt", "Zählt nicht"]),
                        Feld("Danach", ["Zählt", "Zählt nicht"])
                    ], wege: [
                        ([1, 0], "Der Ball liegt auf der Linie. Er zählt erst mit der zweiten Regel.")
                    ])
            }
            return Fachversuch(
                auftrag: "Ein Ball liegt erst ganz hinter der Linie. Die Linie wandert hinter den Ball. Nur ganz dahinter zählt.",
                felder: [
                    Feld("Vorher", ["Zählt", "Zählt nicht"]),
                    Feld("Danach", ["Zählt", "Zählt nicht"])
                ], wege: [
                    ([0, 1], "Zuerst liegt der Ball hinter der Linie und zählt. Vor der neuen Linie zählt er nicht mehr.")
                ])
        case "sport-2-wechsel-v2":
            if !selbst {
                return Fachversuch(
                    auftrag: "Adi sucht zuerst. Beim Stern bleibt alles gleich. Beim Kreis tauschen die beiden.",
                    felder: [
                        Feld("Nach dem Stern sucht", ["Adi", "Sam"]),
                        Feld("Nach dem Kreis sucht", ["Adi", "Sam"])
                    ], wege: [
                        ([0, 1], "Beim Stern sucht weiter Adi. Erst beim Kreis wechselt die Rolle zu Sam.")
                    ])
            }
            return Fachversuch(
                auftrag: "Adi sucht zuerst. Beim Dreieck tauschen die beiden. Es erscheint zweimal.",
                felder: [
                    Feld("Nach dem ersten sucht", ["Adi", "Sam"]),
                    Feld("Nach dem zweiten sucht", ["Adi", "Sam"])
                ], wege: [
                    ([1, 0], "Beim ersten Dreieck sucht Sam, beim zweiten wieder Adi. Zwei Wechsel führen zurück zum Anfang.")
                ])
        case "sport-3-staffel-v2":
            if !selbst {
                return Fachversuch(
                    auftrag: "Markiere den vereinbarten Wechsel im gelben Feld. Beide Laufwege führen zum Ziel rechts.",
                    felder: [
                        Feld("Ort", ["Vor dem Feld", "Im Feld"]),
                        Feld("Laufrichtung", ["Beide nach rechts", "Aufeinander zu"])
                    ], wege: [
                        ([1, 0], "Im Plan treffen sich beide Wege im gelben Feld. Beide zeigen nach rechts.")
                    ])
            }
            return Fachversuch(
                auftrag: "Das Wechselfeld liegt jetzt hinter der Kurve. «Jetzt» bedeutet übergeben.",
                felder: [
                    Feld("Gemeinsamer Abschnitt", ["Vor der Kurve", "Hinter der Kurve"]),
                    Feld("Signal dort", ["Warten", "Jetzt"])
                ], wege: [
                    ([1, 1], "Dein Zeichen «Jetzt» gehört hinter die Kurve. Erst dort kommen beide ins Wechselfeld.")
                ])
        case "sport-3-bogen-v2":
            if !selbst {
                return Fachversuch(
                    auftrag: "Vor dir steht der Baum, die Bank ist rechts. Zur Bank ist gesperrt. Der direkte Weg zum Baum ist offen.",
                    felder: [
                        Feld("Bank auf dem Plan", ["Links", "Rechts"]),
                        Feld("Erster Weg", ["Geradeaus", "Zur Bank"])
                    ], wege: [
                        ([1, 0], "Die Bank rechts hilft beim Ausrichten. Der freie Weg führt gerade zum Baum.")
                    ])
            }
            return Fachversuch(
                auftrag: "Der Baum steht immer noch vorne, die Bank rechts. Jetzt ist nur der direkte Weg zum Baum gesperrt.",
                felder: [
                    Feld("Erster Abschnitt", ["Zur Bank", "Geradeaus zum Baum"]),
                    Feld("Von der Bank aus", ["Zurück zum Start", "Zum Baum"])
                ], wege: [
                    ([0, 1], "Der Weg führt erst zur Bank und dann zum Baum. So umgeht dein Plan die Sperre.")
                ])
        case "sport-4-beobachtung-v2":
            if !selbst {
                return Fachversuch(
                    auftrag: "Setze zwei gleich lange Schritte. Gehe erst nach rechts und ende wieder am Start.",
                    felder: [
                        Feld("Schritt 1", ["Links", "Rechts"]),
                        Feld("Schritt 2", ["Links", "Rechts"])
                    ], wege: [
                        ([1, 0], "Im Plan folgt auf rechts ein gleich grosser Schritt nach links. Das führt zum Start zurück.")
                    ])
            }
            return Fachversuch(
                auftrag: "Beide Schritte gehen nach rechts. Beim zweiten geht die Figur in die Hocke. Vergleiche den zweiten mit dem ersten.",
                felder: [
                    Feld("Richtung", ["Gleich", "Geändert"]),
                    Feld("Höhe", ["Gleich", "Geändert"])
                ], wege: [
                    ([0, 1], "In beiden Bildern geht die Figur nach rechts. Im zweiten Bild ist der Kopf tiefer. Nur die Höhe ändert sich.")
                ])
        case "sport-5-rhythmus-v2":
            if !selbst {
                return Fachversuch(
                    auftrag: "Die zweite Gruppe klingt leicht, leicht, stark, leicht. Setze nur auf den Akzent einen grossen Schritt.",
                    felder: [
                        Feld("Schlag 1", ["Klein", "Gross"]),
                        Feld("Schlag 2", ["Klein", "Gross"]),
                        Feld("Schlag 3", ["Klein", "Gross"]),
                        Feld("Schlag 4", ["Klein", "Gross"])
                    ], wege: [
                        ([0, 0, 1, 0], "In deinem Plan ist nur der dritte Schritt gross. Dort liegt der Akzent.")
                    ])
            }
            return Fachversuch(
                auftrag: "Betone die Plätze zwei und vier mit grossen Bewegungen.",
                felder: [
                    Feld("Schlag 1", ["Klein", "Gross"]),
                    Feld("Schlag 2", ["Klein", "Gross"]),
                    Feld("Schlag 3", ["Klein", "Gross"]),
                    Feld("Schlag 4", ["Klein", "Gross"])
                ], wege: [
                    ([0, 1, 0, 1], "Dein Plan zeigt klein, gross, klein, gross. So liegen die grossen Bewegungen auf zwei und vier.")
                ])
        case "sport-6-teilung-v2":
            if !selbst {
                return Fachversuch(
                    auftrag: "Vier Zonen in einer Reihe. Ball in 2, Deckung in 4. Plane zwei verschiedene freie Pässe von 2 aus.",
                    felder: [
                        Feld("Erstes Ziel", ["Zone 1", "Zone 3", "Zone 4"]),
                        Feld("Zweites Ziel", ["Zone 1", "Zone 3", "Zone 4"])
                    ], wege: [
                        ([0, 1], "Zuerst planst du von 2 nach 1, dann von 2 nach 3. Beide Ziele sind frei, denn die Deckung steht in 4."),
                        ([1, 0], "Zuerst planst du von 2 nach 3, dann von 2 nach 1. Beide Ziele sind frei, denn die Deckung steht in 4.")
                    ])
            }
            return Fachversuch(
                auftrag: "Vier Zonen in einer Reihe. Ball in 2, Deckung in 3, Ziel in 4. Verschiebe genau eine Figur und öffne den Pass.",
                felder: [
                    Feld("Neue Deckung", ["Zone 1", "Zone 3"]),
                    Feld("Neues Ziel", ["Zone 1", "Zone 4"])
                ], wege: [
                    ([0, 1], "Die Deckung wechselt von 3 nach 1. Das Ziel bleibt in 4. Jetzt ist der Weg von 2 über 3 nach 4 frei."),
                    ([1, 0], "Das Ziel wechselt von 4 nach 1. Die Deckung bleibt in 3. Jetzt ist der Weg von 2 nach 1 frei.")
                ])
        case "sport-6-plan-v2":
            if !selbst {
                return Fachversuch(
                    auftrag: "Passe zum freien Ziel. Du blickst bei jedem Versuch zuerst nach vorne.",
                    felder: [
                        Feld("Deckung vorne", ["Direkt nach vorne", "Drehen und zurückspielen"]),
                        Feld("Deckung hinten", ["Direkt nach vorne", "Drehen und zurückspielen"])
                    ], wege: [
                        ([1, 0], "Ist vorne gedeckt, planst du eine Drehung nach hinten. Ist hinten gedeckt, bleibt der direkte Weg nach vorne frei.")
                    ])
            }
            return Fachversuch(
                auftrag: "Beide Ziele sind gedeckt. Eine Person löst sich zur Seite und der neue Weg wird frei.",
                felder: [
                    Feld("Beide gedeckt", ["Abwarten", "Direkt passen"]),
                    Feld("Weg zur Seite frei", ["Weiter zum gedeckten Ziel", "Seitlich abspielen"])
                ], wege: [
                    ([0, 1], "Bei zwei gedeckten Zielen wartest du im Plan ab. Erst die freie Linie zur Seite erlaubt den Pass.")
                ])
        default: return nil
        }
    }
}
