# Ausgeführte und abgebrochene iPad-Jobs unterscheiden

Die lokale Auswertung trennt den technischen Laufbefund vom Start der iPad-Prüfungen. `befund` und `schrittfehler` zeigen auch einen gescheiterten Schlussvergleich an, wenn keine Prüfgruppe gestartet ist. Das zusätzliche Objekt `pruefausfuehrung` beschreibt ausschliesslich den ausgewählten Versuch.

| `status` | `grund` | Erforderliche Beobachtung |
| --- | --- | --- |
| `nicht_gestartet` | `keine_zuteilung` | Mindestens ein Job wurde abgebrochen, alle übrigen wurden abgebrochen oder übersprungen. Keiner hatte eine Runner-ID oder Schritte. |
| `nicht_gestartet` | `nur_abgleich` | `pakete` wurde ohne Zuteilung abgebrochen. Alle elf Folgen und ein eventuell vorhandener `einstieg` wurden ohne Zuteilung und ohne Schritte übersprungen. Nur die `vereinigung` lief. Ausschliesslich der Abgleich der Testidentitäten schlug fehl. |
| `ungeklaert` | `null` | Alle anderen Fälle, auch gemischte Gruppen und erfolgreiche Jobs. Ob einzelne Tests liefen, lässt sich erst mit den Testprotokollen und Ergebnisbündeln beurteilen. |

`uebersprungen` enthält die sortierten Job-IDs mit `skipped`, leerer Schrittliste und Runner-ID `null` oder `0`. Unter `abgleich` steht nur im Fall `nur_abgleich` die ID des Schlussjobs, sonst `null`. Die Erkennung setzt eindeutige Jobnamen und die bekannten, abgeschlossenen Schritte für Einrichtung, Quellenprüfung, Vergleich und Aufräumen voraus. Andere Schritte im Schlussjob lassen den Prüfstart offen. Die Auswertung kann die übergebenen Metadaten und die tatsächlichen Befehle hinter den Schrittnamen nicht unabhängig bestätigen.

Bei einem bereits beendeten Job nennt `ohneEndstand` die Schritte, für die GitHub keinen Abschluss meldet. Der letzte Schrittstatus kann zum Beispiel noch `in_progress` sein. Der Job läuft deshalb nicht weiter. Ein davor abgeschlossener roter Schritt bleibt separat unter `schrittfehler` stehen. Erst ein zusätzlicher GitHub-Hinweis kann einen Verbindungsverlust belegen. Beim [Intel-Auftrag vom 30. Dezember](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52764742965/job/163314184757) trafen beide Befunde zusammen. Die neun Einzelresultate lassen sich daraus nicht bestimmen.

Die Eingabe ist ein JSON-Array. Pro Lauf enthält es unter `lauf` den abgeschlossenen GitHub-Lauf und unter `aufträge` das vollständige Objekt mit `total_count` und `jobs` aus der zugehörigen Jobs-Abfrage. Alle Jobseiten zuerst zusammenführen. Für eine Diagnose den betreffenden Versuch wählen. Derselbe Lauf darf in der Liste nur einmal vorkommen. Das Werkzeug akzeptiert nur Zweige mit dem Präfix `ci/ipad-`. In jeder Zuordnung werden Laufnummer, Versuch und Workflow-Commit geprüft. Für den Produktstand ist zusätzlich die in der Workflowdatei festgeschriebene Quelle zu vergleichen.

```bash
python3 -B -m unittest discover -s steuerung/werkzeuge/lernreise/sammelprobe
python3 -B steuerung/werkzeuge/lernreise/sammelprobe/laufstand.py ipad.json
```

Das Werkzeug liest die Datei lokal und schreibt die Ergebnisse auf die Standardausgabe. Es startet keine Wiederholung und verändert keine Jobs. `freigabe` bleibt immer `false`. Für eine interne TestFlight-Freigabe sind gesonderte Nachweise erforderlich.
