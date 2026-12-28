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

## Offene Vergleichsmessung vom 27. Dezember 2026

Swift 6.2, Linux x86_64. Direkte Kompilierung beider Arbeitskopien mit denselben offenen Formen und denselben 2’074 Schlüsseln, jeweils zweimal identisch. Die Messung lief ohne Git-Bindung. Die Vorschau darf nur bestätigen lassen, nie eigenständig bewerten. Nicht eindeutig gelesene Felder bleiben leer.

| Gruppe | Gesamt | Zuvor richtig | Jetzt richtig | Weiterhin offen |
|---|---:|---:|---:|---:|
| Ziffern | 480 | 430 | 470 | 10 |
| Einzelzeichen samt Operatoren | 720 | 657 | 703 | 17 |
| Vollständige Folgen | 288 | 175 | 266 | 22 |

Bei allen 586 Gegenproben blieb ein Vorschlag aus. Es wurde keine bisher richtige Lesart verloren. Die Ergebniszeilen tragen vor der Änderung SHA-256 `bb2e55d7b8c5b5b2deb3ca8d0af910e50d362721ff8cdc1a4f35e476b289a34f` und danach `6291cbcb4017daab4e552b6d9092d99f5c7483b6f206bc87be18bf05f999d4ba`. Die neuen Gegenproben in [StrokeSamplingTests](../../../../produkt/Packages/Tests/RecognitionKitTests/StrokeSamplingTests.swift) prüfen die zusätzliche Geometrie. Die Messung gilt nur für diese synthetischen Formen. Die unabhängige Gruppenprüfung, statistische Obergrenze und Apple-Gerätetests sind nicht erledigt.

## Strichvergleich am 28. Dezember 2026

Die [ersten sieben zusätzlichen Pakettests](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52223361793/job/161494231878) liefen erfolgreich. In einem getrennten Schritt scheiterte der Aufruf des Vergleichsprogramms, weil das Swift-Containerabbild kein Python enthält. Die [zweite Ausführung](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52224045353/job/161496424113) führte die beiden Swift-Programme ohne Netz im Container aus und wertete sie mit Python auf dem Runner aus. Der Stand 64c9bec fiel bei der Prüfung gegen ee5493f durch. Zwei kleine Einsen mit dicht abgetasteter Fingerbewegung blieben offen. Dadurch fielen auch sechs vollständige Folgen aus. Von 480 Ziffern wurden 468, von 720 gemischten Zeichen 701 und von 288 Folgen 260 richtig vorgeschlagen.

Für den erneuten Vergleich bleiben die ursprünglichen Formen, die Fallliste und die Auswertung unverändert. Es kommen dieselben öffentlichen Striche in beiden Git-Ständen zum Einsatz. Das Programm prüft alle 2’074 Sollwerte in der ursprünglichen Reihenfolge, die identische Wiederholung auf demselben Stand, jeden zuvor richtigen Einzelfall und die drei bisherigen Anzahlen richtiger Vorschläge. Ein einziger verlorener richtiger Vorschlag genügt zum Fehlschlag.

Der [Lauf zu 0cbcd03](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52224942268/job/161499273464) ergab für beide Stände identische Ergebniszeilen mit SHA-256 `6291cbcb4017daab4e552b6d9092d99f5c7483b6f206bc87be18bf05f999d4ba`. Die [Zählung](../../../../docs/lehrplan/striche-0cbcd03.json) enthält 470 von 480 Ziffern, 703 von 720 gemischten Einzelfeldern und 266 von 288 Folgen mit richtigem Vorschlag. Bei 10, 17 und 22 Eingaben blieb die jeweilige Vorschau offen. In den 586 Gegenproben gab es keinen Vorschlag. Die neu hinzugekommenen Pakettests liegen ausserhalb dieser 2’074 Eingaben.

### Zusätzliche Gegenproben in den Paketen

Die [Ziffernprüfung](../../../../produkt/Packages/Tests/RecognitionKitTests/DigitReaderTests.swift) behandelt einen getrennten Standfuss, einen vom Plus abgesetzten Schrägstrich, Zickzack, kleine Anschlusslücken und feine seitliche Bewegungen. Mehrteilige Ziffern brauchen in der Vorschau einen räumlichen Zusammenhang. Bei der einfachen Eins wird neben der Breite auch die seitliche Bewegung über zwei versetzte Reihen von Punkten berücksichtigt.

Die [Zeichenprüfung](../../../../produkt/Packages/Tests/RecognitionKitTests/SymbolReaderTests.swift) unterscheidet schräg geschriebene parallele Balken von gekreuzten und fast zusammenstossenden Strichen. Bei der Division werden kurze Linien neben dem Hauptbalken auch bei einer verkleinerten Zeichnung auf ihre Form geprüft. Die Verkleinerung allein macht aus einer Linie keinen Punkt. Die ursprünglichen Striche bleiben bei diesen beiden Prüfungen auch nach einem Glättungsversuch massgeblich.

## Grenzen

Der Vergleich nutzt dieselben offenen Beispiele, anhand derer die Weiterentwicklung erfolgte. Damit bleibt die unabhängige Abnahme offen. Die zwei Zeichenstile teilen einen Abtaster und sind keine unabhängig validierten Grundlagen. Das Programm misst weder echte Finger- oder Stiftbewegungen noch die PencilKit-Umwandlung, die iPad-Oberfläche, Hardwarelatenz oder das Verhalten von Kindern. Aus null beobachteten Fehlvorschlägen ergibt sich hier keine belastbare obere Fehlergrenze. Die Zielwerte für automatische Bewertung und Fehlbewertungen aus Abschnitt 12 des Masterprompts bleiben unbewiesen.
