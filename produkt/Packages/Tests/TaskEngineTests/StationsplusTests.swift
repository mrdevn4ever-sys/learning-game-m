import Foundation
import Testing
@testable import TaskEngine

struct StationsplusTests {
    private typealias ID = Stationsjournal.Kennung
    private typealias Zug = Stationsjournal.Schritt

    private func spiel(_ h: inout Lernreise, _ a: Lernreise.Aktion, _ zeit: Int64 = 100) throws {
        let ok = h.anwenden(a, zeit: zeit)
        try #require(ok, "\(a)")
    }

    @discardableResult
    private func löse(_ h: inout Lernreise, _ code: String, hilfe: Bool = false) throws -> ID {
        let s = try #require(Lernstation.finden(code))
        let nr = h.stationen.nächste(h.kanton, code)
        try spiel(&h, .stationV1(nr, .öffnen))
        if hilfe { try spiel(&h, .stationV1(nr, .hilfe(1))) }
        try spiel(&h, .stationV1(nr, .zurFrageV2))
        let e = try #require(s.lesen(s.antworten[s.richtig]))
        try spiel(&h, .stationV1(nr, .abgeben(e)))
        return nr
    }

    // Die Zahlen stammen aus drei getrennten Durchgängen ohne Schlüssel.
    // Die zwölf präzisierten Fragen wurden in einem vierten Durchgang erneut gelöst.
    private var zahlentabelle: [String: Int] {
        let paare = """
        MA.1.A.1.a|2
        MA.1.A.1.b|5
        MA.1.A.1.c|64
        MA.1.A.1.d|6
        MA.1.A.1.e|804
        MA.1.A.1.f|9
        MA.1.A.1.g|7
        MA.1.A.1.h|65
        MA.1.A.2.a|5
        MA.1.A.2.b|9
        MA.1.A.2.c|53
        MA.1.A.2.d|31
        MA.1.A.2.e|377
        MA.1.A.2.f|4000
        MA.1.A.2.g|6
        MA.1.A.2.h|29
        MA.1.A.3.a|5
        MA.1.A.3.b|4
        MA.1.A.3.c|10
        MA.1.A.3.d|515
        MA.1.A.3.e|52
        MA.1.A.3.f|7
        MA.1.A.3.g|24
        MA.1.A.4.a|2
        MA.1.A.4.b|5
        MA.1.A.4.c|24
        MA.1.A.4.d|63
        MA.1.A.4.e|4
        MA.1.A.4.f|96
        MA.1.A.4.g|88
        MA.1.A.4.h|17
        MA.1.B.1.a|2
        MA.1.B.1.b|3
        MA.1.B.1.c|13
        MA.1.B.1.d|14
        MA.1.B.1.e|5
        MA.1.B.1.f|5
        MA.1.B.1.g|73
        MA.1.B.1.h|48
        MA.1.B.1.i|4
        MA.1.B.2.a|2
        MA.1.B.2.b|5
        MA.1.B.2.c|24
        MA.1.B.2.d|7
        MA.1.B.2.e|5
        MA.1.B.2.f|4
        MA.1.B.2.g|424
        MA.1.B.2.h|2
        MA.1.B.3.a|10
        MA.1.B.3.b|64
        MA.1.B.3.c|357
        MA.1.B.3.d|10
        MA.1.B.3.e|31
        MA.1.B.3.f|12
        MA.1.C.1.a|8
        MA.1.C.1.b|9
        MA.1.C.1.c|12
        MA.1.C.1.d|42
        MA.1.C.1.e|247
        MA.1.C.1.f|6
        MA.1.C.1.g|6
        MA.1.C.2.a|6
        MA.1.C.2.b|6
        MA.1.C.2.c|60
        MA.1.C.2.d|12
        MA.1.C.2.e|630
        MA.1.C.2.f|368
        MA.1.C.2.g|2
        MA.1.C.2.h|18
        MA.2.A.1.a|3
        MA.2.A.1.b|3
        MA.2.A.1.c|3
        MA.2.A.1.d|7
        MA.2.A.1.e|8
        MA.2.A.1.f|4
        MA.2.A.1.g|6
        MA.2.A.1.h|35
        MA.2.A.2.a|2
        MA.2.A.2.b|3
        MA.2.A.2.c|6
        MA.2.A.2.d|20
        MA.2.A.2.e|22
        MA.2.A.2.f|3
        MA.2.A.2.g|9
        MA.2.A.3.a|2
        MA.2.A.3.b|6
        MA.2.A.3.c|2
        MA.2.A.3.d|26
        MA.2.A.3.e|24
        MA.2.A.3.f|240
        MA.2.B.1.a|2
        MA.2.B.1.b|4
        MA.2.B.1.c|2
        MA.2.B.1.d|2
        MA.2.B.1.e|5
        MA.2.B.1.f|5
        MA.2.B.1.g|12
        MA.2.B.1.h|12
        MA.2.B.2.a|4
        MA.2.B.2.b|3
        MA.2.B.2.c|2
        MA.2.B.2.d|2
        MA.2.C.1.a|3
        MA.2.C.1.b|3
        MA.2.C.1.c|10
        MA.2.C.1.d|6
        MA.2.C.1.e|7
        MA.2.C.1.f|16
        MA.2.C.1.g|22
        MA.2.C.1.h|2
        MA.2.C.2.a|4
        MA.2.C.2.b|2
        MA.2.C.2.c|8
        MA.2.C.2.d|3
        MA.2.C.2.e|9
        MA.2.C.2.f|6
        MA.2.C.2.g|62
        MA.2.C.3.a|2
        MA.2.C.3.b|2
        MA.2.C.3.c|3
        MA.2.C.3.d|4
        MA.2.C.3.e|6
        MA.2.C.4.a|5
        MA.2.C.4.b|4
        MA.2.C.4.c|3
        MA.2.C.4.d|5
        MA.2.C.4.e|3
        MA.2.C.4.f|5
        MA.2.C.4.g|4
        MA.3.A.1.a|4
        MA.3.A.1.b|5
        MA.3.A.1.c|22
        MA.3.A.1.d|1
        MA.3.A.1.e|30
        MA.3.A.1.f|250
        MA.3.A.1.g|2
        MA.3.A.1.h|14
        MA.3.A.1.i|700
        MA.3.A.2.a|4
        MA.3.A.2.b|6
        MA.3.A.2.c|28
        MA.3.A.2.d|6
        MA.3.A.2.e|72
        MA.3.A.2.f|45
        MA.3.A.2.g|210
        MA.3.A.2.h|5
        MA.3.A.3.a|6
        MA.3.A.3.b|15
        MA.3.A.3.c|38
        MA.3.A.3.d|1100
        MA.3.A.3.e|1500
        MA.3.A.3.f|3
        MA.3.B.1.a|3
        MA.3.B.1.b|5
        MA.3.B.1.c|30
        MA.3.B.1.d|6
        MA.3.B.1.e|24
        MA.3.B.1.f|3
        MA.3.B.1.g|7
        MA.3.B.2.a|3
        MA.3.B.2.b|6
        MA.3.B.2.c|12
        MA.3.B.2.d|6
        MA.3.C.1.a|4
        MA.3.C.1.b|2
        MA.3.C.1.c|2
        MA.3.C.1.d|3
        MA.3.C.1.e|2
        MA.3.C.1.f|25
        MA.3.C.1.g|2
        MA.3.C.2.a|3
        MA.3.C.2.b|18
        MA.3.C.2.c|19
        MA.3.C.2.d|9
        MA.3.C.2.e|18
        MA.3.C.3.a|7
        MA.3.C.3.b|6
        MA.3.C.3.c|20
        MA.3.C.3.d|43
        MA.3.C.3.e|29
        MA.3.C.3.f|12
        """
        var ergebnis = [String: Int]()
        for zeile in paare.split(separator: "\n") {
            let teile = zeile.split(separator: "|")
            if teile.count == 2 { ergebnis[String(teile[0])] = Int(teile[1]) }
        }
        return ergebnis
    }

    @Test func zahlenaufgabenAnAllenMathematikstationenBeiderProfile() throws {
        let blind = zahlentabelle
        #expect(blind.count == 181 && Zahlenauftrag.aufträge.count == 181)
        for ort in Reisekanton.allCases {
            var gelesen = Set<String>()
            for klasse in 1...6 {
                let liste = Lernstation.angebot(ort, klasse)
                #expect(liste.count == [42, 30, 27, 24, 29, 29][klasse - 1])
                for s in liste {
                    let q = try #require(Zahlenauftrag.finden(s.code))
                    let ziel = try #require(blind[s.code])
                    #expect(q.klasse == klasse && q.stationstitel == s.titel && q.code == s.code)
                    #expect(q.titel != q.stationstitel)
                    let neu = gelesen.insert(q.code).inserted
                    #expect(neu && q.frage != s.frage && q.frage != s.wechsel)
                    #expect(q.prüfen(String(ziel)) == .gleich)
                    #expect(q.prüfen(String(ziel - 1)) == .kleiner)
                    #expect(q.prüfen(String(ziel + 1)) == .grösser)
                    #expect(q.lösung.contains(String(ziel)))
                    #expect(!q.frage.contains(q.lösung) && !q.tipp.contains(q.lösung))
                }
            }
            #expect(gelesen == Set(blind.keys))
        }
    }

    @Test func zahlentabelleVerwirftFalscheZuordnungUndAbgeschnitteneZeilen() {
        let quelle = Zahlenauftrag.inhalt
        let erste = String(quelle.prefix { $0 != "\n" })
        let teile = erste.components(separatedBy: "|")
        guard teile.count == 10 else { Issue.record("Unvollständiger Eintrag"); return }
        for (i, defekt) in [(0, "MA.9.Z.9.x"), (1, "7"), (2, "Andere Aufgabe"), (3, "Keine Frage"),
                            (4, "10000"), (4, "03"), (4, "-1"), (5, ""), (6, teile[5]), (7, ""), (8, ""),
                            (9, ""), (9, teile[2]), (9, "Clowns auf der Bühne")] {
            var verändert = teile
            verändert[i] = defekt
            let falsch = quelle.replacingOccurrences(of: erste, with: verändert.joined(separator: "|"))
            #expect(Zahlenauftrag.lesen(falsch).isEmpty)
        }
        #expect(Zahlenauftrag.lesen(quelle + "\n" + erste).isEmpty)
        #expect(Zahlenauftrag.lesen(quelle.replacingOccurrences(of: erste, with: "")).isEmpty)
    }

    @Test func zahlenfeldVergleichtNurDenWertUndSchreibtKeineEingabeInsEreignis() throws {
        let q = try #require(Zahlenauftrag.finden("MA.1.A.1.a"))
        #expect(q.titel == "Rote Autos suchen blaue Partner")
        #expect(q.prüfen(" 0002\n") == .gleich)
        for text in ["", " ", "zwei", "-2", "+2", "2.0", "2,0", "2 cm", "12345", "2 2",
                     "②", "2\n4", "2x", "2?", "０２", String(repeating: " ", count: 300) + "2"] {
            #expect(q.prüfen(text) == nil)
        }
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        let eins = try #require(q.prüfen("3981"))
        let zwei = try #require(q.prüfen("7305"))
        let a = try encoder.encode(Zahlenheft.Zug.prüfen(1, eins))
        let b = try encoder.encode(Zahlenheft.Zug.prüfen(1, zwei))
        #expect(a == b)
        let text = String(decoding: a, as: UTF8.self)
        #expect(!text.contains("3981") && !text.contains("7305"))
    }

    @Test func alleZahlenauftraegeDurchKorrekturUndErstDannSichtbareErklaerung() throws {
        var anzahl = 0
        for ort in Reisekanton.allCases {
            for q in Zahlenauftrag.aufträge.values {
                for mitTon in [false, true] {
                    var heft = Zahlenheft()
                    let id = heft.nächste(ort, q.code)
                    func zug(_ z: Zahlenheft.Zug) -> Bool {
                        heft.anwenden(id, z, ort: ort, klasse: q.klasse, zeit: 100)
                    }
                    func text() throws -> String {
                        let b = try #require(heft.letztes(ort, q.code))
                        return try #require(q.lesetext(b))
                    }
                    try #require(zug(.starten) == true)
                    let anfang = try text()
                    #expect(anfang.contains(q.frage) && !anfang.contains(q.lösung) && !anfang.contains(q.zeigen))
                    #expect(!anfang.contains(q.schritt) && !anfang.contains(q.tipp))
                    if mitTon { try #require(zug(.hören) == true) }
                    try #require(zug(.prüfen(1, .kleiner)) == true)
                    let erst = try text()
                    #expect(erst.contains("kleiner") && !erst.contains(q.lösung))
                    try #require(zug(.hilfe(1)) == true)
                    let tipp = try text()
                    #expect(tipp.contains(q.tipp) && !tipp.contains(q.schritt) && !tipp.contains(q.lösung))
                    try #require(zug(.hilfe(2)) == true)
                    let hilfe = try text()
                    #expect(hilfe.contains(q.schritt) && !hilfe.contains(q.lösung) && !hilfe.contains(q.zeigen))
                    try #require(zug(.prüfen(2, .gleich)) == true)
                    let vergleich = try text()
                    #expect(vergleich.contains(q.lösung) && vergleich.contains(q.zeigen))
                    try #require(zug(.einschätzen(.gezeigt)) == true)
                    let b = try #require(heft.letztes(ort, q.code))
                    #expect(b.abgaben.map(\.hilfen) == [0, 2])
                    #expect(b.abgaben.map(\.vorlesen) == [mitTon, mitTon])
                    #expect(heft.termin(id, jetzt: 100) == 86500)
                    anzahl += 1
                }
            }
        }
        #expect(anzahl == 724)
    }

    @Test func zahlenschrittePruefenReihenfolgeHerkunftUndZeit() throws {
        var h = Zahlenheft()
        let id = h.nächste(.luzern, "MA.1.A.1.a")
        func zug(_ s: Zahlenheft.Zug, _ soll: Bool) throws {
            let alt = h
            let ok = h.anwenden(id, s, ort: .luzern, klasse: 1, zeit: 101)
            try #require(ok == soll)
            if !soll { #expect(alt == h) }
        }
        for (k, ort, klasse, zeit) in [(id, Reisekanton.bern, 1, Int64(101)), (id, .luzern, 2, 101),
             (id, .luzern, 1, -1), (id, .luzern, 1, 253_402_300_800),
             (h.nächste(.luzern, "D.1.A.1.a"), .luzern, 1, 101),
             (h.nächste(.luzern, "unbekannt"), .luzern, 1, 101)] {
            let ok = h.anwenden(k, .starten, ort: ort, klasse: klasse, zeit: zeit)
            #expect(!ok && h.blätter.isEmpty)
        }
        try zug(.prüfen(1, .gleich), false)
        try zug(.starten, true)
        try zug(.starten, false)
        try zug(.einschätzen(.üben), false)
        try zug(.hilfe(2), false)
        try zug(.prüfen(2, .gleich), false)
        try zug(.hören, true)
        try zug(.hören, false)
        try zug(.hilfe(1), true)
        try zug(.hilfe(1), false)
        try zug(.prüfen(1, .grösser), true)
        try zug(.prüfen(1, .gleich), false)
        try zug(.prüfen(2, .kleiner), true)
        try zug(.auflösen, false)
        try zug(.hilfe(2), false)
        try zug(.prüfen(3, .gleich), false)
        try zug(.einschätzen(.üben), true)
        try zug(.einschätzen(.gezeigt), false)
        let b = try #require(h.blätter.last)
        #expect(b.rückmeldung?.contains("zwischen") == true)
        let anders = try #require(Zahlenauftrag.finden("MA.1.A.1.b"))
        #expect(anders.lesetext(b) == nil)
    }

    @Test func zahlentermineBehaltenFruehereFristUndWertenUhrsprungNichtAlsPause() throws {
        var h = Zahlenheft()
        let code = "MA.1.A.1.a"
        func runde(_ zeit: Int64, _ art: Zahlenheft.Angabe, ton: Bool) throws -> Zahlenheft.Kennung {
            let id = h.nächste(.luzern, code)
            var züge: [Zahlenheft.Zug] = [.starten]
            if ton { züge.append(.hören) }
            züge += [.prüfen(1, .gleich), .einschätzen(art)]
            for s in züge {
                let ok = h.anwenden(id, s, ort: .luzern, klasse: 1, zeit: zeit)
                try #require(ok)
            }
            return id
        }
        let a = try runde(100, .gezeigt, ton: true)
        #expect(h.termin(a, jetzt: 100) == 86500)
        let b = try runde(200, .gezeigt, ton: false)
        #expect(h.termin(a, jetzt: 200) == nil && h.termin(b, jetzt: 200) == 86500)
        #expect(h.blätter.last?.schonGeübt == true)
        let c = try runde(86500, .gezeigt, ton: false)
        #expect(h.termin(c, jetzt: 86500) == 345700)
        #expect(h.termin(c, jetzt: 86499) == nil)
        h.gerätezeit(4)
        #expect(h.termin(c, jetzt: 500000) == nil)
        let d = try runde(500000, .offen, ton: false)
        #expect(h.termin(d, jetzt: 500000) == 586400)
        let e = try runde(0, .gezeigt, ton: false)
        #expect(h.termin(e, jetzt: 900000) == nil)
        let f = try runde(253_402_300_799, .gezeigt, ton: false)
        #expect(h.termin(f, jetzt: 253_402_300_799) == nil)
    }

    @Test func zahlenspielstandNachNeustartUndProfilwechselOhneRohwert() throws {
        let basis = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: basis, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: basis) }
        func speicher(_ profil: String) throws -> Reisespeicher {
            try Reisespeicher(basis: basis, profileID: profil) { $0.base64EncodedString() }
        }
        let archiv = try speicher("hase")
        var h = Lernreise()
        let id = h.zahlenheft.nächste(.luzern, "MA.1.A.1.a")
        func speichern(_ schritt: Lernreise.Aktion) throws {
            let alt = h
            try spiel(&h, schritt, Int64(h.schritte.count + 1))
            try archiv.speichern(h, nach: alt)
            let neu = try speicher("hase").laden()
            #expect(neu == h)
            h = neu
        }
        try speichern(.zahlenaufgabeV1(id, .starten))
        try speichern(.zahlenaufgabeV1(id, .prüfen(1, .grösser)))
        try speichern(.zahlenaufgabeV1(id, .hilfe(1)))
        #expect(h.weiterlernen.first?.weg == .zahlenaufgabe(id))
        #expect(h.weiterlernen.first?.hinweis.contains("zweites Mal") == true)
        try speichern(.profil(.bern, 1))
        #expect(h.weiterlernen.isEmpty && h.zahlenheft.letztes(.bern, id.code) == nil)
        let fremd = h.anwenden(.zahlenaufgabeV1(id, .auflösen), zeit: 5)
        #expect(!fremd)
        try speichern(.profil(.luzern, 1))
        #expect(h.weiterlernen.first?.weg == .zahlenaufgabe(id))
        try speichern(.zahlenaufgabeV1(id, .prüfen(2, .gleich)))
        #expect(h.weiterlernen.first?.hinweis.contains("Zeige") == true)
        try speichern(.zahlenaufgabeV1(id, .einschätzen(.gezeigt)))
        #expect(h.weiterlernen.isEmpty)
        let fremdesHeft = try speicher("vogel").laden()
        #expect(fremdesHeft.zahlenheft.blätter.isEmpty)
        let bericht = try #require(h.bericht(teile: [.stationen]))
        #expect(bericht.contains("Abgabe 1 · Zahl grösser") && bericht.contains("Abgabe 2 · Zahl passt"))
        #expect(bericht.contains("Hilfen 0 von 2") && bericht.contains("Hilfen 1 von 2"))
        #expect(h.bericht(teile: [.kurz]) == nil)
        try archiv.löschen(h)
        let leer = try speicher("hase").laden()
        #expect(leer == Lernreise())
    }

    @Test func zahlenselbstvergleichBleibtVonDerStationUndVonAbgabenGetrennt() throws {
        var h = Lernreise()
        let alt = try löse(&h, "MA.1.A.1.a")
        let station = try #require(h.stationen.letzter(.luzern, alt.code))
        let id = h.zahlenheft.nächste(.luzern, alt.code)
        try spiel(&h, .zahlenaufgabeV1(id, .starten))
        try spiel(&h, .zahlenaufgabeV1(id, .auflösen))
        try spiel(&h, .zahlenaufgabeV1(id, .einschätzen(.offen)))
        let b = try #require(h.zahlenheft.blätter.last)
        #expect(b.abgaben.isEmpty && b.selbstVerglichen && b.bericht.contains("Keine Zahl abgegeben"))
        #expect(h.stationen.letzter(.luzern, alt.code) == station)
        #expect(h.zahlenheft.termin(id, jetzt: 100) == 86500)
    }

    @Test func ersteFrageOderZweiteArbeitIstEineWahlOhneEintrag() throws {
        for ort in Reisekanton.allCases {
            var h = Lernreise()
            if ort != h.kanton { try spiel(&h, .profil(ort, 1)) }
            let id = try löse(&h, "MA.1.A.4.a")
            let s = try #require(Lernstation.finden(id.code))
            try spiel(&h, .stationV1(id, .zweiteÖffnen))
            try spiel(&h, .stationV1(id, .zweiteAngabe(.passt)))
            let ab: Int64 = 259_300
            let vorher = h
            for jetzt in [ab - 1, ab, ab + 1] {
                let p = Wiederblick(h, jetzt: jetzt)
                #expect(p.punkte.contains { $0.weg == .station(id.code) } == (jetzt >= ab))
                #expect(h.stationen.abrufBereit(id, jetzt: jetzt) == (jetzt >= ab))
                #expect(h.stationen.einstieg(s, kanton: ort, klasse: 1) == .wählen(id))
                #expect(h.stationen.einstieg(s, kanton: ort, klasse: 2) == nil)
            }
            #expect(h == vorher)
            let neu = try #require(h.stationen.neuerVersuch(statt: id, station: s, kanton: ort, klasse: 1))
            #expect(neu.nummer == 2)
            try spiel(&h, .stationV1(neu, .öffnen), ab)
            #expect(h.stationen.einstieg(s, kanton: ort, klasse: 1) == .fortsetzen(neu))
            #expect(h.stationen.neuerVersuch(statt: id, station: s, kanton: ort, klasse: 1) == nil)
            #expect(h.stationen.belege == vorher.stationen.belege)
        }
    }

    @Test func nachAbrufBleibtDieFrageFaelligUndDerVergleichZunaechstVerdeckt() throws {
        var h = Lernreise()
        let id = try löse(&h, "MA.1.A.4.a")
        let s = try #require(Lernstation.finden(id.code))
        try spiel(&h, .stationV1(id, .zweiteÖffnen))
        try spiel(&h, .stationV1(id, .zweiteAngabe(.unsicher)))
        let ab: Int64 = 86_500
        try spiel(&h, .stationV1(id, .eigenwegV1(.nachPause, .beginnen)), ab)
        #expect(h.stationen.einstieg(s, kanton: .luzern, klasse: 1) == .fortsetzen(id))
        #expect(h.zusatzwege(id).isEmpty)
        let arbeit = try #require(h.stationen.letzter(.luzern, id.code)?.arbeitsblatt)
        #expect(arbeit.kontrolle == nil && !arbeit.vorlesen.contains(s.pruefen))
        for zug: Stationsjournal.Eigenzug in [.festhalten(.papier), .vergleichen, .ohneAngabe] {
            try spiel(&h, .stationV1(id, .eigenwegV1(.nachPause, zug)), ab)
        }
        #expect(h.stationen.stand(.luzern, id.code, jetzt: ab) == .fällig)
        #expect(h.stationen.einstieg(s, kanton: .luzern, klasse: 1) == .beginnen(ID(id.code, .luzern, 2)))
        #expect(!h.stationen.abrufBereit(id, jetzt: ab))
    }

    @Test func nachAuswahlSelbstSchreibenErhaeltPlaetzeUndVermerktHilfe() throws {
        for platz in [false, true] {
            for code in ["MA.1.A.4.a", "D.4.A.1.c"] {
                var h = Lernreise()
                let id = ID(code, .luzern, 1)
                let s = try #require(Lernstation.finden(code))
                for z: Zug in [.öffnen, .zurFrageV2, .auswahlV2(vertauscht: platz)] {
                    try spiel(&h, .stationV1(id, z))
                }
                let vorher = try #require(h.stationen.blatt(.luzern, code))
                let wert = try #require(s.lesen(code.hasPrefix("D.") ? "N" : "2"))
                let falsch = h.anwenden(.stationV1(id, .abgeben(wert)), zeit: 100)
                #expect(!falsch)
                try spiel(&h, .stationV1(id, .selbstSchreibenV1))
                for z: Zug in [.selbstSchreibenV1, .auswahl, .auswahlV2(vertauscht: !platz), .abgeben(.wahl(0))] {
                    let vor = h
                    let ok = h.anwenden(.stationV1(id, z), zeit: 100)
                    #expect(!ok && h == vor)
                }
                try spiel(&h, .stationV1(id, .auswahlWiederZeigenV1))
                #expect(h.stationen.blatt(.luzern, code)?.antworten == vorher.antworten)
                try spiel(&h, .stationV1(id, .selbstSchreibenV1))
                try spiel(&h, .stationV1(id, .abgeben(wert)))
                let b = try #require(h.stationen.letzter(.luzern, code))
                #expect(b.passt && b.hilfeGenutzt && !b.blatt.auswahl)
                #expect(b.erklärung.contains("schon sichtbar") && b.bericht.contains("nach geöffneter Auswahl"))
                #expect(h.stationen.termin(.luzern, code, jetzt: 100) == 86_500)
            }
        }
    }

    @Test func schreibenNachWahlUeberNeustartAuchBeiAltemJournal() throws {
        let basis = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: basis) }
        var h = Lernreise()
        let id = ID("MA.1.A.4.a", .luzern, 1)
        let züge: [Zug] = [.öffnen, .zurFrage, .auswahl, .selbstSchreibenV1, .zurück, .zurFrageV2,
                           .auswahlWiederZeigenV1, .selbstSchreibenV1, .abgeben(.zahl(.passend))]
        for z in züge {
            let alt = h
            try spiel(&h, .stationV1(id, z))
            let speicher = try Reisespeicher(basis: basis, profileID: "hase", prüfsumme: { String($0.count) })
            try speicher.speichern(h, nach: alt)
            let geladen = try speicher.laden()
            try #require(geladen == h)
            h = geladen
        }
        #expect(h.stationen.letzter(.luzern, id.code)?.blatt.nachAuswahl == true)
    }

    @Test func bruecheExaktMitGegenwertUndOhneTeiltreffer() throws {
        for (code, z, n, a, b) in [("MA.1.A.3.f", 3, 8, 1, 4), ("MA.1.C.1.g", 1, 6, 1, 3)] {
            let s = try #require(Lernstation.finden(code))
            #expect(s.bruchfrage)
            for i in 1...120 {
                #expect(s.lesen("\(z * i) / \(n * i)") == .wort(s.richtig))
                #expect(s.lesen("\(a * i)/\(b * i)") == .wort(1 - s.richtig))
            }
            for t in ["3/0", "3//8", "3/8abc", "3/8 + 0", "3 / 8 /", "1/7", "-1/6", "3/8.", "1 2/32",
                      "3/8 oder 1/6", "a", "/8", "1/", "0000003/0000008", "1/600000000000000000000"] {
                #expect(s.lesen(t) == nil)
            }
        }
        let ganz = try #require(Lernstation.finden("MA.1.A.4.a"))
        #expect(ganz.lesen("4/2") == nil)
    }

    @Test func kurzeFormenBleibenAnDieGenaueFrageGebunden() throws {
        let paare: [(String, [String], [String])] = [
            ("D.1.A.1.c", ["rufen","laut","Er ruft"], ["flüstern","flüstert","Er flüstert","leise","ganz leise"]),
            ("D.1.A.1.d", ["Tisch"], ["Flasche"]),
            ("D.1.B.1.a", ["unter das Haus","unter dem Haus"], ["über das Haus","über dem Haus","über das Dach","über dem Dach"]),
            ("D.2.A.1.a", ["Lara"], ["Mara"]),
            ("D.2.A.1.d", ["Fahne","die Fahne"], ["Fahrt","die Fahrt"]),
            ("D.2.A.1.e", ["Tasse Tee"], ["Becher Milch"]),
            ("D.2.B.1.b", ["in einer Hülse","in der Hülse"], ["neben einer Hülse","neben der Hülse"]),
            ("D.4.A.1.c", ["M"], ["N"]),
            ("D.4.D.1.a", ["schleicht"], ["hüpft"]),
            ("D.4.F.1.a", ["D","Das","Das Rad dreht sich."], ["d","das","das Rad dreht sich."]),
            ("D.4.F.1.b", ["Scht"], ["St"]),
            ("D.4.F.1.c", ["nach Stifte","Nach Stifte","vor und"], ["nach Hefte","Nach Hefte","vor Stifte"]),
            ("D.5.C.1.a", ["Mund"], ["Haus"]),
            ("D.5.C.1.b", ["4","vier","vier Wörter","4 Wörter"], ["3","drei","drei Wörter","3 Wörter"]),
            ("D.5.D.1.a", ["müde","Müde"], ["gähnt","Gähnt"]),
            ("D.5.D.1.b", ["Mond, Licht","Mond + Licht"], ["Mond, Lampe","Mond + Lampe"]),
            ("D.5.E.1.a", ["O"], ["N"]),
            ("D.5.E.1.b", ["Sp"], ["Schp"])
        ]
        for (code, links, rechts) in paare {
            let s = try #require(Lernstation.finden(code))
            #expect(s.hatKurzformen)
            for (i, liste) in [links, rechts].enumerated() {
                for t in liste {
                    #expect(s.lesen(t) == .wort(i))
                    #expect(s.lesen("nicht " + t) == nil)
                    #expect(s.lesen(t + " oder " + s.antworten[1 - i]) == nil)
                }
            }
        }
        #expect(Lernstation.finden("D.4.F.1.b")?.lesen("st") == nil)
        #expect(Lernstation.finden("D.5.E.1.b")?.lesen("sp") == nil)
        #expect(Lernstation.finden("D.4.A.1.c")?.lesen("N") == .wort(1))
        #expect(Lernstation.finden("D.5.C.1.b")?.lesen("3") == .wort(1))
        #expect(Lernstation.finden("D.5.D.1.a")?.lesen("gähnt") == .wort(1))
    }

    @Test func vierPositiveWerteMitMittelwertFuenfUndSpannweiteUeberDreizehn() throws {
        var maxima = Set<Int>()
        for b in 1...20 {
            for c in b...20 {
                let d = 19 - b - c
                if d >= c && d - 1 > 13 { maxima.insert(d) }
            }
        }
        #expect(maxima == [15, 16, 17])
        let inhalt = try #require(Kapitelschritt.lesen(Kapitelschritt.inhalt)?["mathematik-6-praxis-v1"])
        #expect(inhalt.schritt.contains("15, 16 oder 17"))
    }

    @Test func filterKannLetzteOffeneAufgabeNichtVerbergen() throws {
        var h = Lernreise()
        for s in Lernstation.angebot(.luzern, 1).prefix(7) {
            let id = h.stationen.nächste(.luzern, s.code)
            try spiel(&h, .stationV1(id, .öffnen))
        }
        let alle = h.weiterlernen
        try #require(alle.count == 7)
        let rest = Array(alle.suffix(1))
        #expect(Weiterstelle.sichtbar(alle, ausgeklappt: true, suche: "kein solcher Titel").isEmpty)
        #expect(Weiterstelle.sichtbar(rest, ausgeklappt: true, suche: "kein solcher Titel") == rest)
        #expect(Weiterstelle.sichtbar(alle, ausgeklappt: false, suche: "kein solcher Titel") == alle)
    }

    @Test func beideKantoneUndAlleKlassenMitAllenZusatzwegen() throws {
        var gesamt = 0, anzahl = 0, ziele = Set<Reisefach>()
        for ort in Reisekanton.allCases {
            var stationen = 0, wege = 0
            for klasse in 1...6 {
                var h = Lernreise()
                if ort != h.kanton || klasse != h.stufe { try spiel(&h, .profil(ort, klasse)) }
                let fälle = Forscherfall.forschungsfälle(klasse: klasse, kanton: ort)
                let tage = Tagesweg.angebot(ort, klasse: klasse)
                for fach in h.fächer {
                    for s in Lernstation.angebot(ort, klasse, fach: fach) {
                        gesamt += 1
                        let nr = ID(s.code, ort, 1)
                        // Bestehende Wege vollständig und unabhängig vom neuen Fall prüfen.
                        let mit = h.übungen(s, von: nr, führen: true).filter { $0.weg != .fallprobe }
                        let allein = h.übungen(s, von: nr, führen: false).filter { $0.weg != .fallprobe }
                        var soll = Set<String>()
                        if fach == .deutsch || fach == .mathematik { soll.insert("paar") }
                        if fach == .franzoesisch || fach == .englisch {
                            soll.formUnion(["wort-verstehen", "wort-schreiben", "satz"])
                        }
                        for w in tage where w.station == s {
                            soll.insert("kurz-" + w.id)
                            ziele.insert(w.frage.fach)
                        }
                        for f in fälle where f.fach == fach && f.code == s.code { soll.insert("spur-" + f.id) }
                        try #require(soll == Set(mit.map(\.kennung)) && soll == Set(allein.map(\.kennung)), "\(ort) \(s.code)")
                        #expect(Set(mit.map(\.id)).count == mit.count && soll.count == mit.count)
                        #expect(mit.allSatisfy { $0.von == nr && !$0.begonnen && !$0.hinweis.isEmpty && !$0.titel.isEmpty })
                        if !mit.isEmpty { stationen += 1 }
                        wege += mit.count
                    }
                }
            }
            #expect(stationen == 629)
            #expect(wege == (ort == .luzern ? 929 : 930))
            anzahl += wege
        }
        #expect(gesamt == 2562 && anzahl == 1859 && ziele.count == 11)
    }

    @Test func zuletztBegonnenesPaarUndKurzfrageSindVonDerStationGetrennt() throws {
        let code = "MA.1.B.2.a"
        for hilfe in [false, true] {
            var h = Lernreise()
            let id = try löse(&h, code, hilfe: hilfe)
            let journal = h.stationen
            let r = h.zusatzwege(id)
            try #require(r.count == 2)
            let ziel = "mathematik-1-paare-zusatz"
            #expect(r.first?.weg == (hilfe ? .paar : .kurz(ziel)))
            if hilfe {
                let frei = h.freiheft.nächste(ziel, ort: .luzern)
                try spiel(&h, .freiversuchV1(frei, .beginnen))
                #expect(h.zusatzwege(id).first?.weg == .kurz(ziel))
            } else {
                let start = h.mathejournal.nächste(.luzern, code)
                try spiel(&h, .mathepaarV1(start, .beginnen))
                let nr = try #require(h.mathejournal.blatt(.luzern, code)?.id)
                try spiel(&h, .mathepaarV1(nr, .hilfe))
                #expect(h.zusatzwege(id).first?.weg == .paar)
            }
            #expect(h.zusatzwege(id).first?.begonnen == true)
            #expect(h.stationen == journal && h.erreichbar(r[0]))
            try spiel(&h, .stationV1(id, .eigenwegV1(.zuerst, .beginnen)))
            #expect(!h.erreichbar(r[0]) && h.zusatzwege(id).isEmpty)
        }
    }

    @Test func verweiseVerfallenBeiAnderemProfilUndNeuemVersuch() throws {
        var h = Lernreise()
        let id = try löse(&h, "MA.2.A.1.b")
        let ziel = try #require(h.zusatzwege(id).first)
        #expect(ziel.weg == .paar && h.erreichbar(ziel))
        try spiel(&h, .profil(.bern, 1))
        #expect(!h.erreichbar(ziel))
        try spiel(&h, .profil(.luzern, 2))
        #expect(!h.erreichbar(ziel))
        try spiel(&h, .profil(.luzern, 1))
        #expect(h.erreichbar(ziel))
        let neu = h.stationen.nächste(.luzern, id.code)
        try spiel(&h, .stationV1(neu, .öffnen))
        #expect(!h.erreichbar(ziel) && h.zusatzwege(neu).isEmpty)
    }

    @Test func sprachenRichtungWechseltBeiUnsicherheitOhneEineUebungAbzugeben() throws {
        for ort in Reisekanton.allCases {
            var h = Lernreise()
            try spiel(&h, .profil(ort, 3))
            let fach: Reisefach = ort == .luzern ? .englisch : .franzoesisch
            let s = try #require(Lernstation.angebot(ort, 3, fach: fach).first)
            let id = try löse(&h, s.code)
            let sprache = h.sprache
            #expect(h.zusatzwege(id).first?.weg == .wort(.schreiben))
            try spiel(&h, .stationV1(id, .zweiteÖffnen))
            try spiel(&h, .stationV1(id, .zweiteAngabe(.unsicher)))
            #expect(h.zusatzwege(id).first?.weg == .wort(.verstehen))
            #expect(h.zusatzwege(id).contains { $0.weg == .satz })
            #expect(h.sprache == sprache)
        }
    }

    @Test func forscherfallHatDenselbenCodeWieDieAbgegebeneStation() throws {
        var h = Lernreise()
        let id = ID("NMG.1.6.a", .luzern, 1)
        for z: Zug in [.forschen(UUID()), .aufdecken(.ohneText), .zurFrageV2,
                       .auswahlV2(vertauscht: false), .abgeben(.wahl(0))] {
            try spiel(&h, .stationV1(id, z))
        }
        let spur = try #require(h.zusatzwege(id).first { $0.weg == .spur("spur-1-1-v1") })
        let alt = h.stationen
        let nr = h.forschen.einstieg(.luzern, "spur-1-1-v1")
        #expect(h.forschen.blatt(nr)?.runde.fall.code == spur.von.code)
        #expect(h.stationen == alt && h.forschen.letzter(.luzern, nr.fallID) == nil)
    }

    @Test func vierWerkplaetzeJeKlasseMitDerselbenFundstelleInBeidenKantonen() throws {
        let karten = Erklärkarte.versuche
        #expect(karten.count == 24)
        #expect(Set(karten.map(\.code)).count == 24)
        #expect(Set(karten.map(\.titel)).count == 24)
        for klasse in 1...6 {
            for fach in [Reisefach.gestalten, .technik, .sport, .musik] {
                let k = try #require(Erklärkarte.werkplatz(fach, klasse: klasse, ort: .bern))
                #expect(k == Erklärkarte.werkplatz(fach, klasse: klasse, ort: .luzern))
                let s = try #require(Lernstation.finden(k.code))
                #expect(s.fach == fach && s.klasse == klasse && k.praktisch)
                let texte = [k.titel, k.einstieg, k.hilfe, k.frage, k.beispiel, k.weiter, k.vergleich]
                #expect(Set(texte).count == 7)
                #expect(texte.allSatisfy { !$0.isEmpty && $0.count <= 200 })
                #expect(k.frage.contains("?"))
                #expect(k.weiter != s.wechsel && k.vergleich != s.pruefen)
            }
        }
        #expect(Erklärkarte.werkplatz(.musik, klasse: 0, ort: .luzern) == nil)
        #expect(Erklärkarte.werkplatz(.sport, klasse: 7, ort: .bern) == nil)
        #expect(Erklärkarte.werkplatz(.mathematik, klasse: 2, ort: .bern) == nil)
    }

    @Test func eigenerVersuchNurBeiGenauEinemDirektenWeg() throws {
        for ort in Reisekanton.allCases {
            var zähler = 0, praxis = 0, mehrere = 0
            for klasse in 1...6 {
                var h = Lernreise()
                if ort != h.kanton || klasse != h.stufe { try spiel(&h, .profil(ort, klasse)) }
                for fach in h.fächer {
                    for s in Lernstation.angebot(ort, klasse, fach: fach) {
                        let id = ID(s.code, ort, 1)
                        let wege = h.übungen(s, von: id, führen: false)
                        let angebot = Erklärkarte.zurAntwort(s, id: id, wege: wege)
                        if wege.count == 1 {
                            let k = try #require(angebot, "\(s.code)")
                            #expect(k.code == s.code && k.klasse == klasse)
                            if k.praktisch {
                                praxis += 1
                                #expect(k == Erklärkarte.werkplatz(fach, klasse: klasse, ort: ort))
                            } else {
                                #expect(k.beispiel == s.beispiel && k.vergleich == s.wissen)
                                #expect(k.hilfe == s.tipp && k.einstieg.contains(s.ziel))
                            }
                            zähler += 1
                        } else {
                            #expect(wege.count > 1 && angebot == nil)
                            mehrere += 1
                        }
                    }
                }
            }
            #expect(zähler == 1117 && praxis == 24 && mehrere == 164)
        }
    }

    @Test func erklaerversuchVerwirftFremdeUndFehlendeZiele() throws {
        let h = Lernreise()
        let s = try #require(Lernstation.finden("MU.4.B.1.1a"))
        let id = ID(s.code, h.kanton, 1)
        let ziele = h.übungen(s, von: id, führen: true)
        #expect(Erklärkarte.zurAntwort(s, id: id, wege: ziele) != nil)
        #expect(Erklärkarte.zurAntwort(s, id: ID(s.code, h.kanton, 2), wege: ziele) == nil)
        #expect(Erklärkarte.zurAntwort(s, id: ID(s.code, .bern, 1), wege: ziele) == nil)
        #expect(Erklärkarte.zurAntwort(s, id: id, wege: []) == nil)
        #expect(Erklärkarte.zurAntwort(s, id: id, wege: ziele + ziele) == nil)
        let anderes = try #require(Lernstation.finden("BS.3.B.1.1a"))
        #expect(Erklärkarte.zurAntwort(anderes, id: id, wege: ziele) == nil)
    }

    @Test func hoertextEnthaeltKeinenVerdecktenVergleich() {
        for k in Erklärkarte.versuche {
            var v = Erklärversuch(k)
            #expect(v.zeilen == [k.einstieg, k.frage])
            #expect(!v.vorlesen.contains(k.beispiel) && !v.vorlesen.contains(k.hilfe))
            v.helfen()
            v.helfen()
            #expect(v.zeilen == [k.einstieg, k.frage, k.hilfe] && v.vorlesen.contains(k.hilfe))
            v.weiter(von: .start)
            #expect(v.zeilen == [k.beispiel, k.frage] && !v.vorlesen.contains(k.vergleich))
            v.weiter(von: .beispiel)
            #expect(v.zeilen == [k.weiter] && !v.vorlesen.contains(k.vergleich))
            #expect(!v.vorlesen.contains(k.beispiel))
            v.weiter(von: .selbst)
            #expect(v.zeilen == [k.weiter, k.vergleich] && v.vorlesen.contains(k.vergleich))
            v.zurück()
            #expect(!v.vorlesen.contains(k.vergleich))
            v.weiter(von: .selbst)
            v.weiter(von: .vergleich)
            #expect(v == Erklärversuch(k))
        }
    }

    @Test func falscheReihenfolgeUndDoppeltippenZeigenKeineLoesung() throws {
        let k = try #require(Erklärkarte.werkplatz(.technik, klasse: 4, ort: .bern))
        var v = Erklärversuch(k)
        v.zurück()
        v.weiter(von: .selbst)
        #expect(v == Erklärversuch(k))
        v.weiter(von: .start)
        v.weiter(von: .start)
        v.helfen()
        #expect(v.schritt == .beispiel && !v.mitHilfe)
        v.weiter(von: .beispiel)
        v.weiter(von: .beispiel)
        #expect(v.schritt == .selbst && !v.vorlesen.contains(k.vergleich))
    }

    @Test func eigeneErklaerungAendertWederHeftNochTermin() throws {
        var h = Lernreise()
        let id = try löse(&h, "MA.1.A.1.b", hilfe: true)
        let s = try #require(Lernstation.finden(id.code))
        let vor = h
        let k = try #require(Erklärkarte.zurAntwort(s, id: id, wege: h.zusatzwege(id)))
        var v = Erklärversuch(k)
        #expect(!k.praktisch && !v.vorlesen.contains(s.beispiel))
        v.weiter(von: .start)
        #expect(v.vorlesen.contains(s.beispiel))
        v.weiter(von: .beispiel)
        #expect(!v.vorlesen.contains(s.beispiel))
        v.weiter(von: .selbst)
        #expect(v.vorlesen.contains(s.wissen) && v.vorlesen.contains(s.beispiel))
        #expect(h == vor && h.stationen.istAktuell(id))
    }

    @Test func jederWerkplatzHatEineEigeneVertiefungMitZweiHilfen() throws {
        let karten = Erklärkarte.versuche
        #expect(Set(Erklärkarte.zusätze.keys) == Set(karten.map(\.code)))
        let inhalte = karten.compactMap(\.zusatz)
        #expect(inhalte.count == 24)
        let texte = inhalte.flatMap { [$0.tipp, $0.frage, $0.anstoss, $0.beispiel] }
        #expect(Set(texte).count == 96)
        #expect(texte.allSatisfy { !$0.isEmpty && $0.count <= 200 })
        for k in karten {
            let z = try #require(k.zusatz)
            #expect(z.frage.contains("?"))
            #expect(![k.hilfe, k.beispiel, k.weiter, k.vergleich].contains(z.tipp))
            #expect(![k.frage, k.weiter].contains(z.frage))
        }
    }

    @Test func vertiefungErstNachVergleichUndOhneAntwortImHoertext() throws {
        for k in Erklärkarte.versuche {
            let z = try #require(k.zusatz)
            var v = Erklärversuch(k)
            for schritt in [Erklärversuch.Schritt.start, .beispiel, .selbst] {
                v.vertiefen()
                #expect(v.schritt == schritt && v.anzahl == 4)
                #expect(!v.vorlesen.contains(z.frage) && !v.vorlesen.contains(z.beispiel))
                if schritt == .selbst {
                    v.helfen(von: .start)
                    #expect(v.zeilen == [k.weiter])
                    v.helfen(von: .selbst)
                    #expect(v.zeilen == [k.weiter, z.tipp])
                    #expect(v.vorlesen.contains(z.tipp) && !v.vorlesen.contains(k.vergleich))
                }
                v.weiter(von: schritt)
                #expect(!v.mitHilfe)
            }
            #expect(v.kannVertiefen && !v.kannHelfen)
            v.vertiefen()
            v.vertiefen()
            v.weiter(von: .vergleich)
            v.zurück(von: .vergleich)
            #expect(v.zeilen == [z.frage] && v.anzahl == 6)
            v.helfen()
            #expect(v.zeilen == [z.frage, z.anstoss])
            #expect(!v.vorlesen.contains(z.beispiel) && v.vorlesen.contains(z.anstoss))
            v.weiter(von: .transfer)
            v.weiter(von: .transfer)
            #expect(v.zeilen == [z.frage, z.beispiel])
            #expect(v.vorlesen.contains(z.beispiel) && !v.kannHelfen)
            v.weiter(von: .rückblick)
            #expect(v == Erklärversuch(k))
        }
    }

    @Test func zurueckVerdecktBeidePraktischenLoesungenUndEntferntTipps() throws {
        for k in Erklärkarte.versuche {
            var v = Erklärversuch(k)
            v.helfen()
            v.erinnern()
            #expect(!v.mitAuftrag && v.musik == nil)
            v.weiter(von: .start)
            v.weiter(von: .beispiel)
            v.helfen()
            v.weiter(von: .selbst)
            v.vertiefen()
            v.helfen()
            v.weiter(von: .transfer)
            v.zurück()
            let z = try #require(k.zusatz)
            #expect(v.zeilen == [z.frage] && !v.vorlesen.contains(z.beispiel))
            v.zurück()
            #expect(v.zeilen == [k.weiter, k.vergleich] && v.anzahl == 4)
            v.zurück()
            #expect(v.zeilen == [k.weiter] && v.kannHelfen)
            v.zurück()
            v.zurück()
            #expect(v == Erklärversuch(k))
        }
    }

    @Test func kontextZumErstenAuftragBleibtVomZweitenVersuchGetrennt() throws {
        for ort in Reisekanton.allCases {
            var anzahl = 0
            for klasse in 1...6 {
                var h = Lernreise()
                if h.kanton != ort || h.stufe != klasse { try spiel(&h, .profil(ort, klasse)) }
                for fach in h.fächer {
                    for s in Lernstation.angebot(ort, klasse, fach: fach) {
                        let id = ID(s.code, ort, 1)
                        let wege = h.übungen(s, von: id, führen: true)
                        guard let k = Erklärkarte.zurAntwort(s, id: id, wege: wege), !k.praktisch else { continue }
                        anzahl += 1
                        var v = Erklärversuch(k)
                        v.erinnern()
                        #expect(!v.mitAuftrag && k.zusatz == nil)
                        v.helfen()
                        #expect(v.kannErinnern && v.zeilen == [k.einstieg, s.tipp])
                        v.erinnern()
                        let text = v.vorlesen
                        #expect(!v.kannErinnern && text.contains(s.auftrag) && text.contains(s.schritt))
                        if let impuls = s.impuls { #expect(v.zeilen.contains(impuls)) }
                        if let befund = s.befund { #expect(v.zeilen.contains(befund)) }
                        #expect(!v.zeilen.contains(s.pruefen) && !v.zeilen.contains(s.beispiel))
                        #expect((v.musik != nil) == s.musikstation)
                        v.weiter(von: .start)
                        v.weiter(von: .beispiel)
                        v.erinnern()
                        #expect(!v.mitAuftrag && v.musik == nil && v.zeilen == [k.weiter])
                        v.helfen()
                        #expect(v.zeilen.count == 3 && v.vorlesen.contains(s.ziel))
                        #expect(!v.zeilen.contains(s.beispiel) && !v.zeilen.contains(s.pruefen))
                        v.weiter(von: .selbst)
                        v.vertiefen()
                        #expect(v.schritt == .vergleich && v.anzahl == 4)
                    }
                }
            }
            #expect(anzahl == 1093)
        }
    }

    @Test func schnellerKlangSpieltImmerDieselbenAchtPlaetze() throws {
        for versuch in 1...2 {
            let r = try #require(Klangraster(motiv: "EFD-G-CE", versuch: versuch, code: "MU.6.A.1.1f"))
            let töne = r.spur(.vorlage)
            #expect(r.klangSchnell == Klangraster.wav(töne, schnell: true))
            #expect(r.klangSchnell.count < r.klang(.vorlage).count)
            #expect(r.klangSchnell != r.klang(r.gleich == .a ? .b : .a))
            #expect(r.starts.isEmpty && r.wahl == nil)
        }
    }

    @Test func fingerzahlIstKeineSprungzahlUndDieDrehrichtungIstFrei() throws {
        let k = try #require(Erklärkarte.werkplatz(.sport, klasse: 2, ort: .bern))
        #expect(k.einstieg.contains("unteren Blattkante") && k.einstieg.contains("genau ein Zeigefinger"))
        #expect(k.frage.contains("gleichzeitig") && k.vergleich.contains("dreimal"))
        #expect(k.zusatz?.beispiel.contains("vier Hüpfer") == true)
        let p = try #require(Erklärkarte.werkplatz(.sport, klasse: 4, ort: .luzern))
        #expect(p.zusatz?.frage.contains("von dir weg") == true)
        #expect(p.zusatz?.beispiel.contains("rechtsherum") == true)
        let m = try #require(Erklärkarte.werkplatz(.musik, klasse: 2, ort: .bern))
        #expect(m.zusatz?.frage.contains("1, 2, 3 und 5") == true)
        #expect(m.zusatz?.beispiel.contains("zwei Achtelnoten, eine Viertelnote und eine halbe Note") == true)
    }
}
