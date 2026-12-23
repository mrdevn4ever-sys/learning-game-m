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

struct NeueVertiefungTests {
    @Test func nurDieDreizehnPraezisiertenAufgabenWechselnDieKennung() throws {
        let neu = ReiseVertiefung.aktuell
        let alt = ReiseVertiefung.alle
        #expect(neu.count == 108)
        #expect(Set(neu.map(\.id)).count == 108)
        #expect(Set(neu.map(\.frage)).count == 108)
        var ersetzt = Set<Int>()
        for (index, paar) in zip(alt, neu).enumerated() {
            let (a, b) = paar
            if a.id == b.id {
                #expect(a == b)
                continue
            }
            ersetzt.insert(index + 1)
            #expect(b.id == String(a.id.dropLast()) + "2")
            #expect(a.stufe == b.stufe && a.fach == b.fach)
            #expect(a.frage != b.frage || a.antworten != b.antworten)
            #expect(Set(b.antworten).count == 3)
            #expect(b.richtig == a.richtig)
            #expect(!b.tipp.lowercased().contains(b.antworten[b.richtig].lowercased()))
        }
        #expect(ersetzt == [2, 3, 4, 5, 21, 27, 30, 36, 52, 66, 80, 89, 100])
        #expect(neu[79].frage.contains("Vierteldrehung"))
        #expect(neu[20].frage.contains("weisses Papier"))
        #expect(neu[65].frage.contains("Stoppuhr"))
    }

    @Test func alteZusatzpauseBleibtUndNeueRundeNutztPraeziseFrage() throws {
        var heft = Lernreise()
        heft.anwenden(.profil(.bern, 3))
        heft.anwenden(.vertiefen(.informatik))
        let alt = try #require(heft.runde)
        #expect(alt.karten[1].id.hasSuffix("-v1"))
        heft.anwenden(.beenden)
        #expect(heft.anwenden(.zusatzrunde(.informatik)) == false)
        heft.anwenden(.fortsetzen(alt.nummer))
        #expect(heft.runde == alt)
        for _ in 0..<3 {
            heft.anwenden(.wählen(1))
            heft.anwenden(.prüfen)
            heft.anwenden(.weiter)
        }
        heft.anwenden(.beenden)
        heft.anwenden(.zusatzrunde(.informatik))
        let neu = try #require(heft.runde)
        #expect(neu.karten[1].id.hasSuffix("-v2"))
        #expect(neu.vertiefung)
        #expect(heft.verlauf[1].karte == alt.karten[1])
        heft.anwenden(.beenden)
        #expect(heft.pause(fach: .informatik, vertiefung: true) == neu)
        #expect(heft.anwenden(.vertiefen(.informatik)) == false)
    }

    @Test func alleNeuenRundenVerwendenDieAktuellenAntworten() throws {
        for ort in Reisekanton.allCases {
            for stufe in 1...6 {
                var heft = Lernreise()
                heft.anwenden(.profil(ort, stufe))
                for fach in heft.vertiefungsfächer {
                    heft.anwenden(.zusatzrunde(fach))
                    let runde = try #require(heft.runde)
                    #expect(runde.karten.count == 3)
                    for karte in runde.karten {
                        let vorlage = try #require(ReiseVertiefung.aktuell.first { $0.id == karte.id })
                        #expect(vorlage.frage == karte.frage && vorlage.fach == fach && vorlage.stufe == stufe)
                        #expect(vorlage.antworten[vorlage.richtig] == karte.antworten[karte.richtig])
                        heft.anwenden(.wählen(karte.richtig))
                        heft.anwenden(.prüfen)
                        heft.anwenden(.weiter)
                    }
                    heft.anwenden(.beenden)
                }
                #expect(heft.verlauf.count == 18 && heft.merkliste.isEmpty)
            }
        }
    }
}
