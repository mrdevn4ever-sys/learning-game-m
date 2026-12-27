import Testing
import TaskEngine

struct PrimarstufenTests {
    @Test func vollständigeBeideProfileOhneDoppelteUebergaenge() throws {
        for ort in Reisekanton.allCases {
            let p = try #require(Primarstufen.für(ort))
            #expect(p.zeilen.count == 298)
            #expect(Set(p.zeilen.map(\.id)).count == 298)
            #expect(Set(p.zeilen.map(\.code)).count == 239)
            #expect(p.zeilen.flatMap(\.stufen1).count == 555)
            #expect(p.zeilen.flatMap(\.stufen2).count == 843)
            var referenzen = Set<String>()
            for z in p.zeilen {
                #expect(z.url.hasPrefix(ort == .luzern ? "https://lu.lehrplan.ch/" : "https://be.lehrplan.ch/"))
                #expect(!z.seiten.isEmpty)
                for stufe in z.stufen {
                    let code = z.verweis(stufe)
                    #expect(!referenzen.contains(code))
                    referenzen.insert(code)
                    for id in p.kennungen(code) {
                        let fund = try #require(Lehrplanbezug.für(id, kanton: ort))
                        #expect(fund.code?.split(separator: " · ").contains(Substring(code)) == true)
                    }
                }
            }
            #expect(referenzen.count == 1281)
            #expect(referenzen.filter { p.ohneZuordnung($0) }.count == (ort == .luzern ? 1111 : 1109))
            #expect(referenzen.flatMap { p.vorschläge($0) }.count == 187)
            for code in referenzen {
                for v in p.vorschläge(code) {
                    let b = try #require(Lehrplanbezug.für(v.id, kanton: ort))
                    let alt = try #require(b.code)
                    #expect(alt.split(separator: " · ").contains { code.hasPrefix(String($0) + ".") })
                    #expect(!v.taetigkeit.isEmpty && !v.grenze.isEmpty)
                    #expect(!p.kennungen(code).contains(v.id))
                }
            }
            #expect(referenzen.filter { !p.kennungen($0).isEmpty }.count == 77)
        }
    }

    @Test func grobeVerweiseVorgriffeUndStraengeBleibenGetrennt() throws {
        let p = try #require(Primarstufen.für(.bern))
        #expect(p.kennungen("NMG.1").contains("nmg-1-vertiefung-ich-v1"))
        #expect(!p.kennungen("NMG.1.1.a").contains("nmg-1-vertiefung-ich-v1"))
        #expect(p.kennungen("MA.3.A.3.h").isEmpty)
        #expect(p.kennungen("vorgriff") == ["atelier-6-0"])
        let g = p.aufbauten(fach: .gestalten, zyklus: 2, nurLücken: false, suche: "bg.2.b.1.3b")
        #expect(g.count == 1)
        #expect(g.first?.strang == "3")
        #expect(p.kennungen("BG.2.B.1.3b") == ["gestalten-6-perspektive-v2"])
        #expect(p.kennungen("BG.2.B.1.2b").isEmpty)
    }

    @Test func profilwechselUndSucheNachLuecken() throws {
        for ort in Reisekanton.allCases {
            let p = try #require(Primarstufen.für(ort))
            let e = p.aufbauten(fach: .englisch, zyklus: 2, nurLücken: false)
            #expect(e.count == 31)
            #expect(e.allSatisfy { $0.fach == (ort == .luzern ? "FS1E" : "FS2E") })
            #expect(p.aufbauten(fach: .franzoesisch, zyklus: 1, nurLücken: false).isEmpty)
            #expect(p.aufbauten(fach: .mathematik, zyklus: 3, nurLücken: false).isEmpty)
            #expect(p.aufbauten(fach: .mathematik, zyklus: nil, nurLücken: true, suche: "MA.1.A.3.a").isEmpty)
            #expect(p.aufbauten(fach: .mathematik, zyklus: nil, nurLücken: false, suche: "MA.1.A.3.a").count == 1)
            for fach in Reisefach.allCases {
                let lücken = p.aufbauten(fach: fach, zyklus: 2, nurLücken: true)
                #expect(lücken.isEmpty == (fach == .bne))
                #expect(lücken.allSatisfy { z in z.stufen2.contains { p.ohneZuordnung(z.verweis($0)) } })
            }
        }
    }

    @Test func querschnittUndOrientierung() throws {
        for ort in Reisekanton.allCases {
            let p = try #require(Primarstufen.für(ort))
            #expect(p.anwendungen.count == 10)
            #expect(p.bne.count == 7)
            #expect(p.bne.compactMap(\.geschichte) == [.rollen, .welt])
            #expect(Set(p.bne.flatMap(\.ids)).count == 40)
            #expect(!p.bne.flatMap(\.ids).contains("bne-1-teilen-v1"))
            let ma = try #require(p.zeilen.first { $0.code == "MA.1.A.3" })
            #expect(ma.stufen1.contains("c") && ma.stufen2.contains("c"))
            #expect(ma.marke(ma.orientierung) == "MA.1.A.3.e")
            let bg = try #require(p.zeilen.first { $0.fach == "BG" })
            #expect(bg.marke(bg.orientierung) == "keine Stufe markiert")
            #expect(bg.marke("quelle_fehlt") == "Quelle offen")
        }
    }
}
