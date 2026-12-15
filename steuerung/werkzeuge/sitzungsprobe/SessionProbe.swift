import EvidenceKit
import Foundation

// Memory-only adapter. Keep validation and replay in the original EvidenceKit.
enum Phase0ArchiveError: Error { case unconfirmedCommit, keychainWrite(Int32) }
@MainActor final class Phase0ArchiveStore {
  struct Loaded {
    let snapshot: Phase0Snapshot
    let uncertainNewerCommit: Bool
  }
  var entry: (Data, Phase0JSON)?
  var reject = false
  var rejectAfterCommit = false
  var rejectKeychain = false
  var uncertain = false
  func load() throws -> Loaded? {
    guard let (bytes, binding) = entry else { return nil }
    let snapshot = try Phase0Store.restore(data: bytes, binding: .init(value: binding))
    return Loaded(snapshot: snapshot, uncertainNewerCommit: uncertain)
  }
  func save(request: Phase0JSON, draft: String) throws -> Phase0Snapshot {
    if reject { throw CocoaError(.fileWriteUnknown) }
    let snapshot = Phase0JSON.obj([
      "localFormat": .string("p0-3"), "request": request, "draft": .string(draft),
      "commitState": .string("committed"),
    ])
    let binding = Phase0JSON.obj([
      "candidate": Phase0Session.candidate,
      "contractSha256": .string(Phase0Contract.contractSha256),
      "inputSha256": .string(try Phase0JCS.hash(request)),
      "transportSha256": .string(try Phase0JCS.hash(snapshot)),
    ])
    let bytes = try Phase0JCS.canonical(snapshot)
    let valid = try Phase0Store.restore(data: bytes, binding: .init(value: binding))
    if rejectKeychain { throw Phase0ArchiveError.keychainWrite(-1) }
    if rejectAfterCommit {
      uncertain = true
      throw Phase0ArchiveError.unconfirmedCommit
    }
    uncertain = false
    entry = (bytes, binding)
    return valid
  }
}

@main struct SessionProbe {
  @MainActor static func main() throws {
    let store = Phase0ArchiveStore()
    var s = try Phase0Session(store: store)
    func check(_ ok: Bool, _ name: String) throws {
      print(ok ? "PASS" : "FAIL", name)
      if !ok { exit(1) }
    }
    func left() -> Int { s.positions.values.filter { $0 == "left" }.count }
    try check(left() == 8 && s.positions.count == 15 && s.events.count == 1, "opening")
    let right = s.material.filter { $0["zone"].text == "right" }.prefix(2)
    for item in right { s.select(item["itemId"].text) }
    s.place("left")
    try check(left() == 10 && s.activeMoves.count == 1 && s.errorText == nil, "child-move")
    s.undo()
    try check(left() == 8 && s.activeMoves.isEmpty && s.errorText == nil, "undo")
    s.digit(1)
    store.reject = true
    s.digit(6)
    try check(s.errorText != nil && s.draft == "1", "rejected-write")
    store.reject = false
    try check(s.canEdit, "retry-after-rollback")
    s = try Phase0Session(store: store)
    try check(s.draft == "1" && left() == 8 && s.canEdit, "replay")
    s.digit(6)
    s.submit()
    try check(
      s.errorText == nil && s.draft.isEmpty && s.events.last?["type"].text == "answer.committed",
      "first-answer")
    s.digit(1)
    s.digit(5)
    s.submit()
    try check(
      s.errorText == nil && s.events.suffix(3).first?["type"].text == "response.retracted",
      "replace-answer")
    s.finish()
    let count = s.events.count
    s.digit(9)
    s.demo()
    s.help()
    try check(!s.canEdit && s.events.count == count && s.draft.isEmpty, "closed-immutable")
    s = try Phase0Session(store: store)
    try check(s.closed && s.events.count == count, "closed-replay")
    s.newAttempt()
    s.help()
    try check(s.visibleHelp != nil && s.errorText == nil, "help")
    s.demo()
    try check(
      left() == 10 && s.events.last?["actor"].text == "app"
        && s.report.facts["board.ten.child"].text != "wahr", "app-move")
    store.uncertain = true
    s = try Phase0Session(store: store)
    try check(!s.canEdit && s.requiresNewContext, "uncertain-checkpoint")
    store.uncertain = false
    s.newAttempt()
    try check(
      s.canEdit && s.events.last?["payload"]["kind"].text == "interruption", "resume-in-new-context"
    )
    s.digit(1)
    store.rejectAfterCommit = true
    s.digit(5)
    store.rejectAfterCommit = false
    try check(
      !s.canEdit && s.requiresNewContext && s.draft == "1", "unconfirmed-write-locks-live-session")
    s.digit(6)
    s.submit()
    try check(s.draft == "1" && store.uncertain, "no-silent-continuation")
    store.rejectAfterCommit = true
    s.newAttempt()
    try check(!s.canEdit && s.draft == "1", "failed-restart-retains-lock")
    store.rejectAfterCommit = false
    s.newAttempt()
    try check(
      s.canEdit && s.draft.isEmpty && s.events.last?["payload"]["kind"].text == "interruption",
      "explicit-restart")
    store.rejectKeychain = true
    s.digit(4)
    try check(!s.canEdit && s.requiresNewContext && s.draft.isEmpty, "keychain-write-failure-locks-session")
    store.rejectKeychain = false
    store.entry?.0[0] ^= 1
    var rejected = false
    do { _ = try Phase0Session(store: store) } catch { rejected = true }
    try check(rejected, "corrupt-replay")
  }
}
