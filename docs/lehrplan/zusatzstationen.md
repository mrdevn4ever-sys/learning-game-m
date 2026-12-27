# Eigene Lernstationen zu den bisherigen Vorschlägen

Dieser Abschnitt beschreibt den Zwischenstand nach den 88 Ergänzungen. Die [aktuelle Verteilung](parallelstationen.md) berücksichtigt auch die 199 weiteren Stationen.

Die [beiden Stufenlisten](abdeckung.md) enthalten pro Kanton 1’281 verschiedene Codes der Zyklen 1 und 2 einschliesslich Kindergarten. Davon hatten damals 1’094 eine Lernstation. Bei den übrigen 187 stammte der konkrete Bezug aus dem Grundregister, einer Werkstatt, einer Kapitelaufgabe oder dem Medienlabor. Die Zuordnung allein sagt weder etwas über den Umfang der Kompetenz noch über das Können eines Kindes aus.

Vor der Ergänzung waren 73 Stufen in Luzern und 74 im deutschsprachigen Bern ausschliesslich mit einem redaktionellen Vorschlag verknüpft. 62 dieser Codes sind gemeinsam. In den Fremdsprachen unterscheiden sich die Codes der Kantone. Für alle 85 verschiedenen Codes ist eine neue Station vorhanden. Die früheren Vorschläge bleiben im Register getrennt sichtbar.

| Bereich | Früher nur Vorschlag in LU | Früher nur Vorschlag in BE | Neue Stationen insgesamt |
|---|---:|---:|---:|
| Deutsch | 10 | 10 | 10 |
| Englisch und Französisch | 11 | 12 | 23 |
| Natur, Mensch, Gesellschaft | 21 | 21 | 21 |
| Medien und Informatik | 4 | 4 | 7 |
| Bildnerisches Gestalten | 11 | 11 | 11 |
| Textiles und Technisches Gestalten | 10 | 10 | 10 |
| Musik | 5 | 5 | 5 |
| Bewegung und Sport | 1 | 1 | 1 |
| **Summe** | **73** | **74** | **88** |

Die drei weiteren Stationen ergänzen bestehende Angebote in Medien und Informatik. Im ersten Zyklus gibt es eine Sortieraufgabe und ein Beispiel zu Werbung. In den Klassen 3 und 4 dienen das Inselheft und ein Hörspieltext als Beispiele für Fundstellen und Medienzwecke. Der Informatikteil im zweiten Zyklus setzt in Klasse 5 ein. Die Klasse ist eine redaktionelle Empfehlung. Die [Fundstellen](../../produkt/inhalte/lernreise/zusatz-quellen-v1.json) nennen zu jedem Code den betrachteten Teil und eine Grenze. Bei seitenübergreifenden Kompetenzaufbauten sind teils mehrere Seiten verzeichnet.

## Nutzung in der App

- In der Lernreise das Fach öffnen. Der Suchbegriff kann ein Ausschnitt aus dem Titel, eine Tätigkeit oder der Stufencode sein. Für die Medienbeispiele **Medien und Informatik entdecken** wählen. Das [Medienlabor](medienlabor.md) bleibt separat erreichbar.
- Bei **Das rollende Plakat** in Klasse 2 zuerst die Zettel vergleichen und eine Idee bilden. Erst danach die Spur öffnen. Die Rückmeldung betrifft nur die anschliessende Frage. Im Forscherheft können Vermutung, Beobachtung und Erklärung separat stehen. Der Text wird nur auf Wunsch gesichert.
- Im geschützten Reisebuch unter **Lehrplan durchsuchen** nach **Mit zusätzlichen Lernstationen** filtern. Ein Treffer zeigt den Aufbau einschliesslich benachbarter Stufen. Bei einer Suche nach einem einzelnen Code muss der Zusatz zur ausgewählten Stufe gehören.

## Prüfgrenzen

Die 88 Stationen ergänzen drei aufeinander aufbauende Hilfen, ein zweites Beispiel zum selbstständigen Anwenden und 187 zusätzliche akzeptierte Antwortformulierungen. Für die deutschen Sprachfragen bleibt die genaue Schreibung massgeblich. Für Unbekanntes gibt es eine Auswahlmöglichkeit. Das Heft unterscheidet die freie Eingabe von der Auswahl und merkt erneute Begegnungen nach Hilfen oder einer unpassenden Antwort vor. Ein erneuter Treffer auf eine bekannte Frage belegt keine Übertragung auf neue Situationen.

Die Wortkarten ergänzen 23 Ausdrücke in beiden Lernrichtungen. «My turn» wird im Spielkontext mit «Mein Zug» übersetzt. Angaben nach «ich bin» bleiben durch die bisherige Prüfung geschützt. Medienaufgaben teilen das lokale Forscherheft mit Natur, Mensch, Gesellschaft. Gestaltungsaufträge verwenden die Werkmappe, Musikaufträge das Klangraster und der Sportauftrag die drei Planungskarten. Fremdsprachige Ausdrücke und Erklärungen sind auch ohne verfügbare Stimme lesbar.

- [Inhaltsprüfung](../../produkt/werkzeuge/lernreise/zusatzstationen.py) für beide Register, Fachfelder, Klassen, Quellenangaben und eingebettete Daten. [Gegenproben](../../produkt/werkzeuge/lernreise/test_zusatzstationen.py) verändern unter anderem Stufe, Kanton, Klasse und Antwortformen.
- [Lösungsvergleich](../../steuerung/werkzeuge/lernreise/zusatzvergleich.py) mit getrennt gewählten Antworten ohne Einsicht in den Lösungsschlüssel. Vorlage waren Frage, beide Optionen und der Ausgangstext, soweit vorhanden. Zehn überarbeitete Fälle wurden noch einmal separat gelöst. Alle 88 Antworten stimmen überein und alle 88 einzeln vertauschten Schlüssel fallen auf. Das ist eine maschinelle Gegenprobe.
- [Swift-Tests](../../produkt/Packages/Tests/TaskEngineTests/ZusatzstationTests.swift) für die tatsächlichen Register, Filter, Übungsschritte und Wortkarten. [Gerätetest](../../produkt/App/ChnobelUITests/LernmaterialUITests.swift) für das Plakat mit Freitexteingabe. Für die native Ausführung gilt der separate [Prüfstand](abnahme.md).

Die eigenständige Prüfung der fachlichen Richtigkeit, Altersangemessenheit, Lehrplantiefe und Verständlichkeit durch unabhängige Personen bleibt offen.
