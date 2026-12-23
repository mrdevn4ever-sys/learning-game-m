# Offene Strichprobe für Chnobel

Die Probe ruft die echten Swift-Module InputKit und RecognitionKit über StrokeInput auf. Sie prüft geometrische Vorschläge und die getrennte Bestätigung im SymbolSheet. Es gibt weder eine automatische Bewertung noch eine Aufgabenvorgabe an die Erkennung. Alle Striche sind hier selbst entworfene, öffentliche Entwicklungsbeispiele.

## Wiederholen

Im Repository-Stamm mit lokal vorhandenen Git-Objekten, Python ab 3.10 und Swift 6 ausführen. Es werden keine Daten heruntergeladen. Das Programm baut beide Module aus den Git-Blobs des jeweiligen Commits in einem temporären Ordner. Änderungen im Arbeitsbaum fliessen nicht in die Produktquellen ein. Nur geprüfte lokale Commits verwenden, da ihr Swift-Code ausgeführt wird.

```bash
python3 steuerung/werkzeuge/lernreise/striche/replay.py
python3 steuerung/werkzeuge/lernreise/striche/replay.py --vergleich 7e384fdaf22fe0c39695bd23450c5bbd6b675f80 --details
```

Bei einem externen Werkzeugordner kann die Repository-Wurzel über `--repo` angegeben werden. Die Ausgabe ist JSON einschliesslich Quellhashes, Swift-Version und Prüfsumme der Ergebniszeilen. Mit `--details` enthält jede Zeile Art, Variante, Fallname, Soll, Ist und Status. Ein Unterstrich steht für eine fehlende Lesart. Fehlende Zählerschlüssel bedeuten null. Die Untergruppen in `aufteilung` überlappen sich.

Jedes Programm läuft zweimal. Abweichungen, fehlende, unbekannte oder doppelte Fälle, widersprüchliche Sollwerte und falsche oder unerwünschte Vorschläge führen zum Abbruch mit Fehlerstatus. Die Änderung einer bereits erkannten Ziffer gegenüber DigitReader und eine automatisch übernommene Korrektur verletzen eigene Swift-Zusicherungen. Die offene Probe setzt keine Freigabeschwelle für die Häufigkeit von Vorschlägen. Auch bei erfolgreicher Ausführung müssen die Enthaltungen ausgewertet werden. Der Vergleich weist geänderte Lesarten unter `wechsel` aus.

## Festgelegte Eingaben

- Formen.swift enthält zwei eigene Formen pro Zeichen, eckige Streckenzüge und runde Bögen oder Ovale. Dazu gehören eine Eins mit und ohne Aufstrich, eine offene und eine geschlossene Vier, zwei Schreibweisen der Sieben und eine Acht aus zwei Schleifen.
- Je Zeichen gibt es 48 Kombinationen aus zwei Stilen, zwei Werkzeugprofilen, drei Nenngrössen von 36, 92 und 165 Punkten, zwei Richtungen und zwei Abtastungen. Beim Umkehren wechseln Strichfolge und Laufrichtung gemeinsam.
- Die synthetischen Profile Stift und Finger verwenden 120 und 60 Messungen pro Sekunde sowie sinusförmige Abweichungen mit Amplituden von 0,20 und 1,30 Punkten. Die Geschwindigkeit variiert über der Bogenlänge. Bei Aussetzern fehlen die inneren Abtastwerte an den Positionen 4 und 5 modulo 11. Dies sind gesetzte Rechenparameter.
- Der Ziffernmodus erhält dieselben Ziffern wie der gemischte Modus. Im Ziffernmodus sind die fünf Operatoren Gegenproben. Die Folgen 15, 51, 01, 304, 8+7=15 und 1+5=0 bewahren den geschriebenen Text unabhängig vom Recheninhalt. Pro Feld wird ein Zeichen erwartet. Eine fehlende Lesart lässt die ganze Folge offen.
- Die fünf unklaren Formen pro Variante umfassen Schrägstrich, Doppelstrich, versetzte Balken, Winkel und abgebrochene Form. Weitere Fälle enthalten Lücken, Zeitfehler, ungültige Messwerte, zu viele Striche oder Punkte und leere Eingaben.
- Die absichtlich eingesetzte Vorschau 16 wird im SymbolSheet vor der Bestätigung zu 15 berichtigt und anschliessend neu gezeichnet. Diese Zustandsprobe zählt separat.

## Messung unter Swift 6.3.1 auf Linux x86_64

Ausgangsstand `452fbf011a1b796d87c475906e33c84801e27fc9`, Vergleich `7e384fdaf22fe0c39695bd23450c5bbd6b675f80`. Der Nenner enthält jede vorab definierte Variante einschliesslich aller offenen Lesarten.

| Aufgabe | Fälle | Richtig vorher | Richtig danach | Offen danach |
|---|---:|---:|---:|---:|
| Nur Ziffern | 480 | 407 | 430 | 50 |
| Ziffern und Operatoren einzeln | 720 | 607 | 657 | 63 |
| Ganze Folgen | 288 | 146 | 175 | 113 |
| Davon 15 | 48 | 34 | 37 | 11 |
| Davon 51 | 48 | 34 | 37 | 11 |

Beide Stände lieferten in diesen Gruppen keine falsche Lesart. Alle 586 Gegenproben blieben auf beiden Ständen ohne Vorschlag. Dazu gehören 240 gesperrte Operatoren, 240 unklare Formen, 96 Lücken, sieben fehlerhafte Eingaben und drei Leerfälle. Insgesamt sind es 2'074 Prüfzeilen je Stand. Ganze Folgen verwenden dieselben Striche erneut. Diese Zahlen dürfen daher weder als unabhängige Beobachtungen addiert noch auf Kinder übertragen werden.

Befund.swift misst nach der Erkennung ausgewählte Formmerkmale der offenen gemischten Einzelfelder. Am Ausgangsstand haben 24 Achten zwei Schleifen, für die nur eine durchgehende Vorlage vorhanden war. Bei 14 Einsern ist die Fusslinie zu lang. 21 Nullen liegen ausserhalb der Ovaltoleranz. 40 kleine Fingeroperatoren überschreiten die zulässige Weglänge, davon 30 auch die Querabweichung. 14 weitere Fälle sind keiner dieser Gruppen zugeordnet. Die Diagnose beobachtet die Originalstriche und liefert Hinweise auf Ursachen. Sie liest keine internen Entscheidungen des Erkenners aus.

## Grenzen

Der Vergleich nutzt dieselben offenen Beispiele, anhand derer die Weiterentwicklung erfolgte. Damit bleibt die unabhängige Abnahme offen. Die zwei Zeichenstile teilen einen Abtaster und sind keine unabhängig validierten Grundlagen. Das Programm misst weder echte Finger- oder Stiftbewegungen noch die PencilKit-Umwandlung, die iPad-Oberfläche, Hardwarelatenz oder das Verhalten von Kindern. Aus null beobachteten Fehlvorschlägen ergibt sich hier keine belastbare obere Fehlergrenze. Die Zielwerte für automatische Bewertung und Fehlbewertungen aus Abschnitt 12 des Masterprompts bleiben unbewiesen.
