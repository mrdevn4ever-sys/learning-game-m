# Was brauche ich nach einer Pause noch?

[Produkt 1144266](https://github.com/mrdevn4ever-sys/learning-game-m/commit/1144266b232c82be20ff52e4065ec93f27e847c6) · [Prüfergebnisse](jahresangaben-1144266.json) · [Aufgabenlesung](../../steuerung/werkzeuge/lernreise/jahreslesung-v1.json) · [Prüfung auf dem iPad](geraetecheck.md) · [Abnahmekriterien](abnahme.md)

Wer nach einer Pause die 43 Knöpfe wieder aufnimmt, sieht vier Tütchen zu je zehn und drei einzelne Knöpfe. Das Kind entscheidet selbst, wie es sieben Knöpfe wegnimmt und den Rest prüft. Beim Rechteck steht nun direkt am Auftrag, dass Umfang und Fläche zu vergleichen sind. Welche Grösse sich ändert, bleibt offen.

## Angaben direkt am Auftrag

Von 64 [Jahresaufträgen](../../produkt/Packages/Sources/TaskEngine/Jahresfrage.swift) haben 51 eine Zusatzangabe zum zweiten Auftrag. 44 kamen seit 3a9e342 hinzu. Fünf der sieben bisherigen Zusätze haben sich geändert. Die übrigen 13 Aufträge kommen hier ohne Zusatz aus. Der erste Auftrag bleibt aufklappbar. Tipps und Beispiele haben einen eigenen Schritt.

Sechs Kontrollfragen erklären eine Voraussetzung vor der Wahl. Es geht um das ganz geleerte Tütchen, die 0 im Pixelbild, den geraden Passweg, die Anzahl der Steine, eine Figur auf der Passlinie und die Vorstellung am Morgen. Die Abendvorstellung aus dem ersten Englischauftrag bleibt für den zweiten Auftrag massgeblich.

Die [Ansicht](../../produkt/App/Chnobel/Views/PruefheftView.swift) bietet die Zusatzangabe auch zum Vorlesen an. Bei der Kontrollfrage erscheint sie wieder in der Rückschau. Nach der Bestätigung nennt der [Bericht](../../produkt/Packages/Sources/TaskEngine/Jahresmappe.swift) die «Angabe im aktuellen Heft». Das ist bei älteren Einträgen die heutige Erklärung. Daraus lässt sich nicht rekonstruieren, welche Erklärung bei der früheren Bearbeitung vorlag.

## Was die Textproben zeigten

Die Lesungen sind maschinelle Entwicklungsproben ohne eingeblendeten Lösungsschlüssel. Gerätebedienung, Lernerfolg und unabhängige fachliche Abnahme sind offen.

| Material | Beobachtung | Änderung |
| --- | --- | --- |
| 64 Kontrollfragen ohne Auswahl | Bei zehn Fragen gab es Rückfragen oder Einwände. Eine offene Frage kann mehrere sinnvolle Antworten zulassen. | An sechs Stellen die Voraussetzung zur Wahl näher beschrieben. |
| Dieselben Fragen mit zwei Optionen | Bei 37 war die Reihenfolge gedreht. Alle 64 gewählten Antworten entsprachen dem Schlüssel. Drei Hinweise zum Wortlaut blieben. | Die ursprüngliche Zuordnung der Antworten bleibt erhalten. |
| 64 zweite Aufträge im Ausgangsstand | Bei 33 fehlten der Lesung allein mit dem Auftragstext Angaben. Mit zugänglichem Erstauftrag und Kontext blieben fünf abhängig von früheren Arbeiten. | Wege ohne früheren Schneemannplan, Rollenplan, Papierhülle, Radiovorschlag oder Aushang ergänzt. |
| [Zwischenstand aa39600](https://github.com/mrdevn4ever-sys/learning-game-m/commit/aa39600de5d107beca00a8cf742cb3023fba12f4) | Zwei neue Lesungen mit je 32 Aufträgen benötigten bei sechs den Rückblick. Bei drei weiteren half er für Einzelheiten. Mit dem Rückblick meldeten sie keine zwingende Hürde. | Bündelung, Fundzettel, Tischwechsel, Webmuster, Scheibenübergabe und Figurenvergleich ergänzt. Die Vorgaben für Kresse, Rhythmus und Lesesaal präzisiert. |
| [50 Aussageproben](aussageproben.tsv) mit allen 25 Ersatzkarten | 49 erste Urteile stimmten mit dem Schlüssel überein. Die Abweichung betraf den Ballweg. Bei vier weiteren Aussagen gab es eine zweite plausible Lesart. | Fünf Aussagen überarbeitet. In der erneuten Lesung entsprachen alle fünf Antworten dem Schlüssel. |

Die abschliessenden neun Textänderungen wurden auf ihre Zuordnung geprüft. Es gab danach keine weitere Gesamtlesung aller 64 Texte. Die Lesungen unterscheiden sich in Material, Reihenfolge und prüfender Instanz. Die Zahlen messen keinen Lernzuwachs.

Bei der [Ballaufgabe](../../produkt/Packages/Sources/TaskEngine/Lektionsheft.swift) bleibt das Urteil richtig. Der Stein liegt auf der geraden Bahn und stoppt den Ball. Die anderen Präzisierungen betreffen Wassertropfen, ganze Stempelabdrücke, Rollenwechsel beim Klatschen und die Endposition nach zwei Schritten. Die [Suche](../../produkt/Packages/Sources/TaskEngine/Lernsuche.swift) kennt auch die fünf bisherigen Fassungen mit und ohne «Stimmt das?». Der lokale Vergleich fand 160 unterschiedliche Suchformen.

## Wie geprüft wurde

Die 303 lokal verwendeten Dateien stimmen mit den Git-Objekten des Produktstands überein. Sie bilden eine Auswahl aus dem Repository. Vom Projektverzeichnis aus sind die folgenden Prüfungen ohne GitHub-Start möglich.

```sh
python3 -IB steuerung/werkzeuge/lernreise/test_jahresangaben.py -v
python3 -B produkt/werkzeuge/lernreise/jahresaufgaben.py
python3 -B -m unittest discover -s produkt/werkzeuge/lernreise -p test_jahresaufgaben.py
python3 -B steuerung/werkzeuge/lernreise/jahreshilfen.py .
python3 -B steuerung/werkzeuge/lernreise/jahresideen.py .
```

Sieben [neue Prüfungen](../../steuerung/werkzeuge/lernreise/test_jahresangaben.py) und sechs bisherige Tests bestanden. Die Gegenproben erkannten 228 veränderte Zuordnungen und Texte, 320 veränderte Hilfen und 384 veränderte Ideen. Geprüft wurden dabei auch gelöschte, vertauschte und durch Lösungen ersetzte Zusätze.

Der lokale Textvergleich fand alle 2’734 bisherigen Swift-Testdefinitionen unverändert gegenüber 3a9e342. Hinzu kommen zwei Definitionen für [248 Abläufe mit beiden Antwortmöglichkeiten](../../produkt/Packages/Tests/TaskEngineTests/JahresmappeTests.swift) und die [Suche mit früherem und aktuellem Wortlaut](../../produkt/Packages/Tests/TaskEngineTests/LektionsheftTests.swift). Die Vorzählung ergibt 2’418 Paketfälle, 54 SwiftData-Fälle und 264 UI-Fälle. Das offizielle Inventar und die Swift-Ausführung für 1144266 stehen aus.

## Grenzen der Prüfung

Beide Produktcommits lösten keinen GitHub-Lauf aus. Der [iPad-Auftrag für 3a9e342](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52764742965/job/163314184757) betraf den Vorgänger. Der Simulatorstart und der Bau des Testprojekts waren am 30. Dezember um 14:28:35 UTC erfolgreich. Um 14:29:17 UTC liefen die neun gezielten iPad-Proben. Einzelheiten zum [vorherigen Lauf](ipadpruefung-3a9e342.md) und zur [Vermeidung mehrfacher Starts](startbefund-d8ce758.md) sind getrennt dokumentiert.

Für die Abnahme fehlen insbesondere getrennte Prüfberechtigungen, die unabhängigen Prüfungen am selben Stand und ein durch Apple verarbeiteter signierter interner Build. Es gab keinen Upload und keine Veröffentlichung.
