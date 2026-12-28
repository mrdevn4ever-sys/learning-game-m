# Zwei Ausdrücke unterscheiden

[App 3ff9d86](https://github.com/mrdevn4ever-sys/learning-game-m/commit/3ff9d8698b9f30959ad20d72afbec580d9b8b8fa) · [Swift und Quellprüfung](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52398062278/job/162079180361) · [Vergleich der Kataloge](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52399186956/job/162082994699) · [Apple-Diagnose](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52399438621)

## Was das Kind sieht

Auf der [Wortkarte](wortrunde.md) erscheint «Zwei Ausdrücke unterscheiden» erst nach der bestätigten ersten Beobachtung. Die Übung beginnt in der gewählten Sprachrichtung. Das Kind liest zum Beispiel «touch» und wählt zwischen «berühren» und «zeigen». Nach der Wahl stehen beide Wortpaare untereinander. Der Tipp lädt dazu ein, zuerst auf die Nase zu zeigen und sie anschliessend anzutippen. Die zweite Frage wechselt zur anderen Richtung und zum anderen Ausdruck. Die Reihenfolge der Wörter und die Plätze der Antworten variieren. Nach zwei Antworten kann das Kind auf die Karte zurückkehren oder einen [neuen Satz](lueckensaetze.md) ergänzen.

Bei «Ou» statt «Où» zeigt Chnobel, warum der Akzent die Bedeutung ändert. «At the door» und «by the door» können beide zu «bei der Tür» passen. Eine solche Erklärung ergänzt die ursprüngliche Beobachtung. Die App vergibt dafür keine zusätzliche Note und verschiebt den nächsten Termin nicht. Die freien Texte bleiben in der geöffneten Ansicht. Der Vergleich beherrscht ausgewählte Formulierungen. Ob eine andere Übersetzung im Kontext passt, kann offenbleiben.

In den Lektionen kann das Kind beide Richtungen ausprobieren, vor dem Aufdecken aber nur die Frage hören. Nach dem Aufdecken lassen sich Original und deutsche Übersetzung getrennt anhören. Ändern, Weiterblättern oder Schliessen verdeckt die alte Lösung. Für die Sprachausgabe verwendet die Ansicht ausschliesslich die Katalogtexte.

## Automatische Prüfung

| Profil | Fach | Stationskarten |
|---|---|---|
| Luzern | Englisch ab Klasse 3 | 62 |
| Luzern | Französisch ab Klasse 5 | 62 |
| Bern, deutschsprachig | Französisch ab Klasse 3 | 62 |
| Bern, deutschsprachig | Englisch ab Klasse 5 | 62 |

Die einzelne Station wird ab ihrer eigenen Klasse angeboten. Die [acht Pakettests](../../produkt/Packages/Tests/TaskEngineTests/WortvergleichTests.swift) prüfen bei 248 Karten beide Richtungen, acht Startvarianten und zwei Schritte. Das ergibt 7’936 Fragen mit je einer passenden und einer anderen Auswahl. Die Tests prüfen zusätzlich ungültige Daten, frühe, doppelte und verspätete Eingaben, Sprachgrenzen und mehrdeutige Formulierungen.

Ein [zweiter Leser](../../steuerung/werkzeuge/lernreise/wortpaare.py) liest den Katalog direkt aus der Swift-Datei. Er prüft die 248 Kennungen, beide bisherigen Kartenseiten in sechs Quelldateien und das markierte Wort im neuen Satz. Acht beschädigte Kopien müssen scheitern. Der Abgleich erkennt Zuordnungsfehler. Er beurteilt weder die Übersetzungsqualität noch die Lernwirkung.

## Noch ohne Abnahme

Für die fachliche Prüfung pro Kurs die Bedeutung im Originalkontext, weitere zulässige Übersetzungen, die Eindeutigkeit der Auswahl und die Verständlichkeit des Tipps dokumentieren. Am iPad in beiden Ausrichtungen, bei grosser Schrift und mit VoiceOver testen. Mit und ohne installierte Stimme prüfen, ob Antwort, Hinweis und Ton erst im passenden Schritt zugänglich sind. Vor und nach der Runde den ursprünglichen Eintrag und den nächsten Termin vergleichen. Dazu nur künstliche Profile verwenden.
