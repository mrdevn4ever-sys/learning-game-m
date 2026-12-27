// Erzeugt mit produkt/werkzeuge/lernreise/modulhinweise.py --schreiben
extension Modulhinweis {
    static let inhalt = #"""
[
 {
  "frage": "Da sind 5 Dosen und 3 Deckel. Jede Dose braucht einen Deckel. Wie viele fehlen?",
  "id": "modul-v1-A-mathematik-1-paare-zusatz",
  "wege": [
   {
    "text": "Male fünf Dosen. Male auf drei davon je einen Deckel. Zähle nur die noch offenen Dosen.",
    "wahl": "3"
   },
   {
    "text": "Zeige auf die Dosen, die schon einen Deckel haben. Brauchen wirklich alle fünf noch einen?",
    "wahl": "5"
   }
  ]
 },
 {
  "frage": "Im Nest liegen 7 Eier. Du siehst 4 davon. Welche Rechnung zeigt alle Eier?",
  "id": "modul-v1-B-mathematik-1-paare-zusatz",
  "wege": [
   {
    "text": "Male vier Eier und zwei dazu. Wie viele hast du nun im Nest? Ist das siebte schon da?",
    "wahl": "4 + 2"
   },
   {
    "text": "Zeige vier Finger an jeder Hand. Vergleiche ihre Zahl mit den sieben Eiern. Ist ein Finger zu viel?",
    "wahl": "4 + 4"
   }
  ]
 },
 {
  "frage": "Zwei Kronen haben je 4 Sterne. Wie viele Sterne sind es zusammen?",
  "id": "modul-v1-A-ma-1-doppelt",
  "wege": [
   {
    "text": "Male vier Sterne an die erste Krone. Von sechs Sternen bleiben dann zwei. Reichen die für die zweite Krone?",
    "wahl": "6"
   },
   {
    "text": "Auf welcher Krone sind die vier Sterne? Zähle die Sterne der anderen Krone auch noch dazu.",
    "wahl": "4"
   }
  ]
 },
 {
  "frage": "Ein Spielstein steht auf der 8. Er geht 3 Felder zurück. Wo steht er jetzt?",
  "id": "modul-v1-B-ma-1-doppelt",
  "wege": [
   {
    "text": "Schiebe den Spielstein von der 8 zur 7 und zur 6. Wie viele Schritte waren das? Mach noch den dritten.",
    "wahl": "Auf der 6"
   },
   {
    "text": "Von der 8 zur 7 ist es ein Hüpfer. Wohin führen die zwei übrigen Hüpfer?",
    "wahl": "Auf der 7"
   }
  ]
 },
 {
  "frage": "In einer Schachtel liegen 3 volle Zehnerpäckli und 8 einzelne Karten. Du legst 5 Karten dazu. Wie viele sind es jetzt?",
  "id": "modul-v1-A-mathematik-2-zehner-zusatz",
  "wege": [
   {
    "text": "Drei Päckli sind 30 Karten. Lege 13 einzelne dazu. Sind das schon über 300?",
    "wahl": "313"
   },
   {
    "text": "Schon am Anfang hast du 38 Karten. Kannst du nach dem Dazulegen nur noch 33 haben?",
    "wahl": "33"
   }
  ]
 },
 {
  "frage": "Du sollst von 51 Perlen 6 wegnehmen. Ein Bündel hat 10 Perlen. Welche Aufteilung zeigt 51 und hat genug lose Perlen?",
  "id": "modul-v1-B-mathematik-2-zehner-zusatz",
  "wege": [
   {
    "text": "Zähle die fünf Bündel als 50 Perlen. Sind es mit den 11 losen noch 51?",
    "wahl": "5 Bündel und 11 lose"
   },
   {
    "text": "Mit einer losen Perle kannst du keine sechs wegnehmen. Wo sind die zehn Perlen aus dem fünften Bündel?",
    "wahl": "4 Bündel und 1 lose"
   }
  ]
 },
 {
  "frage": "Ein Papierdrache hat 7 Schleifen. Ein zweiter hat gleich viele. Welche Rechnung passt zu beiden zusammen?",
  "id": "modul-v1-A-ma-2-doppelt",
  "wege": [
   {
    "text": "Zeichne den zweiten Drachen mit zwei Schleifen. Hat er so gleich viele wie der erste?",
    "wahl": "7 + 2"
   },
   {
    "text": "Bei 7 − 2 bleiben fünf Schleifen. Hat schon der erste Drache allein mehr?",
    "wahl": "7 − 2"
   }
  ]
 },
 {
  "frage": "18 Spielkarten werden gleichmässig auf 3 Stapel verteilt. Wie viele liegen auf einem Stapel?",
  "id": "modul-v1-B-ma-2-doppelt",
  "wege": [
   {
    "text": "Lege neun Karten auf den ersten und neun auf den zweiten Stapel. Wie viele bleiben für den dritten?",
    "wahl": "9"
   },
   {
    "text": "Zähle die Karten in drei Stapeln mit je drei Karten. Hast du schon alle 18 verteilt?",
    "wahl": "3"
   }
  ]
 },
 {
  "frage": "Du faltest ein langes, schmales Rechteck. Wie passen die beiden Hälften genau aufeinander?",
  "id": "modul-v1-A-mathematik-2-spiegel-zusatz",
  "wege": [
   {
    "text": "Die Falte beginnt an einer Ecke. Dort treffen eine lange und eine kurze Seite aufeinander. Passen diese Seiten beim Falten genau aufeinander?",
    "wahl": "Faltlinie von Ecke zu gegenüberliegender Ecke"
   },
   {
    "text": "Lege nur eine Ecke in die Mitte. Ist die ganze andere Hälfte des Blatts zugedeckt?",
    "wahl": "Nur die linke Ecke zur Mitte"
   }
  ]
 },
 {
  "frage": "Im Raster liegt ein Stern 3 Kästchen links einer senkrechten Spiegelachse. Wo liegt sein Spiegelbild auf derselben Höhe?",
  "id": "modul-v1-B-mathematik-2-spiegel-zusatz",
  "wege": [
   {
    "text": "Gehe von der Achse sechs Kästchen nach rechts. Der erste Stern liegt drei Kästchen links von ihr. Sind beide gleich weit von der Achse entfernt?",
    "wahl": "6 Kästchen rechts der Achse"
   },
   {
    "text": "Ein Stern auf der Linie bleibt beim Falten an Ort und Stelle. Erreicht er so den Stern links davon?",
    "wahl": "Auf der Achse"
   }
  ]
 },
 {
  "frage": "Im Saal stehen 7 Reihen mit je 6 Stühlen. Für 5 Reihen hast du schon 30 gezählt. Wie rechnest du weiter?",
  "id": "modul-v1-A-ma-3-reihen",
  "wege": [
   {
    "text": "Zeichne für die sechste Reihe sechs Stühle ein. Reichen zwei einzelne Stühle schon für diese Reihe?",
    "wahl": "30 + 2"
   },
   {
    "text": "Stelle dir die sechste Reihe mit sieben Stühlen vor. Hat sie gleich viele wie jede der ersten fünf Reihen?",
    "wahl": "30 + 7 + 7"
   }
  ]
 },
 {
  "frage": "48 Bilder kommen in ein Album. Auf jede Seite passen 8 Bilder. Welche Malrechnung prüft, wie viele volle Seiten du brauchst?",
  "id": "modul-v1-B-ma-3-reihen",
  "wege": [
   {
    "text": "Mit fünf Seiten hast du Platz für 40 Bilder. Wie viele Bilder warten dann noch auf einen Platz?",
    "wahl": "5 × 8 = 40"
   },
   {
    "text": "Vergleiche die 64 Plätze mit den 48 Bildern. Kannst du alle acht Seiten ganz füllen?",
    "wahl": "8 × 8 = 64"
   }
  ]
 },
 {
  "frage": "Ein Buch hat 320 Seiten. Die ersten 187 sind gelesen. Wie viele Seiten fehlen noch?",
  "id": "modul-v1-A-ma-3-summe",
  "wege": [
   {
    "text": "Zähle 143 Seiten zu den 187 gelesenen. Bei welcher Seitenzahl bist du dann? Geht das Buch so weit?",
    "wahl": "143"
   },
   {
    "text": "Schon mit 200 weiteren Seiten kommst du auf 387. Können also noch 233 Seiten fehlen?",
    "wahl": "233"
   }
  ]
 },
 {
  "frage": "Ein Bleistift kostet Fr. 1.85. Du bezahlst mit Fr. 2. Welche Münzen ergeben das Rückgeld?",
  "id": "modul-v1-B-ma-3-summe",
  "wege": [
   {
    "text": "Rechne 185 + 20 + 5 in Rappen. Wie weit kommst du damit über den bezahlten Betrag hinaus?",
    "wahl": "20 und 5 Rappen"
   },
   {
    "text": "Von 185 kommst du mit den ersten 10 Rappen auf 195. Sind 10 weitere Rappen genau passend?",
    "wahl": "10 und 10 Rappen"
   }
  ]
 },
 {
  "frage": "Auf einem Gitter gehst du 5 Felder nach rechts, 2 nach oben und 3 nach links. Wo bist du vom Start aus gesehen?",
  "id": "modul-v1-A-mathematik-3-raster-zusatz",
  "wege": [
   {
    "text": "Für acht Felder nach rechts müsstest du zu den fünf noch drei nach rechts gehen. In welche Richtung gehst du die letzten drei Felder?",
    "wahl": "8 rechts und 2 oben"
   },
   {
    "text": "Nach fünf Feldern nach rechts brauchst du fünf nach links bis zur Startspalte. Kommst du mit drei schon auf die linke Seite?",
    "wahl": "2 links und 2 oben"
   }
  ]
 },
 {
  "frage": "Ein Balken für Birnen ist 6 Kästchen lang, der für Äpfel 4. Ein Kästchen steht für 2 Stimmen. Wie viele Stimmen mehr haben Birnen?",
  "id": "modul-v1-B-mathematik-3-raster-zusatz",
  "wege": [
   {
    "text": "Betrachte die zwei Kästchen, die beim Birnenbalken überstehen. Zeichne für jedes zwei Punkte. Wie viele sind es?",
    "wahl": "2 Stimmen"
   },
   {
    "text": "Zehn Kästchen hast du zusammen. Decke bei beiden Balken je vier Kästchen ab. Wie viele Stimmen zeigen die übrigen Kästchen?",
    "wahl": "10 Stimmen"
   }
  ]
 },
 {
  "frage": "Eine Wanderung hat zwei Abschnitte von 1'983 m und 2'046 m. Welche Schätzung passt am besten zur ganzen Strecke?",
  "id": "modul-v1-A-mathematik-4-schaetzen-zusatz",
  "wege": [
   {
    "text": "Ziehe vom Vorschlag 3'000 m den ersten Abschnitt von 1'983 m ab. Passen in den Rest noch die 2'046 m?",
    "wahl": "3'000 m"
   },
   {
    "text": "Die erste Strecke bleibt unter 2'000 m, die zweite nur wenig darüber. Woher käme fast ein weiterer Kilometer?",
    "wahl": "5'000 m"
   }
  ]
 },
 {
  "frage": "Eine Kasse enthält Fr. 30. Zwei Einkäufe zu Fr. 9.95 und Fr. 10.10 werden daraus bezahlt. Wie viel bleibt?",
  "id": "modul-v1-B-mathematik-4-schaetzen-zusatz",
  "wege": [
   {
    "text": "Bei Fr. 10.05 Rest wären Fr. 19.95 ausgegeben. Reichen die fünf gesparten Rappen für die zehn Rappen Aufpreis?",
    "wahl": "Fr. 10.05"
   },
   {
    "text": "Nach dem ersten Einkauf bleiben Fr. 20.05. Ziehe davon die vorgeschlagenen Fr. 10.15 Rest ab. Reicht das Geld für den zweiten Einkauf zu Fr. 10.10?",
    "wahl": "Fr. 10.15"
   }
  ]
 },
 {
  "frage": "Ein Wimpel bekommt ein Zeichen und eine Farbe. Es gibt 4 Zeichen und 5 Farben. Wie viele verschiedene Wimpel sind möglich?",
  "id": "modul-v1-A-ma-4-reihen",
  "wege": [
   {
    "text": "Lege eine Tabelle mit vier Zeilen für die Zeichen und fünf Spalten für die Farben an. Zähle die Felder, in die ein Wimpel passt.",
    "wahl": "9"
   },
   {
    "text": "Für vier Farben könntest du schon 16 Wimpel gestalten. Wie viele kommen mit der fünften Farbe dazu?",
    "wahl": "16"
   }
  ]
 },
 {
  "frage": "Ein Theater hat 168 Plätze in 7 Reihen mit gleich vielen Plätzen. Wie viele Plätze hat jede Reihe?",
  "id": "modul-v1-B-ma-4-reihen",
  "wege": [
   {
    "text": "Sieben Reihen mit je 21 Plätzen ergeben 147. Verteile die übrigen 21 Plätze gleichmässig auf die sieben Reihen.",
    "wahl": "21"
   },
   {
    "text": "Mit 28 Plätzen pro Reihe sind nach sechs Reihen alle 168 Plätze vergeben. Was bleibt für die siebte?",
    "wahl": "28"
   }
  ]
 },
 {
  "frage": "Ein Mosaik besteht aus 56 Steinen. Drei Achtel sind blau. Wie viele blaue Steine sind das?",
  "id": "modul-v1-A-ma-5-teilen",
  "wege": [
   {
    "text": "Markiere sieben Steine als erstes Achtel. Wie viele solche Gruppen musst du für drei Achtel insgesamt markieren?",
    "wahl": "7"
   },
   {
    "text": "Wenn drei Achtel 24 Steine wären, hätte ein Achtel acht Steine. Wie viele Steine ergäben dann alle acht Achtel?",
    "wahl": "24"
   }
  ]
 },
 {
  "frage": "Zwei gleich grosse Rechtecke werden gefärbt. Beim ersten sind 3 von 4 gleich grossen Feldern rot. Das zweite hat 12 gleich grosse Felder. Wie viele müssen dort rot sein, damit die roten Flächen gleich gross sind?",
  "id": "modul-v1-B-ma-5-teilen",
  "wege": [
   {
    "text": "Bei acht roten Feldern bleiben vier freie. Teile die zwölf Felder in vier gleich grosse Gruppen. Ist eine Gruppe vier Felder gross?",
    "wahl": "8"
   },
   {
    "text": "Sechs von zwölf Feldern sind die Hälfte. Ist beim ersten Rechteck mit drei roten Feldern von insgesamt vier mehr oder weniger als die Hälfte rot?",
    "wahl": "6"
   }
  ]
 },
 {
  "frage": "Um ein rechteckiges Bild von 30 cm mal 20 cm kommt ein Band. Es soll einmal ohne Überlappung um den Rand reichen. Wie lang muss es sein?",
  "id": "modul-v1-A-ma-5-umfang",
  "wege": [
   {
    "text": "Lege 50 cm an einer langen und einer kurzen Seite entlang. Wie viele Seiten haben jetzt noch kein Band?",
    "wahl": "50 cm"
   },
   {
    "text": "30 mal 20 zählt die Quadratzentimeter im Bild. Für das Band gehst du nur am Rand entlang. Wie viele Zentimeter sind das?",
    "wahl": "600 cm"
   }
  ]
 },
 {
  "frage": "Zwei Beete messen 6 m mal 4 m und 8 m mal 3 m. Was ist bei beiden gleich?",
  "id": "modul-v1-B-ma-5-umfang",
  "wege": [
   {
    "text": "Vergleiche einmal rundherum. Beim ersten Beet rechnest du 2 × 10 m und beim zweiten 2 × 11 m. Stimmen die Längen überein?",
    "wahl": "Der Umfang"
   },
   {
    "text": "Markiere bei jedem Beet die grössere der beiden Längen. Vergleiche 6 m und 8 m direkt.",
    "wahl": "Die längere Seite"
   }
  ]
 },
 {
  "frage": "Eine Druckerei packt 8 Stapel mit je 49 Karten. Welche Rechnung nutzt die Nähe zu 50 richtig?",
  "id": "modul-v1-A-ma-5-reihen",
  "wege": [
   {
    "text": "Lege acht Stapel mit je 50 Karten. Nimm nur aus dem ersten Stapel eine Karte weg. Wie viele Stapel haben noch 50 Karten?",
    "wahl": "8 × 50 − 1"
   },
   {
    "text": "Vergleiche 49 mit 50. Musst du aus jedem vollen Fünfzigerstapel eine Karte wegnehmen oder eine dazulegen?",
    "wahl": "8 × 50 + 8"
   }
  ]
 },
 {
  "frage": "In drei Runden sollen im Durchschnitt 12 Punkte erreicht werden. In den ersten beiden Runden gab es 8 und 15 Punkte. Wie viele braucht es in der dritten Runde?",
  "id": "modul-v1-B-ma-5-reihen",
  "wege": [
   {
    "text": "Für 12 Punkte pro Runde fehlen nach der ersten Runde vier Punkte. Die zweite bringt drei mehr als 12. Kannst du in der dritten unter 12 bleiben?",
    "wahl": "11"
   },
   {
    "text": "Mit den ersten zwei Runden hast du 23 statt 24 Punkte. Holst du den fehlenden Punkt mit genau 12 in der letzten Runde auf?",
    "wahl": "12"
   }
  ]
 },
 {
  "frage": "Drei gleiche Hefte kosten zusammen Fr. 7.50. Wie viel kosten fünf solche Hefte zum gleichen Stückpreis?",
  "id": "modul-v1-A-mathematik-5-komma-zusatz",
  "wege": [
   {
    "text": "Berechne aus den drei Heften den Stückpreis. Prüfe dann, wie viele Hefte du mit Fr. 10 zu diesem Preis bekommst.",
    "wahl": "Fr. 10.00"
   },
   {
    "text": "Fr. 15 sind zweimal Fr. 7.50. Wie viele Hefte erhältst du, wenn du zwei Dreiergruppen kaufst?",
    "wahl": "Fr. 15.00"
   }
  ]
 },
 {
  "frage": "Eine Vorstellung beginnt um 14.38 Uhr und endet um 15.12 Uhr. Wie lange dauert sie?",
  "id": "modul-v1-B-mathematik-5-komma-zusatz",
  "wege": [
   {
    "text": "74 Minuten sind mehr als eine Stunde. Eine Stunde nach Beginn ist es schon 15.38 Uhr. Ist die Vorstellung dann noch im Gang?",
    "wahl": "74 Minuten"
   },
   {
    "text": "Zähle von 14.38 Uhr genau 26 Minuten vorwärts. Du kommst bis 15.04 Uhr. Wie lange fehlt noch bis zum Ende?",
    "wahl": "26 Minuten"
   }
  ]
 },
 {
  "frage": "Vier Messbecher enthalten 15 ml, 18 ml, 20 ml und 27 ml. Wie viel enthält jeder nach einem gleichmässigen Ausgleich?",
  "id": "modul-v1-A-ma-6-mittelwert",
  "wege": [
   {
    "text": "Vier Portionen zu 19 ml ergeben 76 ml. Zähle den Inhalt vor dem Verteilen zusammen. Bleibt bei diesem Vorschlag etwas übrig?",
    "wahl": "19 ml"
   },
   {
    "text": "Vier Portionen zu 21 ml brauchen 84 ml. Vergleiche diese Menge mit dem Inhalt aller vier Becher vor dem Ausgleich.",
    "wahl": "21 ml"
   }
  ]
 },
 {
  "frage": "Freiwilliger Zusatz. Fünf Türme sind 9, 5, 20, 8 und 3 cm hoch. Der höchste wächst um 10 cm. Was geschieht mit dem Median, also dem mittleren Wert der geordneten Liste?",
  "id": "modul-v1-B-ma-6-mittelwert",
  "wege": [
   {
    "text": "Der höchste Turm bleibt nach dem Wachsen der letzte in der geordneten Reihe. Kommt die Zahl 10 als Höhe des mittleren Turms überhaupt vor?",
    "wahl": "Er steigt auf 10 cm."
   },
   {
    "text": "Zähle die Türme, die kleiner als 9 cm sind. Hat ein mittlerer Turm bei fünf Türmen wirklich drei kleinere vor sich?",
    "wahl": "Er bleibt bei 9 cm."
   }
  ]
 },
 {
  "frage": "Im Plan ist ein Zimmer 7 cm lang und 4 cm breit. Jeder Zentimeter im Plan entspricht 1 m im Zimmer. Welchen Flächeninhalt hat der Boden?",
  "id": "modul-v1-A-mathematik-6-plaene-zusatz",
  "wege": [
   {
    "text": "7 + 4 + 7 + 4 misst den Rand in Metern. Zeichne stattdessen ein Gitter aus Quadraten von je einem Quadratmeter. Wie viele passen hinein?",
    "wahl": "22 m²"
   },
   {
    "text": "7 + 4 ergibt die Länge von zwei Wänden zusammen. Wie viele Quadratmeter sind es, wenn du vier Reihen mit je sieben Quadratmetern auslegst?",
    "wahl": "11 m²"
   }
  ]
 },
 {
  "frage": "Eine rechteckige Wand ist 6 m breit und 3 m hoch. Ein Drittel der Fläche ist schon gestrichen. Wie viel bleibt zu streichen?",
  "id": "modul-v1-B-mathematik-6-plaene-zusatz",
  "wege": [
   {
    "text": "Markiere eines von drei gleich grossen Feldern als gestrichen. Die 6 m² gehören zu diesem Feld. Wie viele Felder sind noch frei?",
    "wahl": "6 m²"
   },
   {
    "text": "18 m² decken die ganze Wand ab. Teile sie in drei gleiche Flächen. Ziehe die schon bemalte Fläche von der Gesamtfläche ab.",
    "wahl": "18 m²"
   }
  ]
 },
 {
  "frage": "Eine Maschine verteilt 864 Teile gleichmässig auf 8 Beutel. Welche Multiplikation prüft die richtige Anzahl pro Beutel?",
  "id": "modul-v1-A-ma-6-reihen",
  "wege": [
   {
    "text": "Acht Beutel mit je 18 Teilen fassen nur 144 Teile. Würden schon 100 Teile pro Beutel für alle 864 reichen?",
    "wahl": "8 × 18 = 144"
   },
   {
    "text": "Bei 180 Teilen pro Beutel brauchst du für fünf Beutel schon 900 Teile. Kannst du mit 864 alle acht so füllen?",
    "wahl": "8 × 180 = 1'440"
   }
  ]
 },
 {
  "frage": "Welche Zahl gehört in die Lücke, damit beide Seiten gleich gross sind? 680 + 245 = 700 + □",
  "id": "modul-v1-B-ma-6-reihen",
  "wege": [
   {
    "text": "Rechne rechts 700 + 265. Vergleiche das Ergebnis mit 680 + 245. Was geschieht, wenn du beide Zahlen um 20 erhöhst?",
    "wahl": "265"
   },
   {
    "text": "Streiche auf beiden Seiten die gleichen 245 weg. Sind 680 und 700 gleich gross? Wie viel musst du rechts ausgleichen?",
    "wahl": "245"
   }
  ]
 },
 {
  "frage": "Vier gleiche Tageskarten kosten Fr. 36. Eine Gruppe kauft sieben Karten zum gleichen Stückpreis und zahlt mit Fr. 100. Wie viel Rückgeld gibt es?",
  "id": "modul-v1-A-ma-6-preise",
  "wege": [
   {
    "text": "Fr. 63 sind der Preis der sieben Karten. Prüfe mit einer Addition, wie viel zu diesem Preis noch bis Fr. 100 fehlt.",
    "wahl": "Fr. 63"
   },
   {
    "text": "Bei Fr. 28 Rückgeld kosten die Karten Fr. 72. Das sind zwei Vierergruppen zu Fr. 36. Wie viele Karten kauft die Gruppe?",
    "wahl": "Fr. 28"
   }
  ]
 },
 {
  "frage": "Der erste Zug fährt um 9.48 Uhr ab und ist 37 Minuten unterwegs. Nach 12 Minuten Umsteigezeit folgt eine Fahrt von 46 Minuten. Wann bist du am Ziel?",
  "id": "modul-v1-B-ma-6-preise",
  "wege": [
   {
    "text": "Gehe von 11.11 Uhr die 46 Minuten der zweiten Fahrt zurück. Bleibt zwischen der Ankunft um 10.25 Uhr und dieser Abfahrt Zeit zum Umsteigen?",
    "wahl": "Um 11.11 Uhr"
   },
   {
    "text": "Gehe von 11.35 Uhr die letzte Fahrt zurück bis 10.49 Uhr. Wie viele Minuten liegen zwischen 10.25 und 10.49 Uhr? Passen sie zur Umsteigezeit?",
    "wahl": "Um 11.35 Uhr"
   }
  ]
 },
 {
  "frage": "Welches Wort beginnt mit dem gleichen Laut wie «Mond»?",
  "id": "modul-v1-A-deutsch-1-laute-zusatz",
  "wege": [
   {
    "text": "Lege die Hand vor den Mund. Bei «Hund» hauchst du am Anfang. Wie sind deine Lippen beim Start von «Mond»?",
    "wahl": "Hund"
   },
   {
    "text": "Lass das R in «Reis» lange klingen. Passt dieses R auch vorne zu «Mond»?",
    "wahl": "Reis"
   }
  ]
 },
 {
  "frage": "Was reimt sich auf «Bein»?",
  "id": "modul-v1-B-deutsch-1-laute-zusatz",
  "wege": [
   {
    "text": "Sag «Bein» und «Bett» ohne das B. Klingen «ein» und «ett» gleich?",
    "wahl": "Bett"
   },
   {
    "text": "Zieh das O in «Boot» lang. Hörst du in «Bein» auch ein langes O?",
    "wahl": "Boot"
   }
  ]
 },
 {
  "frage": "Bei welchem Wort klatschst du drei Silben?",
  "id": "modul-v1-A-deutsch-1-silben-v1",
  "wege": [
   {
    "text": "Zeige für «Bir» einen Finger und für «ne» einen zweiten. Hörst du noch einen dritten Teil?",
    "wahl": "Birne"
   },
   {
    "text": "Sag «Brot» in einem Schwung. Kannst du das Wort in drei Silben aufteilen?",
    "wahl": "Brot"
   }
  ]
 },
 {
  "frage": "«Der Frosch sitzt. Die Ente schwimmt.» Wer sitzt?",
  "id": "modul-v1-B-deutsch-1-silben-v1",
  "wege": [
   {
    "text": "Lies nur «Die Ente schwimmt.» Was tut die Ente laut diesem Satz?",
    "wahl": "Die Ente"
   },
   {
    "text": "Lies die beiden Sätze. Bei welchem Tier steht «sitzt», bei welchem «schwimmt»?",
    "wahl": "Beide Tiere"
   }
  ]
 },
 {
  "frage": "Im Korb liegen ein grüner Apfel, eine grüne Birne und ein roter Apfel. Welche Beschreibung meint nur die Birne?",
  "id": "modul-v1-A-deutsch-2-nomen-zusatz",
  "wege": [
   {
    "text": "Auch ein Apfel ist grün. Wie viele Früchte passen zu «die grüne Frucht»?",
    "wahl": "Die grüne Frucht"
   },
   {
    "text": "Lies nach, welche Farbe die Birne hat. Passt «rot» dazu?",
    "wahl": "Der rote Apfel"
   }
  ]
 },
 {
  "frage": "Ein Blatt liegt im Heft. Nun kommen weitere dazu. Welches Wort passt in die Lücke? «Im Heft liegen viele …»",
  "id": "modul-v1-B-deutsch-2-nomen-zusatz",
  "wege": [
   {
    "text": "«Ein Blatt» passt zu einem einzigen Blatt. Welches Wort zeigt, dass du nun mehrere im Heft hast?",
    "wahl": "Blatt"
   },
   {
    "text": "Die Endung «er» passt schon. Was passiert mit dem a in «Blatt», wenn du mehrere meinst?",
    "wahl": "Blatter"
   }
  ]
 },
 {
  "frage": "«Bevor ich den Brief einwerfe, klebe ich die Marke auf.» Was geschieht zuerst?",
  "id": "modul-v1-A-deutsch-2-ablauf-v1",
  "wege": [
   {
    "text": "Stell dir vor, der Brief ist schon im Kasten. Kannst du jetzt die Marke noch aufkleben?",
    "wahl": "Der Brief wird eingeworfen."
   },
   {
    "text": "Lies den Satz mit «während» statt «bevor». Bei welchem Wort können beide Dinge zur gleichen Zeit geschehen?",
    "wahl": "Beides geschieht gleichzeitig."
   }
  ]
 },
 {
  "frage": "Die Antwort lautet «Nach dem Frühstück». Welche Frage passt dazu?",
  "id": "modul-v1-B-deutsch-2-ablauf-v1",
  "wege": [
   {
    "text": "Auf «Was packst du?» könntest du ein Ding nennen. Ist «nach dem Frühstück» etwas, das du einpacken kannst?",
    "wahl": "Was packst du in die Tasche?"
   },
   {
    "text": "«Wo» fragt nach einem Ort. Kannst du aus «nach dem Frühstück» erfahren, an welchem Ort die Tasche liegt?",
    "wahl": "Wo liegt die Tasche?"
   }
  ]
 },
 {
  "frage": "Aus «Ich zeichne einen Stern» wird «Wir zeichnen einen Stern». Welches Wort ist im ersten Satz das Verb?",
  "id": "modul-v1-A-deutsch-3-verb-v1",
  "wege": [
   {
    "text": "«Stern» bleibt in beiden Sätzen gleich. Frag dich, was du mit dem Stern im ersten Satz machst.",
    "wahl": "Stern"
   },
   {
    "text": "Lies «einen Stern» in beiden Sätzen. Welches Wort direkt vor diesen zwei Wörtern ändert seine Endung?",
    "wahl": "einen"
   }
  ]
 },
 {
  "frage": "In einer Anleitung fehlt ein Schritt. «Nimm einen Stift. … Jetzt ist der Kreis auf dem Papier zu sehen.» Welcher Auftrag passt?",
  "id": "modul-v1-B-deutsch-3-verb-v1",
  "wege": [
   {
    "text": "Stell dir vor, du legst das leere Papier weg. Wie kommt nun mit dem Stift ein Kreis darauf?",
    "wahl": "Lege das Papier weg."
   },
   {
    "text": "Du weisst nach dem Zählen, wie viele Stifte da sind. Welche Spur ist dadurch auf dem Papier entstanden?",
    "wahl": "Zähle die Stifte."
   }
  ]
 },
 {
  "frage": "Eine Schnecke erzählt selbst von ihrem Weg. Welcher Satz passt zu ihrer Stimme?",
  "id": "modul-v1-A-deutsch-3-perspektive-v1",
  "wege": [
   {
    "text": "Lies «Die Schnecke trägt ihr Haus». Wie würdest du «die Schnecke» ersetzen, wenn du selbst die Schnecke wärst?",
    "wahl": "Die Schnecke trägt ihr Haus."
   },
   {
    "text": "«Kleine Schnecke» ist eine Anrede. Spricht hier die Schnecke selbst oder spricht jemand zu ihr?",
    "wahl": "Du trägst dein Haus, kleine Schnecke."
   }
  ]
 },
 {
  "frage": "Eine Postkarte beginnt mit «Liebe Klasse, heute habe ich im Museum ein riesiges Rad gesehen.» Wer schreibt hier aus der eigenen Sicht?",
  "id": "modul-v1-B-deutsch-3-perspektive-v1",
  "wege": [
   {
    "text": "Frage «Was habe ich gesehen?» Das Rad ist die Antwort darauf. Wer hat es im Museum entdeckt?",
    "wahl": "Das riesige Rad"
   },
   {
    "text": "Lies «Liebe Klasse» wie eine Begrüssung. Wer wird hier angesprochen und wer sagt «ich»?",
    "wahl": "Die ganze Klasse"
   }
  ]
 },
 {
  "frage": "Was für ein Ding ist eine «Gartentür»?",
  "id": "modul-v1-A-deutsch-3-wortbau-v1",
  "wege": [
   {
    "text": "Zerlege das Wort in «Garten» und «Tür». Was lässt sich öffnen und schliessen?",
    "wahl": "Ein Garten"
   },
   {
    "text": "Suche die Teile «Tor» und «Bogen» im Wort «Gartentür». Welches Ding steht dort tatsächlich am Schluss?",
    "wahl": "Ein Torbogen"
   }
  ]
 },
 {
  "frage": "Wie findest du heraus, welcher Buchstabe bei «Hun…» am Ende fehlt, wenn das Tier gemeint ist?",
  "id": "modul-v1-B-deutsch-3-wortbau-v1",
  "wege": [
   {
    "text": "«Bellen» beschreibt, was das Tier tut. Beginnt dieses Wort auch mit «Hun»? Wie nennst du zwei dieser Tiere?",
    "wahl": "Ich sage «bellen»."
   },
   {
    "text": "«Tier» passt auch zu einer Schnecke. Sag das gesuchte Wort in der Mehrzahl. Welchen Laut hörst du gleich nach «Hun»?",
    "wahl": "Ich sage «Tier»."
   }
  ]
 },
 {
  "frage": "«Im Hof ist der Schnee voller Spuren. Neben dem Zaun liegen eine rote Mütze und zwei kleine Schneebälle.» Was steht sicher im Text?",
  "id": "modul-v1-A-deutsch-4-hinweis-v1",
  "wege": [
   {
    "text": "Was steht über die Mütze im Text? Erfährst du, wie sie zum Zaun kam oder wem sie gehört?",
    "wahl": "Ein Kind hat die Mütze verloren."
   },
   {
    "text": "Wo nennt der Text eine Tageszeit für den Schneefall? Könnten die Spuren auch nach Schnee am Morgen entstanden sein?",
    "wahl": "Der Schnee fiel in der Nacht."
   }
  ]
 },
 {
  "frage": "«Im Frühling legten wir einen Teich an. Im Juni sahen wir Kaulquappen. Im Herbst zählten wir die ersten kleinen Frösche.» Welche Überschrift passt zum ganzen Bericht?",
  "id": "modul-v1-B-deutsch-4-hinweis-v1",
  "wege": [
   {
    "text": "Zu welcher Stelle passt «im Juni»? Prüfe, ob auch die Frösche im Herbst noch zu diesem Nachmittag gehören.",
    "wahl": "Ein Nachmittag im Juni"
   },
   {
    "text": "Lies den ersten Satz nach. Was hat die Gruppe im Frühling angelegt? Kommt überhaupt ein Vogelhaus vor?",
    "wahl": "Der Bau eines Vogelhauses"
   }
  ]
 },
 {
  "frage": "«Der Wind wehte. Das Boot … langsam ans Ufer.» Welche Form führt die Geschichte im Präteritum weiter?",
  "id": "modul-v1-A-deutsch-4-zeit-v1",
  "wege": [
   {
    "text": "Sprich «Jetzt treibt das Boot ans Ufer». Das geschieht gerade. Wie erzählst du es passend zum vergangenen Geschehen im ersten Satz?",
    "wahl": "treibt"
   },
   {
    "text": "«Wird treiben» kündigt an, was erst geschehen wird. In welche Richtung auf der Zeitlinie weist «wehte»?",
    "wahl": "wird treiben"
   }
  ]
 },
 {
  "frage": "«Der Pfad war steil. Schon nach wenigen Schritten waren wir ausser Atem.» Welches Wort kann hier «Pfad» ersetzen?",
  "id": "modul-v1-B-deutsch-4-zeit-v1",
  "wege": [
   {
    "text": "Ein Bach ist ein Gewässer. Welches Wort bezeichnet wie «Pfad» einen Streifen Boden, auf dem du gehen kannst?",
    "wahl": "Bach"
   },
   {
    "text": "Ein Gipfel ist der höchste Punkt. Unterscheide das mögliche Ziel der Gruppe von der Strecke, auf der sie unterwegs ist.",
    "wahl": "Gipfel"
   }
  ]
 },
 {
  "frage": "«Im Leseraum gibt es 14 Kissen. Dort sitzt man am gemütlichsten. Die Farben gefallen mir.» Welche Aussage lässt sich durch Zählen prüfen?",
  "id": "modul-v1-A-deutsch-5-fakten-zusatz",
  "wege": [
   {
    "text": "Was müsstest du zählen, um «am gemütlichsten» zu prüfen? Könnte jemand trotz gleich vieler Kissen anders urteilen?",
    "wahl": "Der Raum ist am gemütlichsten."
   },
   {
    "text": "Du kannst die verschiedenen Farben zählen. Zeigt dir ihre Anzahl auch, ob sie jemand schön findet?",
    "wahl": "Die Farben sind schön."
   }
  ]
 },
 {
  "frage": "Ein Kind sagt «Ich mag den Schulhof, weil man dort Ball spielen kann.» Ein anderes sagt «Mir fehlt dort ein ruhiger Platz.» Welche Notiz hält beide Stimmen fest?",
  "id": "modul-v1-B-deutsch-5-fakten-zusatz",
  "wege": [
   {
    "text": "Lies die zweite Aussage. Steht dort etwas über mehr Ballspiele? Was kannst du also über «alle» sagen?",
    "wahl": "Alle wollen mehr Ballspiele"
   },
   {
    "text": "Lies den Anfang der ersten Aussage laut. Passt «niemand» zu «Ich mag den Schulhof»?",
    "wahl": "Niemand mag den Schulhof"
   }
  ]
 },
 {
  "frage": "«Die Füchsin ruft ihre Jungen. Sie kommen aus dem Bau.» Auf wen bezieht sich «sie» im zweiten Satz?",
  "id": "modul-v1-A-deutsch-5-bezug-v1",
  "wege": [
   {
    "text": "Setze «die Füchsin» für «sie» ein. Heisst es «die Füchsin kommen» oder «die Füchsin kommt»?",
    "wahl": "Auf die Füchsin"
   },
   {
    "text": "«Aus dem Bau» nennt den Ort. Wer verlässt ihn? Suche im ersten Satz eine Gruppe, zu der «kommen» passt.",
    "wahl": "Auf den Bau"
   }
  ]
 },
 {
  "frage": "Welche Fassung verbindet den Grund mit der Handlung und setzt das Komma richtig?",
  "id": "modul-v1-B-deutsch-5-bezug-v1",
  "wege": [
   {
    "text": "Sprich den kurzen Satz «Wir flüstern» für sich. Gehört das Komma mitten in diesen Satz oder an den Übergang zum Grund?",
    "wahl": "Wir, flüstern weil das Baby schläft."
   },
   {
    "text": "Lass «das Baby schläft» zusammen. Mit welchem Wort beginnt der ganze Teil, der das Flüstern erklärt?",
    "wahl": "Wir flüstern weil das Baby, schläft."
   }
  ]
 },
 {
  "frage": "Für das Schulfest ist der Ort geändert worden. Der erste Flyer nennt die Wiese. Eine neuere Mitteilung des Festteams nennt ausdrücklich die Turnhalle als Ersatz. Welchen Ort trägst du im aktuellen Plan ein?",
  "id": "modul-v1-A-deutsch-6-quellen-zusatz",
  "wege": [
   {
    "text": "Die Wiese steht auf dem ersten Flyer. Prüfe in der neueren Mitteilung, ob diese Ortsangabe noch gilt.",
    "wahl": "Die Wiese"
   },
   {
    "text": "Vergleiche «als Ersatz» mit «zusätzlich». Welche Formulierung würde auf zwei Orte gleichzeitig hinweisen?",
    "wahl": "Beide Orte zugleich"
   }
  ]
 },
 {
  "frage": "Die Rückgabekiste ist an vier von fünf Tagen vor Mittag voll. Welche Begründung stützt den Vorschlag, eine zweite Kiste aufzustellen?",
  "id": "modul-v1-B-deutsch-6-quellen-zusatz",
  "wege": [
   {
    "text": "Stell dir die Kiste vor Mittag voll vor. Welches Problem löst ein schöneres Aussehen für die nächste Rückgabe?",
    "wahl": "Zwei Kisten sehen einfach besser aus."
   },
   {
    "text": "Decke den Teil vor «weil» ab. Was erfährst du im Rest über den Platz für weitere Rückgaben?",
    "wahl": "Eine zweite Kiste ist gut, weil zwei Kisten gut sind."
   }
  ]
 },
 {
  "frage": "«Der Torwart blickt auf die Uhr und winkt zur Bank.» Welche Aussage unterscheidet Beobachtung und Vermutung korrekt?",
  "id": "modul-v1-A-deutsch-6-sicht-v1",
  "wege": [
   {
    "text": "Suche im Text ein Zeichen, das eine Verletzung eindeutig belegt. Könnte ein unverletzter Torwart auch winken?",
    "wahl": "Er ist sicher verletzt und verlangt Hilfe."
   },
   {
    "text": "Ein Blick auf die Uhr ist auch mitten im Spiel möglich. Wo steht, dass die Spielzeit schon abgelaufen ist?",
    "wahl": "Das Spiel ist ganz bestimmt zu Ende."
   }
  ]
 },
 {
  "frage": "«Die Malerin zeigt der Besucherin ihr Bild.» Das Bild gehört der Besucherin. Welche Fassung macht das eindeutig?",
  "id": "modul-v1-B-deutsch-6-sicht-v1",
  "wege": [
   {
    "text": "Lies «ihr eigenes Bild» erst als Bild der Malerin und dann als Bild der Besucherin. Welche Wörter schliessen die Malerin als Besitzerin aus?",
    "wahl": "Die Malerin zeigt der Besucherin ihr eigenes Bild."
   },
   {
    "text": "In «Sie zeigt ihr das Bild» steht «ihr» für die Person, die das Bild zu sehen bekommt. Wo steht, wem es gehört?",
    "wahl": "Sie zeigt ihr das Bild."
   }
  ]
 },
 {
  "frage": "Auf einer Suchkarte steht «Find the yellow duck.» Was suchst du?",
  "id": "modul-v1-A-englisch-3-farbe-v1",
  "wege": [
   {
    "text": "Das Tier stimmt schon. Eine grüne Ente wäre «the green duck». Steht auf der Karte «green» oder «yellow»?",
    "wahl": "Eine grüne Ente"
   },
   {
    "text": "Die Farbe passt. Bei einem Fisch würdest du «fish» lesen. Welches Tier nennt die Karte mit «duck»?",
    "wahl": "Einen gelben Fisch"
   }
  ]
 },
 {
  "frage": "Eine Spielfigur hört «Clap twice!» Was soll sie tun?",
  "id": "modul-v1-B-englisch-3-farbe-v1",
  "wege": [
   {
    "text": "Einmal klatschen wäre «Clap once!» Vergleiche «once» mit «twice». Wie oft klatscht die Figur?",
    "wahl": "Einmal klatschen"
   },
   {
    "text": "Die Zahl stimmt. Zum Springen würde die Figur «Jump!» hören. Was macht sie bei «Clap!» mit den Händen?",
    "wahl": "Zweimal springen"
   }
  ]
 },
 {
  "frage": "Du kommst am Morgen in die Klasse. Welcher Gruss nennt auch die Tageszeit?",
  "id": "modul-v1-A-englisch-3-gruss-v1",
  "wege": [
   {
    "text": "Stell dir vor, du hörst nur «Hello!» Kannst du daran hören, dass es gerade Morgen ist?",
    "wahl": "Hello!"
   },
   {
    "text": "«Night» ist die Nacht. Welches Wort würde den Morgen nennen, wenn du in die Klasse kommst?",
    "wahl": "Good night!"
   }
  ]
 },
 {
  "frage": "Eine Handpuppe erzählt «I like bread and cheese.» Was mag sie?",
  "id": "modul-v1-B-englisch-3-gruss-v1",
  "wege": [
   {
    "text": "«Bread» passt. Für Reis müsste die Puppe «rice» sagen. Was mag sie laut dem Wort «cheese» dazu?",
    "wahl": "Brot und Reis"
   },
   {
    "text": "Käse passt schon. Vergleiche das erste Lebensmittel mit «apples». Hat die Puppe von Äpfeln gesprochen?",
    "wahl": "Äpfel und Käse"
   }
  ]
 },
 {
  "frage": "Am Schalter hörst du «We need thirteen tickets, please.» Wie viele Billette werden bestellt?",
  "id": "modul-v1-A-englisch-4-zahl-v1",
  "wege": [
   {
    "text": "Sprich «thirteen» und «thirty» nacheinander. Bei welchem Zahlwort hörst du am Schluss ein n?",
    "wahl": "30"
   },
   {
    "text": "Zwölf würdest du als «twelve» hören. Zähle auf Englisch von «twelve» einen Schritt weiter. Welches Wort hörst du am Schalter?",
    "wahl": "12"
   }
  ]
 },
 {
  "frage": "«I have a pencil. I need a ruler.» Welche Bitte passt zu dem Gegenstand, der fehlt?",
  "id": "modul-v1-B-englisch-4-zahl-v1",
  "wege": [
   {
    "text": "Lies den Satz mit «pencil». Steht der Bleistift bei «I have» oder bei «I need»?",
    "wahl": "A pencil, please."
   },
   {
    "text": "Suche «water» in der Aussage. Was folgt wirklich auf «I need a»?",
    "wahl": "A glass of water, please."
   }
  ]
 },
 {
  "frage": "Ein Zettel verrät «The bag is under the seat.» Wo findest du die Tasche?",
  "id": "modul-v1-A-englisch-4-lage-v1",
  "wege": [
   {
    "text": "«Auf dem Sitz» wäre «on the seat». Lies die Stelle mit «under» und suche auf der anderen Seite der Sitzfläche.",
    "wahl": "Auf dem Sitz"
   },
   {
    "text": "Für «neben» würdest du «next to» lesen. Sollst du bei «under» seitlich suchen oder tiefer als die Sitzfläche?",
    "wahl": "Neben dem Sitz"
   }
  ]
 },
 {
  "frage": "«It is sunny, but I can’t swim.» Welche zwei Angaben stimmen?",
  "id": "modul-v1-B-englisch-4-lage-v1",
  "wege": [
   {
    "text": "Lies «I can’t swim» als «I cannot swim». Welcher Teil von «cannot» fehlt in der Aussage «Ich kann schwimmen»?",
    "wahl": "Es ist sonnig. Ich kann schwimmen."
   },
   {
    "text": "Die Aussage zum Schwimmen passt. Bei Wolken würde dort «cloudy» stehen. Welches Wetter zeigt «sunny» an?",
    "wahl": "Es ist bewölkt. Ich kann nicht schwimmen."
   }
  ]
 },
 {
  "frage": "Die Wegbeschreibung ist zu schnell. Wie bittest du ausdrücklich um langsameres Sprechen?",
  "id": "modul-v1-A-englisch-5-help-zusatz",
  "wege": [
   {
    "text": "Stell dir vor, du hörst denselben Satz nochmals genauso schnell. Ist die Bitte mit «again» damit schon erfüllt? Was fehlt für das Tempo?",
    "wahl": "Could you say that again, please?"
   },
   {
    "text": "Bei «turn left» geht es ums Linksabbiegen. Welcher Teil deiner Bitte müsste sich auf das Sprechen beziehen?",
    "wahl": "Could you turn left, please?"
   }
  ]
 },
 {
  "frage": "Für einen Spielplan gilt «Go straight, then turn right.» Welchen Weg zeichnest du, wenn oben geradeaus ist?",
  "id": "modul-v1-B-englisch-5-help-zusatz",
  "wege": [
   {
    "text": "Decke den Teil nach dem Komma ab. Zeigt dein erster Pfeil bei «Go straight» auf diesem Plan nach oben oder nach rechts?",
    "wahl": "Erst nach rechts, dann nach oben"
   },
   {
    "text": "Der erste Pfeil passt. Prüfe die Kurve. Für links müsste dort «turn left» stehen. Lies noch einmal das letzte Wort.",
    "wahl": "Erst nach oben, dann nach links"
   }
  ]
 },
 {
  "frage": "Der Spielplan sagt «Football on Friday at half past four.» Welcher Eintrag passt?",
  "id": "modul-v1-A-englisch-5-days-zusatz",
  "wege": [
   {
    "text": "Halb vier liegt zwischen drei und vier. Beginne bei vier Uhr und gehe eine halbe Stunde vorwärts. Zwischen welchen Stunden landest du?",
    "wahl": "Freitag um halb vier"
   },
   {
    "text": "Die Uhrzeit passt. Donnerstag heisst «Thursday». Welcher Tag folgt darauf und steht mit «Friday» im Plan?",
    "wahl": "Donnerstag um halb fünf"
   }
  ]
 },
 {
  "frage": "Auf dem Platz fragt eine Gruppe «Can you play football on Monday?» Du hast am Montag Zeit und willst mitspielen. Welche Antwort sagt eindeutig zu?",
  "id": "modul-v1-B-englisch-5-days-zusatz",
  "wege": [
   {
    "text": "«Only» heisst hier «nur». Wenn du nur am Donnerstag mitspielen kannst, sagst du damit für Montag zu?",
    "wahl": "I can only play on Thursday."
   },
   {
    "text": "Der Tag stimmt. Lies «No, I can’t» laut. Welche zwei Wörter musst du ändern, damit daraus eine Zusage wird?",
    "wahl": "No, I can’t play on Monday."
   }
  ]
 },
 {
  "frage": "Auf einem Schild steht «The park opens at ten every day except Tuesday.» Was weisst du für Dienstag sicher?",
  "id": "modul-v1-A-englisch-6-ausnahme-v1",
  "wege": [
   {
    "text": "Lies die Regel bis «every day» und dann mit dem Zusatz «except Tuesday». Für welchen Tag kannst du zehn Uhr jetzt nicht mehr eintragen?",
    "wahl": "Der Park öffnet am Dienstag um zehn Uhr."
   },
   {
    "text": "Setze probeweise Donnerstag ein. Gehört dieser Tag zu «every day» oder ist er bei «except» genannt? Was bedeutet das für «nur Dienstag»?",
    "wahl": "Der Park öffnet nur am Dienstag."
   }
  ]
 },
 {
  "frage": "Die Einladung wurde geändert. «Tomorrow, bring your boots but leave your hat at home.» Welche Nachricht gibst du weiter?",
  "id": "modul-v1-B-englisch-6-ausnahme-v1",
  "wege": [
   {
    "text": "Lies die Wörter direkt hinter «bring your». Steht dort «hat» oder «boots»? Prüfe danach, was zu Hause bleibt.",
    "wahl": "Morgen den Hut mitnehmen und die Stiefel zu Hause lassen."
   },
   {
    "text": "Vergleiche «tomorrow» mit «next week». Könntest du ausserdem beide Dinge mitbringen und zugleich «leave your hat at home» befolgen?",
    "wahl": "Nächste Woche beides mitnehmen."
   }
  ]
 },
 {
  "frage": "«Before we boarded the train, we bought bread.» Was passierte zuerst?",
  "id": "modul-v1-A-englisch-6-zeitfolge-v1",
  "wege": [
   {
    "text": "Schiebe «we bought bread» nach vorn. Lies «We bought bread before we boarded the train.» Hatten wir das Brot schon beim Einsteigen?",
    "wahl": "Wir stiegen in den Zug."
   },
   {
    "text": "«Before» heisst «bevor». Stelle dir die beiden Handlungen auf einer Zeitlinie vor. Kann eine vor der anderen und zugleich mit ihr geschehen?",
    "wahl": "Beides geschah gleichzeitig."
   }
  ]
 },
 {
  "frage": "Du möchtest einen Bleistift ausleihen, weil dein eigener kaputt ist. Welche Bitte passt genau?",
  "id": "modul-v1-B-englisch-6-zeitfolge-v1",
  "wege": [
   {
    "text": "«Ruler» bedeutet Lineal. In diesem Satz ist also dein Lineal kaputt. Welchen Gegenstand möchtest du wirklich ausleihen?",
    "wahl": "May I borrow your ruler? Mine is broken."
   },
   {
    "text": "Die Bitte um den Bleistift passt. Welcher Grund folgt darauf? «I like its colour» verrät etwas zur Farbe. Was ist mit deinem eigenen Stift passiert?",
    "wahl": "May I borrow your pencil? I like its colour."
   }
  ]
 },
 {
  "frage": "Eine Puppe kommt am Abend zu Besuch. Welcher Gruss nennt die Tageszeit?",
  "id": "modul-v1-A-franzoesisch-3-gruss-v1",
  "wege": [
   {
    "text": "«Merci» sagst du, wenn du dich bedankst. In welchem Gruss hörst du «soir» für Abend?",
    "wahl": "Merci !"
   },
   {
    "text": "Mit «Au revoir» würdest du dich verabschieden. Was sagt die Puppe, wenn sie am Abend erst ankommt?",
    "wahl": "Au revoir !"
   }
  ]
 },
 {
  "frage": "Im Puppentheater sagt eine Figur «Voici mon frère.» Wen stellt sie vor?",
  "id": "modul-v1-B-franzoesisch-3-gruss-v1",
  "wege": [
   {
    "text": "Für die Schwester hörst du «ma sœur». Vergleiche das mit «mon frère». Wen stellt die Figur vor?",
    "wahl": "Ihre Schwester"
   },
   {
    "text": "«Mein Vater» wäre «mon père». Sprich «père» und «frère» nacheinander. Welches Wort steht im Satz?",
    "wahl": "Ihren Vater"
   }
  ]
 },
 {
  "frage": "Auf einer Bildkarte steht «Je vois un chien noir.» «Noir» bedeutet schwarz. Was passt auf die Karte?",
  "id": "modul-v1-A-franzoesisch-3-animaux-zusatz",
  "wege": [
   {
    "text": "Schwarz stimmt. Für eine Katze würde dort «un chat» stehen. Welches Tier ist mit «un chien» gemeint?",
    "wahl": "Eine schwarze Katze"
   },
   {
    "text": "Der Hund stimmt. Vergleiche Gelb mit der Farbe, die für «noir» angegeben ist. Wie soll das Fell aussehen?",
    "wahl": "Ein gelber Hund"
   }
  ]
 },
 {
  "frage": "Die Spielfigur hört «Montre les oreilles !» Worauf soll sie zeigen?",
  "id": "modul-v1-B-franzoesisch-3-animaux-zusatz",
  "wege": [
   {
    "text": "Die Nase heisst «le nez». Hörst du «le nez» im Auftrag? Welche zwei Körperteile links und rechts am Kopf sind gemeint?",
    "wahl": "Auf die Nase"
   },
   {
    "text": "Bei einer Hand würde es «la main» heissen. «Les» weist hier auf mehrere hin. Womit hört die Figur?",
    "wahl": "Auf die Hand"
   }
  ]
 },
 {
  "frage": "Ein Gast sagt «J’aime les poires.» Welche Frucht mag der Gast?",
  "id": "modul-v1-A-franzoesisch-4-gout-zusatz",
  "wege": [
   {
    "text": "Äpfel heissen «les pommes». Beide Wörter beginnen mit «po». Lies weiter und vergleiche «pommes» mit «poires».",
    "wahl": "Äpfel"
   },
   {
    "text": "Für Trauben würde der Gast von «raisin» sprechen. Welche Frucht nennt er mit «poires»?",
    "wahl": "Trauben"
   }
  ]
 },
 {
  "frage": "Du möchtest am Markt höflich um Brot bitten. Welcher Satz passt?",
  "id": "modul-v1-B-franzoesisch-4-gout-zusatz",
  "wege": [
   {
    "text": "Die Bitte ist höflich. Mit «une pomme» bekommst du aber einen Apfel. Welche zwei Wörter musst du für Brot einsetzen?",
    "wahl": "Je voudrais une pomme, s’il vous plaît."
   },
   {
    "text": "«J’aime la soupe» erzählt, dass du Suppe magst. Welcher Satz bittet mit «je voudrais» um das gesuchte Lebensmittel?",
    "wahl": "J’aime la soupe."
   }
  ]
 },
 {
  "frage": "Die Lehrerin sagt «Ferme ton cahier, puis ouvre le livre.» «Puis» bedeutet dann. Was tust du zuerst?",
  "id": "modul-v1-A-franzoesisch-4-ecole-zusatz",
  "wege": [
   {
    "text": "Das Heft passt. Vergleiche nun «ferme» und «ouvre». Welches davon steht bei «ton cahier»?",
    "wahl": "Ich öffne mein Heft."
   },
   {
    "text": "Zeige auf «ouvre le livre». Steht es vor oder nach «puis»? An welcher Stelle ist also das Buch dran?",
    "wahl": "Ich öffne das Buch."
   }
  ]
 },
 {
  "frage": "«Le livre est derrière le sac.» Wo liegt das Buch?",
  "id": "modul-v1-B-franzoesisch-4-ecole-zusatz",
  "wege": [
   {
    "text": "«In der Tasche» wäre «dans le sac». Vergleiche «dans» mit «derrière». Musst du in die Tasche hineinschauen oder dahinter?",
    "wahl": "In der Tasche"
   },
   {
    "text": "Wenn das Buch auf der Tasche läge, hiesse es «sur le sac». Welches Lagewort steht wirklich vor «le sac»?",
    "wahl": "Auf der Tasche"
   }
  ]
 },
 {
  "frage": "Der Kalender zeigt «mercredi 8 mai». An welchem Wochentag ist der 8. Mai in diesem Kalender?",
  "id": "modul-v1-A-franzoesisch-4-semaine-zusatz",
  "wege": [
   {
    "text": "Montag wäre «lundi». Zähle die Tage ab Montag mit «lundi, mardi, mercredi». An welcher Stelle ist dein Kalendertag?",
    "wahl": "Montag"
   },
   {
    "text": "Für Samstag müsste «samedi» im Kalender stehen. Lies den Anfang von «mercredi». Passt er zu «samedi»?",
    "wahl": "Samstag"
   }
  ]
 },
 {
  "frage": "Auf zwei Karten steht «avril» und «août». Welche Reihenfolge stimmt innerhalb desselben Jahres?",
  "id": "modul-v1-B-franzoesisch-4-semaine-zusatz",
  "wege": [
   {
    "text": "Gehe auf dem Kalender vom Jahresanfang vorwärts. Triffst du «avril» im Frühling oder «août» im Sommer zuerst?",
    "wahl": "Zuerst August, dann April"
   },
   {
    "text": "Beide Namen beginnen mit a. Schau weiter. Welcher Name gehört zum April und welcher zum August?",
    "wahl": "Die Karten nennen denselben Monat."
   }
  ]
 },
 {
  "frage": "Bei einer Einladung steht «Il reste douze places.» «Il reste» bedeutet hier «es bleiben». Wie viele Plätze sind noch frei?",
  "id": "modul-v1-A-franzoesisch-5-menge-v1",
  "wege": [
   {
    "text": "Bei sechs Plätzen würde «six places» auf der Einladung stehen. Welches andere Zahlwort liest du vor «places»?",
    "wahl": "6"
   },
   {
    "text": "Fünfzehn heisst «quinze». Vergleiche den Anfang von «quinze» mit «douze». Welche Zahl kommt direkt nach «onze»?",
    "wahl": "15"
   }
  ]
 },
 {
  "frage": "Du verstehst die Uhrzeit einer Einladung nicht. Wie bittest du die andere Person, sie noch einmal zu sagen?",
  "id": "modul-v1-B-franzoesisch-5-menge-v1",
  "wege": [
   {
    "text": "Mit «venir samedi» fragst du, ob jemand am Samstag kommen kann. Wird die Person gebeten, die genannte Uhrzeit nochmals zu sagen?",
    "wahl": "Tu peux venir samedi ?"
   },
   {
    "text": "«À midi» schlägt schon eine Uhrzeit vor. Du möchtest erst hören, welche Uhrzeit genannt wurde. Welche Bitte passt dazu?",
    "wahl": "Tu peux venir à midi ?"
   }
  ]
 },
 {
  "frage": "«Après le pont, tourne à gauche.» «Le pont» heisst die Brücke. Wann und wohin biegst du ab?",
  "id": "modul-v1-A-franzoesisch-5-ville-zusatz",
  "wege": [
   {
    "text": "Die Richtung stimmt. Für «vor der Brücke» müsste dort «avant le pont» stehen. An welcher Stelle im Weg kommt die Kurve bei «après»?",
    "wahl": "Vor der Brücke links"
   },
   {
    "text": "Der Zeitpunkt passt. Vergleiche «à gauche» mit «à droite». Welche der beiden Richtungen wäre rechts?",
    "wahl": "Nach der Brücke rechts"
   }
  ]
 },
 {
  "frage": "Ein Roboter beschreibt sein Zuhause. «J’habite près du lac.» «Le lac» ist der See. Wo wohnt der Roboter?",
  "id": "modul-v1-B-franzoesisch-5-ville-zusatz",
  "wege": [
   {
    "text": "Suche das Wort «pont» für Brücke. Welchen Ort nennt der Roboter tatsächlich mit «lac»?",
    "wahl": "Auf einer Brücke"
   },
   {
    "text": "«Weit weg vom See» wäre «loin du lac». Vergleiche «loin» mit «près». Ist der See nahe oder fern?",
    "wahl": "Weit weg vom See"
   }
  ]
 },
 {
  "frage": "Eine Meldung lautet «Le bateau ne part pas aujourd’hui. Il part demain.» Wann fährt das Schiff ab?",
  "id": "modul-v1-A-franzoesisch-6-verneinung-v1",
  "wege": [
   {
    "text": "Lass «ne» und «pas» versuchsweise weg. Dann würde das Schiff heute abfahren. Was ändert sich, wenn du beide Wörter wieder einsetzt?",
    "wahl": "Heute"
   },
   {
    "text": "Übermorgen hiesse «après-demain». Steht im zweiten Satz noch «après» vor «demain» oder nur «demain»?",
    "wahl": "Übermorgen"
   }
  ]
 },
 {
  "frage": "Das Fest war für Freitag um zehn Uhr geplant. Nun steht dort «La fête est déplacée à lundi à dix heures.» Was ändert sich?",
  "id": "modul-v1-B-franzoesisch-6-verneinung-v1",
  "wege": [
   {
    "text": "Vergleiche «dix heures» mit zehn Uhr. Lies danach «lundi». Würde dort für Freitag nicht «vendredi» stehen?",
    "wahl": "Nur die Uhrzeit ändert sich."
   },
   {
    "text": "Der Wechsel des Wochentags passt. Schreibe «dix heures» als Uhrzeit mit Ziffern. Weicht sie von zehn Uhr ab?",
    "wahl": "Tag und Uhrzeit ändern sich."
   }
  ]
 },
 {
  "frage": "«Il pleut. Avant de sortir, je prends mon parapluie.» Was geschieht vor dem Hinausgehen?",
  "id": "modul-v1-A-franzoesisch-6-meteo-zusatz",
  "wege": [
   {
    "text": "Der Schirm passt. «Je prends» beschreibt das Nehmen. Wo steht, dass die Person den Schirm jemandem zurückgibt?",
    "wahl": "Ich gebe meinen Schirm zurück."
   },
   {
    "text": "Brot heisst «pain». Vergleiche das Wort mit «parapluie». Welchen Gegenstand nimmt die Person bei Regen mit?",
    "wahl": "Ich kaufe ein Brot."
   }
  ]
 },
 {
  "frage": "«Je reste à la maison parce qu’il fait très froid.» «Je reste à la maison» heisst ich bleibe zu Hause. Welcher Grund wird genannt?",
  "id": "modul-v1-B-franzoesisch-6-meteo-zusatz",
  "wege": [
   {
    "text": "«Très» passt zu «sehr». Vergleiche «froid» und «chaud». Welches Wort würdest du für «heiss» erwarten und welches steht da?",
    "wahl": "Es ist sehr heiss."
   },
   {
    "text": "Bei Regen würde «il pleut» als Grund passen. Was erfährst du mit «très froid» über die Temperatur?",
    "wahl": "Es regnet."
   }
  ]
 },
 {
  "frage": "Die Katze hat vier Beine. Der Spatz hat zwei. Der Hund hat vier. Wer hat gleich viele Beine wie die Katze?",
  "id": "modul-v1-A-nmg-1-sinn-v1",
  "wege": [
   {
    "text": "Zähle beim Spatz bis zwei. Sind zwei genauso viele wie vier?",
    "wahl": "Der Spatz"
   },
   {
    "text": "Der Hund hat vier Beine. Hat auch der Spatz vier Beine?",
    "wahl": "Beide Tiere"
   }
  ]
 },
 {
  "frage": "Im Teich schwimmt ein Fisch. Im Baum sitzt ein Specht. Ein Frosch taucht im Teich. Wen siehst du am selben Ort wie den Fisch?",
  "id": "modul-v1-B-nmg-1-sinn-v1",
  "wege": [
   {
    "text": "Der Specht sitzt im Baum. Wo schwimmt der Fisch?",
    "wahl": "Den Specht"
   },
   {
    "text": "Nenne die beiden Tiere im Teich. Gehört der Vogel im Baum dazu?",
    "wahl": "Beide Tiere"
   }
  ]
 },
 {
  "frage": "Zwei Bilder zeigen eine Blüte. Vor der Schule ist sie zu. In der Pause ist sie offen. Wann siehst du sie offen?",
  "id": "modul-v1-A-nmg-1-pflanze-v1",
  "wege": [
   {
    "text": "Wie sieht die Blüte vor der Schule aus? Ist sie da schon offen?",
    "wahl": "Vor der Schule"
   },
   {
    "text": "Lies «Vor der Schule ist sie zu». Passt dazu eine offene Blüte?",
    "wahl": "Beide Male"
   }
  ]
 },
 {
  "frage": "Du schaust morgens und abends nach der Bohne. Am Morgen hat sie zwei Blätter, am Abend drei. Was hat sich verändert?",
  "id": "modul-v1-B-nmg-1-pflanze-v1",
  "wege": [
   {
    "text": "Wenn von zwei Blättern eines wegfällt, bleibt eines. Wie viele siehst du am Abend?",
    "wahl": "Ein Blatt weniger"
   },
   {
    "text": "Stell dir zwei Blätter und darunter drei vor. Haben alle unten ein Blatt darüber?",
    "wahl": "Gleich viele Blätter"
   }
  ]
 },
 {
  "frage": "Am Morgen steht das Wasser im Glas beim ersten Strich. Am Mittag steht es einen Strich höher. Was weisst du sicher?",
  "id": "modul-v1-A-nmg-2-wasser-v1",
  "wege": [
   {
    "text": "Wo steht, ob es geregnet hat? Genügt dafür ein Blick auf den Wasserstand?",
    "wahl": "Es hat geregnet."
   },
   {
    "text": "Kannst du an den Strichen erkennen, ob jemand Wasser ins Glas gegossen hat?",
    "wahl": "Jemand hat Wasser dazugegeben."
   }
  ]
 },
 {
  "frage": "Um 8 Uhr hängt ein Band still. Um 9 Uhr flattert es. Um 10 Uhr hängt es still. Wann hast du eine Bewegung gesehen?",
  "id": "modul-v1-B-nmg-2-wasser-v1",
  "wege": [
   {
    "text": "Lies, wie das Band um 8 und um 10 Uhr hängt. Bewegt sich ein stilles Band?",
    "wahl": "Um 8 und um 10 Uhr"
   },
   {
    "text": "Prüfe schon den ersten Blick. Flattert das Band um 8 Uhr?",
    "wahl": "Bei allen drei Blicken"
   }
  ]
 },
 {
  "frage": "Auf dem Plan geht es vom Tor zuerst am Teich und dann am Turm vorbei zur Bank. Woran kommst du auf demselben Weg zurück zuerst vorbei?",
  "id": "modul-v1-A-nmg-2-karte-v1",
  "wege": [
   {
    "text": "Auf dem Hinweg kommt nach dem Teich noch etwas. Daran musst du auf dem Rückweg zuerst vorbei. Was ist es?",
    "wahl": "Am Teich"
   },
   {
    "text": "Das Tor ist das Ziel des Rückwegs. Was liegt zwischen der Bank und diesem Ziel?",
    "wahl": "Am Tor"
   }
  ]
 },
 {
  "frage": "Auf dem Plan ist die Wiese zwei Felder rechts vom Haus. Die Brücke ist ein Feld über der Wiese. Wie kommst du von der Brücke über die Wiese zum Haus?",
  "id": "modul-v1-B-nmg-2-karte-v1",
  "wege": [
   {
    "text": "Die Brücke liegt über der Wiese. Führt ein Schritt nach oben zur Wiese oder weiter weg?",
    "wahl": "Eins hinauf, zwei nach links"
   },
   {
    "text": "Vom Haus ging es nach rechts zur Wiese. In welche Richtung geht es zurück?",
    "wahl": "Eins hinunter, zwei nach rechts"
   }
  ]
 },
 {
  "frage": "Du vermutest, dass ein Spielauto nach der Rampe auf Filz weiter rollt als auf Holz. Bei welchem Versuch ändert sich nur der Boden?",
  "id": "modul-v1-A-nmg-3-schatten-v1",
  "wege": [
   {
    "text": "Vergleiche die Starts auf der Rampe. Was ist bei einem höheren Start ausser dem Boden noch anders?",
    "wahl": "Gleiches Auto, höherer Start, anderer Boden"
   },
   {
    "text": "Prüfe, ob auf Holz und Filz wirklich dasselbe Auto fährt. Wie viele Dinge wechseln bei einem anderen Auto?",
    "wahl": "Anderes Auto, gleicher Start, anderer Boden"
   }
  ]
 },
 {
  "frage": "Eine Figur steht vor einer Lampe. Du rückst nur die Lampe näher. Der Schatten an der Wand ist zuerst 6 cm hoch und danach 9 cm. Welche Angabe beschreibt die Veränderung?",
  "id": "modul-v1-B-nmg-3-schatten-v1",
  "wege": [
   {
    "text": "Suche die Angabe «6 cm». Beschreibt sie die Figur selbst oder ihr Bild an der Wand?",
    "wahl": "Die Figur wird 3 cm höher."
   },
   {
    "text": "Was wurde mit 6 cm und 9 cm gemessen? Steht auch da, wie weit die Lampe gerückt ist?",
    "wahl": "Die Lampe rückt 3 cm näher."
   }
  ]
 },
 {
  "frage": "Für ein Brot erntet der Bauer Korn. Die Müllerin macht daraus Mehl. Der Bäcker braucht dieses Mehl. Wer arbeitet zwischen Ernte und Backen am Korn?",
  "id": "modul-v1-A-nmg-3-beruf-v1",
  "wege": [
   {
    "text": "Der Bäcker bekommt schon Mehl. Wer verarbeitet das Korn, bevor er es bekommt?",
    "wahl": "Der Bäcker"
   },
   {
    "text": "Der Bauer erntet das Korn. Wer übernimmt es danach und macht Mehl daraus?",
    "wahl": "Der Bauer"
   }
  ]
 },
 {
  "frage": "Der Obstbauer pflückt Kirschen. Die Köchin kocht daraus Konfitüre. Die Verkäuferin bietet die gefüllten Gläser an. Was bekommt die Köchin vom Obstbauern?",
  "id": "modul-v1-B-nmg-3-beruf-v1",
  "wege": [
   {
    "text": "Die Köchin bereitet die Konfitüre erst zu. Was kann der Obstbauer vorher vom Baum pflücken?",
    "wahl": "Fertige Konfitüre"
   },
   {
    "text": "Die gefüllten Gläser stehen am Ende zum Verkauf. Was kommt vor dem Kochen in die Küche?",
    "wahl": "Gefüllte Gläser"
   }
  ]
 },
 {
  "frage": "Eine Karte von 1950 zeigt einen Steg über den Bach. Auf einer Karte von heute liegt dort eine breite Brücke. Was verraten die beiden Karten?",
  "id": "modul-v1-A-nmg-3-zeit-v1",
  "wege": [
   {
    "text": "Die erste Karte stammt von 1950. Wo findest du eine Angabe zum Jahr direkt danach?",
    "wahl": "Die Brücke wurde 1951 gebaut."
   },
   {
    "text": "Suche auf den Karten einen Hinweis auf ein Unwetter. Was verraten sie über den Grund für den Wechsel?",
    "wahl": "Ein Sturm hat den Steg zerstört."
   }
  ]
 },
 {
  "frage": "Ein alter Wegplan zeigt vom Dorf zur Mühle zwei Wege. Einer führt durch den Wald, einer am See entlang. Ein Brief von damals erwähnt die Fahrt zur Mühle. Was bleibt offen?",
  "id": "modul-v1-B-nmg-3-zeit-v1",
  "wege": [
   {
    "text": "Lies noch einmal «Einer führt durch den Wald». Ist die Frage nach dem Waldweg auf dem Plan damit schon beantwortet?",
    "wahl": "Ob der Dorfplan einen Waldweg zeigt"
   },
   {
    "text": "Der Weg am See ist auf dem Plan genannt. Steht auch im Brief, ob die Person dort fuhr?",
    "wahl": "Ob der Plan einen Weg am See zeigt"
   }
  ]
 },
 {
  "frage": "Zwei gleich grosse Bohnenpflanzen stehen gleich hell und warm. Du prüfst, wie sich die Wassermenge auf ihr Wachstum auswirkt. Was soll sich unterscheiden?",
  "id": "modul-v1-A-nmg-4-vergleich-v2",
  "wege": [
   {
    "text": "Stell dir zwei verschieden grosse Töpfe vor. Würde sich dann wirklich nur die Wassermenge unterscheiden?",
    "wahl": "Die Grösse des Topfes"
   },
   {
    "text": "Überlege, was du bei zwei verschiedenen Erdsorten noch mitprüfen würdest. Welche Wirkung willst du hier untersuchen?",
    "wahl": "Die Sorte der Erde"
   }
  ]
 },
 {
  "frage": "Ein Samenbeutel verspricht schnelleres Keimen in warmer Erde. Zwei Schalen enthalten je zehn gleiche Samen in gleich feuchter Erde. Eine steht wärmer. Wie prüfst du das Tempo?",
  "id": "modul-v1-B-nmg-4-vergleich-v2",
  "wege": [
   {
    "text": "Eine hohe Pflanze kann früh gekeimt oder schnell gewachsen sein. Wann müsstest du nachsehen, um das zu unterscheiden?",
    "wahl": "Nur am letzten Tag die grösste Pflanze messen"
   },
   {
    "text": "Betrachte den Zeitpunkt des Wiegens. Kann das Gewicht vor dem Versuch zeigen, an welchem Tag etwas keimt?",
    "wahl": "Am Anfang die Samen beider Schalen wiegen"
   }
  ]
 },
 {
  "frage": "Auf einem Plan ist Norden oben. Ein Boot fährt nach Osten bis zur Insel und dann nach Süden bis zum Hafen. Welche beiden Pfeile passen in dieser Reihenfolge?",
  "id": "modul-v1-A-nmg-4-richtung-v1",
  "wege": [
   {
    "text": "Der erste Pfeil nach oben zeigt nach Norden. Vergleiche das mit der Richtung zur Insel.",
    "wahl": "Nach oben, dann nach rechts"
   },
   {
    "text": "Der zweite Pfeil weist nach oben. Muss das Boot ab der Insel nach Norden oder nach Süden?",
    "wahl": "Nach rechts, dann hinauf"
   }
  ]
 },
 {
  "frage": "Drei Zahnräder liegen in einer Reihe. Jedes greift direkt ins nächste. Zwei benachbarte Räder drehen sich immer entgegengesetzt. Das erste dreht sich im Uhrzeigersinn. Wie dreht sich das dritte?",
  "id": "modul-v1-B-nmg-4-richtung-v1",
  "wege": [
   {
    "text": "Das zweite Rad dreht sich gegen den Uhrzeigersinn. Dürfen das zweite und das dritte Rad in dieselbe Richtung drehen?",
    "wahl": "Gegen den Uhrzeigersinn"
   },
   {
    "text": "Zwischen dem zweiten und dritten Rad greifen die Zähne ineinander. Was geschieht am dritten Rad, wenn sich das zweite dreht?",
    "wahl": "Es bleibt stehen."
   }
  ]
 },
 {
  "frage": "Auf dem Dorfplatz probt der Chor am Freitag. Am Samstag verkaufen Gärtnereien dort Blumen. Wen fragst du nach dem Platzbedarf für die Probe?",
  "id": "modul-v1-A-nmg-4-gemeinde-v1",
  "wege": [
   {
    "text": "Ordne dem Blumenverkauf seinen Wochentag zu. Wer belegt den Platz am Tag davor?",
    "wahl": "Das Team des Blumenverkaufs"
   },
   {
    "text": "Die Marktbesucher kommen am Samstag. Welche Gruppe muss für die Probe schon am Freitag Platz einplanen?",
    "wahl": "Die Besucher des Samstagsmarkts"
   }
  ]
 },
 {
  "frage": "Beim Lichterfest schmückt die Schule den Platz. Der Dorfverein organisiert seit vielen Jahren den Umzug. Du möchtest wissen, wie sich der Weg des Umzugs verändert hat. Was hilft am meisten?",
  "id": "modul-v1-B-nmg-4-gemeinde-v1",
  "wege": [
   {
    "text": "Prüfe, was die Liste enthält. Kannst du daran ablesen, durch welche Strassen der Umzug früher führte?",
    "wahl": "Die Liste des diesjährigen Schmucks"
   },
   {
    "text": "Ein Bild zeigt den Platz zu einem Zeitpunkt. Welche zwei Wege möchtest du darauf miteinander vergleichen?",
    "wahl": "Ein Bild vom Platz vor dem Fest"
   }
  ]
 },
 {
  "frage": "Ein Luftbild von 1990 zeigt am Fluss drei Lagerhallen. Ein heutiges Luftbild desselben Ausschnitts zeigt dort zwei Hallen und einen Park. Was ist belegt?",
  "id": "modul-v1-A-nmg-5-quellen-v1",
  "wege": [
   {
    "text": "Die Bilder zeigen 1990 und heute. Woran würdest du erkennen, ob der Park 1991 oder erst in einem späteren Jahr entstand?",
    "wahl": "Der Park entstand genau 1991."
   },
   {
    "text": "Suche nach einem Namen oder einem Eintrag zum Eigentum. Kannst du allein am Aussehen des Parks erkennen, wem er gehört?",
    "wahl": "Der Park gehört heute der Gemeinde."
   }
  ]
 },
 {
  "frage": "Ein alter Dorfplan zeigt alle Fusswege und Strassen. Ein neuer Plan zeigt nur Buslinien. Der alte Plan enthält einen Uferweg, der neue nicht. Was folgt daraus?",
  "id": "modul-v1-B-nmg-5-quellen-v1",
  "wege": [
   {
    "text": "Würde der neue Plan einen offenen Fussweg ohne Bus zeigen? Was bedeutet das für die vermutete Sperrung?",
    "wahl": "Der Uferweg ist inzwischen gesperrt."
   },
   {
    "text": "Welche eingezeichnete Buslinie folgt dem alten Uferweg? Ist diese Strecke im neuen Plan überhaupt angegeben?",
    "wahl": "Der Uferweg wurde zur Buslinie."
   }
  ]
 },
 {
  "frage": "Im Tal soll es an jedem Morgen wärmer sein als auf dem Hügel. Um 7 Uhr misst die Klasse an drei Tagen im Tal 5, 8 und 6 Grad, oben 4, 7 und 7 Grad. Welcher Tag widerspricht der Vermutung?",
  "id": "modul-v1-A-nmg-5-versuch-v1",
  "wege": [
   {
    "text": "Vergleiche am ersten Morgen 5 Grad im Tal mit 4 Grad am Hügel. Ist das Tal wärmer, wie vermutet?",
    "wahl": "Der erste Tag"
   },
   {
    "text": "Am zweiten Morgen zeigt das Thermometer unten 8 Grad und oben 7 Grad. In welche Richtung geht der Unterschied?",
    "wahl": "Der zweite Tag"
   }
  ]
 },
 {
  "frage": "Ein Regenmesser sammelt am Montag 8 mm, am Dienstag 0 mm und am Mittwoch 4 mm Regen. Was lässt sich für diese Messstelle sagen?",
  "id": "modul-v1-B-nmg-5-versuch-v1",
  "wege": [
   {
    "text": "Die 12 mm ergeben sich bis Mittwoch. Welche vier Tage fehlen für eine ganze Woche?",
    "wahl": "Die ganze Woche brachte genau 12 mm Regen."
   },
   {
    "text": "Der Wert von 0 mm gehört zum Regenmesser an diesem Ort. Welchen Wert kennst du aus dem Nachbardorf?",
    "wahl": "Im Nachbardorf blieb es am Dienstag trocken."
   }
  ]
 },
 {
  "frage": "Eine Werkstatt verkauft einen Hocker für 60 Franken. 18 Franken gehen ans Sägewerk für das Holz, 12 an den Lieferdienst. Was bleibt der Werkstatt vor ihren weiteren Kosten?",
  "id": "modul-v1-A-nmg-5-arbeit-v1",
  "wege": [
   {
    "text": "Von 60 Franken bleiben nach dem Holz 42. Wie viel davon bekommt noch der Lieferdienst?",
    "wahl": "42 Franken"
   },
   {
    "text": "Nach der Lieferung bleiben von 60 Franken noch 48. Ist das Holz schon bezahlt?",
    "wahl": "48 Franken"
   }
  ]
 },
 {
  "frage": "Für einen Beutel Mehl erhält der Laden 5 Franken. 3 Franken davon gehen an die Mühle. Sie bezahlt dem Bauern aus diesen 3 Franken 2 Franken fürs Korn. Wie viel behält die Mühle vor weiteren Kosten?",
  "id": "modul-v1-B-nmg-5-arbeit-v1",
  "wege": [
   {
    "text": "Die 2 Franken erhält der Bauer. Ziehe sie vom Geld ab, das die Mühle bekommt.",
    "wahl": "2 Franken"
   },
   {
    "text": "Die 3 Franken kommen bei der Mühle an. Welcher Teil davon geht als Nächstes weiter?",
    "wahl": "3 Franken"
   }
  ]
 },
 {
  "frage": "Ist der Hof in der Pause lauter als der Garten? Im Hof wurde zehn Minuten in der Pause gemessen, im Garten fünf Minuten im Unterricht. Wie misst du mit zwei gleich eingestellten Geräten besser?",
  "id": "modul-v1-A-nmg-6-versuchgrenze-v1",
  "wege": [
   {
    "text": "Beide Messungen dauern gleich lange. Welche davon findet ausserhalb der Pause statt? Passt sie zur Frage?",
    "wahl": "Je zehn Minuten, erst in der Pause, dann im Unterricht"
   },
   {
    "text": "Wie lange misst du im Hof und wie lange im Garten? Sind beide Messungen gleich lang?",
    "wahl": "Im Hof zehn Minuten, im Garten eine Minute derselben Pause"
   }
  ]
 },
 {
  "frage": "Auf 4 Quadratmetern Wiese wurden 12 Käfer gezählt, auf 8 Quadratmetern am Waldrand 16. Beide Gruppen suchten gleich lange pro Quadratmeter. Wo fanden sie mehr Käfer pro Quadratmeter?",
  "id": "modul-v1-B-nmg-6-versuchgrenze-v1",
  "wege": [
   {
    "text": "16 sind mehr als 12, doch die Fläche am Waldrand ist doppelt so gross. Wie viele Funde sind es dort im Mittel auf 4 Quadratmetern?",
    "wahl": "Am Waldrand"
   },
   {
    "text": "Wenn die Anzahl pro Quadratmeter gleich wäre, bräuchte es auf der doppelten Fläche doppelt so viele Käfer. Sind 16 das Doppelte von 12?",
    "wahl": "Auf beiden Flächen gleich viele"
   }
  ]
 },
 {
  "frage": "Ein Quartierrat berät über einen Nachtbus. Fahrgäste wurden bereits nach passenden Zeiten gefragt. Unklar ist noch, wie Menschen, die neben der Haltestelle wohnen, den Lärm nachts erleben. Welche Befragung schliesst genau diese Lücke?",
  "id": "modul-v1-A-nmg-6-mitreden-v1",
  "wege": [
   {
    "text": "Was erfährst du aus dem Sitzplatzwunsch über die Geräusche in den Wohnungen neben der Haltestelle?",
    "wahl": "Fahrgäste nach ihrem bevorzugten Sitzplatz fragen"
   },
   {
    "text": "Eine Preisliste zeigt die Kosten der Fahrt. Wessen nächtliche Erfahrungen fehlen darin?",
    "wahl": "Den Verkehrsbetrieb nach den Ticketpreisen fragen"
   }
  ]
 },
 {
  "frage": "Der Quartiertreff soll länger öffnen. 18 Jugendliche wollen bis 20 Uhr bleiben, 12 Nachbarn wünschen ab 19 Uhr Ruhe im Hof. Welcher Versuch erfüllt beide Zeitwünsche?",
  "id": "modul-v1-B-nmg-6-mitreden-v1",
  "wege": [
   {
    "text": "Stell dir vor, es ist 19.30 Uhr. Wo könnten die Jugendlichen bei diesem Plan noch bleiben?",
    "wahl": "Den ganzen Treff um 19 Uhr schliessen"
   },
   {
    "text": "Wo würden die Jugendlichen nach 19 Uhr noch bleiben? Wo soll es dann schon ruhig sein?",
    "wahl": "Den Hof bis 20 Uhr und den Innenraum bis 19 Uhr öffnen"
   }
  ]
 },
 {
  "frage": "Ein Käfer geht einen Schritt nach rechts und dann einen nach links. Er soll zwei Schritte rechts vom Start landen. Welchen Schritt änderst du?",
  "id": "modul-v1-A-informatik-1-muster-v2",
  "wege": [
   {
    "text": "Der zweite Schritt geht immer noch nach links. Wo landet der Käfer bei zwei Schritten nach links?",
    "wahl": "Den ersten nach links"
   },
   {
    "text": "Nach einem Schritt nach oben steht der Käfer höher. Wie weit ist er dann rechts vom Start?",
    "wahl": "Den zweiten nach oben"
   }
  ]
 },
 {
  "frage": "Der Stempel druckt immer Stern, Mond, Stern, Mond. Auf einem Streifen steht Stern, Mond, Mond, Mond. Wo ist der Fehler?",
  "id": "modul-v1-B-informatik-1-muster-v2",
  "wege": [
   {
    "text": "Lies nur die ersten zwei Zeichen. Steht nach dem ersten Stern der richtige Mond?",
    "wahl": "Auf Platz zwei"
   },
   {
    "text": "Die Vorlage endet mit einem Mond. Welches Zeichen soll direkt davor stehen?",
    "wahl": "Auf Platz vier"
   }
  ]
 },
 {
  "frage": "In einer Kiste liegen ein kleiner Ball und ein grosser Ball. Auf der Kiste steht «rund». Was passt noch hinein?",
  "id": "modul-v1-A-informatik-1-sortieren-v1",
  "wege": [
   {
    "text": "Schau auf die Ecken des Würfels. Hat ein Ball auch solche Ecken?",
    "wahl": "Ein eckiger Würfel"
   },
   {
    "text": "Zeichne das Dreieck in Gedanken nach. Wo findest du am runden Ball drei Ecken?",
    "wahl": "Ein dreieckiges Tuch"
   }
  ]
 },
 {
  "frage": "Die erste Schale hat rote Sterne und rote Herzen. Die zweite hat blaue Sterne und blaue Herzen. Wonach sind die Teile sortiert?",
  "id": "modul-v1-B-informatik-1-sortieren-v1",
  "wege": [
   {
    "text": "Schau in beide Schalen. Sind alle Sterne in derselben Schale?",
    "wahl": "Nach der Form"
   },
   {
    "text": "Steht irgendwo, wie viele Spitzen die Sterne haben? Was ist bei allen Teilen in der ersten Schale gleich?",
    "wahl": "Nach der Zahl der Spitzen"
   }
  ]
 },
 {
  "frage": "Ein Lied läuft. Die Taste mit zwei Strichen macht Pause. Der Pfeil spielt weiter. Welche Taste hält das Lied kurz an?",
  "id": "modul-v1-A-informatik-1-vertiefung-ton-v1",
  "wege": [
   {
    "text": "Mit dem Pfeil geht das Lied weiter. Was soll mit der Musik gerade passieren?",
    "wahl": "Ein Pfeil"
   },
   {
    "text": "Denk an die Pause nach den zwei Strichen. Was passiert damit, wenn du dann den Pfeil drückst?",
    "wahl": "Erst zwei Striche, dann ein Pfeil"
   }
  ]
 },
 {
  "frage": "Beim Hörspiel heisst das Ohr «spielen» und die Hand «anhalten». Du tippst erst auf das Ohr, dann auf die Hand. Was passiert?",
  "id": "modul-v1-B-informatik-1-vertiefung-ton-v1",
  "wege": [
   {
    "text": "Schau nur auf das Ohr am Anfang. Hörst du schon etwas, bevor die Hand kommt?",
    "wahl": "Der Ton bleibt die ganze Zeit aus."
   },
   {
    "text": "Zuletzt kommt die Hand. Was bedeutet dieses Zeichen für den laufenden Ton?",
    "wahl": "Der Ton läuft am Ende weiter."
   }
  ]
 },
 {
  "frage": "Auf einem Plakat fliegt ein gemalter Turnschuh über die Wolken. Was kannst du direkt auf dem Plakat sehen?",
  "id": "modul-v1-A-informatik-2-medium-v1",
  "wege": [
   {
    "text": "Wo siehst du auf dem Plakat eine Laufzeit oder eine gemessene Strecke?",
    "wahl": "Wie schnell du darin läufst"
   },
   {
    "text": "Siehst du im Bild, wie sich der Schuh am Fuss anfühlt? Was ist stattdessen gemalt?",
    "wahl": "Wie bequem der Schuh ist"
   }
  ]
 },
 {
  "frage": "Im Schaufenster steht «Das lustigste Spiel». Auf der Schachtel sind vier Würfel abgebildet. Welche Aussage kannst du am Bild prüfen?",
  "id": "modul-v1-B-informatik-2-medium-v1",
  "wege": [
   {
    "text": "Im Schaufenster steht «Das lustigste Spiel». Zeigt das Bild auf der Schachtel, ob alle Kinder beim Spielen lachen?",
    "wahl": "Alle Kinder lachen beim Spiel."
   },
   {
    "text": "Zähle die Würfel auf der Schachtel. Was erfährst du dabei über die Spieldauer?",
    "wahl": "Das Spiel dauert vier Minuten."
   }
  ]
 },
 {
  "frage": "Ein Stern bedeutet ein Feld nach oben. Ein Ring bedeutet ein Feld nach rechts. Lies «Ring, Stern, Ring». Wie läuft die Figur?",
  "id": "modul-v1-A-informatik-2-zeichen-v1",
  "wege": [
   {
    "text": "Das erste Zeichen ist ein Ring. Zeigt der erste Schritt beim Ring nach oben?",
    "wahl": "Hoch, rechts, hoch"
   },
   {
    "text": "Schau auf den Stern in der Mitte. Welche Bewegung muss zwischen den beiden Schritten nach rechts stehen?",
    "wahl": "Rechts, rechts, hoch"
   }
  ]
 },
 {
  "frage": "Bei einem Tanz bedeutet ein Punkt «klatschen» und ein Strich «stampfen». Welche Folge sagt «stampfen, klatschen, klatschen»?",
  "id": "modul-v1-B-informatik-2-zeichen-v1",
  "wege": [
   {
    "text": "Ganz vorn steht hier ein Punkt. Würde der Tanz dann mit einem Stampfer anfangen?",
    "wahl": "Punkt, Strich, Punkt"
   },
   {
    "text": "Lies nur den letzten Strich. Bedeutet er den gewünschten Klatscher?",
    "wahl": "Strich, Punkt, Strich"
   }
  ]
 },
 {
  "frage": "Ein Drucker führt den Auftrag «ein Blatt, zwei Blüten» insgesamt dreimal aus. Was ist danach auf dem Papier?",
  "id": "modul-v1-A-informatik-3-schleife-v1",
  "wege": [
   {
    "text": "Nach der ersten Runde sind es schon zwei Blüten. Wie viele kommen in den nächsten zwei Runden noch dazu?",
    "wahl": "3 Blätter und 2 Blüten"
   },
   {
    "text": "Suche im Auftrag die Sache, die zweimal pro Runde gedruckt wird. Sind das Blätter oder Blüten?",
    "wahl": "6 Blätter und 3 Blüten"
   }
  ]
 },
 {
  "frage": "Ein Suchgerät wählt nur gestreifte Karten mit genau zwei Punkten. Welche Karte wählt es?",
  "id": "modul-v1-B-informatik-3-schleife-v1",
  "wege": [
   {
    "text": "Zwei Punkte stimmen schon. Wo sind auf der einfarbigen Karte die geforderten Streifen?",
    "wahl": "Einfarbig mit zwei Punkten"
   },
   {
    "text": "Die Streifen passen. Zähle alle Punkte auf der Karte. Sind es genau so viele, wie das Gerät verlangt?",
    "wahl": "Gestreift mit drei Punkten"
   }
  ]
 },
 {
  "frage": "Im Schulblatt steht «Heute entfällt die Vorstellung laut Mitteilung des Theaters». Ein Kiosk hat noch das alte Plakat. Von wem stammt die Meldung über den Ausfall laut Schulblatt?",
  "id": "modul-v1-A-informatik-3-quelle-v2",
  "wege": [
   {
    "text": "Das Plakat hängt am Kiosk. Meldet es den Ausfall oder kündigt es die Vorstellung noch an?",
    "wahl": "Vom Kiosk"
   },
   {
    "text": "Wer das Plakat gedruckt hat, steht hier gar nicht. Wer wird im Satz über den Ausfall genannt?",
    "wahl": "Von der Druckerei des Plakats"
   }
  ]
 },
 {
  "frage": "Ein Anbieter zeigt seinen Drachen auf einem Foto riesig im Vordergrund. Ein zweiter Drachen ist weit hinten. Was brauchst du, um die echte Breite der beiden zu vergleichen?",
  "id": "modul-v1-B-informatik-3-quelle-v2",
  "wege": [
   {
    "text": "Zwei Drachen könnten dieselbe Farbe haben und verschieden breit sein. Welche Angabe würde den Abstand ihrer Seiten zeigen?",
    "wahl": "Die Farbe beider Drachen auf dem Foto"
   },
   {
    "text": "Stell dir eine Wolke mehr vor. Ändert das etwas an der Breite eines der beiden Drachen?",
    "wahl": "Die Zahl der Wolken über den Drachen"
   }
  ]
 },
 {
  "frage": "Eine 1 malt ein Feld aus, eine 0 lässt es leer. In der Reihe 1 0 0 1 sollen nur die beiden rechten Felder ausgemalt sein. Welche neue Reihe passt?",
  "id": "modul-v1-A-informatik-4-pixel-v2",
  "wege": [
   {
    "text": "Markiere bei «1 1 0 0» die Einsen. Liegen sie auf der gewünschten Seite der Reihe?",
    "wahl": "1 1 0 0"
   },
   {
    "text": "Bei «0 1 0 1» bleibt das dritte Feld leer. Welche zwei Felder sollen zusammen ausgemalt sein?",
    "wahl": "0 1 0 1"
   }
  ]
 },
 {
  "frage": "Ein X ist dunkel, ein O hell. In einem Bild aus zwei Reihen steht oben «X O X» und unten «O O X». Unten soll es gleich aussehen wie oben. Welches einzelne Zeichen änderst du?",
  "id": "modul-v1-B-informatik-4-pixel-v2",
  "wege": [
   {
    "text": "In der Mitte steht oben ein O und unten ein O. Würde ein X unten die beiden Zeichen gleich machen?",
    "wahl": "Unten in der Mitte"
   },
   {
    "text": "Rechts ist oben wie unten ein X. Was würde sich dort durch ein O ändern?",
    "wahl": "Unten rechts"
   }
  ]
 },
 {
  "frage": "Eine Maschine schickt Pakete bis und mit 5 kg ins Fach S. Schwerere gehen ins Fach L. Wohin gehen 4 kg, 5 kg und 6 kg, in dieser Reihenfolge?",
  "id": "modul-v1-A-informatik-4-verzweigung-v1",
  "wege": [
   {
    "text": "Vergleiche den zweiten Buchstaben mit «bis und mit 5 kg». Ist das Paket von genau 5 kg schon schwerer als die Grenze?",
    "wahl": "S, L, L"
   },
   {
    "text": "Prüfe das erste und das letzte Paket. Gehören wirklich die leichten 4 kg ins Fach L und die schweren 6 kg ins Fach S?",
    "wahl": "L, S, S"
   }
  ]
 },
 {
  "frage": "Bei weniger als 12 Karten zeigt ein Spiel einen Mond. Sonst zeigt es eine Sonne. Du hast 11 Karten und ziehst eine dazu. Welches Zeichen siehst du vorher und nachher?",
  "id": "modul-v1-B-informatik-4-verzweigung-v1",
  "wege": [
   {
    "text": "Nach dem Ziehen hast du 12 Karten. Ist 12 wirklich weniger als 12?",
    "wahl": "Zweimal Mond"
   },
   {
    "text": "Prüfe zuerst die 11 Karten, bevor du eine ziehst. Welche Regel gilt für eine Zahl unter 12?",
    "wahl": "Zweimal Sonne"
   }
  ]
 },
 {
  "frage": "In den Ordnern «Wald» und «See» liegt je eine Datei «Ton 1». Beide wurden am Montag gespeichert. Welche Angabe unterscheidet die Dateien sicher?",
  "id": "modul-v1-A-informatik-4-daten-v1",
  "wege": [
   {
    "text": "Stell dir vor, jemand bittet um «Ton 1». Wie viele Dateien mit diesem Namen kämen infrage?",
    "wahl": "Der Dateiname"
   },
   {
    "text": "Suche die Dateien vom Montag. Bleibt bei dieser Suche wirklich nur eine übrig?",
    "wahl": "Der Wochentag"
   }
  ]
 },
 {
  "frage": "Der Ordner «Reise» enthält «Berg.png» und «Berg.wav». In diesem Projekt steht png für Bild und wav für Ton. Wie findest du das Geräusch?",
  "id": "modul-v1-B-informatik-4-daten-v1",
  "wege": [
   {
    "text": "Lies beide Namen bis zum Punkt. Wie viele Dateien beginnen mit «Berg»?",
    "wahl": "Ich prüfe den Namen Berg."
   },
   {
    "text": "Du öffnest «Reise» und siehst noch beide Dateien. Welche Buchstaben nach dem Punkt stehen für Ton?",
    "wahl": "Ich prüfe den Ordner Reise."
   }
  ]
 },
 {
  "frage": "Programm A verdoppelt die Startzahl und addiert 3. Programm B addiert 3 und verdoppelt dann. Beide starten mit 4. Wann unterscheiden sich ihre Zwischenwerte zuerst?",
  "id": "modul-v1-A-informatik-5-testfall-v1",
  "wege": [
   {
    "text": "Halte beide Programme vor dem zweiten Schritt an. Vergleiche 4 mal 2 mit 4 plus 3. Sind die Ergebnisse noch gleich?",
    "wahl": "Erst nach dem zweiten Schritt"
   },
   {
    "text": "Schau auf die Eingaben vor jeder Rechnung. Welche Zahl hat A und welche hat B zu Beginn?",
    "wahl": "Schon vor dem ersten Schritt"
   }
  ]
 },
 {
  "frage": "Ein Stift soll rechts, rechts, hoch, links gehen. Das Programm führt rechts, hoch, rechts, links aus. Wie erkennst du den Fehler, obwohl der Endpunkt stimmt?",
  "id": "modul-v1-B-informatik-5-testfall-v1",
  "wege": [
   {
    "text": "Das letzte Feld stimmt. Wo soll der Stift nach zwei Schritten stehen und wo steht er laut Programm?",
    "wahl": "Nur das letzte Feld vergleichen"
   },
   {
    "text": "Beide Wege haben vier Schritte. Vergleiche bei jedem Weg die Richtung des zweiten Schritts.",
    "wahl": "Nur die Anzahl der Schritte vergleichen"
   }
  ]
 },
 {
  "frage": "Die Ausleihe meldet für Dienstag 18 Bücher und 7 Spiele, für Mittwoch 12 Bücher und 9 Spiele. Ein Bericht nennt 25 Ausleihen am Dienstag. Welche Rechnung prüft ihn?",
  "id": "modul-v1-A-informatik-5-beleg-v1",
  "wege": [
   {
    "text": "18 und 12 sind beides Buchzahlen. An welchem Tag wurden die 12 Bücher ausgeliehen? Wo bleiben die Spiele vom Dienstag?",
    "wahl": "18 plus 12"
   },
   {
    "text": "Suche 12 und 9 in der Meldung. Zu welchem Wochentag gehört dieses Zahlenpaar?",
    "wahl": "12 plus 9"
   }
  ]
 },
 {
  "frage": "Die vollständige Tagesliste des Museums nennt 42 Eintritte am Vormittag und 58 am Nachmittag. Welche Meldung stützt sie?",
  "id": "modul-v1-B-informatik-5-beleg-v1",
  "wege": [
   {
    "text": "Stell dir zwei Eintritte derselben Person vor. Könntest du in der Liste erkennen, ob das vorkam?",
    "wahl": "100 verschiedene Gäste"
   },
   {
    "text": "Bei den 58 Eintritten ist die Tageszeit angegeben. Wo steht in der Liste das Alter der Gäste?",
    "wahl": "58 Kinder am Nachmittag"
   }
  ]
 },
 {
  "frage": "Auf einem Fotoausschnitt sind sechs volle Sitzreihen zu sehen. Der Saal hat insgesamt zehn Reihen. Welche Schlagzeile lässt sich allein mit diesem Ausschnitt belegen?",
  "id": "modul-v1-A-informatik-6-ausschnitt-v1",
  "wege": [
   {
    "text": "Vier Reihen liegen ausserhalb des Bildes. Kannst du im Ausschnitt sehen, wie viele Karten für sie verkauft wurden?",
    "wahl": "Der ganze Saal ist ausverkauft"
   },
   {
    "text": "Zeige auf die vier angeblich leeren Reihen. Sind sie in deinem Ausschnitt zu sehen?",
    "wahl": "Vier hintere Reihen sind leer"
   }
  ]
 },
 {
  "frage": "Eine Umfrage zum Schulweg war nur am Veloständer erreichbar. 24 von 30 Teilnehmenden kamen mit dem Velo. Welche Aussage trifft den Umfang der Daten?",
  "id": "modul-v1-B-informatik-6-ausschnitt-v1",
  "wege": [
   {
    "text": "Wer den Veloständer nie besucht, konnte die Umfrage leicht verpassen. Für welche Gruppe kennst du die 24 von 30 sicher?",
    "wahl": "Vier Fünftel aller Schulkinder kamen mit dem Velo."
   },
   {
    "text": "Sechs Teilnehmende kamen ohne Velo. Wo steht, ob sie zu Fuss oder zum Beispiel mit dem Bus kamen?",
    "wahl": "Genau sechs Schulkinder gingen zu Fuss."
   }
  ]
 },
 {
  "frage": "Regel A nimmt Karten, die rund und gestreift sind. Regel B nimmt Karten, die rund oder gestreift sind, auch beides. Welche Testkarte liefert verschiedene Ergebnisse?",
  "id": "modul-v1-A-informatik-6-bedingung-v1",
  "wege": [
   {
    "text": "Die Karte ist rund und gestreift. Prüfe das Wort «beides» bei B. Würde nur eine der Regeln diese Karte nehmen?",
    "wahl": "Eine runde Karte mit Streifen"
   },
   {
    "text": "Ist die eckige Karte ohne Streifen rund oder gestreift? Welche der beiden Regeln würde sie nehmen?",
    "wahl": "Eine eckige Karte ohne Streifen"
   }
  ]
 },
 {
  "frage": "Zwei Automaten prüfen ganze Zahlen. A nimmt die Zahlen von 3 bis 8 einschliesslich beider Grenzen. B nimmt die Zahlen über 3 und unter 9. Welche Eingabe trennt die Regeln?",
  "id": "modul-v1-B-informatik-6-bedingung-v1",
  "wege": [
   {
    "text": "Prüfe die 8 zweimal. Gehört sie bei A noch dazu und ist sie bei B kleiner als 9?",
    "wahl": "8"
   },
   {
    "text": "A endet bei 8. Lies bei B «unter 9». Nimmt überhaupt einer der Automaten die 9?",
    "wahl": "9"
   }
  ]
 },
 {
  "frage": "Ein Zähler startet bei 2. In jeder der drei Runden zeigt er zuerst seinen Wert an und zählt danach 4 dazu. Welche Zahlen erscheinen nacheinander?",
  "id": "modul-v1-A-informatik-6-schleifen-v1",
  "wege": [
   {
    "text": "Bei der ersten Anzeige wurde noch nichts addiert. Welche Zahl steht vor dem ersten Plus 4 bereit?",
    "wahl": "6, 10, 14"
   },
   {
    "text": "Von 2 auf 4 kommen 2 dazu. Wie viel soll der Zähler nach jeder Anzeige dazuzählen?",
    "wahl": "2, 4, 6"
   }
  ]
 },
 {
  "frage": "Ein Programm startet mit dem Buchstaben M. In jeder Runde hängt es ein A an, zeigt den Text und hängt dann ein B an. Was zeigt es in der zweiten Runde?",
  "id": "modul-v1-B-informatik-6-schleifen-v1",
  "wege": [
   {
    "text": "MAB steht nach der ersten Runde im Speicher. Was kommt in der zweiten Runde vor dem Anzeigen dazu?",
    "wahl": "MAB"
   },
   {
    "text": "Lies die Befehle der zweiten Runde. Kommt das Anhängen des letzten B vor oder nach der Anzeige?",
    "wahl": "MABAB"
   }
  ]
 },
 {
  "frage": "Drei Kinder wählen ein Lied. Bisher haben nur das erste und das zweite Kind einen Wunsch genannt. Wer hat noch keinen Wunsch genannt?",
  "id": "modul-v1-A-bne-1-reden-v1",
  "wege": [
   {
    "text": "Schau auf das erste Kind. Wird es bei den Kindern mit einem Wunsch genannt?",
    "wahl": "Das erste Kind"
   },
   {
    "text": "Höre auf «das erste und das zweite Kind». Wer fehlt, wenn du bis drei zählst?",
    "wahl": "Das zweite Kind"
   }
  ]
 },
 {
  "frage": "Fuchs und Maus spielen im Puppentheater. Der Bär schaut zu. Er sagt «Ich möchte die Glocke läuten». Was möchte der Bär tun?",
  "id": "modul-v1-B-bne-1-reden-v1",
  "wege": [
   {
    "text": "Der Fuchs spielt schon. Was sagt der Bär nach «Ich möchte»?",
    "wahl": "Den Fuchs spielen"
   },
   {
    "text": "Die Maus ist im Spiel. Sagt der Bär «Maus» oder nennt er etwas, das klingt?",
    "wahl": "Die Maus spielen"
   }
  ]
 },
 {
  "frage": "Du brauchst eine leere Rolle zum Basteln. In der Rolle aus der Bastelkiste steckt nichts. In einer zweiten Rolle sitzt ein Käfer. In der dritten stecken Stifte. Welche Rolle ist schon leer?",
  "id": "modul-v1-A-bne-1-nochmal-v1",
  "wege": [
   {
    "text": "In der zweiten Rolle sitzt ein Käfer. Ist sie also ganz leer?",
    "wahl": "Die mit dem Käfer"
   },
   {
    "text": "Stell dir die Stifte in der Rolle vor. Ist die Rolle so schon leer?",
    "wahl": "Die mit den Stiften"
   }
  ]
 },
 {
  "frage": "Du suchst für ein Spiel ein kleines Haus aus Karton. Eine kleine Schachtel ist leer. In einer grossen liegen Bücher. Was passt ohne Ausräumen?",
  "id": "modul-v1-B-bne-1-nochmal-v1",
  "wege": [
   {
    "text": "In der grossen Schachtel liegen Bücher. Was müsste für das Spielhaus zuerst herausgenommen werden?",
    "wahl": "Die grosse Schachtel"
   },
   {
    "text": "Prüfe die grössere der beiden Schachteln. Ist auch sie klein und leer?",
    "wahl": "Beide Schachteln"
   }
  ]
 },
 {
  "frage": "Ein Kind sagt «Ich möchte den roten Stift nach dir». Ein anderes sagt «Ich brauche noch etwas Zeit». Was könnte eine Rückfrage zum ersten Wunsch sein?",
  "id": "modul-v1-A-bne-2-wunsch-v1",
  "wege": [
   {
    "text": "Wer spricht von Zeit? Ist das dasselbe Kind, das nach dem Stift fragt?",
    "wahl": "«Brauchst du noch etwas Zeit?»"
   },
   {
    "text": "Vergleiche «jetzt gleich Blau» mit «den roten Stift nach dir». Passen Farbe und Zeitpunkt?",
    "wahl": "«Möchtest du jetzt gleich Blau?»"
   }
  ]
 },
 {
  "frage": "Am Spieltisch sagt ein Kind «Ich möchte bauen». Ein zweites sagt «Ich möchte die Brücke malen». Welche Notiz gibt beide Wünsche wieder?",
  "id": "modul-v1-B-bne-2-wunsch-v1",
  "wege": [
   {
    "text": "Welches Kind möchte singen? Schau nach, was das zweite Kind mit der Brücke vorhat.",
    "wahl": "Eine Brücke bauen und singen"
   },
   {
    "text": "Suche das Wort «bauen» in der Notiz. Welcher Wunsch fehlt neben dem Malen?",
    "wahl": "Malen und eine Geschichte hören"
   }
  ]
 },
 {
  "frage": "Zwei Gruppen brauchen je einmal einen Stempel. Grün arbeitet vor der Pause, Gelb danach. Wie viele Stempel reichen gerade aus, wenn beide Gruppen teilen?",
  "id": "modul-v1-A-bne-2-tausch-v1",
  "wege": [
   {
    "text": "Grün ist vor der Pause fertig. Kann Gelb danach denselben Stempel nehmen?",
    "wahl": "Zwei"
   },
   {
    "text": "Wer würde den dritten Stempel brauchen? Zähle, wie viele Gruppen vor und wie viele nach der Pause arbeiten.",
    "wahl": "Drei"
   }
  ]
 },
 {
  "frage": "Drei alte Plakate haben je eine freie Rückseite. Für einen Markt braucht es vier Schilder. Jedes Schild braucht eine ganze Seite. Wie viele neue Blätter fehlen noch?",
  "id": "modul-v1-B-bne-2-tausch-v1",
  "wege": [
   {
    "text": "Drei Rückseiten und zwei neue Blätter geben fünf freie Seiten. Wie viele Schilder sind geplant?",
    "wahl": "Zwei Blätter"
   },
   {
    "text": "Vier neue Blätter reichen auch ohne die Plakate. Wie viele davon ersetzt du durch die freien Rückseiten?",
    "wahl": "Vier Blätter"
   }
  ]
 },
 {
  "frage": "Eine Gruppe serviert 12 Brötchen. In jede kleine Tüte passen 2, in jede grosse 4. Wie viele Tüten spart die Gruppe, wenn sie nur grosse statt nur kleine füllt?",
  "id": "modul-v1-A-bne-3-verpackung-v1",
  "wege": [
   {
    "text": "Vier Brötchen passen in eine grosse Tüte. Zählst du damit schon die Tüten, die du weniger brauchst?",
    "wahl": "4 Tüten"
   },
   {
    "text": "Sechs ist die Zahl der kleinen Tüten. Wie viele grosse Tüten brauchst du weiterhin für die zwölf Brötchen?",
    "wahl": "6 Tüten"
   }
  ]
 },
 {
  "frage": "Am ersten Tag bleiben von 20 vorbereiteten Fruchtspiessen 5 übrig. Am zweiten Tag bleiben von 16 Spiessen 2 übrig. An welchem Tag wurden mehr genommen?",
  "id": "modul-v1-B-bne-3-verpackung-v1",
  "wege": [
   {
    "text": "Am zweiten Tag bleiben weniger übrig, doch es waren auch weniger da. Vergleiche 16 minus 2 mit 20 minus 5.",
    "wahl": "Am zweiten Tag"
   },
   {
    "text": "Am zweiten Tag gibt es vier Spiesse weniger und drei Reste weniger. Gleichen sich vier und drei genau aus?",
    "wahl": "An beiden gleich viele"
   }
  ]
 },
 {
  "frage": "Auf dem Festplan bedeutet ein Buch «lesen» und ein Würfel «spielen». Ein Tisch trägt beide Zeichen. Welche Aussage passt zum Plan?",
  "id": "modul-v1-A-bne-3-platz-v1",
  "wege": [
   {
    "text": "Wo steht im Plan etwas über das Ausleihen? Prüfe auch, wofür der Würfel am Tisch steht.",
    "wahl": "Dort kann man nur Bücher ausleihen."
   },
   {
    "text": "Steht der Würfel für ein bestimmtes Spiel oder für das Spielen? Was bedeutet das Buch daneben?",
    "wahl": "Dort gibt es zwei Würfelspiele."
   }
  ]
 },
 {
  "frage": "An der Türe steht «Vier Plätze zum Zeichnen. Der gemütlichste Ort im Haus!». Welche Angabe kannst du durch Zählen prüfen?",
  "id": "modul-v1-B-bne-3-platz-v1",
  "wege": [
   {
    "text": "Vier Plätze könnten gemütlich oder unbequem sein. Was sagt dir die Zahl allein darüber?",
    "wahl": "Wie gemütlich es dort ist"
   },
   {
    "text": "Angenommen, du findest vier Plätze. Woher wüsstest du jetzt, ob jedes Kind dort gern zeichnet?",
    "wahl": "Ob alle gern dort zeichnen"
   }
  ]
 },
 {
  "frage": "Zwei Gruppen möchten je 15 Minuten am Mikrofon sprechen. Das Mikrofon ist von 9.00 bis 9.30 Uhr frei. Welcher Plan teilt die Zeit passend auf?",
  "id": "modul-v1-A-bne-4-nachfragen-zusatz",
  "wege": [
   {
    "text": "Zähle die Minuten von 9.00 bis 9.10 Uhr. Bekommt die erste Gruppe ihre ganze Viertelstunde?",
    "wahl": "Wechsel um 9.10 Uhr"
   },
   {
    "text": "Wie viele Minuten bleiben der zweiten Gruppe von 9.20 bis 9.30 Uhr? Reicht das für die gewünschten 15 Minuten?",
    "wahl": "Wechsel um 9.20 Uhr"
   }
  ]
 },
 {
  "frage": "Eine Gruppe braucht einen Tisch ohne Stufen auf dem Weg dorthin. Eine zweite braucht Platz für sechs Stühle am selben Tisch. Welcher Tisch erfüllt beides?",
  "id": "modul-v1-B-bne-4-nachfragen-zusatz",
  "wege": [
   {
    "text": "Acht Plätze reichen aus. Aber wie kommt die erste Gruppe zur Galerie, wenn sie einen Weg ohne Stufen braucht?",
    "wahl": "Auf der Galerie, nur über Treppen, acht Plätze"
   },
   {
    "text": "Der Weg zum Saal ist stufenlos. Stelle dir vier Stühle vor und zähle weiter bis sechs. Wie viele Plätze fehlen?",
    "wahl": "Im Saal, stufenlos, vier Plätze"
   }
  ]
 },
 {
  "frage": "Am Weiher wurden im März, April und Juni jeweils am ersten Tag die Enten gezählt. Für welchen Monat zwischen März und Juni fehlt eine Zählung?",
  "id": "modul-v1-A-bne-4-wege-v1",
  "wege": [
   {
    "text": "Im April wurde gezählt. Welcher Monat kommt im Kalender direkt nach April?",
    "wahl": "April"
   },
   {
    "text": "Im Juni wurde gezählt. Welcher Monat kommt im Kalender direkt vor Juni?",
    "wahl": "Juni"
   }
  ]
 },
 {
  "frage": "Am Gartentor wurden von 8 bis 9 Uhr 18 Velos gezählt. Am Seitentor waren es von 8 bis 10 Uhr 24. Was unterscheidet die beiden Zählungen ausser dem Ort?",
  "id": "modul-v1-B-bne-4-wege-v1",
  "wege": [
   {
    "text": "Lies an beiden Toren die Zahl nach «von». Zu welcher Uhrzeit beginnt die Zählung jeweils?",
    "wahl": "Die Uhrzeit des Beginns"
   },
   {
    "text": "Was wurde am Gartentor 18 Mal und am Seitentor 24 Mal gezählt? Vergleiche die Art der Fahrzeuge.",
    "wahl": "Die gezählte Fahrzeugart"
   }
  ]
 },
 {
  "frage": "Ein Mäppchen hat drei Fächer. Der Stoff ist ganz. Nur der Griff am Reissverschluss fehlt. Der Verschluss selbst öffnet und schliesst noch. Welches Ersatzteil passt zum beschriebenen Fehler?",
  "id": "modul-v1-A-bne-4-reparatur-v1",
  "wege": [
   {
    "text": "Im Text steht «Der Stoff ist ganz». Wo wäre das Loch, das der neue Stoff schliessen soll?",
    "wahl": "Ein neues Stück Stoff für ein Loch"
   },
   {
    "text": "Stell dir das Mäppchen mit neuem Boden vor. Was fehlt dann immer noch am Reissverschluss?",
    "wahl": "Ein zusätzlicher Boden für das Mäppchen"
   }
  ]
 },
 {
  "frage": "Ein Spiel braucht 24 Bildkarten. 22 sind ganz, eine ist eingerissen und eine fehlt. Welche Arbeit macht das Spiel wieder vollständig und spielbar?",
  "id": "modul-v1-B-bne-4-reparatur-v1",
  "wege": [
   {
    "text": "Zu 22 ganzen Karten kommt eine geflickte. Erreichst du damit schon 24?",
    "wahl": "Nur die eingerissene Karte flicken"
   },
   {
    "text": "Streiche die beschädigte Karte. Nun sind es noch 22. Auf welche Zahl kommst du mit einer neuen Karte?",
    "wahl": "Die eingerissene Karte entfernen und eine neue zeichnen"
   }
  ]
 },
 {
  "frage": "Für einen Ausflug kostet ein Gruppenbillett für 12 Kinder 96 Franken. Eine andere Gruppe zahlt für 15 Kinder 105 Franken. Welche Gruppe zahlt bei gleicher Aufteilung weniger pro Kind?",
  "id": "modul-v1-A-bne-5-vergleich-v1",
  "wege": [
   {
    "text": "Der Gesamtpreis von 96 Franken ist kleiner. Vergleiche nun für je ein Kind 96 geteilt durch 12 mit 105 geteilt durch 15.",
    "wahl": "Die Gruppe mit 12 Kindern"
   },
   {
    "text": "Wenn jedes Kind wie in der ersten Gruppe 8 Franken zahlen würde, was käme bei 15 Kindern zusammen? Vergleiche das mit 105 Franken.",
    "wahl": "Beide zahlen pro Kind gleich viel"
   }
  ]
 },
 {
  "frage": "Eine Gruppe von 8 Kindern kauft auf dem Hinweg zusammen 16 kleine Wasserflaschen. Eine Gruppe von 12 kauft 24. Wie viele Flaschen sind das im Durchschnitt pro Kind?",
  "id": "modul-v1-B-bne-5-vergleich-v1",
  "wege": [
   {
    "text": "Rechne für die zweite Gruppe zurück. Ergeben 12 Kinder mit je 3 Flaschen zusammen 24 Flaschen?",
    "wahl": "In der ersten 2, in der zweiten 3"
   },
   {
    "text": "Verteile in Gedanken zuerst je eine Flasche an die acht Kinder. Wie viele der 16 Flaschen bleiben noch übrig?",
    "wahl": "In der ersten 1, in der zweiten 2"
   }
  ]
 },
 {
  "frage": "Auf einem Foto der Theatergruppe sind drei Kinder. Alle stimmen einem Abzug fürs Klassenzimmer zu. Nur zwei stimmen zusätzlich dem Druck im Festheft zu. Wie viele Zusagen für das Festheft fehlen, wenn alle drei zustimmen sollen?",
  "id": "modul-v1-A-bne-5-zweck-v1",
  "wege": [
   {
    "text": "Suche die drei Zusagen. Gelten sie alle für das Festheft oder für das Bild im Schulzimmer?",
    "wahl": "Keine"
   },
   {
    "text": "Zwei Kinder haben für das Heft schon zugesagt. Wie viele der drei Kinder sind dann noch übrig?",
    "wahl": "Zwei"
   }
  ]
 },
 {
  "frage": "Ein Schild am Museum soll auch von der hintersten Reihe aus lesbar sein. Drei Vorschläge liegen vor. Welcher begründet die Wahl mit einem passenden Versuch?",
  "id": "modul-v1-B-bne-5-zweck-v1",
  "wege": [
   {
    "text": "Blau passt zur Wand. Welche Angabe zeigt, dass jemand die blaue Schrift von der hintersten Reihe aus lesen konnte?",
    "wahl": "Die blaue Schrift, weil sie zur Wandfarbe passt"
   },
   {
    "text": "Auf das Schild passen mehr Wörter. Wurde auch geprüft, ob die kleine Schrift von hinten lesbar ist?",
    "wahl": "Die kleine Schrift, weil mehr Wörter aufs Schild passen"
   }
  ]
 },
 {
  "frage": "Bei einer Abstimmung wollen 19 Kinder in der Pause Musik, 7 möchten Ruhe. Beide Gruppen sollen vier Wochen erproben, was funktioniert. Bei welchem Plan gestalten beide den Versuch und die Auswertung mit?",
  "id": "modul-v1-A-bne-6-konflikt-v1",
  "wege": [
   {
    "text": "Suche die sieben Kinder, die Ruhe möchten, im Plan. Wann können sie die Zeiten mitbestimmen oder den Versuch beurteilen?",
    "wahl": "Die 19 wählen die Musikzeiten und beurteilen allein den Versuch."
   },
   {
    "text": "Beide Gruppen planen mit. Darf die Gruppe, die Ruhe möchte, nach vier Wochen auch mitbeurteilen, wie es lief?",
    "wahl": "Beide Gruppen planen Zeiten, nur die Musikgruppe wertet sie aus."
   }
  ]
 },
 {
  "frage": "Beim Schulfest wünschen 16 Kinder einen Tanzraum und 8 eine Spielecke. Ein Raum ist drei Stunden frei. Die Zeit soll im Verhältnis der Stimmen aufgeteilt werden. Welche Aufteilung passt?",
  "id": "modul-v1-B-bne-6-konflikt-v1",
  "wege": [
   {
    "text": "Bei diesem Plan bekommen die Spiele mehr Zeit. Welche Gruppe hat tatsächlich mehr Stimmen?",
    "wahl": "Eine Stunde Tanz und zwei Stunden Spiele"
   },
   {
    "text": "Gleich lange Zeiten passen zu gleich vielen Stimmen. Wie oft stecken die 8 Spielstimmen in den 16 Tanzstimmen?",
    "wahl": "Je eineinhalb Stunden"
   }
  ]
 },
 {
  "frage": "Eine Wäscherei verspricht, mit einer neuen Maschine jede Woche 200 Liter Wasser zu sparen. Im einzigen Test wurden gleich viele Tücher wie früher mit 200 Litern weniger Wasser gewaschen. Was belegt der Test?",
  "id": "modul-v1-A-bne-6-quellen-zusatz",
  "wege": [
   {
    "text": "Vergleiche «einziger Test» und «jede Woche». Für wie viele weitere Wochen liegen Messwerte vor?",
    "wahl": "Die Einsparung in jeder künftigen Woche"
   },
   {
    "text": "Suche die Messungen aus den anderen Wäschereien. Wie viele Betriebe haben hier ein Ergebnis vorgelegt?",
    "wahl": "Die Einsparung aller Wäschereien im Ort"
   }
  ]
 },
 {
  "frage": "Eine Mensa meldet für gleich viele Mahlzeiten 9 kg weniger Küchenabfall. Beim Lieferbetrieb entstehen für dieselben Mahlzeiten 6 kg mehr. Wie ändert sich der Abfall beider Orte zusammen?",
  "id": "modul-v1-B-bne-6-quellen-zusatz",
  "wege": [
   {
    "text": "Wenn du 9 und 6 zusammenzählst, erhältst du 15. Gehen wirklich an beiden Orten die Abfallmengen zurück?",
    "wahl": "15 kg weniger"
   },
   {
    "text": "Vergleiche die Grössen der beiden Änderungen. Welche wiegt stärker, der Rückgang um 9 kg oder die Zunahme um 6 kg?",
    "wahl": "3 kg mehr"
   }
  ]
 },
 {
  "frage": "Ein Feld pro Schlag. Die Glocke klingt, schweigt und klingt. Wie sieht die Spur aus?",
  "id": "modul-v1-A-musik-1-klang-v1",
  "wege": [
   {
    "text": "Hör auf den Anfang. Die Glocke klingt schon. Was gehört ins erste Feld?",
    "wahl": "Leer, Punkt, Punkt"
   },
   {
    "text": "Deine Pause ist ganz am Ende. Bei welchem Schlag schweigt die Glocke im Auftrag?",
    "wahl": "Punkt, Punkt, leer"
   }
  ]
 },
 {
  "frage": "Ein Strich steht für einen Ton. Erst hörst du ein langes «Mmm», dann ein kurzes «Piep». Welche Spur passt?",
  "id": "modul-v1-B-musik-1-klang-v1",
  "wege": [
   {
    "text": "Beide Striche sind kurz. Wie zeigst du, dass das «Mmm» länger dauert?",
    "wahl": "Zwei kurze Striche"
   },
   {
    "text": "Was hörst du zuerst, das lange «Mmm» oder das kurze «Piep»?",
    "wahl": "Kurzer Strich, langer Strich"
   }
  ]
 },
 {
  "frage": "Ein Vogel singt tief, dann hoch. Wohin führt die Tonspur?",
  "id": "modul-v1-A-musik-1-paar-v2",
  "wege": [
   {
    "text": "Der Vogel beginnt tief. Wäre ein Ton darunter höher oder noch tiefer?",
    "wahl": "Nach unten"
   },
   {
    "text": "Bleibt die Spur auf einer Höhe, klingen beide Töne gleich hoch. Singt der Vogel so?",
    "wahl": "Gerade weiter"
   }
  ]
 },
 {
  "frage": "Zwei Uhren ticken gleich lange. Die rote tickt dreimal, die blaue sechsmal. Wo hörst du mehr Ticks?",
  "id": "modul-v1-B-musik-1-paar-v2",
  "wege": [
   {
    "text": "Zähle bei beiden Uhren zuerst drei Ticks ab. Bei welcher bleiben noch Ticks übrig?",
    "wahl": "Bei der roten Uhr"
   },
   {
    "text": "Zu jedem roten Tick passt ein blauer. Bleiben blaue Ticks übrig?",
    "wahl": "Bei beiden gleich viele"
   }
  ]
 },
 {
  "frage": "Vier Schläge kommen in gleichen Abständen. Nur Schlag zwei soll stark sein. Was passt?",
  "id": "modul-v1-A-musik-2-tempo-v1",
  "wege": [
   {
    "text": "Bei «stark, leise» ist der erste Schlag stark. Wie soll der zweite klingen?",
    "wahl": "Stark, leise, leise, leise"
   },
   {
    "text": "Vor dem starken Schlag hörst du zwei leise. Wie viele stehen vor Platz zwei?",
    "wahl": "Leise, leise, stark, leise"
   }
  ]
 },
 {
  "frage": "Ein grosser Punkt heisst laut, ein kleiner leise. Du liest «klein, klein, gross». Wie klingt der Schluss?",
  "id": "modul-v1-B-musik-2-tempo-v1",
  "wege": [
   {
    "text": "Schau auf den letzten Punkt. Ist er so klein wie die beiden davor?",
    "wahl": "Leise"
   },
   {
    "text": "Auch am Schluss steht ein Punkt. Ist dort eine Pause oder ein Ton?",
    "wahl": "Still"
   }
  ]
 },
 {
  "frage": "Eine Rassel klingt kurz, kurz, lang. Welches Echo wiederholt das genau?",
  "id": "modul-v1-A-musik-2-saite-v1",
  "wege": [
   {
    "text": "In deinem Echo ist der zweite Klang lang. Wie klingt die Rassel an dieser Stelle?",
    "wahl": "Kurz, lang, kurz"
   },
   {
    "text": "Dein Echo beginnt lang. Wie viele kurze Klänge kommen im Ruf vor dem langen?",
    "wahl": "Lang, kurz, kurz"
   }
  ]
 },
 {
  "frage": "Ein Korn in einer Rassel springt gegen die Wand der Dose. Was macht dabei das Klack?",
  "id": "modul-v1-B-musik-2-saite-v1",
  "wege": [
   {
    "text": "Das Muster ist schon vor dem Klack da. Was trifft genau beim Klack auf die Dose?",
    "wahl": "Das Muster auf der Dose"
   },
   {
    "text": "Das Korn hat auch in Ruhe seine Farbe. Was passiert erst beim Klack?",
    "wahl": "Die Farbe des Korns"
   }
  ]
 },
 {
  "frage": "Im Lied kommt ein Ruf, dann eine neue Strophe und dann derselbe Ruf. Der Ruf heisst A. Welche Folge passt?",
  "id": "modul-v1-A-musik-3-melodie-v1",
  "wege": [
   {
    "text": "Zwei A am Anfang bedeuten zwei Rufe direkt hintereinander. Was kommt im Lied nach dem ersten Ruf?",
    "wahl": "A A B"
   },
   {
    "text": "Das letzte B wäre nochmals die Strophe. Welchen Teil hörst du am Schluss erneut?",
    "wahl": "A B B"
   }
  ]
 },
 {
  "frage": "Ein Ruf steigt zweimal und sinkt einmal. Deine Antwort soll jede Richtung umkehren. Was passt?",
  "id": "modul-v1-B-musik-3-melodie-v1",
  "wege": [
   {
    "text": "Der Ruf beginnt mit einem Anstieg. Wenn auch die Antwort steigt, ist die Richtung dann umgekehrt?",
    "wahl": "Auf, auf, ab"
   },
   {
    "text": "Prüfe den zweiten Schritt. Der Ruf steigt dort noch einmal. In welche Richtung muss die Antwort gehen?",
    "wahl": "Ab, auf, auf"
   }
  ]
 },
 {
  "frage": "Beim Puppenlied verdeckt die Trommel die leise Singstimme. Nur die Stärke der Trommel darf sich ändern. Was hilft?",
  "id": "modul-v1-A-musik-3-lautstaerke-v1",
  "wege": [
   {
    "text": "Schneller heisst kürzere Abstände. Darfst du bei diesem Auftrag das Tempo ändern?",
    "wahl": "Schneller trommeln"
   },
   {
    "text": "Schon jetzt ist die Stimme kaum zu hören. Was hörst du noch deutlicher, wenn die Trommel stärker wird?",
    "wahl": "Lauter trommeln"
   }
  ]
 },
 {
  "frage": "Die Flöte spielt die Melodie. Die Begleitung soll in drei Lautstärkestufen immer leiser werden. Welche Reihe passt?",
  "id": "modul-v1-B-musik-3-lautstaerke-v1",
  "wege": [
   {
    "text": "Lies nur «mittel, laut». Wird die Begleitung schon bei diesem ersten Wechsel leiser?",
    "wahl": "Mittel, laut, leise"
   },
   {
    "text": "Am Ende steht «laut». Wo müsste die leiseste Stufe stehen, wenn die Stärke immer weiter abnimmt?",
    "wahl": "Leise, mittel, laut"
   }
  ]
 },
 {
  "frage": "Ein Takt hat vier Schläge. Auf eins und zwei spielst du. Drei ist eine Pause. Wann folgt der nächste Ton direkt nach dieser Pause?",
  "id": "modul-v1-A-musik-4-puls-v1",
  "wege": [
   {
    "text": "Schlag drei gehört ganz der Pause. Können dort zugleich Pause und nächster Ton stehen?",
    "wahl": "Auf drei"
   },
   {
    "text": "Wie viele stille Schläge lägen vor dem neuen Takt, wenn auch auf vier kein Ton käme?",
    "wahl": "Auf eins im nächsten Takt"
   }
  ]
 },
 {
  "frage": "Ein Kanon hat einen gleichmässigen Puls. Gruppe Rot beginnt auf Schlag 1. Blau wartet die Schläge 1 bis 4 ab und singt dann dieselbe Melodie. Wann beginnt Blau?",
  "id": "modul-v1-B-musik-4-puls-v1",
  "wege": [
   {
    "text": "Auf Schlag 4 wartet Blau noch. Welcher Schlag beginnt, sobald dieser vorbei ist?",
    "wahl": "Auf Schlag 4"
   },
   {
    "text": "Bei einem Start auf 6 würde Blau auch auf Schlag 5 noch warten. Wie viele Schläge wären das insgesamt?",
    "wahl": "Auf Schlag 6"
   }
  ]
 },
 {
  "frage": "Im Tonbild bedeutet höher auf dem Blatt einen höheren Ton. Grössere Kreise heissen lauter. Zwei Kreise stehen gleich hoch. Der zweite ist grösser. Was hörst du?",
  "id": "modul-v1-A-musik-4-vertiefung-zeichen-v1",
  "wege": [
   {
    "text": "Vergleiche die Lage der Kreise. Liegt der zweite weiter oben oder braucht er nur mehr Platz?",
    "wahl": "Höher und gleich laut"
   },
   {
    "text": "Ein leiserer Ton hätte einen kleineren Kreis. Wie ändern sich Grösse und Höhe hier wirklich?",
    "wahl": "Tiefer und leiser"
   }
  ]
 },
 {
  "frage": "Ein Zug im Hörspiel zieht davon. Sein Pfeifton soll gleich hoch bleiben und leiser wirken. Die Höhe der Punkte zeigt die Tonhöhe, ihre Grösse die Stärke. Welche Spur passt?",
  "id": "modul-v1-B-musik-4-vertiefung-zeichen-v1",
  "wege": [
   {
    "text": "Tiefer gesetzte Punkte ändern die Tonhöhe. Was muss beim Zugpfiff gleich bleiben?",
    "wahl": "Immer tiefer, gleich grosse Punkte"
   },
   {
    "text": "Die Reihe liegt richtig. Würde der Zug mit immer grösseren Punkten lauter oder leiser klingen?",
    "wahl": "Gleich hoch, immer grössere Punkte"
   }
  ]
 },
 {
  "frage": "Ein Trommelteil A soll zwischen den verschiedenen Teilen B und C und an beiden Enden stehen. Welcher Plan passt?",
  "id": "modul-v1-A-musik-5-werte-v1",
  "wege": [
   {
    "text": "B und C stehen hier direkt nebeneinander. Welcher Teil müsste sie trennen?",
    "wahl": "A B C A A"
   },
   {
    "text": "Das Stück endet hier mit C. Wie muss es enden, wenn die Trommel auch am Schluss dran ist?",
    "wahl": "A A B A C"
   }
  ]
 },
 {
  "frage": "Ein Ruf dauert vier Schläge. Ein Viertel zählt einen Schlag, ein Achtel einen halben. Zwei Achtel und zwei Viertel sind schon da. Was fehlt?",
  "id": "modul-v1-B-musik-5-werte-v1",
  "wege": [
   {
    "text": "Drei Schläge sind schon gefüllt. Reicht ein weiterer halber Schlag für den ganzen Ruf?",
    "wahl": "Ein Achtel"
   },
   {
    "text": "Zähle die drei vorhandenen Schläge und noch zwei dazu. Passt das in vier Schläge?",
    "wahl": "Zwei Viertel"
   }
  ]
 },
 {
  "frage": "Eine Gruppe soll ein Crescendo bei gleichem Tempo spielen. Welcher Probenbericht passt?",
  "id": "modul-v1-A-musik-5-begriffe-v2",
  "wege": [
   {
    "text": "Die Töne bleiben hier gleich laut. Was soll sich bei einem Crescendo ändern, während der Puls gleich bleibt?",
    "wahl": "Die Töne blieben gleich laut und folgten schneller."
   },
   {
    "text": "Die Abstände stimmen. Geht die Lautstärke bei einem Crescendo nach unten oder nach oben?",
    "wahl": "Die Töne wurden leiser, die Schlagabstände blieben gleich."
   }
  ]
 },
 {
  "frage": "Die Schläge folgen neu jede halbe Sekunde statt jede Sekunde. Alle bleiben gleich kräftig. Was ändert sich?",
  "id": "modul-v1-B-musik-5-begriffe-v2",
  "wege": [
   {
    "text": "Alle Schläge sind gleich kräftig. Woran könntest du merken, dass die Musik lauter wird?",
    "wahl": "Die Musik wird lauter."
   },
   {
    "text": "Früher verging bis zum nächsten Schlag eine Sekunde, jetzt eine halbe. Wartest du länger oder kürzer?",
    "wahl": "Das Tempo wird langsamer."
   }
  ]
 },
 {
  "frage": "Ein Motiv aus drei gleich langen Tönen steigt, dann fällt es. Nur die Lautstärke soll sich ändern. Welche Wiederholung passt?",
  "id": "modul-v1-A-musik-6-aufnahme-v2",
  "wege": [
   {
    "text": "«Leiser» passt zur Stärke. Welches zweite Merkmal würdest du mit «kürzer» verändern?",
    "wahl": "Dieselben Töne kürzer und leiser"
   },
   {
    "text": "Lauter spielen ist erlaubt. Bleibt die Dauer jedes Tons gleich, wenn du ihn länger hältst?",
    "wahl": "Dieselben Töne länger und lauter"
   }
  ]
 },
 {
  "frage": "Aufnahme eins enthält einen Ruf. In Aufnahme zwei singen vier Stimmen denselben Ruf gleichzeitig und auf gleicher Tonhöhe. Wie viele verschiedene Melodien erklingen in Aufnahme zwei?",
  "id": "modul-v1-B-musik-6-aufnahme-v2",
  "wege": [
   {
    "text": "Gesucht ist nur die zweite Aufnahme. Gibt es darin neben dem gemeinsamen Ruf noch eine andere Tonfolge?",
    "wahl": "Zwei"
   },
   {
    "text": "Vergleiche die vier Stimmen Ton für Ton. Wie viele verschiedene Folgen müsstest du für sie aufschreiben?",
    "wahl": "Vier"
   }
  ]
 },
 {
  "frage": "Zwei Muster starten auf Schlag 1. Die Trommel spielt auf 1, 3, 5, 7, 9 und die Glocke auf 1, 4, 7, 10. Wann treffen sie sich nach dem Start zuerst wieder?",
  "id": "modul-v1-A-musik-6-tempozahl-v2",
  "wege": [
   {
    "text": "Die Trommel spielt auf 5. Zwischen welchen beiden Schlägen der Glocke liegt diese 5?",
    "wahl": "Auf Schlag 5"
   },
   {
    "text": "Suche die 9 bei der Glocke. Welche kleinere Zahl kommt nach dem Start in beiden Listen vor?",
    "wahl": "Auf Schlag 9"
   }
  ]
 },
 {
  "frage": "Bei 60 Schlägen pro Minute beginnen zwei Stimmen gemeinsam auf 1 und wieder auf 5. Wie lange dauert der Abstand bei 120 Schlägen pro Minute?",
  "id": "modul-v1-B-musik-6-tempozahl-v2",
  "wege": [
   {
    "text": "Vier Sekunden passen zum ersten Tempo. Was passiert mit dieser Zeit, wenn in derselben Minute doppelt so viele Schläge kommen?",
    "wahl": "4 Sekunden"
   },
   {
    "text": "Fünf halbe Sekunden wären fünf Abstände. Beginne bei 1 und zähle nur die Sprünge bis zur 5.",
    "wahl": "2,5 Sekunden"
   }
  ]
 },
 {
  "frage": "Der Weg der Schnecke macht keine Kurve. Welche Linie passt?",
  "id": "modul-v1-A-gestalten-1-linie-v1",
  "wege": [
   {
    "text": "Am Kreis dreht die Schnecke immer weiter ab. Soll sie ihre Richtung ändern?",
    "wahl": "Ein Kreis"
   },
   {
    "text": "Die Welle biegt sich hoch und runter. Bleibt die Schnecke dabei auf geradem Weg?",
    "wahl": "Eine Welle"
   }
  ]
 },
 {
  "frage": "Für wilde Böen gilt die Regel «viele kleine Schlaufen». Welche Spur passt?",
  "id": "modul-v1-B-gestalten-1-linie-v1",
  "wege": [
   {
    "text": "Wo macht der gerade Strich eine Schlaufe?",
    "wahl": "Ein langer gerader Strich"
   },
   {
    "text": "Ein Punkt ist nur ein Fleck. Wie viele kleine Kringel siehst du darin?",
    "wahl": "Ein einzelner Punkt"
   }
  ]
 },
 {
  "frage": "Auf jedes der vier Felder soll ein Stern. Nur einer soll dunkel sein. Was passt?",
  "id": "modul-v1-A-gestalten-1-form-v1",
  "wege": [
   {
    "text": "Du hast zwei dunkle Sterne. Wie viele davon müssten noch hell werden?",
    "wahl": "Zwei helle und zwei dunkle Sterne"
   },
   {
    "text": "Nur ein Stern darf dunkel bleiben. Wie viele von den vier Sternen brauchen dann noch Licht?",
    "wahl": "Vier dunkle Sterne"
   }
  ]
 },
 {
  "frage": "Du suchst einen Stempel für drei gleiche Formen ohne Ecken. Welchen nimmst du?",
  "id": "modul-v1-B-gestalten-1-form-v1",
  "wege": [
   {
    "text": "Das Dreieck hat drei Ecken. Welche Form hat gar keine Ecken?",
    "wahl": "Ein Dreieck"
   },
   {
    "text": "Wo zwei Seiten des Quadrats zusammentreffen, ist eine Ecke. Wie viele solche Stellen findest du?",
    "wahl": "Ein Quadrat"
   }
  ]
 },
 {
  "frage": "Eine gelbe Sonne sitzt genau in der Mitte des Bildes. Nur ihr Ort soll sich ändern. Welcher Plan passt?",
  "id": "modul-v1-A-gestalten-2-bildteil-v2",
  "wege": [
   {
    "text": "Die Sonne wird rot. Ist sie dabei aus der Mitte gewandert?",
    "wahl": "Die Sonne in der Mitte rot malen"
   },
   {
    "text": "Eine grössere Sonne kann noch am selben Ort sein. Wo liegt ihre Mitte jetzt?",
    "wahl": "Eine grössere Sonne in die Mitte malen"
   }
  ]
 },
 {
  "frage": "Eine Karte hat links ein kleines Fenster. Hinter der Karte liegt links ein Mond und rechts ein Stern. Was siehst du durch das Fenster genau über dem Mond?",
  "id": "modul-v1-B-gestalten-2-bildteil-v2",
  "wege": [
   {
    "text": "Der Stern ist rechts. Auf welcher Seite ist das Fenster?",
    "wahl": "Nur den Stern"
   },
   {
    "text": "Das Fenster ist nur links. Gibt es auch rechts ein Loch für den Stern?",
    "wahl": "Mond und Stern zusammen"
   }
  ]
 },
 {
  "frage": "Ein runder Deckel trägt nur am Rand Farbe. Du drückst ihn flach aufs Blatt. Welche Spur bleibt?",
  "id": "modul-v1-A-gestalten-2-spur-v1",
  "wege": [
   {
    "text": "Die Mitte des Deckels hat keine Farbe. Wie könnte sie das Blatt füllen?",
    "wahl": "Ein ganz gefüllter Kreis"
   },
   {
    "text": "Ein Quadrat hat vier Ecken. Wie viele Ecken hat der runde Deckel?",
    "wahl": "Ein Quadrat"
   }
  ]
 },
 {
  "frage": "Unter dünnem Papier liegt ein Blatt mit dicken Adern. Du reibst mit einem Wachsstift flach darüber. Wo ist die Farbe meist kräftiger?",
  "id": "modul-v1-B-gestalten-2-spur-v1",
  "wege": [
   {
    "text": "Das Papier liegt auch auf den dicken Adern. Was drückt dort von unten gegen den Stift?",
    "wahl": "Nur neben dem Blatt"
   },
   {
    "text": "Denk an eine dicke Ader und die flache Stelle daneben. Liegt das Papier an beiden Stellen gleich hoch?",
    "wahl": "Überall genau gleich"
   }
  ]
 },
 {
  "frage": "Im Papierbild fehlt ein Stück vom Rand des Mondes. Genau dort liegt eine Wolke aus Papier darüber. Was wirkt näher?",
  "id": "modul-v1-A-gestalten-3-vertiefung-spielzeug-v1",
  "wege": [
   {
    "text": "Wäre der Mond vorn, würde dann die Wolke ein Stück von seinem Rand verdecken?",
    "wahl": "Der Mond"
   },
   {
    "text": "Das Papier ist gleich. Prüfe an der Lücke, welches Papierstück auf dem anderen liegt.",
    "wahl": "Beide gleich nah, weil beide aus Papier sind"
   }
  ]
 },
 {
  "frage": "Eine Blume soll vor einem Zaun stehen. Der Zaun soll einen Teil des Hauses verdecken. In welcher Reihenfolge legst du die Teile von unten nach oben?",
  "id": "modul-v1-B-gestalten-3-vertiefung-spielzeug-v1",
  "wege": [
   {
    "text": "In deinem Plan liegt der Zaun über der Blume. Welches der beiden Teile soll weiter vorn zu sehen sein?",
    "wahl": "Blume, Haus, Zaun"
   },
   {
    "text": "Das Haus liegt obenauf. Kann der Zaun darunter noch einen Teil des Hauses verdecken?",
    "wahl": "Zaun, Blume, Haus"
   }
  ]
 },
 {
  "frage": "Auf einer Reihe gleich grosser blauer Fische zeigen die Striche nach oben. Nur die Richtung der Striche soll wechseln. Was passt?",
  "id": "modul-v1-A-gestalten-3-vertiefung-schablone-v2",
  "wege": [
   {
    "text": "Statt Blau hast du Grün gewählt. Sind die Striche damit schon in eine andere Richtung gedreht?",
    "wahl": "Grüne Fische mit Strichen nach oben"
   },
   {
    "text": "Wie kannst du die Richtung eines Strichs zeigen, wenn du ihn durch einen Punkt ersetzt? Prüfe auch die Grösse der Fische.",
    "wahl": "Grössere blaue Fische mit Punkten"
   }
  ]
 },
 {
  "frage": "Die Striche auf einem Band folgen so aufeinander. Hoch, quer, quer, hoch, quer, quer. Welches ist das kürzeste Stück, das sich wiederholt?",
  "id": "modul-v1-B-gestalten-3-vertiefung-schablone-v2",
  "wege": [
   {
    "text": "Wiederhole «hoch, quer». An dritter Stelle kommt nun «hoch». Was steht dort auf dem Band?",
    "wahl": "Hoch, quer"
   },
   {
    "text": "Dein Stück beginnt quer. Wie steht der allererste Strich links auf dem Band?",
    "wahl": "Quer, hoch, quer"
   }
  ]
 },
 {
  "frage": "Du zeichnest einen Bus in drei Bildern immer von der Seite. Nur in Bild zwei fährt er hinter einen Baum. Was passt für Bild zwei?",
  "id": "modul-v1-A-gestalten-4-sicht-v1",
  "wege": [
   {
    "text": "Wenn der Bus den Stamm verdeckt, fährt er davor. Soll er im zweiten Bild vor oder hinter dem Baum fahren?",
    "wahl": "Der Bus verdeckt den ganzen Stamm."
   },
   {
    "text": "Um nur das Dach zu sehen, müsstest du von oben schauen. Von wo siehst du den Bus in allen drei Bildern?",
    "wahl": "Man sieht nur das Busdach von oben."
   }
  ]
 },
 {
  "frage": "Auf drei gleich grossen Bildern fliegt ein Ball nach rechts über eine Mauer und sinkt wieder. Wann zeichnest du ihn am höchsten?",
  "id": "modul-v1-B-gestalten-4-sicht-v1",
  "wege": [
   {
    "text": "Im ersten Bild hat der Ball die Mauer noch vor sich. In welchem Bild erreicht er die Stelle über der Mauer?",
    "wahl": "Im ersten Bild vor der Mauer"
   },
   {
    "text": "Der Ball ist im letzten Bild schon gesunken. War er vor dem Sinken höher oder tiefer?",
    "wahl": "Im letzten Bild nach dem Sinken"
   }
  ]
 },
 {
  "frage": "Eine schwarze Katze soll allein durch den Unterschied in der Helligkeit auffallen. Welcher Hintergrund hilft am meisten?",
  "id": "modul-v1-A-gestalten-4-vertiefung-himmel-v1",
  "wege": [
   {
    "text": "Schwarz und Dunkelgrau sind beide dunkel. Welches Papier ist viel heller als die Katze?",
    "wahl": "Dunkelgraues Papier"
   },
   {
    "text": "Wo erkennst du einen Helligkeitssprung, wenn beidseits des Katzenrands Schwarz liegt?",
    "wahl": "Schwarzes Papier"
   }
  ]
 },
 {
  "frage": "Zwei gleich dunkle Boote sind gleich gross. Eins liegt vor hellem Himmel, eins vor fast ebenso dunklen Felsen. Wo erkennst du den Umriss durch die Helligkeit besser?",
  "id": "modul-v1-B-gestalten-4-vertiefung-himmel-v1",
  "wege": [
   {
    "text": "Boot und Felsen sind fast gleich dunkel. Vor welchem Hintergrund hebt sich der Bootsrand deutlicher ab?",
    "wahl": "Vor den dunklen Felsen"
   },
   {
    "text": "Die Boote sind gleich dunkel. Vergleiche nun die beiden Hintergründe. Sind sie auch gleich hell?",
    "wahl": "Auf beiden Bildern genau gleich"
   }
  ]
 },
 {
  "frage": "Zwei gleich grosse Laternen stehen unterschiedlich weit von dir entfernt. Welche Darstellung lässt die hintere weiter weg wirken?",
  "id": "modul-v1-A-gestalten-5-tiefe-v1",
  "wege": [
   {
    "text": "Welche Laterne wirkt näher, wenn du eine von zwei gleichen Laternen im Bild deutlich grösser siehst?",
    "wahl": "Die hintere grösser zeichnen"
   },
   {
    "text": "Wenn du die hintere auf die vordere Laterne klebst, welche verdeckt dann die andere?",
    "wahl": "Die hintere über die vordere kleben"
   }
  ]
 },
 {
  "frage": "Ein Bühnenbild soll sowohl das Boot am Ufer als auch die Insel weit hinten zeigen. Im engen Rahmen ist nur das Boot sichtbar. Was hilft?",
  "id": "modul-v1-B-gestalten-5-tiefe-v1",
  "wege": [
   {
    "text": "Im engen Rahmen ist schon nur das Boot zu sehen. Was passiert mit dem Ausschnitt, wenn du noch näher kommst?",
    "wahl": "Noch näher an das Boot herangehen"
   },
   {
    "text": "Die Insel muss zu sehen sein. Woran wäre sie zu erkennen, wenn das Boot alles von ihr verdeckt?",
    "wahl": "Die Insel hinter dem Boot ganz verdecken"
   }
  ]
 },
 {
  "frage": "Ein Pfeil soll nach einem einzigen Stempeldruck nach rechts zeigen. Du blickst gerade auf die Druckfläche. Oben bleibt beim Abdruck oben. Wie muss der Pfeil auf dem Stempel zeigen?",
  "id": "modul-v1-A-gestalten-5-druck-v1",
  "wege": [
   {
    "text": "Eine Spitze rechts auf der Druckfläche landet links auf dem Blatt. Auf welcher Seite brauchst du sie nach dem Druck?",
    "wahl": "Nach rechts"
   },
   {
    "text": "Oben bleibt beim Druck oben. Kann eine nach oben zeigende Spitze so auf einmal nach rechts zeigen?",
    "wahl": "Nach oben"
   }
  ]
 },
 {
  "frage": "Auf einer Druckplatte liegt ein Blatt als ausgesparte Form. Nur die Fläche darum trägt blaue Farbe. Was erscheint auf weissem Papier?",
  "id": "modul-v1-B-gestalten-5-druck-v1",
  "wege": [
   {
    "text": "Die Blattform ist auf der Platte ohne Farbe. Welche Stelle müsste für dein blaues Blatt Farbe tragen?",
    "wahl": "Ein blaues Blatt auf weissem Grund"
   },
   {
    "text": "Für ein ganz blaues Bild bräuchte die ganze Platte Farbe. Welche Stelle ist aber ausgespart?",
    "wahl": "Eine ganz blaue Fläche"
   }
  ]
 },
 {
  "frage": "Im Trickfilm fährt ein Koffer in gleich grossen Schritten nach rechts. Er startet bei Marke 2 und endet im dritten Bild bei 8. Wo liegt er im zweiten Bild?",
  "id": "modul-v1-A-gestalten-5-vertiefung-film-v1",
  "wege": [
   {
    "text": "Vergleiche die beiden Sprünge von 2 auf 4 und von 4 auf 8. Sind beide gleich weit?",
    "wahl": "Bei 4"
   },
   {
    "text": "Bei der 7 ist nur noch eine Einheit bis zur 8 übrig. Wie weit wäre der erste Schritt von 2 auf 7?",
    "wahl": "Bei 7"
   }
  ]
 },
 {
  "frage": "Nur ein Papierfisch soll sich im Film bewegen. Auf Bild zwei sind Fisch, Algen und Bildrand gegenüber dem Tisch verschoben. Welche Korrektur macht den Vergleich eindeutig?",
  "id": "modul-v1-B-gestalten-5-vertiefung-film-v1",
  "wege": [
   {
    "text": "Wandern Fisch und Algen gemeinsam, bleibt ihr Abstand gleich. Woran sähe man, dass nur der Fisch schwimmt?",
    "wahl": "Alle Teile gleich weit verschieben"
   },
   {
    "text": "Bei einem neuen Blickwinkel können auch die Algen im Bild wandern. Wie hältst du deren Lage im Bild fest?",
    "wahl": "Für jedes Bild die Blickrichtung wechseln"
   }
  ]
 },
 {
  "frage": "Ein Plakat soll aus fünf Metern gut lesbar sein. Nur die Schriftgrösse steht zur Wahl. Welcher Vergleich prüft das am besten?",
  "id": "modul-v1-A-gestalten-6-vertiefung-plakate-v1",
  "wege": [
   {
    "text": "Liegt es am Abstand, an den Wörtern oder an der Schriftgrösse? Prüfe, welche zwei Bedingungen gleich bleiben sollen.",
    "wahl": "Andere Texte aus verschiedenen Abständen lesen"
   },
   {
    "text": "Zwei Dinge ändern sich. Könnte die bessere Lesbarkeit auch an der neuen Farbe liegen?",
    "wahl": "Schriftfarbe und Grösse zusammen ändern"
   }
  ]
 },
 {
  "frage": "Zwei Plakate unterscheiden sich nur durch die Lage des Datums. Ziel ist, dass es sofort auffällt. Welches Ergebnis stützt die Wahl für oben?",
  "id": "modul-v1-B-gestalten-6-vertiefung-plakate-v1",
  "wege": [
   {
    "text": "Die Farbe gefällt. Weisst du damit auch, wie viele Personen das Datum sofort fanden?",
    "wahl": "Die Farbe gefiel in beiden Fassungen gleich gut."
   },
   {
    "text": "Wie dick das Papier ist, weisst du jetzt. Welche Zahl müsste man für «oben» und «unten» vergleichen?",
    "wahl": "Beide Plakate wurden auf dickes Papier gedruckt."
   }
  ]
 },
 {
  "frage": "Eine grosse Hand hält im Vordergrund eine winzige Spielfigur. Im engen Ausschnitt sieht man nur die Figur. Was zeigt besonders deutlich, wie klein sie ist?",
  "id": "modul-v1-A-gestalten-6-perspektive-v2",
  "wege": [
   {
    "text": "Ein grosses Gesicht im Bild kann zu einer winzigen Figur gehören. Womit könnte man im gleichen Bild ihre Grösse vergleichen?",
    "wahl": "Nur das Gesicht der Figur vergrössern"
   },
   {
    "text": "Der Ausschnitt zeigt die Figur bereits allein. Welcher bekannte Gegenstand fehlt als Massstab?",
    "wahl": "Die ganze Hand ausserhalb des Rahmens lassen"
   }
  ]
 },
 {
  "frage": "Ein Ast verdeckt die Turmmitte. Der Bildrand schneidet Spitze und Fuss des Turms ab. Wie zeigst du beide Enden und behältst die Tiefenwirkung?",
  "id": "modul-v1-B-gestalten-6-perspektive-v2",
  "wege": [
   {
    "text": "Selbst wenn du oben die Spitze sichtbar machst, was fehlt unten noch? Was zeigt nach dem Entfernen des Astes, wie weit hinten der Turm steht?",
    "wahl": "Nur den oberen Rand verschieben und den Ast entfernen"
   },
   {
    "text": "Schon im ersten Rahmen fehlen beide Enden. Kommt beim Verkleinern um die Mitte mehr oder weniger vom Turm ins Bild?",
    "wahl": "Den Rahmen um die Turmmitte verkleinern"
   }
  ]
 },
 {
  "frage": "Zwei gleiche Blätter sind zu Zelten gefaltet. Beim roten Zelt sind die Füsse weit auseinander. Beim blauen sind sie ganz nah. Welches hat den breiteren Stand?",
  "id": "modul-v1-A-technik-1-stoff-v1",
  "wege": [
   {
    "text": "Beim blauen Zelt sind die Füsse nah beieinander. Ist da viel oder wenig Platz dazwischen?",
    "wahl": "Das blaue Zelt"
   },
   {
    "text": "Beide Blätter waren gleich. Sind auch die Füsse nach dem Falten gleich weit auseinander?",
    "wahl": "Beide gleich"
   }
  ]
 },
 {
  "frage": "Ein Papierdach soll auf zwei Kanten stehen. Welche Form passt?",
  "id": "modul-v1-B-technik-1-stoff-v1",
  "wege": [
   {
    "text": "Ein flaches Blatt liegt mit der ganzen Seite am Boden. Wie kann es nur auf zwei Kanten stehen?",
    "wahl": "Ein flach liegendes Blatt"
   },
   {
    "text": "Kannst du an der Kugel zwei gerade Kanten finden, auf denen sie steht?",
    "wahl": "Ein Blatt als Kugel"
   }
  ]
 },
 {
  "frage": "Eine Dose hat ein rundes Loch. Was deckt es ganz zu?",
  "id": "modul-v1-A-technik-1-rollen-v1",
  "wege": [
   {
    "text": "Schau in die Mitte des Rings. Ist die Öffnung dort zu?",
    "wahl": "Ein kleiner Ring mit offener Mitte"
   },
   {
    "text": "Der Deckel ist kleiner als das Loch. Was bleibt am Rand noch offen?",
    "wahl": "Ein Deckel kleiner als das Loch"
   }
  ]
 },
 {
  "frage": "Um ein rundes Etui soll ein Band eng herumliegen. Welches passt?",
  "id": "modul-v1-B-technik-1-rollen-v1",
  "wege": [
   {
    "text": "Ein Klotz ist kurz und fest. Kann er das runde Etui ganz umschliessen?",
    "wahl": "Ein kurzer Holzklotz"
   },
   {
    "text": "Der Stab bleibt gerade. Wie soll er sich an die runde Seite schmiegen?",
    "wahl": "Ein starrer gerader Stab"
   }
  ]
 },
 {
  "frage": "Eine feste Karte ist vier Kästchen breit. Du schiebst sie gerade von oben in eine Tasche. Bei welcher Öffnung bleibt neben der Karte noch Platz?",
  "id": "modul-v1-A-technik-2-plan-v1",
  "wege": [
   {
    "text": "Vier Kästchen für die Öffnung und vier für die Karte. Wie viele Kästchen bleiben frei?",
    "wahl": "Bei vier Kästchen Breite"
   },
   {
    "text": "Vergleiche drei Kästchen mit den vier der Karte. Passt schon die Karte allein hindurch?",
    "wahl": "Bei drei Kästchen Breite"
   }
  ]
 },
 {
  "frage": "Ein Beutel soll oft auf und zu gehen. Welcher Verschluss passt?",
  "id": "modul-v1-B-technik-2-plan-v1",
  "wege": [
   {
    "text": "Die Naht geht rundherum. Wo bleibt eine Stelle zum Öffnen?",
    "wahl": "Eine rundum zugenähte Öffnung"
   },
   {
    "text": "Die Öffnung klebt fest zu. Lässt sich der Beutel damit immer wieder öffnen und schliessen?",
    "wahl": "Eine fest zugeklebte Öffnung"
   }
  ]
 },
 {
  "frage": "Eine Kugelbahn biegt nach links. Die Kugel rollt oft geradeaus aus der Kurve. Wo hilft ein Rand?",
  "id": "modul-v1-A-technik-2-vertiefung-bahn-v1",
  "wege": [
   {
    "text": "Die Kugel verlässt die Bahn schon in der Kurve. Kommt sie überhaupt bis zum Rand hinter dem Ziel?",
    "wahl": "Nur hinter dem Ziel"
   },
   {
    "text": "Ein Rand quer über den Start sperrt den Weg. Wo braucht die Kugel Hilfe beim Abbiegen?",
    "wahl": "Quer über den Start"
   }
  ]
 },
 {
  "frage": "Ein glattes Dach ist links hoch und rechts tief. Wohin laufen Tropfen, die herunterrollen?",
  "id": "modul-v1-B-technik-2-vertiefung-bahn-v1",
  "wege": [
   {
    "text": "Links ist das Dach hoch. Müsste ein Tropfen auf dem Weg nach links hinauf oder hinunter rollen?",
    "wahl": "Zum linken Rand"
   },
   {
    "text": "Die Tropfen rollen nach unten. Liegt das Ende ihrer Bahn höher oder tiefer als der Anfang?",
    "wahl": "Zum höchsten Punkt"
   }
  ]
 },
 {
  "frage": "Auf einem Band siehst du «Stern, Herz, Stern, Herz, Stern, Herz». Welches ist das kürzeste Stück, das du von Anfang an wiederholen kannst?",
  "id": "modul-v1-A-technik-2-faden-v1",
  "wege": [
   {
    "text": "Wiederhole nur den Stern. Welche zweite Form fehlt dann auf dem Band?",
    "wahl": "Stern"
   },
   {
    "text": "Dieses Stück fängt mit einem Herz an. Welche Form siehst du ganz am Anfang des Bandes?",
    "wahl": "Herz, Stern"
   }
  ]
 },
 {
  "frage": "Das Muster heisst «rot, rot, weiss». Dein Band endet bisher mit «rot, rot, weiss, rot, rot». Was kommt jetzt?",
  "id": "modul-v1-B-technik-2-faden-v1",
  "wege": [
   {
    "text": "Mit noch einem Rot hättest du drei rote Teile in Folge. Wie viele sind es im Muster?",
    "wahl": "Rot"
   },
   {
    "text": "Suche Blau im ersten Stück des Musters. Welche Farbe steht dort an dritter Stelle?",
    "wahl": "Blau"
   }
  ]
 },
 {
  "frage": "Beim Weben soll immer oben und unten wechseln. Der erste Faden stimmt. Du siehst «oben, unten, oben, oben, unten». Wo liegt der erste Fehler?",
  "id": "modul-v1-A-technik-3-weben-v1",
  "wege": [
   {
    "text": "Am zweiten Faden liegt der Streifen unten. Wechselt er am dritten mit «oben» die Lage?",
    "wahl": "Am dritten Faden"
   },
   {
    "text": "Am ersten Faden liegt der Streifen oben. Wo muss er am zweiten liegen?",
    "wahl": "Am zweiten Faden"
   }
  ]
 },
 {
  "frage": "Eine Webreihe verläuft «unten, oben, unten, oben». Die nächste soll an jedem Platz genau umgekehrt liegen. Welche passt?",
  "id": "modul-v1-B-technik-3-weben-v1",
  "wege": [
   {
    "text": "Beide Reihen beginnen mit «unten». Wie müsste die zweite Reihe beginnen, damit die Lage wechselt?",
    "wahl": "Unten, oben, unten, oben"
   },
   {
    "text": "Die ersten beiden Plätze passen. Am dritten steht zweimal «unten». Wo muss der neue Faden dort liegen?",
    "wahl": "Oben, unten, unten, oben"
   }
  ]
 },
 {
  "frage": "Ein Stoffzeichen soll fertig 12 cm lang sein. Oben legst du 2 cm um, unten nichts. Wie lang muss der Stoff vorher sein?",
  "id": "modul-v1-A-technik-3-messen-v2",
  "wege": [
   {
    "text": "Mit 10 cm wäre der Stoff schon vor dem Umlegen kürzer als 12 cm. Wird er durch das Umlegen länger oder kürzer?",
    "wahl": "10 cm"
   },
   {
    "text": "Von den 12 cm würden oben 2 cm verschwinden. Wie viel Stoff ist danach noch zu sehen?",
    "wahl": "12 cm"
   }
  ]
 },
 {
  "frage": "Ein Band beginnt am Lineal bei 3 cm und endet bei 20 cm. An beiden Enden legst du je 1 cm um. Wie lang ist es danach?",
  "id": "modul-v1-B-technik-3-messen-v2",
  "wege": [
   {
    "text": "Die 17 cm sind die Länge vor dem Umlegen. Wie viel davon wird an jedem Ende umgelegt?",
    "wahl": "17 cm"
   },
   {
    "text": "Die ersten 3 cm des Lineals liegen vor dem Band. Ziehe sie von der Endmarke ab, bevor du die beiden Enden abziehst.",
    "wahl": "18 cm"
   }
  ]
 },
 {
  "frage": "Zwei Papierbrücken liegen über derselben Lücke. Eine ist flach, eine gefaltet. Wie prüfst du nur die Wirkung der Faltung?",
  "id": "modul-v1-A-technik-3-modell-v2",
  "wege": [
   {
    "text": "Liegt ein Unterschied an der Faltung oder an der Papiersorte? Wie kannst du die Papiersorte bei beiden gleich halten?",
    "wahl": "Verschiedene Papiere und gleiche Last"
   },
   {
    "text": "Eine Stütze in der Mitte bekommt nur die flache Brücke. Was wäre dann ausser der Faltung noch verschieden?",
    "wahl": "Nur die flache Brücke in der Mitte stützen"
   }
  ]
 },
 {
  "frage": "Eine Papierbrücke liegt links und rechts auf. Zwischen den Auflagen sind zwölf Kästchen frei. Wo teilt eine zusätzliche Stütze die Strecke in zwei gleiche Teile?",
  "id": "modul-v1-B-technik-3-modell-v2",
  "wege": [
   {
    "text": "Links wären vier Kästchen. Wie viele der zwölf lägen dann noch rechts? Sind es auch vier?",
    "wahl": "Vier Kästchen von links"
   },
   {
    "text": "Wenn neun Kästchen links liegen, bleiben drei rechts. Wie müssen sich die beiden Strecken ändern, damit sie gleich werden?",
    "wahl": "Neun Kästchen von links"
   }
  ]
 },
 {
  "frage": "Zwei Zahnräder greifen aussen ineinander. Von vorne siehst du das linke im Uhrzeigersinn drehen. Wie dreht das rechte aus derselben Sicht?",
  "id": "modul-v1-A-technik-4-vertiefung-rad-v1",
  "wege": [
   {
    "text": "Rechts am linken Rad wandern die Zähne abwärts. Bei welcher Drehrichtung wandern auch links am rechten Rad die Zähne abwärts?",
    "wahl": "Im Uhrzeigersinn"
   },
   {
    "text": "Das erste Rad bewegt seine Zähne in die Lücken des zweiten. Was geschieht mit den Zähnen des zweiten Rads am Kontakt?",
    "wahl": "Es bleibt immer stehen."
   }
  ]
 },
 {
  "frage": "Auf einer Skizze dreht sich ein rundes Rad um seine feste Mitte. Sein Rand stösst an ein Gehäuse. Welche Änderung schafft mehr Platz, wenn die Mitte fest bleibt?",
  "id": "modul-v1-B-technik-4-vertiefung-rad-v1",
  "wege": [
   {
    "text": "Wo liegt der Rand eines grösseren Rads bei gleicher Mitte, näher an der Mitte oder weiter davon weg?",
    "wahl": "Ein grösseres Rad einzeichnen"
   },
   {
    "text": "Ein anderer Pfeil ändert die Drehrichtung. Wird dadurch der Abstand zwischen Mitte und Rand kleiner?",
    "wahl": "Nur den Drehpfeil umkehren"
   }
  ]
 },
 {
  "frage": "Ein Stoffteil einer Hülle soll zwischen zwei Seitennähten 16 cm breit sein. Jede Seite braucht 1 cm Zugabe. Welche Breite planst du?",
  "id": "modul-v1-A-technik-4-schnitt-v1",
  "wege": [
   {
    "text": "Mit 17 cm hast du insgesamt einen Zentimeter übrig. Reicht das für einen Zentimeter auf jeder Seite?",
    "wahl": "17 cm"
   },
   {
    "text": "Schon der Platz zwischen den Nähten misst 16 cm. Wo bleibt auf 14 cm noch Platz für die beiden Zugaben?",
    "wahl": "14 cm"
   }
  ]
 },
 {
  "frage": "Eine flache Kartenhülle hat zwei gleich grosse Seiten. Oben soll die Karte herauskönnen. Welche Kanten verbindest du fest?",
  "id": "modul-v1-B-technik-4-schnitt-v1",
  "wege": [
   {
    "text": "Verfolge die obere Kante. Durch welche Öffnung könnte die Karte nach oben hinaus, wenn alle vier Kanten fest verbunden sind?",
    "wahl": "Alle vier Kanten"
   },
   {
    "text": "Die obere Naht versperrt den Ausgang. Prüfe ausserdem, ob unten schon ein Boden die Karte hält.",
    "wahl": "Nur links und oben"
   }
  ]
 },
 {
  "frage": "Welcher Versuch vergleicht die Aufnahme von Wasser bei zwei Stoffarten fair?",
  "id": "modul-v1-A-technik-4-vergleich-v1",
  "wege": [
   {
    "text": "Könnte die erste Probe mehr Wasser aufnehmen, weil sie doppelt so gross ist? Wie vergleichst du gleich viel Stofffläche?",
    "wahl": "Eine doppelt so grosse Probe der ersten Sorte"
   },
   {
    "text": "Eine Probe hat doppelt so viel Zeit. Wie lange sollten die beiden Proben im Vergleich zueinander Wasser aufnehmen dürfen?",
    "wahl": "Für eine Sorte doppelt so lange warten"
   }
  ]
 },
 {
  "frage": "Streifen aus zwei Kartonsorten sollen sich unter einer Last biegen. Ein Streifen ist doppelt so breit. Was musst du für einen fairen Vergleich zuerst ändern?",
  "id": "modul-v1-B-technik-4-vergleich-v1",
  "wege": [
   {
    "text": "Die Länge zu ändern hilft beim Unterschied in der Breite noch nicht. Welches Mass ist bei einem Streifen doppelt so gross?",
    "wahl": "Den breiteren Streifen noch länger machen"
   },
   {
    "text": "Mit zwei Lasten käme ein weiterer Unterschied dazu. Welcher Unterschied ist an den Streifen schon vor dem Belasten sichtbar?",
    "wahl": "Auf jeden Streifen eine andere Last legen"
   }
  ]
 },
 {
  "frage": "Auf einem Stoff zeigen alle Drachenköpfe nach oben. Zwei gleiche Taschen sollen die Drachen später aufrecht zeigen. Welche Anordnung passt?",
  "id": "modul-v1-A-technik-5-vertiefung-stoff-v1",
  "wege": [
   {
    "text": "Stell dir die Tasche mit der Oberkante bei den Füssen vor. Wo sind bei ihr nachher die Drachenköpfe?",
    "wahl": "Eine Oberkante zeigt zu den Köpfen und eine zu den Füssen."
   },
   {
    "text": "An beiden Oberkanten wären die Drachenfüsse. Wohin würden die Köpfe dann auf den beiden Taschen zeigen?",
    "wahl": "Beide Oberkanten zeigen zu den Füssen."
   }
  ]
 },
 {
  "frage": "Ein ungemusterter Rest ist 12 cm breit und 8 cm hoch. Rechtecke von 6 cm mal 4 cm sollen ohne Lücken hineinpassen. Wie viele ganze Teile erhältst du ohne Schnittverlust?",
  "id": "modul-v1-B-technik-5-vertiefung-stoff-v1",
  "wege": [
   {
    "text": "Lege im Plan zwei Teile nebeneinander in die erste Reihe und eines darunter. Welche rechteckige Fläche bleibt daneben frei?",
    "wahl": "Drei"
   },
   {
    "text": "Jedes Teil braucht 24 cm². Vergleiche die Fläche für sechs Teile mit den 96 cm² des ganzen Rests.",
    "wahl": "Sechs"
   }
  ]
 },
 {
  "frage": "Ein Modellrahmen verschiebt sich seitlich. Du willst die Wirkung einer festen Diagonale prüfen. Welcher zweite Plan hilft?",
  "id": "modul-v1-A-technik-5-vertiefung-gummi-v1",
  "wege": [
   {
    "text": "Grösse und Material wechseln. Welches Bauteil fehlt in diesem Plan, um den Einfluss einer Diagonale zu prüfen?",
    "wahl": "Ein kleinerer Rahmen aus anderem Material"
   },
   {
    "text": "Könnte die Bewegung schon an der neuen Grösse oder den Gelenken liegen? Welche einzelne Verbindung soll hinzukommen?",
    "wahl": "Ein grösserer Rahmen mit zwei neuen Gelenken"
   }
  ]
 },
 {
  "frage": "Ein Modellwagen rollt schwer. Du vergrösserst nur den Abstand zwischen Rad und Seitenwand. Was gehört als Beobachtung ins Protokoll?",
  "id": "modul-v1-B-technik-5-vertiefung-gummi-v1",
  "wege": [
   {
    "text": "Ein Sieg ist eine Vorhersage. Welche Strecke lässt sich beim jetzigen Versuch mit der früheren vergleichen?",
    "wahl": "Der Wagen wird bestimmt immer gewinnen."
   },
   {
    "text": "Das Urteil über die Zeichnung beschreibt eine Vorliebe. Woran erkennst du im Versuch, wie weit der Wagen tatsächlich rollt?",
    "wahl": "Die neue Zeichnung gefällt allen."
   }
  ]
 },
 {
  "frage": "Ein Loch samt schwachem Rand ist 5 cm breit und 3 cm hoch. Ein rechteckiger Flicken soll an jeder Seite 2 cm auf festem Stoff liegen. Welche Mindestmasse braucht er?",
  "id": "modul-v1-A-technik-6-test-v1",
  "wege": [
   {
    "text": "Von 7 cm Breite bleiben neben den 5 cm nur 2 cm insgesamt. Wie viel wird für links und rechts zusammen gebraucht?",
    "wahl": "7 cm mal 5 cm"
   },
   {
    "text": "Die Breite reicht. Ziehe von 5 cm Höhe die 3 cm für das Loch ab. Reicht der Rest für je 2 cm oben und unten?",
    "wahl": "9 cm mal 5 cm"
   }
  ]
 },
 {
  "frage": "Eine Reparatur muss in allen drei gleichen Tests halten. Danach zählt der geringste Stoffbedarf. P hält dreimal mit 48 cm², Q zweimal mit 40 cm² und R dreimal mit 60 cm². Welcher Flicken passt?",
  "id": "modul-v1-B-technik-6-test-v1",
  "wege": [
   {
    "text": "Q braucht am wenigsten Stoff. Wie viele der drei geforderten Prüfungen hat Q aber bestanden?",
    "wahl": "Q"
   },
   {
    "text": "R besteht alle Prüfungen. Welcher weitere Flicken hält dreimal und braucht weniger als 60 cm²?",
    "wahl": "R"
   }
  ]
 },
 {
  "frage": "Vier Aussenzahnräder stehen in einer Reihe. Jedes greift ins nächste. Das erste dreht sich von vorne im Uhrzeigersinn. Wie dreht sich das letzte von vorne?",
  "id": "modul-v1-A-technik-6-vertiefung-wechsel-v1",
  "wege": [
   {
    "text": "Nach zwei Richtungswechseln dreht sich Rad drei wie Rad eins. Was bewirkt der letzte Kontakt zwischen Rad drei und vier?",
    "wahl": "Im Uhrzeigersinn"
   },
   {
    "text": "Ein Wechsel findet beim Übergang von Rad zu Rad statt. Ändert sich bei einer weiteren Umdrehung die Anordnung der Räder?",
    "wahl": "Es wechselt bei jeder Umdrehung die Richtung."
   }
  ]
 },
 {
  "frage": "Ein Zahnradmodell bekommt ein Gehäuse. Danach sind die mittleren Räder verborgen. Was zeigt später am besten, wie die Drehung übertragen wird?",
  "id": "modul-v1-B-technik-6-vertiefung-wechsel-v1",
  "wege": [
   {
    "text": "Die Vorderseite verdeckt die mittleren Räder. Wo könntest du auf diesem Bild die Stellen erkennen, an denen sich ihre Zähne treffen?",
    "wahl": "Ein Bild nur der geschlossenen Vorderseite"
   },
   {
    "text": "Eine Farbliste beschreibt die Hülle. Welche Zeichen bräuchtest du für die Drehrichtung jedes einzelnen Rads?",
    "wahl": "Eine Liste der Gehäusefarben"
   }
  ]
 },
 {
  "frage": "Auf dem Plan steht ein Kasten in der Mitte. Links ist die Bahn frei. Rechts ist sie zu. Wo führt ein freier Weg zum Ziel dahinter?",
  "id": "modul-v1-A-sport-1-richtung-v2",
  "wege": [
   {
    "text": "Schau auf die rechte Bahn. Ist sie offen oder gesperrt?",
    "wahl": "Rechts durch die Sperre"
   },
   {
    "text": "Mitten im Weg steht der Kasten. Auf welcher Seite zeigt der Plan Platz neben ihm?",
    "wahl": "Mitten durch den Kasten"
   }
  ]
 },
 {
  "frage": "Ein Ball soll auf dem Plan um eine Insel herum zum Ziel. Oben und unten ist Platz. Welche zwei Wege sind frei?",
  "id": "modul-v1-B-sport-1-richtung-v2",
  "wege": [
   {
    "text": "Oben ist Platz. Wo ist noch ein Weg um die Insel, ohne durch sie zu gehen?",
    "wahl": "Durch die Insel und oben herum"
   },
   {
    "text": "Unten ist frei. Gibt es auf der anderen Seite der Insel auch Platz?",
    "wahl": "Durch die Insel und unten herum"
   }
  ]
 },
 {
  "frage": "Im Zielspiel zählt der Rand mit. Der Ball bleibt genau auf dem Rand. Was zählt ihr?",
  "id": "modul-v1-A-sport-1-punkte-v2",
  "wege": [
   {
    "text": "Der Ball liegt am Rand. Gehört der Rand heute zum Ziel?",
    "wahl": "Keinen Treffer"
   },
   {
    "text": "Wie viele Bälle liegen auf dem Rand? Jeder Ball zählt nur einmal.",
    "wahl": "Zwei Treffer"
   }
  ]
 },
 {
  "frage": "Heute gilt «Nur ganz im Kreis gibt es einen Punkt». Ein Ball liegt ganz drin. Ein zweiter liegt halb draussen. Wie viele Punkte gibt es?",
  "id": "modul-v1-B-sport-1-punkte-v2",
  "wege": [
   {
    "text": "Für zwei Punkte müssten beide Bälle ganz im Kreis liegen. Wie liegt der zweite Ball?",
    "wahl": "Zwei Punkte"
   },
   {
    "text": "Schau nur auf den ersten Ball. Liegt er ganz im Kreis?",
    "wahl": "Keinen Punkt"
   }
  ]
 },
 {
  "frage": "Der Gruss geht so «Winken, nicken». Nur der Anfang soll neu sein. Was passt?",
  "id": "modul-v1-A-sport-1-folge-v1",
  "wege": [
   {
    "text": "Dein Gruss beginnt noch mit Winken. Welcher Teil sollte neu sein?",
    "wahl": "Winken, klatschen"
   },
   {
    "text": "Das Klatschen ist neu. Womit soll der Gruss wie vorher enden?",
    "wahl": "Klatschen, winken"
   }
  ]
 },
 {
  "frage": "Eine Figur hebt die Hände. Die zweite zeigt die Bewegung in die andere Richtung. Was zeigt sie?",
  "id": "modul-v1-B-sport-1-folge-v1",
  "wege": [
   {
    "text": "Beide Figuren zeigen nach oben. Welche Richtung wäre das Gegenteil?",
    "wahl": "Die Hände auch heben"
   },
   {
    "text": "Wenn die Hände still sind, bewegen sie sich gar nicht. Wie geht es andersherum als hinauf?",
    "wahl": "Die Hände still halten"
   }
  ]
 },
 {
  "frage": "Rot zeigt eine Bewegung. Blau macht sie nach. Bei einem Gong wechseln die Rollen. Wer zeigt nach dem ersten Gong vor?",
  "id": "modul-v1-A-sport-2-signal-v1",
  "wege": [
   {
    "text": "Rot hat schon vor dem Gong gezeigt. Wer ist nach dem Tausch an der Reihe?",
    "wahl": "Rot"
   },
   {
    "text": "Wenn beide vorzeigen, wer macht dann die Bewegung nach?",
    "wahl": "Beide zugleich"
   }
  ]
 },
 {
  "frage": "Sonne und Mond spielen zu zweit. Die Sonne beginnt mit dem Ball. Beim Klatschen wechselt der Ball. Beim Singen bleibt er. Erst wird geklatscht, dann gesungen. Wer hat ihn jetzt?",
  "id": "modul-v1-B-sport-2-signal-v1",
  "wege": [
   {
    "text": "Beim Klatschen gibt die Sonne den Ball ab. Kommt er beim Singen wieder zurück?",
    "wahl": "Die Sonne"
   },
   {
    "text": "Es gibt nur einen Ball. Bei wem bleibt er, wenn nach dem Wechsel gesungen wird?",
    "wahl": "Beide"
   }
  ]
 },
 {
  "frage": "Ein Weg dauert fünf Schläge. Auf zwei und vier ist Pause. Wo steht ein Schritt?",
  "id": "modul-v1-A-sport-2-muster-v1",
  "wege": [
   {
    "text": "Auf Platz zwei steht in deiner Reihe ein Schritt. Was ist aber für diesen Platz geplant?",
    "wahl": "Auf eins, zwei und drei"
   },
   {
    "text": "Zwei und vier sind die Pausen. Welche Plätze auf dem Plan bleiben für die Schritte übrig?",
    "wahl": "Auf zwei und vier"
   }
  ]
 },
 {
  "frage": "Auf dem Hinweg steht «Schritt, Pause, Schritt, Pause, Pause». Auf dem Rückweg liest du die Zeichen von hinten. Wie beginnst du?",
  "id": "modul-v1-B-sport-2-muster-v1",
  "wege": [
   {
    "text": "Am Ende des Hinwegs steht keine Bewegung. Mit welchem Zeichen beginnt also der Rückweg?",
    "wahl": "Mit zwei Schritten"
   },
   {
    "text": "Schritt und Pause stehen vorn auf dem Hinweg. Was steht ganz hinten und direkt davor?",
    "wahl": "Mit einem Schritt und einer Pause"
   }
  ]
 },
 {
  "frage": "Zwei Staffelwege führen an einer Fahne und danach an einem Tor vorbei. Die Übergabe ist an der Fahne. Erst nach dem Ruf «Los» geht es weiter. Welcher Eintrag passt auf beide Pläne?",
  "id": "modul-v1-A-sport-3-staffel-v2",
  "wege": [
   {
    "text": "Das Tor kommt erst nach der Fahne. Wo soll die Übergabe stattfinden?",
    "wahl": "Am Tor auf «Los» warten"
   },
   {
    "text": "Die Fahne stimmt. Welches Wort gibt im Plan das Zeichen zum Weitergehen?",
    "wahl": "An der Fahne schon bei «Bereit» starten"
   }
  ]
 },
 {
  "frage": "Die Übergabe ist beim roten Ring neben einer Bank. Auf Weg A liegt ein roter Ring bei einer Bank. Auf Weg B liegt ein roter Ring am Brunnen und ein blauer bei der Bank. Welcher Weg passt?",
  "id": "modul-v1-B-sport-3-staffel-v2",
  "wege": [
   {
    "text": "Der rote Ring auf Weg B liegt am Brunnen. Was müsste stattdessen neben ihm stehen?",
    "wahl": "Nur Weg B"
   },
   {
    "text": "A passt. Welche Farbe hat auf B der Ring direkt neben der Bank?",
    "wahl": "Beide Wege"
   }
  ]
 },
 {
  "frage": "Ein direkter Pass ist gesperrt. Über die Seite ist der Weg frei. Die Regel verlangt genau einen Bodenkontakt vor dem Fang. Was zählt?",
  "id": "modul-v1-A-sport-3-bogen-v2",
  "wege": [
   {
    "text": "Der Seitenweg ist frei. Wo berührt der Ball bei diesem Plan vor dem Fang den Boden?",
    "wahl": "Seitenweg ohne Bodenkontakt"
   },
   {
    "text": "Vergleiche die zwei Bodenkontakte mit der Regel. Wie viele sind zu viel?",
    "wahl": "Seitenweg mit zwei Bodenkontakten"
   }
  ]
 },
 {
  "frage": "Für einen Punkt muss die Figur vom Start zum Stern und zurück. Der obere Weg ist gesperrt, der untere in beide Richtungen frei. Welcher Plan zählt?",
  "id": "modul-v1-B-sport-3-bogen-v2",
  "wege": [
   {
    "text": "Die Figur hat den Stern erreicht. Welches zweite Stück fehlt für den Punkt?",
    "wahl": "Unten zum Stern und dort bleiben"
   },
   {
    "text": "Der Rückweg unten ist frei. Ist der obere Weg für den Hinweg offen oder gesperrt?",
    "wahl": "Oben zum Stern und unten zurück"
   }
  ]
 },
 {
  "frage": "Auf dem Plan steht eine Abwehrfigur genau zwischen Ball und Kreis. Die Linie vom Ball zum Dreieck ist frei. Die Fängerfigur wechselt vom Kreis zum Dreieck. Was ändert sich?",
  "id": "modul-v1-A-sport-4-vertiefung-freilauf-v1",
  "wege": [
   {
    "text": "Die Abwehr bleibt auf der Linie zum Kreis. Liegt sie auch auf der neuen Linie zum Dreieck?",
    "wahl": "Der direkte Passweg bleibt gesperrt."
   },
   {
    "text": "Schau auf den Plan vor dem Wechsel. Wer steht zwischen dem Ball und dem Kreis?",
    "wahl": "Beide Wege sind von Anfang an frei."
   }
  ]
 },
 {
  "frage": "Vor einem Schritt zur Seite verdeckt ein Pfosten die Ballfigur. Danach kann man sie ganz sehen. Welche Aussage beschreibt nur die Beobachtung?",
  "id": "modul-v1-B-sport-4-vertiefung-freilauf-v1",
  "wege": [
   {
    "text": "Man sieht die Figur nach dem Schritt. Zeigt der Plan auch schon, wie ein Pass endet?",
    "wahl": "Der Pass wird sicher gelingen."
   },
   {
    "text": "Kannst du an der freien Sicht erkennen, was die Figur schon lange wollte? Was kannst du nach dem Schritt tatsächlich sehen?",
    "wahl": "Die Ballfigur wollte schon lange passen."
   }
  ]
 },
 {
  "frage": "Im Tanz beginnt der Kreis auf Schlag 1 mit zwei Schlägen Winken. Der Stern wartet diese zwei Schläge ab. Dann drehen beide die Hände. Wann beginnt die gemeinsame Bewegung?",
  "id": "modul-v1-A-sport-4-choreo-v1",
  "wege": [
   {
    "text": "Der zweite Schlag gehört noch zum Winken. Wann ist der erste Schlag danach?",
    "wahl": "Auf Schlag 2"
   },
   {
    "text": "Begänne die Drehung auf 4, bliebe Schlag 3 frei. Steht nach dem Winken noch eine Pause im Plan?",
    "wahl": "Auf Schlag 4"
   }
  ]
 },
 {
  "frage": "Zwei Figuren öffnen gleichzeitig auf 2 die Arme. Rot braucht einen Schlag dafür und Blau drei Schläge. Was ist gleich?",
  "id": "modul-v1-B-sport-4-choreo-v1",
  "wege": [
   {
    "text": "Vergleiche einen Schlag für Rot mit drei Schlägen für Blau. Wie viele Schläge länger dauert die blaue Bewegung?",
    "wahl": "Die Dauer der Bewegung"
   },
   {
    "text": "Nach einem Schlag ist Rot fertig. Wie viele Schläge braucht Blau dann noch?",
    "wahl": "Das Ende der Bewegung"
   }
  ]
 },
 {
  "frage": "Die Uhr läuft an zwei gleich langen Strecken weiter. Am ersten Ziel zeigt sie 18 Sekunden, am zweiten 38 Sekunden. Wie lange dauerte der zweite Abschnitt?",
  "id": "modul-v1-A-sport-4-zeit-v1",
  "wege": [
   {
    "text": "Die 38 Sekunden umfassen beide Strecken. Welche Anzeige musst du abziehen, um nur die zweite Zeit zu erhalten?",
    "wahl": "38 Sekunden"
   },
   {
    "text": "Wenn auch der zweite Abschnitt 18 Sekunden dauerte, stünde die Uhr bei 36. Welche Zeit fehlt noch bis zur Anzeige 38?",
    "wahl": "18 Sekunden"
   }
  ]
 },
 {
  "frage": "Drei gleich lange Abschnitte beginnen bei 0 Sekunden. Die Uhr zeigt danach 12, 24 und 36 Sekunden. Wie gleichmässig waren die Abschnittszeiten?",
  "id": "modul-v1-B-sport-4-zeit-v1",
  "wege": [
   {
    "text": "36 Sekunden umfassen die ganze Strecke. Wie lange dauert nur das Stück zwischen den Anzeigen 24 und 36?",
    "wahl": "Der letzte dauerte dreimal so lang wie der erste."
   },
   {
    "text": "Rechne 24 minus 12 und 36 minus 24. Welcher Unterschied bleibt zwischen diesen Abschnittszeiten?",
    "wahl": "Der mittlere dauerte länger als der letzte."
   }
  ]
 },
 {
  "frage": "Zwei Plätze sind erreichbar. Bei P ist die Passlinie frei, aber am Ziel steht eine Abwehrfigur. Bei Q sind Linie und Ziel frei. Wo passt ein direkter Pass mit Platz zum Fangen?",
  "id": "modul-v1-A-sport-5-taktik-v1",
  "wege": [
   {
    "text": "Die Linie zu P ist frei. Wer steht aber schon an der Stelle, an der der Ball gefangen werden soll?",
    "wahl": "Bei P"
   },
   {
    "text": "Beide Linien sind offen. Vergleiche nun, ob an beiden Endpunkten gleich viel Platz zum Fangen bleibt.",
    "wahl": "Bei beiden Plätzen gleich gut"
   }
  ]
 },
 {
  "frage": "Vom Ball aus sind links und rechts zwei Passwege frei. Der Weg zur Mitte ist gesperrt. Beide Fängerfiguren stehen in der Mitte. Wie entstehen zwei verschiedene freie Anspielorte?",
  "id": "modul-v1-B-sport-5-taktik-v1",
  "wege": [
   {
    "text": "Links stehen jetzt zwei Figuren. Wie viele verschiedene Orte mit einer Figur sind damit erreichbar?",
    "wahl": "Beide Figuren zum linken Ort ziehen"
   },
   {
    "text": "Die rechte Figur ist erreichbar. Welche Linie führt zur zweiten Figur und ist diese Linie frei?",
    "wahl": "Eine Figur in der Mitte lassen und eine nach rechts ziehen"
   }
  ]
 },
 {
  "frage": "Auf dem gedrehten Plan zeigt der Nordpfeil zum rechten Blattrand. Zu welchem Blattrand zeigt Osten?",
  "id": "modul-v1-A-sport-5-orientierung-v1",
  "wege": [
   {
    "text": "Vom rechten zum oberen Rand geht es gegen den Uhrzeigersinn. In welchem Drehsinn liegt Osten von Norden aus?",
    "wahl": "Zum oberen Rand"
   },
   {
    "text": "Links liegt der Süden. Was liegt im Uhrzeigersinn auf halbem Weg vom Nordpfeil rechts zum Süden links?",
    "wahl": "Zum linken Rand"
   }
  ]
 },
 {
  "frage": "Am Start liegt ein Brunnen gerade vor dir. Auf dem Plan liegt er rechts vom Start. Wie drehst du das Blatt, damit die Richtung zum Brunnen nach vorne zeigt?",
  "id": "modul-v1-B-sport-5-orientierung-v1",
  "wege": [
   {
    "text": "Stell dir den Brunnen bei der 3 auf einer Uhr vor. Bei welcher Zahl läge er nach einer Vierteldrehung im Uhrzeigersinn?",
    "wahl": "Eine Vierteldrehung im Uhrzeigersinn"
   },
   {
    "text": "Eine halbe Drehung bringt den Brunnen von rechts nach links. Wie weit ist es von rechts bis gerade nach vorne?",
    "wahl": "Eine halbe Drehung"
   }
  ]
 },
 {
  "frage": "Eine Folge mit vier Schlägen beginnt auf 1. Der dritte Schlag jeder Gruppe ist betont. Welche Schläge sind in den ersten zwölf Schlägen betont?",
  "id": "modul-v1-A-sport-5-rhythmus-v2",
  "wege": [
   {
    "text": "Zwischen 3 und 6 beträgt der Abstand drei Schläge. Wie lang ist eine ganze Gruppe von einem Akzent bis zum nächsten?",
    "wahl": "3, 6 und 9"
   },
   {
    "text": "4, 8 und 12 sind die letzten Schläge. An welcher Stelle innerhalb der Gruppe liegt der Akzent?",
    "wahl": "4, 8 und 12"
   }
  ]
 },
 {
  "frage": "Eine Figur zeigt sechs Armkreise. Nur der dritte ist gross und setzt einen Akzent. Wie verschiebst du nur diesen Akzent auf den zweiten Schlag?",
  "id": "modul-v1-B-sport-5-rhythmus-v2",
  "wege": [
   {
    "text": "Platz vier kommt später als Platz drei. Soll der Akzent früher oder später kommen?",
    "wahl": "Den vierten Kreis gross und den dritten klein zeichnen"
   },
   {
    "text": "Wie viele Akzente entstehen, wenn auf den Plätzen zwei und drei grosse Kreise stehen?",
    "wahl": "Den zweiten und dritten Kreis gross zeichnen"
   }
  ]
 },
 {
  "frage": "Vier Figuren bilden ein Quadrat. Die vier Seiten sind freie Passwege, die Diagonalen sind gesperrt. Welcher Plan sieht vor dem Abschluss für jede Figur einen Ballkontakt vor?",
  "id": "modul-v1-A-sport-6-teilung-v2",
  "wege": [
   {
    "text": "Wenn nur zwei Nachbarn hin und her passen, wie viele Figuren bleiben ohne Ballkontakt?",
    "wahl": "Nur zwischen zwei Nachbarn hin und her passen"
   },
   {
    "text": "Die Verbindung gegenüberliegender Ecken ist gesperrt. Welche Wege sind auf dem Plan überhaupt frei?",
    "wahl": "Sofort diagonal zur gegenüberliegenden Figur passen"
   }
  ]
 },
 {
  "frage": "Zwölf Kinder verteilen sich gleichmässig auf drei Felder. Je zwei Kinder üben zusammen mit einem Ball. Welcher Plan gibt allen gleichzeitig eine Aufgabe mit Ball, wenn genug Platz ist?",
  "id": "modul-v1-B-sport-6-teilung-v2",
  "wege": [
   {
    "text": "Ein Paar je Feld ergibt drei Paare. Wie viele der zwölf Kinder hätten dann noch keine Aufgabe mit Ball?",
    "wahl": "Je ein Paar mit einem Ball pro Feld"
   },
   {
    "text": "Prüfe Feld zwei und drei getrennt. Woher bekommt dort jeweils das zweite Paar seinen Ball?",
    "wahl": "Alle zusätzlichen Bälle nur auf das erste Feld legen"
   }
  ]
 },
 {
  "frage": "Ein Fang in der Zone zählt zwei Punkte. Die Linie gehört zur Zone. Sonst gibt es einen Punkt. Rot fängt einmal auf der Linie und einmal ausserhalb. Blau fängt zweimal ganz im Inneren der Zone. Wie steht es?",
  "id": "modul-v1-A-sport-6-vergleich-v1",
  "wege": [
   {
    "text": "Für Rot ergeben zwei einfache Fänge 2 Punkte. Welcher der beiden Fänge gehört laut Linienregel aber in die Zone?",
    "wahl": "Rot 2, Blau 4"
   },
   {
    "text": "Für vier Punkte bräuchte Rot zwei Zonenfänge. Zählt der Fang ausserhalb der Zone auch doppelt?",
    "wahl": "Rot 4, Blau 4"
   }
  ]
 },
 {
  "frage": "Ein Punkt zählt, wenn beim Fang beide Füsse in der Zone sind. Die Linie ist draussen. Rot steht beim Fang auf der Linie und tritt dann hinein. Blau steht ganz innen und tritt nach dem Fang hinaus. Wer punktet?",
  "id": "modul-v1-B-sport-6-vergleich-v1",
  "wege": [
   {
    "text": "Rot betritt die Zone erst nach dem Fang. Wo stehen die Füsse beider Teams, genau als sie den Ball fangen?",
    "wahl": "Nur Rot"
   },
   {
    "text": "Blau steht beim Fang ganz innen. Zählt die Linie, auf der Rot in diesem Moment steht, schon zur Zone?",
    "wahl": "Beide Teams"
   }
  ]
 },
 {
  "frage": "Ab Schlag 3 hebt eine Figur die Arme über zwei Schläge von den Seiten bis auf Schulterhöhe. Wann beginnt das fertige zweite Standbild?",
  "id": "modul-v1-A-sport-6-vertiefung-folge-v1",
  "wege": [
   {
    "text": "Schlag 3 markiert den Beginn des Hebens. Haben die Arme da schon die fertige Haltung auf Schulterhöhe erreicht?",
    "wahl": "Auf Schlag 3"
   },
   {
    "text": "Beim Beginn von Schlag 4 ist erst ein Schlag vorbei. Wie viel von der zweischlägigen Bewegung fehlt noch?",
    "wahl": "Auf Schlag 4"
   }
  ]
 },
 {
  "frage": "Zwischen zwei Standbildern sollen die Hände von den Schultern zu den Hüften wandern. Der Übergang beginnt auf 2 und dauert bis zum Ende von 4. Welcher Eintrag beschreibt Zeit und Bewegung vollständig?",
  "id": "modul-v1-B-sport-6-vertiefung-folge-v1",
  "wege": [
   {
    "text": "Die Zeitangabe stimmt. Wo wären die Hände am Ende von Schlag 4, wenn die Figur die erste Haltung beibehielte?",
    "wahl": "Auf 2 bis 4 in der ersten Haltung bleiben"
   },
   {
    "text": "Vergleiche Start und Richtung. Die Hände beginnen an den Schultern schon auf 2. Wohin sollen sie bis zum Ende von 4 gelangen?",
    "wahl": "Auf 4 die Hände von den Hüften zu den Schultern heben"
   }
  ]
 }
]
"""#
}
