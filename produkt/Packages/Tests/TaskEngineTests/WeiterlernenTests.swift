import Foundation
import Testing
@testable import TaskEngine

struct WeiterlernenTests {
    @Test func zweiOffeneSaetzeProSpracheMitThemaUndVerdecktemWortWiederfinden() throws {
        for kanton in Reisekanton.allCases {
            for fach in [Reisefach.englisch, .franzoesisch] {
                let karten = Array(Sprachjournal.vorrat(kanton, 6, fach).prefix(2))
                try #require(karten.count == 2)
                var h = Lernreise()
                try schreibe(&h, .profil(kanton, 6))
                for (i, s) in karten.enumerated() {
                    var r = try #require(h.sprache.satzbeginn(s))
                    let start = r.abschliessen("", nachschauen: true)
                    let zug = try #require(start)
                    try schreibe(&h, .spracheV1(kanton, 6, i + 1, zug))
                }
                let stellen = try neuLaden(h).weiterlernen
                #expect(Set(stellen.map(\.ansage)).count == 2)
                for s in karten {
                    let auswahl = Weiterstelle.treffer(in: stellen, suche: s.kartenthema)
                    try #require(auswahl.count == 1)
                    #expect(Weiterstelle.treffer(in: stellen, suche: s.code) == auswahl)
                    let a = auswahl[0]
                    for text in [a.titel, a.ansage, a.bedienlabel] {
                        #expect(text.contains(s.kartenthema) && !text.contains(s.code))
                    }
                    #expect(a.ansage.contains("Zweiter Satz"))
                    #expect(a.weg == .satz(s.code, 1))
                }
            }
        }
    }

    private let z = "ma-1-doppelt"
    private let f = "mathematik-1-paare-zusatz"

    private func schreibe(_ h: inout Lernreise, _ a: Lernreise.Aktion, _ zeit: Int64 = 100) throws {
        let ok = h.anwenden(a, zeit: zeit)
        try #require(ok, "\(a)")
    }

    private func neuLaden(_ h: Lernreise) throws -> Lernreise {
        let basis = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        defer { try? FileManager.default.removeItem(at: basis) }
        func ort(_ profil: String) throws -> Reisespeicher {
            try Reisespeicher(basis: basis, profileID: profil) { $0.base64EncodedString() }
        }
        var alt = Lernreise()
        for s in h.schritte {
            var neu = alt
            try schreibe(&neu, s.aktion, s.zeit)
            try ort("hase").speichern(neu, nach: alt)
            alt = try ort("hase").laden()
            #expect(alt == neu)
        }
        let anderer = try ort("vogel").laden()
        #expect(anderer.weiterlernen.isEmpty)
        let wieder = try ort("hase").laden()
        #expect(wieder == h)
        #expect(wieder.bericht() == h.bericht())
        #expect(wieder.weiterlernen == h.weiterlernen)
        return wieder
    }

    @Test func zweiterSatzBleibtNachNeustartBisZumAbschlussAuchInHoehererKlasse() throws {
        let code = "FS1E.1.A.1.a"
        let s = try #require(Lernstation.finden(code))
        var h = Lernreise()
        try schreibe(&h, .profil(.luzern, 3))
        var r = try #require(h.sprache.satzbeginn(s))
        let start = r.abschliessen("", nachschauen: true)
        let zug = try #require(start)
        try schreibe(&h, .spracheV1(.luzern, 3, 1, zug))
        h = try neuLaden(h)
        let offen = try #require(h.weiterlernen.first)
        #expect(offen.weg == .satz(code, 1) && offen.hinweis.contains("zweiten Satz"))
        #expect(offen.fach == .englisch)
        #expect(!offen.ansage.contains(code) && !offen.ansage.lowercased().contains("touch"))
        #expect(!(offen.titel + offen.hinweis).lowercased().contains("touch"))
        try schreibe(&h, .profil(.luzern, 6))
        #expect(h.weiterlernen.isEmpty)
        let p = try #require(Wiederblick(h, jetzt: 100).punkte.first)
        #expect(p.weg == .satz(code) && p.fortsetzen)
        var z = try #require(h.sprache.satzbeginn(s))
        let ende = z.abschliessen("", nachschauen: true)
        let letzter = try #require(ende)
        try schreibe(&h, .spracheV1(.luzern, 6, 2, letzter))
        try schreibe(&h, .profil(.luzern, 3))
        #expect(h.weiterlernen.isEmpty)
        var neu = try #require(h.sprache.satzbeginn(s))
        let dritter = neu.abschliessen("", nachschauen: true)
        let erneut = try #require(dritter)
        try schreibe(&h, .spracheV1(.luzern, 3, 3, erneut))
        h = try neuLaden(h)
        #expect(h.weiterlernen.map(\.weg) == [.satz(code, 3)])
        #expect(!h.weiterlernen.contains(offen) && h.weiterlernen.first?.id != offen.id)
    }

    @Test func gleichePostInBernUndLuzernBleibtNachNeustartGetrennt() throws {
        var h = Lernreise()
        let s = try #require(Sprachmittlung.angebot(.englisch, klasse: 6, kanton: .luzern))
        #expect(Sprachmittlung.angebot(.englisch, klasse: 6, kanton: .bern)?.id == s.id)
        for k in [Reisekanton.luzern, .bern] {
            try schreibe(&h, .profil(k, 6))
            #expect(Wiederblick(h, jetzt: 500_000).punkte.isEmpty)
            var r = try #require(Nachrichtenrunde(s, einzeln: 1))
            r.mitlesen()
            if k == .bern { r.helfen() }
            let text = r.aktuell.beispiel
            let vergleich = r.prüfen(text)
            let v = try #require(vergleich)
            let nr = h.sprache.einträge.count + 1
            try schreibe(&h, .spracheV1(k, 6, nr, .nachricht(s.id, 1, v)))
        }
        h = try neuLaden(h)
        let bern = try #require(Wiederblick(h, jetzt: 86_500).punkte.first)
        #expect(bern.weg == .nachricht(s.id, 1))
        try schreibe(&h, .profil(.luzern, 6))
        h = try neuLaden(h)
        #expect(Wiederblick(h, jetzt: 86_500).punkte.isEmpty)
        #expect(!h.verfügbar(bern, jetzt: 259_300))
        #expect(Wiederblick(h, jetzt: 259_300).punkte.map(\.weg) == [.nachricht(s.id, 1)])
    }

    @Test func gemischtesHeftNachNeustartUndUhrsprung() throws {
        var h = Lernreise()
        let id = h.zieljournal.nächste(z, .üben)
        let frei = h.freiheft.nächste(f, ort: .luzern)
        let plan = try #require(Tagesweg.finden(z, ort: .luzern))
        let tag = h.tagesheft.nächstes(plan, art: .knacknuss)
        let a = try #require(Jahresauftrag.alle.first { $0.stufe == 1 })
        let jahr = h.jahresmappe.nächsteKennung(a, in: .luzern)
        let labor = try #require(Medienauftrag.angebot(.luzern, 1).first)
        let s = try #require(Lernstation.angebot(.luzern, 1).first)
        let station = h.stationen.nächste(.luzern, s.code)
        try schreibe(&h, .klassenmathe)
        try schreibe(&h, .wählen(1))
        try schreibe(&h, .tipp)
        try schreibe(&h, .beenden, 900)
        try schreibe(&h, .tageszielV1(tag, .beginnen))
        try schreibe(&h, .jahresauftragV1(jahr, .öffnen))
        try schreibe(&h, .zielwegV1(id, .beginnen))
        try schreibe(&h, .freiversuchV1(frei, .beginnen))
        try schreibe(&h, .stationV1(station, .öffnen))
        try schreibe(&h, .medienlaborV1(labor.id, 1, .öffnen))
        try schreibe(&h, .bildwegV1(.luzern, 1, 0, .starten(0, .paar)))
        let wege: [Weiterstelle.Weg] = [.bild(1), .labor(labor.id, 1), .station(station, s.fach),
            .frei(frei), .ziel(id), .jahr(jahr), .tag(tag), .runde(1)]
        #expect(h.weiterlernen.map(\.weg) == wege)
        #expect(Set(h.weiterlernen.map(\.id)).count == 8)
        let fächer: [Reisefach?] = [nil, .informatik, s.fach, .mathematik, .mathematik, a.fach, .mathematik, .mathematik]
        #expect(h.weiterlernen.map(\.fach) == fächer)
        let offen = h.weiterlernen
        #expect(Weiterstelle.sichtbar(offen, ausgeklappt: true, suche: "Bild", fach: .mathematik).isEmpty)
        #expect(Weiterstelle.sichtbar(offen, ausgeklappt: true, suche: "Gleiches Bild").first == offen.first)
        #expect(Weiterstelle.sichtbar(offen, ausgeklappt: true, suche: "", fach: .englisch) == offen)
        #expect(Weiterstelle.sichtbar(offen, ausgeklappt: false, suche: "xyz", fach: .mathematik) == offen)
        let einziges = Array(offen.prefix(1))
        #expect(Weiterstelle.sichtbar(einziges, ausgeklappt: true, suche: "xyz", fach: .deutsch) == einziges)
        try schreibe(&h, .tageszielV1(tag, .vergleichen), 0)
        let vorher = h
        #expect(h.anwenden(.freiversuchV1(frei, .hilfe(2)), zeit: 1000) == false)
        #expect(h == vorher)
        #expect(h.weiterlernen.first?.weg == .tag(tag))
        try schreibe(&h, .profil(.bern, 1))
        #expect(h.weiterlernen.isEmpty)
        try schreibe(&h, .profil(.luzern, 2))
        #expect(h.weiterlernen.isEmpty)
        try schreibe(&h, .profil(.luzern, 1))
        try schreibe(&h, .legewegV1(.öffnen(.start)))
        #expect(h.weiterlernen.isEmpty)
        try schreibe(&h, .legewegV1(.schliessen))
        h = try neuLaden(h)
        #expect(h.weiterlernen == vorher.weiterlernen)
        try schreibe(&h, .tageszielV1(tag, .ablegen))
        try schreibe(&h, .fortsetzen(1))
        #expect(h.weiterlernen.isEmpty)
        #expect(h.runde?.wahl == 1 && h.runde?.tipp == true)
        #expect(h.verlauf.isEmpty)
        try schreibe(&h, .prüfen)
        try schreibe(&h, .beenden)
        #expect(h.weiterlernen.first?.hinweis.contains("geprüft") == true)
        #expect(h.weiterlernen.count == 7 && h.verlauf.count == 1)
    }

    @Test func auchDieViertePauseBleibtErreichbarUndEinAbschlussRuftKeineAlteZurueck() throws {
        var h = Lernreise()
        for fach in [Reisefach.deutsch, .nmg, .musik, .sport] {
            try schreibe(&h, .fachrunde(fach))
            try schreibe(&h, .beenden)
        }
        #expect(h.weiterlernen.map(\.weg) == [.runde(4), .runde(3), .runde(2), .runde(1)])
        try schreibe(&h, .fortsetzen(1))
        try schreibe(&h, .beenden)
        h = try neuLaden(h)
        #expect(h.weiterlernen.map(\.weg) == [.runde(1), .runde(4), .runde(3), .runde(2)])
        try schreibe(&h, .fortsetzen(1))
        for _ in 0..<3 {
            try schreibe(&h, .wählen(0))
            try schreibe(&h, .prüfen)
            try schreibe(&h, .weiter)
        }
        try schreibe(&h, .beenden)
        #expect(h.weiterlernen.map(\.weg) == [.runde(4), .runde(3), .runde(2)])
    }

    @Test func alleVierTeileProZielMitUnabhaengigenZusatzfragen() throws {
        var anzahl = 0
        for ort in Reisekanton.allCases {
            for klasse in 1...6 {
                for weg in Zielweg.angebot(ort, klasse) {
                    var h = Lernreise()
                    if ort != h.kanton || klasse != h.stufe { try schreibe(&h, .profil(ort, klasse)) }
                    var ids = [Zielkennung]()
                    for teil in Zielweg.Teil.allCases {
                        let id = h.zieljournal.nächste(weg.id, teil)
                        try schreibe(&h, .zielwegV1(id, .beginnen))
                        try schreibe(&h, .zielwegV1(id, .tipp))
                        #expect(h.weiterlernen.first?.weg == .ziel(id))
                        #expect(h.weiterlernen.first?.hinweis.contains(teil.titel) == true)
                        try schreibe(&h, .zielwegV1(id, .abgeben(.tastatur(.ziel))))
                        #expect(!h.weiterlernen.contains { $0.weg == .ziel(id) })
                        try schreibe(&h, .zielwegV1(id, .probeV1(.öffnen(.wechsel))))
                        try schreibe(&h, .zielwegV1(id, .probeV1(.tipp(.wechsel))))
                        #expect(h.weiterlernen.first?.titel.contains("Zusatzfrage") == true)
                        ids.append(id)
                        anzahl += 1
                    }
                    #expect(h.weiterlernen.map(\.weg) == ids.reversed().map(Weiterstelle.Weg.ziel))
                    #expect(Set(h.weiterlernen.map(\.id)).count == 4)
                    for id in ids { try schreibe(&h, .zielwegV1(id, .probeV1(.auslassen(.wechsel)))) }
                    #expect(h.weiterlernen.isEmpty && h.zieljournal.belege.count == 4)
                }
            }
        }
        #expect(anzahl == 1140)
    }

    @Test func zusatzfrageUndNeueAufgabeImAnderenKantonSindZweiVerschiedeneEinstiege() throws {
        var h = Lernreise()
        let lu = h.zieljournal.nächste(z, .üben)
        try schreibe(&h, .zielwegV1(lu, .beginnen))
        try schreibe(&h, .zielwegV1(lu, .abgeben(.tastatur(.ziel))))
        try schreibe(&h, .zielwegV1(lu, .probeV1(.öffnen(.wechsel))))
        try schreibe(&h, .profil(.bern, 1))
        let be = h.zieljournal.nächste(z, .üben)
        try schreibe(&h, .zielwegV1(be, .beginnen))
        #expect(h.weiterlernen.map(\.weg) == [.ziel(be)])
        try schreibe(&h, .profil(.luzern, 1))
        #expect(h.weiterlernen.map(\.weg) == [.ziel(lu)])
        try schreibe(&h, .profil(.bern, 1))
        try schreibe(&h, .zielwegV1(be, .abgeben(.tastatur(.ziel))))
        try schreibe(&h, .zielwegV1(be, .probeV1(.öffnen(.wechsel))))
        h = try neuLaden(h)
        #expect(h.weiterlernen.map(\.weg) == [.ziel(be)])
        try schreibe(&h, .profil(.luzern, 1))
        #expect(h.weiterlernen.map(\.weg) == [.ziel(lu)])
    }

    @Test func hilfeRueckfrageUndFreiwilligerVergleichOhneRohdaten() throws {
        var h = Lernreise()
        let id = h.freiheft.nächste(f, ort: h.kanton)
        let frage = try #require(Freifrage.finden(f))
        guard case .erkannt(let wert) = frage.prüfen("0005") else { Issue.record("Fehlender Testbefund"); return }
        try schreibe(&h, .freiversuchV1(id, .beginnen))
        try schreibe(&h, .freiversuchV1(id, .hilfe(1)))
        try schreibe(&h, .freiversuchV1(id, .abgeben(wert)))
        try schreibe(&h, .freiversuchV1(id, .rückfrageV1(.öffnen(.auftrag))))
        h = try neuLaden(h)
        let eintrag = try #require(h.weiterlernen.first)
        #expect(eintrag.hinweis.contains("Rückfrage") && !eintrag.hinweis.contains("0005"))
        #expect(eintrag.weg == .frei(id))
        try schreibe(&h, .freiversuchV1(id, .rückfrageV1(.bestätigen(.auftrag, 0))))
        try schreibe(&h, .freiversuchV1(id, .vergleichen))
        #expect(h.weiterlernen.isEmpty)
        try schreibe(&h, .freiversuchV1(id, .zeigen))
        #expect(h.weiterlernen.first?.weg == .frei(id))
        try schreibe(&h, .freiversuchV1(id, .einschätzen(.unsicher)))
        #expect(h.weiterlernen.isEmpty)
    }

    @Test func jahresauftraegeVomOffenenTippBisZumRueckblick() throws {
        var anzahl = 0
        for a in Jahresauftrag.alle {
            for k in Reisekanton.allCases where k.fächer(stufe: a.stufe).contains(a.fach) {
                var h = Lernreise()
                if h.kanton != k || h.stufe != a.stufe { try schreibe(&h, .profil(k, a.stufe)) }
                let id = h.jahresmappe.nächsteKennung(a, in: k)
                let schritte: [Jahresmappe.Schritt] = [.öffnen, .hilfe(1), .vorgehen(.planen, nil),
                    .wählen(0), .bestätigen, .einschätzen(.passt), .übertragen, .vergleichen]
                for s in schritte {
                    try schreibe(&h, .jahresauftragV1(id, s))
                    #expect(h.weiterlernen.map(\.weg) == [.jahr(id)])
                    if s == .wählen(0) {
                        #expect(h.weiterlernen.first?.hinweis.contains("noch nicht bestätigt") == true)
                        #expect(h.jahresmappe.letzter(a, in: k)?.passt == nil)
                    }
                }
                try schreibe(&h, .jahresauftragV1(id, .rückblick(.unsicher)))
                #expect(h.weiterlernen.isEmpty)
                anzahl += 1
            }
        }
        #expect(anzahl == 124)
    }

    @Test func bildhilfeUndWahlBleibenBisZurBestaetigungOffen() throws {
        var h = Lernreise()
        let anfang: [Bildheft.Zug] = [.starten(0, .paar), .hilfe, .wählen(2)]
        for zug in anfang { try schreibe(&h, .bildwegV1(.luzern, 1, h.bildheft.revision, zug)) }
        h = try neuLaden(h)
        #expect(h.weiterlernen.first?.weg == .bild(1))
        #expect(h.weiterlernen.first?.hinweis.contains("noch nicht bestätigt") == true)
        #expect(h.bildheft.einträge.isEmpty)
        try schreibe(&h, .bildwegV1(.luzern, 1, h.bildheft.revision, .prüfen))
        try schreibe(&h, .bildwegV1(.luzern, 1, h.bildheft.revision, .weiter))
        for _ in 0..<5 { try schreibe(&h, .bildwegV1(.luzern, 1, h.bildheft.revision, .auslassen)) }
        #expect(h.weiterlernen.first?.hinweis.contains("Noch einmal") == true)
        try schreibe(&h, .bildwegV1(.luzern, 1, h.bildheft.revision, .auslassen))
        #expect(h.weiterlernen.isEmpty)
        try schreibe(&h, .bildwegV1(.luzern, 1, h.bildheft.revision, .schliessen))
        #expect(h.weiterlernen.isEmpty)
    }

    @Test func sucheFindetAuchDenOberstenVerweisUndBehaeltDieReihenfolge() throws {
        var h = Lernreise()
        for weg in Zielweg.angebot(.luzern, 1).prefix(7) {
            let id = h.zieljournal.nächste(weg.id, .üben)
            try schreibe(&h, .zielwegV1(id, .beginnen))
        }
        let s = h.weiterlernen
        let erste = try #require(s.first)
        #expect(s.count == 7)
        #expect(Weiterstelle.treffer(in: s, suche: "  " + erste.titel.uppercased() + "  ").first == erste)
        #expect(Weiterstelle.treffer(in: s, suche: "    ") == s)
        #expect(Weiterstelle.treffer(in: s, suche: "nichtvorhanden96337").isEmpty)
        let neu = try neuLaden(h)
        #expect(Weiterstelle.treffer(in: neu.weiterlernen, suche: erste.titel).first == erste)
    }

    @Test func fachsucheNachNeustartInAllenKlassenOhneHilfetexte() throws {
        var fälle = 0, aufträge = 0
        for ort in Reisekanton.allCases {
            for klasse in 1...6 {
                let fächer = ort.fächer(stufe: klasse)
                var h = Lernreise()
                if h.kanton != ort || h.stufe != klasse { try schreibe(&h, .profil(ort, klasse)) }
                var wege: [Reisefach: [Weiterstelle.Weg]] = [:]
                for a in Jahresauftrag.alle where a.stufe == klasse && fächer.contains(a.fach) {
                    let id = h.jahresmappe.nächsteKennung(a, in: ort)
                    try schreibe(&h, .jahresauftragV1(id, .öffnen))
                    try schreibe(&h, .jahresauftragV1(id, .hilfe(1)))
                    wege[a.fach, default: []].insert(.jahr(id), at: 0)
                    aufträge += 1
                }
                let alle = try neuLaden(h).weiterlernen
                #expect(alle == h.weiterlernen)
                #expect(Weiterstelle.fächer(in: alle) == fächer)
                for fach in fächer {
                    let auswahl = Weiterstelle.sichtbar(alle, ausgeklappt: true, suche: " Jahresauftrag ", fach: fach)
                    let erwartet = try #require(wege[fach])
                    #expect(auswahl.map(\.weg) == erwartet)
                    let gesucht = Weiterstelle.treffer(in: alle, suche: fach.titel.uppercased())
                    for stelle in auswahl {
                        #expect(gesucht.contains(stelle) && stelle.fach == fach)
                        #expect(stelle.ansage.localizedStandardContains(fach.titel))
                        #expect(!stelle.ansage.contains(stelle.hinweis))
                    }
                    fälle += 1
                }
            }
        }
        #expect(fälle == 120 && aufträge == 124)
        print("WEITERFACH-V1", fälle, aufträge)
    }

    @Test func offeneTeileSindAuchBeimHoerenUndSuchenVerschieden() throws {
        var ziele = 0, haupt = 0, zusatz = 0
        for ort in Reisekanton.allCases {
            for klasse in 1...6 {
                for weg in Zielweg.angebot(ort, klasse) {
                    var h = Lernreise()
                    if h.kanton != ort || h.stufe != klasse { try schreibe(&h, .profil(ort, klasse)) }
                    var ids = [Zielkennung]()
                    for teil in Zielweg.Teil.allCases {
                        let id = h.zieljournal.nächste(weg.id, teil)
                        try schreibe(&h, .zielwegV2(id, .beginnen))
                        try schreibe(&h, .zielwegV2(id, .tipp))
                        ids.append(id)
                    }
                    for weiter in [false, true] {
                        if weiter {
                            for id in ids {
                                try schreibe(&h, .zielwegV2(id, .abgeben(.tastatur(.ziel))))
                                try schreibe(&h, .zielwegV2(id, .probeV1(.öffnen(.wechsel))))
                                try schreibe(&h, .zielwegV2(id, .probeV1(.vorlesen(.wechsel))))
                            }
                        }
                        let alle = h.weiterlernen
                        try #require(alle.count == 4)
                        #expect(Set(alle.map(\.ansage)).count == 4)
                        for id in ids {
                            let name = id.teil.titel
                            let stelle = try #require(alle.first { $0.weg == .ziel(id) })
                            let stellen = Weiterstelle.sichtbar(alle, ausgeklappt: true, suche: "  " + name.uppercased() + "  ",
                                                               fach: weg.fach)
                            #expect(stellen.contains(stelle))
                            #expect(stelle.ansage.hasSuffix(". " + name))
                            #expect(stelle.bedienlabel.hasSuffix(". " + stelle.hinweis))
                            #expect(!stelle.bedienlabel.contains(name + ". " + name))
                            #expect(!stelle.ansage.contains("Vorlesen angefragt") && !stelle.ansage.contains("Tipp 1"))
                            if weiter {
                                #expect(stelle.hinweis.contains("Vorlesen angefragt") && !stelle.hinweis.contains("Tipp 1"))
                                zusatz += 1
                            } else {
                                #expect(stelle.hinweis == name + " · Tipp 1")
                                haupt += 1
                            }
                        }
                    }
                    ziele += 1
                }
            }
        }
        #expect(ziele == 285 && haupt == 1140 && zusatz == 1140)
        print("WEITERTEIL-V1", ziele, haupt, zusatz)
    }

    @Test func rueckkehrZurEingabeZeigtDenStandOhneLoesung() throws {
        var vorübungen = 0, haupt = 0, zusatz = 0
        for ort in Reisekanton.allCases {
            var h = Lernreise()
            if h.kanton != ort { try schreibe(&h, .profil(ort, 1)) }
            let id = h.zieljournal.nächste(f, .üben)
            func schritt(_ s: Zielweg.Schritt) throws -> Weiterstelle {
                try schreibe(&h, .zielwegV2(id, s))
                h = try neuLaden(h)
                let offen = try #require(h.weiterlernen.first)
                #expect(offen.weg == .ziel(id) && offen.kanton == ort)
                #expect(!offen.ansage.contains(" · Tipp") && !offen.ansage.contains("Vorlesen angefragt"))
                return offen
            }
            let anfang = try schritt(.beginnen)
            let übung = try schritt(.grundlageV1(.öffnen))
            #expect(übung.hinweis.hasSuffix("Vorübung offen"))
            let gewählt = try schritt(.grundlageV1(.wählen(0)))
            #expect(gewählt.hinweis.hasSuffix("Wahl in der Vorübung noch offen"))
            let bestätigt = try schritt(.grundlageV1(.prüfen))
            #expect(bestätigt.hinweis.hasSuffix("Wahl in der Vorübung bestätigt"))
            let zu = try schritt(.grundlageV1(.zurück))
            #expect(zu.hinweis.contains("Vorübung geschlossen") && !zu.hinweis.contains("angeschaut"))
            vorübungen += 1
            let ton = try schritt(.vorlesen)
            let auswahl = try schritt(.auswahl)
            let zurück = try schritt(.tastaturV1)
            #expect(auswahl.hinweis.hasSuffix("Antworten zur Auswahl"))
            #expect(zurück.hinweis == ton.hinweis + " · Zurück zur eigenen Eingabe")
            #expect(zurück.ansage == anfang.ansage && zurück.hinweis.contains("Vorlesen angefragt"))
            #expect(h.zieljournal.belege.isEmpty)
            haupt += 1
            try schreibe(&h, .zielwegV2(id, .abgeben(.tastatur(.ziel))))
            let frage = try schritt(.probeV1(.öffnen(.wechsel)))
            #expect(!frage.hinweis.contains("Vorübung") && !frage.hinweis.contains("Vorlesen"))
            _ = try schritt(.probeV1(.tipp(.wechsel)))
            let bitte = try schritt(.probeV1(.vorlesen(.wechsel)))
            let wahl = try schritt(.probeV1(.auswahl(.wechsel)))
            let feld = try schritt(.probeV1(.tastatur(.wechsel)))
            #expect(bitte.hinweis == frage.hinweis + " · Tipp geöffnet · Vorlesen angefragt")
            #expect(wahl.hinweis == bitte.hinweis + " · Antworten zur Auswahl")
            #expect(feld.hinweis == bitte.hinweis + " · Zurück zur eigenen Eingabe")
            #expect(feld.ansage == frage.ansage && feld.ansage != anfang.ansage)
            #expect(h.zieljournal.probe(id)?.offen?.ergebnis == nil)
            try schreibe(&h, .zielwegV2(id, .probeV1(.auslassen(.wechsel))))
            #expect(h.weiterlernen.isEmpty && h.zieljournal.belege.count == 1)
            zusatz += 1
        }
        #expect(vorübungen == 2 && haupt == 2 && zusatz == 2)
        print("WEITERFELD-V1", vorübungen, haupt, zusatz)
    }
}
