/// Eigene Beispiele. Die Reihenfolge gehört zum Ereignis denkV1.
extension Denkgebiet {
    public var titel: String {
        switch self {
        case .menge: "Plättchen zählen"
        case .stelle: "Hunderter und Einer"
        case .gleich: "Beide Seiten gleich"
        case .bruch: "Streifen vergleichen"
        case .laut: "Laute entdecken"
        case .wasser: "Oben oder unten"
        case .schleife: "Befehle wiederholen"
        }
    }

    public var aufgaben: [Denkaufgabe] {
        switch self {
        case .menge:
            [
                Denkaufgabe(
                    "Wie viele Plättchen siehst du insgesamt?",
                    "Berühre jedes Plättchen genau einmal. Nenne dann die ganze Anzahl.",
                    ["6","7","8"], 1,
                    "Fange links an und wandere nach rechts.",
                    "Markiere zuerst fünf. Zähle von dort weiter.",
                    "Fünf und noch zwei sind sieben. Das letzte Zahlwort nennt die Anzahl aller Plättchen.",
                    ["Nach dem sechsten bleibt noch eins übrig.","Prüfe die Zahl auch nach dem Umlegen.","Es gibt keinen achten Platz."]),
                Denkaufgabe(
                    "Dieselben Plättchen liegen jetzt in einer Gruppe. Wie viele sind es zusammen?",
                    "Lege die Gruppe in Gedanken zurück in eine Reihe.",
                    ["8","6","7"], 2,
                    "Zähle eine Reihe nach der anderen.",
                    "Oben liegen vier. Zähle in der zweiten Reihe weiter.",
                    "Vier oben und drei unten ergeben sieben. Beim Umlegen kommt nichts dazu und nichts weg.",
                    ["Nur die belegten Plätze zählen.","Vergleiche die drei unten mit den vier oben.","Auch in der Gruppe sind es sieben."]),
                Denkaufgabe(
                    "Zehn Plätze, drei Lücken. Wie viele Plätze sind besetzt?",
                    "Betrachte zuerst alle Plätze und dann nur die mit einem Plättchen.",
                    ["3","7","10"], 1,
                    "Ein leerer Ring ist eine Lücke.",
                    "Zähle von zehn für jeden leeren Platz eins zurück.",
                    "Zehn weniger drei ergibt sieben besetzte Plätze.",
                    ["Drei ist die Zahl der Lücken.","Sieben besetzte und drei leere Plätze ergeben zehn.","Zehn ist die Zahl aller Plätze."])
            ]
        case .stelle:
            [
                Denkaufgabe(
                    "Lege drei Hunderter und vier Einer. Welche Zahl passt dazu?",
                    "Zeige nacheinander auf Hunderter, Zehner und Einer.",
                    ["304","34","340"], 0,
                    "Die Position jeder Ziffer zählt.",
                    "In der Mitte fehlt kein Feld. Dort stehen null Zehner.",
                    "Drei Hunderter sind 300. Dazu vier Einer ergeben 304.",
                    ["Die Null hält die Zehnerstelle frei.","34 hat drei Zehner und keine Hunderter.","340 hat vier Zehner statt vier Einer."]),
                Denkaufgabe(
                    "Zuerst vier Einer, dann drei Hunderter. Welche Zahl ist gelegt?",
                    "Sortiere das Material nach Grösse. Lass Platz für leere Stellen.",
                    ["403","34","304"], 2,
                    "Schau auf den Wert, auch wenn die Einer vorne liegen.",
                    "Denke zuerst an die Hunderter, dann an die Zehner und zuletzt an die Einer.",
                    "In der Zahl stehen erst drei Hunderter, dann null Zehner, dann vier Einer. Das ergibt 304.",
                    ["403 braucht vier Hunderter und drei Einer.","Für 34 wären drei Zehner nötig.","Die Reihenfolge beim Legen ändert die Summe nicht."]),
                Denkaufgabe(
                    "Wie schreibst du fünf Hunderter und zwei Einer?",
                    "Lies die Ziffern als Hunderter, Zehner und Einer zurück.",
                    ["52","520","502"], 2,
                    "Welches Feld bleibt leer?",
                    "Fünf Hunderter sind 500. Zwei Einer sind weniger als ein Zehner.",
                    "500 und 2 ergeben 502. An der Zehnerstelle steht eine Null.",
                    ["52 hat fünf Zehner und zwei Einer. Du brauchst fünf Hunderter.","520 hat zwei Zehner und keine Einer. Du brauchst zwei Einer.","In 502 steht die Zwei bei den Einern."])
            ]
        case .gleich:
            [
                Denkaufgabe(
                    "8 + 4 = □ + 5. Welche Zahl fehlt im Kästchen?",
                    "Probiere eine Zahl im Kästchen aus und vergleiche beide Seiten.",
                    ["12","7","17"], 1,
                    "Rechts kommt noch etwas zum Kästchen dazu.",
                    "Links steht 12. Wie viel fehlt der 5 bis zu 12?",
                    "Sieben plus fünf ist zwölf. Acht plus vier ist ebenfalls zwölf.",
                    ["Mit 12 im Kästchen ergäbe die rechte Seite 17.","Beide Seiten haben denselben Wert.","Mit 17 im Kästchen ergäbe die rechte Seite 22."]),
                Denkaufgabe(
                    "Die Waage ist im Gleichgewicht. Alle Gewichte sind gleich schwer. Links liegen zwölf Gewichte. Rechts liegen fünf und ein Beutel mit weiteren Gewichten. Der leere Beutel zählt nicht mit. Wie viele Gewichte sind im Beutel?",
                    "Nimm auf beiden Seiten gleich viel weg.",
                    ["5","12","7"], 2,
                    "Vergleiche die ganzen Waagschalen.",
                    "Nimm rechts die fünf weg und links ebenfalls fünf.",
                    "Links bleiben sieben Gewichte, rechts nur der Beutel. Im Beutel sind also sieben Gewichte.",
                    ["Zwei Fünfer ergeben nur zehn.","Zwölf und fünf wären mehr als links.","Fünf Gewichte und sieben weitere gleichen die zwölf Gewichte auf der anderen Seite aus."]),
                Denkaufgabe(
                    "6 + □ = 9 + 3. Was gehört jetzt links ins Kästchen?",
                    "Rechne beide Seiten zur Probe aus.",
                    ["12","6","3"], 1,
                    "Diesmal ist die rechte Seite vollständig.",
                    "Neun und drei sind zwölf. Ergänze links von sechs bis zwölf.",
                    "Sechs und sechs sind zwölf. Beide Seiten sind gleich viel.",
                    ["Sechs plus zwölf wäre mehr als zwölf.","Das Kästchen kann auf beiden Seiten stehen.","Sechs plus drei ergibt nur neun."])
            ]
        case .bruch:
            [
                Denkaufgabe(
                    "Zwei gleich lange Streifen. Was ist länger, ein Fünftel oder ein Drittel?",
                    "Schau erst auf die ganzen Streifen, dann auf ein Stück.",
                    ["1/5","1/3","gleich lang"], 1,
                    "Teile jeden Streifen in gleich lange Stücke.",
                    "Für fünf Stücke braucht es mehr Trennlinien als für drei.",
                    "Bei gleicher Länge ist eines von drei gleichen Stücken länger als eines von fünf.",
                    ["Bei gleich langen Streifen machen mehr gleich grosse Teile jedes Stück kürzer.","Vergleiche die Längen vom Anfang bis zur ersten Trennlinie.","Nur die ganzen Streifen sind hier gleich lang."]),
                Denkaufgabe(
                    "Was ist länger, ein Drittel von 15 cm oder ein Fünftel von 25 cm?",
                    "Rechne beide Stücke in Zentimeter um.",
                    ["gleich lang","1/3 von 15 cm","1/5 von 25 cm"], 0,
                    "Die ganzen Streifen sind diesmal verschieden lang.",
                    "Teile 15 durch drei und 25 durch fünf.",
                    "Beide Stücke sind fünf Zentimeter lang. Ein grösseres Ganzes kann den Unterschied ausgleichen.",
                    ["Die ersten Trennlinien liegen gleich weit vom Anfang entfernt.","Die Regel für gleich lange Streifen reicht hier nicht.","Die 25 cm werden auf fünf Stücke verteilt."]),
                Denkaufgabe(
                    "Was ist länger, ein Drittel von 12 cm oder ein Fünftel von 25 cm?",
                    "Zeichne beide Stücke mit einem Lineal auf Papier und vergleiche sie.",
                    ["1/5 von 25 cm","gleich lang","1/3 von 12 cm"], 0,
                    "Nur der erste Streifen wurde kürzer.",
                    "Ein Drittel von zwölf sind vier Zentimeter.",
                    "Ein Fünftel von 25 cm misst fünf Zentimeter. Das ist ein Zentimeter mehr als vier.",
                    ["Hier ist das Fünftel länger.","Das Drittel misst jetzt einen Zentimeter weniger als zuvor.","Auch die Länge des Ganzen entscheidet mit."])
            ]
        case .laut:
            [
                Denkaufgabe(
                    "Welche Buchstabengruppe steht in «Schal» für den ganzen ersten Laut?",
                    "Sprich das Wort langsam. Schiebe für jeden Laut einen Stein vor.",
                    ["S","Sch","Ch"], 1,
                    "Manchmal schreiben wir einen Laut mit mehreren Buchstaben.",
                    "Halte den ersten Laut bis kurz vor dem a aus.",
                    "Sch gehört zusammen. Erst beim a beginnt der nächste Laut.",
                    ["Nach dem S gehören hier noch zwei Buchstaben zur Gruppe.","Drei Buchstaben bilden hier einen Laut.","Ch lässt den ersten Buchstaben aus."]),
                Denkaufgabe(
                    "«Schumo» ist ein erfundenes Wort. Lies es wie ein deutsches Wort. Welche Gruppe steht für den ersten Laut?",
                    "Decke das Wort vom ersten Vokal an ab.",
                    ["Ch","S","Sch"], 2,
                    "Hier hilft kein Bild. Schau an den Anfang des Wortes.",
                    "Suche das u. Welche Buchstaben stehen davor?",
                    "Vor dem u steht Sch. Die drei Buchstaben stehen zusammen für den ersten Laut.",
                    ["Vor dem ch steht noch ein Buchstabe.","Das S gehört hier mit den zwei folgenden Buchstaben zusammen.","Die Gruppe bleibt auch vor einem anderen Vokal zusammen."]),
                Denkaufgabe(
                    "Welche Buchstabengruppe steht am Ende von «Fisch» für einen einzigen Laut?",
                    "Fahre vom letzten Vokal bis zum Ende.",
                    ["sch","s","ch"], 0,
                    "Sprich Fisch langsam. Was hörst du nach dem i?",
                    "Schau auf alle Buchstaben nach dem i.",
                    "Am Ende von Fisch steht sch. Die drei kleinen Buchstaben stehen für einen Laut.",
                    ["Diese Gruppe kommt auch am Wortende vor.","Nach dem s folgen noch zwei Buchstaben.","Zum letzten Laut gehört auch das s."])
            ]
        case .wasser:
            [
                Denkaufgabe(
                    "Ein schwerer Holzklotz schwimmt. Eine leichte Glasmurmel sinkt. Welche Aussage passt dazu?",
                    "Vergleiche deine Vermutung mit der Beobachtung.",
                    ["Das schwerere Stück sinkt immer","Die Masse allein reicht nicht","Beide sinken"], 1,
                    "Frage dich, ob das schwerere Stück hier sinkt.",
                    "Der Klotz hat mehr Masse und bleibt trotzdem oben.",
                    "Die Masse allein entscheidet nicht. Es kommt auch darauf an, wie viel Wasser ein Gegenstand verdrängen kann.",
                    ["Der schwerere Klotz schwimmt.","Diese Beobachtung ist ein Gegenbeispiel.","Nur die Glasmurmel sinkt."]),
                Denkaufgabe(
                    "Im Protokoll steht «Schwere Holzplatte oben, kleine Glaskugel unten». Was blieb oben?",
                    "Trenne die Beobachtung von deiner Erklärung.",
                    ["Glaskugel","Holzplatte","beide"], 1,
                    "Suche im Protokoll das Wort «oben».",
                    "Lies direkt vor «oben» nach, welches Stück dort genannt wird.",
                    "Die Holzplatte blieb an der Oberfläche. Die Glaskugel lag unten.",
                    ["Die Glaskugel wurde unten beobachtet.","Das ist die Beobachtung zu diesem Versuch.","Die beiden Stücke liegen verschieden hoch."]),
                Denkaufgabe(
                    "Eine Kugel aus Knete sinkt. Dasselbe Stück Knete schwimmt als Boot. Was wurde verändert?",
                    "Erkläre den Unterschied mit dem Platz, den das Boot im Wasser einnimmt.",
                    ["Masse","Farbe","Form"], 2,
                    "Die Menge der Knete bleibt gleich. Was sieht jetzt anders aus?",
                    "Die Kugel ist kompakt. Das Boot ist breit und innen hohl.",
                    "Die Form ändert sich. Als Boot kann die Knete mehr Wasser verdrängen, bevor Wasser hineinläuft.",
                    ["Die Masse der Knete bleibt gleich.","Die Farbe wurde nicht verändert.","Das Boot hat eine andere Form als die Kugel."])
            ]
        case .schleife:
            [
                Denkaufgabe(
                    "Dreimal [Schritt, Drehung]. Was kommt als zweiter Befehl?",
                    "Vergleiche drei ganze Paare mit drei Schritten und danach drei Drehungen.",
                    ["Schritt","Drehung","Stopp"], 1,
                    "Alles in der Klammer gehört in eine Runde.",
                    "Beginne mit einem Schritt. Lies dann bis zum Ende der Klammer.",
                    "Auf den ersten Schritt folgt eine Drehung. Erst dann beginnt die zweite Runde.",
                    ["Drei Schritte nacheinander wären eine andere Reihenfolge.","Die Drehung beendet die erste Runde.","Nach einem einzelnen Schritt ist die Runde noch nicht fertig."]),
                Denkaufgabe(
                    "Dreimal [Schritt, Drehung]. Was kommt als dritter Befehl?",
                    "Zeige bei jedem Befehl auf seine Position im Paar.",
                    ["Drehung","Stopp","Schritt"], 2,
                    "Ein Paar umfasst genau zwei Befehle.",
                    "Nach Schritt und Drehung beginnt die Klammer wieder von vorn.",
                    "Der dritte Befehl ist der erste Schritt der zweiten Runde.",
                    ["Die nächste Drehung kommt an vierter Stelle.","Nach der ersten Runde bleiben noch zwei.","Der dritte Befehl beginnt ein neues Paar."]),
                Denkaufgabe(
                    "Zweimal [Klatschen, Stampfen]. Was kommt als zweiter Befehl?",
                    "Spiele die zwei Runden mit Händen und Füssen nach.",
                    ["Stampfen","Klatschen","Stopp"], 0,
                    "Beende zuerst das erste Paar.",
                    "Nach dem Klatschen kommt der zweite Teil der Klammer.",
                    "Klatschen, Stampfen, Klatschen, Stampfen. An zweiter Stelle steht Stampfen.",
                    ["Jede Runde beginnt mit den Händen und endet mit den Füssen.","Das zweite Klatschen kommt erst an dritter Stelle.","Für zwei Runden braucht es vier Befehle."])
            ]
        }
    }
}
