import Foundation
import Testing
@testable import TaskEngine

struct EigenwegTests: Stationsprobe {
    private let id = ID("MA.1.A.1.b", .luzern, 1)

    private func abgabe(_ h: inout Lernreise) throws {
        for schritt: Schritt in [.öffnen, .zurFrage, .auswahl, .abgeben(.wahl(1))] {
            try setze(&h, id, schritt)
        }
    }

    private func zug(_ h: inout Lernreise, _ nr: ID, _ art: Stationsjournal.Abruf,
                     _ aktion: Stationsjournal.Eigenzug, _ zeit: Int64 = 100, ok: Bool = true) throws {
        let vorher = h
        let schritt = Schritt.eigenwegV1(art, aktion)
        let angenommen = h.anwenden(.stationV1(nr, schritt), zeit: zeit)
        try #require(angenommen == ok, "\(nr) \(art) \(aktion)")
        if !ok { #expect(vorher == h) }
    }

    @Test func zweiGetrennteVersucheJeStufeOhneVorgezogeneLoesung() throws {
        var codes = Set<String>()
        for k in Reisekanton.allCases {
            var hier = Set<String>()
            for klasse in 1...6 {
                for fach in k.fächer(stufe: klasse) {
                    for s in Lernstation.angebot(k, klasse, fach: fach) {
                        var h = Lernreise()
                        if k != h.kanton || klasse != h.stufe { _ = h.anwenden(.profil(k, klasse), zeit: 80) }
                        let neu = hier.insert(s.code).inserted
                        try #require(neu && s.fach == fach && s.klasse == klasse)
                        let nr = ID(s.code, k, 1)
                        try vorbereiten(&h, nr, s)
                        for schritt: Schritt in [.zurFrage, .auswahl, .abgeben(.wahl(s.richtig))] {
                            try setze(&h, nr, schritt)
                        }
                        let original = try #require(h.stationen.letzter(k, s.code))
                        try zug(&h, nr, .zuerst, .beginnen)
                        let frei = try #require(h.stationen.letzter(k, s.code)?.arbeitsblatt)
                        #expect(frei.auftrag == s.wechsel && frei.hilfen.isEmpty && frei.kontrolle == nil)
                        #expect(frei.ausgang.isEmpty && !frei.vorlesen.contains(s.pruefen))
                        #expect(h.weiterlernen.map(\.weg) == [.station(nr, fach)])
                        #expect(h.stationen.stand(k, s.code, jetzt: 100) == .offen)
                        #expect(h.stationen.nächsterSchritt(nr) == nil)
                        try zug(&h, nr, .zuerst, .vorlage)
                        let vorlage = try #require(h.stationen.letzter(k, s.code)?.arbeitsblatt)
                        #expect(vorlage.ausgang == [s.impuls, s.befund, s.auftrag].compactMap { $0 })
                        #expect(vorlage.kontrolle == nil && !vorlage.vorlesen.contains(s.pruefen))
                        #expect(!vorlage.sprechfolge.contains { $0.text == s.pruefen })
                        if s.fremdsprache {
                            let text = try #require(s.impuls)
                            #expect(vorlage.sprechfolge.contains(Sprachstück(text: text, fach: s.fach)))
                        } else {
                            #expect(vorlage.sprechfolge.allSatisfy { $0.fach == .deutsch })
                        }
                        let paar = try #require(Wechselhilfe.register[s.code])
                        #expect(paar.passt(zu: s))
                        try zug(&h, nr, .zuerst, .hilfe(1))
                        let blick = try #require(h.stationen.letzter(k, s.code)?.arbeitsblatt)
                        #expect(blick.hilfen == [paar.blick] && blick.kontrolle == nil)
                        #expect(blick.ausgang == vorlage.ausgang)
                        #expect(blick.vorlesen.hasSuffix(paar.blick) && !blick.vorlesen.contains(paar.schritt))
                        let anfang = Sprachstück.anweisung(paar.blick, fach: s.fach)
                        #expect(blick.sprechfolge == vorlage.sprechfolge + anfang)
                        try zug(&h, nr, .zuerst, .hilfe(2))
                        try zug(&h, nr, .zuerst, .festhalten(.papier))
                        let plan = try #require(h.stationen.letzter(k, s.code)?.arbeitsblatt)
                        #expect(plan.ausgang == [s.impuls, s.befund, s.wissen, s.auftrag].compactMap { $0 })
                        #expect(plan.hilfen.count == 2 && plan.kontrolle == nil)
                        #expect(plan.hilfen == paar.texte)
                        let beide = anfang + Sprachstück.anweisung(paar.schritt, fach: s.fach)
                        #expect(Array(plan.sprechfolge.suffix(beide.count)) == beide)
                        #expect(plan.vorlesen.hasSuffix(paar.schritt))
                        #expect(!plan.vorlesen.contains(s.pruefen))
                        try zug(&h, nr, .zuerst, .vergleichen)
                        #expect(h.stationen.letzter(k, s.code)?.arbeitsblatt?.kontrolle == s.pruefen)
                        try zug(&h, nr, .zuerst, .einschätzen(.unsicher))
                        #expect(h.weiterlernen.isEmpty)
                        let ab = try #require(h.stationen.zweittermin(nr, jetzt: 100))
                        #expect(ab == 86_500)
                        try zug(&h, nr, .nachPause, .beginnen, ab - 1, ok: false)
                        try zug(&h, nr, .nachPause, .beginnen, ab)
                        let erneut = try #require(h.stationen.letzter(k, s.code)?.arbeitsblatt)
                        #expect(erneut.weg.abruf == .nachPause && erneut.kontrolle == nil)
                        #expect(erneut.hilfen.isEmpty && erneut.ausgang.isEmpty && erneut.weg.form == nil)
                        #expect(erneut.weg.vergleich == .verdeckt && !erneut.vorlesen.contains(s.pruefen))
                        #expect(!erneut.sprechfolge.contains { $0.text == s.pruefen || $0.text == s.wissen })
                        try zug(&h, nr, .nachPause, .festhalten(.erklärt), ab)
                        try zug(&h, nr, .nachPause, .vergleichen, ab)
                        try zug(&h, nr, .nachPause, .einschätzen(.passt), ab)
                        let b = try #require(h.stationen.letzter(k, s.code))
                        #expect(b.ergebnis == original.ergebnis && b.passt && b.zeit == 100)
                        #expect(b.ersterWeg?.vergleich.angabe == .unsicher && b.zweite.angabe == .unsicher)
                        #expect(b.erneuterWeg?.vergleich.angabe == .passt && b.arbeitsblatt == nil)
                        #expect(b.einschätzungen == ["Erster Vergleich · Ich bin noch unsicher.",
                                                       "Nach der Pause · Mein Weg passt für mich."])
                        #expect(h.stationen.belege.count == 1 && h.verlauf.isEmpty && h.weiterlernen.isEmpty)
                        #expect(h.stationen.zweittermin(nr, jetzt: ab) == nil)
                    }
                }
            }
            #expect(hier.count == 1281)
            codes.formUnion(hier)
        }
        #expect(codes.count == 1405)
        #expect(Set(Wechselhilfe.register.keys) == codes)
    }

    @Test func alteTastenUndUeberspringenLegenKeinenErfolgFest() throws {
        var h = Lernreise()
        try zug(&h, id, .zuerst, .beginnen, ok: false)
        try abgabe(&h)
        try zug(&h, id, .nachPause, .beginnen, ok: false)
        try zug(&h, id, .zuerst, .beginnen)
        for zugart: Stationsjournal.Eigenzug in [.beginnen, .vergleichen, .hilfe(2), .hilfe(-1), .ohneAngabe, .einschätzen(.passt)] {
            try zug(&h, id, .zuerst, zugart, ok: false)
        }
        try setze(&h, id, .zweiteÖffnen, ok: false)
        try zug(&h, id, .zuerst, .vorlage)
        try zug(&h, id, .zuerst, .vorlage, ok: false)
        try zug(&h, id, .zuerst, .festhalten(.offen))
        try zug(&h, id, .zuerst, .hilfe(1), ok: false)
        try zug(&h, id, .zuerst, .festhalten(.entwurf), ok: false)
        try zug(&h, id, .zuerst, .vergleichen)
        try setze(&h, id, .zweiteAngabe(.passt), ok: false)
        try zug(&h, id, .zuerst, .einschätzen(.passt), ok: false)
        try zug(&h, id, .zuerst, .ohneAngabe)
        try zug(&h, id, .zuerst, .einschätzen(.offen), ok: false)
        #expect(h.weiterlernen.isEmpty && h.stationen.belege.first?.zweite.angabe == nil)
        #expect(h.stationen.nächsterSchritt(id)?.weg == .andersAnwenden)
        #expect(h.stationen.termin(.luzern, id.code, jetzt: 101) == 86_500)
    }

    @Test func alteVergleicheBleibenErhaltenUndSpaeterVergleichBeginntNeuePause() throws {
        var h = Lernreise()
        try abgabe(&h)
        let spät: Int64 = 430_000
        let ok = h.anwenden(.stationV1(id, .zweiteÖffnen), zeit: spät)
        try #require(ok)
        #expect(h.stationen.termin(.luzern, id.code, jetzt: spät) == 259_300)
        #expect(h.stationen.zweittermin(id, jetzt: spät) == spät + 86_400)
        try zug(&h, id, .zuerst, .beginnen, spät, ok: false)
        try zug(&h, id, .nachPause, .beginnen, spät + 86_399, ok: false)
        var zurück = h
        _ = zurück.anwenden(.profil(.bern, 1), zeit: 40)
        _ = zurück.anwenden(.profil(.luzern, 1), zeit: spät)
        try zug(&zurück, id, .nachPause, .beginnen, spät + 86_400, ok: false)
        try zug(&h, id, .nachPause, .beginnen, spät + 86_400)
        try zug(&h, id, .zuerst, .vorlage, spät + 86_400, ok: false)
        let neu = ID(id.code, .luzern, 2)
        try setze(&h, neu, .öffnen)
        try zug(&h, id, .nachPause, .vorlage, spät + 86_400, ok: false)
        #expect(h.weiterlernen.map(\.weg) == [.station(neu, .mathematik)])
    }

    @Test func wiederladenOhneFreitextUndMitGetrenntenBildprofilen() throws {
        let basis = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: basis) }
        func ort(_ profil: String) throws -> Reisespeicher {
            try Reisespeicher(basis: basis, profileID: profil, prüfsumme: { String($0.count) })
        }
        let speicher = try ort("hase")
        var h = Lernreise()
        func sichere(_ schritt: Schritt, zeit: Int64 = 100) throws {
            let vor = h
            let ok = h.anwenden(.stationV1(id, schritt), zeit: zeit)
            try #require(ok)
            try speicher.speichern(h, nach: vor)
            let geladen = try ort("hase").laden()
            #expect(geladen == h)
            h = geladen
        }
        for schritt: Schritt in [.öffnen, .zurFrage, .auswahl, .abgeben(.wahl(1)),
                                  .eigenwegV1(.zuerst, .beginnen), .eigenwegV1(.zuerst, .hilfe(1)),
                                  .eigenwegV1(.zuerst, .festhalten(.entwurf))] {
            try sichere(schritt)
        }
        #expect(h.stationen.belege[0].arbeitsblatt?.kontrolle == nil)
        let erster = try #require(h.stationen.belege[0].arbeitsblatt)
        #expect(erster.hilfen == ["Zeige zuerst nur die Vögel, die am Anfang auf dem Ast sitzen."])
        #expect(!erster.vorlesen.contains("Beuge") && !erster.vorlesen.contains("vier Finger"))
        #expect(h.weiterlernen.count == 1)
        #expect(try ort("vogel").laden().weiterlernen.isEmpty)
        try sichere(.eigenwegV1(.zuerst, .vergleichen))
        try sichere(.eigenwegV1(.zuerst, .einschätzen(.üben)))
        try sichere(.eigenwegV1(.nachPause, .beginnen), zeit: 86_500)
        #expect(h.stationen.belege[0].arbeitsblatt?.vorlesen.contains("vier Finger") == false)
        #expect(h.stationen.belege[0].arbeitsblatt?.hilfen == [])
        try sichere(.eigenwegV1(.nachPause, .hilfe(1)), zeit: 86_500)
        try sichere(.eigenwegV1(.nachPause, .hilfe(2)), zeit: 86_500)
        let später = try #require(h.stationen.belege[0].arbeitsblatt)
        #expect(später.hilfen.first == erster.hilfen.first)
        #expect(später.hilfen.last?.hasPrefix("Beuge für jeden Vogel") == true)
        #expect(später.kontrolle == nil && !später.vorlesen.contains("vier Finger"))
        #expect(h.stationen.belege[0].ersterWeg?.hilfen == 1)
        #expect(h.stationen.belege[0].bericht.contains("Entwurf auf dem Blatt bestätigt"))
        try sichere(.eigenwegV1(.nachPause, .festhalten(.papier)), zeit: 86_500)
        try sichere(.eigenwegV1(.nachPause, .vergleichen), zeit: 86_500)
        try sichere(.eigenwegV1(.nachPause, .ohneAngabe), zeit: 86_500)
        #expect(h.weiterlernen.isEmpty)
        try speicher.löschen(h)
        #expect(try ort("hase").laden().stationen.belege.isEmpty)
    }

    @Test func jedeZweiteAufgabeHatEinEigenesPaarOhneVergleichstext() throws {
        let register = Wechselhilfe.register
        try #require(register.count == 1405)
        var paare = Set<[String]>()
        for (code, hilfe) in register {
            let s = try #require(Lernstation.finden(code))
            #expect(hilfe.code == code && hilfe.auftrag == s.wechsel)
            #expect(s.hilfenZumWechsel == hilfe.texte && hilfe.blick != hilfe.schritt)
            let neu = paare.insert(hilfe.texte).inserted
            #expect(neu)
            for text in hilfe.texte {
                #expect(text.count >= 13 && text.count <= 185)
                #expect(!text.contains(s.pruefen) && text != s.wechsel && text != s.beispiel)
                #expect(text != s.auftrag && text != s.tipp && text != s.schritt)
                #expect(!text.contains("\n") && !text.contains("\t"))
            }
        }
        #expect(paare.count == 1405)
    }

    @Test func fehlendeLeereUndMehrdeutigeHilfenAbweisen() throws {
        let gut = #"{"code":"MA.1.A.1.b","auftrag":"Andere Vögel.","blick":"Wo sind sie?","schritt":"Zeichne einen Ast."}"#
        let register = try #require(Wechselhilfe.lesen("[" + gut + "]"))
        let falsch = try #require(register["MA.1.A.1.b"])
        let teich = try #require(Lernstation.finden("MA.1.A.1.b"))
        #expect(!falsch.passt(zu: teich))
        let fremd = Wechselhilfe(code: "MA.1.A.1.a", auftrag: teich.wechsel, blick: falsch.blick, schritt: falsch.schritt)
        #expect(!fremd.passt(zu: teich))
        let andereZeile = gut.replacingOccurrences(of: "Andere Vögel.", with: "Neuer Auftrag.")
        #expect(Wechselhilfe.lesen("[" + gut + "," + andereZeile + "]") == nil)
        for ersatz in ["", " ", "Wo sind sie?"] {
            let defekt = gut.replacingOccurrences(of: "Zeichne einen Ast.", with: ersatz)
            #expect(Wechselhilfe.lesen("[" + defekt + "]") == nil)
        }
        #expect(Wechselhilfe.lesen("[]") == nil)
        #expect(Wechselhilfe.lesen("[{}]") == nil)
        #expect(Wechselhilfe.lesen("[") == nil)
    }

    @Test func zielstimmenSindAufMarkierteTeileDerHilfeBegrenzt() throws {
        var sprachen = Set<Reisefach>()
        for hilfe in Wechselhilfe.register.values {
            let station = try #require(Lernstation.finden(hilfe.code))
            for text in hilfe.texte {
                let gesprochen = Sprachstück.anweisung(text, fach: station.fach)
                if !station.fremdsprache {
                    #expect(gesprochen == [Sprachstück(text: text, fach: .deutsch)])
                    continue
                }
                var zieltexte = [String]()
                var teil: String?
                for zeichen in text {
                    if zeichen == "«" {
                        try #require(teil == nil)
                        teil = ""
                    } else if zeichen == "»" {
                        let wort = try #require(teil)
                        try #require(!wort.isEmpty)
                        zieltexte.append(wort)
                        teil = nil
                    } else if teil != nil { teil?.append(zeichen) }
                }
                #expect(teil == nil)
                #expect(gesprochen.allSatisfy { $0.fach == .deutsch || $0.fach == station.fach })
                #expect(gesprochen.filter { $0.fach == station.fach }.map(\.text) == zieltexte)
                if !zieltexte.isEmpty { sprachen.insert(station.fach) }
            }
        }
        #expect(sprachen == Set([Reisefach.englisch, .franzoesisch]))
    }

    @Test func richtigeZahlenUndBezugZurAusgangsaufgabe() throws {
        let waage = try #require(Wechselhilfe.register["MA.3.A.2.h"])
        #expect(waage.blick.contains("leeren Kiste") && waage.schritt.contains("Gramm"))
        #expect(!waage.schritt.contains("5100") && !waage.schritt.contains("5.1"))
        let raum = try #require(Wechselhilfe.register["MA.2.C.4.g"])
        #expect(raum.blick.contains("acht Meter") && raum.blick.contains("sechs Meter"))
        #expect(raum.schritt.contains("ein Zentimeter für zwei Meter"))
        let reden = try #require(Wechselhilfe.register["FS1E.1.A.1.b"])
        #expect(reden.schritt.contains("«First»") && reden.schritt.contains("«Then»"))
        let schilf = try #require(Wechselhilfe.register["NMG.8.3.e"])
        #expect(schilf.schritt.contains("Schilf") && !schilf.schritt.contains("Terrasse"))
    }

    @Test func beideMedienfragenNennenIhreAusgangsdaten() throws {
        let brief = try #require(Lernstation.finden("MI.1.4.a"))
        #expect(brief.wechsel.contains("Wann spielen wir?"))
        #expect(brief.antworten.allSatisfy { brief.wechsel.contains($0) })
        let zeichen = try #require(Lernstation.finden("MI.2.1.g"))
        #expect(zeichen.wechsel.contains("drei Sterne oder drei Kreise"))
        #expect(zeichen.wechsel.contains("bis zu zwei Zeichen"))
        let reihe = [true, false, true]
        let abstände = [true, false].map { vorlage in reihe.filter { $0 != vorlage }.count }
        #expect(abstände == [1, 2] && zeichen.pruefen.contains("Beide Vorlagen sind möglich"))
    }

    @Test func vierFaelligeStationenUndEinNochOffenerAbruf() throws {
        var h = Lernreise()
        let vier = Array(Lernstation.angebot(.luzern, 1, fach: .mathematik).prefix(4)).sorted { $0.code < $1.code }
        try #require(vier.count == 4)
        for s in vier {
            let nr = ID(s.code, .luzern, 1)
            for schritt: Schritt in [.öffnen, .zurFrage, .auswahl, .abgeben(.wahl(s.richtig)),
                                      .zweiteÖffnen, .zweiteAngabe(.passt)] {
                try setze(&h, nr, schritt)
            }
            #expect(!h.stationen.abrufBereit(nr, jetzt: 259_299))
            #expect(h.stationen.abrufBereit(nr, jetzt: 259_300))
            #expect(!h.stationen.abrufBereit(ID(s.code, .bern, 1), jetzt: 259_300))
        }
        let ab: Int64 = 259_300
        #expect(h.stationen.wiederholen(vier, kanton: .luzern, jetzt: ab) == vier)
        let nr = ID(vier[0].code, .luzern, 1)
        try zug(&h, nr, .nachPause, .beginnen, ab)
        #expect(h.stationen.termin(.luzern, nr.code, jetzt: ab) == ab)
        #expect(!h.stationen.abrufBereit(nr, jetzt: ab))
        #expect(h.stationen.vorschlag(vier, .luzern, jetzt: ab) == vier.first)
        #expect(h.stationen.stand(.luzern, nr.code, jetzt: ab) == .offen)
        #expect(h.stationen.wiederholen(vier, kanton: .luzern, jetzt: ab) == Array(vier.dropFirst()))
        #expect(h.weiterlernen.map(\.weg) == [.station(nr, .mathematik)])
        try zug(&h, nr, .nachPause, .festhalten(.papier), ab)
        try zug(&h, nr, .nachPause, .vergleichen, ab)
        #expect(h.stationen.wiederholen(vier, kanton: .luzern, jetzt: ab) == Array(vier.dropFirst()))
        try zug(&h, nr, .nachPause, .ohneAngabe, ab)
        #expect(h.stationen.wiederholen(vier, kanton: .luzern, jetzt: ab) == vier)
        #expect(!h.stationen.abrufBereit(nr, jetzt: ab))
    }

    @Test func auslassenUndEigeneAngabenPassenZurArbeitsform() throws {
        for form in Stationsjournal.Arbeitsform.allCases {
            var h = Lernreise()
            try abgabe(&h)
            for schritt: Stationsjournal.Eigenzug in [.beginnen, .festhalten(form), .vergleichen] {
                try zug(&h, id, .zuerst, schritt)
            }
            let w = try #require(h.stationen.belege.first?.eigenerWeg)
            if form == .offen {
                #expect(w.angaben.isEmpty && w.fortsetzung.contains("ohne Einschätzung"))
                #expect(h.weiterlernen.first?.hinweis.contains("ohne Einschätzung") == true)
            } else {
                #expect(w.angaben == [.passt, .unsicher, .üben])
            }
            try zug(&h, id, .zuerst, .ohneAngabe)
            #expect(h.stationen.belege.first?.eigenerWeg?.angaben.isEmpty == true)
        }
    }

    @Test func stimmenImDeutschenZitatUndInBeidenZielsprachen() throws {
        let lied = "Singe «o» ganz leise."
        #expect(Sprachstück.anweisung(lied, fach: .musik) == [Sprachstück(text: lied, fach: .deutsch)])
        let teile = Sprachstück.anweisung("Sage «une pomme» ganz leise.", fach: .franzoesisch)
        #expect(teile.map(\.fach) == [.deutsch, .franzoesisch, .deutsch])
        #expect(teile[1].text == "une pomme")
        let englisch = Sprachstück.anweisung("Bei «Clap your hands» klatschst du.", fach: .englisch)
        #expect(englisch.map(\.fach) == [.deutsch, .englisch, .deutsch])
    }

    @Test func vorlageOhneErklaerungBeimSportUndMitDatenBeiDerBudgetfrage() throws {
        for code in ["BS.6.A.1.e", "BS.6.A.1.f", "NMG.6.5.g", "FS1E.1.A.1.a", "FS1F.1.A.1.a"] {
            let s = try #require(Lernstation.finden(code))
            let k = s.kanton ?? .luzern
            var h = Lernreise()
            _ = h.anwenden(.profil(k, s.klasse), zeit: 10)
            let nr = ID(code, k, 1)
            try vorbereiten(&h, nr, s)
            for schritt: Schritt in [.zurFrage, .auswahl, .abgeben(.wahl(s.richtig))] {
                try setze(&h, nr, schritt)
            }
            try zug(&h, nr, .zuerst, .beginnen)
            try zug(&h, nr, .zuerst, .vorlage)
            let blatt = try #require(h.stationen.belege.first?.arbeitsblatt)
            #expect(!blatt.vorlesen.contains(s.wissen))
            #expect(blatt.kontrolle == nil && blatt.ausgang.contains(s.auftrag))
            if s.fach == .sport {
                #expect(blatt.ausgang == [s.auftrag])
            } else if s.forschen {
                #expect(blatt.vorlesen.contains("24") && blatt.vorlesen.contains("27"))
            } else {
                let text = try #require(s.impuls)
                #expect(blatt.sprechfolge.filter { $0.text == text }.map(\.fach) == [s.fach])
            }
        }
    }

    @Test func kontrollhilfeUndZweitauftragBleibenFuerJedenEintragGetrennt() throws {
        var andereGründe = 0
        var alle = Set<String>()
        for k in Reisekanton.allCases {
            var hier = Set<String>()
            for klasse in 1...6 {
                for fach in k.fächer(stufe: klasse) {
                    for s in Lernstation.angebot(k, klasse, fach: fach) {
                        var h = Lernreise()
                        if h.kanton != k || h.stufe != klasse {
                            try #require(h.anwenden(.profil(k, klasse), zeit: 80) == true)
                        }
                        let nr = ID(s.code, k, 1)
                        try vorbereiten(&h, nr, s)
                        // Derselbe Auftrag vor und nach der Überarbeitung. Der Bericht
                        // muss zur tatsächlich geöffneten Version gehören.
                        let start = h
                        if s.antwortgrundV2 != s.antwortgrund { andereGründe += 1 }
                        var fassungen: [Schritt] = [.zurFrageV2, .zurFrageV3]
                        if s.anlauthilfe != nil { fassungen.append(.zurFrageV4) }
                        for fassung in fassungen {
                            h = start
                            let früher = fassung == .zurFrageV2
                            let grund = früher ? s.antwortgrundV2 : s.antwortgrund
                            let frage = früher ? s.frageV2 : (fassung == .zurFrageV3 ? s.frageV3 : s.kontrollfrage)
                            for a: Schritt in [fassung, .auswahlV2(vertauscht: true), .abgeben(.wahl(s.richtig))] {
                                try setze(&h, nr, a)
                            }
                            let alt = h
                            let b = try #require(h.stationen.letzter(k, s.code))
                            let tipp = try #require(b.fragehilfe)
                            let plan = try #require(h.stationen.nächsterSchritt(nr))
                            #expect(!b.passt && b.zweiteHilfe == nil && plan.auftrag == tipp.impuls)
                            #expect(tipp.impuls.hasSuffix("?") && tipp.schritt != tipp.impuls && !tipp.schritt.isEmpty)
                            #expect(plan.weitereHilfe(tipp) == tipp.schritt && tipp.vergleich == grund)
                            #expect(b.blatt.fragestellung == frage && b.erklärung.contains(grund))
                            #expect(h == alt)
                            try setze(&h, nr, .zweiteÖffnen)
                            try setze(&h, nr, .zweiteAngabe(.unsicher))
                            let jetzt = try #require(h.stationen.letzter(k, s.code))
                            #expect(jetzt.zweiteHilfe?.contains(s.hilfenZumWechsel[0]) == true)
                            #expect(jetzt.fragehilfe == tipp && h.stationen.nächsterSchritt(nr) == plan)
                        }
                        hier.insert(s.code)
                    }
                }
            }
            #expect(hier.count == 1_281)
            alle.formUnion(hier)
        }
        #expect(alle.count == 1_405)
        #expect(andereGründe == 11)
    }

    @Test func eigeneEingabeVergleichtNurVorgabenUndLeererAbrufBleibtOffen() throws {
        var antwortsprachen = Set<Reisefach>()
        for s in Lernstation.wortschatz {
            let k = try #require(s.kanton)
            var h = Lernreise()
            try #require(h.anwenden(.profil(k, s.klasse), zeit: 90) == true)
            let nr = ID(s.code, k, 1)
            try vorbereiten(&h, nr, s)
            let anders = s.antworten[1 - s.richtig]
            let eingabe = try #require(s.lesen("  " + anders + "  "))
            try setze(&h, nr, .zurFrageV2)
            try setze(&h, nr, .abgeben(eingabe))
            let b = try #require(h.stationen.letzter(k, s.code))
            let sprache: Reisefach = s.zielsprache == true ? s.fach : .deutsch
            antwortsprachen.insert(sprache)
            #expect(!b.passt && b.andererVorschlag == anders)
            let teile = b.rückmeldeteile
            #expect(teile.contains(Sprachstück(text: anders, fach: sprache)))
            #expect(teile.contains(Sprachstück(text: s.antworten[s.richtig], fach: sprache)))
            #expect(!teile.contains { $0.text == "  " + anders + "  " })
            for abruf in [Stationsjournal.Abruf.zuerst, .nachPause] {
                let zeit: Int64 = abruf == .zuerst ? 100 : 86_500
                try zug(&h, nr, abruf, .beginnen, zeit)
                let offen = try #require(h.stationen.letzter(k, s.code))
                #expect(offen.andererVorschlag == nil && offen.zweiteHilfe == nil)
                try zug(&h, nr, abruf, .festhalten(.offen), zeit)
                try zug(&h, nr, abruf, .vergleichen, zeit)
                try zug(&h, nr, abruf, .ohneAngabe, zeit)
                let ende = try #require(h.stationen.letzter(k, s.code))
                #expect(ende.zweiteHilfe?.contains("keinen eigenen Versuch") == true)
                #expect(ende.andererVorschlag == anders)
                #expect(h.stationen.termin(k, s.code, jetzt: zeit) == 86_500)
            }
        }
        #expect(antwortsprachen == Set([.deutsch, .englisch, .franzoesisch]))
    }
}
