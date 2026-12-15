import CoreDomain
import TaskEngine
import Testing

struct LeseprobeTests {
    @Test func jedeKarteHatEinePassendeWahl() throws {
        var heft = Leseprobe()
        let lösungen = ["Mond", "Schuh", "Vera", "Noa"]
        for lösung in lösungen {
            let aufgabe = try #require(heft.aufgabe)
            #expect(aufgabe.wörter.count == 3)
            #expect(Set(aufgabe.wörter).count == 3)
            #expect(aufgabe.wörter.contains(lösung))
            #expect(heft.hilfen.isEmpty)
            for wort in aufgabe.wörter {
                var probe = heft
                probe.wähle(wort)
                #expect(probe.passt == .unknown)
                probe.prüfe()
                #expect(probe.passt == (wort == lösung ? .yes : .no))
                let antwort = try #require(probe.abgabe)
                #expect(antwort.rückmeldung.contains(wort))
            }
            heft.wähle(lösung)
            heft.prüfe()
            heft.weiter()
        }
        #expect(heft.aufgabe == nil)
        #expect(heft.abgaben.map(\.wort) == lösungen)
        heft.weiter()
        heft.wähle("Mond")
        heft.prüfe()
        #expect(heft.passt == .unknown)
        #expect(heft.abgaben.count == 4)
    }

    @Test func änderungAbwahlUndLeereAbgabeBleibenOffen() {
        var heft = Leseprobe()
        heft.wähle("Haus")
        heft.wähle("Mond")
        #expect(heft.auswahl == "Mond")
        heft.wähle("Mond")
        heft.wähle("Schuh")
        heft.prüfe()
        #expect(heft.auswahl == nil)
        #expect(heft.passt == .unknown)
        #expect(heft.abgaben.isEmpty)
        heft.weiter()
        #expect(heft.aufgabe == .schiff)
        #expect(heft.abgaben.isEmpty)
    }

    @Test func rückmeldungBleibtBeimNeuenAnlaufAlsHilfeErhalten() {
        var heft = Leseprobe()
        heft.wähle("Haus")
        heft.prüfe()
        #expect(heft.abgabe?.rückmeldung.contains("Ende") == true)
        heft.zeigeTipp()
        heft.wähle("Mond")
        heft.prüfe()
        #expect(heft.abgaben.count == 1)
        #expect(heft.abgabe?.hilfen.isEmpty == true)
        heft.erneut()
        #expect(heft.passt == .unknown)
        heft.zeigeTipp()
        heft.wähle("Mond")
        heft.prüfe()
        #expect(heft.abgabe?.hilfen == [.rückmeldung, .tipp])
        #expect(heft.abgaben.map(\.passt) == [.no, .yes])
        heft.erneut()
        #expect(heft.passt == .yes)
    }

    @Test func auftragUndLesetextBleibenGetrennt() throws {
        var heft = Leseprobe()
        for _ in 0..<2 {
            #expect(heft.lesetextAnfordern() == nil)
            heft.weiter()
        }
        for name in ["Vera", "Noa"] {
            let karte = try #require(heft.aufgabe)
            #expect(!karte.auftrag.contains(karte.text))
            #expect(!karte.auftrag.contains(name))
            #expect(!karte.tipp.contains(name))
            #expect(heft.hilfen.isEmpty)
            let text = heft.lesetextAnfordern()
            #expect(text == karte.text)
            #expect(heft.passt == .unknown)
            heft.wähle(name)
            heft.prüfe()
            #expect(heft.abgabe?.hilfen == [.vorlesenAngefordert])
            #expect(heft.passt == .yes)
            heft.weiter()
        }
    }
}
