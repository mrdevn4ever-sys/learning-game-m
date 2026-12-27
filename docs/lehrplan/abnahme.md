# Chnobel auf dem iPad · Abgleich der 13 Kriterien

Stand 27. Dezember 2026 · [App und Pakete b900d8e](https://github.com/mrdevn4ever-sys/learning-game-m/commit/b900d8e67b47b9da936e20d7f7a16aba03fd2cfc) · [Xcode-Diagnose](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52125861030)

**Keine Freigabe.** Die rechte Spalte nennt jeweils eine Bedingung, die für den Abschluss noch offen ist. Der verbindliche Umfang steht in [Abschnitt 21 des Masterprompts](../../MASTERPROMPT.md). Die Nummerierung entspricht diesem Abschnitt.

| Kriterium | Was vorliegt | Was offen ist |
|---|---|---|
| 1 · Unterricht | [390 verschiedene Lektionen](abgleich.md) in elf Bereichen, 120 Wege über beide Profile, 64 offene Anwendungen. | Für jede geforderte Kompetenzstufe beider Kantone Lernangebot, Wiederholung und selbstständige Anwendung unabhängig bestätigen. Der Vergleich in Richtung App → Register allein reicht dafür nicht. |
| 2 · Rückmeldungen | [Lernkompass](../../produkt/Packages/Sources/TaskEngine/Lernkompass.swift) unterscheidet Hilfen, Wahl und erneute Begegnung. Offene Aufgaben bieten Kriterien und Musterwege. | Jede tatsächlich sichtbare und hörbare Rückmeldung einschliesslich fehlender Hilfeangaben prüfen. Bei offenen Arbeiten erfolgt keine automatische fachliche Bewertung. |
| 3 · Unsicherheit | [Plättchenprobe](../../produkt/Packages/Tests/TaskEngineTests/LegeprobeTests.swift) trennt Ergebnis und gelegten Weg. Der Kompass behandelt unklare Zeitabstände gesondert. | Sämtliche Ausfall- und Unterbrechungspfade mit unabhängigen Erwartungswerten abgleichen. |
| 4 · Alle Pflichtprüfungen | 595 offene Swift-Tests in 40 Suites, 112 Werkzeugtests, 140 Swift-Dateien statisch geprüft. Beide SwiftPM-Berichte gegen das Inventar geprüft. | Alle Pflichtjobs für denselben Quellstand einschliesslich der [drei historischen Konflikte](../../steuerung/BLOCKER.md). Keine alte Prüfvorgabe wurde ersetzt. |
| 5 · Gegenproben | Auswahlvarianten, Hilfen, fremde Kennungen und falsche Voraussetzungen werden gezielt getestet. Acht verfälschte Kataloge wurden zurückgewiesen. | Für jede zentrale Aussage die positiven, negativen und unentscheidbaren Fälle mit den zwei getrennten Fehlerquoten unabhängig belegen. |
| 6 · Bildschirm | 45 Oberflächentests im gebundenen Inventar. Ein Beispiel prüft die sichtbare Korrektur von «Ist 7 eine gerade Zahl?» und das Entfernen der Antwort. | Unabhängige Gegenüberstellung mit Bildschirm und Ton. Gezielte Manipulationen müssen auffallen. |
| 7 · Handschrift | [Offene Strichprobe](../../steuerung/werkzeuge/lernreise/striche/README.md) mit 2’074 künstlichen Fällen. Von 288 Folgen wurden 266 vorgeschlagen und 22 offengelassen. | Verdeckte Gruppen, echte Gerätebedingungen und statistische Obergrenzen pro Prüfgruppe. Aus den künstlichen Fällen lässt sich keine Erkennungsquote für Kinder ableiten. |
| 8 · Zugang | Tasteneingabe, lesbare Hilfen, Vorlesefunktion und Alternativen zu Zeichnungen. | Fokus, grosse Schrift, Ton, Bedienungshilfen und Unterbrechungen für alle Wege am iPad. Die bisherige Laufzeitwarnung der Sprachprobe bleibt offen. |
| 9 · Daten | 276 synthetische Hefte aus ebc4019 eingelesen, verglichen, fortgesetzt und erneut gespeichert. [Profiltests](../../produkt/Packages/Tests/TaskEngineTests/ProfilverwaltungTests.swift) mit lokalen Testdaten. | [13 Prüfrunden auf dem iPad](geraetecheck.md), darunter Offline-Installation, Schlüsselbund, Neustart, fremde Profile, Wiederherstellung und Löschung. |
| 10 · Kinderbereich | [Datenfluss](../datenschutz/lernreise.md), [Herkunft](../rechteverzeichnis.md), Gerätecode und gesonderte Exportabfrage. | Unabhängige Prüfung von Rechten, Datenschutz und Kinderbereich. Wer den Gerätecode kennt, kann Erwachsenenfunktionen öffnen. |
| 11 · Unabhängige Prüfung | Historische Befunde bleiben im [Register](../red-team-register.md) erhalten. | Eine unabhängige Freigabe ohne offene hohe oder kritische Befunde für diesen Stand fehlt. |
| 12 · Aussagegrenzen | Im geschützten Reisebuch sind Tätigkeiten und Grenzen für 402 Einträge je Kanton hinterlegt. | Alle sichtbaren, gesprochenen und exportierten Texte mit den tatsächlich zulässigen Aussagen abgleichen. |
| 13 · TestFlight | Elf Prüfungen der Gerätewerkzeuge und 26 Prüfungen der TestFlight-Werkzeuge mit Testdaten bestanden. | Signiertes Archiv, passender Export, Apple-Verarbeitung und bestätigte interne Testbereitschaft. Keine Einladung, keine Verteilung. |

## Prüfumfang des Produktstands

Das beim Start der Diagnose gebundene Inventar enthält 595 Pakettests, 37 native Speichertests und 45 Oberflächentests. SHA-256 des kanonischen Inventars ist `60bdf2032c346eb67df4ea09ba5eee24a6ce9394ac4d8cfba63835b08a14132d`. Die 82 nativen Fälle gehören zur Apple-Diagnose. Sie sind in den 595 lokal bestandenen Fällen nicht enthalten. Für den aktuellen Lauf ist der verlinkte Status massgeblich.
