import Foundation
import Testing
@testable import TaskEngine

struct GrundkursTests {
    private var daten: [String] { [Grundkurs.sprache, Grundkurs.welt, Grundkurs.praxis] }

    @Test func alleAktivenLektionenUndModulvariantenFuehrenZumRichtigenAbschnitt() throws {
        var seiten = Set<String>(), ziele = Set<String>(), fragen = Set<String>()
        var anzahl = [Reisekanton: Int]()
        var module = Set<String>()
        for ort in Reisekanton.allCases {
            for klasse in 1...6 {
                for fach in ort.fächer(stufe: klasse) {
                    let pfad = try #require(Lernpfad(fach: fach, stufe: klasse, kanton: ort))
                    let erwartet = Lernmaterial.fachthemen(fach: fach, stufe: klasse, kanton: ort)
                    #expect(Set(erwartet.map(\.id)) == Set(pfad.abschnitte.flatMap { $0.lektionen.map(\.id) }))
                    for abschnitt in pfad.abschnitte {
                        let z = try #require(Zielweg.finden(abschnitt.id))
                        let k = try #require(Grundkurs.finden(z.id))
                        #expect(k.vorwissen == z.vorwissen && k.titel == z.titel)
                        #expect(k.klasse == klasse && k.fach == fach)
                        ziele.insert(k.id)
                        fragen.insert(k.frage)
                        for lektion in abschnitt.lektionen {
                            #expect(Grundkurs.für(lektion) == k)
                            seiten.insert(lektion.id)
                            anzahl[ort, default: 0] += 1
                        }
                        for variante in ["A", "B", "C"] {
                            let m = try #require(Modulfrage.finden("modul-v1-\(variante)-" + z.id))
                            #expect(Grundkurs.finden(m.abschnitt) == k)
                            #expect(k.frage != m.karte.frage && k.beispiel != m.karte.grund)
                            module.insert(m.id)
                        }
                        let kurz = try #require(Freifrage.finden(k.id))
                        #expect(Grundkurs.für(kurz.seite) == k)
                        #expect(k.frage != kurz.frage && k.beispiel != z.darstellung)
                    }
                }
            }
        }
        #expect(seiten.count == 390 && fragen.count == 147 && ziele.count == 147)
        #expect(module.count == 441 && anzahl == [.bern: 378, .luzern: 378])
        #expect(Grundkurs.finden("ma-1-doppelt ") == nil)
    }

    @Test func beideAntwortlagenErklaerungErstNachBestaetigungUndZweiterWeg() throws {
        var anzahl = 0
        for teil in daten {
            let zeilen = try JSONDecoder().decode([[String]].self, from: Data(teil.utf8))
            for r in zeilen {
                let k = try #require(Grundkurs.finden(r[0]))
                let a = Grundversuch(k)
                let b = Grundversuch(k, nummer: 2)
                #expect(a.möglichkeiten == Array(b.möglichkeiten.reversed()))
                #expect(!a.lesetext.contains(r[5]) && !a.lesetext.contains(r[6]))
                #expect(a.rückmeldung == nil && a.alternative == nil)
                for start in [a, b] {
                    for index in 0...1 {
                        var v = start
                        let passt = v.möglichkeiten[index] == r[3]
                        let geöffnet = v.anwenden(.öffnen)
                        let erste = v.anwenden(.wählen(1-index))
                        let geändert = v.anwenden(.wählen(index))
                        #expect(geöffnet && erste && geändert)
                        #expect(v.passt == nil && v.rückmeldung == nil && v.alternative == nil)
                        let bestätigt = v.anwenden(.prüfen)
                        #expect(bestätigt && v.passt == passt)
                        #expect(v.rückmeldung?.hasSuffix(r[5]) == true)
                        #expect(v.alternative == (passt ? nil : r[6]))
                        #expect(v.lesetext.contains(r[5]) && v.lesetext.contains(r[6]) == !passt)
                        if passt {
                            let anders = v.anwenden(.anders)
                            #expect(anders && v.alternative == r[6])
                        }
                        let vor = v
                        let verboten = v.anwenden(.wählen(1-index))
                        let doppelt = v.anwenden(.prüfen)
                        #expect(!verboten && !doppelt && v == vor)
                        anzahl += 1
                    }
                }
            }
        }
        #expect(anzahl == 588)
    }

    @Test func vorlesenStillerNeustartUndKeineErfundeneWahl() throws {
        let kurs = try #require(Grundkurs.finden("ma-1-doppelt"))
        var v = Grundversuch(kurs)
        let anfang = v
        for schritt in [Grundversuch.Schritt.vorlesen, .wählen(1), .prüfen, .anders, .zurück] {
            let ok = v.anwenden(schritt)
            #expect(!ok && v == anfang)
        }
        let aktiv = v.anwenden(.öffnen)
        #expect(aktiv)
        for schritt in [Grundversuch.Schritt.öffnen, .wählen(-1), .wählen(2), .prüfen] {
            let vor = v
            let ok = v.anwenden(schritt)
            #expect(!ok && v == vor)
        }
        let ton = v.anwenden(.vorlesen)
        let anders = v.anwenden(.anders)
        let schliessen = v.anwenden(.zurück)
        #expect(ton && anders && schliessen && !v.offen && v.wahl == nil)
        let wieder = v.anwenden(.öffnen)
        #expect(wieder && v.vorlesen && v.anders && v.passt == nil)
        #expect(v.einordnung.contains("keine bestätigte Wahl"))
        #expect(Grundversuch(kurs) == anfang)
    }

    @Test func fehlendeDoppelteUndBeschaedigteEintraegeWerdenVerworfen() throws {
        let zeilen = try JSONDecoder().decode([[String]].self, from: Data(daten[0].utf8))
        let varianten: [(inout [[String]]) -> Void] = [
            { $0.removeLast() }, { $0[0].removeLast() }, { $0[0][0] = "unbekannt" },
            { $0[0][0] = $0[1][0] }, { $0[0][2] = $0[1][2] },
            { $0[1][4] = $0[1][3] }, { $0[0][5] = " " },
            { $0[1][6] = $0[1][1] }, { $0[0][5] = $0[0][6] },
            { $0[1][2] = Zielweg.finden("ma-1-doppelt")?.fall(.üben).frage ?? "" }
        ]
        for ändern in varianten {
            var kopie = zeilen
            ändern(&kopie)
            let roh = String(decoding: try JSONEncoder().encode(kopie), as: UTF8.self)
            #expect(Grundkurs.laden([roh, daten[1], daten[2]]).isEmpty)
        }
        #expect(Grundkurs.laden(["["]).isEmpty)
        #expect(Grundkurs.laden(daten).count == 147)
    }
}
