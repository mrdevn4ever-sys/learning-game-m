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
| [Zeit, Geld und Masse](../../produkt/Packages/Sources/TaskEngine/Messhilfe.swift) | Dauer, Ankunft, Gesamtpreis, Rückgeld oder Fehlbetrag, Länge, Gewicht oder Füllmenge wählen. Zwischen Weg und direktem Ergebnis wechseln. | Zeit mit Tageswechsel, Beträge und Grössen mit Einheiten. Die 44 Umrechnungsrichtungen liegen innerhalb derselben Grössenart. Ein Ergebnis in einer anderen Einheit ist gesondert zu prüfen. |
| [Begründen](../../produkt/Packages/Sources/TaskEngine/Argumenthilfe.swift) | Zu vorgegebenen Fragen eine eigene Meinung, Gründe, ein Beispiel und weitere Überlegungen formulieren. Eine Fassung zum Vergleich merken und eine weitere Situation bearbeiten. | Leerstellen, gleiche Wortfolgen, geänderte Verneinung und weitere sprachliche Merkmale. Aus einem Signalwort folgt keine Bestätigung der Logik oder der Wahrheit. |

## Grenzen und offene Abnahme

Die Spezialübungen verlassen beim Zurückgehen den Bildschirm und werden nicht in das Blatt kopiert. Die Zahlenerkennung arbeitet in diesen Hilfen mit der Tastatur. Das gezeichnete Bild bleibt eine eigene Skizze. Die aktive Auswahl aus zwei Antworten belegt höchstens die konkrete Wahl. Eine zweiteilige Übung ersetzt weder eine freie Leistung in allen Fächern noch eine zeitversetzte Wiederholung. Eine beliebige Hausaufgabe kann ausserhalb der Rechenregeln, Lesarten und Lernseiten liegen.

Für die Ablage gelten die [Datengrenzen](../datenschutz/lernreise.md). Die offenen [Inhaltsprüfungen](../../produkt/Packages/Tests/TaskEngineTests/HausblattTests.swift) und [Speichertests](../../produkt/Packages/Tests/TaskEngineTests/HausablageTests.swift) sind Entwicklungsnachweise. Für Apple sind fünf neue [Bedienwege](../../produkt/App/ChnobelUITests/LernmaterialUITests.swift) definiert. Auf echtem Gerät fehlen unter anderem die Prüfung mit Finger und Stift, Rotation und grosser Schrift, Systemstimmen, VoiceOver, Abbruch bei aktiver Tastatur, Wechsel des Bildprofils und Zugriff auf gesperrte Dateien. Eine unabhängige Prüfung der fachlichen Qualität und des Datenschutzes bleibt offen.
