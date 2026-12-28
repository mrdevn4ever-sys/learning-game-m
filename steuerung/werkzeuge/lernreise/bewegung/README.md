# Bewegungsprobe für die lokale Schreibvorschau

[Vergleich der drei Entwicklungsstände](../../../../docs/lehrplan/bewegung-58b57ad.json) · [Ergebnisprotokoll](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52227687715/job/161508006168) · [Bisherige Strichprobe](../striche/README.md)

## Was die Probe misst

Das Kind sieht nach dem Schreiben einen Vorschlag oder kann die Stelle selbst wählen. Ohne Bestätigung bleibt die Antwort offen. Die Probe prüft ausschliesslich diese Vorschau und die manuell ausgelöste Übernahme im Modell des Schreibblatts. Sie misst keine fachliche Leistung und keine automatische Benotung. Eine offene Stelle darf bei einer Folge weder entfallen noch als Null erscheinen.

| Eingabe | Fälle | Ausgangsstand | Mit Neigung und Überlappung | Zusätzlich mit rundem Fuss der Neun |
|---|---:|---:|---:|---:|
| Eine Ziffer im Zahlenfeld | 480 | 414 | 449 | 473 |
| Ziffer oder Zeichen im Rechenfeld | 720 | 650 | 685 | 709 |
| Ganze Folge | 288 | 227 | 282 | 282 |
| Gleiche 15 bei zwei Aufgabenbezügen | 96 | 96 | 96 | 96 |

Die Spalten enthalten die Anzahl richtiger Vorschläge. Der [direkte Vergleich](vergleich.py) reproduziert die 1’387 Vorschläge des [Ausgangsstands](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52226535624/job/161504334693) und prüft ihre Erhaltung einzeln. Nach dem [Zwischenschritt](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52226994613/job/161505818340) verbessert vor allem die Neun den Einzelwert. Im Endstand kamen gegenüber dem Ausgangsstand 59 Ziffern, 59 einzelne Zeichen im Rechenfeld und 55 ganze Folgen hinzu. Sieben einzelne Ziffern, elf Einzelzeichen und sechs Folgen blieben offen. Sämtliche sieben offenen Ziffern und alle sechs offenen Folgen traten im Fingerprofil auf. Bei den Folgen waren es fünfmal 8+7=15 und einmal 1+5=0. Letzteres ist absichtlich rechnerisch falsch. Das Modul soll Geschriebenes lesen.

In allen drei Ständen blieben 384 Gegenformen, 240 gesperrte Rechenzeichen, 48 leere Felder und 96 Folgen mit Lücken ohne Vorschlag. Auch 96 Spiegelungen von 2 und 5 blieben offen. Daraus folgt kein Urteil über Mengenverständnis. Die Probe fand keine Verwechslung und keinen unerwünschten Vorschlag.

## Herkunft und Verfahren

- Zwei getrennt beauftragte Agenten zeichneten [geneigte](geneigt.json) und [gerade](gerade.json) Grundpfade anhand der Zeichenliste ohne Zugriff auf die Erkennungsmodelle. Ein dritter lieferte [acht Gegenformen](gegen.json). Die Daten sind synthetisch. Es wurden keine Schriften von Personen erhoben.
- [Bewegung](bewegung.py) summiert zeitlich überlappende Teilbewegungen mit logarithmisch normalverteiltem Geschwindigkeitsverlauf. Die Dauer hängt von der Weglänge und dem Tempo ab. Die rechnerische Geräteschicht variiert Takt, seitliche Abweichung und Rundung. Das Stiftprofil verwendet 120, das Fingerprofil 60 Messungen pro Sekunde. Die Parameter sind Entwicklungsannahmen.
- Zwei Schreibweisen, zwei Eingabearten, drei Grössen, zwei Tempi und zwei Bedingungen für Messlücken ergeben 48 Profile zu je 51 Eingaben. Die Reihenfolge der Felder, Zeit, Position und erlaubte Zeichenart gelangen an den [Adapter](Eingang.swift). Referenzwert, Aufgabe und Profil verbleiben ausserhalb der Erkennung. In 48 Paaren stehen dieselben Striche der 15 einmal bei 3 × 5 und einmal bei 3 × 17.
- Die [Auswertung](pruefen.py) kontrolliert die vollständige Matrix und zwei bytegleiche Durchläufe pro Stand. Gegenüber dem ersten Stand sind Eingabe- und Referenzprüfsumme festgeschrieben. Jeder Verlust, unerwünschte Vorschlag oder falsche Wert bricht den Paarvergleich ab.

## Nachvollziehen

Die Befehle benötigen das Git-Repository mit beiden Quellständen, Python 3 und das in der Prüfung festgelegte lokale Docker-Image. Die Swift-Aufrufe laufen ohne Netzwerk. Aus dem Stammverzeichnis auf Linux ausführen.

```bash
p=steuerung/werkzeuge/lernreise/bewegung
stand=58b57add9f0e8c1e3cdc3cf7e9c2a0863de4fc51
python3 -B -m unittest discover -s "$p" -p test_bewegung.py -v
python3 -B "$p/pruefen.py" "$stand"
python3 -B "$p/vergleich.py" "$stand"
```

## Aussagegrenzen

Die Profile teilen Formen und Messdaten. Einzelzeichen tauchen erneut in Folgen auf. Die Ergebnisse waren bei der anschliessenden Entwicklung sichtbar. Damit ist diese Probe weder unabhängig noch verdeckt. Sie ist getrennt von den 2’074 Fällen der Strichprobe zu lesen. Sie liefert keine Fehlerschranke für echte Geräte oder Kinder. Die getrennte Abnahme, die echte iPad-Geste sowie der Versuch mit physischem Stift und Handballen bleiben offen.
