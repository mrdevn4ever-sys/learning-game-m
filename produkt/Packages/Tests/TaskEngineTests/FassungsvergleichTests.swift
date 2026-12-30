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

    @Test func kurzeEnglischeVerneinungInBeidenRichtungen() throws {
        for (a, b) in [("We swim.", "We don’t swim."), ("It is dry.", "It ISN'T dry."),
                       ("I can sing.", "I cannot sing."), ("I can sing.", "I canʼt sing."),
                       ("They were late.", "They weren’t late."), ("Go!", "«Don't» go!")] {
            for (alt, neu) in [(a, b), (b, a)] {
                let v = try #require(Fassungsvergleich(alt, neu))
                #expect(v.stellen.map(\.art) == [.verneinung])
            }
        }
    }

    @Test func keineNeueVerneinungBeiApostrophwechselOderLangform() throws {
        for (a, b) in [("We don't go.", "We don’t go."), ("I can't go.", "I can not go."),
                       ("I did not go.", "I didn't go."), ("He is here.", "He's here."),
                       ("A red dot.", "A red donut."), ("Le livre", "Le livre dont je parle"),
                       ("Das ist neu.", "Das ist nichtig.")] {
            let v = try #require(Fassungsvergleich(a, b))
            #expect(!v.stellen.isEmpty && !v.stellen.contains { $0.art == .verneinung })
        }
    }

    @Test func franzoesischeSignalwoerterOhneUrteilUeberDenSinn() throws {
        for (a, b) in [("Il a un chat.", "Il n’a aucun chat."), ("Je vois tout.", "Je ne vois rien."),
                       ("Oui, merci.", "Non, merci."), ("Il a faim.", "Il n'a pas faim."),
                       ("Il marche.", "Il ne marche jamais.")] {
            let v = try #require(Fassungsvergleich(a, b))
            #expect(v.stellen.contains { $0.art == .verneinung })
        }
        for b in ["Une personne arrive.", "Encore plus de soleil.", "Le passage est libre."] {
            let v = try #require(Fassungsvergleich("Bonjour.", b))
            #expect(!v.stellen.contains { $0.art == .verneinung })
        }
    }

    @Test func rechenzeichenZwischenZahlenUndDoppelpunktInDerRede() throws {
        for zeichen in [":", "×", "·", "∙", "⋅", "*", "x", "÷", "≤", "≥", "≠", "≈"] {
            let v = try #require(Fassungsvergleich("8 2", "8 " + zeichen + " 2"))
            #expect(v.stellen.map(\.art) == [.zahl])
        }
        for (a, b) in [("8 : 2", "8 × 2"), ("8 : 2", "8 · 2"), ("8 : 2", "8 2")] {
            let v = try #require(Fassungsvergleich(a, b))
            #expect(v.stellen.map(\.art) == [.zahl])
        }
        for (a, b) in [("Lies : Hallo", "Lies ! Hallo"), ("x", "X"), ("Hallo!", "Hallo:")] {
            let v = try #require(Fassungsvergleich(a, b))
            #expect(!v.stellen.contains { $0.art == .zahl })
        }
    }

    @Test func vierzehnTextpaareZeigenJeweilsEinePassendeAenderung() throws {
        var fragen = Set<String>(), texte = Set<String>(), tipps = Set<String>()
        for art in Fassungsvergleich.Art.allCases {
            for jung in [true, false] {
                let p = Änderungsprobe.beispiel(art, jung)
                let v = try #require(Fassungsvergleich(p.vorher, p.nachher))
                #expect(v.stellen.map(\.art) == [art])
                #expect(p.antwort.lowercased() != p.anders.lowercased())
                #expect(p.frage.hasSuffix("?"))
                #expect(p.weiter.hasSuffix("?"))
                for text in [p.vorher, p.nachher, p.frage, p.tipp, p.bild, p.antwort, p.anders, p.grund, p.weiter] {
                    #expect(text.trimmingCharacters(in: .whitespacesAndNewlines) == text)
                    #expect(!text.isEmpty && text.count <= 175)
                    #expect(!text.contains("://") && !text.contains("@"))
                }
                fragen.insert(p.frage)
                texte.insert(p.vorher)
                texte.insert(p.nachher)
                tipps.insert(p.tipp)
                tipps.insert(p.bild)
            }
        }
        #expect(fragen.count == 14)
        #expect(texte.count == 28)
        #expect(tipps.count == 28)
    }

    @Test func jederEinstiegHatEinZweitesPaarOhneAlteHilfe() throws {
        for art in Fassungsvergleich.Art.allCases {
            for klasse in 1...6 {
                var erste = Änderungsprobe(art: art, klasse: klasse)
                #expect(erste.jung == (klasse <= 2))
                erste.helfen()
                #expect(erste.anderesBeispiel() == nil)
                erste.zeigen()
                let zweite = try #require(erste.anderesBeispiel())
                #expect(zweite.art == erste.art && zweite.jung != erste.jung)
                #expect(zweite.vorher != erste.vorher && zweite.nachher != erste.nachher)
                #expect(zweite.stand == .bereit && zweite.hilfen == 0)
                #expect(zweite.vergleich == nil && zweite.weiter == nil && zweite.meldung == nil)
                #expect(!zweite.hörtext.contains(erste.vorher))
            }
        }
    }

    @Test func denkfrageUndZweiteHilfeErhaltenDenEigenenVersuch() {
        for art in Fassungsvergleich.Art.allCases {
            for jung in [true, false] {
                let paar = Änderungsprobe.beispiel(art, jung)
                for zuerst in [true, false] {
                    var p = Änderungsprobe(art: art, jung: jung, zuerst: zuerst)
                    let anfang = p
                    p.wählen(-1)
                    p.wählen(2)
                    #expect(p == anfang)
                    #expect(!p.hörtext.contains(paar.grund))
                    #expect(!p.hörtext.contains(paar.tipp) && !p.hörtext.contains(paar.bild))
                    #expect(p.hörtext.contains(paar.antwort) && p.hörtext.contains(paar.anders))
                    if let lesehilfe = paar.lesehilfe { #expect(p.hörtext.contains(lesehilfe)) }
                    let auswahl = p.auswahl
                    p.wählen(zuerst ? 1 : 0)
                    #expect(p.stand == .nochmals && p.vergleich == nil && p.weiter == nil)
                    #expect(p.meldung != nil && !p.hörtext.contains(paar.grund))
                    p.helfen()
                    #expect(p.hörtext.contains(paar.tipp) && !p.hörtext.contains(paar.bild))
                    p.helfen()
                    p.helfen()
                    #expect(p.hilfen == 2 && p.hörtext.contains(paar.bild))
                    #expect(p.auswahl == auswahl && !p.hörtext.contains(paar.grund))
                    p.wählen(zuerst ? 0 : 1)
                    #expect(p.stand == .gefunden && p.hörtext.contains(paar.grund))
                    #expect(p.weiter == paar.weiter && p.hörtext.contains(paar.weiter))
                    let ende = p
                    p.zeigen()
                    p.wählen(zuerst ? 1 : 0)
                    #expect(p == ende)
                }
            }
        }
    }

    @Test func vorgezeigteLoesungBleibtVonEinerWahlGetrennt() {
        for art in Fassungsvergleich.Art.allCases {
            for jung in [true, false] {
                var p = Änderungsprobe(art: art, jung: jung, zuerst: true)
                var direkt = p
                direkt.wählen(0)
                #expect(direkt.stand == .gefunden && direkt.hilfen == 0)
                p.zeigen()
                #expect(p.stand == .gezeigt && p.vergleich == direkt.vergleich)
                #expect(p.meldung != direkt.meldung)
                let gezeigt = p
                p.helfen()
                p.wählen(0)
                #expect(p == gezeigt && p.hilfen == 0)
            }
        }
    }

    @Test func wederFreitextNochSkizzeGelangtInDieBeispielhilfe() throws {
        for k in [Reisekanton.luzern, .bern] {
            var b = Hausblatt(kanton: k, klasse: 3)
            b.weg = "Das Zauberboot kommt."
            b.fassung = "Das Zauberboot kommt nicht."
            b.skizze = Data([1, 2])
            let alt = b
            let stelle = try #require(b.änderungen?.stellen.first)
            #expect(stelle.art == .verneinung)
            var p = Änderungsprobe(art: stelle.art, klasse: b.klasse)
            p.helfen()
            p.helfen()
            p.zeigen()
            #expect(!p.hörtext.contains("Zauberboot"))
            #expect(b == alt)
            b.fassung = "Mein Passwort ist blau."
            #expect(b.hinweis == .privat && b.änderungen == nil)
        }
    }
}
