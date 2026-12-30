import Foundation
import Testing
import TaskEngine

struct LernmaterialTests {
    @Test func hoerwahlLehntFremdeKlassenAb() {
        for ort in Reisekanton.allCases {
            for stufe in [Int.min, -1, 0, 7, Int.max] {
                #expect(Hörwahl(kanton: ort, stufe: stufe) == nil)
            }
        }
    }

    @Test func hoerwahlFolgtJedemProfil() throws {
        var wege = 0
        var gesehen: Set<String> = []
        for ort in Reisekanton.allCases {
            var lokal: Set<String> = []
            for klasse in 1...6 {
                var wahl = try #require(Hörwahl(kanton: ort, stufe: klasse))
                let fächer = ort.fächer(stufe: klasse)
                #expect(wahl.anzahl == fächer.count)
                for (i, fach) in fächer.enumerated() {
                    #expect(wahl.fach == fach && wahl.nummer == i + 1)
                    #expect(wahl.name == fach.titel && wahl.eintrag == nil)
                    wahl.gehe(.insFach)
                    let liste = Lernmaterial.fachthemen(fach: fach, stufe: klasse, kanton: ort)
                    #expect(wahl.anzahl == liste.count)
                    var nummer = 0
                    for (j, lektion) in liste.sorted(by: { $0.id < $1.id }).enumerated() {
                        let eintrag = try #require(wahl.eintrag)
                        #expect(eintrag.lektion == lektion && wahl.nummer == j + 1)
                        #expect(eintrag.nummer > nummer)
                        nummer = eintrag.nummer
                        #expect(lokal.insert(eintrag.id).inserted)
                        gesehen.insert(eintrag.id)
                        wahl.gehe(.weiter)
                    }
                    #expect(wahl.nummer == 1)
                    wahl.gehe(.zuDenFächern)
                    wahl.gehe(.weiter)
                    wege += 1
                }
                #expect(wahl.fach == .mathematik && wahl.nummer == 1)
            }
            #expect(lokal.count == 378)
        }
        #expect(wege == 120 && gesehen.count == 390)
    }

    @Test func hoerwahlKurznamenOhneAufgaben() throws {
        let geschützt = [
            "informatik-5-fehler-v1": "Befehle zählen",
            "musik-5-begriffe-v2": "Zwei Tonfolgen vergleichen",
            "technik-2-verbinden-v1": "Zwei Stoffteile verbinden",
            "sport-4-vertiefung-duett-v1": "Zwei Gruppen tanzen",
            "franzoesisch-6-verneinung-v1": "Eine Zugmeldung verstehen",
            "musik-1-klang-v1": "Ein Ton verklingt",
            "nmg-2-vertiefung-wind-v1": "Das Windrad",
            "bne-2-tausch-v1": "Das ausgeliehene Buch"
        ]
        var geprüft = Set<String>()
        for klasse in 1...6 {
            for ort in Reisekanton.allCases {
                var wahl = try #require(Hörwahl(kanton: ort, stufe: klasse))
                for _ in 0..<wahl.anzahl {
                    wahl.gehe(.insFach)
                    var namen: Set<String> = []
                    for _ in 0..<wahl.anzahl {
                        let e = try #require(wahl.eintrag)
                        if let neutral = geschützt[e.id] {
                            #expect(wahl.name == neutral)
                            geprüft.insert(e.id)
                        }
                        #expect(namen.insert(wahl.name).inserted)
                        #expect(wahl.name != e.code && (5...38).contains(wahl.name.count))
                        #expect(wahl.name.allSatisfy { $0.isLetter || $0 == " " })
                        #expect(wahl.ansage == "\(wahl.name). Thema \(wahl.nummer) von \(wahl.anzahl). Mit den Pfeilen blätterst du. Das Buch öffnet die Lernseite.")
                        #expect(!wahl.ansage.contains(e.frage))
                        wahl.gehe(.weiter)
                    }
                    wahl.gehe(.zuDenFächern)
                    wahl.gehe(.weiter)
                }
            }
        }
        #expect(geprüft == Set(geschützt.keys))
    }

    @Test func hoerwahlErklaertDenEinstieg() throws {
        var wahl = try #require(Hörwahl(kanton: .luzern, stufe: 1))
        #expect(wahl.ansage == "Mathematik. Fach 1 von 9. Mit den Pfeilen blätterst du. Mit dem Ordner hörst du die Themen.")
        wahl.gehe(.weiter)
        #expect(wahl.name == "Deutsch")
        wahl.gehe(.insFach)
        #expect(wahl.name == "Laute am Wortanfang")
        wahl.gehe(.weiter)
        #expect(wahl.name == "Einen Satz lesen")
        #expect(wahl.eintrag?.code == "Heft 1 Frage 9")
    }

    @Test func hoerwahlBlaettertRueckwaertsAufBeidenEbenen() throws {
        var wahl = try #require(Hörwahl(kanton: .bern, stufe: 6))
        wahl.gehe(.zurück)
        #expect(wahl.fach == .bne && wahl.nummer == 11)
        wahl.gehe(.insFach)
        let erste = wahl.eintrag
        wahl.gehe(.zurück)
        #expect(wahl.nummer == 6 && wahl.eintrag != erste)
        wahl.gehe(.weiter)
        #expect(wahl.eintrag == erste)
        wahl.gehe(.zuDenFächern)
        #expect(wahl.fach == .bne && wahl.eintrag == nil)
        wahl.gehe(.weiter)
        #expect(wahl.fach == .mathematik)
    }

    @Test func hoerwahlKeineDoppelteVertiefung() throws {
        var wahl = try #require(Hörwahl(kanton: .bern, stufe: 2))
        let abgelehnt = wahl.gehe(.zuDenFächern)
        #expect(!abgelehnt && wahl.nummer == 1)
        wahl.gehe(.insFach)
        let erste = wahl.eintrag
        wahl.gehe(.weiter)
        let zweite = wahl.eintrag
        let doppelt = wahl.gehe(.insFach)
        #expect(!doppelt && wahl.eintrag == zweite && erste != zweite)
        wahl.gehe(.zuDenFächern)
        wahl.gehe(.insFach)
        #expect(wahl.eintrag == erste)
    }

    @Test func hoerwahlFarbenVerratenKeineWortfolge() throws {
        for ort in Reisekanton.allCases {
            var wahl = try #require(Hörwahl(kanton: ort, stufe: 3))
            wahl.gehe(.weiter)
            wahl.gehe(.weiter)
            #expect(wahl.fach == (ort == .luzern ? .englisch : .franzoesisch))
            wahl.gehe(.insFach)
            if ort == .bern { for _ in 0..<3 { wahl.gehe(.weiter) } }
            let e = try #require(wahl.eintrag)
            #expect(e.id == wahl.fach.rawValue + "-3-farbe-v1")
            #expect(wahl.name == "Farben und Dinge")
            #expect(!wahl.ansage.contains(e.lektion.titel))
        }
    }

    @Test func hoerwahlZurueckZurWahlOhneVeraenderungAmHeft() throws {
        var wahl = try #require(Hörwahl(kanton: .luzern, stufe: 4))
        wahl.gehe(.insFach)
        wahl.gehe(.weiter)
        let offen = wahl
        wahl.gehe(.zuDenFächern)
        wahl.gehe(.weiter)
        wahl.gehe(.insFach)
        #expect(wahl.eintrag?.lektion.fach == .deutsch)
        #expect(offen.eintrag?.lektion.fach == .mathematik)
        #expect(offen.eintrag?.code == "Heft 4 Frage 2")
    }

    @Test func jedesAngebotHatGrundlagenUndVertiefung() {
        var alle = Set<String>()
        var aktiv = 0
        for kanton in Reisekanton.allCases {
            var vorhanden = Set<String>()
            for stufe in 0...7 {
                for fach in Reisefach.allCases {
                    let liste = Lernmaterial.themen(fach: fach, stufe: stufe, kanton: kanton)
                    guard kanton.fächer(stufe: stufe).contains(fach) else {
                        #expect(liste.isEmpty)
                        continue
                    }
                    aktiv += 1
                    #expect(liste.count >= 6)
                    #expect(liste.filter { !$0.aufbau }.count >= 3)
                    #expect(liste.filter(\.aufbau).count >= 2)
                    #expect(liste.allSatisfy { $0.fach == fach && $0.stufe == stufe })
                    #expect(Set(liste.map(\.titel)).count == liste.count)
                    for l in liste {
                        #expect(vorhanden.insert(l.id).inserted)
                        guard alle.insert(l.id).inserted else { continue }
                        let texte = [l.titel, l.wissen, l.beispiel, l.versuchen, l.tipp, l.schritt, l.lösung, l.anwenden, l.vergleich]
                        #expect(texte.allSatisfy { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty })
                        #expect(Set(texte).count == texte.count, "\(l.id)")
                    }
                }
            }
            #expect(vorhanden.count == 378)
        }
        #expect(aktiv == 120)
        #expect(alle.count == 390)
    }

    @Test func alleFestenKartenUndFruehereFassungen() throws {
        let karten = ReiseKarten.alle + ReiseVertiefung.aktuell
        #expect(karten.count == 276)
        for karte in karten {
            let l = try #require(Lernmaterial.zurKarte(karte))
            #expect(l.id == karte.id)
            #expect(l.aufbau == karte.id.contains("-vertiefung-"))
            #expect(l.versuchen != karte.frage)
            #expect(l.anwenden != karte.frage)
            for kanton in Reisekanton.allCases where kanton.fächer(stufe: l.stufe).contains(l.fach) {
                #expect(Lernmaterial.themen(fach: l.fach, stufe: l.stufe, kanton: kanton).contains(l))
            }
        }
        for (alt, neu) in zip(ReiseVertiefung.alle, ReiseVertiefung.aktuell) {
            #expect(Lernmaterial.zurKarte(alt) == Lernmaterial.zurKarte(neu))
        }
    }

    @Test func rechnenAuchBeiAelterenSpielstaenden() throws {
        var alle = Set<String>()
        var heute = Set<String>()
        for stufe in 1...6 {
            let gebiete = Lernmaterial.themen(fach: .mathematik, stufe: stufe, kanton: .luzern)
            heute.formUnion(gebiete.filter { !$0.aufbau }.map(\.id))
            for seed in Array(UInt64(0)..<128) + [UInt64.max] {
                let karte = try #require(ReiseMathe.karte(stufe: stufe, seed: seed))
                let l = try #require(Lernmaterial.zurKarte(karte))
                #expect(l.fach == .mathematik && l.stufe == stufe)
                alle.insert(l.id)
            }
        }
        #expect(alle.count == 52)
        #expect(heute.count == 42)
        #expect(heute.isSubset(of: alle))
        let karte = try #require(ReiseMathe.karte(stufe: 1, seed: 0))
        let l = try #require(Lernmaterial.zurKarte(karte))
        #expect(l.id == "ma-1-summe")
        #expect(l.sprechtext("2 + 8 = ?") == "2 plus 8 gleich wie viel?")
    }

    @Test func keineFremdeHilfeBeiUngueltigerZuordnung() {
        for id in ["", "ma-v1-1", "ma-v1-2-0", "ma-v1-1--2", "ma-v1-1-999999999999999999999", "deutsch-1-reim-v1"] {
            let karte = Reisekarte(id: id, fach: .mathematik, stufe: 1, frage: "?", antworten: ["a","b","c"],
                                   richtig: 0, tipp: "?", grund: "?")
            #expect(Lernmaterial.zurKarte(karte) == nil)
        }
    }

    @Test func vorlesenUndHilfenVerratenNichtsVorzeitig() throws {
        let l = try #require(Lernmaterial.themen(fach: .deutsch, stufe: 1, kanton: .bern).first)
        var seite = Lernseite()
        seite.aufdecken()
        #expect(seite.lesestoff(l) == [l.wissen, l.beispiel])
        seite.wechseln(.mitmachen)
        #expect(seite.lesestoff(l) == [l.versuchen])
        seite.aufdecken()
        #expect(seite.lesestoff(l) == [l.versuchen, l.tipp])
        seite.aufdecken()
        #expect(seite.lesestoff(l) == [l.versuchen, l.tipp, l.schritt])
        for _ in 0..<5 { seite.aufdecken() }
        #expect(seite.hilfen == 3)
        #expect(seite.lesestoff(l) == [l.versuchen, l.tipp, l.schritt, l.lösung])
        seite.wechseln(.selbst)
        #expect(seite.lesestoff(l) == [l.anwenden])
        seite.aufdecken()
        #expect(seite.lesestoff(l) == [l.anwenden, l.vergleich])
        seite.aufdecken()
        #expect(seite.lesestoff(l) == [l.anwenden])
        seite.aufdecken()
        seite.wechseln(.mitmachen)
        #expect(seite.hilfen == 0 && !seite.verglichen)
        seite.wechseln(.selbst)
        #expect(seite.lesestoff(l) == [l.anwenden])
    }

    @Test func mitTippUebenBleibtFreiwilligUndVeraendertDieWahlNicht() throws {
        var heft = Lernreise()
        try #require(heft.anwenden(.klassenmathe) == true)
        let karte = try #require(heft.runde?.karte)
        heft.anwenden(.wählen(karte.richtig))
        heft.anwenden(.tipp)
        let l = try #require(Lernmaterial.zurKarte(karte))
        var seite = Lernseite()
        seite.wechseln(.selbst)
        seite.aufdecken()
        #expect(seite.lesestoff(l).last == l.vergleich)
        #expect(heft.runde?.wahl == karte.richtig)
        #expect(heft.runde?.abgabe == nil && heft.verlauf.isEmpty)
        heft.anwenden(.prüfen)
        #expect(heft.runde?.abgabe?.passt == true)
        #expect(heft.merkliste.map(\.id) == [karte.id])
    }

    @Test func hoerbeispieleInBeidenFremdsprachenSindVollstaendig() throws {
        var sätze = Set<String>(), aufträge = Set<String>(), hinweise = Set<String>()
        for fach in [Reisefach.englisch, .franzoesisch] {
            let ort = fach == .englisch ? Reisekanton.luzern : Reisekanton.bern
            for stufe in 3...6 {
                for l in Lernmaterial.themen(fach: fach, stufe: stufe, kanton: ort) {
                    let satz = try #require(Sprachbeispiel.beispiel(id: l.id))
                    #expect(sätze.insert(satz.original).inserted)
                    #expect(aufträge.insert(satz.auftrag).inserted)
                    #expect(hinweise.insert(satz.hinweis).inserted)
                    #expect(satz.auftrag.hasSuffix("?") && satz.hinweis.hasSuffix("."))
                    for text in [satz.auftrag, satz.hinweis] {
                        #expect(!text.contains(satz.original) && !text.contains(satz.deutsch))
                        #expect((18...140).contains(text.count))
                    }
                    if l.id == "englisch-3-farbe-v1" {
                        #expect(l.beispiel.contains("A red ball") && l.beispiel.contains("A blue bag"))
                        #expect(satz.original.contains("a red ball") && satz.deutsch.contains("roter Ball"))
                        #expect(!satz.auftrag.contains("rot") && !satz.hinweis.contains("rot"))
                    }
                    if l.id == "franzoesisch-5-menge-v1" {
                        for wort in ["«Six» heisst sechs", "«seize» sechzehn", "«dix-sept» siebzehn"] {
                            #expect(l.wissen.contains(wort))
                        }
                        #expect(satz.original.contains("seize livres, six sacs et dix-sept crayons"))
                        #expect(satz.deutsch.contains("sechzehn Bücher, sechs Taschen und siebzehn Stifte"))
                        for zahl in ["sechs", "siebzehn", "seize", "dix-sept"] {
                            #expect(!satz.auftrag.contains(zahl) && !satz.hinweis.contains(zahl))
                        }
                    }
                    #expect(!satz.deutsch.isEmpty && satz.original != satz.deutsch)
                    #expect(satz.original != l.versuchen && satz.original != l.anwenden)
                }
            }
        }
        #expect(sätze.count == 48 && aufträge.count == 48 && hinweise.count == 48)
        #expect(Sprachbeispiel.beispiel(id: "deutsch-1-reim-v1") == nil)
    }

    @Test func zehnerAufloesenUndBuendelnBewahrtDieMenge() {
        var feld = Punktefeld()
        feld.setzen(5)
        for i in [2, 7, 13, 19] { feld.tippen(i) }
        #expect(feld.wert == 54)
        feld.auflösen()
        #expect(feld.wert == 54 && feld.zehner == 4 && feld.einer.count == 14)
        feld.auflösen()
        #expect(feld.wert == 54 && feld.zehner == 4)
        for i in feld.einer.sorted().prefix(9) { feld.tippen(i) }
        #expect(feld.wert == 45)
        feld.bündeln()
        #expect(feld.zehner == 4)
        for i in (0..<20).filter({ !feld.einer.contains($0) }).prefix(5) { feld.tippen(i) }
        feld.bündeln()
        #expect(feld.wert == 50 && feld.zehner == 5 && feld.einer.isEmpty)
        feld.tippen(-1)
        feld.tippen(20)
        feld.setzen(11)
        #expect(feld.wert == 50)
    }
}
