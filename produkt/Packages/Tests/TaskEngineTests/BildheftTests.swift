import Foundation
import Testing
@testable import TaskEngine

struct BildheftTests {
    private let ort = Bildheft.Ort(.luzern, 1)

    private func aktion(_ h: Lernreise, _ zug: Bildheft.Zug) -> Lernreise.Aktion {
        .bildwegV1(h.kanton, h.stufe, h.bildheft.revision, zug)
    }

    private func ausführen(_ h: inout Lernreise, _ zug: Bildheft.Zug, zeit: Int64 = 80) throws {
        let neu = aktion(h, zug)
        try #require(h.anwenden(neu, zeit: zeit) == true)
        let nachher = h
        #expect(h.anwenden(neu, zeit: zeit) == false && h == nachher)
    }

    private func ablehnen(_ h: inout Lernreise, _ züge: [Bildheft.Zug]) {
        for zug in züge {
            let vorher = h
            let neu = aktion(h, zug)
            #expect(h.anwenden(neu, zeit: 100) == false)
            #expect(h == vorher)
        }
    }


    @Test func satzwahlImHeftNachJedemSchrittUndBeimWiederholen() throws {
        let basis = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: basis) }
        #expect(throws: Reisespeicher.Fehler.profil) {
            try Reisespeicher(basis: basis, profileID: "dachs") { $0.base64EncodedString() }
        }
        func speicher() throws -> Reisespeicher {
            try Reisespeicher(basis: basis, profileID: "hase") { $0.base64EncodedString() }
        }
        var h = Lernreise()
        for zug in [Bildheft.Zug.starten(0, .satz(.deutsch)), .hilfe, .vorlesen, .wählen(2),
                    .prüfen, .weiter, .auslassen, .auslassen, .auslassen, .auslassen, .auslassen] {
            let alt = h
            try ausführen(&h, zug)
            try speicher().speichern(h, nach: alt)
            let neu = try speicher().laden()
            #expect(neu == h && neu.bericht() == h.bericht())
            h = neu
        }
        let k = try #require(h.bildheft.runde(ort)?.karte)
        #expect(k.wiederholt && k.motiv.id == "katze")
        #expect(k.vorlage == "Hinter der Tür höre ich ein leises Miau.")
        #expect(h.bildheft.runde(ort)?.umfang == 7 && h.bildheft.einträge.count == 1)
        #expect(h.verlauf.isEmpty && h.zieljournal.belege.isEmpty)
        try speicher().löschen(h)
        #expect(try speicher().laden() == Lernreise())
    }

    @Test func keineSatzaufgabeInFremderSpracheUndKeinVermischterFortschritt() throws {
        var h = Lernreise()
        ablehnen(&h, [.starten(0, .satz(.englisch)), .starten(0, .satz(.franzoesisch)), .starten(0, .satz(.mathematik))])
        #expect(h.anwenden(.profil(.luzern, 3), zeit: 1) == true)
        ablehnen(&h, [.starten(1, .satz(.franzoesisch))])
        try ausführen(&h, .starten(0, .satz(.englisch)))
        try ausführen(&h, .hilfe)
        try ausführen(&h, .wählen(1))
        let vorher = try #require(h.bildheft.runde(.init(.luzern, 3)))
        #expect(vorher.karte?.vorlage == "I purr on your lap.")
        #expect(h.anwenden(.profil(.bern, 3), zeit: 90) == true)
        ablehnen(&h, [.starten(1, .satz(.englisch)), .prüfen])
        try ausführen(&h, .starten(0, .satz(.franzoesisch)), zeit: 100)
        let bern = try #require(h.bildheft.runde(.init(.bern, 3)))
        #expect(bern.karte?.vorlage == "Je ronronne sur tes genoux.")
        #expect(!bern.hilfe && bern.wahl == nil && h.bildheft.einträge.isEmpty)
        #expect(h.bildheft.runde(.init(.luzern, 3)) == vorher)
    }

    @Test func nurBestaetigteWahlWirdInDerSatzrundeBerichtet() throws {
        var h = Lernreise()
        try ausführen(&h, .starten(0, .satz(.deutsch)))
        try ausführen(&h, .wählen(1))
        #expect(!h.bericht().contains("Ich schnurre auf deinem Schoss."))
        try ausführen(&h, .wählen(0))
        try ausführen(&h, .prüfen)
        let vor = h.bericht()
        #expect(vor.contains("Satz und Bild") && vor.contains("kein Hörverständnis"))
        let k = try #require(h.bildheft.einträge.first?.karte.bildsatz)
        var übung = Satzstreifen(k)
        for teil in k.teile {
            let i = try #require(übung.auswahl.firstIndex(of: teil))
            übung.tun(.anfügen(i))
        }
        übung.tun(.prüfen)
        #expect(übung.fertig && vor == h.bericht())
        #expect(h.bildheft.einträge.count == 1 && h.bildheft.runde(ort)?.umfang == 6)
        ablehnen(&h, [.vorlesen, .hilfe, .wählen(1), .prüfen])
    }

    @Test func alteUndNeueSpielartenGetrenntCodieren() throws {
        let bisher = #"{"wort":{"_0":"englisch"}}"#
        let decoder = JSONDecoder()
        let alt = try decoder.decode(Bildheft.Spiel.self, from: Data(bisher.utf8))
        #expect(alt == .wort(.englisch))
        for fach in [Reisefach.deutsch, .englisch, .franzoesisch] {
            let neu = Bildheft.Spiel.satz(fach)
            let daten = try JSONEncoder().encode(neu)
            let gelesen = try decoder.decode(Bildheft.Spiel.self, from: daten)
            #expect(gelesen == neu && gelesen != .wort(fach) && gelesen.sprache == fach)
        }
    }

    @Test func keineVerwechslungVonProfilSpracheGruppeKlasseUndAktiverSpielrunde() throws {
        var h = Lernreise()
        ablehnen(&h, [.wählen(0), .hilfe, .vorlesen, .prüfen, .weiter, .auslassen, .schliessen,
                      .starten(-1, .paar), .starten(8, .reihe), .starten(0, .wort(.englisch)),
                      .starten(1, .wort(.franzoesisch)), .starten(0, .wort(.mathematik))])
        #expect(h.anwenden(.bildwegV1(.bern, 1, 0, .starten(0, .paar)), zeit: 2) == false)
        #expect(h.anwenden(.bildwegV1(.luzern, 3, 0, .starten(0, .paar)), zeit: 3) == false)
        #expect(h.anwenden(.bildwegV1(.luzern, 1, Int.max, .starten(0, .paar)), zeit: 4) == false)
        #expect(h.anwenden(.bildwegV1(.luzern, 1, 0, .starten(0, .paar)), zeit: -1) == false)
        #expect(h == Lernreise())
        try ausführen(&h, .starten(0, .paar))
        try ausführen(&h, .wählen(2))
        let luzern = try #require(h.bildheft.runde(ort))
        try #require(h.anwenden(.profil(.bern, 3), zeit: 82) == true)
        ablehnen(&h, [.wählen(1), .starten(0, .wort(.englisch))])
        try ausführen(&h, .starten(0, .wort(.franzoesisch)))
        try ausführen(&h, .hilfe)
        let bern = try #require(h.bildheft.runde(.init(.bern, 3)))
        #expect(bern.hilfe && bern.wahl == nil && bern.spiel.sprache == .franzoesisch)
        #expect(h.bildheft.runde(ort) == luzern)
        try #require(h.anwenden(.profil(.luzern, 1), zeit: 85) == true)
        try #require(h.anwenden(.fachrunde(.deutsch), zeit: 90) == true)
        ablehnen(&h, [.schliessen, .prüfen, .hilfe])
        #expect(h.bildheft.runde(ort) == luzern)
        #expect(h.bildheft.runde(.init(.bern, 3)) == bern)
    }

    @Test func hilfeWahlAuslassenUndKorrekturOhneHeimlicheAbgabe() throws {
        var h = Lernreise()
        try ausführen(&h, .starten(5, .menge))
        ablehnen(&h, [.starten(3, .reihe), .weiter, .prüfen, .wählen(-1), .wählen(3), .wählen(Int.max)])
        let k = try #require(h.bildheft.runde(ort)?.karte)
        try ausführen(&h, .hilfe)
        try ausführen(&h, .vorlesen)
        try ausführen(&h, .wählen((k.richtig + 1) % 3))
        try ausführen(&h, .wählen(k.richtig))
        ablehnen(&h, [.wählen(k.richtig), .hilfe, .vorlesen, .weiter])
        #expect(h.bildheft.einträge.isEmpty)
        #expect(!h.bericht().contains("bild-v1-"))
        try ausführen(&h, .auslassen)
        let r = try #require(h.bildheft.runde(ort))
        #expect(r.position == 1 && r.ausgelassen == 1 && r.umfang == 6)
        #expect(!r.vorlesen && !r.hilfe && r.wahl == nil && r.abgabe == nil && r.antworten.isEmpty)
        #expect(h.bildheft.einträge.isEmpty)
        try ausführen(&h, .schliessen)
        #expect(h.bildheft.runde(ort) == nil && h.bildheft.einträge.isEmpty)
    }

    @Test func genauEineNachrundeFuerHilfeUndFehlerKeineStrafeFuerTonOderPause() throws {
        var h = Lernreise()
        try ausführen(&h, .starten(4, .wort(.deutsch)))
        var nachfragen = [Bildheft.Karte]()
        for i in 0..<6 {
            let k = try #require(h.bildheft.runde(ort)?.karte)
            if i == 0 { try ausführen(&h, .vorlesen) }
            if i == 1 { try ausführen(&h, .hilfe) }
            if i == 1 || i == 3 { nachfragen.append(k) }
            try ausführen(&h, .wählen(i == 3 ? (k.richtig + 1) % 3 : k.richtig))
            try ausführen(&h, .prüfen, zeit: i == 0 ? 0 : 100)
            ablehnen(&h, [.hilfe, .vorlesen, .wählen(2), .prüfen, .auslassen])
            let e = try #require(h.bildheft.einträge.last)
            #expect(e.vorlesen == (i == 0) && e.hilfe == (i == 1) && e.passt == (i != 3))
            try ausführen(&h, .weiter)
        }
        for k in nachfragen {
            let r = try #require(h.bildheft.runde(ort))
            let neu = try #require(r.karte)
            #expect(r.umfang == 8 && r.zweiterDurchgang && neu.wiederholt)
            #expect(k.motiv == neu.motiv && k.richtig != neu.richtig && !r.hilfe && !r.vorlesen)
            try ausführen(&h, .hilfe)
            try ausführen(&h, .wählen((neu.richtig + 2) % 3))
            try ausführen(&h, .prüfen)
            try ausführen(&h, .weiter)
        }
        let ende = try #require(h.bildheft.runde(ort))
        #expect(ende.fertig && ende.umfang == 8 && ende.karte == nil && ende.antworten.count == 8)
        ablehnen(&h, [.hilfe, .vorlesen, .wählen(2), .prüfen, .weiter, .auslassen])
        try ausführen(&h, .schliessen)
        #expect(h.bildheft.einträge == ende.antworten && h.verlauf.isEmpty && h.zieljournal.belege.isEmpty)
        let bericht = h.bericht()
        for s in ["Zeit offen", "Ton angefordert", "Hilfe geöffnet", "Zweiter Durchgang",
                  "weder selbstständiges Lesen noch freies Benennen"] {
            #expect(bericht.contains(s))
        }
        #expect(!bericht.contains("Noch keine bestätigten Antworten."))
    }

    @Test func neuLadenNachJedemSchrittZweiFensterUndLoeschenEinesBildprofils() throws {
        let basis = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: basis) }
        func speicher(_ id: String) throws -> Reisespeicher {
            try Reisespeicher(basis: basis, profileID: id) { $0.base64EncodedString() }
        }
        let a = try speicher("hase"), b = try speicher("vogel")
        var zweites = Lernreise()
        try ausführen(&zweites, .starten(7, .rätsel))
        try b.speichern(zweites, nach: Lernreise())
        var h = Lernreise()
        for zug in [Bildheft.Zug.starten(2, .reihe), .hilfe, .vorlesen, .wählen(1), .wählen(0),
                    .prüfen, .weiter, .auslassen, .wählen(2), .prüfen, .weiter] {
            let alt = h
            try ausführen(&h, zug)
            try a.speichern(h, nach: alt)
            let neu = try speicher("hase").laden()
            #expect(neu == h)
            #expect(neu.bildheft.runde(ort)?.karte == h.bildheft.runde(ort)?.karte)
            #expect(neu.bericht() == h.bericht())
            h = neu
        }
        let alt = h
        var konflikt = h
        try ausführen(&h, .wählen(0))
        try ausführen(&konflikt, .wählen(1))
        try a.speichern(h, nach: alt)
        #expect(throws: Reisespeicher.Fehler.geändert) { try a.speichern(konflikt, nach: alt) }
        #expect(try a.laden() == h)
        #expect(throws: Reisespeicher.Fehler.geändert) { try a.löschen(alt) }
        #expect(try a.laden() == h)
        try a.löschen(h)
        #expect(try speicher("hase").laden() == Lernreise())
        #expect(try b.laden() == zweites)
    }

    @Test func bildhinweiseSindVonMerkmalenUndWortlautGetrennt() {
        let texte = Set(Bildwort.alle.map(\.bildhinweis))
        #expect(texte.count == 48 && !texte.contains(""))
        #expect(texte.isDisjoint(with: Bildwort.alle.map(\.merkmal)))
        for bild in Bildwort.alle {
            #expect(bild.bildhinweis.count <= 98)
            #expect(!bild.bildhinweis.contains(bild.wort))
        }
    }

    @Test func mengenberichtNenntDasSichtbareMotivUndBewahrtDasErste() throws {
        var h = Lernreise()
        try ausführen(&h, .starten(0, .menge))
        let k = try #require(h.bildheft.runde(ort)?.karte)
        try ausführen(&h, .wählen((k.richtig + 1) % 3))
        try ausführen(&h, .prüfen)
        try ausführen(&h, .weiter)
        for _ in 0..<5 { try ausführen(&h, .auslassen) }
        let zweite = try #require(h.bildheft.runde(ort)?.karte)
        let sichtbar = zweite.auswahl[zweite.richtig].bild
        #expect(k.motiv != sichtbar && zweite.punkte == k.punkte)
        try ausführen(&h, .wählen(zweite.richtig))
        try ausführen(&h, .prüfen)
        let bericht = try #require(h.bildheft.einträge.last?.bericht)
        #expect(bericht.contains("bild-v1-" + sichtbar.id))
        #expect(bericht.contains("Zuerst gezeigt · " + k.motiv.wort))
        #expect(!bericht.contains("bild-v1-" + k.motiv.id))
    }

    /// Alle Gruppen, alle 30 Anordnungen, beide Durchgänge und alle
    /// drei Wahlen. Die Fehlerbilder werden aus den Zeilen nachgezählt.
    @Test func jederPunktBekommtHoechstensEinBild() throws {
        var fälle = 0, fehler = 0
        var häufigkeit = [Int: Int]()
        for gruppe in Bildwort.gruppen.indices {
            var heft = Bildheft()
            func spiele(_ zug: Bildheft.Zug) throws {
                let revision = heft.revision
                let ok = heft.anwenden(zug, revision: revision, ort: ort, zeit: 80)
                try #require(ok)
            }
            for _ in 0..<30 {
                try spiele(.starten(gruppe, .menge))
                for nr in 0..<12 {
                    let k = try #require(heft.runde(ort)?.karte)
                    #expect(k.wiederholt == (nr >= 6))
                    for i in k.auswahl.indices {
                        let vergleich = Bildheft.Eintrag(ort: ort, karte: k, wahl: i, hilfe: false, vorlesen: false, zeit: 80)
                        let zeilen = vergleich.paare
                        let gewählt = k.auswahl[i].anzahl
                        let punkte = zeilen.filter { $0 != .bildAllein }.count
                        let bilder = zeilen.filter { $0 != .punktAllein }.count
                        #expect(punkte == k.punkte && bilder == gewählt)
                        #expect(zeilen.count == max(punkte, bilder))
                        #expect(zeilen.prefix(min(punkte, bilder)).allSatisfy { $0 == .zusammen })
                        #expect(vergleich.passt == (punkte == bilder))
                        häufigkeit[punkte * 10 + bilder, default: 0] += 1
                        fälle += 1
                        let grund = vergleich.erklärung
                        if punkte == bilder {
                            #expect(grund == k.grund)
                        } else {
                            fehler += 1
                            #expect(!grund.contains("Beide Gruppen"))
                            #expect(grund.contains(punkte == 1 ? "Ein Punkt" : "\(punkte) Punkte"))
                            #expect(grund.contains(bilder == 1 ? "ein Bild" : "\(bilder) Bilder"))
                            switch punkte - bilder {
                            case 1: #expect(grund.contains("Einem Punkt fehlt ein Bild."))
                            case 2: #expect(grund.contains("2 Punkten fehlt noch je ein Bild."))
                            case -1: #expect(grund.contains("Ein Bild bleibt übrig."))
                            case -2: #expect(grund.contains("2 Bilder bleiben übrig."))
                            default: Issue.record("Unerwarteter Zählabstand")
                            }
                        }
                    }
                    try spiele(.wählen((k.richtig + 1) % 3))
                    try spiele(.prüfen)
                    try spiele(.weiter)
                }
                try spiele(.schliessen)
            }
        }
        #expect(fälle == 8_640 && fehler == 5_760)
        #expect(häufigkeit.count == 18 && Set(häufigkeit.values) == [480])
    }

    @Test func eigeneWahlBleibtBisZumPruefenUnbewertetUndWirdDanachVerglichen() throws {
        var h = Lernreise()
        try ausführen(&h, .starten(0, .menge))
        try ausführen(&h, .wählen(1))
        #expect(h.bildheft.runde(ort)?.abgabe == nil && h.bildheft.einträge.isEmpty)
        try ausführen(&h, .wählen(2))
        try ausführen(&h, .prüfen)
        let e = try #require(h.bildheft.runde(ort)?.abgabe)
        #expect(e.erklärung.contains("4 Punkte und 5 Bilder. Ein Bild bleibt übrig."))
        #expect(e.paare == [.zusammen, .zusammen, .zusammen, .zusammen, .bildAllein])
        #expect(e.paare.last?.beschreibung == "Ein Bild ohne Punkt")
        try ausführen(&h, .weiter)
        for _ in 0..<5 { try ausführen(&h, .auslassen) }
        let k = try #require(h.bildheft.runde(ort)?.karte)
        #expect(k.wiederholt && k.punkte == 4 && k.richtig == 1 && k.auswahl[1].bild != e.karte.motiv)
        try ausführen(&h, .wählen(k.richtig))
        try ausführen(&h, .prüfen)
        #expect(h.bildheft.einträge.first == e)
        #expect(h.bildheft.einträge.last?.paare == Array(repeating: .zusammen, count: 4))
    }

    @Test func vergleicheZweiMerkmaleInAllenBildsprachen() throws {
        let stelle = Bildheft.Ort(.bern, 6)
        let spiele: [Bildheft.Spiel] = [.wort(.deutsch), .wort(.englisch), .wort(.franzoesisch), .paar, .rätsel, .reihe]
        for spiel in spiele {
            for gruppe in Bildwort.gruppen.indices {
                var heft = Bildheft()
                let gestartet = heft.anwenden(.starten(gruppe, spiel), revision: 0, ort: stelle, zeit: 80)
                try #require(gestartet)
                for _ in 0..<6 {
                    let k = try #require(heft.runde(stelle)?.karte)
                    for i in k.auswahl.indices {
                        let e = Bildheft.Eintrag(ort: stelle, karte: k, wahl: i, hilfe: false, vorlesen: false, zeit: 80)
                        #expect(e.paare.isEmpty)
                        let text = e.erklärung
                        if e.passt { #expect(text == k.grund) }
                        else {
                            let bild = k.auswahl[i].bild
                            #expect(text.contains(bild.wort) && text.contains(k.motiv.wort))
                            if spiel == .reihe {
                                #expect(k.folge[k.folge.count % k.takt] == k.motiv)
                                #expect(text.contains(k.grund))
                            } else {
                                #expect(text.contains(bild.merkmal) && text.contains(k.motiv.merkmal))
                            }
                            if case .wort(let sprache) = spiel {
                                #expect(k.vorlage == k.motiv.name(sprache) && bild.name(sprache) != k.vorlage)
                            }
                        }
                    }
                    let revision = heft.revision
                    let weiter = heft.anwenden(.auslassen, revision: revision, ort: stelle, zeit: 80)
                    try #require(weiter)
                }
            }
        }
    }

    @Test func berichtNenntBeiAbweichendemSatzbildNurDieTatsaechlicheWahl() throws {
        var h = Lernreise()
        try ausführen(&h, .starten(0, .satz(.deutsch)))
        try ausführen(&h, .wählen(1))
        try ausführen(&h, .prüfen)
        let e = try #require(h.bildheft.einträge.first)
        #expect(!e.passt && e.bericht.contains("Diese Wahl passte noch nicht."))
        #expect(e.bericht.contains("Bild zum Satz ausgewählt.") && e.bericht.contains("kein Hörverständnis"))
        #expect(!e.bericht.contains("Satz und Bild zugeordnet."))
        #expect(e.erklärung.contains("bellt") && e.erklärung.contains("schnurrt"))
    }
}
