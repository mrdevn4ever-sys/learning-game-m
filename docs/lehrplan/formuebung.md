# Wie schreibe ich meine Antwort?

[Produktstand b23fde2](https://github.com/mrdevn4ever-sys/learning-game-m/commit/b23fde24c7c371da6f4469df4a14d8676ac5cde6) · [Übungen](../../produkt/inhalte/lernreise/formuebung-v1.json) · [147 Gegenproben](formwahl-b23fde2.json) · [Prüfstand](abnahme.md)

Die folgende Beschreibung bezieht sich auf b23fde2. Im [aktuellen Ablauf](selbstschreiben.md) erscheinen Hinweise zur Eingabe nach ausdrücklicher Anforderung. Das Kind kann nach dem Vergleich selbst schreiben. Die Anfragen nach einem Hinweis und nach einer Übung bleiben unterscheidbar.

## Beispiel aus der Primarschule

Ein Kind soll bei «Find the green box» das deutsche Farbwort allein nennen oder «die … Kiste» ergänzen. Es schreibt «grünes». Die Farbe ist erkennbar. Die Endung passt in keine der beiden verlangten Formen. Das Feld bleibt offen. Es gibt weder einen Fehler noch einen bestätigten Treffer.

1. Nach «Antwort prüfen» erscheint ein Hinweis zur Eingabeform. «Antwortform am Beispiel üben» ist freiwillig. Das Kind kann auch seine Antwort direkt überarbeiten.
2. Im Beispiel geht es um einen schwarzen Hut. Zur Wahl stehen «schwarzen» und «schwarze». Die Reihenfolge kann wechseln. Das Kind kann die eigene Wahl bis zur Bestätigung wechseln.
3. Erst «Wahl prüfen» öffnet die Erklärung. Zum Hut passt «den schwarzen Hut», zur Mütze «die schwarze Mütze». Die Eingabe der Hauptaufgabe bleibt bestehen.
4. «Zurück zu meiner Antwort» führt zum eigenen Feld. Erst hier kann das Kind den Text ändern und erneut prüfen. Keine der beiden Beispielantworten wird in den ersten Auftrag kopiert.

Beim leeren Rahmen geht es um ein alleinstehendes Farbwort. Dort zeigt das Beispiel den Unterschied zwischen «die braune Kiste» und «braun». Bei «rechterhand» geht es um die passende Form nach «nach». Das Beispiel vergleicht «Schau vorwärts» mit «Schau nach vorne». Die angebotenen Antworten gelten jeweils für den neuen Satz.

## Was die Hilfe unterscheidet

| Eingabeart | Beobachtung | Reaktion |
|---|---|---|
| Ganze Zahl | «5 cm» enthält Ziffern und Buchstaben | Auf die Einheit achten. Keine Zahl herauslösen. |
| Zahl in Worten | «eins» | Auf die verlangten Ziffern hinweisen. |
| Erstes Zeichen | «Fisch» statt eines einzelnen Buchstabens | Nochmals auf den ersten Laut achten. Im Beispiel beginnen «Mond» und «Milch» gleich. |
| Endung oder Richtung | Eine der neun fest hinterlegten Formen | Die erkennbare Bedeutung und die offene Wortform getrennt ansprechen. |
| Exakte Schreibweise | Nomen, Zeichensetzung, Lichtcode oder Grossbuchstaben | Auf die jeweilige Schreibregel hinweisen. Die Lesefassung der Wahl nennt bei exakter Schreibweise auch Leerstellen und Grossbuchstaben. |
| Nicht zuordenbares Wort | Keine sichere Übereinstimmung | Die Möglichkeit zum Selbstvergleich bleibt erhalten. Das Beispiel entscheidet nur über seine eigenen zwei Einträge. |
| Erkannter Hilferuf, erkannte Kontaktdaten, leere oder überlange Eingabe | Vorprüfung | Kein zusätzlicher Formhinweis und keine Beispielauswahl. |

Im [ersten Prüfstand](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52263077555/job/161621475018) blieb der Katalog leer. Der Filter verwendete die normale Antwortprüfung. Diese ordnet auch eine beliebige andere ganze Zahl als Abweichung ein. So wurde bereits die erste Beispielzahl 3 ausgeschlossen. Die korrigierte Prüfung gleicht die festgelegte Lösung, die hinterlegten Gegenantworten sowie bekannte Wortformen direkt ab. Für das erste Beispiel sind auch 0001 und 0005 gesperrt, weil 1 und 5 in der Hauptaufgabe hinterlegt sind. Die Antwortprüfung der Kinder bleibt unverändert.

Die [147 Beispiele](../../produkt/Packages/Sources/TaskEngine/Formbeispiele.swift) betreffen 74 Zahleneingaben, 69 Wortaufgaben und vier Aufträge mit genauer Schreibweise in elf Lernbereichen. Jede Zuordnung prüft den Wortlaut des ursprünglichen Auftrags und das verlangte Eingabeformat. Der [Abgleich](../../produkt/Packages/Sources/TaskEngine/Formuebung.swift) verwirft den Zusatzkatalog bei doppelten oder fehlenden Zuordnungen oder wenn die Wahl einen bereits hinterlegten Eintrag der Hauptaufgabe enthält. Der ursprüngliche Antwortvergleich bleibt getrennt verfügbar.

## Lernstand und Wiederholung

Die Übung öffnet erst nach Anforderung. In der Lernreise bleibt die Anforderung pro Versuch als eigener Schritt im [Prüfheft](../../produkt/Packages/Sources/TaskEngine/Freiheft.swift). Sie erhöht weder die Zahl der abgegebenen Antworten noch den Zähler für den gewöhnlichen Tipp oder das ausgearbeitete Beispiel. Die gespeicherte Anfrage belegt keine tatsächliche Bearbeitung.

- Eine passende erste Kurzantwort nach angeforderter Formhilfe gehört im Rückblick zu den Antworten mit Unterstützung. Die letzte erste Abgabe ohne angeforderte Hilfe bleibt separat nachlesbar.
- Wer die Formhilfe erst bei der Korrektur anfordert, behält den ursprünglichen Hilfestand der ersten Abgabe.
- Eine geöffnete Übung ohne Abgabe ändert den letzten abgeschlossenen Befund nicht. Für die Wiederaufnahme zählt weiterhin der Abschluss der Kurzaufgabe. Bei einer passenden ersten Antwort nach angeforderter Formhilfe benennt der Tagesvorschlag die Anfrage und führt zum Einstieg.
- In den Hausaufgaben bleibt auch die Hilfsanforderung flüchtig. Der Text und die Beispielwahl bleiben in beiden Wegen ausserhalb des Journals. Beim erneuten Öffnen ist keine der Optionen ausgewählt.

## Belege und Grenzen

Der [Paketlauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52273322716/job/161655408949) enthält [neun Tests zu Eingabe und Wahl](../../produkt/Packages/Tests/TaskEngineTests/FormuebungTests.swift) und [vier Tests zu Lernstand und Speicherung](../../produkt/Packages/Tests/TaskEngineTests/FormheftTests.swift). Bei 285 kantonalen Zuordnungen wurden beide Anordnungen und jeweils beide Wahlen geprüft, insgesamt 1’140 Entscheidungen. Abgabe, Hilfe, Tagesempfehlung und Fälligkeit vor und nach einem Tag sind separat geprüft. Hinzu kommen [fünf Prüfungen der Inhaltsdatei](../../produkt/werkzeuge/lernreise/test_formuebung.py).

Die [offene Modellprobe](formwahl-b23fde2.json) verwendete drei Gruppen zu 49 Fragen. Die Position der passenden Eingabe war zufällig. Vor der einzelnen Wahl wurden keine Lösung oder Begründung angezeigt. Im ersten Durchgang stimmten die 147 Entscheidungen mit den vorgesehenen Antworten überein. Es gab trotzdem sprachliche Unschärfen. Bei einer Rechenfrage nannte die erste Fassung «als Zahl», obwohl auch «7 × 2» die Zahl 14 bezeichnet. Jetzt verlangt die Frage ausdrücklich Ziffern. Bei den drei Aufgaben mit ungeklärten Wortformen übt das Kind die Endung beziehungsweise die Ergänzung eines Satzes.

Alle 13 überarbeiteten Beispiele wurden in einem weiteren Durchgang passend zugeordnet. Die endgültige Reihe enthält 134 unveränderte und 13 erneut geprüfte Fälle. Wird bei einem der 147 Fälle der Schlüssel vertauscht, fällt die Abweichung zur festgehaltenen Wahl auf. Das belegt den technischen Vergleich. Die Aufgaben sind gezielt ausgewählt und keine unabhängige pädagogische Prüfung.

Im [Vergleich der 249 ursprünglichen Eingaben](wortprobe-b23fde2.json) bleiben 167 Bestätigungen, 73 Abweichungen und neun unbeurteilte Formen. Unter den neun sind fünf semantisch verständliche Antworten. Die neue Hilfe ersetzt keine fachliche Bewertung. Ob Kinder dadurch leichter zur passenden Form gelangen, ist offen. Die [beiden Gerätetests](geraetecheck.md) und die [Apple-Diagnose](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52274175023) sind getrennt nachzuweisen.
