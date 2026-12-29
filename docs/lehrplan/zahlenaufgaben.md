# Zahl selbst finden

Wähle dein Heft. Du kannst die beiden Tipps einzeln aufklappen. Erst unter «Zahl und Weg vergleichen» siehst du eine Lösung. Unter «Jetzt selbst zeigen» kannst du eine neue Idee ausprobieren.

| Heft | Zahl und Variable | Form und Raum | Grössen, Funktionen, Daten und Zufall | Aufgaben |
| --- | ---: | ---: | ---: | ---: |
| [1. Klasse](zahlenaufgaben-1.md) | 16 | 16 | 10 | 42 |
| [2. Klasse](zahlenaufgaben-2.md) | 13 | 8 | 9 | 30 |
| [3. Klasse](zahlenaufgaben-3.md) | 12 | 7 | 8 | 27 |
| [4. Klasse](zahlenaufgaben-4.md) | 8 | 7 | 9 | 24 |
| [5. Klasse](zahlenaufgaben-5.md) | 11 | 10 | 8 | 29 |
| [6. Klasse](zahlenaufgaben-6.md) | 9 | 12 | 8 | 29 |

## Zusammen üben

In der App unter Mathematik die Stationen öffnen und «Zahlenaufgaben» aufklappen. Du findest die Aufgabe über ihren Titel oder den Code. Auch nach deiner Antwort an der Station kannst du «Neue Frage · Zahl selbst finden» öffnen. Die erste Antwort bleibt erhalten.

Schreibe eine ganze Zahl mit höchstens vier Ziffern. Die Einheit steht schon in der Frage. Wenn die Zahl zu klein oder zu gross ist, versuche es ein zweites Mal. Du kannst die Lösung auch selbst öffnen. Wenn du fertig bist, zeige deinen Weg und schätze ein, was dir schon gelingt.

**Beispiel für einen zweiten Versuch**

Bei «Rote Autos suchen blaue Partner» hat ein Kind alle Autos zusammengezählt. Frage zuerst, wofür seine Zahl steht. Lege mit ihm Paare aus je einem roten und einem blauen Stein. Welche Steine gehören zur Frage? Schiebe die blauen Steine weiter auseinander und lass das Kind nochmals erklären. Eine abweichende Zahl allein verrät noch nicht, welchen Denkweg das Kind gewählt hat.

## Für Erwachsene

Die 181 Aufgaben sind in Luzern und im deutschsprachigen Bern dieselben. Die Angaben am Ende der Aufgaben verweisen auf die Seiten der kantonalen Mathematiklehrpläne. Die Zuordnung zur Klasse ist eine Arbeitsentscheidung im Projekt. Jeder Eintrag hat einen Teilbezug. Eine passende Zahl belegt weder eine Erklärung noch eine praktische Handlung oder die vollständige Kompetenz. Klären Sie bei Bedarf zuerst, welche Grösse gesucht ist, und lassen Sie sich auch einen richtigen Weg zeigen.

Die App behandelt Wiederholungen und Hilfen getrennt von der ersten Station. Nach einem passenden ersten Versuch ohne abgerufene Hilfe und mit der eigenen Angabe zum gezeigten Weg ist die Wiederholung nach drei Tagen vorgesehen, sonst nach einem Tag. Frühes Üben kann einen noch offenen Termin vorziehen, aber nicht hinausschieben. Bei unklaren Zeitangaben bleibt der Termin offen. Ausserhalb der App lässt sich die eigene Frage auf Papier mit dem nächsten Datum markieren.

## Was geprüft wurde

[Produkt](https://github.com/mrdevn4ever-sys/learning-game-m/commit/4090ceb18c053f0adb9f98740aacad808c3cb2a1) · [Pakettests](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52569105108/job/162656163943) · [Prüfprogramm](../../steuerung/werkzeuge/lernreise/zahlenaufgaben.py) · [Fragen und Antworten im Vergleich](zahlenvergleich.tsv)

Drei getrennte KI-Durchgänge bearbeiteten 69, 60 und 52 Fragen ohne Lösungsschlüssel. 180 der ersten 181 Antworten entsprachen dem Ziel. Bei der Raupe war unklar, ob nur die fünf neu gezeichneten Beine zählen oder alle zehn. Die Frage verlangt jetzt ausdrücklich beide Reihen. Zwölf überarbeitete Fragen wurden in einem vierten Durchgang gelöst. Bei der anschliessenden Durchsicht wurde auch die Anzahl verfügbarer Lichter für sechs Laternen klargestellt und diese Frage einzeln neu gerechnet. Alle 13 neuen Antworten passen. Eine leere letzte Spalte in der Tabelle bedeutet, dass der Wortlaut gleich blieb.

Die [Swift-Tests](../../produkt/Packages/Tests/TaskEngineTests/StationsplusTests.swift) vergleichen die 181 Antworten separat mit den Aufgaben und prüfen unter anderem das Verhalten bei ungültigen Eingaben, Abbrüchen und Hilfen. Der [Lehrplanabgleich für Luzern](stufen-LU.tsv) und der [Lehrplanabgleich für Bern](stufen-BE.tsv) liefern die Verweise. Die fachliche Prüfung im Unterricht und die Bedienprüfung mit Kindern stehen aus.
