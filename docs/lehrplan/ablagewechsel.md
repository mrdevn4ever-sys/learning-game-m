# Was passiert mit einem begonnenen Heft beim Update?

[Messwerte](ablagewechsel-1745ed6.json) · [Quellstand vor der Änderung](https://github.com/mrdevn4ever-sys/learning-game-m/commit/c9b592598ed822718c3f5cb14006d948d3906296) · [Aktueller Quellstand](https://github.com/mrdevn4ever-sys/learning-game-m/commit/1745ed62fa5bda15cb2a15aaa77a34c627f2604c) · [Geänderte Aufgaben](fassungen-1745ed6.md)

Der [erste Lauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52610738846/job/162800005025) und die [verschärfte Wiederholung](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52611668559/job/162803207486) betreffen dieselben 10’248 synthetischen Lernstände. Das Vorgängerpaket legte die Dateien an. Das neue Paket öffnete Kopien, führte die Aufgaben fort und las die gespeicherten Antworten über eine neue Speicherinstanz wieder ein. Die früheren Berichte blieben erhalten. Bei 10’248 zusätzlichen falschen Eingaben im Arbeitsspeicher stimmten Frage, Denkanstoss, nächster Schritt und Erklärung mit den aktuellen Druckheften überein.

**Rückkehr zur älteren App** · Sobald ein Ereignis der dritten Fragefassung gespeichert ist, kann das getestete Vorgängerpaket dieses Heft nicht mehr öffnen. Beim Leseversuch blieben die Dateien unverändert. Ein unlesbares Heft kann zu einer anderen Version oder einem anderen Profil gehören. Nicht als Reparatur löschen.

## Welche Fälle wurden geprüft?

Jeder der 1’281 Einträge für Luzern und jeder der 1’281 Einträge für das deutschsprachige Bern wurde viermal geprüft. Die Ausgangsdateien kommen aus zwei Fragefassungen desselben Vorgängerpakets. Für jede Datei gibt es einen eigenen Ordner. Die drei Bildprofile wechseln sich ab. Jedes kommt 3’416-mal vor.

| Fragefassung | Vor dem Wechsel | Fälle | Im neuen Paket |
|---|---|---:|---|
| Erste | Zurück zum Auftrag | 2’562 | Alte Frage wieder öffnen und die unpassende Antwort wählen |
| Erste | Unpassende Antwort bereits gewählt und abgegeben | 2’562 | Früheren Beleg erneut lesen |
| Zweite | Zurück zum Auftrag | 2’562 | Alte Frage wieder öffnen und bei umgekehrter Anordnung die unpassende Antwort wählen |
| Zweite | Unpassende Antwort bei umgekehrter Anordnung abgegeben | 2’562 | Früheren Beleg erneut lesen |

Bei einer Pause berechnet das alte Programm eine Referenz im Arbeitsspeicher, ohne den begonnenen Versuch auf der Platte zu beenden. Der erste Beleg nach dem Update muss der Referenz entsprechen. Die zweite Fassung wird zusätzlich mit dem früheren Druckheft abgeglichen. Für die erste Fassung liefert das Vorgängerpaket den Vergleichstext.

Im nächsten Versuch wird die heutige Frage gestellt. Eine Kopie im Arbeitsspeicher erhält als Eingabe die unpassende gedruckte Antwort. Das Programm kontrolliert, dass die gespeicherte Datei dabei unverändert bleibt. Der Hauptversuch bekommt die passende gedruckte Antwort als eigene Eingabe und wird gespeichert. Nach erneutem Laden müssen beide Belege übereinstimmen. Das alte Programm versucht zuletzt, die fortgesetzte Kopie zu öffnen.

## Was wurde nachgeprüft?

Der [Abgleich](../../steuerung/werkzeuge/lernreise/ablagewechsel/matrix.py) liest Heft und Register getrennt von Swift. Er rekonstruiert alle erwarteten Schritte einschliesslich Klasse, Versuchsnummer, Aufgabenbeginn, Praxisentscheid, Reihenfolge, Wahlplatz, Eingabeart und Zeitpunkt. Der [Dateileser](../../steuerung/werkzeuge/lernreise/ablagewechsel/journal.py) prüft die Originalbytes des Inhalts, ihre Prüfsumme und die Profilkennung. Die Prüfsumme erkennt hier Testabweichungen. Sie ist kein Identitätsnachweis.

In den Messwerten steht `plan` für SHA-256 der Zeilen des Prüfplans einschliesslich Zeilenenden. Für `vorher` und `fortgesetzt` wird in Planreihenfolge jeweils der 32 Byte lange SHA-256-Wert der ganzen Datei in eine weitere SHA-256-Berechnung eingespeist. Die beiden Läufe ergaben dieselben drei Werte. Einzelne Profile oder Antworten sind im Ergebnisverzeichnis nicht enthalten.

## Fenster und Zurücksetzen

Die [Profilprobe](../../steuerung/werkzeuge/lernreise/ablagewechsel/Profilprobe.swift) prüfte bei jedem Lauf 48 Bedingungen in einem temporären Testordner.

| Bereich | Anzahl | Geprüftes Verhalten |
|---|---:|---|
| Fenster | 9 | Bei zwei konkurrierenden Speicherungen gewinnt eine. Die andere überschreibt sie nicht. |
| Zurücksetzen | 10 | Nach einem simulierten Abbruch bleibt der Auftrag gesperrt und kann abgeschlossen werden. |
| Andere Profile | 7 | Hase und Vogel bleiben lesbar und ihre Dateiinhalte unverändert. |
| Veraltete Zugriffe | 7 | Eine alte Sitzung darf auch bei identischer neu erstellter Datei nicht schreiben, löschen oder berichten. |
| Wiederöffnen | 5 | Neue Sitzungen können nach dem Zurücksetzen wieder arbeiten. |
| Unlesbare Daten | 10 | Ein fremdes Profil und eine abgebrochene Datei werden erkannt. Veraltete Zugriffe verändern sie nicht. |

## Reproduktion und Grenzen

Der [Diagnoseablauf](https://github.com/mrdevn4ever-sys/learning-game-m/blob/3829f41887fc8f6968303d4fa71f7c2a4d99048b/.github/workflows/geraeteprobe.yml) verknüpft das alte Paket [c9b5925](https://github.com/mrdevn4ever-sys/learning-game-m/commit/c9b592598ed822718c3f5cb14006d948d3906296), die früheren Hefte [8c43e0d](https://github.com/mrdevn4ever-sys/learning-game-m/commit/8c43e0d6c4cea5ee87773bf19d2b0d06e5b6013c), das aktuelle Paket [1745ed6](https://github.com/mrdevn4ever-sys/learning-game-m/commit/1745ed62fa5bda15cb2a15aaa77a34c627f2604c) und die Werkzeuge [14c6d88](https://github.com/mrdevn4ever-sys/learning-game-m/commit/14c6d883f6521279e6a2ad0bee15a0b2f341d788). Die beiden Swift-Programme wurden getrennt unter Linux gebaut. Der Ablauf verwendet ausschliesslich künstliche Profile, temporäre Dateien und die öffentliche Paketschnittstelle. Er enthält 15 Werkzeugtests, darunter absichtlich fehlende Ereignisse, vertauschte Antworten und veränderte Berichte.

Bewegung, Musik und Gestaltung benutzen den vorgesehenen Auslassschritt. Geprüft sind die anschliessenden Fragen. Die Probe beurteilt weder die praktische Ausführung noch frei erfundene Texte. Der simulierte Abbruch ersetzt keine Prüfung bei Stromverlust. Die Prüfung der tatsächlichen Umstellung auf dem iPad mit SwiftData, Schlüsselbund, Zugriffsrechten und gesperrtem Gerät ist [offen](geraetecheck.md).

### Dateivergleich ohne gespeicherte Profile wiederholen

Das [Lesewerkzeug](../../steuerung/werkzeuge/lernreise/ablagewechsel/nachlesen.py) verwendet dieselben erwarteten Schritte wie die zweite Diagnose. Aus den Druckheften und dem Plan stellt es die erwarteten Dateien im Linux-Format nach. Die 54’928 Schritte vor und die 110’804 Schritte nach dem Weiterarbeiten ergaben exakt die im Swift-Lauf gemessenen Summen. Der Vergleich benötigt keine gespeicherten Profile und löst keinen App-Start aus. Eine unabhängige fachliche Abnahme bleibt offen.

Die Variablen `AKTUELL` und `VORHER` bezeichnen die ausgecheckten Projektordner der [heutigen](https://github.com/mrdevn4ever-sys/learning-game-m/commit/14c6d883f6521279e6a2ad0bee15a0b2f341d788) und [früheren](https://github.com/mrdevn4ever-sys/learning-game-m/commit/8c43e0d6c4cea5ee87773bf19d2b0d06e5b6013c) Druckhefte. Vom Projektordner mit dem Lesewerkzeug aus diesen Aufruf verwenden.

```sh
python3 -B steuerung/werkzeuge/lernreise/ablagewechsel/nachlesen.py \
  "$AKTUELL" "$VORHER" docs/lehrplan/ablagewechsel-1745ed6.json
```
