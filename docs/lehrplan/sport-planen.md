# Bewegung und Sport planen

In der **Lernreise** zuerst die Klasse wählen, dann **Bewegung und Sport planen**. Freilaufen, die beiden Spielpläne der [Sportwerkstatt](praxis.md) und die Sportwörter stehen über den Stationen. Über das Suchfeld und den Bereich lassen sich einzelne Stationen erreichen. Es gibt keine Kameraabfrage und keine Aufzeichnung einer körperlichen Leistung.

## Freilaufen mit wechselnder Abwehr

Das eigene Startfeld, das Team mit Ball und die Abwehr sind durch unterschiedliche Zeichen und Texte gekennzeichnet. Das Kind wählt seinen Weg Feld für Feld. Die Figur darf nur zwischen benachbarten Feldern mit gemeinsamer Seite wechseln. Start und betretene Felder bleiben für den weiteren Weg gesperrt, ebenso die Abwehr und das Team mit Ball. Beim Pass müssen Ziel und Ball in einer Reihe oder Spalte liegen. Zwischen ihnen muss die Linie frei sein.

In Klasse 1 beginnt die Figur auf B2 und der Ball liegt auf A1. Ein Schritt nach B1 genügt. Auch A2 funktioniert. Nach dem ersten gelungenen Vergleich besetzt die Abwehr genau das gewählte Zielfeld. Wer zuerst B1 gewählt hat, kann jetzt über C2 nach C1 gelangen. C1 ist zwar frei, aber B1 blockiert die Passlinie. Ein sinnvoller zweiter Weg führt beispielsweise nach A2. Das Kind kann zurückgehen, seine geplante Route ändern und die beiden Pläne vergleichen.

| Klasse | Fläche | Schritte höchstens | Zulässige erste Wege | Verschiedene erste Ziele |
|---|---|---:|---:|---:|
| 1 | 3 × 3 | 2 | 6 | 4 |
| 2 | 3 × 3 | 3 | 4 | 4 |
| 3 | 4 × 4 | 4 | 10 | 4 |
| 4 | 4 × 4 | 5 | 19 | 6 |
| 5 | 4 × 4 | 6 | 8 | 5 |
| 6 | 5 × 5 | 7 | 8 | 6 |

Die [Spiellogik](../../produkt/Packages/Sources/TaskEngine/Taktikfeld.swift) akzeptiert mehrere Wege. Der erste Hinweis richtet den Blick auf die Passlinie. Die nächsten Hilfen suchen ausgehend vom selbst gewählten Teilweg einen zulässigen nächsten Schritt oder eine kürzeste Fortsetzung. Bei einer Sackgasse wird ein Rückschritt vorgeschlagen. Kein Hinweis setzt die Figur für das Kind um. Der erste Vergleich bleibt beim Überarbeiten erhalten. Die Hilfen vor der jeweiligen Abgabe werden getrennt erfasst. Die Ansicht bietet eine Liste der Felder und verwendet sie bei grossen Bedienungshilfenschriften automatisch. Für Auftrag, Rückmeldung und Hinweis gibt es eine gemeinsame Stoppfunktion.

Die [Gegenprobe](../../produkt/Packages/Tests/TaskEngineTests/TaktikTests.swift) ermittelt gültige Pässe unabhängig vom Vergleich der App mit vier Strahlen vom Ball aus. Sie zählt alle mit den Regeln vereinbaren Wege und Teilwege. Bei jedem der 29 möglichen Erstziele über die sechs Klassen wird die Abwehr versetzt. Auch dann bleibt jeweils eine weitere Lösung. Ein möglicher Weg aus der Hilfe wird auf Gültigkeit und minimale Länge geprüft.

## Sechs Bereiche und zwei verschiedene Vergleiche

| Bereich und Quelldatei | Stationen |
|---|---:|
| [Laufen, Springen, Werfen](../../produkt/inhalte/lernreise/sport-01-v1.json) | 31 |
| [Bewegen an Geräten](../../produkt/inhalte/lernreise/sport-02-v1.json) | 36 |
| [Darstellen und Tanzen](../../produkt/inhalte/lernreise/sport-03-v1.json) | 23 |
| [Spielen](../../produkt/inhalte/lernreise/sport-04-v1.json) | 27 |
| [Gleiten, Rollen, Fahren](../../produkt/inhalte/lernreise/sport-05-v1.json) | 13 |
| [Bewegen im Wasser](../../produkt/inhalte/lernreise/sport-06-v1.json) | 20 |
| **Gesamt** | **150** |

Jede Klasse ist in allen sechs Bereichen vertreten. Die 150 Stationen verteilen sich in der Reihenfolge der Klassen auf 32, 32, 28, 29, 15 und 14. Klasse und Schwerpunkt innerhalb der zugelassenen Zyklen und Orientierungspunkte sind redaktionelle Entscheidungen. Das [Register](primarstufe/sport.json) enthält die Ausgaben für [Luzern](https://lu.lehrplan.ch/container/LU_DE_Fachbereich_BS.pdf) und [deutschsprachiges Bern](https://be.lehrplan.ch/container/BE_DE_Fachbereich_BS.pdf). Die angegebenen Blätter sind PDF-Positionen einschliesslich der beiden Seiten vor der gedruckten Zählung. 16 frühere Stufenbezüge und die 150 Ergänzungen ergeben 166 unterschiedliche Stufen pro Kanton. Der [gesamte Abgleich](abdeckung.md) schliesst die ersten beiden Zyklen einschliesslich des Kindergartens ein.

**Planvergleich.** Bei Fina zählt nur der Pfiff. Die Kinder ordnen Warten, Start und Zieldurchlauf im Spiel. Ein Vergleich markiert die erste abweichende Stelle. Wer überarbeitet, behält den passenden Anfang und darf jede gelegte Karte selbst zurücknehmen. Bei einem neuen Versuch ändert sich die Anzeige. Drei Hilfen reichen vom Denkanstoss bis zum Beispiel. Ein ausgelassener Vergleich und eine Korrektur werden unterschieden. Die körperliche Ausführung bleibt unbekannt. Eine freiwillige Angabe zum eigenen Unterricht ist dafür kein Ersatz.

**Kontrollfrage.** Bei Ivo gilt ein anderes Signal. Eine passende kurze Eingabe wie «Er wartet noch» wird akzeptiert. Pro Station gibt es eine getrennte Frage mit zwei Auswahlantworten. Insgesamt sind 248 weitere Formulierungen hinterlegt. Unbekannte Texte bleiben offen. Der weitere Auftrag und der Musterweg sind zum eigenen Vergleich bestimmt. Eine Abweichung beim ersten Planvergleich, eine ausgelassene Planung, verwendete Hilfen oder eine abweichende Kontrollantwort verkürzen den Wiederholungsabstand. Selbstangaben und Vorlesen haben darauf keinen Einfluss.

Die Sportwörter enthalten 150 Erklärungen zu 146 verschiedenen Stichwörtern. Die lokale Fragehilfe verweist bei passenden Anfragen auf die Lerntexte mit Klasse und Stufencode. Das [zusätzliche Quellenverzeichnis](../../produkt/inhalte/lernreise/sport-quellen-v1.json) ordnet 45 verschiedene Webadressen 111 Stationen zu. Sicherheitsbezogene Beispiele sind als fiktive, fachlich begleitete Situationen formuliert. Auch an Geräten, auf Rollen und im Wasser arbeitet das Kind am Bildschirm. Die App leitet keine selbständige Erprobung an und bestätigt keine Schwimm- oder Rettungsfähigkeit.

## Prüfung und Grenzen

- Der [Datenvergleich](../../produkt/werkzeuge/lernreise/sportstationen.py) kontrolliert Lehrplanfassung, Strang, Klasse, Kartensätze, Wortformen und die drei eingebetteten Fassungen. In der ersten getrennten Lösung stimmten 149 von 150 Reihenfolgen und alle 150 Kontrollantworten überein. Die Kurvenaufgabe in BS.5.1.3d liess den Zeitpunkt der Kartenlektüre offen. Nach der Redaktion unterscheiden sich 73 der zur Prüfung vorgelegten Fälle von der Erstfassung. Im zweiten Durchgang stimmen alle 150 Reihenfolgen und Kontrollantworten überein. Der [Vergleich](../../steuerung/werkzeuge/lernreise/sportvergleich.py) erkennt 300 Kartentausche und 150 gedrehte Antwortschlüssel.
- Die [Stationsprüfungen](../../produkt/Packages/Tests/TaskEngineTests/SportstationTests.swift) prüfen pro Station jede der sechs Anordnungen bei jeder der sechs Kartenanzeigen, beide Kantone, Tonabschnitte, Eingaben und Wiederholungen. Die [Speicherprüfungen](../../produkt/Packages/Tests/TaskEngineTests/BewegungsfolgeTests.swift) trennen den ersten Plan von der späteren Hilfe, der Korrektur, der Selbstauskunft und der Kontrollfrage. Die [Datenschutzübersicht](../datenschutz/lernreise.md) erklärt, was im Journal und im Bericht sichtbar ist.
- Die drei neuen [iPad-Prüffälle](../../produkt/App/ChnobelUITests/LernmaterialUITests.swift) betreffen den Wechsel zur Liste und die veränderte Deckung, einen Neustart zwischen zwei Planfassungen sowie das Auslassen ohne Selbstauskunft. Der [Prüfstand](abnahme.md) unterscheidet diese Fälle von den lokalen Paketprüfungen.
- Die neun Sportkarten mit geänderten Kennungen bleiben in der [bestehenden Ersetzung](ersatz-v2.md) erhalten. Der Unterricht am Gerät, die Beurteilung einer eigenen Bewegung und die unabhängige fachliche und sicherheitsbezogene Abnahme sind separat nachzuweisen.

## Wenn ein gewählter Weg nicht mehr weiterführt · e939813

In der ersten Klasse den Pass von B2 nach B1 planen und prüfen. Beim Wechsel ist B1 durch die Abwehr gesperrt. Wer jetzt B2 → C2 → C1 legt, bekommt keinen freien Pass. Der zweite Tipp nennt den notwendigen Rückweg über zwei Felder. Der dritte zeigt B2 → A2. Der Plan ändert sich erst durch die eigenen Schritte. Ein abgewiesener Zug darf das Kind nicht auf eine gesperrte Prüftaste verweisen.

Beim [Sportplan](../../produkt/Packages/Sources/TaskEngine/Sportplan.swift) bleiben die Fehlstelle und der letzte brauchbare Anfang getrennt. In Klasse 3 fehlt beim Plan 7, 8, 5, 2 am Schluss der Baum. Der Rückweg reicht bis nach Schritt 1. Bei der Zonenfolge 2, 2, 0 in Klasse 6 muss schon das erste Feld neu gewählt werden. Die Zahlen sind die nullbasierten Auswahlpositionen der [Kontrollen](../../produkt/Packages/Tests/TaskEngineTests/SportplanTests.swift). Die Rückmeldung nennt im Spiel die Schritte ab eins. Die Modellprüfung trifft keine Aussage über eine Bewegung auf einem tatsächlichen Spielfeld.
