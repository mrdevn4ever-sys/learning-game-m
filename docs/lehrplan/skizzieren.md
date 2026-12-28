# Zeichnen, Schreiben und Prüfen auf dem iPad

[Quellstand da7125f](https://github.com/mrdevn4ever-sys/learning-game-m/commit/da7125faa4bd39145a869646643f172de2d16885) · [Paketdurchlauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52331547998/job/161851679281) · [Aufteilung und Gegenproben](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52332427585/job/161854652076) · [Apple-Diagnose](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52332588097)

## Mein Entwurf

Im Medienlabor eine Aufgabe öffnen und «Schreiben oder zeichnen» wählen. Ein Kind kann seinen Plan tippen, zeichnen oder laut erklären. Zum Zeichnen lässt sich die Tastatur schliessen. Mit «Strich zurück» verschwindet die letzte Linie. «Wiederherstellen» holt sie an dieselbe Position zurück. Der Text bleibt in beiden Fällen stehen.

Nach einer neuen Linie gilt die geänderte Zeichnung. Die zuvor zurückgenommenen Striche lassen sich dann nicht mehr herstellen. Beim Zuklappen bleibt der Entwurf auf diesem Blatt verfügbar. «Entwurf leeren» fragt zuerst nach. «Behalten» verwirft den Löschwunsch. «Entwurf löschen» entfernt den Text und auch die zurückgenommenen Striche. Eine vorbereitete Löschung für eine ältere Zeichenfläche gilt nicht für deren Nachfolger.

Die [freie Skizze](../../produkt/Packages/Sources/InputKit/FreieSkizze.swift) ist flüchtig. Die [Ansicht](../../produkt/App/Chnobel/Views/LernmaterialView.swift) übernimmt nur Striche des aktuellen Blatts. Die Zeichenfläche wird mit einem festen Seitenverhältnis dargestellt. Getippte Ideen haben einen eigenen Zugang. Die Anzeige der Strichzahl sagt nichts über die Qualität der Zeichnung. Ein Entwurf erzeugt keinen Leistungsnachweis. Das separate [Hausaufgabenblatt](hausaufgaben.md) kann auf ausdrücklichen Wunsch gespeichert werden.

Die [zehn Tests](../../produkt/Packages/Tests/InputKitTests/FreieSkizzeTests.swift) vergleichen unter anderem 100 Rücknahmen und 100 Wiederherstellungen mit den jeweiligen Teilfolgen. Sie prüfen eine geänderte Linie, mehrfach gemeldete Gesten, gleiche Striche an verschiedenen Positionen, überholte oder abgelehnte Schreibzugriffe und den Wechsel auf ein anderes Blatt. Diese Prüfungen nutzen einfache Werte anstelle der Striche des Apple Pencil. Zwei neue Bedienfälle prüfen [Rücknahme und Löschen](https://github.com/mrdevn4ever-sys/learning-game-m/blob/da7125faa4bd39145a869646643f172de2d16885/produkt/App/ChnobelUITests/LernmaterialUITests.swift#L1141) sowie [Texteingabe und Aufgabenwechsel](https://github.com/mrdevn4ever-sys/learning-game-m/blob/da7125faa4bd39145a869646643f172de2d16885/produkt/App/ChnobelUITests/LernmaterialUITests.swift#L1182) in der App. Ein [dritter Bedienfall](https://github.com/mrdevn4ever-sys/learning-game-m/blob/da7125faa4bd39145a869646643f172de2d16885/produkt/App/ChnobelUITests/LernmaterialUITests.swift#L2304) prüft die Kurzaufgabe. Alle drei Geräteergebnisse stehen aus.

## Zwei Wege zur gleichen Frage

In der Kurzaufgabe bleibt der erste Entwurf nach dem Wechsel zum Vergleich zugänglich. Auf [4069043](https://github.com/mrdevn4ever-sys/learning-game-m/commit/4069043c9c48a0601457876d52d83ef23aad97c3) hing die Anzeige noch vom sichtbaren Inhalt ab. Wer den letzten Strich bei leerem Text zurücknahm, konnte «Wiederherstellen» nicht mehr erreichen. Beim Löschen des letzten Buchstabens verschwand das Eingabefeld. Jetzt sind «Dein erster Weg» und «Jetzt anders» zwei einzeln beschriftete Blätter. Die acht Bedienelemente jedes Blatts haben getrennte Kennungen.

Beim Test zuerst eine einzelne Linie zeichnen und selbst vergleichen. Diese Linie zurücknehmen. Auf dem zweiten Blatt «Mit zwei Karten» schreiben. Zurück auf dem ersten Blatt die Linie wiederherstellen. Der neue Satz darf im ersten Textfeld nicht erscheinen. Auf dem zweiten Blatt muss der Satz noch stehen, die Zeichenfläche muss leer bleiben. Die [Umsetzung](../../produkt/App/Chnobel/Views/PruefheftView.swift) führt beide Eingaben in separaten Notizen.

## Freiwillige Kopie ins Schreibheft

Im direkten Medienlabor und bei den Zielwegen ist die Schreibmappe an dasselbe Bildprofil wie die Aufgabe gebunden. Die Einladung zum Übernehmen erscheint nur dort, wo das Blatt einen Schreibknopf anbietet, das Profil verfügbar ist und der Entwurf Text enthält. Im [Schreibheft](../../produkt/App/Chnobel/Views/SchreibheftView.swift) erscheint eine Kopie des Textes. Erst das bewusste Sichern legt sie ab. Beim Verwerfen der Kopie muss der Entwurf im Medienlabor unverändert bleiben. Die Zeichnung wird nicht übertragen. Beim Verlassen einer Aufgabe darf man nicht mit einer Wiederherstellung freier Entwürfe rechnen. Zum Teil werden sie schon beim Wechsel der App in den Hintergrund verworfen.

## Was auf dem älteren Stand geschah

Der [Simulatorlauf auf 58b57ad](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52228455546/job/161510467397) lieferte die folgenden Beobachtungen. Die erste Spalte verweist auf die entsprechende Prüfung im aktuellen Stand.

| Bedienweg | Letzter Tastendruck | Letzte gesuchte Kennung | Wischversuche | Abstand in Sekunden |
|---|---|---|---:|---:|
| [Aufgabe wechseln](https://github.com/mrdevn4ever-sys/learning-game-m/blob/da7125faa4bd39145a869646643f172de2d16885/produkt/App/ChnobelUITests/LernmaterialUITests.swift#L2381) | `tag-kurz-anders` | `ziel-kurz-anders` | 12 | 59,18 |
| [Auf Fälliges eingrenzen](https://github.com/mrdevn4ever-sys/learning-game-m/blob/da7125faa4bd39145a869646643f172de2d16885/produkt/App/ChnobelUITests/LernmaterialUITests.swift#L2502) | `tag-wiederholen` | `tag-leer` | 12 | 56,98 |
| [Quelle beim Mond](https://github.com/mrdevn4ever-sys/learning-game-m/blob/da7125faa4bd39145a869646643f172de2d16885/produkt/App/ChnobelUITests/LernmaterialUITests.swift#L970) | `wissen-fall-start` | `wissen-fall-quelle` | 0 | 7,43 |
| [Bruchblatt wechseln](https://github.com/mrdevn4ever-sys/learning-game-m/blob/da7125faa4bd39145a869646643f172de2d16885/produkt/App/ChnobelUITests/LernmaterialUITests.swift#L4536) | `bruch-blatt-schritt` | `wert-stift` | 12 | 48,75 |
| [Bildhilfe öffnen](https://github.com/mrdevn4ever-sys/learning-game-m/blob/da7125faa4bd39145a869646643f172de2d16885/produkt/App/ChnobelUITests/LernmaterialUITests.swift#L470) | `bildweg-hilfe` | `bildweg-hinweis` | 12 | 45,48 |
| [Skizze in Hausaufgaben](https://github.com/mrdevn4ever-sys/learning-game-m/blob/da7125faa4bd39145a869646643f172de2d16885/produkt/App/ChnobelUITests/LernmaterialUITests.swift#L1212) | `haus-zeichnen` | über Beschriftung gesucht | 0 | 10,18 |

Der Abstand beginnt beim Antippen und endet mit der letzten Zeitangabe in den XCTest-Meldungen dieses Falls. Er umfasst auch die Suche, die Wartezeit und die Fehlersuche des Testprogramms. Er misst keine Reaktionszeit der App. Die [Auswertung](../../steuerung/werkzeuge/lernreise/ipadfolgen/ablauf.py) gibt nur die für die elf Methoden festgelegten Namen, Aktionen und Zahlen aus. Eine gesuchte Kennung belegt noch keine erfolgreiche Anzeige.

## Was der erneute Lauf zeigen muss

| Bereich | Überarbeitung und Prüfkriterium |
|---|---|
| Tagesziel | Der Filter lässt sich über die ganze Zeile bedienen und meldet den ausgewählten Zustand. Bei einer leeren Liste führt «Jetzt frei üben» wieder zur Auswahl. Beide Rückwege sind zu prüfen. |
| Andere Aufgabe | Die nächste Seite zeigt den Grund des Vorschlags. Bei einem blockierten oder veralteten Vorschlag erscheint eine eigene Erklärung. Erst das bewusste Öffnen darf die neue Frage zeigen. |
| Mond | Die Quelle steht unter der Frage. Sie muss vor und nach der Hilfe sowie nach der Korrektur zur selben Karte gehören. Die Rückmeldung soll bei grosser Schrift und mit VoiceOver erreichbar bleiben. |
| Bruchrechnung | Die gesamte Werkstatt zeigt ein Blatt mit dem jeweiligen Ziel. Erst die Übernahme ändert die zugehörige Eingabe. Das Schliessen nach der bestätigten 9 muss den bisherigen Rechenschritt unverändert lassen. |
| Bildweg | Die Hilfe steht vor den Antworten. Nach dem Speichern erscheint der Tipp an dieser Stelle. Nach einem Wechsel des Kantons und Neustart müssen die ursprüngliche Auswahl und der Tipp im richtigen Profil erscheinen. |
| Hausaufgaben | Der eigene Knopf öffnet den Zeichenbereich. Nach Zu- und Aufklappen müssen die Striche erhalten sein. Zum Entfernen ist eine Bestätigung nötig. Das vorhandene gespeicherte Blatt bleibt bis zum Ersetzen oder Löschen unverändert. |

Die sechs Fälle gehören zu den [34 offenen Nachprüfungen](geraetecheck.md). Die Ursache der damaligen Gerätefehler ist anhand der Protokollzeilen allein nicht entschieden. Offen bleiben die Ausführung der [242 Gerätefälle](ipadfolgen-da7125f.json), der zusammenhängende Pflichtlauf, der unabhängige Vergleich von Ausgabe und Bedienung sowie die Abnahme.

## Zwei weitere Beobachtungen aus einem älteren Lauf

Der [Lauf auf b707f60](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52204190914/job/161432761965) erreichte die Grenze von 305 Minuten. Aus den [67 abgeschlossenen Oberflächenfällen](ipad-zeitwerte-117.json) ergaben sich 57 Erfolge und zehn Fehler. Acht Methoden waren bereits bekannt. Die folgenden zwei kommen hinzu.

| Fall im aktuellen Stand | Beobachtung im älteren Lauf | Was zu prüfen ist |
|---|---|---|
| [Frühere Wortkarte in der 6. Klasse](https://github.com/mrdevn4ever-sys/learning-game-m/blob/da7125faa4bd39145a869646643f172de2d16885/produkt/App/ChnobelUITests/LernmaterialUITests.swift#L1908) | Nach der Wahl «6. Klasse» lief die Suche nach «lernreise-englisch» in eine Zeitüberschreitung. | Nach dem Klassenwechsel müssen Fachknopf, Karte und verdeckte Rückseite erreichbar sein. Die Wortkarte soll erst nach der Prüfung das Beispiel zeigen. Der Rückblick nach dem Neustart muss den ersten Versuch berücksichtigen. |
| [Kurzantwort im Rückblick](https://github.com/mrdevn4ever-sys/learning-game-m/blob/da7125faa4bd39145a869646643f172de2d16885/produkt/App/ChnobelUITests/LernmaterialUITests.swift#L2904) | Nach «tag-kurz» war der Test für «frei-start» erfolglos. | Vom Tagesziel zur Kurzaufgabe wechseln. Nach einem falschen Erstversuch eine Hilfe anfordern, korrigieren und neu starten. Die Hilfe muss beim zweiten Versuch stehen. Die anderen Teile des Ziels dürfen keine Antwort vortäuschen. |

Der [nächste Test zum Auslassen einer Modulfrage](https://github.com/mrdevn4ever-sys/learning-game-m/blob/da7125faa4bd39145a869646643f172de2d16885/produkt/App/ChnobelUITests/LernmaterialUITests.swift#L4178) begann noch, hatte beim Abbruch aber kein Ergebnis. Er zählt getrennt von den Fehlermethoden. Die [Aufteilung auf neun Gruppen](ipadfolgen-da7125f.json) nennt die 34 betroffenen Methoden jeweils genau einmal im Feld «nachprüfen». Die vorherigen Zählungen von elf, 26 und 32 Fällen beziehen sich auf die damaligen Messreihen. Alle 34 Prüfungen müssen auf dem jetzigen Stand ausgeführt werden.

## Leere Zeichenfläche und getippte Ziffern auf 18b88f9

[App](https://github.com/mrdevn4ever-sys/learning-game-m/commit/18b88f94e4d5f789056d0a3f49954dc9eca5ae94) · [Paketprüfungen](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52349382327/job/161912776497) · [getrennte Swift-Probe](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52350304042/job/161915967833) · [iPad-Diagnose](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52350555565)

Der [Empfänger der Zeichenfläche](../../produkt/App/Chnobel/Views/SchreibblattView.swift) merkt sich, ob das vorangehende Bild leer war. Kommen zwei leere Zustände nacheinander, bleibt eine getippte Auswahl mit oder ohne Bestätigung erhalten. Der Übergang von einer Zeichnung zum leeren Feld bleibt eine Änderung. Die neue Zustandsangabe ist ein Wahrheitswert. Sie enthält weder ein Bild noch die getippte Ziffer.

Die [getrennte Probe](../../steuerung/werkzeuge/lernreise/jahreszeiten/Schreibprobe.swift) verwendet zwei Anfangszustände, alle 1’024 Folgen von zehn Meldungen und je zehn Ziffern. Für jede Meldung liegt zuvor eine bestätigte Zahl vor. Die Eingabe blieb bei 51’200 Meldungen erhalten und wurde bei 153’600 Meldungen wieder offen. Aufeinanderfolgende gefüllte Zustände stehen hier für verschiedene Zeichnungen. Die [Rappenprobe](../../steuerung/werkzeuge/lernreise/jahreszeiten/Rappenprobe.swift) prüfte zusätzlich 10’000 mögliche Korrekturen. [Drei Pakettests](../../produkt/Packages/Tests/InputKitTests/StellenblattTests.swift) schliessen neun Eingabearten, mehrere leere Meldungen, das Wegwischen und die Korrektur mit ein.

Die Prüfungen setzen keine echte Stiftbewegung voraus. Wie sich die Schreibfläche bei Rotation, Scrollen, Wechsel des Felds und mit VoiceOver verhält, ist auf dem iPad zu beurteilen.
