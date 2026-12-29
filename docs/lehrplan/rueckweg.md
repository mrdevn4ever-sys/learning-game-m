# Wer hat das letzte Plättchen bewegt?

Beobachtung für das frühere Rechenheft mit 8 + 7 am [Produktstand b3dab44](https://github.com/mrdevn4ever-sys/learning-game-m/commit/b3dab4432992cb484b863e6e6711cfc807868ba2). Die neueren [Rechenwege](rechenweg.md) und der gesonderte Phase-0-Prüfer haben eigene Regeln. Diese Prüfung verwendet nur synthetische Folgen. Sie betrifft die Auswertung in Swift. Eine App-Demonstration wurde dabei nicht am iPad bedient.

## Getrennte Untersuchung von Beobachtungslücken · 29. Dezember 2026

Die [neue Probe zu RT-16](pruefwege-cb7fd96.md) betrifft zwei aufeinanderfolgende Rücknahmen desselben Materials bei lückenhafter Beobachtung. Der unten beschriebene Swift-Fall RT-17 untersucht, ob ein Gegenzug der App als eigene Leistung zählen könnte. Die Ergebnisse sind getrennt zu lesen.

## Was das Kind tatsächlich gemacht hat

Das Kind legt zwei Plättchen von rechts nach links. Nun liegen zehn links und fünf rechts. Die App bewegt ein linkes Plättchen in die Reserve, dann wieder zurück. Beide folgenden Fälle sehen am Ende gleich aus.

| Verlauf | Aussage über den aktuellen Weg | Was erhalten bleibt |
|---|---|---|
| Die App nimmt ihren eigenen Zug mit Verweis auf genau dieses Ereignis zurück. | Der bestehende Test für den unveränderten Kindweg im Entwicklungsheft bleibt erfüllt. | Zeitpunkt und frühere Hilfe bleiben am ursprünglichen Zug. |
| Die App legt das anfangs links liegende Plättchen mit einer neuen Bewegung zurück. | Die Herkunft des ganzen Bildes bleibt offen. | Der frühere Weg und eine bestätigte Antwort bleiben getrennt belegbar. |
| Die App legt ein vom Kind verschobenes Plättchen mit einer neuen Bewegung zurück. | Die derzeitige Bewegung stammt von der App. Es gibt keine positive Aussage zum eigenen Weg. | Ein früherer eigener Zehnerschritt bleibt historisch erhalten. |
| Den Umweg beendet die App vor allen noch wirksamen Kindbeiträgen. | Der danach selbst gelegte Weg kann zählen. Bei ungeklärter Hilfe unterbleibt die Aussage zur Hilfefreiheit. | Der Umweg wird als eigener Vorgang ausgewertet. |

Die [Ereignisprüfung](../../produkt/Packages/Sources/TaskEngine/TaskEngine.swift) berücksichtigt für jedes Plättchen die letzte noch wirksame Bewegung ab dem ersten noch beitragenden Zug. Der [Bericht](../../produkt/Packages/Sources/LearningEngine/LearningEngine.swift) verwendet diese Zuordnung auch für sieben, sieben und eins. Meldungen über den aktuellen Weg, einen früheren Weg und das Ergebnis bleiben voneinander unabhängig. Die [sechs zusätzlichen Tests](../../produkt/Packages/Tests/LearningEngineTests/RueckkehrTests.swift) prüfen auch eine weitere, unbeteiligte Rücknahme und die erneute Herstellung durch das Kind.

## Vergleich mit denselben 24 Folgen

[Vorher](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52243102334/job/161556887245) gab es sechs unerlaubte Zuschreibungen. Sie traten stets bei einem Plättchen am ursprünglichen Ort auf, mit und ohne zusätzlichen Hinweis sowie mit den Eingaben 15, 14 und ohne Abgabe. [Nach der Änderung](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52244621079/job/161561710406) stimmten alle 24 Verläufe. Verglichen wurden auch die ursprünglichen Positionen, der historische Beleg und die richtige, falsche oder noch ausstehende Zahl. Die [gleiche Swift-Probe](../../steuerung/werkzeuge/lernreise/rueckweg/Herkunft.swift) wurde zweimal gegen die unveränderten Quelldateien des jeweiligen Stands kompiliert.

### Prüfung der Fehlererkennung

Ein [Zwischenstand](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52243709408/job/161558827639) bestand die Swift-Tests, aber die bestehende Gegenprobe konnte die absichtliche Änderung am Positionsvergleich nicht einsetzen. Am aktuellen Stand prüft das Programm den Ereignistyp vor dem unveränderten Positionsvergleich. Die 26 Prüfungen der Reparaturbedingungen und der gesamte Block mit 112 App-Werkzeugtests bestanden. Die Prüfprogramme blieben unverändert.

## Ein neuer Zug zwischen zwei Beiträgen

Die [zweite Probe](../../steuerung/werkzeuge/lernreise/rueckweg/Zeitfolge.swift) wählt zwei verschiedene von sieben Plättchen in beiden Reihenfolgen, zwei ursprüngliche Plättchen und beide Hinweisfälle. Das ergibt 42 × 2 × 2 = 168 Folgen. Zuerst sehen wir nur einen Teil des eigenen Wegs. Dann legt das Kind den ersten Beitrag erneut. Nach zweimaligem Rückgängigmachen ist der erste Zustand wieder wirksam. Nach dem Speichern und Lesen der Ereignisse muss er gleich beurteilt werden.

Beim [Durchlauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52244624198/job/161561720160) stimmten alle 672 Beobachtungen. Der [Ergebnisabgleich](rueckweg-b3dab44.json) nennt beide Produktstände und die Prüfläufe. Zum Wiederholen aus der Projektwurzel mit Docker das [Skript](../../steuerung/werkzeuge/lernreise/rueckweg/pruefen.sh) mit Bash starten. Es baut die vier Module und die beiden Proben in einem temporären Verzeichnis. Der Compiler läuft ohne Netz. Die eingebetteten Prüfroutinen der Läufe stimmen mit den hier abgelegten Swift-Dateien überein. Das zusammengefasste lokale Startskript wurde auf Shell-Syntax geprüft.

Diese vorsichtige Behandlung eines neuen App-Gegenzugs betrifft P1-DETOUR-INVERSE aus der [Liste der Sonderfälle](../../steuerung/phase1-sonderfaelle.md). Das [ursprüngliche Urteil RT-17](../red-team-register.md) bleibt erhalten. Die Aussage beim echten Undo gilt für die vorhandenen Tests des Entwicklungshefts. Die gesonderten Regeln zu P1-DETOUR-RESTORE, zusammengesetzten Handlungen, Beobachtungslücken und unabhängiger Abnahme werden damit nicht abschliessend bewertet.
