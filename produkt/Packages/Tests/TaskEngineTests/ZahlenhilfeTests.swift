import Testing
import TaskEngine

struct ZahlenhilfeTests {
    @Test func zwischenfrageWiederholtNichtDieAufgabeOderDieGesuchteZahl() throws {
        for (text, wert) in [("8 + 5", 13), ("6 × 7", 42), ("15 − 7", 8), ("14 ÷ 3", 4),
                             ("9 + 3", 12), ("9 − 3", 6), ("3 × 4", 12), ("7 ÷ 2", 3)] {
            let schritt = try #require(Zahlenhilfe(text)?.schritte(.direkt)?.first)
            for falsch in ["11", "0", "-999"] {
                guard case .abweichung(_, let probe) = schritt.prüfen(falsch) else {
                    Issue.record("Keine Zwischenfrage zu \(text)")
                    continue
                }
                #expect(probe.prüfen(String(wert)) == false)
            }
        }
        let wert = try #require(Zahlenhilfe("400+5")?.schritte(.direkt)?.first)
        guard case .offen(let probe) = wert.prüfen("A") else { Issue.record("Probe fehlt"); return }
        #expect(probe.prüfen("405") == false)
    }

    @Test func nurEindeutigeRechnungenMitVollstaendigenGruppen() throws {
        for s in ["9'151 - 2'966", "9’151 − 2’966", "9151-2966", "9 151 − 2 966",
                  "9\u{202f}151-2\u{00a0}966", " 9151-2966 "] {
            let h = try #require(Zahlenhilfe(s))
            #expect(h.aufgabe == "9'151 − 2'966")
            #expect(h.ergebnis == "6'185")
        }
        for fehler in ["", "−1+5", "2+−5", "4 × 3 × 2", "+2", "3-", "4/0", "1.5+1", "2,3+1",
                       "3'12-10", "4 5 6*3", "1'23'456 - 2", "1'000'000 + 3", "1÷0", "1÷00",
                       "1/3+2/3", "(9-1)", "45+7=52", "fünf+1", "42a×3", "2\n4÷3",
                       "0x1F-1", "1\u{200b}2+3", "1'002'003*1", String(repeating: "0", count: 600) + "+1"] {
            #expect(Zahlenhilfe(fehler) == nil)
        }
        #expect(Zahlenhilfe("999999 * 999999")?.ergebnis == "999'998'000'001")
        #expect(Zahlenhilfe("0−999999")?.ergebnis == "−999'999")
        #expect(Zahlenhilfe("0:1")?.ergebnis == "0 Rest 0")
        #expect(Zahlenhilfe("7÷12")?.ergebnis == "0 Rest 7")
    }

    private func weg(_ aufgabe: String, _ weg: Zahlenhilfe.Weg, teil: String = "",
                     _ antworten: [Int]) throws {
        let h = try #require(Zahlenhilfe(aufgabe))
        let schritte = try #require(h.schritte(weg, eigenerTeil: teil))
        try #require(schritte.count == antworten.count)
        for (s, wert) in zip(schritte, antworten) {
            try #require(s.hilfen.count == 3)
            #expect(Set(s.hilfen).count == 3)
            let text = Zahlenhilfe.schreiben(wert)
            let soll = Zahlenhilfe.Prüfung.passt(s.rechnung + " = " + text)
            #expect(s.prüfen(text) == soll)
            #expect(s.prüfen(String(wert)) == soll)
            if case .offen = s.prüfen("") {} else { Issue.record("Leere Eingabe gewertet") }
            if case .abweichung = s.prüfen(String(wert + 1)) {} else { Issue.record("Nachbarwert übernommen") }
        }
    }

    @Test func ausgleichUndAlternativeStattEinheitsweg() throws {
        let gross = try #require(Zahlenhilfe("9’151 − 2’966"))
        #expect(gross.wege.first == .runden)
        #expect(gross.kontrolle == "6'185 + 2'966 = 9'151")
        try weg(gross.aufgabe, .runden, [6151, 34, 6185])
        try weg(gross.aufgabe, .selbst, teil: "2'900", [6251, 66, 6185])
        try weg(gross.aufgabe, .selbst, teil: "2966", [6185])
        try weg(gross.aufgabe, .zerlegen, [7151, 966, 6185])
        try weg(gross.aufgabe, .direkt, [6185])
        #expect(gross.schritte(.gruppen) == nil)
        #expect(gross.schritte(.selbst, eigenerTeil: "1'000'000") == nil)
        let klein = try #require(Zahlenhilfe("1012 − 998"))
        #expect(klein.wege.first == .ergänzen)
        try weg(klein.aufgabe, .ergänzen, [2, 12, 14])
        try weg("500−499", .ergänzen, [1])
        try weg("500−500", .ergänzen, [0])
        let sprung = try #require(klein.schritte(.ergänzen)?.first?.bild)
        #expect(sprung.links == "998" && sprung.mitte == "?" && sprung.rechts == "1'000")
        let zurück = try #require(gross.schritte(.runden)?.first?.bild)
        #expect(zurück.rückwärts && zurück.links == "?" && zurück.mitte == "3'000" && zurück.rechts == "9'151")
        try weg("8 + 7", .selbst, teil: "2", [10, 5, 15])
        try weg("156+48", .runden, [206, 2, 204])
        try weg("8−13", .selbst, teil: "15", [-7, 2, -5])
        try weg("0-0", .selbst, teil: "4", [-4, 4, 0])
        try weg("42 × 19", .selbst, teil: "20", [840, 1, 42, 798])
        try weg("42 × 19", .zerlegen, [420, 9, 378, 798])
        try weg("999999 × 999999", .zerlegen, [899999100000, 99999, 99998900001, 999998000001])
    }

    @Test func restUndGanzeGruppenBleibenVerschieden() throws {
        try weg("50÷6", .gruppen, [8, 48, 2])
        try weg("50÷6", .selbst, teil: "5", [30, 20, 3, 8, 48, 2])
        try weg("50÷6", .selbst, teil: "8", [48, 2, 0, 8, 48, 2])
        try weg("50÷6", .direkt, [8, 2])
        try weg("2÷6", .gruppen, [0, 0, 2])
        try weg("0÷6", .gruppen, [0, 0, 0])
        try weg("48÷6", .gruppen, [8, 48, 0])
        let h = try #require(Zahlenhilfe("50÷6"))
        #expect(h.kontrolle == "8 × 6 + 2 = 50")
        for n in ["0", "9", "-5", "1/2", "", "999999999999"] {
            #expect(h.schritte(.selbst, eigenerTeil: n) == nil)
        }
    }

    @Test func gegenprobeMitKorrekturBleibtAufDiesenSchrittBegrenzt() throws {
        let h = try #require(Zahlenhilfe("415−9"))
        let s = try #require(h.schritte(.direkt)?.first)
        for (eingabe, art, wert) in [("4’06", Zahlenhilfe.Hinweis.eingabe, 405), ("46", .stellenwert, 307),
                                     ("460", .stellenwert, 307), ("424", .auftrag, 6), ("407", .rechnen, 8)] {
            switch s.prüfen(eingabe) {
            case .passt: Issue.record("Falscher Wert übernommen")
            case .offen(let probe), .abweichung(_, let probe):
                #expect(probe.art == art)
                #expect(probe.prüfen(String(wert)) == true)
                #expect(probe.prüfen(String(wert - 1)) == false)
                #expect(probe.prüfen("12.5") == nil)
            }
        }
        #expect(s.prüfen("406") == .passt("415 − 9 = 406"))
    }

    @Test func stellenvergleichVerraetAuchBeiMinusNichtDieGesuchteZahl() throws {
        for (rechnung, falsch, ziel, anders) in [("415−9", "46", 406, 307), ("9−415", "−460", -406, 307),
                                               ("300+7", "37", 307, 406), ("7−314", "−370", -307, 406)] {
            let s = try #require(Zahlenhilfe(rechnung)?.schritte(.direkt)?.first)
            guard case .abweichung(_, let probe) = s.prüfen(falsch) else {
                Issue.record("Stellenwertfrage fehlt")
                continue
            }
            #expect(probe.art == .stellenwert)
            #expect(probe.prüfen(String(anders)) == true)
            #expect(probe.prüfen(String(ziel)) == false && probe.prüfen(String(abs(ziel))) == false)
            #expect(!probe.frage.contains(String(abs(ziel))) && !probe.erklärung.contains(String(abs(ziel))))
            #expect(probe.prüfen("12.5") == nil)
        }
    }

    @Test func fuehrendeNullenVomStellenblattBleibenOhneEinflussAufDenWert() throws {
        let plus = try #require(Zahlenhilfe("2+2")?.schritte(.direkt)?.first)
        let minus = try #require(Zahlenhilfe("2−6")?.schritte(.direkt)?.first)
        for i in 0...14 {
            let text = String(repeating: "0", count: i) + "4"
            #expect(plus.prüfen(text) == .passt("2 + 2 = 4"))
            #expect(minus.prüfen("−" + text) == .passt("2 − 6 = −4"))
        }
        for text in ["1234567890123", "0000000000000004", "0000000 04", "000000004,0", "−−004"] {
            guard case .offen = plus.prüfen(text) else {
                Issue.record("Unklare Zahl gewertet")
                continue
            }
        }
    }

    @Test func nachbaraufgabenBleibenRechenbarUndVerschieden() throws {
        let kanten = [0, 1, 2, 9, 10, 99, 311, 555_555, 999_998, 999_999]
        for x in kanten {
            for y in kanten {
                for op in ["+", "-", "×", "÷"] where op != "÷" || y > 0 {
                    let h = try #require(Zahlenhilfe("\(x)\(op)\(y)"))
                    let neu = h.folge
                    #expect(neu != h)
                    #expect(neu.art == h.art)
                    #expect(Zahlenhilfe(neu.aufgabe) == neu)
                    for w in h.wege {
                        let plan = try #require(h.schritte(w, eigenerTeil: "1"))
                        #expect(!plan.isEmpty)
                        let soll = switch op {
                        case "+": x + y
                        case "-": x - y
                        case "×": x * y
                        default: x % y
                        }
                        if case .passt = plan.last?.prüfen(String(soll)) {} else {
                            Issue.record("Fehler am Ende von \(h.aufgabe), Weg \(w)")
                        }
                    }
                }
            }
        }
    }

    private func gegenprobe(_ schritt: Zahlenhilfe.Schritt, _ text: String) throws -> Zahlenhilfe.Probe {
        var probe: Zahlenhilfe.Probe?
        if case .abweichung(_, let p) = schritt.prüfen(text) { probe = p }
        return try #require(probe)
    }

    @Test func ausgleichFragtNachAbstandOderRichtungDesSprungs() throws {
        let h = try #require(Zahlenhilfe("9'151 − 2'966"))
        let fälle: [(Zahlenhilfe.Weg, String, String, String, String, Int, String)] = [
            (.direkt, "", "3'000", "6’151", "6'117", 2, "rechts"),
            (.runden, "", "3'000", "006151", "6117", 2, "rechts"),
            (.selbst, "2'900", "2'900", "6251", "6 317", 8, "links"),
            (.zerlegen, "", "2'000", "7151", "8117", 8, "links")
        ]
        for (weg, teil, sprung, halt, anders, abstand, richtung) in fälle {
            let s = try #require(h.schritte(weg, eigenerTeil: teil)?.last)
            let a = try gegenprobe(s, halt)
            let b = try gegenprobe(s, anders)
            #expect(a.art == .rechnen && a.frage.contains(sprung))
            #expect(a.prüfen(String(abstand)) == true && a.prüfen(String(abstand + 1)) == false)
            #expect(b.art == .auftrag && b.frage.contains("Richtung"))
            #expect(b.prüfen("45") == true && b.prüfen("44") == false)
            for probe in [a, b] {
                #expect(probe.frage.contains("73 − 28") && probe.erklärung.contains(richtung))
                #expect(probe.erklärung.contains(sprung) && probe.erklärung.contains("2'966"))
                #expect(!probe.frage.contains("6'185") && !probe.erklärung.contains("6'185"))
                #expect(probe.prüfen("6185") == false && probe.prüfen("4,5") == nil)
                #expect(!Lernansage.rechnung(probe.frage).isEmpty)
            }
            #expect(s.prüfen("6'185") == .passt(s.rechnung + " = 6'185"))
        }
        let direkt = try #require(h.schritte(.direkt)?.first)
        for n in ["6150", "6152", "6116", "6118", "−6151"] {
            let p = try gegenprobe(direkt, n)
            #expect(p.art == .rechnen && p.prüfen("8") == true)
        }
        let zeichen = try gegenprobe(direkt, "12'117")
        let vorzeichen = try gegenprobe(direkt, "−6'185")
        let vertauscht = try gegenprobe(direkt, "6'581")
        #expect(zeichen.art == .auftrag && zeichen.prüfen("6") == true && vorzeichen == zeichen)
        #expect(vertauscht.art == .stellenwert && vertauscht.prüfen("406") == true)
    }

    @Test func entbuendelnNurAnDerBetroffenenStelleAuchUeberNullen() throws {
        let h = try #require(Zahlenhilfe("9151-2966"))
        let direkt = try #require(h.schritte(.direkt)?.first)
        let runden = try #require(h.schritte(.runden))
        try #require(runden.count == 3)
        let gross = try #require(Zahlenhilfe("500000-1")?.schritte(.direkt)?.first)
        let stellen = [(10, "Zehner", "Einer"), (100, "Hunderter", "Zehner"),
                       (1_000, "Tausender", "Hunderter"), (10_000, "Zehntausender", "Tausender"),
                       (100_000, "Hunderttausender", "Zehntausender")]
        for (s, ziel, anzahl) in [(direkt, 6_185, 3), (runden[1], 34, 3), (gross, 499_999, 5)] {
            for (stelle, oben, unten) in stellen.prefix(anzahl) {
                let p = try gegenprobe(s, Zahlenhilfe.schreiben(ziel + stelle))
                #expect(p.art == .stellenwert && p.frage.contains("einen \(oben) in zehn \(unten)"))
                #expect(p.prüfen("4") == true && p.prüfen("5") == false)
                #expect(p.prüfen(String(ziel)) == false && p.prüfen("vier") == nil)
                #expect(p.erklärung.contains("Vier \(oben)") && p.erklärung.contains("zwölf \(unten)"))
                for delta in [-1, 1] {
                    let nachbar = try gegenprobe(s, String(ziel + stelle + delta))
                    #expect(!nachbar.frage.contains("Tausche"))
                }
            }
            #expect(s.prüfen(String(ziel)) == .passt(s.rechnung + " = " + Zahlenhilfe.schreiben(ziel)))
        }
        let klein = try #require(Zahlenhilfe("1000-996")?.schritte(.direkt)?.first)
        let andere = try gegenprobe(klein, "1'004")
        #expect(andere.art == .stellenwert && andere.frage.contains("sechs Tausender"))
        #expect(andere.prüfen("4") == false && andere.prüfen("5") == true)
        let ohne = try gegenprobe(runden[0], "7151")
        #expect(ohne.art == .rechnen && ohne.prüfen("8") == true)
        let plus = try #require(Zahlenhilfe("9151+2966")?.schritte(.direkt)?.first)
        let unabhängig = try gegenprobe(plus, "13'117")
        #expect(unabhängig.art == .rechnen && unabhängig.prüfen("13") == true)
    }
}
