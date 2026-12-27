import Foundation
import Testing
@testable import TaskEngine

struct LernstationTests {
    @Test func beideKantoneMitGenauDenFehlendenMathematikstufen() throws {
        let alle = Lernstation.alle
        try #require(alle.count == 144)
        #expect(Set(alle.map(\.id)).count == 144)
        #expect(Set(alle.map(\.frage)).count == 144)
        #expect(Set(alle.map(\.klasse)) == Set(1...6))
        #expect(Set(alle.map(\.bereich)).count == 3)
        let stationen = Set(alle.map(\.code))
        for k in Reisekanton.allCases {
            let r = try #require(Werkstattregister(k))
            let codes = r.plan.zeilen.flatMap { z in z.stufen.map(z.verweis) }
            let offen = Set(codes.filter(r.ohneLaborbezug))
            let heute = Set(codes.filter(r.ohneStationsbezug))
            let mathe = Set(codes.filter { $0.hasPrefix("MA.") })
            #expect(mathe.count == 181)
            #expect(offen.intersection(mathe) == stationen)
            #expect(heute == offen.subtracting(stationen))
            #expect(heute.count == (k == .luzern ? 874 : 873))
            #expect(codes.compactMap(r.station).count == 144)
            #expect(r.station("MA.1.A.1") == nil && r.station("MA.1.A.1.z") == nil)
            #expect(r.aufbauten(fach: .mathematik, zyklus: nil, nurLücken: true, mitStationen: true).isEmpty)
            #expect(Lernstation.angebot(k, 0).isEmpty && Lernstation.angebot(k, 7).isEmpty)
            for klasse in 1...6 {
                let angebot = Lernstation.angebot(k, klasse)
                let ergänzung = Lernstation.parallelangebote.filter { $0.klasse == klasse && $0.fach == .mathematik }
                #expect(angebot == alle.filter { $0.klasse == klasse } + ergänzung)
                #expect(Set(angebot.map(\.bereich)).count == 3)
            }
            for s in alle {
                let z = s.klasse <= 2 ? 1 : 2
                #expect(r.station(s.code) == s)
                #expect(s.enthält(" " + s.titel.lowercased() + " ") && s.enthält(s.code.lowercased()))
                #expect(s.enthält(s.wissen) && s.enthält(s.auftrag) && !s.enthält("MA.9.A.1.a"))
                let treffer = r.aufbauten(fach: .mathematik, zyklus: z, nurLücken: false, suche: s.titel, mitStationen: true)
                let fund = treffer.flatMap { t in r.plan.stufen(t, zyklus: z).map(t.verweis) }
                #expect(fund.contains(s.code))
            }
        }
    }

    @Test func jedeStationMitEigenemWertUndFehlenderEindeutigkeit() throws {
        let alle = Lernstation.alle
        #expect(alle.filter(\.zahlenfrage).count == 88)
        #expect(alle.filter { !$0.zahlenfrage }.count == 56)
        for s in alle {
            #expect(s.lesen("") == nil && s.lesen("Ich weiss es noch nicht.") == nil)
            for i in 0...1 {
                let text = s.antworten[i]
                if s.zahlenfrage {
                    let wert = Lernstation.Eingabe.zahl(i == s.richtig ? .passend : .gegenwert)
                    #expect(s.lesen(text) == wert)
                    let komma = text.replacingOccurrences(of: ".", with: ",")
                    #expect(s.lesen("  +" + komma + " ") == wert)
                    #expect(s.lesen(text + " m") == nil)
                    #expect(s.lesen("3456789") == .zahl(.anderer))
                } else {
                    #expect(s.lesen(" " + text + "  ") == .wort(i))
                    #expect(s.lesen(text + " oder etwas anderes") == nil)
                }
            }
        }
        let s = try #require(Lernstation.finden("MA.1.A.2.f"))
        #expect(s.frage.contains("vorwärts"))
        #expect(s.lesen("30’000") == .zahl(.passend))
        let r = try #require(Lernstation.finden("MA.1.B.1.f"))
        #expect(r.frage.contains("6 Marken pro Reihe"))
        #expect(r.lesen("5") == .zahl(.passend))
    }

    @Test func gruppenUndNachkommastellenVollstaendigUndOhneRundung() {
        for trennung in ["'", "’", " ", "\u{00a0}", "\u{202f}", "\u{2009}"] {
            let n = "1" + trennung + "234" + trennung + "567,890100"
            #expect(Lernstation.zahl(n) == 1_234_567_890_100)
        }
        #expect(Lernstation.zahl("−0,000001") == -1)
        #expect(Lernstation.zahl("999999999999.999999") == 999_999_999_999_999_999)
        for text in ["", " ", "-", "++2", "0.", "1.23.4", "1’23", "1’000 200", "1  000", "1234’567",
                     "1e3", "1/2", "0,0000001", "3\n", "2:30", "20.–", "0x12", ".5", "1,4 km", "2+3",
                     "23’440.1’23", "1000000000000", String(repeating: " ", count: 73) + "3"] {
            #expect(Lernstation.zahl(text) == nil)
        }
    }

    @Test func operatorenAuchOhneGesprocheneSatzzeichen() {
        for (s, text) in [("15 : 5", "15 geteilt durch 5"), ("8 · 46", "8 mal 46"),
                          ("2 < 3", "2 kleiner als 3"), ("8 > 4", "8 grösser als 4"),
                          ("10:25 Uhr", "10 Uhr 25")] {
            #expect(Reisekarte.sprechtext(s, fach: .mathematik) == text)
            #expect(Reisekarte.sprechtext(s, fach: .deutsch) == s)
        }
    }
}
