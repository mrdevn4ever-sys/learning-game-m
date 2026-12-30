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
        let v3: Set<String> = [
            "BG.2.C.1.1d", "BS.1.A.1.1d", "BS.1.A.1.2a", "BS.1.A.1.2b", "BS.1.A.1.2c",
            "BS.1.A.1.2e", "BS.1.B.1.1a", "BS.1.B.1.1b", "BS.1.B.1.1c", "BS.1.B.1.1d",
            "BS.1.B.1.2a", "BS.1.B.1.2d", "BS.1.B.1.3d", "BS.1.B.1.3e", "BS.1.C.1.1b",
            "BS.1.C.1.1c", "BS.1.C.1.1d", "BS.2.A.1.4f", "BS.3.C.1.3b", "BS.4.B.1.2b",
            "BS.4.B.1.3c", "BS.4.C.1.1a", "BS.4.C.1.2e", "BS.5.1.2c", "FS1E.4.B.1.b",
            "FS1E.5.F.1.b", "FS1F.1.C.1.a", "MI.1.2.a", "MI.1.2.c", "MI.1.2.d",
            "MI.2.3.g", "MU.1.B.1.1c", "MU.1.B.1.1g", "MU.1.B.1.2b", "MU.3.C.1.b",
            "MU.5.A.1.c", "NMG.3.3.e", "NMG.4.4.1c", "NMG.5.1.f", "NMG.7.4.d",
            "NMG.9.1.c", "NMG.9.2.d"
        ]
        let anlaute: Set<String> = ["D.4.A.1.c", "D.4.F.1.b", "D.5.E.1.b"]
        var alle = Set<String>(), geändert = Set<String>()
        var fragenV3 = Set<String>(), geändertV3 = Set<String>(), neuV4 = Set<String>()
        for k in Reisekanton.allCases {
            var hier = Set<String>()
            for klasse in 1...6 {
                for fach in k.fächer(stufe: klasse) {
                    for s in Lernstation.angebot(k, klasse, fach: fach) {
                        let neu = hier.insert(s.code).inserted
                        try #require(neu)
                        alle.insert(s.kontrollfrage)
                        fragenV3.insert(s.frageV3)
                        if s.frage != s.frageV3 { geändertV3.insert(s.code) }
                        if s.frage != s.kontrollfrage { geändert.insert(s.code) }
                        var (h, id) = try start(s, k)
                        let blatt = try #require(h.stationen.blatt(k, s.code))
                        if anlaute.contains(s.code) {
                            #expect(blatt.frageAufruf == .zurFrageV4 && s.frageV3 != s.kontrollfrage)
                            neuV4.insert(s.code)
                        } else {
                            #expect(blatt.frageAufruf == .zurFrageV3 && s.frageV3 == s.kontrollfrage)
                            try setze(&h, id, .zurFrageV4, ok: false)
                        }
                        try setze(&h, id, blatt.frageAufruf)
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
                                if beleg.passt {
                                    #expect(beleg.fragehilfe == nil)
                                } else {
                                    let hilfe = try #require(beleg.fragehilfe)
                                    let t = try #require(s.fragenhinweis)
                                    let plan = try #require(weg.stationen.nächsterSchritt(id))
                                    #expect(plan.auftrag == t.impuls && plan.weitereHilfe(hilfe) == t.schritt)
                                    #expect(hilfe.vergleich == s.antwortgrund)
                                }
                                #expect(beleg.erklärung.contains("Gewählt wurde «" + wort + "»."))
                                #expect(beleg.bericht.contains("\n" + b.fragestellung + "\n"))
                            }
                        }
                    }
                }
            }
            #expect(hier.count == 1_281)
        }
        #expect(fragenV3.count == 1_405 && geändertV3.count == 42 && geändertV3 == v3)
        #expect(neuV4 == anlaute && neuV4.count == 3)
        #expect(alle.count == 1_405 && geändert.count == 45 && geändert == v3.union(anlaute))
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
                        try setze(&h, id, .zurFrageV3)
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
        #expect(codes.count == 1_405 && geändert.count == 168 && fremd.count == 248)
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
            var früher = Array(repeating: 0, count: 6)
            for klasse in 1...6 {
                for fach in ort.fächer(stufe: klasse) {
                    for s in Lernstation.angebot(ort, klasse, fach: fach) {
                        let stelle = try #require(register.zuordnung(s.code))
                        let einmal = gesehen.insert(stelle.code).inserted
                        try #require(einmal && stelle.klasse == klasse && stelle.fach == fach)
                        var (h, id) = try start(s, ort)
                        let offen = try #require(h.stationen.blatt(ort, s.code))
                        try setze(&h, id, offen.frageAufruf)
                        let seite = try #require(h.stationen.blatt(ort, s.code))
                        if stelle.frageV3 != stelle.frage { früher[klasse - 1] += 1 }
                        #expect(seite.fragestellung == stelle.kontrollfrage)
                        if stelle.kontrollfrage != stelle.frage { neu[klasse - 1] += 1 }
                    }
                }
            }
            #expect(gesehen.count == 1_281)
            let erwartet = ort == .luzern ? [4, 10, 7, 10, 5, 5] : [4, 10, 7, 10, 5, 4]
            #expect(früher == erwartet)
            let heute = ort == .luzern ? [5, 12, 7, 10, 5, 5] : [5, 12, 7, 10, 5, 4]
            #expect(neu == heute)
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
                    #expect(t.gehört(zu: s, frage: s.frageV3))
                    #expect(!t.gehört(zu: s, frage: s.frageV3 + "!"))
                    let ersatz = s.denkanstoss(zur: "Neue Frage")
                    #expect(ersatz.0 != t.impuls && ersatz.1 != t.schritt)
                    for text in [t.impuls, t.schritt] {
                        #expect(![s.tipp, s.schritt, s.beispiel, s.pruefen, s.antwortgrund].contains(text))
                        texte.insert(text)
                    }
                    var (h, id) = try start(s, k)
                    try setze(&h, id, .zurFrageV3)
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

    @Test func anlauteVorDerAntwortOhneZielwortUndMitAlterSchreibweise() throws {
        let fälle = [
            ("D.4.A.1.c", 1, "Nase", "N", "M", "Nest", "Mond"),
            ("D.4.F.1.b", 2, "Stern", "St", "Scht", "S wie Sonne und T", "C wie Clown"),
            ("D.5.E.1.b", 2, "Spiel", "Sp", "Schp", "S wie Sonne und dann P", "C wie Clown")
        ]
        #expect(Set(Lernstation.anlauthilfen.keys) == Set(fälle.map { $0.0 }))
        for (code, klasse, wort, richtig, anders, ton, gegenton) in fälle {
            let s = try #require(Lernstation.finden(code))
            let alt = try #require(Lernstation.deutschhilfen[code])
            let t = try #require(s.anlauthilfe)
            #expect(s.klasse == klasse && s.frageV2 == s.frage && s.frageV3 == s.frage)
            #expect(s.frage.contains(wort) && alt.gehört(zu: s, frage: s.frage))
            #expect(t.gehört(zu: s, frage: s.kontrollfrage) && !t.gehört(zu: s, frage: s.frage))
            #expect(t.impuls != alt.impuls && t.schritt != alt.schritt && t.impuls.hasSuffix("?"))
            for text in [t.frage, t.impuls, t.schritt] {
                #expect(!text.lowercased().contains(wort.lowercased()))
                #expect(!text.contains(s.antworten[s.richtig]))
            }
            #expect(s.deutschhilfe(zur: t.frage + "!") == nil)
            #expect(s.lesen(richtig) == .wort(s.richtig))
            #expect(s.lesen(anders) == .wort(1 - s.richtig))
            for k in Reisekanton.allCases {
                for fassung: Schritt in [.zurFrage, .zurFrageV2, .zurFrageV3, .zurFrageV4] {
                    var (h, id) = try start(s, k)
                    let soll = fassung == .zurFrageV4 ? t : alt
                    try setze(&h, id, fassung)
                    try setze(&h, id, .zurück)
                    let pause = try #require(h.stationen.blatt(k, code))
                    #expect(pause.frageAufruf == fassung)
                    if fassung != .zurFrageV4 { try setze(&h, id, .zurFrageV4, ok: false) }
                    try setze(&h, id, pause.frageAufruf)
                    let frei = try #require(h.stationen.blatt(k, code))
                    #expect(frei.fragestellung == soll.frage && frei.sprechfassung(.frage) == soll.frage)
                    #expect(frei.sprechfassung(.antwort(0)) == nil && frei.sprechfassung(.antwort(1)) == nil)
                    for eingabe in [richtig, anders] {
                        var weg = h
                        let e = try #require(s.lesen(eingabe))
                        try setze(&weg, id, .abgeben(e))
                        let b = try #require(weg.stationen.letzter(k, code))
                        #expect(b.passt == (eingabe == richtig))
                        #expect(b.bericht.contains("\n" + soll.frage + "\n") && b.erklärung.contains(s.warum))
                        if !b.passt {
                            let hilfe = try #require(b.fragehilfe)
                            #expect(hilfe.impuls == soll.impuls && hilfe.schritt == soll.schritt)
                        }
                    }
                    for tausch in [false, true] {
                        var wahl = h
                        try setze(&wahl, id, .auswahlV2(vertauscht: tausch))
                        let b = try #require(wahl.stationen.blatt(k, code))
                        for platz in [0, 1] {
                            let i = tausch ? 1 - platz : platz
                            let gehört = try #require(b.sprechfassung(.antwort(platz)))
                            if fassung == .zurFrage {
                                #expect(gehört == s.antworten[i])
                            } else {
                                #expect(gehört.contains(i == s.richtig ? ton : gegenton))
                            }
                        }
                    }
                }
            }
        }
    }

    @Test func anlautNachNeuladenErstImNeuenVersuchUmstellen() throws {
        for code in ["D.4.A.1.c", "D.4.F.1.b", "D.5.E.1.b"] {
            let basis = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
            defer { try? FileManager.default.removeItem(at: basis) }
            func ort() throws -> Reisespeicher {
                try Reisespeicher(basis: basis, profileID: "hase", prüfsumme: { String($0.count) })
            }
            var h = Lernreise()
            let s = try #require(Lernstation.finden(code))
            func sende(_ a: Lernreise.Aktion) throws {
                let vor = h
                let ok = h.anwenden(a, zeit: 100)
                try #require(ok)
                try ort().speichern(h, nach: vor)
                let geladen = try ort().laden()
                try #require(geladen == h)
                h = geladen
            }
            try sende(.profil(.bern, s.klasse))
            for n in 1...2 {
                let id = ID(code, .bern, n)
                try sende(.stationV1(id, .öffnen))
                let start = try #require(h.stationen.blatt(.bern, code))
                #expect(start.frageAufruf == .zurFrageV4)
                let fassung: Schritt = n == 1 ? .zurFrageV3 : start.frageAufruf
                try sende(.stationV1(id, fassung))
                try sende(.stationV1(id, .zurück))
                let pause = try #require(h.stationen.blatt(.bern, code))
                #expect(pause.frageAufruf == fassung)
                try sende(.stationV1(id, pause.frageAufruf))
                try sende(.stationV1(id, .abgeben(.wort(1 - s.richtig))))
                let plan = try #require(h.stationen.nächsterSchritt(id))
                #expect(plan.weg == .hinweis)
            }
            let hefte = try ort().laden().stationen.belege
            try #require(hefte.count == 2)
            #expect(hefte[0].blatt.fragestellung == s.frageV3)
            #expect(hefte[1].blatt.fragestellung == s.kontrollfrage)
            #expect(hefte[0].fragehilfe?.impuls == Lernstation.deutschhilfen[code]?.impuls)
            #expect(hefte[1].fragehilfe?.impuls == s.anlauthilfe?.impuls)
        }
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
                #expect(frei.sprechfassung(.frage) == s.frageV2)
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

    @Test func fremdsprachenNachKantonKlasseUndFrage() throws {
        let index = Lernstation.sprachhilfen
        var gefunden = Set<String>(), texte = Set<String>()
        for k in Reisekanton.allCases {
            for fach in [Reisefach.englisch, .franzoesisch] {
                var jeKlasse = [Int]()
                for klasse in 1...6 {
                    let liste = Lernstation.angebot(k, klasse, fach: fach)
                    jeKlasse.append(liste.count)
                    for s in liste {
                        let t = try #require(index[s.code])
                        let neu = gefunden.insert(s.code).inserted
                        #expect(neu && t.gehört(zu: s, frage: s.kontrollfrage))
                        let ersatz = s.denkanstoss(zur: s.kontrollfrage + "?")
                        #expect(ersatz.0 != t.impuls && ersatz.1 != t.schritt)
                        let aktuell = s.denkanstoss(zur: s.kontrollfrage)
                        #expect(aktuell.0 == t.impuls && aktuell.1 == t.schritt)
                        for text in [t.impuls, t.schritt] {
                            texte.insert(text)
                            #expect(![s.tipp, s.schritt, s.beispiel, s.pruefen, s.antwortgrund].contains(text))
                            let stücke = Sprachstück.anweisung(text, fach: fach)
                            #expect(stücke.contains { $0.fach == .deutsch })
                            #expect(stücke.contains { $0.fach == fach } == text.contains("«"))
                        }
                    }
                }
                if k == .luzern {
                    #expect(jeKlasse == (fach == .englisch ? [0, 0, 21, 21, 8, 12] : [0, 0, 0, 0, 36, 26]))
                } else {
                    #expect(jeKlasse == (fach == .englisch ? [0, 0, 0, 0, 34, 28] : [0, 0, 20, 22, 10, 10]))
                }
            }
        }
        #expect(gefunden.count == 248 && gefunden == Set(index.keys))
        #expect(texte.count == 496)
    }

    @Test func wiederholterSprachfehlerMitPlatzwechselUndFreierAntwort() throws {
        for k in Reisekanton.allCases {
            for klasse in 3...6 {
                for fach in [Reisefach.englisch, .franzoesisch] {
                    for s in Lernstation.angebot(k, klasse, fach: fach) {
                        let t = try #require(Lernstation.sprachhilfen[s.code])
                        var (h, id) = try start(s, k)
                        for i in 1...4 {
                            if i > 1 {
                                id = ID(s.code, k, i)
                                try vorbereiten(&h, id, s)
                            }
                            try setze(&h, id, .zurFrageV3)
                            if i <= 2 {
                                try setze(&h, id, .auswahlV2(vertauscht: i == 2))
                                try setze(&h, id, .abgeben(.wahl(i == 1 ? 1 - s.richtig : s.richtig)))
                            } else {
                                let wort = s.antworten[i == 3 ? 1 - s.richtig : s.richtig]
                                let eingabe = try #require(s.lesen(wort))
                                try setze(&h, id, .abgeben(eingabe))
                            }
                            let b = try #require(h.stationen.letzter(k, s.code))
                            if i == 4 {
                                #expect(b.passt && b.fragehilfe == nil)
                                continue
                            }
                            let hilfe = try #require(b.fragehilfe)
                            let plan = try #require(h.stationen.nächsterSchritt(id))
                            #expect(plan.auftrag == [t.impuls, t.schritt, s.antwortgrund][i - 1])
                            #expect(plan.grund.contains("dieselbe Antwort") == (i == 2))
                            if i == 1 { #expect(plan.weitereHilfe(hilfe) == t.schritt) }
                            #expect((b.andererVorschlag == nil) == (i != 3))
                        }
                    }
                }
            }
        }
    }

    @Test func fremdeSchreibweisenErstBeiSichtbarerWahlUndInDerAufloesung() throws {
        let proben: [(String, String, String)] = [
            ("FS1E.5.E.1.a", "L, T", "L, L"),
            ("FS1E.5.E.1.b", "Question mark", "Full stop"),
            ("FS1F.5.E.1.a", "L, A, I, T", "accent aigu"),
            ("FS1F.5.E.1.b", "Point d’interrogation", "Point d’exclamation"),
            ("FS1F.5.E.2.a", "V, E accent", "B, E accent"),
            ("FS1F.5.E.2.b", "apostrophe", "espace"),
            ("FS2E.5.E.1.a", "space", "W, B"),
            ("FS2E.5.E.1.b", "Full stop", "Question mark"),
            ("FS2E.5.E.2.a", "W, H, O", "H, O, W"),
            ("FS2E.5.E.2.b", "V, E", "R, E"),
            ("FS2F.5.E.1.a", "trait d’union", "C, O, R"),
            ("FS2F.5.E.1.b", " Point.", "Point d’interrogation"),
            ("FS2F.5.E.2.a", "cédille, A", "cédille, O")
        ]
        for (code, a, b) in proben {
            let s = try #require(Lernstation.finden(code))
            let k: Reisekanton = code.hasPrefix("FS1E") || code.hasPrefix("FS2F") ? .luzern : .bern
            var (h, id) = try start(s, k)
            try setze(&h, id, .zurFrageV2)
            let frei = try #require(h.stationen.blatt(k, code))
            #expect(frei.sprechfassung(.antwort(0)) == nil && frei.sprechfassung(.antwort(1)) == nil)
            for tausch in [false, true] {
                var wahl = h
                try setze(&wahl, id, .auswahlV2(vertauscht: tausch))
                let blatt = try #require(wahl.stationen.blatt(k, code))
                for i in [0, 1] {
                    let j = tausch ? 1 - i : i
                    let ton = try #require(blatt.sprechfassung(.antwort(i)))
                    #expect(ton.hasPrefix(s.antworten[j]) && ton.contains(j == 0 ? a : b))
                    #expect(!ton.contains(j == 0 ? b : a))
                    #expect(blatt.vorlesetext(.antwort(i)) == s.antworten[j])
                    #expect(blatt.passage(.antwort(i))?.fach == s.fach)
                    var weg = wahl
                    try setze(&weg, id, .abgeben(.wahl(i)))
                    let beleg = try #require(weg.stationen.letzter(k, code))
                    #expect(beleg.passt == (j == s.richtig))
                    #expect(beleg.erklärungZumHören.contains(ton))
                    #expect(!beleg.bericht.contains(ton))
                    #expect(beleg.passendeAntwortZumHören.contains(s.richtig == 0 ? a : b))
                    let teile = beleg.hörbareRückmeldeteile
                    #expect(teile.contains { $0.text == ton && $0.fach == s.fach })
                    #expect(teile.contains { $0.text == beleg.passendeAntwortZumHören && $0.fach == s.fach })
                    #expect(!beleg.rückmeldeteile.contains { $0.text == ton })
                }
                try setze(&wahl, id, .selbstSchreibenV1)
                let zu = try #require(wahl.stationen.blatt(k, code))
                #expect(zu.sprechfassung(.antwort(0)) == nil && zu.sprechfassung(.antwort(1)) == nil)
            }
        }
    }

    @Test func franzoesischeZeichenInEigenerEingabeUndAlterFrage() throws {
        let s = try #require(Lernstation.finden("FS1F.5.E.1.b"))
        #expect(s.lesen("On part demain") == nil)
        #expect(s.lesen("On part demain?") == .wort(s.richtig))
        #expect(s.lesen("On part demain !") == .wort(1 - s.richtig))
        for neu in [true, false] {
            var (h, id) = try start(s, .bern)
            try setze(&h, id, neu ? .zurFrageV2 : .zurFrage)
            let e = try #require(s.lesen("On part demain!"))
            try setze(&h, id, .abgeben(e))
            let b = try #require(h.stationen.letzter(.bern, s.code))
            #expect(!b.passt && !b.erklärungZumHören.contains("Gewählt wurde"))
            #expect(b.erklärungZumHören.contains("Point d’interrogation") == neu)
            #expect((b.andererVorschlagZumHören?.contains("Point d’exclamation") == true) == neu)
            #expect((b.hörbareRückmeldeteile != b.rückmeldeteile) == neu)
        }
    }

    @Test func alleKontrollfragenHabenZweiPassendeHinweise() throws {
        let indexe = [
            Lernstation.rechenhilfen, Lernstation.deutschhilfen, Lernstation.sprachhilfen,
            Lernstation.bildhilfen, Lernstation.werkhilfen, Lernstation.bewegungshilfen,
            Lernstation.naturhilfen, Lernstation.medienhilfen, Lernstation.musikhilfen
        ]
        #expect(indexe.map { $0.count } == [181, 148, 248, 78, 64, 166, 351, 41, 128])
        let codes = Set(indexe.flatMap { $0.keys })
        var gefunden = Set<String>(), texte = Set<String>()
        for k in Reisekanton.allCases {
            var hier = Set<String>()
            for klasse in 1...6 {
                for fach in k.fächer(stufe: klasse) {
                    for s in Lernstation.angebot(k, klasse, fach: fach) {
                        let neu = hier.insert(s.code).inserted
                        try #require(neu)
                        let t = try #require(s.fragenhinweis)
                        let aktuell = s.denkanstoss(zur: s.kontrollfrage)
                        #expect(t.gehört(zu: s, frage: s.kontrollfrage))
                        #expect(aktuell.0 == t.impuls && aktuell.1 == t.schritt)
                        let alt = s.denkanstoss(zur: s.kontrollfrage + "!")
                        #expect(alt.0 != t.impuls && alt.1 != t.schritt)
                        if gefunden.insert(s.code).inserted {
                            for text in [t.impuls, t.schritt] {
                                texte.insert(text)
                                #expect(![s.tipp, s.schritt, s.beispiel, s.pruefen, s.antwortgrund].contains(text))
                            }
                        }
                    }
                }
            }
            #expect(hier.count == 1_281)
        }
        #expect(gefunden == codes && gefunden.count == 1_405)
        #expect(texte.count == 2_810)
    }

    @Test func vertauschteQuellantwortenUndGeaenderterSchluesselSperrenHinweise() throws {
        for index in [Lernstation.bildhilfen, Lernstation.werkhilfen, Lernstation.bewegungshilfen,
                      Lernstation.naturhilfen, Lernstation.medienhilfen, Lernstation.musikhilfen] {
            for t in index.values {
                let s = try #require(Lernstation.finden(t.code))
                func geändert(_ code: String, _ antworten: [String], _ richtig: Int) -> Lernstation.Fragenhinweis {
                    .init(code: code, frage: t.frage, impuls: t.impuls, schritt: t.schritt,
                          antworten: antworten, richtig: richtig)
                }
                let andere = 1 - t.richtig
                let falsch = [
                    geändert(t.code + ".x", t.antworten, t.richtig),
                    geändert(t.code, t.antworten, andere),
                    geändert(t.code, Array(t.antworten.reversed()), andere),
                    geändert(t.code, [t.antworten[0] + "!", t.antworten[1]], t.richtig),
                    geändert(t.code, [t.antworten[0], t.antworten[1] + "!"], t.richtig)
                ]
                for probe in falsch {
                    #expect(!probe.gehört(zu: s, frage: s.kontrollfrage))
                }
            }
        }
    }

    @Test func fachhilfenBeiWiederholungVomEigenenWortZurWahl() throws {
        var anzahl = 0
        let fächer: [Reisefach] = [.gestalten, .technik, .sport, .nmg, .informatik, .musik]
        for k in Reisekanton.allCases {
            for klasse in 1...6 {
                for fach in fächer {
                    let s = try #require(Lernstation.angebot(k, klasse, fach: fach).first)
                    let t = try #require(s.fragenhinweis)
                    var (h, id) = try start(s, k)
                    for n in 1...4 {
                        if n > 1 {
                            id = ID(s.code, k, n)
                            try vorbereiten(&h, id, s)
                        }
                        try setze(&h, id, .zurFrageV3)
                        if n == 1 || n == 4 {
                            let wort = s.antworten[n == 4 ? s.richtig : 1 - s.richtig]
                            let e = try #require(s.lesen(wort))
                            try setze(&h, id, .abgeben(e))
                        } else {
                            try setze(&h, id, .auswahlV2(vertauscht: n == 3))
                            try setze(&h, id, .abgeben(.wahl(n == 3 ? s.richtig : 1 - s.richtig)))
                        }
                        let b = try #require(h.stationen.letzter(k, s.code))
                        if n == 4 {
                            #expect(b.passt && b.fragehilfe == nil)
                            continue
                        }
                        let hilfe = try #require(b.fragehilfe)
                        let plan = try #require(h.stationen.nächsterSchritt(id))
                        #expect(plan.auftrag == [t.impuls, t.schritt, s.antwortgrund][n - 1])
                        let zusatz = [t.schritt, t.impuls, t.impuls + " " + t.schritt]
                        #expect(plan.weitereHilfe(hilfe) == zusatz[n - 1])
                        #expect((b.andererVorschlag != nil) == (n == 1))
                    }
                    anzahl += 1
                }
            }
        }
        #expect(anzahl == 72)
    }

    @Test func ersteFrageBestimmtVergleichUndHilfenAuchNachWechsel() throws {
        let früher: [(String, String, String, String)] = [
            ("BS.1.A.1.2c", "Was pocht bei Tim nicht mehr so schnell?",
             "Zeichne eine Reihe für Herzschläge und eine für Atemzüge. In welcher Reihe werden die Abstände jetzt grösser?",
             "Tims Herz pocht weniger stark. Sein Atem hat sich noch nicht verändert."),
            ("D.3.B.1.a", "Bei welchem Satz spürst du, wie es dem Kind geht?",
             "Beide Kinder sitzen im Zug. Suche ein Wort für das Gefühl im Bauch.",
             "«Aufgeregt» nennt ein Gefühl. «Im Zug» sagt, wo das Kind ist."),
            ("MA.1.B.1.f", "Wie viele Marken gehören in eine volle Reihe?",
             "Zähle von 6 aus in Sechserschritten bis 30. Mache schon bei der ersten 6 einen Strich und danach bei jeder vollen Reihe einen weiteren.",
             "Fünf Reihen mit je sechs Marken ergeben 30. Bei vier gleich langen Reihen zu sieben blieben zwei Marken übrig."),
            ("MU.1.B.1.2b", "Wie viele Wörter stehen vor «bellt»?",
             "Schreibe die drei Wörter unter drei Zahlen. Lass unter der Vier Platz für die Pause.",
             "«Der» und «Hund» brauchen je einen Schlag. Für «bellt» bleibt der dritte vor der Pause."),
            ("NMG.6.1.c", "Reichen jedem Kind seine eigenen acht Minuten?",
             "Zeichne für jedes Kind acht Minutenkästchen. Trage Alis neun und Beas sieben Minuten getrennt ein. Wo fehlt Platz?",
             "Ali braucht neun Minuten und hat nur acht. Bea hätte noch eine Minute Zeit und könnte eine kurze Aufgabe von Ali übernehmen."),
            ("NMG.9.3.g", "Welchen Eindruck sollen die vollen Marktstände heute vermitteln?",
             "Vergleiche den Wunsch des Vereins mit den ausgewählten Bildern. Könnten Fotos von weniger vollen Tagen fehlen?",
             "Die Auswahl zeigt belebte Tage. Über alle anderen Tage gibt sie keine Auskunft."),
            ("FS1F.6.B.1.a", "Welche Aussage verrät dir, wie sich jemand beim Hören fühlt?",
             "Stell dir vor, du hörst den Refrain. Achte darauf, welcher Satz etwas über die Lust zum Mitsingen erzählt.",
             "Du sagst, dass der Refrain dir Mut macht. So erfahren die anderen, wie das Lied auf dich wirkt."),
            ("FS2E.6.C.1.c", "Möchtest du Gemüse und Gewürze oder eine Uhrzeit als Antwort hören?",
             "Stell dir vor, jemand antwortet «Carrots and onions». Passt das zu einer Frage mit «What» oder mit «When»?",
             "«put in» fragt hier nach dem Inhalt. «When» zielt auf den Zeitpunkt."),
        ]
        var geprüft = 0
        for (code, impuls, schritt, grund) in früher {
            let s = try #require(Lernstation.finden(code))
            let t = try #require(s.fragenhinweis)
            let k: Reisekanton = code.hasPrefix("FS") ? .bern : .luzern
            #expect(s.kontrollfrage != s.frage || s.antwortgrund != grund || t.impuls != impuls || t.schritt != schritt)
            for version: Schritt in [.zurFrage, .zurFrageV2, .zurFrageV3] {
                var (h, id) = try start(s, k)
                let neu = version == .zurFrageV3
                let frage = neu ? s.kontrollfrage : s.frage
                try setze(&h, id, version)
                try setze(&h, id, .zurFrageV3, ok: false)
                try setze(&h, id, .zurück)
                try setze(&h, id, neu ? .zurFrageV2 : .zurFrageV3)
                let blatt = try #require(h.stationen.blatt(k, code))
                #expect(blatt.fragestellung == frage)
                try setze(&h, id, .auswahlV2(vertauscht: true))
                try setze(&h, id, .abgeben(.wahl(s.richtig)))
                let b = try #require(h.stationen.letzter(k, code))
                let hilfe = try #require(b.fragehilfe)
                #expect(!b.passt && b.bericht.contains("\n" + frage + "\n"))
                #expect(hilfe.impuls == (neu ? t.impuls : impuls))
                #expect(hilfe.schritt == (neu ? t.schritt : schritt))
                let vergleich = neu ? s.antwortgrund : (version == .zurFrageV2 ? grund : s.warum)
                #expect(hilfe.vergleich == vergleich && b.erklärung.contains(vergleich))
                geprüft += 1
            }
        }
        #expect(geprüft == 24)
    }

    @Test func alteUndNeueMusikfrageImGleichenGespeichertenHeft() throws {
        let basis = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: basis) }
        func ort() throws -> Reisespeicher {
            try Reisespeicher(basis: basis, profileID: "hase", prüfsumme: { String($0.count) })
        }
        var h = Lernreise()
        let s = try #require(Lernstation.finden("MU.1.B.1.2b"))
        func spiel(_ a: Lernreise.Aktion) throws {
            let vor = h
            let ok = h.anwenden(a, zeit: 100)
            try #require(ok)
            try ort().speichern(h, nach: vor)
            let geladen = try ort().laden()
            try #require(geladen == h)
            h = geladen
        }
        try spiel(.profil(.luzern, s.klasse))
        for n in 1...2 {
            let id = ID(s.code, .luzern, n)
            for zug: Schritt in [.öffnen, .musik(.auslassen), n == 1 ? .zurFrageV2 : .zurFrageV3,
                                 .zurück, .zurFrageV3, .auswahlV2(vertauscht: false),
                                 .abgeben(.wahl(1 - s.richtig))] {
                try spiel(.stationV1(id, zug))
            }
            // Die erneute Begegnung mit anderem Wortlaut beginnt wieder beim ersten Hinweis.
            let plan = try #require(h.stationen.nächsterSchritt(id))
            #expect(plan.weg == .hinweis)
        }
        let hefte = try ort().laden().stationen.belege
        try #require(hefte.count == 2)
        #expect(hefte[0].blatt.fragestellung == s.frage)
        #expect(hefte[1].blatt.fragestellung.contains("ein Wort pro Schlag"))
        #expect(hefte[0].erklärung.contains(s.warum))
        #expect(hefte[1].erklärung.contains("Auf Schlag vier bleibst du still."))
    }
}
