# iPad-Start und vollständige Testreihe gemeinsam prüfen

Das lokale Programm [ipad.py](ipad.py) verbindet für den Produktstand b80cd9f die [neun Start- und Eingabeproben](../ipadfolgen/vorlagen/start-b80cd9f.yml) mit der [Gesamtprüfung](../ipadfolgen/vorlagen/ipad-b80cd9f.yml). Die Gründe für die Reihenfolge stehen im [Befund](../../../../docs/lehrplan/startbefund-d8ce758.md). Der Aufruf löst keinen GitHub-Lauf aus.

## Ablauf

1. Die Pakete und der unsignierte Gerätebau müssen erfolgreich sein. Bei einer fehlenden Runnerzuweisung ist keine Ausführung belegt.
2. Die neun Einzelproben laufen nur nach Erfolg des ersten Jobs. Die Kontrolle des Produktbaums, die Vorversion für den Quellenvergleich, die Zeitgrenzen und die Negativfälle für gesperrte Profile bleiben erhalten.
3. Erst bei erfolgreichem Einstieg darf eine der elf Gruppen starten. Ein Fehler in einer bereits begonnenen Gruppe lässt die übrigen Gruppen weiterlaufen. Die bestehende Begrenzung auf drei parallele Gruppen bleibt erhalten.
4. Sobald mindestens eine Gruppe ausgeführt wurde, wertet der Schlussjob bei einem nicht abgebrochenen Lauf die Ergebnisse aller elf Gruppen aus. Er akzeptiert weiterhin nur die 318 vorgeschriebenen Testidentitäten für genau diesen Versuch. Die neun vorherigen Tests ersetzen dabei keinen Treffer. Die Ergebnisliste enthält ausschliesslich die elf Gruppen. Wenn alle elf übersprungen wurden, wird auch der Vergleich übersprungen. Eine fehlgeschlagene Vorprüfung bleibt rot.

## Lokal nachprüfen

Python ab 3.10, PyYAML und für die Shellprüfung Bash verwenden. Im Projektverzeichnis ausführen.

```bash
werk=steuerung/werkzeuge/lernreise/sammelprobe
python3 -B -m unittest discover -v -s "$werk"
python3 -B "$werk/ipad.py" --zweige zweige.txt --offen offen.txt
```

Die Standardauswahl ist b80cd9f. Für 7ad8d38 gilt `--produkt 7ad8d38ae41125924b357dac50f223d1d7aa9a64`. Der ältere Stand ist über `--produkt d8ce7580691f3d5f31d9c05a2ab85ca6ffeb0881` verfügbar. Eine Probe des einen Stands kann nicht mit der Testreihe des anderen verbunden werden.

In `zweige.txt` stehen alle vorhandenen und geplanten iPad-Diagnosezweige mit `ci/ipad-`, je einer pro Zeile. Auch frühere Läufe gelöschter Zweige und geplante Einzelprüfungen beim Erstellen der Liste berücksichtigen. In `offen.txt` stehen die Laufnummern der noch offenen iPad-Aufträge. Diese Datei ist nur bei nachweislich leerer Warteschlange leer. Beide Eingaben werden lokal bereitgestellt. Das Programm kann fehlende oder veraltete Einträge nicht selbst feststellen. Vor einem tatsächlichen Start die GitHub-Daten und bereits vorliegende Ergebnisse für dieselben Quellen erneut vergleichen.

Die Standardausgabe bleibt bei offenen Aufträgen, einer fehlenden Zweigliste, einer abweichenden Eingabevorlage oder einem bekannten Zweignamen der gemeinsamen oder einer der beiden getrennten Prüfungen leer. Bei Erfolg enthält sie die gemeinsame Vorlage für genau einen inhaltsabhängigen Diagnosezweig. Für einen anderen Produktstand die zwei vollständigen Vorlagen und die Quellbindungen neu prüfen. Die gekoppelten SHA-256-Werte beziehen sich auch auf sämtliche eingebetteten Programme.

## Grenzen

Die Reihenfolge ist lokal geprüft. Sie ändert keine bestehenden oder wartenden GitHub-Läufe. Die Vorlagen enthalten weder eine Zusammenführung noch eine TestFlight-Abgabe. Sie beurteilen keine Lernwirkung. Die geschützten Prüfungen auf dem Hauptzweig bleiben eigenständig.
