# Eine Lesefrage bestätigen und zum Vergleich zurückkehren

[Produkt 3d8f617](https://github.com/mrdevn4ever-sys/learning-game-m/commit/3d8f617e0fce2ccef47c297446e9af68c6479618) · [Werkzeuge 2241888](https://github.com/mrdevn4ever-sys/learning-game-m/commit/224188825ce52e80f3a60a8fea151ee5f40e831a) · [Einzelnachweise](fragenwahl-3d8f617.json) · [iPad-Plan](ipadfolgen-3d8f617.json) · [13 Kriterien](abnahme.md)

## Was passiert bei «Sonennlicht»?

Wer «Wirft der Mond Sonennlicht zurück?» eingibt, kann zuerst die Frage «Wirft der Mond Sonnenlicht zurück?» lesen oder hören. Erst nach der Wahl erscheint die Antwort mit ihrem Beleg. «Neue Frage» verwirft den Vorschlag. Fragt das Kind «Wirft der Mond gar kein Sonennlicht zurück?», bleibt die Verneinung in der vorgeschlagenen Frage erhalten. Nach der Bestätigung widerspricht der Lesetext der Aussage.

Der Vergleich berücksichtigt jeweils ein unbekanntes Wort mit mindestens vier Buchstaben. Im hinterlegten Satz muss an dieser Stelle ein grossgeschriebenes Wort aus mindestens vier Buchstaben stehen. Das erste Wort ist ausgeschlossen. Es darf ein Buchstabe fehlen, zu viel oder verändert sein, oder zwei benachbarte Buchstaben dürfen vertauscht sein. Die übrigen Wörter samt Zahlen und Zeichen müssen nach der üblichen Behandlung von Leerzeichen, Grossschreibung, «bitte» am Anfang und dem Schlusszeichen passen. Der Wortlaut stammt aus dem Lesematerial. Schutzmeldungen und genaue Treffer haben Vorrang. Die Eingabe bleibt ungespeichert. Der Vorschlag bestimmt keine Leistung.

Eine zusätzliche [Prüfung des Lesebuchs](../../steuerung/werkzeuge/lernreise/lesefragen.py) zählt 1’060 Wortpositionen über alle 360 Fragen. Wird je eines dieser Wörter ausgelassen und sein Platz markiert, ergibt jedes der 1’060 Satzmuster genau eine Frage. Diese Prüfung betrachtet nur den Wortlaut. Wie die App auf eine Eingabe reagiert, prüfen die Swift-Tests. Aus dem Projektordner lässt sich die Zählung mit `python3 -I -B steuerung/werkzeuge/lernreise/lesefragen.py` wiederholen.

## Wie heisst «Bitte» auf Englisch?

Bei «Bitte» kann das Kind zwischen «please» und «a request» wählen. Bei «eine Bitte» erscheint die zweite Bedeutung. Für Französisch gibt es «s’il te plaît» und «une demande». Das Wort zum Anhören bleibt von der deutschen Erklärung getrennt. Auf den ergänzenden Seiten folgt auf einen Bleistift als Beispiel die eigene Bitte um einen Apfel. Einträge setzen eine zugängliche Seite im jeweiligen Sprachunterricht voraus.

## Zwei Karten vergleichen

Wer eine der beiden Karten im Vergleich öffnet, kann mit der ursprünglichen Reihenfolge und den bereits geöffneten Hilfen zurückkehren. Der Rückweg gehört zur ausgewählten Karte. Nach «Jetzt selbst ausprobieren» springt die bereits offene Aufgabe an ihren Anfang zurück. Der Zeichenbereich bleibt dabei erhalten, der Lösungsvergleich schliesst sich. Beim Prüfen eines Texts weist auch die Vorlesefassung darauf hin, dass eine Aussage falsch sein kann. Zum Schluss liest sie die Frage zum Übertragen vor.

## Ausgeführte Prüfungen

| Prüfung | Ergebnis und Grenze |
| --- | --- |
| [Swift-Pakete](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52665776243/job/162984880399) | 2’222 Tests in 198 Gruppen bestanden. Zwölf neue Tests für die Frageauswahl, die Wortbedeutungen, den Vergleich und die Ansage. |
| Lesefragen | Für jede der 360 Fragen auf 120 Karten wurde ein Wort mit einem zusätzlichen Buchstaben geprüft. Der Vorschlag enthält die Originalfrage. Weitere Einzelfälle prüfen Dreher, Bestätigung, Kanton und Stufe, Hausaufgabe, Anhänge, Zahlentausch und Schutzmeldungen. |
| [Schreibprobe](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52665776243/job/162984880079) | 110 Zahlen und Berichtigung von 16 auf 15. Wechsel, Rücknahmen, Neustart, Abbruch und Speicherfehler mit nachgebildetem Speicher. |
| [Inhaltsprüfung und Werkzeuge](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52666018744/job/162985691801) | 118 Werkzeugtests. Die [fachliche Zuordnung](auftragsabgleich-3d8f617.json) enthält 64 unterschiedliche Aufträge in elf Gebieten. Pro Kanton sind 62 Aufträge, 60 Fach- und Klassenkombinationen sowie 25 Nachfolger verknüpft. Eine unabhängige Bewertung der Tiefe bleibt offen. |
| [Erhaltung und Grenzen](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52666018744/job/162985691313) | 2’576 geprüfte Pfade im Vergleich, davon 21 geänderte Bestandspfade. 63 Gegenproben. |
| Apple-Vorbereitung | 38 lokale Tests mit künstlichen Antworten. Für die drei Vorlagen wurden 13 identische Stellen zur Gerätewahl und vier Aufrufe mit künstlichen Inventaren geprüft. |

Die [erste Prüfung](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52664636389) lehnte den Umlaut in einer neuen Testkennung ab. Der Name verwendet jetzt «ue». Das vorgeschriebene Format, die Testzahl und die Prüfgrenzen blieben erhalten. In der [zweiten Probe](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52664863369) fehlte beim positiven Beispiel das Satzende «zurück». Der Test prüft jetzt getrennt, dass der unvollständige Satz keinen Vorschlag ergibt und dass der ganze Satz mit einem Tippfehler die Originalfrage anbietet.

## iPad und Freigabe

Auf [22a404f](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52575580835) sind sieben Gruppen mit 168 Bedienfällen ausgewertet. 19 waren erfolgreich, 149 scheiterten. 129 Fehler traten beim Öffnen der Lernreise auf. In [Gruppe 8](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52575580835/job/162951318721) scheiterte der Skizzentest schon beim Öffnen des Schreibblatts in [Zeile 1929](https://github.com/mrdevn4ever-sys/learning-game-m/blob/22a404f789e86d4bfb61018ab1a8210b6ba51a6e/produkt/App/ChnobelUITests/LernmaterialUITests.swift#L1929). Bis zur Stiftbewegung kam der Test dort nicht. Der Fehlerort allein belegt keine Ursache.

Bei den [neun iPad-Proben zu 8a79169](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52655175540/job/162949764789) bestanden die zwei Prüfungen für fehlende und doppelte Testkennungen. Sechs Versuche erreichten den Profilknopf nicht. Bei fünf davon war die App zuerst im Vordergrund. Der siebte Fehler betraf das Öffnen des Schreibblatts. Die beiden Fälle aus der [Fehlermeldung](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52267923239/job/161637406466) scheiterten hier bereits vor den damals beanstandeten Eingaben. Für die [Proben zu 03094be](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52663310449) meldete GitHub «queued» um 02:57 UTC. Für 3d8f617 sind die 54 Speicher- und 264 Bedienfälle zugeordnet. Die Ausführung im Apple-Simulator fehlt auf diesem Stand.

Für die unabhängige Prüfung fehlen getrennte Berechtigungen und der Freigabedienst. Der Signierzugang und ein von Apple verarbeiteter interner TestFlight-Build dieses Stands sind nicht nachgewiesen. Die Integrationssperre bleibt bestehen.
