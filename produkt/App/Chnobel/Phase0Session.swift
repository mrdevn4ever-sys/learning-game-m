import EvidenceKit
import Foundation
import Observation

@MainActor
@Observable
final class Phase0Session {
    static let candidate:Phase0JSON = .obj(["build":.string("phase0-development-03"),"content":.string("sum-8-7-p0"),"rules":.string("p0-1.2.0"),"model":.string("recognition-disabled")])
    private let store:Phase0ArchiveStore
    private(set) var snapshot:Phase0Snapshot
    private(set) var draft:String
    private(set) var requiresNewContext=false
    var selected:Set<String>=[]
    var errorText:String?
    var visibleHelp:String?
    var report:Phase0Report { snapshot.report }
    var request:Phase0JSON { snapshot.request.value }
    var events:[Phase0JSON] { request["events"].elements.sorted { $0["seq"].integer! < $1["seq"].integer! } }
    var closed:Bool { events.contains { $0["type"].text == "attempt.closed" } }
    var canEdit:Bool { !closed && !requiresNewContext }
    init(store:Phase0ArchiveStore) throws {
        let loaded=try store.load()
        let restored:Phase0Snapshot
        if let loaded { restored=loaded.snapshot }
        else { restored=try store.save(request:Self.newRequest(),draft:"") }
        self.store=store; snapshot=restored; draft=restored.draft
        requiresNewContext=loaded?.uncertainNewerCommit ?? false
    }
    static func uuid() -> Phase0JSON { .string(UUID().uuidString.lowercased()) }
    static func newRequest(profile:Phase0JSON? = nil, interrupted:Bool = false) -> Phase0JSON {
        let stream=uuid()
        let material=(0..<15).map { i in Phase0JSON.obj(["itemId":uuid(),"zone":.string(i < 8 ? "left":"right"),"origin":.string("task")]) }
        let opened=event(type:"attempt.opened",actor:"system",seq:0,stream:stream,payload:.obj(["taskContract":.string("sum-8-7"),"taskVersion":.string("p0-1.1.0"),"family":.string("addition-20"),"representation":.string("counters"),"target":.string("sum-8-7"),"startingState":.string("board-8-7-p0"),"profileId":profile ?? uuid(),"initialMaterial":.array(material)]))
        var request=Phase0JSON.obj(["namespace":.string(Phase0Contract.namespace),"schemaVersion":.string(Phase0Contract.version),"candidate":candidate,"events":.array([opened]),"surfaceEvidence":.array([.obj(["sourceId":.string("local-synthetic-surface"),"derivedFrom":.null,"fromSeq":.number(0),"throughSeq":.number(0),"channels":.strings(Phase0Contract.channels),"complete":.bool(true),"signals":.array([])])]),"requestedClaims":.strings(Phase0Contract.claimIds)])
        if interrupted { append(type:"condition.observed",actor:"system",payload:.obj(["kind":.string("interruption"),"detail":.string("Nicht bestätigte frühere Commitgrenze; neuer Fortsetzungskontext.")]),to:&request) }
        return request
    }
    static func event(type:String,actor:String,seq:Int,stream:Phase0JSON,payload:Phase0JSON) -> Phase0JSON {
        .obj(["schemaVersion":.string(Phase0Contract.version),"candidate":candidate,"type":.string(type),"actor":.string(actor),"eventId":uuid(),"streamId":stream,"seq":.number(Double(seq)),"occurredAt":.string(ISO8601DateFormatter().string(from:Date())),"payload":payload])
    }
    static func append(type:String,actor:String,payload:Phase0JSON,to request:inout Phase0JSON,signal:String? = nil) {
        var events=request["events"].elements
        let seq=(events.compactMap { $0["seq"].integer }.max() ?? -1) + 1
        let value=event(type:type,actor:actor,seq:seq,stream:events[0]["streamId"],payload:payload)
        events.append(value); request["events"] = .array(events)
        var surface=request["surfaceEvidence"].elements[0]
        surface["throughSeq"] = .number(Double(seq))
        if let signal {
            var signals=surface["signals"].elements
            signals.append(.obj(["eventId":value["eventId"],"target":.string(signal),"order":.string("seq")]))
            surface["signals"] = .array(signals)
        }
        request["surfaceEvidence"] = .array([surface])
    }
    var material:[Phase0JSON] { events.first { $0["type"].text == "attempt.opened" }?["payload"]["initialMaterial"].elements ?? [] }
    var positions:[String:String] {
        var positions=Dictionary(uniqueKeysWithValues:material.map { ($0["itemId"].text,$0["zone"].text) })
        var previous:[String:[String:String]]=[:]
        for event in events {
            let p=event["payload"]
            if event["type"].text == "material.moved" {
                let names=p["items"].elements.map(\.text)
                previous[p["moveId"].text]=Dictionary(uniqueKeysWithValues:names.compactMap { id in positions[id].map { (id,$0) } })
                for id in names { positions[id]=p["toZone"].text }
            } else if event["type"].text == "action.undone", let old=previous[p["moveId"].text] {
                for (id,zone) in old { positions[id]=zone }
            }
        }
        return positions
    }
    var activeMoves:[Phase0JSON] {
        let removed=Set(events.filter { $0["type"].text == "action.undone" }.map { $0["payload"]["moveId"].text })
        return events.filter { $0["type"].text == "material.moved" && !removed.contains($0["payload"]["moveId"].text) }
    }
    func digit(_ digit:Int) { guard canEdit, (0...9).contains(digit), draft.count < 3 else { return }; save(request:request,draft:draft + String(digit)) }
    func clear() { guard canEdit else { return }; save(request:request,draft:"") }
    func select(_ id: String) {
        guard canEdit else { return }
        let board = positions
        guard let zone = board[id] else { return }
        if selected.remove(id) != nil { return }
        // Ein Zug hat genau ein Ausgangsfeld. Ein Feldwechsel beginnt eine neue Auswahl.
        if let first = selected.first, board[first] != zone { selected.removeAll() }
        selected.insert(id)
    }
    func place(_ zone:String) {
        guard canEdit, !selected.isEmpty else { return }
        let names=selected.sorted(), current=positions
        guard let from=names.first.flatMap({ current[$0] }), names.allSatisfy({ current[$0] == from }), from != zone else { return }
        change { next in Self.append(type:"material.moved",actor:"child",payload:.obj(["moveId":Self.uuid(),"items":.strings(names),"fromZone":.string(from),"toZone":.string(zone),"via":.string("antippen_ablegen")]),to:&next) }
    }
    func submit() {
        guard canEdit, !draft.isEmpty else { return }
        commitNumber(draft, mode: "ziffernblock")
    }

    /// Der Auswahlknopf steht neben dem Ziffernblock. Nur wenn das Kind
    /// ihn drückt, ist die dort sichtbare Zahl eine direkte Auswahl.
    /// Zeichnungen und Vorschläge gehören nicht in diesen Speicher.
    func chooseNumber(_ text: String) -> Bool {
        guard canEdit, draft.isEmpty, (1...2).contains(text.utf8.count),
              text.utf8.allSatisfy({ (48...57).contains($0) }) else { return false }
        commitNumber(text, mode: "auswahl")
        return errorText == nil
    }

    private var inputMode: String? {
        for event in events.reversed() {
            let payload = event["payload"]
            switch event["type"].text {
            case "input.captured": return payload["mode"].text
            case "mode.changed": return payload["to"].text
            case "condition.observed" where ["gap", "interruption"].contains(payload["kind"].text):
                return nil
            default: continue
            }
        }
        return nil
    }

    private func commitNumber(_ text: String, mode: String) {
        guard let value = Int(text) else { return }
        change(clearDraft:true) { next in
            if let answer=events.last(where:{ $0["type"].text == "answer.committed" }), report.facts["answer.activity"].text != "falsch" {
                Self.append(type:"response.retracted",actor:"child",payload:.obj(["answerId":answer["payload"]["answerId"]]),to:&next)
            }
            if let previous = inputMode, previous != mode {
                Self.append(type: "mode.changed", actor: "child",
                            payload: .obj(["from": .string(previous), "to": .string(mode)]), to: &next)
            }
            let id=Self.uuid()
            Self.append(type:"input.captured",actor:"child",payload:.obj(["inputId":id,"mode":.string(mode),"text":.string(text)]),to:&next)
            Self.append(type:"answer.committed",actor:"child",payload:.obj(["answerId":Self.uuid(),"inputId":id,"origin":.string("direkt"),"value":.number(Double(value))]),to:&next)
        }
    }
    func finish(aborted:Bool = false) {
        guard canEdit, aborted || draft.isEmpty else { return }
        change(clearDraft: true) { next in Self.append(type:"attempt.closed",actor:"system",payload:.obj(["reason":.string(aborted ? "aborted":"submitted")]),to:&next) }
    }
    func undo() {
        guard canEdit, let move=activeMoves.last else { return }
        change { next in Self.append(type:"action.undone",actor:move["actor"].text,payload:.obj(["moveId":move["payload"]["moveId"]]),to:&next) }
    }
    func help() {
        guard canEdit else { return }
        let p=positions; let a=p.values.filter { $0 == "left" }.count, b=p.values.filter { $0 == "right" }.count
        let key:String
        if report.facts["board.ten.child"].text == "unbekannt" { key="HU" }
        else if a == 8 && b == 7 { key="H87" }
        else if a == 9 && b == 6 { key="H96" }
        else if a == 10 && b == 5 { key="H105" }
        else if a == 5 && b == 10 { key="H510" }
        else {
            // Auch ein nicht klassifizierter Hinweis wird protokolliert. Er
            // erzeugt keine erfundene neutrale oder zielgerichtete Wirkung.
            let text="Für diese Darstellung gebe ich keinen bestimmten Zug vor."
            change { next in Self.append(type:"support.presented",actor:"app",payload:.obj(["supportId":Self.uuid(),"kind":.string("teilschritt"),"target":.string("navigation"),"effect":.string("hinweis"),"channel":.string("visuell"),"textKey":.string("EXT-NO-MOVE"),"displayedText":.string(text)]),to:&next,signal:"unknown") }
            if errorText == nil { visibleHelp=text }
            return
        }
        let text=Phase0Contract.hints[key]!
        change { next in Self.append(type:"support.presented",actor:"app",payload:.obj(["supportId":Self.uuid(),"kind":.string("teilschritt"),"target":.string("ten.step"),"effect":.string("hinweis"),"channel":.string("visuell"),"textKey":.string(key),"displayedText":.string(text)]),to:&next,signal:"ten.step") }
        if errorText == nil { visibleHelp=text }
    }
    var canDemonstrate: Bool {
        let board = positions
        return canEdit && board.values.filter { $0 == "left" }.count == 8 && board.values.filter { $0 == "right" }.count == 7
    }
    func demo() {
        guard canDemonstrate else { return }
        let names=material.filter { positions[$0["itemId"].text] == "right" }.prefix(2).map { $0["itemId"].text }
        change { next in Self.append(type:"material.moved",actor:"app",payload:.obj(["moveId":Self.uuid(),"items":.strings(names),"fromZone":.string("right"),"toZone":.string("left"),"via":.string("app_demo")]),to:&next,signal:"ten.step") }
    }
    func newAttempt() {
        let profile=material.isEmpty ? nil : events.first?["payload"]["profileId"]
        let next=Self.newRequest(profile:profile,interrupted:requiresNewContext)
        save(request:next,draft:"")
        if errorText == nil { requiresNewContext=false }
    }
    private func change(clearDraft:Bool = false,_ operation:(inout Phase0JSON) -> Void) {
        var next=request; operation(&next)
        save(request:next,draft:clearDraft ? "":draft)
    }
    private func save(request:Phase0JSON,draft:String) {
        do {
            let saved=try store.save(request:request,draft:draft)
            // Eine reine Entwurfsänderung lässt das Brett und den angezeigten Hinweis bestehen.
            if request != self.request {
                selected.removeAll()
                visibleHelp = nil
            }
            snapshot=saved
            self.draft = draft
            errorText = nil
        } catch Phase0ArchiveError.unconfirmedCommit {
            markUnconfirmed()
        } catch Phase0ArchiveError.keychainWrite {
            markUnconfirmed()
        } catch { errorText="Die Handlung wurde nicht bestätigt. Die vorherige Seite bleibt erhalten." }
    }
    private func markUnconfirmed() {
        requiresNewContext=true
        selected=[]
        visibleHelp=nil
        errorText="Die letzte Handlung konnte nicht bestätigt werden."
    }
    #if DEBUG
    func syntheticCorrection() {
        guard canEdit else { return }
        change { next in
            let input=Self.uuid(), recognition=Self.uuid()
            Self.append(type:"input.captured",actor:"child",payload:.obj(["inputId":input,"mode":.string("handschrift_finger"),"text":.null]),to:&next)
            Self.append(type:"recognition.proposed",actor:"app",payload:.obj(["recognitionId":recognition,"inputId":input,"reading":.string("16"),"confidence":.number(1),"alternatives":.array([])]),to:&next)
            Self.append(type:"answer.committed",actor:"child",payload:.obj(["answerId":Self.uuid(),"inputId":input,"fromRecognitionId":recognition,"origin":.string("korrigiert"),"value":.number(15)]),to:&next)
            Self.append(type:"mode.changed",actor:"child",payload:.obj(["from":.string("handschrift_finger"),"to":.string("ziffernblock")]),to:&next)
        }
    }
    func syntheticGap() {
        guard canEdit else { return }
        change { next in let seq=(next["events"].elements.compactMap { $0["seq"].integer }.max() ?? 0) + 1
            Self.append(type:"condition.observed",actor:"system",payload:.obj(["kind":.string("gap"),"sinceSeq":.number(Double(seq)),"detail":.string("Explizite synthetische Lückenprobe.")]),to:&next)
        }
    }
    #endif
}
