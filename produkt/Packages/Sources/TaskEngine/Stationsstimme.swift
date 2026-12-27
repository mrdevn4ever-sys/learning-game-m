import Foundation

/// Nur die feste Passage wird an die lokale Stimme übergeben. Das Journal
/// enthält weder den abgespielten Text noch eine Aufnahme oder eine Stimme.
public struct Stationsstimme: Sendable, Equatable {
    public enum Ziel: Codable, Hashable, Sendable {
        case auftrag, vorlage, hilfe(Int), frage, antwort(Int)

        public var titel: String {
            switch self {
            case .auftrag: "Auftrag"
            case .vorlage: "Textvorlage"
            case .hilfe(let i): "Hilfe \(i)"
            case .frage: "Kontrollfrage"
            case .antwort(let i): i == 0 ? "Erste Antwort" : "Zweite Antwort"
            }
        }
    }
    public enum Status: String, Codable, Hashable, Sendable {
        case gestartet, ausfall, keineStimme, ungeklärt
        public var text: String {
            switch self {
            case .gestartet: "Ton gestartet"
            case .ausfall: "Tonstart fehlgeschlagen"
            case .keineStimme: "Keine passende Stimme verfügbar"
            case .ungeklärt: "Start nicht bestätigt"
            }
        }
    }

    public private(set) var nummer = 0
    public private(set) var wartet: Ziel?
    private var belege = [Ziel: Set<Status>]()
    private var folge = [Ziel]()

    mutating func beginnen(_ ziel: Ziel) {
        abbrechen()
        if !folge.contains(ziel) { folge.append(ziel) }
        nummer += 1
        wartet = ziel
    }

    mutating func abbrechen() {
        if let wartet { belege[wartet, default: []].insert(.ungeklärt) }
        wartet = nil
    }

    mutating func melden(_ nr: Int, _ status: Status) -> Bool {
        guard let ziel = wartet, nr == nummer else { return false }
        belege[ziel, default: []].insert(status)
        wartet = nil
        return true
    }

    public func stand(_ ziel: Ziel) -> Set<Status> {
        var belege = belege[ziel, default: []]
        if wartet == ziel { belege.insert(.ungeklärt) }
        return belege
    }

    public func bericht(antworten: [String]) -> String {
        if folge.isEmpty { return "Im Blatt wurde keine Textwiedergabe angefordert." }
        return folge.map { ziel in
            var titel = ziel.titel
            if case .antwort(let index) = ziel, antworten.indices.contains(index) {
                titel += " «" + antworten[index] + "»"
            }
            let werte = stand(ziel)
            let ergebnisse: [Status] = [.gestartet, .ausfall, .keineStimme, .ungeklärt]
            return titel + " · " + ergebnisse.filter(werte.contains).map(\.text).joined(separator: ", ") + "."
        }.joined(separator: " ")
    }
}

public extension Stationsjournal.Blatt {
    func vorlesetext(_ ziel: Stationsstimme.Ziel) -> String? {
        guard station.fach == .deutsch else { return nil }
        switch ziel {
        case .auftrag where !prüft:
            return [station.titel, station.ziel, station.wissen, station.auftrag].joined(separator: " … ")
        case .vorlage where !prüft: return station.impuls
        case .hilfe(let nummer) where !prüft && nummer > 0 && nummer <= tipps:
            return [station.tipp, station.schritt, station.beispiel][nummer - 1]
        case .frage where prüft: return station.frage
        case .antwort(let i) where prüft && auswahl && antworten.indices.contains(i): return antworten[i]
        default: return nil
        }
    }
}
