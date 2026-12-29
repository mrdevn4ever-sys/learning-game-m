import Foundation
import Testing
@testable import TaskEngine

struct WortvergleichTests {
    private func paar(_ s: Lernstation) throws -> Wortvergleich {
        let ort = try #require(s.kanton)
        return try #require(Wortvergleich.für(s, ort: ort, klasse: s.klasse))
    }

    @Test func alleVierKurseMitKarteUndNeuemSatz() throws {
        let alle = Lernstation.wortschatz
        #expect(alle.count == 248)
        #expect(Set(alle.map(\.code)).count == 248)
        for kurs in ["FS1E", "FS2E", "FS1F", "FS2F"] {
            let karten = alle.filter { $0.code.hasPrefix(kurs) }
            #expect(karten.count == 62)
            for karte in karten {
                let p = try paar(karte)
                #expect(p.code == karte.code)
                #expect(p.wort == karte.wort)
                #expect(p.sinn == karte.sinn)
                #expect(Lückensatz.finden(p.code) != nil)
            }
        }
    }

    @Test func nurImRichtigenKantonAbDerEigenenKlasse() throws {
        for s in Lernstation.wortschatz {
            let ort = try #require(s.kanton)
            let anders: Reisekanton = ort == .luzern ? .bern : .luzern
            #expect(Wortvergleich.für(s, ort: anders, klasse: 6) == nil)
            #expect(Wortvergleich.für(s, ort: ort, klasse: s.klasse - 1) == nil)
            #expect(Wortvergleich.für(s, ort: ort, klasse: 7) == nil)
            #expect(Wortvergleich.für(s, ort: ort, klasse: 6) != nil)
        }
    }

    @Test func keinTeilregisterBeiDefektenDaten() {
        let quelle = Wortvergleich.daten
        #expect(Wortvergleich.lesen(quelle).count == 248)
        #expect(Wortvergleich.lesen("[]").isEmpty)
        #expect(Wortvergleich.lesen("[").isEmpty)
        for (alt, neu) in [
            ("FS1E.1.A.1.a", "FS1E.2.C.1.a"), ("FS1E.1.A.1.a", "unbekannt"),
            (#""wort":"touch""#, #""wort":"point""#), (#""sinn":"berühren""#, #""sinn":"sehen""#),
            (#""anderes":"point""#, #""anderes":" TOUCH ""#),
            (#""bedeutung":"zeigen""#, #""bedeutung":"berühren""#),
            (#""anderes":"point""#, #""anderes":"...""#),
            ("Zeige auf deine Nase, ohne sie zu berühren. Dann tippe sie an.", "Tipp")
        ] {
            let neuquelle = quelle.replacingOccurrences(of: alt, with: neu)
            #expect(neuquelle != quelle)
            #expect(Wortvergleich.lesen(neuquelle).isEmpty)
        }
    }

    @Test func beideSprachrichtungenBeidePositionenBeideAntworten() throws {
        var geprüft = 0
        for s in Lernstation.wortschatz {
            let p = try paar(s)
            for start in Sprachjournal.Richtung.allCases {
                for folge in 0..<8 {
                    var r = Bedeutungsrunde(p, start: start, folge: folge)
                    for nr in 1...2 {
                        let fremd = (start == .verstehen) == (nr == 1)
                        let erste = (folge.isMultiple(of: 2)) == (nr == 1)
                        let frage = erste ? (fremd ? p.wort : p.sinn) : (fremd ? p.anderes : p.bedeutung)
                        let ziel = erste ? (fremd ? p.sinn : p.wort) : (fremd ? p.bedeutung : p.anderes)
                        let beide = fremd ? [p.sinn, p.bedeutung] : [p.wort, p.anderes]
                        #expect(r.nummer == nr)
                        #expect(r.verstehen == fremd)
                        #expect(r.frage == frage)
                        #expect(r.rückmeldung == nil)
                        #expect(r.optionen.sorted() == beide.sorted())
                        let treffer = try #require(r.optionen.firstIndex(of: ziel))
                        var anders = r
                        anders.wählen(1 - treffer, bei: nr)
                        #expect(anders.rückmeldung == "Deine Wahl gehört zum anderen Ausdruck. Vergleiche beide.")
                        r.wählen(treffer, bei: nr)
                        #expect(r.rückmeldung == "Das passt zum Ausdruck.")
                        r.wechseln()
                        geprüft += 1
                    }
                }
            }
        }
        #expect(geprüft == 7936)
    }

    @Test func keinUeberspringenDoppeltippenOderVerspaetetesWaehlen() throws {
        let s = try #require(Lernstation.finden("FS1E.1.A.1.a"))
        var r = Bedeutungsrunde(try paar(s), start: .schreiben, folge: -1)
        r.wechseln()
        r.wählen(-1, bei: 1)
        r.wählen(2, bei: 1)
        r.wählen(1, bei: 2)
        #expect(r.nummer == 1)
        #expect(r.wahl == nil)
        r.wählen(1, bei: 1)
        r.wählen(0, bei: 1)
        #expect(r.wahl == 1)
        r.wechseln()
        r.wählen(0, bei: 1)
        #expect(r.nummer == 2)
        #expect(r.wahl == nil)
        r.wählen(0, bei: 2)
        let fertig = r
        r.wechseln()
        r.wählen(1, bei: 2)
        #expect(r == fertig)
    }

    @Test func hinweisNurBeiPassendemGegenwort() throws {
        for s in Lernstation.wortschatz {
            let p = try paar(s)
            for r in Sprachjournal.Richtung.allCases {
                let antwort = r == .verstehen ? p.bedeutung : p.anderes
                #expect(p.bedeutungshinweis("  " + antwort + "  ", richtung: r) == p.unterschied)
                #expect(p.bedeutungshinweis(r.erwartung(s), richtung: r) == nil)
                #expect(p.bedeutungshinweis("", richtung: r) == nil)
                #expect(p.bedeutungshinweis(antwort + " mein eigener Text", richtung: r) == nil)
                #expect(p.bedeutungshinweis(antwort + String(repeating: " ", count: 601), richtung: r) == nil)
            }
        }
    }

    @Test func ortOderAuswahlMitUndOhneAkzent() throws {
        let s = try #require(Lernstation.finden("FS2F.5.D.1.a"))
        let p = try paar(s)
        let r = Sprachjournal.Richtung.schreiben
        #expect(r.vergleich("Ou", mit: s) == .zeichen)
        #expect(p.bedeutungshinweis("Ou", richtung: r) == "«Où» mit Akzent fragt nach einem Ort. «Ou» verbindet zwei Möglichkeiten.")
        #expect(r.vergleich("Où", mit: s) == .gleich)
        #expect(p.bedeutungshinweis("Où", richtung: r) == nil)
    }

    @Test func andereFormulierungBleibtOffeneBeobachtung() throws {
        for (code, text) in [
            ("FS1E.2.C.1.a", "by the door"), ("FS1E.5.D.1.b", "at the door"),
            ("FS1E.1.A.1.a", "berühre"), ("FS1E.3.C.1.a", "noch einmal"),
            ("FS2F.5.C.2.c", "das Schiff"), ("FS2F.5.F.1.a", "ein Fahrrad"),
            ("FS2F.5.A.1.a", "um zwölf Uhr mittags")
        ] {
            let s = try #require(Lernstation.finden(code))
            let p = try paar(s)
            let r: Sprachjournal.Richtung = text.hasSuffix("door") ? .schreiben : .verstehen
            #expect(r.vergleich(text, mit: s) == .offen)
            #expect(p.bedeutungshinweis(text, richtung: r) != nil)
            #expect(p.bedeutungshinweis(text + " privat", richtung: r) == nil)
            #expect((p.anlass != nil) == text.hasSuffix("door"))
        }
    }

    @Test func beideDruckformenAllerKartenEinzelnBuchstabieren() throws {
        for karte in Lernstation.wortschatz {
            let p = try paar(karte)
            let a = try #require(p.buchstabieren(p.wort))
            let b = try #require(p.buchstabieren(p.anderes))
            #expect(a != b)
            #expect(a.components(separatedBy: ", ").count == p.wort.count)
            #expect(b.components(separatedBy: ", ").count == p.anderes.count)
            #expect(p.buchstabieren("") == nil)
            #expect(p.buchstabieren(p.wort + " eigene Antwort") == nil)
        }
    }

    @Test func akzentHoerbarInJederReihenfolgeOhneAufloesung() throws {
        let s = try #require(Lernstation.finden("FS2F.5.D.1.a"))
        let p = try paar(s)
        #expect(p.buchstabieren("Où") == "grosses O, U mit Accent grave.")
        #expect(p.buchstabieren("Ou") == "grosses O, U ohne Akzent.")
        #expect(p.buchstabieren("wo") == nil)
        #expect(p.buchstabieren("oder") == nil)
        for start in Sprachjournal.Richtung.allCases {
            for folge in 0..<8 {
                var r = Bedeutungsrunde(p, start: start, folge: folge)
                for nr in 1...2 {
                    let vorher = r
                    let ausdrücke = r.verstehen ? [r.frage] : r.optionen
                    for form in ausdrücke {
                        let ton = try #require(r.paar.buchstabieren(form))
                        #expect(ton.contains("mit Accent grave") == (form == "Où"))
                        #expect(ton.contains("ohne Akzent") == (form == "Ou"))
                    }
                    #expect(r == vorher)
                    #expect(r.rückmeldung == nil)
                    r.wählen(0, bei: nr)
                    r.wechseln()
                }
            }
        }
    }

    @Test func akzenteUndWortgrenzenEinzelnBenennen() throws {
        let formen = try Lernstation.wortschatz.flatMap { s -> [String] in
            let p = try paar(s)
            return try [p.wort, p.anderes].map { text in
                try #require(p.buchstabieren(text))
            }
        }
        for merkmal in ["Apostroph", "Leerzeichen", "Fragezeichen", "Bindestrich",
                        "Accent grave", "Accent aigu", "Zirkumflex", "Cedille"] {
            #expect(formen.contains { $0.contains(merkmal) })
        }
    }
}
