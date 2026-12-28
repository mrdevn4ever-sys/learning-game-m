# Unterricht planen und eine frühere Idee wiederfinden

[App und Pakete 50f70ee](https://github.com/mrdevn4ever-sys/learning-game-m/commit/50f70ee20a585f43d010e473478099f8bba80f66) · [Sichtprotokoll](../../steuerung/werkzeuge/lernreise/marken/sichtung.tsv) · [Prüfergebnis](marken-50f70ee.json) · [Abnahme](abnahme.md)

## Ein Beispiel für ein Kind

Bei «Drei Brücken» hat das Kind auf die Frage nach sieben, zwei und fünf Schritten die Zahl sechs geschrieben. Die App zeigt den beobachteten Unterschied. Sie kann nicht wissen, warum das Kind sechs gewählt hat. Unter dem nächsten Schritt ist jetzt die Schaltfläche «Noch eine Idee anschauen» verfügbar.

Die Karte zeigt die frühere Station «Drachen am Himmel» zur geraden Linie, das aktuelle Ziel zum Ordnen der Strecken und eine Frage zum Vergleich. Das Kind kann laut erklären oder zeichnen und schliesst die Karte wieder. Der Versuch bleibt bei «Drei Brücken». Für die frühere Station wird kein Versuch begonnen. Ein passender Eintrag ohne Hilfe und ohne Rückfrage öffnet diesen Rückblick nicht automatisch.

Der [Rückblick](../../produkt/Packages/Sources/TaskEngine/Stufenblick.swift) lässt sich nach einer abweichenden Antwort, einer Hilfe, einem Wunsch zu üben, einer unsicheren oder noch offenen Anwendung sowie in ausgewählten praktischen Wiederholungen öffnen. Er verwendet die jüngste passende frühere Stufe desselben Strangs in derselben oder einer niedrigeren empfohlenen Klasse. Der Kanton muss passen. Offene Aufgaben und laufende zweite Versuche werden bei der Suche nach einer früheren Station übergangen. Das Kind erhält dann entweder eine andere frühere Idee oder den Merksatz der eigenen Station. Bei einem alten Versuch oder während der Arbeit am zweiten Blatt bleibt die Karte geschlossen.

Die Stufenfolge ist kein Beweis für eine bestimmte Ursache des Fehlers. Die Karte stellt eine Verbindung zum Thema her. Wie hilfreich der konkrete Vergleich für ein Kind ist, muss im Unterricht geprüft werden.

| Herkunft der Karte ohne offene Voraufgaben | Luzern | Bern |
|---|---:|---:|
| Frühere Stufe mit niedrigerer Klassenempfehlung | 808 | 806 |
| Frühere Stufe mit gleicher Klassenempfehlung | 168 | 170 |
| Merksatz derselben Station | 305 | 305 |
| Gesamt je Profil | 1’281 | 1’281 |

## Ein Beispiel für Eltern

Im geschützten Reisebuch «Lehrplan durchsuchen» öffnen und «Stationen nach Klasse oder Lehrplanmarke» einschalten. Für Mathematik die Orientierung Ende der 4. Klasse wählen und nach MA.1.A.3 suchen. Der Treffer MA.1.A.3.e führt zur Station «Päckli für sechs Tische». Mit dem Grundanspruch am Ende der 6. Klasse ist für denselben Aufbau MA.1.A.3.f ausgewiesen. Chnobel empfiehlt diese Station bereits für Klasse 5. Die Angabe der Klasse ist ein redaktioneller Vorschlag.

Die [Ansicht](../../produkt/App/Chnobel/Views/PrimarstufenView.swift) nennt Ziel, Erklärung, ersten Versuch, Tipp, andere Anwendung sowie die Grenze der Beobachtung. Sie enthält keine persönliche Einstufung. Die Wahl einer Klasse in der Suche ändert das Lernprofil nicht. Für BNE gibt es eine eigene thematische Übersicht. Die Zuordnung zu Querschnittsthemen wird nicht als zusätzliche Reihe von Stufencodes gezählt.

| Klasse laut App | 1 | 2 | 3 | 4 | 5 | 6 |
|---|---:|---:|---:|---:|---:|---:|
| Luzern | 237 | 222 | 198 | 197 | 226 | 201 |
| Deutschsprachiges Bern | 237 | 222 | 197 | 198 | 226 | 201 |

Im ersten Zyklus sind je Profil 216 Grundansprüche markiert, im zweiten 281. In 192 Aufbauten ist ein Orientierungspunkt einer Buchstabenstufe zugeordnet. Die drei Auswahlen können dieselbe Station enthalten. Die Orientierung dient der Planung des Unterrichts. Sie ist keine Note. Die früheren Angebote und Verweise bleiben in der Ansicht über ganze Aufbauten sichtbar.

## Was an den kantonalen Quellen geprüft wurde

Am 28. Dezember 2026 wurden die beiden deutschsprachigen Profile anhand der von den Kantonen veröffentlichten PDFs und ihrer Teilausgaben verglichen. Das [Sichtprotokoll](../../steuerung/werkzeuge/lernreise/marken/sichtung.tsv) enthält keine übernommenen Unterrichtstexte. Eine Zeile steht für einen Aufbau mit gegebenenfalls eigenem Strang. Die Blattnummer zählt ab der ersten PDF-Seite. Gedruckte Seitenzahlen können abweichen. Die eingetragenen Ausgaben sind für Luzern vom 29. Februar 2016 und für Bern vom 23. Juni 2016, bei den Berner Fremdsprachen vom 1. August 2022.

| Fachbereich | Aufbauten je Profil | Verschiedene Stufen je Profil |
|---|---:|---:|
| Mathematik | 26 | 181 |
| Deutsch | 28 | 148 |
| Englisch | 31 | 62 |
| Französisch | 31 | 62 |
| Natur, Mensch, Gesellschaft | 58 | 351 |
| Medien und Informatik | 7 | 41 |
| Musik | 22 | 128 |
| Bildnerisches Gestalten | 29 | 78 |
| Textiles und Technisches Gestalten | 28 | 64 |
| Bewegung und Sport | 38 | 166 |
| Gesamt | 298 | 1’281 |

Der Abgleich betrifft Codes, Stränge, Zyklusbänder, Stufen, Grundansprüche und Orientierungspunkte. Eine Stufe, die in zwei Zyklen vorkommt, zählt einmal. Im Protokoll steht ein leeres Zyklusfeld für keine Buchstabenstufe dieses Zyklus. Ein Minuszeichen bezeichnet die fehlende Markierung, ein grösser-als-Zeichen die besondere Pfeilmarkierung in Informatik. Die Ausschreibung «Quelle offen» bleibt von fehlenden Markierungen getrennt.

- **Deutsch in Bern.** Der Gesamtband war bei dieser Sichtung nicht abrufbar. Die Blattangaben des Gesamtbands stehen als bisherige Registerdaten im Protokoll. Für alle 28 Aufbauten wurden die Markierungen anhand der Berner Teildrucke kontrolliert. Die Spalten Gegenquelle und Gegenblatt nennen deren Fundstellen. Bei D.4.A.1 gilt Blatt 16 für beide Zyklusdrucke. Für [D.3.C.1](https://be.lehrplan.ch/lehrplan_printout.php?f_id=11&fb_id=1&ha_id=3&k=1&k_id=1&kb_id=3) und [D.3.D.1](https://be.lehrplan.ch/lehrplan_printout.php?f_id=11&fb_id=1&ha_id=4&k=1&k_id=1&kb_id=3) ist es jeweils das erste Blatt des Einzeldrucks. Auch die App zeigt die zusätzlichen Fundstellen. Bei D.1.A.1 in Luzern half für die Lesbarkeit von b der [Teildruck auf Blatt 1](https://lu.lehrplan.ch/lehrplan_printout.php?f_id=11&fb_id=1&k=1&kb_id=1).
- **NMG.** Bei acht von 116 Zeilen wurde der Text im registrierten PDF mit dem Seitenbild der entsprechenden Einzelkompetenz ergänzt. Das betrifft in Luzern 4.1, 4.2 und beide Stränge von 4.4 sowie in beiden Kantonen 8.4 und 8.5. Die weiteren 108 Zeilen liessen sich direkt am Bild der eingetragenen Quelle vergleichen.
- **Informatik.** Im ersten Zyklus gibt es eigene Informatikstufen. Im zweiten Zyklus steht für MI.2 anstelle einer Buchstabenstufe ein Pfeil vor der Orientierungslinie. Die Arbeit im zweiten Zyklus beginnt hier in der 5. Klasse. Siehe [LU](https://lu.lehrplan.ch/container/LU_DE_Modul_MI.pdf) und [BE](https://be.lehrplan.ch/container/BE_DE_Modul_MI.pdf), jeweils PDF-Blatt 9 und 17 bis 19.
- **Gestalten.** In beiden Gestaltungsfächern fehlen die Orientierungspunkte planmässig. Siehe [LU](https://lu.lehrplan.ch/container/LU_DE_Fachbereich_GES.pdf) und [BE](https://be.lehrplan.ch/container/BE_DE_Fachbereich_GES.pdf) auf PDF-Blatt 15.
- **Mathematik.** MA.2.B.2 hat im ersten Zyklus keine markierte Zielstufe, MA.1.B.3 im zweiten. Bei MA.2.C.3 fehlt der Orientierungspunkt. Das Lernangebot bleibt zugänglich. Siehe [LU](https://lu.lehrplan.ch/container/LU_DE_Fachbereich_MA.pdf) und [BE](https://be.lehrplan.ch/container/BE_DE_Fachbereich_MA.pdf), jeweils PDF-Blatt 11, 19, 26 und 29.
- **Bewegung im Wasser.** Auf [PDF-Blatt 30 bis 32 in Bern](https://be.lehrplan.ch/container/BE_DE_Fachbereich_BS.pdf) ist der Zugang der Schule zu geeigneten Anlagen Bedingung für die vier Aufbauten unter BS.6. Das Reisebuch weist darauf hin. Chnobel erhebt keine Daten zur Schule.

## Wie der Abgleich reproduziert wird

Die [Prüfung](../../steuerung/werkzeuge/lernreise/marken/pruefen.py) liest das bereits erstellte Sichtprotokoll. Sie prüft beide lokalen Register gegen die in Swift eingebetteten Zeilen, die beiden Stufenlisten, die kantonale Sprachfolge und die zeitliche Zuordnung. Die [sieben Tests](../../steuerung/werkzeuge/lernreise/marken/test_marken.py) prüfen unter anderem fehlende und doppelte Stränge, falsche Markierungen, vertauschte Klassen und eine veränderte App-Quelle. Die automatischen Tests laden keine PDF-Dateien. Die Sichtung war eine Modellprüfung. Eine unabhängige fachliche Bestätigung von Vollständigkeit, inhaltlicher Tiefe, selbstständiger Anwendung und Lernerfolg steht aus.

```sh
python3 -B steuerung/werkzeuge/lernreise/marken/pruefen.py
python3 -B -m unittest discover -s steuerung/werkzeuge/lernreise/marken -v
```

Der [Quellenabgleich](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52288522089/job/161705980311) wurde mit dem separat festgelegten [Werkzeugstand](https://github.com/mrdevn4ever-sys/learning-game-m/commit/52b279b4dd07c4947205d43c134e3a41c272cf0a) ausgeführt. Die [Swift-Tests](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52287777497/job/161703493713) vergleichen die tatsächlich auswählbaren Klassen, Stufen und Rückblicke. Der zugehörige [iPad-Lauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52288626305) muss die Bedienung erst noch bestätigen.
