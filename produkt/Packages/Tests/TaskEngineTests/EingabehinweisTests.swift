import Foundation
import Testing
@testable import TaskEngine

struct EingabehinweisTests: Stationsprobe {
    private func station(_ code: String) throws -> Lernstation {
        try #require(Lernstation.finden(code))
    }

    private func paare(_ code: String, _ links: [String], _ rechts: [String], offen: [String]) throws {
        let s = try station(code)
        for (index, wörter) in [links, rechts].enumerated() {
            for wort in wörter {
                #expect(s.vergleichen(wort) == .erkannt(.wort(index)), "\(code) · \(wort)")
                #expect(s.lesen(wort) == s.lesen(s.antworten[index]))
            }
        }
        for wort in offen {
            #expect(s.lesen(wort) == nil, "\(code) · \(wort)")
            guard case .offen(let h) = s.vergleichen(wort) else {
                Issue.record("Unerwartete Wertung für \(code)")
                continue
            }
            #expect(h.text.contains("bleibt offen"))
        }
    }

    @Test func plusUndMinusMitUndOhneLeerstellen() throws {
        try paare("MA.1.A.1.b", ["3+2=5"], ["3-2=1", "3−2 = 1"], offen: ["3+2=1", "1", "3--2=1"])
        try paare("MA.1.A.1.d", ["15:5", "15 / 5", "15÷5"], ["15-5"], offen: ["1 5:5", "15:0", "15:5=0"])
        try paare("MA.1.A.3.d", ["631-285=346"], ["631-285=356"], offen: ["631-285", "631-285=3 46"])
        try paare("MA.1.A.4.c", ["26+53=79"], ["26+27=53"], offen: ["26+27=79", "26 +\n27 = 53"])
        try paare("MA.1.C.1.b", ["6+2=8"], ["6+8=14"], offen: ["2+6=8", "6+2"])
    }

    @Test func malzeichenUndReihenfolge() throws {
        try paare("MA.1.A.4.f", ["8×46", "8*46", "8 x 46"], ["8*23"], offen: ["846", "8×4 6"])
        try paare("MA.1.B.2.c", ["3+7"], ["7+7+7"], offen: ["7+77", "3*7"])
        try paare("MA.1.B.2.d", ["7×8=56"], ["7x56=392"], offen: ["7*8=392", "7 8=56"])
        try paare("MA.1.C.1.d", ["4x8"], ["8*6"], offen: ["6*8", "8*6 oder 4*8"])
        try paare("MA.1.C.2.d", ["5+2"], ["5×2"], offen: ["5 2", "5*2?"])
    }

    @Test func variableUndMalzeichenBleibenGetrennt() throws {
        try paare("MA.1.C.2.h", ["2x+12", "2*x+12", "2 × x + 12", "12+2x", "12+x*2", "x+x+12"], ["2x+6", "2·x+6", "6+x+x", "6+2x"],
                  offen: ["2*+12", "2X+12", "2×+12", "2xx+12", "2(x+6)", "12+2", "12+x", "12+2x+6", "2x+1 2", "2x+12=16"])
    }

    @Test func anteileUndNenner() throws {
        try paare("MA.1.C.2.g", ["½", "1/2", "4/8", "0.5", "die Hälfte"], ["5/8", "10/16", "⅝", "5⁄8", "fünf Achtel", "0,625"],
                  offen: ["58", "5/", "5/0", "5/8 oder 1/2", "-5/-8", "5000000/8000000", "nicht fünf Achtel", "0,625.0", "0.625 oder 0.5"])
        try paare("MA.1.C.1.g", ["⅙", "2/12", "ein Sechstel"], ["⅓", "2 / 6", "ein Drittel"], offen: ["0,167", "0,16667", "1/0", "0/0", "1//6"])
        try paare("MA.1.A.3.f", ["¼", "3/12", "0,25", "zwei Achtel"], ["⅜", "6/16", "0,375", "0.3750", "drei Achtel"], offen: ["0,37", "2/0", "3,8", "3/8m"])
        let s = try station("MA.1.C.2.g")
        #expect(s.vergleichen("5/000") == .offen(.nullUnten))
        #expect(s.vergleichen("5/3") == .offen(.bruch))
    }

    @Test func koordinatenUndEinheiten() throws {
        try paare("MA.2.C.4.d", ["(2,7)"], ["( 5 , 4 )"], offen: ["2,7", "(7,2)", "(2,7,5)"])
        try paare("MA.2.C.4.f", ["(4,7)", "(4, 7)"], ["(7,4)"], offen: ["4,7", "4.7", "47", "(4,-7)"])
        try paare("MA.3.A.1.h", ["cm^2", "Quadratzentimeter"], ["Zentimeter"], offen: ["CM", "cm3", "15 cm²"])
    }

    @Test func zahlenhinweisOhneUmdeutung() throws {
        let s = try station("MA.1.A.1.c")
        #expect(s.vergleichen("58") == .erkannt(.zahl(.passend)))
        #expect(s.vergleichen("35") == .erkannt(.zahl(.gegenwert)))
        #expect(s.vergleichen("0") == .erkannt(.zahl(.anderer)))
        #expect(s.vergleichen("58 cm") == .offen(.ohneEinheit))
        #expect(s.vergleichen("5 8") == .offen(.trennung))
        #expect(s.vergleichen("5,8.0") == .offen(.trennung))
        let stühle = try station("MA.1.A.3.c")
        for rechnung in ["6x5", "6 x 5", "6X5", "6×5", "6*5"] {
            #expect(stühle.vergleichen(rechnung) == .offen(.ergebnis))
        }
        #expect(stühle.vergleichen("6x5 cm") == .offen(.ohneEinheit))
        #expect(stühle.vergleichen("30") == .erkannt(.zahl(.passend)))
        #expect(s.vergleichen("50+8") == .offen(.ergebnis))
        #expect(s.vergleichen("3/4") == .offen(.ergebnis))
        #expect(s.vergleichen("  \n") == .offen(.leer))
        #expect(s.vergleichen(String(repeating: "0", count: 601)) == .offen(.länge))
    }

    @Test func wortUndGrossesI() throws {
        try paare("FS1E.5.E.2.a", ["i"], ["I"], offen: ["l", "ich", "I oder i"])
        try paare("FS2E.2.B.1.b", ["salad"], ["soup"], offen: ["Salat", "salad and soup", "SALAD"])
    }

    @Test func fremdsprachigeAntwortenMitGegenproben() throws {
        let paare = [
            ("FS1E.3.A.1.b", "It is blue.", "It is new."),
            ("FS2E.3.A.1.b", "Yes, it is your turn.", "Yes, it is my turn."),
            ("FS2E.3.A.1.c", "Yes, I will add the names.", "Yes, I will draw the map."),
            ("FS2F.3.C.1.b", "Ça s'appelle comment ?", "Ça coûte combien ?"),
            ("FS2F.3.C.1.b", "Comment est-ce que ça s’appelle ?", "Comment est-ce que ca s’appelle ?"),
            ("FS2F.3.A.1.c", "Reste-t-il deux places ?", "Reste-t-il deux minutes ?"),
            ("FS1F.6.C.1.c", "Votre fête a lieu quand ?", "Votre fête a lieu où ?")
        ]
        for (code, richtig, fremd) in paare {
            let s = try station(code)
            #expect(s.vergleichen(richtig) == .erkannt(.umschreibung))
            #expect(s.lesen(fremd) == nil)
            #expect(s.lesen("Non, " + richtig) == nil)
            #expect(s.lesen(String(richtig.dropLast())) == nil)
            let ort = try #require(s.kanton)
            let id = ID(code, ort, 1)
            var h = Lernreise()
            let eingestellt = h.anwenden(.profil(ort, s.klasse), zeit: 99)
            try #require(eingestellt)
            try vorbereiten(&h, id, s)
            try setze(&h, id, .zurFrageV3)
            let e = try #require(s.lesen(richtig))
            try setze(&h, id, .abgeben(e))
            let b = try #require(h.stationen.letzter(ort, code))
            #expect(b.passt)
            #expect(b.art == "Andere passende Formulierung")
        }
        let französisch = try station("FS1F.6.C.1.c")
        #expect(französisch.vergleichen("Quand a lieu votre fete ?") == .offen(.schreibung))
    }

    @Test func lesartenAllerStationenUndJedesAntwortpaars() throws {
        var gezählt = 0
        var codes = Set<String>()
        for ort in Reisekanton.allCases {
            for klasse in 1...6 {
                for fach in ort.fächer(stufe: klasse) {
                    for s in Lernstation.angebot(ort, klasse, fach: fach) {
                        gezählt += 1
                        codes.insert(s.code)
                        for (i, wort) in s.antworten.enumerated() {
                            let e: Lernstation.Eingabe = s.zahlenfrage
                                ? .zahl(i == s.richtig ? .passend : .gegenwert) : .wort(i)
                            #expect(s.vergleichen(wort) == .erkannt(e))
                        }
                        for wort in s.varianten ?? [] {
                            #expect(s.vergleichen(wort) == .erkannt(.umschreibung))
                        }
                        guard case .offen(let grund) = s.vergleichen("Eigene Idee Testfall 98765") else {
                            Issue.record("Unbekannte Eingabe gewertet bei \(s.code)")
                            continue
                        }
                        #expect(!grund.text.contains("98765"))
                        #expect(grund.text.contains("bleibt offen"))
                        #expect(s.vergleichen("") == .offen(.leer))
                    }
                }
            }
        }
        #expect(gezählt == 2562)
        #expect(codes.count == 1405)
    }

    @Test func wortlautUndWochentageOhneUnnoetigeErmahnung() throws {
        let beispiele = [
            ("deutsch-6-sicht-v1", "Vermutlich.", "vermutlich"),
            ("englisch-5-days-zusatz", "am Mittwoch", "Mi."),
            ("englisch-6-ausnahme-v1", "Am Freitag!", "am fr."),
            ("franzoesisch-6-verneinung-v1", "am Sonntagmorgen", "am So."),
            ("nmg-5-versuch-v1", "am Dienstag.", "am Di."),
            ("bne-3-verpackung-v1", "am  Dienstag", "di"),
            ("informatik-4-daten-v1", "Wald.txt.", "wald.txt")
        ]
        for (id, ausgeschrieben, vergleich) in beispiele {
            let f = try #require(Freifrage.finden(id))
            guard case .erkannt(let b) = f.prüfen(ausgeschrieben) else {
                Issue.record("Anerkannte Form fehlt bei \(id)")
                continue
            }
            #expect(b.passt)
            #expect(f.schreibvergleich(ausgeschrieben) == nil)
            #expect(f.schreibvergleich(vergleich) != nil)
            #expect(f.schreibvergleich("nicht " + ausgeschrieben) == nil)
        }
    }

    @Test func fluegelUndSonntagMitVerneinungen() throws {
        for (id, wörter) in [
            ("nmg-4-vergleich-v2", ["die Länge der beiden Flügel", "die Länge beider Flügel"]),
            ("franzoesisch-6-verneinung-v1", ["Sonntagvormittag", "am Sonntagvormittag"])
        ] {
            let f = try #require(Freifrage.finden(id))
            for wort in wörter {
                guard case .erkannt(let b) = f.prüfen(wort) else {
                    Issue.record("Nicht erkannt bei \(id)")
                    continue
                }
                #expect(b.passt)
                #expect(f.schreibvergleich(wort) == nil)
                #expect(f.prüfen("nicht " + wort) == .offen)
                #expect(f.prüfen(wort + " oder etwas anderes") == .offen)
            }
        }
    }

    @Test func kiwifeldBleibtOffenUndZeigtDiePasslinie() throws {
        let frage = try #require(Freifrage.finden("sport-5-taktik-v1"))
        for wort in ["Kiwi", "Feld Kiwi.", "bei Kiwi", "das Feld Kiwi"] {
            #expect(frage.prüfen(wort) == .offen)
            let text = try #require(frage.eingabehinweis(wort))
            #expect(text.contains("Linie") && !text.contains("Birne"))
            #expect(frage.prüfen(wort) == .offen)
        }
        #expect(frage.eingabehinweis("Nicht Kiwi")?.contains("Linie dorthin") != true)
        guard case .erkannt(let b) = frage.prüfen("Apfel") else {
            Issue.record("Gegenbeispiel fehlt")
            return
        }
        #expect(!b.passt)
    }
}
