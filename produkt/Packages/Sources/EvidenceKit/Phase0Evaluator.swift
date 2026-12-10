import Foundation

public enum Phase0Evaluator {
    public static func evaluate(data: Data, binding: Phase0Binding? = nil) throws -> Phase0Report {
        let input = try Phase0Validated.read(data:data,bindingData:binding?.data,restore:false)
        return try evaluate(input)
    }
    static func evaluate(_ input: Phase0Validated) throws -> Phase0Report {
        var replay = Phase0Replay(input:input)
        return try replay.run()
    }
}
public enum Phase0Store {
    public static func restore(data: Data, binding: Phase0RestoreBinding? = nil) throws -> Phase0Snapshot {
        let input = try Phase0Validated.read(data:data,bindingData:binding?.data,restore:true)
        let report = try Phase0Evaluator.evaluate(input)
        return .init(value:input.snapshot!,report:report)
    }
}

private enum P0Truth: String {
    case yes = "wahr", no = "falsch", unknown = "unbekannt"
    var json: Phase0JSON { .string(rawValue) }
    static func bool(_ value: Bool) -> Self { value ? .yes : .no }
}
private struct P0Event {
    let value: Phase0JSON
    let index: Int
    var seq: Int { value["seq"].integer! }
    var id: String { value["eventId"].text }
    var type: String { value["type"].text }
    var actor: String { value["actor"].text }
    var payload: Phase0JSON { value["payload"] }
}
private struct P0Item {
    var zone: String?
    var actor: String?
    var dependencies: Set<String>
}
private struct P0Move {
    let event: P0Event
    let previous: [String:P0Item]
    var active: P0Truth
    let ancestors: Set<String>
}
private struct P0Anchor {
    let event: P0Event
    let dependencies: Set<String>
    var certain = true
}
private struct P0Support {
    let event: P0Event
    let ten: P0Truth
}

/// Ausschliesslich Ereignisse und echte Abhängigkeiten steuern diesen Replay.
/// Kein Fallname, Fixturepfad, Oracle oder Requestdigest wählt Fachlogik aus.
private struct Phase0Replay {
    let input: Phase0Validated
    var events: [P0Event] = []
    var errors: [Phase0Failure] = []
    var deduplicated = 0
    var items: [String:P0Item] = [:]
    var initial: [String:String] = [:]
    var moves: [String:P0Move] = [:]
    var entities: [String:P0Event] = [:]
    var inputs: [String:P0Event] = [:]
    var readings: [String:P0Event] = [:]
    var answers: [String:P0Event] = [:]
    var activity: [String:P0Truth] = [:]
    var selectedAnswer: String?
    var mode: String?
    var opening: P0Event?
    var closing: P0Event?
    var gapStarts: Set<Int> = []
    var gapWindows: [(Int,Int)] = []
    var lastGap = -1
    var history: [P0Anchor] = []
    var anchor: P0Anchor?
    var supports: [P0Support] = []
    var invalid: Set<String> = []
    var globalVeto = false
    var materialBoundary: String?
    var deferred: Set<String> = []
    var appDetours: Set<String> = []
    var childDuringDetour = false
    var actorsSinceGap: Set<String> = []
    var clocks: [String:Int] = [:]
    var deletedArtifacts: Set<String> = []
    let materialPriority = ["P1-U07-APP","P1-U07-CHILD","P1-UNDO-MULTIGAP","P1-T05-RESTPROFILE","P1-DETOUR-COMPOSITE","P1-DETOUR-INVERSE","P1-DETOUR-RESTORE","P1-ALTERNATIVE-PATHS","P1-M-SEMANTIC-EXTENDED"]

    mutating func fail(_ code: String, _ event: P0Event, _ suffix: String = "") {
        errors.append(.init(5,code,"data",input.eventPrefix + "/" + String(event.index) + suffix))
    }
    func firstFailure(_ values: [Phase0Failure]) -> Phase0Failure? {
        values.sorted { a,b in a.pointer == b.pointer ? Phase0Contract.scalarOrder(a.code,b.code) : Phase0Contract.scalarOrder(a.pointer,b.pointer) }.first
    }
    mutating func identify() throws {
        var ids: [String:P0Event] = [:]
        var conflicts: [Phase0Failure] = []
        for (i,value) in input.request["events"].elements.enumerated() {
            let e = P0Event(value:value,index:i)
            if let prior=ids[e.id] {
                if try Phase0JCS.canonical(prior.value) != Phase0JCS.canonical(e.value) { conflicts.append(.init(4,"event_id_conflict","data",input.eventPrefix + "/\(i)/eventId")) }
                else { deduplicated += 1 }
            } else { ids[e.id]=e; events.append(e) }
        }
        if let error=firstFailure(conflicts) { throw error }
        var sequences: Set<Int> = []
        for e in events where !sequences.insert(e.seq).inserted { conflicts.append(.init(4,"sequence_conflict","data",input.eventPrefix + "/\(e.index)/seq")) }
        if let error=firstFailure(conflicts) { throw error }
        let stream=events.min { $0.seq < $1.seq }!.value["streamId"]
        for e in events where e.value["streamId"] != stream { conflicts.append(.init(4,"foreign_stream","data",input.eventPrefix + "/\(e.index)/streamId")) }
        if let error=firstFailure(conflicts) { throw error }
        events.sort { $0.seq < $1.seq }
    }
    mutating func loseKnowledge(start: Int, end: Int, explicit: Bool) {
        gapStarts.insert(start); gapWindows.append((start,end)); lastGap=end
        for key in activity.keys where activity[key] == .yes { activity[key] = .unknown }
        for key in items.keys { items[key]?.zone=nil; items[key]?.actor=nil }
        for key in moves.keys where moves[key]?.active == .yes { moves[key]?.active = .unknown }
        if explicit { for i in history.indices where history[i].event.seq >= start { history[i].certain=false } }
        anchor=nil; mode=nil; actorsSinceGap=[]
    }
    mutating func entity(_ key: String, _ event: P0Event) -> Bool {
        let id=event.payload[key].text
        guard entities[id] == nil else { fail("duplicate_entity",event,"/payload/" + key); return false }
        entities[id]=event; return true
    }
    mutating func boundary(_ name: String) {
        if let old=materialBoundary, let i=materialPriority.firstIndex(of:old), let j=materialPriority.firstIndex(of:name), i <= j { return }
        materialBoundary=name
    }
    var completeBoard: Bool { items.count == 15 && items.values.allSatisfy { $0.zone != nil && $0.actor != nil } }
    func count(_ zone: String) -> Int { items.values.filter { $0.zone == zone }.count }
    var ten: Bool { completeBoard && count("spare") == 0 && ((count("left") == 10 && count("right") == 5) || (count("left") == 5 && count("right") == 10)) }
    var hasApp: Bool { items.values.contains { $0.actor == "app" } }
    var isInitial: Bool { completeBoard && items.allSatisfy { initial[$0.key] == $0.value.zone } }
    var materialDependencies: Set<String> { items.values.reduce(into:Set<String>()) { $0.formUnion($1.dependencies) } }
    mutating func updateAnchor(_ event: P0Event) {
        anchor=nil
        if ten && !hasApp && event.actor == "child" && materialBoundary == nil {
            let new=P0Anchor(event:event,dependencies:materialDependencies)
            anchor=new; history.append(new)
        }
    }
    mutating func run() throws -> Phase0Report {
        try identify()
        var previousSeq = -1
        for e in events {
            if previousSeq >= 0 && e.seq > previousSeq + 1 { loseKnowledge(start:previousSeq + 1,end:e.seq - 1,explicit:false) }
            previousSeq=e.seq
            if e.value.has("monotonic") {
                let clock=e.value["monotonic"], boot=clock["bootId"].text, ns=clock["ns"].integer!
                if let previous=clocks[boot], ns < previous { fail("monotonic_reversal",e,"/monotonic/ns") }
                clocks[boot]=ns
            }
            let lifecycle=["content.withdrawn","observation.invalidated","artifact.deleted","profile.erasure_requested"]
            if closing != nil && !lifecycle.contains(e.type) { fail("after_close",e,"/type"); continue }
            if opening == nil && e.type != "attempt.opened" { fail("missing_open",e,"/type"); continue }
            switch e.type {
            case "attempt.opened":
                guard opening == nil, e.seq == 0 else { fail("invalid_open",e,"/seq"); continue }
                opening=e
                let p=e.payload
                for (key,value) in ["taskContract":"sum-8-7","taskVersion":"p0-1.1.0","family":"addition-20","representation":"counters","target":"sum-8-7","startingState":"board-8-7-p0"] where p[key] != .string(value) { fail("task_binding",e,"/payload/" + key) }
                for item in p["initialMaterial"].elements {
                    let id=item["itemId"].text
                    if items[id] != nil { fail("duplicate_entity",e,"/payload/initialMaterial") }
                    initial[id]=item["zone"].text
                    items[id]=P0Item(zone:item["zone"].text,actor:"task",dependencies:[])
                }
                if items.count != 15 || count("left") != 8 || count("right") != 7 { fail("initial_material",e,"/payload/initialMaterial") }
            case "attempt.closed": closing=e
            case "input.captured":
                guard entity("inputId",e) else { continue }
                if let mode, mode != e.payload["mode"].text { fail("mode_mismatch",e,"/payload/mode"); continue }
                mode=e.payload["mode"].text; inputs[e.payload["inputId"].text]=e
            case "mode.changed":
                if let mode, mode != e.payload["from"].text { fail("mode_mismatch",e,"/payload/from") }
                mode=e.payload["to"].text
            case "recognition.proposed":
                guard entity("recognitionId",e) else { continue }
                guard let captured=inputs[e.payload["inputId"].text] else { fail("dangling_reference",e,"/payload/inputId"); continue }
                if !captured.payload["mode"].text.hasPrefix("handschrift_") { fail("recognition_mode",e,"/payload/inputId"); continue }
                readings[e.payload["recognitionId"].text]=e
            case "answer.committed": commit(e)
            case "response.retracted":
                let id=e.payload["answerId"].text
                guard answers[id] != nil else { fail("dangling_reference",e,"/payload/answerId"); continue }
                guard activity[id] != .no else { fail("inactive_answer",e,"/payload/answerId"); continue }
                activity[id] = .no
                if selectedAnswer == id { selectedAnswer=nil }
            case "material.moved": move(e)
            case "action.undone": undo(e)
            case "support.presented": support(e)
            case "condition.observed":
                let kind=e.payload["kind"].text
                if kind == "gap" {
                    if let start=e.payload["sinceSeq"].integer, start > 0 && start <= e.seq {
                        loseKnowledge(start:start,end:e.seq,explicit:true)
                    } else { fail("gap_range",e,"/payload/sinceSeq") }
                } else if kind == "interruption" { loseKnowledge(start:e.seq,end:e.seq,explicit:true) }
            case "observation.invalidated":
                for (i,id) in e.payload["eventIds"].elements.enumerated() {
                    guard events.contains(where: { $0.id == id.text && $0.seq < e.seq }) else { fail("dangling_reference",e,"/payload/eventIds/\(i)"); continue }
                    invalid.insert(id.text)
                }
            case "content.withdrawn":
                if e.payload["content"] != input.request["candidate"]["content"] { fail("foreign_content",e,"/payload/content") }
                else { globalVeto=true }
            case "profile.erasure_requested":
                if e.payload["profileId"] != opening?.payload["profileId"] { fail("foreign_profile",e,"/payload/profileId") }
                else { globalVeto=true }
            case "artifact.saved":
                _ = entity("artifactId",e)
                if e.payload["origin"].text == "importiert" || e.payload["mediaType"].text != "text" { deferred.insert("P1-M-FIELD-EXTENDED") }
            case "artifact.deleted":
                let id=e.payload["artifactId"].text
                if entities[id]?.type != "artifact.saved" { fail("dangling_reference",e,"/payload/artifactId") }
                else if !deletedArtifacts.insert(id).inserted { fail("inactive_artifact",e,"/payload/artifactId") }
            case "self_report.recorded":
                _ = entity("reportId",e)
                if e.payload["target"].text.contains("execution") { deferred.insert("P1-M-FIELD-EXTENDED") }
            default: fail("schema",e,"/type")
            }
        }
        validateSurface()
        if let error=firstFailure(errors) { throw error }
        return report()
    }
    mutating func commit(_ e: P0Event) {
        let p=e.payload
        guard entity("answerId",e) else { return }
        guard let captured=inputs[p["inputId"].text] else { fail("dangling_reference",e,"/payload/inputId"); return }
        if activity.values.contains(.yes) { fail("active_answer",e,"/payload/answerId"); return }
        let origin=p["origin"].text
        if origin == "direkt" {
            if captured.payload["mode"].text.hasPrefix("handschrift_") { fail("direct_handwriting",e,"/payload/inputId"); return }
            if let mode, mode != captured.payload["mode"].text { fail("mode_mismatch",e,"/payload/inputId"); return }
            if Int(captured.payload["text"].text) != p["value"].integer { fail("direct_value_mismatch",e,"/payload/value"); return }
        } else {
            guard let reading=readings[p["fromRecognitionId"].text] else { fail("dangling_reference",e,"/payload/fromRecognitionId"); return }
            guard reading.payload["inputId"] == p["inputId"] else { fail("recognition_input",e,"/payload/fromRecognitionId"); return }
            let equal=Int(reading.payload["reading"].text) == p["value"].integer
            if origin == "korrigiert" ? equal : !equal { fail("recognition_value",e,"/payload/value"); return }
        }
        for key in activity.keys { activity[key] = .no }
        let id=p["answerId"].text; answers[id]=e; activity[id] = .yes; selectedAnswer=id
    }
    mutating func move(_ e: P0Event) {
        let p=e.payload
        guard entity("moveId",e) else { return }
        let names=p["items"].elements.map(\.text)
        let before=errors.count
        if p["fromZone"] == p["toZone"] { fail("ineffective_move",e,"/payload/toZone") }
        for (i,id) in names.enumerated() {
            guard let item=items[id] else { fail("dangling_reference",e,"/payload/items/\(i)"); continue }
            if let zone=item.zone, zone != p["fromZone"].text { fail("wrong_source",e,"/payload/fromZone") }
        }
        guard errors.count == before else { return }
        let prior=Dictionary(uniqueKeysWithValues:names.map { ($0,items[$0]!) })
        let ancestors=Set(moves.filter { _,m in m.active != .no && !Set(m.previous.keys).isDisjoint(with:names) }.map(\.key))
        let starting=isInitial
        if e.actor == "app" && (anchor != nil || !appDetours.isEmpty) { appDetours.insert(p["moveId"].text) }
        if e.actor == "child" && !appDetours.isEmpty { childDuringDetour=true }
        if lastGap >= 0 { actorsSinceGap.insert(e.actor) }
        for id in names { items[id]=P0Item(zone:p["toZone"].text,actor:e.actor,dependencies:[e.id]) }
        moves[p["moveId"].text]=P0Move(event:e,previous:prior,active:.yes,ancestors:ancestors)
        if e.actor == "app" {
            supports.append(.init(event:e,ten:starting && ten ? .yes : .unknown))
            if !starting && !appDetours.isEmpty && ten { boundary("P1-DETOUR-INVERSE") }
        }
        if lastGap >= 0 && actorsSinceGap.count > 1 && !completeBoard { boundary("P1-M-SEMANTIC-EXTENDED") }
        updateAnchor(e)
    }
    mutating func undo(_ e: P0Event) {
        let id=e.payload["moveId"].text
        guard var m=moves[id] else { fail("dangling_reference",e,"/payload/moveId"); return }
        guard m.event.actor == e.actor else { fail("undo_actor",e,"/actor"); return }
        guard m.active != .no else { fail("inactive_move",e,"/payload/moveId"); return }
        let descendants=moves.filter { $0.value.ancestors.contains(id) && $0.value.active != .no }
        if descendants.values.contains(where: { $0.active == .yes }) { fail("undo_dependency",e,"/payload/moveId"); return }
        let uncertain=descendants.values.contains { $0.active == .unknown }
        if uncertain && descendants.count >= 2 && descendants.values.allSatisfy({ $0.event.actor == e.actor && Set($0.previous.keys) == Set(m.previous.keys) }) { boundary(e.actor == "app" ? "P1-U07-APP" : "P1-U07-CHILD") }
        else if uncertain && gapWindows.filter({ $0.1 >= m.event.seq }).count >= 2 { boundary("P1-UNDO-MULTIGAP") }
        else if lastGap >= m.event.seq && e.actor == "app" && !history.isEmpty { boundary("P1-T05-RESTPROFILE") }
        else if appDetours.contains(id) {
            boundary(childDuringDetour ? "P1-DETOUR-COMPOSITE" : "P1-DETOUR-RESTORE")
        } else if uncertain { boundary("P1-M-SEMANTIC-EXTENDED") }
        let before=errors.count
        for item in m.previous.keys {
            if let zone=items[item]?.zone, zone != m.event.payload["toZone"].text { fail("undo_dependency",e,"/payload/moveId") }
        }
        guard errors.count == before else { return }
        for (id,old) in m.previous {
            var restored=old
            // Undo beobachtet sein Ziel, aber nicht eine unbekannte Vorposition.
            if e.actor == "child" { restored.actor = old.zone == nil ? nil : "child" }
            restored.dependencies.formUnion([m.event.id,e.id])
            if uncertain { restored.zone=nil; restored.actor=nil }
            items[id]=restored
        }
        m.active = .no; moves[id]=m; appDetours.remove(id)
        updateAnchor(e)
    }
    mutating func support(_ e: P0Event) {
        guard entity("supportId",e) else { return }
        let p=e.payload, key=p["textKey"].text
        guard let text=Phase0Contract.hints[key] else {
            deferred.insert("P1-M-HELP-EXTENDED"); supports.append(.init(event:e,ten:.unknown)); return
        }
        if p["displayedText"] != .string(text) { fail("source_binding",e,"/payload/displayedText") }
        for (field,expected) in ["kind":"teilschritt","target":"ten.step","effect":"hinweis","channel":"visuell"] where p[field] != .string(expected) { fail("source_binding",e,"/payload/" + field) }
        let expectedKey: String?
        if !completeBoard { expectedKey="HU" }
        else if count("spare") != 0 { expectedKey=nil }
        else { expectedKey=[8:"H87",9:"H96",10:"H105",5:"H510"][count("left")] }
        if expectedKey != key { fail("source_binding",e,"/payload/textKey") }
        supports.append(.init(event:e,ten:.yes))
    }
    mutating func validateSurface() {
        let byID=Dictionary(uniqueKeysWithValues:events.map { ($0.id,$0) })
        for (i,s) in input.request["surfaceEvidence"].elements.enumerated() {
            let base=(input.snapshot == nil ? "" : "/request") + "/surfaceEvidence/\(i)"
            let from=s["fromSeq"].integer!, through=s["throughSeq"].integer!
            var seen:Set<String>=[]
            for (j,signal) in s["signals"].elements.enumerated() {
                let id=signal["eventId"].text
                guard let e=byID[id], e.seq >= from, e.seq <= through,
                      e.type == "support.presented" || (e.type == "material.moved" && e.actor == "app"), seen.insert(id).inserted else {
                    errors.append(.init(5,"source_binding","data",base + "/signals/\(j)/eventId")); continue
                }
                if e.type == "support.presented", Phase0Contract.hints[e.payload["textKey"].text] != nil, signal["target"] != .string("ten.step") { errors.append(.init(5,"source_binding","data",base + "/signals/\(j)/target")) }
            }
            if s["complete"] == .bool(true) {
                let required=Set(supports.filter { $0.event.seq >= from && $0.event.seq <= through }.map { $0.event.id })
                if seen != required { errors.append(.init(5,"source_binding","data",base + "/signals")) }
            }
        }
    }
    mutating func coverage(end: Int) -> Bool {
        let sources=input.request["surfaceEvidence"].elements
        func full(_ s: Phase0JSON) -> Bool {
            s["derivedFrom"] == .null && s["complete"] == .bool(true) && s["fromSeq"].integer == 0 && s["throughSeq"].integer! >= end && Set(s["channels"].elements.map(\.text)) == Set(Phase0Contract.channels)
        }
        let roots=sources.filter { $0["derivedFrom"] == .null }
        let fullRoots=roots.filter(full)
        var clean = fullRoots.count == 1 && roots.count == 1
        if let root=fullRoots.first {
            for source in sources where source["derivedFrom"] != .null {
                let parents=sources.filter { $0["sourceId"] == source["derivedFrom"] }
                guard let parent=parents.first else { clean=false; continue }
                let fields=["fromSeq","throughSeq","channels","complete","signals"]
                if !fields.allSatisfy({ parent[$0] == source[$0] }) { clean=false }
                // Die Kette muss zur allein vollständigen Root führen, nicht zu einer zweiten Quelle.
                var cursor=parent; var depth=0
                while cursor["derivedFrom"] != .null && depth < sources.count {
                    guard let next=sources.first(where: { $0["sourceId"] == cursor["derivedFrom"] }) else { clean=false; break }
                    cursor=next; depth += 1
                }
                if cursor["sourceId"] != root["sourceId"] { clean=false }
            }
        }
        if sources.count > 1 && !clean {
            if sources.contains(where: { $0["derivedFrom"] != .null }) || !fullRoots.isEmpty { deferred.insert("P1-COVERAGE-MULTISOURCE") }
            else { deferred.insert("P1-COVERAGE-PARTITIONS") }
        }
        return clean && gapStarts.isEmpty
    }
    func help(before seq: Int?, full: Bool) -> P0Truth {
        let scope=supports.filter { seq == nil || $0.event.seq < seq! }
        let signals=input.request["surfaceEvidence"].elements.flatMap { $0["signals"].elements }
        if scope.contains(where: { support in
            support.ten == .yes && !invalid.contains(support.event.id) && (seq == nil || !signals.contains { $0["eventId"].text == support.event.id && $0["order"].text == "unknown" })
        }) { return .yes }
        if !full || scope.contains(where: { $0.ten == .unknown || invalid.contains($0.event.id) }) { return .unknown }
        if seq != nil && scope.contains(where: { s in signals.contains { $0["eventId"].text == s.event.id && $0["order"].text == "unknown" } }) { return .unknown }
        return .no
    }
    mutating func report() -> Phase0Report {
        let end=closing?.seq ?? events.last!.seq
        let full=coverage(end:end)
        let localMaterialInvalid = !invalid.isDisjoint(with:materialDependencies)
        let contextInvalid=globalVeto || opening.map { invalid.contains($0.id) } == true || closing.map { invalid.contains($0.id) } == true
        var facts=Dictionary(uniqueKeysWithValues:Phase0Contract.factIds.map { ($0,P0Truth.unknown) })
        facts["observation.valid"]=contextInvalid ? .no : (closing == nil ? .unknown : .yes)
        facts["attempt.submitted"]=contextInvalid || closing == nil ? .unknown : .bool(closing!.payload["reason"].text == "submitted")
        facts["observation.complete"]=closing != nil && gapStarts.isEmpty ? .yes : .unknown
        let current=selectedAnswer.flatMap { answers[$0] }
        let capture=current.flatMap { inputs[$0.payload["inputId"].text] }
        let recognition=current.flatMap { readings[$0.payload["fromRecognitionId"].text] }
        let answerDeps=Set([current?.id,capture?.id,recognition?.id].compactMap { $0 })
        let answerInvalid = !answerDeps.isDisjoint(with:invalid)
        facts["answer.activity"]=selectedAnswer.flatMap { activity[$0] } ?? .no
        let definitive=current != nil && current!.payload["origin"].text != "automatisch_uebernommen"
        let currentDefinitive=definitive && facts["answer.activity"] == .yes
        if currentDefinitive && !answerInvalid {
            facts["answer.value.15"] = .bool(current!.payload["value"].integer == 15)
            facts["answer.deviation"] = .bool(current!.payload["value"].integer != 15)
        }
        facts["proof.result.valid"] = answerInvalid ? .no : (currentDefinitive ? .yes : .unknown)
        let materialUnknown = materialBoundary != nil && materialBoundary != "P1-DETOUR-INVERSE" && materialBoundary != "P1-ALTERNATIVE-PATHS"
        if completeBoard && !localMaterialInvalid && !materialUnknown {
            facts["proof.ten.valid"] = .yes; facts["proof.path.valid"] = .yes
            facts["board.ten.child"] = .bool(ten && !hasApp && anchor != nil)
            facts["board.ten.app"] = .bool(ten && hasApp)
            if ten { facts["board.path.child"] = .bool(!hasApp && anchor != nil) }
            else if isInitial || hasApp { facts["board.path.child"] = .no }
            else if count("spare") == 0 && [9,7,6].contains(count("left")) { facts["board.path.child"] = .no }
            else { boundary("P1-ALTERNATIVE-PATHS"); facts["board.path.child"] = .unknown }
        } else {
            facts["proof.ten.valid"]=localMaterialInvalid ? .no : .unknown
            facts["proof.path.valid"]=localMaterialInvalid ? .no : .unknown
            anchor=nil
        }
        let validHistory=history.filter { $0.certain && $0.dependencies.isDisjoint(with:invalid) }
        if !validHistory.isEmpty { facts["history.ten.child"] = .yes; facts["proof.history.valid"] = .yes }
        else if !history.isEmpty && history.allSatisfy({ !$0.dependencies.isDisjoint(with:invalid) }) { facts["proof.history.valid"] = .no }
        else if gapStarts.isEmpty && materialBoundary != "P1-M-SEMANTIC-EXTENDED" {
            facts["history.ten.child"] = .no; facts["proof.history.valid"] = .yes
        }
        if let materialBoundary { deferred.insert(materialBoundary) }
        let validSupports=supports.filter { !invalid.contains($0.event.id) }
        facts["support.general"] = !validSupports.isEmpty ? .yes : (full && supports.isEmpty ? .no : .unknown)
        facts["support.ten.received"] = help(before:nil,full:full)
        if let anchor { facts["support.ten.before"] = help(before:anchor.event.seq,full:full) }
        let unknownOrder=input.request["surfaceEvidence"].elements.flatMap { $0["signals"].elements }.contains { $0["order"].text == "unknown" }
        if unknownOrder && anchor != nil && !deferred.contains("P1-COVERAGE-MULTISOURCE") && !deferred.contains("P1-COVERAGE-PARTITIONS") { deferred.insert("P1-COVERAGE-COINCIDENT") }
        let extras=input.request["requestedClaims"].elements.map(\.text).filter { !Phase0Contract.claimIds.contains($0) }.sorted(by:Phase0Contract.scalarOrder)
        if !extras.isEmpty && !deferred.contains("P1-M-FIELD-EXTENDED") {
            let states=Set(history.map { help(before:$0.event.seq,full:full).rawValue })
            if history.count > 1 && states.count > 1 && extras.contains(where: { $0.hasPrefix("history.") }) { deferred.insert("P1-HISTORY-QUALIFICATION") }
            else { deferred.insert("P1-M-REPORT-EXTENDED") }
        }
        for key in ["proof.result.valid","proof.ten.valid","proof.path.valid","proof.history.valid"] {
            if contextInvalid { facts[key] = .no }
            else if closing == nil { facts[key] = .unknown }
        }
        let all = [
            ["proof.result.valid","answer.value.15"], ["proof.result.valid","answer.deviation"],
            ["proof.ten.valid","board.ten.child"], ["proof.ten.valid","board.ten.child","support.ten.before"],
            ["proof.path.valid","board.path.child"], ["proof.history.valid","history.ten.child"]
        ]
        let ruleIds=["p0.result","p0.deviation","p0.ten","p0.guided","p0.path","p0.history"]
        let texts=[
            "Dein abgegebenes Ergebnis stimmt.",
            "Die abgegebene Zahl passt noch nicht zu 8 + 7. Die Ursache bleibt offen.",
            "Du hast einen Zehnerweg mit 10 und 5 gelegt, ohne vorherigen Hinweis der App auf diesen Schritt.",
            "Du hast einen Zehnerweg mit 10 und 5 nach einem Hinweis auf diesen Schritt gelegt.",
            "Du hast einen passenden Rechenweg mit Material dargestellt.",
            "In diesem Versuch hast du einen Zehnerweg mit 10 und 5 dargestellt. Das beschreibt die damalige Handlung."
        ]
        var decisions: [String:Phase0JSON]=[:], claims:[Phase0JSON]=[]
        for i in Phase0Contract.claimIds.indices {
            let values=(["observation.valid","attempt.submitted"] + all[i]).map { facts[$0]! }
            let none: P0Truth = i == 2 ? facts["support.ten.before"]! : .no
            let decision = values.contains(.no) || none == .yes ? "must_not_claim" : (values.contains(.unknown) || none == .unknown ? "undecidable" : "must_claim")
            let claim=Phase0Contract.claimIds[i]; decisions[claim] = .string(decision)
            if decision == "must_claim" && input.request["requestedClaims"].elements.contains(.string(claim)) {
                claims.append(.obj(["claimId":.string(claim),"ruleId":.string(ruleIds[i]),"ruleVersion":.number(1),"text":.string(texts[i])]))
            }
        }
        func witness(_ value: String?) -> Phase0JSON { value.map(Phase0JSON.string) ?? .null }
        return .init(value:.obj([
            "namespace":.string(Phase0Contract.namespace),"schemaVersion":.string(Phase0Contract.version),
            "candidate":input.request["candidate"],"inputSha256":input.binding["inputSha256"],"contractSha256":input.binding["contractSha256"],
            "facts":.obj(facts.mapValues(\.json)),"decisions":.obj(decisions),"claims":.array(claims),
            "witnesses":.obj(["answerEventId":witness(current?.id),"inputEventId":witness(capture?.id),"recognitionEventId":witness(recognition?.id),"currentAnchorEventId":witness(anchor?.event.id),"historicalAnchorEventIds":.strings(history.map { $0.event.id }),"supportEventIds":.strings(supports.map { $0.event.id })]),
            "integrity":.obj(["uniqueEvents":.number(Double(events.count)),"deduplicated":.number(Double(deduplicated)),"gapStarts":.array(gapStarts.sorted().map { .number(Double($0)) })]),
            "deferred":.strings(deferred.sorted(by:Phase0Contract.scalarOrder)),
            "unsupportedClaims":.array(extras.map { .obj(["claimId":.string($0),"decision":.string("undecidable")]) }),
            "curriculumSourceStatus":.string("offen")
        ]))
    }
}
