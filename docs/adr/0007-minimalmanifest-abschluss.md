# ADR 0007 – Abschluss der Minimalmanifest-Prüfung

Status: verbindlicher Verfahrens- und Produktpolicyentscheid nach MASTERPROMPT25.E/6.2; Minimalmanifest nicht freigegeben
Datum: 2026-11-29

## Gegenstand und Abschluss

Die einzige gemeinsame Revision Phase0-02 wurde in der zweiten und letzten Runde vollständig fremd geprüft. Gegenstand sind die vier Normdateien unter F:/ChnobelRuntime/specification/phase0-minimal-02/author/, gebunden durch Freeze SHA-256 `cc5fc9ef662134265e63969499b4177a95bae4f6c3474baff3d743110ee381ac`.

Architektur, Didaktik und Red-Team lieferten jeweils COMPLETE / CHANGES_REQUIRED / unbedingtes Ganztext-NEIN. Alle drei Abgaben sind nach25.C wertbar; jede deckt neun Kernfälle,110 offene Aufruf-IDs,16 Rückstellungen und sechs zentrale Claims ab. Die Dokumentprüfungen sind keine ausgeführten Produkttests. Der kompakte Rundenindex ist `steuerung/pruefindex/phase0-minimal-02-review02.json`; Rohdaten bleiben ausschliesslich im Runtime- und privaten Archivbereich.

Die Beratung ist beendet. Es gibt keine dritte Prüfrunde, keine Ersatzprüfung wegen Formfehlern und keine verdeckte weitere Autorenrevision. Das Ende der Beratung ist keine bestandene fachliche Freigabe.

## Abschliessende konservative Produktpolicy zu D08

Keine Vereinigung unvollständiger Teilbelege und keine Aufwertung durch Kopien. Ein bereits allein vollständiger unabhängiger Kernbeleg wird durch eine nachweislich redundante Kopie nicht entwertet. Unklare Aliasbeziehungen, echte Mehrquellenabhängigkeiten und fehlende Beobachtung bleiben unbekannt und ausserhalb der neuen Positivfähigkeit.

Diese eng begrenzte Entscheidung erhält vorhandene Evidenz, ohne aus Redundanz neue Evidenz zu erzeugen. Sie vermeidet sowohl eine unbelegte positive Aussage als auch den allein durch eine Kopie verursachten Verlust einer belegbaren Kernqualifikation. Didaktik und Red-Team lehnen den D08-Verzicht ab; Architektur hält die engere Ein-Deklaration-Grenze für vertretbar. Dieser Dissens bleibt im Index erhalten, wird aber nicht erneut beraten. Die Entscheidung ist prospektiv; alte Sollwerte und die eingefrorene Autorenfassung bleiben unverändert. Ihr D08-Soll ist damit nicht als angenommene Produktpolicy freigegeben.

## Nicht abstimmbare technische Sperren

- **AR-P0-02-01, hoch:** Für den extrahierten Restore-Request fehlt die vollständige sprachunabhängige Byte-Normalform, einschliesslich Stringescaping und Zahlenrepräsentation. Unterschiedliche zulässige Serialisierungen können verschiedene Digests ergeben.
- **AR-P0-02-02 / RT-T01, hoch:** Externer Kandidat, Requestkandidat und sämtliche Ereigniskandidaten sind nicht durch einen eindeutigen Gleichheits- und Fehlerstufen-/Code-/Originalpointervertrag verbunden. Streamkonstanz allein genügt nicht.

Diese belegten Spezifikationslücken werden weder durch die Produktpolicyentscheidung noch durch eine Mehrheit, ergänzte Implementierungsannahmen oder einen passenden Fixturehash geheilt. Es liegt kein behaupteter Laufzeitangriff und kein neuer Produkttest vor. Die aktuelle Fassung bleibt **BLOCKED_TECHNICAL_SPECIFICATION**: `implementationAuthorized=false`, `mergeAuthorized=false`, `releaseAuthorized=false`.

Eine Umsetzung darf diese Lücken nicht still durch neue Sollwerte oder erfundene Standards schliessen. Es wird jetzt weder ein weiterer Manifestautor noch ein weiterer Manifestprüfer gestartet. Eine spätere Änderung des begrenzten Freigabewegs benötigt einen neuen ausdrücklichen Auftrag; bestehende Produktgates bleiben bis dahin unverändert.

## Getrennte offene Nachweise und unabhängige Arbeit

DID-L01 zum Ausdruck «Materialspur» bleibt eine niedrige Sprachbeobachtung ohne zusätzliche Prüfrunde. H510/HU sind weiterhin nicht als support.presented im offenen Korpus instanziiert; Textlektüre ersetzt keine UI-/Audio-/VoiceOver-Ausführung.

Die bereits eng angenommene native Buildreparatur auf `48db40ff163de70a89f584ea97f74f0945612923` wird nicht rückwirkend entwertet. Sie ist keine Gesamtintegration oder Releasefreigabe. Unabhängige Infrastrukturdiagnostik darf am unveränderten Kandidaten fortgesetzt werden: insbesondere die Windows-F:-Laufzeitgrenze des auf Ubuntu fehlgeschlagenen Recovery-Jobs untersuchen und unveränderte lokale Tests kandidatgebunden ausführen. Keine Änderung des Pfadguards, keine System-/Hermes-Runtimepatches, kein CI-Neustart, Merge oder Apple-Schritt daraus.

ZUSTAND bleibt IN_ARBEIT; keine Abschluss-/WARTEN-Meldung, da die Definition of Done nicht erfüllt ist. Der interaktive Chnobel-Cron bleibt aus.
