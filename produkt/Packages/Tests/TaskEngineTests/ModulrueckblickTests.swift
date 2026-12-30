import Foundation
import Testing
@testable import TaskEngine

struct ModulrueckblickTests {
    private let ziel = "ma-1-doppelt"
    private let ab: Int64 = 86_500

    private func bilanz(_ h: Lernreise, _ fach: Reisefach = .mathematik, _ zeit: Int64 = 100) throws -> Jahresbilanz {
        try #require(Jahresbilanz(heft: h, fach: fach, jetzt: zeit, auswahl: .mitAnwendung))
    }

    private func schritte(_ h: inout Lernreise, _ aktionen: [Lernreise.Aktion], um zeit: Int64 = 100) throws {
        for a in aktionen { try #require(h.anwenden(a, zeit: zeit) == true) }
    }

    private func beginn(_ h: inout Lernreise) throws -> Reisekarte {
        let start = try #require(try bilanz(h).einzelfrage(ziel))
        try schritte(&h, [start])
        return try #require(h.runde?.karte)
    }

    @Test func alleFragenZeigenDenTatsaechlichenKnopfUndDiePassendeHilfe() throws {
        var fragen = Set<String>()
        var pfade = 0
        for ort in Reisekanton.allCases {
            for klasse in 1...6 {
                var profil = Lernreise()
                if profil.kanton != ort || profil.stufe != klasse {
                    try schritte(&profil, [.profil(ort, klasse)])
                }
                let ziele = Set(Zielweg.angebot(ort, klasse).map(\.id))
                for fach in profil.fächer {
                    pfade += 1
                    for a in try bilanz(profil, fach).abschnitte {
                        #expect(ziele.contains(a.id))
                        #expect(Modulrückblick(a) == nil)
                        for f in Modulfrage.familie(a.id) {
                            fragen.insert(f.id)
                            var h = profil
                            try schritte(&h, [.modultestV1(fach, [f.id])])
                            let k = try #require(h.runde?.karte)
                            let nr = (k.richtig + 1) % 3
                            try schritte(&h, [.wählen(nr), .prüfen, .weiter, .beenden])
                            let b = try bilanz(h, fach)
                            let stand = try #require(b.abschnitte.first { $0.id == a.id })
                            let blick = try #require(Modulrückblick(stand))
                            #expect(blick.wahl == k.antworten[nr])
                            #expect(blick.lösung == f.karte.antworten[f.karte.richtig])
                            #expect(blick.frage.id == f.id && blick.frage.id != stand.frage.id)
                            #expect(blick.schritt != nil && blick.schritt == f.prüfschritt(für: blick.antwort))
                            #expect(blick.antwort.kanton == ort && !blick.antwort.passt)
                        }
                    }
                }
            }
        }
        #expect(pfade == 120 && fragen.count == 441)
    }

    @Test func faelligeModulfrageOeffnetNurDenNaechstenFall() throws {
        var h = Lernreise()
        let k = try beginn(&h)
        try schritte(&h, [.wählen(k.richtig), .prüfen, .weiter, .beenden])
        #expect(Wiederblick(h, jetzt: ab - 1).punkte.isEmpty)
        let punkt = try #require(Wiederblick(h, jetzt: ab).punkte.first)
        let b = try bilanz(h, .mathematik, ab)
        let nr = try #require(b.abschnitte.first { $0.id == ziel }?.frage.id)
        #expect(punkt.weg == .modul(nr) && nr != k.id && !punkt.fortsetzen)
        #expect(h.modulaktion(punkt, jetzt: ab - 1) == nil)
        let aktion = try #require(h.modulaktion(punkt, jetzt: ab))
        #expect(aktion == b.einzelfrage(ziel))
        try schritte(&h, [aktion], um: ab)
        let neu = try #require(h.runde?.karte)
        #expect(neu.id == nr && h.runde?.karten.count == 1)
        #expect(h.modulaktion(punkt, jetzt: ab) == nil)
        try schritte(&h, [.wählen(neu.richtig), .prüfen, .weiter, .beenden], um: ab)
        #expect(Wiederblick(h, jetzt: ab + 3 * 86_400 - 1).punkte.isEmpty)
        #expect(Wiederblick(h, jetzt: ab + 3 * 86_400).punkte.count == 1)
        #expect(h.modulaktion(punkt, jetzt: ab + 3 * 86_400) == nil)
    }

    @Test func pauseMitOffenerRueckmeldungVerdecktDieUebrigenFristenNurImEigenenFach() throws {
        var h = Lernreise()
        let k = try beginn(&h)
        try schritte(&h, [.wählen(k.richtig), .prüfen, .weiter, .beenden])
        let start = try bilanz(h).start
        try schritte(&h, [start, .wählen(1), .tipp, .prüfen])
        let r = try #require(h.runde)
        try schritte(&h, [.beenden])
        let p = Wiederblick(h, jetzt: ab)
        let pause = try #require(p.punkte.first)
        #expect(p.punkte.count == 1 && pause.weg == .modulpause(r.nummer) && pause.fortsetzen)
        #expect(!p.kartenpause && h.modulaktion(pause, jetzt: 0) == .fortsetzen(r.nummer))
        try schritte(&h, [.profil(.bern, 1)])
        #expect(h.modulaktion(pause, jetzt: ab) == nil)
        #expect(Wiederblick(h, jetzt: ab).punkte.isEmpty)
        try schritte(&h, [.profil(.luzern, 1)])
        let weiter = try #require(h.modulaktion(pause, jetzt: ab))
        try schritte(&h, [weiter], um: ab)
        #expect(h.runde == r && h.verlauf.count == 2)
        #expect(h.modulaktion(pause, jetzt: ab) == nil)
    }

    @Test func ausgelasseneFrageErsetztKeinenBelegUndStartetKeineFrist() throws {
        var h = Lernreise()
        let k = try beginn(&h)
        try schritte(&h, [.tipp, .wählen(k.richtig), .prüfen, .weiter, .beenden])
        #expect(Wiederblick(h, jetzt: ab).punkte.isEmpty)
        _ = try beginn(&h)
        try schritte(&h, [.wählen(2), .modulAuslassenV1, .beenden])
        let stand = try #require(try bilanz(h).abschnitte.first { $0.id == ziel })
        let rückblick = try #require(Modulrückblick(stand))
        #expect(stand.plan?.zuletztÜbersprungen == true && rückblick.antwort.karte == k)
        #expect(rückblick.antwort.mitTipp && rückblick.wahl == rückblick.lösung)
        #expect(Wiederblick(h, jetzt: ab).punkte.isEmpty)
        try schritte(&h, [.profil(.bern, 1)])
        let anderer = try #require(try bilanz(h).abschnitte.first { $0.id == ziel })
        #expect(anderer.ausAnderemKanton != nil && Modulrückblick(anderer) == nil)
    }

    @Test func unklareUhrUndOffeneUebungVerdoppelnKeineAufgabe() throws {
        var h = Lernreise()
        let id = h.zieljournal.nächste(ziel, .üben)
        try schritte(&h, [.zielwegV1(id, .beginnen), .zielwegV1(id, .abgeben(.tastatur(.ziel)))])
        let k = try beginn(&h)
        try schritte(&h, [.wählen(k.richtig), .prüfen, .weiter, .beenden])
        let unsicher = Wiederblick(h, jetzt: 99)
        #expect(unsicher.zeitUnklar && unsicher.punkte.isEmpty)
        let plan = Wiederblick(h, jetzt: ab)
        #expect(Set(plan.punkte.map(\.id)).count == 2)
        let p = try #require(plan.punkte.first { $0.weg == .übungsweg(ziel) })
        #expect(h.modulaktion(p, jetzt: ab) == nil)
        let neu = h.zieljournal.nächste(ziel, .anwenden)
        try schritte(&h, [.zielwegV1(neu, .beginnen)], um: ab)
        #expect(!h.verfügbar(p, jetzt: ab))
        #expect(Wiederblick(h, jetzt: ab).punkte.count == 1)
    }

    @Test func neuerLektionscheckNimmtDieLetzteAngabeNurAmPassendenOrt() throws {
        var h = Lernreise()
        let l = try #require(try bilanz(h).abschnitte.flatMap(\.ziel.lektionen).first { $0.id == ziel })
        try schritte(&h, [.lektionscheckV1(.luzern, 1, 0, ziel, .schritt, 0)])
        let alt = try #require(h.lektionen.wiedereinstieg(l, kanton: .luzern, klasse: 1))
        #expect(alt.angabe.einstieg == .mitmachen && alt.hilfetext.contains("bis zu dieser Angabe"))
        try schritte(&h, [.lektionscheckV1(.luzern, 1, 1, ziel, .erklären, 3)])
        let neu = try #require(h.lektionen.wiedereinstieg(l, kanton: .luzern, klasse: 1))
        #expect(neu.angabe.einstieg == .selbst && neu.hilfen == 3)
        #expect(h.lektionen.einträge == [alt, neu])
        #expect(h.lektionen.wiedereinstieg(l, kanton: .bern, klasse: 1) == nil)
        #expect(h.lektionen.wiedereinstieg(l, kanton: .luzern, klasse: 2) == nil)
        let vorher = try #require(h.lektionen.plan(.luzern, 1, jetzt: ab - 1).first)
        let jetzt = try #require(h.lektionen.plan(.luzern, 1, jetzt: ab).first)
        #expect(!vorher.fällig && vorher.einstiegstext.contains("Pause"))
        #expect(jetzt.fällig && !jetzt.einstiegstext.contains("Pause"))
    }

    @Test func ausgelasseneAbschnitteFuehrenNurZurPassendenLernseite() throws {
        var pfade = 0, ganz = 0, gemischt = 0, seiten = 0, bestätigt = 0
        for ort in Reisekanton.allCases {
            for klasse in 1...6 {
                var profil = Lernreise()
                if profil.kanton != ort || profil.stufe != klasse {
                    try schritte(&profil, [.profil(ort, klasse)])
                }
                for fach in profil.fächer {
                    let teile = try bilanz(profil, fach).abschnitte
                    pfade += 1
                    for variante in ["A", "B", "C"] {
                        let ids = teile.map { "modul-v1-" + variante + "-" + $0.id }
                        // Beide Reihenfolgen von Wahl und Überspringen prüfen.
                        for muster in 0...2 {
                            var h = profil
                            try schritte(&h, [.modultestV1(fach, ids)])
                            var offen = [Jahresbilanz.Abschnitt]()
                            var gewählt = [String]()
                            for (i, teil) in teile.enumerated() {
                                let k = try #require(h.runde?.karte)
                                #expect(k.id == ids[i] && h.offeneModulthemen.isEmpty)
                                if muster == 0 || i % 2 == muster - 1 {
                                    try schritte(&h, [.tipp, .wählen(k.richtig), .modulAuslassenV1])
                                    offen.append(teil)
                                } else {
                                    let nr = muster == 1 ? k.richtig : (k.richtig + 1) % 3
                                    try schritte(&h, [.wählen(nr), .prüfen, .weiter])
                                    gewählt.append(k.id)
                                }
                            }
                            let vorher = h
                            let themen = h.offeneModulthemen
                            try #require(!themen.isEmpty && themen.count == offen.count)
                            #expect(themen.map(\.id) == offen.map(\.id))
                            #expect(h.verlauf.map { $0.karte.id } == gewählt)
                            if muster == 0 {
                                #expect(h.verlauf.isEmpty)
                                ganz += 1
                            } else {
                                try #require(!gewählt.isEmpty)
                                gemischt += 1
                            }
                            for (thema, teil) in zip(themen, offen) {
                                let f = try #require(Modulfrage.finden("modul-v1-" + variante + "-" + teil.id))
                                let seite = try #require(h.nachlesen(thema))
                                #expect(thema.titel == teil.ziel.titel)
                                #expect(seite == f.hilfe?.seite && teil.ziel.lektionen.contains(seite))
                                #expect(seite.fach == fach && seite.stufe == klasse)
                                seiten += 1
                            }
                            #expect(h == vorher)
                            bestätigt += h.verlauf.count
                            try schritte(&h, [.beenden])
                            #expect(h.offeneModulthemen.isEmpty && h.pausen.isEmpty)
                            #expect(h.nachlesen(themen[0]) == nil)
                        }
                    }
                }
            }
        }

        var h = Lernreise()
        #expect(h.offeneModulthemen.isEmpty)
        #expect(h.anwenden(.modultestV1(.mathematik, []), zeit: 100) == false)
        try schritte(&h, [.klassenmathe])
        while let k = h.runde?.karte {
            try schritte(&h, [.wählen(k.richtig), .prüfen, .weiter])
        }
        #expect(h.runde?.fertig == true && h.offeneModulthemen.isEmpty)
        try schritte(&h, [.beenden])
        let id = "modul-v1-B-" + ziel
        let start = Lernreise.Aktion.modultestV1(.mathematik, [id])
        try schritte(&h, [start, .wählen(0), .prüfen, .weiter])
        #expect(h.offeneModulthemen.isEmpty)
        try schritte(&h, [.beenden, start, .modulAuslassenV1])
        let alt = try #require(h.offeneModulthemen.first)
        #expect(h.nachlesen(alt)?.id == "ma-1-differenz")
        var kopie = Lernreise()
        for s in h.schritte { try #require(kopie.wiedergeben(s) == true) }
        #expect(kopie.offeneModulthemen == [alt])
        try schritte(&kopie, [.beenden, start, .modulAuslassenV1])
        #expect(kopie.nachlesen(alt) == nil && kopie.offeneModulthemen.count == 1)
        #expect(pfade == 120 && ganz == 360 && gemischt == 720)
        #expect(seiten == 1710 && bestätigt == 855)
        print("MODULOFFEN-V1", pfade, ganz, gemischt, seiten, bestätigt)
    }

    @Test func anschlussMitAndererFrageNurBeiOffenemLernweg() throws {
        let gründe: [Lernreise.Modulangebot.Anlass] = [.übersprungen, .anders, .andersMitTipp, .passendMitTipp]
        var pfade = 0, wechsel = 0, fertig = 0
        var fragen = Set<String>()
        for ort in Reisekanton.allCases {
            for klasse in 1...6 {
                var profil = Lernreise()
                if profil.kanton != ort || profil.stufe != klasse {
                    try schritte(&profil, [.profil(ort, klasse)])
                }
                for fach in profil.fächer {
                    pfade += 1
                    for teil in try bilanz(profil, fach).abschnitte {
                        let familie = Modulfrage.familie(teil.id)
                        for f in familie {
                            fragen.insert(f.id)
                            let andere = try #require(familie.first { $0.id != f.id })
                            var start = profil
                            try schritte(&start, [.modultestV1(fach, [f.id])])
                            let k = try #require(start.runde?.karte)
                            let nr = start.rundenZahl
                            let aktion = Lernreise.Aktion.modulwechselV1(von: nr, vorher: f.id, nächste: andere.id)
                            #expect(start.modulangebote.isEmpty)
                            #expect(start.anwenden(aktion, zeit: 100) == false)
                            for fall in 0...4 {
                                var h = start
                                if fall == 0 || fall == 2 || fall == 3 { try schritte(&h, [.tipp]) }
                                let wahl = fall == 1 || fall == 2 ? (k.richtig + 1) % 3 : k.richtig
                                try schritte(&h, [.wählen(wahl)])
                                if fall == 0 {
                                    try schritte(&h, [.modulAuslassenV1])
                                } else {
                                    try schritte(&h, [.prüfen])
                                    #expect(h.modulangebote.isEmpty)
                                    try schritte(&h, [.weiter])
                                }
                                let vorher = h
                                if fall == 4 {
                                    #expect(h.modulangebote.isEmpty)
                                    #expect(h.anwenden(aktion, zeit: 100) == false)
                                    #expect(h == vorher)
                                    fertig += 1
                                    continue
                                }
                                let weg = try #require(h.modulangebote.first)
                                #expect(h.modulangebote.count == 1 && weg.id == teil.id)
                                #expect(weg.anlass == gründe[fall] && !weg.hinweis.isEmpty && !weg.wiederholung)
                                let seite = try #require(h.nachlesen(weg))
                                #expect(seite == f.hilfe?.seite && seite.stufe == klasse && seite.fach == fach)
                                #expect(h.modulwechsel(weg) == aktion && h == vorher)
                                var überMenü = vorher
                                try schritte(&überMenü, [.beenden, .modultestV1(fach, [andere.id])])
                                try schritte(&h, [aktion])
                                let neu = try #require(h.runde)
                                #expect(neu.karten == überMenü.runde?.karten && neu.karte?.id == andere.id)
                                #expect(neu.nummer == nr + 1 && neu.anzeigeSchritt == vorher.schritte.count)
                                #expect(neu.wahl == nil && !neu.tipp && !neu.ton && neu.abgabe == nil)
                                #expect(h.verlauf == vorher.verlauf && h.verlauf.count == (fall == 0 ? 0 : 1))
                                #expect(h.modulspuren == überMenü.modulspuren && h.modulspuren.last?.art == .gezeigt)
                                #expect(h.modulspuren.count == vorher.modulspuren.count + 1 && h.pausen.isEmpty)
                                #expect(h.nachlesen(weg) == nil && h.modulwechsel(weg) == nil)
                                #expect(h.schritte.count == vorher.schritte.count + 1 && h.schritte.last?.karte == nil)
                                wechsel += 1
                            }
                        }
                    }
                }
            }
        }
        #expect(pfade == 120 && fragen.count == 441 && wechsel == 3420 && fertig == 855)
        print("MODULWECHSEL-V1", pfade, fragen.count, wechsel, fertig)
    }

    @Test func gemischteRundeWechseltNurEinmalUndBleibtNachNeustartErhalten() throws {
        let ort = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: ort) }
        let datei = try Reisespeicher(basis: ort, profileID: "hase") { $0.base64EncodedString() }
        var h = try datei.laden()
        func speichern(_ aktion: Lernreise.Aktion) throws {
            let alt = h
            try schritte(&h, [aktion])
            try datei.speichern(h, nach: alt)
            let neu = try datei.laden()
            #expect(neu == h)
            h = neu
        }
        let a = "modul-v1-A-" + ziel
        let b = "modul-v1-B-" + ziel
        let c = "modul-v1-C-" + ziel
        let d = "modul-v1-A-mathematik-1-paare-zusatz"
        try speichern(.modultestV1(.mathematik, [d, a]))
        let erste = try #require(h.runde?.karte)
        try speichern(.wählen((erste.richtig + 1) % 3))
        try speichern(.prüfen)
        try speichern(.weiter)
        try speichern(.tipp)
        try speichern(.wählen(0))
        try speichern(.modulAuslassenV1)
        let alt = h
        let weg = try #require(h.modulangebote.last)
        #expect(h.modulangebote.map(\.anlass) == [.anders, .übersprungen])
        #expect(weg.id == ziel && h.verlauf.count == 1)
        let nr = h.rundenZahl
        for fehler in [
            Lernreise.Aktion.modulwechselV1(von: nr - 1, vorher: a, nächste: b),
            .modulwechselV1(von: nr, vorher: a, nächste: a),
            .modulwechselV1(von: nr, vorher: a, nächste: c),
            .modulwechselV1(von: nr, vorher: d, nächste: b),
            .modulwechselV1(von: nr, vorher: b, nächste: a)
        ] {
            #expect(h.anwenden(fehler, zeit: 100) == false)
            #expect(h == alt)
        }
        let start = try #require(h.modulwechsel(weg))
        try speichern(start)
        #expect(h.anwenden(start, zeit: 100) == false)
        try speichern(.wählen(2))
        try speichern(.beenden)
        let pause = try #require(h.modulpause(.mathematik))
        #expect(h.modulangebote.isEmpty && pause.karte?.id == b)
        try speichern(.fortsetzen(pause.nummer))
        #expect(h.runde?.wahl == 2 && h.runde?.tipp == false)
        for nächste in [c, a, b] {
            try speichern(.modulAuslassenV1)
            let angebot = try #require(h.modulangebote.first)
            #expect(angebot.wiederholung == (nächste != c))
            #expect(h.modulwechsel(weg) == nil && h.nachlesen(weg) == nil)
            #expect(h.anwenden(start, zeit: 100) == false)
            let plan = try bilanz(h)
            #expect(plan.einzelfrage(ziel) == .modultestV1(.mathematik, [nächste]))
            let weiter = try #require(h.modulwechsel(angebot))
            try speichern(weiter)
            #expect(h.runde?.karte?.id == nächste && h.verlauf == alt.verlauf)
        }
        try speichern(.beenden)
        #expect(h.pausen.count == 1 && h.pausen.first?.karte?.id == b)
        print("MODULNEUSTART-V1", h.rundenZahl, h.verlauf.count, h.pausen.count)
    }
}
