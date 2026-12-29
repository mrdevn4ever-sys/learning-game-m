# Welche Teile der Quellen haben sich geändert?

[Stand d21694b](https://github.com/mrdevn4ever-sys/learning-game-m/commit/d21694b43dc2416e5252d224eec330d49b4504c4) · [Basis b8580c2](https://github.com/mrdevn4ever-sys/learning-game-m/commit/b8580c2ef33e2ca7a06c4d4c6a660e9856f7aed2) · [Erhaltungsabgleich](erhaltung-d21694b.json) · [Bereichsindex](spannen-d21694b.json) · [Ausführung](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52502184696/job/162426632773)

Die drei roten Prüfungen der historischen Integration verlangen die früheren Quellen und die damals festgelegte Liste von Änderungen. Für die Begutachtung ist jetzt nachvollziehbar, wo ein bestehender Inhalt geändert wurde und welche Pfade neu sind. Die früheren Ergebnisse und Vorgaben bleiben bestehen.

| Vergleich mit b8580c2 | Bestehende Pfade geändert | Pfade neu | Bereiche in geänderten Bestandsdateien |
|---|---:|---:|---:|
| App | 15 | 72 | 129 |
| Pakete | 2 | 449 | 4 |
| Verträge, beide Referenzordner und Steuerungswerkzeuge unter produkt | 0 | 0 | 0 |
| Ausserhalb der sechs Ordner | 4 | 1’288 | 7 |
| **Gesamt** | **21** | **1’809** | **140** |

In den sechs historischen Ordnern sind 207 der 224 damals vorhandenen Dateien unverändert. Zwei der 224 gehörten bereits zur ersten Revision und waren im ursprünglichen Verzeichnis der 222 Rohdateien noch nicht aufgeführt. Die 17 Änderungen beziehen sich auf die erste Revision. Kein Pfad wurde entfernt. Einschliesslich neuer Dateien ergibt die Prüfung 1’949 Bereiche auf 1’830 Pfaden. Der Anteil unter produkt umfasst 709 Pfade. Ein Pfad kann mehrere Änderungen enthalten.

## So lässt sich der Vergleich wiederholen

Im vollständigen Git-Checkout mit Python 3.14 und den in produkt/werkzeuge/ci/phase0-requirements.txt gebundenen Paketen ausführen. Die Detailausgabe bleibt lokal.

```bash
set -euo pipefail
stand=d21694b43dc2416e5252d224eec330d49b4504c4
ordner=steuerung/werkzeuge/lernreise/quellen
python -I -B "$ordner/test_erhaltung.py"
python -I -B "$ordner/test_spannen.py"
python -I -B "$ordner/spannen.py" "$stand" --vergleichen docs/lehrplan/spannen-d21694b.json
tmp="$(mktemp -d)"
python -I -B "$ordner/spannen.py" "$stand" --details > "$tmp/bereiche.json"
python -I -B "$ordner/spannen.py" "$stand" --details --vergleichen "$tmp/bereiche.json" > /dev/null
```

Das [Werkzeug](../../steuerung/werkzeuge/lernreise/quellen/spannen.py) prüft zunächst den Erhaltungsbericht, die Herkunft, die Git-Bäume und das Inventar. Es vergleicht zwei unabhängig aus Git gelesene Pfadlisten. Die Einträge enthalten Pfad, Ordner, Dateimodus, Objektkennung, Länge, Prüfsummen und eine geordnete Liste von Bereichen. Bei einer neuen Datei ist die Vorgängerseite leer und als fehlend ausgewiesen. Eine vorhandene leere Datei hat eine eigene Kennung.

Die Positionen zählen Bytes ab null. Der Anfang gehört dazu, das Ende liegt direkt dahinter. Die Grenzen können innerhalb eines mehrbyteigen Zeichens liegen. Einfügungen haben auf der alten Seite die Länge null. Bei entfernten Inhalten ist die neue Seite leer. Der Vergleich gruppiert geänderte Zeilen und kürzt gleiche Bytes an den Rändern. Bei Binärinhalten mit Nullbyte betrachtet er die gesamte Datei. Er verspricht keine kleinstmögliche Aufteilung. Die Prüfsummen beziehen sich auf unveränderte Rohbytes oder auf JSON in UTF-8 mit sortierten Schlüsseln ohne zusätzliche Leerzeichen.

Die [13 Bereichstests](../../steuerung/werkzeuge/lernreise/quellen/test_spannen.py) decken unter anderem Zeilenenden, leere Dateien, Mehrbytezeichen, vertauschte Bereiche und doppelte Schlüssel ab. Der Lauf hat zusätzlich bei allen 21 geänderten Dateien je den ersten oder letzten Bereich entfernt und eine Prüfsumme verfälscht. Alle 63 Veränderungen wurden erkannt. Mit den unveränderten Einträgen liessen sich die Dateien in beiden Richtungen wiederherstellen.

## Geltungsgrenze

[Vorheriger Index](spannen-9de93e9.json) und [dessen Prüflauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52442972945/job/162230325815) bleiben auf 9de93e9 bezogen. Die Resultate sind offene Entwicklungsvergleiche. Die externe Bindung jeder erlaubten Änderung und die unabhängige Bestätigung gemäss [ADR 0011](../adr/0011-externe-revisionsbindung.md) fehlen. Die [Geräteprüfung](../adr/0012-geraeteproben-und-lernheft.md), das Zusammenführen und der Upload werden damit nicht freigegeben.
