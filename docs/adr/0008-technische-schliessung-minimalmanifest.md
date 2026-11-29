# ADR 0008 – Technische Schliessung Minimalmanifest

Status: verbindlich – technische Schliessung und Minimalmanifest Phase0-03 angenommen; Umsetzung ausschliesslich25.D.1 autorisiert, Ausfuehrung auf Nutzerwunsch pausiert
Datum: 2026-11-29

## Autoritaet und unveraenderter Umfang

Der Auftraggeber hat nach Checkpoint `5d2d945488efd7c283a8bda6da0b20c6b4d241ab` genau eine zusaetzliche technische Revision Phase0-03 beauftragt. Sie betrifft ausschliesslich AR-P0-02-01 und AR-P0-02-02/RT-T01 aus ADR0007. Diese ausdrueckliche Erlaubnis ersetzt nur dessen bisher gesperrten technischen Freigabeweg. MASTERPROMPT einschliesslich Abschnitt25 und ADR0006 bleiben verbindlich. Didaktik, D08-Policy und alle uebrigen Inhalte werden nicht neu beraten; die bereits entschiedene D08-Policy aus ADR0007 bleibt unveraendert.

Der Originalauftrag und neue Rohbelege liegen unter `F:/ChnobelRuntime/specification/phase0-minimal-03/`, Sicherung ausschliesslich im privaten `chnobel-archiv`. Alte Fassungen, Runden, FAILs und Sollwerte werden nicht veraendert.

## Beauftragte technische Schliessung

1. **AR-P0-02-01:** RFC8785/JCS ist die verbindliche Serialisierung fuer alle Digests der neuen technischen Spezifikation, einschliesslich String-Escaping und ECMAScript-Zahlendarstellung. Nicht JCS-faehige Eingaben erhalten einen definierten eigenen Fehlercode und keinen Digest. Pflicht sind RFC-Testvektoren und eigene Grenzfaelle.
2. **AR-P0-02-02/RT-T01:** Externer Kandidat, Requestkandidat und jeder Ereigniskandidat muessen feldweise in Build, Inhalt, Regeln und Modell auf JCS-Normalform uebereinstimmen. Abweichungen erhalten Fehlerstufe, eindeutigen Code und RFC6901-Originalzeiger auf das erste abweichende Feld. Die Erstfehlerordnung ist deterministisch. Jeder Fehler verhindert jeden Fachbericht nach ADR0005/P2.1.

Die genaue technische Definition ist Gegenstand der neuen eingefrorenen Fassung, nicht durch diesen Auftrag bereits als korrekt bestaetigt. RFC8785 und RFC6901 sind vorgegebene externe Spezifikationen, kein selbst erfundener Ersatzstandard.

## Begrenztes Verfahren und Annahmebedingung

- Eine Revision Phase0-03, danach Freeze und eine unabhaengige Pruefrunde mit genau Architektur und Red-Team.
- Einzige Prueffrage: «Sind AR-P0-02-01 und AR-P0-02-02/RT-T01 vollstaendig und eindeutig geschlossen?»
- Nur zwei wertbare ACCEPT zur selben eingefrorenen Fassung erlauben die Minimalmanifestfreigabe und `implementationAuthorized=true`, ausschliesslich fuer25.D.1.
- Bei CHANGES_REQUIRED ist genau eine Korrektur dieser beiden Punkte mit einer Nachpruefung erlaubt. Danach Entscheid, keine weitere Beratung und kein neues Thema.
- Elternaufnahme nur Fassung, inhaltliche Vollstaendigkeit und Unabhaengigkeit nach25.C; pro Runde ein kompakter Index, Rohdaten privat.

## CI und weitere Reihenfolge

Separat autorisiert sind ausschliesslich Temp-Verzeichnisse und Umgebungsvariablen im Ubuntu-Recovery-Job, anschliessend ein Workflow-Neustart. Tests, Pfadguard, Produktcode und Sollwerte bleiben unveraendert. Ein notwendiger Runner-/Plattformwechsel oder Guardersatz ist damit nicht erlaubt. Ziel bleibt ein wirklich gruener Gesamtworkflow auf einem Kandidaten; leere und uebersprungene Pflichtjobs sind FAIL. Ein lokaler Windows-Erfolg ersetzt keinen Ubuntu-Nachweis und keine Integrationsfreigabe.

Pruefstand: Die erlaubte reine Ubuntu-Temp-/Umgebungsaenderung kann den unveraenderten F:-Drive-Guard nicht erfuellen. Auf dem unveraenderten Diagnosekandidaten48db40ff163de70a89f584ea97f74f0945612923 ergibt zudem der echte lokale Integrationswaechter erneut Exit1 wegen der drei archivierten FAILs. Beleg: `F:/ChnobelRuntime/diagnostics/recovery-ubuntu-env-02/verification.json`, SHA-256 `c5de1f619959946d5bb3071acdc39dd4c5201780a06f690122a5088c016699b0`. Kein neuer Ubuntu-Lauf, Workflowpatch oder Neustart. Diese Grenzen stehen weiterhin in BLOCKER.md; Manifestannahme ersetzt keine CI-Freigabe. Die weitere Ausfuehrung ist auf Nutzerwunsch pausiert.

Nach der Manifestfreigabe folgen die Kernfaelle in Swift und Referenz, Enthaltungstests fuer alle Rueckstellungen, native Tests, fremdes Code-Review, Merge nur ueber bestandene Gates sowie die fuenf Betriebsproben und der interne TestFlight-Durchstich. Apple-/Identitaetsblocker bleiben in BLOCKER.md; unabhaengige Arbeit laeuft weiter.

## Entscheid und gesicherte Nutzerpause

Die unveraenderte Fassung Phase0-03 ist angenommen: `F:/ChnobelRuntime/reviews/phase0-minimal-03-review01/freeze.json`, Roh-SHA256 `89f22a61287023511a9353919dde6699629ad2a2d8ab9ec42a212e6c88d559e5`. Architektur und Red-Team haben beide technischen Sperren vollstaendig und unbedingt mit ACCEPT geschlossen. Beide Abgaben sind nach25.C wertbar; die Elternaufnahme pruefte ausschliesslich Fassung, inhaltliche Vollstaendigkeit und Unabhaengigkeit. Keine semantische Selbstfreigabe, keine Korrektur/Nachpruefung erforderlich. Rundenindex: `steuerung/pruefindex/phase0-minimal-03-review01.json`.

`implementationAuthorized=true` gilt ausschliesslich fuer25.D.1 mit Enthaltungstests fuer alle16 bestehenden Rueckstellungen. `mergeAuthorized=false` und `releaseAuthorized=false` bleiben bestehen. Produkt-/Swift-/native-/CI-/Releaseausfuehrung fuer dieses Manifest ist NOT_RUN. Jede Rolle pruefte239 technische Vektoren und110 Fallbeziehungen; diese Dokumentpruefungen werden nicht als Produkttests addiert. D08-Policy/Didaktik bleiben unveraendert; erhaltene historische D08-Sollwerte werden nicht rueckwirkend angenommen. Die eingefrorenen Autorenbytes behalten unveraendert ihren historischen PROPOSED-Status; dieser gesonderte Entscheid traegt die Annahme.

Elternbeleg: `F:/ChnobelRuntime/verification/phase0-minimal-03-parent/eligibility.json`, SHA-256 `ec4a13b50a0fe4434d0966e674e9c3b51fb8f7d1a3300d17f78a16972dab94d1`. Annahme: `acceptance.json` im selben Verzeichnis, SHA-256 `58106498bad0dee2565a994d78a7d7f31cd2ef0636dd3b38731b2f4f2d08dec3`. Vollstaendige Rohabgaben privat bei `cb9836767958a5d7d101e8fcb47c01363b31ec73` (261 neue Rohdateien, Remote/Blobs geprueft); keine neuen Rohdaten im Produktrepository.

Auf ausdruecklichen Auftrag «Mach zum nöchsten commit dann pause»: nach diesem Checkpoint `BETRIEB: PAUSIERT_AUF_NUTZERWUNSCH`, `ZUSTAND: IN_ARBEIT`. Keine Implementierung gestartet; keine aktiven Subagenten oder offenen Ruecklaeufe. Cron26647d618052 bleibt aus. Keine automatische Fortsetzung; erst ein neuer ausdruecklicher Auftrag «Chnobel weiter» erlaubt den naechsten Ausfuehrungsschritt. Die Definition of Done ist nicht erfuellt; dies ist kein Abschluss-/WARTEN-Stand.
