# Sprachnachrichten wiederholen und Satzbau fortsetzen

[Produkt 9e4e2c9](https://github.com/mrdevn4ever-sys/learning-game-m/commit/9e4e2c9e6958590b2e40f9ac9f19e5139db83521) · [Prüfwerkzeuge 347aab0](https://github.com/mrdevn4ever-sys/learning-game-m/commit/347aab0efd2bdc3367e20d2ffbcc2efd70eaaa89) · [Messwerte und Testnamen](sprachtermine-9e4e2c9.json) · [13 Kriterien](abnahme.md)

## Was ein Kind sieht

Nach der ersten Nachricht kann ein Kind das Beispiel anschauen und erst auf die zweite Nachricht antworten. Dann erscheint nur für die zweite ein Termin. Wenn alle gesuchten Angaben ohne aufgerufene Hilfe und ohne geöffnetes Beispiel erkannt wurden, erscheint die Nachricht nach drei Tagen unter «Heute». Bei einer geöffneten Hilfe, einem Beispiel vor der Abgabe oder einem offenen Vergleich ist es ein Tag. Lesen, Mitlesen und ein bestätigter Tonstart sind verschiedene Zugänge. Keiner davon belegt, was das Kind gehört oder verstanden hat.

Wer vor dem Termin übt, kann ihn vorziehen. Er kann durch diesen Versuch nicht weiter nach hinten rücken. Ist eine Nachricht fällig, lässt sie sich einzeln öffnen. Nach «Noch einmal üben» bleibt sie bei derselben Nachricht. Eine zurückgestellte Geräteuhr macht den alten Termin unsicher. Der Eintrag wird erst nach einem neuen Vergleich bei verlässlicher Zeit wieder eingeplant.

Beim Satzbau führt «Hier weitermachen» nach dem ersten Satz direkt zum zweiten. «Heute» bleibt als weiterer Weg erhalten. Beide zeigen vor dem Öffnen nur Fach, Auftragsart und Kennung. Ein Abschluss in einer höheren Klasse entfernt die frühere offene Stelle für denselben Satz.

## Weitere Änderungen

- **Hausaufgaben** · Beim Wechsel des Auftrags kann ein eigener Rechenweg vorübergehend vorgemerkt sein. Bevor ihn ein anderer Weg ersetzt, kann das Kind abbrechen. Bei der Bestätigung prüft die App erneut, ob Seite, Bildprofil und Weg noch passen.
- **Englisch** · Bei passenden Satzkarten erkennt die App den Bedeutungswechsel zwischen «I need a ruler.» und «I don’t need a ruler.» auch mit ausgeschriebenem «do not». Person, Grundform und übrige Wörter müssen passen.
- **Vorlesen** · Die Sprechfassung löst Messwerte wie «40 cm» in sechs Fächern auf. Die Prüfung vergleicht Texte vor der Sprachausgabe. Ob Stimme, Betonung und Tempo verständlich sind, bleibt offen.

## Nachweise

[2’265 Pakettests in 198 Testsammlungen](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52678764159/job/163027469278) und [118 Werkzeugtests](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52678966290/job/163028141240) bestanden. Die 16 hinzugekommenen Pakettests verteilen sich auf fünf zur Wiederaufnahme und Terminwahl, vier zur Verneinung, drei zum Rechenweg und vier zu Messwerten. Ein bestehender Test prüft den direkten Einstieg zusätzlich für 248 Satzkarten. Die 24 Nachrichtenfälle zählen Kombinationen aus Kanton, Klasse, Sprache und Position. Der Katalog enthält acht Serien mit je zwei Nachrichten.

Der [Abgleich der hinterlegten Angaben](../../steuerung/werkzeuge/lernreise/postvarianten.py) prüft für jede der 16 Nachrichten, ob derselbe Wortlaut zwei unvereinbare Bewertungen erhalten könnte. Er fand keine solche Überschneidung. Die Zahlen zählen Kombinationen von Textteilen je Nachricht. Sie beschreiben weder eigenständige Aufgaben noch reale Antworten von Kindern. Zusätzliche Satzrahmen und freie Formulierungen sind ausgeklammert. Der Abgleich läuft getrennt von der Swift-App.

| Zusammensetzung | Unterschiedliche Kombinationen je Nachricht, aufsummiert |
| --- | ---: |
| Alle Angaben passen | 36’447 |
| Weg in umgekehrter Richtung | 113 |
| Eine Angabe fehlt | 3’270 |
| Genau eine Angabe wurde verwechselt | 110’142 |

Die [erste Prüfung](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52678579839/job/163026856424) lehnte drei neue Testnamen mit Umlauten ab. Die Namen verwenden jetzt die vorgeschriebene Schreibweise. Die Regeln für das [Inventar](erhaltung-9e4e2c9.json) sind unverändert. Die [Schreibprobe](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52678764159/job/163027469097) verwendet einen Speicher im Arbeitsspeicher. Die [Bereichsprüfung](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52678966290/job/163028140902) umfasst 63 Gegenproben. Die [Quelltexte](swifttexte-9e4e2c9.json) und der [Dateivergleich](spannen-9e4e2c9.json) sind an denselben Produktstand gebunden.

Die [Zuordnung](auftragsabgleich-9e4e2c9.json) umfasst 64 verschiedene Jahresaufträge, davon 62 je Kanton. 63 haben einen Teilbezug. «Die Karte mit der Papiereule» ist dem Thema Nachhaltigkeit zugeordnet. Der Stufenverweis TTG.3.B.1.a gilt für die gesonderte Leihmappenübung. Die Zuordnung belegt weder die fachliche Tiefe einer vollständigen Primarschulbildung noch die Lernwirkung.

## Apple und Betrieb

Im [früheren iPad-Lauf e82529b](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52267923239/job/161637406466) scheiterte eine Prüfung beim Zugriff auf die freie Deutschaufgabe im Hausblatt. Eine zweite Prüfung scheiterte beim freien Zeichnen. Diese alten Ergebnisse bleiben sichtbar. Erst ein erfolgreicher Gerätetest der beiden Abläufe auf 9e4e2c9 bestätigt eine Behebung für diesen Stand.

Der [iPad-Lauf für 9e4e2c9](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52680196858) wurde mit dem gebundenen Inventar eingereiht. Bei der Abfrage um 04:36:37 UTC war der Stand «pending». Die neun Fälle enthalten beide oben genannten Prüfungen. Der Lauf liefert auch bei Erfolg keine vollständige Apple-Abnahme.

Die [elf Gruppen](ipadfolgen-9e4e2c9.json) enthalten zusammen 264 Bedienfälle und 54 native Speicherfälle. Die 38 Tests für TestFlight arbeiten mit künstlichen Daten. Die folgenden Läufe betreffen frühere Produkte und zählen für 9e4e2c9 nicht als bestanden.

| Vorheriger Lauf | Abfrage am 30. Dezember 2026 in UTC | Stand der Diagnose |
| --- | --- | --- |
| [90e565d · Apple Silicon](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52668224606) | 04:24:18 | cancelled |
| [90e565d · Intel](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52668499744) | 04:33:38 | Neun gezielte iPad-Proben zur Eingabe und zum Öffnen ohne Freigabe |
| [8a86565 · Intel](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52672164253) | 04:33:39 | pending |
| [8454ea7 · Apple Silicon](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52677180660) | 04:33:40 | Neun gezielte iPad-Proben zur Eingabe und zum Öffnen ohne Freigabe |

Die unabhängige Prüfung braucht getrennte Berechtigungen und einen erreichbaren Freigabedienst. Für 9e4e2c9 fehlen die vollständige iPad-Prüfung, ein bestätigter Signierzugang und der Nachweis, dass Apple den signierten internen TestFlight-Build verarbeitet hat. Die Integrationssperre bleibt bestehen.
