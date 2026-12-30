# Einen Eintrag verbessern und auf der Wissenskarte weiterfragen

30. Dezember 2026 · [App 062e3bd](https://github.com/mrdevn4ever-sys/learning-game-m/commit/062e3bd72f0e1ba3d820bf5f9bd7dc2149c6c0a0) · [Prüfwerkzeuge 11daf8a](https://github.com/mrdevn4ever-sys/learning-game-m/commit/11daf8ac6bb42b924cfb751e39e12778e14ac165) · [Vorheriger Stand](lesefenster-a24b1c2.md)

Ein Kind hat beim Rucksack für 80 Franken mit 25 Prozent Rabatt «20» eingetragen. Es darf den Eintrag jetzt stehen lassen und bearbeiten. Öffnet es nach dem Versuch den ersten Tipp, fragt Chnobel nach dem Unterschied zwischen Rabatt und Preis an der Kasse. Bei «55» geht es um den Wert eines Prozents. Beide Fragen lassen das Ergebnis offen.

## Was sich beim Lernen ändert

- **Schreibprobe.** «Eintrag verbessern» beendet den bisherigen Vergleich und das Vorlesen. Der Text und die geöffneten Hilfen bleiben in der Ansicht. «Feld leeren und neu versuchen» bleibt separat erreichbar. Die neue Fassung schützt den Entwurf vor verspäteten Eingaben aus dem vorherigen Versuch. Drei neue [Tests für die Schreibprobe](../../produkt/Packages/Tests/TaskEngineTests/FormuebungTests.swift) decken unter anderem 147 Beispiele mit je drei Hilfeständen, gesperrte Bearbeitung und veraltete Aufrufe ab.
- **Hilfe beim Rechnen.** Für 18 mathematische Schreibproben der Klassen 1 bis 6 gibt es je zwei Denkfragen zu bestimmten Zahlen. Der eingegebene Wert wählt eine vorformulierte Frage aus. Die App kann daraus keine Fehlerursache ableiten. Andere Eingaben behalten die allgemeine Hilfe und die zweite Darstellung.
- **Fragen zum gelesenen Text.** «Und am Dienstag?» bezieht sich auf die offene Karte. Das kann der Mond sein oder der Waschtag. Für «Und der Mond?» gibt es auf der Mondkarte zwei passende Fragen zur Auswahl. Erst die Auswahl führt zum jeweiligen Beleg. Ein Vorschlag zum Weiterfragen lässt die aktuelle Frage aus. Die 360 belegten Fragen bleiben erhalten. Vier neue [Tests für die Quellenfragen](../../produkt/Packages/Tests/TaskEngineTests/QuellenfragenTests.swift) prüfen die Zuordnung und die Grenzen der Suche.
- **Freiwillige Übung.** Nach einer falschen Wahl oder einer richtigen Antwort mit Tipp bleibt eine andere Aufgabe aus demselben Modul im Rückblick erreichbar. Die nächste Aufgabe beginnt ohne vorausgewählte Antwort und ohne geöffneten Tipp. Eine Pause, fällige Wiederholungen und erledigte Aufgaben haben eigene Regeln. Überspringen gilt nicht als Fehler. Drei neue [Tests für den Rückblick](../../produkt/Packages/Tests/TaskEngineTests/WiederblickTests.swift) prüfen unter anderem einen mehrfachen Aufgabenwechsel und die zeitversetzte Wiederholung.
- **Vorlesen.** «Ton stoppen» bricht auch die Vorbereitung des nächsten Lesetipps ab. Wechsel und Unterbrechungen stoppen die Ausgabe. Die [Bedienproben zum Lernmaterial](../../produkt/App/ChnobelUITests/LernmaterialUITests.swift) betreffen Überarbeiten, Leeren und Weiterfragen. Die [Vorleseprobe](../../produkt/App/ChnobelUITests/ReiseheftUITests.swift) prüft zusätzlich das Stoppen nach zwei gemeldeten Wiedergabestarts. Ob ein Tipp tatsächlich hörbar ist, muss am Gerät geprüft werden.

## Nachweise für diesen Stand

Der Produktbaum ist `a0179b7b94ca7c9abadc0d1e58a593c7d9131d22`. Der Werkzeugstand enthält denselben Produktbaum. Die lokal verwendeten Quelldateien wurden gegen die Git-Objekte abgeglichen.

| Lokal ausgeführte Python-Tests | Bestanden |
| --- | ---: |
| Inhalt und Aufgaben | 292 |
| Ausgabe, Sprache, TestFlight-Werkzeuge und Gerätewerkzeuge | 5 + 8 + 38 + 11 |
| Aufteilung und Auswertung der iPad-Prüfungen | 141 |
| Sammelvorlagen | 143 |
| **Gesamt** | **638** |

Zusätzliche Modellprüfungen untersuchten die hinterlegten Texte und Zuordnungen.

- Für die 74 Zahlaufgaben wurden alle ganzen Werte von 0 bis 9’999 verglichen. Von 740’000 Paaren wählen 36 eine spezielle Denkfrage. Kein hinterlegter Lösungswert löst sie aus.
- Für 120 Karten gibt es je drei Kurzformen mit insgesamt 354 verschiedenen Wortlauten. 20 Zuordnungen führen zu einer Auswahl zwischen zwei Fragen. In allen 480 Ausgangslagen, pro Karte einmal vor der ersten und einmal nach jeder der drei Fragen, verweist der Vorschlag auf eine andere Frage.
- Die Familienansicht wurde mit 76’950 Kombinationen geprüft, das Schreibblatt mit 30’720 Fällen. Der Abgleich zählt 147 Ziele mit 142 Zuordnungen zu Luzern und 143 zu Bern. Die Zählung allein belegt weder die vollständige Lehrplanabdeckung noch die pädagogische Wirksamkeit.

Zwei lokale Auswertungen des Swift-Quelltexts erfassten dieselben 2’533 Pakettests, 57 SwiftData- und 266 UI-Tests. Die Inventarprüfsumme lautet `3c56b397353ce139b3bbb341aa7ba7e80e34b503f6e1cf537c7f58ab8d169ba1`. Alle bisherigen Kennungen blieben erhalten. Zehn Pakettests kamen hinzu, drei UI-Tests wurden erweitert. Die neun gesondert fixierten Prüfungen blieben unverändert. Die Ausführung mit Swift und Xcode für diesen Stand steht aus.

## iPad und Freigabe

Der [frühere iPad-Job](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52677180660/job/163022243137) zu 8454ea7 meldete acht von neun Proben erfolgreich. Die Schreibprobe nach einem Fehlversuch erreichte laut Ablauf die geöffnete Ansicht. Für das anschliessende Scheitern fehlen die genaue Stelle und die Ursache. Die neue Bedienung braucht daher eine eigene Geräteprüfung.

Der [Auswerter](../../steuerung/werkzeuge/lernreise/ipadfolgen/beleg.py) beanstandet auch direkt ausgegebene Laufzeitwarnungen zu unterschiedlichen Thread-Prioritäten. Tests mit künstlichen Meldungen unterscheiden die Warnung von zitierten Suchtexten und der blossen Aktivierung des Prüfprogramms. Die Prioritätswarnung aus dem [älteren Lauf der Mail](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52267923239/job/161637406466) bleibt zu überprüfen.

Alle 323 Gerätefälle kommen in den zwölf Gruppen des [lokalen Plans](../../steuerung/werkzeuge/lernreise/sammelprobe/iPad.md) je einmal vor. Die beiden Vorlagen liegen ausserhalb der aktiven Workflows. Alle 63 Shell-Blöcke bestanden die Syntaxprüfung. Es wurde kein Diagnosezweig und kein neuer Actions-Lauf für diese Änderungen angelegt.

Die [145 Fehlermeldungen vom 29. Dezember](startbefund-d8ce758.md) wurden anhand der GitHub-Zeiten und der individuellen Laufkennungen abgeglichen. Der [letzte Linux-Lauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52814393362/job/163483983088) prüfte 4aef1fa. Der dort beanstandete Vergleich mit leerem Text wurde im [Folgestand](https://github.com/mrdevn4ever-sys/learning-game-m/commit/a24b1c2d179085819a1e17ee888f0ed2bd4f1aea) geändert. Auch dafür fehlt das neue Swift-Ergebnis.

Offen bleiben die [Geräteprüfung](geraetecheck.md), die [13 Abnahmekriterien](abnahme.md) einschliesslich unabhängiger Prüfung, der Betriebsnachweis sowie ein signierter und verarbeiteter interner TestFlight-Build. Es erfolgte keine Verteilung.
