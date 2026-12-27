import CoreDomain
import Foundation

/// Lokale Entwicklungsaufgabe «Berggruss». Geprüft wird ausschliesslich
/// die am Bildschirm abgegebene Reihenfolge, auch beim Weg ohne Bewegung.
public struct Praxisprobe: Sendable, Equatable {
    public enum Zeichen: String, Codable, CaseIterable, Sendable {
        case hand, faust, daumen
    }

    public enum Notiz: String, Codable, CaseIterable, Sendable {
        case ausprobiert, vorgestellt
    }

    public enum Schritt: Equatable, Sendable {
        case planen
        case ausprobieren
        case fertig(Notiz?)
    }

    public enum Planpruefung: Equatable, Sendable {
        case offen, andererSchluss, gleicheMitte, passend

        public var musterErfuellt: Truth {
            switch self {
            case .offen: .unknown
            case .andererSchluss, .gleicheMitte: .no
            case .passend: .yes
            }
        }
    }

    public static let anzahl = 3
    public private(set) var plan: [Zeichen] = []
    public private(set) var schritt = Schritt.planen
    public private(set) var pruefung = Planpruefung.offen

    public init() {}

    /// Auch ein ausdrücklicher Selbstbericht belegt keine Ausführung.
    public var ausfuehrungBeobachtet: Truth { .unknown }

    public mutating func anhaengen(_ zeichen: Zeichen) {
        guard schritt == .planen, plan.count < Self.anzahl else { return }
        plan.append(zeichen)
        pruefung = .offen
    }

    public mutating func zurueck() {
        guard schritt == .planen, !plan.isEmpty else { return }
        plan.removeLast()
        pruefung = .offen
    }

    public mutating func pruefen() {
        guard schritt == .planen else { return }
        pruefung = Self.pruefe(plan)
        if pruefung == .passend { schritt = .ausprobieren }
    }

    public mutating func ueberarbeiten() {
        guard schritt == .ausprobieren else { return }
        schritt = .planen
        pruefung = .offen
    }

    public mutating func abschliessen(_ notiz: Notiz?) {
        guard schritt == .ausprobieren else { return }
        schritt = .fertig(notiz)
    }

    private static func pruefe(_ plan: [Zeichen]) -> Planpruefung {
        guard plan.count == anzahl else { return .offen }
        guard plan[0] == plan[2] else { return .andererSchluss }
        guard plan[1] != plan[0] else { return .gleicheMitte }
        return .passend
    }

    /// Nur eine bewusst gewählte Notiz darf das Gerät lokal behalten.
    /// Keine Leistungsbewertung aus gespeicherten Daten übernehmen.
    public var eintrag: Eintrag? {
        guard case let .fertig(notiz?) = schritt else { return nil }
        return Eintrag(plan: plan, notiz: notiz)
    }

    public struct Eintrag: Codable, Equatable, Sendable {
        private let version: Int
        public let plan: [Zeichen]
        public let notiz: Notiz

        fileprivate init(plan: [Zeichen], notiz: Notiz) {
            version = 1
            self.plan = plan
            self.notiz = notiz
        }

        public init(from decoder: any Decoder) throws {
            let data = try decoder.container(keyedBy: CodingKeys.self)
            version = try data.decode(Int.self, forKey: .version)
            plan = try data.decode([Zeichen].self, forKey: .plan)
            notiz = try data.decode(Notiz.self, forKey: .notiz)
            guard version == 1, Praxisprobe.pruefe(plan) == .passend else {
                throw DecodingError.dataCorrupted(.init(codingPath: decoder.codingPath,
                    debugDescription: "Unbekannte Fassung oder ungültige Zeichenfolge."))
            }
        }
    }
}

/// Ein Platz pro Bildprofil. Eine neue Notiz ersetzt die alte nur auf
/// ausdrücklichen Wunsch. Der Aufrufer liefert ein lokales Basisverzeichnis.
@MainActor
public struct Praxisheft {
    private let ordner: URL
    private let datei: URL
    private let sitzung: Heftsitzung

    public init(basis: URL, profileID: String) throws {
        guard (1...100).contains(profileID.utf8.count) else { throw CocoaError(.fileWriteInvalidFileName) }
        // Auch bei Dateisystemen ohne Gross-/Kleinschreibung eindeutig.
        let name = profileID.utf8.map { String(format: "%02x", $0) }.joined()
        ordner = basis.appendingPathComponent("Praxisprobe", isDirectory: true)
        datei = ordner.appendingPathComponent(name + ".json")
        sitzung = Heftsitzung(basis: basis, profil: profileID, datei: datei)
    }

    public func lesen() throws -> Praxisprobe.Eintrag? {
        try sitzung.prüfen()
        do {
            return try JSONDecoder().decode(Praxisprobe.Eintrag.self, from: Data(contentsOf: datei))
        } catch CocoaError.fileReadNoSuchFile {
            return nil
        }
    }

    public func aendern(von vorher: Praxisprobe.Eintrag?, zu nachher: Praxisprobe.Eintrag?) throws {
        try sitzung.ändern(beiKonflikt: CocoaError(.fileWriteFileExists), entwerten: nachher == nil) {
            guard try lesen() == vorher else { throw CocoaError(.fileWriteFileExists) }
            if let nachher {
                var ziel = ordner
                try FileManager.default.createDirectory(at: ziel, withIntermediateDirectories: true)
                #if os(iOS)
                var werte = URLResourceValues()
                werte.isExcludedFromBackup = true
                try ziel.setResourceValues(werte)
                #endif
                try JSONEncoder().encode(nachher).write(to: datei, options: [.atomic, .completeFileProtection])
            } else if vorher != nil {
                try FileManager.default.removeItem(at: datei)
            }
        }
    }
}
