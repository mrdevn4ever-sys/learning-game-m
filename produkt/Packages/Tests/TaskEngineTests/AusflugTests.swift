import Foundation
import Testing
@testable import TaskEngine

struct AusflugTests {
    private let t: Int64 = 1_800_000_000

    private func aktion(_ h: Lernreise, _ s: Ausflug.Schritt) -> Lernreise.Aktion {
        .ausflugV1(h.kanton, h.stufe, h.album.revision, s)
    }

    private func setze(_ h: inout Lernreise, _ s: Ausflug.Schritt) throws {
        let a = aktion(h, s)
        let ok = h.anwenden(a, zeit: t)
        try #require(ok, "\(s)")
    }

    private func ablehnen(_ h: inout Lernreise, _ s: Ausflug.Schritt) {
        let vorher = h
        let a = aktion(h, s)
        let ok = h.anwenden(a, zeit: t)
        #expect(!ok && h == vorher, "\(s)")
    }

    private func fertig(_ h: inout Lernreise, _ weg: Ausflug.Weg, tipp: Bool, falsch: Bool) throws {
        try setze(&h, .fahren(weg))
        for _ in 0..<3 {
            let halt = try #require(h.album.offen(h.kanton, h.stufe)?.fahrt?.halt)
            if tipp { try setze(&h, .tipp) }
            try setze(&h, .wählen((halt.aufgabe.richtig + (falsch ? 1 : 0)) % 3))
            try setze(&h, .prüfen)
            try setze(&h, .weiter)
        }
    }

    @Test func alleFahrplaeneMitNachgerechnetenZielenUndZweiFehlerwegen() throws {
        let lösungen = [
            ["3 Kinder", "Hasenwagen", "Rot"], ["3 Möwen", "Der Mond", "Lang"],
            ["3 Plätze", "Gleis 8", "13 Koffer"], ["5 Kinder", "Boje 3", "13 Kinder"],
            ["08:35", "20 Minuten", "09:10"], ["09:20", "25 Minuten", "10:05"],
            ["Fuchs", "10:50", "59 Minuten"], ["Welle", "13:00", "66 Minuten"],
            ["15:23", "15:42", "12 Minuten"], ["14:12", "14:29", "4 Minuten"],
            ["15:55", "5 Minuten", "Blitz um 5 Minuten"], ["15:02", "1 Minute", "Schwan um 3 Minuten"]
        ]
        var fragen = Set<String>()
        for (i, antworten) in lösungen.enumerated() {
            let weg: Ausflug.Weg = i.isMultiple(of: 2) ? .zug : .schiff
            let karten = Fahrplan.karten(weg, klasse: i / 2 + 1)
            try #require(karten.count == 3)
            #expect(karten.last?.ort == "Luzern")
            for (j, k) in karten.enumerated() {
                fragen.insert(k.frage)
                try #require(k.antworten.count == 3 && k.fehler.count == 3 && k.antworten.indices.contains(k.richtig))
                #expect(k.antworten[k.richtig] == antworten[j])
                #expect(Set(k.antworten).count == 3 && Set(k.fehler).count == 3)
                #expect(k.fehler[k.richtig].isEmpty && !k.tipp.isEmpty && !k.erklärung.isEmpty)
            }
        }
        let zug = Fahrplan.karten(.zug, klasse: 2)
        let schiff = Fahrplan.karten(.schiff, klasse: 2)
        #expect(zug[0].fehler[0].contains("Jedes Kind besetzt aber einen der 8 freien Plätze"))
        #expect(zug[1].fehler[2].contains("Zwischen 6 und 10 liegt noch eine gerade Zahl"))
        #expect(schiff[0].fehler[2].contains("Die Gruppe am Steg wird aber kleiner"))
        #expect(schiff[2].fehler[0].contains("Unten winken aber 5 Kinder"))
        #expect(fragen.count == 36)
        #expect(Fahrplan.karten(.zug, klasse: 0).isEmpty)
        #expect(Fahrplan.karten(.schiff, klasse: 7).isEmpty)
    }

    @Test func gleicheOrtswahlInZwoelfProfilenAuchMitTippsUndFehlversuchen() throws {
        for kanton in Reisekanton.allCases {
            for klasse in 1...6 {
                for weg in Ausflug.Weg.allCases {
                    for hilfe in [false, true] {
                        for fehler in [false, true] {
                            var h = Lernreise()
                            h.anwenden(.profil(kanton, klasse), zeit: t)
                            try fertig(&h, weg, tipp: hilfe, falsch: fehler)
                            try setze(&h, .vormerken(weg))
                            let a = try #require(h.album.offen(kanton, klasse))
                            #expect(a.angekommen && a.ortswahl == [.brücke, .see, .turm])
                            #expect(a.buchfahrt?.halte.allSatisfy { $0.hilfe == hilfe && $0.bestätigt } == true)
                            for ort in Ausflug.Ort.allCases {
                                var mitZiel = h
                                try setze(&mitZiel, .ort(ort))
                                try setze(&mitZiel, .eintragen)
                                let s = try #require(mitZiel.album.seiten(kanton, klasse).first)
                                #expect(s.vorgemerkt == weg && s.ort == ort && s.ortswahl.isEmpty)
                                #expect(mitZiel.weiterlernen.isEmpty && mitZiel.verlauf.isEmpty)
                                #expect(mitZiel.bericht().contains(s.seitentitel))
                            }
                        }
                    }
                }
            }
        }
    }

    @Test func alleAntwortenErstNachAbgabeMitPassenderErklaerung() throws {
        for klasse in 1...6 {
            for weg in Ausflug.Weg.allCases {
                var h = Lernreise()
                h.anwenden(.profil(.luzern, klasse), zeit: t)
                try setze(&h, .fahren(weg))
                for k in Fahrplan.karten(weg, klasse: klasse) {
                    for i in 0..<3 {
                        var kopie = h
                        try setze(&kopie, .wählen(i))
                        let vor = try #require(kopie.album.offen(.luzern, klasse)?.fahrt?.halt)
                        #expect(vor.rückmeldung == nil && !vor.lesetext.contains(k.erklärung))
                        #expect(!vor.lesetext.contains(k.tipp))
                        try setze(&kopie, .tipp)
                        try setze(&kopie, .prüfen)
                        let nach = try #require(kopie.album.offen(.luzern, klasse)?.fahrt?.halt)
                        let erwartung = (i == k.richtig ? "Deine Wahl passt." : k.fehler[i]) + " " + k.erklärung
                        #expect(nach.rückmeldung == erwartung && !nach.lesetext.contains(":"))
                        let gehört = nach.lesetext.replacingOccurrences(of: " Uhr ", with: ":")
                        #expect(gehört.contains(k.tipp) && gehört.hasSuffix(erwartung))
                        #expect(kopie.bericht().contains(erwartung))
                        ablehnen(&kopie, .wählen((i + 1) % 3))
                        ablehnen(&kopie, .prüfen)
                    }
                    try setze(&h, .wählen(0))
                    try setze(&h, .prüfen)
                    try setze(&h, .weiter)
                }
            }
        }
    }

    @Test func ersteOderZweiteFahrtBewusstWaehlenOhneHeimlicheUebernahme() throws {
        for erster in Ausflug.Weg.allCases {
            let zweiter: Ausflug.Weg = erster == .zug ? .schiff : .zug
            var h = Lernreise()
            try fertig(&h, erster, tipp: true, falsch: true)
            try setze(&h, .vormerken(erster))
            try setze(&h, .ort(.turm))
            #expect(!h.bericht().contains("Wasserturm"))
            try fertig(&h, zweiter, tipp: false, falsch: false)
            let a = try #require(h.album.offen(.luzern, 1))
            #expect(a.fahrten.count == 2 && a.vorgemerkt == nil && a.ort == nil)
            for weg in [erster, zweiter] {
                var b = h
                try setze(&b, .vormerken(weg))
                try setze(&b, .ort(.see))
                try setze(&b, .eintragen)
                let seite = try #require(b.album.seiten(.luzern, 1).first)
                #expect(seite.seitentitel == "Mit dem " + weg.name + " nach Luzern · Seeufer")
                #expect(seite.buchfahrt?.halte.first?.hilfe == (weg == erster))
                #expect(seite.eintrag == t && b.album.offen(.luzern, 1) == nil)
                ablehnen(&b, .eintragen)
                ablehnen(&b, .ort(.turm))
            }
        }
    }

    @Test func kartenwechselBewahrtZweiAngefangeneWegeUndSperrtFremdeSchritte() throws {
        var h = Lernreise()
        let start = aktion(h, .fahren(.zug))
        let leer = h.bericht()
        for s: Ausflug.Schritt in [.tipp, .prüfen, .ort(.see), .eintragen, .vormerken(.zug)] { ablehnen(&h, s) }
        try setze(&h, .fahren(.zug))
        for s: Ausflug.Schritt in [.fahren(.schiff), .prüfen, .weiter, .wählen(-1), .wählen(3)] { ablehnen(&h, s) }
        try setze(&h, .tipp)
        try setze(&h, .wählen(2))
        let alt = try #require(h.album.offen(.luzern, 1)?.fahrt)
        #expect(h.bericht() == leer)
        try setze(&h, .zurKarte)
        try fertig(&h, .schiff, tipp: false, falsch: false)
        ablehnen(&h, .vormerken(.schiff))
        #expect(h.anwenden(start, zeit: t) == false)
        let n = h.album.revision
        for aktion in [Lernreise.Aktion.ausflugV1(.bern, 1, n, .fahren(.zug)),
                       .ausflugV1(.luzern, 2, n, .fahren(.zug))] {
            #expect(h.anwenden(aktion, zeit: t) == false)
        }
        try setze(&h, .fahren(.zug))
        #expect(h.album.offen(.luzern, 1)?.fahrt == alt)
        try setze(&h, .prüfen)
        try setze(&h, .zurKarte)
        try setze(&h, .fahren(.zug))
        #expect(h.album.offen(.luzern, 1)?.fahrt?.halt?.bestätigt == true)
    }

    @Test func nachSiebenTagenUndNeustartDieselbeSeiteGetrenntVonAnderenProfilen() throws {
        let basis = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: basis) }
        let ort = try Reisespeicher(basis: basis, profileID: "original") { $0.base64EncodedString() }
        let hase = try Reisespeicher(basis: basis, profileID: "hase") { $0.base64EncodedString() }
        var h = Lernreise()
        try fertig(&h, .zug, tipp: true, falsch: true)
        try fertig(&h, .schiff, tipp: false, falsch: false)
        try setze(&h, .vormerken(.zug))
        try setze(&h, .ort(.brücke))
        try setze(&h, .eintragen)
        let original = try #require(h.album.seiten(.luzern, 1).first)
        try setze(&h, .fahren(.schiff))
        try setze(&h, .wählen(1))
        #expect(h.weiterlernen.first?.weg == .ausflug(2))
        let später = t + 7 * 86_400
        try #require(h.anwenden(.profil(.bern, 1), zeit: später) == true)
        #expect(h.weiterlernen.isEmpty && h.album.seiten(.bern, 1).isEmpty)
        let beginn = aktion(h, .fahren(.zug))
        try #require(h.anwenden(beginn, zeit: später) == true)
        #expect(h.weiterlernen.first?.weg == .ausflug(3))
        try #require(h.anwenden(.profil(.luzern, 2), zeit: später) == true)
        #expect(h.weiterlernen.isEmpty && h.album.seiten(.luzern, 2).isEmpty)
        try #require(h.anwenden(.profil(.luzern, 1), zeit: später) == true)
        var neu = Lernreise()
        for s in h.schritte {
            let alt = neu
            try #require(neu.anwenden(s.aktion, zeit: s.zeit) == true)
            try ort.speichern(neu, nach: alt)
            #expect(try ort.laden() == neu)
        }
        let wieder = try ort.laden()
        #expect(wieder.album.seiten(.luzern, 1) == [original])
        #expect(wieder.weiterlernen.map(\.weg) == [.ausflug(2)])
        #expect(wieder.album.offen(.luzern, 1)?.fahrt?.halt?.wahl == 1)
        #expect(wieder.album.offen(.bern, 1)?.fahrt?.halt?.wahl == nil)
        #expect(try hase.laden() == Lernreise())
        try ort.löschen(wieder)
        #expect(try ort.laden() == Lernreise())
    }

    @Test func offeneKarteUndPlaettchenBleibenUngestoert() throws {
        var h = Lernreise()
        try #require(h.anwenden(.klassenmathe, zeit: t) == true)
        ablehnen(&h, .fahren(.schiff))
        try #require(h.anwenden(.beenden, zeit: t) == true)
        try #require(h.anwenden(.legewegV1(.öffnen(.start)), zeit: t) == true)
        ablehnen(&h, .fahren(.zug))
        try #require(h.anwenden(.legewegV1(.schliessen), zeit: t) == true)
        try setze(&h, .fahren(.zug))
        let vorher = h.album
        try #require(h.anwenden(.fortsetzen(1), zeit: t) == true)
        ablehnen(&h, .tipp)
        #expect(h.album == vorher)
    }
}
