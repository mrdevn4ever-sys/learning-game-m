import Foundation
import CoreDomain
import ObservationLog
import TaskEngine
import LearningEngine

var total = 0
var affected = 0
for item in ["a1", "b1"] {
    for support in [false, true] {
        for back in ["undo", "inverse"] {
            for answer in ["15", "14", "offen"] {
                var ledger = try TaskEngine.move(items: ["b1", "b2"], to: .left, in: TaskEngine.open())
                let before = try TaskEngine.replay(ledger)
                guard before.currentTenAnchor != nil else { fatalError("initial anchor") }
                try ledger.record(.materialMoved(MaterialMove(items: [item], from: .left,
                                  to: .spare, method: .appDemo)), actor: .app)
                let away = try TaskEngine.replay(ledger)
                guard away.currentTenAnchor == nil else { fatalError("detour") }
                if support { ledger = try TaskEngine.presentSupport(in: ledger) }
                if back == "undo" {
                    ledger = try TaskEngine.undo(in: ledger)
                } else {
                    try ledger.record(.materialMoved(MaterialMove(items: [item], from: .spare,
                                      to: .left, method: .appDemo)), actor: .app)
                }
                if answer != "offen" { ledger = try TaskEngine.submit(answer, to: ledger) }
                let state = try TaskEngine.replay(ledger)
                let report = try LearningEngine.report(from: ledger)
                let expected: Truth = answer == "offen" ? .unknown : (answer == "15" ? .yes : .no)
                let ok = report.result == expected && state.positions == before.positions &&
                    report.historicalTenWithoutHint == .yes && state.historicalTenAnchors == before.historicalTenAnchors
                let normal = state.currentTenAnchor == before.currentTenAnchor && report.tenWithoutHint == .yes &&
                    report.tenRepresentation == .yes && report.tenWithHint == .no
                let withheld = state.currentTenAnchor == nil && report.tenWithoutHint != .yes &&
                    report.tenRepresentation != .yes && report.tenWithHint != .yes
                let pass = ok && (back == "undo" ? normal : withheld)
                if !pass { affected += 1 }
                total += 1
                print("ANKER-V1", item, support ? "mit" : "ohne", back, answer, report.result.rawValue,
                      report.historicalTenWithoutHint.rawValue, state.currentTenAnchor == nil ? "leer" : "gesetzt",
                      report.tenRepresentation.rawValue, report.tenWithoutHint.rawValue, report.tenWithHint.rawValue,
                      ok ? "gleich" : "abweichend", pass ? "PASS" : "FAIL")
                if answer == "15" { print("WORTLAUT-V1", item, back, report.pathText) }
            }
        }
    }
}
print("ANKER-BILANZ", total, affected)
if total != 24 || affected != 0 { exit(1) }
