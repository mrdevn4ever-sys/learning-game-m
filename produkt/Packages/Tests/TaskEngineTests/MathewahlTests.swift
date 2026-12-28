import Foundation
import Testing
@testable import TaskEngine

struct MathewahlTests {
    private func zahl(_ s: String) -> Int? {
        if s.hasSuffix(" Uhr") { return Matheatelier.Format.uhrzeit.lesen(s) }
        if s.hasPrefix("Fr. ") {
            let wert = s.dropFirst(4)
            return Int(wert.replacingOccurrences(of: ".", with: ""))
        }
        let n = s.split(separator: " ").first.map(String.init) ?? ""
        return Int(n.replacingOccurrences(of: "'", with: ""))
    }

    @Test func beideFehlwahlenUndAlleSechzehnArten() throws {
        var arten = Set<String>()
        var daneben = 0
        for stufe in 1...6 {
            for seed in UInt64(0)..<32 {
                let k = try #require(ReiseMathe.karte(stufe: stufe, seed: seed))
                arten.insert(ReiseMathe.lernthema(stufe: stufe, seed: seed))
                let soll = try #require(zahl(k.antworten[k.richtig]))
                #expect(ReiseMathe.rückfrage(k, wahl: k.richtig) == nil)
                var hinweise = Set<String>()
                for wahl in k.antworten.indices where wahl != k.richtig {
                    let wert = try #require(zahl(k.antworten[wahl]))
                    let t = try #require(ReiseMathe.rückfrage(k, wahl: wahl))
                    #expect(t.contains("um \(abs(wert - soll)) "))
                    #expect(t.contains(wert > soll ? "zu hoch" : "zu tief"))
                    #expect(!t.contains("Du hast"))
                    hinweise.insert(t)
                    daneben += 1
                }
                #expect(hinweise.count == 2)
            }
        }
        #expect(arten.count == 16)
        #expect(daneben == 384)
    }

    @Test func keineFremdeKarteOderUngueltigeWahl() throws {
        let k = try #require(ReiseMathe.karte(stufe: 1, seed: 0))
        #expect(ReiseMathe.rückfrage(k, wahl: -1) == nil)
        #expect(ReiseMathe.rückfrage(k, wahl: 3) == nil)
        let andere = Reisekarte(id: k.id, fach: k.fach, stufe: k.stufe, frage: "Andere Frage",
                                antworten: k.antworten, richtig: k.richtig, tipp: k.tipp, grund: k.grund)
        #expect(ReiseMathe.rückfrage(andere, wahl: (k.richtig + 1) % 3) == nil)
        #expect(ReiseMathe.karte(stufe: 0, seed: 0) == nil)
        #expect(ReiseMathe.karte(stufe: 7, seed: 0) == nil)
    }
}
