# Von der Rückmeldung zur nächsten Aufgabe

Die Zahlen dieses Berichts gelten für den dort verlinkten Entwicklungsstand. Die [Ergänzung mit 652 neuen Fällen](fallproben.md) deckt auch die damals übrigen Stationen ab.

[App-Stand 0f943f4](https://github.com/mrdevn4ever-sys/learning-game-m/commit/0f943f48489dfb44f740d759adc3b2ed645d3659) · [Swift-Tests](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52431230556/job/162190951991) · [Abgleich der Register](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52432027032/job/162193686202) · [iPad-Diagnose](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52432289904)

## Zwei Beispiele für die erste Klasse

**Drei Brücken.** Nach der Frage zum längsten Weg öffnet «Zwei Aufgaben vergleichen» eine weitere Übung zur selben Lehrplanstufe MA.2.A.1.b. Dort fährt das Kind den Rand zweier Figuren nach. Die Aufgabe übt einen weiteren Aspekt der Stufe. Sie ist keine Diagnose, warum jemand die falsche Weglänge gewählt hat. Wer den Tipp öffnet, zur Station zurückkehrt und die Übung nochmals aufruft, findet denselben Arbeitsstand wieder. Die Antwort zur Brücke und ihr Termin bleiben erhalten.

**Hat jedes Tier einen Platz?** Für MA.1.B.2.a sind zwei Wege hinterlegt. Nach einer abweichenden Antwort oder einer benutzten Hilfe steht das Aufgabenpaar vorn. Nach einer passenden Eingabe ohne Hilfe erscheint die Kurzaufgabe zuerst. Hat das Kind bereits mit einer davon angefangen, steht diese vorne. «Weitere Übungen» öffnet die übrigen Möglichkeiten.

Die [Entscheidung](../../produkt/Packages/Sources/TaskEngine/Stationsplus.swift) berücksichtigt auch Unsicherheit, den eigenen Übungswunsch und offene praktische Vergleiche. Ein neuer Stationsversuch oder ein offenes zweites Blatt sperrt den alten Verweis. Für eine bereits angefangene Übung zählt ihr eigenes Heft. Das Öffnen des Hinweises erzeugt keine Antwort.

## Welche Übungen zur Verfügung stehen

Die [Tabelle](stationsplus.tsv) enthält eine Zeile je Verbindung mit Klasse, Kanton und der Fundstelle der Station. Die Stufenangabe gilt für den Ausgangspunkt. Der Registervergleich kann die fachliche Gleichwertigkeit zweier Aufgaben nicht beurteilen.

| Angebot | Verbindungen in beiden Profilen zusammen |
|---|---:|
| Deutsch und Mathematik mit je zwei offenen Aufträgen | 658 |
| Wortkarten in den Richtungen Verstehen und Schreiben | 496 |
| Satzbau | 248 |
| Forscherfälle derselben Klasse und Stufe | 172 |
| Kurzaufgaben aus den Tageszielen | 285 |
| **Gesamt** | **1’859** |

Je Profil haben 629 von 1’281 Stationen mindestens einen solchen Anschluss. In Luzern ergeben sich 929, in Bern 930 Verbindungen. Die 652 übrigen Stationen je Profil haben weiterhin ihre Kontrollfrage, ihre zweite Aufgabe und ihre bisherigen Hilfen. Die 1’859 Verbindungen sind keine zusätzlichen Lektionen. Ein Forscherfall mit derselben Kennung in einem anderen Schuljahr wird nicht vorgeschlagen.

| Klasse | Stationen LU | Wege LU | Stationen BE | Wege BE |
|---|---:|---:|---:|---:|
| 1 | 106 | 111 | 106 | 111 |
| 2 | 88 | 94 | 88 | 94 |
| 3 | 99 | 149 | 98 | 146 |
| 4 | 96 | 146 | 97 | 150 |
| 5 | 124 | 224 | 124 | 224 |
| 6 | 116 | 205 | 116 | 205 |
| Gesamt | 629 | 929 | 629 | 930 |

In Deutsch (148), Mathematik (181) und den beiden Fremdsprachen (je 62) hat jede Station mindestens einen solchen Weg. Die übrigen Fächer haben bereits separate praktische Aufgaben in den Stationen. Der folgende Vergleich zeigt nur den zusätzlichen direkten Wechsel zu den hier genannten Übungen. Die sechs Zahlenpaare gelten jeweils in beiden Kantonen.

| Bereich | Mit direktem Wechsel | Ohne diesen Wechsel | Alle Stationen |
|---|---:|---:|---:|
| Natur, Mensch, Gesellschaft | 101 | 250 | 351 |
| Bewegung und Sport | 16 | 150 | 166 |
| Musik | 12 | 116 | 128 |
| Bildnerisches Gestalten | 13 | 65 | 78 |
| Textiles und Technisches Gestalten | 15 | 49 | 64 |
| Medien und Informatik | 19 | 22 | 41 |

Die 26 Verbindungen zu fachübergreifenden Aufgaben aus «Zusammenleben und Umwelt» sind in den Kurzaufgaben enthalten. Die [Einzelübersicht der übrigen Stationen](stationsplus-ohne.tsv) lässt sich nach Klasse und Stufencode filtern.

[Die Swift-Tests](../../produkt/Packages/Tests/TaskEngineTests/StationsplusTests.swift) vergleichen beide Reihenfolgen für alle 2’562 Registereinträge. Die Kurzaufgaben beziehen alle elf Lernbereiche ein. Der [gesonderte Abgleich](../../steuerung/werkzeuge/lernreise/stationsabgleich/stationsplus.py) leitet die Tabellenzeilen aus den Stufen- und Übungsverzeichnissen sowie den älteren Falltexten ab. Er verwirft zu jeder Zeile eine falsche Klasse und ein falsches Ziel, ausserdem eine fehlende, eine zusätzliche, eine ersetzte und eine verkürzte Zeile.

## Vor einer Wiederholung

Bei «Heute wiederholen», der Stationsliste und dem Vorschlag kann eine neue Kontrollfrage eine noch erreichbare zweite Arbeit verdrängen. Deshalb erscheint vor diesem Wechsel eine Wahl. Bis zum Termin steht das Datum dort. Ab dem Termin ist der zweite Auftrag ohne Lösung erreichbar. Die frühere Antwort wird nur auf Wunsch sichtbar. Bei einer unklaren Gerätezeit gibt es keinen automatischen Start. «Zurück» ändert keinen Eintrag.

Wer die erste Frage bewusst neu beginnt, kann den alten zweiten Auftrag anschliessend nicht mehr verdeckt abrufen. Ein bereits begonnener zweiter Versuch wird fortgesetzt. Nach dem Abschluss bleibt die erste Frage fällig, bis das Kind sie selbst wiederholt. Bei «Hier weitermachen» bleibt der letzte offene Titel auch dann sichtbar, wenn er nicht zum bisherigen Suchwort passt.

## Selbst schreiben

- Bei 18 deutschen Kontrollfragen kennt die App [68 weitere kurze Schreibweisen](../../produkt/Packages/Sources/TaskEngine/Stationsantwort.swift), darunter auch entsprechende Gegenantworten. Bei «Stern» gilt «St», bei «Spiel» gilt «Sp». Die Schreibung «st» bleibt hier offen. «Nicht N» wird nicht als «N» gelesen.
- Bei «Farbfelder im Fenster» passt auch «6/16». «1/4» entspricht der anderen Antwort «2/8». Bei «Ein Teil vom Teil» passt «2/12» ebenso wie «1/6». Ein unbekannter Bruch, ein weiterer Term oder ein Nenner von null führt zu keiner Bewertung. Die Zahlenteile dürfen jeweils bis zu sechs Ziffern enthalten.
- «Wieder selbst schreiben» holt nach dem Öffnen der beiden Tasten das Eingabefeld zurück. Der bisherige Entwurf bleibt auf dem offenen Blatt. Beim erneuten Anzeigen sind die Plätze gleich, eine alte Markierung ist gelöscht. Die App vermerkt, dass die Antwortmöglichkeiten bereits sichtbar waren. Bei einer sonst passenden Eingabe schlägt sie eine frühere Wiederholung vor. Bereits fällige Termine bleiben erhalten.
- Die Hilfe für den Mittelwert in Klasse 6 nennt passende grösste Werte für vier positive ganze Zahlen mit Summe 20, kleinstem Wert 1 und Spannweite über 13. Für 15, 16 und 17 bleiben zwei positive mittlere Zahlen möglich. Bei 18 wäre nur noch eine Einheit für beide übrig.

## Grenzen der Prüfung

Die [Bedienproben](geraetecheck.md) für Entwürfe, Ton, VoiceOver und Rückkehr sind offen. Die festen Antworten und die Auswahl der nächsten Aufgabe ersetzen keine fachliche Zweitprüfung. Der Text einer freien Eingabe wird durch diese Änderungen weder automatisch ins Heft kopiert noch an einen Dienst geschickt.
