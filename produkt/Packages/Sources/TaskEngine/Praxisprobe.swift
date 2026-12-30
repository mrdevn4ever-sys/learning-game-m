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

/// Freiwillige Übung, ohne Zugriff auf den Berggruss, den Bericht oder die
/// Notiz. Das Beispiel ist keine Musterlösung für den eigenen Gruss.
public struct Bergmuster: Sendable, Equatable {
    public enum Zeichen: String, CaseIterable, Sendable {
        case sonne = "Sonne", mond = "Mond", stern = "Stern"
    }
    public enum Phase: Sendable { case ergänzen, selbst, fertig }
    public enum Befund: Sendable { case offen, mitte, schluss, beides, passt }

    public let vorbild: [Zeichen]
    public private(set) var plan: [Zeichen]
    public private(set) var phase = Phase.ergänzen
    public private(set) var befund = Befund.offen
    public private(set) var tipps = 0

    public init() {
        vorbild = [.sonne, .mond, .sonne]
        plan = [.sonne]
    }

    public init?(anfang: Zeichen, mitte: Zeichen) {
        guard anfang != mitte else { return nil }
        vorbild = [anfang, mitte, anfang]
        plan = [anfang]
    }

    public var darfZurück: Bool { phase != .fertig && plan.count > (phase == .ergänzen ? 1 : 0) }
    public var darfWählen: Bool { phase != .fertig && plan.count < 3 }
    public var darfPrüfen: Bool { phase != .fertig && plan.count == 3 && befund == .offen }
    public var darfHelfen: Bool { phase != .fertig && befund != .passt && tipps < 2 }

    public mutating func wählen(_ zeichen: Zeichen) {
        guard darfWählen else { return }
        plan.append(zeichen)
        befund = .offen
    }

    public mutating func zurück() {
        guard darfZurück else { return }
        plan.removeLast()
        befund = .offen
    }

    public mutating func prüfen() {
        guard darfPrüfen else { return }
        switch (plan[0] == plan[1], plan[0] != plan[2]) {
        case (true, true): befund = .beides
        case (true, false): befund = .mitte
        case (false, true): befund = .schluss
        case (false, false): befund = .passt
        }
    }

    public mutating func helfen() {
        if darfHelfen { tipps += 1 }
    }

    public mutating func weiter() {
        guard befund == .passt, phase != .fertig else { return }
        tipps = 0
        if phase == .ergänzen {
            phase = .selbst
            plan.removeAll()
            befund = .offen
        } else {
            phase = .fertig
        }
    }

    public var titel: String {
        switch phase {
        case .ergänzen: "Ergänze die Reihe"
        case .selbst: "Deine eigene Reihe"
        case .fertig: "Vom Himmel zu den Händen"
        }
    }

    public var auftrag: String {
        switch phase {
        case .ergänzen:
            "Ich lege zuerst das Bild «\(vorbild[0].rawValue)». In die Mitte kommt «\(vorbild[1].rawValue)». Am Schluss liegt wieder «\(vorbild[0].rawValue)». Dein Anfang ist schon da. Auch eine andere Mitte kann passen."
        case .selbst:
            "Wähle jetzt alle drei Bilder selbst. Anfang und Ende sind gleich. Die Mitte ist anders."
        case .fertig:
            "Wie sieht das Muster mit Handzeichen aus? Denk dir einen Gruss aus. Du kannst die Zeichen einfach antippen."
        }
    }

    public var hinweis: String? {
        guard tipps >= 1 else { return nil }
        return "Schau zuerst nur auf die beiden äusseren Plätze. Welche Bilder sollen dort stehen?"
    }

    public var bildhilfe: String? {
        guard tipps >= 2 else { return nil }
        return "Stell dir einen Zug vor. Vorne und hinten ist je eine rote Lok. Dazwischen ist ein Wagen. Welche zwei Bilder spielen die Loks?"
    }

    public var rückmeldung: String {
        switch befund {
        case .offen:
            plan.count == 3 ? "Alle Plätze sind besetzt. Prüfe deine Reihe." : "Wähle Bild \(plan.count + 1)."
        case .mitte:
            "Aussen passt es. In der Mitte steht dasselbe Bild. Nimm zwei Bilder zurück und wähle eine andere Mitte."
        case .schluss:
            "Die Mitte ist anders als der Anfang. Vergleiche das letzte Bild mit dem ersten. Nimm das letzte Bild zurück."
        case .beides:
            "Die Mitte ist wie der Anfang. Der Schluss ist anders. Nimm zwei Bilder zurück. Tausche die Mitte und hol das erste Bild am Schluss zurück."
        case .passt:
            "Deine Reihe passt zum Muster. Die äusseren Bilder sind gleich und die Mitte ist anders."
        }
    }

    public var hörtext: String {
        var teile = [titel + "."]
        if phase == .ergänzen {
            teile.append("Mein Beispiel. " + vorbild.map(\.rawValue).joined(separator: ", ") + ".")
        }
        teile.append(auftrag)
        if !plan.isEmpty {
            teile.append("Deine Reihe. " + plan.map(\.rawValue).joined(separator: ", ") + ".")
        }
        teile.append(rückmeldung)
        if let hinweis { teile.append(hinweis) }
        if let bildhilfe { teile.append(bildhilfe) }
        return teile.joined(separator: " ")
    }
}

extension Praxisprobe {
    public static let auftrag = "Grüsse von Gipfel zu Gipfel! Das erste und das letzte Zeichen sind gleich. In der Mitte kommt ein anderes."
    public static let versuch = "Bleib bequem sitzen. Zeige die drei Zeichen langsam mit einer Hand. Oder stell dir die Folge vor."
    public static let grenze = "Ich sehe nur deinen Plan. Deine Hände kann ich nicht sehen."

    public var planhinweis: String {
        switch pruefung {
        case .offen:
            switch plan.count {
            case 0: "Wähle das erste Zeichen. Du kannst ein Zeichen mehrmals wählen."
            case 1: "Wähle das zweite Zeichen."
            case 2: "Wähle das dritte Zeichen."
            default: "Drei Zeichen sind gewählt. Prüfe deinen Plan."
            }
        case .gleicheMitte:
            "Drei gleiche Zeichen! Nimm zwei zurück und wähle für die Mitte ein anderes."
        case .andererSchluss:
            plan[0] == plan[1]
                ? "Die Mitte ist wie der Anfang. Der Schluss ist anders. Nimm zwei Zeichen zurück. Ändere die Mitte und wiederhole am Schluss das erste Zeichen."
                : "Vergleiche Anfang und Schluss. Nimm das letzte Zeichen zurück und wähle das erste noch einmal."
        case .passend:
            "Dein Plan passt. Anfang und Schluss sind gleich. Die Mitte ist anders."
        }
    }

    public var planansage: String {
        var teile = [Self.auftrag]
        if !plan.isEmpty { teile.append("Dein Plan. " + plan.map(\.titel).joined(separator: ", ") + ".") }
        teile.append(planhinweis)
        switch schritt {
        case .planen:
            teile.append("Beim Stern kannst du das Muster mit Bildern üben.")
        case .ausprobieren:
            teile += [Self.versuch, Self.grenze, "Du kannst auch ohne Notiz beenden."]
        case .fertig:
            teile += [Self.grenze, "Runde beendet."]
        }
        return teile.joined(separator: " ")
    }
}

extension Praxisprobe.Zeichen {
    public var titel: String {
        switch self {
        case .hand: "Offene Hand"
        case .faust: "Faust"
        case .daumen: "Daumen hoch"
        }
    }
}
