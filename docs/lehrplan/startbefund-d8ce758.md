# Warum Chnobel am 29. Dezember so viele Fehler meldete

**145 verschiedene GitHub-Läufe** endeten am 29. Dezember 2026 nach Schweizer Zeit mit einem Fehler. 112 starteten an diesem Tag, 33 schon am 28. Dezember. Jeder lief auf einem eigenen Diagnosezweig. Viele Zwischenstände wurden separat gestartet, obwohl dieselbe Prüfung bereits fehlgeschlagen war. Das hat die Anzahl Meldungen erhöht.

[Alle 145 Läufe mit Startzeit, Abschlusszeit und GitHub-Beleg](laeufe-2026-12-29.json) · [Prüfung des damaligen Produkts](lernwegwechsel-d8ce758.md) · [13 Kriterien](abnahme.md)

## Was die Läufe ausgelöst hat

Der Abgleich der GitHub-Felder `event`, `run_attempt`, `head_branch` und `head_sha` zeigt 145 Push-Ereignisse auf 145 verschiedenen Diagnosezweigen. Jeder Lauf hat die Versuchsnummer 1 und einen anderen Workflow-Commit. Alle verwendeten `.github/workflows/geraeteprobe.yml`. Die Commit-Kennung bezeichnet die Workflow-Datei und ihren Quellbaum. Mehrere Abläufe können dieselbe App-Version prüfen.

Die vielen Meldungen entstanden durch die einzelnen Starts. Als die [erste Abweichung am alten App-Baum](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52403669084) feststand, waren die übrigen 83 Läufe mit demselben Befund noch gar nicht gestartet. Diese Wiederholungen hätten sich durch einen Vergleich der Prüfvoraussetzungen vor dem nächsten Start vermeiden lassen.

Der [Lauf zur Eingabeübung](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52267923239) zum Commit `e82529b` begann am 28. Dezember um 10.38 Uhr Schweizer Zeit. GitHub aktualisierte ihn abschliessend am 29. Dezember um 19.50 Uhr. Er zählt zur iPad-Gruppe.

Die Anzahl der Meldungen im Postfach lässt sich aus den Laufdaten allein nicht bestimmen.

## Start und Ergebnis fallen teils auf verschiedene Tage

Am 29. Dezember starteten 377 Läufe auf 377 verschiedenen Prüfzweigen. In der Abfrage am 30. Dezember waren davon 217 erfolgreich, 38 abgebrochen und 122 fehlgeschlagen. Die beiden Zählungen haben 112 Läufe gemeinsam. Die [zehn erst am Folgetag abgeschlossenen iPad-Läufe](laeufe-2026-12-29.json) stehen unter `nachStartdatum`.

| Auswahl der Fehlerläufe in Schweizer Zeit | Ergebnis am 29. | Ergebnis am 30. | Gesamt |
| --- | ---: | ---: | ---: |
| Start am 29. Dezember | 112 | 10 | 122 |
| Start am 28. Dezember, Ergebnis am 29. | 33 | – | 33 |

Die 145 am 29. Dezember erfassten Fehler ergeben sich aus der ersten Zahlenspalte. Für den Starttag gilt `created_at`, für die zeitliche Zuordnung des abgeschlossenen Laufs `updated_at`. Weder die Anzahl der Testfälle noch die Anzahl der betroffenen App-Funktionen lässt sich durch Zählen der Workflow-Läufe bestimmen.

## Gruppen nach Starttag

| Gemeldete Prüfung | Start am 28. | Start am 29. | Summe |
| --- | ---: | ---: | ---: |
| Historischer App-Baum und Beschreibung der Änderungen | 1 | 83 | 84 |
| iPad und macOS | 32 | 6 | 38 |
| Ablauf und Hilfsprogramme zur Prüfung | 0 | 8 | 8 |
| Sollbestand an Dateien und Tests | 0 | 7 | 7 |
| Inhaltsproben und Übersichten | 0 | 5 | 5 |
| Swift-Pakete und Tonprobe | 0 | 3 | 3 |
| **Alle** | **33** | **112** | **145** |

Die Auswahl verwendet die letzte Aktualisierung abgeschlossener Fehlerläufe zwischen dem 28. Dezember um 23 Uhr UTC einschliesslich und dem 29. Dezember um 23 Uhr UTC ausschliesslich. Die Zeitstempel in der Datei stehen in UTC. Jeder Lauf zählt einmal. Für mehrere betroffene Jobs sind die zusätzlichen Befunde beim jeweiligen Lauf aufgeführt, soweit sie in der Nachprüfung erfasst wurden.

## Weshalb der gleiche Fehler wiederkam

Im [ersten Beispiel](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52403669084/job/162098212664) unterscheiden sich die aktuellen App-Dateien vom eingefrorenen Ausgangsstand. Zwei Prüfungen des App-Baums und die Prüfung der Änderungsbeschreibung schlagen gemeinsam fehl. Von diesem Muster waren [80 Läufe](lernwegwechsel-d8ce758.json) bereits zusammen erfasst. Beim Abgleich der übrigen 27 Linux-Läufe ergaben sich vier weitere Treffer. Beim [ersten der vier weiteren Läufe](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52429440982/job/162184994178) weicht ausserdem die Sollmenge ab. [Lauf 2](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52509767938/job/162452302964) und [Lauf 3](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52510293673/job/162454093370) haben auch eine fehlgeschlagene statische Prüfung. [Lauf 4](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52579184786/job/162691296024) zeigt die gleichen drei Abweichungen. Bei der Zuordnung hat dieser gemeinsame Befund Vorrang. Der historische Vergleich und die Integrationssperre bleiben bestehen.

Weitere Beispiele sind [falsche Swift-Argumentnamen](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52606066366/job/162783983627), [elf Beanstandungen in einem einzigen Test](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52606590123/job/162785767761) sowie die Erwartung von [898 statt 900](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52621810029/job/162837959830) und [900 statt 904](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52627544905/job/162857402618) in zwei Prüfungen der Aufgabenansicht. Aus einer abweichenden Anzahl allein lässt sich keine fachliche Beurteilung ableiten.

Bei den 38 iPad-Läufen enthalten 33 mindestens einen fehlgeschlagenen Schritt. Vier blieben ohne Runner und Schritte. [Ein weiterer](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52221957826) lieferte nur Teilergebnisse. Die iPad-Gruppe umfasst auch Erstellen der App, Einrichten des Simulators und Prüfen von Ergebnissen.

## Was die zwei älteren iPad-Gruppen zeigen

Am 30. Dezember liefen in einem [weiteren Auftrag](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52589627008) zwei Gruppen für [3a5cb7c](https://github.com/mrdevn4ever-sys/learning-game-m/commit/3a5cb7c2f0098e51622f3a7fc97429d29873291a). Dieser Auftrag gehört nicht zu den 145 abgeschlossenen Läufen. Die folgende Auswahl enthält nur die 48 vollständig protokollierten UI-Fälle aus [Teil 1](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52589627008/job/163078719619) und [Teil 3](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52589627008/job/163078719678). Fünf bestanden, 43 scheiterten. Beide Teile endeten mit Xcode-Status 65. [Teil 2](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52589627008/job/163078719653) blieb ohne Runner und ohne ausgeführte Schritte.

| Letzte gemeldete Prüfstelle | Teil 1 | Teil 3 | Aussage |
| --- | ---: | ---: | --- |
| [Gemeinsamer Start](https://github.com/mrdevn4ever-sys/learning-game-m/blob/3a5cb7c2f0098e51622f3a7fc97429d29873291a/produkt/App/ChnobelUITests/LernmaterialUITests.swift#L4222) | 19 | 18 | Das Antippen der Lernreise scheitert. |
| [Start ohne Texterkennung](https://github.com/mrdevn4ever-sys/learning-game-m/blob/3a5cb7c2f0098e51622f3a7fc97429d29873291a/produkt/App/ChnobelUITests/LernmaterialUITests.swift#L5028) | 1 | 0 | Derselbe Aufruf in einer gesonderten Probe. |
| [Profil](https://github.com/mrdevn4ever-sys/learning-game-m/blob/3a5cb7c2f0098e51622f3a7fc97429d29873291a/produkt/App/ChnobelUITests/ReiseheftUITests.swift#L10) | 1 | 0 | Die Profiltaste erscheint nicht innerhalb von 20 Sekunden. |
| [Startmessung](https://github.com/mrdevn4ever-sys/learning-game-m/blob/3a5cb7c2f0098e51622f3a7fc97429d29873291a/produkt/App/ChnobelUITests/ReiseheftUITests.swift#L598) | 0 | 1 | Mindestens eine Bedingung für Bedienbarkeit und Vordergrund fehlt. |
| [Allgemeiner Tastenhelfer](https://github.com/mrdevn4ever-sys/learning-game-m/blob/3a5cb7c2f0098e51622f3a7fc97429d29873291a/produkt/App/ChnobelUITests/LernreiseUITests.swift#L31) | 1 | 2 | Die betroffene Taste ist im Protokoll nicht angegeben. |
| Bestanden | 2 | 3 | Nur für diese Methoden auf 3a5cb7c. |

In 38 Fällen meldet Xcode unmittelbar den Aufruf zum Öffnen der Lernreise. Die Stelle allein unterscheidet weder eine fehlende Taste noch ein verdecktes Fenster oder einen langsamen Start. Eine falsche Lösung der nachfolgenden Aufgabe ist dadurch nicht belegt.

## Was sich am Produkt geändert hat

Bei [d8ce758](https://github.com/mrdevn4ever-sys/learning-game-m/commit/d8ce7580691f3d5f31d9c05a2ab85ca6ffeb0881) baut die [Startansicht](https://github.com/mrdevn4ever-sys/learning-game-m/blob/d8ce7580691f3d5f31d9c05a2ab85ca6ffeb0881/produkt/App/Chnobel/Views/ReiseheftView.swift#L170) ihre Navigation erst bei aktiver Szene auf. Die [Lernreise](https://github.com/mrdevn4ever-sys/learning-game-m/blob/d8ce7580691f3d5f31d9c05a2ab85ca6ffeb0881/produkt/App/Chnobel/Views/ReiseheftView.swift#L328) steht vor dem Panorama und besitzt eine durchgehende Trefferfläche. Die [gemeinsame Startprüfung](https://github.com/mrdevn4ever-sys/learning-game-m/blob/d8ce7580691f3d5f31d9c05a2ab85ca6ffeb0881/produkt/App/ChnobelUITests/LernreiseUITests.swift#L403) trennt Vordergrund, Profil und direkt antippbaren Einstieg. Die [Sonderprobe ohne Erkennung](https://github.com/mrdevn4ever-sys/learning-game-m/blob/d8ce7580691f3d5f31d9c05a2ab85ca6ffeb0881/produkt/App/ChnobelUITests/LernmaterialUITests.swift#L5979) verwendet weiterhin den allgemeinen Tipphelfer.

Der [Quellvergleich und die 48 Fallnamen](startbefund-d8ce758.json) zeigen 294 frühere und 318 heutige Methoden. 273 sind im Methodenquelltext gleich, 21 wurden geändert und 24 UI-Methoden kamen hinzu. Kein früherer Name fehlt. Auch 45 der 48 betrachteten Methoden haben denselben Quelltext. Andere Hilfsfunktionen oder eine geänderte App können das Ergebnis beeinflussen.

Auf dem [Zwischenstand 8429028](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52689489886/job/163062571400) bestanden neun gezielte iPad-Proben, darunter beide im [ursprünglich gemeldeten Lauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52267923239/job/161637406466) fehlgeschlagenen Eingabeproben. Auf d8ce758 bestanden [fünf Linux-Jobs](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52698642413) und [drei weitere](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52698872073). Zu den Ergebnissen gehören 2’343 Pakettests. Für die Apple-Prüfung des aktuellen Produkts wird keiner der älteren iPad-Fälle angerechnet.

## Weniger Wiederholungen

Die lokale Vorlage führt die bisher getrennten Start- und Gesamtprüfungen in einem Diagnosezweig zusammen. Erst nach Paketprüfung und neun erfolgreichen Startproben können die elf vollständigen Gruppen anlaufen. Zum Bestehen der Gesamtprüfung gehören weiterhin alle 54 Speicher- und 264 UI-Identitäten. Der Schlussvergleich bleibt bei einem Fehler innerhalb der ausgeführten Gruppen aktiv. Frühere Aufträge werden nicht verändert.

20 lokale Werkzeugtests bestanden, davon neun neue für die iPad-Zusammenführung. Alle 59 Shellprogramme bestanden die Syntaxprüfung. Mit 176 bekannten iPad-Zweigen und den offenen Aufträgen blieb die Ausgabe leer. Die Vorlage wurde nicht als aktiver Workflow installiert.

Um 07:15:52 UTC waren noch 5 ältere iPad-Aufträge offen. Der [neue Ablauf](../../steuerung/werkzeuge/lernreise/sammelprobe/iPad.md) wurde lokal geprüft. Für d8ce758 wurde kein Apple-Lauf gestartet. Alle 318 Apple-Tests, die unabhängige Prüfung mit getrennten Berechtigungen und der von Apple verarbeitete signierte interne TestFlight-Build für diesen Stand bleiben offen. Ein [weiterer älterer Auftrag](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52690418829/job/163086787906) ist als fehlgeschlagen verzeichnet. Der einzige Job wurde ohne zugeteilten Runner und ohne ausgeführte Schritte abgebrochen. Der konkrete Grund ist aus den Jobdaten nicht ersichtlich.
