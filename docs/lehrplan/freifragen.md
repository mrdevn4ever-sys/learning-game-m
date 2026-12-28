# Eigene Antworten im Prüfheft und zu Hause

Stand 28. Dezember 2026 · Entwicklungsnachweis

## Was ein Kind tun kann

In der Lernreise unter **Lernchecks und Jahresbilanz** ein Fach öffnen und **Selbst antworten · ohne Auswahl** wählen. Jede Überschrift führt zu einer kurzen Aufgabe. Sie steht für sich und enthält keine Liste möglicher Antworten. Die bestehende [Modulrunde](pruefheft.md) wertet die Antworten separat aus.

Ein Beispiel aus der ersten Klasse fragt nach den fehlenden Billetten für sechs Kinder. Wer die fünf vorhandenen Billette als Antwort einträgt, erhält eine konkrete Rückfrage zu den Kindern ohne Billett. Das Kind kann die Zuordnung zeichnen, zuerst einen Tipp und dann einen zweiten Fall mit Tellern und Löffeln öffnen. Die App hält fest, welche Hilfen vor der ersten Abgabe und welche vor der Korrektur offen waren. Nach dem Vergleich kommt ein Kind dazu. Der zweite Auftrag verlangt eine neue Zuordnung. Erst ein weiterer Knopfdruck öffnet einen möglichen Weg.

Die [Hausaufgabenhilfe](hausaufgaben.md) bietet dieselben Fragen unter **Direkt üben** an. Auch ein ausgewähltes Thema führt zur passenden Abschnittsaufgabe. Diese Übung ist flüchtig. Das Hausblatt wird weder ausgewertet noch automatisch geändert. Ein Kind kann eine Frage hier schon gesehen haben. Aus einem ersten Eintrag im Prüfheft lässt sich daher keine erstmalige Begegnung ableiten.

## Umfang und Grenzen

Die [147 eigenen Aufgaben](../../produkt/inhalte/lernreise/freifragen-v1.json) sind an dieselben 147 Abschnitte wie die Modulaufgaben gebunden. Die Tests durchlaufen 120 Fachwege für die Klassen 1 bis 6, jeweils 378 Lernseiten in Luzern und im deutschsprachigen Bern. 142 Abschnitte erscheinen in Luzern und 143 in Bern. Viele Aufgaben kommen in beiden Kantonen vor. Die Fremdsprachen folgen der jeweiligen Startklasse. Es gibt 74 Zahlenaufgaben, 69 Wortaufgaben und vier Aufgaben zur genauen Schreibweise.

| Eingabe | Was der Vergleich leisten kann |
|---|---|
| Anzahl | Eine bis vier Ziffern von 0 bis 9. Eine führende Null ändert die Menge nicht. Einheiten, Kommazahlen und Vorzeichen bleiben ohne Wertung. |
| Wort oder kurze Wortgruppe | Gross- und Kleinschreibung, äussere und mehrfache Zwischenräume, das typografische Apostroph und ein abschliessender Punkt, ein Rufzeichen oder Fragezeichen spielen keine Rolle. |
| Genaue Form | Auch Satzzeichen, Grossschreibung und Stellen zählen. Beim Lampencode gehören die Nullen zum Muster. Äussere Leerräume werden entfernt. |
| Unbekannte Form | Das Kind kann umformulieren oder selbst vergleichen. Es entsteht kein automatischer Fehler. Der lokale Hinweis zu privaten Eingaben bleibt vor jeder Prüfung aktiv. |

Die erste erkannte Abweichung gibt einen Hinweis und lässt eine Korrektur zu. Weitere unbekannte Formen verbrauchen diese Gelegenheit nicht. Ein passender Eintrag oder die zweite erkannte Abgabe beendet den Vergleich. Wer direkt selbst vergleicht, sieht die Erklärung ohne Bewertung des Textfelds. Die Lernseite ist dann direkt erreichbar. Für die zweite praktische oder mündliche Aufgabe gibt es eine freiwillige eigene Angabe. Eine Zeichnung, das gesprochene Wort und der Weg werden nicht bewertet.

Die Vorlesetaste fordert nur die deutsche Aufgabenstellung mit Eingabeformat an. In den beiden Fremdsprachen erscheint diese Taste hier nicht. Die [gesonderten Sprechfassungen der Spielkarten](kartenstimme.md) bleiben erhalten. Ein Vorlesewunsch belegt keine Wiedergabe.

Wer die erste Eingabe ohne geöffnete Hilfen oder Vorlesewunsch passend abgegeben hat, bekommt nach 24 Stunden laut Geräteuhr einen erneuten Versuch mit derselben Frage empfohlen. Nach Selbstvergleich, Korrektur, Hilfe oder eigener Unsicherheit steht die Erklärung im Vordergrund. Bei unklarer Zeit gibt es keine Aussage zum Abstand. Die Frage bleibt bewusst dieselbe. Die [drei anderen Modulvarianten](pruefheft.md) und ihre Wiederholungsabstände bleiben separat.

## Technische Gegenproben

- Der [Katalogabgleich](../../produkt/werkzeuge/lernreise/freifragen.py) prüft die Verknüpfung, Antwortformen, Varianten, 147 verschiedene Rückfragen und den generierten Swift-Inhalt. Die [zweite Antwort](../../steuerung/werkzeuge/lernreise/freiantworten-v1.json) entstand aus Frage und Eingabeformat ohne Lösungsschlüssel. Geänderte Aufgaben wurden erneut auf diese Weise bearbeitet. Der Abgleich hat unter anderem einen Fehler im gedrehten Orientierungsplan aufgedeckt. Bei einem Nordpfeil nach links weist Westen nach unten.
- Die [Negativproben](../../produkt/werkzeuge/lernreise/test_freifragen.py) verändern Daten gezielt. [Swift](../../produkt/Packages/Tests/TaskEngineTests/FreifrageTests.swift) prüft die 345 akzeptierten und 295 gezielt abweichenden Formen. Eine Antwort ausserhalb der hinterlegten Wörter kann sachlich stimmen. Das Verfahren erkennt keine allgemeine Bedeutung freier Sätze.
- Die [Ablaufproben](../../produkt/Packages/Tests/TaskEngineTests/FreiheftTests.swift) durchlaufen Fehler, Hilfen, zweite Abgabe und Vergleich für jede angebotene Frage in beiden Kantonen. Die [Speicherproben](../../produkt/Packages/Tests/TaskEngineTests/FreiversuchTests.swift) laden das Heft nach jedem Schritt erneut. Sie prüfen insbesondere eine spätere Änderung der Gerätezeit, parallele Fenster, Löschung und störende Eingaben während anderer Spielzüge.
- Die beiden [Bildschirmproben](../../produkt/App/ChnobelUITests/LernmaterialUITests.swift) betreffen die Korrektur nach Neustart und die flüchtige Hausübung. Ihre Definition ist kein Ausführungsbeleg.

Die Gegenproben sind technische Prüfungen innerhalb der Entwicklung. Unabhängige fachliche Prüfung, Zugänglichkeit auf dem Gerät, Wirksamkeit und der vollständige Lehrplanabgleich sind damit nicht belegt.

## Den ersten Versuch genauer anschauen

Nach einer abweichenden Antwort sind [zwei kurze Rückfragen](rueckfragen.md) möglich. Die erste betrifft den Auftrag, die zweite einen kleinen Schritt. Der automatisch angezeigte Prüfschritt lässt den Tipp auch bei einer unerwarteten Zahl geschlossen. Das Lesefenster bietet eine weitere Darstellung des Auftrags.
