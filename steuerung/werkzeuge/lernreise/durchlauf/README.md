# Runden durch alle Klassen

Das Skript liest die Swift-Quellen von TaskEngine aus dem Commit `3f7c3a892f2c9d4072d3edacf01415617c6cec0c`. Im Repository mit verfügbarer Git-Historie, Python und Swift 6 starten.

```sh
python3 -I -B steuerung/werkzeuge/lernreise/durchlauf/pruefen.py
```

Für jede Kombination von Kanton und Klasse werden die verfügbaren Fächer und sechs Zusatzrunden mit einer im Prüfprogramm festgelegten Liste verglichen. Die Runden verteilen sich auf drei synthetische Bildprofile mit gemeinsamer Ablage. Jede Runde beginnt mit einer absichtlich falschen Wahl. Nach Tipp, Pause und erneutem Laden muss die unbestätigte Wahl erhalten bleiben. Die erste Karte wird korrigiert, die zweite falsch und die letzte richtig abgegeben. Der Test erwartet genau die ersten beiden Karten in der Wiederholung. Jede Antwort wird dort ohne Tipp korrigiert. Ein zweiter Abgabeversuch darf nie einen weiteren Eintrag erzeugen.

Das Programm prüft nach jeder Runde den gespeicherten Verlauf und den Bericht. Nach dem Löschen des Lernreisejournals muss ein Export mit dem alten Stand scheitern. Die übrigen Journale müssen unverändert lesbar bleiben. Alle Dateien entstehen in einem eigenen temporären Verzeichnis.

Unter Swift 6.3.1 auf Linux bestanden 192 Fachrunden und 192 Wiederholungen mit 960 bestätigten Antworten und 4’821 gespeicherten Schritten. Die Eingabefolge nutzt die Antwortschlüssel im Produkt. Die Prüfung zeigt den korrekten Ablauf, sie bewertet die fachlichen Lösungen nicht unabhängig. Die Prüfsummenfunktion ist ein synthetischer Platzhalter. Oberfläche, Gerätecode, Schlüsselbund und physischer Dateischutz sind nicht Gegenstand dieses Durchlaufs.
