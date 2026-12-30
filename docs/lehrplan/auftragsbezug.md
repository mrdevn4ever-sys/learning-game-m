# Die 25 Ersatzkarten und 64 Jahresaufträge

Die [36 Stellen aus 16 Nachrichten](hoerproben.md) vertiefen Sprachmittlung in den jeweils aktiven Klassen. Sie sind keine weiteren Jahresaufträge. Im [Gestalten und in der Musik](geraetecheck.md) betreffen die neuen Prüfungen leere und überarbeitete Blätter, den Umschlag und die Unterscheidung gehaltener Noten von Pausen. Die Modellprobe am Bildschirm ersetzt die Beobachtung des praktischen Auftrags nicht.

## Angaben nach einer Lernpause · 30. Dezember 2026

[Produkt 1144266](https://github.com/mrdevn4ever-sys/learning-game-m/commit/1144266b232c82be20ff52e4065ec93f27e847c6) · [Aufgaben und Prüfungen](jahresangaben-1144266.md)

Bei den [50 Aussagen](aussageproben.tsv) bleiben die 25 Kennungen der Ersatzkarten und die Antwortschlüssel erhalten. Die alte und die neue Formulierung öffnen bei fünf überarbeiteten Aussagen dieselbe Karte. Sechs der 64 Jahresaufträge erklären eine Voraussetzung zur Wahl. 51 enthalten eine Zusatzangabe zum zweiten Auftrag. Diese Angaben sind Teil der bestehenden Aufgaben. Die [Lesung](../../steuerung/werkzeuge/lernreise/jahreslesung-v1.json) dokumentiert getrennt, wann für die Bearbeitung ein Blick in den ersten Auftrag nötig war.

## Anschluss an die Aussageproben · 3a5cb7c

[Register der 25 Ersatzkarten und 64 Jahresaufträge](auftragsabgleich-3a5cb7c.json) · [Prüfung am Produktstand](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52588678943/job/162724157510) · [Arbeitsblatt](aussageproben.tsv)

Für jede der 25 Nachfolgekarten gibt es jetzt eine eigene Aussageprobe. Die Kennungen führen von der früheren Karte über den Nachfolger zur Kurzfrage und zum Folgeauftrag. Die letzten beiden Spalten im Prüfblatt erklären, warum eine Idee passt oder der Aufgabe widerspricht. Für die unvollständige Idee steht eine eigene Rückfrage in der Spalte davor. Bei den 64 Jahresaufträgen stimmen Kennung und Titel mit dem Register überein. Der [Fachüberblick](fachuebersicht.md) führt die beiden Profile getrennt. Der fächerübergreifende Auftrag «Die Karte mit der Papiereule» hat in beiden Profilen einen thematischen Bezug zur nachhaltigen Entwicklung. Ihm ist kein eigener Stufencode zugewiesen.

## Frühere Prüfung

[Produkt 9de93e9](https://github.com/mrdevn4ever-sys/learning-game-m/commit/9de93e9902c3e480a0b6608e8c54c24ee4707c9b) · [Ergebnis mit allen Kennungen](auftragsabgleich-9de93e9.json) · [Prüflauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52441575801/job/162225655793) · [Abnahme](abnahme.md)

Das Register nennt für jede der 25 früheren Karten genau einen Nachfolger. Alle Nachfolger enthalten je einen begleiteten und einen selbstständigen Teil. Für beide Kantone stimmen die Kennung im Grundregister, der Stufencode und das PDF-Blatt mit der Zuordnung der Karte überein. Die Zuordnung beschreibt die geplante Tätigkeit. Wie selbstständig ein Kind sie tatsächlich bearbeitet und ob es sie beherrscht, bleibt offen.

## Die zweite Frage im Kapitel

Zu den 64 praktischen Aufgaben gibt es [Hilfen zur Folgefrage](kapitelhilfe.md). Ein [Prüfblatt mit 192 Beispielen](kapitelproben.tsv) unterscheidet je Frage einen möglichen Beleg, ein Gegenbeispiel und einen offenen Befund. Das Prüfblatt bezieht sich auf die zweiten Fragen der praktischen Kapitelaufgaben. Die davon getrennten Jahresaufträge behalten ihre eigene Zuordnung.

## Was die 64 Fälle abdecken

Die sechs [BNE-Anwendungen](bne-zusatz-lernziele.json) ergänzen die [58 Kapitelzuordnungen](primarstufe/kapitel.json). Alle 64 haben einen eigenen [Jahresauftrag](../../produkt/inhalte/lernreise/jahresaufgaben-v1.json). Die Zuordnung gilt zunächst für das zugehörige Kapitel. Sie belegt keine vollständige Abdeckung einer Stufe durch den einzelnen Auftrag.

| Profil | 1. Klasse | 2. Klasse | 3. Klasse | 4. Klasse | 5. Klasse | 6. Klasse | Aufträge |
|---|---:|---:|---:|---:|---:|---:|---:|
| Luzern | 10 | 9 | 10 | 10 | 12 | 11 | 62 |
| Bern deutschsprachig | 10 | 9 | 10 | 10 | 12 | 11 | 62 |

Pro Kanton sind 60 Kombinationen aus Fach und Klasse vertreten. Die Mathematik enthält in Klasse 1 und 5 jeweils zwei Aufträge. 60 Aufträge verwenden beide Profile. Die je zwei übrigen betreffen Englisch in Klasse 3 und 4 in Luzern sowie Französisch in Klasse 3 und 4 in Bern. Die Summe von 124 Zuordnungen zählt deshalb dieselben Texte zum Teil doppelt.

Im [Jahresauftrag «Die Karte mit der Papiereule»](../../produkt/inhalte/lernreise/jahresaufgaben-v1.json) vergleicht das Kind eine feste Leihmappe und eine dünne Hülle zum Wegwerfen. Es begründet seine Wahl für den vollen Schulrucksack und überdenkt sie beim kurzen Weg zum Nachbartisch. Der Vergleich von Papiertüte und Mehrwegdose beim Transport eines Apfels gehört zur [anderen Aufgabe zum selben Thema](../../produkt/Packages/Sources/TaskEngine/Transferaufgabe.swift). Für den Jahresauftrag ist in beiden Profilen das BNE-Thema belegt. Er hat keinen eigenen Stufencode. Für die anderen 61 Angebote je Profil lässt sich jeweils ein Stufenbezug im [Luzerner](stufen-LU.tsv) oder [Berner Register](stufen-BE.tsv) finden. Fünf davon kommen über die BNE-Zusatztabelle.

## Nachprüfen

Der [Prüfer](../../steuerung/werkzeuge/lernreise/auftragsbezug.py) liest die sechs Eingaben direkt aus dem Git-Commit. Gegenüber dem [ursprünglichen Abgleich](auftragsabgleich-b23fde2.json) sind fünf der sechs Git-Kennungen gleich geblieben. Die Datei der Jahresaufträge hat sich geändert. In zehn Aufträgen wurden elf Textfelder präzisiert. Alle 64 Bezüge, Titel, Kontrollfragen, Antwortoptionen und Lösungsschlüssel stimmen mit dem [Vergleich vor der Präzisierung](auftragsabgleich-13b8aa2.json) überein. Alle sechs Dateien sind gegenüber dem [letzten Vergleich](auftragsabgleich-a83850c.json) unverändert. Geprüft werden unter anderem die 64 Kennungen, Titel, Pflichttexte, unterscheidbare Antworten und ein gültiger Lösungsindex. Das Verfahren bewertet die inhaltliche Richtigkeit einer Antwort nicht.

Die [acht Tests](../../steuerung/werkzeuge/lernreise/test_auftragsbezug.py) prüfen eine vollständige Eingabe und sieben absichtlich veränderte Eingaben. Sie erkennen ein doppeltes Kapitel, einen fehlenden Selbstversuch, ein falsches Quellenblatt, vertauschte Sprachprofile, eine unberechtigte Stufenzuordnung, einen ungültigen Lösungsindex und einen leeren Vergleichstext für die zweite Anwendung.

Für die Wiederholung zeigt die Umgebungsvariable `CHNOBEL_AUFTRAG` auf einen sauberen Git-Checkout von `9de93e9`. Das aktuelle Arbeitsverzeichnis enthält die Werkzeuge aus [f6541b4](https://github.com/mrdevn4ever-sys/learning-game-m/commit/f6541b47e47427ecd046ef6f95483891f5dea37f) und den erzeugten Prüfbericht.

```bash
set -euo pipefail
export CHNOBEL_AUFTRAG
test "$(git -C "$CHNOBEL_AUFTRAG" rev-parse HEAD)" = "9de93e9902c3e480a0b6608e8c54c24ee4707c9b"
python -B steuerung/werkzeuge/lernreise/auftragsbezug.py "$CHNOBEL_AUFTRAG" |
  python -m json.tool --no-ensure-ascii --indent 2 |
  diff -u docs/lehrplan/auftragsabgleich-9de93e9.json -
python -B steuerung/werkzeuge/lernreise/test_auftragsbezug.py -v
```

## Eigene Darstellungen im praktischen Teil

[Anzeigen der ausgewählten Felder](../../produkt/App/Chnobel/Views/FachwerkstattView.swift) · [Regeln](../../produkt/Packages/Sources/TaskEngine/Fachvorschau.swift) · [Pakettests](../../produkt/Packages/Tests/TaskEngineTests/FachvorschauTests.swift)

- Musik 5, vier Töne. In «Mitmachen» ändert jede gewählte Lautstärke den zugehörigen Punkt. In «Selbst probieren» kann sich zusätzlich der Abstand am Schluss ändern. Die Striche unter den Punkten zeigen die Lage der Mitte. Ein Fragezeichen steht für eine noch offene Wahl.
- Bewegung und Sport 3, Staffel. Bei der geraden Strecke können zwei Pfeile nach rechts oder aufeinander zu zeigen. Ein Ring markiert den gewählten Ort. Hinter der Kurve gilt ein eigenes Signal. Der Plan beschreibt die getroffene Wahl. Ob jemand gelaufen ist, bleibt offen.

Der [Vergleich mit der Fachübersicht](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52441575801/job/162225655793) überprüfte die ausgegebenen Tabellen und sechs Gegenproben, darunter eine vertauschte Hilfeseite. Die [120 Zeilen](fachuebersicht.md) enthalten 140 Verweise auf die in den Registern vermerkten Blätter. Die Links wurden aus der Quelle und der Blattnummer zusammengesetzt. Eine erneute Sichtung aller Originalseiten ist damit nicht belegt.

Die [Paketprüfung](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52440420701/job/162221821253) umfasst bei der Musik 625 Belegungen der vier Tonstärken einschliesslich offener Stellen und neun Belegungen der beiden Felder des eigenen Versuchs. Bei der Staffel sind es neun Belegungen pro Aufgabe. Ein offenes Feld bleibt auch dann offen, wenn das Kind von hinten beginnt. Geprüft wurden die Daten und Beschreibungen. Darstellung, Bedienung und Vorlesen auf dem Gerät bleiben zu prüfen.

## Gestaltung und Sport mit eigener Vorschau

[Aufgabe und eigene Wahl](../../produkt/Packages/Sources/TaskEngine/Werkstattvergleich.swift) · [Darstellung in der App](../../produkt/App/Chnobel/Views/FachwerkstattView.swift) · [Gegenproben](../../produkt/Packages/Tests/TaskEngineTests/WerkstattvergleichTests.swift)

- Gestalten 6. Drei Varianten des Mondes zeigen die Wirkung von Hintergrund und Kontur. Das Kind ordnet die Arbeitsschritte. Beim zweiten Versuch kann es Linien neben einem Pfeil weglassen oder den Pfeil verbreitern. Die Vorlage bleibt daneben sichtbar.
- Bewegung und Sport 4. Zwei gleich lange Schritte führen vom Start nach links, nach rechts oder wieder zum Start. Solange ein Schritt fehlt, bleibt der Endpunkt offen. Im zweiten Versuch beurteilt das Kind die Richtung und die Höhe bei zwei vorgegebenen Haltungen. Die Wahl verändert diese Haltungen nicht.

Die [Paketprüfung](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52440420701/job/162221821253) erfasst 64 Belegungen beim Mond und je neun bei den Pfeilen, Schritten und Haltungen, jeweils einschliesslich offener Felder. Für VoiceOver gibt es zu jeder Darstellung eine Beschreibung. Ob die Zeichnung die Unterschiede deutlich zeigt und der Text beim Bedienen verständlich ist, bleibt am Gerät zu prüfen. Eine tatsächliche Bewegung oder Gestaltung wurde nicht beobachtet.
