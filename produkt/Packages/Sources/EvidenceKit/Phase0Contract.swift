import Foundation

public enum Phase0Contract {
    public static let namespace = "chnobel.phase0.minimal"
    public static let version = "p0-1.2.0"
    public static let contractSha256 = "dffe93316a825629f5c80e55c02770111f376ae14f6c122d9573fab41563e5e6"
    public static let candidateFields = ["build", "content", "rules", "model"]
    public static let channels = ["material", "highlight", "snap", "colourForm", "text", "audio", "voiceover", "haptik"]
    public static let claimIds = ["attempt.result.correct", "attempt.result.deviation", "attempt.ten", "attempt.ten.guided", "attempt.path.displayed", "history.ten.displayed"]
    public static let factIds = ["observation.valid", "attempt.submitted", "observation.complete", "proof.result.valid", "proof.ten.valid", "proof.path.valid", "proof.history.valid", "answer.value.15", "answer.deviation", "answer.activity", "board.ten.child", "board.ten.app", "board.path.child", "history.ten.child", "support.ten.before", "support.general", "support.ten.received"]
    public static let hints = [
        "H87": "Du kannst zuerst die Acht zur Zehn ergänzen. Lege dafür zwei Plättchen von B nach A.",
        "H96": "In A liegen neun Plättchen. Lege noch ein Plättchen von B nach A. Dann liegen dort zehn.",
        "H105": "In A liegen schon zehn Plättchen und in B fünf. Für diesen Zehnerschritt brauchst du kein weiteres Plättchen zu verschieben.",
        "H510": "In B liegen schon zehn Plättchen und in A fünf. Für diesen Zehnerschritt brauchst du kein weiteres Plättchen zu verschieben.",
        "HU": "Die aktuelle Materialspur ist unvollständig. Für einen Zehnerweg brauchst du eine Gruppe mit zehn Plättchen. Ich gebe deshalb keinen bestimmten Zug vor."
    ]
    public static func scalarOrder(_ a: String, _ b: String) -> Bool {
        a.unicodeScalars.map(\.value).lexicographicallyPrecedes(b.unicodeScalars.map(\.value))
    }
}

/// Die Aufruferseite beschafft diesen Parameter unabhängig von der Kandidatenantwort.
/// nil ist ein fehlendes Argument, niemals ein aus data rekonstruierter Default.
public struct Phase0Binding: Sendable {
    public let data: Data?
    public init(data: Data?) { self.data = data }
    public init(value: Phase0JSON) throws { data = try Phase0JCS.canonical(value, document: "binding") }
}
public struct Phase0RestoreBinding: Sendable {
    public let data: Data?
    public init(data: Data?) { self.data = data }
    public init(value: Phase0JSON) throws { data = try Phase0JCS.canonical(value, document: "binding") }
}
public struct Phase0Request: Sendable, Equatable { public let value: Phase0JSON }
public struct Phase0Report: Sendable, Equatable {
    public let value: Phase0JSON
    public var facts: Phase0JSON { value["facts"] }
    public var claims: [Phase0JSON] { value["claims"].elements }
}
public struct Phase0Snapshot: Sendable, Equatable {
    public let value: Phase0JSON
    public let report: Phase0Report
    public var request: Phase0Request { .init(value: value["request"]) }
    public var draft: String { value["draft"].text }
}

/// Kleine geschlossene Schemaauswertung: alle verwendeten Keywords sind explizit
/// implementiert. Fehlende Felder zeigen auf den existierenden Elternwert.
struct Phase0Schema {
    var errors: [Phase0Failure] = []
    let document: String
    mutating func add(_ code: String = "schema", _ path: String) { errors.append(.init(2, code, document, path)) }
    mutating func closed(_ value: Phase0JSON, required: [String], optional: [String] = [], at path: String) -> Bool {
        guard value.isObject else { add("schema", path); return false }
        for key in required where !value.has(key) { add("schema", path) }
        for m in value.members where !(required + optional).contains(where: { $0.utf8.elementsEqual(m.key.utf8) }) { add("schema", path + "/" + Phase0Pointer.token(m.key)) }
        return true
    }
    mutating func candidate(in parent: Phase0JSON, at path: String) {
        guard parent.isObject else { return }
        guard parent.has("candidate") else { add("candidate_missing", path); return }
        let value = parent["candidate"]; let p = path + "/candidate"
        guard value.isObject else { add("candidate_shape", p); return }
        for m in value.members where !Phase0Contract.candidateFields.contains(where: { $0.utf8.elementsEqual(m.key.utf8) }) { add("candidate_unknown_field", p + "/" + Phase0Pointer.token(m.key)) }
        for key in Phase0Contract.candidateFields {
            if !value.has(key) { add("candidate_" + key + "_missing", p) }
            else if !value[key].isString || value[key].text.isEmpty { add("candidate_" + key + "_shape", p + "/" + key) }
        }
    }
    mutating func check(_ value: Phase0JSON, _ schema: Phase0JSON, _ path: String) {
        if schema.has("const"), value != schema["const"] { add("schema", path) }
        if schema.has("enum"), !schema["enum"].elements.contains(value) { add("schema", path) }
        if schema.has("type") {
            let expected = schema["type"].isArray ? schema["type"].elements.map(\.text) : [schema["type"].text]
            guard expected.contains(where: { matchesType(value, $0) }) else { add("schema", path); return }
        }
        if value.isObject {
            for r in schema["required"].elements where !value.has(r.text) { add("schema", path) }
            let properties = schema["properties"]
            for m in value.members {
                let p = path + "/" + Phase0Pointer.token(m.key)
                if properties.has(m.key) { check(m.value, properties[m.key], p) }
                else if schema["additionalProperties"] == .bool(false) { add("schema", p) }
            }
        }
        if value.isArray {
            let values = value.elements
            if let min = schema["minItems"].integer, values.count < min { add("schema", path) }
            if let max = schema["maxItems"].integer, values.count > max { add("schema", path) }
            if schema["uniqueItems"] == .bool(true) {
                for i in values.indices where values.prefix(i).contains(values[i]) { add("schema", path) }
            }
            if schema.has("items") { for (i,v) in values.enumerated() { check(v, schema["items"], path + "/" + String(i)) } }
        }
        if value.isString {
            if let min = schema["minLength"].integer, value.text.unicodeScalars.count < min { add("schema", path) }
            if schema.has("pattern"), !Self.patternValid(value.text, schema["pattern"].text) { add("schema", path) }
            if schema["format"].text == "date-time", !Self.dateValid(value.text) { add("schema", path) }
            if schema["format"].text == "uuid", UUID(uuidString: value.text) == nil { add("schema", path) }
        }
        if let number = value.double {
            if let min = schema["minimum"].double, number < min { add("schema", path) }
            if let max = schema["maximum"].double, number > max { add("schema", path) }
        }
        for child in schema["allOf"].elements { check(value, child, path) }
        if schema.has("if") {
            var condition = Phase0Schema(document: document); condition.check(value, schema["if"], path)
            let branch = condition.errors.isEmpty ? "then" : "else"
            if schema.has(branch) { check(value, schema[branch], path) }
        }
        if schema.has("not") {
            var negative = Phase0Schema(document: document); negative.check(value, schema["not"], path)
            if negative.errors.isEmpty { add("schema", path) }
        }
    }
    func matchesType(_ value: Phase0JSON, _ type: String) -> Bool {
        switch type {
        case "object": value.isObject
        case "array": value.isArray
        case "string": value.isString
        case "boolean": value.boolean != nil
        case "number": value.double != nil
        case "integer": value.double.map { $0.isFinite && $0.rounded(.towardZero) == $0 } ?? false
        case "null": value == .null
        default: false
        }
    }
    static func patternValid(_ value: String, _ pattern: String) -> Bool {
        guard let range=value.range(of:pattern,options:.regularExpression) else { return false }
        // Geschlossene Feldformen erlauben kein abschliessendes LF, das einige
        // Regex-Engines vor einem $-Anker sonst durchlassen.
        return !pattern.hasSuffix("$") || range.upperBound == value.endIndex
    }
    static func dateValid(_ value: String) -> Bool {
        let pattern = #"^([0-9]{4})-([0-9]{2})-([0-9]{2})[Tt]([0-9]{2}):([0-9]{2}):([0-9]{2})(\.[0-9]+)?([Zz]|[+-][0-9]{2}:[0-9]{2})$"#
        guard patternValid(value,pattern) else { return false }
        let bytes = Array(value.utf8)
        func n(_ start: Int, _ length: Int) -> Int { Int(String(decoding: bytes[start..<(start + length)], as: UTF8.self))! }
        let year=n(0,4), month=n(5,2), day=n(8,2)
        let leap = year % 4 == 0 && (year % 100 != 0 || year % 400 == 0)
        let days = [31,leap ? 29 : 28,31,30,31,30,31,31,30,31,30,31]
        guard (1...12).contains(month), day >= 1, day <= days[month - 1], n(11,2) <= 23, n(14,2) <= 59, n(17,2) <= 59 else { return false }
        if bytes.last != 90 && bytes.last != 122 {
            return n(bytes.count - 5,2) <= 23 && n(bytes.count - 2,2) <= 59
        }
        return true
    }
    func finish() throws {
        let fields = Phase0Contract.candidateFields.map { "candidate_" + $0 + "_missing" }
        if let first = errors.sorted(by: { a,b in
            if a.pointer != b.pointer { return Phase0Contract.scalarOrder(a.pointer,b.pointer) }
            if let i = fields.firstIndex(of: a.code), let j = fields.firstIndex(of: b.code) { return i < j }
            return Phase0Contract.scalarOrder(a.code,b.code)
        }).first { throw first }
    }
    mutating func digest(_ value: Phase0JSON, _ key: String, _ path: String = "") {
        let code = key.replacingOccurrences(of: "Sha256", with: "_sha256")
        if !value.has(key) { add(code + "_missing", path) }
        else if !value[key].isString || !Self.patternValid(value[key].text,"^[0-9a-f]{64}$") {
            add(code + "_shape", path + "/" + key)
        }
    }
    mutating func binding(_ value: Phase0JSON, restore: Bool) {
        guard value.isObject else { add("binding_missing", ""); return }
        let keys = ["candidate", "contractSha256", "inputSha256"] + (restore ? ["transportSha256"] : [])
        _ = closed(value, required: [], optional: keys, at: "")
        candidate(in: value, at: "")
        for key in keys where key != "candidate" { digest(value,key) }
    }
    mutating func request(_ value: Phase0JSON, path: String = "") throws {
        guard closed(value, required: ["namespace", "schemaVersion", "events", "surfaceEvidence", "requestedClaims"], optional: ["candidate"], at: path) else { return }
        candidate(in: value, at: path)
        if value.has("schemaVersion"), value["schemaVersion"] != .string(Phase0Contract.version) { add("unsupported_version", path + "/schemaVersion") }
        if value.has("namespace"), value["namespace"] != .string(Phase0Contract.namespace) { add("schema", path + "/namespace") }
        let eventSchema = try Phase0JCS.parse(Data(Phase0EventSchema.text.utf8))
        if value.has("events") {
            if !value["events"].isArray || value["events"].elements.isEmpty { add("schema", path + "/events") }
            for (i,event) in value["events"].elements.enumerated() {
                let p = path + "/events/" + String(i)
                var schema = eventSchema
                schema["required"] = .strings(schema["required"].elements.map(\.text).filter { $0 != "candidate" })
                check(event,schema,p); candidate(in: event, at: p)
            }
        }
        let stringList: Phase0JSON = .obj(["type": .string("array"), "items": .obj(["type": .string("string"), "minLength": .number(1)]), "uniqueItems": .bool(true)])
        if value.has("requestedClaims") { check(value["requestedClaims"],stringList,path + "/requestedClaims") }
        if !value["surfaceEvidence"].isArray { if value.has("surfaceEvidence") { add("schema",path + "/surfaceEvidence") }; return }
        let maxSeq = value["events"].elements.compactMap { $0["seq"].integer }.max() ?? 0
        var sourceIDs: Set<Data> = []
        for (i,source) in value["surfaceEvidence"].elements.enumerated() {
            let p = path + "/surfaceEvidence/" + String(i)
            guard closed(source, required: ["sourceId","derivedFrom","fromSeq","throughSeq","channels","complete","signals"], at:p) else { continue }
            if !source["sourceId"].isString || source["sourceId"].text.isEmpty || sourceIDs.contains(Data(source["sourceId"].text.utf8)) { add("schema",p + "/sourceId") }
            if source["derivedFrom"] != .null && (!source["derivedFrom"].isString || !sourceIDs.contains(Data(source["derivedFrom"].text.utf8))) { add("schema",p + "/derivedFrom") }
            sourceIDs.insert(Data(source["sourceId"].text.utf8))
            for field in ["fromSeq","throughSeq"] {
                guard let seq=source[field].integer, seq >= 0 && seq <= maxSeq else { add("schema",p + "/" + field); continue }
            }
            if let a=source["fromSeq"].integer, let b=source["throughSeq"].integer, a > b { add("schema",p + "/throughSeq") }
            check(source["channels"],stringList,p + "/channels")
            for (j,channel) in source["channels"].elements.enumerated() where !Phase0Contract.channels.contains(channel.text) { add("schema",p + "/channels/" + String(j)) }
            if source["complete"].boolean == nil { add("schema",p + "/complete") }
            if !source["signals"].isArray { add("schema",p + "/signals") }
            for (j,signal) in source["signals"].elements.enumerated() {
                let q = p + "/signals/" + String(j)
                guard closed(signal, required:["eventId","target","order"], at:q) else { continue }
                check(signal["eventId"],eventSchema["properties"]["eventId"],q + "/eventId")
                if !["ten.step","doubles.step","result","navigation","unknown"].contains(signal["target"].text) { add("schema",q + "/target") }
                if !["seq","unknown"].contains(signal["order"].text) { add("schema",q + "/order") }
            }
        }
    }
    mutating func snapshot(_ value: Phase0JSON) throws {
        guard closed(value, required:["localFormat","request","draft","commitState"], at: "") else { return }
        if value.has("localFormat"), value["localFormat"] != .string("p0-3") { add("unsupported_restore","/localFormat") }
        if value.has("commitState"), value["commitState"] != .string("committed") { add("schema","/commitState") }
        if value.has("draft"), !value["draft"].isString || !Self.patternValid(value["draft"].text,"^[0-9]{0,3}$") { add("schema","/draft") }
        try finish() // Hülle hat Vorrang vor dem Requestunterbaum.
        try request(value["request"],path:"/request")
    }
}

public enum Phase0Codec {
    public static func decode(data: Data) throws -> Phase0Request {
        let value = try Phase0JCS.parse(data)
        var validator = Phase0Schema(document:"data")
        try validator.request(value); try validator.finish()
        return .init(value:value)
    }
}

struct Phase0Validated {
    let request: Phase0JSON
    let binding: Phase0JSON
    let snapshot: Phase0JSON?
    let eventPrefix: String
    static func read(data: Data, bindingData: Data?, restore: Bool) throws -> Self {
        let raw = try Phase0JCS.parse(data)
        let binding = try bindingData.map { try Phase0JCS.parse($0,document:"binding") } ?? .null
        var structure = Phase0Schema(document:"data")
        if restore { try structure.snapshot(raw) } else { try structure.request(raw) }
        try structure.finish()
        var external = Phase0Schema(document:"binding"); external.binding(binding,restore:restore); try external.finish()
        let request = restore ? raw["request"] : raw
        guard binding["contractSha256"] == .string(Phase0Contract.contractSha256) else { throw Phase0Failure(3,"contract_binding","binding","/contractSha256") }
        if restore, binding["transportSha256"] != .string(try Phase0JCS.hash(raw)) { throw Phase0Failure(3,"transport_binding","binding","/transportSha256") }
        guard binding["inputSha256"] == .string(try Phase0JCS.hash(request)) else { throw Phase0Failure(3,"input_binding","binding","/inputSha256") }
        let prefix = restore ? "/request" : ""
        try compareCandidate(request["candidate"],binding["candidate"],document:"data",path:prefix + "/candidate",stage:3)
        for (i,event) in request["events"].elements.enumerated() {
            try compareCandidate(event["candidate"],binding["candidate"],document:"data",path:prefix + "/events/" + String(i) + "/candidate",stage:3)
        }
        return .init(request:request,binding:binding,snapshot:restore ? raw : nil,eventPrefix:prefix + "/events")
    }
    static func compareCandidate(_ value: Phase0JSON, _ expected: Phase0JSON, document: String, path: String, stage: Int) throws {
        for key in Phase0Contract.candidateFields where value[key] != expected[key] { throw Phase0Failure(stage,"candidate_" + key + "_mismatch",document,path + "/" + key) }
    }
}
