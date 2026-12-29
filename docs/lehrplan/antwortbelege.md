# Wie Chnobel auf die beiden Heftantworten reagiert

[Produkt c9b5925](https://github.com/mrdevn4ever-sys/learning-game-m/commit/c9b592598ed822718c3f5cb14006d948d3906296) · [Werkzeuge](https://github.com/mrdevn4ever-sys/learning-game-m/tree/8c43e0d6c4cea5ee87773bf19d2b0d06e5b6013c/steuerung/werkzeuge/lernreise/antwortbelege) · [60 Hefte](fachfragen.md) · [Kurzbericht](antwortbelege-c9b5925.json) · [GitHub-Lauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52604601904/job/162778974618)

Für 1’281 Stationscodes in Luzern und 1’281 in Bern wurde die öffentliche Swift-Schnittstelle zweimal ausgeführt. Die beiden Ergebnisdateien waren bytegleich. Keine Kinder, keine Lerndaten aus dem Betrieb, keine Gerätebeobachtung. Die Fälle verwenden zusammengehörige Versuche und sind keine unabhängigen Stichproben.

## Welche Eingaben wurden geprüft?

Die Eingabe für Swift enthält nur Kanton, Klasse, Code und die beiden Antworttexte. Die Prüfsoftware liest separat das Heft einschliesslich der Zuordnung über die kantonalen Register. Die Texte der Hefte stammen aus der gleichen Redaktion wie die App. Der Vergleich erkennt Abweichungen zwischen den Fassungen. Ein fachlicher Fehler, der in beiden vorkommt, kann dabei unentdeckt bleiben.

| Versuch je Code und Profil | Anzahl | Was verglichen wurde |
|---|---:|---|
| Auswahl in normaler und vertauschter Reihenfolge | 10’248 | Wortlaut, tatsächlich gewählte Antwort, Urteil, Erklärung |
| Gleiche Antwort beim zweiten und dritten Versuch, mit Platzwechsel | 10’248 | Bei Fehlern erst Teilschritt, dann Vergleich und jeweils passende weitere Hilfe |
| Vierter Versuch mit dem anderen Vorschlag als Texteingabe | 5’124 | Korrektur oder neuer Fehler nach passenden Antworten |
| Eigene Eingabe mit je einem der zwei Hefttexte | 5’124 | Wortlaut oder Zahlenwert, Urteil und gegebenenfalls Hinweis zum anderen Vorschlag |
| Eingabe nach Öffnen und Schliessen der Auswahl | 5’124 | Hinweis auf die schon gezeigten Antworten in Erklärung und Bericht |
| Leerer Text, unbekannte Eingabe oder Wahl vor dem Öffnen | 7’686 | Erste zwei Eingaben beim Lesen abgewiesen, unzulässige Wahl ohne Änderung der Reise abgewiesen |

Die 35’868 Antworten waren je zur Hälfte passend und abweichend. Von den 17’934 abweichenden Antworten führten 12’810 zum ersten Hinweis, 2’562 direkt zum Teilschritt und 2’562 zum Vergleich. Die drei Abweisungen je Code ergeben zusammen mit den 14 Antworten 43’554 Fälle. Das zweite Ausführen erhöht diese Zahl nicht.

Zusätzliche Schreibvarianten in der Erklärung sind auf die Kennzeichnung und auf gleichbleibenden Wortlaut innerhalb der Fälle geprüft. Die freie Eingabe verwendet genau die gedruckten Texte. Die beiden hinteren Teile des Berichts zu den Grenzen und zur zweiten Aufgabe sind hier nicht fachlich bewertet. Für die praktischen Fächer wurde keine geleistete Arbeit angenommen.

## Herkunft und Grenzen der Belege

Die Auswertung validierte 2’562 Belege mit dem Verfahren `regeltest` im Geltungsbereich `adapter` und `synthetisch` nach [Belegstatus v1](../../produkt/vertraege/v1/belegstatus.schema.json). Jeder Beleg bezieht sich auf die 17 Eingaben zu genau einem Profil und Code. Die Prüfdateien bleiben temporär. Die Prüfsummen für die Daten, den ausführbaren Prüfadapter, die Regeln und die Ausgaben stehen im Kurzbericht. Das ausführbare Programm enthält das geprüfte Swift-Paket und den Adapter.

Je Station gibt es sechs Textziele für Frage, beide Antworten, Denkfrage, nächsten Schritt und Erklärung. Die Zuordnung erfolgt über Code, Feld und Prüfsumme des Wortlauts. 1’157 Codes kommen in beiden Kantonen vor, 124 je Kanton nur in einem. Über 1’405 Codes ergeben sich 8’430 Feldbezüge mit 8’250 verschiedenen Texten. Die Feldbezüge bleiben für die fachliche und sprachliche Prüfung offen und überschneiden sich mit früheren Textinventaren.

Die [offenen Einträge](../../steuerung/werkzeuge/lernreise/antwortbelege/textziele.py) lassen sich mit Python ab 3.11 und den [Prüfpaketen](../../produkt/werkzeuge/ci/requirements.txt) aus dem zugehörigen Quellstand rekonstruieren. Aus dem Projektstamm mit einem bisher unbenutzten Zielpfad ausführen.

```sh
python3 -B steuerung/werkzeuge/lernreise/antwortbelege/textziele.py . docs/lehrplan/antwortbelege-c9b5925.json /tmp/chnobel-c9b5925-texte.jsonl
```

Die lokal erzeugten 8’430 Einträge stimmen in der Prüfsumme mit dem Lauf überein. Fünf gezielte Änderungen an Kandidat oder Prüfsummen ergaben keine Zieldatei. Der [vollständige Ablauf](https://github.com/mrdevn4ever-sys/learning-game-m/blob/e51458bfacbedf88e858de902f50f221fec64d0f/.github/workflows/geraeteprobe.yml) führt vor der Belegprüfung auch die 14 Tests der Prüfsoftware aus.

Der [erste Vergleich](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52604099367/job/162777265800) stoppte bei MA.1.B.2.f. In der Heftprüfung waren «2 400» und «24 000» wegen des schmalen Leerzeichens fälschlich als Wortpaar eingeordnet. Der korrigierte Vergleich erkennt vollständige Dreiergruppen. Diese Korrektur betraf genau die beiden Einträge dieses Codes. Vier neue Gegenproben schützen die Abgrenzung. Der erste Lauf bleibt fehlgeschlagen.

Für die [13 Kriterien](abnahme.md) fehlen weiterhin insbesondere die unabhängige inhaltliche Beurteilung, der Bildschirm- und Tonabgleich, Gerätebeobachtungen und der verarbeitete interne TestFlight-Build. Der Paketlauf belegt keine Wirksamkeit bei Kindern.
