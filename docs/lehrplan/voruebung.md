# Die Vorübung zum Lernziel

In der Lernreise unter **Meine Übungswege** ein Ziel wählen. Beim genannten Vorwissen öffnet **Das zuerst üben** ein Beispiel mit einer eigenen Frage. Die Vorübung ist freiwillig. Alle vier Teile des Ziels bleiben direkt zugänglich. Auch die 390 aktiven Lernseiten haben unter **Verstehen** einen Einstieg in die Vorübung ihres Abschnitts.

## Ein Beispiel aus der ersten Klasse

Beim Verdoppeln kommt es darauf an, zwei gleich grosse Gruppen zu erkennen. Die Vorübung zeigt zwei Teller mit je einer Nuss. Das Kind wählt dann, welche beiden Körbe gleich viele Äpfel enthalten.

- **Vier und vier** passt. Jeder Apfel findet einen Partner.
- Bei **vier und drei** bleibt ein Apfel übrig. Die App zeigt, wie man die Finger beider Hände paarweise zusammenführt. Diese Erklärung lässt sich auch von sich aus öffnen.
- Die erste Wahl darf das Kind noch ändern. Erst **Vorübung prüfen** zeigt den Vergleich. **Zurück zur Aufgabe** führt wieder zur ursprünglichen Frage. Die Wahl wird in kein Antwortfeld übernommen.

In der eigentlichen Aufgabe geht es um die Fenster von zwei Häusern. Auch wenn die Wahl bei den Äpfeln abwich, wird eine passende Fensterzahl als passend ausgewiesen. Der nächste Vorschlag führt in diesem Fall zum einfachen Einstieg. Die Elternansicht enthält die Idee zum Nachmachen. Die App legt keine dauerhafte Einstufung fest.

## Was der Einstieg verändert

| Ort | Auswirkung |
|---|---|
| Zielübersicht, Lernseite, Rückmeldung nach einer Zielantwort, aufgelöste Kurzaufgabe und abweichende Modulwahl | Freies Ausprobieren in einem eigenen Blatt. Die Wahl endet beim Schliessen. Frühere Antworten und Hilfen bleiben unverändert. |
| **Leichtere Vorübung als Hilfe** im laufenden Zielversuch | Das Öffnen zählt als Hilfe dieses Versuchs. Eine angetippte Wahl bleibt auch beim Pausieren sichtbar. Die Vorübung gibt weder eine zusätzliche Zielantwort noch einen Punkt. |
| Zweiter Versuch desselben Teils | Neuer Anfang ohne vorgegebene Wahl. Die beiden Positionen wechseln. Eine bereits bekannte Frage belegt keine Übertragung auf eine neue Situation. |
| Wiederholung | Die im Versuch geöffnete Vorübung verhindert eine Verlängerung des Abstands, auch bei zwei passenden Antworten. Wie bisher erhält der Einstieg selbst keinen Termin. |
| Reisebuch | Beim abgegebenen Hauptversuch stehen Hilfen und ausdrücklich bestätigte Vorwahl getrennt vom Ergebnis. Unbestätigte Wahltexte erscheinen dort nicht. [Lokale Daten](../datenschutz/lernreise.md) |

Die Vorübung bezieht sich auf das [Vorwissen des jeweiligen Abschnitts](uebungswege.md). Die 147 Übungen verteilen sich auf [Mathematik und Sprachen](../../produkt/Packages/Sources/TaskEngine/GrundkursSprache.swift), [Welt, Zusammenleben, Informatik und Musik](../../produkt/Packages/Sources/TaskEngine/GrundkursWelt.swift) sowie [Musik, Gestalten, Technik und Bewegung](../../produkt/Packages/Sources/TaskEngine/GrundkursPraxis.swift). Die Inhalte für Bewegung nutzen unter anderem Figuren und Pläne. Eine Wahl im Modell belegt keine körperliche Ausführung.

## Prüfungen

- Die [Katalogprüfung](../../produkt/Packages/Tests/TaskEngineTests/GrundkursTests.swift) vergleicht die Abschnittszuordnung der 378 aktiven Seiten je Kanton, aller 441 Modulfragen und der 147 Kurzaufgaben. 588 Kombinationen prüfen beide Anordnungen und beide Antworten. Veränderte und unvollständige Daten werden abgefangen.
- Die [Ablaufprüfung](../../produkt/Packages/Tests/TaskEngineTests/GrundversuchTests.swift) kontrolliert Hilfe, Rückkehr und einzelne Zielabgabe bei 1’140 Übungsteilen aus 142 Luzerner und 143 Berner Zielen. Weitere Fälle betreffen Dateispeicherung, Profilwechsel, Löschen, Elternrückblick und Wiederholungsabstand.
- Drei getrennte KI-Sitzungen erhielten jeweils nur die nummerierten Fragen und zwei neu angeordnete Antworttexte. Im ersten Durchgang stimmten 145 von 147 Wahlen mit dem Schlüssel überein. Zwei Aufgaben waren unklar. Jetzt zählt ein lautloser Schlag ausdrücklich mit und im Bewegungsplan beansprucht jeder Schlag ein Feld. Nach der Überarbeitung stimmten zweimal alle 147 Entscheidungen überein. Die [offene Gegenprobe](../../steuerung/werkzeuge/lernreise/grundvergleich.py) vergleicht die [drei Fassungen und die zuletzt vorgelegten Texte](../../steuerung/werkzeuge/lernreise/grundantworten-v1.json) mit dem Katalog. Jeder der 147 einzeln vertauschten Schlüssel fällt dabei auf.
- Fünf [native Testdefinitionen](../../produkt/App/ChnobelUITests/LernmaterialUITests.swift) betreffen beide Antworten am Beispiel des Verdoppelns, Neustart, freie Vorübung, Kurzaufgabe, Lernseite und Modul. Die Durchführung am Gerät, die unabhängige Sprach- und Fachprüfung, die Lesbarkeit für Erstlesende und der tatsächliche Lernerfolg bleiben offen.
