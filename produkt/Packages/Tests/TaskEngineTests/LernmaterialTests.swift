import Foundation
import Testing
import TaskEngine

struct LernmaterialTests {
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
        var sätze = Set<String>()
        for fach in [Reisefach.englisch, .franzoesisch] {
            let ort = fach == .englisch ? Reisekanton.luzern : Reisekanton.bern
            for stufe in 3...6 {
                for l in Lernmaterial.themen(fach: fach, stufe: stufe, kanton: ort) {
                    let satz = try #require(Sprachbeispiel.beispiel(id: l.id))
                    #expect(sätze.insert(satz.original).inserted)
                    #expect(!satz.deutsch.isEmpty && satz.original != satz.deutsch)
                    #expect(satz.original != l.versuchen && satz.original != l.anwenden)
                }
            }
        }
        #expect(sätze.count == 48)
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
