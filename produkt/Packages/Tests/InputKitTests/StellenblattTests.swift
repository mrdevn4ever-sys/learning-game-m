import InputKit
import Testing

struct StellenblattTests {
    private let arten: [Stellenblatt.Art] = [.uhr, .geld, .mass, .ganz, .rechnung, .vorzeichen, .zwischenwert]

    /// Die beiden Teile werden getrennt übergeben, das Trennzeichen kommt vom Blatt.
    private func schreiben(_ art: Stellenblatt.Art, _ links: String, _ rechts: String? = nil) -> Stellenblatt {
        var blatt = Stellenblatt(art)
        for (i, ziffer) in links.enumerated() {
            if i > 0 { blatt.add() }
            blatt.choose(String(ziffer))
            blatt.confirm()
        }
        if let rechts {
            blatt.split()
            for (i, ziffer) in rechts.enumerated() {
                if i > 0 { blatt.add() }
                blatt.preview(String(ziffer))
                blatt.confirm()
            }
        }
        return blatt
    }

    @Test func ohneWahlUndBestaetigungBleibtJedesFormatOffen() {
        for art in arten {
            var blatt = Stellenblatt(art)
            blatt.confirm()
            blatt.split()
            blatt.add()
            blatt.removeLast()
            #expect(blatt == Stellenblatt(art))
            #expect(blatt.current.choice == nil)
            #expect(!blatt.current.previewed)
            #expect(blatt.hinweis != nil)
            for n in 0...9 {
                let ziffer = String(n)
                blatt.preview(ziffer)
                #expect(blatt.current.choice == ziffer)
                #expect(blatt.current.previewed)
                #expect(!blatt.current.confirmed)
                #expect(blatt.confirmedText == nil)
                #expect(!blatt.canAdd && !blatt.canSplit)
                blatt.confirm()
                #expect(blatt.current.confirmed)
                blatt.choose(ziffer)
                #expect(!blatt.current.previewed)
                #expect(!blatt.current.confirmed)
                #expect(blatt.confirmedText == nil)
                blatt.confirm()
                #expect(blatt.confirmedText == (art == .uhr ? nil : ziffer))
            }
        }
    }

    @Test func stundenUndMinutenBleibenInAllenSchreibweisenUnveraendert() {
        var uebernehmbar = 0
        let einstellig = (0...9).map { String($0) }
        let zweistellig = (100...199).map { String(String($0).dropFirst()) }
        for h in einstellig + zweistellig {
            for minute in 0...99 {
                let m = String(String(100 + minute).suffix(2))
                let blatt = schreiben(.uhr, h, m)
                let gueltig = (Int(h) ?? 24) < 24 && minute < 60
                let text = blatt.confirmedText
                #expect(text == (gueltig ? h + ":" + m : nil))
                #expect((blatt.hinweis == nil) == gueltig)
                if text != nil { uebernehmbar += 1 }
            }
        }
        // 1'440 Tagesminuten und zusätzlich 600 mit einstelliger Stunde.
        #expect(uebernehmbar == 2_040)
    }

    @Test func uhrzeitBrauchtEinenDoppelpunktUndZweiMinutenstellen() {
        var blatt = schreiben(.uhr, "08")
        #expect(blatt.confirmedText == nil)
        #expect(!blatt.canAdd && blatt.canSplit)
        blatt.add()
        #expect(blatt.fields.count == 2)
        blatt.split()
        #expect(blatt.trennung == 2)
        #expect(blatt.active == 2 && blatt.current.choice == nil)
        blatt.choose("5")
        blatt.confirm()
        #expect(blatt.confirmedText == nil)
        #expect(blatt.canAdd && !blatt.canSplit)
        blatt.add()
        blatt.preview("9")
        #expect(blatt.confirmedText == nil)
        blatt.confirm()
        #expect(blatt.confirmedText == "08:59")
        #expect(!blatt.canAdd && !blatt.canSplit)
        blatt.select(2)
        blatt.choose("6")
        blatt.confirm()
        #expect(blatt.confirmedText == nil)
        #expect(blatt.hinweis?.contains("Minuten") == true)
        blatt.choose("0")
        blatt.confirm()
        #expect(blatt.confirmedText == "08:09")
    }

    @Test func rappenBrauchenZweiStellenUndWerdenNieAutomatischErgaenzt() {
        #expect(schreiben(.geld, "0").confirmedText == "0")
        #expect(schreiben(.geld, "000003", "05").confirmedText == "000003.05")
        #expect(schreiben(.geld, "199999", "98").confirmedText == "199999.98")
        var blatt = schreiben(.geld, "3", "5")
        #expect(blatt.hinweis?.contains("Rappen") == true)
        #expect(blatt.confirmedText == nil)
        blatt.add()
        blatt.choose("0")
        blatt.confirm()
        #expect(blatt.confirmedText == "3.50")
        blatt.removeLast()
        #expect(blatt.trennung == 1)
        #expect(blatt.confirmedText == nil)
        blatt.removeLast()
        #expect(blatt == schreiben(.geld, "3"))
        blatt.split()
        #expect(blatt.current.choice == nil)
        #expect(blatt.confirmedText == nil)
    }

    @Test func fuerJedeSchreibweiseGeltenFesteStellengrenzen() {
        for (art, links, rechts) in [(Stellenblatt.Art.uhr, "23", "59"), (.geld, "999999", "99"),
                                     (.mass, "123456789012345", "000000010"), (.ganz, "999999999999999", "")] {
            var blatt = schreiben(art, links)
            let voll = blatt
            #expect(!blatt.canAdd)
            blatt.add()
            #expect(blatt == voll)
            #expect(blatt.canSplit == !rechts.isEmpty)
            if rechts.isEmpty {
                blatt.split()
                #expect(blatt == voll)
                #expect(blatt.confirmedText == links)
            } else {
                blatt = schreiben(art, links, rechts)
                #expect(blatt.fields.count == links.count + rechts.count)
                #expect(!blatt.canAdd && !blatt.canSplit)
                let beide = blatt
                blatt.add()
                blatt.split()
                #expect(blatt == beide)
                let zeichen = art == .uhr ? ":" : art == .geld ? "." : ","
                #expect(blatt.confirmedText == links + zeichen + rechts)
            }
        }
        #expect(schreiben(.mass, "0", "5").confirmedText == "0,5")
        #expect(schreiben(.mass, "003", "050").confirmedText == "003,050")
    }

    @Test func neueOderUnklareLesartMachtNurIhreEigeneBestaetigungUngueltig() {
        var blatt = schreiben(.ganz, "16")
        blatt.drawingChanged(at: 1)
        blatt.preview("6")
        #expect(blatt.confirmedText == nil)
        blatt.choose("5")
        #expect(blatt.confirmedText == nil)
        blatt.confirm()
        #expect(blatt.confirmedText == "15")
        blatt.select(0)
        blatt.preview(nil)
        blatt.confirm()
        #expect(blatt.current.previewed && !blatt.current.confirmed)
        #expect(blatt.current.choice == nil)
        #expect(blatt.hinweis?.contains("unsicher") == true)
        #expect(blatt.confirmedText == nil)
        #expect(blatt.fields[1].confirmed)
        blatt.choose("0")
        blatt.confirm()
        #expect(blatt.confirmedText == "05")
    }

    @Test func abschaltenEntferntAlleLesartenUndBelaesstTastenUndTrennung() {
        var blatt = schreiben(.mass, "120", "503")
        blatt.select(1)
        blatt.preview("2")
        blatt.confirm()
        blatt.select(4)
        blatt.choose("7")
        blatt.confirm()
        #expect(blatt.confirmedText == "120,573")
        blatt.select(3)
        blatt.preview(nil)
        blatt.select(2)
        blatt.disablePreview()
        #expect(blatt.active == 2 && blatt.trennung == 3)
        #expect(blatt.fields.map(\.choice) == ["1", nil, "0", nil, "7", nil])
        #expect(blatt.fields.map(\.confirmed) == [true, false, true, false, true, false])
        let mitVorschlag = blatt.fields.contains(where: \.previewed)
        #expect(!mitVorschlag)
        #expect(blatt.confirmedText == nil)
        #expect(!blatt.canAdd)
        for i in [1, 3, 5] {
            blatt.select(i)
            blatt.choose(String(i))
            blatt.confirm()
        }
        #expect(blatt.confirmedText == "110,375")
    }

    @Test func ungueltigeZeichenUndIndizesKoennenKeineBestaetigungErzeugen() {
        let original = schreiben(.uhr, "7", "09")
        for i in [Int.min, -1, 3, Int.max] {
            var blatt = original
            blatt.select(i)
            blatt.drawingChanged(at: i)
            #expect(blatt == original)
        }
        for wert in ["", " ", "0 ", "\n", "5\u{FE0F}", "٨", "８", "⁵", "1̸", "00", "1.0", ":", ".", ",", "+", "−", "×", "÷", "="] {
            var blatt = original
            blatt.choose(wert)
            #expect(blatt == original)
            blatt.preview(wert)
            blatt.confirm()
            #expect(blatt.current.choice == nil && !blatt.current.confirmed)
            #expect(blatt.confirmedText == nil)
            blatt.add()
            blatt.split()
            #expect(blatt.fields.count == 3)
        }
    }

    @Test func rechnungBestaetigtZeichenOhneIhreBedeutungZuPruefen() {
        for text in ["(8+7)×0,2", "7÷0", "16", "15", "−", "((+", "−3×(1−2)"] {
            let blatt = schreiben(.rechnung, text)
            #expect(blatt.confirmedText == text)
            #expect(blatt.fields.count == text.count)
            #expect(blatt.trennung == nil && !blatt.canSplit)
        }
        var blatt = schreiben(.rechnung, String(repeating: "−", count: 160))
        let voll = blatt
        #expect(blatt.fields.count == 160)
        #expect(!blatt.canAdd)
        blatt.add()
        #expect(blatt == voll)
        blatt.removeLast()
        #expect(blatt.canAdd)
        blatt.add()
        #expect(blatt.confirmedText == nil && blatt.current.choice == nil)
    }

    @Test func nurRechenzeichenUndZiffernAusDerVorschau() {
        for zeichen in ["+", "−", "×", "÷"] {
            var blatt = Stellenblatt(.rechnung)
            blatt.preview(zeichen)
            #expect(blatt.current.choice == zeichen && blatt.current.previewed)
            #expect(blatt.confirmedText == nil)
            blatt.confirm()
            #expect(blatt.confirmedText == zeichen)
        }
        for zeichen in ["(", ")", ",", "=", "-", "*", "/", ":", ".", "−1", "12", "", "＋"] {
            var blatt = schreiben(.rechnung, "1")
            blatt.preview(zeichen)
            blatt.confirm()
            #expect(blatt.current.choice == nil)
            #expect(blatt.confirmedText == nil)
            blatt.choose(zeichen)
            blatt.confirm()
            let tastenwert = ["(", ")", ","].contains(zeichen) ? zeichen : nil
            #expect(blatt.confirmedText == tastenwert)
        }
        var korrektur = schreiben(.rechnung, "8+")
        korrektur.add()
        korrektur.preview("6")
        #expect(korrektur.confirmedText == nil)
        korrektur.choose("7")
        #expect(korrektur.confirmedText == nil)
        korrektur.confirm()
        #expect(korrektur.confirmedText == "8+7")
    }

    @Test func vorzeichenStehtNurImErstenFeldUndBrauchtEineZiffer() {
        for art in [Stellenblatt.Art.zwischenwert, .vorzeichen] {
            var blatt = Stellenblatt(art)
            blatt.preview("−")
            #expect(blatt.current.choice == "−")
            blatt.confirm()
            #expect(blatt.confirmedText == nil)
            #expect(blatt.canAdd && !blatt.canSplit)
            blatt.split()
            #expect(blatt.trennung == nil)
            blatt.add()
            for zeichen in ["−", "-", "+", "×", "÷", ",", ".", "(", ")", "="] {
                blatt.choose(zeichen)
                #expect(blatt.current.choice == nil)
                blatt.preview(zeichen)
                #expect(blatt.current.choice == nil)
            }
            blatt.choose("4")
            blatt.confirm()
            #expect(blatt.confirmedText == "−4")
            #expect(blatt.canSplit == (art == .zwischenwert))
            blatt.disablePreview()
            #expect(blatt.confirmedText == nil)
            #expect(blatt.active == 1 && blatt.current.confirmed)
            blatt.select(0)
            blatt.choose("2")
            blatt.confirm()
            #expect(blatt.confirmedText == "24")
        }
    }

    @Test func stellenGrenzenGeltenAuchNachDerVorzeichenkorrektur() {
        for art in [Stellenblatt.Art.zwischenwert, .vorzeichen] {
            let ziffern = art == .vorzeichen ? "123456789012345" : "123456789012"
            var blatt = schreiben(art, "−" + ziffern)
            #expect(blatt.confirmedText == "−" + ziffern)
            #expect(!blatt.canAdd)
            blatt.select(0)
            blatt.preview("0")
            blatt.confirm()
            #expect(!blatt.canAdd && !blatt.canSplit)
            #expect(blatt.confirmedText == nil)
            blatt.removeLast()
            #expect(blatt.confirmedText == "0" + String(ziffern.dropLast()))
        }
        var blatt = schreiben(.zwischenwert, "−999999999999", "000001")
        #expect(blatt.confirmedText == "−999999999999,000001")
        #expect(!blatt.canAdd && !blatt.canSplit)
        blatt.select(0)
        blatt.choose("8")
        blatt.confirm()
        #expect(blatt.confirmedText == nil)
        blatt.removeLast()
        #expect(blatt.confirmedText == nil && !blatt.canAdd)
        blatt.select(0)
        blatt.choose("−")
        blatt.confirm()
        #expect(blatt.confirmedText == "−999999999999,00000")
        #expect(blatt.canAdd)
        var ohneGanze = schreiben(.zwischenwert, "2", "1")
        ohneGanze.select(0)
        ohneGanze.choose("−")
        ohneGanze.confirm()
        #expect(ohneGanze.confirmedText == nil)
        #expect(!ohneGanze.canAdd)
        ohneGanze.removeLast()
        #expect(ohneGanze.canAdd && !ohneGanze.canSplit)
    }

    @Test func ersteLeermeldungBehaeltDieGetippteZifferUndIhreBestaetigung() {
        for art in arten + [.bruchaufgabe, .bruchwert] {
            for zahl in 0...9 {
                var blatt = Stellenblatt(art)
                var meldung = Strichwechsel(leer: true)
                blatt.choose(String(zahl))
                for bestätigt in [false, true] {
                    if bestätigt { blatt.confirm() }
                    for _ in 0..<3 {
                        if meldung.übernehmen(leer: true) { blatt.drawingChanged(at: 0) }
                        #expect(blatt.current.choice == String(zahl))
                        #expect(blatt.current.confirmed == bestätigt)
                        if art == .geld { #expect(blatt.canSplit == bestätigt) }
                    }
                }
            }
        }
    }

    @Test func zeichnenUndWegwischenHebenDieBestaetigungWeiterhinAuf() {
        for leer in [true, false] {
            var meldung = Strichwechsel(leer: leer)
            var blatt = schreiben(.geld, "6", "26")
            for nächste in [false, false, true] {
                let geändert = meldung.übernehmen(leer: nächste)
                #expect(geändert)
                if geändert { blatt.drawingChanged(at: 2) }
                #expect(blatt.confirmedText == nil && blatt.current.choice == nil)
                #expect(blatt.fields[0].confirmed && blatt.fields[1].confirmed)
                blatt.choose("5")
                blatt.confirm()
                #expect(blatt.confirmedText == "6.25")
            }
            let doppelt = meldung.übernehmen(leer: true)
            #expect(!doppelt)
            var erneut = Strichwechsel(leer: false)
            let gelöscht = erneut.übernehmen(leer: true)
            #expect(gelöscht)
        }
    }

    @Test func alleRappenKorrekturenErstNachBestaetigungMitLeerenMeldungen() {
        var anzahl = 0
        for chf in 0...9 {
            for zehner in 0...9 {
                for einer in 0...9 {
                    for neu in 0...9 {
                        var b = Stellenblatt(.geld)
                        var signal = Strichwechsel(leer: true)
                        b.choose(String(chf))
                        if signal.übernehmen(leer: true) { b.drawingChanged(at: 0) }
                        #expect(!b.canSplit)
                        b.confirm()
                        if signal.übernehmen(leer: true) { b.drawingChanged(at: 0) }
                        #expect(b.canSplit)
                        b.split()
                        b.choose(String(zehner))
                        b.confirm()
                        #expect(b.confirmedText == nil && b.canAdd)
                        b.add()
                        b.choose(String(einer))
                        b.confirm()
                        #expect(b.confirmedText == "\(chf).\(zehner)\(einer)")
                        b.drawingChanged(at: 2)
                        #expect(b.confirmedText == nil)
                        b.choose(String(neu))
                        #expect(b.confirmedText == nil)
                        b.confirm()
                        if signal.übernehmen(leer: true) { b.drawingChanged(at: 2) }
                        #expect(b.confirmedText == "\(chf).\(zehner)\(neu)")
                        anzahl += 1
                    }
                }
            }
        }
        #expect(anzahl == 10_000)
    }
}
