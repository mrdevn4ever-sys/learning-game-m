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
}
