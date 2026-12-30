import Foundation
import Testing
@testable import TaskEngine

struct TagesimpulsTests {
    private let ziel = "mathematik-1-paare-zusatz"

    private func station(_ h: inout Lernreise, _ id: Stationsjournal.Kennung,
                         _ schritt: Stationsjournal.Schritt, zeit: Int64 = 100) throws {
        let ok = h.anwenden(.stationV1(id, schritt), zeit: zeit)
        try #require(ok, "\(schritt)")
    }

    private func kontrollfrage(_ h: inout Lernreise, _ w: Tagesweg,
                               passend: Bool = true) throws -> Stationsjournal.Kennung {
        let id = h.stationen.nächste(w.ort, w.station.code)
        let i = try #require(w.station.antworten.indices.first { ($0 == w.station.richtig) == passend })
        for s: Stationsjournal.Schritt in [.öffnen, .zurFrage, .auswahl, .abgeben(.wahl(i))] {
            try station(&h, id, s)
        }
        return id
    }

    @Test func zurBestaetigtenModulwahlGibtEsNurDenPassendenPruefschritt() throws {
        var fragen = Set<String>()
        var hinweise = 0
        var treffer = 0
        for ort in Reisekanton.allCases {
            for klasse in 1...6 {
                var start = Lernreise()
                if ort != start.kanton || klasse != start.stufe {
                    try #require(start.anwenden(.profil(ort, klasse), zeit: 100) == true)
                }
                for w in Tagesweg.angebot(ort, klasse: klasse) {
                    for m in Modulfrage.familie(w.id) {
                        fragen.insert(m.id)
                        var h = start
                        // Die richtige Antwort zuletzt. Sie muss einen vorigen Hinweis ablösen.
                        for text in m.karte.antworten.reversed() {
                            try #require(h.anwenden(.modultestV1(m.karte.fach, [m.id]), zeit: 100) == true)
                            let k = try #require(h.runde?.karte)
                            let i = try #require(k.antworten.firstIndex(of: text))
                            for s: Lernreise.Aktion in [.wählen(i), .prüfen, .weiter, .beenden] {
                                try #require(h.anwenden(s, zeit: 100) == true)
                            }
                            let a = try #require(h.verlauf.last)
                            let idee = try #require(h.tagesideen([w], jetzt: 100).first)
                            #expect(idee.anlass == .modul)
                            if a.passt {
                                #expect(idee.art == .knacknuss && idee.modulblick == nil)
                                treffer += 1
                            } else {
                                let blick = try #require(idee.modulblick)
                                let schritt = try #require(m.prüfschritt(für: a))
                                #expect(idee.art == .einstieg && blick.frage == m.karte.frage)
                                #expect(blick.wahl == text && blick.schritt == schritt)
                                hinweise += 1
                            }
                        }
                    }
                }
            }
        }
        #expect(fragen.count == 441 && hinweise == 1710 && treffer == 855)
    }

    @Test func modulblickBleibtBeiPauseUndInAnderemProfilVerdeckt() throws {
        let w = try #require(Tagesweg.finden(ziel, ort: .luzern))
        let m = try #require(Modulfrage.paar(ziel).first)
        var h = Lernreise()
        try #require(h.anwenden(.modultestV1(.mathematik, [m.id]), zeit: 100) == true)
        let karte = try #require(h.runde?.karte)
        let i = try #require(karte.antworten.firstIndex(of: "3"))
        try #require(h.anwenden(.wählen(i), zeit: 100) == true)
        #expect(h.tagesideen([w], jetzt: 100).first?.anlass == .start)
        for s: Lernreise.Aktion in [.tipp, .vorlesen, .prüfen, .beenden] {
            try #require(h.anwenden(s, zeit: 100) == true)
            #expect(h.tagesideen([w], jetzt: 100).first?.modulblick == nil)
        }
        let pause = try #require(h.modulpause(.mathematik))
        for s: Lernreise.Aktion in [.fortsetzen(pause.nummer), .weiter, .beenden] {
            try #require(h.anwenden(s, zeit: 100) == true)
        }
        let idee = try #require(h.tagesideen([w], jetzt: 100).first)
        #expect(idee.modulblick?.wahl == "3")
        #expect(idee.modulblick?.schritt.contains("offenen Dosen") == true)
        #expect(idee.grund.contains("Tipp geöffnet") && idee.grund.contains("Vorlesen angefragt"))
        let daten = try JSONEncoder().encode(h.schritte)
        var neu = Lernreise()
        for s in try JSONDecoder().decode([Lernreise.Schritt].self, from: daten) {
            try #require(neu.anwenden(s.aktion, zeit: s.zeit) == true)
        }
        #expect(neu.tagesideen([w], jetzt: 100).first == idee)
        try #require(neu.anwenden(.profil(.bern, 1), zeit: 100) == true)
        let anderer = try #require(Tagesweg.finden(ziel, ort: .bern))
        #expect(neu.tagesideen([anderer], jetzt: 100).first?.modulblick == nil)
        try #require(neu.anwenden(.profil(.luzern, 1), zeit: 100) == true)
        #expect(neu.tagesideen([w], jetzt: 100).first == idee)
        _ = try kontrollfrage(&neu, w)
        let danach = try #require(neu.tagesideen([w], jetzt: 100).first)
        #expect(danach.anlass == .station && danach.modulblick == nil)
    }

    @Test func passendeWahlMitTippUndVorleseanfrageBleibenUnterscheidbar() throws {
        let w = try #require(Tagesweg.finden(ziel, ort: .luzern))
        let m = try #require(Modulfrage.paar(ziel).first)
        for tipp in [true, false] {
            var h = Lernreise()
            try #require(h.anwenden(.modultestV1(.mathematik, [m.id]), zeit: 100) == true)
            let k = try #require(h.runde?.karte)
            for s: Lernreise.Aktion in [tipp ? .tipp : .vorlesen, .wählen(k.richtig), .prüfen, .weiter, .beenden] {
                try #require(h.anwenden(s, zeit: 100) == true)
            }
            let idee = try #require(h.tagesideen([w], jetzt: 100).first)
            #expect(idee.modulblick == nil && idee.grund.contains("im Modultest passte"))
            #expect(idee.grund.contains("Tipp geöffnet") == tipp)
            #expect(idee.grund.contains("Vorlesen angefragt") != tipp)
            #expect(idee.art == (tipp ? .einstieg : .knacknuss))
        }
    }

    @Test func offeneHilfenUndAbschlussOhneAngabeLassenDenTagesvorschlagStehen() throws {
        let w = try #require(Tagesweg.finden(ziel, ort: .luzern))
        var h = Lernreise()
        let id = try kontrollfrage(&h, w)
        let vorher = h.tagesideen([w], jetzt: 100)
        #expect(vorher.first?.art == .knacknuss)
        for s: Stationsjournal.Eigenzug in [.beginnen, .vorlage, .hilfe(1), .festhalten(.offen),
                                           .vergleichen, .ohneAngabe] {
            try station(&h, id, .eigenwegV1(.zuerst, s))
            #expect(h.tagesideen([w], jetzt: 100) == vorher)
        }
        #expect(h.stationen.termin(.luzern, id.code, jetzt: 100) == 86_500)
    }

    @Test func erstDieBestaetigteAngabeFolgtDemModultestAuchBeiGleicherUhrzeit() throws {
        let w = try #require(Tagesweg.finden(ziel, ort: .luzern))
        let m = try #require(Modulfrage.paar(ziel).first)
        for alterVergleich in [false, true] {
            var h = Lernreise()
            let id = try kontrollfrage(&h, w)
            try #require(h.anwenden(.modultestV1(.mathematik, [m.id]), zeit: 100) == true)
            let karte = try #require(h.runde?.karte)
            for a: Lernreise.Aktion in [.wählen(karte.richtig), .prüfen, .beenden] {
                try #require(h.anwenden(a, zeit: 100) == true)
            }
            let vorher = h.tagesideen([w], jetzt: 100)
            #expect(vorher.first?.anlass == .modul && vorher.first?.art == .knacknuss)
            if alterVergleich {
                try station(&h, id, .zweiteÖffnen)
                #expect(h.tagesideen([w], jetzt: 100) == vorher)
                try station(&h, id, .zweiteAngabe(.unsicher))
            } else {
                for s: Stationsjournal.Eigenzug in [.beginnen, .festhalten(.papier), .vergleichen] {
                    try station(&h, id, .eigenwegV1(.zuerst, s))
                    #expect(h.tagesideen([w], jetzt: 100) == vorher)
                }
                try station(&h, id, .eigenwegV1(.zuerst, .einschätzen(.unsicher)))
            }
            let neu = try #require(h.tagesideen([w], jetzt: 100).first)
            #expect(neu.anlass == .station && neu.art == .einstieg)
            #expect(neu.grund.contains(Stationsjournal.Anwendung.unsicher.titel))
            #expect(h.stationen.belege.count == 1 && h.verlauf.count == 1)
            let daten = try JSONEncoder().encode(h.schritte)
            var kopie = Lernreise()
            for s in try JSONDecoder().decode([Lernreise.Schritt].self, from: daten) {
                try #require(kopie.anwenden(s.aktion, zeit: s.zeit) == true)
            }
            #expect(kopie == h)
            #expect(kopie.tagesideen([w], jetzt: 100).first == neu)
            try #require(kopie.anwenden(.profil(.bern, 1), zeit: 101) == true)
            let anderer = try #require(Tagesweg.finden(ziel, ort: .bern))
            #expect(kopie.tagesideen([w, anderer], jetzt: 101).first?.anlass == .start)
        }
    }

    @Test func nachDerPauseZaehlenDieAngabeUndDieHilfenDesJeweiligenVersuchs() throws {
        let w = try #require(Tagesweg.finden(ziel, ort: .luzern))
        var h = Lernreise()
        let id = try kontrollfrage(&h, w)
        for s: Stationsjournal.Eigenzug in [.beginnen, .hilfe(1), .festhalten(.papier),
                                           .vergleichen, .einschätzen(.üben)] {
            try station(&h, id, .eigenwegV1(.zuerst, s))
        }
        let ab = try #require(h.stationen.zweittermin(id, jetzt: 100))
        let vorher = h.tagesideen([w], jetzt: ab)
        #expect(vorher.first?.art == .einstieg)
        for hilfe in [false, true] {
            var neu = h
            try station(&neu, id, .eigenwegV1(.nachPause, .beginnen), zeit: ab)
            if hilfe { try station(&neu, id, .eigenwegV1(.nachPause, .hilfe(1)), zeit: ab) }
            for s: Stationsjournal.Eigenzug in [.festhalten(.erklärt), .vergleichen] {
                try station(&neu, id, .eigenwegV1(.nachPause, s), zeit: ab)
            }
            #expect(neu.tagesideen([w], jetzt: ab) == vorher)
            try station(&neu, id, .eigenwegV1(.nachPause, .einschätzen(.passt)), zeit: ab)
            let idee = try #require(neu.tagesideen([w], jetzt: ab).first)
            #expect(idee.art == (hilfe ? .einstieg : .knacknuss))
            #expect(idee.grund.contains("nach der Pause") && idee.grund.contains(Stationsjournal.Anwendung.passt.titel))
            #expect(neu.stationen.termin(.luzern, id.code, jetzt: ab) == ab)
        }
    }

    @Test func stationsanzeigeTrenntDieBeidenVergleicheVomErgebnis() throws {
        var folgen = 0, uhrwechsel = 0, offen = 0, abgeschlossen = 0
        let ersteAngabe = Stationsjournal.Anwendung.üben.titel
        let zweiteAngabe = Stationsjournal.Anwendung.passt.titel
        let pause = Stationsjournal.Abruf.nachPause.titel

        func zeile(_ h: Lernreise, _ ort: Reisekanton) throws -> Zielblick.Eintrag {
            let blick = try #require(h.zielübersicht(kanton: ort, klasse: 1).first { $0.id == ziel })
            #expect(blick.aufgaben == 0 && h.stationen.belege.count == 1)
            let eintrag = try #require(blick.einträge.first { $0.id == "station" })
            #expect(eintrag.zeit == 100)
            return eintrag
        }

        for ort in Reisekanton.allCases {
            let w = try #require(Tagesweg.finden(ziel, ort: ort))
            let anderer: Reisekanton = ort == .luzern ? .bern : .luzern
            for direkt in [true, false] {
                for passend in [true, false] {
                    var h = Lernreise()
                    if h.kanton != ort { try #require(h.anwenden(.profil(ort, 1), zeit: 90) == true) }
                    let id = h.stationen.nächste(ort, w.station.code)
                    try station(&h, id, .öffnen)
                    if !direkt { try station(&h, id, .vorlesen) }
                    let i = try #require(w.station.antworten.indices.first { ($0 == w.station.richtig) == passend })
                    for s: Stationsjournal.Schritt in [.zurFrage, .auswahl, .abgeben(.wahl(i))] {
                        try station(&h, id, s)
                    }
                    let original = try zeile(h, ort)
                    #expect(original.hilfen.contains("Ton angefragt.") == !direkt)
                    #expect(h.stationen.belege.first?.passt == passend)
                    if direkt {
                        try station(&h, id, .zweiteÖffnen)
                        try station(&h, id, .zweiteAngabe(.üben))
                    } else {
                        for s: Stationsjournal.Eigenzug in [.beginnen, .festhalten(.papier),
                                                           .vergleichen, .einschätzen(.üben)] {
                            try station(&h, id, .eigenwegV1(.zuerst, s))
                        }
                    }
                    let vor = try zeile(h, ort)
                    #expect(vor.hilfen.contains(ersteAngabe) && !vor.hilfen.contains(pause))
                    folgen += 1
                    let ab = try #require(h.stationen.zweittermin(id, jetzt: 100))
                    var sprung = h
                    try #require(sprung.anwenden(.profil(anderer, 1), zeit: 80) == true)
                    try #require(sprung.anwenden(.profil(ort, 1), zeit: ab) == true)
                    #expect(sprung.anwenden(.stationV1(id, .eigenwegV1(.nachPause, .beginnen)), zeit: ab) == false)
                    #expect(try zeile(sprung, ort) == vor)
                    uhrwechsel += 1

                    let züge: [Stationsjournal.Eigenzug] = [.beginnen, .vorlage, .hilfe(1), .festhalten(.erklärt), .vergleichen]
                    for (nr, s) in züge.enumerated() {
                        try station(&h, id, .eigenwegV1(.nachPause, s), zeit: ab)
                        let stand = try zeile(h, ort)
                        #expect(stand.ergebnis == original.ergebnis)
                        #expect(stand.hilfen.hasPrefix(vor.hilfen))
                        let texte = stand.hilfen.components(separatedBy: pause)
                        try #require(texte.count == 2)
                        let neu = texte[1]
                        #expect(!neu.contains(ersteAngabe) && !neu.contains(zweiteAngabe))
                        #expect(neu.contains("Erste Aufgabe nochmals geöffnet.") == (nr >= 1))
                        #expect(neu.contains("1 von 2") == (nr >= 2))
                        #expect(neu.contains("laut erklärt") == (nr >= 3))
                        #expect(neu.contains("Vergleich noch geschlossen.") == (nr < 4))
                        #expect(neu.contains("Abschluss noch offen.") == (nr == 4))
                        #expect(!neu.contains(w.station.pruefen) && !neu.contains("abgeschlossen"))
                        offen += 1
                    }
                    for angabe in [false, true] {
                        var ende = h
                        let s: Stationsjournal.Eigenzug = angabe ? .einschätzen(.passt) : .ohneAngabe
                        try station(&ende, id, .eigenwegV1(.nachPause, s), zeit: ab)
                        let stand = try zeile(ende, ort)
                        #expect(stand.ergebnis == original.ergebnis && stand.hilfen.hasPrefix(vor.hilfen))
                        #expect(stand.hilfen.contains(zweiteAngabe) == angabe)
                        #expect(stand.hilfen.contains("ohne eigene Einschätzung abgeschlossen") == !angabe)
                        #expect(!stand.hilfen.contains("Abschluss noch offen."))
                        let auszug = try #require(ende.bericht(teile: [.stationen]))
                        #expect(auszug.contains(ersteAngabe) && auszug.contains(zweiteAngabe) == angabe)
                        var kopie = Lernreise()
                        for schritt in ende.schritte {
                            try #require(kopie.anwenden(schritt.aktion, zeit: schritt.zeit) == true)
                        }
                        #expect(try zeile(kopie, ort) == stand)
                        #expect(kopie.bericht(teile: [.stationen]) == auszug)
                        abgeschlossen += 1
                    }
                }
            }
        }
        #expect(folgen == 8 && uhrwechsel == 8 && offen == 40 && abgeschlossen == 16)
        print("STATIONSANZEIGE-V1", folgen, uhrwechsel, offen, abgeschlossen)
    }

    @Test func eigeneAngabeErsetztKeineAbweichendeKontrollantwort() throws {
        let w = try #require(Tagesweg.finden(ziel, ort: .luzern))
        var h = Lernreise()
        let id = try kontrollfrage(&h, w, passend: false)
        for s: Stationsjournal.Eigenzug in [.beginnen, .festhalten(.papier), .vergleichen, .einschätzen(.passt)] {
            try station(&h, id, .eigenwegV1(.zuerst, s))
        }
        let idee = try #require(h.tagesideen([w], jetzt: 100).first)
        #expect(idee.art == .einstieg && idee.grund.contains("anderen Antwort"))
        #expect(idee.grund.contains(Stationsjournal.Anwendung.passt.titel))
        #expect(h.stationen.belege.first?.passt == false)
    }

    @Test func ungueltigeAnzeigezeitMachtKeineWortkarteFaellig() throws {
        let s = try #require(Lernstation.finden("FS1E.1.A.1.a"))
        var h = Lernreise()
        try #require(h.anwenden(.profil(.luzern, 6), zeit: 100) == true)
        for r in Sprachjournal.Richtung.allCases {
            let inhalt = Sprachjournal.Inhalt.karte(s.code, r, r == .verstehen ? .gleich : .aufgedeckt)
            let nr = h.sprache.einträge.count + 1
            try #require(h.anwenden(.spracheV1(.luzern, 6, nr, inhalt), zeit: 100) == true)
            for zeit: Int64 in [.min, -1, 0, 99, 253_402_300_800, .max] {
                #expect(h.sprache.stand(s, r, jetzt: zeit) == .zeitUnklar)
            }
            let ab: Int64 = r == .verstehen ? 259_300 : 86_500
            #expect(h.sprache.stand(s, r, jetzt: ab - 1) != .fällig)
            #expect(h.sprache.stand(s, r, jetzt: ab) == .fällig)
            #expect(h.sprache.stand(s, r, jetzt: 253_402_300_799) == .fällig)
        }
    }

    private func tagesblatt(_ h: inout Lernreise, _ w: Tagesweg, _ wert: Tagesheft.Angabe?,
                            art: Tagesweg.Art = .knacknuss) throws {
        let id = h.tagesheft.nächstes(w, art: art)
        try #require(h.anwenden(.tageszielV1(id, .beginnen), zeit: 100) == true)
        if let wert {
            try #require(h.anwenden(.tageszielV1(id, .vergleichen), zeit: 100) == true)
            try #require(h.anwenden(.tageszielV1(id, .einschätzen(wert)), zeit: 100) == true)
        } else {
            try #require(h.anwenden(.tageszielV1(id, .ablegen), zeit: 100) == true)
        }
    }

    @Test func ablegenOhneEinschaetzungAendertKeinenBegruendetenVorschlag() throws {
        for ort in Reisekanton.allCases {
            for passt in [false, true] {
                let w = try #require(Tagesweg.finden(ziel, ort: ort))
                var h = Lernreise()
                if ort != h.kanton { try #require(h.anwenden(.profil(ort, 1), zeit: 100) == true) }
                _ = try kontrollfrage(&h, w, passend: passt)
                let vorher = try #require(h.tagesideen([w], jetzt: 100).first)
                #expect(vorher.anlass == .station && vorher.art == (passt ? .knacknuss : .einstieg))
                try tagesblatt(&h, w, nil, art: passt ? .einstieg : .knacknuss)
                #expect(h.tagesideen([w], jetzt: 100).first == vorher)
                #expect(h.tagesheft.blätter.last?.ende == 100)
                #expect(h.tagesheft.letzterEintrag(ort, ziel: ziel) == nil)
            }
        }
    }

    @Test func neuerTerminUndEigeneAngabeLoeschenKeinenFehlversuch() throws {
        for ort in Reisekanton.allCases {
            var h = Lernreise()
            let w = try #require(Tagesweg.finden(ziel, ort: ort))
            if ort != h.kanton { try #require(h.anwenden(.profil(ort, 1), zeit: 100) == true) }
            _ = try kontrollfrage(&h, w, passend: false)
            let grund = try #require(h.tagesideen([w], jetzt: 100).first?.grund)
            try tagesblatt(&h, w, .unsicher)
            try tagesblatt(&h, w, .erklärt)
            try tagesblatt(&h, w, nil)
            let rat = try #require(h.tagesideen([w], jetzt: 86_500).first)
            #expect(rat.art == .einstieg && rat.anlass == .station)
            #expect(rat.grund.contains(grund) && rat.grund.contains("erklären konntest"))
            #expect(!rat.grund.contains("unsicher") && rat.tageszielFällig)
            #expect(rat.tagesfrist == 86_500 && h.stationen.belege.count == 1)
            var erneut = Lernreise()
            let daten = try JSONEncoder().encode(h.schritte)
            for s in try JSONDecoder().decode([Lernreise.Schritt].self, from: daten) {
                try #require(erneut.anwenden(s.aktion, zeit: s.zeit) == true)
            }
            #expect(erneut.tagesideen([w], jetzt: 86_500).first == rat)
            let anders: Reisekanton = ort == .luzern ? .bern : .luzern
            try #require(erneut.anwenden(.profil(anders, 1), zeit: 100) == true)
            let fremd = try #require(Tagesweg.finden(ziel, ort: anders))
            #expect(erneut.tagesideen([w, fremd], jetzt: 86_500).first?.anlass == .start)
        }
    }

    @Test func uebungswunschUndNeueAntwortZaehlenInDerTatsaechlichenReihenfolge() throws {
        let w = try #require(Tagesweg.finden(ziel, ort: .luzern))
        for wert in Tagesheft.Angabe.allCases {
            var h = Lernreise()
            _ = try kontrollfrage(&h, w)
            try tagesblatt(&h, w, wert)
            let neu = try #require(h.tagesideen([w], jetzt: 100).first)
            #expect(neu.art == (wert == .erklärt ? .knacknuss : .einstieg))
            if wert != .erklärt {
                #expect(neu.anlass == .eigeneAngabe)
                #expect(neu.grund.contains(wert == .unsicher ? "unsicher" : "weiter üben"))
            }
            let id = h.zieljournal.nächste(ziel, .anwenden)
            try #require(h.anwenden(.zielwegV2(id, .beginnen), zeit: 100) == true)
            try #require(h.anwenden(.zielwegV2(id, .abgeben(.tastatur(.ziel))), zeit: 100) == true)
            let danach = try #require(h.tagesideen([w], jetzt: 100).first)
            #expect(danach.anlass == .übung && danach.art == .knacknuss)
            #expect(danach.grund.contains("passte deine Eingabe") && !danach.grund.contains("Tagesziel"))
        }
    }

    @Test func kurzaufgabeModulUndUebungswegBehaltenDenKonkretenGrund() throws {
        let w = try #require(Tagesweg.finden(ziel, ort: .luzern))
        for anlass: Tagesidee.Anlass in [.kurz, .modul, .übung] {
            var h = Lernreise()
            switch anlass {
            case .kurz:
                guard case .erkannt(let wert) = w.frage.prüfen("5") else {
                    Issue.record("Kurzantwort fehlt")
                    return
                }
                let id = h.freiheft.nächste(ziel, ort: .luzern)
                for s: Freiheft.Schritt in [.beginnen, .abgeben(wert)] {
                    try #require(h.anwenden(.freiversuchV1(id, s), zeit: 100) == true)
                }
            case .modul:
                let m = try #require(Modulfrage.paar(ziel).first)
                try #require(h.anwenden(.modultestV1(.mathematik, [m.id]), zeit: 100) == true)
                let k = try #require(h.runde?.karte)
                for s: Lernreise.Aktion in [.tipp, .wählen(k.richtig), .prüfen, .beenden] {
                    try #require(h.anwenden(s, zeit: 100) == true)
                }
            case .übung:
                let id = h.zieljournal.nächste(ziel, .anwenden)
                try #require(h.anwenden(.zielwegV2(id, .beginnen), zeit: 100) == true)
                try #require(h.anwenden(.zielwegV2(id, .abgeben(.tastatur(.alternative))), zeit: 100) == true)
            default:
                Issue.record("Unerwarteter Anlass")
                return
            }
            let vorher = try #require(h.tagesideen([w], jetzt: 100).first)
            #expect(vorher.art == .einstieg && vorher.anlass == anlass)
            try tagesblatt(&h, w, .erklärt)
            let neu = try #require(h.tagesideen([w], jetzt: 100).first)
            #expect(neu.art == .einstieg && neu.anlass == anlass)
            #expect(neu.grund.contains(vorher.grund) && neu.grund.contains("erklären konntest"))
            #expect(neu.tagesfrist == 259_300 && neu.wiederaufnahme == vorher.wiederaufnahme)
        }
    }
}
