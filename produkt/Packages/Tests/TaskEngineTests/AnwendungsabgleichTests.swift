import Foundation
import Testing
import TaskEngine

/// Offener Abgleich der Prüfvorschläge in Chnobel-Gesamtanalyse, Seiten 12–17.
/// 62 Fach-/Klassen-Paare und zwei weitere Aufgaben zur Mathematik.
/// Die von Hand gewählten Textstellen erkennen u. a. vertauschte Tipps,
/// Lösungen und Anschlussfragen. Sie ersetzen keine inhaltliche Abnahme.
struct AnwendungsabgleichTests {
    private struct Fall {
        let fach: Reisefach
        let klasse: Int
        let id: String
        let auftrag, hilfe, merkmal, lösung, anschluss: String

        init(_ fach: Reisefach, _ klasse: Int, _ auftrag: String, _ hilfe: String, _ merkmal: String,
             _ lösung: String, _ anschluss: String, variante: String = "praxis") {
            self.fach = fach
            self.klasse = klasse
            id = "\(fach.rawValue)-\(klasse)-\(variante)-v1"
            self.auftrag = auftrag
            self.hilfe = hilfe
            self.merkmal = merkmal
            self.lösung = lösung
            self.anschluss = anschluss
        }

        func vorgesehen(in kanton: Reisekanton) -> Bool {
            switch fach {
            case .englisch: klasse >= (kanton == .luzern ? 3 : 5)
            case .franzoesisch: klasse >= (kanton == .bern ? 3 : 5)
            default: true
            }
        }
    }

    private var fälle: [Fall] {
        [
            Fall(.mathematik, 1, "7 rote Kreise und 5", "freie Stellen", "Zehn", "2 neben der Zehn", "8 und 6"),
            Fall(.mathematik, 1, "8 Plätze", "Fünferreihen", "Zehner", "Das gibt 15", "8 und 5", variante: "zug"),
            Fall(.deutsch, 1, "reimt sich auf Haus", "ersten Laut", "Anfang", "Hauchlaut h", "Tisch"),
            Fall(.nmg, 1, "zwei verschiedene Paare", "Körperhülle", "gemeinsam", "Ente und Frosch schwimmen", "Amsel"),
            Fall(.informatik, 1, "↑ → ↓", "drei Pfeile", "oben in der Mitte", "↑ → ↑", "zweiten Weg"),
            Fall(.musik, 1, "nach einer Pause", "Finger", "vier Zeichen", "Kurz, kurz, lang, kurz", "zwei langen Tönen"),
            Fall(.gestalten, 1, "Baum bis zum Haus", "Zacken", "ohne Farbe", "Richtungswechsel", "Dicke"),
            Fall(.technik, 1, "Falte wie ein Zelt", "Tisch berührt", "Standflächen", "zwei getrennten Kanten", "breite Zelte"),
            Fall(.sport, 1, "zwei Wege", "links oder rechts", "am Stein vorbei", "Rechts aussen", "besetzt"),
            Fall(.bne, 1, "Vier Kinder", "zuerst wartet", "mindestens einmal", "C und D", "einmal gewartet"),

            Fall(.mathematik, 2, "54 Stäbchen", "Bündel gegen zehn", "Tausch", "bleiben 45", "8 von 62"),
            Fall(.deutsch, 2, "Fundzettel", "Mützen", "Abholort", "weissem Stern", "andere Mütze"),
            Fall(.nmg, 2, "Eis verschwindet", "kleiner", "Erklärung", "Schmelzen", "kein Eis"),
            Fall(.informatik, 2, "100 Gramm", "Waage", "Werbeversprechen", "ohne Verpackung", "ohne Werbeversprechen"),
            Fall(.musik, 2, "Lautstärke", "Abstände", "gleich grosse Abstände", "Puls bleibt gleich", "leiser"),
            Fall(.gestalten, 2, "Hand mit der Schnur", "Fenster", "Ausschnitt", "Drachen", "sichtbar bleiben"),
            Fall(.technik, 2, "Umschlag", "herausrutschen", "herausfallen", "Lasche", "Umdrehen"),
            Fall(.sport, 2, "Zwei Klatscher", "beide Kinder", "beide aufhören", "zeigt B vor", "sichtbares Zeichen"),
            Fall(.bne, 2, "zwanzig Minuten", "gleichen Zeit", "beide Wünsche", "zehn Minuten singen", "länger Ruhe"),

            Fall(.mathematik, 3, "24 geteilt durch 6", "sechs Teller", "4 Teller oder Dinge", "4 Beeren pro Teller", "20 geteilt durch 5"),
            Fall(.deutsch, 3, "Biege am Brunnen rechts ab", "an der Bank", "Abzweigung", "links ab", "Rückweg"),
            Fall(.englisch, 3, "Reihenfolge", "Finger", "Wortgruppe", "a yellow book", "zwei Farben"),
            Fall(.franzoesisch, 3, "Antworte als Lou", "Voici", "vorgestellten Person", "Voici Noé", "Mia"),
            Fall(.nmg, 3, "Schatten", "Richtung", "Vermutung", "15 Uhr", "bewölkt"),
            Fall(.informatik, 3, "Schleife", "beiden Befehle", "Zähler", "Spalte 4", "Spalte 3"),
            Fall(.musik, 3, "eigenen kurzen Schluss", "drei Töne", "wiederholten Teil", "Aufstieg wieder", "Mittelteil"),
            Fall(.gestalten, 3, "vertauschten Rollen", "Linie", "verdeckt", "Kreisrand", "dritte Form"),
            Fall(.technik, 3, "unten, oben, oben, oben", "dritte Stelle", "Bindung", "unten, oben, unten, oben", "verrutschen"),
            Fall(.sport, 3, "Wechselzone", "Signal", "zwischen den beiden Linien", "offene Hand", "vor dem Rechteck"),
            Fall(.bne, 3, "Abfall und Schutz", "Druck", "Nachteil", "Dose schützt", "Schulhof"),

            Fall(.mathematik, 4, "603 minus 598", "Hunderterzahl", "Weg wähle", "minus 7 gleich 696", "1 002 minus 997"),
            Fall(.deutsch, 4, "zwei Textstellen", "Information fehlt", "vermute", "Pfütze", "Vermutungen"),
            Fall(.englisch, 4, "Bestellung", "teen", "Verwechslung", "Thirteen rolls", "30"),
            Fall(.franzoesisch, 4, "vier Äpfel", "poire", "ergibt vier", "deux pommes et deux poires", "drei Früchte"),
            Fall(.nmg, 4, "Licht allein", "Bedingungen", "Messung", "gleich viel Wasser", "mehrere Pflanzen"),
            Fall(.informatik, 4, "010, 110, 010", "vier Richtungen", "Kästchen", "010, 111, 010", "für ein X"),
            Fall(.musik, 4, "dritten Schlag", "vier", "gleicher Dauer", "Zwei kurze", "Pause"),
            Fall(.gestalten, 4, "drei Bildern", "Rand", "Reihenfolge", "Stern wieder", "rückwärts"),
            Fall(.technik, 4, "Zahnräder", "Kontaktstelle", "Drehrichtung", "gegen den Uhrzeigersinn", "drittes Rad"),
            Fall(.sport, 4, "beide Passwege", "Verbindung", "Deckung", "A zu C bleibt", "Linie zu C"),
            Fall(.bne, 4, "40 Franken", "Kosten", "Zugänglichkeit", "37 Franken", "fünf Franken"),

            Fall(.mathematik, 5, "zwei Vierteln", "ganzen Streifen", "gleiche Brüche", "20 cm sind 10 cm", "Viertel davon 6 cm"),
            Fall(.mathematik, 5, "20 Metern Zaun", "Länge und Breite", "Quadratmetern", "24 Quadratmeter", "ganzzahligen", variante: "garten"),
            Fall(.deutsch, 5, "80 Gäste", "Zitiere", "Meinung", "65 Eintritte", "Unsicherheit"),
            Fall(.englisch, 5, "station", "Via", "Brücke nicht", "to the library", "closed too"),
            Fall(.franzoesisch, 5, "Treffpunkt", "heures", "beiden Zahlen", "Mittwoch, sechs Kinder, 16 Uhr", "17 Uhr"),
            Fall(.nmg, 5, "Quartierplan", "Gründen", "Quelle", "gleichem Massstab", "Jahre"),
            Fall(.informatik, 5, "9, 10 und 11", "verschieden", "Grenzfall", "Bei 10 zeigt nur B", "über 15"),
            Fall(.musik, 5, "zwei verschiedene Zwischenteile", "ersten Ruf", "drei gleiche Rufe", "A B A C A", "A B A B A"),
            Fall(.gestalten, 5, "Schlüssel", "Entfernung", "Vordergrund", "Figur hell", "Grösse"),
            Fall(.technik, 5, "5 cm breit und 8 cm hoch", "Pfeil", "Musterrichtung", "80 Quadratzentimeter", "9 cm breit"),
            Fall(.sport, 5, "fünf Spalten", "eigene Feld", "beide Bewegungen", "Nach oben verlässt D", "benachbarte Felder"),
            Fall(.bne, 5, "400 Franken", "Franken und Punkten", "Modellwerte", "480 Franken bei 40 Punkten", "Gruppenrabatt"),

            Fall(.mathematik, 6, "1, 2, 3, 14", "sortierten Liste", "Mittelwert", "6 statt 14 sinkt er auf 3", "Spannweite"),
            Fall(.deutsch, 6, "Einwand", "Bedingung", "Aufsicht", "eine Woche", "keine zweite Person"),
            Fall(.englisch, 6, "8.35", "instead of", "Zeitunterschied", "five minutes before", "8.42"),
            Fall(.franzoesisch, 6, "17 Uhr", "à partir de", "Ort", "dix-sept heures", "fermée"),
            Fall(.nmg, 6, "31, 32 und 33", "Monat", "zeitlich", "8 Grad über", "Zeitraum"),
            Fall(.informatik, 6, "18 von 20", "antworten", "fehlende Gruppen", "90 Prozent der Befragten", "neutral"),
            Fall(.musik, 6, "Hörfassungen", "Puls", "eine Eigenschaft", "gezupft", "Tempo"),
            Fall(.gestalten, 6, "Büchertausch", "Abstand", "Blickreihenfolge", "grösserer Schrift", "ohne Farbe"),
            Fall(.technik, 6, "Flicken 12", "Mindestzahl", "Grenze", "20 Minuten", "14 nötigen"),
            Fall(.sport, 6, "zwei verschiedene Spielzüge", "gedeckten Ort", "freie Linie", "aus der Deckung", "Abschluss"),
            Fall(.bne, 6, "14 wünschen", "Mehrheit", "Benachteiligung", "vier Wochen", "Spielzeiten")
        ]
    }

    @Test func prueffallUndAnschlussfrageImPassendenLernpfad() throws {
        let raster = fälle
        #expect(Set(raster.map(\.id)).count == 64)
        for kanton in [Reisekanton.luzern, .bern] {
            for klasse in 1...6 {
                for fach in Reisefach.allCases {
                    let soll = raster.filter {
                        $0.klasse == klasse && $0.fach == fach && $0.vorgesehen(in: kanton)
                    }
                    let pfad = Lernpfad(fach: fach, stufe: klasse, kanton: kanton)
                    if soll.isEmpty {
                        #expect(pfad == nil, "\(kanton) \(fach) \(klasse)")
                        continue
                    }
                    let aufgaben = try #require(pfad?.anwendungen)
                    #expect(aufgaben.map(\.id).sorted() == soll.map(\.id).sorted())
                    for fallprobe in soll {
                        let id = fallprobe.id
                        let a = try #require(aufgaben.first { $0.id == id })
                        #expect(a.frage.contains(fallprobe.auftrag), "\(id) Auftrag")
                        #expect(a.tipp.contains(fallprobe.hilfe), "\(id) Hilfe")
                        #expect(a.prüfpunkt.contains(fallprobe.merkmal), "\(id) Selbstkontrolle")
                        #expect(a.beispiel.contains(fallprobe.lösung), "\(id) Beispiel")
                        #expect(a.weiter.contains(fallprobe.anschluss), "\(id) neue Situation")
                    }
                }
            }
        }
    }

    @Test func nachrichtenUndDeutungInBeidenFremdsprachen() throws {
        // Reihenfolgen und Zeitangaben mit dem Beispiel abgleichen. Die
        // Bestellung und der Umweg müssen zuerst vom Kind geklärt werden.
        let daten: [(Reisefach, Int, String, String)] = [
            (.englisch, 3, "red book, a blue bag and a green pen", "rotes Buch, eine blaue Tasche und ein grüner Stift"),
            (.englisch, 4, "Thirty rolls? Sorry, I meant thirteen", "Am Schluss sind es 13"),
            (.englisch, 5, "The bridge is closed", "Then follow the path to the park"),
            (.englisch, 6, "eight forty instead of eight fourteen", "eight forty from platform three"),
            (.franzoesisch, 3, "Je m’appelle Léo", "Je m’appelle Lou"),
            (.franzoesisch, 4, "seulement deux pommes", "deux pommes et deux poires"),
            (.franzoesisch, 5, "mercredi à seize heures. Nous serons six enfants", "Où est-ce qu’on se retrouve"),
            (.franzoesisch, 6, "Mardi à seize heures", "devant la bibliothèque à dix-sept heures")
        ]
        for (fach, klasse, nachricht, deutung) in daten {
            let a = try #require(Transferaufgabe.angebote(fach, stufe: klasse).first)
            let hörtext = try #require(a.hörtext)
            #expect(hörtext.contains(nachricht), "\(a.id)")
            #expect(a.beispiel.contains(deutung), "\(a.id)")
            if fach == .englisch && klasse == 4 {
                #expect(!hörtext.lowercased().contains("one three"))
            }
            if fach == .englisch && klasse == 5 {
                #expect(!hörtext.lowercased().contains("library"))
                #expect(hörtext.contains("station") && hörtext.contains("park"))
            }
        }
    }

    @Test func themaStufeQuelleUndGrenzeDerSechsUmweltaufgaben() throws {
        // Der dritte Fall stellt einen thematischen Bezug her. Eine
        // Kompetenzstufe für den Verpackungsvergleich ist hier offen.
        let nmg = "a%7C6%7C1%7C10%7C0%7C1"
        let überfachlich = "e%7C200%7C3"
        let umwelt = "e%7C200%7C4"
        let daten: [(String?, String, String, Set<String>)] = [
            ("NMG.10.1.a", "drei Rollen", "Zustimmung", [nmg, überfachlich]),
            ("NMG.10.1.c", "Lesen und Singen", "erproben sie nicht", [nmg, überfachlich]),
            (nil, "Mehrwegdose", "Umweltbilanz", [umwelt]),
            ("NMG.10.1.f", "40 Franken", "Prüfung der Wege", [nmg, überfachlich]),
            ("NMG.6.5.g", "380 Franken", "allein im Modell", ["a%7C6%7C1%7C6%7C0%7C5", umwelt]),
            ("NMG.10.1.e", "14 zu 10", "erneute Abstimmung", [nmg, überfachlich, umwelt])
        ]
        for kanton in [Reisekanton.luzern, .bern] {
            let host = kanton == .luzern ? "lu" : "be"
            for (i, erwartet) in daten.enumerated() {
                let (code, ziel, grenze, fundorte) = erwartet
                let id = "bne-\(i + 1)-praxis-v1"
                let quelle = try #require(Lehrplanbezug.für(id, kanton: kanton))
                #expect(quelle.code == code, "\(id)")
                #expect(quelle.ziel.contains(ziel) && quelle.grenze.contains(grenze), "\(id)")
                let urls = Set(fundorte.map { "https://\(host).lehrplan.ch/index.php?code=" + $0 })
                #expect(Set(quelle.quellen.map(\.url)) == urls, "\(id)")
            }
        }
    }

    @Test func beispielUndLesefassungBleibenAmRichtigenSelbstbericht() throws {
        for ort in [Reisekanton.luzern, .bern] {
            for fallprobe in fälle {
                var heft = Lernreise()
                heft.anwenden(.profil(ort, fallprobe.klasse), zeit: 1)
                let id = fallprobe.id
                let hatTon = [Reisefach.englisch, .franzoesisch, .musik].contains(fallprobe.fach)
                let notiz = Kapitelnotiz.Angabe(id: id, art: .offen, tipp: false, beispiel: true, mitgelesen: hatTon)
                let gültig = fallprobe.vorgesehen(in: ort)
                let erfolg = heft.anwenden(.kapitelfrageV1(notiz), zeit: 2)
                #expect(erfolg == gültig, "\(ort) \(id)")
                if !gültig {
                    #expect(heft.kapitelnotizen.isEmpty)
                    #expect(!heft.bericht().contains(id))
                    continue
                }
                let auszug = heft.bericht()
                #expect(auszug.contains("\(ort.rawValue) · \(fallprobe.klasse). Klasse · \(fallprobe.fach.titel) · \(id)"))
                #expect(auszug.contains("Die App hat die Arbeit und ihren Inhalt nicht bewertet."))
                #expect(auszug.contains("Selbstauskunft · «Ich möchte hier weiterüben.»"))
                #expect(auszug.contains("Auf dieser Seite geöffnet · Beispiel"))
                #expect(auszug.contains("Lesefassung") == hatTon, "\(id)")
                let bevor = heft
                if !hatTon {
                    let unmöglich = Kapitelnotiz.Angabe(id: id, art: .erklärt, tipp: false, beispiel: false, mitgelesen: true)
                    #expect(heft.anwenden(.kapitelfrageV1(unmöglich), zeit: 3) == false)
                    #expect(heft == bevor)
                }
                let fremdesJahr = fallprobe.klasse == 6 ? 5 : fallprobe.klasse + 1
                try #require(heft.anwenden(.profil(ort, fremdesJahr), zeit: 4) == true)
                #expect(heft.anwenden(.kapitelfrageV1(notiz), zeit: 5) == false)
                #expect(heft.kapitelnotizen == bevor.kapitelnotizen)
            }
        }
    }

    /// Unabhängig von den Noten im Renderer an der erzeugten Tonspur messen.
    /// Zeit in Millisekunden ab Dateianfang. Die Zahlen prüfen die eingebauten
    /// Beispiele, nicht das Gehör oder die Ausführung eines Kindes.
    private struct Tonspur {
        let werte: [Int]

        init(_ klasse: Int) throws {
            let beispiel = try #require(Musikbeispiel.beispiel(id: "musik-\(klasse)-praxis-v1"))
            let daten = [UInt8](beispiel.wav)
            try #require(daten.count > 44 && daten.count.isMultiple(of: 2))
            try #require(Array(daten[20..<28]) == [1, 0, 1, 0, 128, 62, 0, 0]) // PCM, mono, 16 kHz
            try #require(Array(daten[34..<36]) == [16, 0])
            werte = stride(from: 44, to: daten.count, by: 2).map { i in
                let wert = UInt16(daten[i]) | (UInt16(daten[i + 1]) << 8)
                return Int(Int16(bitPattern: wert))
            }
        }

        func spitze(_ ms: Int) -> Int {
            let start = ms * 16
            guard start + 480 <= werte.count else { return -1 }
            return werte[start..<(start + 480)].map { abs($0) }.max() ?? -1
        }

        // 200 ms, positive Nulldurchgänge, nur bei den einstimmigen Motiven.
        func hertz(_ ms: Int) -> Int {
            let start = ms * 16
            guard start + 3200 <= werte.count else { return -1 }
            var anzahl = 0
            for i in start..<(start + 3200) where werte[i - 1] <= 0 && werte[i] > 0 {
                anzahl += 1
            }
            return 5 * anzahl
        }
    }

    @Test func tonspurenTragenDieSechsUnterschiedlichenHoerauftraege() throws {
        let dauer = try Tonspur(1)
        let kurzLang = [70, 620, 1170, 2370].map { dauer.spitze($0) > 1000 }
        let gehalten = [390, 940, 1490, 2640].map { dauer.spitze($0) > 1000 }
        #expect(kurzLang == [true, true, true, true])
        #expect(gehalten == [false, false, true, false])
        #expect(dauer.spitze(2600) == 0)

        let laut = try Tonspur(2)
        let konstant = [80, 600, 1120, 1640].map { laut.spitze($0) }
        let steigend = [2940, 3460, 3980, 4500].map { laut.spitze($0) }
        #expect(Set(konstant).count == 1 && konstant[0] > 1000)
        #expect(steigend == steigend.sorted() && Set(steigend).count == 4)
        #expect(steigend[0] > 0 && steigend[0] < konstant[0] && steigend[3] > konstant[0])

        let rückkehr = try Tonspur(3)
        let erste = [90, 490, 890].map { rückkehr.hertz($0) }
        let zweite = [1570, 1970, 2370].map { rückkehr.hertz($0) }
        let dritte = [3050, 3450, 3850].map { rückkehr.hertz($0) }
        #expect(erste[0] > 0 && erste[0] < erste[1] && erste[1] < erste[2])
        #expect(zweite == Array(erste.reversed()) && dritte == erste)

        let lücke = try Tonspur(4)
        // Dritter Schlag in drei Takten. Der vierte kommt jedes Mal am selben Puls.
        for (anfang, soll) in [(50, [false, false]), (2900, [true, false]), (5750, [true, true])] {
            let grundpuls = [0, 570, 1710].map { lücke.spitze(anfang + $0) > 1000 }
            #expect(grundpuls == [true, true, true])
            let dritter = [1140, 1425].map { lücke.spitze(anfang + $0) > 1000 }
            #expect(dritter == soll)
        }

        let rondo = try Tonspur(5)
        let abschnitte = [50, 1450, 2850, 4250, 5650].map { start in
            [0, 340, 680].map { rondo.spitze(start + $0 + 10) }
        }
        #expect(abschnitte[0] == abschnitte[2] && abschnitte[0] == abschnitte[4])
        #expect(Set(abschnitte).count == 3)
        let ruf = [80, 420, 760].map { rondo.hertz($0) }
        #expect(ruf[0] > 0 && ruf[0] == ruf[2] && ruf[0] < ruf[1])

        let variation = try Tonspur(6)
        for (i, erwartet) in [262, 330, 392, 294, 262].enumerated() {
            let start = 50 + 440 * i
            let versetzt = start + 2850
            #expect(abs(variation.hertz(start + 60) - erwartet) <= 5)
            #expect(abs(variation.hertz(versetzt + 60) - erwartet) <= 5)
            // Ein gehaltener und ein verklingender Ton bei gleicher Tonhöhe.
            #expect(variation.spitze(start + 350) * 10 > variation.spitze(start + 20) * 9)
            #expect(variation.spitze(versetzt + 350) * 2 < variation.spitze(versetzt + 20))
        }
    }
}
