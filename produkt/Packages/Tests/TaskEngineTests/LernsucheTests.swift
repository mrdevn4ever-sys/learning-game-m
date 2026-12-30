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

    @Test func bitteOhneArtikelBietetBeideLesartenJeZielsprache() throws {
        for kanton in Reisekanton.allCases {
            let suche = Lernsuche(kanton: kanton, stufe: 6)
            for (sprache, wort, nomen) in [("Englisch", "please — bitte", "a request — eine Bitte"),
                                           ("Französisch", "s’il te plaît — bitte", "une demande — eine Bitte")] {
                let höflich = try #require(suche.auskunft("Wie heisst bitte auf \(sprache)?").faden?.seite)
                let wunsch = try #require(suche.auskunft("Wie heisst eine Bitte auf \(sprache)?").faden?.seite)
                #expect(höflich.titel == wort && wunsch.titel == nomen)
                #expect(höflich.id != wunsch.id)
                let original = sprache == "Englisch" ? "please" : "s’il te plaît"
                #expect(höflich.originalton == original)
                #expect(wunsch.originalton == (sprache == "Englisch" ? "a request" : "une demande"))
                #expect(Fragefaden(höflich).lesefach == .deutsch)
                #expect(Fragefaden(wunsch).lesefach == .deutsch)
                if case .kurzantwort = höflich.art {
                    let übung = try #require(höflich.vertiefung)
                    #expect(übung.beispiel.contains(original))
                    #expect(!übung.auftrag.contains(original))
                    #expect(übung.probe.contains(original))
                }
                #expect(suche.frage("Wie sagt man auf \(sprache) «die Bitte»?") == .gefunden(wunsch))
                #expect(suche.frage("Bitte übersetze «bitte» auf \(sprache).") == .gefunden(höflich))
                for frage in ["Wie heisst «Bitte» auf \(sprache)?", "Wie sagt man auf \(sprache) «Bitte»?",
                              "Bitte auf \(sprache)", "Bitte, wie heisst Bitte auf \(sprache)?"] {
                    let fund = suche.auskunft(frage)
                    #expect(fund.faden == nil, "\(frage)")
                    #expect(fund.antwort == .nachfragen([höflich, wunsch]), "\(frage)")
                }
            }
        }
    }

    @Test func bitteBleibtBeiDenImProfilVorhandenenSprachen() {
        for kanton in Reisekanton.allCases {
            for stufe in [2, 3, 4, 5] {
                let suche = Lernsuche(kanton: kanton, stufe: stufe)
                let fächer = kanton.fächer(stufe: stufe)
                for fach in [Reisefach.englisch, .franzoesisch] {
                    let frage = "Wie heisst Bitte auf \(fach.titel)?"
                    let fund = suche.frage(frage)
                    if fächer.contains(fach) {
                        let paare = hits(fund)
                        #expect(paare.count == 2)
                        #expect(paare.allSatisfy { $0.lektion.fach == fach })
                        #expect(paare.first?.titel.hasSuffix(" — bitte") == true)
                        #expect(paare.last?.titel.hasSuffix(" — eine Bitte") == true)
                    } else {
                        #expect(fund == .unbekannt)
                        #expect(suche.frage("Wie heisst bitte auf \(fach.titel)?") == .unbekannt)
                        #expect(suche.frage("Wie heisst die Bitte auf \(fach.titel)?") == .unbekannt)
                    }
                }
            }
        }
    }

    @Test func bitteAlsEinleitungUndBeiGeschuetztenEingaben() {
        let suche = Self.suche
        #expect(suche.frage("Bitte, wie heisst gelb auf Englisch?") == suche.frage("Wie heisst gelb auf Englisch?"))
        #expect(suche.frage("Bitte übersetze «der Morgen» auf Englisch.") == suche.frage("Wie heisst der Morgen auf Englisch?"))
        for frage in ["Wie heisst Bitte auf Deutsch?", "Wie heisst das Bitte auf Englisch?",
                      "Wie heisst Bitte nicht auf Englisch?", "Wie heisst Bitte auf Englisch und Französisch?"] {
            #expect(suche.frage(frage) == .unbekannt, "\(frage)")
        }
        for frage in ["Bitte hilf mir", "Bitte hilf mir! Wie heisst Bitte auf Englisch?", "Bitte, ich habe Angst"] {
            #expect(suche.auskunft(frage).antwort == .hilfe, "\(frage)")
        }
        #expect(suche.auskunft("Bitte übersetze mein Passwort auf Englisch.").antwort == .persönlich)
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

    @Test func rechenwoerterFuehrenZumSelbenWegWieZeichen() throws {
        for (frage, zeichen, antwort) in [
            ("Wie viel ist 8 plus 7?", "8+7", "15"),
            ("Was ergibt 5 MINUS 8?", "5 − 8", "−3"),
            ("Was ist 7 mal 6?", "7 × 6", "42"),
            ("Wie viel ergibt 17 geteilt durch 5?", "17÷5", "3 Rest 2"),
            ("Wieviel ist 12 geteilt   durch 30 = ?", "12 ÷ 30", "0 Rest 12"),
            ("Was macht 3 multipliziert mit 8?", "3*8", "24"),
            ("Wie viel gibt 1’234 minus 34?", "1234-34", "1 200"),
            ("Wie viel sind 1 000 plus 9?", "1000+9", "1’009"),
            ("21 dividiert durch 7", "21:7", "3"),
            ("8 durch 4", "8÷4", "2")
        ] {
            let fund = Self.suche.auskunft(frage)
            guard case .rechnung(let w) = fund.antwort else {
                Issue.record("Kein Rechenweg für \(frage)")
                continue
            }
            #expect(fund.antwort == Self.suche.frage(zeichen))
            #expect(w.passt(antwort) && w.lesart == nil)
            let zahl = try #require(Lernsuche.Rechenweg.direkt(frage))
            #expect(zahl == Zahlenhilfe(zeichen))
            #expect(w.passt(zahl.ergebnis))
            #expect(fund.faden == nil && fund.stellen.isEmpty)
        }
    }

    @Test func rechenwoerterVerschluckenKeineZusaetzeOderPrivatenAngaben() {
        for text in ["8plus 7", "8 plus7", "12 geteilt durch", "8 plus 7 minus 2", "8 plus +7",
                     "Wie viel ist 3,5 mal 2?", "Rechne 1 00 plus 1", "1 23 plus 4", "1  000 plus 7",
                     "8 pluss 7", "8 plus 7 kg", "8 plus 7 = 16", "8 plus 7 bei mir", "8 plus ? 7"] {
            if case .rechnung = Self.suche.frage(text) { Issue.record("Unzulässige Rechnung für \(text)") }
            #expect(Lernsuche.Rechenweg.direkt(text) == nil)
        }
        for text in ["12345 plus 7", "1 000 minus 2 000", "7 mal 6 @", "Meine Nummer 7 mal 6"] {
            #expect(Self.suche.auskunft(text).antwort == .persönlich)
            #expect(Lernsuche.Rechenweg.direkt(text) == nil)
        }
        #expect(Self.suche.auskunft("Hilfe! 8 plus 7").antwort == .hilfe)
        #expect(Lernsuche.Rechenweg.direkt("Hilfe! 8 plus 7") == nil)
    }

    @Test func rechenfrageLaesstZeitBruchUndNullGetrennt() {
        for (text, art) in [("Was ergibt 12:30?", Lernsuche.Rechenweg.Lesart.zeit),
                            ("Wie viel gibt 1/2?", .bruch)] {
            #expect(Lernsuche.Rechenweg.mehrdeutig(text)?.lesart == art)
            #expect(Lernsuche.Rechenweg.direkt(text) == nil)
        }
        #expect(Lernsuche.Rechenweg.unklarerZähler("Wie viel ergibt 1 123/250?"))
        #expect(Lernsuche.Rechenweg.direkt("Wie viel ergibt 1 123/250?") == nil)
        guard case .rechnung(let null) = Self.suche.frage("Was ergibt 8 geteilt durch 0?") else {
            Issue.record("Hinweis bei Division durch null fehlt")
            return
        }
        #expect(null.lösung == nil && null.prüfen("0") == .durchNull)
        #expect(Lernsuche.Rechenweg.direkt("Was ergibt 8 geteilt durch 0?") == nil)
    }

    @Test func folgesubtraktionBehaeltDieSeiteDerNull() throws {
        for a in [0, 1, 2, 5, 8, 12, 35, 999] {
            for b in [0, 1, 2, 5, 8, 12, 35, 999] {
                guard case .rechnung(let weg) = Self.suche.frage("\(a) minus \(b)") else {
                    Issue.record("Fehlende Subtraktion")
                    continue
                }
                let neu = try #require(weg.weitere)
                let zahlen = try #require(Zahlenhilfe(neu.aufgabe))
                let wert = zahlen.a - zahlen.b
                #expect(zahlen.art == .minus && zahlen.a != a && zahlen.b != b)
                #expect(wert.signum() == (a - b).signum())
                #expect(neu.passt(String(wert)))
                if a != b { #expect(!neu.passt(String(a - b))) }
                if a < b { #expect(neu.prüfen(String(-wert)) == .vorzeichen) }
            }
        }
    }

    @Test func zuGrosserRestFordertKeineWeiterenGruppen() {
        guard case .rechnung(let weg) = Self.suche.frage("7 geteilt durch 2") else {
            Issue.record("Fehlende Division")
            return
        }
        for (g, r) in [("3", "2"), ("2", "3"), ("4", "2")] {
            let befund = weg.prüfen(gruppen: g, rest: r)
            #expect(befund == .restZuGross && befund == weg.prüfen("\(g) Rest \(r)"))
            let text = befund.meldung(getrennt: true)
            #expect(text.contains("kleiner") && text.contains("ersten Zahl"))
            #expect(!text.contains("weitere ganze Gruppen") && !text.contains("3 Rest 1"))
        }
        #expect(weg.prüfen(gruppen: "3", rest: "1") == .passt)
    }
}

extension LernsucheTests {
    @Test func keineStilleDivisionBeiMoeglicherGemischterZahl() throws {
        let fälle = [("1", "123", "250", 1123, "4 Rest 123"),
                     ("1", "125", "500", 1125, "2 Rest 125"),
                     ("2", "100", "200", 2100, "10 Rest 100"),
                     ("3", "200", "400", 3200, "8 Rest 0")]
        var offen = 0, division = 0, hochkomma = 0
        for (ganz, oben, unten, zahl, ergebnis) in fälle {
            for abstand in [" ", "\u{00a0}", "\u{202f}", "\u{2009}"] {
                let links = ganz + abstand + oben
                for zeichen in ["/", " / "] {
                    let text = links + zeichen + unten
                    try #require(Zahlenhilfe(text) == nil)
                    try #require(Lernsuche.Rechenweg.unklarerZähler(text))
                    try #require(Lernsuche.Rechenweg.direkt(text) == nil)
                    try #require(!Lernsuche.Rechenweg.brauchtAuswahl(text))
                    offen += 1
                }
                for zeichen in [" ÷ ", " : "] {
                    let h = try #require(Zahlenhilfe(links + zeichen + unten))
                    try #require(h.art == .teilen && h.a == zahl && h.ergebnis == ergebnis)
                    division += 1
                }
            }
            for zeichen in ["'", "’"] {
                let text = ganz + zeichen + oben + "/" + unten
                let h = try #require(Zahlenhilfe(text))
                try #require(h.a == zahl && h.ergebnis == ergebnis)
                try #require(!Lernsuche.Rechenweg.unklarerZähler(text))
                try #require(Lernsuche.Rechenweg.mehrdeutig(text)?.lesart == .bruch)
                hochkomma += 1
            }
        }
        try #require(offen == 32 && division == 32 && hochkomma == 8)
        print("ZAEHLERWAHL-V1", offen, division, hochkomma)
    }

    @Test func abstandAmBruchstrichUndGruppenImNennerBleibenErlaubt() throws {
        for abstand in [" ", "\u{00a0}", "\u{202f}", "\u{2009}"] {
            let strich = abstand + "/" + abstand
            let einfach = try #require(Zahlenhilfe("125" + strich + "500"))
            #expect(einfach.ergebnis == "0 Rest 125")
            let nenner = try #require(Zahlenhilfe("2200" + strich + "1" + abstand + "100"))
            #expect(nenner.b == 1100 && nenner.ergebnis == "2 Rest 0")
            #expect(Zahlenhilfe("3" + abstand + "200 + 400")?.ergebnis == "3'600")
        }
        for fehler in ["1 1/2", "1 000/2", "12 345/678", "1 000/0", "1’000/0",
                       "3 200/400 kg", "3 200/400 + 1", "3 200/400 @"] {
            #expect(Zahlenhilfe(fehler) == nil)
        }
        #expect(!Lernsuche.Rechenweg.unklarerZähler("3 200/400 @"))
        #expect(!Lernsuche.Rechenweg.unklarerZähler("12 345/678"))
        #expect(Self.suche.auskunft("12 345/678").antwort == .persönlich)
    }
}
