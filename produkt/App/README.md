# Chnobel auf dem iPad

Das Reiseheft ist ein lokaler Entwicklungsstand für synthetische Beispiele. Die unabhängige Abnahme und TestFlight stehen aus. Für die Entwicklung sind keine echten Kinderprofile vorgesehen.

## Eine Runde ausprobieren

Wähle oben das Bildprofil Fuchs, Hase oder Vogel. Entscheide dich für den Zug oder das Schiff nach Luzern. Die Wahl ändert die Illustration und die Beobachtungsfrage. Alle Aufgaben und Hilfen bleiben auf beiden Wegen erreichbar. «Weiterlernen» führt zur letzten Seite dieses Tiers.

| Seite | Was du ausprobieren kannst | Was festgehalten wird |
|---|---|---|
| 8 + 7 | Lege Plättchen um oder gib direkt eine Zahl ein. Tippe auf «Zahl übernehmen» und dann «Versuch abgeben». | Bestätigte Ereignisse, Hilfen und der offene Entwurf. Ein Ergebnis allein belegt keinen Rechenweg. |
| Laute und Lesen | Bearbeite vier Karten. Mit einer passenden lokalen Systemstimme kannst du Wörter oder Fragen hören. | Kartenstand, Auswahl und genutzte Hilfen. Das Heft hört nicht mit. |
| Berggruss | Stelle eine Folge aus Handzeichen zusammen und probiere sie aus. | Die freiwillige Notiz ist eine Selbstauskunft. Es gibt keine Bewegungserkennung. |
| Schreibblatt | Zeichne mit Finger oder Stift. Bestätige die vermutete Ziffer oder ändere sie über die Tasten. Du kannst eine zweite Ziffer ergänzen. Beide Felder bleiben einzeln änderbar. | Das Blatt wird beim Verlassen verworfen. Keine Aufgabe wird damit bewertet. |

## Speichern und fortsetzen

«Neuer Versuch» fragt bei einem offenen Entwurf oder begonnenen Versuch nach. «Weiterarbeiten» erhält die Eingabe. Bei einem unklaren Speicherabschluss bleibt die letzte bestätigte Seite erhalten. Die Rechenaufgabe bindet ein lokales SwiftData-Archiv über den Schlüsselbund an einen geschützten Prüfwert. Bei fehlender oder widersprüchlicher Bindung wird eine vorhandene Seite nicht stillschweigend durch einen leeren Versuch ersetzt.

Die Startargumente der UI-Tests wählen im Debug-Build einen isolierten Speicher. Mit `--uitest-store <UUID> --reiseheft` startet die aktuelle Oberfläche. Mit `--uitest-store <UUID> --phase0` startet die Rechenseite. Ohne die beiden Ansichtsargumente öffnet ein Test mit `--uitest-store` das ältere Heft für Regressionstests. Der normale Start öffnet das Reiseheft.

## Build und Tests auf macOS

Voraussetzung: Swift 6, Xcode mit iPadOS-SDK und ein verfügbarer iPad-Simulator
ab iPadOS 18. Der Deployment Target ist 18.0; die tatsächlich verwendete
Xcode-/SDK-Version muss der native Lauf selbst ausweisen. Für die Tests im Simulator genügt eine lokale Ad-hoc-Signatur. Ein unsignierter Build kann am Schlüsselbund mit Fehler -34018 scheitern. Die Simulatorbefehle benötigen keine Apple-Entwickleridentität und kein Provisioning-Profil.
Die kanonische App-ID ist `ch.chnobel.app`, das UI-Test-Target verwendet
`ch.chnobel.app.uitests`; das zusätzliche lokale Unit-Test-Bundle verwendet
`ch.chnobel.app.tests`. Keine Team-ID und keine Secrets werden eingecheckt.
Apple-Registrierung und spätere Signierberechtigung liegen ausschliesslich
beim Orchestrator; dieser Entwicklungsanteil führt keine Portalaktionen aus.

Alle folgenden Befehle starten **im Repository-Root**. Laufzeitdateien bleiben
ausserhalb des Repositorys. Auf dem Windows-Entwicklungsrechner ist dafür
`F:/ChnobelRuntime/ipad` reserviert. Der separate macOS-Runner setzt
`CHNOBEL_RUNTIME` auf seinen eigenen externen Laufzeitpfad. Nicht auf einen
fremden Projektcache zeigen.

```bash
: "${CHNOBEL_RUNTIME:?Externen Laufzeitpfad setzen}"
# Paketaufruf: swift test --package-path produkt/Packages
# Mit explizitem externem Build-/Cachepfad:
swift test --package-path produkt/Packages \
  --scratch-path "$CHNOBEL_RUNTIME/swift-build" \
  --cache-path "$CHNOBEL_RUNTIME/swift-cache"

xcodebuild -project produkt/App/Chnobel.xcodeproj -scheme Chnobel \
  -configuration Debug -sdk iphonesimulator \
  -destination 'generic/platform=iOS Simulator' \
  -derivedDataPath "$CHNOBEL_RUNTIME/DerivedData" \
  -clonedSourcePackagesDirPath "$CHNOBEL_RUNTIME/SourcePackages" \
  CODE_SIGNING_ALLOWED=NO build

# Zuerst eine wirklich vorhandene iPad-UDID ermitteln:
xcrun simctl list devices available
: "${CHNOBEL_IPAD_SIMULATOR_UDID:?iPad-Simulator auswaehlen}"
: "${RUN_LABEL:?Noch nicht vorhandenen Ergebnisnamen setzen}"
xcodebuild -project produkt/App/Chnobel.xcodeproj -scheme Chnobel \
  -configuration Debug -sdk iphonesimulator \
  -destination "platform=iOS Simulator,id=$CHNOBEL_IPAD_SIMULATOR_UDID" \
  -derivedDataPath "$CHNOBEL_RUNTIME/DerivedData" \
  -clonedSourcePackagesDirPath "$CHNOBEL_RUNTIME/SourcePackages" \
  -resultBundlePath "$CHNOBEL_RUNTIME/$RUN_LABEL.xcresult" \
  CODE_SIGNING_ALLOWED=YES CODE_SIGN_IDENTITY=- -parallel-testing-enabled NO test

xcodebuild -project produkt/App/Chnobel.xcodeproj -scheme Chnobel \
  -configuration Release -sdk iphonesimulator \
  -destination 'generic/platform=iOS Simulator' \
  -derivedDataPath "$CHNOBEL_RUNTIME/ReleaseDerivedData" \
  -clonedSourcePackagesDirPath "$CHNOBEL_RUNTIME/SourcePackages" \
  CODE_SIGNING_ALLOWED=NO build
```

Das shared Scheme **Chnobel** enthält `ChnobelTests` (Swift Testing für
SwiftData/Session) und `ChnobelUITests` (XCUITest für Zifferneingabe, Hilfe,
Neustart, Erreichbarkeit in beiden Ausrichtungen und Undo). Package-Tests
laufen separat mit `swift test`; keine Targets sind im Scheme übersprungen.
Binaries, xcresults, Archive und Laufberichte gehören nicht ins öffentliche
Repository und werden von diesem Entwicklungsanteil nicht hochgeladen.

## Statische Prüfungen auf Windows oder macOS

Nur Python-Standardbibliothek für diese Quellprüfungen erforderlich:

```bash
python produkt/App/Tools/generate_project.py --check
python -m unittest discover -s produkt/App/Tools -v
python produkt/App/Tools/verify_static.py
```

`generate_project.py` erzeugt ohne `--check` das eingecheckte Xcode-Projekt und
shared Scheme reproduzierbar. Neue Swift-Dateien erfordern eine Erneuerung.
Die Prüfungen kontrollieren den Modulgraph, Quellenmitgliedschaft, Target- und
Scheme-Referenzen, Signing-Grenze, Privacy-Manifest und verbotene App-APIs.
Negative Selbsttests müssen bewusst verletzte Grenzen ablehnen.
Die ursprünglichen 14 statischen Tests bleiben unverändert. Reparaturgates
prüfen zusätzlich Quellverdrahtung, unveränderte ursprüngliche Testdateien und
neue native Testdefinitionen; sie führen keine Swift-Semantik in Python nach.
Details und verbleibende Grenzen: [REPARATUR-1.md](REPARATUR-1.md).

Optionaler Swift-Grammatikcheck (nur Syntax, **kein** Compiler/Typecheck):

```bash
# Nur ausserhalb des Repositories installieren. Keine App-Abhängigkeit.
# Windows-Pfad des hier benutzten Prüf-Interpreters:
F:/ChnobelRuntime/ipad/static-venv/Scripts/python.exe   produkt/App/Tools/verify_static.py --swift-parser   --report F:/ChnobelRuntime/ipad/static-report.json
```

Dieser Interpreter enthält `tree-sitter` und `tree-sitter-swift`. Python-Cache
über `PYTHONPYCACHEPREFIX` ebenfalls unter `F:/ChnobelRuntime/ipad` ablegen.
Die Grammatikprüfung ersetzt weder Swift-Testing-Ausführung noch SwiftUI- und
SwiftData-Typecheck. Das Werkzeug gibt vorbereitete Testanzahlen ausdrücklich
unter `prepared_tests_not_executed` aus.

## Offene Nachweise

Eine aktuelle, gemeinsam gebundene Freigabe muss neben den Tests den unabhängigen Bildschirmabgleich, den Vergleich mit dem Referenzprüfer und die Prüfung der Zugangswege umfassen. VoiceOver, Schaltersteuerung, Dynamic Type, schmale Fenster, Hardwaretastatur, Offlinebetrieb bei gesperrtem Netz und reale Pencil-Eingaben bleiben separat zu prüfen. Die geometrische Ziffernvorschau erfüllt allein keine Abnahme für automatische Handschriftbewertung.

Im Projekt gibt es ein eigenes App-Icon im Assetkatalog. Das lokale Testen erteilt keine Berechtigung zum Signieren für Geräte oder zum Verteilen.

## Datenschutz und Herkunft

Das Privacy Manifest beschreibt: kein Tracking, keine Netzwerkübermittlung,
keine an den Anbieter erhobenen Daten, keine direkt genutzten Required-Reason-
APIs. Es ersetzt keine Prüfung des tatsächlich gebauten Binarys. Die App hat
keine Kamera-, Mikrofon- oder Spracherkennungs-Permissions, Analytics oder
Drittanbieter-Packages. SwiftData verarbeitet ausschliesslich synthetische
lokale Ereignisse. Herkunft und noch nötige zentrale Registrierung:
[RECHTE.md](RECHTE.md).
