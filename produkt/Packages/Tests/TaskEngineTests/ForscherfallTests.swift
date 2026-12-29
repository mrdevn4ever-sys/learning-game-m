import Testing
import TaskEngine

struct ForscherfallTests {
    @Test func papierauftraegeBeiderKantoneMitEindeutigerNummer() throws {
        for ort in Reisekanton.allCases {
            var ids = Set<String>()
            for k in 1...6 {
                let alle = Papierauftrag.auswahl(ort, klasse: k, fach: nil, suche: "")
                #expect(alle.count == 18)
                for (i, p) in alle.enumerated() {
                    let nr = String(k) + "." + (i < 9 ? "0" : "") + String(i + 1)
                    #expect(p.nummer == nr)
                    let neu = ids.insert(p.id).inserted
                    #expect(neu)
                    let f = try #require(Forscherfall.forschungsfall(p.id))
                    #expect(f.klasse == k && f.code == p.code && f.titel == p.geschichte && f.fach == p.fach)
                    #expect(p == Papierauftrag(f))
                }
                for (fach, anzahl) in [(Reisefach.deutsch, 2), (.nmg, 14), (.informatik, 2), (.musik, 0)] {
                    let liste = Papierauftrag.auswahl(ort, klasse: k, fach: fach, suche: "  ")
                    #expect(liste.count == anzahl)
                    #expect(liste == alle.filter { $0.fach == fach })
                }
            }
            #expect(ids.count == 108)
        }
    }

    @Test func papierSucheMitFallUndGetrennterStationsklasse() {
        for ort in Reisekanton.allCases {
            for suche in ["  1.01 ", "VERZAUBERTE", "Es klopft am Tor", "D.6.C.1.c", "wer es früher war"] {
                let treffer = Papierauftrag.auswahl(ort, klasse: 1, fach: nil, suche: suche)
                #expect(treffer.map(\.id) == ["deutsch-1-tor-forschen-v1"], "\(suche)")
                #expect(Papierauftrag.auswahl(ort, klasse: 1, fach: .nmg, suche: suche).isEmpty)
            }
            #expect(Papierauftrag.auswahl(ort, klasse: 2, fach: nil, suche: "D.6.C.1.c").isEmpty)
            #expect(Papierauftrag.auswahl(ort, klasse: 1, fach: nil, suche: "einst im Schloss").isEmpty)
            #expect(Papierauftrag.auswahl(ort, klasse: 1, fach: nil, suche: "1.07").first?.id == "spur-1-1-v1")
        }
    }

    @Test func papierErstEigeneIdeeDannFrageUndBeobachtung() throws {
        var fragen = Set<String>(), vergleiche = Set<String>()
        for f in Forscherfall.alle + Forscherfall.spuren {
            let p = try #require(Papierauftrag(f))
            var a = Papierweg(p)
            a.umschalten()
            a.weiterarbeiten()
            #expect(a.frage == nil && a.vergleich == nil && a.anleitung == nil && !a.erneut)
            a.öffnen(.zeigen)
            let frage = try #require(a.frage)
            #expect(frage.hasSuffix("?") && a.vergleich == nil && frage != p.aufgabe)
            fragen.insert(frage)
            let vorher = a
            a.öffnen(.hilfe)
            #expect(a == vorher)
            a.umschalten()
            let vergleich = try #require(a.vergleich)
            #expect(vergleich != frage && !vergleich.isEmpty)
            vergleiche.insert(vergleich)
            a.umschalten()
            #expect(a == vorher)
            a.umschalten()
            a.weiterarbeiten()
            #expect(a.erneut && a.frage == nil && a.vergleich == nil && a.wunsch == nil)
            a.öffnen(.zeigen)
            #expect(a.frage == frage && a.anleitung != vorher.anleitung && a.vergleich == nil)
            #expect(Papierweg(p).frage == nil && Papierweg(p).vergleich == nil)
        }
        #expect(fragen.count == 108 && vergleiche.count == 108)
    }

    @Test func papierHilfeOhneVorgetaeuschteBearbeitung() throws {
        for f in Forscherfall.alle + Forscherfall.spuren {
            let p = try #require(Papierauftrag(f))
            var hilfe = Papierweg(p), eigen = Papierweg(p)
            hilfe.öffnen(.hilfe)
            eigen.öffnen(.zeigen)
            #expect(hilfe.wunsch == .hilfe && hilfe.anleitung != eigen.anleitung)
            #expect(hilfe.frage == eigen.frage && hilfe.vergleich == nil)
            hilfe.umschalten()
            eigen.umschalten()
            #expect(hilfe.vergleich == eigen.vergleich && hilfe.gemeinsam)
            hilfe.weiterarbeiten()
            #expect(hilfe.vergleich == nil && hilfe.frage == nil)
            #expect(eigen.gemeinsam)
        }
    }

    @Test func papierNurVorgegebenerHinweisBeiHilferuf() {
        for s in ["Hilf mir!", "Ich bin jetzt in Gefahr!", "Hilfe, wir sind in Not. Meine Adresse"] {
            #expect(Papierweg.hilferuf(s) == Hausblatt.Hinweis.hilfe.text)
        }
        for s in ["", "Eine Krone", "Wir sind in einem Märchen.", "Ich bin der Frosch.", "Die Blume ist gelb."] {
            #expect(Papierweg.hilferuf(s) == nil)
        }
    }

    @Test func alleBelegeMitBeidenPositionenUndKorrektur() throws {
        var fragen = Set<String>()
        var anzahl = 0
        for f in Forscherfall.alle + Forscherfall.spuren {
            var r = Forscherrunde(f)
            #expect(Forscherprobe(r, vertauscht: false) == nil)
            r.aufdecken()
            r.deuten(f.passend)
            r.begründen(f.grund)
            r.vergleichen()
            r.weiter()
            #expect(Forscherprobe(r, vertauscht: true) == nil)
            r.übertragen(f.folgeindex)
            let vorher = r
            let referenz = try #require(Forscherprobe(r, vertauscht: false))
            let neu = fragen.insert(referenz.frage).inserted
            #expect(neu && referenz.frage.hasSuffix("?") && referenz.frage != f.folgefrage)
            #expect(referenz.angebote.count == 2 && referenz.angebote[0] != referenz.angebote[1])
            for position in 0...1 {
                for mitTipp in [true, false] {
                    var ü = try #require(Forscherprobe(r, vertauscht: position == 1))
                    #expect(ü.angebote[position] == referenz.angebote[0])
                    #expect(ü.angebote[1 - position] == referenz.angebote[1])
                    ü.erneut()
                    ü.wählen(-1)
                    ü.wählen(2)
                    ü.prüfen()
                    #expect(ü.wahl == nil && !ü.geprüft && ü.tipp == nil && ü.hinweis == nil)
                    if mitTipp { ü.helfen() }
                    #expect((ü.tipp != nil) == mitTipp)
                    var direkt = ü
                    direkt.wählen(position)
                    direkt.prüfen()
                    #expect(direkt.stimmt && direkt.hinweis?.hasPrefix("Das passt.") == true)
                    ü.wählen(1 - position)
                    ü.prüfen()
                    #expect(ü.geprüft && !ü.stimmt && ü.hinweis?.contains("noch einmal") == true)
                    let alt = ü
                    ü.helfen()
                    ü.wählen(position)
                    ü.prüfen()
                    #expect(ü == alt)
                    ü.erneut()
                    #expect(ü.tipp != nil && ü.wahl == nil && ü.hinweis == nil)
                    let tipp = try #require(ü.tipp)
                    #expect(alt.hinweis?.hasSuffix(tipp) == true)
                    ü.wählen(position)
                    ü.prüfen()
                    let gelöst = ü
                    #expect(ü.stimmt && ü.hinweis?.hasPrefix("Jetzt passt es.") == true)
                    let text = try #require(direkt.hinweis)
                    #expect(ü.hinweis?.hasSuffix(String(text.dropFirst("Das passt. ".count))) == true)
                    ü.erneut()
                    #expect(ü == gelöst && r == vorher)
                    anzahl += 1
                }
            }
        }
        #expect(fragen.count == 108 && anzahl == 432)
    }

    @Test func sechsVerschiedeneArbeitsweisenJeFall() throws {
        for f in Forscherfall.alle + Forscherfall.spuren {
            var aufträge = Set<String>()
            for n in 0..<6 {
                var r = Forscherrunde(f)
                r.aufdecken()
                if n == 4 { r.helfen() }
                r.deuten(n == 0 || n == 2 ? (f.passend + 1) % 3 : f.passend)
                r.begründen(n == 0 || n == 1 ? (f.grund + 1) % 3 : f.grund)
                r.vergleichen()
                let ursprünglich = r.erster
                if n < 3 {
                    r.überdenken()
                    r.deuten(f.passend)
                    r.begründen(f.grund)
                    r.vergleichen()
                }
                r.weiter()
                r.übertragen(n == 3 ? (f.folgeindex + 1) % 3 : f.folgeindex)
                let p = try #require(Forscherprobe(r, vertauscht: false))
                aufträge.insert(p.auftrag)
                #expect(r.erster == ursprünglich)
            }
            #expect(aufträge.count == 6)
        }
    }

    @Test func tippUndAndererWegBleibenBeimRichtigenVergleich() throws {
        for f in Forscherfall.spuren + Forscherfall.alle {
            for n in 0...2 {
                var r = Forscherrunde(f)
                r.aufdecken()
                for _ in 0..<n { r.helfen() }
                r.deuten((f.passend + 1) % 3)
                r.begründen((f.grund + 1) % 3)
                r.vergleichen()
                let alt = try #require(r.erster)
                let erwartet = ["kein Tipp", "der Tipp", "zwei Hilfen"][n]
                #expect(alt.hilfetext.contains(erwartet))
                r.überdenken()
                r.deuten(f.passend)
                r.begründen(f.grund)
                r.vergleichen()
                #expect(r.erster == alt && r.letzter?.hilfetext.contains("zwei Hilfen") == true)
            }
        }
    }

    @Test func vollstaendigeAuswahlMitNeuerSzeneInJedemFall() {
        #expect(Forscherfall.alle.count == 36)
        #expect(Set(Forscherfall.alle.map(\.id)).count == 36)
        #expect(Set(Forscherfall.alle.map(\.folgefrage)).count == 36)
        for ort in Reisekanton.allCases {
            for k in 0...7 {
                for f in Reisefach.allCases {
                    let vorhanden = Forscherfall.auswahl(f, klasse: k, kanton: ort)
                    let erwartet = (1...6).contains(k) && [Reisefach.deutsch, .informatik, .nmg].contains(f)
                    #expect(vorhanden.count == (erwartet ? 2 : 0))
                    for fall in vorhanden {
                        #expect(fall.klasse == k && fall.fach == f)
                        #expect(fall.vermutungen.count == 3 && fall.gruende.count == 3 && fall.folgeideen.count == 3)
                        #expect(fall.vorgriff == fall.grenze.hasPrefix("Vorgriff"))
                        #expect(fall.hilfe != fall.darstellung && fall.darstellung != fall.erklaerung)
                    }
                }
            }
        }
    }

    @Test func jedeKombinationVonIdeeGrundUndAnwendung() {
        var zweige = 0
        for fall in Forscherfall.alle {
            for idee in 0..<3 {
                for grund in 0..<3 {
                    var r = Forscherrunde(fall)
                    r.vermuten(idee)
                    r.aufdecken()
                    r.deuten(idee)
                    r.begründen(grund)
                    r.vergleichen()
                    let erwartet: Forscherrunde.Abgleich
                    if idee == fall.passend { erwartet = grund == fall.grund ? .beides : .nurIdee }
                    else { erwartet = grund == fall.grund ? .nurGrund : .offen }
                    #expect(r.erster?.abgleich == erwartet)
                    #expect(r.erster?.spur == .beibehalten)
                    #expect(r.erster?.nachRückmeldung == false)
                    #expect(r.erster == r.letzter)
                    let vorher = r.erster
                    r.weiter()
                    for anwendung in 0..<3 {
                        var folge = r
                        folge.übertragen(anwendung)
                        folge.übertragen((anwendung + 1) % 3)
                        folge.erklären()
                        #expect(folge.folge == anwendung && folge.schritt == .rückblick)
                        #expect(!folge.folgeErklärt && folge.erster == vorher)
                        zweige += 1
                    }
                }
            }
        }
        #expect(zweige == 972)
    }

    @Test func gleichesErgebnisMitUndOhneVorgezogeneErklaerung() {
        for fall in Forscherfall.alle {
            var basis = Forscherrunde(fall)
            basis.vermuten((fall.passend + 1) % 3)
            basis.aufdecken()
            var eigene = basis
            var gezeigt = basis
            gezeigt.erklären()
            eigene.deuten(fall.passend)
            eigene.begründen(fall.grund)
            eigene.vergleichen()
            gezeigt.deuten(fall.passend)
            gezeigt.begründen(fall.grund)
            gezeigt.vergleichen()
            #expect(eigene.erster?.spur == .geändert)
            #expect(gezeigt.erster?.spur == .nachErklärung)
            #expect(eigene.erster?.abgleich == .beides && gezeigt.erster?.abgleich == .beides)
            eigene.erklären()
            eigene.weiter()
            eigene.erklären()
            eigene.übertragen(fall.folgeindex)
            #expect(eigene.folgeErklärt && eigene.erster?.spur == .geändert)
            gezeigt.weiter()
            gezeigt.übertragen(fall.folgeindex)
            #expect(!gezeigt.folgeErklärt && gezeigt.erster?.spur == .nachErklärung)
        }
    }

    @Test func erneuterVergleichBewahrtErsteSpurUndGibtPassendeHilfe() throws {
        let fall = try #require(Forscherfall.alle.first)
        for i in 0...2 {
            for g in 0...2 {
                var r = Forscherrunde(fall)
                r.aufdecken()
                r.deuten(i)
                r.begründen(g)
                r.vergleichen()
                let alt = try #require(r.erster)
                #expect(alt.spur == .ohneVermutung)
                r.überdenken()
                #expect(r.grund == nil && r.idee == nil)
                let hinweise = (i == fall.passend ? 0 : 1) + (g == fall.grund ? 0 : 1)
                #expect(r.hilfen == hinweise)
                r.erklären()
                r.deuten(fall.passend)
                r.begründen(fall.grund)
                r.vergleichen()
                #expect(r.erster == alt && r.letzter?.nachRückmeldung == true)
                #expect(r.letzter?.spur == .nachErklärung && r.letzter?.hilfen == hinweise)
            }
        }
    }

    @Test func keinUeberspringenKeineUebernahmeDerVermutung() throws {
        let fall = try #require(Forscherfall.alle.first)
        var r = Forscherrunde(fall)
        r.vermuten(1)
        r.vermuten(-1)
        r.erklären()
        r.helfen()
        r.vergleichen()
        r.deuten(1)
        r.begründen(0)
        r.weiter()
        r.übertragen(0)
        #expect(r.schritt == .vermuten && r.vermutung == 1)
        #expect(r.erster == nil && r.letzter == nil && r.folge == nil)
        r.aufdecken()
        r.vermuten(2)
        r.deuten(3)
        r.begründen(-1)
        #expect(r.vermutung == 1 && r.idee == nil && r.grund == nil)
        #expect(r.hilfen == 0 && !r.erklärt)
        for _ in 0..<4 { r.helfen() }
        #expect(r.hilfen == 2)
        r.deuten(0)
        r.vergleichen()
        r.weiter()
        #expect(r.schritt == .beobachten && r.erster == nil)
        r.begründen(2)
        r.vergleichen()
        r.weiter()
        r.übertragen(3)
        #expect(r.schritt == .übertragen && r.folge == nil)
    }
}
