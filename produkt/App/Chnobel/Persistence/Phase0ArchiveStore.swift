import EvidenceKit
import Foundation
import Security
import SwiftData
import TaskEngine

@Model
final class Phase0Archive {
    @Attribute(.unique) var id: String
    var revision: Int
    var payload: Data
    init(id: String, revision: Int, payload: Data) { self.id=id; self.revision=revision; self.payload=payload }
}

@MainActor
protocol Phase0CheckpointStorage {
    func read() throws -> Data?
    func publish(_ data: Data) throws
}

/// Separater geschützter Vertrauensanker; nie aus einem ungeprüften Snapshot
/// oder einer neben ihm abgelegten Hashdatei rekonstruiert.
@MainActor
final class Phase0KeychainCheckpoint: Phase0CheckpointStorage {
    private let account: String
    init(account: String) { self.account=account }
    private var query: [String:Any] { [kSecClass as String:kSecClassGenericPassword,kSecAttrService as String:"ch.chnobel.phase0.checkpoint",kSecAttrAccount as String:account] }
    func read() throws -> Data? {
        var q=query; q[kSecReturnData as String]=true; q[kSecMatchLimit as String]=kSecMatchLimitOne
        var value:CFTypeRef?
        let status=SecItemCopyMatching(q as CFDictionary,&value)
        if status == errSecItemNotFound { return nil }
        guard status == errSecSuccess else { throw Phase0ArchiveError.keychainRead(status) }
        guard let data=value as? Data else { throw Phase0ArchiveError.checkpointUnavailable }
        return data
    }
    func publish(_ data: Data) throws {
        let change=[kSecValueData as String:data]
        var status=SecItemUpdate(query as CFDictionary,change as CFDictionary)
        if status == errSecItemNotFound {
            var q=query; q[kSecValueData as String]=data
            q[kSecAttrAccessible as String]=kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
            q[kSecAttrSynchronizable as String]=false
            status=SecItemAdd(q as CFDictionary,nil)
        }
        guard status == errSecSuccess else { throw Phase0ArchiveError.keychainWrite(status) }
    }
}

enum Phase0ArchiveError: Error {
    case checkpointUnavailable, ambiguous, foreignCheckpoint, unboundArchive
    case unconfirmedCommit
    case keychainRead(OSStatus), keychainWrite(OSStatus)
}

@MainActor
final class Phase0ArchiveStore {
    let container:ModelContainer
    let context:ModelContext
    private let checkpoints:any Phase0CheckpointStorage
    private let candidate:Phase0JSON
    private var bestätigterAnker: Data?
    private let beforeSave:(@MainActor () throws -> Void)?
    private var bindung: (basis: URL, profil: Bildprofil, marke: URL, id: String)?
    init(url: URL, candidate: Phase0JSON, checkpoints: any Phase0CheckpointStorage,
         beforeSave: (@MainActor () throws -> Void)? = nil) throws {
        self.candidate=candidate; self.checkpoints=checkpoints; self.beforeSave=beforeSave
        var directory=url.deletingLastPathComponent()
        try FileManager.default.createDirectory(at:directory,withIntermediateDirectories:true)
        var flags=URLResourceValues(); flags.isExcludedFromBackup=true; try directory.setResourceValues(flags)
        let schema=Schema([Phase0Archive.self])
        let configuration=ModelConfiguration("ChnobelPhase0",schema:schema,url:url,cloudKitDatabase:.none)
        container=try ModelContainer(for:schema,configurations:[configuration])
        context=ModelContext(container); context.autosaveEnabled=false
    }
    private static func kennung(_ url: URL) throws -> String? {
        let werte: [FileAttributeKey: Any]
        do { werte = try FileManager.default.attributesOfItem(atPath: url.path) }
        catch CocoaError.fileReadNoSuchFile { return nil }
        catch CocoaError.fileNoSuchFile { return nil }
        guard werte[.type] as? FileAttributeType == .typeRegular else { throw Phase0ArchiveError.ambiguous }
        let id = try String(contentsOf: url, encoding: .utf8)
        guard UUID(uuidString: id)?.uuidString == id else { throw Phase0ArchiveError.ambiguous }
        return id
    }

    private func prüfeBindung() throws {
        guard let bindung else { return }
        guard try Reisezeichen.laden(in: bindung.basis).löschauftrag != bindung.profil,
              try Self.kennung(bindung.marke) == bindung.id else { throw Phase0ArchiveError.foreignCheckpoint }
    }

    /// Der Containerpfad kann sich bei einem App-Update ändern. Der zufällige
    /// Bezeichner enthält keine Lerndaten und ist nur ein Schlüsselbund-Verweis.
    static func open(
        url: URL, candidate: Phase0JSON, profile: String,
        checkpoint: @MainActor (String) -> any Phase0CheckpointStorage = { Phase0KeychainCheckpoint(account: $0) }
    ) throws -> Phase0ArchiveStore {
        guard let profil = Bildprofil(rawValue: profile) else { throw Phase0ArchiveError.foreignCheckpoint }
        let folder = url.deletingLastPathComponent()
        let basis = profil == .fuchs ? folder : folder.deletingLastPathComponent()
        guard try Reisezeichen.laden(in: basis).löschauftrag != profil else { throw Phase0ArchiveError.foreignCheckpoint }
        let marker = folder.appendingPathComponent("checkpoint-id")
        let pending = folder.appendingPathComponent("checkpoint-id.pending")
        let existing = try kennung(marker)
        let planned = try kennung(pending)
        guard existing == nil || planned == nil else { throw Phase0ArchiveError.ambiguous }
        let identifier = existing ?? planned ?? UUID().uuidString
        var migrating = planned != nil

        let vault = checkpoint("heft.v1." + profile + "." + identifier)
        if existing == nil {
            // Ein früherer Pfadanker darf nur nach vollständigem Replay und
            // erneuter Prüfung derselben geschützten Rohbytes übernommen werden.
            let previous = checkpoint(url.path)
            let prior = try previous.read()
            if let prior {
                let oldStore = try Phase0ArchiveStore(url: url, candidate: candidate, checkpoints: previous)
                guard try oldStore.load() != nil, try previous.read() == prior else {
                    throw Phase0ArchiveError.foreignCheckpoint
                }
                // Die Zuordnung vor dem ersten Schlüsselbundzugriff dauerhaft
                // sichern. Ein Neustart übernimmt genau diese UUID.
                if !migrating {
                    try Data(identifier.utf8).write(to: pending, options: [.atomic, .completeFileProtection])
                    migrating = true
                }
                if let copied = try vault.read() {
                    guard copied == prior else { throw Phase0ArchiveError.foreignCheckpoint }
                } else {
                    try vault.publish(prior)
                }
                guard try vault.read() == prior else { throw Phase0ArchiveError.checkpointUnavailable }
            }
        }
        let store = try Phase0ArchiveStore(url: url, candidate: candidate, checkpoints: vault)
        if existing == nil {
            let restored = try store.load()
            if migrating {
                guard restored != nil, try kennung(pending) == identifier else { throw Phase0ArchiveError.ambiguous }
                try FileManager.default.moveItem(at: pending, to: marker)
            } else {
                // Ohne Anker muss die Datenbank nachweislich leer sein.
                guard restored == nil else { throw Phase0ArchiveError.ambiguous }
                try Data(identifier.utf8).write(to: marker, options: [.withoutOverwriting, .completeFileProtection])
            }
        }
        store.bindung = (basis, profil, marker, identifier)
        return store
    }

    struct Loaded {
        let snapshot:Phase0Snapshot
        let revision:Int
        let uncertainNewerCommit:Bool
    }
    // Ausschliesslich für eine erste, leere Eröffnung. Der Schlüsselbund
    // enthält vor dem ersten SwiftData-Commit eine Reservierung der exakten
    // Bindung. Sie ist noch keine Bestätigung und enthält keinen Kindertext.
    private func reservierung(_ wert: Phase0JSON) throws -> Phase0JSON? {
        guard wert.members.contains(where: { $0.key == "firstOpeningV1" }) else { return nil }
        let start = wert["firstOpeningV1"]
        let binding = start["binding"]
        guard wert.members.count == 1, start.members.count == 5, start["revision"].integer == 1,
              binding.members.count == 4, binding["candidate"] == candidate,
              binding["contractSha256"] == .string(Phase0Contract.contractSha256) else {
            throw Phase0ArchiveError.foreignCheckpoint
        }
        for key in ["archiveId", "profileId", "streamId"] {
            let id = start[key].text
            guard UUID(uuidString: id)?.uuidString.lowercased() == id else {
                throw Phase0ArchiveError.ambiguous
            }
        }
        for key in ["inputSha256", "transportSha256"] {
            let hex = binding[key].text.utf8
            guard hex.count == 64, hex.allSatisfy({ (48...57).contains($0) || (97...102).contains($0) }) else {
                throw Phase0ArchiveError.ambiguous
            }
        }
        return start
    }

    func load() throws -> Loaded? {
        try prüfeBindung()
        let rows=try context.fetch(FetchDescriptor<Phase0Archive>())
        guard rows.allSatisfy({ $0.revision > 0 }), Set(rows.map(\.revision)).count == rows.count else { throw Phase0ArchiveError.ambiguous }
        guard let raw=try checkpoints.read() else {
            guard rows.isEmpty else { throw Phase0ArchiveError.unboundArchive }
            return nil
        }
        let eintrag = try Phase0JCS.parse(raw)
        let reserviert = try reservierung(eintrag)
        if reserviert != nil {
            guard rows.count <= 1 else { throw Phase0ArchiveError.ambiguous }
            // Abbruch noch vor dem ersten Schreiben. Nur bei tatsächlich
            // leerer Ablage darf eine neue Eröffnung reserviert werden.
            if rows.isEmpty { return nil }
        }
        let checkpoint = reserviert ?? eintrag
        let matches=rows.filter { $0.id == checkpoint["archiveId"].text }
        guard matches.count == 1, let row=matches.first, row.revision == checkpoint["revision"].integer else { throw Phase0ArchiveError.ambiguous }
        let binding=checkpoint["binding"]
        guard binding["candidate"] == candidate else { throw Phase0ArchiveError.foreignCheckpoint }
        let snapshot=try Phase0Store.restore(data:row.payload,binding:.init(value:binding))
        let opening=try opening(snapshot.request.value)
        guard opening["streamId"] == checkpoint["streamId"], opening["payload"]["profileId"] == checkpoint["profileId"] else { throw Phase0ArchiveError.foreignCheckpoint }
        if let reserviert {
            guard snapshot.draft.isEmpty, snapshot.request.value["events"].elements.count == 1,
                  try checkpoints.read() == raw else { throw Phase0ArchiveError.ambiguous }
            try prüfeBindung()
            // Nur bereits geschützte Werte publizieren. Bei einem Schreibfehler
            // bleibt die Reservierung für den nächsten Öffnungsversuch erhalten.
            let bytes = try Phase0JCS.canonical(reserviert)
            try checkpoints.publish(bytes)
            guard try checkpoints.read() == bytes else { throw Phase0ArchiveError.checkpointUnavailable }
        }
        bestätigterAnker = try Phase0JCS.canonical(checkpoint)
        return .init(snapshot:snapshot,revision:row.revision,uncertainNewerCommit:rows.contains { $0.revision > row.revision })
    }
    private func opening(_ request:Phase0JSON) throws -> Phase0JSON {
        guard let event=request["events"].elements.first(where: { $0["type"].text == "attempt.opened" }) else { throw Phase0ArchiveError.foreignCheckpoint }
        return event
    }
    /// Erst unveränderlichen Snapshot committen, dann den geschützten Zeiger atomar
    /// publizieren. Bei Tod dazwischen bleibt der vorige Zeiger massgebend; der
    /// verwaiste Datensatz wird weder adoptiert noch als leeres Heft verworfen.
    func save(request:Phase0JSON,draft:String) throws -> Phase0Snapshot {
        try prüfeBindung()
        let snapshot=Phase0JSON.obj(["localFormat":.string("p0-3"),"request":request,"draft":.string(draft),"commitState":.string("committed")])
        let binding=Phase0JSON.obj(["candidate":candidate,"contractSha256":.string(Phase0Contract.contractSha256),"inputSha256":.string(try Phase0JCS.hash(request)),"transportSha256":.string(try Phase0JCS.hash(snapshot))])
        let bytes=try Phase0JCS.canonical(snapshot)
        let valid=try Phase0Store.restore(data:bytes,binding:.init(value:binding))
        let rows=try context.fetch(FetchDescriptor<Phase0Archive>())
        let roh = try checkpoints.read()
        if rows.isEmpty {
            guard bestätigterAnker == nil else { throw Phase0ArchiveError.ambiguous }
        } else {
            // Ein anderer Schreiber oder ein überholter Zeiger darf keinen
            // laufenden Versuch übernehmen. Die Session muss neu laden.
            guard let roh, roh == bestätigterAnker else { throw Phase0ArchiveError.foreignCheckpoint }
        }
        let vorher = try roh.map { try Phase0JCS.parse($0) }
        if let vorher {
            let vorgemerkt = try reservierung(vorher) != nil
            guard vorgemerkt == rows.isEmpty else { throw Phase0ArchiveError.ambiguous }
        } else if !rows.isEmpty {
            throw Phase0ArchiveError.unboundArchive
        }
        // Nur die neue, vom aktiven Controller erzeugte Transaktion wird publiziert.
        let last=rows.map(\.revision).max() ?? 0
        guard last >= 0 && last < 9_007_199_254_740_991 else { throw Phase0ArchiveError.ambiguous }
        let revision=last + 1
        let id=UUID().uuidString.lowercased(), first=try opening(request)
        let checkpoint=Phase0JSON.obj(["archiveId":.string(id),"revision":.number(Double(revision)),"profileId":first["payload"]["profileId"],"streamId":first["streamId"],"binding":binding])
        if rows.isEmpty {
            guard draft.isEmpty, request["events"].elements.count == 1 else {
                throw Phase0ArchiveError.unboundArchive
            }
            let start = Phase0JSON.obj(["firstOpeningV1": checkpoint])
            _ = try reservierung(start)
            let reserviert = try Phase0JCS.canonical(start)
            try checkpoints.publish(reserviert)
            guard try checkpoints.read() == reserviert else { throw Phase0ArchiveError.checkpointUnavailable }
        }
        do {
            context.insert(Phase0Archive(id:id,revision:revision,payload:bytes))
            try beforeSave?(); try context.save()
        } catch { context.rollback(); throw error }
        let anker = try Phase0JCS.canonical(checkpoint)
        do {
            try checkpoints.publish(anker)
            bestätigterAnker = anker
        }
        catch {
            // Die Datenbank ist bereits geschrieben. Auch die laufende Sitzung
            // muss diese Grenze von einem vollständigen Rollback unterscheiden.
            if case Phase0ArchiveError.keychainWrite = error { throw error }
            throw Phase0ArchiveError.unconfirmedCommit
        }
        return valid
    }
}
