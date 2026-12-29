# Vermuten, begründen und Nachrichten weitergeben

Die neuen Werkstätten unter **Lernmaterial** ergänzen die 390 Lernseiten und 64 offenen Anwendungen. In **Stell eine Frage** führen «Vermuten und nachforschen», «Hören und weitergeben» und die einzelnen Titel direkt zum Angebot der ausgewählten Klasse. Bei einer Nachricht lässt sich auch die Sprache wählen. Der Suchindex enthält die Titel und Zugänge. Er gibt die verdeckte Beobachtung und die Lösung nicht preis.

## 36 Forscherfälle mit je einem neuen Fall

In Deutsch, Natur, Mensch, Gesellschaft und Medien und Informatik stehen je zwei Fälle pro Klasse zur Wahl. Alle zwölf Bereiche von NMG kommen einmal vor. Die [Originaltexte](../../produkt/inhalte/lernreise/forschen-v1.json) enthalten pro Fall einen Einstieg, drei Ideen, eine zusätzliche Beobachtung, drei Begründungen, zwei Hilfen, eine Erklärung und eine neue Situation. Die Geschichten und Daten sind erfunden.

Bei «Es klopft am Tor» kann ein Kind zunächst auf einen Riesen tippen. Erst nach dem Aufdecken kommen die Schuppen, Flügel und das Feuer hinzu. Das Kind kann seine Wahl ändern und den entscheidenden Hinweis auswählen. Die nächste Aufgabe spielt im Wald. Dort entscheidet das Kind anhand anderer Merkmale.

- Die Vorhersage darf fehlen und wird nie bewertet. Erst die neue Wahl und der ausgewählte Grund werden einzeln verglichen. Bei einem passenden Grund und einer unpassenden Idee fragt die App, welche Idee der Grund stützt. Passt die Idee, liegt der nächste Auftrag bei der Begründung.
- Wer noch einmal überlegen möchte, sieht je nach Antwort den Tipp oder zusätzlich die andere Darstellung. Die Wahlfelder werden geleert. Der erste Vergleich bleibt erhalten. Wer schon vor der Abgabe die Erklärung öffnet, erhält keine Aussage über eine eigenständige Änderung.
- Die Folgefrage erfasst separat, ob die Erklärung früh geöffnet wurde. Die App erkennt, was gewählt wurde. Sie kann weder eigenständiges Begründen noch einen selbst ausgeführten Versuch, Urheberschaft oder eine dauerhafte Fähigkeit bescheinigen.

Der [Zustandstest](../../produkt/Packages/Tests/TaskEngineTests/ForscherfallTests.swift) prüft unter anderem 36 × 3 × 3 × 3 = 972 Kombinationen von Idee, Grund und nächster Antwort. Zwei getrennte Modelllösungen ohne mitgelieferte Schlüssel ergaben je 108 übereinstimmende Indizes. Nach der ersten Runde änderte die Redaktion 31 Fälle. Nach der zweiten korrigierte sie bei der Bildzeile die Grammatik und präzisierte den Bezug der Vogelzählung. Der [offene Vergleich](../../steuerung/werkzeuge/lernreise/forschervergleich.py) bindet die Textfassungen und erkennt sieben gezielte Änderungen. Eine externe Prüfung der endgültigen Fassung durch Lehrpersonen steht aus.

## Nachrichten in zwei Fremdsprachen

Nach der ersten Eingabe führt **Angaben einzeln prüfen** zu einer [Hörübung mit Originalstellen](hoerproben.md). Über das Lernmaterial bleibt der Vergleich in der aktuellen Runde. Beim Einstieg mit Heft erhält das Heft die erste Beobachtung je Nachricht. Der zusätzliche Versuch verändert sie nicht. Beim Wechsel zur zweiten Nachricht verschwinden Text, geöffnete Hilfen und Muster der ersten.

Im [Nachrichtenbestand](../../produkt/inhalte/lernreise/sprachmittlung-v1.json) gibt es acht Paare mit je zwei unterschiedlichen Mitteilungen. Die neue Nachricht verändert Angaben und Situation. Jedes Profil enthält sechs Paare, denn die zweite Fremdsprache beginnt erst in der 5. Klasse.

| Klasse | Englisch | Französisch |
|---|---|---|
| 3 | Dinge und Farben | Dinge und Farben |
| 4 | Berichtigte Mengen | Verbleibende Früchte |
| 5 | Zwischenstation und Ziel | Einladung mit Tag, Zeit und Gruppe |
| 6 | Geänderte Abfahrt und Gleis | Verlegter Treffpunkt |

Die App protokolliert für den ersten Vergleich der aktuellen Runde, ob die Tonausgabe gestartet ist, ob der Lesetext geöffnet wurde und welche Hilfen vorher offen waren. Eine Lesealternative ist auch ohne Systemstimme verfügbar. Der Wiedergabestart sagt nichts darüber aus, ob das Kind zugehört hat. Aussprache wird nicht untersucht. Textentwurf und Vergleiche gehen weder ins Profil noch in den Elternbericht.

Der [Vergleich](../../produkt/Packages/Sources/TaskEngine/Sprachmittlung.swift) ordnet vollständige Sinnabschnitte zu. Pro Nachricht gelten eigene Satzanfänge und Endungen. Bei «Bibliothek, Park» ist die Reihenfolge wichtig, bei «rote Tasche, blaues Buch» ist sie frei. Ein fehlender erkannter Bestandteil oder eine bekannte Verwechslung führt zu einem begrenzten Hinweis. Ein zusätzliches «nicht» oder ein mehrdeutiger Wortlaut lässt den Vergleich offen. Die App prüft keine beliebige Übersetzung.

| Offene Entwicklungsprobe | Passende Antworten erkannt | Abweichungen irrtümlich bestätigt |
|---|---:|---:|
| Erste Reihe vor Erweiterung | 10 von 32 | 0 von 16 |
| Erste Reihe im eingetragenen Stand | 32 von 32 | 0 von 16 |
| Zweite Reihe vor Ergänzung zweier Satzformen | 14 von 16 | 0 von 16 |
| Zweite Reihe im eingetragenen Stand | 16 von 16 | 0 von 16 |

Die Antworten stammen aus zwei offenen, unabhängig formulierten Modellproben. Zwei korrekte Sätze wiederholen sich über die Reihen. Die Formulierungen wurden zum Verbessern der App verwendet. Diese Ergebnisse sind Regressionstests und erlauben keine Hochrechnung auf freie Kinderantworten. Die Ansage zu Birnen und Taschen wurde nach der ersten Formulierung um den Bezug zur Klasse ergänzt. Mengen und gesuchte Dinge blieben gleich.

## Welche Lehrplanbezüge hinzukommen

Die folgende Tabelle zählt die Forscherfälle und die Sprachmittlung getrennt von den [24 praktischen Reihen und der gemeinsamen Bilanz](praxis.md).

Das [ursprüngliche Register](primarstufe/README.md) bleibt getrennt nachprüfbar. Forscherfälle und Sprachmittlung ergänzen im Reisebuch je Profil 42 Angebote zu 38 verschiedenen Stufen. Die Codes MI.1.2.e und MI.2.2.a waren bereits vertreten. 36 zusätzliche Stufen erhalten einen konkreten Teilbezug. Dazu gehören zwei Vorgriffe in MI.2 in Klasse 3 und 4. Die genauen Grenzen stehen beim jeweiligen Eintrag.

| Profil | Bisher zugeordnete Stufen einschliesslich Vorschlägen | Neu | Noch ohne Eintrag | Gesamt |
|---|---:|---:|---:|---:|
| Luzern | 170 | 36 | 1’075 | 1’281 |
| Deutschsprachiges Bern | 172 | 36 | 1’073 | 1’281 |

Für die Sprachmittlung verweist Luzern auf FS1E.1.C.1.a und FS2F.1.C.1.a, PDF-Blätter 55 und 83. In Bern sind es FS1F.1.C.1.a und FS2E.1.C.1.a, beide auf Blatt 4 der jeweiligen Fachausgabe. Diese Einarbeitung betrifft das Weitergeben kurzer Mitteilungen. Klassen sind redaktionelle Empfehlungen. Die [Fundstellen](primarstufe/quellenblaetter.json) und der [Registertest](../../produkt/Packages/Tests/TaskEngineTests/WerkstattregisterTests.swift) ermöglichen die Kontrolle der Zuordnung. Zyklus 1 schliesst den Kindergarten ein. Fehlende Einträge sind keine Zählung fehlender Lektionen. Aus vorhandenen Einträgen folgt keine vollständige Abdeckung einer Stufe.

## Offene Prüfungen reproduzieren

Im Projektverzeichnis mit Swift 6.2 und Python 3 ausführen. Die letzte Probe benötigt die zuvor erzeugten Swift-Objekte. Mit der Option `--schreiben` erzeugt das Werkstattwerkzeug die beiden Swift-Inhalte nach einer redaktionellen Änderung neu.

```bash
set -eu
python3 -B produkt/werkzeuge/lernreise/werkstatt.py
python3 -I -B steuerung/werkzeuge/lernreise/forschervergleich.py
python3 -B -m unittest discover -s produkt/werkzeuge/lernreise
swift test --package-path produkt/Packages --filter 'ForscherfallTests|SprachmittlungTests|WerkstattregisterTests|LernsucheTests'
bin=$(swift build --package-path produkt/Packages --show-bin-path)
werkzeuge=steuerung/werkzeuge/lernreise
swiftc -swift-version 6 -I "$bin/Modules" "$werkzeuge/Nachrichtenprobe.swift" \
  "$bin"/{CoreDomain,TaskEngine,ObservationLog}.build/*.swift.o -o "$bin/nachrichtenprobe"
"$bin/nachrichtenprobe" "$werkzeuge/post-zweitantworten.json" "$werkzeuge/post-wechsel.json"
```

Die beiden neuen UI-Tests durchlaufen den Wechsel zur zweiten englischen Nachricht und den Weg von der Vermutung zum zweiten Märchenfall. Erst ein erfolgreicher Xcode-Lauf belegt die Ausführung. Geräterotation, reale Sprachausgabe, VoiceOver, Offline-Verhalten und Unterbrechungen auf Hardware brauchen eigene Prüfungen.
