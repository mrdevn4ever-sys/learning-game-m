# Einen zweiten Weg finden

[Produkt 00ff49d](https://github.com/mrdevn4ever-sys/learning-game-m/commit/00ff49d798c1f87f774d6351470902e1851c891d) · [Paketprüfung](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52423336787/job/162164568580) · [Zuordnung und Gegenproben](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52424139770/job/162167272665) · [Apple-Diagnose](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52424438262)

## Beispiel aus der ersten Klasse

Bei der Reimkiste beginnt die erste Aufgabe mit «Haus». Wer «Ich bin noch unsicher» wählt, kann den ersten Auftrag prüfen oder über «Neue Frage ausprobieren» mit «Tisch» weiterarbeiten. Wer schon einen eigenen Weg zeigen kann, kommt direkt zur zweiten Frage. Für beide Aufgaben gibt es ein eigenes Feld zum Schreiben oder Zeichnen. Die zweite Frage bleibt geöffnet, auch wenn sich die Einschätzung zur ersten Aufgabe ändert.

| Schritt | Was beim Reimen sichtbar wird |
|---|---|
| Eigene Idee | Ein Reimwort und ein Wort mit demselben ersten Laut wie «Tisch» finden. |
| Tipp | «Tisch» langsam sprechen und auf den Schluss achten. |
| Erster Schritt | Für den Reim darf sich der Anfang ändern. Beim anderen Wort bleibt das T am Anfang. |
| Vergleich | «Fisch» hat denselben Schluss. «Tasse» beginnt mit T. Das Kind kann seine Wörter jetzt am Anfang und am Ende getrennt prüfen. |

Erst beim Vergleich erscheint die Prüffrage. Sie kann Hinweise auf die Lösung enthalten. «Hilfen zudecken» verbirgt die drei Texte und die Prüffrage. Das passiert auch, wenn die Szene inaktiv wird. Beim erneuten Öffnen beginnt die sichtbare Hilfe mit dem Tipp. Die bisher höchste Stufe bleibt bis zum Verlassen der Seite für die freiwillige Angabe erhalten.

## Zuordnung zu den Profilen

Die [64 Textzeilen](../../produkt/Packages/Sources/TaskEngine/Kapitelfragen.swift) sind über Kennung und Wortlaut an die [praktischen Aufgaben](../../produkt/Packages/Sources/TaskEngine/Transferaufgabe.swift) gebunden. 60 Aufgaben kommen in beiden Profilen vor. In der 3. und 4. Klasse kommen für Luzern zwei englische und für das deutschsprachige Bern zwei französische Aufgaben hinzu. Das ergibt je 62 Kapitelaufgaben. Bei acht Sprachaufgaben werden die fremdsprachigen Stellen getrennt ausgezeichnet. Ob eine Stimme installiert ist und verständlich spricht, muss am Gerät geprüft werden.

Die [58 Zuordnungen der Fachaufgaben](primarstufe/kapitel.json) und die [sechs BNE-Aufgaben](bne-zusatz-lernziele.json) beziehen sich auf die Kapitel. Die BNE-Matrix enthält die [Themen beider Kantone](primarstufe/bne_matrix.json). Der Vergleich zwischen Tüte und Dose in der 3. Klasse ist thematisch. Die Zuordnung des Kapitels belegt für sich keine Kompetenzstufe der Folgefrage.

## 192 Beispiele für die Durchsicht

Die [Tabelle mit 64 Folgefragen](kapitelproben.tsv) stellt pro Frage einen möglichen Beleg, ein Gegenbeispiel und eine noch offene Beobachtung nebeneinander. Die Spalte «Möglicher Beleg» zeigt jeweils eine Möglichkeit. Gleichwertige eigene Wege sind zulässig. Die letzte Spalte zeigt, welche Beobachtung fehlt. Eine abweichende Farbe, ein eigener Ausdruck oder eine andere begründete Entscheidung ist für sich kein Fehler.

Beispiel zur Amsel in Klasse 1. Ein Kind gruppiert die Amsel mit dem Huhn wegen der Federn. Das begründet die Zuordnung. Aus der Angabe, die Amsel fliege, folgt keine allgemeine Aussage darüber, ob ein Tier schwimmen kann. Bei «zur Ente» ist die naheliegende Rückfrage «Was haben beide gemeinsam?».

Die Beispiele dienen der offenen Durchsicht. Die automatisierte Kontrolle vergleicht den Wortlaut der Fragen, die Zuordnung, die Anzahl und die Verschiedenheit der Einträge. Fünf Gegenproben prüfen eine fehlende oder doppelte Zeile, einen falschen Tabellenkopf, eine fremde Frage und fehlende Felder. Eine fachliche Zweitprüfung, ein Test mit Kindern und gemessene Fehlerraten sind damit nicht verbunden. Es handelt sich um erfundene Antworten. Der App-Code lädt die Tabelle nicht.

## Was die Prüfungen abdecken

- Die [Pakettests](../../produkt/Packages/Tests/TaskEngineTests/KapitelschrittTests.swift) durchlaufen die Angebote beider Kantone und verlangen 256 verschiedene Hilfstexte. Für die Bedienfolge werden 256 Kombinationen aus Öffnen und Zudecken geprüft. Die Tests kontrollieren auch die Bestätigung, das Neuladen des Hefts und die Ablehnung einer unbekannten Stufe.
- Die [getrennte Prüfung](../../steuerung/werkzeuge/lernreise/kapitel/anschluss.py) liest Aufgaben und Zuordnungen direkt. Sie berechnet bei 20 Metern Zaun alle ganzzahligen Seitenpaare ohne Drehungen. Die Flächen ergeben 9, 16, 21, 24 und 25 Quadratmeter. Beim Klassenfest decken 45 Franken die drei Kosten genau. Bei der Zahlenreihe ergeben 1, 1, 2, 16 den Mittelwert 5 und die Spannweite 15.
- Zehn absichtlich fehlerhafte Fassungen scheitern. Dazu zählen vertauschte Inhalte, eine fehlende Zeile, falsche Beträge und eine offene Sprachmarkierung. Diese Stichproben ersetzen keine fachliche Begutachtung aller Hilfen.
- Die [Bedienprüfungen](geraetecheck.md) bleiben getrennt. Die App kann die freie Antwort weder als richtig einstufen noch aus einer geöffneten Hilfe auf das Verständnis schliessen.

## Wiederaufnehmen und Berichten

Nach einer Kurzaufgabe zählt der Beginn des späteren Versuchs. Ist eine der beiden anderen Anwendungen seit dem Termin in Arbeit, kann das Kind dort weiterarbeiten. Eine zuvor geöffnete Rückfrage bleibt erreichbar. Bei einer freien weiteren Aufgabe kann die fällige Wiederholung dort beginnen. Fremde Profile bleiben getrennt. Ein älterer Verweis auf ein Tagesblatt öffnet keinen neu begonnenen Versuch mit derselben Überschrift. Die Suche in «Hier weitermachen» umfasst auch den obersten Eintrag.

Beim Übungsweg ist im Rückblick erkennbar, ob vor der Abgabe der Tipp, der erste Schritt oder die Lösung mit Begründung geöffnet war. Bei einer offenen Korrektur der Kurzaufgabe kann die erste Antwort ohne Hilfe entstanden sein und der Tipp erst danach erscheinen. Dieser Nachtrag bleibt in der Ansicht bis zum Abschluss getrennt sichtbar. Der Export der ersten Antwort bleibt unverändert. Bei einer zweiten Antwort gehören diese Hilfen zu deren Eintrag. Die Einordnung der ersten Antwort bleibt erhalten.

## Korrektur vor dem bestandenen Lauf

Im [ersten Durchlauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52422395538/job/162161306089) meldeten zwei bestehende Prüfungen 125 Abweichungen. 124 Kapitelangaben verwendeten eine abweichende Beschriftung des Beispiels. In einem Kurzversuch hatte der spätere Hilfenachtrag den exportierten Stand der ersten Abgabe geändert. Die [Korrektur](https://github.com/mrdevn4ever-sys/learning-game-m/commit/00ff49d798c1f87f774d6351470902e1851c891d) stellt die Beschriftung wieder her und trennt den offenen Verlauf vom Export. Die beiden bestehenden Prüfungen blieben unverändert. Die neue Prüfung kontrolliert zusätzlich den Unterschied zwischen Ansicht und Export nach dem Neuladen. Der [zweite Paketlauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52423336787/job/162164568580) bestand alle 1’672 Fälle. Die [historischen Integrationsprüfungen](betriebsnachweis-00ff49d.md) sind davon getrennt.
