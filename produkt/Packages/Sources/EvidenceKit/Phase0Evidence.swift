import Foundation

public struct Phase0RunBinding: Sendable {
    public let data: Data?
    public init(data: Data?) { self.data=data }
    public init(value: Phase0JSON) throws { data=try Phase0JCS.canonical(value,document:"expectedBinding") }
}

/// Reine Struktur-/Bindungsprüfung. Erfolg ist ausdrücklich KEINE Freigabe und
/// beweist weder den tatsächlichen Lauf noch die Identität des Ausstellers.
public enum Phase0Evidence {
    public static func validate(record: Data, expected: Phase0RunBinding? = nil) throws -> Phase0JSON {
        let value=try Phase0JCS.parse(record,document:"record")
        let external=try expected?.data.map { try Phase0JCS.parse($0,document:"expectedBinding") } ?? .null
        guard external.isObject else { throw Phase0Failure(2,"binding_missing","expectedBinding","") }
        try shape(value,external:false)
        try shape(external,external:true)
        let definition=external["runContract"]
        func fail(_ stage: Int, _ code: String, _ field: String, external: Bool = false) throws -> Never {
            throw Phase0Failure(stage,code,external ? "expectedBinding" : "record","/" + field)
        }
        guard external["runContractSha256"] == .string(try Phase0JCS.hash(definition)) else { try fail(3,"run_contract_binding","runContractSha256",external:true) }
        guard !definition[definition["primaryPopulation"].text].elements.isEmpty else { try fail(3,"run_contract_binding","runContract",external:true) }
        for (key,target) in [("runContractId","id"),("runKind","runKind"),("implementation","implementation")] {
            guard value[key] == definition[target] else { try fail(4,"run_contract_binding",key) }
        }
        guard value["runContractSha256"] == external["runContractSha256"] else { try fail(4,"run_contract_binding","runContractSha256") }
        try Phase0Validated.compareCandidate(value["candidate"],external["candidate"],document:"record",path:"/candidate",stage:5)
        for key in ["sourceCommit","issuer"] where value[key] != external[key] { try fail(6,"source_binding",key) }
        for key in ["artifactSha256","contractSha256","casesSha256","reportSha256"] where value[key] != external[key] { try fail(7,"digest_binding",key) }
        let dimensions=[("CaseIds","caseIds"),("TestIds","nativeTestIds"),("TransportIds","transportCaseIds")]
        for (suffix,key) in dimensions where value["expected" + suffix] != definition[key] { try fail(8,"count_binding","expected" + suffix) }
        for (stage,state,code) in [(9,"skipped","skipped_required"),(10,"failed","failed_required")] {
            for (suffix,_) in dimensions where !value[state + suffix].elements.isEmpty { try fail(stage,code,state + suffix) }
            if value["status"].text == state {
                let suffix=definition["primaryPopulation"].text == "nativeTestIds" ? "TestIds" : "CaseIds"
                try fail(stage,code,state + suffix)
            }
        }
        for (suffix,key) in dimensions where value["executed" + suffix] != definition[key] { try fail(11,"count_binding","executed" + suffix) }
        return .obj(["structureValid":.bool(true),"releaseAuthorized":.bool(false)])
    }
    private static func shape(_ value: Phase0JSON, external: Bool) throws {
        var check=Phase0Schema(document:external ? "expectedBinding" : "record")
        let common=["sourceCommit","artifactSha256","contractSha256","casesSha256","issuer","reportSha256","runContractSha256"]
        let lists=["expected","executed","skipped","failed"].flatMap { state in ["CaseIds","TestIds","TransportIds"].map { state + $0 } }
        let required=common + (external ? ["runContract"] : ["runId","toolchain","platform","status","runKind","implementation","runContractId"] + lists)
        guard check.closed(value,required:required,optional:["candidate"],at:"") else { try check.finish(); return }
        check.candidate(in:value,at:"")
        let nonempty: Phase0JSON = .obj(["type":.string("string"),"minLength":.number(1)])
        let digest: Phase0JSON = .obj(["type":.string("string"),"pattern":.string("^[0-9a-f]{64}$")])
        for key in common where value.has(key) {
            if key.hasSuffix("Sha256") { check.check(value[key],digest,"/" + key) }
            else if key == "sourceCommit" { check.check(value[key],.obj(["type":.string("string"),"pattern":.string("^[0-9a-f]{40}$")]),"/" + key) }
            else { check.check(value[key],nonempty,"/" + key) }
        }
        let listSchema: Phase0JSON = .obj(["type":.string("array"),"items":nonempty,"uniqueItems":.bool(true)])
        if external {
            let d=value["runContract"], p="/runContract"
            let technical=d.has("vectorGroup") || d.has("vectorsSha256")
            let keys=["id","runKind","implementation","caseIds","nativeTestIds","transportCaseIds","primaryPopulation"] + (technical ? ["vectorGroup","vectorsSha256"] : [])
            if check.closed(d,required:keys,at:p) {
                for key in ["id","runKind","implementation"] where d.has(key) { check.check(d[key],nonempty,p + "/" + key) }
                for key in ["caseIds","nativeTestIds","transportCaseIds"] where d.has(key) { check.check(d[key],listSchema,p + "/" + key) }
                if d.has("primaryPopulation"), !["caseIds","nativeTestIds"].contains(d["primaryPopulation"].text) { check.add("schema",p + "/primaryPopulation") }
                if technical {
                    if d.has("vectorGroup"), !["jcs","pointers","binding"].contains(d["vectorGroup"].text) { check.add("schema",p + "/vectorGroup") }
                    if d.has("vectorsSha256") { check.check(d["vectorsSha256"],digest,p + "/vectorsSha256") }
                }
            }
        } else {
            for key in ["runId","toolchain","platform","runKind","implementation","runContractId"] where value.has(key) { check.check(value[key],nonempty,"/" + key) }
            if value.has("status"), !["passed","failed","skipped"].contains(value["status"].text) { check.add("schema","/status") }
            for key in lists where value.has(key) { check.check(value[key],listSchema,"/" + key) }
        }
        try check.finish()
    }
}
