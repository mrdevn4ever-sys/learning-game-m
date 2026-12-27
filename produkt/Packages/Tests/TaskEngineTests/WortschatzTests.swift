import Testing
import TaskEngine

struct WortschatzTests {
    @Test func alleSprachlektionenHabenBeideUebungsrichtungen() throws {
        var ids = Set<String>()
        for (fach, ort) in [(Reisefach.englisch, Reisekanton.luzern), (.franzoesisch, .bern)] {
            for stufe in 3...6 {
                for lektion in Lernmaterial.themen(fach: fach, stufe: stufe, kanton: ort) {
                    let wörter = Wortschatz.für(lektion.id)
                    #expect(wörter.count >= 4, "\(lektion.id)")
                    #expect(Set(wörter.map(\.original)).count == wörter.count)
                    #expect(Set(wörter.map(\.deutsch)).count == wörter.count)
                    #expect(ids.insert(lektion.id).inserted)
                    for w in wörter {
                        #expect(w.prüfe(w.original.uppercased(), aufDeutsch: false) == .passend)
                        #expect(w.prüfe("  " + w.deutsch + "!", aufDeutsch: true) == .passend)
                        #expect(w.prüfe(" ", aufDeutsch: false) == .leer)
                    }
                }
            }
        }
        #expect(ids.count == 48)
        #expect(Wortschatz.für("unbekannt").isEmpty)
    }

    @Test func neueWoerterVorAufgabeErreichbar() throws {
        let rot = try #require(Wortschatz.für("englisch-3-farbe-v1").first { $0.original == "red" })
        #expect(rot.deutsch == "rot")
        let menge = try #require(Wortschatz.für("franzoesisch-5-menge-v1").first { $0.original == "seize" })
        #expect(menge.deutsch == "sechzehn")
        #expect(menge.prüfe("sechs", aufDeutsch: true) == .vergleichen)
        let velo = try #require(Wortschatz.für("franzoesisch-3-farbe-v1").first { $0.original == "un vélo" })
        #expect(velo.prüfe("un velo", aufDeutsch: false) == .schreibweise)
        #expect(velo.prüfe("UN VÉLO!", aufDeutsch: false) == .passend)
    }
}
