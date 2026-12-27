import Foundation
import Testing
import TaskEngine

struct ModulfrageTests {
    @Test func anschlussAchtUndSechsHatEigenenZehnerUndEigenesErgebnis() {
        var blatt = Legeprobe(.anschluss)
        blatt.lege(kreise: 8, ecken: 6)
        blatt.hoch()
        blatt.hoch()
        #expect(blatt.prüfen("14").bild == .zehn(4))
        #expect(blatt.prüfen("14").zahlPasst == true)
        #expect(blatt.prüfen("12").zahlPasst == false)
        #expect(Legeprobe(.punkte).prüfen("12").zahlPasst == true)
    }

    @Test func flaechenUndZeitenImVorlesetextBleibenUnterscheidbar() {
        let eingabe = "8 cm, 2 mm, 600 cm², 3 mm², 7 m², 12 km². Um 14.38 Uhr und 9:48 Uhr."
        let text = Reisekarte.sprechtext(eingabe, fach: .mathematik)
        #expect(text == "8 Zentimeter, 2 Millimeter, 600 Quadratzentimeter, 3 Quadratmillimeter, 7 Quadratmeter, 12 Quadratkilometer. Um 14 Uhr 38 und 9 Uhr 48.")
        #expect(Reisekarte.sprechtext("Fr. 4.50 am 12.10.", fach: .mathematik) == "4 Franken und 50 Rappen am 12.10.")
        #expect(Reisekarte.sprechtext(eingabe, fach: .deutsch) == eingabe)
    }

    private func heft(_ kanton: Reisekanton = .luzern, _ stufe: Int = 1) -> Lernreise {
        var h = Lernreise()
        h.anwenden(.profil(kanton, stufe), zeit: 1)
        return h
    }

    @Test func alleWegeHabenZweiEigenstaendigeProbenMitEinerOffenenFrage() throws {
        var ids = Set<String>(), fragen = Set<String>(), anschlüsse = Set<String>()
        var wege = 0
        for ort in Reisekanton.allCases {
            for s in 1...6 {
                let start = heft(ort, s)
                for fach in start.fächer {
                    let bilanz = try #require(Jahresbilanz(heft: start, fach: fach, jetzt: 2))
                    wege += 1
                    #expect(bilanz.abschnitte.count == bilanz.pfad.abschnitte.count)
                    for a in bilanz.abschnitte {
                        let paar = Modulfrage.paar(a.id)
                        #expect(paar.map(\.variante) == ["A", "B"])
                        #expect(a.empfehlung == .beginnen && a.abgaben == 0)
                        for q in paar {
                            let k = q.karte
                            #expect(q.lektion == a.ziel.lektionen.first)
                            #expect(k.stufe == s && k.fach == fach && q.abschnitt == a.id)
                            #expect(k.antworten.count == 3 && Set(k.antworten).count == 3)
                            #expect(Lernmaterial.zurKarte(k) == q.lektion)
                            #expect(q.anschluss != q.vergleich && q.anschluss != k.frage)
                            #expect(!k.tipp.isEmpty && !k.grund.isEmpty)
                            if ids.insert(k.id).inserted {
                                #expect(fragen.insert(k.frage).inserted, "\(k.id) · \(k.frage)")
                                #expect(anschlüsse.insert(q.anschluss).inserted, "\(k.id) · \(q.anschluss)")
                            }
                        }
                    }
                }
            }
        }
        #expect(wege == 120)
        #expect(ids.count == 294 && fragen.count == 294 && anschlüsse.count == 294)
    }

    @Test func alleAntwortenNachBeidenZiehungenUndKantonenGeprueft() throws {
        for ort in Reisekanton.allCases {
            for stufe in 1...6 {
                let start = heft(ort, stufe)
                for fach in start.fächer {
                    var h = start
                    for variante in ["A", "B"] {
                        let b = try #require(Jahresbilanz(heft: h, fach: fach, jetzt: 50))
                        try #require(h.anwenden(b.start, zeit: 50) == true)
                        #expect(h.runde?.karten.count == b.abschnitte.count)
                        for _ in b.abschnitte {
                            let karte = try #require(h.runde?.karte)
                            let q = try #require(Modulfrage.finden(karte.id))
                            #expect(q.variante == variante)
                            for i in 0..<3 {
                                var kopie = h
                                try #require(kopie.anwenden(.wählen(i), zeit: 50) == true)
                                try #require(kopie.anwenden(.prüfen, zeit: 50) == true)
                                #expect(kopie.verlauf.last?.passt == (karte.antworten[i] == q.karte.antworten[q.karte.richtig]))
                            }
                            if variante == "A" { try #require(h.anwenden(.tipp, zeit: 50) == true) }
                            try #require(h.anwenden(.wählen(karte.richtig), zeit: 50) == true)
                            try #require(h.anwenden(.prüfen, zeit: 50) == true)
                            #expect(h.anwenden(.prüfen, zeit: 50) == false)
                            try #require(h.anwenden(.weiter, zeit: 50) == true)
                        }
                        try #require(h.anwenden(.beenden, zeit: 50) == true)
                        #expect(h.merkliste.isEmpty && h.fachmerkliste.isEmpty)
                    }
                    let ende = try #require(Jahresbilanz(heft: h, fach: fach, jetzt: 50))
                    #expect(ende.abschnitte.allSatisfy {
                        $0.passendMitTipp == 1 && $0.passendOhneKartentipp == 1 && $0.mitTipp == 1 &&
                        $0.varianten == 2 && $0.letzteWarNeu && $0.schonGezeigt && $0.abstand == 0
                    })
                }
            }
        }
    }

    @Test func eingabeGegenprobeHilfeAbstandUndUhrsprung() throws {
        var h = heft()
        let fach: Reisefach = .deutsch
        func plan(_ t: Int64, unsicher: Bool = false) throws -> Jahresbilanz {
            try #require(Jahresbilanz(heft: h, fach: fach, jetzt: t, uhrUnsicher: unsicher))
        }
        let id = try #require(plan(100).abschnitte.last?.id)
        func antwort(_ t: Int64, passt: Bool, tipp: Bool = false) throws {
            let start = try #require(plan(t).einzelfrage(id))
            try #require(h.anwenden(start, zeit: t) == true)
            if tipp { try #require(h.anwenden(.tipp, zeit: t) == true) }
            let k = try #require(h.runde?.karte)
            for a: Lernreise.Aktion in [.wählen(passt ? k.richtig : (k.richtig + 1) % 3), .prüfen, .weiter, .beenden] {
                try #require(h.anwenden(a, zeit: t) == true)
            }
        }
        try antwort(100, passt: false)
        #expect(try plan(101).vorschlag.id == id)
        #expect(try plan(101).vorschlag.empfehlung == .eingabePrüfen)
        try antwort(101, passt: true, tipp: true)
        #expect(try plan(101).vorschlag.empfehlung == .neuerVersuch)
        try antwort(102, passt: true)
        #expect(try plan(102).abschnitte.last?.letzteWarNeu == false)
        #expect(try plan(86_501).abschnitte.last?.empfehlung == .abwechseln)
        #expect(try plan(86_502).abschnitte.last?.empfehlung == .nachPause)
        #expect(try plan(86_502, unsicher: true).abschnitte.last?.empfehlung == .zeitOffen)
        try antwort(86_502, passt: true)
        #expect(try plan(86_502).abschnitte.last?.abstand == 86_400)
        #expect(try plan(17).abschnitte.last?.abstand == nil)
        try antwort(12, passt: true)
        #expect(try plan(12).abschnitte.last?.abstand == nil)
        try antwort(0, passt: true)
        #expect(try plan(190_000).abschnitte.last?.empfehlung == .zeitOffen)
        #expect(try plan(190_000).abschnitte.last?.abstand == nil)
    }

    @Test func ungueltigeFragenUndPausenErzeugenKeinenSchritt() throws {
        var h = heft(.luzern, 3)
        let d = try #require(Jahresbilanz(heft: h, fach: .deutsch))
        let p = Modulfrage.paar(d.vorschlag.id)
        let a = try #require(p.first?.id)
        let b = try #require(p.last?.id)
        let f = try #require(Jahresbilanz(heft: heft(.bern, 3), fach: .franzoesisch)?.vorschlag.frage.id)
        let alt = h
        for aktion: Lernreise.Aktion in [.modultestV1(.deutsch, []), .modultestV1(.deutsch, ["fremd"]),
                .modultestV1(.deutsch, [a, a]), .modultestV1(.deutsch, [a, b]), .modultestV1(.sport, [b]),
                .modultestV1(.franzoesisch, [f]), .kompass(a)] {
            #expect(h.anwenden(aktion) == false)
            #expect(h == alt)
        }
        try #require(h.anwenden(d.start) == true)
        #expect(h.anwenden(.profil(.bern, 3)) == false)
        try #require(h.anwenden(.beenden) == true)
        #expect(h.pause(fach: .deutsch) == nil)
        #expect(h.modulpause(.deutsch)?.nummer == 1)
        #expect(h.anwenden(d.start) == false)
        try #require(h.anwenden(.fachrunde(.deutsch)) == true)
        try #require(h.anwenden(.beenden) == true)
        #expect(h.pause(fach: .deutsch)?.nummer == 2)
        #expect(Jahresbilanz(heft: h, fach: .deutsch)?.start == .fortsetzen(1))
        try #require(h.anwenden(.profil(.bern, 3)) == true)
        #expect(h.modulpause(.deutsch) == nil)
        #expect(Jahresbilanz(heft: h, fach: .deutsch)?.abschnitte.allSatisfy { $0.abgaben == 0 } == true)
        try #require(h.anwenden(.fortsetzen(1)) == true)
        #expect(h.kanton == .luzern && h.runde?.istModultest == true)
    }

    @Test func bestaetigteKapitelangabenBleibenVonWahlenGetrennt() throws {
        for ort in Reisekanton.allCases {
            for stufe in 1...6 {
                var h = heft(ort, stufe)
                for fach in h.fächer {
                    let bilanz = try #require(Jahresbilanz(heft: h, fach: fach))
                    for a in bilanz.pfad.anwendungen {
                        let sichtbar = a.hörtext != nil || Musikbeispiel.beispiel(id: a.id) != nil
                        for art in Kapitelnotiz.Art.allCases {
                            let angabe = Kapitelnotiz.Angabe(id: a.id, art: art, tipp: true, beispiel: false, mitgelesen: sichtbar)
                            try #require(h.anwenden(.kapitelfrageV1(angabe), zeit: 100) == true)
                            #expect(h.kapitelnotizen.last?.angabe == angabe)
                        }
                        if !sichtbar {
                            let unzulässig = Kapitelnotiz.Angabe(id: a.id, art: .gezeigt, tipp: false, beispiel: false, mitgelesen: true)
                            #expect(h.anwenden(.kapitelfrageV1(unzulässig)) == false)
                        }
                    }
                    let neu = try #require(Jahresbilanz(heft: h, fach: fach))
                    #expect(neu.notizen.count == bilanz.pfad.anwendungen.count * 4)
                }
                #expect(h.verlauf.isEmpty && h.rundenZahl == 0)
                #expect(h.bericht().contains("Selbstauskunft"))
                #expect(!h.bericht().contains("Die Wahl passt."))
                let unbekannt = Kapitelnotiz.Angabe(id: "fremd", art: .erklärt, tipp: false, beispiel: false, mitgelesen: false)
                #expect(h.anwenden(.kapitelfrageV1(unbekannt)) == false)
            }
        }
    }

    @Test func journalMitNeustartKantonswechselUndLoeschung() throws {
        let ordner = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: ordner) }
        let ort = try Reisespeicher(basis: ordner, profileID: "hase") { $0.base64EncodedString() }
        var h = try ort.laden()
        func weiter(_ a: Lernreise.Aktion) throws {
            let vorher = h
            try #require(h.anwenden(a, zeit: 100) == true)
            try ort.speichern(h, nach: vorher)
            let gelesen = try ort.laden()
            #expect(h == gelesen)
            h = gelesen
        }
        let b = try #require(Jahresbilanz(heft: h, fach: .mathematik))
        let id = try #require(b.pfad.anwendungen.first?.id)
        let notiz = Kapitelnotiz.Angabe(id: id, art: .gezeichnet, tipp: true, beispiel: true, mitgelesen: false)
        try weiter(.kapitelfrageV1(notiz))
        try weiter(b.start)
        #expect(h.anwenden(.kapitelfrageV1(notiz)) == false)
        try weiter(.tipp)
        try weiter(.vorlesen)
        try weiter(.wählen(1))
        try weiter(.beenden)
        try weiter(.profil(.bern, 1))
        #expect(Jahresbilanz(heft: h, fach: .mathematik)?.notizen.isEmpty == true)
        try weiter(.fortsetzen(1))
        try weiter(.prüfen)
        #expect(h.bericht().contains("Modultest ·"))
        #expect(h.bericht().contains("Tipp, Beispiel"))
        #expect(h.verlauf.count == 1 && h.verlauf.first?.mitTipp == true && h.verlauf.first?.tonAngefordert == true)
        try ort.löschen(h)
        let neu = try Reisespeicher(basis: ordner, profileID: "hase") { $0.base64EncodedString() }
        #expect(try neu.laden() == Lernreise())
    }
}
