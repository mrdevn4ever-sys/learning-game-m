import Foundation
import Testing
import TaskEngine

struct FachaufgabenTests {
    private var ersatz: [Reisekarte] {
        ReiseKarten.aktuell.filter { $0.id.hasSuffix("-v2") }
    }

    @Test func genauDieOffenenGrundkartenWechselnIhreVersion() throws {
        let namen: Set<String> = [
            "nmg-4-vergleich", "informatik-1-muster", "informatik-3-quelle", "informatik-4-pixel",
            "musik-1-paar", "musik-5-begriffe", "musik-6-tempozahl", "musik-6-aufnahme",
            "gestalten-2-bildteil", "gestalten-6-perspektive", "gestalten-6-beleg",
            "technik-3-messen", "technik-3-modell", "technik-5-muster", "technik-5-massstab",
            "technik-6-verbrauch", "sport-1-richtung", "sport-1-punkte", "sport-2-wechsel",
            "sport-3-staffel", "sport-3-bogen", "sport-4-beobachtung", "sport-5-rhythmus",
            "sport-6-teilung", "sport-6-plan"
        ]
        #expect(ReiseKarten.aktuell.count == 168)
        #expect(Set(ReiseKarten.aktuell.map(\.frage)).count == 168)
        #expect(Set(ersatz.map(\.id)) == Set(namen.map { $0 + "-v2" }))
        for (alt, neu) in zip(ReiseKarten.alle, ReiseKarten.aktuell) {
            let name = String(alt.id.dropLast(3))
            if !namen.contains(name) {
                #expect(alt == neu)
                continue
            }
            #expect(neu.id == name + "-v2")
            #expect(alt.fach == neu.fach && alt.stufe == neu.stufe)
            #expect(alt.frage != neu.frage && alt.grund != neu.grund)
            #expect(Set(neu.antworten).count == 3)
            let archiv = try #require(Lernmaterial.zurKarte(alt))
            let lektion = try #require(Lernmaterial.zurKarte(neu))
            #expect(archiv.id == alt.id && lektion.id == neu.id)
            #expect(lektion.wissen != archiv.wissen && lektion.anwenden != archiv.anwenden)
            let texte = [lektion.titel, lektion.wissen, lektion.beispiel, lektion.versuchen,
                         lektion.tipp, lektion.schritt, lektion.lösung, lektion.anwenden, lektion.vergleich,
                         neu.frage, neu.tipp, neu.grund]
            #expect(Set(texte).count == texte.count && !texte.contains(""))
            for (fach, stufe) in [(Reisefach.englisch, neu.stufe), (neu.fach, 0)] {
                let fremd = Reisekarte(id: neu.id, fach: fach, stufe: stufe, frage: "?",
                                       antworten: ["a", "b", "c"], richtig: 0, tipp: "?", grund: "?")
                #expect(Lernmaterial.zurKarte(fremd) == nil)
            }
        }
    }

    @Test func katalogUndFachrundeInBeidenKantonen() throws {
        var alle = Set<String>()
        for kanton in Reisekanton.allCases {
            var lokal = Set<String>()
            var erreicht = Set<String>()
            for stufe in 1...6 {
                for fach in Reisefach.allCases {
                    var heft = Lernreise()
                    heft.anwenden(.profil(kanton, stufe))
                    let neu = Lernmaterial.fachthemen(fach: fach, stufe: stufe, kanton: kanton)
                    let alt = Lernmaterial.themen(fach: fach, stufe: stufe, kanton: kanton)
                    #expect(neu.count == alt.count)
                    #expect(Set(neu.map(\.titel)).count == neu.count)
                    for lektion in neu {
                        #expect(lokal.insert(lektion.id).inserted)
                        alle.insert(lektion.id)
                    }
                    if !kanton.fächer(stufe: stufe).contains(fach) || fach == .mathematik {
                        #expect(heft.anwenden(.fachrunde(fach)) == false)
                        continue
                    }
                    try #require(heft.anwenden(.fachrunde(fach)) == true)
                    for _ in 0..<3 {
                        let karte = try #require(heft.runde?.karte)
                        let vorlage = try #require(ReiseKarten.aktuell.first { $0.id == karte.id })
                        let lektion = try #require(Lernmaterial.zurKarte(karte))
                        #expect(neu.contains(lektion))
                        #expect(karte.antworten[karte.richtig] == vorlage.antworten[vorlage.richtig])
                        if karte.id.hasSuffix("-v2") {
                            erreicht.insert(karte.id)
                            for i in karte.antworten.indices {
                                var probe = heft
                                probe.anwenden(.wählen(i))
                                probe.anwenden(.prüfen)
                                #expect(probe.runde?.abgabe?.passt == (i == karte.richtig))
                            }
                        } else {
                            #expect(alt.contains(lektion))
                        }
                        heft.anwenden(.wählen(karte.richtig))
                        heft.anwenden(.prüfen)
                        heft.anwenden(.weiter)
                    }
                    #expect(heft.runde?.fertig == true)
                }
            }
            #expect(lokal.count == 378)
            #expect(erreicht == Set(ersatz.map(\.id)))
        }
        #expect(alle.count == 390)
    }

    @Test func journalMitArchivSprachwechselUndFortsetzung() throws {
        let ort = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: ort) }
        let speicher = try Reisespeicher(basis: ort, profileID: "hase", prüfsumme: { $0.base64EncodedString() })
        var heft = Lernreise()
        let folgen: [Lernreise.Aktion] = [
            .profil(.luzern, 3), .starten(.technik), .wählen(2), .prüfen, .beenden,
            .profil(.bern, 3), .fachrunde(.technik), .tipp, .wählen(0), .prüfen, .beenden,
            .fachrunde(.franzoesisch), .wählen(1), .beenden,
            .profil(.luzern, 3), .starten(.englisch), .wählen(2), .beenden,
            .fortsetzen(3), .prüfen, .beenden, .fortsetzen(4), .prüfen, .beenden,
            .fortsetzen(1), .weiter, .beenden, .fortsetzen(2), .weiter, .beenden,
            .profil(.luzern, 3), .fortsetzen(2)
        ]
        var archiv: [Reisekarte] = []
        var aktuell: [Reisekarte] = []
        for aktion in folgen {
            let vorher = heft
            try #require(heft.anwenden(aktion, zeit: 123) == true, "\(aktion)")
            try speicher.speichern(heft, nach: vorher)
            let geladen = try speicher.laden()
            #expect(heft == geladen)
            heft = geladen
            if aktion == .starten(.technik) { archiv = try #require(heft.runde?.karten) }
            if aktion == .fachrunde(.technik) { aktuell = try #require(heft.runde?.karten) }
            if aktion == .fortsetzen(1) { #expect(heft.runde?.karten == archiv) }
            if aktion == .fortsetzen(2) { #expect(heft.runde?.karten == aktuell) }
            if heft.kanton == .luzern {
                #expect(heft.anwenden(.fachrunde(.franzoesisch)) == false)
            } else {
                #expect(heft.anwenden(.fachrunde(.englisch)) == false)
            }
        }
        #expect(archiv.allSatisfy { $0.id.hasSuffix("-v1") })
        #expect(aktuell.filter { $0.id.hasSuffix("-v2") }.count == 2)
        #expect(heft.verlauf.map(\.kanton) == [.luzern, .bern, .bern, .luzern])
        #expect(heft.verlauf.map(\.wahl) == [2, 0, 1, 2])
        #expect(heft.verlauf.map(\.mitTipp) == [false, true, false, false])
        #expect(heft.kanton == .bern)
    }

    @Test func neueWiedervorlageBehaeltArchivUndKantoneGetrennt() throws {
        var heft = Lernreise()
        func beantworten(_ aktion: Lernreise.Aktion) throws {
            try #require(heft.anwenden(aktion) == true)
            for _ in 0..<3 {
                let karte = try #require(heft.runde?.karte)
                let zusatz = karte.id.hasPrefix("technik-3-modell-") ? 1 : 0
                heft.anwenden(.wählen((karte.richtig + zusatz) % 3))
                heft.anwenden(.prüfen)
                heft.anwenden(.weiter)
            }
            heft.anwenden(.beenden)
        }
        heft.anwenden(.profil(.luzern, 3))
        try beantworten(.starten(.technik))
        #expect(heft.merkliste.map(\.id) == ["technik-3-modell-v1"])
        #expect(heft.fachmerkliste.isEmpty)
        #expect(heft.anwenden(.fachwiederholen) == false)
        #expect(heft.anwenden(.kompass("technik-3-modell-v1")) == false)
        var archiv = heft
        try #require(archiv.anwenden(.wiederholen) == true)
        #expect(archiv.runde?.karte?.id == "technik-3-modell-v1")
        try beantworten(.fachrunde(.technik))
        #expect(heft.fachmerkliste.map(\.id) == ["technik-3-modell-v2"])
        heft.anwenden(.profil(.bern, 3))
        #expect(heft.fachmerkliste.isEmpty)
        #expect(heft.anwenden(.fachwiederholen) == false)
        #expect(heft.anwenden(.kompass("technik-3-modell-v2")) == false)
        heft.anwenden(.profil(.luzern, 3))
        try #require(heft.anwenden(.fachwiederholen) == true)
        #expect(heft.runde?.karten.map(\.id) == ["technik-3-modell-v2"])
        let karte = try #require(heft.runde?.karte)
        heft.anwenden(.wählen(karte.richtig))
        heft.anwenden(.prüfen)
        #expect(heft.fachmerkliste.isEmpty)
        #expect(heft.merkliste.map(\.id) == ["technik-3-modell-v1"])
    }

    @Test func fuenfNeueSpurenMitTextUndTon() throws {
        var aufnahmen = Set<Data>()
        for karte in ersatz where karte.fach == .musik || karte.id == "sport-5-rhythmus-v2" {
            let klang = try #require(Musikbeispiel.beispiel(id: karte.id))
            let wav = klang.wav
            #expect(!klang.spur.isEmpty && !klang.anleitung.isEmpty)
            #expect(aufnahmen.insert(wav).inserted)
            #expect((32_000...256_000).contains(wav.count - 44))
            #expect(String(decoding: wav.prefix(4), as: UTF8.self) == "RIFF")
            let spitze = wav.withUnsafeBytes { bytes in
                stride(from: 44, to: bytes.count, by: 2).reduce(0) { wert, offset in
                    let zahl = bytes.loadUnaligned(fromByteOffset: offset, as: Int16.self)
                    return max(wert, abs(Int(Int16(littleEndian: zahl))))
                }
            }
            #expect((1_000...24_000).contains(spitze))
        }
        #expect(aufnahmen.count == 5)
    }

    @Test func alleVersucheMitGegenbeispielUndMehrerenPasswegen() throws {
        var aufträge = Set<String>()
        for karte in ersatz {
            #expect(Fachversuch.für(karte.id, teil: .verstehen) == nil)
            for teil in [Lernseite.Teil.mitmachen, .selbst] {
                let v = try #require(Fachversuch.für(karte.id, teil: teil))
                #expect(aufträge.insert(v.auftrag).inserted)
                #expect(v.prüfen([:]) == .offen)
                var pläne = [[Int: Int]()]
                for (i, feld) in v.felder.enumerated() {
                    #expect(Set(feld.auswahl).count == feld.auswahl.count)
                    pläne = pläne.flatMap { plan in
                        feld.auswahl.indices.map { j in
                            var neu = plan
                            neu[i] = j
                            return neu
                        }
                    }
                }
                var treffer = 0
                for plan in pläne {
                    switch v.prüfen(plan) {
                    case .offen: Issue.record("Vollständiger Plan ohne Prüfung")
                    case .überdenken(let i): #expect(v.felder.indices.contains(i))
                    case .passend(let grund):
                        #expect(!grund.isEmpty)
                        treffer += 1
                    }
                }
                #expect(treffer > 0 && treffer < pläne.count)
                var ungültig = try #require(pläne.first)
                ungültig[0] = -1
                #expect(v.prüfen(ungültig) == .offen)
                if karte.id == "sport-6-teilung-v2" {
                    #expect(treffer == 2)
                    for plan in [[0: 0, 1: 1], [0: 1, 1: 0]] {
                        guard case .passend = v.prüfen(plan) else {
                            Issue.record("Zweiter freier Passweg fehlt")
                            continue
                        }
                    }
                }
            }
        }
        #expect(aufträge.count == 50)
        #expect(Fachversuch.für("sport-6-teilung-v1", teil: .selbst) == nil)
    }
}
