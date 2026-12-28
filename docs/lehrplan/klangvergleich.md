# Klangraster auf dem iPad

[Produkt 3fe424a](https://github.com/mrdevn4ever-sys/learning-game-m/commit/3fe424a53d7d58b7dfd8d2f439cdc749107f36ed) · [Paketlauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52277432887/job/161669040505) · [iPad-Diagnose](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52279134112) · [Prüfmatrix](abnahme.md)

## Was sich für Kinder ändert

Ein vollständiges Raster lässt sich mit der Vorlage vergleichen. Die App zeigt den Anfang der Rückmeldung und richtet den Fokus der Bedienungshilfen auf den Text. Beim Verbessern und Erfinden geht es zur Anleitung vor den acht Feldern. Beim Ändern eines einzelnen Tons belässt die App die Auswahl im Raster. «Zum letzten Vergleich zurück» stellt nach einer Änderung die vorige Tonfolge wieder her und führt zur Rückmeldung. Beim Speichern einer eigenen Variante ist der Titel des gespeicherten Tonbilds das Ziel.

Die Ausrichtung erfolgt am oberen Rand. Lange Hinweise dürfen auf mehrere Zeilen umbrechen. Das ist das im Code vorgesehene Verhalten. Die tatsächliche Darstellung bei grosser Schrift und die VoiceOver-Ansage benötigen eine Geräteprüfung. Der Rückblick im Bericht verschiebt den Fokus nicht zum Editor.

## Nachweis und Grenzen

Der [Pakettest](../../produkt/Packages/Tests/TaskEngineTests/MusikstationTests.swift) geht alle 110 Musikstationen durch. Er prüft die Leseziele beim Legen, Vergleichen, Verbessern, Verwerfen und Speichern sowie beim erneuten Einstieg. Nach dem Verwerfen muss das gesamte Raster dem früheren Vergleich entsprechen. Die gespeicherte Variante darf keinen weiteren Vergleich zählen. Der Test gehört zu den 1’294 bestandenen Paketfällen. Er bestätigt die Zustandsübergänge.

Der [UI-Test](../../produkt/App/ChnobelUITests/LernmaterialUITests.swift) prüft nach dem Neustart die Pause an Platz acht, das Schliessen des Vergleichsknopfs, den Text der Rückmeldung und dessen Anfang im Ausschnitt des Blatts. Er verändert dann das erste C zu G, verwirft diese Änderung und prüft die Rückkehr zum C, bevor er die eigene Variante speichert. Die Prüfung der Textlage verwendet die sichtbare Fläche und bekannte verdeckende Elemente aus dem aktuellen XCTest-Bildschirmbaum. Sie kann einen manuellen Sichtvergleich nicht vollständig ersetzen.

## Was die früheren Abbrüche zeigen

| Stand | Abgeschlossene UI-Fälle | Bestanden | Gescheitert | Letzter begonnener Fall ohne Ergebnis |
|---|---:|---:|---:|---|
| [d476ff6](ipad-d476ff6-b23fde2.json) | 66 | 57 | 9 | Zwei Bilder zur englischen Geschichte |
| [87b835d](ipad-87b835d-b23fde2.json) | 57 | 50 | 7 | Textaufgabe mit Rollen und Hilfe |

Bei 87b835d war der Klanghinweis nach dem Vergleich nicht auffindbar. In der Entscheidungsgeschichte meldete XCTest nach der zweiten unterschiedlichen Idee eine unerwartete Beendigung. Der nachfolgende App-Start blieb bis zum Ablauf des 305-Minuten-Limits ohne weitere Ausgabe. Aus dem Protokoll allein lässt sich die Absturzursache nicht bestimmen. Die Prüfung nach der zweiten Idee verlangt jetzt zusätzlich, dass die App im Vordergrund ist. Die inhaltlichen Textprüfungen bleiben erhalten.

## Abgleich über die neun Teile

Die [erste Prüfung der neuen Modulauswahl](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52278740542/job/161673416685) stoppte wegen einer vierten benannten Suite im Profiltest. Nach der Korrektur bestanden [17 Gegenprüfungen](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52278975143/job/161674202146). Die Kommandozeilenprüfung nutzt die beiden echten Quellstände und nachgebildete Xcode-Antworten. Die folgende Verteilung wurde vor der Apple-Ausführung an das [vollständige Inventar](ipadfolgen-3fe424a.json) gebunden.

| Teil | UI | Speicher und Ton | UI mit früherem Fehler | UI mit früherem Abbruch |
|---|---:|---:|---:|---:|
| 1 | 19 | 13 | 1 | 0 |
| 2 | 19 | 5 | 1 | 1 |
| 3 | 19 | 4 | 1 | 1 |
| 4 | 18 | 4 | 1 | 0 |
| 5 | 19 | 4 | 2 | 0 |
| 6 | 19 | 4 | 1 | 0 |
| 7 | 19 | 4 | 2 | 0 |
| 8 | 19 | 4 | 1 | 0 |
| 9 | 20 | 4 | 1 | 0 |
| Gesamt | 171 | 46 | 11 | 2 |

Ein Fall kann in einem Lauf scheitern und im anderen ohne Ergebnis bleiben. Die beiden letzten Spalten überschneiden sich. Teil vier enthält den Lesetipp mit zwei bestätigungspflichtigen Wiedergabestarts. Der [Ablauf und seine Gegenproben](../../steuerung/werkzeuge/lernreise/ipadfolgen/README.md) sind von der vollständigen Integrationsprüfung getrennt. Kein früheres Ergebnis wird auf die aktuelle Version angerechnet.

## Bedienung der Vorlage · fac2679

Der Weg «Zum Klangraster» führt zur Überschrift «Acht Schläge». Beim Abspielen einer Vorlage erscheint der Status zusammen mit «Ton stoppen» an der gewählten Spur. Ein erneutes Antippen führt zu keinem automatischen Sprung zum Ende aller drei Spuren. Die bestehende [Geräteprüfung](geraetecheck.md) verlangt die Erreichbarkeit der Vorlage und der Stopptaste vor dem nächsten Wischen. Die Darstellung bei grosser Schrift und der Ton auf dem iPad bleiben offen.
