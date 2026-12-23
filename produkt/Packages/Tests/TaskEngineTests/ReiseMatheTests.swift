import Foundation
import TaskEngine
import Testing

struct ReiseMatheTests {
    @Test func ungueltigeKlassenLiefernKeineKarte() {
        for stufe in [Int.min, -1, 0, 7, Int.max] {
            #expect(ReiseMathe.karte(stufe: stufe, seed: .max) == nil)
        }
    }

    @Test func reproduzierbareAufgabenAuchAnSeedgrenzen() throws {
        var ids: Set<String> = []
        let seeds: [UInt64] = [0, 1, 17, 999_999, 1 << 63, .max - 1, .max]
        for stufe in 1...6 {
            for seed in seeds {
                let k = try #require(ReiseMathe.karte(stufe: stufe, seed: seed))
                #expect(k == ReiseMathe.karte(stufe: stufe, seed: seed))
                #expect(k.id == "ma-v1-\(stufe)-\(seed)")
                #expect(ids.insert(k.id).inserted)
                #expect(k.stufe == stufe)
                #expect(k.fach == .mathematik)
            }
        }
    }

    @Test func alleFamilienMitOffenenVonHandGeloestenBeispielen() throws {
        let beispiele: [(Int, UInt64, String, String)] = [
            (1, 0, "6 + 4 = ?", "10"),
            (1, 1, "18 Enten. 11 fliegen weg", "7"),
            (1, 2, "Doppelte von 4", "8"),
            (1, 3, "16 + □ = 18", "2"),
            (1, 4, "12 − 10", "2"),
            (2, 1, "10 Wagen mit je 2 Plätzen", "20"),
            (2, 2, "08:30 Uhr in Luzern. Die Fahrt dauert 90 Minuten", "10:00 Uhr"),
            (2, 4, "30 Karten werden gleichmässig auf 10 Gruppen", "3"),
            (3, 2, "Garten ist 12 m lang und 8 m breit", "40 m"),
            (4, 2, "Beet ist 12 m lang und 10 m breit", "120 m²"),
            (4, 3, "646 + 2'758 = □ + 692", "2'712"),
            (5, 0, "3 gleiche Hefte kosten zusammen Fr. 18. Was kosten 5", "Fr. 30"),
            (5, 5, "Fr. 1.90. Du bezahlst mit Fr. 5.00", "Fr. 3.10"),
            (5, 6, "33 Minuten, die zweite 58 und die dritte 47", "46 min"),
            (6, 0, "Fr. 200. Du erhältst 20 % Rabatt", "Fr. 160"),
            (6, 2, "8 km lang. Du hast 3/4", "6 km")
        ]
        for (stufe, seed, ausschnitt, lösung) in beispiele {
            let k = try #require(ReiseMathe.karte(stufe: stufe, seed: seed))
            #expect(k.frage.contains(ausschnitt))
            #expect(k.antworten.firstIndex(of: lösung) == k.richtig)
        }
    }

    @Test func rundenBietenDreiFragenUndWechselndeLoesungspositionen() throws {
        for stufe in 1...6 {
            var positionen: Set<Int> = []
            for erste in stride(from: 0, to: 120, by: 3) {
                var fragen: Set<String> = []
                for nr in erste..<(erste + 3) {
                    let k = try #require(ReiseMathe.karte(stufe: stufe, seed: UInt64(nr)))
                    #expect(k.antworten.count == 3)
                    #expect(Set(k.antworten).count == 3)
                    #expect(k.antworten.indices.contains(k.richtig))
                    #expect(!k.tipp.isEmpty && !k.grund.isEmpty && k.grund != k.tipp)
                    #expect(fragen.insert(k.frage).inserted)
                    positionen.insert(k.richtig)
                }
            }
            #expect(positionen == [0, 1, 2])
        }
    }
}
