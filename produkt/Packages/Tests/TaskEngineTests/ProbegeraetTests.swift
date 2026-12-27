import Testing
import TaskEngine

struct ProbegeraetTests {
    private typealias Taste = Probegerät.Taste

    private func tippe(_ gerät: inout Probegerät, _ folge: Taste...) {
        for taste in folge {
            let angenommen = gerät.tippe(taste)
            #expect(angenommen, "Taste \(taste.rawValue) bei \(gerät.code)")
        }
    }

    private func prüfeTasten(_ gerät: Probegerät, _ erlaubt: [Taste]) {
        #expect(gerät.tasten == erlaubt)
        for taste in Taste.allCases where !erlaubt.contains(taste) {
            var kopie = gerät
            let angenommen = kopie.tippe(taste)
            #expect(!angenommen, "Unerwartete Taste \(taste.rawValue) bei \(gerät.anzeige)")
            #expect(kopie == gerät)
        }
    }

    @Test func beendenZeigtDieAuswahlUndErstAusschaltenSetztDasGeraetZurueck() throws {
        let start = try #require(Probegerät("MI.2.3.a"))
        var g = start
        #expect(!g.an)
        prüfeTasten(g, [.ein, .neu])
        tippe(&g, .ein)
        prüfeTasten(g, [.stempel, .aus, .neu])
        tippe(&g, .stempel, .kreis, .stern, .kreis)
        #expect(g.anzeige == "Stempel · Kreis, Stern, Kreis")
        prüfeTasten(g, [.stern, .kreis, .ende, .neu])
        tippe(&g, .ende)
        #expect(g.an && g.programm == nil && g.offen.isEmpty)
        prüfeTasten(g, [.stempel, .aus, .neu])
        tippe(&g, .aus)
        #expect(g == start)
        tippe(&g, .ein, .stempel, .stern, .kreis, .stern)
        #expect(g.stempel == [.stern, .kreis, .stern])
    }

    @Test func nurDiePassendeBildfolgeBegruesstDasTier() throws {
        let start = try #require(Probegerät("MI.2.3.b"))
        let ausweise: [(Taste, Taste, Taste)] = [(.fuchs, .mond, .baum), (.hase, .baum, .mond)]
        for (tier, erstes, zweites) in ausweise {
            for a in [erstes, zweites] {
                for b in [erstes, zweites] {
                    var g = start
                    tippe(&g, tier, a, b)
                    prüfeTasten(g, [.fuchs, .hase, .anmelden, .neu])
                    tippe(&g, .anmelden)
                    #expect(g.bilder.isEmpty)
                    if a != erstes || b != zweites {
                        #expect(!g.angemeldet && !g.hinweis.isEmpty)
                        #expect(g.figur == tier)
                        tippe(&g, erstes, zweites, .anmelden)
                    }
                    #expect(g.angemeldet && g.hinweis.isEmpty)
                    #expect(g.anzeige == "Willkommen, " + tier.rawValue)
                    prüfeTasten(g, [.abmelden, .neu])
                    tippe(&g, .abmelden)
                    #expect(g == start)
                }
            }
        }
    }

    @Test func tierwechselVerwirftAuchEinenNochUnvollstaendigenAusweis() throws {
        var g = try #require(Probegerät("MI.2.3.b"))
        prüfeTasten(g, [.fuchs, .hase, .neu])
        tippe(&g, .fuchs, .mond)
        prüfeTasten(g, [.fuchs, .hase, .mond, .baum, .neu])
        tippe(&g, .hase)
        #expect(g.bilder.isEmpty && g.figur == .hase)
        tippe(&g, .baum, .mond, .fuchs)
        #expect(g.bilder.isEmpty && g.figur == .fuchs)
        prüfeTasten(g, [.fuchs, .hase, .mond, .baum, .neu])
    }

    @Test func fensterwechselErhaeltBeideArbeitsstaende() throws {
        var g = try #require(Probegerät("MI.2.3.d"))
        prüfeTasten(g, [.stempel, .zähler, .neu])
        tippe(&g, .stempel, .stern, .stern)
        prüfeTasten(g, [.stern, .kreis, .fenster, .neu])
        tippe(&g, .fenster)
        #expect(g.menü && g.offen == [.stempel])
        prüfeTasten(g, [.stempel, .zähler, .neu])
        tippe(&g, .zähler, .plus, .plus)
        prüfeTasten(g, [.plus, .fenster, .neu])
        tippe(&g, .fenster)
        #expect(g.offen == [.stempel, .zähler])
        #expect(g.anzeige.contains("Stempel, Zähler"))
        tippe(&g, .stempel)
        #expect(!g.menü && g.stempel == [.stern, .stern])
        tippe(&g, .kreis, .fenster, .zähler)
        #expect(g.anzeige == "Zähler · 2")
        tippe(&g, .plus, .fenster, .stempel)
        #expect(g.zahl == 3)
        #expect(g.anzeige == "Stempel · Stern, Stern, Kreis")
    }

    @Test func vollesBlattUndZaehlerBleibenAnIhrenGrenzen() throws {
        var g = try #require(Probegerät("MI.2.3.d"))
        tippe(&g, .stempel)
        for _ in 0..<11 { tippe(&g, .stern) }
        #expect(g.hinweis.isEmpty)
        tippe(&g, .kreis)
        #expect(g.stempel.count == 12 && g.anzeige.contains("Blatt voll"))
        let voll = g
        g.tippe(.stern)
        #expect(g == voll)
        tippe(&g, .fenster, .zähler)
        for _ in 0..<99 { tippe(&g, .plus) }
        #expect(g.zahl == 99)
        g.tippe(.plus)
        #expect(g.zahl == 99)
        tippe(&g, .fenster, .stempel)
        #expect(g.stempel == voll.stempel && g.anzeige == voll.anzeige)
    }

    @Test func hilfeUndFilterVeraendernDieKartensammlungNicht() throws {
        let start = try #require(Probegerät("MI.2.3.g"))
        var g = start
        prüfeTasten(g, [.wasser, .land, .alle, .hilfe, .neu])
        #expect(g.karten == ["Steg"] && !g.hilfe)
        tippe(&g, .hilfe)
        #expect(g.hilfe && g.karten == ["Steg"])
        tippe(&g, .alle)
        #expect(g.karten == ["Steg", "Zelt", "Höhle"])
        tippe(&g, .wasser, .hilfe)
        #expect(g == start)
        tippe(&g, .land)
        #expect(g.karten == ["Zelt", "Höhle"])
        tippe(&g, .alle)
        #expect(g.anzeige == "Alle · Steg, Zelt, Höhle")
    }

    @Test func neuStelltJeweilsDenEigenenStartzustandWiederHer() throws {
        for code in ["", "MI.2.3.c", "MI.2.3.e", "MI.2.3.a1"] {
            #expect(Probegerät(code) == nil)
        }
        let wege: [(String, [Taste])] = [
            ("MI.2.3.a", [.ein, .stempel, .kreis]),
            ("MI.2.3.b", [.fuchs, .mond, .baum, .anmelden]),
            ("MI.2.3.d", [.zähler, .plus, .fenster, .stempel, .stern, .fenster]),
            ("MI.2.3.g", [.land, .hilfe])
        ]
        for (code, weg) in wege {
            let start = try #require(Probegerät(code))
            var g = start
            for taste in weg {
                tippe(&g, taste)
                var kopie = g
                tippe(&kopie, .neu)
                #expect(kopie == start)
            }
        }
    }
}
