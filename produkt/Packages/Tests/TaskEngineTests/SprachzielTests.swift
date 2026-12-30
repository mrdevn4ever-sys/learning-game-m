import Testing
@testable import TaskEngine

struct SprachzielTests {
    @Test func alleBildkartenMitVorangestelltemZielInBeidenRichtungen() throws {
        try #require(Bildwort.alle.count == 48)
        for ort in Reisekanton.allCases {
            for klasse in 1...6 {
                for fach in [Reisefach.englisch, .franzoesisch] {
                    let erstesFach: Reisefach = ort == .luzern ? .englisch : .franzoesisch
                    let erlaubt = klasse >= (fach == erstesFach ? 3 : 5)
                    for bild in Bildwort.alle {
                        let fremd = fach == .englisch ? bild.englisch : bild.französisch
                        let fragen: [(String, Reisefach)] = [
                            ("Wie heisst auf \(fach.titel) «\(bild.wort)»?", fach),
                            ("Was heisst auf Deutsch «\(fremd)»?", .deutsch)
                        ]
                        for (text, ziel) in fragen {
                            let fund = Bildfund.nachsehen(text, ort: ort, klasse: klasse, korrektur: true)
                            let fall = "\(ort) · \(klasse) · \(text)"
                            if erlaubt {
                                let treffer = try #require(fund, "\(fall)")
                                #expect(treffer.bild == bild && treffer.ziel == ziel, "\(fall)")
                                #expect(!treffer.istVorschlag && treffer.quelle.hasSuffix(bild.wort), "\(fall)")
                            } else {
                                #expect(fund == nil, "\(fall)")
                            }
                        }
                    }
                }
            }
        }
    }

    @Test func alleStationsbelegeAbEigenerStufeMitBeidenWortfolgen() throws {
        let karten = Lernstation.wortschatz
        try #require(karten.count == 248)
        for ort in Reisekanton.allCases {
            for klasse in 1...6 {
                let suche = Lernsuche(kanton: ort, stufe: klasse)
                for s in karten where s.kanton == ort && (s.klasse == klasse || s.klasse == klasse + 1) {
                    let wort = try #require(s.wort)
                    let sinn = try #require(s.sinn)
                    for (text, sprache) in [(sinn, s.fach.titel), (wort, "Deutsch")] {
                        let vorn = suche.sprachkarten("Wie heisst auf \(sprache) «\(text)»?")
                        let hinten = suche.sprachkarten("Was heisst «\(text)» auf \(sprache)?")
                        let fall = "\(ort) · \(klasse) · \(s.code) · \(text)"
                        #expect(vorn == hinten, "\(fall)")
                        #expect(vorn.contains(s) == (klasse == s.klasse), "\(fall)")
                        #expect(vorn.allSatisfy { $0.kanton == ort && $0.klasse <= klasse }, "\(fall)")
                    }
                }
            }
        }
    }

    @Test func fragehilfeBeachtetSprachfolgeKantonUndSchuljahr() {
        let fragen: [(Reisekanton, Int, String, String)] = [
            (.luzern, 3, "Wie sagt man auf Englisch berühren?", "FS1E.1.A.1.a"),
            (.bern, 3, "Wie hei\u{00df}t auf Franzoesisch „ein Besen“?", "FS1F.1.A.1.a"),
            (.luzern, 5, "Wie heisst auf Französisch ein Löwe?", "FS2F.1.A.1.a"),
            (.bern, 5, "Wie sagt man auf Englisch «Magst du»?", "FS2E.1.A.1.a")
        ]
        for ort in Reisekanton.allCases {
            for klasse in [0, 1, 2, 3, 4, 5, 6, 7] {
                let suche = Lernsuche(kanton: ort, stufe: klasse)
                for (kanton, ab, frage, code) in fragen {
                    let fund = suche.auskunft(frage)
                    let erlaubt = ort == kanton && (ab...6).contains(klasse)
                    let belegt = fund.sprache.contains { $0.code == code }
                    #expect(belegt == erlaubt, "\(ort) · \(klasse) · \(frage)")
                }
                let bild = suche.auskunft("Wie heisst auf Englisch der Schmetterling?").bild
                let ab = ort == .luzern ? 3 : 5
                if (ab...6).contains(klasse) {
                    #expect(bild?.bild.id == "schmetterling" && bild?.ziel == .englisch)
                } else {
                    #expect(bild == nil)
                }
            }
        }
    }

    @Test func schreibweiseBelegeUndVorschlaegeBleibenUnterscheidbar() throws {
        let lu = Lernsuche(kanton: .luzern, stufe: 6)
        let be = Lernsuche(kanton: .bern, stufe: 6)
        let vogel = try #require(be.auskunft("Was heisst auf Deutsch «l'oiseau»?").bild)
        #expect(vogel.bild.id == "vogel" && vogel.stichwort == "l’oiseau" && vogel.ziel == .deutsch)
        let alias = try #require(lu.auskunft("  Wie   HEISST auf Franzoesisch „das Fahrrad“ ? ").bild)
        #expect(alias.stichwort == "das Fahrrad" && alias.quelle.hasSuffix("das Velo"))
        #expect(alias.ziel == .franzoesisch && !alias.istVorschlag)
        let vorschlag = try #require(lu.auskunft("Wie heisst auf Englisch Schmeterling?").bild)
        #expect(vorschlag.istVorschlag && vorschlag.ziel == .englisch)
        #expect(vorschlag.stichwort == "der Schmetterling")
        #expect(Lernsuche(kanton: .bern, stufe: 3).auskunft("Wie heisst auf Englisch Schmeterling?").bild == nil)
        #expect(be.auskunft("Was heisst auf Deutsch «un balai»?").sprache.first?.sinn == "ein Besen")
        #expect(lu.sprachkarten("Was heisst auf Deutsch «C'est toi ?»?").first?.sinn == "Bist du es?")
        #expect(be.sprachkarten("Was heisst auf Deutsch «l'île»?").first?.sinn == "die Insel")
        #expect(be.sprachkarten("Was heisst auf Deutsch «l'ile»?").isEmpty)
        #expect(be.sprachkarten("Wie heisst das?").first?.wort == "Comment ça s’appelle ?")
        #expect(be.sprachkarten("Wie sagt man auf Englisch auf dem Bauernhof?").first?.wort == "at the farm")
    }

    @Test func keineTeilausdrueckeFalschenRichtungenOderDoppeltenZiele() {
        let lu = Lernsuche(kanton: .luzern, stufe: 6)
        for text in ["Wie heisst auf Englisch der Schmetterling auf Deutsch?",
                     "Wie sagt man auf Englisch berühren auf Englisch?",
                     "Wie sagt man auf Deutsch touch auf Französisch?", "Wie heisst auf Englisch?",
                     "Wie sagt man auf Englisch «»?", "Wie heisst auf Englisch die Hund?",
                     "Wie heisst auf Spanisch der Schmetterling?", "Was heisst auf Deutsch le de?",
                     "Wie heisst auf Englisch «der Schmetterling» und die Katze?",
                     "Wie sagt man auf Englisch berühren und rennen?", "Wie sagt man auf Englisch berührn?",
                     "Wie sagt man auf Englisch touch?", "Was heisst auf Deutsch berühren?",
                     "Wie heisst auf Englisch «der Schmetterling?", "Wie sagt man auf Englisch „berühren»?"] {
            let fund = lu.auskunft(text)
            #expect(fund.bild == nil && fund.sprache.isEmpty, "\(text)")
        }
    }

    @Test func schutzHatVorrangAuchMitSprachzielUndAltemFragefaden() throws {
        let suche = Lernsuche(kanton: .luzern, stufe: 6)
        let vorher = try #require(suche.auskunft("Mond").faden)
        let fälle: [(String, Lernsuche.Ergebnis)] = [
            ("Wie sagt man auf Englisch meine Adresse?", .persönlich),
            ("Wie sagt man auf Englisch ich habe Angst?", .hilfe),
            ("Was heisst auf Deutsch touch@example.invalid?", .persönlich),
            ("Wie heisst auf Französisch «die Katze» 079 000 00 00?", .persönlich),
            ("Was bedeutet touch heute?", .zeitabhängig),
            ("Wie heisst auf Englisch " + String(repeating: "Katze ", count: 30), .zuLang)
        ]
        for (text, erwartet) in fälle {
            let fund = suche.auskunft(text, nach: vorher)
            #expect(fund.antwort == erwartet && fund.faden == nil && !fund.fortsetzung, "\(text)")
            #expect(fund.bild == nil && fund.sprache.isEmpty && suche.sprachkarten(text).isEmpty, "\(text)")
        }
    }
}

extension SprachzielTests {
    @Test func ganzeWortfrageBehaeltDenStationsbelegImProfil() throws {
        let beispiele: [(Reisekanton, String, String, String)] = [
            (.luzern, "touch", "berühren", "FS1E.1.A.1.a"),
            (.bern, "un balai", "ein Besen", "FS1F.1.A.1.a")
        ]
        for (ort, wort, sinn, code) in beispiele {
            let suche = Lernsuche(kanton: ort, stufe: 3)
            let vorher = try #require(suche.auskunft("Mond").faden)
            let direkt = suche.sprachkarten("Was bedeutet \(wort)?")
            try #require(direkt.contains { $0.code == code && $0.sinn == sinn })
            for frage in ["Was bedeutet das Wort «\(wort)»?", "Was heisst das Wort ‹\(wort)›?",
                          "Ich verstehe das Wort „\(wort)“ nicht.", "Erklär mir das Wort \(wort) bitte!"] {
                let fund = suche.auskunft(frage, nach: vorher)
                #expect(fund.sprache == direkt && !fund.fortsetzung && fund.faden != vorher, "\(frage)")
                #expect(fund.stellen.isEmpty && fund.bild == nil && fund.vorschläge.isEmpty)
                #expect(suche.sprachkarten(frage) == direkt && suche.nachschlagen(frage).sprache == direkt)
            }
            let frage = "Was bedeutet das Wort «\(wort)»?"
            for kanton in Reisekanton.allCases {
                for klasse in [0, 2, 3, 6, 7] {
                    let index = Lernsuche(kanton: kanton, stufe: klasse)
                    let karten = index.auskunft(frage).sprache
                    #expect(karten.contains { $0.code == code } == (ort == kanton && (3...6).contains(klasse)))
                    #expect(karten.allSatisfy { $0.kanton == kanton && $0.klasse <= klasse })
                }
            }
        }
    }

    @Test func wortpaarNurInDerOriginalspracheUndAlsGanzes() throws {
        for (ort, wort, titel) in [(Reisekanton.luzern, "yellow", "yellow — gelb"),
                                   (Reisekanton.bern, "jaune", "jaune — gelb")] {
            let suche = Lernsuche(kanton: ort, stufe: 3)
            let frage = "Was heisst das Wort «\(wort)»?"
            let treffer = try #require(suche.auskunft(frage).faden?.seite)
            #expect(treffer.titel == titel)
            #expect(suche.nachschlagen(frage).antwort == .gefunden(treffer))
            #expect(suche.auskunft("Was heisst das Wort «gelb»?").faden?.seite == nil)
            let anderer = Lernsuche(kanton: ort == .bern ? .luzern : .bern, stufe: 3)
            #expect(anderer.auskunft(frage).faden?.seite == nil)
        }
    }

    @Test func keineFremdwortantwortBeiAnhangOderWarnsignal() throws {
        let suche = Lernsuche(kanton: .luzern, stufe: 3)
        let vorher = try #require(suche.auskunft("Mond").faden)
        for (text, erwartung) in [
            ("Was bedeutet das Wort touch nicht?", Lernsuche.Ergebnis.unbekannt),
            ("Was bedeutet das Wort touch oder yellow?", .unbekannt),
            ("Was bedeutet das Wort «touch» auf Englisch?", .unbekannt),
            ("Was bedeutet das Wort toućh?", .unbekannt),
            ("Was bedeutet das Wort yellow heute?", .zeitabhängig),
            ("Was heisst das Wort yellow? Meine Adresse", .persönlich),
            ("Ich verstehe das Wort touch nicht. Ich bin gerade in Not!", .hilfe)
        ] {
            let fund = suche.auskunft(text, nach: vorher)
            #expect(fund.antwort == erwartung && fund.faden == nil && !fund.fortsetzung, "\(text)")
            #expect(fund.sprache.isEmpty && fund.stellen.isEmpty && fund.vorschläge.isEmpty)
            #expect(fund.bild == nil && suche.sprachkarten(text).isEmpty)
        }
    }
}
