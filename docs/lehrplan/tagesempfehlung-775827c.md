# Tagesziele, Sprachaufträge und das freie Schreibblatt

[App 775827c](https://github.com/mrdevn4ever-sys/learning-game-m/commit/775827cc498714f7cfccf4585a687d1f4a9487e7) · [Testplanung ddf976c](https://github.com/mrdevn4ever-sys/learning-game-m/commit/ddf976c0ba0f055d59d5e28de917fb1efb54280d) · [Prüfvorlagen d3b0e38](https://github.com/mrdevn4ever-sys/learning-game-m/commit/d3b0e382f6bf795972f5f8e9ff951129c59ef038) · [Messwerte und Testkennungen](tagesempfehlung-775827c.json)

## Was ein Kind jetzt tun kann

**Von «07» zurück zu «0».** Im [Schreibblatt](../../produkt/App/Chnobel/Views/SchreibblattView.swift) steht unter dem zweiten Feld «Zweite Ziffer entfernen». Ist das Feld leer, verschwindet es sofort. Bei einer Zeichnung oder Wahl fragt die App vor dem Entfernen nach. Die erste Zeichnung, eine führende Null und eine offene Korrektur bleiben erhalten. Ein neues zweites Feld hat eine eigene Kennung. Eine Meldung des entfernten Zeichenfelds wird verworfen. Der [neue iPad-Test](../../produkt/App/ChnobelUITests/ReiseheftUITests.swift) sieht Abbruch, Bestätigung und erneutes Öffnen vor. Die [Modelltests](../../produkt/Packages/Tests/InputKitTests/SymbolSheetTests.swift) vergleichen zwei Eingabemodelle bei 100 Ziffernpaaren auf je zwei Eingabewegen und drei offenen Korrekturen.

**Den Anlass für einen kleinen Schritt sehen.** Früher konnte eine ohne Einschätzung geschlossene Knacknuss zur nächsten Empfehlung werden. Auch «Ich konnte meinen Weg erklären» konnte einen abweichenden Eintrag aus dem Vorschlag verdrängen. Im [Tagesplan](../../produkt/Packages/Sources/TaskEngine/Tagesidee.swift) ändert reines Ablegen eine begründete Empfehlung nicht mehr. Empfahl die Kurzaufgabe, Station, Modulfrage oder Übung einen kleinen Schritt, bleiben der beobachtete Anlass und die letzte eigene Angabe zusammen sichtbar. Wer nach einer passenden Antwort lieber üben möchte, erhält einen einfachen Einstieg. Die Auswahl beider Stufen, die bisherigen Fristen und das gespeicherte Ereignisformat bleiben erhalten.

Die [vier neuen Tests](../../produkt/Packages/Tests/TaskEngineTests/TagesimpulsTests.swift) unterscheiden diese Fälle auch für gleiche Zeitstempel. Sie prüfen ausserdem die Wiederherstellung aus gespeicherten Schritten und den Wechsel zwischen Luzern und Bern.

**Genau lesen.** In 14 Sprachstationen wurden 24 Felder präzisiert. Beispielsweise nennt Pipos Porträt Gurken als Gemüse, das er mag. Über sein Lieblingsgemüse gibt der Text keine Auskunft. Im Wort «cercle» klingt das erste c wie ein s und das zweite wie ein k. Beim Abschreiben von «Du thé» und «Le train» bleibt der Satzanfang gross. In der Pronomenübung werden Buch und Stifte im Wechselbeispiel eindeutig zugeordnet.

| Profil | Klassen der Änderungen | Stationen |
| --- | --- | ---: |
| Luzern · Englisch | 5 und 6 | 3 |
| Luzern · Französisch | 5 und 6 | 6 |
| Bern · Französisch | 3, 4 und 6 | 3 |
| Bern · Englisch | 5 | 2 |

Die Identitäten, Klassen, Impulstexte, Kontrollfragen, Antwortwerte und akzeptierten Varianten sind gleich geblieben. Der [Generator](../../produkt/werkzeuge/lernreise/sprachstationen.py) bestätigt die Übereinstimmung von 201 Einträgen und beiden Swift-Fassungen. Die [zwölf Sprachhefte](sprachfragen.md) stimmen mit 248 Kontrollfragen und 496 Hilfen überein. 1’240 gezielte Veränderungen wurden dabei erkannt. Die vier zusätzlichen Sprachtests erkannten die Fehler in der Vorgängerversion.

## Tatsächlich ausgeführte Prüfungen

| Lokale Python-Tests | Bestanden |
| --- | ---: |
| Sprachstationen, Tageswege und Textinventar | 14 + 8 + 7 |
| Jahresangaben, Lernzugang und UI-Registrierung | 7 + 4 + 5 |
| Verteilung und Auswertung mit vorgezähltem Inventar, einschliesslich nachgebildeter Xcode-Ausgaben | 138 |
| Prüfung der Einzelvorlage und der gebündelten Abläufe | 102 |
| **Summe** | **285** |

Zwei lokale Lesungen der 214 Swift-Testdateien kamen auf dieselben 2’753 Definitionen. Alle 2’746 bisherigen Methoden blieben mit identischer Kennung und Prüfsumme erhalten. Hinzu kamen sechs Pakettests und ein UI-Test. Die Typprüfung, der Abgleich mit der Swift-Grammatik und die Ausführung der Swift-Tests für diesen Stand sind offen. Die 57 nativen Tests und 266 UI-Fälle sind jeweils genau einmal zugeordnet. Alle 322 bisherigen Fälle blieben in derselben Gruppe. Der Fall zum Ziffernfeld steht in der zwölften Gruppe.

Die lokalen Git-Auszüge umfassten 317, 372 und 69 Dateien. Zunächst fehlten im Auszug Daten für die Jahres- und Kurzantworttests. Zwei ältere Anleitungsfassungen wichen vom gebundenen Stand ab. Die fehlenden und abweichenden Dateien wurden aus den zugehörigen Git-Ständen gelesen. Eine beim Teilabruf gemeldete fehlende Workflowdatei wurde separat mit Git abgeglichen. Die ausgewählten Dateien stimmen einzeln mit ihren Git-Objekten überein. Die vier Zählproben zur letzten Gruppe wurden um den neuen Fall ergänzt.

## Wiederholte Fehlstarts vermeiden

Der [Testbestandsvergleich](../../steuerung/werkzeuge/lernreise/sammelprobe/README.md) prüft jetzt auch die direkten UI-Aufrufe. Eine veraltete Zahl in einem der zwei Aufträge war im vorherigen Vergleich unentdeckt geblieben. Ein einzelner Linux-Auftrag wird separat geprüft. Sein hinterlegter Inventarwert muss zur Messung passen. Eine geänderte Methode bei gleicher Anzahl wird so vor dem Start sichtbar. Die [iPad-Planung](../../steuerung/werkzeuge/lernreise/sammelprobe/iPad.md) verweigerte bei offenem Auftrag die Ausgabe. Die neuen Vorlagen liegen ausserhalb der aktiven Workflows.

Der [iPad-Auftrag 52764742965](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52764742965/job/163314184757) prüfte am 30. Dezember 2026 um 15:06:37 UTC die neun Einstiege für 3a9e342. Dieser ältere Auftrag liefert keinen Gerätenachweis für 775827c. Für den aktuellen Stand fehlen die [Geräteprüfung](geraetecheck.md), die [unabhängige Abnahme](abnahme.md) und der verarbeitete signierte interne TestFlight-Build.
