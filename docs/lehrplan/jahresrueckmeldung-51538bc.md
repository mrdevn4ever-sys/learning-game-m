# Antworten im Tagesvorschlag und der Start ins Reiseheft

[Produkt 51538bc](https://github.com/mrdevn4ever-sys/learning-game-m/commit/51538bc9b1337143e885f8f3379b1afb3d393b9d) · [Prüfwerkzeuge](https://github.com/mrdevn4ever-sys/learning-game-m/commit/d53a0a5cf566ae1571667c4ddfc0cb055e5cdaab) · [Messwerte](jahresrueckmeldung-51538bc.json) · [13 Kriterien](abnahme.md)

Die [fünf Prüfungen des Lernkerns](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52730926701) und die [drei Prüfungen von Material und Werkzeugen](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52731193585) bestanden für den korrigierten Stand. Darin enthalten sind [2’378 Pakettests in 198 Testsammlungen](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52730926701/job/163199989423) und [132 Werkzeugtests](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52731193585/job/163200916508).

## Lernen im eigenen Profil

Die Übungsansicht schreibt Antworten im aktuellen Format. Der Tagesvorschlag berücksichtigte an dieser Stelle bisher nur das ältere Format. Jetzt fliessen beide ein. Wer einen Tipp brauchte, erhält einen leichteren Einstieg. Wer ohne Hilfe richtig antwortete, kann eine Knacknuss versuchen. Eine unsichere Selbsteinschätzung oder eine abweichende Zusatzantwort kann den Vorschlag ändern.

Für die [Prüfung des Tagesvorschlags](https://github.com/mrdevn4ever-sys/learning-game-m/blob/51538bc9b1337143e885f8f3379b1afb3d393b9d/produkt/Packages/Tests/TaskEngineTests/TagesfolgeTests.swift) wurden die drei Bildprofile in Luzern und Bern verwendet. Die sechs Abläufe deckten richtige Antworten mit und ohne Tipp sowie eine abweichende Eingabe ab. Die zwei Einschätzungen und zwei bestätigten Zusatzantworten veränderten den jeweiligen Vorschlag. Das blosse Öffnen der Zusatzfrage mit einem Tipp liess ihn bestehen. Nach einer weiteren Übung im anderen Kanton mit demselben Zeitstempel wurden der ursprüngliche Vorschlag und der Bericht erneut aus dem gespeicherten Heft geprüft.

## Laden und Wiederaufnahme

Die App meldet, ob der Speicherort nicht eingerichtet oder das Lesezeichen nicht gelesen werden konnte. Der [Ladetest](https://github.com/mrdevn4ever-sys/learning-game-m/blob/51538bc9b1337143e885f8f3379b1afb3d393b9d/produkt/Packages/Tests/TaskEngineTests/ProfilverwaltungTests.swift) löste denselben Dekodierfehler in beiden Phasen aus. Er prüfte insgesamt drei Vorbereitungsfehler, einen Lesefehler, zwei erfolgreiche Zugriffe, eine doppelte Kennung und zwei Abbrüche. Beschädigte Daten blieben unverändert.

Im [ersten Durchlauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52729838270) hat die Bestandsschutzprüfung zwei geänderte Testmethoden abgewiesen. Betroffen waren die Luzerner Route und die Leseseite nach dem Neustart. Beide Änderungen sind zurückgenommen. Alle neun historischen Methoden entsprechen wieder dem [geschützten Stand](https://github.com/mrdevn4ever-sys/learning-game-m/blob/1ce15ff878cd82b2d4e39aab701671ce758a55f9/produkt/App/ChnobelUITests/ReiseheftUITests.swift). Der verbindliche Vergleich bleibt aktiv.

Die zusätzliche Startprüfung liegt in zwei Reiseheft-Helfern und vor sieben Aufrufen von «Weiterlernen». In neun Gegenproben wurde sie jeweils an einer Stelle entfernt. Jede Abweichung fiel auf. Die Zuordnung von Fehlern des gemeinsamen Helfers wurde mit 13 simulierten Läufen überprüft. Alle 20 bisherigen Messstellen sind an die jeweilige vollständige Dateifassung gebunden.

Die [lokale Prüfung der neun historischen Methoden](../../steuerung/werkzeuge/lernreise/sammelprobe/Heftstand.md) verwarf die fehlerhafte Zwischenfassung. Für das Original und den korrigierten Stand entstand derselbe Plan. Alle 59 lokalen Prüfungen der Werkzeuge zum Zusammenstellen der Testläufe bestanden, darunter 14 für die Methodentexte und zwei für deren Einbindung. Die separate Prüfung der Aufgabenansichten stimmte bei 70 Quelldateien, 944 Ansichten und Zeile 99 mit dem Produkt überein. Vier absichtlich veränderte Angaben stoppten die Vorbereitung ohne Ausgabe einer Workflow-Datei.

## Was auf Apple-Geräten offen ist

In [Gruppe 1](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52614751983/job/163169412794), [Gruppe 2](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52614751983/job/163169412704) und [Gruppe 6](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52614751983/job/163177521723) des älteren iPad-Laufs scheiterten 66 von 72 Bedienfällen. Bei 59 zeigte der Bericht auf den Aufruf der Lernreise im Startbildschirm. Diese Stelle zeigt, wo die Prüfung anhielt. Die technische Ursache für das Ausbleiben der erwarteten Oberfläche bleibt offen. Die dritte Gruppe erhielt keinen Rechner.

Am 30. Dezember um 10:31:06 UTC war [der frühere iPad-Lauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52614751983) noch offen. Die [2’069 Mac-Pakettests](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52614751983/job/163154798419) gehören zum älteren Stand 378f42d. Für 51538bc wurde kein weiterer Mac-Lauf gestartet. Die Ausführung aller 54 nativen Speicherfälle und 264 Bedienfälle für diesen Stand ist offen. Entwicklung und unabhängiger Prüfbereich teilen einen Schreibzugang. Signierung und Zugriff auf App Store Connect sind unbestätigt. Die unabhängigen Abnahmen und ein von Apple verarbeiteter signierter interner TestFlight-Build fehlen. Die vier Pflichtprüfungen des Hauptzweigs gelten weiterhin.

[Elf Testgruppen](ipadfolgen-51538bc.json) · [Prüfung des Jahresplans](jahresbelege-51538bc.json) · [Fehlgeschlagene Läufe vom 29. Dezember](startbefund-d8ce758.md)
