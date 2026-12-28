/// Die kleine Zusatzfrage bleibt freiwillig. Sie ist keine weitere
/// gewertete Wahl und ändert den ersten Vergleich im Heft nicht.
public struct Jahresfrage: Equatable, Sendable {
    public let frage: String
    public let hinweis: String
    public let beispiel: String

    fileprivate static let fragen: [String: Self] = [
        "mathematik-1-praxis-v1": .init(
            frage: "In einer Zehnerschachtel liegen 8 Murmeln. 5 kommen dazu. Wie viele bleiben neben der Schachtel?",
            hinweis: "Zähle zuerst die beiden leeren Plätze.",
            beispiel: "2 Murmeln passen hinein. Von den 5 bleiben 3 draussen."),
        "mathematik-1-zug-v1": .init(
            frage: "Im Zehnerfeld kleben 4 Sterne. Wie verteilst du 8 neue Sterne auf die Lücken und den Tisch?",
            hinweis: "Male so viele Punkte, wie noch Platz haben.",
            beispiel: "6 kommen ins Feld, 2 bleiben auf dem Tisch. 6 und 2 sind wieder 8."),
        "mathematik-2-praxis-v1": .init(
            frage: "Du hast drei Schachteln mit je 10 Stiften und 4 lose Stifte. Leere eine Schachtel aus. Wie viele volle Schachteln und lose Stifte hast du jetzt?",
            hinweis: "Lege die Stifte aus der Schachtel zu den 4 losen Stiften.",
            beispiel: "2 volle Schachteln und 14 lose Stifte ergeben dieselben 34 Stifte."),
        "mathematik-3-praxis-v1": .init(
            frage: "18 Fotos kommen zu je 3 in eine Reihe. Was bedeutet die 6 hier?",
            hinweis: "Zeichne für jede volle Reihe einen Strich.",
            beispiel: "6 ist die Zahl der Reihen. Jede Reihe enthält 3 Bilder."),
        "mathematik-4-praxis-v1": .init(
            frage: "Für 805 minus 797 rechnest du zuerst 805 minus 800. Was musst du ausgleichen?",
            hinweis: "Vergleiche den abgezogenen Betrag mit 797.",
            beispiel: "Du hast 3 zu viel abgezogen. Zu 5 kommen wieder 3 dazu. Das ergibt 8."),
        "mathematik-5-praxis-v1": .init(
            frage: "Ein Viertel der Perlen sind 6 Perlen. Wie viele sind es insgesamt?",
            hinweis: "Zeichne vier gleich grosse Gruppen.",
            beispiel: "Jede Gruppe enthält 6 Perlen. Viermal 6 ergibt 24."),
        "mathematik-5-garten-v1": .init(
            frage: "Ein Rahmen ist 6 cm lang und 2 cm breit. Finde ein Quadrat mit gleichem Umfang.",
            hinweis: "Zähle auch die beiden gegenüberliegenden Seiten.",
            beispiel: "Der Rahmen hat 16 cm Umfang. Beim Quadrat sind alle vier Seiten je 4 cm lang."),
        "mathematik-6-praxis-v1": .init(
            frage: "Eine von fünf gleich gewichteten Messungen steigt um 15 Sekunden. Was passiert mit dem Mittelwert?",
            hinweis: "Um wie viel wächst die Summe der fünf Zeiten?",
            beispiel: "Die Summe wächst um 15 Sekunden. 15 geteilt durch 5 ergibt 3 Sekunden mehr im Mittel."),
        "nmg-1-praxis-v1": .init(
            frage: "Du hast ein rotes Blatt, eine rote Blüte und eine weisse Blüte. Was passt zweimal in ein Paar?",
            hinweis: "Sortiere einmal nach Farbe und einmal danach, was es ist.",
            beispiel: "Die rote Blüte passt zum roten Blatt und zur weissen Blüte."),
        "nmg-2-praxis-v1": .init(
            frage: "Ein Foto zeigt einen nassen Schirm auf dem Boden. Weisst du sicher, ob es gerade regnet?",
            hinweis: "Zeigt dir der nasse Schirm, wann er nass geworden ist?",
            beispiel: "Sicher sehe ich den nassen Schirm. Er könnte schon vor einer Stunde nass geworden sein."),
        "nmg-3-praxis-v1": .init(
            frage: "Ein Strich ist drei Kästchen lang, ein anderer vier. Wann ist der zweite sicher länger?",
            hinweis: "Vergleiche zuerst die Grösse der Kästchen.",
            beispiel: "Bei gleich grossen Kästchen ist der zweite länger. Ohne diese Angabe reicht die Anzahl allein nicht."),
        "nmg-4-praxis-v1": .init(
            frage: "Du willst den Einfluss von Wasser auf Bohnen prüfen. Eine Gruppe steht auch noch im Dunkeln. Was änderst du?",
            hinweis: "Welcher Unterschied soll am Ende übrig bleiben?",
            beispiel: "Beide Gruppen bekommen gleich viel Licht, gleiche Erde und die gleiche Temperatur. Nur die Wassermenge unterscheidet sich."),
        "nmg-5-praxis-v1": .init(
            frage: "Auf zwei gleich gezeichneten Karten ist der Markt gleich gross. Kamen an beiden Tagen gleich viele Gäste?",
            hinweis: "Kannst du auf dem Plan Personen zählen?",
            beispiel: "Der Plan zeigt die Fläche. Um die Anzahl Gäste zu vergleichen, brauche ich auch Zählungen an beiden Tagen."),
        "nmg-6-praxis-v1": .init(
            frage: "An zwei Morgen misst du 6 und 10 Grad. Üblich sind 7 Grad. Was lässt sich sagen?",
            hinweis: "Berechne den Mittelwert und benenne den Zeitraum.",
            beispiel: "8 Grad sind im Mittel 1 Grad mehr. Das gilt hier nur für diese zwei Morgen."),
        "informatik-1-praxis-v1": .init(
            frage: "Eine Figur steht rechts in einer Reihe aus vier Feldern. Wie kommt sie mit Einzelschritten ganz nach links?",
            hinweis: "Setze den Finger auf das rechte Feld. Zähle nur jeden Wechsel.",
            beispiel: "Dreimal nach links. Das Feld am Anfang ist kein Schritt."),
        "informatik-2-praxis-v1": .init(
            frage: "«Dieser Block macht dich zum Star. Er enthält 40 Blätter.» Was kannst du nachprüfen?",
            hinweis: "Für welchen Satz hilft Zählen?",
            beispiel: "Die 40 Blätter kann ich zählen. Wie berühmt ich werde, sagt mir das nicht."),
        "informatik-3-praxis-v1": .init(
            frage: "Ein Roboter geht vor, rechts, vor, rechts, vor, rechts. Was wiederholt er?",
            hinweis: "Suche den kürzesten Abschnitt, der immer gleich ist.",
            beispiel: "Er wiederholt dreimal «vor, rechts». Das ergibt sechs einzelne Schritte."),
        "informatik-4-praxis-v1": .init(
            frage: "Vier Felder. Das erste und das dritte sind hell. Hell bedeutet 1, dunkel bedeutet 0. Was steht von links nach rechts?",
            hinweis: "Ordne jedem Feld genau eine Ziffer zu.",
            beispiel: "1, 0, 1, 0. Die hellen Felder liegen an Stelle 1 und 3."),
        "informatik-5-praxis-v1": .init(
            frage: "Im Saal dürfen höchstens 12 Personen sein. Mit welchen zwei Zahlen direkt an der Grenze prüfst du die Regel?",
            hinweis: "Wähle die letzte erlaubte und die erste zu grosse Zahl.",
            beispiel: "12 ist noch erlaubt, 13 ist zu viel. So fällt auf, ob genau 12 irrtümlich abgewiesen wird."),
        "informatik-6-praxis-v1": .init(
            frage: "8 von 10 befragten Personen im Chor mögen Musicals. Gilt das für 80 Prozent der ganzen Schule?",
            hinweis: "Wer wurde gefragt und wer fehlt?",
            beispiel: "80 Prozent der Befragten im Chor sagten Ja. Über die anderen Menschen der Schule weiss ich zu wenig."),
        "bne-1-praxis-v1": .init(
            frage: "Bär, Fuchs und Hase sollen je einmal klatschen. Erst klatscht der Bär, dann nochmals der Bär, dann der Hase. Wer fehlt?",
            hinweis: "Lege für jedes Tier einen Stein. Schiebe ihn beim ersten Klatschen weg.",
            beispiel: "Der Fuchs fehlt. Der Bär war zweimal dran. Eine Möglichkeit ist Bär, Fuchs, Hase."),
        "bne-2-praxis-v1": .init(
            frage: "Eine Gruppe zeichnet 6 Minuten. Danach wird 1 Minute aufgeräumt. Die nächste Gruppe malt 5 Minuten. Wie lange dauert alles?",
            hinweis: "Lege zwischen die beiden Arbeitszeiten einen kleinen Abschnitt.",
            beispiel: "6 plus 1 plus 5 sind 12 Minuten."),
        "bne-3-praxis-v1": .init(
            frage: "Ein Buch geht nach dem Lesen ins Regal der Klasse zurück. Was ist sicher und was bleibt offen?",
            hinweis: "Denke an die nächste Person, die das Buch ausleihen könnte.",
            beispiel: "Es steht wieder zur Verfügung. Ob es wirklich noch jemand liest, bleibt offen."),
        "bne-4-praxis-v1": .init(
            frage: "Die Gruppe hat 30 Franken. Der Raum kostet 24 Franken, die gut lesbaren Karten kosten 7 Franken. Was fehlt?",
            hinweis: "Rechne zuerst aus, was nach dem Bezahlen des Raums bleibt.",
            beispiel: "Es bleiben 6 Franken. Für die Karten fehlt noch 1 Franken."),
        "bne-5-praxis-v1": .init(
            frage: "Sechs Becher kosten je 2 Franken und haben je 3 Modellpunkte. Was schreibst du in die zwei Spalten?",
            hinweis: "Rechne Geld und Modellpunkte getrennt.",
            beispiel: "12 Franken und 18 Modellpunkte. Die Punkte sind hier eine Rechenannahme."),
        "bne-6-praxis-v1": .init(
            frage: "Neun Kinder stimmen für ein Lied und acht für ein Gedicht. Was ist entschieden und welche Frage bleibt?",
            hinweis: "Vergleiche die Stimmenzahl mit der Zustimmung aller.",
            beispiel: "Das Lied hat die Mehrheit der 17 Stimmen. Wie die acht anderen Kinder mitmachen könnten, ist noch offen."),
        "deutsch-1-praxis-v1": .init(
            frage: "Was beginnt wie Sonne, reimt sich aber nicht darauf? Seil oder Tonne?",
            hinweis: "Sprich die Wörter langsam. Höre erst den Anfang und dann das Ende.",
            beispiel: "Seil beginnt wie Sonne. Tonne reimt sich auf Sonne und beginnt anders."),
        "deutsch-2-praxis-v1": .init(
            frage: "Zwei grüne Mützen liegen im Flur. Nur eine hat einen Stern. Wie sagst du klar, welche du suchst?",
            hinweis: "Nenne, was nur an einer Mütze zu sehen ist.",
            beispiel: "Ich suche die grüne Mütze mit dem Stern im Flur."),
        "deutsch-3-praxis-v1": .init(
            frage: "Du gehst bis zum Brunnen, dort rechts zur Brücke. Auf dem Zettel steht nur «Geh zur Brücke». Was fehlt?",
            hinweis: "Wo kann sich jemand für einen anderen Weg entscheiden?",
            beispiel: "Der Brunnen und das Abbiegen fehlen. «Geh zum Brunnen und dort rechts zur Brücke.»"),
        "deutsch-4-praxis-v1": .init(
            frage: "«Lea legt einen Teller auf den Tisch.» Ist damit sicher, dass Lea Hunger hat?",
            hinweis: "Was tut Lea im Satz wirklich?",
            beispiel: "Das Hinlegen steht da. Hunger ist eine Vermutung. Vielleicht deckt sie für jemand anderen."),
        "deutsch-5-praxis-v1": .init(
            frage: "Ein Artikel nennt 9 Filme und 7 Regieteams. Geht daraus hervor, ob ein Team genau zwei Filme gezeigt hat?",
            hinweis: "Was verraten die beiden Zahlen über die einzelnen Teams?",
            beispiel: "Nein. Ein Team könnte 3 Filme und die anderen je 1 gezeigt haben. Ich brauche die Liste der Filme mit ihren Teams."),
        "deutsch-6-praxis-v1": .init(
            frage: "Eine Gruppe schlägt einen Film vor. Eine andere befürchtet, die Zeit reiche nicht. Wie prüfst du den Einwand?",
            hinweis: "Was musst du ausser der Länge des Films kennen?",
            beispiel: "Ich vergleiche die Filmdauer mit der Zeit, die nach Einrichten und Aufräumen bleibt."),
        "englisch-3-praxis-v1": .init(
            frage: "Ein roter Bus wird blau. Wie nennst du denselben Bus jetzt auf Englisch?",
            hinweis: "Das Wort für den Bus bleibt. Ändere nur die Farbe davor.",
            beispiel: "«A blue bus.» Die neue Farbe steht vor dem Gegenstand."),
        "englisch-4-praxis-v1": .init(
            frage: "Du hörst «Forty tickets. Sorry, fourteen tickets.» Wie viele Karten werden gebraucht?",
            hinweis: "Welche Zahl kommt nach der Berichtigung?",
            beispiel: "14 Karten. «Fourteen» ist vierzehn, «forty» ist vierzig."),
        "englisch-5-praxis-v1": .init(
            frage: "«The bridge is closed. The tunnel is open.» Wie erklärst du den Weg auf Englisch?",
            hinweis: "Welche Strecke ist mit «open» beschrieben?",
            beispiel: "«Go through the tunnel.» Der Tunnel ist offen."),
        "englisch-6-praxis-v1": .init(
            frage: "«We meet at five fifty, not five fifteen. Room two.» Nenne Uhrzeit und Raum auf Englisch.",
            hinweis: "Welche Zeit schliesst das Wort «not» aus? Welche Zeit bleibt übrig?",
            beispiel: "«We meet at five fifty in room two.» Es ist zehn vor sechs."),
        "franzoesisch-3-praxis-v1": .init(
            frage: "Du bist Lou und stellst deinen Freund Tom vor. Wie sagst du beides auf Französisch?",
            hinweis: "Beginne mit «Je m’appelle». Wen stellst du danach vor?",
            beispiel: "«Je m’appelle Lou. Voici Tom.» Der erste Satz nennt deinen eigenen Namen."),
        "franzoesisch-4-praxis-v1": .init(
            frage: "Du brauchst fünf Bälle. «Il reste trois ballons rouges et quatre ballons bleus.» Nimm alle roten. Wie bestellst du?",
            hinweis: "Ergänze drei bis fünf. Die fehlende Menge brauchst du in Blau.",
            beispiel: "«Trois ballons rouges et deux ballons bleus, s’il vous plaît.»"),
        "franzoesisch-5-praxis-v1": .init(
            frage: "«Mardi, huit élèves arrivent à onze heures.» Wann kommen wie viele Kinder?",
            hinweis: "Welche Zahl gehört zu «élèves», welche zu «heures»?",
            beispiel: "Dienstag um 11 Uhr kommen acht Kinder."),
        "franzoesisch-6-praxis-v1": .init(
            frage: "«Dimanche, je suis libre à partir de quinze heures.» Schlage auf Französisch einen Treffpunkt um 16 Uhr vor.",
            hinweis: "Ein Vorschlag nennt Tag, Zeit und Ort. Er darf auch als Frage formuliert sein.",
            beispiel: "«Dimanche à seize heures devant la gare, ça te va ?» Der Vorschlag liegt nach 15 Uhr."),
        "musik-1-praxis-v1": .init(
            frage: "Ein Kreis ist kurz, ein Strich lang. Wie notierst du lang, kurz, lang?",
            hinweis: "Zeichne für jeden Ton ein Zeichen.",
            beispiel: "Strich, Kreis, Strich. Der kurze Ton steht in der Mitte."),
        "musik-2-praxis-v1": .init(
            frage: "Vier Schläge sollen gleich laut, aber immer schneller werden. Wie zeichnest du sie mit Punkten?",
            hinweis: "Die Grösse zeigt die Lautstärke. Die Lücke zeigt die Zeit.",
            beispiel: "Vier gleich grosse Punkte. Die Abstände zwischen den Mittelpunkten werden kleiner."),
        "musik-3-praxis-v1": .init(
            frage: "Dein Ruf klingt hoch, tief, tief. Ein Echo klingt hoch, tief, hoch. Wo ändert es sich?",
            hinweis: "Zeige für jeden Ton mit der Hand nach oben oder unten.",
            beispiel: "Beim dritten Ton. Das Echo geht nach oben, im ersten Ruf bleibt die Hand unten."),
        "musik-4-praxis-v1": .init(
            frage: "Drei Schläge dauern gleich lang. Du teilst jeden in zwei gleich lange Töne. Wie viele kurze Töne hörst du?",
            hinweis: "Tippe pro Schlag zweimal.",
            beispiel: "Es sind sechs Töne. Die Folge dauert weiter drei Schläge."),
        "musik-5-praxis-v1": .init(
            frage: "In der Folge A B A C A wird nur B durch C ersetzt. Wo hörst du jetzt den gleichen Zwischenteil?",
            hinweis: "Schreibe die fünf Buchstaben nach der Änderung auf.",
            beispiel: "A C A C A. An zweiter und vierter Stelle steht nun derselbe Teil."),
        "musik-6-praxis-v1": .init(
            frage: "Vier Töne behalten ihre Höhe und Dauer. Sie beginnen weiter im gleichen Abstand, werden aber nach und nach leiser. Was ändert sich?",
            hinweis: "Denke getrennt an Tonhöhe, Zeit und Lautstärke.",
            beispiel: "Nur die Lautstärke ändert sich. Deswegen wird die Folge nicht langsamer."),
        "gestalten-1-praxis-v1": .init(
            frage: "Du malst mit demselben Stift einen Bogen und eine Ecke. Was kann gleich bleiben?",
            hinweis: "Vergleiche die Dicke und den Weg des Strichs.",
            beispiel: "Beide Linien können gleich dick sein. Eine biegt sich, die andere macht einen Knick."),
        "gestalten-2-praxis-v1": .init(
            frage: "Du siehst einen Türgriff. Dann siehst du auch Räder und ein Lenkrad. Was verrät der grössere Ausschnitt?",
            hinweis: "Zu welchen Türen könnte der Griff allein gehören?",
            beispiel: "Jetzt könnte ich eine Fahrzeugtür erkennen. Der Griff allein könnte auch an einer Haustür sein."),
        "gestalten-3-praxis-v1": .init(
            frage: "Eine undurchsichtige Wolke verdeckt einen Teil des Mondrands. Welche Linie unterbrichst du?",
            hinweis: "Welche Form liegt im Bild vorne?",
            beispiel: "Der Mondrand endet an der Wolke und geht dahinter weiter. Der Wolkenrand bleibt sichtbar."),
        "gestalten-4-praxis-v1": .init(
            frage: "Zwei Teile einer Schlange ragen links und rechts hinter einem Stamm hervor. Wie zeigst du, dass sie zusammengehören?",
            hinweis: "Vergleiche das Muster auf beiden Seiten.",
            beispiel: "Dasselbe Fleckenmuster und ein zueinander passender Verlauf lassen die Teile zusammengehörig wirken."),
        "gestalten-5-praxis-v1": .init(
            frage: "Ein heller Stern bleibt klein. Auf hellgrauem Papier fällt er kaum auf. Was kannst du am Hintergrund ändern?",
            hinweis: "Vergleiche den Stern auf einer hellen und einer dunklen Fläche.",
            beispiel: "Auf einem dunkelblauen Feld hebt sich der helle Stern stärker ab."),
        "gestalten-6-praxis-v1": .init(
            frage: "Auf einem Plakat läuft ein Muster durch den Titel. Wie machst du ihn leichter lesbar, ohne ihn zu vergrössern?",
            hinweis: "Schau auf die Fläche unmittelbar hinter den Buchstaben.",
            beispiel: "Ich lasse das Muster rund um den Titel aus und setze dunkle Schrift auf eine helle, ruhige Fläche."),
        "technik-1-praxis-v1": .init(
            frage: "Deine Papierfigur fällt nach vorne um. Wo könnte eine Lasche helfen?",
            hinweis: "Schau, auf welcher Seite ein Stück Boden zum Abstützen fehlt.",
            beispiel: "Eine nach vorne gefaltete Lasche vergrössert dort die Standfläche. Probiere aus, ob das reicht."),
        "technik-2-praxis-v1": .init(
            frage: "Eine Karte soll in einer Tasche bleiben. Wie prüfst du, ob die Klappe hält?",
            hinweis: "Was muss in der Tasche stecken, damit die Probe etwas zeigt?",
            beispiel: "Ich lege die Karte hinein, schliesse die Klappe und drehe die Öffnung nach unten. Bleibt die Karte drin?"),
        "technik-3-praxis-v1": .init(
            frage: "Der Faden läuft unten, oben, oben, unten. Wie läuft der nächste genau entgegengesetzt?",
            hinweis: "Tausche an jeder Stelle oben und unten.",
            beispiel: "Oben, unten, unten, oben. Prüfe jede der vier Stellen."),
        "technik-4-praxis-v1": .init(
            frage: "Drei Zahnräder greifen hintereinander jeweils aussen ineinander. Das erste dreht sich im Uhrzeigersinn. Wie läuft das dritte?",
            hinweis: "Wechsle bei jedem Kontakt die Richtung.",
            beispiel: "Das zweite läuft gegen den Uhrzeigersinn. Das dritte läuft wieder im Uhrzeigersinn."),
        "technik-5-praxis-v1": .init(
            frage: "Ein Bild ist 3 cm breit und 5 cm hoch. Du klebst ein gleiches Bild direkt darunter. Beide linken Ränder sind bündig. Wie breit und hoch ist das Ganze?",
            hinweis: "Wird das Bild bei dieser Anordnung breiter oder höher?",
            beispiel: "Die Breite bleibt bei 3 cm. Die Höhen addieren sich zu 10 cm."),
        "technik-6-praxis-v1": .init(
            frage: "Eine Lasche soll zehnmal halten. Ein Modell wird nur einmal geöffnet. Was fehlt für den Vergleich?",
            hinweis: "Lege für jedes Modell dieselbe Prüfung vor dem Versuch fest.",
            beispiel: "Ich öffne und schliesse jedes Modell zehnmal auf dieselbe Weise. Ich notiere, wann eine Lasche nachgibt."),
        "sport-1-praxis-v1": .init(
            frage: "Auf dem Plan führt der linke Weg zum Tor. Rechts liegt eine Sperre. Welchen Weg zeigst du?",
            hinweis: "Zeichne zwei Wege zum Tor. Markiere die Sperre auf dem rechten Weg.",
            beispiel: "Links komme ich bis zum Tor. Rechts müsste ich vor der Sperre anhalten."),
        "sport-2-praxis-v1": .init(
            frage: "Mia zeigt eine Bewegung, Noa macht sie nach. Beim Stern wechseln sie. Wer zeigt nach zwei Sternen?",
            hinweis: "Tausche die Rollen bei jedem Stern einzeln.",
            beispiel: "Nach dem ersten Stern zeigt Noa. Nach dem zweiten zeigt wieder Mia."),
        "sport-3-praxis-v1": .init(
            frage: "Der Ball darf nur im Kreis übergeben werden. Eine Figur ist noch draussen, ruft aber schon «bereit». Was fehlt?",
            hinweis: "Prüfe das Signal und den Ort getrennt.",
            beispiel: "Beide müssen im Kreis sein. Das Signal allein genügt nicht."),
        "sport-4-praxis-v1": .init(
            frage: "Der Pass zu Rot ist frei. Zwischen dir und Blau steht eine Abwehrfigur. Zu wem führt der freie direkte Weg?",
            hinweis: "Ziehe für jeden möglichen Pass eine gerade Linie.",
            beispiel: "Die Linie zu Rot ist frei. Die Linie zu Blau trifft die Abwehrfigur."),
        "sport-5-praxis-v1": .init(
            frage: "Ein Pass läuft von oben nach unten durch Spalte 3. Eine Figur in Spalte 2 deckt auch das Nachbarfeld rechts. Ist der Pass frei?",
            hinweis: "Markiere auch das Feld rechts neben der Figur.",
            beispiel: "Nein. Rechts neben Spalte 2 liegt Spalte 3. Dieses Feld gehört zur Passlinie."),
        "sport-6-praxis-v1": .init(
            frage: "Drei Figuren sind im Dreieck angeordnet. Nur die Strecke von A zu B ist gesperrt. Wie kommt der Ball in zwei Pässen von A zu B?",
            hinweis: "Welche Figur hat eine freie Linie zu A und zu B?",
            beispiel: "Von A zu C und von C zu B. Beide Strecken sind frei."),
    ]
}

public extension Jahresauftrag {
    var zusatzfrage: Jahresfrage? { Jahresfrage.fragen[bezug] }
}

public extension Jahresmappe.Blatt {
    enum Übungsweg: Equatable, Sendable {
        case vergleichen, mitHilfe, selbstVersuchen, weiterdenken

        public var titel: String {
            switch self {
            case .vergleichen: "Welche Stelle entscheidet?"
            case .mitHilfe: "Noch einmal in kleinen Schritten"
            case .selbstVersuchen: "Zuerst selbst probieren"
            case .weiterdenken: "Erkläre deinen Weg"
            }
        }

        public var hinweis: String {
            switch self {
            case .vergleichen: "Deine Wahl war anders. Lies die Erklärung. Versuche dann die kleine Frage."
            case .mitHilfe: "Du kannst mit einem Hinweis anfangen. Erkläre danach den nächsten Schritt."
            case .selbstVersuchen: "Sage zuerst deine eigene Idee. Öffne dann bei Bedarf den Hinweis."
            case .weiterdenken: "Begründe deine Antwort. Was könntest du an der Frage ändern?"
            }
        }
    }

    /// Eine falsche Wahl verrät nicht die Ursache. Eine Lesefassung ist
    /// bei einer Höraufgabe kein Beleg für Verstehen allein durchs Hören.
    var übungsweg: Übungsweg? {
        guard let passt else { return nil }
        if !passt { return .vergleichen }
        if angabe == .unsicher || angabe == .üben { return .mitHilfe }
        if hilfe > 0 || mitgelesen || weg == .offen || angabe == .offen ||
           (aufgabe.sprache && ton?.start != true) { return .selbstVersuchen }
        return .weiterdenken
    }
}
