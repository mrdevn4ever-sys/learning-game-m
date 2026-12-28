import Foundation
import CoreDomain
import ObservationLog
import TaskEngine
import LearningEngine

func verify(_ ledger: EventLedger, expected: Truth, support: Bool, history: Truth = .no) throws -> Bool {
    let state = try TaskEngine.replay(ledger)
    let report = try LearningEngine.report(from: ledger)
    let result = try LearningEngine.report(from: TaskEngine.submit("15", to: ledger))
    let claims = expected == .yes && support
        ? (report.tenWithHint == .yes && report.tenWithoutHint == .no)
        : (report.tenWithHint == .unknown && report.tenWithoutHint == .unknown)
    return state.isTenLayout && report.tenRepresentation == expected &&
        (state.currentTenAnchor != nil) == (expected == .yes) &&
        report.historicalTenWithoutHint == history && claims &&
        result.result == .yes && result.tenRepresentation == report.tenRepresentation &&
        result.tenWithHint == report.tenWithHint && result.tenWithoutHint == report.tenWithoutHint
}

var count = 0
var errors = 0
for first in 1...7 {
    for second in 1...7 where first != second {
        for token in ["a1", "a8"] {
            for support in [false, true] {
                let b = "b\(first)"
                var ledger = try TaskEngine.move(items: [b], to: .left, in: TaskEngine.open())
                try ledger.record(.materialMoved(MaterialMove(items: [token], from: .left,
                                  to: .spare, method: .appDemo)), actor: .app)
                if support { ledger = try TaskEngine.presentSupport(in: ledger) }
                try ledger.record(.materialMoved(MaterialMove(items: [token], from: .spare,
                                  to: .left, method: .appDemo)), actor: .app)
                ledger = try TaskEngine.move(items: ["b\(second)"], to: .left, in: ledger)
                let split = try verify(ledger, expected: .unknown, support: support)
                let out = try TaskEngine.move(items: [b], to: .right, in: ledger)
                let fresh = try TaskEngine.move(items: [b], to: .left, in: out)
                let previous: Truth = support ? .no : .unknown
                let own = try verify(fresh, expected: .yes, support: support, history: previous)
                let undone = try TaskEngine.undo(in: TaskEngine.undo(in: fresh))
                let back = try verify(undone, expected: .unknown, support: support, history: previous)
                let data = try JSONEncoder().encode(undone.events)
                let copy = try EventLedger(streamID: undone.streamID, events: JSONDecoder().decode([Event].self, from: data))
                let restored = try verify(copy, expected: .unknown, support: support, history: previous)
                if !split || !own || !back || !restored {
                    errors += 1
                    print("ZEIT-FEHLER", first, second, token, support, split, own, back, restored)
                }
                count += 1
            }
        }
    }
}
print("ZEIT-BILANZ", count, count * 4, errors)
if count != 168 || errors != 0 { exit(1) }
