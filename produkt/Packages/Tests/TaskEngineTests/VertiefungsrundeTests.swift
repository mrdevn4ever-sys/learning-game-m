import Foundation
import Testing
import TaskEngine

struct VertiefungsrundeTests {
    @Test func jedeVertiefungInBeidenKantonenSpielbar() throws {
        let alle = ReiseVertiefung.alle
        var besucht = Set<String>()
        for kanton in Reisekanton.allCases {
            for klasse in 1...6 {
                var heft = Lernreise()
                heft.anwenden(.profil(kanton, klasse))
                #expect(heft.vertiefungsfächer.count == 6)
                for fach in heft.vertiefungsfächer {
                    try #require(heft.anwenden(.vertiefen(fach)) == true)
                    #expect(heft.runde?.vertiefung == true)
                    for _ in 0..<3 {
                        let karte = try #require(heft.runde?.karte)
                        let original = try #require(alle.first { $0.id == karte.id })
                        #expect(karte.stufe == klasse && karte.fach == fach)
                        #expect(karte.antworten[karte.richtig] == original.antworten[original.richtig])
                        besucht.insert(karte.id)
                        heft.anwenden(.wählen(karte.richtig))
                        heft.anwenden(.prüfen)
                        heft.anwenden(.weiter)
                    }
                    #expect(heft.runde?.fertig == true)
                    heft.anwenden(.beenden)
                }
                #expect(heft.verlauf.count == 18)
                #expect(heft.merkliste.isEmpty && heft.pausen.isEmpty)
            }
        }
        #expect(besucht == Set(alle.map(\.id)))
        #expect(besucht.count == 108)
    }

    @Test func zweiGleichzeitigePausenUndWiederholungNachNeustart() throws {
        let basis = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: basis) }
        let ort = try Reisespeicher(basis: basis, profileID: "vogel") { $0.base64EncodedString() }
        var heft = Lernreise()
        #expect(heft.anwenden(.vertiefen(.mathematik)) == false)
        for schritt: Lernreise.Aktion in [.starten(.musik), .wählen(1), .beenden,
                .vertiefen(.musik), .wählen(2), .tipp, .beenden, .profil(.bern, 6),
                .vertiefen(.musik), .beenden, .fortsetzen(2), .prüfen, .beenden, .wiederholen, .beenden] {
            let alt = heft
            try #require(heft.anwenden(schritt) == true)
            try ort.speichern(heft, nach: alt)
            #expect(try ort.laden() == heft)
        }
        #expect(heft.kanton == .luzern && heft.stufe == 1)
        #expect(heft.pause(fach: .musik)?.wahl == 1)
        #expect(heft.pause(fach: .musik, vertiefung: true)?.abgabe?.wahl == 2)
        #expect(heft.pause(fach: nil)?.karte?.id == heft.merkliste.first?.id)
        #expect(heft.pause(fach: nil)?.vertiefung == false)
        #expect(heft.pausen.count == 4)
        #expect(heft.anwenden(.vertiefen(.musik)) == false)
        #expect(heft.anwenden(.starten(.musik)) == false)
        #expect(heft.anwenden(.wiederholen) == false)
        heft.anwenden(.profil(.bern, 6))
        #expect(heft.pause(fach: .musik, vertiefung: true)?.nummer == 3)
        #expect(heft.pause(fach: .musik) == nil)
    }
}
