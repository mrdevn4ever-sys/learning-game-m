import Foundation
import Testing
@testable import TaskEngine

struct LernkompassTests {
    private let t: Int64 = 1_800_000_000
    private let tag: Int64 = 86_400

    @discardableResult
    private func runde(_ heft: inout Lernreise, _ start: Lernreise.Aktion, um zeit: Int64,
                       falsch: Bool = false, tipp: Bool = false, ton: Bool = false) throws -> Reisekarte {
        try #require(heft.anwenden(start, zeit: zeit) == true)
        let erste = try #require(heft.runde?.karte)
        while let karte = heft.runde?.karte {
            let anfang = karte.id == erste.id
            if anfang && tipp { try #require(heft.anwenden(.tipp, zeit: zeit) == true) }
            if anfang && ton { try #require(heft.anwenden(.vorlesen, zeit: zeit) == true) }
            let wahl = anfang && falsch ? (karte.richtig + 1) % 3 : karte.richtig
            try #require(heft.anwenden(.wählen(wahl), zeit: zeit) == true)
            try #require(heft.anwenden(.prüfen, zeit: zeit) == true)
            try #require(heft.anwenden(.weiter, zeit: zeit) == true)
        }
        try #require(heft.anwenden(.beenden, zeit: zeit) == true)
        return erste
    }

    @Test func erstNachAbgabeUndOffeneSeiteHatVorrang() throws {
        var heft = Lernreise()
        let start = Lernkompass(heft: heft, jetzt: t)
        #expect(start.themen.isEmpty)
        #expect(start.vorschlag?.aktion == .klassenmathe)
        heft.anwenden(.fachrunde(.deutsch), zeit: t)
        heft.anwenden(.wählen(0), zeit: t)
        let offen = Lernkompass(heft: heft, jetzt: t)
        #expect(offen.themen.isEmpty)
        #expect(offen.vorschlag == nil)
        let runde = try #require(heft.runde)
        heft.anwenden(.beenden, zeit: t)
        let weiter = try #require(Lernkompass(heft: heft, jetzt: t).vorschlag)
        #expect(weiter.grund == .pause)
        #expect(weiter.aktion == .fortsetzen(runde.nummer))
        heft.anwenden(weiter.aktion, zeit: t)
        #expect(heft.runde == runde)
    }

    @Test func tippsTonUndBekannteFrageZaehlenGetrennt() throws {
        var heft = Lernreise()
        let k = try runde(&heft, .fachrunde(.deutsch), um: t, tipp: true, ton: true)
        let v = try #require(Lernkompass(heft: heft, jetzt: t).vorschlag)
        #expect(v.grund == .mitTipp)
        #expect(v.aktion == .kompass(k.id))
        #expect(!v.weitereFrage)
        #expect(v.thema?.begegnung == .ersteFrage)
        #expect(v.thema?.letzteOhneKartentipp == nil)
        let neu = try runde(&heft, v.aktion, um: t + 5)
        #expect(neu.id == k.id)
        let folge = Lernkompass(heft: heft, jetzt: t + 6)
        let z = try #require(folge.themen.first { $0.id == k.id })
        #expect(z.begegnung == .gleicheFrage)
        #expect(z.verschiedeneFragen == 1)
        #expect(z.abgaben == 2)
        #expect(z.passendeWahlen == 2)
        #expect(z.mitTipp == 1)
        #expect(z.mitVorlesewunsch == 1)
        #expect(!z.letzte.mitTipp && !z.letzte.tonAngefordert)
        #expect(z.letzteOhneKartentipp == z.letzte)
        #expect(folge.vorschlag?.grund == .entdecken)
        try runde(&heft, v.aktion, um: t + 10, tipp: true)
        let danach = Lernkompass(heft: heft, jetzt: t + 10)
        #expect(danach.themen.first { $0.id == k.id }?.letzteOhneKartentipp == z.letzte)
    }

    @Test func nachZweiterSchwierigkeitAbwechslungStattSchleife() throws {
        var heft = Lernreise()
        let k = try runde(&heft, .fachrunde(.deutsch), um: t, falsch: true)
        let v = try #require(Lernkompass(heft: heft, jetzt: t).vorschlag)
        #expect(v.grund == .nochEinmal)
        #expect(v.thema?.lektion.id == k.id)
        try runde(&heft, v.aktion, um: t, falsch: true)
        #expect(Lernkompass(heft: heft, jetzt: t).vorschlag?.fach == .mathematik)
        let erneut = Lernkompass(heft: heft, jetzt: t + tag)
        #expect(erneut.vorschlag?.aktion == .kompass(k.id))
        #expect(erneut.vorschlag?.grund == .nachAbstand)
    }

    @Test func gleicheFrageVerlaengertDieFristAuchNachEinerPauseNicht() throws {
        var heft = Lernreise()
        let k = try runde(&heft, .fachrunde(.deutsch), um: t)
        try runde(&heft, .kompass(k.id), um: t + tag)
        let kompass = Lernkompass(heft: heft, jetzt: t + tag)
        let stand = try #require(kompass.themen.first { $0.id == k.id })
        #expect(stand.intervallInTagen == 1)
        #expect(stand.begegnung == .gleicheFrage)
        #expect(stand.abstand == tag)
    }

    @Test func geraeteabstandWaechstNurBeiNeuerPassenderWahlNachFrist() throws {
        var heft = Lernreise()
        let k = try runde(&heft, .klassenmathe, um: t)
        let thema = try #require(Lernmaterial.zurKarte(k))
        var zeit = t
        for tage in [1, 3, 7, 14, 28, 28] {
            let termin = zeit + Int64(tage) * tag
            let davor = try #require(Lernkompass(heft: heft, jetzt: termin - 1).themen.first { $0.id == thema.id })
            #expect(davor.intervallInTagen == tage)
            #expect(!davor.fällig)
            let fällig = Lernkompass(heft: heft, jetzt: termin)
            #expect(fällig.themen.first { $0.id == thema.id }?.fällig == true)
            try runde(&heft, .kompass(k.id), um: termin)
            zeit = termin
        }
        try runde(&heft, .kompass(k.id), um: zeit, tipp: true)
        #expect(Lernkompass(heft: heft, jetzt: zeit).themen.first { $0.id == thema.id }?.intervallInTagen == 1)
    }

    @Test func ruecksprungAufZwischenschrittUndUnbekannteUhr() throws {
        var heft = Lernreise()
        let k = try runde(&heft, .fachrunde(.deutsch), um: t)
        for jetzt in [Int64.min, 0, t - 1, Int64.max] {
            let unsicher = Lernkompass(heft: heft, jetzt: jetzt)
            #expect(unsicher.zeitUnklar)
            #expect(unsicher.themen.allSatisfy { $0.intervallInTagen == nil && !$0.fällig })
            #expect(unsicher.vorschlag?.grund != .nachAbstand)
        }
        heft.anwenden(.kompass(k.id), zeit: t - 60)
        let karte = try #require(heft.runde?.karte)
        heft.anwenden(.wählen(karte.richtig), zeit: t + tag)
        heft.anwenden(.prüfen, zeit: t + tag)
        heft.anwenden(.weiter, zeit: t + tag)
        heft.anwenden(.beenden, zeit: t + tag)
        let neu = Lernkompass(heft: heft, jetzt: t + tag)
        let stand = try #require(neu.themen.first { $0.id == k.id })
        #expect(stand.begegnung == .gleicheFrage)
        #expect(stand.abstand == nil)
        #expect(stand.intervallInTagen == 1)
        #expect(neu.zeitUnklar)
        let unklar = Lernkompass(heft: heft, jetzt: t + 10 * tag, uhrUnsicher: true)
        #expect(unklar.themen.allSatisfy { $0.abstand == nil && !$0.fällig })
    }

    @Test func fehlendeZeitVerhindertNurDenZeitvergleich() throws {
        var heft = Lernreise()
        let k = try runde(&heft, .fachrunde(.deutsch), um: 0, falsch: true)
        let kompass = Lernkompass(heft: heft, jetzt: t)
        #expect(kompass.zeitUnklar)
        #expect(kompass.themen.allSatisfy { $0.intervallInTagen == nil && !$0.fällig })
        #expect(kompass.vorschlag?.grund == .nochEinmal)
        #expect(kompass.vorschlag?.aktion == .kompass(k.id))
        try runde(&heft, .kompass(k.id), um: t)
        let erneut = Lernkompass(heft: heft, jetzt: t)
        let stand = try #require(erneut.themen.first { $0.id == k.id })
        #expect(stand.abgaben == 2)
        #expect(stand.abstand == nil)
        #expect(stand.intervallInTagen == 1)
    }

    @Test func klassenKantoneUndSprachenBleibenGetrennt() throws {
        var heft = Lernreise()
        heft.anwenden(.profil(.luzern, 3), zeit: t)
        let en = try runde(&heft, .fachrunde(.englisch), um: t, falsch: true)
        let de = try runde(&heft, .fachrunde(.deutsch), um: t)
        heft.anwenden(.profil(.bern, 3), zeit: t)
        #expect(Lernkompass(heft: heft, jetzt: t).themen.isEmpty)
        #expect(heft.anwenden(.kompass(en.id), zeit: t) == false)
        #expect(heft.anwenden(.kompass(de.id), zeit: t) == false)
        try runde(&heft, .fachrunde(.franzoesisch), um: t)
        heft.anwenden(.profil(.bern, 4), zeit: t)
        #expect(Lernkompass(heft: heft, jetzt: t).themen.isEmpty)
        heft.anwenden(.profil(.luzern, 3), zeit: t)
        let lu = Lernkompass(heft: heft, jetzt: t)
        #expect(lu.themen.count == 6)
        #expect(lu.vorschlag?.aktion == .kompass(en.id))
    }

    @Test func matheVarianteGleichesThemaAndereFrageOhneZaehlerverlust() throws {
        var heft = Lernreise()
        let k = try runde(&heft, .klassenmathe, um: t, falsch: true)
        let v = try #require(Lernkompass(heft: heft, jetzt: t).vorschlag)
        #expect(v.weitereFrage)
        let neu = try runde(&heft, v.aktion, um: t + 60)
        #expect(neu.frage != k.frage)
        #expect(Lernmaterial.zurKarte(neu)?.id == Lernmaterial.zurKarte(k)?.id)
        let stand = try #require(Lernkompass(heft: heft, jetzt: t + 60).themen.first { $0.id == v.thema?.id })
        #expect(stand.begegnung == .andereFrage)
        #expect(stand.verschiedeneFragen == 2)
        #expect(stand.passendeWahlen == 1)
        #expect(stand.abstand == 60)
        let regulär = try runde(&heft, .klassenmathe, um: t + 90)
        #expect(regulär.id == "ma-v1-1-3")
    }

    @Test func ausgeschoepfterZahlenraumBleibtEineBekannteFrage() throws {
        var heft = Lernreise()
        try runde(&heft, .klassenmathe, um: t)
        let doppelt = try #require(heft.verlauf.last?.karte)
        let thema = try #require(Lernmaterial.zurKarte(doppelt))
        #expect(thema.id == "ma-1-doppelt")
        // In Klasse 1 stehen für das Doppelte die neun Zahlen 2 bis 10 bereit.
        for _ in 0..<9 {
            try runde(&heft, .kompass(doppelt.id), um: t)
        }
        let kompass = Lernkompass(heft: heft, jetzt: t)
        let stand = try #require(kompass.themen.first { $0.id == thema.id })
        #expect(stand.begegnung == .gleicheFrage)
        #expect(stand.abgaben == 10)
        #expect(stand.verschiedeneFragen == 9)
    }

    @Test func keineArchivaufgabeUndKeineUnbekannteKennung() throws {
        var heft = Lernreise()
        heft.anwenden(.profil(.luzern, 2), zeit: t)
        try runde(&heft, .starten(.mathematik), um: t)
        #expect(heft.verlauf.last?.karte.id == "ma-v1-2-2")
        #expect(heft.anwenden(.kompass("ma-v1-2-2"), zeit: t) == false)
        #expect(heft.anwenden(.kompass("unbekannt"), zeit: t) == false)
        #expect(Lernkompass(heft: heft, jetzt: t).themen.count == 2)
        for k in ReiseKarten.alle where !ReiseKarten.aktuell.contains(where: { $0.id == k.id }) {
            #expect(!Lernkompass.aktiv(k))
        }
    }

    @Test func jederEmpfohleneEinstiegInBeidenProfilenStartet() throws {
        for kanton in Reisekanton.allCases {
            for stufe in 1...6 {
                var heft = Lernreise()
                heft.anwenden(.profil(kanton, stufe), zeit: t)
                let anzahl = heft.fächer.count + heft.vertiefungsfächer.count
                for i in 0..<anzahl {
                    let v = try #require(Lernkompass(heft: heft, jetzt: t).vorschlag)
                    #expect(v.grund == (i < heft.fächer.count ? .entdecken : .vertiefen))
                    let k = try runde(&heft, v.aktion, um: t)
                    #expect(v.fach == k.fach)
                }
                let plan = Lernkompass(heft: heft, jetzt: t)
                #expect(plan.themen.count == anzahl * 3)
                #expect(plan.vorschlag?.grund == .abwechseln)
            }
        }
    }

    @Test func kompassStartLaesstSichNachJederAktionWiederherstellen() throws {
        let pfad = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: pfad) }
        let ort = try Reisespeicher(basis: pfad, profileID: "vogel") { $0.base64EncodedString() }
        var heft = Lernreise()
        try runde(&heft, .klassenmathe, um: t, tipp: true)
        let v = try #require(Lernkompass(heft: heft, jetzt: t).vorschlag)
        heft.anwenden(v.aktion, zeit: t + tag)
        let karte = try #require(heft.runde?.karte)
        try #require(heft.anwenden(.wählen(karte.richtig), zeit: t + tag) == true)
        try #require(heft.anwenden(.prüfen, zeit: t + tag) == true)
        try #require(heft.anwenden(.weiter, zeit: t + tag) == true)
        try #require(heft.anwenden(.beenden, zeit: t + tag) == true)
        var kopie = Lernreise()
        for schritt in heft.schritte {
            let alt = kopie
            try #require(kopie.anwenden(schritt.aktion, zeit: schritt.zeit) == true)
            try ort.speichern(kopie, nach: alt)
            #expect(try ort.laden() == kopie)
        }
        let wiederhergestellt = try ort.laden()
        #expect(Lernkompass(heft: wiederhergestellt, jetzt: t + tag) == Lernkompass(heft: heft, jetzt: t + tag))
    }

    @Test func passendeAnschluesseFuerKonkreteSpielkarten() throws {
        let plan: [(Int, Reisefach, String, Denkgebiet)] = [
            (1, .informatik, "informatik-1-muster-v2", .schleife),
            (3, .informatik, "informatik-3-schleife-v1", .schleife),
            (6, .informatik, "informatik-6-schleifen-v1", .schleife),
            (5, .nmg, "nmg-5-versuch-v1", .wasser),
            (3, .mathematik, "ma-3-summe", .stelle),
            (5, .mathematik, "ma-5-ausgleich", .gleich), (6, .mathematik, "ma-6-ausgleich", .gleich),
            (5, .mathematik, "ma-5-anteil", .bruch), (6, .mathematik, "ma-6-anteil", .bruch)
        ]
        for k in Reisekanton.allCases {
            for klasse in [1, 3, 5, 6] {
                for fach in [Reisefach.mathematik, .informatik, .nmg, .deutsch] {
                    var h = Lernreise()
                    h.anwenden(.profil(k, klasse), zeit: t)
                    for _ in 0..<(fach == .mathematik ? 4 : 1) {
                        let aktion: Lernreise.Aktion = fach == .mathematik ? .klassenmathe : .fachrunde(fach)
                        try #require(h.anwenden(aktion, zeit: t) == true)
                        while let karte = h.runde?.karte {
                            try #require(h.anwenden(.tipp, zeit: t) == true)
                            try #require(h.anwenden(.wählen(karte.richtig), zeit: t) == true)
                            try #require(h.anwenden(.prüfen, zeit: t) == true)
                            try #require(h.anwenden(.weiter, zeit: t) == true)
                        }
                        try #require(h.anwenden(.beenden, zeit: t) == true)
                    }
                    let themen = Lernkompass(heft: h, jetzt: t).themen
                    let alle = themen.compactMap { $0.anschluss(im: h.denkbuch) }
                    let auswahl = plan.filter { $0.0 == klasse && $0.1 == fach }
                    #expect(Set(alle.map(\.id)) == Set(auswahl.map { $0.2 }), "\(klasse) \(fach)")
                    for (_, _, name, gebiet) in auswahl {
                        let a = try #require(alle.first { $0.id == name })
                        #expect(a.start.gebiet == gebiet && a.start.ort == k.rawValue && a.start.klasse == klasse)
                        #expect(a.grund.contains("Tipp") && h.nimmtAn(a, a.start))
                    }
                }
            }
        }
    }

    @Test func abweichendeWahlOeffnetFreiwilligeGegenprobeImEigenenHeft() throws {
        var h = Lernreise()
        let karte = try runde(&h, .fachrunde(.informatik), um: t, falsch: true)
        let thema = try #require(Lernkompass(heft: h, jetzt: t).themen.first { $0.id == karte.id })
        let angebot = try #require(thema.anschluss(im: h.denkbuch))
        #expect(angebot.grund.contains("noch nicht") && !angebot.grund.contains("Tipp"))
        let karten = h.verlauf
        var id = angebot.start
        for i in 0..<3 {
            #expect(h.nimmtAn(angebot, id))
            try #require(h.anwenden(.denkV1(id, .antwort(nil, sicher: false)), zeit: t + 2) == true)
            #expect(!h.nimmtAn(angebot, id))
            id = h.denkbuch.kennung(.schleife, ort: "Luzern", klasse: 1)
            if i < 2 {
                #expect(h.nimmtAn(angebot, id))
                try #require(h.anwenden(.denkV1(id, .weiter), zeit: t + 2) == true)
                id = h.denkbuch.kennung(.schleife, ort: "Luzern", klasse: 1)
            }
        }
        #expect(h.verlauf == karten && h.denkbuch.fertig(id))
        #expect(thema.anschluss(im: h.denkbuch)?.taste.contains("ansehen") == true)
        #expect(!h.nimmtAn(angebot, h.denkbuch.kennung(.wasser, ort: "Luzern", klasse: 1)))
        h.anwenden(.profil(.bern, 1), zeit: t + 3)
        #expect(!h.nimmtAn(angebot, id))
        h.anwenden(.profil(.luzern, 1), zeit: t + 4)
        h.anwenden(.legewegV1(.öffnen(.start)), zeit: t + 4)
        #expect(!h.nimmtAn(angebot, id))
        h.anwenden(.legewegV1(.schliessen), zeit: t + 5)
        try runde(&h, .kompass(karte.id), um: t + 6)
        #expect(!h.nimmtAn(angebot, id))
        let nachher = try #require(Lernkompass(heft: h, jetzt: t + 6).themen.first { $0.id == karte.id })
        #expect(nachher.anschluss(im: h.denkbuch) == nil)
    }

    @Test func direkterSprungUndUnbekannteAnzeigeSetzenKeinenTermin() throws {
        for zeiten: [Int64] in [[100_000, 100_000, 1], [0, 1, 1], [100_000, 1, 2], [1, 0, 2]] {
            var h = Lernreise()
            try #require(h.anwenden(.fachrunde(.deutsch), zeit: zeiten[0]) == true)
            let k = try #require(h.runde?.karte)
            try #require(h.anwenden(.wählen((k.richtig + 1) % 3), zeit: zeiten[1]) == true)
            try #require(h.anwenden(.prüfen, zeit: zeiten[2]) == true)
            try #require(h.anwenden(.beenden, zeit: zeiten[2]) == true)
            let plan = Lernkompass(heft: h, jetzt: 200_000)
            let stand = try #require(plan.themen.first)
            #expect(plan.zeitUnklar && !stand.fällig && stand.fälligAb == nil)
            #expect(stand.abgaben == 1 && !stand.letzte.passt)
            #expect(!Wiederblick(h, jetzt: 200_000).punkte.contains { $0.weg == .karte(k.id) })
        }
    }

    @Test func wechselndePlaetzeSindKeinAndererFehler() throws {
        var h = Lernreise()
        let k = try runde(&h, .fachrunde(.deutsch), um: t, falsch: true)
        let a = try #require(h.verlauf.first)
        let wahl = k.antworten[a.wahl]
        let thema = try #require(Lernkompass(heft: h, jetzt: t).themen.first { $0.id == k.id })
        let weg = try #require(Lektionsweg(thema: thema, heft: h.lektionen))
        #expect(weg.einstieg == .mitmachen && h.verfügbar(weg))
        for nummer in 1...3 {
            try #require(h.anwenden(.kompass(k.id), zeit: t) == true)
            let frage = try #require(h.runde?.karte)
            let i = try #require(frage.antworten.indices.first { i in
                if nummer == 3 { return i == frage.richtig }
                return i != frage.richtig && (frage.antworten[i] == wahl) == (nummer == 1)
            })
            for schritt in [Lernreise.Aktion.wählen(i), .prüfen, .weiter, .beenden] {
                try #require(h.anwenden(schritt, zeit: t) == true)
            }
            let neu = try #require(Lernkompass(heft: h, jetzt: t).themen.first { $0.id == k.id })
            let folge = try #require(Lektionsweg(thema: neu, heft: h.lektionen))
            #expect(neu.gleicheAbweichung == (nummer == 1))
            #expect(neu.abweichungenInFolge == (nummer == 3 ? 0 : nummer + 1))
            #expect(folge.einstieg == (nummer == 3 ? .selbst : .verstehen))
            #expect(!h.verfügbar(weg) && h.verfügbar(folge))
        }
    }

    @Test func eigeneAngabeBestimmtEinstiegUndAlteTasteVerfaellt() throws {
        var h = Lernreise()
        let k = try runde(&h, .fachrunde(.informatik), um: t, tipp: true)
        let thema = try #require(Lernkompass(heft: h, jetzt: t).themen.first { $0.id == k.id })
        var weg = try #require(Lektionsweg(thema: thema, heft: h.lektionen))
        #expect(weg.einstieg == .selbst && weg.grund.contains("Tipp"))
        let vorher = h.verlauf
        for art in Lektionsheft.Angabe.allCases {
            let a = Lernreise.Aktion.lektionscheckV1(.luzern, 1, h.lektionen.revision, k.id, art, 2)
            try #require(h.anwenden(a, zeit: t) == true)
            #expect(!h.verfügbar(weg))
            weg = try #require(Lektionsweg(thema: thema, heft: h.lektionen))
            #expect(weg.einstieg == art.einstieg && weg.ansage.contains(art.text))
            #expect(h.verfügbar(weg) && h.verlauf == vorher)
        }
        try #require(h.anwenden(.legewegV1(.öffnen(.start)), zeit: t) == true)
        #expect(!h.verfügbar(weg))
        try #require(h.anwenden(.legewegV1(.schliessen), zeit: t) == true)
        try #require(h.anwenden(.klassenmathe, zeit: t) == true)
        #expect(!h.verfügbar(weg))
    }

    @Test func alleModulvariantenFuehrenZurKonkretenHilfeseite() throws {
        var fragen = Set<String>(), seiten = Set<String>(), andere = Set<String>()
        for ort in Reisekanton.allCases {
            var hier = Set<String>(), anzahl = 0
            for stufe in 1...6 {
                for ziel in Zielweg.angebot(ort, stufe) {
                    for v in ["A", "B", "C"] {
                        let q = try #require(Modulfrage.finden("modul-v1-" + v + "-" + ziel.id))
                        let l = try #require(q.hilfe?.seite)
                        var h = Lernreise()
                        h.anwenden(.profil(ort, stufe), zeit: t)
                        let start = Lernreise.Aktion.modultestV1(ziel.fach, [q.id])
                        try runde(&h, start, um: t, falsch: true)
                        let weg = try #require(h.modulLernwege.first)
                        #expect(weg.lektion == l && weg.einstieg == .mitmachen)
                        #expect(weg.abschnitt == ziel && weg.kanton == ort)
                        #expect(h.modulLernwege.count == 1 && h.verlauf.count == 1)
                        if v != "C" && q.lektion != l { andere.insert(q.id) }
                        fragen.insert(q.id)
                        seiten.insert(l.id)
                        hier.insert(l.id)
                        anzahl += 1
                    }
                }
            }
            #expect(anzahl == (ort == .luzern ? 426 : 429))
            #expect(hier.count == (ort == .luzern ? 252 : 254))
        }
        #expect(fragen.count == 441 && seiten.count == 262 && andere.count == 174)
    }

    @Test func fruehereAbschnittsseiteBleibtTrotzGezielterModulhilfeErhalten() throws {
        for (id, seite) in [("B-ma-1-doppelt", "ma-1-differenz"),
                            ("B-franzoesisch-4-ecole-zusatz", "franzoesisch-4-ort-v1"),
                            ("A-musik-1-paar-v2", "musik-1-vertiefung-berg-v2"),
                            ("B-gestalten-2-bildteil-v2", "gestalten-2-vertiefung-fenster-v1"),
                            ("A-sport-6-teilung-v2", "sport-6-plan-v2")] {
            let q = try #require(Modulfrage.finden("modul-v1-" + id))
            #expect(q.hilfe?.seite.id == seite && q.lektion.id != seite)
            #expect(Lernmaterial.zurKarte(q.karte) == q.lektion)
        }
    }

    @Test func letzteModulwahlJeLektionUndProfilZaehlt() throws {
        var h = Lernreise()
        let start = Lernreise.Aktion.modultestV1(.mathematik, ["modul-v1-B-ma-1-doppelt"])
        try runde(&h, start, um: t, falsch: true)
        let eins = try #require(h.modulLernwege.first)
        #expect(h.verfügbar(eins))
        try runde(&h, start, um: t, tipp: true)
        let zwei = try #require(h.modulLernwege.first)
        #expect(zwei.einstieg == .selbst && h.modulLernwege.count == 1 && !h.verfügbar(eins))
        try #require(h.anwenden(.profil(.bern, 1), zeit: t) == true)
        #expect(!h.verfügbar(zwei) && h.modulLernwege.isEmpty)
        try #require(h.anwenden(.profil(.luzern, 1), zeit: t) == true)
        #expect(h.verfügbar(zwei))
        try runde(&h, start, um: t)
        #expect(h.modulLernwege.isEmpty && !h.verfügbar(zwei))
    }

    @Test func alleKartenUndModuleMitEindeutigerSeitenzuordnung() throws {
        var karten = Set<String>(), gesamt = Set<String>()
        for ort in Reisekanton.allCases {
            var hier = Set<String>()
            for klasse in 1...6 {
                for k in ReiseKarten.aktuell + ReiseVertiefung.aktuell where
                    k.stufe == klasse && ort.fächer(stufe: klasse).contains(k.fach) {
                    let l = try #require(Lernmaterial.zurKarte(k))
                    hier.insert(l.id)
                    karten.insert(l.id)
                }
                for art in ReiseMathe.aktiveLernthemen(stufe: klasse) {
                    let id = "ma-\(klasse)-\(art)"
                    hier.insert(id)
                    karten.insert(id)
                }
                for ziel in Zielweg.angebot(ort, klasse) {
                    for v in ["A", "B", "C"] {
                        let q = try #require(Modulfrage.finden("modul-v1-" + v + "-" + ziel.id))
                        let l = try #require(q.hilfe?.seite)
                        hier.insert(l.id)
                    }
                }
            }
            #expect(hier.count == (ort == .luzern ? 352 : 353))
            gesamt.formUnion(hier)
        }
        #expect(karten.count == 318 && gesamt.count == 363)
        var aktiv = Set<String>()
        for ort in Reisekanton.allCases {
            for stufe in 1...6 {
                for fach in ort.fächer(stufe: stufe) {
                    let liste = Lernmaterial.fachthemen(fach: fach, stufe: stufe, kanton: ort)
                    aktiv.formUnion(liste.map(\.id))
                }
            }
        }
        let ohneKarte = aktiv.subtracting(gesamt)
        let ohneSchreibprobe = ohneKarte.filter { Schreibprobe.aufgabe($0) == nil }
        #expect(aktiv.count == 390 && gesamt.isSubset(of: aktiv))
        #expect(ohneKarte.count == 27 && ohneSchreibprobe.count == 10)
        #expect(ohneSchreibprobe == Set(Aussageprobe.katalog.keys.filter { $0.hasSuffix("-zusatz") }))
    }

    @Test func neuereAbgabenBestimmenDenWegAuchBeiGleicherOderRuecklaeufigerUhr() throws {
        for jetzt in [t, t - 80, Int64(0)] {
            var h = Lernreise()
            let k = try runde(&h, .fachrunde(.informatik), um: t, falsch: true)
            let erste = try #require(h.verlauf.first)
            let wortlaut = erste.karte.antworten[erste.wahl]
            try #require(h.anwenden(.lektionscheckV1(.luzern, 1, 0, k.id, .erklären, 0), zeit: t) == true)
            func einstieg(_ buch: Lernreise) throws -> Lektionsweg {
                let thema = try #require(Lernkompass(heft: buch, jetzt: t).themen.first { $0.id == k.id })
                return try #require(Lektionsweg(thema: thema, heft: buch.lektionen))
            }
            let alt = try einstieg(h)
            #expect(alt.einstieg == .selbst)
            try #require(h.anwenden(.kompass(k.id), zeit: jetzt) == true)
            let karte = try #require(h.runde?.karte)
            let i = try #require(karte.antworten.firstIndex(of: wortlaut))
            for a in [Lernreise.Aktion.wählen(i), .prüfen, .weiter, .beenden] {
                try #require(h.anwenden(a, zeit: jetzt) == true)
            }
            let folge = try einstieg(h)
            #expect(folge.einstieg == .verstehen && folge.grund.contains("zweimal"))
            #expect(h.verfügbar(folge) && !h.verfügbar(alt))
            let eintrag = try #require(h.lektionen.letzter(.luzern, k.id))
            #expect(eintrag.angabe == .erklären && alt.berücksichtigt(eintrag))
            #expect(!folge.berücksichtigt(eintrag))
            var kopie = Lernreise()
            for s in h.schritte { try #require(kopie.anwenden(s.aktion, zeit: s.zeit) == true) }
            #expect(try einstieg(kopie) == folge)
            try #require(h.anwenden(.lektionscheckV1(.luzern, 1, 1, k.id, .schritt, 1), zeit: jetzt) == true)
            let neu = try einstieg(h)
            #expect(neu.einstieg == .mitmachen && !h.verfügbar(folge) && h.verfügbar(neu))
        }
    }

    @Test func bestaetigungNachPauseZaehltAuchNachZwischenzeitlicherAngabe() throws {
        for k in Reisekanton.allCases {
            var h = Lernreise()
            if k != h.kanton { try #require(h.anwenden(.profil(k, 1), zeit: t) == true) }
            let id = "modul-v1-B-ma-1-doppelt"
            let ziel = "ma-1-differenz"
            let start = Lernreise.Aktion.modultestV1(.mathematik, [id])
            try #require(h.anwenden(start, zeit: t) == true)
            let r = try #require(h.runde)
            let karte = try #require(r.karte)
            try #require(h.anwenden(.wählen((karte.richtig + 1) % 3), zeit: t) == true)
            try #require(h.anwenden(.beenden, zeit: t) == true)
            try #require(h.anwenden(.lektionscheckV1(k, 1, 0, ziel, .erklären, 0), zeit: t) == true)
            #expect(h.modulLernwege.isEmpty)
            for a in [Lernreise.Aktion.fortsetzen(r.nummer), .prüfen, .weiter, .beenden] {
                try #require(h.anwenden(a, zeit: t) == true)
            }
            let w = try #require(h.modulLernwege.first)
            #expect(w.lektion.id == ziel && w.einstieg == .mitmachen && h.verfügbar(w))
            #expect(h.verlauf.last?.lektionsstand == 1)
            try #require(h.anwenden(.lektionscheckV1(k, 1, 1, ziel, .beispiel, 2), zeit: t) == true)
            let neu = try #require(h.modulLernwege.first)
            #expect(neu.einstieg == .verstehen && h.verfügbar(neu) && !h.verfügbar(w))
            let unsicher = try #require(h.lektionen.letzter(k, ziel))
            #expect(neu.berücksichtigt(unsicher))
            try runde(&h, start, um: t, tipp: true)
            let hilfe = try #require(h.modulLernwege.first)
            #expect(hilfe.einstieg == .selbst && hilfe.grund.contains("Tipp") && !h.verfügbar(neu))
            #expect(!hilfe.berücksichtigt(unsicher))
            try #require(h.anwenden(.lektionscheckV1(k, 1, 2, ziel, .schritt, 0), zeit: t) == true)
            let danach = try #require(h.lektionen.letzter(k, ziel))
            #expect(hilfe.berücksichtigt(danach) && !h.verfügbar(hilfe))
        }
    }

    @Test func modulTippErstBeimPruefenBelegtAuchNachUnterbruch() throws {
        for ort in Reisekanton.allCases {
            var anfang = Lernreise()
            if ort != anfang.kanton {
                try #require(anfang.anwenden(.profil(ort, 1), zeit: t) == true)
            }
            let aktion = Lernreise.Aktion.modultestV1(.mathematik, ["modul-v1-B-ma-1-doppelt"])
            try #require(anfang.anwenden(aktion, zeit: t) == true)
            let runde = try #require(anfang.runde)
            let karte = try #require(runde.karte)
            let wahl = Lernreise.Aktion.wählen(karte.richtig)
            let abläufe: [[Lernreise.Aktion]] = [[wahl], [wahl, .tipp], [.tipp, wahl]]
            for ablauf in abläufe {
                var h = anfang
                for aktion in ablauf + [.beenden] {
                    try #require(h.anwenden(aktion, zeit: t + 1) == true)
                }
                #expect(h.verlauf.isEmpty && h.modulLernwege.isEmpty)
                for aktion in [Lernreise.Aktion.fortsetzen(runde.nummer), .prüfen, .weiter, .beenden] {
                    try #require(h.anwenden(aktion, zeit: t + 2) == true)
                }
                let antwort = try #require(h.verlauf.last)
                #expect(antwort.passt && antwort.mitTipp == ablauf.contains(.tipp))
                if ablauf.contains(.tipp) {
                    let weg = try #require(h.modulLernwege.first)
                    let satz = "Deine Antwort auf die Modulfrage passte. Beim Prüfen war der Tipp offen."
                    #expect(weg.grund.hasPrefix(satz) && weg.ansage.contains(satz))
                    #expect(weg.einstieg == .selbst && h.verfügbar(weg))
                } else {
                    #expect(h.modulLernwege.isEmpty)
                }
            }
        }
    }
}
