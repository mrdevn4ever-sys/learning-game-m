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
            auftrag: "Zeichne auf jede Karte einen Topf mit zehn Samen. Notiere Wärme und Wassermenge. Plane zwei Paare für dieselbe Frage nach der Wassermenge.",
            beobachtung: "Was darf sich bei beiden Vergleichen ändern?",
            alternative: "Sage die Bedingungen der vier Töpfe an. Lass jemanden jeweils nur den Unterschied nennen.",
            beispiel: "Alle vier Töpfe stehen gleich warm. Je zwei erhalten wenig und zwei mehr Wasser. Die Karten sind ein Plan. Ob die Samen keimen, ist noch offen.",
            wechsel: "Wie änderst du die Karten, wenn du die Wärme untersuchen willst?",
            bewegung: false),
        "informatik-1-muster-v2": Werkstattpraxis(
            material: "Zwei Löffel und zwei Stifte",
            auftrag: "Lege Löffel, Stift, Löffel, Stift. Vertausche die letzten beiden. Fahre die Reihe mit dem Finger ab.",
            beobachtung: "An welchem Platz stimmt der Wechsel zum ersten Mal nicht mehr?",
            alternative: "Sage zweimal «la, mi». Bitte jemanden, beim zweiten Mal «mi, la» zu sagen. Höre auf den ersten Unterschied.",
            beispiel: "Am dritten Platz liegt jetzt ein Stift. Dort soll die Folge wieder mit einem Löffel beginnen.",
            wechsel: "Erfinde eine Regel mit drei Dingen. Wie sagst du sie so kurz, dass jemand die Reihe zweimal legen kann?",
            bewegung: false),
        "informatik-3-quelle-v2": Werkstattpraxis(
            material: "Zwei Zettel und ein Stift",
            auftrag: "Schreibe «Büchertausch am Montag um 9» und «Änderung für Montag, Beginn um 10, Klassenrat». Eine Freundin erzählt von 11 Uhr.",
            beobachtung: "Welche Angabe prüfst du zuerst und wen fragst du bei Zweifel?",
            alternative: "Lass dir beide Mitteilungen vorlesen. Nenne jeweils die Uhrzeit und wer sie bekannt gibt.",
            beispiel: "Die zweite Notiz benennt den Klassenrat und eine Änderung. Ich prüfe, ob sie denselben Büchertausch meint, und frage dort nach.",
            wechsel: "Beide Zettel tragen jetzt ein Datum. Wie findest du heraus, welche Nachricht neuer ist und wer sie bestätigen kann?",
            bewegung: false),
        "informatik-4-pixel-v2": Werkstattpraxis(
            material: "Karopapier und zwei Stifte",
            auftrag: "Vereinbart, dass 1 ein volles und 0 ein leeres Feld bedeutet. Zeichne zwei Reihen mit je vier Feldern nach 1010 und 0110. Tauscht die Zeichnung und lest sie zurück.",
            beobachtung: "Welche Stelle verändert sich, wenn du aus 0110 die Reihe 0100 machst?",
            alternative: "Nimm vier tastbare Plätze pro Reihe. Lege für jede 1 einen Stein und lasse den Platz der 0 frei.",
            beispiel: "In der zweiten Reihe wird das dritte Feld leer. Die erste Reihe und die übrigen drei Felder bleiben gleich.",
            wechsel: "Erfinde Zeichen für drei Farben. Kann jemand damit dein Bild ohne Vorlage nachlegen?",
            bewegung: false),
        "musik-1-paar-v2": Werkstattpraxis(
            material: "Vier Karten und ein Löffel",
            auftrag: "Lege vier Karten hin. Drehe Karte zwei um. Tippe mit dem Finger nacheinander auf jede Karte. Klopfe nur bei offenen Karten mit dem Löffel leise auf den Tisch.",
            beobachtung: "Wann bleibt es still, obwohl dein Finger weitergeht?",
            alternative: "Streiche mit dem Finger über die vier Plätze. Lege an der stillen Stelle einen weichen Stoffrest hin.",
            beispiel: "Auf der zweiten Karte macht der Löffel Pause. Bis zur nächsten Karte vergeht trotzdem ein ganzer Schlag.",
            wechsel: "Wie klingt die Reihe mit zwei Pausen direkt hintereinander? Zeige die Stellen.",
            bewegung: false),
        "musik-5-begriffe-v2": Werkstattpraxis(
            material: "Vier Papierkreise und eine zweite Person",
            auftrag: "Lege die Kreise gleich weit auseinander. Eine Person zeigt im gleichen Tempo darauf. Die andere summt erst leise und dann lauter. Wiederholt mit kürzeren Abständen zwischen den Einsätzen und gleicher Lautstärke.",
            beobachtung: "Was hat sich bei jedem Durchgang verändert?",
            alternative: "Zeichne für die Lautstärke verschieden grosse Punkte. Verschiebe sie erst im zweiten Versuch näher zusammen.",
            beispiel: "Bei gleichem Puls kann ich lauter werden. Beim schnelleren Puls folgen die Töne früher aufeinander, auch wenn sie gleich laut bleiben.",
            wechsel: "Wie erkennt jemand an deiner Zeichnung, dass die letzten zwei Töne leiser und zugleich schneller werden?",
            bewegung: false),
        "musik-6-tempozahl-v2": Werkstattpraxis(
            material: "Vier gleiche Kästchen und ein Stift",
            auftrag: "Verbinde zwei benachbarte Kästchen. Zeige auf alle vier im gleichen Puls. Summe die beiden verbundenen auf einem Ton. Wiederhole die Figur mit langsamerem Puls.",
            beobachtung: "Was passiert mit dem Verhältnis von lang zu kurz?",
            alternative: "Fahre ohne Ton im Puls über die Kästchen. Tippe nur zu Beginn eines neuen Tons.",
            beispiel: "Bei langsamerem Puls dauert alles länger. Zwei Kästchen dauern immer noch doppelt so lang wie ein einzelnes.",
            wechsel: "Wie legst du zwei kurze und zwei lange Töne in sechs Felder? Zeige eine andere Reihenfolge.",
            bewegung: false),
        "musik-6-aufnahme-v2": Werkstattpraxis(
            material: "Fünf Papierstreifen und eine freie Fläche",
            auftrag: "Lege fünf Streifen dicht nebeneinander. Lass nach dem zweiten etwas Luft. Singe fünfmal «la» im selben Puls und beende das zweite «la» etwas früher. Verschiebe die Lücke hinter Ton drei.",
            beobachtung: "Wie viele Töne hörst du vor jeder Lücke?",
            alternative: "Fahre im gleichen Takt über die Streifen. Hebe den Finger an der Lücke kurz an.",
            beispiel: "Erst trennt die Lücke zwei Töne von drei. Nach dem Verschieben gehören drei Töne zur ersten Gruppe. Der Puls bleibt gleich.",
            wechsel: "Wie teilst du sieben Töne mit zwei kleinen Lücken in drei Gruppen? Lass jemand die Gruppen nachlegen.",
            bewegung: false),
        "gestalten-2-bildteil-v2": Werkstattpraxis(
            material: "Ein Blatt, ein kleiner Papierkreis und ein Stift",
            auftrag: "Zeichne ein Haus in die Mitte. Lege den Kreis erst an den linken, dann an den rechten Rand. Zeige beide Bilder einer zweiten Person.",
            beobachtung: "Wohin schaut ihr zuerst? Was ist bei euch verschieden?",
            alternative: "Lege ein Tuch als Haus und einen Deckel als Kreis. Ertaste den freien Raum neben dem Haus.",
            beispiel: "Ich sehe den Kreis am Rand zuerst. Mein Gegenüber kann zuerst das Haus sehen. Wir zeigen beide die Stelle, die uns auffällt.",
            wechsel: "Wie verändert sich dein Bild, wenn du den Kreis ganz nah ans Haus legst?",
            bewegung: false),
        "gestalten-6-perspektive-v2": Werkstattpraxis(
            material: "Zwei verschieden grosse Papierformen",
            auftrag: "Lege die grosse Form auf einen Rand der kleinen. Vertausche oben und unten. Zeichne die beiden sichtbaren Umrisse ab, ohne die Grössen zu ändern.",
            beobachtung: "Welche Kante verschwindet? Was wirkt näher?",
            alternative: "Ertaste am Rand beider Papierformen, welche Form oben liegt und welche Kante unterbrochen ist.",
            beispiel: "Liegt die kleine Form oben, bleibt ihr Rand sichtbar. Die Verdeckung kann sie näher wirken lassen, obwohl sie kleiner ist.",
            wechsel: "Welche Wirkung bleibt, wenn du gleich grosse Formen nimmst und nur den Abstand veränderst?",
            bewegung: false),
        "gestalten-6-beleg-v2": Werkstattpraxis(
            material: "Papier und zwei verschieden dunkle Stifte",
            auftrag: "Entwirf ein Schild mit einem Wegpfeil. Prüfe, ob der Pfeil aus drei Schritten Entfernung zu erkennen ist. Ändere nur eine Eigenschaft und prüfe beide Entwürfe am gleichen Ort.",
            beobachtung: "An welcher Stelle lässt sich die Richtung leichter erkennen? Woran merkst du das?",
            alternative: "Lege den Pfeil und die Nachbarlinien aus Papierstreifen. Vergleiche die freien Abstände mit den Fingern.",
            beispiel: "Ich lasse neben der Pfeilspitze mehr Platz. Eine andere Person zeigt bei beiden Entwürfen, wo es weitergeht. Ich frage, welche Stelle geholfen hat.",
            wechsel: "Gestalte ein kleines Schild für einen Bücherkorb. Welche Änderung behältst du und wie überprüfst du die Wirkung?",
            bewegung: false),
        "technik-3-messen-v2": Werkstattpraxis(
            material: "Zwei gleich lange Stoffbänder, ein Lineal und Papier",
            auftrag: "Lege beide Bänder als Schlaufe auf das Blatt. Markiere ihre Enden. Ziehe jedes Band sanft auseinander und lasse los. Vergleiche die Enden mit den Markierungen.",
            beobachtung: "Welches Band kehrt näher an seine erste Länge zurück?",
            alternative: "Bitte eine zweite Person, dir die Längen vorher und nachher zu sagen. Ordne die Zahlen den Bändern zu.",
            beispiel: "Ein Band endet wieder an seiner Marke. Das andere bleibt etwas länger. Für eine Schlaufe mit gleichbleibender Grösse probiere ich das erste aus.",
            wechsel: "Was müsstest du zusätzlich prüfen, wenn die Schlaufe weich in der Hand liegen soll?",
            bewegung: false),
        "technik-3-modell-v2": Werkstattpraxis(
            material: "Zwei gleiche Papierstreifen, zwei flache Bücher und ein Radiergummi",
            auftrag: "Lege einen Streifen als Brücke über den Spalt zwischen den Büchern. Falte den zweiten längs zu einem Winkel. Lege denselben Radiergummi nacheinander in die Mitte beider Brücken.",
            beobachtung: "Was beobachtest du bei gleicher Spannweite?",
            alternative: "Lass dir beide Seitenansichten beschreiben. Vergleiche den Abstand der Mitte zur Tischplatte.",
            beispiel: "Ist die Mitte der gefalteten Brücke weiter vom Tisch entfernt, hat sie sich unter dieser Last weniger gesenkt. Ein anderer Abstand kann das Ergebnis ändern.",
            wechsel: "Wie vergleichst du eine und zwei Längsfalten, ohne die Breite des Spalts zu ändern?",
            bewegung: false),
        "technik-5-muster-v2": Werkstattpraxis(
            material: "Ein Raster mit drei mal drei Feldern und vier gleich grosse Papierquadrate",
            auftrag: "Zeichne auf jedes Quadrat einen Pfeil. Lege alle Pfeile nach oben. Skizziere eine Anordnung in den Ecken und eine als Block.",
            beobachtung: "Wie viele freie Felder bleiben und welche bilden eine zusammenhängende Fläche?",
            alternative: "Benenne die belegten Felder reihenweise. Eine zweite Person zeigt die freien Felder mit Plättchen.",
            beispiel: "Beide Male bleiben fünf Felder. Im Block oben links bleibt unten eine freie Dreierreihe. Bei vier belegten Ecken liegt die freie Reihe in der Mitte.",
            wechsel: "Wie legst du die Teile, damit ein Quadrat mit vier freien Feldern übrig bleibt?",
            bewegung: false),
        "technik-5-massstab-v2": Werkstattpraxis(
            material: "Drei Papierstreifen, eine Papierkarte und ablösbares Klebeband",
            auftrag: "Falte aus zwei Streifen Standfüsse und lege die Karte als Sitz auf. Verbinde einen Fuss mit einem Klebestreifen. Lege den dritten Streifen als abziehbare Manschette um Karte und zweiten Fuss.",
            beobachtung: "Welcher Fuss lässt sich wechseln und wieder einsetzen? Was verschiebt sich dabei?",
            alternative: "Beschreibe, welche Verbindung du öffnen musst und wie du sie wieder schliesst. Ordne die Schritte mit Papierkarten.",
            beispiel: "Die Manschette lässt sich zur Seite abziehen. Beim erneuten Einsetzen prüfe ich, ob der Fuss noch an der markierten Stelle steht. Das Modell bleibt auf dem Tisch.",
            wechsel: "Wie vergleichst du das Wackeln mit einer und zwei Manschetten bei gleicher Sitzfläche?",
            bewegung: false),
        "technik-6-verbrauch-v2": Werkstattpraxis(
            material: "Drei Papierstreifen von je 12 cm, Lineal und Stift",
            auftrag: "Markiere auf zwei Streifen rechts je 2 cm. Lege den nächsten Streifen über die Markierung. Miss die ganze Reihe. Zeichne auch einen Plan mit nur 1 cm Überlappung.",
            beobachtung: "Wie viele doppelte Stellen musst du berücksichtigen?",
            alternative: "Lass die drei Ausgangslängen vorlesen. Lege pro Verbindung eine Marke für die doppelt gezählte Länge.",
            beispiel: "36 cm Papier mit zwei Überlappungen von je 2 cm ergeben 32 cm. Bei je 1 cm Überlappung misst die Reihe 34 cm.",
            wechsel: "Du brauchst 30 cm und wieder zwei gleiche Überlappungen. Wie breit muss jede sein? Prüfe am Modell.",
            bewegung: false),
        "sport-1-richtung-v2": Werkstattpraxis(
            material: "Ein weicher Ball, zwei Tore aus Papier und eine leere Schachtel",
            auftrag: "Lege die Tore nebeneinander. Stelle die Schachtel vor das linke Tor. Rolle zum freien Tor. Stelle die Schachtel dann vor das rechte Tor und spiele nochmals.",
            beobachtung: "Wo rollt der Ball jetzt an der Schachtel vorbei?",
            alternative: "Zeige auf einer Zeichnung mit zwei Bahnen den freien Weg für den Ball.",
            beispiel: "Steht die Schachtel vor dem rechten Tor, rolle ich nach links. Vor dem Losrollen schaue ich, ob die ganze Bahn frei ist.",
            wechsel: "Wo stellst du die Schachtel hin, damit der rechte Weg frei bleibt?",
            bewegung: true),
        "sport-1-punkte-v2": Werkstattpraxis(
            material: "Klebeband und zwei weiche Bälle",
            auftrag: "Markiere eine Linie. Lege einen Ball darauf und einen ganz dahinter. Zähle zuerst nur Bälle ganz dahinter. Zähle dann auch die Linie mit.",
            beobachtung: "Welcher Ball zählt beim zweiten Mal neu dazu?",
            alternative: "Zeichne beide Bälle an der Linie ein. Sage für jede Regel, welche zählen.",
            beispiel: "Zuerst zählt nur der Ball hinter der Linie. Mit der neuen Regel zählt auch der Ball auf der Linie. Jetzt sind es zwei Treffer.",
            wechsel: "Ein dritter Ball liegt ganz vor der Linie. Wie viele Treffer zählst du mit jeder Regel?",
            bewegung: true),
        "sport-2-wechsel-v2": Werkstattpraxis(
            material: "Eine Karte mit Stern, eine mit Kreis und ein anderes Kind",
            auftrag: "Ein Kind macht Bewegungen vor, das andere macht sie nach. Beim Stern bleibt ihr in euren Rollen. Beim Kreis tauscht ihr. Zeigt zuerst den Stern, dann den Kreis.",
            beobachtung: "Wer macht nach jeder Karte die Bewegung vor?",
            alternative: "Nimm zwei Figuren. Lege einen Stift vor die Figur, die vormacht. Wechsle den Stift beim passenden Zeichen zur anderen Figur.",
            beispiel: "Ich mache vor. Beim Stern mache ich weiter. Beim Kreis bist du an der Reihe und ich mache nach.",
            wechsel: "Was passiert mit euren Rollen, wenn ihr zweimal hintereinander den Kreis zeigt?",
            bewegung: true),
        "sport-3-staffel-v2": Werkstattpraxis(
            material: "Ein weiches Tuch, zwei Markierungen und ein anderes Kind",
            auftrag: "Markiert eine Wechselzone. Geht nebeneinander zum gleichen Ziel. Gebt das Tuch in der Zone auf das vereinbarte Wort «Jetzt» weiter.",
            beobachtung: "Wo wart ihr beim Wechsel und wohin habt ihr beide geschaut?",
            alternative: "Zeige auf einem Plan mit zwei Pfeilen die Wechselzone. Sage, wann das Tuch wechseln soll.",
            beispiel: "Ich sage «Jetzt», sobald wir beide in der Zone sind. Ich lasse erst los, wenn das andere Kind das Tuch hält.",
            wechsel: "Die Wechselzone liegt jetzt hinter einer Kurve. Wo geht ihr nebeneinander und wann gebt ihr das Zeichen?",
            bewegung: true),
        "sport-3-bogen-v2": Werkstattpraxis(
            material: "Drei Karten für Start, Baum und Bank, ein Blatt und ein Stift",
            auftrag: "Lege den Baum vor den Start und die Bank rechts vom Baum. Zeichne den direkten Weg und den Umweg über die Bank. Drehe den Plan passend und gehe den Umweg.",
            beobachtung: "Woran erkennst du, dass dein Plan zur Blickrichtung passt?",
            alternative: "Zeige auf dem Plan die Bank. Beschreibe den Weg über die Bank zum Baum, während jemand eine Figur bewegt.",
            beispiel: "Ich stehe am Start mit Blick zum Baum. Zeigt der Baum auf dem Plan nach vorn und liegt die Bank rechts, stimmen beide Richtungen.",
            wechsel: "Jetzt ist der Weg vom Start zur Bank gesperrt. Wie kommst du trotzdem zum Baum?",
            bewegung: true),
        "sport-4-beobachtung-v2": Werkstattpraxis(
            material: "Zwei Bodenmarken und ein anderes Kind",
            auftrag: "Tanze mit einer Armwelle zwei Schritte nach rechts. Wiederhole die Folge und beuge beim zweiten Schritt leicht die Knie. Das andere Kind schaut zu. Tauscht dann.",
            beobachtung: "Was blieb am Weg der Füsse gleich und wann war der Kopf tiefer?",
            alternative: "Zeige die Schritte mit zwei Fingern auf dem Tisch. Senke beim zweiten Schritt die Hand etwas ab.",
            beispiel: "Beide Male gehe ich nach rechts. Nur in der zweiten Folge bin ich am Ende tiefer. Mein Gegenüber kann Richtung und Höhe einzeln beschreiben.",
            wechsel: "Wie tanzt du denselben Weg zurück, wenn du schon beim ersten Schritt tiefer gehen möchtest?",
            bewegung: true),
        "sport-5-rhythmus-v2": Werkstattpraxis(
            material: "Vier Karten mit den Zahlen 1 bis 4 und ein anderes Kind",
            auftrag: "Ein Kind klatscht vier gleichmässige Schläge und betont den ersten. Gehe dazu vier Schritte mit einem grösseren Schritt auf dem Akzent. Betont dann Schlag drei.",
            beobachtung: "Wann machst du jetzt den grossen Schritt und wie bleibt der Puls gleichmässig?",
            alternative: "Lass das andere Kind den Akzent mit einem grossen Punkt anzeigen. Zeige auf der Zahlenreihe die passende Stelle.",
            beispiel: "Jetzt ist Schritt drei grösser. Die Zeit zwischen den Schritten bleibt gleich. Zur Kontrolle zählen wir beide gleichmässig bis vier.",
            wechsel: "Welche Bewegung passt zu einer Folge mit zwei kräftigen Schlägen auf den Plätzen zwei und vier?",
            bewegung: true),
        "sport-6-teilung-v2": Werkstattpraxis(
            material: "Vier nummerierte Felder im Quadrat auf Papier, eine Spielfigur und ein Papierball",
            auftrag: "Beschrifte die Felder oben mit 1 und 2, unten mit 3 und 4. Starte mit dem Ball in 2. Die Figur deckt 4. Schiebe den Ball zu zwei freien Zielen. Versetze die Figur nach 3 und prüfe beide Ziele neu.",
            beobachtung: "Welches Ziel bleibt frei, wenn die Deckung wechselt?",
            alternative: "Sage für jede Aufstellung die Nummern der beiden freien Ziele. Eine zweite Person legt sie mit Karten aus.",
            beispiel: "Von 2 kann ich erst nach 1 oder 3 spielen. Deckt die Figur nun 3, bleiben 1 und 4 als Ziele. Die 1 war beide Male frei.",
            wechsel: "Wie verändern sich die freien Ziele, wenn der Ball in 4 startet und die Figur zuerst 1 und danach 2 deckt?",
            bewegung: true),
        "sport-6-plan-v2": Werkstattpraxis(
            material: "Ein Blatt, ein Papierball und vier Figuren für Ballbesitz, zwei Ziele und Deckung",
            auftrag: "Stelle je ein Ziel vor und hinter die Figur mit Ball. Decke zuerst das vordere, dann das hintere Ziel. Spiele beide Züge. Drehe die Figur vor einem Pass nach hinten.",
            beobachtung: "Bei welchem Spielzug muss sich die Figur drehen und warum?",
            alternative: "Beschreibe zuerst die beiden Ziele und dann die Deckung. Sage für beide Aufstellungen, ob eine Drehung dazugehört.",
            beispiel: "Ist das vordere Ziel gedeckt, drehe ich die Figur zum freien Ziel hinter ihr. Ist das hintere gedeckt, kann sie direkt nach vorn spielen.",
            wechsel: "Beide Ziele sind gedeckt. Eine Figur löst sich zur Seite. Was prüfst du, bevor du ihr den Ball zuspielst?",
            bewegung: true)
    ]
}
