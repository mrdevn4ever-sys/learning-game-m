import Foundation
import Testing
@testable import TaskEngine

struct WiederblickTests {
    @Test func kommendeLektionschecksBleibenBeiKlasseFachUndKanton() throws {
        for ort in Reisekanton.allCases {
            for stufe in 1...6 {
                var h = Lernreise()
                if ort != h.kanton || stufe != h.stufe { try schritt(&h, .profil(ort, stufe)) }
                var zeit: Int64 = 100
                for fach in h.fächer {
                    let angebot = Lernmaterial.fachthemen(fach: fach, stufe: stufe, kanton: ort)
                    let l = try #require(angebot.first)
                    let revision = h.lektionen.revision
                    try schritt(&h, .lektionscheckV1(ort, stufe, revision, l.id, .schritt, 1), zeit)
                    zeit += 1
                }
                let alt = h
                let vor = plan(h, tag + 99)
                #expect(vor.punkte.isEmpty && vor.nächsterWechsel == tag + 100)
                for (index, fach) in h.fächer.enumerated() {
                    let termin = try #require(vor.ausblick(fach))
                    #expect(termin.ab == tag + 100 + Int64(index))
                    #expect(termin.bezeichnung.contains(fach.titel) && termin.art == "Lektionscheck")
                    let jetzt = plan(h, termin.ab)
                    let punkt = try #require(jetzt.bereich(fach).first)
                    #expect(punkt.titel == termin.thema && punkt.art == termin.art)
                    #expect(jetzt.ausblick(fach) == nil)
                    #expect(jetzt.nächsterWechsel == (index + 1 < h.fächer.count ? termin.ab + 1 : nil))
                }
                #expect(h == alt)
                try schritt(&h, .profil(ort == .bern ? .luzern : .bern, stufe), zeit)
                #expect(plan(h, tag + 99).ausblick() == nil)
            }
        }
    }

    @Test func fachfilterZeigtKommendeTermineUndBleibtOhneTrefferLoeschbar() throws {
        var h = Lernreise()
        try schritt(&h, .lektionscheckV1(.luzern, 1, 0, "deutsch-1-reim-v1", .schritt, 0))
        try schritt(&h, .lektionscheckV1(.luzern, 1, 1, "musik-1-klang-v1", .erklären, 0), 101)
        let vorher = plan(h, 102)
        #expect(vorher.punkte.isEmpty && vorher.anwendungen.isEmpty)
        let alle = vorher.fachwahl(h.fächer, gewählt: nil)
        #expect(alle.filterZeigen && alle.aktiv == nil)
        let erwartet = h.fächer.filter { $0 == .deutsch || $0 == .musik }
        #expect(alle.fächer == erwartet)
        #expect(vorher.ausblick(alle.aktiv)?.fach == .deutsch)
        for zeit: Int64 in [102, 100 + tag] {
            let p = plan(h, zeit)
            let wahl = p.fachwahl(h.fächer, gewählt: .musik)
            #expect(wahl.aktiv == .musik && wahl.filterZeigen)
            #expect(p.bereich(wahl.aktiv).isEmpty)
            #expect(p.ausblick(wahl.aktiv)?.ab == 101 + 3 * tag)
            let ansage = p.ansage(wahl.aktiv)
            #expect(ansage.contains("Musik") && !ansage.contains("Deutsch"))
            #expect(ansage.contains(p.leerhinweis(wahl.aktiv)) && ansage.contains("nichts fällig"))
        }
        let gemischt = plan(h, 100 + tag)
        #expect(gemischt.bereich(.deutsch).count == 1)
        #expect(gemischt.fachwahl(h.fächer, gewählt: nil).fächer == alle.fächer)
        let leer = plan(h, 99)
        let alt = leer.fachwahl(h.fächer, gewählt: .musik)
        #expect(alt.fächer.isEmpty && alt.aktiv == nil && alt.filterZeigen)
        #expect(leer.ausblick(alt.aktiv) == nil && !leer.ansage(alt.aktiv).contains("Musik"))
        let zurück = leer.fachwahl(h.fächer, gewählt: nil)
        #expect(!zurück.filterZeigen && zurück.aktiv == nil)
    }

    @Test func anstehendeKartenVerbergenDieAntwortUndWechselnDieRichtung() throws {
        let code = "FS1E.1.A.1.a"
        var h = Lernreise()
        try schritt(&h, .profil(.luzern, 3))
        try schritt(&h, .spracheV1(.luzern, 3, 1, .karte(code, .schreiben, .aufgedeckt)))
        try schritt(&h, .spracheV1(.luzern, 3, 2, .karte(code, .verstehen, .gleich)), 101)
        let vorher = plan(h, 100 + tag - 1)
        let eins = try #require(vorher.ausblick())
        #expect(eins.ab == 100 + tag && eins.fach == .englisch)
        #expect(eins.thema.contains("Bewegungsspiel") && eins.art.contains("Selbst schreiben"))
        #expect(!eins.bezeichnung.contains(code) && !eins.bezeichnung.contains("berühren"))
        #expect(!eins.bezeichnung.localizedStandardContains("touch"))
        #expect(vorher.ausblick(.franzoesisch) == nil)
        let jetzt = plan(h, eins.ab)
        let zwei = try #require(jetzt.ausblick(.englisch))
        #expect(jetzt.punkte.map(\.weg) == [.wort(code, .schreiben)])
        #expect(zwei.art.contains("Verstehen") && zwei.ab == 101 + 3 * tag)
        #expect(plan(h, zwei.ab).nächsterWechsel == nil)
        try schritt(&h, .profil(.luzern, 1), 102)
        #expect(plan(h, 102).ausblick() == nil)
    }

    @Test func offenesSatzpaarBietetKeinenTerminVorDemAbschluss() throws {
        let s = try #require(Lernstation.finden("FS1E.1.A.1.a"))
        var h = Lernreise()
        try schritt(&h, .profil(.luzern, 3))
        for i in 1...3 {
            var r = try #require(h.sprache.satzbeginn(s))
            let wert = r.abschliessen("", nachschauen: true)
            let zug = try #require(wert)
            let zeit = 100 + Int64(i)
            try schritt(&h, .spracheV1(.luzern, 3, i, zug), zeit)
            let p = plan(h, zeit)
            if i == 2 {
                let v = try #require(p.ausblick())
                #expect(v.ab == zeit + tag && v.art == "Sätze bauen")
                #expect(v.thema.contains("Bewegungsspiel") && !v.bezeichnung.contains(s.code))
            } else {
                #expect(p.punkte.first?.fortsetzen == true && p.ausblick() == nil)
                #expect(p.nächsterWechsel == nil)
            }
        }
    }

    @Test func offeneUndFaelligeTageszieleSindKeineVorschau() throws {
        for k in Reisekanton.allCases {
            for klasse in 1...6 {
                var h = Lernreise()
                if k != h.kanton || klasse != h.stufe { try schritt(&h, .profil(k, klasse)) }
                let w = try #require(Tagesweg.angebot(k, klasse: klasse).first)
                let id = h.tagesheft.nächstes(w, art: .einstieg)
                try schritt(&h, .tageszielV1(id, .beginnen))
                #expect(plan(h, 100).ausblick() == nil)
                try schritt(&h, .tageszielV1(id, .vergleichen))
                try schritt(&h, .tageszielV1(id, .einschätzen(.üben)))
                let vor = try #require(plan(h, 99 + tag).ausblick())
                #expect(vor.ab == tag + 100 && vor.thema == w.frage.titel)
                #expect(vor.fach == w.frage.fach && vor.art == "Tagesziel")
                #expect(plan(h, vor.ab).ausblick() == nil)
            }
        }
    }

    @Test func nurBelegteTermineAuchBeiFrueherStationUndEigenerWerkstatt() throws {
        var h = Lernreise()
        let code = "MA.1.A.4.a"
        try schritt(&h, .werkstattV1("nmg-1-fruchtteller-forschen-v1", .tag))
        for zeit: Int64 in [101, 102] {
            let id = h.stationen.nächste(.luzern, code)
            let aktionen: [Stationsjournal.Schritt] = [.öffnen, .zurFrage, .abgeben(.zahl(zeit == 101 ? .anderer : .passend))]
            for z in aktionen { try schritt(&h, .stationV1(id, z), zeit) }
        }
        let planVorher = plan(h, 99 + tag)
        #expect(planVorher.ausblick()?.art == "Meine Werkstätten")
        #expect(planVorher.ausblick(.nmg)?.ab == 100 + tag)
        #expect(planVorher.ausblick(.mathematik)?.ab == 101 + tag)
        #expect(plan(h, 100 + tag).nächsterWechsel == 101 + tag)
        #expect(plan(h, 101 + tag).ausblick() == nil)
        let rücksprung = plan(h, 90)
        #expect(rücksprung.zeitUnklar && rücksprung.nächsterWechsel == nil)
        for zeit: Int64 in [0, .min, .max, 253_402_300_800] {
            let p = plan(h, zeit)
            #expect(p.ausblick() == nil && p.nächsterWechsel == nil)
        }
    }

    @Test func dreiWegeEinerKarteSagenThemaUndArtOhneKennungAn() throws {
        var h = Lernreise()
        let code = "FS1E.1.A.1.a"
        let s = try #require(Lernstation.finden(code))
        try schritt(&h, .profil(.luzern, 3))
        try schritt(&h, .spracheV1(.luzern, 3, 1, .karte(code, .verstehen, .gleich)))
        try schritt(&h, .spracheV1(.luzern, 3, 2, .karte(code, .schreiben, .gleich)))
        var r = try #require(h.sprache.satzbeginn(s))
        let start = r.abschliessen("", nachschauen: true)
        let zug = try #require(start)
        try schritt(&h, .spracheV1(.luzern, 3, 3, zug))
        let punkte = plan(h, 3 * tag + 100).punkte
        #expect(punkte.count == 3 && Set(punkte.map(\.ansage)).count == 3)
        for p in punkte {
            #expect(p.titel == "Hören · Bewegungsspiel" && p.ansage.contains(p.art))
            #expect(!p.ansage.contains(code) && !p.ansage.localizedStandardContains("touch"))
            #expect(!p.ansage.localizedStandardContains("berühren") && p.id.contains(code))
        }
    }

    @Test func uhrPruefenUndFristNeuWaehlenGetrennt() throws {
        var h = Lernreise()
        let sport = "sport-1-praxisweg-v1"
        try schritt(&h, .werkstattV1(sport, .tag), 500_000)
        let alt = plan(h, 10_000)
        #expect(alt.werkstattUhr && alt.werkstattNeu == 0 && alt.zeitUnklar)
        #expect(alt.werkstattWeg?.contains("Uhr prüfen") == true && alt.werkstätten == 0)
        try schritt(&h, .werkstattzeitNeuV1, 10_000)
        let p = plan(h, 10_001)
        #expect(p.werkstattNeu == 1 && !p.werkstattUhr && !p.zeitUnklar)
        #expect(p.werkstattWeg?.contains("Termin neu wählen") == true)
        #expect(p.ansage().contains("neu wählen") && !p.ansage().contains("nichts fällig"))
        try schritt(&h, .werkstattV1(sport, .tag), 10_002)
        #expect(plan(h, 10_003).werkstattWeg == nil)
        #expect(plan(h, 10_002 + tag).werkstätten == 1)
    }

    @Test func gueltigeFristVorAltemDatum() throws {
        var h = Lernreise()
        let sport = "sport-1-praxisweg-v1", musik = "musik-1-praxisweg-v1"
        try schritt(&h, .werkstattV1(sport, .tag), 10)
        try schritt(&h, .profil(.bern, 2), 99_999)
        try schritt(&h, .profil(.luzern, 1), 100_000)
        try schritt(&h, .werkstattzeitNeuV1, 1_000)
        try schritt(&h, .werkstattV1(musik, .tag), 1_001)
        for jetzt: Int64 in [1_001, 87_401] {
            let liste = h.werkstattplan(jetzt: jetzt)
            #expect(liste.map(\.id) == [musik, sport])
            #expect(liste.map(\.uhrUnsicher) == [false, true])
        }
        let p = plan(h, 87_401)
        #expect(p.werkstätten == 1 && p.werkstattNeu == 1)
        #expect(p.werkstattWeg?.contains("1 zum Wiederholen") == true)
        #expect(p.werkstattWeg?.contains("Termin neu wählen") == true)
    }

    private let tag: Int64 = 86_400

    private func schritt(_ h: inout Lernreise, _ a: Lernreise.Aktion, _ t: Int64 = 100) throws {
        let ok = h.anwenden(a, zeit: t)
        try #require(ok, "\(a)")
    }

    private func plan(_ h: Lernreise, _ jetzt: Int64 = 1_000_000) -> Wiederblick {
        Wiederblick(h, jetzt: jetzt)
    }

    @Test func tageszielUnterscheidetFortsetzenVonFaelligkeit() throws {
        for k in Reisekanton.allCases {
            for klasse in 1...6 {
                var h = Lernreise()
                if h.kanton != k || klasse != h.stufe { try schritt(&h, .profil(k, klasse)) }
                let w = try #require(Tagesweg.angebot(k, klasse: klasse).first)
                let id = h.tagesheft.nächstes(w, art: .einstieg)
                try schritt(&h, .tageszielV1(id, .beginnen))
                let weiter = try #require(plan(h).punkte.first)
                #expect(weiter.weg == .tag(w.id) && weiter.fortsetzen)
                try schritt(&h, .tageszielV1(id, .vergleichen))
                try schritt(&h, .tageszielV1(id, .einschätzen(.üben)))
                #expect(plan(h, 100 + tag - 1).punkte.isEmpty)
                let wieder = try #require(plan(h, 100 + tag).punkte.first)
                #expect(wieder.weg == .tag(w.id) && !wieder.fortsetzen)
                #expect(!h.verfügbar(weiter, jetzt: 100 + tag))
                #expect(wieder.titel == w.frage.titel && wieder.fach == w.frage.fach)
            }
        }
    }

    @Test func fremderEinstiegSperrtNichtDieAndereAnwendung() throws {
        var h = Lernreise()
        let z = "ma-1-doppelt"
        let nr = h.zieljournal.nächste(z, .üben)
        try schritt(&h, .zielwegV1(nr, .beginnen))
        try schritt(&h, .zielwegV1(nr, .abgeben(.tastatur(.ziel))))
        try schritt(&h, .profil(.bern, 1))
        let start = h.zieljournal.nächste(z, .einstieg)
        try schritt(&h, .zielwegV1(start, .beginnen))
        try schritt(&h, .profil(.luzern, 1))
        let e = h.zieljournal.empfehlung(z, jetzt: 100 + tag, kanton: .luzern)
        #expect(e.fällig && e.teil == .anwenden)
        #expect(plan(h, 100 + tag).punkte.map(\.weg) == [.übungsweg(z)])
    }

    @Test func anwendungHatAuchOhneTagesblattEinenDirektenWeg() throws {
        var h = Lernreise()
        let w = try #require(Tagesweg.finden("ma-1-doppelt", ort: .luzern))
        let nr = h.freiheft.nächste(w.id, ort: .luzern)
        try schritt(&h, .freiversuchV1(nr, .beginnen))
        try schritt(&h, .freiversuchV1(nr, .vergleichen))
        let idee = try #require(h.tagesideen([w], jetzt: 1_000_000).first?.wiederaufnahme)
        let ab = try #require(idee.ab)
        let ziel = Wiederblick.Weg.anwendung(w.id, idee.teil)
        #expect(!plan(h, ab - 1).anwendungen.map(\.weg).contains(ziel))
        #expect(plan(h, ab).anwendungen.map(\.weg) == [ziel])
        #expect(plan(h, ab).punkte.map(\.weg) == [.kurz(w.id)])
        let p = try #require(plan(h, ab).anwendungen.first)
        #expect(!h.verfügbar(p, jetzt: ab - 1) && h.verfügbar(p, jetzt: ab))
        let neu = h.freiheft.nächste(w.id, ort: .luzern)
        try schritt(&h, .freiversuchV1(neu, .beginnen), ab)
        #expect(!h.verfügbar(p, jetzt: ab))
    }

    @Test func alleKlassenUndFaecherBeiderProfileMitEigenemLektionsziel() throws {
        var anzahl = 0
        for k in Reisekanton.allCases {
            for klasse in 1...6 {
                var h = Lernreise()
                if h.kanton != k || h.stufe != klasse { try schritt(&h, .profil(k, klasse)) }
                #expect(plan(h).punkte.isEmpty)
                for f in h.fächer {
                    let lektionen = Lernmaterial.fachthemen(fach: f, stufe: klasse, kanton: k)
                    let l = try #require(lektionen.first)
                    try schritt(&h, .lektionscheckV1(k, klasse, h.lektionen.revision, l.id, .schritt, 1))
                    anzahl += 1
                }
                let alt = h
                let vorher = plan(h, 100)
                #expect(vorher.punkte.isEmpty)
                #expect(!vorher.zeitUnklar)
                let p = plan(h)
                #expect(p.bereich(nil) == p.punkte)
                #expect(p.punkte.count == h.fächer.count)
                #expect(Set(p.punkte.map(\.id)).count == p.punkte.count)
                #expect(p.punkte.allSatisfy { $0.kanton == k && $0.klasse == klasse && !$0.fortsetzen })
                for f in Reisefach.allCases {
                    #expect(p.bereich(f).count == (h.fächer.contains(f) ? 1 : 0))
                }
                #expect(alt == h)
            }
        }
        #expect(anzahl == 120)
    }

    @Test func profilwechselUndRueckkehrMachenAlteTasteUnbrauchbar() throws {
        var h = Lernreise()
        try schritt(&h, .lektionscheckV1(.luzern, 1, 0, "ma-1-doppelt", .beispiel, 0))
        let alt = try #require(plan(h).punkte.first)
        #expect(h.verfügbar(alt, jetzt: 1_000_000))
        try schritt(&h, .profil(.bern, 1))
        #expect(plan(h).punkte.isEmpty)
        #expect(!h.verfügbar(alt, jetzt: 1_000_000))
        try schritt(&h, .profil(.luzern, 2))
        #expect(!h.verfügbar(alt, jetzt: 1_000_000))
        try schritt(&h, .profil(.luzern, 1))
        #expect(h.verfügbar(alt, jetzt: 1_000_000))
        try schritt(&h, .lektionscheckV1(.luzern, 1, 1, "ma-1-doppelt", .erklären, 0), 1_000_000)
        #expect(!h.verfügbar(alt, jetzt: 1_000_000))
        #expect(plan(h, 3_000_000).punkte.count == 1)
        #expect(!h.verfügbar(alt, jetzt: 3_000_000))
        let neu = try #require(plan(h, 3_000_000).punkte.first)
        #expect(neu.id == alt.id && h.verfügbar(neu, jetzt: 3_000_000))
    }

    @Test func forscherfallMitHilfeWirdNachEinemTagErreichbarUndStartetOhneLoesung() throws {
        var h = Lernreise()
        let f = try #require(Forscherfall.forschungsfall("spur-1-1-v1"))
        let id = h.forschen.einstieg(.luzern, f.id)
        let züge: [Forscherjournal.Zug] = [.aufdecken(nil), .hilfe(1), .vergleichen(f.passend, f.grund),
                                          .weiter, .übertragen(f.folgeindex)]
        for (i, z) in züge.enumerated() { try schritt(&h, .forschenV1(id, i + 1, z)) }
        #expect(plan(h, 99 + tag).punkte.isEmpty)
        let p = try #require(plan(h, 100 + tag).punkte.first)
        #expect(p.weg == .forschen(f.id))
        #expect(p.titel == f.titel && !p.art.contains(f.gruende[f.grund]))
        let neu = h.forschen.einstieg(.luzern, f.id)
        #expect(neu.nummer == 2)
        try schritt(&h, .forschenV1(neu, 1, .aufdecken(nil)), tag + 100)
        #expect(!h.verfügbar(p, jetzt: tag + 100))
        #expect(h.weiterlernen.first?.weg == .forschen(neu))
        #expect(h.forschen.blatt(neu)?.runde.erster == nil)
    }

    @Test func zweiWortrichtungenUndSatzBleibenDreiVerschiedeneWege() throws {
        var h = Lernreise()
        let c = "FS1E.1.A.1.a"
        let s = try #require(Lernstation.finden(c))
        try schritt(&h, .profil(.luzern, s.klasse))
        try schritt(&h, .spracheV1(.luzern, s.klasse, 1, .karte(c, .verstehen, .aufgedeckt)))
        try schritt(&h, .spracheV1(.luzern, s.klasse, 2, .karte(c, .schreiben, .gleich)))
        var r = try #require(h.sprache.satzbeginn(s))
        for i in r.teile.indices { r.wählen(i) }
        let a = r.abschliessen("", nachschauen: false)
        let zug = try #require(a)
        try schritt(&h, .spracheV1(.luzern, s.klasse, 3, zug))
        let offen = try #require(plan(h, 101).punkte.first)
        #expect(offen.fortsetzen && offen.weg == .satz(c))
        #expect(!offen.titel.contains("touch"))
        #expect(plan(h, 100 + tag).punkte.map(\.weg) == [.satz(c), .wort(c, .verstehen)])
        var z = try #require(h.sprache.satzbeginn(s))
        let text = z.vorlage
        let b = z.abschliessen(text, nachschauen: false)
        let fertig = try #require(b)
        try schritt(&h, .spracheV1(.luzern, s.klasse, 4, fertig), 101)
        let p = plan(h, 3 * tag + 101)
        #expect(!p.punkte.contains(offen))
        #expect(Set(p.punkte.map(\.weg)) == Set([.satz(c), .wort(c, .verstehen), .wort(c, .schreiben)]))
        #expect(Set(p.punkte.map(\.id)).count == 3)
        try schritt(&h, .profil(.bern, 6), 102)
        #expect(plan(h).punkte.isEmpty)
        try schritt(&h, .profil(.luzern, 6), 103)
        #expect(plan(h).punkte.count == 3)
    }

    @Test func einzelpostInAllen24ZugaengenOhneVorgetaeuschteErsteNachricht() throws {
        var anzahl = 0
        for ort in Reisekanton.allCases {
            for klasse in 3...6 {
                for fach in [Reisefach.englisch, .franzoesisch] {
                    guard let s = Sprachmittlung.angebot(fach, klasse: klasse, kanton: ort) else { continue }
                    for nr in [Int.min, -1, 2, Int.max] { #expect(Nachrichtenrunde(s, einzeln: nr) == nil) }
                    for nr in s.meldungen.indices {
                        var h = Lernreise()
                        try schritt(&h, .profil(ort, klasse))
                        var r = try #require(Nachrichtenrunde(s, einzeln: nr))
                        #expect(r.einzeln && r.nummer == nr && r.vorher == nil && r.erste == nil)
                        r.mitlesen()
                        let text = r.aktuell.beispiel
                        let erster = r.prüfen(text)
                        let v = try #require(erster)
                        #expect(v.stand == .passend && !v.nachBeispiel)
                        try schritt(&h, .spracheV1(ort, klasse, 1, .nachricht(s.id, nr, v)))
                        #expect(h.sprache.bestätigt(r, ab: 0, ort: ort, klasse: klasse))
                        #expect(h.sprache.nachrichtentermin(s.id, nummer: 1 - nr, ort: ort, jetzt: 100) == nil)
                        #expect(plan(h, 99 + 3 * tag).punkte.isEmpty)
                        let fällig = plan(h, 100 + 3 * tag)
                        #expect(fällig.punkte.map(\.weg) == [.nachricht(s.id, nr)])
                        let p = try #require(fällig.punkte.first)
                        #expect(p.fach == fach && !p.fortsetzen && !p.ansage.contains(text))
                        let weiter = r.weiter()
                        #expect(!weiter && r.nummer == nr)
                        r.zeigen()
                        r.wiederholen()
                        #expect(r.nummer == nr && r.erste == nil && r.vorher == nil && r.zugang == .ohneTon)
                        #expect(r.beispielVorherGeöffnet && !r.beispiel)
                        anzahl += 1
                    }
                }
            }
        }
        #expect(anzahl == 24)
    }

    @Test func postterminBleibtBeiFrueherUebungUndVerwirftDieAlteZeile() throws {
        let s = try #require(Sprachmittlung.angebot(.englisch, klasse: 6, kanton: .luzern))
        var h = Lernreise()
        try schritt(&h, .profil(.luzern, 6))
        func senden(_ nr: Int, _ t: Int64, hilfe: Bool = false, muster: Bool = false, offen: Bool = false) throws {
            var r = try #require(Nachrichtenrunde(s, einzeln: nr))
            r.mitlesen()
            if hilfe { r.helfen() }
            if muster { r.zeigen() }
            let text = offen ? "Mein eigener Entwurf" : r.aktuell.beispiel
            let wert = r.prüfen(text)
            let v = try #require(wert)
            let n = h.sprache.einträge.count + 1
            try schritt(&h, .spracheV1(.luzern, 6, n, .nachricht(s.id, nr, v)), t)
        }
        func termin(_ nr: Int, _ t: Int64) -> Sprachjournal.Termin? {
            h.sprache.nachrichtentermin(s.id, nummer: nr, ort: .luzern, jetzt: t)
        }
        try senden(0, 100)
        try senden(1, 100, muster: true)
        #expect(termin(0, 100)?.ab == 100 + 3 * tag)
        #expect(termin(1, 100)?.ab == 100 + tag)
        try senden(0, 110, hilfe: true)
        try senden(1, 120)
        #expect(termin(0, 120)?.anlass == .vorgezogen && termin(0, 120)?.ab == 110 + tag)
        #expect(termin(1, 120)?.anlass == .beibehalten && termin(1, 120)?.ab == 100 + tag)
        let p = try #require(plan(h, 100 + tag).punkte.first)
        #expect(p.weg == .nachricht(s.id, 1))
        #expect(Set(plan(h, 110 + tag).punkte.map(\.id)).count == 2)
        try senden(1, 110 + tag, offen: true)
        #expect(termin(1, 110 + tag)?.anlass == .wiederholt)
        #expect(termin(1, 110 + tag)?.ab == 110 + 2 * tag)
        #expect(!h.verfügbar(p, jetzt: 110 + 2 * tag))
        #expect(plan(h, 110 + tag).punkte.map(\.weg) == [.nachricht(s.id, 0)])
        #expect(!h.bericht().contains("Mein eigener Entwurf"))
        try senden(0, 110 + tag)
        #expect(termin(0, 110 + tag)?.ab == 110 + 4 * tag)
    }

    @Test func nachrichtenErkennenRuecksprungUndUngueltigeZeiten() throws {
        let s = try #require(Sprachmittlung.angebot(.franzoesisch, klasse: 6, kanton: .luzern))
        var r = try #require(Nachrichtenrunde(s))
        r.mitlesen()
        let wert = r.prüfen("Morgen")
        let v = try #require(wert)
        for zeit: Int64 in [0, 500, 253_402_300_799] {
            var h = Lernreise()
            try schritt(&h, .profil(.luzern, 6), zeit)
            try schritt(&h, .spracheV1(.luzern, 6, 1, .nachricht(s.id, 0, v)), zeit)
            if zeit == 500 {
                #expect(plan(h, 499).zeitUnklar)
                try schritt(&h, .profil(.luzern, 5), 400)
                try schritt(&h, .profil(.luzern, 6), 502)
            }
            let jetzt = max(zeit, 500_000)
            #expect(h.sprache.nachrichtentermin(s.id, nummer: 0, ort: .luzern, jetzt: jetzt) == nil)
            #expect(plan(h, jetzt).zeitUnklar && plan(h, jetzt).punkte.isEmpty)
        }
    }

    @Test func alle248WortkartenBeginnenMitDerRichtigenZweitenAufgabe() throws {
        var zahl = 0
        for s in Lernstation.wortschatz {
            let k = try #require(s.kanton)
            var h = Lernreise()
            try schritt(&h, .profil(k, s.klasse))
            var r = try #require(h.sprache.satzbeginn(s))
            let aktion = r.abschliessen("", nachschauen: true)
            let a = try #require(aktion)
            try schritt(&h, .spracheV1(k, s.klasse, 1, a))
            let p = try #require(plan(h).punkte.first)
            #expect(p.weg == .satz(s.code) && p.fortsetzen && p.fach == s.fach)
            #expect(h.sprache.satzbeginn(s)?.nummer == 2)
            #expect(h.weiterlernen.map(\.weg) == [.satz(s.code, 1)])
            var z = try #require(h.sprache.satzbeginn(s))
            let zug = z.abschliessen("", nachschauen: true)
            let fertig = try #require(zug)
            try schritt(&h, .spracheV1(k, s.klasse, 2, fertig))
            #expect(h.weiterlernen.isEmpty)
            zahl += 1
        }
        #expect(zahl == 248)
    }

    @Test func zweiAufgabenJePaarInBeidenFaechernUndAllenKlassen() throws {
        let schritte: [Paarjournal.Schritt] = [.beginnen, .versuch(.erklärt), .vergleichen, .einschätzen(.passend),
                                              .wechseln, .versuch(.erklärt), .vergleichen, .einschätzen(.passend), .abschliessen]
        for k in Reisekanton.allCases {
            for stufe in 1...6 {
                var h = Lernreise()
                if k != h.kanton || stufe != h.stufe { try schritt(&h, .profil(k, stufe)) }
                for fach in [Reisefach.mathematik, .deutsch] {
                    let liste = Lernstation.angebot(k, stufe, fach: fach)
                    let station = try #require(liste.first)
                    let c = station.code
                    var ablauf = schritte
                    if station.hörtext {
                        ablauf.insert(.hörtextAnfragen, at: 1)
                        let wechsel = try #require(ablauf.firstIndex(of: .wechseln))
                        ablauf.insert(.lesefassung, at: wechsel + 1)
                    }
                    for z in ablauf {
                        let j = fach == .deutsch ? h.deutschjournal : h.mathejournal
                        let id = j.nächste(k, c)
                        try schritt(&h, fach == .deutsch ? .deutschpaarV1(id, z) : .mathepaarV1(id, z))
                    }
                    #expect(plan(h, 100).bereich(fach).isEmpty)
                    #expect(plan(h).bereich(fach).map(\.weg) == [.paar(c)])
                }
                let p = try #require(plan(h).bereich(.deutsch).first)
                guard case .paar(let c) = p.weg else { Issue.record("Deutschpaar fehlt"); return }
                let id = h.deutschjournal.nächste(k, c)
                try schritt(&h, .deutschpaarV1(id, .beginnen), 1_000_000)
                #expect(!h.verfügbar(p, jetzt: 1_000_000))
                #expect(plan(h).bereich(.mathematik).count == 1)
            }
        }
    }

    @Test func frueheStationUndAbgelaufeneWerkstattMitUhrwechsel() throws {
        var h = Lernreise()
        let code = "MA.1.A.4.a"
        let werk = "nmg-1-fruchtteller-forschen-v1"
        try schritt(&h, .werkstattV1(werk, .tag))
        for zeit: Int64 in [100, 101] {
            let id = h.stationen.nächste(.luzern, code)
            let züge: [Stationsjournal.Schritt] = [.öffnen, .zurFrage, .abgeben(.zahl(zeit == 100 ? .anderer : .passend))]
            for z in züge { try schritt(&h, .stationV1(id, z), zeit) }
        }
        #expect(plan(h, 99 + tag).werkstätten == 0)
        #expect(plan(h, 99 + tag).punkte.isEmpty)
        let p = plan(h, 100 + tag)
        #expect(p.punkte.map(\.weg) == [.station(code)])
        #expect(p.werkstätten == 1)
        try schritt(&h, .profil(.bern, 1), 90)
        try schritt(&h, .profil(.luzern, 1), 95)
        #expect(plan(h, 95).zeitUnklar)
        #expect(plan(h, 95).werkstätten == 0)
        // Der eigene Termin gilt wieder, sobald die Gerätezeit aufgeholt hat.
        // Der Stationsabstand bleibt unklar.
        #expect(plan(h).zeitUnklar)
        #expect(plan(h).punkte.isEmpty)
        #expect(plan(h).werkstätten == 1)
        try schritt(&h, .werkstattzeitNeuV1, 96)
        #expect(plan(h).werkstätten == 0)
        #expect(plan(h).zeitUnklar)
        try schritt(&h, .werkstattV1(werk, .tag), 97)
        #expect(plan(h, tag + 96).werkstätten == 0)
        #expect(plan(h, tag + 97).werkstätten == 1)
    }

    @Test func keineFristBeiUeberlaufOderUnklaremZeitpunkt() throws {
        for zeit: Int64 in [0, 253_402_300_799] {
            var h = Lernreise()
            try schritt(&h, .lektionscheckV1(.luzern, 1, 0, "ma-1-doppelt", .schritt, 1), zeit)
            for jetzt: Int64 in [0, 1_000_000, 253_402_300_799, .max] {
                let v = plan(h, jetzt)
                #expect(v.zeitUnklar && v.punkte.isEmpty)
            }
        }
    }

    @Test func kurzaufgabeNurNachAbschlussOhneAntwortImTitel() throws {
        var h = Lernreise()
        let z = "mathematik-1-paare-zusatz"
        let frage = try #require(Freifrage.finden(z))
        let nr = h.freiheft.nächste(z, ort: .luzern)
        try schritt(&h, .freiversuchV1(nr, .beginnen))
        #expect(plan(h).punkte.isEmpty)
        guard case .erkannt(let b) = frage.prüfen("0001") else { Issue.record("Vergleich fehlt"); return }
        try schritt(&h, .freiversuchV1(nr, .abgeben(b)), 200)
        #expect(plan(h, 199 + tag).punkte.isEmpty)
        let p = try #require(plan(h, 200 + tag).punkte.first)
        #expect(p.weg == .kurz(z))
        #expect(p.titel == frage.titel && !p.titel.contains("0001"))
        let neu = h.freiheft.nächste(z, ort: .luzern)
        try schritt(&h, .freiversuchV1(neu, .beginnen), 200 + tag)
        #expect(plan(h).punkte.isEmpty)
    }

    @Test func spielkarteStartetEchteWiederholungUndKeineZweiteWaerendDerPause() throws {
        var h = Lernreise()
        try schritt(&h, .fachrunde(.deutsch))
        while let karte = h.runde?.karte {
            try schritt(&h, .wählen(karte.richtig))
            try schritt(&h, .prüfen)
            try schritt(&h, .weiter)
        }
        try schritt(&h, .beenden)
        let p = try #require(plan(h).punkte.first)
        guard case .karte(let id) = p.weg else { Issue.record("Karte fehlt"); return }
        try schritt(&h, .kompass(id), 1_000_000)
        #expect(h.runde?.wiederholung == true)
        #expect(plan(h).punkte.isEmpty)
        try schritt(&h, .beenden, 1_000_000)
        #expect(plan(h).kartenpause)
        #expect(!h.verfügbar(p, jetzt: 1_000_000))
        #expect(h.pause(fach: nil) != nil)
    }

    @Test func ersteVorschlaegeWechselnDasFachUndZeigenKeineDoppeltenZeilen() throws {
        var h = Lernreise()
        for fach in [Reisefach.deutsch, .mathematik, .bne] {
            let themen = Lernmaterial.fachthemen(fach: fach, stufe: 1, kanton: .luzern)
            for l in themen.prefix(2) {
                for _ in 1...2 {
                    try schritt(&h, .lektionscheckV1(.luzern, 1, h.lektionen.revision, l.id, .schritt, 0))
                }
            }
        }
        let p = plan(h)
        #expect(p.punkte.count == 6)
        #expect(Set(p.punkte.prefix(3).map(\.fach)).count == 3)
        #expect(Set(p.punkte.map(\.id)).count == 6)
        #expect(plan(h) == p)
    }

    @Test func nachNeustartGleicheAuswahlOhneNeueSchreibvorgaenge() throws {
        let basis = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        defer { try? FileManager.default.removeItem(at: basis) }
        let speicher = try Reisespeicher(basis: basis, profileID: "hase") { $0.base64EncodedString() }
        var h = Lernreise()
        try schritt(&h, .lektionscheckV1(.luzern, 1, 0, "ma-1-doppelt", .beispiel, 0))
        try speicher.speichern(h, nach: Lernreise())
        let url = basis.appendingPathComponent("Lernreise/hase.json")
        let daten = try Data(contentsOf: url)
        let kopie = try speicher.laden()
        let vorher = plan(h)
        #expect(!vorher.punkte.isEmpty && vorher == plan(kopie))
        #expect(try Data(contentsOf: url) == daten)
        let leer = Lernreise()
        #expect(plan(leer).punkte.isEmpty)
    }

    @Test func neuesBlattDesselbenZielsMachtAltenVerweisUngueltig() throws {
        var h = Lernreise()
        let w = try #require(Tagesweg.finden("ma-1-doppelt", ort: .luzern))
        let id = h.tagesheft.nächstes(w, art: .einstieg)
        try schritt(&h, .tageszielV1(id, .beginnen))
        let alt = try #require(plan(h, 100).punkte.first)
        try schritt(&h, .tageszielV1(id, .ablegen))
        let neu = h.tagesheft.nächstes(w, art: .einstieg)
        try schritt(&h, .tageszielV1(neu, .beginnen))
        let jetzt = try #require(plan(h, 100).punkte.first)
        #expect(alt.id == jetzt.id && alt != jetzt)
        #expect(!h.verfügbar(alt, jetzt: 100))
        #expect(h.verfügbar(jetzt, jetzt: 100))
    }

    @Test func zweiSeitenDesselbenFachsSindAuchImTonUnterscheidbar() throws {
        for k in Reisekanton.allCases {
            var h = Lernreise()
            if h.kanton != k { try schritt(&h, .profil(k, 1)) }
            for id in ["ma-1-doppelt", "ma-1-summe"] {
                try schritt(&h, .lektionscheckV1(k, 1, h.lektionen.revision, id, .schritt, 0))
            }
            let alt = h
            let p = plan(h, tag + 100)
            #expect(p.punkte.count == 2 && Set(p.punkte.map(\.ansage)).count == 2)
            for punkt in p.punkte {
                #expect(punkt.ansage.contains(punkt.titel) && punkt.ansage.contains(punkt.fach.titel))
                #expect(punkt.aktion == "Wiederholen" && punkt.ansage.contains("Lektionscheck"))
            }
            #expect(p.ansage(.mathematik).contains("Wiederholen: 2"))
            #expect(p.ansage(.deutsch).contains("nichts fällig"))
            #expect(alt == h)
        }
    }

    @Test func hoerenVorUndNachDerFristBleibtOhneEintrag() throws {
        var h = Lernreise()
        try schritt(&h, .lektionscheckV1(.luzern, 1, 0, "ma-1-doppelt", .schritt, 1))
        let alt = h
        for t in [tag + 99, tag + 100] {
            let e = try #require(h.lektionen.plan(.luzern, 1, jetzt: t).first)
            let a = e.ansage
            #expect(a.contains(e.eintrag.angabe.text) && a.contains(e.eintrag.lektion.titel))
            #expect(a.contains("Mitmachen") && a.contains(e.text))
            #expect(a.contains("jetzt dran") == (t >= tag + 100))
            let weg = try #require(Lektionsweg(eintrag: e.eintrag, heft: h.lektionen))
            #expect(weg.ansage.contains(e.eintrag.lektion.titel))
            #expect(weg.ansage.contains(e.eintrag.lektion.fach.titel))
            #expect(plan(h, t).ansage().contains("nichts fällig") == (t < tag + 100))
        }
        #expect(alt == h)
    }

    @Test func keineEntwarnungBeiUnsichererUhr() throws {
        var h = Lernreise()
        try schritt(&h, .lektionscheckV1(.luzern, 1, 0, "ma-1-summe", .beispiel, 0))
        let e = try #require(h.lektionen.plan(.luzern, 1, jetzt: 99).first)
        #expect(e.ansage.contains("Zeitpunkt unklar") && !e.ansage.contains("jetzt dran"))
        let text = plan(h, 99).ansage()
        #expect(text.contains("Uhrzeit unklar") && !text.contains("nichts fällig"))
    }

    @Test func tagesaufgabeNenntWeiterUndDanachWiederholen() throws {
        var h = Lernreise()
        let w = try #require(Tagesweg.angebot(.luzern, klasse: 1).first)
        let id = h.tagesheft.nächstes(w, art: .einstieg)
        try schritt(&h, .tageszielV1(id, .beginnen))
        let a = try #require(plan(h).punkte.first)
        #expect(a.aktion == "Weiter" && a.ansage.hasPrefix("Weiter."))
        #expect(plan(h).ansage().contains("Weitermachen: 1"))
        try schritt(&h, .tageszielV1(id, .vergleichen))
        try schritt(&h, .tageszielV1(id, .einschätzen(.üben)))
        let b = try #require(plan(h, tag + 100).punkte.first)
        #expect(b.aktion == "Wiederholen" && b.ansage != a.ansage)
    }

    @Test func anwendungBleibtAuchInDerAnsageEinAndererWeg() throws {
        var h = Lernreise()
        let w = try #require(Tagesweg.finden("ma-1-doppelt", ort: .luzern))
        let nr = h.freiheft.nächste(w.id, ort: .luzern)
        try schritt(&h, .freiversuchV1(nr, .beginnen))
        try schritt(&h, .freiversuchV1(nr, .vergleichen))
        let idee = try #require(h.tagesideen([w], jetzt: 1_000_000).first?.wiederaufnahme)
        let t = try #require(idee.ab)
        let p = plan(h, t)
        let z = try #require(p.anwendungen.first)
        #expect(z.aktion == "Anwenden" && z.ansage.contains(z.titel))
        #expect(p.ansage(.mathematik).contains("ausprobieren: 1"))
        #expect(!p.ansage(.deutsch).contains("ausprobieren: 1"))
    }

    private func pausierteRunde(_ start: Lernreise.Aktion, mitTipp: Bool) throws -> Lernreise {
        var h = Lernreise()
        try schritt(&h, start)
        while let k = h.runde?.karte {
            if mitTipp { try schritt(&h, .tipp) }
            try schritt(&h, .wählen(k.richtig))
            try schritt(&h, .prüfen)
            try schritt(&h, .weiter)
        }
        try schritt(&h, .beenden)
        try schritt(&h, start, 100 + tag)
        try schritt(&h, .tipp, 100 + tag)
        try schritt(&h, .beenden, 100 + tag)
        return h
    }

    @Test func offeneKarteBleibtBeimTippUndDieAnderenBleibenErreichbar() throws {
        for start in [Lernreise.Aktion.fachrunde(.deutsch), .zusatzrunde(.musik)] {
            var h = try pausierteRunde(start, mitTipp: false)
            let pause = try #require(h.pausen.last)
            let k = try #require(pause.karte)
            let jetzt = 100 + tag
            let vor = h
            let abgelehnt = h.anwenden(.kompass(k.id), zeit: 0)
            #expect(!abgelehnt && h == vor)
            #expect(h.pausierteSpielkarten == Set([k.id]))
            let p = plan(h, jetzt)
            #expect(!p.punkte.contains { $0.weg == .karte(k.id) })
            let andere = try #require(p.punkte.first { if case .karte = $0.weg { return true }; return false })
            guard case .karte(let id) = andere.weg else { Issue.record("Andere Karte fehlt"); return }
            #expect(id != k.id && h.verfügbar(andere, jetzt: jetzt))
            var nochmal = h
            try schritt(&nochmal, .kompass(id), jetzt)
            #expect(nochmal.runde?.karte?.id == id && nochmal.pausen == h.pausen)
            try schritt(&h, .profil(.bern, 1), jetzt)
            #expect(h.pausierteSpielkarten.isEmpty)
            try schritt(&h, .profil(.luzern, 1), jetzt)
            try schritt(&h, .fortsetzen(pause.nummer), jetzt)
            #expect(h.runde?.karte == k && h.runde?.tipp == true)
            try schritt(&h, .wählen(k.richtig), jetzt)
            try schritt(&h, .prüfen, jetzt)
            #expect(h.verlauf.last?.mitTipp == true)
        }
    }

    @Test func merklisteUeberspringtNurDieOffeneKarteBeimNeuenStartUndNachDemLaden() throws {
        let h = try pausierteRunde(.fachrunde(.deutsch), mitTipp: true)
        let k = try #require(h.pausen.last?.karte)
        let erwartet = h.verlauf.map(\.karte.id).filter { $0 != k.id }
        #expect(erwartet.count == 2 && h.fachmerkliste.map(\.id) == erwartet)
        let basis = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: basis) }
        let speicher = try Reisespeicher(basis: basis, profileID: "hase") { $0.base64EncodedString() }
        var heft = Lernreise()
        for s in h.schritte {
            let vorher = heft
            try schritt(&heft, s.aktion, s.zeit)
            try speicher.speichern(heft, nach: vorher)
        }
        #expect(heft == h)
        try schritt(&heft, .fachwiederholenV2, 100 + tag)
        try speicher.speichern(heft, nach: h)
        let geladen = try speicher.laden()
        #expect(geladen == heft && geladen.runde?.karten.map(\.id) == erwartet)
        #expect(geladen.pausen == h.pausen && geladen.pausen.first?.tipp == true)
    }

    @Test func alteDoppelstartsBleibenLesbarOhneSieNeuAnzubieten() throws {
        let h = try pausierteRunde(.fachrunde(.deutsch), mitTipp: true)
        let k = try #require(h.pausen.last?.karte)
        for a in [Lernreise.Aktion.kompass(k.id), .fachwiederholen, .wiederholen] {
            var neu = h
            let erlaubt = neu.anwenden(a, zeit: 100 + tag)
            #expect(!erlaubt && neu == h)
            let falsch = Lernreise.Schritt(aktion: a, zeit: 100 + tag, karte: k.id)
            let abnahme = neu.wiedergeben(falsch)
            #expect(!abnahme && neu == h)
            let früher = Lernreise.Schritt(aktion: a, zeit: 100 + tag, karte: nil)
            let gelesen = neu.wiedergeben(früher)
            #expect(gelesen && neu.schritte.last == früher)
            let r = try #require(neu.runde)
            #expect(r.wiederholung && r.karten.contains { $0.id == k.id })
            #expect(neu.pausen == h.pausen && neu.verlauf == h.verlauf)
        }
    }

    private func gespielt(_ start: Lernreise.Aktion, tipp: Int? = nil, alle: Bool = false) throws -> Lernreise {
        var h = Lernreise()
        try schritt(&h, start)
        while let k = h.runde?.karte {
            if alle || h.runde?.index == tipp { try schritt(&h, .tipp) }
            try schritt(&h, .wählen(k.richtig))
            try schritt(&h, .prüfen)
            try schritt(&h, .weiter)
        }
        try schritt(&h, .beenden)
        return h
    }

    private func geladenesSpiel(_ h: Lernreise) throws -> Lernreise {
        let basis = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: basis) }
        let speicher = try Reisespeicher(basis: basis, profileID: "hase") { $0.base64EncodedString() }
        var kopie = Lernreise()
        for s in h.schritte {
            let vor = kopie
            let akzeptiert = kopie.wiedergeben(s)
            try #require(akzeptiert)
            try speicher.speichern(kopie, nach: vor)
        }
        let geladen = try speicher.laden()
        #expect(geladen == h)
        return geladen
    }

    @Test func fachstartSetztOffeneWiederholungBeiGleicherErsterKarteFort() throws {
        for extra in [false, true] {
            let fach: Reisefach = extra ? .musik : .deutsch
            let start: Lernreise.Aktion = extra ? .zusatzrunde(fach) : .fachrunde(fach)
            // Deutsch beginnt nach zwei Runden bei Karte 3. Musik behält die Reihenfolge.
            let index = extra ? 0 : 2
            for kompass in [false, true] {
                var h = try gespielt(start, tipp: index)
                try #require(h.verlauf.count == 3)
                let k = h.verlauf[index].karte
                try schritt(&h, kompass ? .kompass(k.id) : .fachwiederholenV2, 120)
                try schritt(&h, .tipp, 122)
                try schritt(&h, .wählen(1), 124)
                let offen = try #require(h.runde)
                try schritt(&h, .beenden, 130)
                #expect(h.passendePause(fach: fach, vertiefung: extra) == offen)
                #expect(h.passendePause(fach: fach, vertiefung: !extra) == nil)
                let vor = h
                let neu = h.anwenden(start, zeit: 0)
                #expect(!neu && h == vor)
                var dort = h
                try schritt(&dort, .profil(.bern, 1), 140)
                #expect(dort.passendePause(fach: fach, vertiefung: extra) == nil)
                try schritt(&dort, start, 145)
                #expect(dort.runde?.karte?.id == k.id && dort.runde?.tipp == false)
                try schritt(&h, .fortsetzen(offen.nummer), 160)
                #expect(h.kanton == .luzern && h.runde == offen)
                try schritt(&h, .prüfen, 162)
                #expect(h.verlauf.last?.mitTipp == true && h.verlauf.last?.wahl == 1)
                #expect(h.verlauf.last?.anzeigeSchritt == offen.anzeigeSchritt)
                try schritt(&h, .beenden, 165)
                #expect(h.passendePause(fach: fach, vertiefung: extra) == nil)
                try schritt(&h, start, 170)
                #expect(h.runde?.karte?.id == k.id && h.runde?.abgabe == nil)
            }
        }
    }

    private func vorWechsel(_ start: Lernreise.Aktion) throws -> Lernreise {
        var h = try pausierteRunde(start, mitTipp: false)
        let r = try #require(h.pausen.first)
        let jetzt = 100 + tag
        try schritt(&h, .kompass(r.karten[1].id), jetzt)
        try schritt(&h, .tipp, jetzt)
        try schritt(&h, .wählen(2), jetzt)
        try schritt(&h, .beenden, jetzt)
        try schritt(&h, .fortsetzen(r.nummer), jetzt)
        try schritt(&h, .wählen(0), jetzt)
        #expect(h.pauseVorNächsterKarte == nil)
        let nummer = h.rundenZahl
        let zuFrüh = h.anwenden(.pausenwechselV1(von: r.nummer, zu: nummer), zeit: jetzt)
        #expect(!zuFrüh)
        try schritt(&h, .prüfen, jetzt)
        return h
    }

    @Test func weiterUndFortsetzenBewahrenBeideRundenUndDieErsteAnzeige() throws {
        for start in [Lernreise.Aktion.fachrunde(.deutsch), .zusatzrunde(.musik)] {
            var h = try vorWechsel(start)
            let alt = try #require(h.runde)
            let offen = try #require(h.pausen.first)
            #expect(h.pauseVorNächsterKarte == offen)
            let wechsel = Lernreise.Aktion.pausenwechselV1(von: alt.nummer, zu: offen.nummer)
            for a in [Lernreise.Aktion.weiter, .fortsetzen(offen.nummer),
                      .pausenwechselV1(von: 0, zu: offen.nummer), .pausenwechselV1(von: alt.nummer, zu: 0)] {
                let vor = h
                let erlaubt = h.anwenden(a, zeit: 0)
                #expect(!erlaubt && h == vor)
            }
            let jetzt = 200 + tag
            try schritt(&h, .beenden, jetzt)
            try schritt(&h, .profil(.bern, 2), jetzt)
            try schritt(&h, .fortsetzen(alt.nummer), jetzt)
            #expect(h.kanton == .luzern && h.stufe == 1 && h.pauseVorNächsterKarte == offen)
            let vor = h
            try schritt(&h, wechsel, jetzt)
            #expect(h.runde == offen && h.pausen == [alt] && h.verlauf == vor.verlauf)
            #expect(h.schritte.count == vor.schritte.count + 1 && h.rundenZahl == vor.rundenZahl)
            let wiederholt = h.anwenden(wechsel, zeit: jetzt)
            #expect(!wiederholt)
            h = try geladenesSpiel(h)
            try schritt(&h, .prüfen, jetzt)
            #expect(h.verlauf.last?.anzeigeSchritt == offen.anzeigeSchritt)
            #expect(h.verlauf.last?.mitTipp == true && h.verlauf.last?.wahl == 2)
            try schritt(&h, .weiter, jetzt)
            try schritt(&h, .beenden, jetzt)
            #expect(h.weiterlernen.map(\.weg) == [.runde(alt.nummer)])
            #expect(h.weiterlernen.first?.hinweis.contains("geprüft") == true)
            try schritt(&h, .fortsetzen(alt.nummer), jetzt)
            #expect(h.runde == alt && h.pauseVorNächsterKarte == nil)
            try schritt(&h, .weiter, jetzt)
            #expect(h.runde?.index == 1 && h.pausen.isEmpty && h.verlauf.count == vor.verlauf.count + 1)
        }
    }

    @Test func wiederholungTrifftBeimWeiterblaetternAufPausierteFachkarte() throws {
        var h = try gespielt(.fachrunde(.deutsch), alle: true)
        try schritt(&h, .fachwiederholenV2)
        let wieder = try #require(h.runde)
        try #require(wieder.karten.count == 3)
        try schritt(&h, .tipp)
        try schritt(&h, .beenden)
        // In der Wiederholung liegt Karte 1 offen. Die Fachrunde darf bei Karte 3 beginnen.
        #expect(h.passendePause(fach: .deutsch) == nil)
        try schritt(&h, .fachrunde(.deutsch))
        try schritt(&h, .tipp)
        try schritt(&h, .wählen(1))
        try schritt(&h, .beenden)
        let fach = try #require(h.pausen.last)
        #expect(fach.karte?.id == wieder.karten[2].id)
        try schritt(&h, .fortsetzen(wieder.nummer))
        try schritt(&h, .wählen(0))
        try schritt(&h, .prüfen)
        #expect(h.pauseVorNächsterKarte == nil)
        try schritt(&h, .weiter)
        try schritt(&h, .wählen(0))
        try schritt(&h, .prüfen)
        #expect(h.pauseVorNächsterKarte == fach)
        let vor = h
        let erlaubt = h.anwenden(.weiter, zeit: 0)
        #expect(!erlaubt && vor == h)
        try schritt(&h, .pausenwechselV1(von: wieder.nummer, zu: fach.nummer))
        #expect(h.runde == fach && h.pausen.first == vor.runde)
        #expect(h.runde?.tipp == true && h.runde?.wahl == 1)
        try schritt(&h, .beenden)
        h = try geladenesSpiel(h)
        #expect(h.weiterlernen.map(\.weg) == [.runde(fach.nummer), .runde(wieder.nummer)])
    }

    @Test func historischeDoppelstartsUndWeiterBleibenImSpeicherLesbar() throws {
        for start in [Lernreise.Aktion.zusatzrunde(.musik), .fachrunde(.deutsch)] {
            var h = try gespielt(start)
            try #require(h.verlauf.count == 3)
            let id = h.verlauf[start == .fachrunde(.deutsch) ? 2 : 0].karte.id
            try schritt(&h, .kompass(id))
            try schritt(&h, .tipp)
            try schritt(&h, .beenden)
            let offen = try #require(h.pausen.first)
            let alt = h.wiedergeben(.init(aktion: start, zeit: 120, karte: nil))
            try #require(alt)
            let zweit = try #require(h.runde)
            #expect(zweit.karte?.id == id && !zweit.tipp)
            try schritt(&h, .beenden, 121)
            h = try geladenesSpiel(h)
            #expect(h.pausen == [offen, zweit])
            for r in [offen, zweit] {
                var kopie = h
                try schritt(&kopie, .fortsetzen(r.nummer), 123)
                #expect(kopie.runde == r && kopie.pausen.count == 1)
                #expect(kopie.pausen.first?.nummer != r.nummer)
            }
        }
        var w = try vorWechsel(.zusatzrunde(.musik))
        let b = try #require(w.pauseVorNächsterKarte)
        let vor = w
        let falsch = w.wiedergeben(.init(aktion: .weiter, zeit: 130 + tag, karte: b.karte?.id))
        #expect(!falsch && w == vor)
        let früher = w.wiedergeben(.init(aktion: .weiter, zeit: 130 + tag, karte: vor.runde?.karte?.id))
        try #require(früher)
        w = try geladenesSpiel(w)
        #expect(w.runde?.karte?.id == b.karte?.id && w.runde?.tipp == false && w.pausen == [b])
    }

    private func modulwahl(_ h: inout Lernreise, tipp: Bool, passend: Bool, zeit: Int64 = 100) throws {
        let k = try #require(h.runde?.karte)
        if tipp { try schritt(&h, .tipp, zeit) }
        try schritt(&h, .wählen(passend ? k.richtig : (k.richtig + 1) % k.antworten.count), zeit)
        try schritt(&h, .prüfen, zeit)
        try schritt(&h, .weiter, zeit)
    }

    private func öffnenImWiederblick(_ h: inout Lernreise, _ p: Wiederblick.Punkt, _ zeit: Int64) throws {
        let aktion = try #require(h.modulaktion(p, jetzt: zeit))
        try schritt(&h, aktion, zeit)
    }

    @Test func nachKartentippBleibtDieAndereFrageInAllenFaechernErreichbar() throws {
        var wege = 0, abschnitte = 0
        var gesehen = Set<Reisefach>()
        for k in Reisekanton.allCases {
            for klasse in 1...6 {
                var profil = Lernreise()
                if k != profil.kanton || klasse != profil.stufe { try schritt(&profil, .profil(k, klasse)) }
                for fach in profil.fächer {
                    var h = profil
                    let pfad = try #require(Lernpfad(fach: fach, stufe: klasse, kanton: k))
                    let ids = pfad.abschnitte.map { "modul-v1-A-" + $0.id }
                    try schritt(&h, .modultestV1(fach, ids))
                    for _ in ids { try modulwahl(&h, tipp: true, passend: true) }
                    let angebote = h.modulangebote
                    try #require(angebote.count == ids.count)
                    try schritt(&h, .beenden)
                    let vorher = h
                    let p = plan(h, 101)
                    #expect(p.ausblick(fach) == nil && p.bereich(fach).isEmpty)
                    #expect(p.fachwahl(h.fächer, gewählt: fach).aktiv == fach)
                    #expect(p.anwendungen.count == ids.count)
                    #expect(p.ansage(fach).contains("Mit einer anderen Aufgabe ausprobieren"))
                    for angebot in angebote {
                        guard case .modulwechselV1(_, let alt, let neu) = angebot.aktion else {
                            Issue.record("Der direkte Modulwechsel fehlt.")
                            continue
                        }
                        let punkt = try #require(p.anwendungen.first { $0.weg == .modul(neu) })
                        let frage = try #require(Modulfrage.finden(neu))
                        #expect(alt != neu && frage.abschnitt == angebot.id && frage.variante == "B")
                        #expect(punkt.fach == fach && punkt.aktion == "Ausprobieren" && !punkt.fortsetzen)
                        #expect(punkt.art.contains("Der Tipp war offen") && punkt.art.contains("Neue Modulfrage"))
                        #expect(!punkt.ansage.contains(frage.karte.frage) && !punkt.ansage.contains(neu))
                        #expect(punkt.ansage.contains("selbst. Tippe auf das Thema"))
                        let start = try #require(h.modulaktion(punkt, jetzt: 101))
                        var probe = h
                        try schritt(&probe, start, 101)
                        let r = try #require(probe.runde)
                        #expect(r.karten.count == 1 && r.karte?.id == neu)
                        #expect(r.wahl == nil && r.abgabe == nil && !r.tipp && !r.ton)
                        #expect(probe.verlauf == vorher.verlauf)
                        abschnitte += 1
                    }
                    #expect(h == vorher)
                    gesehen.insert(fach)
                    wege += 1
                }
            }
        }
        #expect(wege == 120 && abschnitte == 285 && gesehen == Set(Reisefach.allCases))
    }

    @Test func vonDerFehlwahlUeberAndereFragenZumEchtenTermin() throws {
        var h = Lernreise()
        let a = "modul-v1-A-ma-1-doppelt"
        try schritt(&h, .modultestV1(.mathematik, [a]))
        try modulwahl(&h, tipp: false, passend: false)
        try schritt(&h, .beenden)
        let b = try #require(plan(h, 100).anwendungen.first)
        #expect(b.weg == .modul("modul-v1-B-ma-1-doppelt"))
        #expect(b.art.contains("passte noch nicht") && !b.art.contains("Tipp"))
        #expect(b.ansage.contains("herausfinden? Tippe auf das Thema"))
        h = try geladenesSpiel(h)
        #expect(plan(h, 100 + tag).anwendungen == [b])
        #expect(plan(h, 100 + tag).punkte.isEmpty)
        #expect(h.modulaktion(b, jetzt: 0) == nil)
        try öffnenImWiederblick(&h, b, 101)
        try modulwahl(&h, tipp: true, passend: false, zeit: 101)
        try schritt(&h, .beenden, 101)
        let c = try #require(plan(h, 101).anwendungen.first)
        #expect(c.weg == .modul("modul-v1-C-ma-1-doppelt"))
        #expect(c.art.contains("passte noch nicht") && c.art.contains("Tipp war offen"))
        #expect(h.modulaktion(b, jetzt: 101) == nil)
        try öffnenImWiederblick(&h, c, 102)
        try modulwahl(&h, tipp: true, passend: true, zeit: 102)
        try schritt(&h, .beenden, 102)
        let bekannt = try #require(plan(h, 102).anwendungen.first)
        #expect(bekannt.weg == .modul(a) && bekannt.art.contains("Bekannte Modulfrage"))
        try öffnenImWiederblick(&h, bekannt, 103)
        try modulwahl(&h, tipp: false, passend: false, zeit: 103)
        try schritt(&h, .beenden, 103)
        let neu = try #require(plan(h, 103).anwendungen.first)
        #expect(neu.id == b.id && neu != b && h.modulaktion(b, jetzt: 103) == nil)
        try öffnenImWiederblick(&h, neu, 104)
        try modulwahl(&h, tipp: false, passend: true, zeit: 104)
        try schritt(&h, .beenden, 104)
        let warten = plan(h, 104)
        #expect(warten.anwendungen.isEmpty && warten.punkte.isEmpty)
        #expect(warten.ausblick(.mathematik)?.ab == 104 + tag)
        let fällig = plan(h, 104 + tag)
        #expect(fällig.anwendungen.isEmpty && fällig.punkte.count == 1)
        #expect(fällig.punkte.first?.weg == c.weg && fällig.punkte.first?.aktion == "Wiederholen")
        #expect(h.modulaktion(c, jetzt: 104 + tag) == nil)
    }

    @Test func freiwilligeModulfrageVerdraengtWederTerminNochPause() throws {
        var h = Lernreise()
        try schritt(&h, .lektionscheckV1(.luzern, 1, 0, "deutsch-1-reim-v1", .schritt, 0))
        let termin = 100 + tag
        let vorher = plan(h, termin).punkte
        try #require(vorher.count == 1)
        try schritt(&h, .modultestV1(.mathematik, ["modul-v1-A-ma-1-doppelt"]))
        try modulwahl(&h, tipp: true, passend: true)
        try schritt(&h, .beenden)
        let p = plan(h, termin)
        let freiwillig = try #require(p.anwendungen.first)
        #expect(p.punkte == vorher && p.bereich(.deutsch) == vorher)
        #expect(!p.ansage(.deutsch).contains("andere Aufgabe"))
        #expect(!p.ansage(.mathematik).contains("Zum Wiederholen"))
        for wechsel in [Lernreise.Aktion.profil(.bern, 1), .profil(.luzern, 2)] {
            var anders = h
            try schritt(&anders, wechsel)
            #expect(anders.modulaktion(freiwillig, jetzt: termin) == nil)
            #expect(plan(anders, termin).anwendungen.isEmpty)
        }
        try öffnenImWiederblick(&h, freiwillig, termin)
        try schritt(&h, .wählen(1), termin)
        try schritt(&h, .beenden, termin)
        let pause = plan(h, termin)
        #expect(pause.anwendungen.isEmpty && pause.bereich(.deutsch) == vorher)
        #expect(h.modulaktion(freiwillig, jetzt: termin) == nil)
        let weiter = try #require(pause.bereich(.mathematik).first)
        #expect(weiter.fortsetzen)
        try öffnenImWiederblick(&h, weiter, termin)
        #expect(h.runde?.wahl == 1)
        try schritt(&h, .modulAuslassenV1, termin)
        try schritt(&h, .beenden, termin)
        let ende = plan(h, termin)
        #expect(ende.anwendungen.isEmpty && ende.punkte == vorher && h.verlauf.count == 1)
    }
}
