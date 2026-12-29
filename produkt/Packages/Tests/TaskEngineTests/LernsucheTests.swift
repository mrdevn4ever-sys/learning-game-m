import Testing
import TaskEngine

struct LernsucheTests {
    private static let suche = Lernsuche(kanton: .luzern, stufe: 5)

    private func hits(_ ergebnis: Lernsuche.Ergebnis) -> [Lernsuche.Treffer] {
        switch ergebnis {
        case .gefunden(let fund): [fund]
        case .nachfragen(let fund): fund
        default: []
        }
    }

    @Test func alleAktivenTitelMitHerkunftUndOhneArchivfassungen() {
        for kanton in Reisekanton.allCases {
            let suche = Lernsuche(kanton: kanton, stufe: 6)
            for stufe in 1...6 {
                for fach in kanton.fächer(stufe: stufe) {
                    for seite in Lernmaterial.fachthemen(fach: fach, stufe: stufe, kanton: kanton) {
                        let treffer = hits(suche.frage(seite.titel))
                        let gefunden = treffer.contains { $0.lektion == seite && $0.quelle.contains(seite.id) && !$0.ziel.isEmpty }
                        #expect(gefunden, "\(seite.id) · \(seite.titel)")
                    }
                }
            }
        }
        let neu = hits(Self.suche.frage("Was lässt sich aus einem Topf lernen?"))
        #expect(neu.map(\.lektion.id) == ["nmg-4-vergleich-v2"])
        #expect(Lernsuche(kanton: .bern, stufe: 0).frage("Schatten") == .unbekannt)
    }

    @Test func fragenMitMehrerenLesartenUndBegruendungen() throws {
        let suche = Self.suche
        guard case .nachfragen(let varianten) = suche.frage("Was bedeutet teilen?") else {
            Issue.record("Drei Bedeutungen erwartet")
            return
        }
        #expect(varianten.map(\.lektion.fach) == [.mathematik, .bne, .informatik])
        #expect(hits(suche.frage("ein Bild teilen")).first?.art == .bildTeilen)
        #expect(hits(suche.frage("fair verteilen")).first?.lektion.fach == .bne)
        let schatten = try #require(hits(suche.frage("Warum entsteht ein Schatten?")).first)
        #expect(schatten.art == .begründung)
        #expect(schatten.erklärung == schatten.lektion.wissen)
        #expect(schatten.lektion.id == "nmg-3-schatten-v1")
        for frage in ["Warum ist ein Viertel kleiner als ein Drittel, obwohl vier grösser ist als drei?",
                      "Warum ist ein Viertel grösser als ein Drittel?", "1/4 < 1/3", "¼ oder ⅓?"] {
            let brot = try #require(hits(suche.frage(frage)).first, "\(frage)")
            #expect(brot.art == .bruchvergleich)
            #expect(brot.erklärung.contains("gleich grossen Broten ist ein Viertel kleiner"))
        }
    }

    @Test func geradeAlsEigenschaftUndAlsZeitangabe() {
        for frage in ["Was ist eine gerade Linie?", "gerade Linien", "Ist die Linie gerade?", "Was ist eine Gerade?"] {
            let fund = hits(Self.suche.frage(frage)).first
            #expect(fund?.lektion.id == "gestalten-1-linie-v1", "\(frage)")
        }
        for frage in ["Ist 6 eine gerade Zahl?", "Was sind gerade Zahlen?", "gerade Strecken"] {
            #expect(Self.suche.frage(frage) != .zeitabhängig, "\(frage)")
        }
        for frage in ["Wie ist das Wetter gerade?", "Was passiert gerade?", "Fährt die Linie gerade heute?",
                      "Wie spät ist es gerade?", "Regnet es gerade?"] {
            #expect(Self.suche.frage(frage) == .zeitabhängig, "\(frage)")
        }
    }

    @Test func bruchvergleichIstKeineBruchrechnung() {
        for frage in ["1/4 + 1/3", "1/4−1/3", "1/4 / 1/3", "1/4 × 1/3", "1/4:1/3", "¼ + ⅓",
                      "Was ist ¼ mal ⅓?", "ein Viertel plus ein Drittel", "Viertel - Drittel",
                      "1/4 + 1/3 = ?", "1/4 < 1/3 + 1/4", "1/4 < 1/3 < 1/4",
                      "1 1/4 > 1/3", "11/4 > 1/3", "1/43 < 1/3", "drei Viertel oder ein Drittel?"] {
            #expect(Self.suche.frage(frage) == .unbekannt, "\(frage)")
        }
        for frage in ["1 / 4 < 1 / 3", "Ist ⅓ grösser als ¼?", "Was ist kleiner, 1/4 oder ein Drittel?",
                      "Ist 1/4 gleich 1/3?", "1⁄3 > 1⁄4"] {
            #expect(hits(Self.suche.frage(frage)).first?.art == .bruchvergleich, "\(frage)")
        }
    }

    @Test func wortschatzUndKanton() {
        let lu = Lernsuche(kanton: .luzern, stufe: 3)
        let be = Lernsuche(kanton: .bern, stufe: 3)
        #expect(hits(lu.frage("Was heisst yellow auf Deutsch?")).first?.titel == "yellow — gelb")
        #expect(hits(be.frage("Was heisst yellow auf Deutsch?")).isEmpty)
        #expect(hits(be.frage("Wie sagt man gelb auf Französisch?")).first?.titel == "jaune — gelb")
        #expect(hits(be.frage("Wie heisst Fahrrad auf Französisch?")).first?.titel == "un vélo — ein Velo")
        #expect(hits(lu.frage("Wie sagt man gelb auf Französisch?")).isEmpty)
        #expect(hits(be.frage("Quebec auf Französisch")).isEmpty)
        #expect(hits(be.frage("ma soeur")).first?.titel == "ma sœur — meine Schwester")
        #expect(hits(lu.frage("Fahrrad")) == hits(lu.frage("Velo")))
        #expect(!hits(lu.frage("Velo")).isEmpty)
        // Gelb steht bei LU in Englisch 3. Die französische Lektion 3
        // gehört nur zum Berner Lernweg. Das Wort morgen gibt es in beiden.
        #expect(hits(Self.suche.frage("Wie heisst gelb?")).map(\.titel) == ["yellow — gelb"])
        #expect(hits(Self.suche.frage("Wie heisst morgen?")).count == 2)
        #expect(hits(Self.suche.frage("Was heisst I can’t?")).first?.titel == "I can’t — ich kann nicht")
        #expect(hits(Self.suche.frage("Woher kommt das Wasser auf dem Mond?")).isEmpty)
        for kanton in Reisekanton.allCases {
            let suche = Lernsuche(kanton: kanton, stufe: 6)
            for stufe in 3...6 {
                for fach in [Reisefach.englisch, .franzoesisch] {
                    for l in Lernmaterial.fachthemen(fach: fach, stufe: stufe, kanton: kanton) {
                        for paar in Wortschatz.für(l.id) {
                            for frage in [paar.original, paar.deutsch, "Wie heisst \(paar.deutsch) auf \(fach.titel)?"] {
                                let treffer = hits(suche.frage(frage))
                                let vorhanden = treffer.contains { $0.lektion.fach == fach && $0.art == .wort(paar) }
                                #expect(vorhanden, "\(l.id) · \(frage)")
                            }
                        }
                    }
                }
            }
        }
    }

    @Test func ungewissheitUndSchutz() {
        let suche = Self.suche
        for text in ["Scahtten", "Schaten", "Schattden", "Schutten"] {
            guard case .ähnlich(let tipps) = suche.frage(text) else {
                Issue.record("Keine Klärung für \(text)")
                continue
            }
            #expect(tipps.contains("schatten"))
        }
        #expect(suche.frage("  ") == .leer)
        #expect(suche.frage(String(repeating: "a", count: 161)) == .zuLang)
        #expect(suche.frage("Wie alt ist der Mond?") == .unbekannt)
        #expect(suche.frage("Warum entsteht ein Schatten auf dem Mars?") == .unbekannt)
        #expect(suche.frage("Wie ist das Wetter heute?") == .zeitabhängig)
        for frage in ["Ich heisse Testkind", "Ich wohne hier", "a@example.invalid", "079 000 00 00",
                      "Mein Passwort ist gelb", "Adresse", "https://example.invalid", "Was ist meine Telefonnummer?"] {
            #expect(suche.frage(frage) == .persönlich)
        }
        for frage in ["Jemand tut mir weh", "Ich habe Angst", "Ich werde gemobbt", "gift"] {
            #expect(suche.frage(frage) == .hilfe)
        }
    }

    @Test func rechenschritteMitProbeUndGrenzen() throws {
        for (frage, lösung) in [("Wie viel ist 27 + 15?", "42"), ("5 − 8", "-3"), ("6 × 7", "42"),
                                ("72:8", "9"), ("35 ÷ 6", "5 Rest 5"), ("0 * 0", "0")] {
            guard case .rechnung(let weg) = Self.suche.frage(frage) else {
                Issue.record("Kein Rechenweg für \(frage)")
                continue
            }
            #expect(weg.passt(lösung))
            #expect(!weg.passt("nicht gerechnet"))
            #expect(weg.probe != nil)
            let weitere = try #require(weg.weitere)
            #expect(weg.aufgabe != weitere.aufgabe)
            #expect(weitere.lösung != nil)
        }
        guard case .rechnung(let null) = Self.suche.frage("5 / 0") else {
            Issue.record("Hinweis zur Null fehlt")
            return
        }
        #expect(null.lösung == nil && null.probe == nil && !null.passt("0"))
        #expect(null.schritt == nil)
        for (frage, zwischenwert) in [("27 + 15", "37"), ("5 − 8", "1"), ("6 × 7", "18"), ("35 ÷ 6", "29")] {
            guard case .rechnung(let weg) = Self.suche.frage(frage) else {
                Issue.record("Kein Rechenweg für \(frage)")
                continue
            }
            let schritt = try #require(weg.schritt)
            #expect(schritt.passt(zwischenwert))
            #expect(!schritt.passt("0"))
        }
        #expect(hits(Self.suche.frage("÷")).allSatisfy { $0.lektion.fach == .mathematik })
        #expect(!hits(Self.suche.frage("+")).isEmpty)
        for falsch in ["1+2+3", "3.5+2", "4/2=5", "2 x Reis"] {
            if case .rechnung = Self.suche.frage(falsch) { Issue.record("Falsche Rechnung") }
        }
    }

    @Test func zahlenhilfeUndEigenerVersuchVerstehenDieselbeSchreibweise() throws {
        for (frage, text) in [("3 + 4", "07"), ("3 − 6", "−03"), ("7 : 2", "03 Rest 01"),
                              ("6 ÷ 3", "2 Rest 0"), ("999 × 999", "998’001"),
                              ("999 × 999", "998 001"), ("1 ÷ 2", "00 REST 01")] {
            guard case .rechnung(let w) = Self.suche.frage(frage) else { Issue.record("Kein Rechenweg für \(frage)"); continue }
            let hilfe = try #require(Zahlenhilfe(w.aufgabe))
            #expect(w.prüfen(text) == .passt)
            #expect(w.passt(hilfe.ergebnis))
            let lösung = try #require(w.lösung)
            #expect(w.passt(lösung))
            #expect(!w.passt(text + " m"))
        }
    }

    @Test func restFehlerWirdOhneVorweggenommeneLoesungErklaert() throws {
        guard case .rechnung(let w) = Self.suche.frage("7 ÷ 2") else { Issue.record("Keine Division"); return }
        let fälle: [(String, Lernsuche.Rechenweg.Antwort)] = [
            ("3", .restFehlt), ("3 Rest 0", .restPrüfen), ("2 Rest 1", .gruppen),
            ("2 Rest 3", .restZuGross), ("3 Rest -1", .restForm), ("3rest1", .restForm),
            ("3 Rest 1 Rest 1", .restForm), ("3 Rest 1 kg", .restForm), ("3,5", .restForm)]
        for (text, art) in fälle {
            let befund = w.prüfen(text)
            #expect(befund == art && !befund.text.contains("3 Rest 1"))
        }
        guard case .rechnung(let minus) = Self.suche.frage("3 − 6") else { Issue.record("Kein Minus"); return }
        #expect(minus.prüfen("3") == .vorzeichen)
        #expect(minus.prüfen("-3 Rest 0") == .format)
        #expect(minus.prüfen("3.0") == .format)
        #expect(minus.prüfen("9’99") == .format)
        #expect(minus.prüfen(String(repeating: "0", count: 1024)) == .format)
        let s = try #require(w.schritt)
        #expect(s.prüfen("05") == .passt)
        #expect(s.prüfen("5 m") == .format)
        #expect(s.prüfen("-5") == .vorzeichen)
    }

    @Test func weitereDivisionMitOderOhneRestUndBeiKleinererErsterZahl() throws {
        for a in [0, 1, 2, 6, 7, 17, 52, 99, 118, 998, 999] {
            for b in [0, 1, 2, 3, 5, 8, 11, 99, 500, 999] {
                guard case .rechnung(let w) = Self.suche.frage("\(a) ÷ \(b)") else {
                    Issue.record("Fehlende Division \(a) ÷ \(b)")
                    continue
                }
                if b == 0 {
                    #expect(w.prüfen("0") == .durchNull && w.mitRest == nil)
                    continue
                }
                #expect(w.passt("\(a / b) Rest \(a % b)"))
                #expect(w.weitere?.lösung?.contains("Rest") == false)
                if a % b != 0 {
                    let übung = try #require(w.mitRest)
                    #expect(übung.aufgabe != w.aufgabe && übung.lösung?.contains("Rest") == true)
                    #expect(übung.lösung?.hasPrefix("0 Rest") == (a < b))
                } else { #expect(w.mitRest == nil && w.passt(String(a / b))) }
            }
        }
    }
}
