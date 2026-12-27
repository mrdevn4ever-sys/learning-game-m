import Testing
import TaskEngine

struct WerkstattregisterTests {
    @Test func alleWerkstaettenMitStufenUndOhneDoppelzaehlung() throws {
        for ort in Reisekanton.allCases {
            let r = try #require(Werkstattregister(ort))
            let p = r.plan
            let codes = p.zeilen.flatMap { z in z.stufen.map(z.verweis) }
            let gesamt = codes.flatMap(r.werkstätten)
            let sichtbar = gesamt.filter { !$0.praxis }
            #expect(gesamt.count == 66 && Set(gesamt.map(\.id)).count == 66)
            #expect(Set(gesamt.map(\.id)) == Set(r.angebote.map(\.id)))
            #expect(sichtbar.count == 42)
            #expect(Set(sichtbar.map(\.id)) == Set(r.angebote.filter { !$0.praxis }.map(\.id)))
            #expect(Set(sichtbar.map(\.id)).count == 42)
            #expect(sichtbar.filter { $0.nachrichten == 0 }.count == 36)
            #expect(sichtbar.reduce(0) { $0 + $1.nachrichten } == 12)
            let stufen = Set(sichtbar.map(\.code))
            #expect(stufen.count == 38)
            #expect(stufen.filter { !p.ohneZuordnung($0) }.sorted() == ["MI.1.2.e", "MI.2.2.a"])
            #expect(codes.filter { p.ohneZuordnung($0) }.count == (ort == .luzern ? 1111 : 1109))
            #expect(codes.filter { p.ohneZuordnung($0) && !stufen.contains($0) }.count == (ort == .luzern ? 1075 : 1073))
            let praxis = Set(gesamt.filter(\.praxis).map(\.code))
            #expect(praxis.count == 24 && praxis.isDisjoint(with: stufen))
            #expect(praxis.filter { !p.ohneZuordnung($0) }.sorted() == ["BS.1.A.1.3d", "BS.4.B.1.4c", "MU.6.A.1.1f"])
            let vorKapitel = codes.filter { p.ohneZuordnung($0) && r.werkstätten($0).isEmpty }
            #expect(vorKapitel.count == (ort == .luzern ? 1054 : 1052))
            let weiterhinOffen = Set(vorKapitel.filter { r.anwendungen($0).isEmpty })
            #expect(weiterhinOffen.count == (ort == .luzern ? 1039 : 1038))
            #expect(Set(codes.filter { r.ohneBezug($0) }) == weiterhinOffen)
            #expect(sichtbar.filter(\.vorgriff).map(\.klasse).sorted() == [3, 4])
            #expect(sichtbar.filter(\.vorgriff).allSatisfy { $0.grenze.contains("Vorgriff") })
        }
    }

    @Test func trefferNachTitelZielUndCodeJeKlasse() throws {
        for ort in Reisekanton.allCases {
            let r = try #require(Werkstattregister(ort))
            for a in r.angebote {
                #expect(ort.fächer(stufe: a.klasse).contains(a.fach))
                #expect(!a.grenze.isEmpty && !a.titel.isEmpty && !a.ziel.isEmpty)
                let z = a.klasse <= 2 ? 1 : 2
                for text in [a.titel, a.ziel, a.code.lowercased()] {
                    let liste = r.aufbauten(fach: a.fach, zyklus: z, nurLücken: false, suche: text)
                    let codes = liste.flatMap { t in r.plan.stufen(t, zyklus: z).map(t.verweis) }
                    #expect(codes.contains(a.code))
                }
                #expect(r.aufbauten(fach: a.fach, zyklus: z, nurLücken: true, suche: a.code).isEmpty)
            }
            let stränge = r.aufbauten(fach: .nmg, zyklus: 2, nurLücken: false, suche: "NMG.5.2.2c")
            #expect(stränge.map(\.strang) == ["2"])
            #expect(r.aufbauten(fach: .deutsch, zyklus: 2, nurLücken: false, suche: "Es klopft am Tor").isEmpty)
            #expect(r.aufbauten(fach: .informatik, zyklus: nil, nurLücken: false, suche: "Es klopft am Tor").isEmpty)
            let tor = r.aufbauten(fach: .deutsch, zyklus: 1, nurLücken: true, suche: "Es klopft am Tor")
            #expect(tor.map(\.code) == ["D.6.C.1"])
            let offen = r.aufbauten(fach: .deutsch, zyklus: nil, nurLücken: true)
            #expect(!offen.isEmpty)
            #expect(offen.allSatisfy { zeile in zeile.stufen.contains { r.ohneBezug(zeile.verweis($0)) } })
        }
    }

    @Test func werkstattSucheHaeltDieProfilgrenzenEin() throws {
        for ort in Reisekanton.allCases {
            let r = try #require(Werkstattregister(ort))
            for klasse in 1...6 {
                let suche = Lernsuche(kanton: ort, stufe: klasse)
                let aktiv = r.angebote.filter { $0.klasse == klasse }
                let praxis = aktiv.filter(\.praxis)
                #expect(Set(praxis.map(\.fach)) == Set([.musik, .gestalten, .technik, .sport]))
                #expect(praxis.count == 4)
                #expect(suche.frage("Praktisch üben") == .werkstatt(praxis.map(\.id)))
                let fälle = aktiv.filter { $0.nachrichten == 0 && !$0.praxis }.map(\.id)
                let paare = aktiv.filter { $0.nachrichten == 2 }.map(\.id)
                #expect(suche.frage("Vermuten und nachforschen") == .werkstatt(fälle))
                for a in aktiv {
                    #expect(suche.frage(a.titel) == .werkstatt([a.id]))
                    if a.nachrichten == 2 {
                        #expect(suche.frage(a.fach.titel + " hören") == .werkstatt([a.id]))
                    }
                }
                if klasse >= 3 { #expect(suche.frage("Hören und weitergeben") == .werkstatt(paare)) }
                for a in r.angebote where a.klasse != klasse {
                    if case .werkstatt = suche.frage(a.titel) { Issue.record("Fremde Klasse für \(a.titel)") }
                }
                #expect(suche.frage("Forschen mit meiner Adresse") == .persönlich)
                #expect(suche.frage("Forschen mit Gift") == .hilfe)
            }
        }
    }

    @Test func beideSprachfolgenUndZyklusgrenzen() throws {
        for ort in Reisekanton.allCases {
            let r = try #require(Werkstattregister(ort))
            let englisch = r.angebote.filter { $0.fach == .englisch }
            let französisch = r.angebote.filter { $0.fach == .franzoesisch }
            #expect(englisch.map(\.klasse).sorted() == (ort == .luzern ? [3, 4, 5, 6] : [5, 6]))
            #expect(französisch.map(\.klasse).sorted() == (ort == .bern ? [3, 4, 5, 6] : [5, 6]))
            #expect(englisch.allSatisfy { $0.code == (ort == .luzern ? "FS1E.1.C.1.a" : "FS2E.1.C.1.a") })
            #expect(französisch.allSatisfy { $0.code == (ort == .luzern ? "FS2F.1.C.1.a" : "FS1F.1.C.1.a") })
            for serie in englisch + französisch {
                #expect(serie.nachrichten == 2)
                #expect(serie.grenze.contains("Lesefassung"))
                #expect(r.aufbauten(fach: serie.fach, zyklus: 1, nurLücken: false, suche: serie.titel).isEmpty)
                let angebot = Sprachmittlung.angebot(serie.fach, klasse: serie.klasse, kanton: ort)
                #expect(angebot?.id == serie.id)
            }
        }
    }
}
