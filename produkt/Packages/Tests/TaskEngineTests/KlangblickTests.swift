import Foundation
import Testing
@testable import TaskEngine

struct KlangblickTests {
    @Test func notenanfaengeUndSilbenSindKeinePausen() throws {
        for (code, motiv, feld, wort) in [("MU.6.B.1.c", "E---G-DC", 1, "Note"),
                                          ("MU.6.A.1.1f", "EFD-G-CE", 3, "Silbe")] {
            let s = try #require(Lernstation.finden(code))
            var h = Lernreise()
            _ = h.anwenden(.profil(.luzern, s.klasse), zeit: 100)
            let id = Stationsjournal.Kennung(code, .luzern, 1)
            try #require(h.anwenden(.stationV1(id, .öffnen), zeit: 100) == true)
            let blatt = try #require(h.stationen.blatt(.luzern, code))
            var r = try #require(blatt.musik)
            #expect(r.lesart == Klangraster.zählweise(code, motiv))
            #expect(r.zeichenNachVergleich == nil)
            #expect(r.bezeichnung(.pause) == "Kein neuer Einsatz")
            #expect(!Klangraster.anleitung.contains("Pause") && !Klangraster.frage.contains("Pause"))
            try #require(r.anwenden(.zeichen, hilfen: 0) == true)
            let spur = r.gleich
            try #require(r.anwenden(.wählen(spur), hilfen: 0) == true)
            for (i, ton) in folge(motiv).enumerated() {
                try #require(r.anwenden(.legen(i, i == feld ? .e : ton), hilfen: 0) == true)
            }
            try #require(r.anwenden(.prüfen, hilfen: 0) == true)
            #expect(r.hinweis?.contains(wort) == true)
            let text = try #require(r.zeichenNachVergleich)
            #expect(text.contains("Kein neuer Einsatz") && !text.contains("Pause"))
            #expect(text.components(separatedBy: " · ").count == 8)
            #expect(r.klangfragen.count == 2)
            for text in [r.bericht, r.hinweis, r.vergleichstext, r.nachbau?.text].compactMap({ $0 }) {
                #expect(!text.contains("Pause"))
            }
            for f in r.klangfragen {
                #expect(!f.bilder.contains("Pause"))
                #expect(f.antwort(f.stelle)?.contains("Pause") == false)
            }
        }
    }

    @Test func gleichesMotivMitAnderemCodeBehaeltSeinePausen() throws {
        for (code, motiv) in [("MU.6.B.1.c", "CE-DCE--"), ("MU.6.A.1.1f", "E---G-DC")] {
            let r = try #require(Klangraster(motiv: motiv, versuch: 1, code: code))
            #expect(r.lesart == nil && r.bezeichnung(.pause) == "Pause")
            #expect(r.klang(.vorlage) == Klangraster(motiv: motiv, versuch: 1)?.klang(.vorlage))
        }
    }

    private func folge(_ motiv: String) -> [Klangraster.Ton] {
        motiv.compactMap { Klangraster.Ton(rawValue: String($0)) }
    }

    private func gebaut(_ motiv: String) throws -> Klangraster {
        var r = try #require(Klangraster(motiv: motiv, versuch: 1))
        #expect(r.klangfragen.isEmpty && r.nachbau == nil)
        try #require(r.anwenden(.zeichen, hilfen: 0) == true)
        let wahl = r.gleich
        try #require(r.anwenden(.wählen(wahl), hilfen: 0) == true)
        for (i, t) in folge(motiv).enumerated() {
            try #require(r.anwenden(.legen(i, t), hilfen: 0) == true)
        }
        try #require(r.anwenden(.prüfen, hilfen: 0) == true)
        return r
    }

    @Test func jeZweiHoervergleicheMitEindeutigemErstemUnterschied() throws {
        let alle = Lernstation.musik
        try #require(alle.count == 110)
        for s in alle {
            let motiv = try #require(s.motiv)
            let r = try gebaut(motiv)
            let vorher = r
            #expect(r.nachbau?.unterschiede == [])
            #expect(r.klangfragen.map(\.teil) == [1, 2])
            for f in r.klangfragen {
                let start = (f.teil - 1) * 4
                #expect(f.erste == Array(folge(motiv)[start..<(start + 4)]))
                #expect(f.zweite.count == 4)
                let stellen = f.erste.indices.filter { f.erste[$0] != f.zweite[$0] }
                let erster = try #require(stellen.first)
                #expect(f.stelle == erster + 1)
                if f.teil == 2 && f.erste.contains(.pause) {
                    #expect(stellen == [erster, erster + 1])
                    #expect(f.erste.filter { $0 != .pause } == f.zweite.filter { $0 != .pause })
                    #expect(f.antwort(erster + 2)?.contains("auch einen Unterschied") == true)
                } else {
                    #expect(stellen.count == 1)
                    #expect(f.erste[erster] != .pause && f.zweite[erster] != .pause)
                }
                for i in 1...4 {
                    let text = try #require(f.antwort(i))
                    #expect(text.hasPrefix("Genau.") == (i == f.stelle))
                }
                #expect(f.antwort(Int.min) == nil && f.antwort(5) == nil)
                #expect(f.bilder.contains("Erste Folge") && f.bilder.contains("Zweite Folge"))
            }
            #expect(r == vorher)
        }
    }

    @Test func zweiTonspurenDauernDreiSekundenUndSindHoerbarVerschieden() throws {
        let r = try gebaut("CE-DCE--")
        #expect(r.klangfragen.map(\.stelle) == [1, 2])
        for f in r.klangfragen {
            let a = f.klang(zweite: false), b = f.klang(zweite: true)
            #expect(a.count == 96_044 && b.count == 96_044)
            for i in 0..<4 {
                let start = 44 + 24_000 * i
                let bereich = start..<(start + 24_000)
                let gleich = a[bereich] == b[bereich]
                #expect(gleich == (f.erste[i] == f.zweite[i]))
                #expect(a[bereich].allSatisfy { $0 == 0 } == (f.erste[i] == .pause))
            }
        }
    }

    @Test func korrekturUndFreieVarianteBleibenGetrennt() throws {
        var r = try gebaut("CE-DCE--")
        let vorher = r.erster
        try #require(r.anwenden(.verbessern, hilfen: 0) == true)
        try #require(r.anwenden(.legen(0, .g), hilfen: 0) == true)
        #expect(r.klangfragen.isEmpty && r.nachbau == nil)
        try #require(r.anwenden(.prüfen, hilfen: 0) == true)
        #expect(r.nachbau?.text.contains("G klingt höher als C") == true)
        let letzter = r.letzter
        try #require(r.anwenden(.abwandeln, hilfen: 0) == true)
        try #require(r.anwenden(.legen(1, .pause), hilfen: 0) == true)
        try #require(r.anwenden(.legen(2, .e), hilfen: 0) == true)
        try #require(r.anwenden(.legen(3, .c), hilfen: 0) == true)
        let blick = try #require(r.gestaltung("MU.1.A.1.a"))
        #expect(blick.auftrag == nil && blick.unterschiede.count == 4)
        #expect(blick.text.contains("Statt E") && blick.text.contains("Aus der Pause wird E"))
        #expect(blick.text.contains("C klingt tiefer als D"))
        try #require(r.anwenden(.behalten, hilfen: 0) == true)
        #expect(r.gestaltung("MU.1.A.1.a") == blick)
        #expect(r.erster == vorher && r.letzter == letzter)
        #expect(r.nachbau?.unterschiede.count == 1)
    }

    @Test func sechsAuftraegeNurPassendZuKennungUndOriginal() throws {
        let paare = [
            ("MU.1.B.1.1c", "CDE-EDD-", "Alle drei", "CDE-FDD-", "aus C"),
            ("MU.2.B.1.b", "DG-EFCG-", "ersten vier", "CG-EFCG-", "eins bis vier"),
            ("MU.4.B.1.2a", "EG-DEFC-", "Beide Pausen", "EG-DEF-C", "zweiten Hälfte"),
            ("MU.4.B.1.2b", "EG-DFFGE", "Nur der zweite", "EG-DFFGC", "Schlag 8"),
            ("MU.5.A.1.c", "CDG--EFG", "Anfang bleibt", "EDG--ECD", "zweiten Hälfte"),
            ("MU.5.C.1.a", "CD-EGC-G", "endet die Folge", "CD-EGC--", "Pause")
        ]
        for (code, neu, passt, anders, tipp) in paare {
            let s = try #require(Lernstation.finden(code))
            let a = folge(try #require(s.motiv))
            #expect(Klangblick(a, folge(neu), code: code).auftrag?.contains(passt) == true)
            #expect(Klangblick(a, folge(anders), code: code).auftrag?.contains(tipp) == true)
            #expect(Klangblick(a, folge(neu), code: code + "x").auftrag == nil)
            #expect(Klangblick(folge(neu), a, code: code).auftrag == nil)
        }
        let a = folge("E-GDEF-C")
        #expect(Klangblick(a, folge("-EGDE-FC"), code: "MU.4.B.1.2a").auftrag?.contains("Beide Pausen") == true)
    }

    @Test func weiterzaehlenNurBeiDenBeidenPassendenMustern() throws {
        for code in ["MU.6.B.1.c", "MU.6.A.1.1f"] {
            let s = try #require(Lernstation.finden(code))
            let art = try #require(Klangraster.zählweise(s.code, s.motiv))
            #expect(art.text.contains(code == "MU.6.B.1.c" ? "vier Schritte" : "Stimme klingt weiter"))
            #expect(Klangraster.zählweise(s.code, "CE-DCE--") == nil)
            #expect(Klangraster.zählweise(s.code + "x", s.motiv) == nil)
            var h = Lernreise()
            _ = h.anwenden(.profil(.luzern, s.klasse), zeit: 100)
            let id = Stationsjournal.Kennung(s.code, .luzern, 1)
            try #require(h.anwenden(.stationV1(id, .öffnen), zeit: 100) == true)
            let b = try #require(h.stationen.blatt(.luzern, s.code))
            #expect(b.vorlesetext(.auftrag)?.contains(art.text) == true)
        }
    }

    @Test func misslungenerNachbauKannGenauDieGesuchteVarianteSein() throws {
        var r = try gebaut("EC-DFFGE")
        try #require(r.anwenden(.verbessern, hilfen: 0) == true)
        try #require(r.anwenden(.legen(1, .g), hilfen: 0) == true)
        try #require(r.anwenden(.prüfen, hilfen: 0) == true)
        let zuvor = r.letzter
        try #require(r.anwenden(.abwandeln, hilfen: 0) == true)
        #expect(!r.verändert && r.alsVariante)
        #expect(r.gestaltung("MU.4.B.1.2b")?.auftrag?.contains("Nur der zweite") == true)
        try #require(r.anwenden(.behalten, hilfen: 0) == true)
        #expect(r.variante == folge("EG-DFFGE") && r.letzter == zuvor)
        try #require(r.anwenden(.abwandeln, hilfen: 0) == true)
        #expect(!r.alsVariante)
        try #require(r.anwenden(.legen(1, .c), hilfen: 0) == true)
        #expect(!r.alsVariante)
        try #require(r.anwenden(.behalten, hilfen: 0) == true)
        #expect(r.variante == folge("EC-DFFGE"))
    }
}
