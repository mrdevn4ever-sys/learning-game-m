# Bilder entdecken

**Lernreise → Bilder entdecken** verbindet 48 selbst gezeichnete Motive in acht Gruppen mit Bildspielen und einem dreisprachigen Wörterbuch. Die [Bildtafel](bildwoerter.svg) zeigt den Wortschatz aller Stufen zusammen. Die App wählt die Sprachen des aktiven Profils. Die Abbildung stammt aus einer lokalen Vektorausgabe der Zeichenpfade, kein iPad-Bildschirmfoto.

![Deutsch, Englisch und Französisch für 48 Motive aus acht Gruppen](bildwoerter.svg)

## Ausprobieren

Im ersten Schuljahr auf die Katze tippen, nochmals auf die Katze und dann auf **Gleiches Bild finden**. Das Beispiel zeigt am Apfel, wie zwei passende Bilder aussehen. Eine markierte Wahl kann gewechselt werden. Nur das Häkchen bestätigt die Antwort. Die Pausentaste oben schliesst das Blatt. Beim nächsten Öffnen derselben Klasse und desselben Kantons sind Wahl, Hilfe und schon bestätigte Rückmeldung vorhanden.

| Spiel | Aufgabe | Was die Hilfe verändert |
|---|---|---|
| Gleiches Bild | Ein Motiv unter drei Bildern finden | Das Vorbild wird grösser. Ein Satz beschreibt ein sichtbares Merkmal. |
| Gleich viele | Ein bis sechs Punkte mit einer Bildmenge vergleichen | Punkte einzeln markieren und wieder freigeben. Die Gegenstände stehen jetzt im gleichen Raster. |
| Reihe | Eine Folge mit zwei oder drei Stellen pro Gruppe fortsetzen | Die einzelnen Wiederholungen stehen untereinander. Auch eine zweite oder dritte Stelle kann fehlen. |
| Wort und Bild | Zu einem Wort ein Bild wählen | Ein sichtbares Merkmal hilft. Die Beschreibungen der Auswahl für VoiceOver verwenden andere Wörter. |
| Bilderrätsel | Ein Motiv anhand einer Beschreibung finden | Die Hilfe nennt den Anfangsbuchstaben des deutschen Nomens. |

**Wörterbuch.** In allen Klassen gibt es die deutschen Wörter mit Artikeln, gebräuchlichen Mehrzahlformen und einem Beispielsatz. Ab der dritten Klasse erscheint in Luzern Englisch und in Bern Französisch. Ab der fünften sind beide Sprachen verfügbar. Wort und Satz lassen sich getrennt und wiederholt mit der passenden lokalen Stimme anfordern. Ohne Stimme bleiben Bilder, Texte und Beispiele benutzbar. Für Paar, Menge und Reihe gibt es vor dem ersten Versuch jeweils auch ein Bildbeispiel mit einer anderen Motivgruppe. Das sichere Navigieren ohne Lesen ist damit noch nicht nachgewiesen.

**Runden.** Jede Runde beginnt mit sechs Aufgaben. Nach einer nicht passenden Wahl oder nach Öffnen der Hilfe gibt es höchstens einen zweiten Durchgang für diese Aufgabe. Die richtige Position und die Alternativen ändern sich. Bei Mengen bleibt die Anzahl gleich, das gezählte Motiv wechselt. Ein Tonwunsch allein verlängert die Runde nicht. Ausgelassene Aufgaben bleiben ohne Wertung. Nach der letzten Aufgabe kann das Kind die bestätigten Wahlen nochmals anschauen. Die Runde vergibt keine Note.

**Lernstand.** Das [Bildheft](../../produkt/Packages/Sources/TaskEngine/Bildheft.swift) führt je Kanton und Klasse einen offenen Stand im Bildprofil. Das [geschützte Reisebuch](../../produkt/App/Chnobel/Views/BildwegView.swift) zeigt bis zu 20 bestätigte Wahlen, der freigegebene Textbericht alle bestätigten Wahlen. Darin stehen unter anderem Motivkennung, Aufgabe, gewählte Antwort, Durchgang, Hilfe und Vorlesewunsch. Das Umordnen derselben Aufgabe belegt keinen zeitversetzten Transfer. Die App leitet aus einer Wahl weder flüssiges Lesen noch Zuhören, Aussprache, eine Diagnose oder eine allgemeine Sprachstufe ab.

## Prüfungen und Grenzen

- Die [Wortprüfung](../../produkt/Packages/Tests/TaskEngineTests/BildwortTests.swift) kontrolliert alle 48 Einträge, ihre Sätze und Zuordnungen. Für jedes Motiv gibt es einen separaten Hinweis auf das gezeichnete Bild.
- Die [fachlichen Gegenproben](../../produkt/Packages/Tests/TaskEngineTests/BildfolgeTests.swift) berechnen die richtige Wahl aus der Vorlage vor dem Vergleich mit dem Schlüssel. 576 Kombinationen aus Kanton, Klasse, Gruppe und Spiel durchlaufen Erst- und Zweitversuche. Weitere 1’680 Runden prüfen unter anderem wechselnde Positionen, Motive, Mengen und Lücken. Drei gezielt veränderte lokale Testkopien mit festem Mengenwert, falschem Schlüssel oder festen Alternativen wurden erkannt.
- Die [Ablaufprüfung](../../produkt/Packages/Tests/TaskEngineTests/BildheftTests.swift) deckt unzulässige Spiele, konkurrierende Änderungen, Bestätigung, Auslassen, Hilfe, Ton, erneutes Laden nach jedem Schritt, Profiltrennung, Löschen und Rückblick ab.
- Die 48 Zeichnungen aus [Natur](../../produkt/App/Chnobel/Views/BildweltNatur.swift) und [Alltag](../../produkt/App/Chnobel/Views/BildweltAlltag.swift) wurden lokal über nachgebildete Zeichenmethoden ausgegeben. Die Kontrolle bei 200 Pixeln pro Motiv ergab mindestens zwölf transparente Randpixel auf jeder Seite. Nativ sind noch Textgrösse, Kontraste, schmale Fenster, Lesehilfen, fehlende Stimmen und VoiceOver zu prüfen.
- Die drei [iPad-Fälle](../../produkt/App/ChnobelUITests/LernmaterialUITests.swift) betreffen die offene Wahl nach einem Neustart, das Zählen und Auslassen sowie das Wechseln zwischen Englisch und Französisch in der dritten Klasse. Die unabhängige fachliche, sprachliche und pädagogische Prüfung bleibt offen.

## Vom Suchwort zum Bild

Über die [Fragehilfe](fragehilfe.md) lassen sich alle 48 Bildwörter unabhängig von einer Spielrunde aufrufen. Je nach Klasse erscheinen ein, zwei oder drei Sprachen. Die freiwillige Selbstübung hat keine Abgabe und verändert keine Runde im Bildheft. Im geschützten Reisebuch führt «Bilderwörterbuch» durch acht Gruppen mit je sechs Einträgen. Dort sind auch die Kennung, die Textfassungen und das Bild überprüfbar. Die Liste zeigt alle Einträge unabhängig von der Nutzung.
