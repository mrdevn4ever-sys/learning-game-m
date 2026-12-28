// Erzeugt mit produkt/werkzeuge/lernreise/freifragen.py --schreiben
extension Freifrage {
    static let inhalt = #"""
[
 {
  "abschnitt": "mathematik-1-paare-zusatz",
  "abweichend": [
   "5"
  ],
  "art": "zahl",
  "basis": "A",
  "beispiel": "4 Löffel für 6 Teller. Ich lege auf 4 Teller je einen Löffel. 2 Teller sind leer. Es fehlen 2 Löffel.",
  "format": "Schreib die fehlende Anzahl als Zahl.",
  "frage": "6 Kinder wollen in den Zoo. Jedes braucht ein Billett. Du hast 5 Billette. Wie viele fehlen?",
  "grund": "5 Kinder haben ein Billett. Nur das sechste Kind wartet noch. Es fehlt 1 Billett.",
  "hinweis": "Für die ersten 5 Kinder reicht es schon. Zähle nur die Kinder ohne Billett.",
  "passend": [
   "1"
  ],
  "tipp": "Zeichne pro Kind einen Punkt. Setze für jedes Billett einen Strich zu einem Punkt.",
  "vergleich": "Ich ergänze einen Punkt. Jetzt sind 2 Punkte ohne Strich. Es fehlen 2 Billette.",
  "zeigen": "Ein Kind kommt dazu. Wie viele Billette fehlen nun? Zeige es mit Punkten."
 },
 {
  "abschnitt": "ma-1-doppelt",
  "abweichend": [
   "7"
  ],
  "art": "zahl",
  "basis": "B",
  "beispiel": "Von Stock 6 fahre ich 2 Stockwerke hinunter. Erst komme ich zu 5, dann zu 4.",
  "format": "Schreib die Nummer des Stocks als Zahl.",
  "frage": "Ein Lift ist im 10. Stock. Er fährt 4 Stockwerke nach unten. In welchem Stock hält er?",
  "grund": "Der Lift geht von 10 zu 9, zu 8, zu 7 und zu 6. Der vierte Schritt endet bei 6.",
  "hinweis": "Zähle jeden Wechsel von einem Stock zum nächsten. Wie viele Wechsel sind es von 10 bis 7?",
  "passend": [
   "6"
  ],
  "tipp": "Schreib die Zahlen bis 10 auf. Springe von der 10 aus zurück.",
  "vergleich": "Ich zähle die Stockwerke 7, 8 und 9. Das sind 3 Stockwerke nach oben.",
  "zeigen": "Wie weit muss der Lift von dort hinauf, um im 9. Stock zu halten?"
 },
 {
  "abschnitt": "mathematik-2-zehner-zusatz",
  "abweichend": [
   "44"
  ],
  "art": "zahl",
  "basis": "A",
  "beispiel": "Zu 27 Kugeln kommen 5 dazu. Erst ergänze ich 3 bis 30. Mit den übrigen 2 sind es 32.",
  "format": "Gib die Anzahl der Birnen in Ziffern ein.",
  "frage": "Im Laden stehen 4 volle Kisten mit je 10 Birnen und 6 lose Birnen. Es kommen 8 Birnen dazu. Wie viele Birnen sind jetzt im Laden?",
  "grund": "6 und 8 ergeben 14 Birnen. Das ist eine volle Kiste und 4 lose Birnen. Mit den 4 Kisten vom Anfang sind es 54 Birnen.",
  "hinweis": "Vorher waren es schon 46. Wie könnte es nach dem Dazulegen weniger sein? Prüfe, ob eine ganze Kiste fehlt.",
  "passend": [
   "54"
  ],
  "tipp": "Fülle mit den losen Birnen zuerst eine weitere Zehnerkiste.",
  "vergleich": "5 Kisten sind voll und in der sechsten liegen 4. Bis 10 fehlen dort noch 6 Birnen.",
  "zeigen": "Wie viele Birnen fehlen noch für 6 volle Zehnerkisten? Erkläre deinen Weg."
 },
 {
  "abschnitt": "ma-2-doppelt",
  "abweichend": [
   "10"
  ],
  "art": "zahl",
  "basis": "A",
  "beispiel": "Ein Fenster hat 5 Sterne. Am Fenster daneben sind ebenso viele. 5 und 5 ergeben 10 Sterne.",
  "format": "Schreib die Gesamtzahl der Fähnchen in Ziffern.",
  "frage": "Die erste Hälfte einer Girlande hat 8 Fähnchen. Auf der zweiten Hälfte sind gleich viele. Wie viele Fähnchen hat die ganze Girlande?",
  "grund": "Auf beiden Hälften sind je 8 Fähnchen. 8 + 8 ergibt 16.",
  "hinweis": "8 und 2 wären 10. Wofür steht die 2 hier? Wie viele Fähnchen müssen auf die zweite Hälfte?",
  "passend": [
   "16"
  ],
  "tipp": "Zeichne zu jedem Fähnchen der ersten Hälfte ein zweites.",
  "vergleich": "Jede der beiden Hälften hat jetzt 9. Insgesamt sind es 18, also 2 mehr.",
  "zeigen": "Auf jede Hälfte kommt ein Fähnchen dazu. Wie verändert sich die Gesamtzahl?"
 },
 {
  "abschnitt": "mathematik-2-spiegel-zusatz",
  "abweichend": [
   "2"
  ],
  "art": "zahl",
  "basis": "B",
  "beispiel": "Ein Herz liegt 5 Kästchen über einer waagrechten Spiegellinie. Sein Spiegelbild liegt 5 Kästchen darunter. Der Abstand ist 5 + 5, also 10 Kästchen.",
  "format": "Schreib die Länge der Strecke in Kästchen als Zahl.",
  "frage": "Du zeichnest auf Karopapier eine senkrechte Spiegellinie. Ein Punkt liegt 2 Kästchen links davon. Du spiegelst ihn. Wie viele Kästchen lang ist die Strecke vom Punkt zu seinem Spiegelpunkt?",
  "grund": "Vom Punkt bis zur Linie sind es 2 Kästchen. Von dort zum Spiegelpunkt sind es nochmals 2. Die Strecke ist 4 Kästchen lang.",
  "hinweis": "Nach 2 Kästchen bist du erst bei der Spiegellinie. Liegt der Spiegelpunkt auf der Linie?",
  "passend": [
   "4"
  ],
  "tipp": "Zeichne die Linie. Setze beide Punkte gleich weit von ihr entfernt auf dieselbe Höhe.",
  "vergleich": "Ich setze einen Punkt 3 Kästchen links und den anderen 3 Kästchen rechts der Linie auf gleicher Höhe.",
  "zeigen": "Beide Punkte sollen 6 Kästchen voneinander entfernt sein. Wo setzt du sie hin?"
 },
 {
  "abschnitt": "ma-3-reihen",
  "abweichend": [
   "9"
  ],
  "art": "zahl",
  "basis": "B",
  "beispiel": "Ich verpacke 24 Gläser. In jede Schachtel kommen 6 Gläser. 4 mal 6 ergibt 24. Ich brauche 4 Schachteln.",
  "format": "Schreib die Zahl der vollen Träger in Ziffern.",
  "frage": "Eine Gärtnerei verteilt 63 Blumentöpfe auf Träger mit je 9 Plätzen. Auf jedem Platz steht genau ein Topf. Wie viele Träger sind es?",
  "grund": "7 mal 9 ist 63. In 7 Trägern haben genau 63 Töpfe Platz.",
  "hinweis": "9 Träger mit je 9 Plätzen hätten 81 Plätze. Vergleiche das mit den 63 Blumentöpfen.",
  "passend": [
   "7"
  ],
  "tipp": "Zähle in Neunerschritten bis 63. Zähle auch die Schritte.",
  "vergleich": "Die 7 Träger sind alle voll. Für den neuen Topf brauche ich einen achten Träger. In ihm bleiben 8 Plätze frei.",
  "zeigen": "Ein weiterer Topf kommt dazu. Wie viele Träger brauchst du nun und warum?"
 },
 {
  "abschnitt": "ma-3-summe",
  "abweichend": [
   "35"
  ],
  "art": "zahl",
  "basis": "B",
  "beispiel": "Ein Saft kostet Fr. 1.60. Ich gebe 2 Franken. Von 60 bis 100 Rappen fehlen 40 Rappen. Das ist mein Rückgeld.",
  "format": "Gib nur die Zahl der Rappen in Ziffern ein.",
  "frage": "Ein Zopf kostet Fr. 4.35. Du zahlst mit einem Fünfliber. Wie viele Rappen bekommst du zurück?",
  "grund": "Zwischen Fr. 4.35 und Fr. 5.00 fehlen 100 minus 35 Rappen. Das gibt 65 Rappen zurück.",
  "hinweis": "Ergänze Fr. 4.35 um 35 Rappen. Bist du damit schon bei 5 Franken?",
  "passend": [
   "65"
  ],
  "tipp": "Ein Fünfliber sind 5 Franken. Ergänze die Rappen bis zum nächsten ganzen Franken.",
  "vergleich": "Ich nehme 50 Rappen, 10 Rappen und 5 Rappen. Zusammen sind das 65 Rappen.",
  "zeigen": "Wie könntest du das Rückgeld mit genau drei Münzen legen?"
 },
 {
  "abschnitt": "mathematik-3-raster-zusatz",
  "abweichend": [
   "4"
  ],
  "art": "zahl",
  "basis": "B",
  "beispiel": "Ein Kästchen zählt für 5 Stimmen. Ein Balken ist 8, der andere 6 Kästchen lang. 2 Kästchen Unterschied sind 10 Stimmen.",
  "format": "Schreib den Unterschied in Büchern als Zahl.",
  "frage": "In einem Balkendiagramm zählt ein Kästchen für 4 Bücher. Der Balken für Mai ist 7 Kästchen lang, der für Juni 3. Wie viele Bücher wurden im Mai mehr ausgeliehen als im Juni?",
  "grund": "Der Unterschied beträgt 7 − 3, also 4 Kästchen. Jedes steht für 4 Bücher. 4 mal 4 sind 16 Bücher.",
  "hinweis": "Der eine Balken ist 4 Kästchen länger. Steht ein Kästchen für ein einziges Buch?",
  "passend": [
   "16"
  ],
  "tipp": "Suche zuerst den Unterschied der beiden Längen. Rechne erst dann in Bücher um.",
  "vergleich": "Im Mai waren es 7 mal 4, also 28 Bücher. Im Juni waren es 3 mal 4, also 12 Bücher. 28 − 12 ergibt 16.",
  "zeigen": "Zeige mit den beiden Monatszahlen, wie du das Ergebnis prüfen kannst."
 },
 {
  "abschnitt": "mathematik-4-schaetzen-zusatz",
  "abweichend": [
   "2900"
  ],
  "art": "zahl",
  "basis": "A",
  "beispiel": "Für 873 und 612 Briefe schätze ich 900 und 600. Zusammen sind es rund 1500 Briefe.",
  "format": "Schreib die geschätzte Gesamtzahl nur mit Ziffern.",
  "frage": "Auf der Nordtribüne sitzen 1324 Personen und auf der Südtribüne 1654. Runde zuerst jede Anzahl auf den nächstgelegenen Hunderter und zähle die gerundeten Zahlen zusammen. Wie viele Personen sind es ungefähr?",
  "grund": "1324 liegt näher bei 1300 und 1654 näher bei 1700. Zusammen ergibt das rund 3000 Personen.",
  "hinweis": "Prüfe die 1654. Liegt diese Zahl näher bei 1600 oder bei 1700?",
  "passend": [
   "3000"
  ],
  "tipp": "Vergleiche für jede Tribüne die beiden benachbarten Hunderter mit ihrer genauen Anzahl.",
  "vergleich": "1324 plus 1654 ergibt 2978. Meine Schätzung ist um 22 Personen zu hoch.",
  "zeigen": "Wie weit liegt deine Schätzung über oder unter der genauen Zahl?"
 },
 {
  "abschnitt": "ma-4-reihen",
  "abweichend": [
   "11"
  ],
  "art": "zahl",
  "basis": "A",
  "beispiel": "Für einen Anhänger wähle ich einen von 3 Buchstaben und eine von 4 Farben. Zu jedem Buchstaben passen 4 Farben. Das gibt 12 Anhänger.",
  "format": "Gib die Anzahl der Kombinationen als Zahl ein.",
  "frage": "Eine Schülerin wählt für ihr Abzeichen genau eines von 6 Tiersymbolen und genau eine von 5 Randformen. Jedes Tier passt in jeden Rand. Wie viele verschiedene Abzeichen sind möglich?",
  "grund": "Für jedes der 6 Tiere gibt es 5 Ränder zur Wahl. Damit sind 6 mal 5, also 30 Abzeichen möglich.",
  "hinweis": "6 plus 5 zählt die einzelnen Symbole und Formen. Wie viele Abzeichen ergeben sich allein für ein Tier?",
  "passend": [
   "30"
  ],
  "tipp": "Male für jedes Tier eine Zeile und für jede Randform eine Spalte.",
  "vergleich": "Zum neuen Tier passen alle 5 Randformen. Es kommen 5 Möglichkeiten dazu. Insgesamt sind es 35.",
  "zeigen": "Ein siebtes Tier kommt dazu. Wie viele Möglichkeiten kommen dazu und warum?"
 },
 {
  "abschnitt": "ma-5-teilen",
  "abweichend": [
   "7"
  ],
  "art": "zahl",
  "basis": "A",
  "beispiel": "Von 32 Postkarten zeigen drei Viertel Tiere. 32 geteilt durch 4 ergibt 8. In 3 Gruppen liegen 24 Tierkarten.",
  "format": "Schreib die Anzahl der Landschaftsfotos in Ziffern.",
  "frage": "Bei einem Filmprojekt sind 63 Fotos entstanden. Sieben Neuntel davon zeigen Landschaften. Wie viele Landschaftsfotos sind das?",
  "grund": "Ein Neuntel von 63 sind 7 Fotos. Sieben solche Teile ergeben 7 mal 7, also 49 Fotos.",
  "hinweis": "7 Fotos sind erst ein Neuntel. Wie viele solche Teile sind für die Landschaften gefragt?",
  "passend": [
   "49"
  ],
  "tipp": "Teile die 63 Fotos zuerst in 9 gleich grosse Gruppen.",
  "vergleich": "Zwei Neuntel bleiben übrig. Das sind 14 Fotos. 49 und 14 ergeben wieder 63.",
  "zeigen": "Wie kannst du über die übrigen Fotos prüfen, ob das Ergebnis stimmt?"
 },
 {
  "abschnitt": "ma-5-umfang",
  "abweichend": [
   "35"
  ],
  "art": "zahl",
  "basis": "A",
  "beispiel": "Ein Rechteck von 9 cm mal 6 cm hat einen Umfang von 9 + 6 + 9 + 6, also 30 cm.",
  "format": "Gib die Länge in Zentimetern als ganze Zahl ein.",
  "frage": "Eine rechteckige Schachtel hat einen Deckel von 23 cm Länge und 12 cm Breite. Ein Klebestreifen soll am äusseren Rand des Deckels genau einmal rundherum reichen. Wie lang muss er ohne Überlappung sein?",
  "grund": "Am Rand liegen zwei Seiten mit je 23 cm und zwei mit je 12 cm. Zweimal 35 cm ergeben 70 cm.",
  "hinweis": "23 cm und 12 cm reichen gerade über zwei benachbarte Seiten. Bist du nach diesen beiden Seiten schon wieder am Start?",
  "passend": [
   "70"
  ],
  "tipp": "Zeichne den Deckel und trage die Länge an jeder der vier Seiten ein.",
  "vergleich": "Nun sind die Seiten 25 cm und 10 cm lang. Die Summe bleibt 35 cm. Der Umfang ist weiterhin 70 cm.",
  "zeigen": "Was passiert mit dem Umfang, wenn der Deckel 2 cm länger und 2 cm schmaler wird?"
 },
 {
  "abschnitt": "ma-5-reihen",
  "abweichend": [
   "18"
  ],
  "art": "zahl",
  "basis": "B",
  "beispiel": "Für einen Schnitt von 10 in drei Spielen brauche ich 30 Punkte. Nach 12 und 11 Punkten fehlen noch 7.",
  "format": "Schreib die nötige Punktzahl in Ziffern.",
  "frage": "Ein Team möchte in drei Spielen im Durchschnitt genau 18 Punkte pro Spiel erreichen. In den ersten zwei Spielen erzielt es 21 und 14 Punkte. Wie viele braucht es im letzten Spiel?",
  "grund": "Dreimal 18 ergibt 54. Das Team hat 21 + 14, also 35 Punkte. Bis 54 fehlen noch 19.",
  "hinweis": "Reichen 18 Punkte zum Ausgleich? Im ersten Spiel liegt das Team 3 über dem Ziel, im zweiten 4 darunter.",
  "passend": [
   "19"
  ],
  "tipp": "Berechne, wie viele Punkte das Team über alle drei Spiele zusammen braucht.",
  "vergleich": "Das Ziel von 54 bleibt gleich. Für die ersten beiden Spiele zählen nun 37 Punkte. Im letzten Spiel reichen 17.",
  "zeigen": "Wie ändert sich die nötige Punktzahl, wenn im ersten Spiel 2 Punkte mehr erzielt wurden?"
 },
 {
  "abschnitt": "mathematik-5-komma-zusatz",
  "abweichend": [
   "81"
  ],
  "art": "zahl",
  "basis": "B",
  "beispiel": "Von 8.46 Uhr bis 9.09 Uhr sind es zuerst 14 Minuten bis neun Uhr und dann 9 Minuten. Das sind 23 Minuten.",
  "format": "Gib die Dauer nur als Anzahl Minuten ein.",
  "frage": "Die Probe für ein Hörspiel beginnt um 10.53 Uhr. Um 11.34 Uhr ist sie vorbei. Wie viele Minuten dauert sie?",
  "grund": "Von 10.53 Uhr bis 11 Uhr vergehen 7 Minuten. Dazu kommen 34 Minuten. Die Probe dauert 41 Minuten.",
  "hinweis": "81 Minuten wären mehr als eine Stunde. Würde die Probe dann schon vor 11.53 Uhr enden?",
  "passend": [
   "41"
  ],
  "tipp": "Suche die volle Stunde zwischen Beginn und Ende. Rechne bis dorthin und dann weiter.",
  "vergleich": "Von 10.48 Uhr bis 11 Uhr sind es 12 Minuten. Mit den 34 Minuten danach sind es 46 Minuten, genau 5 Minuten mehr.",
  "zeigen": "Die Probe beginnt 5 Minuten früher und endet gleich. Wie prüfst du die neue Dauer?"
 },
 {
  "abschnitt": "ma-6-mittelwert",
  "abweichend": [
   "9"
  ],
  "art": "zahl",
  "basis": "B",
  "beispiel": "Die Liste 2, 4, 7, 8, 10 hat den Median 7. Wird die 4 durch eine 9 ersetzt, entsteht 2, 7, 8, 9, 10. Der Median ist nun 8.",
  "format": "Schreib nur die Zahl der Kilometer.",
  "frage": "Freiwilliger Zusatz. Fünf Wege sind 14, 6, 18, 9 und 8 km lang. Der kürzeste Weg wird um 5 km verlängert. Wie gross ist danach der Median, also der mittlere Wert der geordneten Liste?",
  "grund": "Der kürzeste Weg misst neu 6 + 5, also 11 km. In der Folge 8, 9, 11, 14, 18 steht die 11 in der Mitte.",
  "hinweis": "9 km liegen vor der Änderung in der Mitte. Ist der verlängerte Weg jetzt kürzer oder länger als 9 km?",
  "passend": [
   "11"
  ],
  "tipp": "Ersetze die alte Länge des kürzesten Wegs und sortiere alle fünf Längen neu.",
  "vergleich": "18 wird zu 20. Der letzte Platz bleibt der letzte. In der Mitte steht weiterhin 11, der Median bleibt gleich.",
  "zeigen": "Der längste der fünf Wege wird nun um 2 km verlängert. Erkläre, wie sich der Median verändert."
 },
 {
  "abschnitt": "mathematik-6-plaene-zusatz",
  "abweichend": [
   "36"
  ],
  "art": "zahl",
  "basis": "B",
  "beispiel": "Ein 10 m mal 6 m grosser Platz hat 60 Quadratmeter. Ist ein Viertel mit Kies bedeckt, sind das 15 Quadratmeter. Ohne Kies bleiben 45 Quadratmeter.",
  "format": "Schreib die Anzahl der Quadratmeter in Ziffern.",
  "frage": "Ein rechteckiger Spielplatz ist 12 m lang und 8 m breit. Drei Achtel seiner Fläche sind mit Sand bedeckt. Wie viele Quadratmeter sind ohne Sand?",
  "grund": "12 mal 8 ergibt 96 Quadratmeter. Ohne Sand bleiben fünf Achtel. Ein Achtel sind 12 Quadratmeter, fünf Achtel sind 60 Quadratmeter.",
  "hinweis": "36 Quadratmeter sind drei Achtel der ganzen Fläche. Welcher Teil ist ohne Sand?",
  "passend": [
   "60"
  ],
  "tipp": "Berechne erst die ganze Fläche. Überlege dann, wie viele Achtel frei bleiben.",
  "vergleich": "Drei Achtel von 96 ergeben 36 Quadratmeter. 36 mit Sand und 60 ohne Sand ergeben zusammen wieder 96 Quadratmeter.",
  "zeigen": "Wie kannst du den Anteil mit Sand zur Kontrolle nutzen?"
 },
 {
  "abschnitt": "ma-6-reihen",
  "abweichend": [
   "657"
  ],
  "art": "zahl",
  "basis": "B",
  "beispiel": "Ein Beutel enthält 75 helle und 45 dunkle Steine. Der andere hat insgesamt gleich viele, aber 80 helle. Weil es 5 helle mehr sind, müssen es 5 dunkle weniger sein. 45 − 5 ergibt 40.",
  "format": "Gib die Anzahl der kleinen Marken in Ziffern ein.",
  "frage": "Es gibt nur grosse und kleine Marken. Zwei Teams sammeln gleich viele Marken. Rot hat 386 grosse und 627 kleine Marken. Blau hat 416 grosse Marken. Wie viele kleine Marken hat Blau?",
  "grund": "416 sind 30 mehr als 386. Für die gleiche Summe braucht Blau 30 kleine Marken weniger. 627 − 30 ergibt 597.",
  "hinweis": "Wenn Blau 30 grosse und auch noch 30 kleine Marken mehr hätte, wären dann beide Summen gleich?",
  "passend": [
   "597"
  ],
  "tipp": "Vergleiche zuerst die Zahlen der grossen Marken. Gleiche den Unterschied bei den kleinen aus.",
  "vergleich": "386 und 627 ergeben 1013. Auch 416 und 597 ergeben 1013. Beide Teams haben gleich viele Marken.",
  "zeigen": "Prüfe beide Teams durch Zusammenzählen."
 },
 {
  "abschnitt": "ma-6-preise",
  "abweichend": [
   "182"
  ],
  "art": "zahl",
  "basis": "A",
  "beispiel": "3 gleich teure Hefte kosten 12 Franken. Eines kostet 4 Franken. Für 7 Hefte bezahle ich 28 Franken und erhalte von 50 Franken 22 zurück.",
  "format": "Schreib das Rückgeld in ganzen Franken als Zahl.",
  "frage": "5 gleich teure Eintritte kosten zusammen 65 Franken. Die Klasse kauft 14 Eintritte zum selben Stückpreis und bezahlt mit 200 Franken. Wie viele Franken erhält sie zurück?",
  "grund": "65 geteilt durch 5 ergibt 13 Franken pro Eintritt. 14 mal 13 sind 182 Franken. Von 200 Franken bleiben 18 Franken übrig.",
  "hinweis": "182 Franken sind der Preis für die 14 Eintritte. Wie viel fehlt von dort bis zum bezahlten Betrag?",
  "passend": [
   "18"
  ],
  "tipp": "Berechne zuerst den Preis eines Eintritts. Rechne danach mit der Grösse der Klasse weiter.",
  "vergleich": "Ein weiterer Eintritt kostet 13 Franken. Von den 18 Franken Rückgeld bleiben 5 Franken, der Betrag reicht.",
  "zeigen": "Ein Kind kommt zusätzlich mit. Reichen die 200 Franken noch? Begründe."
 },
 {
  "abschnitt": "deutsch-1-laute-zusatz",
  "abweichend": [
   "i"
  ],
  "art": "wort",
  "basis": "A",
  "beispiel": "«Nase» und «Nuss» beginnen beide mit dem Laut n. Ich schreibe N.",
  "format": "Schreib nur den ersten Buchstaben.",
  "frage": "Sag «Fisch» und «Feder». Die Wörter fangen gleich an. Welcher Buchstabe passt zum ersten Laut in beiden Wörtern?",
  "grund": "Am Anfang von «Fisch» und «Feder» hörst du f. Beide Wörter beginnen mit F.",
  "hinweis": "Sag «Fisch» ganz langsam. Hörst du vor dem i noch etwas?",
  "passend": [
   "F"
  ],
  "tipp": "Zieh den ersten Laut in beiden Wörtern lang.",
  "vergleich": "Ich höre am Anfang r. Auch «Regen» beginnt so.",
  "zeigen": "Was hörst du bei «Rose» und «Rad» zuerst? Finde noch ein Wort dazu."
 },
 {
  "abschnitt": "deutsch-1-silben-v1",
  "abweichend": [
   "4"
  ],
  "art": "zahl",
  "basis": "A",
  "beispiel": "Bei «To-ma-te» klatsche ich dreimal.",
  "format": "Schreib die Anzahl als Zahl.",
  "frage": "Sag «Lokomotive». Klatsche einmal für jede Silbe. Wie oft klatschst du?",
  "grund": "Lo-ko-mo-ti-ve hat fünf Silben. Jede bekommt einen Klatscher.",
  "hinweis": "Sprich das Ende von «Lokomotive» langsam. Klatsche auch beim leisen e.",
  "passend": [
   "5"
  ],
  "tipp": "Sprich wie ein Roboter. Mach nach jeder Silbe eine kleine Pause.",
  "vergleich": "Bei Me-lo-ne hüpfe ich dreimal.",
  "zeigen": "Kannst du «Melone» in Silben sprechen und dazu hüpfen?"
 },
 {
  "abschnitt": "deutsch-2-nomen-zusatz",
  "abweichend": [
   "Baume"
  ],
  "art": "genau",
  "basis": "B",
  "beispiel": "Aus «eine Maus» wird «viele Mäuse». Das M bleibt gross.",
  "format": "Schreib nur das fehlende Nomen mit grossem Anfangsbuchstaben und ohne Punkt.",
  "frage": "Auf der Wiese steht ein Baum. Ein Jahr später sind es viele. Setze «Baum» in der Mehrzahl ein. «Auf der Wiese stehen jetzt viele …»",
  "grund": "Die Mehrzahl von «Baum» ist «Bäume». Aus au wird äu und hinten kommt ein e dazu.",
  "hinweis": "Sprich die Mehrzahl laut. Hörst du in der Mitte noch au oder klingt es wie in «heute»?",
  "passend": [
   "Bäume"
  ],
  "tipp": "Denk an die Einzahl. Aus au kann in der Mehrzahl äu werden.",
  "vergleich": "Ich sage «Träume». Das au wird auch hier zu äu und am Schluss steht ein e.",
  "zeigen": "Wie verändert sich das Wort «Traum», wenn du von vielen erzählst?"
 },
 {
  "abschnitt": "deutsch-2-ablauf-v1",
  "abweichend": [
   "kocht"
  ],
  "art": "wort",
  "basis": "A",
  "beispiel": "«Bevor Tom malt, holt er Papier.» Zuerst holt Tom Papier.",
  "format": "Schreib nur das fehlende Wort so wie im Text.",
  "frage": "«Bevor Nela die Suppe kocht, schält sie die Rüben.» Was macht Nela zuerst? Ergänze «Zuerst … Nela die Rüben.» mit einem Wort aus der Geschichte.",
  "grund": "Das Kochen steht hinter «bevor». Zuerst schält Nela die Rüben. Erst danach kocht sie die Suppe.",
  "hinweis": "Was muss schon erledigt sein, wenn Nela mit dem Kochen beginnt? Achte auf «bevor».",
  "passend": [
   "schält"
  ],
  "tipp": "Der erste Teil des Satzes kann von etwas erzählen, das erst nachher geschieht.",
  "vergleich": "Zuerst packt Ali den Rucksack. Dann geht er zur Schule.",
  "zeigen": "«Bevor Ali zur Schule geht, packt er den Rucksack.» Wie erzählst du das in der richtigen Reihenfolge?"
 },
 {
  "abschnitt": "deutsch-3-verb-v1",
  "abweichend": [
   "bauen"
  ],
  "art": "wort",
  "basis": "A",
  "beispiel": "Aus «Ben singt» wird «Ben und Ida singen». Im ersten Satz heisst das Verb «singt».",
  "format": "Schreib das Verb genau in der Form für Lina ab.",
  "frage": "Lies «Am Bach baut Lina ein kleines Floss.» Stell dir vor, mehrere Kinder tun das zusammen. Welches Wort aus dem ersten Satz ist das Verb und verändert dabei seine Form?",
  "grund": "Es heisst «Lina baut», aber «die Kinder bauen». Gesucht war die Form «baut» aus dem ersten Satz.",
  "hinweis": "Welche Form steht im Satz mit Lina? Lies den Satz noch einmal mit nur einer Person.",
  "passend": [
   "baut"
  ],
  "tipp": "Setze für Lina «die Kinder» ein und vergleiche beide Sätze Wort für Wort.",
  "vergleich": "Auf dem See schwimmen zwei Enten. «Schwimmt» wird zu «schwimmen».",
  "zeigen": "Wie ändert sich «Auf dem See schwimmt eine Ente», wenn es zwei Enten sind?"
 },
 {
  "abschnitt": "deutsch-3-perspektive-v1",
  "abweichend": [
   "er"
  ],
  "art": "wort",
  "basis": "A",
  "beispiel": "Ein Hase sagt über sich «Ich verstecke mich im Gras.»",
  "format": "Schreib nur das fehlende Fürwort.",
  "frage": "Ein kleiner Drache erzählt allein von sich. Er sagt «… puste heute zum ersten Mal Rauch aus meiner Nase.» Mit welchem persönlichen Fürwort beginnt sein Satz?",
  "grund": "Der Drache meint sich selbst. Zur Form «puste» und zu «meiner Nase» passt «Ich».",
  "hinweis": "Spricht jemand über den Drachen oder spricht der Drache selbst? Überprüfe auch die Form «puste».",
  "passend": [
   "Ich"
  ],
  "tipp": "Stell dir vor, du bist der Drache. Beginne so, wie du auch von dir selbst erzählst.",
  "vergleich": "Der Igel sagt «Ich suche mein Nest.» Ich ändere auch das Verb und das Wort vor «Nest».",
  "zeigen": "Wie erzählt ein Igel selbst den Satz «Der Igel sucht sein Nest»?"
 },
 {
  "abschnitt": "deutsch-3-wortbau-v1",
  "abweichend": [
   "Tasche",
   "eine Tasche",
   "die Tasche"
  ],
  "art": "wort",
  "basis": "A",
  "beispiel": "Ein Regenmantel ist ein Mantel. «Regen» sagt genauer, wofür er gut ist.",
  "format": "Schreib nur das Grundwort ohne Artikel.",
  "frage": "Ein Kind hat eine «Taschenlampe» dabei. Welches Grundwort am Ende sagt dir, was für ein Gegenstand das ist?",
  "grund": "Eine Taschenlampe ist eine Lampe, die man leicht mitnehmen kann. «Lampe» ist das Grundwort.",
  "hinweis": "Überlege, ob du damit etwas trägst oder etwas beleuchtest. Welcher Teil nennt den Gegenstand selbst?",
  "passend": [
   "Lampe",
   "eine Lampe",
   "die Lampe"
  ],
  "tipp": "Trenne das lange Wort in zwei Teile und lies den letzten Teil für sich.",
  "vergleich": "Eine Schuhbürste ist eine Bürste für Schuhe. Unter einem Bürstenschuh stelle ich mir einen Schuh mit Borsten vor.",
  "zeigen": "Was unterscheidet eine «Schuhbürste» vom erfundenen «Bürstenschuh»? Erkläre es mit den beiden Grundwörtern."
 },
 {
  "abschnitt": "deutsch-4-hinweis-v1",
  "abweichend": [
   "gelb",
   "gelben",
   "gelbes",
   "im gelben Boot"
  ],
  "art": "wort",
  "basis": "A",
  "beispiel": "«Auf der Bank liegt ein Schal. Unter der Bank steht ein Korb.» Der Text nennt den Korb unter der Bank.",
  "format": "Schreib die Farbe als ein Wort.",
  "frage": "«Am Steg liegen ein gelbes und ein blaues Boot. Im blauen Boot steht ein Eimer. Am Ufer wartet Leo.» Welche Farbe hat laut Text das Boot mit dem Eimer?",
  "grund": "«Im blauen Boot steht ein Eimer» nennt die Farbe direkt. Wo Leo einsteigen will, verrät der Text nicht.",
  "hinweis": "Der erste Satz nennt zwei Farben. Lies die Stelle noch einmal, in der auch der Eimer vorkommt.",
  "passend": [
   "blau",
   "blauen",
   "blaues",
   "im blauen Boot"
  ],
  "tipp": "Suche das Wort «Eimer» und lies den ganzen Satz, in dem es steht.",
  "vergleich": "Ich weiss nur, dass Tara hinläuft. Sie könnte den Ball auch aufheben.",
  "zeigen": "«Neben dem Tor liegt ein Ball. Tara läuft darauf zu.» Ist sicher, dass Tara den Ball schiessen wird? Begründe."
 },
 {
  "abschnitt": "deutsch-4-zeit-v1",
  "abweichend": [
   "läuft"
  ],
  "art": "wort",
  "basis": "A",
  "beispiel": "Bei «Ein Vogel fliegt» wird aus «fliegt» im Präteritum «flog».",
  "format": "Schreib nur die passende Form von «laufen».",
  "frage": "«Es wurde dunkel. Ein Fuchs … lautlos über den Weg.» Setze «laufen» im Präteritum ein, damit beide Sätze in derselben Zeit stehen.",
  "grund": "Die Erzählform von «laufen» heisst bei einem Fuchs «lief». Sie passt zu «wurde» im ersten Satz.",
  "hinweis": "Vergleiche «Es wird dunkel» mit «Es wurde dunkel». In welcher Zeit soll der Fuchs den Weg überqueren?",
  "passend": [
   "lief"
  ],
  "tipp": "Denk an die Erzählform mit «gestern». Bei diesem Verb verändert sich der Laut in der Mitte.",
  "vergleich": "Zwei Füchse liefen lautlos über den Weg. Bei mehreren Füchsen kommt «en» dazu.",
  "zeigen": "Wie geht der Satz mit zwei Füchsen und demselben Verb in der Vergangenheit?"
 },
 {
  "abschnitt": "deutsch-5-fakten-zusatz",
  "abweichend": [
   "10"
  ],
  "art": "zahl",
  "basis": "A",
  "beispiel": "«Wir haben neun Giesskannen» kann ich nachzählen. «Die rote ist am schönsten» ist ein Urteil.",
  "format": "Schreib die überprüfbare Anzahl der Bänke in Ziffern.",
  "frage": "Eine Reporterin notiert «Im Park stehen sechs Bänke. Ich wünsche mir dort zehn Bänke. Meine Lieblingsbank ist die dritte am Weg.» Welche Anzahl kann sie durch Zählen vor Ort als Tatsache prüfen?",
  "grund": "Die sechs vorhandenen Bänke lassen sich zählen. Die zehn Bänke sind ein Wunsch. Welche Bank die Reporterin am liebsten mag, weiss nur sie.",
  "hinweis": "Welche Zahl nennt einen Wunsch? Kannst du diesen Wunsch prüfen, indem du die vorhandenen Bänke zählst?",
  "passend": [
   "6"
  ],
  "tipp": "Unterscheide, was schon im Park steht, von dem, was die Reporterin gern hätte.",
  "vergleich": "«Hier stehen acht Regale» prüfe ich durch Zählen. «Hier ist es herrlich» beschreibt meinen Eindruck.",
  "zeigen": "Erfinde zu einer Bibliothek eine prüfbare Aussage und eine Meinung. Wie prüfst du die Aussage?"
 },
 {
  "abschnitt": "deutsch-5-bezug-v1",
  "abweichend": [
   "Wir warten weil der Bus Verspätung hat.",
   "Wir warten weil, der Bus Verspätung hat."
  ],
  "art": "genau",
  "basis": "B",
  "beispiel": "«Die Katze schläft, weil sie müde ist.» Das Komma trennt den Hauptsatz vom Grund.",
  "format": "Schreib den ganzen Satz mit Komma und Punkt. Achte auf die Grossschreibung.",
  "frage": "Schreibe «Wir warten weil der Bus Verspätung hat.» mit dem fehlenden Komma ab. Lass alle Wörter in dieser Reihenfolge stehen.",
  "grund": "«Wir warten» ist der Hauptsatz. Mit «weil» beginnt der Nebensatz, der die Verspätung als Grund nennt. Davor steht das Komma.",
  "hinweis": "Welches Wort leitet den Grund ein? Prüfe, ob das Komma direkt vor diesem Wort steht.",
  "passend": [
   "Wir warten, weil der Bus Verspätung hat."
  ],
  "tipp": "Trenne in Gedanken die Handlung von der Antwort auf «Warum?».",
  "vergleich": "«Weil der Bus Verspätung hat, warten wir.» Jetzt steht das Komma nach dem ganzen Nebensatz.",
  "zeigen": "Wie setzt du das Komma, wenn der Satz mit dem Grund beginnt? Stelle die Wörter passend um."
 },
 {
  "abschnitt": "deutsch-6-quellen-zusatz",
  "abweichend": [
   "Aula",
   "in der Aula",
   "die Aula"
  ],
  "art": "wort",
  "basis": "A",
  "beispiel": "Ein alter Stundenplan nennt Raum 8. Die Lehrerin ändert den Raum für diese Stunde auf Raum 5. Ich trage Raum 5 ein.",
  "format": "Schreib nur den Raum aus der gültigen Mitteilung.",
  "frage": "Im Probenplan vom Montag steht «Treffpunkt Aula». Am Mittwoch schreibt die Chorleitung «Korrektur für dieselbe Probe. Treffpunkt neu im Musikzimmer.» Auf einem undatierten Zettel steht «Hof». Welcher Treffpunkt gilt?",
  "grund": "Die Chorleitung korrigiert am Mittwoch den Treffpunkt genau dieser Probe auf Musikzimmer. Beim Zettel fehlen Datum und Bezug.",
  "hinweis": "Prüfe, ob die Chorleitung die Angabe vom Montag ausdrücklich ersetzt hat.",
  "passend": [
   "Musikzimmer",
   "im Musikzimmer",
   "das Musikzimmer"
  ],
  "tipp": "Achte darauf, von wem die Änderung stammt und für welche Probe sie gilt.",
  "vergleich": "Ich frage die Chorleitung, ob sie den Treffpunkt für genau diese Probe nochmals geändert hat.",
  "zeigen": "Jemand erzählt später, die Probe sei nun draussen. Was klärst du vor dem Weitergeben?"
 },
 {
  "abschnitt": "deutsch-6-sicht-v1",
  "abweichend": [
   "erwartet"
  ],
  "art": "wort",
  "basis": "A",
  "beispiel": "«Noah gähnt. Vielleicht ist er müde.» Das Wort «vielleicht» markiert die Deutung.",
  "format": "Schreib das Signalwort aus dem Text ab.",
  "frage": "«Mira schaut dreimal zur Tür. Vermutlich erwartet sie Besuch.» Welches einzelne Wort zeigt ausdrücklich, dass der zweite Satz eine Vermutung ist?",
  "grund": "«Vermutlich» zeigt, dass der Besuch eine mögliche Erklärung ist. Die Blicke zur Tür allein beweisen keinen Besuch.",
  "hinweis": "Welches Wort könntest du durch «vielleicht» ersetzen, ohne die Handlung auszutauschen?",
  "passend": [
   "Vermutlich"
  ],
  "tipp": "Prüfe, welches Wort den Grad der Sicherheit verändert, wenn du es weglässt.",
  "vergleich": "Vielleicht ist es der Person zu warm. Möglicherweise möchte sie ein Geräusch von draussen besser hören.",
  "zeigen": "«Jemand öffnet das Fenster.» Ergänze zwei verschiedene mögliche Gründe, ohne sie als Tatsache darzustellen."
 },
 {
  "abschnitt": "englisch-3-farbe-v1",
  "abweichend": [
   "gelb",
   "gelbe"
  ],
  "art": "wort",
  "basis": "A",
  "beispiel": "Bei «Find the red ball» suche ich einen roten Ball. Die Farbe ist Rot.",
  "format": "Schreib nur das deutsche Farbwort.",
  "frage": "Auf der Schatzkarte steht «Find the green box.» Welche Farbe suchst du? Nenne auf Deutsch die Farbe allein oder ergänze «die … Kiste».",
  "grund": "«Green» bedeutet grün. Im Auftrag beschreibt es die Farbe der Kiste.",
  "hinweis": "Gelb heisst auf Englisch «yellow». Welches Farbwort steht auf der Karte vor «box»?",
  "passend": [
   "grün",
   "gruen",
   "grüne",
   "gruene"
  ],
  "tipp": "Denk an «green grass». Welche Farbe hat frisches Gras oft?",
  "vergleich": "Ich sage «Find the green ball.» Ich setze die Farbe vor den Gegenstand.",
  "zeigen": "Wie bittest du ein anderes Kind auf Englisch, einen grünen Ball zu finden?"
 },
 {
  "abschnitt": "englisch-3-gruss-v1",
  "abweichend": [
   "Good night",
   "night"
  ],
  "art": "wort",
  "basis": "A",
  "beispiel": "Nach dem Mittag begrüsse ich meine Nachbarin mit «Good afternoon!»",
  "format": "Schreib den ganzen Gruss auf Englisch in zwei Wörtern.",
  "frage": "Um acht Uhr abends kommt dein Gast an. Wie sagst du «Guten Abend» auf Englisch? Beginne mit «Good».",
  "grund": "«Evening» bedeutet Abend. Mit «Good evening!» heisst du deinen Gast am Abend willkommen.",
  "hinweis": "«Good night» passt zum Abschied vor dem Schlafen. Dein Gast kommt gerade erst an. Wie begrüsst du ihn?",
  "passend": [
   "Good evening"
  ],
  "tipp": "Suche das englische Wort für den Abend. Es beginnt mit e.",
  "vergleich": "Ich sage «Good night!» Das ist ein Wunsch für die Nacht.",
  "zeigen": "Was sagst du, wenn du später schlafen gehst und dich für die Nacht verabschiedest?"
 },
 {
  "abschnitt": "englisch-4-zahl-v1",
  "abweichend": [
   "60"
  ],
  "art": "zahl",
  "basis": "A",
  "beispiel": "«Fourteen pencils» sind 14 Bleistifte. «Forty pencils» wären 40.",
  "format": "Schreib nur die Anzahl der Aufkleber in Ziffern.",
  "frage": "Beim Basteln bittet die Gruppe um Material. «We need sixteen stickers and six cards.» Wie viele Aufkleber braucht die Gruppe? «Stickers» sind Aufkleber.",
  "grund": "«Sixteen» heisst sechzehn. «Six» bezieht sich auf die Karten, die hier nicht mitgezählt werden.",
  "hinweis": "Sprich «sixteen» und «sixty» langsam. Welches Wort endet auf «teen»?",
  "passend": [
   "16"
  ],
  "tipp": "Suche das Zahlwort direkt vor «stickers». Die Endung «teen» weist hier auf eine Zahl zwischen 12 und 20 hin.",
  "vergleich": "Ich bestelle 18 Perlen und 8 Schnüre. Ich lese jede Zahl zusammen mit dem Wort danach.",
  "zeigen": "Was bestellst du mit «eighteen beads and eight strings», wenn «beads» Perlen und «strings» Schnüre sind?"
 },
 {
  "abschnitt": "englisch-4-lage-v1",
  "abweichend": [
   "unter",
   "unter der Uhr"
  ],
  "art": "wort",
  "basis": "A",
  "beispiel": "«The cup is on the table» heisst «Die Tasse steht auf dem Tisch». «On» verrät den Ort.",
  "format": "Schreib nur das fehlende deutsche Wort.",
  "frage": "Eine Nachricht lautet «The key is behind the clock.» Ergänze den Ort auf Deutsch. «Der Schlüssel liegt … der Uhr.»",
  "grund": "«Behind» bedeutet hinter. Von vorne gesehen kann die Uhr den Schlüssel verdecken.",
  "hinweis": "«Unter» heisst «under». Lies noch einmal, welches Wort im Satz vor «the clock» steht.",
  "passend": [
   "hinter",
   "hinter der Uhr"
  ],
  "tipp": "Stell dir zwei Personen in einer Reihe vor. «Behind» beschreibt den Platz der zweiten Person im Verhältnis zur ersten.",
  "vergleich": "Ich stelle das Buch auf und lege den Stift dahinter. Von vorne ist er verdeckt.",
  "zeigen": "Wie versteckst du einen Stift, wenn es heisst «Put the pen behind the book»?"
 },
 {
  "abschnitt": "englisch-5-help-zusatz",
  "abweichend": [
   "rechts",
   "nach rechts",
   "rechte Seite",
   "zur rechten Seite"
  ],
  "art": "wort",
  "basis": "B",
  "beispiel": "«Go straight, then turn right» führt von unten kommend erst nach oben und dann nach rechts.",
  "format": "Schreib die Richtung auf Deutsch mit einem Wort.",
  "frage": "Auf dem Plan zeigt dein erster Pfeil nach oben. Die Anweisung lautet «Go straight to the tree, then turn left.» In welche Richtung auf dem Blatt zeichnest du den Pfeil direkt nach dem Baum?",
  "grund": "Vom unteren Blattrand aus führt «go straight» geradeaus zum Baum. «Turn left» ist die Linkskurve.",
  "hinweis": "Vergleiche «left» und «right». Halte den Finger so auf den Plan, dass er zuerst nach oben zeigt.",
  "passend": [
   "links",
   "nach links",
   "linke Seite",
   "zur linken Seite"
  ],
  "tipp": "Teile den Weg bei «then». Der zweite Teil sagt, wie du am Baum abbiegst.",
  "vergleich": "Ich drehe eine Spielfigur so, dass sie zum unteren Blattrand schaut. Ihre linke Hand zeigt nun zum rechten Blattrand.",
  "zeigen": "Du blickst auf dem Plan nach unten und hörst «Turn left». Wohin zeigt dein Pfeil danach auf dem Blatt?"
 },
 {
  "abschnitt": "englisch-5-days-zusatz",
  "abweichend": [
   "Donnerstag",
   "am Donnerstag",
   "Do",
   "donnerstags"
  ],
  "art": "wort",
  "basis": "A",
  "beispiel": "Bei «Swimming on Saturday at half past ten in the morning» notiere ich Samstag, 10.30 Uhr.",
  "format": "Schreib nur den deutschen Wochentag.",
  "frage": "Ein Programm meldet «Choir on Wednesday at half past six in the evening.» Du hast 18.30 Uhr schon notiert. Welchen Wochentag trägst du auf Deutsch dazu ein?",
  "grund": "«Wednesday» ist Mittwoch. «Half past six in the evening» bestätigt die notierte Uhrzeit 18.30 Uhr.",
  "hinweis": "Donnerstag heisst «Thursday». Lies den Tag direkt nach «on» erneut.",
  "passend": [
   "Mittwoch",
   "am Mittwoch",
   "Mi",
   "mittwochs"
  ],
  "tipp": "Sprich die Woche ab Montag auf Englisch. «Wednesday» kommt direkt nach «Tuesday».",
  "vergleich": "Ich notiere Tanzen am Donnerstag um 19.30 Uhr. Eine halbe Stunde nach sieben am Abend ist halb acht.",
  "zeigen": "Wie notierst du «Dance on Thursday at half past seven in the evening» mit Tag und Uhrzeit?"
 },
 {
  "abschnitt": "englisch-6-ausnahme-v1",
  "abweichend": [
   "Donnerstag",
   "am Donnerstag",
   "Do",
   "donnerstags"
  ],
  "art": "wort",
  "basis": "A",
  "beispiel": "«We train every day except Sunday» nimmt den Sonntag vom täglichen Training aus.",
  "format": "Schreib nur den deutschen Wochentag.",
  "frage": "«The library closes at five every school day except Friday. On Friday it closes at three.» An welchem Schultag gilt die allgemeine Schliesszeit nicht? Antworte auf Deutsch.",
  "grund": "«Except Friday» heisst ausser am Freitag. Am Freitag schliesst die Bibliothek schon um drei statt um fünf.",
  "hinweis": "«Thursday» wäre Donnerstag. Prüfe, welchen Tag das Schild nach «except» nennt.",
  "passend": [
   "Freitag",
   "am Freitag",
   "Fr",
   "freitags"
  ],
  "tipp": "Suche erst die Regel, dann die Ausnahme. Im zweiten Satz wird der gesuchte Tag wiederholt.",
  "vergleich": "Die Regel für zwölf Uhr gilt am Montag nicht. Ob es dann zu einer anderen Zeit Essen gibt, steht nicht da.",
  "zeigen": "«Lunch is at twelve every day except Monday.» Was weisst du für Montag und was bleibt offen?"
 },
 {
  "abschnitt": "englisch-6-zeitfolge-v1",
  "abweichend": [
   "opened"
  ],
  "art": "wort",
  "basis": "A",
  "beispiel": "«Before we ate, we cooked.» Das erste Ereignis erkenne ich an «cooked». Wir kochten vor dem Essen.",
  "format": "Tippe genau ein englisches Verb aus der Geschichte ein.",
  "frage": "«Before we opened the box, we washed our hands. Then we painted the lid.» Welche Handlung kam zuerst? Schreibe das englische Verb dieser Handlung in der Form aus dem Text ab.",
  "grund": "«Before we opened the box» ordnet das Händewaschen vor dem Öffnen ein. Das Verb für diese erste Handlung ist «washed».",
  "hinweis": "Lies den Anfang mit «bevor». Was hatten die Kinder schon getan, als sie die Schachtel öffneten?",
  "passend": [
   "washed"
  ],
  "tipp": "Die erste erwähnte Handlung muss nicht zeitlich die erste sein. Suche den Satzteil nach dem Komma.",
  "vergleich": "«First I fed the cat. Then I left.» Ich beginne mit dem Füttern.",
  "zeigen": "Wie erzählst du «Before I left, I fed the cat» in zeitlicher Reihenfolge auf Englisch?"
 },
 {
  "abschnitt": "franzoesisch-3-gruss-v1",
  "abweichend": [
   "Bruder",
   "der Bruder",
   "ihr Bruder",
   "sein Bruder",
   "Lous Bruder"
  ],
  "art": "wort",
  "basis": "B",
  "beispiel": "«Voici ma mère» heisst «Hier ist meine Mutter».",
  "format": "Schreib das deutsche Wort für die Person in der Familie.",
  "frage": "Im Fotoalbum zeigt Lou auf ein Mädchen. «Voici ma sœur.» Wie ist das Mädchen mit Lou verwandt? Ergänze auf Deutsch «Das ist Lous …»",
  "grund": "«Ma sœur» heisst meine Schwester. Auf dem Bild zeigt Lou also die eigene Schwester.",
  "hinweis": "«Mon frère» wäre mein Bruder. Welches Wort steht hier hinter «ma»?",
  "passend": [
   "Schwester",
   "die Schwester",
   "ihre Schwester",
   "seine Schwester",
   "Lous Schwester"
  ],
  "tipp": "«Voici» heisst «Hier ist». Achte auf das Familienwort am Ende.",
  "vergleich": "Ich sage «Voici ma sœur.» Das Wort «ma» sagt, dass es meine Schwester ist.",
  "zeigen": "Wie stellst du deine Schwester auf Französisch mit «Voici» vor?"
 },
 {
  "abschnitt": "franzoesisch-3-animaux-zusatz",
  "abweichend": [
   "Hund",
   "ein Hund",
   "der Hund"
  ],
  "art": "wort",
  "basis": "A",
  "beispiel": "«Dessine un lapin gris» ist der Auftrag, ein graues Kaninchen zu zeichnen.",
  "format": "Schreib nur den deutschen Tiernamen in der Einzahl ohne Farbe.",
  "frage": "Dein Malauftrag heisst «Dessine un chat blanc.» «Dessine» heisst zeichne, «blanc» heisst weiss. Welches Tier soll auf dein Blatt?",
  "grund": "«Un chat» ist eine Katze. Das Wort «blanc» dahinter beschreibt ihre Farbe.",
  "hinweis": "Hund heisst auf Französisch «chien». Suche im Auftrag das Wort direkt nach «un».",
  "passend": [
   "Katze",
   "eine Katze",
   "die Katze",
   "Kater",
   "ein Kater",
   "der Kater"
  ],
  "tipp": "Sprich «chat» laut. Denk an das Tier, das «miaou» macht.",
  "vergleich": "Ich zeichne wieder eine Katze. Ihr Fell wird diesmal schwarz.",
  "zeigen": "Was änderst du an deinem Bild bei «Dessine un chat noir», wenn «noir» schwarz heisst?"
 },
 {
  "abschnitt": "franzoesisch-4-gout-zusatz",
  "abweichend": [
   "Bananen",
   "Banane",
   "die Bananen",
   "die Banane"
  ],
  "art": "wort",
  "basis": "A",
  "beispiel": "«J’aime les fraises» bedeutet «Ich mag Erdbeeren».",
  "format": "Schreib die Frucht auf Deutsch als ein Wort.",
  "frage": "Am Fruchtstand sagt Noé «J’aime les pommes, mais je n’aime pas les bananes.» «Mais» heisst aber. Welches Obst mag Noé laut diesem Satz?",
  "grund": "«Les pommes» sind Äpfel. Noé mag sie. «Je n’aime pas» zeigt, dass Noé die Bananen nicht mag.",
  "hinweis": "Prüfe, bei welcher Frucht das kleine Wort «pas» steht. Dort verneint Noé eine Vorliebe.",
  "passend": [
   "Äpfel",
   "Apfel",
   "Aepfel",
   "die Äpfel",
   "den Apfel",
   "einen Apfel"
  ],
  "tipp": "Suche die Frucht gleich nach «J’aime». Das bedeutet «Ich mag».",
  "vergleich": "Ich sage «J’aime les bananes.» Ich brauche hier keine Verneinung.",
  "zeigen": "Wie sagst du auf Französisch, dass du Bananen magst? Verwende die Wörter aus dem Satz."
 },
 {
  "abschnitt": "franzoesisch-4-ecole-zusatz",
  "abweichend": [
   "cahier",
   "ton cahier",
   "un cahier",
   "le cahier"
  ],
  "art": "wort",
  "basis": "A",
  "beispiel": "Bei «Prends ta règle, puis trace un trait» nehme ich zuerst das Lineal. Das Nomen ist «règle».",
  "format": "Schreib nur das französische Nomen ohne Begleiter.",
  "frage": "Die Klasse hört «Prends ton crayon, puis ouvre ton cahier.» «Puis» heisst dann. Welchen Gegenstand nimmst du zuerst? Schreibe den französischen Namen aus dem Auftrag ab.",
  "grund": "«Prends ton crayon» fordert dich auf, den Bleistift zu nehmen. Erst danach öffnest du das Heft.",
  "hinweis": "Das Heft kommt im Teil nach «puis» vor. Welche Sache nennt die Lehrperson davor?",
  "passend": [
   "crayon",
   "ton crayon",
   "un crayon",
   "le crayon"
  ],
  "tipp": "«Prends» heisst «Nimm». Suche im ersten Teil das Wort nach «ton».",
  "vergleich": "Ich öffne zuerst das Buch und lese dann die Seite. «Puis» trennt die beiden Schritte.",
  "zeigen": "«Ouvre ton livre, puis lis la page.» «Lis la page» heisst lies die Seite. Was machst du in welcher Reihenfolge?"
 },
 {
  "abschnitt": "franzoesisch-4-semaine-zusatz",
  "abweichend": [
   "November",
   "im November",
   "Nov"
  ],
  "art": "wort",
  "basis": "B",
  "beispiel": "«Mars» ist März und «juin» ist Juni. Im gleichen Jahr liegt der März früher.",
  "format": "Schreib den früheren Monatsnamen auf Deutsch.",
  "frage": "Auf einer Karte steht «novembre», auf einer anderen «février». Welcher dieser Monate liegt im selben Kalenderjahr früher?",
  "grund": "«Février» ist der zweite Monat, Februar. «Novembre» ist der elfte Monat, November. Der zweite kommt zuerst.",
  "hinweis": "Beginne im Januar. Welche Nummer hat der November in der Monatsreihe?",
  "passend": [
   "Februar",
   "im Februar",
   "Feb"
  ],
  "tipp": "Sprich die ersten Monate auf Französisch. «Janvier» ist Januar. Was kommt danach?",
  "vergleich": "Jetzt liegt November 2027 früher. Ich vergleiche zuerst die Jahre und erst danach die Monate.",
  "zeigen": "Was ändert sich, wenn du «novembre 2027» und «février 2028» auf einem Zeitstrahl einordnest?"
 },
 {
  "abschnitt": "franzoesisch-5-menge-v1",
  "abweichend": [
   "7"
  ],
  "art": "zahl",
  "basis": "A",
  "beispiel": "«Dix-neuf cahiers» sind 19 Hefte. Ich höre zehn und neun in einem Zahlwort.",
  "format": "Schreib nur die Anzahl der Karten in Ziffern.",
  "frage": "Am Kiosk steht «Il reste dix-sept cartes et sept enveloppes.» «Il reste» bedeutet hier «es sind noch da». Wie viele Karten gibt es noch? «Enveloppes» sind Umschläge.",
  "grund": "«Dix-sept» bedeutet siebzehn. Die sieben Umschläge sind eine andere Menge.",
  "hinweis": "«Sept» allein steht vor den Umschlägen. Welcher Teil steht bei den Karten noch vor «sept»?",
  "passend": [
   "17"
  ],
  "tipp": "Lies das ganze Zahlwort mit Bindestrich vor «cartes». «Dix» heisst zehn.",
  "vergleich": "Es sind 18 Stifte. Ich verbinde «dix» für zehn mit «huit» für acht.",
  "zeigen": "Wie viele Stifte sind bei «dix-huit crayons» gemeint und wie erkennst du das?"
 },
 {
  "abschnitt": "franzoesisch-5-ville-zusatz",
  "abweichend": [
   "links",
   "nach links"
  ],
  "art": "wort",
  "basis": "A",
  "beispiel": "«Après la gare, tourne à gauche» heisst «Biege nach dem Bahnhof links ab».",
  "format": "Schreib nur das Richtungswort auf Deutsch.",
  "frage": "«Va tout droit. Après la poste, tourne à droite.» «La poste» ist die Post. Du gehst zuerst geradeaus. Ergänze auf Deutsch «Nach der Post biege ich nach … ab.»",
  "grund": "«Après la poste» legt den Ort der Kurve fest. «À droite» bedeutet nach rechts.",
  "hinweis": "«À gauche» bedeutet links. Vergleiche diese Wendung mit dem Ende der Wegbeschreibung.",
  "passend": [
   "rechts",
   "nach rechts"
  ],
  "tipp": "«Tout droit» sagt, wie du beginnst. Erst das Wort nach «à» beschreibt die Kurve.",
  "vergleich": "«Après la gare, tourne à droite.» Ich nenne zuerst den Ort, dann die Richtung.",
  "zeigen": "Wie sagst du auf Französisch, dass jemand nach dem Bahnhof rechts abbiegen soll?"
 },
 {
  "abschnitt": "franzoesisch-6-verneinung-v1",
  "abweichend": [
   "Samstag",
   "am Samstag",
   "Samstagmorgen",
   "am Samstagmorgen",
   "Sa",
   "samstags"
  ],
  "art": "wort",
  "basis": "A",
  "beispiel": "«Je ne viens pas lundi. Je viens mardi.» Am Montag komme ich nicht. Ich komme am Dienstag.",
  "format": "Schreib den Wochentag auf Deutsch.",
  "frage": "Im Sportchat steht «Nous ne jouons pas samedi. Nous jouons dimanche matin.» An welchem Wochentag findet das Spiel laut Nachricht statt?",
  "grund": "«Ne jouons pas» verneint das Spielen am Samstag. «Dimanche matin» nennt den Sonntagmorgen als Spieltermin.",
  "hinweis": "Achte darauf, welche Tagesangabe zu «ne … pas» gehört. Dieser Termin fällt weg.",
  "passend": [
   "Sonntag",
   "am Sonntag",
   "Sonntagmorgen",
   "am Sonntagmorgen",
   "So",
   "sonntags"
  ],
  "tipp": "Lies beide Sätze. Der zweite nennt den Spieltag und die Tageszeit.",
  "vergleich": "Ich streiche den Termin am Dienstag und trage den Kurs für Donnerstagabend ein.",
  "zeigen": "Was würdest du bei «Le cours n’est pas mardi. Il est jeudi soir» im Kalender ändern? «Le cours» ist der Kurs."
 },
 {
  "abschnitt": "franzoesisch-6-meteo-zusatz",
  "abweichend": [
   "regnet",
   "es regnet",
   "weil es regnet"
  ],
  "art": "wort",
  "basis": "B",
  "beispiel": "«Je lis dehors parce qu’il fait beau» bedeutet «Ich lese draussen, weil das Wetter schön ist».",
  "format": "Schreib nur das fehlende deutsche Verb.",
  "frage": "«Je ferme la fenêtre parce qu’il neige.» «Je ferme la fenêtre» bedeutet «Ich schliesse das Fenster». Ergänze den genannten Grund auf Deutsch «Ich schliesse das Fenster, weil es …»",
  "grund": "«Il neige» heisst «es schneit». Der Schneefall ist der genannte Grund für das Schliessen des Fensters.",
  "hinweis": "«Es regnet» heisst «il pleut». Welches Wetterwort steht hinter «parce qu’il»?",
  "passend": [
   "schneit",
   "es schneit",
   "weil es schneit"
  ],
  "tipp": "«Parce que» leitet den Grund ein. Denk an «la neige», den Schnee.",
  "vergleich": "«Je mets mes bottes parce qu’il pleut.» Vor «il» wird aus «parce que» die Form «parce qu’».",
  "zeigen": "Wie verbindest du «Je mets mes bottes» und «Il pleut» auf Französisch, wenn der Regen der Grund ist?"
 },
 {
  "abschnitt": "nmg-1-sinn-v1",
  "abweichend": [
   "Biene",
   "die Biene",
   "eine Biene"
  ],
  "art": "wort",
  "basis": "B",
  "beispiel": "Eine Maus und ein Igel sind im Laub. Ein Vogel ist im Nest. Beim Igel im Laub ist die Maus.",
  "format": "Schreibe den Namen des Tiers.",
  "frage": "Auf dem Bild sitzt ein Käfer auf dem Ast. Die Biene sitzt auf dem Blatt. Auf dem Ast ist auch eine Raupe. Welches andere Tier sitzt beim Käfer auf dem Ast?",
  "grund": "Käfer und Raupe sitzen beide auf dem Ast. Die Biene sitzt auf dem Blatt.",
  "hinweis": "Wo sitzt die Biene? Suche das Tier, das seinen Platz mit dem Käfer teilt.",
  "passend": [
   "Raupe",
   "die Raupe",
   "eine Raupe"
  ],
  "tipp": "Suche in den ersten drei Sätzen das Wort «Ast».",
  "vergleich": "Nun ist die Biene bei der Raupe. Beide sind auf dem Blatt.",
  "zeigen": "Die Raupe kriecht auf das Blatt. Wer ist jetzt bei ihr? Erkläre es."
 },
 {
  "abschnitt": "nmg-1-pflanze-v1",
  "abweichend": [
   "Abend",
   "am Abend",
   "abends"
  ],
  "art": "wort",
  "basis": "A",
  "beispiel": "Morgens ist Gras nass. Mittags ist es trocken. Das nasse Gras passt zum Morgen.",
  "format": "Schreibe die Tageszeit.",
  "frage": "Am Morgen steht der Klee gerade. Am Mittag hängt er. Am Abend steht er wieder gerade. Wann hängt der Klee?",
  "grund": "Nur für den Mittag steht da, dass der Klee hängt.",
  "hinweis": "Lies den letzten Satz über den Klee. Hängt er dann noch?",
  "passend": [
   "Mittag",
   "am Mittag",
   "mittags"
  ],
  "tipp": "Suche den Satz mit «hängt».",
  "vergleich": "Am Morgen und am Abend steht er gerade.",
  "zeigen": "Zu welchen zwei Zeiten sieht der Klee gleich aus? Beschreibe ihn."
 },
 {
  "abschnitt": "nmg-2-wasser-v1",
  "abweichend": [
   "9"
  ],
  "art": "zahl",
  "basis": "B",
  "beispiel": "Ein Boot liegt um 11 Uhr still. Um 12 und um 13 Uhr fährt es. Ich sehe es zuerst um 12 Uhr fahren.",
  "format": "Schreibe nur die Stundenzahl in Ziffern.",
  "frage": "Ein Windrad steht um 7 Uhr still. Um 8 und um 9 Uhr dreht es sich. Um 10 Uhr steht es still. Um wie viel Uhr siehst du es zum ersten Mal drehen?",
  "grund": "Um 7 Uhr steht das Rad noch still. Die erste beobachtete Drehung ist um 8 Uhr.",
  "hinweis": "Das Rad dreht sich um 9 Uhr. Was macht es bei der Beobachtung davor?",
  "passend": [
   "8"
  ],
  "tipp": "Beginne beim frühesten Eintrag und suche die erste Bewegung.",
  "vergleich": "Das ist offen. Ich kenne nur die beiden Beobachtungen. Dazwischen könnte es stillgestanden haben.",
  "zeigen": "Hat sich das Rad von 8 bis 9 Uhr ohne Pause gedreht? Was weisst du?"
 },
 {
  "abschnitt": "nmg-2-karte-v1",
  "abweichend": [
   "Schule",
   "an der Schule",
   "die Schule",
   "der Schule"
  ],
  "art": "wort",
  "basis": "A",
  "beispiel": "Ein Weg führt von A über B und C nach D. Zurück komme ich nach C an B vorbei.",
  "format": "Nenne den Ort nach dem Laden auf dem Rückweg.",
  "frage": "Auf dem Plan gehst du von der Post an der Schule, am Brunnen und am Laden vorbei zum Bahnhof. Auf demselben Weg gehst du zurück. Woran kommst du nach dem Laden als Nächstes vorbei?",
  "grund": "Zurück geht es vom Bahnhof zum Laden und dann zum Brunnen. Die Schule kommt danach.",
  "hinweis": "Was liegt auf dem Hinweg zwischen Schule und Laden? Auch zurück kommst du dort vorbei.",
  "passend": [
   "Brunnen",
   "am Brunnen",
   "der Brunnen",
   "dem Brunnen"
  ],
  "tipp": "Lies die Orte ab dem Bahnhof rückwärts.",
  "vergleich": "Ich zeichne Bahnhof, Laden, Brunnen, Schule und Post und verbinde sie in dieser Reihenfolge.",
  "zeigen": "Wie könntest du den ganzen Rückweg mit Pfeilen zeigen?"
 },
 {
  "abschnitt": "nmg-3-schatten-v1",
  "abweichend": [
   "8"
  ],
  "art": "zahl",
  "basis": "B",
  "beispiel": "Ein Schatten wird von 11 cm auf 7 cm kürzer. Von 7 bis 11 fehlen 4 cm. Das ist die Abnahme.",
  "format": "Tippe die Anzahl Zentimeter in Ziffern ein.",
  "frage": "Auf einem Foto ist der Schatten eines Turms 14 cm lang. Auf einem zweiten Foto im gleichen Massstab ist er 8 cm lang. Um wie viele Zentimeter ist der abgebildete Schatten kürzer geworden?",
  "grund": "Von 8 cm bis 14 cm fehlen 6 cm. Um diese Länge hat der Schatten abgenommen.",
  "hinweis": "8 cm ist die Länge auf dem zweiten Foto. Wie viele Zentimeter fehlen von dort bis zur ersten Länge?",
  "passend": [
   "6"
  ],
  "tipp": "Suche die Strecke zwischen den beiden Enden, wenn beide Schatten am selben Punkt beginnen.",
  "vergleich": "Gegenüber dem zweiten Foto ist der Schatten 4 cm länger, gegenüber dem ersten 2 cm kürzer.",
  "zeigen": "Ein drittes Foto zeigt 12 cm. Beschreibe die Änderung gegenüber dem zweiten und dem ersten Foto."
 },
 {
  "abschnitt": "nmg-3-beruf-v1",
  "abweichend": [
   "Stämme",
   "die Stämme",
   "Baumstämme",
   "die Baumstämme"
  ],
  "art": "wort",
  "basis": "B",
  "beispiel": "Eine Töpferei bekommt Ton und formt Tassen. Der Laden erhält die Tassen, also das bearbeitete Produkt.",
  "format": "Schreibe das Material in der Mehrzahl.",
  "frage": "Die Försterin liefert Stämme an das Sägewerk. Es macht daraus Bretter. Die Schreinerin baut aus diesen Brettern eine Bank. Was erhält die Schreinerin vom Sägewerk?",
  "grund": "Das Sägewerk verarbeitet die Stämme zu Brettern. Diese gehen an die Schreinerin.",
  "hinweis": "Die Stämme kommen im Sägewerk an. Was verlässt das Sägewerk nach der Bearbeitung?",
  "passend": [
   "Bretter",
   "die Bretter",
   "Holzbretter",
   "die Holzbretter"
  ],
  "tipp": "Suche das Material, aus dem die Bank gebaut wird.",
  "vergleich": "Die Stämme werden in Bretter gesägt. Aus den Brettern entsteht die Bank.",
  "zeigen": "Wie verändert sich das Holz von der Lieferung bis zur fertigen Bank?"
 },
 {
  "abschnitt": "nmg-3-zeit-v1",
  "abweichend": [
   "1930"
  ],
  "art": "zahl",
  "basis": "A",
  "beispiel": "Auf einem Bild von 1910 ist ein Feld, auf einem von 1960 eine Turnhalle. Das Bild mit der Turnhalle stammt von 1960.",
  "format": "Schreibe die vier Ziffern der Jahreszahl.",
  "frage": "Auf einer Zeichnung von 1930 hat der Marktplatz einen Brunnen. Ein Foto von 1970 zeigt dort einen Kiosk. 2020 ist dort ein Baum abgebildet. Aus welchem Jahr stammt das Bild mit dem Kiosk?",
  "grund": "Das Foto mit dem Kiosk trägt die Jahreszahl 1970. Das Bild von 1930 zeigt den Brunnen.",
  "hinweis": "Welches Bauwerk zeigt das älteste Bild? Suche das Bild mit dem Verkaufsstand.",
  "passend": [
   "1970"
  ],
  "tipp": "Verbinde jedes Jahr mit dem Gegenstand, den das Bild zeigt.",
  "vergleich": "Das Bild zeigt ihn schon 1970. Wann er gebaut wurde, lässt sich am Bild allein nicht erkennen.",
  "zeigen": "Wurde der Kiosk genau 1970 gebaut? Begründe deine Antwort."
 },
 {
  "abschnitt": "nmg-4-vergleich-v2",
  "abweichend": [
   "Flugweite",
   "die Flugweite",
   "Flugstrecke",
   "die Flugstrecke",
   "Fluglänge"
  ],
  "art": "wort",
  "basis": "A",
  "beispiel": "Beim Vergleich von verschieden breiten Papierschiffen ändere ich die Breite. Ob ein Schiff mehr trägt, zeigt erst der Vergleich.",
  "format": "Nenne die Länge mit einem Wort oder einer kurzen Wortgruppe.",
  "frage": "Die Klasse vergleicht, ob ein Papierflieger mit längeren Flügeln weiter fliegt. Papiersorte, Flügelbreite und Art des Starts sollen gleich bleiben. Welche Länge soll beim Bau verschieden sein?",
  "grund": "Die Länge der Flügel wird gezielt verändert. Die Flugweite ist das Ergebnis, das die Klasse vergleichen möchte.",
  "hinweis": "Die Flugweite erfährst du erst am Schluss. Welches Mass ist schon beim Bau verschieden?",
  "passend": [
   "Flügellänge",
   "die Flügellänge",
   "Länge der Flügel",
   "die Länge der Flügel",
   "Flügellängen",
   "Länge der beiden Flügel"
  ],
  "tipp": "Trenne die geplante Änderung am Flieger vom Ergebnis des Flugs.",
  "vergleich": "Dann unterscheiden sich die Flieger auch im Papier. Das könnte die Flugweite ebenfalls verändern.",
  "zeigen": "Warum wäre es ungünstig, für einen der beiden Flieger dickeres Papier zu nehmen?"
 },
 {
  "abschnitt": "nmg-4-richtung-v1",
  "abweichend": [
   "Osten",
   "nach Osten",
   "Ost",
   "ostwärts",
   "O"
  ],
  "art": "wort",
  "basis": "A",
  "beispiel": "Ein Weg endet mit vier Schritten nach rechts. Zurück führen diese zuerst nach links, also nach Westen.",
  "format": "Nenne die erste Himmelsrichtung auf dem Rückweg.",
  "frage": "Auf dem Plan ist Norden oben. Vom Museum geht der Weg zwei Felder nach links und drei nach oben bis zum Markt. In welche Himmelsrichtung gehst du auf demselben Weg vom Markt aus zuerst zurück?",
  "grund": "Der letzte Abschnitt zum Markt führt nach Norden. Der erste Abschnitt zurück führt daher nach Süden.",
  "hinweis": "Auf dem Hinweg kommt die waagrechte Strecke zuerst. Welche Strecke liegt direkt am Markt?",
  "passend": [
   "Süden",
   "nach Süden",
   "Süd",
   "südwärts",
   "S"
  ],
  "tipp": "Kehre zuerst die letzte Bewegung des Hinwegs um.",
  "vergleich": "Vom Markt gehe ich drei Felder nach Süden und zwei nach Osten.",
  "zeigen": "Beschreibe den vollständigen Rückweg mit Entfernungen und Himmelsrichtungen."
 },
 {
  "abschnitt": "nmg-4-gemeinde-v1",
  "abweichend": [
   "Feuerwehr",
   "die Feuerwehr"
  ],
  "art": "wort",
  "basis": "A",
  "beispiel": "Die Musikschule plant ein Konzert, der Sportverein einen Lauf. Für die Zahl der Konzertgäste frage ich die Musikschule.",
  "format": "Nenne die zuständige Gruppe aus dem Text.",
  "frage": "Am Mittwoch organisiert die Bibliothek eine Lesung in der Halle. Dort tagt am Donnerstag die Feuerwehr. Am Freitag turnt der Turnverein. Wen fragst du nach der erwarteten Gästezahl für die Lesung?",
  "grund": "Die Bibliothek veranstaltet die Lesung am Mittwoch. Sie ist die passende Anlaufstelle für die erwartete Gästezahl.",
  "hinweis": "An welchem Tag trifft sich die Feuerwehr? Suche den Anlass mit den Geschichten.",
  "passend": [
   "Bibliothek",
   "die Bibliothek",
   "Bibliotheksteam",
   "das Bibliotheksteam",
   "Team der Bibliothek",
   "die Bücherei"
  ],
  "tipp": "Ordne die drei Termine zuerst ihren Gruppen zu.",
  "vergleich": "Ich frage, wie viele Sitzplätze die Gäste und die Vorlesenden zusammen brauchen.",
  "zeigen": "Welche Frage an die Bibliothek hilft bei der Vorbereitung der Bestuhlung?"
 },
 {
  "abschnitt": "nmg-5-quellen-v1",
  "abweichend": [
   "7"
  ],
  "art": "zahl",
  "basis": "A",
  "beispiel": "Zwei Verzeichnisse desselben Tals enthalten zuerst 18, später 14 Höfe. Der spätere Bestand ist um 4 kleiner.",
  "format": "Gib die Abnahme in Ziffern an.",
  "frage": "Ein vollständiges Verzeichnis von 1985 nennt zwölf Obstgärten im Dorf. 2015 nennt ein vollständiges Verzeichnis für dasselbe Gebiet sieben. Wie viele Obstgärten weniger sind im zweiten Verzeichnis aufgeführt?",
  "grund": "Von zwölf auf sieben ergibt einen Rückgang um fünf. Die Listen sagen noch nichts über die Ursache.",
  "hinweis": "Sieben ist der zweite Bestand. Wie gross ist der Abstand zum ersten Bestand?",
  "passend": [
   "5"
  ],
  "tipp": "Vergleiche die Anzahlen im gleichen Gebiet.",
  "vergleich": "Es könnten sechs alte Gärten verschwunden und ein neuer dazugekommen sein. Dann blieben ebenfalls sieben.",
  "zeigen": "Kannst du aus den Listen sicher schliessen, dass genau fünf der alten Gärten verschwunden sind? Begründe."
 },
 {
  "abschnitt": "nmg-5-versuch-v1",
  "abweichend": [
   "Mittwoch",
   "am Mittwoch",
   "Mi"
  ],
  "art": "wort",
  "basis": "A",
  "beispiel": "Eine Quelle soll stets wärmer als 10 Grad sein. Eine Messung von genau 10 Grad widerspricht dieser Vermutung.",
  "format": "Schreibe den Wochentag aus.",
  "frage": "Ein Kind vermutet, im Schatten sei es mittags immer kühler als in der Sonne. Messwerte in Grad, jeweils Schatten und Sonne. Montag 18 und 22, Dienstag 20 und 20, Mittwoch 19 und 23. Welcher Tag widerlegt die Vermutung?",
  "grund": "Am Dienstag zeigen beide Messungen 20 Grad. Der Schatten ist an diesem Tag nicht kühler.",
  "hinweis": "Vergleiche 19 mit 23. Ist der Schatten an diesem Tag kühler? Suche einen Tag, an dem das nicht gilt.",
  "passend": [
   "Dienstag",
   "am Dienstag",
   "Di"
  ],
  "tipp": "Auch gleich warm ist ein Gegenbeispiel zu «immer kühler».",
  "vergleich": "An diesen drei Tagen war es im Schatten mittags höchstens so warm wie in der Sonne.",
  "zeigen": "Wie müsstest du die Vermutung ändern, damit alle drei Messpaare dazu passen?"
 },
 {
  "abschnitt": "nmg-5-arbeit-v1",
  "abweichend": [
   "39"
  ],
  "art": "zahl",
  "basis": "B",
  "beispiel": "Eine Näherin bekommt vom Laden 25 der 40 Franken Verkaufspreis. Sie zahlt 8 Franken für Stoff. Ihr bleiben 17 Franken vor weiteren Kosten.",
  "format": "Schreibe den Betrag in ganzen Franken ohne Einheit.",
  "frage": "Für einen Korb erhält ein Marktstand 48 Franken. Er zahlt der Flechterin davon 31 Franken. Sie gibt 9 Franken für Weidenruten aus. Wie viele Franken bleiben der Flechterin vor weiteren Kosten?",
  "grund": "Die Flechterin erhält 31 Franken. Nach den 9 Franken für die Ruten bleiben 22 Franken.",
  "hinweis": "Welcher Teil der 48 Franken kommt bei der Flechterin an? Ziehe die Materialkosten erst von ihrem Betrag ab.",
  "passend": [
   "22"
  ],
  "tipp": "Verfolge nur das Geld, das die Flechterin erhält und ausgibt.",
  "vergleich": "Am Stand bleiben 17 Franken, bei der Flechterin 22, für die Ruten gehen 9 weg. Zusammen ergibt das 48 Franken.",
  "zeigen": "Teile die 48 Franken auf Marktstand, Flechterin und Rutenlieferung auf. Wie prüfst du die Rechnung?"
 },
 {
  "abschnitt": "nmg-6-versuchgrenze-v1",
  "abweichend": [
   "6"
  ],
  "art": "zahl",
  "basis": "B",
  "beispiel": "Auf fünf Bäumen sind 20, auf drei Bäumen sechs Nester. Pro Baum sind das vier und zwei. Der Unterschied im Mittel ist zwei.",
  "format": "Gib den Unterschied pro Baum in Ziffern an.",
  "frage": "Kinder zählen Nester. Pro Baum schauen sie gleich lange. Die Lindenallee hat 24 Nester auf 8 Bäumen, die Ahornallee 30 Nester auf 15 Bäumen. Wie viele Nester mehr pro Baum hat die Lindenallee im Mittel?",
  "grund": "Bei den Linden sind es 24 geteilt durch 8, also 3. Beim Ahorn sind es 30 geteilt durch 15, also 2. Das ergibt ein Nest mehr pro Baum.",
  "hinweis": "Die Gesamtzahlen unterscheiden sich um sechs. Auf wie viele Bäume verteilen sich die Nester jeweils?",
  "passend": [
   "1"
  ],
  "tipp": "Bilde für jede Allee einzeln den Durchschnitt pro Baum. Vergleiche erst danach.",
  "vergleich": "Ja. Ein Ahorn könnte vier tragen, ein anderer keines und die übrigen 13 je zwei. Das ergibt wieder 30 Nester.",
  "zeigen": "Könnte ein einzelner Ahorn trotzdem mehr als drei Nester tragen? Zeige eine mögliche Verteilung."
 },
 {
  "abschnitt": "nmg-6-mitreden-v1",
  "abweichend": [
   "4"
  ],
  "art": "zahl",
  "basis": "B",
  "beispiel": "Ein Lesefest dauert bis 19 Uhr. Ab 16 Uhr darf es nur im Haus weitergehen. Das sind drei Stunden drinnen.",
  "format": "Schreibe die Dauer in ganzen Stunden in Ziffern.",
  "frage": "Die Band möchte von 16 bis 20 Uhr im Hof proben. Ab 18 Uhr wünschen die Nachbarn Ruhe. Die Band wechselt dann in den schalldichten Saal. Wie viele Stunden dauert der Teil im Saal?",
  "grund": "Von 18 bis 19 Uhr ist es eine Stunde, von 19 bis 20 Uhr eine weitere. Zwei Stunden im Saal erfüllen die Ruhezeit.",
  "hinweis": "Vier Stunden liegen zwischen Beginn und Ende. Ab wann muss der Hof ruhig bleiben?",
  "passend": [
   "2"
  ],
  "tipp": "Markiere den Beginn der Ruhezeit und das Ende der Probe.",
  "vergleich": "Die Band könnte die ganze Zeit im schalldichten Saal proben. Dann bleibt der Hof auch vor 18 Uhr ruhig.",
  "zeigen": "Nenne einen zweiten Probenplan von 16 bis 20 Uhr, der dem Ruhebedürfnis ebenfalls gerecht wird."
 },
 {
  "abschnitt": "informatik-1-muster-v2",
  "abweichend": [
   "blau",
   "blaue",
   "die blaue",
   "das Blau"
  ],
  "art": "wort",
  "basis": "B",
  "beispiel": "Ich wiederhole «gelb, grün». Das Band wird gelb, grün, gelb, grün. Das dritte Feld ist gelb.",
  "format": "Schreibe die Farbe.",
  "frage": "Auf ein Band soll immer «rot, blau» kommen. Du liest «rot, blau, blau, blau». Welche Farbe muss an die dritte Stelle?",
  "grund": "Jedes Paar beginnt mit Rot. Das dritte Feld ist der Anfang des zweiten Paars.",
  "hinweis": "Mit Blau an der dritten Stelle beginnt das zweite Paar anders als das erste. Wie beginnt das erste Paar?",
  "passend": [
   "rot",
   "rote",
   "die rote",
   "das Rot"
  ],
  "tipp": "Teile das Band in zwei Paare.",
  "vergleich": "Ich hänge erst Rot und dann Blau an. So bleibt das Muster gleich.",
  "zeigen": "Du hängst noch ein Paar an das richtige Band. Was kommt neu dazu?"
 },
 {
  "abschnitt": "informatik-1-sortieren-v1",
  "abweichend": [
   "Kugel",
   "die Kugel",
   "eine Kugel"
  ],
  "art": "wort",
  "basis": "A",
  "beispiel": "Auf die Karte mit Ecken darf ein Dreieck. Ein Kreis bleibt weg, weil er keine Ecke hat.",
  "format": "Schreibe den Namen des Dings.",
  "frage": "Alle Dinge mit einem Loch kommen in die rote Dose. Ein Ring hat ein Loch. Eine Kugel hat keins. Was kommt in die rote Dose?",
  "grund": "Der Ring hat ein Loch. Darum kommt er in die rote Dose.",
  "hinweis": "Ist in der Kugel ein Loch? Was verlangt die Regel für die rote Dose?",
  "passend": [
   "Ring",
   "der Ring",
   "ein Ring"
  ],
  "tipp": "Suche das Ding, das ein Loch hat.",
  "vergleich": "Sie gehört auch in die rote Dose. Für beide Dinge gilt dieselbe Regel.",
  "zeigen": "Auch eine Perle hat ein Loch. Wohin gehört sie? Erkläre es."
 },
 {
  "abschnitt": "informatik-1-vertiefung-ton-v1",
  "abweichend": [
   "stoppt",
   "hält an",
   "es stoppt",
   "es hält an",
   "es ist still",
   "steht"
  ],
  "art": "wort",
  "basis": "B",
  "beispiel": "Beim Film heisst Kreis «weiter» und Stern «Stopp». Nach Kreis und Stern steht der Film still.",
  "format": "Schreibe nur das fehlende Wort.",
  "frage": "Ein Lied läuft. Die Taste mit dem Mond hält es an. Die Taste mit der Sonne spielt es weiter. Du drückst Mond und dann Sonne. Was passiert mit dem Lied? Das Lied … weiter.",
  "grund": "Nach dem Mond ist es still. Die Sonne startet das Lied wieder. Es läuft weiter.",
  "hinweis": "Beim Mond hält das Lied an. Welche Taste kommt danach? Was macht sie?",
  "passend": [
   "läuft",
   "spielt",
   "klingt",
   "spielt weiter",
   "läuft weiter",
   "geht"
  ],
  "tipp": "Schau auf die letzte Taste.",
  "vergleich": "Dann ist es still. Wieder gilt die Taste, die zuletzt an der Reihe war.",
  "zeigen": "Drücke im Plan danach nochmals Mond. Was hörst du dann und warum?"
 },
 {
  "abschnitt": "informatik-2-medium-v1",
  "abweichend": [
   "rot",
   "rote",
   "roten",
   "roter",
   "rotes"
  ],
  "art": "wort",
  "basis": "A",
  "beispiel": "Über einer blauen Tasche steht «So schön!». Im Bild sehe ich Blau. «Schön» ist ein Urteil.",
  "format": "Schreibe nur die Farbe.",
  "frage": "Auf dem Plakat trägt ein gezeichneter Elefant einen gelben Hut. Darunter steht «Rot gefällt mir am besten!». Welche Farbe hat die Kopfbedeckung im Bild?",
  "grund": "Die Bildbeschreibung nennt den gelben Hut. Der Spruch sagt nichts über seine Farbe.",
  "hinweis": "Der Spruch nennt eine Lieblingsfarbe. Welche Farbe nennt der Satz über die Zeichnung?",
  "passend": [
   "gelb",
   "gelbe",
   "gelben",
   "gelber",
   "gelbes"
  ],
  "tipp": "Lies den Satz über die Zeichnung, bevor du den Werbespruch anschaust.",
  "vergleich": "Ich schreibe «Ein Elefant trägt einen gelben Hut». Dafür muss ich keinen Hut bewerten.",
  "zeigen": "Wie könntest du den Spruch durch einen Satz ersetzen, der nur das Bild beschreibt?"
 },
 {
  "abschnitt": "informatik-2-zeichen-v1",
  "abweichend": [
   "8"
  ],
  "art": "zahl",
  "basis": "A",
  "beispiel": "Ein Zug fährt bei einem Rad zwei Felder, bei einer Uhr wartet er. Rad, Rad, Uhr ergibt zwei und nochmals zwei, also vier Felder.",
  "format": "Schreibe die Anzahl Felder in Ziffern.",
  "frage": "Ein Fisch im Spiel schwimmt bei jeder Welle zwei Felder nach rechts. Bei jeder Muschel bleibt er stehen. Auf der Karte steht «Welle, Muschel, Welle, Welle». Wie viele Felder schwimmt er insgesamt?",
  "grund": "Es gibt drei Wellen und eine Muschel. Drei Bewegungen mit je zwei Feldern ergeben sechs Felder.",
  "hinweis": "Vier Zeichen sind da. Bei welchem Zeichen bleibt der Fisch stehen? Zähle nur die Zeichen für Bewegung.",
  "passend": [
   "6"
  ],
  "tipp": "Markiere für jede Welle zwei Schritte und für die Muschel keinen.",
  "vergleich": "Eine Bewegung fällt weg. Der Fisch legt zwei Felder weniger zurück und schwimmt noch vier Felder.",
  "zeigen": "Was passiert mit der Strecke, wenn du eine Welle durch eine Muschel ersetzt?"
 },
 {
  "abschnitt": "informatik-3-schleife-v1",
  "abweichend": [
   "8"
  ],
  "art": "zahl",
  "basis": "A",
  "beispiel": "Pro Runde kommen ein Haus und zwei Bäume hinzu. Nach drei Runden stehen drei Häuser und sechs Bäume da.",
  "format": "Tippe nur die Anzahl Segel in Ziffern ein.",
  "frage": "Eine Bildmaschine zeichnet in jeder Runde zwei Boote und drei Segel. Sie führt genau vier ganze Runden aus. Wie viele Segel sind danach auf dem vorher leeren Blatt?",
  "grund": "Jede der vier Runden bringt drei Segel. Drei und drei und drei und drei ergeben zwölf.",
  "hinweis": "Zwei Dinge pro Runde ergeben acht. Welche Dinge kommen in jeder Runde dreimal vor?",
  "passend": [
   "12"
  ],
  "tipp": "Zeichne für jede Runde eine Gruppe. Zähle in den Gruppen nur die Segel.",
  "vergleich": "Jede Runde hat fünf Zeichen. Vier Runden ergeben zwanzig. Dazu passen acht Boote und zwölf Segel.",
  "zeigen": "Wie findest du heraus, wie viele Zeichen die Maschine insgesamt zeichnet?"
 },
 {
  "abschnitt": "informatik-3-quelle-v2",
  "abweichend": [
   "Nino",
   "der Nino"
  ],
  "art": "wort",
  "basis": "A",
  "beispiel": "Sara erzählt, die Bahn habe eine Verspätung gemeldet. Sara erzählt es weiter. Als Quelle nennt sie die Bahn.",
  "format": "Nenne die Stelle, von der die Nachricht laut Nino stammt.",
  "frage": "Im Klassenchat schreibt Nino «Die Bibliothek meldet, dass sie morgen früher schliesst». Lara liest die Nachricht vor. Wer hat laut Nino die frühere Schliessung gemeldet?",
  "grund": "Laut Nino stammt die Meldung von der Bibliothek. Er gibt sie weiter und Lara liest sie vor.",
  "hinweis": "Nino schreibt im Chat. Wen nennt er selbst als Quelle für die Schliessung?",
  "passend": [
   "Bibliothek",
   "die Bibliothek",
   "Bücherei",
   "die Bücherei"
  ],
  "tipp": "Suche das Wort vor «meldet».",
  "vergleich": "Ich würde die Bibliothek fragen. Sie kann die eigene Schliesszeit nennen.",
  "zeigen": "Wo könntest du nachfragen, wenn die genaue Uhrzeit fehlt? Begründe."
 },
 {
  "abschnitt": "informatik-4-pixel-v2",
  "abweichend": [
   "1010"
  ],
  "art": "genau",
  "basis": "A",
  "beispiel": "Drei Lampen, nur die erste und zweite an. Der Code dafür ist 110. Jede Stelle gehört zu einer Lampe.",
  "format": "Schreibe genau vier Ziffern von links nach rechts ohne Leerzeichen.",
  "frage": "Eine Lampe ist bei 1 an und bei 0 aus. Von links nach rechts stehen vier Lampen in einer Reihe. Nur die zweite und die letzte sollen leuchten. Wie lautet der Code?",
  "grund": "An den Stellen zwei und vier steht je eine 1. Für die erste und dritte Lampe steht jeweils eine 0. So entsteht 0101.",
  "hinweis": "Lies deine erste und letzte Ziffer. Welche der beiden äusseren Lampen würde damit leuchten?",
  "passend": [
   "0101"
  ],
  "tipp": "Gehe jede Lampe von links nach rechts durch. Auch eine dunkle Lampe braucht eine Ziffer.",
  "vergleich": "Nur die dritte Ziffer wechselt von 0 zu 1. Der Code lautet dann 0111.",
  "zeigen": "Wie ändert sich der Code, wenn zusätzlich die dritte Lampe leuchtet?"
 },
 {
  "abschnitt": "informatik-4-verzweigung-v1",
  "abweichend": [
   "Kreis",
   "der Kreis",
   "ein Kreis"
  ],
  "art": "wort",
  "basis": "B",
  "beispiel": "Bei weniger als 10 Marken ist eine Fahne unten, sonst oben. Bei genau 10 Marken ist sie oben, weil 10 nicht weniger als 10 ist.",
  "format": "Nenne die Form nach der Änderung.",
  "frage": "Bei weniger als 20 Punkten zeigt eine Anzeige einen Kreis. Sonst zeigt sie ein Dreieck. Ein Spielstand von 17 Punkten steigt um 3 Punkte. Welches Zeichen erscheint jetzt?",
  "grund": "17 und 3 ergeben 20. Genau 20 ist nicht weniger als 20. Deshalb gilt der zweite Fall mit dem Dreieck.",
  "hinweis": "Für den Kreis muss der Wert kleiner als 20 sein. Prüfe, ob das nach dem letzten Zug noch stimmt.",
  "passend": [
   "Dreieck",
   "das Dreieck",
   "ein Dreieck"
  ],
  "tipp": "Berechne zuerst den neuen Punktestand. Prüfe dann, ob er noch unter der Grenze liegt.",
  "vergleich": "Bei höchstens 20 Punkten erscheint ein Kreis, sonst ein Dreieck. So ist die Grenze eingeschlossen.",
  "zeigen": "Wie müsste die Regel lauten, damit auch bei genau 20 Punkten der Kreis erscheint?"
 },
 {
  "abschnitt": "informatik-4-daten-v1",
  "abweichend": [
   "Wald.wav"
  ],
  "art": "wort",
  "basis": "B",
  "beispiel": "Bei einer Datei mit dem Namen See.jpg erkenne ich im selben Projekt an jpg, dass es sich um ein Foto handelt.",
  "format": "Schreibe den ganzen Dateinamen mit Punkt und Endung.",
  "frage": "Im Projekt steht txt für Text, jpg für Foto und wav für Ton. Im Ordner liegen Wald.jpg, Wald.wav und Wald.txt. Du suchst die geschriebene Beschreibung des Waldes. Wie heisst die Datei?",
  "grund": "Die geschriebene Beschreibung ist ein Text. Die passende Endung ist txt, also lautet der Name Wald.txt.",
  "hinweis": "Was bedeutet die Endung wav in diesem Projekt? Suche die Endung der geschriebenen Beschreibung.",
  "passend": [
   "Wald.txt"
  ],
  "tipp": "Der Wortanfang ist bei allen Dateien gleich. Schau hinter den Punkt.",
  "vergleich": "Ich brauche den Ordner oder den vollständigen Weg zur Datei. Der Name allein unterscheidet sie dann nicht.",
  "zeigen": "Welche Angabe brauchst du zusätzlich, wenn zwei Ordner je eine Datei mit diesem Namen enthalten?"
 },
 {
  "abschnitt": "informatik-5-testfall-v1",
  "abweichend": [
   "2"
  ],
  "art": "zahl",
  "basis": "A",
  "beispiel": "Start 4. Verdoppeln und 4 dazuzählen ergeben beide 8. Wird danach nur links 1 addiert, unterscheiden sich die Werte erstmals nach Schritt 2.",
  "format": "Schreibe die Nummer des Schritts als Ziffer.",
  "frage": "Zwei Programme starten mit 3. Beide zählen im ersten Schritt 2 dazu. Dann verdreifacht A den Wert, B zählt 10 dazu. Im dritten Schritt zieht A 1 ab und B 2. Nach welchem Schritt sind die Werte erstmals verschieden?",
  "grund": "Nach Schritt 1 steht auf beiden Seiten 5, nach Schritt 2 jeweils 15. Erst Schritt 3 führt zu 14 und 13.",
  "hinweis": "Nach dem ersten Schritt steht in beiden Programmen 5. Prüfe, was dreimal 5 und was 5 plus 10 ergibt.",
  "passend": [
   "3"
  ],
  "tipp": "Notiere nach jedem Schritt beide Werte nebeneinander. Verschiedene Befehle können denselben Wert liefern.",
  "vergleich": "Nach dem ersten Schritt haben beide 6. Im zweiten Schritt erhält A dann 18 und B 16. Die Werte unterscheiden sich schon dort.",
  "zeigen": "Probiere als Startzahl 4. Erkläre, warum sich der erste Unterschied verschiebt."
 },
 {
  "abschnitt": "informatik-5-beleg-v1",
  "abweichend": [
   "120"
  ],
  "art": "zahl",
  "basis": "B",
  "beispiel": "Ein Kiosk meldet 15 verkaufte Hefte am Morgen und 23 am Nachmittag. Der ganze Tag ergibt 38, auch wenn eine Überschrift 40 nennt.",
  "format": "Schreibe die belegte Anzahl in Ziffern.",
  "frage": "Der vollständige Wochenbericht eines Veloverleihs nennt 37 Ausleihen am Montag, 26 am Dienstag und zusammen 49 an den übrigen Tagen. Die Schlagzeile behauptet 120 Ausleihen. Wie viele Ausleihen belegt der Bericht insgesamt?",
  "grund": "37 und 26 ergeben 63. Zusammen mit den 49 weiteren Ausleihen sind es 112.",
  "hinweis": "120 steht in der Überschrift. Wie gross ist die Summe der drei Angaben im Bericht selbst?",
  "passend": [
   "112"
  ],
  "tipp": "Addiere Montag und Dienstag. Die übrigen Tage sind bereits zu einer Zahl zusammengefasst.",
  "vergleich": "Die drei Zahlen im Wochenbericht ergeben zusammen 112. In der Schlagzeile stehen acht Ausleihen mehr.",
  "zeigen": "Wie würdest du die Abweichung in einer kurzen Nachricht an die Redaktion erklären?"
 },
 {
  "abschnitt": "informatik-6-ausschnitt-v1",
  "abweichend": [
   "27"
  ],
  "art": "zahl",
  "basis": "B",
  "beispiel": "Von 60 Chormitgliedern antworten 25. Davon möchten 11 früher proben. Für 25 Personen liegen Antworten vor, für 35 fehlen sie.",
  "format": "Schreibe die Anzahl der Gäste, die geantwortet haben, in Ziffern.",
  "frage": "Zum Fest kommen 320 Gäste. Nur am Bücherstand wird gefragt, wer ein eigenes Buch dabei hat. 27 Gäste sagen Ja und 18 Nein. Sonst antwortet niemand. Für wie viele Gäste liegt eine Antwort vor?",
  "grund": "27 Gäste mit und 18 ohne eigenes Buch haben geantwortet. Zusammen sind das 45. Über die übrigen Festgäste sagt die Befragung nichts Sicheres.",
  "hinweis": "27 Gäste gaben eine bestimmte Antwort. Sind auch die Gäste ohne eigenes Buch in der Befragung enthalten?",
  "passend": [
   "45"
  ],
  "tipp": "Trenne die Zahl aller Gäste, die Zahl der Antworten und die Zahl der Ja-Stimmen.",
  "vergleich": "27 von 45 sind drei von fünf der Gäste, die geantwortet haben. Am Bücherstand könnten mehr Personen mit einem Buch vorbeikommen als an anderen Orten.",
  "zeigen": "Weshalb wäre die Aussage «Drei von fünf Festgästen hatten ein Buch dabei» zu weitgehend?"
 },
 {
  "abschnitt": "informatik-6-bedingung-v1",
  "abweichend": [
   "14"
  ],
  "art": "zahl",
  "basis": "B",
  "beispiel": "C nimmt ganze Zahlen von 2 bis 5 mit beiden Grenzen. D nimmt Zahlen ab 2 und unter 5. Die Zahl 5 geht nur bei C durch.",
  "format": "Schreibe die Zahl in Ziffern.",
  "frage": "Zwei Programme prüfen ganze Zahlen. A lässt alle Zahlen ab 14 bis und mit 22 durch. B lässt alle Zahlen über 13 und unter 22 durch. Welche einzige ganze Zahl lässt nur A durch?",
  "grund": "Beide lassen 14 bis 21 durch. A erlaubt zusätzlich 22, während B nur kleinere Zahlen zulässt.",
  "hinweis": "14 ist die erste erlaubte Zahl bei A. Ist 14 auch grösser als 13 und kleiner als 22?",
  "passend": [
   "22"
  ],
  "tipp": "Prüfe die kleinste und die grösste erlaubte Zahl beider Programme getrennt.",
  "vergleich": "B könnte ganze Zahlen über 13 und unter 23 annehmen. Die letzte erlaubte Zahl wäre dann ebenfalls 22.",
  "zeigen": "Wie änderst du nur die obere Grenze von B, damit beide dieselben ganzen Zahlen erlauben?"
 },
 {
  "abschnitt": "informatik-6-schleifen-v1",
  "abweichend": [
   "RRRKAUUU"
  ],
  "art": "genau",
  "basis": "B",
  "beispiel": "Start O. Pro Runde vorne T, dann anzeigen, dann hinten I. Zuerst erscheint TO. Mit dem nachträglichen I entsteht TOI. Die zweite Anzeige lautet TTOI.",
  "format": "Schreibe die angezeigten Grossbuchstaben ohne Leerzeichen.",
  "frage": "Ein Programm startet mit der Zeichenfolge KA. In jeder Runde setzt es R vorne an, zeigt den Text an und hängt erst danach U hinten an. Was zeigt es in der dritten Runde an?",
  "grund": "Die erste Anzeige ist RKA, die zweite RRKAU. Vor der dritten Anzeige kommt ein drittes R dazu. Das dritte U folgt erst danach. Daher steht dort RRRKAUU.",
  "hinweis": "Wann wird in der dritten Runde das letzte U angehängt? Ist es beim Anzeigen dieser Runde schon da?",
  "passend": [
   "RRRKAUU"
  ],
  "tipp": "Notiere für jede Runde getrennt den angezeigten Text und den Text nach dem Anhängen.",
  "vergleich": "Es sind fünf R, die zwei Buchstaben von KA und vier U. Zusammen sind das elf Buchstaben.",
  "zeigen": "Wie viele Buchstaben würdest du in der fünften Anzeige sehen? Erkläre es, ohne die ganze Folge aufzuschreiben."
 },
 {
  "abschnitt": "bne-1-reden-v1",
  "abweichend": [
   "Kim",
   "von Kim"
  ],
  "art": "wort",
  "basis": "A",
  "beispiel": "Ben und Lea wählen ein Buch. Nur Ben sagt «Tiere!». Leas Wunsch fehlt noch.",
  "format": "Schreibe den Namen.",
  "frage": "Kim, Ali und Lou planen ein Spiel. Lou will Fangen spielen. Kim möchte sich verstecken. Von wem fehlt noch ein Wunsch?",
  "grund": "Lou und Kim haben gesagt, was sie möchten. Ali ist auch dabei. Alis Wunsch kennen wir noch nicht.",
  "hinweis": "Kim hat schon etwas gesagt. Wer bleibt übrig, wenn du beide Kinder mit einem Wunsch wegdenkst?",
  "passend": [
   "Ali",
   "von Ali"
  ],
  "tipp": "Gehe die drei Namen durch. Wer sagt schon etwas?",
  "vergleich": "Ich frage «Ali, was möchtest du spielen?». So kann Ali auch ein neues Spiel nennen.",
  "zeigen": "Wie könntest du Ali nach einem eigenen Wunsch fragen?"
 },
 {
  "abschnitt": "bne-1-nochmal-v1",
  "abweichend": [
   "blau",
   "blaue",
   "blauen",
   "blauer"
  ],
  "art": "wort",
  "basis": "A",
  "beispiel": "Das gelbe Fach ist voll. Im weissen Fach liegt nichts. Also ist das weisse Fach frei für ein Bild.",
  "format": "Schreibe nur die Farbe.",
  "frage": "Für ein Bild suchst du einen leeren Rahmen. Im roten Rahmen ist ein Foto. Im grünen ist nichts. Im blauen steckt ein Brief. Welche Farbe hat der leere Rahmen?",
  "grund": "Der rote und der blaue Rahmen sind schon belegt. Nur im grünen Rahmen steckt nichts.",
  "hinweis": "Im blauen Rahmen steckt ein Brief. Suche den Rahmen, in dem gar nichts steckt.",
  "passend": [
   "grün",
   "grüne",
   "grünen",
   "grüner",
   "gruen",
   "gruene"
  ],
  "tipp": "Ein Foto und ein Brief brauchen schon Platz.",
  "vergleich": "Keiner. In jedem der drei Rahmen steckt nun etwas.",
  "zeigen": "Im grünen Rahmen steckt jetzt ein Bild. Wie viele der drei Rahmen sind noch leer? Erkläre."
 },
 {
  "abschnitt": "bne-2-wunsch-v1",
  "abweichend": [
   "trommeln"
  ],
  "art": "wort",
  "basis": "B",
  "beispiel": "Liv will lesen, Jon will malen. In «Liv will lesen und Jon will …» fehlt «malen».",
  "format": "Schreibe nur das fehlende Wort.",
  "frage": "Mia sagt «Ich möchte trommeln». Noé sagt «Ich möchte tanzen». In der Notiz fehlt noch ein Wort. «Mia möchte trommeln und Noé möchte …» Welches Wort hat Noé gesagt?",
  "grund": "Noé hat «tanzen» gesagt. Mit diesem Wort stehen beide Wünsche in der Notiz.",
  "hinweis": "«Trommeln» steht bereits hinter Mias Namen. Lies nochmals den Satz von Noé.",
  "passend": [
   "tanzen"
  ],
  "tipp": "Achte auf die Namen vor den beiden Wünschen.",
  "vergleich": "Ich schreibe «Mia möchte tanzen und Noé möchte trommeln». So passt jeder Wunsch zum neuen Namen.",
  "zeigen": "Wie würdest du die Notiz ändern, wenn Mia und Noé ihre Wünsche tauschen?"
 },
 {
  "abschnitt": "bne-2-tausch-v1",
  "abweichend": [
   "3"
  ],
  "art": "zahl",
  "basis": "A",
  "beispiel": "Am Morgen malt ein Kind, am Mittag ein anderes. Ein Pinsel reicht für beide, weil sie nacheinander malen.",
  "format": "Schreibe die Zahl der Rahmen in Ziffern.",
  "frage": "Vor der Pause weben zwei Kinder gleichzeitig. Nach der Pause webt ein anderes Kind allein. Jedes braucht beim Weben einen Rahmen. Wie viele Rahmen reichen gerade aus, wenn die Kinder sie weitergeben?",
  "grund": "Vor der Pause braucht es zwei Rahmen. Danach kann das dritte Kind einen der beiden übernehmen. Mit einem einzigen könnten die ersten beiden nicht gleichzeitig weben.",
  "hinweis": "Drei Kinder weben im Lauf des Tages. Welche Kinder brauchen zur gleichen Zeit einen Rahmen?",
  "passend": [
   "2"
  ],
  "tipp": "Zeichne in Gedanken für jede Zeit so viele Rahmen wie Kinder beim Weben.",
  "vergleich": "Dann braucht jedes Kind seinen eigenen Rahmen. Zwei reichen nicht mehr, es braucht drei.",
  "zeigen": "Wie ändert sich die Zahl der nötigen Rahmen, wenn alle drei gleichzeitig weben?"
 },
 {
  "abschnitt": "bne-3-verpackung-v1",
  "abweichend": [
   "Montag",
   "am Montag",
   "Mo",
   "am Mo"
  ],
  "art": "wort",
  "basis": "B",
  "beispiel": "Von 18 Postkarten bleiben 4, von 16 bleiben 3. Es wurden 14 und 13 Karten genommen. Die erste Menge ist grösser.",
  "format": "Schreibe den Wochentag.",
  "frage": "Am Montag liegen morgens 32 Hefte zum Mitnehmen bereit, abends sind 9 übrig. Am Dienstag sind es morgens 28 und abends 3. Es kommt tagsüber nichts dazu. An welchem Tag werden mehr Hefte mitgenommen?",
  "grund": "Am Montag werden 32 − 9 = 23 Hefte mitgenommen. Am Dienstag sind es 28 − 3 = 25. Das sind zwei mehr als am Montag.",
  "hinweis": "Am Montag liegen mehr Hefte bereit. Wie viele davon liegen am Abend noch da? Rechne für jeden Tag die Reste weg.",
  "passend": [
   "Dienstag",
   "am Dienstag",
   "Di",
   "am Di"
  ],
  "tipp": "Vergleiche die Mengen, die vom Morgen bis zum Abend verschwinden.",
  "vergleich": "Am Montag sind es 23. Für Dienstag rechne ich 28 − 23 = 5. Es müssten fünf übrig bleiben.",
  "zeigen": "Wie viele Hefte müssten am Dienstag von 28 übrig bleiben, damit an beiden Tagen gleich viele mitgenommen werden?"
 },
 {
  "abschnitt": "bne-3-platz-v1",
  "abweichend": [
   "Brunnen",
   "die Brunnen",
   "den Brunnen",
   "der Brunnen"
  ],
  "art": "wort",
  "basis": "B",
  "beispiel": "Bei «Fünf tolle Rutschen» kann ich die Rutschen zählen. Ob alle sie toll finden, weiss ich dann noch nicht.",
  "format": "Schreibe das Nomen in der Mehrzahl.",
  "frage": "Auf dem Plakat steht «Unser Hof hat sieben Bänke und den schönsten Brunnen». Welche Dinge müsstest du zählen, um die Zahl auf dem Plakat zu prüfen?",
  "grund": "«Sieben» gehört zu den Bänken. Durch Zählen der Bänke kannst du diese Angabe mit dem Hof vergleichen.",
  "hinweis": "Beim Brunnen steht ein Urteil über seine Schönheit. Auf welche Dinge bezieht sich «sieben»?",
  "passend": [
   "Bänke",
   "die Bänke",
   "Baenke",
   "die Baenke",
   "sieben Bänke",
   "7 Bänke"
  ],
  "tipp": "Suche das Zahlwort. Was steht direkt dahinter?",
  "vergleich": "Ich könnte zum Beispiel sagen «Der Brunnen hat zwei Wasserrohre». Dann kann jemand die Rohre zählen.",
  "zeigen": "Wie könntest du auch über den Brunnen eine Aussage machen, die jemand durch Zählen prüfen kann?"
 },
 {
  "abschnitt": "bne-4-nachfragen-zusatz",
  "abweichend": [
   "Ahorn",
   "Raum Ahorn",
   "der Ahorn",
   "der Raum Ahorn"
  ],
  "art": "wort",
  "basis": "B",
  "beispiel": "Nötig sind eine Tafel und zehn Stühle. Rot hat nur acht Stühle und eine Tafel. Blau hat beides in passender Zahl. Blau passt.",
  "format": "Schreibe nur den Namen des Raums.",
  "frage": "Für eine Lesung braucht es einen Raum mit Vorhang und mindestens 18 Plätzen. Eiche hat 20 Plätze ohne Vorhang, Ahorn 17 mit Vorhang und Linde 18 mit Vorhang. Welcher Raum passt?",
  "grund": "Im Raum Eiche fehlt der Vorhang. In Ahorn fehlt ein Platz. In Linde gibt es den Vorhang und genau die 18 nötigen Plätze.",
  "hinweis": "Ahorn hat den Vorhang. Vergleiche die Zahl der Plätze mit der kleinsten Zahl, die für die Lesung reicht.",
  "passend": [
   "Linde",
   "Raum Linde",
   "die Linde",
   "der Raum Linde"
  ],
  "tipp": "Prüfe zuerst den Vorhang und dann die Plätze. Genau 18 reichen auch.",
  "vergleich": "Wenn in Ahorn ein weiterer Platz dazukommt, haben Ahorn und Linde beide einen Vorhang und 18 Plätze.",
  "zeigen": "Wie könnte eine einzige Änderung in Ahorn dazu führen, dass nun zwei Räume passen?"
 },
 {
  "abschnitt": "bne-4-wege-v1",
  "abweichend": [
   "Dezember",
   "im Dezember",
   "Dez",
   "für Dezember"
  ],
  "art": "wort",
  "basis": "A",
  "beispiel": "Von Januar bis März steht im Heft nur Januar und März. Zwischen den beiden fehlt der Februar.",
  "format": "Schreibe den Monatsnamen.",
  "frage": "Von September bis und mit Januar soll jeden Monat die Zahl der Fahrgäste im Schulbus erfasst werden. Die Liste enthält Einträge für September, Oktober, Dezember und Januar. Für welchen Monat fehlt der Eintrag?",
  "grund": "Nach Oktober kommt November, dann Dezember. Die Liste springt direkt von Oktober zu Dezember. Nur der November fehlt.",
  "hinweis": "Dezember steht auf der Liste. Welcher Monat kommt im Kalender direkt davor? Prüfe, ob sein Name fehlt.",
  "passend": [
   "November",
   "im November",
   "Nov",
   "für November"
  ],
  "tipp": "Zähle die Monate ab September der Reihe nach auf. Vergleiche jeden mit der Liste.",
  "vergleich": "Null würde heissen, dass niemand mitgefahren ist. Der fehlende Eintrag sagt uns nicht, wie viele mitgefahren sind.",
  "zeigen": "Warum wäre es falsch, für den fehlenden Monat einfach null Fahrgäste einzutragen?"
 },
 {
  "abschnitt": "bne-4-reparatur-v1",
  "abweichend": [
   "Rad",
   "ein Rad",
   "das Rad",
   "Räder",
   "die Räder"
  ],
  "art": "wort",
  "basis": "A",
  "beispiel": "An einer Puppe ist der Mantel ganz, ein Schuh fehlt. Als Ersatz braucht sie einen passenden Schuh.",
  "format": "Schreibe den Namen des Teils in der Einzahl.",
  "frage": "Auf der Teileliste für ein Spielauto stehen Räder, Achsen und Türen. Alle Räder rollen und die Achsen sind gerade. Eine der beiden Türen fehlt. Welches Teil muss nachbestellt werden?",
  "grund": "Räder und Achsen sind in Ordnung. Das Auto braucht eine zweite Tür, damit wieder beide Türen da sind.",
  "hinweis": "Alle Räder sind schon da und rollen. Von welchen Teilen sollte das Auto zwei haben, hat aber nur eines?",
  "passend": [
   "Tür",
   "eine Tür",
   "die Tür",
   "Tuer",
   "eine Tuer",
   "die Tuer"
  ],
  "tipp": "Suche in der Beschreibung nach dem Wort «fehlt».",
  "vergleich": "Ich würde klären, auf welcher Seite die Tür fehlt. Eine rechte Tür passt vielleicht nicht auf die linke Seite.",
  "zeigen": "Was würdest du vor der Bestellung noch über das fehlende Teil wissen wollen? Begründe."
 },
 {
  "abschnitt": "bne-5-vergleich-v1",
  "abweichend": [
   "Klee",
   "bei Klee",
   "Anbieter Klee"
  ],
  "art": "wort",
  "basis": "A",
  "beispiel": "Vier Karten für 8 Franken kosten je 2 Franken. Bei sechs für 9 Franken sind es je 1 Franken 50. Das zweite Angebot ist pro Karte günstiger.",
  "format": "Schreibe den Namen des Anbieters.",
  "frage": "Für ein Klassenfest vergleicht das Team zwei Angebote für gleich grosse Hefte. Bei Klee kosten 18 Hefte 54 Franken. Bei Mohn kosten 24 Hefte 60 Franken. Wo ist der Preis pro Heft tiefer?",
  "grund": "Klee verlangt 5400 : 18 = 300 Rappen pro Heft. Bei Mohn sind es 6000 : 24 = 250 Rappen. Das sind 50 Rappen weniger pro Heft.",
  "hinweis": "Das Paket von Klee kostet insgesamt weniger. Wie viele Hefte erhältst du dafür im Vergleich zum anderen Paket?",
  "passend": [
   "Mohn",
   "bei Mohn",
   "Anbieter Mohn"
  ],
  "tipp": "Teile bei jedem Angebot den Preis durch die Anzahl Hefte. Du kannst in Rappen rechnen.",
  "vergleich": "Ich vergleiche 72 Hefte. Vier Pakete von Klee kosten 216 Franken, drei von Mohn 180 Franken. Für gleich viele Hefte zahle ich bei Mohn weniger.",
  "zeigen": "Wie könntest du die Angebote vergleichen, ohne den Preis für ein einzelnes Heft zu berechnen?"
 },
 {
  "abschnitt": "bne-5-zweck-v1",
  "abweichend": [
   "0"
  ],
  "art": "zahl",
  "basis": "A",
  "beispiel": "Sechs Kinder zeigen ein Bild in der Gruppe. Zwei davon möchten es auch im Schulhaus zeigen. Bis zu sechs Zusagen fürs Schulhaus fehlen noch vier.",
  "format": "Schreibe die Anzahl fehlender Zusagen in Ziffern.",
  "frage": "Für ein Hörspiel haben alle 12 Kinder der Aufführung im Klassenraum zugestimmt. Für den Elternabend gibt es bisher 7 Zusagen. Wie viele Zusagen fehlen für den Elternabend, wenn alle 12 zustimmen sollen?",
  "grund": "Die zwölf Zusagen gelten für die Klasse. Für den Elternabend gibt es sieben. Bis zu zwölf fehlen 12 − 7 = 5 Zusagen.",
  "hinweis": "Alle zwölf haben der Aufführung in der Klasse zugestimmt. Welche Zahl gilt ausdrücklich für den Elternabend?",
  "passend": [
   "5"
  ],
  "tipp": "Betrachte nur die Zusagen für den gefragten Anlass. Ergänze von dort bis zur Gruppengrösse.",
  "vergleich": "Die Zahlen gehören zu verschiedenen Anlässen. Wer bei beiden zustimmt, würde zudem doppelt gezählt.",
  "zeigen": "Weshalb kann man die beiden Zahlen nicht einfach zusammenzählen, um die Frage zu beantworten?"
 },
 {
  "abschnitt": "bne-6-konflikt-v1",
  "abweichend": [
   "40"
  ],
  "art": "zahl",
  "basis": "B",
  "beispiel": "Bei 8 zu 4 Stimmen und 60 Minuten stehen 12 Stimmen für 60 Minuten. Die kleinere Gruppe erhält viermal fünf, also 20 Minuten.",
  "format": "Schreibe die Minuten in Ziffern.",
  "frage": "Die Klasse hat den Werkraum 80 Minuten. 15 Stimmen gehen an den Modellbau, 9 an den Stoffdruck. Die Zeit wird genau im Verhältnis der Stimmen geteilt. Wie viele Minuten erhält der Stoffdruck?",
  "grund": "15 Stimmen geben fünf Pakete mit je drei Stimmen. 9 Stimmen geben drei solche Pakete. Die 80 Minuten ergeben zehn Minuten je Paket. Drei Pakete bringen dem Stoffdruck 30 Minuten.",
  "hinweis": "40 Minuten wären die Hälfte. Haben beide Projekte gleich viele Stimmen? Vergleiche ihre Anteile.",
  "passend": [
   "30"
  ],
  "tipp": "Fasse je drei Stimmen zu einem Paket zusammen. Wie viele Pakete gibt es insgesamt, wie viele für den Stoffdruck?",
  "vergleich": "Für den Modellbau bleiben 50 Minuten. 50 zu 30 ergibt gekürzt 5 zu 3. Auch 15 zu 9 kürzt sich zu 5 zu 3.",
  "zeigen": "Wie lässt sich am Ergebnis prüfen, ob sich die beiden Zeiten wirklich wie die Stimmen verhalten?"
 },
 {
  "abschnitt": "bne-6-quellen-zusatz",
  "abweichend": [
   "37"
  ],
  "art": "zahl",
  "basis": "B",
  "beispiel": "Ein Büro spart 18 Blätter, die Druckerei braucht 7 mehr. Zusammen sparen sie 18 − 7 = 11 Blätter.",
  "format": "Schreibe die eingesparten Kilogramm in Ziffern.",
  "frage": "Für dieselbe Anzahl Pakete braucht ein Versandhaus jetzt 26 kg weniger Karton. Der Zulieferer braucht dafür 11 kg mehr. Alle anderen Mengen bleiben gleich. Wie viele Kilogramm Karton sparen beide zusammen?",
  "grund": "Die zusätzlichen 11 kg beim Zulieferer verkleinern die Ersparnis von 26 kg. Für beide Orte bleiben 26 − 11 = 15 kg weniger Karton.",
  "hinweis": "37 erhältst du durch Zusammenzählen der beiden Zahlen. An welchem Ort steigt der Verbrauch und wie wirkt sich das auf die Ersparnis aus?",
  "passend": [
   "15"
  ],
  "tipp": "Starte mit der Einsparung des Versandhauses. Ein Teil davon wird am anderen Ort wieder gebraucht.",
  "vergleich": "Wenn der Zulieferer genau 26 kg mehr braucht, gleichen sich Zunahme und Abnahme aus. Zusammen bleibt der Verbrauch gleich.",
  "zeigen": "Wie müsste sich die Menge beim Zulieferer ändern, damit insgesamt überhaupt kein Karton gespart wird?"
 },
 {
  "abschnitt": "musik-1-klang-v1",
  "abweichend": [
   "2"
  ],
  "art": "zahl",
  "basis": "A",
  "beispiel": "Bei «leer, Punkt» ist gleich im ersten Feld Pause. Ich schreibe 1.",
  "format": "Schreibe die Nummer des Feldes als Ziffer.",
  "frage": "Vier Felder zeigen, wann die Maus trommelt. Du liest «Punkt, Punkt, leer, Punkt». Leer heisst Pause. In welchem Feld macht sie Pause?",
  "grund": "Nach zwei Punkten kommt das leere Feld. Die Pause ist an Platz 3.",
  "hinweis": "Im zweiten Feld ist ein Punkt. Schau, was danach kommt.",
  "passend": [
   "3"
  ],
  "tipp": "Gehe von links nach rechts. Zähle jedes Feld mit.",
  "vergleich": "Ich sehe am Anfang und am Ende ein leeres Feld. Die Pausen sind in Feld 1 und Feld 4.",
  "zeigen": "Wo sind bei «leer, Punkt, Punkt, leer» die Pausen? Erkläre."
 },
 {
  "abschnitt": "musik-1-paar-v2",
  "abweichend": [
   "Lu"
  ],
  "art": "wort",
  "basis": "B",
  "beispiel": "Mimi ruft einmal, Lili dreimal. Bei Lili stehen mehr Punkte. Sie ruft öfter.",
  "format": "Schreibe den Namen des Vogels.",
  "frage": "Drei Vögel singen gleich lang. Pip piepst zweimal, Flo fünfmal und Lu viermal. Wer piepst am häufigsten?",
  "grund": "Flo piepst fünfmal. Das ist mehr als viermal und mehr als zweimal.",
  "hinweis": "Lu piepst viermal. Gibt es noch einen Vogel mit mehr Rufen?",
  "passend": [
   "Flo"
  ],
  "tipp": "Stell dir für jedes Piepsen einen Punkt vor.",
  "vergleich": "Lu hat jetzt sechs Rufe. Das ist einer mehr als bei Flo.",
  "zeigen": "Lu piepst noch zweimal dazu. Wer hat nun die meisten Rufe? Warum?"
 },
 {
  "abschnitt": "musik-2-tempo-v1",
  "abweichend": [
   "3"
  ],
  "art": "zahl",
  "basis": "A",
  "beispiel": "In «leise, stark, leise» steht stark an zweiter Stelle. Die Betonung liegt auf 2.",
  "format": "Schreibe die Nummer des starken Schlags als Ziffer.",
  "frage": "Ein Lied hat fünf Schläge. Nur ein Schlag ist stark. Im Plan steht «leise, leise, leise, stark, leise». Auf welcher Zahl liegt die Betonung?",
  "grund": "Drei leise Schläge gehen voran. Der nächste Schlag ist stark und trägt die Nummer 4.",
  "hinweis": "Bei drei ist der letzte leise Schlag vor der Betonung. Zähle bis zum starken Schlag weiter.",
  "passend": [
   "4"
  ],
  "tipp": "Der erste leise Schlag zählt als eins.",
  "vergleich": "Ich plane vier leise Schläge. Erst der fünfte Schlag ist stark.",
  "zeigen": "Wie klingt die Folge, wenn die Betonung einen Platz später kommt?"
 },
 {
  "abschnitt": "musik-2-saite-v1",
  "abweichend": [
   "4"
  ],
  "art": "zahl",
  "basis": "A",
  "beispiel": "Beim Ruf «kurz, lang, lang» klingt auch im Echo nur der erste Ton kurz. Das ist 1 kurzer Ton.",
  "format": "Gib die Anzahl kurzer Töne als Ziffer ein.",
  "frage": "Ein Horn ruft «lang, kurz, kurz, lang». Das Echo soll genau gleich klingen. Wie oft muss im Echo ein kurzer Ton zu hören sein?",
  "grund": "Die beiden mittleren Töne sind kurz. Das Echo übernimmt sie genau. Darum hat es 2 kurze Töne.",
  "hinweis": "Vier Töne bilden den ganzen Ruf. Welche davon sind lang?",
  "passend": [
   "2"
  ],
  "tipp": "Suche im Ruf jedes Mal das Wort «kurz».",
  "vergleich": "Nein. Schon der Anfang ist anders. Der Ruf beginnt lang, dieses Echo beginnt kurz.",
  "zeigen": "Ein Echo klingt «kurz, kurz, lang, lang». Es hat ebenso viele kurze Töne. Passt es genau? Begründe."
 },
 {
  "abschnitt": "musik-3-melodie-v1",
  "abweichend": [
   "KSSK",
   "K S S K",
   "K-S-S-K",
   "K, S, S, K",
   "K,S,S,K"
  ],
  "art": "wort",
  "basis": "A",
  "beispiel": "R steht für Ruf und T für Trommel. Trommel, Ruf, Trommel ergibt TRT.",
  "format": "Schreib die vier Buchstaben ohne Abstand.",
  "frage": "Beim Schulfest steht K für einen Klatschteil und S für ein Lied. Zuerst kommt das Lied, dann der Klatschteil zweimal, zum Schluss wieder das Lied. Wie lautet der Plan?",
  "grund": "An beiden Enden steht S für das Lied. Die beiden Klatschteile in der Mitte ergeben KK. Der ganze Plan lautet SKKS.",
  "hinweis": "Mit K am Anfang würde es mit Klatschen losgehen. Wie beginnt das Fest?",
  "passend": [
   "SKKS",
   "S K K S",
   "S-K-K-S",
   "S, K, K, S",
   "S,K,K,S"
  ],
  "tipp": "Übersetze Teil für Teil. Auch eine Wiederholung bekommt einen Buchstaben.",
  "vergleich": "Ich ändere nur das letzte S in K. Der neue Plan ist SKKK.",
  "zeigen": "Was ändert sich im Plan, wenn nur der letzte Teil durch Klatschen ersetzt wird?"
 },
 {
  "abschnitt": "musik-3-lautstaerke-v1",
  "abweichend": [
   "lauter",
   "stärker",
   "kräftiger"
  ],
  "art": "wort",
  "basis": "A",
  "beispiel": "Eine Rassel verdeckt das Flötensolo. Mit einer leiseren Rassel hört man das Solo wieder besser.",
  "format": "Schreibe ein Wort für die Änderung der Lautstärke.",
  "frage": "Im Schattenspiel übertönt die Pauke den Text. Die Stimme bleibt gleich. Nur die Lautstärke der Pauke darf sich ändern. Wie soll sie im Vergleich zu vorher klingen, damit man die Wörter besser hört?",
  "grund": "Die Stimme bleibt gleich stark. Wenn die Pauke leiser klingt, hebt sich der Text besser ab.",
  "hinweis": "Stell dir vor, die Pauke verdeckt jetzt schon Wörter. Würde mehr Stärke die Stimme deutlicher machen?",
  "passend": [
   "leiser",
   "schwächer",
   "sanfter",
   "gedämpfter",
   "weniger laut",
   "viel leiser"
  ],
  "tipp": "Welcher Klang soll sich weniger in den Vordergrund drängen?",
  "vergleich": "Die Pauke könnte lauter werden. Die Abstände zwischen den Schlägen können gleich bleiben.",
  "zeigen": "Wenn der Text endet, soll die Pauke besonders auffallen. Was könnte sich ändern, was gleich bleiben?"
 },
 {
  "abschnitt": "musik-4-puls-v1",
  "abweichend": [
   "9"
  ],
  "art": "zahl",
  "basis": "B",
  "beispiel": "Beginnt eine Stimme auf 2 und wartet die andere drei Schläge, so wartet sie auf 2, 3 und 4. Ihr Einsatz kommt auf 5.",
  "format": "Gib die Schlagnummer als Zahl ein.",
  "frage": "Die erste Stimme eines Kanons beginnt auf Schlag 5. Die zweite Stimme wartet ab diesem Einsatz genau fünf ganze Schläge. Auf welchem Schlag beginnt sie?",
  "grund": "Die zweite Stimme wartet auf 5, 6, 7, 8 und 9. Erst auf 10 beginnt sie zu singen.",
  "hinweis": "Die Stimme wartet ab Schlag 5. Wie viele ganze Schläge sind vorbei, wenn die 9 beginnt?",
  "passend": [
   "10"
  ],
  "tipp": "Der Schlag mit dem ersten Einsatz ist der erste Warteschlag.",
  "vergleich": "Von der 10 aus zähle ich wieder fünf Schläge Abstand. Die dritte Stimme beginnt auf 15.",
  "zeigen": "Eine dritte Stimme setzt im gleichen Abstand nach der zweiten ein. Erkläre, wo ihr Einsatz liegt."
 },
 {
  "abschnitt": "musik-4-vertiefung-zeichen-v1",
  "abweichend": [
   "oben",
   "ganz oben",
   "der oberste",
   "der obere Kreis"
  ],
  "art": "wort",
  "basis": "A",
  "beispiel": "Ein Kreis mit 4 cm Durchmesser links und einer mit 1 cm rechts liegen gleich hoch. Der linke Ton ist lauter, weil sein Kreis grösser ist.",
  "format": "Nenne die Lage des Kreises mit den Wörtern aus dem Text.",
  "frage": "Drei Kreise zeigen Töne. Je grösser ein Kreis, desto lauter der Ton. Die Höhe im Bild steht für die Tonhöhe. Oben ist der Durchmesser 2 cm, in der Mitte 5 cm und unten 3 cm. Wo liegt der lauteste Ton?",
  "grund": "Der mittlere Kreis hat mit 5 cm den grössten Durchmesser. Seine Lage zeigt eine mittlere Tonhöhe.",
  "hinweis": "Der obere Kreis steht für den höchsten Ton. Welchen Durchmesser hat er im Vergleich zu den anderen?",
  "passend": [
   "in der Mitte",
   "Mitte",
   "mittig",
   "in der Bildmitte",
   "der mittlere",
   "der mittlere Kreis"
  ],
  "tipp": "Achte darauf, welches Merkmal die Stärke des Tons zeigt.",
  "vergleich": "Der Ton wird höher. Er bleibt gleich laut, weil sich die Grösse des Kreises nicht ändert.",
  "zeigen": "Was ändert sich am Klangzeichen, wenn der grösste Kreis gleich gross bleibt, aber höher rückt?"
 },
 {
  "abschnitt": "musik-5-werte-v1",
  "abweichend": [
   "2"
  ],
  "art": "zahl",
  "basis": "B",
  "beispiel": "Von fünf Schlägen sind zwei durch Viertel belegt. Die übrigen drei Schläge haben Platz für sechs Achtel.",
  "format": "Schreibe die Anzahl der noch fehlenden Achtel als Zahl.",
  "frage": "Für einen Tanz sind sechs Schläge vorgesehen. Drei Viertel und zwei Achtel sind schon im Plan. Ein Viertel dauert einen Schlag, ein Achtel einen halben. Wie viele Achtel füllen den freien Rest?",
  "grund": "Drei Viertel und zwei Achtel dauern zusammen vier Schläge. Zwei Schläge bleiben, also 4 Achtel.",
  "hinweis": "Zwei Schläge sind noch frei. Wie viele Achtel brauchst du für jeden davon?",
  "passend": [
   "4"
  ],
  "tipp": "Rechne zuerst die schon verplanten Töne in ganze Schläge um.",
  "vergleich": "Ein ganzer Schlag mehr wäre frei. Dafür brauche ich zwei weitere Achtel, insgesamt sechs.",
  "zeigen": "Wie würde sich die Zahl der fehlenden Achtel ändern, wenn eines der drei Viertel wegfiele?"
 },
 {
  "abschnitt": "musik-5-begriffe-v2",
  "abweichend": [
   "4"
  ],
  "art": "zahl",
  "basis": "B",
  "beispiel": "Sechs Schläge zu je einer Sekunde dauern sechs Sekunden. In derselben Zeit haben zwölf halbe Sekunden Platz.",
  "format": "Gib die Anzahl der Schläge als Zahl ein.",
  "frage": "Ein Musikstück hat zwei gleich lange Teile. Im ersten Teil dauert jeder Schlag eine halbe Sekunde und im zweiten eine Viertelsekunde. Wie viele Schläge hat der zweite Teil, wenn der erste 8 Schläge hat?",
  "grund": "Die acht halben Sekunden ergeben vier Sekunden. Bei vier Schlägen pro Sekunde sind das im zweiten Teil 16 Schläge.",
  "hinweis": "Vier Schläge von je einer Viertelsekunde füllen eine Sekunde. Wie lange dauert der ganze erste Teil?",
  "passend": [
   "16"
  ],
  "tipp": "Vergleiche, wie viele kurze Schläge in einen langen passen.",
  "vergleich": "Die einzelnen Töne könnten schwächer sein. Das verändert ihre Lautstärke und lässt die kürzeren Zeitabstände bestehen.",
  "zeigen": "Wie könnte der zweite Teil trotz des schnelleren Pulses leiser klingen?"
 },
 {
  "abschnitt": "musik-6-aufnahme-v2",
  "abweichend": [
   "2"
  ],
  "art": "zahl",
  "basis": "B",
  "beispiel": "Zwei Stimmen singen denselben Ruf und eine Geige spielt eine andere Melodie. Fällt eine Stimme weg, bleiben beide Melodien erhalten.",
  "format": "Schreibe die Anzahl verschiedener Melodien als Zahl.",
  "frage": "In einer Aufnahme spielen ein Cello und ein Horn dieselbe Melodie. Drei Flöten spielen zusammen eine zweite. Eine Stimme singt gleichzeitig eine dritte. Wie viele verschiedene Melodien hört man noch, wenn nur das Horn ausfällt?",
  "grund": "Das Cello behält die erste Melodie. Die Flöten spielen die zweite und die Stimme singt die dritte. Damit bleiben 3 Melodien.",
  "hinweis": "Die Hornspur fehlt. Prüfe, ob damit auch die Melodie des Horns ganz verschwunden ist.",
  "passend": [
   "3"
  ],
  "tipp": "Ordne die Klangquellen zuerst nach ihren Melodien.",
  "vergleich": "Ohne die Stimme fehlt die dritte Melodie. Auch der Ausfall des Cellos wäre möglich, weil das Horn bereits fehlt.",
  "zeigen": "Welche einzelne weitere Spur müsste ausfallen, damit nur zwei Melodien übrig bleiben? Begründe eine Möglichkeit."
 },
 {
  "abschnitt": "musik-6-tempozahl-v2",
  "abweichend": [
   "12"
  ],
  "art": "zahl",
  "basis": "A",
  "beispiel": "Bei Abständen von zwei und fünf Schlägen und einem Start auf 1 treffen sich die Reihen nach zehn Schlägen wieder, also auf 11.",
  "format": "Schreibe die Nummer des Schlags als Zahl.",
  "frage": "Beim ersten Schlag beginnen ein Bass und ein Klavier gemeinsam. Der Bass setzt dann alle vier Schläge ein, das Klavier alle sechs Schläge. Auf welchem Schlag beginnen sie zum ersten Mal wieder zusammen?",
  "grund": "Der Bass beginnt auf 1, 5, 9 und 13, das Klavier auf 1, 7 und 13. Erst die 13 gehört wieder zu beiden Reihen.",
  "hinweis": "Der Abstand beträgt zwölf Schläge. Welche Nummer trägt der Anfangsschlag?",
  "passend": [
   "13"
  ],
  "tipp": "Zähle für beide Reihen ab Schlag 1 weiter. Suche die nächste gemeinsame Nummer.",
  "vergleich": "Der ganze Plan verschiebt sich um zwei Schläge. Das neue Treffen liegt auf 15.",
  "zeigen": "Beide setzen erst auf Schlag 3 gemeinsam ein. Die Abstände bleiben gleich. Wie findest du ihr nächstes Treffen?"
 },
 {
  "abschnitt": "gestalten-1-linie-v1",
  "abweichend": [
   "krumm",
   "gebogen",
   "kurvig"
  ],
  "art": "wort",
  "basis": "A",
  "beispiel": "Ein Strich entlang der langen Kante eines rechteckigen Hefts läuft gerade.",
  "format": "Schreib ein Wort.",
  "frage": "Eine Linie läuft von einem Stern zum nächsten. Sie macht keinen Bogen und keinen Knick. Wie verläuft sie?",
  "grund": "Eine gerade Linie behält ihre Richtung bis zum Ziel.",
  "hinweis": "Siehst du auf dem Weg irgendwo eine Kurve?",
  "passend": [
   "gerade",
   "geradlinig",
   "schnurgerade",
   "ganz gerade",
   "kerzengerade",
   "geradeaus"
  ],
  "tipp": "Stell dir einen straff gespannten Faden vor.",
  "vergleich": "Am Ufer ändert die Linie ihre Richtung. Sie macht einen Bogen.",
  "zeigen": "Eine andere Linie folgt dem Ufer eines runden Sees. Was ist anders?"
 },
 {
  "abschnitt": "gestalten-1-form-v1",
  "abweichend": [
   "2"
  ],
  "art": "zahl",
  "basis": "A",
  "beispiel": "Von 4 Herzen ist eines hell. Die anderen 3 sind dunkel.",
  "format": "Schreib eine Ziffer.",
  "frage": "Im Bild sind 5 Monde. Genau 2 sind hell. Alle anderen sind dunkel. Wie viele dunkle Monde sind es?",
  "grund": "Von 5 Monden bleiben nach den 2 hellen noch 3 dunkle übrig.",
  "hinweis": "Die 2 zählt schon die hellen Monde. Welche fehlen noch?",
  "passend": [
   "3"
  ],
  "tipp": "Stell dir vor, du deckst die hellen Monde ab.",
  "vergleich": "Neben einem hellen Mond wären vier dunkle zu sehen.",
  "zeigen": "Wie sähe das Bild mit 5 Monden aus, wenn nur einer hell wäre?"
 },
 {
  "abschnitt": "gestalten-2-bildteil-v2",
  "abweichend": [
   "Boot",
   "ein Boot",
   "das Boot"
  ],
  "art": "wort",
  "basis": "B",
  "beispiel": "Bei einem Apfel links und einer Birne rechts zeigt das Loch ganz links den Apfel.",
  "format": "Schreib den Namen aus der Reihe.",
  "frage": "Hinter einer Karte liegen drei Bilder. Links ist ein Hut, in der Mitte ein Boot und rechts ein Eis. Ein kleines Loch zeigt nur das Bild ganz rechts. Was siehst du?",
  "grund": "Das Loch liegt über dem Eis. Das Papier verdeckt Hut und Boot.",
  "hinweis": "Das Boot liegt in der Mitte. Wo sitzt das Loch?",
  "passend": [
   "Eis",
   "ein Eis",
   "das Eis",
   "Glace",
   "eine Glace",
   "die Glace"
  ],
  "tipp": "Suche das letzte Bild von links.",
  "vergleich": "Ich plane das Loch ganz links über dem Hut.",
  "zeigen": "Wie könnte nur der Hut zu sehen sein?"
 },
 {
  "abschnitt": "gestalten-2-spur-v1",
  "abweichend": [
   "Umriss",
   "ein Umriss",
   "Herzumriss",
   "nur der Rand",
   "nur ein Umriss"
  ],
  "art": "wort",
  "basis": "A",
  "beispiel": "Ein Stempel mit einer ganz blau gefärbten Kreisfläche ergibt einen vollen blauen Kreis.",
  "format": "Schreib den Namen der Form.",
  "frage": "Ein Stempel hat vorne die Form eines Herzens. Seine ganze Vorderseite trägt rote Farbe. Welche Form hat der rote Abdruck auf dem Bild?",
  "grund": "Die volle Herzfläche gibt Farbe ab. So entsteht ein rotes Herz.",
  "hinweis": "Gibt nur der Rand Farbe ab oder auch die Mitte des Stempels?",
  "passend": [
   "Herz",
   "ein Herz",
   "rotes Herz",
   "ein rotes Herz",
   "Herzform",
   "herzförmig"
  ],
  "tipp": "Denk an die Fläche, die das Papier berührt.",
  "vergleich": "Eine rote Herzlinie wäre zu sehen. Innen bliebe das Papier frei.",
  "zeigen": "Wie sähe das Herz aus, wenn nur der Rand Farbe trüge?"
 },
 {
  "abschnitt": "gestalten-3-vertiefung-spielzeug-v1",
  "abweichend": [
   "Korb",
   "der Korb"
  ],
  "art": "wort",
  "basis": "B",
  "beispiel": "Eine Muschel liegt auf dem Sand. Auf der Muschel liegt eine Perle. So ist die Muschel in der Mitte.",
  "format": "Schreib den Namen des Teils.",
  "frage": "Im Bild verdeckt ein Korb einen Teil der Bank. Die Bank verdeckt einen Teil der Hecke. Du planst drei Papierlagen. Welches Teil gehört in die Mitte?",
  "grund": "Die Bank liegt über der Hecke und unter dem Korb. Sie ist die mittlere Lage.",
  "hinweis": "Kann der Korb die Bank verdecken, wenn er unter ihr liegt?",
  "passend": [
   "Bank",
   "die Bank",
   "eine Bank"
  ],
  "tipp": "Suche das Teil, das etwas verdeckt und selbst verdeckt wird.",
  "vergleich": "Dann verdeckt die Bank einen Teil des Korbs.",
  "zeigen": "Was ändert sich, wenn Korb und Bank ihren Platz tauschen und sich noch überlappen?"
 },
 {
  "abschnitt": "gestalten-3-vertiefung-schablone-v2",
  "abweichend": [
   "2"
  ],
  "art": "zahl",
  "basis": "B",
  "beispiel": "Bei Herz, Herz, Mond, Herz, Herz, Mond hat das Stück 3 Zeichen.",
  "format": "Schreib die Anzahl als Ziffer.",
  "frage": "Eine Borte wiederholt immer dieselbe Folge. Du siehst Stern, Punkt, Punkt, Blatt, Stern, Punkt, Punkt, Blatt. Wie viele Zeichen hat das kürzeste Stück, das zweimal genau passt?",
  "grund": "Stern, Punkt, Punkt und Blatt sind 4 Zeichen. Danach beginnt dieselbe Folge erneut.",
  "hinweis": "Vergleiche die ersten zwei Zeichen mit den nächsten zwei. Stimmen beide Plätze überein?",
  "passend": [
   "4"
  ],
  "tipp": "Beim nächsten Stern beginnt das Stück von vorn.",
  "vergleich": "Es fehlen noch zwei Punkte und ein Blatt.",
  "zeigen": "Was kommt nach dem nächsten Stern bis zum Ende seines Stücks?"
 },
 {
  "abschnitt": "gestalten-4-sicht-v1",
  "abweichend": [
   "5"
  ],
  "art": "zahl",
  "basis": "B",
  "beispiel": "Ein Drachen steigt bis Bild 3 und sinkt ab Bild 4. Bild 3 zeigt den höchsten Punkt.",
  "format": "Schreib die Bildnummer als Ziffer.",
  "frage": "Eine Bildfolge zeigt eine Feder. Von Bild 1 bis Bild 4 steigt sie immer höher, im fünften und letzten Bild sinkt sie. In welchem Bild ist ihr Abstand zum Boden am grössten?",
  "grund": "Bis Bild 4 nimmt der Abstand zu. Im fünften Bild ist er wieder kleiner.",
  "hinweis": "In welchem Bild beginnt die Feder schon zu sinken?",
  "passend": [
   "4"
  ],
  "tipp": "Suche das letzte Bild des Aufstiegs.",
  "vergleich": "Die Feder steht tiefer als in Bild 5 und näher am Boden.",
  "zeigen": "Wie zeichnest du ein sechstes Bild, wenn die Feder weiter sinkt?"
 },
 {
  "abschnitt": "gestalten-4-vertiefung-himmel-v1",
  "abweichend": [
   "Nebel",
   "dem Nebel",
   "vor dem Nebel"
  ],
  "art": "wort",
  "basis": "B",
  "beispiel": "Ein grauer Vogel hebt sich von weissem Schnee besser ab als von gleich grauen Wolken.",
  "format": "Schreib das Nomen aus dem Text.",
  "frage": "Auf dem Bild ist ein hellgelber Stern zu sehen. Dahinter liegen eine dunkle Nacht und ein Nebel, der fast so hell wie der Stern ist. Vor welchem Bildteil erkennst du den Rand des Sterns besser?",
  "grund": "Die dunkle Nacht und der helle Stern unterscheiden sich stark. Im Nebel verschwindet der Rand fast.",
  "hinweis": "Vergleiche, wie hell Stern und Nebel nebeneinander sind.",
  "passend": [
   "Nacht",
   "der Nacht",
   "dunkle Nacht",
   "der dunklen Nacht",
   "vor der Nacht",
   "vor der dunklen Nacht"
  ],
  "tipp": "Achte auf den Unterschied zwischen dem Stern und seiner Umgebung.",
  "vergleich": "Vor der Nacht ist der Rand kaum mehr zu sehen. Vor dem hellen Nebel fällt er auf.",
  "zeigen": "Was geschieht mit dem Rand, wenn der Stern so dunkel wie die Nacht wird?"
 },
 {
  "abschnitt": "gestalten-5-tiefe-v1",
  "abweichend": [
   "3"
  ],
  "art": "zahl",
  "basis": "A",
  "beispiel": "Bei zwei gleichen Stühlen mit Bildhöhen 9 cm und 4 cm wirkt der 9 cm hohe Stuhl näher.",
  "format": "Schreib die Zahl ohne Einheit.",
  "frage": "Drei gleich hohe Bäume stehen an einem Weg. Die Regel lautet «je weiter weg, desto kleiner im Bild». Die Bildhöhen sind 3 cm, 11 cm und 7 cm. Wie hoch in Zentimetern ist im Bild der Baum, der dir am nächsten steht?",
  "grund": "11 cm ist die grösste der drei Höhen. Sie gehört zum nächsten Baum.",
  "hinweis": "Für welchen Baum steht die kleinste Zeichnung nach der Regel?",
  "passend": [
   "11"
  ],
  "tipp": "Ordne die Bildhöhen von gross nach klein.",
  "vergleich": "Der junge Baum kann schon in Wirklichkeit kleiner sein. Die Bildhöhe allein verrät dann die Entfernung nicht.",
  "zeigen": "Warum wäre der Schluss bei einem jungen und einem ausgewachsenen Baum unsicher?"
 },
 {
  "abschnitt": "gestalten-5-druck-v1",
  "abweichend": [
   "links",
   "nach links",
   "gegen links"
  ],
  "art": "wort",
  "basis": "A",
  "beispiel": "Eine Nase links auf der Druckfläche erscheint im Abdruck rechts.",
  "format": "Schreib die Richtung als Wort.",
  "frage": "Für ein Bild soll der Schnabel einer Ente nach links zeigen. Die Ente wird einmal gestempelt. Du schaust gerade auf die Druckfläche. Oben bleibt oben. Wohin muss der Schnabel dort zeigen?",
  "grund": "Der Abdruck vertauscht links und rechts. Für einen Schnabel links muss er auf der Druckfläche rechts sein.",
  "hinweis": "Stell dir vor, wie beim Abdruck die Seiten wechseln.",
  "passend": [
   "rechts",
   "nach rechts",
   "gegen rechts",
   "zur rechten Seite",
   "auf die rechte Seite"
  ],
  "tipp": "Stell dir vor, die Druckfläche wird wie eine Buchseite umgeklappt.",
  "vergleich": "Er gehört oben rechts auf die Druckfläche. Die Höhe bleibt gleich.",
  "zeigen": "Wie planst du einen Punkt, der im Druck oben links liegen soll?"
 },
 {
  "abschnitt": "gestalten-5-vertiefung-film-v1",
  "abweichend": [
   "4"
  ],
  "art": "zahl",
  "basis": "A",
  "beispiel": "Von 5 bis 11 in zwei Schritten sind es 3 je Schritt. Die nächste Marke ist 8.",
  "format": "Schreib die Nummer der Marke in Ziffern.",
  "frage": "Ein Lift fährt von Bild zu Bild gleich weit hinauf. Die Marken 1, 2, 3 und so weiter folgen nach oben in gleichen Abständen. In Bild 1 ist er bei Marke 6, in Bild 5 bei Marke 22. Bei welcher Marke ist er in Bild 2?",
  "grund": "22 minus 6 ergibt 16. Vier Schritte sind je 4 lang. Nach dem ersten Schritt steht der Lift bei 6 plus 4, also 10.",
  "hinweis": "Du hast die Länge eines Schritts. Bei welcher Marke beginnt er?",
  "passend": [
   "10"
  ],
  "tipp": "Zwischen fünf Bildern gibt es vier Schritte.",
  "vergleich": "Von 18 bis zum Ende bei 22 bleibt genau ein Schritt von 4.",
  "zeigen": "Wie erkennst du, ob Marke 18 für das vierte Bild stimmt?"
 },
 {
  "abschnitt": "gestalten-6-vertiefung-plakate-v1",
  "abweichend": [
   "17"
  ],
  "art": "zahl",
  "basis": "B",
  "beispiel": "Finden 12 statt 9 Kinder den Titel, sind das 3 mehr.",
  "format": "Schreib den Unterschied als Zahl in Ziffern.",
  "frage": "Auf zwei sonst gleichen Plakaten steht der Preis mit und ohne Kreis. Je 20 Kinder sehen eine Version gleich lang. Mit Kreis nennen 17 den Preis richtig, ohne Kreis 11. Wie viele Kinder mehr sind es mit Kreis?",
  "grund": "17 minus 11 ergibt 6. Bei diesem Vergleich erkannten sechs Kinder mehr den Preis mit Kreis.",
  "hinweis": "17 Kinder nennen den Preis mit Kreis richtig. Wie viele sind es ohne Kreis? Vergleiche die Zahlen.",
  "passend": [
   "6"
  ],
  "tipp": "Vergleiche die Trefferzahlen der gleich grossen Gruppen.",
  "vergleich": "Die Grösse könnte mitgeholfen haben. Dann lässt sich die Wirkung des Kreises allein schwer beurteilen.",
  "zeigen": "Was wäre unklar, wenn der Preis im Kreis zugleich grösser gedruckt wäre?"
 },
 {
  "abschnitt": "gestalten-6-perspektive-v2",
  "abweichend": [
   "8"
  ],
  "art": "zahl",
  "basis": "A",
  "beispiel": "Eine Figur von Marke 1 cm bis 5 cm misst 4 cm.",
  "format": "Schreib die Länge in Ziffern ohne Einheit.",
  "frage": "Auf einem Foto liegt ein Massstab direkt neben einer Miniaturbrücke, gleich weit von der Kamera entfernt. Die Brücke reicht von der Marke 2 cm bis 8 cm. Wie lang ist sie in Zentimetern?",
  "grund": "Der mitfotografierte Massstab zeigt eine Strecke von 8 minus 2, also 6 cm.",
  "hinweis": "Liegt das erste Ende wirklich beim Nullstrich?",
  "passend": [
   "6"
  ],
  "tipp": "Zähle die Abstände zwischen den beiden Marken.",
  "vergleich": "Durch die Entfernung würde er kleiner wirken. Die Striche liessen sich der Brücke nicht direkt zuordnen.",
  "zeigen": "Weshalb wäre ein Massstab weit hinter der Brücke als Vergleich schlechter?"
 },
 {
  "abschnitt": "technik-1-stoff-v1",
  "abweichend": [
   "Pia"
  ],
  "art": "wort",
  "basis": "A",
  "beispiel": "Ein Stand von 3 Kästchen ist breiter als einer von 1 Kästchen.",
  "format": "Schreib den Namen des Kindes.",
  "frage": "Pia und Tim zeichnen je ein Schild. Alle Kästchen auf ihren Plänen sind gleich gross. Bei Pia sind die beiden Füsse des Schilds 2 Kästchen auseinander, bei Tim 4. Wer zeichnet den breiteren Stand?",
  "grund": "Bei Tim liegen die Füsse des Schilds 4 Kästchen auseinander. Das ist mehr als bei Pia mit 2 Kästchen.",
  "hinweis": "Bei Pia liegen nur 2 Kästchen zwischen den Füssen. Vergleiche das mit 4.",
  "passend": [
   "Tim"
  ],
  "tipp": "Wo stehen die Füsse weiter auseinander?",
  "vergleich": "Im Plan rücken die Füsse von Pias Schild weiter auseinander, bis es auch 4 Kästchen sind.",
  "zeigen": "Wie könnte Pias Schild gleich breit stehen wie das von Tim?"
 },
 {
  "abschnitt": "technik-1-rollen-v1",
  "abweichend": [
   "Kreis",
   "ein Kreis",
   "rund"
  ],
  "art": "wort",
  "basis": "A",
  "beispiel": "In eine Öffnung wie ein Herz passt ein gleich grosses Herz.",
  "format": "Schreib den Namen der Form.",
  "frage": "Eine Schachtel hat oben ein Loch in Form eines Sterns. Ein Teil soll genau in das Loch passen und es ganz schliessen. Welche Form braucht das Teil?",
  "grund": "Alle Spitzen und Ecken müssen passen. Das geht mit einem gleich grossen Stern.",
  "hinweis": "Könnte ein runder Rand genau in die Spitzen des Lochs passen?",
  "passend": [
   "Stern",
   "ein Stern",
   "Sternform",
   "einen Stern",
   "sternförmig",
   "die Sternform"
  ],
  "tipp": "Stell dir das Loch wie einen Platz in einem Puzzle vor.",
  "vergleich": "Zwischen seinen Spitzen und dem Rand bleiben Lücken.",
  "zeigen": "Warum reicht ein Stern nicht, der kleiner als das Loch ist?"
 },
 {
  "abschnitt": "technik-2-plan-v1",
  "abweichend": [
   "7"
  ],
  "art": "zahl",
  "basis": "A",
  "beispiel": "Für eine Karte von 3 Kästchen mit je 1 Kästchen Platz sind es 1 plus 3 plus 1, also 5.",
  "format": "Schreib die Breite als Ziffer.",
  "frage": "Ein Foto ist 6 Kästchen breit. Es soll gerade in eine Hülle passen. Links und rechts soll je 1 Kästchen frei bleiben. Wie viele Kästchen breit muss die Öffnung genau sein?",
  "grund": "Links 1, in der Mitte 6 und rechts 1 ergeben zusammen 8 Kästchen.",
  "hinweis": "Ein zusätzliches Kästchen reicht für eine Seite. Was ist mit der anderen?",
  "passend": [
   "8"
  ],
  "tipp": "Zähle erst den linken Rand, dann das Foto, dann den rechten Rand.",
  "vergleich": "Das Foto ist ein Kästchen breiter. Die Öffnung braucht jetzt 9 Kästchen.",
  "zeigen": "Was ändert sich bei einem 7 Kästchen breiten Foto mit denselben Rändern?"
 },
 {
  "abschnitt": "technik-2-vertiefung-bahn-v1",
  "abweichend": [
   "rechts",
   "nach rechts",
   "rechts oben",
   "nach rechts oben"
  ],
  "art": "wort",
  "basis": "B",
  "beispiel": "Ist eine Rinne rechts tiefer, laufen Tropfen nach rechts.",
  "format": "Schreib die Richtung als Wort.",
  "frage": "Im Bild geht eine gerade Bahn von links unten nach rechts oben. Eine Murmel rollt von der Mitte abwärts. Zu welcher Seite rollt sie?",
  "grund": "Die linke Seite liegt tiefer. Dorthin führt die Bahn abwärts.",
  "hinweis": "Liegt das rechte Ende oben oder unten?",
  "passend": [
   "links",
   "nach links",
   "zur linken Seite",
   "links unten",
   "nach links unten",
   "gegen links"
  ],
  "tipp": "Suche die tiefere Seite der Bahn.",
  "vergleich": "Rechts müsste das tiefe Ende sein und links das hohe.",
  "zeigen": "Wie müsste die Bahn aussehen, damit die Murmel zur anderen Seite rollt?"
 },
 {
  "abschnitt": "technik-2-faden-v1",
  "abweichend": [
   "blau",
   "blauer",
   "blaue"
  ],
  "art": "wort",
  "basis": "B",
  "beispiel": "Bei «rosa, grau» folgt nach rosa, grau, rosa wieder grau.",
  "format": "Schreib das Farbwort.",
  "frage": "Ein Schal hat immer wieder die Streifenfolge «grün, rot, blau». Du siehst grün, rot, blau, grün. Welche Farbe hat der nächste Streifen?",
  "grund": "Nach dem zweiten Grün kommt wieder die zweite Farbe des Stücks. Sie ist rot.",
  "hinweis": "Welche Farbe liegt im ersten Stück zwischen Grün und Blau?",
  "passend": [
   "rot",
   "roter",
   "rote",
   "roter Streifen",
   "der rote Streifen",
   "die Farbe Rot"
  ],
  "tipp": "Schau, was direkt auf Grün folgt.",
  "vergleich": "Blau beendet das zweite Stück aus drei Streifen.",
  "zeigen": "Welche Farbe hat der sechste Streifen und warum?"
 },
 {
  "abschnitt": "technik-3-weben-v1",
  "abweichend": [
   "5"
  ],
  "art": "zahl",
  "basis": "A",
  "beispiel": "Bei «oben, unten, unten» stimmt Platz 2 noch. Auf Platz 3 müsste oben folgen.",
  "format": "Schreib die Platznummer als Ziffer.",
  "frage": "Ein Webplan soll immer zwischen unten und oben wechseln. Der erste Platz stimmt. Du liest «unten, oben, unten, oben, unten, unten, oben». An welchem Platz weicht der Plan zuerst ab?",
  "grund": "Bis Platz 5 wechselt die Lage. Auf «unten» an Platz 5 müsste an Platz 6 «oben» folgen.",
  "hinweis": "Der fünfte Platz folgt auf oben. Welche Lage ist dort richtig?",
  "passend": [
   "6"
  ],
  "tipp": "Suche die erste Stelle, an der dieselbe Lage zweimal kommt. Welcher der beiden Plätze müsste wechseln?",
  "vergleich": "Nach unten kommt oben und dann wieder unten. Auch Platz 7 muss sich ändern.",
  "zeigen": "Welche zwei Lagen passen nach dem fünften Platz?"
 },
 {
  "abschnitt": "technik-3-messen-v2",
  "abweichend": [
   "27"
  ],
  "art": "zahl",
  "basis": "A",
  "beispiel": "Für 10 cm fertige Höhe mit 3 cm oben und 1 cm unten braucht es 14 cm.",
  "format": "Schreib die Zahl ohne Einheit.",
  "frage": "Eine Stofffahne soll fertig 23 cm hoch sein. Für die obere Schlaufe werden 4 cm umgelegt, am unteren Rand 2 cm. Welche Höhe in Zentimetern braucht der Stoff vor dem Umlegen?",
  "grund": "Zu 23 cm kommen 4 cm und 2 cm. Vor dem Umlegen sind es 29 cm.",
  "hinweis": "Mit 27 cm ist die Schlaufe eingeplant. Was braucht der untere Rand?",
  "passend": [
   "29"
  ],
  "tipp": "Rechne beide umgelegten Stücke zur fertigen Höhe dazu.",
  "vergleich": "Der Stoff darf 1 cm kürzer sein. 28 cm reichen jetzt.",
  "zeigen": "Was ändert sich, wenn die Schlaufe nur noch 3 cm Stoff braucht?"
 },
 {
  "abschnitt": "technik-3-modell-v2",
  "abweichend": [
   "16"
  ],
  "art": "zahl",
  "basis": "B",
  "beispiel": "Eine Lücke von 10 Kästchen hat ihre Mitte bei 5 Kästchen.",
  "format": "Schreib den Abstand in Kästchen als Zahl.",
  "frage": "Ein Modellsteg überspannt 16 freie Kästchen. Eine dünne Stütze soll genau in die Mitte der Lücke. Wie viele Kästchen sind es vom rechten Rand der Lücke bis zur Mitte der Stütze?",
  "grund": "Zwei Strecken mit je 8 Kästchen ergeben zusammen 16 Kästchen.",
  "hinweis": "16 Kästchen reichen von einem Rand zum anderen. Wo liegt die Mitte?",
  "passend": [
   "8"
  ],
  "tipp": "Auf beiden Seiten der Stütze sollen gleich viele Kästchen liegen.",
  "vergleich": "Links bleiben 9 Kästchen. Die beiden Strecken sind verschieden lang.",
  "zeigen": "Wie überprüfst du eine Stütze, die 7 Kästchen vom rechten Rand liegt?"
 },
 {
  "abschnitt": "technik-4-vertiefung-rad-v1",
  "abweichend": [
   "links",
   "nach links",
   "gegen links"
  ],
  "art": "wort",
  "basis": "A",
  "beispiel": "Zeigt der obere Pfeil eines antreibenden Rads nach rechts, zeigt der obere Pfeil seines Nachbarn nach links.",
  "format": "Schreib die Richtung als Wort.",
  "frage": "Zwei Zahnräder greifen aussen ineinander. Ein Pfeil zeigt die Bewegung am obersten Punkt des ersten Rads nach links. Beide Räder siehst du von vorn. Wohin zeigt der Bewegungspfeil am obersten Punkt des zweiten Rads?",
  "grund": "Die Räder drehen sich entgegengesetzt. Darum zeigt der zweite Pfeil oben nach rechts.",
  "hinweis": "Wenn beide Pfeile oben nach links zeigen, drehen sich beide Räder gleich herum. Passt das zum Kontakt der Zähne?",
  "passend": [
   "rechts",
   "nach rechts",
   "gegen rechts",
   "zur rechten Seite",
   "auf die rechte Seite",
   "rechtsherum"
  ],
  "tipp": "Bei jedem äusseren Zahnkontakt wechselt der Drehsinn.",
  "vergleich": "Beim zweiten Kontakt kehrt die Richtung erneut um. Der Pfeil zeigt nach links wie beim ersten Rad.",
  "zeigen": "Wohin zeigt der obere Pfeil an einem dritten Rad, das nur ins zweite greift?"
 },
 {
  "abschnitt": "technik-4-schnitt-v1",
  "abweichend": [
   "oben",
   "von oben",
   "Oberkante"
  ],
  "art": "wort",
  "basis": "B",
  "beispiel": "Sind oben, rechts und unten geschlossen, bleibt links offen.",
  "format": "Schreib die Lage der offenen Seite als Wort.",
  "frage": "Für einen flachen Stoffumschlag liegen zwei Rechtecke übereinander. Links, oben und unten sind die Kanten ganz zugenäht. An welcher Seite lässt sich noch eine Karte einschieben?",
  "grund": "Von den vier Kanten sind drei verbunden. Nur die rechte Seite ist noch offen.",
  "hinweis": "Im Plan ist die obere Kante schon zugenäht. Welche Kante fehlt in der Liste?",
  "passend": [
   "rechts",
   "von rechts",
   "rechte Seite",
   "an der rechten Seite",
   "auf der rechten Seite",
   "rechtsseitig"
  ],
  "tipp": "Ein Rechteck hat vier Seiten. Gehe sie der Reihe nach durch.",
  "vergleich": "Links, oben und rechts werden verbunden. Die untere Kante bleibt frei.",
  "zeigen": "Wie müsste der Plan aussehen, wenn die Karte nur von unten hineinpassen soll?"
 },
 {
  "abschnitt": "technik-4-vergleich-v1",
  "abweichend": [
   "3"
  ],
  "art": "zahl",
  "basis": "B",
  "beispiel": "Bleibt ein Streifen 5 cm breit, braucht der andere ebenfalls 5 cm Breite.",
  "format": "Schreib die Zahl ohne Einheit.",
  "frage": "Zwei gleich lange Papierstreifen biegen sich unter derselben Last. Nur die Papiersorte soll sich unterscheiden. Der erste ist 7 cm breit, der zweite 4 cm. Wie breit muss der zweite für den Vergleich sein, in Zentimetern?",
  "grund": "Bei 7 cm sind beide Breiten gleich. Dann kann die unterschiedliche Breite das Ergebnis nicht mehr erklären.",
  "hinweis": "3 cm ist der Unterschied. Gesucht ist die ganze Breite nach der Änderung.",
  "passend": [
   "7"
  ],
  "tipp": "Für den Vergleich soll nur die Papiersorte wechseln.",
  "vergleich": "Nahe an einer Stütze kann derselbe Streifen anders nachgeben als in der Mitte.",
  "zeigen": "Warum sollte die Last bei beiden auch an derselben Stelle liegen?"
 },
 {
  "abschnitt": "technik-5-vertiefung-stoff-v1",
  "abweichend": [
   "6"
  ],
  "art": "zahl",
  "basis": "B",
  "beispiel": "Auf 20 cm mal 8 cm passen vier Teile von 5 cm Breite in jede von zwei Reihen mit 4 cm Höhe. Das gibt 8 Teile.",
  "format": "Schreib die Anzahl als Zahl in Ziffern.",
  "frage": "Ein Stoffrest von 24 cm mal 15 cm wird in Rechtecke von 8 cm mal 5 cm aufgeteilt. Ihre langen Seiten liegen parallel zur langen Stoffkante. Wie viele Teile passen ohne Lücken und ohne Verlust darauf?",
  "grund": "24 geteilt durch 8 ergibt 3 Teile pro Reihe. 15 geteilt durch 5 ergibt 3 Reihen. Dreimal 3 sind 9 Teile.",
  "hinweis": "Drei Teile passen in eine Reihe. Wie oft brauchst du die ganze Reihe bei einer Höhe von 15 cm?",
  "passend": [
   "9"
  ],
  "tipp": "Bestimme zuerst die Zahl der Teile nebeneinander, dann die Zahl der Reihen.",
  "vergleich": "Es bleiben zwei Reihen zu je drei Teilen, also sechs Teile.",
  "zeigen": "Wie viele Teile bleiben übrig, wenn eine ganze Reihe für eine Tasche reserviert ist?"
 },
 {
  "abschnitt": "technik-5-vertiefung-gummi-v1",
  "abweichend": [
   "91"
  ],
  "art": "zahl",
  "basis": "B",
  "beispiel": "Bei 42 cm und 50 cm beträgt der Unterschied 8 cm.",
  "format": "Schreib die Zahl ohne Einheit.",
  "frage": "In zwei Modellplänen ändert sich nur die Breite der Räder. Im Protokoll stehen bei gleichem Start 74 cm Rollweg mit schmalen und 91 cm mit breiten Rädern. Wie viele Zentimeter weiter rollte das Modell mit breiten Rädern?",
  "grund": "Von 74 bis 90 sind es 16 cm und bis 91 noch 1 cm. Das Modell rollte im Vergleich 17 cm weiter.",
  "hinweis": "91 cm ist der ganze zweite Weg. Welcher Teil liegt hinter dem Ende des ersten Wegs?",
  "passend": [
   "17"
  ],
  "tipp": "Suche die Strecke zwischen den beiden Endmarken.",
  "vergleich": "Das Protokoll beschreibt nur diesen Vergleich. Andere Modelle und weitere Durchgänge könnten anders ausfallen.",
  "zeigen": "Weshalb folgt daraus noch keine Regel für alle Modellwagen?"
 },
 {
  "abschnitt": "technik-6-test-v1",
  "abweichend": [
   "63"
  ],
  "art": "zahl",
  "basis": "A",
  "beispiel": "Bei 4 cm mal 3 cm und rundum 1 cm Zugabe braucht es 6 cm mal 5 cm, also 30 cm².",
  "format": "Schreib die Zahl ohne Einheit.",
  "frage": "Ein rechteckiges Loch samt schwachem Rand ist 8 cm breit und 6 cm hoch. Ein rechteckiger Flicken soll auf jeder Seite mindestens 1 cm überstehen. Wie gross ist die kleinste nötige Fläche in Quadratzentimetern?",
  "grund": "Die Breite ist mindestens 8 plus 2, die Höhe 6 plus 2. Das ergibt 10 cm mal 8 cm und damit 80 cm².",
  "hinweis": "Bei 9 mal 7 cm kommt nur einmal je 1 cm dazu. Welche gegenüberliegenden Ränder fehlen?",
  "passend": [
   "80"
  ],
  "tipp": "Plane die Zugabe links und rechts sowie oben und unten ein. Berechne dann die Fläche.",
  "vergleich": "Nein. Die schmale Seite misst nur 5 cm. Sie reicht für keine der beiden nötigen Seitenlängen.",
  "zeigen": "Genügen auch 16 cm mal 5 cm bei gleicher Fläche? Begründe."
 },
 {
  "abschnitt": "technik-6-vertiefung-wechsel-v1",
  "abweichend": [
   "2"
  ],
  "art": "zahl",
  "basis": "A",
  "beispiel": "Bei drei Rädern drehen sich Rad 1 und Rad 3 gleich herum. Das sind zwei Räder.",
  "format": "Schreib die Anzahl als Ziffer.",
  "frage": "Fünf Aussenzahnräder liegen in einer Reihe. Jedes greift ins nächste. Alle sind von vorn zu sehen. Wie viele Räder drehen sich wie das erste Rad, wenn es selbst mitzählt?",
  "grund": "Nach je zwei Kontakten stimmt die Richtung wieder. Es sind 3 Räder, nämlich das erste, dritte und fünfte.",
  "hinweis": "Hast du das erste Rad selbst mitgezählt?",
  "passend": [
   "3"
  ],
  "tipp": "Zähle die Räder der Reihe nach durch. Bei jedem Kontakt wechselt der Drehsinn.",
  "vergleich": "Das sechste Rad dreht sich wie Rad 2 und Rad 4. Für die Richtung von Rad 1 bleibt die Anzahl bei drei.",
  "zeigen": "Ein sechstes Rad kommt ans Ende der Reihe. Wie viele Räder drehen sich jetzt wie das erste? Begründe."
 },
 {
  "abschnitt": "sport-1-richtung-v2",
  "abweichend": [
   "links",
   "nach links",
   "links vorbei",
   "linke Seite"
  ],
  "art": "wort",
  "basis": "A",
  "beispiel": "Steht eine Mauer rechts und ist links Platz, führt der Weg links vorbei.",
  "format": "Schreib die Seite als Wort.",
  "frage": "Links und rechts führen Wege an einem Turm vorbei. Der Weg links ist durch einen Zaun gesperrt. Wo führt der freie Weg am Turm vorbei?",
  "grund": "Links sperrt der Zaun den Weg. Nur rechts ist Platz.",
  "hinweis": "Was steht links neben dem Turm im Weg?",
  "passend": [
   "rechts",
   "nach rechts",
   "rechts vorbei",
   "rechte Seite",
   "auf der rechten Seite",
   "rechts vom Turm"
  ],
  "tipp": "Suche die Seite ohne Zaun.",
  "vergleich": "Dann wären beide Seiten frei. Der Weg könnte links oder rechts vorbeiführen.",
  "zeigen": "Wo wäre Platz, wenn der Zaun ganz weg wäre?"
 },
 {
  "abschnitt": "sport-1-punkte-v2",
  "abweichend": [
   "1"
  ],
  "art": "zahl",
  "basis": "A",
  "beispiel": "Ein Punkt auf dem Rand und einer draussen geben zusammen einen Stern.",
  "format": "Schreib eine Ziffer.",
  "frage": "Auf der Spielkarte gibt es für jeden Punkt im Feld oder auf dem Rand einen Stern. Ein Punkt liegt im Feld, zwei auf dem Rand. Wie viele Sterne gibt es?",
  "grund": "Der Punkt im Feld zählt. Die beiden auf dem Rand zählen auch. Das gibt 3 Sterne.",
  "hinweis": "Zählen die zwei Punkte auf dem Rand auch mit?",
  "passend": [
   "3"
  ],
  "tipp": "Lies die Regel für den Rand noch einmal.",
  "vergleich": "Nur der eine Punkt innen gäbe noch einen Stern.",
  "zeigen": "Was wäre anders, wenn nur Punkte ganz im Feld zählten?"
 },
 {
  "abschnitt": "sport-1-folge-v1",
  "abweichend": [
   "Winken",
   "das Winken"
  ],
  "art": "wort",
  "basis": "A",
  "beispiel": "Bei «Lachen, Nicken» bleibt Nicken am Ende, wenn nur der Anfang wechselt.",
  "format": "Schreib das Wort aus der Folge.",
  "frage": "Auf drei Bildern steht «Lachen, Winken, Klatschen». Nur das erste Bild soll neu sein. Welches Wort bleibt im letzten Bild stehen?",
  "grund": "Klatschen steht an dritter Stelle. Nur die erste Stelle wird neu.",
  "hinweis": "Nach dem Winken kommt noch ein Bild. Welches?",
  "passend": [
   "Klatschen",
   "das Klatschen"
  ],
  "tipp": "Das Ende der Folge bleibt gleich.",
  "vergleich": "Nicken, Winken, Klatschen. Das zweite und dritte Bild bleiben.",
  "zeigen": "Wie könnte die neue Folge mit Nicken beginnen?"
 },
 {
  "abschnitt": "sport-2-signal-v1",
  "abweichend": [
   "Mia"
  ],
  "art": "wort",
  "basis": "B",
  "beispiel": "Beginnt Lia und es folgen Licht und Ton, hat danach ihr Partner Jan den Stern.",
  "format": "Schreib den Namen.",
  "frage": "Auf einer Spielkarte hat Mia den Stern. Bei jedem Ton wechselt er zwischen Mia und Noa. Beim Licht bleibt er liegen. Die Zeichen sind Ton, Ton, Licht, Ton. Wer hat den Stern am Ende?",
  "grund": "Der Stern wechselt zu Noa, zurück zu Mia und nach dem Licht wieder zu Noa.",
  "hinweis": "Nach den ersten zwei Tönen hat Mia den Stern wieder. Was macht der letzte Ton?",
  "passend": [
   "Noa"
  ],
  "tipp": "Zähle nur die Zeichen, bei denen der Stern wechselt.",
  "vergleich": "Ein Ton bewirkt den nächsten Wechsel. Licht allein würde ihn bei Noa lassen.",
  "zeigen": "Welches einzelne Zeichen bringt den Stern jetzt zurück zu Mia?"
 },
 {
  "abschnitt": "sport-2-muster-v1",
  "abweichend": [
   "1"
  ],
  "art": "zahl",
  "basis": "B",
  "beispiel": "Aus «Schritt, Schritt, Pause» wird «Pause, Schritt, Schritt». Dort steht der erste Schritt an Stelle 2.",
  "format": "Schreib die Nummer als Ziffer.",
  "frage": "Im Spielplan steht «Schritt, Pause, Schritt, Schritt, Pause, Pause». Für den Rückweg gilt die umgekehrte Reihenfolge. An welcher Stelle steht auf dem Rückweg der erste Schritt?",
  "grund": "Von hinten kommen zuerst zwei Pausen. Der erste Schritt steht deshalb an Stelle 3.",
  "hinweis": "Beginnt der Rückweg beim ersten oder beim letzten Zeichen der Reihe?",
  "passend": [
   "3"
  ],
  "tipp": "Lies von rechts bis zum ersten Schritt.",
  "vergleich": "Gleich an Stelle 4. In der Mitte stehen zwei Schritte nebeneinander.",
  "zeigen": "An welcher Stelle folgt der nächste Schritt auf dem Rückweg?"
 },
 {
  "abschnitt": "sport-3-staffel-v2",
  "abweichend": [
   "2"
  ],
  "art": "zahl",
  "basis": "B",
  "beispiel": "Ein rotes Tuch ist am Haus gesucht. Tuch 4 hängt am See und Tuch 5 am Haus. Beide sind rot, aber nur Tuch 5 passt.",
  "format": "Schreib die Nummer der Fahne als Ziffer.",
  "frage": "Die Staffel trifft sich bei der gestreiften Fahne an der Uhr. Dort sind Fahne 3 mit Punkten und Fahne 7 mit Streifen. Am Tor steht Fahne 2 mit Streifen. Welche Nummer hat die gesuchte Fahne?",
  "grund": "Nur Fahne 7 hat Streifen und steht bei der Uhr. Fahne 3 hat Punkte.",
  "hinweis": "Fahne 2 hat Streifen. Steht sie auch bei der Uhr?",
  "passend": [
   "7"
  ],
  "tipp": "Prüfe für jede Fahne das Muster und den Ort.",
  "vergleich": "Dort stehen Fahne 3 und Fahne 7. Erst das Muster unterscheidet die beiden.",
  "zeigen": "Warum würde die Angabe «bei der Uhr» allein nicht reichen?"
 },
 {
  "abschnitt": "sport-3-bogen-v2",
  "abweichend": [
   "2"
  ],
  "art": "zahl",
  "basis": "A",
  "beispiel": "Sind genau zwei Kontakte nötig, passt die freie Bahn mit zwei Kontakten. Eine gesperrte Bahn mit zwei Kontakten fällt weg.",
  "format": "Schreib die Bahnnummer als Ziffer.",
  "frage": "Im Spielplan muss der Ball vor dem Ziel genau einmal den Boden berühren. Bahn 1 ist gesperrt. Bahn 2 ist frei und zeigt zwei Bodenkontakte. Bahn 3 ist frei und zeigt einen. Welche Bahn erfüllt beide Regeln?",
  "grund": "Nur Bahn 3 ist frei und zeigt genau einen Bodenkontakt.",
  "hinweis": "Bahn 2 ist frei. Wie viele Kontakte zeigt sie im Vergleich zur Regel?",
  "passend": [
   "3"
  ],
  "tipp": "Prüfe zuerst die Sperre und dann die Zahl der Kontakte.",
  "vergleich": "Bahn 2. Sie ist frei und hat genau zwei Bodenkontakte.",
  "zeigen": "Welche Bahn passt, wenn die neue Regel genau zwei Kontakte verlangt?"
 },
 {
  "abschnitt": "sport-4-vertiefung-freilauf-v1",
  "abweichend": [
   "1",
   "3"
  ],
  "art": "zahl",
  "basis": "A",
  "beispiel": "Von vier Linien mit Sperren auf 1, 2 und 3 bleibt die Linie zu Feld 4 frei.",
  "format": "Schreib die Feldnummer als Ziffer.",
  "frage": "Von der Ballfigur führen freie, gerade Passwege zu den Feldern 1, 2 und 3. Dann besetzt je eine Abwehrfigur die Wege zu Feld 1 und zu Feld 3. Zu welchem Feld bleibt der direkte Weg frei?",
  "grund": "Die Abwehrfiguren sperren die Linien zu 1 und 3. Die Linie zu 2 bleibt frei.",
  "hinweis": "Liegt auf der gewählten Linie jetzt eine Abwehrfigur?",
  "passend": [
   "2"
  ],
  "tipp": "Stell dir die drei Linien nach der Änderung vor.",
  "vergleich": "Der Weg zu 1 wird frei, der zu 2 ist nun gesperrt. Linie 3 bleibt gesperrt.",
  "zeigen": "Was ändert sich, wenn die Abwehrfigur von Linie 1 auf Linie 2 wechselt?"
 },
 {
  "abschnitt": "sport-4-choreo-v1",
  "abweichend": [
   "6"
  ],
  "art": "zahl",
  "basis": "A",
  "beispiel": "Beginnt ein Gruss auf 2 und dauert zwei Schläge, belegt er 2 und 3. Gemeinsam geht es auf 4 weiter.",
  "format": "Schreib die Schlagnummer als Ziffer.",
  "frage": "Im Tanzplan beginnt die Sonnenfigur auf Schlag 4 mit einem Gruss über drei ganze Schläge. Die Mondfigur wartet bis zum Ende des Grusses. Auf dem nächsten Schlag beginnt der gemeinsame Teil. Auf welcher Zahl ist das?",
  "grund": "Der Gruss belegt 4, 5 und 6. Der erste gemeinsame Schlag ist die 7.",
  "hinweis": "Gehört Schlag 6 noch zum Gruss, wenn Schlag 4 der erste von drei Schlägen ist?",
  "passend": [
   "7"
  ],
  "tipp": "Zähle den Startschlag als ersten Teil des Grusses mit.",
  "vergleich": "Der Gruss müsste einen Schlag kürzer sein und nur 4 und 5 belegen.",
  "zeigen": "Wie könnte der gemeinsame Teil bei gleichem Start schon auf 6 beginnen?"
 },
 {
  "abschnitt": "sport-4-zeit-v1",
  "abweichend": [
   "51"
  ],
  "art": "zahl",
  "basis": "A",
  "beispiel": "Von 14 Sekunden bis 31 Sekunden vergehen 17 Sekunden.",
  "format": "Schreib die Zahl ohne Einheit.",
  "frage": "Eine Zeitliste zeigt beim Start 0 Sekunden, an der Brücke 27 Sekunden und am Ziel 51 Sekunden. Die Uhr läuft durch. Wie viele Sekunden dauerte der Abschnitt von der Brücke bis zum Ziel?",
  "grund": "Von 27 bis 30 vergehen 3 Sekunden, von 30 bis 51 noch 21. Zusammen sind das 24 Sekunden.",
  "hinweis": "Die 51 Sekunden zählen schon ab dem Start. Wie viel Zeit war an der Brücke schon vorbei?",
  "passend": [
   "24"
  ],
  "tipp": "Suche den Unterschied der beiden Uhrstände am Anfang und Ende des Abschnitts.",
  "vergleich": "Der erste Abschnitt dauert 27 Sekunden. Noch einmal 27 Sekunden ergäben 54 Sekunden.",
  "zeigen": "Welcher Uhrstand wäre am Ziel zu sehen, wenn beide Abschnitte gleich lang dauerten?"
 },
 {
  "abschnitt": "sport-5-taktik-v1",
  "abweichend": [
   "Apfel",
   "Feld Apfel",
   "der Apfel",
   "bei Apfel"
  ],
  "art": "wort",
  "basis": "A",
  "beispiel": "Am Mond ist der Platz frei, aber die Linie gesperrt. Am Stern ist beides frei. Dort passt der direkte Weg.",
  "format": "Schreib den Namen des Feldes.",
  "frage": "Drei Felder liegen in Reichweite. Die Passlinien zu Apfel und Birne sind frei. Die Linie zu Kiwi ist gesperrt. Bei Birne und Kiwi ist der Platz zum Fangen frei, bei Apfel besetzt. Welches Feld bietet einen freien Weg und Platz?",
  "grund": "Bei Birne sind Linie und Ziel frei. Bei Apfel fehlt Platz und bei Kiwi ist die Linie gesperrt.",
  "hinweis": "Der Weg zum Apfel ist frei. Wie sieht der Platz am Ende des Weges aus?",
  "passend": [
   "Birne",
   "Feld Birne",
   "die Birne",
   "bei Birne"
  ],
  "tipp": "Betrachte zuerst nur Felder mit freier Linie. Prüfe dann, wo noch Platz zum Fangen ist.",
  "vergleich": "Die Sperre auf der Linie zu Kiwi müsste wegfallen. Der Platz ist dort schon frei.",
  "zeigen": "Welche Änderung würde zusätzlich einen direkten Pass zu Kiwi ermöglichen?"
 },
 {
  "abschnitt": "sport-5-orientierung-v1",
  "abweichend": [
   "oben",
   "nach oben",
   "zum oberen Rand",
   "oberer Rand",
   "zum oberen Blattrand",
   "oberer Blattrand"
  ],
  "art": "wort",
  "basis": "A",
  "beispiel": "Zeigt Norden auf dem Blatt nach oben, liegt Westen links.",
  "format": "Schreib die Richtung auf dem Blatt als Wort.",
  "frage": "Im Orientierungsspiel zeigt der Nordpfeil zum linken Blattrand. Der Posten liegt genau westlich vom Start. Zu welchem Blattrand zeigt die Strecke vom Start zum Posten auf diesem gedrehten Plan?",
  "grund": "Der Nordpfeil zeigt nach links wie ein Uhrzeiger auf die 9. Eine Vierteldrehung gegen den Uhrzeigersinn führt zur 6, also nach unten.",
  "hinweis": "Von links nach oben geht es wie auf dem Zifferblatt von 9 zu 12. Führt diese Drehung von Norden zu Westen?",
  "passend": [
   "unten",
   "nach unten",
   "zum unteren Rand",
   "unterer Rand",
   "zum unteren Blattrand",
   "unterer Blattrand"
  ],
  "tipp": "Von Norden zu Westen ist es eine Vierteldrehung gegen den Uhrzeigersinn.",
  "vergleich": "Osten liegt gegenüber von Westen, hier also oben.",
  "zeigen": "Wo liegt auf demselben Plan der Osten und woran siehst du das?"
 },
 {
  "abschnitt": "sport-5-rhythmus-v2",
  "abweichend": [
   "15"
  ],
  "art": "zahl",
  "basis": "A",
  "beispiel": "Bei Gruppen aus vier Schlägen mit Betonung auf dem zweiten liegen die ersten drei Akzente auf 2, 6 und 10.",
  "format": "Schreib die Schlagnummer in Ziffern.",
  "frage": "Ab Schlag 1 folgen Gruppen von je fünf Schlägen direkt aufeinander. Jede Gruppe hat auf ihrem vierten Schlag den einzigen Akzent. Auf welcher Schlagnummer liegt der dritte Akzent der ganzen Folge?",
  "grund": "Der erste Akzent liegt auf 4. Fünf Schläge weiter liegt der zweite auf 9, noch fünf weiter der dritte auf 14.",
  "hinweis": "Schlag 15 beendet die dritte Gruppe. Liegt der Akzent auf dem letzten Schlag?",
  "passend": [
   "14"
  ],
  "tipp": "Beginne mit der ersten Betonung und gehe dann je eine Gruppenlänge weiter.",
  "vergleich": "Der Anfang liegt zwei Schläge später. Die Akzente liegen dann auf 6, 11 und 16.",
  "zeigen": "Wie verschieben sich die drei Akzente, wenn die Folge erst auf Schlag 3 beginnt?"
 },
 {
  "abschnitt": "sport-6-teilung-v2",
  "abweichend": [
   "6"
  ],
  "art": "zahl",
  "basis": "A",
  "beispiel": "Bei vier Figuren reichen vom Start aus drei Pässe in derselben Richtung zur jeweils nächsten Figur.",
  "format": "Schreib die kleinste Anzahl als Ziffer.",
  "frage": "Sechs Figuren stehen im Kreis. Nur Pässe zwischen Nachbarn sind erlaubt. Eine Figur hat den Ball schon. Er muss nicht zu ihr zurück. Wie viele Pässe braucht es mindestens, damit jede Figur den Ball einmal hatte?",
  "grund": "Fünf Figuren fehlen noch. Mit 5 Pässen der Reihe nach erreicht der Ball alle fünf. Weniger Pässe reichen nicht.",
  "hinweis": "Die Startfigur hatte den Ball schon. Ist ein letzter Pass zurück nötig?",
  "passend": [
   "5"
  ],
  "tipp": "Jeder Pass kann höchstens eine neue Figur erreichen.",
  "vergleich": "Dann braucht es einen weiteren Pass von der letzten zur ersten Figur, also sechs.",
  "zeigen": "Wie verändert sich die Mindestzahl, wenn der Ball am Ende wieder beim Start sein soll?"
 },
 {
  "abschnitt": "sport-6-vergleich-v1",
  "abweichend": [
   "1"
  ],
  "art": "zahl",
  "basis": "B",
  "beispiel": "Ein Fuss innen und einer auf der Linie ergeben bei dieser Regel einen Punkt.",
  "format": "Schreib die Gesamtzahl als Ziffer.",
  "frage": "Ein Fang zählt einen Punkt, wenn beide Füsse im Feld sind. Die Linie gehört zum Feld. Beim ersten Fang sind beide Füsse auf der Linie, beim zweiten ist einer draussen, beim dritten sind beide innen. Wie viele Punkte gibt es?",
  "grund": "Fang 1 zählt wegen der Linienregel und Fang 3 liegt ganz innen. Nur bei Fang 2 ist ein Fuss ausserhalb. Das gibt 2 Punkte.",
  "hinweis": "Schau bei Fang 1 genau auf die Linienregel. Gehört die Linie zum Feld?",
  "passend": [
   "2"
  ],
  "tipp": "Prüfe für jeden Fang einzeln, wo beide Füsse in diesem Augenblick sind.",
  "vergleich": "Fang 1 fällt weg. Nur Fang 3 bringt dann einen Punkt.",
  "zeigen": "Was ändert sich für dieselben drei Fänge, wenn die Linie neu ausserhalb liegt?"
 },
 {
  "abschnitt": "sport-6-vertiefung-folge-v1",
  "abweichend": [
   "11"
  ],
  "art": "zahl",
  "basis": "A",
  "beispiel": "Endet die erste Haltung nach Schlag 2 und dauert der Wechsel drei Schläge, sind 3 bis 5 belegt. Die neue Haltung beginnt auf 6.",
  "format": "Schreib die Schlagnummer in Ziffern.",
  "frage": "Im Plan hält eine Figur das erste Standbild bis zum Ende von Schlag 6. Danach wechseln die Hände während fünf ganzer Schläge von den Knien zu den Schultern. Auf welchem Schlag beginnt das zweite Standbild?",
  "grund": "Der Wechsel belegt die Schläge 7, 8, 9, 10 und 11. Die zweite Haltung beginnt auf 12.",
  "hinweis": "Schlag 11 gehört noch zur Bewegung. Wann ist sie ganz vorbei?",
  "passend": [
   "12"
  ],
  "tipp": "Beginne beim ersten Schlag nach dem Standbild. Zähle fünf belegte Schläge ab.",
  "vergleich": "Die Schläge 7 bis 9 sind frei. Der Wechsel müsste also drei Schläge dauern.",
  "zeigen": "Wie lang dürfte der Wechsel bei gleichem Anfang dauern, wenn die zweite Haltung auf 10 beginnen soll?"
 }
]
"""#
}
