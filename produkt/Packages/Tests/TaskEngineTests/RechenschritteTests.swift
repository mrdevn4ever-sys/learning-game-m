import Foundation
import Testing
@testable import TaskEngine

struct RechenschritteTests {
    @Test func punktVorStrichUndKlammernMitEchterVergleichsstelle() throws {
        let r = try #require(Rechenschritte("2 + 3 × 4"))
        #expect(r.anzahl == 2)
        #expect(r.prüfen("14") == true && r.prüfen("20") == false)
        #expect(r.prüfen("14 =") == nil)
        #expect(r.passend("2 + 3").isEmpty)
        #expect(r.passend("4 × 3").isEmpty)
        #expect(r.passend("2 + 3 × 4").isEmpty)
        let teil = try #require(r.passend("3 * 4").first)
        #expect(teil.probe == "□ ÷ 4 = 3")
        #expect(teil.prüfen("12") == true && teil.prüfen("7") == false)
        #expect(teil.prüfen("1 2") == nil)
        #expect(r.ersetzen(teil, durch: "7") == nil)
        #expect(r.ersetzen(teil, durch: "12 +") == nil)
        let danach = try #require(r.ersetzen(teil, durch: "12,0"))
        #expect(danach.aufgabe == "2 + 12")
        #expect(danach.ersetzen(teil, durch: "12") == nil)
        let schluss = try #require(danach.teile.first)
        let fertig = try #require(danach.ersetzen(schluss, durch: "14"))
        #expect(fertig.fertig && fertig.teile.isEmpty && fertig.ergebnis == "14")
        let klammer = try #require(Rechenschritte("(2 + 3) × 4"))
        #expect(klammer.prüfen("14") == false && klammer.prüfen("20") == true)
        #expect(klammer.passend("3 × 4").isEmpty)
        #expect(klammer.beispiel == ["2 + 3 = 5", "5 × 4 = 20"])
        #expect(r.aufgabe == "2 + 3 × 4")
    }

    @Test func beideKlammerwegeUndDoppelteTermeBleibenGetrennt() throws {
        let r = try #require(Rechenschritte("(1,25 + 2.75) × (9 - 6)"))
        #expect(r.teile.map(\.aufgabe) == ["1,25 + 2,75", "9 − 6"])
        let links = try #require(r.passend("1.25+2,750").first)
        let rechts = try #require(r.passend("9−6").first)
        let a = try #require(r.ersetzen(links, durch: "4"))
        let b = try #require(r.ersetzen(rechts, durch: "3"))
        #expect(a.aufgabe == "4 × (9 − 6)")
        #expect(b.aufgabe == "(1,25 + 2,75) × 3")
        #expect(a.ersetzen(rechts, durch: "3") == b.ersetzen(links, durch: "4"))
        #expect(a.ergebnis == "12" && b.ergebnis == "12")
        let d = try #require(Rechenschritte("(1 + 2) × (1 + 2)"))
        let paar = d.passend("1+2")
        try #require(paar.count == 2)
        #expect(paar[0].id != paar[1].id)
        #expect(d.ersetzen(paar[0], durch: "3")?.aufgabe == "3 × (1 + 2)")
        #expect(d.ersetzen(paar[1], durch: "3")?.aufgabe == "(1 + 2) × 3")
    }

    @Test func genaueDezimalwerteVorzeichenUndSchweizerZahlengruppen() throws {
        let vorgaben = [
            ("0.1 + 0.2", "0,3"), ("0,30000 − 0,2", "0,1"),
            ("1’000 - 5 : 2", "997,5"), ("1\u{202F}000 : 8 + 0,5", "125,5"),
            ("3 400 + 999'999", "1'003'399"), ("(-2) · (−4,5)", "9"),
            ("7 - 10 - 3", "−6"), ("12 ÷ 3 * 2", "8"), ("12 : (3 × 2)", "2"),
            ("0.001 × 0.001", "0,000001"), ("1 ÷ 64", "0,015625"),
            ("0,02 : 0.0002", "100"), ("-0 + 0", "0"),
            ("12 x (-0.25) + 3,125", "0,125"),
            ("999'999 × 999'999", "999'998'000'001"),
            ("999'999.999999 : 0,000001", "999'999'999'999"),
            ("((((1+2)×3)+4)−5) × 2", "16")
        ]
        for (auftrag, richtig) in vorgaben {
            let r = try #require(Rechenschritte(auftrag), "\(auftrag)")
            #expect(r.ergebnis == richtig)
            #expect(r.prüfen(richtig) == true)
            #expect(r.prüfen(richtig.replacingOccurrences(of: ",", with: ".")) == true)
            #expect(r.prüfen(richtig + "?") == nil)
            #expect(r.prüfen(richtig == "0" ? "1" : "0") == false)
            #expect(r.beispiel.count == r.anzahl)
            let neu = try #require(r.übung)
            #expect(neu.ergebnis != richtig && neu.aufgabe != r.aufgabe)
            #expect(neu.prüfen(neu.ergebnis) == true)
        }
    }

    @Test func unleserlichMehrdeutigOderNichtExaktBleibtOffen() throws {
        let unklar = ["", " ", "2", "5 +", ")4 + 7(", "(2)(3)", "2(3+4)", "2**3", "1÷-2",
                     "3---2", "4, + 3", "2,0.1-1", "2.0.1+2", "1/2/3/4", "1/2+1/2",
                     "1 23 + 4", "2''000 + 1", "1'000000 + 1", "1,0 00 + 3", "1'200'000 + 5",
                     "2-2=0", "1e3 + 5", "2 Fr. + 3 Fr.", "1\u{200b}+2", "1\n+2", "2+٣",
                     "2+😀", "1\t000 + 1", "1+2+3+4+5+6+7+8+9+10", "(((((1 + 1)))))",
                     "0.0000001 + 1", "999999 × 999999 × 999999", "1 : 3 × 3", "2 : (4-4)",
                     "0.000001 × 0.000001", String(repeating: "1", count: 10_000) + "+1"]
        for text in unklar { #expect(Rechenschritte(text) == nil, "\(text.prefix(30))") }
        #expect(throws: Rechenschritte.Fehler.null) { try Rechenschritte.lesen("2 ÷ (4−4)") }
        #expect(throws: Rechenschritte.Fehler.bruch) { try Rechenschritte.lesen("1/2/3/4") }
        #expect(throws: Rechenschritte.Fehler.genauigkeit) { try Rechenschritte.lesen("9 : 7") }
        #expect(throws: Rechenschritte.Fehler.zuGross) { try Rechenschritte.lesen("999999 × 999999 × 2") }
        let r = try #require(Rechenschritte("1 : 8"))
        for text in ["", "0,1250001", "0125.0.0", "0 125", "+ 0.125", "0.125.", "1:8", "0,125 kg",
                     " 0,125\n", "0\u{2060}.125", "0,125 = 0,125", "0,1250000", "0000000000000,125"] {
            #expect(r.prüfen(text) == nil, "\(text)")
        }
        #expect(r.prüfen("0,13") == false)
        #expect(r.prüfen(" +0,125000 ") == true)
        #expect(r.rückmeldung("-0.125").contains("Vorzeichen"))
        #expect(r.rückmeldung("1,25").contains("Kommas"))
    }

    @Test func alleTeilwegeBehaltenDenselbenWertUndEnden() throws {
        func fortsetzen(_ r: Rechenschritte, _ ziel: String) throws {
            try #require(r.prüfen(ziel) == true)
            if r.fertig {
                #expect(r.teile.isEmpty)
                return
            }
            try #require(!r.teile.isEmpty)
            for teil in r.teile {
                let neu = try #require(r.ersetzen(teil, durch: teil.ergebnis))
                try #require(neu.anzahl + 1 == r.anzahl)
                #expect(!teil.tipp.isEmpty && !teil.probe.isEmpty)
                #expect(teil.prüfen("") == nil)
                try fortsetzen(neu, ziel)
            }
        }
        for (rechnung, ziel) in [
            ("(2 + 3) × (9 − 1) − (4 × 3 + 2) : (9 − 2)", "38"),
            ("(8 − 9) × (6 − 1) + 7 : (2 × 2)", "−3,25"),
            ("0 × (8 + 2) − (0 × 0)", "0"),
            ("1 + 2 + 3 + 4 + 5 + 6 + 7 + 8 + 9", "45")
        ] {
            let r = try #require(Rechenschritte(rechnung))
            try fortsetzen(r, ziel)
        }
    }

    @Test func ganzeSeiteIstNichtImmerDieFehlendeZahl() throws {
        let w = Rechenwaage.einstieg
        #expect(w.aufgabe == "8 + 4 = □ + 5")
        #expect(w.ansage.contains("Lücke") && w.ansage.contains("gleich"))
        let versuch = try #require(w.prüfen("12"))
        #expect(!versuch.stimmt && versuch.links == 12 && versuch.rechts == 17)
        #expect(versuch.eingesetzt == "8 + 4 ≠ 12 + 5")
        #expect(versuch.meldung.contains("ganzen Seite") && !versuch.meldung.contains("7"))
        #expect(!w.blick.contains("12") && !w.schritt.contains("7"))
        #expect(w.schritt.contains("12") && w.beispiel.contains("12 − 5 = 7"))
        #expect(w.prüfen("7")?.eingesetzt == "8 + 4 = 7 + 5")
        #expect(w.prüfen("7")?.stimmt == true)
        #expect(w.prüfen("6")?.meldung.contains("zu klein") == true)
        #expect(w.prüfen("8")?.meldung.contains("zu gross") == true)
    }

    @Test func waageUnterscheidetWegnehmenUndAnfangswert() throws {
        let a = try #require(Rechenwaage("15-?=6+2"))
        let b = try #require(Rechenwaage("6+2=_−7"))
        #expect(a.prüfen("7")?.stimmt == true && b.prüfen("15")?.stimmt == true)
        #expect(a.prüfen("9")?.meldung.contains("zu viel weg") == true)
        #expect(a.prüfen("5")?.meldung.contains("zu wenig weg") == true)
        #expect(a.prüfen("16")?.links == -1)
        #expect(b.prüfen("10")?.meldung.contains("zu klein") == true)
        #expect(b.prüfen("16")?.meldung.contains("zu gross") == true)
        #expect(a.beispiel.contains("15 − 8 = 7"))
        #expect(b.beispiel.contains("8 + 7 = 15"))
        #expect(Rechenwaage("0 = 9 - ?")?.prüfen("9")?.stimmt == true)
        #expect(Rechenwaage("11 = 11 + ?")?.prüfen("0")?.stimmt == true)
        #expect(Rechenwaage("□ = 4 - 4")?.prüfen("0")?.stimmt == true)
        for zahl in ["2006", "2’006", "2 006", "2'006"] {
            #expect(Rechenwaage("998 + 999 = ? - 9")?.prüfen(zahl)?.stimmt == true)
        }
    }

    @Test func waageAkzeptiertNurEineVollstaendigeAufgabe() {
        for roh in ["", "?", "?=?", "8 = ?", "=2+3", "2+3=", "1=2=3", "4+ = 8", "4++?=8", "4+-?=8",
                    "4+??=8", "4 + _ = 8 - _", "? + ? = 5", "1 2 + ? = 14", "4 * ? = 8", "3 + 2 = 5",
                    "1−3 = □", "3 = ? + 6", "12 = 2 − ?", "1000 + ? = 123", "123+456=?+78", "4.5+?=8",
                    "3+?=7 kg", "Hilfe! 3 + ? = 7", "3+?=7@", "３+?=７", String(repeating: " ", count: 96) + "4+?=8"] {
            #expect(Rechenwaage(roh) == nil, "\(roh)")
        }
        for roh in ["", "07.0", "-7", "+7", "７", "0 7", "7?", "3+4", "00007", "7 kg", "7@"] {
            #expect(Rechenwaage.einstieg.prüfen(roh) == nil, "\(roh)")
        }
        #expect(Rechenwaage.einstieg.prüfen(" 007 ")?.stimmt == true)
    }

    @Test func waageZweiRichtungenUndJedeStelleImZwanzigerfeld() throws {
        for a in 0...20 {
            for b in 0...(20 - a) {
                let summe = a + b
                for (term, ziel, fehlt) in [("? + \(a)", summe, b), ("\(b) + ?", summe, a),
                                             ("\(summe) − ?", a, b), ("? − \(b)", a, summe)] {
                    for form in ["\(ziel) = \(term)", "\(term) = \(ziel)"] {
                        let w = try #require(Rechenwaage(form))
                        let probe = try #require(w.prüfen(String(fehlt)))
                        #expect(probe.links == ziel && probe.rechts == ziel && probe.stimmt)
                        #expect(w.prüfen(String(fehlt + 1))?.stimmt == false)
                        let anders = w.nächste
                        #expect(anders.aufgabe != w.aufgabe && anders.prüfen(String(fehlt))?.stimmt == false)
                        #expect(anders.aufgabe.filter { $0 == "□" }.count == 1)
                    }
                }
            }
        }
    }

    @Test func seitenwechselHatWiederEineEindeutigeLoesung() throws {
        for form in ["8 + 4 = ? + 5", "□ = 8 − 7", "5 − □ = 3", "12 = □ − 8", "4 + □ = 19",
                     "9 + 977 = □ + 978", "999+999=?-9"] {
            var w = try #require(Rechenwaage(form))
            for _ in 0..<4 {
                let neu = w.nächste
                let links = try #require(w.aufgabe.split(separator: "=").first)
                let rechts = try #require(neu.aufgabe.split(separator: "=").last)
                #expect(links.contains("□") == rechts.contains("□"))
                let möglich = (0...1001).filter { neu.prüfen(String($0))?.stimmt == true }
                #expect(möglich.count == 1)
                if let z = möglich.first { #expect(w.prüfen(String(z))?.stimmt == false) }
                w = neu
            }
        }
    }

    @Test func frageUndHausblattVerwechselnKeineAltenAntwortenMitLuecken() throws {
        for kanton in Reisekanton.allCases {
            let suche = Lernsuche(kanton: kanton, stufe: 2)
            let vorher = try #require(suche.auskunft("Dauert eine Reise zum Mars genau sieben Monate?").faden)
            let ergebnis = suche.auskunft("8 + 4 = ? + 5", nach: vorher)
            #expect(ergebnis.waage == .einstieg)
            #expect(suche.auskunft("? + 7 = 7").waage?.prüfen("0")?.stimmt == true)
            #expect(ergebnis.faden == nil && !ergebnis.fortsetzung && ergebnis.stellen.isEmpty)
            #expect(suche.auskunft("15-?=6+2").waage?.prüfen("7")?.stimmt == true)
            #expect(suche.auskunft("Hilfe! 8+4 = ?+5").waage == nil)
            #expect(suche.auskunft("8+4 = ?+5 @").antwort == .persönlich)
            #expect(suche.auskunft("123+456=?+78").antwort == .persönlich)
            #expect(suche.auskunft("8 plus 4").waage == nil)
            var blatt = Hausblatt(kanton: kanton, klasse: 2)
            blatt.auftrag = "8 + 4 = □ + 5"
            #expect(blatt.hinweis == nil && Rechenwaage(blatt.auftrag) == .einstieg)
            #expect(Lernsuche.Hausfund(blatt, in: suche) == nil)
        }
    }
}
