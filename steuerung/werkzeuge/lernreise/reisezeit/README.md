# Tageslimit im Reiseheft

Aus der Git-Wurzel mit lokaler Historie, Python 3.10 oder neuer und Swift 6 unter Linux oder macOS ausführen.

```sh
python3 -I -B steuerung/werkzeuge/lernreise/reisezeit/pruefen.py
```

Mit `--swiftc /pfad/zu/swiftc` lässt sich der Compiler wählen. Das Skript liest die vollständige `Reisezeit.swift` aus `3f7c3a892f2c9d4072d3edacf01415617c6cec0c`, kontrolliert Dateimodus und SHA-256 und kompiliert die unveränderten Bytes neben `Probe.swift` in einem temporären Verzeichnis.

Neun Fälle prüfen feste Sollwerte. Die Zürcher Tagesgrenzen liegen am 29. März 2026 bei 23 Uhr UTC des Vorabends und 22 Uhr UTC des Abends, am 25. Oktober bei 22 und 23 Uhr UTC. Die Zeitumstellung selbst gibt kein neues Budget. Weitere Fälle prüfen Tagessprung, Rückstellung, Pausen, letzte Teilsekunden und Sperre, drei getrennte Zeitkonten und Limitwechsel.

Für den Neustart speichert ein Prozess den synthetischen Stand nach 2,5 aktiven und 5 vorgebuchten Sekunden und beendet sich unmittelbar mit `_exit(73)`. Der Folgeprozess muss 292,5 von 300 Sekunden vorfinden. Bei abweichenden Werten, fehlenden oder doppelten Fällen scheitert die Probe. Die JSON-Ausgabe enthält keine Profilinhalte.

Diese Entwicklungsprobe prüft die reine Zeitlogik. Die Zuordnung zu Bildprofilen in der App, der iPad-Lebenszyklus und der Dateischutz bleiben offen. Sie erteilt keine Freigabe.
