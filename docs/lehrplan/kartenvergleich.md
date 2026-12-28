# Zwei Wissenskarten vergleichen

[Produktstand 4181e21](https://github.com/mrdevn4ever-sys/learning-game-m/commit/4181e210ee60866449a95c75f27818267aea0789) · [Fragehilfe](fragehilfe.md) · [120 Vergleichsaufgaben](../../produkt/inhalte/lernreise/kartenvergleich-v1.json)

## Zwei Begriffe finden

Öffne in der Lernreise «Lernen mit Beispielen» und dann «Fragehilfe». Gib beispielsweise «Vergleiche Verdunstung mit Kondensation» ein. Du kannst auch von einer offenen Wissenskarte aus eine der beiden verwandten Karten wählen. Über «Erste Karte wählen» und «Zweite Karte wählen» lassen sich die Karten austauschen.

1. Beim Trocknen des Tuchs geht Wasser als Dampf in die Luft. Am kalten Fenster wird ein Teil des Wasserdampfs wieder flüssig. Erkläre mit eigenen Worten, welche Richtung der Wechsel jeweils hat.
2. Falls du Hilfe brauchst, öffne «Ein Tipp zu jeder Karte». Für beide Begriffe gibt es eine andere Darstellung. Fragen, Hinweise und Erklärungen lassen sich in kleinen Teilen lesen oder vorlesen.
3. «Eine mögliche Antwort» zeigt einen Vergleich. Eigene Ideen werden weder eingetippt noch bewertet. Beim Tausch der Karten schliessen sich Hilfe und Antwort.
4. Weiter unten stehen beide kurzen Erklärungen. Bei jeder kannst du getrennt nachlesen, was die Quelle belegt. Über die einzelne Frage kommst du zur längeren Erklärung und kannst nachfragen. «Neue Frage» beendet den Vergleich.

## Welche Antwort passt zur Eingabe?

| Eingabe | Verhalten |
|---|---|
| Vergleiche Radius mit Durchmesser | Die Beispielaufgabe fragt nach zwei Strecken an einem runden Tisch. Für 50 cm Radius sind es 100 cm durch die Mitte. |
| Vergleiche Kreis mit Radius | Kreislinie, Radius oder Durchmesser auswählen. Bis zur eindeutigen Wahl bleibt die Antwort geschlossen. |
| Vergleiche Magma mit Lava | Beide Wörter führen auf eine gemeinsame Karte. Diese lässt sich öffnen oder mit einer anderen vergleichen. |
| Wetter oder Klima? | Der Titel öffnet weiterhin die passende Lernseite im Fach Natur, Mensch, Gesellschaft. |
| Vergleiche Wetter mit Klima | Das gemeinsame Thema kann als einzelne Wissenskarte geöffnet werden. |
| Vergleiche Gitarre mit Verdunstung | Zwei einzelne Karten mit getrennten Quellen. Für dieses Paar gibt es keine gemeinsame Musterlösung. |
| Vergleiche Radiuz mit Durchmesser | Erste Karte auswählen. Keine stillschweigende Korrektur. |

Die [Suche](../../produkt/Packages/Sources/TaskEngine/Fragefaden.swift) wertet zuerst die vorhandenen Hinweise zu Hilfe, persönlichen Angaben und unzulässigen Eingaben aus. Der [Vergleich](../../produkt/Packages/Sources/TaskEngine/Kartenvergleich.swift) ordnet die vollständigen Teile der Frage zu. Bestehende Einzelfragen, genaue Lektionstitel und mehrere Wörter in einem Titel bleiben erhalten. Die Erkennung hat einen festen deutschen Wortschatz. «Warum?» gehört erst nach dem Öffnen einer Einzelkarte wieder zu einem bestimmten Thema. Die App durchsucht keine Webseiten.

## Inhalt und Prüfgrenzen

Jedes der 40 Themen enthält drei Wissenskarten. Daraus entstehen pro Thema drei ungeordnete Paare. Zu den 120 bisherigen Einzelanwendungen kommen so 120 unterschiedliche Vergleichsaufgaben. Beide Anordnungen verwenden dieselbe Frage und dieselbe Beispielantwort. Die Reihenfolge der Hinweise, Karten und Belege folgt der Auswahl. Die beiden Ausgangskarten enthalten Quelle, Stand und Erläuterung des Belegs. Die Verknüpfung und die Anwendungsbeispiele sind redaktionelle Aufgaben.

- Die [Pakettests](../../produkt/Packages/Tests/TaskEngineTests/KartenvergleichTests.swift) haben 120 Paare in beiden Richtungen in zwölf Profilen durch die echte Suche geschickt. Die 2’880 Zuordnungen umfassen direkte Karten, Quellen und die jeweils gleiche Aufgabe beim Tausch. Hinzu kommen alle 717 bisherigen Suchbegriffe, 120 Kartentitel und 240 hinterlegte Fragen. [Ausführungsnachweis](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52259325623/job/161609050487).
- Im [ersten Lauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52257766775/job/161603928182) fehlte beim Titel «Wetter oder Klima?» der Zugriff auf die Lektion in zwei Profilen. Die neue Prüfung verlangt die bisherige Lektion nmg-6-daten-v1 für beide Kantone sowie den ausdrücklichen Vergleich als getrennten Einstieg. Der bestehende Test aller Lernseiten blieb unverändert.
- [Fünf Inhaltsprüfungen](../../produkt/werkzeuge/lernreise/test_kartenvergleich.py) kontrollieren die ausgelieferten Texte, alle 240 Richtungen, eigenständige Formulierungen, Felder und zwei verschiedene Belege. Das Paket verwirft die gesamte Sammlung von Vergleichsaufgaben bei einer fehlenden, doppelten oder fremden Zuordnung. Einzelkarten bleiben erreichbar.
- Die [offene Gegenprobe](vergleichsfragen-4181e21.json) enthält 120 separat formulierte Modellantworten vor Sichtung der zugehörigen Lösungen. Bei 14 überarbeiteten Aufgaben kam ein weiterer Durchgang hinzu. Bei den Perlen war zunächst unklar, ob dieselbe Menge in beiden Gruppengrössen aufgehen muss. Die Frage nennt jetzt beide Gruppierungen und die kleinste positive Menge. Bei der Gitarre ist ausdrücklich die Griffposition gemeint. Das Nachstimmen kam zunächst ebenfalls als Lesart infrage.
- Modellantworten enthalten mitunter zusätzliche Annahmen. Beim Alphorn nennt die zweite Antwort eine Fichte. Die Karte spricht von einer Tanne. Gefragt ist die gebogene Form. Massgeblich bleibt die belegte Darstellung auf der Karte. Der Abgleich ist keine unabhängige Fachprüfung.
- Die [beiden Oberflächenfälle](geraetecheck.md) sind in der [Apple-Diagnose](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52260370210) registriert. Bedienung, Lesbarkeit, Stimme, sachliche Tiefe und Lernerfolg brauchen weitere Nachweise. Der Paketlauf enthält keine iPad-Bedienung.
