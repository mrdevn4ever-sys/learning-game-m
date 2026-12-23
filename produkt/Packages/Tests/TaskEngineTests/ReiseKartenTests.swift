import Foundation
import TaskEngine
import Testing

struct ReiseKartenTests {
    @Test func jedeStufeHatEigeneAuftraege() {
        let karten = ReiseKarten.alle
        #expect(karten.count >= 168)
        #expect(Set(karten.map(\.id)).count == karten.count)
        #expect(Set(karten.map(\.frage)).count == karten.count)
        for karte in karten {
            #expect(karte.fach != .mathematik)
            #expect((1...6).contains(karte.stufe))
            #expect(karte.id.hasPrefix("\(karte.fach.rawValue)-\(karte.stufe)-"))
            #expect(karte.id.hasSuffix("-v1"))
        }
        for fach in Reisefach.allCases where fach != .mathematik {
            let beginn = fach == .englisch || fach == .franzoesisch ? 3 : 1
            for stufe in 1...6 {
                let passende = karten.filter { $0.fach == fach && $0.stufe == stufe }
                if stufe < beginn {
                    #expect(passende.isEmpty)
                } else {
                    #expect(passende.count >= 3)
                }
            }
        }
    }

    @Test func dreiVerschiedeneAntwortenMitTippUndErklaerung() throws {
        for karte in ReiseKarten.alle {
            #expect(karte.antworten.count == 3)
            try #require(karte.antworten.indices.contains(karte.richtig))
            let texte = [karte.frage, karte.tipp, karte.grund] + karte.antworten
            for text in texte {
                #expect(!text.isEmpty)
                #expect(text == text.trimmingCharacters(in: .whitespacesAndNewlines))
            }
            #expect(Set(texte.map { $0.lowercased() }).count == texte.count)
            let ziel = karte.antworten[karte.richtig].lowercased()
            #expect(!karte.tipp.lowercased().contains(ziel))
        }
    }

    @Test func fachlicheBeispieleSichernDieAntwortzuordnung() throws {
        let beispiele = [
            "deutsch-1-reim-v1": "Schnee",
            "deutsch-6-indirekt-v1": "Rennen ist nicht nötig.",
            "englisch-5-uhr-v1": "16.30 Uhr",
            "englisch-6-ausnahme-v1": "Am Dienstag",
            "franzoesisch-5-einladung-v1": "Samstag um 15 Uhr",
            "franzoesisch-6-verneinung-v1": "Das Schiff fährt heute nicht ab.",
            "nmg-5-versuch-v1": "Das Gewicht allein reicht nicht.",
            "informatik-3-schleife-v1": "Schritt, Drehung, Schritt, Drehung",
            "informatik-5-testfall-v1": "3",
            "musik-6-aufnahme-v1": "Ob du das Stück selbst gespielt hast",
            "gestalten-4-kriterium-v1": "Zwei Kreise und ein Quadrat",
            "technik-4-schnitt-v1": "22 cm",
            "sport-6-plan-v1": "Die vorgesehene Reihenfolge",
            "bne-5-vergleich-v1": "Die mit 20 Kindern"
        ]
        for (id, erwartung) in beispiele {
            let karte = try #require(ReiseKarten.alle.first { $0.id == id })
            try #require(karte.antworten.indices.contains(karte.richtig))
            #expect(karte.antworten[karte.richtig] == erwartung)
        }
    }

    @Test func jedeKarteKommtMitDerselbenLoesungZurWiederholung() throws {
        var erreicht = Set<String>()
        for kanton in Reisekanton.allCases {
            for stufe in 1...6 {
                for fach in kanton.fächer(stufe: stufe) where fach != .mathematik {
                    var reise = Lernreise()
                    reise.anwenden(.profil(kanton, stufe))
                    reise.anwenden(.starten(fach))
                    for _ in 0..<3 {
                        let karte = try #require(reise.runde?.karte)
                        reise.anwenden(.tipp)
                        reise.anwenden(.wählen(karte.richtig))
                        reise.anwenden(.prüfen)
                        reise.anwenden(.weiter)
                    }
                    let ersteRunde = reise.verlauf.map(\.karte)
                    reise.anwenden(.beenden)
                    reise.anwenden(.wiederholen)
                    #expect(reise.runde?.wiederholung == true)
                    for vorher in ersteRunde {
                        let karte = try #require(reise.runde?.karte)
                        erreicht.insert(karte.id)
                        let vorlage = try #require(ReiseKarten.alle.first { $0.id == karte.id })
                        #expect(karte.id == vorher.id)
                        #expect(karte.fach == fach)
                        #expect(karte.stufe == stufe)
                        #expect(karte.frage == vorlage.frage)
                        #expect(karte.tipp == vorlage.tipp)
                        #expect(karte.grund == vorlage.grund)
                        #expect(Set(karte.antworten) == Set(vorlage.antworten))
                        try #require(vorlage.antworten.indices.contains(vorlage.richtig))
                        let erwartet = vorlage.antworten[vorlage.richtig]
                        let index = try #require(karte.antworten.firstIndex(of: erwartet))
                        reise.anwenden(.wählen(index))
                        reise.anwenden(.prüfen)
                        #expect(reise.runde?.abgabe?.passt == true)
                        #expect(reise.runde?.abgabe?.mitTipp == false)
                        reise.anwenden(.weiter)
                    }
                    #expect(reise.runde?.fertig == true)
                    #expect(reise.merkliste.isEmpty)
                }
            }
        }
        #expect(erreicht == Set(ReiseKarten.alle.map(\.id)))
    }
}
