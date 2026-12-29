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

## Zusätzlicher Vergleich für den iPad-Gerätebuild

Ab [2f419ac](https://github.com/mrdevn4ever-sys/learning-game-m/commit/2f419ac99bf06232ad1492ab36e2a8d35fc1845a) gibt es drei einzeln gebundene Werkzeugänderungen. Sie betreffen die Vorgaben im Projektgenerator, die statische Prüfung des Release-Ziels und acht neue Tests. Der bisherige Vergleich bleibt für die früheren Quellen erhalten. Der zusätzliche Prüfer verlangt die genauen neuen Werkzeugbytes, die bisherigen 104 Testidentitäten und alle acht neuen Fälle. Er bricht bei einer Abweichung ab.

Aus dem Stamm des Repositorys mit der vollständigen Git-Historie und Python 3.14 samt den Abhängigkeiten aus `produkt/werkzeuge/ci/phase0-requirements.txt` ausführen. Das temporäre Verzeichnis muss über einen direkten, nicht verlinkten Pfad erreichbar sein. Die historischen Proben lehnen bewusst Pfade mit Umleitung ab. In der Bash kann beispielsweise `export TMPDIR="$(cd "${TMPDIR:-/tmp}" && pwd -P)"` den physischen Pfad wählen.

```sh
python -I -B steuerung/werkzeuge/lernreise/quellen/test_release_pruefen.py
python -I -B steuerung/werkzeuge/lernreise/quellen/release_pruefen.py 2f419ac99bf06232ad1492ab36e2a8d35fc1845a
```

Der separate Abgleich der 112 Fälle ändert weder die historische Registry mit 102 IDs noch die externe Bindung. Die Angaben zu `phase0CI` und `native` beziehen sich nur auf die Arbeit dieses Skripts. Der [Prüfbericht](../../../../docs/lernreise.md) nennt die gesonderten Läufe.

## Zusätzlicher Erhaltungsabgleich

[erhaltung.py](erhaltung.py) vergleicht die sechs alten Teilbäume, den vollständigen historischen Payload, die zehn damals benannten Änderungspfade und die Testdefinitionen von Phase 0 über den Heftstand bis zum angegebenen Commit. Es liest die bestehenden Vorgaben. Keine alten Pins werden erzeugt oder ersetzt. Das Ergebnis beschreibt, welche Dateien und Testdefinitionen erhalten blieben und welche Unterschiede die Integrationsprüfung weiterhin sperren.

Mit vollständiger Historie und installiertem Swift-Grammatikparser vom Projektstamm aus ausführen. Die beiden Variablen stehen für den zu prüfenden Produktcommit und den vorab festgehaltenen SHA-256-Wert des kanonischen Testinventars.

```sh
python -I -B steuerung/werkzeuge/lernreise/quellen/test_erhaltung.py
python -I -B steuerung/werkzeuge/lernreise/quellen/erhaltung.py "$PRODUKT_COMMIT" --inventar "$INVENTAR_SHA256"
```

Der Modus mit `--export` liest vollständige Git-Baumexporte und prüft die für den Vergleich benötigten Blobinhalte. Er weist die Abstammung und Zuordnung der Commits zu Bäumen nicht unabhängig nach. Die zusätzlichen Gegenproben verwerfen unter anderem veränderte alte Definitionen, umbenannte Dateien, unvollständige Bäume und inkonsistente Werkzeugbindungen. Keine Variante führt die historischen Pflichtläufe oder die Geräteprüfung aus.

## Bereichsvergleich im vollständigen Git-Repository

[Anleitung und Grenzen](../../../../docs/lehrplan/spannen.md) · [Stand 5309ad1](../../../../docs/lehrplan/spannen-5309ad1.json)

Das zusätzliche Werkzeug spannen.py prüft die Erhaltung vor der Berechnung. Es liest nur vollständige, zu einem Git-Commit gehörende Quellen und benötigt dieselbe Python-Umgebung wie erhaltung.py. Die Schalter --details und --vergleichen erlauben den lokalen Vergleich der Einzelbereiche. Das Kurzformat enthält Prüfsummen und Zählungen. Eine externe Bestätigung lässt sich daraus nicht ableiten.

## Kontrollierte Revisionsdatei und Pfadnamen

Die festgelegte Fassung der Revisionsdatei aus [b8580c2](https://github.com/mrdevn4ever-sys/learning-game-m/blob/b8580c2ef33e2ca7a06c4d4c6a660e9856f7aed2/produkt/werkzeuge/ci/phase0-source-revision-01.json) umfasst 274’071 Bytes. Vor dem Lesen wird die gesamte Datei mit SHA-256 `99648172a3d69854356181f3e4ffdc1d4ad764fd7d92909badd460675464ec28` abgeglichen. Die Bindung gilt für beide Vergleichsprogramme und die Erhaltungsprüfung einschliesslich des Exportwegs. Sie belegt keine Herkunft eines fremden Exports.

Der Git-Vergleich weist auch unterschiedliche Schreibweisen gemeinsamer Ordner und die doppelte Belegung als Datei und Verzeichnis ab. Die [Tests](test_release_pruefen.py) verändern fünf Felder einzeln, prüfen die Startliste getrennt von erfolgreich gemeldeten Fällen und vergleichen beide Mengen geänderter Pfade mit Git ohne Umbenennungserkennung. Im [Durchlauf für abc89d4](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52476887306/job/162341686054) bestanden die zehn Prüfungen des ersten Vergleichs, die 16 des zweiten und die acht zur Erhaltung. Anschliessend schlugen drei der 554 historischen Pflichtprüfungen fehl. Die Vorgaben zur Freigabe bleiben unverändert.
