import EvidenceKit
import Foundation
import SwiftData
import Security
import Testing
@testable import Chnobel

private final class Phase0TestBundleMarker {}

@MainActor
final class MemoryPhase0Checkpoint:Phase0CheckpointStorage {
    var data:Data?
    var failPublish=false
    func read() throws -> Data? { data }
    private(set) var publications = 0
    func reserve(_ marker: Phase0OpeningReservation, replacing: Data?) throws {
        guard data == replacing, !failPublish else { throw Phase0ArchiveError.checkpointUnavailable }
        data = marker.data
    }
    func publish(_ data:Data) throws {
        publications += 1
        if failPublish { throw Phase0ArchiveError.checkpointUnavailable }
        self.data=data
    }
}

@MainActor
struct Phase0StoreTests {
    private func fixture(_ name:String) throws -> Phase0JSON {
        let url=try #require(Bundle(for:Phase0TestBundleMarker.self).url(forResource:name,withExtension:"json"))
        return try Phase0JCS.parse(Data(contentsOf:url))
    }
    private func roundtrip(_ id:String) throws {
        let cases=try fixture("cases"), manifest=try fixture("manifest")
        let item=try #require(cases["cases"].elements.first { $0["id"].text == id })
        let binding=manifest["invocations"][id]["binding"]
        let root=FileManager.default.temporaryDirectory.appendingPathComponent("chnobel-phase0-" + UUID().uuidString,isDirectory:true)
        defer { try? FileManager.default.removeItem(at:root) }
        let url=root.appendingPathComponent("notebook.store"), vault=MemoryPhase0Checkpoint()
        let raw=try Phase0JCS.canonical(item["input"])
        do {
            let store=try Phase0ArchiveStore(url:url,candidate:binding["candidate"],checkpoints:vault)
            store.context.insert(Phase0Archive(id:"frozen-transport",revision:1,payload:raw))
            try store.context.save()
        }
        let reopened=try Phase0ArchiveStore(url:url,candidate:binding["candidate"],checkpoints:vault)
        let row=try #require(reopened.context.fetch(FetchDescriptor<Phase0Archive>()).only)
        #expect(row.payload == raw)
        do {
            let restored=try Phase0Store.restore(data:row.payload,binding:.init(value:binding))
            #expect(item["expected"]["error"] == .null)
            #expect(restored.value == item["input"])
            #expect(restored.draft == item["input"]["draft"].text)
            for field in ["facts","decisions","claims","witnesses","integrity","deferred","unsupportedClaims","curriculumSourceStatus"] {
                #expect(restored.report.value[field] == item["expected"][field])
            }
            #expect(restored.report.value["inputSha256"] == binding["inputSha256"])
            #expect(restored.report.value["candidate"] == binding["candidate"])
            let projected=Phase0JSON.obj(["candidate":binding["candidate"],"contractSha256":binding["contractSha256"],"inputSha256":binding["inputSha256"]])
            let replay=try Phase0Evaluator.evaluate(data:Phase0JCS.canonical(restored.request.value),binding:.init(value:projected))
            #expect(replay == restored.report)
            let first=try #require(restored.request.value["events"].elements.first { $0["type"].text == "attempt.opened" })
            try vault.publish(Phase0JCS.canonical(.obj(["archiveId":.string("frozen-transport"),"revision":.number(1),"streamId":first["streamId"],"profileId":first["payload"]["profileId"],"binding":binding])))
            #expect(try reopened.load()?.snapshot == restored)
        } catch let error as Phase0Failure {
            #expect(error.value == item["expected"]["error"])
            #expect(item["expected"]["error"] != .null)
        }
    }
    @Test func phase0_restore_P0_R01() throws { try roundtrip("P0-R01") }
    @Test func phase0_restore_P0_R02() throws { try roundtrip("P0-R02") }
    @Test func phase0_restore_P0_R03() throws { try roundtrip("P0-R03") }
    @Test func phase0_restore_P0_R04() throws { try roundtrip("P0-R04") }
    @Test func phase0_restore_P0_R05() throws { try roundtrip("P0-R05") }
    @Test func phase0_restore_P0_B08() throws { try roundtrip("P0-B08") }
    @Test func phase0_restore_P0_B09() throws { try roundtrip("P0-B09") }
    @Test func phase0_restore_P0_B10() throws { try roundtrip("P0-B10") }
    @Test func phase0_restore_P0_B11() throws { try roundtrip("P0-B11") }
    @Test func phase0_restore_P0_B12() throws { try roundtrip("P0-B12") }
    @Test func phase0_restore_P0_B13() throws { try roundtrip("P0-B13") }
    @Test func phase0_restore_P0_B14() throws { try roundtrip("P0-B14") }
    @Test func phase0_restore_P0_B15() throws { try roundtrip("P0-B15") }
    @Test func phase0_restore_P0_B16() throws { try roundtrip("P0-B16") }
    @Test func phase0_restore_P0_B17() throws { try roundtrip("P0-B17") }

    @Test func platformCheckpointWritesAndReadsOwnTestValue() throws {
        let account = "probe." + UUID().uuidString
        let vault = Phase0KeychainCheckpoint(account: account)
        #expect(try vault.read() == nil)
        defer {
            let item: [String: Any] = [kSecClass as String: kSecClassGenericPassword,
                                      kSecAttrService as String: "ch.chnobel.phase0.checkpoint",
                                      kSecAttrAccount as String: account]
            SecItemDelete(item as CFDictionary)
        }
        for value in ["first", "second"] {
            let data = Data(value.utf8)
            try vault.publish(data)
            #expect(try vault.read() == data)
        }
    }

    @Test func protectedAnchorSurvivesFolderChangeAndRejectsOtherProfile() throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: root) }
        let old = root.appendingPathComponent("old/phase0.store")
        let moved = root.appendingPathComponent("new/phase0.store")
        let candidate = Phase0Session.candidate
        let legacy = MemoryPhase0Checkpoint()
        let current = MemoryPhase0Checkpoint()
        var key: String?
        do {
            let initial = try Phase0ArchiveStore(url: old, candidate: candidate, checkpoints: legacy)
            let session = try Phase0Session(store: initial)
            session.digit(8)
            #expect(session.draft == "8")
        }
        do {
            let migrated = try Phase0ArchiveStore.open(url: old, candidate: candidate, profile: "original") { name in
                if name == old.path { return legacy }
                key = name
                return current
            }
            #expect(try migrated.load()?.snapshot.draft == "8")
            #expect(current.data == legacy.data)
        }
        let stable = try #require(key)
        try FileManager.default.moveItem(at: old.deletingLastPathComponent(), to: moved.deletingLastPathComponent())
        let reopened = try Phase0ArchiveStore.open(url: moved, candidate: candidate, profile: "original") { name in
            name == stable ? current : MemoryPhase0Checkpoint()
        }
        #expect(try reopened.load()?.snapshot.draft == "8")
        let foreign = try Phase0ArchiveStore.open(url: moved, candidate: candidate, profile: "hase") { name in
            name == stable ? current : MemoryPhase0Checkpoint()
        }
        #expect(throws: Phase0ArchiveError.self) { try foreign.load() }
    }

    @Test func missingOrCorruptAnchorNeverCreatesAnEmptyPage() throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: root) }
        let url = root.appendingPathComponent("phase0.store")
        let vault = MemoryPhase0Checkpoint()
        let candidate = Phase0Session.candidate
        let old = try Phase0ArchiveStore(url: url, candidate: candidate, checkpoints: vault)
        _ = try Phase0Session(store: old)
        let marker = root.appendingPathComponent("checkpoint-id")
        #expect(throws: Phase0ArchiveError.self) {
            try Phase0ArchiveStore.open(url: url, candidate: candidate, profile: "original") { _ in MemoryPhase0Checkpoint() }
        }
        #expect(!FileManager.default.fileExists(atPath: marker.path))
        try Data("invalid".utf8).write(to: marker)
        #expect(throws: Phase0ArchiveError.self) {
            try Phase0ArchiveStore.open(url: url, candidate: candidate, profile: "original") { _ in vault }
        }
        #expect(try Data(contentsOf: marker) == Data("invalid".utf8))
    }

    @Test func checkpointFailurePreservesPriorPageAndBlocksContinuation() throws {
        let root=FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString,isDirectory:true)
        defer { try? FileManager.default.removeItem(at:root) }
        let url=root.appendingPathComponent("store"), vault=MemoryPhase0Checkpoint()
        let store=try Phase0ArchiveStore(url:url,candidate:Phase0Session.candidate,checkpoints:vault)
        let session=try Phase0Session(store:store)
        session.digit(1)
        let prior=session.snapshot
        vault.failPublish=true
        session.digit(5)
        #expect(session.snapshot == prior); #expect(session.errorText != nil)
        #expect(session.requiresNewContext && !session.canEdit)
        vault.failPublish=false
        session.digit(6)
        session.submit()
        #expect(session.draft == "1")
        #expect(session.snapshot == prior)
        #expect(try store.load()?.uncertainNewerCommit == true)
        let restored=try Phase0Session(store:Phase0ArchiveStore(url:url,candidate:Phase0Session.candidate,checkpoints:vault))
        #expect(restored.draft == "1")
        #expect(restored.requiresNewContext)
        restored.newAttempt()
        #expect(!restored.requiresNewContext)
        #expect(restored.events.contains { $0["type"].text == "condition.observed" && $0["payload"]["kind"].text == "interruption" })

        // Auch ohne erneutes Laden muss ein fehlgeschlagener Neustart gesperrt bleiben.
        let confirmed=restored.snapshot
        let stream=try #require(restored.events.first?["streamId"])
        vault.failPublish=true
        restored.digit(3)
        restored.newAttempt()
        #expect(restored.snapshot == confirmed && !restored.canEdit)
        vault.failPublish=false
        restored.newAttempt()
        #expect(restored.canEdit && restored.draft.isEmpty)
        #expect(restored.events.first?["streamId"] != stream)
        #expect(restored.events.contains { $0["type"].text == "condition.observed" && $0["payload"]["kind"].text == "interruption" })
    }
    @Test func snapshotWithoutProtectedCheckpointNeverBecomesEmptyNotebook() throws {
        let root=FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString,isDirectory:true)
        defer { try? FileManager.default.removeItem(at:root) }
        let vault=MemoryPhase0Checkpoint()
        let store=try Phase0ArchiveStore(url:root.appendingPathComponent("store"),candidate:Phase0Session.candidate,checkpoints:vault)
        _ = try Phase0Session(store:store)
        vault.data=nil
        #expect(throws:Phase0ArchiveError.self) { try store.load() }
    }
    @Test func failureBeforeCommitRollsBackDraftAndDatabase() throws {
        let root=FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString,isDirectory:true)
        defer { try? FileManager.default.removeItem(at:root) }
        let vault=MemoryPhase0Checkpoint()
        var fail=false
        let store=try Phase0ArchiveStore(url:root.appendingPathComponent("store"),candidate:Phase0Session.candidate,checkpoints:vault,beforeSave: {
            if fail { throw Phase0ArchiveError.checkpointUnavailable }
        })
        let session=try Phase0Session(store:store)
        let before=try store.context.fetch(FetchDescriptor<Phase0Archive>()).count
        let checkpoint=vault.data
        fail=true; session.digit(1)
        #expect(session.draft.isEmpty); #expect(session.errorText != nil)
        #expect(vault.data == checkpoint)
        #expect(try store.context.fetch(FetchDescriptor<Phase0Archive>()).count == before)
        #expect(try store.load()?.uncertainNewerCommit == false)
        #expect(session.canEdit && !session.requiresNewContext)
        fail=false
        session.digit(2)
        #expect(session.draft == "2")
        #expect(session.errorText == nil)
    }
    @Test func changedDraftCannotBorrowTheOldRequestBinding() throws {
        let root=FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString,isDirectory:true)
        defer { try? FileManager.default.removeItem(at:root) }
        let vault=MemoryPhase0Checkpoint()
        let store=try Phase0ArchiveStore(url:root.appendingPathComponent("store"),candidate:Phase0Session.candidate,checkpoints:vault)
        _ = try Phase0Session(store:store)
        let row=try #require(store.context.fetch(FetchDescriptor<Phase0Archive>()).only)
        var changed=try Phase0JCS.parse(row.payload)
        changed["draft"] = .string("17")
        row.payload=try Phase0JCS.canonical(changed); try store.context.save()
        #expect(throws:Phase0Failure(3,"transport_binding","binding","/transportSha256")) { try store.load() }
    }

    @Test func reservierungVorErsterZeile() throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        defer { try? FileManager.default.removeItem(at: root) }
        let vault = MemoryPhase0Checkpoint()
        let url = root.appendingPathComponent("store")
        let store = try Phase0ArchiveStore(url: url, candidate: Phase0Session.candidate, checkpoints: vault)
        vault.failPublish = true
        #expect(throws: Phase0ArchiveError.self) { try Phase0Session(store: store) }
        #expect(try store.context.fetch(FetchDescriptor<Phase0Archive>()).isEmpty)
        #expect(vault.data == nil)
        vault.failPublish = false
        let session=try Phase0Session(store:store)
        #expect(session.draft.isEmpty && session.canEdit)
        #expect(try store.load()?.revision == 1)
        let before = vault.data
        // Auch ein syntaktisch lesbares, fremdes Objekt darf nie ersetzt werden.
        vault.data = Data("{}".utf8)
        session.digit(3)
        #expect(session.draft.isEmpty && session.errorText != nil)
        #expect(vault.data == Data("{}".utf8))
        #expect(try store.context.fetch(FetchDescriptor<Phase0Archive>()).count == 1)
        vault.data = before
        session.digit(1)
        #expect(session.draft == "1" && session.errorText == nil)
        let second = vault.data
        vault.data = before
        session.digit(2)
        #expect(session.draft == "1" && session.errorText != nil)
        #expect(vault.data == before)
        vault.data = second
        #expect(try store.load()?.snapshot.draft == "1")
    }

    @Test func unterbruchNachErstemCommit() throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        defer { try? FileManager.default.removeItem(at: root) }
        // Nach dem ersten SwiftData-Commit darf ausschliesslich der zuvor
        // im Schlüsselbund gebundene leere Start wieder aufgenommen werden.
        let other = root.appendingPathComponent("first-start")
        let first = MemoryPhase0Checkpoint()
        let candidate = Phase0Session.candidate
        do {
            let initial = try Phase0ArchiveStore(url: other, candidate: candidate, checkpoints: first) {
                first.failPublish = true
            }
            #expect(throws: Phase0ArchiveError.self) { try Phase0Session(store: initial) }
            #expect(try initial.context.fetch(FetchDescriptor<Phase0Archive>()).count == 1)
        }
        let pending = try #require(first.data)
        let expected = try Phase0JCS.parse(pending)
        #expect(expected.members.count == 1 && expected["firstOpeningV1"].text.count == 64)
        #expect(first.publications == 1)
        let again = try Phase0ArchiveStore(url: other, candidate: candidate, checkpoints: first)
        #expect(throws: Phase0ArchiveError.self) { try again.load() }
        #expect(first.data == pending)
        first.failPublish = false
        let resumed = try Phase0Session(store: again)
        #expect(resumed.events.count == 1 && resumed.draft.isEmpty && resumed.canEdit)
        let confirmed = try #require(first.data)
        let anchor = try Phase0JCS.parse(confirmed)
        #expect(anchor["firstOpeningV1"] == .null)
        #expect(resumed.events.first?["streamId"] == anchor["streamId"])
        let row = try #require(again.context.fetch(FetchDescriptor<Phase0Archive>()).only)
        let expectedMarker = try Phase0OpeningReservation(id: row.id, payload: row.payload, candidate: candidate)
        #expect(pending == expectedMarker.data && first.publications == 3)
        #expect(try again.load()?.revision == 1)
        resumed.digit(8)
        let finalAnchor = first.data
        first.data = pending
        #expect(throws: Phase0ArchiveError.self) { try again.load() }
        #expect(first.data == pending)
        first.data = finalAnchor
        #expect(try again.load()?.snapshot.draft == "8")
    }

    @Test func auswahlUndHinweisBleibenBeimSchreiben() throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        defer { try? FileManager.default.removeItem(at: root) }
        let vault = MemoryPhase0Checkpoint()
        var fail = false
        let store = try Phase0ArchiveStore(url: root.appendingPathComponent("store"), candidate: Phase0Session.candidate,
                                           checkpoints: vault, beforeSave: {
            if fail { throw Phase0ArchiveError.checkpointUnavailable }
        })
        let session = try Phase0Session(store: store)
        session.help()
        let hint = try #require(session.visibleHelp)
        let request = session.request
        let left = try #require(session.material.first { $0["zone"].text == "left" })
        let right = session.material.filter { $0["zone"].text == "right" }
        let first = try #require(right.first?["itemId"].text)
        let second = try #require(right.dropFirst().first?["itemId"].text)
        session.select(left["itemId"].text)
        session.select(first)
        #expect(session.selected == Set([first]))
        session.select(second)
        #expect(session.selected == Set([first, second]))
        session.select(first)
        session.select("unbekannt")
        #expect(session.selected == Set([second]))
        let before=try store.context.fetch(FetchDescriptor<Phase0Archive>()).count
        let checkpoint=vault.data
        fail=true; session.digit(1)
        #expect(session.draft.isEmpty); #expect(session.errorText != nil)
        #expect(session.selected == Set([second]) && session.visibleHelp == hint)
        #expect(vault.data == checkpoint)
        #expect(try store.context.fetch(FetchDescriptor<Phase0Archive>()).count == before)
        #expect(try store.load()?.uncertainNewerCommit == false)
        #expect(session.canEdit && !session.requiresNewContext)
        fail=false
        session.digit(2)
        #expect(session.draft == "2")
        #expect(session.errorText == nil)
        #expect(session.selected == Set([second]) && session.visibleHelp == hint)
        session.clear()
        #expect(session.draft.isEmpty)
        #expect(session.selected == Set([second]) && session.visibleHelp == hint)
        #expect(session.request == request)
        #expect(session.events.filter { $0["type"].text == "support.presented" }.count == 1)
        session.place("left")
        #expect(session.positions[second] == "left")
        #expect(session.positions[first] == "right")
        #expect(session.selected.isEmpty && session.visibleHelp == nil)
    }

    @Test func keineUebernahmeFremderReservierung() throws {
        let root=FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString,isDirectory:true)
        defer { try? FileManager.default.removeItem(at:root) }
        let vault=MemoryPhase0Checkpoint()
        var fail=false
        let store=try Phase0ArchiveStore(url:root.appendingPathComponent("store"),candidate:Phase0Session.candidate,checkpoints:vault,beforeSave: {
            if fail { throw Phase0ArchiveError.checkpointUnavailable }
        })
        fail = true
        #expect(throws: Phase0ArchiveError.self) { try Phase0Session(store: store) }
        let reservation = try #require(vault.data)
        let start = try Phase0JCS.parse(reservation)
        #expect(start.members.count == 1 && start["firstOpeningV1"].text.count == 64)
        #expect(vault.publications == 0)
        #expect(try store.context.fetch(FetchDescriptor<Phase0Archive>()).isEmpty)
        let empty = try store.load()
        #expect(empty == nil)
        fail = false
        let session=try Phase0Session(store:store)
        let confirmed = vault.data
        // Die alte Reservierung passt nicht zur tatsächlich geschriebenen Zeile.
        vault.data = reservation
        #expect(throws: Phase0ArchiveError.self) { try store.load() }
        #expect(vault.data == reservation)
        vault.data = confirmed
        session.digit(1)
        #expect(session.draft == "1")
        vault.data = nil
        #expect(throws: Phase0ArchiveError.self) { try store.save(request: Phase0Session.newRequest(), draft: "") }
        #expect(vault.data == nil)
        #expect(try store.context.fetch(FetchDescriptor<Phase0Archive>()).count == 2)
    }
}
private extension Array {
    var only:Element? { count == 1 ? first:nil }
}
