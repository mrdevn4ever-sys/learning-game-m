# Ausgeführte und abgebrochene iPad-Jobs unterscheiden

Die lokale Auswertung erklärt den gemeldeten Zustand der Jobs einer öffentlichen iPad-Diagnose. Ein fehlgeschlagener Schritt kann beispielsweise ein Build, ein Test oder ein Vergleich der Ergebnislisten sein. Den betreffenden Schritt und sein Protokoll einzeln prüfen. Ein abgebrochener Job ohne Runnerzuweisung und ohne Schritte liefert kein Testergebnis. Ein erfolgreich gemeldeter Job ist ebenfalls kein Nachweis für die fachliche Richtigkeit oder eine TestFlight-Freigabe.

Die Eingabe ist ein JSON-Array. Pro Lauf enthält es unter `lauf` den abgeschlossenen GitHub-Lauf und unter `aufträge` das vollständige Objekt mit `total_count` und `jobs` aus der zugehörigen Jobs-Abfrage. Alle Jobseiten zuerst zusammenführen. Für eine Diagnose den betreffenden Versuch wählen. Derselbe Lauf darf in der Liste nur einmal vorkommen. Das Werkzeug akzeptiert nur Zweige mit dem Präfix `ci/ipad-`. In jeder Zuordnung werden Laufnummer, Versuch und Workflow-Commit geprüft. Für den Produktstand ist zusätzlich die in der Workflowdatei festgeschriebene Quelle zu vergleichen.

```bash
python3 -B -m unittest discover -s steuerung/werkzeuge/lernreise/sammelprobe
python3 -B steuerung/werkzeuge/lernreise/sammelprobe/laufstand.py ipad.json
```

Die Auswertung ist lokal, liest die übergebene Datei und schreibt nur auf die Standardausgabe. Sie startet keine Wiederholung, verändert keine Jobs und entscheidet nicht über die Freigabe. Die [erste Auswertung](../../../../docs/lehrplan/lernwegwechsel-d8ce758.json) unter `ausgeführt.laufstand` enthält die Job- und Laufnummern der betroffenen Fälle.
