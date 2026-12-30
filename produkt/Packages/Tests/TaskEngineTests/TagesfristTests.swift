import Testing
@testable import TaskEngine

struct TagesfristTests {
    private let ziel = "mathematik-1-paare-zusatz"
    private let tag: Int64 = 86_400

    private func abschliessen(_ h: inout Lernreise, _ wert: Tagesheft.Angabe,
                              beginn: Int64, ende: Int64? = nil, art: Tagesweg.Art = .einstieg) throws -> Tagesheft.Blatt {
        let w = try #require(Tagesweg.finden(ziel, ort: h.kanton))
        let id = h.tagesheft.nächstes(w, art: art)
        try #require(h.anwenden(.tageszielV1(id, .beginnen), zeit: beginn) == true)
        try #require(h.anwenden(.tageszielV1(id, .vergleichen), zeit: beginn) == true)
        try #require(h.anwenden(.tageszielV1(id, .einschätzen(wert)), zeit: ende ?? beginn) == true)
        return try #require(h.tagesheft.letzterEintrag(id.ort, ziel: ziel))
    }

    @Test func beginnVorAmUndNachDemTerminBeiSpaeterEinschaetzung() throws {
        let ab = 100 + tag
        let ende = ab + 2
        for beginn in [ab - 1, ab, ab + 1] {
            var h = Lernreise()
            let alt = try abschliessen(&h, .unsicher, beginn: 100)
            let neu = try abschliessen(&h, .erklärt, beginn: beginn, ende: ende, art: .knacknuss)
            let erwartet = beginn < ab ? ab : ende + 3 * tag
            #expect(h.tagesheft.termin(neu, jetzt: ende) == erwartet)
            #expect(h.tagesheft.termin(alt, jetzt: ende) == nil)
            #expect(h.tagesheft.blätter.first == alt && neu.angabe == .erklärt)
            let plan = try #require(h.tagesideen([neu.weg], jetzt: ende).first)
            #expect(plan.tagesfrist == erwartet && plan.tageszielFällig == (beginn < ab))
            #expect(plan.art == .knacknuss && plan.anlass == .eigeneAngabe)
        }
    }

    @Test func mehrmalsFruehGeuebtKannDieFristNurVerkuerzen() throws {
        var h = Lernreise()
        let erster = try abschliessen(&h, .erklärt, beginn: 100)
        #expect(h.tagesheft.termin(erster, jetzt: 100) == 100 + 3 * tag)
        let früher = try abschliessen(&h, .üben, beginn: 110, ende: 120)
        let ab = 120 + tag
        #expect(h.tagesheft.termin(früher, jetzt: 120) == ab)
        for wert in Tagesheft.Angabe.allCases {
            let neu = try abschliessen(&h, wert, beginn: 130)
            #expect(h.tagesheft.termin(neu, jetzt: 130) == ab)
            #expect(h.tagesideen([neu.weg], jetzt: ab - 1).first?.fällig == false)
            #expect(h.tagesideen([neu.weg], jetzt: ab).first?.fällig == true)
        }
        let fällig = try abschliessen(&h, .erklärt, beginn: ab)
        #expect(h.tagesheft.termin(fällig, jetzt: ab) == ab + 3 * tag)
    }

    @Test func kantoneUndWiedergabeBehaltenDieEigenenTermine() throws {
        var h = Lernreise()
        _ = try abschliessen(&h, .unsicher, beginn: 100)
        try #require(h.anwenden(.profil(.bern, 1), zeit: 101) == true)
        let bern = try abschliessen(&h, .erklärt, beginn: 102)
        try #require(h.anwenden(.profil(.luzern, 1), zeit: 103) == true)
        let luzern = try abschliessen(&h, .erklärt, beginn: 104)
        var erneut = Lernreise()
        for s in h.schritte {
            try #require(erneut.anwenden(s.aktion, zeit: s.zeit) == true)
        }
        #expect(erneut == h)
        #expect(erneut.tagesheft.termin(bern, jetzt: 104) == 102 + 3 * tag)
        #expect(erneut.tagesheft.termin(luzern, jetzt: 104) == 100 + tag)
    }

    @Test func uhrsprungVorBeginnUndImOffenenBlatt() throws {
        for zeit: Int64 in [0, 90] {
            var h = Lernreise()
            let alt = try abschliessen(&h, .unsicher, beginn: 100)
            let id = h.tagesheft.nächstes(alt.weg, art: .knacknuss)
            try #require(h.anwenden(.tageszielV1(id, .beginnen), zeit: 110) == true)
            try #require(h.anwenden(.profil(.bern, 1), zeit: zeit) == true)
            try #require(h.anwenden(.profil(.luzern, 1), zeit: 120) == true)
            try #require(h.anwenden(.tageszielV1(id, .vergleichen), zeit: 130) == true)
            try #require(h.anwenden(.tageszielV1(id, .einschätzen(.erklärt)), zeit: 140) == true)
            let plan = try #require(h.tagesideen([alt.weg], jetzt: 100 + tag).first)
            #expect(plan.tagesfristOffen && plan.tagesfrist == nil && !plan.fällig)
            let frisch = try abschliessen(&h, .üben, beginn: 150)
            #expect(h.tagesheft.termin(frisch, jetzt: 150) == 150 + tag)
            let zurück = try abschliessen(&h, .erklärt, beginn: 145)
            #expect(h.tagesheft.termin(zurück, jetzt: 145) == 145 + 3 * tag)
        }
    }

    @Test func letzterDarstellbarerTerminBleibtBisZumFaelligenBeginn() throws {
        let ende: Int64 = 253_402_300_799
        var h = Lernreise()
        let erster = try abschliessen(&h, .üben, beginn: ende - tag)
        #expect(h.tagesheft.termin(erster, jetzt: ende) == ende)
        let früh = try abschliessen(&h, .erklärt, beginn: ende - 1)
        #expect(h.tagesheft.termin(früh, jetzt: ende) == ende)
        #expect(h.tagesheft.termin(früh, jetzt: ende + 1) == nil)
        let neu = try abschliessen(&h, .üben, beginn: ende)
        #expect(h.tagesheft.termin(neu, jetzt: ende) == nil)
        #expect(h.tagesideen([neu.weg], jetzt: ende).first?.tagesfristOffen == true)
    }

    @Test func fachwahlBleibtImProfilUndVeraetKeineLoesung() throws {
        var alle = [Tagesweg]()
        for ort in Reisekanton.allCases {
            for klasse in 1...6 { alle += Tagesweg.angebot(ort, klasse: klasse) }
        }
        var zahl = 0
        for ort in Reisekanton.allCases {
            for klasse in 1...6 {
                var h = Lernreise()
                h.anwenden(.profil(ort, klasse), zeit: 10)
                let ideen = h.tagesideen(alle + alle, jetzt: 10)
                let wege = Tagesweg.angebot(ort, klasse: klasse)
                #expect(ideen.map(\.weg) == wege)
                for w in wege {
                    zahl += 1
                    let fach = w.frage.fach
                    let frei = Tagesauswahl(ideen, fach: fach, wiederholen: false, auswahl: w.id, jetzt: 10)
                    let erwartet = wege.filter { $0.frage.fach == fach }
                    #expect(frei.passend.map(\.weg) == erwartet && frei.gewählt?.weg == w)
                    #expect(frei.hinweis == nil && frei.nächste == nil && frei.ausserhalb == 0)
                    let leer = Tagesauswahl(ideen, fach: fach, wiederholen: true, auswahl: w.id, jetzt: 10)
                    #expect(leer.passend.isEmpty && leer.gewählt == nil && leer.freiesÜbenMöglich)
                    #expect(leer.hinweis == "Für diese Auswahl gibt es gerade keine fälligen Wiederholungen. Du kannst auch frei üben.")
                }
            }
        }
        #expect(zahl == 285)
    }

    @Test func zweiTermineZumSelbenThemaBleibenEinEintrag() throws {
        var h = Lernreise()
        let w = try #require(Tagesweg.finden(ziel, ort: .luzern))
        let id = h.freiheft.nächste(ziel, ort: .luzern)
        guard case .erkannt(let richtig) = w.frage.prüfen("1") else {
            Issue.record("Kurzantwort fehlt")
            return
        }
        try #require(h.anwenden(.freiversuchV1(id, .beginnen), zeit: 70) == true)
        try #require(h.anwenden(.freiversuchV1(id, .abgeben(richtig)), zeit: 70) == true)
        _ = try abschliessen(&h, .erklärt, beginn: 80)
        let zuerst = 70 + tag
        let danach = 80 + 3 * tag
        let wege = Tagesweg.angebot(.luzern, klasse: 1)
        for zeit in [zuerst - 1, zuerst, danach - 1, danach] {
            let ideen = h.tagesideen(wege, jetzt: zeit)
            let plan = Tagesauswahl(ideen, fach: nil, wiederholen: true, auswahl: nil, jetzt: zeit)
            let nächste: Int64? = zeit < zuerst ? zuerst : (zeit < danach ? danach : nil)
            #expect(plan.nächste == nächste && plan.ausserhalb == 0)
            #expect(plan.passend.count == (zeit < zuerst ? 0 : 1))
            let tageszielFällig: Bool? = zeit < zuerst ? nil : (zeit >= danach)
            #expect(plan.gewählt?.tageszielFällig == tageszielFällig)
            let sprache = Tagesauswahl(ideen, fach: .deutsch, wiederholen: true, auswahl: ziel, jetzt: zeit)
            #expect(sprache.gewählt == nil && sprache.nächste == nil)
            #expect(sprache.ausserhalb == (zeit < zuerst ? 0 : 1))
        }
    }

    @Test func fachwechselBeachtetNurSeineFristUndErhaeltDieReihenfolge() throws {
        var h = Lernreise()
        let a = try abschliessen(&h, .erklärt, beginn: 100)
        let b = try #require(Tagesweg.finden("deutsch-1-laute-zusatz", ort: .luzern))
        let id = h.tagesheft.nächstes(b, art: .einstieg)
        for schritt: Tagesheft.Schritt in [.beginnen, .vergleichen, .einschätzen(.üben)] {
            try #require(h.anwenden(.tageszielV1(id, schritt), zeit: 110) == true)
        }
        let wege = [a.weg, b]
        let jetzt = 110 + tag
        let ideen = h.tagesideen(wege, jetzt: jetzt)
        let mathe = Tagesauswahl(ideen, fach: .mathematik, wiederholen: true, auswahl: b.id, jetzt: jetzt)
        #expect(mathe.nächste == 100 + 3 * tag && mathe.ausserhalb == 1 && mathe.gewählt == nil)
        let alle = Tagesauswahl(ideen, fach: nil, wiederholen: true, auswahl: ziel, jetzt: jetzt)
        #expect(alle.gewählt?.weg == b && alle.passend.count == 1 && alle.hinweis == nil)
        let später = 100 + 3 * tag
        let beide = h.tagesideen(wege, jetzt: später)
        let wahl = Tagesauswahl(beide, fach: nil, wiederholen: true, auswahl: ziel, jetzt: später)
        #expect(wahl.passend.map(\.id) == [b.id, ziel] && wahl.gewählt?.id == ziel && wahl.nächste == nil)
        try #require(h.anwenden(.profil(.bern, 1), zeit: später) == true)
        let dort = h.tagesideen(wege + Tagesweg.angebot(.bern, klasse: 1), jetzt: später)
        let bern = Tagesauswahl(dort, fach: .mathematik, wiederholen: true, auswahl: ziel, jetzt: später)
        #expect(bern.gewählt == nil && bern.nächste == nil && bern.ausserhalb == 0)
    }

    @Test func unklareZeitFehlendesFachUndLeereDatenUnterscheiden() throws {
        var h = Lernreise()
        let a = try abschliessen(&h, .üben, beginn: 100)
        for zeit in [Int64.min, 0, 99, Int64.max] {
            let ideen = h.tagesideen([a.weg], jetzt: zeit)
            let plan = Tagesauswahl(ideen, fach: nil, wiederholen: true, auswahl: ziel, jetzt: zeit)
            #expect(plan.passend.isEmpty && plan.gewählt == nil && plan.nächste == nil)
            #expect(plan.hinweis?.contains("Zeit unklar") == true)
            let fach = Tagesauswahl(ideen, fach: .deutsch, wiederholen: false, auswahl: ziel, jetzt: zeit)
            #expect(!fach.freiesÜbenMöglich && fach.gewählt == nil && fach.hinweis?.contains("noch kein Tagesziel") == true)
            let leer = Tagesauswahl([], fach: nil, wiederholen: true, auswahl: ziel, jetzt: zeit)
            #expect(!leer.freiesÜbenMöglich && leer.gewählt == nil && leer.hinweis?.contains("nicht geladen") == true)
        }
    }

    @Test func naechsterWechselBeruecksichtigtAuchAusgeblendeteFristen() throws {
        let erste = tag + 70, mitte = tag + 80, letzte = tag + 90
        var folgen = 0, wechsel = 0, ohneZeit = 0, uhrAusfall = 0
        for ort in Reisekanton.allCases {
            let mathe = try #require(Tagesweg.finden(ziel, ort: ort))
            let deutsch = try #require(Tagesweg.finden("deutsch-1-laute-zusatz", ort: ort))
            guard case .erkannt(let antwort) = mathe.frage.prüfen("1") else {
                Issue.record("Kurzantwort fehlt")
                return
            }
            for kurzZuerst in [true, false] {
                var h = Lernreise()
                if ort != h.kanton { try #require(h.anwenden(.profil(ort, 1), zeit: 1) == true) }
                // Zwischen den beiden Mathefristen wird ein anderes Fach fällig.
                for zeit: Int64 in [70, 80, 90] {
                    if zeit == 80 {
                        let id = h.tagesheft.nächstes(deutsch, art: .einstieg)
                        for s: Tagesheft.Schritt in [.beginnen, .vergleichen, .einschätzen(.üben)] {
                            try #require(h.anwenden(.tageszielV1(id, s), zeit: zeit) == true)
                        }
                    } else if zeit == (kurzZuerst ? 70 : 90) {
                        let id = h.freiheft.nächste(ziel, ort: ort)
                        try #require(h.anwenden(.freiversuchV1(id, .beginnen), zeit: zeit) == true)
                        try #require(h.anwenden(.freiversuchV1(id, .abgeben(antwort)), zeit: zeit) == true)
                    } else {
                        _ = try abschliessen(&h, .üben, beginn: zeit)
                    }
                }
                folgen += 1
                let wege = [deutsch, mathe]
                let zeiten: [(Int64, Int64?)] = [
                    (erste - 1, erste), (erste, mitte), (mitte - 1, mitte),
                    (mitte, letzte), (letzte - 1, letzte), (letzte, nil)
                ]
                for (zeit, erwartet) in zeiten {
                    let ideen = h.tagesideen(wege, jetzt: zeit)
                    let m = try #require(ideen.first { $0.id == ziel })
                    #expect(m.wiederaufnahme?.ab == (kurzZuerst ? erste : letzte))
                    #expect(m.tagesfrist == (kurzZuerst ? letzte : erste))
                    let ma: Int64? = zeit < erste ? erste : (zeit < letzte ? letzte : nil)
                    let de: Int64? = zeit < mitte ? mitte : nil
                    let matheFällig = zeit >= erste ? 1 : 0
                    let deutschFällig = zeit >= mitte ? 1 : 0
                    let filter: [(Reisefach?, Int64?, Int)] = [
                        (nil, erwartet, 0), (.mathematik, ma, deutschFällig),
                        (.deutsch, de, matheFällig), (.musik, nil, matheFällig + deutschFällig)
                    ]
                    for (fach, nächste, andere) in filter {
                        for nurFällige in [true, false] {
                            let plan = Tagesauswahl(ideen, fach: fach, wiederholen: nurFällige,
                                                   auswahl: ziel, jetzt: zeit)
                            #expect(plan.nächsterWechsel == erwartet)
                            #expect(plan.nächste == nächste && plan.ausserhalb == andere)
                            wechsel += 1
                        }
                    }
                }
                // Auch ein noch mit gültiger Uhr berechneter Vorschlag darf bei
                // einem Uhr-Ausfall keinen neuen Weckzeitpunkt liefern.
                let vorher = h.tagesideen(wege, jetzt: erste - 1)
                for zeit: Int64 in [Int64.min, 0] {
                    let alt = Tagesauswahl(vorher, fach: .deutsch, wiederholen: true, auswahl: ziel, jetzt: zeit)
                    #expect(alt.nächsterWechsel == nil)
                    uhrAusfall += 1
                }
                let fächer: [Reisefach?] = [nil, .mathematik, .deutsch, .musik]
                for zeit: Int64 in [Int64.min, 0, 89, 253_402_300_800] {
                    let ideen = h.tagesideen(wege, jetzt: zeit)
                    #expect(ideen.count == 2 && ideen.allSatisfy { $0.zeitOffen })
                    for fach in fächer {
                        for nurFällige in [true, false] {
                            let plan = Tagesauswahl(ideen, fach: fach, wiederholen: nurFällige,
                                                   auswahl: ziel, jetzt: zeit)
                            #expect(plan.nächsterWechsel == nil && plan.nächste == nil && plan.ausserhalb == 0)
                            ohneZeit += 1
                        }
                    }
                }
            }
        }
        #expect(folgen == 4 && wechsel == 192 && ohneZeit == 128 && uhrAusfall == 8)
        print("TAGESWECHSEL-V1", folgen, wechsel, ohneZeit, uhrAusfall)
    }

    @Test func rueckblickUndThemenwahlUnterscheidenFehlendenUndUnsicherenTermin() throws {
        var ohne = 0, gültig = 0, unklar = 0
        for ort in Reisekanton.allCases {
            let weg = try #require(Tagesweg.finden(ziel, ort: ort))
            var h = Lernreise()
            if ort != h.kanton { try #require(h.anwenden(.profil(ort, 1), zeit: 1) == true) }

            func ablegen(_ stand: inout Lernreise, um zeit: Int64) throws {
                let id = stand.tagesheft.nächstes(weg, art: .einstieg)
                try #require(stand.anwenden(.tageszielV1(id, .beginnen), zeit: zeit - 1) == true)
                try #require(stand.anwenden(.tageszielV1(id, .ablegen), zeit: zeit) == true)
                #expect(stand.tagesheft.blätter.last?.angabe == nil)
            }
            func prüfen(_ stand: Lernreise, um zeit: Int64, ab: Int64?, offen: Bool) throws {
                let b = try #require(stand.tagesheft.blätter.last)
                let frist = Tagesfrist(stand.tagesheft, ort: b.id.ort, ziel: b.id.ziel, jetzt: zeit)
                let idee = try #require(stand.tagesideen([weg], jetzt: zeit).first)
                let fällig = ab.map { $0 <= zeit } ?? false
                let wechsel = fällig ? nil : ab
                #expect(frist == idee.frist)
                #expect(frist.ab == ab && frist.zeitOffen == offen)
                #expect(frist.fällig == fällig && frist.nächsterWechsel == wechsel)
                if offen { unklar += 1 } else if ab == nil { ohne += 1 } else { gültig += 1 }
            }

            // Ohne Einschätzung gibt es auch bei unklarer Uhr keinen Termin.
            try ablegen(&h, um: 11)
            for t: Int64 in [0, 11] { try prüfen(h, um: t, ab: nil, offen: false) }
            let wert: Tagesheft.Angabe = ort == .luzern ? .üben : .erklärt
            let ab = 137 + (wert == .erklärt ? 3 * tag : tag)
            _ = try abschliessen(&h, wert, beginn: 100, ende: 137)
            for t in [137, ab - 1, ab, ab + 1] { try prüfen(h, um: t, ab: ab, offen: false) }
            try ablegen(&h, um: 176)
            for t in [176, ab - 1, ab, ab + 1] { try prüfen(h, um: t, ab: ab, offen: false) }
            for t: Int64 in [0, 175, 253_402_300_800] { try prüfen(h, um: t, ab: nil, offen: true) }

            // Ein gespeicherter Rücksprung bleibt auch bei späterer Gerätezeit erkennbar.
            let anderer: Reisekanton = ort == .bern ? .luzern : .bern
            try #require(h.anwenden(.profil(anderer, 1), zeit: 90) == true)
            try #require(h.anwenden(.profil(ort, 1), zeit: 200) == true)
            try prüfen(h, um: ab, ab: nil, offen: true)
        }
        #expect(ohne == 4 && gültig == 16 && unklar == 8)
        print("TAGESRUECKBLICK-V1", ohne, gültig, unklar)
    }
}
