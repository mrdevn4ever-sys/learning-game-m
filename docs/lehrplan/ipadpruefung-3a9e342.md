# iPad und Textbelege für die Fortsetzung nach einer Pause

[App 3a9e342](https://github.com/mrdevn4ever-sys/learning-game-m/commit/3a9e3426ba2f4af3a03652ac4696834cf18fb9dc) · [Prüfplan de3ff47](https://github.com/mrdevn4ever-sys/learning-game-m/commit/de3ff47057ba20a40df0300e2f5216a49d2d6e74) · [Simulatorprüfung 6f55b17](https://github.com/mrdevn4ever-sys/learning-game-m/commit/6f55b171c9f84064076873bd0ccea0be0baaef5d)

[Sprachaufgaben](sprachpause-3a9e342.md) · [Aufteilung und Prüfsummen](ipadpruefung-3a9e342.json) · [Abnahmekriterien](abnahme.md)

## Zwischenstand der Intel-Prüfung um 17.00 Uhr UTC

Der Simulatorbuild gelang. Beim Schritt mit neun Bedienproben meldete GitHub einen Fehler. Die Release-Einstellungen bestanden. Am 30. Dezember um 17.00 Uhr UTC war der unsignierte Gerätebuild weiterhin als laufend verzeichnet. Die Einzelbefunde waren noch nicht abrufbar. [Zuordnung der neun Bedienproben](fragetipp-ff83c02.md#ipad-und-abnahme) · [GitHub-Auftrag](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52764742965/job/163314184757)

## Was die Zeitmessung belegt

Die [lokale Auswertung](../../steuerung/werkzeuge/lernreise/sammelprobe/iPad.md#zeit-und-prüfergebnis-getrennt-auswerten) trennt einen Zeitabbruch von einem erst nach Ablauf der Frist erfolgreichen Vergleich. Sie arbeitet ausschliesslich mit dem Protokoll. Am 30. Dezember 2026 wurden die Zeitmessung aus dem Workflow und die zugehörigen Prüfwerkzeuge mit nachgebildeten Antworten der externen Programme lokal verbunden. Für jede der neun Positionen wurden vier Fälle durchgespielt. Ein vollständiges Ergebnis bei genau 600 Sekunden zählt, bei 600,001 Sekunden bleibt der Fall rot. Abbruch und ein unbestätigtes Ergebnis wurden getrennt erfasst. Alle 36 Zuordnungen stimmten. Das ist eine Kontrolle der Auswertung. Sie ersetzt keinen Test auf dem iPad.

## Was wurde auf dem Mac geprüft?

Stand am 30. Dezember 2026 um 14:05:22 UTC. Der [Intel-Mac](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52764742965/job/163314184757) hat den Auftrag übernommen. Die Prüfungen der Quellen, der Werkzeuge und des Inventars einschliesslich Xcode waren erfolgreich. Der Simulator und das Testprojekt werden vorbereitet. Die neun Einstiege sind noch nicht gestartet. Für den unsignierten Gerätebuild liegt noch kein abschliessender Befund vor.

Der [frühere Intel-Auftrag](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52683928229) scheiterte beim Kompilieren der Sprachansicht. Die Funktion zum Eintragen eines Ergebnisses ist in 3a9e342 an den Main Actor gebunden. Vor diesem neuen Auftrag gab es zu diesem Produkt keinen iPad-Auftrag, keine offenen Läufe und keinen früheren Versuch auf dem Zielzweig. Das Projekt und der Prüfplan sind im [Intel-Ablauf](../../steuerung/werkzeuge/lernreise/ipadfolgen/vorlagen/geraet-3a9e342.yml) fest vorgegeben.

Die Intel-Prüfung ist von der vollständigen Reihe auf Apple Silicon getrennt. Der [letzte Zuteilungsabbruch](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52741800395) für macos-26 ist durch einen Intel-Start nicht behoben. Die [Startbedingung](../../steuerung/werkzeuge/lernreise/sammelprobe/iPad.md) bleibt bestehen. Die 54 SwiftData- und 264 Bedienfälle müssen auf dem vollständigen Stand geprüft werden. Die neun einzelnen Einstiege können diese Prüfung nicht ersetzen.

## Wie ein fremdes Ergebnis erkannt wird

Vor der Korrektur konnte ein synthetisches Ergebnis trotz einer fremden Gerätekennung und einer kurzen Fallkennung unter einem falschen Testbündel bestehen. Auch eine Warnung nur in der Zusammenfassung blieb unentdeckt. Die [neue Prüfung](../../steuerung/werkzeuge/lernreise/betrieb/README.md) vergleicht deshalb Gerät, Testbündel, Klasse, Methode und Warnungen. Die Gerätekennung bleibt auf dem Runner.

Der Intel-Auftrag wurde bereits mit de3ff47 gestartet. Ein Erfolg dort würde keinen Nachweis mit der strengeren Zuordnung liefern. Die drei noch nicht gestarteten Vorlagen verwenden 6f55b17. Für diese Änderung wurde kein Auftrag wiederholt.

## Lokale Prüfungen

| Gegenstand | Ergebnis |
| --- | --- |
| Einzeltests im Simulator | 600 Varianten der Zuordnung für fünf Testkennungen, einschliesslich gültiger und widersprüchlicher Angaben |
| Bild- und Einstiegsproben | Fünf Fehlerarten an allen 25 und neun Positionen. Alle 125 und 45 veränderten Durchläufe scheiterten wie erwartet. Die weiteren Fälle blieben einzeln auswertbar. |
| [Prüfplan](../../steuerung/werkzeuge/lernreise/ipadfolgen/plan.py) | 133 lokale Tests bestanden. Die elf Gruppen enthalten jede Identität genau einmal, je 24 Bedienfälle und insgesamt 54 Speicherfälle. |
| [Ablauf und Vorlagen](../../steuerung/werkzeuge/lernreise/sammelprobe/README.md) | 94 Tests bestanden. Die Shell-Syntax aller vier Vorlagen und der 59 Befehlsblöcke im gemeinsamen Ablauf wurde geprüft. |
| [Berichtstexte](berichtstexte-3a9e342.json) | 34 Tests bestanden. Das Protokoll der 2’416 Pakettests wurde für denselben Stand kontrolliert. |

Die lokalen Python-Tests des Prüfplans verwendeten getrennte, auf die benötigten Dateien beschränkte Git-Arbeitskopien von App und Werkzeug. Die Kennungen der Dateien und der vollständigen Bäume wurden abgeglichen. Anstelle einer neuen Swift-Erfassung wurde das bereits vorliegende Inventar mit dem SHA-256-Wert aus dem Paketlauf eingelesen. Die Zeit- und Fehlerwerte der Aufteilung stammen aus älteren Prüfungen. Sie dienen der Verteilung. Die lokalen Tests verwenden simulierte Xcode-Antworten.

## Berichtstexte im Zusammenhang

Wenn ein Kind Tipp und Beispiel schliesst, darf die nächste Aufforderung nicht mehr zum Zudecken einer noch sichtbaren Hilfe auffordern. Wenn es erst nach der ersten Abgabe eine Formhilfe ansieht, muss der Bericht die beiden Zeitpunkte unterscheiden. Ein Treffer für das Wort «morgen» gilt nur für den jeweils geprüften Termin.

Der [Prüfer](../../steuerung/werkzeuge/lernreise/berichtstexte/verlauf.py) ordnet 278 bisherige und [28 zusätzliche Stellen](../../steuerung/werkzeuge/lernreise/berichtstexte/fortsetzung.py) dem [Paketlauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52760138021/job/163298529344) zu. Für diese Auswertung wurden die Jobdaten und das vollständige Protokoll erneut eingelesen. Die [Quellbindung](../../steuerung/werkzeuge/lernreise/berichtstexte/stand-3a9e342.json) enthält die 30 geprüften Git-Dateikennungen.

| Zusätzliche Zuordnung | Stellen |
| --- | ---: |
| Formhilfen im freien Heft vor und nach der Abgabe | 7 |
| Vorschlag im Kapitel je nach sichtbarer Hilfe | 8 |
| Hilfen im bestätigten Kapitelbesuch | 3 |
| Erster Sprachvergleich und erneutes Öffnen | 4 |
| Frist nach einer Pause oder Zeitumstellung | 6 |

Der [Index](berichtstexte-3a9e342.json) umfasst 306 Texte und Textteile. Ein einzelner Test kann mehrere Textstellen unter mehreren Bedingungen abdecken. Die 2’356 positiven Zuordnungen sind deshalb keine zusätzlichen Swift-Tests. Von 3’274 Statuszeilen bleiben 918 offen. Das sind die drei möglichen Verwendungen je Stelle auf dem Bildschirm, beim Vorlesen und im PDF. Für die neuen Stellen sind das 84 offene Verwendungen. Die Zuordnung enthält keine Aussage über die fachliche Richtigkeit oder den Lernerfolg. Der Katalog der Lerninhalte wird separat geführt.

## Lokal nachvollziehen

Das Werkzeug mit den [gebundenen Eingaben](https://github.com/mrdevn4ever-sys/learning-game-m/tree/1da8be63f6c7a96c8b0bd3360d30eb64d057ffc5) verwenden. Die identischen Dateien im Entwicklungszweig genügen. Die beiden Umgebungsvariablen müssen auf die JSON-Daten des Jobs 163298529344 und den unveränderten Protokolltext dieses Versuchs zeigen. Ohne diese beiden Optionen bleibt die erneute Prüfung des Protokolls unbestätigt. Die Zusatzoption `--zeilen` liefert die einzelnen Statuszeilen. Ihr SHA-256-Wert steht im Index.

```bash
werk=steuerung/werkzeuge/lernreise/berichtstexte
python3 -IB "$werk/verlauf.py" --stand 3a9e342 --job "$JOB" --protokoll "$PROTOKOLL"
```

34 lokale Prüfungen bestanden. Unter anderem wurden fehlende, doppelte, verspätete und veränderte Belegzeilen sowie fremde Quellstände abgewiesen. Die historischen Vergleiche für 49b8e9a und c67f555 mit ihren jeweiligen Quellen ergaben wieder die ursprünglichen Prüfsummen. Daraus folgt keine Abnahme des aktuellen Stands.
