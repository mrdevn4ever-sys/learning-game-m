# Hausaufgaben mit einem eigenen Lösungsweg

Entwicklungsstand vom 27. Dezember 2026. Aufruf im Reiseheft unter Lernreise → Hausaufgaben. Die [Ansicht](../../produkt/App/Chnobel/Views/HausaufgabenView.swift) übernimmt Klasse, Kanton und Bildprofil. Ein gespeichertes Blatt behält seinen ursprünglichen Jahrgang. Die Lernreise selbst wechselt dadurch weder Klasse noch Kanton.

## Ablauf

1. Ein Kind kann direkt eine Rechnung oder Meinung bearbeiten. Auf dem eigenen Blatt kann es den Auftrag eingeben, einen ersten Versuch schreiben oder zeichnen und eine zweite Fassung formulieren.
2. Die lokale [Worterkennung](../../produkt/Packages/Sources/TaskEngine/Auftragswort.swift) schlägt passende Tätigkeiten vor. Bei Alternativen und Verneinungen macht sie keinen Vorschlag. Die Auswahl bleibt beim Kind. Erkannt werden einzelne Wörter und einige getrennte Verbformen. Es gibt keine automatische Deutung ganzer Sätze.
3. Für 14 Tätigkeiten gibt es je ein Ziel, drei Schritte, ein Beispiel mit Begründung, eine zweite Aufgabe mit verändertem Gegenstand und eine Frage für die eigene Kontrolle. Das betrifft Nennen, Beschreiben, Erklären, Begründen, Vergleichen, Ordnen, Zeichnen, Berechnen, Schätzen, Prüfen, Markieren, Übersetzen, Untersuchen und Zusammenfassen. Die Auswahl erhält erst nach der Bestätigung eine Rückmeldung. Ein Versuch nach Hilfe bleibt gekennzeichnet. Beim Weitergehen werden Wahl, Hilfe und Rückmeldung geleert.
4. Die Themensuche verwendet den lokalen Katalog. Eine Fundstelle ist ein Vorschlag. Das Kind kann auch direkt eine der aktiven Seiten seiner Klasse und seines Kantons wählen. Es gibt 390 unterschiedliche Lernseiten, 378 je Kanton über alle Klassen. Zum gewählten Thema lassen sich der Einstieg ins Fach, das Beispiel, der erste Hinweis, ein vorgerechneter oder erklärter Schritt, die Auflösung und eine neue Situation getrennt öffnen.
5. Ein [Vergleich](../../produkt/Packages/Sources/TaskEngine/Hausblatt.swift) nennt die erste abweichende Wortposition. Dabei zählen Grossschreibung und Satzzeichen mit, wiederholte Leerzeichen werden zusammengefasst. Der Inhalt freier Texte oder Zeichnungen braucht eigene Prüfung. Es gibt keine Bewertung im Journal und keinen Eintrag im Bericht.

## Gezielte Hilfen

| Bereich | Was das Kind tun kann | Was geprüft wird |
|---|---|---|
| [Ganze Zahlen](../../produkt/Packages/Sources/TaskEngine/Zahlenhilfe.swift) | Zwei Zahlen von 0 bis 999’999 eingeben, ein Verfahren oder einen eigenen ersten Teil wählen. Die angebotenen Verfahren hängen von der Aufgabe ab. | Rechenschritte, Stellenwert, Gegenfrage bei einer Abweichung, Probe und neue Zahlen. Zum Beispiel erst 3’000 abziehen und dann 34 hinzufügen, um 9’151 − 2’966 zu berechnen. Die App kann die Absicht hinter einem falschen Wert nicht kennen. |
| [Brüche](../../produkt/Packages/Sources/TaskEngine/Bruchwerkstatt.swift) | Zwei Werte vergleichen oder verrechnen, darunter mindestens ein Bruch. | Benannte Zwischenschritte, Bruchdarstellungen und Kürzen innerhalb der Grenzen der bestehenden Werkstatt. |
| [Zeit, Geld und Masse](../../produkt/Packages/Sources/TaskEngine/Messhilfe.swift) | Dauer, Ankunft, Gesamtpreis, Rückgeld oder Fehlbetrag, Länge, Gewicht oder Füllmenge wählen. Zwischen Weg und direktem Ergebnis wechseln. | Zeit mit Tageswechsel, Beträge und Grössen mit Einheiten. Die 44 Umrechnungsrichtungen liegen innerhalb derselben Grössenart. Ein Ergebnis in einer anderen Einheit ist gesondert zu prüfen. Bei der Ankunft gehören Tag und Uhrzeit zusammen. An der Kasse zählen der Betrag und die Entscheidung zwischen Rückgeld, Fehlbetrag und genauer Zahlung. Ein sichtbares Beispiel lässt sich auch ohne eigene Antwort aufdecken. |
| [Begründen](../../produkt/Packages/Sources/TaskEngine/Argumenthilfe.swift) | Zu vorgegebenen Fragen eine eigene Meinung, Gründe, ein Beispiel und weitere Überlegungen formulieren. Eine Fassung zum Vergleich merken und eine weitere Situation bearbeiten. | Leerstellen, gleiche Wortfolgen, geänderte Verneinung und weitere sprachliche Merkmale. Aus einem Signalwort folgt keine Bestätigung der Logik oder der Wahrheit. |

## Grenzen und offene Abnahme

Die Spezialübungen verlassen beim Zurückgehen den Bildschirm und werden nicht in das Blatt kopiert. Die Zahlenerkennung arbeitet in diesen Hilfen mit der Tastatur. Das gezeichnete Bild bleibt eine eigene Skizze. Die aktive Auswahl aus zwei Antworten belegt höchstens die konkrete Wahl. Eine zweiteilige Übung ersetzt weder eine freie Leistung in allen Fächern noch eine zeitversetzte Wiederholung. Eine beliebige Hausaufgabe kann ausserhalb der Rechenregeln, Lesarten und Lernseiten liegen.

Für die Ablage gelten die [Datengrenzen](../datenschutz/lernreise.md). Die offenen [Inhaltsprüfungen](../../produkt/Packages/Tests/TaskEngineTests/HausblattTests.swift) und [Speichertests](../../produkt/Packages/Tests/TaskEngineTests/HausablageTests.swift) sind Entwicklungsnachweise. Für Apple sind sechs neue [Bedienwege](../../produkt/App/ChnobelUITests/LernmaterialUITests.swift) definiert. Auf echtem Gerät fehlen unter anderem die Prüfung mit Finger und Stift, Rotation und grosser Schrift, Systemstimmen, VoiceOver, Abbruch bei aktiver Tastatur, Wechsel des Bildprofils und Zugriff auf gesperrte Dateien. Eine unabhängige Prüfung der fachlichen Qualität und des Datenschutzes bleibt offen.

## Offene Gegenprüfung der Hausaufgabenhilfe

Die Referenzen liegen ausserhalb der App. Die [Zahlen](../../steuerung/werkzeuge/lernreise/haus-zahlen.json) und [Messaufgaben](../../steuerung/werkzeuge/lernreise/haus-masse.json) wurden vor dem Vergleich getrennt mit Sollwert, absichtlicher Abweichung und Begründung geschrieben. Zwei weitere Prüfungen bekamen bei den Auftragswörtern jeweils nur Frage und alphabetisch sortierte Alternativen. Alle vier Reihen sind offengelegt. Sie sind Entwicklungsproben und zählen nicht als verdeckte Abnahme.

| Bereich | Befund |
|---|---|
| Zahlen | 56 Rechnungen, 14 pro Grundrechenart. Der [Vergleich](../../steuerung/werkzeuge/lernreise/Hausaufgabenprobe.swift) erreichte 193 Verfahren. Jeder Zielwert wurde angenommen. Abweichende Zahlen wurden zurückgewiesen, leere und mehrdeutige Angaben blieben offen. Beim Teilen wurde auch der Rest geprüft. Erfasst werden die Zielwerte je Verfahren. Die Probe erfasst keinen beliebigen handschriftlichen Zwischenweg. |
| Zeit, Preise und Masse | 87 Fälle, darunter 12 Zeitspannen, 12 Ankunftszeiten, 16 Preisaufgaben sowie 47 Mengen über 44 Umrechnungsrichtungen. Bei Tageswechsel und an der Kasse muss auch die Bedeutung zur Zahl passen. In sechs Fällen wurden die beiden ungleichen Geldbeträge zusätzlich vertauscht. Das ändert die Richtung bei gleichem Unterschied. |
| Aufträge | Die [erste Runde](../../steuerung/werkzeuge/lernreise/haus-woerter-erste.json) wählte 28 von 28 vorgesehenen Antworten und beanstandete vier Aufgaben. Im abweichenden Zahlenvergleich steht nun eine ungerade Zahl. Zwei Gefässe haben eindeutige Grössen. Nach einer festen Rampe ändert sich der Boden. Beim Papierdach ist die Messrichtung benannt. Die [zweite Runde](../../steuerung/werkzeuge/lernreise/haus-woerter-zweite.json) wählte wieder 28 von 28 und erhob keinen weiteren Einwand. |
| Gegenproben | Falscher Zahlenwert, falscher Messwert, unpassender Antworttext, übergangener Einwand, falscher Ankunftstag, falscher Rest, Doppelung und fehlender Wortfall scheiterten jeweils am erwarteten Prüfpunkt. |

Aus dem Projektordner mit Python ab Version 3.10 und der Swift-Werkzeugkette aufrufen. Das [Prüfprogramm](../../steuerung/werkzeuge/lernreise/hausprobe.py) kontrolliert die Prüfsummen aller vier Datensätze und baut den Vergleich gegen die TaskEngine.

```sh
python3 steuerung/werkzeuge/lernreise/hausprobe.py
```
