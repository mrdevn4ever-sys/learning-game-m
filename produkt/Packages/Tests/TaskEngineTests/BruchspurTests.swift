import Testing
import TaskEngine

struct BruchspurTests {
    @Test func keinePassendmeldungDurchAuslassenOderTipp() throws {
        let n = try Bruchwerkstatt("1/4 + 1/3").schritte[0]
        var spur = Bruchspur()
        spur.tippGesehen()
        spur.tippGesehen()
        #expect(spur.prüfen("", bei: n) == .leer)
        #expect(spur.prüfen("Text", bei: n) == .ungültig)
        #expect(spur.eingabeUnklar && !spur.anders && !spur.fertig)
        #expect(spur.abgeschlossen(eingeteilt: true) == nil)
        #expect(Bruchspur.zusammenfassung([spur]) == Bruchspur.zusammenfassung([]))
        #expect(spur.prüfen("7", bei: n) == .anders)
        spur.aufdecken()
        let vorher = spur
        #expect(spur.prüfen("12", bei: n) == nil)
        #expect(spur == vorher && spur.gezeigt && !spur.passend)
        let fertig = try #require(spur.abgeschlossen(eingeteilt: false))
        let text = Bruchspur.zusammenfassung([fertig])
        #expect(text.contains("Passend eingegeben · 0"))
        #expect(text.contains("Lösung aufgedeckt · 1"))
        #expect(text.contains("Tipp geöffnet · 1"))
        #expect(text.contains("Anderer Wert oder anderes Zeichen · 1"))
        #expect(text.contains("Leere oder unklare Eingaben"))
        #expect(!text.contains("Text"))
    }

    @Test func kuerzenUndKorrigierenBleibenGetrenntVomAufdecken() throws {
        let k = try Bruchwerkstatt("1/8 + 5/8").schritte[2]
        var spur = Bruchspur()
        #expect(spur.prüfen("6/8", bei: k) == .kürzen)
        #expect(spur.kürzen && !spur.anders && !spur.fertig)
        #expect(spur.prüfen("3/4", bei: k) == .passt)
        let vorher = spur
        spur.aufdecken()
        spur.tippGesehen()
        #expect(spur.prüfen("1/4", bei: k) == nil)
        #expect(spur == vorher && spur.passend && !spur.gezeigt)
        let fertig = try #require(spur.abgeschlossen(eingeteilt: true))
        #expect(fertig.text.contains("Der Wert stimmte schon vor dem Kürzen."))
        let text = Bruchspur.zusammenfassung([fertig])
        #expect(text.contains("Gleicher Wert, noch zu kürzen · 1"))
        #expect(text.contains("Streifen feiner eingeteilt · ja"))
        #expect(text.contains("Anderer Wert oder anderes Zeichen · 0"))
        #expect(text.contains("Passend eingegeben · 1"))
    }

    @Test func jedeKombinationVonHinweisAufdeckenUndKorrektur() throws {
        let aufgabe = try Bruchwerkstatt("1/4 + 1/3")
        for maske in 0..<256 {
            var spuren = [Bruchspur]()
            var offen = 0
            var tipps = 0
            for (i, schritt) in aufgabe.schritte.enumerated() {
                var spur = Bruchspur()
                if maske & (1 << i) != 0 {
                    tipps += 1
                    spur.tippGesehen()
                }
                if maske & (1 << (4 + i)) != 0 {
                    offen += 1
                    spur.aufdecken()
                } else {
                    #expect(spur.prüfen("99", bei: schritt) == .anders)
                    #expect(spur.prüfen(schritt.antwort, bei: schritt) == .passt)
                }
                spuren.append(try #require(spur.abgeschlossen(eingeteilt: i > 0)))
            }
            let text = Bruchspur.zusammenfassung(spuren)
            #expect(text.contains("Passend eingegeben · \(4 - offen)"))
            #expect(text.contains("Lösung aufgedeckt · \(offen)"))
            #expect(text.contains("Tipp geöffnet · \(tipps)"))
            #expect(text.contains("Anderer Wert oder anderes Zeichen · \(4 - offen)"))
            #expect(!text.contains("selbständig"))
        }
    }
}
