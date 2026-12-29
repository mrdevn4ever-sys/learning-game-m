# Was die Vorlesetaste sagt

[Produkt 8851142](https://github.com/mrdevn4ever-sys/learning-game-m/commit/8851142b53675afcfc433e07442c0ff13a3075ed) · [Textregeln](../../produkt/Packages/Sources/TaskEngine/Lernansage.swift) · [Ansagen pro Aufgabe](../../produkt/Packages/Sources/TaskEngine/Denkansage.swift) · [Apple-Diagnose](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52420329676)

## Zuordnung der Ansagen

Die Lesefassung ändert den an die Systemstimme gerichteten Text und ausgewählte Beschriftungen für VoiceOver. Die sichtbaren Rechenzeichen, die richtige Antwort und das Lernjournal bleiben unverändert. Die Funktion liefert Text. Sie misst weder die tatsächliche Aussprache noch das Hörverständnis.

| Ansicht | Beispiel | Was zugänglich ist |
|---|---|---|
| Rechenaufgabe | 8 + 4 = □ + 5 | «8 plus 4 gleich Kästchen plus 5». Erst die eigene Taste für die Möglichkeiten nennt die drei vorgesehenen Werte in der sichtbaren Reihenfolge. |
| Bruchstreifen | 1/3 von 15 cm | Stück und Ganzes werden als «ein Drittel von 15 Zentimetern» angesagt. |
| Schrift und Laut | Erfundenes Wort | Die Vorlesetaste gibt die Anweisung. VoiceOver erhält das Wort getrennt in Buchstaben. Die Optionen sind Buchstabenfolgen. |
| Wortende | Fisch | Vor der Abgabe nennt die Hilfe das Wort nicht als Ganzes. Beim Öffnen des Lösungswegs wird die gesuchte Gruppe erklärt. |
| Versuch | Holzklotz und Glasmurmel | Zuerst die Vermutung. Erst nach dem Öffnen sind die Beobachtung und die Möglichkeiten zum Vorlesen verfügbar. |
| Reisebuch und Fahrt | 08:00, 15:02 | «8 Uhr», «15 Uhr 2». Die Rechenaufgabe 24 : 3 bleibt ausserhalb des Fahrplans eine Division. |
| Schweizer Geld | Fr. 3.05 | «3 Franken und 5 Rappen». Ein Betrag vor der Abkürzung und die getrennte Schreibweise mit Fr. und Rp. werden ebenfalls geprüft. |
| Sachtext | St. Gallen, Zürich HB | Die ausgeschriebenen Formen sind «Sankt Gallen» und «Zürich Hauptbahnhof». Die Regeln greifen in den dafür ausgewählten Kontexten. |

Bei «Noch einmal anders» teilen sich Auftrag, Möglichkeiten, geöffnete Hilfen und Rückmeldung einen Vorleseauftrag. Ein Wechsel unterbricht die vorige Anfrage. Beim Bestätigen einer Aktion fordert die Ansicht den Stopp vor dem Schreiben an. Beim Verlassen und beim Wechsel in den Hintergrund fordert sie ihn ebenfalls an. Nach einer neuen Wahl und nach Hilfen sind nur Texte zum aktuellen Zustand abrufbar. Bei einer fehlenden Stimme bleiben die sichtbaren Fassungen erhalten.

## Automatische Entwicklungsproben

[Neun Prüfungen zu Texten und Fahrplan](../../produkt/Packages/Tests/TaskEngineTests/LernansageTests.swift) und [sieben zu Ansagen im Lernheft](../../produkt/Packages/Tests/TaskEngineTests/DenkansageTests.swift) im [Paketlauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52418977192/job/162149762646) betreffen unter anderem die 36 Spielhalte, 84 Situationen vor Abgabe und 672 Varianten der bestätigten Antwort. Die Fälle berücksichtigen vier Hilfestände, drei Wahlmöglichkeiten sowie Auslassen, sichere und unsichere Selbstauskunft. Ein alter Aufruf darf keine erst danach geöffnete Hilfe erhalten.

Im [ersten Paketlauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52377294428/job/162008480849) fiel die Rückwandlung von «17,5 km» auf. Der Dezimalteil war in der Zwischenfassung bereits in Sprechtext umgewandelt. Nach der Rückwandlung blieb ein zusätzliches Leerzeichen nach dem Komma. Die Umwandlung für dieses Feld erfolgt jetzt bei der Vorbereitung der Ansage. Der ursprüngliche Vergleich bleibt aktiv.

Der [zusätzliche Prüflauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52420031303/job/162153351153) übersetzt die [Messung](../../steuerung/werkzeuge/lernreise/lesefassungen/Lesefassungen.swift) mit der unveränderten Textfunktion aus dem geprüften Produkt. Er läuft ohne Netz im Swift-Container.

| Gegenstand | Umfang | Kontrolle |
|---|---:|---|
| Felder aus zwei Rechentabellen und einer Modultabelle | 688 | 265 geändert. Keine leere Ausgabe, keine erfassten mathematischen Sonderzeichen, gleiches Ergebnis bei zweiter Anwendung. |
| Uhrzeit | 1’440 Minuten | Jeweils Fahrplan und Aufgabe mit Uhrangabe gegen die erwartete Stunde und Minute. |
| Geld | 10’000 Beträge | 0 bis 9’999 Rappen. Je ein Betrag mit vorangestelltem Fr. und nachgestelltem CHF gegen die erwarteten Franken und Rappen. |
| Rechnung | 2’000 Zahlenpaare | Je mit und ohne Abstände gegen dieselbe erwartete Addition mit offener Lücke. |

Die 688 Felder stammen aus 64 Rechenzeilen einschliesslich früherer Fassungen und 14 Modulzeilen. Sie sind keine Zählung verschiedener aktiver Lektionen. Die Zeichenprüfung ist auf die im Messprogramm genannten Zeichen begrenzt. In den [104 getrennten Verläufen](denkwege-8851142.json) waren Ein- und Ausgaben der schriftlichen Urteile bytegleich zum [vorigen Stand](denkwege-aae6cf5.json).

## Wiederaufnahme

Unter «Weiterlernen» erscheint eine Aufgabe nach der ersten bestätigten Handlung. Die Übersicht nennt das Thema, die Aufgabennummer und den Arbeitsstand. Sie lässt die konkrete Auswahl und die Selbsteinschätzung weg. Alle drei bestätigten Antworten schliessen den Durchlauf ab. Auch eine bewusst offengelassene Antwort zählt dabei als Abgabe. Der letzte Versuch bleibt im Reisebuch.

Nach 24 Stunden Gerätezeit erscheint das Thema unter «Wiederholen». Die frühere Lösung bleibt beim Einstieg verdeckt. «Früheren Versuch ansehen» zeigt sie auf Wunsch. «Ohne Rückblick beginnen» öffnet die erste Aufgabe ohne Hinweise. Die drei Aufgaben sind dieselben. Eine richtige Wahl nach der Pause kann daher auch auf Erinnerung an das Blatt beruhen.

[Acht zusätzliche Pakettests](../../produkt/Packages/Tests/TaskEngineTests/DenkansageTests.swift) prüfen unter anderem die Grenze zwischen Sekunde 86’399 und 86’400 nach der letzten Abgabe, sieben Themen in zwölf Kombinationen aus Kanton und Klasse, eine zurückgestellte Geräteuhr, eine bereits laufende Kartenrunde und den erneuten Aufbau aus einem gespeicherten Heft. Der Wiederaufbau verwendet zwei getrennte Testprofile mit einem Testverfahren für die Speicherung. Verschlüsselung und Bedienung der Ansicht werden dadurch nicht nachgewiesen.

## Neue Beispiele und Rückblick

Bei einer bestätigten Wahl werden die Buchstaben und Brüche mit derselben Leseregel angesagt wie vor der Auswahl. Für den Rückblick gehören Frage, Wahl, Erklärung und Arbeitsauftrag immer zur selben Aufgabe. Die [Bedienung und Grenzen der Prüfung](weiterueben.md) sind gesondert festgehalten.

## Noch am Gerät zu prüfen

- In «Weiterlernen» nach einem Hinweis und nach einer Abgabe wieder einsteigen. Nach Fälligkeit beide Einstiege mit grosser Schrift und VoiceOver auf vorweggenommene Antworten prüfen. «Ohne Rückblick beginnen» muss ohne alte Hinweise starten. Bei «Früheren Versuch ansehen» müssen Antworten und Hilfen der richtigen Runde erscheinen.


Die [vier Bildproben](../../produkt/App/ChnobelUITests/LernmaterialUITests.swift) prüfen nach dem Hilferuf den sichtbaren Textanfang vor jeder Suchgeste. Das [Bildheft](../../produkt/App/Chnobel/Views/BildwegView.swift) richtet ihn am oberen Rand aus. Die Rückkehr nach App-Neustart braucht einen eigenen Gerätenachweis.

- Bei kleiner und sehr grosser Schrift zuerst einen Bildhinweis öffnen. Kein Wischen vor der Sichtprüfung. Den Anfang des Hinweises mit VoiceOver anspringen und danach zur Wahl wechseln.
- Ohne Vorwissen über die Lösung eine Gleichung, eine Bruchaufgabe und die Zeitkarte mit Schaltersteuerung durchgehen. Reihenfolge der vorgelesenen Werte mit der sichtbaren Reihenfolge vergleichen.
- Vom Auftrag während des Vorlesens zur Hilfe wechseln, beenden, den Hintergrund aufrufen und erneut öffnen. Kein alter Ton darf in der neuen Aufgabe hörbar sein.
- Kunstwort über die Vorlesetaste und getrennt über VoiceOver prüfen. Den funktionalen Unterschied zwischen Lesen, Buchstabieren und Hören vermerken. Die Wahl belegt keine eigenständige Leseleistung.
- Auf einem Gerät ohne geeignete Stimme den Ausfall und die vollständig bedienbare Textfassung prüfen. Die tatsächliche Verständlichkeit für Kinder bleibt offen.

## Originalton in der Fragehilfe · 8851142

Bei einem Wortpaar, «der Morgen» oder «eine Bitte» steht unter der deutschen Erklärung ein gesondert anwählbarer Ausdruck auf Englisch oder Französisch. Die Schaltflächen benennen Erklärung oder Original und die Sprache des Originals. Für den Vergleich einer Wortkarte wird die Antwort erst beim Öffnen sichtbar. Die [Pakettests](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52418977192/job/162149762646) prüfen die Auswahl der Sprache und des Worts in beiden Kantonen. Die [Geräteprüfung](geraetecheck.md) muss die tatsächliche Aussprache, die Bedienung mit VoiceOver und das Verhalten bei fehlender Stimme bestätigen.
