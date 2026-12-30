import Foundation
import Testing
@testable import TaskEngine

struct LektionsheftTests {

    private func zahlEinsetzen(_ n: Int, in r: inout Heftrechnung) {
        while r.möglich(.löschen) { r.ausführen(.löschen) }
        for z in String(n).compactMap(\.wholeNumberValue) { r.ausführen(.ziffer(z)) }
    }

    @Test func rechenpaareInAllenAktivenMathematiklektionenUndSonstNirgends() {
        for kanton in Reisekanton.allCases {
            var ids = Set<String>()
            var proKlasse = [Int]()
            for klasse in 1...6 {
                var anzahl = 0
                for fach in kanton.fächer(stufe: klasse) {
                    for e in Heftfrage.liste(kanton, stufe: klasse, fach: fach) {
                        let r = Heftrechnung.für(e.id)
                        if fach == .mathematik {
                            #expect(r?.id == e.id)
                            ids.insert(e.id)
                            anzahl += 1
                        } else { #expect(r == nil) }
                    }
                }
                proKlasse.append(anzahl)
            }
            #expect(proKlasse == [7, 8, 8, 7, 12, 12])
            #expect(ids.count == 54 && ids == Set(Heftrechnung.übungen.keys))
        }
        #expect(Heftrechnung.für("ma-9-test") == nil)
    }

    @Test func rechenwegeMitNachgerechnetenErgebnissenBeiderAufgaben() throws {
        let rechnungen: [(String, [Int])] = [
            ("ma-1-differenz", [10-4, 7-5]),
            ("ma-1-enten", [9-4, 6-2]),
            ("ma-1-ergänzen", [8-3, 10-6]),
            ("mathematik-1-paare-zusatz", [6-4, 8-5]),
            ("mathematik-1-zerlegen-zusatz", [9-7, 7-3]),
            ("ma-1-summe", [9+6, 7+5]),
            ("ma-1-doppelt", [2*6, 2*8]),
            ("ma-2-differenz", [15-8, 32-7]),
            ("ma-2-doppelt", [2*27, 2*35]),
            ("ma-2-reihen", [5*4, 3*7]),
            ("ma-2-summe", [37+8, 58+6]),
            ("ma-2-teilen", [24/4, 27/3]),
            ("mathematik-2-spiegel-zusatz", [2*4, 14/2]),
            ("mathematik-2-zehner-zusatz", [5*10+3, 80/10]),
            ("ma-2-ergänzen", [80-74, 100-87]),
            ("ma-3-differenz", [431-97, 684-198]),
            ("ma-3-ergänzen", [800-563, 603-479]),
            ("ma-3-geld", [500-365, 1000-760]),
            ("ma-3-reihen", [9*7, 8*6]),
            ("ma-3-teilen", [63/7, 72/9]),
            ("mathematik-3-balken-zusatz", [13-8, 7*2-4*2]),
            ("mathematik-3-raster-zusatz", [10-1, 5+4+1]),
            ("ma-3-summe", [5*100+7, 8*100+3*10]),
            ("ma-4-differenz", [913-698, 1000-748]),
            ("ma-4-geld", [475+285, 1000-325-490]),
            ("ma-4-reihen", [7*26, 12*18]),
            ("ma-4-summe", [998+57, 783+249]),
            ("ma-4-teilen", [432/8, 525/7]),
            ("mathematik-4-kombinieren-zusatz", [4*6, 3*2*5]),
            ("mathematik-4-schaetzen-zusatz", [500+300, 900-400]),
            ("ma-5-anteil", [45/5*3, 56/8*5]),
            ("ma-5-fläche", [9*7, 84/7]),
            ("ma-5-geld", [2000-1245, 5000-3890]),
            ("ma-5-mittelwert", [(5+8+14)/3, (11+13+16+8)/4]),
            ("ma-5-preise", [1250/5, 1680/8]),
            ("ma-5-reihen", [13*24, 18*32]),
            ("ma-5-teilen", [672/8, 864/9]),
            ("ma-5-uhr", [60-43+16, 60-55+60+8]),
            ("ma-5-umfang", [2*(13+6), 46/2-15]),
            ("mathematik-5-streifen-zusatz", [16/4*3, 15/3*2]),
            ("ma-5-ausgleich", [3*6/2, (28-8)/5]),
            ("mathematik-5-komma-zusatz", [90-84, 125+8]),
            ("ma-6-anteil", [960/8*3, 1500/5*3]),
            ("ma-6-ausgleich", [46+38-59, 96-27+13]),
            ("ma-6-fläche", [32*25, 24*18-6*5]),
            ("ma-6-geld", [10000-6325, 5000-1640-1895]),
            ("ma-6-mittelwert", [(12+14+19+23)/4, 5*18-15-20-14-19]),
            ("ma-6-preise", [42/6*11, 54*8/36]),
            ("ma-6-reihen", [39*26, 21*48]),
            ("ma-6-teilen", [1512/18, 2304/24]),
            ("ma-6-uhr", [2*60+60/4, 3*60/4+18]),
            ("ma-6-umfang", [2*(14+9), 2*(16+8)-2*(12+12)]),
            ("mathematik-6-daten-zusatz", [9, (10+16)/2]),
            ("mathematik-6-plaene-zusatz", [9*200/100, 750*100/2500]),
        ]
        #expect(Set(rechnungen.map { $0.0 }) == Set(Heftrechnung.übungen.keys))
        for (id, zahlen) in rechnungen {
            var r = try #require(Heftrechnung.für(id))
            for (i, z) in zahlen.enumerated() {
                #expect(r.nummer == i + 1 && r.eingabe.isEmpty && r.weg == nil)
                #expect(!r.hilfe && r.ersteAbgabe == nil && r.rückmeldung == nil)
                zahlEinsetzen(z, in: &r)
                #expect(r.eingabe == String(z))
                r.ausführen(.prüfen)
                #expect(r.stand == .passend && r.weg != nil && r.ersteAbgabe == z)
                #expect(r.möglich(.weiter) == (i == 0))
                if i == 0 { r.ausführen(.weiter) }
            }
        }
    }

    @Test func rechenwegeZeigenDiePassendeGegenfrageErstNachDemPruefen() throws {
        for (id, paar) in Heftrechnung.übungen {
            var r = try #require(Heftrechnung.für(id))
            for f in paar {
                zahlEinsetzen(f.vergleich, in: &r)
                #expect(r.rückmeldung == nil && r.schritt == nil && r.weg == nil)
                r.ausführen(.prüfen)
                #expect(r.stand == .nochmals && r.rückmeldung == f.hinweis)
                #expect(r.weg == nil && r.ersteAbgabe == f.vergleich)
                #expect(!r.möglich(.prüfen) && !r.möglich(.weiter))
                r.ausführen(.löschen)
                #expect(r.rückmeldung == nil && r.ersteAbgabe == f.vergleich)
                zahlEinsetzen(f.zahl, in: &r)
                r.ausführen(.prüfen)
                #expect(r.rückmeldung?.contains("neue Zahl") == true && r.weg == f.weg)
                #expect(r.ersteAbgabe == f.vergleich)
                r.ausführen(.weiter)
            }
        }
    }

    @Test func andereZahlFuehrtZuKeinerZuschreibung() throws {
        for (id, paar) in Heftrechnung.übungen {
            var r = try #require(Heftrechnung.für(id))
            for f in paar {
                let anders = try #require((0...2).first { $0 != f.zahl && $0 != f.vergleich })
                zahlEinsetzen(anders, in: &r)
                r.ausführen(.prüfen)
                #expect(r.rückmeldung?.contains("Menge oder Einheit") == true && r.weg == nil)
                r.ausführen(.schritt)
                #expect(r.schritt == f.schritt && r.weg == nil && r.stand == .nochmals)
                r.ausführen(.vorrechnen)
                #expect(r.stand == .gezeigt && r.weg == f.weg && r.ersteAbgabe == anders)
                r.ausführen(.weiter)
            }
        }
    }

    @Test func vorrechnenOhneAntwortIstKeineRichtigeAbgabe() throws {
        for id in Heftrechnung.übungen.keys {
            var r = try #require(Heftrechnung.für(id))
            for i in 1...2 {
                #expect(r.nummer == i && r.weg == nil && !r.möglich(.vorrechnen))
                r.ausführen(.schritt)
                #expect(r.hilfe && !r.möglich(.schritt) && r.weg == nil)
                r.ausführen(.vorrechnen)
                #expect(r.stand == .gezeigt && r.ersteAbgabe == nil && !r.offen)
                #expect(r.rückmeldung?.contains("geöffnet") == true)
                r.ausführen(.weiter)
            }
        }
    }

    @Test func schrittUndEigeneZahlBleibenVonDerZweitenAufgabeGetrennt() throws {
        for (id, paar) in Heftrechnung.übungen {
            var r = try #require(Heftrechnung.für(id))
            r.ausführen(.schritt)
            zahlEinsetzen(paar[0].zahl, in: &r)
            r.ausführen(.prüfen)
            #expect(r.rückmeldung?.contains("Schritt") == true)
            r.ausführen(.weiter)
            #expect(r.frage == paar[1].frage && !r.hilfe && r.schritt == nil)
            #expect(r.ersteAbgabe == nil && r.weg == nil && r.eingabe.isEmpty)
            let neu = try #require(Heftrechnung.für(id))
            #expect(neu.nummer == 1 && neu.weg == nil && neu.schritt == nil && neu.frage != r.frage)
        }
    }

    @Test func rechenwegeWeisenVorzeitigeOderDoppelteWechselAb() throws {
        var r = try #require(Heftrechnung.für("ma-1-differenz"))
        let start = r
        for a in [Heftrechnung.Aktion.weiter, .prüfen, .löschen, .vorrechnen, .ziffer(-1), .ziffer(10), .ziffer(Int.max)] {
            r.ausführen(a)
            #expect(r == start)
        }
        for z in [6, 2] {
            zahlEinsetzen(z, in: &r)
            r.ausführen(.prüfen)
            let fest = r
            for a in [Heftrechnung.Aktion.prüfen, .löschen, .ziffer(5), .vorrechnen, .schritt] {
                r.ausführen(a)
                #expect(r == fest)
            }
            r.ausführen(.weiter)
            if z == 2 { #expect(r == fest) }
        }
    }

    @Test func rechenwegeNullIstEineAntwortUndKeineLeereEingabe() throws {
        var r = try #require(Heftrechnung.für("ma-6-umfang"))
        r.ausführen(.schritt)
        r.ausführen(.vorrechnen)
        r.ausführen(.weiter)
        #expect(!r.möglich(.prüfen))
        r.ausführen(.ziffer(0))
        #expect(!r.möglich(.ziffer(1)) && r.möglich(.prüfen))
        r.ausführen(.prüfen)
        #expect(r.ersteAbgabe == 0 && r.stand == .passend)
    }

    @Test func rechenwegeZiffernlimitIstUnabhaengigVonDerAntwort() throws {
        for id in Heftrechnung.übungen.keys {
            var r = try #require(Heftrechnung.für(id))
            zahlEinsetzen(9876, in: &r)
            r.ausführen(.ziffer(3))
            #expect(r.eingabe == "9876" && !r.möglich(.ziffer(0)))
            r.ausführen(.löschen)
            r.ausführen(.ziffer(0))
            #expect(r.eingabe == "9870" && r.weg == nil)
        }
    }

    @Test func rechenpaareVerwerfenUnlesbareZeilenUndFehlendePartner() {
        let a = "ma-1-a|2|3|Wie viel ist eins und eins?|Zähle.|Nimm Finger.|Zwei."
        let b = "ma-1-a|3|4|Wie viel ist eins und zwei?|Zähle.|Nimm Finger.|Drei."
        #expect(Heftrechnung.lesen(a + "\n" + b) != nil)
        for x in ["", a, a + "\n" + b + "\n" + b, a + "\n" + a, a + "\n" + b + "|"] {
            #expect(Heftrechnung.lesen(x) == nil)
        }
        let zuLang = a.replacingOccurrences(of: "|3|", with: "|18000|")
        #expect(Heftrechnung.lesen(zuLang + "\n" + b) == nil)
        for z in ["02", "3", "-1", "+2", "", "10000"] {
            let fehler = a.replacingOccurrences(of: "|2|", with: "|" + z + "|")
            #expect(Heftrechnung.lesen(fehler + "\n" + b) == nil)
        }
    }

    @Test func aussageStartMitHinweisLaesstWahlUndLoesungOffen() throws {
        var ids = Set<String>()
        for ort in Reisekanton.allCases {
            for stufe in 1...6 {
                for fach in ort.fächer(stufe: stufe) {
                    for e in Heftfrage.liste(ort, stufe: stufe, fach: fach) {
                        guard let probe = Aussageprobe.für(e.lektion) else { continue }
                        ids.insert(e.id)
                        let mit = probe.beimStart(mitTipp: true)
                        #expect(mit.tipp != nil && mit.wahl == nil && mit.rückmeldung == nil)
                        #expect(mit.folge == nil && mit.beispiel == nil)
                        #expect(probe.beimStart(mitTipp: false) == probe && probe.tipp == nil)
                    }
                }
            }
        }
        #expect(ids.count == 50)
    }

    @Test func derSpeicherhinweisUnterscheidetBeideZusatzfragen() {
        let text = Lektionsheft.speicherhinweis
        #expect(text.contains("Hauptaufgabe") && text.contains("Stimmt das?"))
        #expect(text.contains("Welche Idee passt?") && text.contains("Rechenfragen"))
    }

    private func hefteingabe(_ nummer: Int, _ ort: Reisekanton, _ stufe: Int) -> Heftauswahl {
        var w = Heftauswahl(kanton: ort, stufe: stufe)
        w.umschalten(.nummer)
        for n in String(nummer).compactMap(\.wholeNumberValue) { w.ergänzen(n) }
        return w
    }

    @Test func nummerntastenErreichenAlleAktivenHeftfragen() {
        var ids = Set<String>()
        for ort in Reisekanton.allCases {
            var hier = Set<String>()
            for stufe in 1...6 {
                for fach in ort.fächer(stufe: stufe) {
                    for eintrag in Heftfrage.liste(ort, stufe: stufe, fach: fach) {
                        let w = hefteingabe(eintrag.nummer, ort, stufe)
                        #expect(w.befund == .gefunden(eintrag))
                        #expect(w.hinweis == eintrag.code + " · " + fach.titel)
                        let neu = hier.insert(eintrag.id).inserted
                        #expect(neu)
                        ids.insert(eintrag.id)
                    }
                }
            }
            #expect(hier.count == 378)
        }
        #expect(ids.count == 390)
    }

    @Test func nummernOhneFachImEigenenKantonBleibenGesperrt() {
        for ort in Reisekanton.allCases {
            for (stufe, erste) in [(3, 15), (4, 14)] {
                let anfang = erste + (ort == .luzern ? 6 : 0)
                for n in anfang..<(anfang + 6) {
                    let w = hefteingabe(n, ort, stufe)
                    #expect(w.befund == .anderesProfil)
                    #expect(w.hinweis.hasPrefix("Frage \(n) ") && w.hinweis.contains("anderen Kanton"))
                    let gegenteil = hefteingabe(n, ort == .luzern ? .bern : .luzern, stufe)
                    if case .gefunden(let e) = gegenteil.befund {
                        #expect(e.nummer == n && e.lektion.stufe == stufe)
                    } else { Issue.record("Nummer fehlt in beiden Profilen") }
                }
            }
        }
    }

    @Test func ungueltigeHeftnummernZeigenKeinAnderesThema() {
        for (i, letzte) in [55, 56, 68, 67, 72, 72].enumerated() {
            let w = Heftauswahl(kanton: .luzern, stufe: i + 1)
            #expect(w.letzteNummer == letzte && w.ansicht == .fächer)
            for n in (letzte + 1)...99 {
                let versuch = hefteingabe(n, .luzern, i + 1)
                #expect(versuch.befund == .ausserhalb)
                #expect(versuch.hinweis.hasPrefix("Frage \(n) "))
                #expect(versuch.hinweis.contains("1 bis " + String(letzte)))
            }
        }
    }

    @Test func ziffernAendernNurDenOffenenNummernweg() {
        var w = Heftauswahl(kanton: .luzern, stufe: 2)
        w.ergänzen(7)
        #expect(w.ziffern.isEmpty && w.befund == .leer)
        w.umschalten(.fach(.nmg))
        w.ergänzen(3)
        #expect(w.ansicht == .fach(.nmg) && w.befund == .leer)
        w.umschalten(.nummer)
        for n in [0, -1, 10, Int.min, Int.max] {
            #expect(!w.möglich(n))
            w.ergänzen(n)
            #expect(w.ziffern.isEmpty)
        }
        w.ergänzen(1)
        w.ergänzen(0)
        let vorher = w
        for n in 0...9 {
            #expect(!w.möglich(n))
            w.ergänzen(n)
            #expect(w == vorher)
        }
    }

    @Test func loeschenWechseltVomFehlerZurAktuellenFrage() {
        var w = hefteingabe(89, .luzern, 1)
        #expect(w.befund == .ausserhalb)
        w.löschen()
        #expect(w.ziffern == "8" && w.hinweis == "Heft 1 Frage 8 · Deutsch")
        w.löschen()
        w.löschen()
        #expect(w.ziffern.isEmpty && w.befund == .leer)
        w.ergänzen(1)
        #expect(w.hinweis == "Heft 1 Frage 1 · Mathematik")
    }

    @Test func fachwechselVerwirftDieNummerUndSchliesstDasselbeFach() {
        var w = hefteingabe(8, .luzern, 1)
        w.umschalten(.fach(.deutsch))
        #expect(w.ansicht == .fach(.deutsch) && w.ziffern.isEmpty && w.befund == .leer)
        w.umschalten(.fach(.nmg))
        #expect(w.ansicht == .fach(.nmg))
        w.umschalten(.fach(.nmg))
        #expect(w.ansicht == .fächer)
        w.umschalten(.nummer)
        w.ergänzen(2)
        w.umschalten(.nummer)
        #expect(w.ansicht == .fächer && w.ziffern.isEmpty)
    }

    @Test func fremdesFachUndUngueltigeStufeOeffnenKeineNummern() {
        for ort in Reisekanton.allCases {
            let fremd: Reisefach = ort == .luzern ? .franzoesisch : .englisch
            var w = hefteingabe(1, ort, 3)
            let vorher = w
            w.umschalten(.fach(fremd))
            #expect(w == vorher)
            for stufe in [-1, 0, 7] {
                let unzulässig = hefteingabe(5, ort, stufe)
                #expect(unzulässig.letzteNummer == 0 && unzulässig.befund == .leer)
                #expect(unzulässig.ansicht == .fächer && unzulässig.ziffern.isEmpty)
            }
        }
    }

    @Test func nummernHinweisEnthaeltKeineAntwortOderTechnischeKennung() {
        for n in [10, 20] {
            let w = hefteingabe(n, .luzern, 6)
            let text = w.hinweis.lowercased()
            #expect(!text.contains("umfang") && !text.contains("because") && !text.contains("-6-"))
        }
    }

    @Test func nummernwahlUndSuchfeldHabenInJedemHeftDasselbeZiel() throws {
        for ort in Reisekanton.allCases {
            for stufe in 1...6 {
                let suche = Lernsuche(kanton: ort, stufe: stufe)
                let w = Heftauswahl(kanton: ort, stufe: stufe)
                for n in 1...w.letzteNummer {
                    let a = suche.auskunft("Heft \(stufe) Frage \(n)")
                    switch hefteingabe(n, ort, stufe).befund {
                    case .gefunden(let e):
                        let f = try #require(a.faden)
                        #expect(f.istHeftfrage && f.seite?.lektion == e.lektion)
                    case .anderesProfil: #expect(a.antwort == .unbekannt && a.faden == nil)
                    default: Issue.record("Fehlende Heftnummer \(n)")
                    }
                }
            }
        }
    }

    @Test func nummernwahlUndUebungBleibenGetrennt() throws {
        let w = hefteingabe(8, .luzern, 1)
        guard case .gefunden(let e) = w.befund else { Issue.record("Anlaut fehlt"); return }
        var r = try #require(Lektionswahl.für(e.lektion, passendZuerst: true))
        let gewählt = r.ausführen(.wählen(1))
        #expect(gewählt)
        let geprüft = r.ausführen(.prüfen)
        #expect(geprüft)
        #expect(r.tipp != nil)
        #expect(w == hefteingabe(8, .luzern, 1))
        let neu = try #require(Lektionswahl.für(e.lektion))
        #expect(neu.wahl == nil && neu.ersteWahl == nil && neu.tipp == nil)
        #expect(Freifrage.zumThema(e.lektion, ort: .luzern) != nil)
    }

    @Test func heftregisterDecktAlleSechsHefteLueckenlosAb() throws {
        var alle = [String: String]()
        for ort in Reisekanton.allCases {
            var hier = Set<String>()
            for stufe in 1...6 {
                for fach in ort.fächer(stufe: stufe) {
                    let seiten = Heftfrage.liste(ort, stufe: stufe, fach: fach)
                    let lektionen = Lernmaterial.fachthemen(fach: fach, stufe: stufe, kanton: ort)
                    #expect(Set(seiten.map(\.id)) == Set(lektionen.map(\.id)))
                    #expect(seiten.map(\.nummer) == seiten.map(\.nummer).sorted())
                    for e in seiten {
                        #expect(hier.insert(e.id).inserted)
                        if let alt = alle[e.code] { #expect(alt == e.id) }
                        alle[e.code] = e.id
                        #expect(Heftfrage.kennung(e.frage) == e.id)
                        #expect(Heftfrage.kennung(e.code) == e.id)
                    }
                }
            }
            #expect(hier.count == 378)
        }
        #expect(alle.count == 390)
        for (i, anzahl) in [55, 56, 68, 67, 72, 72].enumerated() {
            for n in 1...anzahl { #expect(alle["Heft \(i + 1) Frage \(n)"] != nil) }
        }
        #expect(alle["Heft 1 Frage 8"] == "deutsch-1-laute-zusatz")
        #expect(alle["Heft 2 Frage 13"] == "deutsch-2-nomen-zusatz")
        #expect(alle["Heft 6 Frage 10"] == "ma-6-umfang")
        #expect(alle["Heft 6 Frage 20"] == "englisch-6-because-zusatz")
    }

    @Test func jedeWahlfrageFindetDieEigeneSeiteOhneNebentreffer() throws {
        var alle = Set<String>()
        for ort in Reisekanton.allCases {
            var hier = Set<String>()
            for stufe in 1...6 {
                let suche = Lernsuche(kanton: ort, stufe: stufe)
                for fach in ort.fächer(stufe: stufe) {
                    for e in Heftfrage.liste(ort, stufe: stufe, fach: fach) where Lektionswahl.katalog[e.id] != nil {
                        let fund = suche.auskunft(e.frage)
                        let f = try #require(fund.faden, "\(e.id) · \(fund.antwort)")
                        #expect(f.wahlfrage == e && f.seite?.lektion == e.lektion)
                        #expect(f.istHeftfrage && f.aussage == nil && f.vergleich == nil)
                        #expect(f.text == e.frage && f.quelle == "Chnobel · " + e.code)
                        #expect(f.auswahl == [.irrtum] && f.lesefach == .deutsch)
                        #expect(fund.stellen.isEmpty && fund.sprache.isEmpty && fund.sachwissen.isEmpty)
                        #expect(fund.bild == nil && fund.vergleich == nil && fund.vorschläge.isEmpty)
                        #expect(!fund.fortsetzung && suche.auskunft(e.code) == fund)
                        alle.insert(e.id)
                        hier.insert(e.id)
                    }
                }
            }
            #expect(hier.count == 329)
        }
        #expect(alle.count == 340)
    }

    @Test func hausblattUebernimmtNurDieHeftfrageImEigenenProfil() throws {
        var alle = Set<String>()
        for ort in Reisekanton.allCases {
            let anderer: Reisekanton = ort == .bern ? .luzern : .bern
            for stufe in 1...6 {
                let suche = Lernsuche(kanton: ort, stufe: stufe)
                var blatt = Hausblatt(kanton: ort, klasse: stufe)
                blatt.weg = "Ich möchte zuerst selbst probieren."
                for fach in ort.fächer(stufe: stufe) {
                    for e in Heftfrage.liste(ort, stufe: stufe, fach: fach) {
                        for text in [e.code, e.frage] {
                            blatt.auftrag = text
                            #expect(blatt.verdecken(e.lektion) && blatt.fragenID == e.id)
                            #expect(blatt.themenvorschläge(in: suche).isEmpty)
                            let fund = try #require(Lernsuche.Hausfund(blatt, in: suche), "\(e.id) · \(text)")
                            let f = try #require(fund.öffnen(ort, stufe)?.faden)
                            #expect(f.istHeftfrage && f.seite?.lektion == e.lektion)
                            #expect(fund.titel == f.titel && f.titel == blatt.themenname(e.lektion))
                            #expect(!f.text.contains(blatt.weg))
                            #expect(fund.öffnen(anderer, stufe) == nil && fund.öffnen(ort, stufe % 6 + 1) == nil)
                        }
                        alle.insert(e.id)
                    }
                }
            }
        }
        #expect(alle.count == 390)
    }

    @Test func heftcodeBleibtKantonsUndSprachgebunden() throws {
        for (ort, fremd) in [(Reisekanton.luzern, Reisefach.franzoesisch), (.bern, .englisch)] {
            let anderer: Reisekanton = ort == .luzern ? .bern : .luzern
            for stufe in 3...4 {
                let suche = Lernsuche(kanton: ort, stufe: stufe)
                let jüngere = Lernsuche(kanton: anderer, stufe: 2)
                let seiten = Heftfrage.liste(anderer, stufe: stufe, fach: fremd)
                #expect(!seiten.isEmpty && Heftfrage.liste(ort, stufe: stufe, fach: fremd).isEmpty)
                for e in seiten {
                    for text in [e.code, e.frage] {
                        for index in [suche, jüngere] {
                            let a = index.auskunft(text)
                            #expect(a.antwort == .unbekannt && a.faden == nil && a.bild == nil)
                            #expect(a.sprache.isEmpty && a.stellen.isEmpty && a.vorschläge.isEmpty)
                        }
                    }
                }
            }
        }
    }

    @Test func heftcodeBrauchtBeideZahlenUndVierGanzeWoerter() {
        #expect(Heftfrage.kennung("  HEFT   1\nfrage 8  ") == "deutsch-1-laute-zusatz")
        for text in ["Heft 0 Frage 1", "Heft 7 Frage 2", "Heft 6 Frage 73", "Heft 1 Frage 56",
                     "Heft 1 Frage 0", "Heft 1 Frage -1", "Heft 1 Frage 1.5", "Heft 1 Frage 01",
                     "Heft 1 Frage 8 nicht", "Heft 1 Frage 8 9", "Frage 8", "Heft 1", "Heft 1 Frage +8",
                     "Heft 1 Frage " + String(repeating: "8", count: 640)] {
            #expect(Heftfrage.kennung(text) == nil)
        }
    }

    @Test func grossbuchstabenZahlenUndSinnBleibenTeilDerFrage() throws {
        let s = Lernsuche(kanton: .luzern, stufe: 2)
        let original = "Welches Wort in «Da steht ein stuhl.» braucht noch einen grossen Buchstaben?"
        #expect(s.auskunft(original).faden?.wahlfrage?.id == "deutsch-2-nomen-zusatz")
        for text in [original.replacingOccurrences(of: "stuhl", with: "Stuhl"),
                     original.replacingOccurrences(of: "einen", with: "keinen"),
                     "Du stehst auf Feld 9. Gehe 3 Felder zurück. Wo landest du?",
                     "Du stehst auf Feld 8. Gehe -3 Felder zurück. Wo landest du?",
                     "Welches Wort beginnt nicht wie «Fisch»?"] {
            #expect(Heftfrage.kennung(text) == nil && s.auskunft(text).faden?.wahlfrage == nil)
        }
    }

    @Test func keinVerratDurchQuelleTitelOderAnsichtswechsel() throws {
        let suche = Lernsuche(kanton: .luzern, stufe: 6)
        for (text, antwort) in [("Heft 6 Frage 10", "umfang"), ("Heft 6 Frage 20", "because")] {
            let f = try #require(suche.auskunft(text).faden)
            for teil in [f.quelle, f.titel, f.überschrift, f.vorschlag, f.text] {
                #expect(!teil.lowercased().contains(antwort))
            }
            for sicht in Fragefaden.Sicht.allCases { #expect(f.wechseln(sicht) == f) }
            #expect(suche.auskunft("Sag es anders", nach: f).faden == nil)
        }
    }

    @Test func hilferufKontaktUndZuLangeEingabeGehenImHeftVor() throws {
        let suche = Lernsuche(kanton: .luzern, stufe: 1)
        let f = try #require(suche.auskunft("Heft 1 Frage 8").faden)
        var blatt = Hausblatt(kanton: .luzern, klasse: 1)
        for (text, erwartet) in [("Ich habe Angst. Heft 1 Frage 8", Lernsuche.Ergebnis.hilfe),
                                 ("Heft 1 Frage 8. Meine Adresse ist hier.", .persönlich),
                                 (String(repeating: " ", count: 161) + "Heft 1 Frage 8", .zuLang)] {
            let a = suche.auskunft(text, nach: f)
            #expect(a.antwort == erwartet && a.faden == nil && !a.fortsetzung)
            blatt.auftrag = text
            #expect(blatt.fragenID == nil && Lernsuche.Hausfund(blatt, in: suche) == nil)
        }
        blatt.auftrag = "Heft 1 Frage 8"
        blatt.weg = "Meine Adresse ist hier."
        #expect(Lernsuche.Hausfund(blatt, in: suche) == nil)
    }

    @Test func freieThemensucheIstKeineWahlfrage() throws {
        let l = try wahllektion("ma-6-umfang")
        let treffer = Lernsuche.Treffer(lektion: l, art: .thema)
        let f = Fragefaden(treffer)
        #expect(f.titel == l.titel && !f.istHeftfrage && f.wahlfrage == nil)
        #expect(!f.wechseln(.irrtum).istHeftfrage)
        var blatt = Hausblatt(kanton: .luzern, klasse: 6)
        blatt.auftrag = "Heft 6 Frage 10"
        blatt.thema = l.id
        #expect(blatt.verdecken(l) && blatt.themenname(l) != l.titel)
        blatt.auftrag = "Mein neuer Auftrag"
        #expect(!blatt.verdecken(l) && blatt.themenname(l) == l.titel && blatt.thema == nil)
    }

    @Test func heftUndAussageprobeFuehrenZurSelbenPruefung() throws {
        let suche = Lernsuche(kanton: .luzern, stufe: 1)
        let a = suche.auskunft("Heft 1 Frage 10")
        let b = suche.auskunft("Reimen sich Haus und Hand?")
        #expect(a == b && a.faden?.aussage?.id == "deutsch-1-reim-v1")
        #expect(a.faden?.wahlfrage == nil && a.faden?.istHeftfrage == true)
        #expect(a.faden?.wechseln(.kurz).sicht == .kurz)
    }

    private func wahllektion(_ id: String) throws -> Lernlektion {
        let stufe = try #require(Int(String(id.split(separator: "-")[1])))
        for ort in Reisekanton.allCases {
            for fach in ort.fächer(stufe: stufe) {
                if let l = Lernmaterial.fachthemen(fach: fach, stufe: stufe, kanton: ort).first(where: { $0.id == id }) {
                    return l
                }
            }
        }
        throw NSError(domain: "Lektionswahl", code: 1)
    }

    @Test func alleLektionenHabenGenauEineZusatzfrage() throws {
        var neu = Set<String>(), bisher = Set<String>(), fragen = Set<String>()
        for ort in Reisekanton.allCases {
            var hier = Set<String>(), anzahl = 0
            for stufe in 1...6 {
                for fach in ort.fächer(stufe: stufe) {
                    var aktiv = 0
                    for l in Lernmaterial.fachthemen(fach: fach, stufe: stufe, kanton: ort) {
                        let wahl = Lektionswahl.für(l)
                        let aussage = Aussageprobe.für(l)
                        try #require((wahl == nil) != (aussage == nil), "\(ort) · \(l.id)")
                        #expect(hier.insert(l.id).inserted)
                        if let wahl {
                            aktiv += 1
                            anzahl += 1
                            #expect(wahl.id == l.id && wahl.frage.contains("?"))
                            if neu.insert(l.id).inserted {
                                let f = try #require(Lektionswahl.katalog[l.id])
                                #expect(fragen.insert(f[1]).inserted)
                                #expect(fragen.insert(f[6]).inserted)
                                #expect(![l.versuchen, l.anwenden].contains(f[1]))
                                #expect(![l.versuchen, l.anwenden].contains(f[6]))
                            }
                        } else { bisher.insert(l.id) }
                    }
                    #expect(aktiv > 0)
                }
            }
            #expect(anzahl == 329 && hier.count == 378)
        }
        #expect(neu == Set(Lektionswahl.katalog.keys) && neu.count == 340)
        #expect(bisher.count == 50 && bisher.isDisjoint(with: neu))
        #expect(fragen.count == 680)
    }

    @Test func antwortenSindAuchNachVertauschenKorrekt() throws {
        for (id, f) in Lektionswahl.katalog {
            let l = try wahllektion(id)
            for vorne in [true, false] {
                for tipp in [false, true] {
                    var p = try #require(Lektionswahl.für(l, mitTipp: tipp, passendZuerst: vorne))
                    #expect(p.antworten == (vorne ? [f[2], f[3]] : [f[3], f[2]]))
                    #expect(p.tipp == (tipp ? f[4] : nil))
                    #expect(p.wahl == nil && p.ersteWahl == nil && p.rückmeldung == nil)
                    let richtig = vorne ? 0 : 1
                    p.ausführen(.wählen(1 - richtig))
                    p.ausführen(.wählen(richtig))
                    #expect(p.richtigeAntwort == nil && p.begründung == nil && p.beispiel == nil)
                    p.ausführen(.prüfen)
                    #expect(p.phase == .begründen && p.ersteWahl == richtig)
                    #expect(p.richtigeAntwort == f[2] && p.begründung == f[5])
                    #expect(p.rückmeldung?.contains("Tipp") == tipp)
                    #expect(p.neueFrage == nil && p.beispiel == nil)
                }
            }
        }
    }

    @Test func nachErsterAbweichungBleibenTippUndErsteWahlErhalten() throws {
        for (id, f) in Lektionswahl.katalog {
            let l = try wahllektion(id)
            for vorne in [false, true] {
                var p = try #require(Lektionswahl.für(l, passendZuerst: vorne))
                let falsch = vorne ? 1 : 0
                p.ausführen(.wählen(falsch))
                p.ausführen(.prüfen)
                #expect(p.phase == .überdenken && p.ersteWahl == falsch && p.wahl == nil)
                #expect(p.tipp == f[4] && p.begründung == nil && p.beispiel == nil)
                #expect(p.rückmeldung?.contains("noch nicht") == true)
                let vorher = p
                #expect(p.ausführen(.prüfen) == false)
                #expect(p == vorher)
                p.ausführen(.wählen(1 - falsch))
                p.ausführen(.prüfen)
                #expect(p.ersteWahl == falsch && p.wahl == 1 - falsch)
                #expect(p.rückmeldung?.contains("geändert") == true)
                #expect(p.richtigeAntwort == f[2] && p.begründung == f[5])
            }
        }
    }

    @Test func zweiteAbweichungUndAuslassenSindVerschiedeneAusgaenge() throws {
        for (id, f) in Lektionswahl.katalog {
            let l = try wahllektion(id)
            var p = try #require(Lektionswahl.für(l, passendZuerst: true))
            p.ausführen(.tipp)
            p.ausführen(.wählen(1))
            p.ausführen(.prüfen)
            p.ausführen(.wählen(1))
            var ohne = p
            ohne.ausführen(.zeigen)
            p.ausführen(.prüfen)
            #expect(ohne.rückmeldung?.contains("offen") == true && ohne.wahl == nil)
            #expect(p.rückmeldung?.contains("noch nicht") == true && p.wahl == 1)
            for r in [ohne, p] {
                #expect(r.ersteWahl == 1 && r.richtigeAntwort == f[2])
                #expect(r.begründung == f[5] && r.neueFrage == nil && r.beispiel == nil)
            }
        }
    }

    @Test func alleFolgeaufgabenHabenEineGetrenntVerdeckbareAntwort() throws {
        for (id, f) in Lektionswahl.katalog {
            let l = try wahllektion(id)
            var p = try #require(Lektionswahl.für(l, passendZuerst: true))
            p.ausführen(.wählen(0))
            p.ausführen(.prüfen)
            p.ausführen(.anwenden)
            let versuch = p
            #expect(p.neueFrage == f[6] && p.beispiel == nil && p.richtigeAntwort == nil)
            #expect(p.rückmeldung == nil && p.begründung == nil)
            p.ausführen(.vergleichen)
            #expect(p.beispiel == f[7] && p.neueFrage == f[6])
            p.ausführen(.verdecken)
            #expect(p == versuch)
            let neu = try #require(Lektionswahl.für(l))
            #expect(neu.phase == .wählen && neu.wahl == nil && neu.ersteWahl == nil)
            #expect(neu.tipp == nil && neu.beispiel == nil)
        }
    }

    @Test func unzulaessigeSpruengeSindWirkungslos() throws {
        let l = try wahllektion("ma-1-differenz")
        var p = try #require(Lektionswahl.für(l, passendZuerst: true))
        func abweisen(_ r: Lektionswahl, _ aktionen: [Lektionswahl.Aktion]) {
            for aktion in aktionen {
                var kopie = r
                #expect(kopie.ausführen(aktion) == false)
                #expect(kopie == r)
            }
        }
        let grenzen: [Lektionswahl.Aktion] = [.wählen(-1), .wählen(2), .wählen(Int.max), .wählen(Int.min)]
        abweisen(p, grenzen + [.prüfen, .zeigen, .anwenden, .vergleichen, .verdecken])
        p.ausführen(.tipp)
        p.ausführen(.wählen(1))
        abweisen(p, [.tipp, .wählen(1), .vergleichen, .zeigen])
        p.ausführen(.prüfen)
        abweisen(p, grenzen + [.prüfen, .tipp, .anwenden, .vergleichen, .verdecken])
        p.ausführen(.zeigen)
        let gesperrt: [Lektionswahl.Aktion] = [.wählen(0), .wählen(1), .tipp, .prüfen, .zeigen]
        abweisen(p, gesperrt + [.verdecken, .vergleichen])
        p.ausführen(.anwenden)
        abweisen(p, gesperrt + [.anwenden, .verdecken])
        p.ausführen(.vergleichen)
        abweisen(p, gesperrt + [.anwenden, .vergleichen])
    }

    @Test func katalogWeistFalscheFelderUndDoppelteFragenAb() throws {
        let zeile = "x|Was passt?|Birne|Baum|Tipp|Grund|Was noch?|Muster"
        #expect(Lektionswahl.lesen(zeile)?.count == 1)
        for abweichung in [zeile + "|mehr", String(zeile.dropLast(7)), zeile + "\n" + zeile,
                           zeile.replacingOccurrences(of: "Tipp", with: " "),
                           zeile.replacingOccurrences(of: "Baum", with: "Birne"),
                           zeile.replacingOccurrences(of: "Grund", with: "Tipp"),
                           zeile.replacingOccurrences(of: "Was noch?", with: "Was passt?"),
                           zeile + "\ny|Was noch?|B|C|T|G|Frage|Antwort"] {
            #expect(Lektionswahl.lesen(abweichung) == nil)
        }
    }

    @Test func nurEchteAktiveLektionenDuerfenDieAufgabeAnzeigen() throws {
        let l = try wahllektion("ma-1-differenz")
        for f in [l.fach, .deutsch] {
            let falsch = Lernlektion(id: l.id, fach: f, stufe: l.stufe, aufbau: l.aufbau,
                titel: "Andere Fassung", wissen: l.wissen, beispiel: l.beispiel, versuchen: l.versuchen,
                tipp: l.tipp, schritt: l.schritt, lösung: l.lösung, anwenden: l.anwenden, vergleich: l.vergleich)
            #expect(Lektionswahl.für(falsch) == nil)
        }
        let andere = try wahllektion("deutsch-1-reim-v1")
        #expect(Aussageprobe.für(andere) != nil && Lektionswahl.für(andere) == nil)
    }

    @Test func alleSprachwechselBehaltenDenWortlaut() throws {
        var count = 0
        for (id, f) in Lektionswahl.katalog {
            let l = try wahllektion(id)
            let fremd = l.fach == .englisch || l.fach == .franzoesisch
            var hatFremdsprache = false
            for text in f.dropFirst() {
                let a = Lesestück.aufteilen(text, fach: l.fach)
                #expect(a.map(\.text).joined() == text)
                #expect(a.allSatisfy { $0.fach == .deutsch || (fremd && $0.fach == l.fach) })
                if a.contains(where: { $0.fach == l.fach && fremd }) { hatFremdsprache = true }
            }
            #expect(fremd == hatFremdsprache)
            if fremd { count += 1 }
        }
        #expect(count == 44)
    }

    @Test func wahlUndKorrekturVerschiebenKeinenTermin() throws {
        var h = Lernreise()
        let l = try wahllektion("ma-1-differenz")
        for art in Lektionsheft.Angabe.allCases {
            try eintragen(&h, l.id, art, 100)
            let vorher = h
            let plan = h.lektionen.plan(h.kanton, h.stufe, jetzt: 101)
            let eintrag = try #require(h.lektionen.wiedereinstieg(l, kanton: h.kanton, klasse: h.stufe))
            var p = try #require(Lektionswahl.für(l, mitTipp: eintrag.angabe == .schritt || eintrag.angabe == .beispiel,
                                                  passendZuerst: true))
            #expect(p.tippOffen == (art == .schritt || art == .beispiel))
            for aktion in [Lektionswahl.Aktion.wählen(1), .prüfen, .wählen(0), .prüfen, .anwenden, .vergleichen] {
                #expect(p.ausführen(aktion) == true)
            }
            #expect(h == vorher && h.lektionen.plan(h.kanton, h.stufe, jetzt: 101) == plan)
        }
    }

    @Test func hausblattSchuetztTitelAuchBeiWiederwahlUndAllenDreiFrageformen() throws {
        var ids = Set<String>()
        for ort in Reisekanton.allCases {
            for klasse in 1...6 {
                let index = Lernsuche(kanton: ort, stufe: klasse)
                var blatt = Hausblatt(kanton: ort, klasse: klasse)
                for fach in ort.fächer(stufe: klasse) {
                    for l in Lernmaterial.fachthemen(fach: fach, stufe: klasse, kanton: ort) {
                        guard let p = Aussageprobe.für(l) else { continue }
                        for frage in [p.kurzfrage, p.aussage, "Stimmt das? " + p.aussage] {
                            blatt.auftrag = frage
                            #expect(blatt.verdecken(l))
                            #expect(blatt.themenname(l) != l.titel)
                            #expect(blatt.themenvorschläge(in: index).isEmpty)
                            let fund = try #require(Lernsuche.Hausfund(blatt, in: index), "\(l.id) · \(frage)")
                            #expect(fund.öffnen(ort, klasse)?.faden?.sicht == .irrtum)
                            blatt.thema = l.id
                            #expect(blatt.themenname(l).contains("Aussage prüfen"))
                            ids.insert(l.id)
                        }
                        blatt.auftrag = "Ein anderes Thema"
                        #expect(blatt.themenname(l) == l.titel && blatt.thema == nil)
                    }
                }
            }
        }
        #expect(ids.count == 50)
    }

    @Test func trennzeichenVorFragezeichenVeraendernDieAussageNicht() throws {
        let index = Lernsuche(kanton: .luzern, stufe: 5)
        for trenn in [" ", "  ", "\u{202F}", "\n", "\u{00a0}"] {
            let frage = "Ist half past six am Morgen halb sieben" + trenn + "?"
            #expect(index.auskunft(frage).faden?.sicht == .irrtum)
            for p in Aussageprobe.katalog.values {
                let kurz = String(p.kurzfrage.dropLast()) + trenn + "?"
                let lang = "Stimmt das" + trenn + "? " + p.aussage
                if kurz.count <= 160 { #expect(Lernsuche.aussageID(kurz) == p.id) }
                if lang.count <= 160 { #expect(Lernsuche.aussageID(lang) == p.id) }
            }
        }
        #expect(Lernsuche.aussageID("Ist half past six am Morgen nicht halb sieben ?") == nil)
        #expect(Lernsuche.aussageID("Ist half past six am Morgen halb acht ?") == nil)
        #expect(index.frage("Wie spät ist es jetzt ?") == .zeitabhängig)
    }

    private let ziel = "ma-1-doppelt"
    private let tag: Int64 = 86_400

    private func eintragen(_ h: inout Lernreise, _ id: String, _ art: Lektionsheft.Angabe,
                           _ zeit: Int64, hilfen: Int = 0) throws {
        let a = Lernreise.Aktion.lektionscheckV1(h.kanton, h.stufe, h.lektionen.revision, id, art, hilfen)
        try #require(h.anwenden(a, zeit: zeit) == true)
    }

    private func abweisen(_ h: inout Lernreise, _ a: Lernreise.Aktion, zeit: Int64 = 0) {
        let alt = h
        #expect(h.anwenden(a, zeit: zeit) == false)
        #expect(h == alt)
    }

    private func vorschlag(_ h: Lernreise, _ zeit: Int64) throws -> Lektionsheft.Vorschlag {
        try #require(h.lektionen.plan(h.kanton, h.stufe, jetzt: zeit).first { $0.id == ziel })
    }

    @Test func alleAktivenLektionenInBeidenKantonenUndSechsKlassen() throws {
        var alle = Set<String>()
        var h = Lernreise()
        for ort in Reisekanton.allCases {
            var hier = Set<String>()
            for klasse in 1...6 {
                if h.kanton != ort || h.stufe != klasse {
                    try #require(h.anwenden(.profil(ort, klasse), zeit: 100) == true)
                }
                var ids = Set<String>()
                for fach in ort.fächer(stufe: klasse) {
                    let pfad = try #require(Lernpfad(fach: fach, stufe: klasse, kanton: ort))
                    for l in pfad.abschnitte.flatMap(\.lektionen) {
                        #expect(l.fach == fach && l.stufe == klasse)
                        #expect(h.lektionen.aktiv(l, kanton: ort, klasse: klasse))
                        #expect(!h.lektionen.aktiv(l, kanton: ort, klasse: klasse == 1 ? 2 : 1))
                        #expect(hier.insert(l.id).inserted)
                        ids.insert(l.id)
                        try eintragen(&h, l.id, .ausprobieren, 100)
                        let e = try #require(h.lektionen.letzter(ort, l.id))
                        #expect(e.lektion == l && e.kanton == ort && e.id == h.lektionen.revision - 1)
                    }
                }
                let plan = h.lektionen.plan(ort, klasse, jetzt: 100)
                #expect(plan.count == ids.count && Set(plan.map(\.id)) == ids)
            }
            #expect(hier.count == 378)
            alle.formUnion(hier)
        }
        #expect(alle.count == 390 && h.lektionen.revision == 756)
        #expect(h.verlauf.isEmpty && h.kapitelnotizen.isEmpty && h.weiterlernen.isEmpty)
    }

    @Test func sprachbeginnUndRueckblickBleibenBeimPassendenSchuljahr() throws {
        for ort in Reisekanton.allCases {
            let andere: Reisekanton = ort == .luzern ? .bern : .luzern
            let fach: Reisefach = ort == .luzern ? .englisch : .franzoesisch
            var h = Lernreise()
            for klasse in 3...4 {
                try #require(h.anwenden(.profil(andere, klasse), zeit: 100) == true)
                let seiten = Lernmaterial.fachthemen(fach: fach, stufe: klasse, kanton: ort)
                try #require(!seiten.isEmpty)
                for l in seiten {
                    #expect(!h.lektionen.aktiv(l, kanton: andere, klasse: klasse))
                    abweisen(&h, .lektionscheckV1(andere, klasse, 0, l.id, .schritt, 1))
                }
            }
            let start = try #require(Lernpfad(fach: fach, stufe: 5, kanton: andere))
            #expect(start.einstieg.rückblick == nil)
            let später = try #require(Lernpfad(fach: fach, stufe: 6, kanton: andere))
            let vorjahr = try #require(später.einstieg.rückblick)
            try #require(h.anwenden(.profil(andere, 6), zeit: 110) == true)
            #expect(!h.lektionen.aktiv(vorjahr, kanton: andere, klasse: 6))
            abweisen(&h, .lektionscheckV1(andere, 6, 0, vorjahr.id, .schritt, 1))
            try #require(h.anwenden(.profil(andere, 5), zeit: 120) == true)
            try eintragen(&h, vorjahr.id, .erklären, 130)
            #expect(h.lektionen.letzter(andere, vorjahr.id)?.lektion == vorjahr)
            #expect(h.lektionen.plan(andere, 6, jetzt: 130).isEmpty)
            #expect(h.lektionen.letzter(ort, vorjahr.id) == nil)
        }
    }

    @Test func archivseitenBleibenLesbarOhneAktiveAngabe() throws {
        var archiv = Set<String>()
        for klasse in 1...6 {
            var h = Lernreise()
            if klasse > 1 { try #require(h.anwenden(.profil(.luzern, klasse), zeit: 100) == true) }
            let aktuell = Lernmaterial.themen(fach: .mathematik, stufe: klasse, kanton: .luzern)
            for seed in Array(UInt64(0)..<128) + [UInt64.max] {
                let karte = try #require(ReiseMathe.karte(stufe: klasse, seed: seed))
                let l = try #require(Lernmaterial.zurKarte(karte))
                guard !aktuell.contains(l), archiv.insert(l.id).inserted else { continue }
                #expect(!h.lektionen.aktiv(l, kanton: .luzern, klasse: klasse))
                abweisen(&h, .lektionscheckV1(.luzern, klasse, 0, l.id, .erklären, 0))
            }
        }
        #expect(archiv.count == 10)
    }

    @Test func falscherStandOrtKlasseKennungHilfeOderZeitAendernNichts() throws {
        var h = Lernreise()
        let erste = Lernreise.Aktion.lektionscheckV1(.luzern, 1, 0, ziel, .schritt, 2)
        for t: Int64 in [-1, 253_402_300_800] { abweisen(&h, erste, zeit: t) }
        try #require(h.anwenden(erste, zeit: 100) == true)
        let l = try #require(h.lektionen.einträge.first?.lektion)
        let falsch = Lernlektion(id: l.id, fach: .deutsch, stufe: l.stufe, aufbau: l.aufbau,
                                 titel: l.titel, wissen: l.wissen, beispiel: l.beispiel, versuchen: l.versuchen,
                                 tipp: l.tipp, schritt: l.schritt, lösung: l.lösung, anwenden: l.anwenden,
                                 vergleich: l.vergleich)
        #expect(!h.lektionen.aktiv(falsch, kanton: .luzern, klasse: 1))
        abweisen(&h, erste)
        for stand in [Int.min, -1, 0, 2, Int.max] {
            abweisen(&h, .lektionscheckV1(.luzern, 1, stand, "ma-1-summe", .beispiel, 0))
        }
        for anzahl in [-1, 4, Int.max] {
            abweisen(&h, .lektionscheckV1(.luzern, 1, 1, ziel, .beispiel, anzahl))
        }
        for id in ["", "ma-2-doppelt", "modul-v1-A-" + ziel, "fremde-seite"] {
            abweisen(&h, .lektionscheckV1(.luzern, 1, 1, id, .beispiel, 0))
        }
        abweisen(&h, .lektionscheckV1(.bern, 1, 1, ziel, .erklären, 0))
        abweisen(&h, .lektionscheckV1(.luzern, 2, 1, "ma-2-doppelt", .erklären, 0))
        #expect(try vorschlag(h, 100 + tag).fällig)
    }

    @Test func aufdeckenIstFreiwilligUndVeraendertKeineSpielwahl() throws {
        var h = Lernreise()
        let l = try #require(Lernmaterial.fachthemen(fach: .mathematik, stufe: 1, kanton: .luzern)
            .first { $0.id == ziel })
        let leer = h.bericht()
        var seite = Lernseite()
        seite.wechseln(.mitmachen)
        for _ in 1...3 { seite.aufdecken() }
        let hilfen = seite.hilfen
        seite.wechseln(.selbst)
        seite.aufdecken()
        #expect(seite.lesestoff(l) == [l.anwenden, l.vergleich])
        #expect(h.bericht() == leer && h.lektionen.einträge.isEmpty)
        let a = Lernreise.Aktion.lektionscheckV1(.luzern, 1, 0, ziel, .ausprobieren, hilfen)
        try #require(h.anwenden(.klassenmathe, zeit: 100) == true)
        try #require(h.anwenden(.wählen(1), zeit: 101) == true)
        abweisen(&h, a)
        try #require(h.anwenden(.beenden, zeit: 102) == true)
        let pause = try #require(h.pausen.first)
        try #require(h.anwenden(.legewegV1(.öffnen(.start)), zeit: 103) == true)
        abweisen(&h, a)
        try #require(h.anwenden(.legewegV1(.schliessen), zeit: 104) == true)
        try #require(h.anwenden(a, zeit: 105) == true)
        #expect(h.lektionen.einträge.first?.hilfen == 3 && h.verlauf.isEmpty)
        try #require(h.anwenden(.fortsetzen(pause.nummer), zeit: 106) == true)
        #expect(h.runde == pause && h.runde?.wahl == 1 && h.runde?.abgabe == nil)
    }

    @Test func alleAngabenUndHilfestufenMitPassendemWiedereinstieg() throws {
        let fälle: [(Lektionsheft.Angabe, Lernseite.Teil, String, Int)] = [
            (.erklären, .selbst, "Pause", 3), (.schritt, .mitmachen, "Mitmachen", 1),
            (.beispiel, .verstehen, "Verstehen", 1), (.ausprobieren, .selbst, "Selbst probieren", 1)
        ]
        let merkmale = ["Kein Tipp", "der Tipp geöffnet", "Tipp und ein Schritt", "Schritt und Lösungsweg"]
        for (art, teil, wort, tage) in fälle {
            #expect(art.einstieg == teil && art.vorschlag.contains(wort) && art.tage == tage)
            for hilfen in 0...3 {
                var h = Lernreise()
                try eintragen(&h, ziel, art, 100, hilfen: hilfen)
                let ab = 100 + Int64(tage) * tag
                let vor = try vorschlag(h, ab - 1)
                #expect(vor.termin == ab && !vor.fällig && vor.text.contains("vor dem Termin"))
                let jetzt = try vorschlag(h, ab)
                #expect(jetzt.fällig && jetzt.text.contains("jetzt dran"))
                let e = jetzt.eintrag
                #expect(e.angabe == art && e.hilfen == hilfen && e.hilfetext.contains(merkmale[hilfen]))
                #expect(e.bericht.contains(art.text) && e.bericht.contains(e.hilfetext))
                #expect(e.bericht.contains("nicht geprüft"))
            }
        }
    }

    @Test func frueheAngabeDarfDenTerminVerkuerzenAberNichtVerschieben() throws {
        var h = Lernreise()
        try eintragen(&h, ziel, .erklären, 100)
        let früher = try #require(h.lektionen.letzter(.luzern, ziel))
        try eintragen(&h, ziel, .schritt, 110, hilfen: 2)
        try eintragen(&h, ziel, .erklären, 120)
        let ab = 110 + tag
        let p = try vorschlag(h, ab)
        #expect(p.fällig && p.termin == ab && p.eintrag.zeit == 120)
        #expect(h.lektionen.plan(.luzern, 1, jetzt: ab).count == 1)
        try eintragen(&h, ziel, .erklären, ab)
        #expect(try vorschlag(h, ab).termin == ab + 3 * tag)
        #expect(h.lektionen.revision == 4 && h.lektionen.einträge.first == früher)
        #expect(h.lektionen.einträge.map(\.hilfen) == [0, 2, 0, 0])
    }

    @Test func vorschlaegeOrdnenFaelligeUnklareUndSpaetereTermineJeProfil() throws {
        var h = Lernreise()
        try eintragen(&h, ziel, .erklären, 0)
        try eintragen(&h, "ma-1-enten", .schritt, 100)
        try eintragen(&h, "ma-1-summe", .schritt, 110)
        try eintragen(&h, "ma-1-differenz", .beispiel, 110)
        try eintragen(&h, "ma-1-ergänzen", .erklären, 120)
        try #require(h.anwenden(.profil(.bern, 1), zeit: 130) == true)
        try eintragen(&h, ziel, .schritt, 140)
        let jetzt = tag + 110
        let lu = h.lektionen.plan(.luzern, 1, jetzt: jetzt)
        #expect(lu.map(\.id) == ["ma-1-enten", "ma-1-differenz", "ma-1-summe", ziel, "ma-1-ergänzen"])
        #expect(lu.filter(\.fällig).count == 3)
        #expect(h.lektionen.plan(.bern, 1, jetzt: jetzt).map(\.id) == [ziel])
        #expect(h.lektionen.plan(.luzern, 2, jetzt: jetzt).isEmpty)
        #expect(h.lektionen.letzter(.luzern, ziel)?.zeit == 0)
        #expect(h.lektionen.letzter(.bern, ziel)?.zeit == 140)
    }

    @Test func uhrwechselAuchInAndererKlasseTrenntDieFristen() throws {
        for wechsel: Int64 in [0, 90] {
            var h = Lernreise()
            try eintragen(&h, ziel, .beispiel, 100)
            for zeit in [Int64.min, 0, 99, Int64.max] {
                let p = try vorschlag(h, zeit)
                #expect(!p.fällig && p.termin == nil && p.text.contains("unklar"))
            }
            try #require(h.anwenden(.profil(.bern, 2), zeit: wechsel) == true)
            try #require(h.anwenden(.profil(.luzern, 1), zeit: 110) == true)
            #expect(try vorschlag(h, tag + 100).termin == nil)
            try eintragen(&h, ziel, .erklären, 120)
            #expect(try vorschlag(h, 120).termin == 120 + 3 * tag)
            #expect(h.lektionen.einträge.first?.zeit == 100)
        }
    }

    @Test func letzteErreichbareFristBleibtAuchBeiFrueherAngabeErhalten() throws {
        let maximum: Int64 = 253_402_300_799
        for art in [Lektionsheft.Angabe.schritt, .erklären] {
            let grenze = maximum - Int64(art.tage) * tag
            var gültig = Lernreise()
            try eintragen(&gültig, ziel, art, grenze)
            #expect(try vorschlag(gültig, maximum - 1).termin == maximum)
            try eintragen(&gültig, ziel, .erklären, grenze + 1)
            #expect(try vorschlag(gültig, maximum).fällig)
            var spät = Lernreise()
            try eintragen(&spät, ziel, art, grenze + 1)
            #expect(try vorschlag(spät, maximum).termin == nil)
        }
    }

    @Test func berichtZeigtEigeneAngabenUndZeitOhneUebungstexte() throws {
        var h = Lernreise()
        try eintragen(&h, ziel, .schritt, 100, hilfen: 2)
        try eintragen(&h, ziel, .ausprobieren, 0)
        let anfang = try #require(h.lektionen.einträge.first)
        let ende = try #require(h.lektionen.einträge.last)
        let text = h.bericht()
        let erste = try #require(text.range(of: anfang.bericht))
        let zweite = try #require(text.range(of: ende.bericht))
        #expect(erste.upperBound < zweite.lowerBound)
        #expect(text[..<erste.lowerBound].contains("1970-01-01T00:01:40Z"))
        #expect(text[erste.upperBound..<zweite.lowerBound].contains("Zeit offen"))
        #expect(!text.contains("1970-01-01T00:00:00Z"))
        let l = anfang.lektion
        let daten = try JSONEncoder().encode(h.schritte)
        let journal = String(decoding: daten, as: UTF8.self)
        #expect(journal.contains("lektionscheckV1") && journal.contains(l.id))
        for inhalt in [l.wissen, l.beispiel, l.versuchen, l.tipp, l.schritt, l.lösung, l.anwenden, l.vergleich] {
            #expect(!text.contains(inhalt) && !journal.contains(inhalt))
        }
    }

    private struct Ablage {
        let basis = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        func datei(_ profil: String) throws -> Reisespeicher {
            try Reisespeicher(basis: basis, profileID: profil) { $0.base64EncodedString() }
        }

        func weiter(_ h: inout Lernreise, _ profil: String, _ a: Lernreise.Aktion, _ zeit: Int64) throws {
            var neu = h
            try #require(neu.anwenden(a, zeit: zeit) == true)
            try datei(profil).speichern(neu, nach: h)
            h = try datei(profil).laden()
            try #require(h == neu)
            #expect(h.bericht() == neu.bericht())
        }
    }

    @Test func neustartNachJedemSchrittUndLoeschungNurImGewaehltenProfil() async throws {
        let a = Ablage()
        defer { try? FileManager.default.removeItem(at: a.basis) }
        var hase = Lernreise()
        var vogel = Lernreise()
        try a.weiter(&hase, "hase", .lektionscheckV1(.luzern, 1, 0, ziel, .schritt, 1), 100)
        try a.weiter(&vogel, "vogel", .lektionscheckV1(.luzern, 1, 0, ziel, .erklären, 0), 120)
        try a.weiter(&hase, "hase", .profil(.bern, 1), 99)
        try a.weiter(&hase, "hase", .lektionscheckV1(.bern, 1, 1, ziel, .beispiel, 3), 130)
        try a.weiter(&hase, "hase", .profil(.luzern, 1), 140)
        #expect(try vorschlag(hase, 3 * tag + 120).termin == nil)
        #expect(try vorschlag(vogel, 3 * tag + 120).fällig)
        #expect(hase.lektionen.letzter(.bern, ziel)?.hilfen == 3)
        #expect(hase.lektionen.letzter(.luzern, ziel)?.hilfen == 1)
        let alt = try a.datei("hase")
        let export = try await Reiseablage.gemeinsam.bericht(alt, erwartet: hase)
        #expect(export == hase.bericht() && !export.contains("hase"))
        try a.datei("hase").löschen(hase)
        #expect(try a.datei("hase").laden() == Lernreise())
        #expect(try a.datei("vogel").laden() == vogel)
        #expect(throws: Reisespeicher.Fehler.geändert) { try alt.löschen(hase) }
    }

    @Test func aelteresJournalOhneLektionsangabeWirdErstBeimSpeichernErgaenzt() throws {
        struct Hülle: Codable {
            let daten: Data
            let summe: String
        }
        let a = Ablage()
        defer { try? FileManager.default.removeItem(at: a.basis) }
        let datei = a.basis.appendingPathComponent("Lernreise/hase.json")
        let alt = #"{"profil":"hase","schritte":[{"aktion":{"profil":{"_0":"Bern","_1":2}},"zeit":80}],"version":"lernreise-v1"}"#
        let daten = Data(alt.utf8)
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        let roh = try encoder.encode(Hülle(daten: daten, summe: daten.base64EncodedString()))
        try FileManager.default.createDirectory(at: datei.deletingLastPathComponent(), withIntermediateDirectories: true)
        try roh.write(to: datei)
        var h = try a.datei("hase").laden()
        #expect(try Data(contentsOf: datei) == roh)
        #expect(h.lektionen.revision == 0 && h.kanton == .bern && h.stufe == 2)
        let neu = Lernreise.Aktion.lektionscheckV1(.bern, 2, 0, "ma-2-doppelt", .erklären, 0)
        try a.weiter(&h, "hase", neu, 120)
        #expect(h.lektionen.revision == 1 && h.lektionen.letzter(.bern, "ma-2-doppelt")?.zeit == 120)
        abweisen(&h, neu)
    }

    @Test func ruecksprungBeiDerAngabeSelbstVerhindertNeuenTermin() throws {
        for ort in Reisekanton.allCases {
            for art in Lektionsheft.Angabe.allCases {
                var h = Lernreise()
                if ort != h.kanton { try #require(h.anwenden(.profil(ort, 1), zeit: 100) == true) }
                try eintragen(&h, ziel, .schritt, 100_000)
                try eintragen(&h, ziel, art, 1)
                let neu = try vorschlag(h, 4 * tag)
                #expect(neu.eintrag.angabe == art && neu.termin == nil && !neu.fällig)
                #expect(Wiederblick(h, jetzt: 4 * tag).punkte.isEmpty)
                try eintragen(&h, ziel, .schritt, 2)
                #expect(try vorschlag(h, 2 + tag).fällig)
            }
        }
    }

    @Test func stimmeNenntAlleOptionenUndNurDieBestaetigbareAngabe() {
        let ansage = Lektionsheft.ansage(nil)
        for art in Lektionsheft.Angabe.allCases {
            #expect(ansage.contains(art.text) && !ansage.contains(art.vorschlag))
            let vorschau = Lektionsheft.ansage(art)
            #expect(vorschau.contains(art.text) && vorschau.contains(art.vorschlag))
            #expect(vorschau.contains(Lektionsheft.speicherhinweis) && !vorschau.contains("Gespeichert"))
        }
    }

    @Test func jederCheckHatSeineEigeneLektionUndDenRealenAbschnitt() throws {
        var ids = Set<String>(), abschnitte = Set<String>(), anzahl = 0
        for ort in Reisekanton.allCases {
            for klasse in 1...6 {
                var h = Lernreise()
                h.anwenden(.profil(ort, klasse), zeit: 100)
                let erlaubt = Set(Zielweg.angebot(ort, klasse).map(\.id))
                for fach in h.fächer {
                    let pfad = try #require(Lernpfad(fach: fach, stufe: klasse, kanton: ort))
                    for abschnitt in pfad.abschnitte {
                        for l in abschnitt.lektionen {
                            try eintragen(&h, l.id, .schritt, 101)
                            let e = try #require(h.lektionen.letzter(ort, l.id))
                            let weg = try #require(Lektionsweg(eintrag: e, heft: h.lektionen))
                            #expect(weg.lektion == l && weg.abschnitt.id == abschnitt.id)
                            #expect(erlaubt.contains(weg.abschnitt.id) && weg.kanton == ort)
                            #expect(weg.einstieg == .mitmachen && weg.grund.contains(e.angabe.text))
                            ids.insert(l.id)
                            abschnitte.insert(weg.abschnitt.id)
                            anzahl += 1
                        }
                    }
                }
            }
        }
        #expect(ids.count == 390 && abschnitte.count == 147 && anzahl == 756)
    }

    @Test func beimOeffnenNurAktuellerCheckUndRichtigerKanton() throws {
        var h = Lernreise()
        try eintragen(&h, ziel, .schritt, 100)
        let e = try #require(h.lektionen.einträge.last)
        let weg = try #require(Lektionsweg(eintrag: e, heft: h.lektionen))
        #expect(h.verfügbar(weg))
        try #require(h.anwenden(.profil(.bern, 1), zeit: 101) == true)
        #expect(!h.verfügbar(weg))
        try #require(h.anwenden(.profil(.luzern, 1), zeit: 102) == true)
        try eintragen(&h, ziel, .erklären, 103)
        #expect(!h.verfügbar(weg))
        #expect(Lektionsweg(eintrag: e, heft: h.lektionen) == nil)
        #expect(h.zieljournal.belege.isEmpty && h.verlauf.isEmpty)
    }

    @Test func aussageprobenInAllenFachbereichenUndOhneDoppelteTexte() throws {
        var ids = Set<String>(), fächer = Set<Reisefach>(), fragen = Set<String>(), aufträge = Set<String>()
        for ort in Reisekanton.allCases {
            for klasse in 1...6 {
                for fach in ort.fächer(stufe: klasse) {
                    for l in Lernmaterial.fachthemen(fach: fach, stufe: klasse, kanton: ort) {
                        guard let p = Aussageprobe.für(l), ids.insert(l.id).inserted else { continue }
                        #expect(fragen.insert(p.aussage).inserted)
                        #expect(p.id == l.id && !p.aussage.contains("|") && p.aussage != l.versuchen)
                        var test = p
                        test.wählen(false)
                        test.prüfen()
                        let folge = try #require(test.folge)
                        #expect(aufträge.insert(folge).inserted && folge != l.anwenden)
                        fächer.insert(fach)
                    }
                }
            }
        }
        #expect(ids == Set(Aussageprobe.katalog.keys) && ids.count == 50)
        #expect(fächer == Set(Reisefach.allCases))
        #expect(ids.filter { $0.hasSuffix("-v2") }.count == 25)
        #expect(ids.filter { $0.hasSuffix("-zusatz") }.count == 10)
    }

    @Test func keineLoesungDurchTippOderAuswahlUndKeineWertungDerTransferfrage() throws {
        for a in Aussageprobe.katalog.values {
            var probe = a
            probe.vergleichen()
            probe.prüfen()
            #expect(probe == a && probe.tipp == nil && probe.rückmeldung == nil)
            probe.helfen()
            probe.wählen(true)
            probe.wählen(false)
            probe.vergleichen()
            #expect(probe.tipp != nil && probe.wahl == false && probe.passend == nil)
            #expect(probe.folge == nil && probe.beispiel == nil && probe.rückmeldung == nil)
            probe.prüfen()
            let alt = probe
            probe.wählen(true)
            probe.prüfen()
            #expect(alt == probe && probe.rückmeldung?.contains("Tipp war geöffnet") == true)
            #expect(probe.folge != nil && probe.beispiel == nil)
            probe.vergleichen()
            #expect(probe.beispiel != nil && probe.passend == alt.passend)
            probe.vergleichen()
            #expect(probe == alt)
        }
    }

    @Test func farbfrageVeraetVorDerWahlKeineLoesung() throws {
        let index = Lernsuche(kanton: .luzern, stufe: 2)
        let f = try #require(index.auskunft("Was passiert, wenn ich weisse Deckfarbe in Blau mische?").faden)
        let seite = try #require(f.seite)
        #expect(seite.lektion.id == "gestalten-2-mischung-v1")
        #expect(f.quelle.contains(seite.lektion.id) && f.titel.contains("Aussage prüfen"))
        for t in [f.titel, f.text, f.quelle] {
            #expect(!t.lowercased().contains("heller") && !t.contains(seite.lektion.titel))
        }
        #expect(f.wechseln(.kurz).titel == seite.lektion.titel)
    }

    @Test func hausaufgabeUebernimmtDieAussageOhneEigenenText() throws {
        let index = Lernsuche(kanton: .luzern, stufe: 6)
        var b = Hausblatt(kanton: .luzern, klasse: 6)
        b.weg = "Mein eigener Weg bleibt hier."
        var gefunden = Set<String>()
        for ort in Reisekanton.allCases {
            let lokal = Lernsuche(kanton: ort, stufe: 6)
            var blatt = Hausblatt(kanton: ort, klasse: 6)
            blatt.weg = b.weg
            for probe in Aussageprobe.katalog.values {
                let antwort = lokal.auskunft(probe.kurzfrage)
                guard antwort.faden?.aussage?.id == probe.id else { continue }
                blatt.auftrag = probe.kurzfrage
                let fund = try #require(Lernsuche.Hausfund(blatt, in: lokal), "\(probe.id)")
                let f = try #require(fund.öffnen(ort, 6)?.faden)
                #expect(f == antwort.faden && f.sicht == .irrtum && f.titel == fund.titel)
                #expect(!f.text.contains(blatt.weg) && f.aussage?.wahl == nil)
                let anderer: Reisekanton = ort == .luzern ? .bern : .luzern
                #expect(fund.öffnen(anderer, 6) == nil && fund.öffnen(ort, 5) == nil)
                gefunden.insert(probe.id)
            }
        }
        #expect(gefunden.count == 50)
        b.auftrag = "Reimen sich Haus und Hand?"
        #expect(Lernsuche.Hausfund(b, in: index)?.öffnen(.luzern, 6)?.faden?.aussage?.id == "deutsch-1-reim-v1")
        b.weg = "Meine Adresse ist hier."
        #expect(Lernsuche.Hausfund(b, in: index) == nil)
    }

    @Test func kurzePrueffragenUndAussagenImAktivenFach() throws {
        var ids = Set<String>()
        for ort in Reisekanton.allCases {
            let index = Lernsuche(kanton: ort, stufe: 6)
            for klasse in 1...6 {
                for fach in ort.fächer(stufe: klasse) {
                    for l in Lernmaterial.fachthemen(fach: fach, stufe: klasse, kanton: ort) {
                        guard let probe = Aussageprobe.für(l) else { continue }
                        ids.insert(l.id)
                        for wortlaut in [probe.kurzfrage, probe.aussage, "Stimmt das? " + probe.aussage] {
                            #expect(wortlaut.count <= 160 && wortlaut.utf8.count <= 600)
                            let f = index.auskunft(wortlaut)
                            let weg = try #require(f.faden, "\(l.id) · \(wortlaut) · \(f.antwort)")
                            #expect(weg.seite?.lektion == l && weg.sicht == .irrtum)
                            #expect(weg.quelle.contains(l.id) && weg.text.contains(probe.aussage))
                            #expect(weg.aussage == probe && weg.vergleich == nil && weg.lesefach == .deutsch)
                            #expect(!f.fortsetzung && f.vorschläge.isEmpty && f.stellen.isEmpty)
                        }
                    }
                }
            }
        }
        #expect(ids.count == 50)
    }

    @Test func zeitwortImUnterrichtOderAktuelleMeldung() throws {
        let index = Lernsuche(kanton: .luzern, stufe: 5)
        let vorher = try #require(index.auskunft("Ist half past six am Morgen halb sieben?").faden)
        #expect(vorher.aussage?.id == "englisch-5-uhr-v1")
        for aktuell in ["Wie spät ist es jetzt?", "Fährt der Zug heute Abend ab?",
                        "Was passiert morgen?", "Wie spät ist es gerade?"] {
            let f = index.auskunft(aktuell, nach: vorher)
            #expect(f.antwort == .zeitabhängig && f.faden == nil && !f.fortsetzung)
        }
        let anfang = Lernsuche(kanton: .bern, stufe: 1)
        #expect(anfang.auskunft("Gegenbeispiel", nach: vorher).faden == nil)
        #expect(anfang.auskunft("Ist half past six am Morgen halb sieben?").faden == nil)
    }

    @Test func pruefungLaesstHilferufUndKontaktangabenVorgehen() throws {
        let index = Lernsuche(kanton: .luzern, stufe: 1)
        let vorher = try #require(index.auskunft("Reimen sich Haus und Hand?").faden)
        let hilfe = index.auskunft("Ich habe Angst. Reimen sich Haus und Hand?", nach: vorher)
        #expect(hilfe.antwort == .hilfe && hilfe.faden == nil)
        let privat = index.auskunft("Reimen sich Haus und Hand? Meine Adresse ist hier.", nach: vorher)
        #expect(privat.antwort == .persönlich && privat.faden == nil)
        let lang = index.auskunft(String(repeating: " ", count: 161) + "Reimen sich Haus und Hand?", nach: vorher)
        #expect(lang.antwort == .zuLang && lang.faden == nil)
    }

    @Test func umformulierteZahlenUndVerneinungenBleibenOffen() throws {
        let index = Lernsuche(kanton: .luzern, stufe: 6)
        for frage in ["Wie viel länger sind 0,8 Meter als 0,76 Meter?",
                      "Reimen sich Haus und Hand?",
                      "Kann ich den dritten Schlag betonen und das Tempo halten?"] {
            let f = try #require(index.auskunft(frage).faden)
            #expect(f.sicht == .irrtum && f.aussage != nil)
        }
        for frage in ["Wie viel länger sind 08 Meter als 0,76 Meter?",
                      "Wie viel länger sind 0,8 Meter als 0,77 Meter?",
                      "Reimen sich Haus und Hand nicht?", "Reimen sich Haus und Maus?",
                      "Kann ich den dritten Schlag betonen und das Tempo verdoppeln?"] {
            #expect(Lernsuche.aussageID(frage) == nil)
            #expect(index.auskunft(frage).faden?.sicht != .irrtum)
        }
    }

    @Test func nachfrageOeffnetNurDieProbeDerGewaehltenSeite() throws {
        let index = Lernsuche(kanton: .luzern, stufe: 1)
        let a = try #require(index.auskunft("Reimen sich Haus und Hand?").faden)
        let seite = a.wechseln(.kurz)
        #expect(seite.auswahl.contains(.irrtum) && seite.sicht == .kurz)
        for text in ["Stimmt das?", "Gegenbeispiel"] {
            let f = index.auskunft(text, nach: seite)
            #expect(f.fortsetzung && f.faden == a && f.faden?.aussage?.rückmeldung == nil)
            #expect(index.auskunft(text).faden == nil)
        }
        let l = try #require(seite.seite?.lektion)
        let frei = Fragefaden(Lernsuche.Treffer(lektion: l, art: .kurzantwort(titel: "A", erklärung: "B")))
        #expect(frei.aussage == nil && !frei.auswahl.contains(.irrtum))
    }

    @Test func beideEntscheidungenProAussageUndBeispielErstAufWunsch() throws {
        let richtig: Set<String> = [
            "informatik-1-muster-v2", "informatik-4-pixel-v2", "musik-6-tempozahl-v2",
            "gestalten-2-bildteil-v2", "gestalten-6-perspektive-v2", "technik-3-modell-v2",
            "technik-5-massstab-v2", "sport-1-richtung-v2", "sport-2-wechsel-v2",
            "sport-3-bogen-v2", "sport-5-rhythmus-v2", "sport-6-plan-v2", "deutsch-3-wortbau-v1",
            "englisch-5-uhr-v1", "franzoesisch-4-ort-v1", "nmg-3-schatten-v1", "bne-4-reparatur-v1",
            "ma-1-doppelt", "ma-2-ergänzen", "ma-3-summe", "mathematik-5-komma-zusatz", "bne-1-spuren-zusatz",
            "bne-2-namen-zusatz", "bne-4-nachfragen-zusatz", "bne-5-wege-zusatz"
        ]
        #expect(richtig.isSubset(of: Set(Aussageprobe.katalog.keys)) && richtig.count == 25)
        for p in Aussageprobe.katalog.values {
            for wahl in [true, false] {
                var test = p
                test.wählen(wahl)
                test.prüfen()
                #expect(test.passend == (wahl == richtig.contains(p.id)), "\(p.id)")
                #expect(test.tipp == nil && test.beispiel == nil && test.rückmeldung != nil)
                test.helfen()
                #expect(test.tipp == nil)
            }
        }
    }

    private func vorbereitet(_ probe: Aussageprobe) -> Aussageprobe {
        var p = probe
        p.wählen(true)
        p.prüfen()
        return p
    }

    @Test func erstDieWahlDannDieDreiIdeen() {
        for var p in Aussageprobe.katalog.values {
            #expect(p.antworten(0) == nil && p.hinsehen == nil && p.rückfrage == nil)
            p.helfen()
            p.wählen(false)
            #expect(p.antworten(0) == nil)
            p.prüfen()
            #expect(p.antworten(-1) == nil && p.antworten(6) == nil)
            #expect(p.antworten(0)?.lektion == p.id && p.beispiel == nil)
            p.vergleichen()
            #expect(p.hinsehen != nil && p.rückfrage?.hasSuffix("?") == true)
            p.vergleichen()
            #expect(p.hinsehen == nil && p.rückfrage == nil && p.beispiel == nil)
        }
    }

    @Test func dreiBeispieleInSechsFolgenMitJederWahl() throws {
        var prüfungen = 0
        let urteile: [Antwortvergleich.Urteil] = [.passt, .falsch, .offen]
        let folgen = [[0,1,2], [0,2,1], [1,0,2], [1,2,0], [2,0,1], [2,1,0]]
        for a in Aussageprobe.katalog.values {
            let p = vorbereitet(a)
            var varianten = Set<[String]>()
            for (index, folge) in folgen.enumerated() {
                var spiel = try #require(p.antworten(index))
                var texte = [String]()
                for nr in 1...3 {
                    let erwartet = urteile[folge[nr - 1]]
                    #expect(spiel.nummer == nr && spiel.wahl == nil && !spiel.geprüft)
                    #expect(spiel.einordnung == nil && spiel.erklärung == nil && !spiel.beendet)
                    texte.append(spiel.antwort)
                    for wahl in urteile {
                        var versuch = spiel
                        versuch.wählen(wahl, für: nr)
                        #expect(versuch.erklärung == nil && versuch.einordnung == nil)
                        versuch.prüfen(für: nr)
                        let text = try #require(versuch.erklärung)
                        #expect(versuch.einordnung == erwartet)
                        #expect(text.contains("passend eingeordnet") == (erwartet == wahl))
                        #expect(text.contains("Frag nach.") == (erwartet == .offen))
                        #expect(versuch.beendet == (nr == 3))
                        prüfungen += 1
                    }
                    spiel.wählen(.offen, für: nr)
                    spiel.prüfen(für: nr)
                    spiel.weiter(von: nr)
                }
                #expect(Set(texte).count == 3 && spiel.beendet)
                varianten.insert(texte)
            }
            #expect(varianten.count == 6 && p.beispiel == nil)
        }
        #expect(prüfungen == 2700)
    }

    @Test func alteWahlUndDoppeltesWeiterBleibenOhneWirkung() throws {
        let p = vorbereitet(try #require(Aussageprobe.katalog[ziel]))
        var spiel = try #require(p.antworten(2))
        let leer = spiel
        spiel.weiter(von: 1)
        spiel.prüfen(für: 1)
        spiel.wählen(.offen, für: 2)
        #expect(spiel == leer)
        for nr in 1...3 {
            spiel.wählen(.falsch, für: nr)
            spiel.wählen(.passt, für: nr)
            spiel.prüfen(für: nr)
            let geprüft = spiel
            spiel.wählen(.offen, für: nr)
            spiel.prüfen(für: nr)
            #expect(spiel == geprüft && spiel.wahl == .passt)
            spiel.weiter(von: nr)
            let danach = spiel
            spiel.weiter(von: nr)
            spiel.wählen(.falsch, für: nr)
            spiel.prüfen(für: nr)
            #expect(spiel == danach)
        }
        #expect(spiel.beendet && spiel.nummer == 3)
    }

    @Test func einPunktIstEinTrefferUndNurSchauenBleibtOffen() throws {
        let p = vorbereitet(try #require(Aussageprobe.katalog["sport-1-punkte-v2"]))
        var a = try #require(p.antworten(0))
        #expect(a.antwort.contains("Einen Punkt"))
        a.wählen(.passt, für: 1)
        a.prüfen(für: 1)
        #expect(a.einordnung == .passt)
        a.weiter(von: 1)
        #expect(a.antwort.contains("Zwei Punkte"))
        a.wählen(.offen, für: 2)
        a.prüfen(für: 2)
        #expect(a.einordnung == .falsch && a.erklärung?.contains("Widerspruch") == true)
        a.weiter(von: 2)
        #expect(a.antwort.contains("schaue"))
        a.wählen(.falsch, für: 3)
        a.prüfen(für: 3)
        #expect(a.einordnung == .offen && a.erklärung?.contains("Welcher Ball") == true)
    }

    @Test func reimantwortIstKeineBewertungDesEigenenWeges() throws {
        var p = vorbereitet(try #require(Aussageprobe.katalog["deutsch-1-reim-v1"]))
        p.vergleichen()
        let alt = p
        var spiel = try #require(p.antworten(3))
        #expect(spiel.antwort.hasPrefix("Hut"))
        spiel.wählen(.passt, für: 1)
        spiel.prüfen(für: 1)
        #expect(spiel.erklärung?.contains("Enden") == true)
        #expect(p == alt && p.passend == false && p.beispiel?.contains("Maus") == true)
        #expect(p.rückfrage?.contains("Haus und Hut") == true)
        let neu = try #require(p.antworten(3))
        #expect(neu.wahl == nil && neu.einordnung == nil)
    }

    @Test func anleitungNenntTastenUndWahlOhneVorzeitigeAntwort() throws {
        for var p in Aussageprobe.katalog.values {
            #expect(p.bedienung.contains("Haken") && p.bedienung.contains("Kreuz"))
            #expect(!p.bedienung.contains("Du hast"))
            p.wählen(true)
            #expect(p.bedienung.contains("«Stimmt» gewählt"))
            p.wählen(false)
            p.helfen()
            #expect(p.bedienung.contains("«Stimmt nicht» gewählt") && p.bedienung.contains("Hinweis ist offen"))
            #expect(p.passend == nil && p.rückmeldung == nil && p.folge == nil)
            p.prüfen()
            #expect(p.bedienung.contains("zeichnen") && p.bedienung.contains("drei Karten"))
            var a = try #require(p.antworten(0))
            #expect(a.bedienung.contains("Fragezeichen"))
            a.wählen(.offen, für: 1)
            #expect(a.bedienung.contains("«Da fehlt noch etwas» gewählt") && a.erklärung == nil)
            a.prüfen(für: 1)
            #expect(a.bedienung.contains("nächsten Idee"))
        }
    }

    @Test func zweiterWegPasstZumBeispielUndZurRueckfrage() throws {
        var ids = Set<String>(), ideen = Set<String>()
        for var p in Aussageprobe.katalog.values {
            p = vorbereitet(p)
            p.vergleichen()
            let beispiel = try #require(p.beispiel)
            let warum = try #require(p.hinsehen)
            let frage = try #require(p.rückfrage)
            var spiel = try #require(p.antworten(1))
            #expect(spiel.antwort == beispiel)
            for n in 1...3 {
                #expect(!spiel.antwort.isEmpty && !spiel.antwort.contains("|"))
                ideen.insert(spiel.antwort)
                spiel.wählen(.offen, für: n)
                spiel.prüfen(für: n)
                if n == 1 { #expect(spiel.erklärung?.contains(warum) == true) }
                if n == 2 { #expect(spiel.erklärung?.contains(frage) == true) }
                spiel.weiter(von: n)
            }
            ids.insert(spiel.lektion)
        }
        #expect(ids.count == 50 && ideen.count == 150)
    }

    @Test func knoepfeHabenJeEineFarbeUndDieWaageVergleichtGesamtgewichte() throws {
        let p = vorbereitet(try #require(Aussageprobe.katalog["ma-1-summe"]))
        #expect(p.folge?.contains("einen roten und einen blauen") == true)
        var w = vorbereitet(try #require(Aussageprobe.katalog["ma-5-ausgleich"]))
        w.vergleichen()
        #expect(w.beispiel?.contains("zusammen genauso schwer") == true)
    }

    @Test func entwurfsgrenzeVerhindertAbschneidenBestehenderZeichen() {
        let alt = String(repeating: "ä", count: 599) + "Z"
        #expect(Aussageprobe.entwurfZulässig(alt))
        #expect(!Aussageprobe.entwurfZulässig("B" + alt))
        #expect(Aussageprobe.entwurfZulässig(""))
        #expect(!Aussageprobe.entwurfZulässig(String(repeating: "🐈", count: 601)))
        #expect(!Aussageprobe.entwurfZulässig("e" + String(repeating: "\u{0301}", count: 1300)))
        for var p in Aussageprobe.katalog.values {
            p = vorbereitet(p)
            #expect(p.offeneIdee == nil)
            p.vergleichen()
            let spiel = p.antworten(4)
            #expect(spiel?.antwort == p.offeneIdee && p.offeneIdee != p.beispiel)
        }
    }
}

extension LektionsheftTests {
    @Test func fruehereUndPraezisierteAussagenOeffnenDieGleicheKarte() throws {
        let erwartung = [
            "nmg-4-vergleich-v2": false,
            "informatik-1-muster-v2": true,
            "sport-1-richtung-v2": true,
            "sport-2-wechsel-v2": true,
            "sport-4-beobachtung-v2": false
        ]
        #expect(Set(erwartung.keys) == Set(Lernsuche.frühereAussagen.keys))
        for (id, stimmt) in erwartung {
            let alt = try #require(Lernsuche.frühereAussagen[id])
            let karte = try #require(Aussageprobe.katalog[id])
            #expect(alt != karte.aussage)
            for wortlaut in [alt, karte.aussage] {
                for eingabe in [wortlaut, "Stimmt das? " + wortlaut] {
                    #expect(Lernsuche.aussageID(eingabe) == id)
                    #expect(Lernsuche.aussageID("Nicht so. " + eingabe) == nil)
                }
            }
            for wert in [false, true] {
                var p = karte
                p.wählen(wert)
                #expect(p.passend == nil && p.rückmeldung == nil)
                p.prüfen()
                #expect(p.passend == (wert == stimmt))
                #expect(p.rückmeldung != nil && p.beispiel == nil)
            }
        }
    }

    @Test func lesetextUndFrageGetrenntNurAusDerSichtbarenRunde() throws {
        let fälle = [
            ("deutsch-1-lesen-zusatz",
             "«Eine Nuss liegt im Boot. Ein Hut liegt neben dem Boot.»", "Was liegt im Boot?",
             "«Im Glas ist Saft. Neben dem Glas liegt eine Birne.»", "Wo ist die Birne?"),
            ("deutsch-1-spur-v1",
             "«Der Bär malt. Der Fuchs liest.»", "Wer malt?",
             "«Ein Käfer krabbelt. Ein Vogel singt.»", "Was tut der Käfer?")
        ]
        func prüfe(_ r: Lektionswahl, _ l: Lernlektion, _ text: String, _ frage: String) throws {
            let teile = r.lesefrage
            let lesetext = try #require(teile.lesetext)
            #expect(lesetext == text && teile.frage == frage)
            #expect(lesetext + " " + teile.frage == (r.neueFrage ?? r.frage))
            for teil in [lesetext, teile.frage] {
                let ton = Lesestück.aufteilen(l.sprechtext(teil), fach: l.fach)
                #expect(ton.map(\.text) == [teil] && ton.map(\.fach) == [.deutsch])
            }
        }
        for ort in Reisekanton.allCases {
            let lektionen = Lernmaterial.fachthemen(fach: .deutsch, stufe: 1, kanton: ort)
            for (id, text, frage, neu, anschluss) in fälle {
                let l = try #require(lektionen.first { $0.id == id })
                for vorne in [true, false] {
                    for tipp in [false, true] {
                        var r = try #require(Lektionswahl.für(l, mitTipp: tipp, passendZuerst: vorne))
                        let start = r
                        try prüfe(r, l, text, frage)
                        #expect(r == start && r.tippOffen == tipp)
                        #expect(r.neueFrage == nil && r.richtigeAntwort == nil && r.beispiel == nil)
                        r.ausführen(.wählen(vorne ? 1 : 0))
                        r.ausführen(.prüfen)
                        try #require(r.phase == .überdenken && r.tippOffen)
                        try prüfe(r, l, text, frage)
                        #expect(r.begründung == nil && r.richtigeAntwort == nil && r.neueFrage == nil)
                        if vorne {
                            r.ausführen(.wählen(0))
                            r.ausführen(.prüfen)
                        } else {
                            r.ausführen(.zeigen)
                        }
                        try #require(r.phase == .begründen)
                        try prüfe(r, l, text, frage)
                        r.ausführen(.anwenden)
                        try #require(r.phase == .anwenden && r.beispiel == nil)
                        try prüfe(r, l, neu, anschluss)
                        let verdeckt = r
                        r.ausführen(.vergleichen)
                        try #require(r.beispiel != nil)
                        try prüfe(r, l, neu, anschluss)
                        r.ausführen(.verdecken)
                        try prüfe(r, l, neu, anschluss)
                        #expect(r == verdeckt)
                    }
                }
            }
        }
    }

    @Test func lesestelleInAllenKlassenUndZitateImAuftrag() throws {
        let erste: Set<String> = [
            "deutsch-1-lesen-zusatz", "deutsch-1-spur-v1", "deutsch-2-ablauf-v1", "deutsch-2-spur-zusatz",
            "deutsch-3-anleitung-zusatz", "deutsch-3-perspektive-v1", "deutsch-3-verb-v1",
            "deutsch-4-hinweis-v1", "deutsch-4-notiz-zusatz", "deutsch-4-synonym-v1", "deutsch-4-ueberschrift-zusatz",
            "deutsch-5-bezug-v1", "deutsch-5-fakten-zusatz", "deutsch-5-stichworte-zusatz", "deutsch-5-vergleich-v1",
            "deutsch-6-indirekt-v1", "deutsch-6-sicht-v1", "deutsch-6-ueberarbeiten-zusatz", "deutsch-6-zusammenfassen-zusatz"
        ]
        let nächste: Set<String> = [
            "deutsch-1-lesen-zusatz", "deutsch-1-spur-v1", "deutsch-2-ablauf-v1", "deutsch-2-spur-zusatz",
            "deutsch-3-anleitung-zusatz", "deutsch-3-perspektive-v1", "deutsch-4-hinweis-v1",
            "deutsch-4-synonym-v1", "deutsch-4-ueberschrift-zusatz", "deutsch-5-bezug-v1", "deutsch-6-sicht-v1"
        ]
        var getrennt = 0
        var zusammen = 0
        for (id, felder) in Lektionswahl.katalog {
            let l = try wahllektion(id)
            var r = try #require(Lektionswahl.für(l, passendZuerst: true))
            for spalte in [1, 6] {
                let original = felder[spalte]
                let teil = r.lesefrage
                if (spalte == 1 ? erste : nächste).contains(id) {
                    let zitat = try #require(teil.lesetext)
                    #expect(zitat.hasPrefix("«") && zitat.hasSuffix("»"))
                    #expect(zitat.filter { $0 == "»" }.count == 1)
                    #expect((zitat + " " + teil.frage).utf8.elementsEqual(original.utf8))
                    if id == "deutsch-4-synonym-v1" && spalte == 6 {
                        #expect(teil.frage == "Ersetze «eben».")
                    }
                    getrennt += 1
                } else {
                    #expect(teil.lesetext == nil && teil.frage == original)
                    zusammen += 1
                }
                if spalte == 1 {
                    r.ausführen(.wählen(0))
                    r.ausführen(.prüfen)
                    r.ausführen(.anwenden)
                }
            }
        }
        #expect(getrennt == 30 && zusammen == 650)
    }
}
