import Testing
import TaskEngine

struct ForscherfallTests {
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
