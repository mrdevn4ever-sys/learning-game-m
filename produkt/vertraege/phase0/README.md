# Öffentliche Verträge Phase0-03

Eigener Namespace `chnobel.phase0.minimal`, Version `p0-1.2.0`. Keine Migration
und keine Änderung an v0/v1. Die eingefrorene `minimalmanifest.md` bleibt
bytegleich, einschliesslich ihres historischen Autorenstatus. Die separate
Annahme gemäss ADR0008 und der neue Eigentümerauftrag autorisieren ausschliesslich
die neun Kernfälle aus MASTERPROMPT25.D.1, nicht Merge oder Release.

## Dateien

- `ereignis.schema.json`: geschlossene v1-Feldformen mit den expliziten
  Phase0-Erweiterungen (Vierfeldkandidat, Textbindung, Version, Zahlenobergrenze).
- `request.schema.json`, `binding.schema.json`: Evaluate-Eingaben.
- `snapshot.schema.json`, `restore-binding.schema.json`: vollständiger Snapshot
  und separat ausgewählter Request-/Transportanker.
- `candidate.schema.json`: build/content/rules/model, genau vier nichtleere Strings.
- `report.schema.json`, `error.schema.json`: Fachbericht beziehungsweise exklusiver Fehler.
- `evidence.schema.json`, `run-binding.schema.json`, `run-contract.schema.json`,
  `gate-result.schema.json`: Laufbelege mit exakten Pflichtidentitäten.
- `rules.json`, `catalogue.json`: sechs Einzelregeln, 17 Fakten, Inhalts-/Erkennungsgrenze.

JSON Schema prüft Struktur. Zusätzlich verbindlich sind JCS-/Parseprüfung,
Kandidaten-/Digestbindung, deterministische Erstfehlerwahl, Referenz-/Weltprüfung,
Coverage und Replay. Die Schemas allein sind weder Evaluator noch Authentisierung.
UUID und RFC3339 werden mit registrierten Formatcheckern geprüft; eine fehlende
Formatabhängigkeit sperrt. Verankerte Regexmuster verlangen das wirkliche
Stringende, auch bei einem abschliessenden Zeilenumbruch.

## Unveränderte Quellen

`../v1/ereignis.schema.json` wird nicht verändert. `materialize.py` im neuen
Referenzwerkzeug exportiert nur die ausdrücklich genannten Felder und prüft
alle fünf gefrorenen Normdateien gegen ihre Roh-SHA256. Offene Fälle und
technische Vektoren stehen getrennt unter dessen `tests/fixtures/`.

Die Produktidentität des Vertrags ist H(des gesamten UTF-8-Textwerts), nicht
der Rohdateihash:
`dffe93316a825629f5c80e55c02770111f376ae14f6c122d9573fab41563e5e6`.
H bezeichnet SHA256 der RFC8785-JCS-Bytes. Zeilenenden des Vertrags sind dabei
Teil des Textwerts; die Attribute verhindern eine Git-Textkonversion.

**D08:** Das historische Soll bleibt `PRESERVED_NOT_ADOPTED`. Die neue
ADR0007-Policyregression liegt separat im Referenzwerkzeug. Eine vollständige
Rootquelle verliert durch nachweislich identische abgeleitete Kopien keine
Evidenz; Teildecken werden nie vereinigt und unklare Aliase bleiben unbekannt.
