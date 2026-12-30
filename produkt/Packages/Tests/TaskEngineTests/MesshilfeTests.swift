import Testing
import TaskEngine

struct MesshilfeTests {
    typealias Eingabe = Messhilfe.Eingabe

    private func aufgabe(_ art: Messhilfe.Art, _ eins: String, _ zwei: String, morgen: Bool? = nil) throws -> Messhilfe {
        var e = Eingabe(art)
        e.eins = eins
        e.zwei = zwei
        e.morgen = morgen
        return try e.aufgabe()
    }

    private func prüfe(_ weg: Messhilfe, _ antworten: [String]) throws {
        try #require(weg.schritte.count == antworten.count)
        for (schritt, antwort) in zip(weg.schritte, antworten) {
            #expect(schritt.prüfen(antwort).passend, "\(schritt.frage) · \(antwort)")
            #expect(schritt.prüfen("  ") == .leer)
            #expect(!schritt.prüfen("Keine Zahl").passend)
            #expect(!schritt.prüfen(String(repeating: "9", count: 100)).passend)
            #expect(!schritt.tipp.isEmpty && !schritt.ansatz.isEmpty && !schritt.lösung.isEmpty)
        }
    }

    @Test func richtungAnDerKasseNichtAusDemAbstandErraten() throws {
        let daten: [(String, String, String, Messhilfe.Deutung.Wahl)] = [
            ("3.75","10","6.25",.zurück), ("10","3.75","6.25",.fehlt), ("0","0","0",.genau),
            ("2.5","2.50","0",.genau), ("0.01","0","0.01",.fehlt), ("0","0.01","0.01",.zurück)
        ]
        for (preis, bezahlt, differenz, wahl) in daten {
            let fall = try aufgabe(.wechsel, preis, bezahlt)
            let frage = try #require(fall.deutung)
            #expect(frage.auswahl == [.zurück, .fehlt, .genau])
            #expect(!fall.abschliessen(differenz, mit: nil).passend)
            #expect(fall.abschliessen("", mit: wahl) == .leer)
            for versuch in Messhilfe.Deutung.Wahl.allCases {
                #expect(fall.abschliessen(differenz, mit: versuch).passend == (versuch == wahl))
                #expect(!fall.abschliessen("3.42", mit: versuch).passend)
            }
        }
        let summe = try aufgabe(.zusammen, "3.75", "10")
        #expect(summe.deutung == nil && summe.abschliessen("13.75", mit: nil).passend)
    }

    @Test func ankunftSamtTagAuchBeimDirekteinstieg() throws {
        let aufträge: [(String, String, String, Messhilfe.Deutung.Wahl)] = [
            ("00:00","0","00:00",.heute), ("00:00","1440","00:00",.morgen),
            ("23:55","4","23:59",.heute), ("23:55","5","00:00",.morgen),
            ("23:55","6","00:01",.morgen), ("08:00","0","08:00",.heute),
            ("08:00","24 h","08:00",.morgen)
        ]
        for (start, minuten, ende, tag) in aufträge {
            let fall = try aufgabe(.ankunft, start, minuten)
            #expect(fall.deutung?.auswahl == [.heute, .morgen])
            #expect(!fall.abschliessen(ende, mit: nil).passend)
            for versuch in Messhilfe.Deutung.Wahl.allCases {
                #expect(fall.abschliessen(ende, mit: versuch).passend == (versuch == tag))
                #expect(!fall.abschliessen("12:30", mit: versuch).passend)
            }
        }
        let dauer = try aufgabe(.dauer, "23:55", "00:00", morgen: true)
        #expect(dauer.deutung == nil && dauer.abschliessen("5", mit: nil).passend)
    }

    @Test func zeitUndDatumSindGetrennt() throws {
        #expect(throws: Messhilfe.Fehler.tag) { try aufgabe(.dauer, "9.15", "9.30") }
        #expect(throws: Messhilfe.Fehler.reihenfolge) { try aufgabe(.dauer, "22:00", "00:01", morgen: false) }
        #expect(throws: Messhilfe.Fehler.zeit("Ende")) { try aufgabe(.dauer, "8 Uhr", "24:00", morgen: true) }
        for start in ["", "\u{200C}", "-1:20", "9:5", "08:60", "24.00", "1:15:00", "12,45"] {
            #expect(throws: Messhilfe.Fehler.zeit("Start")) { try aufgabe(.dauer, start, "2 Uhr", morgen: true) }
        }
        try prüfe(aufgabe(.dauer, "8 Uhr", "08:00", morgen: false), ["480", "480", "0"])
        try prüfe(aufgabe(.dauer, "8 Uhr", "08:00", morgen: true), ["480", "1'920", "24 h"])
        try prüfe(aufgabe(.dauer, "00:00", "23:59", morgen: true), ["0", "2879", "47 h 59 min"])
        let nacht = try Eingabe(.dauer).andere().aufgabe()
        try prüfe(nacht, ["1’425", "1'460", "35 min"])
        #expect(nacht.bild.contains("Bis 00:00 Uhr sind es 15 Minuten."))
        #expect(nacht.schritte[2].prüfen("75").text.contains("100 je Stunde"))
        let kurz = try aufgabe(.dauer, "08:55", "9.10", morgen: false)
        try prüfe(kurz, ["535", "550", "15 Minuten"])
        #expect(kurz.schritte[2].prüfen("55").text.contains("100 je Stunde"))
        #expect(!kurz.schritte[2].prüfen("16").text.contains("100 je Stunde"))
    }

    @Test func uhrzeitNachDauer() throws {
        try prüfe(aufgabe(.ankunft, "23:59", "1 min"), ["1439", "1'440", "1", "00:00"])
        try prüfe(aufgabe(.ankunft, "23:59", "1'440"), ["1439", "2879", "1", "23.59 Uhr"])
        try prüfe(aufgabe(.ankunft, "9.47", "1 h 15 min"), ["587", "662", "0", "11:02"])
        try prüfe(aufgabe(.ankunft, "00:00", "0"), ["0", "0", "0", "0 Uhr"])
        for dauer in ["", "-1", "1.50", "1:15", "1 h 60 min", "1h15", "24 h 1 min", "1441", "5 kg", "9999999999999999"] {
            #expect(throws: Messhilfe.Fehler.dauer) { try aufgabe(.ankunft, "8 Uhr", dauer) }
        }
        let weg = try aufgabe(.ankunft, "23.30", "30")
        #expect(!weg.schritte[2].prüfen("0").passend)
        #expect(!weg.schritte[3].prüfen("24:00").passend)
        #expect(weg.schritte[3].lösung.contains("am nächsten Tag"))
    }

    @Test func schweizerGeld() throws {
        let weg = try aufgabe(.zusammen, "3 Fr. 5 Rp.", "CHF 2,5")
        try prüfe(weg, ["305 Rp.", "250 Rappen", "555", "Fr. 5.55"])
        #expect(weg.schritte[0].prüfen("185").text.contains("60 Rappen"))
        #expect(!weg.schritte[0].prüfen("186").text.contains("60 Rappen"))
        #expect(!weg.schritte[0].prüfen("3.05").passend)
        #expect(weg.schritte[0].prüfen("CHF 3.05").text.contains("Geldbetrag stimmt"))
        #expect(!weg.schritte[0].prüfen("CHF 3.50").text.contains("Geldbetrag stimmt"))
        #expect(weg.schritte[3].prüfen("555 Rp.").text.contains("Geldbetrag stimmt"))
        #expect(!weg.schritte[3].prüfen("555 Rp.").passend)
        #expect(!weg.schritte[3].prüfen("555").passend)
        try prüfe(aufgabe(.zusammen, "99'999.99", "99’999,99"),
                  ["9'999'999", "9'999'999", "19'999'998", "199'999.98"])
        for betrag in ["", "-5", "1,001", "3 Fr. 100 Rp.", "100'000", "0.1.2", "4 Euro", "9'99", "1e4"] {
            #expect(throws: Messhilfe.Fehler.betrag("Preis")) { try aufgabe(.wechsel, betrag, "10") }
        }
    }

    @Test func gegebenOderZuWenig() throws {
        let zuViel = try aufgabe(.wechsel, "3,75", "10")
        let zuWenig = try aufgabe(.wechsel, "10", "3,75")
        let passend = try aufgabe(.wechsel, "50 Rp.", "0.50")
        try prüfe(zuViel, ["375", "1'000", "625", "6,25"])
        try prüfe(zuWenig, ["1000", "375", "625", "6 Fr. 25 Rp."])
        try prüfe(passend, ["50", "50", "0", "0"])
        #expect(zuViel.schritte[3].lösung.contains("Zurück"))
        #expect(zuWenig.schritte[3].lösung.contains("fehlen"))
        #expect(passend.schritte[3].lösung.contains("Genau bezahlt"))
    }

    @Test func jedeRichtungMitUnabhaengigenFaktoren() throws {
        let gruppen: [(Messhilfe.Art, [(Messhilfe.Einheit, Int)])] = [
            (.laenge, [(.km, 1_000_000), (.m, 1000), (.dm, 100), (.cm, 10), (.mm, 1)]),
            (.gewicht, [(.t, 1_000_000_000), (.kg, 1_000_000), (.g, 1000), (.mg, 1)]),
            (.inhalt, [(.l, 1000), (.dl, 100), (.cl, 10), (.ml, 1)])
        ]
        var paare = 0
        for (art, einheiten) in gruppen {
            for (von, a) in einheiten {
                for (nach, b) in einheiten where a != b {
                    var e = Eingabe(art)
                    e.von = von
                    e.nach = nach
                    e.eins = "1"
                    let faktor = max(a,b) / min(a,b)
                    let ziel = a > b ? String(faktor) : "0," + String(repeating: "0", count: String(faktor).count - 2) + "1"
                    try prüfe(e.aufgabe(), [String(faktor), ziel + " " + nach.rawValue])
                    let folge = try e.andere().aufgabe()
                    #expect(folge.art == art)
                    paare += 1
                }
            }
        }
        #expect(paare == 44)
    }

    @Test func gleicherWertUndAndereEinheit() throws {
        let weg = try aufgabe(.laenge, "1,25", "")
        try prüfe(weg, ["100 cm", "125 Zentimeter"])
        let schritt = weg.schritte[1]
        guard case .andereEinheit(let text) = schritt.prüfen("1.25 m") else {
            Issue.record("Gleiche Länge in anderer Einheit unerkannt")
            return
        }
        #expect(text.contains("Menge stimmt"))
        #expect(!schritt.prüfen("1.2 m").text.contains("Menge stimmt"))
        #expect(!schritt.prüfen("125 g").passend)
        #expect(!schritt.prüfen("1.25").passend)
        try prüfe(aufgabe(.inhalt, "0,025 L", ""), ["10 dl", "0,25 dl"])
        try prüfe(aufgabe(.gewicht, "0.000001", ""), ["1000 g", "0,001 g"])
    }

    @Test func gleicheZahlBeiEinerAnderenEinheitInAllenRichtungen() throws {
        var anzahl = 0
        for art in [Messhilfe.Art.laenge, .gewicht, .inhalt] {
            for von in art.einheiten {
                for nach in art.einheiten where von != nach {
                    var e = Eingabe(art)
                    e.von = von
                    e.nach = nach
                    e.eins = "2"
                    let weg = try e.aufgabe()
                    let ohne = weg.abschliessen("2", mit: nil)
                    guard case .prüfen(let text) = ohne else {
                        Issue.record("Rückfrage fehlt bei \(von) und \(nach)")
                        continue
                    }
                    #expect(text.contains("gleich geblieben"))
                    #expect(text.contains("Von \(von.name) zu \(nach.name)"))
                    #expect(!text.contains(where: { $0.isNumber }))
                    #expect(weg.schritte[1].prüfen("2,00 " + nach.rawValue) == ohne)
                    #expect(!weg.schritte[0].prüfen("1").text.contains("gleich geblieben"))
                    let andere = weg.abschliessen("2 " + von.rawValue, mit: nil)
                    #expect(!andere.passend && andere.text.contains("Menge stimmt"))
                    anzahl += 1
                }
            }
        }
        #expect(anzahl == 44)
    }

    @Test func zahlenZuAnderenEinheitenNurBeiGenauemVerhaeltnis() throws {
        let weg = try aufgabe(.laenge, "2,5 m", "")
        let schritt = try #require(weg.schritte.last)
        #expect(schritt.prüfen("250 cm").passend)
        #expect(schritt.prüfen("2.50 cm").text.contains("gleich geblieben"))
        let daneben = schritt.prüfen("249,9 cm")
        for (zahl, einheit, richtung) in [("25 cm", "Dezimeter", "kleiner"), ("2500 cm", "Millimeter", "grösser")] {
            let antwort = weg.abschliessen(zahl, mit: nil)
            guard case .prüfen(let text) = antwort else {
                Issue.record("Einheitenvergleich fehlt bei \(zahl)")
                continue
            }
            #expect(text.contains(einheit) && text.contains(richtung))
            #expect(!text.contains("250") && !text.contains("gleich geblieben"))
        }
        // Ein Millimeter neben dem Vergleichswert ist kein exaktes Verhältnis.
        for text in ["2,4", "2,6", "24,9", "25,1", "250,1", "2499,9", "2500,1", "0"] {
            #expect(schritt.prüfen(text) == daneben)
        }
        #expect(!daneben.passend && !daneben.text.contains("würde"))
        #expect(schritt.prüfen("25 dm").text.contains("Menge stimmt"))
        guard case .format = schritt.prüfen("25,01 cm") else {
            Issue.record("Bruchteile eines Millimeters müssen als Formatfehler erkennbar bleiben")
            return
        }
        let null = try aufgabe(.laenge, "0", "")
        #expect(null.abschliessen("0 cm", mit: nil).passend)
        #expect(null.abschliessen("1 cm", mit: nil) == daneben)
    }

    @Test func umkehrungUndFaktorenOhneBenannteZwischenstufe() throws {
        var e = Eingabe(.inhalt)
        e.von = .ml
        e.nach = .dl
        e.eins = "250"
        let weg = try e.aufgabe()
        #expect(weg.abschliessen("2,5 dL", mit: nil).passend)
        #expect(weg.abschliessen("25 dl", mit: nil).text.contains("Von Zentiliter zu Deziliter wird die Einheit grösser"))
        #expect(weg.abschliessen("0,25 dl", mit: nil).text.contains("Von Liter zu Deziliter wird die Einheit kleiner"))

        let gewicht = try aufgabe(.gewicht, "2,5 kg", "")
        for (zahl, richtung) in [("250 g", "zu klein"), ("25'000 g", "zu gross")] {
            let text = gewicht.abschliessen(zahl, mit: nil).text
            #expect(text.contains(richtung) && text.contains("Komma"))
            #expect(!text.contains("würde") && !text.contains(where: { $0.isNumber }))
        }
        #expect(!gewicht.abschliessen("249,999 g", mit: nil).text.contains("Komma"))
        #expect(!gewicht.abschliessen("25'000,001 g", mit: nil).text.contains("Komma"))
        var grenze = Eingabe(.gewicht)
        grenze.von = .t
        grenze.nach = .mg
        grenze.eins = "999'999 t"
        let gross = try grenze.aufgabe()
        #expect(gross.abschliessen("999'999 mg", mit: nil).text.contains("gleich geblieben"))
        #expect(gross.abschliessen("999'999'000'000'000 mg", mit: nil).passend)
        #expect(!gross.abschliessen("999'998'999'999'999 mg", mit: nil).text.contains("würde"))
    }

    @Test func grossUndKleinBeiVorsilbenNichtVertauschen() throws {
        let fälle: [(Messhilfe.Art, Messhilfe.Einheit, Messhilfe.Einheit, String, String)] = [
            (.gewicht, .g, .mg, "1000 mg", "1000 Mg"),
            (.laenge, .m, .mm, "1000 mm", "1000 Mm"),
            (.inhalt, .l, .ml, "1000 mL", "1000 ML"),
            (.inhalt, .l, .dl, "10 dL", "10 DL"),
            (.inhalt, .l, .cl, "100 cL", "100 CL")
        ]
        for (art, von, nach, erwartet, anders) in fälle {
            var e = Eingabe(art)
            e.von = von
            e.nach = nach
            e.eins = "1"
            let rechnung = try e.aufgabe()
            for schritt in rechnung.schritte {
                #expect(schritt.prüfen(erwartet).passend)
                guard case .format = schritt.prüfen(anders) else {
                    Issue.record("Mehrdeutiges Kürzel angenommen · \(anders)")
                    continue
                }
            }
            e.von = nach
            e.nach = von
            e.eins = anders
            let falsch = e
            #expect(throws: Messhilfe.Fehler.self) { try falsch.aufgabe() }
            e.eins = erwartet
            let umkehrung = try e.aufgabe()
            #expect(umkehrung.abschliessen("1 " + von.name.uppercased(), mit: nil).passend)
        }
    }

    @Test func vorbereitenImDirektenWegVeraetWederTagNochRappen() throws {
        let abend = try aufgabe(.ankunft, "22:00", "119")
        let nacht = try aufgabe(.ankunft, "22:00", "120")
        let hilfe = try #require(abend.schritte.last?.ansatz)
        #expect(nacht.schritte.last?.ansatz == hilfe)
        #expect(!hilfe.contains("1439"))
        #expect(abend.bild.dropLast() == nacht.bild.dropLast())
        #expect(abend.schritte.last?.lösung != nacht.schritte.last?.lösung)
        let geld = try aufgabe(.zusammen, "3.25", "4.55")
        let kasse = try aufgabe(.wechsel, "3.25", "4.55")
        let rappenhilfe = try #require(geld.schritte.last?.ansatz)
        #expect(kasse.schritte.last?.ansatz == rappenhilfe)
        #expect(!rappenhilfe.contains("780") && !rappenhilfe.contains("130"))
    }

    @Test func keineGesprocheneMultiplikationAmGeldbetragOderAnMitternacht() throws {
        for art in [Messhilfe.Art.zusammen, .wechsel] {
            let rechnung = try aufgabe(art, "3.25", "4.55")
            let lösung = try #require(rechnung.schritte.last?.lösung)
            let ton = Reisekarte.sprechtext(lösung, fach: .mathematik)
            #expect(!ton.contains(" mal ") && ton.contains("Franken"))
        }
        let nacht = try aufgabe(.dauer, "22:00", "03:00", morgen: true)
        let text = Reisekarte.sprechtext(nacht.bild.joined(separator: ". "), fach: .mathematik)
        #expect(!text.contains(" mal ") && text.contains("Mitternacht"))
    }

    @Test func einheitenUndGrenzen() throws {
        var e = Eingabe(.gewicht)
        e.eins = "999'999.999999999"
        e.von = .t
        e.nach = .mg
        try prüfe(e.aufgabe(), ["1'000'000'000", "999'999'999'999'999 mg"])
        e.nach = .l
        let gemischt = e
        #expect(throws: Messhilfe.Fehler.einheit) { try gemischt.aufgabe() }
        e.nach = .t
        let gleich = e
        #expect(throws: Messhilfe.Fehler.einheit) { try gleich.aufgabe() }
        for wert in ["", "1 L", "0,0001", "3.0.1", "3'", "1000000", "12'34", "-1", "1 2", "999999999999999"] {
            #expect(throws: Messhilfe.Fehler.mass("Millimetern")) { try aufgabe(.laenge, wert, "") }
        }
    }

    @Test func neueAufgabenOhneAltesErgebnis() throws {
        #expect(Messhilfe.Art.allCases.count == 7)
        for art in Messhilfe.Art.allCases {
            let e = Eingabe(art).andere()
            let a = try e.aufgabe()
            let b = try e.andere().aufgabe()
            #expect(!a.bild.isEmpty && !b.regel.isEmpty)
            #expect(a.frage != b.frage)
            #expect(a.art == b.art)
            var aktuell = e
            for _ in 0..<25 {
                let neu = aktuell.andere()
                let vorher = try aktuell.aufgabe()
                let nachher = try neu.aufgabe()
                #expect(vorher.frage != nachher.frage)
                aktuell = neu
            }
        }
    }
}
