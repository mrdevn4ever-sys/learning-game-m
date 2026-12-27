import TaskEngine
import Testing

struct SchreibweisenTests {
    @Test func frageUndAussageBleibenAuchBeiGleichenWoerternGetrennt() throws {
        let robot = try #require(Schreibprobe.aufgabe("englisch-4-can-zusatz"))
        #expect(robot.prüfen("I can't dance!") == .wortlaut)
        #expect(robot.prüfen("I can't dance?") == .fragezeichen)
        #expect(robot.prüfen("I can dance.") == .gegenbeispiel)
        #expect(robot.prüfen("I can dance?") == .fragezeichen)
        #expect(robot.hinweis(.fragezeichen).contains("Fragezeichen"))
        let hilfe = try #require(Schreibprobe.aufgabe("franzoesisch-5-aide-zusatz"))
        #expect(hilfe.prüfen("Tu peux répéter plus lentement, s’il te plaît ?") == .wortlaut)
        #expect(hilfe.prüfen("Tu peux répéter plus lentement, s’il te plaît.") == .fragezeichen)
        #expect(hilfe.prüfen("Tu peux répéter, s’il te plaît !") == .fragezeichen)
        #expect(hilfe.prüfen("Tu peux répéter plus lentement, s’il te plaît") == .fragezeichen)
        #expect(hilfe.hinweis(.fragezeichen).contains("Setze"))
    }

    @Test func franzoesischeBitteErlaubtBeideSchreibungenUndErhaeltAndereAkzente() throws {
        let schule = try #require(Schreibprobe.aufgabe("franzoesisch-4-ecole-zusatz"))
        let hilfe = try #require(Schreibprobe.aufgabe("franzoesisch-5-aide-zusatz"))
        for bitte in ["s’il te plaît", "s'il te plait"] {
            #expect(schule.prüfen("Ouvre la porte, \(bitte) !") == .wortlaut)
            #expect(schule.prüfen("Ferme la porte \(bitte) !") == .gegenbeispiel)
            #expect(hilfe.prüfen("Peux-tu répéter plus lentement \(bitte) ?") == .wortlaut)
            #expect(hilfe.prüfen("Tu peux répéter, \(bitte) ?") == .gegenbeispiel)
            #expect(hilfe.prüfen("Tu peux repeter plus lentement, \(bitte) ?") == .zeichen)
        }
        let stadt = try #require(Schreibprobe.aufgabe("franzoesisch-5-ville-zusatz"))
        #expect(stadt.prüfen("J'habite à Paris.") == .wortlaut)
        #expect(stadt.prüfen("J'habite a Paris.") == .gegenbeispiel)
        #expect(stadt.prüfen("Je n’habite pas à Paris.") == .offen)
        #expect(stadt.prüfen("Jhabite à Paris.") == .offen)
    }

    @Test func alternativeFormulierungenUndVerneinungen() throws {
        let stift = try #require(Schreibprobe.aufgabe("englisch-6-request-zusatz"))
        #expect(stift.prüfen("Can I borrow your pencil please?") == .wortlaut)
        #expect(stift.prüfen("Can I borrow my pencil please?") == .gegenbeispiel)
        #expect(stift.prüfen("Can I borrow your pencil please.") == .fragezeichen)
        let sport = try #require(Schreibprobe.aufgabe("englisch-5-sports-zusatz"))
        #expect(sport.prüfen("She play soccer.") == .gegenbeispiel)
        #expect(sport.prüfen("She plays soccer.") == .wortlaut)
        let essen = try #require(Schreibprobe.aufgabe("englisch-3-food-zusatz"))
        #expect(essen.prüfen("I do not like cheese.") == .gegenbeispiel)
        #expect(essen.prüfen("I don't dislike cheese.") == .offen)
        let grund = try #require(Schreibprobe.aufgabe("franzoesisch-6-raison-zusatz"))
        #expect(grund.prüfen("Je suis fatiguée parce que je reste ici.") == .gegenbeispiel)
        #expect(grund.prüfen("Je reste ici parce que je suis fatiguée.") == .wortlaut)
    }

    @Test func masseinheitUndWortgrenze() throws {
        let strecke = try #require(Schreibprobe.aufgabe("deutsch-5-fakten-zusatz"))
        #expect(strecke.prüfen("Die Strecke ist 8 KM lang.") == .schreibung)
        #expect(strecke.prüfen("Die Strecke misst 8 kM.") == .schreibung)
        #expect(strecke.prüfen("Die Strecke misst 8 km.") == .wortlaut)
        let lücke = try #require(Schreibprobe.aufgabe("deutsch-1-wortgrenzen-zusatz"))
        #expect(lücke.prüfen("Ichmale.") == .offen)
        #expect(lücke.hinweis(.offen).contains("Lücken"))
    }

    @Test func alleZusaetzlichenGegenbeispieleUndSatzarten() throws {
        var besucht = Set<String>(), passend = 0, gegen = 0
        for ort in Reisekanton.allCases {
            for klasse in 1...6 {
                for fach in ort.fächer(stufe: klasse) {
                    let lektionen = Lernmaterial.fachthemen(fach: fach, stufe: klasse, kanton: ort)
                    for lektion in lektionen {
                        guard let p = Schreibprobe.aufgabe(lektion.id), besucht.insert(p.id).inserted else { continue }
                        let antworten = [p.muster] + p.varianten
                        let kontraste = [p.gegenbeispiel] + p.weitereGegenbeispiele
                        passend += antworten.count
                        gegen += kontraste.count
                        #expect(Set(antworten + kontraste).count == antworten.count + kontraste.count)
                        for text in kontraste { #expect(p.prüfen(text) == .gegenbeispiel) }
                        for text in antworten + kontraste where !p.genau {
                            #expect(text.hasSuffix("?") == p.muster.hasSuffix("?"))
                            let kern = text.last.map { ".!?".contains($0) } == true ? String(text.dropLast()) : text
                            let anders = kern + (text.hasSuffix("?") ? "." : "?")
                            #expect(p.prüfen(anders) == .fragezeichen)
                        }
                    }
                }
            }
        }
        #expect(besucht.count == 42)
        #expect(passend == 155)
        #expect(gegen == 53)
    }
}
