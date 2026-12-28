# Vorlesen und Nachprüfen auf den Spielkarten

## Vom Auftrag zum eigenen Lesen

In der Lernreise Deutsch in Klasse 1 öffnen. Auf der dritten Karte steht «Mia malt. Ueli singt.» mit der Frage «Wer malt?». Der Knopf **Auftrag hören** liest nur die Frage. Unter **Einzeln hören** lassen sich der Lesetext und jede sichtbare Antwort getrennt auswählen. Die zugehörigen Texte können auch mitgelesen werden. Die Wahl zur Abgabe erfolgt an den Antwortknöpfen unter der Karte. Erst **Auswahl prüfen** bestätigt eine Antwort.

Der Wortlaut der ursprünglichen Aufgabe bleibt auf dem Bildschirm. VoiceOver kann bei geteilten Karten den Auftrag und den Lesetext einzeln erreichen. Bei den beiden Satzzeichenaufgaben in Deutsch 5 wird «Komma» ausgesprochen. Eine in der Deutschaufgabe markierte Lücke wird als «Lücke» vorgelesen. Wenn eine Stimme fehlt, bleiben die Texte zugänglich. Die unabhängige Prüfung mit VoiceOver, Schaltersteuerung, grosser Schrift und realen Stimmen steht aus.

| Fach | Karten mit eigener Sprechfassung | Davon mit getrenntem Lesetext | Davon nur Auftrag und Optionen |
|---|---:|---:|---:|
| Deutsch | 57 | 48 | 9 |
| Englisch | 36 | 30 | 6 |
| Französisch | 39 | 33 | 6 |
| Gesamt | 132 | 111 | 21 |

Die [Sprechfassungen](../../produkt/Packages/Sources/TaskEngine/Kartentexte.swift) verknüpfen einen deutschen Auftrag, einen optionalen Lerntext und die Sprache der Antworten mit Kennung und Originalfrage. Bei einer Abweichung entfällt diese Zuordnung. Die englische Tasche und die sechzehn französischen Plätze können so getrennt vom Auftrag gehört werden. Die Sprache der einzelnen Antworten folgt dem Material, die Reihenfolge der sichtbaren Ziehung. Bei Aufgaben mit mehreren Sprachen gibt es keine pauschale Lesung aller Texte mit der deutschen Stimme. Zusätzliche Worterklärungen auf der Karte bleiben sichtbar.

Die anderen Fächer trennen Aufgabe und Antworten ebenfalls. Die bestehende Lesung der gesamten einsprachigen Karte und der geöffnete Tipp sind zusätzliche Möglichkeiten. Die [Paketprüfung](../../produkt/Packages/Tests/TaskEngineTests/KartenstimmeTests.swift) untersucht 755 feste Kennungen einschliesslich früherer Kartenstände. Die Zahl umfasst auch die 441 Modulfragen. Sie ist keine Zählung zusätzlicher aktueller Aufgaben.

## Was der Bericht sagen darf

| Vorgang vor der Abgabe | Anzeige im Bericht zur bestätigten Antwort |
|---|---|
| Früherer Vorlesewunsch ohne Teilangabe | Abschnitt und Start bleiben offen. |
| Neue Anfrage ohne passende Rückmeldung | Keine Bestätigung des Starts. |
| Spieler meldet einen fehlgeschlagenen Start | Der Bericht nennt den Fehlschlag für diesen Teil. |
| Spieler bestätigt den Start | Der Bericht nennt die gestartete Wiedergabe für diesen Teil. |
| Vorlesen erst nach der Abgabe | Die bereits bestätigte Antwort und ihre Hilfen bleiben unverändert. |
| Übersprungen | Die Aufgabe bleibt ohne bestätigte Antwort im Bericht. |

Der [Abgleich](../../produkt/Packages/Sources/TaskEngine/Kartenstimme.swift) bindet eine Meldung an Runde, Karte, Teil und laufende Nummer. Nach einem Wechsel oder Abbruch kann eine veraltete Meldung keine spätere Wiedergabe bestätigen. Eine erneute Anfrage kann zu einem anderen Ergebnis führen. Der Bericht fasst je Teil die verschiedenen beobachteten Zustände zusammen. Zeitlich konkurrierende, noch ausstehende Meldungen dürfen offen bleiben. Das Vorlesen belegt weder Zuhören noch Verständnis oder selbstständiges Lesen. Die Nutzung einer Systembedienungshilfe wird daraus ebenfalls nicht abgeleitet. Der [Datenfluss](../datenschutz/lernreise.md) beschreibt die Speicherung.

## Welche Wahl soll das Kind nachprüfen?

Bei fünf Dosen und drei Deckeln hilft die Wahl «3» dabei, die noch offenen Dosen in den Blick zu nehmen. Bei «5» geht es um die Frage, welche Dosen bereits einen Deckel haben. Die zugehörige Erklärung und die freiwillige eigene Begründung bleiben getrennt. Die App unterstellt keine Fehlerursache.

- Das [Grundpaar](../../produkt/inhalte/lernreise/modulhinweise-v1.json) umfasst 294 Fragen und 588 Prüfschritte. Zusammen mit den [Anwendungsfragen](modultransfer.md) sind damit für alle 441 Fragen beide unpassenden Optionen abgedeckt. 882 Hinweise ergeben keine zusätzlichen Prüfaufgaben.
- Der [Inhaltsabgleich](../../produkt/werkzeuge/lernreise/modulhinweise.py) bindet jeden Hinweis an die Frage und den Antworttext vor der Mischung. Die [Veränderungstests](../../produkt/werkzeuge/lernreise/test_modulhinweise.py) prüfen alle 588 einzeln veränderten Zuordnungen. Beim Gegenlesen der Entwürfe wurden 53 Hinweise präzisiert.
- Die [Pakettests](../../produkt/Packages/Tests/TaskEngineTests/ModulhinweisTests.swift) spielen jede der drei Optionen der 294 Grundfragen durch. Die [Anwendungsproben](../../produkt/Packages/Tests/TaskEngineTests/ModultransferTests.swift) prüfen die übrigen 147. Bei falscher Kennung, geänderter Frage oder veränderten Antworttexten wird der Hinweis zurückgehalten.
- Die Aufgabe zur Pausentaste fragt nach einer Taste. Die Antwort mit zwei Schritten hält kurz an und setzt fort. Der Prüfschritt bezieht sich auf den Zustand nach dem letzten Schritt. Beim Bild des Balls über der Mauer ist die beabsichtigte Bildfolge massgebend. Aus den drei Bildern lässt sich keine allgemeine Aussage über den höchsten Punkt einer realen Flugbahn gewinnen. Beide Aufgaben bleiben Gegenstand der fachlichen Prüfung.
- Die [Apple-Tonproben](../../produkt/App/ChnobelTests/TonpfadTests.swift) ergänzen einen kontrollierten Abbruch und sieben getrennte Synthesen in drei Sprachen. Die [Bedienproben](../../produkt/App/ChnobelUITests/LernmaterialUITests.swift) ergänzen den Fall «Wer malt?» und den Hinweis bei den Dosen. Für ihre Ausführung gilt der [aktuelle Prüfstand](abnahme.md).

## Bei einer anderen Wahl oder einer Unterbrechung

Auf der Wortkarte lässt zweimaliges Tippen auf denselben Ausdruck die laufende Vorbereitung zu Ende gehen. Sobald der Ton gestartet ist, kann das Kind ihn nochmals anhören. Ein anderer Ausdruck oder eine andere Sprache startet einen neuen Auftrag. Fehlt eine Stimme, bleibt der Text sichtbar.

In der Lernreise beendet eine neue gültige Antwort den Ton der alten Auswahl. Das gilt auch für eine aus dem Rechenblatt übernommene Wahl. Nochmaliges Tippen auf dieselbe Antwort ändert die Wahl nicht. Eine verspätete Startmeldung oder Fehlermeldung darf dann nur zu einem noch offenen Vorlesewunsch gehören. Das Verlassen der Ansicht und eine Unterbrechung der App löschen die flüchtige Vormerkung. Das erneute Öffnen spielt einen früheren Wunsch nicht automatisch ab.

Die [Paketprüfungen](../../produkt/Packages/Tests/TaskEngineTests/KartenstimmeTests.swift) prüfen drei bestehende und jeweils fünf neue oder unzulässige Positionen mit positiver und negativer Startrückmeldung. Hinzu kommen Unterbrechung während des Speicherns, Wiederaufnahme und ein zweiter Wunsch zum gleichen Auftrag. Die [Wortkartenprobe](../../steuerung/werkzeuge/lernreise/stimmprobe.py) übernimmt beide Steuerungsmethoden aus dem Quelltext der Ansicht. Sie verwendet einen nachgebildeten Systemdienst mit verzögerter Antwort. Die Bedienung, das reale Gerät und die Hörbarkeit benötigen eigene Nachweise.

Beim Lernen mit einer Karte ist «Ton stoppen» oben in der Werkzeugleiste erreichbar. Während das Reiseheft eine Wahl sichert, bleiben weitere Antworten gesperrt. Die Stopptaste liegt ausserhalb dieser Sperre. Der Elternbereich behält seine eigene Schaltfläche zum Schliessen.

## Hilfen bei Englisch und Französisch

In 48 Sprachlektionen sind auch «Mitmachen» und «Selbst probieren» über Lesetasten erreichbar. Bei einem Satz wie «Voici ma tante.» mit anschliessendem deutschem Auftrag kann das Kind beide Teile einzeln anhören. Beim Aufdecken eines Hinweises erscheint seine Lesetaste. Das gilt auch für den Vergleich. Bei fehlender Stimme bleibt die Lesefassung verfügbar.

Die [Sprachteilung](../../produkt/Packages/Sources/TaskEngine/Lesestueck.swift) ist auf die redaktionellen Texte zugeschnitten. Deutsche Übersetzungen in Anführungszeichen werden anhand einer Liste kenntlich gemacht. Für die 51 Modulfragen der beiden Sprachen bleiben die vorgegebenen Stimmen für den Auftrag und die Antwortoptionen erhalten. Zusätzliche Lesetasten gelten für Hilfen, Begründungen, Beispiele und die kleinen Fragen nach der Abgabe. Sie erzeugen keine zusätzliche gespeicherte Tonangabe.

[Vier Paketprüfungen](../../produkt/Packages/Tests/TaskEngineTests/LesestueckTests.swift) kontrollieren die Aufteilung, den unveränderten Wortlaut und die Sichtbarkeit der Hilfen in der Lernseite. [Paketlauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52353852019/job/161928119529). Die Prüfung der Stimme, Aussprache und Unterbrechung am Gerät steht aus.
