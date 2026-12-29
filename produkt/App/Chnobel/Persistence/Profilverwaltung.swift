import Foundation
import Security
import TaskEngine

enum Profilverwaltung {
    @MainActor static func basis() throws -> URL {
        let ordner = try NotebookStore.applicationURL().deletingLastPathComponent()
        try vorbereiten(ordner)
        return ordner
    }

    nonisolated static func vorbereiten(_ url: URL) throws {
        var ordner = url
        try FileManager.default.createDirectory(at: ordner, withIntermediateDirectories: true)
        var flags = URLResourceValues()
        flags.isExcludedFromBackup = true
        try ordner.setResourceValues(flags)
    }

    /// Keine Suche nach Präfix und keine Sammellöschung. Das Konto stammt
    /// aus dem geprüften Auftrag für genau ein lokales Archiv.
    static func ankerEntfernen(_ konto: String) throws {
        let anfrage: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: "ch.chnobel.phase0.checkpoint",
            kSecAttrAccount as String: konto,
            kSecAttrSynchronizable as String: false
        ]
        let status = SecItemDelete(anfrage as CFDictionary)
        guard status == errSecSuccess || status == errSecItemNotFound else {
            throw Phase0ArchiveError.keychainWrite(status)
        }
        var kontrolle = anfrage
        kontrolle[kSecMatchLimit as String] = kSecMatchLimitOne
        kontrolle[kSecReturnAttributes as String] = true
        var fund: CFTypeRef?
        let danach = SecItemCopyMatching(kontrolle as CFDictionary, &fund)
        guard danach == errSecItemNotFound else { throw Phase0ArchiveError.keychainRead(danach) }
    }
}
