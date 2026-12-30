# Die letzte Station wiederfinden und nur sichtbare Antworten vorlesen

[Produkt bbddd3d](https://github.com/mrdevn4ever-sys/learning-game-m/commit/bbddd3d93d5b96e2140c48601b9d9ac2d34a8fc5) · [Werkzeuge](https://github.com/mrdevn4ever-sys/learning-game-m/commit/59dd3e4212725deac9bc3414ab28dcb839317172) · [Testinventar](erhaltung-bbddd3d.json) · [Messwerte](jahresrueckmeldung-bbddd3d.json) · [13 Kriterien](abnahme.md)

Die [fünf Prüfungen des Lernkerns](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52716840406) und die [drei Prüfungen von Material und Werkzeugen](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52717137219) bestanden im ersten Versuch. Darin enthalten sind [2’358 Pakettests in 198 Testsammlungen](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52716840406/job/163152518131) und [132 Werkzeugtests](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52717137219/job/163153498219).

## Wo das Kind weitermacht

Die Stationsliste und «Weiterlernen» greifen bei mehreren offenen Stationen auf den letzten angenommenen Arbeitsschritt zurück. Wenn ein Kind zuerst eine zweite Aufgabe beginnt, danach eine andere Station öffnet und schliesslich zur ersten Aufgabe zurückkehrt, erscheint dort der Vorschlag «Fortsetzen». Die Geräteuhr entscheidet über den Zeitpunkt einer Wiederholung. Für die Reihenfolge der offenen Stationen zählt die Abfolge im Heft.

Vorher verglich die Liste die Startzeiten der Blätter. Nach der Kontrollfrage ist das erste Blatt jedoch geschlossen. Beim Arbeiten an der zweiten Aufgabe konnte deshalb eine ältere, noch offene Station Vorrang erhalten. Der Vorschlag berücksichtigt nun auch eine offene Einschätzung nach «Selbst vergleichen». Er kehrt direkt zu diesem Versuch zurück. Der separate Einstieg über die Stationsliste bietet weiterhin die Wahl einer neuen Aufgabe.

| Prüfung im Lernkern | Beobachtetes Ergebnis |
| --- | --- |
| [Stationen aller Klassen und Fächer](https://github.com/mrdevn4ever-sys/learning-game-m/blob/bbddd3d93d5b96e2140c48601b9d9ac2d34a8fc5/produkt/Packages/Tests/TaskEngineTests/StationspauseTests.swift) | 1’281 Stationsangebote pro Kanton und 1’405 verschiedene Codes insgesamt. Alle 12’810 Kontrollen erreichten das erwartete Ziel oder ergaben wie vorgesehen kein Ziel. |
| [Reihenfolge nach Unterbrechungen](https://github.com/mrdevn4ever-sys/learning-game-m/blob/bbddd3d93d5b96e2140c48601b9d9ac2d34a8fc5/produkt/Packages/Tests/TaskEngineTests/StationsjournalTests.swift) | Je Kanton 13 Zustände, direkt und nach Wiedergabe der Ereignisse, mit drei Listenvarianten. Alle 156 Vergleiche stimmten. |
| Vergleich ohne eigene Einschätzung | «Fortsetzen» führt zum offenen Versuch. Die Kontrollfrage bleibt am erreichten Termin in der Wiederholung verfügbar. Nach der Einschätzung rückt die nächste offene Station nach. |

Die fünf Kontrollen pro Angebot betreffen das geöffnete Blatt, die Abgabe, den offenen Vergleich, die abgeschlossene Einschätzung und einen neuen Versuch. Der letzte Fall prüft auch eine zurückgewiesene Eingabe aus dem vorigen Versuch. Die Verschiebung der Uhr wurde in zwei Mathematikstationen der ersten Klasse geprüft. Die Wiedergabe nutzt eine neue Instanz des Lernkerns und ersetzt keinen Neustart der iPad-App.

## Welche Antworten hörbar sind

Beim Öffnen eines Zwischenschritts verschwinden die Antworttasten zum Hauptbeispiel. Die Beispielfrage bleibt hörbar. Ihre ausgeblendeten Antwortmöglichkeiten werden dabei weggelassen. Zum Zwischenschritt spricht die App die beiden tatsächlich verfügbaren Möglichkeiten. Bei «Zurück zum Beispiel» soll die Frage wieder im sichtbaren Bereich liegen.

Für 14 Beispiele mit je drei und 14 Zwischenschritte mit je zwei Möglichkeiten prüfen die [Texttests](https://github.com/mrdevn4ever-sys/learning-game-m/blob/bbddd3d93d5b96e2140c48601b9d9ac2d34a8fc5/produkt/Packages/Tests/TaskEngineTests/DenkangebotTests.swift) 70 Positionsangaben und Satzenden. Zwischen «405» und «Zweite Möglichkeit» steht jetzt eine Satzgrenze. Beim Würfelbeispiel bleibt die Wahl zwischen fünf, neun und dreizehn vom Zwischenschritt mit Ja und Nein getrennt.

Die [Bedienprüfungen](https://github.com/mrdevn4ever-sys/learning-game-m/blob/bbddd3d93d5b96e2140c48601b9d9ac2d34a8fc5/produkt/App/ChnobelUITests/LernmaterialUITests.swift) kontrollieren den sichtbaren Anfang der Frage vor einer Hilfsgeste, die Beschriftung der Tasten, den Auswahlzustand und die Rückkehr zur unvollständigen Einschätzung. Die Datei behält 216 Testmethoden und alle 2’510 bisherigen Zeilen mit XCTest-Zusicherungen. 44 weitere kamen hinzu. Die Prüfung des Quelltexts und der Texte im Lernkern lässt die tatsächliche Darstellung, Sprachausgabe, VoiceOver und Schaltersteuerung offen.

## Wiederholte Diagnoseaufträge

Die [lokale iPad-Prüfung](../../steuerung/werkzeuge/lernreise/sammelprobe/iPad.md) gleicht die Schritte jedes vorgeschlagenen Jobs mit den eingelesenen Workflowdateien ab. Ein anderer Name für Zweig, Job oder Schritt reicht für eine Wiederholung nicht aus. Zu jedem gelisteten Zweig muss eine Datei vorliegen. Die 14 vorgesehenen Jobs wurden mit 176 an ihre GitHub-Stände gebundenen Dateien verglichen. Der lokale Test mit sieben Produktständen erkannte alle 21 umbenannten Kopien von Startprobe, Gesamtprüfung und Kombination. Das Verfahren erkennt keine anders programmierten gleichwertigen Prüfungen. Die Zweigliste und die offenen Aufträge müssen vor einem Start aktuell sein.

Bei den älteren iPad-Läufen [52602037803](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52602037803) und [52609398623](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52609398623) wurde die Paketprüfung jeweils ohne zugeteilten Rechner abgebrochen. Alle elf Gruppen blieben je Lauf unausgeführt. Nur der [erste](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52602037803/job/163146769117) und der [zweite Schlussabgleich](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52609398623/job/163154649359) liefen an und meldeten die fehlenden Ergebnisse. Die Protokolle geben keinen Grund für die ausgebliebene Zuteilung an.

Die [Auswertung der Jobdaten](../../steuerung/werkzeuge/lernreise/sammelprobe/Laufstand.md) wurde an 25 früheren iPad-Fehlerläufen geprüft. In sechs Fällen wurde kein Rechner zugeteilt. In zwei weiteren lief ausschliesslich der Schlussabgleich. Für die übrigen 17 Fälle entscheidet diese Auswertung allein nicht, welche Tests begannen. Alle 55 zuvor erfassten Schrittfehler sind weiter enthalten. Die 25 Fälle sind 24 iPad-Läufe aus der [früheren Erhebung](jahresrueckmeldung-35f1d9d.md) und der neu abgeschlossene Auftrag 52609398623.

39 lokale Werkzeugtests und die Sperrprobe bei offener Warteschlange bestanden. Weitere 38 Prüfungen des TestFlight-Ablaufs verwendeten nachgebildete Daten. Die Werkzeuge starten keine Apple-Prüfung und geben keinen Build frei.

## Offene Nachweise

Am 30. Dezember um 09:05:29 UTC war noch [ein früherer iPad-Auftrag](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52614751983) aktiv. Für bbddd3d wurde kein weiterer Auftrag eingereiht. Die 54 nativen Speicherfälle, 264 Bedienfälle und die übrigen Apple-Prüfungen für diesen Produktstand stehen aus. Die Berechtigungen für Entwicklung und unabhängige Prüfung sind noch nicht getrennt. Zugriff auf Signierung und Upload zu App Store Connect ist unbestätigt. Ein von Apple verarbeiteter signierter interner TestFlight-Build und die unabhängigen Nachweise fehlen. Die vier Pflichtprüfungen des Hauptzweigs bleiben bestehen.
