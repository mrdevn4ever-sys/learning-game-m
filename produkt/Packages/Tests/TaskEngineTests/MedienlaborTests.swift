import Foundation
import Testing
@testable import TaskEngine

struct MedienlaborTests {
    @Test func nurDieEinundzwanzigOffenenInBeidenKantonen() throws {
        for ort in Reisekanton.allCases {
            let r = try #require(Werkstattregister(ort))
            let codes = r.plan.zeilen.flatMap { z in z.stufen.map(z.verweis) }
            let offen = Set(codes.filter(r.ohneBezug))
            let neu = Set(codes.filter(r.ohneLaborbezug))
            let mi = Set(codes.filter { $0.hasPrefix("MI.") })
            #expect(mi.count == 41 && offen.intersection(mi).count == 21)
            #expect(neu == offen.subtracting(mi))
            #expect(neu.count == (ort == .luzern ? 1018 : 1017))
            let labor = codes.compactMap(r.labor)
            #expect(Set(labor.map(\.code)) == offen.intersection(mi))
            #expect(labor.count == 21 && Set(labor.map(\.frage)).count == 21)
            #expect(Set(labor.map(\.klasse)) == Set(1...6))
            #expect(r.labor("MI.2.3.z") == nil && r.labor("MI.1.2") == nil)
            for a in labor {
                #expect(Medienauftrag.angebot(ort, a.klasse).contains(a))
                #expect(!a.grenze.isEmpty && a.wechsel != a.auftrag)
                let z = a.klasse <= 2 ? 1 : 2
                for s in [a.titel, a.ziel, a.code.lowercased()] {
                    let aufbauten = r.aufbauten(fach: .informatik, zyklus: z, nurLücken: false, suche: s, mitLabor: true)
                    let treffer = aufbauten.flatMap { t in r.plan.stufen(t, zyklus: z).map(t.verweis) }
                    #expect(treffer.contains(a.code))
                }
                #expect(r.aufbauten(fach: .informatik, zyklus: nil, nurLücken: true, suche: a.code, mitLabor: true).isEmpty)
                #expect(r.aufbauten(fach: .informatik, zyklus: nil, nurLücken: true, suche: a.code).count == 1)
            }
        }
    }

    @Test func alleFragenBeideSeitenUndVertauschteFolge() throws {
        try #require(Medienauftrag.alle.count == 21)
        for ort in Reisekanton.allCases {
            var heft = Lernreise()
            for a in Medienauftrag.alle {
                heft.anwenden(.profil(ort, a.klasse), zeit: 10)
                for nr in 1...2 {
                    let ok = heft.anwenden(.medienlaborV1(a.id, nr, .öffnen), zeit: 11)
                    try #require(ok)
                    let blatt = try #require(heft.laborjournal.blatt(ort, a.id))
                    #expect(blatt.nummer == nr && blatt.ort == ort)
                    #expect(blatt.auswahl == (nr == 1 ? a.antworten : Array(a.antworten.reversed())))
                    for i in 0...1 {
                        var probe = heft
                        let wert = probe.anwenden(.medienlaborV1(a.id, nr, .bestätigen(i)), zeit: 12)
                        try #require(wert)
                        let b = try #require(probe.laborjournal.letzter(ort, a.id))
                        #expect(b.passt == (i == (nr == 1 ? a.richtig : 1 - a.richtig)))
                        #expect(b.bericht.contains(a.grenze) && b.bericht.contains(blatt.auswahl[i]))
                        #expect(probe.laborjournal.blatt(ort, a.id) == nil)
                    }
                    let bestätigt = heft.anwenden(.medienlaborV1(a.id, nr, .bestätigen(0)), zeit: 13)
                    #expect(bestätigt)
                }
            }
            #expect(heft.laborjournal.belege.count == 42 && heft.verlauf.isEmpty)
            #expect(heft.kapitelnotizen.isEmpty && heft.zieljournal.belege.isEmpty)
        }
    }

    @Test func fremdeKlasseDoppelteVersucheUndKartenrundeBleibenGetrennt() throws {
        let a = try #require(Medienauftrag.alle.first { $0.code == "MI.2.3.a" })
        var heft = Lernreise()
        func nein(_ aktion: Lernreise.Aktion) {
            let vor = heft
            let ok = heft.anwenden(aktion, zeit: 3)
            #expect(!ok && heft == vor)
        }
        nein(.medienlaborV1("labor-MI.2.3.a-v2", 1, .öffnen))
        nein(.medienlaborV1(a.id, 0, .öffnen))
        nein(.medienlaborV1(a.id, 2, .öffnen))
        nein(.medienlaborV1(a.id, 1, .bestätigen(0)))
        heft.anwenden(.profil(.luzern, 2), zeit: 1)
        nein(.medienlaborV1(a.id, 1, .öffnen))
        heft.anwenden(.profil(.luzern, 1), zeit: 1)
        heft.anwenden(.starten(.mathematik), zeit: 1)
        try #require(heft.runde != nil)
        nein(.medienlaborV1(a.id, 1, .öffnen))
        heft.anwenden(.beenden, zeit: 2)
        for schritt in [Laborjournal.Schritt.öffnen, .beispiel, .tipp, .vorlesen] {
            let aktion = Lernreise.Aktion.medienlaborV1(a.id, 1, schritt)
            let ok = heft.anwenden(aktion, zeit: 2)
            try #require(ok)
            nein(aktion)
        }
        nein(.medienlaborV1(a.id, 1, .bestätigen(-1)))
        nein(.medienlaborV1(a.id, 1, .bestätigen(2)))
        heft.anwenden(.profil(.bern, 1), zeit: 3)
        nein(.medienlaborV1(a.id, 1, .bestätigen(0)))
        #expect(heft.laborjournal.blatt(.bern, a.id) == nil)
        heft.anwenden(.profil(.luzern, 1), zeit: 3)
        let ok = heft.anwenden(.medienlaborV1(a.id, 1, .bestätigen(1)), zeit: 3)
        #expect(ok)
        nein(.medienlaborV1(a.id, 1, .bestätigen(1)))
        nein(.medienlaborV1(a.id, 1, .öffnen))
        nein(.medienlaborV1(a.id, 2, .tipp))
    }

    @Test func laborNachNeustartUndGeschuetzterBerichtOhneEntwurf() throws {
        let basis = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: basis) }
        let ort = try Reisespeicher(basis: basis, profileID: "original") { $0.base64EncodedString() }
        var heft = Lernreise()
        let id = "labor-MI.2.3.a-v1"
        for schritt in [Laborjournal.Schritt.öffnen, .tipp, .vorlesen, .beispiel, .bestätigen(0)] {
            let vor = heft
            let ok = heft.anwenden(.medienlaborV1(id, 1, schritt), zeit: 1)
            try #require(ok)
            try ort.speichern(heft, nach: vor)
            let neu = try ort.laden()
            #expect(neu == heft)
            if schritt != .bestätigen(0) { #expect(!neu.bericht().contains("MI.2.3.a")) }
            heft = neu
        }
        let bericht = heft.bericht()
        for text in ["MI.2.3.a", "Tipp geöffnet", "Beispiel geöffnet", "Vorlesen angefordert", "keine praktische Ausführung"] {
            #expect(bericht.contains(text))
        }
        #expect(!bericht.contains("Noch keine bestätigten"))
        let daten = String(decoding: try JSONEncoder().encode(heft.schritte), as: UTF8.self)
        #expect(!daten.contains("Stempel") && !daten.contains("Kreis") && !daten.contains("Mond"))
    }

    private var reihen: [[Int]] {
        var liste = [[Int]]()
        for a in 0..<4 {
            for b in 0..<4 where b != a {
                for c in 0..<4 where c != a && c != b { liste.append([a, b, c]) }
            }
        }
        return liste
    }

    @Test func medienfolgeSchliesstGenauDieZwanzigAnderenCodesEin() throws {
        for k in Reisekanton.allCases {
            let alle = (1...6).flatMap { Medienfolge.angebot(k, $0) }
            let codes = Set(alle.map(\.code))
            let bisher = Set(Medienauftrag.alle.map(\.code))
            let register = try #require(Werkstattregister(k))
            let mi = Set(register.plan.zeilen.flatMap { z in z.stufen.map(z.verweis) }.filter { $0.hasPrefix("MI.") })
            #expect(alle.count == 20 && codes.count == 20 && bisher.count == 21)
            #expect(codes.isDisjoint(with: bisher) && codes.union(bisher) == mi)
            #expect(Set(alle.map(\.klasse)) == Set(1...6))
            for a in alle {
                let station = try #require(Lernstation.finden(a.code))
                #expect(station.klasse == a.klasse && station.passt(in: k))
                #expect(station.titel != a.titel && station.auftrag != a.auftrag)
                #expect(Set(a.karten(1)).count == 4 && Set(a.plätze).count == 3)
                #expect(Set((1...4).map { a.karten($0) }).count == 4)
                #expect(a.karten(1) == a.karten(5))
                #expect(Medienfolge.angebot(k, a.klasse).contains(a))
            }
        }
    }

    @Test func medienfolgeGegenGeleseneKarten() throws {
        let erwartet = "BDA ACD CDB ABC CAD ABD ADB BDA BCD BCA CAD CDA ABC CDB BAC CDB CBA CAB DAB DAC".split(separator: " ")
        let buchstaben = Array("ABCD")
        try #require(erwartet.count == Medienfolge.alle.count)
        for (i, a) in Medienfolge.alle.enumerated() {
            let v = erwartet[i].compactMap { buchstaben.firstIndex(of: $0) }
            try #require(v.count == 3)
            let k = a.karten(1)
            let richtig = a.plätze.indices.map { a.plätze[$0] + " · " + k[v[$0]] }
            #expect(a.zuordnung == richtig)
        }
    }

    @Test func medienfolgeAlleMoeglichenKartenprobenUndKorrekturen() throws {
        var anzahl = 0, passend = 0
        let optionen = reihen
        try #require(optionen.count == 24)
        for ort in Reisekanton.allCases {
            for a in Medienfolge.alle {
                let k = a.karten(1)
                let ziel = try a.plätze.indices.map { i in
                    try #require(k.firstIndex(where: { a.plätze[i] + " · " + $0 == a.zuordnung[i] }))
                }
                for w in optionen {
                    var m = Medienmappe()
                    let id = m.nächste(ort, a.code)
                    func tue(_ zug: Medienmappe.Zug) throws {
                        let ok = m.anwenden(id, zug, ort: ort, klasse: a.klasse, zeit: 40)
                        try #require(ok)
                    }
                    try tue(.start)
                    for i in 0..<3 { try tue(.legen(i, w[i])) }
                    try tue(.prüfen(1))
                    let b = try #require(m.blätter.first)
                    let v = try #require(b.versuche.first)
                    let ab = (0..<3).filter { ziel[$0] != w[$0] }
                    #expect(v.abweichungen == ab)
                    #expect(b.vergleich == ab.isEmpty)
                    #expect(b.einstieg == .meldung)
                    if !ab.isEmpty {
                        let text = try #require(a.lesetext(b))
                        #expect(!text.contains(a.grund) && !text.contains(a.wechsel))
                        #expect(b.meldung?.contains(a.plätze[ab[0]]) == true)
                        for p in ab { try tue(.entfernen(p, w[p])) }
                        try tue(.hilfe(1))
                        for p in ab { try tue(.legen(p, ziel[p])) }
                        try tue(.prüfen(2))
                    } else { passend += 1 }
                    try tue(.wechseln)
                    try tue(.abschliessen(.gezeigt))
                    let ende = try #require(m.blätter.first)
                    #expect(ende.einstieg == .meldung)
                    #expect(ende.versuche.last?.abweichungen == [])
                    #expect(ende.versuche.last?.hilfen == (ab.isEmpty ? 0 : 1))
                    #expect(m.termin(id, jetzt: 40) == (ab.isEmpty ? 259240 : 86440))
                    anzahl += 1
                }
            }
        }
        #expect(anzahl == 960 && passend == 40)
    }

    @Test func medienfolgeVorlesenZweiHilfenUndAbgabeOffen() throws {
        for a in Medienfolge.alle {
            var m = Medienmappe()
            let id = m.nächste(.bern, a.code)
            func lesen(_ zug: Medienmappe.Zug) throws -> String {
                let ok = m.anwenden(id, zug, ort: .bern, klasse: a.klasse, zeit: 22)
                try #require(ok)
                let b = try #require(m.blätter.first)
                return try #require(a.lesetext(b))
            }
            let anfang = try lesen(.start)
            #expect(m.blätter.first?.einstieg == .titel)
            let gehört = try lesen(.hören)
            #expect(anfang == gehört)
            #expect(a.karten(1).allSatisfy { anfang.contains($0) })
            #expect(!anfang.contains(a.tipp) && !anfang.contains(a.grund))
            let tipp = try lesen(.hilfe(1))
            #expect(m.blätter.first?.einstieg == .hilfe)
            #expect(tipp.contains(a.tipp) && !tipp.contains(a.schritt))
            let hilfe = try lesen(.hilfe(2))
            #expect(m.blätter.first?.einstieg == .schritt)
            #expect(hilfe.contains(a.schritt) && !hilfe.contains(a.grund))
            let antwort = try lesen(.zeigen)
            #expect(antwort.contains(a.grund) && !antwort.contains(a.wechsel))
            let wechsel = try lesen(.wechseln)
            #expect(m.blätter.first?.einstieg == .wechsel)
            #expect(wechsel.contains(a.wechsel) && !wechsel.contains(a.beispiel))
            let beispiel = try lesen(.beispiel)
            #expect(m.blätter.first?.einstieg == .beispiel)
            #expect(beispiel.contains(a.beispiel))
            _ = try lesen(.abschliessen(.offen))
            let b = try #require(m.blätter.first)
            #expect(b.versuche.isEmpty && b.bericht.contains("Keine Zuordnung geprüft"))
            #expect(b.bericht.contains("Beispiel geöffnet") && b.bericht.contains("Vorlesen"))
            #expect(m.termin(id, jetzt: 22) == 86422)
        }
    }

    @Test func medienfolgeUnzulaessigeSchritteUndDoppeltipps() throws {
        var m = Medienmappe()
        let a = try #require(Medienfolge.finden("MI.2.1.a"))
        let id = m.nächste(.luzern, a.code)
        func tue(_ z: Medienmappe.Zug, _ soll: Bool = true, _ t: Int64 = 55) throws {
            let vorher = m
            let ok = m.anwenden(id, z, ort: .luzern, klasse: 1, zeit: t)
            try #require(ok == soll)
            if !soll { #expect(m == vorher) }
        }
        try tue(.start, false, -1)
        try tue(.start, false, 253402300800)
        try tue(.legen(0, 1), false)
        try tue(.start)
        try tue(.start, false)
        try tue(.wechseln, false)
        try tue(.hilfe(2), false)
        try tue(.legen(-1, 1), false)
        try tue(.legen(2, 1), false)
        try tue(.legen(0, 4), false)
        try tue(.legen(0, 0))
        try tue(.legen(1, 0), false)
        try tue(.entfernen(0, 1), false)
        try tue(.entfernen(3, 0), false)
        try tue(.prüfen(1), false)
        try tue(.legen(1, 1))
        try tue(.legen(2, 2))
        #expect(m.blätter.first?.einstieg == .prüfen)
        try tue(.prüfen(2), false)
        try tue(.prüfen(1))
        try tue(.prüfen(2), false)
        try tue(.entfernen(1, 1))
        try tue(.legen(1, 3))
        try tue(.prüfen(2))
        try tue(.hören, false)
        try tue(.hilfe(1), false)
        try tue(.zeigen, false)
        try tue(.prüfen(3), false)
        try tue(.entfernen(1, 3), false)
        try tue(.beispiel, false)
        try tue(.abschliessen(.üben), false)
        try tue(.wechseln)
        try tue(.wechseln, false)
        try tue(.abschliessen(.üben))
        try tue(.abschliessen(.gezeigt), false)
        #expect(m.blätter.first?.versuche.count == 2)
    }

    @Test func medienfolgeZeitwechselKantonUndWiederholung() throws {
        let a = try #require(Medienfolge.finden("MI.2.2.a"))
        var m = Medienmappe()
        let id = m.nächste(.bern, a.code)
        for (ort, klasse) in [(Reisekanton.bern, 2), (.luzern, 1)] {
            let ok = m.anwenden(id, .start, ort: ort, klasse: klasse, zeit: 1)
            #expect(!ok && m.blätter.isEmpty)
        }
        func runde(_ t: Int64, _ beispiel: Bool) throws -> Medienmappe.Kennung {
            let k = m.nächste(.bern, a.code)
            let karten = a.karten(k.nr)
            var züge = [Medienmappe.Zug.start, .hören]
            for i in 0..<3 {
                let index = try #require(karten.firstIndex { a.zuordnung[i].hasSuffix($0) })
                züge.append(.legen(i, index))
            }
            züge += [.prüfen(1), .wechseln]
            if beispiel { züge.append(.beispiel) }
            züge.append(.abschliessen(.gezeigt))
            for z in züge {
                let ok = m.anwenden(k, z, ort: .bern, klasse: 1, zeit: t)
                try #require(ok)
            }
            return k
        }
        let eins = try runde(1, true)
        #expect(m.termin(eins, jetzt: 1) == 86401)
        let zwei = try runde(44, false)
        #expect(m.termin(eins, jetzt: 44) == nil)
        #expect(m.termin(zwei, jetzt: 44) == 86401)
        let drei = try runde(86401, false)
        #expect(m.termin(drei, jetzt: 86401) == 345601)
        m.gerätezeit(5)
        #expect(m.termin(drei, jetzt: 400000) == nil)
        let vier = try runde(0, false)
        #expect(m.termin(vier, jetzt: 400000) == nil)
    }

    @Test func medienfolgeSpeichernNachJedemZugUndBericht() throws {
        let basis = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: basis) }
        let speicher = try Reisespeicher(basis: basis, profileID: "vogel") { $0.base64EncodedString() }
        var h = Lernreise()
        let id = h.medienmappe.nächste(.luzern, "MI.2.1.a")
        func schritt(_ aktion: Lernreise.Aktion) throws {
            let alt = h
            let ok = h.anwenden(aktion, zeit: Int64(h.schritte.count + 1))
            try #require(ok)
            try speicher.speichern(h, nach: alt)
            let gelesen = try speicher.laden()
            #expect(h == gelesen)
            h = gelesen
        }
        try schritt(.medienfolgeV1(id, .start))
        try schritt(.medienfolgeV1(id, .legen(0, 1)))
        try schritt(.profil(.bern, 1))
        #expect(h.weiterlernen.isEmpty)
        try schritt(.profil(.luzern, 1))
        #expect(h.weiterlernen.first?.weg == .medienfolge(id))
        #expect(h.medienmappe.blätter.first?.karten == [1, nil, nil])
        #expect(h.medienmappe.blätter.first?.einstieg == .platz)
        try schritt(.medienfolgeV1(id, .zeigen))
        try schritt(.medienfolgeV1(id, .wechseln))
        try schritt(.medienfolgeV1(id, .abschliessen(.offen)))
        #expect(h.weiterlernen.isEmpty && h.bericht(teile: [.kurz]) == nil)
        let b = try #require(h.bericht(teile: [.medien]))
        #expect(b.contains("Keine Zuordnung geprüft") && b.contains("MI.2.1.a"))
        #expect(!b.contains("Fisch") && !b.contains("Spinne"))
        let fremd = try Reisespeicher(basis: basis, profileID: "hase") { $0.base64EncodedString() }
        let leer = try fremd.laden()
        #expect(leer == Lernreise())
        try speicher.löschen(h)
        let nachher = try speicher.laden()
        #expect(nachher == Lernreise())
    }

    @Test func medienfolgeBeschaedigteKataloge() throws {
        let zeilen = Medienfolge.daten.components(separatedBy: "\n")
        try #require(zeilen.count == 20)
        for i in zeilen.indices {
            var original = zeilen[i].components(separatedBy: "|")
            try #require(original.count == 18)
            for (feld, ersatz) in [(0, "MA.1.1.a"), (1, "7"), (5, original[7]), (11, original[8]),
                                   (12, " "), (17, "0122"), (17, "013"), (17, "3210x")] {
                var kopie = zeilen
                let vor = original[feld]
                original[feld] = ersatz
                kopie[i] = original.joined(separator: "|")
                #expect(Medienfolge.lesen(kopie.joined(separator: "\n")).isEmpty)
                original[feld] = vor
            }
        }
    }
}
