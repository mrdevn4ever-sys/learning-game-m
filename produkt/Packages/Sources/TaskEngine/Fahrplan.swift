import Foundation

/// Erfunden für das Spiel. Die drei Halte jeder Fahrt gehören zusammen.
public struct Fahrplan: Equatable, Sendable {
    public let ort, frage: String
    public let antworten: [String]
    public let richtig: Int
    public let tipp, erklärung: String
    public let fehler: [String]

    public static func karten(_ weg: Ausflug.Weg, klasse: Int) -> [Fahrplan] {
        switch (weg, klasse) {
        case (.zug, 1):
            return [
                .init(ort: "Wolkenau",
                      frage: "Am Fenster sitzen 2 Kinder. Ein Kind setzt sich dazu. Wie viele Kinder sitzen jetzt am Fenster?",
                      antworten: ["2 Kinder", "3 Kinder", "4 Kinder"], richtig: 1,
                      tipp: "Zeige 2 Finger. Nimm einen Finger dazu.",
                      erklärung: "Zähle von 2 einen Schritt weiter. Jetzt sitzen 3 Kinder am Fenster.",
                      fehler: ["2 Kinder waren schon da. Das neue Kind zählt auch.", "",
                               "Für 4 Kinder müssten 2 dazukommen. Es kommt nur eines."]),
                .init(ort: "Fuchshalt",
                      frage: "Vorne fährt der Fuchswagen. Dann kommt der Hasenwagen. Hinten fährt der Bärenwagen. Welcher Wagen ist in der Mitte?",
                      antworten: ["Fuchswagen", "Bärenwagen", "Hasenwagen"], richtig: 2,
                      tipp: "In der Mitte hast du einen Wagen vor dir und einen hinter dir.",
                      erklärung: "Erst der Fuchs, dann der Hase, dann der Bär. Der Hasenwagen ist in der Mitte.",
                      fehler: ["Der Fuchswagen ist ganz vorne. Gehe einen Wagen zurück.",
                               "Der Bärenwagen ist ganz hinten. Gehe einen Wagen nach vorne.", ""]),
                .init(ort: "Luzern",
                      frage: "Am Bahnhof hängen abwechselnd rote und gelbe Fahnen. Rot, gelb, rot, gelb. Welche Farbe kommt jetzt?",
                      antworten: ["Rot", "Gelb", "Blau"], richtig: 0,
                      tipp: "Sprich die Farben in Paaren.",
                      erklärung: "Das Paar heisst rot, gelb. Nach dem zweiten Paar beginnt wieder rot.",
                      fehler: ["", "Gelb war gerade dran. Die Farbe wechselt jedes Mal.",
                               "Blau kommt in diesem Paar nicht vor. Bleib bei rot und gelb."])
            ]
        case (.schiff, 1):
            return [
                .init(ort: "Muschelbucht",
                      frage: "Auf dem Steg sitzen 4 Möwen. Eine fliegt weg. Wie viele Möwen bleiben auf dem Steg?",
                      antworten: ["5 Möwen", "4 Möwen", "3 Möwen"], richtig: 2,
                      tipp: "Zeige 4 Finger. Klappe einen Finger ein.",
                      erklärung: "Zähle von 4 einen Schritt zurück. Auf dem Steg bleiben 3 Möwen.",
                      fehler: ["5 wären es, wenn eine Möwe dazukäme. Hier fliegt eine weg.",
                               "4 Möwen waren es am Anfang. Zähle die fliegende Möwe nicht mehr mit.", ""]),
                .init(ort: "Entensteg",
                      frage: "Drei Boote fahren hintereinander. Vorne fährt der Stern. Dahinter fährt der Mond. Ganz hinten fährt die Sonne. Wer fährt direkt hinter dem Stern?",
                      antworten: ["Der Mond", "Die Sonne", "Der Stern"], richtig: 0,
                      tipp: "Starte ganz vorne. Gehe ein Boot zurück.",
                      erklärung: "Die Boote fahren in der Reihe Stern, Mond, Sonne. Auf den Stern folgt der Mond.",
                      fehler: ["", "Die Sonne fährt an letzter Stelle. Schau auf das Boot davor.",
                               "Der Stern fährt vorne. Gesucht ist das nächste Boot."]),
                .init(ort: "Luzern",
                      frage: "Das Schiff hupt im Wechsel kurz und lang. Kurz, lang, kurz. Wie klingt der nächste Ton?",
                      antworten: ["Kurz", "Lang", "Kurz und lang zusammen"], richtig: 1,
                      tipp: "Klopfe den Wechsel auf den Tisch. Beginne mit kurz.",
                      erklärung: "Immer ein kurzer Ton und dann ein langer. Nach dem kurzen Ton folgt ein langer.",
                      fehler: ["Der letzte Ton war schon kurz. Jetzt wechselt der Klang.", "",
                               "Die Töne kommen einzeln. Hör in Gedanken auf den Ton nach kurz."])
            ]
        case (.zug, 2):
            return [
                .init(ort: "Wolkenau",
                      frage: "Im Zug sind 8 Plätze frei. 5 Kinder setzen sich. Wie viele Plätze bleiben frei?",
                      antworten: ["13 Plätze", "5 Plätze", "3 Plätze"], richtig: 2,
                      tipp: "Lege 8 Plättchen hin. Decke für jedes Kind eines ab.",
                      erklärung: "5 der 8 Plätze sind jetzt besetzt. Von 5 bis 8 fehlen noch 3. Das sind die freien Plätze.",
                      fehler: ["8 und 5 zusammen geben 13. Jedes Kind besetzt aber einen der 8 freien Plätze.",
                               "5 Plätze sind jetzt besetzt. Zähle die übrigen Plätze.", ""]),
                .init(ort: "Fuchshalt",
                      frage: "Auf deiner Seite kommt jede gerade Gleisnummer der Reihe nach. Du gehst an Gleis 2, 4 und 6 vorbei. Welches Gleis kommt als Nächstes?",
                      antworten: ["Gleis 8", "Gleis 7", "Gleis 10"], richtig: 0,
                      tipp: "Wie gross ist der Schritt von 2 zu 4?",
                      erklärung: "Die Zahlen wachsen immer um 2. Von 6 gehst du über 7 zu 8.",
                      fehler: ["", "7 liegt nur einen Schritt nach 6. Gehe noch einen Schritt.",
                               "Zwischen 6 und 10 liegt noch eine gerade Zahl. Gehe von 6 aus zwei Schritte weiter."]),
                .init(ort: "Luzern",
                      frage: "Zwei Familien steigen aus. Eine hat 7 Koffer, die andere 6. Wie viele Koffer laden sie zusammen aus?",
                      antworten: ["12 Koffer", "13 Koffer", "14 Koffer"], richtig: 1,
                      tipp: "Fülle zuerst von 7 bis 10 auf.",
                      erklärung: "Teile 6 in 3 und 3. Mit den ersten 3 kommst du von 7 auf 10. Noch 3 dazu gibt 13.",
                      fehler: ["12 sind zweimal 6. Die erste Familie hat einen Koffer mehr.", "",
                               "14 sind zweimal 7. Die zweite Familie hat einen Koffer weniger."])
            ]
        case (.schiff, 2):
            return [
                .init(ort: "Muschelbucht",
                      frage: "Am Steg warten 9 Kinder. 4 gehen schon an Bord. Wie viele Kinder warten noch am Steg?",
                      antworten: ["5 Kinder", "4 Kinder", "13 Kinder"], richtig: 0,
                      tipp: "Zähle von 9 für jedes Kind an Bord einen Schritt zurück.",
                      erklärung: "Vier Schritte zurück von 9 sind 8, 7, 6, 5. Noch 5 Kinder warten.",
                      fehler: ["", "4 Kinder sind schon an Bord. Gesucht sind die anderen.",
                               "9 und 4 zusammen geben 13. Die Gruppe am Steg wird aber kleiner."]),
                .init(ort: "Entensteg",
                      frage: "Du fährst an den Bojen 9, 7 und 5 vorbei. Die Zahlen sinken in gleichen Schritten. Welche Boje folgt?",
                      antworten: ["Boje 4", "Boje 3", "Boje 7"], richtig: 1,
                      tipp: "Zähle die Schritte von 9 zurück bis 7.",
                      erklärung: "Die Zahl sinkt jedes Mal um 2. Von 5 geht es über 4 zurück zu 3.",
                      fehler: ["4 ist erst ein Schritt zurück. Der Sprung ist so gross wie von 7 zu 5.", "",
                               "7 liegt vor der 5 in deiner Reihe. Zähle weiter rückwärts."]),
                .init(ort: "Luzern",
                      frage: "Auf dem Oberdeck winken 8 Kinder. Unten winken 5 Kinder. Wie viele winken zusammen?",
                      antworten: ["10 Kinder", "12 Kinder", "13 Kinder"], richtig: 2,
                      tipp: "Wie viele fehlen von 8 bis 10? Teile die 5 dafür auf.",
                      erklärung: "Von den 5 Kindern zählst du zuerst 2 zu den 8. Das gibt 10. Die übrigen 3 machen 13.",
                      fehler: ["8 und 2 zusammen geben 10. Unten winken aber 5 Kinder.",
                               "Von 8 bis 12 sind es 4 Schritte. Unten winken 5 Kinder.", ""])
            ]
        case (.zug, 3):
            return [
                .init(ort: "Wolkenau",
                      frage: "Abfahrten ab Wolkenau\n08:15 nach Fuchshalt\n08:25 nach Mooswald\n08:35 nach Fuchshalt\nDu bist um 08:20 am Gleis. Welchen Zug nach Fuchshalt erreichst du?",
                      antworten: ["08:35", "08:25", "08:15"], richtig: 0,
                      tipp: "Suche zuerst dein Ziel. Prüfe dann die Uhrzeiten.",
                      erklärung: "Um 08:20 ist der erste Zug nach Fuchshalt schon weg. Der nächste dorthin fährt um 08:35.",
                      fehler: ["", "Der Zug um 08:25 fährt nach Mooswald. Lies das Ziel in der nächsten Zeile.",
                               "Um 08:15 bist du noch nicht am Gleis. Suche eine spätere Fahrt."]),
                .init(ort: "Fuchshalt",
                      frage: "Wolkenau ab 08:35\nFuchshalt an 08:55\nWie lange sitzt du bis Fuchshalt im Zug?",
                      antworten: ["15 Minuten", "25 Minuten", "20 Minuten"], richtig: 2,
                      tipp: "Gehe von 08:35 in Schritten von 5 Minuten bis 08:55.",
                      erklärung: "Von 08:35 bis 08:45 sind es 10 Minuten. Bis 08:55 sind es nochmals 10. Die Fahrt dauert 20 Minuten.",
                      fehler: ["Nach 15 Minuten ist es erst 08:50. Zähle bis 08:55 weiter.",
                               "Nach 25 Minuten wäre es schon 09:00. Der Zug hält 5 Minuten früher.", ""]),
                .init(ort: "Luzern",
                      frage: "Fuchshalt ab 08:55\nFahrzeit bis Luzern 15 Minuten\nWann hält der Zug in Luzern?",
                      antworten: ["09:15", "09:10", "09:00"], richtig: 1,
                      tipp: "Rechne zuerst bis zur vollen Stunde.",
                      erklärung: "Bis 09:00 vergehen 5 Minuten. Von den 15 Minuten bleiben 10. Du kommst um 09:10 an.",
                      fehler: ["Um 09:15 wärst du 20 Minuten gefahren. Die ersten 5 Minuten liegen vor 09:00.", "",
                               "Um 09:00 sind erst 5 Minuten vorbei. Zähle die übrigen 10 dazu."])
            ]
        case (.schiff, 3):
            return [
                .init(ort: "Muschelbucht",
                      frage: "Abfahrten ab Muschelbucht\n09:05 zum Entensteg\n09:15 zur Kieselinsel\n09:20 zum Entensteg\nDu kommst um 09:10 zum Schiffsteg. Wann kannst du zum Entensteg fahren?",
                      antworten: ["09:15", "09:20", "09:05"], richtig: 1,
                      tipp: "Vergleiche bei den Fahrten nach 09:10 die Ziele.",
                      erklärung: "Das erste Schiff zum Entensteg ist weg. Das nächste Schiff dorthin legt um 09:20 ab.",
                      fehler: ["Das Schiff um 09:15 bringt dich zur Kieselinsel. Suche den Entensteg.", "",
                               "Das Schiff um 09:05 legt 5 Minuten vor deiner Ankunft ab."]),
                .init(ort: "Entensteg",
                      frage: "Muschelbucht ab 09:20\nEntensteg an 09:45\nWie lange bist du auf dem Wasser?",
                      antworten: ["25 Minuten", "20 Minuten", "30 Minuten"], richtig: 0,
                      tipp: "Zähle zuerst bis 09:40 und dann bis zur Ankunft.",
                      erklärung: "Von 09:20 bis 09:40 sind es 20 Minuten. Dazu kommen 5 Minuten bis 09:45. Das sind 25 Minuten.",
                      fehler: ["", "Nach 20 Minuten ist es 09:40. Bis zur Ankunft fehlen 5 Minuten.",
                               "Eine halbe Stunde bringt dich bis 09:50. Das Schiff legt 5 Minuten früher an."]),
                .init(ort: "Luzern",
                      frage: "Entensteg ab 09:45\nFahrzeit bis Luzern 20 Minuten\nWann legst du in Luzern an?",
                      antworten: ["10:00", "10:20", "10:05"], richtig: 2,
                      tipp: "Wie viele der 20 Minuten brauchst du bis 10:00?",
                      erklärung: "Von 09:45 bis 10:00 vergehen 15 Minuten. Mit den übrigen 5 Minuten kommst du auf 10:05.",
                      fehler: ["Bis 10:00 vergehen nur 15 Minuten. Fahre in Gedanken noch 5 Minuten weiter.",
                               "Du startest schon eine Viertelstunde vor 10:00. Zähle diese Minuten mit.", ""])
            ]
        case (.zug, 4):
            return [
                .init(ort: "Wolkenau",
                      frage: "Von Wolkenau nach Fuchshalt\nDachs 10:10 bis 10:48\nFuchs 10:18 bis 10:43\nHase 10:25 bis 10:45\nDu kannst jeden Zug nehmen. Welcher bringt dich am frühesten nach Fuchshalt?",
                      antworten: ["Dachs", "Hase", "Fuchs"], richtig: 2,
                      tipp: "Lies in jeder Zeile die zweite Zeit.",
                      erklärung: "Vergleiche die Ankünfte. Der Fuchs ist um 10:43 da, der Hase um 10:45 und der Dachs um 10:48.",
                      fehler: ["Der Dachs fährt zuerst los. Vergleiche seine Ankunft um 10:48 mit den anderen.",
                               "Der Hase fährt nur 20 Minuten. Ein anderer Zug kommt aber 2 Minuten früher an.", ""]),
                .init(ort: "Fuchshalt",
                      frage: "Ankunft in Fuchshalt 10:43\nWeiter nach Luzern um 10:46, 10:50 oder 11:00\nFür den Gleiswechsel brauchst du 5 Minuten. Welchen Zug erreichst du zuerst?",
                      antworten: ["10:46", "10:50", "11:00"], richtig: 1,
                      tipp: "Rechne aus, wann du auf dem neuen Perron bist.",
                      erklärung: "Um 10:48 bist du am Gleis. Der erste Zug danach fährt um 10:50.",
                      fehler: ["Bis 10:46 hast du erst 3 Minuten. Der Gleiswechsel dauert 5 Minuten.", "",
                               "Um 11:00 könntest du mitfahren. Schau, welche Abfahrt schon kurz nach 10:48 liegt."]),
                .init(ort: "Luzern",
                      frage: "Wolkenau ab 10:18\nFuchshalt an 10:43, ab 10:50\nLuzern an 11:17\nWie lange dauert die ganze Reise mit Umsteigen?",
                      antworten: ["59 Minuten", "52 Minuten", "60 Minuten"], richtig: 0,
                      tipp: "Vergleiche die Ankunft mit genau einer Stunde nach der ersten Abfahrt.",
                      erklärung: "Eine Stunde nach 10:18 wäre es 11:18. Du kommst eine Minute früher an. Die Reise dauert 59 Minuten.",
                      fehler: ["", "52 Minuten sitzt du im Zug. Zähle die 7 Minuten in Fuchshalt dazu.",
                               "60 Minuten nach dem Start wäre es 11:18. Lies die Ankunftsminute nochmals."])
            ]
        case (.schiff, 4):
            return [
                .init(ort: "Muschelbucht",
                      frage: "Von Muschelbucht zum Entensteg\nWelle 12:24 bis 12:52\nWind 12:18 bis 12:50\nWolke 12:10 bis 12:45\nWelches Schiff ist am kürzesten unterwegs?",
                      antworten: ["Welle", "Wolke", "Wind"], richtig: 0,
                      tipp: "Ziehe in jeder Zeile die Startminute von der Ankunftsminute ab.",
                      erklärung: "Die Welle braucht 28 Minuten, der Wind 32 und die Wolke 35. Die kürzeste Fahrt dauert 28 Minuten.",
                      fehler: ["", "Die Wolke legt zuerst an. Sie ist von 12:10 bis 12:45 aber 35 Minuten unterwegs.",
                               "Der Wind braucht 32 Minuten. Vergleiche das mit der Fahrt ab 12:24."]),
                .init(ort: "Entensteg",
                      frage: "Ankunft am Entensteg 12:52\nWeiter nach Luzern um 12:55, 13:00 oder 13:12\nZum anderen Steg gehst du 6 Minuten. Welches Schiff erreichst du zuerst?",
                      antworten: ["13:12", "12:55", "13:00"], richtig: 2,
                      tipp: "Zähle ab der Ankunft 6 Minuten vorwärts.",
                      erklärung: "Um 12:58 bist du am anderen Steg. Schon 2 Minuten später legt das Schiff um 13:00 ab.",
                      fehler: ["Bis 13:12 müsstest du 14 Minuten am neuen Steg warten. Es geht auch früher.",
                               "Bis 12:55 bleiben nur 3 Minuten. Du brauchst doppelt so lange.", ""]),
                .init(ort: "Luzern",
                      frage: "Muschelbucht ab 12:24\nEntensteg an 12:52, ab 13:00\nLuzern an 13:30\nWie viele Minuten bist du insgesamt unterwegs, auch an Land?",
                      antworten: ["58 Minuten", "66 Minuten", "60 Minuten"], richtig: 1,
                      tipp: "Denke dir eine volle Stunde ab 12:24. Was fehlt dann noch?",
                      erklärung: "Um 13:24 ist eine Stunde vorbei. Bis 13:30 kommen 6 Minuten dazu. Insgesamt sind es 66 Minuten.",
                      fehler: ["58 Minuten bist du auf dem Wasser. Zähle auch die 8 Minuten am Entensteg mit.", "",
                               "Nach 60 Minuten ist es 13:24. Rechne noch bis 13:30 weiter."])
            ]
        case (.zug, 5):
            return [
                .init(ort: "Wolkenau",
                      frage: "Wolkenau ab 14:48\nFuchshalt an 15:14\nDer Zug startet 12 Minuten zu spät. Unterwegs holt er 3 Minuten auf. Wann kommt er in Fuchshalt an?",
                      antworten: ["15:14", "15:23", "15:26"], richtig: 1,
                      tipp: "Wie viele Minuten Verspätung bleiben am Ende?",
                      erklärung: "Von 12 Minuten Verspätung bleiben nach dem Aufholen noch 9. Zähle 9 Minuten zu 15:14. Du kommst um 15:23 an.",
                      fehler: ["15:14 ist die geplante Ankunft. Der Zug holt nur einen Teil der Verspätung auf.", "",
                               "15:26 ergibt sich mit allen 12 Minuten. Ziehe die aufgeholten 3 Minuten ab."]),
                .init(ort: "Fuchshalt",
                      frage: "Tatsächliche Ankunft 15:23\nZüge nach Luzern ab 15:18 alle 12 Minuten\nDu brauchst 8 Minuten zum Umsteigen. Welchen Zug erreichst du zuerst?",
                      antworten: ["15:42", "15:30", "15:54"], richtig: 0,
                      tipp: "Berechne zuerst, wann du bereit bist. Zähle dann ab 15:18 in Zwölferschritten.",
                      erklärung: "Ab 15:31 kannst du weiterfahren. Auf 15:18 folgen 15:30 und 15:42. Du nimmst den Zug um 15:42.",
                      fehler: ["", "Bis 15:30 bleiben nur 7 Minuten zum Umsteigen. Eine Minute fehlt.",
                               "15:54 ist möglich. Prüfe noch die Abfahrt 12 Minuten davor."]),
                .init(ort: "Luzern",
                      frage: "Geplant ab Fuchshalt 15:30\nTatsächlich ab Fuchshalt 15:42\nBeide Züge brauchen 24 Minuten bis Luzern. Wie viel später als geplant kommst du in Luzern an?",
                      antworten: ["9 Minuten", "24 Minuten", "12 Minuten"], richtig: 2,
                      tipp: "Bei gleicher Fahrzeit bleibt der Abstand zwischen den Zügen gleich.",
                      erklärung: "Geplant war die Ankunft um 15:54. Jetzt ist es 16:06. Die 6 Minuten bis 16:00 und die 6 danach ergeben 12 Minuten.",
                      fehler: ["9 Minuten Verspätung hattest du in Fuchshalt. Vergleiche jetzt die beiden Anschlüsse.",
                               "24 Minuten dauert die Fahrt für beide Züge. Gesucht ist der Abstand zwischen ihnen.", ""])
            ]
        case (.schiff, 5):
            return [
                .init(ort: "Muschelbucht",
                      frage: "Muschelbucht ab 13:39\nEntensteg an 14:07\nDas Schiff legt 8 Minuten später ab. Die Überfahrt dauert 3 Minuten weniger als geplant. Wann legt es am Entensteg an?",
                      antworten: ["14:07", "14:15", "14:12"], richtig: 2,
                      tipp: "Die kürzere Fahrt gleicht einen Teil des späten Starts aus.",
                      erklärung: "8 Minuten später los und 3 Minuten weniger unterwegs ergibt 5 Minuten Verspätung. Aus 14:07 wird 14:12.",
                      fehler: ["14:07 steht im Plan. Die kürzere Fahrt spart nur 3 der fehlenden 8 Minuten.",
                               "14:15 wäre die Ankunft bei gleich langer Fahrt. Rechne 3 Minuten zurück.", ""]),
                .init(ort: "Entensteg",
                      frage: "Tatsächliche Ankunft 14:12\nSchiffe nach Luzern ab 14:09 alle 10 Minuten\nBis du am neuen Steg bereit bist, vergehen 8 Minuten. Wann kannst du frühestens ablegen?",
                      antworten: ["14:19", "14:29", "14:20"], richtig: 1,
                      tipp: "Suche im Zehnertakt die erste Fahrt, für die der Stegwechsel reicht.",
                      erklärung: "Um 14:20 bist du bereit. Die Schiffe fahren um 14:09, 14:19, 14:29 und so weiter. Du erreichst die Fahrt um 14:29.",
                      fehler: ["Um 14:19 bist du erst 7 Minuten unterwegs. Du brauchst noch eine Minute.", "",
                               "Um 14:20 bist du am Steg. Die Abfahrten zählen ab 14:09 in Zehnerschritten."]),
                .init(ort: "Luzern",
                      frage: "Entensteg ab 14:29\nFahrzeit bis Luzern 25 Minuten\nFussweg zum Puppentheater 7 Minuten\nDer Vorhang öffnet sich um 15:05. Wie viel Zeit bleibt dir nach dem Fussweg?",
                      antworten: ["4 Minuten", "11 Minuten", "7 Minuten"], richtig: 0,
                      tipp: "Bestimme zuerst die Ankunft am Steg, dann die Ankunft beim Theater.",
                      erklärung: "Das Schiff legt um 14:54 an. Nach 7 Minuten zu Fuss bist du um 15:01 beim Theater. Bis 15:05 bleiben 4 Minuten.",
                      fehler: ["", "11 Minuten bleiben ab dem Steg. Davon brauchst du 7 Minuten zum Gehen.",
                               "7 Minuten dauert der Weg. Suche die Wartezeit, wenn du schon beim Theater bist."])
            ]
        case (.zug, 6):
            return [
                .init(ort: "Wolkenau",
                      frage: "Wolkenau bis Fuchshalt 24 Minuten\nUmsteigen 8 Minuten\nFuchshalt ab 16:27, Luzern an 16:58\nWann darf dein erster Zug spätestens losfahren, damit du den Anschluss erreichst? Genau 8 Minuten reichen.",
                      antworten: ["15:55", "16:03", "16:19"], richtig: 0,
                      tipp: "Gehe von der Abfahrt in Fuchshalt zuerst um die Umsteigezeit zurück.",
                      erklärung: "Du musst bis 16:19 in Fuchshalt sein. Rechne 24 Minuten zurück. 19 Minuten führen bis 16:00 und weitere 5 bis 15:55.",
                      fehler: ["", "Ab 16:03 wärst du um 16:27 in Fuchshalt. Die 8 Minuten zum Umsteigen fehlen.",
                               "Um 16:19 musst du schon in Fuchshalt sein. Ziehe die erste Fahrzeit ab."]),
                .init(ort: "Fuchshalt",
                      frage: "Wolkenau ab 15:50\nFuchshalt an 16:14, weiter um 16:27\nZum Umsteigen brauchst du mindestens 8 Minuten. Wie viele Minuten darf der erste Zug höchstens zu spät ankommen?",
                      antworten: ["13 Minuten", "5 Minuten", "8 Minuten"], richtig: 1,
                      tipp: "Welcher Teil des Aufenthalts ist für den Gleiswechsel nötig?",
                      erklärung: "Zwischen 16:14 und 16:27 liegen 13 Minuten. 8 davon brauchst du zum Umsteigen. Die übrigen 5 Minuten sind deine Reserve.",
                      fehler: ["13 Minuten dauert der ganze Aufenthalt. Davon brauchst du noch Zeit für den Gleiswechsel.", "",
                               "8 Minuten dauert der Gleiswechsel selbst. Ziehe sie vom ganzen Aufenthalt ab."]),
                .init(ort: "Luzern",
                      frage: "Du vergleichst zwei Wege bis zum Brunnen in Luzern.\nBlitz ab Fuchshalt 16:27, an 16:58, Fussweg 12 Minuten\nPfeil ab Fuchshalt 16:32, an 16:55, Fussweg 20 Minuten\nMit welchem Zug bist du früher am Brunnen und um wie viel?",
                      antworten: ["Pfeil um 3 Minuten", "Blitz um 8 Minuten", "Blitz um 5 Minuten"], richtig: 2,
                      tipp: "Addiere zu jeder Ankunft den passenden Fussweg.",
                      erklärung: "Mit dem Blitz erreichst du den Brunnen um 17:10, mit dem Pfeil um 17:15. Der Blitz bringt dich 5 Minuten früher ans Ziel.",
                      fehler: ["Der Pfeil erreicht den Bahnhof 3 Minuten früher. Bis zum Brunnen ist sein Fussweg länger.",
                               "Der Blitz spart 8 Minuten zu Fuss. Er kommt aber 3 Minuten später am Bahnhof an.", ""])
            ]
        case (.schiff, 6):
            return [
                .init(ort: "Muschelbucht",
                      frage: "Muschelbucht bis Entensteg 26 Minuten\nStegwechsel 9 Minuten\nEntensteg ab 15:37, Luzern an 16:10\nWann musst du in Muschelbucht spätestens ablegen? Genau 9 Minuten zum Wechseln reichen.",
                      antworten: ["15:11", "15:02", "15:28"], richtig: 1,
                      tipp: "Zähle Überfahrt und Stegwechsel zusammen. Rechne diese Zeit zurück.",
                      erklärung: "Du brauchst zuerst 26 Minuten auf dem Wasser und dann 9 Minuten an Land. Das sind 35 Minuten. 35 Minuten vor 15:37 ist es 15:02.",
                      fehler: ["Ab 15:11 würdest du um 15:37 anlegen. Rechne auch den Stegwechsel ein.", "",
                               "Um 15:28 musst du bereits am Entensteg sein. Rechne die Überfahrt zurück."]),
                .init(ort: "Entensteg",
                      frage: "Ankunft am Entensteg laut Plan 15:23\nAbfahrt nach Luzern 15:37\nDein Schiff legt 4 Minuten zu spät an. Der Stegwechsel dauert 9 Minuten. Wie viel Zeit bleibt danach bis zur Abfahrt?",
                      antworten: ["5 Minuten", "10 Minuten", "1 Minute"], richtig: 2,
                      tipp: "Beginne mit der wirklichen Ankunft und gehe dann zum nächsten Steg.",
                      erklärung: "Du legst um 15:27 an. Nach 9 Minuten bist du um 15:36 am anderen Steg. Bis zur Abfahrt bleibt eine Minute.",
                      fehler: ["5 Minuten wären es ohne Verspätung. Ziehe die 4 verlorenen Minuten ab.",
                               "10 Minuten hast du ab der Ankunft. Für den Weg brauchst du noch 9 davon.", ""]),
                .init(ort: "Luzern",
                      frage: "Zwei Schiffe bringen dich zum Seefest in Luzern. Du erreichst beide.\nSchwan ab Entensteg 15:37, an 16:10, Fussweg 8 Minuten\nReiher ab Entensteg 15:43, an 16:06, Fussweg 15 Minuten\nMit welchem Schiff bist du früher beim Fest und um wie viel?",
                      antworten: ["Schwan um 3 Minuten", "Reiher um 4 Minuten", "Schwan um 7 Minuten"], richtig: 0,
                      tipp: "Vergleiche die Zeiten erst, wenn du bei beiden Wegen den Fussweg mitgerechnet hast.",
                      erklärung: "Mit dem Schwan bist du um 16:18 beim Fest. Mit dem Reiher wird es 16:21. Der Schwan spart dir 3 Minuten.",
                      fehler: ["", "Der Reiher legt 4 Minuten früher an. Sein Fussweg dauert aber 7 Minuten länger.",
                               "Mit dem Schwan gehst du 7 Minuten weniger zu Fuss. Dafür legst du 4 Minuten später an."])
            ]
        default:
            return []
        }
    }
}
