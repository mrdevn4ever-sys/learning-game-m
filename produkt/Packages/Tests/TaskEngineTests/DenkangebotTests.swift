import Foundation
import Testing
@testable import TaskEngine

struct DenkangebotTests: Stationsprobe {
    private let gruppen: [(Denkgebiet, [String])] = [
        (.menge, ["MA.1.A.1.a", "MA.1.B.2.a", "MA.1.C.2.a"]),
        (.stelle, ["MA.1.A.1.e", "MA.1.B.3.c", "MA.1.C.2.e"]),
        (.gleich, ["MA.1.A.1.b", "MA.1.A.4.a", "MA.1.A.4.b"]),
        (.bruch, ["MA.1.A.1.g", "MA.1.C.2.g"]),
        (.laut, ["D.5.A.1.a", "D.3.A.1.a", "D.4.A.1.c"]),
        (.wasser, ["NMG.3.3.d", "NMG.3.4.b", "NMG.6.3.c"]),
        (.schleife, ["MI.2.2.a", "MI.2.2.c", "MI.2.2.d", "MI.2.2.e", "MI.2.2.f"])
    ]

    private func abgeben(_ h: inout Lernreise, _ nr: ID, passt: Bool, tipp: Bool = false,
                          umgekehrt: Bool = false) throws {
        let s = try #require(Lernstation.finden(nr.code))
        if h.stufe != s.klasse || h.kanton != nr.kanton {
            h.anwenden(.profil(nr.kanton, s.klasse), zeit: 90)
        }
        try vorbereiten(&h, nr, s)
        #expect(h.denkangebot(nr) == nil)
        if tipp { try setze(&h, nr, .hilfe(1)) }
        try setze(&h, nr, .zurFrageV2)
        try setze(&h, nr, .auswahlV2(vertauscht: umgekehrt))
        let blatt = try #require(h.stationen.blatt(nr.kanton, nr.code))
        let index = try #require(blatt.antworten.firstIndex { ($0 == s.antworten[s.richtig]) == passt })
        try setze(&h, nr, .abgeben(.wahl(index)))
    }

    @Test func nurDieVorgesehenenStationenInBeidenRegistern() throws {
        let erwartet = Set(gruppen.flatMap { $0.1 })
        #expect(erwartet.count == 22)
        for k in Reisekanton.allCases {
            var gesamt = 0
            var gefunden = Set<String>()
            for klasse in 1...6 {
                for fach in k.fächer(stufe: klasse) {
                    for s in Lernstation.angebot(k, klasse, fach: fach) {
                        gesamt += 1
                        if let (g, text) = s.denkziel {
                            #expect(fach == g.fach)
                            #expect(!text.isEmpty)
                            gefunden.insert(s.code)
                        }
                    }
                }
            }
            #expect(gesamt == 1281)
            #expect(gefunden == erwartet)
        }
    }

    @Test func falscheWahlInBeidenReihenfolgenUndKantonen() throws {
        var zahl = 0
        for k in Reisekanton.allCases {
            for (g, codes) in gruppen {
                for code in codes {
                    for gedreht in [false, true] {
                        var h = Lernreise()
                        let nr = ID(code, k, 1)
                        try abgeben(&h, nr, passt: false, umgekehrt: gedreht)
                        let davor = h
                        let angebot = try #require(h.denkangebot(nr))
                        #expect(angebot.start.gebiet == g)
                        #expect(angebot.start.ort == k.rawValue)
                        #expect(angebot.start.klasse == h.stufe)
                        #expect(angebot.text.contains(g.titel))
                        #expect(angebot.grund.contains("war anders"))
                        #expect(h.nimmtAn(angebot, angebot.start))
                        #expect(h == davor)
                        let fremd = h.denkbuch.kennung(g == .laut ? .bruch : .laut,
                                                       ort: k.rawValue, klasse: h.stufe)
                        #expect(!h.nimmtAn(angebot, fremd))
                        let ok = h.anwenden(.denkV1(angebot.start, .hilfe), zeit: 110)
                        try #require(ok)
                        #expect(!h.nimmtAn(angebot, angebot.start))
                        let neu = try #require(h.denkangebot(nr))
                        #expect(h.nimmtAn(angebot, neu.start))
                        #expect(neu.taste.hasPrefix("Weiterüben"))
                        #expect(h.stationen.belege == davor.stationen.belege)
                        #expect(h.stationen.termin(k, code, jetzt: 110) == davor.stationen.termin(k, code, jetzt: 110))
                        zahl += 1
                    }
                }
            }
        }
        #expect(zahl == 88)
    }

    @Test func passendeAntwortOhneAnlassUndFremdeThemenBleibenFrei() throws {
        for (_, codes) in gruppen {
            for code in codes {
                let nr = ID(code, .luzern, 1)
                var h = Lernreise()
                try abgeben(&h, nr, passt: true)
                #expect(h.denkangebot(nr) == nil)
                try setze(&h, nr, .zweiteÖffnen)
                try setze(&h, nr, .zweiteAngabe(.üben))
                #expect(h.denkangebot(nr)?.grund.contains("üben") == true)
            }
        }
        var h = Lernreise()
        let ohne = ID("MA.1.A.2.b", .luzern, 1)
        try abgeben(&h, ohne, passt: false, tipp: true)
        #expect(h.denkangebot(ohne) == nil)
    }

    @Test func keinAngebotFuerAlteBlaetterEntwurfUndFremdeKlasse() throws {
        var h = Lernreise()
        let nr = ID("MA.1.A.1.b", .luzern, 1)
        try abgeben(&h, nr, passt: true, tipp: true)
        let angebot = try #require(h.denkangebot(nr))
        #expect(angebot.grund.contains("Hilfe"))
        for (k, stufe) in [(Reisekanton.bern, 1), (.luzern, 2)] {
            h.anwenden(.profil(k, stufe), zeit: 100)
            #expect(!h.nimmtAn(angebot, angebot.start))
        }
        h.anwenden(.profil(.luzern, 1), zeit: 100)
        try setze(&h, nr, .eigenwegV1(.zuerst, .beginnen))
        #expect(h.denkangebot(nr) == nil)
        for zug: Stationsjournal.Eigenzug in [.festhalten(.papier), .vergleichen, .einschätzen(.unsicher)] {
            try setze(&h, nr, .eigenwegV1(.zuerst, zug))
        }
        #expect(h.denkangebot(nr)?.grund.contains("unsicher") == true)
        try setze(&h, ID(nr.code, .luzern, 2), .öffnen)
        #expect(h.denkangebot(nr) == nil)
        #expect(!h.nimmtAn(angebot, angebot.start))
    }

    private func fertig(_ g: Denkgebiet, abweichung: Bool = false, offen: Bool = false,
                         tipp: Bool = false, sicher: Bool = true) throws -> (Denkbuch, Denkkennung) {
        var b = Denkbuch()
        func aktuell() -> Denkkennung { b.kennung(g, ort: "Bern", klasse: 3) }
        for i in 0...2 {
            if tipp && i == 0 {
                let k = aktuell()
                let ok = b.anwenden(k, .hilfe, zeit: 1)
                try #require(ok)
            }
            let k = aktuell()
            #expect(b.beispiel(k) == nil && b.rückblick(k).isEmpty)
            let ziel = k.aufgabe.ziel
            let wahl: Int? = offen && i == 0 ? nil : (abweichung && i == 1 ? (ziel + 1) % 3 : ziel)
            let ok = b.anwenden(k, .antwort(wahl, sicher: sicher), zeit: 2)
            try #require(ok)
            if i < 2 {
                let neu = aktuell()
                #expect(b.beispiel(neu) == nil && b.rückblick(neu).isEmpty)
                let weiter = b.anwenden(neu, .weiter, zeit: 2)
                try #require(weiter)
            }
        }
        return (b, aktuell())
    }

    @Test func jedesExtrablattBietetEinenGetrenntenSchritt() throws {
        let soll: [Denkgebiet: [String]] = [
            .menge: ["Sie bleibt gleich.", "Drei"], .stelle: ["Bei den Zehnern", "405"],
            .gleich: ["Nein", "Zehn"], .bruch: ["Sechs Zentimeter", "Sechs Zentimeter"],
            .laut: ["Den gleichen Laut", "Am Ende"], .wasser: ["Am Boden", "Die Menge Knete"],
            .schleife: ["Zwei", "An der dritten"]
        ]
        var fragen = Set<String>(), texte = Set<String>()
        for g in Denkgebiet.allCases {
            for i in 0...1 {
                let (b, k) = try fertig(g, offen: i == 0)
                let vor = b
                let termin = try #require(b.frist(k, jetzt: 2))
                let x = try #require(b.beispiel(k))
                let z = x.schritt
                fragen.insert(z.frage)
                #expect(!x.ansage.contains(z.frage) && !z.ansage.contains(x.frage))
                #expect(z.ansage.hasPrefix(z.frage))
                #expect(z.rückmeldung(nil) == nil && z.rückmeldung(-1) == nil && z.rückmeldung(2) == nil)
                let wert = try #require(soll[g]?[i])
                try #require(z.antworten.count == 2 && Set(z.antworten).count == 2)
                #expect(z.antworten.contains(wert))
                try #require(x.antworten.count == 3)
                let schritt = g == .menge && i == 0
                    ? ["Erste Möglichkeit. Sie bleibt gleich.", "Zweite Möglichkeit. Sie wird kleiner."]
                    : ["Erste Möglichkeit. \(z.antworten[0]).", "Zweite Möglichkeit. \(z.antworten[1])."]
                let beispiel = ["Wahl 1. \(x.antworten[0]).", "Wahl 2. \(x.antworten[1]).", "Wahl 3. \(x.antworten[2])."]
                #expect(z.wahlansagen == schritt)
                #expect(x.wahlansagen == beispiel)
                #expect(z.ansage == ([z.frage] + schritt).joined(separator: " "))
                #expect(x.ansage == ([x.grund, x.frage] + beispiel).joined(separator: " "))
                if g == .stelle && i == 1 {
                    #expect(z.ansage.hasSuffix("Erste Möglichkeit. 405. Zweite Möglichkeit. 396."))
                }
                for (nr, wahl) in z.antworten.enumerated() {
                    let text = try #require(z.rückmeldung(nr))
                    #expect(z.ansage.contains(wahl))
                    #expect(!z.ansage.contains(text) && !x.ansage.contains(text))
                    #expect(text.hasPrefix("Das passt. ") == (wahl == wert))
                    #expect(text.hasPrefix("Prüfe den Schritt noch einmal. ") == (wahl != wert))
                    texte.insert(text)
                }
                if g == .bruch && i == 0 {
                    #expect(x.frage.contains("eine Hälfte") && x.frage.contains("ein Viertel"))
                }
                if g == .gleich && i == 1 { #expect(x.frage.contains("gleich viel wert")) }
                if g == .stelle && i == 1 {
                    #expect(x.frage.contains("einen Einer weg") && x.frage.contains("einen Zehner dazu"))
                }
                #expect(x.rückmeldung(nil) == nil)
                #expect(b == vor && b.frist(k, jetzt: 2) == termin)
            }
        }
        #expect(fragen.count == 14 && texte.count == 28)
        print("DENKSCHRITT-V1", fragen.count, texte.count)
    }

    @Test func begruendungTrenntOffeneUndAndereAntwortenAuchBeiMischungen() throws {
        var gesamt = 0, mitOffen = 0, mitBeidem = 0, ganzOffen = 0
        for g in Denkgebiet.allCases {
            for folge in 0..<27 {
                var b = Denkbuch()
                func stand() -> Denkkennung { b.kennung(g, ort: "Luzern", klasse: 1) }
                var offen = [Int](), anders = [Int]()
                var muster = folge
                for n in 1...3 {
                    let k = stand()
                    let ziel = k.aufgabe.ziel
                    let wahl: Int?
                    switch muster % 3 {
                    case 0: wahl = ziel
                    case 1: wahl = (ziel + 1) % 3; anders.append(n)
                    default: wahl = nil; offen.append(n)
                    }
                    muster /= 3
                    try #require(b.anwenden(k, .antwort(wahl, sicher: true), zeit: 10) == true)
                    if n < 3 {
                        let weiter = stand()
                        try #require(b.anwenden(weiter, .weiter, zeit: 10) == true)
                    }
                }
                let k = stand()
                let x = try #require(b.beispiel(k))
                #expect(x.grund.contains("offengelassen") == !offen.isEmpty)
                #expect(x.grund.contains("keine Wertung") == !offen.isEmpty)
                #expect(x.grund.contains("war deine Wahl anders") == !anders.isEmpty)
                #expect(x.grund.contains("Alle drei Wahlen passen") == (folge == 0))
                if let n = anders.first {
                    #expect(x.grund.contains("Bei Aufgabe \(n) war deine Wahl anders."))
                    #expect(x.grund.contains(g.aufgaben[n - 1].auftrag))
                } else if let n = offen.first {
                    #expect(x.grund.contains("Tipp zu Aufgabe \(n)"))
                    #expect(x.grund.contains(g.aufgaben[n - 1].tipp))
                }
                if !offen.isEmpty {
                    mitOffen += 1
                    if !anders.isEmpty { mitBeidem += 1 }
                    if offen.count == 3 {
                        #expect(x.grund.contains("alle drei Aufgaben offengelassen"))
                        ganzOffen += 1
                    } else {
                        let zahlen = offen.map { String($0) }.joined(separator: " und ")
                        #expect(x.grund.contains(zahlen + " offengelassen"))
                    }
                }
                try #require(b.anwenden(k, .nochmals, zeit: 86_410) == true)
                #expect(b.beispiel(k) == nil && b.beispiel(stand()) == nil)
                gesamt += 1
            }
        }
        #expect(gesamt == 189 && mitOffen == 133 && mitBeidem == 84 && ganzOffen == 7)
        print("DENKMISCHUNG-V1", gesamt, mitOffen, mitBeidem, ganzOffen)
    }

    @Test func vierzehnAndereAufgabenUndAlleZweiundvierzigAntworten() throws {
        let soll: [Denkgebiet: [String]] = [
            .menge: ["Vier", "Sechs"], .stelle: ["206", "415"], .gleich: ["Fünf", "Fünf"],
            .bruch: ["Eine Hälfte", "Beide sind gleich lang"], .laut: ["Schuh", "Tisch"],
            .wasser: ["Das Holzstück blieb oben", "Die Form änderte sich"],
            .schleife: ["Klatschen", "Stampfen"]
        ]
        var fragen = Set<String>(), anzahl = 0
        for g in Denkgebiet.allCases {
            for i in 0...1 {
                let (b, id) = try fertig(g, abweichung: i == 0)
                let vor = b
                let x = try #require(b.beispiel(id))
                fragen.insert(x.frage)
                #expect(!g.aufgaben.contains { $0.frage == x.frage })
                #expect(x.ansage.contains(x.frage))
                #expect(!x.ansage.contains(x.tipp))
                #expect(x.rückmeldung(nil) == nil)
                #expect(x.rückmeldung(-1) == nil && x.rückmeldung(3) == nil)
                let erwartet = try #require(soll[g]?[i])
                #expect(Set(x.antworten).count == 3)
                var antworten = Set<String>()
                for (j, wahl) in x.antworten.enumerated() {
                    let text = try #require(x.rückmeldung(j))
                    #expect(text.hasPrefix("Das passt. ") == (wahl == erwartet))
                    #expect(x.ansage.contains(wahl))
                    #expect(!x.ansage.contains(text))
                    antworten.insert(text)
                    anzahl += 1
                }
                #expect(antworten.count == 3)
                #expect(b == vor)
            }
        }
        #expect(fragen.count == 14 && anzahl == 42)
    }

    @Test func hilfenOffenUndUnsicherJeMitEigenerBegruendung() throws {
        for g in Denkgebiet.allCases {
            let offen = try fertig(g, offen: true)
            let hilfe = try fertig(g, tipp: true)
            let unsicher = try fertig(g, sicher: false)
            let ohne = try fertig(g)
            let kurz = try #require(offen.0.beispiel(offen.1))
            #expect(kurz.grund.contains("offengelassen"))
            let mitTipp = try #require(hilfe.0.beispiel(hilfe.1))
            let vorsichtig = try #require(unsicher.0.beispiel(unsicher.1))
            #expect(mitTipp.frage == kurz.frage && vorsichtig.frage == kurz.frage)
            #expect(mitTipp.grund.contains("Tipp"))
            #expect(vorsichtig.grund.contains("unsicher"))
            #expect(ohne.0.beispiel(ohne.1)?.frage != kurz.frage)
        }
    }

    @Test func rueckblickBeziehtSichGenauAufDieselbeRunde() throws {
        for g in Denkgebiet.allCases {
            var (b, k) = try fertig(g, abweichung: true, offen: true)
            let alt = b.runde(k)
            let r = b.rückblick(k)
            try #require(r.count == 2)
            #expect(r[0].wahl == "Wahl offengelassen")
            #expect(r[0].ansage.contains("Du lässt die Wahl offen."))
            let n = try #require(alt[1].wahl)
            #expect(r[1].wahl.contains(alt[1].id.aufgabe.antworten[n]))
            for i in 0...1 {
                #expect(r[i].id.schritt == i && r[i].id.gebiet == g)
                #expect(r[i].text == alt[i].text)
                #expect(r[i].ansage.contains(i == 0 ? "Du lässt die Wahl offen." : "Das passt hier noch nicht."))
                #expect(!r[i].ansage.contains("Aufgabe 3"))
            }
            let vorher = k
            let neu = b.anwenden(k, .nochmals, zeit: 86_402)
            try #require(neu)
            k = b.kennung(g, ort: "Bern", klasse: 3)
            #expect(b.rückblick(vorher).isEmpty && b.rückblick(k).isEmpty)
            #expect(b.beispiel(vorher) == nil && b.beispiel(k) == nil)
        }
    }

    @Test func jedeBestaetigteWahlKlingtWieDieAngeboteneMoeglichkeit() throws {
        var n = 0
        for g in Denkgebiet.allCases {
            for i in 0..<3 {
                var b = Denkbuch()
                for schritt in 0..<3 {
                    let k = b.kennung(g, ort: "Bern", klasse: 2)
                    let vorher = try #require(b.ansage(k, beobachtet: true))
                    let ok = b.anwenden(k, .antwort(i, sicher: true), zeit: 10)
                    try #require(ok)
                    let neu = b.kennung(g, ort: "Bern", klasse: 2)
                    let nach = try #require(b.ansage(neu, beobachtet: true)?.rückmeldung)
                    #expect(nach.hasPrefix("Deine Wahl. " + vorher.antworten[i] + ". "))
                    if schritt < 2 { b.anwenden(neu, .weiter, zeit: 10) }
                    n += 1
                }
            }
        }
        #expect(n == 63)
    }

    @Test func stofftiereErhaltenVorUndNachDerPauseNurDieEigeneHilfe() throws {
        var h = Lernreise()
        let nr = ID("MA.1.A.4.a", .luzern, 1)
        for schritt: Schritt in [.öffnen, .zurFrage, .abgeben(.zahl(.passend))] {
            try setze(&h, nr, schritt)
        }
        for abruf: Stationsjournal.Abruf in [.zuerst, .nachPause] {
            let angabe: Stationsjournal.Anwendung = abruf == .zuerst ? .üben : .unsicher
            let zeit: Int64 = abruf == .zuerst ? 100 : 86_500
            for zug: Stationsjournal.Eigenzug in [.beginnen, .festhalten(.papier), .vergleichen, .einschätzen(angabe)] {
                let ok = h.anwenden(.stationV1(nr, .eigenwegV1(abruf, zug)), zeit: zeit)
                try #require(ok)
            }
            let plan = try #require(h.stationen.nächsterSchritt(nr))
            #expect(!plan.text.contains("Birne"))
            #expect(plan.auftrag.contains("Bank"))
            #expect(plan.auftrag.contains("Schiebe ein Tier") == (abruf == .zuerst))
            #expect(plan.auftrag.contains("Auf welcher Bank") == (abruf == .nachPause))
        }
    }

    @Test func jedeZweiteAufgabeHatPassendeHinweiseFuerBeideAngaben() throws {
        var anzahl = 0
        for k in Reisekanton.allCases {
            for klasse in 1...6 {
                for fach in k.fächer(stufe: klasse) {
                    for s in Lernstation.angebot(k, klasse, fach: fach) {
                        var h = Lernreise()
                        let nr = ID(s.code, k, 1)
                        try abgeben(&h, nr, passt: true)
                        let paar = try #require(Wechselhilfe.register[nr.code])
                        for (i, wert) in [Stationsjournal.Anwendung.unsicher, .üben].enumerated() {
                            var direkt = h
                            try setze(&direkt, nr, .zweiteÖffnen)
                            try setze(&direkt, nr, .zweiteAngabe(wert))
                            let t = try #require(direkt.stationen.nächsterSchritt(nr))
                            #expect(t.grund.contains(paar.texte[i]))
                            #expect(t.grund.contains("ersten Aufgabe"))
                            var selbst = h
                            for zug: Stationsjournal.Eigenzug in [.beginnen, .festhalten(.papier), .vergleichen, .einschätzen(wert)] {
                                try setze(&selbst, nr, .eigenwegV1(.zuerst, zug))
                            }
                            let plan = try #require(selbst.stationen.nächsterSchritt(nr))
                            #expect(plan.auftrag == paar.texte[i])
                            anzahl += 1
                        }
                    }
                }
            }
        }
        #expect(anzahl == 5124)
    }

    @Test func werkMitOffenerAngabeBleibtAuchImAltenHeftLesbar() throws {
        let pfad = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: pfad) }
        let speicher = try Reisespeicher(basis: pfad, profileID: "hase") { $0.base64EncodedString() }
        var h = try speicher.laden()
        let code = "BG.1.A.1.a"
        let station = try #require(Lernstation.finden(code))
        func speichere(_ nr: ID, _ s: Schritt, _ zeit: Int64) throws {
            let alt = h
            let ok = h.anwenden(.stationV1(nr, s), zeit: zeit)
            try #require(ok)
            try speicher.speichern(h, nach: alt)
        }
        for i in 1...2 {
            let nr = ID(code, .luzern, i)
            let blick: Werkspur.Blick = i == 1 ? .offen : .ja
            let zeit: Int64 = i == 1 ? 100 : 172_900
            for s: Schritt in [.öffnen, .werk(.beginnen(0)), .werk(.einschätzen(blick)),
                               .werk(.beenden), .zurFrage, .abgeben(.wort(station.richtig))] {
                try speichere(nr, s, zeit)
            }
            if i == 1 {
                let t = try #require(h.stationen.nächsterSchritt(nr))
                #expect(t.weg == .praktisch && t.auftrag == station.merkmal)
                #expect(t.grund.contains("unsicher"))
            } else {
                try speichere(nr, .zweiteÖffnen, zeit)
                try speichere(nr, .zweiteAngabe(.passt), zeit)
                #expect(h.stationen.zweittermin(nr, jetzt: zeit) == 259_300)
                try speichere(nr, .eigenwegV1(.nachPause, .beginnen), 259_300)
            }
        }
        let neu = try speicher.laden()
        #expect(neu == h)
        #expect(neu.stationen.letzter(.luzern, code)?.arbeitsblatt?.weg.abruf == .nachPause)
    }

    @Test func korrigierterBewegungsplanBleibtVonAuslassenUnterscheidbar() throws {
        let nr = ID("BS.1.A.1.1a", .luzern, 1)
        let s = try #require(Lernstation.finden(nr.code))
        for überspringen in [false, true] {
            var h = Lernreise()
            try setze(&h, nr, .öffnen)
            let plan = try #require(h.stationen.blatt(.luzern, nr.code)?.plan)
            if überspringen {
                try setze(&h, nr, .planen(.auslassen))
            } else {
                let folge = try #require(s.folge)
                let plätze = folge.compactMap { plan.angebot.firstIndex(of: $0) }
                try #require(plätze.count == 3)
                for i in [0, 2, 1] { try setze(&h, nr, .planen(.legen(plätze[i]))) }
                try setze(&h, nr, .planen(.prüfen))
                try setze(&h, nr, .planen(.verbessern))
                for i in [1, 2] { try setze(&h, nr, .planen(.legen(plätze[i]))) }
                try setze(&h, nr, .planen(.prüfen))
            }
            try setze(&h, nr, .zurFrage)
            try setze(&h, nr, .abgeben(.wort(s.richtig)))
            let rat = try #require(h.stationen.nächsterSchritt(nr))
            #expect(rat.weg == .praktisch)
            #expect(rat.grund.contains("neuer Plan passt") != überspringen)
            #expect(rat.grund.contains("offen") == überspringen)
            try setze(&h, nr, .zweiteÖffnen)
            try setze(&h, nr, .zweiteAngabe(.passt))
            #expect(h.stationen.zweittermin(nr, jetzt: 100) == 86_500)
            let ok = h.anwenden(.stationV1(nr, .eigenwegV1(.nachPause, .beginnen)), zeit: 86_500)
            #expect(ok)
        }
    }

    @Test func musikBeziehtSichAufDasZuletztGelegteRaster() throws {
        let nr = ID("MU.1.A.1.a", .luzern, 1)
        let s = try #require(Lernstation.finden(nr.code))
        for art in 0...2 {
            var h = Lernreise()
            try setze(&h, nr, .öffnen)
            let r = try #require(h.stationen.blatt(.luzern, nr.code)?.musik)
            if art == 0 {
                try setze(&h, nr, .musik(.auslassen))
            } else {
                try setze(&h, nr, .musik(.zeichen))
                try setze(&h, nr, .musik(.wählen(r.gleich)))
                let vorlage = r.spur(.vorlage)
                for (i, ton) in vorlage.enumerated() {
                    let anders: Klangraster.Ton = ton == .c ? .d : .c
                    try setze(&h, nr, .musik(.legen(i, i == 0 ? anders : ton)))
                }
                try setze(&h, nr, .musik(.prüfen))
                if art == 2 {
                    try setze(&h, nr, .musik(.verbessern))
                    try setze(&h, nr, .musik(.legen(0, vorlage[0])))
                    try setze(&h, nr, .musik(.prüfen))
                }
            }
            try setze(&h, nr, .zurFrage)
            try setze(&h, nr, .auswahl)
            try setze(&h, nr, .abgeben(.wahl(s.richtig)))
            let t = try #require(h.stationen.nächsterSchritt(nr))
            #expect(t.weg == .praktisch)
            #expect(t.grund.contains(["blieb offen", "Vergleiche dein Raster", "neues Raster passt"][art]))
        }
    }

    @Test func wiederaufnahmeBleibtGetrenntVomStationsversuch() throws {
        let nr = ID("MA.1.C.2.a", .luzern, 1)
        var h = Lernreise()
        try abgeben(&h, nr, passt: false)
        let anfang = try #require(h.denkangebot(nr))
        let belege = h.stationen.belege
        for aktion in [Denkaktion.hilfe, .antwort(1, sicher: false), .weiter, .antwort(nil, sicher: false),
                       .weiter, .antwort(1, sicher: true), .nochmals] {
            let k = try #require(h.denkangebot(nr)).start
            #expect(h.nimmtAn(anfang, k))
            let zeit: Int64 = aktion == .nochmals ? 86_500 : 100
            let ok = h.anwenden(.denkV1(k, aktion), zeit: zeit)
            try #require(ok)
            #expect(h.stationen.belege == belege)
            #expect(h.stationen.termin(.luzern, nr.code, jetzt: zeit) == 86_500)
            let neu = try #require(h.denkangebot(nr))
            if h.denkbuch.termin(neu.start) != nil {
                #expect(neu.taste.hasPrefix("Zur fertigen Runde"))
                #expect(h.weiterlernen.isEmpty)
            } else {
                #expect(h.weiterlernen.first?.weg == .denk(neu.start))
            }
        }
        #expect(h.denkangebot(nr)?.start.lauf == 2)
    }

    @Test func jedeStelleDerGleichungenUndAlleWaagenschritte() throws {
        var b = Denkbuch()
        for i in 0...2 {
            let k = b.kennung(.gleich, ort: "Luzern", klasse: 1)
            #expect(k.waagenprobe(0) == nil)
            let ok = b.anwenden(k, .antwort(nil, sicher: false), zeit: 50)
            try #require(ok)
            let id = b.kennung(.gleich, ort: "Luzern", klasse: 1)
            let davor = b
            #expect(id.waagenprobe(-1) == nil)
            if i == 1 {
                for zahl in 0...5 {
                    let t = try #require(id.waagenprobe(zahl))
                    #expect(t.contains("noch \(12 - zahl) Gewichte"))
                    #expect(t.contains("nur der Beutel") == (zahl == 5))
                    if zahl < 4 { #expect(t.contains("\(5 - zahl) Gewichte und der Beutel")) }
                    if zahl == 4 { #expect(t.contains("ein Gewicht und der Beutel")) }
                }
                #expect(id.waagenprobe(6) == nil)
            } else {
                for zahl in 0...20 {
                    let t = try #require(id.waagenprobe(zahl))
                    let soll = i == 0 ? 7 : 6
                    #expect(t.contains("Beide Seiten sind gleich viel") == (zahl == soll))
                    if zahl != soll {
                        let links = i == 0 ? zahl < soll : zahl > soll
                        let wo = links ? "Links" : "Rechts"
                        #expect(t.hasSuffix("\(wo) sind es \(abs(zahl - soll)) mehr."))
                    }
                }
                #expect(id.waagenprobe(21) == nil)
            }
            #expect(b == davor)
            #expect(id.befehle.isEmpty)
            if i < 2 { b.anwenden(id, .weiter, zeit: 50) }
        }
    }

    @Test func dieGanzeBefehlsfolgeErstNachDerWahl() throws {
        var b = Denkbuch()
        let drei = ["Schritt", "Drehung", "Schritt", "Drehung", "Schritt", "Drehung"]
        let zwei = ["Klatschen", "Stampfen", "Klatschen", "Stampfen"]
        for i in 0...2 {
            let k = b.kennung(.schleife, ort: "Bern", klasse: 5)
            #expect(k.befehle.isEmpty)
            let ok = b.anwenden(k, .antwort(1, sicher: false), zeit: 60)
            try #require(ok)
            let id = b.kennung(.schleife, ort: "Bern", klasse: 5)
            #expect(id.befehle == (i == 2 ? zwei : drei))
            #expect(id.waagenprobe(0) == nil)
            if i < 2 { b.anwenden(id, .weiter, zeit: 60) }
        }
    }
}
