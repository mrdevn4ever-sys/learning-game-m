# Die 60 weiteren Wissensproben für Erwachsene

[Stand b3dab44](https://github.com/mrdevn4ever-sys/learning-game-m/commit/b3dab4432992cb484b863e6e6711cfc807868ba2) · [Erste 60 Fälle](wissensproben-4ea3166.md) · [Fragehilfe](fragehilfe.md) · [Quellen und Prüfsummen](../../produkt/inhalte/lernreise/wissen-quellen-v3.json)

Im Reiseheft kann das Kind nach einer Erklärung für sich weiterprobieren. Das Beispiel ist neu formuliert. Der Beleg bezieht sich auf den Sachinhalt der Karte. Die Übung ist eine eigene Anwendung. Die Antworten wechseln beim Öffnen die Reihenfolge. Eine Wahl allein belegt kein Verständnis.

## Was wurde geprüft?

Drei KI-Durchgänge bekamen jeweils nur die 60 Aufgaben und zwei Antwortmöglichkeiten. Nach dem ersten Durchgang wurden sieben Fragen präzisiert. Nach dem zweiten wurde bei den Wiesen am Weiher die Länge des Kontakts mit dem Ufer genauer beschrieben. Die folgende Tabelle zeigt die genaue Anordnung des dritten Durchgangs. Alle 60 Wahlen passten zum hinterlegten Schlüssel. Die Prüfungen auf fehlende Belege und einzeln vertauschte Lösungen sind [automatisiert](../../produkt/werkzeuge/lernreise/test_wissensheft.py). Unabhängige Fachprüfung und Beobachtung von Kindern bleiben offen.

## Die Nachbarn einer Zahl

| Nr. | Aufgabe | A | B | Wahl |
|---|---|---|---|---|
| 1 | Zwischen 10 und 20 liegen fünf gleich lange Sprünge. Wo landest du nach dem ersten Sprung von 10 aus? | Bei 15. | Bei 12. | B |
| 2 | Drei Zahlen stehen in Zählreihenfolge ohne Lücke. Die erste ist 28 und die letzte 30. Welche fehlt? | 31 | 29 | B |
| 3 | Mia legt drei Hunderter und vier Einer in die Stellentafel. Alle anderen Spalten bleiben leer. Was schreibt sie? | 340 | 304 | B |

**1 · Der Zahlenstrahl**

- **Tipp** · Verteile zuerst den Abstand von 10 bis 20 auf alle fünf Sprünge.
- Der Abstand beträgt zehn. Jeder Sprung ist zwei lang. Zehn und zwei sind zwölf.
- [Mathebibel · Zahlenstrahl](https://www.mathebibel.de/zahlenstrahl) · 28.12.2026 · `zahlen-strahl`

**2 · Nachbarzahlen**

- **Tipp** · Beginne beim kleinsten Platz und gehe einen Schritt nach rechts.
- Direkt nach 28 kommt 29. Der nächste Schritt führt zu 30.
- [Mahiko · Zahlenkarten ordnen und Nachbarzahlen finden](https://mahiko.dzlm.de/sites/mahiko/files/uploads/2_schuljahr/ZahlenVergleichenOrdnen/pdf/zahlen_vergleichen_und_ordnen_zr100_zahlenkarten_ordnen_und_nachbarzahlen_benennen.pdf) · 28.12.2026 · `zahlen-nachbarn`

**3 · Einer und Zehner**

- **Tipp** · Wo ist die Lücke zwischen den besetzten Spalten?
- Die Zehner fehlen. Die Null steht in der Mitte und die vier Einer bleiben ganz rechts.
- [Mahiko · Bündeln in der Stellentafel](https://mahiko.dzlm.de/sites/mahiko/files/uploads/3_schuljahr/HunderterZehnerEiner/pdf/hunderter_zehner_einer_zr1000_bundeln_in_der_stellentafel.pdf) · 28.12.2026 · `zahlen-buendel`

## Teiler und Malreihen

| Nr. | Aufgabe | A | B | Wahl |
|---|---|---|---|---|
| 4 | Du packst 21 Stifte in gleich grosse volle Beutel. Welche Grösse lässt keinen Stift übrig? | Fünf Stifte pro Beutel. | Sieben Stifte pro Beutel. | B |
| 5 | Zwei Figuren starten bei null. Eine springt immer drei Felder vorwärts, die andere sechs. Welches ist das kleinste Feld nach null, auf dem beide einmal landen? | Feld 18. | Feld 6. | B |
| 6 | Nur eine der beiden Zahlen ist eine Primzahl. Welche? | Die 13. | Die 15. | A |

**4 · Teiler finden**

- **Tipp** · Suche die Malreihe, in der 21 vorkommt.
- Drei Siebnergruppen geben 21. Vier Fünfergruppen geben 20 und ein Stift bleibt übrig.
- [Mathebibel · Teiler](https://www.mathebibel.de/teiler) · 28.12.2026 · `zahlreihe-teiler`

**5 · Gemeinsame Vielfache**

- **Tipp** · Notiere für jede Figur die ersten drei Landefelder.
- Bei sechs landet die erste Figur mit dem zweiten Sprung und die andere schon mit dem ersten. Auch 18 ist gemeinsam, aber grösser.
- [Serlo · Kleinstes gemeinsames Vielfaches](https://de.serlo.org/mathe/1497/kleinstes-gemeinsames-vielfaches) · 28.12.2026 · `zahlreihe-vielfache`

**6 · Primzahlen**

- **Tipp** · Prüfe unter anderem die Dreierreihe.
- 15 ist drei mal fünf. Bei 13 ergeben sich nur eins und dreizehn als positive Teiler.
- [Serlo · Primzahlen](https://de.serlo.org/mathe/1767/primzahlen) · 28.12.2026 · `zahlreihe-primzahl`

## Flächen und ihr Rand

| Nr. | Aufgabe | A | B | Wahl |
|---|---|---|---|---|
| 7 | Ein rechteckiger Teppich ist drei Meter lang und einen Meter breit. Wie lang muss ein Band sein, das einmal um den ganzen Rand reicht? | Acht Meter. | Vier Meter. | A |
| 8 | Ein rechteckiges Schild ist drei Kästchen hoch und sieben Kästchen breit. Wie viele Kästchen malst du aus, wenn du das ganze Schild ausmalst? | 20 Kästchen. | 21 Kästchen. | B |
| 9 | Ein Rechteck aus 36 Kästchen wird von Ecke zu gegenüberliegender Ecke geteilt. Wie gross ist ein Dreieck? | So gross wie neun Kästchen. | So gross wie 18 Kästchen. | B |

**7 · Der Umfang eines Rechtecks**

- **Tipp** · Zeichne mit dem Finger den ganzen Weg bis zum Ausgangspunkt nach.
- Die vier Seiten messen drei, eins, drei und eins Meter. Der ganze Rand ist acht Meter lang.
- [Mathebibel · Umfang eines Rechtecks](https://www.mathebibel.de/umfang-rechteck) · 28.12.2026 · `flaeche-rand`

**8 · Fläche im Rechteck**

- **Tipp** · Zähle zuerst nur die oberste Reihe. Wie oft siehst du eine solche Reihe?
- In drei Reihen zu je sieben Kästchen liegen 21. Zwanzig wäre die Anzahl der kurzen Kanten rund um den Rand.
- [Mathebibel · Flächeninhalt eines Rechtecks](https://www.mathebibel.de/flaecheninhalt-rechteck) · 28.12.2026 · `flaeche-rechteck`

**9 · Ein halbes Rechteck**

- **Tipp** · Wie viele gleich grosse Teile entstehen mit einer einzigen Diagonale?
- Zwei gleich grosse Teile ergeben zusammen 36. Beide entsprechen je 18 Kästchen.
- [Serlo · Aufgaben zu Dreiecken](https://de.serlo.org/mathe/5131/aufgabe) · 28.12.2026 · `flaeche-dreieck`

## Rund um den Kreis

| Nr. | Aufgabe | A | B | Wahl |
|---|---|---|---|---|
| 10 | Zwei Markierungen sind vier und sechs Meter von einem Pflock entfernt. Können beide auf derselben Kreislinie mit diesem Pflock als Mitte liegen? | Ja, die beiden Markierungen liegen beide ausserhalb der Mitte. | Nein, ihre Abstände zur Mitte sind verschieden. | B |
| 11 | Ein Kreis hat einen Radius von vier Zentimetern. Ein Punkt ist drei Zentimeter von der Mitte entfernt. Wo liegt er? | Auf der Kreislinie. | Im Inneren des Kreises. | B |
| 12 | Ein runder Tisch hat einen Radius von 45 Zentimetern. Welche Breite hat er durch die Mitte gemessen? | 90 Zentimeter. | 45 Zentimeter. | A |

**10 · Die Kreislinie**

- **Tipp** · Vergleiche die Entfernungen mit dem Pflock als gemeinsamem Ausgangspunkt.
- Auf derselben Kreislinie um den Pflock müssten beide Abstände gleich sein. Vier Meter und sechs Meter sind verschieden.
- [Mathebibel · Kreis](https://www.mathebibel.de/kreis) · 28.12.2026 · `rund-kreis`

**11 · Der Radius**

- **Tipp** · Wie weit müsstest du von der Mitte gehen, um den Rand zu erreichen?
- Drei Zentimeter reichen noch nicht bis zur vier Zentimeter entfernten Kreislinie. Ein Zentimeter fehlt.
- [Mathebibel · Radius](https://www.mathebibel.de/radius) · 28.12.2026 · `rund-radius`

**12 · Der Durchmesser**

- **Tipp** · Lege in Gedanken eine Strecke auf jede Seite der Mitte.
- Zwei Radien zu je 45 Zentimetern ergeben 90 Zentimeter.
- [Mathebibel · Durchmesser](https://www.mathebibel.de/durchmesser) · 28.12.2026 · `rund-durchmesser`

## Mit Daten rechnen

| Nr. | Aufgabe | A | B | Wahl |
|---|---|---|---|---|
| 13 | Das Rad stoppt auf Blau, Rot, Rot, Blau, Rot. Welche absolute Häufigkeit hat Rot? | Fünf. | Drei. | B |
| 14 | Mila trifft sechsmal bei zwölf Versuchen. Jan trifft viermal bei acht Versuchen. Welche Aussage passt? | Mila hat den grösseren Trefferanteil. | Beide treffen in der Hälfte ihrer Versuche. | B |
| 15 | Eine Raupe aus Papier wächst an drei Tagen um vier, zwei und zwölf Glieder. Wie viele Glieder kommen im Durchschnitt pro Tag dazu? | Neun Glieder. | Sechs Glieder. | B |

**13 · Die absolute Häufigkeit**

- **Tipp** · Setze nur dann einen Strich, wenn du Rot liest.
- Rot kommt dreimal vor. Fünf ist die Zahl aller Drehungen.
- [Mathebibel · Absolute Häufigkeit](https://www.mathebibel.de/absolute-haeufigkeit) · 28.12.2026 · `daten-anzahl`

**14 · Die relative Häufigkeit**

- **Tipp** · Verdopple die Zahl der Treffer jeder Person. Was bemerkst du?
- Sechs ist die Hälfte von zwölf und vier die Hälfte von acht. Beide Anteile sind gleich.
- [Mathebibel · Relative Häufigkeit](https://www.mathebibel.de/relative-haeufigkeit) · 28.12.2026 · `daten-anteil`

**15 · Der Durchschnitt**

- **Tipp** · Zähle, an wie vielen Tagen die Raupe gewachsen ist.
- Vier, zwei und zwölf ergeben 18 Glieder. Auf drei Tage verteilt sind das sechs Glieder pro Tag.
- [Mathebibel · Arithmetisches Mittel](https://www.mathebibel.de/arithmetisches-mittel) · 28.12.2026 · `daten-mittel`

## Wortarten

| Nr. | Aufgabe | A | B | Wahl |
|---|---|---|---|---|
| 16 | «Vor dem Auftritt spüre ich die Nervosität.» Warum beginnt «Nervosität» mit einem grossen Buchstaben? | Das Wort ist ein Nomen und benennt ein Gefühl. | Das Wort steht ganz am Anfang des Satzes. | A |
| 17 | Du berichtest von dir und zwei Freunden. Welcher Satz passt zu «wir»? | Wir paddeln ans Ufer. | Wir paddelst ans Ufer. | A |
| 18 | Im Satz «Der Kiesel ist glatt» beschreibt ein Wort die Oberfläche. Welches? | glatt | Kiesel | A |

**16 · Nomen für Gefühle**

- **Tipp** · Suche den Satzanfang. Überlege dann, was das Wort nach «die» bezeichnet.
- Am Satzanfang steht «Vor». «Nervosität» steht mitten im Satz und ist der Name eines Gefühls.
- [Leibniz-Institut für Deutsche Sprache · Substantive und Desubstantivierungen](https://grammis.ids-mannheim.de/rechtschreibung/6193) · 28.12.2026 · `wortart-nomen`

**17 · Verben passen sich an**

- **Tipp** · Sag zuerst den Satz mit «du». Was müsste sich beim Wechsel zu «wir» ändern?
- «Wir» meint hier alle drei zusammen. Dazu passt «paddeln». «Paddelst» gehört zu «du».
- [Leibniz-Institut für Deutsche Sprache · finite Verbform](https://grammis.ids-mannheim.de/terminologie/317) · 28.12.2026 · `wortart-verb`

**18 · Mit Adjektiven beschreiben**

- **Tipp** · Wie würdest du die Oberfläche beschreiben, wenn du mit einem Finger darüberstreichst?
- «Glatt» beschreibt, wie sich der Stein anfühlt. «Kiesel» benennt den Stein.
- [Leibniz-Institut für Deutsche Sprache · Adjektiv](https://grammis.ids-mannheim.de/kontrastive-grammatik/3985) · 28.12.2026 · `wortart-adjektiv`

## Satzzeichen

| Nr. | Aufgabe | A | B | Wahl |
|---|---|---|---|---|
| 19 | Lio sucht sein Velo. Wie endet seine direkte Frage «Wo steht mein Velo»? | Mit einem Fragezeichen | Mit einem Punkt | A |
| 20 | In «Im Wald leben Füchse Rehe und Dachse» fehlt ein Komma. Wo gehört es hin? | Nach «Rehe» | Nach «Füchse» | B |
| 21 | «Bleib hier!», ruft Ela dem Hund nach. Welcher Teil verrät, wer spricht? | «ruft Ela dem Hund nach» | «Bleib hier!» | A |

**19 · Punkt, Fragezeichen oder Ausrufezeichen**

- **Tipp** · Überlege, ob Lio etwas erzählt oder eine Antwort erwartet.
- Lio fragt direkt nach einem Ort. Die Frage «Wo steht mein Velo?» endet mit einem Fragezeichen.
- [Leibniz-Institut für Deutsche Sprache · Schlusszeichen](https://grammis.ids-mannheim.de/rechtschreibung/6200) · 28.12.2026 · `zeichen-ende`

**20 · Kommas beim Aufzählen**

- **Tipp** · Prüfe für jede Lücke, wie die Tiernamen miteinander verbunden sind.
- Im Wald leben Füchse, Rehe und Dachse. Das Komma steht nach «Füchse». «Rehe» und «Dachse» verbindet schon das Wort «und».
- [Leibniz-Institut für Deutsche Sprache · Komma bei Reihungen](https://grammis.ids-mannheim.de/rechtschreibung/6201) · 28.12.2026 · `zeichen-komma`

**21 · Anführungszeichen bei direkter Rede**

- **Tipp** · Lies die Stelle mit einer Stimme für die Figur und einer für den Erzähler.
- «Bleib hier!» sind die Worte, die der Hund hört. Im Begleitsatz erfährst du, dass Ela die Worte ruft.
- [Leibniz-Institut für Deutsche Sprache · Anführungszeichen](https://grammis.ids-mannheim.de/rechtschreibung/6211) · 28.12.2026 · `zeichen-rede`

## Wortbildung

| Nr. | Aufgabe | A | B | Wahl |
|---|---|---|---|---|
| 22 | Welches Wort gehört zur Wortfamilie von «lesen»? | Lesebrille | Buch | A |
| 23 | Wie heisst ein Hut, der vor der Sonne schützt, mit dem passenden Artikel? | der Sonnenhut | die Sonnenhut | A |
| 24 | Eine Fee trägt einen winzigen Hut. Was geschieht mit dem «u», wenn du «-chen» anhängst? | Es bleibt ein «u». | Es wird zu «ü». | B |

**22 · Wörter aus einer Familie**

- **Tipp** · Achte auf den Klang und die Bedeutung. Das gleiche Thema allein genügt noch nicht.
- In «Lesebrille» steckt «les» wie in «lesen». Ein Buch kann man lesen, doch sein Name hat einen anderen Stamm.
- [Duden · Wortfamilie](https://www.duden.de/rechtschreibung/Wortfamilie) · 28.12.2026 · `wortbau-stamm`

**23 · Das letzte Wort entscheidet**

- **Tipp** · Teile das Wort in seine zwei Teile. Welchen davon kannst du aufsetzen?
- Du setzt einen Hut auf. Das Grundwort «Hut» gibt dem ganzen Wort den Artikel «der».
- [Leibniz-Institut für Deutsche Sprache · Determinativkompositum](https://grammis.ids-mannheim.de/terminologie/374) · 28.12.2026 · `wortbau-grundwort`

**24 · Kleine Dinge mit «-chen»**

- **Tipp** · Sprich dir die kleine Form von «Hut» langsam vor. Achte dabei auf den ersten Vokal.
- Der kleine Hut heisst «Hütchen». Aus «u» wird in diesem Wort «ü».
- [Leibniz-Institut für Deutsche Sprache · -chen (Herzchen)](https://grammis.ids-mannheim.de/affixe/299346) · 28.12.2026 · `wortbau-chen`

## Satzbau

| Nr. | Aufgabe | A | B | Wahl |
|---|---|---|---|---|
| 25 | Ein Satz soll mit «Nach der Pause» beginnen. Wie erzählst du dann weiter? | Nach der Pause wir malen. | Nach der Pause malen wir. | B |
| 26 | Bei welcher Frage ist «Ja» allein eine vollständige Antwort? | Schläft der Hund schon? | Wo schläft der Hund? | A |
| 27 | «Lina ruft ihren Opa an.» Welche Grundform ergibt sich aus beiden Verbteilen? | aufrufen | anrufen | B |

**25 · Der zweite Platz im Satz**

- **Tipp** · Frag zuerst, wann ihr malt. Welche Wörter gehören als Antwort zusammen?
- «Nach der Pause» ist eine Zeitangabe. Sie besetzt den ersten Platz. Die Verbform «malen» folgt direkt darauf.
- [Leibniz-Institut für Deutsche Sprache · Verbzweitsatz](https://grammis.ids-mannheim.de/terminologie/939) · 28.12.2026 · `satz-zweit`

**26 · Fragen mit Ja oder Nein**

- **Tipp** · Überlege, welche Information die fragende Person jeweils sucht.
- Mit «Ja» bestätigst du, dass der Hund schon schläft. Auf die Frage mit «Wo» müsstest du einen Ort nennen.
- [Leibniz-Institut für Deutsche Sprache · Entscheidungsfragesatz](https://grammis.ids-mannheim.de/systematische-grammatik/1947) · 28.12.2026 · `satz-frage`

**27 · Ein Verb in zwei Teilen**

- **Tipp** · Lies den Satz bis zum letzten Wort und suche dann die beiden Teile, die zusammengehören.
- Im Satz steht «ruft» zusammen mit «an». Daraus wird «anrufen». Bei «aufrufen» müsste am Ende «auf» stehen.
- [Leibniz-Institut für Deutsche Sprache · Vollverb](https://grammis.ids-mannheim.de/progr@mm/5215) · 28.12.2026 · `satz-klammer`

## Wortbedeutungen

| Nr. | Aufgabe | A | B | Wahl |
|---|---|---|---|---|
| 28 | «Oma ist froh über den Besuch.» Welches Wort ersetzt «froh», ohne den Sinn stark zu verändern? | glücklich | traurig | A |
| 29 | Die Kiste ist leer. Welches Wort beschreibt das Gegenteil von «leer»? | voll | offen | A |
| 30 | «Ein dickes Tau hält das Schiff am Steg fest.» Was bedeutet «Tau» hier? | kleine Wassertropfen am Morgen | ein starkes Seil | B |

**28 · Wörter mit ähnlicher Bedeutung**

- **Tipp** · Stell dir vor, wie Oma die Tür öffnet. Wie sieht ihr Gesicht im ersten Satz aus?
- «Glücklich» und «froh» drücken hier beide Freude aus. «Traurig» beschreibt ein ganz anderes Gefühl.
- [Duden · synonym](https://www.duden.de/rechtschreibung/synonym) · 28.12.2026 · `sinn-synonym`

**29 · Gegenteile finden**

- **Tipp** · Frag dich, ob es um den Inhalt oder den Deckel der Kiste geht.
- Eine volle Kiste ist das Gegenteil einer leeren Kiste. Eine offene Kiste könnte leer oder voll sein.
- [Duden · Antonym](https://www.duden.de/rechtschreibung/Antonym) · 28.12.2026 · `sinn-gegenteil`

**30 · Gleiche Form, anderer Sinn**

- **Tipp** · Stell dir vor, was am Steg passiert, wenn das Schiff von einer Welle bewegt wird.
- Um ein Schiff am Steg festzubinden, braucht man ein Seil. Der Tau auf dem Gras besteht aus Wassertropfen.
- [Duden · Homonym](https://www.duden.de/rechtschreibung/Homonym) · 28.12.2026 · `sinn-doppelt`

## Luzern an der Reuss

| Nr. | Aufgabe | A | B | Wahl |
|---|---|---|---|---|
| 31 | Ein Foto vom Schulfest zeigt alle Kinder vor dem Start eines Rennens. Was verrät dir dieses eine Bild? | In welcher Reihenfolge sie ins Ziel liefen. | Welche Kinder am Start standen. | B |
| 32 | Ein Dorf hat eine alte Gerbergasse. Welche Tätigkeit könnte der Gasse ihren Namen gegeben haben? | Gerber verarbeiten dort Tierhäute zu Leder. | Bäcker kneten dort Teig für Brote. | A |
| 33 | Aus einem Trichter rieselt Sand. Wie kann bei gleichem Sand mehr auf einmal unten herausfallen? | Die Öffnung unten vergrössern. | Die Öffnung unten verkleinern. | A |

**31 · Bilder über den Köpfen**

- **Tipp** · Überlege, zu welchem Zeitpunkt das Foto entstand.
- Das Foto zeigt die Menschen am Start. Der Zieleinlauf fand erst später statt.
- [Stadt Luzern · Brückenbilder der Kapellbrücke](https://www.stadtluzern.ch/dokumentebilder/bildergalerien/detail/4494) · 28.12.2026 · `luzern-kapellbruecke`

**32 · Eine Brücke zu den Mühlen**

- **Tipp** · Welche Teile des Gassennamens erkennst du wieder?
- In «Gerbergasse» steckt das Wort «Gerber». Der Name kann daran erinnern, welches Handwerk die Leute dort ausübten.
- [Stadt Luzern · Die Spreuerbrücke](https://www.kapellbruecke.com/spreuerbruecke/) · 28.12.2026 · `luzern-spreuerbruecke`

**33 · Riesige Nadeln aus Holz**

- **Tipp** · Denke an zwei Sandkörner, die nebeneinander liegen.
- Durch ein breiteres Loch passen mehr Sandkörner gleichzeitig.
- [Aufsichtskommission Vierwaldstättersee · Reusswehranlage in Luzern](https://www.fvv.ch/_downloads/akv_magazin_2019_lay.pdf#page=5) · 28.12.2026 · `luzern-nadelwehr`

## Die Berner Altstadt

| Nr. | Aufgabe | A | B | Wahl |
|---|---|---|---|---|
| 34 | Ein Schatz liegt auf einem Stück Land, das fast ganz von Wasser umgeben ist. Ein trockener Sandstreifen verbindet es mit dem Festland. Was ist es? | Eine Insel. | Eine Halbinsel. | B |
| 35 | Eine Eiche stand am Rand eines Pausenplatzes. Nun kann man auf allen Seiten des Baums spielen. Der Baum blieb stehen. Was erklärt das? | Der Platz wurde am gegenüberliegenden Ende verkürzt. | Der Platz wurde über die Eiche hinaus vergrössert. | B |
| 36 | Ein Unterstand hat ein Dach aus dicken Holzbrettern ohne Lücken. Die Seiten sind offen. Woher kann die tief im Westen stehende Sonne hereinscheinen? | Von der offenen Westseite. | Durch die Holzbretter im Dach. | A |

**34 · Eine Stadt in der Flusskurve**

- **Tipp** · Denke dir einen Weg vom Schatz zum Festland.
- Der Sandstreifen verbindet beide Landstücke. Darum ist die Landzunge eine Halbinsel.
- [Bern Welcome · Berner Altstadt](https://bern.com/de/erleben/attraktionen/sehenswuerdigkeiten/berner-altstadt) · 28.12.2026 · `bern-aareschlaufe`

**35 · Der Turm, der stehen blieb**

- **Tipp** · Stell dir den alten Rand direkt beim Baum vor.
- Wenn der Platz über den Baum hinausreicht, liegt die Eiche innerhalb des Platzes.
- [Stadt Bern · Der Zytglogge steht nicht still](https://www.bern.ch/politik-und-verwaltung/stadtverwaltung/informationsdienst/mitarbeitendenzeitschrift/online-maz/archivperlen/der-zytglogge-steht-nicht-still) · 28.12.2026 · `bern-zytglogge`

**36 · Spazieren unter Häusern**

- **Tipp** · Denke an die Richtung, aus der die Strahlen kommen.
- Tief stehende Sonne leuchtet seitlich unter das Dach.
- [Stadt Bern · Bern erleben, Seite 28](https://www.bern.ch/zu-gast-in-bern/bern-stellt-sich-vor/bern-erleben/downloads/bernerleben-25mb.pdf/at_download/file#page=28) · 28.12.2026 · `bern-lauben`

## Wege durch die Alpen

| Nr. | Aufgabe | A | B | Wahl |
|---|---|---|---|---|
| 37 | Eine Tür ist 80 Zentimeter breit. Du willst Bücher hindurchbringen. Was passt ohne Kippen oder Drehen durch die Tür? | Ein Rollwagen mit 90 Zentimetern Breite. | Ein Rucksack mit 40 Zentimetern Breite. | B |
| 38 | Zwei gerade Rampen überwinden denselben Höhenunterschied. Welche steigt sanfter an? | Die längere Rampe. | Die kürzere Rampe. | A |
| 39 | Ein Papierstreifen hat eine Reihe kleiner Löcher. Ein Rad soll ihn Loch für Loch weiterschieben. Welches Rad greift in die Löcher? | Ein Rad mit einem glatten Gummirand. | Ein Rad mit passend verteilten Stiften. | B |

**37 · Mit Gepäck über den Grimselpass**

- **Tipp** · Vergleiche die Breite der Tür mit der Breite des Gepäcks.
- 40 Zentimeter sind weniger als 80. Der Wagen ist 10 Zentimeter zu breit.
- [Haslimuseum · Säumerei](https://www.haslimuseum.ch/haslimuseum/handel-und-wandel/s%C3%A4umerei/) · 28.12.2026 · `alpen-grimsel`

**38 · Dreimal dieselbe Kirche**

- **Tipp** · Überlege, wie sich dieselbe Höhe auf die Länge des Wegs verteilt.
- Auf dem längeren Weg geht es mit jedem gleich langen Schritt weniger weit nach oben.
- [Verkehrshaus der Schweiz · VeRos Abenteuer mit dem «Elefant»](https://www.verkehrshaus.ch/fileadmin/user_upload/04_Mitglied_werden/01_Kinder_und_Kleinkinder/KidsClub/VeRo_Geschichten/Geschichte_Kidsclub_D_105x148_V1.pdf#page=4) · 28.12.2026 · `alpen-wassen`

**39 · Die Leiter zwischen den Schienen**

- **Tipp** · Stell dir den Augenblick vor, in dem das Rad über einem Loch steht.
- Jeder Stift kann in ein Loch eintauchen. Beim Weiterdrehen nimmt er das Papier mit.
- [Schweizerisches Nationalmuseum · Mit dem Zahnrad den Berg hinauf](https://blog.nationalmuseum.ch/2025/09/mit-dem-zahnrad-den-berg-hinauf/) · 28.12.2026 · `alpen-rigi`

## Drei Seen der Schweiz

| Nr. | Aufgabe | A | B | Wahl |
|---|---|---|---|---|
| 40 | Auf dem Boden von zwei gleich tiefen Pfützen liegt das gleiche Muster aus Kieseln. Auf beide scheint die Sonne. Wo erkennst du das Muster besser? | In der Pfütze mit klarem Wasser. | In der Pfütze mit aufgewirbeltem Schlamm. | A |
| 41 | Durch ein Rohr strömt Wasser in einen Teich. Auf der anderen Seite fliesst es in einem Bach davon. Was ist der Abfluss des Teichs? | Der Bach. | Das Rohr. | A |
| 42 | Ein Weiher liegt zwischen drei Wiesen. Jede Wiese grenzt auf mehreren Metern ans Wasser. Wie viele Wiesen haben ein Stück Ufer? | Alle drei Wiesen. | Nur eine Wiese. | A |

**40 · Wenn der Brienzersee türkis leuchtet**

- **Tipp** · Denke an den Weg des Lichts zwischen Boden und Auge.
- Im klaren Wasser versperren weniger schwebende Teilchen den Blick auf das Muster.
- [Kanton Bern · Brienzersee – Ein Ökosystem unter der Lupe](https://www.mm.directories.be.ch/files/1909/12593.pdf#page=5) · 28.12.2026 · `seen-brienzersee`

**41 · Ein Fluss mit einem See dazwischen**

- **Tipp** · Stell dir vor, du beobachtest vom Teich aus die Richtung des Wassers.
- Durch den Bach verlässt das Wasser den Teich. Das Rohr bringt neues Wasser hinein.
- [Historisches Lexikon der Schweiz · Rhone](https://hls-dhs-dss.ch/de/articles/008769/2013-07-18/) · 28.12.2026 · `seen-genfersee`

**42 · Ein See in drei Ländern**

- **Tipp** · Gehe in Gedanken am Wasser entlang. An welchen Wiesen kommst du vorbei?
- Ein Ufer ist der Rand des Gewässers. An jeder der drei Wiesen verläuft ein Teil dieses Randes.
- [Internationale Gewässerschutzkommission für den Bodensee · Seedaten](https://www.igkb.org/bodensee/seedaten/) · 28.12.2026 · `seen-bodensee`

## Alltag in der Schweiz früher

| Nr. | Aufgabe | A | B | Wahl |
|---|---|---|---|---|
| 43 | Zwei gleich grosse Schneebälle liegen im warmen Zimmer. Einer steckt in einer dicken, trockenen Wolldecke. Welcher schmilzt langsamer? | Der eingewickelte Schneeball. | Der offen daliegende Schneeball. | A |
| 44 | Die Klasse räumt nach dem Malen auf. Welche zwei Arbeiten können zwei Kinder gleichzeitig erledigen? | Eines wäscht die Pinsel aus, das andere hängt die Bilder auf. | Eines wäscht den Pinsel aus, das andere räumt ihn trocken weg. | A |
| 45 | Ein Team möchte nach jedem Tor den Spielstand ändern und immer dieselbe Fläche benutzen. Was eignet sich besser? | Eine abwischbare Tafel mit passendem Stift. | Eine Steinplatte, in die jede Zahl eingeritzt wird. | A |

**43 · Eis vom See für die Küche**

- **Tipp** · Überlege, woher die Wärme zum Schmelzen kommt.
- Die Decke bremst den Weg der Wärme aus dem Zimmer zum kalten Schnee.
- [Schweizerisches Nationalmuseum · Eiskalte Geschäfte in der Küche](https://blog.nationalmuseum.ch/2019/06/geschichte-des-kuehlschranks/) · 28.12.2026 · `alltag-eisschrank`

**44 · Ein Waschtag, der Tage dauerte**

- **Tipp** · Überlege, ob ein Kind erst auf das andere warten muss.
- Pinsel und Bilder sind verschiedene Dinge. Denselben Pinsel kann man erst nach dem Auswaschen fertig wegräumen.
- [Freilichtmuseum Ballenberg · Waschen](https://ballenberg.ch/de/waschen/) · 28.12.2026 · `alltag-waschtag`

**45 · Ein Heft aus Stein?**

- **Tipp** · Was soll mit dem alten Spielstand geschehen?
- Auf der Tafel lässt sich die alte Zahl entfernen. Eingeritzte Zahlen bleiben sichtbar.
- [Schulmuseum Bern · Die Schiefertafel](https://www.hist-edu.ch/wp-content/uploads/2019/08/smbulletin-20192.pdf#page=6) · 28.12.2026 · `alltag-schiefertafel`

## Saiten und ihre Töne

| Nr. | Aufgabe | A | B | Wahl |
|---|---|---|---|---|
| 46 | Nach einer dicken Schicht Harz klingt der Cellobogen plötzlich kratzig. Wie könnte die Cellistin den Bogen beim nächsten Mal vorbereiten? | Mehr Harz auftragen. | Weniger Harz auftragen. | B |
| 47 | Für die Bärenstimme zupft Nino zwei Saiten aus gleichem Material. Sie sind gleich dick und gleich straff, aber verschieden lang. Welche klingt tiefer? | Die kürzere Saite. | Die längere Saite. | B |
| 48 | Ein Klaviermodell hat Saiten und Hämmer. Die Saiten schwingen schon, klingen aber sehr leise. Welche Ergänzung soll den Klang verstärken? | Eine starre, unbewegte Holzplatte. | Eine Holzplatte, die mitschwingt. | B |

**46 · Harz am Geigenbogen**

- **Tipp** · Vergleiche die Wirkung einer dünnen und einer dicken Harzschicht auf den Klang.
- Auch der Cellobogen braucht nur genug Halt zum Streichen. Eine zu dicke Harzschicht macht den Klang rau.
- [Tonhalle-Orchester Zürich · Was ist eigentlich Kolophonium?](https://tonhalle-orchester.ch/news/frage-28-was-ist-eigentlich-kolophonium/) · 28.12.2026 · `saiten-geige`

**47 · Der Griff auf der Gitarre**

- **Tipp** · Stell dir vor, wie oft jede Saite in einer Sekunde hin und her schwingt.
- Die längere Saite schwingt langsamer. Von diesen beiden Saiten liefert sie den tieferen Ton.
- [Planet Schule · Was begeistert Schüler am Jugendorchester?](https://www.planet-schule.de/schwerpunkt/klassische-klaenge/jugendsinfonieorchester-unterricht-100.html) · 28.12.2026 · `saiten-gitarre`

**48 · Hämmer im Klavier**

- **Tipp** · Denke daran, was die Luft um das Modell herum in Bewegung bringen kann.
- Die mitschwingende Platte bewegt viel Luft. So hilft sie wie der Resonanzboden im Klavier, den Ton hörbar zu machen.
- [WDR 2 · Warum kommt ein Ton aus dem Klavier?](https://www1.wdr.de/radio/wdr2/themen/frag-doch-mal-die-maus/warum-kommt-aus-dem-klavier-ein-ton-100.jsp) · 28.12.2026 · `saiten-klavier`

## Blasinstrumente

| Nr. | Aufgabe | A | B | Wahl |
|---|---|---|---|---|
| 49 | In einer Spielzeugpfeife soll ein dünner Streifen wie ein Klarinettenblatt arbeiten. Wie sollte er am Luftschlitz sitzen? | Auf ganzer Länge festgeklebt. | Nur an einem Ende festgeklebt. | B |
| 50 | Lina möchte mit einer Flasche wie auf einer Querflöte einen Ton spielen. In welche Richtung bläst sie? | Quer über die Öffnung zum Rand. | Senkrecht hinunter zum Boden. | A |
| 51 | In einem Film soll ein Posaunenton erst tiefer und dann wieder höher gleiten. Wie bewegt sich dazu der Zug? | Erst hinaus, dann wieder herein. | Erst herein, dann wieder hinaus. | A |

**49 · Das Blatt der Klarinette**

- **Tipp** · Was muss beim Durchströmen der Luft passieren können?
- Wenn ein Ende frei bleibt, kann es sich im Luftstrom hin und her bewegen. Ein ganz festgeklebter Streifen bleibt starr.
- [Musikschule Uster · Klarinette](https://musikschuleuster.ch/instrumente/klarinette/) · 28.12.2026 · `blasen-klarinette`

**50 · Luft an der Flötenkante**

- **Tipp** · Stell dir die Flaschenöffnung als besonders grosses Mundloch vor.
- Auch bei der Flasche kann ein Luftstrahl über die Öffnung an der Kante die Luft im Innern zum Schwingen bringen.
- [University of New South Wales · Flute acoustics – an introduction](https://www.phys.unsw.edu.au/jw/fluteacoustics.html) · 28.12.2026 · `blasen-querfloete`

**51 · Der Zug der Posaune**

- **Tipp** · Vergleiche bei beiden Bewegungen die Länge des ganzen Rohrs.
- Auf dem Weg nach draussen wird das Rohr länger und der Ton sinkt. Auf dem Rückweg wird das Rohr kürzer und der Ton steigt.
- [Dallas Symphony Orchestra · Trombone](https://www.dallassymphony.org/community-education/dso-kids/listen-watch/instruments/trombone/) · 28.12.2026 · `blasen-posaune`

## Schlaginstrumente

| Nr. | Aufgabe | A | B | Wahl |
|---|---|---|---|---|
| 52 | In einem Stück soll dieselbe Pauke beim zweiten Schlag tiefer klingen. Welche Anweisung passt für die Pause dazwischen? | Das Fell etwas straffer einstellen. | Das Fell etwas lockerer einstellen. | B |
| 53 | Die Trommel hat oben und unten je ein Fell. Wenn das Kind auf das obere Fell schlägt, sollen Drähte mitschnarren. Wo bringt es sie an? | Am Fuss des Trommelständers. | Direkt am unteren Trommelfell. | B |
| 54 | Jeder Stab am Xylophon klingt anders. Du schlägst mit zwei Schlägeln schnell abwechselnd. Wohin zielst du, um denselben Ton zu halten? | Abwechselnd auf zwei Nachbarstäbe. | Immer wieder auf denselben Klangstab. | B |

**52 · Das Pedal der Pauke**

- **Tipp** · Denke an den Unterschied zwischen einer schnellen und einer langsamen Schwingung.
- Das etwas lockerere Fell schwingt langsamer. So erklingt beim zweiten Schlag der tiefere Ton.
- [Yamaha · Construction of the timpani](https://www.yamaha.com/en/musical_instrument_guide/timpani/mechanism/mechanism002.html) · 28.12.2026 · `schlag-pauke`

**53 · Das Schnarren der kleinen Trommel**

- **Tipp** · Überlege, welche Teile beim Schlag direkt gegeneinander zittern sollen.
- Die Drähte müssen am schwingenden Fell liegen. Drähte am Ständer erzeugen dort keinen Schnarrklang.
- [Dallas Symphony Orchestra · Snare Drum](https://www.dallassymphony.org/community-education/dso-kids/listen-watch/instruments/snare-drum/) · 28.12.2026 · `schlag-trommel`

**54 · Ein Wirbel auf dem Xylophon**

- **Tipp** · Überlege, wodurch sich bei einem Xylophon die Tonhöhe ändert.
- Jeder Schlag auf denselben Stab erneuert den gleichen Ton. Bei zwei verschieden gestimmten Stäben würdest du wechselnde Tonhöhen hören.
- [Musikschule Sarganserland · Xylophon & Vibraphon lernen](https://ms-sarganserland.ch/instrument/xyolophon/) · 28.12.2026 · `schlag-xylophon`

## Tanzideen

| Nr. | Aufgabe | A | B | Wahl |
|---|---|---|---|---|
| 55 | Im Spiegeltanz gehen zwei Kinder gleichzeitig in die Hocke. Nun kommt das führende Kind ganz langsam hoch. Was macht das Spiegelkind? | Es kommt im selben Tempo hoch. | Es wartet, bis das andere oben ist. | A |
| 56 | Vier Kinder in einer Reihe wollen eine Welle zeigen. Jedes hebt einmal beide Arme und senkt sie wieder. Was passt dazu? | Sie beginnen alle gleichzeitig. | Sie beginnen kurz nacheinander. | B |
| 57 | Du winkst vor der Brust. Nun soll sich nur die Höhe ändern. Welche Fortsetzung passt? | Im gleichen Tempo über dem Kopf winken. | Doppelt so schnell vor der Brust winken. | A |

**55 · Spiegeltanz**

- **Tipp** · Stell dir vor, du siehst beide Köpfe durch ein Fenster. Wie verändern sich ihre Höhen?
- Im Spiegel bewegen sich beide zur gleichen Zeit. Auch das Aufrichten läuft bei beiden gleich langsam ab.
- [Bundesamt für Sport BASPO · Darstellen und Tanzen – Spiegelbild](https://www.mobilesport.ch/actualite/sport-und-inklusion-darstellen-und-tanzen-spiegelbild/) · 28.12.2026 · `tanz-spiegel`

**56 · Ein Kanon mit Schritten**

- **Tipp** · Stell dir vor, du verfolgst mit den Augen den höchsten Punkt der Welle.
- Beginnt ein Kind nach dem anderen, wandert die Bewegung durch die Reihe. Bei einem gemeinsamen Start gehen alle Arme zur selben Zeit hoch.
- [Bundesamt für Sport BASPO · Choreografieren – Kanon](https://www.mobilesport.ch/aktuell/choreografieren-dritter-schritt-kanon/) · 28.12.2026 · `tanz-kanon`

**57 · Bewegungen auf drei Höhen**

- **Tipp** · Beachte getrennt, wo sich die Hand bewegt und wie lange das Winken dauert.
- Über dem Kopf liegt die Bewegung höher. Bleibt die Hand vor der Brust und winkt schneller, ändert sich das Tempo.
- [Bundesamt für Sport BASPO · Choreografieren – Variation im Raum](https://www.mobilesport.ch/aktuell/choreografieren-zweiter-schritt-variation-raum/) · 28.12.2026 · `tanz-hoehe`

## Von der Wolle zum Stoff

| Nr. | Aufgabe | A | B | Wahl |
|---|---|---|---|---|
| 58 | Die Wolle ist gewaschen und gekämmt. Die Fasern liegen lose nebeneinander. Wie macht die Spinnerin daraus Garn? | Sie verdreht die Fasern miteinander. | Sie kämmt die Fasern erneut. | A |
| 59 | Ein Papierstreifen beginnt unter dem ersten von fünf Bändern und wechselt nach jedem Band die Seite. Wo läuft er beim dritten Band? | Unter dem dritten Band. | Über dem dritten Band. | A |
| 60 | Für eine Mütze ist die erste Reihe fertig gestrickt. Wie kommt die nächste Reihe dazu? | Neue Schlaufen liegen lose daneben. | Neue Schlaufen greifen in die alten hinein. | B |

**58 · Aus Wolle wird Garn**

- **Tipp** · Stell dir vor, du ziehst später vorsichtig an den Enden des Fadens. Was hält die Fasern beieinander?
- Kämmen ordnet die Fasern. Erst beim Spinnen bekommen die Fasern durch die Drehung Halt aneinander.
- [Freilichtmuseum Hessenpark · Wollverarbeitung](https://www.hessenpark.de/lexikon/handwerk/vorfuehrungen/wollverarbeitung/) · 28.12.2026 · `textil-spinnen`

**59 · Drüber und drunter**

- **Tipp** · Verfolge den Weg Band für Band. Stelle dir auch die Stelle am zweiten Band vor.
- Nach dem Start unter dem ersten Band läuft der Streifen über das zweite. Beim dritten ist er wieder unten.
- [Victoria and Albert Museum · An A–Z of Opus Anglicanum](https://www.vam.ac.uk/articles/a-z-opus-anglicanum) · 28.12.2026 · `textil-weben`

**60 · Maschen im Schal**

- **Tipp** · Denke daran, was beim Anheben der Mütze mit der nächsten Reihe geschieht.
- Die verbundenen Schlaufen halten die Reihen der Mütze zusammen. Lose Kreise würden beim Anheben auseinanderfallen.
- [Victoria and Albert Museum · How things are made – Knitting](https://www.vam.ac.uk/blog/museum-life/how-things-are-made-knitting) · 28.12.2026 · `textil-stricken`
