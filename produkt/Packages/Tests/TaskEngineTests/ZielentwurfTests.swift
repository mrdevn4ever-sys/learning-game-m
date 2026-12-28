import Foundation
import Testing
@testable import TaskEngine

struct ZielentwurfTests {
    private let ziel = "ma-1-doppelt"

    @Test func nurUnveraendertUebernommeneWerteZaehlenAlsSchreibblatt() throws {
        let frage = try #require(Zielweg.finden(ziel)?.fall(.üben))
        let zusatz = try #require(Zielprobe.aufgabe(ziel, .schritt))
        var e = Zielentwurf()
        #expect(e.vergleichen(frage) == nil)
        e.blatt = "006"
        #expect(e.vergleichen(frage) == .schreibblattV1(.ziel))
        e.text = "006"
        #expect(e.vergleichen(zusatz) == .schreibblattV1(.ziel))
        e.text = "−14"
        #expect(e.vergleichen(frage) == .tastatur(.andererWert))
        e.text = "006"
        #expect(e.vergleichen(frage) == .tastatur(.ziel))
        e.blatt = "006"
        #expect(e.vergleichen(frage) == .schreibblattV1(.ziel))
        e.blatt = "−6"
        #expect(e.vergleichen(zusatz) == .schreibblattV1(.andererWert))
        for offen in ["", " ", "-6", "+6", "6’000", "−", " sechs ", "06.0", "6 ", "６", "0000000000000006"] {
            e.blatt = offen
            #expect(e.vergleichen(frage) == nil)
            #expect(e.vergleichen(zusatz) == nil)
        }
    }

    @Test func nurGanzzahligeFragenErlaubenSchreibblattAufBeidenEbenen() throws {
        var zahlen = 0, zusätze = 0, alle = 0
        var e = Zielentwurf()
        e.blatt = "93087"
        for kanton in Reisekanton.allCases {
            for klasse in 1...6 {
                var leer = Lernreise()
                _ = leer.anwenden(.profil(kanton, klasse), zeit: 1)
                for weg in Zielweg.angebot(kanton, klasse) {
                    alle += 1
                    for teil in Zielweg.Teil.allCases {
                        var h = leer
                        let id = h.zieljournal.nächste(weg.id, teil)
                        let frage = weg.fall(teil)
                        try #require(h.anwenden(.zielwegV1(id, .beginnen), zeit: 2) == true)
                        let vorher = h
                        let wert = e.vergleichen(frage)
                        #expect((wert != nil) == frage.ganzeZahlen)
                        let ok = h.anwenden(.zielwegV1(id, .abgeben(wert ?? .schreibblattV1(.ziel))), zeit: 3)
                        #expect(ok == frage.ganzeZahlen)
                        if frage.ganzeZahlen {
                            zahlen += 1
                            let b = try #require(h.zieljournal.beobachtung(id))
                            #expect(b.eingabe == wert && !b.versuch.hilfe)
                            #expect(b.hilfetext.contains("Schreibblatt"))
                        } else { #expect(h == vorher) }
                    }
                    var h = leer
                    let id = h.zieljournal.nächste(weg.id, .üben)
                    try #require(h.anwenden(.zielwegV1(id, .beginnen), zeit: 2) == true)
                    try #require(h.anwenden(.zielwegV1(id, .abgeben(.tastatur(.alternative))), zeit: 3) == true)
                    for art in Zielprobe.Art.allCases {
                        var probe = h
                        let frage = try #require(Zielprobe.aufgabe(weg.id, art))
                        try #require(probe.anwenden(.zielwegV1(id, .probeV1(.öffnen(art))), zeit: 4) == true)
                        let vorher = probe
                        let wert = e.vergleichen(frage)
                        #expect((wert != nil) == frage.ganzeZahlen)
                        let antwort = Zielprobe.Schritt.antwort(art, wert ?? .schreibblattV1(.ziel))
                        let ok = probe.anwenden(.zielwegV1(id, .probeV1(antwort)), zeit: 5)
                        #expect(ok == frage.ganzeZahlen)
                        if frage.ganzeZahlen {
                            zusätze += 1
                            let b = try #require(probe.zieljournal.probe(id)?.blätter.last)
                            #expect(b.eingabe == wert && !b.hilfe)
                            #expect(b.hilfetext.contains("Schreibblatt"))
                        } else { #expect(probe == vorher) }
                    }
                }
            }
        }
        #expect(alle == 285 && zahlen == 160 && zusätze == 189)
    }

    @Test func wechselUndSpeicherungOhneZahlenOderZeichnungen() throws {
        let basis = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: basis) }
        let ort = try Reisespeicher(basis: basis, profileID: "hase") { $0.base64EncodedString() }
        var h = Lernreise()
        let id = h.zieljournal.nächste(ziel, .üben)
        var e = Zielentwurf()
        e.blatt = "953817604"
        let frage = try #require(Zielweg.finden(ziel)?.fall(.üben))
        let wert = try #require(e.vergleichen(frage))
        let s: [Zielweg.Schritt] = [.beginnen, .auswahl, .tastaturV1, .abgeben(wert),
            .probeV1(.öffnen(.schritt)), .probeV1(.auswahl(.schritt)), .probeV1(.tastatur(.schritt)),
            .probeV1(.antwort(.schritt, .schreibblattV1(.ziel)))]
        for (i, schritt) in s.enumerated() {
            let alt = h
            try #require(h.anwenden(.zielwegV1(id, schritt), zeit: Int64(i + 20)) == true)
            try ort.speichern(h, nach: alt)
            let neu = try ort.laden()
            #expect(neu == h)
            h = neu
            if i == 1 || i == 5 {
                let verboten = i == 1 ? s[3] : s[7]
                #expect(h.anwenden(.zielwegV1(id, verboten), zeit: Int64(i + 20)) == false)
                #expect(neu == h)
            }
        }
        let z = try #require(h.zielübersicht(kanton: .luzern, klasse: 1).first { $0.id == ziel })
        #expect(z.eingetippt == nil && z.letzte?.versuch.hilfe == true)
        #expect(z.letzte?.eingabe == wert && z.letzte?.passt == false)
        #expect(z.einträge.contains { $0.hilfen.contains("Schreibblatt") })
        #expect(h.zieljournal.probe(id)?.blätter.last?.hilfe == true)
        let bericht = h.bericht()
        let journal = String(decoding: try JSONEncoder().encode(h.schritte), as: UTF8.self)
        #expect(!bericht.contains(e.text) && !journal.contains(e.text))
        #expect(bericht.contains("Schreibblatt") && !bericht.contains("Tastatureingabe"))
        #expect(journal.contains("schreibblattV1"))
    }
}
