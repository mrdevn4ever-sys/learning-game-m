# Eine Frage wiederfinden und einen Bauplan verbessern

[Produkt 4d66fdf](https://github.com/mrdevn4ever-sys/learning-game-m/commit/4d66fdfdaedb772c58e338cf866154859ee6f1bb) · [Prüfwerkzeuge 85803e0](https://github.com/mrdevn4ever-sys/learning-game-m/commit/85803e03ccfbd398c79fce4d44172a26b0908e6f) · [Ergebnisse](frageliste-4d66fdf.json) · [Geräteplan](ipadfolgen-4d66fdf.json) · [13 Kriterien](abnahme.md)

## Von der Kapellbrücke zur nächsten Frage

Unter «Fragen entdecken» zeigt die Taste «Themenbereich» die aktuelle Auswahl. «Unterwegs in der Schweiz» umfasst fünf Themen mit 15 Fragen. Wer in Luzern eine Frage öffnet und zum Nadelwehr weiterblättert, findet nach dem Vergleich die ursprüngliche Frage markiert wieder. Beim Wechsel zu Mathematik werden die alten Gruppen geschlossen. Alte Tasten können keine Frage aus der vorherigen Listenfassung öffnen.

Das Modell wurde bei allen 120 Karten zweimal durchlaufen, einmal über die Gesamtliste und einmal über den jeweiligen Bereich. Weitere Prüfungen betreffen offene Gruppen in Luzern und Bern, den erneuten Aufruf des aktuellen Bereichs, veraltete Eingaben, falsche Gruppenzuordnungen und eine frische Ansicht. Die Bedienung mit Bildschirmleser ist noch zu bestätigen.

## Warum rutscht die Karte aus der Hülle?

Das erste Feld liegt direkt unter dem Auftrag. Die übrigen Felder sind über das Sprungmenü erreichbar. In Klasse 2 hilft eine Papierprobe dabei, zwischen Boden und Deckel zu unterscheiden. Wenn die Karte unten herausrutscht, verweist die Rückmeldung auf den Boden. Die nächste Planung lässt sich Feld für Feld mit der ersten vergleichen. Der Vergleich nennt auch die Herkunft aus einer Vorlage. Ob das Kind eine Hülle gebaut hat, bleibt unbekannt.

Die vier zusätzlichen Prüfungen im Bauatelier betrachten die zwölf praktischen Anleitungen, die sichtbare Wahl nach einer Rücknahme, die Prüfstelle in allen 232 Plänen und die Herkunft der Werte im Vergleich. Bei der Kontrasttafel markieren Symbol, Text und Auswahlmerkmal die gewählte Farbe. Das Urteil über das Bild ist erst nach einer Änderung des Bildes neu nötig.

## Bezug zum früheren iPad-Lauf

Im [Xcode-Bericht von ca10299](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52249203870/job/161576260036) stehen 200 bestandene und zehn fehlgeschlagene Fälle bei 210 Prüfungen. Beim Themenfilter folgten auf das Öffnen zwölf Wischversuche. Beim Bauplan scheiterte der erneute Zugriff auf das zuerst gefundene Element. Die Beobachtungen zeigen die Fehlerstellen. Sie beweisen weder die technische Ursache noch eine Behebung.

| Beobachtung | Zeile bei ca10299 | Beginn der Methode bei 4d66fdf | Position in der Einzelprobe |
|---|---:|---:|---:|
| Bildhinweis nach Kantonswechsel | 111 | 906 | 12 |
| Skizzenfeld nach Öffnen | 775 | 2172 | 4 |
| Deutschaufgabe beim Wiederaufruf | 1686 | 4114 | 16 |
| Dunkelblau als aktuelle Farbe | 975 | 2531 | 22 |
| Feld im Bauplan | 2104 | 5940 | 23 |
| Themenfilter zur Schweiz | 1858 | 4541 | 24 |
| Leere Wiederholungsliste | 1719 | 4165 | 17 |
| Bildhinweis nach Sprachwahl | 162 | 970 | 25 |
| Quelle zum Mondbeispiel | 649 | 1762 | 5 |
| Antwort bei der ersten Fahrt | 67 | 50 | 13 |

Die Fahrt gehört zu LernreiseUITests.swift, die anderen Methoden zu LernmaterialUITests.swift. Alle zehn sind auch Teil des vollständigen Inventars. Die beiden neuen Tests für Frageliste und Bauplan stehen in den Gruppen 10 und 11. Sie ergänzen die bisherigen 312 Fälle. Die [ursprüngliche Meldung](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52267923239/job/161637406466) betrifft eine andere Revision.

Die [sechste Gruppe von 55092a9](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52300012603/job/162708796547) meldet getrennt davon 17 bestandene und drei fehlgeschlagene Bedienfälle. Die betroffenen Stellen prüfen die Erreichbarkeit beim Wegwechsel, die Rückmeldung beim Selbstschreiben und den Aufruf einer anderen Kurzaufgabe. Für das Entenbeispiel ist im jetzigen Katalog die 2 die passende Zahl. Bei der anderen Aufgabe wartet der aktuelle Test vor dem Antippen auf Titel und Beschriftung. Die Bedienung der drei Fälle im neuen Stand bleibt unbestätigt.

## Nachweise und Grenzen

[2’165 Pakettests in 198 Gruppen](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52649330324/job/162930443116) bestanden. Die [Lerninhalte und Prüfwerkzeuge](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52649644005/job/162931493390) bestanden unter anderem 97 Tests der Geräteabläufe und 79 simulierte Auswertungen für 25 ausgewählte Bedienfälle. Die [Pfadprüfung](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52649644005/job/162931493078) umfasste 2’496 Pfade und 63 Gegenproben. Die Exportwerkzeuge bestanden 26 lokale Tests mit künstlichen Daten. Keine dieser Proben prüft den Apple-Account oder erstellt einen signierten Build.

Beide Vorlagen wurden als YAML und ihre 60 Shell-Schritte syntaktisch geprüft. Der [Auftrag für die 25 Einzelproben](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52650220535) wurde angemeldet. Ein Ergebnis ist noch offen. Die [Geräteanleitung](geraetecheck.md) nennt die ergänzenden Prüfungen zu Schriftgrösse, Fokus und Bedienung. Weder eine Zusammenführung noch eine Verteilung ist freigegeben.
