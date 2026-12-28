// Aus schreibprobe-v1.json. Der Inhaltstest vergleicht beide Fassungen.
extension Formschreibprobe {
    static let inhalt = #"""
[
  {
    "abschnitt": "mathematik-1-paare-zusatz",
    "art": "zahl",
    "bezug": "6 Kinder wollen in den Zoo. Jedes braucht ein Billett. Du hast 5 Billette. Wie viele fehlen?",
    "frage": "Vier Enten stehen am Ufer. Zwei haben schon einen Platz im Boot. Wie viele Plätze fehlen noch, damit alle vier mitfahren können?",
    "loesungen": [
      "2"
    ],
    "grund": "Zu den zwei Plätzen kommen noch zwei. Dann sind es vier."
  },
  {
    "abschnitt": "ma-1-doppelt",
    "art": "zahl",
    "bezug": "Ein Lift ist im 10. Stock. Er fährt 4 Stockwerke nach unten. In welchem Stock hält er?",
    "frage": "In jeder Hand hältst du zwei Murmeln. Wie viele Murmeln hältst du zusammen?",
    "loesungen": [
      "4"
    ],
    "grund": "Zwei und nochmals zwei ergeben vier Murmeln."
  },
  {
    "abschnitt": "mathematik-2-zehner-zusatz",
    "art": "zahl",
    "bezug": "Im Laden stehen 4 volle Kisten mit je 10 Birnen und 6 lose Birnen. Es kommen 8 Birnen dazu. Wie viele Birnen sind jetzt im Laden?",
    "frage": "Im Regal stehen 6 volle Zehnerschachteln mit Kreiden und 3 einzelne Kreiden. Wie viele Kreiden sind es?",
    "loesungen": [
      "63"
    ],
    "grund": "Sechs Zehner ergeben 60. Zu den 60 kommen drei Einer."
  },
  {
    "abschnitt": "ma-2-doppelt",
    "art": "zahl",
    "bezug": "Die erste Hälfte einer Girlande hat 8 Fähnchen. Auf der zweiten Hälfte sind gleich viele. Wie viele Fähnchen hat die ganze Girlande?",
    "frage": "Lea legt zwei gleich lange Reihen mit je neun Knöpfen. Wie viele Knöpfe braucht sie insgesamt?",
    "loesungen": [
      "18"
    ],
    "grund": "Die erste Reihe hat neun Knöpfe, die zweite ebenfalls neun. 9 plus 9 ergibt 18."
  },
  {
    "abschnitt": "mathematik-2-spiegel-zusatz",
    "art": "zahl",
    "bezug": "Du zeichnest auf Karopapier eine senkrechte Spiegellinie. Ein Punkt liegt 2 Kästchen links davon. Du spiegelst ihn. Wie viele Kästchen lang ist die Strecke vom Punkt zu seinem Spiegelpunkt?",
    "frage": "Ein Punkt liegt drei Kästchen links von der Spiegelachse. Wie viele Kästchen rechts von der Achse liegt sein Spiegelpunkt?",
    "loesungen": [
      "3"
    ],
    "grund": "Beim Spiegeln bleibt der Abstand zur Achse gleich. Nur die Seite wechselt."
  },
  {
    "abschnitt": "ma-3-reihen",
    "art": "zahl",
    "bezug": "Eine Gärtnerei verteilt 63 Blumentöpfe auf Träger mit je 9 Plätzen. Auf jedem Platz steht genau ein Topf. Wie viele Träger sind es?",
    "frage": "In fünf Schalen liegen je sechs Nüsse. Wie viele Nüsse liegen insgesamt in den Schalen?",
    "loesungen": [
      "30"
    ],
    "grund": "Zähle in Sechserschritten. 6, 12, 18, 24 und 30 sind fünf Gruppen."
  },
  {
    "abschnitt": "ma-3-summe",
    "art": "zahl",
    "bezug": "Ein Zopf kostet Fr. 4.35. Du zahlst mit einem Fünfliber. Wie viele Rappen bekommst du zurück?",
    "frage": "An der ersten Haltestelle steigen 28 Gäste ein, an der zweiten 19. Niemand steigt aus. Wie viele sind eingestiegen?",
    "loesungen": [
      "47"
    ],
    "grund": "Rechne 28 plus 20 und ziehe 1 wieder ab. So erhältst du 47."
  },
  {
    "abschnitt": "mathematik-3-raster-zusatz",
    "art": "zahl",
    "bezug": "In einem Balkendiagramm zählt ein Kästchen für 4 Bücher. Der Balken für Mai ist 7 Kästchen lang, der für Juni 3. Wie viele Bücher wurden im Mai mehr ausgeliehen als im Juni?",
    "frage": "Ein Plättchenbild besteht aus drei Reihen mit je acht Plättchen. Wie viele Plättchen brauchst du?",
    "loesungen": [
      "24"
    ],
    "grund": "Jede Reihe enthält acht Plättchen. 8 plus 8 plus 8 ergibt 24."
  },
  {
    "abschnitt": "mathematik-4-schaetzen-zusatz",
    "art": "zahl",
    "bezug": "Auf der Nordtribüne sitzen 1324 Personen und auf der Südtribüne 1654. Runde zuerst jede Anzahl auf den nächstgelegenen Hunderter und zähle die gerundeten Zahlen zusammen. Wie viele Personen sind es ungefähr?",
    "frage": "Runde 4’157 auf den nächsten Hunderter. Wie lautet die gerundete Zahl ohne Tausenderzeichen?",
    "loesungen": [
      "4200"
    ],
    "grund": "Bis 4’200 fehlen 43, bis 4’100 sind es 57. Schreibe die nähere Zahl als 4200."
  },
  {
    "abschnitt": "ma-4-reihen",
    "art": "zahl",
    "bezug": "Eine Schülerin wählt für ihr Abzeichen genau eines von 6 Tiersymbolen und genau eine von 5 Randformen. Jedes Tier passt in jeden Rand. Wie viele verschiedene Abzeichen sind möglich?",
    "frage": "Auf einem Brett sind acht Reihen mit je sieben Löchern. Wie viele Löcher hat das Brett?",
    "loesungen": [
      "56"
    ],
    "grund": "Vier Reihen haben 28 Löcher. Acht Reihen sind doppelt so viele, also 56 Löcher."
  },
  {
    "abschnitt": "ma-5-teilen",
    "art": "zahl",
    "bezug": "Bei einem Filmprojekt sind 63 Fotos entstanden. Sieben Neuntel davon zeigen Landschaften. Wie viele Landschaftsfotos sind das?",
    "frage": "Eine Kiste enthält 60 Beutel. Drei Fünftel davon sind gefüllt. Wie viele Beutel sind gefüllt?",
    "loesungen": [
      "36"
    ],
    "grund": "Ein Fünftel von 60 sind 12 Beutel. Drei solche Gruppen ergeben 36."
  },
  {
    "abschnitt": "ma-5-umfang",
    "art": "zahl",
    "bezug": "Eine rechteckige Schachtel hat einen Deckel von 23 cm Länge und 12 cm Breite. Ein Klebestreifen soll am äusseren Rand des Deckels genau einmal rundherum reichen. Wie lang muss er ohne Überlappung sein?",
    "frage": "Ein rechteckiges Bild ist 16 cm breit und 9 cm hoch. Wie viele Zentimeter Band brauchst du einmal rundherum?",
    "loesungen": [
      "50"
    ],
    "grund": "Zähle beide Breiten und beide Höhen. Das sind 16 plus 9 plus 16 plus 9 Zentimeter."
  },
  {
    "abschnitt": "ma-5-reihen",
    "art": "zahl",
    "bezug": "Ein Team möchte in drei Spielen im Durchschnitt genau 18 Punkte pro Spiel erreichen. In den ersten zwei Spielen erzielt es 21 und 14 Punkte. Wie viele braucht es im letzten Spiel?",
    "frage": "Du startest bei 4 und addierst immer 6. Die Folge beginnt mit 4, 10, 16. Welche Zahl steht an fünfter Stelle?",
    "loesungen": [
      "28"
    ],
    "grund": "Die vierte Zahl ist 22. Ein weiterer Sechserschritt führt zu 28."
  },
  {
    "abschnitt": "mathematik-5-komma-zusatz",
    "art": "zahl",
    "bezug": "Die Probe für ein Hörspiel beginnt um 10.53 Uhr. Um 11.34 Uhr ist sie vorbei. Wie viele Minuten dauert sie?",
    "frage": "Ein Hörspiel dauert 1 Stunde und 8 Minuten. Wie viele Minuten sind das insgesamt?",
    "loesungen": [
      "68"
    ],
    "grund": "Eine Stunde hat 60 Minuten. Zähle die acht Minuten dazu."
  },
  {
    "abschnitt": "ma-6-mittelwert",
    "art": "zahl",
    "bezug": "Freiwilliger Zusatz. Fünf Wege sind 14, 6, 18, 9 und 8 km lang. Der kürzeste Weg wird um 5 km verlängert. Wie gross ist danach der Median, also der mittlere Wert der geordneten Liste?",
    "frage": "Ein Team erzielt in drei Spielen 7, 15 und 20 Punkte. Wie viele Punkte sind das im Mittel pro Spiel?",
    "loesungen": [
      "14"
    ],
    "grund": "Addiere die Punkte zu 42 und teile durch die drei Spiele. Der Mittelwert ist 14."
  },
  {
    "abschnitt": "mathematik-6-plaene-zusatz",
    "art": "zahl",
    "bezug": "Ein rechteckiger Spielplatz ist 12 m lang und 8 m breit. Drei Achtel seiner Fläche sind mit Sand bedeckt. Wie viele Quadratmeter sind ohne Sand?",
    "frage": "Auf einem Plan entspricht 1 cm einer Strecke von 4 m. Wie viele Meter misst ein Weg, der auf dem Plan 7 cm lang ist?",
    "loesungen": [
      "28"
    ],
    "grund": "Jeder der sieben Zentimeter steht für vier Meter. 7 mal 4 ergibt 28."
  },
  {
    "abschnitt": "ma-6-reihen",
    "art": "zahl",
    "bezug": "Es gibt nur grosse und kleine Marken. Zwei Teams sammeln gleich viele Marken. Rot hat 386 grosse und 627 kleine Marken. Blau hat 416 grosse Marken. Wie viele kleine Marken hat Blau?",
    "frage": "Eine Folge beginnt mit 250. In jedem Schritt kommen 125 dazu. Welche Zahl steht an sechster Stelle?",
    "loesungen": [
      "875"
    ],
    "grund": "Nach der Startzahl brauchst du fünf Schritte. 250 plus fünfmal 125 ergibt 875."
  },
  {
    "abschnitt": "ma-6-preise",
    "art": "zahl",
    "bezug": "5 gleich teure Eintritte kosten zusammen 65 Franken. Die Klasse kauft 14 Eintritte zum selben Stückpreis und bezahlt mit 200 Franken. Wie viele Franken erhält sie zurück?",
    "frage": "Ein Rucksack kostet 80 Franken. Du erhältst 25 Prozent Rabatt. Wie viele Franken bezahlst du?",
    "loesungen": [
      "60"
    ],
    "grund": "Ein Viertel von 80 sind 20. Ziehe den Rabatt von 80 Franken ab."
  },
  {
    "abschnitt": "deutsch-1-laute-zusatz",
    "art": "wort",
    "bezug": "Sag «Fisch» und «Feder». Die Wörter fangen gleich an. Welcher Buchstabe passt zum ersten Laut in beiden Wörtern?",
    "frage": "Hör den Anfang von «Sonne» und «Sand». Mit welchem Buchstaben beginnen beide Wörter?",
    "loesungen": [
      "S"
    ],
    "grund": "Beide Wörter beginnen mit S. Schreibe nur den ersten Buchstaben."
  },
  {
    "abschnitt": "deutsch-1-silben-v1",
    "art": "zahl",
    "bezug": "Sag «Lokomotive». Klatsche einmal für jede Silbe. Wie oft klatschst du?",
    "frage": "Klatsche das Wort «Banane» in Sprechsilben. Wie oft klatschst du?",
    "loesungen": [
      "3"
    ],
    "grund": "Ba, na, ne. Für jede der drei Silben klatschst du einmal."
  },
  {
    "abschnitt": "deutsch-2-nomen-zusatz",
    "art": "genau",
    "bezug": "Auf der Wiese steht ein Baum. Ein Jahr später sind es viele. Setze «Baum» in der Mehrzahl ein. «Auf der Wiese stehen jetzt viele …»",
    "frage": "Ein Kind hat einen Ball, vier Kinder haben vier … Schreib es mit grossem Anfang und ohne Punkt. Welches Nomen fehlt?",
    "loesungen": [
      "Bälle"
    ],
    "grund": "In der Mehrzahl wird das a zum ä. Das Nomen «Bälle» beginnt mit einem grossen B."
  },
  {
    "abschnitt": "deutsch-2-ablauf-v1",
    "art": "wort",
    "bezug": "«Bevor Nela die Suppe kocht, schält sie die Rüben.» Was macht Nela zuerst? Ergänze «Zuerst … Nela die Rüben.» mit einem Wort aus der Geschichte.",
    "frage": "«Lina nimmt ein Blatt, faltet es und malt einen Stern darauf.» Ergänze «Sie … es» mit dem Verb aus dem Text. Was tut sie direkt nach dem Nehmen?",
    "loesungen": [
      "faltet"
    ],
    "grund": "Die mittlere Handlung ist das Falten. Zu «sie» passt hier die Form «faltet»."
  },
  {
    "abschnitt": "deutsch-3-verb-v1",
    "art": "wort",
    "bezug": "Lies «Am Bach baut Lina ein kleines Floss.» Stell dir vor, mehrere Kinder tun das zusammen. Welches Wort aus dem ersten Satz ist das Verb und verändert dabei seine Form?",
    "frage": "«Wir lesen. Nino …» Welche Form von «lesen» gehört zu Nino im Präsens?",
    "loesungen": [
      "liest"
    ],
    "grund": "Bei einer einzelnen Person heisst es «Nino liest». Aus dem e wird ie."
  },
  {
    "abschnitt": "deutsch-3-perspektive-v1",
    "art": "wort",
    "bezug": "Ein kleiner Drache erzählt allein von sich. Er sagt «… puste heute zum ersten Mal Rauch aus meiner Nase.» Mit welchem persönlichen Fürwort beginnt sein Satz?",
    "frage": "«Lea und Jo, … seid dran!» Welches Fürwort setzt du ein, wenn du beide direkt ansprichst?",
    "loesungen": [
      "ihr"
    ],
    "grund": "Mit «ihr» sprichst du mehrere Personen an. Die Verbform «seid» passt dazu."
  },
  {
    "abschnitt": "deutsch-3-wortbau-v1",
    "art": "wort",
    "bezug": "Ein Kind hat eine «Taschenlampe» dabei. Welches Grundwort am Ende sagt dir, was für ein Gegenstand das ist?",
    "frage": "Ein Apfelkuchen ist eine Art Kuchen. Schreibe nur das Nomen ohne Artikel. Was ist das Grundwort in «Birnensaft»?",
    "loesungen": [
      "Saft"
    ],
    "grund": "Ein Birnensaft ist eine Art Saft. «Saft» ist das Grundwort am Ende."
  },
  {
    "abschnitt": "deutsch-4-hinweis-v1",
    "art": "wort",
    "bezug": "«Am Steg liegen ein gelbes und ein blaues Boot. Im blauen Boot steht ein Eimer. Am Ufer wartet Leo.» Welche Farbe hat laut Text das Boot mit dem Eimer?",
    "frage": "Die rote Tasse ist leer. In der weissen Tasse ist Tee. Die gelbe enthält Milch. Nenne die Grundform. Welche Farbe hat die Tasse mit Tee?",
    "loesungen": [
      "weiss"
    ],
    "grund": "Suche den Satz zum Tee. «Weisse» gehört zur Tasse, allein heisst die Farbe «weiss»."
  },
  {
    "abschnitt": "deutsch-4-zeit-v1",
    "art": "wort",
    "bezug": "«Es wurde dunkel. Ein Fuchs … lautlos über den Weg.» Setze «laufen» im Präteritum ein, damit beide Sätze in derselben Zeit stehen.",
    "frage": "Heute trinkt Lio Wasser. Gestern … er Saft. Welche Form von «trinken» passt im Präteritum?",
    "loesungen": [
      "trank"
    ],
    "grund": "In der einfachen Vergangenheit heisst es «er trank». Ein einzelnes Wort genügt."
  },
  {
    "abschnitt": "deutsch-5-fakten-zusatz",
    "art": "zahl",
    "bezug": "Eine Reporterin notiert «Im Park stehen sechs Bänke. Ich wünsche mir dort zehn Bänke. Meine Lieblingsbank ist die dritte am Weg.» Welche Anzahl kann sie durch Zählen vor Ort als Tatsache prüfen?",
    "frage": "«Auf der Wiese standen 12 Schafe. Vermutlich waren alle müde.» Welche Zahl kannst du direkt aus dem Bericht übernehmen?",
    "loesungen": [
      "12"
    ],
    "grund": "Die Zahl der Schafe steht fest im Satz. Die Müdigkeit ist nur eine Vermutung."
  },
  {
    "abschnitt": "deutsch-5-bezug-v1",
    "art": "genau",
    "bezug": "Schreibe «Wir warten weil der Bus Verspätung hat.» mit dem fehlenden Komma ab. Lass alle Wörter in dieser Reihenfolge stehen.",
    "frage": "Schreibe «Mia lacht weil das Spiel lustig ist» als ganzen Satz mit dem fehlenden Komma und dem Schlusspunkt. Wie lautet er?",
    "loesungen": [
      "Mia lacht, weil das Spiel lustig ist."
    ],
    "grund": "Das Komma trennt den Hauptsatz vom Grund mit «weil». Der Aussagesatz endet mit einem Punkt."
  },
  {
    "abschnitt": "deutsch-6-quellen-zusatz",
    "art": "wort",
    "bezug": "Im Probenplan vom Montag steht «Treffpunkt Aula». Am Mittwoch schreibt die Chorleitung «Korrektur für dieselbe Probe. Treffpunkt neu im Musikzimmer.» Auf einem undatierten Zettel steht «Hof». Welcher Treffpunkt gilt?",
    "frage": "Auf der alten Einladung steht «Saal». Die Korrektur von heute nennt die «Mediathek». Welchen Raum aus der Korrektur notierst du ohne Artikel?",
    "loesungen": [
      "Mediathek"
    ],
    "grund": "Die neuere Nachricht ersetzt den Raum der ersten Einladung. Es gilt «Mediathek»."
  },
  {
    "abschnitt": "deutsch-6-sicht-v1",
    "art": "wort",
    "bezug": "«Mira schaut dreimal zur Tür. Vermutlich erwartet sie Besuch.» Welches einzelne Wort zeigt ausdrücklich, dass der zweite Satz eine Vermutung ist?",
    "frage": "«Vielleicht hat die Katze die Spur hinterlassen.» Welches einzelne Wort zeigt eine Vermutung an?",
    "loesungen": [
      "Vielleicht"
    ],
    "grund": "«Vielleicht» lässt andere Erklärungen zu. Der Satz behauptet keine Gewissheit."
  },
  {
    "abschnitt": "englisch-3-farbe-v1",
    "art": "wort",
    "bezug": "Auf der Schatzkarte steht «Find the green box.» Welche Farbe suchst du? Nenne auf Deutsch die Farbe allein oder ergänze «die … Kiste».",
    "frage": "Ein Schal ist rot. Ergänze «Ich sehe die … Tasche» mit derselben Farbe. Welches einzelne Wort gehört in die Lücke?",
    "loesungen": [
      "rote"
    ],
    "grund": "Das Farbwort allein lautet «rot». Vor «Tasche» heisst es hier «die rote Tasche»."
  },
  {
    "abschnitt": "englisch-3-gruss-v1",
    "art": "wort",
    "bezug": "Um acht Uhr abends kommt dein Gast an. Wie sagst du «Guten Abend» auf Englisch? Beginne mit «Good».",
    "frage": "Um drei Uhr nachmittags begrüsst du deine Nachbarin auf Englisch. Wie lautet der ganze Gruss mit «Good» und dem Wort für Nachmittag?",
    "loesungen": [
      "Good afternoon"
    ],
    "grund": "«Afternoon» heisst Nachmittag. Um drei Uhr passt der Gruss «Good afternoon»."
  },
  {
    "abschnitt": "englisch-4-zahl-v1",
    "art": "zahl",
    "bezug": "Beim Basteln bittet die Gruppe um Material. «We need sixteen stickers and six cards.» Wie viele Aufkleber braucht die Gruppe? «Stickers» sind Aufkleber.",
    "frage": "Im Tierpark steht «We have twelve penguins and two seals.» «Penguins» sind Pinguine. Welche Zahl trägst du für die Pinguine in Ziffern ein?",
    "loesungen": [
      "12"
    ],
    "grund": "Vor «penguins» steht «twelve». Das sind 12 Pinguine. Die 2 gehört zu den Robben."
  },
  {
    "abschnitt": "englisch-4-lage-v1",
    "art": "wort",
    "bezug": "Eine Nachricht lautet «The key is behind the clock.» Ergänze den Ort auf Deutsch. «Der Schlüssel liegt … der Uhr.»",
    "frage": "Du liest «The ducks are on the bridge.» Ergänze «Die Enten sind … der Brücke.» Welches deutsche Wort fehlt?",
    "loesungen": [
      "auf"
    ],
    "grund": "«On the bridge» heisst «auf der Brücke». Das Wort «der» steht schon im Satz."
  },
  {
    "abschnitt": "englisch-5-help-zusatz",
    "art": "wort",
    "bezug": "Auf dem Plan zeigt dein erster Pfeil nach oben. Die Anweisung lautet «Go straight to the tree, then turn left.» In welche Richtung auf dem Blatt zeichnest du den Pfeil direkt nach dem Baum?",
    "frage": "Im Labyrinth liest du «At the crossing, go straight ahead.» Nenne die Richtung mit einem deutschen Wort. Wohin gehst du an der Kreuzung?",
    "loesungen": [
      "geradeaus"
    ],
    "grund": "«Straight ahead» heisst «geradeaus». Du gehst in derselben Richtung weiter."
  },
  {
    "abschnitt": "englisch-5-days-zusatz",
    "art": "wort",
    "bezug": "Ein Programm meldet «Choir on Wednesday at half past six in the evening.» Du hast 18.30 Uhr schon notiert. Welchen Wochentag trägst du auf Deutsch dazu ein?",
    "frage": "Die Bibliothek meldet «Return the comic on Friday.» Welchen deutschen Wochentag notierst du für die Rückgabe des Hefts?",
    "loesungen": [
      "Freitag"
    ],
    "grund": "«Friday» ist der Freitag. Der Name des Tages allein genügt."
  },
  {
    "abschnitt": "englisch-6-ausnahme-v1",
    "art": "wort",
    "bezug": "«The library closes at five every school day except Friday. On Friday it closes at three.» An welchem Schultag gilt die allgemeine Schliesszeit nicht? Antworte auf Deutsch.",
    "frage": "«We feed the fish at eight every day except Sunday. On Sunday we feed them at ten.» Nenne nur den deutschen Wochentag. An welchem Tag gilt die Ausnahme?",
    "loesungen": [
      "Sonntag"
    ],
    "grund": "«Except Sunday» bedeutet «ausser am Sonntag». Dann bekommen die Fische ihr Futter um zehn."
  },
  {
    "abschnitt": "englisch-6-zeitfolge-v1",
    "art": "wort",
    "bezug": "«Before we opened the box, we washed our hands. Then we painted the lid.» Welche Handlung kam zuerst? Schreibe das englische Verb dieser Handlung in der Form aus dem Text ab.",
    "frage": "«We danced after we sang a song.» Schreibe ein englisches Verb genau wie im Satz ab. Welches Verb nennt die Handlung, die zeitlich zuerst geschah?",
    "loesungen": [
      "sang"
    ],
    "grund": "«After» heisst «nachdem». Zuerst sangen wir ein Lied, danach tanzten wir. Im Text steht «sang»."
  },
  {
    "abschnitt": "franzoesisch-3-gruss-v1",
    "art": "wort",
    "bezug": "Im Fotoalbum zeigt Lou auf ein Mädchen. «Voici ma sœur.» Wie ist das Mädchen mit Lou verwandt? Ergänze auf Deutsch «Das ist Lous …»",
    "frage": "Zoé zeigt auf einen Mann und sagt «C’est mon oncle.» Ergänze «Das ist Zoés …» mit einem deutschen Wort. Welches passt?",
    "loesungen": [
      "Onkel"
    ],
    "grund": "«Mon oncle» heisst «mein Onkel». Nach «Zoés» brauchst du nur das Wort «Onkel»."
  },
  {
    "abschnitt": "franzoesisch-3-animaux-zusatz",
    "art": "wort",
    "bezug": "Dein Malauftrag heisst «Dessine un chat blanc.» «Dessine» heisst zeichne, «blanc» heisst weiss. Welches Tier soll auf dein Blatt?",
    "frage": "Im Zoo steht «un éléphant gris». «Gris» heisst grau. Wie heisst das Tier auf Deutsch in der Einzahl ohne Farbe?",
    "loesungen": [
      "Elefant"
    ],
    "grund": "«Éléphant» ist der Elefant. «Gris» beschreibt nur die Farbe."
  },
  {
    "abschnitt": "franzoesisch-4-gout-zusatz",
    "art": "wort",
    "bezug": "Am Fruchtstand sagt Noé «J’aime les pommes, mais je n’aime pas les bananes.» «Mais» heisst aber. Welches Obst mag Noé laut diesem Satz?",
    "frage": "Lina sagt «Je n’aime pas les fraises, mais j’aime les poires.» «Mais» heisst aber. Mit welchem deutschen Wort nennst du die Frucht, die Lina mag?",
    "loesungen": [
      "Birne",
      "Birnen"
    ],
    "grund": "«J’aime les poires» bedeutet «Ich mag Birnen». Die Erdbeeren mag Lina nicht."
  },
  {
    "abschnitt": "franzoesisch-4-ecole-zusatz",
    "art": "wort",
    "bezug": "Die Klasse hört «Prends ton crayon, puis ouvre ton cahier.» «Puis» heisst dann. Welchen Gegenstand nimmst du zuerst? Schreibe den französischen Namen aus dem Auftrag ab.",
    "frage": "Du hörst «Ferme ton sac, puis prends ta veste.» «Puis» heisst dann. Welches französische Nomen ohne Begleiter nennt den Gegenstand, den du schliesst?",
    "loesungen": [
      "sac"
    ],
    "grund": "«Ferme ton sac» heisst «Schliess deine Tasche». Das Nomen ist «sac». «Ton» heisst hier «deine»."
  },
  {
    "abschnitt": "franzoesisch-4-semaine-zusatz",
    "art": "wort",
    "bezug": "Auf einer Karte steht «novembre», auf einer anderen «février». Welcher dieser Monate liegt im selben Kalenderjahr früher?",
    "frage": "Zwei Ausflüge finden im selben Jahr statt, einer im «mois d’octobre» und einer im «mois de mars». Wie heisst der frühere Monat auf Deutsch?",
    "loesungen": [
      "März",
      "Maerz"
    ],
    "grund": "«Mars» ist der März, «octobre» der Oktober. Der dritte Monat liegt vor dem zehnten."
  },
  {
    "abschnitt": "franzoesisch-5-menge-v1",
    "art": "zahl",
    "bezug": "Am Kiosk steht «Il reste dix-sept cartes et sept enveloppes.» «Il reste» bedeutet hier «es sind noch da». Wie viele Karten gibt es noch? «Enveloppes» sind Umschläge.",
    "frage": "Im Schulgarten zählt die Klasse «quatorze tomates et quatre concombres». «Tomates» sind Tomaten. Welche Zahl schreibst du für die Tomaten in Ziffern auf?",
    "loesungen": [
      "14"
    ],
    "grund": "«Quatorze» vor «tomates» bedeutet 14. Die 4 gehört zu den Gurken."
  },
  {
    "abschnitt": "franzoesisch-5-ville-zusatz",
    "art": "wort",
    "bezug": "«Va tout droit. Après la poste, tourne à droite.» «La poste» ist die Post. Du gehst zuerst geradeaus. Ergänze auf Deutsch «Nach der Post biege ich nach … ab.»",
    "frage": "Beim Drachensteigen ruft Jules «Regarde en haut !» Der Drache fliegt über deinem Kopf. Welches deutsche Wort fehlt in «Schau nach …»?",
    "loesungen": [
      "oben"
    ],
    "grund": "«En haut» heisst hier «nach oben». In der Lücke hinter «nach» fehlt nur «oben»."
  },
  {
    "abschnitt": "franzoesisch-6-verneinung-v1",
    "art": "wort",
    "bezug": "Im Sportchat steht «Nous ne jouons pas samedi. Nous jouons dimanche matin.» An welchem Wochentag findet das Spiel laut Nachricht statt?",
    "frage": "«Le train ne part pas lundi. Il part mardi à huit heures.» Nenne nur den deutschen Wochentag. Wann fährt der Zug ab?",
    "loesungen": [
      "Dienstag"
    ],
    "grund": "«Ne … pas» verneint die Abfahrt am Montag. «Il part mardi» sagt, dass der Zug am Dienstag fährt."
  },
  {
    "abschnitt": "franzoesisch-6-meteo-zusatz",
    "art": "wort",
    "bezug": "«Je ferme la fenêtre parce qu’il neige.» «Je ferme la fenêtre» bedeutet «Ich schliesse das Fenster». Ergänze den genannten Grund auf Deutsch «Ich schliesse das Fenster, weil es …»",
    "frage": "«Le chien se cache parce qu’il tonne.» «Le chien se cache» bedeutet «Der Hund versteckt sich». Welches deutsche Verb fehlt in «Der Hund versteckt sich, weil es …»?",
    "loesungen": [
      "donnert"
    ],
    "grund": "«Il tonne» heisst «es donnert». «Es» steht schon im Satz, also fehlt nur das Verb «donnert»."
  },
  {
    "abschnitt": "nmg-1-sinn-v1",
    "art": "wort",
    "bezug": "Auf dem Bild sitzt ein Käfer auf dem Ast. Die Biene sitzt auf dem Blatt. Auf dem Ast ist auch eine Raupe. Welches andere Tier sitzt beim Käfer auf dem Ast?",
    "frage": "Im Stall schlafen ein Schaf und ein Esel. Die Ente schwimmt im Teich. Wie heisst das Tier, das beim Schaf schläft?",
    "loesungen": [
      "Esel",
      "der Esel",
      "ein Esel"
    ],
    "grund": "Der Esel schläft mit dem Schaf im Stall. Die Ente ist im Teich."
  },
  {
    "abschnitt": "nmg-1-pflanze-v1",
    "art": "wort",
    "bezug": "Am Morgen steht der Klee gerade. Am Mittag hängt er. Am Abend steht er wieder gerade. Wann hängt der Klee?",
    "frage": "Am Morgen liegt Nebel über dem See. Am Abend ist die Luft klar. Schreib die Tageszeit ohne «am». Wann siehst du Nebel?",
    "loesungen": [
      "Morgen"
    ],
    "grund": "Suche den Satz mit «Nebel». Dort steht «am Morgen». Das Wort für die Tageszeit ist «Morgen»."
  },
  {
    "abschnitt": "nmg-2-wasser-v1",
    "art": "zahl",
    "bezug": "Ein Windrad steht um 7 Uhr still. Um 8 und um 9 Uhr dreht es sich. Um 10 Uhr steht es still. Um wie viel Uhr siehst du es zum ersten Mal drehen?",
    "frage": "Um 10 Uhr ist der Teich leer. Um 11 und um 12 Uhr schwimmen Enten darin. Um wie viel Uhr siehst du zum ersten Mal Enten?",
    "loesungen": [
      "11"
    ],
    "grund": "Um 10 Uhr sind noch keine Enten da. Um 11 Uhr siehst du sie schon. Schreib nur 11."
  },
  {
    "abschnitt": "nmg-2-karte-v1",
    "art": "wort",
    "bezug": "Auf dem Plan gehst du von der Post an der Schule, am Brunnen und am Laden vorbei zum Bahnhof. Auf demselben Weg gehst du zurück. Woran kommst du nach dem Laden als Nächstes vorbei?",
    "frage": "Du gehst vom Haus über den Steg am Kiosk vorbei zum Hafen. Dann gehst du denselben Weg zurück. Wie heisst der erste Ort nach dem Hafen?",
    "loesungen": [
      "Kiosk",
      "der Kiosk",
      "am Kiosk"
    ],
    "grund": "Lies die Orte von hinten. Vom Hafen geht es zuerst zum Kiosk und erst dann zum Steg."
  },
  {
    "abschnitt": "nmg-3-schatten-v1",
    "art": "zahl",
    "bezug": "Auf einem Foto ist der Schatten eines Turms 14 cm lang. Auf einem zweiten Foto im gleichen Massstab ist er 8 cm lang. Um wie viele Zentimeter ist der abgebildete Schatten kürzer geworden?",
    "frage": "Eine Schneedecke ist am Montag 32 cm hoch. Am Freitag sind es nur noch 19 cm. Um wie viele Zentimeter hat ihre Höhe abgenommen?",
    "loesungen": [
      "13"
    ],
    "grund": "Von 19 bis 32 fehlen 13. Die Schneedecke ist um 13 cm niedriger. Ins Feld kommt nur 13."
  },
  {
    "abschnitt": "nmg-3-beruf-v1",
    "art": "wort",
    "bezug": "Die Försterin liefert Stämme an das Sägewerk. Es macht daraus Bretter. Die Schreinerin baut aus diesen Brettern eine Bank. Was erhält die Schreinerin vom Sägewerk?",
    "frage": "Die Ziegelei liefert Ziegelsteine an die Maurerin. Die Maurerin baut damit eine Mauer. Welches Wort aus dem Text nennt das gelieferte Material in der Mehrzahl?",
    "loesungen": [
      "Ziegelsteine"
    ],
    "grund": "Ein einzelner Stein heisst Ziegelstein. Die Maurerin erhält mehrere Ziegelsteine."
  },
  {
    "abschnitt": "nmg-3-zeit-v1",
    "art": "zahl",
    "bezug": "Auf einer Zeichnung von 1930 hat der Marktplatz einen Brunnen. Ein Foto von 1970 zeigt dort einen Kiosk. 2020 ist dort ein Baum abgebildet. Aus welchem Jahr stammt das Bild mit dem Kiosk?",
    "frage": "Ein Bild von 1896 zeigt eine Fähre auf dem Fluss. Auf dem Bild von 1912 steht dort eine Brücke. Aus welchem Jahr stammt das Bild mit der Fähre?",
    "loesungen": [
      "1896"
    ],
    "grund": "Die Fähre ist auf dem ersten Bild zu sehen. Zu diesem Bild gehört die Jahreszahl 1896."
  },
  {
    "abschnitt": "nmg-4-vergleich-v2",
    "art": "wort",
    "bezug": "Die Klasse vergleicht, ob ein Papierflieger mit längeren Flügeln weiter fliegt. Papiersorte, Flügelbreite und Art des Starts sollen gleich bleiben. Welche Länge soll beim Bau verschieden sein?",
    "frage": "Lina prüft, ob ein längeres Rohr den Ton verändert. Material und Durchmesser bleiben gleich. Welche Länge verändert sie?",
    "loesungen": [
      "Rohrlänge",
      "Rohrlaenge",
      "Länge des Rohrs",
      "Länge des Rohres",
      "die Länge des Rohrs",
      "die Länge des Rohres",
      "die Rohrlänge",
      "Laenge des Rohrs",
      "Laenge des Rohres"
    ],
    "grund": "Lina wählt verschieden lange Rohre. Sie verändert die Rohrlänge und vergleicht danach die Töne."
  },
  {
    "abschnitt": "nmg-4-richtung-v1",
    "art": "wort",
    "bezug": "Auf dem Plan ist Norden oben. Vom Museum geht der Weg zwei Felder nach links und drei nach oben bis zum Markt. In welche Himmelsrichtung gehst du auf demselben Weg vom Markt aus zuerst zurück?",
    "frage": "Auf dem Plan ist Norden oben. Du gehst zum Hof zuerst nach oben und zuletzt nach rechts. In welche Himmelsrichtung geht der erste Schritt auf demselben Weg zurück?",
    "loesungen": [
      "Westen",
      "West",
      "nach Westen",
      "westwärts",
      "westwaerts"
    ],
    "grund": "Der letzte Schritt zum Hof ging nach rechts. Zurück geht es zuerst nach links. Auf diesem Plan ist das Westen."
  },
  {
    "abschnitt": "nmg-4-gemeinde-v1",
    "art": "wort",
    "bezug": "Am Mittwoch organisiert die Bibliothek eine Lesung in der Halle. Dort tagt am Donnerstag die Feuerwehr. Am Freitag turnt der Turnverein. Wen fragst du nach der erwarteten Gästezahl für die Lesung?",
    "frage": "Der Chor singt am Schulfest. Der Schülerrat plant das Fest und verschickt die Einladungen. Welche Gruppe aus dem Text fragst du zur Gästeliste?",
    "loesungen": [
      "Schülerrat",
      "Schuelerrat",
      "der Schülerrat",
      "den Schülerrat"
    ],
    "grund": "Der Schülerrat lädt die Gäste ein. Der Chor tritt am Fest auf."
  },
  {
    "abschnitt": "nmg-5-quellen-v1",
    "art": "zahl",
    "bezug": "Ein vollständiges Verzeichnis von 1985 nennt zwölf Obstgärten im Dorf. 2015 nennt ein vollständiges Verzeichnis für dasselbe Gebiet sieben. Wie viele Obstgärten weniger sind im zweiten Verzeichnis aufgeführt?",
    "frage": "Die Liste aller Läden im Quartier nennt 1995 insgesamt 43 Läden. Im gleichen Gebiet zählt die Liste von 2025 noch 27. Wie viele Läden weniger sind es?",
    "loesungen": [
      "16"
    ],
    "grund": "Ziehe die spätere Anzahl von der früheren ab. 43 minus 27 ergibt 16. Die Abnahme beträgt 16 Läden."
  },
  {
    "abschnitt": "nmg-5-versuch-v1",
    "art": "wort",
    "bezug": "Ein Kind vermutet, im Schatten sei es mittags immer kühler als in der Sonne. Messwerte in Grad, jeweils Schatten und Sonne. Montag 18 und 22, Dienstag 20 und 20, Mittwoch 19 und 23. Welcher Tag widerlegt die Vermutung?",
    "frage": "«In jeder Pause fahren mehr als zehn Velos vorbei.» Du zählst pro Pause 14 am Mo, 10 am Do und 12 am Fr. Welcher ausgeschriebene Wochentag widerlegt die Aussage?",
    "loesungen": [
      "Donnerstag"
    ],
    "grund": "Genau zehn ist nicht mehr als zehn. Nur am Do zählst du genau zehn. Do steht für Donnerstag."
  },
  {
    "abschnitt": "nmg-5-arbeit-v1",
    "art": "zahl",
    "bezug": "Für einen Korb erhält ein Marktstand 48 Franken. Er zahlt der Flechterin davon 31 Franken. Sie gibt 9 Franken für Weidenruten aus. Wie viele Franken bleiben der Flechterin vor weiteren Kosten?",
    "frage": "Der Hofladen verkauft einen Schal für 65 Franken. Die Weberin bekommt davon 44 Franken und bezahlt 17 Franken für Garn. Wie viele Franken bleiben ihr vor weiteren Kosten?",
    "loesungen": [
      "27"
    ],
    "grund": "Rechne mit dem Anteil der Weberin. Von 44 Franken gehen 17 Franken für Garn weg. Ihr bleiben 27 Franken."
  },
  {
    "abschnitt": "nmg-6-versuchgrenze-v1",
    "art": "zahl",
    "bezug": "Kinder zählen Nester. Pro Baum schauen sie gleich lange. Die Lindenallee hat 24 Nester auf 8 Bäumen, die Ahornallee 30 Nester auf 15 Bäumen. Wie viele Nester mehr pro Baum hat die Lindenallee im Mittel?",
    "frage": "Im Park A zählt ihr 45 Zapfen an 5 Bäumen, im Park B 40 Zapfen an 8 Bäumen. Wie viele Zapfen mehr pro Baum sind es im Park A im Mittel?",
    "loesungen": [
      "4"
    ],
    "grund": "Im Park A sind es 45 geteilt durch 5, also 9 pro Baum. Im Park B sind es 40 geteilt durch 8, also 5. Der Unterschied ist 4."
  },
  {
    "abschnitt": "nmg-6-mitreden-v1",
    "art": "zahl",
    "bezug": "Die Band möchte von 16 bis 20 Uhr im Hof proben. Ab 18 Uhr wünschen die Nachbarn Ruhe. Die Band wechselt dann in den schalldichten Saal. Wie viele Stunden dauert der Teil im Saal?",
    "frage": "Das Quartierfest dauert von 14 bis 21 Uhr. Ab 18 Uhr ist der Platz für die Anwohner frei. Das Fest geht im Saal weiter. Wie viele Stunden feiert ihr im Saal?",
    "loesungen": [
      "3"
    ],
    "grund": "Der Teil im Saal beginnt um 18 Uhr und endet um 21 Uhr. Von 18 bis 21 Uhr vergehen drei Stunden."
  },
  {
    "abschnitt": "informatik-1-muster-v2",
    "art": "wort",
    "bezug": "Auf ein Band soll immer «rot, blau» kommen. Du liest «rot, blau, blau, blau». Welche Farbe muss an die dritte Stelle?",
    "frage": "Die Lichter wiederholen eine Gruppe aus drei Lichtern. Weiss, weiss, grün, weiss, weiss, … Welche Farbe kommt jetzt?",
    "loesungen": [
      "grün",
      "gruen"
    ],
    "grund": "Die Gruppe besteht aus zwei weissen und einem grünen Licht. Nach zweimal Weiss kommt Grün."
  },
  {
    "abschnitt": "informatik-1-sortieren-v1",
    "art": "wort",
    "bezug": "Alle Dinge mit einem Loch kommen in die rote Dose. Ein Ring hat ein Loch. Eine Kugel hat keins. Was kommt in die rote Dose?",
    "frage": "Auf dem Tisch liegen ein Würfel und ein Tuch. Du suchst das Ding mit acht Ecken. Wie heisst es?",
    "loesungen": [
      "Würfel",
      "Wuerfel",
      "der Würfel",
      "der Wuerfel"
    ],
    "grund": "Der Würfel hat oben vier und unten vier Ecken. Vier und vier sind acht."
  },
  {
    "abschnitt": "informatik-1-vertiefung-ton-v1",
    "art": "wort",
    "bezug": "Ein Lied läuft. Die Taste mit dem Mond hält es an. Die Taste mit der Sonne spielt es weiter. Du drückst Mond und dann Sonne. Was passiert mit dem Lied? Das Lied … weiter.",
    "frage": "«Die Maus piepst beim Start. Dann flitzt sie los.» Ergänze «Beim Start … die Maus.» Welches Wort aus dem Text fehlt?",
    "loesungen": [
      "piepst"
    ],
    "grund": "Vor dem Losflitzen macht die Maus ein Geräusch. Im Text heisst es «piepst»."
  },
  {
    "abschnitt": "informatik-2-medium-v1",
    "art": "wort",
    "bezug": "Auf dem Plakat trägt ein gezeichneter Elefant einen gelben Hut. Darunter steht «Rot gefällt mir am besten!». Welche Farbe hat die Kopfbedeckung im Bild?",
    "frage": "Du siehst die Zeichen A, B, C. A steht für Pink, B für Grün und C für Blau. Welche Farbe zeigt das letzte Zeichen?",
    "loesungen": [
      "blau"
    ],
    "grund": "Das letzte Zeichen ist C. In der Liste steht bei C die Farbe Blau."
  },
  {
    "abschnitt": "informatik-2-zeichen-v1",
    "art": "zahl",
    "bezug": "Ein Fisch im Spiel schwimmt bei jeder Welle zwei Felder nach rechts. Bei jeder Muschel bleibt er stehen. Auf der Karte steht «Welle, Muschel, Welle, Welle». Wie viele Felder schwimmt er insgesamt?",
    "frage": "Der Code hat dreimal die Gruppe «A B C». Wie viele einzelne Buchstaben hat der ganze Code?",
    "loesungen": [
      "9"
    ],
    "grund": "In jeder Gruppe sind drei Buchstaben. Drei Gruppen mit je drei Buchstaben ergeben neun."
  },
  {
    "abschnitt": "informatik-3-schleife-v1",
    "art": "zahl",
    "bezug": "Eine Bildmaschine zeichnet in jeder Runde zwei Boote und drei Segel. Sie führt genau vier ganze Runden aus. Wie viele Segel sind danach auf dem vorher leeren Blatt?",
    "frage": "Der Roboter macht dreimal nacheinander zwei Schritte und eine Drehung. Wie viele Schritte macht er insgesamt?",
    "loesungen": [
      "6"
    ],
    "grund": "Zähle nur die Schritte. Dreimal zwei sind sechs. Die Drehungen sind eigene Befehle."
  },
  {
    "abschnitt": "informatik-3-quelle-v2",
    "art": "wort",
    "bezug": "Im Klassenchat schreibt Nino «Die Bibliothek meldet, dass sie morgen früher schliesst». Lara liest die Nachricht vor. Wer hat laut Nino die frühere Schliessung gemeldet?",
    "frage": "Lara liest im Brief des Hallenbads, dass das Bad heute früher schliesst. Sie erzählt es der Klasse. Von welcher Stelle stammt die Nachricht laut Text?",
    "loesungen": [
      "Hallenbad",
      "vom Hallenbad",
      "das Hallenbad",
      "Brief des Hallenbads",
      "der Brief des Hallenbads"
    ],
    "grund": "Lara erzählt die Nachricht weiter. Der Brief kommt vom Hallenbad."
  },
  {
    "abschnitt": "informatik-4-pixel-v2",
    "art": "genau",
    "bezug": "Eine Lampe ist bei 1 an und bei 0 aus. Von links nach rechts stehen vier Lampen in einer Reihe. Nur die zweite und die letzte sollen leuchten. Wie lautet der Code?",
    "frage": "Ein Licht ist aus, an, an, aus. Für «aus» tippst du 0 und für «an» 1. Wie lauten alle vier Ziffern ohne Leerstellen?",
    "loesungen": [
      "0110"
    ],
    "grund": "Die erste und letzte Stelle sind aus. Dazwischen stehen zwei Einsen. Die erste Null gehört zum Code."
  },
  {
    "abschnitt": "informatik-4-verzweigung-v1",
    "art": "wort",
    "bezug": "Bei weniger als 20 Punkten zeigt eine Anzeige einen Kreis. Sonst zeigt sie ein Dreieck. Ein Spielstand von 17 Punkten steigt um 3 Punkte. Welches Zeichen erscheint jetzt?",
    "frage": "Ein Zeichenprogramm fügt einem Fünfeck eine weitere Ecke hinzu. Wie heisst die Form mit der neuen Anzahl Ecken?",
    "loesungen": [
      "Sechseck",
      "Hexagon",
      "ein Sechseck"
    ],
    "grund": "Aus fünf Ecken werden sechs. Eine Form mit sechs Ecken heisst Sechseck."
  },
  {
    "abschnitt": "informatik-4-daten-v1",
    "art": "wort",
    "bezug": "Im Projekt steht txt für Text, jpg für Foto und wav für Ton. Im Ordner liegen Wald.jpg, Wald.wav und Wald.txt. Du suchst die geschriebene Beschreibung des Waldes. Wie heisst die Datei?",
    "frage": "Im Ordner liegen «See.jpg» und «See.mp3». Schreibe den ganzen Dateinamen mit Punkt. Welche Datei hörst du an?",
    "loesungen": [
      "See.mp3"
    ],
    "grund": "Die Endung mp3 bezeichnet hier die Tondatei. Zum Namen gehören «See», der Punkt und die Endung."
  },
  {
    "abschnitt": "informatik-5-testfall-v1",
    "art": "zahl",
    "bezug": "Zwei Programme starten mit 3. Beide zählen im ersten Schritt 2 dazu. Dann verdreifacht A den Wert, B zählt 10 dazu. Im dritten Schritt zieht A 1 ab und B 2. Nach welchem Schritt sind die Werte erstmals verschieden?",
    "frage": "Die Spielfigur soll in jedem Schritt um 2 weitergehen. Ab Start 0 zeigt sie 2, 4, 6, 9, 11 an. Bei welcher Schrittnummer stimmt das Ergebnis erstmals nicht?",
    "loesungen": [
      "4"
    ],
    "grund": "Nach 6 müsste 8 kommen. Die 9 steht an vierter Stelle und ist die erste Abweichung."
  },
  {
    "abschnitt": "informatik-5-beleg-v1",
    "art": "zahl",
    "bezug": "Der vollständige Wochenbericht eines Veloverleihs nennt 37 Ausleihen am Montag, 26 am Dienstag und zusammen 49 an den übrigen Tagen. Die Schlagzeile behauptet 120 Ausleihen. Wie viele Ausleihen belegt der Bericht insgesamt?",
    "frage": "Eine Seite hatte 93 Aufrufe. 26 davon kamen vom selben Testgerät. Wie viele Aufrufe bleiben, wenn du diese Testaufrufe weglässt?",
    "loesungen": [
      "67"
    ],
    "grund": "93 minus 26 ergibt 67. Die Zahl zählt Aufrufe und sagt nichts über die Zahl der Personen aus."
  },
  {
    "abschnitt": "informatik-6-ausschnitt-v1",
    "art": "zahl",
    "bezug": "Zum Fest kommen 320 Gäste. Nur am Bücherstand wird gefragt, wer ein eigenes Buch dabei hat. 27 Gäste sagen Ja und 18 Nein. Sonst antwortet niemand. Für wie viele Gäste liegt eine Antwort vor?",
    "frage": "Ein Diagramm zeigt für Mai 82 Ausleihen und für Juni 59. Die Achse beginnt bei 50. Wie viele Ausleihen mehr waren es im Mai?",
    "loesungen": [
      "23"
    ],
    "grund": "Nimm die beiden Werte. 82 minus 59 ergibt 23. Der Beginn der Achse ändert den Unterschied nicht."
  },
  {
    "abschnitt": "informatik-6-bedingung-v1",
    "art": "zahl",
    "bezug": "Zwei Programme prüfen ganze Zahlen. A lässt alle Zahlen ab 14 bis und mit 22 durch. B lässt alle Zahlen über 13 und unter 22 durch. Welche einzige ganze Zahl lässt nur A durch?",
    "frage": "Wenn die Eingabe grösser als 20 ist, addiere 5. Sonst verdopple sie. Welche Zahl kommt bei der Eingabe 20 heraus?",
    "loesungen": [
      "40"
    ],
    "grund": "Genau 20 ist nicht grösser als 20. Darum gilt der zweite Befehl und 20 wird verdoppelt."
  },
  {
    "abschnitt": "informatik-6-schleifen-v1",
    "art": "genau",
    "bezug": "Ein Programm startet mit der Zeichenfolge KA. In jeder Runde setzt es R vorne an, zeigt den Text an und hängt erst danach U hinten an. Was zeigt es in der dritten Runde an?",
    "frage": "Ein Programm schreibt zweimal die Folge «LA», danach einmal «Z». Welche Grossbuchstaben stehen am Ende ohne Abstände da?",
    "loesungen": [
      "LALAZ"
    ],
    "grund": "Zweimal «LA» ergibt «LALA». Das einmalige «Z» kommt ganz am Schluss."
  },
  {
    "abschnitt": "bne-1-reden-v1",
    "art": "wort",
    "bezug": "Kim, Ali und Lou planen ein Spiel. Lou will Fangen spielen. Kim möchte sich verstecken. Von wem fehlt noch ein Wunsch?",
    "frage": "Mira hört zu. Sami erzählt von seinem Hund. Schreibe nur den Namen. Wer spricht gerade?",
    "loesungen": [
      "Sami"
    ],
    "grund": "Sami erzählt und Mira hört zu. Gefragt ist der Name des Kindes, das spricht."
  },
  {
    "abschnitt": "bne-1-nochmal-v1",
    "art": "wort",
    "bezug": "Für ein Bild suchst du einen leeren Rahmen. Im roten Rahmen ist ein Foto. Im grünen ist nichts. Im blauen steckt ein Brief. Welche Farbe hat der leere Rahmen?",
    "frage": "Ein Band ist violett. Das andere Band ist rosa. Nur das rosa Band ist frei. Welche Farbe hat das freie Band?",
    "loesungen": [
      "rosa"
    ],
    "grund": "Lies den Satz mit «frei». Das einzelne Farbwort genügt. Es heisst «rosa»."
  },
  {
    "abschnitt": "bne-2-wunsch-v1",
    "art": "wort",
    "bezug": "Mia sagt «Ich möchte trommeln». Noé sagt «Ich möchte tanzen». In der Notiz fehlt noch ein Wort. «Mia möchte trommeln und Noé möchte …» Welches Wort hat Noé gesagt?",
    "frage": "«Ich möchte zeichnen», sagt Pia. «Ich möchte lesen», sagt Tim. Ergänze «Tim möchte …». Welches Wort fehlt?",
    "loesungen": [
      "lesen"
    ],
    "grund": "Tim spricht vom Lesen. Nach «möchte» brauchst du die Grundform «lesen»."
  },
  {
    "abschnitt": "bne-2-tausch-v1",
    "art": "zahl",
    "bezug": "Vor der Pause weben zwei Kinder gleichzeitig. Nach der Pause webt ein anderes Kind allein. Jedes braucht beim Weben einen Rahmen. Wie viele Rahmen reichen gerade aus, wenn die Kinder sie weitergeben?",
    "frage": "Sechs Kinder haben je ein Buch. Zwei Kinder behalten ihres. Die anderen tauschen alle ihr Buch. Wie viele Kinder tauschen?",
    "loesungen": [
      "4"
    ],
    "grund": "Von den sechs Kindern behalten zwei ihr Buch. Sechs minus zwei ergibt vier."
  },
  {
    "abschnitt": "bne-3-verpackung-v1",
    "art": "wort",
    "bezug": "Am Montag liegen morgens 32 Hefte zum Mitnehmen bereit, abends sind 9 übrig. Am Dienstag sind es morgens 28 und abends 3. Es kommt tagsüber nichts dazu. An welchem Tag werden mehr Hefte mitgenommen?",
    "frage": "Am Mi landen 8 Schalen im Abfall, am Do nur 4. Schreibe den ganzen Wochentag. An welchem Tag sind es weniger?",
    "loesungen": [
      "Donnerstag"
    ],
    "grund": "Vier ist kleiner als acht. Bei vier steht Do. Ausgeschrieben heisst das Donnerstag."
  },
  {
    "abschnitt": "bne-3-platz-v1",
    "art": "wort",
    "bezug": "Auf dem Plakat steht «Unser Hof hat sieben Bänke und den schönsten Brunnen». Welche Dinge müsstest du zählen, um die Zahl auf dem Plakat zu prüfen?",
    "frage": "Aus einem Beet werden drei … Wie lautet die Mehrzahl von «Beet»?",
    "loesungen": [
      "Beete"
    ],
    "grund": "Hänge an «Beet» ein e an. Für mehrere heisst es «Beete»."
  },
  {
    "abschnitt": "bne-4-nachfragen-zusatz",
    "art": "wort",
    "bezug": "Für eine Lesung braucht es einen Raum mit Vorhang und mindestens 18 Plätzen. Eiche hat 20 Plätze ohne Vorhang, Ahorn 17 mit Vorhang und Linde 18 mit Vorhang. Welcher Raum passt?",
    "frage": "Zwei Gruppen treffen sich in den Räumen «Regen» und «Sonne». Die Reparaturgruppe ist in «Sonne». Wie heisst ihr Raum?",
    "loesungen": [
      "Sonne"
    ],
    "grund": "Suche im zweiten Satz den Namen hinter «in». Dort steht «Sonne»."
  },
  {
    "abschnitt": "bne-4-wege-v1",
    "art": "wort",
    "bezug": "Von September bis und mit Januar soll jeden Monat die Zahl der Fahrgäste im Schulbus erfasst werden. Die Liste enthält Einträge für September, Oktober, Dezember und Januar. Für welchen Monat fehlt der Eintrag?",
    "frage": "Die Velobörse ist am 12.04. und das Fest am 09.05. Wie heisst der Monat der Velobörse ausgeschrieben?",
    "loesungen": [
      "April"
    ],
    "grund": "Die 04 steht für den vierten Monat. Das ist der April."
  },
  {
    "abschnitt": "bne-4-reparatur-v1",
    "art": "wort",
    "bezug": "Auf der Teileliste für ein Spielauto stehen Räder, Achsen und Türen. Alle Räder rollen und die Achsen sind gerade. Eine der beiden Türen fehlt. Welches Teil muss nachbestellt werden?",
    "frage": "Am Rucksack fehlen zwei Schnallen. Welches einzelne Nomen schreibst du für genau ein fehlendes Teil?",
    "loesungen": [
      "Schnalle"
    ],
    "grund": "Nimm von «Schnallen» die Mehrzahlendung n weg. Ein Teil ist eine Schnalle."
  },
  {
    "abschnitt": "bne-5-vergleich-v1",
    "art": "wort",
    "bezug": "Für ein Klassenfest vergleicht das Team zwei Angebote für gleich grosse Hefte. Bei Klee kosten 18 Hefte 54 Franken. Bei Mohn kosten 24 Hefte 60 Franken. Wo ist der Preis pro Heft tiefer?",
    "frage": "Die Werkstatt Rot repariert für 18 Franken. Blau verlangt 24 Franken für dieselbe Arbeit. Schreib nur die Farbe. Wie heisst die günstigere Werkstatt?",
    "loesungen": [
      "Rot"
    ],
    "grund": "18 Franken sind weniger als 24 Franken. Dieses Angebot kommt von der Werkstatt Rot."
  },
  {
    "abschnitt": "bne-5-zweck-v1",
    "art": "zahl",
    "bezug": "Für ein Hörspiel haben alle 12 Kinder der Aufführung im Klassenraum zugestimmt. Für den Elternabend gibt es bisher 7 Zusagen. Wie viele Zusagen fehlen für den Elternabend, wenn alle 12 zustimmen sollen?",
    "frage": "Eine Klasse hat 75 Franken für Pflanzen gesammelt. 29 Franken davon braucht sie für Samen. Wie viele Franken bleiben übrig?",
    "loesungen": [
      "46"
    ],
    "grund": "Ziehe zuerst 30 ab und gib einen Franken zurück. 75 minus 29 ergibt 46."
  },
  {
    "abschnitt": "bne-6-konflikt-v1",
    "art": "zahl",
    "bezug": "Die Klasse hat den Werkraum 80 Minuten. 15 Stimmen gehen an den Modellbau, 9 an den Stoffdruck. Die Zeit wird genau im Verhältnis der Stimmen geteilt. Wie viele Minuten erhält der Stoffdruck?",
    "frage": "Zwei Gruppen nutzen den Platz nacheinander gleich lang von 13.10 Uhr bis 15.00 Uhr. Es gibt keine Pause. Wie viele Minuten bekommt jede Gruppe?",
    "loesungen": [
      "55"
    ],
    "grund": "Von 13.10 bis 15.00 Uhr sind es 110 Minuten. Die Hälfte davon sind 55 Minuten."
  },
  {
    "abschnitt": "bne-6-quellen-zusatz",
    "art": "zahl",
    "bezug": "Für dieselbe Anzahl Pakete braucht ein Versandhaus jetzt 26 kg weniger Karton. Der Zulieferer braucht dafür 11 kg mehr. Alle anderen Mengen bleiben gleich. Wie viele Kilogramm Karton sparen beide zusammen?",
    "frage": "Zwei gleich grosse Klassen wiegen ihren Papierabfall. Klasse A hat 12 kg, Klasse B hat 19 kg. Wie viele Kilogramm haben sie gemeinsam?",
    "loesungen": [
      "31"
    ],
    "grund": "Für beide Klassen zusammen addierst du 12 und 19. Das ergibt 31 Kilogramm."
  },
  {
    "abschnitt": "musik-1-klang-v1",
    "art": "zahl",
    "bezug": "Vier Felder zeigen, wann die Maus trommelt. Du liest «Punkt, Punkt, leer, Punkt». Leer heisst Pause. In welchem Feld macht sie Pause?",
    "frage": "Du hörst «ding, ding», dann eine Pause, dann «ding, ding». Wie viele «ding» hörst du?",
    "loesungen": [
      "4"
    ],
    "grund": "Zwei Klänge vor der Pause und zwei danach ergeben vier Klänge. Die Pause ist still."
  },
  {
    "abschnitt": "musik-1-paar-v2",
    "art": "wort",
    "bezug": "Drei Vögel singen gleich lang. Pip piepst zweimal, Flo fünfmal und Lu viermal. Wer piepst am häufigsten?",
    "frage": "Der Vogel Pico singt «ti ti». Ria singt «tu tu». Du hörst «ti ti». Wie heisst dieser Vogel?",
    "loesungen": [
      "Pico"
    ],
    "grund": "Vergleiche den Klang mit den beiden Liedern. «Ti ti» gehört zu Pico."
  },
  {
    "abschnitt": "musik-2-tempo-v1",
    "art": "zahl",
    "bezug": "Ein Lied hat fünf Schläge. Nur ein Schlag ist stark. Im Plan steht «leise, leise, leise, stark, leise». Auf welcher Zahl liegt die Betonung?",
    "frage": "Ein Kind klatscht fünfmal langsam. Dann klatscht es gleich oft, aber schneller. Wie oft klatscht es beim zweiten Mal?",
    "loesungen": [
      "5"
    ],
    "grund": "Das Tempo ändert sich, die Anzahl bleibt gleich. Auch beim zweiten Mal sind es fünf Klatscher."
  },
  {
    "abschnitt": "musik-2-saite-v1",
    "art": "zahl",
    "bezug": "Ein Horn ruft «lang, kurz, kurz, lang». Das Echo soll genau gleich klingen. Wie oft muss im Echo ein kurzer Ton zu hören sein?",
    "frage": "Eine Saite klingt einmal tief und zweimal hoch. Danach klingt sie noch zweimal tief. Wie viele Töne hörst du zusammen?",
    "loesungen": [
      "5"
    ],
    "grund": "Ein tiefer, zwei hohe und zwei tiefe Töne ergeben zusammen fünf."
  },
  {
    "abschnitt": "musik-3-melodie-v1",
    "art": "wort",
    "bezug": "Beim Schulfest steht K für einen Klatschteil und S für ein Lied. Zuerst kommt das Lied, dann der Klatschteil zweimal, zum Schluss wieder das Lied. Wie lautet der Plan?",
    "frage": "Für hoch steht H und für tief steht T. Die Töne sind tief, hoch, hoch, tief. Wie schreibst du die vier Buchstaben ohne Lücken?",
    "loesungen": [
      "THHT"
    ],
    "grund": "Tief ergibt T, die beiden hohen Töne ergeben HH, dann folgt noch ein T."
  },
  {
    "abschnitt": "musik-3-lautstaerke-v1",
    "art": "wort",
    "bezug": "Im Schattenspiel übertönt die Pauke den Text. Die Stimme bleibt gleich. Nur die Lautstärke der Pauke darf sich ändern. Wie soll sie im Vergleich zu vorher klingen, damit man die Wörter besser hört?",
    "frage": "Die Musik bleibt gleich laut, aber die Töne kommen immer rascher. Ergänze «Die Musik wird …» mit der Steigerung von «schnell». Welches Wort fehlt?",
    "loesungen": [
      "schneller"
    ],
    "grund": "Der Abstand zwischen den Tönen wird kleiner. Zum Tempo passt «schneller»."
  },
  {
    "abschnitt": "musik-4-puls-v1",
    "art": "zahl",
    "bezug": "Die erste Stimme eines Kanons beginnt auf Schlag 5. Die zweite Stimme wartet ab diesem Einsatz genau fünf ganze Schläge. Auf welchem Schlag beginnt sie?",
    "frage": "In drei Takten zählst du je vier Schläge. Wie viele Schläge zählst du insgesamt?",
    "loesungen": [
      "12"
    ],
    "grund": "Jeder Takt bringt vier weitere Schläge. Dreimal vier ergibt zwölf."
  },
  {
    "abschnitt": "musik-4-vertiefung-zeichen-v1",
    "art": "wort",
    "bezug": "Drei Kreise zeigen Töne. Je grösser ein Kreis, desto lauter der Ton. Die Höhe im Bild steht für die Tonhöhe. Oben ist der Durchmesser 2 cm, in der Mitte 5 cm und unten 3 cm. Wo liegt der lauteste Ton?",
    "frage": "Über der Linie steht ein Stern. Unter der Linie steht ein Punkt. Ergänze «Der Punkt steht … der Linie». Welches Wort fehlt?",
    "loesungen": [
      "unter",
      "unterhalb"
    ],
    "grund": "Der Punkt liegt tiefer als die Linie. Der Satz lautet «Der Punkt steht unter der Linie»."
  },
  {
    "abschnitt": "musik-5-werte-v1",
    "art": "zahl",
    "bezug": "Für einen Tanz sind sechs Schläge vorgesehen. Drei Viertel und zwei Achtel sind schon im Plan. Ein Viertel dauert einen Schlag, ein Achtel einen halben. Wie viele Achtel füllen den freien Rest?",
    "frage": "Eine halbe Note dauert hier zwei Schläge. Danach folgen drei Viertelnoten mit je einem Schlag. Wie viele Schläge dauert alles zusammen?",
    "loesungen": [
      "5"
    ],
    "grund": "Die halbe Note dauert zwei Schläge. Zähle die drei einzelnen Schläge dazu."
  },
  {
    "abschnitt": "musik-5-begriffe-v2",
    "art": "zahl",
    "bezug": "Ein Musikstück hat zwei gleich lange Teile. Im ersten Teil dauert jeder Schlag eine halbe Sekunde und im zweiten eine Viertelsekunde. Wie viele Schläge hat der zweite Teil, wenn der erste 8 Schläge hat?",
    "frage": "Ein Stück hat acht Takte. Jeden Takt spielst du dreimal. Wie viele Takte spielst du mit allen Wiederholungen?",
    "loesungen": [
      "24"
    ],
    "grund": "Jeder der acht Takte erklingt dreimal. 8 mal 3 ergibt 24."
  },
  {
    "abschnitt": "musik-6-aufnahme-v2",
    "art": "zahl",
    "bezug": "In einer Aufnahme spielen ein Cello und ein Horn dieselbe Melodie. Drei Flöten spielen zusammen eine zweite. Eine Stimme singt gleichzeitig eine dritte. Wie viele verschiedene Melodien hört man noch, wenn nur das Horn ausfällt?",
    "frage": "Für ein Hörspiel nimmst du 7 Tonspuren auf. 2 davon sind Stille und werden entfernt. Wie viele Tonspuren bleiben?",
    "loesungen": [
      "5"
    ],
    "grund": "Ziehe die beiden entfernten Spuren von den sieben aufgenommenen ab. Es bleiben fünf."
  },
  {
    "abschnitt": "musik-6-tempozahl-v2",
    "art": "zahl",
    "bezug": "Beim ersten Schlag beginnen ein Bass und ein Klavier gemeinsam. Der Bass setzt dann alle vier Schläge ein, das Klavier alle sechs Schläge. Auf welchem Schlag beginnen sie zum ersten Mal wieder zusammen?",
    "frage": "Ein Metronom schlägt gleichmässig 72-mal pro Minute. Wie viele Schläge entfallen auf 15 Sekunden bei diesem Tempo?",
    "loesungen": [
      "18"
    ],
    "grund": "15 Sekunden sind eine Viertelminute. Teile 72 durch 4. Das ergibt 18."
  },
  {
    "abschnitt": "gestalten-1-linie-v1",
    "art": "wort",
    "bezug": "Eine Linie läuft von einem Stern zum nächsten. Sie macht keinen Bogen und keinen Knick. Wie verläuft sie?",
    "frage": "Eine Linie sieht aus wie eine Welle. Ergänze «well…» mit den zwei Buchstaben «ig». Wie ist die Linie?",
    "loesungen": [
      "wellig"
    ],
    "grund": "Der Strich ist wie eine Welle gebogen. Dazu passt das Wort «wellig»."
  },
  {
    "abschnitt": "gestalten-1-form-v1",
    "art": "zahl",
    "bezug": "Im Bild sind 5 Monde. Genau 2 sind hell. Alle anderen sind dunkel. Wie viele dunkle Monde sind es?",
    "frage": "Zwei Kreise und drei Quadrate liegen auf dem Tisch. Wie viele Formen sind es zusammen?",
    "loesungen": [
      "5"
    ],
    "grund": "Zähle beide Gruppen. Zwei Kreise und drei Quadrate sind fünf Formen."
  },
  {
    "abschnitt": "gestalten-2-bildteil-v2",
    "art": "wort",
    "bezug": "Hinter einer Karte liegen drei Bilder. Links ist ein Hut, in der Mitte ein Boot und rechts ein Eis. Ein kleines Loch zeigt nur das Bild ganz rechts. Was siehst du?",
    "frage": "Auf dem Bild stehen von links nach rechts ein Baum, ein Haus und ein Turm. Was steht zwischen Baum und Turm?",
    "loesungen": [
      "Haus",
      "ein Haus",
      "das Haus"
    ],
    "grund": "Lies die Reihe von links. Das Haus steht an zweiter Stelle und hat auf beiden Seiten einen Nachbarn."
  },
  {
    "abschnitt": "gestalten-2-spur-v1",
    "art": "wort",
    "bezug": "Ein Stempel hat vorne die Form eines Herzens. Seine ganze Vorderseite trägt rote Farbe. Welche Form hat der rote Abdruck auf dem Bild?",
    "frage": "Der Stempel hat vier gleich lange Seiten und vier rechte Winkel. Nenne den genauesten Namen. Welche Form druckt er?",
    "loesungen": [
      "Quadrat",
      "ein Quadrat"
    ],
    "grund": "Bei einem Quadrat sind alle vier Seiten gleich lang und alle vier Winkel rechte Winkel."
  },
  {
    "abschnitt": "gestalten-3-vertiefung-spielzeug-v1",
    "art": "wort",
    "bezug": "Im Bild verdeckt ein Korb einen Teil der Bank. Die Bank verdeckt einen Teil der Hecke. Du planst drei Papierlagen. Welches Teil gehört in die Mitte?",
    "frage": "Auf dem Foto verdeckt das Segel einen Teil des Masts. Welches der beiden Teile ist näher bei der Kamera?",
    "loesungen": [
      "Segel",
      "das Segel"
    ],
    "grund": "Wo sich die beiden Teile überdecken, verdeckt das vordere Teil das hintere. Hier ist das Segel vorn."
  },
  {
    "abschnitt": "gestalten-3-vertiefung-schablone-v2",
    "art": "zahl",
    "bezug": "Eine Borte wiederholt immer dieselbe Folge. Du siehst Stern, Punkt, Punkt, Blatt, Stern, Punkt, Punkt, Blatt. Wie viele Zeichen hat das kürzeste Stück, das zweimal genau passt?",
    "frage": "Eine Schablone hat drei runde Löcher. Du tupfst an drei getrennten Stellen durch alle Löcher. Wie viele Punkte entstehen ohne Überlappung?",
    "loesungen": [
      "9"
    ],
    "grund": "Jeder Abdruck hat drei Punkte. Drei Abdrücke ergeben zusammen neun Punkte."
  },
  {
    "abschnitt": "gestalten-4-sicht-v1",
    "art": "zahl",
    "bezug": "Eine Bildfolge zeigt eine Feder. Von Bild 1 bis Bild 4 steigt sie immer höher, im fünften und letzten Bild sinkt sie. In welchem Bild ist ihr Abstand zum Boden am grössten?",
    "frage": "Auf den Bildern 1 bis 7 wird der Schatten immer kürzer. Nenne nur die Nummer. Welches Bild hat den kürzesten Schatten?",
    "loesungen": [
      "7"
    ],
    "grund": "Jedes neue Bild hat einen kürzeren Schatten als das vorherige. Das letzte Bild ist Nummer 7."
  },
  {
    "abschnitt": "gestalten-4-vertiefung-himmel-v1",
    "art": "wort",
    "bezug": "Auf dem Bild ist ein hellgelber Stern zu sehen. Dahinter liegen eine dunkle Nacht und ein Nebel, der fast so hell wie der Stern ist. Vor welchem Bildteil erkennst du den Rand des Sterns besser?",
    "frage": "«Ein heller Blitz leuchtet vor dunklen Wolken.» Schreibe das Wort ohne Artikel. Welches Nomen im Satz benennt das Helle?",
    "loesungen": [
      "Blitz"
    ],
    "grund": "Das Wort «heller» beschreibt den Blitz. Die Wolken sind dunkel."
  },
  {
    "abschnitt": "gestalten-5-tiefe-v1",
    "art": "zahl",
    "bezug": "Drei gleich hohe Bäume stehen an einem Weg. Die Regel lautet «je weiter weg, desto kleiner im Bild». Die Bildhöhen sind 3 cm, 11 cm und 7 cm. Wie hoch in Zentimetern ist im Bild der Baum, der dir am nächsten steht?",
    "frage": "Ein Modellhaus ist vorne 21 cm hoch. Das weiter hinten stehende Haus ist 9 cm hoch. Um wie viele Zentimeter unterscheiden sich die Höhen?",
    "loesungen": [
      "12"
    ],
    "grund": "Ziehe die kleinere Höhe von der grösseren ab. 21 minus 9 ergibt 12."
  },
  {
    "abschnitt": "gestalten-5-druck-v1",
    "art": "wort",
    "bezug": "Für ein Bild soll der Schnabel einer Ente nach links zeigen. Die Ente wird einmal gestempelt. Du schaust gerade auf die Druckfläche. Oben bleibt oben. Wohin muss der Schnabel dort zeigen?",
    "frage": "Auf dem Druck ist die Pfeilspitze unten. Drehe das Blatt um eine halbe Drehung. Ergänze «Der Pfeil zeigt nach …». Welches Wort fehlt?",
    "loesungen": [
      "oben"
    ],
    "grund": "Bei einer halben Drehung tauschen oben und unten ihre Plätze. Die Spitze liegt nun oben."
  },
  {
    "abschnitt": "gestalten-5-vertiefung-film-v1",
    "art": "zahl",
    "bezug": "Ein Lift fährt von Bild zu Bild gleich weit hinauf. Die Marken 1, 2, 3 und so weiter folgen nach oben in gleichen Abständen. In Bild 1 ist er bei Marke 6, in Bild 5 bei Marke 22. Bei welcher Marke ist er in Bild 2?",
    "frage": "Ein kurzer Film zeigt pro Sekunde zwölf Bilder. Wie viele Bilder brauchst du für drei Sekunden?",
    "loesungen": [
      "36"
    ],
    "grund": "Jede Sekunde besteht aus zwölf Bildern. 12 plus 12 plus 12 ergibt 36."
  },
  {
    "abschnitt": "gestalten-6-vertiefung-plakate-v1",
    "art": "zahl",
    "bezug": "Auf zwei sonst gleichen Plakaten steht der Preis mit und ohne Kreis. Je 20 Kinder sehen eine Version gleich lang. Mit Kreis nennen 17 den Preis richtig, ohne Kreis 11. Wie viele Kinder mehr sind es mit Kreis?",
    "frage": "Auf einem Plakat sind 42 Buchstaben. Nach dem Kürzen sind es 27. Wie viele Buchstaben wurden entfernt?",
    "loesungen": [
      "15"
    ],
    "grund": "Rechne 42 minus 27. Zur Kontrolle ergeben 27 plus 15 wieder 42."
  },
  {
    "abschnitt": "gestalten-6-perspektive-v2",
    "art": "zahl",
    "bezug": "Auf einem Foto liegt ein Massstab direkt neben einer Miniaturbrücke, gleich weit von der Kamera entfernt. Die Brücke reicht von der Marke 2 cm bis 8 cm. Wie lang ist sie in Zentimetern?",
    "frage": "Ein Weg ist im Bild vorne 19 cm breit und am Horizont noch 2 cm. Um wie viele Zentimeter ist er hinten schmaler gezeichnet?",
    "loesungen": [
      "17"
    ],
    "grund": "Vergleiche beide Breiten auf dem Blatt. 19 minus 2 ergibt 17 Zentimeter."
  },
  {
    "abschnitt": "technik-1-stoff-v1",
    "art": "wort",
    "bezug": "Pia und Tim zeichnen je ein Schild. Alle Kästchen auf ihren Plänen sind gleich gross. Bei Pia sind die beiden Füsse des Schilds 2 Kästchen auseinander, bei Tim 4. Wer zeichnet den breiteren Stand?",
    "frage": "Lia faltet Papier. Jan näht Stoff. Schreibe den Namen. Wer näht?",
    "loesungen": [
      "Jan"
    ],
    "grund": "Im zweiten Satz steht, wer mit Stoff arbeitet. Jan näht."
  },
  {
    "abschnitt": "technik-1-rollen-v1",
    "art": "wort",
    "bezug": "Eine Schachtel hat oben ein Loch in Form eines Sterns. Ein Teil soll genau in das Loch passen und es ganz schliessen. Welche Form braucht das Teil?",
    "frage": "Eine Form hat drei Seiten und drei Ecken. Wie heisst sie?",
    "loesungen": [
      "Dreieck",
      "ein Dreieck"
    ],
    "grund": "Drei gerade Seiten treffen sich an drei Ecken. Die Form heisst Dreieck."
  },
  {
    "abschnitt": "technik-2-plan-v1",
    "art": "zahl",
    "bezug": "Ein Foto ist 6 Kästchen breit. Es soll gerade in eine Hülle passen. Links und rechts soll je 1 Kästchen frei bleiben. Wie viele Kästchen breit muss die Öffnung genau sein?",
    "frage": "Ein Bauplan zeigt zwei Reihen mit je fünf Kästchen. Wie viele Kästchen sind es zusammen?",
    "loesungen": [
      "10"
    ],
    "grund": "Du zählst fünf Kästchen pro Reihe. Fünf plus fünf ergibt zehn."
  },
  {
    "abschnitt": "technik-2-vertiefung-bahn-v1",
    "art": "wort",
    "bezug": "Im Bild geht eine gerade Bahn von links unten nach rechts oben. Eine Murmel rollt von der Mitte abwärts. Zu welcher Seite rollt sie?",
    "frage": "Die Kugel rollt die Rampe vom Boden auf den Tisch. Ergänze «Sie rollt die Rampe hin…». Wie lautet das ganze Richtungswort?",
    "loesungen": [
      "hinauf"
    ],
    "grund": "Der Tisch ist höher als der Boden. Auf dem Weg vom Boden zum Tisch geht es hinauf."
  },
  {
    "abschnitt": "technik-2-faden-v1",
    "art": "wort",
    "bezug": "Ein Schal hat immer wieder die Streifenfolge «grün, rot, blau». Du siehst grün, rot, blau, grün. Welche Farbe hat der nächste Streifen?",
    "frage": "Der Faden ist zuerst rosa, dann weiss und zuletzt grün. Welche Farbe hat das letzte Stück?",
    "loesungen": [
      "grün",
      "gruen"
    ],
    "grund": "Das Wort «zuletzt» zeigt dir das Ende. Dort ist der Faden grün."
  },
  {
    "abschnitt": "technik-3-weben-v1",
    "art": "zahl",
    "bezug": "Ein Webplan soll immer zwischen unten und oben wechseln. Der erste Platz stimmt. Du liest «unten, oben, unten, oben, unten, unten, oben». An welchem Platz weicht der Plan zuerst ab?",
    "frage": "Beim Weben geht der Faden über, unter, über, unter und so weiter. Wie oft ist er nach sechs Schritten unter einem Band durchgegangen?",
    "loesungen": [
      "3"
    ],
    "grund": "Bei Schritt 2, 4 und 6 führt der Faden unten durch. Das sind drei Durchgänge."
  },
  {
    "abschnitt": "technik-3-messen-v2",
    "art": "zahl",
    "bezug": "Eine Stofffahne soll fertig 23 cm hoch sein. Für die obere Schlaufe werden 4 cm umgelegt, am unteren Rand 2 cm. Welche Höhe in Zentimetern braucht der Stoff vor dem Umlegen?",
    "frage": "Ein Band reicht auf dem Massstab von 8 cm bis 42 cm. Wie lang ist das Band in Zentimetern?",
    "loesungen": [
      "34"
    ],
    "grund": "Am Anfang stehen bereits 8 cm. Ziehe 8 von 42 ab. Das Band misst 34 cm."
  },
  {
    "abschnitt": "technik-3-modell-v2",
    "art": "zahl",
    "bezug": "Ein Modellsteg überspannt 16 freie Kästchen. Eine dünne Stütze soll genau in die Mitte der Lücke. Wie viele Kästchen sind es vom rechten Rand der Lücke bis zur Mitte der Stütze?",
    "frage": "Für eine Wand setzt du drei Reihen mit je sechs Steinen. Wie viele Steine brauchst du für diese Wand?",
    "loesungen": [
      "18"
    ],
    "grund": "Zähle drei Sechsergruppen. Das ergibt 18 Steine."
  },
  {
    "abschnitt": "technik-4-vertiefung-rad-v1",
    "art": "wort",
    "bezug": "Zwei Zahnräder greifen aussen ineinander. Ein Pfeil zeigt die Bewegung am obersten Punkt des ersten Rads nach links. Beide Räder siehst du von vorn. Wohin zeigt der Bewegungspfeil am obersten Punkt des zweiten Rads?",
    "frage": "Zwei Zahnräder greifen direkt ineinander. Von derselben Seite siehst du, wie sie sich in entgegengesetzte Richtungen drehen. Wie heisst das Fachwort mit «gegen» und «sinnig»?",
    "loesungen": [
      "gegensinnig"
    ],
    "grund": "Die Drehungen sind einander entgegengesetzt. Dafür schreibt man «gegensinnig» zusammen."
  },
  {
    "abschnitt": "technik-4-schnitt-v1",
    "art": "wort",
    "bezug": "Für einen flachen Stoffumschlag liegen zwei Rechtecke übereinander. Links, oben und unten sind die Kanten ganz zugenäht. An welcher Seite lässt sich noch eine Karte einschieben?",
    "frage": "Ein Blatt ist am rechten Rand gefaltet. Nenne die Seite mit einem Wort. An welcher Seite gegenüber der Faltkante kannst du es aufklappen?",
    "loesungen": [
      "links",
      "linken"
    ],
    "grund": "Links liegt der offene Rand gegenüber dem rechten Falz. Dort kannst du die beiden Lagen trennen."
  },
  {
    "abschnitt": "technik-4-vergleich-v1",
    "art": "zahl",
    "bezug": "Zwei gleich lange Papierstreifen biegen sich unter derselben Last. Nur die Papiersorte soll sich unterscheiden. Der erste ist 7 cm breit, der zweite 4 cm. Wie breit muss der zweite für den Vergleich sein, in Zentimetern?",
    "frage": "Eine Papierbrücke trägt 13 Klötze, die andere 8. Wie viele Klötze mehr trägt die erste?",
    "loesungen": [
      "5"
    ],
    "grund": "Vergleiche die beiden Anzahlen. 13 minus 8 ergibt fünf Klötze."
  },
  {
    "abschnitt": "technik-5-vertiefung-stoff-v1",
    "art": "zahl",
    "bezug": "Ein Stoffrest von 24 cm mal 15 cm wird in Rechtecke von 8 cm mal 5 cm aufgeteilt. Ihre langen Seiten liegen parallel zur langen Stoffkante. Wie viele Teile passen ohne Lücken und ohne Verlust darauf?",
    "frage": "Ein Muster braucht pro Tasche vier Stoffstücke. Wie viele Stoffstücke schneidest du für acht Taschen zu?",
    "loesungen": [
      "32"
    ],
    "grund": "Acht Gruppen mit je vier Teilen ergeben 32 Stücke."
  },
  {
    "abschnitt": "technik-5-vertiefung-gummi-v1",
    "art": "zahl",
    "bezug": "In zwei Modellplänen ändert sich nur die Breite der Räder. Im Protokoll stehen bei gleichem Start 74 cm Rollweg mit schmalen und 91 cm mit breiten Rädern. Wie viele Zentimeter weiter rollte das Modell mit breiten Rädern?",
    "frage": "Ein Gummiband ist zunächst 11 cm lang und gedehnt 19 cm. Um wie viele Zentimeter hat sich das Band verlängert?",
    "loesungen": [
      "8"
    ],
    "grund": "Nimm die Differenz der beiden Längen. 19 minus 11 ergibt acht Zentimeter."
  },
  {
    "abschnitt": "technik-6-test-v1",
    "art": "zahl",
    "bezug": "Ein rechteckiges Loch samt schwachem Rand ist 8 cm breit und 6 cm hoch. Ein rechteckiger Flicken soll auf jeder Seite mindestens 1 cm überstehen. Wie gross ist die kleinste nötige Fläche in Quadratzentimetern?",
    "frage": "Eine rechteckige Grundplatte ist 12 cm lang und 9 cm breit. Wie viele Quadratzentimeter hat ihre Fläche?",
    "loesungen": [
      "108"
    ],
    "grund": "Für die Fläche multiplizierst du Länge und Breite. 12 mal 9 ergibt 108."
  },
  {
    "abschnitt": "technik-6-vertiefung-wechsel-v1",
    "art": "zahl",
    "bezug": "Fünf Aussenzahnräder liegen in einer Reihe. Jedes greift ins nächste. Alle sind von vorn zu sehen. Wie viele Räder drehen sich wie das erste Rad, wenn es selbst mitzählt?",
    "frage": "Du testest zwei Räder einzeln mit gleicher Last. Jedes Rad wird dreimal getestet. Wie viele einzelne Testfahrten brauchst du dafür?",
    "loesungen": [
      "6"
    ],
    "grund": "Pro Rad sind drei Fahrten nötig. Für zwei Räder zählst du insgesamt sechs."
  },
  {
    "abschnitt": "sport-1-richtung-v2",
    "art": "wort",
    "bezug": "Links und rechts führen Wege an einem Turm vorbei. Der Weg links ist durch einen Zaun gesperrt. Wo führt der freie Weg am Turm vorbei?",
    "frage": "Der Ball liegt genau zwischen zwei Reifen. Ergänze «Der Ball liegt in der …». Welches Wort fehlt?",
    "loesungen": [
      "Mitte"
    ],
    "grund": "Die Reifen liegen auf beiden Seiten des Balls. Der Ball liegt in der Mitte."
  },
  {
    "abschnitt": "sport-1-punkte-v2",
    "art": "zahl",
    "bezug": "Auf der Spielkarte gibt es für jeden Punkt im Feld oder auf dem Rand einen Stern. Ein Punkt liegt im Feld, zwei auf dem Rand. Wie viele Sterne gibt es?",
    "frage": "Lia holt erst zwei Punkte und dann nochmals zwei. Wie viele Punkte hat sie zusammen?",
    "loesungen": [
      "4"
    ],
    "grund": "Zwei und nochmals zwei sind vier. Ins Feld kommt nur die Ziffer."
  },
  {
    "abschnitt": "sport-1-folge-v1",
    "art": "wort",
    "bezug": "Auf drei Bildern steht «Lachen, Winken, Klatschen». Nur das erste Bild soll neu sein. Welches Wort bleibt im letzten Bild stehen?",
    "frage": "Die Folge heisst «Gehen, Rennen, Stehen». Schreibe das Wort aus der Folge. Was kommt direkt nach dem Rennen?",
    "loesungen": [
      "Stehen"
    ],
    "grund": "Das Rennen steht an zweiter Stelle. Gleich danach folgt das Stehen."
  },
  {
    "abschnitt": "sport-2-signal-v1",
    "art": "wort",
    "bezug": "Auf einer Spielkarte hat Mia den Stern. Bei jedem Ton wechselt er zwischen Mia und Noa. Beim Licht bleibt er liegen. Die Zeichen sind Ton, Ton, Licht, Ton. Wer hat den Stern am Ende?",
    "frage": "Beim Signal steht Aylin im Kreis. Lio ist vor dem Kreis. Schreibe nur den Namen. Wer ist beim Signal im Kreis?",
    "loesungen": [
      "Aylin"
    ],
    "grund": "Vor dem Kreis steht Lio. Im Kreis steht Aylin."
  },
  {
    "abschnitt": "sport-2-muster-v1",
    "art": "zahl",
    "bezug": "Im Spielplan steht «Schritt, Pause, Schritt, Schritt, Pause, Pause». Für den Rückweg gilt die umgekehrte Reihenfolge. An welcher Stelle steht auf dem Rückweg der erste Schritt?",
    "frage": "Das Muster besteht aus zwei Schritten und einem Sprung. Zähle die Sprünge nicht. Wie viele Schritte machst du bei drei Durchgängen?",
    "loesungen": [
      "6"
    ],
    "grund": "Zu jedem Durchgang gehören zwei Schritte. In drei Durchgängen sind es sechs Schritte."
  },
  {
    "abschnitt": "sport-3-staffel-v2",
    "art": "zahl",
    "bezug": "Die Staffel trifft sich bei der gestreiften Fahne an der Uhr. Dort sind Fahne 3 mit Punkten und Fahne 7 mit Streifen. Am Tor steht Fahne 2 mit Streifen. Welche Nummer hat die gesuchte Fahne?",
    "frage": "Bei der Staffel warten zwölf Kinder in drei gleich grossen Gruppen. Wie viele Kinder sind pro Gruppe dabei?",
    "loesungen": [
      "4"
    ],
    "grund": "Teile zwölf durch drei. In jede Gruppe kommen vier Kinder."
  },
  {
    "abschnitt": "sport-3-bogen-v2",
    "art": "zahl",
    "bezug": "Im Spielplan muss der Ball vor dem Ziel genau einmal den Boden berühren. Bahn 1 ist gesperrt. Bahn 2 ist frei und zeigt zwei Bodenkontakte. Bahn 3 ist frei und zeigt einen. Welche Bahn erfüllt beide Regeln?",
    "frage": "In der ersten Reihe stehen zwei Bögen. In der zweiten Reihe stehen vier weitere. Du gehst unter jedem einmal durch. Wie viele Bögen durchquerst du?",
    "loesungen": [
      "6"
    ],
    "grund": "Die erste Reihe enthält zwei und die zweite vier Bögen. Zähle sie zusammen."
  },
  {
    "abschnitt": "sport-4-vertiefung-freilauf-v1",
    "art": "zahl",
    "bezug": "Von der Ballfigur führen freie, gerade Passwege zu den Feldern 1, 2 und 3. Dann besetzt je eine Abwehrfigur die Wege zu Feld 1 und zu Feld 3. Zu welchem Feld bleibt der direkte Weg frei?",
    "frage": "Vier von zehn Feldern sind besetzt. Wie viele Felder sind noch frei?",
    "loesungen": [
      "6"
    ],
    "grund": "Ziehe vier besetzte Felder von zehn Feldern ab. Sechs bleiben frei."
  },
  {
    "abschnitt": "sport-4-choreo-v1",
    "art": "zahl",
    "bezug": "Im Tanzplan beginnt die Sonnenfigur auf Schlag 4 mit einem Gruss über drei ganze Schläge. Die Mondfigur wartet bis zum Ende des Grusses. Auf dem nächsten Schlag beginnt der gemeinsame Teil. Auf welcher Zahl ist das?",
    "frage": "Eine Tanzfolge hat vier Bewegungen. Du tanzt sie dreimal ohne Pause. Wie viele einzelne Bewegungen sind das?",
    "loesungen": [
      "12"
    ],
    "grund": "Jeder Durchgang enthält vier Bewegungen. Dreimal vier ergibt zwölf."
  },
  {
    "abschnitt": "sport-4-zeit-v1",
    "art": "zahl",
    "bezug": "Eine Zeitliste zeigt beim Start 0 Sekunden, an der Brücke 27 Sekunden und am Ziel 51 Sekunden. Die Uhr läuft durch. Wie viele Sekunden dauerte der Abschnitt von der Brücke bis zum Ziel?",
    "frage": "Ein Lauf dauert 1 Minute und 5 Sekunden. Wie viele Sekunden sind das insgesamt?",
    "loesungen": [
      "65"
    ],
    "grund": "Eine Minute hat 60 Sekunden. Zähle noch fünf Sekunden dazu."
  },
  {
    "abschnitt": "sport-5-taktik-v1",
    "art": "wort",
    "bezug": "Drei Felder liegen in Reichweite. Die Passlinien zu Apfel und Birne sind frei. Die Linie zu Kiwi ist gesperrt. Bei Birne und Kiwi ist der Platz zum Fangen frei, bei Apfel besetzt. Welches Feld bietet einen freien Weg und Platz?",
    "frage": "Das Feld See ist besetzt, Berg ist frei, Tal ist besetzt. Wie heisst das einzige freie Feld?",
    "loesungen": [
      "Berg"
    ],
    "grund": "See und Tal sind belegt. Beim Feld Berg steht «frei»."
  },
  {
    "abschnitt": "sport-5-orientierung-v1",
    "art": "wort",
    "bezug": "Im Orientierungsspiel zeigt der Nordpfeil zum linken Blattrand. Der Posten liegt genau westlich vom Start. Zu welchem Blattrand zeigt die Strecke vom Start zum Posten auf diesem gedrehten Plan?",
    "frage": "Auf einem Plan ist Norden oben. Die Garderobe liegt westlich der Halle. Ergänze «Die Garderobe ist … von der Halle». Welches Seitenwort passt?",
    "loesungen": [
      "links",
      "westlich"
    ],
    "grund": "Wenn Norden oben ist, liegt Westen links. Gehe auf dem Plan von der Halle nach links."
  },
  {
    "abschnitt": "sport-5-rhythmus-v2",
    "art": "zahl",
    "bezug": "Ab Schlag 1 folgen Gruppen von je fünf Schlägen direkt aufeinander. Jede Gruppe hat auf ihrem vierten Schlag den einzigen Akzent. Auf welcher Schlagnummer liegt der dritte Akzent der ganzen Folge?",
    "frage": "Eine Bewegungsfolge dauert acht Schläge. Nach vier ganzen Folgen kommen zwei Schläge Pause. Wie viele Schläge zählst du mit der Pause?",
    "loesungen": [
      "34"
    ],
    "grund": "Viermal acht ergibt 32. Die beiden Schläge Pause kommen einmal am Schluss dazu."
  },
  {
    "abschnitt": "sport-6-teilung-v2",
    "art": "zahl",
    "bezug": "Sechs Figuren stehen im Kreis. Nur Pässe zwischen Nachbarn sind erlaubt. Eine Figur hat den Ball schon. Er muss nicht zu ihr zurück. Wie viele Pässe braucht es mindestens, damit jede Figur den Ball einmal hatte?",
    "frage": "Du teilst 29 Bälle auf Kisten auf. In jede Kiste passen höchstens vier Bälle. Wie viele Kisten brauchst du mindestens?",
    "loesungen": [
      "8"
    ],
    "grund": "Sieben Kisten fassen 28 Bälle. Für den letzten Ball brauchst du eine achte Kiste."
  },
  {
    "abschnitt": "sport-6-vergleich-v1",
    "art": "zahl",
    "bezug": "Ein Fang zählt einen Punkt, wenn beide Füsse im Feld sind. Die Linie gehört zum Feld. Beim ersten Fang sind beide Füsse auf der Linie, beim zweiten ist einer draussen, beim dritten sind beide innen. Wie viele Punkte gibt es?",
    "frage": "In der ersten Runde fallen 16 Punkte, in der zweiten 23. Um wie viele Punkte unterscheiden sich die beiden Runden?",
    "loesungen": [
      "7"
    ],
    "grund": "Ziehe die kleinere Punktzahl von der grösseren ab. 23 minus 16 ergibt sieben."
  },
  {
    "abschnitt": "sport-6-vertiefung-folge-v1",
    "art": "zahl",
    "bezug": "Im Plan hält eine Figur das erste Standbild bis zum Ende von Schlag 6. Danach wechseln die Hände während fünf ganzer Schläge von den Knien zu den Schultern. Auf welchem Schlag beginnt das zweite Standbild?",
    "frage": "Das Muster «Schritt, Schritt, Sprung» wird fünfmal ausgeführt. Wie viele einzelne Bewegungen sind es zusammen?",
    "loesungen": [
      "15"
    ],
    "grund": "Ein Durchgang hat drei Bewegungen. Fünf ganze Durchgänge ergeben 15 Bewegungen."
  }
]
"""#
}
