import TaskEngine
import Testing

struct AtelierEingabeTests {
    @Test func ganzeZahlenMitUndOhneGruppierung() {
        let ton = Matheatelier.serien(4)[2][0]
        for text in ["1250", "1'250", "1’250", "1 250 g", "1\u{00A0}250 Gramm",
                     "1\u{202F}250g", "1\u{2009}250", "1250.00", "1250,0 g"] {
            #expect(ton.abgleich(text) == .passt)
        }
        #expect(ton.abgleich("1'255 g") == .prüfen)
        #expect(ton.abgleich("  \n") == .leer)
        for text in ["1 25", "1  250", "1’25'0", "'1250", "1.250", "1,250", "1'250,01",
                     "12\t50", "1\n250", "1250 kg", "1250 mg", "1250 g g", "1250 Franken",
                     "1e3", "1250 + 0", "1234567", "1'000'000", "１２５０", "g"] {
            #expect(ton.abgleich(text) == .format)
        }
    }

    @Test func geldInFrankenOderRappen() {
        let geld = Matheatelier.Format.hundertstel("Franken")
        for text in ["3 Fr. 50 Rp.", "Fr. 3.50", "3.5", "3,50 Franken", "CHF 3.50",
                     "3.50 CHF", "3 Franken 50 Rappen", "350 Rp.", "350 Rappen", "3Fr.50Rp."] {
            #expect(geld.lesen(text) == 350)
        }
        #expect(geld.lesen("3 Fr. 5 Rp.") == 305)
        #expect(geld.lesen("3,5 Fr.") == 350)
        #expect(geld.lesen("3 Fr. 05 Rp.") == 305)
        #expect(geld.lesen("Fr. 1’250.05") == 125005)
        #expect(geld.lesen("999'999 Fr. 99 Rp.") == 99999999)
        #expect(geld.lesen("3") == 300)
        #expect(geld.lesen("3 Rp.") == 3)
        let heft = Matheatelier.serien(3)[0][0]
        #expect(heft.abgleich("3 Fr. 65 Rp.") == .passt)
        #expect(heft.abgleich("365 Rp.") == .passt)
        #expect(heft.abgleich("365 Fr.") == .prüfen)
    }

    @Test func geldOhneRundungUndOhneVermischteEinheiten() {
        let geld = Matheatelier.Format.hundertstel("Franken")
        for text in ["Fr.", "Rp.", "3 Fr. Rp.", "3.00 Fr. 50 Rp.", "3 Fr. 100 Rp.",
                     "3 Fr. 050 Rp.", "3 Fr. 50", "3.50 Rp.", "Fr. 3 Fr.", "CHF 3 Rp.",
                     "Fr. 3.50 EUR", "3,50 m", "Fr. 3,005", "3,5.0", "3 50", "3’50",
                     "3, 5", "3 Fr. −5 Rp.", "3 Fr. 50 Rp. 4 Rp.", "3 Rappen 50 Franken"] {
            #expect(geld.lesen(text) == nil)
        }
    }

    @Test func einheitenPassenNurZumAuftrag() {
        let band = Matheatelier.serien(5)[1][0]
        #expect(band.abgleich("1,70 m") == .passt)
        #expect(band.abgleich("1.7 Meter") == .passt)
        #expect(band.abgleich("1,70 cm") == .format)
        #expect(band.abgleich("1.70 Fr.") == .format)
        #expect(band.abgleich("170 cm") == .format)
        #expect(Matheatelier.serien(2)[1][0].abgleich("10cm") == .passt)
        #expect(Matheatelier.serien(2)[1][0].abgleich("10 m") == .format)
        #expect(Matheatelier.serien(1)[0][0].abgleich("2 Stühle") == .passt)
        #expect(Matheatelier.serien(1)[0][0].abgleich("2 Steine") == .format)
        #expect(Matheatelier.serien(6)[0][5].abgleich("1'050 m") == .passt)
        #expect(Matheatelier.serien(6)[1][0].abgleich("8 %") == .format)
        #expect(Matheatelier.serien(6)[2][0].abgleich("10%") == .passt)
        #expect(Matheatelier.serien(6)[2][0].abgleich("10 Prozent") == .passt)
    }

    @Test func zahlenblattBehaeltFuehrendeNullenUndDieWertgrenze() {
        let masse = Matheatelier.serien(4)[2][0]
        let band = Matheatelier.serien(5)[1][0]
        for i in 0...11 {
            let nullen = String(repeating: "0", count: i)
            #expect(masse.abgleich(nullen + "1250") == .passt)
        }
        for i in 0...14 {
            let nullen = String(repeating: "0", count: i)
            #expect(band.abgleich(nullen + "1,700000000") == .passt)
        }
        for unklar in ["0000000000000001", "001000000", "0000'001", "0'01'000", "0 00001"] {
            #expect(masse.abgleich(unklar) == .format)
            #expect(band.abgleich(unklar + ",70") == .format)
        }
        #expect(Matheatelier.Format.hundertstel("Franken").lesen("0000001.00") == nil)
    }

    @Test func massblattBehaeltEndnullenAberRundetNicht() {
        let band = Matheatelier.serien(5)[1][0]
        for n in 0...8 {
            let nullen = String(repeating: "0", count: n)
            #expect(band.abgleich("1,7" + nullen) == .passt)
            #expect(band.abgleich("1.7" + nullen + " m") == .passt)
            #expect(band.abgleich("1,8" + nullen) == .prüfen)
        }
        for fehler in ["1,701", "1,700000001", "1,7000000000", "1,70 0", "1,7000 cm", "1.70.0"] {
            #expect(band.abgleich(fehler) == .format)
        }
        #expect(Matheatelier.Format.hundertstel("Franken").lesen("1,7000") == nil)
        #expect(Matheatelier.Format.zahl("g").lesen("1,000") == nil)
    }

    @Test func uhrzeitBleibtVonDauerUndDezimalzahlGetrennt() {
        let uhr = Matheatelier.Format.uhrzeit
        for text in ["8:05", "08.05", "8.05 Uhr", "08:05 Uhr", "8:05\u{00A0}Uhr"] {
            #expect(uhr.lesen(text) == 485)
        }
        #expect(uhr.lesen("8 Uhr") == 480)
        #expect(uhr.lesen("0 Uhr") == 0)
        #expect(uhr.lesen("23:59 Uhr") == 1439)
        for text in ["", "Uhr", "8", "08,05 Uhr", "8.5 Uhr", "08:60 Uhr", "24 Uhr",
                     "8: 05", "8:05 min", "8:05 Uhr Uhr", "8.05 m", "8.05.00"] {
            #expect(uhr.lesen(text) == nil)
        }
    }

    @Test func nurDieDreiZusaetzeDerSechstenKlasseHabenHinweise() {
        for klasse in 1...5 {
            for reihe in Matheatelier.serien(klasse) {
                #expect(reihe.allSatisfy { $0.zusatzHinweis == nil })
            }
        }
        let reihen = Matheatelier.serien(6)
        for (index, wort) in ["3. Zyklus", "Median", "Prozent"].enumerated() {
            #expect(reihen[index].allSatisfy { $0.zusatzHinweis?.contains(wort) == true })
            #expect(reihen[index].allSatisfy { $0.zusatzHinweis?.contains("Freiwillig") == true })
        }
    }
}
