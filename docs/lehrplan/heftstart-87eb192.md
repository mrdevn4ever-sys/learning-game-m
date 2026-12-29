# Schreiben, Auswählen und Sichern im Lernheft

[Produkt 87eb192](https://github.com/mrdevn4ever-sys/learning-game-m/commit/87eb19221e6e1267a23c4bd5be1bea1d267a2b8a) · [Paketlauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52534626788/job/162536582820) · [Stellenprobe](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52534863379/job/162537410461) · [Apple-Diagnose](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52535866286)

## Uhr und Portemonnaie

Bei drei Zeitangaben öffnet «Uhrzeit schreiben» das Blatt mit Doppelpunkt. Für Beträge mit Rappen gibt es «Franken und Rappen schreiben». «Rechnung ausprobieren» öffnet weiterhin die freie Zeichenfolge. Nur das Kind entscheidet, welche vorgeschlagene Antwort es auf der Karte markieren will.

| Eingabe | Sichtbare Möglichkeit | Was das Blatt tut |
|---|---|---|
| 9:20 | 09:20 Uhr | Nach dem Bestätigen aller Felder erscheint die Taste für diese Uhrzeit. |
| 9:2 oder 9:60 | Keine gültige Uhrzeit | Es fehlt eine Stelle oder die Minuten liegen ausserhalb des Bereichs. |
| 16 | Fr. 16.00 | Nur auf einer Rappenkarte darf die ganze Zahl für den glatten Frankenbetrag stehen. |
| 7.8 | Fr. 7.80 | Das Kind ergänzt die zweite Stelle selbst. |
| 785 | Fr. 7.85 | Der Punkt wird nie automatisch eingesetzt. |
| 7.85 | Fr. 7.85 | Die Übernahme markiert eine Wahl. Die Prüfung bleibt ein eigener Schritt. |

Die [Stellenprobe](https://github.com/mrdevn4ever-sys/learning-game-m/blob/dea28cc8b1935c7a6744c63b606c6f1b2d8c2a4b/steuerung/werkzeuge/lernreise/ipadfolgen/Stellenprobe.swift) setzt auf dem echten [Eingabeblatt](https://github.com/mrdevn4ever-sys/learning-game-m/blob/87eb19221e6e1267a23c4bd5be1bea1d267a2b8a/produkt/Packages/Sources/InputKit/Stellenblatt.swift) nacheinander die Ziffern, bestätigt sie einzeln und setzt die Trennzeichen. Der [Abgleich](https://github.com/mrdevn4ever-sys/learning-game-m/blob/87eb19221e6e1267a23c4bd5be1bea1d267a2b8a/produkt/Packages/Sources/TaskEngine/Rechenwahl.swift) sieht die drei Möglichkeiten. Der Lösungsschlüssel bleibt ausserhalb.

Der Durchlauf umfasst alle 1’440 Minuten eines Tages und 10’000 Beträge von Fr. 0.00 bis Fr. 99.99. Er prüft 34’320 passende Positionen, 300 zusätzliche Darstellungen ohne Rappen und 11’440 gültige Werte, die auf der jeweiligen Karte fehlen. 376 unvollständige oder ungültige Eingaben ergeben keinen Wert. Die [Paketfälle](https://github.com/mrdevn4ever-sys/learning-game-m/blob/87eb19221e6e1267a23c4bd5be1bea1d267a2b8a/produkt/Packages/Tests/TaskEngineTests/RechenwahlTests.swift) kontrollieren auch die generierten Karten und die Abgabe in laufenden Runden beider Kantone. Die heutigen Klassenrunden lassen Uhrkarten erst ab Klasse 5 zu. Ältere Karten bleiben lesbar.

## Stift und Tasten

Die [zweite Sicht](https://github.com/mrdevn4ever-sys/learning-game-m/blob/87eb19221e6e1267a23c4bd5be1bea1d267a2b8a/produkt/Packages/Sources/RecognitionKit/Schreibunterbruch.swift) berücksichtigt eine 1 mit getrenntem Aufstrich und Stamm sowie eine 7 mit getrenntem Dach und Abstrich. Für die neue Lesart müssen das Raster, der gemeinsame Eckpunkt und die Richtung der Linien zusammenpassen. Ein Standfuss oder ein Querstrich muss zur jeweiligen Ziffer passen. Die ursprüngliche Zeichnung bleibt erhalten. Das Kind bestätigt oder ändert die Lesart.

Die [22 Tests](https://github.com/mrdevn4ever-sys/learning-game-m/blob/87eb19221e6e1267a23c4bd5be1bea1d267a2b8a/produkt/Packages/Tests/RecognitionKitTests/UnterbruchTests.swift) enthalten sechs neue Fälle. Sie decken das Schreiben in anderer Reihenfolge, beide Zeichenvorräte, unpassende Formen und Korrekturen ab. Die [offenen Bewegungsproben](schreibbewegung-87eb192.json) messen einen abgegrenzten Bestand. Aussagekraft für andere Kinder, Geräte und natürlich geschriebene Zeichen muss getrennt geprüft werden.

## Wann ein Versuch zählt

Beim [Übermitteln einer Nachricht](https://github.com/mrdevn4ever-sys/learning-game-m/blob/87eb19221e6e1267a23c4bd5be1bea1d267a2b8a/produkt/App/Chnobel/Views/SprachmittlungView.swift) bleibt ein Vergleich in der Station bis zur Bestätigung gesperrt. Das [Journal](https://github.com/mrdevn4ever-sys/learning-game-m/blob/87eb19221e6e1267a23c4bd5be1bea1d267a2b8a/produkt/Packages/Sources/TaskEngine/Sprachjournal.swift) verlangt die zur Runde gehörende Position, Serie, Klasse, Nummer, den Kanton und den ersten Versuch. In der Wiederholung genügt ein früherer gleichlautender Eintrag nicht. Wer nur ein Beispiel ansieht, kann ohne Eintrag weitergehen. Auch eine allein eingereichte zweite Nachricht trägt ihre eigene Nummer. Die [Tests](https://github.com/mrdevn4ever-sys/learning-game-m/blob/87eb19221e6e1267a23c4bd5be1bea1d267a2b8a/produkt/Packages/Tests/TaskEngineTests/SprachjournalTests.swift) prüfen die vier Kombinationen aus Beispiel und Abgabe sowie fehlende und verschobene Einträge.

Im [Rechenheft](https://github.com/mrdevn4ever-sys/learning-game-m/blob/87eb19221e6e1267a23c4bd5be1bea1d267a2b8a/produkt/App/Chnobel/Views/Phase0NotebookView.swift) heissen die Ziele «In Feld A ablegen», «In Feld B ablegen» und «In die Ablage legen». Beim Wechsel des Ausgangsfelds beginnt eine neue Auswahl. Das Tippen oder Leeren einer Zahl lässt die aktuelle Auswahl und einen angezeigten Tipp bestehen. Die [Sitzung](https://github.com/mrdevn4ever-sys/learning-game-m/blob/87eb19221e6e1267a23c4bd5be1bea1d267a2b8a/produkt/App/Chnobel/Phase0Session.swift) erzeugt dadurch keinen weiteren Hilfeschritt.

## Unterbrechung vor dem ersten Speichern

Für das erste, noch leere Blatt hinterlegt die [lokale Ablage](https://github.com/mrdevn4ever-sys/learning-game-m/blob/87eb19221e6e1267a23c4bd5be1bea1d267a2b8a/produkt/App/Chnobel/Persistence/Phase0ArchiveStore.swift) eine Prüfsumme des vorgesehenen ersten Blatts im geschützten Speicher, bevor sie die erste Datenbankzeile schreibt. Danach folgt die Bestätigung. Bei allen weiteren Einträgen bleibt der letzte bestätigte Stand massgebend, bis die neue Fassung bestätigt ist.

| Abbruch oder Abweichung | Erwartetes Verhalten |
|---|---|
| Eintrag vor dem ersten Schreiben scheitert | Die Ablage bleibt leer. Der nächste Versuch darf beginnen. |
| Vormerkung vorhanden, noch keine Zeile | Der nächste leere Start darf eine neue Vormerkung anlegen. |
| Vormerkung und genau eine Zeile | Nur nach vollständiger Prüfung der vorgemerkten leeren Eröffnung erneut bestätigen. |
| Falsche Bindung, fehlender Anker bei vorhandenen Daten oder mehrere Zeilen zur Vormerkung | Sperren. Keine Übernahme aus dem unbestätigten Archiv. |
| Der geschützte Zeiger wechselt im laufenden Versuch | Keine weitere Zeile im alten Kontext schreiben. |

Bereits früher verwaiste Archive ohne Vormerkung bleiben gesperrt. Die vier zusätzlichen [Speichertests](https://github.com/mrdevn4ever-sys/learning-game-m/blob/87eb19221e6e1267a23c4bd5be1bea1d267a2b8a/produkt/App/ChnobelTests/Phase0StoreTests.swift) liegen in der zehnten Gruppe. Der [Zusatzlauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52534863379/job/162537410461) nutzt dieselben vier Testmethoden mit einem Datenbankersatz im Arbeitsspeicher und dem vorhandenen Schlüsselbund-Testdoppel. Er führt die Eingabelogik, die Bindungsprüfung und die Bestätigung aus. Der [Aufbau](https://github.com/mrdevn4ever-sys/learning-game-m/blob/dea28cc8b1935c7a6744c63b606c6f1b2d8c2a4b/steuerung/werkzeuge/lernreise/ipadfolgen/eroeffnung.py) lässt die Profil- und Dateiprüfung sowie die Systemdienste aus. Die [Prüfung des Testbestands](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52534644664/job/162536645178) bestätigt den Erhalt der früheren Definitionen. Sie belegt keine ausgeführte SwiftData-Transaktion auf einem Gerät.

## Wenn die Lernzeit endet

Beim Zeitstopp schliesst sich die Lernreise. [Hausaufgaben](https://github.com/mrdevn4ever-sys/learning-game-m/blob/87eb19221e6e1267a23c4bd5be1bea1d267a2b8a/produkt/App/Chnobel/Views/HausaufgabenView.swift) und [Schreibheft](https://github.com/mrdevn4ever-sys/learning-game-m/blob/87eb19221e6e1267a23c4bd5be1bea1d267a2b8a/produkt/App/Chnobel/Views/SchreibheftView.swift) merken sich vorher je einen zulässigen, geänderten Entwurf im Arbeitsspeicher. In der Pause sind beide Texte gesperrt. Die [Startseite](https://github.com/mrdevn4ever-sys/learning-game-m/blob/87eb19221e6e1267a23c4bd5be1bea1d267a2b8a/produkt/App/Chnobel/Views/ReiseheftView.swift) weist auf die begrenzte Lebensdauer hin. Die Freigabe folgt auf die bestätigte neue Zeitbuchung oder die Aufhebung des Limits. Ohne Limit lässt sich ein wartender Entwurf noch abholen. Weitere Fassungen werden dabei nicht vorgemerkt.

Die [Lernreise](https://github.com/mrdevn4ever-sys/learning-game-m/blob/87eb19221e6e1267a23c4bd5be1bea1d267a2b8a/produkt/App/Chnobel/Views/LernreiseView.swift) kennzeichnet das betroffene Blatt. Das Kind kann den Entwurf öffnen, die Entscheidung verschieben oder ihn verwerfen. Das Blatt auf dem Gerät bleibt unverändert. Das Öffnen übernimmt Klasse, Kanton und beide Fassungen. Wurde ein anderer Text mitgebracht, ist eine Rückfrage nötig. Eine nicht lesbare Skizze lässt das Angebot stehen. Bei Schliessung des Profils, Löschung, Sperrung nach einem Lesefehler oder Beenden der App geht der flüchtige Entwurf verloren.

Die [neun Paketprüfungen](https://github.com/mrdevn4ever-sys/learning-game-m/blob/87eb19221e6e1267a23c4bd5be1bea1d267a2b8a/produkt/Packages/Tests/TaskEngineTests/HausblattTests.swift) prüfen die [Zuordnung](https://github.com/mrdevn4ever-sys/learning-game-m/blob/87eb19221e6e1267a23c4bd5be1bea1d267a2b8a/produkt/Packages/Sources/TaskEngine/Hausblatt.swift) und deren Grenzen. Sie umfassen den Tageswechsel nach 60 Abschnitten, die Aufhebung des Limits, zwei getrennte Blätter, eine wiederholte Sperre, falsche Kennungen, abgemeldete Seiten und den Ausschluss ungeeigneter Angaben. Die Inhaltsprüfung kann nicht alle persönlichen Angaben erkennen.

Die [Bedienprobe](https://github.com/mrdevn4ever-sys/learning-game-m/blob/87eb19221e6e1267a23c4bd5be1bea1d267a2b8a/produkt/App/ChnobelUITests/LernmaterialUITests.swift) bereitet in einem neuen isolierten Debug-Ordner zwei unterbrochene Blätter vor. Sie unterscheidet Öffnen von Sichern und kontrolliert beide nach einem Neustart. Diese Vorbereitung überspringt die reale Wartezeit. Sie prüft nicht den genauen Moment, in dem die Uhr die Ansicht schliesst. Das bleibt Teil der Gerätekontrolle.

## Offene Gerätekontrolle

Die [Gerätefälle](geraetecheck.md) umfassen den App-Wechsel, die sichtbare Lektionsklasse beim Übertragen ins Schreibheft und die Bedienung ohne Stift. Bei «Selbst antworten» bleibt eine ungesendete Eingabe im offenen Blatt im Arbeitsspeicher. Der Sichtschutz soll inaktive Inhalte abdecken. Bei einem fehlgeschlagenen Journaleintrag bleibt die Ansicht mit den Eingaben gesperrt. Schliessen mit Verwerfen und Beenden des Prozesses bleiben Grenzen dieser flüchtigen Daten. Die Wiederaufnahme bei Ablauf des Tageslimits gilt ausschliesslich für Hausaufgabenblatt und Schreibheft. Eine Kurzantwort in anderen Ansichten kann dabei verloren gehen.
