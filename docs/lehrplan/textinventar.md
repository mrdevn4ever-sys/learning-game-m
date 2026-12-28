# Welche Lerntexte gehören zu diesem Stand?

[Quellstand 02cf1e1](https://github.com/mrdevn4ever-sys/learning-game-m/commit/02cf1e13a70e16a7919afd994b459e879ea9e05a) · [Ergebnis je Datei](textinventar-02cf1e1.json) · [Prüflauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52266977172/job/161634278473) · [Abnahme](abnahme.md)

Für das Kind ist entscheidend, ob die Aufgabe, die Hilfe und die Auflösung zusammenpassen. Der Vergleich erfasst die Zuordnung in den Quelldateien. Beispielsweise kann «grün» in zwei Aufgaben richtig sein. Wenn eine der Aufgaben fehlt, genügt das Vorkommen des Wortes in der anderen Aufgabe nicht. Der Eintragsvergleich prüft deshalb alle Felder zusammen.

## Befund

Die 85 JSON-Dateien unter [lernreise](../../produkt/inhalte/lernreise) enthalten 55’803 nichtleere Textwerte. Gezählt wird jede Stelle, auch bei Wiederholungen. Enthalten sind interne Kennungen, Verweise, Prüfsummen und redaktionelle Hinweise. Daraus lässt sich die Zahl der Ansichten oder Aufgaben für ein Kind nicht ableiten.

| Abgleich | Dateien | Textstellen | Was geprüft wurde |
|---|---:|---:|---|
| Ganzes Dokument | 27 | 21’506 | Gleiche JSON-Struktur einschliesslich aller Werte in jeweils einem Swift-Block. Die Reihenfolge im Objekt ist unerheblich, die Reihenfolge im Array zählt. |
| Einzelne Einträge | 46 | 28’896 | 1’456 vollständige Datensätze mit je einer eindeutigen Fundstelle. Bei Forscherfällen und Sprachmittlung zählt der Inhalt von «familien». Die beiden Angaben zu Sprache und Rechten pro Datei bleiben separat. |
| Jahresaufträge | 1 | 832 | 64 Datensätze verglichen. Die zusätzlich erzeugten Felder «fach» und «stufe» sind bei diesem Vergleich ausgenommen. |
| Auswahlkarten | 1 | 2’203 | 168 Karten anhand von Kennung, Fach, Klasse, Frage, geordneten Antworten, Lösungsindex, Tipp und Begründung geprüft. Der als Lösung benannte Text muss dem Eintrag am Index entsprechen. |
| Mathematik | 1 | 138 | Git-Inhalt von Generator und Leitfall mit den beiden im Katalog hinterlegten Prüfsummen verglichen. |
| Quellenverzeichnisse | 9 | 2’228 | Fundstellen und Versionen erfasst. Keine Prüfung, ob eine externe Publikation eine Aussage inhaltlich trägt. |

52’812 Textwerte kommen wortgleich in mindestens einem der als JSON lesbaren Swift-Blöcke vor. Dieses schwächere Merkmal ist nur eine Suchhilfe. Unter den übrigen Werten sind auch Quellenangaben und Texte aus direkt in Swift formulierten Karten. Eine fehlende Übereinstimmung ist für sich allein kein Beleg für eine fehlende Lektion.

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
stand=02cf1e13a70e16a7919afd994b459e879ea9e05a
zeit=2026-12-28T09:32:27.954Z
python3 -B -m unittest discover -s produkt/werkzeuge/lernreise -p test_textinventar.py -v
python3 -B produkt/werkzeuge/lernreise/textinventar.py "$stand" "$zeit"
python3 -B produkt/werkzeuge/lernreise/textinventar.py "$stand" "$zeit" --zeilen | sha256sum
```

Das [Werkzeug](../../produkt/werkzeuge/lernreise/textinventar.py) liest die Git-Objekte des angegebenen Commits. Die [sieben Gegenproben](../../produkt/werkzeuge/lernreise/test_textinventar.py) verwenden die Dateien des ausgecheckten Stands. Die Ausgabe mit den einzelnen Zeilen ergab in einem zweiten Durchgang dieselbe Prüfsumme wie die zusammenfassende Auswertung. SHA-256 der Zeilen ist `4b34457383d612eab001b7b656678dc5e346e1e18e18b561ed224e8bc69023aa`.

## Grenzen

- Jede Zeile beginnt fachlich offen gemäss [Belegstatus v1](../../produkt/vertraege/v1/belegstatus.schema.json). Der Bezeichner besteht aus Dateipfad, dem Trennzeichen # und einem JSON Pointer. Schlüssel werden sortiert, Arraypositionen zählen ab null. Der interne Prüfer prüft nur die verwendeten Felder und den offenen Zweig.
- Das Werkzeug liest mehrzeilige, zugewiesene Swift-Rohstrings mit einem einzelnen Doppelkreuz im Paket TaskEngine. Es berücksichtigt Zeilenkommentare, parst aber weder die vollständige Swift-Syntax noch bedingte Übersetzung oder mehrzeilige Kommentare. Die Kartenprüfung ist auf die Schreibweise von ReiseKarten beschränkt.
- Die Erhebung enthält keine persönlichen Eingaben. Dynamisch zusammengesetzte Texte, Übersetzungen ausserhalb des Katalogs, Reihenfolge der Bedienung, Bildschirmausgabe, Stimme und Export erfordern eigene Prüfungen. Die Übereinstimmung mit einer Quelle und die fachliche Richtigkeit bleiben für die einzelnen Aussagen zu belegen.
