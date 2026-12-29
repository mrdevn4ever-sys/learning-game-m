import Foundation
import Testing
@testable import TaskEngine

struct FassungsvergleichTests {
    @Test func mehrereAenderungenMitGetrenntenPositionen() throws {
        let v = try #require(Fassungsvergleich("Das Boot ist nicht rot. Es hat 2 Segel.",
                                               "Das neue Boot ist rot! Es hat 3 Segel."))
        #expect(v.stellen.map(\.art) == [.ergänzt, .verneinung, .zahl])
        #expect(v.stellen.map(\.altAb) == [2, 4, 8])
        #expect(v.stellen.map(\.neuAb) == [2, 5, 8])
        #expect(v.stellen[0].altOrt == "Lücke nach Wort 1")
        #expect(v.stellen[1].vorher == ["nicht", "rot."])
        #expect(v.stellen[1].nachher == ["rot!"])
        #expect(v.stellen[1].altOrt == "Wörter 4 bis 5")
    }

    @Test func siebenArtenUndVierzehnAuftraegeOhneTextImSprechhinweis() throws {
        let fälle: [(String, String, Fassungsvergleich.Art)] = [
            ("Boot", "das Boot", .ergänzt), ("das Boot", "Boot", .entfernt),
            ("Das Velo", "Das Rad", .ausgetauscht), ("Velo", "velo", .grossKlein),
            ("Du kommst.", "Du kommst?", .satzzeichen), ("rot", "nicht rot", .verneinung),
            ("3 km", "4 km", .zahl), ("Es sind 3.", "Es sind 3?", .satzzeichen),
            ("Es sind 3,4.", "Es sind 34.", .zahl), ("3:4", "34", .zahl),
            ("Es sind 3.5!", "Es sind 35!", .zahl), ("3 < 4", "3 > 4", .zahl)
        ]
        for (a, b, art) in fälle {
            let v = try #require(Fassungsvergleich("Zauberfrosch " + a, "Zauberfrosch " + b))
            try #require(v.stellen.count == 1)
            #expect(v.stellen[0].art == art)
            #expect(!v.stellen[0].hörtext.contains("Zauberfrosch"))
            #expect(!v.stellen[0].hörtext.contains("Velo"))
        }
        #expect(Set(Auftragswort.allCases.map(\.überarbeiten)).count == 14)
        #expect(Set(Fassungsvergleich.Art.allCases.map(\.frage)).count == 7)
        #expect(Set(Fassungsvergleich.Art.allCases.map(\.beispiel)).count == 7)
    }

    @Test func jedeMeldungBleibtBeimTextschutzAus() throws {
        var blatt = Hausblatt(kanton: .luzern, klasse: 1)
        blatt.weg = "Das Boot."
        for (text, art) in [("Jemand tut mir weh.", Hausblatt.Hinweis.hilfe),
                            ("Mein Passwort ist blau.", .privat), (String(repeating: "a", count: 601), .zuLang)] {
            blatt.fassung = text
            #expect(blatt.hinweis == art)
            #expect(blatt.vergleich == nil && blatt.änderungen == nil)
            blatt.fassung = "Das rote Boot."
            blatt.auftrag = text
            #expect(blatt.vergleich == nil && blatt.änderungen == nil)
            blatt.auftrag = ""
        }
        var gemischt = blatt
        gemischt.weg = "Jemand tut mir weh."
        for anzahl in [601, 3000] {
            gemischt.fassung = String(repeating: "a", count: anzahl)
            #expect(gemischt.hinweis == .hilfe)
            #expect(gemischt.änderungen == nil && gemischt.vergleich == nil)
            swap(&gemischt.weg, &gemischt.fassung)
            #expect(gemischt.hinweis == .hilfe)
            swap(&gemischt.weg, &gemischt.fassung)
        }
        let vor = blatt
        #expect(blatt.änderungen?.stellen.first?.nachher == ["rote"])
        #expect(blatt == vor)
        let neu = try JSONDecoder().decode(Hausblatt.self, from: JSONEncoder().encode(blatt))
        #expect(neu.änderungen == blatt.änderungen)
    }

    @Test func leerzeichenGrenzenUndGleicheWoerter() throws {
        let v = try #require(Fassungsvergleich("Gru\u{308}n und gelb", " Grün\nund\tgelb "))
        #expect(v.stellen.isEmpty)
        let viele = String(repeating: "a ", count: 300)
        let lang = try #require(Fassungsvergleich(viele, String(repeating: "b ", count: 300)))
        #expect(lang.alteZahl == 300 && lang.neueZahl == 300 && lang.stellen.count == 1)
        #expect(Fassungsvergleich(viele + "c", "a") == nil)
        #expect(Fassungsvergleich("a", "  ") == nil)
        #expect(Fassungsvergleich("a", "a" + String(repeating: "\u{301}", count: 1300)) == nil)
    }

    @Test func ausDenStellenLaesstSichDieZweiteFassungWiederherstellen() throws {
        let alphabet = ["a", "b", "a", "c", "a", "b", "d"]
        for anfang in 0..<7 {
            for länge in 1...7 {
                let a = (0..<länge).map { alphabet[(anfang + $0) % 7] }
                for n in 1...7 {
                    let b = (0..<n).map { alphabet[(n + 7 - $0) % 7] }
                    let v = try #require(Fassungsvergleich(a.joined(separator: " "), b.joined(separator: " ")))
                    var wieder = a
                    for s in v.stellen.reversed() {
                        let von = s.altAb - 1
                        let bis = von + s.vorher.count
                        #expect(Array(wieder[von..<bis]) == s.vorher)
                        wieder.replaceSubrange(von..<bis, with: s.nachher)
                    }
                    #expect(wieder == b)
                }
            }
        }
    }
}
