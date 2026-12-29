# Klangraster auf dem iPad

## Einsätze, Notendauer und Silben · b745cf1

[Produktstand](abnahme.md) · [Gegenprüfung](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52465815035/job/162305421493) · [Prüfprogramm](../../steuerung/werkzeuge/lernreise/klang/Klangprobe.swift) · [Offene Geräteproben](geraetecheck.md)

Die App spielt in zwei Aufgaben nur die Anfänge. Im Raster **E---G-DC** zu MU.6.B.1.c dauert E vier Schritte, G zwei, D und C je einen. Beim Sprechen von **EFD-G-CE** zu MU.6.A.1.1f bilden die Zweiergruppen «ti-ti», «ta», «ta», «ti-ti». Wer bei einem Strich weiterzählt, soll in diesen Aufgaben keine neue Note beginnen. Die Erklärung zur eigenen Variante spricht ebenfalls vom Einsatz. Bei den übrigen Rastern bleiben die tatsächlichen Pausen als Pausen bezeichnet.

Die Prüfung vergleicht jede der 5’120 Einzeländerungen mit und ohne Aufgabenbezug. Für die zwei fest zugeordneten Motive entstehen 40 Änderungen, bei denen ein Strich eingesetzt oder ersetzt wird. Bei allen 40 müssen die Erklärungen die Richtung der Änderung nennen und eine falsche Pausenansage vermeiden. Ohne den besonderen Auftrag gelten weiter die bisherigen Prüfungen der Pausen. In allen 256 Kurzvergleichen bleiben die Folgen, die Lage der ersten Änderung und beide erzeugten Tonspuren mit und ohne Auftrag identisch. Die zusätzliche Registerprüfung verwirft 2’048 Gegenbeispiele.

## Frühere Ausführungen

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

## Töne und Pausen vergleichen · aae6cf5

[Produkt aae6cf5](https://github.com/mrdevn4ever-sys/learning-game-m/commit/aae6cf5b59ba94f0fc29879a4b06b7756c3f94b6) · [Pakettests](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52414126210/job/162133216091) · [Audioprüfung](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52414883001/job/162135773920) · [Einzelfälle mit beiden Fundstellen](klangprobe-aae6cf5.json) · [iPad-Diagnose](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52415190984)

Nach der ersten Abgabe kann das Kind beide Hälften der Vorlage einzeln vergleichen. Jede Hälfte beginnt wieder bei eins. In der ersten Aufgabe ändert sich die Tonhöhe an genau einem klingenden Platz. In der zweiten wandert eine Pause um einen Platz, wenn die Hälfte eine Pause enthält. Bei vier klingenden Plätzen wechselt wieder eine Tonhöhe. Die Aufgabe fragt nach dem **ersten** Unterschied. Zeigt ein Kind auf den zweiten Unterschied eines Pausentauschs, bestätigt die Erklärung die Beobachtung und führt zum Platz davor.

Die beiden Viererfolgen lassen sich hören, als Zeichen lesen oder vorlesen. Die Zusatzfrage ist freiwillig und trägt keine Punkte ins Journal ein. Die Vorlage dient als Bezug für den letzten Nachbau und die gespeicherte eigene Fassung. Die Anzeige trennt höhere und tiefere Töne, neue Töne an zuvor stillen Stellen und neu gesetzte Pausen.

| Auftrag | Woran der Hinweis anknüpft |
|---|---|
| MU.1.B.1.1c | Bei C, D und E bleiben, auf fünf bis sieben andere Töne ausprobieren und die beiden Pausen bewahren. |
| MU.2.B.1.b | Die ersten vier Plätze wiedererkennen und nur die zweite Hälfte abwandeln. |
| MU.4.B.1.2a | Eine Pause pro Hälfte um einen Platz verschieben. Beide Richtungen sind möglich. |
| MU.4.B.1.2b | Den zweiten Ton C durch G ersetzen und die übrigen sieben Plätze erhalten. |
| MU.5.A.1.c | Nach dem Halt die Weiterfahrt verändern und die Wirkung mit dem alten Anfang vergleichen. |
| MU.5.C.1.a | Einen anderen Schlusston als D wählen und beide Fassungen summen. |

Ein fehlgeschlagener Nachbau kann bereits die gewünschte Variante ergeben. Dann lässt sich diese Fassung direkt als Variante speichern. Der Nachbau bleibt als Versuch sichtbar. Die Hinweise greifen jeweils nur bei zusammenpassender Aufgabenkennung und Originalfolge. Sie sind Gesprächsanlässe. Eine freie Fassung lässt sich auch speichern, wenn sie vom Beispiel abweicht. Das Raster erkennt weder die künstlerische Wirkung noch das Singen, Mitspielen oder Zuhören.

### Wann der Strich anders gelesen wird

Bei «Acht kleine Schritte» zeigt die Grafik eine halbe Note, eine Viertelnote und zwei Achtelnoten. Die Bänder machen die Dauer im Verhältnis vier zu zwei zu eins zu eins sichtbar. Die App gibt jeweils nur den Anfang an. In der gesprochenen Aufgabe «Die Sprache der zwei Felder» kann die Stimme des Kindes die zweite Hälfte von «ta» aushalten, während die App still ist. Die Regel wird in beiden Fällen auch vorgelesen.

### Was technisch geprüft ist

Die [separate Klangprobe](../../steuerung/werkzeuge/lernreise/klang/Klangprobe.swift) liest 110 reguläre, fünf zusätzliche und 13 parallele Einträge direkt aus den eingefrorenen Quellen. Sie vergleicht 128 verschiedene Motive und 256 Fragen mit 1’024 Antwortpositionen. 115 der zweiten Hälften enthalten einen Pausentausch. An allen 5’120 möglichen Änderungen eines einzelnen Platzes wird der Richtungshinweis oder ein Wechsel zwischen Ton und Stille geprüft.

Die [zweite Auswertung](../../steuerung/werkzeuge/lernreise/klang/gegenprobe.py) liest das Protokoll in Python. Sie gleicht Code, Titel, Klasse und Fundstelle mit beiden Registern ab und weist 2’048 Gegenbeispiele zurück. Für jede Frage sind das drei falsche Plätze, zwei ungültige Nummern sowie drei fehlerhafte Folgen. Die [sechs Klassenblätter](musikblaetter.md) enthalten die getesteten Viererfolgen.

Bei 512 lokal erzeugten WAV-Folgen von je drei Sekunden kontrolliert die Probe Dateikopf, Länge, 16-kHz-Monoformat, Stille, Spitzenwert und die Tonhöhe anhand positiver Nulldurchgänge. Die Sollfrequenzen stehen separat im Prüfprogramm. Die [Pakettests](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52414126210/job/162133216091) sichern zusätzlich den Vergleich vor und nach dem Speichern, die sechs Aufträge und beide Zählweisen. Die [Geräteprüfung](geraetecheck.md) ist für tatsächliche Ausgabe, Unterbrechung, Drehung, Darstellung und Bedienbarkeit notwendig. Eine technische Probe mit erzeugten Daten gibt keine Auskunft über den Lernerfolg von Kindern.
