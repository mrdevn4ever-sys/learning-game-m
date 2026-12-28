# Die 25 Ersatzkarten und 64 Jahresaufträge

[Produkt 9c62e00](https://github.com/mrdevn4ever-sys/learning-game-m/commit/9c62e00584de418a39fae0d0fd03484315e19a24) · [Ergebnis mit allen Kennungen](auftragsabgleich-9c62e00.json) · [Prüflauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52347208076/job/161905271740) · [Abnahme](abnahme.md)

Das Register nennt für jede der 25 früheren Karten genau einen Nachfolger. Alle Nachfolger enthalten je einen begleiteten und einen selbstständigen Teil. Für beide Kantone stimmen die Kennung im Grundregister, der Stufencode und das PDF-Blatt mit der Zuordnung der Karte überein. Die Zuordnung beschreibt die geplante Tätigkeit. Wie selbstständig ein Kind sie tatsächlich bearbeitet und ob es sie beherrscht, bleibt offen.

## Was die 64 Fälle abdecken

Die sechs [BNE-Anwendungen](bne-zusatz-lernziele.json) ergänzen die [58 Kapitelzuordnungen](primarstufe/kapitel.json). Alle 64 haben einen eigenen [Jahresauftrag](../../produkt/inhalte/lernreise/jahresaufgaben-v1.json). Die Zuordnung gilt zunächst für das zugehörige Kapitel. Sie belegt keine vollständige Abdeckung einer Stufe durch den einzelnen Auftrag.

| Profil | 1. Klasse | 2. Klasse | 3. Klasse | 4. Klasse | 5. Klasse | 6. Klasse | Aufträge |
|---|---:|---:|---:|---:|---:|---:|---:|
| Luzern | 10 | 9 | 10 | 10 | 12 | 11 | 62 |
| Bern deutschsprachig | 10 | 9 | 10 | 10 | 12 | 11 | 62 |

Pro Kanton sind 60 Kombinationen aus Fach und Klasse vertreten. Die Mathematik enthält in Klasse 1 und 5 jeweils zwei Aufträge. 60 Aufträge verwenden beide Profile. Die je zwei übrigen betreffen Englisch in Klasse 3 und 4 in Luzern sowie Französisch in Klasse 3 und 4 in Bern. Die Summe von 124 Zuordnungen zählt deshalb dieselben Texte zum Teil doppelt.

Im [Jahresauftrag «Die Karte mit der Papiereule»](../../produkt/inhalte/lernreise/jahresaufgaben-v1.json) vergleicht das Kind eine feste Leihmappe und eine dünne Hülle zum Wegwerfen. Es begründet seine Wahl für den vollen Schulrucksack und überdenkt sie beim kurzen Weg zum Nachbartisch. Der Vergleich von Papiertüte und Mehrwegdose beim Transport eines Apfels gehört zur [anderen Aufgabe zum selben Thema](../../produkt/Packages/Sources/TaskEngine/Transferaufgabe.swift). Für den Jahresauftrag ist in beiden Profilen das BNE-Thema belegt. Er hat keinen eigenen Stufencode. Für die anderen 61 Angebote je Profil lässt sich jeweils ein Stufenbezug im [Luzerner](stufen-LU.tsv) oder [Berner Register](stufen-BE.tsv) finden. Fünf davon kommen über die BNE-Zusatztabelle.

## Nachprüfen

Der [Prüfer](../../steuerung/werkzeuge/lernreise/auftragsbezug.py) liest die sechs Eingaben direkt aus dem Git-Commit. Gegenüber dem [ursprünglichen Abgleich](auftragsabgleich-b23fde2.json) sind fünf der sechs Git-Kennungen gleich geblieben. Die Datei der Jahresaufträge hat sich geändert. In zehn Aufträgen wurden elf Textfelder präzisiert. Alle 64 Bezüge, Titel, Kontrollfragen, Antwortoptionen und Lösungsschlüssel stimmen mit dem [vorherigen Stand](auftragsabgleich-13b8aa2.json) überein. Geprüft werden unter anderem die 64 Kennungen, Titel, Pflichttexte, unterscheidbare Antworten und ein gültiger Lösungsindex. Das Verfahren bewertet die inhaltliche Richtigkeit einer Antwort nicht.

Die [acht Tests](../../steuerung/werkzeuge/lernreise/test_auftragsbezug.py) prüfen eine vollständige Eingabe und sieben absichtlich veränderte Eingaben. Sie erkennen ein doppeltes Kapitel, einen fehlenden Selbstversuch, ein falsches Quellenblatt, vertauschte Sprachprofile, eine unberechtigte Stufenzuordnung, einen ungültigen Lösungsindex und einen leeren Vergleichstext für die zweite Anwendung.

Für die Wiederholung zeigt die Umgebungsvariable `CHNOBEL_AUFTRAG` auf einen sauberen Git-Checkout von `9c62e00`. Das aktuelle Arbeitsverzeichnis enthält die Werkzeuge aus [c2ed253](https://github.com/mrdevn4ever-sys/learning-game-m/commit/c2ed25335ab9c800047c5ca4acc3b83c60f04e9c) und den erzeugten Prüfbericht.

```bash
set -euo pipefail
export CHNOBEL_AUFTRAG
test "$(git -C "$CHNOBEL_AUFTRAG" rev-parse HEAD)" = "9c62e00584de418a39fae0d0fd03484315e19a24"
python -B steuerung/werkzeuge/lernreise/auftragsbezug.py "$CHNOBEL_AUFTRAG" |
  python -m json.tool --no-ensure-ascii --indent 2 |
  diff -u docs/lehrplan/auftragsabgleich-9c62e00.json -
python -B steuerung/werkzeuge/lernreise/test_auftragsbezug.py -v
```
