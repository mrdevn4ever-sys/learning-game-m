import CoreDomain
import Foundation
import TaskEngine
import Testing

struct PraxisprobeTests {
    typealias Zeichen = Praxisprobe.Zeichen

    private func pruefe(_ plan: [Zeichen]) -> Praxisprobe {
        var runde = Praxisprobe()
        for zeichen in plan { runde.anhaengen(zeichen) }
        runde.pruefen()
        return runde
    }

    @Test func alleFolgen() {
        let passend: [[Zeichen]] = [
            [.hand, .faust, .hand], [.hand, .daumen, .hand],
            [.faust, .hand, .faust], [.faust, .daumen, .faust],
            [.daumen, .hand, .daumen], [.daumen, .faust, .daumen]
        ]
        var anzahl = 0
        for a in Zeichen.allCases {
            for b in Zeichen.allCases {
                for c in Zeichen.allCases {
                    let plan = [a, b, c]
                    let runde = pruefe(plan)
                    let gilt = passend.contains(plan)
                    #expect(runde.pruefung.musterErfuellt == (gilt ? .yes : .no))
                    #expect(runde.schritt == (gilt ? .ausprobieren : .planen))
                    #expect(runde.ausfuehrungBeobachtet == .unknown)
                    #expect(runde.eintrag == nil)
                    anzahl += 1
                }
            }
        }
        #expect(anzahl == 27)
    }

    @Test func offenBisZurAbgabe() {
        for plan: [Zeichen] in [[], [.hand], [.hand, .faust]] {
            var runde = pruefe(plan)
            runde.abschliessen(.ausprobiert)
            #expect(runde.schritt == .planen)
            #expect(runde.pruefung.musterErfuellt == .unknown)
            #expect(runde.eintrag == nil)
        }
        var runde = Praxisprobe()
        runde.zurueck()
        for zeichen: Zeichen in [.hand, .faust, .hand, .daumen] { runde.anhaengen(zeichen) }
        #expect(runde.plan == [.hand, .faust, .hand])
        #expect(runde.pruefung.musterErfuellt == .unknown)
    }

    @Test func korrigierenUndOhneNotizBeenden() {
        var runde = pruefe([.hand, .hand, .hand])
        #expect(runde.pruefung == .gleicheMitte)
        runde.abschliessen(.vorgestellt)
        #expect(runde.eintrag == nil)
        runde.zurueck()
        #expect(runde.pruefung == .offen)
        runde.zurueck()
        runde.anhaengen(.faust)
        runde.anhaengen(.daumen)
        runde.pruefen()
        #expect(runde.pruefung == .andererSchluss)
        runde.zurueck()
        runde.anhaengen(.hand)
        runde.pruefen()
        runde.ueberarbeiten()
        #expect(runde.pruefung == .offen)
        runde.pruefen()
        runde.abschliessen(nil)
        #expect(runde.schritt == .fertig(nil))
        #expect(runde.pruefung.musterErfuellt == .yes)
        #expect(runde.eintrag == nil)
        #expect(runde.ausfuehrungBeobachtet == .unknown)
    }

    // Eigene, stabil benannte XML-Identität für jede der beiden Aussagen.
    @Test func ausprobiertBleibtSelbstauskunft() throws {
        try notizBleibtSelbstauskunft(.ausprobiert)
    }

    @Test func vorgestelltBleibtSelbstauskunft() throws {
        try notizBleibtSelbstauskunft(.vorgestellt)
    }

    private func notizBleibtSelbstauskunft(_ notiz: Praxisprobe.Notiz) throws {
        var runde = pruefe([.daumen, .hand, .daumen])
        runde.abschliessen(notiz)
        let eintrag = try #require(runde.eintrag)
        let daten = try JSONEncoder().encode(eintrag)
        let geladen = try JSONDecoder().decode(Praxisprobe.Eintrag.self, from: daten)
        #expect(geladen.plan == [.daumen, .hand, .daumen])
        #expect(geladen.notiz == notiz)
        #expect(runde.ausfuehrungBeobachtet == .unknown)
        let fertig = runde
        runde.ueberarbeiten()
        runde.zurueck()
        runde.abschliessen(nil)
        #expect(runde == fertig)
    }

    @Test func fremdeVersionOderDefekteNotizVerwerfen() {
        for json in [
            #"{"version":2,"plan":["hand","faust","hand"],"notiz":"ausprobiert"}"#,
            #"{"version":1,"plan":["hand","faust"],"notiz":"ausprobiert"}"#,
            #"{"version":1,"plan":["hand","hand","hand"],"notiz":"ausprobiert"}"#,
            #"{"version":1,"plan":["hand","faust","hand"]}"#
        ] {
            #expect(throws: DecodingError.self) {
                try JSONDecoder().decode(Praxisprobe.Eintrag.self, from: Data(json.utf8))
            }
        }
    }
}

extension PraxisprobeTests {
    @MainActor @Test func getrennteProfileUndLoeschung() throws {
        let basis = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: basis) }
        var runde = pruefe([.hand, .faust, .hand])
        runde.abschliessen(.ausprobiert)
        let eintrag = try #require(runde.eintrag)
        let a = try Praxisheft(basis: basis, profileID: "A")
        let b = try Praxisheft(basis: basis, profileID: "a")
        try a.aendern(von: nil, zu: eintrag)
        #expect(try Praxisheft(basis: basis, profileID: "A").lesen() == eintrag)
        #expect(try b.lesen() == nil)
        #expect(throws: CocoaError.self) { try a.aendern(von: nil, zu: nil) }
        try b.aendern(von: nil, zu: eintrag)
        try a.aendern(von: eintrag, zu: nil)
        #expect(try a.lesen() == nil)
        #expect(try b.lesen() == eintrag)
    }
}
