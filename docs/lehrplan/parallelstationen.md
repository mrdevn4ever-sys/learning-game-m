# Lernstationen je Fach und Klasse

In Chnobel führt jetzt jeder im Register geführte Stufencode der ersten beiden Zyklen zu einer eigenen Station. Der Abgleich umfasst die [Luzerner Fassung](stufen-LU.tsv) und die [deutschsprachige Berner Fassung](stufen-BE.tsv). Die Station greift eine Teilhandlung heraus. Die Klasse ist eine Empfehlung der Redaktion. Sie belegt weder vollständige Lehrplanabdeckung noch das Können eines Kindes.

## Verteilung im gebauten Register

Die ersten acht Tabellenzeilen gelten in beiden Profilen. Bei den Fremdsprachen zählen jeweils die beiden Zeilen des eigenen Kantons. Ein Strich bedeutet, dass die Sprache in dieser Klasse nicht angeboten wird.

| Bereich | 1 | 2 | 3 | 4 | 5 | 6 | Summe |
|---|---:|---:|---:|---:|---:|---:|---:|
| Mathematik | 42 | 30 | 27 | 24 | 29 | 29 | 181 |
| Deutsch | 35 | 30 | 22 | 20 | 21 | 20 | 148 |
| Natur, Mensch, Gesellschaft | 61 | 62 | 52 | 51 | 66 | 59 | 351 |
| Medien und Informatik | 6 | 6 | 3 | 4 | 14 | 8 | 41 |
| Bildnerisches Gestalten | 16 | 15 | 14 | 14 | 10 | 9 | 78 |
| Textiles und Technisches Gestalten | 14 | 15 | 9 | 12 | 8 | 6 | 64 |
| Musik | 28 | 29 | 19 | 18 | 17 | 17 | 128 |
| Bewegung und Sport | 35 | 35 | 31 | 33 | 17 | 15 | 166 |
| Luzern · Englisch | – | – | 21 | 21 | 8 | 12 | 62 |
| Luzern · Französisch | – | – | – | – | 36 | 26 | 62 |
| Bern · Französisch | – | – | 20 | 22 | 10 | 10 | 62 |
| Bern · Englisch | – | – | – | – | 34 | 28 | 62 |
| **Luzern gesamt** | **237** | **222** | **198** | **197** | **226** | **201** | **1’281** |
| **Bern gesamt** | **237** | **222** | **197** | **198** | **226** | **201** | **1’281** |

Als elfter Lernbereich hat **Zusammenleben und Umwelt** eigene Lektions- und Kapitelaufgaben. Bildung für nachhaltige Entwicklung ist im Register fachübergreifend. Es werden dafür keine zusätzlichen Stufencodes angesetzt. Kindergarten und die ersten beiden Schuljahre teilen den ersten Zyklus. Die Tabelle zählt die Klassenempfehlungen der App.

## Was hinzugekommen ist

Die früheren 1’206 Stationen blieben erhalten. Es fehlten je Kanton 187 Stationen für Stufen, die bereits einen Eintrag im Grundregister, eine Werkstatt, eine Kapitelaufgabe oder einen Laborauftrag hatten. 175 Codes sind gemeinsam. Dazu kommen zwölf verschiedene Sprachcodes pro Kanton. Die 199 weiteren Stationen ergeben mit dem bisherigen Bestand **1’405 unterschiedliche Stationen**.

- 37 Mathematikaufträge mit 29 Wertepaaren und acht Textvergleichen. Beim Laden der Materialansicht ist etwa beim Papierladen das Spielgeld und beim Umsteigen die Zeigeruhr ausgewählt.
- 24 deutsche Vorlagen und 24 fremdsprachige Vorlagen. Davon sind neun zum Hören. Die 24 neuen Wortkarten sind in beiden Richtungen abrufbar.
- 26 Aufträge zu Natur, Mensch, Gesellschaft und 34 zu Medien und Informatik mit Vermutung, Beispielbeobachtung und eigener Einordnung.
- 13 Bild- und 13 Technikaufträge mit je zwei Ideen und einer Frage zum Merkmal. Eine Planung belegt keine handwerkliche Ausführung.
- 13 neue Klangmuster mit je acht Plätzen und 15 Bewegungspläne mit 45 Karten. Die App prüft die Kartenfolge. Sie beobachtet keine Körperbewegung.

Eine Station enthält Ziel, Erklärung, eigenen Auftrag, drei gestufte Hilfen, eine gesonderte Kontrollfrage, Begründung und eine [zweite Anwendung mit Wiederholung](stationsweg.md). Bei den neuen Stationen sind neben dem Wortlaut der Optionen 350 weitere Formulierungen hinterlegt. Unbekannte Formulierungen lassen sich neu eingeben oder über die Auswahl vergleichen.

## Nachschlagen ohne Netz

Unter **Lernmaterial → Fragehilfe** findet beispielsweise «Am Teich» den Lerntext zum Plus- und Minusrechnen. «MA.1.A.1.b» führt direkt zur gleichen Stelle. «Warum Werbung Ruf?» findet eine Erklärung, in der die Wörter zusammen vorkommen. Bei Warum-Fragen reicht eine Übereinstimmung im Titel nicht aus. Bis zu fünf feste Texte nennen Fach, Klasse und Code. Bereits als Wort- oder Sachkarte angezeigte Einträge erscheinen nur einmal. Ein Treffer ist ein Lesehinweis und kann die Frage offenlassen.

Im geschützten Reisebuch führt **Lehrplan durchsuchen → Mit Station und früherem Lernangebot** zu den ergänzten Aufbauten. Die Fundstellen der Lehrpläne betreffen die Einordnung. Die Erklärungstexte stammen aus Chnobel. Die [Zuordnungsbelege](../../produkt/inhalte/lernreise/parallel-quellen-v1.json) nennen jeweils die Teilhandlung, ihre Grenze und die Quellen. Bei vier nicht direkt erreichbaren NMG-Einzelquellen wurden zusätzliche amtliche Belege aufgenommen.

## Reproduzierbare Kontrolle

Der [Generator](../../produkt/werkzeuge/lernreise/parallelstationen.py) bindet die 199 Codes an die verwendeten Lehrplanfassungen, prüft Gruppen, Klassen, Quellseiten und Aufgabenfelder und vergleicht die sieben eingebetteten Dateien. [Swift-Prüfungen](../../produkt/Packages/Tests/TaskEngineTests/ParallelstationTests.swift) vergleichen beide Stufenlisten, die früheren Lernformen und die 374 Wege durch die neuen Stationen. [Suchprüfungen](../../produkt/Packages/Tests/TaskEngineTests/TextregisterTests.swift) prüfen den Quelltext jedes Codes, die Sprachgrenzen und abgewiesene Anfragen.

Für die [Gegenprobe](../../steuerung/werkzeuge/lernreise/parallelvergleich.py) wurden die Kontrollfragen ohne Lösungsschlüssel mit den Optionen in anderer, fester Reihenfolge vorgelegt. Sieben Fragen wurden präzisiert und erneut getrennt gelöst. Alle 199 gewählten Antworten stimmen mit den Schlüsseln überein. Alle 199 einzeln vertauschten Schlüssel wurden erkannt. Das ist eine technische und redaktionelle Gegenprobe. Die unabhängige Fachprüfung, Erprobung mit Kindern und Prüfung am iPad stehen aus.
