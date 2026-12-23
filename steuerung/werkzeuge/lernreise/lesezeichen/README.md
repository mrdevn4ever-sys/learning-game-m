# Lesezeichen und Reisezeit

Aus der Git-Wurzel mit Python 3.10 oder neuer, Swift 6 und lokaler Historie ausführen.

```sh
python3 -I -B steuerung/werkzeuge/lernreise/lesezeichen/pruefen.py
```

Bei Bedarf den Swift-Compiler über `--swiftc /pfad/zu/swiftc` angeben. Das Skript findet `Probe.swift` neben seiner eigenen Datei und kann dort auch ausserhalb des Repositorys liegen. Es liest die vier festgelegten Quellfassungen mit Git, prüft den Dateimodus und die jeweiligen SHA-256-Werte und verwendet ein neues temporäres Verzeichnis. Die Arbeitskopie bleibt unberührt.

Die ersten beiden Programme erzeugen künstliche Lesezeichen mit dem ursprünglichen Swift-Code. Der Stand `7fd31fc` speichert Profil und Seiten. Der Stand `4f8bc66` speichert zusätzlich die gewählten Reisewege. Das dritte Programm liest beide Formate mit den Quellen aus `452fbf011a1b796d87c475906e33c84801e27fc9`. Geprüft werden drei Profile, ihre Seiten und Wege, die neuen Vorgaben, der Zeitverbrauch bei Pause und erneutem Laden, unverändert erhaltene fehlerhafte Dateien sowie die kurzen und langen Tage beim Wechsel der Schweizer Sommerzeit.

Die Ausgabe auf stdout enthält alle 15 erwarteten Fälle, die Quellbindungen und die verwendete Compilerversion. Fehlende, doppelte oder unerwartete Fallnamen und fehlerhafte Prüfschritte führen zu einem Fehlerstatus.

Die Probe ersetzt den Speicherort durch einen temporären Ordner und den SwiftUI-Farbtyp durch einen Platzhalter. Sie prüft den unveränderten Abschnitt von `Reiseprofil` bis einschliesslich `Lesezeichen` sowie die vollständige `Reisezeit.swift`. Eine iPad-Ausführung, der Schutz durch Gerätecode und Dateiverschlüsselung, die laufende Zeiterfassung der Oberfläche sowie ein echter Prozessabbruch bleiben separat zu prüfen.
