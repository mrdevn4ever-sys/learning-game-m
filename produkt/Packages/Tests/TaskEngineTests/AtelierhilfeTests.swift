import Foundation
import Testing
@testable import TaskEngine

struct AtelierhilfeTests {
    private let alle = (1...6).flatMap { Matheatelier.serien($0) }.flatMap { $0 }

    @Test func unabhaengigeZwischenwerteUndTransferwerte() throws {
        // Aufgabenreihen in der Reihenfolge auf dem Blatt, je sechs Varianten.
        let soll = [
            ("2 3 4 2 3 4", "3 3 3 6 6 6"),
            ("7 8 9 10 11 12", "14 15 16 17 18 19"),
            ("4 5 6 7 8 9", "1 2 3 4 5 6"),
            ("20 30 40 50 60 70", "18 17 16 15 14 13"),
            ("3 4 5 6 7 8", "12 11 10 9 8 7"),
            ("2 3 4 5 6 7", "7 9 11 13 15 17"),
            ("135 160 185 210 235 260", "2,65 2,40 2,15 1,90 1,65 1,40"),
            ("2 3 4 2 3 4", "8 15 24 14 24 36"),
            ("11 11 11 11 11 11", "14 15 16 14 15 16"),
            ("17 17 17 17 17 17", "08:15 09:19 10:23 11:27 12:31 13:35"),
            ("2 3 4 2 3 4", "6 12 20 15 24 35"),
            ("750 900 1050 1200 1350 1500", "5 4 3 2 2 1"),
            ("6 8 10 9 11 13", "14 18 22 20 24 28"),
            ("125 138 151 164 177 190", "1700 1870 2040 2210 2380 2550"),
            ("18 21 24 27 30 33", "8 9 10 11 12 13"),
            ("50 100 150 50 100 150", "150 400 750 300 700 1200"),
            ("5 6 7 8 9 10", "8 9 10 11 12 13"),
            ("10 10 10 10 10 10", "5 10 15 20 25 30")
        ]
        let reihen = (1...6).flatMap { Matheatelier.serien($0) }
        try #require(reihen.count == soll.count)
        for (i, reihe) in reihen.enumerated() {
            let nah = reihe.map { $0.hilfe.zwischen.lösung }.joined(separator: " ")
            let weit = reihe.map { $0.hilfe.weiter.lösung }.joined(separator: " ")
            #expect(nah == soll[i].0)
            #expect(weit == soll[i].1)
        }
    }

    @Test func alleZusatzfelderSindGetrenntPruefbar() {
        var zahl = 0
        for a in alle {
            for schritt in [a.hilfe.zwischen, a.hilfe.weiter] {
                #expect(!schritt.tipp.isEmpty && !schritt.weg.isEmpty)
                #expect(schritt.frage != a.frage)
                #expect(schritt.prüfen(schritt.lösung) == .passt)
                #expect(schritt.prüfen(" ") == .leer)
                #expect(schritt.prüfen("12345678901234567") == .format)
                #expect(schritt.prüfen(schritt.format.zeigen(0)) == .prüfen)
                #expect(!Lernansage.rechnung(schritt.frage).isEmpty)
                zahl += 1
            }
        }
        #expect(zahl == 216)
    }

    @Test func nichtEindeutigeZahlenNieAlsFehlerBehaupten() {
        var spuren = 0
        for a in alle {
            #expect(a.denkanstoss(a.lösung) == nil)
            #expect(a.denkanstoss("  ") == nil)
            #expect(a.denkanstoss("mein privater Text") == a.format.schreibhilfe)
            #expect(a.denkanstoss(a.format.zeigen(0)) == a.hilfe.rückfrage)
            var gesehen = Set<Int>()
            for spur in a.hilfe.spuren where gesehen.insert(spur.zahl).inserted {
                let text = a.format.zeigen(spur.zahl)
                if a.abgleich(text) == .passt {
                    #expect(a.denkanstoss(text) == nil)
                    continue
                }
                #expect(a.abgleich(text) == .prüfen)
                #expect(a.denkanstoss(text) == spur.text)
                #expect(!spur.text.contains("Du hast"))
                spuren += 1
            }
        }
        #expect(spuren >= 280)
    }

    @Test func markeAbstandUndStartNichtVerwechseln() {
        let b = Matheatelier.serien(2)[1][0]
        #expect(b.denkanstoss("13 cm")?.contains("Endmarke") == true)
        #expect(b.denkanstoss("11")?.contains("Striche") == true)
        #expect(b.denkanstoss("3")?.contains("beginnt") == true)
        #expect(b.denkanstoss("10 cm") == nil)
        #expect(b.hilfe.weiter.prüfen("12 Zentimeter") == .passt)
    }

    @Test func korrekteZahlHatVorrangVorEinerMoeglichenSpur() {
        let a = Matheatelier.serien(1)[0][0]
        #expect(a.denkanstoss("2 Stühle") == nil)
        let k = Matheatelier.serien(6)[2][4]
        #expect(k.denkanstoss("50%") == nil)
        #expect(k.hilfe.weiter.prüfen("25 Prozent") == .passt)
        let brot = Matheatelier.serien(4)[1][0]
        #expect(brot.denkanstoss("4") == nil)
    }

    @Test func einheitenUndUhrzeitenWerdenNichtStillUmgewertet() {
        let band = Matheatelier.serien(5)[1][0]
        #expect(band.abgleich("170 cm") == .format)
        #expect(band.denkanstoss("170 cm")?.contains("Als Zentimeter passt") == true)
        #expect(band.denkanstoss("171 cm") == band.format.schreibhilfe)
        #expect(band.hilfe.weiter.prüfen("1700 mm") == .passt)
        let geld = Matheatelier.serien(3)[0][0]
        #expect(geld.denkanstoss("365")?.contains("Rappen") == true)
        #expect(geld.denkanstoss("365 Rp.") == nil)
        #expect(geld.hilfe.zwischen.prüfen("135 Rp.") == .passt)
        let uhr = Matheatelier.serien(4)[0][0]
        #expect(uhr.denkanstoss("08:00")?.contains("volle Stunde") == true)
        #expect(uhr.denkanstoss("07:65")?.contains("59") == true)
        #expect(uhr.hilfe.zwischen.prüfen("17 min") == .passt)
        #expect(uhr.hilfe.weiter.prüfen("8:15 Uhr") == .passt)
    }

    @Test func durchschnittAlsHinweisBeiAllenSechsMedianaufgaben() throws {
        let listen = [
            [9, 40, 5, 8, 7], [10, 44, 6, 9, 8], [11, 48, 7, 10, 9],
            [12, 52, 8, 11, 10], [13, 56, 9, 12, 11], [14, 60, 10, 13, 12]
        ]
        let reihe = Matheatelier.serien(6)[1]
        try #require(reihe.count == listen.count)
        for (a, werte) in zip(reihe, listen) {
            let liste = werte.map { String($0) }.joined(separator: ", ")
            #expect(a.frage.contains(liste))
            let median = String(werte.sorted()[2])
            #expect(a.abgleich(median) == .passt && a.denkanstoss(median) == nil)
            let summe = werte.reduce(0, +)
            let zehntel = summe * 10 / werte.count
            let kurz = "\(zehntel / 10),\(zehntel % 10)"
            let hinweis = try #require(a.denkanstoss(kurz))
            #expect(hinweis.contains("Durchschnitt") && hinweis.contains("Median"))
            #expect(hinweis.contains("klein nach gross") && hinweis.hasSuffix("?"))
            #expect(!hinweis.contains("Du hast") && !hinweis.contains(median))
            #expect(Lernansage.rechnung(hinweis).contains("Durchschnitt"))

            let ganz = summe.isMultiple(of: werte.count)
            let punkt = kurz.replacingOccurrences(of: ",", with: ".")
            var formen = [kurz, punkt, "  " + kurz + "0 ", "000" + punkt + "0"]
            if ganz { formen.append(String(summe / werte.count)) }
            for text in formen {
                #expect(a.denkanstoss(text) == hinweis)
                let status = a.abgleich(text)
                #expect(status == (ganz ? .prüfen : .format))
                var spur = Ateliervergleich(a)
                let gemerkt = spur.vergleichen(.frage, status)
                #expect(gemerkt == ganz)
                #expect(spur.frage.abweichung == ganz)
                if !ganz { #expect(spur == Ateliervergleich(a)) }
            }
            let hundertstel = summe * 100 / werte.count
            for delta in [-1, 1] {
                let daneben = Matheatelier.Format.hundertstel("").zeigen(hundertstel + delta)
                #expect(a.denkanstoss(daneben) == a.format.schreibhilfe)
            }
        }
    }

    @Test func durchschnittNurMitPassenderListeUndExakterSchreibweise() {
        let reihe = Matheatelier.serien(6)[1]
        let a = reihe[0]
        let hinweis = a.denkanstoss("13,8")
        #expect(hinweis?.contains("Durchschnitt") == true)
        #expect(a.denkanstoss(String(repeating: "0", count: 13) + "13,8") == hinweis)
        #expect(a.denkanstoss(String(repeating: " ", count: 60) + "13,8") == hinweis)
        for text in ["13,800", "13,801", "13,8 m", "13.80%", "13 8", "1'3,8", "13,8.0",
                     "13,8 Fr.", "13,8 Uhr", "0000000000000013,8", "1'000'000,00",
                     String(repeating: " ", count: 61) + "13,8"] {
            #expect(a.abgleich(text) == .format)
            #expect(a.denkanstoss(text) == a.format.schreibhilfe)
        }
        #expect(a.denkanstoss("14") == a.hilfe.rückfrage)
        #expect(a.denkanstoss("17") == a.hilfe.rückfrage)
        #expect(a.denkanstoss("5")?.contains("dritter Stelle") == true)
        #expect(a.denkanstoss("40")?.contains("grösste Wert") == true)
        #expect(reihe[2].denkanstoss("17")?.contains("Durchschnitt") == true)
        for andere in alle where andere.id != a.id {
            #expect(andere.denkanstoss("13,8") != hinweis)
        }
    }

    @Test func alleAnfangsaufgabenHabenEinBild() {
        let anfang = (1...2).flatMap { Matheatelier.serien($0) }.flatMap { $0 }
        #expect(anfang.count == 36)
        for fall in anfang {
            #expect(fall.hilfe.bild != nil || fall.bild != .ohne)
        }
    }
}
