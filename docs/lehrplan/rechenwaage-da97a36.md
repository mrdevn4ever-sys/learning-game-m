# Wie Chnobel nachfragt und beim Rechnen hilft

[Produkt da97a36](https://github.com/mrdevn4ever-sys/learning-game-m/commit/da97a3653ea3493616c61759e19e9d83ec233af4) · [Prüfwerkzeuge 3fd0e21](https://github.com/mrdevn4ever-sys/learning-game-m/commit/3fd0e21fd21b7654c190c5140373e76c7f4c05e1) · [Gebundene Ergebnisse](rechenwaage-da97a36.json) · [Geräteplan](ipadfolgen-da97a36.json)

## Auf eine eigene Frage zurückkommen

Auf «Dauert eine Reise zum Mars genau sieben Monate?» antwortet die App aus dem Lesetext. Dieser enthält keine feste Reisedauer. Bei «Noch einfacher» bleibt diese Grenze sichtbar. «Sag es anders» lenkt den Blick auf die fehlende Angabe und den passenden Nachweis. «Zeig es mir» stellt zuerst die Frage zum Lesetext und kennzeichnet die anschliessende Übung als andere Aufgabe.

Das gilt für alle 360 Fragen zu 120 Karten. Bei einem Widerspruch nennt die App die passende Stelle, bei einer belegten Aussage den Grund. Jede der fünf Ansichten bleibt mit der ausgewählten Karte verbunden. Der Rückweg zur Frageliste bleibt auch bei einer eingetippten Nachfrage zur gleichen Karte erhalten. Der Fund ist auf das hinterlegte Material beschränkt.

## Was bedeutet das Gleichheitszeichen?

Im Hausaufgabenblatt und in der Fragehilfe lässt sich zum Beispiel **8 + 4 = ? + 5** öffnen. Die App vergleicht nach der Eingabe die beiden Seiten.

| Eingabe | Links | Rechts | Rückmeldung |
| --- | --- | --- | --- |
| 12 | 12 | 17 | Die 12 ist der Wert einer ganzen Seite. Die andere Seite hat noch einen zweiten Summanden. |
| 6 | 12 | 11 | Rechts ist der Wert zu klein. |
| 7 | 12 | 12 | Beide Seiten haben denselben Wert. |

Die Hilfe lenkt zuerst den Blick auf die bekannte Seite. Der nächste Schritt zeigt den Zusammenhang der Zahlen. Erst auf Wunsch folgt die Rechnung mit Probe. Die nächste Aufgabe kehrt die Seiten um und verlangt eine andere Zahl. Der Vergleich belegt das Einsetzen der Zahl. Daraus folgt keine Diagnose zur Ursache eines Fehlers.

Die Waage liest eine Lücke als Fragezeichen, Unterstrich oder leeres Quadrat. Pro Seite sind eine Zahl oder zwei Zahlen mit Plus oder Minus vorgesehen. Die gegebenen Zahlen haben bis zu drei Ziffern. Die Eingabe der Aufgabe ist auf insgesamt sieben Ziffern begrenzt. Der gesuchte Wert und der Zielwert sind nicht negativ. Die Antwort kann vier Ziffern mit oder ohne gültige Tausendergruppierung haben.

Die kurze Rechenhilfe versteht jetzt auch «Wie viel ergibt 17 geteilt durch 5?» und «Was ist 7 mal 6?». Die Hilfe bei zu grossem Rest lässt die Zahl der Gruppen nachprüfen. Nach einer Subtraktion mit negativem Ergebnis verlangt die Folgeaufgabe wieder ein negatives Ergebnis. Brüche, Uhrzeiten, Hilferufe und Kontaktangaben behalten ihre eigenen Wege.

## Entwicklungsprüfung vom 30. Dezember 2026

| Nachweis | Ergebnis |
| --- | --- |
| [Swift-Pakete](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52635375972/job/162883712524) | 2’125 Tests in 198 Testsammlungen bestanden. 15 neue Tests zu Quellenfragen, Rechenwörtern und Lücken. |
| [Gegenrechnung](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52636019433/job/162885845164) | Eine Million Ausgangsaufgaben samt Folgeaufgaben bestanden. In 3’367 Ausgangsaufgaben ist null die gesuchte Zahl. |
| [Inhalt und Zuordnung](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52636596300/job/162887774724) | 79 Tests der iPad-Werkzeuge bestanden. Die 250 UI-Fälle und 54 nativen Fälle sind auf elf Gruppen verteilt. Diese Zuordnung verwendet auch künstliche Xcode-Antworten. |
| [Vergleich mit der Basis](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52636596300/job/162887774153) | 21 geänderte und 2’416 zusätzliche Pfade. 63 Gegenproben bestanden. [Bereiche](spannen-da97a36.json) und [Swift-Texte](swifttexte-da97a36.json). |

Die [Gegenrechnung](../../steuerung/werkzeuge/lernreise/waage/Probe.swift) bildet alle Tripel von 0 bis 99 auf eine Aufgabe ab. Sie bestimmt den Sollwert vor der Übergabe an die App, prüft die passende Zahl und die um eins erhöhte Eingabe und vergleicht die angezeigten Seiten. Für die Folgeaufgabe ermittelt sie die Lösung direkt aus dem angezeigten Term, indem sie die Differenz der beiden Seiten bei null und eins auswertet. So fallen auch eine gleichbleibende Lösung, eine zweite Lücke oder eine unlösbare Folgeaufgabe auf. Die Stichprobe sagt nichts zur Lernwirkung bei Kindern.

## Stand der iPad-Prüfung

Die [gezielte Diagnose](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52636698151) umfasst vier Betriebsproben und neun Bedienfälle. Dazu gehören beide Zugänge zur Rechenwaage sowie die zwei früheren Fehler beim Deutschblatt und bei der Skizze aus [Lauf 106c](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52267923239). Das Ergebnis steht aus.

In [Gruppe 8 eines älteren Laufs](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52312598265/job/162829675504) war ein Testfall im Apple-Bericht kein Blattknoten. Die Konsole meldete für 21 UI-Fälle ein erfolgreiches Ende. Das reicht für den Befund des gesamten Laufs nicht aus. Die neue Diagnose benennt künftig die Position und die Kategorie der Unterknoten. Der ursprüngliche Abbruch bleibt bestehen. Eine Laufzeitwarnung ist eine mögliche, bisher unbestätigte Ursache.

Der vollständige Apple-Lauf, der unabhängige Bildschirmabgleich, die verdeckten Prüfungen und der signierte, verarbeitete interne TestFlight-Build sind offen. Es gibt keine Integrations- oder Auslieferungsfreigabe.
