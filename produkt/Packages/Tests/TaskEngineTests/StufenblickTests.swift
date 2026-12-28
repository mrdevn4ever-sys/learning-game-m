import Foundation
import Testing
@testable import TaskEngine

struct StufenblickTests {
    @Test func alleKlassenGegenBeideQuellverzeichnisse() throws {
        for kanton in Reisekanton.allCases {
            let register = try #require(Werkstattregister(kanton))
            var gesehen = Set<String>()
            var zahlen = [Int]()
            var vorher = [0, 0, 0]
            for k in 1...6 {
                var n = 0
                for f in Reisefach.allCases {
                    let alle = register.stationen(fach: f, auswahl: .klasse(k))
                    let erwartet = Lernstation.angebot(kanton, k, fach: f)
                    #expect(Set(alle.map(\.id)) == Set(erwartet.map(\.code)))
                    n += alle.count
                    for fund in alle {
                        let s = fund.station
                        let neu = gesehen.insert(fund.id).inserted
                        #expect(neu && s.code == fund.id && s.klasse == k && s.fach == f)
                        let z = fund.aufbau
                        let regel = z.stufen.prefix(while: { $0 != fund.stufe }).reversed()
                            .compactMap { Lernstation.finden(z.verweis($0)) }.first { $0.klasse <= k }
                        let davor = s.davor(in: kanton) { _ in false }
                        #expect(davor?.code == regel?.code)
                        if let davor {
                            #expect(davor.code != s.code && davor.strang == s.strang)
                            #expect(davor.klasse <= k && davor.passt(in: kanton) && davor.fach == f)
                            vorher[davor.klasse == k ? 1 : 2] += 1
                        } else { vorher[0] += 1 }
                    }
                }
                zahlen.append(n)
            }
            let soll = kanton == .luzern ? [237, 222, 198, 197, 226, 201] : [237, 222, 197, 198, 226, 201]
            #expect(zahlen == soll)
            #expect(gesehen.count == 1281)
            #expect(vorher == (kanton == .luzern ? [305, 168, 808] : [305, 170, 806]))
        }
    }

    @Test func jedeMarkeNurAnDerBezeichnetenStufe() throws {
        for kanton in Reisekanton.allCases {
            let r = try #require(Werkstattregister(kanton))
            for (a, n) in [(Werkstattregister.Auswahl.grund1, 216), (.orientierung, 192), (.grund2, 281)] {
                let alle = Reisefach.allCases.flatMap { r.stationen(fach: $0, auswahl: a) }
                #expect(alle.count == n && Set(alle.map(\.id)).count == n)
                for f in alle {
                    #expect(f.markierungen.contains(a.titel))
                    if a == .orientierung { #expect(f.station.klasse <= 4) }
                    if a == .grund1 { #expect(f.station.klasse <= 2) }
                }
            }
            let doppelt = r.stationen(fach: .mathematik, auswahl: .orientierung, suche: "ma.3.b.1.e")
            #expect(doppelt.map(\.id) == ["MA.3.B.1.e"])
            #expect(doppelt.first?.markierungen.count == 2)
            #expect(r.stationen(fach: .mathematik, auswahl: .grund1, suche: "MA.3.B.1.e").isEmpty)
            #expect(r.stationen(fach: .mathematik, auswahl: .klasse(1), suche: " drei brücken ").map(\.id) == ["MA.2.A.1.b"])
        }
    }

    @Test func sprachfolgenUndGesperrteKlassen() throws {
        for k in Reisekanton.allCases {
            let r = try #require(Werkstattregister(k))
            let erste: Reisefach = k == .bern ? .franzoesisch : .englisch
            let zweite: Reisefach = k == .bern ? .englisch : .franzoesisch
            #expect(r.stationen(fach: erste, auswahl: .klasse(2)).isEmpty)
            #expect(!r.stationen(fach: erste, auswahl: .klasse(3)).isEmpty)
            #expect(r.stationen(fach: zweite, auswahl: .klasse(4)).isEmpty)
            #expect(!r.stationen(fach: zweite, auswahl: .klasse(5)).isEmpty)
            #expect(r.stationen(fach: erste, auswahl: .klasse(3), suche: "FS2E.1").isEmpty)
            #expect(r.stationen(fach: .mathematik, auswahl: .klasse(0)).isEmpty)
            #expect(r.stationen(fach: .mathematik, auswahl: .klasse(7)).isEmpty)
            #expect(r.stationen(fach: .bne, auswahl: .grund2).isEmpty)
        }
    }

    @Test func pfeilZyklusUebergangUndGeltung() throws {
        for k in Reisekanton.allCases {
            let r = try #require(Werkstattregister(k))
            let zeilen = r.plan.zeilen
            let mitPfeil = zeilen.filter(\.informatikbeginn)
            #expect(Set(mitPfeil.map(\.code)) == ["MI.2.1", "MI.2.2", "MI.2.3"])
            #expect(mitPfeil.allSatisfy { $0.orientierungstext.contains("Pfeil") && !$0.orientierungstext.contains("Vorgriff") })
            #expect(r.stationen(fach: .informatik, auswahl: .orientierung).count == 4)
            #expect(r.stationen(fach: .informatik, auswahl: .klasse(2), suche: "MI.2.3.d").count == 1)
            #expect(r.stationen(fach: .informatik, auswahl: .klasse(4), suche: "MI.2").isEmpty)
            let bedingt = zeilen.filter { $0.geltung(in: k) != nil }
            #expect(bedingt.count == (k == .bern ? 4 : 0))
            #expect(bedingt.allSatisfy { $0.code.hasPrefix("BS.6.") })
            let a = try #require(zeilen.first { $0.code == "MA.1.B.3" })
            let b = try #require(zeilen.first { $0.code == "MA.2.B.2" })
            let c = try #require(zeilen.first { $0.code == "MA.2.C.3" })
            #expect(a.grundtext(2).contains("Keine Zielstufe"))
            #expect(b.grundtext(1).contains("Keine Zielstufe"))
            #expect(c.orientierungstext.contains("Kein Orientierungspunkt"))
            #expect(a.marke("quelle_fehlt") == "Quelle offen")
        }
    }

    @Test func blattnummernBleibenAnDenJeweiligenDruckGebunden() throws {
        let be = try #require(Primarstufen.für(.bern))
        let lu = try #require(Primarstufen.für(.luzern))
        #expect(lu.zeilen.flatMap(\.teilquellen).isEmpty)
        let auszüge = be.zeilen.filter { !$0.teilquellen.isEmpty }
        #expect(auszüge.count == 28 && auszüge.allSatisfy { $0.fach == "D" })
        #expect(auszüge.flatMap(\.teilquellen).count == 29)
        let dialog = try #require(auszüge.first { $0.code == "D.3.C.1" })
        #expect(dialog.seiten == [31])
        #expect(dialog.teilquellen.map(\.blatt) == [1])
        #expect(dialog.teilquellen.first?.url.contains("ha_id=3&") == true)
        let schreiben = try #require(auszüge.first { $0.code == "D.4.A.1" })
        #expect(schreiben.seiten == [34])
        #expect(schreiben.teilquellen.map(\.blatt) == [16, 16])
        #expect(Set(schreiben.teilquellen.map(\.url)).count == 2)
        for k in Reisekanton.allCases {
            let r = try #require(Werkstattregister(k))
            for f in [Reisefach.gestalten, .technik] {
                #expect(r.stationen(fach: f, auswahl: .orientierung).isEmpty)
                for klasse in 1...6 {
                    #expect(!r.stationen(fach: f, auswahl: .klasse(klasse)).isEmpty)
                }
            }
        }
    }
}
