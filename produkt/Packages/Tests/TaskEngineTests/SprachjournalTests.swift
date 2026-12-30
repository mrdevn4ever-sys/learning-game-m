import Foundation
import Testing
@testable import TaskEngine

struct SprachjournalTests {
    @Test func erstvergleicheMuessenInDerLaufendenRundeBestaetigtSein() throws {
        let s = try #require(Sprachmittlung.angebot(.franzoesisch, klasse: 6, kanton: .luzern))
        for maske in 0...3 {
            var r = try #require(Nachrichtenrunde(s))
            var j = Sprachjournal()
            var anfang: Int?
            for nr in 0...1 {
                #expect(j.bestätigt(r, ab: anfang, ort: .luzern, klasse: 6))
                r.mitlesen()
                if maske & (1 << nr) == 0 {
                    r.zeigen()
                } else {
                    let text = r.aktuell.beispiel
                    let wert = r.prüfen(text)
                    let v = try #require(wert)
                    if anfang == nil { anfang = j.einträge.count }
                    #expect(!j.bestätigt(r, ab: nil, ort: .luzern, klasse: 6))
                    #expect(!j.bestätigt(r, ab: anfang, ort: .luzern, klasse: 6))
                    let k = j.einträge.count + 1
                    let ok = j.eintragen(.nachricht(s.id, nr, v), ort: .luzern, klasse: 6, nummer: k, zeit: 100)
                    try #require(ok)
                    #expect(j.bestätigt(r, ab: anfang, ort: .luzern, klasse: 6))
                    #expect(!j.bestätigt(r, ab: anfang, ort: .bern, klasse: 6))
                    #expect(!j.bestätigt(r, ab: anfang, ort: .luzern, klasse: 5))
                    _ = r.prüfen("Andere Worte")
                }
                #expect(j.bestätigt(r, ab: anfang, ort: .luzern, klasse: 6))
                if nr == 0 { r.weiter() }
            }
            #expect(j.einträge.count == maske.nonzeroBitCount)
            r.wiederholen()
            #expect(j.bestätigt(r, ab: nil, ort: .luzern, klasse: 6))
            #expect(!j.bestätigt(r, ab: 0, ort: .luzern, klasse: 6))
        }
    }

    @Test func andererEintragOderFruehererTrefferGiltNichtAlsBestaetigung() throws {
        let s = try #require(Sprachmittlung.angebot(.englisch, klasse: 6, kanton: .luzern))
        var r = try #require(Nachrichtenrunde(s))
        r.mitlesen()
        let text = r.aktuell.beispiel
        let wert = r.prüfen(text)
        let v = try #require(wert)
        var j = Sprachjournal()
        for (i, nr) in [0, 1, 0].enumerated() {
            let ok = j.eintragen(.nachricht(s.id, nr, v), ort: .luzern, klasse: 6, nummer: i + 1, zeit: 100)
            try #require(ok)
            #expect(j.bestätigt(r, ab: i, ort: .luzern, klasse: 6) == (nr == 0))
            #expect(j.bestätigt(r, ab: 0, ort: .luzern, klasse: 6) == (i == 0))
            for start in [Int.min, -1, i + 1, Int.max] {
                #expect(!j.bestätigt(r, ab: start, ort: .luzern, klasse: 6))
            }
        }
    }

    @Test func wiederholungNachOeffnenOhneAbgabeBleibtImBerichtErkennbar() throws {
        let s = try #require(Sprachmittlung.angebot(.franzoesisch, klasse: 6, kanton: .luzern))
        var r = try #require(Nachrichtenrunde(s))
        r.zeigen()
        r.weiter()
        r.mitlesen()
        let zweite = r.aktuell.beispiel
        _ = r.prüfen(zweite)
        r.wiederholen()
        var j = Sprachjournal()
        for i in 0...1 {
            r.mitlesen()
            let muster = r.aktuell.beispiel
            let ergebnis = r.prüfen(muster)
            let v = try #require(ergebnis)
            let a = Sprachjournal.Inhalt.nachricht(s.id, i, v)
            let ok = j.eintragen(a, ort: .luzern, klasse: 6, nummer: i + 1, zeit: 100)
            try #require(ok)
            let z = try #require(j.einträge.last)
            #expect(z.bericht.contains("Erster Vergleich dieser Runde"))
            #expect(z.bericht.contains("Beispiel geöffnet.") == (i == 0))
            let daten = try JSONEncoder().encode(a)
            let kopie = try JSONDecoder().decode(Sprachjournal.Inhalt.self, from: daten)
            #expect(kopie == a)
            if i == 0 { r.weiter() }
        }
        #expect(j.einträge.count == 2)
    }

    @Test func diktatErsetztKeineNachricht() throws {
        let s = try #require(Sprachmittlung.angebot(.englisch, klasse: 6, kanton: .luzern))
        var r = try #require(Nachrichtenrunde(s))
        r.mitlesen()
        let text = r.aktuell.beispiel
        let ergebnis = r.prüfen(text)
        let wert = try #require(ergebnis)
        var j = Sprachjournal()
        let ok = j.eintragen(.nachricht(s.id, 0, wert), ort: .luzern, klasse: 6, nummer: 1, zeit: 100)
        try #require(ok)
        let stand = j
        var l = Lückenrunde(try #require(Lückensatz.finden("FS1E.1.A.1.a")))
        l.zeigen()
        var d = try #require(Satzdiktat.nach(l))
        d.lesen()
        let beispiel = d.hörtext
        d.prüfen(beispiel)
        #expect(d.ende == .mitLesen && j == stand && r.erste == wert)
    }

    @Test func zweiRichtungenInAllenKlassenMitFaelligkeitUndZeitwechsel() throws {
        try #require(!Lernstation.fremd.isEmpty)
        for s in Lernstation.fremd {
            let ort = try #require(s.kanton)
            let anders: Reisekanton = ort == .luzern ? .bern : .luzern
            for r in Sprachjournal.Richtung.allCases {
                let zweite: Sprachjournal.Richtung = r == .schreiben ? .verstehen : .schreiben
                #expect(r.vergleich(r.erwartung(s), mit: s) == .gleich)
                #expect(r.vergleich(" \n", mit: s) == nil)
                #expect(r.vergleich(String(repeating: "w", count: 601), mit: s) == nil)
                #expect(r.vergleich("Etwas ganz anderes.", mit: s) == .offen)
                var h = Lernreise()
                let a = Sprachjournal.Inhalt.karte(s.code, r, .gleich)
                h.anwenden(.profil(ort, s.klasse - 1), zeit: 100)
                #expect(h.anwenden(.spracheV1(ort, s.klasse - 1, 1, a), zeit: 100) == false)
                h.anwenden(.profil(anders, 6), zeit: 100)
                #expect(h.anwenden(.spracheV1(anders, 6, 1, a), zeit: 100) == false)
                h.anwenden(.profil(ort, 6), zeit: 100)
                #expect(h.anwenden(.spracheV1(ort, 6, 1, a), zeit: 100) == true)
                #expect(h.anwenden(.spracheV1(ort, 6, 1, a), zeit: 101) == false)
                #expect(h.sprache.stand(s, r, jetzt: 259_299) == .warten(259_300))
                #expect(h.sprache.stand(s, r, jetzt: 259_300) == .fällig)
                #expect(h.sprache.stand(s, zweite, jetzt: 259_300) == .neu)
                #expect(h.stationen.stand(ort, s.code, jetzt: 259_300) == .neu)
                #expect(h.anwenden(.spracheV1(ort, 6, 2, .karte(s.code, zweite, .aufgedeckt)), zeit: 120) == true)
                #expect(h.sprache.stand(s, zweite, jetzt: 86_519) == .nochmals)
                #expect(h.sprache.stand(s, zweite, jetzt: 86_520) == .fällig)
                let vorrat = Sprachjournal.vorrat(ort, 6, s.fach)
                #expect(h.sprache.sortieren(vorrat, zweite, jetzt: 86_520).first == s)
                #expect(h.sprache.sortieren(vorrat, r, jetzt: 86_520).first != s)
                #expect(h.anwenden(.profil(anders, 6), zeit: 110) == true)
                #expect(h.sprache.stand(s, r, jetzt: 300_000) == .zeitUnklar)
                #expect(h.sprache.stand(s, zweite, jetzt: 300_000) == .zeitUnklar)
                #expect(h.verlauf.isEmpty && h.stationen.belege.isEmpty)
            }
        }
    }

    @Test func akzentUndGrossbuchstabeSindKeinExakterTreffer() throws {
        let r = Sprachjournal.Richtung.schreiben
        let ziel = try #require(Lernstation.fremd.first {
            guard let wort = $0.wort else { return false }
            return wort.folding(options: .diacriticInsensitive, locale: nil) != wort
        })
        let wort = r.erwartung(ziel)
        #expect(r.vergleich(wort.folding(options: .diacriticInsensitive, locale: nil), mit: ziel) == .zeichen)
        let andereForm = wort == wort.uppercased() ? wort.lowercased() : wort.uppercased()
        #expect(r.vergleich(andereForm, mit: ziel) == .schreibung)
    }

    @Test func jedeNachrichtMitGetrenntemErstvergleichUndBeispiel() throws {
        var anzahl = 0
        for ort in Reisekanton.allCases {
            for klasse in 3...6 {
                for fach in [Reisefach.englisch, .franzoesisch] {
                    guard let serie = Sprachmittlung.angebot(fach, klasse: klasse, kanton: ort) else { continue }
                    var runde = try #require(Nachrichtenrunde(serie))
                    var h = Lernreise()
                    h.anwenden(.profil(ort, klasse), zeit: 100)
                    for nr in 0...1 {
                        if nr == 0 {
                            runde.einsteigen()
                            let token = runde.anfordern()
                            runde.tonstart(token)
                        } else {
                            runde.mitlesen()
                            runde.helfen()
                            runde.zeigen()
                        }
                        let ersterWert = runde.prüfen(runde.aktuell.beispiel)
                        let erster = try #require(ersterWert)
                        #expect(erster.stand == .passend && erster.hilfen == 1)
                        #expect(erster.zugang == (nr == 0 ? .ton : .lesen))
                        let ereignis = Sprachjournal.Inhalt.nachricht(serie.id, nr, erster)
                        #expect(h.anwenden(.spracheV1(ort, klasse, nr + 1, ereignis), zeit: 100) == true)
                        runde.mitlesen()
                        let erneutWert = runde.prüfen("Mein anderer Text")
                        let erneut = try #require(erneutWert)
                        #expect(h.anwenden(.spracheV1(ort, klasse, nr + 2, .nachricht(serie.id, nr, erneut)), zeit: 100) == false)
                        #expect(h.anwenden(.spracheV1(ort, klasse, nr + 2, .nachricht(serie.id, -1, erster)), zeit: 100) == false)
                        #expect(h.sprache.einträge.last?.inhalt == ereignis)
                        #expect(h.bericht().contains(erster.zugang.rawValue))
                        if nr == 0 { _ = runde.weiter() }
                        anzahl += 1
                    }
                    #expect(h.sprache.einträge.count == 2)
                    #expect(h.stationen.belege.isEmpty)
                }
            }
        }
        #expect(anzahl == 24)
    }

    @Test func abweichungenUngueltigeTeileUndKeineFreitextablage() throws {
        let s = try #require(Sprachmittlung.angebot(.franzoesisch, klasse: 6, kanton: .bern))
        var r = try #require(Nachrichtenrunde(s))
        var h = Lernreise()
        h.anwenden(.profil(.bern, 6))
        r.mitlesen()
        let privaterText = "BeispielwortohneBezug"
        let vWert = r.prüfen(privaterText)
        let v = try #require(vWert)
        #expect(v.stand == .offen)
        for stand in [Sprachmittlung.Vergleich.vergleichen(-1), .vergleichen(200), .teilweise([]),
                      .teilweise([1, 1]), .teilweise([200]), .leer, .zuLang] {
            let u = Nachrichtenrunde.Versuch(stand: stand, zugang: .lesen, hilfen: 0, nachRückmeldung: false, nachBeispiel: false)
            #expect(h.anwenden(.spracheV1(.bern, 6, 1, .nachricht(s.id, 0, u))) == false)
        }
        #expect(h.anwenden(.spracheV1(.bern, 6, 1, .nachricht(s.id, 0, v))) == true)
        #expect(!h.bericht().contains(privaterText))
        let serialisiert = try JSONEncoder().encode(h.schritte)
        #expect(!String(decoding: serialisiert, as: UTF8.self).contains(privaterText))
    }

    @Test func profilUndNeustartMitAllenDreiAufgabenformen() throws {
        let basis = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: basis) }
        func speicher(_ profil: Bildprofil) throws -> Reisespeicher {
            try Reisespeicher(basis: basis, profileID: profil.rawValue) { $0.base64EncodedString() }
        }
        let s = try #require(Lernstation.finden("FS1E.1.A.1.a"))
        let id = Stationsjournal.Kennung(s.code, .luzern, 1)
        let serie = try #require(Sprachmittlung.angebot(.englisch, klasse: s.klasse, kanton: .luzern))
        var r = try #require(Nachrichtenrunde(serie))
        r.mitlesen()
        let vWert = r.prüfen(r.aktuell.beispiel)
        let v = try #require(vWert)
        let schritte: [Lernreise.Aktion] = [
            .profil(.luzern, s.klasse), .stationV1(id, .öffnen), .stationV1(id, .worthilfe),
            .stationV1(id, .anfragen(.abschnitt(.auftrag, 0))), .stationV1(id, .rückmeldung(1, .gestartet)),
            .stationV1(id, .zurFrage), .stationV1(id, .abgeben(.umschreibung)),
            .spracheV1(.luzern, s.klasse, 1, .karte(s.code, .verstehen, .gleich)),
            .spracheV1(.luzern, s.klasse, 2, .nachricht(serie.id, 0, v)), .profil(.bern, 6)
        ]
        var h = try speicher(.fuchs).laden()
        for a in schritte {
            let alt = h
            let ok = h.anwenden(a, zeit: 200)
            try #require(ok)
            try speicher(.fuchs).speichern(h, nach: alt)
            let neu = try speicher(.fuchs).laden()
            #expect(neu == h)
            h = neu
        }
        #expect(h.bericht().contains(s.code) && h.bericht().contains(v.zugang.rawValue))
        #expect(try speicher(.hase).laden() == Lernreise())
        #expect(h.stationen.letzter(.bern, s.code) == nil)
    }

    @Test func reineZeichenErgebenKeinenWortversuch() throws {
        let karten = Lernstation.wortschatz
        #expect(karten.count == 248)
        for s in karten {
            for r in Sprachjournal.Richtung.allCases {
                for zeichen in ["", "  ", "…", "???", " - ! ", "🙂", "’", "\u{0300}", "\u{200B}"] {
                    #expect(r.vergleich(zeichen, mit: s) == nil)
                }
                #expect(r.vergleich(String(repeating: "é", count: 301), mit: s) == nil)
                #expect(r.vergleich(String(repeating: "é", count: 300), mit: s) == .offen)
                #expect(r.vergleich("42", mit: s) == .offen)
                #expect(r.vergleich(r.erwartung(s), mit: s) == .gleich)
            }
        }
    }

    @Test func sprachfristenNachPauseFuerKarteNachrichtUndSatz() throws {
        var kalender = Calendar(identifier: .gregorian)
        kalender.timeZone = try #require(TimeZone(secondsFromGMT: 0))
        let s = try #require(Lernstation.finden("FS1E.1.A.1.a"))
        let ort = try #require(s.kanton)
        let serie = try #require(Sprachmittlung.angebot(.englisch, klasse: s.klasse, kanton: ort))
        let start: Int64 = 86_400 + 16 * 3_600
        var gezählt = 0
        for kurz in [true, false] {
            var h = Lernreise()
            let profil = h.anwenden(.profil(ort, s.klasse), zeit: start - 1)
            try #require(profil)
            func eintragen(_ inhalt: Sprachjournal.Inhalt) throws {
                let nr = h.sprache.einträge.count + 1
                let ok = h.anwenden(.spracheV1(ort, s.klasse, nr, inhalt), zeit: start)
                try #require(ok)
            }
            try eintragen(.karte(s.code, .verstehen, kurz ? .aufgedeckt : .gleich))
            var r = try #require(Nachrichtenrunde(serie))
            r.mitlesen()
            if kurz { r.helfen() }
            let antwort = r.prüfen(r.aktuell.beispiel)
            let v = try #require(antwort)
            try eintragen(.nachricht(serie.id, 0, v))
            var erster = try #require(h.sprache.satzbeginn(s))
            if kurz { erster.helfen() }
            for i in erster.teile.indices { erster.wählen(i) }
            let wahl = erster.abschliessen("")
            try eintragen(try #require(wahl))
            var zweiter = try #require(h.sprache.satzbeginn(s))
            let text = zweiter.vorlage
            let eingabe = zweiter.abschliessen(text)
            try eintragen(try #require(eingabe))

            let ab = start + (kurz ? 86_400 : 259_200)
            func fristen(_ jetzt: Int64) -> [Sprachjournal.Termin?] {
                let j = h.sprache
                return [j.worttermin(s, .verstehen, jetzt: jetzt),
                        j.nachrichtentermin(serie.id, nummer: 0, ort: ort, jetzt: jetzt),
                        j.satztermin(s, jetzt: jetzt)]
            }
            let proben: [(Int64, String)] = [
                (start, kurz ? "morgen" : "drei Tagen"),
                (start + 8 * 3_600, kurz ? "heute" : "zwei Tagen"),
                (ab - 1, "heute"), (ab, "jetzt fällig"), (ab + 1, "jetzt fällig")
            ]
            for (zeit, erwartet) in proben {
                for wert in fristen(zeit) {
                    let t = try #require(wert)
                    #expect(t.ab == ab)
                    let text = t.ansage(jetzt: zeit, kalender: kalender)
                    #expect(text.contains(erwartet))
                    gezählt += 1
                }
            }
            #expect(fristen(start - 1).allSatisfy { $0 == nil })
            let zurück = h.anwenden(.profil(.bern, 6), zeit: start - 1)
            try #require(zurück)
            #expect(fristen(ab + 1).allSatisfy { $0 == nil })
        }
        #expect(gezählt == 30)
        print("SPRACHFRIST-V1", gezählt)
    }

    @Test func sprachtageMitSommerzeitUndFrueherWiederholung() throws {
        var kalender = Calendar(identifier: .gregorian)
        kalender.timeZone = try #require(TimeZone(identifier: "Europe/Zurich"))
        let s = try #require(Lernstation.finden("FS1E.1.A.1.a"))
        let ort = try #require(s.kanton)
        // 28. März 2026 um 23.30 Uhr und 25. Oktober 2026 um 00.15 Uhr.
        // Nach genau 24 Stunden liegen zwei bzw. null Datumswechsel dazwischen.
        let beispiele: [(Int64, String)] = [(1_774_737_000, "zwei Tagen"), (1_792_880_100, "heute")]
        for (start, wort) in beispiele {
            var j = Sprachjournal()
            let karte = Sprachjournal.Inhalt.karte(s.code, .verstehen, .aufgedeckt)
            for i in 0...1 {
                let jetzt = start + Int64(i)
                let ok = j.eintragen(karte, ort: ort, klasse: s.klasse, nummer: i + 1, zeit: jetzt)
                try #require(ok)
                let t = try #require(j.worttermin(s, .verstehen, jetzt: jetzt))
                #expect(t.ab == start + 86_400)
                let text = t.ansage(jetzt: jetzt, kalender: kalender)
                #expect(text.contains(i == 0 ? wort : "Wiederholung bleibt"))
                #expect(!text.contains("morgen"))
                #expect(t.ansage(jetzt: t.ab, kalender: kalender).contains("jetzt fällig"))
            }
        }
    }
}
