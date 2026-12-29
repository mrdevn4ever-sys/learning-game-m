# Rechenwege zur ersten Klasse

## Einstieg

Ein Bildprofil öffnen, in der Lernreise die erste Klasse wählen und **Dein Rechenweg** aufrufen. Der Vorschlag beginnt mit 8 + 7. **Rechnung selbst wählen** öffnet auch 9 + 6, 7 + 5, 8 + 6 und die Geschichte mit zwei Gruppen im Zug. Die Anwendung im Prüfheft bleibt eine separate Möglichkeit zum Üben.

Auf dem neuen Blatt ist zu Beginn kein Lösungsweg vorgegeben. Das Kind kann eine Zahl eingeben, auf dem Rechenblatt Ziffern bestätigen oder Plättchen anordnen. Die beiden Ausgangsmengen lassen sich einzeln einstellen oder auf Wunsch gemeinsam bereitstellen. Kreise und Vierecke unterscheiden die Gruppen auch ohne Farbe. Eine eigene Zeichnung im Ziffernfeld wird ausschliesslich auf ausdrücklichen Wunsch gelesen. Die Plättchen werden mit Schaltflächen verschoben.

## Was bedeutet die Rückmeldung?

| Handlung beim Auftrag 8 + 7 | Engste belegbare Aussage |
|---|---|
| 15 bestätigen, ohne etwas zu legen | Das Ergebnis passt. Der Weg bleibt offen. |
| 8 Kreise und 7 Vierecke anlegen, zweimal nach oben verschieben | Ein Zehner und fünf weitere Plättchen sind sichtbar. Die Eingabe einer Zahl ist getrennt überprüfbar. |
| Dieselben Ausgangsmengen wählen, einen Kreis danebenlegen | Zwei Siebenergruppen und ein weiterer Kreis sind sichtbar. Das Kind kann erklären, woher der einzelne Kreis stammt. |
| Erst legen, dann den Beispielweg anfordern | Die letzte Verschiebung lag vor der Anforderung. |
| Den Beispielweg anfordern, dann legen | Die Verschiebung folgte auf die Anforderung. Ungeklärt bleibt, was das Kind tatsächlich gesehen oder verstanden hat. |
| 14 bei zwei Siebenergruppen bestätigen | Zuerst die Ausgangsmengen mit dem Auftrag vergleichen. |
| 14 bei vollständig gelegten 8 und 7 bestätigen | Die Gruppen passen. Beim Übergang zur zweiten Menge weiterzählen. |
| Im Ziffernblatt einen Vorschlag 16 zu 15 berichtigen | Nur die bestätigte 15 wird ausgewertet. Eine dokumentierte Korrektur zählt als Eingabebeobachtung. |
| Erst nach der Übernahme eine andere Zahl tippen | Das Feld wurde bearbeitet. Die App weiss nicht, ob zuvor eine Fehllesung vorlag. |

Der Bericht trennt die automatische Bereitstellung, den Tipp, die Anforderung des vorgerechneten Beispiels, eine Vorleseanfrage und die bestätigte Aufgabe. Eine Rücknahme oder ein neuer Versuch kann eine bereits angeforderte Hilfe nicht in eine unbelegte Aussage über Selbstständigkeit verwandeln. Aus keiner der Angaben folgt, dass das Kind die Strategie beherrscht.

## Wiederholung

Nach dem ersten passenden Ergebnis steht mit 9 + 6 ein leeres Blatt bereit. Bei widersprüchlichen Mengen oder einer abweichenden Zahl bietet die App einen anderen, kleineren Fall an. Eine richtige Lösung von 7 + 5 klärt die ursprüngliche Abweichung bei 8 + 7 noch nicht. Das Heft schlägt dann eine neue Bearbeitung des Ausgangsfalls vor.

Bei verlässlichem Abstand von mindestens 86’400 Sekunden laut Geräteuhr und passenden Voraussetzungen kann die Geschichte zu 8 + 5 folgen. Die Geschichte bleibt jederzeit frei wählbar. Bei einer erkannten Zeitrückstellung erscheint kein Vorschlag aufgrund eines angeblich gesicherten Zeitabstands. Eine verstellte Uhr kann die Aussagekraft weiterhin begrenzen. Ein eigener Versuch an einem anderen Tag oder eine wirksame Behaltensleistung sind damit nicht bewiesen.

## Offene Gegenproben

```sh
swift test --package-path produkt/Packages --filter 'BlattzahlTests|LegeprobeTests|LegewegGegenprobenTests|LegewegZeitTests'
bash steuerung/werkzeuge/lernreise/blattprobe.sh
```

Die [Strichprobe für den Rechenweg](../../steuerung/werkzeuge/lernreise/Blattprobe.swift) nutzt den echten Ziffernleser mit den offenen synthetischen Formen für 1 und 6. Sie ersetzt bewusst den zweiten Vorschlag durch eine 5, prüft die ausdrückliche Bestätigung, die Kombination mit dem gelegten 7 + 7 + 1 und den Bericht. Bei einer Kontrollprobe wird das ganze zweite Feld entfernt und 7 auf der Tastatur durch 5 ersetzt. Das darf keine Handschriftkorrektur erzeugen. Vier Grössen und beide Kantone ergeben acht vollständige Übungsfälle. Die Probe ist keine Messung von echten Fehllesungen.

Die iPad-Tests im [Lernmaterial](../../produkt/App/ChnobelUITests/LernmaterialUITests.swift) prüfen zusätzlich die freie Übernahme der 15 sowie den getrennten Beispielweg bei 7 + 7 + 1. Die Tests mit gezeichneten echten Ziffern am iPad, dynamischer Schrift, Schaltersteuerung und VoiceOver sind separat nachzuweisen.

## Zwischenschritte und Rücknahme · a31833f

Beim Einstieg kann das Kind zuerst nur die fehlenden Plättchen bis zur Zehn ansehen oder zwei gleich grosse Gruppen suchen. «Mit zwei gleichen Gruppen vormachen» zeigt den ganzen zweiten Weg. Jede Hilfe hat ein eigenes Bild und einen Text zum Vorlesen. Die eigene Anordnung bleibt stehen.

| Aufgabe | Eine mögliche Umordnung | Worauf die Rückfrage zielt |
|---|---|---|
| 8 + 7 | Einen Kreis danebenlegen | 7 + 7 reicht noch nicht. Wo ist der einzelne Kreis? |
| 7 + 5 | Einen Kreis nach unten schieben | 6 + 6 ergibt 12. Es bleibt nichts daneben liegen. |
| 8 + 6 | Einen Kreis nach unten schieben | Wie zeigen zwei Siebenergruppen die 14? |
| 9 + 6 | Drei Kreise danebenlegen | Wie passen die drei einzelnen Kreise zu den beiden Sechsergruppen? |
| 8 + 5 | Drei Kreise danebenlegen | Welche Plätze gehören noch zu den beiden Fünfergruppen? |

«Letzten Schritt mit Plättchen zurücknehmen» kann mehrmals betätigt werden. Auch die Rückkehr zu den Ausgangsmengen ist umkehrbar. Angeforderte Hilfen bleiben im Protokoll. Die Angaben zum Zeitpunkt der Bewegung gehören zum zuletzt sichtbaren Bild. Die [Gegenproben](../../produkt/Packages/Tests/TaskEngineTests/LegewegGegenprobenTests.swift) trennen Anordnung und bestätigte Zahl. Die [Zeitproben](../../produkt/Packages/Tests/TaskEngineTests/LegewegZeitTests.swift) enthalten beide Kantone, eine Abgabe mit unveränderter Vorlage, Zeitrückstellungen und einen erneuten Start.
