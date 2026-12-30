# iPad-Start und vollständige Testreihe gemeinsam prüfen

Das lokale Programm [ipad.py](ipad.py) verbindet für den Produktstand e0dc341 die [neun Start- und Eingabeproben](../ipadfolgen/vorlagen/start-e0dc341.yml) mit der [Gesamtprüfung](../ipadfolgen/vorlagen/ipad-e0dc341.yml). Die Gründe für die Reihenfolge stehen im [Befund](../../../../docs/lehrplan/startbefund-d8ce758.md). Der Aufruf löst keinen GitHub-Lauf aus.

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
python3 -B "$werk/ipad.py" --zweige zweige.txt --offen offen.txt --vorlagen bisher
```

Die Standardauswahl ist e0dc341. Für 51538bc gilt `--produkt 51538bc9b1337143e885f8f3379b1afb3d393b9d`. Für 291381d gilt `--produkt 291381d32ec0b656323e50484a0f35b21f28cbb9`. Für 63270ea gilt `--produkt 63270eae79bf05c5ea47e69e6b8e82dd882e063b`. Für 958524c gilt `--produkt 958524c65a301ca3d6368dc76a0aa25eae0d0587`. Für b61f8d9 gilt `--produkt b61f8d91ab356ec1375c4070b7b742a3a676863f`. Für bbddd3d gilt `--produkt bbddd3d93d5b96e2140c48601b9d9ac2d34a8fc5`. Für 35f1d9d gilt `--produkt 35f1d9d04eacead7839d51073be0e43023eddd5a`. Für f829728 gilt `--produkt f829728fb694be15a6850332557081714458d700`. Für a3af9aa gilt `--produkt a3af9aa77acbf4d4545c7fb4367a96de6b8091ea`. Für b80cd9f gilt `--produkt b80cd9f348cbc4855338133341d3cdae556a2119`. Für 7ad8d38 gilt `--produkt 7ad8d38ae41125924b357dac50f223d1d7aa9a64`. Der ältere Stand ist über `--produkt d8ce7580691f3d5f31d9c05a2ab85ca6ffeb0881` verfügbar. Eine Probe des einen Stands kann nicht mit der Testreihe des anderen verbunden werden.

In `zweige.txt` stehen alle vorhandenen und geplanten iPad-Diagnosezweige mit `ci/ipad-`, je einer pro Zeile. Auch frühere Läufe gelöschter Zweige und geplante Einzelprüfungen beim Erstellen der Liste berücksichtigen. In `offen.txt` stehen die Laufnummern der noch offenen iPad-Aufträge. Diese Datei ist nur bei nachweislich leerer Warteschlange leer. Im Ordner `bisher` liegt für jeden gelisteten Zweig dessen Workflowdatei aus dem jeweiligen Commit. Für mehrere Fassungen desselben Zweigs alle Fassungen mit verschiedenen Dateinamen ablegen. Der Ordner darf ausschliesslich YAML-Dateien enthalten. Die Prüfung liest pro Datei den Zielzweig unter `on.push.branches`. Bei fehlender Zuordnung, einem unerwarteten Zweig oder einer unlesbaren Datei bricht sie ab. Die Eingaben werden lokal bereitgestellt. Das Programm kann fehlende oder veraltete Einträge nicht selbst feststellen. Vor einem tatsächlichen Start die GitHub-Daten und bereits vorliegende Ergebnisse für dieselben Quellen erneut vergleichen.

Die Standardausgabe bleibt bei offenen Aufträgen, einer fehlenden Zweigliste, einer abweichenden Eingabevorlage oder einem bekannten Zweignamen der gemeinsamen oder einer der beiden getrennten Prüfungen leer. Bei Erfolg enthält sie die gemeinsame Vorlage für genau einen inhaltsabhängigen Diagnosezweig. Für einen anderen Produktstand die zwei vollständigen Vorlagen und die Quellbindungen neu prüfen. Die gekoppelten SHA-256-Werte beziehen sich auch auf sämtliche eingebetteten Programme.

Der Vergleich berücksichtigt die Ausführungsplattform und die vollständige Schrittfolge mit den festen Referenzen für App und Werkzeuge. Ein bereits vorhandener einzelner Job sperrt die Ausgabe auch bei geändertem Zweig-, Workflow-, Job- und Schrittnamen. Unterschiedliche Befehle, Plattformen und Referenzen erfordern weiterhin eine eigene Beurteilung. Der Vergleich weist keine semantische Gleichheit verschieden formulierter Programme nach. Es gibt keine automatische Verbindung mit GitHub.

## Start und Fehlerauswertung für e0dc341

Die [Fehlerspur](../ipadfolgen/startspur.py) gehört zur Gruppenprüfung. HEFTSTART-V1 enthält bei Abbruch, Auslassung oder Fehler höchstens die 36 letzten fest benannten Startschritte. Die Position zählt nach dem Sollinventar der jeweiligen Gruppe, zuerst Speicherfälle und danach Bedienfälle. Eine leere Liste belegt weder einen erfolgreichen Start noch einen Absturz. Manche Testwege erzeugen keine Startmarken.

FEHLERBAUM-V1 enthält bei einem Xcode-Fehlercode die verfügbaren Zähler für das gewählte Gerät und die zugeordneten Positionen. Fehlende, doppelte, unbekannte und übersprungene Einträge werden getrennt ausgewiesen. Der Status im Fehlerbaum ist eine Einzelbeobachtung. Der Job bleibt gesperrt und schreibt keinen Erfolgsbeleg, auch wenn alle enthaltenen Fälle Passed melden. Bei einem Hänger ohne Ergebnisbündel steht nur die letzte beobachtete Startphase zur Verfügung.

## Wiederaufnahme bei e0dc341

Der [Test der Startaufrufe](../ipadfolgen/tippweg.py) prüft die gemeinsame Startfunktion und die Reihenfolge von Aufruf, Startbereitschaft und direktem Tippen. Er setzt testweise jede der 54 Stellen einzeln auf eine ungesicherte Suche zurück. Hinzu kommen vier Veränderungen der gemeinsamen Funktion. Beim ersten Öffnen der leeren Lernreise wird die Klassenauswahl geprüft. Nach einem Neustart darf sich auch eine offene Aufgabe melden. Die Rückwege aus Profilwahl und Schreibblatt starten die App nicht erneut.

## Grenzen

Die Reihenfolge ist lokal geprüft. Sie ändert keine bestehenden oder wartenden GitHub-Läufe. Die Vorlagen enthalten weder eine Zusammenführung noch eine TestFlight-Abgabe. Sie beurteilen keine Lernwirkung. Die geschützten Prüfungen auf dem Hauptzweig bleiben eigenständig.
