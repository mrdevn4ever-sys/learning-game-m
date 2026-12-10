# ADR 0009 – Windows-Runner für den Recovery-Job

Status: verbindlich durch ausdrücklichen Auftraggeberentscheid vom 2026-12-10

## Entscheidung

Nach Checkpoint `ace488af01609acb45cac2b91e4945aeb5f5a7aa` ist ausschliesslich der Recovery-Job für `windows-latest` freigegeben. Ein runner-eigenes temporäres Verzeichnis wird über `subst F:` oder einen gleichwertigen Mechanismus als echtes Windows-Laufwerk F: bereitgestellt. Die Laufzeit nutzt F:-basierte Tempverzeichnisse; der Lauf prüft die tatsächliche Windows-/Laufwerksemantik. Kein Plattform-Spoofing und kein Ersatz des Pfadschutzes. Die reale SUBST-Probe löst bei einem physischen C:/D:-Ziel auf dieses Laufwerk auf und erfüllt den unveränderten Guard nicht. Deshalb wird als gleichwertige Runnerlösung ein eigenes kleines temporäres VHD-Volume mit Laufwerksbuchstabe F: vorbereitet; vorhandene Volumes werden nicht verändert, angelegt und bereinigt wird nur das eigene Image. Auf dem Nutzerhost erfolgt keine Datenträgeränderung. Erst die echte CI-Pfadprobe und unveränderte Recovery-Suite können den Umgebungsnachweis liefern.

Diese Umgebungsfreigabe ersetzt nur die bisherige Ubuntu-Temp-Begrenzung aus ADR 0008. `contracts.py`, Recovery-Tests, Produktcode und Sollwerte bleiben für diesen Runnerwechsel unverändert. `review_gate.py` bleibt aktiv, bis ein neuer exakter Kandidat fremd abgenommen ist. Alte FAILs und historische Läufe bleiben unverändert. Ein übersprungener oder leerer Pflichtjob sperrt weiter.

## Ausführung und Grenzen

Der neue Workflowlauf wird an den aktuellen Quellkandidaten gebunden; Vorbereitung ist noch kein CI-PASS. Native Tests und fremdes Code-Review bleiben separate Gates. Die parallel ausdrücklich beauftragte Swift-/Referenzumsetzung gilt nur für Minimalmanifest Phase0-03, die neun Kernfälle aus MASTERPROMPT 25.D.1 und Enthaltung für alle 16 Rückstellungen. Diese ADR erteilt keine eigene Produkt-, Merge- oder Releasefreigabe.

Nach bestandenen Gates folgt die Reihenfolge aus 25.F: Merge nach main, fünf Betriebsproben, interner TestFlight-Durchstich. Fehlende Apple-/Identitätsvoraussetzungen bleiben in BLOCKER.md; unabhängige Arbeit läuft weiter. Höchstens drei Subagenten, Checkpoint vor Limit oder Nutzerpause; interaktiver Cron bleibt aus.
