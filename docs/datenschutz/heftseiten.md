# Lokale Daten der Heftseiten

Quellprüfung für `3f7c3a8`, ergänzend zum [Datenfluss der Lernreise](lernreise.md). **Das Löschen der Lernreise entfernt nur ihr Journal.** Eine gemeinsame Löschfunktion für ein Bildprofil fehlt. Die tatsächlichen Schutzklassen und das Verhalten bei Gerätesperre wurden hier nicht am iPad geprüft.

## Welche Daten bleiben erhalten?

Die [App](../../produkt/App/Chnobel/ChnobelApp.swift#L6-L20) startet regulär im Reiseheft. Relative Dateipfade beziehen sich auf [Application Support/Chnobel/development](../../produkt/App/Chnobel/Persistence/NotebookStore.swift#L68-L81). Die festen Bildkennungen sind `original` für Fuchs, `hase` und `vogel`.

| Bereich | Daten und Speicherort | Löschgrenze |
|---|---|---|
| [Reiseheft](../../produkt/App/Chnobel/Views/ReiseheftView.swift#L86-L129) | `lesezeichen-v1.json` enthält die aktive Kennung sowie letzte Station, Reisemittel, Handschrifteinstellung und Zeitdaten je Profil. | Alle Profile teilen die Datei. Beim Zurücksetzen eines Profils müssen die Einträge der anderen erhalten bleiben. |
| [Laute und Lesen](../../produkt/Packages/Sources/TaskEngine/Leseprobe.swift#L197-L270) | `Leseprobe/<Kennung>.json` enthält die Abfolge von Karten, Wortwahlen, Tipps, Vorlesewünschen, Prüfungen und Wiederholungen. | [Runde löschen](../../produkt/App/Chnobel/Views/LeseprobeView.swift#L263-L285) verlangt eine Bestätigung ohne Gerätecode. Ein beschädigter Stand ist separat löschbar. |
| [Berggruss](../../produkt/Packages/Sources/TaskEngine/Praxisprobe.swift#L79-L147) | `Praxisprobe/<Kennung als UTF-8-Hexwert>.json` enthält freiwillig einen Plan aus drei Zeichen und die Selbstauskunft «ausprobiert» oder «vorgestellt». | [Notiz löschen](../../produkt/App/Chnobel/Views/PraxisprobeView.swift#L61-L77) verlangt eine Bestätigung ohne Gerätecode. Bei einem Lesefehler bietet die Ansicht nur erneutes Laden an. |
| [Schreibblatt und Rechenblatt](../../produkt/App/Chnobel/Views/SchreibblattView.swift) | Zeichnungen, Vorschläge und ausgewählte Zeichen liegen im Speicher der Ansicht. Bei einer Lernkarte kann die bestätigte Auswahl als Antwortposition ins [Journal](../../produkt/App/Chnobel/Views/LernreiseView.swift#L147-L154) gelangen. | Schliessen verwirft das Blatt. Eine bereits übernommene Wahl bleibt im Journal. |
| [8 + 7](../../produkt/App/Chnobel/Views/Phase0NotebookView.swift#L37-L48) | SwiftData speichert Entwürfe und Ereignisse mit Zeitstempeln in `phase0.store`. Fuchs nutzt den gemeinsamen Stamm, Hase und Vogel je einen Unterordner. | [Neuer Versuch](../../produkt/App/Chnobel/Phase0Session.swift#L133-L146) erzeugt eine weitere Revision. Frühere Revisionen bleiben gespeichert. |

## Dateischutz und Schlüsselbund

Die Schreibpfade für die JSON-Dateien einschliesslich des [Lernreisejournals](../../produkt/Packages/Sources/TaskEngine/Reisespeicher.swift#L61-L72) setzen unter iOS den Backup-Ausschluss am Ordner und schreiben atomar mit `.completeFileProtection`. Der [Mathe-Speicher](../../produkt/App/Chnobel/Persistence/Phase0ArchiveStore.swift#L62-L113) setzt den Backup-Ausschluss am Ordner und vollständigen Dateischutz ausdrücklich für `checkpoint-id`. Für die SwiftData-Datenbank und mögliche Begleitdateien legt er keine Schutzklasse ausdrücklich fest.

Der [Schlüsselbund](../../produkt/App/Chnobel/Persistence/Phase0ArchiveStore.swift#L23-L46) enthält unter `ch.chnobel.phase0.checkpoint` einen Verweis auf die [bestätigte Revision](../../produkt/App/Chnobel/Persistence/Phase0ArchiveStore.swift#L145-L169) mit Archiv-, Profil- und Versuchsdaten zur Zuordnung sowie Prüfsummen. Neue Einträge verwenden `AfterFirstUnlockThisDeviceOnly` ohne Synchronisierung. Der Kontoname `heft.v1.<Kennung>.<UUID>` verwendet die UUID aus `checkpoint-id`. Die Migration kopiert einen älteren, pfadgebundenen Eintrag und behält ihn. Nach einem Ordnerwechsel kann die Zuordnung zum alten Pfad fehlen. Das Entfernen allein der Datenbank oder des Markers kann die nächste Öffnung blockieren.

## Gerätecode und ausstehende Schreibvorgänge

Die [Einstellungen](../../produkt/App/Chnobel/Views/ReiseheftView.swift#L462-L528) sowie [Export und Löschen der Lernreise](../../produkt/App/Chnobel/Views/LernreiseView.swift#L529-L595) verlangen den Gerätecode. Profilwechsel und [Anzeige der letzten 20 Antworten](../../produkt/App/Chnobel/Views/LernreiseView.swift#L225-L245) sind frei zugänglich. Exportierte Kopien liegen ausserhalb der Löschfunktion.

Die [Lernreiseansicht](../../produkt/App/Chnobel/Views/LernreiseView.swift#L497-L517) sperrt gleichzeitige Aktionen über `beschäftigt`. Beim [Verlassen](../../produkt/App/Chnobel/Views/LernreiseView.swift#L129-L137) bricht sie die Codeabfrage und das Vorlesen ab. Ein laufender Speicherauftrag kann weiterarbeiten. Die [gemeinsame Ablage](../../produkt/Packages/Sources/TaskEngine/Reisespeicher.swift#L32-L110) serialisiert die Zugriffe und vergleicht die erwarteten alten Dateibytes. Nach dem Löschen scheitert eine verspätete Fortsetzung eines gefüllten Journals an diesem Vergleich.

Ein verspäteter **erster Schritt** kann hingegen die Datei neu anlegen. Ein leerer Ausgangsstand und eine gelöschte Datei ergeben beide `nil`. Das folgt aus der Speicherlogik. Eine solche Abfolge über die Oberfläche ist offen. Die [Parallelitätsprobe](../../produkt/Packages/Tests/TaskEngineTests/LernreiseTests.swift#L223-L250) wartet vor der Löschung auf beide Schreibaufträge.

## Offene Prüfungen

- Auf dem iPad Backup-Ausschluss und Schutzklassen nach Anlage, Ersetzung, Migration und Gerätesperre prüfen, einschliesslich Datenbank und Begleitdateien.
- Alte Erstschreibaufträge gezielt bis nach der Löschung verzögern. Für eine profilweite Löschung auch Zeitbuchungen und offene Sitzungen sperren und überholte Aufträge verwerfen.
- Abbruch und Neustart zwischen Datei- und Schlüsselbundänderungen prüfen. Alle Revisionen und eindeutig zugeordneten alten Einträge erfassen. Die anderen Profile müssen unverändert lesbar bleiben.
