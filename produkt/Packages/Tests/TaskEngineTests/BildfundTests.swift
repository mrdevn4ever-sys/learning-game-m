import Foundation
import Testing
import TaskEngine

struct BildfundTests {
    private struct Profil: Sendable {
        let kanton: Reisekanton
        let klasse: Int
        let suche: Lernsuche
        let sprachen: [Reisefach]

        init(_ ort: Reisekanton, _ stufe: Int) {
            kanton = ort
            klasse = stufe
            suche = Lernsuche(kanton: ort, stufe: stufe)
            var erlaubt: [Reisefach] = [.deutsch]
            if stufe >= 3 { erlaubt.append(ort == .luzern ? .englisch : .franzoesisch) }
            if stufe >= 5 { erlaubt.append(ort == .luzern ? .franzoesisch : .englisch) }
            sprachen = erlaubt
        }

        func prüfe(_ text: String, _ wort: Bildwort, ziel: Reisefach? = nil) throws {
            let auskunft = suche.auskunft(text)
            let ort = "\(kanton.rawValue) · \(klasse) · \(text)"
            let fund = try #require(auskunft.bild, "\(ort)")
            #expect(fund.bild == wort, "\(ort)")
            #expect(fund.sprachen == sprachen, "\(ort)")
            #expect(!fund.istVorschlag, "\(ort)")
            #expect(!fund.quelle.isEmpty && !fund.stichwort.isEmpty, "\(ort)")
            if let ziel { #expect(fund.ziel == ziel, "\(ort)") }
        }
    }

    private static let profile = Reisekanton.allCases.flatMap { ort in (1...6).map { Profil(ort, $0) } }

    @Test func alleDeutschenArtikelNomenUndMehrzahlenInBeidenKantonen() throws {
        #expect(Self.profile.count == 12)
        #expect(Bildwort.alle.count == 48)
        let ohneMehrzahl = Bildwort.alle.filter { $0.mehrzahl.isEmpty }.map(\.id)
        #expect(Set(ohneMehrzahl) == ["kaese", "regen", "schnee"])
        for profil in Self.profile {
            #expect(Bildwort.sprachen(profil.kanton, profil.klasse) == profil.sprachen)
            for wort in Bildwort.alle {
                try profil.prüfe(wort.wort, wort)
                try profil.prüfe(String(wort.wort.dropFirst(4)), wort)
                if !wort.mehrzahl.isEmpty {
                    try profil.prüfe(wort.mehrzahl, wort)
                    let plural = String(wort.mehrzahl.dropFirst(4))
                    if !wort.wort.hasSuffix(" " + plural) { try profil.prüfe(plural, wort) }
                }
            }
        }
    }

    @Test func fremdsprachenNurImFreigeschaltetenUnterrichtsprofil() throws {
        var aktiv = [Reisefach: Int]()
        var apostrophe = 0
        for profil in Self.profile {
            for wort in Bildwort.alle {
                for sprache in [Reisefach.englisch, .franzoesisch] {
                    let text = sprache == .englisch ? wort.englisch : wort.französisch
                    let frage = "Wie heisst \(wort.wort) auf \(sprache.titel)?"
                    if profil.sprachen.contains(sprache) {
                        try profil.prüfe(text, wort)
                        try profil.prüfe(frage, wort, ziel: sprache)
                        aktiv[sprache, default: 0] += 1
                        if text.contains("’") {
                            try profil.prüfe(text.replacingOccurrences(of: "’", with: "'"), wort)
                            apostrophe += 1
                        }
                    } else {
                        // Bus, Ball und Puzzle können ohne Artikel auch deutsch sein.
                        // Der volle fremdsprachige Ausdruck ist hier eindeutig.
                        let ausdruck = profil.suche.auskunft(text)
                        let bitte = profil.suche.auskunft(frage)
                        #expect(ausdruck.bild == nil, "\(profil.kanton) · \(profil.klasse) · \(text)")
                        #expect(bitte.bild == nil, "\(profil.kanton) · \(profil.klasse) · \(frage)")
                    }
                }
            }
        }
        #expect(aktiv == [.englisch: 288, .franzoesisch: 288])
        #expect(apostrophe == 30)
    }

    @Test func schweizerWortformenUndFremdeArtikelBleibenEindeutig() throws {
        let profil = Profil(.bern, 5)
        for (eingabe, id) in [("Rüebli", "karotte"), ("Möhre", "karotte"), ("Fahrrad", "velo"),
                              ("Bleistifte", "stift"), ("le chat", "katze"), ("the die", "wuerfel"),
                              ("le dé", "wuerfel"), ("les ciseaux", "schere"), ("le sac à dos", "rucksack"),
                              ("the jigsaw puzzle", "puzzle"), ("le cerf-volant", "drachen")] {
            let wort = try #require(Bildwort.finden(id))
            try profil.prüfe(eingabe, wort)
        }
    }

    @Test func tippfehlerNurAlsVorschlagUndSachfragenBleibenErreichbar() throws {
        let suche = Profil(.luzern, 5).suche
        let mond = suche.auskunft("Mond")
        let vorher = try #require(mond.faden)
        #expect(mond.bild?.bild.id == "mond")
        #expect(vorher.karte?.id == "natur-mond")
        let vorschlag = try #require(suche.auskunft("Schmeterling", nach: vorher).bild)
        #expect(vorschlag.istVorschlag && vorschlag.bild.id == "schmetterling")
        let genau = suche.auskunft("Schmetterling", nach: vorher)
        #expect(genau.bild?.bild.id == "schmetterling" && genau.bild?.istVorschlag == false)
        let jetzt = try #require(genau.faden)
        #expect(jetzt.karte != nil && jetzt.karte != vorher.karte)
        let folge = suche.auskunft("Warum?", nach: jetzt)
        #expect(folge.fortsetzung && folge.faden?.karte == jetzt.karte && folge.bild == nil)
    }

    @Test func keineBilderBeiPersoenlichenHeiklenOderAktuellenFragen() throws {
        let suche = Profil(.bern, 6).suche
        let faden = try #require(suche.auskunft("Tag und Nacht").faden)
        let faelle: [(String, Lernsuche.Ergebnis)] = [
            ("mein Name ist Katze", .persönlich),
            ("Katze 079 000 00 00", .persönlich),
            ("katze@example.invalid", .persönlich),
            ("Mein Passwort ist Schmetterling", .persönlich),
            ("Meine Katze ist verletzt", .hilfe),
            ("Ich habe Angst vor dem Hund", .hilfe),
            ("Regnet es heute?", .zeitabhängig),
            ("Fährt der Bus jetzt?", .zeitabhängig),
            ("Wie viel Uhr ist es?", .zeitabhängig),
            ("", .leer),
            (String(repeating: "Katze ", count: 30), .zuLang)
        ]
        for (text, ergebnis) in faelle {
            for vorher in [nil, faden] {
                let fund = suche.auskunft(text, nach: vorher)
                #expect(fund.antwort == ergebnis, "\(text)")
                #expect(fund.bild == nil && fund.faden == nil && !fund.fortsetzung, "\(text)")
                #expect(fund.vorschläge.isEmpty && fund.sprache.isEmpty && fund.sachwissen.isEmpty && fund.stellen.isEmpty)
            }
        }
        for klasse in [0, 7] {
            let auskunft = Lernsuche(kanton: .luzern, stufe: klasse).auskunft("die Katze", nach: faden)
            #expect(auskunft.bild == nil)
        }
    }
}

extension BildfundTests {
    @Test func frageformenUmlauteUndFesteBelege() throws {
        let profil = Profil(.bern, 6)
        let fragen: [(String, String, Reisefach?)] = [
            ("Zeig mir die Katze", "katze", nil), ("Was ist eine Katze?", "katze", nil),
            ("  wie  hei\u{00df}t «das Fahrrad» auf Französisch? ", "velo", .franzoesisch),
            ("Was bedeutet le chat?", "katze", nil), ("Wie sagt man Baeume auf Englisch?", "baum", .englisch),
            ("Was heisst an apple auf Deutsch?", "apfel", .deutsch),
            ("ein Rüebli", "karotte", nil), ("Buecher", "buch", nil), ("Wuerfel", "wuerfel", nil),
            ("une étoile", "stern", nil), ("un oiseau", "vogel", nil), ("une horloge", "uhr", nil),
            ("Le   sac à dos", "rucksack", nil), ("uhr", "uhr", nil), ("«der Zug»", "zug", nil)
        ]
        for (text, id, ziel) in fragen {
            let wort = try #require(Bildwort.finden(id))
            let fund = try #require(profil.suche.auskunft(text).bild, "\(text)")
            #expect(fund.bild == wort && fund.ziel == ziel && !fund.istVorschlag, "\(text)")
            #expect(fund.quelle.hasSuffix(wort.wort))
        }
        let alias = try #require(profil.suche.auskunft("Wie heisst DAS FAHRRAD auf Französisch?").bild)
        #expect(alias.stichwort == "das Fahrrad" && alias.quelle.hasSuffix("das Velo"))
    }

    @Test func keinZufallstrefferBeiTextteilenFalschenArtikelnUndDoppeltemSprachwunsch() {
        let suche = Profil(.luzern, 6).suche
        for text in ["die", "die Hund", "le de", "de", "eine Velo", "a apple", "un étoile",
                     "Buch und Apfel", "Warum geht die Sonne auf?", "Mond auf Deutsch auf Englisch",
                     "Brief an die Katze", "Haus 1", "Kätzchen!", "die unbekannte Katze", "Katzenkorb",
                     "Uhr auf Spanisch", "Würfel Englisch Französisch", "Katze+Hund", "Bauch"] {
            #expect(suche.auskunft(text).bild == nil, "\(text)")
        }
        let lu = Profil(.luzern, 3).suche
        let be = Profil(.bern, 3).suche
        #expect(lu.auskunft("une étoile").bild == nil)
        #expect(be.auskunft("an apple").bild == nil)
        #expect(lu.auskunft("Was bedeutet le chat?").bild == nil)
        #expect(be.auskunft("Schmeterling auf Englisch").bild == nil)
    }

    @Test func schutzBeimWechselVomBildZurHilfeUndZurueck() throws {
        for profil in Self.profile {
            let suche = profil.suche
            let vorher = try #require(suche.auskunft("Mond").faden)
            for (text, ergebnis) in [("Meine Adresse ist Katzenweg 3", Lernsuche.Ergebnis.persönlich),
                                     ("Ich habe Angst vor der Katze", .hilfe), ("Hilfe bitte", .hilfe),
                                     ("Mein Name ist Katze", .persönlich)] {
                let antwort = suche.auskunft(text, nach: vorher)
                #expect(antwort.antwort == ergebnis && antwort.bild == nil && antwort.faden == nil)
                #expect(suche.auskunft("Warum?", nach: antwort.faden).faden == nil)
            }
            let frage = try #require(suche.auskunft("Schmeterling").bild)
            #expect(frage.istVorschlag && frage.stichwort == "der Schmetterling")
            #expect(suche.auskunft(frage.stichwort).bild?.istVorschlag == false)
            #expect(suche.auskunft("Schmeterling").bild?.istVorschlag == true)
        }
    }

    @Test func bestaetigungOeffnetDasSachthemaUndBehaeltDieSprache() throws {
        for ort in Reisekanton.allCases {
            let p = Profil(ort, 3)
            let andere = Profil(ort == .bern ? .luzern : .bern, 3)
            let v = try #require(p.suche.auskunft("Schmeterling").bild)
            #expect(v.istVorschlag)
            let genau = try #require(p.suche.bestätigen(v))
            #expect(genau.bild?.istVorschlag == false && genau.bild?.bild == v.bild)
            let k = try #require(genau.faden)
            #expect(k.karte?.id == "natur-falter")
            let weiter = p.suche.auskunft("Warum?", nach: k)
            #expect(weiter.fortsetzung && weiter.faden?.karte == k.karte)
            let exakt = try #require(genau.bild)
            #expect(p.suche.bestätigen(exakt) == nil && andere.suche.bestätigen(v) == nil)
            let sprache = ort == .luzern ? "Englisch" : "Französisch"
            let wunsch = try #require(p.suche.auskunft("Schmeterling auf " + sprache).bild)
            #expect(wunsch.ziel != nil && p.suche.bestätigen(wunsch)?.bild?.ziel == wunsch.ziel)
            #expect(andere.suche.bestätigen(wunsch) == nil)
        }
    }
}
