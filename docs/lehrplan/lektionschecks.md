# Was möchtest du noch einmal üben?

## Was bei zwei verschiedenen Rückmeldungen zählt · 3a5cb7c

Bei einem Einstieg über den Lernkompass oder eine Modulfrage zählt die Reihenfolge der Bestätigungen im gleichen Profil und auf derselben Lernseite. Eine ältere Angabe bleibt im Heft sichtbar. Hat das Kind seither dieselbe unpassende Antwort zweimal gewählt, führt der Einstieg über die Karte zu «Verstehen». Bei einer einzelnen abweichenden Wahl führt er zu «Mitmachen». Eine alte Angabe öffnet dabei auch an der Zusatzfrage keinen Tipp mehr.

Eine danach bestätigte eigene Einschätzung bestimmt wieder den Einstieg. Die Prüfung vergleicht die bis zur Abgabe gespeicherte Anzahl von Lektionschecks mit der laufenden Nummer des Eintrags. Wird eine Frage vor der Angabe angezeigt und erst nach der Pause beantwortet, gilt die bestätigte Antwort als neuer. Gleiche Sekunden und eine zurückgestellte Uhr ändern diese Reihenfolge nicht. Die Zeit für eine Wiederholung ist davon getrennt.

Der direkte Aufruf eines eigenen Eintrags bleibt möglich. Der [Paketlauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52588262178/job/162722717392) prüft die Reihenfolge, das erneute Einlesen, eine inzwischen ersetzte Wahl sowie den Fall einer Modulfrage mit anderer Hilfeseite. Der Ablauf auf dem iPad ist [separat zu prüfen](geraetecheck.md).

[Geprüfter Paketstand 323deec](https://github.com/mrdevn4ever-sys/learning-game-m/commit/323deecb0348aaf1f95732f82c43cc8fc09c13cd) · [Swift-Prüfungen](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52250940156/job/161581821423) · [Xcode-Diagnose](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52251671266)

## Ein Beispiel aus der ersten Klasse

1. In **Lernen mit Beispielen** die Deutschlektion mit dem Reim auf Maus öffnen. In **Mitmachen** zuerst selbst versuchen, dann einen Tipp aufdecken.
2. Unter **Selbst probieren** die neue Aufgabe lösen und mit dem Beispiel vergleichen. Der Vergleich allein erzeugt keinen Eintrag.
3. Wer beim nächsten Mal wieder mit einem Schritt üben möchte, wählt **Ich brauche noch einen Schritt**. Erst **Angabe ins Heft eintragen** bestätigt die Wahl. Ohne Bestätigung bleibt die Wahl auf der geöffneten Seite.
4. Nach der Bestätigung führt **Meine Lektionschecks** in derselben Klasse und im selben Kanton zurück zu **Mitmachen**. Der Tipp ist zunächst verdeckt. Der freie Entwurf wird nicht wiederhergestellt.

| Eigene Angabe | Neuer Einstieg | Vorschlag für eine Pause |
|---|---|---|
| Ich kann meinen Weg erklären. | Selbst probieren | 3 Tage |
| Ich brauche noch einen Schritt. | Mitmachen | 1 Tag |
| Ich bin unsicher. | Verstehen | 1 Tag |
| Ich habe nur verglichen. | Selbst probieren | 1 Tag |

Der [Lektionscheck](../../produkt/Packages/Sources/TaskEngine/Lektionsheft.swift) ist freiwillig. Das Kind kann einen Vergleich öffnen, ohne die eigene Arbeit in der App einzugeben. Chnobel kennt weder den Inhalt der Arbeit noch alle verwendeten Hilfen. Die Angabe zählt weder als richtige Antwort noch als Kompetenznachweis. Sie verändert keine Modulwahl und keine Spielwertung.

## Wiederfinden und Vertraulichkeit

Die Übersicht zeigt die letzte bestätigte Angabe je aktiver Lektion des aktuellen Bildprofils, Kantons und Schuljahrs. Zuerst stehen fällige Aufgaben nach Termin, dann zeitlich unklare und anschliessend spätere. Nach fünf Seiten lassen sich weitere einblenden. Unter [Lernchecks und Jahresbilanz](pruefheft.md) steht die Angabe auch beim ursprünglichen Abschnitt. Wer in einer anderen Klasse blättert oder bei einer offenen Spielrunde nachschlägt, kann dort keine Angabe für die eigene Klasse erzeugen.

Die Gerätezeit bei der Bestätigung bestimmt den Vorschlag. Ein Tag entspricht 86’400 Sekunden. Eine vor dem Termin bestätigte Angabe kann die bestehende Frist verkürzen oder beibehalten. Zeiten ausserhalb des darstellbaren Bereichs sowie eine fehlende oder zurückgestellte Uhr führen zu einem offenen Zeitpunkt. Es gibt keine Benachrichtigung und keine Pflicht zur Wiederholung.

Bei der Bestätigung prüft die App den aktuellen Stand des Hefts, den Kanton, die Klasse und die Lektion. Die [Datenübersicht](../datenschutz/lernreise.md) beschreibt den Eintrag. Das geschützte Reisebuch zeigt bis zu 20 Einträge, der Export alle. Angegeben wird die höchste bei diesem Besuch in **Mitmachen** aufgedeckte Hilfe. Andere Hilfen bleiben unbekannt.

## Nachweise und Grenzen

- Die [13 Tests zum Lektionsheft](../../produkt/Packages/Tests/TaskEngineTests/LektionsheftTests.swift) prüfen unter anderem 390 unterschiedliche Lektionen mit je 378 aktiven Lektionen in beiden Kantonen. Die 756 Zuordnungen umfassen alle sechs Klassen, den unterschiedlichen Sprachbeginn, ältere Heftstände, die getrennte Ablage in zwei Profilen, Export und Löschung.
- Der [Test der App-Oberfläche](../../produkt/App/ChnobelUITests/LernmaterialUITests.swift) heisst **testLektionscheckMitEigenerAngabeUndVerdecktemTippNachNeustart**. Die Registrierung allein bestätigt keine Bedienung am iPad. Weitere [Geräteprüfungen](geraetecheck.md) betreffen die Sprache, die Sichtbarkeit des Hinweises, Fehler beim Speichern und das Verhalten beim Wechsel der App.
- Der [Katalogabgleich](heftvergleich-323deec.json) prüft die hinterlegten Zuordnungen. Ob diese Übungen für jede einzelne Kompetenz genügen, bleibt Gegenstand der unabhängigen pädagogischen Prüfung.

## Tagesziel und Modultest

Für Aufgaben mit gespeichertem Beginn ist die erste Anzeige massgeblich. Beim Lektionscheck zählt die freiwillige Bestätigung. Angenommen, der Termin ist um 09.00 Uhr und das Kind bestätigt die Wahl 20 Sekunden danach. Wer die zweite Frage eine Sekunde vor 09.00 Uhr öffnet, behält den bisherigen Termin. Wer sie um 09.00 Uhr oder eine Sekunde danach öffnet, kann bei einer neuen Frage und passender Wahl nach der ganzen Pause den längeren Abstand erhalten. Nach freiwilligem Üben zählt auch der tatsächliche Abstand zur letzten bestätigten Wahl.

Für [147 verschiedene Ziele](fristen-323deec.json) in elf Fachbereichen gibt es 142 Zuordnungen in Luzern und 143 im deutschsprachigen Bern. Der [Vergleich](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52251295052/job/161582940883) prüft für jede Zuordnung drei Öffnungszeiten im Tagesheft und drei im Modultest sowie eine dritte Modulfrage eine Sekunde nach einem freiwilligen Versuch. Die Sollwerte stammen aus einem [festen Zeitstrahl](../../steuerung/werkzeuge/lernreise/fristen/Probe.swift). Das Paket liefert die richtigen Antworten, um die Zeitregeln isoliert zu prüfen.

Im [Ausgangsstand](https://github.com/mrdevn4ever-sys/learning-game-m/commit/ca10299af3fb08d078a3a271890c3bb161841e20) wichen 1’425 von 1’995 Fällen ab. Im geprüften Stand entsprachen alle Ergebnisse den Vorgaben. Die letzte Zahl der Klassenzeilen zählt Abweichungen fortlaufend. Die [erste Diagnose](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52251223924) scheiterte vor dem Start des Vergleichs an der Einrückung des erzeugten Prüfauftrags. Der neue Auftrag wurde auf gültige YAML- und Shell-Syntax geprüft. Der [lokale Aufruf](../../steuerung/werkzeuge/lernreise/fristen.sh) benötigt die Git-Historie und Swift 6. Er verwendet ausschliesslich synthetische Daten.

## Eintrag ändern und wieder einsteigen

Über «Neue Angabe vorbereiten» lässt sich die Auswahl erneut öffnen. Die vorherige Angabe bleibt erhalten. Erst eine weitere Bestätigung schreibt eine neue Zeile. Die Hilfen in «Mitmachen» zählen bis zum jeweiligen Eintrag. Öffnet das Kind danach einen zusätzlichen Schritt, verändert sich der frühere Eintrag nicht. Die Entwürfe bleiben bis zum Schliessen der Seite erhalten.

Die Taste im [Prüfheft](pruefheft.md) nennt den Teil der Lektion, in dem es gemäss der letzten Angabe weitergeht. Nach Ablauf der Frist fordert die Seite das Kind zum Erklären auf, ohne eine weitere Pause zu verlangen. [Paketprüfung](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52353852019/job/161928119529) und [Geräteprobe](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52355104929) haben getrennte Ergebnisse.

## Vom eigenen Versuch zur passenden Seite · 0f41d51

Bei «Haus» und «Hand» hört ein Kind denselben Anfang und vermutet einen Reim. Unter **Mitmachen** kann es die Aussage wählen, sich einen Hinweis anhören und seine Wahl vor der Prüfung ändern. Die Rückmeldung lenkt die Aufmerksamkeit auf den Klang am Ende. Danach fragt die App, ob «Maus» oder «Hut» besser zu «Haus» passt. Erst auf Wunsch lässt sich die eigene Erklärung mit einer Beispielantwort vergleichen.

| Beobachtung | Angebot |
|---|---|
| Eine unpassende Wahl auf der Karte | «Mitmachen» mit einem eigenen Versuch und einzelnen Hilfen |
| Zwei unpassende Antworten in Folge | «Verstehen» mit einem Beispiel. Wiederholte gleiche Antworten werden anhand von Frage und Wortlaut erkannt, auch wenn die Tasten die Plätze tauschen. |
| Passende Wahl mit einem Tipp | «Selbst probieren» mit verdeckter Lösung |
| Eigener Eintrag nach dem Vergleich | Beim direkten Aufruf zählt die letzte Einschätzung dieser Lektion. Über die Karte zählt die jüngere Bestätigung. Ein älterer Vorschlag wird beim Öffnen erneut geprüft. |
| Wahl in der Modulfrage | Für jede konkrete Seite zählt die jüngste bestätigte Antwort. Nach einem Tipp oder einem Fehler verweist der Kompass auf die Hilfe dieser Variante. |
| Veränderte Uhr oder unbekannte Öffnungszeit | Aus einer unsicheren Zeit entsteht kein neuer Übungstermin. |

Die [Prüfung der Lektionswege](https://github.com/mrdevn4ever-sys/learning-game-m/blob/0f41d51d5539aea32d052b922f6aeb4e2f1fbe4b/produkt/Packages/Tests/TaskEngineTests/LektionsheftTests.swift) verbindet 390 verschiedene aktive Lektionen mit 147 Abschnitten. Über Luzern und den deutschsprachigen Teil von Bern zusammen ergeben sich 756 Zuordnungen. Der Einstieg öffnet die konkrete Seite. Die Taste für den Abschnitt bietet den ganzen Weg an. Beim blossen Nachschlagen während einer Runde bleibt der Eintrag in die eigene Einschätzung gesperrt.

Die [Prüfung des Kompasses](https://github.com/mrdevn4ever-sys/learning-game-m/blob/0f41d51d5539aea32d052b922f6aeb4e2f1fbe4b/produkt/Packages/Tests/TaskEngineTests/LernkompassTests.swift) verfolgt 318 Spielkarten und 441 Modulfragen. Letztere verweisen auf 262 verschiedene Hilfeseiten. In 174 Fällen weicht das Thema der Hilfe von der ersten Seite des Abschnitts ab. Gemeinsam erreichen Karten und Module 363 verschiedene Lektionen. Von den übrigen 27 haben 17 eine Schreibprobe und zehn eine eigene Aussageprobe.

### Wo die 50 Aussageproben liegen

Jede Zeile zählt die Aufgaben pro Klasse und die beiden möglichen Lösungen. Eine Null bedeutet, dass es in dieser Klasse für dieses Fach keine neue Aussageprobe gibt. Weitere Übungsarten bleiben verfügbar.

| Fach | 1 | 2 | 3 | 4 | 5 | 6 | Stimmt | Stimmt nicht |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| Natur, Mensch, Gesellschaft | 0 | 0 | 1 | 1 | 0 | 0 | 1 | 1 |
| Medien und Informatik | 1 | 0 | 1 | 1 | 0 | 0 | 2 | 1 |
| Musik | 1 | 0 | 0 | 0 | 1 | 2 | 1 | 3 |
| Bildnerisches Gestalten | 0 | 2 | 0 | 0 | 0 | 2 | 2 | 2 |
| Textiles und Technisches Gestalten | 0 | 0 | 2 | 0 | 2 | 1 | 2 | 3 |
| Bewegung und Sport | 2 | 1 | 2 | 1 | 1 | 2 | 5 | 4 |
| Deutsch | 1 | 0 | 1 | 0 | 0 | 0 | 1 | 1 |
| Englisch | 0 | 0 | 0 | 1 | 1 | 0 | 1 | 1 |
| Französisch | 0 | 0 | 0 | 1 | 0 | 1 | 1 | 1 |
| Nachhaltige Entwicklung | 2 | 4 | 0 | 3 | 1 | 1 | 5 | 6 |
| Mathematik | 2 | 1 | 1 | 0 | 2 | 0 | 4 | 2 |

Im [Katalog](https://github.com/mrdevn4ever-sys/learning-game-m/blob/0f41d51d5539aea32d052b922f6aeb4e2f1fbe4b/produkt/Packages/Sources/TaskEngine/Lektionsheft.swift) stehen je Aussage eine Kurzfrage, ein Hinweis, eine Begründung, ein neuer Auftrag und eine mögliche Antwort. 25 Aufgaben betreffen die überarbeiteten Karten. Zehn beziehen sich auf die Zusatzlektionen ohne Karten-, Modul- oder Schreibprobe. Eine Auswahl vor dem Prüfen bleibt änderbar. Weder die Auswahl noch das Aufdecken der Beispielantwort speichert eine Bewertung. Eine fachliche Prüfung aller Aussagen und der Beispiele durch eine unabhängige Stelle steht aus.

### Die Folgeantwort besprechen

Das [Prüfblatt für 50 Folgeaufträge](aussageproben.tsv) enthält pro Auftrag drei Beispiele. Beim nächsten Zehner ist «Bis 60 fehlen vier Perlen» mit dem Zählweg ein passender Beleg. Wenn ein Kind die sechs Einer für die fehlenden Perlen hält, hilft das Weiterzählen von 56 aus. «Der nächste Zehner ist 60» allein lässt offen, ob das Kind die Entfernung bestimmen kann. Die Rückfrage lautet dann «Wie viele Schritte brauchst du von 56 bis 60?».

Dieselben drei Ideen stehen in der App zur Einordnung bereit. Das Prüfblatt erlaubt den Vergleich mit dem angezeigten Text. Eine andere korrekte Lösung ist möglich. Die App vergleicht freie Antworten weder mit dieser Tabelle noch mit Schlüsselwörtern. Die Spalten zu Luzern und Bern bezeichnen ausschliesslich die [25 zugehörigen Stammkarten](ersatz-v2.json). Eine Zusatzfrage kann einen einzelnen Schritt in einer anderen Situation aufgreifen. Sie weist für sich allein keine Kompetenzstufe nach.

Die [Suchfragen](fragehilfe.md) ergeben mit den Aussagen und der Form mit «Stimmt das?» zusammen 150 unterschiedliche Eingaben. Die längste umfasst 159 Zeichen. Der [Test im Paket](https://github.com/mrdevn4ever-sys/learning-game-m/blob/0f41d51d5539aea32d052b922f6aeb4e2f1fbe4b/produkt/Packages/Tests/TaskEngineTests/LektionsheftTests.swift) prüft die Zuordnung und die Profilgrenzen. Die Prüfung der offenen Beispiele durch eine unabhängige Stelle steht aus.

## Zwei eigene Wege und drei fremde Ideen

**Beispiel aus der ersten Klasse** · Im Kreis zählt nur ein Ball, der ganz darin liegt. Ein Ball liegt halb im Kreis, ein zweiter ganz darin. Die Frage lautet, wie viele Punkte beide zusammen geben.

| Vorgelesene Idee | Einordnung | Warum |
|---|---|---|
| Einen Punkt. Nur der zweite Ball liegt ganz im Kreis. | Das passt | Nur dieser Ball erfüllt die ganze Regel. |
| Zwei Punkte. Jeder Ball berührt den Kreis. | Das passt nicht | Den Kreis zu berühren reicht für einen Punkt nicht aus. |
| Ich schaue, wo die Bälle liegen. | Da fehlt noch etwas | Die Idee verrät noch keine Anzahl. Welcher Ball liegt ganz im Kreis? Wie viele Punkte gibt es dafür? |

Wer seine Meinung ändert, kann die Einordnung bis zur Prüfung wechseln. Eine offene Antwort erhält eine Rückfrage. Nach der dritten Karte bleibt Zeit, die eigene Idee zu überarbeiten. Die beiden Entwürfe sind getrennt. Der erste kann offen bleiben, während der zweite entsteht. «Mit einem Beispiel vergleichen» bleibt auch ohne Eingabe erreichbar.

Die [Paketprüfungen](https://github.com/mrdevn4ever-sys/learning-game-m/blob/0f41d51d5539aea32d052b922f6aeb4e2f1fbe4b/produkt/Packages/Tests/TaskEngineTests/LektionsheftTests.swift) durchlaufen je Folgeauftrag alle sechs Reihenfolgen, alle drei Positionen und alle drei möglichen Einordnungen. Das ergibt 2’700 Kombinationen. Eine frühere Karte kann weder die Wahl auf der nächsten überschreiben noch eine weitere Karte überspringen. Diese Prüfung gilt für die vorgegebenen Ideen. Sie lässt keine Aussage über fachliche Richtigkeit, Herkunft oder Selbstständigkeit eines frei geschriebenen oder gezeichneten Wegs zu.

### Was beim Schliessen passiert

Die Entwürfe liegen nur im Arbeitsspeicher der Ansicht. Sie sind vom Schreibheft, der Speicherung im Lernheft, dem Elternbericht und der Sprachausgabe der Beispieltexte getrennt. Bei einem Neustart mit Inhalt fragt die App vor dem Löschen nach. Zuklappen der ganzen Aussageprobe, Verlassen der Ansicht und Inaktivität verwerfen die Entwürfe. Die App begrenzt die Eingabe auf 600 Zeichen und 2’400 UTF-8-Bytes. Wird die Änderung zurückgewiesen, bleibt der bisherige Text stehen. Datenschutz, Tastaturen und der tatsächliche Lebenszyklus der Ansicht sind [am Gerät zu prüfen](geraetecheck.md).
