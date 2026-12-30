import CoreDomain
import Foundation
import TaskEngine
import Testing

struct PraxisprobeTests {
    typealias Zeichen = Praxisprobe.Zeichen

    private func pruefe(_ plan: [Zeichen]) -> Praxisprobe {
        var runde = Praxisprobe()
        for zeichen in plan { runde.anhaengen(zeichen) }
        runde.pruefen()
        return runde
    }

    @Test func alleFolgen() {
        let passend: [[Zeichen]] = [
            [.hand, .faust, .hand], [.hand, .daumen, .hand],
            [.faust, .hand, .faust], [.faust, .daumen, .faust],
            [.daumen, .hand, .daumen], [.daumen, .faust, .daumen]
        ]
        var anzahl = 0
        for a in Zeichen.allCases {
            for b in Zeichen.allCases {
                for c in Zeichen.allCases {
                    let plan = [a, b, c]
                    let runde = pruefe(plan)
                    let gilt = passend.contains(plan)
                    #expect(runde.pruefung.musterErfuellt == (gilt ? .yes : .no))
                    #expect(runde.schritt == (gilt ? .ausprobieren : .planen))
                    #expect(runde.ausfuehrungBeobachtet == .unknown)
                    #expect(runde.eintrag == nil)
                    anzahl += 1
                }
            }
        }
        #expect(anzahl == 27)
    }

    @Test func offenBisZurAbgabe() {
        for plan: [Zeichen] in [[], [.hand], [.hand, .faust]] {
            var runde = pruefe(plan)
            runde.abschliessen(.ausprobiert)
            #expect(runde.schritt == .planen)
            #expect(runde.pruefung.musterErfuellt == .unknown)
            #expect(runde.eintrag == nil)
        }
        var runde = Praxisprobe()
        runde.zurueck()
        for zeichen: Zeichen in [.hand, .faust, .hand, .daumen] { runde.anhaengen(zeichen) }
        #expect(runde.plan == [.hand, .faust, .hand])
        #expect(runde.pruefung.musterErfuellt == .unknown)
    }

    @Test func korrigierenUndOhneNotizBeenden() {
        var runde = pruefe([.hand, .hand, .hand])
        #expect(runde.pruefung == .gleicheMitte)
        runde.abschliessen(.vorgestellt)
        #expect(runde.eintrag == nil)
        runde.zurueck()
        #expect(runde.pruefung == .offen)
        runde.zurueck()
        runde.anhaengen(.faust)
        runde.anhaengen(.daumen)
        runde.pruefen()
        #expect(runde.pruefung == .andererSchluss)
        runde.zurueck()
        runde.anhaengen(.hand)
        runde.pruefen()
        runde.ueberarbeiten()
        #expect(runde.pruefung == .offen)
        runde.pruefen()
        runde.abschliessen(nil)
        #expect(runde.schritt == .fertig(nil))
        #expect(runde.pruefung.musterErfuellt == .yes)
        #expect(runde.eintrag == nil)
        #expect(runde.ausfuehrungBeobachtet == .unknown)
    }

    // Eigene, stabil benannte XML-Identität für jede der beiden Aussagen.
    @Test func ausprobiertBleibtSelbstauskunft() throws {
        try notizBleibtSelbstauskunft(.ausprobiert)
    }

    @Test func vorgestelltBleibtSelbstauskunft() throws {
        try notizBleibtSelbstauskunft(.vorgestellt)
    }

    private func notizBleibtSelbstauskunft(_ notiz: Praxisprobe.Notiz) throws {
        var runde = pruefe([.daumen, .hand, .daumen])
        runde.abschliessen(notiz)
        let eintrag = try #require(runde.eintrag)
        let daten = try JSONEncoder().encode(eintrag)
        let geladen = try JSONDecoder().decode(Praxisprobe.Eintrag.self, from: daten)
        #expect(geladen.plan == [.daumen, .hand, .daumen])
        #expect(geladen.notiz == notiz)
        #expect(runde.ausfuehrungBeobachtet == .unknown)
        let fertig = runde
        runde.ueberarbeiten()
        runde.zurueck()
        runde.abschliessen(nil)
        #expect(runde == fertig)
    }

    @Test func fremdeVersionOderDefekteNotizVerwerfen() {
        for json in [
            #"{"version":2,"plan":["hand","faust","hand"],"notiz":"ausprobiert"}"#,
            #"{"version":1,"plan":["hand","faust"],"notiz":"ausprobiert"}"#,
            #"{"version":1,"plan":["hand","hand","hand"],"notiz":"ausprobiert"}"#,
            #"{"version":1,"plan":["hand","faust","hand"]}"#
        ] {
            #expect(throws: DecodingError.self) {
                try JSONDecoder().decode(Praxisprobe.Eintrag.self, from: Data(json.utf8))
            }
        }
    }
}

extension PraxisprobeTests {
    @MainActor @Test func getrennteProfileUndLoeschung() throws {
        let basis = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: basis) }
        var runde = pruefe([.hand, .faust, .hand])
        runde.abschliessen(.ausprobiert)
        let eintrag = try #require(runde.eintrag)
        let a = try Praxisheft(basis: basis, profileID: "A")
        let b = try Praxisheft(basis: basis, profileID: "a")
        try a.aendern(von: nil, zu: eintrag)
        #expect(try Praxisheft(basis: basis, profileID: "A").lesen() == eintrag)
        #expect(try b.lesen() == nil)
        #expect(throws: CocoaError.self) { try a.aendern(von: nil, zu: nil) }
        try b.aendern(von: nil, zu: eintrag)
        try a.aendern(von: eintrag, zu: nil)
        #expect(try a.lesen() == nil)
        #expect(try b.lesen() == eintrag)
    }

    @Test func bergmusterStartUndUnveraenderlichesErstesZeichen() throws {
        let zeichen: [Bergmuster.Zeichen] = [.sonne, .mond, .stern]
        #expect(Bergmuster.Zeichen.allCases.count == 3)
        for a in zeichen {
            #expect(Bergmuster.Zeichen.allCases.contains(a))
            #expect(Bergmuster(anfang: a, mitte: a) == nil)
            for b in zeichen where b != a {
                var p = try #require(Bergmuster(anfang: a, mitte: b))
                #expect(p.vorbild == [a, b, a])
                #expect(p.plan == [a])
                #expect(p.phase == .ergänzen)
                #expect(p.befund == .offen)
                let start = p
                p.zurück()
                #expect(p == start)
                p.prüfen()
                #expect(p == start)
                p.weiter()
                #expect(p == start)
                for wahl in zeichen {
                    p.wählen(wahl)
                    #expect(p.plan == [a, wahl])
                    let zwei = p
                    p.prüfen()
                    #expect(p == zwei)
                    p.weiter()
                    #expect(p == zwei)
                    p.zurück()
                    #expect(p == start)
                }
            }
        }
    }

    @Test func bergmusterAlleErgaenzungenAuchMitAndererMitte() throws {
        var gesamt = 0, vorbild = 0, variante = 0
        for a in Bergmuster.Zeichen.allCases {
            for b in Bergmuster.Zeichen.allCases where b != a {
                let start = try #require(Bergmuster(anfang: a, mitte: b))
                for m in Bergmuster.Zeichen.allCases {
                    for z in Bergmuster.Zeichen.allCases {
                        var p = start
                        p.wählen(m)
                        p.wählen(z)
                        #expect(p.plan == [a, m, z])
                        #expect(p.befund == .offen)
                        let voll = p
                        p.wählen(b)
                        #expect(p == voll)
                        p.weiter()
                        #expect(p == voll)
                        p.prüfen()
                        #expect(p.phase == .ergänzen)
                        #expect(p.plan == voll.plan)
                        if m == a {
                            #expect(p.befund == (z == a ? .mitte : .beides))
                        } else {
                            #expect(p.befund == (z == a ? .passt : .schluss))
                        }
                        let geprüft = p
                        p.wählen(a)
                        #expect(p == geprüft)
                        p.weiter()
                        if m != a && z == a {
                            if m == b { vorbild += 1 } else { variante += 1 }
                            #expect(p.phase == .selbst)
                            #expect(p.plan.isEmpty)
                            #expect(p.befund == .offen)
                        } else {
                            #expect(p == geprüft)
                        }
                        gesamt += 1
                    }
                }
            }
        }
        #expect(gesamt == 54)
        #expect(vorbild == 6 && variante == 6)
    }

    @Test func bergmusterAlleFreienPlaeneUndAbschlussSperre() throws {
        let erlaubt: [[Bergmuster.Zeichen]] = [
            [.sonne, .mond, .sonne], [.sonne, .stern, .sonne],
            [.mond, .sonne, .mond], [.mond, .stern, .mond],
            [.stern, .sonne, .stern], [.stern, .mond, .stern]
        ]
        var anzahl = 0, abgeschlossen = 0
        for muster in erlaubt {
            for einstieg in erlaubt where einstieg[0] == muster[0] {
                var frei = try #require(Bergmuster(anfang: muster[0], mitte: muster[1]))
                frei.wählen(einstieg[1])
                frei.wählen(einstieg[2])
                frei.prüfen()
                frei.weiter()
                try #require(frei.phase == .selbst && frei.plan.isEmpty)
                let leer = frei
                frei.zurück()
                #expect(frei == leer)
                for a in Bergmuster.Zeichen.allCases {
                    for m in Bergmuster.Zeichen.allCases {
                        for z in Bergmuster.Zeichen.allCases {
                            var p = frei
                            let plan = [a, m, z]
                            for wahl in plan {
                                let vorher = p
                                p.prüfen()
                                #expect(p == vorher)
                                p.weiter()
                                #expect(p == vorher)
                                p.wählen(wahl)
                            }
                            #expect(p.plan == plan && p.befund == .offen)
                            let voll = p
                            p.weiter()
                            #expect(p == voll)
                            p.prüfen()
                            #expect(p.phase == .selbst && p.plan == plan)
                            let geprüft = p
                            p.wählen(.sonne)
                            #expect(p == geprüft)
                            if erlaubt.contains(plan) {
                                #expect(p.befund == .passt)
                                p.weiter()
                                #expect(p.phase == .fertig && p.plan == plan && p.befund == .passt)
                                let ende = p
                                p.zurück()
                                #expect(p == ende)
                                p.wählen(.stern)
                                #expect(p == ende)
                                p.prüfen()
                                #expect(p == ende)
                                p.weiter()
                                #expect(p == ende)
                                abgeschlossen += 1
                            } else {
                                if a == z {
                                    #expect(p.befund == .mitte)
                                } else {
                                    #expect(p.befund == (a == m ? .beides : .schluss))
                                }
                                p.weiter()
                                #expect(p == geprüft)
                            }
                            anzahl += 1
                        }
                    }
                }
            }
        }
        #expect(anzahl == 324 && abgeschlossen == 72)
    }

    @Test func bergmusterRuecknahmeEntwertetAuchPassendePruefung() throws {
        let anfang = try #require(Bergmuster(anfang: .sonne, mitte: .mond))
        var frei = anfang
        frei.wählen(.stern)
        frei.wählen(.sonne)
        frei.prüfen()
        frei.weiter()
        try #require(frei.phase == .selbst)
        for start in [anfang, frei] {
            for mitte in Bergmuster.Zeichen.allCases {
                for ende in Bergmuster.Zeichen.allCases {
                    var p = start
                    if start.phase == .selbst { p.wählen(.sonne) }
                    p.wählen(mitte)
                    p.wählen(ende)
                    p.prüfen()
                    #expect(p.befund != .offen)
                    p.zurück()
                    #expect(p.plan == [.sonne, mitte] && p.befund == .offen)
                    p.weiter()
                    #expect(p.phase == start.phase)
                    p.zurück()
                    p.wählen(.mond)
                    p.wählen(.sonne)
                    #expect(p.befund == .offen)
                    p.weiter()
                    #expect(p.phase == start.phase)
                    p.prüfen()
                    #expect(p.befund == .passt)
                    p.zurück()
                    p.zurück()
                    p.zurück()
                    #expect(p == start)
                }
            }
        }
    }

    @Test func zweiHilfenUndVerdecktesVorbildBeiNeuemPlan() {
        var p = Bergmuster()
        #expect(p.plan == [.sonne] && p.vorbild == [.sonne, .mond, .sonne])
        #expect(p.hinweis == nil && p.bildhilfe == nil)
        #expect(!p.hörtext.contains("Lok") && p.hörtext.contains("Mond"))
        p.helfen()
        #expect(p.hinweis != nil && p.bildhilfe == nil && !p.hörtext.contains("Lok"))
        p.helfen()
        p.helfen()
        #expect(p.tipps == 2 && !p.darfHelfen && p.hörtext.contains("Lok"))
        p.wählen(.sonne)
        p.wählen(.stern)
        p.prüfen()
        #expect(p.befund == .beides && p.hörtext.contains("zwei Bilder"))
        p.zurück()
        p.zurück()
        #expect(p.tipps == 2 && p.hörtext.contains("Lok"))
        p.wählen(.stern)
        p.wählen(.sonne)
        p.prüfen()
        #expect(p.befund == .passt && !p.darfHelfen)
        p.weiter()
        #expect(p.phase == .selbst && p.tipps == 0)
        #expect(!p.hörtext.contains("Lok") && !p.hörtext.contains("Sonne") && !p.hörtext.contains("Mond"))
        for z in p.vorbild.reversed() { p.wählen(z) }
        p.prüfen()
        p.weiter()
        let fertig = p
        p.helfen()
        #expect(p == fertig && !p.darfHelfen && !p.darfZurück && !p.darfWählen && !p.darfPrüfen)
    }

    @Test func gleichGebliebenerAnfangMitZweiFehlernBrauchtZweiRuecknahmen() {
        var doppelt = 0, mitte = 0, schluss = 0, passend = 0
        for a in Zeichen.allCases {
            for b in Zeichen.allCases {
                for c in Zeichen.allCases {
                    var r = pruefe([a, b, c])
                    #expect(r.planansage.contains([a, b, c].map(\.titel).joined(separator: ", ")))
                    if a == b && a != c {
                        #expect(r.planhinweis.contains("zwei Zeichen"))
                        r.zurueck()
                        r.zurueck()
                        r.anhaengen(c)
                        r.anhaengen(a)
                        r.pruefen()
                        #expect(r.pruefung == .passend)
                        doppelt += 1
                    } else if a == b {
                        #expect(r.planhinweis.contains("Drei gleiche"))
                        mitte += 1
                    } else if a != c {
                        #expect(r.planhinweis.contains("letzte Zeichen"))
                        schluss += 1
                    } else {
                        #expect(r.planhinweis.contains("passt"))
                        passend += 1
                    }
                }
            }
        }
        #expect(doppelt == 6)
        #expect(mitte == 3)
        #expect(schluss == 12)
        #expect(passend == 6)
    }

    @Test func probeSchreibtNieEineNotizOderEineBeobachteteAusfuehrung() {
        let gruss = pruefe([.daumen, .hand, .daumen])
        #expect(gruss.planansage.contains(Praxisprobe.grenze))
        for notiz: Praxisprobe.Notiz? in [nil, .vorgestellt, .ausprobiert] {
            var r = gruss
            r.abschliessen(notiz)
            let vor = r
            var p = Bergmuster()
            p.wählen(.mond)
            p.wählen(.sonne)
            p.prüfen()
            p.weiter()
            #expect(r == vor && r.eintrag?.notiz == notiz)
            #expect(r.planansage.contains(Praxisprobe.grenze))
            #expect(r.ausfuehrungBeobachtet == .unknown)
            #expect(!r.planansage.contains("Sonne"))
        }
    }
}
