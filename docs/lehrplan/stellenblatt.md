# Ein Schreibblatt für Uhrzeiten, Geld, Masse und Rechnungen

Entwicklungsstand vom 28. Dezember 2026. Die [Oberfläche](../../produkt/App/Chnobel/Views/Wertblatt.swift) ist für das iPad eingerichtet. Die technische Prüfung des [Eingabezustands](../../produkt/Packages/Sources/InputKit/Stellenblatt.swift) läuft auch ohne Apple-Gerät.

## Was ein Kind ausprobieren kann

Im Reiseheft unter **Lernreise → Hausaufgaben → Geld, Zeit und Masse** gibt es bei jeder Angabe und jedem Zwischenschritt die Taste **Mit Stift, Finger oder Tasten**. Sie öffnet ein leeres Blatt. Ein Beispiel mit dem Start um 23:45 und der Ankunft am nächsten Tag um 00:10 lässt sich so bearbeiten.

1. Im Endzeitfeld beide Nullen einzeln schreiben oder antippen und jeweils bestätigen. **Doppelpunkt · Minuten** öffnet die erste Minutenstelle.
2. Wer 00:60 einträgt, bekommt einen Hinweis zum Minutenbereich. Das Blatt ändert den Wert nicht. Durch Antippen der dritten Stelle lässt sich die 6 zu einer 1 ändern. Die ursprüngliche Zeichnung bleibt bei der Tastenwahl sichtbar.
3. **Ins Feld übernehmen** setzt 00:10 ein. Wer das Blatt schliesst, behält den alten Eintrag. Das Kind wählt den Tag selbst. Im Ergebnisfeld übernimmt es 25 und prüft seine Lösung mit **Wert prüfen**.

Die Schreibfläche kann links oder rechts der Tasten stehen. Bei grosser Schrift oder wenig Platz ordnen sich die beiden Bereiche untereinander an. Sprungtasten führen zu Stift, Zifferntasten und Feldübersicht. Für jedes Zeichen nennt der Bedienungsbaum Position, Wert und Bestätigung. Weder Stiftbesitz noch eingeschaltete Handschrifterkennung sind Voraussetzung.

## Was mit einer bestätigten Ziffer passiert

Auf dem freien Blatt ist ein Vorschlag eine Frage. Nach «Das meine ich» verschwindet die Frage. Ein erneuter Lesewunsch bei bereits bestätigter Stelle verlangt eine Entscheidung. «Meine Wahl behalten» lässt die Auswahl unverändert. «Neu lesen» verwirft die Bestätigung nur für dieses Feld. Zeichnen und Korrigieren mit den Tasten bleiben direkt möglich.

Beim Drehen und beim Wechsel zwischen Feldern verwendet das [Schreibblatt](../../produkt/App/Chnobel/Views/SchreibblattView.swift) für eine Ziffer eine Fläche von 220 × 220 Punkten. Rechenblatt und Wertblatt verwenden 320 × 200 Punkte. Bei wenig Platz wird die gesamte Ansicht gleichmässig verkleinert. Die Striche werden durch den Grössenwechsel nicht neu geschrieben. Freie Zeichnungen im Hausblatt und im Lernmaterial behalten ihre bisherigen Flächen.

## Grenzen der Eingabe

| Blatt | Zeichen und Rückfrage |
|---|---|
| Uhrzeit | Eine oder zwei Stundenstellen, Doppelpunkt, zwei Minutenstellen. Die Uhr reicht von 00:00 bis 23:59. |
| Franken | Bis sechs Frankenstellen. Nach dem Punkt immer zwei Rappenstellen. Erst 3.05 ergibt drei Franken und fünf Rappen. Der Aufgabeneinstieg hat eine eigene Grenze von 99’999.99 pro Preis. |
| Masse | Bis 15 Stellen vor und neun nach dem Komma. Die Aufgabe prüft Einheit, Grössenordnung und exakte Darstellbarkeit in der kleinsten unterstützten Einheit. |
| Ganze Zahl | Bis 15 Stellen. Für negative Werte kann ein eigenes Blatt ein führendes Minus erlauben. |
| Zwischenwert | Optionales Minus, zwölf Stellen vor und höchstens sechs nach dem Komma. |
| Rechnung | Bis 160 einzeln bestätigte Zeichen. Die Tasten bieten zusätzlich Klammern und Komma an. Die Fachlogik prüft Zahlen, Klammern, Rechenzeichen und Rechenregeln erst ausserhalb des Schreibblatts. |

Diese Grenzen beschreiben das Schreibblatt. Jede Fachaufgabe hat weiter ihre eigenen Wertebereiche. Der [Zahlenvergleich](../../produkt/Packages/Sources/TaskEngine/AtelierEingabe.swift) erkennt auch 19’999’998 Rp. als 199’999.98 Franken. Bei einer Frage nach Franken bleibt der Wechsel zur gefragten Einheit erforderlich. Führende Nullen bleiben erhalten, auch bei der Zahl der Tageswechsel.

## Gleiche Zahlen in unterschiedlichen Schreibweisen

- Beim [Matheatelier](../../produkt/Packages/Sources/TaskEngine/AtelierEingabe.swift) dürfen eine ganze Zahl und ein Längenwert führende Nullen enthalten. Die Grenze von sechs Stellen für den Wert bleibt erhalten. Bei der Frage nach Metern sind 1,7 und 1,7000 derselbe Wert. Eine nicht verschwindende dritte Nachkommastelle wie bei 1,701 wird nicht gerundet. Die Geld- und Uhrzeitformate bleiben getrennt.
- Die [Zahlenhilfe](../../produkt/Packages/Sources/TaskEngine/Zahlenhilfe.swift) erkennt eine Antwort mit bis zu 15 Ziffern, wenn nach führenden Nullen höchstens zwölf Stellen bleiben. Beim Vergleich der Stellenwerte zu 415 − 9 liefert die Zwischenfrage ein anderes Beispiel. Wer 46 angibt, sieht drei Hunderter und sieben Einer als Vergleich. Die Lösung der ursprünglichen Rechnung steht nicht in der Auflösung der Zwischenfrage.

## Eingabe und Lernstand

Die Erkennung erhält ausschliesslich den Typ der Zeichen und die Striche eines Felds. Sie bekommt weder die Aufgabe noch Antwortmöglichkeiten oder das vorherige Ergebnis. Klammern, Doppelpunkt und Dezimaltrennzeichen werden ausschliesslich mit Tasten gesetzt. Eine unklare Lesart ergibt eine neutrale Rückfrage. Neuzeichnen, Leeren und eine neue Lesart heben die Bestätigung der betroffenen Stelle auf. Beim Ausschalten der Erkennung entfallen frühere Vorschläge, die Tastenwahl bleibt erhalten.

Das Blatt ist auch im Matheatelier, bei ganzen Zahlen, eigenen Sachaufgaben, mehrteiligen Rechnungen, zahlenbasierten Kurzversuchen und in den Übungswegen samt Zusatzfragen erreichbar. Bei den Übungswegen sind 81 Aufgaben und 95 Zusatzfragen in Luzern sowie 79 und 94 in Bern geeignet. Diese Werte zählen Angebote pro Kanton. Gemeinsame Fragen sind darin zweimal enthalten.

Für den Übungsweg unterscheidet der [Entwurf](../../produkt/Packages/Sources/TaskEngine/Zielentwurf.swift) eine aus dem Blatt übernommene Zahl von einer im Textfeld geänderten Eingabe. Bei einer tatsächlichen Textänderung entfällt die Herkunft vom Blatt. Im Journal stehen nach Bestätigung der Eingabeweg und das Vergleichsergebnis. Ob mit Finger, Stift, Tasten oder gemischt gearbeitet wurde, bleibt offen. Eine vorher geöffnete Auswahl oder Hilfe bleibt vermerkt. Bei Übungswegen mit Wortantworten ist keine Abgabe als Schreibblatt möglich. Das Blatt allein belegt weder das Schreiben von Ziffern noch einen eigenen Rechenweg.

## Durchgeführte technische Prüfungen

- [Zwölf Eingabetests](../../produkt/Packages/Tests/InputKitTests/StellenblattTests.swift) prüfen unter anderem 11’000 mögliche Schreibweisen für Stunden und Minuten. 2’040 sind gültig, davon 600 mit einstelliger Stundenangabe. Hinzu kommen leere Felder, unsichere Lesarten, geänderte Vorzeichen, deaktivierte Erkennung und Längengrenzen.
- [Sechs Fachtests](../../produkt/Packages/Tests/TaskEngineTests/MesswerteTests.swift) prüfen unter anderem alle Abfahrtsminuten, Preise am oberen Rand und 132 Mengenbeispiele in 44 Umrechnungsrichtungen.
- [Drei Entwurfstests](../../produkt/Packages/Tests/TaskEngineTests/ZielentwurfTests.swift) prüfen Herkunftswechsel, Zulässigkeit in allen 285 kantonalen Übungswegen, Abbruch bei unpassender Eingabeart und erneutes Laden je Journalschritt.
- Der [Stellenvergleich](../../steuerung/werkzeuge/lernreise/Stellenvergleich.swift) verbindet die echten Swift-Module. Er prüft 1’440 Fahrten, drei Summen, 44 Umrechnungsrichtungen, drei Terme sowie Gegenproben. Vier vorgegebene Lesarten im Matheatelier und vier künstliche Strichfolgen am SymbolReader sind getrennte Versuchsgruppen.

Zum Wiederholen im Repository unter Linux mit Swift 6 genügen die folgenden Befehle.

```bash
swift test --package-path produkt/Packages --filter '(Stellenblatt|Messwerte|Zielentwurf)Tests'
bin=$(swift build --package-path produkt/Packages --show-bin-path)
swiftc -swift-version 6 -I "$bin/Modules" steuerung/werkzeuge/lernreise/Stellenvergleich.swift \
  "$bin"/{CoreDomain,TaskEngine,ObservationLog,InputKit,RecognitionKit}.build/*.swift.o -o "$bin/stellenvergleich"
"$bin/stellenvergleich"
```

## Offene Geräteprüfung

Die fünf zusätzlichen [Oberflächentests](../../produkt/App/ChnobelUITests/LernmaterialUITests.swift) betreffen Abbruch und Uhrzeitkorrektur, Franken und Rappen, Wechsel vom Finger zur Taste, einen negativen Dezimalwert und eine Zusatzfrage bei deaktivierter Erkennung. Ihre Ausführung ist separat nachzuweisen. Beim Geräteversuch zusätzlich beide Seiten der Schreibfläche, grösste Schrift, VoiceOver, Schaltersteuerung, Tastatur, Pencil, Handballenkontakt sowie Hintergrund und Profilwechsel kontrollieren. Die offenen technischen Proben erlauben keine Aussage über Fehlerraten bei Kindern. Die verdeckte Prüfung des Projektauftrags steht aus.

## Bruchaufgaben und Bruchwerte

Die [zwei zusätzlichen Formate](../../produkt/Packages/Sources/InputKit/Bruchschrift.swift) unterscheiden einen ganzen Auftrag von einem einzelnen Zwischenwert. Die Taste / setzt ausschliesslich einen Bruchstrich. Eine Division braucht ÷ und ein Vergleich die Taste ?. Bruchstriche, Klammern und Vergleichszeichen sind immer selbst zu wählen. Zahlen und Rechenzeichen erhalten erst nach Bestätigung einen Wert. Das Blatt kennt keine Musterlösung und löst keine Prüfung aus.

Das [Schreibblatt in der Bruchwerkstatt](../../produkt/App/Chnobel/Views/BruchEingabe.swift) übernimmt nur den vollständigen bestätigten Text. Änderungen an einem Zeichen, eine fehlende Zahl unter dem Strich oder ein Nenner null verhindern die Übernahme. Das Rechnen und die Prüfung der Division durch null bleiben bei der Werkstatt. [Technische Gegenproben und Grenzen](hausaufgaben.md) gelten für Tasteneingaben und eingesetzte Zeichen. Kinderhandschriften, tatsächliche Gerätebedingungen und die Erkennung sind gesondert zu prüfen.
