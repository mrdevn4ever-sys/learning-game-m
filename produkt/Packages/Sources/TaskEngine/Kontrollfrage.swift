/// Vor dem ersten Wechsel auf die Kontrollfrage wird ihre Fassung festgelegt.
/// Die frühere Frage bleibt Teil der Originalstation. Das ist für offene und
/// abgeschlossene Versuche sowie deren Vorlese- und Berichtstexte wichtig.
extension Lernstation {
    public var kontrollfrage: String {
        switch (code, frage) {
        case ("BG.2.C.1.1d", "Zwei Felder haben gleich dicke schwarze Linien auf Weiss. Welches wirkt dunkler?"):
            "Zwei gleich grosse weisse Felder sind ganz mit gleich dicken schwarzen Linien schraffiert. Nur die Abstände sind verschieden. Welches Feld wirkt dunkler?"
        case ("BS.1.A.1.1d", "Im Zielfoto ist der linke Arm vorn. Welches Knie passt dazu?"):
            "Im Lauffilm gehen Arm und Knie auf gegenüberliegenden Seiten zusammen nach vorn. Im Zielfoto ist der linke Arm vorn. Welches Knie passt dazu?"
        case ("BS.1.A.1.2a", "Bär Beni sitzt nach dem Lauf im Gras. Die Wolken kommen langsamer. Was zeigt das Spiel?"):
            "Bei Anstrengung zeigt das Spiel viele schnelle Atemwolken. Bär Beni sitzt nach dem Lauf im Gras. Zwischen den Wolken ist mehr Zeit. Was zeigt das Spiel?"
        case ("BS.1.A.1.2b", "Nach dem ersten Botengang bleibt das Zeichen grau. Was plant Eda?"):
            "Im Botenspiel heisst Grau «Pause» und Grün «bereit für den Start». Nach Edas erstem Lauf bleibt das Zeichen grau. Wie hält sich Eda an die Spielregel?"
        case ("BS.1.A.1.2e", "Bo ist zehn. Welcher Plan verbindet das Altersziel mit regelmässigem Laufen?"):
            "Im Mondspiel zählt pro Lebensjahr der Figur eine Laufminute. Bo ist zehn. Welcher Plan verbindet dieses Ziel mit regelmässigem Laufen?"
        case ("BS.1.B.1.1a", "Luz hört «ti, dum, dum». Wie hüpft sie beim letzten Ton?"):
            "Bei «ti» hüpft Luz auf einem Fuss, bei «dum» auf beiden. Sie hört «ti, dum, dum». Wie hüpft sie beim letzten Ton?"
        case ("BS.1.B.1.1b", "Bei Noor liegen zwei Reifen hintereinander, jeder einzeln auf der Spur. Wie viele Hüpfer sieht der Plan vor?"):
            "Jeder einzelne Reifen ist ein Feld für einen Hüpfer. Nur Reifen nebeneinander gehören zusammen. Noors zwei Reifen liegen hintereinander. Was zeigt ihr Plan?"
        case ("BS.1.B.1.1c", "Liv steht im Film auf dem Seil. Was fehlt in diesem Moment?"):
            "Im Film springt Liv Seil. Als das Seil unter den Füssen durchschwingen soll, steht Liv darauf. Wo fehlt Platz für das Seil?"
        case ("BS.1.B.1.1d", "Im Film von Flo kreuzen sich nur die Füsse. Die Arme bleiben offen. Ist der Kreuztrick zu sehen?"):
            "Beim Kreuzsprung mit dem Seil kreuzen sich die Unterarme. Im Film kreuzt Flo nur die Füsse. Die Arme bleiben offen. Siehst du den Kreuzsprung?"
        case ("BS.1.B.1.2a", "Uli springt mit einem Fuss ab und landet auf beiden. Wie viele Punkte hat sein Startfeld?"):
            "Das Startfeld zeigt für jeden Fuss beim Absprung einen Punkt. Uli springt mit einem Fuss ab und landet auf beiden. Wie viele Punkte hat sein Startfeld?"
        case ("BS.1.B.1.2d", "Im Film von Aylin führt im Flug das rechte Bein. Welches Bein hat den Absprung übernommen?"):
            "Beim Schrittsprung bleibt das Sprungbein gleich nach dem Absprung hinten. Im Film ist dann Aylins rechtes Bein vorn. Mit welchem Bein ist sie abgesprungen?"
        case ("BS.1.B.1.3d", "Im Film von Len geht das linke Bein zuerst über das Band. Wo war der Abdruck?"):
            "Beim Schersprung geht das freie Bein zuerst über das Band. Das Sprungbein folgt. Im Film geht Lens linkes Bein zuerst hinüber. Mit welchem Bein sprang Len ab?"
        case ("BS.1.B.1.3e", "Ein anderer Film zeigt gleich lange Bodenpfeile bis zum Absprung. Was fehlt für einen Steigerungslauf?"):
            "Die Bodenpfeile zeigen die Strecke in jeweils einer Sekunde. Im Film sind alle Pfeile bis zum Absprung gleich lang. Was fehlt für einen Steigerungslauf?"
        case ("BS.1.C.1.1b", "Emil wirft im gleichen Modell mit der linken Hand. Welcher Fuss steht vorne?"):
            "Beim Standwurf im Modell steht der Fuss auf der anderen Seite als die Wurfhand vorn. Emil wirft mit der linken Hand. Welcher Fuss steht vorne?"
        case ("BS.1.C.1.1c", "Reto wirft links. Welcher Fuss setzt beim mittleren seiner drei Schritte auf?"):
            "Beim Dreischritt wechseln die Füsse. Der letzte Fuss liegt gegenüber der Wurfhand. Reto wirft links. Welcher Fuss setzt beim mittleren Schritt auf?"
        case ("BS.1.C.1.1d", "Die Spur ist gelb, obwohl Nico den Ring hält. Wie muss der Film sich ändern?"):
            "Die Spur des Rings soll in der Hand blau und im freien Flug gelb sein. Im Film ist sie schon gelb, obwohl Nico den Ring noch hält. Wann soll die Farbe wechseln?"
        case ("BS.2.A.1.4f", "Der bisherige Weg endet am Stern. Zwei Wege führen zur Fahne. Einer beginnt am Stern, der andere am entfernten Mond. Welcher spart den Umweg?"):
            "Du bist am Stern. Vom Stern und vom entfernten Mond führt je ein gleich langer Weg zur Fahne. Welcher Weg spart dir den Umweg?"
        case ("BS.3.C.1.3b", "Nia mag an ihrem Tanz die leisen Schritte. Welcher Satz nennt ihre eigene Stärke?"):
            "Nia mag an ihrem Tanz die leisen Schritte. Wie sagt sie, was ihr am eigenen Tanz gefällt, ohne andere zu vergleichen?"
        case ("BS.4.B.1.2b", "Lio und Fin haben eigene Bahnen. Fins Ball rollt weit zu Lio hinüber. Was passt besser zur Regel?"):
            "Jeder Ball soll in der eigenen Bahn bleiben. Fins Ball rollt weit zu Lio in die Nachbarbahn. Was passt besser zur Regel?"
        case ("BS.4.B.1.3c", "Im nächsten Spiel leuchtet nur das linke Tor. Ein Ball rollt rechts hinein. Was wird gezählt?"):
            "Nur ein Treffer im leuchtenden Tor gibt einen Punkt. Das linke Tor leuchtet, das rechte bleibt dunkel. Das Team trifft ins rechte Tor. Was zählt?"
        case ("BS.4.C.1.1a", "Der Lichtpunkt bleibt genau in der Mitte des Spielsteins. Was passiert?"):
            "Im Spiel wackelt der Stein nur, wenn der Lichtpunkt neben der Mitte liegt. Jetzt bleibt der Punkt genau in der Mitte. Was macht der Stein?"
        case ("BS.4.C.1.2e", "Auf einer zweiten Schachtel steht «Hebelgriffe». Sind diese Karten erlaubt, wenn beide Figuren zustimmen?"):
            "Im Spiel sind alle Karten mit Hebelgriffen verboten. Dürfen zwei Figuren trotzdem eine Karte mit einem Hebelgriff spielen, wenn beide zustimmen?"
        case ("BS.5.1.2c", "Bei Finn ist gerade die linke Kufe allein auf dem Eis. Welche Seite gab davor den Schub?"):
            "Beim Wechselschritt stösst sich die Figur auf einer Seite ab und gleitet auf der anderen Kufe. Finn gleitet jetzt links. Auf welcher Seite gab er davor Schub?"
        case ("FS1E.4.B.1.b", "Du siehst drei Bücher auf einem Regalbrett. Ein Regalbrett heisst «shelf». Welcher englische Satz passt?"):
            "Auf dem Regalbrett stehen drei Bücher. Ein Regalbrett heisst «shelf». Welcher englische Satz nennt die genaue Zahl der Bücher?"
        case ("FS1E.5.F.1.b", "Ein Kind kann Essen bestellen, liest aber die Bitte um die Rechnung ab. Was sollte das Kind als Nächstes üben?"):
            "Ein Kind kann ohne Hilfe Essen bestellen. Nur die Bitte um die Rechnung liest es noch ab. Was kann es üben, damit es auch diesen Teil frei sagen kann?"
        case ("FS1F.1.C.1.a", "«Pour mardi, apporte une règle.» Welche kurze Nachricht passt genau?"):
            "«Mardi, apporte une règle.» Welche Nachricht gibt die Bitte auf Deutsch wieder?"
        case ("MI.1.2.a", "Welcher Zettel am Kiosk wirbt für den Ball?"):
            "Auf Rot steht «Der Kiosk öffnet um acht.» Auf Grau steht «Hol dir jetzt den Flitzball! Nur bei uns!» Welcher Zettel wirbt für den Ball?"
        case ("MI.1.2.c", "An welchem Tag öffnet laut Inselheft der Turm?"):
            "Im Inselheft steht bei «Boot» der Satz «Das Boot fährt am Mittwoch.» Bei «Turm» steht «Der Turm öffnet am Freitag.» Wann öffnet der Turm?"
        case ("MI.1.2.d", "Welches Paar beschreibt die beiden Zwecke der Zahlensuppe am besten?"):
            "Im Hörspiel «Zahlensuppe» fängt ein Drache Knödel mit dem Hut. Die Köchin jongliert und ruft «Viermal zwei! Zählt mit!» Welche beiden Zwecke passen dazu?"
        case ("MI.2.3.g", "Die eingebaute Hilfe sagt «Das Lineal erscheint nur im Modus Zeichnen.» Im Bild steht «Lesen». Welche Änderung prüft genau diesen Hinweis?"):
            "In einem Zeichenprogramm steht in der Hilfe «Das Lineal erscheint nur im Modus Zeichnen.» Im Modell ist der Modus Lesen an. Welche Änderung prüft den Hinweis?"
        case ("MU.1.B.1.1c", "Nimm die Töne D, E und F aus dem Klangraster. Welcher dieser drei Töne ist der höchste?"):
            "Du spielst die drei Töne D, E und F. Im Klangraster steigen die Töne von C über D und E bis F. Welcher ist dein höchster gespielter Ton?"
        case ("MU.1.B.1.1g", "Im Klangraster willst du von F zurück zu D und landest bei C. Wohin musst du deinen Schlusston verschieben?"):
            "Im Klangraster folgen von tief nach hoch C, D, E und F. Du willst von F zurück zu D und landest bei C. Wie änderst du den Schlusston?"
        case ("MU.3.C.1.b", "Du gehst vier Schritte. Nur beim zweiten Schritt klatschst du nicht. Wie oft klatschst du?"):
            "Du gehst vier Schritte und klatschst zu jedem Schritt einmal. Nur beim zweiten Schritt lässt du das Klatschen aus. Wie oft klatschst du?"
        case ("MU.5.A.1.c", "Ein Lift fährt abwärts. Mit den Tönen im Klangraster zeigst du die Höhe des Lifts. Welche Folge passt?"):
            "Im Klangraster liegen die Töne von tief nach hoch in der Reihenfolge C, D, E, F, G. Welche Tonfolge zeigt die Fahrt eines Lifts nach unten?"
        case ("NMG.3.3.e", "Ein Bericht beschreibt ein zehn Zentimeter langes Stück Metall mit glänzender Oberfläche. Welche Angabe gehört im Steckbrief zum Aussehen?"):
            "Ein Stück Metall ist zehn Zentimeter lang und hat eine glänzende Oberfläche. Welche Angabe gehört im Steckbrief unter «Aussehen der Oberfläche»?"
        case ("NMG.4.4.1c", "Am Dienstag sind drei von vier Feldern bedeckt. Am Mittwoch ist eines von vier bedeckt. Wann ist mehr Himmel frei?"):
            "Ein Himmelsbild zeigt vier gleich grosse Felder. Am Dienstag sind drei Felder ganz mit Wolken bedeckt, am Mittwoch nur eines. Der Rest ist jeweils frei. Wann ist mehr Himmel frei?"
        case ("NMG.5.1.f", "Am selben Modell bewegt sich das rechte Ende 10 Zentimeter nach oben. Wohin geht der Vorhang links?"):
            "Ein straffes Seil läuft über eine feste Rolle und dehnt sich nicht. Links hängt der Vorhang, rechts geht das Seilende 10 Zentimeter hoch. Wohin bewegt sich der Vorhang?"
        case ("NMG.7.4.d", "Im Vorrat liegen zehn Portionen. Drei davon sind für morgen reserviert. Wie viele Portionen können heute höchstens verteilt werden?"):
            "Zehn Portionen sind da. Genau drei müssen für morgen bleiben. Alle übrigen dürfen heute verteilt werden. Welcher Satz nennt die genaue Höchstzahl für heute?"
        case ("NMG.9.1.c", "Ein Kind winkt vier Schläge lang. Dann nickt es zwei Schläge lang. Der Takt bleibt gleich. Was dauert länger?"):
            "Ein Kind winkt vier Schläge lang. Dann nickt es zwei Schläge lang. Alle Schläge dauern gleich lang. Was dauert länger?"
        case ("NMG.9.2.d", "Ein alter Bildtext nennt eine Linde und einen Zaun. Der heutige nennt dieselbe Linde und eine Mauer. Was ist auf beiden zu sehen?"):
            "Das alte Bild zeigt nur eine Linde und einen Zaun. Das neue Bild zeigt nur dieselbe Linde und eine Mauer. Was sieht man auf beiden Bildern?"
        default: frage
        }
    }
}
