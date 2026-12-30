import Foundation

/// Gegenstand ist der kurze Text auf der Karte. Eine fehlende Angabe
/// erlaubt kein Urteil über die Welt. Diese Runde bleibt in der Ansicht.
public struct Quellenweg: Equatable, Sendable, Identifiable {
    public var id: String { karte.id }
    public enum Urteil: Int, CaseIterable, Sendable {
        case belegt, widerspricht, offen

        public var titel: String {
            switch self {
            case .belegt: "Das steht so im Text"
            case .widerspricht: "Der Text sagt etwas anderes"
            case .offen: "Dazu fehlt eine Angabe"
            }
        }
    }

    struct Satz: Equatable, Sendable {
        let stelle: String
        let aussagen: [String]
        let lücke: String
        let gegenbeleg: String
    }

    static func lesen(_ text: String) -> [String: Satz]? {
        let karten = Wissensbibliothek.nachID
        guard karten.count == 120 else { return nil }
        var liste = [String: Satz]()
        var texte = Set<String>()
        for zeile in text.split(whereSeparator: \.isNewline) {
            let f = zeile.split(separator: "|", omittingEmptySubsequences: false).map(String.init)
            guard f.count == 6, let k = karten[f[0]], liste[k.id] == nil,
                  f[1].count >= 8, k.beleg.contains(f[1]) else { return nil }
            for s in f.dropFirst(2) {
                guard (15...115).contains(s.count), s == s.trimmingCharacters(in: .whitespaces),
                      !s.contains("://"), !s.contains("@"), texte.insert(s).inserted else { return nil }
            }
            // Die passende Aussage kann einen anderen Teil der Karte erklären.
            // Etwa beantwortet das zweite Abstimmungsjahr keine Frage nach dem
            // ersten. Der vollständige Beleg bleibt in der Karte nachlesbar.
            let gegenbeleg: String
            switch k.id {
            // Natur und Kultur
            case "natur-tag":
                gegenbeleg = "Die Erde dreht sich jeden Tag um ihre Achse und braucht ein Jahr für den Weg um die Sonne."
            case "natur-jahreszeiten":
                gegenbeleg = "Die Grafiken zeigen, dass zur selben Zeit an verschiedenen Orten gegensätzliche Jahreszeiten herrschen."
            case "natur-mond":
                gegenbeleg = "Der Mond wirft Sonnenlicht zurück, und je nach Blickrichtung sehen wir unterschiedlich viel von der hellen Fläche."
            case "natur-verdunstung":
                gegenbeleg = "Auch unter dem Siedepunkt kann flüssiges Wasser zu Wasserdampf werden."
            case "natur-kondensation":
                gegenbeleg = "Der Text erklärt, wie Wolkentröpfchen entstehen, wenn sich feuchte Luft abkühlt."
            case "natur-regen":
                gegenbeleg = "Wenn Eiskristalle schmelzen, kann daraus Regen werden."
            case "natur-fuchs":
                gegenbeleg = "Die Raupen des Kleinen Fuchses fressen nur Brennnesseln."
            case "natur-raupe":
                gegenbeleg = "Die alte Haut der Raupe dehnt sich nur begrenzt und reisst auf, sodass die neue Haut zum Vorschein kommt."
            case "natur-falter":
                gegenbeleg = "Das Museum zählt vier Schritte und erklärt, wie sich der Körper in der Puppe verändert."
            case "natur-licht":
                gegenbeleg = "Die Seite unterscheidet direkte und indirekte Lichtquellen."
            case "natur-schatten":
                gegenbeleg = "Die Bilder zeigen den Schatten hinter dem Hindernis, also auf der Seite, die vom Licht wegzeigt."
            case "natur-spiegel":
                gegenbeleg = "Die Winkel zum Lot sind gleich gross und bei senkrechtem Lichteinfall sogar beide null Grad."
            case "kultur-wasserleitung":
                gegenbeleg = "Auf dem Weg von der Ergolz zum Wasserturm floss das Wasser ein Stück in einer unterirdischen Leitung."
            case "kultur-hypokaust":
                gegenbeleg = "Zwischen den Pfeilern blieb Platz für warme Luft."
            case "kultur-roemerbad":
                gegenbeleg = "Die Beschreibung der Baderäume nennt bei der Bodenheizung ausdrücklich eine Ausnahme."
            case "kultur-landessprachen":
                gegenbeleg = "Das EDA nennt vier Landessprachen und erwähnt daneben weitere Sprachen in der Schweiz."
            case "kultur-mundart":
                gegenbeleg = "Die Beschreibung erklärt, wie sich die Mundart je nach Region unterscheidet."
            case "kultur-biel":
                gegenbeleg = "Die gemeinsame Schreibweise steht auf Ortstafeln und auch in Fahrplänen."
            case "kultur-alphorn":
                gegenbeleg = "Die Erklärung verbindet die Biegung des Alphorns damit, wie die Tanne am Hang gewachsen ist."
            case "kultur-jodel":
                gegenbeleg = "Der Text nennt zwei verschiedene Formen, den Naturjodel und das zweiteilige Jodellied."
            case "kultur-kuhglocke":
                gegenbeleg = "Glocken halfen bei Nacht und im Nebel, die Weidetiere zu finden."
            case "kultur-bildausschnitt":
                gegenbeleg = "Schon die Wahl des Ausschnitts kann verändern, wie ein echtes Foto auf dich wirkt."
            case "kultur-klickkoeder":
                gegenbeleg = "Was im Titel zum Klicken verlockt, kann im Beitrag fehlen."
            case "kultur-fakt":
                gegenbeleg = "Im Quiz trennst du persönliche Meinungen von belegbaren Tatsachen."
            // Technik, Weltall, Erde, Gesellschaft und Umwelt
            case "technik-hebel":
                gegenbeleg = "Für das Gleichgewicht vergleichst du auf beiden Seiten Kraft mal Länge des Hebelarms."
            case "technik-seilrolle":
                gegenbeleg = "Beim Vergleich fester und loser Rollen erklärt der Text, welchen Einfluss die Reibung hat."
            case "technik-rampe":
                gegenbeleg = "Ziehst du gleichmässig längs der idealen Rampe, bleibt Zugkraft mal Weg gleich."
            case "weltall-sonne":
                gegenbeleg = "Im Sonnenkern verschmilzt Wasserstoff zu Helium und dabei wird Energie frei."
            case "weltall-mars":
                gegenbeleg = "Der Mars erscheint rötlich, weil sich Eisen in Mineralen im Boden mit Sauerstoff verbindet."
            case "weltall-saturn":
                gegenbeleg = "Einige Ringe des Saturn kreisen schneller als andere um den Planeten."
            case "wetter-wind":
                gegenbeleg = "Unterschiede im Luftdruck treiben die Luft an und die Erddrehung beeinflusst die Richtung des Windes."
            case "wetter-prognose":
                gegenbeleg = "Um die Unsicherheit der Vorhersage zu zeigen, werden die Startwerte leicht verändert."
            case "wetter-klima":
                gegenbeleg = "Für die genannten Klimamittel sammelt man Werte über viele Jahre."
            case "erde-gebirge":
                gegenbeleg = "Wo die Kontinente zusammenstossen, wird die Erdkruste im gezeigten Beispiel dicker."
            case "erde-erdbeben":
                gegenbeleg = "Die Blöcke verhaken sich und gleiten dann plötzlich aneinander vorbei."
            case "erde-vulkan":
                gegenbeleg = "Der Text beschreibt auch, wie die Schmelze austritt und danach erstarrt."
            case "schweiz-foederalismus":
                gegenbeleg = "Die Übersicht nennt 26 Kantone mit eigenen politischen Einrichtungen."
            case "schweiz-parlament":
                gegenbeleg = "Nationalrat und Ständerat sind als Kammern gleichgestellt."
            case "schweiz-abstimmung":
                gegenbeleg = "Das Portal unterscheidet Wahlen von Abstimmungen über Sachfragen."
            case "geschichte-quelle":
                gegenbeleg = "Was du aus der Quelle erfahren kannst, hängt auch von deiner Frage ab."
            case "geschichte-verfassung":
                gegenbeleg = "Das Bundesarchiv nennt für die Gewaltenteilung das Jahr 1848."
            case "geschichte-frauenstimmrecht":
                gegenbeleg = "Nach der Petition von 1929 kam 1959 die erste Abstimmung auf Bundesebene."
            case "karte-massstab":
                gegenbeleg = "Im Massstab eins zu fünfundzwanzigtausend bedeutet ein Zentimeter auf der Karte 250 Meter in der Landschaft."
            case "karte-hoehe":
                gegenbeleg = "Der Abstand der Höhenlinien gibt dir einen Hinweis darauf, wie steil das Gelände ist."
            case "karte-legende":
                gegenbeleg = "Die Legende erklärt neben den Farben auch Kartenzeichen und Abkürzungen."
            case "kunst-collage":
                gegenbeleg = "Bearden stellte aus verschiedenen Papieren Formen her und legte sie in Schichten übereinander."
            case "kunst-farbkreis":
                gegenbeleg = "Das Blatt nennt für den traditionellen Malfarbkreis drei Paare von Komplementärfarben."
            case "kunst-hochdruck":
                gegenbeleg = "Die erhöhten Stellen tragen die Farbe und die Vertiefungen bleiben frei."
            case "pflanzen-keimung":
                gegenbeleg = "Der Text zur Keimung erklärt, dass Samen Wasser brauchen."
            case "pflanzen-bestaeubung":
                gegenbeleg = "Neben dem Wind können auch Tiere Pollen vom Staubbeutel zur Narbe tragen."
            case "pflanzen-verbreitung":
                gegenbeleg = "Beim Löwenzahn ist der Fall gebremst und Luftströmungen können den Samen mittragen."
            case "wald-totholz":
                gegenbeleg = "Zum Totholz nennt der Text ausser Käfern auch Pilze."
            case "wald-pilz":
                gegenbeleg = "Beim Austausch wird der Wurzelpilz mit Zucker versorgt."
            case "wald-laub":
                gegenbeleg = "Neben Wärme und Laubart beeinflusst die Feuchtigkeit den Abbau des Laubs."
            case "tierwelt-igel":
                gegenbeleg = "Beim Igel im Winterschlaf verlangsamt sich der Stoffwechsel und die Körpertemperatur sinkt."
            case "tierwelt-schneehase":
                gegenbeleg = "Die Tageslänge gibt dem Schneehasen ein Signal für den Wechsel zwischen Sommer- und Winterfell."
            case "tierwelt-storch":
                gegenbeleg = "Einige Weissstörche überwintern in der Schweiz, wo sie auch im Winter Futter finden."
            case "stoffe-papier":
                gegenbeleg = "Laut BAFU ist Altpapier für Schweizer Papierfabriken eine wichtige Quelle für Fasern."
            case "stoffe-glas":
                gegenbeleg = "Die weiteren Glasfarben gehören nach der Anleitung von VetroSwiss zum Grünglas."
            case "stoffe-mehrweg":
                gegenbeleg = "Nach der Reinigung werden die Mehrwegflaschen erneut gefüllt und kommen wieder in Umlauf."
            // Mathematik und Sprache
            case "zahlen-strahl":
                gegenbeleg = "Auf dem Zahlenstrahl bleibt die Längeneinheit von Schritt zu Schritt gleich gross."
            case "zahlen-nachbarn":
                gegenbeleg = "Im Hunderterraum suchst du zu einer Zahl die Nachbarn direkt davor und direkt danach."
            case "zahlen-buendel":
                gegenbeleg = "Eine freie Stelle zwischen Ziffern erhält beim Ablesen der Tafel eine Null als Platzhalter."
            case "zahlreihe-teiler":
                gegenbeleg = "Teilst du durch einen Teiler der Zahl, geht die Rechnung ohne Rest auf."
            case "zahlreihe-vielfache":
                gegenbeleg = "Du suchst die kleinste positive Zahl, die in beiden Vielfachenreihen vorkommt."
            case "zahlreihe-primzahl":
                gegenbeleg = "Die Eins hat nur einen positiven Teiler, doch eine Primzahl hat zwei verschiedene."
            case "flaeche-rand":
                gegenbeleg = "Das Rechteck hat zwei Paare von Seiten, die einander gegenüberliegen und jeweils gleich lang sind."
            case "flaeche-rechteck":
                gegenbeleg = "Für die Fläche multiplizierst du Länge und Breite in derselben Einheit miteinander."
            case "flaeche-dreieck":
                gegenbeleg = "Die Diagonale teilt das Rechteck in zwei Dreiecke mit je der Hälfte der Fläche."
            case "rund-kreis":
                gegenbeleg = "Jeder Punkt der Kreislinie hat denselben Abstand zum Mittelpunkt."
            case "rund-radius":
                gegenbeleg = "Ein Ende des Radius liegt im Mittelpunkt, nur das andere liegt auf der Kreislinie."
            case "rund-durchmesser":
                gegenbeleg = "Der Durchmesser führt durch den Mittelpunkt und ist so lang wie zwei Radien zusammen."
            case "daten-anzahl":
                gegenbeleg = "Für die absolute Häufigkeit der Treffer zählst du jeden Treffer genau einmal."
            case "daten-anteil":
                gegenbeleg = "Bei mindestens einem Versuch teilst du die Trefferzahl durch die Zahl aller Versuche."
            case "daten-mittel":
                gegenbeleg = "Zähle alle Werte zusammen und teile die Summe durch die Anzahl der Werte."
            case "wortart-nomen":
                gegenbeleg = "Die Grossschreibung gilt auch für Nomen, die Gefühle bezeichnen."
            case "wortart-verb":
                gegenbeleg = "Die Form des Verbs richtet sich danach, ob das Subjekt in der Einzahl oder Mehrzahl steht."
            case "wortart-adjektiv":
                gegenbeleg = "Im Beispiel «Der Drache ist müde» steht das Adjektiv «müde» nach «ist» ganz am Ende."
            case "zeichen-ende":
                gegenbeleg = "Im laufenden Text steht ein Punkt am Ende einer neutralen Aussage."
            case "zeichen-komma":
                gegenbeleg = "In einer Aufzählung verbindet «und» zwei gleichrangige Wörter ohne Komma dazwischen."
            case "zeichen-rede":
                gegenbeleg = "Die Anführungszeichen umschliessen den gesprochenen Wortlaut, der Begleitsatz steht ausserhalb."
            case "wortbau-stamm":
                gegenbeleg = "Gehen Wörter auf dasselbe Grundwort zurück, gehören sie laut Text zu derselben Wortfamilie."
            case "wortbau-grundwort":
                gegenbeleg = "Der rechte Teil gibt die Grundbedeutung vor, der linke Teil grenzt sie näher ein."
            case "wortbau-chen":
                gegenbeleg = "Mit «-chen» kann man etwas als klein beschreiben oder ein Gefühl ausdrücken."
            case "satz-zweit":
                gegenbeleg = "Im Verbzweitsatz steht vor dem gebeugten Verb eine ganze Einheit, die mehrere Wörter umfassen kann."
            case "satz-frage":
                gegenbeleg = "Bei einer typischen Ja-Nein-Frage steht das gebeugte Verb direkt am Anfang."
            case "satz-klammer":
                gegenbeleg = "Die getrennten Teile des Verbs können wie eine Klammer andere Wörter einschliessen."
            case "sinn-synonym":
                gegenbeleg = "Zwei Wörter können im Satz füreinander stehen, wenn ihre Bedeutungen dort ähnlich genug sind."
            case "sinn-gegenteil":
                gegenbeleg = "Die beiden Wörter eines Gegensatzpaars haben entgegengesetzte Bedeutungen."
            case "sinn-doppelt":
                gegenbeleg = "Homonyme haben die gleiche Form und verschiedene Bedeutungen."
            // Orte, Alltag, Musik, Tanz und Textiles
            case "luzern-kapellbruecke":
                gegenbeleg = "Beim Feuer auf der Kapellbrücke gingen 1993 viele Gemälde verloren."
            case "luzern-spreuerbruecke":
                gegenbeleg = "Die Brücke hat ihren Namen von der Spreu aus den Mühlen."
            case "luzern-nadelwehr":
                gegenbeleg = "Am Nadelwehr bewegen Menschen die Hölzer von Hand und steuern so den Abfluss aus dem See."
            case "bern-aareschlaufe":
                gegenbeleg = "Der alte Kern von Bern liegt auf einer Halbinsel, um die die Aare einen Bogen macht."
            case "bern-zytglogge":
                gegenbeleg = "Bevor er zum Uhrturm wurde, schützte der Turm den Stadteingang im Westen."
            case "bern-lauben":
                gegenbeleg = "Unter den Vorbauten bieten die Berner Lauben Schutz vor Regen und Sonne."
            case "alpen-grimsel":
                gegenbeleg = "Pferde und Maultiere trugen Waren über den Grimselpass."
            case "alpen-wassen":
                gegenbeleg = "Die Schleifen der Bahnstrecke machen auf der Bergfahrt dreimal den Blick auf die Kirche von Wassen frei."
            case "alpen-rigi":
                gegenbeleg = "Die Stange bleibt fest zwischen den Schienen, während die Zahnräder des Zuges in sie greifen."
            case "seen-brienzersee":
                gegenbeleg = "Feine Teilchen aus den Zuflüssen beeinflussen Farbe und Trübung des Brienzersees."
            case "seen-genfersee":
                gegenbeleg = "Die Rhone beginnt am Rhonegletscher und fliesst bei Genf weiter in Richtung Mittelmeer."
            case "seen-bodensee":
                gegenbeleg = "Am deutschen Ufer liegen Bayern und Baden-Württemberg."
            case "alltag-eisschrank":
                gegenbeleg = "Das Eis wurde im Winter gewonnen und nach der Lagerung im Sommer zum Kühlen genutzt."
            case "alltag-waschtag":
                gegenbeleg = "Einzelne Kleider wurden regelmässig gewaschen, die grosse Wäsche auf dem Land gab es nur selten."
            case "alltag-schiefertafel":
                gegenbeleg = "Nach dem Abwischen und Trocknen konnten die Kinder ihre Tafel wieder beschreiben."
            case "saiten-geige":
                gegenbeleg = "Das Harz sorgt zwischen dem Haar des Geigenbogens und der Saite für mehr Reibung."
            case "saiten-gitarre":
                gegenbeleg = "Verkürzt sich bei gleicher Spannung der schwingende Abschnitt der Saite, wird der Ton höher."
            case "saiten-klavier":
                gegenbeleg = "Drückst du eine Klaviertaste, schlägt ein Hammer die Saiten an."
            case "blasen-klarinette":
                gegenbeleg = "Beim Hineinblasen bringt die Luft das dünne Blatt am Mundstück zum Schwingen."
            case "blasen-querfloete":
                gegenbeleg = "Der Luftstrahl streicht über die Öffnung der Querflöte und erreicht den gegenüberliegenden Rand."
            case "blasen-posaune":
                gegenbeleg = "Bewegst du den Zug der Posaune, änderst du die Länge des Rohrs."
            case "schlag-pauke":
                gegenbeleg = "Spannst du das Fell der Pauke stärker, klingt der Ton höher."
            case "schlag-trommel":
                gegenbeleg = "Schlägst du oben auf das Fell, rasseln die Drähte unten am anderen Fell."
            case "schlag-xylophon":
                gegenbeleg = "Beim Wirbel schlägst du mit beiden Schlägeln schnell abwechselnd auf denselben Stab."
            case "tanz-spiegel":
                gegenbeleg = "Das zweite Kind versucht, die Bewegung gleichzeitig als Spiegelbild zu zeigen."
            case "tanz-kanon":
                gegenbeleg = "Im Tanzkanon beginnen die Kinder nacheinander, wie bei einer Welle durch eine Reihe."
            case "tanz-hoehe":
                gegenbeleg = "Du kannst die Höhe verändern und dieselbe Tanzbewegung weiter oben oder unten zeigen."
            case "textil-spinnen":
                gegenbeleg = "Die Fasern werden vor dem Spinnen gekämmt und geordnet, danach entsteht durch Verdrehen der Faden."
            case "textil-weben":
                gegenbeleg = "Der Querfaden verläuft abwechselnd über dem einen Kettfaden und unter dem nächsten."
            case "textil-stricken":
                gegenbeleg = "Beim Stricken kannst du die Schlaufen auch mit den Fingern ineinanderschlingen."
            default: return nil
            }
            liste[k.id] = Satz(stelle: f[1], aussagen: Array(f[2...4]), lücke: f[5], gegenbeleg: gegenbeleg)
        }
        return liste.count == karten.count ? liste : nil
    }

    private static let register = lesen(inhalt)

    /// Eine vollständige Frage zu einem Satz des Lesetexts. Die Reihenfolge
    /// im Quiz bleibt unabhängig. Kein Antwortverlauf und kein Suchtext.
    public struct Nachfrage: Sendable, Equatable, Identifiable {
        public let id, thema, frage: String
        public let urteil: Urteil
        let stelle, belegt, lücke, nachsehen: String

        /// Es werden ausschliesslich die geprüften Entscheidungsfragen aus
        /// dem Lesebuch umgestellt. Eine Kindereingabe wird nie umgeschrieben.
        fileprivate var nebensatz: String {
            let teile = frage.dropLast().split(separator: " ", maxSplits: 1)
            guard teile.count == 2 else { return "" }
            let verb = teile[0].lowercased()
            let rest = teile[1]
            // Beim Eisschrank ist der Relativsatz eingeschoben. In den
            // anderen Sätzen folgt dem ersten Komma ein Nachsatz.
            let grenze = id == "alltag-eisschrank-0" ? rest.endIndex :
                (rest.firstIndex(of: ",") ?? rest.endIndex)
            let kern = rest[..<grenze]
            let letztes = kern.split(separator: " ").last ?? ""
            let zusammen: Bool
            switch letztes {
            case "ab", "an", "auf", "aus", "bei", "ein", "hinauf", "mit", "statt",
                 "vor", "weg", "zu", "zurück": zusammen = true
            case "zusammen": zusammen = verb != "assen"
            case "gross", "klein": zusammen = verb == "schreibt"
            default: zusammen = false
            }
            return String(kern) + (zusammen ? "" : " ") + verb + String(rest[grenze...])
        }

        public var vermutung: String { "Stimmt es, dass " + nebensatz + "?" }

        // Nach dem Subjekt ist «sich» ebenfalls möglich. Nur vollständige
        // bekannte Subjekte des Lesebuchs haben diese zweite Fassung.
        fileprivate var weitereStellung: String? {
            let satz = nebensatz
            for subjekt in ["die Erde", "die alte Haut einer Raupe", "die Raupe im Garten",
                            "die verhakten Gesteinsblöcke", "Homonyme"] {
                let anfang = "sich " + subjekt + " "
                if satz.hasPrefix(anfang) {
                    return subjekt + " sich " + String(satz.dropFirst(anfang.count))
                }
            }
            return nil
        }

        public var antwort: String { frage + "\n\n" + auskunftstext }

        fileprivate var auskunftstext: String {
            let erklärung: String
            switch urteil {
            case .belegt:
                erklärung = "Das passt zum Lesetext. " + belegt
            case .widerspricht:
                erklärung = "Der Lesetext sagt etwas anderes. " + belegt
            case .offen:
                erklärung = "Das lässt sich mit diesem Text nicht entscheiden. " + lücke + "\n\n" + nachsehen
            }
            return erklärung
        }

        func begründung(_ karte: Wissenskarte) -> String {
            let spur = urteil == .offen
                ? "Hier fehlt etwas. " + lücke
                : "Achte auf diese Stelle. «" + stelle + "»"
            return frage + "\n\n" + spur + "\n\n" + karte.beleg
        }
    }

    private struct Fragenbuch: Sendable {
        let themen: [String: [Nachfrage]]
        let wortlaut: [String: Nachfrage]
        // Bei einem Satz ohne eindeutigen Gegenstand nur den Wortlaut der
        // vollständigen Frage anbieten. Kein Urteil in diesem Verzeichnis.
        let zurWahl: [String: String]
    }

    static func ergänzungen(_ text: String) -> [String: String]? {
        var liste = [String: String]()
        for zeile in text.split(whereSeparator: \.isNewline) {
            let f = zeile.split(separator: "|", omittingEmptySubsequences: false).map(String.init)
            guard f.count == 2, !f[0].isEmpty, (15...115).contains(f[1].count),
                  f[1].hasSuffix("."), !f[1].contains("?"),
                  f[1] == f[1].trimmingCharacters(in: .whitespaces),
                  !f[1].contains("://"), !f[1].contains("@"),
                  liste.updateValue(f[1], forKey: f[0]) == nil else { return nil }
        }
        return liste.count == 209 ? liste : nil
    }

    // Bindestriche, Vorzeichen, Zahlen, Wortfolge und Akzente tragen
    // Bedeutung. Ein unbekannter Zusatz darf keine Antwort auslösen.
    private static func wortlaut(_ text: String) -> String {
        var satz = text.lowercased().split(whereSeparator: \.isWhitespace).joined(separator: " ")
        if satz.hasSuffix("?") || satz.hasSuffix(".") {
            satz.removeLast()
            satz = satz.trimmingCharacters(in: .whitespaces)
        }
        return satz
    }

    /// Eine einzelne Bitte am Rand ist für die genaue Suche und den
    /// Korrekturvorschlag gleich. Eine zweite Frage bleibt Teil der Eingabe.
    private static func anfrage(_ text: String) -> String {
        let satz = wortlaut(text)
        for anfang in ["bitte, ", "bitte "] where satz.hasPrefix(anfang) {
            return String(satz.dropFirst(anfang.count))
        }
        for ende in [", bitte", " bitte"] where satz.hasSuffix(ende) {
            return String(satz.dropLast(ende.count))
        }
        return satz
    }

    private static func aussageformen(_ satz: String) -> [String] {
        let a = wortlaut(satz)
        return ["stimmt das: " + a, "stimmt das? " + a, a + ". stimmt das"]
    }

    private static func buch(_ text: String, zusätze: String) -> Fragenbuch? {
        guard let register, let lang = ergänzungen(zusätze) else { return nil }
        var themen = [String: [Nachfrage]](), index = [String: Nachfrage]()
        var wahl = [String: String]()
        for zeile in text.split(whereSeparator: \.isNewline) {
            let f = zeile.split(separator: "|", omittingEmptySubsequences: false).map(String.init)
            guard f.count == 5, let satz = register[f[0]], themen[f[0]] == nil,
                  f[4].count >= 20, (f[4].hasSuffix(".") || f[4].hasSuffix("?")),
                  f.dropFirst().allSatisfy({ $0 == $0.trimmingCharacters(in: .whitespaces)
                      && $0.count <= 160 && !$0.contains("://") && !$0.contains("@") }) else { return nil }
            let lücke: String
            switch f[0] {
            case "wetter-wind": lücke = "Für diesen Tag fehlt eine Windbeobachtung aus Luzern."
            case "luzern-nadelwehr": lücke = "Die Zahl der Menschen am Wehr steht nicht im Lesetext."
            case "seen-brienzersee": lücke = "Für die Farbe am Ufer fehlt eine Beobachtung zu diesem Zeitpunkt."
            case "seen-genfersee": lücke = "Der Flusslauf verrät keine Wassertemperatur für den Vortag."
            default: lücke = satz.lücke
            }
            for u in Urteil.allCases {
                let frage = f[1 + u.rawValue]
                guard frage.count >= 10, frage.last == "?", !frage.dropLast().contains("?") else { return nil }
                let n = Nachfrage(id: f[0] + "-" + String(u.rawValue), thema: f[0], frage: frage,
                                  urteil: u, stelle: satz.stelle,
                                  belegt: u == .widerspricht ? satz.gegenbeleg : satz.aussagen[0],
                                  lücke: lücke, nachsehen: f[4])
                let original = satz.aussagen[u.rawValue]
                if lang[n.id] != nil {
                    for key in aussageformen(original) {
                        guard wahl.updateValue(frage, forKey: key) == nil else { return nil }
                    }
                }
                for key in [wortlaut(frage)] + aussageformen(lang[n.id] ?? original) {
                    guard index.updateValue(n, forKey: key) == nil else { return nil }
                }
                themen[f[0], default: []].append(n)
            }
        }
        guard themen.count == register.count, index.count == 12 * register.count,
              wahl.count == 3 * lang.count, wahl.keys.allSatisfy({ index[$0] == nil }) else { return nil }
        return Fragenbuch(themen: themen, wortlaut: index, zurWahl: wahl)
    }

    static func vollständigeFragen(_ text: String) -> Bool {
        vollständigeFragen(text, zusätze: vollständigeAussagen)
    }

    static func vollständigeFragen(_ text: String, zusätze: String) -> Bool {
        buch(text, zusätze: zusätze) != nil
    }
    private static let fragenbuch = buch(fragentext, zusätze: vollständigeAussagen)

    static func aussageZurWahl(_ eingabe: String) -> String? {
        guard eingabe.utf8.count <= 600, eingabe.count <= 160 else { return nil }
        return fragenbuch?.zurWahl[anfrage(eingabe)]
    }

    public static func nachfragen(_ karte: Wissenskarte) -> [Nachfrage] {
        guard Wissensbibliothek.nachID[karte.id] == karte else { return [] }
        return (fragenbuch?.themen[karte.id] ?? []).sorted { $0.frage < $1.frage }
    }

    // Der ganze Satz bis auf ein einziges Nomen ist der Schlüssel.
    // Im Index liegen ausschliesslich Fragen aus dem geprüften Lesebuch.
    private struct Fragenindex: Sendable {
        var muster = [[String]: [(wort: String, frage: String)]]()
        var umschriften = [String: [String]]()
        var bekannt: Set<String> = [
            "kein", "keine", "keiner", "keinen", "keinem", "keines", "niemals", "nicht", "nichts",
            "ohne", "weder", "noch", "sondern", "mehr", "weniger", "alle", "immer", "nie", "heute",
            "gestern", "morgen", "jetzt", "null", "eins", "zwei", "drei", "vier", "fünf", "sechs",
            "sieben", "acht", "neun", "zehn", "elf", "zwölf", "hundert", "tausend"
        ]
    }

    // Nur in Richtung der Tastaturschreibung. Ein vorhandenes «ue»
    // im Originalwort (etwa in «Feuer») darf nicht zu «ü» werden.
    private static let ersatz: [Character: String] = ["ä": "ae", "ö": "oe", "ü": "ue"]

    private static func tastatur(_ satz: String) -> String {
        var text = ""
        for zeichen in satz {
            if let folge = ersatz[zeichen] { text += folge }
            else { text.append(zeichen) }
        }
        return text
    }

    private static func istUmschrift(_ satz: String, von frage: String) -> Bool {
        var rest = satz[...]
        for zeichen in wortlaut(frage) {
            if rest.first == zeichen { rest.removeFirst() }
            else if let folge = ersatz[zeichen], rest.hasPrefix(folge) { rest.removeFirst(folge.count) }
            else { return false }
        }
        return rest.isEmpty
    }

    private static let fragenindex: Fragenindex = {
        var buch = Fragenindex()
        guard let fragenbuch else { return buch }
        for gruppe in fragenbuch.themen.values {
            for n in gruppe {
                let original = wortlaut(n.frage)
                let schlüssel = tastatur(original)
                if schlüssel != original { buch.umschriften[schlüssel, default: []].append(n.frage) }
                let wörter = n.frage.dropLast().split(separator: " ")
                var maske = wörter.map { $0.lowercased() }
                buch.bekannt.formUnion(n.frage.lowercased().split { !$0.isLetter }.map(String.init))
                for i in wörter.indices.dropFirst() {
                    let wort = wörter[i]
                    guard wort.first?.isUppercase == true, wort.count >= 4,
                          wort.allSatisfy(\.isLetter) else { continue }
                    let soll = maske[i]
                    maske[i] = ""
                    buch.muster[maske, default: []].append((soll, n.frage))
                    maske[i] = soll
                }
            }
        }
        return buch
    }()

    static func fragevorschläge(_ eingabe: String) -> [String] {
        guard eingabe.utf8.count <= 600, eingabe.count <= 160 else { return [] }
        let satz = anfrage(eingabe)
        guard fragenbuch?.wortlaut[satz] == nil else { return [] }
        if let frage = fragenbuch?.zurWahl[satz] { return [frage] }
        // Ein vollständiger Nebensatz darf nur nach einem bekannten
        // Frageanfang zur Auswahl führen. Bestätigt wird wie bisher die
        // direkte Frage der Karte, niemals der freie Eingabetext.
        if let teil = vermutungsinhalt(satz) {
            guard vermutungen[teil] == nil,
                  let möglich = umschriftenDerVermutungen[tastatur(teil)] else { return [] }
            return möglich.filter { istUmschrift(teil, von: $0) }
                .compactMap { vermutungen[$0]?.frage }.sorted()
        }
        // Keine Kombination mit einer weiteren Korrektur. Auch bei nur einem
        // Treffer muss das Kind erst die vollständige Lesefrage bestätigen.
        if let fragen = fragenindex.umschriften[tastatur(satz)] {
            return fragen.filter { istUmschrift(satz, von: $0) }.sorted()
        }
        var maske = satz.split(separator: " ").map(String.init)
        guard maske.count >= 3 else { return [] }
        var wahl = Set<String>()
        for i in maske.indices.dropFirst() {
            let wort = maske[i]
            guard wort.count >= 4, wort.allSatisfy(\.isLetter), !fragenindex.bekannt.contains(wort) else { continue }
            maske[i] = ""
            for eintrag in fragenindex.muster[maske] ?? [] where Lernsuche.ähnlich(wort, eintrag.wort) {
                wahl.insert(eintrag.frage)
            }
            maske[i] = wort
        }
        return wahl.sorted()
    }

    /// Ein Nebensatz bezeichnet genau eine Frage. Weder Teiltreffer noch
    /// unscharfe Vergleiche dürfen ein Urteil aus dem Lesebuch liefern.
    private static let vermutungen: [String: Nachfrage] = {
        guard let fragenbuch else { return [:] }
        var nachschlagen = [String: Nachfrage]()
        for gruppe in fragenbuch.themen.values {
            for frage in gruppe {
                let satz = frage.nebensatz.lowercased()
                guard !satz.isEmpty, frage.vermutung.count <= 160,
                      nachschlagen.updateValue(frage, forKey: satz) == nil else { return [:] }
                if let zweite = frage.weitereStellung {
                    guard nachschlagen.updateValue(frage, forKey: zweite.lowercased()) == nil else { return [:] }
                }
            }
        }
        return nachschlagen
    }()

    private static let umschriftenDerVermutungen: [String: [String]] = {
        var index = [String: [String]]()
        for teil in vermutungen.keys {
            let schlüssel = tastatur(teil)
            if teil != schlüssel { index[schlüssel, default: []].append(teil) }
        }
        return index
    }()

    private static func vermutungsinhalt(_ satz: String) -> String? {
        for anfang in ["stimmt es, dass ", "stimmt es dass ", "ist es wahr, dass ", "ist es wahr dass "]
            where satz.hasPrefix(anfang) {
            return String(satz.dropFirst(anfang.count))
        }
        return nil
    }

    /// Zuordnung im Fragenbuch, einschliesslich der kurzen Sätze der
    /// Leserunde. Für eine Auskunft ohne Rückfrage nur `direkt` verwenden.
    static func finden(_ eingabe: String) -> Nachfrage? {
        if let frage = aussageZurWahl(eingabe) { return direkt(frage) }
        return direkt(eingabe)
    }

    static func direkt(_ eingabe: String) -> Nachfrage? {
        guard eingabe.utf8.count <= 600, eingabe.count <= 160 else { return nil }
        let satz = anfrage(eingabe)
        if let direkt = fragenbuch?.wortlaut[satz] { return direkt }
        guard let teil = vermutungsinhalt(satz) else { return nil }
        return vermutungen[teil]
    }

    private static let folgen: [[Urteil]] = [
        [.belegt, .widerspricht, .offen], [.belegt, .offen, .widerspricht],
        [.widerspricht, .belegt, .offen], [.widerspricht, .offen, .belegt],
        [.offen, .belegt, .widerspricht], [.offen, .widerspricht, .belegt]
    ]

    public let karte: Wissenskarte
    private let satz: Satz
    private let folge: [Urteil]
    public private(set) var nummer = 1
    public private(set) var wahl: Urteil?
    public private(set) var hilfen = 0
    public private(set) var vorher: Urteil?
    public var versucht: Bool { vorher != nil }
    public private(set) var aufgedeckt = false
    public private(set) var fertig = false

    public init?(_ karte: Wissenskarte, reihenfolge: Int = Int.random(in: 0..<6)) {
        guard Wissensbibliothek.nachID[karte.id] == karte,
              let satz = Self.register?[karte.id], Self.folgen.indices.contains(reihenfolge) else { return nil }
        self.karte = karte
        self.satz = satz
        folge = Self.folgen[reihenfolge]
    }

    // Nur in der offenen Ansicht. Bereits entschiedene Stellen kehren als
    // Fragen zurück, ohne die alte Antwort oder einen Hinweis vorzugeben.
    private var üben = [Urteil]()
    private var fragen = [Nachfrage]()
    public var zweiteRunde: Bool { !fragen.isEmpty }
    private var aktuell: Nachfrage? { zweiteRunde ? fragen[nummer - 1] : nil }
    private var lösung: Urteil { aktuell?.urteil ?? folge[nummer - 1] }
    public var aussage: String { aktuell?.frage ?? satz.aussagen[lösung.rawValue] }
    public var titel: String {
        zweiteRunde ? "Frage \(nummer) von \(fragen.count)" : "Aussage \(nummer) von \(folge.count)"
    }
    public var weitere: Bool { fertig && nummer < (zweiteRunde ? fragen.count : folge.count) }
    public var anzahlZumÜben: Int { fertig && !weitere && !zweiteRunde ? üben.count : 0 }

    public var auftrag: String {
        zweiteRunde
            ? "Prüfe die Vermutung in jeder Frage mit dem Lesetext. Manche Fragen lassen sich damit nicht entscheiden."
            : Self.anleitung
    }

    public func beschriftung(_ u: Urteil) -> String {
        guard zweiteRunde else { return u.titel }
        switch u {
        case .belegt: return "Der Text bestätigt die Vermutung"
        case .widerspricht: return "Der Text widerspricht der Vermutung"
        case .offen: return "Dazu fehlt eine Angabe"
        }
    }

    public var einladung: String? {
        guard anzahlZumÜben > 0 else { return nil }
        let wie = "Du hast eine Hilfe genutzt, deine Wahl geändert oder eine Lösung geöffnet."
        return wie + (anzahlZumÜben == 1
            ? " Prüfe denselben Gedanken jetzt als Frage."
            : " Prüfe diese Gedanken jetzt in \(anzahlZumÜben) Fragen.")
    }

    /// Ein zweiter Durchgang darf nur auf die zuvor abgeschlossenen
    /// Aussagen dieser Karte zugreifen. Keine dritte Runde in der Schleife.
    public mutating func alsFragenÜben() {
        guard anzahlZumÜben > 0 else { return }
        let angebote = Self.nachfragen(karte)
        let passend = üben.compactMap { u in angebote.first { $0.urteil == u } }
        guard passend.count == üben.count else { return }
        fragen = passend.shuffled()
        üben.removeAll()
        nummer = 1
        zurücksetzen()
    }

    private mutating func abschliessen() {
        if !zweiteRunde && (versucht || hilfen > 0 || aufgedeckt) { üben.append(lösung) }
        fertig = true
    }

    public var spur: String? {
        guard hilfen >= 1, !fertig else { return nil }
        return "Schau auf diese Stelle im Text. «" + satz.stelle + "»"
    }
    public var schritt: String? {
        guard hilfen >= 2, !fertig else { return nil }
        // Für alle drei Urteile derselbe Hinweis. Er darf die Lösung nicht
        // schon durch seine Länge verraten.
        let spur = " Lies im Text auch die Stelle «" + satz.stelle + "»."
        let thema = zweiteRunde ? "Vermutung in der Frage" : "Aussage"
        return "Vergleiche die " + thema + " mit diesem Satz. «" + satz.aussagen[0] + "»" + spur +
            " Sagen beide dasselbe? Widersprechen sie sich? Oder brauchst du noch eine Angabe?"
    }
    public var rückfrage: String? {
        guard let vorher, !fertig else { return nil }
        switch vorher {
        case .belegt:
            return "Du meinst, das steht da. Finde die Stelle, die genau diese Aussage stützt. Fehlt etwas oder steht dort etwas anderes?"
        case .widerspricht:
            return "Du vermutest einen Widerspruch. Sagt der Text wirklich das Gegenteil? Eine fehlende Angabe allein ist kein Widerspruch."
        case .offen:
            return "Du vermisst eine Angabe. Vergleiche die Wörter noch einmal. Manchmal ist dasselbe anders gesagt oder ein Unterschied lässt sich direkt zeigen."
        }
    }
    public var ergebnis: String? {
        guard fertig else { return nil }
        let art = aufgedeckt ? "Zum Vergleichen aufgedeckt." :
            versucht ? "Beim neuen Versuch passt es." : "Deine Wahl passt."
        let hilfe = hilfen == 0 ? "" : hilfen == 1 ? " Die Textstelle war offen." : " Der Vergleichssatz war offen."
        return art + hilfe + " " + beschriftung(lösung) + "."
    }
    public var grund: String? {
        guard fertig else { return nil }
        if let aktuell { return aktuell.auskunftstext }
        switch lösung {
        case .belegt:
            return "Im Lesetext findest du «" + satz.stelle + "». Die Aussage gibt das mit eigenen Worten wieder."
        case .widerspricht:
            return "Vergleiche «" + satz.stelle + "» mit der Aussage. " + satz.gegenbeleg
        case .offen:
            // Die Aussage und die spätere Frage können Ort, Datum oder
            // Gegenstand unterschiedlich genau nennen. Die Lücke gehört
            // zum aktuellen Wortlaut. Kein Prüfauftrag vor der Auflösung.
            guard let offen = Self.fragenbuch?.themen[karte.id]?.first(where: { $0.urteil == .offen }) else {
                return satz.lücke + " Der Text reicht für diese Entscheidung nicht aus."
            }
            let weg: String
            switch karte.id {
            case "natur-fuchs":
                weg = "Schau mit einer erwachsenen Person aus Abstand auf die Blätter dieser Brennnessel. Lass sie stehen. Kannst du Eier erkennen?"
            case "seen-genfersee":
                weg = "Welches Gewässer bei Genf ist gemeint? Suche in der Messtabelle dieses Gewässer und den gestrigen Tag. Lies die Wassertemperatur ab."
            default:
                weg = offen.nachsehen
            }
            return satz.lücke + "\n\nSo kannst du es prüfen\n" + weg
        }
    }

    public static let anleitung = "Lies zuerst den kurzen Text. Prüfe jede Aussage nur mit dem, was hier steht. Manche Aussagen sind absichtlich falsch."

    public var schlussfrage: String? {
        guard fertig, !weitere else { return nil }
        let ende = "Erfinde selbst eine Frage, die der Lesetext offenlässt. Wo könntest du die fehlende Angabe finden?"
        if let einladung { return ende + "\n\n" + einladung }
        return ende
    }

    public var lesetext: String {
        var teile = [auftrag, "Lesetext von Chnobel.", karte.beleg, titel + ".", aussage]
        if let ergebnis, let grund {
            teile += [ergebnis, grund]
            if let schlussfrage { teile.append(schlussfrage) }
        } else {
            if let rückfrage { teile.append(rückfrage) }
            if let spur { teile.append(spur) }
            if let schritt { teile.append(schritt) }
            teile += Urteil.allCases.map { beschriftung($0) + "." }
        }
        return teile.joined(separator: "\n")
    }

    public mutating func wählen(_ meinung: Urteil) {
        if !fertig { wahl = meinung }
    }

    public mutating func prüfen() {
        guard !fertig, let wahl else { return }
        if wahl == lösung { abschliessen() }
        else { vorher = wahl; self.wahl = nil }
    }

    public mutating func helfen() {
        guard !fertig else { return }
        if hilfen < 2 { hilfen += 1 }
        else { aufgedeckt = true; wahl = nil; abschliessen() }
    }

    public mutating func weiter() {
        guard weitere else { return }
        nummer += 1
        zurücksetzen()
    }

    private mutating func zurücksetzen() {
        wahl = nil
        hilfen = 0
        vorher = nil
        fertig = false
        aufgedeckt = false
    }
}
