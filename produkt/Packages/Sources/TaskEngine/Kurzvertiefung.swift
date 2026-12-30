import Foundation

public extension Lernsuche.Treffer {
    struct Vertiefung: Equatable, Sendable {
        public let beispiel, grund, auftrag, probe: String
    }

    /// Ausschliesslich ein redaktionell festgelegtes Wort vorlesen.
    var originalton: String? {
        guard ausKatalog else { return nil }
        if case .wort(let paar) = art { return paar.original }
        guard case .kurzantwort(let name, _) = art else { return nil }
        switch (lektion.fach, name) {
        case (.englisch, "morning — der Morgen"): return "morning"
        case (.franzoesisch, "le matin — der Morgen"): return "le matin"
        case (.englisch, "a request — eine Bitte"): return "a request"
        case (.franzoesisch, "une demande — eine Bitte"): return "une demande"
        case (.englisch, "please — bitte"): return "please"
        case (.franzoesisch, "s’il te plaît — bitte"): return "s’il te plaît"
        default: return nil
        }
    }

    /// Nur feste Kombinationen aus Lektionskennung und Titel. Eine Zahl
    /// aus der Eingabe gelangt weder in den Katalog noch in die Übung.
    var vertiefung: Vertiefung? {
        guard case .kurzantwort(let name, _) = art else { return nil }
        switch (lektion.id, name) {
        case ("ma-2-teilen", "Gerade oder ungerade?"):
            return Vertiefung(
                beispiel: "Lege acht Steine in Paare. Es bleiben vier Paare. Nimm einen Stein weg. Nun sind es drei Paare und ein einzelner Stein.",
                grund: "Ein Paar hat zwei Teile. Gehen alle Teile zu zweit auf, ist die Zahl gerade. Bleibt ein Teil allein, ist sie ungerade.",
                auftrag: "Zeichne neun Punkte und kreise immer zwei zusammen ein. Was bleibt übrig? Füge einen Punkt hinzu. Was ändert sich?",
                probe: "Bei neun Punkten hast du vier Paare und einen einzelnen Punkt. Neun ist ungerade. Mit einem Punkt mehr hast du fünf vollständige Paare. Zehn ist gerade.")
        case ("mathematik-2-spiegel-zusatz", "Quadrat und Rechteck"):
            return Vertiefung(
                beispiel: "Ein Feld mit zwei mal zwei Kästchen und ein Feld mit drei mal zwei Kästchen haben beide vier rechte Winkel. Nur beim ersten sind alle Seiten gleich lang.",
                grund: "Vier rechte Winkel reichen für ein Rechteck. Für ein Quadrat müssen zusätzlich alle vier Seiten gleich lang sein.",
                auftrag: "Zeichne ein Rechteck aus vier mal zwei Kästchen. Ändere seine Breite so, dass ein Quadrat entsteht. Die Länge bleibt vier Kästchen.",
                probe: "Das Quadrat ist vier Kästchen lang und vier breit. Beide Figuren haben vier rechte Winkel.")
        case ("gestalten-1-form-v1", "Zähle die Ecken"):
            return Vertiefung(
                beispiel: "Drehe ein Dreieck auf die Spitze. Fahre den Rand ab. Der Weg knickt weiterhin an drei Ecken ab.",
                grund: "Beim Drehen kommt keine Ecke dazu und keine verschwindet. Figuren mit unterschiedlich vielen Ecken können daher nicht dieselbe Form haben.",
                auftrag: "Zeichne einen Kreis, ein Dreieck und ein Rechteck. Markiere jede Ecke mit einem Punkt. Welche Form bekommt keinen Punkt?",
                probe: "Am Kreis gibt es keine Ecke. Das Dreieck hat drei und das Rechteck vier.")
        case ("nmg-3-vertiefung-milch-v1", "Das Znüni"):
            return Vertiefung(
                beispiel: "In der grossen Pause am Morgen holt ein Kind ein Stück Brot aus seiner Dose. Das ist sein Znüni.",
                grund: "Für die Bezeichnung zählt die kleine Mahlzeit am Vormittag. Verschiedene Kinder können deshalb ganz unterschiedliche Dinge zum Znüni essen.",
                auftrag: "Eine Birne wird einmal in der Morgenpause und einmal nach der Schule am Nachmittag gegessen. Wann passt das Wort Znüni?",
                probe: "In der Morgenpause. Die Birne ist in beiden Beispielen gleich, die Tageszeit ändert sich.")
        case ("bne-3-verpackung-v1", "Das Guetzli"):
            return Vertiefung(
                beispiel: "Auf dem Teller liegt ein Guetzli. Eine zweite Person legt noch zwei Guetzli dazu.",
                grund: "Die Form «Guetzli» bleibt in Einzahl und Mehrzahl gleich. Die Zahl davor verrät, wie viele es sind.",
                auftrag: "Sag den Satz «Ich nehme ein Guetzli» so, dass du drei nimmst. Welches Wort änderst du?",
                probe: "Ich nehme drei Guetzli. «Ein» wird zu «drei». «Guetzli» bleibt gleich.")
        case ("ma-4-geld", "Das Billett"):
            return Vertiefung(
                beispiel: "Im Zug zeigt ein Kind der Kontrolleurin sein Billett. Am Kinoeingang zeigt es ein anderes Billett.",
                grund: "Beide Billette zeigen, wozu du berechtigt bist. Das eine gilt für eine Fahrt, das andere für einen Eintritt.",
                auftrag: "Auf einem Billett steht eine Zugstrecke, auf dem anderen ein Film und eine Reihe. Welches brauchst du im Kino?",
                probe: "Im Kino passt das Billett mit Film und Reihe. Die Zugstrecke gehört zum Fahrbillett.")
        case ("bne-4-reparatur-v1", "Das Velo"):
            return Vertiefung(
                beispiel: "«Ich fahre mit dem Velo zum See» kannst du auch so sagen. «Ich fahre mit dem Fahrrad zum See.»",
                grund: "Velo und Fahrrad bezeichnen hier dasselbe Fahrzeug. Beim Treten bewegen sich die Pedale und treiben das Velo an.",
                auftrag: "Zeichne ein Velo von der Seite. Wo setzt du die Füsse zum Treten auf? Zeige die Stelle.",
                probe: "Die Füsse kommen auf die Pedale. Zeige an deiner Zeichnung auch den Unterschied zwischen Pedal und Rad.")
        case ("ma-3-geld", "Das Rückgeld"):
            return Vertiefung(
                beispiel: "Ein Heft kostet drei Franken. Du gibst fünf Franken und erhältst zwei Franken zurück.",
                grund: "Der bezahlte Betrag besteht aus Preis und Rückgeld. Zählst du das Rückgeld zum Preis, kommst du zum gegebenen Betrag.",
                auftrag: "Ein Stift kostet vier Franken. Du bezahlst mit zehn Franken. Wie viel Rückgeld bekommst du? Prüfe mit einer Plusrechnung.",
                probe: "Du bekommst sechs Franken zurück. Vier Franken und sechs Franken ergeben zehn Franken.")
        case (_, "morning — der Morgen"), (_, "le matin — der Morgen"):
            guard lektion.fach == .englisch || lektion.fach == .franzoesisch else { return nil }
            return Vertiefung(
                beispiel: "«Der Morgen ist hell» nennt eine Tageszeit. «Wir kommen morgen» meint den nächsten Tag.",
                grund: "Der Artikel «der» kündigt hier ein Nomen an. Bei «wir kommen morgen» beschreibt das Wort, wann etwas geschieht.",
                auftrag: "In welchem Satz ist die Tageszeit gemeint? «Am Morgen lese ich.» Oder «Ich lese morgen.»",
                probe: "Im ersten Satz ist es die Tageszeit. Im zweiten geht es um den nächsten Tag.")
        case ("englisch-6-request-zusatz", "please — bitte"),
             ("franzoesisch-5-aide-zusatz", "s’il te plaît — bitte"):
            guard let wort = originalton else { return nil }
            let englisch = lektion.fach == .englisch
            let stift = englisch ? "A pencil" : "Un crayon"
            let apfel = englisch ? "An apple" : "Une pomme"
            return Vertiefung(
                beispiel: "«\(stift), \(wort).» heisst «Einen Bleistift, bitte.»",
                grund: "Mit «\(wort)» bittest du jemanden höflich um etwas. Auf Deutsch schreibst du «bitte» hier klein.",
                auftrag: "Du möchtest von einer Freundin einen Apfel. Wie bittest du sie höflich darum? Ergänze «\(apfel), …».",
                probe: "«\(apfel), \(wort).» heisst «Einen Apfel, bitte.»")
        case (_, "a request — eine Bitte"), (_, "une demande — eine Bitte"):
            guard lektion.fach == .englisch || lektion.fach == .franzoesisch else { return nil }
            return Vertiefung(
                beispiel: "«Ich habe eine Bitte» nennt einen Wunsch. In «Hilf mir bitte» ist das letzte Wort eine höfliche Ergänzung.",
                grund: "«Eine Bitte» ist ein Nomen. Das kleine «bitte» kann eine Aufforderung höflicher machen. Darum passen unterschiedliche Übersetzungen.",
                auftrag: "Wo ist ein Wunsch gemeint? «Darf ich bitte mitspielen?» Oder «Ich habe eine Bitte.»",
                probe: "Im zweiten Satz ist «eine Bitte» ein Wunsch. Im ersten Satz wird die Frage mit «bitte» höflicher.")
        default: return nil
        }
    }
}
