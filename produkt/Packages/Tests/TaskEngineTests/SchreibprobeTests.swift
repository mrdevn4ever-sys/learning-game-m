import TaskEngine
import Testing

struct SchreibprobeTests {
    @Test func alleAuftraegeMusterGegenbeispieleUndWeitereAntworten() throws {
        var ids = Set<String>(), fragen = Set<String>()
        for ort in Reisekanton.allCases {
            var hier = Set<String>()
            for klasse in 1...6 {
                for fach in ort.fächer(stufe: klasse) {
                    let alle = Lernmaterial.fachthemen(fach: fach, stufe: klasse, kanton: ort)
                    for l in alle {
                        guard l.id.hasSuffix("-zusatz"), [.deutsch, .englisch, .franzoesisch].contains(fach) else {
                            #expect(Schreibprobe.aufgabe(l.id) == nil)
                            continue
                        }
                        let probe = try #require(Schreibprobe.aufgabe(l.id))
                        #expect(probe.id == l.id)
                        #expect(hier.insert(l.id).inserted)
                        if ids.insert(l.id).inserted { #expect(fragen.insert(probe.frage).inserted) }
                        for richtig in [probe.muster] + probe.varianten {
                            #expect(probe.prüfen(richtig) == (probe.genau ? .genau : .wortlaut))
                            #expect(probe.prüfen(" \n" + richtig + "  ") == (probe.genau ? .genau : .wortlaut))
                            let verneinung = probe.prüfen("Keinesfalls " + richtig)
                            #expect(verneinung != .genau && verneinung != .wortlaut)
                        }
                        #expect(probe.prüfen(probe.gegenbeispiel) == .gegenbeispiel)
                        #expect(probe.hinweis(.gegenbeispiel) == probe.erklärung)
                        #expect(probe.prüfen(" \n ") == .leer)
                        #expect(probe.prüfen(String(repeating: "a", count: 241)) == .zuLang)
                        #expect(probe.prüfen("Eine ganz andere Antwort") == .offen)
                    }
                }
            }
            #expect(hier.count == 36)
        }
        #expect(ids.count == 42 && fragen.count == 42)
    }

    @Test func eigeneFormulierungBleibtOffenNegationBleibtErhalten() throws {
        let en = try #require(Schreibprobe.aufgabe("englisch-3-food-zusatz"))
        #expect(en.prüfen("I like cheese!") == .wortlaut)
        #expect(en.prüfen("I don't like cheese.") == .gegenbeispiel)
        #expect(en.prüfen("I never like cheese.") == .offen)
        #expect(en.prüfen("I like cheese, especially cheddar.") == .offen)
        #expect(en.prüfen("I like cheese. I do not.") == .offen)
        let fr = try #require(Schreibprobe.aufgabe("franzoesisch-3-prenom-zusatz"))
        #expect(fr.prüfen("Je m'appelle Lulu.") == .wortlaut)
        #expect(fr.prüfen("Je m’appelle Lulu.") == .wortlaut)
        #expect(fr.prüfen("Je ne m’appelle pas Lulu.") == .offen)
    }

    @Test func schreibungUndWortlautGetrennt() throws {
        let de = try #require(Schreibprobe.aufgabe("deutsch-1-wortgrenzen-zusatz"))
        #expect(de.prüfen("Ich male.") == .genau)
        #expect(de.prüfen("Ich male") == .schreibung)
        #expect(de.prüfen("Ich  male.") == .schreibung)
        #expect(de.prüfen("ich male.") == .schreibung)
        #expect(de.prüfen("Ichmale.") == .offen)
        #expect(de.prüfen("Ich male nicht.") == .offen)
        #expect(Schreibprobe.aufgabe("unbekannt") == nil)
    }
}
