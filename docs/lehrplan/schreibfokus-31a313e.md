# Schreiben nach einem Tipp, Rückblick und Werkstatt

[Produkt 31a313e](https://github.com/mrdevn4ever-sys/learning-game-m/commit/31a313ef8a5a8bcfd44ef5ceb776f7dab4c9825e) · [Prüfwerkzeuge 6904073](https://github.com/mrdevn4ever-sys/learning-game-m/commit/6904073d10c7903684e65c3dba6a69116b858d14) · [Prüfdaten](schreibfokus-31a313e.json) · [Stand der 13 Kriterien](abnahme.md)

[iPad-Prüfung für 31a313e](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52688120859) · 05:37:15 UTC · pending. Die unabhängige Prüfung braucht getrennte Berechtigungen und einen erreichbaren Freigabedienst. Für 31a313e fehlen die vollständige iPad-Prüfung, ein bestätigter Signierzugang und der Nachweis, dass Apple den signierten internen TestFlight-Build verarbeitet hat. Die Integrationssperre bleibt bestehen.

## Schreiben mit und ohne Tipp

Ein Kind lässt in der Hauptaufgabe «3 cm» stehen. In der zusätzlichen Übung schreibt es «4», öffnet den Hinweis mit den Plätzen und dann die Hilfe mit den Fingern. «Feld leeren und neu versuchen» lässt die beiden Tipps im Beispiel stehen und führt zu einem neuen leeren Feld. Nach der passenden «2» fragt die App, welchen der beiden Wege das Kind erklären möchte. Bei einem einzigen Tipp fragt sie nach dem Weg von diesem Tipp zur Antwort. Sie behauptet bei beiden Varianten nur, dass das Kind die Hilfe geöffnet hat.

Die Rückmeldung und die Tipps verwenden dieselbe Feldkennung. Ein später eintreffender Auftrag konnte deshalb den Fokus wieder von der Hilfe zur Antwort ziehen. Die Ansicht prüft jetzt Feldkennung und Ziel zusammen. Die Tastatur soll erst das neue Feld erhalten. Eine geänderte Eingabe, ein Wechsel in den Hintergrund und das Schliessen der Seite entwerten alte Aufträge. «Noch einmal selbst schreiben» folgt direkt auf den Vergleich und beginnt ohne die früheren Hinweise.

Der Pakettest durchläuft alle 147 Beispiele mit null, einem und zwei geöffneten Tipps. Er prüft auch verspätete Eingaben und den Wortlaut nach der Korrektur. Weitere Tests prüfen unter anderem den Schutz persönlicher Angaben und den Neustart nach dem Vergleich. Der iPad-Fall verlangt jetzt, dass das Feld ohne eine zusätzliche Suchbewegung erreichbar ist. Die tatsächliche Tastatur und die Ansage mit VoiceOver sind auf dem Gerät zu bestätigen.

## Welche Wahl wurde zweimal bestätigt?

Die Knöpfe einer Modulfrage können beim zweiten Mal in einer anderen Reihenfolge stehen. Der Plan vergleicht den gewählten Antworttext derselben Frage im selben Kanton. Nach zweimal derselben unpassenden Antwort führt er zur letzten bestätigten Wahl. Eine passende Zwischenantwort unterbricht die Folge. Auslassen erzeugt keine Bestätigung. Hat das Kind alle drei Varianten bereits gesehen, lädt der fällige Termin dazu ein, die Wahl zu erklären.

## Was ein Plan belegt

Jeder der 61 gültigen Pläne aus 50 Aufgaben hat eine eigene Begründung. Neun Aufgaben erlauben zusammen 20 gültige Varianten. Bei einem Muster bezieht sich die Begründung zum Beispiel auf die gewählte Reihenfolge von Kreis und Stern. Die 25 praktischen Karten geben dem Kind einen eigenen Vergleich. Sie beurteilen keine Handlung ausserhalb der App.

Bei der Papierbrücke zählt, um wie viel die Mitte durch dieselbe Last sinkt. Die flache Brücke geht von 4 auf 3 cm zurück, die gefaltete von 6 auf 4 cm. Die gefaltete Brücke endet weiter oben und sinkt trotzdem um 2 cm. Die flache sinkt um 1 cm. Ein einzelner Endwert hätte zu einer falschen Schlussfolgerung führen können.

## Nachweis und Grenzen

[2’303 Pakettests in 198 Testsammlungen](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52687139819/job/163054918116) und [118 Werkzeugtests](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52687365541/job/163055624352) bestanden. Die [Schreibprobe](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52687139819/job/163054917796) benutzt einen Ersatz für den Speicher. Die [Quellprüfung](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52687365541/job/163055623975) enthält 63 Gegenproben. Die [Zuordnung](auftragsabgleich-31a313e.json) zählt 64 Jahresaufträge für elf Lerngebiete. 63 haben einen Teilbezug. Bei der Papiereule ist die Aufgabe selbst vorhanden. Der Vergleich von Schutz und Abfall gehört zum Thema Nachhaltigkeit und hat keinen eigenen Stufencode. Die getrennte Zusatzübung fragt nach Geld, Abfall und Rückgabe der Leihmappe. Nur sie ist TTG.3.B.1.a teilweise zugeordnet. Pro Kanton sind 62 Aufträge zugeordnet. Der [Geräteplan](ipadfolgen-31a313e.json) verteilt 54 Speicherfälle und 264 Bedienfälle auf elf Gruppen. Die Zuordnung belegt keine Ausführung dieser Fälle.

Xcode brach beim [Bau von 9e4e2c9](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52680196858/job/163048541765) in LernreiseView.swift, Zeile 828 ab. Die Sprachwiederholung reichte eine ungebundene Funktion an das auf den Hauptakteur beschränkte Heft weiter. Das Xcode-Projekt erreichte die neun Bedienfälle nicht. In 31a313e tragen die Übergaben in Lernreise und Wortkarten dieselbe Bindung wie das Sprachheft. Die [Gegenprobe mit Swift 6](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52687467226/job/163055957727) weist die alte Deklaration zurück und führt sechs Aufrufe mit der aktuellen Bindung aus. Sie verwendet ein kleines Modell der beteiligten Typen. Die Prüfung des vollständigen Apple-Projekts bleibt offen.

Auf [8454ea7](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52677180660/job/163022243137) bestanden acht der neun gezielten iPad-Fälle. Darunter waren die Hausaufgabe und die freie Skizze aus der [früheren Fehlermeldung](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52267923239/job/161637406466). Beim Berichtigen einer Eingabe endete der Xcode-Aufruf nach rund 601 Sekunden. Aus den Messungen geht keine einzelne Taste als Ursache hervor. Gerade dieser Bedienfall wurde in 31a313e erweitert. Die älteren Resultate zählen für 31a313e nicht.

| Früheres Produkt und Lauf | Abruf UTC | Letzter gemeldeter Stand |
| --- | --- | --- |
| [90e565d · Apple Silicon](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52668224606) | 05:35:05 | cancelled |
| [90e565d · Intel](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52668499744) | 05:35:06 | failure |
| [8a86565 · Intel](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52672164253) | 05:35:08 | iPad-Simulator starten und Testprojekt bauen |
| [8454ea7 · Apple Silicon](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52677180660) | 05:35:09 | failure |
| [9e4e2c9 · Apple Silicon](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52680196858) | 05:35:10 | failure |
| [4fe2e74 · Intel](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52683928229) | 05:35:11 | pending |
| [ce2fbf6 · Apple Silicon](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52686147396) | 05:35:12 | Vollständiges Inventar binden und iPad vorbereiten |

Die [Gerätequellen](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52687467226/job/163055957727) wurden mit drei älteren Ständen des Projekts und 112 statischen Prüfungen kontrolliert. Die Laufzeitmessung markiert jeden Bedienfall über 600 Sekunden weiterhin als verfehlt, auch wenn danach noch ein Resultat eintrifft. Die 38 Prüfungen für TestFlight verwenden künstliche Antworten. Keine der aufgeführten Diagnosen gibt einen Build frei.
