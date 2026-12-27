import Foundation

/// Redaktionelle Zuordnung. Der Quellennachweis betrifft die Tätigkeit.
/// Ergebnisse und persönliche Daten fliessen hier nicht ein.
public struct Lehrplanbezug: Equatable, Sendable {
    public struct Quelle: Decodable, Hashable, Sendable {
        public let ausgabe: String
        public let abruf: String
        public let url: String
    }

    public let ziel: String
    public let grenze: String
    public let code: String?
    public let quellen: [Quelle]

    private struct Verweis: Decodable, Sendable {
        let code: String?
        let funde: [Int]
    }
    private struct Zeile: Decodable, Sendable {
        let ziel, grenze: String
        let LU, BE: Verweis?
    }
    private struct Bestand: Decodable, Sendable {
        let quellen: [Quelle]
        let daten: [String: Zeile]
    }
    private static let bestand = try? JSONDecoder().decode(Bestand.self, from: Data(register.utf8))

    public static func für(_ id: String, kanton: Reisekanton) -> Self? {
        if let kapitel = Kapitelbezug.für(id, kanton: kanton) {
            let quelle = Quelle(ausgabe: kapitel.aufbau.ausgabe, abruf: "2026-12-27", url: kapitel.aufbau.url)
            return Self(ziel: kapitel.ziel, grenze: kapitel.grenze, code: kapitel.code, quellen: [quelle])
        }
        guard let bestand, let zeile = bestand.daten[id],
              let verweis = kanton == .luzern ? zeile.LU : zeile.BE,
              !verweis.funde.isEmpty,
              verweis.funde.allSatisfy({ bestand.quellen.indices.contains($0) })
        else { return nil }
        return Self(ziel: zeile.ziel, grenze: zeile.grenze, code: verweis.code,
                    quellen: verweis.funde.map { bestand.quellen[$0] })
    }
}
