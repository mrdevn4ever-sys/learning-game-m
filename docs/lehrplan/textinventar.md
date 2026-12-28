# Welche Lerntexte gehören zu diesem Stand?

[Quellstand dd13600](https://github.com/mrdevn4ever-sys/learning-game-m/commit/dd1360094c89384c1154df93cdba7d30f272fa5e) · [Ergebnis je Datei](textinventar-dd13600.json) · [Prüflauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52403669084/job/162098213023) · [Abnahme](abnahme.md)

Für das Kind ist entscheidend, ob die Aufgabe, die Hilfe und die Auflösung zusammenpassen. Der Vergleich erfasst die Zuordnung in den Quelldateien. Beispielsweise kann «grün» in zwei Aufgaben richtig sein. Wenn eine der Aufgaben fehlt, genügt das Vorkommen des Wortes in der anderen Aufgabe nicht. Der Eintragsvergleich prüft deshalb alle Felder zusammen.

## Befund

Die 101 JSON-Dateien unter [lernreise](../../produkt/inhalte/lernreise) enthalten 65’224 nichtleere Textwerte. Gezählt wird jede Stelle, auch bei Wiederholungen. Enthalten sind interne Kennungen, Verweise, Prüfsummen und redaktionelle Hinweise. Daraus lässt sich die Zahl der Ansichten oder Aufgaben für ein Kind nicht ableiten.

| Abgleich | Dateien | Textstellen | Was geprüft wurde |
|---|---:|---:|---|
| Ganzes Dokument | 43 | 30’927 | Gleiche JSON-Struktur einschliesslich aller Werte in jeweils einem Swift-Block. Die Reihenfolge im Objekt ist unerheblich, die Reihenfolge im Array zählt. |
| Einzelne Einträge | 46 | 28’896 | 1’456 vollständige Datensätze mit je einer eindeutigen Fundstelle. Bei Forscherfällen und Sprachmittlung zählt der Inhalt von «familien». Die beiden Angaben zu Sprache und Rechten pro Datei bleiben separat. |
| Jahresaufträge | 1 | 832 | 64 Datensätze verglichen. Die zusätzlich erzeugten Felder «fach» und «stufe» sind bei diesem Vergleich ausgenommen. |
| Auswahlkarten | 1 | 2’203 | 168 Karten anhand von Kennung, Fach, Klasse, Frage, geordneten Antworten, Lösungsindex, Tipp und Begründung geprüft. Der als Lösung benannte Text muss dem Eintrag am Index entsprechen. |
| Mathematik | 1 | 138 | Git-Inhalt von Generator und Leitfall mit den beiden im Katalog hinterlegten Prüfsummen verglichen. |
| Quellenverzeichnisse | 9 | 2’228 | Fundstellen und Versionen erfasst. Keine Prüfung, ob eine externe Publikation eine Aussage inhaltlich trägt. |

62’233 Textwerte kommen wortgleich in mindestens einem der als JSON lesbaren Swift-Blöcke vor. Dieses schwächere Merkmal ist nur eine Suchhilfe. Unter den übrigen Werten sind auch Quellenangaben und Texte aus direkt in Swift formulierten Karten. Eine fehlende Übereinstimmung ist für sich allein kein Beleg für eine fehlende Lektion.

### Zwei veraltete Bindungen im Mathematikregister

Die [erste strenge Prüfung](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52266188173/job/161631689642) brach beim Generator ab. Der [Abgleich der Vorgeschichte](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52266418724/job/161632470692) ordnete die zwei gespeicherten Prüfsummen früheren Fassungen des [Generators](https://github.com/mrdevn4ever-sys/learning-game-m/commit/ecfb7df0686fa2e35da103194a0dbc1431ce3a02) und des [Leitfalls](https://github.com/mrdevn4ever-sys/learning-game-m/commit/e7950e725f6187a019598a705a3b64635e595919) zu.

Der [Generator](../../produkt/Packages/Sources/TaskEngine/ReiseMathe.swift) bündelt inzwischen die Auswahl für neue Runden und die Verweise aufs Lernmaterial. Rabatt bleibt früheren Runden vorbehalten. Uhr, Umfang, Fläche, Anteil und Ausgleich sind ab Klasse 5 vorgesehen. Beim [Leitfall 8 + 7](../../produkt/Packages/Sources/TaskEngine/TaskEngine.swift) wird genauer unterschieden, wer ein Plättchen bewegt hat. Eine Rücknahme und ein neuer Zug an den Ausgangsort haben unterschiedliche Bedeutungen. Das [Register](../../produkt/inhalte/lernreise/mathe-v1.json) verweist jetzt auf die verglichenen Quellfassungen. Die Abrufdaten der kantonalen Quellen bleiben unverändert. Diese Korrektur enthält keine Änderung an den beiden Swift-Dateien.

### Abgleich für Klasse 1 bis 6

Der Vergleich der Auswahl in «familien» mit den Klassen aller zugehörigen Teilbezüge ergibt 52 Kombinationen. Nach Anwendung von «zugelassen» stimmen alle 42 verbleibenden Kombinationen mit «reguläreKlassen» überein. Die Tabelle bildet die internen Bezeichnungen der 16 Familien ab. Die Klassenzuordnung ist eine Empfehlung der App.

| Familie | Neue Runden | Zusätzlich bei älteren Runden |
|---|---|---|
| summe | 1, 2, 3, 4 | – |
| differenz | 1, 2, 3, 4 | – |
| ergänzen | 1, 2, 3 | – |
| doppelt | 1, 2 | – |
| enten | 1 | – |
| reihen | 2, 3, 4, 5, 6 | – |
| teilen | 2, 3, 4, 5, 6 | – |
| uhr | 5, 6 | 2, 3, 4 |
| geld | 3, 4, 5, 6 | – |
| umfang | 5, 6 | 3, 4 |
| anteil | 5, 6 | 3, 4 |
| fläche | 5, 6 | 4 |
| ausgleich | 5, 6 | 4 |
| preise | 5, 6 | – |
| mittelwert | 5, 6 | – |
| rabatt | – | 6 |

## Wiederholen

Aus einem Git-Arbeitsverzeichnis mit dem angegebenen Commit. Für eine identische Ausgabe den gespeicherten Zeitpunkt der Erhebung verwenden.

```bash
stand=dd1360094c89384c1154df93cdba7d30f272fa5e
zeit=2026-12-28T23:04:17Z
python3 -B -m unittest discover -s produkt/werkzeuge/lernreise -p test_textinventar.py -v
python3 -B produkt/werkzeuge/lernreise/textinventar.py "$stand" "$zeit"
python3 -B produkt/werkzeuge/lernreise/textinventar.py "$stand" "$zeit" --zeilen | sha256sum
```

Das [Werkzeug](../../produkt/werkzeuge/lernreise/textinventar.py) liest die Git-Objekte des angegebenen Commits. Die [sieben Gegenproben](../../produkt/werkzeuge/lernreise/test_textinventar.py) verwenden die Dateien des ausgecheckten Stands. Mit dem letzten Befehl lässt sich die Prüfsumme der Zusammenfassung kontrollieren. Der Lauf protokollierte für die Zeilen den SHA-256-Wert `88170854eb58de875508312cac7747886ff3cfb0c1b751d1ee56bcf4cd5d62af`.

## Texte im Swift-Code

Der [separate Durchlauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52404931816/job/162102420101) erfasst auch Meldungen direkt im Code sowie die Bezeichnungen der Bedienelemente. Der [Nachweis je Datei](swifttexte-dd13600.json) enthält den Git-Eintrag, die Anzahl und eine Prüfsumme für die offenen Einträge. Auch die 11 Dateien ohne Zeichenkette sind enthalten.

| Fundort | Dateien | Zeichenketten |
|---|---:|---:|
| App unter Chnobel | 70 | 7’459 |
| Pakete unter Sources | 257 | 15’887 |
| Zusammen | 327 | 23’346 |

Das [Werkzeug](../../steuerung/werkzeuge/lernreise/swifttexte/swifttexte.py) liest den Syntaxbaum und behält die genaue Schreibweise einschliesslich Platzhaltern bei. Erfasst sind 23’199 einzeilige, 16 mehrzeilige und 131 Swift-Rohstrings. Die Zeile und die Spalte in UTF-8-Bytes beginnen bei eins. Die beiden folgenden Zahlen bezeichnen Beginn und Ende im Quelltext in Bytes, ab null und ohne das Ende. Bei einer Einfügung können zusätzliche Zeichenketten im inneren Ausdruck stehen. Jede bekommt eine eigene Position.

In der [Wortkartenansicht](../../produkt/App/Chnobel/Views/WortkartenView.swift) gibt es 307 solche Stellen. Dazu gehören die Aufschrift «In einem neuen Satz üben» und die technische Kennung «nachversuch-luecke». Die [248 Sätze](../../produkt/Packages/Sources/TaskEngine/Lueckentexte.swift) stehen dagegen zusammen in einem einzigen Rohstring. Auch die [248 Wortvergleiche](wortvergleich.md) sind gemeinsam in einem Rohstring erfasst. Die 23’346 Stellen und die 65’224 Katalogfelder überschneiden sich. Sie lassen sich nicht zu einer Anzahl verschiedener Texte addieren.

Die [sieben Gegenproben](../../steuerung/werkzeuge/lernreise/swifttexte/test_swifttexte.py) prüfen Wiederholungen, Kommentare, Rohstrings, Einfügungen, unvollständige Eingaben und die Zuordnung zum echten Wortkartenquelltext. Leerstrings und technische Werte bleiben enthalten. Der Quellvergleich belegt weder die Verwendung zur Laufzeit noch die sprachliche Qualität. Die Meldungen aus einer konkreten Kombination von Eingaben, Gerät, Einstellungen und Sprachfassung bleiben zu prüfen.

### Einträge nachlesen

In einem Checkout mit beiden Commits und einer Python-3.14-Umgebung mit den gebundenen Abhängigkeiten aus dem Produkt. Die beiden Quellstände lassen sich getrennt lesen. Die Zusammenfassung und die erneute Ausgabe aller Zeilen ergaben dieselbe SHA-256-Prüfsumme `7c3c2ef5b3875cf6eb1a7984f41ebb2a251978144e529020cc365dec19187ca2`. Der Zeitbezug der Einträge ist die Commitzeit des Produkts.

```bash
set -euo pipefail
stand=dd1360094c89384c1154df93cdba7d30f272fa5e
werkzeug=7cfe0336e97eaf79b4d319aa6a8c46f601e6f728
root="$(git rev-parse --show-toplevel)"
ordner="$(mktemp -d)"
git -C "$root" worktree add --detach "$ordner/app" "$stand"
git -C "$root" worktree add --detach "$ordner/quelle" "$werkzeug"
(
  cd "$ordner/app"
  export PYTHONPATH="$PWD" PYTHONDONTWRITEBYTECODE=1
  t="$ordner/quelle/steuerung/werkzeuge/lernreise/swifttexte"
  python3.14 -B -m unittest discover -s "$t" -v
  python3.14 -B "$t/swifttexte.py" "$stand" --zeilen | sha256sum
  python3.14 -B "$t/swifttexte.py" "$stand" --zeilen --datei produkt/App/Chnobel/Views/WortkartenView.swift
)
git -C "$root" worktree remove "$ordner/app"
git -C "$root" worktree remove "$ordner/quelle"
rmdir "$ordner"
```

## Grenzen des Katalogabgleichs

- Jede Zeile beginnt fachlich offen gemäss [Belegstatus v1](../../produkt/vertraege/v1/belegstatus.schema.json). Der Bezeichner besteht aus Dateipfad, dem Trennzeichen # und einem JSON Pointer. Schlüssel werden sortiert, Arraypositionen zählen ab null. Der interne Prüfer prüft nur die verwendeten Felder und den offenen Zweig.
- Das Werkzeug liest mehrzeilige, zugewiesene Swift-Rohstrings mit einem einzelnen Doppelkreuz im Paket TaskEngine. Es berücksichtigt Zeilenkommentare, parst aber weder die vollständige Swift-Syntax noch bedingte Übersetzung oder mehrzeilige Kommentare. Die Kartenprüfung ist auf die Schreibweise von ReiseKarten beschränkt.
- Die Erhebung enthält keine persönlichen Eingaben. Dynamisch zusammengesetzte Texte, Übersetzungen ausserhalb des Katalogs, Reihenfolge der Bedienung, Bildschirmausgabe, Stimme und Export erfordern eigene Prüfungen. Die Übereinstimmung mit einer Quelle und die fachliche Richtigkeit bleiben für die einzelnen Aussagen zu belegen.
