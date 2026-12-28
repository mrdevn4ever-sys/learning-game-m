import Foundation
import Testing
@testable import TaskEngine

struct KartenstimmeTests {
    private func alle() -> [String: Reisekarte] {
        var karten = ReiseKarten.alle + ReiseKarten.aktuell + ReiseVertiefung.alle + ReiseVertiefung.aktuell
        for ort in Reisekanton.allCases {
            for stufe in 1...6 {
                for fach in ort.fächer(stufe: stufe) {
                    if let p = Lernpfad(fach: fach, stufe: stufe, kanton: ort) {
                        for a in p.abschnitte { karten += Modulfrage.familie(a.id).map(\.karte) }
                    }
                }
            }
        }
        return Dictionary(karten.map { ($0.id, $0) }, uniquingKeysWith: { a, _ in a })
    }

    @Test func alleSprachkartenUndUebrigenFestenKartenBleibenAnDenWortlautGebunden() throws {
        let karten = alle()
        #expect(karten.count == 755)
        let sprache: Set<Reisefach> = [.deutsch, .englisch, .franzoesisch]
        var geteilt = [Reisefach: Int]()
        let ids = karten.values.filter { sprache.contains($0.fach) }.map(\.id)
        #expect(Set(ids) == Set(Kartenstimme.fassungen.keys))
        #expect(ids.count == 132)
        for k in karten.values {
            let felder = k.lesefelder(tipp: false)
            #expect(felder.first?.id == .auftrag && felder.first?.sprache == .deutsch)
            #expect(felder.allSatisfy { !$0.text.isEmpty && !$0.gesprochen.isEmpty })
            #expect(Set(felder.map(\.id)).count == felder.count)
            #expect(!felder.contains { $0.id == .tipp })
            if let text = felder.first(where: { $0.id == .lesetext }) {
                geteilt[k.fach, default: 0] += 1
                #expect(text.sprache == k.fach)
                #expect(felder.first?.text.contains(text.text) == false)
            }
            let fremd = k.fach == .englisch || k.fach == .franzoesisch
            #expect(felder.contains { $0.id == .ganzeKarte } == !fremd)
            #expect(k.lesefelder(tipp: true).contains { $0.id == .tipp } == !fremd)
            for (idx, teil) in [Kartenstimme.Teil.erste, .zweite, .dritte].enumerated() {
                let feld = try #require(felder.first { $0.id == teil })
                let zeichen = feld.text.replacingOccurrences(of: " Komma", with: ",")
                #expect(zeichen == k.sprechtext(k.antworten[idx]))
                if fremd {
                    let auchFremd = !felder.contains { $0.id == .lesetext }
                        || ["modul-v1-B-englisch-4-zahl-v1", "modul-v1-B-englisch-5-days-zusatz"].contains(k.id)
                    #expect(feld.sprache == (auchFremd ? k.fach : .deutsch))
                } else { #expect(feld.sprache == .deutsch) }
            }
        }
        #expect(geteilt == [.deutsch: 48, .englisch: 30, .franzoesisch: 33])
    }

    @Test func auftragNenntDieLernwoerterNichtUndStimmenBleibenGetrennt() throws {
        let liste = alle()
        func feld(_ id: String, _ teil: Kartenstimme.Teil) throws -> Kartenstimme.Feld {
            let k = try #require(liste[id])
            return try #require(k.lesefelder(tipp: false).first { $0.id == teil })
        }
        #expect(try feld("deutsch-1-spur-v1", .auftrag).gesprochen == "Wer malt?")
        #expect(try feld("deutsch-1-spur-v1", .lesetext).gesprochen == "Mia malt. Ueli singt.")
        for (id, wort) in [("deutsch-1-reim-v1", "See"), ("modul-v1-B-deutsch-4-zeit-v1", "Pfad"),
                           ("modul-v1-C-deutsch-4-zeit-v1", "Bogen"), ("englisch-3-farbe-v1", "red"),
                           ("franzoesisch-5-menge-v1", "seize")] {
            #expect(try feld(id, .auftrag).gesprochen.contains(wort) == false)
            #expect(try feld(id, .lesetext).gesprochen.contains(wort))
        }
        for id in ["deutsch-5-komma-v1", "modul-v1-B-deutsch-5-bezug-v1"] {
            let optionen = try [Kartenstimme.Teil.erste, .zweite, .dritte].map { try feld(id, $0).gesprochen }
            #expect(optionen.allSatisfy { $0.contains(" Komma ") })
            #expect(Set(optionen).count == 3)
        }
        #expect(try feld("deutsch-2-mehrzahl-v1", .ganzeKarte).gesprochen.contains("Lücke"))
        #expect(try feld("englisch-5-uhr-v1", .zweite).gesprochen == "16 Uhr 30")
        #expect(try feld("franzoesisch-5-menge-v1", .lesetext).sprache == .franzoesisch)
        #expect(try feld("englisch-3-gruss-v1", .dritte).sprache == .englisch)
        let falsch = Reisekarte(id: "deutsch-1-spur-v1", fach: .deutsch, stufe: 1, frage: "Ein fremder Text",
                               antworten: ["A", "B", "C"], richtig: 0, tipp: "Tipp", grund: "Grund")
        #expect(falsch.lesefelder(tipp: false).isEmpty)
    }

    @Test func vertauschtePlaetzeVorgelesenOhneAntwortOderTippZuSetzen() throws {
        var h = Lernreise()
        try #require(h.anwenden(.fachrunde(.deutsch), zeit: 1) == true)
        let k = try #require(h.runde?.karte)
        for (i, teil) in [Kartenstimme.Teil.erste, .zweite, .dritte].enumerated() {
            let feld = try #require(k.lesefelder(tipp: false).first { $0.id == teil })
            #expect(feld.text == k.antworten[i])
            let b = try #require(h.runde?.bezug(teil))
            try #require(h.anwenden(.kartentonV1(b, .anfragen), zeit: 2) == true)
            try #require(h.anwenden(.kartentonV1(b, .rückmeldung(gestartet: true)), zeit: 3) == true)
        }
        #expect(h.runde?.wahl == nil && h.runde?.tipp == false && h.runde?.ton == true)
        #expect(h.runde?.bezug(.tipp) == nil && h.verlauf.isEmpty)
        #expect(!h.bericht().contains("Wiedergabe gestartet"))
        try #require(h.anwenden(.tipp, zeit: 4) == true)
        #expect(h.runde?.bezug(.tipp) != nil)
        try #require(h.anwenden(.wählen(k.richtig), zeit: 5) == true)
        try #require(h.anwenden(.prüfen, zeit: 6) == true)
        #expect(h.runde?.bezug(.auftrag) == nil)
        #expect(h.verlauf.first?.kartenstimme.einträge.count == 3)
        #expect(h.bericht().contains("Erste Antwort · Wiedergabe gestartet"))
        #expect(h.bericht().contains("Ob zugehört oder selbst gelesen wurde, bleibt offen."))
        try #require(h.anwenden(.weiter, zeit: 7) == true)
        #expect(h.runde?.kartenstimme.einträge.isEmpty == true && h.runde?.ton == false)
    }

    @Test func nurPassendeRueckmeldungZaehltAuchBeiSchnellemWechsel() throws {
        var h = Lernreise()
        try #require(h.anwenden(.fachrunde(.deutsch), zeit: 1) == true)
        let a = try #require(h.runde?.bezug(.auftrag))
        func verweigert(_ b: Kartenstimme.Bezug, _ s: Kartenstimme.Schritt) {
            let alt = h
            #expect(h.anwenden(.kartentonV1(b, s), zeit: 2) == false)
            #expect(h == alt)
        }
        let ja = Kartenstimme.Schritt.rückmeldung(gestartet: true)
        verweigert(a, ja)
        verweigert(.init(runde: 7, karte: a.karte, nummer: 1, teil: .auftrag), .anfragen)
        verweigert(.init(runde: 1, karte: "fremd", nummer: 1, teil: .auftrag), .anfragen)
        verweigert(.init(runde: 1, karte: a.karte, nummer: 1, teil: .tipp), .anfragen)
        try #require(h.anwenden(.kartentonV1(a, .anfragen), zeit: 2) == true)
        verweigert(a, .anfragen)
        let b = try #require(h.runde?.bezug(.lesetext))
        try #require(h.anwenden(.kartentonV1(b, .anfragen), zeit: 3) == true)
        verweigert(a, ja)
        try #require(h.anwenden(.kartentonV1(b, .rückmeldung(gestartet: false)), zeit: 4) == true)
        verweigert(b, ja)
        let c = try #require(h.runde?.bezug(.lesetext))
        try #require(h.anwenden(.kartentonV1(c, .anfragen), zeit: 5) == true)
        try #require(h.anwenden(.beenden, zeit: 6) == true)
        try #require(h.anwenden(.fortsetzen(1), zeit: 7) == true)
        verweigert(c, ja)
        let d = try #require(h.runde?.bezug(.lesetext))
        try #require(h.anwenden(.kartentonV1(d, .anfragen), zeit: 8) == true)
        try #require(h.anwenden(.kartentonV1(d, ja), zeit: 9) == true)
        for aktion: Lernreise.Aktion in [.wählen(1), .prüfen] {
            try #require(h.anwenden(aktion, zeit: 10) == true)
        }
        verweigert(d, ja)
        let stand = try #require(h.verlauf.first?.kartenstimme)
        #expect(stand.einträge.map(\.gestartet) == [nil, false, nil, true])
        #expect(stand.bericht.contains("Start fehlgeschlagen") && stand.bericht.contains("Anfrage ohne bestätigten Start"))
        try #require(h.anwenden(.weiter, zeit: 11) == true)
        verweigert(d, ja)
    }

    @Test func nachNeustartUndBeiAltemVorlesewunschKeineErfundeneBestaetigung() throws {
        let ordner = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: ordner) }
        let datei = try Reisespeicher(basis: ordner, profileID: "vogel") { $0.base64EncodedString() }
        var h = try datei.laden()
        func sichern(_ aktion: Lernreise.Aktion) throws {
            let alt = h
            try #require(h.anwenden(aktion, zeit: 25) == true)
            try datei.speichern(h, nach: alt)
            let wieder = try datei.laden()
            #expect(wieder == h)
            h = wieder
        }
        let id = "modul-v1-C-deutsch-1-laute-zusatz"
        try sichern(.modultestV1(.deutsch, [id]))
        try sichern(.vorlesen)
        let b = try #require(h.runde?.bezug(.auftrag))
        try sichern(.kartentonV1(b, .anfragen))
        for aktion: Lernreise.Aktion in [.wählen(0), .prüfen, .weiter, .beenden] { try sichern(aktion) }
        #expect(h.bericht().contains("Frühere Anfrage ohne Angabe des Abschnitts."))
        #expect(h.bericht().contains("Auftrag · Anfrage ohne bestätigten Start"))
        #expect(!h.bericht().contains("Wiedergabe gestartet"))
        let daten = try JSONEncoder().encode(h.schritte)
        #expect(String(decoding: daten, as: UTF8.self).contains("Reim") == false)
        try sichern(.modultestV1(.deutsch, [id]))
        let c = try #require(h.runde?.bezug(.lesetext))
        try sichern(.kartentonV1(c, .anfragen))
        try sichern(.kartentonV1(c, .rückmeldung(gestartet: true)))
        try sichern(.modulAuslassenV1)
        try sichern(.beenden)
        #expect(h.verlauf.count == 1 && !h.bericht().contains("Wiedergabe gestartet"))
    }

    @Test func wahlUnterbrichtNurBeiAngenommenerAenderungDenKartenton() throws {
        for vorher in 0..<3 {
            for nachher in -1...3 {
                var h = Lernreise()
                try #require(h.anwenden(.fachrunde(.deutsch), zeit: 1) == true)
                try #require(h.anwenden(.wählen(vorher), zeit: 2) == true)
                let b = try #require(h.runde?.bezug(.erste))
                var ton = Kartenstimme.Wiedergabe()
                ton.vormerken(b)
                #expect(!ton.erlaubt(b, in: h))
                try #require(h.anwenden(.kartentonV1(b, .anfragen), zeit: 3) == true)
                #expect(ton.erlaubt(b, in: h))

                let gültig = (0..<3).contains(nachher) && nachher != vorher
                let gewählt = h.anwenden(.wählen(nachher), zeit: 4)
                #expect(gewählt == gültig)
                #expect(ton.erlaubt(b, in: h) == !gültig)
                for start in [true, false] {
                    var probe = h
                    let antwort = probe.anwenden(.kartentonV1(b, .rückmeldung(gestartet: start)), zeit: 5)
                    #expect(antwort == !gültig)
                    #expect(!ton.erlaubt(b, in: probe))
                    if gültig {
                        #expect(probe == h)
                        #expect(probe.runde?.kartenstimme.einträge.last?.gestartet == nil)
                    }
                }
                #expect(h.verlauf.isEmpty)
            }
        }
    }

    @Test func unterbruchBeimSichernStartetKeineAlteStimme() throws {
        var h = Lernreise()
        try #require(h.anwenden(.fachrunde(.deutsch), zeit: 1) == true)
        let b = try #require(h.runde?.bezug(.auftrag))
        var ton = Kartenstimme.Wiedergabe()
        ton.vormerken(b)
        var gesichert = h
        try #require(gesichert.anwenden(.kartentonV1(b, .anfragen), zeit: 2) == true)
        #expect(ton.erlaubt(b, in: gesichert))
        ton.stoppen()
        h = gesichert
        #expect(!ton.erlaubt(b, in: h))
        #expect(!Kartenstimme.Wiedergabe().erlaubt(b, in: h))
        let neu = try #require(h.runde?.bezug(.auftrag))
        ton.vormerken(neu)
        #expect(!ton.erlaubt(neu, in: h))
        try #require(h.anwenden(.kartentonV1(neu, .anfragen), zeit: 3) == true)
        #expect(!ton.erlaubt(b, in: h))
        #expect(ton.erlaubt(neu, in: h))
        try #require(h.anwenden(.beenden, zeit: 4) == true)
        #expect(!ton.erlaubt(neu, in: h))
        try #require(h.anwenden(.fortsetzen(1), zeit: 5) == true)
        #expect(!ton.erlaubt(neu, in: h))
        #expect(h.runde?.kartenstimme.einträge.map(\.gestartet) == [nil, nil])
    }
}
