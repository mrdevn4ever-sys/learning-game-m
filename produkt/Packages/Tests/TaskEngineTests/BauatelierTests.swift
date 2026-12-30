import Testing
import TaskEngine

struct BauatelierTests {
    @Test func huelleErstAufrechtDannKopfueber() throws {
        for zweite in [false, true] {
            for deckel in [0, 2] {
                var r = try atelier(2, zweite: zweite)
                #expect(r.hilfetexte[0].contains("umdrehst") == zweite)
                #expect(r.hilfetexte[1].contains("beide Lagen") == zweite)
                #expect(r.hilfetexte[1].contains("aufrecht") != zweite)
                setzen([1, deckel], in: &r)
                #expect(r.aktuell?.passt == (zweite ? deckel == 2 : deckel == 0))
            }
        }
    }

    private func atelier(_ k: Int, zweite: Bool = false) throws -> Bauatelier {
        var r = try #require(Bauatelier(klasse: k))
        if zweite {
            r.helfen()
            r.helfen()
            r.helfen()
            r.laden()
            r.prüfen()
            r.weiter()
        }
        return r
    }

    private func setzen(_ plan: [Int], in r: inout Bauatelier) {
        for (i, j) in plan.enumerated() { r.wählen(i, j) }
        r.prüfen()
    }

    @Test func jeweilsZweiAuftraegeMitEigenerHilfeUndFrischemPlan() throws {
        #expect(Bauatelier.angebote.map(\.klasse) == [1, 2, 3, 4, 5, 6])
        #expect(Bauatelier(klasse: 0) == nil)
        #expect(Bauatelier(klasse: 7) == nil)
        for k in 1...6 {
            var r = try atelier(k)
            let start = r.auftrag
            for zweite in [false, true] {
                #expect(r.zweite == zweite)
                #expect(r.wahl.allSatisfy { $0 == nil })
                #expect(!r.zurückMöglich && r.ersteProbe == nil && r.notiz == nil)
                #expect(r.hilfen == 0 && r.hilfetexte.count == 2)
                #expect(r.auftrag.isEmpty == false)
                if zweite { #expect(start != r.auftrag) }
                r.wählen(-1, 0)
                r.wählen(0, -1)
                r.wählen(r.felder.count, 0)
                r.wählen(0, r.felder[0].werte.count)
                r.prüfen()
                r.weiter()
                #expect(r.wahl.allSatisfy { $0 == nil } && r.aktuell == nil)
                for _ in 0..<2 { r.helfen() }
                r.laden()
                #expect(!r.vollständig)
                r.helfen()
                r.helfen()
                r.laden()
                r.prüfen()
                let probe = try #require(r.aktuell)
                #expect(probe.passt && probe.hilfen == 3)
                #expect(probe.ausVorlage == Set(r.felder.indices))
                #expect(probe.herkunft.contains("geladenen Plan"))
                r.berichten(.probiert)
                #expect(r.ausführung == .unknown && r.werkzeuggebrauch == .unknown && r.belastbarkeit == .unknown)
                r.weiter()
            }
            let letzte = r.aktuell
            r.zurück()
            r.wählen(0, 0)
            r.berichten(nil)
            r.weiter()
            #expect(r.fertig && r.aktuell == letzte && r.notiz == .probiert)
        }
    }

    @Test func allePlaeneMitOffenenGegenloesungen() throws {
        let soll: [[Set<[Int]>]] = [
            [[[0, 1, 1], [1, 0, 0]], [[2, 1, 0], [2, 0, 0], [0, 2, 1], [1, 2, 1]]],
            [[[1, 0], [2, 0]], [[1, 1], [1, 2], [2, 1], [2, 2]]],
            [[[1, 0, 1, 0]], [[0, 1, 0, 1, 0, 1]]],
            [[[0, 1, 1], [1, 1, 0]], [[0, 1, 0], [1, 1, 1]]],
            [[[0, 0, 1, 0], [0, 0, 2, 0], [1, 0, 0, 0], [1, 0, 2, 0], [2, 0, 0, 0], [2, 0, 1, 0]],
             [[0, 1, 1, 1], [0, 1, 2, 1], [1, 1, 0, 1], [1, 1, 2, 1], [2, 1, 0, 1], [2, 1, 1, 1]]],
            [[[0, 0], [1, 2]], [[0, 1], [1, 2]]]
        ]
        var anzahl = 0
        for k in 1...6 {
            for v in [0, 1] {
                let basis = try atelier(k, zweite: v == 1)
                var kombinationen = [[Int]()]
                for feld in basis.felder {
                    kombinationen = kombinationen.flatMap { plan in feld.werte.indices.map { plan + [$0] } }
                }
                var passend = Set<[Int]>()
                for plan in kombinationen {
                    var r = basis
                    setzen(plan, in: &r)
                    let probe = try #require(r.aktuell)
                    #expect(!probe.text.isEmpty && probe.plan == plan && probe.ausVorlage.isEmpty)
                    if probe.passt { passend.insert(plan) }
                    anzahl += 1
                }
                #expect(passend == soll[k - 1][v])
            }
        }
        #expect(anzahl == 232)
    }

    @Test func gleichesSchlussbildVerschiedeneVerfahrenUndAenderung() throws {
        var r = try atelier(2)
        setzen([1, 0], in: &r)
        let ersterPlan = try #require(r.aktuell)
        let bild = r.aussenansicht
        #expect(bild == [.zu, .offen])
        r.berichten(.erklärt)
        r.wählen(0, 2)
        #expect(r.aktuell == nil && r.notiz == nil && r.änderung == nil)
        r.prüfen()
        let zweiterPlan = try #require(r.aktuell)
        #expect(zweiterPlan.passt && ersterPlan.passt && zweiterPlan.plan != ersterPlan.plan)
        #expect(zweiterPlan.nachRückmeldung && r.ersteProbe == ersterPlan)
        #expect(r.aussenansicht == bild && r.ausführung == .unknown)
        #expect(r.änderung?.contains("Boden") == true)
        #expect(r.änderung?.contains("Deckel") == false)
        r.zurück()
        r.prüfen()
        #expect(r.änderung?.contains("wieder") == true)
        #expect(r.aktuell?.plan == ersterPlan.plan)
    }

    @Test func vorlageLoeschtKeinFrueheresErgebnisUndUndoErfindetKeineEigenleistung() throws {
        var r = try atelier(4)
        setzen([0, 0, 2], in: &r)
        let erst = try #require(r.aktuell)
        #expect(!erst.passt && erst.text.contains("Stillstand"))
        r.helfen()
        r.helfen()
        r.helfen()
        r.laden()
        r.prüfen()
        #expect(r.ersteProbe == erst && erst.hilfen == 0)
        #expect(r.änderung?.contains("aus der Vorlage") == true)
        r.wählen(0, 1)
        r.wählen(2, 0)
        r.prüfen()
        #expect(r.aktuell?.ausVorlage == Set([1]))
        #expect(r.aktuell?.passt == true && r.aktuell?.hilfen == 3)
        r.zurück()
        r.zurück()
        r.prüfen()
        #expect(r.aktuell?.ausVorlage == Set([0, 1, 2]))
        r.zurück()
        r.prüfen()
        #expect(r.aktuell?.plan == erst.plan && r.aktuell?.hilfen == 3)
        #expect(r.ersteProbe == erst)
    }

    @Test func neuerAuftragVeraendertKonkreteEntscheidung() throws {
        for k in [1, 2, 4, 5, 6] {
            let alt = try atelier(k)
            var neu = try atelier(k, zweite: true)
            setzen(alt.beispiel, in: &neu)
            #expect(neu.aktuell?.passt == false)
        }
        for zweite in [false, true] {
            var r = try atelier(3, zweite: zweite)
            let streifen = r.fremderFaden
            setzen(streifen, in: &r)
            #expect(r.aktuell?.passt == false)
            #expect(r.aktuell?.text.contains(zweite ? "Kreuzung 2" : "Kreuzung 3") == true)
        }
    }

    @Test func zweiUnpassendeFuesseErfordernEineNeueFalte() throws {
        for i in 0...1 {
            for wahl in 0...1 {
                var r = try atelier(1, zweite: true)
                setzen([i, 1 - i, wahl], in: &r)
                let v = try #require(r.aktuell)
                #expect(!v.passt)
                #expect(v.text.contains("Keiner der beiden Füsse"))
                #expect(v.text.contains("kippt") && v.text.contains("ragt"))
                #expect(v.text.contains("Ändere eine Falte"))
            }
        }
    }

    @Test func auftragUndProbeBleibenVonDerAusfuehrungGetrennt() throws {
        var anleitungen = Set<String>()
        for k in 1...6 {
            var r = try atelier(k)
            for zweite in [false, true] {
                #expect(r.zweite == zweite && !r.probeOffen && !r.probeGesehen)
                #expect(!r.handprobe.isEmpty)
                anleitungen.insert(r.handprobe)
                if k == 2 { #expect(r.handprobe.contains("Papier")) }
                let leer = r.wahl
                r.probieren()
                #expect(r.probeOffen && r.probeGesehen && r.hilfen == 0)
                #expect(r.wahl == leer && !r.zurückMöglich && r.notiz == nil)
                r.probieren()
                #expect(!r.probeOffen && r.probeGesehen)
                let plan = r.beispiel
                setzen(plan, in: &r)
                let probe = try #require(r.aktuell)
                #expect(probe.passt && probe.probeGesehen && probe.herkunft.contains("Anleitung"))
                #expect(probe.ausVorlage.isEmpty && r.ausführung == .unknown)
                r.berichten(.probiert)
                #expect(r.werkzeuggebrauch == .unknown && r.belastbarkeit == .unknown)
                r.weiter()
            }
            r.probieren()
            #expect(r.fertig && !r.probeOffen && r.notiz == .probiert)
        }
        #expect(anleitungen.count == 12)
    }

    @Test func freieFelderUndSichtbareWahlNachRuecknahmeUndWechsel() throws {
        for k in 1...6 {
            var r = try atelier(k)
            for zweite in [false, true] {
                let felder = r.felder
                #expect(r.zweite == zweite && r.ersterPlan == nil && r.vergleich.isEmpty)
                #expect(r.wahltext(Int.min) == nil && r.wahltext(Int.max) == nil)
                #expect(r.nächstesFeld == 0 && r.stand == "0 von \(felder.count) Feldern gewählt")
                for i in felder.indices.reversed() {
                    #expect(r.wahltext(i) == felder[i].titel + " noch frei.")
                    r.wählen(i, 0)
                    #expect(r.wahltext(i) == felder[i].titel + " · " + felder[i].werte[0] + ".")
                    #expect(r.stand == "\(felder.count - i) von \(felder.count) Feldern gewählt")
                    if i != 0 {
                        r.prüfen()
                        #expect(r.aktuell == nil && r.nächstesFeld == 0)
                    }
                }
                #expect(r.nächstesFeld == nil)
                r.zurück()
                #expect(r.nächstesFeld == 0 && r.wahltext(0) == felder[0].titel + " noch frei.")
                r.wählen(0, 1)
                r.prüfen()
                #expect(r.ersterPlan == r.beschreibung(r.wahl))
                r.weiter()
            }
            #expect(r.fertig && r.nächstesFeld == nil)
        }
    }

    @Test func erstePruefstelleZeigtInJedemPlanAufEinErreichbaresFeld() throws {
        var anzahl = 0
        for k in 1...6 {
            for zweite in [false, true] {
                let start = try atelier(k, zweite: zweite)
                var pläne = [[Int]()]
                for feld in start.felder {
                    pläne = pläne.flatMap { p in feld.werte.indices.map { p + [$0] } }
                }
                for plan in pläne {
                    var r = start
                    setzen(plan, in: &r)
                    let probe = try #require(r.aktuell)
                    if probe.passt {
                        #expect(probe.prüfstelle == nil)
                    } else {
                        let i = try #require(probe.prüfstelle)
                        try #require(r.felder.indices.contains(i))
                        if k == 2 { #expect(i == (plan[0] == 0 ? 0 : 1)) }
                        if k == 3 { #expect(probe.text.contains("Kreuzung \(i + 1)")) }
                        if k == 4 { #expect(i == (plan[1] == 0 ? 1 : 2)) }
                        if k == 5 && plan[0] == plan[2] { #expect(i == 2) }
                        if k == 6 { #expect(i == 1) }
                        let andere = (plan[i] + 1) % r.felder[i].werte.count
                        r.wählen(i, andere)
                        #expect(r.aktuell == nil && r.vergleich.isEmpty && r.ersteProbe == probe)
                        r.prüfen()
                        #expect(r.vergleich.filter { $0.verändert }.map(\.id) == [i])
                        #expect(r.vergleich.count == plan.count)
                        let zeile = r.vergleich[i]
                        #expect(zeile.vorher == r.felder[i].werte[plan[i]])
                        #expect(zeile.jetzt == r.felder[i].werte[andere])
                        #expect(!zeile.vorherGeladen && !zeile.jetztGeladen)
                    }
                    anzahl += 1
                }
            }
        }
        #expect(anzahl == 232)
    }

    @Test func gleicherRandVerschiedeneHerkunftUndSpaeteAnleitung() throws {
        var r = try atelier(2)
        setzen([1, 0], in: &r)
        let bild = r.aussenansicht
        let erster = try #require(r.aktuell)
        #expect(r.ersterPlan == "Boden · Falten. Deckel · Offen.")
        r.probieren()
        #expect(!erster.probeGesehen && !erster.herkunft.contains("Anleitung") && r.aktuell == erster)
        for _ in 0..<3 { r.helfen() }
        r.laden()
        #expect(r.wahltext(0) == "Boden · Falten. Aus der Vorlage.")
        r.prüfen()
        #expect(r.vergleich.count == 2 && r.änderung?.contains("wieder") == true)
        #expect(r.vergleich.allSatisfy { !$0.verändert && !$0.vorherGeladen && $0.jetztGeladen })
        r.wählen(0, 2)
        r.prüfen()
        #expect(r.wahltext(0) == "Boden · Kleben." && r.aussenansicht == bild)
        let boden = try #require(r.vergleich.first)
        #expect(boden.verändert && boden.vorher == "Falten" && boden.jetzt == "Kleben")
        #expect(!boden.jetztGeladen && r.vergleich.last?.jetztGeladen == true)
        #expect(r.aktuell?.probeGesehen == true && r.ersteProbe == erster)
        r.zurück()
        r.prüfen()
        #expect(r.vergleich.allSatisfy { !$0.verändert && $0.jetztGeladen })
        r.weiter()
        #expect(r.zweite && r.vergleich.isEmpty && r.ersterPlan == nil && !r.probeGesehen)
        #expect(r.wahltext(0) == "Boden noch frei." && !r.zurückMöglich)
    }
}
