import Testing
import TaskEngine

struct RechenwahlTests {
    @Test func jedeSichtbareWahlMitMinutenUndRappen() throws {
        let proben: [(Int, UInt64, Rechenwahl.Stellen, [String])] = [
            (5, 1, .uhr, ["09:25 Uhr", "09:15 Uhr", "09:20 Uhr"]),
            (6, 8, .geld, ["Fr. 8.10", "Fr. 7.60", "Fr. 7.85"]),
            (3, 3, .geld, ["Fr. 16.50", "Fr. 17.00", "Fr. 16.00"])
        ]
        for (stufe, seed, art, werte) in proben {
            let karte = try #require(ReiseMathe.karte(stufe: stufe, seed: seed))
            let optionen = karte.antworten
            #expect(Set(optionen) == Set(werte))
            #expect(Rechenwahl.stellen(unter: optionen) == art)
            for (i, wert) in optionen.enumerated() {
                let text = art == .uhr ? String(wert.dropLast(4)) : String(wert.dropFirst(4))
                #expect(Rechenwahl.index(für: text, als: art, unter: optionen) == i)
                #expect(Rechenwahl.index(für: text, unter: optionen) == nil)
            }
        }
    }

    @Test func keineStilleUmdeutungOderTeiltreffer() {
        let uhr = ["00:00 Uhr", "09:20 Uhr", "23:59 Uhr"]
        let geld = ["Fr. 7.85", "Fr. 0.05", "Fr. 16.00"]
        #expect(Rechenwahl.index(für: "9:20", als: .uhr, unter: uhr) == 1)
        #expect(Rechenwahl.index(für: "0:00", als: .uhr, unter: uhr) == 0)
        #expect(Rechenwahl.index(für: "23:59", als: .uhr, unter: uhr) == 2)
        #expect(Rechenwahl.index(für: "16", als: .geld, unter: geld) == 2)
        #expect(Rechenwahl.index(für: "000016.00", als: .geld, unter: geld) == 2)
        #expect(Rechenwahl.index(für: "0.05", als: .geld, unter: geld) == 1)
        #expect(Rechenwahl.index(für: "785", unter: geld) == nil)
        #expect(Rechenwahl.index(für: "7.85", als: .uhr, unter: geld) == nil)
        #expect(Rechenwahl.index(für: "9:20", als: .geld, unter: uhr) == nil)
        for text: String? in [nil, "", "24:00", "09:60", "09:2", "9.20", "009:20", "09:020", "9:20 Uhr",
                              "16.", "16.0", "0.5", "16.000", "16..00", "016,00", "+16", " 16", "16 ",
                              "785", "٠.٠٥", "0000016", "Fr. 7.85", "16.01", "9:21"] {
            #expect(Rechenwahl.index(für: text, als: .geld, unter: geld) == nil)
            #expect(Rechenwahl.index(für: text, als: .uhr, unter: uhr) == nil)
        }
    }

    @Test func niemalsAusUneindeutigenKartenEinFormatRaten() {
        for optionen: [String] in [[], ["Fr. 1.00"], ["Fr. 1.00", "Fr. 2.00", "Fr. 1.00"],
            ["09:01 Uhr", "10:00 Uhr", "11:00"], ["09:01 Uhr", "10:00 Uhr", "23:60 Uhr"],
            ["09:01 Uhr", "9:01 Uhr", "23:00 Uhr"], ["09:01 Uhr", "10:00 Uhr", "24:00 Uhr"],
            ["Fr. 1.00", "Fr. 2.10", "Fr. 2"], ["Fr. 1.00", "Fr. 2.10", "Fr. 03.00"],
            ["Fr. 1", "Fr. 2", "Fr. 3"], ["Fr. 1.00", "Fr. 2.10", "09:00 Uhr"]] {
            #expect(Rechenwahl.stellen(unter: optionen) == nil)
            #expect(Rechenwahl.index(für: "1", als: .geld, unter: optionen) == nil)
            #expect(Rechenwahl.index(für: "9:01", als: .uhr, unter: optionen) == nil)
        }
    }

    @Test func alleStellenkartenDerErstenVierzigRundenJeKlasse() throws {
        var uhren = Set<Int>(), preise = Set<Int>()
        for stufe in 1...6 {
            for seed in UInt64(0)..<120 {
                let k = try #require(ReiseMathe.karte(stufe: stufe, seed: seed))
                let uhr = k.frage.hasPrefix("Das Schiff startet")
                let geld = k.frage.hasPrefix("Dein Billett kostet")
                let format = Rechenwahl.stellen(unter: k.antworten)
                if !uhr && !geld {
                    #expect(format == nil)
                    continue
                }
                let art = try #require(format)
                if uhr { uhren.insert(stufe) } else { preise.insert(stufe) }
                #expect(art == (uhr ? .uhr : .geld))
                for (i, wert) in k.antworten.enumerated() {
                    let text = uhr ? String(wert.dropLast(4)) : String(wert.dropFirst(4))
                    #expect(Rechenwahl.index(für: text, als: art, unter: k.antworten) == i)
                }
            }
        }
        #expect(uhren == Set(2...6))
        #expect(preise == Set(3...6))
    }

    @Test func uebernehmenBleibtAuchInLaufendenKlassenrundenEineWahl() throws {
        for ort in Reisekanton.allCases {
            for stufe in 3...6 {
                var heft = Lernreise()
                heft.anwenden(.profil(ort, stufe))
                var formate: [Rechenwahl.Stellen] = []
                for _ in 0..<4 {
                    heft.anwenden(.klassenmathe)
                    for _ in 0..<3 {
                        let karte = try #require(heft.runde?.karte)
                        let vorher = heft.verlauf.count
                        if let art = Rechenwahl.stellen(unter: karte.antworten) {
                            formate.append(art)
                            for (position, wert) in karte.antworten.enumerated() {
                                let text = art == .uhr ? String(wert.dropLast(4)) : String(wert.dropFirst(4))
                                let i = try #require(Rechenwahl.index(für: text, als: art, unter: karte.antworten))
                                heft.anwenden(.wählen(i))
                                #expect(heft.runde?.wahl == position)
                                #expect(heft.runde?.abgabe == nil)
                                #expect(heft.verlauf.count == vorher)
                            }
                        } else {
                            heft.anwenden(.wählen(2))
                        }
                        heft.anwenden(.prüfen)
                        #expect(heft.verlauf.count == vorher + 1)
                        #expect(heft.runde?.abgabe?.wahl == 2)
                        heft.anwenden(.weiter)
                    }
                    heft.anwenden(.beenden)
                }
                #expect(formate.contains(.geld))
                #expect(formate.contains(.uhr) == (stufe >= 5))
            }
        }
    }

    @Test func nurEindeutigeZahlenMitVollstaendigerEinheit() {
        #expect(Rechenwahl.index(für: "010", unter: ["9", "10", "11"]) == 1)
        #expect(Rechenwahl.index(für: "1234", unter: ["1'234", "1'243", "1'235"]) == 0)
        for zahl in ["7 m", "7 m²", "7 km", "7 min", "Fr. 7"] {
            #expect(Rechenwahl.index(für: "7", unter: ["17", "70", zahl]) == 2)
        }
        #expect(Rechenwahl.index(für: "7", unter: ["7", "7 km"]) == nil)
        #expect(Rechenwahl.index(für: "7", unter: ["7.00", "Fr. 7.00", "07:00 Uhr"]) == nil)
        for text: String? in [nil, "", "2+5", "2+5=7", "7−", " 7", "7.0", "123456789"] {
            #expect(Rechenwahl.index(für: text, unter: ["7", "0", "123456789"]) == nil)
        }
    }

    @Test func alleDreiAntwortenGleichwertigUndUnbestaetigt() throws {
        var heft = Lernreise()
        heft.anwenden(.klassenmathe)
        let karte = try #require(heft.runde?.karte)
        for i in karte.antworten.indices {
            let index = try #require(Rechenwahl.index(für: karte.antworten[i], unter: karte.antworten))
            #expect(index == i)
            heft.anwenden(.wählen(index))
            #expect(heft.runde?.wahl == i)
            #expect(heft.runde?.abgabe == nil && heft.verlauf.isEmpty)
        }
    }
}
