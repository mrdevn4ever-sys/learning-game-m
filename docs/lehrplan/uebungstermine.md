# Wiederholen nach einer Pause

[App bd7e842](https://github.com/mrdevn4ever-sys/learning-game-m/commit/bd7e842113a07b6822ff6b806bd4b8078ffb89c4) · [Prüfungen des Pakets](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52409513561/job/162117773864) · [Kontrolllauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52410325798/job/162120495080) · [iPad-Diagnose](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52410609312)

## Eine zweite Zahlenfrage

In der Lernreise «Lernmaterial» öffnen und in der gewählten Klasse unter Mathematik ins Matheatelier gehen. Beispiel aus der ersten Reihe der ersten Klasse. Vier Kinder, zwei Stühle. Wer 6 einträgt, bekommt eine Rückfrage zu den Paaren. Beim Zwischenschritt passen 2. Nach der Korrektur im ersten Feld auf 2 kann das Kind den Zusatz mit 3 prüfen. Der Rückblick zeigt die geänderte Eingabe und den Zusatz getrennt an. Er unterstellt keine Ursache für die erste Zahl.

Erst «Für die nächste Übung merken» legt einen Vergleich im Reisebuch des aktuellen Bildprofils an. Der Vorschlag kann ganz ohne Vormerkung genutzt werden. Bei geöffneten Spielkarten, im Legeweg und beim Blättern in einer anderen Klasse gibt es keinen Schreibzugang für diese Reihe. Die sechs Aufgaben jeder Reihe kann man weiterhin frei ausprobieren.

| Beobachtung auf diesem Blatt | Nächster Vorschlag laut Gerätezeit |
|---|---|
| Eine abweichende Zahl, ein geöffneter Tipp oder ein geöffneter Lösungsweg, auch bei Korrektur | Nach 24 Stunden |
| Hauptfrage passend, keine dieser Hilfen oder Abweichungen, Zusatz ohne Zahlenvergleich | Nach 72 Stunden |
| Hauptfrage und Zusatz passend, keine dieser Hilfen oder Abweichungen | Nach 168 Stunden |
| Leeres Hauptfeld oder unlesbare Schreibweise | Kein neuer Termin |

Die Zeit beginnt mit dem Merken. Die Vorgaben sind Übungsregeln. Sie belegen weder selbstständiges Lösen noch eine optimale Wartezeit. Das Gerät kann weitere Hilfen ausserhalb der App und die tatsächlich vergangene Zeit nicht prüfen. Ein Rücksprung der Uhr bei einem Eintrag macht vorhandene Zeiten unsicher. Dann ist freies Üben weiterhin möglich. Ein Kind kann einen Termin im Matheatelier entfernen und neu beginnen.

Im Matheatelier und unter «Heute wiederholen» erscheint jeweils die nächste der sechs Varianten in der Reihe. Nach der sechsten kommt wieder die erste. Das Blatt beginnt ohne die alten Eingaben und ohne geöffneten Vergleich. Eine andere Variante, ein zu früh begonnenes Blatt oder ein veralteter Knopf ersetzt den Termin nicht. Beim blossen Öffnen bleibt der Termin stehen. Der gemerkte Vergleich ändert sich durch freies Weiterüben auf demselben Blatt nicht.

## Was im Reisebuch steht

Der [Vergleich](../../produkt/Packages/Sources/TaskEngine/Atelierplan.swift) hält beim Hauptfeld und den Zusatzfeldern den ersten und letzten gültigen Vergleich sowie das Auftreten einer Abweichung fest. Ein neuer abweichender Hauptwert löst den Zusatz von der alten Hauptantwort. Der Eintrag enthält ausserdem Aufgabe, Kanton, Klasse, Versionszähler, angeforderte Hilfen und Zeiten. Die Eingaben selbst, Skizzen und Notizen bleiben ausserhalb des Journals. Der Bericht unter «Lernstationen» nennt die Tätigkeit und die beobachteten Vergleiche. Das Entfernen einer Erinnerung lässt das Blatt im Bericht. Das Zurücksetzen der Lernreise entfernt die Einträge des gewählten Profils.

## Tagesziel, Übungsweg und Denkfragen

- Der Rückblick öffnet ein angefangenes Tagesziel oder wählt das fällige Thema direkt aus. Nach einer Kurzaufgabe hat die Anwendung mit verändertem Auftrag einen eigenen Abschnitt. Die beiden Termine können auseinanderliegen. Wer dieselbe Kurzaufgabe erneut öffnet, kann diese zuerst beenden.
- Ein offener Einstieg im anderen Kanton sperrt die fällige Anwendung im eigenen Kanton nur dann, wenn der benötigte Teil selbst belegt ist. Eine offene Arbeit im gewählten Kanton bleibt unter «Hier weitermachen».
- Die drei Denkfragen bleiben auch dann abgeschlossen, wenn der nächste Tag ausserhalb des darstellbaren Kalenders liegt. Nach einer erkannten Zeitstörung zeigt eine erneute Runde «Zeitabstand unklar». Ältere gültige Spielstände bleiben abspielbar.

## Prüfungen und Grenzen

Der [erste Lauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52407995212/job/162112695871) meldete neun Abweichungen. Der zweite Lauf trennt die neue Anwendung vom ursprünglichen Wiederholungstermin und den Zeitbeleg vom blossen Übungsvorschlag. Zwei ungültige Testvoraussetzungen werden jetzt ausdrücklich als Gegenproben geprüft. Die echte Mathe-Spielrunde und eine Eingabe mit sechs Ziffern prüfen danach die ursprünglich beabsichtigten Fälle.

Die [zehn Prüfungen zum Matheatelier](../../produkt/Packages/Tests/TaskEngineTests/AtelierplanTests.swift) kontrollieren unter anderem die Wiederaufnahme, den ganzen Umlauf durch die sechs Varianten, getrennte Profile, den Export und einen echten Schreib- und Lesevorgang im temporären Testverzeichnis. Die [getrennte Terminprobe](../../steuerung/werkzeuge/lernreise/atelier/Terminprobe.swift) gibt für jede der 108 Aufgaben in beiden Kantonen acht Vergleichsfolgen vor. Die 1’728 Kombinationen ergeben 5’184 Prüfzeitpunkte jeweils eine Sekunde vor, auf und nach dem Termin. Zusätzlich werden frühe Übernahmen, die andere Kantonswahl, doppelte Übergaben, Uhrenwechsel und das Entfernen geprüft. Der Lauf nutzt die Produktlogik mit getrennt festgelegten Zeitwerten. Eine unabhängige pädagogische Prüfung steht aus.

Für die praktischen Stationen gelten drei Korrekturen. Bei einer richtigen Tonfolge bleibt die Variante an den jeweiligen Auftrag gebunden. Die Legende der Pulswerkstatt erklärt den Strich als Feld ohne neuen Einsatz. Ein bemaltes Bild bleibt nach Ausschöpfen der 32 Rücknahmen im Rückblick sichtbar. Der Speicher- und Bildschirmnachweis am Gerät ist für alle Wege [offen](geraetecheck.md).
