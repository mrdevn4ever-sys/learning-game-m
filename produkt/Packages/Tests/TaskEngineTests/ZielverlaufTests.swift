import Foundation
import Testing
@testable import TaskEngine

struct ZielverlaufTests {
    private let z = "mathematik-1-paare-zusatz"
    private let tag: Int64 = 86_400

    private func zeile(_ h: Lernreise, _ ort: Reisekanton = .luzern) throws -> Zielblick {
        try #require(h.zielübersicht(kanton: ort, klasse: 1).first { $0.id == z })
    }

    private func modul(_ h: inout Lernreise, passend: Bool) throws {
        let m = try #require(Modulfrage.paar(z).first)
        try #require(h.anwenden(.modultestV1(.mathematik, [m.id]), zeit: 10) == true)
        let k = try #require(h.runde?.karte)
        let i = passend ? k.richtig : (k.richtig + 1) % k.antworten.count
        try #require(h.anwenden(.wählen(i), zeit: 10) == true)
        try #require(h.anwenden(.prüfen, zeit: 10) == true)
        try #require(h.anwenden(.beenden, zeit: 10) == true)
    }

    private func schritt(_ h: inout Lernreise, _ teil: Zielweg.Teil,
                         _ zeit: Int64, tipp: Bool = false, passt: Bool = true) throws -> Zielkennung {
        let nr = h.zieljournal.nächste(z, teil)
        try #require(h.anwenden(.zielwegV1(nr, .beginnen), zeit: zeit) == true)
        if tipp { try #require(h.anwenden(.zielwegV1(nr, .tipp), zeit: zeit) == true) }
        let v: Zielweg.Fall.Vergleich = passt ? .ziel : .alternative
        try #require(h.anwenden(.zielwegV1(nr, .abgeben(.tastatur(v))), zeit: zeit) == true)
        return nr
    }

    @Test func zusatzfragenImRueckblickJeTeilNachKantonswechsel() throws {
        let basis = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: basis) }
        let speicher = try Reisespeicher(basis: basis, profileID: "hase") { $0.base64EncodedString() }
        var h = Lernreise()
        func weiter(_ aktion: Lernreise.Aktion, _ zeit: Int64) throws {
            let alt = h
            try #require(h.anwenden(aktion, zeit: zeit) == true)
            try speicher.speichern(h, nach: alt)
        }
        func setzen(_ id: Zielkennung, _ s: Zielweg.Schritt, _ zeit: Int64) throws {
            let aktion: Lernreise.Aktion = h.kanton == .luzern ? .zielwegV1(id, s) : .zielwegV2(id, s)
            try weiter(aktion, zeit)
        }
        func angaben(_ ort: Reisekanton) -> [Zielprobe.Angabe] {
            ort == .luzern ? [.unsicher, .eingabe, .auftrag, .schritt] : [.schritt, .auftrag, .eingabe, .unsicher]
        }
        for ort in Reisekanton.allCases {
            if h.kanton != ort { try weiter(.profil(ort, 1), 100) }
            var ids = [Zielkennung]()
            for teil in Zielweg.Teil.allCases {
                let id = h.zieljournal.nächste(z, teil)
                try setzen(id, .beginnen, 110)
                try setzen(id, .abgeben(.tastatur(.ziel)), 120)
                ids.append(id)
            }
            // Die jüngste Angabe gilt dem Einstieg, trotz zurückgestellter Uhr.
            for i in ids.indices.reversed() {
                let id = ids[i]
                let zeit = Int64(200 + i)
                try setzen(id, .probeV1(.einschätzen(angaben(ort)[i])), zeit)
                try setzen(id, .probeV1(.öffnen(.auftrag)), zeit)
                try setzen(id, .probeV1(.auswahl(.auftrag)), zeit)
                let blatt = try #require(h.zieljournal.probe(id)?.offen)
                let wert: Zielweg.Fall.Vergleich = ort == .luzern ? .ziel : .alternative
                let index = try #require(blatt.optionen.firstIndex { blatt.aufgabe.vergleichen($0) == wert })
                let folge: [Zielprobe.Schritt] = [
                    .antwort(.auftrag, .auswahl(index)),
                    .öffnen(.schritt), .vorlesen(.schritt), .auslassen(.schritt),
                    .öffnen(.wechsel), .tipp(.wechsel), .auswahl(.wechsel)
                ]
                for s in folge { try setzen(id, .probeV1(s), zeit) }
            }
        }
        let neu = try Reisespeicher(basis: basis, profileID: "hase") { $0.base64EncodedString() }.laden()
        try #require(neu == h)
        let bericht = try #require(neu.bericht(teile: [.wege]))
        var teile = 0, fragen = 0, eltern = 0, ersetzt = 0
        for ort in Reisekanton.allCases {
            let blick = try zeile(neu, ort)
            try #require(blick.teile.count == 4 && blick.einträge.count == 4)
            #expect(blick.letzte?.id.teil == .wiederholen && blick.zusatz?.id == blick.letzte?.id)
            #expect(blick.eigeneAngabe?.id.teil == .einstieg && blick.einschätzung == angaben(ort).first)
            #expect(blick.zusatz?.angabe == angaben(ort).last)
            eltern += 1
            for (i, b) in blick.teile.enumerated() {
                let e = blick.einträge[i]
                let probe = try #require(neu.zieljournal.probe(b.id))
                let wert = ort == .luzern ? "Wahl passte." : "Wahl passte noch nicht."
                let sichtbar = [
                    "Hauptaufgabe · " + b.hilfetext,
                    "Eigene Angabe · " + angaben(ort)[i].text,
                    "Zusatzfrage «Was ist gefragt?» " + wert,
                    "Zusatzfrage «Einen Schritt prüfen» Ohne Antwort ausgelassen. Vorlesen angefragt.",
                    "Zusatzfrage «Eine neue Situation lösen» Noch offen. Tipp geöffnet. Antwortmöglichkeiten geöffnet."
                ]
                #expect(e.id == b.id.teil.rawValue && e.hilfen == sichtbar.joined(separator: "\n"))
                #expect(e.ergebnis == b.ergebnis && b.passt && e.zeit == 120)
                #expect(e.grenze.contains("Abgabe der Hauptaufgabe"))
                #expect(bericht.contains(probe.bericht) && probe.kanton == ort)
                teile += 1
                for blatt in probe.blätter {
                    #expect(!e.hilfen.contains(blatt.aufgabe.frage))
                    #expect(!e.hilfen.contains(blatt.aufgabe.tipp))
                    #expect(!e.hilfen.contains(blatt.aufgabe.grund))
                    for text in blatt.optionen { #expect(!e.hilfen.contains(text)) }
                    fragen += 1
                }
            }
            // Nur eine bestätigte neue Hauptantwort ersetzt den letzten Eintrag.
            var kopie = neu
            if kopie.kanton != ort { try #require(kopie.anwenden(.profil(ort, 1), zeit: 300) == true) }
            let alt = try #require(blick.teile.first?.id)
            try #require(kopie.anwenden(.zielwegV2(alt, .probeV1(.auslassen(.wechsel))), zeit: 301) == true)
            let davor = try zeile(kopie, ort).einträge
            let id = kopie.zieljournal.nächste(z, .einstieg)
            try #require(kopie.anwenden(.zielwegV2(id, .beginnen), zeit: 302) == true)
            #expect(try zeile(kopie, ort).einträge == davor)
            try #require(kopie.anwenden(.zielwegV2(id, .abgeben(.tastatur(.ziel))), zeit: 303) == true)
            let danach = try zeile(kopie, ort).einträge
            #expect(danach.first?.hilfen.contains("Zusatzfrage") == false)
            #expect(danach.first?.hilfen.contains("Eigene Angabe") == false)
            #expect(danach.dropFirst() == davor.dropFirst())
            ersetzt += 1
        }
        #expect(teile == 8 && fragen == 24 && eltern == 2 && ersetzt == 2)
        print("ZIELZUSATZ-V1", teile, fragen, eltern, ersetzt)
    }

    @Test func vierTeileAllerAbschnitteInBeidenProfilen() throws {
        var anzahl = 0
        for k in Reisekanton.allCases {
            for stufe in 1...6 {
                var h = Lernreise()
                if stufe != h.stufe || k != h.kanton {
                    try #require(h.anwenden(.profil(k, stufe), zeit: 1) == true)
                }
                let wege = Tagesweg.angebot(k, klasse: stufe)
                for w in wege {
                    for teil in Zielweg.Teil.allCases {
                        let id = h.zieljournal.nächste(w.id, teil)
                        let wert: Zielweg.Fall.Vergleich = teil == .wiederholen ? .alternative : .ziel
                        for s: Zielweg.Schritt in [.beginnen, .abgeben(.tastatur(wert))] {
                            try #require(h.anwenden(.zielwegV1(id, s), zeit: 10) == true)
                        }
                    }
                    anzahl += 1
                }
                let alt = h
                let liste = h.zielübersicht(kanton: k, klasse: stufe)
                #expect(liste.count == wege.count)
                for blick in liste {
                    let e = blick.einträge
                    #expect(blick.aufgaben == 4 && blick.hatVerlauf)
                    #expect(e.map(\.id) == Zielweg.Teil.allCases.map(\.rawValue))
                    #expect(e.map(\.frage) == Zielweg.Teil.allCases.map { blick.ziel.fall($0).frage })
                    #expect(e.last?.ergebnis == blick.letzte?.ergebnis && blick.letzte?.passt == false)
                    #expect(blick.tagesangabe == nil && blick.kurz == nil && blick.station == nil)
                }
                let ideen = h.tagesideen(wege, jetzt: 20)
                #expect(ideen.count == wege.count)
                #expect(ideen.allSatisfy { $0.anlass == .übung && $0.art == .einstieg && $0.grund.contains("Noch einmal anders") })
                #expect(h == alt)
            }
        }
        #expect(anzahl == 285)
    }

    @Test func modultestVorschlagVerwendetAngefragtenKantonVorDerDoppelpruefung() throws {
        var h = Lernreise()
        let wege = try [#require(Zielweg.finden(z))]
        try modul(&h, passend: false)
        try #require(h.anwenden(.profil(.bern, 1), zeit: 15) == true)
        func rat(_ ort: Reisekanton) -> String {
            h.zieljournal.tagesziel(wege, jetzt: 50, modul: h.verlauf, kanton: ort)?.hinweis ?? ""
        }
        #expect(!rat(.bern).contains("Modultest"))
        try modul(&h, passend: true)
        #expect(rat(.luzern).contains("Modultest") && !rat(.bern).contains("Modultest"))
        #expect(try zeile(h, .luzern).modul?.passt == false)
        #expect(try zeile(h, .bern).modul?.passt == true)
    }

    @Test func abstandNurBeiPassendenEpochenUndGleichemKanton() throws {
        for zeit: Int64 in [0, 90, 100, 100 + tag - 1, 100 + tag, 100 + tag * 2] {
            var h = Lernreise()
            _ = try schritt(&h, .üben, 100)
            _ = try schritt(&h, .anwenden, zeit)
            let e = try #require(zeile(h).einträge.last)
            #expect(e.grenze.contains("mindestens einen Tag") == (zeit >= 100 + tag))
            #expect(e.grenze.contains("weniger als einen Tag") == (100..<(100 + tag)).contains(zeit))
            #expect(e.grenze.contains("nicht belegt") == (zeit < 100))
        }
        var h = Lernreise()
        _ = try schritt(&h, .üben, 100)
        try #require(h.anwenden(.profil(.bern, 1), zeit: 110) == true)
        _ = try schritt(&h, .anwenden, tag + 200)
        #expect(try zeile(h, .bern).einträge.last?.grenze.contains("nicht belegt") == true)
        #expect(try zeile(h).einträge.count == 1)
        #expect(try zeile(h, .bern).einträge.count == 1)
    }

    @Test func bestaetigteZusatzfrageUndEigeneAngabeKoennenDenTippAendern() throws {
        let weg = try #require(Tagesweg.finden(z, ort: .luzern))
        for art in Zielprobe.Art.allCases {
            var h = Lernreise()
            let nr = try schritt(&h, .anwenden, 10)
            func idee() throws -> Tagesidee { try #require(h.tagesideen([weg], jetzt: 30).first) }
            #expect(try idee().art == .knacknuss)
            try modul(&h, passend: true)
            for s: Zielprobe.Schritt in [.öffnen(art), .tipp(art)] {
                try #require(h.anwenden(.zielwegV1(nr, .probeV1(s)), zeit: 12) == true)
                #expect(try idee().anlass == .modul)
            }
            try #require(h.anwenden(.zielwegV1(nr, .probeV1(.antwort(art, .tastatur(.alternative)))), zeit: 20) == true)
            let neu = try idee()
            #expect(neu.anlass == .übung && neu.art == .einstieg && neu.grund.contains("Zusatzantwort"))
            #expect(try zeile(h).letzte?.passt == true)
        }
        for a in Zielprobe.Angabe.allCases {
            var h = Lernreise()
            let nr = try schritt(&h, .üben, 20)
            try #require(h.anwenden(.zielwegV1(nr, .probeV1(.einschätzen(a))), zeit: 21) == true)
            let idee = try #require(h.tagesideen([weg], jetzt: 25).first)
            #expect(idee.art == .einstieg && idee.grund.contains("angegeben"))
        }
    }

    @Test func eigeneKurzversucheMitUndOhneHilfeGetrenntNachNeustart() throws {
        let basis = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        defer { try? FileManager.default.removeItem(at: basis) }
        let ort = try Reisespeicher(basis: basis, profileID: "hase") { $0.base64EncodedString() }
        var h = Lernreise()
        let w = try #require(Tagesweg.finden(z, ort: .luzern))
        guard case .erkannt(let a) = w.frage.prüfen("9374"), case .erkannt(let b) = w.frage.prüfen("1") else {
            Issue.record("Kurzaufgabe fehlt")
            return
        }
        let nr = h.freiheft.nächste(z, ort: .luzern)
        for s: Freiheft.Schritt in [.beginnen, .abgeben(a), .rückfrageV1(.öffnen(.auftrag)),
                                    .rückfrageV1(.auslassen(.auftrag)), .hilfe(1), .abgeben(b)] {
            try #require(h.anwenden(.freiversuchV1(nr, s), zeit: 20) == true)
        }
        let alt = try zeile(h)
        #expect(alt.hatVerlauf && !alt.hatEintrag && alt.aufgaben == 0)
        #expect(alt.einträge.first?.ergebnis.contains("Korrektur") == true)
        #expect(alt.einträge.first?.hilfen.contains("ausgelassen") == true)
        let neu = h.freiheft.nächste(z, ort: .luzern)
        try #require(h.anwenden(.freiversuchV1(neu, .beginnen), zeit: 40) == true)
        #expect(try zeile(h) == alt)
        for s: Freiheft.Schritt in [.frageHören, .abgeben(b)] {
            try #require(h.anwenden(.freiversuchV1(neu, s), zeit: 42) == true)
        }
        #expect(throws: Reisespeicher.Fehler.geändert) { try ort.speichern(h, nach: Lernreise()) }
        var stand = Lernreise()
        for s in h.schritte {
            var nächste = stand
            try #require(nächste.anwenden(s.aktion, zeit: s.zeit) == true)
            try ort.speichern(nächste, nach: stand)
            stand = try ort.laden()
            #expect(stand == nächste)
        }
        let wieder = try ort.laden()
        let jetzt = try zeile(wieder)
        #expect(jetzt.kurz?.id == neu && jetzt.kurzOhneTipp?.id == nr)
        #expect(jetzt.ersteKurzantwortOhneHilfe?.contains("früheren Versuch wich") == true)
        #expect(jetzt.einträge.first?.ergebnis.contains("Vorlesen angefragt") == true)
        #expect(!String(describing: jetzt.einträge).contains("9374"))
        #expect(try !zeile(wieder, .bern).hatVerlauf)
    }

    @Test func eigeneAngabeUndStationsantwortSindKeineUebungsabgabe() throws {
        var h = Lernreise()
        let w = try #require(Tagesweg.finden(z, ort: .luzern))
        let id = h.tagesheft.nächstes(w, art: .einstieg)
        for s: Tagesheft.Schritt in [.beginnen, .vergleichen] {
            try #require(h.anwenden(.tageszielV1(id, s), zeit: 10) == true)
            #expect(try !zeile(h).hatVerlauf)
        }
        try #require(h.anwenden(.tageszielV1(id, .einschätzen(.unsicher)), zeit: 15) == true)
        let nr = h.stationen.nächste(.luzern, w.station.code)
        for s: Stationsjournal.Schritt in [.öffnen, .hilfe(1), .zurFrage, .auswahl, .abgeben(.wahl(w.station.richtig))] {
            try #require(h.anwenden(.stationV1(nr, s), zeit: 20) == true)
        }
        let blick = try zeile(h)
        #expect(blick.hatVerlauf && !blick.hatEintrag && blick.aufgaben == 0)
        #expect(blick.einträge.map(\.id) == ["station", "tag"])
        #expect(blick.einträge.last?.ergebnis.contains("unsicher") == true)
        #expect(blick.einträge.first?.hilfen.contains("1 von 3") == true)
        #expect(blick.einträge.first?.grenze.contains("verwandten Thema") == true)
        #expect(try !zeile(h, .bern).hatVerlauf)
    }

    @Test func hilfeZwischenZweiAbgabenWirdNachNeustartGetrenntAusgewiesen() throws {
        let basis = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: basis) }
        let ort = try Reisespeicher(basis: basis, profileID: "hase") { $0.base64EncodedString() }
        var h = try ort.laden()
        let w = try #require(Tagesweg.finden(z, ort: .luzern))
        guard case .erkannt(let a) = w.frage.prüfen("9374"), case .erkannt(let b) = w.frage.prüfen("1") else {
            Issue.record("Kurzaufgabe fehlt")
            return
        }
        let nr = h.freiheft.nächste(z, ort: .luzern)
        for s: Freiheft.Schritt in [.beginnen, .abgeben(a), .hilfe(1), .frageHören] {
            let alt = h
            try #require(h.anwenden(.freiversuchV1(nr, s), zeit: 20) == true)
            try ort.speichern(h, nach: alt)
            h = try ort.laden()
        }
        let k = try #require(h.freiheft.letztes(z, ort: .luzern))
        let text = try #require(k.nachtrag)
        #expect(k.abgaben.first?.ohneHilfe == true && k.text.contains(text))
        #expect(!k.bericht.contains(text) && !h.bericht().contains(text))
        #expect(text.contains("Tipp geöffnet") && text.contains("Vorlesen angefragt"))
        let stand = try zeile(h)
        #expect(stand.einträge.first?.hilfen.contains(text) == true)
        #expect(!h.bericht().contains("9374"))
        try #require(h.anwenden(.freiversuchV1(nr, .abgeben(b)), zeit: 21) == true)
        let ende = try #require(h.freiheft.letztes(z, ort: .luzern))
        #expect(ende.nachtrag == nil && ende.abgaben.last?.ohneHilfe == false)
    }
}
