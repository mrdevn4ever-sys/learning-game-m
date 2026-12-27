import Testing
import TaskEngine

struct PerspektivenspielTests {
    @Test func jedeKlasseUndBeideFragenMitKonkretenFolgen() {
        var titel = Set<String>()
        var folgen = Set<String>()
        for klasse in 1...6 {
            let angebot = Entscheidungsgeschichte.für(klasse)
            #expect(angebot.map(\.thema) == [.rollen, .welt])
            for g in angebot {
                titel.insert(g.titel)
                #expect(g.wege.count == 3)
                #expect(Set(g.wege.map(\.text)).count == 3)
                #expect(Set(g.wege.map(\.passt)) == [true, false])
                #expect([g.titel, g.wissen, g.szene, g.frage, g.hilfe, g.wechsel, g.auftrag, g.beispiel, g.grenze]
                    .allSatisfy { !$0.isEmpty && !$0.contains("\u{00DF}") })
                for weg in g.wege {
                    folgen.insert(weg.folge)
                    #expect(!weg.weiter.isEmpty && weg.weiter != weg.folge)
                }
            }
        }
        #expect(titel.count == 12)
        #expect(folgen.count == 36)
        #expect(Entscheidungsgeschichte.für(7).isEmpty)
        #expect(Entscheidungsgeschichte.für(0).isEmpty)
    }

    @Test func alleWegePaareUndDoppeltipps() {
        for g in (1...6).flatMap(Entscheidungsgeschichte.für) {
            for a in g.wege.indices {
                for b in g.wege.indices {
                    var spiel = Perspektivenspiel(g)
                    spiel.wähle(-1)
                    spiel.wähle(3)
                    spiel.vergleichen()
                    #expect(spiel.folge == nil && !spiel.beispielSichtbar)
                    spiel.wähle(a)
                    #expect(spiel.folge == g.wege[a])
                    spiel.übertragen()
                    #expect(!spiel.anwendung)
                    spiel.wähle(b)
                    #expect(spiel.folge == g.wege[b])
                    spiel.übertragen()
                    let möglich = a != b && (g.wege[a].passt || g.wege[b].passt)
                    #expect(spiel.anwendung == möglich)
                    spiel.vergleichen()
                    #expect(spiel.beispielSichtbar == möglich)
                    if möglich {
                        #expect(spiel.folge == nil)
                        spiel.wähle(3 - a - b)
                        #expect(spiel.reihenfolge == [a, b])
                        spiel.hilfe()
                        #expect(spiel.hilfen == 0)
                        spiel.zurück()
                        #expect(!spiel.beispielSichtbar && spiel.folge == g.wege[b])
                        spiel.übertragen()
                        #expect(spiel.anwendung && !spiel.beispielSichtbar)
                    }
                }
            }
        }
    }

    @Test func hilfenWechselUndZweiVertretbareVertraege() throws {
        let g = try #require(Entscheidungsgeschichte.für(6).first { $0.thema == .welt })
        var spiel = Perspektivenspiel(g)
        spiel.hilfe()
        #expect(spiel.hilfen == 1 && !spiel.kannÜbertragen)
        spiel.hilfe()
        spiel.hilfe()
        #expect(spiel.hilfen == 2)
        spiel.wähle(2)
        #expect(spiel.folge?.passt == false)
        spiel.wähle(1)
        #expect(spiel.folge?.passt == true)
        spiel.wähle(0)
        #expect(spiel.folge?.passt == true)
        #expect(spiel.kannÜbertragen)
        let neu = Perspektivenspiel(g)
        #expect(neu.hilfen == 0 && neu.reihenfolge.isEmpty && !neu.beispielSichtbar)
    }

    @Test func fragehilfeZeigtKlassenbezugUndRespektiertSchutzfilter() throws {
        for kanton in Reisekanton.allCases {
            for k in 1...6 {
                let index = Lernsuche(kanton: kanton, stufe: k)
                let g = Entscheidungsgeschichte.für(k)
                let rollen = try #require(g.first { $0.thema == .rollen })
                let welt = try #require(g.first { $0.thema == .welt })
                #expect(index.frage("Was ist ein Rollenbild?") == .geschichte(rollen))
                #expect(index.frage(rollen.thema.titel) == .geschichte(rollen))
                #expect(index.frage(welt.thema.titel) == .geschichte(welt))
                #expect(index.frage("Was sind Rollenbilder?") == .geschichte(rollen))
                #expect(index.frage("Wie können Länder zusammenarbeiten?") == .geschichte(welt))
                #expect(index.frage("Rollenbilder 12345678") == .persönlich)
                for a in g { #expect(index.frage(a.titel) == .geschichte(a)) }
            }
        }
    }
}
