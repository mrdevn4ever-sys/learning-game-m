# ADR 0006 – Verfahrensverschlankung

Status: verbindlich durch Auftraggeberentscheid vom 2026-11-28

## Entscheidung und Geltung

Der Auftraggeber hat im Dialog ausdrücklich die Ergänzung von MASTERPROMPT.md um Abschnitt 25 mit den Punkten B bis F angeordnet. Diese Verfahrensentscheidung ist unmittelbar verbindlich; sie braucht kein Gremiumsvotum und keine Prüfrunde. Andere geschützte Instruktionsdateien bleiben unverändert.

Massgebend ist MASTERPROMPT.md, Abschnitt 25. Die Änderung gilt auch für den Abschluss der bestehenden P02-Arbeit, ohne Neustart, Löschung oder Änderung des bisherigen Archivs. Historische Bewertungen bleiben erhalten; ihre aktuelle Wertbarkeit wird ausschliesslich nach Abschnitt 25.C beurteilt.

## Folgen

- Neue Rohartefakte bleiben unter F:/ChnobelRuntime/ und werden im privaten Repository chnobel-archiv gesichert, nicht im Produktrepository und nicht in chnobel-pruefung.
- Pro Prüfrunde erhält das Produktrepository nur einen kompakten Index mit Gegenstand, Fassung/SHA-256, Rolle, Ergebnis, höchstens 15 Befundzeilen sowie Rohdatenpfad/SHA-256.
- Elternprüfungen beschränken sich auf Fassung, inhaltliche Vollständigkeit und Unabhängigkeit. Form- und Captureabweichungen werden vermerkt, nicht als zusätzliche Ungültigkeitsgründe verwendet.
- Phase 0 umfasst die neun Kernfälle aus Abschnitt 25.D.1. Sonderfälle werden mit ID, Beschreibung und Quelle nach steuerung/phase1-sonderfaelle.md verschoben und erhalten je einen Test auf vorsichtige Enthaltung.
- Beratung ist auf eine Prüfrunde, eine Überarbeitung und eine zweite Prüfrunde begrenzt. Verbleibender Dissens wird gemäss Abschnitt 6.2 vorsichtig und umkehrbar entschieden und kurz festgehalten.
- Auf den P02-Abschluss folgt das eingefrorene, fremd geprüfte Minimalmanifest Phase 0; seine Implementierungsfreigabe gilt nur für Abschnitt 25.D.1. Native Buildreparatur kann parallel erfolgen.

## Unveränderte Grenzen

Keine Abschwächung von Produktgates, Tests oder Schwellen; kein Skip und kein leerer Pflichtlauf als Erfolg. Fremdes Code-Review, exakte Kandidatenbindung und Freigabebeleg vor Upload bleiben erforderlich. Alte FAILs und Sollwerte werden nicht rückwirkend geändert. Höchstens drei Subagenten; Checkpoint vor Limit oder Nutzerpause. Keine externen Personen; Schweizer Schreibweise. Phase 0 ist nicht die vollständige Definition of Done des Gesamtprodukts.
