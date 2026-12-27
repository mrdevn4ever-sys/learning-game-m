import TaskEngine
import Testing

struct MatheatelierTests {
    @Test func alleSerienMitUnabhaengigVorgegebenenWerten() throws {
        // Je Zeile die sechs Musterwerte der beschriebenen Situationen.
        let erwartung = [
            ["2 2 2 5 5 5", "8 9 10 11 12 13", "2 3 4 5 6 7"],
            ["28 37 46 55 64 73", "10 9 8 7 6 5", "5 7 9 11 13 15"],
            ["3,65 3,40 3,15 2,90 2,65 2,40", "6 12 20 12 21 32", "12 13 14 12 13 14"],
            ["08:05 09:09 10:13 11:17 12:21 13:25", "4 9 16 10 18 28", "1250 1100 950 800 650 500"],
            ["12 16 20 18 22 26", "1,70 1,87 2,04 2,21 2,38 2,55", "6 7 8 9 10 11"],
            ["100 300 600 250 600 1050", "8 9 10 11 12 13", "10 20 30 40 50 60"]
        ]
        var ids = Set<String>()
        var fragen = Set<String>()
        for klasse in 1...6 {
            let serien = Matheatelier.serien(klasse)
            try #require(serien.count == 3)
            for (nr, serie) in serien.enumerated() {
                let werte = erwartung[klasse - 1][nr].split(separator: " ").map(String.init)
                #expect(serie.map(\.lösung) == werte)
                for fall in serie {
                    #expect(ids.insert(fall.id).inserted)
                    #expect(fragen.insert(fall.frage).inserted)
                    #expect(fall.abgleich(fall.lösung) == .passt)
                    #expect(fall.abgleich(" ") == .leer)
                    #expect(fall.abgleich("-1") == .format)
                    #expect(fall.abgleich("0") != .passt)
                    #expect(!fall.tipp.isEmpty && !fall.weg.isEmpty && !fall.vertiefung.isEmpty)
                }
            }
        }
        #expect(ids.count == 108)
        #expect(Matheatelier.serien(7).isEmpty)
        #expect(Matheatelier.serien(0).isEmpty)
    }

    @Test func uhrzeitUndFrankenVerlangenDasPassendeFormat() {
        let uhr = Matheatelier.Format.uhrzeit
        for eingabe in ["08:75", "8:5", "8:5:0", "24:00", "08,05", "8.5", "8: 05"] {
            #expect(uhr.lesen(eingabe) == nil)
        }
        #expect(uhr.lesen("8.05") == 485)
        #expect(uhr.lesen("08:05") == 485)
        #expect(uhr.lesen("23:59") == 1439)
        let geld = Matheatelier.Format.hundertstel("Franken")
        for eingabe in ["3 00", "3,005", "3.4.0", "-2,50", "4,", ",50", "3e1", "2:50"] {
            #expect(geld.lesen(eingabe) == nil)
        }
        #expect(geld.lesen(" 3,4 ") == 340)
        #expect(geld.lesen("3.40") == 340)
        #expect(geld.lesen("3") == 300)
        #expect(Matheatelier.Format.zahl("m").lesen("3.5") == nil)
        #expect(Matheatelier.Format.zahl("m").lesen(String(repeating: "5", count: 80)) == nil)
    }

    @Test func alleUhrzeitenUndHundertstelOhneRundung() {
        let uhr = Matheatelier.Format.uhrzeit
        let wert = Matheatelier.Format.hundertstel("m")
        for minute in 0..<1440 {
            #expect(uhr.lesen(uhr.zeigen(minute)) == minute)
            #expect(wert.lesen(wert.zeigen(minute)) == minute)
        }
    }
}
