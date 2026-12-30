# Chnobel · Lernhilfen und Prüfaufträge am 30. Dezember

[App ec94a0d](https://github.com/mrdevn4ever-sys/learning-game-m/commit/ec94a0d78f21df294e9b8fac582a847878fe854d) · [Plan 9ccfa05](https://github.com/mrdevn4ever-sys/learning-game-m/commit/9ccfa05d29b99584cdbeec04859bf6193bd2d478) · [Prüfdaten](wechselhilfe-ec94a0d.json) · [Abnahme](abnahme.md)

## Ergebnis vom 30. Dezember 2026 um 16.45 Uhr UTC

Der [zusammengefasste Linux-Auftrag](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52792358129/job/163408599169) zu ec94a0d bestand mit 2’471 Swift-Tests in 198 Gruppen. Die früheren Angaben unten beziehen sich auf die Zeit vor diesem Lauf. Die Apple-Prüfung ist weiterhin offen. [Nachfolgender Stand und Vergleich](fragetipp-ff83c02.md)

## Warum so viele Meldungen zusammenkamen

Am 29. Dezember endeten nach [Schweizer Tagesgrenze](startbefund-d8ce758.md) 145 verschiedene GitHub-Läufe mit einem Fehler. 33 hatten schon am Vortag begonnen. Alle 145 hatten die Versuchsnummer eins und liefen auf separaten Diagnosezweigen. 84 betrafen denselben historischen Vergleich, 38 iPad und macOS, 23 sonstige Prüfungen. Die E-Mail-Anzahl ist daraus nicht ablesbar.

In einer zweiten Auswertung nach **Startzeit** lagen 323 Lernheft- und Lernplanstarts am 29. Dezember. Bei 99 lag kein älterer Lauf dieser beiden Gruppen über dem Startzeitpunkt. Bei 130 war es einer, bei 80 waren es zwei und bei 14 waren es drei. Dafür wurde jeweils das offene Zeitintervall zwischen Erstellung und letzter Aktualisierung betrachtet. Das ist kein Mass für verbrauchte Rechenzeit.

Die [lokale Vorprüfung](../../steuerung/werkzeuge/lernreise/sammelprobe/README.md) liest vor der Erstellung einer Einzel- oder Sammelprobe fünf Zustandsabfragen und die 100 jüngsten Läufe. Beide Befehle verweigerten bei der echten laufenden Kennung 52788787469 die Ausgabe. Nach dem Abschluss blieb nur der ältere iPad-Auftrag offen. Die geänderte Linux-Vorlage wurde lokal erkannt und ihre eigene Wiederholung abgelehnt. Die Kontrolle erfasst keine direkten Starts ausserhalb dieser Werkzeuge. Auf dem Entwicklungszweig blieb der Baum unter `.github` unverändert.

## Unterricht und Nachschlagen

- 108 Matheaufgaben der Klassen 1 bis 6 haben eigene Denkfragen und ausgeführte Beispiele. Die Lösungswerte blieben beim lokalen Vergleich erhalten.
- 14 Stationen für Medien und Informatik wurden überarbeitet. Die Beispiele führen unter anderem andere Zahlen und Wege vor. Der Abgleich aller 199 Parallelstationen erkannte 199 einzeln geänderte Lösungsschlüssel.
- Sechs Sprachaufgaben unterscheiden weitere Zeit- und Gleisangaben. Die deutschsprachige Anweisung für zwei Zugaufgaben benennt jetzt den Vormittag.
- Zu 120 Lesekarten gibt es je drei feste Entscheidungsfragen. Sie lassen sich auch als Vermutung stellen, etwa «Stimmt es, dass die Schweiz 26 Kantone hat?». Die Umstellung betrifft die hinterlegten Fragen. Unbekannte Texte werden nicht frei beantwortet. Ein getrennter lokaler Textvergleich ergab für alle 360 Nebensätze die ursprüngliche Frage. Die 7’320 Varianten mit Einleitung, Höflichkeitsform und alternativer Stellung von «sich» kollidierten im Vergleich nicht. Das ist kein ausgeführter App-Test.

## Aus dem fehlgeschlagenen Lauf gelernt

Der [gemeinsame Linux-Auftrag](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52788787469/job/163396313811) prüfte [e0ba6d6](https://github.com/mrdevn4ever-sys/learning-game-m/commit/e0ba6d643f552af67b3c7aea54792d052161cf4d). Die Quellmessung bestätigte 2’471 Pakettests, 57 Speicher- und 266 UI-Tests. 282 Python-Tests im Produkt bestanden. Beim Elternbericht erwartete ein Quelltest noch eine reine Frist. Die App gibt inzwischen die widerrufbare Sitzung weiter. Die [angepasste Prüfung](../../steuerung/werkzeuge/lernreise/ausgabe/test_berichtsauswahl.py) verfolgt die Sitzung bis zur Datei und kontrolliert auch die gemeinsame Auswahlregel für abgegebene oder selbst verglichene Kurzaufgaben.

Swift meldete 87 Abweichungen. Das gekürzte Protokoll zeigt die ersten Fälle in DenkangebotTests und EigenwegTests. Fünf geänderte Aufgaben hatten den bisherigen Auftrag im Hilfenregister. Dadurch erschien die allgemeine Fachhilfe. Die zwei Musikaufgaben gelten für beide Kantone, drei Sprachaufgaben für Luzern. Sieben Vorkommen erklären rechnerisch 28 Hinweise beim nächsten Schritt und 49 im eigenen Versuch. Die fünf Registereinträge ergeben zehn weitere Vergleiche. Die Zuordnung aller 87 ist eine Ableitung. Der Lauf übersprang die anschliessende Startaufgabe.

[Die Korrektur](https://github.com/mrdevn4ever-sys/learning-game-m/commit/ec94a0d78f21df294e9b8fac582a847878fe854d) verbindet die fünf neuen Aufträge mit passenden Hinweisen. Der [neue Abgleich](../../produkt/werkzeuge/lernreise/test_wechselhilfen.py) fand vorher genau diese fünf veralteten Aufträge. Nach der Korrektur passen alle 1’405 eindeutigen Paare. Das getrennte Medienlabor bleibt ausserhalb dieses Registers. Die Prüfung der Skizze kontrolliert nach dem Wiederöffnen jetzt auch die Strichzahl und die beiden Korrekturtasten.

## Was auf dem aktuellen Stand belegt ist

348 lokale Python-Tests zu Inhalt und Werkzeugen bestanden im überprüften Teilauszug des Commits. Dazu kommen 138 Prüfungen zur Einteilung mit nachgebildeten Ergebnissen und 116 zur Vorbereitung der Diagnosen. Zwei lokale Zählungen ergaben 2’794 Testdefinitionen. Gegenüber e0ba6d6 änderte sich nur die Definition der Skizzenprobe. Die Summe aus dem Linux-Auftrag darf daher nicht für die neue App verwendet werden.

[Der ältere iPad-Auftrag](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52764742965/job/163314184757) baute das Simulatorprojekt zu 3a9e342. Die Stufe der neun Bedienproben meldete einen Fehler. Die Einstellungen für den unsignierten Build bestanden. Der Gerätebuild lief bei der Abfrage um 16.27 Uhr UTC noch. Kein weiterer iPad-Start. Für ec94a0d fehlen die tatsächlichen Swift-, Apple- und unabhängigen Prüfungen sowie ein verarbeiteter signierter interner TestFlight-Build. Kein Freigabenachweis.
