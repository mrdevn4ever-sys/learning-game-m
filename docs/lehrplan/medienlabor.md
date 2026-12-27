# Medienlabor

Unter **Lernreise → Medienlabor** stehen im gewählten Bildprofil die Aufträge der Klasse bereit. Das Kind kann ein Beispiel einblenden, sich die Aufgabe vorlesen lassen, eine Skizze anfertigen und eine Verständnisfrage beantworten. Die Schule oder eine vertraute Person kann die zweite praktische Aufgabe mit dem Kind besprechen. Beim erneuten Öffnen einer Antwort sind die Beispiele und die Selbstkontrolle wieder erreichbar.

## Was sich am Bildschirm ausprobieren lässt

| Klasse | Aufgabe | Versuch und Gegenprobe |
|---|---|---|
| 1 | Ein Stern zwischen zwei Kreisen | Das Kind schaltet das Modell ein, öffnet «Stempel» und setzt die drei Abdrücke. Beenden zeigt die Auswahl. Ausschalten leert das Blatt. Die zweite Reihe vertauscht die Formen. |
| 2 | Der Ausweis des Fuchses | Der Spielausweis des Fuchses zeigt Mond und Baum. Beim Hasen ist die Reihenfolge umgekehrt. Eine falsche Folge erlaubt keinen Eintritt. Es gibt zwei erfundene Rollen, keine Eingabefelder und keine Verbindung zu einem Konto. |
| 2 | Zähl die Stempel | Beim Wechsel über «Fenster» bleiben Muster und Zahl im offenen Blatt getrennt erhalten. Das Kind ergänzt einen Kreis und passt die Zahl selbst an. Beim erneuten Öffnen kann es die Ausgangslage nachbilden. |
| 5 | Wo ist die Höhle? | Bei «Wasser» ist nur der Steg zu sehen. Die Hilfe erklärt den Filter. Das Kind wechselt zwischen Land, Wasser und allen Karten. Die Höhle lässt sich ausblenden, ohne sie zu löschen. |

Für die weiteren Aufträge gibt es unter anderem eine Bildergeschichte, einen Plan zu zweit, einen Vergleich zwischen Beobachtung und Bild sowie eine Fehlersuche mit Lichtsignalen. Die Kinder brauchen keine persönlichen Angaben, externen Konten oder fremden Programme. Für Partneraufgaben ist ein Gegenüber hilfreich. Die App kann nicht bestätigen, ob tatsächlich jemand mitgemacht hat.

## Fundstellen und Grenzen

Die [21 eigenen Aufträge](../../produkt/inhalte/lernreise/medienlabor-v1.json) ergänzen die bislang offenen Stufen bei Medien und Informatik. Die Quellen sind die Modullehrpläne von [Luzern vom 29. Februar 2016](https://lu.lehrplan.ch/container/LU_DE_Modul_MI.pdf) und [Bern vom 23. Juni 2016](https://be.lehrplan.ch/container/BE_DE_Modul_MI.pdf), abgerufen am 27. Dezember 2026. Die Blattzählung beginnt mit dem Deckblatt. Die Klassen sind Empfehlungen von Chnobel. Die kantonale Quelle, der Zyklus und die Grenze der einzelnen Aufgabe sind im geschützten Reisebuch unter **Lehrplan durchsuchen → Medien und Informatik** auffindbar.

| Aufbau | Stufen mit neuem Auftrag | Klasse in gleicher Reihenfolge | PDF-Blatt in LU und BE |
|---|---|---|---:|
| MI.1.1 | a, b, c | 1, 3, 4 | 13 |
| MI.1.2 | b | 2 | 14 |
| MI.1.3 | a, c | 1, 4 | 15 |
| MI.1.4 | a, b, c | 2, 4, 5 | 15 |
| MI.2.1 | c, e, g | 5, 5, 6 | 17 |
| MI.2.3 | a, b, d, e, f, g, h, j, k | 1, 2, 2, 5, 6, 5, 5, 6, 6 | 19 |

Mit den bisherigen 20 Bezügen liegt in beiden Kantonen zu jeder der 41 Stufen mindestens eine Tätigkeit oder ein Vorschlag vor. Die Zuordnung gilt für eine Teilhandlung. So lässt sich die Reihenfolge beim Anmelden mit einem Spielausweis üben. Die Benutzung des eigenen Schulzugangs ist damit offen. [Der Vergleich mit allen Fächern](abdeckung.md) zählt jede Stufe pro Profil einmal. Eine vollständige Unterrichtsreihe, eine unabhängige fachliche Abnahme und dauerhafte Beherrschung sind dadurch nicht nachgewiesen.

## Rückmeldung und Speicherung

Die App zeigt nach einer bestätigten Wahl die eigene Antwort, einen begründeten Vergleich, ein Beispiel und eine weitere Aufgabe mit eigener Kontrollmöglichkeit. Beim Wiederholen wechseln die beiden Alternativen ihre Plätze. Die Frage bleibt bekannt. Die Selbstkontrolle der weiteren Aufgabe löst keine Bewertung aus.

[Das Journal](../../produkt/Packages/Sources/TaskEngine/Medienauftrag.swift) trennt die beiden Kantone, Versuchszahl und Aufgabenkennung. Es vermerkt das Öffnen des Auftrags, den Tipp, das Vergleichsbeispiel, den Vorlesewunsch vor Abgabe und die bestätigte Antwort. Das Anzeigen eines Beispiels nach der Abgabe wird dem Versuch nicht als vorherige Hilfe zugerechnet. Die Hilfe innerhalb des Filtermodells ist Teil des Auftrags. Ihre Nutzung und alle anderen Modellhandlungen bleiben ausserhalb des Journals. Ein Vorlesewunsch belegt keine Wiedergabe. Bei der Rückkehr in ein offenes Blatt sind die schon angeforderten Hilfen weiter zugänglich. Die Modellhandlung selbst und die Skizze beginnen von vorn. [Daten und Bericht](../datenschutz/lernreise.md).

## Gegenproben

Drei offene Lösungsdurchgänge mit je 21 Fragen erhielten nur Frage und Alternativen. Alle Antworten entsprachen der jeweiligen Vorlage. Nach dem ersten Durchgang wurden vier Fragen und nach dem zweiten sieben weitere präzisiert. Die abschliessende Trennung der fiktiven Ausgangslage vom tatsächlichen Gerätezustand bei MI.2.3.a wurde nochmals einzeln geprüft. Die [Vergleichswerte](../../produkt/werkzeuge/lernreise/test_medienlabor.py) prüfen den Wortlaut unabhängig vom Antwortindex. Es handelt sich um offene Entwicklungsproben mit Agenten. Die verdeckte Prüfung ist ausstehend.

- [Katalogprüfung](../../produkt/werkzeuge/lernreise/medienlabor.py) mit beiden Kantonen, den Quellseiten, beiden Zyklen und dem tatsächlich kompilierten Inhalt. Die Gegenproben ändern Felder oder entfernen Einträge.
- [Prüfung des Hefts](../../produkt/Packages/Tests/TaskEngineTests/MedienlaborTests.swift) mit den bisher offenen Stufen, beiden Antwortseiten, umgekehrter Reihenfolge, Suche, Kantonswechsel, ungültigen Aktionen, Neustart und Bericht.
- [Sieben Prüfungen des Bedienmodells](../../produkt/Packages/Tests/TaskEngineTests/ProbegeraetTests.swift) mit allen acht Tier- und Bildfolgen, Fensterwechsel, Grenzen und gesperrten Aktionen.
- [Zwei zusätzliche Bedienfälle](../../produkt/App/ChnobelUITests/LernmaterialUITests.swift) für Stempel und Rückblick nach Neustart sowie Filter und geöffnete Hilfen. Die tatsächliche Ausführung mit iPadOS und die Prüfung mit VoiceOver sind gesondert erforderlich.

```sh
python3 -B produkt/werkzeuge/lernreise/medienlabor.py
python3 -B produkt/werkzeuge/lernreise/test_medienlabor.py
swift test --package-path produkt/Packages --filter 'MedienlaborTests|ProbegeraetTests'
```
