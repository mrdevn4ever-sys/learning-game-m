import Foundation

/// Die sechs festen Spalten liegen im App-Paket. Nur Fallkennung, Position,
/// gewählte Hilfe und Zeit werden im bestehenden Lernheft protokolliert.
public struct Fallprobe: Equatable, Sendable {
    public let code, frage, passend, gegenbeispiel, tipp, erklärung: String

    static func lesen(_ zeile: String) -> Fallprobe? {
        let f = zeile.split(separator: "|", omittingEmptySubsequences: false).map(String.init)
        guard f.count == 6, f.allSatisfy({ !$0.isEmpty && $0 == $0.trimmingCharacters(in: .whitespacesAndNewlines) }),
              (18...250).contains(f[1].count), f[1].contains("?"), f[2] != f[3],
              f[2].count <= 115, f[3].count <= 115, (10...180).contains(f[4].count),
              (20...260).contains(f[5].count) else { return nil }
        return Fallprobe(code: f[0], frage: f[1], passend: f[2], gegenbeispiel: f[3], tipp: f[4], erklärung: f[5])
    }

    static func katalog(_ roh: String) -> [String: Fallprobe]? {
        var index = [String: Fallprobe]()
        var fragen = Set<String>()
        for zeile in roh.split(separator: "\n") {
            guard let f = lesen(String(zeile)), index[f.code] == nil,
                  fragen.insert(f.frage).inserted else { return nil }
            index[f.code] = f
        }
        return index
    }

    static let alle: [String: Fallprobe] = {
        guard let f = katalog(Falltexte.v1), f.count == 652 else { return [:] }
        return f
    }()

    public static func finden(_ code: String) -> Self? { alle[code] }
}

public struct Fallheft: Equatable, Sendable {
    public typealias ID = Stationsjournal.Kennung
    public enum Zug: Codable, Equatable, Sendable {
        case beginnen(vertauscht: Bool)
        case hilfe(Int)
        case prüfen(Int)
    }

    public struct Blatt: Equatable, Sendable {
        public let id: ID
        public let aufgabe: Fallprobe
        public let vertauscht: Bool
        public let beginn: Int64
        public fileprivate(set) var hilfen = 0

        public var antworten: [String] {
            vertauscht ? [aufgabe.gegenbeispiel, aufgabe.passend] : [aufgabe.passend, aufgabe.gegenbeispiel]
        }

        public var hinweise: [String] {
            guard hilfen > 0 else { return [] }
            guard hilfen == 2, let s = Lernstation.finden(id.code) else { return [aufgabe.tipp] }
            return [aufgabe.tipp, s.wissen]
        }

        public var vorlesen: String {
            ([aufgabe.frage, "A. " + antworten[0], "B. " + antworten[1]] + hinweise).joined(separator: "\n")
        }
    }

    public struct Beleg: Equatable, Sendable {
        public let blatt: Blatt
        public let wahl: Int
        public let zeit: Int64
        public let ab: Int64?
        public let serie: Int
        public var passt: Bool { wahl == (blatt.vertauscht ? 1 : 0) }
        public var selbständig: Bool { passt && blatt.hilfen == 0 }
        public var antwort: String { blatt.antworten[wahl] }
        public var titel: String {
            if !passt { return "Schau auf den Unterschied" }
            return selbständig ? "Das passt" : "Mit Hilfe gefunden"
        }
        public var vergleich: String {
            [titel, "Deine Wahl", antwort, passt ? "" : "Passender ist", passt ? "" : blatt.aufgabe.passend,
             blatt.aufgabe.erklärung].filter { !$0.isEmpty }.joined(separator: "\n")
        }
    }

    public enum Stand: Equatable, Sendable {
        case neu, offen, zeitUnklar, warten(Int64), fällig
    }

    private var arbeiten = [Reisekanton: [String: Blatt]]()
    private var letzte = [Reisekanton: [String: Int]]()
    public private(set) var belege = [Beleg]()
    private var letzteZeit: Int64 = 0

    public func blatt(_ k: Reisekanton, _ code: String) -> Blatt? { arbeiten[k]?[code] }
    public func letzter(_ k: Reisekanton, _ code: String) -> Beleg? {
        guard let i = letzte[k]?[code] else { return nil }
        return belege[i]
    }

    public func nächste(_ k: Reisekanton, _ code: String) -> ID {
        ID(code, k, (letzter(k, code)?.blatt.id.nummer ?? 0) + 1)
    }

    public func stand(_ k: Reisekanton, _ code: String, jetzt: Int64) -> Stand {
        if blatt(k, code) != nil { return .offen }
        guard let b = letzter(k, code) else { return .neu }
        guard (1...253_402_300_799).contains(jetzt), jetzt >= letzteZeit, let ab = b.ab else { return .zeitUnklar }
        return jetzt >= ab ? .fällig : .warten(ab)
    }

    mutating func gerätezeit(_ zeit: Int64) { letzteZeit = max(letzteZeit, zeit) }

    mutating func anwenden(_ id: ID, _ zug: Zug, zeit: Int64) -> Bool {
        let k = id.kanton, c = id.code
        switch zug {
        case .beginnen(let tausch):
            guard blatt(k, c) == nil, nächste(k, c) == id, let f = Fallprobe.finden(c) else { return false }
            arbeiten[k, default: [:]][c] = Blatt(id: id, aufgabe: f, vertauscht: tausch, beginn: zeit)
        case .hilfe(let n):
            guard var b = blatt(k, c), b.id == id, n == b.hilfen + 1, n <= 2 else { return false }
            b.hilfen = n
            arbeiten[k, default: [:]][c] = b
        case .prüfen(let n):
            guard let b = blatt(k, c), b.id == id, b.antworten.indices.contains(n) else { return false }
            let alt = letzter(k, c)
            let sicher = zeit > 0 && zeit >= letzteZeit && b.beginn > 0 && zeit >= b.beginn
            let ohne = n == (b.vertauscht ? 1 : 0) && b.hilfen == 0
            // Ein vorzeitig geöffnetes Blatt ist kein Abruf nach der Pause.
            let früh = (alt?.ab ?? 0) > b.beginn
            let folge = sicher && ohne ? min(3, (alt?.serie ?? 0) + (früh ? 0 : 1)) : 0
            let tage: [Int64] = [1, 3, 7, 14]
            let geplant = zeit + tage[folge] * 86_400
            let ab = früh ? min(alt?.ab ?? geplant, geplant) : geplant
            let termin: Int64? = sicher && ab <= 253_402_300_799 ? ab : nil
            letzte[k, default: [:]][c] = belege.count
            belege.append(Beleg(blatt: b, wahl: n, zeit: zeit, ab: termin, serie: folge))
            arbeiten[k]?[c] = nil
        }
        return true
    }
}

enum Falltexte {
    static let v1 = [musik, natur, kunst, sport].joined(separator: "\n")
}
