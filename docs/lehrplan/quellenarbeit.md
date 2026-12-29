# Was lässt sich aus dem Text schliessen?

[App-Stand 734ac4a](https://github.com/mrdevn4ever-sys/learning-game-m/commit/734ac4a6666489fc7a4953d21ce111cd7f3b4c82) · [Paketlauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52426125650/job/162173971329) · [Abgleich mit den drei Bänden](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52427151036/job/162177377893) · [Prüfung am Gerät](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52427448749)

## Am Beispiel des Mondes

1. In der Fragehilfe «Mond» suchen. Über «Woher weiss Chnobel das?» den Lesetext und seine Herkunft öffnen.
2. Den Text lesen, im Lesefenster betrachten oder vorlesen lassen. Über «Was belegt der Text? Drei Aussagen prüfen» die Übung öffnen.
3. Zu jeder Aussage wählen, ob der Text sie stützt, ihr widerspricht oder dazu eine Angabe fehlt. Die Reihenfolge der Aussagen kann sich ändern.

| Aussage | Wahl | Woran man das erkennt |
|---|---|---|
| Vom Mond kommt Sonnenlicht zu uns zurück. | Belegt | Im Lesetext steht «zurückgeworfene Sonnenlicht». |
| Der Mond wirft kein Sonnenlicht zurück. | Widerspricht | «Kein» kehrt die Aussage des Textes um. |
| Am Dienstag sehen wir einen Vollmond. | Offen | Der Lesetext erklärt die Mondphasen. Für diesen Dienstag fehlen Datum und Mondkalender. |

«Offen» ist eine Frage an den Lesetext. Ein Kind darf wissen, dass eine Aussage in Wirklichkeit stimmt, und trotzdem feststellen, dass es die nötige Information hier nicht findet.

## Hilfe und Rückmeldung

Eine unpassende Wahl löst je nach gewählter Kategorie eine Rückfrage aus. Die App prüft die Wahl. Sie leitet daraus keine Ursache für einen Fehler ab. Ein Kind kann den Text erneut lesen und sich nochmals entscheiden. Die drei Hilfen zeigen nacheinander eine kurze Fundstelle, einen Vergleichssatz und die Lösung mit Begründung. Bei der nächsten Aussage sind Wahl und sichtbare Hilfen zurückgesetzt. Ein Vergleichssatz kann bei einer weiteren Aussage helfen. Aus der Reihenfolge lässt sich deshalb keine unabhängige Leistung ableiten.

Auch in der bisherigen Übung «An einem neuen Beispiel üben» ist der kurze Text jetzt erreichbar. Wer vor dem Abschluss nachliest, sieht den Hinweis dazu auch nach dem Zuklappen. Wer erst nach dem Abschluss nachliest, verändert den Befund der Wahl nicht.

## Inhalt und Prüfung

Die [Prüftabelle](quellenfragen.tsv) nennt je Zeile die Karte, den Band, die Quelle, den Stand, den im Gerät verfügbaren Lesetext und die Fundstelle. Es folgen die drei Aussagen, die fehlende Angabe und die Prüfsumme des jeweiligen Katalogeintrags. Der Lesetext ist eine Zusammenfassung von Chnobel. Die Adresse in der Tabelle dient der redaktionellen Nachprüfung. Die Kinderansicht öffnet keine Webseite.

| Umfang | Geprüfter Zusammenhang |
|---|---|
| 24, 36 und 60 Karten | Die drei eingebetteten Bände stimmen mit den JSON-Daten und ihren datierten Verzeichnissen überein. |
| 120 Fundstellen | Jede angezeigte Stelle kommt wörtlich im Lesetext der eigenen Karte vor. |
| 360 Aussagen und 120 Erklärungen zu fehlenden Angaben | Die 480 Wortlaute sind verschieden. Die Zuordnung wird für alle sechs Anordnungen jeder Karte durchlaufen. |
| 600 vertauschte Reihenfolgen | Der Abgleich lehnt alle fünf falschen Belegungen der drei festen Antwortspalten je Karte ab. Die Reihenfolge in der Übung ist davon unabhängig. |
| 720 veränderte Felder | Die Kontrolle überprüft je Karte Quellenname, Adresse, Text, Fundstelle, fehlende Angabe und Quellfassung. |
| Vier weitere Gegenproben | In App-Text und Tabelle wird je einmal eine Zeile entfernt und eine andere doppelt eingesetzt. |

[Aufgabentexte](../../produkt/Packages/Sources/TaskEngine/Quellenaussagen.swift) · [Entscheidungen und Hilfe](../../produkt/Packages/Sources/TaskEngine/Quellenweg.swift) · [Pakettests](../../produkt/Packages/Tests/TaskEngineTests/QuellenwegTests.swift) · [Tabellenabgleich](../../steuerung/werkzeuge/lernreise/lesen/belege.py)

Die Prüftabelle und die Aussagen wurden zusammen erstellt. Die Gegenprobe erkennt veränderte Zuordnungen. Ob jeder einzelne Satz fachlich angemessen und für das Kind verständlich ist, braucht eine unabhängige Prüfung. Die Quellen wurden für diesen Abgleich aus dem bestehenden Katalog gelesen. Er bestätigt weder die heutige Erreichbarkeit der Webseiten noch eine Lernwirkung. Die Übung gehört zur lokalen Fragehilfe und erzeugt keine Note oder Eintragung im Lernstand.
