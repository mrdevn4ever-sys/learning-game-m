import Foundation
import Testing
@testable import TaskEngine

struct ModultransferTests {
    @Test func alleFaecherErhaltenDreiGetrennteVariantenMitPassenderLernseite() throws {
        var alle = Set<String>()
        var fragen = Set<String>()
        var proben = Set<String>()
        var beispiele = Set<String>()
        var wege = 0
        for kanton in Reisekanton.allCases {
            var ort = Set<String>()
            for stufe in 1...6 {
                var h = Lernreise()
                h.anwenden(.profil(kanton, stufe), zeit: 10)
                for fach in h.fächer {
                    wege += 1
                    let b = try #require(Jahresbilanz(heft: h, fach: fach, jetzt: 50, auswahl: .mitAnwendung))
                    for a in b.abschnitte {
                        let familie = Modulfrage.familie(a.id)
                        #expect(familie.map(\.variante) == ["A", "B", "C"])
                        #expect(a.frage == familie.first && a.plan?.wiederholung == false)
                        for f in familie {
                            let hilfe = try #require(f.hilfe)
                            #expect(a.ziel.lektionen.contains(hilfe.seite))
                            if f.variante == "C" {
                                #expect(Lernmaterial.zurKarte(f.karte) == hilfe.seite)
                            }
                            #expect(f.karte.stufe == stufe && f.karte.fach == fach)
                            #expect(hilfe.beispiel != f.vergleich && f.karte.frage != f.anschluss)
                            ort.insert(f.id)
                            if alle.insert(f.id).inserted {
                                #expect(fragen.insert(f.karte.frage).inserted)
                                #expect(proben.insert(f.anschluss).inserted)
                                #expect(beispiele.insert(hilfe.beispiel).inserted)
                            }
                        }
                    }
                }
            }
            #expect(ort.count == (kanton == .luzern ? 426 : 429))
        }
        #expect(wege == 120 && alle.count == 441 && beispiele.count == 441)
    }

    @Test func allePruefschritteFolgenDerWahlAuchNachDemMischen() throws {
        let liste = Modulfrage.anwendungen
        #expect(liste.count == 147)
        var positionen = Set<Int>()
        for (id, f) in liste {
            let t = try #require(Modultransfer.alle[f.abschnitt])
            var h = Lernreise()
            let ort = try #require(Reisekanton.allCases.first { $0.fächer(stufe: f.karte.stufe).contains(f.karte.fach) })
            h.anwenden(.profil(ort, f.karte.stufe), zeit: 1)
            for text in [t.richtig, t.falsch1, t.falsch2] {
                try #require(h.anwenden(.modultestV1(f.karte.fach, [id]), zeit: 2) == true)
                let k = try #require(h.runde?.karte)
                let wahl = try #require(k.antworten.firstIndex(of: text))
                try #require(h.anwenden(.wählen(wahl), zeit: 3) == true)
                try #require(h.anwenden(.prüfen, zeit: 4) == true)
                let a = try #require(h.runde?.abgabe)
                #expect(a.passt == (text == t.richtig))
                if a.passt {
                    #expect(f.prüfschritt(für: a) == nil)
                    #expect(!h.bericht().contains("Zum Nachprüfen"))
                } else {
                    positionen.insert(wahl)
                    let hinweis = text == t.falsch1 ? t.hinweis1 : t.hinweis2
                    #expect(f.prüfschritt(für: a) == hinweis)
                    #expect(h.bericht().contains("Zum Nachprüfen · " + hinweis))
                }
                #expect(Modulfrage.paar(f.abschnitt).first?.prüfschritt(für: a) == nil)
                try #require(h.anwenden(.weiter, zeit: 5) == true)
                try #require(h.anwenden(.beenden, zeit: 6) == true)
            }
        }
        #expect(positionen == [0, 1, 2])
    }

    @Test func fehlerhafterInhaltUndFremdeKennungenBleibenGesperrt() throws {
        var daten = try #require(JSONSerialization.jsonObject(with: Data(Modultransfer.inhalt.utf8)) as? [[String: String]])
        let original = try #require(daten.first)
        for feld in ["abschnitt", "grund", "richtig", "hinweis1", "beispiel", "basis"] {
            daten[0][feld] = ""
            let json = try JSONSerialization.data(withJSONObject: daten)
            #expect(Modultransfer.lesen(json).isEmpty)
            daten[0] = original
        }
        daten[0] = daten[1]
        let doppelt = try JSONSerialization.data(withJSONObject: daten)
        #expect(Modultransfer.lesen(doppelt).isEmpty)
        #expect(Modultransfer.lesen(Data("[]".utf8)).isEmpty)
        var h = Lernreise()
        let alt = h
        for ids in [["modul-v1-C-unbekannt"], ["modul-v1-C-ma-1-doppelt", "modul-v1-B-ma-1-doppelt"],
                    ["modul-v1-C-ma-6-preise"], ["modul-v1-D-ma-1-doppelt"]] {
            #expect(h.anwenden(.modultestV1(.mathematik, ids)) == false)
            #expect(h == alt)
        }
    }
}
