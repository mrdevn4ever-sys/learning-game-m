import Foundation

/// Eigenständige Lernseiten. Die Antwort einer Spielkarte gehört nicht zu diesem Modell.
public struct Lernlektion: Identifiable, Equatable, Sendable {
    public let id: String
    public let fach: Reisefach
    public let stufe: Int
    public let aufbau: Bool
    public let titel: String
    public let wissen: String
    public let beispiel: String
    public let versuchen: String
    public let tipp: String
    public let schritt: String
    public let lösung: String
    public let anwenden: String
    public let vergleich: String

    public func sprechtext(_ text: String) -> String {
        Reisekarte.sprechtext(text, fach: fach)
    }
}

/// Die Hilfen und die zweite Auflösung öffnen getrennt. Zurückblättern
/// darf die nächste Aufgabe nie mit bereits sichtbarer Lösung starten.
public struct Lernseite: Equatable, Sendable {
    public enum Teil: Int, CaseIterable, Sendable {
        case verstehen, mitmachen, selbst
        public var titel: String {
            switch self {
            case .verstehen: "Verstehen"
            case .mitmachen: "Mitmachen"
            case .selbst: "Selbst probieren"
            }
        }
    }
    public private(set) var teil = Teil.verstehen
    public private(set) var hilfen = 0
    public private(set) var verglichen = false

    public init() {}
    public mutating func wechseln(_ neu: Teil) {
        guard neu != teil else { return }
        self = Lernseite()
        teil = neu
    }
    public mutating func aufdecken() {
        switch teil {
        case .verstehen: break
        case .mitmachen: hilfen = min(3, hilfen + 1)
        case .selbst: verglichen.toggle()
        }
    }
    public func lesestoff(_ l: Lernlektion) -> [String] {
        switch teil {
        case .verstehen: [l.wissen, l.beispiel]
        case .mitmachen: [l.versuchen] + [l.tipp, l.schritt, l.lösung].prefix(hilfen)
        case .selbst: verglichen ? [l.anwenden, l.vergleich] : [l.anwenden]
        }
    }
}

public enum Lernmaterial {
    /// Die Zuordnung wird einmal geladen. Die gespeicherte Kennung einer
    /// Karte bleibt auch nach dem Mischen der Antworten gleich.
    private static let lektionen: [Lernlektion] = {
        var katalog: [Lernlektion] = []
        for (roh, aufbau, mathe) in [
            (LerntexteMathe.zeilen, false, true),
            (LerntexteSprachen.zeilen, false, false),
            (LerntexteUmwelt.zeilen, false, false),
            (LerntextePraxis.zeilen, false, false),
            (LerntexteAufbauWelt.zeilen, true, false),
            (LerntexteAufbauKunst.zeilen, true, false),
            (LerntexteAufbauPraxis.zeilen, true, false),
            (LerntexteZusatzMathe.zeilen, true, false),
            (LerntexteZusatzSprache.zeilen, true, false),
            (LerntexteZusatzBNE.zeilen, true, false)
        ] {
            for zeile in roh.split(whereSeparator: \.isNewline) {
                let f = zeile.split(separator: "|", omittingEmptySubsequences: false)
                    .map { $0.trimmingCharacters(in: .whitespaces) }
                guard f.count == 11, !f.contains(""), let stufe = Int(f[1]), (1...6).contains(stufe) else { continue }
                let teile = f[0].split(separator: "-")
                let id: String
                let fach: Reisefach
                if mathe {
                    id = "ma-\(stufe)-\(f[0])"
                    fach = .mathematik
                } else {
                    guard teile.count >= 4, let gebiet = Reisefach(rawValue: String(teile[0])),
                          Int(teile[1]) == stufe else { continue }
                    id = f[0]
                    fach = gebiet
                }
                katalog.append(Lernlektion(id: id, fach: fach, stufe: stufe, aufbau: aufbau,
                    titel: f[2], wissen: f[3], beispiel: f[4], versuchen: f[5],
                    tipp: f[6], schritt: f[7], lösung: f[8], anwenden: f[9], vergleich: f[10]))
            }
        }
        return katalog
    }()

    public static func themen(fach: Reisefach, stufe: Int, kanton: Reisekanton) -> [Lernlektion] {
        guard kanton.fächer(stufe: stufe).contains(fach) else { return [] }
        return lektionen.filter {
            $0.stufe == stufe && $0.fach == fach && (fach != .mathematik || $0.aufbau || matheziele.contains($0.id))
        }
    }

    /// Aktiver Katalog für neue Sitzungen. Archivfassungen sind über ihre
    /// eigene Karte erreichbar und werden hier nicht doppelt gezählt.
    public static func fachthemen(fach: Reisefach, stufe: Int, kanton: Reisekanton) -> [Lernlektion] {
        themen(fach: fach, stufe: stufe, kanton: kanton).map { alt in
            Fachaufgaben.nachVorgänger[alt.id]?.lektion ?? alt
        }
    }

    // Auch wenn ein alter Spielstand ein inzwischen zurückgestelltes Thema
    // enthält, bleibt seine Erklärung erreichbar. Die Bibliothek zeigt nur
    // Lernziele, die der heutige Generator wirklich anbietet.
    private static let matheziele: Set<String> = {
        var aktiv = Set<String>()
        for stufe in 1...6 {
            for thema in ReiseMathe.aktiveLernthemen(stufe: stufe) {
                aktiv.insert("ma-\(stufe)-\(thema)")
            }
        }
        return aktiv
    }()

    public static func zurKarte(_ karte: Reisekarte) -> Lernlektion? {
        if let frage = Modulfrage.finden(karte.id) {
            guard frage.karte.stufe == karte.stufe, frage.karte.fach == karte.fach else { return nil }
            return frage.lektion
        }
        if let aufgabe = Fachaufgaben.nachID[karte.id] {
            guard aufgabe.karte.fach == karte.fach, aufgabe.karte.stufe == karte.stufe else { return nil }
            return aufgabe.lektion
        }
        var id = karte.id
        if karte.fach == .mathematik {
            let teile = id.split(separator: "-", omittingEmptySubsequences: false)
            guard teile.count == 4, teile[0] == "ma", teile[1] == "v1",
                  Int(teile[2]) == karte.stufe, (1...6).contains(karte.stufe),
                  let seed = UInt64(teile[3]) else { return nil }
            let thema = ReiseMathe.lernthema(stufe: karte.stufe, seed: seed)
            id = "ma-\(karte.stufe)-\(thema)"
        } else if let i = ReiseVertiefung.alle.firstIndex(where: { $0.id == id }),
                  ReiseVertiefung.aktuell.indices.contains(i) {
            id = ReiseVertiefung.aktuell[i].id
        }
        return lektionen.first { $0.id == id && $0.fach == karte.fach && $0.stufe == karte.stufe }
    }
}
