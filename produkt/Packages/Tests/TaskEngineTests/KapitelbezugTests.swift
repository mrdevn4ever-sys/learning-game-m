import Testing
import TaskEngine

struct KapitelbezugTests {
    @Test func alleFaecherJeKantonMitEigenerQuelleUndBeobachtungsgrenze() throws {
        var beide = Set<String>()
        for k in Reisekanton.allCases {
            let r = try #require(Werkstattregister(k))
            var ids = Set<String>()
            for klasse in 1...6 {
                for fach in Reisefach.allCases {
                    for a in Transferaufgabe.angebote(fach, stufe: klasse) {
                        let bezug = Lehrplanbezug.für(a.id, kanton: k)
                        let zeile = Kapitelbezug.für(a.id, kanton: k)
                        guard k.fächer(stufe: klasse).contains(fach) else {
                            #expect(bezug == nil && zeile == nil)
                            continue
                        }
                        let b = try #require(bezug)
                        #expect(!b.ziel.isEmpty && !b.grenze.isEmpty && !b.quellen.isEmpty)
                        ids.insert(a.id)
                        if fach == .bne {
                            #expect(zeile == nil)
                            continue
                        }
                        let z = try #require(zeile)
                        #expect(z.aufgabe == a && b.code == z.code)
                        #expect(z.ziel == b.ziel && z.grenze == b.grenze)
                        #expect(b.quellen.count == 1 && b.quellen.first?.url == z.aufbau.url)
                        let host = k == .luzern ? "https://lu.lehrplan.ch/" : "https://be.lehrplan.ch/"
                        #expect(z.aufbau.url.hasPrefix(host))
                        #expect(z.fundstelle.contains(z.code) && !z.aufbau.seiten.isEmpty)
                        let treffer = r.anwendungen(z.code).filter { $0.id == a.id }
                        #expect(treffer.count == 1)
                    }
                }
            }
            #expect(ids.count == 62 && r.kapitel.count == 56)
            #expect(Set(r.kapitel.map(\.code)).count == 54)
            beide.formUnion(ids)
        }
        #expect(beide.count == 64)
    }

    @Test func abweichendeZyklenUndFremdsprachenAusdruecklichPruefen() throws {
        for k in Reisekanton.allCases {
            let zeilen = Kapitelbezug.alle(k)
            let vor = zeilen.filter { $0.einordnung == "Vorgriff" }.map(\.id).sorted()
            #expect(vor == ["informatik-3-praxis-v1", "informatik-4-praxis-v1"])
            let zurück = zeilen.filter { $0.einordnung == "Rückgriff" }.map(\.id)
            #expect(zurück == ["nmg-3-praxis-v1"])
            for fall in zeilen {
                if fall.aufgabe.fach == .englisch {
                    #expect(fall.code.hasPrefix(k == .luzern ? "FS1E." : "FS2E."))
                }
                if fall.aufgabe.fach == .franzoesisch {
                    #expect(fall.code.hasPrefix(k == .luzern ? "FS2F." : "FS1F."))
                }
            }
            #expect(Kapitelbezug.für("sport-7-praxis-v1", kanton: k) == nil)
        }
    }

    @Test func nachTitelKennungUndStufeSuchenOhneLueckenOderAngeboteZuVerdoppeln() throws {
        for k in Reisekanton.allCases {
            let r = try #require(Werkstattregister(k))
            for a in r.kapitel {
                let fach = a.aufgabe.fach
                for text in [a.aufgabe.titel, a.id, a.code] {
                    let treffer = r.aufbauten(fach: fach, zyklus: nil, nurLücken: false, suche: text)
                    let passend = treffer.filter { $0.id == a.aufbau.id }
                    #expect(passend.count == 1)
                }
                #expect(r.aufbauten(fach: fach, zyklus: nil, nurLücken: true, suche: a.code).isEmpty)
                #expect(!r.ohneBezug(a.code))
                #expect(!r.angebote.contains { $0.id == a.id })
            }
            let pässe = r.anwendungen("BS.4.B.1.4c").map(\.aufgabe.stufe)
            #expect(pässe == [4, 5, 6])
            #expect(!r.werkstätten("BS.4.B.1.4c").isEmpty)
            #expect(r.anwendungen("BS.4.B.1.4e").isEmpty)
            #expect(r.aufbauten(fach: .sport, zyklus: 1, nurLücken: false, suche: "Pass durch die Lücke").isEmpty)
        }
    }
}
