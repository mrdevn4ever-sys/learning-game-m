# Nach dem Jahresauftrag zwei Ideen vergleichen

[Produkt 3bd6fff](https://github.com/mrdevn4ever-sys/learning-game-m/commit/3bd6fff26d08e8c52edf434b0baad2ae7aadb380) · [Paketprüfungen](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52524807382/job/162503065888) · [Lesung und Gegenproben](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52525218899/job/162504472759) · [Gerätelauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52525788644)

Unter **Lernchecks und Jahresbilanz** das Fach öffnen. Nach dem ersten Auftrag, der Kontrollfrage, dem Vergleich, einer zweiten Anwendung und der eigenen Einschätzung erscheint **Zwei Ideen vergleichen**. Die Übung ist freiwillig. Sie lässt sich auch beim erneuten Öffnen des Rückblicks wählen.

## Wann sich die Hilfe ändert

| Beobachtung im Jahresauftrag | Einstieg in die Übung |
|---|---|
| Bestätigte Wahl weicht ab | Der Tipp ist bereits offen. Die App nennt die abweichende Wahl und lässt die Ursache offen. |
| Wahl passt, Kind war bei mindestens einer der beiden Tätigkeiten unsicher oder wollte üben | Der Tipp ist offen und die Erklärung bezieht sich auf die Selbsteinschätzung. |
| Wahl passt, aber es gab Hilfe beim ersten oder [zweiten Auftrag](jahreswechsel.md), die Antwort blieb offen, der Text wurde mitgelesen oder ein Tonstart ist unbelegt | Die App lädt zum eigenen Versuch ein. Sie leitet daraus keine Leistung ohne Hilfe ab. |
| Passende Wahl, zwei positive eigene Angaben und keine dieser Einschränkungen | Das Kind kann sofort einen Grund für die Wahl suchen. Ein Tipp bleibt verfügbar. |

In der Mathematikaufgabe in Klasse 1 gibt es neun braune und sechs weisse Eier. Zehn passen in den Korb. Alle braunen werden eingepackt. Im Nest bleiben fünf weisse Eier. Wer sechs wählt, kann am freien Platz im Korb nachprüfen, warum diese Antwort nicht passt. In der anschliessenden Frage sind es acht blaue und drei rote Perlen. Beim Auffädeln von zehn Perlen bleibt eine übrig.

**Wahl prüfen** bewertet ausschliesslich die bestätigte Wahl zu diesem Beispiel. Tipp und Teilschritt bleiben getrennt. Nach beiden kann man auch ohne Bewertung zur Lösung gehen. Dabei verfällt eine unbestätigte Wahl. Danach lässt sich eine weitere Frage beantworten. Das Beispiel bleibt bis zum eigenen Vergleich verdeckt. Eine mündliche, gezeichnete oder praktische Leistung bleibt ungeprüft.

## Was geprüft wurde

- Die [Daten](../../produkt/Packages/Sources/TaskEngine/Jahresfrage.swift) enthalten 64 Ideenpaare und 64 Folgefragen. Pro Profil gibt es 62 Paare in elf Lernbereichen. Englisch ist in der 3. und 4. Klasse nur in Luzern, Französisch nur im deutschsprachigen Bern enthalten. Die [kantonalen Bezüge](jahresaufgaben.md) gelten für den im Register genannten Jahresauftrag. Jede zusätzliche Aufgabe greift eine Teilhandlung auf.
- Bei der getrennten Lesung ohne Schlüssel war zuerst die Rückfrage zu 13 und 30 Taschen mehrdeutig. Die überarbeitete Aufgabe verlangt die Korrektur der Zahl. Beim Planvergleich steht jetzt ausdrücklich, dass die Post am selben Ort bleibt. In einer zweiten Lesung stimmten alle 64 Wahlen mit dem Schlüssel überein. Bei der offenen Musikfrage wurde anschliessend verdeutlicht, dass das Klatschen am Schluss das Stampfen ersetzt. Die beiden Lesungen sind Entwicklungskontrollen. Eine fachliche Freigabe liegt nicht vor.
- Das [Prüfprogramm](../../steuerung/werkzeuge/lernreise/jahresideen.py) kontrolliert die Wahlen, die Zugehörigkeit, die Eindeutigkeit der Texte innerhalb einer Karte, die Grenzen der Sprachwechsel und acht Rechnungen. Bei jeder Aufgabe wurden ein umgekehrter Schlüssel, ein Wahrheitswert als Zahl, eine fehlende Wahl, ein verdoppelter Tipp, eine wiederholte Frage und ein leerer Grund verworfen. Zusammen sind das 384 Gegenproben.
- Die [Pakettests](../../produkt/Packages/Tests/TaskEngineTests/JahresmappeTests.swift) setzen für 124 kantonale Zuordnungen die beiden ersten Antworten mit den beiden neuen Wahlen zusammen. In 496 Durchläufen wurden der unveränderte Bericht und Termin geprüft. Weitere Prüfungen betreffen den Zugang erst nach dem Rückblick, die Sprachstücke, nicht bestätigte Antworten und unzulässige Sprünge. Die [Geräteprüfung](geraetecheck.md) steht aus.

## Zuordnung zur Druckausgabe

Das Heft «Zwei Ideen im Vergleich» enthält die Aufgaben ab Seite 3, die gestuften Hilfen ab Seite 37, die Erklärungen und Folgefragen ab Seite 55 und die Vergleichsbeispiele ab Seite 89. Auf Seite 2 führt jedes Fach zur passenden Seite. Die Nummerierung gehört zu diesem Heft.

### 1. Klasse

| Blatt | Fach | Jahresauftrag | Neue Frage |
|---|---|---|---|
| 1.01 | Mathematik | Post in zwei Farben | Im Nest liegen 9 braune Eier. 6 weisse kommen dazu. Der Korb fasst 10 Eier. Du nimmst alle braunen und füllst ihn ganz. Wie viele Eier bleiben im Nest? |
| 1.02 | Deutsch | Die Lautlok | Im Bilderbuch piepst eine kleine Maus. Welches Wort reimt sich auf «Maus»? |
| 1.03 | Natur, Mensch, Gesellschaft | Wiesenbilder für zwei Alben | Ein roter und ein blauer Schal sind gleich lang. Ein zweiter roter Schal ist kürzer. Welcher Schal ist so lang wie der lange rote? |
| 1.04 | Medien und Informatik | Die Maus sucht den Käse | Vier Stufen führen nach oben. Der Kater steht auf Stufe 2. Mit jedem Schritt geht er eine Stufe. Wie kommt er auf Stufe 4? |
| 1.05 | Musik | Die Grille im Gras | Beim Fest hupt ein Auto lang, kurz, lang. Ein Strich heisst lang, ein Punkt kurz. Wie malst du die drei Töne? |
| 1.06 | Bildnerisches Gestalten | Die Spur der Schlittschuhe | Für ein Bild vom Meer malst du zweimal dieselbe blaue Wellenlinie. Eine ist ganz dünn, eine ganz dick. Was hast du verändert? |
| 1.07 | Textiles und Technisches Gestalten | Ein Schild für den Laden | Ein Papierbaum soll stehen. Du faltest unten einen Fuss nach vorn. Wie findest du heraus, ob ihm der Fuss hilft? |
| 1.08 | Bewegung und Sport | Zum Tor im Schnee | Auf dem Plan führt links ein Steg über den Bach zum Zelt. Rechts endet ein Weg am Bach. Du willst trocken zum Zelt. Welchen Weg nimmst du? |
| 1.09 | Zusammenleben und Umwelt | Vorhang auf für drei Tiere | Ada, Kim und Lou wollen schaukeln. Es gibt drei Runden. Pro Runde schaukelt ein Kind. Wie kommt jedes Kind dran? |
| 1.10 | Mathematik | Das volle Punkteheft | Auf ein Blech passen 10 Guetzli. Schon 8 liegen darauf. Du hast noch 5. Wie machst du das Blech voll? |

### 2. Klasse

| Blatt | Fach | Jahresauftrag | Neue Frage |
|---|---|---|---|
| 2.01 | Mathematik | Die Markenkasse | Du hast 3 Bündel mit je 10 Strohhalmen und 4 lose Halme. Du gibst 9 Halme ab. Wie viele bleiben? |
| 2.02 | Deutsch | Die Schachtel vom Basteltisch | Im Bus blieben zwei blaue Mützen liegen. Nur eine hat einen Stern. Sie liegt jetzt am Bahnhof. Welcher Zettel beschreibt genau diese Mütze zur Abholung? |
| 2.03 | Natur, Mensch, Gesellschaft | Eine weisse Spur | Auf dem Foto liegt ein Blumentopf auf der Seite. Erde liegt daneben. Welcher Satz beschreibt nur, was du auf dem Bild sehen kannst? |
| 2.04 | Medien und Informatik | Ein Stift mit Superkräften | Am Spielregal steht «12 Teile. Das lustigste Puzzle der Stadt!» Welche Angabe kannst du am Puzzle selbst prüfen? |
| 2.05 | Musik | Die Schritte der Maus | Du klatschst dreimal in gleichem Abstand. Nur der letzte Schlag ist leise. Gross heisst laut, klein heisst leise. Wie zeichnest du die Punkte? |
| 2.06 | Bildnerisches Gestalten | Was steckt im Schnee? | Du siehst nur einen runden Henkel. Dann zeigt das ganze Bild den Henkel an einer Tasse. Was erfährst du erst durch das ganze Bild? |
| 2.07 | Textiles und Technisches Gestalten | Das Versteck für den Papiermond | Du faltest eine Tasche für ein Billet. Oben steckt eine Klappe im Schlitz. Wie prüfst du, ob die Klappe das Billet in der Tasche hält? |
| 2.08 | Bewegung und Sport | Die Karten des Schattenpaars | Liv tanzt vor, Jan tanzt nach. Bei «Tausch» wechseln sie. Bei «Halt» bleiben beide stehen. Erst hörst du «Tausch», dann «Halt». Was passiert? |
| 2.09 | Zusammenleben und Umwelt | Ein Tisch für zwei Ideen | Zwei Gruppen teilen die Bühne für 20 Minuten. Der Chor singt 8 Minuten. Der Umbau dauert 3 Minuten. Wie lange kann die Tanzgruppe noch proben? |

### 3. Klasse

| Blatt | Fach | Jahresauftrag | Neue Frage |
|---|---|---|---|
| 3.01 | Mathematik | Die beiden Fotowände | Für den Markt packst du 18 Äpfel in Beutel zu je 3 Äpfeln. Du rechnest 18 geteilt durch 3 gleich 6. Was zählt die 6? |
| 3.02 | Deutsch | Die Spur zum Walskelett | Im Park geht es am Teich links zum Kiosk, dort rechts zur Schaukel. Du schreibst «Am Kiosk nach rechts zur Schaukel.» Welcher Satz gehört davor? |
| 3.03 | Englisch · LU | A kite in the sky | Auf einem Schild steht «a red ball». Du malst den Ball blau und zeichnest daneben einen roten Hut. Wie beschriftest du nur den Ball? |
| 3.04 | Französisch · BE | Le petit cirque | Im Puppentheater spielst du Luz. Neben dir steht Tom. Wie grüsst du Kim auf Französisch und stellst erst dich und dann Tom vor? |
| 3.05 | Natur, Mensch, Gesellschaft | Spuren auf dem Pausenplatz | Vom selben Ort siehst du den Mastschatten um 9 Uhr fünf Schritte nach links und um 12 Uhr zwei nach rechts. Die Schritte sind gleich gross. Was fällt auf? |
| 3.06 | Medien und Informatik | Die Post fährt im Zickzack | Ein Spielstein zieht je ein Feld vor, links, vor, links, vor, links. Wie beschreibst du alle Züge mit einer Wiederholung? |
| 3.07 | Musik | Post von der Eule | Eine Klingel klingt hoch, hoch, tief, tief. Dein Echo soll genau gleich klingen. Was summst du? |
| 3.08 | Bildnerisches Gestalten | Zwei Blätter auf dem Teich | Ein roter Becher verdeckt ein Stück vom Rand eines blauen Tellers. Du zeichnest nur, was du siehst. Welche Linie lässt du dort aus? |
| 3.09 | Textiles und Technisches Gestalten | Das Muster der Picknickdecke | Beim Flechten läuft ein Band oben, oben, unten, oben. Das nächste soll an jeder Kreuzung anders liegen. Was passt? |
| 3.10 | Bewegung und Sport | Der Sternenpass | Im Staffelspiel dürft ihr den Stab nur auf der Matte wechseln. Lia wartet dort. Wie zeigt ihr, wann Lia bereit ist und wann sie den Stab hat? |
| 3.11 | Zusammenleben und Umwelt | Die Karte mit der Papiereule | Ein Tonvogel soll heil ankommen. Du hast eine gepolsterte Leihdose oder dünnes Wegwerfpapier. Was spricht für die Dose und was kostet sie dich an Mühe? |

### 4. Klasse

| Blatt | Fach | Jahresauftrag | Neue Frage |
|---|---|---|---|
| 4.01 | Mathematik | Zwei Etappen | Beim Fest verteilt ihr 298 von 642 Lesezeichen. Um den Rest zu finden, rechnest du zuerst 642 minus 300. Wie geht es weiter? |
| 4.02 | Deutsch | An der Tür klingelt es | Ada legt Gummistiefel vor die Tür und spannt einen Schirm auf. Welcher Satz nennt eine Vermutung zu dieser Szene? |
| 4.03 | Englisch · LU | Seats for the puppet show | Am Telefon hörst du «We need thirteen bags. Sorry, thirty bags.» Wie bestätigst du die verbesserte Zahl auf Englisch mit den einzelnen Ziffern? |
| 4.04 | Französisch · BE | Les crayons du club | Du brauchst vier Bälle und willst so viele weisse wie möglich. «Il reste un ballon blanc et cinq ballons noirs.» Wie bittest du auf Französisch darum? |
| 4.05 | Natur, Mensch, Gesellschaft | Kresse am Fenster | Ihr prüft, wie Licht das Wachstum von Bohnen beeinflusst. Die Töpfe sind gleich. Eine Gruppe steht heller. Wie giesst und misst du die Pflanzen? |
| 4.06 | Medien und Informatik | Eine Fahne aus Kästchen | Ein Leuchtband zeigt von links 0 1 0 0 1 0. Eine 1 bedeutet Licht. Das dritte Feld soll zusätzlich leuchten. Welcher Code passt? |
| 4.07 | Musik | Der Takt der Druckerei | Für einen Sprechvers klopfst du drei Schläge. Auf Schlag zwei sollen zwei kurze Silben zu hören sein. Wie bleibt der nächste Schlag im Takt? |
| 4.08 | Bildnerisches Gestalten | Der Zug am Hügel | Ein Hund mit gepunktetem Halsband läuft von links hinter eine Mauer. Wie zeigst du im letzten Bild ohne Farbe, dass er rechts wieder hervorkommt? |
| 4.09 | Textiles und Technisches Gestalten | Die Räder der Turmuhr | Im Spielzeug greifen zwei Zahnräder nebeneinander ineinander. Am Treffpunkt bewegt sich der Rand des linken Rads nach oben. Was tut dort das rechte Rad? |
| 4.10 | Bewegung und Sport | Die freie Bahn für den Puck | Du planst auf einem Spielfeld. Vom Tor zur Bank steht ein Fänger auf der Linie. Vom Tor zum Baum ist niemand. Welcher direkte Wurf ist frei? |
| 4.11 | Zusammenleben und Umwelt | Das Bilderkino im Schulhaus | Ihr habt 40 Franken. Das Spiel kostet 26. Ein Kind braucht fühlbare Zeichen für 12 Franken. Ein Wimpel kostet 6. Wie können alle mitspielen? |

### 5. Klasse

| Blatt | Fach | Jahresauftrag | Neue Frage |
|---|---|---|---|
| 5.01 | Mathematik | Bunte Mosaike | Im roten Beutel sind 12 Murmeln, im blauen 20. In beiden ist ein Viertel gelb. Wo sind mehr gelbe Murmeln? |
| 5.02 | Deutsch | Lesenacht unter der Lupe | Im Blatt steht, der schönste Umzug habe 32 Wagen gehabt. Der Verein nennt 25 Vereine beim Umzug. Was kannst du daraus schliessen? |
| 5.03 | Englisch | Find the penguins | «The bridge to the tower is closed. You can still reach the tower through the rose garden.» Wie führst du einen Gast zum Turm? |
| 5.04 | Französisch | La répétition du chœur | Du hörst «Mardi, onze enfants arrivent à seize heures.» Was trägst du für den Besuch ein? |
| 5.05 | Natur, Mensch, Gesellschaft | Der Bahnhof auf zwei Plänen | Auf zwei gleich verkleinerten Plänen bleibt die Post am gleichen Ort. Daneben ist 2004 eine Wiese und 2024 ein Spielplatz. Was belegen die Pläne? |
| 5.06 | Medien und Informatik | Letzte freie Plätze | Eine Anzeige soll ab 8 Uhr leuchten. Eine Regel prüft später als 8 Uhr, die andere ab 8 Uhr. Welche Testzeit trennt die beiden Regeln? |
| 5.07 | Musik | Die Pausenplatzband | Im Hörspiel folgen Glocke, Trommel, Flöte, Glocke, Trommel, Glocke. Gleiche Klänge erhalten dasselbe Zeichen. Welcher Plan passt? |
| 5.08 | Bildnerisches Gestalten | Nachts im Aquarium | Auf dem Nachtbild soll eine helle Laterne zuerst auffallen. Ihre Grösse und ihr Platz bleiben gleich. Welche Idee hilft eher? |
| 5.09 | Textiles und Technisches Gestalten | Zwei Fahnen mit Sternschnuppen | Eine Karte ist 17 cm breit und 8 cm hoch. Zwei Bilder mit je einem Baum sind je 8 cm breit und 7 cm hoch. Wie passen sie ohne Drehen darauf? |
| 5.10 | Bewegung und Sport | Ein Schritt aus der Deckung | Der Pass geht durch die ganze Reihe 3. Du stehst in der Mitte dieser Reihe und deckst nur dein Feld. Welcher Schritt gibt den Pass frei? |
| 5.11 | Zusammenleben und Umwelt | Die Klassenhefte | Für sechs Becher sind 40 Franken da. A kostet je 7 Franken und braucht im Modell 2 Liter Wasser, B je 6 Franken und 4 Liter. Was passt? |
| 5.12 | Mathematik | Rahmen aus Schnur | Ein Beet ist 7 m lang und 3 m breit. Ein zweites ist 6 m lang und 4 m breit. Was gilt für den Zaun rundherum und die Fläche? |

### 6. Klasse

| Blatt | Fach | Jahresauftrag | Neue Frage |
|---|---|---|---|
| 6.01 | Mathematik | Wie lange dauert die Runde? | Fünf Busse warten 1, 2, 3, 4 und 5 Minuten. Der letzte wartet neu 20 Minuten. Was ändert sich am Durchschnitt und an der mittleren Zeit? |
| 6.02 | Deutsch | Eine Sendung für die Pause | Töpfe sollen das Fensterbrett begrünen. Ein Kind befürchtet, dass sich das Fenster dann nicht mehr öffnen lässt. Wie prüft ihr den Einwand? |
| 6.03 | Englisch | The film starts earlier | «The train leaves at nine forty, not nine fourteen, from platform eight.» Ihr seid um 9.25 Uhr am Bahnhof. Welche Meldung passt zum Fahrplan? |
| 6.04 | Französisch | Un match au parc | «Mercredi à treize heures, devant la gare ou au musée ?» Du bist ab 14 Uhr frei. Welche Antwort schlägt ein passendes Treffen vor? |
| 6.05 | Natur, Mensch, Gesellschaft | Die kalten Märzmorgen | Im Juni sind es an drei Mittagen 18, 21 und 24 Grad. Der langjährige Wert zur selben Zeit liegt bei 19 Grad. Was lässt sich sagen? |
| 6.06 | Medien und Informatik | Was sagt das Ferienheft? | Vor der Kletterhalle wünschen sich 18 von 20 Befragten eine zweite Wand. Welche Meldung passt zu den Daten? |
| 6.07 | Musik | Ein Motiv auf zwei Wegen | Du singst dieselbe Tonfolge zum gleichen Trommelschlag, erst auf ma, dann auf mi. Pro Schlag kommt ein Ton. Was hörst du anders? |
| 6.08 | Bildnerisches Gestalten | Das Schild am Schulgarten | Ein kleines Abzeichen zeigt einen Fuchs und den Namen des Klubs. Die dünnen Buchstaben im Fell sind kaum zu lesen. Was hilft beim Verkleinern? |
| 6.09 | Textiles und Technisches Gestalten | Der Deckel der Spielschachtel | Ein Griff soll 40 Züge halten. Eine Naht mit 15 cm Faden hält 35, eine mit 22 cm hält 45, eine mit 30 cm hält 60. Was spart Faden und reicht? |
| 6.10 | Bewegung und Sport | Vier Pässe vor dem Ziel | Rot, Blau, Gelb und Grün stehen im Kreis. Nur der Pass zwischen Blau und Grün ist gesperrt. Welcher Plan ab Rot erreicht alle mit drei Pässen? |
| 6.11 | Zusammenleben und Umwelt | Zwei Seiten für die Schulzeitung | Ihr plant 12 Minuten Pausenmusik. 17 Kinder wünschen sich Tanzlieder. 5 Kinder wünschen sich ruhige Stücke. Wie plant und prüft ihr beides? |
