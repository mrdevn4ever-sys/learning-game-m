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
}
