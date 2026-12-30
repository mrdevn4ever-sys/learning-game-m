# Wie prüfst du, ob deine Idee stimmt?

30. Dezember 2026 · [App 254c649](https://github.com/mrdevn4ever-sys/learning-game-m/commit/254c649a70d28f296963037d9c9ab3a5fdc1f282) · [Prüfwerkzeuge 6f94472](https://github.com/mrdevn4ever-sys/learning-game-m/commit/6f9447277bf5303fd0f0b3e4775b8bf1eeef3f16) · [Ausgangsstand](verbessern-062e3bd.md)

Die Beispiele bearbeiten fünf Prüfaufträge der Gesamtanalyse auf Seite 3. Sie betreffen Mathematik, Deutsch, Englisch, Französisch und Natur, Mensch, Gesellschaft. Das Forscherheft ist auch an den Stationen für Medien und Informatik erreichbar.

## Am Zaun und auf dem Platz

Lea behauptet, dass gleich viel Zaun immer gleich viel Fläche einschliesst. Nach der Zahlenaufgabe können Kinder im [Matheatelier](../../produkt/Packages/Sources/TaskEngine/Matheatelier.swift) je zwei Rechtecke auf einem Raster einstellen. Bei 12 Metern Zaun passen ein Garten mit 4 mal 2 und einer mit 3 mal 3 Metern. Die Flächen sind 8 und 9 Quadratmeter. Der Vergleich zeigt am gewählten Paar, welche Streifen wegfallen und dazukommen. Die blosse Drehung eines Gartens zählt als dieselbe Form.

Die Umkehrung verwendet eine feste Anzahl Bodenplatten. Bei sechs Platten sind 1 mal 6 und 2 mal 3 möglich, mit 14 und 10 Metern Rand. Beide Aufgaben haben eigene Eingaben und gestufte Hilfen. Die Begründung kann vor dem Anzeigen des Rechenwegs selbst formuliert werden. Nach einer geänderten Seite verfällt der alte Vergleich. Die App beurteilt die eingestellten Seiten. Die eigene Begründung bleibt offen.

## Zwei Lesarten für einen Satz

«Pip spitzt die Ohren und geht zum Fenster.» Auf dem Teller liegt Fisch, vor der Scheibe bewegt sich ein Blatt. In den [Lesespuren](../../produkt/Packages/Sources/TaskEngine/Lesespur.swift) lässt sich derselbe Satz aus zwei Blickwinkeln besprechen. Für zwei getrennte Belege braucht es weitere Stellen. Drei als erfunden gekennzeichnete Ergänzungen lassen das Kind abwägen, welche Deutung stärker wird oder ob die Frage offenbleibt. Sie zählen nicht zu den Belegen der ursprünglichen Geschichte.

## Eine eigene Antwort in der Fremdsprache

Bei [zwei weiteren Mitteilungen pro Reihe](../../produkt/Packages/Sources/TaskEngine/Sprachmittlung.swift) vergleicht das Kind zuerst die Weitergabe auf Deutsch. Danach kann es in der Fremdsprache antworten, mündlich oder im vorübergehenden Schreibfeld. Zwei Formulierungen sind zum Vorlesen und Vergleichen verfügbar. Andere sinngemässe Antworten bleiben möglich. Bei den vier französischen Einladungen sind sowohl Zusagen als auch Absagen mit dem jeweils richtigen neuen Termin enthalten.

Der Zugang vor dem Aufdecken unterscheidet bestätigten Tonstart und geöffnete Lesefassung. Späteres Anhören verändert diesen ersten Stand nicht. Ein Wiedergabestart belegt kein Hörverstehen. Die neuen Entwürfe und Antwortwahlen werden nicht ins Reisebuch übernommen.

## Beobachten und vermuten

Nach dem Aufdecken kann das Kind in einer anderen Geschichte üben. Es liest etwa von Kim, die beim Singen beide Ohren bedeckt. Dass ihr das Lied zu laut ist, wäre eine mögliche Erklärung. Wie könnte man das prüfen? Kim selbst zu fragen, gibt mehr Aufschluss als die Hände zu zählen. Anschliessend erscheint wieder der ursprüngliche Befund mit einer Frage zur eigenen Einschätzung. Die ursprüngliche Vermutung und die Entscheidung zum Beibehalten oder Ändern werden durch die Beispielübung nicht überschrieben.

Die [41 Beispiele](../../produkt/inhalte/lernreise/spurvergleich-v1.json) werden nach Bereich und Klassenpaar ausgewählt. 351 NMG- und 41 Medienstationen verwenden passende Beispiele mehrfach. Für MI.2 liegt hier keine Station der Klassen 3 und 4 vor. Die Übung begründet keine neue Zuordnung zum Lehrplan. Der [Abgleich](../../produkt/werkzeuge/lernreise/test_spurvergleich.py) prüft auch die eingebettete Fassung, fehlende Reihen, doppelte Schlüssel, gleiche Wahltexte und Verwechslungen mit der Stationsfrage.

## Prüfung der Inhalte

| Abschnitt | Lokale Gegenprobe | Aussagegrenze |
| --- | --- | --- |
| [Gärten und Plätze](../../produkt/Packages/Tests/TaskEngineTests/MatheatelierTests.swift) | 12 Aufgaben mit je 10’000 geordneten Rechteckpaaren. 336 Kombinationen erfüllen den jeweiligen Auftrag, in jeder Aufgabe gibt es mindestens eine. | Drehungen und vertauschte Reihenfolgen sind mitgezählt. |
| [Lesespuren](../../produkt/Packages/Tests/TaskEngineTests/DeutschwerkstattTests.swift) | Von 900 Zuordnungen bieten 40 zwei Belege und 12 die gemeinsame Stelle. 468 Entscheidungen über Fortsetzungen wurden im Modell verglichen. | Alternative freie Deutungen können nicht automatisch beurteilt werden. |
| [Nachrichten](../../produkt/Packages/Tests/TaskEngineTests/SprachmittlungTests.swift) | 16 Nachrichten, 24 kantonale Einsätze, 32 Antwortmuster und 1’024 modellierte Folgen für Ton, Lesen und Wechsel. | Keine Aufnahme oder Auswertung der Stimme. |
| [Forscherheft](../../produkt/Packages/Tests/TaskEngineTests/ForscherheftTests.swift) | 392 Stationen × zwei Kantone × vier Anordnungen. Alle 3’136 Fälle haben eine passende Geschichte. | Die Zuordnung ist keine Beobachtung eines selbst ausgeführten Versuchs. |

Zwei getrennte Leseproben ohne vorgelegten Lösungsschlüssel umfassten je 41 Entscheidungen. Zwei Ausgangssätze erlaubten zusätzliche Deutungen. Bei drei Prüfwegen fehlte eine genaue Bedingung. Nach Überarbeitung stimmten die zehn Entscheidungen zu diesen fünf Fällen in einer neuen Probe mit der Zuordnung überein. Die Formulierungen zum Wagen auf Filz und zum runden Schatten wurden anschliessend präzisiert. Diese inhaltliche Gegenprobe ersetzt keine getrennte Abnahme.

## Stand der technischen Prüfungen

Produktbaum `adfa389df1e094c2bea7b105eb942576bb2a8ec2`. Zwei lokale Auswertungen ergaben dieselbe Inventarprüfsumme `45e70cdabfd9fded4262262a7762c0cde1f788b810ab87f60b5c1273ff7a661f`. Die Quelltexte enthalten 2’545 Pakettests, darunter zwölf neue. Keine bisherige Pakettestdefinition und keine der 57 SwiftData-Definitionen wurde verändert. Bei 266 UI-Tests wurden drei [Bedienproben](../../produkt/App/ChnobelUITests/LernmaterialUITests.swift) erweitert. Die neun festgeschriebenen Fälle blieben unverändert.

Die lokale Kontrolle verwendete 295 Inhaltstests, 5 Ausgabetests, 8 Sprachproben, 38 Tests der TestFlight-Werkzeuge und 11 Tests der Gerätewerkzeuge. Der iPad-Auswerter wies den ersten Arbeitsordner wegen ungesicherter Änderungen zurück. Auf dem sauberen Git-Stand bestanden alle 141 Prüfungen der Aufteilung und Auswertung. Die [Sammelvorlage](../../steuerung/werkzeuge/lernreise/sammelprobe/iPad.md) bestand 143 weitere Tests. Das ergibt **641 bestandene Python-Tests**. Die Simulation von Xcode-Berichten prüft das Auswertungsprogramm.

Die Vorlagen liegen ausserhalb der aktiven Workflows. Die Änderungen starteten keinen neuen GitHub-Lauf. Die Ausführung mit Swift und auf dem iPad ist offen. Die [Geräteaufträge](geraetecheck.md), die [13 Abnahmekriterien](abnahme.md), der unabhängige fachliche Abgleich, der Betriebsnachweis und der von Apple verarbeitete signierte interne TestFlight-Build bleiben offen.
