import Foundation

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
            frage: "Du verteilst 18 Fotos gleichmässig auf 3 Reihen. Du rechnest 18 geteilt durch 3 gleich 6. Was zählt die 6?",
            hinweis: "Zeichne drei Reihen. Lege reihum in jede Reihe ein Foto, bis alle verteilt sind.",
            beispiel: "Die 6 zählt die Fotos pro Reihe. In jeder der 3 Reihen liegen 6 Fotos."),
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

/// Ein neues Beispiel nach dem Rückblick. Der Wechsel und der Prüfpunkt
/// bleiben ein eigener Versuch im Heft. Dieses Üben erzeugt keine Ereignisse.
public struct Jahresidee: Decodable, Sendable, Equatable {
    public let frage: String
    public let ideen: [String]
    public let richtig: Int
    public let tipp, schritt, grund, weiter, beispiel: String

    public let anstoss, versuch: String
    public var vertiefung: [String] { [anstoss, versuch] }

    public var texte: [String] { [frage] + ideen + [tipp, schritt, grund, weiter, beispiel] }

    fileprivate static let anwendungen: [String: Self] = {
        guard let daten = try? JSONDecoder().decode([String: Self].self, from: Data(ideenblatt.utf8)),
              daten.count == 64, Set(daten.keys) == Set(Jahresauftrag.alle.map(\.bezug)),
              daten.values.allSatisfy({ v in
                  v.ideen.count == 2 && v.ideen.indices.contains(v.richtig)
                      && v.frage.hasSuffix("?") && v.weiter.hasSuffix("?")
                      && Set(v.texte + v.vertiefung).count == 10 && v.texte.allSatisfy { !$0.isEmpty }
                      && v.vertiefung.allSatisfy { (20...180).contains($0.count) }
              }) else { return [:] }
        return daten
    }()

    private static let ideenblatt = #"""
    {
     "mathematik-1-praxis-v1": {
      "anstoss": "Zeichne eine Schnur mit zehn leeren Plätzen. Wo fängst du an?",
      "versuch": "Male für jede Perle einen Punkt. Schiebe zuerst die blauen auf die Schnur. Zähle zum Schluss nur die Punkte neben der Schnur.",
      "frage": "Im Nest liegen 9 braune Eier. 6 weisse kommen dazu. Der Korb fasst 10 Eier. Du nimmst alle braunen und füllst ihn ganz. Wie viele Eier bleiben im Nest?",
      "ideen": [
       "6 Eier bleiben im Nest.",
       "5 Eier bleiben im Nest."
      ],
      "richtig": 1,
      "tipp": "Schau zuerst, wie viel Platz im Korb neben den braunen Eiern bleibt.",
      "schritt": "Zähle von 9 bis 10 weiter. Nimm bei jedem Schritt ein weisses Ei dazu.",
      "grund": "Zu den 9 braunen Eiern kommt 1 weisses in den Korb. Nun sind es 10. Von den 6 weissen bleiben 5 übrig. Bei 6 im Nest wäre der Korb noch nicht voll.",
      "weiter": "Du hast 8 blaue und 3 rote Perlen. Du fädelst 10 auf. Wie viele bleiben lose?",
      "beispiel": "Eine Perle bleibt lose. Zu den 8 blauen brauche ich noch 2 rote. Von den 3 roten bleibt eine."
     },
     "deutsch-1-praxis-v1": {
      "anstoss": "Sag Tasse ganz langsam. Welchen Laut hörst du ganz am Anfang?",
      "versuch": "Sprich von jedem Wort nur den Anfang bis zum ersten A. Lege die Wörter mit dem gleichen Anfang zusammen.",
      "frage": "Im Bilderbuch piepst eine kleine Maus. Welches Wort reimt sich auf «Maus»?",
      "ideen": [
       "Das Wort «Milch».",
       "Das Wort «Haus»."
      ],
      "richtig": 1,
      "tipp": "Sprich jedes Wort langsam nach «Maus».",
      "schritt": "Ziehe die Wörter beim Sprechen in die Länge. Was hörst du nach dem ersten Laut?",
      "grund": "Bei Maus und Haus hörst du am Ende «aus». Das reimt sich. Milch fängt wie Maus mit m an. Am Ende klingt Milch anders.",
      "weiter": "Beim Frühstück steht eine Tasse auf dem Tisch. Was beginnt wie «Tasse», Tasche oder Gasse?",
      "beispiel": "Tasche und Tasse beginnen mit t. Gasse reimt sich auf Tasse, fängt aber mit g an."
     },
     "nmg-1-praxis-v1": {
      "anstoss": "Stell dir vor, alle Knöpfe wären grau. Wonach kannst du sie noch ordnen?",
      "versuch": "Fahre mit dem Finger am Rand entlang. Wo kommst du ohne Ecke wieder zum Start?",
      "frage": "Ein roter und ein blauer Schal sind gleich lang. Ein zweiter roter Schal ist kürzer. Welcher Schal ist so lang wie der lange rote?",
      "ideen": [
       "Der kurze rote Schal.",
       "Der blaue Schal."
      ],
      "richtig": 1,
      "tipp": "Was soll bei den beiden Schals gleich sein?",
      "schritt": "Stell dir vor, die Schals hängen oben auf gleicher Höhe. Schau auf ihre unteren Enden.",
      "grund": "Der blaue und der lange rote Schal reichen gleich weit hinunter. Beim kurzen roten stimmt die Farbe, doch er endet weiter oben.",
      "weiter": "Auf dem Tisch liegen ein runder gelber Knopf, ein runder grüner und ein eckiger gelber. Was passt zur Form des runden gelben Knopfs?",
      "beispiel": "Der grüne Knopf passt. Er ist auch rund. Beim eckigen gelben ist nur die Farbe gleich."
     },
     "informatik-1-praxis-v1": {
      "anstoss": "Zeichne drei Stockwerke übereinander. Markiere den Start und das Ziel.",
      "versuch": "Setze den Finger auf die Drei. Zeichne für jeden Wechsel zum nächsten Stock einen eigenen Pfeil.",
      "frage": "Vier Stufen führen nach oben. Der Kater steht auf Stufe 2. Mit jedem Schritt geht er eine Stufe. Wie kommt er auf Stufe 4?",
      "ideen": [
       "Hinauf, hinunter.",
       "Hinauf, hinauf."
      ],
      "richtig": 1,
      "tipp": "Beginne bei der Stufe des Katers. Sie zählt noch nicht als Schritt.",
      "schritt": "Zeige zwei Finger für Stufe 2. Nimm beim Hochgehen einen Finger dazu. Beim Hinuntergehen klappst du einen ein.",
      "grund": "Zweimal hinauf führt von 2 über 3 zu 4. Geht der Kater nach dem ersten Schritt hinunter, ist er wieder auf Stufe 2.",
      "weiter": "Ein Lift ist im dritten Stock. Jeder Pfeil führt einen Stock weiter. Wie fährt er mit zwei Pfeilen in den ersten Stock?",
      "beispiel": "Zweimal hinunter. Vom dritten Stock geht es zum zweiten und dann zum ersten."
     },
     "musik-1-praxis-v1": {
      "anstoss": "Gib jedem Pieps ein eigenes Kästchen. Welcher Pieps braucht am meisten Zeit?",
      "versuch": "Fahre mit dem Finger über die Kästchen. Male für ein kurzes Tippen einen Punkt und für ein langes Ziehen einen Strich.",
      "frage": "Beim Fest hupt ein Auto lang, kurz, lang. Ein Strich heisst lang, ein Punkt kurz. Wie malst du die drei Töne?",
      "ideen": [
       "Strich, Punkt, Strich.",
       "Punkt, Strich, Punkt."
      ],
      "richtig": 0,
      "tipp": "Höre auf die Dauer der Töne. Wie lange klingt es in der Mitte?",
      "schritt": "Mach die Hupe mit der Stimme nach. Fahre mit dem Finger auf dem Tisch mit, solange ein Ton klingt.",
      "grund": "Die Hupe klingt am Anfang und am Ende lang. Dort stehen Striche. In der Mitte passt ein Punkt. Ein Strich dort würde einen langen Ton zeigen.",
      "weiter": "Ein Wecker piept kurz, kurz, lang. Ein Strich heisst lang, ein Punkt kurz. Welche Zeichen brauchst du der Reihe nach?",
      "beispiel": "Punkt, Punkt, Strich. Die ersten beiden Töne sind kurz. Der letzte dauert länger."
     },
     "gestalten-1-praxis-v1": {
      "anstoss": "Lass die Farbe weg. Fahre mit einem Finger den beiden Schlangen nach.",
      "versuch": "Schau, wohin dein Finger zeigt. Bei welcher Schlange ändert er unterwegs die Richtung?",
      "frage": "Für ein Bild vom Meer malst du zweimal dieselbe blaue Wellenlinie. Eine ist ganz dünn, eine ganz dick. Was hast du verändert?",
      "ideen": [
       "Wie die Linie sich biegt.",
       "Wie breit die Linie ist."
      ],
      "richtig": 1,
      "tipp": "Folge mit dem Finger der Mitte jeder Linie.",
      "schritt": "Stell dir vor, du malst die dünne Linie mit einem breiten Pinsel nach. Was bleibt dabei gleich?",
      "grund": "Der Weg des Pinsels bleibt gleich. Nur die Breite der Spur ändert sich. Für andere Bögen müsstest du den Pinsel anders führen.",
      "weiter": "Du malst zwei gleich dicke grüne Schlangen. Eine liegt gerade, die andere rollt sich ein. Was ist an den Linien anders?",
      "beispiel": "Die Form ist anders. Eine Linie läuft gerade, die andere dreht sich ein. Beide sind gleich dick."
     },
     "technik-1-praxis-v1": {
      "anstoss": "Stell dir vor, du siehst das Papierhaus von der Seite. Was hat die Falte geändert?",
      "versuch": "Zeige mit dem Finger auf jede Stelle, an der Papier und Tisch sich berühren. Welche Stelle kommt beim Falten dazu?",
      "frage": "Ein Papierbaum soll stehen. Du faltest unten einen Fuss nach vorn. Wie findest du heraus, ob ihm der Fuss hilft?",
      "ideen": [
       "Ich stelle ihn mit Fuss auf den Tisch und ohne Fuss auf ein Kissen.",
       "Ich stelle ihn mit und ohne Fuss auf denselben Tisch."
      ],
      "richtig": 1,
      "tipp": "Schau auf den Platz, auf dem der Baum steht.",
      "schritt": "Denk an den Fuss und an den Boden. Wie viele Dinge änderst du bei jedem Plan für den Versuch?",
      "grund": "Auf demselben Tisch ändert sich nur der Fuss. So siehst du, wie er wirkt. Beim Kissen könnte auch der weiche Boden den Baum kippen lassen.",
      "weiter": "Ein Papierhaus kippt. Du faltest unten eine Ecke zur Seite. Wo schaust du nach, ob das Haus nun mehr Halt hat?",
      "beispiel": "Ich schaue unten auf den Tisch. Wenn die Ecke dort aufliegt, kann sie das Haus stützen."
     },
     "sport-1-praxis-v1": {
      "anstoss": "Zeichne den Zaun und lass eine Lücke für das Tor. Wo ist der Spielplatz?",
      "versuch": "Fahre beide Wege mit dem Finger nach. Schaffst du es bis auf den Platz, ohne über den Zaun zu springen?",
      "frage": "Auf dem Plan führt links ein Steg über den Bach zum Zelt. Rechts endet ein Weg am Bach. Du willst trocken zum Zelt. Welchen Weg nimmst du?",
      "ideen": [
       "Rechts bis zum Bach.",
       "Links über den Steg."
      ],
      "richtig": 1,
      "tipp": "Suche auf dem Plan den Ort, an dem du ankommen willst.",
      "schritt": "Gehe in Gedanken beide Wege bis zum Ende. Wo stehst du jeweils?",
      "grund": "Der Steg links führt über den Bach bis zum Zelt. Der Weg rechts bringt dich nur ans Wasser. Von dort fehlt dir ein Stück Weg.",
      "weiter": "Du willst zum Spielplatz. Der kurze Weg endet an einem Zaun. Der lange führt durch ein offenes Tor hinein. Welcher Weg passt?",
      "beispiel": "Ich nehme den langen Weg. Durch das offene Tor komme ich auf den Platz. Am Zaun komme ich nicht weiter."
     },
     "bne-1-praxis-v1": {
      "anstoss": "Lege für jedes Kind ein Plättchen hin. Nenne die drei Namen.",
      "versuch": "Schiebe bei jedem Läuten das passende Plättchen weg. Wessen Plättchen liegt noch da?",
      "frage": "Ada, Kim und Lou wollen schaukeln. Es gibt drei Runden. Pro Runde schaukelt ein Kind. Wie kommt jedes Kind dran?",
      "ideen": [
       "Lou, Ada, Kim.",
       "Lou, Ada, Lou."
      ],
      "richtig": 0,
      "tipp": "Achte darauf, wer schon auf der Schaukel war.",
      "schritt": "Nimm für jedes Kind einen Finger. Zeige beim Vorlesen der Namen auf den Finger, der zu diesem Kind gehört.",
      "grund": "Bei Lou, Ada und Kim schaukelt jedes Kind einmal. Wenn Lou am Ende noch einmal schaukelt, hat Kim keine Runde.",
      "weiter": "Ria, Isa und Mo wollen alle einmal läuten. Zuerst läutet Mo, dann Isa. Wer soll als Nächstes läuten und warum?",
      "beispiel": "Ria ist dran. Mo und Isa durften schon läuten. Ria wartet noch."
     },
     "mathematik-2-praxis-v1": {
      "anstoss": "Kannst du fünf Perlen weggeben, wenn alle Schachteln zu bleiben?",
      "versuch": "Tausche eine volle Schachtel gegen zehn einzelne Perlen. Nimm fünf weg und zähle volle Schachteln und lose Perlen getrennt.",
      "frage": "Du hast 3 Bündel mit je 10 Strohhalmen und 4 lose Halme. Du gibst 9 Halme ab. Wie viele bleiben?",
      "ideen": [
       "25 Halme.",
       "35 Halme."
      ],
      "richtig": 0,
      "tipp": "Reichen die losen Halme für alle 9, die du abgeben willst?",
      "schritt": "Löse in Gedanken ein Bündel auf. Zähle die vollen Bündel und dann die losen Halme vor dem Abgeben.",
      "grund": "Nun hast du 2 Bündel und 14 lose Halme. Gibst du 9 weg, bleiben 5 lose. Mit den Bündeln sind das 25. Bei 35 wäre das geöffnete Bündel doppelt gezählt.",
      "weiter": "Du hast 6 Schachteln mit je 10 Perlen und 3 lose Perlen. Du verschenkst 5. Wie viele behältst du?",
      "beispiel": "Ich öffne eine Schachtel. Von den 13 losen Perlen bleiben 8. Mit den 5 vollen Schachteln sind das 58. Zur Probe zähle ich 5 dazu und komme auf 63."
     },
     "deutsch-2-praxis-v1": {
      "anstoss": "Stell dir beide Beutel nebeneinander vor. Welches Merkmal hat nur einer?",
      "versuch": "Schreibe drei kurze Zeilen. Wie sieht der Beutel aus? Wo wurde er gefunden? Wo bekommt man ihn zurück?",
      "frage": "Im Bus blieben zwei blaue Mützen liegen. Nur eine hat einen Stern. Sie liegt jetzt am Bahnhof. Welcher Zettel beschreibt genau diese Mütze zur Abholung?",
      "ideen": [
       "Blaue Mütze mit Stern im Bus gefunden. Bitte am Bahnhof abholen.",
       "Blaue Mütze im Bus gefunden. Bitte am Bahnhof abholen."
      ],
      "richtig": 0,
      "tipp": "Denk an jemanden, der beide Mützen vor sich hat.",
      "schritt": "Lies jeden Zettel. Male im Kopf alle Mützen, zu denen er passt.",
      "grund": "Am Stern erkennst du die gesuchte Mütze. Blau sind beide. Der Bahnhof sagt dir, wo du sie bekommst, aber noch nicht, welche Mütze gemeint ist.",
      "weiter": "Zwei Beutel sind schwarz. Nur einer ist gestreift. Er lag im Tram und ist jetzt im Fundbüro. Was schreibst du für diesen Beutel?",
      "beispiel": "«Schwarzer Beutel mit Streifen im Tram gefunden. Im Fundbüro abholen.» Die Streifen zeigen, welcher Beutel gemeint ist. Der Ort hilft beim Abholen."
     },
     "nmg-2-praxis-v1": {
      "anstoss": "Was kannst du auf dem Bild mit dem Finger zeigen?",
      "versuch": "Denk an zwei Wege, wie eine Jacke nass werden kann. Welche Aussage stimmt in beiden Fällen?",
      "frage": "Auf dem Foto liegt ein Blumentopf auf der Seite. Erde liegt daneben. Welcher Satz beschreibt nur, was du auf dem Bild sehen kannst?",
      "ideen": [
       "Neben dem Topf liegt Erde.",
       "Eine Katze hat den Topf umgestossen."
      ],
      "richtig": 0,
      "tipp": "Stell dir das Foto vor. Was kannst du darauf zeigen?",
      "schritt": "Prüfe die beiden Sätze. Welcher Satz erzählt auch etwas über die Zeit vor dem Foto?",
      "grund": "Die Erde neben dem Topf kannst du zeigen. Eine Katze könnte den Topf umgestossen haben. Auf dem Foto siehst du aber nicht, wie er umgefallen ist.",
      "weiter": "Ein Bild zeigt eine nasse Jacke. Jemand meint «Das Kind war im Regen.» Was siehst du und was vermutest du nur?",
      "beispiel": "Ich sehe die nasse Jacke. Regen ist eine Vermutung. Auch ein Spritzer aus dem Brunnen könnte die Jacke nass gemacht haben."
     },
     "informatik-2-praxis-v1": {
      "anstoss": "Teile den Spruch in zwei Aussagen. Für welche brauchst du nur den Ball?",
      "versuch": "Dreh den Ball in Gedanken einmal herum. Was kannst du dabei zählen? Was müsstest du erst Mitspielende fragen?",
      "frage": "Am Spielregal steht «12 Teile. Das lustigste Puzzle der Stadt!» Welche Angabe kannst du am Puzzle selbst prüfen?",
      "ideen": [
       "Das Puzzle hat 12 Teile.",
       "Es ist das lustigste Puzzle der Stadt."
      ],
      "richtig": 0,
      "tipp": "Überlege, wie zwei Kinder zu einem Ergebnis kommen könnten.",
      "schritt": "Stell dir vor, du legst jedes Teil einzeln auf den Tisch. Was kannst du dabei herausfinden?",
      "grund": "Du kannst die Teile zählen und prüfen, ob es 12 sind. Wie lustig das Puzzle ist, kann jedes Kind anders finden. Der Spruch soll Lust aufs Spielen machen.",
      "weiter": "Ein Plakat für einen Ball sagt «Er hat 4 Farben und macht jedes Spiel zum Fest!» Was kannst du am Ball prüfen und wie?",
      "beispiel": "Ich kann nachsehen und die Farben zählen. Ob jedes Spiel ein Fest wird, verraten mir die Farben nicht."
     },
     "musik-2-praxis-v1": {
      "anstoss": "Klopfe den Rhythmus mit einem Finger. Was bleibt zwischen den Schlägen gleich?",
      "versuch": "Setze vier kleine Punkte in gleichem Abstand. Mach nur den Punkt grösser, bei dem du lauter klopfst.",
      "frage": "Du klatschst dreimal in gleichem Abstand. Nur der letzte Schlag ist leise. Gross heisst laut, klein heisst leise. Wie zeichnest du die Punkte?",
      "ideen": [
       "Gross, gross, klein. Zwischen den letzten beiden Punktmitten ist mehr Platz.",
       "Gross, gross, klein. Die Punktmitten sind gleich weit auseinander."
      ],
      "richtig": 1,
      "tipp": "Achte auf zwei Dinge. Wie laut klatscht du und wann klatscht du?",
      "schritt": "Zähle gleichmässig bis drei. Klatsche zu jeder Zahl. Wie lange wartest du vor dem letzten Schlag?",
      "grund": "Der kleine Punkt zeigt den leisen Schlag. Die Abstände zwischen den Punktmitten bleiben gleich. Bei mehr Abstand käme der letzte Schlag zu spät.",
      "weiter": "Eine Trommel klingt viermal in gleichem Abstand. Nur der erste Schlag ist laut. Wie zeigst du das mit grossen und kleinen Punkten?",
      "beispiel": "Ein grosser Punkt kommt vor drei kleinen. Die Mitten sind gleich weit auseinander. Nur die Lautstärke ändert sich, der Takt bleibt gleich."
     },
     "gestalten-2-praxis-v1": {
      "anstoss": "Decke auf dem grossen Bild alles ausser dem Stern zu. Was verschwindet?",
      "versuch": "Öffne den Ausschnitt nach unten. Ergänze den Satz «Jetzt sehe ich, wo der Stern …».",
      "frage": "Du siehst nur einen runden Henkel. Dann zeigt das ganze Bild den Henkel an einer Tasse. Was erfährst du erst durch das ganze Bild?",
      "ideen": [
       "Der Henkel gehört zu einer Tasse.",
       "Der Henkel ist rund."
      ],
      "richtig": 0,
      "tipp": "Schau zuerst nur auf das kleine Stück vom Bild.",
      "schritt": "Decke die Tasse in Gedanken ab. Was lässt sich am Henkel allein noch erkennen?",
      "grund": "Die runde Form siehst du schon am Henkel allein. Erst mit dem Rest der Tasse erkennst du, woran der Henkel sitzt.",
      "weiter": "Ein Bild zeigt nur einen goldenen Stern. Dann siehst du den Stern oben auf einem Baum. Was verrät dir das grosse Bild zusätzlich?",
      "beispiel": "Es zeigt mir den Platz des Sterns an der Spitze des Baums. Die Farbe und die Form kenne ich schon vom kleinen Bild."
     },
     "technik-2-praxis-v1": {
      "anstoss": "Wo könnte ein Bild aus der Tüte rutschen?",
      "versuch": "Nimm zuerst einen gleich grossen Papierrest. Bleibe dicht über dem Tisch und beobachte beim Anheben die untere Kante.",
      "frage": "Du faltest eine Tasche für ein Billet. Oben steckt eine Klappe im Schlitz. Wie prüfst du, ob die Klappe das Billet in der Tasche hält?",
      "ideen": [
       "Ich schliesse die leere Tasche und drehe sie um.",
       "Ich lege das Billet ein, stecke die Klappe ein und drehe die Tasche über dem Tisch um."
      ],
      "richtig": 1,
      "tipp": "Was soll bei deinem Versuch in der Tasche bleiben?",
      "schritt": "Stell dir vor, die Klappe zeigt zum Boden. Woran könntest du merken, dass etwas herausrutscht?",
      "grund": "Mit dem Billet in der Tasche siehst du, ob es beim Drehen herausrutscht. Bei der leeren Tasche siehst du nur, ob die Klappe im Schlitz bleibt.",
      "weiter": "Eine Papiertüte hat unten einen Spalt. Du willst ein kleines Bild darin tragen. Wie prüfst du über dem Tisch, ob das Bild in der Tüte bleibt?",
      "beispiel": "Ich lege das Bild hinein und hebe die Tüte über dem Tisch an. So sehe ich, ob das Bild unten durch den Spalt rutscht."
     },
     "sport-2-praxis-v1": {
      "anstoss": "Male für Nilo und Ela je einen Kreis. Lege eine Marke zu dem Kind, das vormacht.",
      "versuch": "Schiebe die Marke beim ersten Pfiff zum anderen Kreis. Mach beim zweiten Pfiff dasselbe. Wo ist die Marke jetzt?",
      "frage": "Liv tanzt vor, Jan tanzt nach. Bei «Tausch» wechseln sie. Bei «Halt» bleiben beide stehen. Erst hörst du «Tausch», dann «Halt». Was passiert?",
      "ideen": [
       "Jan tanzt vor. Dann tanzt Liv wieder vor.",
       "Jan tanzt vor. Dann bleiben beide stehen."
      ],
      "richtig": 1,
      "tipp": "Höre genau hin. Haben die beiden Rufe dieselbe Aufgabe?",
      "schritt": "Spiele Liv mit der einen Hand und Jan mit der anderen. Wer zeigt nach dem ersten Ruf den Tanz? Was hörst du danach?",
      "grund": "Bei «Tausch» tanzt Jan vor. «Halt» stoppt beide. Damit Liv wieder vortanzt, müsste nach dem ersten Tausch noch ein «Tausch» kommen.",
      "weiter": "Nilo macht vor, Ela macht nach. Bei jedem Pfiff wechseln beide die Rollen. Wer macht nach zwei Pfiffen vor?",
      "beispiel": "Nilo macht wieder vor. Beim ersten Pfiff übernimmt Ela. Beim zweiten Pfiff gibt sie die Rolle an Nilo zurück."
     },
     "bne-2-praxis-v1": {
      "anstoss": "Zeichne einen Streifen für die 25 Minuten. Welche drei Teile müssen hineinpassen?",
      "versuch": "Trage erst elf Minuten ein, dann den Wechsel und dann die zweite Übungszeit. Vergleiche das Ende mit Minute 25.",
      "frage": "Zwei Gruppen teilen die Bühne für 20 Minuten. Der Chor singt 8 Minuten. Der Umbau dauert 3 Minuten. Wie lange kann die Tanzgruppe noch proben?",
      "ideen": [
       "12 Minuten.",
       "9 Minuten."
      ],
      "richtig": 1,
      "tipp": "Denk an die Zeit zwischen Singen und Tanzen.",
      "schritt": "Stell dir für jede Minute ein Feld vor. Streiche von den 20 Feldern die für den Chor. Was muss vor der Tanzprobe noch Platz haben?",
      "grund": "Nach dem Chor bleiben 12 Minuten. Davon braucht der Umbau 3. So bleiben 9 zum Tanzen. Bei 12 Minuten Tanz fehlt die Zeit für den Umbau.",
      "weiter": "Ein Raum ist 25 Minuten frei. Zwei Gruppen wollen je 11 Minuten üben. Der Wechsel dauert 4 Minuten. Reicht die Zeit?",
      "beispiel": "Es fehlt eine Minute. Beide Gruppen brauchen zusammen 22 Minuten. Mit dem Wechsel wären es 26 Minuten. Frei sind nur 25."
     },
     "mathematik-3-praxis-v1": {
      "anstoss": "Zeichne zuerst die leeren Teller. Welche Zahl steht schon fest, bevor du verteilst?",
      "versuch": "Lege reihum je einen Punkt auf jeden Teller, bis alle Nüsse verteilt sind. Zeige, was du auf einem einzigen Teller zählst.",
      "frage": "Für den Markt packst du 18 Äpfel in Beutel zu je 3 Äpfeln. Du rechnest 18 geteilt durch 3 gleich 6. Was zählt die 6?",
      "ideen": [
       "Ich brauche 6 Beutel.",
       "In jeden Beutel kommen 6 Äpfel."
      ],
      "richtig": 0,
      "tipp": "Was weisst du über einen vollen Beutel schon vor dem Rechnen?",
      "schritt": "Zähle gedanklich die Äpfel für zwei volle Beutel ab. Wie viele bleiben zum Einpacken?",
      "grund": "Je 3 Äpfel füllen einen Beutel. Das geht bei 18 Äpfeln sechsmal. 6 Äpfel pro Beutel wären doppelt so viele wie abgemacht.",
      "weiter": "Du verteilst 20 Nüsse gleichmässig auf 4 Teller. Was zählt die 5 in deiner Rechnung?",
      "beispiel": "Die 5 zählt die Nüsse pro Teller. Die 4 Teller stehen schon bereit und 4 mal 5 Nüsse sind 20."
     },
     "deutsch-3-praxis-v1": {
      "anstoss": "Zeige auf den Ort, an dem die bisherige Wegbeschreibung endet.",
      "versuch": "Stell dich in Gedanken am Tor mit dem Rücken zum Hof hin. Welche Richtung und welches Ziel fehlen noch?",
      "frage": "Im Park geht es am Teich links zum Kiosk, dort rechts zur Schaukel. Du schreibst «Am Kiosk nach rechts zur Schaukel.» Welcher Satz gehört davor?",
      "ideen": [
       "Biege am Teich links zum Kiosk ab.",
       "Biege am Kiosk links zum Teich ab."
      ],
      "richtig": 0,
      "tipp": "Achte darauf, wo du vor dem letzten Stück ankommen musst.",
      "schritt": "Stell dir vor, du stehst am Teich. Nenne nur den Ort, an dem du als Nächstes abbiegst.",
      "grund": "Am Teich führt der linke Weg zum Kiosk. Dort beginnt das letzte Stück. Vom Kiosk zum Teich würdest du wieder zurücklaufen.",
      "weiter": "Vom Hof geht es gerade zum Tor und dort links zum Bach. Jemand sagt nur, du sollst zum Tor gehen. Wie geht es weiter?",
      "beispiel": "Am Tor biegst du links zum Bach ab. Das Tor ist die Stelle, an der sich die Richtung ändert."
     },
     "englisch-3-praxis-v1": {
      "anstoss": "Zeige von links nach rechts auf die Fahrzeuge. Welche Farbe gehört zu welchem Fahrzeug?",
      "versuch": "Sprich zuerst das Farbewort und dann das Fahrzeug auf Englisch. Verbinde die beiden Wortgruppen, ohne sie zu vertauschen.",
      "frage": "Auf einem Schild steht «a red ball». Du malst den Ball blau und zeichnest daneben einen roten Hut. Wie beschriftest du nur den Ball?",
      "ideen": [
       "«a blue ball»",
       "«a blue hat»"
      ],
      "richtig": 0,
      "tipp": "Schau auf das Ding, das du neu angemalt hast.",
      "schritt": "Sprich «a red ball» und halte beim Farbwort kurz an. Welches Wort folgt danach?",
      "grund": "«Blue» nennt das neue Blau. «Ball» nennt noch dasselbe Ding. Mit «hat» würdest du einen Hut beschreiben und der ist rot.",
      "weiter": "Im Schaufenster ist erst ein grünes Auto, dann ein gelber Bus. Wie nennst du die beiden auf Englisch in dieser Reihenfolge?",
      "beispiel": "«A green car and a yellow bus.» Mit «green» beschreibe ich das Auto, mit «yellow» den Bus. So bleibt die Reihenfolge gleich."
     },
     "franzoesisch-3-praxis-v1": {
      "anstoss": "Zeige erst auf Max, dann auf dich und zum Schluss auf Zoé.",
      "versuch": "Sprich drei kurze Teile auf Französisch. Begrüsse dein Gegenüber, nenne deinen Namen im Spiel und stelle die dritte Person vor.",
      "frage": "Im Puppentheater spielst du Luz. Neben dir steht Tom. Wie grüsst du Kim auf Französisch und stellst erst dich und dann Tom vor?",
      "ideen": [
       "«Salut, Kim ! Je m’appelle Tom. Voici Luz.»",
       "«Salut, Kim ! Je m’appelle Luz. Voici Tom.»"
      ],
      "richtig": 1,
      "tipp": "Überlege, welche Puppe jetzt spricht und welche danebensteht.",
      "schritt": "Zeige bei «je» auf die sprechende Puppe und bei «voici» auf die Puppe neben ihr.",
      "grund": "Mit «je m’appelle» nennt Luz den eigenen Namen. «Voici Tom» stellt Tom vor. Bei «je m’appelle Tom» würde sich die sprechende Puppe Tom nennen.",
      "weiter": "Im Spiel heisst du Lou. Wie grüsst du Max auf Französisch, sagst deinen Rollennamen und stellst ihm Zoé vor?",
      "beispiel": "«Bonjour, Max ! Moi, c’est Lou. Voici Zoé.» Mit «moi» meine ich meine Rolle Lou. Dann stelle ich Zoé vor."
     },
     "nmg-3-praxis-v1": {
      "anstoss": "An welcher Stelle beginnt der Schatten? Was muss bei jeder Messung gleich bleiben?",
      "versuch": "Markiere die Spitze des Schattens auf einer Skizze. Zeichne vom Mast aus einen Pfeil und notiere dazu Uhrzeit und Länge in derselben Einheit.",
      "frage": "Vom selben Ort siehst du den Mastschatten um 9 Uhr fünf Schritte nach links und um 12 Uhr zwei nach rechts. Die Schritte sind gleich gross. Was fällt auf?",
      "ideen": [
       "Der Schatten ist kürzer und zeigt zur anderen Seite.",
       "Der Schatten ist kürzer und zeigt zur gleichen Seite."
      ],
      "richtig": 0,
      "tipp": "Achte auf die Wörter neben den Schrittzahlen.",
      "schritt": "Stell dir den Mast in der Mitte vor. Zeige mit je einer Hand, wo die beiden Spitzen lagen.",
      "grund": "Zwei Schritte sind kürzer als fünf. Links und rechts liegen auf verschiedenen Seiten des Masts. Nur die Länge zu ändern würde die neue Spitze verfehlen.",
      "weiter": "Du vermutest, dass der Schatten mit der Sonne wandert. Wie kannst du um 15 Uhr am Mast Länge und Richtung prüfen?",
      "beispiel": "Ich schaue vom gleichen Ort, zähle gleich grosse Schritte vom Mast bis zur Spitze und notiere die Richtung. So kann ich beides vergleichen."
     },
     "informatik-3-praxis-v1": {
      "anstoss": "Nummeriere die sieben Felder. Der Käfer steht schon vor dem ersten Schritt auf einem Feld.",
      "versuch": "Zeichne pro Durchgang zwei kleine Bögen nach rechts. Zähle die Bögen und lies erst dann die Nummer des letzten Feldes.",
      "frage": "Ein Spielstein zieht je ein Feld vor, links, vor, links, vor, links. Wie beschreibst du alle Züge mit einer Wiederholung?",
      "ideen": [
       "Zuerst dreimal ein Feld vor, dann dreimal ein Feld nach links.",
       "Dreimal nacheinander je ein Feld vor und ein Feld nach links."
      ],
      "richtig": 1,
      "tipp": "Prüfe die Reihenfolge der Züge, auch wenn beide Wege am gleichen Ort enden.",
      "schritt": "Spiele mit zwei Fingern jeweils nur die ersten zwei Züge der beiden Ideen.",
      "grund": "Das Paar aus vor und links kommt dreimal vor. Bei drei Vorwärtsschritten am Stück geht der Stein schon beim zweiten Zug anders als geplant.",
      "weiter": "Ein Käfer beginnt ganz links auf einer Reihe mit sieben Feldern. Er krabbelt zweimal je zwei Felder nach rechts. Wo landet er?",
      "beispiel": "Auf dem fünften Feld von links. Er startet auf Feld eins, erreicht erst Feld drei und dann Feld fünf."
     },
     "musik-3-praxis-v1": {
      "anstoss": "Lege vier Steine auf zwei Höhen. Welche Steine dürfen sich gar nicht bewegen?",
      "versuch": "Vergleiche die ersten drei Plätze mit dem Ruf. Schiebe nur den letzten Stein auf die jeweils andere Höhe.",
      "frage": "Eine Klingel klingt hoch, hoch, tief, tief. Dein Echo soll genau gleich klingen. Was summst du?",
      "ideen": [
       "Hoch, hoch, tief, tief.",
       "Hoch, tief, tief, tief."
      ],
      "richtig": 0,
      "tipp": "Höre darauf, wann die Melodie zum ersten Mal tiefer wird.",
      "schritt": "Tippe für jeden Ton einmal auf den Tisch und zeige mit der anderen Hand die Höhe.",
      "grund": "Die Klingel bleibt für zwei Töne oben. Mit nur einem hohen Ton springt dein Echo schon beim zweiten Ton nach unten und damit zu früh.",
      "weiter": "Ein Ruf klingt tief, hoch, hoch, tief. Du antwortest nur am Ende anders und kennst zwei Höhen. Wie klingt deine Antwort?",
      "beispiel": "Tief, hoch, hoch, hoch. Die ersten drei Töne bleiben gleich. Beim letzten Ton bleibe ich oben, statt wieder hinunterzugehen."
     },
     "gestalten-3-praxis-v1": {
      "anstoss": "Was liegt in deinem Bild vorne? Wo kannst du das Holz noch sehen?",
      "versuch": "Zeichne zuerst den Ball. Führe eine gerade Papierkante hinter dem Ball weiter und zeichne nur die sichtbaren Stücke des Pfostens.",
      "frage": "Ein roter Becher verdeckt ein Stück vom Rand eines blauen Tellers. Du zeichnest nur, was du siehst. Welche Linie lässt du dort aus?",
      "ideen": [
       "Ich lasse ein Stück vom Tellerrand aus.",
       "Ich lasse ein Stück vom Umriss des Bechers aus."
      ],
      "richtig": 0,
      "tipp": "Stell dir vor, du schaust von vorne auf den Becher. Durch ihn siehst du nichts.",
      "schritt": "Fahre in Gedanken am Rand des Tellers entlang, bis du auf den Becher triffst.",
      "grund": "Der Becher steht vorne und verdeckt ein Stück des Tellers. Wenn du den Becherumriss unterbrichst und den Teller weiterzeichnest, wirkt der Teller näher.",
      "weiter": "Ein Ball verdeckt die Mitte eines Zaunpfostens. Wie zeichnest du die langen Kanten des Pfostens?",
      "beispiel": "Ich zeichne die Kanten oberhalb und unterhalb des Balls. Dazwischen verdeckt der Ball das Holz."
     },
     "technik-3-praxis-v1": {
      "anstoss": "Schreibe die Folge des ersten Streifens zweimal nebeneinander.",
      "versuch": "Zeichne darunter sechs leere Felder. Vergleiche immer nur ein Paar senkrecht übereinander. Wo einer oben liegt, muss der andere unten liegen.",
      "frage": "Beim Flechten läuft ein Band oben, oben, unten, oben. Das nächste soll an jeder Kreuzung anders liegen. Was passt?",
      "ideen": [
       "Unten, unten, oben, unten.",
       "Unten, oben, unten, unten."
      ],
      "richtig": 0,
      "tipp": "Vergleiche die Bänder von links nach rechts an derselben Stelle.",
      "schritt": "Halte bei der zweiten Kreuzung an. Sage für jedes Band einzeln, wo es dort liegt.",
      "grund": "Zu jedem Oben gehört beim nächsten Band ein Unten und umgekehrt. Bei der Folge unten, oben, unten, unten liegen beide Bänder an der zweiten Stelle oben.",
      "weiter": "Ein Streifen läuft immer einmal unten und zweimal oben. Wie läuft sein Gegenstück an den ersten sechs Stellen?",
      "beispiel": "Oben, unten, unten, oben, unten, unten. Nach drei Stellen beginnt die Folge neu. An jedem Platz liegt das Gegenstück anders."
     },
     "sport-3-praxis-v1": {
      "anstoss": "Denk an zwei verschiedene Augenblicke. Wann ist das Säckchen noch unterwegs und wann schon bei dir?",
      "versuch": "Zeichne das gelbe Feld zweimal. Zeige im ersten Bild ein Zeichen vor dem Wechsel und im zweiten ein anderes nach dem Empfang.",
      "frage": "Im Staffelspiel dürft ihr den Stab nur auf der Matte wechseln. Lia wartet dort. Wie zeigt ihr, wann Lia bereit ist und wann sie den Stab hat?",
      "ideen": [
       "Lia ruft «Hab ihn!», öffnet die Hand und greift dann auf der Matte den Stab.",
       "Lia öffnet die Hand. Auf der Matte greift sie den Stab und ruft dann «Hab ihn!»"
      ],
      "richtig": 1,
      "tipp": "Achte darauf, was die Person mit dem Stab aus dem Ruf erfahren soll.",
      "schritt": "Spiele die Übergabe langsam mit den Händen. Halte beim Ruf an. Wer hält den Stab jetzt?",
      "grund": "Die offene Hand zeigt, dass Lia bereit ist. Nach dem Greifen bestätigt der Ruf die Übergabe. Ruft Lia schon vorher, fehlt die Nachricht, ob sie den Stab hat.",
      "weiter": "Ein Sandsäckchen darf nur im gelben Feld wechseln. Wie zeigt ihr dort ohne Worte, wann ihr bereit seid und wann der Wechsel gelungen ist?",
      "beispiel": "Im Feld strecke ich beide Hände aus. Sobald ich das Säckchen halte, nicke ich. So kannst du Bereitschaft und Empfang unterscheiden."
     },
     "bne-3-praxis-v1": {
      "anstoss": "Vergleiche das Holzauto mit der aufgeklebten Papiereule. Was kann unterwegs leicht knicken?",
      "versuch": "Zeige den kurzen Weg zum Tisch. Erkläre, was das Papier schützen würde und was du nach dem Auspacken damit machen würdest.",
      "frage": "Ein Tonvogel soll heil ankommen. Du hast eine gepolsterte Leihdose oder dünnes Wegwerfpapier. Was spricht für die Dose und was kostet sie dich an Mühe?",
      "ideen": [
       "Sie dämpft Stösse. Nach dem Zurückbringen wird sie wie das Papier weggeworfen.",
       "Sie dämpft Stösse und kann weitergenutzt werden. Ich muss sie zurückbringen."
      ],
      "richtig": 1,
      "tipp": "Was bedeutet es für den nächsten Transport, dass die Dose geliehen ist?",
      "schritt": "Erzähle für jede Verpackung, was du beim Auspacken mit ihr machst.",
      "grund": "Das Polster fängt Stösse ab. Die Rückgabe braucht einen Weg, erlaubt aber eine weitere Nutzung. Nur beim Wegwerfpapier ist Abfall nach dem Auspacken vorgesehen.",
      "weiter": "Du trägst ein robustes Holzauto zum Tisch nebenan. Würdest du es in frisches Papier wickeln? Warum?",
      "beispiel": "Ich trage es ohne Papier. Für den kurzen Weg braucht es kaum Schutz und so bleibt kein Papierabfall. Dafür muss ich es gut festhalten."
     },
     "mathematik-4-praxis-v1": {
      "anstoss": "Setze 487, 500 und 506 auf einen Zahlenstrahl. Wo endet der erste Sprung?",
      "versuch": "Schreibe über jeden der beiden Bögen seine Länge. Addiere beide Längen und prüfe, ob du damit von 487 genau bei 506 landest.",
      "frage": "Beim Fest verteilt ihr 298 von 642 Lesezeichen. Um den Rest zu finden, rechnest du zuerst 642 minus 300. Wie geht es weiter?",
      "ideen": [
       "Ich ziehe vom Ergebnis noch 2 ab.",
       "Ich zähle zum Ergebnis 2 dazu."
      ],
      "richtig": 1,
      "tipp": "Vergleiche, wie viele Lesezeichen du wirklich und wie viele du in Gedanken verteilt hast.",
      "schritt": "Stell dir zwei Stapel mit 298 und 300 Lesezeichen vor. Welcher ist grösser und um wie viel?",
      "grund": "Mit 300 hast du 2 zu viel weggenommen. Darum legst du 2 zurück. Nochmals 2 wegzunehmen würde den Rest noch kleiner machen.",
      "weiter": "Ein Spielstand steigt von 487 auf 506. Wie findest du den Unterschied mit einem Sprung bis 500 und wie prüfst du ihn?",
      "beispiel": "Bis 500 fehlen 13, dann noch 6. Das sind 19. Zur Probe nehme ich von 506 erst 500 weg und gebe 13 zurück, weil ich nur 487 abziehen wollte."
     },
     "deutsch-4-praxis-v1": {
      "anstoss": "Was verändert der Vorhang am Licht? Welche Rolle könnte die Lampe dabei spielen?",
      "versuch": "Beginne zweimal mit «Vielleicht möchte Leo …». Zeige für jede Idee eine Stelle im Text, die dazu passt.",
      "frage": "Ada legt Gummistiefel vor die Tür und spannt einen Schirm auf. Welcher Satz nennt eine Vermutung zu dieser Szene?",
      "ideen": [
       "Ada rechnet wohl mit Regen.",
       "Ada öffnet einen Schirm."
      ],
      "richtig": 0,
      "tipp": "Was könnte eine Kamera zeigen und was denkst du dir dazu?",
      "schritt": "Zeige mit den Händen, was Ada tut. Überlege dann, ob du dabei ihre Gedanken sehen kannst.",
      "grund": "Die Stiefel und der Schirm passen zu Regen. Ob Ada ihn erwartet, steht aber nicht da. Das Öffnen des Schirms steht als Handlung im Text.",
      "weiter": "Leo zieht den Vorhang zu und stellt ein Papierboot ins Licht einer Lampe. Welche zwei Ideen hast du dazu und was spricht dafür?",
      "beispiel": "Vielleicht will Leo das Boot fotografieren oder seinen Schatten zeigen. Der Vorhang hält Licht ab und die Lampe beleuchtet das Boot. Beides passt."
     },
     "englisch-4-praxis-v1": {
      "anstoss": "Achte auf das Wort, mit dem sich die Person verbessert. Welche Zahl folgt danach?",
      "versuch": "Schreibe die letzte gehörte Zahl als zwei Ziffern auf. Lies erst die ganze Zahl, dann jede Ziffer einzeln auf Englisch vor.",
      "frage": "Am Telefon hörst du «We need thirteen bags. Sorry, thirty bags.» Wie bestätigst du die verbesserte Zahl auf Englisch mit den einzelnen Ziffern?",
      "ideen": [
       "«Thirty bags, three zero?»",
       "«Thirteen bags, one three?»"
      ],
      "richtig": 0,
      "tipp": "Achte auf das Wort, mit dem die Person ihre erste Angabe verbessert.",
      "schritt": "Sprich nur den Teil nach «sorry» langsam nach und stelle dir zwei Kästchen für die Ziffern vor.",
      "grund": "Nach «sorry» hörst du «thirty», also 30. Darum fragst du mit «three zero» nach. «One three» ergibt 13 und gehört zur ersten Angabe «thirteen».",
      "weiter": "Du hörst «Eighty cups. Sorry, eighteen cups.» Wie wiederholst du die korrigierte Zahl auf Englisch mit beiden Ziffern?",
      "beispiel": "«Eighteen cups, one eight?» Nach «sorry» gilt «eighteen». Die 1 steht vorne, die 8 hinten."
     },
     "franzoesisch-4-praxis-v1": {
      "anstoss": "Zeichne für den Strauss acht leere Kreise. Wie viele gelbe Rosen kannst du bekommen?",
      "versuch": "Färbe zuerst alle verfügbaren gelben Rosen ein. Zähle die freien Kreise und formuliere die Bitte mit beiden Mengen und Farben auf Französisch.",
      "frage": "Du brauchst vier Bälle und willst so viele weisse wie möglich. «Il reste un ballon blanc et cinq ballons noirs.» Wie bittest du auf Französisch darum?",
      "ideen": [
       "«Trois ballons blancs et un ballon noir, s’il vous plaît.»",
       "«Un ballon blanc et trois ballons noirs, s’il vous plaît.»"
      ],
      "richtig": 1,
      "tipp": "Beide Bitten nennen vier Bälle. Passt jede Farbe zum Vorrat?",
      "schritt": "Sage die Zahl vor «ballon blanc» im Satz aus dem Laden auf Deutsch. Zähle von dort bis vier.",
      "grund": "«Un ballon blanc» ist ein weisser Ball. Mit drei schwarzen hast du vier. «Trois ballons blancs» verlangt drei weisse, doch nur einer ist noch da.",
      "weiter": "Du brauchst acht Blumen. «Il reste cinq roses jaunes et cinq roses rouges.» Wie bittest du um alle gelben und den Rest in Rot?",
      "beispiel": "«Cinq roses jaunes et trois roses rouges, s’il vous plaît.» Fünf gelbe und drei rote ergeben acht. Von beiden Farben sind genug da."
     },
     "nmg-4-praxis-v1": {
      "anstoss": "Stell dir zwei Töpfe vor. Worin dürfen sie sich für diesen Vergleich unterscheiden?",
      "versuch": "Notiere für beide Töpfe Licht, Erde, Wassermenge und Messzeit. Miss die Pflanzen zu Beginn und am Ende vom gleichen Punkt aus. Vergleiche die Zunahme.",
      "frage": "Ihr prüft, wie Licht das Wachstum von Bohnen beeinflusst. Die Töpfe sind gleich. Eine Gruppe steht heller. Wie giesst und misst du die Pflanzen?",
      "ideen": [
       "Ich giesse beide gleich und messe am Anfang und Ende von der Erde bis zur Spitze.",
       "Ich gebe im Hellen mehr Wasser und messe am Anfang und Ende von der Erde bis zur Spitze."
      ],
      "richtig": 0,
      "tipp": "Überlege, was ausser dem Licht noch das Wachstum beeinflussen könnte.",
      "schritt": "Zähle für jeden Plan auf, was sich zwischen den beiden Gruppen unterscheidet.",
      "grund": "Bei gleicher Wassermenge kannst du den Unterschied im Licht besser prüfen. Mit mehr Wasser im Hellen könnte auch das Wasser erklären, warum die Bohnen anders wachsen.",
      "weiter": "Du möchtest bei Erbsen den Einfluss der Wassermenge prüfen. Was änderst du und wie vergleichst du das Wachstum?",
      "beispiel": "Ich ändere nur die Wassermenge. Ich messe heute und in einer Woche von der Erde bis zur Spitze. Ich vergleiche den Zuwachs, also Endhöhe minus Anfangshöhe."
     },
     "informatik-4-praxis-v1": {
      "anstoss": "Zeichne fünf Lampen und markiere die ganz links und die ganz rechts.",
      "versuch": "Übernimm die drei mittleren Stellen unverändert. Prüfe an jedem Rand einzeln, ob das Licht dort seinen Zustand wechseln soll.",
      "frage": "Ein Leuchtband zeigt von links 0 1 0 0 1 0. Eine 1 bedeutet Licht. Das dritte Feld soll zusätzlich leuchten. Welcher Code passt?",
      "ideen": [
       "0 1 1 0 1 0",
       "0 1 0 1 1 0"
      ],
      "richtig": 0,
      "tipp": "Wo beginnt die Zählung, wenn du von links liest?",
      "schritt": "Tippe beim Lesen für jedes Feld einmal. Halte beim dritten Tippen an.",
      "grund": "Bei 0 1 1 0 1 0 ist die dritte Ziffer neu eine 1. Bei 0 1 0 1 1 0 leuchtet zusätzlich das vierte Feld. Das dritte bleibt dort dunkel.",
      "weiter": "Von links liest du 1 0 0 0 1. Das erste Licht soll ausgehen und das letzte anbleiben. Welche Folge liest du jetzt?",
      "beispiel": "0 0 0 0 1. Nur die erste 1 wechselt zu 0. Die 1 am rechten Rand bleibt stehen."
     },
     "musik-4-praxis-v1": {
      "anstoss": "Zeichne für jeden Schlag ein gleich breites Kästchen. In welches gehört das doppelte Geräusch?",
      "versuch": "Halbiere nur das letzte Kästchen. Tippe gleichmässig weiter und sprich in jede Hälfte eine Silbe. Wann ist der äussere Rand erreicht?",
      "frage": "Für einen Sprechvers klopfst du drei Schläge. Auf Schlag zwei sollen zwei kurze Silben zu hören sein. Wie bleibt der nächste Schlag im Takt?",
      "ideen": [
       "Ich spreche beide Silben gleich lang innerhalb des zweiten Schlags.",
       "Ich gebe jeder der beiden Silben einen ganzen Schlag."
      ],
      "richtig": 0,
      "tipp": "Klopfe gleichmässig weiter, auch wenn dein Mund schneller wird.",
      "schritt": "Klopfe dreimal. Sprich beim ersten und dritten Klopfen laut die Zahl und höre auf die Lücke dazwischen.",
      "grund": "Zwei halbe Schläge füllen zusammen den zweiten Schlag. Mit zwei ganzen Schlägen für die Silben würdest du auch den dritten Schlag brauchen.",
      "weiter": "Beim Abzählvers sollst du auf dem letzten von fünf Schlägen zweimal gleich kurz «pa» sagen. Wann endet der Vers?",
      "beispiel": "Er endet nach fünf Schlägen. Jedes «pa» dauert einen halben Schlag. Zusammen füllen sie nur den letzten Schlag."
     },
     "gestalten-4-praxis-v1": {
      "anstoss": "Was macht diese Maus auch dann erkennbar, wenn du nur ein Stück von ihr siehst?",
      "versuch": "Zeichne die Kiste dreimal am gleichen Ort. Fahre den Weg von rechts nach links nach. Welche Teile verdeckt die Kiste im mittleren Bild?",
      "frage": "Ein Hund mit gepunktetem Halsband läuft von links hinter eine Mauer. Wie zeigst du im letzten Bild ohne Farbe, dass er rechts wieder hervorkommt?",
      "ideen": [
       "Ich zeichne ihn rechts mit einem gestreiften Halsband und ohne die Punkte.",
       "Ich zeichne ihn rechts mit demselben gepunkteten Halsband."
      ],
      "richtig": 1,
      "tipp": "Welches kleine Merkmal kannst du vor und nach der Mauer vergleichen?",
      "schritt": "Stell dir die beiden Bilder ohne die Mauer vor. Beschreibe in jedem das Muster am Hals.",
      "grund": "Die Punkte helfen dir, denselben Hund auf beiden Seiten zu erkennen. Streifen zeigen zwar ein Halsband, verändern aber gerade das bekannte Merkmal.",
      "weiter": "Eine Maus mit geknicktem Schwanz läuft von rechts hinter eine Kiste und links weiter. Was zeigst du in drei Bildern?",
      "beispiel": "Rechts siehst du die Maus mit dem Knick, dann ragt nur ihr Schwanz rechts hervor. Links taucht die Maus mit dem Knick wieder auf. So erkennst du sie."
     },
     "technik-4-praxis-v1": {
      "anstoss": "Zeichne zwei Kreise, die sich berühren. Wo liegt der Treffpunkt auf dem linken Kreis?",
      "versuch": "Male am Treffpunkt einen Pfeil nach unten. Folge dem Rand des linken Rads von dort weiter und vergleiche mit einer Uhr.",
      "frage": "Im Spielzeug greifen zwei Zahnräder nebeneinander ineinander. Am Treffpunkt bewegt sich der Rand des linken Rads nach oben. Was tut dort das rechte Rad?",
      "ideen": [
       "Sein linker Rand geht nach unten. Das Rad dreht gegen den Uhrzeigersinn.",
       "Sein linker Rand geht nach oben. Das Rad dreht im Uhrzeigersinn."
      ],
      "richtig": 1,
      "tipp": "Schau nur auf die zwei Zähne, die sich gerade berühren.",
      "schritt": "Zeichne mit dem Finger einen Kreis wie ein Uhrzeiger. Wohin geht dein Finger ganz links?",
      "grund": "Der Zahn am linken Rad schiebt den anderen nach oben. Links am rechten Rad geht es im Uhrzeigersinn nach oben. Bei der anderen Drehung würden die Zähne gegeneinander drücken.",
      "weiter": "Zwei Zahnräder greifen nebeneinander ineinander. Am Treffpunkt bewegen sich beide Ränder nach unten. Wie dreht sich das linke Rad?",
      "beispiel": "Im Uhrzeigersinn. Der Treffpunkt ist am rechten Rand des linken Rads. Dort bewegt sich die Spitze eines Uhrzeigers nach unten."
     },
     "sport-4-praxis-v1": {
      "anstoss": "Stell dir eine Schnur zwischen dir und Jan vor. Wo könnte ein Gegner noch eingreifen?",
      "versuch": "Markiere alle Personen auf dem Spielfeld. Ziehe die Linie bis zu Jan und suche auch in der Mitte nach einem Hindernis.",
      "frage": "Du planst auf einem Spielfeld. Vom Tor zur Bank steht ein Fänger auf der Linie. Vom Tor zum Baum ist niemand. Welcher direkte Wurf ist frei?",
      "ideen": [
       "Ich werfe gerade zur Bank, weil dort am Ziel niemand steht.",
       "Ich werfe gerade zum Baum."
      ],
      "richtig": 1,
      "tipp": "Schau vom Abwurf bis zum Ziel auf die ganze Strecke.",
      "schritt": "Fahre beide geraden Wege mit dem Finger nach. Halte an, sobald du auf eine Figur triffst.",
      "grund": "Zum Baum steht auf der ganzen Linie niemand. An der Bank selbst ist zwar Platz, doch der Fänger steht bereits auf dem Weg dorthin.",
      "weiter": "Beim Ballspiel ist der Pass zu Mia frei. Nun stellt sich ein Gegner genau zwischen euch. Was prüfst du vor einem Pass zu Jan?",
      "beispiel": "Ich prüfe die ganze gerade Linie zu Jan. Ist sie frei, kann ich direkt zu ihm spielen. Der Weg zu Mia ist jetzt gedeckt."
     },
     "bne-4-praxis-v1": {
      "anstoss": "Was braucht ihr, damit alle dem Hörspiel folgen können? Trenne das von den Extras.",
      "versuch": "Ziehe zuerst Hörspiel und Text vom Budget ab. Vergleiche den Rest mit dem Preis der Deko. Frage offen, welche Hilfe das Kind braucht.",
      "frage": "Ihr habt 40 Franken. Das Spiel kostet 26. Ein Kind braucht fühlbare Zeichen für 12 Franken. Ein Wimpel kostet 6. Wie können alle mitspielen?",
      "ideen": [
       "Spiel und Wimpel. Ich frage das Kind, ob ihm die Farbe des Wimpels gefällt.",
       "Spiel und Zeichen. Ich frage das Kind, ob es die Zeichen gut unterscheiden kann."
      ],
      "richtig": 1,
      "tipp": "Welche Ausgabe hilft dem Kind, beim Rätseln selbst mitzumachen?",
      "schritt": "Rechne zuerst aus, wie viel Geld nach dem Kauf des Spiels für die Gruppe übrig ist.",
      "grund": "Spiel und Zeichen kosten 38 Franken. Mit der Frage prüfst du, ob die Zeichen helfen. Der Wimpel passt ins Budget, hilft beim Ertasten der Zeichen aber nicht.",
      "weiter": "Ihr habt 30 Franken. Ein Hörspiel kostet 21. Ein Kind braucht den Text für 7. Reicht es noch für Deko für 4 und was fragst du das Kind?",
      "beispiel": "Hörspiel und Text kosten 28 Franken. Für die Deko fehlen 2. Ich lasse sie weg und frage das Kind, ob es dem Hörspiel mit dem Text gut folgen kann."
     },
     "mathematik-5-praxis-v1": {
      "anstoss": "Die Hälfte bezieht sich hier jedes Mal auf einen anderen ganzen Chor.",
      "versuch": "Zeichne pro Chor zwei gleich grosse Gruppen. Verdopple die Zahl der hohen Stimmen zur Probe. Kommst du jeweils auf die ganze Gruppe?",
      "frage": "Im roten Beutel sind 12 Murmeln, im blauen 20. In beiden ist ein Viertel gelb. Wo sind mehr gelbe Murmeln?",
      "ideen": [
       "Im blauen Beutel sind zwei gelbe Murmeln mehr.",
       "In beiden Beuteln sind gleich viele Murmeln gelb."
      ],
      "richtig": 0,
      "tipp": "Achte darauf, wovon du jeweils ein Viertel nimmst.",
      "schritt": "Verteile jede Menge für sich auf vier gleich grosse Gruppen. Vergleiche je eine Gruppe.",
      "grund": "Ein Viertel von 12 sind 3, ein Viertel von 20 sind 5. Blau hat zwei mehr. Der Anteil ist gleich, doch die Beutel enthalten verschieden viele Murmeln.",
      "weiter": "Zwei Chöre haben 14 und 22 Stimmen. Je die Hälfte singt hoch. Wie viele hohe Stimmen hörst du in jedem Chor?",
      "beispiel": "Im kleinen Chor sind es 7, im grossen 11. Ich teile die Zahl der Stimmen in jedem Chor durch zwei."
     },
     "deutsch-5-praxis-v1": {
      "anstoss": "Schreibe zu jeder Zahl auf, wer sie nennt, was gezählt wurde und für welchen Tag.",
      "versuch": "Vergleiche zuerst Tag und Gegenstand. Wie kannst du beide Angaben nennen und zeigen, welche Belege du noch prüfen musst?",
      "frage": "Im Blatt steht, der schönste Umzug habe 32 Wagen gehabt. Der Verein nennt 25 Vereine beim Umzug. Was kannst du daraus schliessen?",
      "ideen": [
       "Die beiden Berichte nennen verschiedene Zahlen für die Wagen.",
       "Ob der Umzug der schönste war, ist Ansichtssache. Ein Verein kann mehrere Wagen haben."
      ],
      "richtig": 1,
      "tipp": "Achte darauf, was gezählt wurde und was jemand über den Umzug denkt.",
      "schritt": "Lies jede Zahl mit dem Wort dahinter. Suche dann das Wort, das ein Urteil ausdrückt.",
      "grund": "Der schönste Umzug ist eine Wertung. Gezählt wurden Wagen und Vereine. Ein Verein kann mehrere Wagen haben. Die 25 beziehen sich auf die Vereine und nicht auf die Wagen.",
      "weiter": "Ein Hof meldet 46 verkaufte Kürbisse am Montag, der Kassenbericht für denselben Tag 43. Wie gibst du das weiter?",
      "beispiel": "Ich nenne beide Zahlen mit ihren Quellen und prüfe die Belege. Hier geht es zweimal um verkaufte Kürbisse am selben Tag."
     },
     "englisch-5-praxis-v1": {
      "anstoss": "Welcher Zugang ist noch offen? Zeige den Weg auf einer kleinen Skizze.",
      "versuch": "Beginne auf Englisch mit der Richtung zum Strand. Ergänze anschliessend einen Satz dazu, warum du den anderen Weg nicht empfiehlst.",
      "frage": "«The bridge to the tower is closed. You can still reach the tower through the rose garden.» Wie führst du einen Gast zum Turm?",
      "ideen": [
       "«Go through the rose garden to get to the tower.»",
       "«Cross the bridge to get to the tower.»"
      ],
      "richtig": 0,
      "tipp": "Achte darauf, zu welchem Ort «closed» gehört.",
      "schritt": "Zeichne zwei Wege zum Turm und markiere auf einem die Sperre.",
      "grund": "«Closed» bezieht sich auf die Brücke. «Through the rose garden» nennt den Weg durch den Rosengarten. Die Brücke führt auch zum Turm, ist aber gesperrt.",
      "weiter": "«The tunnel to the beach is closed. The steps are open.» Wie beschreibst du den Weg zum Strand auf Englisch?",
      "beispiel": "«Take the steps to the beach. The tunnel is closed.» Die Treppe bleibt als offener Zugang zum Strand."
     },
     "franzoesisch-5-praxis-v1": {
      "anstoss": "Ordne die Angaben dem Tag, der Anzahl der Kinder und dem Ort zu. Welche Information passt auf eine Uhr?",
      "versuch": "Stell dir ein Feld für Stunden und Minuten vor. Bilde auf Französisch eine Frage, deren Antwort genau in dieses Feld passt.",
      "frage": "Du hörst «Mardi, onze enfants arrivent à seize heures.» Was trägst du für den Besuch ein?",
      "ideen": [
       "Dienstag, 11 Kinder, Ankunft um 16 Uhr.",
       "Dienstag, 16 Kinder, Ankunft um 11 Uhr."
      ],
      "richtig": 0,
      "tipp": "Höre auf das Wort direkt nach jeder Zahl.",
      "schritt": "Sprich erst die Gruppe mit «enfants» und dann die mit «heures» nach.",
      "grund": "«Onze enfants» zählt elf Kinder. «À seize heures» nennt die Ankunftszeit von 16 Uhr. Wer die Zahlen vertauscht, macht aus der Uhrzeit die Gruppengrösse.",
      "weiter": "«Lundi, six enfants jouent dans la cour.» Welche Angabe zur Zeit fehlt noch und wie fragst du danach auf Französisch?",
      "beispiel": "Der Montag ist bekannt. «Six» zählt die Kinder. Nach der Uhrzeit frage ich mit «À quelle heure est-ce qu’ils jouent ?»"
     },
     "nmg-5-praxis-v1": {
      "anstoss": "Was verrät ein Plan über die Stege? Was musst du vor Ort zählen?",
      "versuch": "Zeichne zwei Tabellen für die Zeit vor und nach dem Bau. Wähle vergleichbare Zeiten und bilde jeweils die Summe über alle Übergänge.",
      "frage": "Auf zwei gleich verkleinerten Plänen bleibt die Post am gleichen Ort. Daneben ist 2004 eine Wiese und 2024 ein Spielplatz. Was belegen die Pläne?",
      "ideen": [
       "Die Post liegt auf beiden Plänen am selben Ort. Es gibt jetzt mehr Kinder im Ort.",
       "Die Post liegt auf beiden Plänen am selben Ort. Die Fläche daneben wird anders genutzt."
      ],
      "richtig": 1,
      "tipp": "Welche Dinge kannst du auf dem Plan sehen und welche müsstest du zählen?",
      "schritt": "Lege die Post als festen Punkt fest. Vergleiche die Zeichen direkt daneben.",
      "grund": "Das Zeichen bei der Post wechselt von der Wiese zum Spielplatz. Auch bei gleicher Kinderzahl kann ein Spielplatz entstehen. Für die Kinderzahl bräuchtest du eine Statistik.",
      "weiter": "Am Fluss ist auf einem neuen Plan ein zweiter Steg zu sehen. Wie prüfst du, ob dort jetzt mehr Leute zu Fuss den Fluss queren?",
      "beispiel": "Ich vergleiche Zählungen an allen Stegen vor und nach dem Bau zu ähnlichen Zeiten. Ein neuer Steg allein zeigt keine Zahl."
     },
     "informatik-5-praxis-v1": {
      "anstoss": "Zeichne auf einer Zahlenreihe die erlaubten Bildzahlen ein. Wo endet die Reihe?",
      "versuch": "Teste eine Zahl knapp unter der Grenze, die Grenze selbst und eine darüber. Vergleiche für jede Zahl die Vorgabe mit dem Verhalten des Programms.",
      "frage": "Eine Anzeige soll ab 8 Uhr leuchten. Eine Regel prüft später als 8 Uhr, die andere ab 8 Uhr. Welche Testzeit trennt die beiden Regeln?",
      "ideen": [
       "Ich teste genau 8 Uhr.",
       "Ich teste 8 Uhr und eine Minute."
      ],
      "richtig": 0,
      "tipp": "Eine kleine Zeitänderung kann wichtig sein. Wo genau liegt die Grenze?",
      "schritt": "Zeichne einen Zeitstrahl. Teste beide Regeln vor der Grenze, auf der Grenze und danach.",
      "grund": "Um 8 Uhr gilt ab 8 Uhr schon. Für die andere Regel muss es später sein. Eine Minute danach schalten beide Regeln das Licht ein.",
      "weiter": "Ein Fotoalbum darf höchstens 15 Bilder enthalten. Ein Programm nimmt nur weniger als 15 an. Wie zeigst du den Fehler?",
      "beispiel": "Ich lade genau 15 Bilder. Die Vorgabe lässt diese Zahl zu, das Programm würde sie ablehnen."
     },
     "musik-5-praxis-v1": {
      "anstoss": "Welches Geräusch hörst du nach der Änderung zweimal statt einmal? Welches Zeichen hatte es vorher?",
      "versuch": "Schreibe die vier Geräusche untereinander. Ändere nur die letzte Zeile und suche weiter oben das Zeichen für denselben Klang.",
      "frage": "Im Hörspiel folgen Glocke, Trommel, Flöte, Glocke, Trommel, Glocke. Gleiche Klänge erhalten dasselbe Zeichen. Welcher Plan passt?",
      "ideen": [
       "A B C A B A",
       "A B C A C A"
      ],
      "richtig": 0,
      "tipp": "Höre in Gedanken auf den Klang direkt vor der letzten Glocke.",
      "schritt": "Schreibe die Klänge untereinander. Zeige auf alle Stellen mit demselben Instrument.",
      "grund": "Die Trommel kommt an zweiter und fünfter Stelle vor. Beide brauchen B. Mit C an fünfter Stelle wäre dort nochmals die Flöte zu hören.",
      "weiter": "Ein Ruf besteht aus Pfeifen, Klatschen, Pfeifen, Stampfen. Wie ändert sich A B A C, wenn du am Ende klatschst, statt zu stampfen?",
      "beispiel": "Es wird A B A B. Du klatschst jetzt an zweiter und vierter Stelle. Beide Male schreibst du B. Das Pfeifen kommt wie vorher zweimal vor."
     },
     "gestalten-5-praxis-v1": {
      "anstoss": "Behalte die kleine Silhouette des Vogels. Schau auf die Fläche direkt um seinen Rand.",
      "versuch": "Zeichne den Vogel gleich gross auf zwei unterschiedlich helle Flächen. Auf welcher kannst du die Umrisse aus der Ferne besser erkennen?",
      "frage": "Auf dem Nachtbild soll eine helle Laterne zuerst auffallen. Ihre Grösse und ihr Platz bleiben gleich. Welche Idee hilft eher?",
      "ideen": [
       "Ich male den Himmel direkt um die Laterne fast so hell wie ihr Licht.",
       "Ich male direkt um die Laterne einen dunklen Himmel."
      ],
      "richtig": 1,
      "tipp": "Betrachte den Rand der Laterne und die Farbe gleich daneben.",
      "schritt": "Stell dir ein weisses Stück Papier auf einem hellen und auf einem dunklen Tisch vor.",
      "grund": "Vor dem dunklen Himmel hebt sich das helle Licht klar ab. Ist der Himmel fast ebenso hell, ist der Rand der Laterne schwerer zu sehen.",
      "weiter": "Auf einem Bild soll ein schwarzer Vogel weit hinten auffallen. Wie kannst du das ohne Vergrössern erreichen?",
      "beispiel": "Ich lasse hinter dem Vogel eine helle Wolke. Dadurch hebt sich seine dunkle Form trotz der kleinen Grösse ab."
     },
     "technik-5-praxis-v1": {
      "anstoss": "Markiere auf beiden Etiketten mit einem Pfeil, wo oben ist.",
      "versuch": "Vergleiche die Breite zweier Etiketten nebeneinander mit der Bogenbreite. Prüfe dann die Höhe beider Etiketten übereinander. Die Pfeile bleiben nach oben gerichtet.",
      "frage": "Eine Karte ist 17 cm breit und 8 cm hoch. Zwei Bilder mit je einem Baum sind je 8 cm breit und 7 cm hoch. Wie passen sie ohne Drehen darauf?",
      "ideen": [
       "Nebeneinander brauche ich 16 cm Breite und 7 cm Höhe.",
       "Untereinander brauche ich 8 cm Breite und 7 cm Höhe."
      ],
      "richtig": 0,
      "tipp": "Stell dir vor, die beiden Bäume wachsen nach oben und verdecken einander nicht.",
      "schritt": "Fahre bei beiden Anordnungen am äusseren Rand entlang. Wo stossen zwei gleich lange Kanten aneinander?",
      "grund": "Nebeneinander addierst du die Breiten. 16 cm passen auf 17 cm. Untereinander müsstest du beide Höhen zählen. Das wären 14 cm, mehr als die Karte hoch ist.",
      "weiter": "Zwei Etiketten sind je 5 cm breit und 8 cm hoch. Der Bogen ist 8 cm breit und 16 cm hoch. Wie bleibt die Schrift aufrecht?",
      "beispiel": "Ich setze sie untereinander. Die Höhe ist zweimal 8 cm, die Breite bleibt 5 cm. Sie passen ohne Drehung auf den Bogen."
     },
     "sport-5-praxis-v1": {
      "anstoss": "Markiere deine Spalte und die beiden gedeckten Nachbarfelder als einen Streifen.",
      "versuch": "Verschiebe den ganzen Streifen jeweils eine Spalte nach links. Prüfe nach jedem Schritt, ob die Fünf noch unter dem Streifen liegt.",
      "frage": "Der Pass geht durch die ganze Reihe 3. Du stehst in der Mitte dieser Reihe und deckst nur dein Feld. Welcher Schritt gibt den Pass frei?",
      "ideen": [
       "Ich gehe ein Feld nach unten.",
       "Ich gehe ein Feld nach rechts."
      ],
      "richtig": 0,
      "tipp": "Verfolge die ganze Reihe vom Ball bis zum Ziel.",
      "schritt": "Zeichne die Passlinie und markiere für beide Schritte den neuen Platz, jeweils vom Start aus.",
      "grund": "Nach unten wechselst du die Reihe und verlässt die Linie. Nach rechts bleibst du in Reihe 3 und deckst dort ein anderes Feld des Passwegs.",
      "weiter": "Von 6 Spalten deckst du die Spalten 4 bis 6. Pro Schritt gehst du ein Feld nach links. Wie viele Schritte brauchst du mindestens, bis Spalte 5 frei ist?",
      "beispiel": "Zwei Schritte. In Spalte 4 deckst du rechts noch Spalte 5. In Spalte 3 deckst du nur die Spalten 2 bis 4. Damit ist der Weg zum ersten Mal frei."
     },
     "bne-5-praxis-v1": {
      "anstoss": "Bei jeder Tasche gibt es zwei Angaben mit verschiedenen Einheiten. Welche entscheidet über das Budget?",
      "versuch": "Lege je eine Zeile für X und Y an. Rechne Franken und Liter jeweils für vier Taschen aus. Vergleiche erst die Kosten mit dem Budget, dann die Wassermengen.",
      "frage": "Für sechs Becher sind 40 Franken da. A kostet je 7 Franken und braucht im Modell 2 Liter Wasser, B je 6 Franken und 4 Liter. Was passt?",
      "ideen": [
       "B passt ins Budget. A braucht im Modell weniger Wasser.",
       "A passt ins Budget, weil jeder Becher nur 2 Liter braucht."
      ],
      "richtig": 0,
      "tipp": "Achte bei jeder Zahl auf die Einheit.",
      "schritt": "Rechne für jede Sorte zuerst die Franken für sechs Stück aus. Vergleiche dann die Liter.",
      "grund": "B kostet 36 Franken, A kostet 42. Nur B bleibt im Budget. A braucht im Modell 12 statt 24 Liter. Die Liter senken aber den Preis nicht.",
      "weiter": "Für vier Taschen sind 32 Franken da. X kostet je 8 Franken und braucht im Modell 3 Liter Wasser, Y je 6 Franken und 5 Liter. Was spart Wasser?",
      "beispiel": "Beide passen ins Budget. X kostet 32 Franken und braucht 12 Liter im Modell. Y kostet 24 Franken und braucht 20 Liter."
     },
     "mathematik-6-praxis-v1": {
      "anstoss": "Wie viele Lieder sind es nach der Änderung? Welche Zeit kommt insgesamt dazu?",
      "versuch": "Verteile die zusätzlichen Minuten gleichmässig auf alle Lieder. Prüfe mit der Summe aller Zeiten vor und nach der Änderung.",
      "frage": "Fünf Busse warten 1, 2, 3, 4 und 5 Minuten. Der letzte wartet neu 20 Minuten. Was ändert sich am Durchschnitt und an der mittleren Zeit?",
      "ideen": [
       "Der Durchschnitt steigt um 3 Minuten. In der Mitte bleiben 3 Minuten.",
       "Der Durchschnitt und die Zeit in der Mitte steigen beide um 3 Minuten."
      ],
      "richtig": 0,
      "tipp": "Unterscheide das Verteilen der Wartezeit vom Ordnen der fünf Zeiten.",
      "schritt": "Schreibe die neue Reihe der Grösse nach auf. Verteile die zusätzlichen Minuten gleichmässig auf die fünf Busse.",
      "grund": "15 Minuten mehr, auf fünf Busse verteilt, erhöhen den Durchschnitt um 3. Die dritte Zeit bleibt 3 Minuten. Der letzte Bus steht weiterhin am Ende der Reihe.",
      "weiter": "Vier Lieder dauern 2, 4, 6 und 8 Minuten. Das längste wird um 4 Minuten verlängert. Was geschieht mit dem Durchschnitt?",
      "beispiel": "Er steigt um eine Minute. Die vier zusätzlichen Minuten verteilen sich beim Rechnen auf vier Lieder."
     },
     "deutsch-6-praxis-v1": {
      "anstoss": "Zeichne ein, wo Kinder durch die Tür gehen und wo sie an der Kiste stehen bleiben.",
      "versuch": "Verschiebe die Kiste auf deinem Plan. Woran würdest du in der Pause erkennen, ob sich die beiden Wege jetzt weniger kreuzen?",
      "frage": "Töpfe sollen das Fensterbrett begrünen. Ein Kind befürchtet, dass sich das Fenster dann nicht mehr öffnen lässt. Wie prüft ihr den Einwand?",
      "ideen": [
       "Wir nehmen hellere Töpfe und prüfen, wie viel Licht ins Zimmer fällt.",
       "Wir halten vor einem Fensterflügel Platz frei und testen, ob er sich ganz öffnen lässt."
      ],
      "richtig": 1,
      "tipp": "Was genau befürchtet das Kind?",
      "schritt": "Nenne die Bewegung, für die es Platz braucht. Überlege, was bei der Probe zu sehen sein muss.",
      "grund": "Der freie Flügel lässt sich mit den Töpfen am Platz ausprobieren. Ein Test der Helligkeit zeigt nicht, ob beim Öffnen ein Topf im Weg steht.",
      "weiter": "Eine Tauschkiste soll vor die Tür. Ein Kind befürchtet dort Gedränge. Wie änderst und prüfst du den Vorschlag?",
      "beispiel": "Ich stelle die Kiste in eine freie Ecke. So bleibt der Eingang frei. In der Pause beobachten wir, ob alle gut vorbeikommen."
     },
     "englisch-6-praxis-v1": {
      "anstoss": "Markiere Abfahrtszeit und Ankunft an der Haltestelle getrennt. Welche Zahl nennt nur den Ort?",
      "versuch": "Zähle die Minuten von der Abfahrt bis zu eurer Ankunft. Formuliere auf Englisch, was zu diesem Zeitpunkt bereits geschehen ist.",
      "frage": "«The train leaves at nine forty, not nine fourteen, from platform eight.» Ihr seid um 9.25 Uhr am Bahnhof. Welche Meldung passt zum Fahrplan?",
      "ideen": [
       "«Platform eight. We have fifteen minutes before the train leaves.»",
       "«Platform eight. The train left eleven minutes ago.»"
      ],
      "richtig": 0,
      "tipp": "Höre auf «not» und den Unterschied zwischen «forty» und «fourteen».",
      "schritt": "Notiere die beiden Zeiten als Ziffern. Streiche die Zeit, die in der Ansage verneint wird.",
      "grund": "«Nine forty» ist 9.40 Uhr. Von 9.25 Uhr bis dahin sind es 15 Minuten. Die schon vergangene Zeit 9.14 Uhr wird mit «not» ausgeschlossen.",
      "weiter": "«The bus leaves at ten twelve from stop three.» Ihr seid um 10.17 Uhr dort. Was sagst du auf Englisch bei pünktlicher Abfahrt?",
      "beispiel": "«We are at stop three. The bus left five minutes ago.» Zwischen 10.12 Uhr und 10.17 Uhr liegen fünf Minuten."
     },
     "franzoesisch-6-praxis-v1": {
      "anstoss": "Unterstreiche den Tag und den Treffpunkt. Kreise nur die Angabe ein, die du ändern möchtest.",
      "versuch": "Tausche in deiner französischen Frage nur die Uhrzeit aus. Bitte am Ende um Bestätigung und prüfe, ob der Ort gleich geblieben ist.",
      "frage": "«Mercredi à treize heures, devant la gare ou au musée ?» Du bist ab 14 Uhr frei. Welche Antwort schlägt ein passendes Treffen vor?",
      "ideen": [
       "«Mercredi à treize heures au musée, ça te va ?»",
       "«Mercredi à quatorze heures au musée, ça te va ?»"
      ],
      "richtig": 1,
      "tipp": "Prüfe neben dem Ort auch, wann du frühestens kommen kannst.",
      "schritt": "Sprich die zwei französischen Uhrzeiten und ordne sie den Zahlen auf einer Uhr zu.",
      "grund": "«Quatorze heures» bedeutet 14 Uhr. «Treize heures» wäre eine Stunde zu früh. Beide nennen das Museum und fragen mit «ça te va ?» nach.",
      "weiter": "«Dimanche à neuf heures au marché ?» Du kommst erst um elf. Wie fragst du auf Französisch nach der neuen Zeit am selben Ort?",
      "beispiel": "«Dimanche à onze heures au marché, ça te va ?» So bleiben Tag und Markt gleich. Elf Uhr passt und ich bitte um Bestätigung."
     },
     "nmg-6-praxis-v1": {
      "anstoss": "Markiere die beiden Messwerte und den langjährigen Wert auf einer Zahlengeraden.",
      "versuch": "Finde die Mitte zwischen den beiden Abendwerten. Gehe von dort zum langjährigen Wert. Wie gross ist der Abstand und in welche Richtung gehst du?",
      "frage": "Im Juni sind es an drei Mittagen 18, 21 und 24 Grad. Der langjährige Wert zur selben Zeit liegt bei 19 Grad. Was lässt sich sagen?",
      "ideen": [
       "Diese drei Mittage liegen im Mittel 2 Grad über dem Vergleichswert.",
       "Seit Jahren wird jeder Juni im Mittel 2 Grad wärmer."
      ],
      "richtig": 0,
      "tipp": "Wie lang ist der Zeitraum, aus dem die drei Messungen stammen?",
      "schritt": "Addiere die drei Temperaturen, teile die Summe durch drei und vergleiche mit 19 Grad.",
      "grund": "Das Mittel ist 21 Grad, also 2 Grad mehr als 19. Das gilt für drei Mittage. Für eine Entwicklung über Jahre fehlen vergleichbare Reihen aus mehreren Jahren.",
      "weiter": "An zwei Novemberabenden misst man 4 und 6 Grad. Der langjährige Abendwert liegt bei 7 Grad. Wie weit weicht das Mittel ab?",
      "beispiel": "Das Mittel beträgt 5 Grad und liegt 2 Grad tiefer. Über den ganzen November sagen zwei Abende wenig aus."
     },
     "informatik-6-praxis-v1": {
      "anstoss": "Welche Kinder kämen bei einer Umfrage nur im Gartenverein gar nicht zu Wort?",
      "versuch": "Stelle dir einen Plan mit allen Klassen vor. Wie kannst du in jeder Klasse unabhängig vom Interesse am Garten auswählen und auch ablehnende Antworten zulassen?",
      "frage": "Vor der Kletterhalle wünschen sich 18 von 20 Befragten eine zweite Wand. Welche Meldung passt zu den Daten?",
      "ideen": [
       "Neun von zehn Menschen in der Stadt wünschen sich eine zweite Wand.",
       "18 von 20 Befragten vor der Halle wünschen sich eine zweite Wand."
      ],
      "richtig": 1,
      "tipp": "Wo hatten Menschen die Gelegenheit, an der Umfrage teilzunehmen?",
      "schritt": "Zeichne einen Kreis für die Befragten. Überlege, wer aus der Stadt darin fehlen könnte.",
      "grund": "18 von 20 ist derselbe Anteil wie neun von zehn. Er gilt hier für die Befragten. An der Halle triffst du eher Menschen mit Interesse am Klettern als anderswo.",
      "weiter": "Wie könntest du in einer Schule den Wunsch nach einer Schulgärtnerei prüfen, ohne nur die Gartenfreunde zu fragen?",
      "beispiel": "Ich lose Kinder aus jeder Klasse aus und frage nach gewünschten Angeboten. So kommen auch andere Interessen vor."
     },
     "musik-6-praxis-v1": {
      "anstoss": "Zeichne drei Punkte in gleichem Abstand. Wie kannst du mit ihrer Höhe zeigen, was du singst?",
      "versuch": "Zeichne eine zweite Reihe darunter. Vergleiche den Abstand, die Silbe und die Lage jedes Punkts getrennt mit der ersten Reihe.",
      "frage": "Du singst dieselbe Tonfolge zum gleichen Trommelschlag, erst auf ma, dann auf mi. Pro Schlag kommt ein Ton. Was hörst du anders?",
      "ideen": [
       "Die Klangfarbe der Stimme verändert sich durch den anderen Vokal.",
       "Das Tempo wird schneller, weil der zweite Vokal heller klingt."
      ],
      "richtig": 0,
      "tipp": "Klopfe beim Zuhören den Puls mit.",
      "schritt": "Achte zuerst auf die Abstände der Schläge und dann auf den Klang des Vokals.",
      "grund": "Der andere Vokal verändert den Klang der Stimme. Die Töne kommen noch im selben Abstand. Ein heller Klang allein bedeutet kein höheres Tempo.",
      "weiter": "Du singst drei gleiche Töne auf la zu drei Schlägen. Dann singst du nur den letzten höher. Was ändert sich bei gleichem Puls?",
      "beispiel": "Die Höhe des letzten Tons ändert sich. Die Silbe und die Abstände der Schläge bleiben gleich."
     },
     "gestalten-6-praxis-v1": {
      "anstoss": "Stell dir die Einladung ohne Rot vor. Welches Zeichen könnte auch ohne Farbe auffallen?",
      "versuch": "Probiere eine Form oder ein gut lesbares Wort beim Treffpunkt aus. Prüfe in der kleinen grauen Fassung, ob der Ort eindeutig zu finden ist.",
      "frage": "Ein kleines Abzeichen zeigt einen Fuchs und den Namen des Klubs. Die dünnen Buchstaben im Fell sind kaum zu lesen. Was hilft beim Verkleinern?",
      "ideen": [
       "Ich setze den Namen in einen freien Streifen und prüfe die kleine Fassung.",
       "Ich zeichne mehr einzelne Haare hinter die Schrift und prüfe die kleine Fassung."
      ],
      "richtig": 0,
      "tipp": "Achte auf die Stellen, an denen Linien durch die Buchstaben laufen.",
      "schritt": "Halte das Bild weiter weg. Suche eine Stelle, an der du die Buchstaben ohne störende Striche setzen kannst.",
      "grund": "Im freien Streifen bleiben die Buchstaben vom Fell getrennt. Mehr Haare bringen zusätzliche Linien hinter die Schrift. Beim Verkleinern können sie wie Teile der Buchstaben wirken.",
      "weiter": "Auf einer kleinen Einladung ist der Treffpunkt nur rot markiert. Wie sorgst du dafür, dass man ihn auch auf einer grauen Kopie findet?",
      "beispiel": "Ich rahme den Treffpunkt mit einer dunklen Linie ein und prüfe die Kopie. Die Form des Rahmens bleibt auch ohne Farbe sichtbar."
     },
     "technik-6-praxis-v1": {
      "anstoss": "Welche Nähte schaffen die geforderte Zahl von Zügen? Prüfe auch den Fall genau an der Grenze.",
      "versuch": "Markiere alle Nähte, die mindestens 50 Züge halten. Vergleiche nur bei diesen die Fadenlängen und berechne den Unterschied.",
      "frage": "Ein Griff soll 40 Züge halten. Eine Naht mit 15 cm Faden hält 35, eine mit 22 cm hält 45, eine mit 30 cm hält 60. Was spart Faden und reicht?",
      "ideen": [
       "Ich nehme die Naht mit 15 cm Faden.",
       "Ich nehme die Naht mit 22 cm Faden."
      ],
      "richtig": 1,
      "tipp": "Prüfe zuerst die Haltbarkeit, danach den Fadenverbrauch.",
      "schritt": "Streiche gedanklich alle Nähte, die bei weniger als 40 Zügen aufgeben.",
      "grund": "Mit 15 cm hält der Griff nur 35 Züge. Mit 22 cm und 30 cm schafft er die verlangten 40 Züge. Die Naht mit 22 cm braucht von diesen beiden weniger Faden.",
      "weiter": "Ein Gurt soll 50 Züge halten. Eine Naht hält 50 Züge mit 28 cm Faden, eine andere 55 mit 32 cm. Welche wählst du zum Sparen?",
      "beispiel": "Die Naht mit 28 cm erfüllt das Ziel mit genau 50 Zügen. Sie braucht 4 cm weniger Faden als die andere."
     },
     "sport-6-praxis-v1": {
      "anstoss": "Zeichne vier Punkte im Kreis. Markiere das Kind mit dem Ball schon vor dem ersten Pass.",
      "versuch": "Zeichne drei Pfeile, jeweils zu einem Nachbarn. Markiere jedes Kind beim ersten Ballkontakt. Führt ein Pfeil zu einem schon markierten Punkt?",
      "frage": "Rot, Blau, Gelb und Grün stehen im Kreis. Nur der Pass zwischen Blau und Grün ist gesperrt. Welcher Plan ab Rot erreicht alle mit drei Pässen?",
      "ideen": [
       "Rot zu Gelb, Gelb zu Grün, Grün zu Blau.",
       "Rot zu Blau, Blau zu Gelb, Gelb zu Grün."
      ],
      "richtig": 1,
      "tipp": "Die Sperre gilt für beide Richtungen.",
      "schritt": "Fahre je einen Pass mit dem Finger nach. Nenne jeweils beide Farben an den Enden.",
      "grund": "Über Blau und Gelb sind alle drei Pässe frei. Beim Weg über Gelb und Grün wäre der letzte Pass von Grün zu Blau gesperrt, auch in dieser Richtung.",
      "weiter": "Vier Kinder stehen im Kreis. Nur die beiden Nachbarn sind anspielbar. Wie kommen mit drei Pässen alle vier an den Ball?",
      "beispiel": "Ich spiele reihum in dieselbe Richtung. Mit jedem Pass kommt der Ball zu einem neuen Kind, bis ihn alle einmal hatten."
     },
     "bne-6-praxis-v1": {
      "anstoss": "Zeichne für jeden Abend ein Feld. Wie viel Zeit braucht jede Gruppe am Stück?",
      "versuch": "Trage die Vorstellungen ein. Wer wartet länger? Formuliere eine Frage, mit der beide Gruppen die Reihenfolge beurteilen können.",
      "frage": "Ihr plant 12 Minuten Pausenmusik. 17 Kinder wünschen sich Tanzlieder. 5 Kinder wünschen sich ruhige Stücke. Wie plant und prüft ihr beides?",
      "ideen": [
       "Wir spielen 12 Minuten Tanzlieder und befragen danach nur die grössere Gruppe.",
       "Wir spielen 8 Minuten Tanzlieder und 4 Minuten ruhige Stücke. Wir fragen beide Gruppen."
      ],
      "richtig": 1,
      "tipp": "Prüfe für jede Gruppe, ob sie ihre Musik hört und hinterher ihre Meinung sagen kann.",
      "schritt": "Zeichne einen Streifen mit zwölf Feldern. Markiere die Minuten für jeden Wunsch.",
      "grund": "Acht und vier Minuten ergeben die ganze Pause. Beide Gruppen hören ihre Musik und können etwas dazu sagen. Bei zwölf Minuten Tanzmusik fehlt die ruhige Musik samt Rückmeldung dazu.",
      "weiter": "Zwei Gruppen teilen sich eine Bühne für zwei Abende. Beide brauchen eine ganze Vorstellung. Wie teilst du die Zeit und prüfst den Plan?",
      "beispiel": "Jede Gruppe bekommt einen Abend. Eine muss warten. Ich frage danach beide Gruppen, ob die Reihenfolge für sie gepasst hat."
     },
     "mathematik-1-zug-v1": {
      "anstoss": "Male zehn Sitze in einer Reihe. Markiere die bereits belegten.",
      "versuch": "Zeichne für die einsteigenden Kinder vier Punkte. Verbinde jeden Punkt mit höchstens einem freien Sitz. Welcher Punkt hat keinen Platz?",
      "frage": "Auf ein Blech passen 10 Guetzli. Schon 8 liegen darauf. Du hast noch 5. Wie machst du das Blech voll?",
      "ideen": [
       "Ich lege 3 dazu. 2 bleiben übrig.",
       "Ich lege 2 dazu. 3 bleiben übrig."
      ],
      "richtig": 1,
      "tipp": "Schau auf die leeren Plätze.",
      "schritt": "Male zehn Kreise in eine Reihe. Male acht aus und tippe die freien Kreise an.",
      "grund": "Bei 8 Guetzli sind noch 2 Plätze frei. Von den 5 bleiben 3 übrig. Mit 3 neuen Guetzli wären es schon 11 auf dem Blech.",
      "weiter": "Im Bus sind 7 von 10 Sitzen voll. 4 Kinder steigen ein. Wie viele finden keinen Sitz?",
      "beispiel": "Ein Kind bleibt ohne Sitz. Drei Kinder können sitzen, denn 7 und 3 sind 10."
     },
     "mathematik-5-garten-v1": {
      "anstoss": "Zeichne beide Rechtecke. Welche Strecken würdest du ablaufen, wenn du einmal am Rand entlanggehst?",
      "versuch": "Schreibe an jede der vier Seiten die Länge. Addiere pro Teppich die vier Zahlen. Welche Einheit passt zum Rand und welche zur Fläche?",
      "frage": "Ein Beet ist 7 m lang und 3 m breit. Ein zweites ist 6 m lang und 4 m breit. Was gilt für den Zaun rundherum und die Fläche?",
      "ideen": [
       "Beide brauchen 20 m Zaun. Darum sind auch beide Flächen gleich gross.",
       "Beide brauchen 20 m Zaun. Das zweite Beet hat 3 Quadratmeter mehr Fläche."
      ],
      "richtig": 1,
      "tipp": "Stell dir den Zaun als Linie und den Boden als viele kleine Quadrate vor.",
      "schritt": "Addiere für jedes Beet alle vier Seiten. Rechne danach getrennt Länge mal Breite.",
      "grund": "7 plus 3 und 6 plus 4 ergeben je 10 m. Für den ganzen Rand verdoppelst du diese Länge. Die Flächen sind 21 und 24 Quadratmeter. Ein gleich langer Zaun legt die Fläche nicht fest.",
      "weiter": "Zwei Teppiche messen 5 m mal 4 m und 10 m mal 2 m. Wie unterscheiden sich ihre Ränder bei gleicher Fläche?",
      "beispiel": "Beide bedecken 20 Quadratmeter. Der Rand misst beim ersten 18 m, beim zweiten 24 m. Der zweite Rand ist also 6 m länger."
     }
    }
    """#
}

public extension Jahresauftrag {
    var ideenvergleich: Jahresidee? { Jahresidee.anwendungen[bezug] }
}

/// Die einzige hier beurteilte Handlung ist die bestätigte Auswahl.
/// Die Empfehlung nennt den Anlass und trifft keine Annahme zur Fehlerursache.
public struct Jahresvergleich: Sendable, Equatable {
    public enum Weg: Equatable, Sendable {
        case unterschied, mitTipp, eigenerVersuch, begründen
        public var einleitung: String {
            switch self {
            case .unterschied:
                "Bei der Kontrollfrage passte deine Wahl noch nicht. Nutze den Tipp und vergleiche die beiden neuen Ideen."
            case .mitTipp:
                "Du hast angegeben, dass du noch unsicher bist oder nochmals üben möchtest. Hier bekommst du gleich einen Tipp."
            case .eigenerVersuch:
                "Probier es mit einer eigenen Idee. Du kannst jederzeit eine Hilfe öffnen."
            case .begründen:
                "Überlege zuerst selbst. Welche Idee passt hier? Wie kannst du das zeigen?"
            }
        }
    }
    public enum Phase: Equatable, Sendable { case wählen, erklären, selber, aufgedeckt }
    public enum Aktion: Sendable {
        case wählen(Int), hilfe, bestätigen, vorzeigen, wechseln, vertiefen(Int), aufdecken
    }

    public let id: Jahresmappe.Kennung
    public let weg: Weg
    public let karte: Jahresidee
    public private(set) var phase: Phase = .wählen
    public private(set) var wahl: Int?
    public private(set) var hilfe: Int
    private var stufe = 0

    public var denkhilfen: [String] {
        guard phase == .selber || phase == .aufgedeckt else { return [] }
        return Array(karte.vertiefung.prefix(stufe))
    }

    public var nächsterImpuls: Int? {
        guard phase == .selber, stufe < karte.vertiefung.count else { return nil }
        return stufe + 1
    }

    public init?(_ blatt: Jahresmappe.Blatt) {
        guard blatt.phase == .fertig, let passt = blatt.passt,
              let rückblick = blatt.rückblick, let karte = blatt.aufgabe.ideenvergleich else { return nil }
        self.id = blatt.id
        self.karte = karte
        if !passt {
            weg = .unterschied
        } else if rückblick == .unsicher || rückblick == .üben || blatt.übungsweg == .mitHilfe {
            weg = .mitTipp
        } else if rückblick == .passt && blatt.übungsweg == .weiterdenken && blatt.wechselhilfe == 0 {
            weg = .begründen
        } else {
            weg = .eigenerVersuch
        }
        hilfe = (weg == .unterschied || weg == .mitTipp) ? 1 : 0
    }

    public var passt: Bool? {
        guard phase != .wählen, let wahl else { return nil }
        return wahl == karte.richtig
    }

    public var rückmeldung: String? {
        guard phase != .wählen else { return nil }
        guard let passt else { return "Beide Ideen zum Vergleichen. Du hast keine Wahl bestätigt." }
        let hilfetext = hilfe == 0 ? "" : (hilfe == 1 ? " Der Tipp war sichtbar." : " Tipp und Teilschritt waren sichtbar.")
        return (passt ? "Deine Wahl passt hier." : "Deine Wahl passt hier noch nicht.") + hilfetext
    }

    @discardableResult
    public mutating func anwenden(_ aktion: Aktion) -> Bool {
        switch (phase, aktion) {
        case (.wählen, .wählen(let i)):
            guard karte.ideen.indices.contains(i), wahl != i else { return false }
            wahl = i
        case (.wählen, .hilfe):
            guard hilfe < 2 else { return false }
            hilfe += 1
        case (.wählen, .bestätigen):
            guard wahl != nil else { return false }
            phase = .erklären
        case (.wählen, .vorzeigen):
            guard hilfe == 2 else { return false }
            wahl = nil
            phase = .erklären
        case (.erklären, .wechseln):
            // Wer nur verglichen oder die andere Idee gewählt hat, erhält
            // einen Anfang. Das Beispiel bleibt in jedem Fall verdeckt.
            stufe = passt == true ? 0 : 1
            phase = .selber
        case (.selber, .vertiefen(let nummer)):
            guard nummer == nächsterImpuls else { return false }
            stufe = nummer
        case (.selber, .aufdecken):
            phase = .aufgedeckt
        default: return false
        }
        return true
    }
}

/// Freiwillige Hilfen zum zweiten Auftrag. Der Vergleich lässt Raum
/// für weitere Wege. Die App sieht keine Ausführung des Kindes.
public struct Jahreshilfe: Equatable, Sendable {
    public let tipp, schritt, vergleich: String

    static let karten: [String: Self] = {
        var alle = [String: Self]()
        for zeile in zeilen {
            let f = zeile.split(separator: "|", omittingEmptySubsequences: false).map(String.init)
            guard f.count == 4, Set(f).count == 4, !f.contains(""), alle[f[0]] == nil else { return [:] }
            alle[f[0]] = Self(tipp: f[1], schritt: f[2], vergleich: f[3])
        }
        guard Set(alle.keys) == Set(Jahresauftrag.alle.map(\.bezug)) else { return [:] }
        return alle
    }()

    private static let zeilen = [
        "mathematik-1-praxis-v1|Lege die hellen und die dunklen Steine auf zwei Häufchen. Zeichne ein Feld mit zehn Plätzen.|Lege erst alle hellen Steine ins Feld. Fülle die Lücken mit dunklen. Probiere dann einen anderen Anfang.|Auch ein gemischter Rest geht. Ich lege 4 helle und 6 dunkle ins Feld. Draussen bleiben ein heller und ein dunkler Stein. Zusammen sind es wieder 12.",
        "mathematik-1-zug-v1|Zeige in der oberen Reihe auf jeden freien Platz. Lass die untere Reihe noch leer.|Schiebe von den 9 Punkten für jede Lücke einen nach oben. Zähle die Punkte, die du noch in der Hand hast.|Ich zähle alle 16 Punkte zusammen. Ich decke die volle Zehnerreihe ab. Die übrigen 6 sehe ich jetzt unten. Das passt auch zu 10 plus 6.",
        "mathematik-2-praxis-v1|Male die Zehner als volle Tüten und die Einer als lose Knöpfe. Reichen die losen für das Spiel?|Öffne eine Tüte. Die anderen bleiben zu. Zähle die losen Knöpfe und nimm davon 7 weg.|Du kannst auch rückwärts zählen. Von 43 gehe ich zuerst 3 zurück bis 40, dann noch 4. Bei 36 angekommen, prüfe ich mit 36 plus 7.",
        "mathematik-3-praxis-v1|Was steht schon fest, die Zahl der Reihen oder die Zahl der Punkte in einer Reihe?|Zeichne zuerst acht gleich lange Reihen. Gib jeder der Reihe nach einen Punkt. Für den zweiten Plan zählst du immer acht Punkte ab.|Drehe das Blatt um eine Vierteldrehung. Aus 8 Reihen mit je 4 werden 4 Reihen mit je 8 Punkten. Der gleiche Punkt gehört nun zu einer anderen Reihe.",
        "mathematik-4-praxis-v1|Welche glatte Hunderterzahl liegt nah bei 695? Zeige die beiden Abstände auf dem Zahlenstrahl.|Rechne zuerst 701 minus 700. Hast du zu viel oder zu wenig abgezogen? Vergleiche 700 mit 695.|Auch über 690 geht es. 701 minus 690 ergibt 11. Ich habe erst 690 abgezogen. Noch 5 weg ergibt 6. Bei 700 musste ich dagegen 5 dazuzählen.",
        "mathematik-5-praxis-v1|Teile deine Plättchen in zehn gleich grosse Gruppen. Wie viele solcher Gruppen bilden ein Fünftel?|Bei 30 Plättchen liegen in jeder der zehn Gruppen 3. Kreise vier Gruppen ein. Verbinde immer zwei kleine Gruppen zu einer grösseren.|Auf einem Streifen mit zehn Feldern färbe ich vier. Fasse ich immer zwei Felder zusammen, sind es zwei von fünf Paaren. Bei 40 Plättchen enthält jedes Feld ein Plättchen mehr als bei 30.",
        "mathematik-5-garten-v1|Für den Rand kannst du mit dem Finger einmal aussen herumfahren. Wie misst du den Platz innen?|Zeichne beide Formen auf Zentimeterpapier. Zähle die Kästchen im Inneren. Schreibe dann an alle vier Seiten ihre Länge.|Ich halbiere das Quadrat in zwei Streifen von 2 cm mal 4 cm. Hintereinander ergeben sie 2 cm mal 8 cm. Kein Stück fehlt. Der Rand ist jetzt länger.",
        "mathematik-6-praxis-v1|Gleicher Mittelwert bei vier Runden heisst gleiche Summe. Bestimme diese zuerst.|Trage viermal 6 ein. Verkürze eine Runde auf 1 Minute. Verteile die fehlenden Minuten auf die drei übrigen Runden.|Auch 1, 5, 8 und 10 gehen. Ich addiere 1 und 5 sowie 8 und 10. Zusammen gibt das 24 Minuten. Geteilt durch 4 sind es 6 Minuten.",
        "nmg-1-praxis-v1|Zeige auf den Käfer. Such zuerst ein Tier mit der gleichen Farbe. Schau erst danach auf die Flügel.|Lege den Käfer neben die Amsel. Was passt bei den beiden? Prüfe danach beim Falter nur die Flügel.|Auch Käfer und Amsel haben beide Flügel. Das gleiche Paar kann zweimal passen. Sag jedes Mal, ob du auf Braun oder auf Flügel schaust.",
        "nmg-2-praxis-v1|Erzähle zuerst nur, was du auf dem letzten Bild siehst. Welche Veränderung zeigen die drei Bilder zusammen?|Beginne mit «Im Schälchen sehe ich …». Sage erst danach «Ich vermute …». Wo ist der Schnee vom ersten Bild geblieben?|Auf den Bildern sehe ich den Schnee verschwinden. Ob jemand Wasser dazugegossen hat, zeigen sie nicht. Dafür müsste ich das Schälchen die ganze Zeit beobachten.",
        "nmg-3-praxis-v1|Kannst du die Länge messen, wenn du das Ende des Schattens nicht findest?|Zeichne im Heft eine Spalte für die Uhrzeit und eine für deine Beobachtung. Beschreibe, warum dir eine Zahl fehlt.|Ein leeres Messfeld mit der Notiz «Spitze nicht sichtbar» ist klarer als eine Null. Beim nächsten Versuch vergleiche ich denselben Ort zur selben Uhrzeit.",
        "nmg-4-praxis-v1|Welche einzige Sache willst du diesmal verändern? Prüfe deinen Plan für beide Schalen Zeile für Zeile.|Trage die beiden Unterlagen ein. Vergleiche dann für beide Schalen Saat, Licht, Wasser und Messzeit. Was soll übereinstimmen?|Ich zeichne eine Tabelle mit zwei Spalten. Nur in der Zeile «Unterlage» dürfen sich die Vorgaben unterscheiden. Wie feucht die beiden Unterlagen werden, halte ich zusätzlich fest.",
        "nmg-5-praxis-v1|Fahren am Wochenanfang und am Sonntag dieselben Menschen zur gleichen Zeit mit dem Zug?|Schreibe für beide Jahre je eine Zeile für Sonntag und eine für Montag. Trage nur vorhandene Zahlen ein. Wo bleiben Lücken?|Ich würde die Sonntage beider Jahre vormittags vergleichen und die Montage getrennt. Ohne die fehlenden Zählungen bleibt der Unterschied zwischen den Jahren offen.",
        "nmg-6-praxis-v1|Hole die vier Temperaturen aus dem ersten Auftrag. Was ändert sich beim Teilen, wenn ein Messwert dazukommt?|Füge zur alten Summe den fünften Wert hinzu. Teile durch die neue Anzahl. Vergleiche das Ergebnis mit 5 Grad.|Die ersten vier Morgen hatten im Mittel 2 Grad. Der fünfte liegt 5 Grad darüber. Auf fünf Morgen verteilt hebt er das Mittel um 1 Grad. Das reicht für keine Aussage über viele Jahre.",
        "informatik-1-praxis-v1|Zeige mit einem Finger den Start und mit dem anderen den Käse. Liegen sie in derselben Reihe?|Fahre mit dem Finger in Richtung Käse. Male pro Feldwechsel genau einen Pfeil. Zähle das Startfeld nicht mit.|Ich zähle die Lücken zwischen vier Feldern. Es sind drei. Jeder Pfeil überquert nur eine Lücke. Ein Umweg über eine andere Reihe braucht weitere Pfeile.",
        "informatik-2-praxis-v1|Was kannst du an der offenen Schachtel nachzählen? Was soll andere zum Kaufen bringen?|Zeichne die Kreiden nebeneinander. Schreibe eine Zeile zur Zahl. Erfinde dann einen Satz, der Lust aufs Malen macht.|«8 Kreiden für deine schönsten Bilder!» Die Zahl kann ich prüfen. Ob mir mit diesen Kreiden mein schönstes Bild gelingt, muss ich selbst entscheiden.",
        "informatik-3-praxis-v1|Markiere den neuen Start mit einer kleinen Null. Jeder einzelne Pfeil zählt als ein Schritt.|Nach den ersten vier Pfeilen bist du zwei Spalten weiter rechts. Spiele den zweiten Durchgang Pfeil für Pfeil. Wo fehlt das nächste Feld?|Ich notiere die Spalten nach jedem der ersten sieben Schritte. Es sind 2, 3, 3, 4, 4, 5 und 5. Der nächste Pfeil bräuchte eine sechste Spalte.",
        "informatik-4-praxis-v1|Lege einen Stift als Spiegelachse rechts neben die Fahne. Welche Seite der Reihe liegt dem Stift am nächsten?|Lies jede Dreierreihe von rechts nach links. Lass die Reihen selbst von oben nach unten an ihrem Platz.|Ich spiegle mein Ergebnis ein zweites Mal. Steht der Mast wieder links und sind beide oberen Reihen gefüllt, habe ich die Seiten richtig getauscht.",
        "informatik-5-praxis-v1|Wie viele der 24 Plätze sind bei jedem Versuch noch leer? Achte auf die beiden Grenzen der Meldung.|Beginne mit 20 besetzten Plätzen. Ziehe 20 von 24 ab. Vergleiche den Rest mit den erlaubten Zahlen 1, 2 und 3.|Rückwärts geht es auch. Bei 1, 2 oder 3 freien Plätzen sind 23, 22 oder 21 belegt. Darum zählt auch 22, obwohl diese Zahl in der Testliste fehlt.",
        "informatik-6-praxis-v1|Zeichne drei Kreise für alle Eingeladenen, alle Antworten und alle Ja-Stimmen. Welcher Kreis gehört in welchen?|Schreibe «Von den … Kindern, die geantwortet haben, sind … dafür.» Trenne diese Zahl von der Zahl der Einladungen.|Sicher sind 15 Zusagen von 50 Eingeladenen. Das sind 30 Prozent aller Eingeladenen. Die 75 Prozent beziehen sich auf die 20 Antworten. Wer schwieg, könnte auch dafür sein.",
        "bne-1-praxis-v1|Male neben jedes Tier drei Zeichen. Eins für den Vorhang, eins für die Bühne, eins fürs Zuschauen.|Streiche bei jedem Tier die ersten zwei Rollen durch. Bleibt bei jedem genau eine übrig? Ist jede freie Rolle nur einmal da?|Bei mir schaut der Fuchs zuerst zu, spielt dann und hebt zuletzt den Vorhang. Ich prüfe bei jedem Tier, ob es alle drei Rollen bekommt.",
        "bne-2-praxis-v1|Zeichne eine Linie für die 30 Minuten. Markiere zuerst die Zeit, die das Plakat mindestens braucht.|Rechne vom Ende zurück. Halte 18 Minuten fürs Plakat und davor 2 zum Aufräumen frei. Wie viel bleibt am Anfang?|Auch 9 Minuten für die Bahn, 2 zum Aufräumen und 19 fürs Plakat passen. Ob die kürzere Bauzeit reicht, muss die Bahngruppe sagen.",
        "bne-3-praxis-v1|Zeige den kurzen Weg zwischen den Tischen. Was könnte unterwegs die Karte knicken?|Stell dir vor, du trägst die Karte mit beiden Händen. Was berührt die Karte dabei? Vergleiche das mit dem Weg im Rucksack.|Ich könnte eine feste Mappe ausleihen, wenn viel auf dem Tisch liegt. Ich gebe sie gleich wieder zurück. Ist der Weg frei, genügen mir beide Hände.",
        "bne-4-praxis-v1|Welche zwei Ausgaben sichern den Raum und die Lesbarkeit? Rechne sie zuerst zusammen.|Merke dir, wie viel von 56 Franken nach den Karten und dem Raum bleibt. Vergleiche den Rest mit dem neuen Bannerpreis.|Ich frage, ob das Banner einen Franken günstiger sein darf. Erst wenn das klappt, reichen 56 Franken für alles. Sonst bleiben die grossen Karten und wir lassen das Banner weg.",
        "bne-5-praxis-v1|Der Rabatt gilt für die ganze Bestellung. Welche Zeile deiner Tabelle ändert sich dadurch?|Rechne 16 mal 5 Franken. Ziehe die 12 Franken genau einmal ab. Stelle beide Preise und beide Punktzahlen nebeneinander.|Auch B ist eine mögliche Wahl. Damit bleiben 6 statt 2 Franken für andere Dinge. Ich muss dann erklären, weshalb ich die 32 zusätzlichen Punkte im Modell in Kauf nehme.",
        "bne-6-praxis-v1|Male zwei Doppelseiten. Wo passen beide Seiten des Comics zusammen hinein?|Reserviere zuerst für den Comic zwei Plätze in derselben Ausgabe. Trage die Rätsel in die andere ein. Wer wartet länger?|Wir können mit den Rätseln anfangen. Dann müssen die Comicfans auf die zweite Ausgabe warten. Ich würde ihnen schon in der ersten sagen, wann ihr Comic kommt.",
        "deutsch-1-praxis-v1|Sprich «Boot» langsam. Höre einmal auf den Anfang und einmal auf den Klang ab dem langen o.|Beim Reim darf der Anfang anders klingen. Beim gleichen Anfang suchst du ein Wort, bei dem deine Lippen genauso starten.|«Brot» reimt sich auf «Boot». Auch «Ball» passt zum Boot, diesmal wegen des ersten Lauts. Das lange o im Reim kann verschieden geschrieben sein.",
        "deutsch-2-praxis-v1|Zeichne die beiden Schirme. Kreise nur das Merkmal ein, das einer allein hat.|Schreibe drei kleine Zeilen. Was wurde gefunden? Wo lag es? Wohin geht das Kind zum Abholen?|«Beim Brunnen lag ein grüner Schirm. Hat deiner einen gelben Knauf? Dann hol ihn an der Garderobe ab.» Die Frage hilft, die zwei grünen Schirme zu unterscheiden.",
        "deutsch-3-praxis-v1|Setze deinen Finger auf den Wal. Drehe den Plan so, dass du in deine neue Gehrichtung blickst.|Nenne zuerst alle Orte rückwärts. Halte an der Muschel und am Dino kurz an. Zeige jeweils mit deiner Hand, wohin du jetzt abbiegst.|Ich prüfe meine Ansage zu zweit. Ein Kind startet beim Wal und geht nach meinen Worten. Kommt es über Muschel und Dino bis zum Eingang, stimmt auch die Reihenfolge.",
        "deutsch-4-praxis-v1|Was hast du nur wegen der Klingel vermutet? Welche Wörter sind trotz des neuen Geräuschs geblieben?|Lies den ersten Satz mit den Tassen nochmals. Erkläre getrennt, was das Miauen vermuten lässt und was du noch nicht weisst.|Vielleicht kommt jemand mit einem Katzenkorb zu Besuch. Das würde zu den zwei Tassen und zum Miauen passen. Im Text steht noch nicht, wer wirklich vor der Tür ist.",
        "deutsch-5-praxis-v1|Unterstreiche, was beide Berichte zählen. Geht es um Menschen oder um ausgeliehene Bücher?|Notiere jede Zahl neben ihrer Quelle. Vergleiche Nacht und Ort. Welcher Beleg könnte klären, welche Zahl stimmt?|«Die beiden Angaben für denselben Tisch weichen um drei Bücher voneinander ab. Wir prüfen die Ausleihliste.» Ich würde keine der Zahlen als sicher ausgeben.",
        "deutsch-6-praxis-v1|Was muss auf der Wiese möglich bleiben? Was sollen die Kinder hören, die zur Sendung kommen?|Ändere den Ort oder die Lautstärke. Lege vorher fest, was je ein Kind an den beiden Orten während des Tests prüfen soll.|Ich drehe den Ton leiser. Beim Kiosk prüft jemand, ob die Wörter verständlich bleiben. Auf der Wiese testen zwei Kinder, ob sie sich mit normaler Stimme unterhalten können.",
        "englisch-3-praxis-v1|Male eine Karte pro Tier und eine pro Farbe. Welche zwei Karten dürfen ihren Platz tauschen?|Lass «dog» und «cat» liegen. Schiebe je eine Farbe davor. Sage beide Gruppen erst langsam, dann in einem ganzen Satz.|«The dog is grey and the cat is brown.» So kannst du deine Gruppen prüfen. Die Katze hat jetzt die frühere Farbe des Hundes. Auch die Schreibweise «gray» ist möglich.",
        "englisch-4-praxis-v1|Was hörst du nach «Sorry»? Die Person hat sich verbessert. Achte auf die letzte Silbe der Zahl.|Schreibe nur die letzte Angabe in zwei Kästchen. Lies die Ziffern einzeln auf Englisch vor. Frage, ob du richtig gehört hast.|«Did you say sixteen flags, one six?» Ich wiederhole zuerst die ganze Zahl und dann die Ziffern. Damit kann die andere Person einen Zahlendreher hören.",
        "englisch-5-praxis-v1|Markiere auf dem Plan den neuen Start und das neue Ziel. Welcher Weg ist wieder offen?|Beginne bei «the penguins». Zeichne bis zum Tor, ohne den gesperrten Weg zu benutzen. Welches Tier siehst du unterwegs?|«To get back to the gate, go past the seals.» Ich kann zuerst das Ziel nennen. Wichtig ist, dass mein Weg an den Robben vorbeiführt.",
        "englisch-6-praxis-v1|Trenne die neue Uhrzeit von der Nummer des Kinosaals. Zeichne einen Strich für eure Ankunft und einen für den Start.|Beide Zeiten liegen nach sechs Uhr am Abend. Vergleiche die Minuten. Welches Wort passt jetzt besser, «early» oder «late»?|«We’re in screen five. The film starts in five minutes, at six twenty-five.» Das erste «five» steht für den Saal, das zweite für die Wartezeit.",
        "franzoesisch-3-praxis-v1|Zeige zuerst auf Zita, dann auf dich als Nino und zuletzt auf die dritte Figur. Zu wem gehört welcher Satz?|Beginne mit «Salut». Stelle dich mit «Je m’appelle …» vor. Drehe dich für die Frage zur dritten Figur.|«Bonjour Zita ! Je m’appelle Nino. Et toi, comment tu t’appelles ?» Du kannst die dritte Figur direkt fragen. Dann muss klar sein, wen du ansprichst.",
        "franzoesisch-4-praxis-v1|Wie viele Stifte fehlen noch, wenn die beiden roten schon in deiner Hand sind?|Lege sieben Plätze bereit und besetze zwei mit Rot. Fülle nur die freien Plätze mit Blau. Beginne mit «Je voudrais …».|«Je prends les deux crayons rouges et cinq crayons bleus, s’il vous plaît.» Ich kann die Bitte auch mit «Je voudrais» beginnen. Ein blauer Stift bleibt im Laden.",
        "franzoesisch-5-praxis-v1|Höre auf das Wort nach der ersten Zahl und das Wort vor der zweiten. Wofür stehen die beiden Zahlen?|Schreibe drei Felder für Kinder, Raum und Zeit. Trage nur die gehörten Angaben ein. Für die Frage hilft «À quelle heure …».|«Dix enfants, salle trois. À quelle heure commence la répétition ?» Zehn steht für die Kinder und drei für den Raum. Eine Startzeit kann ich daraus nicht ablesen.",
        "franzoesisch-6-praxis-v1|Der Treffpunkt hat sich geändert. Welche Uhrzeit ist für die andere Person noch möglich?|Notiere die Zeit nach «seulement à». Nutze für den Ort «près de la fontaine». Sage beides in einer Bestätigung.|«D’accord, on se retrouve vendredi à dix-sept heures près de la fontaine !» Der Tag bleibt aus der ersten Nachricht erhalten. Der neue Ort ersetzt den Kiosk.",
        "musik-1-praxis-v1|Zeige vier Plätze mit dem Finger. Wo soll der eine lange Ton stehen?|Male an den zweiten Platz einen Strich. Tippe jetzt auf die übrigen Plätze. Welches Zeichen brauchen die kurzen Töne?|Ich prüfe vom Ende her. Nach dem langen Ton höre ich zwei kurze. Vor ihm ist nur einer. So finde ich den zweiten Platz auch mit geschlossenen Augen.",
        "musik-2-praxis-v1|Zähle sechs Schläge, ohne schneller oder langsamer zu werden. Markiere erst danach, wo du kräftiger tippst.|Lege deinen Finger auf die Zwei. Zähle weiter bis zur Fünf. Achte darauf, dass die Abstände auch vor den kräftigen Schlägen gleich bleiben.|Ich zeichne sechs gleich grosse Kreise in gleichen Abständen. Nur den zweiten und fünften male ich aus. Die Füllung zeigt die Betonung, der Abstand zeigt den Puls.",
        "musik-3-praxis-v1|Vergleiche den dritten Ruf mit dem ersten. Wie viele Töne müssen am Anfang noch gleich klingen?|Zeichne die Rufe untereinander. Decke nur den letzten Ton des dritten Rufs zu. Ersetze ihn und summe die ganze Reihe.|Ich zeichne die letzte Note des dritten Rufs tiefer. Die ersten zwei Zeichen lasse ich stehen. Beim Summen vergleiche ich zuerst Anfang und Mitte und dann das Ende.",
        "musik-4-praxis-v1|Klopfe vier gleichmässige Schläge. Wie lange hat das erste Feld Platz, auch wenn du zwei Silben darin sprichst?|Tippe mit einer Hand den Puls. Sprich zwischen dem ersten und dem zweiten Tippen zweimal kurz «tick». Behalte den nächsten Schlag bei.|Ich zeichne vier gleich breite Felder. Nur das erste teile ich in zwei Hälften. Die Linie vor Feld zwei bleibt an ihrer Stelle. Auf Schlag drei sage ich wieder «los».",
        "musik-5-praxis-v1|Lege fünf leere Kärtchen hin. Welche zwei Plätze sind durch Anfang und Ende schon besetzt?|Markiere beide Enden mit T. Für die drei freien Stellen brauchst du zweimal R und einmal S. Wie kannst du sie anordnen?|Auch T R R S T geht. Wenn zweimal hintereinander Reiben kommt, zähle ich je zwei Schläge mit. So kann ich die beiden Abschnitte unterscheiden.",
        "musik-6-praxis-v1|Zeige die vier Tonhöhen zuerst mit der Hand. An welcher Stelle darf deine Hand einen anderen Weg nehmen?|Singe die erste Folge auf «lu». Halte den Puls mit einer Hand. Zeige nur auf dem zweiten Schlag mit der anderen Hand eine andere Höhe.|Ich vergleiche je zwei Zeichenreihen. Nur am zweiten Platz verschiebe ich das Zeichen von hoch zu tief. Der dritte Ton bleibt hoch. Tempo und alle vier «lu» bleiben gleich.",
        "gestalten-1-praxis-v1|Zeichne mit demselben Stift. Wie kann die Form der Linie zeigen, ob der Käfer müde ist oder hüpft?|Fahre beide Wege in der Luft vor. Versuche einmal flache und einmal steile Bögen. Lass den Druck auf dem Papier gleich.|Bei mir schlängelt sich die müde Spur ganz langsam. Die hüpfende Spur macht steile Zacken. Ich zeige neben beiden Linien auf eine Stelle, die das besonders gut zeigt.",
        "gestalten-2-praxis-v1|Was kannst du von einem Tier erraten, wenn nur ein kleines Stück vom Schwanz sichtbar ist?|Zeichne zuerst nur die Spitze. Behalte ihre Streifen im zweiten Bild. Wo geht der Schwanz weiter?|Ich male einen Waschbären. Im zweiten Bild sieht man den ganzen Schwanz. Die dunklen Ringe an der Spitze sind auf beiden Bildern an der gleichen Stelle.",
        "gestalten-3-praxis-v1|Fahre zuerst über den Rand der Blätter. Wo müsste die Feder verschwinden, weil dort ein Blatt vor ihr liegt?|Zeichne die zwei sichtbaren Enden an gegenüberliegenden Seiten. Verbinde sie vorerst nur mit dem Finger. Wo müsste die Linie verdeckt bleiben?|Ich lege einen Stift hinter zwei Papierblätter. Ich sehe nur Anfang und Ende. So kann ich prüfen, an welchen Rändern die gezeichnete Feder aufhören und wieder anfangen muss.",
        "gestalten-4-praxis-v1|Wo verschwindet die Lok, wo taucht sie wieder auf? Suche die Lücke zwischen zwei Bildern.|Zeichne den Tunnelausgang. Lass nur den vordersten Teil der Lok herausragen. Vergleiche mit dem Bild, auf dem der ganze Zug draussen ist.|Ich lege die vier Bilder durcheinander. Kann jemand sie an der sichtbaren Länge und der Fahrtrichtung des Zugs ordnen? Das dreieckige Dach hilft, dieselbe Lok zu erkennen.",
        "gestalten-5-praxis-v1|Die Muschel darf weder grösser noch näher werden. Was kannst du direkt um sie herum verändern?|Lege Probezeichnungen nebeneinander. Lass die Muschel in einer davon fast weiss. Ändere nur den Hintergrund hinter ihr.|Ich drehe den Kontrast um. Eine sehr dunkle Muschel liegt auf hellem Sand. Die übrigen Formen unterscheiden sich wenig vom Sand. Ich prüfe, wo mein Blick zuerst hängen bleibt.",
        "gestalten-6-praxis-v1|Welche Angabe sagt den Leuten, wohin sie gehen sollen? Finde sie zuerst im grossen Aushang.|Lass neben dem Ortsnamen mehr Platz frei oder ändere die Strichstärke. Verkleinere den Entwurf. Prüfe den Ort aus derselben Entfernung.|Ich setze den Ort weiss auf einen schwarzen Balken. Dann lasse ich jemanden die kleine Fassung lesen. Wenn das Wort kaum erkennbar ist, muss mehr Platz dafür frei werden.",
        "technik-1-praxis-v1|Stell dein Schild auf ein Blatt. Schau von oben auf die Kanten, die den Tisch berühren.|Fahre vor und nach dem Auffalten mit dem Finger unten am Schild entlang. Welche Kante reicht noch nach hinten?|Ich zeichne die Kanten von oben. Vorher ähnelt die Spur einem offenen U, danach einem L. Ich muss erst ausprobieren, ob mein Schild noch steht.",
        "technik-2-praxis-v1|Lege den Streifen neben die geschlossene Hülle. Wo liegt das Ende, wenn du ihn bis ganz nach unten schiebst?|Schiebe den Streifen ein, ohne ihn zu knicken. Zeige auf die Faltlinie der Klappe. Kann die Klappe noch über das Ende greifen?|Je nach Länge kann beides passieren. Ich markiere am Streifen die Stelle, an der die Hülle endet. Dann prüfe ich, wie viel Platz zum Schliessen bleibt.",
        "technik-3-praxis-v1|Wo endet die kleinste Gruppe, die sich immer wiederholt? Zeige ihre Plätze mit dem Finger.|Schreibe erst zwei Zeichen für unten und zwei für oben. Fang dann von vorn an. Tausche für die zweite Zeile bei jedem Feld oben und unten.|Ich prüfe jede Spalte. Sie muss einmal oben und einmal unten zeigen. In Spalte 5 und 6 sehe ich wieder dasselbe wie in Spalte 1 und 2.",
        "technik-4-praxis-v1|Berühren sich die neuen Räder von aussen? Markiere die Stelle, an der sie ineinandergreifen.|Zeige mit einem Pfeil am unteren Rand des mittleren Rads, wohin sich der Rand bewegt. Oben am dritten Rad bewegt sich der Rand dort gleich.|Zwei Richtungswechsel heben sich auf. Ich prüfe vom unteren Rad nach oben zurück. Erst wechselt die Richtung beim mittleren Rad, dann noch einmal ganz oben.",
        "technik-5-praxis-v1|Zeichne den neuen Stoff hochkant. Prüfe getrennt, ob beide Fahnen Platz haben und wie die Sterne beim Aufhängen stehen.|Trage bei A zweimal die Breite 6 cm ab. Tausche für B an jeder Fahne Breite und Höhe. Zeichne den Pfeil für die Sterne mit.|Aufrecht übereinander wären die Fahnen 18 cm hoch. Das ist ebenfalls zu viel. Beim gedrehten Plan ist Platz vorhanden, doch die Sternrichtung passt nicht.",
        "technik-6-praxis-v1|Nimm die drei Testergebnisse aus dem ersten Auftrag. Wo liegt die neue Grenze gegenüber den bisherigen Zahlen?|Streiche jede Lösung, die vor der 26. Öffnung ausfiel. Schau bei den übrigen nach, wie viele Materialstücke sie brauchen.|Das Stoffband verfehlt die neue Grenze um 2 Öffnungen. Der getestete Ersatzdeckel hat noch 4 Öffnungen Reserve. Er verbraucht 4 Stücke mehr als das Stoffband.",
        "sport-1-praxis-v1|Zeige auf die Bank. Zwischen welchen beiden Stellen auf dem Blatt bleibt nun kein Platz zum Durchkommen?|Fahre vom Start mit dem Finger los. Du darfst weder über den Schneemann noch über die Bank fahren. Wo ist noch eine Lücke?|Ich suche den Weg vom Tor rückwärts bis zum Start. Dann drehe ich die Richtung um und zeichne den Pfeil vom Start am freien oberen Rand vorbei.",
        "sport-2-praxis-v1|Zeige, wer zuerst vormacht. Welches Zeichen lässt die beiden tauschen und welches beendet das Spiel?|Lege die Namen der Tiere vor dich. Tausche sie beim Kreis. Halte beim Kreuz beide Hände still.|Ich zeichne zwei Bilder mit einem Stern neben dem Tier, das vormacht. Erst ist der Stern beim Fuchs, dann beim Hasen. Das Kreuz beendet die Runde ohne einen weiteren Tausch.",
        "sport-3-praxis-v1|Woran erkennt Rot, dass Blau die Scheibe schon sicher hält? Wie unterscheidet sich das Zeichen von der Bitte um die Scheibe?|Zeichne zwei Bilder im Kreis. Zeige auf dem ersten die leere Hand. Auf dem zweiten muss erkennbar sein, wer die Scheibe hat.|Blau hält nach der Übergabe die Scheibe in einer Hand und hebt den Daumen der anderen. Rot erkennt daran die Bestätigung. Beide stehen dabei im Kreis.",
        "sport-4-praxis-v1|Zeichne die beiden direkten Linien von P aus. Auf welcher sitzt die Figur jetzt? Prüfe auch ihren alten Platz.|Lege ein kleines Plättchen auf die Mitte zwischen P und Q. Fahre von P zu jedem Ziel. Wo stösst du auf das Plättchen?|Ich prüfe rückwärts. Von R bis P liegt kein Hindernis mehr. Von Q aus treffe ich die Figur schon auf halbem Weg. Deshalb passe ich zu R.",
        "sport-5-praxis-v1|Male bei jedem Standort auch die abgedeckten Nachbarfelder an. Welche Spalte muss für den Pass frei bleiben?|Zeichne den Schritt nach links ein. Markiere von dort auch das Feld rechts daneben. Probiere dann vom Start aus mehrere Schritte nach rechts.|Auch Spalte 5 geht. Von dort aus deckt die Figur nur Spalte 4 und 5. Spalte 2 bleibt frei. Mit genau einem Schritt vom Start aus gibt es keine freie Lösung.",
        "sport-6-praxis-v1|Schreibe A als Start und B als Ziel. Wie viele Plätze brauchst du dazwischen, wenn jeder Pfeil genau einen Pass darstellt?|Male vier Pfeile mit fünf Buchstabenplätzen. Baue C ein. Prüfe nach jedem Pfeil, dass eine andere Figur den Ball erhält.|Auch A zu C, C zu B, B zu A und A zu B geht. Ich zähle vier Pfeile. Alle drei Figuren hatten den Ball und nach dem letzten Pass hat ihn B.",
    ]
}

public extension Jahresauftrag {
    var ersterRahmen: String? {
        switch bezug {
        case "mathematik-6-praxis-v1": "Sortiere die Zeiten. Mit den mittleren Werten sind hier die beiden Zahlen in der Mitte gemeint."
        case "nmg-1-praxis-v1": "Du darfst dasselbe Tier in beide Paare zeichnen."
        case "bne-1-praxis-v1": "In den ersten beiden Runden soll jedes Tier mindestens einmal auf der Bühne oder am Vorhang sein."
        case "bne-6-praxis-v1": "Für den ersten Plan reicht je eine Seite für einen kurzen Comic und eine Rätselseite."
        case "musik-1-praxis-v1": "Zähle beim Summen mit. Woran erkennst du den letzten langen Ton, wenn schon der erste lang ist?"
        case "technik-6-praxis-v1": "Vergleiche die getesteten Lösungen einzeln. Während der Öffnungen wird kein Band ersetzt."
        case "sport-6-praxis-v1": "Entscheiden darf hier die Person, die nach dem vierten Pass den Ball hat."
        default: nil
        }
    }

    /// Angaben zu Material, Spielregel oder Tageszeit. Die Wahl bleibt offen.
    var kontrollrahmen: String? {
        switch bezug {
        case "mathematik-2-praxis-v1": "Leere das geöffnete Tütchen ganz aus. Zähle die vollen Tütchen und die losen Marken."
        case "informatik-4-praxis-v1": "Eine 0 steht für ein leeres Feld. Schreibe für jedes Feld genau eine Ziffer."
        case "sport-4-praxis-v1": "Der Weg zu Gelb verläuft gerade. Beide Pässe sollen geradeaus gehen."
        case "mathematik-5-praxis-v1": "Ein Drittel meint hier ein Drittel der Anzahl aller Steine."
        case "sport-5-praxis-v1": "Eine Figur stoppt den Pass, sobald ihr Feld auf der Passlinie liegt."
        case "englisch-6-praxis-v1": "Die Vorstellung findet am Morgen statt."
        default: nil
        }
    }

    /// Nach der Pause sollen die nötigen Ausgangsdaten ohne die frühere
    /// Lösung sichtbar sein. Der erste Auftrag ist weiterhin aufklappbar.
    var zweiterRahmen: String? {
        switch bezug {
        case "nmg-1-praxis-v1": "Gelber Falter, gelbe Schnecke und braune Amsel. Falter und Amsel haben Flügel. Ein Tier darf aus zwei Gründen zum Käfer passen."
        case "informatik-1-praxis-v1": "Dein Feld hat zwei Reihen mit je vier Kästchen. Ein Pfeil führt genau ein Feld weit."
        case "musik-1-praxis-v1": "Ein Punkt ist ein kurzer Ton. Ein Strich ist ein langer Ton."
        case "technik-1-praxis-v1": "Dein Schild steht auf der unteren Kante. Am Anfang sind beide Seiten ein wenig nach hinten gefaltet."
        case "sport-1-praxis-v1": "Fehlt dein Plan, zeichne den Start links und das Tor rechts. Male den Schneemann in die Mitte. Lass rund um ihn Platz."
        case "bne-1-praxis-v1": "Fuchs, Bär und Igel spielen. Einer öffnet den Vorhang, einer spielt, einer schaut zu. Fehlt dein Plan, male zuerst zwei neue Runden."
        case "mathematik-2-praxis-v1": "Du hast vier Tütchen mit je zehn Knöpfen und drei lose Knöpfe. Zeichne, was du aus einem Tütchen herausholst."
        case "deutsch-2-praxis-v1": "Schreibe einen Fundzettel für das Kind, das seinen Schirm sucht."
        case "nmg-2-praxis-v1": "Im ersten Bild liegt Schnee im Schälchen. Im zweiten siehst du weniger Schnee und etwas Wasser."
        case "musik-2-praxis-v1": "Grosse Punkte bedeuten laut, kleine leise. Bleibe beim gleichen Puls."
        case "technik-2-praxis-v1": "Falte bei Bedarf eine neue Hülle für einen runden Papiermond. Der Streifen soll länger sein als der Mond breit ist. Probiere es selbst aus."
        case "sport-2-praxis-v1": "Der Fuchs zeigt vor, der Hase macht nach. Ein Kreis tauscht die Rollen. Ein Kreuz heisst Stopp für beide."
        case "bne-2-praxis-v1": "Beide Gruppen brauchen den ganzen Tisch. Die Murmelbahngruppe beginnt und räumt vor dem Wechsel auf. Für beide Gruppen zusammen hast du 30 Minuten."
        case "mathematik-3-praxis-v1": "Verteile die Punkte im ersten Bild gleichmässig auf die acht Reihen."
        case "deutsch-3-praxis-v1": "Vom Eingang ging es gerade zum Dino, dort rechts zur Muschel und dort links zum Wal. Vergleiche die Richtung an jedem Ort."
        case "franzoesisch-3-praxis-v1": "Spiele die drei Sätze auf Französisch. Nino spricht zuletzt die dritte Figur an."
        case "nmg-3-praxis-v1": "Vergleiche am selben Korb die Länge und die Richtung des Schattens am Morgen mit dem Schatten am Nachmittag."
        case "informatik-3-praxis-v1": "Fünf Spalten, drei Reihen. Die Folge lautet hinauf, rechts, hinunter, rechts. Fahre die Folge zweimal. Jeder Schritt führt ein Feld weit."
        case "musik-3-praxis-v1": "Deine Rufe waren hoch, tief, hoch. Dann tief, tief, hoch. Zum Schluss wieder hoch, tief, hoch."
        case "gestalten-3-praxis-v1": "Ein Seerosenblatt ist rund, das andere Blatt ist lang und spitz. Die beiden Blätter überlappen sich."
        case "technik-3-praxis-v1": "Beim Weben kreuzt ein Querfaden sechs senkrechte Fäden. Der zweite Querfaden macht an jeder Kreuzung das Gegenteil des ersten."
        case "sport-3-praxis-v1": "Im Stern treffen sich zwei Wege. Nur dort darf Rot die Scheibe an Blau geben. Diese Regel gilt auch für den Kreis."
        case "bne-3-praxis-v1": "Die Papiereule ist auf die Karte geklebt. Es gibt eine feste Leihmappe und eine dünne Hülle zum Wegwerfen. Begründe deine Wahl."
        case "deutsch-4-praxis-v1": "Nela hat zwei Tassen aufs Tablett gestellt und den zweiten Stuhl vorgezogen. Dann ist sie zur Tür gerannt."
        case "nmg-4-praxis-v1": "Vorher hast du das Licht untersucht. Jetzt misst du in zwei Schalen die Höhe der Kressetriebe. In einer Schale ist Erde, in der anderen Watte."
        case "informatik-4-praxis-v1": "Lies jede Reihe von links. In den oberen zwei Reihen sind alle drei Felder voll, in den unteren zwei nur das linke Feld. 1 heisst voll, 0 heisst leer."
        case "musik-4-praxis-v1": "Jedes der vier Felder dauert einen Schlag. Ersetze auf Schlag eins «Druck» durch zwei Silben deiner Wahl. Auf Schlag zwei und vier bleibt «Druck»."
        case "gestalten-4-praxis-v1": "Zeichne insgesamt vier Bilder. Der Zug fährt von links in den Tunnel und rechts heraus. Gib ihm ein Merkmal, das auch ohne Farbe sichtbar ist."
        case "technik-4-praxis-v1": "Das oberste Rad dreht gegen den Uhrzeigersinn. Jedes Rad greift von aussen in das nächste."
        case "sport-4-praxis-v1": "Entscheide, wohin der Puck von P links in der Mitte geradeaus passt. Q ist rechts oben, R rechts unten. Bisher sperrte die Figur nur den Weg zu R."
        case "bne-4-praxis-v1": "Ihr habt 56 Franken. Die grossen Karten kosten 32 Franken, der Raum kostet 20 Franken. Ihr dürft einen anderen Posten ändern oder weglassen."
        case "deutsch-5-praxis-v1": "Der Blog meldet 42 ausgeliehene Bücher für denselben Tisch in derselben Lesenacht. Im Protokoll wurden dort 35 Kinder gezählt."
        case "englisch-5-praxis-v1": "«There are two paths between the gate and the penguins.»"
        case "nmg-5-praxis-v1": "Entwirf eine leere Tabelle für neue Fahrgastzählungen am gleichen Bahnhof. Trage nur ein, was du weisst."
        case "informatik-5-praxis-v1": "Der Lesesaal hat 24 Plätze. Prüfe bei jeder Zahl, ob die neue Meldung erscheint oder ausbleibt."
        case "musik-5-praxis-v1": "Zähle pro Abschnitt zwei Schläge, auch wenn derselbe Klang zweimal hintereinander kommt."
        case "gestalten-5-praxis-v1": "Dein Aquarium enthält einen Fisch, eine Muschel, Sand und Steine."
        case "technik-5-praxis-v1": "Die Sterne sind aufgedruckt. Jede Fahne ist 6 cm breit und 9 cm hoch. A legt beide aufrecht nebeneinander. B dreht sie um 90 Grad und legt sie untereinander."
        case "sport-5-praxis-v1": "Fünf Spalten, sechs Reihen. Die Figur startet in Spalte 2, Reihe 4. Du darfst mehrere Schritte gehen. Am Ende soll die Passlinie durch Spalte 2 frei sein."
        case "bne-5-praxis-v1": "Ihr habt 70 Franken für 16 Hefte einer Sorte. A kostet pro Heft 5 Franken bei 1 Punkt, B 4 Franken bei 3 Punkten. Weniger Punkte sind im Modell besser."
        case "deutsch-6-praxis-v1": "Auf der Wiese sollen Gespräche möglich bleiben. Fehlt dein erster Vorschlag, nimm an, das Schulradio läuft nur in einer Ecke des Platzes."
        case "englisch-6-praxis-v1": "Es ist weiterhin die Abendvorstellung."
        case "franzoesisch-6-praxis-v1": "Das Treffen ist am Freitag. Du bist ab 16 Uhr frei."
        case "nmg-6-praxis-v1": "Um sieben Uhr waren es 1, 3, 4 und 0 Grad. Vergleiche den Mittelwert aller fünf Morgen mit dem langjährigen Wert von 5 Grad um sieben Uhr."
        case "musik-6-praxis-v1": "Die vier Töne waren tief, hoch, hoch, tief."
        case "gestalten-6-praxis-v1": "Fehlt dein Aushang, schreibe «Saatgutbörse, Freitag, 16 Uhr, Schulgarten» daumengross. Falls nötig, markiere den Ort zuerst farbig."
        case "technik-6-praxis-v1": "Papierband, Stoffband und Ersatzdeckel hielten 12, 24 und 30 Öffnungen. Sie brauchen 1, 2 und 6 gleich grosse Stücke. Kein Austausch zwischendurch."
        case "sport-6-praxis-v1": "A steht unten links, B oben links und C oben rechts. Alle bleiben stehen. B soll nach dem vierten Pass den Ball haben."
        case "bne-6-praxis-v1": "13 Kinder wünschen Comics, 7 wünschen Rätsel. Beide Gruppen möchten die zwei Seiten schon in der nächsten Ausgabe. Was ändert sich für sie?"
        case "mathematik-1-zug-v1": "Lass die ersten 7 Punkte liegen, wenn du die 9 neuen dazulegst."
        case "mathematik-5-garten-v1": "Vergleiche den Umfang und die Fläche der beiden Figuren. Beschrifte die Seiten deiner Zeichnung."
        default: nil
        }
    }
}

public extension Jahresmappe.Blatt {
    var wechselTipps: [String] {
        guard phase == .übertragen || phase == .vergleichen,
              let k = Jahreshilfe.karten[aufgabe.bezug] else { return [] }
        return Array([k.tipp, k.schritt].prefix(wechselhilfe))
    }

    var nächsterTipp: Int? {
        guard phase == .übertragen, wechselhilfe < 2,
              Jahreshilfe.karten[aufgabe.bezug] != nil else { return nil }
        return wechselhilfe + 1
    }

    var weitererVergleich: String? {
        guard phase == .vergleichen else { return nil }
        return Jahreshilfe.karten[aufgabe.bezug]?.vergleich
    }
}
