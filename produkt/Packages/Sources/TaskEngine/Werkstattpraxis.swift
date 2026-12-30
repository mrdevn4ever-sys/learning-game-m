/// Aufgaben ausserhalb der Auswahlfelder. Weder das Aufklappen noch der
/// Selbstvergleich ist ein Nachweis einer praktischen Leistung.
public struct Werkstattpraxis: Equatable, Sendable {
    public let material, auftrag, beobachtung, alternative, beispiel, wechsel: String
    public let bewegung: Bool

    public static func für(_ id: String, teil: Lernseite.Teil) -> Self? {
        guard teil == .selbst else { return nil }
        return karten[id]
    }

    public enum Weg: String, CaseIterable, Sendable {
        case versuchen, anders, vergleichen, verändern

        public var titel: String {
            switch self {
            case .versuchen: "Selber machen"
            case .anders: "Anderer Weg"
            case .vergleichen: "Ein Beispiel zum Vergleichen"
            case .verändern: "Noch einmal anders"
            }
        }
    }

    public var begleitung: String {
        bewegung ? "Bewege dich nur mit einer erwachsenen Person und genug freiem Platz. Sonst wähle den anderen Weg." : ""
    }

    public func abschnitte(_ weg: Weg) -> [String] {
        switch weg {
        case .versuchen: return [begleitung, material, auftrag, beobachtung].filter { !$0.isEmpty }
        case .anders: return [alternative, beobachtung]
        case .vergleichen: return [beispiel]
        case .verändern: return [begleitung, wechsel].filter { !$0.isEmpty }
        }
    }

    static let karten: [String: Werkstattpraxis] = [
        "nmg-4-vergleich-v2": Werkstattpraxis(
            material: "Vier Papierkarten und ein Stift",
            auftrag: "Zeichne vier Töpfe mit je zehn gleichen Samen. Halte Licht und Wärme gleich. Plane zwei Paare, um die Wassermenge zu vergleichen. Notiere für jeden Topf die Wassermenge.",
            beobachtung: "Was darf sich bei beiden Vergleichen ändern?",
            alternative: "Sage für jeden Topf, wie viele Samen, wie viel Licht, Wärme und Wasser er bekommt. Vergleiche jeweils zwei Töpfe.",
            beispiel: "In meinem Plan sind es je zehn Samen, gleich viel Licht und die gleiche Wärme. In jedem Paar ändere ich nur das Wasser. Gilt das bei beiden Paaren? Ob die Samen keimen, bleibt offen.",
            wechsel: "Wie änderst du die Karten, wenn du die Wärme untersuchen willst?",
            bewegung: false),
        "informatik-1-muster-v2": Werkstattpraxis(
            material: "Zwei Löffel und zwei Stifte",
            auftrag: "Lege Löffel, Stift, Löffel, Stift. Vertausche die letzten beiden. Fahre die Reihe mit dem Finger ab.",
            beobachtung: "An welchem Platz stimmt der Wechsel zum ersten Mal nicht mehr?",
            alternative: "Sage zweimal «la, mi». Bitte jemanden, beim zweiten Mal «mi, la» zu sagen. Höre auf den ersten Unterschied.",
            beispiel: "Am dritten Platz kommt wieder der Löffel oder «la» an die Reihe. Was kommt dort nach dem Tausch? Vergleiche zuerst nur Platz eins und drei.",
            wechsel: "Erfinde eine Regel mit drei Dingen. Wie sagst du sie so kurz, dass jemand die Reihe zweimal legen kann?",
            bewegung: false),
        "informatik-3-quelle-v2": Werkstattpraxis(
            material: "Zwei Zettel und ein Stift",
            auftrag: "Schreibe «Büchertausch am Montag um 9» und «Änderung für Montag, Beginn um 10, Klassenrat». Eine Freundin erzählt von 11 Uhr.",
            beobachtung: "Welche Angabe prüfst du zuerst und wen fragst du bei Zweifel?",
            alternative: "Lass dir die zwei Zettel vorlesen. Wer wird als Absender genannt? Wo fehlt ein Name? Vergleiche die Zeiten mit der Erzählung der Freundin.",
            beispiel: "Auf der zweiten Notiz steht «Klassenrat». Ich frage dort nach, ob sich die Änderung auf den Büchertausch bezieht. Wer kann dir die neue Uhrzeit bestätigen?",
            wechsel: "Beide Zettel tragen jetzt ein Datum. Wie findest du heraus, welche Nachricht neuer ist und wer sie bestätigen kann?",
            bewegung: false),
        "informatik-4-pixel-v2": Werkstattpraxis(
            material: "Karopapier und zwei Stifte",
            auftrag: "Vereinbart, dass 1 ein volles und 0 ein leeres Feld bedeutet. Zeichne zwei Reihen mit je vier Feldern nach 1010 und 0110. Tauscht die Zeichnung und lest sie zurück.",
            beobachtung: "Welche Stelle verändert sich, wenn du aus 0110 die Reihe 0100 machst?",
            alternative: "Lege 1010 und 0110 in zwei Reihen mit je vier tastbaren Plätzen. Für 1 legst du einen Stein, bei 0 bleibt der Platz frei. Ändere dann nur die zweite Reihe zu 0100.",
            beispiel: "Beim Wechsel von 0110 zu 0100 wird in der zweiten Reihe das dritte Feld leer. Welche drei Felder müssen beim Zurücklesen gleich bleiben?",
            wechsel: "Erfinde Zeichen für drei Farben. Kann jemand damit dein Bild ohne Vorlage nachlegen?",
            bewegung: false),
        "musik-1-paar-v2": Werkstattpraxis(
            material: "Vier Karten und ein Löffel",
            auftrag: "Lege vier Karten hin. Drehe Karte zwei um. Tippe mit dem Finger nacheinander auf jede Karte. Klopfe nur bei offenen Karten mit dem Löffel leise auf den Tisch.",
            beobachtung: "An welcher Stelle ist Pause, obwohl dein Finger weitergeht?",
            alternative: "Lege vier Karten hin. Drehe die zweite um und lege einen weichen Stoffrest darauf. Streiche im gleichen Takt über alle vier Karten. Der Stoff zeigt die Pause.",
            beispiel: "Die zweite Karte ist umgedreht. Hier bleibt es still. Braucht dein Finger für diesen Platz gleich viel Zeit wie für die anderen?",
            wechsel: "Wie klingt die Reihe mit zwei Pausen direkt hintereinander? Zeige die Stellen.",
            bewegung: false),
        "musik-5-begriffe-v2": Werkstattpraxis(
            material: "Vier Papierkreise und eine zweite Person",
            auftrag: "Lege die Kreise gleich weit auseinander. Eine Person zeigt im gleichen Tempo darauf. Die andere summt erst leise und dann lauter. Wiederholt mit kürzeren Abständen zwischen den Einsätzen und gleicher Lautstärke.",
            beobachtung: "Was hat sich bei jedem Durchgang verändert?",
            alternative: "Zeichne vier gleich grosse Punkte mit gleichem Abstand. Mache die letzten beiden zuerst grösser. Beginne wieder mit vier gleichen Punkten. Rücke nur die letzten beiden näher zusammen.",
            beispiel: "Erst werden meine Punkte grösser, dann rücken sie bei gleicher Grösse näher zusammen. Wo ändert sich bei dir die Lautstärke und wo das Tempo?",
            wechsel: "Wie erkennt jemand an deiner Zeichnung, dass die letzten zwei Töne leiser und zugleich schneller werden?",
            bewegung: false),
        "musik-6-tempozahl-v2": Werkstattpraxis(
            material: "Vier gleiche Kästchen und ein Stift",
            auftrag: "Verbinde zwei benachbarte Kästchen. Zeige auf alle vier im gleichen Puls. Summe die beiden verbundenen auf einem Ton. Wiederhole die Figur mit langsamerem Puls.",
            beobachtung: "Was passiert mit dem Verhältnis von lang zu kurz?",
            alternative: "Verbinde zwei der vier Kästchen. Fahre ohne Ton im Puls über die Kästchen. Tippe nur zu Beginn eines neuen Tons. Wiederhole alles langsamer.",
            beispiel: "Zwei Kästchen dauern doppelt so lang wie eines. Zählst du für den langen Ton auch beim langsamen Puls genau zwei Schläge?",
            wechsel: "Wie legst du zwei kurze und zwei lange Töne in sechs Felder? Zeige eine andere Reihenfolge.",
            bewegung: false),
        "musik-6-aufnahme-v2": Werkstattpraxis(
            material: "Fünf Papierstreifen und eine freie Fläche",
            auftrag: "Lege fünf Streifen dicht nebeneinander. Lass nach dem zweiten etwas Luft. Singe fünfmal «la» im selben Puls und beende das zweite «la» etwas früher. Verschiebe die Lücke hinter Ton drei.",
            beobachtung: "Wie viele Töne oder Streifen stehen jeweils vor der Lücke?",
            alternative: "Lege fünf Streifen nebeneinander. Lasse erst nach dem zweiten und dann nach dem dritten Streifen eine Lücke. Tippe die Streifen im gleichen Takt an. Hebe an der Lücke den Finger früher.",
            beispiel: "Erst trennt die Lücke zwei Töne von drei. Nach dem Verschieben stehen drei vor der Lücke. Bleibt bei beiden Folgen der Abstand von einem Tonanfang zum nächsten gleich?",
            wechsel: "Wie teilst du sieben Töne mit zwei kleinen Lücken in drei Gruppen? Lass jemand die Gruppen nachlegen.",
            bewegung: false),
        "gestalten-2-bildteil-v2": Werkstattpraxis(
            material: "Ein Blatt, ein kleiner Papierkreis und ein Stift",
            auftrag: "Zeichne ein Haus in die Mitte. Lege den Kreis erst an den linken, dann an den rechten Rand. Zeige beide Bilder einer zweiten Person.",
            beobachtung: "Was fällt dir beim ersten Bild zuerst auf? Was hat im zweiten Bild den Platz gewechselt?",
            alternative: "Lege ein Tuch als Haus in die Mitte. Lege einen Deckel erst an den linken, dann an den rechten Rand. Ertaste den freien Raum neben dem Haus.",
            beispiel: "Ich bemerke zuerst den Kreis. Jemand anderes kann zuerst das Haus bemerken. Auf welcher Seite des Hauses liegt der Kreis nach dem Verschieben?",
            wechsel: "Wie verändert sich dein Bild, wenn du den Kreis ganz nah ans Haus legst?",
            bewegung: false),
        "gestalten-6-perspektive-v2": Werkstattpraxis(
            material: "Zwei verschieden grosse Papierformen",
            auftrag: "Lege die grosse Form auf einen Rand der kleinen. Vertausche oben und unten. Zeichne die beiden sichtbaren Umrisse ab, ohne die Grössen zu ändern.",
            beobachtung: "Welche Kante verschwindet bei jedem Versuch ein Stück weit?",
            alternative: "Lege die Formen so, dass sie sich nur zum Teil bedecken. Ertaste, welche Kante unterbrochen ist. Vertausche oben und unten und prüfe noch einmal.",
            beispiel: "Liegt die kleine Form oben, bleibt ihr Rand ganz. An welcher Stelle kannst du den Rand der unteren Form nicht mehr verfolgen? Das kann die obere Form näher wirken lassen.",
            wechsel: "Welche Wirkung bleibt, wenn du gleich grosse Formen nimmst und nur den Abstand veränderst?",
            bewegung: false),
        "gestalten-6-beleg-v2": Werkstattpraxis(
            material: "Papier und zwei verschieden dunkle Stifte",
            auftrag: "Entwirf ein Schild mit einem Wegpfeil. Prüfe, ob der Pfeil aus drei Schritten Entfernung zu erkennen ist. Ändere nur eine Eigenschaft und prüfe beide Entwürfe am gleichen Ort.",
            beobachtung: "Welche Stelle hast du verändert? Wie könntest du prüfen, ob die Richtung jetzt leichter zu erkennen ist?",
            alternative: "Lege den Pfeil und die Nachbarlinien aus Papierstreifen. Verschiebe eine Linie. Vergleiche die Abstände vor und nach dem Verschieben mit den Fingern.",
            beispiel: "Ich lasse neben der Pfeilspitze mehr Platz. Wo ist der Abstand zu den Nachbarlinien jetzt grösser? Ob jemand die Richtung leichter erkennt, muss ich extra prüfen.",
            wechsel: "Gestalte ein kleines Schild für einen Bücherkorb. Welche Änderung behältst du und wie überprüfst du die Wirkung?",
            bewegung: false),
        "technik-3-messen-v2": Werkstattpraxis(
            material: "Zwei gleich lange Stoffbänder, ein Lineal und Papier",
            auftrag: "Lege beide Bänder gerade auf das Blatt. Markiere ihre Enden. Halte jeweils ein Ende fest, ziehe das andere sanft bis zur selben neuen Länge und lasse los. Vergleiche die Enden mit den Markierungen.",
            beobachtung: "Wie stark weicht jedes Band von der ersten Länge ab? Gibt es einen Unterschied?",
            alternative: "Lass dir für jedes Band die Länge vor dem Ziehen und nach dem Loslassen ansagen. Vergleiche jedes Band zuerst mit seiner eigenen Anfangslänge.",
            beispiel: "Ein Band endet wieder an seiner Marke. Das andere bleibt länger. Wie weit ist jedes Ende nach dem Loslassen von seiner Marke entfernt? Beide Bänder können auch gleich abschneiden.",
            wechsel: "Was müsstest du zusätzlich prüfen, wenn die Schlaufe weich in der Hand liegen soll?",
            bewegung: false),
        "technik-3-modell-v2": Werkstattpraxis(
            material: "Zwei gleiche Papierstreifen, zwei flache Bücher, ein Lineal und ein Radiergummi",
            auftrag: "Lege einen Streifen als Brücke über den Spalt zwischen den Büchern. Falte den zweiten längs zu einem Winkel. Miss bei gleichem Spalt die Höhe jeder Mitte erst ohne und dann mit demselben Radiergummi darauf.",
            beobachtung: "Um wie viele Zentimeter senkt sich die Mitte jeder Brücke unter der Last?",
            alternative: "Lass dir für jede Brücke die Höhe der Mitte über dem Tisch ohne und mit Radiergummi ansagen. Vergleiche jeweils die zwei Werte derselben Brücke.",
            beispiel: "Ein Zahlenbeispiel. Die flache Brücke sinkt von 4 auf 3 cm, die gefaltete von 6 auf 4 cm. Das sind 1 cm und 2 cm. Die gefaltete endet höher und sinkt trotzdem mehr. Wie weit sinkt jede deiner Brücken?",
            wechsel: "Wie vergleichst du eine und zwei Längsfalten, ohne die Breite des Spalts zu ändern?",
            bewegung: false),
        "technik-5-muster-v2": Werkstattpraxis(
            material: "Ein Raster mit drei mal drei Feldern und vier gleich grosse Papierquadrate",
            auftrag: "Zeichne auf jedes Quadrat einen Pfeil. Lege alle Pfeile nach oben. Lege die Quadrate zuerst in die vier Ecken, dann als Block oben links. Skizziere beide Anordnungen.",
            beobachtung: "Wie viele freie Felder bleiben und welche bilden eine zusammenhängende Fläche?",
            alternative: "Nenne die belegten Felder für einen Block oben links und für vier belegte Ecken. Eine zweite Person markiert die freien Felder mit Plättchen.",
            beispiel: "Beide Male bleiben fünf Felder frei. Beim Block oben links ist die untere Reihe frei, bei den vier Ecken die mittlere. Kannst du alle freien Felder über gemeinsame Seiten erreichen?",
            wechsel: "Wie legst du die Teile, damit ein Quadrat mit vier freien Feldern übrig bleibt?",
            bewegung: false),
        "technik-5-massstab-v2": Werkstattpraxis(
            material: "Drei Papierstreifen, eine Papierkarte und ablösbares Klebeband",
            auftrag: "Falte aus zwei Streifen Standfüsse und lege die Karte als Sitz auf. Markiere beide Stellen. Klebe einen Fuss fest. Lege den dritten Streifen als abziehbare Manschette um Karte und zweiten Fuss.",
            beobachtung: "Wie kannst du einen Fuss wechseln? Woran würdest du merken, dass er wieder an derselben Stelle steht?",
            alternative: "Plane mit Papierkarten zwei Verbindungen, eine mit Klebeband und eine mit abziehbarer Manschette. Ordne die Schritte für das Öffnen und Schliessen.",
            beispiel: "Ich markiere den Fuss, ziehe die Manschette ab und setze ihn wieder ein. Steht er wieder an seiner Marke? Ob eine echte Bank Gewicht trägt, lässt sich daran nicht ablesen.",
            wechsel: "Wie vergleichst du das Wackeln mit einer und zwei Manschetten bei gleicher Sitzfläche?",
            bewegung: false),
        "technik-6-verbrauch-v2": Werkstattpraxis(
            material: "Drei Papierstreifen von je 12 cm, Lineal und Stift",
            auftrag: "Markiere auf zwei Streifen rechts je 2 cm. Lege den nächsten Streifen über die Markierung. Miss die ganze Reihe. Zeichne auch einen Plan mit nur 1 cm Überlappung.",
            beobachtung: "Wie viele doppelte Stellen musst du berücksichtigen?",
            alternative: "Lege für jeden der drei Streifen mit je 12 cm eine Karte hin. Markiere jede Stelle, wo sich zwei Karten um 2 cm überlappen. Plane dann mit 1 cm je Verbindung.",
            beispiel: "Zwei Überlappungen von je 2 cm ergeben zusammen 4 cm. Aus 36 cm werden so 32 cm. Bei je 1 cm bleiben 34 cm. Hast du jede der beiden Stellen genau einmal abgezogen?",
            wechsel: "Du brauchst 30 cm und wieder zwei gleiche Überlappungen. Wie breit muss jede sein? Prüfe am Modell.",
            bewegung: false),
        "sport-1-richtung-v2": Werkstattpraxis(
            material: "Ein weicher Ball, zwei Tore aus Papier und eine leere Schachtel",
            auftrag: "Lege die Tore nebeneinander. Stelle die Schachtel vor das linke Tor. Rolle zum freien Tor. Stelle die Schachtel dann vor das rechte Tor und spiele nochmals.",
            beobachtung: "Welche Bahn ist beim ersten und welche beim zweiten Mal frei?",
            alternative: "Lege auf einem Plan mit zwei Bahnen zuerst links, dann rechts eine Karte als Hindernis. Zeige jeweils den freien Weg.",
            beispiel: "Steht die Schachtel rechts, plane ich die Bahn links. Ist der ganze Weg bis zum Tor frei? Ob der Ball ins Tor rollt, zeigt erst der Versuch.",
            wechsel: "Wo stellst du die Schachtel hin, damit der rechte Weg frei bleibt?",
            bewegung: true),
        "sport-1-punkte-v2": Werkstattpraxis(
            material: "Klebeband und zwei weiche Bälle",
            auftrag: "Markiere eine Linie. Lege einen Ball darauf und einen ganz dahinter. Zähle zuerst nur Bälle ganz dahinter. Zähle dann auch die Linie mit.",
            beobachtung: "Welcher Ball zählt beim zweiten Mal neu dazu?",
            alternative: "Zeichne einen Ball auf der Linie und den anderen ganz dahinter. Zähle zuerst nur Bälle ganz dahinter und danach auch Bälle auf der Linie.",
            beispiel: "Zuerst zählt nur der Ball hinter der Linie. Danach zählt auch der Ball auf der Linie. Welcher Ball zählt bei beiden Regeln?",
            wechsel: "Ein dritter Ball liegt ganz vor der Linie. Wie viele Treffer zählst du mit jeder Regel?",
            bewegung: true),
        "sport-2-wechsel-v2": Werkstattpraxis(
            material: "Eine Karte mit Stern, eine mit Kreis und ein anderes Kind",
            auftrag: "Ein Kind macht Bewegungen vor, das andere macht sie nach. Beim Stern bleibt ihr in euren Rollen. Beim Kreis tauscht ihr. Zeigt zuerst den Stern, dann den Kreis.",
            beobachtung: "Wer macht nach jeder Karte die Bewegung vor?",
            alternative: "Nimm zwei Figuren. Lege einen Stift vor die Figur, die vormacht. Beim Stern bleibt der Stift liegen. Beim Kreis wechselt er zur anderen Figur. Zeige zuerst den Stern, dann den Kreis.",
            beispiel: "Bei mir macht zuerst die linke Figur vor. Beim Stern bleibt sie dran. Beim Kreis wechselt die Rolle. Wer macht bei dir nach jedem Zeichen vor?",
            wechsel: "Was passiert mit euren Rollen, wenn ihr zweimal hintereinander den Kreis zeigt?",
            bewegung: true),
        "sport-3-staffel-v2": Werkstattpraxis(
            material: "Ein weiches Tuch, zwei Markierungen und ein anderes Kind",
            auftrag: "Markiert eine Wechselzone. Geht nebeneinander zum gleichen Ziel. Gebt das Tuch in der Zone auf das vereinbarte Wort «Jetzt» weiter.",
            beobachtung: "Wo sollen beide beim Wechsel sein? In welche Richtung geht es dann weiter?",
            alternative: "Zeichne eine Wechselzone und zwei Pfeile zum Ziel. Zeige, wo beide beim Zeichen «Jetzt» sein sollen. Dort ist die Übergabe geplant.",
            beispiel: "Ich plane «Jetzt» erst, wenn beide in der Zone sind. Zeigen beide Pfeile dort zum Ziel? Ob das Tuch sicher wechselt, zeigt sich erst beim Ausprobieren.",
            wechsel: "Die Wechselzone liegt jetzt hinter einer Kurve. Wo geht ihr nebeneinander und wann gebt ihr das Zeichen?",
            bewegung: true),
        "sport-3-bogen-v2": Werkstattpraxis(
            material: "Drei Karten für Start, Baum und Bank, ein Blatt und ein Stift",
            auftrag: "Lege den Baum vor den Start und die Bank rechts vom Baum. Zeichne den direkten Weg und den Umweg über die Bank. Drehe den Plan passend und gehe den Umweg.",
            beobachtung: "Woran erkennst du, dass dein Plan zur Blickrichtung passt?",
            alternative: "Lege einen Baum vor den Start und eine Bank rechts vom Baum. Zeige beides auf dem Plan. Beschreibe den Weg über die Bank zum Baum, während jemand eine Figur bewegt.",
            beispiel: "Am Start liegt der Baum vor mir und die Bank rechts. Passen beide Richtungen auch auf dem Plan? Fahre den Weg über die Bank bis zum Baum nach.",
            wechsel: "Jetzt ist der Weg vom Start zur Bank gesperrt. Wie kommst du trotzdem zum Baum?",
            bewegung: true),
        "sport-4-beobachtung-v2": Werkstattpraxis(
            material: "Zwei Bodenmarken und ein anderes Kind",
            auftrag: "Tanze mit einer Armwelle zwei Schritte nach rechts. Wiederhole die Folge und beuge beim zweiten Schritt leicht die Knie. Das andere Kind schaut zu. Tauscht dann.",
            beobachtung: "Was bleibt an der Richtung gleich? Wann ist der Kopf oder die Hand tiefer?",
            alternative: "Gehe mit zwei Fingern auf dem Tisch zwei Schritte nach rechts. Wiederhole die Folge und senke diesmal beim zweiten Schritt die Hand etwas ab.",
            beispiel: "Beide Folgen gehen nach rechts. Nur am Ende der zweiten Folge ist der Kopf oder die Hand tiefer. Was bleibt gleich, wenn du nur auf die Richtung achtest?",
            wechsel: "Wie tanzt du denselben Weg zurück, wenn du schon beim ersten Schritt tiefer gehen möchtest?",
            bewegung: true),
        "sport-5-rhythmus-v2": Werkstattpraxis(
            material: "Vier Karten mit den Zahlen 1 bis 4 und ein anderes Kind",
            auftrag: "Ein Kind klatscht vier gleichmässige Schläge und betont den ersten. Gehe dazu vier Schritte mit einem grösseren Schritt auf dem Akzent. Betont dann Schlag drei.",
            beobachtung: "Welche Stelle ist jetzt betont? Wie kannst du den Puls gleichmässig halten?",
            alternative: "Zeige auf die Zahlen 1 bis 4 in gleichmässigen Abständen. Markiere den Akzent erst auf der 1, dann auf der 3 mit einem grossen Punkt.",
            beispiel: "Erst ist Platz eins betont, dann Platz drei. Auf welchen Schlag fällt dein grosser Punkt oder Schritt? Zähle gleichmässig weiter, auch bei der Betonung.",
            wechsel: "Welche Bewegung passt zu einer Folge mit zwei kräftigen Schlägen auf den Plätzen zwei und vier?",
            bewegung: true),
        "sport-6-teilung-v2": Werkstattpraxis(
            material: "Vier nummerierte Felder im Quadrat auf Papier, eine Spielfigur und ein Papierball",
            auftrag: "Beschrifte die Felder oben mit 1 und 2, unten mit 3 und 4. Starte mit dem Ball in 2. Die Figur deckt 4. Schiebe den Ball zu zwei freien Zielen. Versetze die Figur nach 3 und prüfe beide Ziele neu.",
            beobachtung: "Welches Ziel bleibt frei, wenn die Deckung wechselt?",
            alternative: "Stelle dir die vier Felder 1 bis 4 vor. Der Ball liegt in 2. Erst ist 4 gedeckt, dann 3. Nenne für beide Fälle die zwei freien Ziele.",
            beispiel: "Von 2 sind zuerst 1 und 3 frei, dann 1 und 4. Welches Ziel kommt in beiden Paaren vor? Prüfe auch, dass der Startplatz nicht als Ziel mitzählt.",
            wechsel: "Wie verändern sich die freien Ziele, wenn der Ball in 4 startet und die Figur zuerst 1 und danach 2 deckt?",
            bewegung: true),
        "sport-6-plan-v2": Werkstattpraxis(
            material: "Ein Blatt, ein Papierball und vier Figuren für Ballbesitz, zwei Ziele und Deckung",
            auftrag: "Stelle je ein Ziel vor und hinter die Figur mit Ball. Decke zuerst das vordere, dann das hintere Ziel. Starte beide Züge mit Blick nach vorn. Drehe die Figur vor einem Pass nach hinten.",
            beobachtung: "Bei welchem Spielzug muss sich die Figur drehen und warum?",
            alternative: "Die Figur schaut nach vorne. Ein Ziel ist vor ihr, eines hinter ihr. Erst ist das vordere Ziel gedeckt, dann das hintere. Beschreibe, wann eine Drehung nötig wäre.",
            beispiel: "Bei Deckung vorne plane ich die Drehung nach hinten. Ist hinten gedeckt, bleibt vorne frei. Welches freie Ziel liegt hinter deiner Figur?",
            wechsel: "Beide Ziele sind gedeckt. Eine Figur löst sich zur Seite. Was prüfst du, bevor du ihr den Ball zuspielst?",
            bewegung: true)
    ]
}

extension Werkstattpraxis {
    /// Die Karten werden vor jeder Runde gemischt. Nur der bestätigte
    /// Wortlaut der aktuellen Karte bestimmt die Gegenfrage. Ein Werkstück
    /// oder die Ursache einer abweichenden Wahl wird damit nicht beurteilt.
    static func technikImpuls(_ thema: Lernkompass.Thema) -> String? {
        let a = thema.letzte
        let k = a.karte
        guard k.fach == .technik, karten[k.id] != nil,
              let paar = Fachaufgaben.nachID[k.id], paar.lektion == thema.lektion,
              k.stufe == paar.karte.stufe, k.frage == paar.karte.frage,
              k.tipp == paar.karte.tipp, k.grund == paar.karte.grund,
              k.antworten.indices.contains(a.wahl), k.antworten.indices.contains(k.richtig),
              k.antworten.count == paar.karte.antworten.count,
              Set(k.antworten) == Set(paar.karte.antworten),
              k.antworten[k.richtig] == paar.karte.antworten[paar.karte.richtig] else { return nil }

        if a.passt {
            // Der Abstand endet bei der ersten Anzeige, auch wenn das Kind
            // die Karte erst Tage danach bestätigt. Keine neue Merkfrist.
            guard !a.mitTipp, thema.begegnung == .gleicheFrage,
                  let abstand = thema.abstand, abstand >= 86_400 else { return nil }
            switch k.id {
            case "technik-3-messen-v2":
                return "Ein Haarband soll sich dehnen und danach wieder gleich lang sein. Wann misst du seine Länge?"
            case "technik-3-modell-v2":
                return "Vergleiche zwei Papierbrücken mit verschieden hohen Rändern. Wie misst du bei jeder, wie weit die Mitte sinkt?"
            case "technik-5-muster-v2":
                return "Lege vier Quadrate mit dem Pfeil nach oben auf ein Raster mit drei mal drei Feldern. Wie bleibt die rechte Spalte frei?"
            case "technik-5-massstab-v2":
                return "Eine Modellbank wackelt. Wie vergleichst du eine und zwei Stecklaschen bei gleicher Sitzfläche?"
            case "technik-6-verbrauch-v2":
                return "Drei Papierstreifen sind je 12 cm lang. Die Reihe soll 30 cm lang werden. Wie breit ist jede der zwei gleichen Überlappungen?"
            default: return nil
            }
        }

        let wieder = thema.gleicheAbweichung
        switch (k.id, k.antworten[a.wahl]) {
        case ("technik-3-messen-v2", "Band B"):
            return wieder
                ? "Fahre mit dem Finger eine Schlaufe nach. Wo müsste sich das steife Band B biegen?"
                : "Band B ist steif. Wie bringst du die beiden Enden zu einer Schlaufe zusammen?"
        case ("technik-3-messen-v2", "Band C"):
            return wieder
                ? "Zeichne einen Strich beim Ende von Band C. Wo liegt das Ende, während du leicht ziehst?"
                : "Band C wird beim Ziehen länger. Was passiert dabei mit der Grösse der Schlaufe?"
        case ("technik-3-modell-v2", "Die flache bekommt zwei Knöpfe, die gefaltete einen."):
            return wieder
                ? "Zeichne dieselbe flache Brücke einmal mit einem und einmal mit zwei Knöpfen. Was ändert sich schon ohne Falte?"
                : "Auf einer Brücke liegen zwei Knöpfe, auf der anderen einer. Was ändert sich ausser der Faltung?"
        case ("technik-3-modell-v2", "Unter die gefaltete stelle ich eine zusätzliche Stütze."):
            return wieder
                ? "Zeichne die gefaltete Brücke mit und ohne die zusätzliche Stütze. Wo hängt das Papier jeweils frei?"
                : "Welche Stelle der gefalteten Brücke trägt die zusätzliche Stütze mit?"
        case ("technik-5-muster-v2", "Ein Quadrat in jede Ecke, ein Pfeil nach unten"):
            return wieder
                ? "Zeichne die vier Pfeile so wie gewählt in die Ecken. Drehe den Pfeil nach oben, der nach unten zeigt. Welche Reihe bleibt frei?"
                : "Die mittlere Reihe bleibt frei. Zeigen auch alle vier Pfeile in die verlangte Richtung?"
        case ("technik-5-muster-v2", "Je ein Quadrat in der Mitte jeder Seite, alle Pfeile nach oben"):
            return wieder
                ? "Markiere die vier Seitenmitten im Raster. Zähle die freien Felder in jeder Zeile einzeln. Wo findest du drei nebeneinander?"
                : "Die Pfeile zeigen nach oben. Kannst du eine ganze Zeile nachfahren, ohne ein belegtes Feld zu berühren?"
        case ("technik-5-massstab-v2", "Wie viele Erwachsene die echte Bank trägt"):
            return wieder
                ? "Zeichne eine Stecklasche vor und nach dem Herausziehen. Was siehst du am Modell? Was bleibt über das Gewicht auf der echten Bank offen?"
                : "Woran erkennst du, ob die Lasche heil bleibt? Was weisst du damit über die Tragkraft der echten Bank?"
        case ("technik-5-massstab-v2", "Wie lange die echte Bank im Regen hält"):
            return wieder
                ? "Stell dir eine Stecklasche aus Papier und eine gleich grosse aus Metall vor. Was könnte im Regen unterschiedlich sein?"
                : "Welche Angaben zum Material der echten Bank fehlen dir, um die Wirkung von Regen zu beurteilen?"
        case ("technik-6-verbrauch-v2", "Zweimal 20 cm, weil die Überlappung die Länge nicht ändert"):
            return wieder
                ? "Markiere 40 cm auf Papier. Lege zwei Streifen von je 20 cm aneinander. Welches Stück fehlt, sobald sich die Enden um 4 cm überlappen?"
                : "Zwei Stücke von je 20 cm reichen genau bis 40 cm, wenn sie aneinanderstossen. Was ändert sich beim Überlappen?"
        case ("technik-6-verbrauch-v2", "Zweimal 24 cm, weil jedes Ende 4 cm zusätzlich braucht"):
            return wieder
                ? "Zeichne zwei Streifen von je 24 cm mit 4 cm Überlappung. Fahre die Reihe nur einmal ab. Wo berührst du beide Streifen zugleich?"
                : "Wie viele doppelte Abschnitte entstehen, wenn du die zwei Enden an einer Stelle übereinanderlegst?"
        default: return nil
        }
    }
}
