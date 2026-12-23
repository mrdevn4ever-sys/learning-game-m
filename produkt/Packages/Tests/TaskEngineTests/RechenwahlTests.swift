import Testing
import TaskEngine

struct RechenwahlTests {
    @Test func nurEindeutigeZahlenMitVollstaendigerEinheit() {
        #expect(Rechenwahl.index(für: "010", unter: ["9", "10", "11"]) == 1)
        #expect(Rechenwahl.index(für: "1234", unter: ["1'234", "1'243", "1'235"]) == 0)
        for zahl in ["7 m", "7 m²", "7 km", "7 min", "Fr. 7"] {
            #expect(Rechenwahl.index(für: "7", unter: ["17", "70", zahl]) == 2)
        }
        #expect(Rechenwahl.index(für: "7", unter: ["7", "7 km"]) == nil)
        #expect(Rechenwahl.index(für: "7", unter: ["7.00", "Fr. 7.00", "07:00 Uhr"]) == nil)
        for text: String? in [nil, "", "2+5", "2+5=7", "7−", " 7", "7.0", "123456789"] {
            #expect(Rechenwahl.index(für: text, unter: ["7", "0", "123456789"]) == nil)
        }
    }

    @Test func alleDreiAntwortenGleichwertigUndUnbestaetigt() throws {
        var heft = Lernreise()
        heft.anwenden(.klassenmathe)
        let karte = try #require(heft.runde?.karte)
        for i in karte.antworten.indices {
            let index = try #require(Rechenwahl.index(für: karte.antworten[i], unter: karte.antworten))
            #expect(index == i)
            heft.anwenden(.wählen(index))
            #expect(heft.runde?.wahl == i)
            #expect(heft.runde?.abgabe == nil && heft.verlauf.isEmpty)
        }
    }
}
