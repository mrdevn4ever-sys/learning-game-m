# Zweite Aufgabe und Wiederholung in den Lernstationen

[Produktstand a12e20b](https://github.com/mrdevn4ever-sys/learning-game-m/commit/a12e20b4ad9c479a5c929ba8a5060bf8cc495b32) · [Abgleich der Stationsquellen und Register](stationsabgleich-a12e20b.json) · [Ausführbare Ablaufprüfungen](../../produkt/Packages/Tests/TaskEngineTests/EigenwegTests.swift)

## Ein zweiter Versuch mit verdecktem Vergleich

Nach der Kontrollfrage kann das Kind **Zweite Aufgabe selbst versuchen** wählen. Bei «Am Teich» sitzen fünf Vögel auf einem Ast. Drei fliegen weg, zwei kommen dazu. Wie lassen sich beide Änderungen auf den Fingern zeigen? Der erste Tipp lenkt auf die Vögel am Anfang. Der zweite regt an, für jeden wegfliegenden Vogel einen Finger zu beugen. Die Zahl am Schluss steht erst im Vergleich.

Das eigene Blatt bietet mehrere Wege.

- **Erste Aufgabe ansehen** öffnet das nötige Ausgangsmaterial, etwa den Anfangstext, die Beobachtung, die ursprünglichen Angaben oder eine Tonfolge mit lesbaren Tönen und Pausen. Das Blatt übernimmt weder die frühere Wahl noch den damaligen Lösungskommentar.
- **Einen Tipp holen** und **Einen Schritt ausprobieren** sind freiwillig. Bei praktischen Aufgaben bleiben die Hinweise zur Begleitung sichtbar. Das Lesefenster und die Vorlesefassung verwenden den freigegebenen Text. Die App startet nach einem Neustart keine Aufnahme oder automatische Wiedergabe.
- Ein Entwurf mit Text oder Zeichnung, eine eigene Angabe zum lauten Erklären oder zur Arbeit auf Papier oder mit Dingen sowie **Noch kein Versuch** führen zum geschlossenen Vergleich. Nach der Wahl bleiben Form und Hilfen fest. Auf dem noch offenen Blatt lässt sich der eigene Entwurf beim Vergleichen ansehen.
- Erst **Vergleich öffnen** zeigt den möglichen Weg. Nach dem Auslassen ist keine positive Selbsteinschätzung möglich. Das Blatt lässt sich immer ohne Einschätzung abschliessen. Der bisherige direkte Weg **Selbst vergleichen** bleibt ebenfalls verfügbar.

**Hier weitermachen** führt zum begonnenen Blatt mit seinen Hilfen und der bewussten Wahl zurück. Vor dem Aufdecken bleiben Vergleich und frühere Rückmeldung auch beim Wiedereinstieg geschlossen. Der Text selbst und die Zeichnung verschwinden beim Verlassen oder im Hintergrund. Der Bericht hält gewählte Form, Hilfen, Vergleich und freiwillige Angaben getrennt von der Kontrollfrage fest. Die App beurteilt weder die freie Antwort noch die Ausführung.

## Nach einer Pause

Die Kontrollfrage und die zweite Aufgabe sind getrennt erreichbar. Für einen weiteren eigenen Versuch muss die ursprüngliche Wiederholung fällig und der erste Vergleich mindestens 24 Stunden her sein. Der spätere Zeitpunkt zählt. Das schützt auch bei einem erst spät geöffneten Vergleich vor einer sofortigen Wiederholung. Die erste Angabe bleibt erhalten. Auf dem neuen Blatt sind Hilfen, Wahl und Kontrolle zunächst wieder geschlossen. Das Lernheft registriert höchstens einen solchen erneuten Abruf je bestätigter Kontrollfrage. Über **Bekannte Frage erneut üben** ist ein weiterer Durchgang möglich.

## Prüfung beider Profile

Das Register enthält pro Kanton 1’281 Stufencodes. In den 28 Stationsquellen sind 1’405 verschiedene Stationen mit jeweils unterschiedlichen Texten für den zweiten Auftrag und den Vergleich enthalten. Der Abgleich prüft je Zeile Kennung, Titel, Klassenempfehlung, Fachzuordnung der Fremdsprachen, kantonale Quellenadresse und vorhandene Blattangabe. In Luzern sind für 1’018 Zeilen die fünf übrigen Zuordnungsfelder leer, in Bern für 1’017. Weder eine leere Zusatzspalte noch eine eigene Station entscheidet über die fachliche Tiefe. Zusammenleben und Umwelt hat eigene Lernwege und wird hier als fachübergreifender Bereich geführt.

Die [Tests](../../produkt/Packages/Tests/TaskEngineTests/EigenwegTests.swift) durchlaufen für alle Einträge eine Abgabe mit eigener Arbeit, zwei Hilfen, Vorlage, Vergleich und erneuten Abruf. Getrennte Fälle prüfen den Neustart aus dem lokalen Speicher, verschiedene Bildprofile, Löschen, Uhrwechsel, unzulässige Reihenfolgen und das Auslassen. Die [Oberflächentests](../../produkt/App/ChnobelUITests/LernmaterialUITests.swift) zu Neustart und freiwilligem Auslassen benötigen die iPad-Ausführung. Eine unabhängige Beurteilung aller 1’405 Aufgaben steht aus.

## Empfehlung direkt nach der Kontrollfrage

Die erste zutreffende Bedingung bestimmt die sichtbare Hilfe. Bei mehreren Versuchen vergleicht die App nur dieselbe Station desselben Kantons und Bildprofils. Ein Abweichen kann verschiedene Gründe haben. Die App legt deshalb keine Ursache fest.

| Beobachtung | Nächster Schritt |
|---|---|
| Zwei aufeinanderfolgende Antworten weichen ab | Beispiel Schritt für Schritt erklären |
| Eingegebene Zahl weicht von beiden Vergleichswerten ab | Gesuchte Grösse und ersten Schritt prüfen |
| Andere Abweichung | Den Tipp auf den Unterschied anwenden |
| Antwort passend, zweite Aufgabe noch unsicher | Am Beispiel eine hilfreiche Idee suchen |
| Antwort passend, Übung gewünscht | Ersten Schritt für die zweite Aufgabe nutzen |
| Antwort passend, zweite Aufgabe noch nicht versucht | Andere Situation mit Skizze oder laut angehen |
| Praktische Teilaufgabe für eine Wiederholung vorgesehen | Auftrag noch einmal anschauen |
| Tipp, Wortkarte oder Rechenmaterial geöffnet | Auftrag mit späterer Hilfe erneut versuchen |
| Passende Antwort ausgewählt | Selbst eingeben |
| Passende Eingabe und zweite Aufgabe selbst als passend eingeschätzt | Eigenen Weg erklären |
| Sonstige passende Eingabe | Andere Situation ausprobieren |

## Termine und Verlauf

Die Abgabe der Kontrollfrage ist der Zeitanker. Nach einer Abweichung, einer geöffneten Hilfe, dem ausdrücklich ausgelassenen eigenen Versuch oder vorgesehener praktischer Wiederholung beträgt der Abstand 24 Stunden. In den übrigen Fällen beträgt er 72 Stunden. Unsicherheit, Übungswunsch oder eine selbst als offen bezeichnete Anwendung verkürzen auf 24 Stunden. Eine positive Selbsteinschätzung verlängert keinen Termin. Vorlesen allein gilt als Zugang. Eine späte Angabe verschiebt eine fällige Wiederholung nicht nach hinten.

Bei zurückgestellter oder unklarer Uhr erscheint kein erfundener Termin. Offene Versuche bleiben fortsetzbar. In **Jetzt wiederholen** stehen bis zu drei fällige Fragen der gewählten Klasse und des Fachs in zeitlicher Reihenfolge. Die Anzahl berücksichtigt auch weitere Treffer unter dem aktuellen Filter. Im bisherigen Stationsverzeichnis bleiben alle Aufgaben erreichbar.

Die [Ablaufprüfung](../../produkt/Packages/Tests/TaskEngineTests/StationswegTests.swift) prüft die vier Angaben, falsche Reihenfolgen, Hilfen, Wechsel zwischen Profilen und Kantonen, Wiederaufnahme, Uhrwechsel und das Sperren älterer Versuche. Die [iPad-Probe](../../produkt/App/ChnobelUITests/LernmaterialUITests.swift) ist separat auszuführen. Das [Datenflussverzeichnis](../datenschutz/lernreise.md) beschreibt die Grenzen der Speicherung.
