# Dieselbe Idee an einem anderen Beispiel

[Produkt 9de93e9](https://github.com/mrdevn4ever-sys/learning-game-m/commit/9de93e9902c3e480a0b6608e8c54c24ee4707c9b) · [Beide Fragen und Antwortpaare je Station](fallwechsel.tsv) · [Klassen und Lehrplanstellen beider Kantone](fallproben.tsv)

## Beispiel aus der ersten Klasse

Beim Echo im Tunnel liegt die Pause zwischen zwei Rufen. Wer erst nach beiden Rufen wartet, verschiebt die Pause. Nach dem Vergleich kann das Kind zu einer neuen Situation wechseln. Mia singt «Lu» kurz und «La» lang. Bei der Antwort geht es jetzt darum, welche Silbe lang bleibt.

Die beiden Fragen haben eigene Hinweise und Begründungen. Der Wechsel soll die Aufmerksamkeit von einer bekannten Antwort auf die jeweilige Situation lenken. Beide Beispiele bleiben fest und können wiedererkannt werden. Aus einem Treffer, auch nach einer Pause, lässt sich keine sichere Beherrschung ableiten.

## Umfang

| Lernbereich | Paare | Fragen |
|---|---:|---:|
| Natur, Mensch, Gesellschaft | 250 | 500 |
| Bewegung und Sport | 150 | 300 |
| Musik | 116 | 232 |
| Bildnerisches Gestalten | 65 | 130 |
| Textiles und Technisches Gestalten | 49 | 98 |
| Medien und Informatik | 22 | 44 |
| **Gesamt** | **652** | **1’304** |

Die beiden Kantone verwenden dieselben Texte. Es bleiben [3’163 direkte Verbindungen](fallproben.md) über beide Profile und alle elf Lernbereiche. Die 652 neuen Situationen gehören zu bereits verbundenen Stationen. Die übrigen fünf Fächer behalten ihre eigenen Übungsformen. Die Klassen sind Vorschläge innerhalb des Projekts.

## Was nach dem ersten Versuch passiert

- Die Vorschau zeigt die nächste Situation. Die Antworthilfen sind zunächst verdeckt. Nach «Ideen zeigen» bleibt die zufällige Anordnung bis zum Abschluss gleich, auch über einen Neustart hinweg. Nach jedem Abschluss wechselt das Beispiel.
- «Ich bin unsicher» darf eine bereits markierte Antwort ersetzen. Die Auswahl kann bis zur Bestätigung geändert werden. «Ohne Antwort vergleichen» speichert Unsicherheit ohne Antwortnummer und zeigt danach eine passende Idee. Es erscheint kein Urteil über eine falsche Antwort.
- Wer sich für eine unpassende Idee entscheidet, sieht beide Antworten und eine Begründung. Für die nächste Situation gibt es je nach vorherigem Ergebnis eine andere Einstiegsfrage oder Anleitung. Eine nicht beobachtete praktische Ausführung wird nicht bewertet.
- Die Hilfen führen vom konkreten Tipp zum Sachwissen und schliesslich zum vorhandenen Beispiel der Station. Vorlesen und Lesefenster sind unabhängig davon verfügbar.
- Ein bereits geöffnetes Blatt aus dem älteren Verlauf bleibt mit derselben Frage, den bisherigen zwei Hilfen und der gespeicherten Auswahlreihenfolge erhalten. Erst beim Öffnen des nächsten Falls setzt der Wechsel ein.

## Wie der nächste Termin entsteht

| Auslöser | Einordnung im Heft | Abstand bei gültiger Zeit |
|---|---|---|
| Ohne Antwort vergleichen | Unsicher, keine Wahl | Ein Tag |
| Unpassende Antwort | Abweichende Wahl | Ein Tag |
| Passend nach Hilfe oder kürzlich geöffnetem Vergleich | Mit Hilfe | Ein Tag |
| Passend ohne Hilfe vor dem Termin | Geübt | Keine Verlängerung der bisherigen Frist |
| Passend ohne Hilfe beim ersten Versuch oder nach der Pause | Passend | Drei, sieben und danach höchstens 14 Tage |

Eine frühe Abgabe darf den bisherigen Termin auch bei Hilfe oder Unsicherheit höchstens vorziehen. Entscheidend ist, wann das Kind das Blatt geöffnet hat. Bei einer vor dem Termin begonnenen und erst danach abgeschlossenen Aufgabe kann der Termin darum bereits fällig sein.

«Letzten Vergleich lesen» markiert eine Hilfe für 24 Stunden ab dem letzten ausdrücklichen Öffnen. Bei genau 24 Stunden ist der Hinweis abgelaufen. Die automatisch angezeigte Rückmeldung direkt nach der Abgabe führt zu keinem zusätzlichen Leseeintrag. Bei einer zurückgestellten oder ungültigen Uhr bleibt der Zeitpunkt gegebenenfalls offen. Diese Abstände sind eine Lernregel der App. Ihre Wirkung wurde nicht im Unterricht gemessen.

## Was die Prüfungen aussagen

Die [Pakettests](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52440420701/job/162221821253) prüfen die beiden Anordnungen, alle neuen Beispiele in beiden Profilen, das getrennte Speichern der Unsicherheit, die drei Hilfen sowie Neustarts nach den einzelnen Schritten. Die [Tests für den Wechsel](../../produkt/Packages/Tests/TaskEngineTests/FallwechselTests.swift) prüfen auch ältere Startschritte, einen Profilwechsel, die 24-Stunden-Grenze und ungültige Reihenfolgen. Das Gerät muss für die Tests der Oberfläche noch separat geprüft werden.

Der [getrennte Durchlauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52441575801/job/162225655793) vergleicht die sechs Felder beider Fassungen mit dem Stationsbestand. Alle 1’304 Fragen, alle 1’304 Hinweise und alle 1’304 Begründungen unterscheiden sich je Textart nach Angleichung von Gross- und Kleinschreibung. Dieselben Texte stehen nicht wortgleich in den neun geprüften Feldern der zugehörigen Ausgangsstationen. Die [Prüfung der Paare](../../steuerung/werkzeuge/lernreise/stationsabgleich/fallwechsel.py) verwirft je Station fünf Änderungen an der Zuordnung oder am Wortlaut und drei Vertauschungen in der Tabelle sowie drei fehlerhafte Gesamtlisten. Das ergibt 5’219 Gegenproben. Dabei wird keine neue Unterrichtsleistung gemessen.

Die [Apple-Diagnose](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52441807732) und die [Prüfrunden für das iPad](geraetecheck.md) sind gesondert zu beurteilen. Für die [Abnahme](abnahme.md) fehlen insbesondere eine unabhängige Beurteilung der Kompetenzbezüge, Altersangemessenheit, plausiblen Alternativen und praktischen Tätigkeiten sowie Nachweise zur Zugänglichkeit und zur Verarbeitung bei Apple.
