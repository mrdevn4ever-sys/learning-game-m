import Foundation
import Foundation
import Testing
@testable import TaskEngine

struct KontrollfrageTests: Stationsprobe {
    private func start(_ s: Lernstation, _ k: Reisekanton) throws -> (Lernreise, ID) {
        var h = Lernreise()
        if k != h.kanton || s.klasse != h.stufe { _ = h.anwenden(.profil(k, s.klasse), zeit: 80) }
        let id = ID(s.code, k, 1)
        try vorbereiten(&h, id, s)
        return (h, id)
    }

    @Test func beideReihenfolgenMitBeidenAntwortenInJedemProfil() throws {
        var alle = Set<String>(), geändert = Set<String>()
        for k in Reisekanton.allCases {
            var hier = Set<String>()
            for klasse in 1...6 {
                for fach in k.fächer(stufe: klasse) {
                    for s in Lernstation.angebot(k, klasse, fach: fach) {
                        let neu = hier.insert(s.code).inserted
                        try #require(neu)
                        alle.insert(s.kontrollfrage)
                        if s.frage != s.kontrollfrage { geändert.insert(s.code) }
                        var (h, id) = try start(s, k)
                        try setze(&h, id, .zurFrageV2)
                        for tausch in [false, true] {
                            var wahl = h
                            try setze(&wahl, id, .auswahlV2(vertauscht: tausch))
                            let b = try #require(wahl.stationen.blatt(k, s.code))
                            #expect(b.fragestellung == s.kontrollfrage)
                            for platz in [0, 1] {
                                let quelle = tausch ? 1 - platz : platz
                                let wort = s.antworten[quelle]
                                #expect(b.antworten[platz] == wort)
                                #expect(b.antwortkennung(platz) == "station-wahl-" + String(quelle))
                                if s.fach != .mathematik {
                                    #expect(b.vorlesetext(.antwort(platz)) == wort)
                                }
                                var weg = wahl
                                try setze(&weg, id, .abgeben(.wahl(platz)))
                                let beleg = try #require(weg.stationen.letzter(k, s.code))
                                #expect(beleg.passt == (quelle == s.richtig))
                                #expect(beleg.erklärung.contains("Gewählt wurde «" + wort + "»."))
                                #expect(beleg.bericht.contains("\n" + b.fragestellung + "\n"))
                            }
                        }
                    }
                }
            }
            #expect(hier.count == 1_281)
        }
        #expect(alle.count == 1_405 && geändert.count == 40)
    }

    @Test func elfFehlendeAngabenStehenBeiDerFrageUndImTon() throws {
        let proben = [
            ("MI.1.2.a", "Auf Rot", "Auf Grau", "Der graue Zettel."),
            ("MI.1.2.c", "Boot fährt am Mittwoch", "Turm öffnet am Freitag", "Am Freitag."),
            ("MI.1.2.d", "Knödel mit dem Hut", "Viermal zwei", "Unterhalten und Rechnen üben."),
            ("NMG.5.1.f", "feste Rolle", "dehnt sich nicht", "Er geht 10 Zentimeter nach unten."),
            ("BS.1.A.1.2b", "Grau «Pause»", "Grün «bereit", "Sie wartet noch auf Grün."),
            ("BS.1.B.1.1a", "auf einem Fuss", "bei «dum» auf beiden", "Sie hüpft auf beiden Füssen."),
            ("BS.1.B.1.2a", "jeden Fuss", "beim Absprung", "Es hat einen Punkt."),
            ("BS.1.B.1.2d", "Schrittsprung", "Sprungbein", "Sie ist links abgesprungen."),
            ("BS.1.C.1.1d", "in der Hand blau", "Flug gelb", "Der Wechsel gehört zum Loslassen."),
            ("BS.4.B.1.3c", "linke Tor leuchtet", "trifft ins rechte Tor", "Das Team erhält keinen Punkt."),
            ("BS.4.C.1.1a", "nur, wenn", "genau in der Mitte", "Der Stein bleibt ruhig.")
        ]
        for (code, a, b, erwartet) in proben {
            let s = try #require(Lernstation.finden(code))
            var (h, id) = try start(s, .luzern)
            try setze(&h, id, .zurFrageV2)
            let blatt = try #require(h.stationen.blatt(.luzern, code))
            let ton = try #require(blatt.vorlesetext(.frage))
            #expect(ton == blatt.fragestellung && ton.contains(a) && ton.contains(b))
            #expect(blatt.vorlesetext(.antwort(0)) == nil)
            #expect(!ton.contains(s.warum))
            #expect(s.lesen(erwartet) == .wort(s.richtig))
            #expect(s.lesen("Nicht " + erwartet) == nil)
        }
    }

    @Test func wortlautBleibtBeimWechselZumAuftragUndBeimArchiv() throws {
        let s = try #require(Lernstation.finden("MI.1.2.a"))
        for alt in [false, true] {
            var (h, id) = try start(s, .bern)
            try setze(&h, id, alt ? .zurFrage : .zurFrageV2)
            try setze(&h, id, .zurück)
            try setze(&h, id, alt ? .zurFrageV2 : .zurFrage)
            let frage = alt ? s.frage : s.kontrollfrage
            let b = try #require(h.stationen.blatt(.bern, s.code))
            #expect(b.fragestellung == frage)
            try setze(&h, id, alt ? .auswahl : .auswahlV2(vertauscht: true))
            try setze(&h, id, .abgeben(.wahl(alt ? 1 : 0)))
            let beleg = try #require(h.stationen.letzter(.bern, s.code))
            #expect(beleg.passt && beleg.bericht.contains("\n" + frage + "\n"))
            #expect(beleg.blatt.vorlesetext(.frage) == frage)
        }
    }

    @Test func keineNeuwahlUndKeineAenderungOhneOffeneFrage() throws {
        let s = try #require(Lernstation.finden("MA.1.A.1.b"))
        var (h, id) = try start(s, .luzern)
        try setze(&h, id, .auswahlV2(vertauscht: true), ok: false)
        try setze(&h, id, .zurFrageV2)
        try setze(&h, id, .zurFrageV2, ok: false)
        try setze(&h, id, .auswahlV2(vertauscht: true))
        try setze(&h, id, .zurück)
        try setze(&h, id, .zurFrageV2)
        try setze(&h, id, .auswahl, ok: false)
        try setze(&h, id, .auswahlV2(vertauscht: false), ok: false)
        try setze(&h, id, .abgeben(.wahl(-1)), ok: false)
        try setze(&h, id, .abgeben(.wahl(2)), ok: false)
        let b = try #require(h.stationen.blatt(.luzern, s.code))
        #expect(b.antwortkennung(Int.min) == "station-wahl-unbekannt")
        #expect(b.antwortkennung(Int.max) == "station-wahl-unbekannt")
        #expect(b.mathematischerLesetext == [s.titel, s.frage, s.antworten[1], s.antworten[0]].joined(separator: " … "))
        try setze(&h, id, .abgeben(.wahl(0)))
        #expect(h.stationen.nächsterSchritt(id)?.auftrag == s.frage)
        try setze(&h, id, .auswahlV2(vertauscht: false), ok: false)
    }

    @Test func alteUndNeueEreignisseNachJederAenderungWiederEinlesen() throws {
        let basis = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: basis) }
        func ort() throws -> Reisespeicher {
            try Reisespeicher(basis: basis, profileID: "hase", prüfsumme: { String($0.count) })
        }
        var h = Lernreise()
        let s = try #require(Lernstation.finden("MI.1.2.a"))
        func spiel(_ a: Lernreise.Aktion) throws {
            let vor = h
            let ok = h.anwenden(a, zeit: 100)
            try #require(ok)
            try ort().speichern(h, nach: vor)
            let geladen = try ort().laden()
            try #require(geladen == h)
            h = geladen
        }
        try spiel(.profil(.luzern, 2))
        for nr in 1...4 {
            let id = ID(s.code, .luzern, nr)
            let alt = nr <= 2
            let tausch = alt ? nr == 2 : nr == 3
            let platz = tausch ? 0 : 1
            for zug: Schritt in [.forschen(UUID()), .aufdecken(.ohneText), .einschätzen(.ändern),
                                 alt ? .zurFrage : .zurFrageV2, alt ? .auswahl : .auswahlV2(vertauscht: tausch),
                                 .anfragen(.antwort(platz)), .abgeben(.wahl(platz))] {
                try spiel(.stationV1(id, zug))
            }
            let b = try #require(h.stationen.letzter(.luzern, s.code))
            #expect(b.passt && b.blatt.antworten[platz] == "Der graue Zettel.")
            #expect(b.blatt.fragestellung == (alt ? s.frage : s.kontrollfrage))
        }
        #expect(h.stationen.belege.map(\.passt) == [true, true, true, true])
    }

    @Test func fremdsprachigeTeileUndFreieAntwortenBleibenGetrennt() throws {
        let s = try #require(Lernstation.finden("FS1F.1.C.1.a"))
        var (h, id) = try start(s, .bern)
        try setze(&h, id, .zurFrageV2)
        let b = try #require(h.stationen.blatt(.bern, s.code))
        #expect(b.teile(.frage).map(\.fach) == [.franzoesisch, .deutsch])
        #expect(b.teile(.frage).first?.text == "Mardi, apporte une règle.")
        #expect(b.vorlesetext(.frage) == nil)
        let e = try #require(s.lesen("Am Dienstag ein Lineal mitbringen."))
        try setze(&h, id, .abgeben(e))
        let bericht = try #require(h.stationen.letzter(.bern, s.code))
        #expect(bericht.passt && bericht.bericht.contains(s.kontrollfrage))
    }

    @Test func rueckmeldungAuchOhneGeoeffneteOptionenUndOhneWortlautDerEingabe() throws {
        var codes = Set<String>(), geändert = Set<String>(), fremd = Set<String>()
        for k in Reisekanton.allCases {
            for klasse in 1...6 {
                for fach in k.fächer(stufe: klasse) {
                    for s in Lernstation.angebot(k, klasse, fach: fach) {
                        guard !codes.contains(s.code) else { continue }
                        codes.insert(s.code)
                        if s.antwortgrund != s.warum { geändert.insert(s.code) }
                        var (h, id) = try start(s, k)
                        try setze(&h, id, .zurFrageV2)
                        for i in 0...1 {
                            var reise = h
                            let e = try #require(s.lesen(s.antworten[i]))
                            try setze(&reise, id, .abgeben(e))
                            let b = try #require(reise.stationen.letzter(k, s.code))
                            #expect(b.passt == (i == s.richtig))
                            #expect(b.bericht.contains(s.antwortgrund))
                            #expect(!b.erklärung.contains("Gewählt wurde"))
                            #expect(!b.erklärung.contains("was an der anderen Antwort"))
                            if !s.fremdsprache {
                                #expect(b.rückmeldeteile.isEmpty)
                                continue
                            }
                            fremd.insert(s.code)
                            let sprache: Reisefach = s.zielsprache == true ? s.fach : .deutsch
                            let teile = b.rückmeldeteile
                            #expect(teile.contains(Sprachstück(text: s.antworten[s.richtig], fach: sprache)))
                            #expect(!teile.contains { $0.text == "Gewählt wurde" })
                            for v in s.varianten ?? [] {
                                #expect(teile.contains(Sprachstück(text: v, fach: sprache)))
                            }
                            var auswahl = h
                            try setze(&auswahl, id, .auswahlV2(vertauscht: true))
                            try setze(&auswahl, id, .abgeben(.wahl(1 - i)))
                            let w = try #require(auswahl.stationen.letzter(k, s.code))
                            let ton = w.rückmeldeteile
                            let index = try #require(ton.firstIndex { $0.text == "Gewählt wurde" })
                            try #require(ton.indices.contains(index + 1))
                            #expect(ton[index + 1] == Sprachstück(text: s.antworten[i], fach: sprache))
                        }
                    }
                }
            }
        }
        #expect(codes.count == 1_405 && geändert.count == 160 && fremd.count == 248)
    }

    @Test func uebersetzungenUndZitateMitEigenerStimme() throws {
        let proben: [(String, String, String, Reisefach)] = [
            ("FS1E.1.C.1.a", "beispiel", "Bring bitte drei Bälle in die Turnhalle. Wir brauchen sie für unser Spiel.", .deutsch),
            ("FS1F.1.C.1.a", "beispiel", "Bring am Dienstag bitte ein Buch und ein Lineal mit.", .deutsch),
            ("FS1F.1.C.1.a", "pruefen", "Bring am Montag ein Buch mit.", .deutsch),
            ("FS2E.1.C.1.a", "beispiel", "Bringt bitte eine Flasche Wasser mit. Wir singen heute draussen, weil die Halle geschlossen ist.", .deutsch),
            ("FS1E.5.B.1.a", "frage", "Du bist dran", .deutsch),
            ("FS1F.3.B.1.a", "wissen", "Hier ist", .deutsch),
            ("FS1F.3.B.1.b", "wissen", "ich mag", .deutsch),
            ("FS1F.5.B.1.a", "wissen", "ich möchte", .deutsch),
            ("FS1F.5.D.1.a", "wissen", "ich trage nicht", .deutsch),
            ("FS1F.5.D.1.a", "frage", "Ich trage den Mantel nicht", .deutsch),
            ("FS2E.5.D.1.a", "frage", "Wir sind müde", .deutsch),
            ("FS2E.3.C.1.a", "wissen", "Plus lentement, s’il vous plaît", .franzoesisch),
            ("FS2F.3.C.1.a", "wissen", "two apples, please", .englisch)
        ]
        for (code, feld, zitat, sprache) in proben {
            let s = try #require(Lernstation.finden(code))
            let texte = ["wissen": s.wissen, "beispiel": s.beispiel,
                         "pruefen": s.pruefen, "frage": s.kontrollfrage]
            let text = try #require(texte[feld])
            let teile = Sprachstück.anweisung(text, fach: s.fach)
            #expect(teile.contains(Sprachstück(text: zitat, fach: sprache)))
            #expect(!teile.contains { $0.text == zitat && $0.fach != sprache })
        }
        let fremd = Sprachstück.teilen("«Hier ist» und «voici»", fach: .franzoesisch)
        #expect(fremd.map(\.fach) == [.deutsch, .deutsch, .franzoesisch])
    }

    @Test func alteBegruendungBleibtImAltenVersuchUndNeueBeziehtSichAufDieBilder() throws {
        let s = try #require(Lernstation.finden("NMG.9.2.d"))
        for alt in [false, true] {
            var (h, id) = try start(s, .luzern)
            try setze(&h, id, alt ? .zurFrage : .zurFrageV2)
            try setze(&h, id, .abgeben(.wort(s.richtig)))
            let b = try #require(h.stationen.letzter(.luzern, s.code))
            #expect(b.erklärung.contains("Beide Texte") == alt)
            #expect(b.erklärung.contains("Auf beiden Bildern") != alt)
        }
        let plan = try #require(Lernstation.finden("MI.2.2.f"))
        #expect(plan.antwortgrund.contains("bei 0") && plan.antwortgrund.contains("A auf 4 und B auf 3"))
        let buch = try #require(Lernstation.finden("NMG.1.5.b"))
        #expect(buch.lesen("Vulva") == .umschreibung && buch.lesen("Penis") == .umschreibung)
    }

    @Test func lehrplanverzeichnisUndNeuesBlattZeigenDieselbeFrage() throws {
        for ort in Reisekanton.allCases {
            let register = try #require(Werkstattregister(ort))
            var gesehen = Set<String>()
            var neu = Array(repeating: 0, count: 6)
            for klasse in 1...6 {
                for fach in ort.fächer(stufe: klasse) {
                    for s in Lernstation.angebot(ort, klasse, fach: fach) {
                        let stelle = try #require(register.zuordnung(s.code))
                        let einmal = gesehen.insert(stelle.code).inserted
                        try #require(einmal && stelle.klasse == klasse && stelle.fach == fach)
                        var (h, id) = try start(s, ort)
                        try setze(&h, id, .zurFrageV2)
                        let seite = try #require(h.stationen.blatt(ort, s.code))
                        #expect(seite.fragestellung == stelle.kontrollfrage)
                        if stelle.kontrollfrage != stelle.frage { neu[klasse - 1] += 1 }
                    }
                }
            }
            #expect(gesehen.count == 1_281)
            let erwartet = ort == .luzern ? [4, 9, 6, 10, 5, 5] : [4, 9, 6, 10, 5, 4]
            #expect(neu == erwartet)
        }
    }

    @Test func deutschhilfenFuerJedeFrageUndBeideKantone() throws {
        let index = Lernstation.deutschhilfen
        #expect(index.count == 148)
        var texte = Set<String>()
        for k in Reisekanton.allCases {
            var jeKlasse = [Int]()
            for klasse in 1...6 {
                let liste = Lernstation.angebot(k, klasse, fach: .deutsch)
                jeKlasse.append(liste.count)
                for s in liste {
                    let t = try #require(index[s.code])
                    #expect(t.gehört(zu: s, frage: s.kontrollfrage))
                    #expect(!t.gehört(zu: s, frage: s.kontrollfrage + "!"))
                    let ersatz = s.denkanstoss(zur: "Neue Frage")
                    #expect(ersatz.0 != t.impuls && ersatz.1 != t.schritt)
                    for text in [t.impuls, t.schritt] {
                        #expect(![s.tipp, s.schritt, s.beispiel, s.pruefen, s.antwortgrund].contains(text))
                        texte.insert(text)
                    }
                    var (h, id) = try start(s, k)
                    try setze(&h, id, .zurFrageV2)
                    for tausch in [false, true] {
                        var wahl = h
                        try setze(&wahl, id, .auswahlV2(vertauscht: tausch))
                        for platz in [0, 1] {
                            var weg = wahl
                            try setze(&weg, id, .abgeben(.wahl(platz)))
                            let b = try #require(weg.stationen.letzter(k, s.code))
                            if b.passt {
                                #expect(b.fragehilfe == nil)
                            } else {
                                let hilfe = try #require(b.fragehilfe)
                                let plan = try #require(weg.stationen.nächsterSchritt(id))
                                #expect(plan.auftrag == t.impuls && plan.weitereHilfe(hilfe) == t.schritt)
                                #expect(hilfe.vergleich == s.antwortgrund)
                                #expect(b.zweiteHilfe == nil)
                            }
                        }
                    }
                }
            }
            #expect(jeKlasse == [35, 30, 22, 20, 21, 20])
        }
        #expect(texte.count == 296)
    }

    @Test func beschaedigteHilfenLiefernKeinenTeilbestand() {
        let zeile = #"{"code":"D.1","frage":"Was?","antworten":["ja","nein"],"richtig":1,"impuls":"Woran?","schritt":"Vergleiche."}"#
        #expect(Lernstation.hinweise("[" + zeile + "]").count == 1)
        for fehler in [zeile, "null", zeile.replacingOccurrences(of: "D.1", with: "D.2")
                            .replacingOccurrences(of: "nein", with: "ja"),
                       zeile.replacingOccurrences(of: "D.1", with: "D.2")
                            .replacingOccurrences(of: ":1,", with: ":2,")] {
            #expect(Lernstation.hinweise("[" + zeile + "," + fehler + "]").isEmpty)
        }
    }

    @Test func buchstabenHoerbarInBeidenReihenfolgenUndErstBeiAuswahl() throws {
        let proben = [
            ("D.5.E.1.d", "A mit zwei Punkten", "E wie Emil"),
            ("D.4.A.1.e", "vor das ganze Wort", "hinter das ganze Wort"),
            ("D.5.E.1.b", "S wie Sonne und dann P", "C wie Clown"),
            ("D.4.F.1.b", "S wie Sonne und T", "C wie Clown")
        ]
        for (code, passt, anders) in proben {
            let s = try #require(Lernstation.finden(code))
            for k in Reisekanton.allCases {
                var (h, id) = try start(s, k)
                try setze(&h, id, .zurFrageV2)
                let frei = try #require(h.stationen.blatt(k, code))
                #expect(frei.sprechfassung(.antwort(0)) == nil && frei.sprechfassung(.antwort(1)) == nil)
                #expect(frei.sprechfassung(.frage) == s.kontrollfrage)
                for tausch in [false, true] {
                    var wahl = h
                    try setze(&wahl, id, .auswahlV2(vertauscht: tausch))
                    let blatt = try #require(wahl.stationen.blatt(k, code))
                    #expect(blatt.sprechfassung(.antwort(-1)) == nil && blatt.sprechfassung(.antwort(2)) == nil)
                    for i in [0, 1] {
                        let trifft = blatt.antworten[i] == s.antworten[s.richtig]
                        let text = try #require(blatt.sprechfassung(.antwort(i)))
                        #expect(text.contains(trifft ? passt : anders))
                        #expect(!text.contains(trifft ? anders : passt))
                        #expect(blatt.vorlesetext(.antwort(i)) == blatt.antworten[i])
                        var weg = wahl
                        try setze(&weg, id, .anfragen(.antwort(i)))
                        try setze(&weg, id, .rückmeldung(1, .gestartet))
                        try setze(&weg, id, .abgeben(.wahl(i)))
                        let b = try #require(weg.stationen.letzter(k, code))
                        #expect(b.passt == trifft && b.erklärungZumHören.contains(passt))
                        #expect(b.erklärungZumHören.contains(anders) == !trifft)
                        #expect(!b.bericht.contains("C wie Clown") && !b.bericht.contains("E wie Emil"))
                    }
                    try setze(&wahl, id, .selbstSchreibenV1)
                    let zu = try #require(wahl.stationen.blatt(k, code))
                    #expect(zu.sprechfassung(.antwort(0)) == nil && zu.sprechfassung(.antwort(1)) == nil)
                    try setze(&wahl, id, .auswahlWiederZeigenV1)
                    let offen = try #require(wahl.stationen.blatt(k, code))
                    #expect(offen.sprechfassung(.antwort(0)) == blatt.sprechfassung(.antwort(0)))
                }
            }
        }
    }

    @Test func schreibweiseNachEigenerAntwortUndImFrueherenHeft() throws {
        let s = try #require(Lernstation.finden("D.5.E.1.d"))
        for neu in [false, true] {
            var (h, id) = try start(s, .bern)
            try setze(&h, id, neu ? .zurFrageV2 : .zurFrage)
            try setze(&h, id, .abgeben(.wort(1 - s.richtig)))
            let b = try #require(h.stationen.letzter(.bern, s.code))
            #expect(!b.passt && !b.erklärungZumHören.contains("Gewählt wurde"))
            if neu {
                #expect(b.andererVorschlag == "Hende")
                #expect(b.andererVorschlagZumHören?.contains("E wie Emil") == true)
                #expect(b.erklärungZumHören.contains("A mit zwei Punkten"))
                #expect(b.fragehilfe?.schritt.contains("kreise das a ein") == true)
            } else {
                #expect(b.andererVorschlagZumHören == nil && b.erklärungZumHören == b.erklärung)
            }
        }
    }
}
