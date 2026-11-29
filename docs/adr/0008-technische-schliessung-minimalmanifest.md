# ADR 0008 – Technische Schliessung Minimalmanifest

Status: neuer enger Freigabeweg durch ausdruecklichen Auftraggeberentscheid; technische Schliessung und Manifestfreigabe noch offen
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

Pruefstand: Die erlaubte reine Ubuntu-Temp-/Umgebungsaenderung kann den unveraenderten F:-Drive-Guard nicht erfuellen. Auf dem unveraenderten Diagnosekandidaten48db40ff163de70a89f584ea97f74f0945612923 ergibt zudem der echte lokale Integrationswaechter erneut Exit1 wegen der drei archivierten FAILs. Beleg: `F:/ChnobelRuntime/diagnostics/recovery-ubuntu-env-02/verification.json`, SHA-256 `c5de1f619959946d5bb3071acdc39dd4c5201780a06f690122a5088c016699b0`. Kein neuer Ubuntu-Lauf, Workflowpatch oder Neustart. Diese Grenzen stehen in BLOCKER.md; die technische Manifestrevision laeuft unabhaengig weiter.

Nach der Manifestfreigabe folgen die Kernfaelle in Swift und Referenz, Enthaltungstests fuer alle Rueckstellungen, native Tests, fremdes Code-Review, Merge nur ueber bestandene Gates sowie die fuenf Betriebsproben und der interne TestFlight-Durchstich. Apple-/Identitaetsblocker bleiben in BLOCKER.md; unabhaengige Arbeit laeuft weiter.

## Gegenwaertiger Entscheidungsstand

Phase0-03 ist als PROPOSED abgegeben und nach enger Elternaufnahme eingefroren: `F:/ChnobelRuntime/reviews/phase0-minimal-03-review01/freeze.json`, Roh-SHA256 `89f22a61287023511a9353919dde6699629ad2a2d8ab9ec42a212e6c88d559e5`. Fuenf Normdateien,110 erhaltene Faelle und239 technische Vektoren; die16 Autoren-Dokumentkontrollen/Exit0 sind keine Produkttests. Architektur und Red-Team sind unabhaengig unter `deleg_18456222` beauftragt; beide Voten stehen aus. Die einmalige Korrektur/Nachpruefung ist noch nicht verwendet. D08 und Didaktik bleiben geschlossen.

Abgabe und Reviewlaunch sind privat bei `0916c6bf702595455c2065ff06160827ab1558ad` gesichert (96 neue Rohdateien, Remote/Blobs geprueft); keine Rohdaten ins Produktrepository. `implementationAuthorized=false`, `mergeAuthorized=false`, `releaseAuthorized=false`. Dieser ADR dokumentiert den verbindlichen Auftrag und Freeze, **nicht** eine vorweggenommene technische Schliessung, bestandene CI oder Releasefreigabe. Hoechstens drei Subagenten; interaktiver Cron bleibt aus.
