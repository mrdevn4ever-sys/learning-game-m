# Aufgaben wiederfinden und wiederholte Fehlstarts verhindern

[App 113d2ad](https://github.com/mrdevn4ever-sys/learning-game-m/commit/113d2ad1cb663b0d0b86ab7420d8605f1fd86e2b) · [Testplanung 7291528](https://github.com/mrdevn4ever-sys/learning-game-m/commit/729152813ee5a7414a6551e355c9b387d5bdec7d) · [Vorlagen und Vorprüfung de0d192](https://github.com/mrdevn4ever-sys/learning-game-m/commit/de0d192d88c1918be2ffe6f2b33178690d96a418) · [Messwerte und Testkennungen](sprachkarten-113d2ad.json)

## Wiederholte Fehlstarts

Am 29. Dezember endeten [145 verschiedene Läufe](laeufe-2026-12-29.json) mit Fehlern. 33 waren schon am Vortag gestartet. Von den 84 Läufen mit Abweichungen am historischen App-Baum starteten 83 erst nach dem ersten Befund. Der [Bericht zum Startverhalten](startbefund-d8ce758.md) trennt Startzeit, Abschlusszeit und Zuordnung. Der [Lauf zur Hausaufgabe](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52267923239/job/161637406466) gehört zur iPad-Gruppe.

Die [Einzelprobe](../../steuerung/werkzeuge/lernreise/sammelprobe/einzelprobe.py) und die [Sammelprobe](../../steuerung/werkzeuge/lernreise/sammelprobe/buendeln.py) fordern beim direkten Aufruf von `phase0-ci` in einem Shellschritt einen Erhaltungsbericht zum gebundenen Produkt. Die [Prüfung](../../steuerung/werkzeuge/lernreise/sammelprobe/altstand.py) vergleicht den Checkout und die sechs Verzeichnisse der historischen Basis. Bei fehlenden, widersprüchlichen oder abweichenden Angaben bleiben die Ausgaben leer. Das gilt für die lokale Erstellung und Prüfung von Zusatzdiagnosen. Wer einen Diagnosezweig direkt auf GitHub erstellt, durchläuft diese Kontrolle nicht. Indirekte Aufrufe und die Beschreibung der Änderungen bleiben separat zu prüfen.

### Gegenprobe mit den 84 archivierten Vorlagen

1. Jeden Eintrag aus der [Zuordnung](altstand-2026-12-29.json) über die Laufnummer mit dem Workflow-Commit der [Laufliste](laeufe-2026-12-29.json) verbinden. Die Datei `.github/workflows/geraeteprobe.yml` auf diesem Commit als Daten lesen. Die SHA-256-Werte je Lauf stehen in den [Messwerten](sprachkarten-113d2ad.json).
2. Für 63 Produkte die vorhandenen Erhaltungsberichte verwenden. Für die übrigen 21 die sechs Verzeichniskennungen des dokumentierten Git-Baums mit der Basis vergleichen und die Angaben für den Leser zusammenstellen. Kein Befehl aus der Vorlage wird ausgeführt.
3. Die gemeinsame Funktion `erhaltungsprobe` mit der eingelesenen Vorlage zuerst ohne Bericht und dann mit den Angaben aufrufen. Alle 84 Fälle scheiterten ohne Bericht. Mit Angaben meldeten alle 84 genau die Verzeichnisse `produkt/App` und `produkt/Packages`. Die [zusätzlichen Tests](../../steuerung/werkzeuge/lernreise/sammelprobe/test_buendeln.py) prüfen beide Kommandozeilen einschliesslich unveränderter Ausgabe ohne direkten Aufruf und erfolgreicher Ausgabe bei übereinstimmenden Verzeichnissen.

## Sprachkarten

Im Satzbau hat jede der 248 Karten ein eigenes [Thema](../../produkt/Packages/Sources/TaskEngine/Satzbau.swift). Ein Beispiel ist «Bewegungsspiel». Die [Wiederholung](../../produkt/Packages/Sources/TaskEngine/Wiederblick.swift) unterscheidet die beiden Richtungen der Wortkarte und den zweiten Satz. Unter [Weiterlernen](../../produkt/Packages/Sources/TaskEngine/Weiterlernen.swift) bleibt auch die Suche nach dem bisherigen Code möglich. Für den offenen zweiten Satz durchsucht die App nur Thema, Bereich und Kennung. Die Lösungen stammen weiterhin aus denselben Satzpaaren.

Die [Listen](../../produkt/App/Chnobel/Views/WortkartenView.swift) ermitteln den nächsten Termin je Sprachvorrat und Richtung. Sie aktualisieren sich auch nach Rückkehr aus dem Hintergrund und einer Änderung der Systemzeit. Eine begonnene Runde behält ihre Reihenfolge. Der [Elternbericht](../../produkt/Packages/Sources/TaskEngine/Reisebericht.swift) trennt beide Wortrichtungen, Satzpaare und Nachrichten. Nur die jüngste jeweilige Übung nennt den aktuellen Termin. Ein noch offenes Satzpaar nennt stattdessen den ausstehenden zweiten Satz. Die Vorschau zählt Ausflüge und Kurzaufgaben, ohne Antworttexte dafür zu erzeugen.

## Acht Musikstationen

| Kennung | Station | Geänderte Felder |
| --- | --- | --- |
| MU.1.B.1.2c | Wer ist da? | Transfer |
| MU.2.B.1.c | Rap oder Marsch | Auftrag |
| MU.3.B.1.f | Der Hut verwandelt sich | Transfer |
| MU.4.C.1.g | Wer spielt in der Band? | Auftrag |
| MU.5.B.1.d | Ein Tanz mit Spiegelbild | Beispiel |
| MU.5.C.1.c | Drei Teile für die Klasse | Beispiel |
| MU.5.C.1.e | Was ich tatsächlich gehört habe | Beispiel |
| MU.6.B.1.b | Punkte auf Wanderschaft | Auftrag, Beispiel |

Die [Gegenproben](../../produkt/werkzeuge/lernreise/test_musikstationen.py) betreffen unter anderem den ersten Einsatz beider Gruppen, Klatschen und Patschen, die Armhaltung vor dem Spiegel und die Lage der Töne auf der Notentreppe. Alle acht neuen Prüfungen scheiterten an der jeweiligen alten Fassung. Die 22 Musiktests und der Abgleich der 110 Stationen mit drei eingebetteten Fassungen bestanden. Bewertungsdaten und Zuordnungen blieben gleich. Die musikalische Ausführung wurde nicht beobachtet.

## Grenzen der Prüfung

- 320 lokale Python-Tests bestanden. 78 prüfen Inhalte und Zugänge, 138 die Planung mit eingesetzter Vorzählung und nachgebildeten Geräteergebnissen und 104 die lokalen Prüfwerkzeuge. Wiederholte Durchgänge zählen nur einmal.
- Zwei lokale Zählungen über 214 Swift-Dateien ergaben 2’439 Paket-, 57 native und 266 UI-Testdefinitionen. Die 2’753 bisherigen Definitionen blieben erhalten. Neun Pakettests kamen dazu. Bei den 323 Gerätefällen stimmten Kennungen, Definitionen und Gruppenzuordnung mit dem Vorgänger überein.
- Die drei lokalen Git-Auswahlen umfassten 334, 388 und 72 Dateien. Die ausgewählten Inhalte, Baum- und Commitkennungen wurden verglichen. Beim Aufbau der Teilkopien meldete Git ein fehlendes Objekt ausserhalb der Auswahl. Es liegt kein Ergebnis eines vollständigen Checkouts mit Swift und Xcode vor.
- Um 15.24 Uhr UTC lief der [iPad-Auftrag für 3a9e342](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52764742965/job/163314184757) bei den neun Einstiegsprüfungen. Eine lokale Probe mit dieser offenen Laufnummer blockierte die Ausgabe eines weiteren iPad-Auftrags. Für 113d2ad wurde kein GitHub-Auftrag gestartet.
- Auf diesem Produkt fehlen die Ausführung der Swift-Tests, die [Geräteprüfung](geraetecheck.md), eine unabhängige Abnahme und die Verarbeitung eines signierten internen TestFlight-Builds. Alle [13 Kriterien](abnahme.md) bleiben offen.
