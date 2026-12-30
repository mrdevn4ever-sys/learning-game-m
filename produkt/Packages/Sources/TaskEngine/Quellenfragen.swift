import Foundation

// Fragen zum Lesetext in fester Reihenfolge. Kennung, belegt, Widerspruch,
// offen, Vorschlag zum Nachprüfen nach dem Auflösen der Frage.
extension Quellenweg {
    static let fragentext = #"""
natur-tag|Dreht sich die Erde jeden Tag um ihre eigene Achse?|Dreht sich die Erde nur einmal im Jahr um ihre eigene Achse?|Geht die Sonne in unserem Dorf um sieben Uhr auf?|Kläre Ort und Datum. Suche im Kalender für dieses Dorf die Uhrzeit unter «Sonnenaufgang». Steht dort 7 Uhr?
natur-jahreszeiten|Zeigen die Grafiken gegensätzliche Jahreszeiten?|Zeigen die Grafiken überall dieselbe Jahreszeit?|Regnet es bei uns im nächsten Sommer oft?|Legt zuerst fest, wie viele Regentage für euch «oft» sind. Markiert den Sommer über die Regentage am selben Ort. Vergleicht erst danach.
natur-mond|Wirft der Mond Sonnenlicht zurück?|Wirft der Mond gar kein Sonnenlicht zurück?|Sehen wir am Dienstag einen Vollmond?|Welchen Dienstag meinst du? Suche sein Datum im Mondkalender. Vergleiche das Zeichen an diesem Tag mit dem Zeichen für Vollmond.
natur-verdunstung|Kann Wasser verdunsten, bevor es kocht?|Kann Wasser erst verdunsten, wenn es kocht?|Ist mein nasses Tuch in einer Stunde trocken?|Notiere die Uhrzeit beim Aufhängen. Prüfe nach einer Stunde auch die dickste Stelle. Fühlt sich das Tuch dort noch feucht an?
natur-kondensation|Können Wolkentröpfchen entstehen, wenn feuchte Luft abkühlt?|Entstehen Wolkentröpfchen laut Text, wenn sich trockene Luft erwärmt?|Sitzen auf meiner Brille zwanzig Wassertröpfchen?|Nimm eine Aufnahme von genau dieser Brille zum gemeinten Zeitpunkt. Markiere jeden Tropfen einmal. Sind beide Gläser ganz zu sehen?
natur-regen|Kann aus schmelzenden Eiskristallen Regen werden?|Kann aus schmelzenden Eiskristallen niemals Regen entstehen?|Regnet es auf dem Pausenplatz bis zum Mittag?|Vergleiche die Vorhersage für den Schulort mit Beobachtungen auf dem Pausenplatz bis Mittag. Gab es Regenpausen? Eine Vorhersage allein reicht nicht.
natur-fuchs|Fressen die Raupen des Kleinen Fuchses Brennnesseln?|Fressen die Raupen des Kleinen Fuchses neben Brennnesseln auch Gras?|Liegen auf der Brennnessel vor dem Haus Eier des Kleinen Fuchses?|Schau mit einer erwachsenen Person aus Abstand auf die Blätter. Lass die Pflanze stehen. Selbst wenn du Eier siehst, ist die Art noch offen.
natur-raupe|Kann sich die alte Haut einer Raupe nur ein Stück weit dehnen?|Wächst die Haut einer Raupe ohne Grenze mit?|Häutet sich die Raupe im Garten am Montag?|Beobachte dieselbe Raupe. Notiere, wann du eine Häutung siehst. Hast du sie am Montag nur kurz gesehen, kannst du eine Häutung verpasst haben.
natur-falter|Beschreibt das Museum vier Schritte in der Entwicklung des Schmetterlings?|Zählt das Museum genau drei Schritte in der Entwicklung des Schmetterlings?|Dauert die Puppenzeit bei diesem Schmetterling genau zwölf Tage?|Vergleiche bei derselben Puppe Datum und Uhrzeit von Verpuppung und Schlüpfen. Sind genau zwölf Tage vergangen oder kennst du nur die Beobachtungstage?
natur-licht|Teilt die Seite die Lichtquellen in zwei Gruppen ein?|Fasst die Seite alle Lichtquellen in einer einzigen Gruppe zusammen?|Ist die Wand in unserem Klassenzimmer weiss?|Vergleiche die Wand bei Tageslicht mit einem weissen Blatt. Sind Wand und Blatt gleich beleuchtet? Prüfe auch eine zweite Stelle.
natur-schatten|Liegt der Schatten auf der Zeichnung hinter dem Hindernis?|Liegt der gezeichnete Schatten nur vor dem Hindernis beim Licht?|Ist der gezeigte Schatten zwei Meter lang?|Suche eine Längenangabe. Hat die Zeichnung einen Massstab, miss den Schatten und rechne die Länge mit dem Massstab um.
natur-spiegel|Sind die beiden Winkel am Spiegel gleich gross, wenn man sie zum Lot misst?|Sind die beiden Winkel zum Lot am Spiegel verschieden gross?|Ist der Spiegel im Versuch dreissig Zentimeter breit?|Suche in der Skizze die Breite des Spiegels von einer Seitenkante zur anderen. Sind 30 cm angegeben? Für eine Messung in der Skizze brauchst du den Massstab.
kultur-wasserleitung|Floss das Wasser nach Augusta Raurica ein Stück weit unter der Erde?|Verlief die ganze Leitung zum Wasserturm von Augusta Raurica über der Erde?|Dauerte der Bau der Wasserleitung nach Augusta Raurica sechs Jahre?|Suche in einem Museumsheft nach Beginn und Ende desselben Baus. Liegen sechs Jahre dazwischen? Achte auf Wörter wie «etwa».
kultur-hypokaust|War zwischen den Pfeilern der römischen Bodenheizung Platz für warme Luft?|War der Raum zwischen den Pfeilern der römischen Bodenheizung ganz mit Stein gefüllt?|Assen im römischen Speisesaal mit der Bodenheizung zehn Personen zusammen?|Suche einen Bericht zu diesem Essen. Wie viele Personen waren wirklich dabei? Eine Liste der Eingeladenen sagt dir noch nicht, wer gekommen ist.
kultur-roemerbad|Gab es im Römerbad von Augusta Raurica bei der Bodenheizung eine Ausnahme?|Hatten alle Räume im Römerbad von Augusta Raurica die gleiche Bodenheizung?|Kostete der Eintritt ins Römerbad von Augusta Raurica zwei Münzen?|Suche im Museumsheft nach dem Eintritt zur Römerzeit. Ist auch eine Zahl von Münzen genannt? Der heutige Preis hilft hier nicht.
kultur-landessprachen|Hat die Schweiz vier Landessprachen?|Hat die Schweiz genau fünf Landessprachen?|Sprechen alle Kinder in meiner Klasse zwei Sprachen?|Frag die Lehrperson, ob es eine anonyme Übersicht für die ganze Klasse gibt. Fehlen Antworten, bleibt «alle» offen. Du brauchst keine Namen.
kultur-mundart|Kann Schweizerdeutsch je nach Gegend anders klingen?|Klingt die Schweizer Mundart laut Text überall genau gleich?|Schreibt meine Freundin ihre Nachrichten auf Hochdeutsch?|Frag deine Freundin, welche Sprache sie beim Schreiben wählt und ob das immer so ist. Du brauchst keine Nachricht von ihr zu lesen.
kultur-biel|Steht der Doppelname Biel/Bienne auch in Fahrplänen?|Steht der Doppelname Biel/Bienne laut Stadtkanzlei nur auf Ortstafeln?|Fährt der nächste Zug nach Biel auf Gleis vier?|Kläre, von wo und wann du fahren möchtest. Suche die nächste passende Abfahrt nach Biel und lies in derselben Zeile das Gleis ab.
kultur-alphorn|Kommt die Biegung des Alphorns vom Wuchs einer Tanne am Hang?|Hat die Biegung des Alphorns laut Text nichts mit dem Wuchs der Tanne zu tun?|Ist das Alphorn auf unserer Bühne drei Meter lang?|Suche eine Längenangabe zu genau dem Alphorn auf der Bühne. Ist die Länge in Metern angegeben? Ein anderes Alphorn hilft hier nicht.
kultur-jodel|Unterscheidet der Text den Naturjodel vom zweiteiligen Jodellied?|Meinen Naturjodel und zweiteiliges Jodellied im Text genau dasselbe?|Singt unser Chor am Freitag einen Naturjodel?|Welcher Freitag ist gemeint? Suche im Programm eures Chors das Datum und den Titel. Findest du dazu die Angabe «Naturjodel»?
kultur-kuhglocke|Halfen Glocken auch bei Nebel, Tiere auf der Weide zu finden?|Nutzte man Glocken nur bei guter Sicht, um Weidetiere zu finden?|Ist auf der Kuhglocke im Stall eine Blume zu sehen?|Schau dir ein Bild genau dieser Glocke an. Erkennst du ein Blumenmuster? Ist nur eine Seite zu sehen, könnte die Blume auf der anderen sein.
kultur-bildausschnitt|Kann ein anderer Ausschnitt verändern, wie ein echtes Foto wirkt?|Wirkt ein Foto immer gleich, egal welchen Ausschnitt man zeigt?|Sieht man links auf dem ganzen Foto noch einen Hund?|Lege das ganze Foto neben den Ausschnitt. Suche zuerst dieselbe Stelle in beiden Bildern. Ist links im weggelassenen Teil ein Hund zu sehen?
kultur-klickkoeder|Kann eine Überschrift mehr versprechen, als im Beitrag steht?|Hält jede auffällige Überschrift alles, was sie verspricht?|Wurde die Meldung an einem Tag hundertmal angeklickt?|Schau die Klicks auf diese Meldung Tag für Tag an. Steht bei einem Tag genau 100? Die Summe aller Aufrufe verrät dir das nicht.
kultur-fakt|Unterscheidet das Medienquiz Tatsachen und persönliche Meinungen?|Zählen persönliche Meinungen im Medienquiz immer als belegte Tatsachen?|Fand unsere Klasse das Medienquiz leicht?|Was heisst «die Klasse» für euch, alle oder die Mehrheit? Vergleicht damit die anonymen Rückmeldungen zum Quiz. Haben alle geantwortet?
technik-hebel|Zählt für das Gleichgewicht eines Hebels auch die Länge der Hebelarme?|Entscheidet allein die Kraft, ob ein Hebel im Gleichgewicht ist?|Ist der Hebel im Werkraum einen Meter lang?|Suche den Hebel aus dem Werkraum auf einer Zeichnung mit Massstab. Miss seine ganze Länge. Rechne mit dem Massstab um. Ergibt das einen Meter?
technik-seilrolle|Zählt beim Vergleich fester und loser Seilrollen auch die Reibung?|Schliesst der Vergleich der Seilrollen die Reibung ausdrücklich aus?|Ist das Seil im Versuch mit den Rollen blau?|Suche ein Farbfoto genau dieses Versuchs. Verfolge das Seil über die Rollen. Kannst du seine Farbe auch an einer gut beleuchteten Stelle erkennen?
technik-rampe|Bleibt Kraft mal Weg beim gleichmässigen Ziehen auf einer idealen Rampe gleich?|Wird Kraft mal Weg beim gleichmässigen Ziehen auf einer idealen Rampe immer kleiner?|Ist die abgebildete Rampe zwei Meter hoch?|Suche in der Skizze die senkrechte Höhe vom Boden bis zum oberen Ende. Sind es zwei Meter? Die Länge der schrägen Bahn ist ein anderes Mass.
weltall-sonne|Entsteht im Kern der Sonne aus Wasserstoff Helium?|Entsteht laut Text im Kern der Sonne aus Helium Wasserstoff?|Hat die Zeichnung der Sonne auf der Seite fünf Farben?|Nimm genau diese Zeichnung dazu. Kläre, ob helle und dunkle Töne derselben Farbe einzeln zählen. Mache für jede neue Farbe einen Strich.
weltall-mars|Trägt Eisen im Marsboden zur rötlichen Farbe des Mars bei?|Hat die rote Farbe des Mars laut Text gar nichts mit seinem Boden zu tun?|Dauert eine Reise zum Mars genau sieben Monate?|Vergleiche in einem Missionsbericht das Datum des Starts mit dem der Ankunft. Sind es sieben Monate? Das Ergebnis gilt nur für diese Reise.
weltall-saturn|Kreisen die Ringe des Saturn unterschiedlich schnell um den Planeten?|Kreisen alle Ringe des Saturn gleich schnell um den Planeten?|Ist das kleinste beschriebene Teilchen der Saturnringe einen Millimeter gross?|Suche den kleinsten genannten Wert für die Ringteilchen. Steht dort genau ein Millimeter oder nur «etwa»? Achte auf die Einheit.
wetter-wind|Beeinflusst die Drehung der Erde die Windrichtung?|Ist die Windrichtung unabhängig von der Drehung der Erde?|Weht der Wind an diesem Tag in Luzern nach Norden?|Suche die Windmessung für Luzern zur richtigen Zeit. Prüfe in der Legende, ob ein Pfeil zeigt, woher der Wind kommt oder wohin er weht.
wetter-prognose|Wird die Wettervorhersage mit leicht veränderten Startwerten erneut berechnet?|Rechnen die Wettermodelle jedes Mal mit genau denselben Startwerten?|Haben die Fachleute die Wetterprognose genau zwölfmal berechnet?|Suche im Rechenprotokoll die Durchgänge für genau diese Vorhersage. Zähle jeden Durchgang einmal. Sind alle erfasst oder nur Beispiele?
wetter-klima|Berechnet man für das Klima Durchschnittswerte über viele Jahre?|Stammen die genannten Klimamittelwerte von einem einzigen Nachmittag?|War der wärmste Tag der Messreihe ein Sonntag?|Suche in der Messreihe den höchsten Tageswert. Gibt es mehrere gleich hohe Werte? Schlage jedes passende Datum im Kalender nach.
erde-gebirge|Kann die Erdkruste dicker werden, wenn zwei Kontinente zusammenstossen?|Wird die Erdkruste dünner, wenn die Kontinente sie zusammenstauchen?|Ist die höchste Stelle des beschriebenen Gebirges achttausend Meter hoch?|Suche auf einer Karte des ganzen Gebirges den höchsten Gipfel. Lies die Höhe in Metern ab. Steht dort genau 8'000 oder ein gerundeter Wert?
erde-erdbeben|Bewegen sich die verhakten Gesteinsblöcke bei einem Erdbeben plötzlich?|Bleiben die Gesteinsblöcke beim Erdbeben die ganze Zeit still?|Dauerte das beschriebene Erdbeben eine Minute?|Suche auf der Messkurve des Bebens die markierten Anfangs- und Endzeiten. Liegen 60 Sekunden dazwischen? Prüfe die Zeiteinheit der Kurve.
erde-vulkan|Beschreibt der Text über Vulkane auch, wie das geschmolzene Gestein erstarrt?|Endet der Text zum Vulkan, bevor die Schmelze an die Oberfläche tritt?|Legte das geschmolzene Gestein beim Vulkanausbruch hundert Meter zurück?|Miss in der Karte den ganzen Fliessweg Stück für Stück, auch die Kurven. Zähle die Längen zusammen und rechne mit dem Massstab in Meter um.
schweiz-foederalismus|Hat die Schweiz 26 Kantone?|Hat die Schweiz 24 Kantone?|Ist die Schweizer Karte in der Übersicht über die Kantone grün?|Suche genau die Karte in dieser Übersicht. Schau, welche Flächen grün sind. Was bedeuten die Farben laut Legende?
schweiz-parlament|Sind Nationalrat und Ständerat in der Schweiz gleichgestellt?|Steht im Schweizer Parlament eine Kammer über der anderen?|Haben die Säle von Nationalrat und Ständerat gleich viele Fenster?|Nimm für jeden Saal eine Ansicht mit allen Fenstern. Markiere jedes Fenster einmal. Vergleiche die beiden Anzahlen. Fehlt eine Wand im Bild?
schweiz-abstimmung|Unterscheidet das Schweizer Portal Wahlen und Abstimmungen über Sachfragen?|Bedeuten Wahl und Sachabstimmung auf dem Schweizer Portal genau dasselbe?|Gab es in der Schweiz am letzten Sonntag drei Abstimmungsvorlagen?|Bestimme das Datum des letzten Sonntags. Suche in der Übersicht für die ganze Schweiz genau diesen Tag. Zähle nur die Vorlagen auf Bundesebene.
geschichte-quelle|Hängt es von unserer Frage ab, was wir aus einer historischen Quelle lernen?|Lernen wir aus einer alten Quelle dasselbe, egal welche Frage wir stellen?|Wurde der untersuchte alte Brief mit Bleistift geschrieben?|Suche in der Beschreibung des Originalbriefs das Schreibgerät. Ist Bleistift angegeben? Blasse Schrift auf einem Foto allein reicht als Beleg nicht.
geschichte-verfassung|Erklärt das Schweizer Bundesarchiv die Gewaltenteilung von 1848?|Nennt das Schweizer Bundesarchiv 1948 als Jahr der Gewaltenteilung?|Hatte der erste Entwurf der Schweizer Bundesverfassung von 1848 dreissig Seiten?|Suche den ersten Entwurf von 1848. Steht dort die Zahl der Seiten oder der Blätter? Ein Blatt kann zwei beschriebene Seiten haben.
geschichte-frauenstimmrecht|War die zweite eidgenössische Abstimmung zum Frauenstimmrecht im Jahr 1971?|Fand die erste eidgenössische Abstimmung zum Frauenstimmrecht 1929 statt?|Stimmten in unserem Dorf zweihundert Personen über das Frauenstimmrecht ab?|Kläre zuerst, welches Dorf und welche Abstimmung gemeint sind. Führt die Ergebnistabelle das Dorf einzeln auf? Dann lies dort die Zahl der Teilnehmenden ab.
karte-massstab|Steht ein Zentimeter auf einer Karte im Massstab eins zu fünfundzwanzigtausend für 250 Meter?|Entspricht ein Zentimeter im Massstab eins zu fünfundzwanzigtausend nur 25 Metern?|Ist der Schulweg auf unserer Karte vier Zentimeter lang?|Miss den Weg auf genau dieser Karte in kleinen Abschnitten. Folge auch den Kurven und addiere die Zentimeter. Gefragt ist die Länge auf dem Papier.
karte-hoehe|Zeigt der Abstand der Höhenlinien auf einer Karte, wie steil das Gelände ist?|Hat der Abstand der Höhenlinien auf einer Karte nichts mit der Steilheit zu tun?|Steigt der Wanderweg auf unserer Karte vom Start bis zum Ziel um achtzig Meter an?|Lies beide Höhen in Metern ab. Ziehe die Höhe am Start von der Höhe am Ziel ab. Liegt das Ziel 80 Meter höher? Es geht um den Unterschied der beiden Orte.
karte-legende|Kann eine Kartenlegende auch Abkürzungen erklären?|Erklärt eine Kartenlegende nur die Farben?|Steht der Stern auf unserer Wanderkarte für einen Aussichtspunkt?|Suche in der Legende dieser Wanderkarte einen Stern mit derselben Form und Farbe. Was steht daneben? Vergleiche auch ähnliche Zeichen.
kunst-collage|Verwendete Romare Bearden für seine Collage verschiedene Papiersorten?|Nahm Romare Bearden für seine Collage nur eine Sorte Papier?|Hängt die Collage von Romare Bearden im zweiten Stock des Museums?|Suche im Ausstellungsplan den Titel und den Namen des Künstlers. Lies den Stock ab. Prüfe auch, ob der Plan für die jetzige Ausstellung gilt.
kunst-farbkreis|Nennt das Arbeitsblatt zum Malfarbkreis drei Paare von Komplementärfarben?|Führt das Arbeitsblatt zum Malfarbkreis vier Paare von Komplementärfarben auf?|Hat das Arbeitsblatt zum Malfarbkreis eine gelbe Überschrift?|Suche auf der farbigen Originalseite die Überschrift. Ist die Schrift gelb oder der Hintergrund? An einer Kopie in Grautönen bleibt die Farbe offen.
kunst-hochdruck|Tragen beim Holzschnitt die erhöhten Stellen die Druckfarbe?|Liegt beim Holzschnitt die Druckfarbe in den Vertiefungen?|Wurde der Holzschnitt im Museum auf rotes Papier gedruckt?|Prüfe an einer unbedruckten Stelle die Papierfarbe. Suche auch in der Beschreibung des Holzschnitts nach der Farbe des Papiers.
pflanzen-keimung|Erklärt der Text über die Keimung den Wasserbedarf von Samen?|Bleibt Wasser im Text über die Keimung unerwähnt?|Keimt der Samen in unserem Topf am vierten Tag?|Markiere die Aussaat im Kalender. Schau jeden Tag zur selben Zeit nach. An welchem Tag siehst du den ersten Keim? Gab es eine Beobachtungslücke?
pflanzen-bestaeubung|Können sowohl Tiere als auch der Wind Pollen übertragen?|Kann laut dem Text zur Bestäubung nur der Wind Pollen übertragen?|Sitzt eine Biene auf der Blume vor dem Fenster?|Beobachte die Blüte vom Fenster aus. Siehst du gerade ein Tier darauf? Wenn du es nicht sicher erkennst, bleibt offen, ob es eine Biene ist.
pflanzen-verbreitung|Wird ein Löwenzahnsamen beim Fallen gebremst?|Zeigt die Zeichnung, wie ein Löwenzahnsamen völlig ungebremst fällt?|Landet der Löwenzahnsamen neben der Parkbank?|Verfolge denselben Samen mit den Augen. Zeichne den Landeplatz und die Bank ein. Hast du den Samen unterwegs aus dem Blick verloren?
wald-totholz|Nennt der Text über Totholz Käfer und Pilze?|Kommen im Text über Totholz nur Käfer als Lebewesen vor?|Leben im alten Baumstamm hinter der Schule drei Käferarten?|Prüfe im Bericht zu diesem Stamm, welche Käferarten gefunden wurden. Zähle jede Art einmal. Drei einzelne Käfer können auch zur selben Art gehören.
wald-pilz|Bekommt der Wurzelpilz Zucker?|Bleibt der Wurzelpilz laut Text ohne Zucker?|Stammt die Baumwurzel im Beispiel mit dem Pilz von einer Buche?|Suche die Beschriftung genau dieser Wurzel. Steht dort die Baumart oder nur der Name des Pilzes? Suche auch die Erklärung zur Abbildung.
wald-laub|Beeinflusst die Feuchtigkeit, wie Laub am Boden abgebaut wird?|Spielt die Feuchtigkeit beim Abbau von Laub keine Rolle?|Zerfällt das Blatt auf dem Waldweg in acht Wochen?|Zeichne das Blatt am Anfang und dann jede Woche bis zum Ende der achten Woche. Vergleiche die Bilder mit Datum.
tierwelt-igel|Sinkt die Körpertemperatur eines Igels im Winterschlaf?|Steigt die Körpertemperatur eines Igels im Winterschlaf?|Wiegt der Igel im Schulgarten neunhundert Gramm?|Suche im Bericht der Wildtierstation das Gewicht genau dieses Igels. Wann wurde es gemessen und in welcher Einheit? Lass den Igel in Ruhe.
tierwelt-schneehase|Ist die Länge des Tages für den Schneehasen ein Signal zum Fellwechsel?|Ist es für den Fellwechsel des Schneehasen egal, wie lang der Tag ist?|Wurde das Foto vom Schneehasen um sechs Uhr aufgenommen?|Suche bei genau diesem Foto die Uhrzeit der Aufnahme. Ist es 6 Uhr? Die Uhrzeit, zu der das Bild veröffentlicht wurde, hilft dir dabei nicht.
tierwelt-storch|Bleiben einzelne Weissstörche im Winter in der Schweiz?|Verlassen im Winter alle Weissstörche die Schweiz?|Überwintert ein Storchenpaar auf dem Schulhausdach in unserem Dorf?|Vergleiche Beobachtungen aus der Ferne vom Beginn bis zum Ende des Winters. Achte darauf, ob es dasselbe Paar ist.
stoffe-papier|Gewinnen Schweizer Papierfabriken auch aus Altpapier Fasern?|Verwenden Schweizer Papierfabriken nie Altpapier, um Fasern zu gewinnen?|Besteht unser Schulheft ganz aus Altpapier?|Lies auf dem Heft, wie hoch der Anteil an Altpapier ist. Gilt die Angabe für die Seiten und den Umschlag? Findest du für beide die Angabe «100 Prozent»?
stoffe-glas|Ordnet VetroSwiss weitere Farben von Glasverpackungen dem Grünglas zu?|Ordnet VetroSwiss alle weiteren Farben von Glasverpackungen dem Weissglas zu?|Wird unser Altglasbehälter am Mittwoch geleert?|Suche im Abfuhrkalender den Standort eures Behälters und die Zeile für Altglas. Welches Datum steht dort? Prüfe im Kalender, ob das ein Mittwoch ist.
stoffe-mehrweg|Werden Mehrwegflaschen gereinigt und wieder gefüllt?|Endet die Nutzung einer Mehrwegflasche nach der ersten Füllung?|Wurde die Mehrwegflasche auf dem Tisch schon sechsmal gefüllt?|Gibt es eine Liste für genau diese Flasche? Zähle die Füllungen von der ersten an. Prüfe, ob die Liste vollständig ist. Ergibt sie sechs Füllungen?
zahlen-strahl|Gilt auf einem Zahlenstrahl eine feste Einheit für die Abstände?|Wechselt auf einem Zahlenstrahl bei jedem Schritt die Längeneinheit?|Beginnt der Zahlenstrahl in unserem Heft bei fünf?|Suche in der Zeichnung die erste Markierung. Steht dort die 5? Ist der Anfang abgeschnitten, kennst du nur die erste sichtbare Zahl.
zahlen-nachbarn|Ist die nächste Zahl beim Vorwärtszählen eine Nachbarzahl?|Ist die nächste Zahl beim Vorwärtszählen keine Nachbarzahl?|Steht bei der Aufgabe zu den Nachbarzahlen die 47 in der Mitte?|Lies auf dem Blatt die drei Zahlen in der richtigen Zeile. Steht die 47 zwischen ihren beiden Nachbarn oder an einem Rand?
zahlen-buendel|Liest man eine leere Stelle zwischen zwei Ziffern in der Stellentafel als Null?|Überspringt man beim Ablesen der Stellentafel leere Stellen zwischen den Ziffern?|Hat die Stellentafel in unserem Schulzimmer fünf Spalten?|Fahre oben an der Stellentafel mit dem Finger von einer Spalte zur nächsten. Zähle jede Spalte einmal, auch eine leere. Sind es fünf?
zahlreihe-teiler|Geht die Division ohne Rest auf, wenn man eine Zahl durch einen ihrer Teiler teilt?|Bleibt beim Teilen einer Zahl durch einen ihrer Teiler immer der Rest eins?|Ist die gesuchte Zahl in unserer Aufgabe ein Teiler von 24?|Lies die gesuchte Zahl ab. Ist sie eine positive ganze Zahl, teile 24 durch sie und prüfe, ob ein Rest bleibt. Durch null darfst du nie teilen.
zahlreihe-vielfache|Geht es im Text über Vielfache um das kleinste gemeinsame Vielfache über null?|Geht es im Text über Vielfache um das grösste gemeinsame Vielfache?|Untersucht die Klasse die Vielfachen von drei und fünf?|Suche im Auftrag die beiden Zahlen, deren Vielfache ihr untersuchen sollt. Sind es 3 und 5? Die erste sichtbare Zahl einer Reihe kann täuschen.
zahlreihe-primzahl|Ist jede Primzahl grösser als eins?|Ist die Eins eine Primzahl?|Endet die erste Zeile unserer Zahlentafel mit einer Primzahl?|Lies die letzte Zahl der ersten Zeile ab. Ist sie grösser als eins und hat sie genau zwei verschiedene positive Teiler?
flaeche-rand|Sind die gegenüberliegenden Seiten eines Rechtecks gleich lang?|Sind die gegenüberliegenden Seiten eines Rechtecks immer verschieden lang?|Hat das Rechteck auf dem Übungsblatt einen Umfang von zwanzig Zentimetern?|Miss zwei benachbarte Seiten. Addiere beide Längen und verdopple das Ergebnis für den ganzen Rand.
flaeche-rechteck|Rechnet man für die Rechteckfläche Länge mal Breite mit derselben Masseinheit?|Zählt man für die Fläche eines Rechtecks die Länge und die Breite zusammen?|Bedeckt das Rechteck im Heft zwölf Kästchen?|Liegt das Rechteck auf den Gitterlinien? Dann zähle die Kästchen in einer Reihe und die Reihen. Multipliziere beide Zahlen. Ergibt das zwölf Kästchen?
flaeche-dreieck|Teilt die Diagonale ein Rechteck in zwei Dreiecke mit je der halben Fläche?|Schneidet die Diagonale eines Rechtecks ein Dreieck mit einem Viertel der Fläche ab?|Ist das Dreieck auf unserem Plan vier Quadratmeter gross?|Rechne Grundseite und senkrechte Höhe mit dem Massstab in Meter um. Halbiere die Fläche des Rechtecks mit derselben Grundseite und Höhe. Sind es 4 Quadratmeter?
rund-kreis|Sind alle Punkte einer Kreislinie gleich weit vom Mittelpunkt entfernt?|Sind manche Punkte einer Kreislinie näher am Mittelpunkt als andere?|Ist der Kreisrand in unserer Zeichnung fünf Zentimeter vom Mittelpunkt entfernt?|Lege den Nullstrich des Lineals auf den Mittelpunkt. Lies an der Kreislinie die Zentimeter ab. Prüfe den Abstand an einer zweiten Stelle.
rund-radius|Reicht ein Radius vom Mittelpunkt bis zum Kreisrand?|Liegen beide Enden eines Radius auf dem Kreisrand?|War der Zirkel für unseren Kreis auf acht Zentimeter eingestellt?|Miss vom Mittelpunkt des gezeichneten Kreises bis zum Rand. Der Zirkel könnte inzwischen anders eingestellt sein.
rund-durchmesser|Ist der Durchmesser eines Kreises doppelt so lang wie sein Radius?|Ist der Durchmesser eines Kreises halb so lang wie sein Radius?|Hat der Kreis auf dem Plakat einen Durchmesser von einem Meter?|Miss auf dem Plakat von Rand zu Rand durch den Mittelpunkt. Verläuft deine Messlinie wirklich durch die Mitte? Vergleiche die Länge mit einem Meter.
daten-anzahl|Zählen wir für die absolute Häufigkeit, wie oft ein bestimmtes Ergebnis vorkommt?|Zählen wir für die absolute Häufigkeit eines Treffers nur die Fehlversuche?|Haben wir bei unserem Würfelspiel viermal eine Sechs gewürfelt?|Nimm die Liste aller Würfe. Mache für jede Sechs einen Strich. Sind es vier Striche? Prüfe, ob alle Spielrunden in der Liste stehen.
daten-anteil|Teilen wir für die relative Häufigkeit die Trefferzahl durch die Zahl aller Versuche?|Teilen wir für die relative Häufigkeit die Zahl aller Versuche durch die Trefferzahl?|Haben wir bei der Hälfte unserer Versuche getroffen?|Gab es mindestens einen Versuch? Zähle Treffer und Versuche getrennt. Verdopple die Trefferzahl. Ist sie gleich der Zahl aller Versuche?
daten-mittel|Zählen wir für den Durchschnitt zuerst alle Werte zusammen?|Nehmen wir für den Durchschnitt nur den grössten Wert?|Ergibt der Durchschnitt unserer Messwerte sieben?|Hast du mindestens einen Messwert? Addiere alle Werte in derselben Einheit. Teile die Summe durch ihre Anzahl. Ist das Ergebnis genau 7?
wortart-nomen|Schreibt man auch Nomen für Gefühle gross?|Schreibt man Nomen für Gefühle ausnahmsweise immer klein?|Kommen in unserem Lesestück drei Wörter für Gefühle vor?|Markiere im Lesestück jedes Wort für ein Gefühl. Klärt vorher, ob ein wiederholtes Wort jedes Mal zählt. Wie viele sind es nach eurer Regel?
wortart-verb|Spielt die Einzahl oder Mehrzahl des Subjekts für die Verbform eine Rolle?|Sind Einzahl und Mehrzahl für die Verbform immer egal?|Sprechen in der Geschichte im Lesebuch zwei Kinder?|Markiere die Stellen, an denen ein Kind spricht. Wer sagt was? Zähle jedes sprechende Kind einmal, auch wenn es mehrmals an der Reihe ist.
wortart-adjektiv|Kann ein Adjektiv zusammen mit dem Verb «sein» stehen?|Steht ein Adjektiv immer direkt vor einem Nomen?|Stehen im ersten Satz unserer Geschichte zwei Adjektive?|Suche im ersten Satz nach Wörtern für Eigenschaften. Prüfe auch die Wörter nach «ist». Welche davon sind Adjektive? Zähle sie.
zeichen-ende|Endet eine neutrale Aussage im laufenden Text mit einem Punkt?|Braucht eine neutrale Aussage im laufenden Text immer ein Ausrufezeichen?|Endet Mias Brief mit einer Frage?|Lies den letzten Satz von Mias Brief. Fragt sie dort etwas? Welches Satzzeichen steht am Schluss? Vergleiche Wortlaut und Zeichen.
zeichen-komma|Fällt das Komma weg, wenn «und» zwei gleichrangige Wörter einer Aufzählung verbindet?|Brauchen zwei gleichrangige Wörter in einer Aufzählung ein Komma vor «und»?|Werden im Satz über den Einkauf vier Früchte aufgezählt?|Lies den Einkaufssatz. Markiere jede genannte Frucht. Achte auch auf die Wörter nach «und».
zeichen-rede|Steht der Begleitsatz bei direkter Rede ausserhalb der Anführungszeichen?|Steht der ganze Begleitsatz bei direkter Rede zwischen den Anführungszeichen?|Sagt die Figur in der Geschichte genau fünf Wörter?|Markiere nur die Worte der gemeinten Figur. Lass den Begleitsatz weg. Zähle auch weiter, wenn dieselbe Figur nach einer Unterbrechung weiterspricht.
wortbau-stamm|Kann ein gemeinsames Grundwort Wörter zu einer Wortfamilie verbinden?|Schliesst ein gemeinsames Grundwort aus, dass Wörter zur selben Wortfamilie gehören?|Besteht die Wortfamilie an der Tafel aus sechs Wörtern?|Übertrage die Wörter aus dieser Wortfamilie von der Tafel. Hake jeden Eintrag einmal ab. Gibt es doppelte Einträge? Zähle die verschiedenen Wörter.
wortbau-grundwort|Bestimmt bei der beschriebenen Wortzusammensetzung der rechte Teil die Grundbedeutung?|Bestimmt bei der beschriebenen Wortzusammensetzung allein der linke Teil die Grundbedeutung?|Hat das zusammengesetzte Wort im Rätsel zwölf Buchstaben?|Schreibe das zusammengesetzte Rätselwort auf. Setze unter jeden Buchstaben einen Punkt. Zähle die Punkte. Sind es zwölf?
wortbau-chen|Kann die Endung «-chen» auch ein Gefühl ausdrücken?|Zeigt die Endung «-chen» immer nur die wirkliche Grösse an?|Sagt das Kind «Hündchen», weil es seinen Hund gern hat?|Was sagt das Kind über seinen Hund? Suche eine Stelle, an der es den Namen erklärt. Die Endung «-chen» allein verrät den Grund nicht.
satz-zweit|Können in einem Verbzweitsatz mehrere Wörter vor dem gebeugten Verb stehen?|Steht in einem Verbzweitsatz immer genau ein Wort vor dem gebeugten Verb?|Beginnt der erste Satz des Märchens mit einer Zeitangabe?|Lies den ersten Satz des Märchens. Markiere den ganzen Anfang vor dem gebeugten Verb. Prüfe, ob dieser Teil die Frage «Wann?» beantwortet.
satz-frage|Beginnt eine typische Ja-Nein-Frage mit dem gebeugten Verb?|Steht bei typischen Ja-Nein-Fragen immer ein Satzglied vor dem gebeugten Verb?|Antwortet das Kind im Gespräch mit Ja auf die Frage?|Suche im Gespräch die Frage und dann die Antwort des Kindes. Wer spricht direkt nach der Frage? Steht in der Antwort des Kindes ein Ja?
satz-klammer|Können zwischen zwei Teilen eines Verbs andere Wörter stehen?|Passt zwischen die beiden getrennten Teile eines Verbs kein weiteres Wort?|Stehen im Übungssatz drei Wörter zwischen den beiden Verbteilen?|Markiere beide Verbteile. Fahre von einem Teil zum anderen und zähle nur die Wörter dazwischen. Die beiden markierten Teile zählen nicht mit.
sinn-synonym|Können Wörter mit ähnlicher Bedeutung in einem passenden Satz füreinander stehen?|Kann man Wörter mit ähnlicher Bedeutung nie füreinander einsetzen?|Klingt im Gedicht das zweite Wort feierlicher als das erste?|Setze beide Wörter nacheinander an derselben Stelle im Gedicht ein. Welches klingt für dich feierlicher? Woran merkst du das? Andere können es anders hören.
sinn-gegenteil|Haben die beiden Wörter eines Gegensatzpaars entgegengesetzte Bedeutungen?|Bedeuten die beiden Wörter eines Gegensatzpaars genau dasselbe?|Hat das Kind im Text vier Gegensatzpaare gefunden?|Schau dir die Markierungen des Kindes an. Verbinde jedes gefundene Gegensatzpaar mit einer Linie. Zähle die Paare. Sind es vier Linien?
sinn-doppelt|Können zwei Wörter gleich aussehen und Verschiedenes bedeuten?|Müssen sich Homonyme in ihrer sprachlichen Form unterscheiden?|Ist mit «Bank» im Rätsel ein Sitzplatz gemeint?|Lies das ganze Rätsel. Welche Wörter sprechen für einen Sitzplatz, welche für Geld? Passen beide Bedeutungen, bleibt die Lösung offen.
luzern-kapellbruecke|Gingen beim Brand der Luzerner Kapellbrücke 1993 viele Bilder verloren?|Blieben beim Brand der Luzerner Kapellbrücke 1993 alle Bilder erhalten?|Fotografierte ein Besucher die Bilder der Kapellbrücke am Tag vor dem Brand?|Suche eine Aufnahme der Bilder auf der Brücke. Prüfe das genaue Branddatum, den Aufnahmetag und wer das Foto gemacht hat.
luzern-spreuerbruecke|Hat der Name der Luzerner Spreuerbrücke mit Mühlen zu tun?|Hat der Name der Spreuerbrücke laut Luzerner Brückenportal nichts mit Mühlen zu tun?|War der alte Steg zu den Luzerner Mühlen genau zwei Meter breit?|Suche im alten Bauplan nach der Breite des damaligen Stegs. Ist das Mass genau oder gerundet? Du brauchst die Masse des alten Stegs.
luzern-nadelwehr|Bewegen Menschen die langen Hölzer am Luzerner Nadelwehr von Hand?|Bewegen nur Maschinen die langen Hölzer am Luzerner Nadelwehr?|Sind am Luzerner Nadelwehr fünf Personen im Einsatz?|Kläre Tag und Uhrzeit. Suche einen Bericht vom Einsatz am Nadelwehr. Wie viele waren tatsächlich dort? Der Plan zeigt nur, wer eingeteilt war.
bern-aareschlaufe|Liegt der alte Stadtkern von Bern im Bogen der Aare?|Liegt der alte Stadtkern von Bern weit weg von der Aare?|Stehen in der Berner Altstadt fünfzig Bäume an der Aare?|Markiere auf einem aktuellen Baumplan das Ufer der Altstadt an der Aare. Zähle die Bäume dort nur einmal. Ist der ganze Abschnitt erfasst?
bern-zytglogge|Schützte der Zytglogge früher den westlichen Eingang von Bern?|Schützte der Zytglogge den Eingang von Bern im Osten statt im Westen?|Wurde die Uhr am Berner Zytglogge im Frühling eingebaut?|Suche im Zeitstrahl nach dem Einbau der Uhr. Steht dort der Monat? Das Baujahr des Turms allein sagt dir die Jahreszeit des Einbaus nicht.
bern-lauben|Schützen die Berner Lauben auch vor Regen?|Bieten die Berner Lauben bei Regen keinen Schutz?|Gibt es unter der ersten Berner Laube einen Buchladen?|Von welcher Seite zählst du die Lauben? Suche die erste von dort aus auf einem aktuellen Plan der Gasse. Welches Geschäft ist eingetragen?
alpen-grimsel|Trugen Maultiere Waren über den Grimselpass?|Trugen nur Pferde Waren über den Grimselpass?|Führte ein Händler acht Tiere über den Grimselpass?|Suche im Reisebericht nach dem Händler am Grimselpass. Wie viele Tiere führte er selbst? Die Zahl der Tiere der ganzen Gruppe kann grösser sein.
alpen-wassen|Sieht man bei der Bergfahrt mit dem Zug die Kirche von Wassen dreimal?|Sieht man bei der Bergfahrt mit dem Zug die Kirche von Wassen nur einmal?|Hat der Zug auf der Bergfahrt bei Wassen neun Wagen?|Welche Fahrt ist gemeint? Zähle auf einer Aufnahme des ganzen Zuges jeden Wagen einmal. Prüfe, ob das Bild wirklich von dieser Fahrt stammt.
alpen-rigi|Greifen die Zahnräder der Rigibahn ab Vitznau in eine feste Stange?|Fährt die Stange zwischen den Schienen mit dem Zug auf die Rigi hinauf?|Sitzen vierzig Personen im Zug von Vitznau auf die Rigi?|Suche für diese Fahrt die Zahl der besetzten Sitzplätze. Die Fahrgastzahl allein reicht nicht.
seen-brienzersee|Beeinflussen kleine Teilchen im Wasser die Farbe des Brienzersees?|Haben die Teilchen im Wasser gar keinen Einfluss auf die Farbe des Brienzersees?|Ist das Wasser des Brienzersees am Ufer dunkelgrün?|Suche eine Farbaufnahme vom gemeinten Ufer. Stimmen Ort und Zeitpunkt? Prüfe die Farbe nahe am Ufer und vergleiche sie mit der Seemitte.
seen-genfersee|Beginnt die Rhone am Rhonegletscher?|Beginnt die Rhone in Genf?|Hatte das Wasser der Rhone bei Genf am Vortag zwölf Grad?|Bestimme das Datum des Vortags. Suche in der Messtabelle die Rhone bei Genf. Lies für diesen Tag die Wassertemperatur ab. Ist auch die Uhrzeit angegeben?
seen-bodensee|Nennt der Text zwei Bundesländer am deutschen Ufer des Bodensees?|Nennt der Text für das deutsche Ufer des Bodensees nur Bayern?|Ist das Schweizer Ufer des Bodensees hundert Kilometer lang?|Suche eine Längenangabe für das ganze Schweizer Ufer. Ist das Ufer mit allen Buchten gemeint oder die gerade Strecke zwischen zwei Orten?
alltag-eisschrank|Konnte Eis, das man im Winter aus Seen holte, noch im Sommer kühlen?|Wurde das Eis aus den Juraseen nur im Winter zum Kühlen genutzt?|Wog der grösste Eisblock aus den Juraseen fünfzig Kilogramm?|Prüfe, ob die Liste den grössten Eisblock kennzeichnet. Lies für genau diesen Block das Gewicht in Kilogramm ab.
alltag-waschtag|Gab es auf dem Land früher nur selten eine grosse Wäsche?|Fand die grosse Wäsche auf dem Land früher jeden Tag statt?|Wusch die Familie auf dem Land ihre Wäsche jeweils am Dienstag?|Vergleiche mehrere Einträge im Waschtagebuch dieser Familie. An welchem Wochentag wurde jeweils gewaschen? Ein einzelner Dienstag belegt keine Regel.
alltag-schiefertafel|Konnten die Kinder ihre Schiefertafeln mehrmals benutzen?|Mussten die Kinder jede Schiefertafel nach dem ersten Beschreiben wegwerfen?|Schrieb das Kind zuerst seinen Namen auf die Schiefertafel?|Suche im Bericht die erste Schreibhandlung des Kindes. Was stand zuerst auf der Tafel? Die letzte Zeile nach dem Abwischen verrät das nicht.
saiten-geige|Reibt das Bogenhaar der Geige durch das Harz stärker an der Saite?|Verringert das Harz die Reibung zwischen Geigenbogen und Saite?|Wurde der Geigenbogen vor dem Konzert zweimal mit Harz eingerieben?|Suche im Bericht zur Vorbereitung dieses Konzerts jede Stelle, an der der Bogen mit Harz eingerieben wird. Sind es zwei verschiedene Vorgänge?
saiten-gitarre|Steigt der Ton bei gleicher Spannung, wenn der schwingende Teil der Gitarrensaite kürzer wird?|Sinkt der Ton bei gleicher Spannung, wenn der schwingende Teil der Gitarrensaite kürzer wird?|War die Gitarrensaite zu Beginn des Versuchs sechzig Zentimeter lang?|Suche auf dem Versuchsblatt die Länge der Saite vor dem ersten Greifen. Steht dort 60 cm? Prüfe, welcher Teil der Saite gemessen wurde.
saiten-klavier|Trifft beim Drücken einer Klaviertaste ein Hammer die Saiten?|Zupft die Klaviertaste die Saiten ohne Hammer?|Hat das Klavier im Saal weisse Holzbeine?|Prüfe die Farbe auf einem Farbfoto. Lies in der Beschreibung dieses Klaviers nach, aus welchem Material die Beine sind.
blasen-klarinette|Bringt der Luftstrom das dünne Blatt der Klarinette zum Schwingen?|Bleibt das Blatt der Klarinette beim Hineinblasen völlig ruhig?|Wurde das Blatt der Klarinette am Vortag gewechselt?|Bestimme den Vortag. Suche im Pflegeheft genau dieser Klarinette alle Einträge für dieses Datum. Wird dort ein Wechsel des Blatts erwähnt?
blasen-querfloete|Trifft der Luftstrahl bei der Querflöte auf den gegenüberliegenden Rand der Öffnung?|Endet der Luftstrahl bei der Querflöte schon vor dem gegenüberliegenden Rand der Öffnung?|Ist die Querflöte aus Silber?|Suche in der Beschreibung genau dieser Querflöte nach dem Material. Ist Silber angegeben oder nur eine silberne Farbe?
blasen-posaune|Ändert der Zug der Posaune die Länge des Rohrs?|Bleibt das Rohr der Posaune gleich lang, wenn man den Zug bewegt?|Gehört die Posaune der Musikschule?|Prüfe in der Liste, wem diese Posaune gehört. Ist sie nur ausgeliehen? Dass sie in der Musikschule steht, sagt dir noch nicht, wem sie gehört.
schlag-pauke|Wird der Ton der Pauke höher, wenn das Fell stärker gespannt ist?|Wird der Ton der Pauke tiefer, wenn das Fell stärker gespannt ist?|Steht die Pauke im Orchester links?|Von wo schaust du auf das Orchester? Richte den Sitzplan so aus, wie du auf die Bühne blickst. Auf welcher Seite ist die Pauke eingezeichnet?
schlag-trommel|Schwingen die Drähte der kleinen Trommel am unteren Fell?|Liegen die Drähte der kleinen Trommel nur auf dem oberen Fell?|Sind an der kleinen Trommel genau zwanzig Drähte gespannt?|Suche ein Bild der ganzen Unterseite. Markiere an einem Ende jeden Draht einmal. Sind alle Drähte zu sehen? Zähle die Markierungen.
schlag-xylophon|Kann ein schnelles Wechselspiel beider Schlägel den Xylophonton länger wirken lassen?|Spielt man den Wirbel auf dem Xylophon mit nur einem Schlägel?|Dauert der Wirbel auf dem Xylophon im Musikstück vier Sekunden?|Suche in der Aufnahme den Beginn und das Ende des Wirbels. Ziehe die Startzeit von der Endzeit ab. Sind es vier Sekunden? Prüfe die Zeitangaben.
tanz-spiegel|Versuchen die Kinder beim Spiegeltanz, sich gleichzeitig zu bewegen?|Soll das zweite Kind beim Spiegeltanz erst anfangen, wenn der ganze Tanz vorbei ist?|Tragen beide Kinder beim Spiegeltanz blaue Schuhe?|Sieh auf einem Farbbild dieses Tanzes nach. Prüfe die Schuhe für jedes Kind einzeln. Sind beide Paare ganz zu sehen?
tanz-kanon|Beginnen die Kinder beim Tanzkanon zu verschiedenen Zeiten mit derselben Bewegung?|Beginnen beim Tanzkanon alle gleichzeitig mit derselben Bewegung?|Besteht die Gruppe beim Tanzkanon aus sieben Kindern?|Nimm die Liste der ganzen Tanzgruppe. Zähle jedes Kind einmal, auch bei einem späteren Einsatz. Die Zahl der Einsätze kann eine andere sein.
tanz-hoehe|Kann man dieselbe Tanzbewegung weiter oben oder weiter unten ausführen?|Muss man beim Abwandeln einer Tanzbewegung immer auf derselben Höhe bleiben?|Beginnt die Tanzfolge mit einer Drehung?|Lies im Tanzplan die erste Bewegung nach der Startposition. Steht dort eine Drehung? Prüfe, ob der Plan die ganze Folge zeigt.
textil-spinnen|Werden die Wollfasern vor dem Spinnen gekämmt?|Werden die Wollfasern erst nach dem Spinnen gekämmt?|Ist der fertig gesponnene Wollfaden rot?|Suche auf einer Farbaufnahme den fertigen Faden. Siehst du den gesponnenen Faden oder nur die Wolle davor? Welche Farbe kannst du erkennen?
textil-weben|Läuft der Querfaden beim einfachen Weben abwechselnd über und unter den Kettfäden?|Läuft der Querfaden beim einfachen Weben immer über alle Kettfäden?|Hat der Stoff für die Tasche zehn Kettfäden?|Zähle in der Zeichnung nur die gespannten Kettfäden über die ganze Stoffbreite. Lass den quer laufenden Faden aus.
textil-stricken|Kann man auch mit den Fingern stricken?|Kann man nur mit Nadeln stricken?|Ist der fertig gestrickte Schal einen Meter lang?|Lege den fertigen Schal flach hin, ohne ihn zu dehnen. Miss vom Nullstrich des Massbands bis zum anderen Ende. Sind es 100 Zentimeter?
"""#

    /// Nur nach einer gewählten Karte. Dieselbe kurze Frage kann je nach
    /// Text etwas anderes meinen. «Und am Dienstag?» bezieht sich beim Mond
    /// auf den Vollmond, beim Waschtag auf den Wochentag der grossen Wäsche.
    /// Dieser Index enthält weder Antworten noch die Reihenfolge im Quiz.
    static let anschlusswörter: [String: [String]] = [
        "natur-tag": ["jeden Tag", "nur einmal im Jahr", "um sieben Uhr"],
        "natur-jahreszeiten": ["gegensätzliche Jahreszeiten", "überall dieselbe Jahreszeit", "im nächsten Sommer"],
        "natur-mond": ["der Mond", "gar kein Sonnenlicht", "am Dienstag"],
        "natur-verdunstung": ["bevor es kocht", "wenn es kocht", "in einer Stunde"],
        "natur-kondensation": ["feuchte Luft", "trockene Luft", "auf meiner Brille"],
        "natur-regen": ["aus schmelzenden Eiskristallen", "niemals Regen", "bis zum Mittag"],
        "natur-fuchs": ["die Raupen", "auch Gras", "vor dem Haus"],
        "natur-raupe": ["die alte Haut", "ohne Grenze", "am Montag"],
        "natur-falter": ["vier Schritte", "genau drei Schritte", "genau zwölf Tage"],
        "natur-licht": ["in zwei Gruppen", "in einer einzigen Gruppe", "in unserem Klassenzimmer"],
        "natur-schatten": ["hinter dem Hindernis", "nur vor dem Hindernis", "zwei Meter lang"],
        "natur-spiegel": ["die beiden Winkel", "verschieden gross", "dreissig Zentimeter breit"],
        "kultur-wasserleitung": ["unter der Erde", "über der Erde", "sechs Jahre"],
        "kultur-hypokaust": ["warme Luft", "ganz mit Stein gefüllt", "zehn Personen"],
        "kultur-roemerbad": ["eine Ausnahme", "alle Räume", "zwei Münzen"],
        "kultur-landessprachen": ["vier Landessprachen", "genau fünf Landessprachen", "in meiner Klasse"],
        "kultur-mundart": ["je nach Gegend", "überall genau gleich", "auf Hochdeutsch"],
        "kultur-biel": ["auch in Fahrplänen", "nur auf Ortstafeln", "auf Gleis vier"],
        "kultur-alphorn": ["am Hang", "die Biegung des Alphorns", "drei Meter lang"],
        "kultur-jodel": ["den Naturjodel", "genau dasselbe", "am Freitag"],
        "kultur-kuhglocke": ["auch bei Nebel", "nur bei guter Sicht", "im Stall"],
        "kultur-bildausschnitt": ["ein anderer Ausschnitt", "immer gleich", "noch einen Hund"],
        "kultur-klickkoeder": ["eine Überschrift", "jede auffällige Überschrift", "hundertmal angeklickt"],
        "kultur-fakt": ["persönliche Meinungen", "belegte Tatsachen", "unsere Klasse"],
        "technik-hebel": ["auch die Länge der Hebelarme", "allein die Kraft", "im Werkraum"],
        "technik-seilrolle": ["auch die Reibung", "die Reibung", "mit den Rollen"],
        "technik-rampe": ["auf einer idealen Rampe", "immer kleiner", "zwei Meter hoch"],
        "weltall-sonne": ["aus Wasserstoff", "aus Helium", "fünf Farben"],
        "weltall-mars": ["Eisen im Marsboden", "die rote Farbe", "genau sieben Monate"],
        "weltall-saturn": ["unterschiedlich schnell", "gleich schnell", "einen Millimeter gross"],
        "wetter-wind": ["die Drehung der Erde", "unabhängig von der Drehung der Erde", "in Luzern"],
        "wetter-prognose": ["mit leicht veränderten Startwerten", "mit genau denselben Startwerten", "genau zwölfmal"],
        "wetter-klima": ["über viele Jahre", "von einem einzigen Nachmittag", "ein Sonntag"],
        "erde-gebirge": ["zwei Kontinente", "die Erdkruste", "achttausend Meter hoch"],
        "erde-erdbeben": ["die verhakten Gesteinsblöcke", "die ganze Zeit still", "eine Minute"],
        "erde-vulkan": ["das geschmolzene Gestein", "bevor die Schmelze an die Oberfläche tritt", "hundert Meter"],
        "schweiz-foederalismus": ["26 Kantone", "24 Kantone", "die Schweizer Karte"],
        "schweiz-parlament": ["Nationalrat und Ständerat", "eine Kammer über der anderen", "gleich viele Fenster"],
        "schweiz-abstimmung": ["Wahlen und Abstimmungen", "genau dasselbe", "am letzten Sonntag"],
        "geschichte-quelle": ["von unserer Frage", "egal welche Frage wir stellen", "mit Bleistift"],
        "geschichte-verfassung": ["die Gewaltenteilung von 1848", "1948", "dreissig Seiten"],
        "geschichte-frauenstimmrecht": ["die zweite", "die erste", "in unserem Dorf"],
        "karte-massstab": ["250 Meter", "nur 25 Metern", "der Schulweg"],
        "karte-hoehe": ["wie steil das Gelände ist", "der Abstand der Höhenlinien", "der Wanderweg"],
        "karte-legende": ["auch Abkürzungen", "nur die Farben", "der Stern"],
        "kunst-collage": ["verschiedene Papiersorten", "nur eine Sorte Papier", "im zweiten Stock"],
        "kunst-farbkreis": ["drei Paare", "vier Paare", "eine gelbe Überschrift"],
        "kunst-hochdruck": ["die erhöhten Stellen", "in den Vertiefungen", "auf rotes Papier"],
        "pflanzen-keimung": ["den Wasserbedarf", "Wasser im Text", "am vierten Tag"],
        "pflanzen-bestaeubung": ["auch der Wind", "nur der Wind", "vor dem Fenster"],
        "pflanzen-verbreitung": ["beim Fallen", "völlig ungebremst", "neben der Parkbank"],
        "wald-totholz": ["Käfer und Pilze", "nur Käfer", "hinter der Schule"],
        "wald-pilz": ["der Wurzelpilz", "ohne Zucker", "von einer Buche"],
        "wald-laub": ["am Boden", "keine Rolle", "in acht Wochen"],
        "tierwelt-igel": ["die Körpertemperatur", "im Winterschlaf", "im Schulgarten"],
        "tierwelt-schneehase": ["die Länge des Tages", "wie lang der Tag ist", "um sechs Uhr"],
        "tierwelt-storch": ["einzelne Weissstörche", "alle Weissstörche", "auf dem Schulhausdach"],
        "stoffe-papier": ["auch aus Altpapier", "nie Altpapier", "unser Schulheft"],
        "stoffe-glas": ["dem Grünglas", "dem Weissglas", "am Mittwoch"],
        "stoffe-mehrweg": ["wieder gefüllt", "nach der ersten Füllung", "auf dem Tisch"],
        "zahlen-strahl": ["eine feste Einheit", "bei jedem Schritt", "bei fünf"],
        "zahlen-nachbarn": ["beim Vorwärtszählen", "keine Nachbarzahl", "die 47"],
        "zahlen-buendel": ["als Null", "leere Stellen", "fünf Spalten"],
        "zahlreihe-teiler": ["ohne Rest", "immer der Rest eins", "ein Teiler von 24"],
        "zahlreihe-vielfache": ["das kleinste gemeinsame Vielfache", "das grösste gemeinsame Vielfache", "drei und fünf"],
        "zahlreihe-primzahl": ["grösser als eins", "die Eins", "die erste Zeile"],
        "flaeche-rand": ["gleich lang", "immer verschieden lang", "auf dem Übungsblatt"],
        "flaeche-rechteck": ["Länge mal Breite", "die Länge und die Breite", "zwölf Kästchen"],
        "flaeche-dreieck": ["zwei Dreiecke", "mit einem Viertel der Fläche", "vier Quadratmeter"],
        "rund-kreis": ["gleich weit", "näher am Mittelpunkt", "in unserer Zeichnung"],
        "rund-radius": ["bis zum Kreisrand", "beide Enden", "auf acht Zentimeter"],
        "rund-durchmesser": ["doppelt so lang", "halb so lang", "auf dem Plakat"],
        "daten-anzahl": ["ein bestimmtes Ergebnis", "nur die Fehlversuche", "viermal eine Sechs"],
        "daten-anteil": ["durch die Zahl aller Versuche", "durch die Trefferzahl", "bei der Hälfte unserer Versuche"],
        "daten-mittel": ["alle Werte", "nur den grössten Wert", "sieben"],
        "wortart-nomen": ["Nomen für Gefühle", "immer klein", "in unserem Lesestück"],
        "wortart-verb": ["die Einzahl", "Einzahl und Mehrzahl", "zwei Kinder"],
        "wortart-adjektiv": ["mit dem Verb «sein»", "direkt vor einem Nomen", "zwei Adjektive"],
        "zeichen-ende": ["mit einem Punkt", "immer ein Ausrufezeichen", "Mias Brief"],
        "zeichen-komma": ["zwei gleichrangige Wörter", "ein Komma vor «und»", "vier Früchte"],
        "zeichen-rede": ["ausserhalb der Anführungszeichen", "zwischen den Anführungszeichen", "genau fünf Wörter"],
        "wortbau-stamm": ["ein gemeinsames Grundwort", "zur selben Wortfamilie", "an der Tafel"],
        "wortbau-grundwort": ["der rechte Teil", "allein der linke Teil", "zwölf Buchstaben"],
        "wortbau-chen": ["auch ein Gefühl", "immer nur die wirkliche Grösse", "«Hündchen»"],
        "satz-zweit": ["mehrere Wörter", "immer genau ein Wort", "mit einer Zeitangabe"],
        "satz-frage": ["mit dem gebeugten Verb", "immer ein Satzglied", "im Gespräch"],
        "satz-klammer": ["andere Wörter", "kein weiteres Wort", "drei Wörter"],
        "sinn-synonym": ["in einem passenden Satz", "nie füreinander", "im Gedicht"],
        "sinn-gegenteil": ["entgegengesetzte Bedeutungen", "genau dasselbe", "vier Gegensatzpaare"],
        "sinn-doppelt": ["gleich aussehen", "in ihrer sprachlichen Form", "ein Sitzplatz"],
        "luzern-kapellbruecke": ["viele Bilder", "alle Bilder", "am Tag vor dem Brand"],
        "luzern-spreuerbruecke": ["mit Mühlen", "nichts mit Mühlen", "genau zwei Meter breit"],
        "luzern-nadelwehr": ["von Hand", "nur Maschinen", "fünf Personen"],
        "bern-aareschlaufe": ["im Bogen der Aare", "weit weg von der Aare", "fünfzig Bäume"],
        "bern-zytglogge": ["den westlichen Eingang", "im Osten", "im Frühling"],
        "bern-lauben": ["auch vor Regen", "bei Regen", "einen Buchladen"],
        "alpen-grimsel": ["Maultiere", "nur Pferde", "acht Tiere"],
        "alpen-wassen": ["dreimal", "nur einmal", "neun Wagen"],
        "alpen-rigi": ["eine feste Stange", "mit dem Zug", "vierzig Personen"],
        "seen-brienzersee": ["kleine Teilchen", "gar keinen Einfluss", "am Ufer"],
        "seen-genfersee": ["am Rhonegletscher", "in Genf", "zwölf Grad"],
        "seen-bodensee": ["zwei Bundesländer", "nur Bayern", "das Schweizer Ufer"],
        "alltag-eisschrank": ["noch im Sommer", "nur im Winter", "fünfzig Kilogramm"],
        "alltag-waschtag": ["nur selten", "jeden Tag", "am Dienstag"],
        "alltag-schiefertafel": ["mehrmals benutzen", "nach dem ersten Beschreiben", "zuerst seinen Namen"],
        "saiten-geige": ["durch das Harz", "die Reibung", "vor dem Konzert"],
        "saiten-gitarre": ["steigt der Ton", "sinkt der Ton", "sechzig Zentimeter"],
        "saiten-klavier": ["ein Hammer", "ohne Hammer", "weisse Holzbeine"],
        "blasen-klarinette": ["das dünne Blatt", "völlig ruhig", "am Vortag"],
        "blasen-querfloete": ["auf den gegenüberliegenden Rand", "schon vor dem gegenüberliegenden Rand", "aus Silber"],
        "blasen-posaune": ["die Länge des Rohrs", "gleich lang", "der Musikschule"],
        "schlag-pauke": ["höher", "tiefer", "im Orchester"],
        "schlag-trommel": ["am unteren Fell", "nur auf dem oberen Fell", "genau zwanzig Drähte"],
        "schlag-xylophon": ["ein schnelles Wechselspiel", "mit nur einem Schlägel", "vier Sekunden"],
        "tanz-spiegel": ["gleichzeitig", "wenn der ganze Tanz vorbei ist", "blaue Schuhe"],
        "tanz-kanon": ["zu verschiedenen Zeiten", "alle gleichzeitig", "sieben Kindern"],
        "tanz-hoehe": ["weiter unten", "immer auf derselben Höhe", "mit einer Drehung"],
        "textil-spinnen": ["vor dem Spinnen", "erst nach dem Spinnen", "der fertig gesponnene Wollfaden"],
        "textil-weben": ["über und unter den Kettfäden", "immer über alle Kettfäden", "zehn Kettfäden"],
        "textil-stricken": ["auch mit den Fingern", "nur mit Nadeln", "einen Meter lang"]
    ]

    private static let kurzeAnschlüsse = Set(anschlusswörter.values.flatMap { $0.map { $0.lowercased() } })

    /// nil bedeutet eine andere Suche, die leere Liste einen fehlenden
    /// Bezug. Im zweiten Fall keine Treffer aus einem fremden Thema zeigen.
    /// Nur die vollständig passende Frage wird zur Wahl angeboten. Bei
    /// «Und der Mond?» bleiben beide Fragen zum zurückgeworfenen Licht
    /// sichtbar, auch wenn zuvor erst eine davon gelesen wurde.
    static func anschlussfragen(_ text: String, nach start: Fragefaden?) -> [Nachfrage]? {
        guard text.utf8.count <= 600, text.count <= 160 else { return nil }
        let satz = anfrage(text)
        switch satz {
        case "welche fragen gibt es dazu", "welche fragen passen zum text",
             "welche anderen fragen gibt es dazu", "und die anderen fragen", "noch eine frage dazu":
            guard let start, let karte = start.karte else { return [] }
            return nachfragen(karte).filter { $0 != start.nachfrage }
        default: break
        }
        guard satz.hasPrefix("und ") else { return nil }
        let wortlaut = String(satz.dropFirst(4))
        guard kurzeAnschlüsse.contains(wortlaut) else { return nil }
        guard let karte = start?.karte, let wörter = anschlusswörter[karte.id],
              wörter.contains(where: { $0.lowercased() == wortlaut }) else { return [] }
        // Nur im festen Fragetext dürfen Kommas eine Wortgrenze bilden.
        // In der Kindereingabe bleiben Vorzeichen, Zahlen und Zusätze stehen.
        let teil = " " + wortlaut + " "
        return nachfragen(karte).filter {
            let frage = anfrage($0.frage).replacingOccurrences(of: ",", with: " ")
            let wörter = frage.split(whereSeparator: \.isWhitespace).joined(separator: " ")
            return (" " + wörter + " ").contains(teil)
        }
    }
}
