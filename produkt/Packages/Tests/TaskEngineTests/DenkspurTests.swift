import Foundation
import Testing
@testable import TaskEngine

struct DenkspurTests {
    private func id(_ b: Denkbuch, _ g: Denkgebiet = .gleich) -> Denkkennung {
        b.kennung(g, ort: "Luzern", klasse: 1)
    }

    private func fertig(_ g: Denkgebiet = .gleich) throws -> Denkbuch {
        var b = Denkbuch()
        for n in 0..<3 {
            let k = id(b, g)
            try #require(b.anwenden(k, .antwort(k.aufgabe.ziel, sicher: true), zeit: 100) == true)
            if n < 2 {
                let weiter = id(b, g)
                try #require(b.anwenden(weiter, .weiter, zeit: 100) == true)
            }
        }
        return b
    }

    private func reihe(_ zeit: Int64) throws -> Lernreise {
        var h = Lernreise()
        for a in [Denkaktion.antwort(0, sicher: true), .weiter, .antwort(nil, sicher: false), .weiter, .antwort(1, sicher: true)] {
            let k = id(h.denkbuch)
            try #require(h.anwenden(.denkV1(k, a), zeit: zeit) == true)
        }
        return h
    }

    @Test func uhrsprungEntwertetDenAbstandAuchNachWiedergabe() throws {
        for t in [Int64(0), 20] {
            var h = try reihe(100)
            let k = id(h.denkbuch)
            #expect(Wiederblick(h, jetzt: 86_500).punkte.map(\.weg) == [.denk(k)])
            try #require(h.anwenden(.profil(.bern, 1), zeit: 100_000) == true)
            try #require(h.anwenden(.profil(.luzern, 1), zeit: t) == true)
            let plan = Wiederblick(h, jetzt: 150_000)
            #expect(plan.zeitUnklar && plan.punkte.isEmpty)
            #expect(Wiederblick(h, jetzt: 186_399).punkte.isEmpty)
            let neuGeplant = Wiederblick(h, jetzt: 186_400)
            #expect(neuGeplant.zeitUnklar && neuGeplant.punkte.map(\.weg) == [.denk(k)])
            #expect(h.denkbuch.frist(k, jetzt: 186_400) == nil)
            #expect(h.denkbuch.fertig(k) && h.weiterlernen.isEmpty)
            try #require(h.anwenden(.denkV1(k, .nochmals), zeit: 150_000) == true)
            let neu = id(h.denkbuch)
            try #require(h.anwenden(.denkV1(neu, .antwort(nil, sicher: false)), zeit: 150_001) == true)
            let text = try #require(h.denkbuch.belege.last?.bericht)
            #expect(text.contains("Zeitabstand unklar") && !text.contains("24 Stunden"))
            var kopie = Lernreise()
            for s in h.schritte { try #require(kopie.anwenden(s.aktion, zeit: s.zeit) == true) }
            #expect(kopie == h)
        }
    }

    @Test func ablesezeitVorLetztemHeftschrittIstKeinSichererAbstand() throws {
        var h = try reihe(100)
        let k = id(h.denkbuch)
        try #require(h.anwenden(.profil(.bern, 1), zeit: 100_000) == true)
        try #require(h.anwenden(.profil(.luzern, 1), zeit: 100_001) == true)
        #expect(h.denkbuch.frist(k, jetzt: 86_500) == nil)
        #expect(h.denkbuch.frist(k, jetzt: 100_001) == 86_500)
        try #require(h.anwenden(.denkV1(k, .nochmals), zeit: 86_500) == true)
        let neu = id(h.denkbuch)
        try #require(h.anwenden(.denkV1(neu, .antwort(0, sicher: false)), zeit: 86_500) == true)
        #expect(h.denkbuch.belege.last?.bericht.contains("Zeitabstand unklar") == true)
    }

    @Test func denkabschlussAuchOhneDarstellbareFrist() throws {
        let maxZeit: Int64 = 253_402_300_799
        let h = try reihe(maxZeit)
        let k = id(h.denkbuch)
        #expect(h.denkbuch.fertig(k) && h.denkbuch.termin(k) == nil)
        #expect(h.denkbuch.beispiel(k) != nil)
        #expect(h.denkbuch.rückblick(k).count == 2)
        #expect(h.weiterlernen.isEmpty)
        #expect(Wiederblick(h, jetzt: maxZeit).zeitUnklar)
        let normal = try reihe(maxZeit - 86_400)
        #expect(normal.denkbuch.frist(k, jetzt: maxZeit) == maxZeit)
    }

    @Test func siebenFragenfolgenMitDreiDarstellungen() {
        #expect(Denkgebiet.allCases.count == 7)
        let alle = Denkgebiet.allCases.flatMap(\.aufgaben)
        #expect(Set(alle.map(\.frage)).count == 21)
        for a in alle {
            #expect(a.antworten.count == 3)
            #expect(Set(a.antworten).count == 3)
            #expect(a.antworten.indices.contains(a.ziel))
            #expect(a.vergleich.count == 3)
            #expect(Set(a.vergleich).count == 3)
            #expect(Set([a.tipp, a.teilschritt, a.weg, a.auftrag]).count == 4)
        }
    }

    @Test func loesungenNachWertStattPosition() throws {
        let werte: [Denkgebiet: [String]] = [
            .menge: ["7", "7", "7"], .stelle: ["304", "304", "502"],
            .gleich: ["7", "7", "6"], .bruch: ["1/3", "gleich lang", "1/5 von 25 cm"],
            .laut: ["Sch", "Sch", "sch"], .wasser: ["Die Masse allein reicht nicht", "Holzplatte", "Form"],
            .schleife: ["Drehung", "Schritt", "Stampfen"]
        ]
        for g in Denkgebiet.allCases {
            let buch = try fertig(g)
            #expect(buch.belege.allSatisfy { $0.art == .passend })
            let wahlen = buch.belege.map { b in b.wahl.map { b.id.aufgabe.antworten[$0] } ?? "" }
            #expect(wahlen == werte[g])
        }
    }

    @Test func identischeZwoelfOhneZuschreibung() throws {
        var b = Denkbuch()
        let k = id(b)
        try #require(b.anwenden(k, .antwort(0, sicher: true), zeit: 1) == true)
        let text = try #require(b.belege.last?.text)
        #expect(text.hasPrefix("Das passt hier noch nicht."))
        #expect(text.contains("17"))
        #expect(!text.contains("Du hast"))
        #expect(!text.contains("verwechselt"))
        let belegt = id(b)
        try #require(b.anwenden(belegt, .weiter, zeit: 2) == true)
        #expect(id(b).aufgabe.frage.contains("Waage"))
        var c = b
        let waage = id(b)
        b.anwenden(waage, .antwort(2, sicher: true), zeit: 3)
        c.anwenden(waage, .antwort(1, sicher: true), zeit: 3)
        #expect(b.belege.first == c.belege.first)
        #expect(b.belege.last?.art == .passend)
        #expect(c.belege.last?.art == .abweichend)
        #expect(b.belege.last?.anschluss != c.belege.last?.anschluss)
    }

    @Test func alleWahlenUndHilfestufenOhnePauschalesUrteil() throws {
        for g in Denkgebiet.allCases {
            var b = Denkbuch()
            for n in 0..<3 {
                var t = b
                for stufe in 0...3 {
                    let k = id(t, g)
                    #expect(k.hilfen == stufe)
                    for wahl in [nil, 0, 1, 2] as [Int?] {
                        for sicher in [false, true] {
                            var probe = t
                            try #require(probe.anwenden(k, .antwort(wahl, sicher: sicher), zeit: 20) == true)
                            let z = try #require(probe.belege.last)
                            #expect(z.id.hilfen == stufe)
                            #expect(z.text.contains("Tipp geöffnet") == (stufe > 0))
                            #expect(z.text.contains("unsicher") == !sicher)
                            #expect(z.text.contains("Zwischenschritt war") == (stufe > 1))
                            #expect(z.text.contains("Lösungsweg war") == (stufe == 3))
                            #expect((z.art == .offen) == (wahl == nil))
                            #expect((z.art == .passend) == (wahl == k.aufgabe.ziel))
                            #expect(!z.text.contains("gemeistert"))
                            #expect(z.anschluss.isEmpty == (n == 2))
                            if n < 2 {
                                #expect(!z.anschluss.contains(k.aufgabe.auftrag))
                                if wahl == nil { #expect(z.anschluss.contains(g.aufgaben[n + 1].auftrag)) }
                                if g == .laut && n == 1 { #expect(!z.anschluss.contains("abdecken")) }
                            }
                        }
                    }
                    let ok = t.anwenden(k, .hilfe, zeit: 20)
                    #expect(ok == (stufe < 3))
                }
                let k = id(b, g)
                b.anwenden(k, .antwort(nil, sicher: false), zeit: 20)
                let nach = id(b, g)
                let ok = b.anwenden(nach, .weiter, zeit: 20)
                #expect(ok == (n < 2))
            }
        }
    }

    @Test func tippsUndUnsicherheitAendernDenAuftrag() throws {
        var aufträge = Set<String>()
        for typ in 0..<4 {
            var b = Denkbuch()
            let start = id(b)
            if typ == 1 { b.anwenden(start, .hilfe, zeit: 12) }
            let k = id(b)
            b.anwenden(k, .antwort(typ == 3 ? nil : 1, sicher: typ != 2), zeit: 12)
            let a = try #require(b.belege.last)
            aufträge.insert(a.anschluss)
        }
        #expect(aufträge.count == 4)
    }

    @Test func veralteteTastenUndUngueltigeEingabenBleibenOhneWirkung() {
        var b = Denkbuch()
        let k = id(b)
        let vor = b
        for w in [Int.min, -1, 3, Int.max] {
            let ok = b.anwenden(k, .antwort(w, sicher: true), zeit: 10)
            #expect(!ok)
        }
        for aktion in [Denkaktion.weiter, .nochmals] {
            let ok = b.anwenden(k, aktion, zeit: 10)
            #expect(!ok)
        }
        #expect(b == vor)
        b.anwenden(k, .hilfe, zeit: 10)
        let nach = b
        for aktion in [Denkaktion.hilfe, .antwort(0, sicher: true)] {
            let ok = b.anwenden(k, aktion, zeit: 11)
            #expect(!ok)
        }
        #expect(b == nach)
    }

    @Test func doppelteAntwortOderHilfeNachAbgabeGesperrt() {
        var b = Denkbuch()
        let k = id(b)
        b.anwenden(k, .antwort(0, sicher: false), zeit: 13)
        let nach = b
        for taste in [k, id(b)] {
            for schritt in [Denkaktion.antwort(1, sicher: true), .hilfe, .nochmals] {
                let ok = b.anwenden(taste, schritt, zeit: 14)
                #expect(!ok)
            }
        }
        #expect(b == nach)
    }

    @Test func fristAbLetzterAbgabeUndNeuerDurchlauf() throws {
        var b = try fertig()
        let alt = id(b)
        #expect(b.termin(alt) == 86_500)
        let zuFrüh = b.anwenden(alt, .nochmals, zeit: 86_499)
        #expect(!zuFrüh)
        try #require(b.anwenden(alt, .nochmals, zeit: 86_500) == true)
        let neu = id(b)
        #expect(neu.lauf == 2)
        #expect(neu.schritt == 0)
        #expect(neu.hilfen == 0)
        #expect(b.termin(neu) == nil)
        #expect(b.runde(neu).isEmpty)
        #expect(b.belege.count == 3)
        let doppelt = b.anwenden(alt, .nochmals, zeit: 100_000)
        #expect(!doppelt)
        b.anwenden(neu, .antwort(1, sicher: false), zeit: 86_501)
        #expect(b.belege.last?.bericht.contains("24 Stunden Gerätezeit") == true)
    }

    @Test func uhrZurueckKeinVerfruehterTermin() {
        var b = Denkbuch()
        let k = id(b)
        b.anwenden(k, .hilfe, zeit: 500)
        let mitTipp = id(b)
        for t in [Int64.min, 0, 499, 253402300800, Int64.max] {
            let ok = b.anwenden(mitTipp, .antwort(1, sicher: true), zeit: t)
            #expect(!ok)
        }
        #expect(b.belege.isEmpty)
        #expect(b.letzteZeit(mitTipp) == 500)
    }

    @Test func falscheKlasseFalscherKantonUndLaufendeRunde() {
        var h = Lernreise()
        let b = h.denkbuch
        let kennungen = [b.kennung(.stelle, ort: "Bern", klasse: 1),
                         b.kennung(.stelle, ort: "Luzern", klasse: 2)]
        for k in kennungen {
            let ok = h.anwenden(.denkV1(k, .hilfe), zeit: 1)
            #expect(!ok)
        }
        h.anwenden(.starten(.mathematik), zeit: 2)
        #expect(h.runde != nil)
        let ok = h.anwenden(.denkV1(id(b), .hilfe), zeit: 3)
        #expect(!ok)
        #expect(h.denkbuch == b)
    }

    @Test func keinTransferZwischenSchulortenKlassenUndGebieten() {
        var h = Lernreise()
        for ort in Reisekanton.allCases {
            for klasse in 1...6 {
                h.anwenden(.profil(ort, klasse), zeit: 1)
                for g in Denkgebiet.allCases {
                    let k = h.denkbuch.kennung(g, ort: ort.rawValue, klasse: klasse)
                    #expect(k.hilfen == 0)
                    let ok = h.anwenden(.denkV1(k, .hilfe), zeit: 2)
                    #expect(ok)
                }
            }
        }
        #expect(h.berichtsposten.isEmpty)
        #expect(h.denkbuch.belege.isEmpty)
    }

    @Test func hilfenUndOffeneAntwortNachNeustart() throws {
        let pfad = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: pfad) }
        let speicher = try Reisespeicher(basis: pfad, profileID: "hase") { $0.base64EncodedString() }
        let anderes = try Reisespeicher(basis: pfad, profileID: "vogel") { $0.base64EncodedString() }
        var h = try speicher.laden()
        for aktion in [Denkaktion.hilfe, .hilfe, .antwort(nil, sicher: false), .weiter, .antwort(1, sicher: true)] {
            let alt = h
            let k = id(h.denkbuch, .wasser)
            try #require(h.anwenden(.denkV1(k, aktion), zeit: 5) == true)
            try speicher.speichern(h, nach: alt)
            let neu = try speicher.laden()
            #expect(h == neu)
            h = neu
        }
        #expect(h.denkbuch.belege.first?.art == .offen)
        #expect(h.denkbuch.belege.first?.id.hilfen == 2)
        #expect(h.denkbuch.belege.last?.id.hilfen == 0)
        #expect(h.denkbuch.belege.last?.art == .passend)
        let fremd = try anderes.laden()
        #expect(fremd == Lernreise())
    }

    @Test func berichtAusdruecklichAusgewaehltUndOhneDiagnose() throws {
        var h = Lernreise()
        let k = id(h.denkbuch)
        h.anwenden(.denkV1(k, .hilfe), zeit: 1)
        #expect(h.bericht(teile: [.stationen]) == nil)
        let mit = id(h.denkbuch)
        h.anwenden(.denkV1(mit, .antwort(nil, sicher: false)), zeit: 2)
        #expect(h.berichtsposten == [Berichtsposten(id: .stationen, anzahl: 1)])
        #expect(h.bericht(teile: [.wege]) == nil)
        let text = try #require(h.bericht(teile: [.stationen]))
        #expect(text.contains("keine Wertung"))
        #expect(text.contains("unsicher gewählt"))
        #expect(text.contains("Tipp geöffnet"))
        #expect(!text.contains("verwechselt"))
        #expect(h.bericht().contains("Noch einmal anders"))
    }

    @Test func automatischeStartseiteUndTerminplanHabenDieGleicheFrist() throws {
        for rücksprung in [false, true] {
            var h = try reihe(100)
            let alt = id(h.denkbuch)
            if rücksprung {
                h.anwenden(.profil(.bern, 1), zeit: 100_000)
                h.anwenden(.profil(.luzern, 1), zeit: 20)
            }
            let grenze: Int64 = rücksprung ? 186_400 : 86_500
            for jetzt: Int64 in [0, 86_499, 86_500, 150_000, grenze - 1, grenze, grenze + 1, .max] {
                let sichtbar = h.denkbuch.wiederholungFällig(alt, jetzt: jetzt)
                #expect(sichtbar == (jetzt >= grenze && jetzt != .max))
                let ziel = Wiederblick(h, jetzt: jetzt).punkte.contains { $0.weg == .denk(alt) }
                #expect(sichtbar == ziel)
            }
            try #require(h.anwenden(.denkV1(alt, .nochmals), zeit: grenze) == true)
            #expect(!h.denkbuch.wiederholungFällig(alt, jetzt: grenze))
        }
    }

    @Test func sicherheitEinerOffenenFrageIstKeineBewerteteAntwort() throws {
        for g in Denkgebiet.allCases {
            for sicher in [true, false] {
                var b = Denkbuch()
                let k = id(b, g)
                try #require(b.anwenden(k, .antwort(nil, sicher: sicher), zeit: 13) == true)
                let e = try #require(b.belege.last)
                #expect(e.art == .offen && e.sicher == sicher)
                #expect(e.bericht.contains("Keine Einschätzung zu einer Lösung."))
                #expect(!e.bericht.contains(" · sicher gewählt") && e.bericht.contains("keine Wertung"))
            }
        }
    }

    @Test func ruecksprungVorRundenendeVerdecktDenAltenHoechststandNicht() throws {
        for stelle in 1...4 {
            var h = Lernreise()
            let aktionen: [Denkaktion] = [.antwort(0, sicher: true), .weiter, .antwort(1, sicher: true),
                                          .weiter, .antwort(0, sicher: true)]
            for (i, a) in aktionen.enumerated() {
                if i == stelle {
                    try #require(h.anwenden(.profil(.bern, 1), zeit: 100_000) == true)
                    try #require(h.anwenden(.profil(.luzern, 1), zeit: 100_001) == true)
                }
                let k = id(h.denkbuch)
                try #require(h.anwenden(.denkV1(k, a), zeit: i < stelle ? 100 : 101) == true)
            }
            let ende = id(h.denkbuch)
            #expect(h.denkbuch.frist(ende, jetzt: 86_501) == nil)
            #expect(h.denkbuch.vorschlagAb(ende, jetzt: 86_501) == 186_401)
            #expect(!h.denkbuch.wiederholungFällig(ende, jetzt: 186_400))
            #expect(h.denkbuch.wiederholungFällig(ende, jetzt: 186_401))
            try #require(h.anwenden(.denkV1(ende, .nochmals), zeit: 86_501) == true)
            let neu = id(h.denkbuch)
            try #require(h.anwenden(.denkV1(neu, .antwort(0, sicher: true)), zeit: 86_502) == true)
            let bericht = try #require(h.denkbuch.belege.last?.bericht)
            #expect(bericht.contains("Zeitabstand unklar") && !bericht.contains("24 Stunden"))
            #expect(bericht.contains("Rückblick und weitere Hilfen unbekannt"))
        }
    }

    @Test func neuerDurchlaufNachUhrwechselHatEigeneFrist() throws {
        var h = try reihe(200)
        try #require(h.anwenden(.profil(.bern, 1), zeit: 100) == true)
        try #require(h.anwenden(.profil(.luzern, 1), zeit: 110) == true)
        for a in [Denkaktion.antwort(0, sicher: true), .weiter, .antwort(1, sicher: true), .weiter, .antwort(2, sicher: true)] {
            let k = id(h.denkbuch, .wasser)
            try #require(h.anwenden(.denkV1(k, a), zeit: 120) == true)
        }
        #expect(h.denkbuch.frist(id(h.denkbuch, .wasser), jetzt: 120) == 86_520)
        #expect(h.denkbuch.frist(id(h.denkbuch), jetzt: 120) == nil)
    }

    @Test func denkberichtTrenntOffeneUndGewaehltMitUndOhneHilfe() throws {
        var grundstände = 0, offen = 0, mitAntwort = 0
        for ort in Reisekanton.allCases {
            for klasse in 1...6 {
                var heft = Lernreise()
                if heft.kanton != ort || heft.stufe != klasse {
                    try #require(heft.anwenden(.profil(ort, klasse), zeit: 1) == true)
                }
                for gebiet in Denkgebiet.allCases {
                    var basis = heft
                    for stufe in 0...3 {
                        let k = basis.denkbuch.kennung(gebiet, ort: ort.rawValue, klasse: klasse)
                        try #require(k.hilfen == stufe)
                        #expect(basis.bericht(teile: [.stationen]) == nil)
                        #expect(!basis.bericht().contains("Noch einmal anders ·"))
                        grundstände += 1
                        let falsch = (k.aufgabe.ziel + 1) % k.aufgabe.antworten.count
                        for sicher in [false, true] {
                            for wahl: Int? in [nil, k.aufgabe.ziel, falsch] {
                                var h = basis
                                let aktion = Denkaktion.antwort(wahl, sicher: sicher)
                                try #require(h.anwenden(.denkV1(k, aktion), zeit: 5) == true)
                                let auszug = try #require(h.bericht(teile: [.stationen]))
                                let erwartet = wahl == nil ? "0 mit Antwort · 1 offengelassen" : "1 mit Antwort · 0 offengelassen"
                                #expect(h.denkbuch.berichtstitel == "Noch einmal anders · 1 Eintrag")
                                #expect(h.denkbuch.berichtszahlen == erwartet)
                                for text in [auszug, h.bericht()] {
                                    #expect(text.contains("Noch einmal anders · 1 Eintrag\n" + erwartet))
                                    #expect(!text.contains("bestätigte Wahlen"))
                                    #expect(text.contains("Auswahl offen · keine Wertung") == (wahl == nil))
                                }
                                if wahl == nil { offen += 1 } else { mitAntwort += 1 }
                            }
                        }
                        if stufe < 3 {
                            try #require(basis.anwenden(.denkV1(k, .hilfe), zeit: 2) == true)
                        }
                    }
                }
            }
        }
        #expect(grundstände == 336 && offen == 672 && mitAntwort == 1344)
        print("DENKBERICHT-V1", grundstände, offen, mitAntwort)
    }

    @Test func zwanzigSichtbareEintraegeAendernDieGesamtzahlNicht() throws {
        var h = Lernreise()
        for g in Denkgebiet.allCases {
            for schritt in 0...2 {
                let k = id(h.denkbuch, g)
                let wahl: Int? = schritt == 0 ? nil : k.aufgabe.ziel
                let a = Denkaktion.antwort(wahl, sicher: true)
                try #require(h.anwenden(.denkV1(k, a), zeit: 10) == true)
                if schritt < 2 {
                    let nächste = id(h.denkbuch, g)
                    try #require(h.anwenden(.denkV1(nächste, .weiter), zeit: 10) == true)
                }
                if h.denkbuch.belege.count == 20 {
                    #expect(h.denkbuch.berichtsumfang == "Alle Einträge sind sichtbar.")
                    #expect(h.denkbuch.berichtsauszug.count == 20)
                }
            }
        }
        let b = h.denkbuch
        #expect(b.berichtstitel == "Noch einmal anders · 21 Einträge")
        #expect(b.berichtszahlen == "14 mit Antwort · 7 offengelassen")
        #expect(b.berichtsumfang == "Hier siehst du die letzten 20 von 21 Einträgen.")
        #expect(Array(b.berichtsauszug) == Array(b.belege.dropFirst()))
        #expect(b.berichtsauszug.filter { $0.wahl == nil }.count == 6)
        let auszug = try #require(h.bericht(teile: [.stationen]))
        for text in [auszug, h.bericht()] {
            #expect(text.contains("Noch einmal anders · 21 Einträge\n14 mit Antwort · 7 offengelassen"))
            #expect(text.components(separatedBy: "Auswahl offen · keine Wertung").count == 8)
            #expect(text.contains(b.belege[0].bericht) && text.contains(b.belege[20].bericht))
        }
        var kopie = Lernreise()
        for s in h.schritte {
            try #require(kopie.anwenden(s.aktion, zeit: s.zeit) == true)
        }
        #expect(kopie.bericht() == h.bericht())
        #expect(kopie.denkbuch.berichtszahlen == b.berichtszahlen)
        #expect(kopie.bericht(teile: [.stationen]) == auszug)
    }
}
