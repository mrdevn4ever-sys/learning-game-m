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
}
