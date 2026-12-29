# Zwei Hinweise vergleichen

[Produktstand 153100b](abnahme.md) · [108 Ausgangsfälle](forscherfaelle.md) · [Pakettests](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52474324636/job/162333250927) · [Zusätzliche Kontrollen](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52474608490/job/162334201408) · [Offene Geräteprüfung](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52475153502)

[108 offene Aufträge und Beobachtungen](forscherheft.md) ergänzen die Wahlaufgaben in der App und auf Papier. Für jeden Auftrag gibt es eine eigene Rückfrage. Die [Fundstellen für beide Kantone](forschertransfer.tsv) trennen die Klasse der Geschichte von derjenigen der Lernstation.

## So arbeitet ein Kind mit den Hinweisen

Im Rückblick nach der zweiten Geschichte auf **Zwei Hinweise vergleichen** tippen. Die App bietet einen neuen Fall an. Ein Beispiel aus der ersten Klasse ist die Rollenverteilung zwischen Ente und Frosch. Wie oft die Karte unterwegs war, sagt noch nicht, wer sie abgegeben hat. Wenn die Ente sie zuerst bringt und später selbst bekommt, ist der Rollenwechsel erkennbar.

Die App vertauscht die Plätze der beiden Hinweise beim Öffnen nach dem Zufallsprinzip. Bis zur Bestätigung lässt sich die Wahl ändern. Nach einem Fehlversuch erscheint eine Rückfrage. Beim erneuten Vergleichen bleibt der Tipp sichtbar und die Wahl wird frei. Nach einer passenden Wahl erklärt die App, wie die beiden Hinweise zu beurteilen sind. Beide bleiben zum Lesen und Anhören erhalten. Die Übung kann jederzeit geschlossen werden.

## Wie die Aufgabe an den ersten Vergleich anschliesst

| Ausgangslage | Arbeitsweise im Zusatzfall |
|---|---|
| Idee und Grund noch offen | Zuerst die Frage klären. |
| Idee passt, der Grund fehlt | Für beide Möglichkeiten «Das passt, weil …» ergänzen. |
| Grund passt, die Idee bleibt offen | Jeden Hinweis einzeln zur Frage in Beziehung setzen. |
| Beides passt, im zweiten Fall wich die Wahl ab oder die Erklärung war offen | Geänderte Angaben suchen. |
| Beide Fälle passen, beim ersten waren Hilfen offen | Vor dem Tipp eine eigene Vermutung bilden. |
| Beide Fälle passen ohne vorherige Hilfe | Zusätzlich erklären, wofür der andere Hinweis nicht ausreicht. |

Eine einzelne Wahl erlaubt keine Diagnose. Die Zusatzaufgabe vergibt keine Punkte, verändert keine Termine und schreibt nichts ins Heft. Im Lernmaterial bleibt die ganze Runde ohne Eintrag. Auf dem Heftweg gelten die bisherigen Beobachtungen und Termine. Der Wissensstand muss auch an weiteren Aufgaben und tatsächlichen Arbeiten beurteilt werden.

## Hinweise zur Gegenprüfung

Im folgenden Verzeichnis steht der tragfähige Hinweis jeweils oben. Die Überschriften verweisen auf den Ausgangsfall. Dessen Code ist ein Bezug im App-Register. Die Zuordnung der neuen Aufgabe zur jeweiligen Kompetenz und ihre altersgemässe Formulierung müssen noch unabhängig beurteilt werden.

Die [Swift-Tests](../../produkt/Packages/Tests/TaskEngineTests/ForscherfallTests.swift) prüfen 108 Fälle mit zwei Anordnungen, mit und ohne Tipp. In jeder der 432 Kombinationen kommen sowohl die direkte Wahl als auch ein Fehlversuch mit Korrektur vor. Zusätzlich prüfen sie die sechs Einstiege für jeden Fall. Der [getrennte Abgleich](../../steuerung/werkzeuge/lernreise/forscherbelege.py) liest die vier Ausgangskataloge und die neue Tabelle. Er prüft unter anderem eindeutige Texte, Stufen und Antwortfelder. Je Fall werden sechs fehlerhafte Fassungen vorgelegt. Für 18 ausgewählte Aufgaben gibt es ergänzende Rechen- und Wortlautprüfungen. Die Tests messen keinen Lernerfolg.

## Klasse 1

### Es klopft am Tor · D.6.C.1.c

Am Brunnen sitzt eine Katze. Im Märchen könnte sie ein verzauberter Prinz sein. Was spricht dafür?

- Sie trägt einen Ring und ruft «Ich war der Königssohn!»
- Sie trinkt aus dem Brunnen im Schlosshof.

**Tipp** · Was erzählt die Katze selbst?

Die Katze spricht und nennt sich Königssohn. Am Brunnen könnte auch eine ganz gewöhnliche Katze trinken.

### Das Buch vom roten Boot · D.6.B.1.a

Auf einem Buch steht Lio. Hat Lio die Geschichte geschrieben? Welche Zeile zeigt es?

- Die Geschichte ist von Lio.
- Lio hat den Umschlag gemalt.

**Tipp** · Wer hat die Wörter erfunden?

«Die Geschichte ist von Lio» nennt den Verfasser. Wer den Umschlag malt, macht das Bild. Das kann jemand anderes sein.

### Drei bunte Teller · NMG.1.3.a

In einen Korb sollen nur Früchte mit gelber Schale. Welche zwei passen?

- Eine gelbe Birne und eine gelbe Banane.
- Ein grüner Apfel und eine gelbe Birne.

**Tipp** · Schau bei jeder Frucht auf die Farbe aussen.

Birne und Banane sind hier beide gelb. Beim anderen Paar ist die Schale des Apfels grün.

### Zwei Wege ins Bad · NMG.7.3.c

Eli und Kim fahren beide ein Stück mit dem Tram. Welche Notiz zeigt das?

- Eli nimmt Tram und Bus. Kim nimmt Zug und Tram.
- Eli und Kim warten am gleichen Platz.

**Tipp** · Suche das Wort Tram bei beiden Kindern.

In beiden Fahrten kommt das Tram vor. Am gleichen Platz können Kinder auch auf verschiedene Fahrzeuge warten.

### Wo tanzt die Klasse? · MI.1.2.c

Die Einladung zeigt einen Wald. Das Fest ist aber auf dem Schulplatz. Was zeigt dir den Ort?

- Auf der Karte steht «Wir feiern auf dem Schulplatz.»
- Auf dem Bild steht ein Baum neben einer Schule.

**Tipp** · Wo steht, wohin du gehen sollst?

Der Satz nennt den Schulplatz. Ein Baum auf einem Bild kann auch nur Schmuck sein.

### Zwei Hasen hüpfen · MI.2.2.a

Der Käfer startet auf Feld 1. Er geht ein Feld vor und wartet dann. Welcher Weg passt?

- Von 1 auf 2. Dann bleibt er auf 2.
- Von 1 auf 2. Dann geht er auf 3.

**Tipp** · Was macht der Käfer beim Warten?

Nur der erste Befehl bewegt den Käfer. Ein zweiter Schritt auf Feld 3 wäre zu viel.

### Der Hut im Zirkus · NMG.1.6.a

Die Ente bringt die Karte zum Frosch. Dann bringt der Frosch sie zur Ente. Woran siehst du, dass sie die Rollen getauscht haben?

- Die Ente bringt die Karte und bekommt sie später.
- Die Karte geht zweimal über den Teich.

**Tipp** · Wer gibt die Karte ab? Wer nimmt sie an?

Die Ente gibt erst und nimmt dann. Beim Frosch ist es umgekehrt. Die Zahl der Wege sagt nur, wie oft die Karte reist.

### Taps über den Bach · NMG.2.2.b

Auf dem Bild siehst du eine Eidechse und einen Stein. Welcher Hinweis zeigt besser, dass der Stein ihr als Ruheplatz dient?

- Die Eidechse ruht oben auf dem Stein.
- Der Stein liegt mitten in der Sonne.

**Tipp** · Wo liegt der Bauch der Eidechse?

Die Eidechse liegt auf dem Stein. So nutzt sie ihn als Platz zum Ruhen. Auch auf einen leeren Stein kann die Sonne scheinen.

### Der Ball in der Zaubershow · NMG.3.1.a

Ein Ball rollt über gleich grosse Felder. Eine Puppe schubst ihn an. Welcher Hinweis zeigt besser, dass er nun schneller rollt?

- In einer Sekunde rollt er zuerst ein Feld weit. Nach dem Schubs schafft er drei in einer Sekunde.
- Nach dem Schubs rollt er über drei Felder bis zum Tor.

**Tipp** · Wie weit rollt der Ball in der gleichen Zeit?

In einer Sekunde kommt er jetzt drei Felder weit statt eines. Der Weg zum Tor allein verrät nicht, wie schnell er vorher war.

### Das Glöckchen im Tanzspiel · NMG.4.1.a

Beim Piratenspiel heisst Trommel «rudern» und Pfeife «anhalten». Welcher Hinweis zeigt am besten, dass die Piraten jetzt rudern sollen?

- Die Trommel ist gerade zu hören.
- Die Piraten sitzen schon im Boot.

**Tipp** · Auf welches Zeichen warten die Piraten?

Das Trommeln ist das Zeichen zum Rudern. Auch wenn das Boot anhalten soll, sitzen die Piraten darin.

### Die Klappe am Puppenbus · NMG.5.1.a

Die Tür am Spielstall ist links fest. Welcher Hinweis zeigt das besser?

- Beim Öffnen bleibt der linke Rand am Stall.
- Beim Öffnen sehe ich links einen Nagel.

**Tipp** · Schau beim Öffnen auf den Rand der Tür. Was bewegt sich?

Am linken Rand dreht sich die Tür. Dort bleibt sie mit dem Stall verbunden. Der Nagel könnte auch nur ein Brett halten.

### Spuren auf der Bühne · NMG.6.2.a

Ein Bild zeigt eine Frau bei der Arbeit. Sie könnte eine Coiffeuse sein. Welcher Hinweis passt besser zu diesem Beruf?

- Sie schneidet einem Kind die Haare.
- Sie nimmt eine Schere aus der Schublade.

**Tipp** · Achte darauf, was die Frau mit ihrem Werkzeug macht.

Haare schneiden gehört zum Beruf der Coiffeuse. Eine Schere braucht auch die Frau, die ein Kleid näht.

### Zwei Wege in den Tag · NMG.7.1.a

Lia und Noé haben vor der Schule beide gesungen. Welcher Hinweis zeigt das besser?

- Lia hat ein Lied gesungen. Noé hat ein anderes Lied gesungen.
- Lia hat ein Lied gesungen. Noé hat ihr zugehört.

**Tipp** · Frag bei jedem Kind, was es selbst getan hat.

Beide haben gesungen. Es darf ein anderes Lied sein. Wer nur zuhört, singt selber noch nicht mit.

### Das Rauschen hinter der Mauer · NMG.8.1.a

Im Park ist eine rote Rutsche. Im Hof ist eine blaue. Im Garten ist eine rote Schaukel. Welcher Hinweis spricht stärker dafür, dass der Igel im Park ist?

- Der Igel sitzt an einer roten Rutsche.
- Der Igel sitzt an einem roten Spielgerät.

**Tipp** · Schau auf die Farbe und auf die Art des Spielgeräts.

Nur im Park ist die Rutsche rot. Im Garten ist die Schaukel auch rot. Die Farbe allein reicht also nicht.

### Wenn die Tücher fliegen · NMG.9.1.c

Zwei Kreisel drehen sich. Der grüne dreht sich länger. Woran erkennst du das am besten?

- Beide starten zusammen. Der blaue Kreisel hält an. Der grüne dreht sich noch.
- Der grüne Kreisel dreht sich viel schneller als der blaue.

**Tipp** · Stell dir vor, du klatschst beim Start und beim Halt jedes Kreisels.

Beide fangen zusammen an. Der grüne Kreisel hält später an und dreht sich länger. Auch ein schneller Kreisel kann früh anhalten.

### Lio und Mia · NMG.10.2.a

Noa baut einen Turm. Er möchte wohl, dass Sam mitbaut. Woran merkst du das am besten?

- Noa reicht Sam einen Stein und fragt «Setzt du ihn obendrauf?»
- Noa zeigt Sam den Turm und sagt «Schau, wie hoch er ist!»

**Tipp** · Was soll Sam tun, wenn es nach Noa geht?

Mit dem Stein und der Frage lädt Noa Sam zum Bauen ein. Beim Zeigen möchte Noa, dass Sam den Turm anschaut. Das geht auch ohne Mitbauen.

### Ein Brief im Nest · NMG.11.1.a

Im Märchen knackt es im Wald. Das Häschen hat wohl Angst. Welche Stelle zeigt das am besten?

- Es zittert und flüstert «Hoffentlich findet mich niemand!»
- Es hebt die Ohren und sagt «Da knackt ein Ast.»

**Tipp** · Hör auf die Worte des Häschens. Was wünscht es sich?

Das Häschen zittert und will sich verstecken. Das passt zu Angst. Die Ohren hebt es auch, wenn es nur gut zuhört.

### Die Kiste für das Fest · NMG.12.4.a

Beim Fest macht der Igel wohl Musik. Woran siehst du das am besten?

- Er schlägt die Trommel zum Lied.
- Er trägt die Trommel in den Saal.

**Tipp** · Was tut der Igel mit der Trommel? Wann hörst du sie?

Beim Lied macht der Igel mit der Trommel Musik. Beim Tragen hilft er, die Sachen in den Saal zu bringen. Ob er auch spielt, bleibt offen.

## Klasse 2

### Der silberne Faden · D.6.C.1.d

Ein Riese will den Weg ins Tal auch im Dunkeln finden. Was verrät seinen Plan?

- An jeder Abzweigung hängt er eine leuchtende Laterne auf.
- Er trägt eine Laterne aus Gold mit sich.

**Tipp** · Achte darauf, wo der Riese etwas zurücklässt.

Die Lichter markieren jede Abzweigung. Das Gold verrät nur, woraus die Laterne besteht.

### Vor dem grossen Auftritt · D.6.A.2.b

Eine Maus ist rücksichtsvoll. Woran merkst du das am besten?

- Sie stellt die trommelnde Band weiter weg vom schlafenden Frosch.
- Sie läuft ganz leise durch den leeren Keller.

**Tipp** · Wer hat etwas vom Verhalten der Maus?

Die Maus sorgt dafür, dass der Frosch weiterschlafen kann. Warum sie im Keller leise ist, wissen wir nicht.

### Willkommen im Kreis · NMG.12.3.a

Jeden Morgen begrüsst die Klasse den Stoffbären gleich. Was zeigt die Wiederholung an allen drei Tagen?

- Am Montag, Dienstag und Mittwoch winken alle dem Bären.
- Am Montag singen alle für den Bären zwei Lieder.

**Tipp** · An wie vielen Tagen passiert das Gleiche?

Das Winken kommt an allen drei Tagen vor. Die zwei Lieder hören wir nur an einem Tag.

### Das Rasseln im Hörspiel · NMG.4.2.a

In der Hörgeschichte klappert es. Rad und Wagen stehen im Hof. Was spricht stärker für den Wagen als Quelle?

- Nur der Wagen rollt weiter. Es klappert noch. Beim Anhalten wird es still.
- Das Rad und der Wagen fahren oft zusammen los.

**Tipp** · Wann beginnt und wann endet das Geräusch?

Das Klappern folgt hier allein dem Wagen. Wenn beide losfahren, weisst du noch nicht, welcher von beiden klappert.

### Die Spur im Schnee · MI.1.3.b

Dein Foto zeigt zwei rote Boote im Wasser. Am Rand hast du ein blaues Boot dazu gemalt. Welche Zeile beschreibt nur das Foto?

- Zwei rote Boote schwimmen im Wasser.
- Drei bunte Boote schwimmen im Wasser.

**Tipp** · Was war vor dem Malen schon zu sehen?

Auf dem Foto sind nur die zwei roten Boote. Das blaue Boot hast du später ergänzt.

### Wo steckt das Boot? · MI.2.3.c

Du suchst die Datei «Mond». Was zeigt dir sicher, dass du im Ordner «Nacht» suchen sollst?

- Neben «Mond» steht «Gespeichert in Nacht».
- Der Mond ist oft nachts zu sehen.

**Tipp** · Vergleiche den Bildinhalt mit der Angabe zum Speichern.

Der Speicherort nennt den Ordner. Ein Bild vom Mond könnte auch bei «Bilder» liegen.

### Das Fest der Stofftiere · NMG.1.2.b

Beim Abschied winkt das Bärenkind. Es sagt «Jetzt mag ich keine Umarmung.» Was spricht am stärksten dafür, ihm zu winken?

- Es winkt selbst und möchte jetzt nicht umarmt werden.
- Es hat die anderen beim Ankommen umarmt.

**Tipp** · Was zeigt das Bärenkind jetzt?

Es zeigt und sagt, was es jetzt mag. Mit einem Winken bleibt genug Platz. Beim Abschied darf es etwas anderes wollen als bei der Begrüssung.

### Die beiden Nachtgäste · NMG.2.4.a

Zwei Vögel sind auf einer Karte gemalt. Beide haben einen gelben Schnabel. Einer hat lange Beine, der andere kurze. Welcher Vergleich zeigt am besten, was gleich und was anders ist?

- Die Schnäbel sind gleich gelb, die Beine verschieden lang.
- Beide Vögel haben gelbe Schnäbel und stehen auf zwei Beinen.

**Tipp** · Schau zuerst auf die Farbe und dann auf die Länge.

Gelb ist bei beiden gleich. Lang und kurz zeigen den Unterschied. Wenn du nur die Beine zählst, erfährst du nichts über ihre Länge.

### Die geheime Papierwerkstatt · NMG.3.4.b

Für ein Fernrohr hat ein Kind ein Blatt Papier verändert. Welche Spur zeigt am besten, dass es das Blatt gerollt hat?

- Die beiden langen Ränder liegen übereinander. Dazwischen ist eine runde Röhre.
- Das Blatt ist noch ganz. Die beiden kurzen Ränder sind glatt.

**Tipp** · Wie sieht das Fernrohr aus, wenn du von vorn hineinschaust?

Eine runde Röhre entsteht, wenn du das Blatt um sich selbst wickelst. Bei einem gefalteten Blatt können die Ränder auch glatt bleiben.

### Wind auf dem Festplatz · NMG.4.4.1b

Auf der Wiese steigt ein Drachen. Daneben versuchen Kinder, Federn auf der Hand zu tragen. Was zeigt am besten, dass derselbe Wind hilft und stört?

- Der Drachen steigt höher. Die Federn wehen von den Händen.
- Das Gras biegt sich beim Drachen und auch bei den Federn.

**Tipp** · Was soll bei jedem Spiel gelingen?

Der Drachen soll steigen. Die Federn sollen auf den Händen bleiben. Der Wind hilft nur beim Drachen. Am Gras siehst du bloss, dass es an beiden Orten windet.

### Erfindung für den Lesewurm · NMG.5.3.b

Auf einem Bild tropft Farbe vom Pinsel auf den Tisch. Auf dem nächsten hat die Klasse eine Schale gebaut. Welcher Hinweis zeigt besser, welches Problem die Schale löst?

- Die Tropfen landen in der Schale. Der Tisch bleibt sauber.
- Die Schale ist so lang wie der Pinsel.

**Tipp** · Was war beim Malen vorher lästig? Schau, was sich daran geändert hat.

Die Schale fängt die Farbe auf. So gibt es keine Flecken auf dem Tisch. Die Länge verrät dir nur, dass der Pinsel hineinpassen könnte.

### Die Spur der roten Fäden · NMG.6.3.b

Die Bilder zeigen, wie Saft entsteht. Welcher Hinweis zeigt besser, dass am Anfang ganze Äpfel stehen?

- Ein Mann kippt ganze Äpfel in die leere Mühle.
- Auf den vollen Flaschen kleben Bilder von Äpfeln.

**Tipp** · Folge dem Saft zurück bis zu dem, was in die Mühle kommt.

Die Äpfel kommen in die Mühle. Aus den zerkleinerten Äpfeln wird der Saft gepresst. Das Bild auf der Flasche zeigt dir keinen Arbeitsschritt.

### Post von der Insel Luma · NMG.7.2.b

Im Dorf Moos wohnen die Leute auf verschiedene Arten. Welcher Hinweis zeigt das besser?

- Im Dorf lebt eine Familie auf einem Hausboot, eine andere in einem Haus am Ufer.
- Am Ufer steht ein Wohnhaus. Daneben liegen drei Boote.

**Tipp** · Woran erkennst du, ob jemand dort wohnt?

Im Haus und auf dem Hausboot wohnen Menschen im selben Dorf. Die Boote am Ufer könnten auch nur für Ausflüge da sein.

### Das Fenster vom Schulzimmer · NMG.8.3.a

Auf dem Dorfplatz gibt es jetzt ein Schachfeld. Welcher Hinweis zeigt besser, dass es zwischen Mai und Juli neu dazugekommen ist?

- Im Mai siehst du dort nur graue Platten. Im Juli ist darauf ein Schachfeld aufgemalt.
- Auf dem Bild vom Juli siehst du zum ersten Mal Kinder auf dem Schachfeld spielen.

**Tipp** · Schau auf dieselbe Stelle am Boden. Was zeigen die Bilder zu verschiedenen Zeiten?

Im Mai waren die Platten noch grau. Im Juli siehst du darauf die Felder. Die Kinder könnten auch auf einem Feld spielen, das schon lange da ist.

### Der Blick in den Hof · NMG.9.3.b

Du zeichnest einen alten Bauernhof. Hinter dem Haus war wohl ein Brunnen. Welche Spur auf dem Plan spricht am besten dafür?

- Ein Pfeil mit dem Wort «Brunnenrand» zeigt auf einen Steinring hinter dem Haus.
- Hinter dem Haus liegt ein Stück von einem alten Eimer.

**Tipp** · Schau, welche Spur zu einem festen Ort gehört. Was könnte jemand getragen haben?

Der Pfeil nennt den Ring als Rand des Brunnens. Damit kennst du den Platz. Den Eimer konnte jemand auch weit vom Brunnen abstellen.

### Das Haus mit der gelben Tür · NMG.10.3.c

Im Dorfspiel suchst du das Museum. Dort kannst du sehen, wie die Leute früher lebten. Welches Schild hilft dir am besten?

- «Hier zeigen wir euch eine Küche und Spielsachen von vor hundert Jahren.»
- «Hier könnt ihr in einem hundert Jahre alten Haus zu Mittag essen.»

**Tipp** · Was kannst du in dem Haus über früher erfahren?

In der Ausstellung siehst du alte Dinge aus dem Alltag. Das andere Haus ist zwar alt, doch das Schild lädt nur zum Essen ein.

### Glück auf einem Zettel · NMG.11.2.b

Yara sagt «Mut kann ganz leise sein.» Welches Beispiel erklärt ihre Idee besser?

- Ein Kind traut sich trotz Angst, ganz leise um Hilfe zu bitten.
- Ein Kind liest ganz leise, weil nebenan jemand schläft.

**Tipp** · Was ist wohl schwer für das Kind? Lies beide Beispiele noch einmal.

Wer sich trotz Angst etwas traut, zeigt Mut. Dazu kann eine leise Bitte reichen. Beim Lesen nimmt das Kind Rücksicht. Ob es dazu Mut braucht, erfahren wir nicht.

### Der Gast im Erzählkreis · NMG.12.3.b

Im Puppentheater soll eine Glocke die Pause ankündigen. Was zeigt am besten, dass das ein festes Zeichen ist?

- Bei jedem Stück läutet die Glocke vor der Pause. Dann gehen die Gäste in den Hof.
- Bei jedem Stück hängt die Glocke an der Bühne. Heute läutet sie zum ersten Mal vor der Pause.

**Tipp** · Was passiert bei jedem Stück kurz vor der Pause?

Die Glocke läutet jedes Mal vor der Pause. So kennen die Gäste das Zeichen. Hängt sie immer dort und läutet nur heute, ist noch kein festes Zeichen zu erkennen.

## Klasse 3

### Ein Hut fliegt vorbei · D.6.A.1.d

Beim Fest ist nur ein Kind im Ballon. Alle anderen bleiben unten. Welcher Satz zeigt, dass das Kind im Ballon erzählt?

- «Unser Schulhaus wird unter mir immer kleiner.»
- «Der Ballon steigt über den Kirchturm.»

**Tipp** · Wo ist das Ich im Verhältnis zum Schulhaus?

«Unter mir» und das kleiner werdende Schulhaus zeigen den Blick von oben. Auch vom Boden aus sieht man den Ballon steigen.

### Der Koffer im Schnee · D.6.C.1.f

Ein Stück Papier stammt wohl aus einer Spielanleitung. Was ist der stärkere Hinweis?

- «Wer eine Sechs würfelt, darf nochmals ziehen.»
- «Die Tante bringt einen grünen Würfel mit.»

**Tipp** · Was sagt dir, wie du spielen sollst?

Eine Spielregel verknüpft den Wurf mit der erlaubten Handlung. Der Satz über die Tante könnte auch eine Geschichte beginnen.

### Vom Heft zum Kreisel · NMG.6.4.c

Auf dem Tauschfest verbindet ein Bon zwei Geschäfte. Welche Beobachtung zeigt das?

- Lin erhält für ein Heft einen Bon und gibt diesen für ein Spiel aus.
- Lin tauscht ein Heft gegen ein Spiel. Ein Bon liegt daneben.

**Tipp** · Verfolge denselben Bon von Hand zu Hand.

Lin erhält den Bon beim ersten Tausch und bezahlt damit beim zweiten. Ein Bon auf dem Tisch könnte unbenutzt bleiben.

### Futter am Bach · NMG.2.1.d

Auf der Wiese holt eine Hummel Nahrung direkt aus einer Blüte. Welche Beobachtung spricht am deutlichsten dafür?

- Die Hummel steckt den Rüssel hinein und saugt Nektar.
- Die Hummel sitzt auf einem Blatt neben der Blüte.

**Tipp** · Was muss man sehen, um eine Nahrungsquelle zu erkennen?

Das Saugen zeigt die direkte Aufnahme von Nektar. Ein Sitzplatz neben der Blüte kann auch nur ein Ruheplatz sein.

### Eine Meldung mit Donner · MI.1.2.d

Die Klasse behauptet, ihr Podcast informiert und unterhält. Welcher Ausschnitt zeigt beides am besten?

- Eine Quatschfigur erzählt einen Witz und nennt danach die Öffnungszeit der Bücherei.
- Zwei Kinder tragen mit verschiedenen Stimmen das Wochenprogramm vor.

**Tipp** · Was erfährst du und was soll dich zum Lachen bringen?

Der Witz soll unterhalten, die Öffnungszeit informiert. Verschiedene Stimmen beim Vorlesen belegen allein noch keinen unterhaltenden Teil.

### Die Töpfe auf dem Band · MI.2.2.c

Ein Roboter prüft jedes Paket und dreht nur Pakete mit Pfeil um. Welche Beobachtung unterscheidet ihn von einem Roboter, der alle umdreht?

- Ein Paket ohne Pfeil fährt unverändert durch.
- Ein Paket mit Pfeil wird umgedreht.

**Tipp** · Bei welchem Paket müssten die Roboter etwas Verschiedenes tun?

Nur beim Paket ohne Pfeil unterscheiden sich die Regeln. Das Paket mit Pfeil drehen beide um.

### Die Geräuschspur · NMG.1.1.c

Im Bauklub will Kim zeigen, wie genau sie nach Plan bauen kann. Sami zeichnet die Pläne. Welche Spur spricht stärker für Kims Können?

- Auf Kims Modell stehen alle sechs Türme genau an den eingezeichneten Stellen.
- Auf Samis Plan sind die sechs Türme mit dem Lineal gezeichnet.

**Tipp** · Was kannst du am fertigen Bauwerk prüfen?

Die Standorte im Modell stimmen mit dem Plan überein. Die geraden Striche zeigen, wie Sami gezeichnet hat. Über Kims Bauwerk sagen sie wenig.

### Wo rollt die Bühne? · NMG.2.6.f

Im Planspiel bekommt der Schulgarten einen Sitzplatz. Die jungen Kräuter sollen frei bleiben. Was zeigt am besten, dass der Platz am Tor passt?

- Alle Bänke stehen auf Kies. Auch der Weg zum Sitzplatz verläuft ganz auf Kies.
- Die Bank am Tor ist kürzer als die Bank auf dem Pausenplatz.

**Tipp** · Wo stehen die Bänke und wo gehen die Kinder durch?

Sitzen und Hinlaufen sind auf dem Kies möglich. Die Kräuter bleiben frei. Auch eine kurze Bank könnte mitten auf den Kräutern stehen.

### Die Kette an der Kasse · NMG.3.3.c

In der Küche liegen zwei Löffel, einer aus Holz und einer aus Metall. Welcher Hinweis erklärt besser, warum sie nach Aufgabe zusammengehören, nach Material aber getrennt sind?

- Mit beiden rühre ich die Suppe. Einer ist aus Holz, der andere aus Metall.
- Beide haben einen langen Griff. Der eine Löffel glänzt mehr als der andere.

**Tipp** · Was tust du mit den Löffeln und woraus bestehen sie?

Rühren ist die gemeinsame Aufgabe. Holz und Metall sind zwei verschiedene Stoffe. Griff und Glanz beschreiben nur das Aussehen.

### Die halbe Drehung der Sterneninsel · NMG.4.5.c

Eine Lampe beleuchtet die Modell-Erde. Eine Stadt war eben im Licht. Welcher Hinweis zeigt besser, dass es dort nach dem Drehen Nacht ist?

- Die Stadt liegt jetzt auf der dunklen Seite der Kugel.
- Die Stadt ist auf der Kugel ein Stück nach rechts gewandert.

**Tipp** · Wo trifft das Licht der Lampe auf die Kugel?

Auf der dunklen Seite erreicht das Licht die Stadt nicht. Das steht im Modell für Nacht. Ein kleines Stück nach rechts kann auch noch im Licht liegen.

### Die Wippe in der Zirkusnummer · NMG.5.1.c

Eine Stange hängt genau in der Mitte und ist im Gleichgewicht. An jede Seite kommt eine gleich schwere Muschel. Welcher Hinweis spricht stärker dafür, dass die linke Seite sinkt?

- Links hängt die Muschel 9 cm von der Mitte entfernt, rechts nur 5 cm.
- Die linke Muschel ist breiter als die rechte.

**Tipp** · Stell dir vor, du schiebst eine Muschel an der Stange nach aussen. Was ändert sich dabei?

Bei gleichem Gewicht zieht die Muschel weiter aussen ihre Seite stärker nach unten. Links sind es 9 cm statt 5 cm. Die Breite zeigt dir den Abstand zur Mitte nicht.

### Post für drei Klassen · NMG.6.1.c

Für ein Schattenspiel schneidet ein Team Figuren aus. Ein zweites klebt Stäbe daran. Dann probt das Spielteam. Welcher Hinweis zeigt besser, dass jetzt das Klebeteam dran ist?

- Alle Figuren sind ausgeschnitten. Die Stäbe liegen noch lose daneben.
- Das Spielteam wartet hinter dem Vorhang auf die ausgeschnittenen Figuren.

**Tipp** · Welche Arbeit muss fertig sein, bevor das Klebeteam anfangen kann?

Die Formen sind fertig, doch die Stäbe fehlen noch an den Figuren. Jetzt kann das Klebeteam loslegen. Das Spielteam könnte auch schon warten, während die anderen noch schneiden.

### Das Boot zum Musikraum · NMG.7.3.d

Der Töpferkurs beginnt jeden Freitag um 14 Uhr direkt an der Tramhaltestelle. Welcher Hinweis hilft besser zu prüfen, ob die Linie 3 für jede Kurswoche passt?

- Im Fahrplan der Linie 3 steht für jeden Freitag die Ankunft um 13.52 Uhr.
- Letzten Freitag hielt die Linie 3 schon um 13.48 Uhr dort.

**Tipp** · Prüfe den Wochentag und die Uhrzeit. Für wie viele Freitage gilt die Angabe?

Laut Plan bleiben jeden Freitag acht Minuten bis zum Kurs. Eine besonders frühe Ankunft an einem einzelnen Freitag verrät dir noch nichts über die übrigen Wochen.

### Ein Punkt für die Trommel · NMG.8.5.d

Im Gartenplan liegen oben drei Beete. Ein Stern steht für Mais, ein Kreis für Erbsen. Welcher Hinweis zeigt besser, dass der Stern ins obere linke Feld gehört?

- Von links nach rechts wachsen oben Mais, Erbsen und Rüben.
- Oben wachsen die Erbsen in der Mitte, gleich neben dem Mais.

**Tipp** · Stell dir drei Felder nebeneinander vor. Wie viele Nachbarn hat das mittlere Feld?

Mais steht ganz links und sein Zeichen ist der Stern. Neben dem mittleren Erbsenbeet gibt es zwei Plätze. Die Angabe «neben» lässt beide zu.

### Der gleiche Anfang? · NMG.9.1.d

Im Ferienlager gibt es drei Abende am Feuer. Die Gruppe sagt «Wir hören immer zur gleichen Zeit auf, auch wenn das Programm wechselt.» Welcher Eintrag belegt das besser?

- Singen bis 20 Uhr, Rätseln bis 20 Uhr, Erzählen bis 20 Uhr.
- Vor dem Singen, Rätseln und Erzählen treffen sich alle um 19 Uhr.

**Tipp** · Suche die Uhrzeit, die zur Behauptung passt. Gilt sie an allen drei Abenden?

Singen, Rätseln und Erzählen enden jeweils um 20 Uhr. Das Treffen um 19 Uhr zeigt nur, wann die Gruppe zusammenkommt. Wann sie aufhört, bleibt dabei offen.

### Was sagt die Botin? · NMG.10.5.b

Eli möchte am Schulfest tanzen. Er sagt «Ich soll für unsere Klasse einen Flohmarkt anmelden.» Welche Notiz zeigt am besten, dass die Klasse ihm diesen Auftrag gegeben hat?

- «Die Klasse hat den Flohmarkt gewählt. Eli meldet ihn für uns an.»
- «Eli hat die Idee für einen Flohmarkt neben seinen eigenen Tanzwunsch geschrieben.»

**Tipp** · Wer hat entschieden, und wer soll die Entscheidung weitergeben?

Die Klasse hat gewählt und Eli mit der Anmeldung beauftragt. Zwei Ideen in Elis Notizen zeigen noch nicht, welche davon die ganze Klasse unterstützt.

### Das Beet am Freitag · NMG.11.3.d

Im Zeltlager übernimmt jemand die Aufgabe, den Essplatz sauber zu halten. Welche Beobachtung spricht am ehesten dafür, dass sich Ada darum kümmert?

- Nach jeder Mahlzeit wischt Ada alle Tische ab und prüft, ob noch Krümel auf den Bänken liegen.
- Vor jeder Mahlzeit holt Ada die sauberen Teller aus der Kiste und verteilt sie.

**Tipp** · Was tut Ada für den ganzen Essplatz? Schau auch auf den Zeitpunkt.

Ada entfernt nach dem Essen die Krümel und kontrolliert die Bänke. Das passt zum Sauberhalten. Mit dem Verteilen der Teller deckt sie den Tisch. Wer nachher putzt, sieht man daran nicht.

### Die Worte im Heft · NMG.12.2.c

Eine Gruppe liest einen Psalm aus der Bibel abwechselnd vor. Welche Beobachtung aus dem Film zeigt das am besten?

- Einige Kinder lesen eine Zeile laut vor, die übrigen die nächste. So geht es weiter.
- Alle haben den Psalm vor sich. Die Zeilen im Heft sind abwechselnd blau und grün gedruckt.

**Tipp** · Achte darauf, was du im Film siehst und hörst. Wer spricht wann?

An den wechselnden Stimmen hörst du, wie sich die Gruppe beim Lesen abwechselt. Die Farben könnten eine Hilfe dafür sein. Sie verraten allein noch nicht, wie die Gruppe den Psalm liest.

## Klasse 4

### Der letzte Zug · D.2.C.1.e

In einer Erzählung wird die Stimmung unheimlich. Welche Zeile trägt dazu besonders bei?

- «Hinter der verriegelten Tür flüsterte jemand meinen Namen.»
- «Hinter der grünen Tür war eine Treppe.»

**Tipp** · Bei welcher Zeile fragst du dich, wer da sein kann?

Das Flüstern hinter der verschlossenen Tür lässt die Gefahr offen. Die andere Zeile beschreibt nur den Ort der Treppe.

### Der Brief am Brunnen · D.6.A.2.d

In der Kurzfassung heisst es «Dank dem Wind kam der Brief doch noch an.» Welche Stelle trägt diese Wendung?

- Eine Böe schob den Brief unter der Tür ins Haus.
- Beim Einpacken raschelten draussen die Blätter.

**Tipp** · Suche das Ereignis, das den Weg des Briefs ändert.

Die Böe befördert den Brief direkt ins Haus. Das Rascheln zeigt zwar Wind, aber keinen Zusammenhang mit der Zustellung.

### Drei verdeckte Plättchen · NMG.5.2.2c

Zwei Büroklammern starten gleich weit von einem festen Magneten entfernt. Was belegt, dass sich die rote Klammer weiter auf ihn zubewegt hat?

- Rot rückt von 6 auf 1 cm, Blau von 6 auf 4 cm.
- Die rote Klammer ist länger und liegt am Schluss bei 1 cm.

**Tipp** · Vergleiche bei beiden den Abstand vorher und nachher.

Rot rückt 5 cm vor, Blau 2 cm. Die Länge der roten Klammer und ihr Endpunkt allein sagen nichts über den Weg der blauen aus.

### Das Zeitband der Familie · NMG.9.1.f

In einer erfundenen Familie ist Ria 1982 geboren und Elin 2010. Der erste Umzug lag dazwischen. Welcher Eintrag belegt das?

- Der erste Umzug war im Sommer 1999.
- Die Familie wohnte 2013 in einem anderen Haus.

**Tipp** · Welche Jahreszahl liegt sicher nach 1982 und vor 2010?

1999 liegt zwischen den Geburten und gehört direkt zum Umzug. Der Wohnort 2013 sagt nicht, wann die Familie umgezogen ist.

### Wann öffnet die Badi? · MI.1.2.e

Die Lesung am Freitag wurde verlegt. Welche Quelle belegt am besten, dass sie jetzt im Werkraum stattfindet?

- Die heutige Korrektur der Schule nennt den Freitag und den Werkraum.
- Im Wochenplan vom letzten Monat ist am Freitag eine Bastelstunde im Werkraum.

**Tipp** · Prüfe Anlass, Datum und letzte Änderung.

Die Korrektur bezieht sich auf die verlegte Lesung. Der ältere Plan nennt zwar Raum und Wochentag, aber einen anderen Anlass.

### Der Stern wandert · MI.2.2.e

Ein Automat hat bisher zwei Punkte angezeigt. Er könnte stets zwei zeigen oder die gewürfelte Zahl übernehmen. Welcher Test unterscheidet die Regeln?

- Eine Fünf würfeln und die Anzeige prüfen.
- Noch einmal eine Zwei würfeln und die Anzeige prüfen.

**Tipp** · Bei welcher Eingabe erwarten die Regeln verschiedene Ausgaben?

Bei einer Fünf erscheint je nach Regel zwei oder fünf. Bei einer Zwei liefern beide Regeln genau dasselbe.

### Vom Fenster aus · NMG.1.1.d

Im ersten Logbuch steht «Ich fahre mit dem Boot zur Insel.» Im zweiten steht «Heute schwimme ich zur Insel.» Welche Notiz zeigt am besten, was wechselt und was bleibt?

- Ich komme nun schwimmend statt mit dem Boot zur selben Insel.
- Ich schwimme heute zu der Insel, die ich erreichen will.

**Tipp** · Vergleiche mein Ziel und meinen Weg an beiden Tagen.

Die Insel bleibt mein Ziel. Früher fuhr ich, heute schwimme ich. Der Satz über meinen heutigen Wunsch lässt den ersten Weg offen.

### Zwei Abdrücke im Zeitfenster · NMG.2.5.c

Der älteste Ring einer Baumscheibe entstand vor 90 Jahren, eine Narbe vor 35 Jahren. Was belegt am besten, wie lange der Baum bis zur Narbe schon gewachsen war?

- Zwischen den beiden Zeitmarken liegen 90 minus 35, also 55 Jahre.
- Die Narbe ist 35 Jahre alt und liegt weiter aussen als der älteste Ring.

**Tipp** · Zeichne beide Marken auf einer Linie mit dem Ende «heute» ein.

55 Jahre trennen die beiden Ereignisse. Die Lage der Narbe zeigt die Reihenfolge. Die 35 Jahre zählen von der Narbe bis heute.

### Am Rad des Bühnenmondes · NMG.3.1.e

Im Modell lässt sich dieselbe Tür an zwei Griffen öffnen. Wir drücken immer quer zur Tür. Was zeigt besser, dass ein grösserer Abstand zum Scharnier Kraft spart?

- Bei 10 cm Abstand braucht es 9 Kraftpunkte. Bei 30 cm reichen 3.
- Der Griff bei 30 cm bewegt sich beim Öffnen auf einem längeren Weg.

**Tipp** · Welche Messungen verraten, wie kräftig du drücken musst?

Am weiter entfernten Griff reichen bei derselben Tür weniger Kraftpunkte. Sein längerer Weg zeigt, wie weit er sich bewegt. Die nötige Kraft kann man daran allein nicht ablesen.

### Die falsche Schublade im Wetterarchiv · NMG.4.4.1d

Zwei Notizen aus Luzern tragen kein Datum. Welcher Hinweis spricht stärker für den Sommer als für den Winter?

- Vier Tage lang werden am Nachmittag 27 bis 30 Grad gemessen. Auch nachts bleibt es warm.
- An einem Nachmittag scheint die Sonne. Auf dem See glitzert das Wasser.

**Tipp** · Was könnte man auch an einem schönen Wintertag beobachten?

Mehrere heisse Tage und warme Nächte passen in Luzern eher zum Sommer. Sonnenschein und glitzerndes Wasser sind auch im Winter möglich. Das genaue Datum bleibt offen.

### Dach für das Papiertheater · NMG.5.1.d

Zwei Papierbrücken tragen dasselbe Spielzeugauto. Schaust du auf die Enden, siehst du bei der einen ein M, bei der anderen ein V. Welcher Hinweis zeigt besser, dass das M weniger nachgibt?

- Beim M sinkt die Mitte um 2 mm, beim V um 5 mm.
- Die Skizze des M zeigt mehr Falten als die des V.

**Tipp** · Zeichne beide Formen. Welche Beobachtung verrät dir, was unter dem Auto passiert?

Die Mitte des M sinkt unter derselben Last 3 mm weniger. Das zeigt der Vergleich mit der Höhe vor dem Test. Die Zahl der Falten allein sagt noch nicht, wie stark sich das Papier biegt.

### Eine Frage aus dem Radio · NMG.6.2.d

Eine Lokführerin erzählt im Klassenheft von den Spielabenden mit ihrer Familie. Welcher Satz zeigt am besten, wie ihr Dienstplan diese Abende verändert?

- «Wenn ich abends fahre, verschieben wir unsere Spielrunde auf den nächsten freien Abend.»
- «Am liebsten spielen wir alle zusammen, wenn ich am Abend zu Hause bin.»

**Tipp** · Suche im Satz eine Arbeitszeit und eine Folge für die gemeinsame Zeit.

Die Familie verlegt das Spielen, wenn die Lokführerin am Abend arbeitet. Dass sie gern zusammen spielen, verrät noch nicht, was an einem Abend mit Dienst geschieht.

### Die Kiste auf Wanderschaft · NMG.7.4.d

Die Klasse Rot braucht heute bis 16 Uhr alle vier Mikrofone. Die Klasse Blau braucht sie morgen ab 8 Uhr. Welcher Hinweis zeigt besser, dass die Absprache für beide klappt?

- Rot gibt die vier Geräte heute um 16 Uhr ab. Blau erhält sie morgen um 7.45 Uhr.
- Rot gibt die vier Geräte heute um 16 Uhr ab. Morgen bringt der Kurier sie zu Blau.

**Tipp** · Überlege, bis wann jede Klasse die Geräte haben muss. Welche Uhrzeiten sind sicher?

Rot darf die Geräte bis zum Schluss behalten. Um 7.45 Uhr hat Blau sie eine Viertelstunde vor dem Start. Eine Lieferung irgendwann morgen könnte auch erst nach 8 Uhr eintreffen.

### Der Bach auf der Baumscheibe · NMG.8.5.f

Im Modell eines Campingplatzes ist ein 24 m langer Weg 6 cm lang. Ein 16 m langer Holzsteg soll 4 cm lang werden. Welcher Grund zeigt besser, dass die Verkleinerung passt?

- Beim Weg und beim Steg stehen je 4 m in Wirklichkeit für 1 cm im Modell.
- Der Steg ist kürzer als der Weg. Das stimmt draussen und im Modell.

**Tipp** · Prüfe für jede Länge, wie viele Meter draussen zu einem Zentimeter im Modell gehören.

24 geteilt durch 6 und 16 geteilt durch 4 ergeben beide 4. Kürzer allein reicht nicht. Auch ein Steg von 3 cm wäre kürzer, aber in einem anderen Verhältnis verkleinert.

### Eine Kugel auf zwei Bahnen · NMG.9.1.e

Ein Licht blinkt regelmässig. Beim Staffellauf läuft Rot von Blitz 2 bis 7 und Blau von Blitz 8 bis 12. Welcher Grund zeigt besser, dass Rot länger läuft?

- Für Rot zähle ich fünf Abstände zwischen den Blitzen, für Blau vier.
- Rot läuft vor Blau los und hat deshalb mehr Zeit auf der Bahn.

**Tipp** · Zeichne für jeden Blitz einen Punkt. Was kannst du bei beiden Läufen auf die gleiche Art zählen?

Von 2 bis 7 sind es fünf gleich lange Abstände, von 8 bis 12 vier. Rot läuft einen Abstand länger. Wer früher startet, kann auch früher ankommen. Der Start allein sagt zu wenig über die Dauer.

### Die verschobene Spielfigur · NMG.10.4.e

Im Wortspiel zählt jedes richtige Wort einmal. Ein Team hat 8 Punkte. Die Spielleitung möchte einen Zählfehler mit einem Punkt Abzug beheben. Welcher Hinweis begründet das besser?

- Auf dem Blatt stehen sieben richtige Wörter. Eines davon wurde aus Versehen zweimal gezählt.
- Das Team hat ein falsches Wort gesagt. Dafür hat es keinen Punkt bekommen.

**Tipp** · Vergleiche die Wörter mit den Punkten. Wo ist beim Zählen etwas schiefgegangen?

Ein Wort hat einen Punkt zu viel gebracht. Nach dem Abzug bleiben sieben Punkte für sieben richtige Wörter. Für das falsche Wort gab es schon keinen Punkt. Ein Abzug dafür würde den Spielstand verfälschen.

### Zwei Stimmen am Küchentisch · NMG.11.3.e

Grossvater erzählt «Wir flickten Hosen, um Geld zu sparen.» Heute hat seine Enkelin eine ähnliche Regel aus einem anderen Grund. Welcher Satz von ihr zeigt das besser?

- «Wir nähen Löcher in Hosen zu, damit weniger Kleider im Abfall landen.»
- «Wir flicken Löcher in Hosen, damit wir keine neuen kaufen müssen und Geld sparen.»

**Tipp** · Vergleiche zuerst, was beide tun. Suche dann den Zweck hinter jeder Regel.

Beide reparieren Hosen. Die Enkelin will Abfall vermeiden, der Grossvater wollte sparen. Wenn auch die Enkelin Geld sparen will, stimmen Handlung und genannter Grund überein.

### Die vertauschten Tonkarten · NMG.12.4.c

Zwei Familien berichten von Ostern. Die eine erzählt am Feuer von Jesu Auferstehung. Welche Notiz zur anderen Familie zeigt am besten, dass sie dieselbe Geschichte anders darstellt?

- Kinder spielen mit Figuren, wie Frauen am leeren Grab die Nachricht von Jesu Auferstehung hören.
- Die Kinder sitzen mit bunten Eiern beim Osterfrühstück und singen zusammen ein Lied.

**Tipp** · Suche in der Notiz nach dem Inhalt und danach, wie die Familie ihn zeigt.

Die Figuren zeigen die Geschichte von Jesu Auferstehung als Spiel. Am Feuer wird sie erzählt. Das Frühstück gehört im Bericht auch zu Ostern, doch worum es im Lied geht, erfahren wir nicht.

## Klasse 5

### Die stumme Spieluhr · D.6.A.2.f

Im Konzertbericht steht, Jo habe vor Aufregung den Einsatz verpasst. Was stützt gerade diese Deutung?

- «Vor Lampenfieber konnte ich die ersten Takte nicht mitzählen», dachte Jo.
- Jo begann erst beim zweiten Refrain zu singen.

**Tipp** · Welche Stelle verrät den Grund und nicht nur das Ergebnis?

Jos Gedanke nennt das Lampenfieber und seine Wirkung. Ein später Gesangsbeginn könnte auch vorgesehen gewesen sein.

### Die Zeile im Ferienheft · D.6.C.1.g

In «Endlich war das Eis gebrochen» ist das Eis bildlich gemeint. Welche Fortsetzung spricht dafür?

- Bald redeten auch die schüchternen Gäste miteinander.
- Am Rand der Eisbahn gingen die Lampen an.

**Tipp** · Geht es um gefrorenes Wasser oder um das Miteinander?

Das Gespräch zeigt, dass die anfängliche Scheu verschwunden ist. Die Beleuchtung einer Eisbahn erklärt den Ausdruck nicht.

### Die Box mit dem Fragezeichen · NMG.3.2.e

In einem Modellversuch soll ein Dynamo Bewegung in elektrische Energie umwandeln. Was stützt die Vermutung?

- Nur wenn sich das Rad dreht, zeigt das angeschlossene Messgerät eine Spannung an.
- Beim Drehen des Rads ist ein Surren zu hören.

**Tipp** · Welcher Hinweis betrifft die elektrische Seite des Modells?

Das Messgerät zeigt eine elektrische Wirkung beim Drehen. Auch ein Rad ohne Stromerzeugung kann surren.

### Zwei Pläne vom Ufer · NMG.8.3.d

Eine Wiese wurde durch einen Platz ersetzt. Welcher Planvergleich spricht dafür?

- Auf den Plänen von 2001 und 2021 ist dieselbe Fläche zuerst Wiese, dann Platz.
- Auf dem Plan von 2021 liegen Platz und Wiese nebeneinander.

**Tipp** · Kannst du dieselbe Stelle zu zwei Zeitpunkten verfolgen?

Die beiden Pläne zeigen an derselben Stelle eine Änderung. Benachbarte Flächen in einem einzigen Jahr zeigen keine zeitliche Abfolge.

### Wer hat die Frösche gezählt? · MI.1.3.e

Du darfst Noras Foto aus dem «Bergheft» vom Mai verwenden. Du schreibst den Bildtitel selbst. Welche Angabe trennt die Beiträge?

- Foto von Nora aus dem «Bergheft» vom Mai, Titel von mir.
- Foto und Titel aus dem «Bergheft» vom Mai.

**Tipp** · Wann kam der Bildtitel dazu und von wem stammt das Foto?

Die Angabe mit Nora nennt die Fotografin, die Quelle und deinen eigenen Beitrag. Der Titel ist neu und stammt nicht aus dem Heft.

### Warum fehlt ein Treffer? · MI.2.3.i

Suche A liest nur Überschriften, B zusätzlich den Text. Welche Karte zeigt bei der Suche nach «Insel» einen Unterschied?

- Titel «Ferien», Text «Fahrt zur Insel».
- Titel «Insel», Text «Fahrt mit dem Boot».

**Tipp** · An welcher Stelle liest nur eine der beiden Suchen mit?

Steht «Insel» nur im Text, findet nur B die Karte. Steht es in der Überschrift, finden sie beide.

### Ein Platz in der nächsten Ausgabe · NMG.1.1.e

Jan sammelt gern Vogellaute. Er möchte zum ersten Mal selbst ein Spiel leiten. Was spricht am stärksten dafür, beim Schulfest ein Geräuscheraten anzubieten?

- Jan kann seine Aufnahmen vorspielen und die Raterunde selbst leiten.
- Jan kann bis zum Fest noch mehr verschiedene Vogelrufe aufnehmen.

**Tipp** · Was tut Jan schon gern? Was möchte er neu versuchen?

In der Raterunde nutzt Jan seine Sammlung und übernimmt die Spielleitung. Weitere Aufnahmen vergrössern bloss die Sammlung.

### Die Wiese im Scheinwerferlicht · NMG.2.6.g

Am Weiher möchten Gäste Frösche sehen. Das Schilf am Ufer darf niemand betreten. Was spricht stärker für einen Beobachtungsplatz am Hang?

- Der ganze Weg liegt oberhalb des Schilfs. Vom Hang sieht man Frösche am offenen Ufer.
- Am Hang ist genug Platz für die ganze Gruppe. Ein Dach hält den Regen ab.

**Tipp** · Welche Aussicht brauchen die Gäste, und wo liegt das Schilf?

Der Hang bietet Aussicht auf die Frösche. Die Gäste können hingehen, ohne ins Schilf zu treten. Platz und Dach machen den Besuch bequem, sagen aber wenig über die Aussicht und den Weg.

### Das Rennen auf dem Papierstreifen · NMG.3.1.f

Bei einer Tonprobe läuft die Uhr durch. Ein Lied beginnt bei Minute 2 und endet bei 7, ein anderes beginnt bei 9 und endet bei 12. Was belegt besser, welches Lied länger dauert?

- Das Lied ab Minute 2 dauert 5 Minuten. Das Lied ab Minute 9 dauert 3 Minuten.
- Das Lied ab Minute 9 endet bei 12 und damit 5 Minuten nach dem anderen Lied.

**Tipp** · Markiere für jedes Lied den Anfang und das Ende auf einem Zeitstrahl.

Von 2 bis 7 sind es fünf Minuten, von 9 bis 12 drei. Das früher begonnene Lied ist länger. Der Abstand zwischen den Enden zählt auch die Pause mit.

### Das Signal hinter dem Vorhang · NMG.4.1.e

Beim Hörspiel zeigt eine rote Tafel die Pause an. Einige Kinder lesen gerade im Text. Was spricht stärker für einen kurzen Gong als für eine zweite rote Tafel?

- Die Kinder können den Gong hören, auch wenn sie gerade auf das Blatt schauen.
- Mit zwei Tafeln könnte man die Pause von mehr Plätzen aus sehen.

**Tipp** · Wie erfahren die Kinder von der Pause, wenn ihr Blick beim Text bleibt?

Der Gong erreicht die Ohren, die Tafel die Augen. Zwei Tafeln verbessern die Sicht von manchen Plätzen aus. Beide verlangen aber, dass man hinschaut.

### Zwei Karussells hinter Glas · NMG.5.1.e

Ein Wasserrad treibt eine kleine Säge an, ein Windrad eine zweite. Welcher Hinweis zeigt am besten, dass ein Teil die Bewegung bei beiden auf die gleiche Weise weitergibt?

- Bei beiden schiebt eine Stange das Sägeblatt vor und zieht es wieder zurück.
- An beiden Rädern ist eine gleich lange Stange zu sehen.

**Tipp** · Verfolge die Bewegung vom Rad bis zum Sägeblatt. Was tut das Teil dazwischen?

In beiden Sägen bewegt die Stange das Blatt hin und her. Wasser und Wind setzen verschiedene Räder in Gang. Gleich lange Stangen könnten auch andere Aufgaben haben.

### Die Eintrittskarten im Marktspiel · NMG.6.4.e

Auf dem Spielmarkt wollen in beiden Runden je zehn Kinder einen Kreisel. Welches Protokoll belegt besser, dass mehr Kreisel angeboten wurden und der Preis pro Stück sank?

- Zuerst lagen 7 Kreisel zu je 5 Münzen bereit, danach 10 zu je 4 Münzen.
- Zuerst wurden 7 Kreisel zu je 5 Münzen verkauft, danach 10 zu je 4 Münzen.

**Tipp** · Was zählt zum Angebot, wenn am Ende noch Kreisel auf dem Tisch liegen?

Das Angebot steigt von 7 auf 10, der Stückpreis sinkt um eine Münze. Die Verkaufszahlen zeigen zwar, wie viele weggingen. Es könnten aber schon vorher mehr Kreisel bereitgelegen haben.

### Das Gerücht vom Fanklub · NMG.7.1.e

Die Schülerzeitung schreibt «Alle im Chor lesen Noten.» Welcher Hinweis spricht stärker gegen diese Aussage?

- Ein Chormitglied sagt «Ich kann keine Noten lesen. Ich lerne die Lieder nach Gehör.»
- Drei Chormitglieder sagen «Bei Auftritten singen wir immer ohne Notenblatt.»

**Tipp** · Unterscheide, was jemand kann und was die Person bei einem Auftritt tut.

Ein Mitglied, das keine Noten lesen kann, reicht als Gegenbeispiel zu «alle». Auch wer Noten lesen kann, singt manchmal auswendig.

### Zwei Orte am Hang · NMG.8.2.e

Eine Wiese dient der Heuernte für die Tiere, eine andere der Freizeit. Welche Beobachtung belegt diese beiden Nutzungen besser?

- Auf der einen laden Leute Heu für den Stall auf. Auf der anderen lassen Kinder Drachen steigen.
- Auf der einen Wiese steht ein Traktor. Neben der anderen steht ein Wegweiser zum Spielplatz.

**Tipp** · Überlege bei jeder Wiese, welche Tätigkeit du dort wirklich beobachten kannst.

Das Heu für den Stall und das Drachensteigen zeigen, was die Menschen auf beiden Wiesen tun. Ein Traktor könnte dort nur parkiert sein. Der Weg zum Spielplatz kann an der Wiese vorbeiführen.

### Der Schuss in der letzten Minute · NMG.9.3.f

Beim Umzug erinnert sich Aline an den kleinen Hund neben dem Wagen. Ben hat nur den Wagen gesehen. Welcher Hinweis erklärt den Unterschied durch ihren Standort am besten?

- Aline stand auf der Seite des Hundes. Für Ben auf der anderen Seite war der Wagen im Weg.
- Die beiden standen an verschiedenen Stellen der Strecke. Aline stand näher am Start als Ben.

**Tipp** · Zeichne für beide den Blick zum Hund ein. Was liegt jeweils dazwischen?

Von Bens Seite aus stand der Wagen im Weg. Aline konnte den Hund sehen. Zwei verschiedene Plätze allein verraten noch nicht, ob der Hund von beiden aus zu sehen war.

### Ein Auftrag für den Dorfplatz · NMG.10.3.g

Im Dorf plant das Schulbüro einen neuen Buskurs. Erst nach seiner Freigabe darf der Fahrdienst die Zeiten veröffentlichen. Welche Nachricht zeigt am besten, dass der Fahrdienst jetzt am Zug ist?

- «Schulbüro an Fahrdienst. Wir geben den geprüften Fahrplan zur Veröffentlichung frei.»
- «Vom Elternrat an den Fahrdienst. Alle Familien sind mit den neuen Zeiten einverstanden.»

**Tipp** · Wer darf laut Plan den nächsten Schritt auslösen? Wer muss die Nachricht erhalten?

Das Schulbüro gibt den Plan frei und informiert den Fahrdienst direkt. Der Elternrat meldet Zustimmung zu den Zeiten. Er kann die nötige Freigabe des Schulbüros aber nicht erteilen.

### Ein Stift für vier · NMG.11.3.f

Im Schulgarten gibt es sechs Kannen Wasser für drei gleich grosse Beete mit gleichen Pflanzen. Welcher Vorschlag zeigt am besten, wie die Kinder das Wasser nach Bedarf verteilen können?

- Das trockene Beet bekommt drei Kannen, das leicht feuchte zwei und das feuchte eine.
- Jedes Beet bekommt zwei Kannen, weil alle drei Beete gleich gross sind.

**Tipp** · Überlege, was mit der Verteilung passiert, wenn es nur auf ein Beet regnet.

Die Kinder achten auf die Feuchtigkeit. Trockene Erde erhält mehr Wasser. Zwei Kannen pro Beet teilen das Wasser gleichmässig auf, auch wenn ein Beet schon feucht ist.

### Drei Türen im Stadtmodell · NMG.12.5.d

Im Klassenheft steht bei einer Gemeinde «Religion Christentum». Jemand möchte bei «Konfession» noch «reformiert» eintragen. Welcher Hinweis aus dem Besuch stützt diesen Eintrag besser?

- Auf dem eigenen Faltblatt nennt sich die Gemeinde «evangelisch-reformierte Kirchgemeinde».
- Im Schaukasten der Gemeinde hängt ein Plakat mit dem Titel «Wir feiern Weihnachten».

**Tipp** · Prüfe, ob die Angabe auch zu einer katholischen Gemeinde passen könnte.

Die Gemeinde nennt ihre Konfession auf dem Faltblatt selbst. Weihnachten feiern zum Beispiel auch katholische Gemeinden. Das Plakat allein erlaubt die genaue Zuordnung nicht.

## Klasse 6

### Das Fenster im Probenraum · D.6.A.2.g

Ari schliesst das Fenster. Es könnte zu laut oder zu kalt sein. Bei welcher Textstelle bleiben beide Deutungen möglich?

- «So ist es besser», sagt Ari und setzt sich wieder.
- «Endlich höre ich den Vortrag trotz der Baustelle», sagt Ari.

**Tipp** · Lies beide Sätze mit beiden möglichen Gründen. Wo passen noch beide?

«Besser» passt zu beiden Gründen. Der andere Satz verbindet das Schliessen mit dem Hören und stützt die Deutung mit dem Lärm.

### Die Werkstatt der Autorin · D.6.B.1.d

«Hinter dem Haus liegt ein See. Ein See spiegelt einen Turm.» Welche Fortsetzung zeigt dieselbe Satzkette?

- Ein Turm ragt aus dem Nebel.
- Hinter dem Haus steht ein Turm.

**Tipp** · Vergleiche das Ende eines Satzes mit dem Beginn des nächsten.

Der nächste Satz beginnt wieder mit dem zuletzt genannten Gegenstand. «Hinter dem Haus» wiederholt nur einen früheren Satzanfang.

### Der Dorfanlass · NMG.10.3.f

Im Modelldorf vergibt das Raumteam Säle. Das Technikteam installiert Mikrofone. Für eine Lesung müssen beide mitwirken. Was macht die Abstimmung nötig?

- Der Saal ist noch offen. Der Anschluss für die Mikrofone hängt vom gewählten Saal ab.
- Beide Teams haben am Montag ihre Sitzung im gleichen Gebäude.

**Tipp** · Welche Entscheidung muss vor der anderen fallen?

Das Technikteam muss den Saal kennen, bevor es den Anschluss plant. Der gemeinsame Sitzungsort sagt nichts über die Abhängigkeit der Aufgaben.

### Ein Platz für beide · NMG.11.4.c

Zwei Kinder möchten zusammen bauen. Mia kann nur von 14 bis 15 Uhr, Tim erst ab 15 Uhr. Welche Angabe zeigt, warum ein freier Raum allein nicht reicht?

- Es gibt keine gemeinsame Zeitspanne zum Bauen.
- Im Raum stehen zwei Werkbänke mit genügend Material.

**Tipp** · Prüfe, wann beide gleichzeitig arbeiten könnten.

Wenn Tim anfangen kann, muss Mia schon gehen. Zwei Arbeitsplätze lösen das Zeitproblem nicht.

### Wirkt die Menge doppelt so gross? · MI.1.3.f

Ein Diagramm beginnt bei null. Für 10 Stimmen sind 2 Kästchen eingezeichnet, für 30 Stimmen 4 Kästchen. Welche Prüfung zeigt den Fehler?

- 30 ist dreimal so viel wie 10. Der zweite Balken müsste 6 Kästchen lang sein.
- Der Balken für 30 Stimmen ist länger als der Balken für 10 Stimmen.

**Tipp** · Prüfe, wie viele Stimmen ein Kästchen jeweils bedeutet.

Bei 5 Stimmen pro Kästchen braucht es 6 Kästchen für 30 Stimmen. Länger allein genügt nicht für das richtige Verhältnis.

### Der Test genau am Rand · MI.2.2.f

Ein Spiel gibt ab 12 Punkten einen Stern. Ein Programm prüft «mehr als 12», das andere «mindestens 12». Welcher Test deckt den Fehler auf?

- Genau 12 Punkte eingeben und prüfen, ob der Stern erscheint.
- 13 Punkte eingeben und prüfen, ob der Stern erscheint.

**Tipp** · Suche die Zahl, die nur eine der beiden Regeln einschliesst.

Bei genau 12 Punkten muss der Stern erscheinen. Das schafft nur «mindestens 12». Bei 13 Punkten zeigen beide Programme einen Stern.

### Die Stimme im Werbespot · NMG.1.6.d

Ein Sportladen wirbt mit «Alle Kinder im Skiklub wollen rote Helme». Welcher Hinweis spricht stärker gegen diese Behauptung?

- Ein Kind aus dem Klub sagt «Ich will lieber einen blauen Helm als einen roten.»
- Beim Training tragen mehrere Kinder aus dem Klub geliehene blaue Helme.

**Tipp** · Worum geht es in der Werbung, um das Tragen oder um den eigenen Wunsch?

Der Wunsch dieses einen Kindes genügt als Gegenbeispiel zu «alle». Wer einen blauen Helm ausleiht, hätte vielleicht lieber einen roten.

### Die vertauschten Blattschilder · NMG.2.4.f

Im Pflanzenbuch haben nur A und B runde Blätter. A trägt die Blüten einzeln, B paarweise. Das Bild zeigt runde Blätter und Blütenpaare. Was spricht am stärksten für B?

- Die Blattform grenzt die Wahl auf A und B ein. Die Blüten stehen zu zweit.
- Die Blätter auf dem Bild sind so rund wie die Blätter von B.

**Tipp** · Bei welchem Merkmal unterscheiden sich die beiden Einträge?

Die Blattform schliesst die übrigen Einträge aus. Die Blütenpaare unterscheiden B von A. Runde Blätter allein würden genauso gut zu A passen.

### Das Licht im Modellbahnhof · NMG.3.2.f

Zwei Modellzüge schaffen denselben Fahrplan. Zug A braucht beim Anfahren 7 Energiepunkte und auf zwei Strecken je 2. Zug B braucht 3 und dann je 5. Was begründet die sparsamere Wahl besser?

- Mit Anfahren und beiden Strecken braucht A 11 Punkte und B 13.
- Beim Anfahren braucht B vier Punkte weniger als A.

**Tipp** · Wie oft musst du den Verbrauch für eine Strecke mitzählen?

A braucht 7 + 2 + 2, B braucht 3 + 5 + 5 Punkte. A spart insgesamt zwei Punkte. Der Vorteil von B beim Start geht auf den beiden Strecken verloren.

### Das geheime Zeichen an der Wand · NMG.4.3.g

Im Modell wirft ein Schild im Licht einer Punktlampe einen Schatten auf die Wand. Wir schauen von der Seite. Was zeigt besser, dass der Stern bei Marke 5 ganz im Schatten liegt?

- Der Stern reicht von 4 bis 6. Die Strahlen an den Schildkanten treffen die Wand bei 3 und 7.
- Das Schild reicht von 4 bis 6. Seine Mitte liegt auf derselben Höhe wie die Mitte des Sterns.

**Tipp** · Verlängere die beiden Randstrahlen gerade bis zur Wand. Wo liegen die Sternspitzen?

Der Schatten reicht an der Wand von 3 bis 7. Der ganze Stern liegt dazwischen. Gleiche Mittelpunkte verraten weder die Schattengrenzen noch die Lage aller Sternspitzen.

### Die Leihstation im Vergleich · NMG.5.3.f

Eine Gärtnerei testet an gleich vielen Töpfen eine neue Bewässerung. Welcher Eintrag belegt am besten, dass sie pro Woche Wasser spart und mehr Zeit für die Pflege braucht?

- Das Giessen braucht 65 statt 90 Liter. Die Pflege der Anlage dauert 35 statt 20 Minuten.
- Das Giessen braucht neu 65 Liter Wasser. Die Pflege der Anlage dauert 35 Minuten.

**Tipp** · Prüfe für Wasser und Arbeitszeit getrennt, was du über die alte und die neue Anlage weisst.

Im Test braucht die Anlage 25 Liter weniger und die Pflege dauert 15 Minuten länger. Mit den Werten der neuen Anlage allein weisst du bei beiden Grössen noch nicht, was sich geändert hat.

### Der Regen auf den Spielplänen · NMG.6.4.h

Bei 100 Versuchen klemmt das alte Etui fünfmal, das neue nie. Welcher Beleg zeigt besser, dass pro Verkauf trotz der Verbesserung nach Abzug der Herstellungskosten gleich viel übrig bleibt?

- Das alte Etui kostet in der Herstellung 5 Franken und im Laden 9, das neue 7 und 11.
- Das neue Etui kostet im Laden 2 Franken mehr. Sein Verschluss klemmt bei keinem Versuch.

**Tipp** · Vergleiche für jedes Etui den Verkaufspreis mit den Kosten für seine Herstellung.

Bei beiden bleiben nach den Herstellungskosten 4 Franken. Im Versuch klemmte nur der alte Verschluss. Der höhere Ladenpreis und das Testergebnis allein verraten die Herstellungskosten nicht.

### Die Schule hinter den Kanälen · NMG.7.2.f

Ein Foto vom Hafen einer fernen Stadt zeigt nur Fischstände. Eine Klasse vermutet, in der ganzen Stadt gebe es nur Fisch zu kaufen. Welche zweite Quelle spricht stärker dagegen?

- Im Marktbericht der Stadt steht, dass gestern auf dem Platz beim Bahnhof Reis verkauft wurde.
- Ein Reiseprospekt zeigt volle Reissäcke auf einem Lastwagen am Hafen der Stadt.

**Tipp** · Welche Quelle nennt einen Verkauf in dieser Stadt? Was könnte auch für einen anderen Ort bestimmt sein?

Der Bericht belegt einen Verkauf von Reis in derselben Stadt. Das Hafenfoto zeigt nur einen Ausschnitt. Wohin der Lastwagen die Säcke bringt, bleibt offen.

### Funkmeldung vom Treffpunkt · NMG.8.5.i

Auf dem Plan zeigt der Nordpfeil nach links. Ein Kreuz steht für einen Brunnen. Welcher Hinweis spricht stärker dafür, dass Punkt P am Brunnen östlich der Burg liegt?

- P ist ein Kreuz direkt oberhalb der Burg auf dem Papier.
- P ist das einzige Kreuz nahe bei der Burg. Der Weg dorthin ist kurz.

**Tipp** · Drehe den Plan in Gedanken, bis Norden oben ist. Verfolge dabei die Stelle mit dem Kreuz.

Wenn der Nordpfeil nach links zeigt, liegt Osten auf dem Papier oben. Das Kreuz dort steht für den Brunnen. Ein kurzer Weg zur Burg verrät nichts über die Richtung.

### Die Läuferin von Windtal · NMG.9.4.f

Vor der Abstimmung über einen Waldpark zeigt ein Flugblatt die Waldhüterin aus einer Sage. Welcher Hinweis belegt am besten, dass die Figur Stimmen für den Park gewinnen soll?

- Unter ihrem Bild steht «Schützen wir den Wald wie sie. Stimmt für den Park!»
- Unter ihrem Bild steht «Seit hundert Jahren erzählt man bei uns von der Waldhüterin.»

**Tipp** · Achte darauf, wozu die Lesenden mit Blick auf die Figur aufgefordert werden.

Der Aufruf macht die Waldhüterin zum Vorbild und verbindet sie mit einem Ja zum Park. Das Alter der Sage erklärt, wie lange sie erzählt wird. Daraus folgt keine Empfehlung für die Abstimmung.

### Drei Orte teilen einen Steg · NMG.10.4.h

Vier Dörfer teilen sich einen Schneepflug. Welcher Satz im Vertrag zeigt am besten, dass sie auch in den kommenden Jahren gemeinsam über seinen Einsatz entscheiden?

- «Vor jedem Winter legen die vier Dörfer zusammen fest, welche Strassen zuerst geräumt werden.»
- «Die vier Dörfer kaufen den Pflug gemeinsam und teilen den Kaufpreis zu gleichen Teilen.»

**Tipp** · Unterscheide zwischen Anschaffen und Einsetzen. Wann treffen die Dörfer erneut eine Entscheidung?

Die Dörfer beschliessen vor jedem Winter gemeinsam die Reihenfolge der Strassen. Das wirkt sich auf den Einsatz aus. Der geteilte Kaufpreis regelt nur die Anschaffung und lässt spätere Entscheidungen offen.

### Ein Saal, zwei Wünsche · NMG.11.4.d

Die Marktstände sollen trocken bleiben. Das Veloteam braucht einen durchgehend freien Weg über den Platz. Welcher Teil des Plans zeigt am besten, wie beide Anliegen berücksichtigt werden?

- Alle Stände stehen unter dem langen Dach. Daneben bleibt die markierte Velospur durchgehend frei.
- Bei Regen stehen alle Stände unter dem Dach. Die Velos dürfen den Platz nach Marktschluss queren.

**Tipp** · Prüfe für beide Gruppen, was während des Marktes bei Regen möglich bleibt.

Das Dach schützt die Stände. Auf der freien Spur können Velos auch während des Marktes fahren. Eine Durchfahrt erst nach Marktschluss erfüllt den Wunsch nach einem durchgehend freien Weg nicht.

### Das Boot in drei Texten · NMG.12.2.e

Im Garten einer Kirche wächst eine Sonnenblume. Welcher Satz zeigt am besten, dass die Pflanze im Text als Bild für eine religiöse Hoffnung dient?

- «Wie der Keim durch die Erde dringt, so wächst in mir die Hoffnung, dass Gott mich begleitet.»
- «Wir hofften im Kirchengarten jeden Morgen, dass der erste Keim bald aus der Erde schaut.»

**Tipp** · Worauf bezieht sich die Hoffnung? Prüfe, ob der Text dem Wachsen eine zweite Bedeutung gibt.

Der Keim steht für die wachsende Hoffnung auf Gottes Nähe. Im Kirchengarten warten die Menschen auf eine echte Pflanze. Der Ort allein macht die Beobachtung noch nicht zu einem religiösen Bild.
