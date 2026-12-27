import Foundation
import Testing
@testable import TaskEngine

struct ZusatzstationTests: Stationsprobe {
    @Test func ergaenzungenFuerGenauDieBisherigenVorschlaegeUndDreiMedienauftraege() throws {
        let neu = Lernstation.zusatz
        try #require(neu.count == 88 && Set(neu.map(\.code)).count == 88)
        let plus: Set<String> = ["MI.1.2.a", "MI.1.2.c", "MI.1.2.d"]
        let alle = Reisefach.allCases.flatMap { Lernstation.liste($0) }
        #expect(alle.filter { !$0.parallel }.count == 1206)
        #expect(alle.count == 1405)
        #expect(Set(alle.map(\.id)).count == alle.count)
        #expect(Set(alle.filter { !$0.parallel }.compactMap(\.motiv)).count == 115)
        #expect(Set(alle.compactMap(\.motiv)).count == 128)
        var union = Set<String>()
        for k in Reisekanton.allCases {
            let r = try #require(Werkstattregister(k))
            let codes = Set(r.plan.zeilen.flatMap { z in z.stufen.map(z.verweis) })
            try #require(codes.count == 1281)
            let alt = Set(codes.filter { c in
                !r.plan.vorschläge(c).isEmpty && r.plan.kennungen(c).isEmpty &&
                r.werkstätten(c).isEmpty && r.anwendungen(c).isEmpty &&
                r.labor(c) == nil && r.mitGestaltung(c) == nil
            })
            #expect(alt.count == (k == .luzern ? 73 : 74))
            union.formUnion(alt)
            let ergänzt = Set(codes.filter(r.mitZusatz))
            #expect(ergänzt == alt.union(plus))
            #expect(Set(neu.filter { $0.passt(in: k) }.map(\.code)) == ergänzt)
            #expect(codes.filter(r.nurVorschlag).isEmpty && codes.filter(r.ohneZuordnung).isEmpty)
            for c in codes {
                let konkreterBezug = !r.plan.kennungen(c).isEmpty || !r.werkstätten(c).isEmpty ||
                    !r.anwendungen(c).isEmpty || r.labor(c) != nil || r.zuordnung(c) != nil
                try #require(konkreterBezug, "\(c) · \(k)")
            }
        }
        #expect(union.count == 85 && union.isDisjoint(with: plus))
    }

    @Test func zusatzfilterTrenntKantonZyklusFachUndEinzelcode() throws {
        for k in Reisekanton.allCases {
            let r = try #require(Werkstattregister(k))
            for s in Lernstation.zusatz {
                guard s.passt(in: k) else {
                    #expect(r.zuordnung(s.code) == nil)
                    #expect(!Lernstation.angebot(k, s.klasse, fach: s.fach).contains(s))
                    continue
                }
                #expect(r.mitGestaltung(s.code) == nil && r.zuordnung(s.code) == s)
                #expect(Lernstation.angebot(k, s.klasse, fach: s.fach).contains(s))
                #expect(Lernstation.finden(s.code) == s)
                let zyklus = s.klasse < 3 ? 1 : 2
                for suche in [s.code, s.titel] {
                    let auswahl = r.aufbauten(fach: s.fach, zyklus: zyklus, nurLücken: false,
                                               suche: suche, aktuell: true, nurZusätze: true)
                    let genau = auswahl.filter { z in
                        r.plan.stufen(z, zyklus: zyklus).contains { z.verweis($0) == s.code }
                    }
                    try #require(genau.count == 1, "\(s.code) · \(suche)")
                    #expect(!genau[0].seiten.isEmpty && genau[0].url.hasPrefix("https://"))
                }
                #expect(r.aufbauten(fach: s.fach, zyklus: nil, nurLücken: true,
                                    suche: s.code, aktuell: true, nurZusätze: true).isEmpty)
            }
        }
    }

    @Test func jedesProfilMitDreiHilfenFalschantwortUndUmdrehung() throws {
        try #require(Lernstation.zusatz.count == 88)
        for s in Lernstation.zusatz {
            for k in Reisekanton.allCases where s.passt(in: k) {
                var h = Lernreise()
                _ = h.anwenden(.profil(k, s.klasse), zeit: 100)
                let id = ID(s.code, k, 1)
                try vorbereiten(&h, id, s)
                try setze(&h, id, .hilfe(2), ok: false)
                for i in 1...3 {
                    try setze(&h, id, .hilfe(i))
                    let b = try #require(h.stationen.blatt(k, s.code))
                    #expect(b.vorlesetext(.hilfe(i)) != nil || !b.teile(.hilfe(i)).isEmpty)
                }
                try setze(&h, id, .zurFrage)
                let falsch = try #require(s.lesen(s.antworten[1 - s.richtig]))
                try setze(&h, id, .abgeben(falsch))
                let ergebnis = try #require(h.stationen.letzter(k, s.code))
                #expect(!ergebnis.passt && ergebnis.erklärung.contains(s.warum))
                #expect(h.stationen.stand(k, s.code, jetzt: 86_499) == .nochmals)
                #expect(h.stationen.stand(k, s.code, jetzt: 86_500) == .fällig)
                let zwei = ID(s.code, k, 2)
                try vorbereiten(&h, zwei, s)
                try setze(&h, zwei, .zurFrage)
                try setze(&h, zwei, .auswahl)
                let b = try #require(h.stationen.blatt(k, s.code))
                #expect(b.antworten == Array(s.antworten.reversed()))
                try setze(&h, zwei, .abgeben(.wort(s.richtig)), ok: false)
                try setze(&h, zwei, .abgeben(.wahl(1 - s.richtig)))
                #expect(h.stationen.belege.map(\.passt) == [false, true])
                #expect(h.bericht().contains(s.code))
                #expect(h.verlauf.isEmpty)
            }
        }
    }

    @Test func freitextUndBelegOhneZuschreibungEinerFreienLeistung() throws {
        try #require(Lernstation.zusatz.count == 88)
        for s in Lernstation.zusatz {
            #expect(s.lesen(s.antworten[s.richtig]) == .wort(s.richtig))
            #expect(s.lesen("Keinesfalls " + s.antworten[s.richtig]) == nil)
            #expect(s.lesen("") == nil)
            #expect(s.lesen(String(repeating: "?", count: 601)) == nil)
            for v in s.varianten ?? [] {
                #expect(s.lesen(v) == .umschreibung)
                #expect(s.lesen(v + " oder " + s.antworten[1 - s.richtig]) == nil)
            }
            #expect(Set([s.tipp, s.schritt, s.beispiel]).count == 3)
            #expect(!s.grenze.isEmpty && !s.wechsel.isEmpty && s.wechsel != s.auftrag)
        }
    }

    @Test func lexikonQuellenUndBeideRichtungenDesWortschatzes() throws {
        #expect(Lernstation.wortschatz.filter { !$0.parallel }.count == 224)
        #expect(Lernstation.wortschatz.count == 248)
        let probe = Lernsuche(kanton: .luzern, stufe: 3)
        #expect(probe.sprachkarten("Wie heisst mein Zug auf Englisch?").contains { $0.code == "FS1E.5.B.1.a" })
        #expect(probe.sprachkarten("Ich bin dran").isEmpty)
        #expect(probe.sprachkarten("Mein Zug und meine Adresse").isEmpty)
        for k in Reisekanton.allCases {
            let suche = Lernsuche(kanton: k, stufe: 6)
            for s in Lernstation.zusatz {
                if let wort = s.wort, let sinn = s.sinn {
                    let hier = s.kanton == k
                    #expect(suche.sprachkarten(wort).contains(s) == hier)
                    #expect(suche.sprachkarten(sinn).contains(s) == hier)
                    #expect(Sprachjournal.vorrat(k, 6, s.fach).contains(s) == hier)
                    for r in Sprachjournal.Richtung.allCases {
                        #expect(r.vergleich(r.erwartung(s), mit: s) == .gleich)
                    }
                } else if let begriff = s.begriff {
                    #expect(suche.sachbegriffe("Was bedeutet " + begriff + "?").contains(s))
                }
            }
        }
    }

    @Test func medienInAllenKlassenOhneVorgriffImZweitenZyklus() throws {
        let mi = Lernstation.liste(.informatik)
        try #require(mi.filter { !$0.parallel }.count == 7)
        try #require(mi.count == 41)
        #expect(mi.allSatisfy { $0.forschen && $0.bereich != "Grössen, Daten und Zufall" })
        for k in Reisekanton.allCases {
            for klasse in 1...6 {
                let auswahl = Lernstation.angebot(k, klasse, fach: .informatik)
                #expect(!auswahl.isEmpty)
                if klasse == 3 || klasse == 4 {
                    #expect(auswahl.allSatisfy { $0.code.hasPrefix("MI.1.") })
                }
                for s in auswahl {
                    let id = ID(s.code, k, 1)
                    var h = Lernreise()
                    _ = h.anwenden(.profil(k, klasse == 1 ? 2 : 1), zeit: 100)
                    try setze(&h, id, .forschen(UUID()), ok: false)
                    _ = h.anwenden(.profil(k, klasse), zeit: 100)
                    try setze(&h, id, .forschen(UUID()))
                    let blatt = try #require(h.stationen.blatt(k, s.code))
                    var notiz = Forschernotiz(blatt)
                    let erste = notiz.notieren(.vermutung, "Mein erster Gedanke", bei: blatt)
                    #expect(erste)
                    #expect(notiz.gehört(zu: blatt))
                    #expect(!h.bericht().contains("Mein erster Gedanke"))
                    try setze(&h, id, .aufdecken(.notiz))
                    let nachher = try #require(h.stationen.blatt(k, s.code))
                    let nachträglich = notiz.notieren(.vermutung, "Anderer Gedanke", bei: nachher)
                    #expect(!nachträglich)
                }
            }
        }
    }
}
