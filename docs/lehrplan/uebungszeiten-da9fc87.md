# Die nächste Übung sehen und den Elternbereich verlassen

[App da9fc87](https://github.com/mrdevn4ever-sys/learning-game-m/commit/da9fc87832df9e042101024f0afab0e95f0d5dd5) · [Testplanung 8de6a1b](https://github.com/mrdevn4ever-sys/learning-game-m/commit/8de6a1b1fff6a5f659f92e068c60f75b5ec869b9) · [Vorlagen d40314b](https://github.com/mrdevn4ever-sys/learning-game-m/commit/d40314b6db28567056c1a63e2a60bc27c620786b) · [Messwerte und Testkennungen](uebungszeiten-da9fc87.json)

## Eine Wiederholung einplanen

In «Heute wiederholen» erscheint der nächste bekannte Termin zusammen mit dem Thema und der Aufgabenart. Die [Ansicht](../../produkt/App/Chnobel/Views/LernreiseView.swift) nimmt ihn in die vorgelesene Übersicht auf. Bei einem gewählten Fach verwendet sie dessen nächsten Termin. Fallen mehrere Übungen auf denselben Zeitpunkt, zeigt die Vorschau eine davon. Ab dem Termin werden alle fälligen Vorschläge erneut aus dem Heft ermittelt. Die Vorschau selbst öffnet kein Aufgabenblatt.

Der [Wiederblick](../../produkt/Packages/Sources/TaskEngine/Wiederblick.swift) verwendet die Fristen der jeweiligen Hefte und hält keine zweite Terminliste auf dem Gerät. Bei Wortkarten bleiben beide Richtungen getrennt. Solange der zweite Satz offen ist, steht «Weiter» zur Verfügung. Die [Zuggeschichte](../../produkt/Packages/Sources/TaskEngine/Legeweg.swift) erhält nur dann einen Ausblick, wenn das unveränderte Heft sie nach der Pause tatsächlich anbieten kann. Ein ungeklärter Zeitabstand wird nicht als belegter Termin angezeigt. Die Ansicht überprüft das Heft nach einer Pause, bei Änderung der Gerätezeit, zum nächsten Wechsel und ergänzend im Minutentakt.

## Was ein Abbruch beim Elternzugang bewirkt

Bisher konnte nach dem Schliessen eine Kopie der Freigabe bis zum Ende der Minute gültig bleiben. Jetzt teilen die Kopien derselben [Anfrage und Sitzung](../../produkt/Packages/Sources/TaskEngine/Buchfreigabe.swift) einen widerrufbaren Zustand. Verspätete Bestätigungen können keine neue Sitzung aus einer abgebrochenen Anfrage eröffnen. Der letzte Zugriff eines [Auftrags oder Dateipuffers](../../produkt/Packages/Sources/TaskEngine/Buchauftrag.swift) prüft die zugehörige Sitzung. Eine neue Freigabe entsperrt keinen alten Auftrag. Dateien, die das System bereits übernommen hat, lassen sich damit nicht rückwirkend sperren.

Der [Zeitvergleich](../../produkt/Packages/Sources/TaskEngine/Reisezeit.swift) berücksichtigt den bereits reservierten Abschnitt und das noch verfügbare Guthaben. Kurz vor dem Speichern einer neuen Eingabe werden in der Lernreise zusätzlich Figur, Pfad, Pause und aktive App geprüft. Eine schon angenommene Sicherung darf fertiglaufen. Gerätetests zur Systemabfrage, zur Dateiauswahl und zum Übergang in den Hintergrund stehen aus.

## Wissen ohne Verbindung

Die [Lesefragen](../../produkt/Packages/Sources/TaskEngine/Quellenweg.swift) erlauben eine einzelne Bitte am Anfang oder Ende. «Bitte, wirft der Mond Sonnenlicht zurück?» kann dieselbe Quelle wie die Grundfrage verwenden. Bei «zurueck» erscheint zunächst die vollständige Frage zur Auswahl. Die Ersatzschreibung allein löst keine direkte Antwort aus.

Im unveränderten Bestand von 120 Karten wurden 360 Fragen und 1’060 Wortpositionen geprüft. Ein separater Datenabgleich ergab 1’080 Varianten mit Bitte und 472 eindeutige Ersatzschreibweisen zu 212 Fragen. Die [Swift-Tests](../../produkt/Packages/Tests/TaskEngineTests/QuellenfragenTests.swift) enthalten auch Zahlenänderungen, Verneinungen, angehängte Fragen und Schutzmeldungen. Die Ausführung dieser Tests ist offen.

## Sechs überarbeitete Aufgaben

| Kennung | Station | Geänderte Felder |
| --- | --- | --- |
| BG.1.A.2.2c | Wolken auf Wanderschaft | Auftrag |
| TTG.2.B.1.4d | Das langsame Karussell | Beispiel |
| TTG.2.D.1.1a | Berge aus zwei Rissen | Auftrag |
| TTG.2.D.1.4a | Ein Teppich für das Puppenhaus | Beispiel |
| TTG.2.D.1.5a | Spuren einer Schwammstadt | Beispiel |
| TTG.2.E.1.2a | Stopp vor der Linie | Ideen |

Die sechs neuen [Gegenproben](../../produkt/werkzeuge/lernreise/test_gestaltungsstationen.py) erkennen die früheren Widersprüche. Der [Lösungsvergleich](../../steuerung/werkzeuge/lernreise/gestaltenvergleich.py) bestätigte alle 95 Kontrollfragen und erkannte 95 einzeln vertauschte Schlüssel. Die praktische Ausführung durch Kinder und die unabhängige Fachprüfung bleiben offen.

## Prüfstand

- 343 verschiedene lokale Python-Tests bestanden. 100 betreffen Inhalte und Anschlüsse, 138 die Gruppeneinteilung und Geräteauswertung mit eingesetzter Vorzählung und nachgebildeten Ergebnissen und 105 die lokalen Prüfwerkzeuge.
- Zwei lokale Zählungen ergeben 2’454 Paket-, 57 native und 266 UI-Testdefinitionen in 214 Swift-Dateien. Die 2’762 bisherigen Definitionen sind unverändert enthalten. 15 Pakettests kamen hinzu. Alle 323 Gerätefälle behielten ihre Gruppe und den bisherigen Inhalt.
- Drei Git-Teilkopien wurden mit den Originalbäumen und den Kennungen der jeweiligen Commits verglichen. Geprüft wurden 344 ausgewählte Dateien für die App, 398 für die Planung und 75 für die Vorlagen. Für das offizielle Swift-Inventar und die Ausführung fehlt hier der Compiler.
- Der [iPad-Auftrag für 3a9e342](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52764742965/job/163314184757) lief um 15.39 Uhr UTC im zehnten Schritt. Seine Nummer blockierte die Ausgabe eines weiteren iPad-Auftrags bei der lokalen Gegenprobe. Die aktiven Workflows wurden nicht geändert. Es wurde keine Zusatzdiagnose gestartet.
- Für da9fc87 stehen die [Geräteprüfungen](geraetecheck.md), die [13 Abnahmekriterien](abnahme.md), unabhängige Prüfrechte und der Nachweis der Verarbeitung eines intern signierten TestFlight-Builds aus.
