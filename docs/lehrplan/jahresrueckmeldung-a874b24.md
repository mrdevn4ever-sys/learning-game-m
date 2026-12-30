# Eingaben klären und an einem anderen Beispiel üben

[Produkt a874b24](https://github.com/mrdevn4ever-sys/learning-game-m/commit/a874b24a480240c66e7642f5851dc43c31ca9e4a) · [Prüfwerkzeuge](https://github.com/mrdevn4ever-sys/learning-game-m/commit/b53101075968da10a63438b9973ec42ae77387e6) · [Messwerte](jahresrueckmeldung-a874b24.json) · [13 Kriterien](abnahme.md)

Die [acht Linux-Prüfungen](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52740670981) liefen einmal gemeinsam. [2’399 Pakettests in 198 Sammlungen](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52740670981/job/163232834987) und [132 Werkzeugtests](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52740670981/job/163232835070) bestanden. Die technische Prüfung kann keine unabhängige Beurteilung der Lerneignung ersetzen.

## Korrektur einer Kurzantwort

Nach einer erkannten, aber abweichenden Kurzantwort kann das Kind angeben, dass es etwas anderes eingeben wollte. Dann steht vor der Korrektur eine freiwillige Übung mit einem anderen Beispiel bereit. Die ursprüngliche Antwort bleibt erhalten. Erst die Anfrage zählt als Hilfe. Bei einer offenen Zusatzfrage ist der Wechsel gesperrt.

Der [Versuch zur Antwortform](https://github.com/mrdevn4ever-sys/learning-game-m/blob/a874b24a480240c66e7642f5851dc43c31ca9e4a/produkt/Packages/Tests/TaskEngineTests/FormuebungTests.swift) vergleicht für 285 Zuordnungen in Luzern und Bern die vier möglichen Selbstangaben. In 570 Korrekturen mit und ohne Zusatzübung blieben die erste Abgabe und die Hilfe getrennt. Der Test prüft die Fälligkeit eine Sekunde vor und genau nach einem Tag sowie zweimal das erneute Laden. Eine konkrete Abweichung bei einer Rückfrage hat Vorrang vor der Selbstangabe. Die Begründung des Kindes allein beweist keinen Tippfehler.

## Apostroph und Satzzeichen

Bei «Hello, I’m Bo.» gilt auch das gerade Hochkomma innerhalb des Wortes. Bei «Comment tu t’appelles ?» darf zusätzlich der Abstand vor dem Fragezeichen fehlen. Die Eingabe «Comment ca va?» bleibt wegen der fehlenden Cedille offen. Die [Prüfung der Zielwege](https://github.com/mrdevn4ever-sys/learning-game-m/blob/a874b24a480240c66e7642f5851dc43c31ca9e4a/produkt/Packages/Tests/TaskEngineTests/ZielwegTests.swift) deckt beide vorgegebenen Antwortseiten von 588 Aufgaben und 441 Zusatzfragen ab. Zu den 2’058 ursprünglichen Schreibweisen kommen 14 Varianten für Hauptfragen und sechs für Zusatzfragen. Das gilt jeweils auch für die vorgesehene unpassende Antwort. Kollidieren beide Schreibweisen, erfolgt keine automatische Zuordnung.

## Bruch oder Division

«3 200/400» kann drei Ganze und ein Halb oder die Division von 3’200 durch 400 bedeuten. Die Zahlenhilfe rechnet erst nach einer eindeutigen Eingabe. Mit «3’200/400» oder «3 200 ÷ 400» ergibt sich 8 Rest 0. «3 + 1/2» ergibt 3,5. Der [Test](https://github.com/mrdevn4ever-sys/learning-game-m/blob/a874b24a480240c66e7642f5851dc43c31ca9e4a/produkt/Packages/Tests/TaskEngineTests/LernsucheTests.swift) prüft 32 mehrdeutige Formen, 32 eindeutige Divisionen und acht Schreibweisen mit Hochkomma. Der Abstand direkt am Bruchstrich bleibt möglich. Bei der Zahlenhilfe sind die Eingabe, das Vorlesen und der Wechsel zur Bruchwerkstatt noch am iPad zu prüfen.

## Schutz vor mehrfachen Prüfungen

Für die [gemeinsame Prüfung](../../steuerung/werkzeuge/lernreise/sammelprobe/README.md) wurden die 214 Testdateien des vorangehenden Produkts über ihre Git-Objekte geprüft. Eine lokale Vorabschätzung der Definitionen ergab denselben Inventarwert wie beim letzten GitHub-Lauf. 2’712 bisherige Definitionen blieben erhalten, fünf kamen hinzu. Die Projektprüfung hat den neuen Inventarwert aus der Swift-Grammatik auf GitHub erneut ermittelt. Der [Bereichsabgleich](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52740670981/job/163232835304) und die unabhängig berechneten [Erhaltungsdaten](erhaltung-a874b24.json) stimmen byteweise überein. Der [lokale Abgleich](../../steuerung/werkzeuge/lernreise/sammelprobe/bestand.py) erkennt auch abweichende Definitionen bei gleicher Anzahl. Der unveränderte Ablauf bestand diesen Abgleich. Sieben veränderte Eingaben wurden ohne Ergebnisausgabe abgewiesen. Alle 67 lokalen Werkzeugtests bestanden.

Bei der Vorprüfung wurden die Zweige, die Workflowdateien und die zugehörigen GitHub-Läufe der 176 bisherigen iPad-Diagnosen verglichen. Alle 59 Shellschritte der gemeinsamen Vorlage wurden auf Syntax geprüft. Erst ein erfolgreicher Gerätebau und neun erfolgreiche Einstiegsproben erlauben die elf Gruppen. Eine fehlende Zuteilung belegt keinen Test.

## Start des Reisehefts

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

Im ersten Test der Startprobe startet die App nach einer Profiländerung erneut. Eine Bereitschaftsmeldung des ersten Prozesses belegt den zweiten Start noch nicht. Bei einer Zeitüberschreitung sind daher die letzte erfolgreiche Prüfung, die gemeldete Zeile und der jeweilige App-Start zusammen zu lesen.

Für a874b24 wurde [ein gemeinsamer iPad-Auftrag](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52741800395) angelegt. Am 30. Dezember um 11:37:04 UTC lag noch kein vollständiges Ergebnis vor. Die getrennten Start- und Gruppenpläne wurden nicht zusätzlich eingereicht.

## Offene Nachweise

Am 30. Dezember um 11:30:04 UTC war die iPad-Warteschlange vor der Einreichung leer. Die [2’069 Mac-Pakettests](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52614751983/job/163154798419) gehören zum älteren Stand 378f42d. Für a874b24 steht der Nachweis aller 54 nativen Speicherfälle und 264 Bedienfälle noch aus. Entwicklung und unabhängiger Prüfbereich teilen einen Schreibzugang. Signierung und Zugriff auf App Store Connect sind unbestätigt. Die unabhängigen Abnahmen und ein von Apple verarbeiteter signierter interner TestFlight-Build fehlen. Die vier Pflichtprüfungen des Hauptzweigs gelten weiterhin.
