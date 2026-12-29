# Wie Chnobel eine geschriebene Zahl liest

[Produkt 734ac4a](https://github.com/mrdevn4ever-sys/learning-game-m/commit/734ac4a6666489fc7a4953d21ce111cd7f3b4c82) · [Offene Messung](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52426125650/job/162173971313) · [Alle Gruppen](schreibbewegung-734ac4a.json) · [Paketprüfung](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52426125650/job/162173971329) · [Apple-Diagnose](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52427448749)

## Vom Stift zur Rückfrage

Ein Feld enthält ein Zeichen. [Schreibblatt und Rechenblatt](../../produkt/App/Chnobel/Views/SchreibblattView.swift) sowie [Stellen für eigene Werte](../../produkt/App/Chnobel/Views/Wertblatt.swift) übergeben die transformierten Punkte, die Zeit seit Beginn jedes Striches und das erlaubte Alphabet. Die Lösung und die Aufgabe fehlen im Eingabemodul und in der Erkennung. Die Zeichnung bleibt unverändert. «Das meine ich» bestätigt eine Wahl. Auch nach einer unklaren Eingabe kann das Kind sofort eine Taste drücken.

Die Schreibfläche kann auf dem freien Blatt und dem Rechenblatt links oder rechts stehen. Im engen Fenster lässt sie sich über oder unter die Tasten verschieben. Es gibt Sprünge zu den Tasten, zur Zeichnung, zur offenen Rückfrage und zu den Feldern. Die Vorlesefunktion spricht den Anleitungstext. Bei deaktivierter Vorschau bleibt die manuelle Eingabe verfügbar. Die [Oberflächenprüfung](../../produkt/App/ChnobelUITests/ReiseheftUITests.swift) enthält auch den Wechsel der Seite mit gezeichneter Eins und den erneuten Aufruf nach einer Bestätigung. Die Testgesten zum Scrollen auf dem Blatt verlaufen am Rand. Die Leerprüfung sucht zusätzlich nach dunklen Pixeln im rahmenfreien Innenbereich. Bei inaktiver App sind beide freien Blätter verborgen und nehmen keine nachträglichen Zeichenmeldungen an. Der Entwurf bleibt während einer Unterbrechung im selben offenen Blatt im Arbeitsspeicher. Das Ergebnis auf dem iPad steht aus.

## Welche Informationen verwendet werden

1. Der [geometrische Leser](../../produkt/Packages/Sources/RecognitionKit/SymbolReader.swift) entscheidet zuerst. Eine zweite Sicht kann eine widersprüchliche Lesart zurückhalten. Eine bereits vorgeschlagene Zahl wird dabei nie durch eine andere ersetzt.
2. Im [Raster](../../produkt/Packages/Sources/RecognitionKit/Schriftraster.swift) beschreiben 64 Werte die Tinte und 64 den Zeitpunkt relativ zum jeweiligen Strich und zur Reihenfolge. Das Raster zeichnet bei abgesetztem Stift keine Verbindung. Es wird mit festen, selbst entworfenen Vorlagen des Ziffernlesers und neun Vorlagen für die fünf Rechenzeichen verglichen. Die Ähnlichkeiten sind keine Wahrscheinlichkeiten.
3. [Die lineare Schicht](../../produkt/Packages/Sources/RecognitionKit/Schriftleser.swift) wird bei aktivierter Vorschau für Core ML im Speicher aufgebaut. Die Referenz in Swift läuft bei fehlender Unterstützung, vor dem Laden, bei Fehlern oder an einer unsicheren Rundungsgrenze. Die Ladeprüfung vergleicht alle Vorlagen mit der Referenz. Die Gewichte enthalten keine Eingaben. Es gibt kein Nachlernen mit Kinderprofilen. [Format der Schicht bei Apple](https://github.com/apple/coremltools/blob/main/mlmodel/format/NeuralNetwork.proto).
4. Nur bei offenem Feld gibt es [weitere Ansichten](../../produkt/Packages/Sources/RecognitionKit/Schreibunterbruch.swift). [Richtung und lokales Tempo](../../produkt/Packages/Sources/RecognitionKit/Schreibformen.swift) begrenzen die Prüfung einer einzelnen Naht. Weitere Druckformen berücksichtigen unter anderem die offene Vier, ein abgesetztes Dach bei der Fünf und die Sieben mit Anstrich. Bei geneigten Schreibzeilen prüft der Leser den Schluss der Null und die Lage des Schnittpunkts beim Plus. Die Schreibschrift-Zwei braucht eine Kreuzung im linken unteren Bogen. Die zweiteilige Neun braucht einen eigenen geschlossenen Bogen und einen passenden Strich rechts. Mehrdeutigkeit führt zur Rückfrage.
5. Nur wenn die direkte Ansicht weder eine geometrische Lesart noch ein eindeutiges Raster liefert, wird für asymmetrische Ziffern eine horizontal gespiegelte Kopie der Punkte geprüft. Die Reihenfolge der Punkte und ihre Zeiten bleiben erhalten. Eine Ziffer wird nur vorgeschlagen, wenn die geometrische und die zeitliche Prüfung in dieser Ansicht übereinstimmen. Die App bewertet die Schreibrichtung bei dieser Zahleneingabe nicht. Die [Rastertests](../../produkt/Packages/Tests/RecognitionKitTests/SchriftleserTests.swift) und [Unterbruchtests](../../produkt/Packages/Tests/RecognitionKitTests/UnterbruchTests.swift) ergänzen die unveränderten früheren Paketfälle.

## Offene Messung vor Bestätigung

Die [Bewegungsprobe](../../steuerung/werkzeuge/lernreise/schrift/motor.py) verwendet 30 eigene, separat gezeichnete Grundpfade mit lognormalem Zeitverlauf, zwei simulierten Geräten und 16 Varianten je Kombination. Die [Eingabeprüfung](../../steuerung/werkzeuge/lernreise/schrift/auswertung.py) erzeugt alle 960 Felder zweimal. Die [Auswertung](../../steuerung/werkzeuge/lernreise/schrift/probe.swift) vergleicht den geometrischen Leser und den App-Pfad bei identischen Eingaben. Die Spalte «Anteil» zählt richtige Vorschauen an allen Eingaben der Zeile. Offene Felder zählen mit. Die Gruppen überlappen.

| Gruppe | Eingaben | Geometrisch richtig | Jetzt richtig | Falsch | Offen | Anteil |
|---|---:|---:|---:|---:|---:|---:|
| Einzelzeichen | 960 | 734 | 939 | 0 | 21 | 97,8 % |
| Varianten 0–11 | 720 | 620 | 717 | 0 | 3 | 99,6 % |
| Varianten 12–13 | 120 | 106 | 120 | 0 | 0 | 100,0 % |
| Varianten 14–15 | 120 | 8 | 102 | 0 | 18 | 85,0 % |
| Alle Folgen | 256 | 173 | 245 | 0 | 11 | 95,7 % |
| Folge «15» | 64 | 45 | 63 | 0 | 1 | 98,4 % |
| Folge «51» | 64 | 45 | 63 | 0 | 1 | 98,4 % |
| Folge «01» | 64 | 49 | 58 | 0 | 6 | 90,6 % |
| Folge «8+7=15» | 64 | 34 | 61 | 0 | 3 | 95,3 % |

In den Varianten 14 und 15 fehlen Messpunkte in der Wegmitte. Bei 112 der 120 Zeichen kommt ein zusätzliches Abheben hinzu. Die Gruppe erreicht 85,0 % und liegt unter dem Zielwert von 90 %. Deshalb lässt sich der Zielwert auch aus dem offenen Gesamtergebnis nicht für alle Eingabearten ableiten.

Die Folgen verwenden dieselben Felder erneut. Bei jeder Eingabe wird nach dem Lesen je ein passender und ein vorab festgelegter abweichender Lösungswert verglichen. Technisch falsch negativ wären 0 Einzelzeichen und 0 Folgen. Mit den gewählten Gegenlösungen wären 0 Einzelzeichen und 0 Folgen falsch positiv. Offene Antworten bleiben getrennt. Für die Bedienwege wurden 1695 Bestätigungen, 0 Korrekturen falscher Vorschläge und 33 Wechsel zur Taste nach offener Lesart simuliert. Eine erzwungene Änderung und Rücknahme pro Eingabe prüft die Korrekturmöglichkeit zusätzlich.

## Gegenproben

- [Bisherige Formen](../../steuerung/werkzeuge/lernreise/schrift/formtest.swift) mit 2’074 Fällen. Aus 1’488 Sollantworten ergeben sich 1’460 richtige, 0 falsche und 28 offene Vorschauen. 586 von 586 geforderten Ablehnungen blieben offen. 21 neue richtige Vorschauen und 0 verlorene Treffer.
- [Geraden, Ellipsen und Richtungswechsel](../../steuerung/werkzeuge/lernreise/schrift/grenztest.swift) mit 648 weiteren Spuren, jeweils in zwei Alphabeten. Unter 504 erwarteten Zeichen ergaben sich 504 richtige, 0 offene und 0 falsche Vorschauen. Bei 792 erwarteten Ablehnungen blieben 792 offen und 0 führten zu einem unerwarteten Vorschlag. Der Vergleich zählt 0 neu falsch gelesene, 0 neu unerwartete und 0 verlorene richtige Vorschläge.
- [48 weitere Profile](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52426125650/job/162173971313) mit 2’448 Eingaben. [Der Adapter](../../steuerung/werkzeuge/lernreise/schrift/Blaetter.swift) liest die vollständigen Felder mit dem App-Pfad. Vor dem Vergleich liegen die Testdaten fest. Die [vorhandene Auswertung](../../steuerung/werkzeuge/lernreise/bewegung/pruefen.py) kontrolliert zusätzlich 48 Kontextpaare. Dabei ergaben sich 0 unerwünschte oder falsche Vorschläge, 0 verlorene Treffer und 5 offene Folgen unter 288. Unter den 96 gespiegelten Zweien und Fünfen waren 96 richtige und 0 offene Vorschauen. Beide Durchläufe ergaben dieselbe Ausgabe.

Diese öffentlich im Projekt sichtbaren Proben dienten der Entwicklung. Die offenen Ergebnisse der Bewegungsprobe flossen in die Auswahl der zusätzlichen Formprüfungen ein. Die Prüfungen wurden unter Linux mit der Swift-Referenz ausgeführt. Sie liefern keinen unabhängigen Abnahmenachweis, keine Vertrauensgrenze für unbekannte Familien und keine Aussage über Kinder. Ausstehend sind das native Laden und Rechnen auf Apple-Systemen, Gesten, der Test am Gerät mit Pencil und die getrennte verdeckte Messung gemäss Projektauftrag.

## Schreiben, Lesarten und Rückfrage · 734ac4a

[Stand](https://github.com/mrdevn4ever-sys/learning-game-m/commit/734ac4a6666489fc7a4953d21ce111cd7f3b4c82) · [Automatisierte Geräteprüfung](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52427448749) · [Weitere Geräteprüfungen](geraetecheck.md)

Die folgenden Ergebnisse sind noch nicht belegt. Für diese Prüfungen nur künstliche Aufgaben und Testprofile verwenden. Die Bedienung mit einem physischen Stift getrennt von Simulatorgesten protokollieren.

| Prüfung | Vorgehen | Erwartung |
|---|---|---|
| Freies Blatt | Im Hochformat mit links, im Querformat mit rechts schreiben. Mit einem Finger nacheinander eine Eins und eine Fünf zeichnen. Nach der ersten Rückfrage die Seite wechseln. | Beide Striche bleiben im jeweils richtigen Feld. Erst zwei Bestätigungen ergeben «15». Beide Felder einzeln ändern und «51» bestätigen. |
| Übernahme | Im Rechenblatt «01» eingeben. Einmal nach der Bestätigung erneut lesen und die eigene Wahl behalten, einmal neu lesen. | Keine stille Löschung der Null. Die Frage erscheint nur bei einer neuen Vorschau. Kein Ersatz der eigenen Wahl ohne Zustimmung. |
| Tasten | In einem Profil die Vorschau ausschalten, beim zweiten eingeschaltet lassen. Beide Seiten und die Aufgabenansicht öffnen. | Die Tasten bleiben erreichbar. Im gesperrten Profil kann die App keine Zeichnung einlesen. Beim Profilwechsel bleibt keine Zeichnung des vorigen Kindes sichtbar. |
| Kurven und Striche | Eine offene Vier, eine zweiteilige Neun und eine Zwei mit Schleife zeichnen. Dann eine offene Rundung und zwei senkrechte Striche nebeneinander probieren. | Lesarten und offene Fälle getrennt notieren. Nichts wird automatisch bestätigt. Eine fragliche Lesart ist korrigierbar. |
| Schmale Ansicht | In grosser Schrift die Tastatur und Schreibfläche tauschen. Mit VoiceOver zur Antwort und zurück zum Stift springen. | Ziel ist vollständig bedienbar und der Fokus liegt am angesprochenen Bereich. Die Rückfrage nennt keine Musterlösung. Bei fehlender Stimme bleibt die Anleitung als Text vorhanden. |
| Unterbrechung und Löschen | Während der Eingabe die App kurz inaktiv machen. Zur selben Ansicht zurückkehren. Auch das Feld am Rand beschreiben und leeren, drehen und das Feld wechseln. | Kein Inhalt in der inaktiven Ansicht, keine Übernahme im Hintergrund. Nach dem Leeren weder Randstrich noch Reste in der Mitte. «Lesen» bleibt bis zum nächsten Strich gesperrt. |
| Native Ausführung | Den Paketfall «nativeBerechnungOderPortableReferenz» auf Apple prüfen. Getrennt davon offline kalt und warm starten und vor und nach dem Laden mit identischen Testpfaden prüfen. | Native Schicht lädt und liefert die Referenzwerte innerhalb der festen Toleranz. Die Entscheidung bleibt gleich. Ein Lauf nur mit portabler Referenz reicht hier nicht. |
| Physisches iPad | Finger und Pencil getrennt, schneller und langsamer Strich, Handballenauflage, Absetzen, Drehung und Unterbrechung. | Gerät, Betriebssystem, Hilfsmittel, Latenz bis zur Vorschau und Abweichungen je Bedingung getrennt festhalten. Keine echten Kinderzeichnungen in den offenen Bericht übernehmen. |
