# Von der Antwort zur nächsten Übung

[Produkt 00ff49d](https://github.com/mrdevn4ever-sys/learning-game-m/commit/00ff49d798c1f87f774d6351470902e1851c891d) · [Pakettests](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52423336787/job/162164568580) · [Verweise auf beide Register](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52424139770/job/162167272665) · [Apple-Diagnose](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52424438262)

## Beispiel für die Rückkehr

Bei «Am Teich» kann ein Kind die Kontrollfrage passend beantworten und beim zweiten Auftrag «Ich bin noch unsicher» wählen. Im Vorschlag «Beide Seiten gleich» setzt es Werte in eine Gleichung ein. Bei der Rückkehr stehen noch die bestätigte Antwort, die Einschätzung und die Frist von «Am Teich» da. Das Aufrufen allein speichert keine zusätzliche Wahl.

Der Weg ist bei [22 Stationen](anschluss.md) in beiden Profilen vorgesehen. Er berücksichtigt nur bestätigte Handlungen im letzten erreichbaren Stationsversuch. Die Klasse und der Kanton müssen passen. Hat das Kind bereits mit dem Thema begonnen, führt der Knopf zum aktuellen Stand. Nach Ablauf der Pause bleibt die frühere Lösung bis zur Wahl des Rückblicks verdeckt. Eine laufende eigene Arbeit hat Vorrang.

## Wenn die zweite Aufgabe andere Angaben hat

Bei «Gleich viele Birnen» werden in der zweiten Aufgabe acht und zwei Stofftiere auf zwei Bänke verteilt. Nach dem eigenen Versuch fragt der Hinweis, auf welcher Bank mehr Tiere sitzen. Wer nochmals üben möchte, bekommt den Vorschlag, ein Tier umzusetzen und die Anzahlen erneut zu vergleichen. Die Zahlen aus der Birnenaufgabe würden dafür nicht stimmen.

Bei direktem Öffnen des Vergleichs kommt ebenfalls die Hilfe zu den Stofftieren. Die zusätzlich angezeigte frühere Vorlage ist als Beispiel aus der ersten Aufgabe bezeichnet. Die [Regel](../../produkt/Packages/Sources/TaskEngine/Stationsweg.swift) unterscheidet ausserdem die bestätigte Antwort zur Kontrollfrage vom offenen praktischen Auftrag.

## Was am Material möglich ist

- Nach der Abgabe lassen sich die Plättchen erneut zählen, Hunderter und Einer legen und Buchstabengruppen in Wörtern abdecken. Die Stellenwertdarstellung beginnt bei der ersten Rückmeldung mit drei Hundertern und vier Einern. Diese Darstellung ist ein Beispiel, keine Aufzeichnung des zuvor gelegten Materials.
- Bei beiden Gleichungen sind die Zahlen von 0 bis 20 einsetzbar. Beide Seiten werden ausgewertet. Bei der Waage lassen sich bis zu fünf Gewichte auf jeder Seite zugleich wegnehmen. Nur rechts bleibt dann der Beutel. Bei den Befehlen kann das Kind die Runden Schritt für Schritt aufdecken.
- Nach der letzten Abgabe lassen sich die beiden früheren Aufgaben der aktuellen Runde mit Frage, eigener Wahl, Erklärung und Auftrag einzeln öffnen und vorlesen. Die aktuelle Rückmeldung bleibt direkt sichtbar. Eine neu begonnene Runde enthält keine frühere Auflösung.

## Eine zusätzliche Aufgabe pro Runde

Je Thema stehen zwei neue Beispiele zur Wahl durch die Lernlogik. Eine abweichende oder offengelassene Wahl, eine unsichere Angabe oder eine geöffnete Hilfe führt zur kürzeren Variante. Drei passende, als sicher bestätigte Wahlen ohne geöffnete Hilfe führen zur anderen Anwendung. Der Hinweis erscheint erst auf Wunsch, der Vergleich erst nach einer Auswahl. Jede der drei Möglichkeiten lässt sich ausprobieren. Der Versuch ist flüchtig und geht weder in den Lernbericht noch in die Frist ein.

| Thema | Kurze Variante | Andere Anwendung |
|---|---|---|
| Plättchen | Vier Murmeln umordnen | Einen Platzwechsel bei acht Stühlen erklären |
| Stellenwert | 206 aus Hundertern und Einern bilden | Einen Einer gegen einen Zehner tauschen |
| Gleichheit | Vier auf neun ergänzen | Die verdeckte Zahl zu acht plus zwei bestimmen |
| Brüche | Hälfte und Viertel desselben Bandes vergleichen | Ein Viertel von 24 und ein Drittel von 18 vergleichen |
| Laute | Schule und Schuh | Den Anfang von Schaf am Ende von Tisch hören |
| Wasser | Ein Protokoll mit Holzstück und Stein lesen | Eine Knetkugel und ein Boot aus derselben Knete vergleichen |
| Befehle | Zwei Paare ausführen | Den einmaligen Start von der Wiederholung trennen |

Bei Werkarbeiten mit offener Schlussangabe richtet sich der Rat auf das konkrete Merkmal. Bei Musik und Sport unterscheidet er ausgelassene, noch abweichende und korrigierte Pläne. Die zeitliche Einstufung älterer Ereignisse bleibt erhalten. Das verhindert, dass ein ursprünglich zulässiger Wiederholungsbeginn beim Neuladen als ungültig erscheint.

## Nachweise und Grenzen

Die [16 Pakettests](../../produkt/Packages/Tests/TaskEngineTests/DenkangebotTests.swift) enthalten unter anderem folgende Kontrollen.

| Prüfung | Beobachteter Umfang |
|---|---|
| Stationsangebote | 2’562 Registereinträge im App-Katalog, davon 44 mit vorgesehenem Übungsziel. 88 Abgaben mit abweichender Wahl in beiden Anordnungen. |
| Zweite Aufgabe | 5’124 Kombinationen aus Station, Kanton und Übungswunsch oder Unsicherheit. Jeweils eigener Versuch und direkter Vergleich mit dem zugehörigen Hilfepaar. |
| Beispiele | 14 neue Fragen und 42 wahlabhängige Rückmeldungen. Die erwartete Antwort ist im Test separat hinterlegt. |
| Ansagen | 63 bestätigte Wahltexte mit derselben Sprechfassung wie beim Angebot. Keine Tonaufnahme. |
| Material | 42 Einsätze bei zwei Gleichungen, sechs Zustände der Waage und drei vollständige Befehlsfolgen. |
| Frühere Versuche | Gespeicherte Werkabfolge mit zwei Versuchen und anschliessender Wiederaufnahme aus dem Testordner. Sportplan mit und ohne Korrektur sowie Musik mit ausgelassenem, anderem und korrigiertem Raster. |

Die [erweiterte Bedienprobe](../../produkt/App/ChnobelUITests/LernmaterialUITests.swift) öffnet nach dem Neustart aus der Station «Am Teich» die Frage mit acht plus vier, kehrt ohne Antwort zur Station zurück und kontrolliert Einschätzung und Termin. Die Ausführung am Gerät steht aus. Die neuen Beispiele und Hilfen brauchen weiterhin eine unabhängige fachliche Prüfung. Die App sieht die bestätigten Eingaben. Sie kann daraus keine bestimmte Denkursache, praktische Ausführung oder langfristige Wirkung ableiten.

## Offene und neu begonnene Versuche · 00ff49d

Bei der Wahl zwischen zwei Anwendungen prüft die App, wann die Arbeit begonnen hat und ob noch eine Rückfrage offen ist. [Entscheidung, Rückblick und Grenzen](kapitelhilfe.md) · [Paketprüfung](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52423336787/job/162164568580) · [Geräteprüfung](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52424438262).
