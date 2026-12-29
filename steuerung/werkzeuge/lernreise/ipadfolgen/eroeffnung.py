"""Zusatzausführung unter Linux. Kein Ersatz für SwiftData, Keychain oder Xcode.

Der Arbeitsspeicher vertritt einen manuell bestätigten Datenbankkontext.
Vier unveränderte Testmethoden benutzen diese Grenze sowie das bereits
vorhandene Schlüsselbund-Testdoppel. Die Pfad- und Profilbindung ist hier
absichtlich nicht Teil des Versuchs. Das simulierte Archiv ist pro URL isoliert.
"""
from pathlib import Path
import shutil
import sys


def zwischen(text, beginn, ende=None):
    if text.count(beginn) != 1 or ende and text.count(ende) != 1:
        raise ValueError("Quellabschnitt nicht eindeutig " + beginn)
    a = text.index(beginn)
    return text[a:text.index(ende, a) if ende else len(text)]


def erstellen(root, aus):
    app = root / "produkt/App"
    produkt = app / "Chnobel"
    swift = aus / "Sources/Chnobel"
    tests = aus / "Tests/ChnobelTests"
    belege = aus / "Sources/EvidenceKit"
    for ziel in [swift, tests, belege]:
        ziel.mkdir(exist_ok=False, parents=True)
    (aus / "Package.swift").write_text('''// swift-tools-version: 6.0
import PackageDescription
let package = Package(name: "Eroeffnungsprobe", targets: [
    .target(name: "EvidenceKit"),
    .target(name: "Chnobel", dependencies: ["EvidenceKit"]),
    .testTarget(name: "ChnobelTests", dependencies: ["Chnobel", "EvidenceKit"])
])
''', encoding="utf-8")
    for datei in (root / "produkt/Packages/Sources/EvidenceKit").glob("Phase0*.swift"):
        shutil.copyfile(datei, belege / datei.name)
    shutil.copyfile(produkt / "Phase0Session.swift", swift / "Phase0Session.swift")
    code = (produkt / "Persistence/Phase0ArchiveStore.swift").read_text(encoding="utf-8")
    zeile = zwischen(code, "final class Phase0Archive {", "/// Eine Vormerkung").replace("@Attribute(.unique) ", "")
    marker = zwischen(code, "struct Phase0OpeningReservation {", "/// Separater geschützter Vertrauensanker")
    fehler = zwischen(code, "enum Phase0ArchiveError: Error {", "@MainActor\nfinal class Phase0ArchiveStore {")
    ablage = zwischen(code, "    struct Loaded {")
    logisch = """import Foundation
import EvidenceKit
typealias OSStatus = Int32
""" + zeile + marker + fehler + """
struct FetchDescriptor<T> {}

@MainActor
final class Speicherprobe {
    private static var stand: [URL: [Phase0Archive]] = [:]
    private let url: URL
    private var offen: Phase0Archive?
    init(_ url: URL) { self.url = url }
    var hasChanges: Bool { offen != nil }
    func fetch(_ descriptor: FetchDescriptor<Phase0Archive>) throws -> [Phase0Archive] {
        Self.stand[url] ?? []
    }
    func insert(_ zeile: Phase0Archive) { offen = zeile }
    func rollback() { offen = nil }
    func save() throws {
        guard let offen else { throw Phase0ArchiveError.ambiguous }
        Self.stand[url, default: []].append(offen)
        self.offen = nil
    }
}

@MainActor
final class Phase0ArchiveStore {
    let context: Speicherprobe
    private let checkpoints: any Phase0CheckpointStorage
    private let candidate: Phase0JSON
    private var bestätigterAnker: Data?
    private let beforeSave: (@MainActor () throws -> Void)?
    init(url: URL, candidate: Phase0JSON, checkpoints: any Phase0CheckpointStorage,
         beforeSave: (@MainActor () throws -> Void)? = nil) throws {
        context = Speicherprobe(url)
        self.candidate = candidate
        self.checkpoints = checkpoints
        self.beforeSave = beforeSave
    }
    // Direkte Initialisierung der vier Tests ohne die Profil- und Pfadbindung.
    private func prüfeBindung() throws {}
""" + ablage
    (swift / "Ablage.swift").write_text(logisch, encoding="utf-8")
    quelle = (app / "ChnobelTests/Phase0StoreTests.swift").read_text(encoding="utf-8")
    speicher = zwischen(quelle, "@MainActor\nfinal class MemoryPhase0Checkpoint", "@MainActor\nstruct Phase0StoreTests")
    proben = zwischen(quelle, "    @Test func reservierungVorErsterZeile(")
    if proben.count("@Test func ") != 4 or 'private extension Array' not in proben:
        raise ValueError("Vier Eröffnungsproben erwartet")
    (tests / "SpeicherTests.swift").write_text("""import Foundation
import EvidenceKit
import Testing
@testable import Chnobel

""" + speicher + """@MainActor
struct SpeicherTests {
""" + proben, encoding="utf-8")


if __name__ == "__main__":
    erstellen(Path(sys.argv[1]), Path(sys.argv[2]))
