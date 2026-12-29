# Was sich beim Überarbeiten verändert hat

[App-Stand 8851142](https://github.com/mrdevn4ever-sys/learning-game-m/commit/8851142b53675afcfc433e07442c0ff13a3075ed) · [Pakettests](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52418977192/job/162149762646) · [Gegenprobe](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52420031303/job/162153351153) · [Offene Geräteprüfung](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52420329676)

## Zwei Fassungen im Hausblatt und im Schreibheft

1. Schreibe «Das Boot ist nicht rot. Es hat 2 Segel.»
2. Übernimm die erste Fassung, wenn das zweite Feld noch leer ist. Ändere sie in «Das neue Boot ist rot! Es hat 3 Segel.»
3. Öffne den Vergleich und gehe durch die Stellen. Zuerst steht eine Lücke vor «Boot». Im zweiten Satz steht eine andere Zahl. Dazwischen ändert sich mehr als das Satzzeichen.
4. Lies «ist nicht rot» und «ist rot» laut. Was müsste man an der Zeichnung ändern, damit der neue Satz stimmt? Schau jetzt auf die Segel. Passt die Anzahl noch?

Das Kind entscheidet, welche Fassung zur Aufgabe passt. Der [Vergleich](../../produkt/Packages/Sources/TaskEngine/Fassungsvergleich.swift) zeigt die Wortpositionen in beiden Texten. Eine neue oder weggefallene Stelle hat auf einer Seite eine Lücke. Für jedes der [14 Auftragswörter](../../produkt/Packages/Sources/TaskEngine/Auftragswort.swift) gibt es eine zusätzliche Rückfrage zum Auftrag. Die Beispielantwort lässt sich an jeder Stelle getrennt einblenden.

| Beobachtung | Eine Frage zum Weiterarbeiten |
|---|---|
| Ergänzung | Welche Information ist hinzugekommen? |
| Weglassung | Braucht jemand diese Angabe, um die Aufgabe zu lösen? |
| Austausch | Welches Wort sagt genauer, was du meinst? |
| Gross- oder Kleinschreibung | Beginnt ein Satz oder verwendest du ein Nomen? |
| Satzzeichen | Hörst du beim Vorlesen eine Frage oder eine Aussage? |
| Mögliche Verneinung | Gilt im zweiten Text das Gegenteil? |
| Zahl oder Rechenzeichen | Was wird gezählt oder gemessen? Welche Einheit ist gemeint? |

## Aussagegrenzen

Die Felder erlauben je 600 Zeichen und höchstens 2’400 UTF-8-Bytes. Leerraum trennt Wörter. Wiederholte Leerzeichen werden beim Vergleich zusammengefasst. Die längste gemeinsame Folge in unveränderter Reihenfolge liefert die Anker. Gibt es mehrere gleich lange Möglichkeiten, schaut die App bei einem Gleichstand zuerst im alten Text weiter. Eine Verschiebung kann dadurch als Weglassung und Ergänzung erscheinen. Die Zeichenfolge «nicht» kann zu einer Verneinung gehören, eine Ziffer zu einem Datum oder einem Namen. Die App kennt die Absicht des Kindes nicht. Bei «3.» und «3?» weist sie auf Satzzeichen hin, bei «3,4» und «34» auf die Zahl. Sie ändert nichts selbst und vergibt keine Punkte für eine Überarbeitung.

Bei einem Schutzhinweis entfallen Vergleich und Auftrag zum Erklären. Ein erkannter Hilferuf in einem kurzen Feld hat Vorrang vor dem Längenhinweis im anderen Feld. Die App durchsucht dafür höchstens die ersten 2’400 Bytes je Feld. Das ist eine begrenzte Wortprüfung. Sie erkennt weder jede Gefahr noch alle privaten Angaben. Die eigene Vorlesetaste für die Änderung verwendet feste Hinweise, Positionen und auf Wunsch das feste Beispiel. Die sichtbaren Ausschnitte sind mit VoiceOver lesbar. Die gespeicherten Texte bleiben an die bisherige freiwillige lokale Sicherung gebunden.

## Was die technische Gegenprobe abdeckt

Die [Gegenprobe](../../steuerung/werkzeuge/lernreise/hausblatt/Fassungsprobe.swift) bildet aus «Rad», «Rad.», «nicht» und «7» alle 340 Wortfolgen der Längen eins bis vier. Sie zählt alle möglichen Teilfolgen jedes Entwurfs auf. So prüft sie ohne die Matrix der App, ob die Zahl unveränderter Wörter maximal ist. Für alle 115’600 geordneten Paare kontrolliert sie Positionen, Zwischenräume und Ausschnitte und baut beide Texte in beide Richtungen wieder auf. 115’260 Paare sind verschieden. Ausserdem prüft sie die sieben Arten an Einzelbeispielen, die Aussprachevorlage mit einem Kunstwort, gleichwertige Unicode-Schreibweisen und die Grenze von 300 kurzen Wörtern.

Die [Swift-Tests](../../produkt/Packages/Tests/TaskEngineTests/FassungsvergleichTests.swift) prüfen zusätzlich mehrfach geänderte Texte, gesperrte Felder, die erneute Decodierung und 343 Kombinationen wiederholter Wörter. Die [Gerätefälle](geraetecheck.md) für Bedienung, Sprachwechsel und Sichtschutz sind noch offen. Die Gegenprobe bewertet keine Texte von Kindern und liefert keinen Wirksamkeitsbeleg.
