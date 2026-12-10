# Referenzprüfer Minimalmanifest Phase0-03

Reiner neuer Python-Namespace für die angenommenen neun Kernfälle von 8 + 7.
Alte v0/v1-Verträge, Tests und Sollwerte bleiben bytegleich und separat ausführbar.
Kein Fixture-/Fall-ID-/Hashoracle im Evaluator; `testing.py` und `verification.py`
sind ausschliesslich offene Test-/Exportwerkzeuge.

## Schnittstellen

```python
from produkt.werkzeuge.referenz_phase0 import (
    evaluate_bytes, restore_phase0_snapshot, validate_phase0_evidence,
    ContractError, canonical, digest,
)
report = evaluate_bytes(request_bytes, external_binding)
snapshot = restore_phase0_snapshot(snapshot_bytes, external_restore_binding)
gate = validate_phase0_evidence(record, external_run_binding)
```

Die Bindingtypen sind `TypedDict`-Verträge. Fehlt das obligatorische externe
Binding, entsteht ein Vertragsfehler, kein Python-Argumentfehler. Der Aufrufer
muss Kandidat, Vertrag, Eingabe und bei Restore den ganzen Snapshot vorab extern
binden. Niemals ein vermeintlich vertrauenswürdiges Binding aus ungeprüften
Kandidatenantworten ableiten. Die offenen Tests verwenden dafür ausschliesslich
die eingefrorenen Manifestaufrufe.

- Evaluate/Restore werfen `ContractError`; `as_dict()` liefert das geschlossene
  Fehlerobjekt ohne Fachteil. Dokument und Pointer beziehen sich auf die
  ursprünglichen Argumente/Arrayindizes, nicht auf sortierte oder deduplizierte Daten.
- Restore prüft selbst Transportdigest und alle Replaystufen, bevor der
  unveränderte dekodierte Snapshot zurückgegeben wird. Es schreibt keine Datei.
- Evidence gibt entweder `{structureValid:true,releaseAuthorized:false}` oder
  den geschlossenen Gatefehler zurück. Das ist keine Freigabe.
- JCS verwendet striktes UTF-8/JSON, Binary64 und RFC8785, einschliesslich
  UTF-16-Schlüsselsortierung. Es gibt keinen Ersatzhash bei Fehlern.

```bash
python -m produkt.werkzeuge.referenz_phase0 --input request.json --binding binding.json
python -m produkt.werkzeuge.referenz_phase0 --restore --input snapshot.json --binding restore-binding.json
```

Erfolg: genau ein JSON-Wert auf stdout, stderr leer, Exit0. Vertragsfehler:
stdout leer, genau ein JSON-Fehler auf stderr, Exit2. Kein Netzfallback.

## Replaygrenze

Identität/Struktur und externe Bindung gehen dem Replay vor. Antwortaktivität,
Modus, Itempositionen, tatsächliche Hersteller, Move-/Undo-Abhängigkeiten,
Hilfeerinnerung und historische Vollbelege werden getrennt geführt. Eine
Lücke macht nur ungesicherte Fortgeltung unbekannt; frische definitive Antworten
bleiben erreichbar. Invalidierung folgt den tatsächlichen Abhängigkeiten und
ist weder physisches Undo noch Hilfefreiheit. Gemeinsame Veten bleiben hart.

Nur eigene vollständige 10/5- oder 5/10-Kernketten qualifizieren den Zehnerweg.
Die 16 Phase1-Grenzen werden an Ereignissen und Abhängigkeiten erkannt, nicht
an Testnamen. Unabhängige Ergebnis-/Kernhistorien bleiben erhalten. Alle sechs
Regeln werden einzeln nach starker Kleene-Logik geprüft; es gibt keinen
ungeprüften Fallback und keine allgemeine Kompetenz-/Selbstwahlbehauptung.

## Reproduzierbare lokale Prüfung

Abhängigkeiten sind vollständig gepinnt. Projektlaufzeit/Temp/Cache gehören
auf F:, ausserhalb Git. Beispiel mit eigener Taskumgebung:

```bash
export TEMP='F:/ChnobelRuntime/implementation/phase0-03-20261210/reference/tmp'
export TMP="$TEMP" TMPDIR="$TEMP" PYTHONDONTWRITEBYTECODE=1 PYTHONUTF8=1
export UV_CACHE_DIR='F:/ChnobelRuntime/implementation/phase0-03-20261210/reference/uv-cache'
uv venv --python F:/ChnobelRuntime/venv/Scripts/python.exe F:/ChnobelRuntime/implementation/phase0-03-20261210/reference/venv
uv pip install --python F:/ChnobelRuntime/implementation/phase0-03-20261210/reference/venv/Scripts/python.exe -r produkt/werkzeuge/referenz_phase0/requirements.txt
```

Danach mit diesem Interpreter ab Repositorywurzel:

```bash
python -m unittest discover -s produkt/werkzeuge/referenz/tests -v
python -m unittest discover -s produkt/werkzeuge/referenz_phase0/tests -v
python -m produkt.werkzeuge.referenz_phase0.verification --suite legacy --output-dir F:/ChnobelRuntime/<neuer-lauf>/legacy
python -m produkt.werkzeuge.referenz_phase0.verification --suite phase0 --output-dir F:/ChnobelRuntime/<neuer-lauf>/phase0
python -m produkt.werkzeuge.referenz_phase0.verification --suite export --output-dir F:/ChnobelRuntime/<neuer-lauf>/parity
```

Der Nachweisrunner verlangt einen sauberen Quellcommit, schreibt nur neue
Runtime-Dateien und prüft den gesamten Quellbestand erneut nach Ausführung.
Er erhält die entdeckten und tatsächlich gestarteten Testidentitäten sowie
Fehler/Skips/Exitstatus. Er ersetzt keine fremde Elternprüfung.

Der Korpus besitzt unverändert 110 Fallidentitäten: 99 Evaluate-/Restorefälle
(darin15 volle Snapshottransporte) und11 Gatefälle. Zusätzlich68 JCS-,21 Pointer-
und150 technische Bindungsvektoren. Die Tests prüfen vollständige Berichte und
Fehler, nicht nur Claimzahlen. Separate Policy-/Negativ-/Metamorphie-/CLI-Proben
umfassen alle16 Rückstellungs-IDs, unbekannte neue UUIDs/Kandidaten, abhängige
Undos, Formatchecker, Textenden, Restore und fehlende externe Bindings.

## D08 und Paritätsübergabe

Das historische D08-Soll wird weder geändert noch als Fach-PASS gezählt.
Der D08-Korpustest prüft nur die technischen Bindungen. Separate
`PolicyTests.test_ADR0007_*` prüfen die geltende Policy: vollständiger Rootbeleg
mit redundanter Kopie bleibt anerkannt; keine Teilbelegvereinigung; unklare
Aliase erhalten keine Ohne-Hinweis-Qualifikation.

Der Paritätsexport enthält sämtliche tatsächlichen Ausgaben, jeden externen
Aufruf, Snapshotreadbacks, vollständige Unterschiede zum historischen Soll und
ein Fall-/Lane-/nativen-Testmapping. Der **strikte historische Referenzvergleich**
bleibt wegen des ausdrücklich nicht angenommenen D08-Solls gesperrt (`failed`,
`PRESERVED_NOT_ADOPTED`); sein Record wird folgerichtig nicht als grün akzeptiert.
Das ist kein umetikettierter alter FAIL und kein Skip. Die separate neue
Policyregression ist der prospektive Konformitätsbeleg für den fremden Review.
Ein fremder Integrationsprüfer muss diese beiden Gegenstände getrennt halten.

Exportierte Lanes: `reference`, `gateChecker.reference`, `standardJcs.reference`,
`standardPointer.reference`, `technicalBinding.reference`. Der spätere Vergleich
muss die exakten Swift-Ausgaben zusätzlich sowohl mit diesen Outputs als auch
mit den angenommenen Erwartungen abgleichen. Python allein belegt keine
Swift-/SwiftData-/UI-Ausführung. `swiftReferenceComparison` und native Ausführung
bleiben in diesen lokalen Ausgaben `NOT_RUN`; Merge/Release bleiben falsch.

H510/HU werden zusätzlich synthetisch auf die vorhandene Text-/Zustandsnorm
geprüft. Das ändert keine eingefrorenen Fallbytes und ist kein UI-/VoiceOver-Beleg.
Erkennung bleibt deaktiviert. Echte Surface-/Audio-/VoiceOver-Authentisierung,
privilegierte Gates, Hardware, Apple und reale Kinder bleiben externe Nachweise.
