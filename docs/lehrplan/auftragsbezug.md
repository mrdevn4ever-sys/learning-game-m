# Die 25 Ersatzkarten und 64 Jahresaufträge

[Produkt a47a998](https://github.com/mrdevn4ever-sys/learning-game-m/commit/a47a9982a988928c6bd3ca2143e2d9eaf85d19cd) · [Ergebnis mit allen Kennungen](auftragsabgleich-a47a998.json) · [Prüflauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52312418088/job/161786063086) · [Abnahme](abnahme.md)

Das Register nennt für jede der 25 früheren Karten genau einen Nachfolger. Alle Nachfolger enthalten je einen begleiteten und einen selbstständigen Teil. Für beide Kantone stimmen die Kennung im Grundregister, der Stufencode und das PDF-Blatt mit der Zuordnung der Karte überein. Die Zuordnung beschreibt die geplante Tätigkeit. Wie selbstständig ein Kind sie tatsächlich bearbeitet und ob es sie beherrscht, bleibt offen.

## Was die 64 Fälle abdecken

Die sechs [BNE-Anwendungen](bne-zusatz-lernziele.json) ergänzen die [58 Kapitelzuordnungen](primarstufe/kapitel.json). Alle 64 haben einen eigenen [Jahresauftrag](../../produkt/inhalte/lernreise/jahresaufgaben-v1.json). Die Zuordnung gilt zunächst für das zugehörige Kapitel. Sie belegt keine vollständige Abdeckung einer Stufe durch den einzelnen Auftrag.

| Profil | 1. Klasse | 2. Klasse | 3. Klasse | 4. Klasse | 5. Klasse | 6. Klasse | Aufträge |
|---|---:|---:|---:|---:|---:|---:|---:|
| Luzern | 10 | 9 | 10 | 10 | 12 | 11 | 62 |
| Bern deutschsprachig | 10 | 9 | 10 | 10 | 12 | 11 | 62 |

Pro Kanton sind 60 Kombinationen aus Fach und Klasse vertreten. Die Mathematik enthält in Klasse 1 und 5 jeweils zwei Aufträge. 60 Aufträge verwenden beide Profile. Die je zwei übrigen betreffen Englisch in Klasse 3 und 4 in Luzern sowie Französisch in Klasse 3 und 4 in Bern. Die Summe von 124 Zuordnungen zählt deshalb dieselben Texte zum Teil doppelt.

Bei «Die Karte mit der Papiereule» vergleicht ein Kind eine Papiertüte und eine Mehrwegdose. Für beide Profile ist nur das BNE-Thema belegt. Diese Aufgabe hat keinen Stufencode. Für die anderen 61 Angebote je Profil lässt sich jeweils ein Stufenbezug im [Luzerner](stufen-LU.tsv) oder [Berner Register](stufen-BE.tsv) finden. Fünf davon kommen über die BNE-Zusatztabelle.

## Nachprüfen

Der [Prüfer](../../steuerung/werkzeuge/lernreise/auftragsbezug.py) liest die sechs Eingaben direkt aus dem Git-Commit. Die Git-Kennungen aller sechs Dateien sind gegenüber dem [bisherigen Abgleich](auftragsabgleich-b23fde2.json) gleich geblieben. Die Aufträge werden trotzdem erneut eingelesen. Geprüft werden unter anderem die 64 Kennungen, Titel, Pflichttexte, unterscheidbare Antworten und ein gültiger Lösungsindex. Das Verfahren bewertet die inhaltliche Richtigkeit einer Antwort nicht.

Die [acht Tests](../../steuerung/werkzeuge/lernreise/test_auftragsbezug.py) prüfen eine vollständige Eingabe und sieben absichtlich veränderte Eingaben. Sie erkennen ein doppeltes Kapitel, einen fehlenden Selbstversuch, ein falsches Quellenblatt, vertauschte Sprachprofile, eine unberechtigte Stufenzuordnung, einen ungültigen Lösungsindex und einen leeren Vergleichstext für die zweite Anwendung.

Für die Wiederholung zeigt die Umgebungsvariable `CHNOBEL_AUFTRAG` auf einen sauberen Git-Checkout von `a47a998`. Das aktuelle Arbeitsverzeichnis enthält die Werkzeuge aus [a90df10](https://github.com/mrdevn4ever-sys/learning-game-m/commit/a90df10baac9556b555019c16b4d7b6155616ca3) und den erzeugten Prüfbericht.

```bash
set -euo pipefail
export CHNOBEL_AUFTRAG
test "$(git -C "$CHNOBEL_AUFTRAG" rev-parse HEAD)" = "a47a9982a988928c6bd3ca2143e2d9eaf85d19cd"
python -B steuerung/werkzeuge/lernreise/auftragsbezug.py "$CHNOBEL_AUFTRAG" |
  python -m json.tool --no-ensure-ascii --indent 2 |
  diff -u docs/lehrplan/auftragsabgleich-a47a998.json -
python -B steuerung/werkzeuge/lernreise/test_auftragsbezug.py -v
```
