# Startkarten beim Drehen und Korrekturen beim Schreiben und Lesen

[Produkt ce2fbf6](https://github.com/mrdevn4ever-sys/learning-game-m/commit/ce2fbf6b8c062562d868cfa2231cf83ae62bb625) · [Prüfwerkzeuge 74ee341](https://github.com/mrdevn4ever-sys/learning-game-m/commit/74ee341cf9acf5b2c54add9f6d555df56aa6cedd) · [Ergebnisse und Zuordnung aller 120 Erklärungen](startkarten-ce2fbf6.json) · [13 Abnahmekriterien](abnahme.md)

[Lauf der neun iPad-Fälle für ce2fbf6](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52686147396) · 05:22:10 UTC · pending. Die unabhängige Prüfung braucht getrennte Berechtigungen und einen erreichbaren Freigabedienst. Für ce2fbf6 fehlen die vollständige iPad-Prüfung, ein bestätigter Signierzugang und der Nachweis, dass Apple den signierten internen TestFlight-Build verarbeitet hat. Die Integrationssperre bleibt bestehen.

## Was sich in der App ändert

**Schreiben.** Ein Kind gibt «Wir warten,weil der Bus Verspätung hat.» ein. Wenn es die Eingabehilfe öffnet, lenkt sie den Blick auf den fehlenden Abstand nach dem Komma. Bei einem fehlenden Punkt fragt sie nach dem Satzende. Die App setzt weder das Leerzeichen noch den Punkt ein. In den Informatikaufgaben zeigt sie auf Wunsch, wie sich die Zahl der Lampen mit den Stellen der Eingabe vergleichen lässt und wo Grossbuchstaben oder Abstände den angezeigten Text verändern. Der fachliche Vergleich bleibt unverändert.

**Lesen.** War die ganze Leitung in Augusta Raurica oberirdisch? Der Text nennt einen unterirdischen Abschnitt. Die Rückmeldung greift genau diese Stelle auf. Bisher verwendeten 92 der 120 Karten bei einem Widerspruch die bestätigte Aussage derselben Karte. Dieser Satz konnte sich auf ein anderes Detail beziehen. Die 92 Karten haben nun eine eigene Korrektur. Die bisherigen 28 Korrekturen blieben unverändert. Die Zuordnung verbindet jede widersprechende Aussage mit Fundstelle, Frage und Erklärung. Die Lösung erscheint beim Abschluss des Versuchs oder nach bewusstem Aufdecken.

**Startseite.** Beim Drehen, bei grosser Schrift und im geteilten Fenster bleiben die vier Tasten in derselben Reihenfolge. Die App berechnet die Position im aktuellen Layoutdurchgang. Früher gruppierte sie die Tasten nach der ersten Breitenmessung neu. Die längste Beschriftung bestimmt die Höhe ihrer Zeile. Die Lernreise bleibt separat vor dem Panorama. Die Bedienung mit VoiceOver muss am Gerät geprüft werden.

## Befund zur iPad-Meldung

Beim [früheren Lauf auf Apple Silicon](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52677180660/job/163022243137) bestanden acht von neun Fällen. Hausaufgabe und freie Skizze bestanden beide. Das Berichtigen einer falschen Eingabe endete nach rund 601 Sekunden beim Xcode-Aufruf. Die [ursprüngliche Meldung](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52267923239/job/161637406466), der [Intel-Versuch](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52668499744/job/162993748716) und die folgende Tabelle betreffen frühere Stände. Die neun Testmethoden wurden jeweils mit dem aktuellen Text abgeglichen. Die Hilfsfunktionen und die App haben sich geändert.

| Nr. | Test auf 8454ea7 | Zeit zwischen den Markierungen | Befund |
| --- | --- | --- | --- |
| 1 | `testLuzernRouteBelongsToProfileAfterRestart` | 104 s | Bestanden |
| 2 | `testSelbstSchreibenBleibtVonDerKurzantwortGetrennt` | 446 s | Bestanden |
| 3 | `testAntwortformInHausaufgabeOhneAbgabeUeben` | 319 s | Bestanden |
| 4 | `testFreieEntwuerfeUndSkizzenOhneHandschrifterkennung` | 412 s | Bestanden |
| 5 | `testSchreibprobeNachFehlversuchBerichtigen` | 601 s | Ohne vollständiges Ergebnis |
| 6 | `testSchreibprobeSchutzUndWechselOhneUebernahme` | 569 s | Bestanden |
| 7 | `testVomKurzterminZurAnderenAufgabeOhneVorweggenommeneAntwort` | 271 s | Bestanden |
| 8 | `testStartMitFehlenderStoreIDBleibtGesperrt` | 56 s | Bestanden |
| 9 | `testDoppelteTestkennungOeffnetKeinProfil` | 45 s | Bestanden |

Für die Eingabeprobe gilt weiterhin die Grenze von zehn Minuten. Ein späteres Resultat dient nur der Fehlersuche. Bis 15 Minuten kann die Diagnose auf feste Aktionsarten und bekannte Bedienkennungen achten. Freier Text wird nicht in die Ausgabe der Zeitmessung übernommen. Für ein bereits vorhandenes, aktives und erreichbares Ziel fragt der Tipphelfer jede dieser drei Eigenschaften einmal ab. Bei verdeckten oder verzögert geladenen Tasten bleiben die bisherigen Warte-, Such- und Fehlerwege bestehen.

## Nachweise für ce2fbf6

[2’289 Pakettests in 198 Testsammlungen](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52685089060/job/163048191527) und [118 Werkzeugtests](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52685764862/job/163050376324) bestanden. Von den zehn neuen Pakettests entfallen vier auf die Anordnung und je drei auf die Schreibhinweise und Korrekturen.

- Die Layouttests prüfen unter anderem alle 841 ganzzahligen Breiten zwischen 280 und 1120 Punkten. Die Startseite nutzt eine, zwei oder vier Spalten. Das Fachmenü ist zusätzlich mit fünf Mindestbreiten und bis zu drei Spalten abgedeckt.
- Die Schreibhilfe wurde mit 18 Eingabevarianten, Gegenbeispielen, geschützten Eingaben und dem Hilfeeintrag in beiden Kantonen geprüft. Die Lesetests vergleichen für alle Karten die Rückmeldung in beiden Runden und prüfen den verdeckten Anfang.
- [Tipphelfer aus dem App-Test](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52685764862/job/163050376324) im Swift-Modell mit kontrollierten Zuständen. 22 bedienbare oder bis zur Grenze erreichbar werdende Ziele wurden jeweils einmal angetippt. Acht Fälle führten zum Fehler ohne Tipp. Das Modell ersetzt weder SwiftUI noch eine Messung auf dem iPad.
- [Schreibprobe](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52685089060/job/163048191477) mit 110 Zahlen, Korrektur einer Erkennung und Speicher im Arbeitsspeicher. [63 Gegenproben](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52685764862/job/163050375906) zur Abgrenzung der Änderungen. [Drei ältere Git-Stände und 112 statische Prüfungen](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52685407845/job/163049198951) unter Linux.
- [Elf Gebiete und 64 Jahresaufträge](auftragsabgleich-ce2fbf6.json) mit 63 Teilbezügen und einem thematischen Bezug. Die 25 Nachfolger je Kanton und die Zuordnungen ersetzen keine unabhängige Fachprüfung.
- [Inventar für Apple](ipadfolgen-ce2fbf6.json) mit 54 Speicherfällen und 264 Bedienfällen in elf Gruppen. Die 38 Tests der TestFlight-Werkzeuge verwenden künstliche Daten. Es gab keinen Upload.

Im [ersten Durchlauf der Tippnachbildung](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52685342875/job/163048992789) erkannte der Swift-Compiler zwei lokale Suchvariablen, deren Zustand das Modell nicht änderte. Der korrigierte Test zählt die Suchschritte wie der App-Helfer pro Suchvorgang. Die strengen Compilerprüfungen blieben eingeschaltet.

## Frühere Läufe

| Produkt und Plattform | Zeitpunkt am 30. Dezember 2026 in UTC | Ergebnis oder laufender Schritt |
| --- | --- | --- |
| [90e565d · Apple Silicon](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52668224606) | 05:19:35 | cancelled |
| [90e565d · Intel](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52668499744) | 05:19:36 | failure |
| [8a86565 · Intel](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52672164253) | 05:19:37 | iPad-Simulator starten und Testprojekt bauen |
| [8454ea7 · Apple Silicon](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52677180660) | 05:19:38 | failure |
| [9e4e2c9 · Apple Silicon](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52680196858) | 05:19:38 | Vollständiges Inventar binden und iPad vorbereiten |
| [4fe2e74 · Intel](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52683928229) | 05:19:39 | pending |
