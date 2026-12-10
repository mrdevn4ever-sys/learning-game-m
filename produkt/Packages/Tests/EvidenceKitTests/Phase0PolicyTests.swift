import EvidenceKit
import Foundation
import Testing

/// Prospektive ADR0007-Policyregression. Das historische P0-D08-Soll wird
/// weder überschrieben noch als Fach-PASS gewertet; diese eigene Erwartung
/// bindet die bereits geltende Policy und vollständige Einzelrootkontrolle.
struct Phase0PolicyTests {
    private func fixture() throws -> (Phase0JSON,Phase0JSON) {
        let corpus=try Phase0FixtureRunner.resource("cases"), manifest=try Phase0FixtureRunner.resource("manifest")
        let request=try #require(corpus["cases"].elements.first { $0["id"].text == "P0-D08" })["input"]
        return (request,manifest["invocations"]["P0-D08"]["binding"])
    }
    private func evaluate(_ request:Phase0JSON,_ original:Phase0JSON) throws -> Phase0JSON {
        var binding=original
        binding["inputSha256"] = .string(try Phase0JCS.hash(request))
        return try Phase0Evaluator.evaluate(data:Phase0JCS.canonical(request),binding:.init(value:binding)).value
    }
    @Test func ADR0007RedundantCopyPreservesCompleteRoot() throws {
        let (request,binding)=try fixture()
        let actual=try evaluate(request,binding)
        let facts:[String:String]=[
            "observation.valid":"wahr","attempt.submitted":"wahr","observation.complete":"wahr",
            "proof.result.valid":"wahr","proof.ten.valid":"wahr","proof.path.valid":"wahr","proof.history.valid":"wahr",
            "answer.value.15":"wahr","answer.deviation":"falsch","answer.activity":"wahr",
            "board.ten.child":"wahr","board.ten.app":"falsch","board.path.child":"wahr","history.ten.child":"wahr",
            "support.ten.before":"falsch","support.general":"falsch","support.ten.received":"falsch"]
        #expect(actual["facts"] == .obj(facts.mapValues(Phase0JSON.string)))
        let decisions=Dictionary(uniqueKeysWithValues:Phase0Contract.claimIds.map { ($0,Phase0JSON.string(["attempt.result.deviation","attempt.ten.guided"].contains($0) ? "must_not_claim":"must_claim")) })
        #expect(actual["decisions"] == .obj(decisions))
        #expect(actual["claims"].elements.map { $0["claimId"].text } == ["attempt.result.correct","attempt.ten","attempt.path.displayed","history.ten.displayed"])
        #expect(actual["deferred"] == .array([]))
        #expect(actual["unsupportedClaims"] == .array([]))
        #expect(actual["inputSha256"] == binding["inputSha256"])
        var root=request
        root["surfaceEvidence"] = .array([request["surfaceEvidence"].elements[0]])
        let rootReport=try evaluate(root,binding)
        // Jedes Fachfeld inklusive Wortlauten, Guards und Witnesses muss zur
        // allein vollständigen Root passen; nur der Requestdigest ist anders.
        for member in actual.members where member.key != "inputSha256" { #expect(member.value == rootReport[member.key]) }
        #expect(rootReport["inputSha256"] != actual["inputSha256"])
    }
    @Test func ADR0007NeverUnionsIncompleteRoots() throws {
        let (original,binding)=try fixture()
        var request=original, first=original["surfaceEvidence"].elements[0], second=original["surfaceEvidence"].elements[0]
        first["channels"] = .strings(Array(Phase0Contract.channels.prefix(4)))
        second["sourceId"] = .string("independent-second-half")
        second["channels"] = .strings(Array(Phase0Contract.channels.suffix(4)))
        request["surfaceEvidence"] = .array([first,second])
        let report=try evaluate(request,binding)
        #expect(report["facts"]["support.ten.before"].text == "unbekannt")
        #expect(report["decisions"]["attempt.ten"].text == "undecidable")
        #expect(report["deferred"] == .strings(["P1-COVERAGE-PARTITIONS"]))
        #expect(report["decisions"]["attempt.path.displayed"].text == "must_claim")
    }
    @Test func ADR0007UnprovenAliasAbstains() throws {
        try Phase0FixtureRunner.deferred("P1-COVERAGE-MULTISOURCE")
    }
}
