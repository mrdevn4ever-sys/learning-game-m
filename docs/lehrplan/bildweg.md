# Bilder entdecken

**Lernreise → Bilder entdecken** verbindet 48 selbst gezeichnete Motive in acht Gruppen mit Bildspielen und einem dreisprachigen Wörterbuch. Die [Bildtafel](bildwoerter.svg) zeigt den Wortschatz aller Stufen zusammen. Die App wählt die Sprachen des aktiven Profils. Die Abbildung stammt aus einer lokalen Vektorausgabe der Zeichenpfade, kein iPad-Bildschirmfoto.

![Deutsch, Englisch und Französisch für 48 Motive aus acht Gruppen](bildwoerter.svg)

## Einen Satz verstehen und nachbauen

Bei «Satz und Bild» kannst du dir einen ganzen Satz anhören oder ihn selbst lesen. Welches Bild passt? Am Anfang hilft ein Beispiel aus einer anderen Gruppe. Tippe ein Bild an und bestätige erst, wenn du sicher bist. Nach einem Tipp oder einer anderen Wahl kommt das Bild am Schluss mit einem neuen Satz noch einmal vor. [Hier findest du alle acht Hefte](satzbilder.md).

Auf Deutsch beschreibt der Tipp ein sichtbares Merkmal. Bei den englischen und französischen Aufgaben kannst du dir die deutsche Bedeutung zeigen lassen. Nach der Bestätigung siehst du das passende Bild. Weicht deine Wahl ab, kannst du beide Beschreibungen vergleichen.

Mit «Satz nachbauen» legst du die drei Teile in der Reihenfolge der Vorlage. Du kannst die Vorlage noch einmal hören, aufdecken oder zudecken. Der erste Vergleich hilft beim Anfang oder beim Tausch der beiden letzten Teile. Beim zweiten abweichenden Versuch siehst du zusätzlich die drei Teile in der gesuchten Reihenfolge. Du darfst die Teile neu mischen. Auch ein sprachlich möglicher anderer Satz kann von der Vorlage abweichen.

Wenn du die geöffnete Hilfe einer Runde nach einer Pause wieder brauchst, bleibst du bei demselben Bild. Die Zusatzübung mit Satzteilen wird beim Schliessen verworfen. Die Auswahl in der Runde bleibt davon unberührt.

## Ausprobieren

Im ersten Schuljahr auf die Katze tippen, nochmals auf die Katze und dann auf **Gleiches Bild finden**. Das Beispiel zeigt am Apfel, wie zwei passende Bilder aussehen. Eine markierte Wahl kann gewechselt werden. Nur das Häkchen bestätigt die Antwort. Die Pausentaste oben schliesst das Blatt. Beim nächsten Öffnen derselben Klasse und desselben Kantons sind Wahl, Hilfe und schon bestätigte Rückmeldung vorhanden.

| Spiel | Aufgabe | Was die Hilfe verändert |
|---|---|---|
| Gleiches Bild | Ein Motiv unter drei Bildern finden | Das Vorbild wird grösser. Ein Satz beschreibt ein sichtbares Merkmal. |
| Gleich viele | Ein bis sechs Punkte mit einer Bildmenge vergleichen | Punkte einzeln markieren und wieder freigeben. Die Gegenstände stehen jetzt im gleichen Raster. |
| Reihe | Eine Folge mit zwei oder drei Stellen pro Gruppe fortsetzen | Die einzelnen Wiederholungen stehen untereinander. Auch eine zweite oder dritte Stelle kann fehlen. |
| Wort und Bild | Zu einem Wort ein Bild wählen | Ein sichtbares Merkmal hilft. Die Beschreibungen der Auswahl für VoiceOver verwenden andere Wörter. |
| Bilderrätsel | Ein Motiv anhand einer Beschreibung finden | Die Hilfe nennt den Anfangsbuchstaben des deutschen Nomens. Wenn er auch zu einer anderen Wahl passt, kommt ein sichtbares Merkmal hinzu. |

**Satz und Bild.** 48 Motive mit je zwei Sätzen für jede der drei Sprachen. Die Sprachen sind dieselben wie im Wörterbuch.

**Wörterbuch.** In allen Klassen gibt es die deutschen Wörter mit Artikeln, gebräuchlichen Mehrzahlformen und einem Beispielsatz. Ab der dritten Klasse erscheint in Luzern Englisch und in Bern Französisch. Ab der fünften sind beide Sprachen verfügbar. Wort und Satz lassen sich getrennt und wiederholt mit der passenden lokalen Stimme anfordern. Ohne Stimme bleiben Bilder, Texte und Beispiele benutzbar. Für Paar, Menge und Reihe gibt es vor dem ersten Versuch jeweils auch ein Bildbeispiel mit einer anderen Motivgruppe. Das sichere Navigieren ohne Lesen ist damit noch nicht nachgewiesen.

**Runden.** Jede Runde beginnt mit sechs Aufgaben. Nach einer nicht passenden Wahl oder nach Öffnen der Hilfe gibt es höchstens einen zweiten Durchgang für diese Aufgabe. Die richtige Position und die Alternativen ändern sich. Bei Mengen bleibt die Anzahl gleich, das gezählte Motiv wechselt. Ein Tonwunsch allein verlängert die Runde nicht. Ausgelassene Aufgaben bleiben ohne Wertung. Nach der letzten Aufgabe kann das Kind die bestätigten Wahlen nochmals anschauen. Die Runde vergibt keine Note.

**Lernstand.** Das [Bildheft](../../produkt/Packages/Sources/TaskEngine/Bildheft.swift) führt je Kanton und Klasse einen offenen Stand im Bildprofil. Das [geschützte Reisebuch](../../produkt/App/Chnobel/Views/BildwegView.swift) zeigt bis zu 20 bestätigte Wahlen, der freigegebene Textbericht alle bestätigten Wahlen. Darin stehen unter anderem Motivkennung, Aufgabe, gewählte Antwort, Durchgang, Hilfe und Vorlesewunsch. Das Umordnen derselben Aufgabe belegt keinen zeitversetzten Transfer. Die App leitet aus einer Wahl weder flüssiges Lesen noch Zuhören, Aussprache, eine Diagnose oder eine allgemeine Sprachstufe ab.

## Prüfungen und Grenzen

Die [Pakettests](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52588262178/job/162722717392) prüfen zusätzlich 192 Satzrunden mit 4’608 abweichenden Wahlen. Beide Profile und die Sprachreihenfolge werden berücksichtigt. Beim Bilderrätsel teilen sich in 276 der 1’440 untersuchten Dreiergruppen zwei Möglichkeiten den gesuchten Anfang, in 42 alle drei. In diesen 318 Fällen ergänzt die App den Buchstaben um einen Hinweis zum Aussehen. Der [Vergleich der acht Hefte](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52588678943/job/162724157510) prüft Wortlaut, Reihenfolge, Auflösung und 1’056 absichtliche Änderungen an Kopien.

Die [Bildtafel](bildwoerter.svg) und die Messung der Bildränder unten stammen aus dem früheren Zeichenstand. Die Gitarre im [aktuellen Zeichenprogramm](../../produkt/App/Chnobel/Views/BildweltAlltag.swift) hat sechs Saiten und sechs Wirbel. Der Hinweis zum Schmetterling benennt die vier grossen Flecken. Die Darstellung am Gerät und die Merkmale der neuen Satzaufgaben sind unabhängig zu prüfen.

- Die [Wortprüfung](../../produkt/Packages/Tests/TaskEngineTests/BildwortTests.swift) kontrolliert alle 48 Einträge, ihre Sätze und Zuordnungen. Für jedes Motiv gibt es einen separaten Hinweis auf das gezeichnete Bild.
- Die [fachlichen Gegenproben](../../produkt/Packages/Tests/TaskEngineTests/BildfolgeTests.swift) berechnen die richtige Wahl aus der Vorlage vor dem Vergleich mit dem Schlüssel. 576 Kombinationen aus Kanton, Klasse, Gruppe und Spiel durchlaufen Erst- und Zweitversuche. Weitere 1’680 Runden prüfen unter anderem wechselnde Positionen, Motive, Mengen und Lücken. Drei gezielt veränderte lokale Testkopien mit festem Mengenwert, falschem Schlüssel oder festen Alternativen wurden erkannt.
- Die [Ablaufprüfung](../../produkt/Packages/Tests/TaskEngineTests/BildheftTests.swift) deckt unzulässige Spiele, konkurrierende Änderungen, Bestätigung, Auslassen, Hilfe, Ton, erneutes Laden nach jedem Schritt, Profiltrennung, Löschen und Rückblick ab.
- Die 48 Zeichnungen aus [Natur](../../produkt/App/Chnobel/Views/BildweltNatur.swift) und [Alltag](../../produkt/App/Chnobel/Views/BildweltAlltag.swift) wurden lokal über nachgebildete Zeichenmethoden ausgegeben. Die Kontrolle bei 200 Pixeln pro Motiv ergab mindestens zwölf transparente Randpixel auf jeder Seite. Nativ sind noch Textgrösse, Kontraste, schmale Fenster, Lesehilfen, fehlende Stimmen und VoiceOver zu prüfen.
- Die drei [iPad-Fälle](../../produkt/App/ChnobelUITests/LernmaterialUITests.swift) betreffen die offene Wahl nach einem Neustart, das Zählen und Auslassen sowie das Wechseln zwischen Englisch und Französisch in der dritten Klasse. Die unabhängige fachliche, sprachliche und pädagogische Prüfung bleibt offen.

## Vom Suchwort zum Bild

Über die [Fragehilfe](fragehilfe.md) lassen sich alle 48 Bildwörter unabhängig von einer Spielrunde aufrufen. Je nach Klasse erscheinen ein, zwei oder drei Sprachen. Die freiwillige Selbstübung hat keine Abgabe und verändert keine Runde im Bildheft. Im geschützten Reisebuch führt «Bilderwörterbuch» durch acht Gruppen mit je sechs Einträgen. Dort sind auch die Kennung, die Textfassungen und das Bild überprüfbar. Die Liste zeigt alle Einträge unabhängig von der Nutzung.
