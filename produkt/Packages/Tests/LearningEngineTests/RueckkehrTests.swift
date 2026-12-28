import CoreDomain
import Foundation
import LearningEngine
import ObservationLog
import TaskEngine
import Testing

/// P1-DETOUR-INVERSE im Entwicklungsheft. Die bereits vorhandenen
/// Tests für echtes Undo und eine neue Kindhandlung bleiben getrennt.
struct RueckkehrTests {
    private func frei() throws -> EventLedger {
        try TaskEngine.move(items: ["b1", "b2"], to: .left, in: TaskEngine.open())
    }

    private func demo(_ vorher: EventLedger, _ id: String, _ von: Zone, _ nach: Zone) throws -> EventLedger {
        var l = vorher
        try l.record(.materialMoved(MaterialMove(items: [id], from: von, to: nach, method: .appDemo)), actor: .app)
        return l
    }

    @Test func inverseOderEchteRuecknahmeMitUndOhneHinweis() throws {
        var zahl = 0
        for id in ["a1", "b1"] {
            for hilfe in [false, true] {
                let alt = try frei()
                let anfang = try TaskEngine.replay(alt)
                let weg = try demo(alt, id, .left, .spare)
                let vor = try hilfe ? TaskEngine.presentSupport(in: weg) : weg
                for undo in [false, true] {
                    let zurück = try undo ? TaskEngine.undo(in: vor) : demo(vor, id, .spare, .left)
                    for (text, wert) in [("15", Truth.yes), ("14", .no), ("", .unknown)] {
                        let l = try text.isEmpty ? zurück : TaskEngine.submit(text, to: zurück)
                        let zustand = try TaskEngine.replay(l)
                        let bericht = try LearningEngine.report(from: l)
                        #expect(zustand.positions == anfang.positions)
                        #expect(zustand.historicalTenAnchors == anfang.historicalTenAnchors)
                        #expect(bericht.result == wert && bericht.historicalTenWithoutHint == .yes)
                        if undo {
                            #expect(zustand.currentTenAnchor == anfang.currentTenAnchor)
                            #expect(bericht.tenRepresentation == .yes && bericht.tenWithoutHint == .yes)
                            #expect(bericht.tenWithHint == .no)
                        } else {
                            #expect(zustand.currentTenAnchor == nil)
                            let urteil: Truth = id == "a1" ? .unknown : .no
                            #expect(bericht.tenRepresentation == urteil)
                            #expect(bericht.tenWithoutHint != .yes && bericht.tenWithHint != .yes)
                            #expect(bericht.pathText == "Zum dargestellten Weg ist noch keine Aussage belegt.")
                        }
                        zahl += 1
                    }
                }
            }
        }
        #expect(zahl == 24)
    }

    @Test func spaetereRuecknahmeEinesAnderenZugsHeiltKeineInverse() throws {
        let alt = try frei()
        let hin = try demo(alt, "a1", .left, .spare)
        let neu = try demo(hin, "a1", .spare, .left)
        let anderer = try demo(neu, "a2", .left, .right)
        let gleich = try TaskEngine.undo(in: anderer)
        let stand = try TaskEngine.replay(gleich)
        #expect(stand.currentTenAnchor == nil && stand.learnerPlacement == .unknown)
        #expect(try LearningEngine.report(from: gleich).tenWithoutHint != .yes)
        let teil = try TaskEngine.undo(in: gleich)
        #expect(try TaskEngine.replay(teil).currentTenAnchor == nil)
        let ganz = try TaskEngine.undo(in: teil)
        let original = try TaskEngine.replay(alt)
        #expect(try TaskEngine.replay(ganz).currentTenAnchor == original.currentTenAnchor)
        #expect(try LearningEngine.report(from: ganz).tenWithoutHint == .yes)
    }

    @Test func kindStelltDasselbePlaettchenNeuHer() throws {
        let hin = try demo(frei(), "a1", .left, .spare)
        let zurück = try demo(hin, "a1", .spare, .left)
        let kind = try TaskEngine.move(items: ["a1"], to: .right, in: zurück)
        let neu = try TaskEngine.move(items: ["a1"], to: .left, in: kind)
        let state = try TaskEngine.replay(neu)
        #expect(state.learnerPlacement == .yes && state.currentTenAnchor?.eventID == neu.events.last?.id)
        let report = try LearningEngine.report(from: neu)
        #expect(report.tenWithHint == .yes && report.tenWithoutHint == .no)
        #expect(report.historicalTenWithoutHint == .yes)
        let weg = try TaskEngine.undo(in: neu)
        let wieder = try TaskEngine.undo(in: weg)
        #expect(try TaskEngine.replay(wieder).currentTenAnchor == nil)
        #expect(try LearningEngine.report(from: wieder).tenRepresentation != .yes)
    }

    @Test func historischerHinweisUndFreieAntwortNachNeuladenGetrennt() throws {
        let zehner = try TaskEngine.move(items: ["b1", "b2"], to: .left,
                                          in: TaskEngine.presentSupport(in: TaskEngine.open()))
        let hin = try demo(zehner, "a1", .left, .spare)
        let neu = try TaskEngine.submit("15", to: demo(hin, "a1", .spare, .left))
        let bytes = try JSONEncoder().encode(neu.events)
        let gelesen = try EventLedger(streamID: neu.streamID, events: JSONDecoder().decode([Event].self, from: bytes))
        let report = try LearningEngine.report(from: gelesen)
        #expect(try LearningEngine.report(from: neu) == report)
        #expect(report.result == .yes && report.historicalTenWithoutHint == .no)
        #expect(report.tenWithHint != .yes && report.tenWithoutHint != .yes)
        #expect(report.tenRepresentation == .unknown)
    }

    @Test func umwegVorDemErstenKindzugBelegtKeineHilfeFuerDenZehner() throws {
        let weg = try demo(TaskEngine.open(), "a1", .left, .spare)
        let bereit = try demo(weg, "a1", .spare, .left)
        let kind = try TaskEngine.move(items: ["b1", "b2"], to: .left, in: bereit)
        let bericht = try LearningEngine.report(from: kind)
        #expect(bericht.tenRepresentation == .yes)
        #expect(bericht.tenWithoutHint == .unknown && bericht.tenWithHint == .unknown)
        let zweite = try TaskEngine.move(items: ["a8"], to: .spare, in: bereit)
        #expect(try LearningEngine.report(from: zweite).doublesRepresentation == .yes)
    }

    @Test func siebenSiebenEinsBleibtEinGetrennterWeg() throws {
        let sieben = try TaskEngine.move(items: ["a8"], to: .spare, in: TaskEngine.open())
        #expect(try LearningEngine.report(from: sieben).doublesRepresentation == .yes)
        let hin = try demo(sieben, "b1", .right, .left)
        let invers = try demo(hin, "b1", .left, .right)
        let undo = try TaskEngine.undo(in: hin)
        #expect(try LearningEngine.report(from: invers).doublesRepresentation == .unknown)
        #expect(try LearningEngine.report(from: undo).doublesRepresentation == .yes)
    }
}
