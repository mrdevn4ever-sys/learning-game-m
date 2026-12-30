import Foundation
import Testing
@testable import TaskEngine

struct StationsjournalTests {
    private typealias Kennung = Stationsjournal.Kennung
    private typealias Schritt = Stationsjournal.Schritt
    private let tag: Int64 = 86_400

    private func eintragen(_ heft: inout Lernreise, _ id: Kennung, _ schritte: [Schritt],
                           zeit: Int64 = 100) throws {
        for schritt in schritte {
            let ok = heft.anwenden(.stationV1(id, schritt), zeit: zeit)
            try #require(ok, "\(id) · \(schritt)")
        }
    }

    private func ablehnen(_ heft: inout Lernreise, _ id: Kennung, _ schritte: [Schritt],
                          zeit: Int64 = 1) {
        for schritt in schritte {
            let vorher = heft
            let ok = heft.anwenden(.stationV1(id, schritt), zeit: zeit)
            #expect(!ok, "\(id) · \(schritt)")
            #expect(heft == vorher)
        }
    }

    @discardableResult
    private func lösen(_ heft: inout Lernreise, _ s: Lernstation, zeit: Int64,
                       passend: Bool = true, hilfen: [Schritt] = []) throws -> Stationsjournal.Beleg {
        let id = heft.stationen.nächste(heft.kanton, s.code)
        let eingabe = try #require(s.lesen(s.antworten[passend ? s.richtig : 1 - s.richtig]))
        try eintragen(&heft, id, [.öffnen] + hilfen + [.zurFrage, .abgeben(eingabe)], zeit: zeit)
        return try #require(heft.stationen.letzter(heft.kanton, s.code))
    }

    @Test func alleStationenMitBeidenEingabenUndBeidenWahlfolgen() throws {
        try #require(Lernstation.alle.count == 144)
        for ort in Reisekanton.allCases {
            for s in Lernstation.alle {
                var heft = Lernreise()
                if ort != heft.kanton || s.klasse != heft.stufe {
                    let wechsel = heft.anwenden(.profil(ort, s.klasse), zeit: 1)
                    try #require(wechsel)
                }
                for nr in 1...2 {
                    let id = Kennung(s.code, ort, nr)
                    #expect(heft.stationen.nächste(ort, s.code) == id)
                    try eintragen(&heft, id, [.öffnen, .zurFrage])
                    let blatt = try #require(heft.stationen.blatt(ort, s.code))
                    #expect(blatt.antworten == (nr == 1 ? s.antworten : Array(s.antworten.reversed())))
                    #expect(heft.stationen.belege.count == nr - 1)
                    for i in 0...1 {
                        // Bei direkter Eingabe zählt der Inhalt unabhängig von der sichtbaren Reihenfolge.
                        var direkt = heft
                        let eingabe = try #require(s.lesen(s.antworten[i]))
                        try eintragen(&direkt, id, [.abgeben(eingabe)])
                        let b = try #require(direkt.stationen.letzter(ort, s.code))
                        #expect(b.eingabe == eingabe && b.passt == (i == s.richtig))
                        #expect(!b.blatt.auswahl && direkt.stationen.blatt(ort, s.code) == nil)

                        var wahl = heft
                        try eintragen(&wahl, id, [.auswahl, .abgeben(.wahl(i))])
                        let w = try #require(wahl.stationen.letzter(ort, s.code))
                        #expect(w.eingabe == .wahl(i) && w.blatt.auswahl)
                        #expect(w.passt == (i == (nr == 1 ? s.richtig : 1 - s.richtig)))
                        #expect(w.bericht.contains("Gewählt wurde «\(blatt.antworten[i])»."))
                        #expect(w.bericht.contains(s.antworten[s.richtig]) && w.bericht.contains(s.warum))
                        #expect(w.bericht.contains(s.grenze) && wahl.stationen.blatt(ort, s.code) == nil)
                    }
                    try eintragen(&heft, id, [.auswahl, .abgeben(.wahl(0))])
                }
                #expect(heft.stationen.belege.map(\.id.nummer) == [1, 2])
                #expect(heft.stationen.belege.map(\.passt) == [s.richtig == 0, s.richtig == 1])
                #expect(heft.verlauf.isEmpty && heft.fachmerkliste.isEmpty && heft.legeeinträge.isEmpty)
                #expect(heft.zieljournal.belege.isEmpty && heft.laborjournal.belege.isEmpty)
            }
        }
    }

    @Test func falscheKennungenUndUnzulaessigeSchritteAendernAuchDieUhrNicht() throws {
        var heft = Lernreise()
        let id = Kennung("MA.1.A.4.a", .luzern, 1)
        for fremd in [Kennung("MA.1.A.1.c", .luzern, 1), Kennung("MA.9.X", .luzern, 1),
                      Kennung(id.code, .bern, 1), Kennung(id.code, .luzern, 0), Kennung(id.code, .luzern, 2)] {
            ablehnen(&heft, fremd, [.öffnen])
        }
        ablehnen(&heft, id, [.öffnen], zeit: -1)
        ablehnen(&heft, id, [.öffnen], zeit: 253_402_300_800)
        ablehnen(&heft, id, [.zurFrage, .hilfe(1), .vorlesen, .material, .auswahl, .abgeben(.zahl(.passend))])
        try eintragen(&heft, id, [.öffnen])
        ablehnen(&heft, id, [.öffnen, .hilfe(0), .hilfe(2), .zurück, .auswahl, .abgeben(.zahl(.passend))])
        try eintragen(&heft, id, [.hilfe(1), .vorlesen, .material, .zurFrage])
        ablehnen(&heft, id, [.zurFrage, .hilfe(2), .vorlesen, .material, .abgeben(.wort(0)), .abgeben(.wahl(1))])
        try eintragen(&heft, id, [.auswahl, .zurück])
        ablehnen(&heft, id, [.hilfe(1), .hilfe(3), .abgeben(.wahl(0))])
        try eintragen(&heft, id, [.hilfe(2), .hilfe(3)])
        ablehnen(&heft, id, [.hilfe(4)])
        try eintragen(&heft, id, [.zurFrage])
        ablehnen(&heft, id, [.auswahl, .abgeben(.zahl(.passend)), .abgeben(.wahl(-1)), .abgeben(.wahl(2))])
        try eintragen(&heft, id, [.abgeben(.wahl(1))])
        ablehnen(&heft, id, [.abgeben(.wahl(1)), .öffnen, .zurück])
        let alt = try #require(heft.stationen.letzter(.luzern, id.code))
        #expect(alt.blatt.tipps == 3 && alt.blatt.ton && alt.blatt.material && alt.blatt.auswahl)
        let neu = heft.stationen.nächste(.luzern, id.code)
        try eintragen(&heft, neu, [.öffnen])
        ablehnen(&heft, id, [.zurFrage, .hilfe(1)])
        let blatt = try #require(heft.stationen.blatt(.luzern, id.code))
        #expect(blatt.tipps == 0 && !blatt.ton && !blatt.material && !blatt.auswahl && !blatt.prüft)
        #expect(heft.stationen.belege == [alt])

        let wort = Kennung("MA.1.A.2.a", .luzern, 1)
        try eintragen(&heft, wort, [.öffnen, .zurFrage])
        ablehnen(&heft, wort, [.abgeben(.wort(-1)), .abgeben(.wort(2)), .abgeben(.zahl(.passend))])
        try eintragen(&heft, wort, [.auswahl])
        ablehnen(&heft, wort, [.abgeben(.wort(1))])
    }

    @Test func laufendeRundeLegewegUndAndereKlasseSperrenAuchOffeneFragen() throws {
        var heft = Lernreise()
        let id = Kennung("MA.1.A.4.a", .luzern, 1)
        let zweite = Kennung("MA.1.A.2.a", .luzern, 1)
        let aufgabe = try #require(Legeweg.Aufgabe.allCases.first)
        try eintragen(&heft, id, [.öffnen, .zurFrage])
        let paare: [(Lernreise.Aktion, Lernreise.Aktion)] = [
            (.klassenmathe, .beenden), (.legewegV1(.öffnen(aufgabe)), .legewegV1(.schliessen)),
            (.profil(.luzern, 2), .profil(.luzern, 1))
        ]
        for (start, ende) in paare {
            let aktiv = heft.anwenden(start, zeit: 101)
            try #require(aktiv)
            ablehnen(&heft, zweite, [.öffnen])
            ablehnen(&heft, id, [.material, .abgeben(.zahl(.passend))])
            let beendet = heft.anwenden(ende, zeit: 101)
            try #require(beendet)
        }
        try eintragen(&heft, id, [.abgeben(.zahl(.passend))], zeit: 102)
        #expect(heft.stationen.belege.count == 1 && heft.verlauf.isEmpty)
    }

    @Test func fristAbAbgabeFuerJedeHilfeUndFuerAbweichungen() throws {
        let s = try #require(Lernstation.finden("MA.1.A.4.a"))
        let id = Kennung(s.code, .luzern, 1)
        let fälle: [([Schritt], Lernstation.Eingabe)] = [
            ([], .zahl(.anderer)), ([], .zahl(.gegenwert)), ([.hilfe(1)], .zahl(.passend)),
            ([.vorlesen], .zahl(.anderer)), ([.material], .zahl(.passend))
        ]
        for (hilfen, eingabe) in fälle {
            var heft = Lernreise()
            #expect(heft.stationen.stand(.luzern, s.code, jetzt: 1) == .neu)
            try eintragen(&heft, id, [.öffnen] + hilfen + [.zurFrage], zeit: 5)
            #expect(heft.stationen.stand(.luzern, s.code, jetzt: tag * 10) == .offen)
            try eintragen(&heft, id, [.abgeben(eingabe)], zeit: 100)
            #expect(heft.stationen.stand(.luzern, s.code, jetzt: tag + 99) == .nochmals)
            #expect(heft.stationen.stand(.luzern, s.code, jetzt: tag + 100) == .fällig)
            let t = tag + 101
            let neu = try lösen(&heft, s, zeit: t)
            #expect(neu.id.nummer == 2 && neu.passt && neu.zeit == t)
            let ab = t + 3 * tag
            #expect(heft.stationen.stand(.luzern, s.code, jetzt: ab - 1) == .warten(ab))
            #expect(heft.stationen.stand(.luzern, s.code, jetzt: ab) == .fällig)
        }
    }

    @Test func vorlesenAlleinVeraendertDenTerminNicht() throws {
        var heft = Lernreise()
        let s = try #require(Lernstation.finden("MA.1.A.4.a"))
        let id = Kennung(s.code, .luzern, 1)
        try eintragen(&heft, id, [.öffnen, .vorlesen, .zurFrage, .abgeben(.zahl(.passend))], zeit: 30)
        #expect(heft.stationen.stand(.luzern, s.code, jetzt: 30 + tag) == .warten(30 + 3 * tag))
        #expect(heft.stationen.stand(.luzern, s.code, jetzt: 30 + 3 * tag) == .fällig)
    }

    @Test func uhrsprungUndNichtDarstellbareFristen() throws {
        let s = try #require(Lernstation.finden("MA.1.A.4.a"))
        let ende: Int64 = 253_402_300_799
        var heft = Lernreise()
        try lösen(&heft, s, zeit: 0)
        #expect(heft.stationen.stand(.luzern, s.code, jetzt: tag * 5) == .zeitUnklar)
        try lösen(&heft, s, zeit: 100)
        #expect(heft.stationen.stand(.luzern, s.code, jetzt: 99) == .zeitUnklar)
        #expect(heft.stationen.stand(.luzern, s.code, jetzt: tag * 5) == .fällig)
        heft.anwenden(.profil(.bern, 1), zeit: 10)
        heft.anwenden(.profil(.luzern, 1), zeit: 101)
        #expect(heft.stationen.stand(.luzern, s.code, jetzt: tag * 5) == .zeitUnklar)
        try lösen(&heft, s, zeit: ende - 3 * tag)
        #expect(heft.stationen.stand(.luzern, s.code, jetzt: ende) == .fällig)
        try lösen(&heft, s, zeit: ende - 3 * tag + 1)
        #expect(heft.stationen.stand(.luzern, s.code, jetzt: ende) == .zeitUnklar)
    }

    @Test func fortsetzenVorFaelligkeitUndGezielteNachbarfrage() throws {
        var heft = Lernreise()
        let a = try #require(Lernstation.finden("MA.2.A.1.a"))
        let b = try #require(Lernstation.finden("MA.2.A.1.b"))
        let c = try #require(Lernstation.finden("MA.2.A.1.c"))
        let d = try #require(Lernstation.finden("MA.1.A.4.a"))
        let alle = [d, c, b, a]
        #expect(heft.stationen.vorschlag([], .luzern, jetzt: 1) == nil)
        let richtig = try lösen(&heft, b, zeit: 10)
        #expect(heft.stationen.nachbar(richtig) == c)
        #expect(heft.stationen.vorschlag([b, a], .luzern, jetzt: 11) == a)
        let falsch = try lösen(&heft, b, zeit: 20, passend: false)
        #expect(heft.stationen.nachbar(falsch) == a)
        #expect(heft.stationen.vorschlag([b, d], .luzern, jetzt: 21) == d)
        #expect(heft.stationen.vorschlag([b], .luzern, jetzt: 21) == b)
        let älter = try lösen(&heft, a, zeit: 30)
        #expect(heft.stationen.nachbar(älter) == c)
        try lösen(&heft, c, zeit: 31, passend: false)
        #expect(heft.stationen.vorschlag(alle, .luzern, jetzt: tag + 20) == b)
        #expect(heft.stationen.vorschlag(alle, .luzern, jetzt: 4 * tag) == b)
        try eintragen(&heft, Kennung(c.code, .luzern, 2), [.öffnen], zeit: 40)
        try eintragen(&heft, Kennung(a.code, .luzern, 2), [.öffnen], zeit: 41)
        #expect(heft.stationen.vorschlag(alle, .luzern, jetzt: 4 * tag) == a)
        #expect(heft.stationen.letzter(.luzern, a.code) == älter)
    }

    @Test func offeneStationenFolgenWeiterlernenAuchNachUhrsprungUndWiedergabe() throws {
        let a = try #require(Lernstation.finden("MA.1.A.4.a"))
        let b = try #require(Lernstation.finden("MA.2.A.1.a"))
        var prüfungen = 0
        func prüfen(_ heft: Lernreise, _ ziel: Kennung, _ jetzt: Int64, _ erwartet: Stationsjournal.Stand = .offen) throws {
            var neu = Lernreise()
            for schritt in heft.schritte {
                let ok = neu.wiedergeben(schritt)
                try #require(ok)
            }
            try #require(neu == heft)
            for stand in [heft, neu] {
                try #require(stand.weiterlernen.first?.weg == .station(ziel, .mathematik))
                try #require(stand.stationen.fortsetzungsziel(ziel.kanton, ziel.code) == ziel)
                try #require(stand.stationen.stand(ziel.kanton, ziel.code, jetzt: jetzt) == erwartet)
                for liste in [[a, b], [b, a], [a, b, a]] {
                    let vorschlag = stand.stationen.vorschlag(liste, ziel.kanton, jetzt: jetzt)
                    try #require(vorschlag?.code == ziel.code)
                    prüfungen += 1
                }
            }
        }

        for ort in Reisekanton.allCases {
            var heft = Lernreise()
            if ort != heft.kanton {
                let gewechselt = heft.anwenden(.profil(ort, 1), zeit: 100)
                try #require(gewechselt)
            }
            let x = Kennung(a.code, ort, 1), y = Kennung(b.code, ort, 1)
            for liste in [[a, b], [b, a]] {
                #expect(heft.stationen.vorschlag(liste, ort, jetzt: 100) == liste.first)
            }
            try eintragen(&heft, x, [.öffnen])
            try eintragen(&heft, y, [.öffnen])
            try prüfen(heft, y, 100)
            try eintragen(&heft, x, [.hilfe(1)], zeit: 90)
            ablehnen(&heft, y, [.hilfe(2)], zeit: 210)
            try prüfen(heft, x, 90)

            // Eine neuere Öffnung desselben Codes im anderen Kanton bleibt dort.
            let anderer: Reisekanton = ort == .bern ? .luzern : .bern
            let hin = heft.anwenden(.profil(anderer, 1), zeit: 100)
            try #require(hin)
            try eintragen(&heft, Kennung(b.code, anderer, 1), [.öffnen])
            let zurück = heft.anwenden(.profil(ort, 1), zeit: 100)
            try #require(zurück)
            try prüfen(heft, x, 100)

            try eintragen(&heft, x, [.zurFrage, .abgeben(.zahl(.passend))], zeit: 110)
            // Auch ein direkter Vergleich führt zurück zu genau diesem Versuch.
            // Der bereits erreichte Kontrolltermin bleibt daneben verfügbar.
            var direkt = heft
            try eintragen(&direkt, x, [.zweiteÖffnen], zeit: 120)
            try prüfen(direkt, x, 120, .nochmals)
            try prüfen(direkt, x, 110 + tag, .fällig)
            #expect(direkt.stationen.stand(ort, a.code, jetzt: 110 + tag) == .fällig)
            #expect(direkt.stationen.wiederholen([a, b], kanton: ort, jetzt: 110 + tag) == [a])
            #expect(direkt.stationen.einstieg(a, kanton: ort, klasse: 1) == .wählen(x))
            try eintragen(&direkt, x, [.zweiteAngabe(.unsicher)], zeit: 110 + tag)
            #expect(direkt.stationen.fortsetzungsziel(ort, a.code) == nil)
            try prüfen(direkt, y, 110 + tag)

            try eintragen(&heft, x, [.eigenwegV1(.zuerst, .beginnen)], zeit: 120)
            try prüfen(heft, x, 120)
            try eintragen(&heft, y, [.zurFrage], zeit: 120)
            try prüfen(heft, y, 120)
            try eintragen(&heft, y, [.auswahl, .abgeben(.wahl(b.richtig)), .eigenwegV1(.zuerst, .beginnen)], zeit: 120)
            try prüfen(heft, y, 120)
            try eintragen(&heft, x, [.eigenwegV1(.zuerst, .festhalten(.offen)),
                                      .eigenwegV1(.zuerst, .vergleichen)], zeit: 130)
            try prüfen(heft, x, 130)
            try eintragen(&heft, x, [.eigenwegV1(.zuerst, .ohneAngabe)], zeit: 130)
            try prüfen(heft, y, 130)

            let ab = 130 + tag
            #expect(heft.stationen.termin(ort, a.code, jetzt: 130) == 110 + tag)
            #expect(heft.stationen.zweittermin(x, jetzt: 130) == ab)
            ablehnen(&heft, x, [.eigenwegV1(.nachPause, .beginnen)], zeit: ab - 1)
            try eintragen(&heft, x, [.eigenwegV1(.nachPause, .beginnen)], zeit: ab)
            try prüfen(heft, x, ab)
            try eintragen(&heft, y, [.eigenwegV1(.zuerst, .hilfe(1))], zeit: ab)
            try prüfen(heft, y, ab)
            #expect(heft.stationen.vorschlag([a], ort, jetzt: ab) == a)
        }
        #expect(prüfungen == 156)
        print("STATIONSFOLGE-V1", Reisekanton.allCases.count, prüfungen)
    }

    @Test func neustartTrenntKantoneBildprofileUndOffeneBlaetterVomBericht() throws {
        let basis = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: basis) }
        func speicher(_ profil: Bildprofil) throws -> Reisespeicher {
            try Reisespeicher(basis: basis, profileID: profil.rawValue) { $0.base64EncodedString() }
        }
        func speichern(_ profil: Bildprofil, _ aktionen: [Lernreise.Aktion]) throws -> Lernreise {
            var heft = try speicher(profil).laden()
            for aktion in aktionen {
                let vorher = heft
                let ok = heft.anwenden(aktion, zeit: Int64(100 + vorher.schritte.count))
                try #require(ok)
                try speicher(profil).speichern(heft, nach: vorher)
                let geladen = try speicher(profil).laden()
                #expect(geladen == heft)
                heft = geladen
            }
            return heft
        }

        let s = try #require(Lernstation.finden("MA.1.A.4.a"))
        let lu = Kennung(s.code, .luzern, 1), be = Kennung(s.code, .bern, 1)
        var heft = try speichern(.fuchs, [
            .stationV1(lu, .öffnen), .stationV1(lu, .hilfe(1)), .stationV1(lu, .material),
            .stationV1(lu, .vorlesen), .stationV1(lu, .zurFrage), .stationV1(lu, .auswahl)
        ])
        #expect(heft.stationen.belege.isEmpty && !heft.bericht().contains(s.code))
        let offen = try #require(heft.stationen.blatt(.luzern, s.code))
        #expect(offen.tipps == 1 && offen.material && offen.ton && offen.prüft && offen.auswahl)
        let privat = "93846127"
        let wert = try #require(s.lesen(privat))
        heft = try speichern(.fuchs, [
            .profil(.bern, 1), .stationV1(be, .öffnen), .stationV1(be, .zurFrage), .stationV1(be, .abgeben(wert))
        ])
        ablehnen(&heft, lu, [.abgeben(.wahl(s.richtig))])
        #expect(heft.stationen.blatt(.luzern, s.code) == offen)
        #expect(heft.stationen.letzter(.luzern, s.code) == nil)
        #expect(heft.stationen.letzter(.bern, s.code)?.eingabe == .zahl(.anderer))
        #expect(!heft.bericht().contains("Werkzeug geöffnet"))
        heft = try speichern(.fuchs, [
            .profil(.luzern, 1), .stationV1(lu, .abgeben(.wahl(s.richtig))),
            .stationV1(Kennung(s.code, .luzern, 2), .öffnen)
        ])
        #expect(heft.stationen.belege.map(\.id) == [be, lu])
        #expect(heft.stationen.belege.map(\.passt) == [false, true])
        #expect(heft.stationen.stand(.luzern, s.code, jetzt: 200) == .offen)
        #expect(heft.stationen.stand(.bern, s.code, jetzt: 200) == .nochmals)
        let bericht = heft.bericht()
        for beleg in heft.stationen.belege { #expect(bericht.contains(beleg.bericht)) }
        #expect(bericht.contains("Werkzeug geöffnet") && bericht.contains("Vorlesen angefordert"))
        #expect(!bericht.contains("Versuch 2") && !bericht.contains(privat))
        let daten = String(decoding: try JSONEncoder().encode(heft.schritte), as: UTF8.self)
        #expect(!daten.contains(privat) && !daten.contains(s.frage))

        let hase = try speichern(.hase, [
            .stationV1(lu, .öffnen), .stationV1(lu, .zurFrage), .stationV1(lu, .abgeben(.zahl(.passend)))
        ])
        #expect(hase.stationen.belege.map(\.id) == [lu])
        #expect(hase.stationen.stand(.bern, s.code, jetzt: 200) == .neu)
        #expect(hase.stationen.stand(.luzern, s.code, jetzt: 200) == .warten(102 + 3 * tag))
        #expect(try speicher(.fuchs).laden() == heft)
        #expect(try speicher(.vogel).laden() == Lernreise())
    }

    @Test func rueckblickNurNachAbgabeOhneAenderungAmHeft() throws {
        var heft = Lernreise()
        let a = try #require(Lernstation.finden("MA.2.A.1.a"))
        let b = try #require(Lernstation.finden("MA.2.A.1.b"))
        let fremd = try #require(Lernstation.finden("FS1E.1.A.1.b"))
        #expect(fremd.davor(in: .bern) { _ in false } == nil)
        let gut = try lösen(&heft, b, zeit: 10)
        #expect(heft.stationen.rückblick(gut.id) == nil)
        let anders = try lösen(&heft, b, zeit: 20, passend: false)
        let vorher = heft
        let t = try #require(heft.stationen.rückblick(anders.id))
        #expect(t.code == a.code && t.titel == a.titel && t.idee == a.wissen)
        #expect(t.text.contains(b.ziel) && !t.text.contains(b.pruefen))
        #expect(heft == vorher)
        #expect(heft.stationen.letzter(.luzern, a.code) == nil)
        #expect(heft.stationen.rückblick(Kennung(b.code, .bern, 2)) == nil)
        let mitTipp = try lösen(&heft, b, zeit: 30, hilfen: [.hilfe(1)])
        #expect(heft.stationen.rückblick(anders.id) == nil)
        #expect(heft.stationen.rückblick(mitTipp.id)?.code == a.code)
        try eintragen(&heft, Kennung(a.code, .luzern, 1), [.öffnen], zeit: 31)
        #expect(heft.stationen.rückblick(mitTipp.id)?.code == b.code)
        try eintragen(&heft, Kennung(b.code, .luzern, 4), [.öffnen], zeit: 32)
        #expect(heft.stationen.rückblick(mitTipp.id) == nil)
    }

    @Test func rueckblickBeiUnsicherheitUndOffenemZweitblatt() throws {
        var heft = Lernreise()
        let s = try #require(Lernstation.finden("MA.2.A.1.a"))
        let b = try lösen(&heft, s, zeit: 1)
        try eintragen(&heft, b.id, [.zweiteÖffnen, .zweiteAngabe(.unsicher)], zeit: 2)
        #expect(heft.stationen.rückblick(b.id)?.idee == s.wissen)
        let neu = try lösen(&heft, s, zeit: 3, passend: false)
        try eintragen(&heft, neu.id, [.eigenwegV1(.zuerst, .beginnen)], zeit: 4)
        #expect(heft.stationen.rückblick(neu.id) == nil)
    }
}
