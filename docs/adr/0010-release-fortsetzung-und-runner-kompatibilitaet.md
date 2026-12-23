# ADR 0010 – Vollständige App und begrenzte Runner-Kompatibilität

Status: verbindlicher Auftraggeberentscheid vom 2026-12-12; keine Kandidaten- oder Releaseabnahme

## Ziel und Fortsetzung

Der Auftraggeber hat im Dialog die autonome Fortsetzung bis zur vollständigen releasefertigen Chnobel-App beauftragt. Der bisherige Halt nach Phase 0 ist aufgehoben. Phase 0 bleibt ein nachzuweisender Meilenstein; danach folgen die Phasen 1–7 und die vollständige Definition of Done des MASTERPROMPT. Es gilt weiterhin der interne TestFlight-Endzustand, keine öffentliche App-Store-Einreichung und keine Einladungen. Ein späterer ausdrücklicher Stop bleibt bindend.

Die Anforderungen aus MASTERPROMPT, AGENTS.md und ADR 0001–0009 bleiben bestehen, mit ausschliesslich den folgenden ausdrücklich erfragten und freigegebenen Ausnahmen. Alte Dokumente, Kandidaten, FAILs und Voten werden nicht rückwirkend geändert. Die neue Auftraggeberautorisierung ist keine technische Abstimmung.

## Prospektive enge Ausnahme zu ADR 0009

Gegenstand ist IMAGEOS-COMPATIBILITY-02, Proposal SHA-256 `374c26bdcc980c72e0ee944c2f4f3f45dc255acb5df48a7253e609380e921e02`, Freeze `3be90cc71e7ed3b55e11a24e71231ae402c69bf359d57e232fd3043004107b64`, am bisherigen C `b8580c2ef33e2ca7a06c4d4c6a660e9856f7aed2`.

Nach vollständigem bestandenem dynamischem Nachweis und dessen unabhängiger Aufnahme ist die Umsetzung im dort exakt benannten Acht-Pfade-Rahmen erlaubt:

- ImageOS-Bedingung ausschliesslich G UND (L ODER E), wobei G und L unverändert bleiben und E exakt/case-sensitiv `win25-vs2026` bezeichnet. Kein freier Suffix, kein neuer Force-Pfad.
- `test_reject_image_suffix`: neuer negativer Nachbar `win25-vs2027`; das exakte offizielle Profil wird positiv geprüft. Übrige aktuelle Negativfälle und historische Originalerwartungen bleiben erhalten.
- `test_original_condition_and_administrator_guard_preserved`: nur der zweispanige Bedingungspin wird aktualisiert; Adminbytes und Entry-Assertions bleiben erhalten.
- Vollständige aktuelle Fixture: `payloadTrackedFiles` 705→706, `currentTrackedFiles` 706→707, `controlFiles` weiterhin 1. Die Werte stammen aus der vor Ausführung gebundenen Inventur innerhalb der vorhandenen acht Pfade, niemals aus einem erfolgreichen Prüfergebnis.
- Zugehörige exakte Quell-/Hash-/Registrybindungen und additive Gegenproben werden vor Ausführung unabhängig gebunden. Alle 554 bisherigen phase0-ci-Identitäten samt nicht ausdrücklich geänderter Assertionssemantik bleiben erhalten. Keine pauschale Test- oder Verifierausnahme.

Fehlende Ersatzblobs, additive Testquellen und externe Bindungen müssen konkret hergestellt und geprüft werden. Diese Erlaubnis allein beweist keine korrekte Umsetzung. Jede Produktänderung erzeugt einen neuen S/C-Kandidaten und neue vollständige kandidatengültige Abnahmen.

## Isolierter dynamischer Abschluss

Ein frischer unabhängiger Abschluss des fehlenden dynamischen Teilscopes D1–D3 ist ausdrücklich erlaubt; kein Wiederholen vollständiger anderer Teilvoten und keine neue Autorenfassung. Ausschliesslich reine If-AST-Auswertung mit expliziten Datenobjekten, ohne Produktentry, Admin-/Storageaufruf oder erfolgreiche Runnerwerte in der realen Prozessumgebung.

Für diesen lokalen Prüfprozess ist `RemoteSigned` ausschliesslich prozessbezogen erlaubt. Vorher/nachher werden die effektiven Richtlinien gelesen. Keine dauerhafte Richtlinienänderung, keine Änderung von MachinePolicy/UserPolicy und keine Laufwerks-, Mount-, Formatierungs- oder diskpart-Aktion auf dem Nutzerhost. Eine restriktive verwaltete Policy bleibt ein Stopgrund.

## Unveränderte Abnahme

Leere, übersprungene, unvollständige oder fremd gebundene Pflichtläufe sperren. Pfadschutz, übrige Guards, Storage-/Eigentumsschutz, historische FAILs und Integrationsveto bleiben bestehen. Native Ausführung, echte Windows-Recovery, Parität, fremdes vollständiges Code-Review und authentischer Freigabebeleg sind weiterhin eigene Gates. Merge, Apple-Upload und Abschluss erfolgen nur nach ihren vollständigen Nachweisen. Höchstens drei Subagenten; keine parallelen Steuerungsschreiber.

Rohauftrag und Ausführungsbelege: `F:/ChnobelRuntime/implementation/phase0-close-1f5e824/owner-continuation-14/`. Gemeinsamer Folgeauftrag: `steuerung/auftraege/release-fertigstellung-20261212.json`.
