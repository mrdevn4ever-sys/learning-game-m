# ADR 0012 – Plattformprüfungen und isolierte Entwicklung am Lernheft

## Entscheid vom 15. Dezember 2026

Der Auftraggeber hat den Einsatz von Runnern und getrennten Entwicklungsagenten bis zu konkreten Blockaden beauftragt. Drei parallele Arbeitsbereiche genügen. Die Steuerung hat weiterhin einen Schreiber. Die Abnahme der Meilensteine bleibt sequenziell. Die Entwicklung darf parallel benachbarte Funktionen vorbereiten. Kein neuer Funktionszweig ändert rückwirkend eine Pflichtprüfung oder einen bereits beurteilten Stand.

## Öffentliche Plattformprüfungen

Der Diagnoseworkflow `.github/workflows/geraeteprobe.yml` läuft ausschliesslich beim Push auf seinen benannten Diagnosezweig. Er prüft separate unveränderliche Produktquellen mit lesendem Zugriff, ohne gespeicherte Checkout-Zugangsdaten, Signierung, Secrets, Uploads oder private Belegdateien. Das Wiederherstellungsvolume gehört ausschliesslich zum wegwerfbaren GitHub-Windows-Runner. Nur sein eigener Lauf darf es entfernen. Im öffentlichen Lauf sind nur offene Tests zulässig. Der originale Entwicklungsworkflow und sein Integrationsveto bleiben unverändert.

Die erste Diagnose prüft die drei Speicherpfade bei bed8676 auf dem Mac und die separat gebundene Windows-Reparatur fc400b3. Die Apple-Diagnosen der Weiterentwicklungen verwenden jeweils eigene Nenner und einen vorab gebundenen vollständigen Testinventarhash. Jede Diagnose gilt nur für ihre Quellen. Ein einzelner erfolgreicher Job ersetzt weder eine vollständige Kandidatenprüfung noch das externe Freigabeurteil.

## Gemeinsame Probe des minimalen Produkts

Zum lokalen Acht-Pfade-Stand von ADR 0011 kommen ausschliesslich die drei Änderungen aus bed8676 an `Phase0ArchiveStore.swift`, `Phase0Session.swift` und `Phase0StoreTests.swift`. Ihre genauen Git-Quellen, Rohbytes und Änderungen sind im externen Inventar gebunden. Von den 222 ursprünglichen Dateien in den sechs Wurzeln sind damit 217 unverändert und fünf ersetzt. Die historische Verteilung 220 und zwei bleibt separat geprüft. Zwei bereits bestehende Speicherproben enthalten zusätzliche Assertions. Für diese werden alter und neuer Methodenhash geprüft. Die vollständige ursprüngliche Vertragsdatei bleibt unverändert. Weitere Änderungen sind durch diese Regel ausgeschlossen. Die Probe ist synthetisch. Eine unabhängige Prüfung der gemeinsamen Quellen bleibt erforderlich.

## Entwicklungsheft

Die Weiterentwicklung liegt in einem separaten Produktzweig mit eigenem Xcode-Projektstand. Das Heft hat lokale Bildprofile und eine Rückkehr zur gewählten Lernseite. Die Rechenberichte verwenden weiterhin die engen Ereignisregeln. Wortwahl, Zeichenfolge und Selbstauskunft bleiben unterschiedliche Beobachtungen. Freies Schreiben im Ziffernfeld erzeugt keinen fachlichen Antwortbeleg. Die geometrische Vorschau hat keine Aufgabeninformation und keine automatische Übernahme. Anerkennung als bewertender Handschrifterkenner setzt die unabhängigen Prüfungen aus Abschnitt 12 voraus.

Die bisherigen App-Testidentitäten bleiben bestehen. Die Wiederaufnahmeprobe für einen offenen Versuch bestätigt den neuen Dialog vor dem Verwerfen. Für die beiden Arten der Selbstauskunft gibt es je einen eigenen Testnamen, damit sie im XML-Bericht eindeutig zugeordnet werden können. Die letzte gemeinsame Prüfung vor einer Integration muss alle Änderungen und die neuen Prüfungen am selben eingefrorenen Stand erfassen.

## Nachtrag vom 15. Dezember 2026 zum Simulator

Die Probe ohne Signatur auf Intel hat für den Zugriff auf den echten Simulator-Schlüsselbund den Fehler -34018 gemeldet. Die getrennten Simulatorproben verwenden deshalb eine lokale Ad-hoc-Signatur für die Testausführung. Sie verwenden keine Apple-Identität, Zertifikate oder Provisioning-Profile. Beim Test der Paketierung im Simulator bleibt die Release-Konfiguration unsigniert. Das Projekt und die Pflichtläufe behalten ihre bisherigen Signaturvorgaben. Ein für künftige Pflichtläufe geänderter Treiber braucht eigene Prüfung.

Die pro Bildprofil wählbaren Wege nach Luzern sind unabhängig von Hilfen, Antwortqualität und Aufgabenfortschritt. Das Schreibblatt lässt sich auch über Tasten bedienen. Die vollständigen Nachweise für reale Handschrift, Zugänglichkeit und fachliche Abnahme stehen aus.

Das lokale Journal unter `steuerung/werkzeuge/uploadschutz/` wird ausschliesslich mit synthetischen Artefakten geprüft. Die lokale Reservierung schützt nur bei gemeinsamem dauerhaftem Speicher. Sie erteilt keine Freigabe und bewirkt keinen Upload. Die isolierte externe Ausführung und der echte Wiederanlauf bleiben ausstehend.
