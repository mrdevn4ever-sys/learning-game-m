# Hausaufgaben erklären und Hilfen beim Vergleichen erkennen

[Produkt 291381d](https://github.com/mrdevn4ever-sys/learning-game-m/commit/291381d32ec0b656323e50484a0f35b21f28cbb9) · [Werkzeuge](https://github.com/mrdevn4ever-sys/learning-game-m/commit/02aeddac2579de6478db3aa14e3d94d8868fa453) · [Messwerte](jahresrueckmeldung-291381d.json) · [13 Kriterien](abnahme.md)

Die [fünf Prüfungen des Lernkerns](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52727045235) und die [drei Prüfungen von Material und Werkzeugen](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52727390401) bestanden im ersten Versuch. Darin enthalten sind [2’376 Pakettests in 198 Testsammlungen](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52727045235/job/163186841420) und [132 Werkzeugtests](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52727390401/job/163187995736).

## Vom eigenen Entwurf zur Erklärung

Auf dem Hausaufgabenblatt lässt sich jetzt ein eigener Text, eine Skizze oder beides zusammen erklären. Bei «vergleichen» lautet die Rückfrage in Klasse 1 und 2 «Was ist gleich? Was ist anders?» und ab Klasse 3 «Welche Eigenschaft prüfst du bei beiden Dingen?». Das Kind entscheidet, ob es ein Beispiel anschauen, den Weg anders zeigen oder wieder selbst erklären möchte.

Als Beispiel dienen zwei blaue Stifte, die unterschiedlich lang sind. Die Farbe ist gleich, die Länge verschieden. Bei einem Text kann das Kind seinen Weg mit Gegenständen nachlegen. Bei einer Skizze beschreibt es ihn in einem Satz. Hat es beides, kann es das Bild abdecken und jemanden nach seinen Worten zeichnen lassen. Beim erneuten eigenen Versuch werden das Beispiel und die zusätzliche Anregung wieder ausgeblendet.

Die [Erklärhilfe](https://github.com/mrdevn4ever-sys/learning-game-m/blob/291381d32ec0b656323e50484a0f35b21f28cbb9/produkt/Packages/Sources/TaskEngine/Hausblatt.swift) kennt 14 Auftragswörter und eine offene Einstiegsfrage ohne Auftragswort. Ihre drei Angaben sind die Darstellungsform, das freiwillig gewählte Auftragswort und die Klassenstufengruppe. Die Vorlesefunktion der [Ansicht](https://github.com/mrdevn4ever-sys/learning-game-m/blob/291381d32ec0b656323e50484a0f35b21f28cbb9/produkt/App/Chnobel/Views/HausaufgabenView.swift) liest nur feste Anleitungen vor. Das eigene Blatt wird nicht ausgewertet. Auf dem Gerät bleibt zu prüfen, wie die Ausgabe bei fehlender Stimme und beim Schliessen reagiert.

## Rücknahme und Speichern

Wer einen Strich zurücknimmt, kann ihn wiederherstellen. Bisher konnte «Schliessen» oder ein Blattwechsel diese Möglichkeit ohne Vorwarnung löschen, wenn das sichtbare Blatt wieder dem Anfang entsprach. Jetzt fragt die App auch in diesem Fall nach. Die Rücknahme allein aktiviert keine Speicherung. Das Gerät speichert weiterhin nur den sichtbaren Stand des Blatts.

Die [Prüfung zum Hausblatt](https://github.com/mrdevn4ever-sys/learning-game-m/blob/291381d32ec0b656323e50484a0f35b21f28cbb9/produkt/Packages/Tests/TaskEngineTests/HausblattTests.swift) nutzt für die Skizze Testdaten. Sie führt keine Stiftbewegung aus.

| Was wurde variiert? | Umfang | Ergebnis |
| --- | ---: | --- |
| Erster Text, zweiter Text, Skizze und Text mit Skizze | 720 Fälle | Passende Darstellungsform, 15 Beispiele, 30 Rückfragen, drei Wechsel der Darstellung |
| Private Angabe, Hilferuf und zu langer Text | 540 Fälle | Kein Angebot der Erklärhilfe |
| Leeres Blatt, eigener Text und gespeicherte Skizze, jeweils mit und ohne Änderung und Rücknahme | 144 Fälle | 36 unveränderte Blätter mit noch möglicher Wiederherstellung erforderten eine Rückfrage |

Alle Kombinationen beziehen beide Kantone und die Klassen 1 bis 6 ein. Eine erneute Zeichenbewegung nach einer Rücknahme beginnt weiterhin einen neuen Verlauf. Zurückgenommene Striche bleiben flüchtig. Sie können beim endgültigen Verlassen des Blatts und bei einem Neustart nicht wiederhergestellt werden.

## Der Zeitpunkt der Hilfe zählt

Bei einer Kurzaufgabe gibt das Kind eine Antwort ohne Tipp ab, öffnet danach den Tipp und schaut die Vergleichslösung an. Der erste Versuch bleibt als Abgabe ohne Tipp sichtbar. Der zweite Hinweis nennt die Hilfe beim Vergleich. Eine zusätzliche bewertete Antwort entsteht dadurch nicht. Ist die freiwillige Einschätzung zur zweiten Aufgabe noch offen, weist die App vor einem Neubeginn auf die Möglichkeit zum Fortsetzen hin.

Die [Prüfung für Kurzaufgaben](https://github.com/mrdevn4ever-sys/learning-game-m/blob/291381d32ec0b656323e50484a0f35b21f28cbb9/produkt/Packages/Tests/TaskEngineTests/FreiversuchTests.swift) enthält zwölf Fälle ohne erste Abgabe und zwölf nach einer unpassenden Abgabe. Sie wechselt den Kanton, berücksichtigt auch eine zurückgestellte Uhr und lädt das Heft nach jedem gespeicherten Schritt neu. Für jedes Blatt werden das Fortsetzen und ein eigener Neustart geprüft. Bei einem späteren Versuch bleibt die fehlende Einschätzung des alten Versuchs als solche erkennbar.

## Was der Ton belegt

Ein Startversuch mit Ton kann scheitern, ein weiterer ohne Bestätigung bleiben. Die Anzeige nennt jetzt beides. Sie unterscheidet auch einen früheren Erfolg von einer noch ungeklärten Anfrage. Der Bericht trennt die Lesefassung und den Ton für jeden Versuch. Aus einer Startmeldung folgt keine Aussage über das Zuhören oder Verstehen.

Die [Prüfung für Jahresaufträge](https://github.com/mrdevn4ever-sys/learning-game-m/blob/291381d32ec0b656323e50484a0f35b21f28cbb9/produkt/Packages/Tests/TaskEngineTests/JahresmappeTests.swift) deckt zwölf verfügbare Kombinationen von Sprachauftrag und Kanton ab. Neun Tonverläufe mit und ohne geöffnete Lesefassung ergeben 216 Abläufe. Vor der Übergabe, nach der Übergabe, nach der Bestätigung und im nächsten Versuch wurden jeweils der Bericht zum Jahresauftrag und der vollständige Bericht mit den erwarteten Texten verglichen. Das ergibt 1’728 Kontrollen. Simulierte Rückmeldungen prüfen die Zuordnung und ersetzen keinen Hörtest.

## Offene Prüfungen

Die [Bedienprüfung](https://github.com/mrdevn4ever-sys/learning-game-m/blob/291381d32ec0b656323e50484a0f35b21f28cbb9/produkt/App/ChnobelUITests/LernmaterialUITests.swift) enthält neun zusätzliche Prüfzeilen. Die 2’584 bisherigen Prüfzeilen und sechs Prüfungen zur Barrierefreiheit sind erhalten. Der [Geräteplan](geraetecheck.md) beschreibt die offenen Fälle mit Skizze, Rücknahme, Ton, Schriftgrösse und Fokus. Die getrennten [Messungen zur bestätigten Wahl](jahresbelege-291381d.json) umfassen 5’952 Zustände und 1’488 Zeitfälle. Die 38 lokalen TestFlight-Prüfungen verwenden künstliche Antworten und Testdaten.

Am 30. Dezember um 10:07:13 UTC war [der frühere iPad-Lauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52614751983) noch offen. Die [2’069 Mac-Pakettests](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52614751983/job/163154798419) gehören zum älteren Stand 378f42d. Für 291381d wurde kein weiterer Mac-Lauf gestartet. Alle 54 nativen Speicherfälle und 264 Bedienfälle für diesen Stand sind offen. Entwicklung und unabhängiger Prüfbereich teilen weiterhin einen Schreibzugang. Signierung und Zugriff auf App Store Connect sind unbestätigt. Die unabhängigen Abnahmen und ein von Apple verarbeiteter signierter interner TestFlight-Build fehlen. Alle vier Pflichtprüfungen des Hauptzweigs bleiben bestehen.

## Einordnung der GitHub-Meldungen

Der [gemeldete Lauf auf e82529b](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52267923239/job/161637406466) scheiterte bei der Antwortform in den Hausaufgaben und bei freien Entwürfen und Skizzen. Beide Fälle bestanden im [späteren Versuch mit neun Startfällen](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52689489886) auf 8429028. Im noch offenen älteren Auftrag auf 378f42d wurde [Gruppe 3](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52614751983/job/163169412666) ohne zugewiesenen Mac und ohne ausgeführten Schritt abgebrochen. Aus den Jobdaten geht der Grund dafür nicht hervor. Diese Gruppe liefert keinen Befund über die App.

Nach der Abfrage der Warteschlange endete zusätzlich die [erste Gruppe](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52614751983/job/163169412794). Dort bestanden zwei von 24 Bedienfällen. 20 scheiterten beim Aufruf «Lernreise» in den Zeilen 4311 und 5117. Je einer scheiterte an der allgemeinen Tastensuche und an der Profiltaste.

Die [zweite Gruppe auf 378f42d](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52614751983/job/163169412704) führte 24 Bedienfälle aus. Einer bestand. 19 Fälle scheiterten an der Aufrufstelle für die Taste «Lernreise», zwei am Vorhandensein einer Taste und zwei an der Suche nach «Bildprofil wechseln». Die 19 Meldungen betreffen den gemeinsamen Start vor den eigentlichen Aufgaben. Welche Ursache die Taste unzugänglich machte, zeigen diese Zeilennummern nicht.

Im aktuellen Stand prüfen die Startfunktionen von LernmaterialUITests und LernreiseUITests unter anderem Vordergrund, Profil und Erreichbarkeit der Starttaste vor dem Öffnen. Die Profilabfrage in ReiseheftUITests steht weiterhin in Zeile 10. Das Verhalten auf dem iPad ist für 291381d noch ungeprüft.

Alle 70 Swift-Dateien der App stimmten mit dem geprüften Stand überein. Die lokale Vorprüfung zählte 944 Ansichten. Sie hat vier absichtlich falsche Vorgaben vor der Ausgabe erkannt. 43 Tests für die gemeinsamen Prüfabläufe bestanden. Die gesonderte Gegenprobe erkannte sowohl die bereits gestarteten Gruppen als auch die offene iPad-Warteschlange. Sie erzeugte keine weitere Auftragsdatei. Die [145 Fehlerläufe vom 29. Dezember](startbefund-d8ce758.md) sind separat dokumentiert.
