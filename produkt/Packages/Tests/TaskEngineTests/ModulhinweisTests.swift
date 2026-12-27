import Foundation
import Testing
@testable import TaskEngine

struct ModulhinweisTests {
    @Test func alleFalschenWahlenErhaltenGenauIhrenEigenenPruefschritt() throws {
        let roh = try JSONDecoder().decode([Modulhinweis].self, from: Data(Modulhinweis.inhalt.utf8))
        #expect(roh.count == 294 && Modulhinweis.alle.count == 294)
        var schritte = Set<String>()
        var orte = Set<Int>()
        for zeile in roh {
            let f = try #require(Modulfrage.finden(zeile.id))
            let stufe = f.karte.stufe
            let fach = f.karte.fach
            let kanton = try #require(Reisekanton.allCases.first { $0.fächer(stufe: stufe).contains(fach) })
            var h = Lernreise()
            h.anwenden(.profil(kanton, stufe), zeit: 20)
            for text in f.karte.antworten {
                try #require(h.anwenden(.modultestV1(fach, [f.id]), zeit: 21) == true)
                let karte = try #require(h.runde?.karte)
                let i = try #require(karte.antworten.firstIndex(of: text))
                try #require(h.anwenden(.wählen(i), zeit: 22) == true)
                #expect(h.runde?.abgabe == nil)
                try #require(h.anwenden(.prüfen, zeit: 23) == true)
                let a = try #require(h.runde?.abgabe)
                let schritt = f.prüfschritt(für: a)
                if a.passt {
                    #expect(schritt == nil)
                    #expect(!h.bericht().contains("Zum Nachprüfen"))
                } else {
                    let weg = try #require(zeile.wege.first { $0.wahl == text })
                    #expect(weg.text == schritt)
                    #expect(h.bericht().contains("Zum Nachprüfen · " + weg.text))
                    #expect(schritte.insert(weg.text).inserted)
                    orte.insert(i)
                    for andere in Modulfrage.familie(f.abschnitt) where andere.id != f.id {
                        #expect(andere.prüfschritt(für: a) == nil)
                    }
                }
                try #require(h.anwenden(.weiter, zeit: 24) == true)
                try #require(h.anwenden(.beenden, zeit: 25) == true)
            }
        }
        #expect(schritte.count == 588 && orte == [0, 1, 2])
    }

    @Test func keinHinweisBeiFremdemWortlautOderDoppelterAntwort() throws {
        let alt = try #require(JSONSerialization.jsonObject(with: Data(Modulhinweis.inhalt.utf8)) as? [[String: Any]])
        for art in 0...4 {
            var liste = alt
            var wege = try #require(liste[0]["wege"] as? [[String: String]])
            switch art {
            case 0: liste[0]["frage"] = "Anderer Text"
            case 1: wege.reverse()
            case 2: wege[0]["text"] = wege[1]["text"]
            case 3: wege.removeLast()
            default: liste[0]["id"] = liste[1]["id"]
            }
            liste[0]["wege"] = wege
            let daten = try JSONSerialization.data(withJSONObject: liste)
            #expect(Modulhinweis.lesen(daten).isEmpty)
        }
    }
}
