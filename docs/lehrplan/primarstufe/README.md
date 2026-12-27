# Verweise vom Lehrplan zu Chnobel

Luzern und deutschsprachiges Bern · Abruf 27. Dezember 2026 · Unterrichtssprache Deutsch

Eine verknüpfte Stufe bezeichnet einen Teilbezug in mindestens einer der 402 registrierten Tätigkeiten des jeweiligen Profils. Weder die Breite des Unterrichts noch der Lernerfolg eines Kindes lassen sich daraus ableiten. Jede Stufe zählt pro Profil einmal, auch im Übergang zwischen den Zyklen. Zyklus 1 umfasst auch den Kindergarten.

Die Spalte «Ergänzt» zählt ausschliesslich weitere Stufen, für die sich aus den Lernseiten oder Spielkarten ein engerer Teilbezug ergibt. Die [374 Zuordnungen](teilhandlungen.json) enthalten jeweils den Ausgangscode, eine konkrete Handlung und deren Grenzen. Sie sind redaktionelle Vorschläge ohne externe Fachfreigabe. Mehrere Verweise auf dieselbe Stufe vergrössern die Summe nicht. Auch ein präziser Auftrag zum Sprechen oder Bewegen belegt keine tatsächliche Ausführung.

Die Spalte «Nur Code» zählt Kompetenzen mit einem allgemeinen Verweis und ohne genaueren Stufenverweis. «Offen» zählt Stufen ohne Verweis oder Vorschlag. Dazu können bereits verwandte Angebote vorliegen.

## Luzern

| Fach | Codes | Aufbauten | Stufen | Register | Ergänzt | Offen | Nur Code |
|---|---:|---:|---:|---:|---:|---:|---:|
| MA | 26 | 26 | 181 | 34 | 0 | 147 | 0 |
| D | 28 | 28 | 148 | 8 | 12 | 128 | 1 |
| MI | 7 | 7 | 41 | 4 | 6 | 31 | 0 |
| BG | 12 | 29 | 78 | 3 | 14 | 61 | 0 |
| TTG | 16 | 28 | 64 | 3 | 14 | 47 | 0 |
| BS | 15 | 38 | 166 | 8 | 2 | 156 | 1 |
| MU | 17 | 22 | 128 | 3 | 9 | 116 | 2 |
| NMG | 56 | 58 | 351 | 10 | 24 | 317 | 0 |
| FS1E | 31 | 31 | 62 | 2 | 7 | 53 | 0 |
| FS2F | 31 | 31 | 62 | 2 | 5 | 55 | 0 |
| Gesamt | 239 | 298 | 1281 | 77 | 93 | 1111 | 4 |

## Bern

| Fach | Codes | Aufbauten | Stufen | Register | Ergänzt | Offen | Nur Code |
|---|---:|---:|---:|---:|---:|---:|---:|
| MA | 26 | 26 | 181 | 34 | 0 | 147 | 0 |
| D | 28 | 28 | 148 | 8 | 12 | 128 | 1 |
| MI | 7 | 7 | 41 | 4 | 6 | 31 | 0 |
| BG | 12 | 29 | 78 | 3 | 14 | 61 | 0 |
| TTG | 16 | 28 | 64 | 3 | 14 | 47 | 0 |
| BS | 15 | 38 | 166 | 8 | 2 | 156 | 1 |
| MU | 17 | 22 | 128 | 3 | 9 | 116 | 2 |
| NMG | 56 | 58 | 351 | 10 | 24 | 317 | 0 |
| FS1F | 31 | 31 | 62 | 2 | 9 | 51 | 0 |
| FS2E | 31 | 31 | 62 | 2 | 5 | 55 | 0 |
| Gesamt | 239 | 298 | 1281 | 77 | 95 | 1109 | 4 |

## Die Zuordnung lesen

Als Quelle dienen die in den JSON-Dateien angegebenen kantonalen Veröffentlichungen. Seiten zählen ab dem ersten PDF-Blatt. Die Themen sind eigene Kurzbeschreibungen. Je Strang stehen die Buchstaben in der Reihenfolge der farbigen Zyklusbalken. Bei «BG.2.B.1» ergibt Strang 3 mit Buchstabe b den Verweis «BG.2.B.1.3b». Die graue Markierung bezeichnet den Grundanspruch. Für die Orientierung im zweiten Zyklus wird die Stufe vor der roten Linie angegeben. Die Einteilung in Schulklassen stammt von Chnobel.

«fachlich_nicht_vorgesehen» bedeutet, dass für diesen Abschnitt keine Stufe markiert ist. Bei MI.2 ist am Orientierungspunkt ein Pfeil statt eines Buchstabens eingetragen. «quelle_fehlt» kennzeichnet eine ungeklärte Quellenlage. Die getrennten Listen für Medienanwendungen enthalten auch Querverweise aus Abschnitten bis Zyklus 3. Diese Querverweise erweitern den Nenner der Primarstufen nicht.

BNE wird als eigenes Querschnittsthema geprüft. In der bisherigen Auswahl von 42 Tätigkeiten gibt es 40 thematische Anknüpfungen. Dazu kommen separat je sechs Entscheidungsgeschichten über Rollenbilder und weltweite Zusammenarbeit. Die Anzahl Äpfel bei bne-1-teilen-v1 und der Zählzeitraum bei bne-4-wege-v1 bleiben ohne spezifische Zuordnung. Das Atelier zum Massstab (MA.3.A.3.h) ist ein Vorgriff auf Zyklus 3. Auch Bereichsverweise wie MI.2 zählen nicht als Stufentreffer.

## Prüfung im Projektverzeichnis

Der [Blattindex](quellenblaetter.json) enthält die verwendeten PDF-Seiten je Ausgabe. Der automatische Lauf prüft interne Konsistenz und erkennt unbekannte Fundstellen. Die inhaltliche Richtigkeit muss zusätzlich im veröffentlichten Dokument geprüft werden.

Die Option `--code` zeigt auf einer Zeile je Kanton den betreffenden Aufbau samt Seiten, Grundansprüchen, Orientierung und allen verknüpften Kennungen. Ohne Filter prüft das Werkzeug sämtliche Verweise und vergleicht die Ausgabedateien. Mit `--schreiben` werden sie neu erzeugt.

```sh
python3 -B produkt/werkzeuge/lernreise/primarstufen.py
python3 -B produkt/werkzeuge/lernreise/primarstufen.py --code MA.1.A.3
python3 -B -m unittest discover -s produkt/werkzeuge/lernreise -p 'test_primarstufen.py'
```
