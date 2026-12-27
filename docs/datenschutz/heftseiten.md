# Lokale Daten der Heftseiten

Entwicklungsstand 27. Dezember 2026, ergänzend zum [Datenfluss der Lernreise](lernreise.md). **Das Löschen der Lernreise entfernt nur ihr Journal.** In den Einstellungen des Reisehefts gibt es zusätzlich eine profilweite Löschung. Die tatsächlichen Schutzklassen und das Verhalten bei Gerätesperre wurden hier nicht am iPad geprüft.

## Welche Daten bleiben erhalten?

Die [App](../../produkt/App/Chnobel/ChnobelApp.swift#L6-L20) startet regulär im Reiseheft. Relative Dateipfade beziehen sich auf [Application Support/Chnobel/development](../../produkt/App/Chnobel/Persistence/NotebookStore.swift#L68-L81). Die festen Bildkennungen sind `original` für Fuchs, `hase` und `vogel`.

| Bereich | Daten und Speicherort | Löschgrenze |
|---|---|---|
| [Reiseheft](../../produkt/Packages/Sources/TaskEngine/Profilverwaltung.swift) | `lesezeichen-v1.json` enthält die aktive Kennung sowie letzte Station, Reisemittel, Handschrifteinstellung und Zeitdaten je Profil, die Revisionskennung, den Schutz beim Profilwechsel und bei Bedarf einen Löschauftrag. | Alle Profile teilen die Datei. Beim Zurücksetzen eines Profils müssen die Einträge der anderen erhalten bleiben. |
| [Laute und Lesen](../../produkt/Packages/Sources/TaskEngine/Leseprobe.swift#L197-L270) | `Leseprobe/<Kennung>.json` enthält die Abfolge von Karten, Wortwahlen, Tipps, getrennten Vorlesewünschen für Auftrag, Text und Wahlmöglichkeiten, bestätigten Wiedergabestarts, Prüfungen und Wiederholungen. Gespeichert wird pro Karte und Tonart nur die erste Anforderung und der erste bestätigte Start. Es werden weder Tonspuren noch Messungen des Zuhörens erfasst. | [Runde löschen](../../produkt/App/Chnobel/Views/LeseprobeView.swift#L263-L285) verlangt eine Bestätigung ohne Gerätecode. Ein beschädigter Stand ist separat löschbar. |
| [Forscherheft](../lehrplan/natur-entdecken.md) | Nach Bestätigung ein Blatt je Station und Kanton im Profil unter `Forscherheft/<Kennung>.json`. Vermutung, Beobachtung und Erklärung bleiben vom Reisejournal getrennt. | Bestätigtes Entfernen eines Blatts im Archiv, bei beschädigtem Heft der ganzen Datei, oder profilweite Löschung. |
| [Schreibheft](../lehrplan/deutsch-entdecken.md) | Zwei ausdrücklich gesicherte Textfassungen in `Schreibheft/<Kennung>.json` mit Klasse, Kanton und Auftragskennung. | Bestätigtes Entfernen im Schreibheft oder profilweite Löschung. |
| [Hausaufgaben](../lehrplan/hausaufgaben.md) | Ein ausdrücklich gespeichertes Blatt in `Hausblatt/<Kennung>.json` einschliesslich Freitext, Lernseitenwahl und optionaler Skizze. | Bestätigtes Entfernen auf dem Blatt oder profilweite Löschung. Ein Lernreise-Reset lässt das Blatt erhalten. |
| [Berggruss](../../produkt/Packages/Sources/TaskEngine/Praxisprobe.swift#L79-L147) | `Praxisprobe/<Kennung als UTF-8-Hexwert>.json` enthält freiwillig einen Plan aus drei Zeichen und die Selbstauskunft «ausprobiert» oder «vorgestellt». | [Notiz löschen](../../produkt/App/Chnobel/Views/PraxisprobeView.swift#L61-L77) verlangt eine Bestätigung ohne Gerätecode. Bei einem Lesefehler bietet die Ansicht nur erneutes Laden an. |
| [Schreibblatt und Rechenblatt](../../produkt/App/Chnobel/Views/SchreibblattView.swift) | Zeichnungen, Vorschläge und ausgewählte Zeichen liegen im Speicher der Ansicht. Bei einer Lernkarte kann die bestätigte Auswahl als Antwortposition ins [Journal](../../produkt/App/Chnobel/Views/LernreiseView.swift#L147-L154) gelangen. | Schliessen verwirft das Blatt. Eine bereits übernommene Wahl bleibt im Journal. |
| [8 + 7](../../produkt/App/Chnobel/Views/Phase0NotebookView.swift#L37-L48) | SwiftData speichert Entwürfe und Ereignisse mit Zeitstempeln in `phase0.store`. Fuchs nutzt den gemeinsamen Stamm, Hase und Vogel je einen Unterordner. | [Neuer Versuch](../../produkt/App/Chnobel/Phase0Session.swift#L133-L146) erzeugt eine weitere Revision. Frühere Revisionen bleiben gespeichert. |

Im [Perspektivenspiel](../lehrplan/geschichten.md) bleiben Reihenfolge der gewählten Ideen, Hilfen und Sichtbarkeit des Beispiels im Arbeitsspeicher der Ansicht. Es gibt keine Eingabe persönlicher Erlebnisse. Das Stufenregister im Reisebuch liest statische Quellen und redaktionelle Texte. Es nutzt keine Antworten des Kindes und ruft keine Lehrplanseiten im Netz auf. Sein Suchbegriff wird im Ansichtsstatus gehalten. Die Ansicht gehört zum geschützten und zeitlich begrenzten Reisebuch.

## Dateischutz und Schlüsselbund

Die Schreibpfade für die JSON-Dateien einschliesslich des [Lernreisejournals](../../produkt/Packages/Sources/TaskEngine/Reisespeicher.swift#L61-L72) setzen unter iOS den Backup-Ausschluss am Ordner und schreiben atomar mit `.completeFileProtection`. Der [Mathe-Speicher](../../produkt/App/Chnobel/Persistence/Phase0ArchiveStore.swift#L62-L113) setzt den Backup-Ausschluss am Ordner und vollständigen Dateischutz ausdrücklich für `checkpoint-id`. Für die SwiftData-Datenbank und mögliche Begleitdateien legt er keine Schutzklasse ausdrücklich fest.

Der [Schlüsselbund](../../produkt/App/Chnobel/Persistence/Phase0ArchiveStore.swift#L23-L46) enthält unter `ch.chnobel.phase0.checkpoint` einen Verweis auf die [bestätigte Revision](../../produkt/App/Chnobel/Persistence/Phase0ArchiveStore.swift#L145-L169) mit Archiv-, Profil- und Versuchsdaten zur Zuordnung sowie Prüfsummen. Neue Einträge verwenden `AfterFirstUnlockThisDeviceOnly` ohne Synchronisierung. Der Kontoname `heft.v1.<Kennung>.<UUID>` verwendet die UUID aus `checkpoint-id`. Die Migration kopiert einen älteren, pfadgebundenen Eintrag und behält ihn. Nach einem Ordnerwechsel kann die Zuordnung zum alten Pfad fehlen. Das Entfernen allein der Datenbank oder des Markers kann die nächste Öffnung blockieren.

## Gerätecode und ausstehende Schreibvorgänge

Die [Einstellungen](../../produkt/App/Chnobel/Views/ReiseheftView.swift), das [Reisebuch, der Export und das Löschen der Lernreise](../../produkt/App/Chnobel/Views/LernreiseView.swift) verlangen jeweils den Gerätecode. Der Profilwechsel ist bei entsprechendem Elternwunsch oder einem aktiven Zeitlimit ebenfalls geschützt. Wer den Gerätecode kennt, kann die Freigabe erteilen. Auf dem zuletzt aktiven Profil bleibt Lernen direkt möglich.

Die [gemeinsame Ablage](../../produkt/Packages/Sources/TaskEngine/Reisespeicher.swift) serialisiert die Zugriffe auf das Journal und vergleicht die erwarteten alten Dateibytes. Beim Laden übernimmt die Ansicht eine Schreibsitzung. Beim Löschen der Lernreise oder des ganzen Profils verlieren ältere Schreibsitzungen dieses Journals ihre Gültigkeit. So kann ein verspäteter erster Schritt die gelöschte Datei auch bei zuvor leerem Journal nicht erneut anlegen. Die Sitzungskennung bleibt im Arbeitsspeicher. Bei einem Neustart bestehen keine alten Schreibaufträge des Prozesses mehr.

## Alle lokalen Daten einer Figur löschen

1. Im Reiseheft das betreffende Bildprofil auswählen und «Für Erwachsene» öffnen. Die Aktion «Alle Profildaten löschen» verlangt eine ausdrückliche Bestätigung und eine weitere Freigabe mit dem Gerätecode.
2. Die [Profilverwaltung](../../produkt/Packages/Sources/TaskEngine/Profilverwaltung.swift) prüft die festen Dateipfade, Dateitypen, den aktuellen Lesezeichenstand und einen vorhandenen Schlüsselbundverweis. Vor dem Entfernen vermerkt sie den Auftrag im Lesezeichen. Ein Abbruch der Freigabe vor diesem Schritt belässt die Daten.
3. Die App entfernt die eigenen JSON-Dateien für Lernreise, Hausaufgaben, Schreibheft, Forscherheft, Leseprobe und Berggruss, die Rechendatenbank und ihre bekannten SQLite-Begleitdateien `-wal`, `-shm` und `-journal`. Sie löscht beim Fuchs niemals das gemeinsame Stammverzeichnis. Das separate synthetische Entwicklungsheft `notebook.store` gehört keinem Bildprofil.
4. Der [Schlüsselbundzugriff](../../produkt/App/Chnobel/Persistence/Profilverwaltung.swift) verwendet den aktuellen Archivpfad und bei vorhandenem Verweis das genaue Konto der Figur. Er überprüft für beide die Abwesenheit des jeweiligen Eintrags. Danach folgen der Verweis und die eigenen Einträge im Lesezeichen. Die Bildfigur bleibt leer auswählbar. Andere Figuren und der gemeinsame Schutz bleiben erhalten.
5. Bei einem Abbruch nach Beginn können einzelne Daten bereits fehlen. Ein offener Auftrag sperrt den normalen Einstieg. «Löschung fortsetzen» verlangt erneut den Gerätecode. Es gibt keine automatische Wiederherstellung entfernter Daten. Externe Exporte sind selbst am Speicherort zu löschen.

## Offene Prüfungen

- Auf dem iPad Backup-Ausschluss und Schutzklassen nach Anlage, Ersetzung, Migration und Gerätesperre prüfen, einschliesslich Datenbank und Begleitdateien.
- Schutz mit und ohne Gerätecode, unterbrochene Systemdialoge, Hintergrundwechsel, zeitgleiche Zugriffe, knappen Speicher und erzwungene Neustarts auf dem Gerät prüfen.
- Den echten Schlüsselbund einschliesslich früherer, inzwischen nicht mehr zuordenbarer Containerpfade prüfen. Verwaiste alte Pfadanker können nach einem Verzeichniswechsel zurückbleiben. Eine pauschale Löschung fremder Konten findet nicht statt.
- [Automatisierte Paketproben](../../produkt/Packages/Tests/TaskEngineTests/ProfilverwaltungTests.swift) verwenden temporäre Verzeichnisse und simulieren den Schlüsselbund. Die [nativen Tests](../../produkt/App/ChnobelTests/ProfilfreigabeTests.swift) benötigen eine iOS-Testumgebung.
