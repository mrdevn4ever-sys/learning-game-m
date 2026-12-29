import Foundation
import Testing
@testable import TaskEngine

struct PerspektivenspielTests {
    @Test func jedeKlasseUndBeideFragenMitKonkretenFolgen() {
        var titel = Set<String>()
        var folgen = Set<String>()
        for klasse in 1...6 {
            let angebot = Entscheidungsgeschichte.für(klasse)
            #expect(angebot.map(\.thema) == [.rollen, .welt])
            for g in angebot {
                titel.insert(g.titel)
                #expect(g.wege.count == 3)
                #expect(Set(g.wege.map(\.text)).count == 3)
                #expect(Set(g.wege.map(\.passt)) == [true, false])
                #expect([g.titel, g.wissen, g.szene, g.frage, g.hilfe, g.wechsel, g.auftrag, g.beispiel, g.grenze]
                    .allSatisfy { !$0.isEmpty && !$0.contains("\u{00DF}") })
                for weg in g.wege {
                    folgen.insert(weg.folge)
                    #expect(!weg.weiter.isEmpty && weg.weiter != weg.folge)
                }
            }
        }
        #expect(titel.count == 12)
        #expect(folgen.count == 36)
        #expect(Entscheidungsgeschichte.für(7).isEmpty)
        #expect(Entscheidungsgeschichte.für(0).isEmpty)
    }

    @Test func alleWegePaareUndDoppeltipps() {
        for g in (1...6).flatMap(Entscheidungsgeschichte.für) {
            for a in g.wege.indices {
                for b in g.wege.indices {
                    var spiel = Perspektivenspiel(g)
                    spiel.wähle(-1)
                    spiel.wähle(3)
                    spiel.vergleichen()
                    #expect(spiel.folge == nil && !spiel.beispielSichtbar)
                    spiel.wähle(a)
                    #expect(spiel.folge == g.wege[a])
                    spiel.übertragen()
                    #expect(!spiel.anwendung)
                    spiel.wähle(b)
                    #expect(spiel.folge == g.wege[b])
                    spiel.übertragen()
                    let möglich = a != b && (g.wege[a].passt || g.wege[b].passt)
                    #expect(spiel.anwendung == möglich)
                    spiel.vergleichen()
                    #expect(spiel.beispielSichtbar == möglich)
                    if möglich {
                        #expect(spiel.folge == nil)
                        spiel.wähle(3 - a - b)
                        #expect(spiel.reihenfolge == [a, b])
                        spiel.hilfe()
                        #expect(spiel.hilfen == 0)
                        spiel.zurück()
                        #expect(!spiel.beispielSichtbar && spiel.folge == g.wege[b])
                        spiel.übertragen()
                        #expect(spiel.anwendung && !spiel.beispielSichtbar)
                    }
                }
            }
        }
    }

    @Test func hilfenWechselUndZweiVertretbareVertraege() throws {
        let g = try #require(Entscheidungsgeschichte.für(6).first { $0.thema == .welt })
        var spiel = Perspektivenspiel(g)
        spiel.hilfe()
        #expect(spiel.hilfen == 1 && !spiel.kannÜbertragen)
        spiel.hilfe()
        spiel.hilfe()
        #expect(spiel.hilfen == 2)
        spiel.wähle(2)
        #expect(spiel.folge?.passt == false)
        spiel.wähle(1)
        #expect(spiel.folge?.passt == true)
        spiel.wähle(0)
        #expect(spiel.folge?.passt == true)
        #expect(spiel.kannÜbertragen)
        let neu = Perspektivenspiel(g)
        #expect(neu.hilfen == 0 && neu.reihenfolge.isEmpty && !neu.beispielSichtbar)
    }

    @Test func fragehilfeZeigtKlassenbezugUndRespektiertSchutzfilter() throws {
        for kanton in Reisekanton.allCases {
            for k in 1...6 {
                let index = Lernsuche(kanton: kanton, stufe: k)
                let g = Entscheidungsgeschichte.für(k)
                let rollen = try #require(g.first { $0.thema == .rollen })
                let welt = try #require(g.first { $0.thema == .welt })
                #expect(index.frage("Was ist ein Rollenbild?") == .geschichte(rollen))
                #expect(index.frage(rollen.thema.titel) == .geschichte(rollen))
                #expect(index.frage(welt.thema.titel) == .geschichte(welt))
                #expect(index.frage("Was sind Rollenbilder?") == .geschichte(rollen))
                #expect(index.frage("Wie können Länder zusammenarbeiten?") == .geschichte(welt))
                #expect(index.frage("Rollenbilder 12345678") == .persönlich)
                for a in g { #expect(index.frage(a.titel) == .geschichte(a)) }
            }
        }
    }
}

extension PerspektivenspielTests {
    // Separate Lesung der Geschichten mit gemischter Reihenfolge, ohne Erklärung.
    private var lesung: [String] {
        """
        Murmeln rollen lassen
        Die Tulpe
        Zwei Sätze
        Gesellschaft
        Ein Würfel
        Zwei Kinder
        Die sechs weissen
        Eine Minute
        Zehn Blätter
        Nur Buben
        Keine Wand
        Zwei Bilder
        Ein Fuchs
        Zwölf lose Äpfel
        Zwei Ideen
        Am Heckenrand
        Das Lichtpult bedienen lernen
        Stillarbeit
        Am Freitag
        Zwei
        Sechs
        Am Freitag
        Drei Modelle
        Alle vier Kinder
        Plötzlicher Lärm
        Vom Süden in den Norden
        Ein Wort
        18 Einträge
        3 Minuten
        28 Liter
        8 Kinder
        4 Plätze
        13 Uhr
        15 Minuten
        24 Franken
        3 Stimmen
        60 Einheiten
        Auf keinem
        3 Minuten
        12 Kisten
        2 Kartenplätze
        24 Franken
        """.split(separator: "\n").map(String.init)
    }

    @Test func ratsfragenGegenGeleseneAngabenInBeidenProfilen() throws {
        let werte = lesung
        try #require(werte.count == 42)
        for k in 1...6 {
            let fälle = Ratsfall.für(k)
            try #require(fälle.map(\.thema) == Ratsfall.Thema.allCases)
            for (i, r) in fälle.enumerated() {
                #expect(r.lösung == werte[7 * (k - 1) + i])
                #expect(Set(r.auswahl(1)).count == 2)
                #expect(r.auswahl(1) == Array(r.auswahl(2).reversed()))
                #expect(Set(r.ideen).count == 2 && Set(r.folgen).count == 2)
                #expect(!r.szene.contains(r.erklärung))
                #expect(Ratsfall.finden(k, r.thema) == r)
                for ort in Reisekanton.allCases {
                    var h = Lernreise()
                    if h.kanton != ort || h.stufe != k {
                        let gewechselt = h.anwenden(.profil(ort, k), zeit: 1)
                        try #require(gewechselt)
                    }
                    let id = h.ratsbuch.nächste(ort, r)
                    let begonnen = h.anwenden(.klassenratV1(id, .anfangen), zeit: 2)
                    try #require(begonnen)
                    #expect(h.weiterlernen.first?.weg == .klassenrat(id))
                    #expect(Weiterstelle.treffer(in: h.weiterlernen, suche: r.titel).count == 1)
                }
            }
        }
        #expect(Ratsfall.für(0).isEmpty && Ratsfall.für(7).isEmpty)
    }

    @Test func ratskatalogLehntDefekteZeilenAb() throws {
        let alle = Ratsfall.daten
        let zeile = try #require(alle.components(separatedBy: "\n").first)
        let felder = zeile.components(separatedBy: "|")
        try #require(felder.count == 16)
        for (i, neu) in [(0, "7"), (1, "idee"), (2, ""), (3, "   "), (4, felder[6]),
                         (5, felder[7]), (8, felder[9]), (10, "Text"), (12, felder[11]),
                         (13, ""), (14, "Text"), (15, felder[14]), (15, String(repeating: "x", count: 221))] {
            var kaputt = felder
            kaputt[i] = neu
            let falsch = alle.replacingOccurrences(of: zeile, with: kaputt.joined(separator: "|"))
            #expect(Ratsfall.lesen(falsch).isEmpty)
        }
        #expect(Ratsfall.lesen(alle + "\n" + zeile).isEmpty)
        #expect(Ratsfall.lesen(alle.replacingOccurrences(of: zeile, with: "")).isEmpty)
    }

    @Test func ratWegeOhneWerturteilUndOhneVorzeitigeLoesung() throws {
        var n = 0
        for ort in Reisekanton.allCases {
            for r in Ratsfall.alle {
                for erste in [0, 1] {
                    for ton in [false, true] {
                        for hilfen in 0...2 {
                            for beispiel in [false, true] {
                                var h = Ratsbuch()
                                let id = h.nächste(ort, r)
                                func tue(_ z: Ratsbuch.Zug) throws {
                                    let ok = h.anwenden(id, z, ort: ort, klasse: r.klasse, zeit: 100)
                                    try #require(ok)
                                }
                                func lesen() throws -> String {
                                    let b = try #require(h.letztes(ort, r))
                                    return try #require(r.lesetext(b))
                                }
                                try tue(.anfangen)
                                if ton { try tue(.hören) }
                                if hilfen >= 1 { try tue(.hilfe(1)) }
                                if hilfen >= 2 { try tue(.hilfe(2)) }
                                let anfang = try lesen()
                                #expect(anfang.contains(r.szene) && !anfang.contains(r.erklärung))
                                #expect(anfang.contains(r.tipp) == (hilfen > 0))
                                #expect(anfang.contains(r.schritt) == (hilfen == 2))
                                let i = try #require(r.auswahl(1).firstIndex(of: r.lösung))
                                try tue(.prüfen(1, 1 - i))
                                let fehler = try lesen()
                                #expect(!fehler.contains(r.erklärung) && !fehler.contains(r.ideen[0]))
                                try tue(.prüfen(2, i))
                                let dann = try lesen()
                                #expect(dann.contains(r.erklärung) && !dann.contains(r.folgen[erste]))
                                try tue(.anschauen(erste))
                                let eine = try lesen()
                                #expect(eine.contains(r.folgen[erste]) && !eine.contains(r.folgen[1 - erste]))
                                try tue(.anschauen(1 - erste))
                                let beide = try lesen()
                                #expect(beide.contains(r.fragen) && !beide.contains(r.änderung))
                                try tue(.wechseln)
                                if beispiel { try tue(.beispiel) }
                                let neu = try lesen()
                                #expect(neu.contains(r.änderung) && neu.contains(r.beispiel) == beispiel)
                                try tue(.abschliessen(.begründet))
                                let b = try #require(h.blätter.first)
                                #expect(b.versuche.map(\.passt) == [false, true])
                                #expect(b.versuche.map(\.hilfen) == [hilfen, hilfen])
                                #expect(b.versuche.map(\.vorlesen) == [ton, ton])
                                #expect(h.termin(id, jetzt: 100) == 86500)
                                #expect(b.bericht.contains("Eigene Angabe") && !b.bericht.contains(r.ideen[erste]))
                                n += 1
                            }
                        }
                    }
                }
            }
        }
        #expect(n == 2016)
    }

    @Test func ratsfolgeSperrtAbkuerzungenUndDoppeltipps() throws {
        var h = Ratsbuch()
        let r = try #require(Ratsfall.finden(2, .wohl))
        let id = h.nächste(.bern, r)
        func tue(_ z: Ratsbuch.Zug, _ soll: Bool) throws {
            let vorher = h
            let ok = h.anwenden(id, z, ort: .bern, klasse: 2, zeit: 5)
            try #require(ok == soll)
            if !soll { #expect(vorher == h) }
        }
        try tue(.hilfe(1), false)
        try tue(.anfangen, true)
        try tue(.anfangen, false)
        try tue(.anschauen(0), false)
        try tue(.beispiel, false)
        try tue(.abschliessen(.offen), false)
        try tue(.hilfe(2), false)
        try tue(.hilfe(1), true)
        try tue(.hilfe(1), false)
        try tue(.hören, true)
        try tue(.hören, false)
        try tue(.prüfen(1, 2), false)
        try tue(.prüfen(2, 0), false)
        let falsch = try #require(r.auswahl(1).firstIndex { $0 != r.lösung })
        try tue(.prüfen(1, falsch), true)
        try tue(.prüfen(1, falsch), false)
        try tue(.prüfen(2, falsch), true)
        try tue(.prüfen(3, 1 - falsch), false)
        try tue(.auflösen, false)
        try tue(.hilfe(2), true)
        #expect(h.blätter.last?.bericht.contains("Weitere Hilfe nach der letzten Sachantwort") == true)
        try tue(.anschauen(-1), false)
        try tue(.anschauen(1), true)
        try tue(.anschauen(1), false)
        try tue(.wechseln, false)
        try tue(.anschauen(0), true)
        try tue(.wechseln, true)
        try tue(.hilfe(2), false)
        try tue(.beispiel, true)
        try tue(.beispiel, false)
        try tue(.abschliessen(.üben), true)
        try tue(.abschliessen(.begründet), false)
        #expect(h.blätter.first?.versuche.last?.passt == false)
    }

    @Test func ratsbuchBehaeltFristBeiFrueherWiederholungUndUhrsprungBleibtOffen() throws {
        var h = Ratsbuch()
        let r = try #require(Ratsfall.finden(1, .kauf))
        func runde(_ t: Int64, _ angabe: Ratsbuch.Angabe, mit: [Ratsbuch.Zug] = [], nachlesen: Bool = false) throws -> Ratsbuch.Kennung {
            let id = h.nächste(.luzern, r)
            let i = try #require(r.auswahl(id.nr).firstIndex(of: r.lösung))
            var züge: [Ratsbuch.Zug] = [.anfangen]
            züge += mit + [.prüfen(1, i)]
            if nachlesen { züge.append(.hilfe(1)) }
            züge += [.anschauen(0), .anschauen(1), .wechseln, .abschliessen(angabe)]
            for zug in züge {
                let ok = h.anwenden(id, zug, ort: .luzern, klasse: 1, zeit: t)
                try #require(ok)
            }
            return id
        }
        let a = try runde(10, .begründet, mit: [.hören, .hilfe(1)])
        #expect(h.termin(a, jetzt: 10) == 86410)
        let b = try runde(11, .begründet)
        #expect(h.termin(a, jetzt: 11) == nil && h.termin(b, jetzt: 11) == 86410)
        let c = try runde(86410, .begründet)
        #expect(h.termin(c, jetzt: 86410) == 345610)
        #expect(h.termin(c, jetzt: 86409) == nil)
        h.gerätezeit(4)
        #expect(h.termin(c, jetzt: 400000) == nil)
        let d = try runde(500000, .offen)
        #expect(h.termin(d, jetzt: 500000) == 586400)
        let ton = try runde(600000, .begründet, mit: [.hören])
        #expect(h.termin(ton, jetzt: 600000) == 859200)
        #expect(h.blätter.last?.versuche.first?.vorlesen == true)
        let nachher = try runde(900000, .begründet, nachlesen: true)
        #expect(h.termin(nachher, jetzt: 900000) == 1159200)
        #expect(h.blätter.last?.bericht.contains("Weitere Hilfe nach der letzten Sachantwort") == true)
        let e = try runde(253402300799, .begründet)
        #expect(h.termin(e, jetzt: 253402300799) == nil)
    }

    @Test func ratProfilFremdeUndUngueltigeZeitenAbweisen() throws {
        let r = try #require(Ratsfall.finden(4, .welt))
        var h = Ratsbuch()
        let id = h.nächste(.bern, r)
        for (ort, klasse, zeit) in [(Reisekanton.luzern, 4, Int64(10)), (.bern, 3, 10),
                                     (.bern, 4, -1), (.bern, 4, 253402300800)] {
            let ok = h.anwenden(id, .anfangen, ort: ort, klasse: klasse, zeit: zeit)
            #expect(!ok && h.blätter.isEmpty)
        }
        let ok = h.anwenden(id, .anfangen, ort: .bern, klasse: 4, zeit: 0)
        try #require(ok)
        let b = try #require(h.blätter.first)
        let anders = try #require(Ratsfall.finden(4, .kauf))
        #expect(anders.lesetext(b) == nil)
        #expect(h.termin(id, jetzt: 99999) == nil)
    }

    @Test func ratUnterbruchNachGespeichertemSchrittUndLoeschung() throws {
        let basis = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: basis, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: basis) }
        func speicher(_ profil: String) throws -> Reisespeicher {
            try Reisespeicher(basis: basis, profileID: profil) { $0.base64EncodedString() }
        }
        let r = try #require(Ratsfall.finden(1, .rat))
        #expect(throws: Reisespeicher.Fehler.profil) { try speicher("rat") }
        var h = Lernreise()
        let id = h.ratsbuch.nächste(.luzern, r)
        func anwenden(_ a: Lernreise.Aktion) throws {
            let alt = h
            let ok = h.anwenden(a, zeit: Int64(h.schritte.count + 1))
            try #require(ok)
            try speicher("hase").speichern(h, nach: alt)
            let neu = try speicher("hase").laden()
            #expect(h == neu)
            h = neu
        }
        try anwenden(.klassenratV1(id, .anfangen))
        try anwenden(.klassenratV1(id, .auflösen))
        try anwenden(.klassenratV1(id, .anschauen(1)))
        try anwenden(.profil(.bern, 1))
        #expect(h.weiterlernen.isEmpty && h.ratsbuch.letztes(.bern, r) == nil)
        try anwenden(.profil(.luzern, 1))
        #expect(h.weiterlernen.first?.weg == .klassenrat(id))
        for z: Ratsbuch.Zug in [.anschauen(0), .wechseln, .beispiel, .abschliessen(.begründet)] {
            try anwenden(.klassenratV1(id, z))
        }
        let bericht = try #require(h.bericht(teile: [.stationen]))
        #expect(bericht.contains("Keine Sachantwort") && bericht.contains("Beispiel vor der eigenen Angabe"))
        #expect(h.bericht(teile: [.kurz]) == nil && h.weiterlernen.isEmpty)
        let fremd = try speicher("vogel").laden()
        #expect(fremd.ratsbuch.blätter.isEmpty)
        try speicher("hase").löschen(h)
        let leer = try speicher("hase").laden()
        #expect(leer == Lernreise())
    }

    @Test func ratsberichtUnterscheidetAngabeUndBeispielBeiGleicherSachantwort() throws {
        let r = try #require(Ratsfall.finden(6, .kultur))
        for mit in [false, true] {
            var h = Ratsbuch()
            let id = h.nächste(.bern, r)
            let i = try #require(r.auswahl(1).firstIndex(of: r.lösung))
            var züge: [Ratsbuch.Zug] = [.anfangen, .prüfen(1, i), .anschauen(1), .anschauen(0), .wechseln]
            if mit { züge.append(.beispiel) }
            züge.append(.abschliessen(.begründet))
            for z in züge {
                let ok = h.anwenden(id, z, ort: .bern, klasse: 6, zeit: 7)
                try #require(ok)
            }
            let b = try #require(h.blätter.last)
            #expect(b.bericht.contains("Beispiel vor der eigenen Angabe") == mit)
            #expect(h.termin(id, jetzt: 7) == (mit ? 86407 : 259207))
            #expect(r.lesetext(b)?.contains(r.beispiel) == true)
        }
    }
}
