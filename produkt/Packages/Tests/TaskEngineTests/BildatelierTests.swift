import TaskEngine
import Testing

struct BildatelierTests {
    @Test func vergleichZumVorlesenMitBeidenHilfenUndVorlage() throws {
        for klasse in 1...6 {
            var b = try #require(Bildatelier(klasse: klasse))
            b.prüfen()
            let leer = try #require(b.vergleich)
            #expect(leer.rückmeldung(b.gespräch) == [leer.text])
            b.helfen()
            b.helfen()
            b.vorlageLaden()
            b.prüfen()
            let v = try #require(b.vergleich)
            let teile = v.rückmeldung(b.gespräch)
            #expect(teile.first == v.text && teile.last == b.gespräch)
            #expect(teile.contains(v.herkunft.rawValue))
            #expect(teile.contains("Vor dem Vergleich waren zwei Hilfen offen."))
            #expect(teile.contains("Vor dem Vergleich war die Vorlage offen.") == v.vorlageGeöffnet)
        }
    }

    @Test func jedeKlasseHatZweiVerschiedeneAuftraege() throws {
        #expect(Bildatelier(klasse: 0) == nil)
        #expect(Bildatelier(klasse: 7) == nil)
        #expect(Set(Bildatelier.angebote.map(\.klasse)) == Set(1...6))
        #expect(Set(Bildatelier.angebote.map(\.code)).count == 6)
        var texte = Set<String>()
        for klasse in 1...6 {
            var r = try #require(Bildatelier(klasse: klasse))
            #expect(r.angebot.fach == .gestalten)
            #expect(r.angebot.klasse == klasse)
            #expect(r.angebot.code.hasPrefix("BG."))
            for variante in [false, true] {
                #expect(r.zweite == variante)
                texte.insert(r.auftrag)
                #expect(r.tipp != r.teilschritt)
                r.prüfen()
                #expect(r.vergleich?.stand == .leer)
                #expect(r.erster == nil)
                r.weiter()
                #expect(r.zweite == variante)
                r.vorlageLaden()
                r.prüfen()
                #expect(r.vergleich?.stand == .passt)
                #expect(r.vergleich?.herkunft == .vorlage)
                #expect(r.vergleich?.vorlageGeöffnet == true)
                #expect(r.vergleich?.nachRückmeldung == false)
                if !variante {
                    let davor = r.erster
                    r.weiter()
                    #expect(r.vorher == davor)
                    #expect(!r.kannZurück && r.bild.isEmpty && !r.vorlageGeöffnet)
                    #expect(r.vergleich == nil && r.erster == nil)
                    r.zurück()
                    #expect(r.bild.isEmpty)
                }
            }
        }
        #expect(texte.count == 12)
        #expect(Set(Bildatelier.Farbe.allCases.map(\.zeichen)).count == 4)
    }

    @Test func zweiAndereWerkeUndVorlageErfuellenDieselbeRegel() throws {
        for klasse in 1...6 {
            var r = try #require(Bildatelier(klasse: klasse))
            for variante in [false, true] {
                var a = r
                var b = r
                var c = r
                a.vorlageLaden()
                a.prüfen()
                gestalten(&b, anders: false)
                gestalten(&c, anders: true)
                b.prüfen()
                c.prüfen()
                #expect(a.bild != b.bild && b.bild != c.bild)
                #expect(a.vergleich?.stand == .passt)
                #expect(b.vergleich?.stand == .passt, "Klasse \(klasse), zweites Bild \(variante)")
                #expect(c.vergleich?.stand == .passt, "Klasse \(klasse), zweites Bild \(variante)")
                #expect(a.vergleich?.text == b.vergleich?.text && b.vergleich?.text == c.vergleich?.text)
                #expect(a.vergleich?.herkunft == .vorlage)
                #expect(b.vergleich?.herkunft == .gesetzt && c.vergleich?.herkunft == .gesetzt)
                #expect(b.vergleich?.vorlageGeöffnet == false && c.vergleich?.vorlageGeöffnet == false)
                r = b
                r.weiter()
            }
        }
    }

    private func gestalten(_ r: inout Bildatelier, anders: Bool) {
        let x: Bildatelier.Form = anders ? .vogel : .segel
        let y: Bildatelier.Form = anders ? .fisch : .blatt
        let a: Bildatelier.Farbe = anders ? .wald : .nacht
        let b: Bildatelier.Farbe = anders ? .nacht : .see
        switch r.klasse {
        case 1:
            for i in r.zweite ? [7, 11, 15] : [13, 14, 15] {
                r.setzen(i, form: x, farbe: i == 15 ? a : b)
            }
        case 2:
            if r.zweite {
                r.setzen(2, form: x, farbe: .mohn)
                r.setzen(3, form: y, farbe: .see)
                r.setzen(10, form: y, farbe: .mohn)
                r.setzen(15, form: x, farbe: .see)
            } else {
                r.setzen(4, form: .fisch, farbe: a)
                r.setzen(7, form: .fisch, farbe: b)
                r.setzen(12, form: .blatt, farbe: b)
                r.setzen(15, form: .blatt, farbe: a)
            }
        case 3:
            r.setzen(10, form: x, farbe: a)
            r.setzen(15, form: y, farbe: b)
            r.setzen(r.zweite ? 14 : 11, form: x, farbe: b)
            r.setzen(r.zweite ? 11 : 14, form: y, farbe: a)
        case 4:
            r.setzen(1, form: x, farbe: a, gedreht: true)
            r.setzen(4, form: y, farbe: b)
            r.setzen(r.zweite ? 13 : 2, form: x, farbe: a)
            r.setzen(r.zweite ? 8 : 7, form: y, farbe: b, gedreht: true)
        case 5:
            r.setzen(3, form: x, farbe: a)
            r.setzen(3, form: .blatt, farbe: b, vorne: true)
            r.setzen(8, form: r.zweite ? x : y, farbe: b)
            r.setzen(8, form: r.zweite ? x : .blatt, farbe: a, vorne: true)
        default:
            for i in [1, 5, 12] {
                r.setzen(i, form: x, farbe: a)
                r.setzen(i + 2, form: r.zweite ? y : x, farbe: r.zweite ? a : b)
            }
        }
    }

    @Test func dieGleicheFlaecheKannUnterschiedlicheHerkunftHaben() throws {
        var r = try #require(Bildatelier(klasse: 1))
        r.vorlageLaden()
        let vorher = r.bild
        r.setzen(0, form: .blatt, farbe: .see)
        #expect(r.herkunft == .vorlage && r.bild == vorher)
        r.setzen(1, form: .fisch, farbe: .nacht)
        r.prüfen()
        #expect(r.vergleich?.stand == .weiterarbeiten && r.herkunft == .gemischt)
        r.zurück()
        #expect(r.vergleich == nil && r.bild == vorher && r.herkunft == .vorlage)
        r.zurück()
        #expect(r.herkunft == .leer && !r.kannZurück)
        for i in 0...2 { r.setzen(i, form: .blatt, farbe: i == 1 ? .mohn : .see) }
        r.prüfen()
        let treffer = try #require(r.vergleich)
        #expect(treffer.herkunft == .gesetzt && treffer.vorlageGeöffnet)
        #expect(treffer.nachRückmeldung && treffer.stand == .passt)
        #expect(r.erster?.herkunft == .gemischt && r.erster?.stand == .weiterarbeiten)
    }

    @Test func jedesBildBrauchtAlleGefordertenTeileUndErlaubtUndo() throws {
        for klasse in 1...6 {
            var r = try #require(Bildatelier(klasse: klasse))
            for _ in 0...1 {
                gestalten(&r, anders: false)
                r.prüfen()
                let vorher = r.bild
                let erster = try #require(r.erster)
                #expect(erster.hilfen == 0 && !erster.vorlageGeöffnet)
                for i in vorher.keys {
                    r.entfernen(i)
                    #expect(r.vergleich == nil)
                    r.prüfen()
                    #expect(r.vergleich?.stand == .weiterarbeiten, "Klasse \(klasse), Feld \(i)")
                    r.zurück()
                    #expect(r.bild == vorher)
                }
                for _ in 0...3 { r.helfen() }
                #expect(r.hilfen == 2 && r.erster == erster)
                r.vorlageLaden()
                r.zurück()
                r.prüfen()
                #expect(r.bild == vorher && r.erster == erster)
                #expect(r.vergleich?.hilfen == 2 && r.vergleich?.vorlageGeöffnet == true)
                r.weiter()
            }
        }
    }

    @Test func amRandUmbrechenUndWiderspruechlicheGruppenBleibenOffen() throws {
        var band = try #require(Bildatelier(klasse: 1))
        for i in [3, 4, 5] { band.setzen(i, form: .segel, farbe: .wald) }
        band.prüfen()
        #expect(band.vergleich?.stand == .weiterarbeiten)
        band.weiter()
        for i in [2, 6, 10, 14] { band.setzen(i, form: .fisch, farbe: .see) }
        band.prüfen()
        #expect(band.vergleich?.stand == .weiterarbeiten)
        var kasten = try #require(Bildatelier(klasse: 2))
        kasten.vorlageLaden()
        kasten.setzen(3, form: .fisch, farbe: .see)
        kasten.prüfen()
        #expect(kasten.vergleich?.stand == .weiterarbeiten)
        var fenster = try #require(Bildatelier(klasse: 3))
        for i in [3, 4, 7, 8] {
            fenster.setzen(i, form: i > 4 ? .fisch : .blatt, farbe: i.isMultiple(of: 2) ? .see : .wald)
        }
        fenster.prüfen()
        #expect(fenster.vergleich?.stand == .weiterarbeiten)
    }

    @Test func spiegelungUndBildpaarVerlangenAllePartner() throws {
        var spiegel = try #require(Bildatelier(klasse: 4))
        spiegel.vorlageLaden()
        spiegel.setzen(3, form: .segel, farbe: .see)
        spiegel.prüfen()
        #expect(spiegel.vergleich?.stand == .weiterarbeiten)
        #expect(spiegel.vergleich?.text.contains("Richtung") == true)
        spiegel.weiter()
        spiegel.vorlageLaden()
        spiegel.setzen(12, form: .segel, farbe: .nacht, gedreht: true)
        spiegel.prüfen()
        #expect(spiegel.vergleich?.stand == .weiterarbeiten)
        var paar = try #require(Bildatelier(klasse: 6))
        paar.vorlageLaden()
        paar.setzen(15, form: .fisch, farbe: .wald)
        paar.prüfen()
        #expect(paar.vergleich?.stand == .weiterarbeiten)
        paar.weiter()
        paar.vorlageLaden()
        paar.setzen(2, form: .blatt, farbe: .mohn)
        paar.prüfen()
        #expect(paar.vergleich?.stand == .weiterarbeiten)
    }

    @Test func leereUndUngueltigeFelderSowieVerdeckteSchichten() throws {
        var r = try #require(Bildatelier(klasse: 5))
        for i in [-1, 16, Int.max] { r.setzen(i, form: .blatt, farbe: .see) }
        r.setzen(1, form: .blatt, farbe: .see, vorne: true)
        #expect(!r.kannZurück && r.bild.isEmpty)
        r.vorlageLaden()
        r.setzen(5, form: .segel, farbe: .mohn, vorne: true)
        #expect(r.herkunft == .vorlage)
        r.setzen(5, form: .fisch, farbe: .mohn)
        r.prüfen()
        #expect(r.vergleich?.stand == .weiterarbeiten)
        #expect(r.herkunft == .gemischt)
        r.entfernen(5)
        #expect(r.bild[5]?.vorne == nil)
        #expect(r.bild[5]?.hinten.form == .fisch)
        r.leeren()
        #expect(r.herkunft == .leer)
        r.zurück()
        #expect(r.herkunft == .gemischt)
    }

    @Test func schichtungBestaetigtDiePassendeEbeneUndBenenntDieFehlende() throws {
        for zweite in [false, true] {
            for vorne in [false, true] {
                for hinten in [false, true] {
                    var r = try #require(Bildatelier(klasse: 5))
                    if zweite { r.vorlageLaden(); r.prüfen(); r.weiter() }
                    r.setzen(9, form: .blatt, farbe: .see)
                    r.setzen(9, form: .segel, farbe: .mohn, vorne: true)
                    r.setzen(1, form: hinten ? .blatt : .fisch, farbe: .see)
                    r.setzen(1, form: vorne ? .segel : .vogel, farbe: .mohn, vorne: true)
                    r.prüfen()
                    let v = try #require(r.vergleich)
                    let fest = zweite ? hinten : vorne
                    let wechsel = zweite ? !vorne : !hinten
                    #expect((v.stand == .passt) == (fest && wechsel))
                    if !fest || !wechsel {
                        #expect(v.text.contains("Zeile 1, Spalte 2 und Zeile 3, Spalte 2"))
                        #expect(v.text.contains("zweimal dieselbe") == !fest)
                        #expect(v.text.contains("zwei verschiedene") == !wechsel)
                    }
                }
            }
        }
    }
}
