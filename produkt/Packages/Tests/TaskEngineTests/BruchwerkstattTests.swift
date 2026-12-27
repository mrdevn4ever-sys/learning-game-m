import Testing
import TaskEngine

struct BruchwerkstattTests {
    @Test func summeUndDifferenzMitGemeinsamemNenner() throws {
        let summe = try Bruchwerkstatt("1/4 + 1/3")
        #expect(summe.gleichung == "1/4 + 1/3 = 7/12")
        #expect(summe.schritte.map(\.antwort) == ["12", "3", "4", "7"])
        #expect(try Bruchwerkstatt("3/4 - 1/6").ergebnis?.text == "7/12")
        #expect(try Bruchwerkstatt("2/3 − 5/6").ergebnis?.text == "−1/6")
        #expect(try Bruchwerkstatt("-3/4 + 1/2").ergebnis?.text == "−1/4")
        #expect(try Bruchwerkstatt("1/2 - (-1/2)").ergebnis?.text == "1")
        #expect(try Bruchwerkstatt("5/8 − 5/8").ergebnis?.text == "0")
        #expect(try Bruchwerkstatt("7/4 + 2").ergebnis?.text == "15/4")
        #expect(try Bruchwerkstatt("5/6 + 7/9").schritte.first?.antwort == "18")
        #expect(try Bruchwerkstatt("1/4 + 2/4").schritte.map(\.antwort) == ["4", "3"])
    }

    @Test func malnehmenUndTeilenMitKehrwert() throws {
        #expect(try Bruchwerkstatt("2/3 × 3/4").ergebnis?.text == "1/2")
        #expect(try Bruchwerkstatt("2/3 * -1/2").ergebnis?.text == "−1/3")
        #expect(try Bruchwerkstatt("0/3 · 8/9").ergebnis?.text == "0")
        let weg = try Bruchwerkstatt("3/4 ÷ 2/6")
        #expect(weg.schritte.map(\.antwort) == ["3", "4", "9"])
        #expect(weg.gleichung == "3/4 ÷ 2/6 = 9/4")
        #expect(try Bruchwerkstatt("3/4 : -2/6").ergebnis?.text == "−9/4")
        #expect(try Bruchwerkstatt("-3/4 / -2/6").ergebnis?.text == "9/4")
        #expect(try Bruchwerkstatt("0/4 ÷ 1/5").ergebnis?.text == "0")
    }

    @Test func groessenvergleichUndKurzschreibweise() throws {
        #expect(try Bruchwerkstatt("Was ist ¼ + ⅓?").ergebnis?.text == "7/12")
        #expect(try Bruchwerkstatt("Wie viel ist 1 ⁄ 4 + 1 ∕ 3 = ?").ergebnis?.text == "7/12")
        #expect(try Bruchwerkstatt("½ × ¾").ergebnis?.text == "3/8")
        #expect(try Bruchwerkstatt("Vergleiche 1/4 und 1/3").gleichung == "1/4 < 1/3")
        #expect(try Bruchwerkstatt("− ⅓ oder − ¼?").gleichung == "−1/3 < −1/4")
        let vergleich = try Bruchwerkstatt("3/4 < 2/3")
        #expect(vergleich.ergebnis == nil)
        #expect(vergleich.gleichung == "3/4 > 2/3")
        let frage = try #require(vergleich.schritte.last)
        #expect(frage.istVergleich)
        #expect(frage.prüfe(">") == .passt)
        #expect(frage.prüfe("<") == .anders)
        #expect(frage.prüfe("5") == .ungültig)
        #expect(try Bruchwerkstatt("4/6 ? 6/9").schritte.last?.antwort == "=")
    }

    @Test func unklareDivisionErfordertEineLesart() throws {
        for text in ["1/2/3/4", "1/2/ 3/4", "1/2 /3/4", "1 / 2 / 3 / 4", "Was ist 1/2/3/4?", "½/3/4"] {
            #expect(throws: Bruchwerkstatt.Fehler.bruchstriche) { try Bruchwerkstatt(text) }
        }
        for text in ["1/2 ÷ 3/4", "1/2 / 3/4", "1/2/(3/4)", "½/¾", "1⁄2/3⁄4", "1/2 : 3/4"] {
            #expect(try Bruchwerkstatt(text).ergebnis?.text == "2/3")
        }
    }

    @Test func vergleichsauftragNieAlsRechnungBehandeln() throws {
        for zeichen in ["+", "−", "×", "÷", "/"] {
            #expect(throws: Bruchwerkstatt.Fehler.vergleich) {
                try Bruchwerkstatt("Vergleiche 2/3 " + zeichen + " 3/4")
            }
        }
        for zeichen in ["und", "oder", "?", "=", "<", ">"] {
            #expect(try Bruchwerkstatt("Vergleiche 2/3 " + zeichen + " 3/4").gleichung == "2/3 < 3/4")
        }
    }

    @Test func schrittPrueftFehlversucheUndGleichwertigeAntworten() throws {
        let beispiel = try Bruchwerkstatt("1/4 + 1/4")
        let anfang = try #require(beispiel.schritte.first)
        #expect(anfang.prüfe("  ") == .leer)
        #expect(anfang.prüfe("4/1") == .ungültig)
        #expect(anfang.prüfe("vier") == .ungültig)
        #expect(anfang.prüfe("6") == .anders)
        #expect(anfang.prüfe(" 4 ") == .passt)
        let ende = try #require(beispiel.schritte.last)
        #expect(ende.prüfe("2/4") == .kürzen)
        #expect(ende.prüfe("4/8") == .kürzen)
        #expect(ende.prüfe("1/0") == .ungültig)
        #expect(ende.prüfe("1/3") == .anders)
        #expect(ende.prüfe("½") == .passt)
        #expect(ende.prüfe("1/2 2") == .ungültig)
        #expect(ende.prüfe(String(repeating: "1", count: 100)) == .ungültig)
    }

    @Test func ungueltigeEingabenOhneStillesUmdeuten() {
        for (eingabe, grund) in [("1/2 + 1/0", Bruchwerkstatt.Fehler.nennerNull),
                                 ("0/0 + 1/2", .nennerNull), ("1/2 ÷ 0/4", .divisionDurchNull),
                                 ("1/3 : 0", .divisionDurchNull), ("1/25 + 1/2", .zuGross),
                                 ("100/4 + 1/2", .zuGross)] {
            #expect(throws: grund) { try Bruchwerkstatt(eingabe) }
        }
        for text in ["", "2 + 3", "2/3", "1/2/3", "1 1/4 + 2/3", "1½ + ⅓", "2/-3 + 1/4",
                     "1/2 + 1/3 + 1/4", "1/2++3/4", "1/2+3/4=5", "1,2 + 1/4", "a@example.invalid 1/4 + 1/3",
                     "1/2 + 1/3 privat", String(repeating: "1", count: 999)] {
            #expect(throws: Bruchwerkstatt.Fehler.schreibweise) { try Bruchwerkstatt(text) }
        }
    }

    @Test func gegenprobeUeberZahlenUndRechenarten() throws {
        // Das Kreuzprodukt prüft den exakten Wert unabhängig von der
        // verwendeten Erweiterung. Keine Dezimalnäherung im Vergleich.
        for (a, b) in [(-3, 4), (0, 3), (1, 1), (5, 8), (99, 23), (99, 1)] {
            for (c, d) in [(-7, 3), (0, 1), (1, 24), (5, 8), (99, 1)] {
                let ziel = [(a*d + c*b, b*d, "+"), (a*d - c*b, b*d, "-"),
                            (a*c, b*d, "×"), (a*d, b*c, "÷")]
                for (z, n, op) in ziel where n != 0 {
                    let rechnung = try Bruchwerkstatt("\(a)/\(b) \(op) \(c)/\(d)")
                    let ergebnis = try #require(rechnung.ergebnis)
                    #expect(ergebnis.zähler * n == z * ergebnis.nenner)
                    #expect(ergebnis.nenner > 0)
                    #expect(ergebnis.gekürzt == ergebnis)
                    #expect(try Bruchwerkstatt(rechnung.aufgabe) == rechnung)
                    for schritt in rechnung.schritte {
                        #expect(schritt.prüfe(schritt.antwort) == .passt)
                        #expect(!schritt.tipp.isEmpty && !schritt.erklärung.isEmpty)
                    }
                }
            }
        }
    }
}
