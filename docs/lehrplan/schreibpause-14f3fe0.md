# Den eigenen Text nach einer Pause wiederfinden

[App 14f3fe0](https://github.com/mrdevn4ever-sys/learning-game-m/commit/14f3fe01fd894e8797cc76efba1abe430dce0cf3) · [Prüfwerkzeuge 5d7fb58](https://github.com/mrdevn4ever-sys/learning-game-m/commit/5d7fb584966fe6354d579020164de0a0a6add028) · [Gerätecheck](geraetecheck.md) · [13 Kriterien](abnahme.md)

## Eine Aufgabe unterbrechen

In der Knacknuss mit den Häschen schreibt das Kind «Ich zeichne zwei Reihen.» Es kann das Schreibheft öffnen und dort als neue Fassung «Ich verbinde die Punkte paarweise.» ergänzen. Erst die Taste «Sichern» legt beide Fassungen im Bildprofil ab. Das Heft hat Platz für ein Blatt. Vor dem Ersetzen eines früheren Blatts fragt die App nach.

Eine Pause bewahrt die Aufgabe. Vor dem Verwerfen eines Entwurfs mit Text, Zeichnung oder zurückgenommenen Strichen kann das Kind zur Aufgabe zurückkehren. Nach dem Neustart öffnet es über «Im Schreibheft nachsehen» sein gesichertes Blatt und entscheidet, welche Fassung passt. Eine Übernahme ersetzt nur den Text. Bei vorhandenem Text ist eine weitere Bestätigung nötig. Ein freies Blatt ist keiner einzelnen Tagesaufgabe zugeordnet.

Das [Schreibheft](../../produkt/App/Chnobel/Views/SchreibheftView.swift) erlaubt die Übernahme ausschliesslich aus dem unveränderten Speicherstand. Die [Auswahl](../../produkt/Packages/Sources/TaskEngine/Hausblatt.swift) prüft Kanton, Klasse und Blattart. Die Ablage trennt die Bildprofile. Die [Datenbeschreibung](../datenschutz/lernreise.md) und die [offenen Geräteproben](geraetecheck.md) nennen die Grenzen dieses Schutzes.

## Zwei konkrete Lernhilfen

Bei den Werten 9, 40, 5, 8 und 7 ist 13,8 der Durchschnitt. In der sortierten Reihe 5, 7, 8, 9, 40 steht 8 in der Mitte. Bei der Eingabe des genauen Durchschnitts regt die Hilfe zum Sortieren an. Das gilt für sechs Medianaufgaben der 6. Klasse. Eine nahe Zahl genügt nicht. Das Antwortformat und die Wertung bleiben gleich.

«We’re ready» ist die Kurzform von «We are ready». Die Eingabe «Were ready» erhält eine Erklärung zum Unterschied zwischen «we’re» und «were». Bei «Je ai trouvé» wird das entfallende e erklärt. Insgesamt betreffen 13 Hinweise vier Wortkarten. Das Nachsehen und das Ausprobieren einer anderen Form ändern für sich den Wiederholungstermin nicht.

## Nachweise zum selben Produkt

[Linux-Prüfung](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52807841318/job/163461672221) · [Workflow-Commit](https://github.com/mrdevn4ever-sys/learning-game-m/commit/1c89d6ea66814d2b6f097fe41175202c9beda66b) · [Lokale Vorlage](../../steuerung/werkzeuge/lernreise/sammelprobe/vorlagen/lernheft-14f3fe0.yml)

Der [erste Linux-Auftrag](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52805549028/job/163453730982) für [daf099c](https://github.com/mrdevn4ever-sys/learning-game-m/commit/daf099cdb25cfdfdadd2b18cee11731b3fda4592) blieb rot. Swift meldete drei Befunde in zwei von 2’500 Tests. Die beiden Korrekturen betreffen ausschliesslich Testdateien.

- Beim Lesen des Hasenblatts war noch der Fuchs aktiv. Die Ablage hat den Zugriff erwartungsgemäss verweigert. Der Test verlangt jetzt die Sperre, wechselt das Profil ausdrücklich und prüft auch, dass sich das Fuchsblatt vom anderen Profil aus weder lesen noch löschen lässt. Zurück im Fuchsprofil muss der Text noch vorhanden sein.
- Die [Vorleseprüfung](../../produkt/Packages/Tests/TaskEngineTests/LesestueckTests.swift) zählte nach einer Textänderung 38 englische Beispielzitate statt 37. «A red ball» und «A blue bag» ersetzen ein einzelnes Beispiel. In Französisch sind es im Wissensteil 80 statt 79 Zitate und in den Beispielen 40 statt 38. Hinzu kamen «dix-sept», «Livres» und «crayons». Die drei betroffenen Felder werden nun zusätzlich nach Wortlaut und Reihenfolge geprüft. Die übrigen 13 Zählwerte und der Test der Modulfragen bleiben unverändert.

Für 14f3fe0 lief nach dem Vergleich mit 637 bisherigen Prüfzweigen ein gemeinsamer Linux-Auftrag. Er endete erfolgreich. Die beiden XML-Berichte wurden mit dem Inventar verglichen. Swift Testing meldete 2’500 bestandene Tests in 198 Testsuiten. Dazu kamen der Abgleich der 374 Teilhandlungen, 248 Sprachfragen mit 496 Hinweisen und 1’240 Gegenproben, die Startaufgabe und die erneute Bindung von Katalog und Textstellen. Die fachliche Richtigkeit aller Inhalte lässt sich damit nicht bestätigen. Im Textinventar bleiben 65’634 Textstellen für die unabhängige Prüfung offen.

| Prüfung | Befund |
| --- | --- |
| Bestand | 2’500 Pakettests, 57 SwiftData-Fälle, 266 UI-Fälle. Prüfsumme des Inventars in SHA-256 `6ef3f537b32eb145e24a4e7ca2a4d4ad3f66edd5f4ae62724b87c4a3c52ae1bb`. |
| Paketquellen | Je zwei neue Tests für [Blattkopien](../../produkt/Packages/Tests/TaskEngineTests/HausablageTests.swift), [Median](../../produkt/Packages/Tests/TaskEngineTests/AtelierhilfeTests.swift) und [Wortkarten](../../produkt/Packages/Tests/TaskEngineTests/WortvergleichTests.swift). |
| App | Die [Bedienprobe](../../produkt/App/ChnobelUITests/LernmaterialUITests.swift) für Wahl, Pause und Neustart prüft zusätzlich das Verwerfen und Zurückholen einer Fassung. Auf diesem Stand noch nicht unter iPadOS ausgeführt. |
| Lokale Prüfungen | 354 Inhalts- und Werkzeugtests, 138 Tests der iPad-Gruppen mit künstlichen Ergebnissen und 143 Tests zur Bündelung und Auswertung bestanden. Das sind keine Apple-Ausführungen. |
| Vorlagen | Ein Linux-Job mit zehn Shellprogrammen. Die inaktive iPad-Kombination umfasst 15 Jobs mit 63 Shellprogrammen. Sämtliche Shellprogramme bestanden die Syntaxkontrolle. Die Vorprüfung wies sowohl 2’494 Tests als auch das frühere Inventar mit ebenfalls 2’500 Tests ab. |

Vor dem [gemeinsamen Linux-Auftrag](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52807841318) wurden die früheren Diagnosezweige und die aktuellen Laufdaten abgeglichen. Die Vorprüfung erkannte eine Abweichung bei den Sprachtexten. Für den Vergleich zu [0ded108](https://github.com/mrdevn4ever-sys/learning-game-m/commit/0ded108af715d8fb2142596b277ff973ba96e698) prüft die Entwicklungsvorlage beide festen Dateistände sowie die drei geänderten Felder der beiden Einträge für Farbe und Menge. Die 48 Wortschatzkennungen, 219 Paare und 374 Teilhandlungen werden weiterhin geprüft. Frühere Prüfungen behalten ihr Ergebnis.

Der Stand [4ea08d6](https://github.com/mrdevn4ever-sys/learning-game-m/commit/4ea08d66d0b06f06746a4f697377a38396aea099) enthält die lokalen Werkzeuge. Die neue [lokale Vorprüfung](../../steuerung/werkzeuge/lernreise/sammelprobe/lesestimmen.py) verglich für 48 aktive Sprachlektionen je acht Felder. Sie erkannte die veraltete Vorgabe im ersten Produkt und bestätigte die korrigierte Fassung. Ein Tausch von Zitaten bei gleicher Anzahl fiel in den Gegenproben auf. Erfasst werden die Textstücke und ihre Zuordnung. Wie sie auf einem iPad klingen, bleibt zu prüfen.

## Die Meldung vom 29. Dezember

In der [Aufschlüsselung der 145 Fehlermeldungen](startbefund-d8ce758.md) gehört der [Auftrag aus der Mail](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52267923239/job/161637406466) zum Workflow-Commit e82529b. Getestet wurde [App 02cf1e1](https://github.com/mrdevn4ever-sys/learning-game-m/commit/02cf1e13a70e16a7919afd994b459e879ea9e05a). Die Paketprüfung bestand. Drei weitere Jobs wurden abgebrochen.

- Nach der Rückkehr von der Übung zur Antwortform fand der Test die freie Aufgabe «Der erste Laut» nicht. Die aktuelle [Bedienprobe](../../produkt/App/ChnobelUITests/LernmaterialUITests.swift) wählt ausdrücklich «Zur Themenliste» und wartet, bis die alte Rückmeldung geschlossen ist.
- Die zweite Probe fand die Zeichenfläche in der Hausaufgabe nicht innerhalb von acht Sekunden. Sie prüft jetzt zunächst die Erreichbarkeit der Zeichenfläche und dann deren Beschriftung.
- Die Prüfung der Lesetipps protokollierte Laufzeitwarnungen zur Priorität. Die beiden geänderten Bedienwege belegen keine Entwarnung für die Audioausgabe.

Die Änderungen der Proben sind im Quelltext sichtbar. Ob beide Wege auf dem neuen Stand zuverlässig funktionieren, muss die iPad-Ausführung zeigen.

## Der ältere iPad-Auftrag vom 30. Dezember

[iPad-Auftrag für 3a9e342](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52764742965/job/163314184757) · [Gebundene Intel-Vorlage](../../steuerung/werkzeuge/lernreise/ipadfolgen/vorlagen/geraet-3a9e342.yml) · [Auswertung](../../steuerung/werkzeuge/lernreise/sammelprobe/Laufstand.md)

Am 30. Dezember um 14.28 Uhr UTC war der Simulatorbuild erfolgreich. Um 15.58 Uhr endete der Sammelschritt mit neun Bedienproben mit einem Fehler. Danach gelangen die Prüfungen der Release-Einstellungen. GitHub meldete für den Auftrag um 17.43 Uhr einen Verbindungsverlust des Testrechners. Beim unsignierten Gerätebuild steht noch `in_progress`. Der Auftrag selbst ist beendet. Für den Gerätebuild und den anschliessenden Quellenvergleich gibt es keinen Abschlussbeleg.

Die Abfrage des Jobprotokolls ergab `404 BlobNotFound`. Es gab kein Ergebnisartefakt. Der Grund für den früheren Fehler im Sammelschritt und die Zahl betroffener Einzelproben bleiben offen. Die neue [Startvorlage](../../steuerung/werkzeuge/lernreise/ipadfolgen/vorlagen/start-14f3fe0.yml) kann nach vollständig ausgewerteten Proben einen einzigen Hinweis mit den betroffenen Positionen und festen Fehlerkategorien ausgeben. Die lokale Gegenprobe prüft alle neun Positionen, mehrere Fehler zugleich und das Verwerfen fremder Ausgabetexte. Eine zusätzliche Simulation mit künstlichen Prozessantworten ergab beim fehlerfreien Durchlauf keinen Hinweis. Bei fünf verschiedenen Fehlern erschien ein Hinweis mit genau fünf Positionen. Eine geänderte Quellenkennung verhinderte den Gesamtbericht. Dieser Hinweis ersetzt das vollständige Protokoll nicht.

## Grenzen der Aussage

Für 14f3fe0 fehlen die Ausführungen der 57 SwiftData- und 266 UI-Fälle auf der Apple-Plattform. Das [Integrationsveto](../../steuerung/BLOCKER.md) besteht fort. Die unabhängige Prüfung und die Verarbeitung eines signierten internen TestFlight-Builds dieses Stands sind nicht nachgewiesen. Niemand wurde eingeladen. Alle 13 Kriterien bleiben offen.
