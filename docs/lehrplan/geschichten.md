# Entscheidungen vergleichen und vorlesen

## Geschichten in der Bibliothek

Unter **Lernmaterial → Zusammenleben und Umwelt → Du entscheidest** stehen zwei Geschichten pro Klasse zur Verfügung. In der Fragehilfe funktionieren auch «Was ist ein Rollenbild?» und «Wie können Länder zusammenarbeiten?». Die Texte sind erfunden. Die Arbeitsaufträge verlangen keine Angaben über die eigene Familie.

| Klasse | Rollenbilder | Zusammenarbeit über Grenzen |
|---|---|---|
| 1 | Wer gibt den Takt an? | Grüsse über das Meer |
| 2 | Die Fähre im Bilderbuch | Zwei Wege zur Schule |
| 3 | Wer plant das Picknick? | Das Buch reist weiter |
| 4 | Vier Stimmen am Mikrofon | Zwei Uhren, ein Treffen |
| 5 | Wer steckt im Raumanzug? | Ein Drachen für zwölf Münzen |
| 6 | Was bewirkt ein Wort? | Zwei Ufer, ein Kanal |

Jede Geschichte bietet drei Entscheidungen. Bei einem oder zwei der Wege passen die Bedingungen. Die Rückmeldung nennt eine Folge und einen eigenen nächsten Schritt. Ein zweiter Tipp wechselt den Blickwinkel oder die Darstellung. Eine eigene Aufgabe öffnet sich nach zwei unterschiedlichen Wegen, darunter mindestens einem passenden. Ein Doppeltipp auf eine Idee reicht nicht. Der Vorschlag für die neue Situation bleibt bis zum Vergleich verborgen.

Im Spiel um den Kanal gibt es pro Woche zwölf Fahrten. Beide Länder benötigen mindestens fünf. Sechs und sechs erfüllen die Bedingung. Sieben und fünf mit Tausch in der Folgewoche erfüllen sie ebenfalls. Acht und vier lassen eine Seite in der ersten Woche ohne ausreichende Fahrten. Das Kind kann die Folgen vergleichen und einen Plan für ein anderes Beispiel entwickeln.

Die Wahl einer Idee wird nicht als Beleg für eine persönliche Haltung gezählt. Auch ein vorgelesenes Beispiel liefert keine Bewertung einer eigenen Begründung. Die Entscheidungen bleiben in der offenen Ansicht. Das geschützte Reisebuch enthält die [Zuordnung der sieben Querschnittsthemen](primarstufe/bne_matrix.json) und die Grenzen der einzelnen Geschichten. Die zwölf Fälle werden separat von den 390 Lernseiten und 64 bisherigen Anwendungen gezählt.

## Laute und Lesen

Bei den beiden Lautkarten lässt sich der Auftrag mit dem Ausgangswort abspielen. Die Möglichkeiten haben eine eigene Taste. Bei den Satzkarten ist auch der Lesetext getrennt. Das Ergebnis unterscheidet für jeden Teil einen Wunsch von einer Startbestätigung des Players. Ein abgebrochener, fehlender oder verspäteter Start ist kein bestätigter Start auf der nächsten Karte. Alte Vorlesewünsche bleiben als solche erhalten. VoiceOver, Hilfe von anderen Personen und das tatsächliche Zuhören werden nicht beobachtet.

## Reproduzieren

Mit Swift 6.2 und einem vollständigen Git-Arbeitsbaum lassen sich die Prüfungen lokal ausführen.

```sh
swift test --package-path produkt/Packages --filter 'PerspektivenspielTests|PrimarstufenTests|LeseprobeTests'
bash steuerung/werkzeuge/lernreise/lesefortsetzung.sh
python3 -I -B steuerung/werkzeuge/lernreise/stimmprobe.py
```

Die 108 möglichen Paare aus erster und zweiter Wahl werden einschliesslich Wiederholungen durchlaufen. Die Lesestandprobe nutzt 47 vom alten Datentyp erzeugte Zwischenstände. Die Stimmprobe simuliert den Sprachdienst. Für die tatsächliche Wiedergabe und Laufzeitwarnungen sind die nativen Ergebnisse erforderlich.
