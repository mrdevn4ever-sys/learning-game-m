# Schwierige Textstellen als Fragen üben

[Produkt 4fe2e74](https://github.com/mrdevn4ever-sys/learning-game-m/commit/4fe2e7495cb2513c1172bddd25753c5f31f1d424) · [Prüfwerkzeuge 8116fe4](https://github.com/mrdevn4ever-sys/learning-game-m/commit/8116fe4bf60efc9f914da59b397d093acb632b2b) · [Messwerte und Testnamen](belegfragen-4fe2e74.json) · [13 Kriterien](abnahme.md)

## Wie das Lesen funktioniert

Ein Kind prüft drei Aussagen zu einem Sachtext. Braucht es beim zweiten Satz einen Tipp, dann kann es nach allen drei Sätzen genau diese Stelle noch einmal als Frage bearbeiten. Dazu liest es denselben Text und entscheidet, ob er die Vermutung bestätigt, ihr widerspricht oder die nötige Angabe fehlt. Vor der Wahl bleibt die Lösung verborgen. Die Hilfe beginnt bei der Textstelle und führt über einen Vergleich zur Auflösung.

Die zweite Runde enthält nur die Stellen mit Tipp, Korrektur oder aufgedeckter Antwort. Wer alle drei Aussagen gleich richtig einordnet, erhält keine weitere Runde. Nach der letzten Frage ist Schluss. Bei der Rückkehr in die ursprüngliche Wissensaufgabe bleiben die erste Rückmeldung und eine bereits geänderte Wahl erhalten. Wer vor Abschluss den Text öffnet, hat mit Beleg gearbeitet.

- Zur Eins gibt die Suche auf «Ist die Eins eine Primzahl?» einen Gegenbeleg und auf «Ich möchte wissen, warum die 1 keine Primzahl ist.» eine Erklärung aus der Karte. Eine negative Zahl oder ein Dezimalbruch darf die Antwort zur Eins nicht auslösen.
- Beim Hausblatt unterscheidet die App «Zähle auf 10» von «Zähle auf, welche …». Die vier Grundrechenarten stehen in der Erklärung zum Auftrag «Berechnen». Es gibt 14 Auftragswörter mit je zwei Beispielen.
- Im gewählten Sprachabschnitt des Elternberichts bekommt nur der jüngste Vergleich je Nachricht und Kanton einen Wiederholungstermin. Bei unstimmiger Gerätezeit bleibt der Termin offen. Der Bericht benennt die Grenzen der Aussagen über Zuhören, Aussprache und langfristiges Behalten.

## Geprüfter Umfang

[2’279 Pakettests in 198 Testsammlungen](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52681538682/job/163036540277) und [118 Werkzeugtests](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52681743983/job/163037225796) bestanden. Zu den 14 neuen Tests gehören drei zum Lesen, drei zum Hausblatt, vier zur Suche und vier zum Elternbericht. Ein Lesetest prüft alle acht Kombinationen von Stellen mit und ohne Übungsbedarf auf 120 Karten. Das ergibt 960 Durchläufe mit bis zu drei Fragen aus den vorhandenen 360 Lesefragen. Diese Zahl beschreibt die getesteten Abläufe.

[Schreibprobe](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52681538682/job/163036540248) mit 110 Zahlen und Korrektur einer Erkennung, Speicher im Arbeitsspeicher. Die zweite Ausführung verwendet die Paketmodule. [63 Gegenproben](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52681743983/job/163037226120) zur Abgrenzung der geänderten Pfade. Das [Verzeichnis der elf Gruppen](ipadfolgen-4fe2e74.json) enthält 54 Speicherfälle und 264 Bedienfälle. Für die beiden erweiterten Bedienfälle zum Mond und zum Mars liegt für 4fe2e74 eine Quellprüfung vor. Ihre Ausführung auf dem iPad ist offen.

[Zuordnung zu elf Gebieten](auftragsabgleich-4fe2e74.json) mit 64 verschiedenen Jahresaufträgen, darunter 63 mit Teilbezug und einer mit thematischem Bezug. Für Luzern und das deutschsprachige Bern sind je 60 Fach- und Klassenkombinationen sowie 25 Nachfolger erfasst. Die pädagogische Beurteilung bleibt offen.

## Apple und Betrieb

[iPad-Diagnose für 90e565d](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52668499744/job/162993748716). Vier von neun Eingabeproben bestanden. Die Fälle 2 bis 6 endeten nach 600 bis 602 Sekunden beim Xcode-Aufruf ohne ausgewertetes Resultat. Vier erreichten die Marke «offen», die freie Skizze erreichte «bereit». Die Messung belegt keine konkrete fehlerhafte Taste. Der Git-Vergleich scheiterte vor dem ersten Test am fehlenden Stand `2f419ac`. Der unsignierte Gerätebuild wurde nach 24 Minuten abgebrochen.

Der [ältere Betriebslauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52646110274/job/163017074447) gehört zu 5ce61a6. In Fall 2 und 3 war das Reiseheft beim Start noch nicht bedienbar. Der damalige Prüfer hat in allen 19 Bedienfällen unerwartete Unterknoten im Ergebnisbaum gemeldet. Die im Quelltext zugeordneten Stellen betreffen unter anderem «station-schreiben» beim Öffnen des Schreibblatts und «weiterlernen» beim Wechsel zur Startaufgabe. Die Ergebnisse lassen keine Aussage über die aktuelle Version zu.

Die Vergleichswerkzeuge brauchen `b8580c2` und `4f8bc66`. Die Gegenprobe verwendet zusätzlich `2f419ac`. Die Gerätevorlage lädt den vollständigen Verlauf und prüft alle drei Stände vorab. Beim Gegenversuch mit einem flachen Klon fehlten alle drei. [Prüfung aller drei Vorgänger mit 112 bestandenen statischen Tests](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52683806738/job/163044007448) unter Linux. Zusätzlich prüft [verlauf.py](../../steuerung/werkzeuge/lernreise/ipadfolgen/verlauf.py) die beiden Vorlagen, vier absichtlich veränderte Fassungen und acht Git-Aufrufe.

[Geräteprüfung für 4fe2e74](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52683928229) · Stand 05:06:47 UTC · pending. Die Eingabeprobe umfasst neun Fälle. Das Zeitlimit für eine bestandene Eingabeprobe bleibt bei 600 Sekunden. Bei Überschreitung darf die Beobachtung bis 900 Sekunden dauern. Auch ein nachträglich beendeter Fall bleibt dann rot. Eine Liste fester Bedienelemente begrenzt die Ausgabe auf Aktionsart, Kennung und Zeitpunkt der letzten erkannten Schritte. Fehlen diese Markierungen, ist kein Rückschluss auf die letzte Taste zulässig. Für den anschliessenden unsignierten Gerätebuild sind 55 Minuten vorgesehen. Die Prüfung auf die richtige Geräteplattform und die Programmkennung bleibt bestehen. Die 38 TestFlight-Werkzeugtests verwenden künstliche Antworten und Prüfdaten.

| Früherer Produktstand | Abfrage am 30. Dezember 2026 in UTC | Ergebnis oder laufender Schritt |
| --- | --- | --- |
| [90e565d · Apple Silicon](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52668224606) | 05:05:35 | cancelled |
| [90e565d · Intel](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52668499744) | 05:05:36 | failure |
| [8a86565 · Intel](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52672164253) | 05:05:37 | iPad-Simulator starten und Testprojekt bauen |
| [8454ea7 · Apple Silicon](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52677180660) | 05:05:38 | Neun gezielte iPad-Proben zur Eingabe und zum Öffnen ohne Freigabe |
| [9e4e2c9 · Apple Silicon](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52680196858) | 05:05:39 | pending |

Der [ursprüngliche Fehlerbericht](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52267923239/job/161637406466) gehört zu einem früheren Stand. Weder die Unterbrüche auf Intel noch die statischen Tests bestätigen, dass die Eingabehilfe und das Zeichnen auf dem iPad funktionieren. Ein abgebrochener Auftrag ohne zugeteilten Rechner ergibt keinen Testbefund. Die unabhängige Prüfung braucht getrennte Berechtigungen und einen erreichbaren Freigabedienst. Für 4fe2e74 fehlen die vollständige iPad-Prüfung, ein bestätigter Signierzugang und der Nachweis, dass Apple den signierten internen TestFlight-Build verarbeitet hat. Die Integrationssperre bleibt bestehen.
