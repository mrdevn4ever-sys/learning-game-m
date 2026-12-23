# Chnobel – offener Quellenvergleich

Vom Stamm des lokalen Entwicklungsrepositorys aus mit Git, vollständiger Historie und Python 3.14 ausführen. Für die beiden Skripte genügt die Standardbibliothek. Der zweite Aufruf erwartet die volle, kleingeschriebene Commit-ID. Die Skripte können auch ausserhalb des Repositorys liegen.

```sh
python -I -B steuerung/werkzeuge/lernreise/quellen/test_pruefen.py
python -I -B steuerung/werkzeuge/lernreise/quellen/pruefen.py "$(git rev-parse HEAD)"
```

Die Ausgabe auf stdout ist eine lokale Diagnose. Rohdaten bei Bedarf separat und privat ablegen. Keine automatische Integration oder Abnahme. Ein erfolgreicher Prozess bestätigt ausschliesslich, dass der Vergleich und die ergänzenden statischen Tests abgeschlossen sind. Das Werkzeug erteilt keinerlei Berechtigungen.

## Wie sich die Befunde unterscheiden

- Das Quellmanifest bindet die sechs ursprünglichen Bäume des Payloads `fcdfab2` und die unmittelbare zusätzliche Kontrolldatei in `b8580c2`. Zwei Snapshottests scheitern bereits beim ersten abweichenden Baum `produkt/App`. Auch `produkt/Packages` weicht im Lernheft ab.
- Die Verdrahtungsprobe baut einen synthetischen Payload auf der aktuellen Quelle. Über die zehn früher erklärten Pfade hinaus erfasst sie auch Änderungen an Dokumentation und Steuerung. Das Werkzeug zeigt die Differenzen zum historischen Stand und zum Lernheft `4f8bc66` mit Dateimodus, Git-Blob, Länge und SHA-256. Dieser Vergleich ist keine von unabhängiger Seite erstellte Ersatzquellenbindung.
- Das Register `swift-static` bindet fünf Dateien mit 102 Identitäten. Zwei weitere Tests prüfen Icon-Auswahl und Datenschutzmanifest. Der ergänzende Lauf liest die Git-Objekte des angegebenen Commits ohne Arbeitskopie, prüft die unveränderten Testdateien und festen Identitätslisten, führt die 104 Tests in einem temporären Verzeichnis durch und vergleicht alle gestarteten und erfolgreichen IDs. Jede Auslassung sperrt diese Diagnose. Es wird kein Kandidat umgeschrieben. Das historische Register bleibt unverändert.
- Der zusätzliche Lauf setzt den unveränderten Werkzeugbaum `produkt/App/Tools` aus `4f8bc66` voraus. Bei geänderten Werkzeugen müssen die auszuführenden Quellen vorab gesondert geprüft und gebunden werden. Das vorhandene `vergleich.py` ergänzt den Swift-Definitionsvergleich. Für die tatsächliche native Ausführung ist ein eigener Lauf erforderlich.

## Noch erforderliche Freigabeschritte

Gemäss ADR 0010–0012 muss die Prüfgruppe den Umfang künftiger Änderungen vorab bestimmen. Die enge bisherige Ausnahme umfasst die zusätzlichen Lernheftpfade nicht. Die externen Quellen einschliesslich der Änderungsbereiche, der unabhängig gebundene Erhaltungsbeleg und die separate Quittung für den späteren Kandidaten bleiben erforderlich. Ein eigener Hash aus diesem Bericht kann diese Belege nicht ersetzen.

Danach sind die Pflichtläufe am selben eingefrorenen Stand, die native Prüfung einschliesslich der Sprachwarnung, die echte Wiederherstellung, der Fremdreview, der unabhängige Freigabebeleg und der gesonderte interne Apple-Prozess weiterhin offen. Frühere Fehlurteile und Sperren bleiben bestehen.
