# Bei einer offenen Aufgabe weiterlernen und eine Antwort nachprüfen

[Produkt 8454ea7](https://github.com/mrdevn4ever-sys/learning-game-m/commit/8454ea7da93c004d6a6812c7a712dc3f2cb1be8d) · [Werkzeuge 58b4e07](https://github.com/mrdevn4ever-sys/learning-game-m/commit/58b4e07102890ac56d0967fd8abc70c662221ee1) · [Ergebnisse und neue Testnamen](lerntermine-8454ea7.json) · [Apple-Inventar](ipadfolgen-8454ea7.json) · [Abnahme](abnahme.md)

## Woher weiss Chnobel das?

Wer eine Frage zum Lesetext auswählt und «Woher weiss Chnobel das?» tippt, bekommt die ursprüngliche Frage, den Lesetext und seine Quelle. Chnobel trennt die eigene Erklärung davon. Aus der Marskarte lässt sich die rote Farbe erklären. Die genaue Dauer einer Reise zum Mars steht darin nicht. Das Kind kann Start und Ankunft im Bericht zu einer bestimmten Mission vergleichen.

Die [Suche](https://github.com/mrdevn4ever-sys/learning-game-m/blob/8454ea7da93c004d6a6812c7a712dc3f2cb1be8d/produkt/Packages/Sources/TaskEngine/Fragefaden.swift) erkennt 19 genau benannte Formulierungen. Bei einer gewöhnlichen Wissenskarte ist die Frage nach der Herkunft möglich. Ein Urteil wie «Steht das wirklich im Text?» setzt eine ausgewählte Lesefrage voraus. Der Test durchläuft die 360 Fragen auf allen 120 Karten. Bei gewählter Lesefrage führen die Texteingabe, der Schalter zur Herkunft und «Warum?» zur selben Erklärung. Ohne Lesefrage öffnet die Nachfrage zur Quelle nur den Text. Auch dann führt «Warum?» zur Erklärung der Marsfarbe. Ein weiterer Test prüft den Wechsel vom Mars zu den Kantonen. Eine frühere Quelle darf nicht in die anschliessende Erklärung gelangen.

## Was geschieht mit einer angefangenen Karte?

Eine in einer Fachrunde oder Vertiefung geöffnete und pausierte Karte bleibt bei ihrem Tipp. Sie verschwindet aus der Liste der fälligen Spielkarten und aus der neuen Wiederholungsliste, bis die offene Eingabe beendet ist. Andere Karten bleiben erreichbar. Wenn zuerst die Wiederholung offen ist und die Fachrunde dieselbe erste Karte ziehen würde, bietet Chnobel die angefangene Karte an. Ist erst die nächste Karte betroffen, kann das Kind nach der Bestätigung zur angefangenen Karte wechseln. Die App speichert den Wechsel in einem einzigen Schritt. Bereits gewählte Antwort, Tipp und Zeitpunkt der ersten Anzeige bleiben erhalten. Auch die geprüfte Seite steht danach unter «Weiterlernen». Die Prüfung gilt im jeweiligen Kanton und Schuljahr. Beim Fortsetzen bleibt die ursprüngliche Hilfe erhalten.

Die App verwendet für neue Schritte im [Lernziel](https://github.com/mrdevn4ever-sys/learning-game-m/blob/8454ea7da93c004d6a6812c7a712dc3f2cb1be8d/produkt/Packages/Sources/TaskEngine/Zielweg.swift) die Kennung zielwegV2. Ein in Luzern geöffnetes Blatt kann nach dem Wechsel nach Bern dort weder einen Tipp noch eine Antwort erhalten. Dies gilt auch für neue Eingaben auf einem alten offenen Blatt. Die neue Ziehung mit der Kennung fachwiederholenV2 überspringt die schon geöffnete Karte. Frühere V1-Schritte bleiben lesbar. Sobald das Blatt mit V2 begonnen oder übernommen wurde, kann auch ein späterer V1-Schritt den Startkanton nicht mehr umgehen. Der [Speicher](https://github.com/mrdevn4ever-sys/learning-game-m/blob/8454ea7da93c004d6a6812c7a712dc3f2cb1be8d/produkt/Packages/Sources/TaskEngine/Reisespeicher.swift) prüft weiterhin Profil, Format, Prüfsumme, Kartenkennung, zulässige Schrittfolge und die Übereinstimmung mit den gespeicherten Bytes.

Beim Zurückstellen der Uhr oder einer fehlenden Startzeit kann die Abgabe weiterhin eine Antwort belegen. Die App zieht daraus keinen neuen Wiederholungsabstand. Ein früherer, noch gültiger Termin bleibt erhalten. Ein Test öffnet dazu ein Blatt vor einer Uhrkorrektur, bearbeitet inzwischen zwei andere Blätter und prüft die noch offene Dreitagesfrist vor und nach der verspäteten Abgabe.

## Was gilt als passende Eingabe?

Für zehn Sachaufgaben kommen 27 eindeutige Schreibweisen mit ae, oe oder ue hinzu. So passt «Fluegellaengen» zur Frage nach den Flügellängen. Eine Ergänzung wie «oder etwas anderes» bleibt offen. Eine genaue Abschrift wie «Bäume» hat weiterhin ihre eigene Schreibregel. Bei «aus diesen Brettern» lenkt die Hilfe den Blick auf die Endung. Eine unklare Antwort löst keine Wertung aus. Der Zahlenhinweis erkennt einen Rechenausdruck wie «3 × 2» und wahrt bei der Jahreszahl «0075» alle vier Stellen.

## Eine Mappe für zwei Gruppen

Im Rückblick zum Jahresauftrag «Die Karte mit der Papiereule» kann das Kind eine weitere Aufgabe öffnen. In drei Fragen vergleicht es, was bei einer kostenlosen Ausleihe und einem Kauf für zwei Franken übrig bleibt, welche Aussage über den Abfall begründet ist und wieso das Rückgabedatum für eine andere Gruppe wichtig ist. Zu jeder Wahl gehört eine eigene Erklärung. Zum Schluss teilen zwei Gruppen eine Mappe. Eine mögliche Lösung kann das Kind auf Wunsch einblenden, ohne dass die App den Vorschlag erfasst.

Der [Mappenvergleich](https://github.com/mrdevn4ever-sys/learning-game-m/blob/8454ea7da93c004d6a6812c7a712dc3f2cb1be8d/produkt/Packages/Sources/TaskEngine/Jahresbezug.swift) hat einen eigenen Teilbezug zu TTG.3.B.1.a im zweiten Zyklus. Für das Kapitel «Der Apfel reist mit» bleibt der Bezug zum Thema Konsum und Verpackung bestehen. Die 3. Klasse ist die Auswahl der App. Die zusätzliche Übung hat keinen Einfluss auf die Wertung der Kontrollfrage, den Wiederholungstermin oder das Journal.

| Kanton | Gegenprüfung am 30. Dezember 2026 |
| --- | --- |
| Luzern | [Aufbau](https://lu.lehrplan.ch/index.php?code=a%7C7%7C2%7C3%7C2%7C1) und [PDF-Blatt 44](https://lu.lehrplan.ch/container/LU_DE_Fachbereich_GES.pdf#page=44), Ausgabe vom 29. Februar 2016 |
| Deutschsprachiges Bern | [Aufbau](https://be.lehrplan.ch/index.php?code=a%7C7%7C2%7C3%7C2%7C1) und [PDF-Blatt 44](https://be.lehrplan.ch/container/BE_DE_Fachbereich_GES.pdf#page=44), Ausgabe vom 23. Juni 2016 |

Die [Tests](https://github.com/mrdevn4ever-sys/learning-game-m/blob/8454ea7da93c004d6a6812c7a712dc3f2cb1be8d/produkt/Packages/Tests/TaskEngineTests/JahresbezugTests.swift) prüfen die Abgrenzung zu den übrigen 63 Jahresaufträgen, alle acht Antwortfolgen je Kanton, zu frühes Weitergehen, doppelte Eingaben und die Texte für die Vorlesefunktion. Die iPad-Probe vergleicht den Bericht vor und nach der Zusatzübung. Der tatsächliche Ton, die Bedienbarkeit und der Lernfortschritt bleiben Gegenstand einer gesonderten Prüfung.

## Ausgeführte Prüfungen

| Prüfung | Ergebnis |
| --- | --- |
| [Swift-Pakete](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52676309369/job/163019340255) | 2’249 Tests in 198 Gruppen bestanden. Neu sind fünf Prüfungen der Eingabe, vier der Quellenfragen, vier der Lernziele, sieben der Pausen und zwei zum Mappenvergleich. |
| [Schreibprobe](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52676309369/job/163019339950) | 110 Zahlen und die Berichtigung von 16 auf 15 sowie Rücknahme, Abbruch und Speicherfehler mit nachgebildetem Speicher. |
| [Inhalt](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52676793328/job/163020949985) | 118 Werkzeugtests. Die [Zuordnung](auftragsabgleich-8454ea7.json) erfasst 64 Jahresaufträge in elf Gebieten. Luzern und Bern haben je 62 Aufträge, 60 Fach- und Klassenkombinationen und 25 verknüpfte Nachfolger. |
| [Änderungsumfang](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52676793328/job/163020949597) | 2’623 Pfade mit 21 Änderungen an bestehenden Dateien und 2’602 neuen Pfaden seit der Vergleichsbasis. 63 Gegenproben bestanden. |
| Apple-Vorbereitung | 54 Speicher- und 264 Bedienfälle in elf Gruppen zugeordnet. Die erweiterte Marsprobe vergleicht drei Zugänge und die Rückkehr zur Erklärung der Farbe. 38 lokale Tests mit künstlichen Apple-Antworten und Testdaten. |

Im [ersten Prüflauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52673359642/job/163009709236) meldeten zwei bestehende Tests sechs Abweichungen. Bei «5,2» fehlte die Stellenzahl, bei «Bäume.» der Hinweis zum Wortanfang. Vier Vergleiche zur Formübung erhielten einen Bildhinweis, obwohl das Bild in der Übung fehlt. Die allgemeinen Hinweise bleiben nun bei der Eingabeform. Der [Hinweis zum Bild](https://github.com/mrdevn4ever-sys/learning-game-m/blob/c353b7cc9b715d2de0e25344351412cd8499898b/produkt/App/Chnobel/Views/PruefheftView.swift) erscheint im Aufgabenblatt. Der erweiterte Test prüft beide Rückmeldungen und die vier Stellen der Jahreszahl.

Im [nächsten Lauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52674585090/job/163013700353) bestanden alle 2’243 Pakettests. Nach dem zusätzlichen Schutz für den Wechsel zwischen zwei offenen Runden bestanden [2’247 Pakettests](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52675399943/job/163016400033). Der abschliessende Paketlauf in der Tabelle enthält auch die zwei Prüfungen zur Leihmappe.

Die [erste Zählung der Ansichten](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52676564708/job/163020188379) scheiterte an der bisherigen Vorgabe von 933. In PruefheftView.swift stieg die Zahl der Rückgaben mit «some View» durch die neue Mappenwahl von 69 auf 70. Die wiederholte Prüfung verlangt 934 Stellen in denselben 70 Dateien, die neue Ansicht und die zugehörige Bedienprobe. Die Gegenprobe muss weiterhin den früheren Fehler an Zeile 99 finden. Produkt und Werkzeugstand blieben gleich.

## iPad und ausstehende Abnahme

[Apple Silicon · 90e565d](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52668224606) endete ohne zugeteilten Mac und ohne ausgeführte Prüfschritte (Abfrage um 03:35 UTC). [Intel · 90e565d](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52668499744) lief im Schritt «Neun gezielte iPad-Proben zur Eingabe und zum Öffnen ohne Freigabe» (Abfrage um 04:13 UTC). Xcode baute das Testprojekt für den Simulator. [Intel · 8a86565](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52672164253) wartete hinter dem laufenden Auftrag derselben Gruppe (Abfrage um 04:13 UTC). Die Messungen gehören zu den jeweils verlinkten früheren Produktständen. Für 8454ea7 fehlen die vollständigen Apple-Prüfungen. [Apple Silicon · 8454ea7](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52677180660) wartete auf einen Mac (Abfrage um 04:13 UTC). Im [früheren Gesamtlauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52581473425) zu 5650a43 bestanden in den ersten drei Gruppen sechs von 72 Bedienfällen. 57 Fehlermeldungen verweisen auf das Öffnen der Lernreise. Damit fehlt für zahlreiche Fachfälle bereits der Einstieg. Aus den Zeilen lässt sich die Ursache auf dem aktuellen Produkt nicht bestimmen.

Die iPad-Proben sollen insbesondere die Rückkehr zur Lautaufgabe und die Eingabe am Zeichenfeld aus dem [gemeldeten Fehler](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52267923239/job/161637406466) überprüfen. Ein erfolgreicher Simulatorbau allein belegt keine der beiden Handlungen.

Für die unabhängige Prüfung fehlen getrennte Berechtigungen und der Freigabedienst. Der Signierzugang und ein von Apple verarbeiteter interner TestFlight-Build dieses Stands sind nicht nachgewiesen. Die Integrationssperre bleibt bestehen.
