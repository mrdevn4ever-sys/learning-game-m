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
}
