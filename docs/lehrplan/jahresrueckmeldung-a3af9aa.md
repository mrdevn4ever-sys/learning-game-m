# Getrennte Testprofile und iPad-Fehler je Testfall

[Produkt a3af9aa](https://github.com/mrdevn4ever-sys/learning-game-m/commit/a3af9aa77acbf4d4545c7fb4367a96de6b8091ea) · [Werkzeuge](https://github.com/mrdevn4ever-sys/learning-game-m/commit/c85ca40a048283fba5f45be8a777ab6eeace3202) · [Testinventar](erhaltung-a3af9aa.json) · [Messwerte](jahresrueckmeldung-a3af9aa.json) · [13 Kriterien](abnahme.md)

Die [fünf Prüfungen des Lernkerns](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52708983730) und die [drei Prüfungen von Material und Werkzeugen](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52709772398) bestanden im ersten Versuch. Darin enthalten sind [2’350 Pakettests in 198 Testsammlungen](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52708983730/job/163126263052) und [132 Werkzeugtests](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52709772398/job/163128862604).

## Schutz des normalen Hefts

Die Testversion erkennt jetzt auch eine ganz fehlende Store-Option, wenn eine Testvorgabe übrig bleibt. Bei sieben Optionen mit je drei unvollständigen Aufrufen stoppte der Heftleser vor dem ersten Zugriff auf die Anwendungsdaten. In den 21 Gegenproben ausserhalb des Debug-Modus las er das reguläre künstliche Heft. Mit gültiger Kennung griff er 14 Mal auf den vorgesehenen Testordner zu. Die vorher und nachher gelesene Profildatei war bytegleich.

Im [Heftleser](https://github.com/mrdevn4ever-sys/learning-game-m/blob/a3af9aa77acbf4d4545c7fb4367a96de6b8091ea/produkt/Packages/Sources/TaskEngine/Profilverwaltung.swift) gilt die Sperre im Debug-Modus für Testvorgaben mit den Präfixen `--uitest-` und `--phase0-` sowie für `--phase0` und `--bildhilfe-ohne-stimme`. Der reine Start mit `--reiseheft` bleibt möglich. Eine lose UUID ersetzt das Paar aus `--uitest-store` und Kennung nicht. Der [Pakettest](https://github.com/mrdevn4ever-sys/learning-game-m/blob/a3af9aa77acbf4d4545c7fb4367a96de6b8091ea/produkt/Packages/Tests/TaskEngineTests/ProfilverwaltungTests.swift) überprüft die Reihenfolge der Zugriffe mit künstlichen Daten. Die [Bedienprobe](https://github.com/mrdevn4ever-sys/learning-game-m/blob/a3af9aa77acbf4d4545c7fb4367a96de6b8091ea/produkt/App/ChnobelUITests/LernreiseUITests.swift) enthält einen dritten Kaltstart, bei dem nur die Zeitvorgabe übrig geblieben ist. Die Ausführung auf dem iPad steht aus.

## Einzelfälle und GitHub-Läufe getrennt zählen

In acht ausgewerteten Gruppen des [älteren iPad-Laufs](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52589627008) für 3a5cb7c bestanden 21 von 192 Bedienfällen. Von 171 Fehlern endeten 152 beim Versuch, die Lernreise zu öffnen. Das ist die Stelle des Abbruchs. Die Ursache bleibt offen. Aus diesen Daten ergibt sich weder eine Betroffenheit echter Profile noch ein Zusammenhang mit der fehlenden Testkennung.

| Letzte belegte Stelle im älteren Stand | Fehler |
| --- | ---: |
| Lernreise öffnen, LernmaterialUITests.swift Zeilen 4222 und 5028 | 151 + 1 |
| Schreibstation öffnen, LernmaterialUITests.swift Zeile 1929 | 1 |
| Auf eine Schaltfläche warten, LernreiseUITests.swift Zeile 31 | 4 |
| Auf den Profilwechsel warten, ReiseheftUITests.swift Zeile 10 | 11 |
| Bericht, ReiseheftUITests.swift Zeile 48 | 1 |
| Lernreise und Heft bereit, ReiseheftUITests.swift Zeilen 598 und 621 | 1 + 1 |

Die [Auswertung des 29. Dezember](startbefund-d8ce758.md) zählt verschiedene GitHub-Läufe. Die 192 Bedienfälle oben gehören zu einem einzigen Lauf und werden dort nicht einzeln gezählt. Die Gruppen 2, 10 und 11 sind in dieser Stichprobe nicht enthalten.

| Gruppe und Protokoll | Begonnen | Bestanden | Fehlgeschlagen |
| --- | ---: | ---: | ---: |
| [folge1](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52589627008/job/163078719619) | 24 | 2 | 22 |
| [folge3](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52589627008/job/163078719678) | 24 | 3 | 21 |
| [folge4](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52589627008/job/163091499949) | 24 | 10 | 14 |
| [folge5](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52589627008/job/163088563282) | 24 | 0 | 24 |
| [folge6](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52589627008/job/163093615870) | 24 | 3 | 21 |
| [folge7](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52589627008/job/163109040961) | 24 | 2 | 22 |
| [folge8](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52589627008/job/163106781314) | 24 | 0 | 24 |
| [folge9](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52589627008/job/163109376713) | 24 | 1 | 23 |
| Gesamt | 192 | 21 | 171 |

Bei einer lokalen Nachbildung der protokollierten Testanfänge und Abschlüsse ordnete die Auswertung die 171 Fehlermeldungen den jeweiligen Fällen zu. Für die 21 bestandenen Fälle gab sie keinen Fehlerhinweis aus. Diese Nachbildung enthält weder die damaligen Startmarken noch einen neuen Gerätelauf.

## Was bei einem Abbruch erhalten bleibt

Bei einem Prozessfehler liest die Auswertung zusätzlich die Zusammenfassung und den Ergebnisbaum von Xcode, soweit vorhanden. Beide Abfragen sind zeitlich begrenzt. Sie trennt die Ergebnisse pro Fall und meldet fehlende, doppelte und fremde Einträge. Ein Fehler des Prozesses bleibt auch dann ein Fehler, wenn der Baum bestandene Fälle enthält. Daraus wird kein Freigabenachweis erzeugt.

Die [Auswertung der Startschritte](../../steuerung/werkzeuge/lernreise/ipadfolgen/startspur.py) ordnet bekannte Schritte nur dem aktiven Test zu. Für einen Test ohne solche Angaben bleibt der letzte Schritt unbekannt. Die [14 zusätzlichen Werkzeugtests](../../steuerung/werkzeuge/lernreise/ipadfolgen/test_startspur.py) prüfen unter anderem einen Abbruch mit Status 65, die letzte unvollständige Zeile, einen Stillstand und die Abgrenzung zu Angaben aus dem vorherigen Fall.

Der [lokale Vorlagencheck](../../steuerung/werkzeuge/lernreise/sammelprobe/README.md) wies drei erneute Einreichungen und drei Versuche mit geändertem Namen zurück. Die [iPad-Vorlage](../../steuerung/werkzeuge/lernreise/sammelprobe/iPad.md) blieb bei offenen Aufträgen ebenfalls gesperrt. In allen sieben Gegenproben entstanden null Ausgabebytes. Das Werkzeug prüft vor dem Erzeugen der Vorlage. Es ändert keine GitHub-Einstellungen.

## Lerninhalte und Abnahme

Bei [64 Jahresaufträgen mit 124 Kombinationen von Aufgabe und Kanton](jahresbelege-a3af9aa.json) ergaben die beiden geprüften Aussagen zur bestätigten Wahl in 5’952 Berichtszuständen keine falsche Meldung und keine Auslassung. Die 1’488 gesonderten Zeitverläufe umfassen frühe, fällige und zeitlich ungeklärte Rückblicke. Diese Tests beurteilen keine Lernwirkung.

Für a3af9aa stehen 54 native Speicherfälle und 264 Bedienfälle auf der Apple-Plattform aus. Um 08:14:20 UTC waren 4 ältere iPad-Aufträge offen. Für diesen Stand wurde kein weiterer eingereiht. Die unabhängige Prüfung und getrennte Zuständigkeiten sind offen. Der Zugriff für Signierung und Upload zu App Store Connect ist nicht nachgewiesen. Ein verarbeiteter interner TestFlight-Build fehlt. Die vier Pflichtprüfungen des Hauptzweigs sind unverändert.
