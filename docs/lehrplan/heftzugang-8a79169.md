# Vom Reiseheft zur ersten Aufgabe

[Produkt 8a79169](https://github.com/mrdevn4ever-sys/learning-game-m/commit/8a791699b46d569ca3337799e510c0652b34c73c) · [Prüfwerkzeuge f7f65e4](https://github.com/mrdevn4ever-sys/learning-game-m/commit/f7f65e4e9d377ccde9c19889ebb8baca4629cb64) · [Ergebnisse](heftzugang-8a79169.json) · [Geräteplan](ipadfolgen-8a79169.json) · [13 Kriterien](abnahme.md)

## Wo tippe ich als Nächstes?

Wer auf ein Bild der Hilfe tippt, kann den Hinweis dazu anhören. Für die Aktion selbst schliesst das Kind die Hilfe mit dem Kreuz. Der Pfeil im Kreis führt beim ersten Start zum Rechnen und später zurück zur letzten Seite. Das Kind wählt Zug oder Schiff im Heft. In der Lernreise findet es Luzern bei «Etwas entdecken». Fehlt die deutsche Stimme, erklärt die App, wie sich die Fächer mit den Pfeilen durchblättern lassen.

## Was beim Start geprüft wird

Beim regulären Öffnen des Reisehefts ermittelt der Heftleser jetzt auch den Ordner für die Anwendungsdaten ausserhalb des Hauptactors. Die Prüfung auf Abbruch beginnt vor der Ordnersuche. Ein Debug-Start mit Testoption braucht genau eine gültige Kennung. Eine fehlende, fehlerhafte oder doppelte Kennung hält den Start an, bevor die App ein Heft öffnet oder eine Profilvorgabe anlegt. Das gilt auch bei Wiederholung derselben Kennung. Die Ansicht meldet «Testprofil nicht verfügbar». Ohne Testoption bleibt das normale Heft erhalten. Der Release-Pfad ignoriert die Testoption.

Fünf neue Modelltests prüfen die Auswahl der Ablage, den Abbruch, den erneuten Zugriff und gleichzeitige Starts. Drei weitere prüfen die Orientierung. Zur Diagnose unterscheiden die Bedienproben das Erscheinen der Station, das Antippen und den tatsächlichen Wechsel zur Klassenauswahl. Eine sichtbare Schaltfläche allein genügt nicht. Die beiden neuen Bedienfälle prüfen vier ungültige Starts.

## Was beim früheren iPad-Lauf schiefging

Im [Lauf aus der Benachrichtigung](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52267923239/job/161637406466) verwendete der Prüfzweig e82529b den Produktstand 02cf1e1. Zwei Prüfungen scheiterten. Nach der Übung fand der Test das Lautthema nicht mehr, beim freien Entwurf fand er die Skizzenfläche nicht. Der heutige Test geht ausdrücklich zur Themenliste zurück und sucht die Skizzenfläche im erreichbaren Abschnitt. Beide Fälle gehören zur neuen Probe.

Bei einem anderen Stand (22a404f) scheiterten 66 von 72 Bedienfällen in [Gruppe 1](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52575580835/job/162833343327), [Gruppe 2](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52575580835/job/162833343543) und [Gruppe 3](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52575580835/job/162833343252). Allein 56 meldeten Zeile 4213 beim Einstieg in die Lernreise. Eine weitere Meldung betraf den gleichen Aufruf im Start ohne Erkennung. Die Meldungen grenzen die Stelle ein. Sie beweisen weder einen bestimmten Zeitfehler noch dessen Behebung. Auch die früher bestandenen [20](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52300012603/job/162911008600) und [19](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52279134112/job/162895894365) Bedienfälle der achten Gruppe gelten nur für ihre jeweiligen älteren Stände.

Die [iPad-Probe mit neun Fällen](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52655175540) steht in der Warteschlange (Stand 2026-12-30 um 01:36 UTC). Die neun Fälle umfassen die Fahrt nach einem Neustart, die beiden früheren Fehler, die Schreibübungen und den Schutz bei ungültigen Profilen. Die übrigen Vorlagen für alle elf Gruppen sowie für den Betrieb und 25 ausgewählte Bedienfälle wurden für diesen Stand noch nicht gestartet.

## Welche Nachweise vorliegen

- [Swift-Pakete](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52654872327/job/162948795199) mit 2’184 erfolgreichen Tests in 198 Testsuiten. Die [getrennte Schreibprobe](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52654872327/job/162948794797) und der Paketlauf prüfen dieselbe Folge mit 110 Zahlen, einer Berichtigung von 16 auf 15, Rücknahmen, Neustart und drei Speicherfehlern. Der Speicher ist nachgebildet. SwiftData und PencilKit brauchen einen Apple-Lauf.
- [Werkzeuge und Inhaltsprüfung](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52655118207/job/162949584073) mit 103 Werkzeugtests und 361 erfassten Swift-Dateien. Die 79 simulierten Abläufe für 25 Bedienfälle und 62 für die neun Startfälle prüfen die Auswertung nachgebildeter Xcode-Antworten. Die 54 nativen und 264 Bedienfälle sind elf Gruppen mit jeweils 24 Bedienfällen zugeordnet. Das sind 318 geplante Apple-Prüfungen.
- [Bereichsvergleich](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52655118207/job/162949584497) über 2’519 Pfade mit 63 Gegenproben. [Auftragsabgleich](auftragsabgleich-8a79169.json) über elf Lernbereiche mit 64 verschiedenen Jahresaufträgen. Luzern und das deutschsprachige Bern haben je 62 aktive Aufträge in 60 Fach- und Klassenkombinationen und je 25 Nachfolgekarten. Der technische Abgleich prüft die Verweise. Die unabhängige fachliche Beurteilung für die Klassen 1 bis 6 bleibt offen.
- 26 lokale Prüfungen zu Export, Paket und Signatur arbeiteten unter Linux mit künstlichen Daten. Es wurde weder ein Apple-Archiv signiert noch ein Build hochgeladen. Der Nachweis über die Verarbeitung in TestFlight fehlt.

## Was die Freigabe verhindert

Der Hauptzweig bleibt geschützt. Die Metadaten zeigen denselben administrativen Zugang für das Produkt und den privaten Prüfbereich. Die Inhalte des privaten Bereichs wurden nicht geöffnet. Für [RT-01 und RT-02](../red-team-register.md) fehlen getrennte Zugänge mit geprüften Grenzen sowie eine unabhängige, an genau diesen Kandidaten gebundene Freigabe. Geräteprüfung, fachliche Abnahme und verarbeiteter interner TestFlight-Build müssen denselben Stand betreffen. Keine Integration, keine externe Verteilung.
