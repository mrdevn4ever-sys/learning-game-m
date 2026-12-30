extension Antwortspur {
    /// Vor der Berechnung sind Zahlbereich und Abweichung vom Auftragswert
    /// zu prüfen. Die Eingabe wird für keine andere Aufgabe verwendet.
    static func zahl(_ id: String, _ n: Int) -> String? {
        guard (0...9999).contains(n), let v = vorgaben[id], v.art == .zahl,
              let soll = v.passend.first.flatMap({ Int($0) }), n != soll else { return nil }
        switch id {
        case "mathematik-1-paare-zusatz":
            return "Du ergänzt \(n). Dann hast du 5 + \(n) = \(5 + n) Billette. Lege für jedes der 6 Kinder eines hin. Geht das genau auf?"
        case "ma-1-doppelt":
            return "Starte zur Probe bei Stock \(n). Rechne 4 Stockwerke dazu. Du landest bei \(n + 4). Wie kommst du beim Zurückfahren genau zur 10?"
        case "mathematik-2-zehner-zusatz":
            if n < 8 { return "Die 8 neuen Birnen allein sind schon mehr als \(n). Zähle zuerst die vollen Kisten, dann die losen und die neuen Birnen." }
            return "Nimm von deinen \(n) Birnen die 8 neuen weg. Du erhältst \(n - 8). Passt das zu 4 vollen Zehnerkisten und 6 losen Birnen?"
        case "ma-2-doppelt":
            if n < 8 { return "Schon die erste Hälfte hat mehr Fähnchen als \(n). Male 8 Fähnchen und hänge noch einmal gleich viele an." }
            return "Rechne mit deiner Zahl. \(n) − 8 = \(n - 8). So viele Fähnchen hätte die zweite Hälfte. Passt das zu den 8 Fähnchen der ersten Hälfte?"
        case "mathematik-2-spiegel-zusatz":
            if n <= 2 { return "Dein Weg ist \(n) Kästchen lang. Damit kommst du höchstens bis zur Linie. Wie weit geht es auf der anderen Seite weiter?" }
            return "Dein Weg ist \(n) Kästchen lang. Bis zur Linie brauchst du 2. Für die andere Seite gilt dann \(n) − 2 = \(n - 2). Prüfe, ob der Weg auf beiden Seiten gleich lang ist."
        case "ma-3-reihen":
            return "Deine Zahl der Träger ist \(n). Zusammen hätten die Träger \(n) × 9 = \(n * 9) Plätze. Vergleiche mit 63 Töpfen. Brauchst du mehr oder weniger Träger?"
        case "ma-3-summe":
            return "Rechne in Rappen zurück. Zopf und Rückgeld zusammen wären 435 + \(n) = \(435 + n) Rappen. Wie muss sich \(n) ändern, damit es genau 500 werden?"
        case "mathematik-3-raster-zusatz":
            return "Im Juni sind es 3 × 4 Bücher. Mit deinem Unterschied wären es im Mai 12 + \(n) = \(12 + n) Bücher. Vergleiche mit den 7 Kästchen für Mai."
        case "mathematik-4-schaetzen-zusatz":
            if n % 100 != 0 { return "Bei \(n) sind die letzten beiden Stellen nicht beide null. Kann das die Summe von zwei ganzen Hunderterzahlen sein? Runde jede Tribüne für sich." }
            if n < 1300 { return "Deine Summe ist \(n). Schon die Nordtribüne allein ergibt gerundet 13 Hunderter. Welche Hunderter kommen für die Südtribüne dazu?" }
            return "Nord ergibt gerundet 13 Hunderter. Von deiner Summe \(n) bleiben für Süd \(n - 1300). Ist das der nächste Hunderter bei 1654?"
        case "ma-4-reihen":
            if n % 6 != 0 { return "Mit \(n) Abzeichen klappt die Probe nicht. Die Zahl lässt sich nicht gleichmässig auf die 6 Tiere aufteilen. Zeichne für jedes Tier alle 5 Ränder." }
            return "Verteile deine \(n) Abzeichen gleichmässig auf 6 Tiere. Das ergibt pro Tier \(n / 6). Vergleiche mit der Zahl der möglichen Ränder."
        case "ma-5-teilen":
            if n % 7 != 0 { return "Bilde 7 gleich grosse Gruppen mit den Landschaftsfotos. Die Zahl \(n) lässt sich nicht ohne Rest durch 7 teilen. Teile zuerst alle 63 Fotos in 9 gleiche Gruppen." }
            return "Wenn 7 Gruppen zusammen \(n) Fotos hätten, wären es pro Gruppe \(n / 7). Alle 9 Gruppen hätten dann \(n / 7 * 9) Fotos. Passt das zu 63?"
        case "ma-5-umfang":
            if n < 35 { return "Mit \(n) cm kommst du noch nicht um eine lange und eine kurze Seite. Zeichne den Rand und gehe alle vier Seiten entlang." }
            return "Von \(n) cm verbrauchst du für die ersten zwei Seiten 23 cm und 12 cm. Es bleiben \(n - 35) cm. Passt das genau zu den beiden anderen Seiten?"
        case "ma-5-reihen":
            return "Mit deinem letzten Spiel käme das Team auf 21 + 14 + \(n) = \(35 + n) Punkte. Vergleiche diese Summe mit drei Spielen zu je 18 Punkten."
        case "mathematik-5-komma-zusatz":
            if n < 7 { return "Mit \(n) min erreichst du von 10.53 Uhr aus noch nicht einmal 11 Uhr. Wie viele Minuten fehlen bis zur vollen Stunde und wie viele kommen danach dazu?" }
            if n >= 60 { return "Mit \(n) min ab 10.53 Uhr kommst du mindestens bis 11.53 Uhr. Vergleiche mit dem Ende um 11.34 Uhr. Teile die Probe bei 11 Uhr auf." }
            return "Von 10.53 Uhr bis 11 Uhr sind es 7 min. Von deinen \(n) min bleiben danach \(n - 7) min. Reicht das genau bis 11.34 Uhr?"
        case "ma-6-mittelwert":
            let längen = [14, 6 + 5, 18, 9, 8]
            let kürzer = längen.filter { $0 < n }.count
            let länger = längen.filter { $0 > n }.count
            let links = kürzer == 1 ? "1 Weg ist kürzer" : "\(kürzer) Wege sind kürzer"
            let rechts = länger == 1 ? "1 Weg ist länger" : "\(länger) Wege sind länger"
            return "Vergleiche nach der Verlängerung mit \(n) km. \(links). \(rechts). Welcher Wert hat genau zwei Wege auf jeder Seite?"
        case "mathematik-6-plaene-zusatz":
            return "Ein Achtel ist ein 12 m langer und 1 m breiter Streifen. Mit deiner freien Fläche und dem Sand ergibt sich \(n) + 3 × 12 = \(n + 36) m². Passt das zum ganzen Platz?"
        case "ma-6-reihen":
            return "Für Blau erhältst du 416 + \(n) = \(416 + n) Marken. Vergleiche mit 386 + 627 bei Rot. Wie muss sich die Zahl der kleinen blauen Marken ändern?"
        case "ma-6-preise":
            if n > 200 { return "Du gibst \(n) Franken Rückgeld an. Das ist mehr als die Klasse bezahlt. Ermittle zuerst den Preis der 14 Eintritte und ergänze bis 200." }
            return "Bei Fr. \(n) Rückgeld kosten 14 Eintritte zusammen Fr. \(200 - n). Prüfe den Preis mit der ersten Angabe. Teile 65 durch 5 und nimm das Ergebnis 14-mal."
        case "deutsch-1-silben-v1":
            if n == 0 { return "Bei \(n) bleibt es still. Sprich «Lo» und klatsche dazu. Sprich das ganze Wort langsam weiter. Wie oft klatschst du insgesamt?" }
            return "Du hast \(n) eingetragen. Klatsche zuerst bei «Lo», dann bei «ko». Sprich «motive» langsam weiter. Zähle alle Klatscher von Anfang bis Ende."
        case "deutsch-5-fakten-zusatz":
            if n == 10 { return "Die \(n) gehört zu «Ich wünsche mir». Welche Zahl steht im Satz über die Bänke, die du heute im Park zählen kannst?" }
            if n == 3 { return "Die \(n) bezeichnet den Platz der Lieblingsbank am Weg. Welcher Satz sagt, wie viele Bänke heute im Park stehen?" }
            return "Deine Zahl ist \(n). Lies nur den Satz mit «stehen». Welches Zahlwort gibt dort die Anzahl der Bänke an?"
        case "englisch-4-zahl-v1":
            if n == 6 { return "Die \(n) steht als «six» vor «cards». Lies das Zahlwort vor «stickers» bis zum Ende. Was macht die Endung «teen» mit der Zahl?" }
            if n == 60 { return "Zu \(n) passt «sixty». Vor «stickers» steht «sixteen». Welche Endung hörst du, wenn du das Wort langsam sprichst?" }
            return "Deine Zahl ist \(n). Das Wort vor «stickers» hat zwei Teile. «Six» gibt die Einer an, «teen» zeigt einen Zehner. Welche Zahl passt?"
        case "franzoesisch-5-menge-v1":
            if n == 7 { return "Zu \(n) passt «sept». Das steht allein vor den Umschlägen. Lies bei den Karten auch den Teil vor dem Bindestrich. Was kommt dazu?" }
            return "Deine Zahl ist \(n). Bei «dix-sept» steckt ein Zehner in «dix». Wie viele Einer kommen mit «sept» dazu?"
        case "nmg-2-wasser-v1":
            if n == 9 { return "Um \(n) Uhr dreht sich das Rad. Schau eine Stunde zurück. Dreht es sich da schon?" }
            if n == 7 || n == 10 { return "Um \(n) Uhr steht das Rad still. Gehe die Zeiten ab 7 Uhr der Reihe nach durch. Stoppe beim ersten Drehen." }
            return "Deine Zahl \(n) kommt bei den vier beobachteten Uhrzeiten nicht vor. Lies die Einträge ab 7 Uhr. Wann dreht sich das Rad zum ersten Mal?"
        case "nmg-3-schatten-v1":
            return "Verlängere den kurzen Schatten zur Probe um \(n) cm. Du erhältst 8 + \(n) = \(8 + n) cm. Wie kommst du genau auf die Länge des ersten Schattens?"
        case "nmg-3-zeit-v1":
            if n == 1930 { return "Das Bild von \(n) zeigt den Brunnen. Suche das Foto mit dem Kiosk. Welche Jahreszahl gehört zu diesem Foto?" }
            if n == 2020 { return "Auf dem Bild von \(n) siehst du den Baum. Gehe auf der Zeitlinie zum Foto davor. Wann wurde es aufgenommen?" }
            let jahr = String(repeating: "0", count: 4 - String(n).count) + String(n)
            return "Die Jahreszahl \(jahr) steht bei keinem der drei Bilder. Suche im Text den Kiosk. Welche Jahreszahl steht im selben Satz?"
        case "nmg-5-quellen-v1":
            return "Setze deinen Unterschied zu den 7 Obstgärten von 2015 dazu. 7 + \(n) = \(7 + n). Im Jahr 1985 waren es 12. Wie weit musst du von 7 bis 12 zählen?"
        case "nmg-5-arbeit-v1":
            return "Lege zum Rest die 9 Franken für die Ruten zurück. \(n) + 9 = \(n + 9). Vergleiche mit den 31 Franken, die die Flechterin erhält. Welcher Rest passt?"
        case "nmg-6-versuchgrenze-v1":
            return "Bei den Ahornbäumen sind es im Mittel 2 Nester pro Baum. Mit deinem Abstand gäbe es an den Linden (2 + \(n)) × 8 = \((2 + n) * 8) Nester. Welcher Abstand ergibt die gezählten 24?"
        case "nmg-6-mitreden-v1":
            if n > 4 {
                return "Deine Zahl \(n) ist grösser als die Dauer der ganzen Probe von 16 bis 20 Uhr. Zeichne einen Zeitstrahl. Welcher Teil beginnt erst um 18 Uhr?"
            }
            return "Zähle von 18 Uhr an weiter. Mit deiner Dauer endet die Probe um \(18 + n) Uhr, denn 18 + \(n) = \(18 + n). Wie viele Stunden vergehen bis 20 Uhr?"
        case "informatik-2-zeichen-v1":
            if n % 2 != 0 {
                return "Bei \(n) Feldern bleibt ein Feld allein, wenn du immer zwei zusammenfasst. Jede Welle bringt ein Paar. Male für jede Welle zwei Punkte und zähle sie."
            }
            return "Zähle für je zwei Felder eine Welle. \(n) ÷ 2 = \(n / 2). Vergleiche die Zahl der Wellen mit der Karte. Wie viele Felder schwimmt der Fisch?"
        case "informatik-3-schleife-v1":
            if n % 3 != 0 {
                return "Die Zahl \(n) lässt sich nicht ganz in Dreiergruppen aufteilen. Die Maschine zeichnet die Segel immer zu dritt. Male für jede der vier Runden eine solche Gruppe."
            }
            return "Teile die Segel in Dreiergruppen. \(n) ÷ 3 = \(n / 3). Das wäre die Zahl der Runden. Wie viele Segel brauchst du für genau vier Runden?"
        case "informatik-5-testfall-v1":
            if n == 1 {
                return "Nach Schritt \(n) steht bei beiden 3 + 2 = 5. Rechne nun für A und B getrennt weiter. Bei welchem Schritt stehen erstmals zwei verschiedene Zahlen da?"
            }
            if n == 2 {
                return "Nach Schritt \(n) steht bei A dreimal 5 und bei B die Summe aus 5 und 10. Beides ergibt 15. Vergleiche nun, was die beiden Programme davon abziehen."
            }
            return "Die Programme haben keinen Schritt mit der Nummer \(n). Beginne mit der 3 in beiden Spalten. Vergleiche die Zahlen nach jedem Befehlspaar."
        case "informatik-5-beleg-v1":
            if n < 63 {
                return "Montag und Dienstag ergeben schon 37 + 26 = 63 Ausleihen. Deine Zahl \(n) liegt darunter. Welche Angabe im Bericht kommt zu den 63 noch hinzu?"
            }
            return "Nimm Montag und Dienstag aus deiner Gesamtzahl heraus. \(n) − 63 = \(n - 63). Der Bericht nennt für die übrigen Tage 49 Ausleihen. Wie kommst du von dort zurück zur ganzen Woche?"
        case "informatik-6-ausschnitt-v1":
            if n < 27 {
                return "Die Zahl \(n) ist kleiner als die Zahl der Ja-Stimmen allein. Zeichne eine Spalte für Ja und eine für Nein. Wie viele Antworten stehen in beiden zusammen?"
            }
            return "Ziehe von deiner Gesamtzahl die 27 Ja-Stimmen ab. \(n) − 27 = \(n - 27). Für Nein müssen 18 übrig bleiben. Welche Gesamtzahl passt dazu?"
        case "informatik-6-bedingung-v1":
            if (14...21).contains(n) {
                return "Deine Zahl \(n) liegt über 13 und unter 22. Auch B lässt sie durch. Vergleiche die letzten erlaubten Zahlen von A und B. Welche lässt nur A durch?"
            }
            return "Die Zahl \(n) liegt ausserhalb der erlaubten Zahlen von A. Schreibe zuerst alle Zahlen auf, die A durchlässt. Streiche dann jede, die auch B erlaubt."
        case "bne-2-tausch-v1":
            if n < 2 {
                return "Mit deiner Zahl \(n) hätten vor der Pause nicht beide Kinder einen Rahmen. Male für jedes Kind beim Weben einen Rahmen. Was kannst du nach der Pause weitergeben?"
            }
            return "Von \(n) Rahmen bleibt vor der Pause mindestens einer frei. Danach webt nur ein Kind. Wie viele Rahmen brauchst du wirklich, damit niemand warten muss?"
        case "bne-5-zweck-v1":
            return "Für den Elternabend gibt es 7 Zusagen. Mit deiner Ergänzung wären es 7 + \(n) = \(7 + n). Welche Ergänzung führt genau zur Zahl der 12 Kinder?"
        case "bne-6-konflikt-v1":
            if n > 80 {
                return "Deine Zahl \(n) liegt über den 80 Minuten für beide Projekte zusammen. Bündle je drei Stimmen und verteile die 80 Minuten gleichmässig auf alle Bündel."
            }
            if n % 3 != 0 {
                return "Je 3 Stimmen bilden ein Paket. Die Zahl \(n) lässt sich nicht in 3 gleich grosse Pakete aus ganzen Minuten teilen. Teile zuerst 80 Minuten durch alle 8 Pakete. Wie lange dauern 3 davon?"
            }
            return "Je 3 Stimmen bilden ein Paket. Teile deine Zeit durch die 3 Druckpakete. \(n) ÷ 3 = \(n / 3). Alle 8 Pakete zusammen kämen auf \(8 * (n / 3)) Minuten. Wie verteilst du genau 80?"
        case "bne-6-quellen-zusatz":
            return "Gib zur gemeinsamen Ersparnis den Mehrverbrauch des Zulieferers dazu. \(n) + 11 = \(n + 11). Das Versandhaus spart 26 kg. Welche Zahl passt vor das Pluszeichen?"
        case "musik-1-klang-v1":
            if (1...4).contains(n) {
                return "In Feld \(n) ist ein Punkt. Da trommelt die Maus. Zeige auf jedes Feld und zähle laut. Bei welchem Feld bleibt es still?"
            }
            return "Feld \(n) gibt es im Plan der Maus nicht. Die Felder gehen von 1 bis 4. Zeige mit dem Finger auf jedes Feld. Welche Nummer hat das leere Feld?"
        case "musik-2-tempo-v1":
            if (1...5).contains(n) {
                return "Auf Schlag \(n) steht «leise». Klopfe den Plan mit. Zähle laut von 1 an und betone die Zahl, bei der «stark» steht."
            }
            return "Im Plan gibt es keinen Schlag mit der Nummer \(n). Zähle von 1 bis 5 und klopfe bei «stark» lauter. Welche Zahl sagst du dabei?"
        case "musik-2-saite-v1":
            return "Vorne und hinten hörst du je einen langen Ton. Mit deiner Zahl gäbe es insgesamt 1 + \(n) + 1 = \(n + 2) Töne. Wie viele kurze Töne passen dazwischen, damit der Ruf vier Töne hat?"
        case "musik-4-puls-v1":
            if n == 0 {
                return "Deine Zahl \(n) liegt vor dem ersten Schlag. Zeige auf Schlag 5 und warte ab dort fünf ganze Schläge. Welche Nummer hat der Schlag direkt danach?"
            }
            if n <= 5 {
                return "Auf Schlag \(n) hat die zweite Stimme noch keinen ganzen Schlag abgewartet. Beginne auf der 5 mit dem Warten. Streiche fünf ganze Schläge ab. Wo setzt du danach ein?"
            }
            return "Zähle die ganzen Warteschläge bis zu deinem Einsatz. \(n) − 5 = \(n - 5). Gesucht sind fünf ganze Warteschläge. Auf welcher Zahl geht es danach los?"
        case "musik-5-werte-v1":
            return "Drei Viertel dauern sechs Achtel. Dazu kommen zwei Achtel und deine Ergänzung. 6 + 2 + \(n) = \(8 + n). Wie viele Achtel passen in sechs Schläge, wenn du pro Schlag zwei legst?"
        case "musik-5-begriffe-v2":
            if n % 2 != 0 {
                return "Bei \(n) kurzen Schlägen bleibt beim Bilden von Paaren einer übrig. Zwei kurze Schläge dauern so lange wie ein langer. Lege für jeden der acht langen Schläge ein Paar."
            }
            return "Zwei kurze Schläge dauern so lange wie ein langer. Wie viele lange Schläge deckt deine Zahl ab? \(n) ÷ 2 = \(n / 2). Vergleiche mit den acht Schlägen im ersten Teil."
        case "musik-6-aufnahme-v2":
            if n > 3 {
                return "Du zählst \(n) Melodien. Das sind mehr als vor dem Ausfall des Horns. Die Flöten spielen alle dieselbe Melodie. Welche Melodien bleiben übrig?"
            }
            return "Prüfe deine Zahl \(n) mit einer Zeile pro Melodie. Cello und Horn teilen sich eine Zeile. Streiche nur das Horn. Wie viele Zeilen bleiben besetzt?"
        case "musik-6-tempozahl-v2":
            if n <= 1 {
                return "Deine Zahl \(n) liegt nicht nach dem Start auf Schlag 1. Beginne beide Reihen bei 1. Zähle in einer immer 4 weiter, in der anderen 6. Wo treffen sie sich wieder?"
            }
            if (n - 1) % 12 == 0 {
                return "Auf Schlag \(n) setzen beide ein. Sie treffen sich aber schon früher wieder. Schreibe die Vierer- und Sechserschritte ab Schlag 1 auf und suche die erste weitere gemeinsame Zahl."
            }
            return "Der Abstand zum Start wäre \(n) − 1 = \(n - 1). Er muss sich ganz durch 4 und durch 6 teilen lassen. Suche den kleinsten solchen Abstand über null. Welche Schlagnummer erreichst du damit?"
        case "gestalten-1-form-v1":
            return "Zu den dunklen Monden kommen die beiden hellen. Mit deiner Zahl ergibt das \(n) + 2 = \(n + 2). Male fünf Monde. Lass zwei hell. Wie viele malst du dunkel?"
        case "gestalten-3-vertiefung-schablone-v2":
            return "Lege dein Stück zweimal hin. Dann hast du \(n) + \(n) = \(n + n) Zeichen. Die Borte hat acht. Wo musst du sie teilen, damit beide Stücke gleich lang sind und gleich aussehen?"
        case "gestalten-4-sicht-v1":
            if (1...3).contains(n) {
                return "Nach Bild \(n) steigt die Feder noch weiter. Vergleiche jedes Bild mit dem nächsten. Wann ist die Feder zum ersten Mal wieder tiefer? Schau ein Bild zurück."
            }
            if n == 5 {
                return "In Bild \(n) ist die Feder schon wieder tiefer als kurz zuvor. Gehe in der Bildfolge zurück und suche das Ende des Aufstiegs."
            }
            return "Bild \(n) kommt in der Folge nicht vor. Nummeriere die fünf Bilder von 1 bis 5. Wo ist der Abstand zum Boden grösser als in beiden Nachbarbildern?"
        case "gestalten-5-tiefe-v1":
            if n == 3 || n == 7 {
                return "Im Bild ist mindestens ein Baum höher als \(n) cm. Ist der nächste Baum auf dem Bild der grösste oder der kleinste?"
            }
            return "Die Höhe \(n) cm kommt im Bild nicht vor. Zeichne für jede der drei Bildhöhen einen Strich. Welcher Strich gehört zum nächsten Baum?"
        case "gestalten-5-vertiefung-film-v1":
            if n <= 6 || n >= 22 {
                return "Marke \(n) liegt nicht zwischen Start und Ziel. Zeichne vier gleich grosse Sprünge von Marke 6 bis Marke 22. Auf welcher Marke endet der erste?"
            }
            return "Von Marke 6 bis Marke \(n) beträgt der Sprung \(n - 6). Mit vier solchen Sprüngen wärst du bei Marke \(6 + 4 * (n - 6)). Wie musst du den Sprung ändern, um bei 22 zu landen?"
        case "gestalten-6-vertiefung-plakate-v1":
            return "Ohne Kreis gab es 11 Treffer. Mit \(n) mehr wären es \(11 + n). Vergleiche das mit den 17 Treffern auf dem Plakat mit Kreis. Wie gross ist der Unterschied?"
        case "gestalten-6-perspektive-v2":
            return "Lege den Anfang bei 2 cm an. Mit deiner Länge von \(n) cm läge das Ende bei \(2 + n) cm. Bei welcher Länge liegt es genau auf dem Strich bei 8 cm?"
        case "technik-2-plan-v1":
            if n < 6 {
                return "Du hast für die Breite \(n) eingetragen. Das ist schmaler als das Foto. Lege zuerst die 6 Kästchen für das Foto. Was fehlt links und rechts?"
            }
            if n == 7 {
                return "Bei \(n) Kästchen bleibt neben dem Foto nur ein Kästchen frei. Lege es links hin. Was brauchst du rechts?"
            }
            return "Bei einer Breite von \(n) Kästchen bleiben \(n - 6) Kästchen frei. Zeichne das Foto und lass an jeder Seite genau ein Kästchen Platz. Wie breit ist das zusammen?"
        case "technik-3-weben-v1":
            if n == 0 || n > 7 {
                return "Platz \(n) gibt es in der Reihe nicht. Schreibe die Zahlen 1 bis 7 unter die Wörter. Wo steht erstmals das gleiche Wort wie gleich davor?"
            }
            if n == 1 {
                return "Platz \(n) stimmt schon. Beginne dort mit «unten». Zeige bei jedem neuen Wort abwechselnd nach oben und unten. Wann passt das Wort zum ersten Mal nicht?"
            }
            if n == 7 {
                return "Auf Platz \(n) steht «oben». Das passt dort nicht zum Plan. Prüfe auch die Plätze davor. Wo fehlt der Wechsel zum ersten Mal?"
            }
            return "An Platz \(n) steht ein anderes Wort als an Platz \(n - 1). Der Wechsel klappt hier. Gehe weiter, bis sich zum ersten Mal ein Wort direkt wiederholt."
        case "technik-3-messen-v2":
            if n < 6 {
                return "Bei \(n) cm reicht der Stoff nicht einmal für die beiden Falten. Zeichne zuerst die fertigen 23 cm ein. Was muss oben und unten noch dazukommen?"
            }
            return "Von \(n) cm bleiben nach dem Umlegen oben und unten noch \(n - 4 - 2) cm. Wie lang muss der Stoff am Anfang sein, damit am Ende 23 cm bleiben?"
        case "technik-3-modell-v2":
            return "Die linke und die rechte Hälfte sind gleich lang. Deine Probe ergibt \(n) plus \(n), also \(n + n) Kästchen. Welche zwei gleichen Teile passen in die Lücke mit 16 Kästchen?"
        case "technik-4-vergleich-v1":
            return "Bei \(n) cm beträgt der Unterschied noch \(abs(7 - n)) cm. Lege beide übereinander. Bei welcher Breite decken sich ihre Ränder?"
        case "technik-5-vertiefung-stoff-v1":
            return "Ein Teil bedeckt 8 mal 5 Quadratzentimeter. Bei deiner Anzahl \(n) wären es \(40 * n) Quadratzentimeter. Vergleiche mit 24 mal 15. Wie oft passt ein ganzes Teil in die Fläche?"
        case "technik-5-vertiefung-gummi-v1":
            return "Die schmalen Räder rollen 74 cm weit. Mit \(n) cm mehr käme das Modell auf \(74 + n) cm. Wie viel musst du zu 74 cm dazuzählen, um genau 91 cm zu erreichen?"
        case "technik-6-test-v1":
            if n % 10 != 0 {
                return "Die kleinste Breite ist 8 cm plus je 1 cm links und rechts. \(n) Quadratzentimeter lassen sich so nicht in ganze Reihen aufteilen. Wie viele Reihen brauchst du mit dem Rand oben und unten?"
            }
            return "Bei 10 cm Breite hätte ein Flicken mit \(n) Quadratzentimetern eine Höhe von \(n / 10) cm. Vergleiche diese Höhe mit dem Loch und dem nötigen Rand oben und unten."
        case "technik-6-vertiefung-wechsel-v1":
            if n == 0 || n > 5 {
                return "Deine Anzahl \(n) passt nicht in die Reihe. Das erste Rad zählt schon mit, und insgesamt sind es fünf. Zeichne für jedes Rad einen Pfeil und wechsle die Richtung jedes Mal."
            }
            return "Prüfe deine Anzahl \(n) mit zwei Paaren und einem letzten Rad. In jedem Paar dreht sich genau ein Rad wie das erste. In welche Richtung dreht sich das übrige Rad?"
        case "sport-1-punkte-v2":
            if n > 3 {
                return "Deine Zahl ist \(n). Lege auf jeden Punkt genau einen Stern. Bleiben Sterne übrig? Zähle nur die Sterne auf den Punkten."
            }
            return "Deine Zahl ist \(n). Lege zuerst einen Stern auf den Punkt im Feld. Lege dann auf jeden Punkt am Rand einen Stern. Wie viele brauchst du zusammen?"
        case "sport-2-muster-v1":
            if n == 0 || n > 6 {
                return "Stelle \(n) gibt es im Plan nicht. Tippe von rechts nach links auf die sechs Wörter. Zähle bei 1 los. Wann kommt der erste Schritt?"
            }
            if n <= 2 {
                return "An Stelle \(n) auf dem Rückweg steht eine Pause. Lies von rechts weiter und zähle auch die Pausen mit. Wann kommt der erste Schritt?"
            }
            return "Schon vor Stelle \(n) kommt ein Schritt. Beginne ganz rechts. Zähle jedes Wort mit und halte beim ersten Schritt sofort an."
        case "sport-3-staffel-v2":
            if n == 2 {
                return "Fahne \(n) hat Streifen, steht aber am Tor. Schau nur auf die Fahnen bei der Uhr. Welche davon hat Streifen?"
            }
            if n == 3 {
                return "Fahne \(n) steht bei der Uhr und hat Punkte. Bleib bei der Uhr. Welche Fahne hat das gesuchte Muster?"
            }
            return "Fahne \(n) steht nicht im Plan. Suche zuerst die beiden Fahnen an der Uhr. Lies die Nummer der gestreiften Fahne ab."
        case "sport-3-bogen-v2":
            if n == 1 {
                return "Bahn \(n) ist gesperrt. Vergleiche die beiden freien Bahnen. Wo berührt der Ball genau einmal den Boden?"
            }
            if n == 2 {
                return "Bahn \(n) ist frei. Der Ball berührt dort zweimal den Boden. Suche eine freie Bahn mit genau einem Bodenkontakt."
            }
            return "Bahn \(n) gibt es im Spielplan nicht. Streiche die gesperrte Bahn. Zähle bei jeder übrigen Bahn die Bodenkontakte."
        case "sport-4-vertiefung-freilauf-v1":
            if n == 1 || n == 3 {
                return "Auf dem Weg zu Feld \(n) steht eine Abwehrfigur. Zeichne die drei Wege und markiere beide Abwehrfiguren. Welche Linie bleibt frei?"
            }
            return "Zu Feld \(n) führt im Plan keine Linie. Zeichne nur die drei angegebenen Wege. Streiche beide Wege mit einer Abwehrfigur. Welches Ziel bleibt übrig?"
        case "sport-4-choreo-v1":
            if n <= 4 {
                return "Deine Zahl \(n) liegt am Anfang des Grusses oder davor. Beginne den Gruss auf Schlag 4 und zähle drei ganze Schläge. Welcher kommt danach?"
            }
            return "Zähle von Schlag 4 bis direkt vor Schlag \(n). Du kommst auf \(n - 4). Wie musst du den Beginn des gemeinsamen Teils verschieben, damit der Gruss genau drei Schläge dauert?"
        case "sport-4-zeit-v1":
            return "An der Brücke zeigt die Uhr 27 Sekunden. Zähle \(n) dazu. Du landest bei \(27 + n) Sekunden. Wie lange muss die Uhr ab der Brücke laufen, bis sie 51 Sekunden zeigt?"
        case "sport-5-rhythmus-v2":
            if n < 11 || n > 15 {
                return "Schlag \(n) liegt ausserhalb der dritten Gruppe. Markiere die Schläge 11 bis 15. Welcher Schlag ist der vierte in dieser Gruppe?"
            }
            return "Schlag \(n) steht in der dritten Gruppe an Platz \(n - 10). Lege fünf Punkte für diese Gruppe. Markiere den vierten und lies seine Nummer in der ganzen Folge ab."
        case "sport-6-teilung-v2":
            if n < 5 {
                return "Mit deiner Passzahl \(n) hätten höchstens \(n + 1) von 6 Figuren den Ball gehabt. Die Startfigur zählt mit. Wie oft musst du den Ball noch an eine neue Figur weitergeben?"
            }
            return "Bei \(n) Pässen bekommt mindestens eine Figur den Ball erneut. Gehe im Kreis nur in eine Richtung. Wie viele Pässe brauchst du bis zur letzten neuen Figur?"
        case "sport-6-vergleich-v1":
            if n > 3 {
                return "Du hast \(n) Punkte eingetragen. Es gibt nur drei Fänge und pro Fang höchstens einen Punkt. Prüfe bei jedem Fang, ob beide Füsse im Feld oder auf der Linie sind."
            }
            if n == 3 {
                return "Für \(n) Punkte müssten alle drei Fänge zählen. Beim zweiten Fang ist ein Fuss draussen. Welche Fänge erfüllen die Regel?"
            }
            return "Prüfe deine Punktzahl \(n). Zeichne für jeden Fang zwei Füsse. Male auch die Linie als Teil des Feldes an. Bei welchen Fängen sind beide Füsse in der bemalten Fläche?"
        case "sport-6-vertiefung-folge-v1":
            if n == 0 { return "Schlag \(n) gehört nicht zum Plan. Zähle erst die sechs Schläge des ersten Standbilds und dann die fünf für den Wechsel." }
            if n <= 6 {
                return "Auf Schlag \(n) hat die Bewegung noch nicht begonnen. Zähle ab Schlag 7 fünf ganze Schläge für den Wechsel der Hände. Welcher Schlag folgt direkt darauf?"
            }
            return "Zähle die Schläge nach dem ersten Standbild bis direkt vor Schlag \(n). Du kommst auf \(n - 7). Vergleiche mit den fünf Schlägen für die Bewegung. Wann sind sie gerade vorbei?"
        default: return nil
        }
    }
}
