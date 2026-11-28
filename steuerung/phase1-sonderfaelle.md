# Phase 1 – zurückgestellte Sonderfälle

Offen gemäss MASTERPROMPT 25.D und ADR 0006. Jede ID benötigt in Phase 0 einen benannten Regressionstest, der für die zurückgestellte Aussage «unbekannt»/«keine Aussage» und niemals eine positive Behauptung belegt. Unabhängig belegte Kernfall-Aussagen bleiben erhalten. Integritätsfehler bleiben Fehler; alte Tests und Sollwerte werden nicht geändert. Quellenwurzel R: `F:/ChnobelRuntime/specification/v2-manifest-draft-01/`; P02: `F:/ChnobelRuntime/specification/v2-coverage-u07-02/author/`.

- **P1-DETOUR-COMPOSITE:** Zusammengesetzte Kind-Rückkehr mit disjunktem App-Undo bleibt ohne positive Wegqualifikation; Quelle: ADR 0004 A1–A4, R/inputs/V2-REV-T07-intervening-child-return.json und V2-REV-N32-app-restores-after-new-child-return.json.
- **P1-DETOUR-RESTORE:** Wiederfreilegung eines früheren Kindwegs durch App-Detour und App-Undo wird nicht als aktuell freier Weg behauptet; Quelle: ADR 0003 D1.4.
- **P1-DETOUR-INVERSE:** Neue inverse Appbewegung mit gleichem Endlayout erlaubt keine positive Kindherkunft; Quelle: ADR 0003 D1.5, R/inputs/V2-RT17-b1-app-inverse-hint.json.
- **P1-UNDO-MULTIGAP:** Mehrere Lücken mit bedingten Undo-Abhängigkeiten erhalten keine positive historische oder aktuelle Wegbehauptung; Quelle: P02 cases.json#/controls/0 und die dort gebundene Originalspur.
- **P1-U07-APP:** Die App-Variante der U07-Mehrfach-Undo-Konstellation erhält keine positive Material- oder Historienbehauptung; Quelle: R/inputs/V2-REV-U07-one-slot-two-required-undos-app.json.
- **P1-U07-CHILD:** Die Kind-Variante der U07-Mehrfach-Undo-Konstellation erhält keine positive Material- oder Historienbehauptung; Quelle: P02 cases.json#/fullU07/1.
- **P1-COVERAGE-PARTITIONS:** Überlappende oder lückenhafte Teildecken über mehrere Hilfekanäle begründen keine unbelegte Hilfefreiheit; Quelle: P02 technical.json#/policies/4 und cases.json#/comparisonPairs.
- **P1-COVERAGE-MULTISOURCE:** Alias-, Mehrfachquellen- und alternative Coverage-Ketten werden nicht durch Anzahl oder Kopien zu unabhängiger positiver Evidenz; Quelle: P02 technical.json#/conditions/7, AR-CU07-02.
- **P1-COVERAGE-COINCIDENT:** Zeitgleiche oder unbestimmt geordnete Hilfe und Handlung begründen weder eine freie noch eine angeleitete Qualifikation; Quelle: P02 technical.json#/policies/5.
- **P1-T05-RESTPROFILE:** Das übrige T05-Profil mit verlorener Provenienz bleibt ohne positive Material- oder Historienqualifikation; Quelle: ADR 0004 A5, R/inputs/V2-REV-T05-app-undo-with-lost-provenance.json.
- **P1-ALTERNATIVE-PATHS:** Doppelweg 7+7+1 und weitere nicht spezifizierte Wege erhalten keine positive Strategiebehauptung im Minimalbuild; Quelle: ADR 0003 D3/D5, MASTERPROMPT 4.
- **P1-HISTORY-QUALIFICATION:** Komplexe historische freie/angeleitete Qualifikationen ausserhalb eines unveränderten Kernfalls bleiben unbekannt; Quelle: ADR 0005 P2 proof.history.valid, P02 C1/C2.
- **P1-M-FIELD-EXTENDED:** Die vollständige Feldnormalform ausserhalb der Kernfallverträge bleibt offen und wird nicht als verstanden ausgegeben; Quelle: R/contract-fields.json, M-FIELD-NORMALFORM.
- **P1-M-HELP-EXTENDED:** Hilfetext- und Kanalbindungen ausserhalb der im Minimalmanifest ausdrücklich gebundenen Oberflächen bleiben unbekannt; Quelle: R/support-classification.json, M-HELP-TEXT-BINDING.
- **P1-M-REPORT-EXTENDED:** Zusätzliche vollständige Reportoracles ausserhalb der Kernfälle bleiben offen, ohne daraus positive Produktbehauptungen zu erzeugen; Quelle: R/oracle-profiles.json, M-REPORT-ORACLES.
- **P1-M-SEMANTIC-EXTENDED:** Weitere semantische Sonderfallkombinationen werden nicht aus passenden Einzelbeispielen als bestanden abgeleitet; Quelle: R/open-issues.json, M-SEMANTIC-CASE-CHECK.

## Nicht zurückgestellt

Die neun Kernfälle, ihre positiven/negativen/unentscheidbaren Gegenfälle, gültige direkte Antworten nach einer Lücke, einfache Kind-Undos, Integritätsveto, Kandidatenbindung, unbekannte/unerwartete Eingaben, vorhandene Regressionstests, native Ausführung, fremdes Code-Review, die fünf Betriebsproben und Releasegates bleiben Phase-0-Pflichten. Die generischen M-Punkte bleiben für diesen Umfang zwingend; nur ihre Erweiterungen stehen oben.
