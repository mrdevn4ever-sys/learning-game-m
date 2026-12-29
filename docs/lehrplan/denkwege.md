# Noch einmal anders

[Produkt 9de93e9](https://github.com/mrdevn4ever-sys/learning-game-m/commit/9de93e9902c3e480a0b6608e8c54c24ee4707c9b) · [Aufgaben](../../produkt/Packages/Sources/TaskEngine/Denkaufgaben.swift) · [Lernheft](../../produkt/Packages/Sources/TaskEngine/Denkspur.swift) · [Offener Prüflauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52440420701/job/162221821657) · [Einzelne Zählungen](denkwege-9de93e9.json)

## Was das Kind sieht

Die [22 Stationen](anschluss.md) führen bei Bedarf zum jeweiligen Thema. [Weitere Beispiele und Material](weiterueben.md) sind nach der Abgabe verfügbar.

Im Reiseheft unter «Etwas entdecken» führt «Noch einmal anders» zu sieben Themen. Jedes hat drei Aufgaben. Bei 8 + 4 = □ + 5 ist 12 eine mögliche Eingabe. Die Rückmeldung zeigt, dass die rechte Seite damit 17 ergäbe. Sie erklärt die Gleichheit, ohne dem Kind eine Ursache zuzuschreiben. Anschliessend verteilt es Gewichte gedanklich auf einer Waage und setzt beim dritten Versuch auf der linken Seite ein.

Die nächste Darstellung ist fest. Die Anweisung dazu hängt von der gerade bestätigten Wahl ab. Zu jeder der beiden abweichenden Antworten gibt es für den Wechsel einen eigenen Hinweis. Auch bei einer offenen Wahl, nach Nutzung der Hilfe und bei gesetzter Unsicherheit unterscheiden sich die Aufträge. Die vorherige Rechnung bleibt bei der Rückmeldung. Ein passender Versuch ohne geöffneten Tipp bedeutet nur, dass der Tipp in dieser Aufgabe geschlossen blieb. Im Übergang können Hinweise, die Auflösung der Voraufgabe und Erfahrungen aus anderen Versuchen helfen.

| Aufgabe | Zweite Darstellung | Anderer Zusammenhang |
|---|---|---|
| Plättchen mit Haken mitzählen | Umgruppierte Menge | Lücken im Zehnerfeld |
| Hunderter und Einer legen | Einer zuerst lesen | Neue Zahl mit leerer Zehnerstelle |
| Beide Seiten gleich machen | Waage und Beutel | Lücke auf der anderen Seite |
| Drittel und Fünftel vergleichen | Abweichende Ausgangslängen, gleiches Stück | Verkürztes Ganzes, neue Reihenfolge |
| Ersten Laut zuordnen | Erfundenes Wort ohne Bild | Gleiche Gruppe am Wortende |
| Schwimmen vorhersagen und mit einer Beobachtung vergleichen | Protokoll lesen | Gleiche Knete in anderer Form |
| Schritt und Drehung wiederholen | Erneuter Schleifenanfang | Klatschen und Stampfen |

Der Tipp lenkt zuerst den Blick. Auf Wunsch erscheinen Zwischenschritt und Lösungsweg. Eine ausdrücklich offene Wahl hat keine Richtigkeitswertung. Erst die Bestätigung speichert Wahl und Selbsteinschätzung. Die Tasten zum Öffnen der Hilfe werden vorher schon im lokalen Ereignisjournal gesichert. Eine veraltete Eingabe kann keine geänderte Hilfestufe überschreiben. Das Elternheft zeigt bis zu 20 letzte Einträge. Im ausgewählten Textbericht gehören die Einträge zu den Lernstationen.

Die gleiche Folge ist frühestens 24 Stunden Gerätezeit nach Abschluss wiederholbar. Ein Rücksprung vor die letzte Aktion sperrt auf dieser Seite neue Einträge bis zur Klärung der Uhrzeit. Ein Vorstellen der Uhr ist möglich. Die Wiederholung liefert weder einen unabhängigen Test noch einen Beleg für langfristiges Behalten.

## Was die offene Prüfung gemessen hat

[Getrennt entworfene Eingaben](../../steuerung/werkzeuge/lernreise/denkspur/fachmodell.py) enthalten Annahmen zu den fachlichen Wegen. Der Prüflauf entfernt diese Annahmen vor dem Aufruf der [Swift-Probe](../../steuerung/werkzeuge/lernreise/denkspur/Lernprobe.swift). Die Lernlogik erhält nur die sichtbaren Wahlen, die Tippaktion, die Selbstauskunft und den Aufgabenkontext. Der [Beobachter](../../steuerung/werkzeuge/lernreise/denkspur/beobachter.py) bewertet die Wahlen mit eigenen Lösungstexten und prüft den Wortlaut der Rückmeldungen. Er kennt keine Daten von Kindern. Zwei Durchgänge lieferten bytegleiche Ausgaben.

| Thema | Verläufe | Passend | Abweichend | Offen | Paare |
|---|---:|---:|---:|---:|---:|
| Anzahl | 15 | 27 | 13 | 5 | 1 |
| Stellenwert | 15 | 27 | 13 | 5 | 1 |
| Gleichheit | 15 | 27 | 13 | 5 | 1 |
| Teile eines Ganzen | 14 | 27 | 10 | 5 | 1 |
| Laut und Schrift | 15 | 27 | 13 | 5 | 1 |
| Schwimmen und Sinken | 16 | 29 | 14 | 5 | 1 |
| Befehlsfolge | 14 | 27 | 10 | 5 | 1 |
| Gesamt | 104 | 191 | 86 | 35 | 7 |

Der [erste Lauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52371660264/job/161989169864) scheiterte an fehlenden abweichenden Eingaben in der dritten Bruchaufgabe und in der zweiten Schleifenaufgabe. 33 zusätzliche Verläufe verändern jeweils eine Wahl. Nun kommen alle 63 Auswahlmöglichkeiten und alle 21 offenen Positionen vor. Bei 14 passenden Antworten war ein Tipp geöffnet, bei 21 war «unsicher» gewählt. Bei sieben Paaren mit gleicher erster Eingabe und unterschiedlichen Annahmen war die erste Ausgabe gleich. Der Beobachter bestand seine 13 Eigenprüfungen einschliesslich zwölf absichtlicher Veränderungen.

Für jede der drei Kategorien gab es null falsche Zuschreibungen unter den als solche ausgegebenen Fällen und null ausgelassene Urteile unter den erwarteten Fällen. Die Nenner sind jeweils 191, 86 und 35. Das gilt für die Kategorie und den ersten Satz. Wortmuster für pauschale Zuschreibungen erfassen keine beliebigen Umschreibungen. Die getesteten Fälle sind offen und beim Entwickeln bekannt. Das ist keine unabhängige verdeckte Abnahme.

Die [13 Pakettests](../../produkt/Packages/Tests/TaskEngineTests/DenkspurTests.swift) im [gesamten Lauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52440420701/job/162221821253) prüfen zusätzlich 672 Kombinationen aus Aufgabe, Wahl einschliesslich Auslassen, vier Hilfeständen und zwei Selbsteinschätzungen. Darin enthalten sind separate Tests für Profilgrenzen, doppelte Eingaben, den zeitlichen Abstand, das Ablehnen veralteter Eingaben und das Wiederladen bestätigter Einträge.

## Was am Gerät offen ist

Die [Bedienprobe](../../produkt/App/ChnobelUITests/LernmaterialUITests.swift) für lesefähige Kinder nutzt nach dem Öffnen des Reisehefts sichtbare Beschriftungen. Die Bedienfunktion kennt keine Lösung. Für den Fall zur Gleichheit prüft der aufrufende Test nach dem Neustart drei angezeigte Rückmeldungen. Der [Apple-Lauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52441807732) ist separat nachzuweisen. Die 104 durch die Lernlogik geprüften Verläufe sind keine 104 Bedienläufe.

- Auf kleinem und grossem Bildschirm alle Plättchen ohne seitliches Suchen markieren, einzeln zurücknehmen und neu anordnen lassen. Stimmen Zahl, Haken und zugänglicher Zustand überein?
- Bei «Fisch» nach dem Wechsel vom erfundenen Wort prüfen, dass die neue Anleitung zum Ende führt. Den Vorleseknopf vor der Wahl getrennt von VoiceOver prüfen. Der Vorleseknopf spricht die Anweisung ohne das Prüfwort. VoiceOver soll die Buchstaben einzeln zugänglich machen. Die [Lesefassungen](lesefassungen.md) enthalten die erwarteten Ansagen und den Ablauf nach einer Pause.
- Nach offener Antwort und jedem Tipp die Seite verlassen und erneut öffnen. Mit sehr grosser Schrift, Schaltersteuerung und bei stummem Gerät fortsetzen. Zeit, Profil, Rückmeldungsfokus und vollständige Löschung getrennt prüfen.
- Beim Wasserbeispiel die Vorhersage selbst formulieren, Beobachtung einblenden und am Ende die Erklärung ändern. Die eigene Erklärung, das Hören, das Anschauen, die physische Bewegung und die Qualität eines Denkwegs bleiben ungeprüft.
- Eine nicht lesende Persona und eine VoiceOver-Persona brauchen eigene zugangsgerechte Bediennachweise. Die Bedienprüfung muss sich dabei auf wahrnehmbare Inhalte stützen.

## Uhrwechsel · 9de93e9

Der Zeitpunkt der nächsten Wiederholung und der Zeitbeleg sind getrennt. Bei einem beobachteten Rücksprung der Gerätezeit gilt der Abstand im bisherigen Durchlauf als unklar. Der Vorschlag in der Übersicht kann erst nach einem Gerätetag ab der letzten höheren Zeit zurückkehren. Frühere gültige Wiederaufnahmen bleiben lesbar. Siehe [Übungstermine](uebungstermine.md).

## Von der Karte zum eigenen Versuch · a31833f

Im Lernkompass kann ein Kind nach einer abweichenden Antwort oder einem geöffneten Tipp eine Folge mit drei Schritten aufrufen. Die Zuordnung hängt von der konkreten Karte ab. Die [neun Zuordnungen](../../produkt/Packages/Sources/TaskEngine/Lernkompass.swift) sind für beide Profile [geprüft](../../produkt/Packages/Tests/TaskEngineTests/LernkompassTests.swift).

| Karte und Klasse | Frage für den Übergang | Aufgabe |
|---|---|---|
| Muster 1, Schleifen 3 und 6 | Wo beginnt die Wiederholung? | Ein Befehlspaar ausführen |
| Versuch 5 | Welche Beobachtung stellt eine Vermutung in Frage? | Schwimmen und Sinken vergleichen |
| Summe 3 | Wo fehlt ein Stellenwert? | Hunderter, Zehner und Einer legen |
| Ausgleich 5 und 6 | Was hält die beiden Seiten gleich? | Eine Lücke mit der Waage untersuchen |
| Anteil 5 und 6 | Wie gross ist ein einzelnes Stück? | Zwei Bruchstreifen vergleichen |

Beim Öffnen und vor der Verarbeitung jedes Schrittes prüft die App Karte, Kanton, Klasse und den Stand der Denkaufgabe. Der getrennte Eintrag bleibt beim Schliessen erhalten. Bei einem freiwilligen Versuch bleibt die ursprüngliche Kartenantwort bestehen. Eine leichtere Vorübung belegt keine sichere Anwendung im schwierigeren Ausgangsfall. Beim Offenlassen der Frage wird keine gewählte Antwort unterstellt.

Wer nach einer Pause ohne Rückblick beginnen möchte, erhält bei einer zwischenzeitlich zurückgestellten Uhr einen Zeithinweis. Die alte Antwort bleibt verdeckt. «Früheren Versuch ansehen» ist eine eigene Entscheidung.
