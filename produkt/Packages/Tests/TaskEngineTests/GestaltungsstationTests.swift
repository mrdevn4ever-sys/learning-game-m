import Foundation
import Testing
@testable import TaskEngine

struct GestaltungsstationTests {
    @Test func zeichnungBleibtNachAusschoepfenDerRuecknahmenSichtbar() throws {
        var bild = Kontrasttafel()
        try #require(bild.anwenden(.malen(0, .sonne)) == true)
        try #require(bild.anwenden(.zurück) == true)
        #expect(!bild.begonnen)
        try #require(bild.anwenden(.malen(0, .sonne)) == true)
        for n in 0..<32 {
            let farbe: Kontrasttafel.Farbe = n.isMultiple(of: 2) ? .nacht : .beere
            try #require(bild.anwenden(.malen(1, farbe)) == true)
        }
        for _ in 0..<32 { try #require(bild.anwenden(.zurück) == true) }
        #expect(!bild.kannZurück && bild.farben[0] == .sonne && bild.begonnen)
        #expect(bild.bericht.contains("Entwurf noch offen"))
    }

    typealias ID = Stationsjournal.Kennung
    typealias Schritt = Stationsjournal.Schritt

    private func tun(_ h: inout Lernreise, _ id: ID, _ aktion: Schritt, erlaubt: Bool = true) throws {
        let alt = h
        let ok = h.anwenden(.stationV1(id, aktion), zeit: 100)
        try #require(ok == erlaubt, "\(id.code) · \(aktion)")
        if !erlaubt { #expect(h == alt) }
    }

    @Test func vollstaendigerRueckabgleichDerVerweiseJeKanton() throws {
        let neu = Lernstation.gestaltung
        try #require(neu.count == 95 && Set(neu.map(\.code)).count == 95)
        #expect(Set(neu.map(\.auftrag)).count == 95 && Set(neu.compactMap(\.merkmal)).count == 95)
        for k in Reisekanton.allCases {
            let r = try #require(Werkstattregister(k))
            let codes = Set(r.plan.zeilen.flatMap { z in z.stufen.map(z.verweis) })
            #expect(codes.count == 1281)
            #expect(Set(codes.filter(r.ohneMusikbezug)) == Set(neu.map(\.code)))
            #expect(codes.filter(r.ohneZuordnung).isEmpty)
            for fach in [Reisefach.gestalten, .technik] {
                let bild = fach == .gestalten
                let liste = Lernstation.liste(fach)
                let bisher = neu.filter { $0.fach == fach }
                #expect(bisher.count == (bild ? 54 : 41))
                #expect(liste.filter { !$0.parallel } == bisher + Lernstation.zusatz.filter { $0.fach == fach })
                #expect(liste == bisher + Lernstation.weitere.filter { $0.fach == fach })
                #expect(liste.filter { !$0.parallel }.count == (bild ? 65 : 51))
                #expect(liste.count == (bild ? 78 : 64))
                #expect(Set(liste.map(\.bereich)).count == 3)
                #expect(codes.filter { $0.hasPrefix(bild ? "BG." : "TTG.") }.count == (bild ? 78 : 64))
                #expect(r.aufbauten(fach: fach, zyklus: nil, nurLücken: true, aktuell: true).isEmpty)
                for klasse in 1...6 {
                    let stationen = Lernstation.angebot(k, klasse, fach: fach)
                    #expect(!stationen.isEmpty && stationen == liste.filter { $0.klasse == klasse })
                }
                for s in liste {
                    try #require(r.zuordnung(s.code) == s && r.mitMusik(s.code) == nil)
                    let zyklus = s.klasse < 3 ? 1 : 2
                    let treffer = r.aufbauten(fach: fach, zyklus: zyklus, nurLücken: false, suche: s.titel, aktuell: true)
                    let fund = treffer.filter { z in
                        r.plan.stufen(z, zyklus: zyklus).contains { z.verweis($0) == s.code }
                    }
                    try #require(fund.count == 1)
                    let z = fund[0]
                    #expect(z.code == s.aufbau && s.strang == z.code + "." + (z.strang ?? ""))
                    let ort = k == .luzern ? "LU" : "BE"
                    #expect(z.url == "https://\(ort.lowercased()).lehrplan.ch/container/\(ort)_DE_Fachbereich_GES.pdf")
                    #expect(z.ausgabe == (k == .luzern ? "2016-02-29" : "2016-06-23"))
                }
            }
        }
    }

    @Test func wahlfreiGeplanteIdeenBeiderFaecherMitAllenFormulierungen() throws {
        try #require(Lernstation.gestaltung.count == 95)
        for s in Lernstation.gestaltung {
            for k in Reisekanton.allCases {
                var h = Lernreise()
                _ = h.anwenden(.profil(k, s.klasse), zeit: 100)
                for nr in 1...2 {
                    let id = ID(s.code, k, nr)
                    try tun(&h, id, .öffnen)
                    let b = try #require(h.stationen.blatt(k, s.code))
                    let werk = try #require(b.werk)
                    #expect(werk.ideen.count == 3)
                    #expect(b.vorlesetext(.auftrag)?.contains(s.werkhinweis) == true)
                    let spricht = try #require(b.vorlesetext(.werkzeug))
                    #expect(spricht.contains(s.fach == .gestalten ? "hell" : "fünf Sekunden"))
                    try tun(&h, id, .anfragen(.werkzeug))
                    try tun(&h, id, .rückmeldung(1, .gestartet))
                    #expect(b.vorlesetext(.auftrag)?.contains(werk.merkmal) == true)
                    #expect((werk.bild == nil) == (s.fach == .technik))
                    #expect((werk.falten == nil) == (s.fach == .gestalten))
                    try tun(&h, id, .zurFrage, erlaubt: false)
                    try tun(&h, id, .planen(.auslassen), erlaubt: false)
                    try tun(&h, id, .werk(.einschätzen(.ja)), erlaubt: false)
                    try tun(&h, id, .werk(.beginnen(-1)), erlaubt: false)
                    try tun(&h, id, .werk(.beginnen(3)), erlaubt: false)
                    if nr == 1 {
                        try tun(&h, id, .werk(.beginnen(0)))
                        try tun(&h, id, .werk(.auslassen), erlaubt: false)
                        try tun(&h, id, .werk(.ändern(2, .vergleichen)), erlaubt: false)
                        try tun(&h, id, .werk(.beenden), erlaubt: false)
                        try tun(&h, id, .werk(.einschätzen(.nein)))
                        try tun(&h, id, .werk(.ändern(1, .vergleichen)))
                        try tun(&h, id, .werk(.einschätzen(.offen)))
                        try tun(&h, id, .werk(.ändern(2, .eigener)))
                        try tun(&h, id, .werk(.einschätzen(.ja)))
                        try tun(&h, id, .werk(.beenden))
                    } else {
                        try tun(&h, id, .werk(.auslassen))
                    }
                    try tun(&h, id, .werk(.beginnen(0)), erlaubt: false)
                    try tun(&h, id, .zurFrage)
                    try tun(&h, id, .werk(.bild(.vorlage)), erlaubt: false)
                    try tun(&h, id, .anfragen(.werkzeug), erlaubt: false)
                    #expect(s.lesen("Vielleicht oder doch anders") == nil)
                    let varianten = try #require(s.varianten)
                    for text in varianten {
                        let e = try #require(s.lesen(text))
                        #expect(e == .umschreibung)
                        var test = h
                        try tun(&test, id, .abgeben(e))
                        #expect(test.stationen.belege.last?.passt == true)
                        #expect(s.lesen(text + " oder " + s.antworten[1 - s.richtig]) == nil)
                    }
                    for i in 0...1 {
                        let e = try #require(s.lesen(s.antworten[i]))
                        var test = h
                        try tun(&test, id, .abgeben(e))
                        #expect(test.stationen.belege.last?.passt == (i == s.richtig))
                    }
                    try tun(&h, id, .auswahl)
                    try tun(&h, id, .abgeben(.umschreibung), erlaubt: false)
                    for i in 0...1 {
                        var test = h
                        try tun(&test, id, .abgeben(.wahl(i)))
                        #expect(test.stationen.belege.last?.passt == ((nr == 1 ? i : 1 - i) == s.richtig))
                    }
                    try tun(&h, id, .abgeben(.wahl(nr == 1 ? s.richtig : 1 - s.richtig)))
                    let beleg = try #require(h.stationen.belege.last)
                    #expect(beleg.passt && beleg.bericht.contains(s.grenze))
                    #expect(beleg.bericht.contains("sicheren Werkzeuggebrauch"))
                    #expect(beleg.bericht.contains(nr == 1 ? "Überarbeitungen · 2" : "Keine Werkidee"))
                    #expect(h.stationen.stand(k, s.code, jetzt: 86_500) == (nr == 1 ? .warten(259_300) : .fällig))
                }
            }
        }
    }

    private func malen(_ t: inout Kontrasttafel, _ z: Kontrasttafel.Zug, ok: Bool = true) throws {
        let alt = t
        let neu = t.anwenden(z)
        try #require(neu == ok, "\(z)")
        if !ok { #expect(t == alt) }
    }

    @Test func papierideenBeginnenBeimBildUndErreichenAlleSechsVersuche() throws {
        typealias Idee = Kontrasttafel.Papieridee
        var leer = [Kontrasttafel.Farbe](repeating: .frei, count: 16)
        leer[0] = .eis
        #expect(Kontrasttafel.fremdbild(leer)?.papieridee == .paar)
        leer[5] = .nacht
        #expect(Kontrasttafel.fremdbild(leer)?.papieridee == .ecke)
        let starts: [Idee] = [.winkel, .winkel, .winkel, .insel, .streifen, .wechsel]
        try #require(Idee.allCases.count == starts.count)
        for (idee, start) in zip(Idee.allCases, starts) {
            let bild = try #require(Kontrasttafel.fremdbild(idee.beispiel))
            #expect(bild.papieridee == start)
            var besucht = Set<Int>()
            var aktuell = idee
            for _ in 0..<6 {
                besucht.insert(aktuell.rawValue)
                aktuell = aktuell.nächste
            }
            #expect(aktuell == idee && besucht.count == 6)
        }
    }

    @Test func papierbeispielePruefenZeilenUndSpaltenGetrennt() throws {
        let soll = [(1, 0), (1, 0), (1, 1), (2, 2), (0, 12), (12, 12)]
        var texte = Set<String>()
        for (idee, paar) in zip(Kontrasttafel.Papieridee.allCases, soll) {
            let b = idee.blatt
            for text in [b.titel, b.auftrag, b.tipp, b.vergleich, b.weiter, idee.auflösung] {
                #expect(!text.isEmpty)
                texte.insert(text)
            }
            let zeilen = b.raster.split(separator: "/")
            try #require(zeilen.count == 4 && zeilen.allSatisfy { $0.count == 4 })
            let beispiel = try #require(Kontrasttafel.fremdbild(idee.beispiel))
            let waagrecht = beispiel.kanten.filter { $0.0 / 4 == $0.1 / 4 }
            let senkrecht = beispiel.kanten.filter { $0.0 % 4 == $0.1 % 4 }
            #expect(waagrecht.count == paar.0 && senkrecht.count == paar.1)
            #expect(beispiel.urheberschaft == .unknown && beispiel.kreativität == .unknown)
        }
        #expect(texte.count == 36)
    }

    @Test func einFarbwechselImFensterVeraendertGenauDieNachbarseiten() throws {
        for i in 0..<16 {
            var f = Kontrasttafel.Papieridee.wechsel.beispiel
            try #require(f.count == 16)
            f[i] = f[i] == .sonne ? .nacht : .sonne
            let neu = try #require(Kontrasttafel.fremdbild(f))
            let rand = [i / 4, i % 4].filter { $0 == 0 || $0 == 3 }.count
            #expect(neu.kanten.count == 20 + rand)
        }
    }

    @Test func papierbeispielBleibtVonVorlageUndEigenemWerkGetrennt() throws {
        var t = Kontrasttafel()
        try malen(&t, .malen(0, .sonne))
        try malen(&t, .malen(5, .nacht))
        try malen(&t, .vergleichen(.lebhaft))
        let alt = t
        let bild = try #require(t.letzter)
        let idee = bild.papieridee
        #expect(idee == .ecke && bild.kanten.isEmpty)
        var muster = idee.beispiel
        try #require(muster.count == 16)
        muster[1] = .frei
        muster[4] = .nacht
        let auch = try #require(Kontrasttafel.fremdbild(muster))
        #expect(auch.kanten.count == 1 && auch.hinweis.contains("A1 und A2"))
        #expect(!t.vorlageGeöffnet && t == alt && !t.bericht.contains(idee.blatt.titel))
    }

    @Test func nurEinVergleichbaresBildNimmtDieWahlAn() throws {
        var t = Kontrasttafel()
        #expect(Kontrasttafel.Wirkungswahl(.ruhig, für: t) == nil)
        try malen(&t, .malen(0, .sonne))
        let vorher = t
        for wirkung in Kontrasttafel.Wirkung.allCases {
            let w = try #require(Kontrasttafel.Wirkungswahl(wirkung, für: t))
            #expect(w.aktuell(t) == wirkung)
            #expect(t == vorher && t.letzter == nil)
        }
        try malen(&t, .vergleichen(.offen))
        #expect(Kontrasttafel.Wirkungswahl(.lebhaft, für: t) == nil)
        try malen(&t, .überarbeiten(.form))
        #expect(Kontrasttafel.Wirkungswahl(.anders, für: t) == nil)
    }

    @Test func zweiteWahlGiltFuerDasNeueBild() throws {
        var t = Kontrasttafel()
        try malen(&t, .malen(0, .sonne))
        let vorher = try #require(Kontrasttafel.Wirkungswahl(.ruhig, für: t))
        try malen(&t, .malen(0, .sonne), ok: false)
        #expect(vorher.aktuell(t) == .ruhig)
        try malen(&t, .malen(1, .nacht))
        #expect(vorher.aktuell(t) == nil)
        let neu = try #require(Kontrasttafel.Wirkungswahl(.lebhaft, für: t))
        let wert = try #require(neu.aktuell(t))
        try malen(&t, .vergleichen(wert))
        #expect(t.erster?.wirkung == .lebhaft && neu.aktuell(t) == nil)
        #expect(t.erster?.hinweis.contains("A1 und B1") == true)
        #expect(!t.bericht.contains("ruhig"))
    }

    @Test func musterUndRueckkehrHabenEinenEigenenEindruck() throws {
        var t = Kontrasttafel()
        try malen(&t, .vorlage)
        let w = try #require(Kontrasttafel.Wirkungswahl(.ruhig, für: t))
        try malen(&t, .malen(0, .sonne))
        try malen(&t, .malen(0, .nacht))
        #expect(t.farben == Kontrasttafel.beispiel && w.aktuell(t) == nil)
        try malen(&t, .leeren)
        #expect(w.aktuell(t) == nil)
        try malen(&t, .malen(0, .sonne))
        try malen(&t, .vergleichen(.anders))
        try malen(&t, .überarbeiten(.offen))
        try malen(&t, .vorlage)
        #expect(t.herkunft == .vorlage && w.aktuell(t) == nil)
        #expect(Kontrasttafel.Wirkungswahl(.offen, für: t)?.aktuell(t) == .offen)
    }

    @Test func lupenwegeNennenBeideOrteUndAlleFarben() throws {
        var zahl = 0
        for a in 0..<16 {
            for b in (a + 1)..<16 {
                let abstand = abs(a % 4 - b % 4) + abs(a / 4 - b / 4)
                for x in Kontrasttafel.Farbe.allCases where x != .frei {
                    for y in Kontrasttafel.Farbe.allCases where y != .frei {
                        var raster = [Kontrasttafel.Farbe](repeating: .frei, count: 16)
                        raster[a] = x
                        raster[b] = y
                        let bild = try #require(Kontrasttafel.fremdbild(raster))
                        if abstand == 1 && x.hell != y.hell {
                            let richtung = a / 4 == b / 4 ? "rechts davon" : "darunter"
                            let von = Kontrasttafel.ort(a), bis = Kontrasttafel.ort(b)
                            let zeile = "\(von) ist \(x.rawValue). \(bis) \(richtung) ist \(y.rawValue)."
                            #expect(bild.kantenwege == [zeile])
                            zahl += 1
                        } else {
                            #expect(bild.kantenwege.isEmpty)
                        }
                    }
                }
            }
        }
        #expect(zahl == 192)
    }

    @Test func anDerEckeFuehrtDerTippAufEinFreiesZwischenfeld() throws {
        var zahl = 0
        for a in 0..<16 {
            for b in 0..<16 where abs(a % 4 - b % 4) == 1 && abs(a / 4 - b / 4) == 1 {
                var raster = [Kontrasttafel.Farbe](repeating: .frei, count: 16)
                raster[a] = .eis
                raster[b] = .beere
                let bild = try #require(Kontrasttafel.fremdbild(raster))
                let mitte = a + (b % 4 - a % 4)
                #expect(!bild.erfüllt && bild.lupentipp.contains("Ecke"))
                #expect(bild.lupentipp.contains("Dunkelrot auf " + Kontrasttafel.ort(mitte)))
                #expect(raster[mitte] == .frei)
                raster[mitte] = .beere
                #expect(Kontrasttafel.fremdbild(raster)?.kantenwege.count == 1)
                zahl += 1
            }
        }
        #expect(zahl == 36)
    }

    @Test func jedesEinzelfeldBekommtEinenAusfuehrbarenTipp() throws {
        for i in 0..<16 {
            for f in Kontrasttafel.Farbe.allCases where f != .frei {
                var raster = [Kontrasttafel.Farbe](repeating: .frei, count: 16)
                raster[i] = f
                let bild = try #require(Kontrasttafel.fremdbild(raster))
                let tipp = bild.lupentipp
                let farbe: Kontrasttafel.Farbe = f.hell == true ? .nacht : .sonne
                let passt = raster.indices.filter { tipp.contains("im freien Feld " + Kontrasttafel.ort($0) + ".") }
                let ziel = try #require(passt.first)
                #expect(passt.count == 1 && raster[ziel] == .frei && tipp.contains(farbe.rawValue))
                raster[ziel] = farbe
                #expect(Kontrasttafel.fremdbild(raster)?.erfüllt == true)
            }
        }
    }

    @Test func volleUndLeereRasterHabenEigeneAnleitungen() throws {
        for f in Kontrasttafel.Farbe.allCases {
            let raster = [Kontrasttafel.Farbe](repeating: f, count: 16)
            let bild = try #require(Kontrasttafel.fremdbild(raster))
            if f == .frei {
                #expect(bild.lupentipp.contains("A1 hell und B1 dunkel"))
            } else {
                #expect(bild.lupentipp.contains("Alle Felder sind belegt"))
                #expect(bild.lupentipp.contains(f.hell == true ? "Dunkelblau" : "Hellgelb"))
            }
            #expect(bild.kantenwege.isEmpty && !bild.erfüllt)
        }
    }

    @Test func schachbrettHatGenau24VerschiedeneSeitenOhneUrteil() throws {
        var t = Kontrasttafel()
        for n in 0..<16 {
            try malen(&t, .malen(n, (n / 4 + n % 4).isMultiple(of: 2) ? .sonne : .nacht))
        }
        try malen(&t, .vergleichen(.offen))
        let bericht = t.bericht
        let bild = try #require(t.letzter)
        #expect(bild.kantenwege.count == 24 && Set(bild.kantenwege).count == 24)
        #expect(bild.lupentipp.contains("Fahre mit dem Finger"))
        #expect(bild.wirkung == .offen && bild.kreativität == .unknown)
        #expect(t.bericht == bericht && !t.bericht.contains("24"))
    }

    @Test func jedesFeldpaarUndAlleHelligkeitsgruppen() throws {
        var kanten = 0
        for a in 0..<16 {
            for b in (a + 1)..<16 {
                let benachbart = abs(a % 4 - b % 4) + abs(a / 4 - b / 4) == 1
                if benachbart { kanten += 1 }
                for x in Kontrasttafel.Farbe.allCases {
                    for y in Kontrasttafel.Farbe.allCases {
                        var f = [Kontrasttafel.Farbe](repeating: .frei, count: 16)
                        f[a] = x
                        f[b] = y
                        let bild = try #require(Kontrasttafel.fremdbild(f))
                        let gültig = benachbart && x != .frei && y != .frei && x.hell != y.hell
                        #expect(bild.erfüllt == gültig)
                        #expect(bild.herkunft == .fremd && bild.urheberschaft == .unknown && bild.kreativität == .unknown)
                    }
                }
            }
        }
        #expect(kanten == 24)
        #expect(Kontrasttafel.fremdbild([]) == nil)
        #expect(Kontrasttafel.fremdbild(Array(repeating: .eis, count: 17)) == nil)
        #expect(Kontrasttafel.ort(15) == "D4")
    }

    @Test func zweiVerschiedeneWerkeUndExakteKopie() throws {
        var t = Kontrasttafel()
        try malen(&t, .vergleichen(.offen), ok: false)
        try malen(&t, .malen(-1, .eis), ok: false)
        try malen(&t, .malen(16, .nacht), ok: false)
        try malen(&t, .malen(0, .eis))
        try malen(&t, .malen(1, .nacht))
        try malen(&t, .vergleichen(.ruhig))
        let a = try #require(t.erster)
        try malen(&t, .malen(2, .nacht), ok: false)
        try malen(&t, .überarbeiten(.aufmerksam))
        try malen(&t, .vergleichen(.anders), ok: false)
        try malen(&t, .leeren)
        for i in 0..<16 { try malen(&t, .malen(i, (i / 4).isMultiple(of: 2) ? .sonne : .beere)) }
        try malen(&t, .vergleichen(.lebhaft))
        let b = try #require(t.letzter)
        let c = try #require(Kontrasttafel.fremdbild(Kontrasttafel.beispiel))
        #expect(a.farben != b.farben && a.erfüllt && b.erfüllt && c.erfüllt)
        #expect(a.wirkung == .ruhig && b.wirkung == .lebhaft && b.grund == .aufmerksam)
        #expect(a.kanten.count == 1 && b.kanten.count == 12 && c.herkunft == .fremd)
        #expect(a.kreativität == .unknown && b.kreativität == .unknown && c.kreativität == .unknown)
        #expect(t.bericht.contains("Geänderte Felder gegenüber dem ersten Bild · 16"))
        #expect(t.erster == a && t.anzahl == 2)
        #expect(t.rückfrage.contains("veränderte Stelle"))
        try malen(&t, .überarbeiten(.form))
        try malen(&t, .leeren)
        try malen(&t, .malen(0, .eis))
        try malen(&t, .malen(1, .nacht))
        try malen(&t, .vergleichen(.offen))
        #expect(t.rückfrage.contains("zurückgekehrt"))
    }

    @Test func vorlageUndRuecknahmeBehaltenDenVerlauf() throws {
        var t = Kontrasttafel()
        try malen(&t, .zurück, ok: false)
        try malen(&t, .vorlage)
        try malen(&t, .vorlage, ok: false)
        try malen(&t, .zurück)
        #expect(t.vorlageGeöffnet && t.herkunft == .raster && t.begonnen)
        try malen(&t, .vorlage)
        try malen(&t, .malen(0, .eis))
        #expect(t.herkunft == .gemischt)
        try malen(&t, .zurück)
        #expect(t.herkunft == .vorlage)
        try malen(&t, .leeren)
        for i in 0..<36 { try malen(&t, .malen(0, i.isMultiple(of: 2) ? .sonne : .beere)) }
        for _ in 0..<32 { try malen(&t, .zurück) }
        #expect(!t.kannZurück && t.herkunft == .gemischt)
        try malen(&t, .vergleichen(.offen))
        #expect(t.bericht.contains("Vorlage im Verlauf geöffnet"))
    }

    private func falte(_ f: inout Faltprobe, _ zug: Faltprobe.Zug, ok: Bool = true) throws {
        let alt = f
        let neu = f.anwenden(zug)
        try #require(neu == ok, "\(zug)")
        if !ok { #expect(f == alt) }
    }

    @Test func jedeFaltungBeiGleicherUndAbweichenderLast() throws {
        var anzahl = 0
        for papier in Faltprobe.Papier.allCases {
            for abstand in [6, 8, 10] {
                for karten in 1...4 {
                    for a in Faltprobe.Schnitt.allCases {
                        var start = Faltprobe()
                        let plan = Faltprobe.Plan(a, papier, karten: karten, abstand: abstand)
                        try falte(&start, .planen(plan, .knick), ok: false)
                        try falte(&start, .planen(plan, nil))
                        try falte(&start, .planen(plan, nil), ok: false)
                        try falte(&start, .melden(.oben))
                        try falte(&start, .planen(plan, nil), ok: false)
                        for b in Faltprobe.Schnitt.allCases where b != a {
                            var f = start
                            let anders = Faltprobe.Plan(b, papier, karten: karten % 4 + 1, abstand: abstand)
                            #expect(f.einwand(anders)?.contains("gleich viele Karten") == true)
                            try falte(&f, .planen(anders, nil), ok: false)
                            let weit = Faltprobe.Plan(b, papier, karten: karten, abstand: abstand == 8 ? 10 : 8)
                            try falte(&f, .planen(weit, nil), ok: false)
                            let p: Faltprobe.Papier = papier == .schreiben ? .zeichnen : .schreiben
                            try falte(&f, .planen(.init(b, p, karten: karten, abstand: abstand), nil), ok: false)
                            try falte(&f, .planen(.init(b, papier, karten: karten, abstand: abstand), nil))
                            #expect(f.vergleich.contains("zu B") && !f.vergleich.contains("Ändere"))
                            try falte(&f, .melden(.biegt))
                            #expect(f.vergleichbar)
                            for c in Faltprobe.Schnitt.allCases where c != a && c != b {
                                var neu = f
                                let neuplan = Faltprobe.Plan(c, papier, karten: karten, abstand: abstand)
                                try falte(&neu, .planen(neuplan, nil), ok: false)
                                try falte(&neu, .planen(neuplan, .knick))
                                #expect(neu.vergleich.contains("A und B") && neu.vergleich.contains("zu C"))
                                try falte(&neu, .melden(.oben))
                                #expect(neu.vergleichbar && !neu.ergänzbar)
                                #expect(neu.vergleich.contains("A und B") && neu.vergleich.contains("A und C"))
                                #expect(neu.reihe.last?.grund == .knick && neu.reihe.first?.plan == plan)
                                #expect(neu.belastbarkeit == .unknown && neu.werkzeuggebrauch == .unknown)
                                anzahl += 1
                            }
                        }
                    }
                }
            }
        }
        #expect(anzahl == 576)
    }

    @Test func fehlendeBeobachtungUndAndereAussagen() throws {
        for a in Faltprobe.Beobachtung.allCases {
            for b in Faltprobe.Beobachtung.allCases {
                var f = Faltprobe()
                try falte(&f, .melden(a), ok: false)
                try falte(&f, .planen(.init(.dach, .zeichnen, karten: 2, abstand: 8), nil))
                try falte(&f, .melden(a))
                try falte(&f, .planen(.init(.rinne, .zeichnen, karten: 2, abstand: 8), nil))
                try falte(&f, .melden(b))
                let offen = [a, b].contains { $0 == .offen || $0 == .plan }
                #expect(f.vergleichbar == !offen)
                #expect(f.vergleich.contains("bleibt der Vergleich offen") == offen)
                #expect(f.vergleich.contains("dasselbe") == (!offen && a == b))
                try falte(&f, .zurück)
                #expect(f.wartet && !f.vergleichbar)
                try falte(&f, .zurück)
                #expect(f.reihe.count == 1 && !f.wartet)
            }
        }
        var leer = Faltprobe()
        for k in [Int.min, 0, 5, Int.max] {
            try falte(&leer, .planen(.init(.rinne, .zeichnen, karten: k, abstand: 8), nil), ok: false)
        }
        try falte(&leer, .planen(.init(.dach, .zeichnen, karten: 3, abstand: 9), nil), ok: false)
        try falte(&leer, .zurück, ok: false)
    }

    @Test func werkmappeMitWiederaufnahmeBeidenAteliersUndProfilgrenzen() throws {
        for code in ["BG.1.A.1.a", "TTG.1.B.2.a"] {
            let s = try #require(Lernstation.finden(code))
            var h = Lernreise()
            let id = ID(s.code, .luzern, 1)
            _ = h.anwenden(.profil(.luzern, s.klasse), zeit: 100)
            var neu = h
            let bild: [Schritt] = [.werk(.bild(.malen(3, .sonne))), .werk(.bild(.malen(7, .beere))),
                                   .werk(.bild(.vergleichen(.ruhig)))]
            let plan: [Schritt] = [.werk(.falten(.planen(.init(.dach, .zeichnen, karten: 2, abstand: 8), nil))),
                                   .werk(.falten(.melden(.plan)))]
            let weg: [Schritt] = [.öffnen, .werk(.beginnen(2)), .hilfe(1), .werk(.einschätzen(.nein)),
                                   .hilfe(2), .werk(.einschätzen(.ja))]
            for z in weg { try tun(&h, id, z) }
            let start = try #require(h.stationen.blatt(.luzern, code)?.werk?.schritte.first)
            #expect(start.hilfen == 0 && start.ersterBlick == .nein && start.hilfenBeimBlick == 1 && start.blick == .ja)
            let fehlt = s.fach == .gestalten ? plan : bild
            let vorhanden = s.fach == .gestalten ? bild : plan
            for z in fehlt { try tun(&h, id, z, erlaubt: false) }
            for z in vorhanden { try tun(&h, id, z) }
            let daten = try JSONEncoder().encode(weg + vorhanden)
            for z in try JSONDecoder().decode([Schritt].self, from: daten) { try tun(&neu, id, z) }
            #expect(neu == h)
            #expect(neu.stationen.werkarchiv(.luzern, klasse: s.klasse, fach: s.fach).isEmpty)
            for z: Schritt in [.werk(.beenden), .zurFrage, .abgeben(.wort(s.richtig))] { try tun(&neu, id, z) }
            let archiv = neu.stationen.werkarchiv(.luzern, klasse: s.klasse, fach: s.fach)
            try #require(archiv.count == 1)
            #expect(archiv[0].bericht.contains("Geänderte Einschätzung"))
            #expect(archiv[0].bericht.contains(s.fach == .gestalten ? "D1 und D2" : "Nur geplant"))
            #expect(neu.stationen.werkarchiv(.bern, klasse: s.klasse, fach: s.fach).isEmpty)
            #expect(neu.stationen.werkarchiv(.luzern, klasse: s.klasse, fach: .musik).isEmpty)
            #expect(neu.stationen.werkarchiv(.luzern, klasse: 6, fach: s.fach).isEmpty)
            #expect(neu.stationen.stand(.luzern, s.code, jetzt: 86_500) == .fällig)
        }
    }

    @Test func vorschlaegeSindGesondertFilterbarUndKeineDoppelzaehlung() throws {
        for k in Reisekanton.allCases {
            let r = try #require(Werkstattregister(k))
            let alle = r.plan.zeilen.flatMap { z in z.stufen.map(z.verweis) }
            let allein = Set(alle.filter { c in
                !r.plan.vorschläge(c).isEmpty && r.plan.kennungen(c).isEmpty &&
                r.werkstätten(c).isEmpty && r.anwendungen(c).isEmpty && r.labor(c) == nil && r.zuordnung(c) == nil
            })
            let zuvor = Set(alle.filter { c in
                !r.plan.vorschläge(c).isEmpty && r.plan.kennungen(c).isEmpty &&
                r.werkstätten(c).isEmpty && r.anwendungen(c).isEmpty && r.labor(c) == nil && r.mitGestaltung(c) == nil
            })
            #expect(zuvor.count == (k == .luzern ? 73 : 74))
            #expect(zuvor.allSatisfy(r.mitZusatz))
            #expect(allein.isEmpty)
            #expect(allein == Set(alle.filter(r.nurVorschlag)))
            #expect(!r.nurVorschlag("BG.99.X"))
            var gefunden = Set<String>()
            for fach in Reisefach.allCases where fach != .bne {
                for z in 1...2 {
                    let f = r.aufbauten(fach: fach, zyklus: z, nurLücken: false, aktuell: true, nurVorschläge: true)
                    let alleImFach = r.aufbauten(fach: fach, zyklus: z, nurLücken: false, aktuell: true)
                    let soll = alleImFach.filter { zeile in
                        r.plan.stufen(zeile, zyklus: z).contains { allein.contains(zeile.verweis($0)) }
                    }
                    #expect(f.map(\.id) == soll.map(\.id))
                    for zeile in f {
                        for c in r.plan.stufen(zeile, zyklus: z).map(zeile.verweis) where allein.contains(c) {
                            gefunden.insert(c)
                        }
                    }
                }
            }
            #expect(gefunden == allein)
            let zeile = try #require(r.plan.zeilen.first { z in
                z.fach == "BG" && z.stufen.contains { zuvor.contains(z.verweis($0)) } &&
                z.stufen.contains { !zuvor.contains(z.verweis($0)) }
            })
            for c in zeile.stufen.map(zeile.verweis) {
                let f = r.aufbauten(fach: .gestalten, zyklus: nil, nurLücken: false, suche: c, aktuell: true, nurVorschläge: true)
                #expect(f.contains { $0.id == zeile.id } == allein.contains(c))
                let neu = r.aufbauten(fach: .gestalten, zyklus: nil, nurLücken: false, suche: c, aktuell: true, nurZusätze: true)
                #expect(neu.contains { $0.id == zeile.id } == zuvor.contains(c))
            }
        }
    }

    @Test func dreiFaltungenNurAusKlarenPaarenVergleichen() throws {
        let alle = Faltprobe.Beobachtung.allCases
        for a in alle {
            for b in alle {
                for c in alle {
                    var f = Faltprobe()
                    try falte(&f, .planen(.init(.dach, .zeichnen, karten: 2, abstand: 8), nil))
                    try falte(&f, .melden(a))
                    try falte(&f, .planen(.init(.rinne, .zeichnen, karten: 2, abstand: 8), nil))
                    try falte(&f, .melden(b))
                    try falte(&f, .planen(.init(.zickzack, .zeichnen, karten: 2, abstand: 8), .knick))
                    try falte(&f, .melden(c))
                    let klar = [a, b, c].map { $0 != .offen && $0 != .plan }
                    #expect(f.vergleichbar == klar.allSatisfy { $0 })
                    let text = f.vergleich
                    #expect(text.contains("A und B") == (klar[0] && klar[1]))
                    #expect(text.contains("A und C") == (klar[0] && klar[2]))
                    #expect(text.contains("B und C") == (klar[1] && klar[2]))
                    if klar.filter({ $0 }).count < 2 {
                        #expect(text.contains("in deinen Plänen") && !text.contains("durchgebogen"))
                    }
                    if a == .plan && b == .oben && c == .unten {
                        #expect(text.contains("C nach deiner Angabe stärker"))
                    }
                }
            }
        }
    }
}
