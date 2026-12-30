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

/// Ein frischer Auftrag nach einer späteren, bestätigten Kartenwahl.
/// Der Selbstvergleich bleibt lokal auf dieser Seite und hat keine Abgabe.
public struct Werkstattwechsel: Equatable, Sendable {
    public enum Teil: Equatable, Sendable { case tipp, vergleich }

    public let frage: String
    fileprivate let hilfe: String
    fileprivate let lösung: String
    public private(set) var tippOffen = false
    public private(set) var vergleichOffen = false

    fileprivate init(_ frage: String, _ hilfe: String, _ lösung: String) {
        self.frage = frage
        self.hilfe = hilfe
        self.lösung = lösung
    }

    public var tipp: String? { tippOffen ? hilfe : nil }
    public var vergleich: String? { vergleichOffen ? lösung : nil }

    /// Lesefenster und Stimme erhalten nur den sichtbaren Teil.
    public var lesestoff: [String] {
        var zeilen = [frage]
        if let tipp { zeilen.append("Tipp. " + tipp) }
        if let vergleich { zeilen.append("Zum Vergleichen. " + vergleich) }
        return zeilen
    }

    public mutating func wechseln(_ teil: Teil, von früher: Self, aktiv: Bool) -> Bool {
        guard aktiv, self == früher else { return false }
        switch teil {
        case .tipp: tippOffen.toggle()
        case .vergleich: vergleichOffen.toggle()
        }
        return true
    }

    public mutating func zudecken() {
        tippOffen = false
        vergleichOffen = false
    }
}

extension Werkstattpraxis {
    struct Anstoss: Equatable, Sendable {
        let frage: String
        let wechsel: Werkstattwechsel?
    }

    /// Vorherige Versuche zählen nach dem Wortlaut der Wahl, auch wenn
    /// das Mischen die Antwort beim zweiten Mal an eine andere Stelle setzt.
    static func anstoss(_ thema: Lernkompass.Thema) -> Anstoss? {
        let a = thema.letzte
        let k = a.karte
        guard karten[k.id] != nil, let paar = Fachaufgaben.nachID[k.id],
              paar.lektion == thema.lektion, k.fach == paar.karte.fach,
              k.stufe == paar.karte.stufe, k.frage == paar.karte.frage,
              k.tipp == paar.karte.tipp, k.grund == paar.karte.grund,
              k.antworten.indices.contains(a.wahl), k.antworten.indices.contains(k.richtig),
              paar.karte.antworten.indices.contains(paar.karte.richtig),
              k.antworten.count == paar.karte.antworten.count,
              Set(k.antworten) == Set(paar.karte.antworten),
              k.antworten[k.richtig] == paar.karte.antworten[paar.karte.richtig] else { return nil }

        if a.passt {
            // Das Ende der Wartezeit ist die erste Anzeige, nicht die Abgabe.
            guard !a.mitTipp, thema.begegnung == .gleicheFrage,
                  let abstand = thema.abstand, abstand >= 86_400,
                  let wechsel = weitereAufgabe(k.id) else { return nil }
            return Anstoss(frage: wechsel.frage, wechsel: wechsel)
        }
        guard let frage = rückfrage(k.id, k.antworten[a.wahl], wieder: thema.gleicheAbweichung)
        else { return nil }
        return Anstoss(frage: frage, wechsel: nil)
    }

    private static func weitereAufgabe(_ id: String) -> Werkstattwechsel? {
        switch id {
        case "nmg-4-vergleich-v2":
            return Werkstattwechsel(
                "Du planst einen Versuch mit zwei Kressepflanzen. Wie prüfst du, ob mehr Lichtstunden am Tag das Wachstum in die Höhe verändern?",
                "Stell dir vor, die Pflanze mit mehr Lichtstunden bekommt auch mehr Wasser. Was wäre dann schwer zu erklären?",
                "Ich nehme zwei gleich grosse Kressepflanzen. Erde, Wassermenge, Wärme und Lichtstärke sind gleich. Eine bekommt täglich länger Licht. Nach einer Woche vergleiche ich, wie viel jede gewachsen ist. Das gilt für dieses Paar.")
        case "informatik-1-muster-v2":
            return Werkstattwechsel(
                "Ein Tierpaar ruft immer «miau, wau». Du hörst «miau, wau, miau, miau». Welchen Laut tauschst du aus?",
                "Mach nach je zwei Lauten eine kleine Pause. Klingen beide Paare gleich?",
                "Ich ersetze das letzte «miau» durch «wau». Jetzt höre ich «miau, wau» und noch einmal «miau, wau».")
        case "informatik-3-quelle-v2":
            return Werkstattwechsel(
                "Das Plakat zum Puppenspiel zeigt zwei Hasen. Im Plan des Theaters steht «Puppenspiel heute in Saal 3». Womit prüfst du den Ort?",
                "Wo findest du den Namen der Vorstellung, den Tag und die Nummer des Saals zusammen?",
                "Im heutigen Plan des Theaters finde ich das Puppenspiel in Saal 3. Die zwei Hasen auf dem Plakat verraten mir den Saal nicht. Ob sich der Plan noch ändert, bleibt offen.")
        case "informatik-4-pixel-v2":
            return Werkstattwechsel(
                "Eins heisst voll, Null heisst leer. Fünf Felder sind voll, leer, voll, leer, voll. Du leerst nur die Mitte. Wie lautet der neue Code?",
                "Zähle von links bis zur Mitte der fünf Felder. Welche Ziffer brauchst du dort für ein leeres Feld?",
                "In der Mitte liegt Feld drei. Es wird leer. Jetzt sind nur die beiden äusseren Felder voll. Von links lese ich Eins, Null, Null, Null, Eins.")
        case "technik-3-messen-v2":
            return Werkstattwechsel(
                "Ein Haarband soll sich dehnen und danach wieder gleich lang sein. Wann misst du seine Länge?",
                "Stell dir vor, das Band bleibt nach dem Ziehen ein kleines Stück länger. Womit kannst du seine Länge dann vergleichen?",
                "Ich messe zwischen denselben zwei Stellen vor dem Dehnen, beim Dehnen und nach dem Loslassen. Bei 8 cm, dann 10 cm und wieder 8 cm hat das Band seine erste Länge wieder erreicht.")
        case "technik-3-modell-v2":
            return Werkstattwechsel(
                "Vergleiche zwei Papierbrücken mit verschieden hohen Rändern. Wie misst du bei jeder, wie weit die Mitte sinkt?",
                "Denk an zwei Bilder derselben Brücke. Auf einem liegt die Last in der Mitte, auf dem anderen fehlt sie. Welche Höhen brauchst du?",
                "Ich halte den Abstand der Stützen gleich. Ich messe bei jeder Brücke die Höhe der Mitte über dem Tisch, erst ohne Last und dann mit demselben Gewicht in der Mitte. Die erste Höhe minus die zweite zeigt, wie weit die Mitte sinkt.")
        case "technik-5-muster-v2":
            return Werkstattwechsel(
                "Lege vier Quadrate mit dem Pfeil nach oben auf ein Raster mit drei mal drei Feldern. Wie bleibt die rechte Spalte frei?",
                "Halte die Spalte ganz rechts in Gedanken frei. Wie viele Felder kannst du in den anderen beiden Spalten nutzen?",
                "Ich belege oben links einen Block aus zwei Reihen mit je zwei Quadraten. Alle Pfeile zeigen nach oben. Die drei Felder der rechten Spalte und die ganze unterste Reihe bleiben frei.")
        case "technik-5-massstab-v2":
            return Werkstattwechsel(
                "Zwei Papierdächer haben je zwei Stecklaschen. Einmal liegen sie eng zusammen, einmal weit auseinander. Wie prüfst du, welches Dach weniger kippt?",
                "Nur der Abstand der Laschen soll sich ändern. Wo legst du bei beiden Dächern denselben kleinen Radiergummi hin?",
                "Ich nehme zwei gleich grosse Dächer aus demselben Papier. Die Laschen sitzen jeweils gleich weit links und rechts von der Mitte. Ich lege den Radiergummi ganz links an den Rand. Ich messe, wie weit dieser Rand bei jedem Dach sinkt.")
        case "technik-6-verbrauch-v2":
            return Werkstattwechsel(
                "Vier Papierstreifen sind je 9 cm lang. Die Reihe soll 30 cm lang werden. Wie breit ist jede der drei gleichen Überlappungen?",
                "Wie lang ist die Reihe ohne Überlappung? Wie verteilst du die überschüssige Länge auf die drei Verbindungen?",
                "Viermal 9 cm sind 36 cm. Für 30 cm müssen insgesamt 6 cm doppelt liegen. Ich teile 6 cm durch drei. Jede Überlappung ist 2 cm breit. Zur Probe rechne ich 36 cm minus dreimal 2 cm. Das ergibt 30 cm.")
        case "musik-1-paar-v2":
            return Werkstattwechsel(
                "Vier Schläge. Nur beim zweiten und beim dritten ruft ein Vogel. Bei welchen beiden Schlägen bleibt es still?",
                "Denk an vier Plätze in einer Reihe. Welche zwei sind schon mit einem Ruf besetzt?",
                "Erst ist es still. Dann kommt zweimal ein Ruf. Am Schluss ist es wieder still. Die Pausen liegen auf dem ersten und dem vierten Schlag.")
        case "musik-5-begriffe-v2":
            return Werkstattwechsel(
                "Ein Ton pro Schlag, immer gleich hoch. Erst leise, dann zweimal laut, zuletzt leise. Wie liegen die vier Punkte und wie gross sind sie?",
                "Die Punktgrösse zeigt die Lautstärke. Was verraten dir der gleichmässige Puls und die Tonhöhe über die Mitte jedes Punktes?",
                "Alle Punkte liegen auf gleicher Höhe. Von Mitte zu Mitte ist es immer gleich weit. Für die Lautstärke stehen der Reihe nach ein kleiner, zwei grosse und ein kleiner Punkt.")
        case "musik-6-tempozahl-v2":
            return Werkstattwechsel(
                "Drei Töne dauern einen, drei und zwei Schläge. Jeder Schlag dauert eine Sekunde. Wie lange dauert jeder Ton bei doppeltem Tempo?",
                "Wie lange dauert ein einzelner Schlag, wenn nun zwei Schläge in eine Sekunde passen?",
                "Die Zahl der Schläge pro Ton bleibt gleich. Jeder Schlag dauert jetzt eine halbe Sekunde. Der erste Ton dauert eine halbe Sekunde, der zweite dreimal so lange, also anderthalb Sekunden, und der dritte eine Sekunde.")
        case "musik-6-aufnahme-v2":
            return Werkstattwechsel(
                "Sechs Töne folgen lückenlos aufeinander. Wie bildest du mit zwei kurzen Pausen drei Zweiergruppen, ohne die Tonanfänge zu verschieben?",
                "Stell dir die Töne als sechs Balken vor. Welcher Balken müsste für eine Pause direkt nach dem ersten Paar etwas kürzer werden?",
                "Der zweite und der vierte Ton enden etwas früher. So entsteht je eine Pause vor Ton drei und vor Ton fünf. Alle Töne beginnen wie vorher. Die Paare sind eins und zwei, drei und vier, fünf und sechs.")
        case "gestalten-2-bildteil-v2":
            return Werkstattwechsel(
                "Ein Fuchs steht neben einem Busch. Im nächsten Bild ragt nur noch seine Schwanzspitze aus dem Busch. Welche Geschichte passt dazu?",
                "Was könnten die Blätter jetzt verdecken?",
                "Der Fuchs könnte sich im Busch versteckt haben. Die Blätter verdecken fast den ganzen Fuchs. Nur seine Schwanzspitze schaut heraus. Vielleicht sucht er dort auch etwas.")
        case "gestalten-6-perspektive-v2":
            return Werkstattwechsel(
                "Zwei gleich grosse Ballone schweben am Himmel. Der gestreifte soll näher wirken als der gepunktete. Welche zwei Bildideen helfen dabei?",
                "Denke an die Grösse im Bild und an die Stelle, wo sich die Ballone überdecken. Welcher Rand soll dort durchlaufen?",
                "Ich zeichne den gestreiften Ballon grösser. Er verdeckt einen Teil des gepunkteten. Der Rand des gestreiften läuft durch, der andere ist unterbrochen. Beide Merkmale lassen den gestreiften Ballon näher wirken.")
        case "gestalten-6-beleg-v2":
            return Werkstattwechsel(
                "Der Stern auf einem Plan ist schwer zu finden. Einmal wird er grösser, einmal bekommt er mehr Platz. Wie prüfst du, was hilft?",
                "Vergleiche die Entwürfe mit dem ersten Plan. Was sollte beim Betrachten jedes Plans gleich bleiben?",
                "Ich vergleiche alle drei Pläne bei gleichem Licht aus derselben Entfernung. Ich prüfe bei jedem Entwurf, ob ich den Stern deutlicher erkenne als im ersten Plan. Beide Änderungen könnten gleich gut helfen.")
        case "sport-1-richtung-v2":
            return Werkstattwechsel(
                "Eine Kiste sperrt eine von zwei Bahnen. Erst rollt der Ball links frei zum Tor, dann rechts. Wo steht die Kiste jeweils?",
                "Denk dir für jede Fahrt eine Spur für den Ball. Welche Bahn bleibt für die Kiste übrig?",
                "Zuerst steht die Kiste rechts. So ist links Platz für den Ball. Danach steht die Kiste links. Jetzt ist die rechte Bahn frei.")
        case "sport-1-punkte-v2":
            return Werkstattwechsel(
                "Ball A liegt ganz im Kreis. Ball B liegt auf dem Rand. Erst zählt der Rand mit, dann nur noch das Innere. Welcher Ball zählt nicht mehr?",
                "Denk an jeden Ball einzeln. Wo wird aus einem Ja ein Nein?",
                "Ball B zählt nicht mehr. Er liegt auf dem Rand. Ball A liegt ganz im Kreis und zählt beide Male.")
        case "sport-2-wechsel-v2":
            return Werkstattwechsel(
                "Lio sucht und Bea versteckt sich. Beim Mond tauschen sie. Bei der Sonne bleibt es so. Die Bilder zeigen Mond, Sonne, Mond. Wer sucht jeweils?",
                "Am Start steht Lios Name. Unter welchen Bildern wechselt der Name?",
                "Nach dem ersten Mond sucht Bea. Bei der Sonne sucht Bea weiter. Der zweite Mond bringt den nächsten Tausch. Nun sucht wieder Lio.")
        case "sport-3-staffel-v2":
            return Werkstattwechsel(
                "Beide Bahnen führen gerade nach unten. Wechsel im Kreis auf «Los». Welche zwei Pfeile und welches Wort zeichnest du in den Kreis?",
                "Denk an zwei Pfeile nebeneinander. Wo liegt das Ziel und welches Wort löst den Wechsel aus?",
                "Im Kreis zeigen beide Pfeile nach unten zum Ziel. Zwischen ihnen steht «Los». Die Übergabe ist im Kreis bei diesem Zeichen geplant.")
        case "sport-3-bogen-v2":
            return Werkstattwechsel(
                "Ziel vorne, Teich links, Wiese rechts. Ein Weg führt am Teich vorbei zum Ziel, der andere über die Wiese. Der Teichweg ist zu. Welcher Weg ist frei?",
                "Male das Ziel oben auf ein Blatt. Auf welcher Seite bleibt ein Weg, wenn du den Teichweg streichst?",
                "Auf dem Plan liegt der Teich links und die Wiese rechts. Der freie Weg führt vom Start nach rechts über die Wiese und von dort zum Ziel vorne.")
        case "sport-4-beobachtung-v2":
            return Werkstattwechsel(
                "Stell dir zwei Figuren vor. A geht zweimal tief nach links. B geht tief nach links und dann tief nach rechts. Was bleibt gleich, was ändert sich?",
                "Vergleiche zuerst die Höhe bei beiden Schritten. In welche Richtung geht der zweite Schritt bei A und bei B?",
                "Beide Figuren machen zwei tiefe Schritte. Der erste geht bei beiden nach links. Nur der zweite ist anders. A geht nach links und B nach rechts.")
        case "sport-5-rhythmus-v2":
            return Werkstattwechsel(
                "Sechs Schläge kommen in gleichen Abständen. Nur 2 und 5 sind betont. Dort stehen grosse Schritte, sonst kleine. Wie lautet die Folge im Plan?",
                "Zeichne sechs Kästchen. Wo gehören die beiden Zeichen für die starken Schläge hin?",
                "Klein, gross, klein, klein, gross, klein. Die grossen Schritte stehen auf 2 und 5. Die Zeit zwischen den Schlägen bleibt gleich.")
        case "sport-6-teilung-v2":
            return Werkstattwechsel(
                "Fünf Felder liegen in einer Reihe von 1 bis 5. Ball in 3, Ziele in 1 und 5. Deckung erst in 2, dann in 5. Welcher gerade Pass ist jeweils frei?",
                "Prüfe für beide Ziele das Feld dazwischen und das Ziel selbst. Wo liegt jeweils die Deckung?",
                "Zuerst ist der Pass über 4 nach 5 frei. In 2 ist der Weg nach 1 gesperrt. Danach ist 5 selbst gedeckt und der Pass über 2 nach 1 frei.")
        case "sport-6-plan-v2":
            return Werkstattwechsel(
                "Die Figur blickt in beiden Plänen zuerst nach links. Erst ist das rechte Ziel gesperrt, dann das linke. Wann braucht sie vor dem Pass eine Drehung?",
                "Welche Seite liegt für die Figur vorne und in welchem Bild ist der Weg dorthin frei?",
                "Im ersten Bild ist links frei. Der direkte Pass nach links ist möglich. Im zweiten Bild ist nur rechts frei. Dazu braucht die Figur eine Drehung.")
        default: return nil
        }
    }

    private static func rückfrage(_ id: String, _ wahl: String, wieder: Bool) -> String? {
        switch (id, wahl) {
        case ("nmg-4-vergleich-v2", "Ich stelle B in einen dunklen Schrank und gebe A mehr Wasser."):
            return wieder
                ? "Folge in Gedanken dem Licht vom Fenster zu Topf A und dann zum geschlossenen Schrank. Wie viel Licht erreicht dort Topf B?"
                : "Topf B steht im dunklen Schrank, A am Fenster. Was ändert sich für die Samen ausser der Wassermenge?"
        case ("nmg-4-vergleich-v2", "Ich benutze für A andere Samen und giesse beide gleich."):
            return wieder
                ? "Stell dir an jedem Topf ein Schild mit der Samensorte und der Wassermenge vor. Welche Angabe ist auf beiden Schildern gleich?"
                : "Du nimmst für A andere Samen und giesst beide Töpfe gleich. Was kannst du dabei über verschiedene Wassermengen erfahren?"
        case ("informatik-1-muster-v2", "Die erste Form wird ein Stern."):
            return wieder
                ? "Sage für einen Kreis «rund» und für einen Stern «zack». Klingt das erste Paar auf dem Stempel wie «zack, zack»?"
                : "Machst du aus dem ersten Kreis einen Stern, stehen vorne zwei Sterne. Wie beginnt das Paar auf dem Stempel?"
        case ("informatik-1-muster-v2", "Die zweite Form wird ein Kreis."):
            return wieder
                ? "Für den Kreis machst du eine Faust. Für den Stern öffnest du die Hand. Was macht deine Hand beim zweiten Bild des Stempels?"
                : "Wenn du das zweite Bild änderst, hast du vorne zwei Kreise. Was kommt auf dem Stempel nach dem ersten Kreis?"
        case ("informatik-3-quelle-v2", "Mit der Grösse der Schrift auf dem Plakat"):
            return wieder
                ? "Flüstere «Mit uns blitzschnell zum See!» und sage es dann laut. Welche Uhrzeit hörst du dabei?"
                : "Was verrät die Grösse der Buchstaben darüber, wann die Linie 3 heute abfahren soll?"
        case ("informatik-3-quelle-v2", "Mit dem Bild des schnellsten Busses"):
            return wieder
                ? "Stell dir zwei Fahrten vor. Derselbe Bus fährt am Morgen und am Abend. Wie unterscheidest du die Fahrten, wenn du nur das Bild des Busses hast?"
                : "Du hast das Busbild gewählt. Welche Angabe fehlt dir, um die Abfahrt an deiner Haltestelle zu prüfen?"
        case ("informatik-4-pixel-v2", "Das erste Feld wird leer."):
            return wieder
                ? "Hebe bei einer Eins einen Finger und lass ihn bei einer Null unten. Was macht dein Finger am Anfang der alten und der neuen Zeile?"
                : "Schau ganz links auf die erste Ziffer der neuen Zeile. Welche Ziffer müsste dort stehen, damit das Feld leer wird?"
        case ("informatik-4-pixel-v2", "Das vierte Feld wird gefüllt."):
            return wieder
                ? "Sprich bei jeder Eins «Ton» und bei jeder Null «Pause». Was sagst du in der alten und der neuen Zeile jeweils am vierten Platz?"
                : "Vergleiche die letzte Ziffer beider Zeilen. Was müsste sich dort ändern, damit das vierte Feld gefüllt wird?"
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
        case ("musik-1-paar-v2", "Beim ersten Schritt"):
            return wieder
                ? "Stell dir vier Nester vor. Im ersten, dritten und vierten piepst ein Küken. In welchem Nest ist es still?"
                : "Du hast den ersten Schritt gewählt. Klingt es schon beim Start oder erst danach?"
        case ("musik-1-paar-v2", "Beim vierten Schritt"):
            return wieder
                ? "Denk an vier Türen. An der ersten und an den letzten beiden hängt je eine Glocke. Welche Tür hat keine?"
                : "Du hast den letzten Schritt gewählt. Wie viele Töne kommen ganz am Schluss direkt nacheinander?"
        case ("musik-5-begriffe-v2", "Gleich grosse Punkte rücken näher zusammen."):
            return wieder
                ? "Zu jedem Ticken einer Uhr klingt ein Trommelschlag. Jeder Schlag ist lauter als der vorige. Wie zeigst du das mit Punkten?"
                : "Bei deiner Wahl rücken die Punkte enger zusammen. Was passiert dann mit der Zeit von einem Tonanfang bis zum nächsten?"
        case ("musik-5-begriffe-v2", "Gleich grosse Punkte liegen immer höher und weiter auseinander."):
            return wieder
                ? "Stell dir vor, jeder Punkt der ersten Fassung hat eine feste Mitte. Was kannst du an den Punkten ändern, ohne ihre Mitte zu verschieben?"
                : "Die gewählten Punkte steigen und rücken auseinander. Zeigen sie damit eine Änderung der Lautstärke oder der Tonhöhe und der Zeitabstände?"
        case ("musik-6-tempozahl-v2", "Nur der lange Ton dauert jetzt einen Schlag."):
            return wieder
                ? "Der erste Ton füllt zwei Kästchen, die beiden anderen je eines. Alle Kästchen werden schmaler. Wie viele gehören noch zum ersten Ton?"
                : "Der erste Ton dauert bei deiner Wahl einen Schlag. Wie lang ist er damit im Vergleich zum zweiten Ton?"
        case ("musik-6-tempozahl-v2", "Alle Töne dauern jetzt zwei Schläge."):
            return wieder
                ? "Die ganze Figur passt in vier Felder. Ein Feld steht für einen Schlag. Wie viele Felder bräuchtest du für drei Töne mit je zwei Schlägen?"
                : "Bei deiner Wahl dauert jeder Ton zwei Schläge. Ist der erste Ton dann noch doppelt so lang wie der zweite?"
        case ("musik-6-aufnahme-v2", "In B wurde der vierte Ton höher."):
            return wieder
                ? "Stell dir jeden Ton als Balken vor. Alle Anfänge bleiben fest. Nur der dritte Balken endet früher. Wo entsteht freier Platz?"
                : "Du hast einen höheren vierten Ton gewählt. Was verrät dir die Stille vor diesem Ton über seine Höhe?"
        case ("musik-6-aufnahme-v2", "In B hat der erste Ton später begonnen."):
            return wieder
                ? "Vier Lampen leuchten nacheinander ohne Pause auf. Nur die dritte Lampe geht nun etwas früher aus. Wann ist es kurz dunkel?"
                : "Du hast einen späteren Start gewählt. Wann beginnt der erste Ton in der zweiten Fassung im Vergleich zur ersten?"
        case ("gestalten-2-bildteil-v2", "Der Berg wird durchsichtig."):
            return wieder
                ? "Denk an einen gelben Kreis. Ein Buch deckt die untere Hälfte zu. Welcher Teil des Kreises ist noch zu sehen?"
                : "Du hast einen durchsichtigen Berg gewählt. Könnte er dann die halbe Sonne verstecken?"
        case ("gestalten-2-bildteil-v2", "Der Himmel hat jetzt eine andere Farbe."):
            return wieder
                ? "Stell dir den Himmel als blaues Blatt vor. Ein gelber Kreis rutscht hinter einen Berg aus Papier. Welche Farbe hat das Blatt jetzt?"
                : "Du hast eine neue Himmelsfarbe gewählt. Musst du den Himmel neu malen, wenn die Sonne im Bild tiefer rutscht?"
        case ("gestalten-6-perspektive-v2", "Ich zeichne das rote kleiner und lasse es vom blauen verdecken."):
            return wieder
                ? "Stell dir zwei Papierboote vor. Das grössere blaue liegt zum Teil auf dem kleineren roten. Welchen Umriss kannst du ganz verfolgen?"
                : "Das blaue Boot verdeckt bei deiner Wahl einen Teil des roten. Welches Boot wirkt dadurch näher?"
        case ("gestalten-6-perspektive-v2", "Ich zeichne beide gleich gross nebeneinander."):
            return wieder
                ? "Denk an zwei gleich grosse Tassen. Eine steht im Bild halb vor der anderen. Von welcher Tasse ist noch der ganze Umriss zu sehen?"
                : "Bei deiner Wahl sind die Boote gleich gross und nebeneinander. Verdeckt dabei ein Boot einen Teil des anderen?"
        case ("gestalten-6-beleg-v2", "Ich zähle, welche Fassung mehr Farben hat."):
            return wieder
                ? "Hellgelb auf Weiss und Schwarz auf Weiss haben je zwei Farben. Bei welcher Schrift ist der Unterschied zum Hintergrund grösser?"
                : "Du hast das Zählen der Farben gewählt. Was sagt dir ihre Anzahl darüber, ob du den Titel von Weitem lesen kannst?"
        case ("gestalten-6-beleg-v2", "Ich wähle die Fassung, die zuletzt fertig war."):
            return wieder
                ? "Zwei Plakate hängen am Ende eines Gangs. Ein Titel ist schon von hier zu lesen, der andere erst auf halbem Weg. Was zeigt das über ihre Lesbarkeit?"
                : "Deine Wahl hängt davon ab, welches Plakat zuletzt fertig war. Wie prüfst du die Lesbarkeit, wenn du die Reihenfolge gar nicht kennst?"
        case ("sport-1-richtung-v2", "Immer rechts"):
            return wieder
                ? "Male zwei Wege zum Tor. Streiche für den zweiten Versuch den rechten Weg durch. Welcher Weg bleibt frei?"
                : "Du hast «Immer rechts» gewählt. Was steht beim zweiten Mal auf der rechten Bahn?"
        case ("sport-1-richtung-v2", "Erst links, dann rechts"):
            return wieder
                ? "Ein Kreuz steht für die Kiste. Im ersten Bild ist es links, im zweiten rechts. Auf welcher Seite fehlt das Kreuz jeweils?"
                : "Bei «Erst links» soll der Ball links rollen. Ist beim Start dort Platz oder steht dort die Kiste?"
        case ("sport-1-punkte-v2", "Der Ball hinter der Linie"):
            return wieder
                ? "Denk dir für jeden Treffer einen Stern. Welcher Ball hatte schon vor dem Wechsel einen Stern?"
                : "Du hast «Der Ball hinter der Linie» gewählt. Zählte er schon bei der ersten Regel?"
        case ("sport-1-punkte-v2", "Keiner von beiden"):
            return wieder
                ? "Male einen Punkt direkt auf die Linie. Darf er beim ersten Mal zählen und wie ist es beim zweiten Mal?"
                : "Bei «Keiner von beiden» kommt kein Treffer dazu. Was sagt die neue Regel über die Linie?"
        case ("sport-2-wechsel-v2", "Erst Jan, dann Mia"):
            return wieder
                ? "Am Anfang steht auf dem Blatt «Mia fängt». Bei welchem Zeichen muss sich der Name ändern?"
                : "Bei «Erst Jan» fängt Jan schon nach einer Fahne. Tauschen die Kinder bei diesem Zeichen?"
        case ("sport-2-wechsel-v2", "Beide Male Jan"):
            return wieder
                ? "Zwei Kästchen zeigen die Zeit vor und nach dem Tausch. Kann in beiden Kästchen Jan als Fänger stehen?"
                : "Bei «Beide Male Jan» bleibt der Name gleich. Was passiert aber beim Zeichen mit zwei Fahnen?"
        case ("sport-3-staffel-v2", "Wir treffen uns vor dem Streifen auf «Jetzt»."):
            return wieder
                ? "Male den Streifen auf Papier aus. Muss der Punkt für die Übergabe in der farbigen Fläche oder vor ihr liegen?"
                : "In deiner Absprache steht «vor dem Streifen». Ist die Stelle für die Übergabe dort schon erreicht, wenn «Jetzt» ertönt?"
        case ("sport-3-staffel-v2", "Wir laufen im Streifen aufeinander zu."):
            return wieder
                ? "Auf dem Plan liegt das Ziel rechts. Zwei Pfeilspitzen zeigen zueinander. Was muss sich ändern, damit beide zum Ziel zeigen?"
                : "In deiner Wahl laufen beide «aufeinander zu». Zeigen ihre Wege im Streifen dann in dieselbe Richtung?"
        case ("sport-3-bogen-v2", "Turm vorne, Brunnen rechts. Ich gehe nach rechts."):
            return wieder
                ? "Male den Turm oben in die Mitte und den Brunnen links. Auf welcher Seite vom geraden Weg liegt der Umweg?"
                : "Du hast «Brunnen rechts» gewählt. Auf welcher Seite ist der Brunnen in der Aufgabe, wenn der Turm vorne ist?"
        case ("sport-3-bogen-v2", "Turm vorne, Brunnen links. Ich gehe geradeaus."):
            return wieder
                ? "Stell dir vor, der gerade Strich zum Turm ist ausradiert. An welchem Ort führt der übrige Weg vorbei?"
                : "Dein Weg führt «geradeaus». Ist der direkte Weg zum Turm auf dem Plan offen oder gesperrt?"
        case ("sport-4-beobachtung-v2", "Die Figur wechselt nach links."):
            return wieder
                ? "Für jeden Schritt steht ein Pfeil, für den Kopf ein Punkt. Was ändert sich im letzten Bild von B, die Pfeilrichtung oder die Höhe des Punktes?"
                : "Bei «nach links» müsste sich die Richtung ändern. Wohin führt der zweite Schritt in Bildfolge B?"
        case ("sport-4-beobachtung-v2", "Die Figur macht einen Schritt weniger."):
            return wieder
                ? "Ordne jedem Schritt von A einen Schritt von B zu. Fehlt ein Partner oder unterscheiden sich die beiden letzten Bilder in der Höhe?"
                : "Du hast «einen Schritt weniger» gewählt. Wie viele Schritte bleiben in B, wenn du auch den tiefen Schritt zählst?"
        case ("sport-5-rhythmus-v2", "Gross, klein, klein, klein"):
            return wieder
                ? "Ein Stern zeigt den Akzent. Er wandert von Feld 1 zwei Felder weiter. Über welchem Schritt steht der Stern jetzt?"
                : "Deine Folge beginnt mit «Gross». Passt der grosse Schritt zum früheren oder zum neuen starken Schlag?"
        case ("sport-5-rhythmus-v2", "Klein, gross, klein, klein"):
            return wieder
                ? "Denke an eine Reihe mit vier Feldern. Vor dem neuen Akzent liegen zwei kleine Schritte. Welche Nummer hat das nächste Feld?"
                : "In «Klein, gross, klein, klein» steht der grosse Schritt an zweiter Stelle. Liegt dort der stärkste Schlag nach dem Wechsel?"
        case ("sport-6-teilung-v2", "Das Ziel geht von Zone 3 nach Zone 4, die Deckung bleibt."):
            return wieder
                ? "Zeichne vier Felder in einer Reihe. Ein Kreuz sperrt Feld 2. Kann eine gerade Linie von 1 nach 4 das gesperrte Feld auslassen?"
                : "In deiner Wahl geht das Ziel «nach Zone 4». Durch welche Zonen führt der gerade Weg von 1 bis 4 und wo bleibt die Deckung?"
        case ("sport-6-teilung-v2", "Das Ziel geht zur Deckung in Zone 2."):
            return wieder
                ? "Im Plan liegt das Ziel direkt neben dem Ball. Es gibt kein Feld dazwischen. Wo kann die Deckung den Pass trotzdem noch blockieren?"
                : "Bei «zur Deckung in Zone 2» liegen Ziel und Deckung am selben Ort. Ist die Zielzone selbst frei?"
        case ("sport-6-plan-v2", "Beide Male direkt nach vorne passen"):
            return wieder
                ? "Im Plan liegt ein Ziel vor der Figur und eins hinter ihr. Der Weg nach vorne ist durchgestrichen. Welches Ziel bleibt für einen Pass?"
                : "Bei «Beide Male direkt nach vorne» braucht es zweimal einen freien Weg nach vorne. Wo steht die Deckung im ersten Bild?"
        case ("sport-6-plan-v2", "Erst direkt nach vorne passen, dann drehen und nach hinten passen"):
            return wieder
                ? "Zeichne zwei Pläne mit gleichem Blick nach vorne. In Plan 1 ist der Weg vor der Figur zu, in Plan 2 der hinter ihr. Wann braucht sie eine Drehung?"
                : "Dein Plan beginnt mit «Erst direkt nach vorne». In welcher der beiden Szenen ist der Weg nach vorne tatsächlich offen?"
        default: return nil
        }
    }
}
