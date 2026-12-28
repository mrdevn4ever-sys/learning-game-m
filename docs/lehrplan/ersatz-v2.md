# Neue Grundkarten im Lernweg

Die [Matrix](ersatz-v2.json) verbindet 25 ältere Kennungen mit ihren Nachfolgern und den kantonalen Quellen. Die Seitenangaben zählen ab dem ersten PDF-Blatt einschliesslich des Umschlags. Die Zuordnungen beschreiben eine Teilhandlung. Die unabhängige Fachprüfung sowie die Zuordnung zu Grundansprüchen und Orientierungspunkten sind offen.

Die [Gegenprobe zu den 25 Karten](../../produkt/Packages/Tests/TaskEngineTests/KartenfundstellenTests.swift) vergleicht die sichtbaren Antworten und Vorbegriffe mit von Hand formulierten Erwartungen. Für die 50 Pläne prüft sie 61 passende, 542 zu korrigierende und 1’174 unvollständige Eingaben. Fünf gerenderte Tonfolgen werden auf die jeweils angesprochenen Signalmerkmale geprüft. Das ist ein offener Entwicklungstest. Er belegt weder die Wiedergabe über Lautsprecher noch eine unabhängige Fachfreigabe.

## Was sich prüfen lässt

Die Spielrunde wertet die gewählte Antwort nach ausdrücklicher Abgabe aus. Die Werkstatt in «Mitmachen» und «Selbst probieren» lässt Felder einzeln ändern. Erst «Plan prüfen» vergleicht sie mit den möglichen Kombinationen. Eine unpassende Wahl verweist auf das erste Feld, ab dem keine passende Fortsetzung mehr möglich ist. Bei passenden Wahlen erscheint die Begründung. Der Plan erzeugt keinen Journal- oder Berichtseintrag. Die eigene Zeichnung, die Begründung des Kindes und die praktische Ausführung bleiben offen.

Die lokale Prüfung im Swift-Paket läuft über `swift test --filter FachaufgabenTests`. Sie umfasst die IDs, die Zuordnung der Hilfen, Auswahl und Mischung, beide Kantone, die Sprachwechsel, den Wiederanlauf gespeicherter Runden, die Kombinationen aller 50 Pläne und die fünf zusätzlichen Tonfolgen. Die Mengenprüfung zählt 378 Lektionen je Kanton und 390 unterschiedliche Lektionen insgesamt. Die 25 neuen Fassungen ersetzen ihre Vorgänger in dieser Zählung.

## Offene Geräteprüfungen

Die Bedingungen der [Prüfrunden auf dem iPad](geraetecheck.md) gelten auch hier. Die folgenden Erwartungen sind noch am Gerät zu überprüfen.

| Weg | Probe und erwartete Beobachtung |
|---|---|
| Medien und Informatik, Klasse 1 | Im Stempelmuster zwei verschiedene Formen wählen und das Paar wiederholen. Bei vertauschten Formen muss die Rückmeldung zum betroffenen Feld führen. Nach der Korrektur muss die alte Rückmeldung verschwinden. |
| Medien und Informatik, Klasse 4 | Für 101 die äusseren Pixel füllen. Ein gefülltes Mittelfeld muss beanstandet werden. Beim Seitenwechsel muss die zweite Aufgabe ohne übernommenen Plan beginnen. |
| Musik, Klasse 6 | Die beiden Fassungen unter «Wo holt die Melodie Luft?» hören und die Spur lesen. Ab dem allerersten Ton der gesamten Folge gemessen liegt die Lücke zwischen 3,8 und 4,2 Sekunden. Die WAV-Datei enthält vor dem ersten Ton 0,05 Sekunden Vorlauf. Den gleichen Ablauf ohne Ton mit der lesbaren Fassung prüfen. |
| Bildnerisches Gestalten, Klasse 6 | Grösse und Vordergrund unabhängig tauschen. Der Rand der vorderen Form muss sichtbar bleiben. Mit VoiceOver müssen beide Entscheidungen anhand der beschrifteten Tasten möglich sein. |
| Textiles und Technisches Gestalten, Klasse 5 | Den Zuschnitt als Block und in den Ecken vergleichen. Beim eigenen Entwurf drei Plätze oben und den mittleren Platz links belegen. Unten rechts muss die freie Fläche für zwei mal zwei Felder erhalten bleiben. |
| Bewegung und Sport, Klasse 6 | Bei Ball in Zone 2 und Deckung in 4 die Ziele 1 und 3 in beiden Reihenfolgen prüfen. Beide Kombinationen müssen passen. Zwei gleiche Ziele und der Pass nach 4 müssen zurückgewiesen werden. |
| Wechsel zwischen alten und neuen Runden | Eine frühere Technikrunde der Klasse 3 nach einer Pause fortsetzen. Im Archiv bleiben alte Texte und Wahlreihenfolgen erhalten. Nach Abschluss kommt die neue Fassung in der Fachrunde. Neue Wiederholungen bleiben beim gewählten Kanton und beim aktiven Katalog. |

## Übungen ausserhalb des Auswahlplans · fac2679

In [allen 25 Karten](praxisauftraege.md) steht unter «Selbst probieren» ein eigener Versuch mit Alternative, Beispiel und Transfer. Die [Pakettests](../../produkt/Packages/Tests/TaskEngineTests/WerkstattpraxisTests.swift) gleichen die 25 Kennungen mit beiden Kantonsprofilen ab. Sie überprüfen die getrennte Ausgabe der 150 Textteile und bei neun Bewegungsaufgaben den Hinweis zur Begleitung. Öffnen, Vorlesen und Wechseln sind keine Leistungsmessung. [Lauf mit dem vollständigen Paketbestand](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52360185059/job/161949841760).

Die Begleitfassung enthält zusätzlich zu jeder Aufgabe einen Beobachtungshinweis und eine Tätigkeit, die getrennt geprüft werden muss. Das Versionenregister für die ursprünglichen Ersatzkarten bleibt erhalten. Die unabhängige Prüfung ist weiterhin offen.
