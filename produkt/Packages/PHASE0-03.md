# Phase0-03 – neuer Swift-Entwicklungskandidat

Dieser getrennte Namespace setzt den angenommenen Minimalumfang 25.D.1 um.
Er ist **keine Phase-0-Abnahme**. Swift-Typecheck, Swift Testing, SwiftData,
XCUITest und ausführbarer Export müssen auf dem exakt integrierten Kandidaten
nativ laufen. Statische Windows-Prüfungen ersetzen das nicht.

## Produktpfad

- `EvidenceKit/Phase0JSON.swift`: byte-/skalargetreues JSON, RFC6901,
  UTF-16-Schlüsselsortierung, Binary64-Darstellung und SHA-256.
- `Phase0Contract.swift` / `Phase0EventSchema.swift`: geschlossene Hüllen,
  Kandidaten-/Digestbindung, ursprüngliche Dokumentpointer und Fehlerstufen.
- `Phase0Evaluator.swift`: Ereignisidentität, Replay, Antworten, Material,
  Akteure, Hilfe, Undo, Lücken, Invalidierung, enge Claims und benannte Grenzen.
- `Phase0Evidence.swift`: reine Laufrecord-Struktur-/Bindungsprüfung;
  **auch bei Erfolg `releaseAuthorized=false`**.
- `Phase0Store.restore`: prüft die ganze Snapshothülle und ihren externen
  Transportdigest, dann Request und Replay. Gespeicherte Claims sind kein Input.
- Die App startet ohne Alt-Testparameter in `Phase0RootView`. `Phase0Session`
  erzeugt echte Eingabe-/Material-/Hilfetransaktionen und zeigt den neuen Bericht.
  Das alte lokale Format bleibt nur über eine ausdrückliche Auswahl beziehungsweise
  die unveränderten Alt-Testargumente erreichbar; kein automatischer Altimport.
- `Phase0ArchiveStore` speichert unveränderliche SwiftData-Revisionen und
  publiziert den Profil-/Stream-/Revision-/Digestcheckpoint separat in der
  gerätelokalen, nicht synchronisierten Keychain. UI-Zustand wird erst danach
  bestätigt. Ein Rest zwischen DB-Commit und Checkpointpublikation wird nicht
  adoptiert: die letzte geschützte Revision bleibt sichtbar, Weiterarbeit verlangt
  einen neuen Versuch mit expliziter Unterbrechung. Fehlender/fremder Checkpoint
  ersetzt vorhandene Daten nie durch einen erfolgreichen leeren Neustart.
- Die Keychain-Sicherheitswirkung, Offline-/Privacy-Verhalten und physische
  Löschung sind weiterhin **eigene native/externe Gates**, keine aus Quellen
  abgeleitete Sicherheitsfreigabe. Revisionen werden nicht still gelöscht.

## Eingaben und Export

`phase0-export` ist ein SwiftPM-Executable ohne Fixture-/Oraclezugriff.
Der Elternlauf baut es in seinem externen, eingefrorenen Buildverzeichnis.
Beispielaufrufe nach dem nativen Build:

```text
phase0-export --mode evaluate --input request.json --binding binding.json
phase0-export --mode restore --input snapshot.json --binding restore-binding.json
phase0-export --mode evidence --input record.json --binding expected-binding.json
phase0-export --mode jcs --input value.json
```

Erfolg: eine kanonische JSON-Zeile auf stdout, Exit 0. Evaluate liefert den
vollständigen Fachbericht; Restore `{snapshot,report}` für Readback und Vergleich;
Evidence nur das Strukturresultat. JCS liefert `canonicalHex` und `sha256`.
Fehler: stdout leer, eine geschlossene Fehlerhülle auf stderr, Exit 2, kein
Teilbericht. Externe Bindings werden nie aus der Antwort oder dem Input ergänzt.
Für Falltransporte wählt der Elternrunner die exakten Daten/Bindungen aus dem
separaten angenommenen Freeze; `dataHex` hat Vorrang vor erneuter Serialisierung.
Die Exportdatei ist **kein** Beleg eines ausgeführten SwiftData-/UI-Laufs.

## Getrennte Inventare

`Tests/EvidenceKitTests/Phase0Fixtures` enthält bytegleiche offene Normquellen;
Rohhashes stehen in `App/Tools/phase0-source-bindings.json`. Die beiden
SwiftData-Testressourcen sind ebenfalls bytegleich. Normstatus PROPOSED in
historischen Bytes wird nicht umgeschrieben; der externe Annahmeentscheid gilt.

- 84 vorgegebene Packageidentitäten und 15 vorgegebene SwiftData-Restoreidentitäten.
- 11 getrennte Gatefälle; zusammen decken die Zuordnungen alle 110 Fall-IDs ab.
- 68 JCS-, 21 Pointer- und 150 Bindungsvektoren mit allen 239 vorgegebenen
  technischen Testidentitäten.
- 16 ausdrücklich benannte Enthaltungsregressionen; gesonderte prospektive
  ADR0007-Proben für vollständige Root plus redundante Kopie, unvollständige
  Teilquellen und unklare Aliase. Das historische D08-Soll bleibt
  `PRESERVED_NOT_ADOPTED_PRODUCT_ORACLE`, kein Fach-PASS und kein Skip-PASS daraus.
- Zehn UI-Identitäten sind über `defaultTestSuite` ausdrücklich mit ihren
  Manifestnamen registriert, nicht in test-prefixed Ersatznamen umbenannt.
  **Tatsächliche Xcode-Entdeckung und xcresult-IDs müssen vor dem Elternlauf
  gegen diese Liste geprüft werden.** Null oder weniger entdeckte Tests sperren.
- Weitere SHA-/Parser-/Persistenzproben sind zusätzliche Regressionen und keine
  Vergrösserung oder Ersetzung eines normativen Laufnenners. Altdateien und
  historische Namen bleiben unverändert; die vollständige Quellinventur kommt
  aus `verify_phase0_static.py`, nicht aus der alten XCTest-Präfixzählung.

Die UI-Mutationsprobe beobachtet einen tatsächlich zusätzlich gerenderten und
zugänglichen Zielhinweis gegen die sichtbare Ereigniszusammenfassung. Sie ist
kein authentisierter unabhängiger Bildschirm-/Audio-/VoiceOver-Gesamtbeleg.
Eine echte externe Abnahme und das fremde Code-Review bleiben erforderlich.
Die synthetische Korrektur und Mutationen existieren nur unter DEBUG plus
explizitem Testargument; echte Handschrifterkennung bleibt ausgeschaltet.

## Statische Prüfungen

In einer externen Python-Umgebung `App/Tools/requirements-phase0-static.txt`
installieren; Temp/Cache/Bytecode und Berichte bleiben ausserhalb des Repos.
Vom Repositorywurzelverzeichnis:

```text
python produkt/App/Tools/generate_project.py
python -m unittest discover -s produkt/App/Tools -v
python produkt/App/Tools/verify_static.py --swift-parser --report <extern>/legacy-static.json
python produkt/App/Tools/verify_phase0_static.py --report <extern>/phase0-static.json
```

Die neue Prüfung bindet alle Normbytes, Altdateien, Quellverdrahtung,
Testdefinitionen und den unabhängig geparsten OpenStep-Projektgraphen.
Mutationstests entfernen unter anderem Bindungen, Testidentitäten, UI-Wiring und
Testressourcen oder fügen Oracle-/Netzzugriffe ein; das muss die Quellgates sperren.
Alle nativen Einträge dieser Inventur tragen ausdrücklich `NOT_RUN`.
