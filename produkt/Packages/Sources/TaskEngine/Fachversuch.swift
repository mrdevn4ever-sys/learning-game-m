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
    private let wege: [[Int]]
    private let grund: String

    public func prüfen(_ plan: [Int: Int]) -> Ergebnis {
        guard plan.count == felder.count, felder.indices.allSatisfy({ i in
            guard let wert = plan[i] else { return false }
            return felder[i].auswahl.indices.contains(wert)
        }) else { return .offen }

        // Erst wenn keine zulässige Fortsetzung mehr möglich ist, bekommt
        // das Kind einen Hinweis auf das betroffene Feld.
        var möglich = wege
        for i in felder.indices {
            möglich = möglich.filter { $0[i] == plan[i] }
            if möglich.isEmpty { return .überdenken(i) }
        }
        return .passend(grund)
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
                    ], wege: [[1, 0]],
                    grund: "Nur die Temperatur ändert sich. Eine andere Wassermenge könnte das Ergebnis ebenfalls verändern.")
            }
            return Fachversuch(
                auftrag: "Teste die Wassermenge. Beide Pflanzen wachsen gleich viel. Was lässt sich sagen?",
                felder: [
                    Feld("Licht und Wärme", ["Beides gleich halten", "Beides verändern"]),
                    Feld("Die zwei Wassermengen", ["Wasser wirkt nie", "Gleicher Zuwachs im Test"])
                ], wege: [[0, 1]],
                grund: "Der Vergleich gilt für diese Bedingungen und diese beiden Mengen.")
        case "informatik-1-muster-v2":
            if !selbst {
                return Fachversuch(
                    auftrag: "Lege Herz, Blatt zweimal. Prüfe auch das letzte Bild.",
                    felder: [
                        Feld("Platz 1", ["Herz", "Blatt"]),
                        Feld("Platz 2", ["Herz", "Blatt"]),
                        Feld("Platz 3", ["Herz", "Blatt"]),
                        Feld("Platz 4", ["Herz", "Blatt"])
                    ], wege: [[0, 1, 0, 1]],
                    grund: "Das zweite Paar wiederholt das erste von vorne.")
            }
            return Fachversuch(
                auftrag: "Erfinde ein Paar aus zwei verschiedenen Bildern. Lege es dann ein zweites Mal.",
                felder: [
                    Feld("Start", ["Kreis", "Stern"]),
                    Feld("Danach", ["Kreis", "Stern"]),
                    Feld("Wieder von vorne", ["Kreis", "Stern"]),
                    Feld("Schluss", ["Kreis", "Stern"])
                ], wege: [[0, 1, 0, 1], [1, 0, 1, 0]],
                grund: "Beide Formen kommen in jedem Paar in derselben Reihenfolge vor.")
        case "informatik-3-quelle-v2":
            if !selbst {
                return Fachversuch(
                    auftrag: "Der Laden wirbt mit «Die feinsten Gipfeli». Die Liste zeigt 2 Franken. Prüfe den Preis.",
                    felder: [
                        Feld("Wer wirbt?", ["Laden", "Kundin"]),
                        Feld("Was ist das Ziel?", ["Zeit melden", "Zum Kauf anregen"]),
                        Feld("Wo steht der Betrag?", ["Werbespruch", "Heutige Preisliste"])
                    ], wege: [[0, 1, 1]],
                    grund: "Die Werbung will zum Kauf anregen. Die Preisliste enthält eine nachprüfbare Angabe.")
            }
            return Fachversuch(
                auftrag: "Der Schiffsplan der Reederei nennt Steg 4. Ein Gast schreibt «Ein Traum!». Prüfe den Abfahrtsort.",
                felder: [
                    Feld("Quelle für den Steg", ["Gast", "Reederei"]),
                    Feld("Beleg", ["Fahrplan von heute", "Bewertung des Gastes"])
                ], wege: [[1, 0]],
                grund: "Den Abfahrtsort kannst du im Plan nachsehen. Der Gast beschreibt sein Erlebnis.")
        case "informatik-4-pixel-v2":
            if !selbst {
                return Fachversuch(
                    auftrag: "Fülle nach Code 101. Eine Eins bedeutet gefüllt.",
                    felder: [
                        Feld("Pixel 1", ["Leer", "Gefüllt"]),
                        Feld("Pixel 2", ["Leer", "Gefüllt"]),
                        Feld("Pixel 3", ["Leer", "Gefüllt"])
                    ], wege: [[1, 0, 1]],
                    grund: "Nur am zweiten Platz steht eine Null.")
            }
            return Fachversuch(
                auftrag: "Ändere 0110. Vertausche die Ziffern an Platz zwei und vier. Lege das neue Bild.",
                felder: [
                    Feld("Pixel 1", ["Leer", "Gefüllt"]),
                    Feld("Pixel 2", ["Leer", "Gefüllt"]),
                    Feld("Pixel 3", ["Leer", "Gefüllt"]),
                    Feld("Pixel 4", ["Leer", "Gefüllt"])
                ], wege: [[0, 0, 1, 1]],
                grund: "Eine gefüllte Stelle ist von Platz zwei auf Platz vier gewandert.")
        case "musik-1-paar-v2":
            if !selbst {
                return Fachversuch(
                    auftrag: "Lege die erste Vierergruppe der Spur ins Raster. Es klingt zweimal, wird still und klingt nochmals.",
                    felder: [
                        Feld("Schritt 1", ["Ton", "Still"]),
                        Feld("Schritt 2", ["Ton", "Still"]),
                        Feld("Schritt 3", ["Ton", "Still"]),
                        Feld("Schritt 4", ["Ton", "Still"])
                    ], wege: [[0, 0, 1, 0]],
                    grund: "Der leere Platz kommt direkt vor dem letzten Klang.")
            }
            return Fachversuch(
                auftrag: "Erfinde vier Schläge mit genau einer Pause. Lege sie an eine andere Stelle als in der ersten Gruppe, also nicht auf Platz drei.",
                felder: [
                    Feld("Schritt 1", ["Ton", "Still"]),
                    Feld("Schritt 2", ["Ton", "Still"]),
                    Feld("Schritt 3", ["Ton", "Still"]),
                    Feld("Schritt 4", ["Ton", "Still"])
                ], wege: [[1, 0, 0, 0], [0, 1, 0, 0], [0, 0, 0, 1]],
                grund: "Du kannst die Pause an den Anfang, an die zweite Stelle oder ans Ende verschieben.")
        case "musik-5-begriffe-v2":
            if !selbst {
                return Fachversuch(
                    auftrag: "Zeichne die zweite Fassung in vier Stärken. Jeder Ton ist stärker als der vorige.",
                    felder: [
                        Feld("Ton 1", ["Leise", "Mittel", "Kräftig", "Sehr kräftig"]),
                        Feld("Ton 2", ["Leise", "Mittel", "Kräftig", "Sehr kräftig"]),
                        Feld("Ton 3", ["Leise", "Mittel", "Kräftig", "Sehr kräftig"]),
                        Feld("Ton 4", ["Leise", "Mittel", "Kräftig", "Sehr kräftig"])
                    ], wege: [[0, 1, 2, 3]],
                    grund: "Die Punkte wachsen. Ihr Abstand bleibt gleich.")
            }
            return Fachversuch(
                auftrag: "Zeige eine leiser werdende Folge, die zum Schluss schneller wird.",
                felder: [
                    Feld("Punkte", ["Grösser", "Kleiner"]),
                    Feld("Abstand am Schluss", ["Kürzer", "Länger"])
                ], wege: [[1, 0]],
                grund: "Die Stärke nimmt ab und die Einsatzzeiten rücken zusammen.")
        case "musik-6-tempozahl-v2":
            if !selbst {
                return Fachversuch(
                    auftrag: "Das zweite Beispiel klingt doppelt so schnell. Lege dieselbe Figur kurz, kurz, lang in Pulsschlägen.",
                    felder: [
                        Feld("Ton 1", ["Ein Puls", "Zwei Pulse"]),
                        Feld("Ton 2", ["Ein Puls", "Zwei Pulse"]),
                        Feld("Ton 3", ["Ein Puls", "Zwei Pulse"])
                    ], wege: [[0, 0, 1]],
                    grund: "Der letzte Ton dauert weiterhin so lange wie die ersten beiden zusammen.")
            }
            return Fachversuch(
                auftrag: "Erfinde drei Töne für vier Schläge. Im halben Tempo soll die Figur dieselben vier Schläge belegen.",
                felder: [
                    Feld("Ton 1", ["Ein Puls", "Zwei Pulse"]),
                    Feld("Ton 2", ["Ein Puls", "Zwei Pulse"]),
                    Feld("Ton 3", ["Ein Puls", "Zwei Pulse"])
                ], wege: [[0, 0, 1], [0, 1, 0], [1, 0, 0]],
                grund: "Zwei kurze Töne und ein langer passen in beliebiger Reihenfolge auf vier Schläge.")
        case "musik-6-aufnahme-v2":
            if !selbst {
                return Fachversuch(
                    auftrag: "Zähle die Zeit ab dem ersten Ton der ersten Gruppe. In der zweiten Gruppe beginnt Ton zwei bei 3,6 Sekunden und endet bei 3,8. Ton drei beginnt bei 4,2. Markiere die Lücke.",
                    felder: [
                        Feld("Beginn", ["3,6 Sekunden", "3,8 Sekunden"]),
                        Feld("Ende", ["4,2 Sekunden", "4,8 Sekunden"])
                    ], wege: [[1, 0]],
                    grund: "Zwischen Tonende und dem nächsten Anfang liegen vier Zehntelsekunden.")
            }
            return Fachversuch(
                auftrag: "Fünf Töne sollen zuerst als zwei plus drei und dann als drei plus zwei erklingen. Verkürze je einen Ton.",
                felder: [
                    Feld("Erste Fassung", ["Ton 2", "Ton 3"]),
                    Feld("Zweite Fassung", ["Ton 2", "Ton 3"])
                ], wege: [[0, 1]],
                grund: "Eine Lücke trennt die erste Gruppe von der zweiten. Ihre Lage ändert die Gliederung.")
        case "gestalten-2-bildteil-v2":
            if !selbst {
                return Fachversuch(
                    auftrag: "Lass die Sonne zuerst links und dann rechts leuchten.",
                    felder: [
                        Feld("Bild A", ["Links", "Rechts"]),
                        Feld("Bild B", ["Links", "Rechts"])
                    ], wege: [[0, 1]],
                    grund: "Die Sonne wechselt die Seite. Welcher Hügel fällt dir jetzt auf?")
            }
            return Fachversuch(
                auftrag: "Zeige in einem Bild die ganze Sonne und im anderen nur die obere Hälfte.",
                felder: [
                    Feld("Bild A", ["Hoch", "Tief"]),
                    Feld("Bild B", ["Hoch", "Tief"])
                ], wege: [[0, 1], [1, 0]],
                grund: "Tief am Berg verschwindet ein Teil der Sonne. Ob sie gerade aufsteigt, bleibt deiner Geschichte überlassen.")
        case "gestalten-6-perspektive-v2":
            if !selbst {
                return Fachversuch(
                    auftrag: "Der Kreis soll vor dem Quadrat wirken. Nutze dafür die Grösse und die sichtbare Kante.",
                    felder: [
                        Feld("Grössere Form", ["Kreis", "Quadrat"]),
                        Feld("Liegt vorne", ["Kreis", "Quadrat"])
                    ], wege: [[0, 0]],
                    grund: "Der Kreis ist grösser und sein Rand bleibt bei der Überdeckung sichtbar.")
            }
            return Fachversuch(
                auftrag: "Lass das Quadrat durch beide Merkmale näher wirken.",
                felder: [
                    Feld("Grössere Form", ["Kreis", "Quadrat"]),
                    Feld("Liegt vorne", ["Kreis", "Quadrat"])
                ], wege: [[1, 1]],
                grund: "Grösse und ununterbrochener Rand verstärken gemeinsam die Wirkung des Quadrats.")
        case "gestalten-6-beleg-v2":
            if !selbst {
                return Fachversuch(
                    auftrag: "Prüfe die Sichtbarkeit eines hellen Mondes. Ordne Ausgangspunkt, Veränderung und Kontrolle.",
                    felder: [
                        Feld("Anfang", ["Heller Mond auf hellem Grund", "Kontur zeichnen", "Vergleichen"]),
                        Feld("Nächster Schritt", ["Vergleichen", "Kontur zeichnen", "Heller Mond auf hellem Grund"]),
                        Feld("Schluss", ["Kontur zeichnen", "Heller Mond auf hellem Grund", "Vergleichen"])
                    ], wege: [[0, 1, 2]],
                    grund: "Der Vergleich braucht das erste Bild und die veränderte Fassung.")
            }
            return Fachversuch(
                auftrag: "Ein Pfeil verschwindet zwischen Linien. Teste in zwei Einzelversuchen mehr Platz und mehr Breite.",
                felder: [
                    Feld("Fassung A", ["Linien entfernen", "Pfeil verbreitern"]),
                    Feld("Fassung B", ["Linien entfernen", "Pfeil verbreitern"])
                ], wege: [[0, 1], [1, 0]],
                grund: "Mit zwei verschiedenen Änderungen kannst du ihre Wirkungen getrennt vergleichen.")
        case "technik-3-messen-v2":
            if !selbst {
                return Fachversuch(
                    auftrag: "Probe A ist biegsam und bleibt gleich lang. B ist biegsam und dehnbar. Plane eine feste Schlaufe.",
                    felder: [
                        Feld("Band", ["A", "B"]),
                        Feld("Enden beim Vergleich", ["Verschieden weit überlappen", "Gleich weit überlappen"])
                    ], wege: [[0, 1]],
                    grund: "Das wenig dehnbare Band hält die Länge besser. Dieselbe Überlappung macht den Vergleich fair.")
            }
            return Fachversuch(
                auftrag: "Eine dehnbare Schlaufe soll wieder in ihre Ausgangsform zurückkehren.",
                felder: [
                    Feld("Probe", ["Steifes Band", "Elastisches Band"]),
                    Feld("Nach Loslassen prüfen", ["Alte Länge erreicht", "Farbe verändert"])
                ], wege: [[1, 0]],
                grund: "Ein elastisches Band sollte sich nach Entlastung wieder zusammenziehen.")
        case "technik-3-modell-v2":
            if !selbst {
                return Fachversuch(
                    auftrag: "Untersuche nur die Wirkung einer Längsfalte.",
                    felder: [
                        Feld("Papierform", ["Gleich", "Verschieden"]),
                        Feld("Knopf und Abstand", ["Gleich", "Verschieden"])
                    ], wege: [[1, 0]],
                    grund: "Ein anderer Abstand oder ein schwererer Knopf würde den Vergleich stören.")
            }
            return Fachversuch(
                auftrag: "Prüfe zwei verschiedene Randhöhen. Vergleiche, wie stark die Mitte nachgibt.",
                felder: [
                    Feld("Randhöhe", ["Gleich", "Verschieden"]),
                    Feld("Last platzieren", ["Jeweils in der Mitte", "Einmal am Rand"]),
                    Feld("Beobachtung", ["Farbe des Papiers", "Durchbiegung"])
                ], wege: [[1, 0, 1]],
                grund: "Die Mitte lässt sich bei gleicher Last am gleichen Ort vergleichen.")
        case "technik-5-muster-v2":
            if !selbst {
                return Fachversuch(
                    auftrag: "Prüfe zwei Pläne mit vier quadratischen Teilen auf neun Feldern. Alle Pfeile müssen nach oben zeigen.",
                    felder: [
                        Feld("Plan A", ["Block oben links", "Vier Ecken"]),
                        Feld("Plan B", ["Block oben links", "Vier Ecken"]),
                        Feld("Pfeile", ["Nach oben", "Abwechselnd"])
                    ], wege: [[0, 1, 0], [1, 0, 0]],
                    grund: "Beide lassen fünf Felder übrig. Jede freie Fläche hat eine andere Form.")
            }
            return Fachversuch(
                auftrag: "Spare unten rechts vier verbundene Felder als Quadrat aus. Belege vier andere Felder mit Pfeilen nach oben.",
                felder: [
                    Feld("Obere Reihe", ["Alle drei", "Nur links"]),
                    Feld("Mittlere Reihe", ["Links", "Mitte", "Rechts"]),
                    Feld("Richtung", ["Abwärts", "Aufwärts"])
                ], wege: [[0, 0, 1]],
                grund: "Drei Teile oben und eines links in der Mitte lassen unten rechts ein ganzes Quadrat frei.")
        case "technik-5-massstab-v2":
            if !selbst {
                return Fachversuch(
                    auftrag: "Eine Bank braucht austauschbare Füsse. Vergleiche zwei Verbindungen.",
                    felder: [
                        Feld("Erster Versuch", ["Feste Klebung", "Stecklasche"]),
                        Feld("Prüfung", ["Fuss wechseln", "Echte Traglast bestimmen"])
                    ], wege: [[1, 0]],
                    grund: "Nur das Lösen und erneute Einsetzen des Fusses lässt sich so direkt untersuchen.")
            }
            return Fachversuch(
                auftrag: "Prüfe, ob zwei Laschen das Wackeln vermindern.",
                felder: [
                    Feld("Unterschied", ["Zahl der Laschen", "Papier und Sitzbreite"]),
                    Feld("Belastung", ["Verschieden", "Gleich"])
                ], wege: [[0, 1]],
                grund: "Teste je eine Änderung unter vergleichbaren Bedingungen.")
        case "technik-6-verbrauch-v2":
            if !selbst {
                return Fachversuch(
                    auftrag: "Zwei gleich lange Stücke bilden 50 cm mit 6 cm Überlappung.",
                    felder: [
                        Feld("Je Stück", ["25 cm", "28 cm", "31 cm"]),
                        Feld("Überlappung abziehen", ["Einmal", "Zweimal"])
                    ], wege: [[1, 0]],
                    grund: "56 cm Gesamtlänge abzüglich 6 cm ergeben den fertigen Riemen.")
            }
            return Fachversuch(
                auftrag: "Drei Reste von 20, 20 und 22 cm liegen in einer Reihe. Jede Verbindung überlappt 6 cm.",
                felder: [
                    Feld("Verbindungen", ["Eine", "Zwei", "Drei"]),
                    Feld("Fertige Länge", ["44 cm", "50 cm", "56 cm"])
                ], wege: [[1, 1]],
                grund: "Zwei doppelte Abschnitte verkürzen 62 cm um insgesamt 12 cm.")
        case "sport-1-richtung-v2":
            if !selbst {
                return Fachversuch(
                    auftrag: "Wo rollt der Ball durch? Erst steht die Kiste links, dann rechts.",
                    felder: [
                        Feld("Kiste links", ["Links", "Rechts"]),
                        Feld("Kiste rechts", ["Links", "Rechts"])
                    ], wege: [[1, 0]],
                    grund: "Nach jedem Wechsel ist die andere Bahn frei.")
            }
            return Fachversuch(
                auftrag: "Beide Bahnen sind zu. Nimm eine Kiste weg und schicke den Ball durch die freie Bahn.",
                felder: [
                    Feld("Kiste wegnehmen", ["Links", "Rechts"]),
                    Feld("Ball rollen", ["Links", "Rechts"])
                ], wege: [[0, 0], [1, 1]],
                grund: "Der Ball rollt dort durch, wo du Platz gemacht hast.")
        case "sport-1-punkte-v2":
            if !selbst {
                return Fachversuch(
                    auftrag: "Zuerst zählt nur ganz dahinter. Danach zählt auch die Linie. Prüfe den Ball auf der Linie.",
                    felder: [
                        Feld("Zuerst", ["Zählt", "Zählt nicht"]),
                        Feld("Danach", ["Zählt", "Zählt nicht"])
                    ], wege: [[1, 0]],
                    grund: "Der Ball bleibt liegen. Nur die Regel ist anders.")
            }
            return Fachversuch(
                auftrag: "Ein Ball liegt erst ganz hinter der Linie. Die Linie wandert hinter den Ball. Nur ganz dahinter zählt.",
                felder: [
                    Feld("Vorher", ["Zählt", "Zählt nicht"]),
                    Feld("Danach", ["Zählt", "Zählt nicht"])
                ], wege: [[0, 1]],
                grund: "Der Ball liegt nun vor der neuen Linie.")
        case "sport-2-wechsel-v2":
            if !selbst {
                return Fachversuch(
                    auftrag: "Adi sucht zuerst. Beim Stern bleibt alles gleich. Beim Kreis tauschen die beiden.",
                    felder: [
                        Feld("Nach dem Stern sucht", ["Adi", "Sam"]),
                        Feld("Nach dem Kreis sucht", ["Adi", "Sam"])
                    ], wege: [[0, 1]],
                    grund: "Erst der Kreis ändert die Rollen.")
            }
            return Fachversuch(
                auftrag: "Adi sucht zuerst. Beim Dreieck tauschen die beiden. Es erscheint zweimal.",
                felder: [
                    Feld("Nach dem ersten sucht", ["Adi", "Sam"]),
                    Feld("Nach dem zweiten sucht", ["Adi", "Sam"])
                ], wege: [[1, 0]],
                grund: "Zwei Wechsel führen zu den Rollen vom Anfang.")
        case "sport-3-staffel-v2":
            if !selbst {
                return Fachversuch(
                    auftrag: "Markiere den vereinbarten Wechsel im gelben Feld. Beide Laufwege führen zum Ziel rechts.",
                    felder: [
                        Feld("Ort", ["Vor dem Feld", "Im Feld"]),
                        Feld("Laufrichtung", ["Beide nach rechts", "Aufeinander zu"])
                    ], wege: [[1, 0]],
                    grund: "Im Feld kommen die Wege in derselben Richtung zusammen.")
            }
            return Fachversuch(
                auftrag: "Das Wechselfeld liegt jetzt hinter der Kurve. «Jetzt» bedeutet übergeben.",
                felder: [
                    Feld("Gemeinsamer Abschnitt", ["Vor der Kurve", "Hinter der Kurve"]),
                    Feld("Signal dort", ["Warten", "Jetzt"])
                ], wege: [[1, 1]],
                grund: "Beide müssen das neue Feld erreicht haben, bevor das Zeichen gilt.")
        case "sport-3-bogen-v2":
            if !selbst {
                return Fachversuch(
                    auftrag: "Vor dir steht der Baum, die Bank ist rechts. Zur Bank ist gesperrt. Der direkte Weg zum Baum ist offen.",
                    felder: [
                        Feld("Bank auf dem Plan", ["Links", "Rechts"]),
                        Feld("Erster Weg", ["Geradeaus", "Zur Bank"])
                    ], wege: [[1, 0]],
                    grund: "Die Bank rechts hilft beim Ausrichten. Der freie Weg führt gerade zum Baum.")
            }
            return Fachversuch(
                auftrag: "Der Baum steht immer noch vorne, die Bank rechts. Jetzt ist nur der direkte Weg zum Baum gesperrt.",
                felder: [
                    Feld("Erster Abschnitt", ["Zur Bank", "Geradeaus zum Baum"]),
                    Feld("Von der Bank aus", ["Zurück zum Start", "Zum Baum"])
                ], wege: [[0, 1]],
                grund: "Beide Abschnitte des Umwegs sind frei.")
        case "sport-4-beobachtung-v2":
            if !selbst {
                return Fachversuch(
                    auftrag: "Setze zwei gleich lange Schritte. Gehe erst nach rechts und ende wieder am Start.",
                    felder: [
                        Feld("Schritt 1", ["Links", "Rechts"]),
                        Feld("Schritt 2", ["Links", "Rechts"])
                    ], wege: [[1, 0]],
                    grund: "Der zweite Schritt führt in Gegenrichtung zurück.")
            }
            return Fachversuch(
                auftrag: "Beide Schritte gehen nach rechts. Beim zweiten geht die Figur in die Hocke. Vergleiche den zweiten mit dem ersten.",
                felder: [
                    Feld("Richtung", ["Gleich", "Geändert"]),
                    Feld("Höhe", ["Gleich", "Geändert"])
                ], wege: [[0, 1]],
                grund: "Die Füsse folgen demselben Weg. Der Kopf bewegt sich tiefer.")
        case "sport-5-rhythmus-v2":
            if !selbst {
                return Fachversuch(
                    auftrag: "Die zweite Gruppe klingt leicht, leicht, stark, leicht. Setze nur auf den Akzent einen grossen Schritt.",
                    felder: [
                        Feld("Schlag 1", ["Klein", "Gross"]),
                        Feld("Schlag 2", ["Klein", "Gross"]),
                        Feld("Schlag 3", ["Klein", "Gross"]),
                        Feld("Schlag 4", ["Klein", "Gross"])
                    ], wege: [[0, 0, 1, 0]],
                    grund: "In der zweiten Gruppe fällt die Betonung auf den dritten Schlag.")
            }
            return Fachversuch(
                auftrag: "Betone die Plätze zwei und vier mit grossen Bewegungen.",
                felder: [
                    Feld("Schlag 1", ["Klein", "Gross"]),
                    Feld("Schlag 2", ["Klein", "Gross"]),
                    Feld("Schlag 3", ["Klein", "Gross"]),
                    Feld("Schlag 4", ["Klein", "Gross"])
                ], wege: [[0, 1, 0, 1]],
                grund: "Auf jede kleine Bewegung folgt eine grosse.")
        case "sport-6-teilung-v2":
            if !selbst {
                return Fachversuch(
                    auftrag: "Vier Zonen in einer Reihe. Ball in 2, Deckung in 4. Plane zwei verschiedene freie Pässe von 2 aus.",
                    felder: [
                        Feld("Erstes Ziel", ["Zone 1", "Zone 3", "Zone 4"]),
                        Feld("Zweites Ziel", ["Zone 1", "Zone 3", "Zone 4"])
                    ], wege: [[0, 1], [1, 0]],
                    grund: "Die Zonen links und rechts neben dem Ball sind beide frei. Das Ziel in 4 wäre gedeckt.")
            }
            return Fachversuch(
                auftrag: "Vier Zonen in einer Reihe. Ball in 2, Deckung in 3, Ziel in 4. Verschiebe genau eine Figur und öffne den Pass.",
                felder: [
                    Feld("Neue Deckung", ["Zone 1", "Zone 3"]),
                    Feld("Neues Ziel", ["Zone 1", "Zone 4"])
                ], wege: [[0, 1], [1, 0]],
                grund: "Entweder verlässt die Deckung den Weg oder das Ziel wechselt auf die freie Seite.")
        case "sport-6-plan-v2":
            if !selbst {
                return Fachversuch(
                    auftrag: "Passe zum freien Ziel. Du blickst bei jedem Versuch zuerst nach vorne.",
                    felder: [
                        Feld("Deckung vorne", ["Direkt nach vorne", "Drehen und zurückspielen"]),
                        Feld("Deckung hinten", ["Direkt nach vorne", "Drehen und zurückspielen"])
                    ], wege: [[1, 0]],
                    grund: "Die Richtung mit dem freien Weg entscheidet über die Drehung.")
            }
            return Fachversuch(
                auftrag: "Beide Ziele sind gedeckt. Eine Person löst sich zur Seite und der neue Weg wird frei.",
                felder: [
                    Feld("Beide gedeckt", ["Abwarten", "Direkt passen"]),
                    Feld("Weg zur Seite frei", ["Weiter zum gedeckten Ziel", "Seitlich abspielen"])
                ], wege: [[0, 1]],
                grund: "Erst die neue Position öffnet eine freie Linie für den Pass.")
        default: return nil
        }
    }
}
