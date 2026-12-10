import Foundation
import Testing
import EvidenceKit

enum Phase0FixtureRunner {
    static func resource(_ name: String) throws -> Phase0JSON {
        let url=try #require(Bundle.module.url(forResource:name,withExtension:"json",subdirectory:"Phase0Fixtures"))
        return try Phase0JCS.parse(Data(contentsOf:url))
    }
    static func hex(_ string: String) throws -> Data {
        #expect(string.count % 2 == 0)
        let chars=Array(string); var result=Data()
        for i in stride(from:0,to:chars.count,by:2) { result.append(try #require(UInt8(String(chars[i...i+1]),radix:16))) }
        return result
    }
    static func call(_ api: String, _ value: Phase0JSON, _ binding: Phase0JSON, bytes: Data? = nil) throws -> Phase0JSON {
        let data=try bytes ?? Phase0JCS.canonical(value)
        let external=try binding == .null ? nil : Phase0JCS.canonical(binding)
        if api == "validate_phase0_evidence" {
            return try Phase0Evidence.validate(record:Phase0JCS.canonical(value["record"]),expected:.init(value:value["expectedBinding"]))
        }
        if api == "restore_phase0_snapshot" {
            let snapshot=try Phase0Store.restore(data:data,binding:.init(data:external))
            #expect(try Phase0JCS.canonical(snapshot.value) == Phase0JCS.canonical(value))
            let b=try Phase0JCS.parse(try #require(external))
            let projected=Phase0JSON.obj(["candidate":b["candidate"],"contractSha256":b["contractSha256"],"inputSha256":b["inputSha256"]])
            let report=try Phase0Evaluator.evaluate(data:Phase0JCS.canonical(snapshot.request.value),binding:.init(value:projected))
            #expect(report == snapshot.report)
            return report.value
        }
        return try Phase0Evaluator.evaluate(data:data,binding:.init(data:external)).value
    }
    static func compare(_ actual: Phase0JSON, expected: Phase0JSON, request: Phase0JSON, binding: Phase0JSON) {
        let fields=["facts","decisions","claims","witnesses","integrity","deferred","unsupportedClaims","curriculumSourceStatus"]
        for key in fields { #expect(actual[key] == expected[key], "Vollberichtfeld: \(key)") }
        #expect(actual.members.count == 13)
        #expect(actual["namespace"] == .string(Phase0Contract.namespace))
        #expect(actual["schemaVersion"] == .string(Phase0Contract.version))
        #expect(actual["candidate"] == request["candidate"])
        #expect(actual["inputSha256"] == binding["inputSha256"])
        #expect(actual["contractSha256"] == binding["contractSha256"])
    }
    static func base(_ id: String) throws {
        let cases=try resource("cases"), manifest=try resource("manifest")
        let item=try #require(cases["cases"].elements.first { $0["id"].text == id })
        let invocation=manifest["invocations"][id], expected=item["expected"]
        let api=invocation["api"].text
        do {
            let result=try call(api,item["input"],invocation["binding"])
            if expected["error"] != .null { Issue.record("Erwarteter Integritätsfehler fehlt: \(id)"); return }
            if api == "validate_phase0_evidence" { #expect(result == expected); return }
            if id == "P0-D08" {
                // Historisches Soll bleibt vorhanden, wird NICHT als Fachoracle angenommen.
                #expect(manifest["policyPrecedence"]["historicalExpectedStatus"].text == "PRESERVED_NOT_ADOPTED_PRODUCT_ORACLE")
                try policyCopy(result:result,request:item["input"],binding:invocation["binding"])
                return
            }
            let request=api == "restore_phase0_snapshot" ? item["input"]["request"] : item["input"]
            compare(result,expected:expected,request:request,binding:invocation["binding"])
        } catch let error as Phase0Failure {
            #expect(expected["error"] != .null,"Unerwarteter Fehler: \(id) \(error)")
            #expect(error.value == expected["error"])
        }
    }
    static func technical(_ group: String, _ id: String) throws {
        let vectors=try resource("technical-vectors")
        let item=try #require(vectors[group].elements.first { $0["id"].text == id })
        let expected=item["expected"]
        do {
            switch group {
            case "jcs":
                let value: Phase0JSON
                if item["inputKind"].text == "binary64Bits" {
                    let bits=try #require(UInt64(item["inputHex"].text,radix:16))
                    value = .number(Double(bitPattern:bits))
                } else { value=try Phase0JCS.parse(hex(item["inputHex"].text)) }
                let result=try Phase0JCS.canonical(value)
                #expect(expected["error"] == .null)
                #expect(result == (try hex(expected["canonicalHex"].text)))
                #expect(try Phase0JCS.hash(value) == Phase0SHA256.hex(result))
            case "pointers":
                let value=try Phase0Pointer.resolve(item["pointer"].text,in:item["document"])
                #expect(expected["error"] == .null); #expect(value == expected["value"])
            default:
                let bytes=try item.has("dataHex") ? hex(item["dataHex"].text) : nil
                let result=try call(item["api"].text,item["data"],item["binding"],bytes:bytes)
                #expect(expected["error"] == .null)
                let cases=try resource("cases")
                let oracle=try Phase0Pointer.resolve(expected["fullExpectedRef"].text.components(separatedBy:"#").last!,in:cases)
                let request=item["api"].text == "restore_phase0_snapshot" ? item["data"]["request"] : item["data"]
                compare(result,expected:oracle,request:request,binding:item["binding"])
            }
        } catch let error as Phase0Failure {
            if group == "binding" { #expect(error.value == expected["error"]) }
            else { #expect(error.code == expected["error"].text); #expect(error.stage == 1); #expect(error.pointer.isEmpty) }
        }
    }
    static func policyCopy(result: Phase0JSON, request: Phase0JSON, binding: Phase0JSON) throws {
        #expect(result["facts"]["support.ten.before"].text == "falsch")
        #expect(result["decisions"]["attempt.ten"].text == "must_claim")
        #expect(result["decisions"]["attempt.ten.guided"].text == "must_not_claim")
        #expect(result["deferred"].elements.isEmpty)
        #expect(result["inputSha256"] == binding["inputSha256"])
        #expect(result["candidate"] == request["candidate"])
    }
    static func deferred(_ boundary: String) throws {
        let manifest=try resource("manifest")
        let id=manifest["deferredCaseMap"][boundary].text
        if boundary != "P1-COVERAGE-MULTISOURCE" { try base(id); return }
        // Prospektive Enthaltung: behauptete Ableitung mit abweichender Decke ist
        // gerade keine nachgewiesene redundante Kopie. Original-D08 bleibt bytegleich.
        let cases=try resource("cases")
        var request=try #require(cases["cases"].elements.first { $0["id"].text == id })["input"]
        var sources=request["surfaceEvidence"].elements
        sources[1]["throughSeq"] = .number(3)
        request["surfaceEvidence"] = .array(sources)
        var binding=manifest["invocations"][id]["binding"]
        binding["inputSha256"] = .string(try Phase0JCS.hash(request))
        let result=try Phase0Evaluator.evaluate(data:Phase0JCS.canonical(request),binding:.init(value:binding)).value
        #expect(result["deferred"].elements.contains(.string(boundary)))
        #expect(result["decisions"]["attempt.ten"].text == "undecidable")
        #expect(result["decisions"]["attempt.ten.guided"].text == "undecidable")
        #expect(result["decisions"]["attempt.path.displayed"].text == "must_claim")
    }
}

struct Phase0SupplementTests {
    @Test func sha256StandardBytes() {
        #expect(Phase0SHA256.hex(Data()) == "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855")
        #expect(Phase0SHA256.hex(Data("abc".utf8)) == "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad")
    }
    @Test func noUnicodeNormalisationOfObjectKeys() throws {
        let value=try Phase0JCS.parse(Data(#"{"é":1,"e\u0301":2}"#.utf8))
        #expect(value.members.count == 2)
        #expect(try Phase0Pointer.resolve("/é",in:value) == .number(1))
        #expect(try Phase0Pointer.resolve("/e\u{0301}",in:value) == .number(2))
    }
    @Test func syntaxPrecedesDuplicateAndUnicode() throws {
        for text in [#"{"a":1,"a":2,}"#,#"["\ud800",]"#] {
            #expect(throws:Phase0Failure(1,"jcs_syntax")) { try Phase0JCS.parse(Data(text.utf8)) }
        }
    }
    @Test func invalidSurrogateNeverAliasesReplacementCharacter() throws {
        for text in [#"{"\ud800":1,"�":2}"#,#"{"\ud800\u0061":1,"�a":2}"#] {
            #expect(throws:Phase0Failure(1,"jcs_unicode")) { try Phase0JCS.parse(Data(text.utf8)) }
        }
        #expect(throws:Phase0Failure(1,"jcs_duplicate_key")) {
            try Phase0JCS.parse(Data(#"{"\ud800a":1,"\ud800\u0061":2}"#.utf8))
        }
    }
    @Test func normativeResourceRawBindings() throws {
        let names=["cases":"eee21ffe8750d1ed320141fcdb890e0bb720f03e203813ce55d7c7480c72e72f","manifest":"75cfb9295c9122ab329f15081be3c1cdad699370f3852459dc5f24753b871101","technical-vectors":"12b000e19e78ec0a49a243cf7479d30bd44133e7a78c6e889a67fbda91751c39"]
        for (name,digest) in names {
            let url=try #require(Bundle.module.url(forResource:name,withExtension:"json",subdirectory:"Phase0Fixtures"))
            #expect(Phase0SHA256.hex(try Data(contentsOf:url)) == digest)
        }
        let url=try #require(Bundle.module.url(forResource:"minimalmanifest",withExtension:"md",subdirectory:"Phase0Fixtures"))
        let text=try String(contentsOf:url,encoding:.utf8)
        #expect(try Phase0JCS.hash(.string(text)) == Phase0Contract.contractSha256)
    }
}
