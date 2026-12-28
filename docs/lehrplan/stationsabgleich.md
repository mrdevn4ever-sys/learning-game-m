# Vom kantonalen Eintrag zur Lernstation

[Produkt dd13600](https://github.com/mrdevn4ever-sys/learning-game-m/commit/dd1360094c89384c1154df93cdba7d30f272fa5e) · [Ergebnis im Prüfprotokoll](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52404931816/job/162102420101) · [Programm](../../steuerung/werkzeuge/lernreise/stationsabgleich/stationen.py) · [Acht Tests](../../steuerung/werkzeuge/lernreise/stationsabgleich/test_stationen.py)

Die Prüfung beginnt mit jeder Zeile der beiden hinterlegten kantonalen Register. Sie sucht den passenden Code in 28 Swift-Dateien mit Stationsdaten und vergleicht die Stationskennung, den Titel und die empfohlene Klasse. Die Klasse muss zu einem der vermerkten Zyklen passen. Die Quellenadresse muss zum kantonalen Lehrplanportal gehören. Jeder Eintrag braucht eine oder mehrere positive Seitenzahlen.

| Register | Klasse 1 | Klasse 2 | Klasse 3 | Klasse 4 | Klasse 5 | Klasse 6 | Einträge |
|---|---:|---:|---:|---:|---:|---:|---:|
| [LU](stufen-LU.tsv) | 237 | 222 | 198 | 197 | 226 | 201 | 1’281 |
| [BE](stufen-BE.tsv) | 237 | 222 | 197 | 198 | 226 | 201 | 1’281 |

Von 1’405 verschiedenen Codes kommen 1’157 in beiden Listen vor. Je 124 kommen nur in einer der beiden Listen vor. Alle 1’405 gelesenen Datensätze sind mindestens einmal zugeordnet. Die Zuordnung eines Codes zu einem Schuljahr ist eine Empfehlung innerhalb der App.

## Welche Inhalte hinterlegt sind

Für jede Station sind zwölf Textfelder befüllt. Geprüft werden Titel, Lernziel, Sachwissen, Auftrag, Hinweis, Zwischenschritt, Beispiel, Kontrollfrage, Begründung, neue Anwendung, Selbstkontrolle und Grenze der Aussage. Jede Kontrollfrage hat mindestens zwei verschiedene, nicht leere Optionen und einen Index innerhalb dieser Liste. Der Auftrag und die neue Anwendung dürfen keinen wortgleichen Text haben.

Für beide Profile wurden die Textfelder nach Entfernen äusserer Leerzeichen verglichen. In zehn Feldern gibt es pro Kanton jeweils 1’281 verschiedene Texte. Titel und Tipps sind teilweise identisch. Die zwei Sportstationen fragen nach demselben freien Bein. Eine behandelt den Schrittsprung, die andere den Schersprung.

| Profil | Feld | Gemeinsamer Wortlaut | Unterschiedliche Codes |
|---|---|---|---|
| LU | Tipp | Welches Bein war beim Abdruck frei? | BS.1.B.1.2d, BS.1.B.1.3d |
| LU | Titel | Der Weg zum Baumhaus | BS.2.A.1.4d, FS2F.3.B.1.c |
| LU | Titel | Am Glacestand | D.3.C.1.a, FS2F.3.A.1.a |
| LU | Titel | Leise Pfoten | D.4.D.1.a, MU.4.A.1.a |
| BE | Tipp | Welches Bein war beim Abdruck frei? | BS.1.B.1.2d, BS.1.B.1.3d |
| BE | Titel | Leise Pfoten | D.4.D.1.a, MU.4.A.1.a |

## Aussagegrenze

Beim [ersten Lauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52381801911/job/162023971376) erkannte das Werkzeug einen leeren Titel als Abweichung vom Register. Die Feldprüfung läuft nun zuerst. Ein leerer Titel wird als fehlendes Feld gemeldet, ein anderer ausgefüllter Titel als Abweichung. Beide Prüfungen bleiben aktiv.

Die Gegenproben verändern Kopien im Arbeitsspeicher. Sie prüfen unter anderem eine fehlende und eine doppelte Zeile, falsche Klasse und Quelle, leere Hilfen, identische Aufgaben, gleiche Wahlmöglichkeiten und unzulässige Lösungsnummern.

Diese Kontrolle belegt die Struktur des eingebundenen Materials. Sie liest keine externen PDF-Dateien erneut ein und entscheidet weder über die Richtigkeit einer Lösung noch über die fachliche Tiefe, den Lernerfolg oder die Bedienung am Gerät. Die [kantonalen Fundstellen und ihre Grenzen](abdeckung.md), die [Fächer pro Klasse](fachuebersicht.md) und der [Stand der Abnahme](abnahme.md) ergänzen diese Auswertung.

## Erneut ausführen

Im Repository mit Python 3.14 die folgenden Befehle ausführen. Das letzte Argument verweist auf das geprüfte Arbeitsverzeichnis mit dem Ordner produkt und den dazugehörigen Registern.

```sh
python -B steuerung/werkzeuge/lernreise/stationsabgleich/test_stationen.py .
python -B steuerung/werkzeuge/lernreise/stationsabgleich/stationen.py .
```
