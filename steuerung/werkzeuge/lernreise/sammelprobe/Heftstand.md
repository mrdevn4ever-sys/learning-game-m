# Neun ursprüngliche Reisehefttests vorab prüfen

Vor dem ersten Linux-Lauf mit Python 3.10 oder neuer im Arbeitsverzeichnis der Prüfwerkzeuge ausführen.
Als Argument dient die Wurzel der zu prüfenden App-Arbeitskopie.

```sh
python3 -I -B steuerung/werkzeuge/lernreise/sammelprobe/heftstand.py /pfad/zur/app
python3 -I -B steuerung/werkzeuge/lernreise/sammelprobe/test_heftstand.py
```

Die Vorprüfung liest ausschliesslich
`produkt/App/ChnobelUITests/ReiseheftUITests.swift` unter der angegebenen Wurzel.
Sie benötigt nur die Python-Standardbibliothek und greift weder auf Git noch auf
Netzwerk oder Uhrzeit zu. Die Arbeitskopie bleibt unverändert.

| Rückgabecode | Feste Ausgabe | Bedeutung |
| --- | --- | --- |
| 0 | `HEFTSTAND-V1 9` | Alle neun Methodentexte stimmen überein. |
| 1 | `HEFTSTAND-V1 ABGELEHNT` | Datei unlesbar, Form unbekannt, Methode nicht eindeutig oder Text verändert. |
| 2 | `HEFTSTAND-V1 AUFRUF` | Genau eine Wurzel angeben. |

Bei einer Ablehnung die Änderungen lokal mit der historischen Fassung vergleichen.
Weder Quelltexte noch Pfade erscheinen in der Ausgabe. Fehler gehen an stderr.

## Umfang und Grenzen

Die neun SHA256-Werte stammen aus der [historischen Datei](https://github.com/mrdevn4ever-sys/learning-game-m/blob/1ce15ff878cd82b2d4e39aab701671ce758a55f9/produkt/App/ChnobelUITests/ReiseheftUITests.swift) mit der in
`heftstand.py` genannten Prüfsumme. Jeder Vergleich umfasst die vier Leerzeichen
vor `@MainActor`, Attribut, Signatur, gesamten Körper und den Zeilenumbruch
nach der schliessenden Methodenklammer. Jede Kennung darf im Quelltext genau
einmal vorkommen. Leerzeichen, Kommentare innerhalb der Methode und die
Unicode-Schreibweise bleiben erhalten.

Die Prüfung akzeptiert bis zu 512 KiB UTF-8 mit LF und die bekannten
Klassen- und Methodenformen. Mehrdeutige Namen, zusätzliche Attribute,
Blockkommentare, mehrzeilige Zeichenketten, bedingter Code in der
Reiseheftklasse sowie symbolische Links unter der Wurzel führen zur Ablehnung.
Auch gültige neue Swift-Formen können deshalb eine Prüfung von Hand erfordern.

Die Prüfung vergleicht keine Helfertexte oder anderen Testkörper mit einem
historischen Stand. Insbesondere können geänderte Starthelfer das Laufverhalten
beeinflussen. Swift-Parser, vollständige Linux-Prüfung, Xcode und iPad-Tests
bleiben erforderlich. Das Ergebnis erteilt keine Freigabe.
