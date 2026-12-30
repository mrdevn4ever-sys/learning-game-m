# Wiederholung nach der Eingabeübung und beim Fachwechsel

[Produkt 115e2a7](https://github.com/mrdevn4ever-sys/learning-game-m/commit/115e2a784cbeb16f86d7b022676115c851432b4b) · [Prüfwerkzeuge](https://github.com/mrdevn4ever-sys/learning-game-m/commit/cdc05af55baff5c34c3033f62347d6038f775a23) · [Messwerte](jahresrueckmeldung-115e2a7.json) · [13 Kriterien](abnahme.md)

Die [acht Linux-Prüfungen](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52744165164) liefen einmal gemeinsam. [2’401 Pakettests in 198 Sammlungen](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52744165164/job/163244596351) und [132 Werkzeugtests](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52744165164/job/163244596141) bestanden. Die technische Prüfung kann keine unabhängige Beurteilung der Lerneignung ersetzen.

## Zwei Termine nach der Eingabeübung

Wer vor der Antwort eine Eingabeübung angefordert hat, kann die Antwort erst abgeben und später selbst vergleichen. Der alte Hinweis nannte die Abgabe als Beginn der Wartezeit für die andere Aufgabe. Massgeblich ist der Abschluss des Versuchs. Die Kurzaufgabe kann einen eigenen früheren Termin haben. Die App erklärt den Unterschied nur bei getrennten, gültigen Terminen.

In einem der [sechs geprüften Verläufe](https://github.com/mrdevn4ever-sys/learning-game-m/blob/115e2a784cbeb16f86d7b022676115c851432b4b/produkt/Packages/Tests/TaskEngineTests/FormheftTests.swift) erfolgte die erste Abgabe bei Sekunde 100, die nächste bei 160 und der Selbstvergleich bei 200. Die Kurzaufgabe war bei Sekunde 86’500 fällig, die andere Aufgabe bei 86’600. Zwei der sechs Verläufe hatten getrennte Termine. Der Test prüft den Wortlaut, den Wechsel nach Bern und zurück nach Luzern sowie neue Versuche vor und ab der Frist.

## Fächer und Uhrzeit

In der Themenwahl bleibt der nächste Termin im gewählten Fach sichtbar. Für den Zähler der anderen Fächer zählt auch der früheste Termin ausserhalb dieser Auswahl. Das [Datenmodell](https://github.com/mrdevn4ever-sys/learning-game-m/blob/115e2a784cbeb16f86d7b022676115c851432b4b/produkt/Packages/Sources/TaskEngine/Tagesidee.swift) trennt beide Zeitpunkte. Die [Ansicht](https://github.com/mrdevn4ever-sys/learning-game-m/blob/115e2a784cbeb16f86d7b022676115c851432b4b/produkt/App/Chnobel/Views/LernkompassView.swift) plant die Neuberechnung für diesen Zeitpunkt. Bei Rückkehr in die App und einer gemeldeten Uhränderung berechnet sie erneut.

Die [Prüfung mit Mathematik und Deutsch](https://github.com/mrdevn4ever-sys/learning-game-m/blob/115e2a784cbeb16f86d7b022676115c851432b4b/produkt/Packages/Tests/TaskEngineTests/TagesfristTests.swift) verwendet drei nahe Termine. Vier Verläufe mit jeweils sechs Zeitpunkten und acht Filterkombinationen ergaben 192 Vergleiche. Hinzu kamen 128 Vergleiche bei ungültiger Uhrzeit und acht bei Uhrverlust nach einer gültigen Auswahl. Die Tests belegen die Auswahl der Zeiten. Ob die sichtbare Anzeige und die Sprachausgabe zum richtigen Zeitpunkt wechseln, muss am Gerät geprüft werden. Im Rückblick des Tagesziels fehlt in dieser Fassung noch die sekundengenaue Anzeige.

## Ein gemeinsamer Prüflauf

Für die [gemeinsame Prüfung](../../steuerung/werkzeuge/lernreise/sammelprobe/README.md) wurden die 214 Testdateien des vorangehenden Produkts über ihre Git-Objekte geprüft. Die lokale Ermittlung des Testbestands der Vorversion bestätigte den früheren Inventarwert. 2’717 bisherige Definitionen blieben erhalten, zwei kamen hinzu. Die Projektprüfung hat den neuen Inventarwert aus der Swift-Grammatik auf GitHub erneut ermittelt. Der [Bereichsabgleich](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52744165164/job/163244596313) und die unabhängig berechneten [Erhaltungsdaten](erhaltung-115e2a7.json) stimmen byteweise überein. Der [lokale Abgleich](../../steuerung/werkzeuge/lernreise/sammelprobe/bestand.py) erkennt auch abweichende Definitionen bei gleicher Anzahl. Der unveränderte Ablauf bestand diesen Abgleich. Sieben veränderte Eingaben wurden ohne Ergebnisausgabe abgewiesen. Die 67 lokalen Werkzeugtests vor der zusätzlichen Mac-Sperre bestanden.

## Abbruch vor dem ersten Test der Vorversion

Für a874b24 nahm kein von GitHub bereitgestellter Mac den [Paketauftrag](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52741800395/job/163236592466) an. GitHub brach ihn nach 15 Minuten und einer Sekunde ohne einen ausgeführten Schritt ab. Die [Laufseite](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52741800395) meldet ausserdem einen internen Serverfehler und weist auf längere Wartezeiten wegen begrenzter Kapazität bei macOS auf ARM64 hin. Einstieg, elf Gruppen und Zusammenführung wurden übersprungen. Der Abbruch erlaubt keine Aussage darüber, ob die App auf dem iPad startet.

Die iPad-Konsole prüft nach dem Abbruch auch bei geändertem Produkt und leerer Warteschlange, ob GitHub seither einem anderen erfolgreichen Auftrag des Projekts einen passenden Mac zugeteilt hat. Mit den 13 Mac-Jobs der Vorversion allein und mit einem zusätzlichen, älteren erfolgreichen Paketauftrag blieben alle 17 hinterlegten Produktstände gesperrt. Keine der 34 Prüfungen erzeugte eine Workflow-Datei. Die 76 lokalen Werkzeugtests einschliesslich der künstlichen Gegenproben bestanden. Die Aktualität der zugelieferten Joblisten muss separat geprüft werden. Direkte Starts auf GitHub liegen ausserhalb dieses Schutzes.

## Der Lauf mit der Eingabeübung vom 28. Dezember

Der [Lauf für e82529b](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52267923239) startete am 28. Dezember um 10.38 Uhr Schweizer Zeit. Erst am 29. um 19.50 Uhr kam das Gesamtergebnis. Die Paketprüfung bestand. Im [ausgeführten iPad-Auftrag](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52267923239/job/161637406466) schlugen zwei Erwartungen fehl. Beim Eingabeversuch war das gesuchte Element zur Deutsch-Hausaufgabe nicht erreichbar. Auch die Probe zum freien Zeichnen scheiterte. Der Einzelbefund meldete nochmals den ersten Fall. Bei der Prüfung der Lesetipps gab es Warnungen wegen unterschiedlicher Thread-Prioritäten. Drei weitere Aufträge endeten ohne Rechner und ohne Prüfschritte. Dieser Lauf ist in der [Auswertung der 145 Meldungen](startbefund-d8ce758.md) enthalten.

## Früherer Fehler beim Öffnen des Reisehefts

Der [ältere iPad-Lauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52614751983) für 378f42d ist abgeschlossen. Sieben Gruppen meldeten 158 Bedienfälle. Alle 141 Fälle mit Reiseheft scheiterten, die 17 Fälle mit anderen Startansichten bestanden. 126 Fehlerstellen nennen das Öffnen der Lernreise, zehn die Profiltaste, vier die gemeinsame Tastenprüfung und eine die Startbereitschaft. Die Gruppen 3, 7, 8 und 11 erhielten keinen Rechner. Die [Auswertung](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52614751983/job/163232678040) lehnte den unvollständigen Versuch ab. Diese Einteilung belegt keine gemeinsame technische Ursache.

| Gruppe | Geprüft | Bestanden | Fehlgeschlagen |
| --- | ---: | ---: | ---: |
| [1](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52614751983/job/163169412794) | 24 | 2 | 22 |
| [10](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52614751983/job/163214259717) | 14 | 0 | 14 |
| [2](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52614751983/job/163169412704) | 24 | 1 | 23 |
| [4](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52614751983/job/163189702991) | 24 | 10 | 14 |
| [5](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52614751983/job/163186764136) | 24 | 0 | 24 |
| [6](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52614751983/job/163177521723) | 24 | 3 | 21 |
| [9](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52614751983/job/163199520880) | 24 | 1 | 23 |

## Offene Nachweise

Bei der Abfrage am 30. Dezember um 11:52:48 UTC war kein weiterer iPad-Lauf offen. Für 115e2a7 steht die Prüfung am Mac mit 54 nativen Speicherfällen und 264 Bedienfällen aus. Entwicklung und unabhängiger Prüfbereich haben einen gemeinsamen Schreibzugang. Die unabhängigen Prüfungen, eine bestätigte Signiermöglichkeit, der bestätigte Zugriff auf App Store Connect und der von Apple verarbeitete interne TestFlight-Build fehlen. Die vier Pflichtprüfungen des Hauptzweigs bleiben bestehen.
