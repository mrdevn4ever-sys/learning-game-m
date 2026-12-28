# Im Wortschatz mit einer kurzen Runde üben

[Produkt b24720b](https://github.com/mrdevn4ever-sys/learning-game-m/commit/b24720bd31980e0a96b50553c3535beed6573340) · [Paketlauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52334404852/job/161861415861) · [Vergleich der Termine](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52334728108) · [Aufteilung der Gerätefälle](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52335720081/job/161865894448) · [iPad-Lauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52335923558)

## Beispiel aus Luzern

1. Das Bildprofil öffnen, die 3. Klasse wählen und «Zu den Fächern» antippen. Über Englisch zu «Mein Wortschatz» gehen. Die Richtung «Verstehen» lassen.
2. «touch» suchen. Die [Runde](../../produkt/Packages/Sources/TaskEngine/Wortrunde.swift) verwendet die aktuelle Auswahl. Eine Runde enthält bis zu fünf Karten mit verschiedenen Vorderseiten. Zuerst kommen fällige, dann neue Ausdrücke. Bereits geplante Karten lassen sich auch vorher einzeln öffnen.
3. «beruhren» eintragen. Der Vergleich zeigt bei «berühren» den Unterschied am vierten Zeichen. Im Rückblick führt «Ausdruck schreiben» nochmals zur Karte. Der weitere Versuch speichert keine neue Antwort.
4. Wer «berühren» beim ersten Vergleich schreibt, kann im Rückblick den Ausdruck in einen neuen Satz einsetzen. Bei einem anderen Wortlaut bleibt die Bedeutung offen. Beim Nachschauen bietet die App einen weiteren Schreibversuch an.
5. Für die Gegenrichtung «Selbst schreiben» gilt ein eigener Termin. Im deutschsprachigen Bern ist in der 3. Klasse Französisch die erste Fremdsprache. Ab der 5. Klasse stehen beide Sprachfächer zur Verfügung.

Die [Ansicht](../../produkt/App/Chnobel/Views/WortkartenView.swift) hält die Auswahl bis zum Ende der Runde fest. Der bestätigte Karteneintrag gehört ins Sprachjournal. Die aktuelle Runde und der freiwillige Versuch sind flüchtig. Nach dem Verlassen oder einem Neustart wird die nächste Auswahl aus dem Heft ermittelt. Die Runde setzt bei einer Abweichung von Kanton, Klasse, Fach, Richtung oder bisheriger Eintragsfolge keine fremde Auswertung fort.

## Was morgen wiederkommt

Ein Kind deckt am Montag um 10 Uhr eine Wortkarte auf. Die nächste Wiederholung ist 24 Stunden danach vorgesehen. Eine halbe Stunde später schreibt es den Ausdruck wie auf der Karte. Dieser Vergleich bleibt sichtbar und der Termin am Dienstag bleibt bestehen. Wenn der erste Wortlaut passt, ist zunächst eine Wiederholung nach 72 Stunden vorgesehen. Wird die Karte am selben Tag zum Nachschauen geöffnet, kann die Wiederholung früher stattfinden.

Das [Sprachjournal](../../produkt/Packages/Sources/TaskEngine/Sprachjournal.swift) leitet die Termine aus den vorhandenen Schritten ab. Für einen frühen Versuch gilt der frühere der beiden Zeitpunkte. Ein neuer Versuch ab der Fälligkeit setzt eine neue Frist. Eine Zeitkorrektur macht frühere Angaben unsicher. Ein neuer Vergleich nach der Korrektur liefert wieder einen Ausgangspunkt. Zeiten sind Sekundenabstände nach Geräteuhr.

Bei einem [Satzpaar](satzbau.md) gilt der erste bestätigte Satz als Beginn. Solange der zweite fehlt, bietet die App die Fortsetzung an. Beginnt ein Paar vor dem Termin und endet danach, ist die Wiederholung gleich nach dem zweiten Satz fällig. Eine Zeitkorrektur zwischen beiden Sätzen lässt den Zeitpunkt offen. Die Regel verändert keine früheren Antworten und führt keine neue gespeicherte Datenart ein.

## Kontrollierte Wiederholungen

Die [Vergleichsprobe](../../steuerung/werkzeuge/lernreise/sprachzeiten/Sprachzeiten.swift) hat auf beiden Ständen die gleichen Eingaben an die kompilierten Pakete übergeben. Die Auswertung vergleicht den Zustand vor und bei der Fälligkeit sowie beim Satzpaar direkt nach dem zweiten Satz. Eine Zeile zählt einen Versuch, auch wenn mehr als ein Prüfpunkt abweicht.

| Gegenstand | Konstellationen | [Abweichungen auf da7125f](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52334728108/job/161862494351) | [Abweichungen auf b24720b](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52334728108/job/161862494939) |
|---|---:|---:|---:|
| Wortkarte mit zweitem Vergleich | 49’600 | 22’816 | 0 |
| Satzpaar erneut begonnen | 1’984 | 992 | 0 |

- [Wortkarten](../../produkt/Packages/Tests/TaskEngineTests/WortterminTests.swift) mit 248 Codes, zwei Richtungen, je fünf Ergebnissen beim ersten und zweiten Vergleich sowie vier Zeitpunkten.
- [Satzpaare](../../produkt/Packages/Tests/TaskEngineTests/SatzterminTests.swift) mit denselben 248 Codes, zwei Ausgangsfristen und vier Lagen zum Termin. Zusätzliche Prüfungen zu Hilfe, Unterbrechung, Rückstellung der Uhr und Neustart.
- [Wortrunden](../../produkt/Packages/Tests/TaskEngineTests/WortrundeTests.swift) mit 2’480 Zuordnungen zu weiteren Übungen, getrennten Profilangaben, veränderter Reihenfolge und ungültigen Zeiten. Die 2’480 Zuordnungen gehören nur zum neuen Paketlauf.

Beide Vergleichsläufe haben dieselbe Swift-Datei mit SHA-256 `df2f4ca0911dfd356ea35d86775636a4365f7a2f34fbe0414cf00037f518df1f` verwendet. [Ablauf](https://github.com/mrdevn4ever-sys/learning-game-m/blob/96cbb88277d46b15a33b08b3c6796d7a2692f402/.github/workflows/geraeteprobe.yml) und [Abgleich des gespeicherten Prüfprogramms](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52335720081/job/161865894448). Die alten Abweichungen sind ausdrücklich als Befund festgehalten. Das Ergebnis betrifft die festgelegte Terminregel. Wie viel ein Kind dadurch behält, ist offen.

## Was der iPad-Lauf prüfen muss

| Früherer Befund oder neue Aufgabe | Bedienweg |
|---|---|
| [Suche nach Englisch nach dem Klassenwechsel](https://github.com/mrdevn4ever-sys/learning-game-m/blob/b24720bd31980e0a96b50553c3535beed6573340/produkt/App/ChnobelUITests/LernmaterialUITests.swift#L1908) | Erst die gespeicherte Auswahl anzeigen, über «Zu den Fächern» zur Fachüberschrift gelangen und die frühere Wortkarte öffnen. Nach dem Neustart die abgegebene Richtung prüfen. |
| [Starttaste der Kurzaufgabe](https://github.com/mrdevn4ever-sys/learning-game-m/blob/b24720bd31980e0a96b50553c3535beed6573340/produkt/App/ChnobelUITests/LernmaterialUITests.swift#L2920) | Von der Empfehlung ins eigene Vollbild, eine Eingabe beim Abbrechen der Schliessanfrage erhalten und nach der Rückkehr die offene Korrektur finden. Nach dem Neustart müssen erster Versuch und Korrektur im Rückblick getrennt bleiben. |
| [Einzelne Karte aus der Suche](https://github.com/mrdevn4ever-sys/learning-game-m/blob/b24720bd31980e0a96b50553c3535beed6573340/produkt/App/ChnobelUITests/LernmaterialUITests.swift#L4719) | Im Übungsrückblick die Schreibstelle prüfen und nach einer gelungenen Korrektur zum ersten Vergleich zurückkehren. |
| [Freiwillige frühe Wiederholung](https://github.com/mrdevn4ever-sys/learning-game-m/blob/b24720bd31980e0a96b50553c3535beed6573340/produkt/App/ChnobelUITests/LernmaterialUITests.swift#L4755) | Karte öffnen, nochmals schreiben und nach Neustart den früheren Bedarf prüfen. |
| [Französische Runde in Bern](https://github.com/mrdevn4ever-sys/learning-game-m/blob/b24720bd31980e0a96b50553c3535beed6573340/produkt/App/ChnobelUITests/LernmaterialUITests.swift#L4779) | Nach dem Wechsel zur zweiten Karte bleiben deren Rückseite und Termin bis zum eigenen Vergleich verdeckt. |

Die zwei früheren Befunde stammen aus dem [älteren Simulatorlauf](ipad-zeitwerte-117.json). Die genaue Fehlerursache ist offen. Das Auslesen von Testmethoden und Bedienelementen ersetzt weder den Gerätelauf noch den unabhängigen Vergleich der Anzeigen, Ansagen und Eingaben.

## Zwei Bedeutungen im Vergleich · 3ff9d86

[Nach der Wortkarte](wortvergleich.md) kann das Kind beide Ausdrücke vergleichen, in die andere Richtung wechseln und den Ausdruck anschliessend in einem neuen Satz verwenden. Der erste Eintrag und der Termin bleiben bestehen.
