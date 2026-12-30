import Foundation
import TaskEngine
#if canImport(Darwin)
import Darwin
#else
import Glibc
#endif

/// Eigenständige Gegenprobe am gebauten Lernkern. Nur der Start der ersten
/// Freigabe wird zurückdatiert. Die Ablage benutzt immer ihre echte Uhr.
@main
struct Buchzeit {
    private enum Fehler: String, Error {
        case anfrage, grenze, ablauf, heft, erstzugriff, revision, frist, altzugriff, neuzugriff
    }

    private static func freigabe(_ stand: Reisezeichen, ab start: ContinuousClock.Instant) throws
        -> Buchfreigabe.Sitzung {
        var zugang = Buchfreigabe()
        guard let frage = zugang.anfordern(stand, pfad: []) else { throw Fehler.anfrage }
        zugang.antwort(frage, bestätigt: true, aktiv: true, stand: stand, pfad: [], jetzt: start)
        guard let sitzung = zugang.sitzung else { throw Fehler.anfrage }
        return sitzung
    }

    // Nur genau der erwartete Konflikt zählt als Ablehnung.
    private static func lesbar(_ ablage: isolated Reiseablage, _ basis: URL,
                               _ sitzung: Buchfreigabe.Sitzung) throws -> Bool {
        do {
            let ergebnis = try ablage.öffnen(in: basis, für: .fuchs, freigabe: sitzung) {
                $0.base64EncodedString()
            }
            guard case .bereit(let heft) = ergebnis.stand, heft == Lernreise() else { throw Fehler.heft }
            return true
        } catch Reisespeicher.Fehler.geändert {
            return false
        }
    }

    private static func vorWechsel(_ ablage: isolated Reiseablage, _ basis: URL,
                                   _ stand: Reisezeichen) throws -> Buchfreigabe.Sitzung {
        let jetzt = ContinuousClock.now
        let start = jetzt.advanced(by: .seconds(-61))
        let alt = try freigabe(stand, ab: start)
        let grenze = start.advanced(by: .seconds(60))
        guard alt.ende == grenze,
              alt.gültig(für: .fuchs, jetzt: start.advanced(by: .seconds(59))),
              !alt.gültig(für: .fuchs, jetzt: grenze),
              !alt.gültig(für: .fuchs, jetzt: jetzt) else { throw Fehler.grenze }
        guard try Reisezeichen.laden(in: basis) == stand,
              try lesbar(ablage, basis, alt) == false,
              try Reisezeichen.laden(in: basis) == stand else { throw Fehler.ablauf }

        // Die echte Minute beginnt erst auf der Ablage. Derselbe Zugriff
        // muss jetzt gelingen und nach dem Revisionswechsel scheitern.
        let frisch = try freigabe(stand, ab: .now)
        guard try lesbar(ablage, basis, frisch), frisch.gültig(für: .fuchs) else {
            throw Fehler.erstzugriff
        }
        return frisch
    }

    private static func nachWechsel(_ ablage: isolated Reiseablage, _ basis: URL,
                                    _ stand: Reisezeichen, _ vorher: Buchfreigabe.Sitzung) throws {
        // Ein Ablauf während der Prüfung darf nie als Nachweis für die
        // Bindung an die Revision zählen.
        guard vorher.gültig(für: .fuchs) else { throw Fehler.frist }
        guard try lesbar(ablage, basis, vorher) == false else { throw Fehler.altzugriff }
        guard vorher.gültig(für: .fuchs) else { throw Fehler.frist }
        let neu = try freigabe(stand, ab: .now)
        guard try lesbar(ablage, basis, neu), neu.gültig(für: .fuchs),
              try Reisezeichen.laden(in: basis) == stand else { throw Fehler.neuzugriff }
    }

    @MainActor private static func prüfen() async throws {
        let dateien = FileManager.default
        let basis = dateien.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        try dateien.createDirectory(at: basis, withIntermediateDirectories: false)
        defer { try? dateien.removeItem(at: basis) }
        var stand = Reisezeichen()
        try stand.speichern(in: basis)
        let vorher = stand
        let sitzung = try await vorWechsel(Reiseablage.gemeinsam, basis, vorher)
        try stand.speichern(in: basis)
        guard stand != vorher, stand.profil == vorher.profil,
              vorher.standfehler(basis: { basis }) == .konflikt,
              stand.standfehler(basis: { basis }) == nil else { throw Fehler.revision }
        try await nachWechsel(Reiseablage.gemeinsam, basis, stand, sitzung)
    }

    @MainActor static func main() async {
        do {
            try await prüfen()
            print("BUCHZEIT-V1 59 60 61")
        } catch let fehler as Fehler {
            print("BUCHZEIT-FEHLER-V1", fehler.rawValue)
            exit(1)
        } catch {
            print("BUCHZEIT-FEHLER-V1 speicher")
            exit(1)
        }
    }
}
