import Foundation
import Testing
@testable import TaskEngine

struct ZielblickTests {
    private let ziel = "ma-1-doppelt"

    private func blick(_ h: Lernreise, _ ort: Reisekanton = .luzern) throws -> Zielblick {
        try #require(h.zielübersicht(kanton: ort, klasse: 1).first { $0.id == ziel })
    }

    @discardableResult
    private func tun(_ h: inout Lernreise, _ teil: Zielweg.Teil, _ folge: [Zielweg.Schritt],
                     zeit: Int64 = 100) throws -> Zielkennung {
        let nr = h.zieljournal.nächste(ziel, teil)
        for s in folge {
            try #require(h.anwenden(.zielwegV1(nr, s), zeit: zeit) == true)
        }
        return nr
    }

    @Test func jedesZielHatEineEigeneGemeinsameAufgabe() throws {
        let h = Lernreise()
        var ideen = Set<String>()
        var fragen = Set<String>()
        var ids = Set<String>()
        for ort in Reisekanton.allCases {
            var hier = Set<String>()
            for klasse in 1...6 {
                let ziele = h.zielübersicht(kanton: ort, klasse: klasse)
                #expect(ziele.map(\.ziel) == Zielweg.angebot(ort, klasse))
                #expect(Set(ziele.map { $0.ziel.fach }) == Set(ort.fächer(stufe: klasse)))
                for z in ziele {
                    let übung = try #require(z.daheim)
                    #expect(z.id == übung.id && !z.hatEintrag)
                    #expect(übung.beobachten.hasSuffix("?") && !übung.idee.isEmpty)
                    #expect(z.letzte == nil && z.eingetippt == nil && z.einschätzung == nil)
                    #expect(z.aufgaben == 0 && z.fortschritt.contains("starten"))
                    ideen.insert(übung.idee)
                    fragen.insert(übung.beobachten)
                    ids.insert(z.id)
                    hier.insert(z.id)
                }
            }
            #expect(hier.count == (ort == .luzern ? 142 : 143))
        }
        #expect(ideen.count == 147 && fragen.count == 147 && ids.count == 147)
        #expect(Familienübung.finden("fehlend") == nil)
        #expect(h.zielübersicht(kanton: .bern, klasse: 0).isEmpty)
        #expect(h.zielübersicht(kanton: .luzern, klasse: 7).isEmpty)
    }

    @Test func auchFruehereFehlerOhneHilfeBleibenJenseitsDerZwanzigSichtbar() throws {
        var h = Lernreise()
        let nummer = try tun(&h, .anwenden, [.beginnen, .abgeben(.tastatur(.andererWert)),
                                             .probeV1(.einschätzen(.unsicher))], zeit: 400)
        let früher = try blick(h)
        #expect(früher.gemeinsam.contains("schon klar"))
        for i in 0..<21 {
            try tun(&h, .üben, [.beginnen, .tipp, .abgeben(.tastatur(.ziel))], zeit: Int64(200 - i))
        }
        let vorher = h
        let z = try blick(h)
        #expect(z.letzte?.zeit == 180 && z.letzte?.versuch.tipps == 1)
        #expect(z.eingetippt?.id == nummer && z.eingetippt?.passt == false)
        #expect(z.anwendung?.id == nummer && z.eigeneAngabe?.id == nummer)
        #expect(z.einschätzung == .unsicher && z.zusatz == nil)
        #expect(z.gemeinsam != früher.gemeinsam)
        #expect(z.aufgaben == 2 && z.fortschritt.contains("zwei"))
        #expect(h == vorher)
    }

    @Test func auswahlUndJedeGeoeffneteHilfeBleibenUnterscheidbar() throws {
        for schritte in [[Zielweg.Schritt.tipp], [.darstellung], [.vorlesen], [.auswahl, .tastaturV1]] {
            var h = Lernreise()
            try tun(&h, .üben, [.beginnen] + schritte + [.abgeben(.tastatur(.ziel))])
            let z = try blick(h)
            #expect(z.letzte?.versuch.hilfe == true && z.eingetippt == nil)
        }
        var h = Lernreise()
        try tun(&h, .üben, [.beginnen, .auswahl, .abgeben(.auswahl(0))])
        let z = try blick(h)
        #expect(z.letzte?.versuch.hilfe == false && z.eingetippt == nil)
        try tun(&h, .anwenden, [.beginnen, .abgeben(.tastatur(.ziel))])
        let neu = try blick(h)
        #expect(neu.letzte == neu.eingetippt && neu.anwendung == neu.letzte)
    }

    @Test func beginnUndAbgabeInAnderenKantonenOhneDoppelzaehlung() throws {
        var h = Lernreise()
        try tun(&h, .einstieg, [.beginnen, .vorlesen])
        #expect(try !blick(h).hatEintrag)
        try #require(h.anwenden(.profil(.bern, 1), zeit: 110) == true)
        try tun(&h, .einstieg, [.abgeben(.tastatur(.ziel))], zeit: 120)
        let bern = try blick(h, .bern)
        #expect(bern.kanton == .bern && bern.letzte?.versuch.kanton == .luzern)
        #expect(bern.letzte?.versuch.vorlesen == true && bern.eingetippt == nil)
        #expect(try !blick(h).hatEintrag)
        #expect(h.zielübersicht(kanton: .bern, klasse: 2).allSatisfy { !$0.hatEintrag })
        #expect(h.kanton == .bern && h.stufe == 1)
    }

    @Test func eineZusatzfrageAendertDieErsteAntwortNicht() throws {
        var h = Lernreise()
        let nr = try tun(&h, .wiederholen, [.beginnen, .abgeben(.tastatur(.ziel)),
            .probeV1(.öffnen(.auftrag)), .probeV1(.auslassen(.auftrag)),
            .probeV1(.öffnen(.wechsel)), .probeV1(.tipp(.wechsel))])
        let offen = try blick(h)
        #expect(offen.zusatz?.offen?.art == .wechsel)
        #expect(offen.zusatz?.blätter.first?.ausgelassen == true)
        try #require(h.anwenden(.zielwegV1(nr, .probeV1(.antwort(.wechsel, .tastatur(.alternative)))), zeit: 110) == true)
        let z = try blick(h)
        #expect(z.letzte?.passt == true && z.eingetippt?.id == nr)
        #expect(z.zusatz?.offen == nil && z.gemeinsam.contains("Situationen"))
        #expect(z.anwendung == nil && z.einschätzung == nil)
    }

    @Test func modulantwortAlleinIstKeineUebungsantwort() throws {
        var h = Lernreise()
        let plan = try #require(Jahresbilanz(heft: h, fach: .mathematik, jetzt: 50))
        try #require(h.anwenden(plan.start, zeit: 50) == true)
        let karte = try #require(h.runde?.karte)
        try #require(h.anwenden(.tipp, zeit: 50) == true)
        try #require(h.anwenden(.wählen(karte.richtig), zeit: 50) == true)
        try #require(h.anwenden(.prüfen, zeit: 50) == true)
        let zeilen = h.zielübersicht(kanton: .luzern, klasse: 1).filter(\.hatEintrag)
        try #require(zeilen.count == 1)
        let z = zeilen[0]
        #expect(z.modul?.karte == karte && z.modul?.mitTipp == true && z.modul?.passt == true)
        #expect(z.aufgaben == 0 && z.eingetippt == nil && z.letzte == nil)
        #expect(h.zielübersicht(kanton: .bern, klasse: 1).allSatisfy { !$0.hatEintrag })
    }

    @Test func schreibblattInAllenKlassenNurBeiEinerHauptabgabe() throws {
        var haupt = 0
        var zusatz = 0
        for k in Reisekanton.allCases {
            for stufe in 1...6 {
                var leer = Lernreise()
                _ = leer.anwenden(.profil(k, stufe), zeit: 1)
                for weg in Zielweg.angebot(k, stufe) {
                    for teil in Zielweg.Teil.allCases where weg.fall(teil).ganzeZahlen {
                        var h = leer
                        let id = h.zieljournal.nächste(weg.id, teil)
                        try #require(h.anwenden(.zielwegV2(id, .beginnen), zeit: 2) == true)
                        let abgabe = Zielweg.Schritt.abgeben(.schreibblattV1(.ziel))
                        try #require(h.anwenden(.zielwegV2(id, abgabe), zeit: 3) == true)
                        let zeilen = h.zielübersicht(kanton: k, klasse: stufe)
                        #expect(zeilen.compactMap { $0.vomSchreibblatt?.id } == [id])
                        #expect(zeilen.allSatisfy { $0.eingetippt == nil })
                        haupt += 1
                    }
                    for art in Zielprobe.Art.allCases {
                        let frage = try #require(Zielprobe.aufgabe(weg.id, art))
                        guard frage.ganzeZahlen else { continue }
                        var h = leer
                        let id = h.zieljournal.nächste(weg.id, .üben)
                        for s: Zielweg.Schritt in [.beginnen, .abgeben(.tastatur(.alternative)),
                            .probeV1(.öffnen(art)), .probeV1(.antwort(art, .schreibblattV1(.ziel)))] {
                            try #require(h.anwenden(.zielwegV2(id, s), zeit: 2) == true)
                        }
                        let zeilen = h.zielübersicht(kanton: k, klasse: stufe)
                        #expect(zeilen.compactMap { $0.eingetippt?.id } == [id])
                        #expect(zeilen.allSatisfy { $0.vomSchreibblatt == nil })
                        zusatz += 1
                    }
                }
            }
        }
        #expect(haupt == 160 && zusatz == 189)
    }

    @Test func schreibblattBleibtGetrenntVonTastaturAuswahlUndHilfen() throws {
        var h = Lernreise()
        let ohne = try tun(&h, .üben, [.beginnen, .abgeben(.schreibblattV1(.andererWert))], zeit: 500)
        let zuerst = try blick(h)
        #expect(zuerst.vomSchreibblatt?.id == ohne && zuerst.vomSchreibblatt?.passt == false)
        #expect(zuerst.eingetippt == nil && zuerst.gespräche.isEmpty)
        let tastatur = try tun(&h, .üben, [.beginnen, .abgeben(.tastatur(.ziel))], zeit: 400)
        try tun(&h, .üben, [.beginnen, .auswahl, .abgeben(.auswahl(0))], zeit: 390)
        for schritte in [[Zielweg.Schritt.tipp], [.darstellung], [.vorlesen], [.auswahl, .tastaturV1],
                         [.grundlageV1(.öffnen), .grundlageV1(.zurück)]] {
            try tun(&h, .üben, [.beginnen] + schritte + [.abgeben(.schreibblattV1(.ziel))], zeit: 310)
            let z = try blick(h)
            #expect(z.vomSchreibblatt?.id == ohne && z.eingetippt?.id == tastatur)
        }
        for i in 0..<21 {
            try tun(&h, .üben, [.beginnen, .tipp, .abgeben(.schreibblattV1(.ziel))], zeit: Int64(300 - i))
        }
        let danach = try blick(h)
        #expect(danach.vomSchreibblatt?.id == ohne && danach.letzte?.zeit == 280)
        let neu = try tun(&h, .üben, [.beginnen, .abgeben(.schreibblattV1(.ziel))], zeit: 100)
        let aktuell = try blick(h)
        #expect(aktuell.vomSchreibblatt?.id == neu && aktuell.eingetippt?.id == tastatur)
        #expect(aktuell.vomSchreibblatt == aktuell.letzte && aktuell.aufgaben == 1)
        #expect(try blick(h, .bern).vomSchreibblatt == nil)
    }

    @Test func beimSchreibblattGiltDerKantonDerAbgabe() throws {
        var h = Lernreise()
        let nr = try tun(&h, .üben, [.beginnen])
        try #require(h.anwenden(.profil(.bern, 1), zeit: 110) == true)
        try #require(h.anwenden(.zielwegV1(nr, .abgeben(.schreibblattV1(.ziel))), zeit: 115) == true)
        let bern = try blick(h, .bern)
        #expect(bern.vomSchreibblatt?.id == nr && bern.vomSchreibblatt?.versuch.kanton == .luzern)
        #expect(try blick(h).vomSchreibblatt == nil)
        #expect(h.zielübersicht(kanton: .bern, klasse: 2).allSatisfy { $0.vomSchreibblatt == nil })
    }

    @Test func uebungswunschBeziehtSichNurAufDenZweitenAuftrag() throws {
        var h = Lernreise()
        let f = try #require(Freifrage.finden(ziel))
        guard case .erkannt(let b) = f.prüfen("6"), b.passt else {
            Issue.record("Die Lösung der Liftaufgabe fehlt.")
            return
        }
        let id = h.freiheft.nächste(ziel, ort: .luzern)
        for s: Freiheft.Schritt in [.beginnen, .abgeben(b), .zeigen] {
            try #require(h.anwenden(.freiversuchV1(id, s), zeit: 500) == true)
            #expect(try blick(h).gespräche.isEmpty)
        }
        try #require(h.anwenden(.freiversuchV1(id, .einschätzen(.unsicher)), zeit: 510) == true)
        let alt = try blick(h)
        let g = try #require(alt.gespräche.first)
        #expect(g.id == "kurz" && g.angabe == Freiheft.Eindruck.unsicher.text)
        #expect(g.aufgabe == f.frage + "\n" + f.zeigen && g.rat.contains("zweiten Aufgabe"))
        #expect(g.vorlesen.contains(g.angabe) && g.vorlesen.contains(g.aufgabe) && g.vorlesen.contains(g.rat))
        #expect(!alt.hatEintrag && alt.kurzOhneTipp?.id == id && alt.einschätzung == nil)
        #expect(try blick(h, .bern).gespräche.isEmpty)
        let neu = h.freiheft.nächste(ziel, ort: .luzern)
        for s: Freiheft.Schritt in [.beginnen, .frageHören] {
            try #require(h.anwenden(.freiversuchV1(neu, s), zeit: 40) == true)
            #expect(try blick(h).gespräche == [g])
        }
        try #require(h.anwenden(.freiversuchV1(neu, .abgeben(b)), zeit: 45) == true)
        let jetzt = try blick(h)
        #expect(jetzt.gespräche.isEmpty && jetzt.kurzOhneTipp?.id == id && jetzt.kurz?.id == neu)
    }

    @Test func eigeneAngabenBleibenJeAuftragGetrenntUndUnbewertet() throws {
        var kurzrat = Set<String>()
        var tagesrat = Set<String>()
        for eindruck in Freiheft.Eindruck.allCases {
            var h = Lernreise()
            let id = h.freiheft.nächste(ziel, ort: .luzern)
            for s: Freiheft.Schritt in [.beginnen, .vergleichen, .zeigen, .einschätzen(eindruck)] {
                try #require(h.anwenden(.freiversuchV1(id, s), zeit: 600) == true)
            }
            let ersterBlick = try blick(h)
            let kurz = try #require(ersterBlick.gespräche.first)
            #expect(kurz.angabe == eindruck.text)
            kurzrat.insert(kurz.rat)
            let weg = try #require(Tagesweg.finden(ziel, ort: .luzern))
            for wert in Tagesheft.Angabe.allCases {
                let nummer = h.tagesheft.nächstes(weg, art: .knacknuss)
                for s: Tagesheft.Schritt in [.beginnen, .vergleichen, .einschätzen(wert)] {
                    try #require(h.anwenden(.tageszielV1(nummer, s), zeit: 400) == true)
                }
                let vorher = h
                let z = try blick(h)
                #expect(z.gespräche.count == 2 && z.gespräche.first == kurz)
                let tag = try #require(z.gespräche.last)
                #expect(tag.id == "tag" && tag.angabe == wert.text && tag.aufgabe == weg.aufgabe(.knacknuss))
                #expect(tag.vorlesen.contains(wert.text) && tag.vorlesen.contains(tag.rat))
                tagesrat.insert(tag.rat)
                #expect(z.letzte == nil && z.kurzOhneTipp == nil && z.einschätzung == nil && !z.hatEintrag)
                #expect(h == vorher)
                let unbestätigt = h.tagesheft.nächstes(weg, art: .einstieg)
                for s: Tagesheft.Schritt in [.beginnen, .vergleichen, .ablegen] {
                    try #require(h.anwenden(.tageszielV1(unbestätigt, s), zeit: 100) == true)
                    #expect(try blick(h).gespräche == z.gespräche)
                }
                #expect(try blick(h, .bern).gespräche.isEmpty)
            }
            let vorher = try blick(h)
            try tun(&h, .üben, [.beginnen, .abgeben(.tastatur(.andererWert))], zeit: 40)
            let nachher = try blick(h)
            #expect(nachher.gespräche == vorher.gespräche && nachher.gemeinsam != vorher.gemeinsam)
            #expect(nachher.eingetippt?.passt == false && nachher.aufgaben == 1)
        }
        #expect(kurzrat.count == 3 && tagesrat.count == 3)
    }
}
