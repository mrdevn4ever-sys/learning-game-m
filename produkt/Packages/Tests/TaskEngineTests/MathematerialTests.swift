import Testing
import TaskEngine

struct MathematerialTests {
    @Test func alleZehntausendPaareMitUnabhaengigerRandzaehlung() {
        let seiten = (1...10).flatMap { x in (1...10).map { y -> (Gartenvergleich.Beet, Int, Int) in
            var beet = Gartenvergleich.Beet()
            _ = beet.setzen(x, y)
            var innen = 0
            var rand = 0
            for i in 1...x {
                for j in 1...y {
                    innen += 1
                    if i == 1 { rand += 1 }
                    if j == 1 { rand += 1 }
                    if i == x { rand += 1 }
                    if j == y { rand += 1 }
                }
            }
            return (beet, rand, innen)
        } }
        var paare = 0
        var gegen = 0
        for (a, randA, innenA) in seiten {
            #expect(a.umfang == randA && a.fläche == innenA)
            for (b, randB, innenB) in seiten {
                var g = Gartenvergleich()
                g.a = a
                g.b = b
                paare += 1
                let gilt = randA == randB && innenA != innenB
                if g.zaun { gegen += 1 }
                #expect(g.gegenbeispiel == gilt && g.zaun == (gilt && randA == 20))
            }
        }
        #expect(paare == 10_000 && gegen == 64)
        let flächen = Gartenvergleich.paare(umfang: 20).map(\.fläche)
        #expect(flächen == [9, 16, 21, 24, 25])
        #expect(Gartenvergleich.paare(umfang: 21).isEmpty)
    }

    @Test func drehenUndUmstellenSindKeineWiderlegung() {
        var g = Gartenvergleich()
        _ = g.a.setzen(8, 2)
        _ = g.b.setzen(2, 8)
        #expect(g.vergleich.contains("Vierteldrehung") && !g.gegenbeispiel)
        let alt = g
        let zuGross = g.a.setzen(11, 2)
        let leer = g.b.setzen(1, 0)
        #expect(!zuGross && !leer && g == alt)
        _ = g.a.setzen(6, 4)
        #expect(g.zaun && g.vergleich.contains("24 und 16"))
        _ = g.b.setzen(7, 3)
        #expect(g.zaun && g.vergleich.contains("24 und 21"))
        _ = g.a.setzen(7, 4)
        #expect(!g.zaun && g.vergleich.contains("22 m und 20 m"))
    }

    @Test func rasterRotationSpiegelungUndRuecknahme() {
        for i in 0..<64 {
            var blatt = Kästchenblatt()
            blatt.anwenden(.feld(i))
            let gesetzt = blatt.belegt
            for _ in 0..<4 { blatt.anwenden(.rechts) }
            #expect(blatt.belegt == gesetzt)
            blatt.anwenden(.spiegeln)
            #expect(blatt.belegt == [i + 7 - 2 * (i % 8)])
            blatt.anwenden(.spiegeln)
            #expect(blatt.belegt == gesetzt && blatt.rand == 4)
        }
        var blatt = Kästchenblatt()
        for i in [0, 8, 9] { blatt.anwenden(.feld(i)) }
        blatt.anwenden(.rechts)
        #expect(blatt.belegt == [7, 6, 14] && blatt.rand == 8)
        blatt.anwenden(.zurück)
        #expect(blatt.belegt == [0, 8, 9])
        blatt.anwenden(.leeren)
        #expect(blatt.belegt.isEmpty)
        for i in 0..<64 { blatt.anwenden(.feld(i)) }
        #expect(blatt.rand == 32)
        blatt.anwenden(.feld(27))
        #expect(blatt.rand == 36)
        let vorher = blatt
        let ausserhalb = blatt.anwenden(.feld(64))
        #expect(!ausserhalb && blatt == vorher)
    }

    @Test func wertetabelleSortiertMitBezeichnungUndVerwirftUnlesbares() {
        var t = Sprungtabelle()
        #expect(t.reihenfolge == nil)
        for (i, zahl) in ["18", "12", "24", "15", "21"].enumerated() { _ = t.eintragen(zahl, bei: i) }
        #expect(t.reihenfolge == [1, 3, 0, 4, 2])
        _ = t.eintragen("12", bei: 3)
        #expect(t.reihenfolge == [1, 3, 0, 4, 2])
        _ = t.eintragen("12", bei: 0)
        #expect(t.reihenfolge == [0, 1, 3, 4, 2])
        for text in ["-3", "12.5", "11a", "101", "1 2", "9999999"] {
            _ = t.eintragen("0", bei: 0)
            let gültig = t.eintragen(text, bei: 0)
            #expect(!gültig && t.reihenfolge == nil && t.werte[0] == nil)
        }
        _ = t.eintragen("100", bei: 0)
        #expect(t.reihenfolge == [1, 3, 4, 2, 0])
    }

    @Test func uhrMitUebergaengenUndFortlaufendemStundenzeiger() {
        var uhr = Lernuhr()
        uhr.ändern(-480)
        for i in 0..<1440 {
            #expect(uhr.zeit == i)
            #expect(uhr.grosserZeiger == Double(i % 60 * 6))
            #expect(uhr.kleinerZeiger == Double((i / 60) % 12 * 30) + Double(i % 60) / 2)
            uhr.ändern(1)
        }
        #expect(uhr.text == "0:00 Uhr")
        uhr.ändern(-1)
        #expect(uhr.text == "23:59 Uhr")
        uhr.ändern(31)
        #expect(uhr.kleinerZeiger == 15 && uhr.grosserZeiger == 180)
    }

    @Test func gleichwertigeSpielgeldBetraegeUndGrenzen() {
        var a = Spielgeld(), b = Spielgeld()
        for n in [1, 2, 2, 5, 10] { _ = a.legen(n) }
        _ = b.legen(20)
        #expect(a.betrag == b.betrag && a.stücke != b.stücke)
        let ungültig = a.legen(3)
        #expect(!ungültig && a.betrag == 20)
        for _ in 0..<45 { _ = a.legen(50) }
        #expect(a.stücke.count == 40 && a.betrag == 1770)
        for _ in 0..<41 { a.zurück() }
        #expect(a.betrag == 0 && a.stücke.isEmpty)
    }
}
