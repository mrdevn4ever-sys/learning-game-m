# Nach einer Modulfrage beim selben Thema weiterüben

[Produkt 63270ea](https://github.com/mrdevn4ever-sys/learning-game-m/commit/63270eae79bf05c5ea47e69e6b8e82dd882e063b) · [Werkzeuge](https://github.com/mrdevn4ever-sys/learning-game-m/commit/555078b752869d81b21528245e490e48bca76209) · [Messwerte](jahresrueckmeldung-63270ea.json) · [13 Kriterien](abnahme.md)

Die [fünf Prüfungen des Lernkerns](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52724734669) und die [drei Prüfungen von Material und Werkzeugen](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52725027926) bestanden im ersten Versuch. Darin enthalten sind [2’371 Pakettests in 198 Testsammlungen](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52724734669/job/163179078687) und [132 Werkzeugtests](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52725027926/job/163180067889).

## Nachlesen oder direkt weiterüben

Ein Kind überspringt die Aufgabe mit zwei Kronen und je vier Sternen. Unter dem Thema kann es ein Beispiel zum Verdoppeln öffnen. Bei der Aufgabe mit dem Spielstein gehört die Seite zum Zurückzählen dazu. Die Schlussseite nennt jeweils den Titel der passenden Seite. Wer direkt weiterüben möchte, öffnet eine andere Frage aus demselben Abschnitt.

Der Wechsel steht auch nach einer unpassenden Wahl oder einer mit geöffnetem Tipp bestätigten Antwort bereit. Eine passende Wahl ohne Tipp schliesst den Abschnitt in dieser Runde ab. Das Kind kann jederzeit zu den Fächern zurückkehren. Bei bestätigten Antworten kann es die Frage, die eigene Wahl, bei Bedarf die passende Antwort und die Erklärung erneut anhören.

Die drei Fragen pro Abschnitt haben eine feste Reihenfolge. Zuerst kommen noch unbekannte Aufgaben. Sind alle drei bekannt, folgt die am längsten zurückliegende Frage. Chnobel kennzeichnet sie als Wiederholung. Der Wechsel erfolgt erst auf Wunsch und startet eine neue Runde mit einer Frage. Die vergangene Auswahl, der Tipp und die Tonwahl bleiben bei der alten Karte. Nur bestätigte Antworten zählen.

Die [Prüfungen zum Wechsel](https://github.com/mrdevn4ever-sys/learning-game-m/blob/63270eae79bf05c5ea47e69e6b8e82dd882e063b/produkt/Packages/Tests/TaskEngineTests/ModulrueckblickTests.swift) umfassen 120 Kombinationen von Fach, Klasse und Kanton. 441 verschiedene Fragen ergeben mit den Überschneidungen zwischen Luzern und Bern 855 Einsätze.

| Ende der Frage | Geprüfte Fälle | Direkter Wechsel |
| --- | ---: | --- |
| Übersprungen, trotz bereits getroffener Wahl | 855 | angeboten |
| Unpassende Wahl ohne Tipp | 855 | angeboten |
| Unpassende Wahl mit Tipp | 855 | angeboten |
| Passende Wahl mit Tipp | 855 | angeboten |
| Passende Wahl ohne Tipp | 855 | ausgeblendet |

Bei 3’420 Wechseln stimmten die Frage und die Reihenfolge der Antwortknöpfe mit dem Einstieg über das Menü überein. Ein weiterer Versuch mit einer gemischten Runde lud das lokale Heft nach jedem Speichern. Nach fünf Runden waren eine bestätigte Antwort und eine Pause vorhanden. Eine veraltete Rundennummer, die bisherige Frage und drei weitere unzulässige Kombinationen blieben ohne Wirkung.

## Welches Wort fehlt?

Im Lückensatz «Der Schlüssel liegt … der Uhr.» erkennt Chnobel «hinter der Uhr» als inhaltlich passend. Jetzt erklärt die Rückmeldung, dass «der Uhr» bereits dasteht. Nur «hinter» gehört in die Lücke. Vier weitere Hinweise behandeln «Ich» am Satzanfang sowie «Schwester», «rechts» und «schneit».

Der [Schreibvergleich](https://github.com/mrdevn4ever-sys/learning-game-m/blob/63270eae79bf05c5ea47e69e6b8e82dd882e063b/produkt/Packages/Tests/TaskEngineTests/FreifrageTests.swift) prüfte neun Formen in fünf Aufgaben. In den jeweils verfügbaren Kantonen blieben 13 bestätigte Abgaben unverändert gewertet. Der Hinweis erscheint erst nach einer inhaltlich passenden Eingabe.

## Wenn ein Termin während des Übens verstreicht

Ein Kind öffnet eine Karte kurz vor dem nächsten Termin und hat bei der zweiten Antwort erneut Schwierigkeiten. Läuft die Frist währenddessen ab, schlägt der Lernkompass zunächst ein anderes Thema vor. Sobald ein anderes Thema bestätigt wurde oder ein Tag seit der zweiten Antwort vergangen ist, kann die bisherige Frist wieder den Ausschlag geben. Die Karte bleibt über die Wiederholung erreichbar.

Die [Zeitprüfung](https://github.com/mrdevn4ever-sys/learning-game-m/blob/63270eae79bf05c5ea47e69e6b8e82dd882e063b/produkt/Packages/Tests/TaskEngineTests/KompassabstandTests.swift) verbindet drei erste und drei zweite Antwortarten mit zwei Kantonen und je einem Ablauf mit und ohne Pause. In allen 36 Fällen wurden der andere Vorschlag, die Wiedergabe des Hefts und die Rückkehr zur bisherigen Frist geprüft. Die Uhr dient der Planung. Sie misst keinen Lernerfolg.

## Was auf dem Gerät noch zu prüfen ist

Die [Bedienprüfung](https://github.com/mrdevn4ever-sys/learning-game-m/blob/63270eae79bf05c5ea47e69e6b8e82dd882e063b/produkt/App/ChnobelUITests/LernmaterialUITests.swift) enthält fünf weitere Prüfzeilen. Alle bisherigen 2’579 Zeilen mit Prüfbedingungen und sechs Prüfungen zur Barrierefreiheit blieben erhalten. Die [Geräteanleitung](geraetecheck.md) beschreibt die offenen Versuche mit Ton, Fokus, Wiederaufnahme und grosser Schrift. Die [Jahresmessungen](jahresbelege-63270ea.json) erfassen zwei Aussagen zu bestätigten Wahlen. 38 lokale Prüfungen für TestFlight verwendeten künstliche Apple-Antworten und Testdaten.

## Frühere Fehlermeldungen

Der [gemeldete Lauf auf e82529b](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52267923239/job/161637406466) scheiterte bei der Antwortform in den Hausaufgaben und bei freien Entwürfen und Skizzen. Beide Fälle bestanden im [späteren Versuch mit neun Startfällen](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52689489886) auf 8429028. Im noch offenen älteren Auftrag auf 378f42d wurde [Gruppe 3](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52614751983/job/163169412666) ohne zugewiesenen Mac und ohne ausgeführten Schritt abgebrochen. Aus den Jobdaten geht der Grund dafür nicht hervor. Diese Gruppe liefert keinen Befund über die App.

Alle 70 Swift-Dateien der App stimmten mit dem geprüften Stand überein. Die lokale Vorprüfung zählte 943 Ansichten. Sie hat vier absichtlich falsche Vorgaben vor der Ausgabe erkannt. 43 Tests für die gemeinsamen Prüfabläufe bestanden. Die gesonderte Gegenprobe erkannte sowohl die bereits gestarteten Gruppen als auch die offene iPad-Warteschlange. Sie erzeugte keine weitere Auftragsdatei. Die [145 Fehlerläufe vom 29. Dezember](startbefund-d8ce758.md) sind separat dokumentiert.

Am 30. Dezember um 09:53:13 UTC war [der frühere iPad-Lauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52614751983) noch offen. Die [2’069 Mac-Pakettests](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52614751983/job/163154798419) gehören zum älteren Stand 378f42d. Für 63270ea wurde kein weiterer Mac-Lauf gestartet. Alle 54 nativen Speicherfälle und 264 Bedienfälle für diesen Stand sind offen. Entwicklung und unabhängiger Prüfbereich teilen weiterhin einen Schreibzugang. Signierung und Zugriff auf App Store Connect sind unbestätigt. Die unabhängigen Abnahmen und ein von Apple verarbeiteter signierter interner TestFlight-Build fehlen. Alle vier Pflichtprüfungen des Hauptzweigs bleiben bestehen.
