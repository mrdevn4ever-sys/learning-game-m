# Die Zeichnung auf dem Hausblatt überarbeiten

[Produkt 35f0e12](https://github.com/mrdevn4ever-sys/learning-game-m/commit/35f0e128b97c99cc948d54427aaf74481c6981d9) · [Prüfwerkzeuge 0812e69](https://github.com/mrdevn4ever-sys/learning-game-m/commit/0812e697de9f81188bc87b89e491c5ef2bfd6cb9) · [Ergebnisse](hauszeichnung-35f0e12.json) · [Geräteplan](ipadfolgen-35f0e12.json)

## Was sich für das Kind ändert

Ein Kreis ist fast fertig, nur der letzte Strich sitzt falsch. «Strich zurück» nimmt ihn weg. «Wiederherstellen» holt ihn an dieselbe Stelle. Das Kind kann das Feld zuklappen, seinen Text ändern und den Strich trotzdem zurückholen. Zeichnet es eine andere Linie, beginnt es an dieser Stelle neu. Ein Hinweis erklärt, welche Striche dann wegfallen.

Bei einer zu grossen Skizze lässt sich die Empfehlung zum Entfernen von Strichen nun direkt befolgen. Der Auftrag und beide Texte bleiben auf dem Blatt. «Skizze entfernen» verlangt weiterhin eine Bestätigung. Beim Öffnen einer gespeicherten Skizze werden die sichtbaren Striche einzeln bearbeitbar. Beim Zurückkehren zum ursprünglichen Bild versucht die App, die bisherigen Bilddaten beizubehalten.

## Was geprüft wurde

Die [2’156 Swift-Pakettests in 198 Gruppen](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52647217051/job/162923374862) enthalten sechs neue Modellprüfungen und zwei neue Ablageprüfungen. Eine unabhängige Liste mit Positionszeiger dient im Modell als Vergleich für 7’776 fünfteilige Folgen. Geprüft werden Rücknahme, Wiederherstellung, Zeichnen, Flächenwechsel mit verspätetem Ereignis, erneutes Laden und gesperrte Eingabe. Die Ablage erhält synthetische Bytes. Die Prüfung deckt auch die Ablehnung eines Bilds mit 1’048’577 Bytes und das erneute Speichern einer kleineren Fassung ab.

Die [Prüfung der Geräteabläufe](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52647517945/job/162924399307) bestand mit 94 Tests. Der getrennte Auswerter durchlief 54 simulierte Verläufe für 21 gezielte Bedienfälle. Die [Bereichsprüfung](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52647517945/job/162924399776) ordnete 2’486 Pfade zu und bestand 63 Gegenproben. Der [Fachabgleich](auftragsabgleich-35f0e12.json) umfasst 64 Jahresaufträge aus elf Bereichen. Die Zählung gibt keine Auskunft über den Lernerfolg.

## Rückverfolgung der Apple-Fehler

Für [ca10299](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52249203870/job/161576260036) weist die Xcode-Zusammenfassung 210 Prüfungen aus, davon 200 bestanden, zehn fehlgeschlagen und keine übersprungen. Die Tabelle ordnet die Fehlerstelle im damaligen Protokoll dem Beginn der gleichnamigen aktuellen Testmethode zu. Die letzte Spalte zeigt die zusätzliche Auswahl für den Lauf mit 21 Bedienfällen. Alle zehn Methoden sind in der vollständigen Testauswahl enthalten.

| Beobachtung | Alte Fehlerzeile | Aktuelle Methode ab Zeile | Einzelprobe |
|---|---:|---:|---|
| Bildhinweis nach Kantonswechsel | 111 | 906 | ja |
| Skizzenfeld nach Öffnen | 775 | 2172 | ja |
| Deutschaufgabe beim Wiederaufruf | 1686 | 4111 | ja |
| Dunkelblau als aktuelle Farbe | 975 | 2531 | nein |
| Feld im Bauplan | 2104 | 5833 | nein |
| Themenfilter zur Schweiz | 1858 | 4488 | nein |
| Leere Wiederholungsliste | 1719 | 4162 | ja |
| Bildhinweis nach Sprachwahl | 162 | 970 | nein |
| Quelle zum Mondbeispiel | 649 | 1762 | ja |
| Antwort bei der ersten Fahrt | 67 | 50 | ja |

Die Fahrt steht in LernreiseUITests.swift, die übrigen Fälle in LernmaterialUITests.swift. Die Namen beider Dateien und die Methodennamen sind über das [Ergebnisprotokoll](hauszeichnung-35f0e12.json) nachvollziehbar. Für die Skizze zeigt auch [a47a998](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52312598265/job/162754321203) ein erfolgloses Warten auf die Beschriftung. Aus der [ursprünglichen Fehlermeldung](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52267923239/job/161637406466) folgt keine gemeinsame Ursache für alle Beobachtungen.

## Was am iPad zu prüfen bleibt

Der feste Rahmen trägt die Kennung haus-skizze und die Beschriftung. Nur die innere Zeichenfläche wird nach einer Rücknahme ersetzt. Die beiden neuen Tests verlangen, dass die Fläche ohne eigenes Suchwischen nach dem Öffnen erreichbar ist. Sie zeichnen mit Gesten und vergleichen Strichzahl, Text, Zugänglichkeitswert und verfügbare Tasten. Einer lädt das gespeicherte Blatt nach einem Neustart.

Beide Workflowvorlagen wurden als YAML gelesen und alle 60 Shell-Schritte syntaktisch geprüft. Bei der Planung liefen oder warteten noch 17 ältere Apple-Diagnosen. Für diesen Stand liegt kein Apple-Lauf vor. PencilKit, Fokus, grosse Schrift, der tatsächliche Speicherweg und die [Gerätechecks](geraetecheck.md) sind offen. Es gibt keine Freigabe für eine Zusammenführung, eine Verteilung oder einen Upload. Die [13 Kriterien](abnahme.md) gelten weiterhin.
