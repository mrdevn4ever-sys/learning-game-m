# Eine zusätzliche Aufgabe bei jeder Lernstation

Dieser Bericht beschreibt die erste Fassung. [Zweites Beispiel, drei Hilfen und Unsicherheit](fallwechsel.md) dokumentiert den aktuellen Ablauf und die Übernahme alter Versuche.

[Produkt a83850c](https://github.com/mrdevn4ever-sys/learning-game-m/commit/a83850cc92b384d227bd99a7ddff747fdb2b50d0) · [Pakettests](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52436454361/job/162208623932) · [Prüfung der Verweise](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52437660300/job/162212600968) · [Apple-Diagnose](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52437922651)

## Welche Aufgabe folgt auf eine Station?

Das Ergebnisblatt führt bei jeder der 1’281 Stationen eines Kantons zu mindestens einer weiteren Übung. Der frühere Bestand umfasst [1’859 Verbindungen](stationsplus.tsv) aus je 629 Stationen. Für die übrigen 652 Stationen je Kanton gibt es [1’304 Zuordnungen](fallproben.tsv) zu 652 neu geschriebenen Fällen. Die gleiche Aufgabe in Bern und Luzern zählt als ein Text. Die Register ergeben 1’581 Verbindungen in Luzern und 1’582 im deutschsprachigen Bern. Eine Verbindung bedeutet keine weitere Lektion und keine Bestätigung der Lehrplanabdeckung.

| Fach | Neue Fragen | Beispiel |
|---|---:|---|
| Natur, Mensch, Gesellschaft | 250 | Im Fahrplan die Gehzeit vom Ausstieg bis zum Bad berücksichtigen |
| Bewegung und Sport | 150 | An einer unterbrochenen Fussspur einen Pass im Stand erkennen |
| Musik | 116 | Bei der Antwort im Tunnel die Pause zwischen den Rufen lassen |
| Bildnerisches Gestalten | 65 | Den Gelbanteil von zwei Farbmischungen vergleichen |
| Textiles und Technisches Gestalten | 49 | Ein Verschlusssystem für ein Etui auswählen |
| Medien und Informatik | 22 | Aus dem Ordnerplan den Weg zu einer Datei bestimmen |
| **Summe** | **652** | **Jede Frage mit zwei Möglichkeiten, einem Tipp und einer Begründung** |

Auf die Klassen 1 bis 6 entfallen der Reihe nach 131, 134, 99, 101, 102 und 85 Fragen. Der Wortlaut aller 652 Fragen, aller 652 Tipps und aller 652 Erklärungen ist je Feld unterschiedlich. Keiner dieser Texte kommt wortgleich als Frage, Tipp, Sachwissen, Begründung, neuer Auftrag, Selbstkontrolle, Beispiel, Auftrag oder Zwischenschritt der 652 zugeordneten Ausgangsstationen vor. Der Vergleich ignoriert Gross- und Kleinschreibung. Inhaltlich ähnliche Texte können unterschiedlich formuliert sein.

Die [bisherige Abgrenzung](stationsplus.md) bleibt für die Prüfung der vorhandenen Aufgabentypen erhalten. Das [Register der Ergänzungen](fallproben.tsv) verweist auf den zuständigen Kanton, den Code der Station, die gewählte Unterrichtsklasse, die Seite im Lehrplan und die Quelldatei. Die Zuordnung zu einer einzelnen Klasse ist eine Entscheidung des Projekts. Der Fall wurde für Chnobel entworfen. Die Lehrplanseite beschreibt den Kompetenzbezug.

## Ausprobieren und Rückmeldung

Ein Kind bearbeitet zum Beispiel die Musikstation MU.1.A.1.a und wählt auf dem Ergebnisblatt «Neuer Fall». Zunächst sieht es die Situation im Tunnel. «Ideen zeigen» öffnet ein eigenes Blatt und mischt die beiden Möglichkeiten. Eine Markierung ist veränderbar. Beim Vorlesen und Lesen der Frage bleibt die Begründung verdeckt. Der erste Tipp lenkt die Aufmerksamkeit auf die Pause, die zweite Hilfe erinnert an das Echo. Erst «Wahl prüfen» speichert die Entscheidung. Die Begründung nennt den hörbaren Unterschied unabhängig von der Position der Tasten.

Eine unpassende Wahl zeigt auch die passende Alternative. Bei einem Fehler oder nach Hilfe erscheint der praktische Auftrag der Station. Ob ein Kind den Auftrag ausführt, einen Ton trifft oder eine Bewegung beherrscht, bleibt offen. Ein Treffer mit zwei Möglichkeiten kann geraten sein. Die App leitet daraus keine Note, Diagnose oder selbständige praktische Leistung ab.

## Wiederholen

- Nach dem Öffnen kann das Kind die beiden Möglichkeiten und bereits genutzte Hinweise im selben Profil wieder aufnehmen. Eine unbestätigte Markierung gilt beim Schliessen als verworfen.
- Eine unpassende oder unterstützte Antwort führt zum Vorschlag nach einem Tag. Eine passende Antwort ohne eingeblendeten Hinweis verlängert bei regulärer Wiederholung den Abstand von drei auf sieben und dann höchstens 14 Tage. Vorlesen ändert die Einstufung nicht.
- Wer das Blatt vor dem Termin öffnet und erst danach abschliesst, behält den früheren Termin. Vorzeitige Durchgänge erhöhen die Reihe nicht. Bei einem Fehler kann der Termin näher rücken.
- Der Termin für den Fall bleibt vom Termin für die Ausgangsfrage getrennt. Einem Fall ist jeweils ein festes Beispiel zugeordnet. Bei gleicher Frage ist ein Wiedererkennen der Antwort möglich. Die Intervalle beschreiben die implementierte Regel und sind kein Wirksamkeitsnachweis.

## Nachweise und Grenzen

Die [neuen Tests](../../produkt/Packages/Tests/TaskEngineTests/FallheftTests.swift) prüfen in beiden Profilen alle Anschlüsse, die Hilfezustände und die Anzeige beider Anordnungen. Für jeden neuen Anschluss läuft auch die Ausgangsaufgabe mit den jeweiligen Fachschritten bis zum Abschluss. Die Speicherprobe öffnet nach jedem Schritt einen neuen Speicher. Weitere Proben ändern Profil, Uhrzeit, Nummer und erlaubte Reihenfolge. Der ursprüngliche Test der übrigen Aufgabentypen prüft weiterhin deren genaue Kennungen und Anzahl.

Im [ersten Lauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52435414881/job/162205148024) forderten acht neue Tests die Musikfrage vor Abschluss des Klangrasters an. Die Station lehnte diese Reihenfolge ab. Die Korrektur spielt das Muster in der Testvorbereitung vollständig durch und prüft zusätzlich den tatsächlichen Zugang zu allen 1’304 Zuordnungen. Die Regel in der App bleibt unverändert.

Die [getrennte Prüfung](../../steuerung/werkzeuge/lernreise/stationsabgleich/fallproben.py) leitet die offenen Codes aus den Stufenregistern und den bisherigen Aufgabentabellen ab. Sie prüft die sechs Felder im Swift-Bestand, die Zuordnung zu den beiden Kantonen und die Schnittmenge mit den bisherigen Wegen. Sie erkennt 2’608 verfälschte Texte und 3’912 verfälschte Zuordnungen. Diese 6’520 Gegenproben sind keine zusätzlichen Pakettests. Die vier Rohstrings im [Swift-Textinventar](textinventar.md) enthalten die 652 Zeilen gemeinsam.

Die fachliche Beurteilung der Ablenker und Hilfen durch eine unabhängige Person bleibt offen. Dass Kinder die Fälle ohne weitere Erklärung verstehen, dass die Fokuswechsel auf einem iPad funktionieren und dass die Anwendung im Unterricht hilft, ist damit nicht belegt. Die [Prüfung am Gerät](geraetecheck.md) und der gemeinsame [Abnahmestand](abnahme.md) sind getrennt.
