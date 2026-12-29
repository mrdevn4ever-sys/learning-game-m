import Foundation

/// Nur eine Reihenfolge im Aufgabenmodell. Weder Aufnahmen noch
/// eine Messung der sportlichen Fertigkeit werden dafür gebraucht.
public struct Bewegungsfolge: Equatable, Sendable {
    public static let anleitung = "Ordne die drei Karten. Wähle zuerst, was am Anfang passiert."

    public enum Angabe: String, Codable, CaseIterable, Sendable {
        case vorgestellt, begleitet
        public var text: String {
            switch self {
            case .vorgestellt: "Ich habe mir die Bewegung vorgestellt."
            case .begleitet: "Ich habe das im begleiteten Unterricht ausprobiert."
            }
        }
    }

    public enum Schritt: Codable, Equatable, Sendable {
        case legen(Int), zurück, leeren, prüfen, verbessern, auslassen, angeben(Angabe?)
    }

    public struct Vergleich: Equatable, Sendable {
        public let karten: [String]
        public let hilfen: Int
        public let abweichung: Int?
        public var passt: Bool { abweichung == nil }
        public var zusammenfassung: String {
            let ergebnis = abweichung.map { "Anders ab Platz \($0 + 1)" } ?? "Reihenfolge passt"
            return karten.joined(separator: " → ") + ". " + ergebnis + ". Zuvor geöffnete Hilfen · \(hilfen)."
        }
    }

    public let angebot: [String]
    private let lösung: [Int]
    public private(set) var gelegt: [Int] = []
    public private(set) var erster: Vergleich?
    public private(set) var letzter: Vergleich?
    public private(set) var anzahl = 0
    public private(set) var ausgelassen = false
    public private(set) var angabe: Angabe?
    public private(set) var bearbeitet = false
    public var fertig: Bool { ausgelassen || (!bearbeitet && letzter != nil) }
    public var wiederholen: Bool { erster?.passt != true || ausgelassen }
    public var ausführungBeobachtet: Bool { false }

    init?(_ station: Lernstation, versuch: Int) {
        guard station.sportplanung, let folge = station.folge, folge.count == 3, versuch > 0 else { return nil }
        // Abfolge über Neustarts stabil. Ein Folgeversuch verwendet eine andere Anzeige.
        let reihen = [[1, 2, 0], [0, 2, 1], [2, 0, 1], [1, 0, 2], [2, 1, 0], [0, 1, 2]]
        let seed = station.code.utf8.reduce(0) { ($0 * 31 + Int($1)) % reihen.count }
        let zeile = reihen[(seed + (versuch - 1) % reihen.count) % reihen.count]
        angebot = zeile.map { folge[$0] }
        lösung = zeile
    }

    public var entwurf: [String] { gelegt.map { angebot[$0] } }
    public var rückmeldung: String? {
        if ausgelassen { return "Du gehst ohne weiteren Vergleich zur Frage." }
        guard !bearbeitet, let letzter else { return nil }
        guard let stelle = letzter.abweichung else {
            return "Alle drei Karten passen zum Auftrag. Was würde sich ändern, wenn du die letzten beiden vertauschst?"
        }
        let karte = letzter.karten[stelle]
        if stelle == 0 {
            return "Du beginnst mit «\(karte)». Was muss laut Auftrag davor geschehen? Prüfe den Anfang."
        }
        return "Der Anfang passt. Du hast «\(karte)» an zweiter Stelle gelegt. Vergleiche die beiden letzten Karten mit dem Auftrag."
    }

    mutating func anwenden(_ schritt: Schritt, hilfen: Int) -> Bool {
        let offen = !fertig
        switch schritt {
        case .legen(let i) where offen && angebot.indices.contains(i) && !gelegt.contains(i):
            gelegt.append(i)
        case .zurück where offen && !gelegt.isEmpty:
            gelegt.removeLast()
        case .leeren where offen && !gelegt.isEmpty:
            gelegt.removeAll()
        case .prüfen where offen && gelegt.count == 3:
            let stelle = gelegt.indices.first { lösung[gelegt[$0]] != $0 }
            let v = Vergleich(karten: entwurf, hilfen: hilfen, abweichung: stelle)
            if erster == nil { erster = v }
            anzahl += 1
            letzter = v
            bearbeitet = false
        case .verbessern where !ausgelassen && !bearbeitet && letzter?.passt == false:
            // Den passenden Anfang behalten. Keine Karte wird automatisch hinzugefügt.
            guard let stelle = letzter?.abweichung else { return false }
            gelegt = Array(gelegt.prefix(stelle))
            bearbeitet = true
        case .auslassen where offen:
            ausgelassen = true
        case .angeben(let a) where angabe != a:
            angabe = a
        default: return false
        }
        return true
    }

    public var bericht: String {
        var s = ["Planvergleiche · \(anzahl)."]
        if let erster { s.append("Erster Plan · " + erster.zusammenfassung) }
        if anzahl > 1, let letzter { s.append("Letzter Plan · " + letzter.zusammenfassung) }
        if ausgelassen { s.append("Planung ohne weiteren Vergleich verlassen.") }
        if let angabe { s.append("Eigene Angabe · " + angabe.text) }
        else { s.append("Keine Angabe zur Ausführung.") }
        s.append("Die Bewegung wurde nicht beobachtet.")
        return s.joined(separator: " ")
    }
}

public extension Lernstation {
    var sportplanung: Bool { fach == .sport }
    var planhinweis: String {
        switch code.split(separator: ".").dropFirst().first {
        case "2": "Nur ein Plan. Turngeräte benutzt du ausschliesslich mit der zuständigen Lehrperson."
        case "5": "Bleib am Bildschirm. Die Fahrt gehört in den begleiteten Unterricht mit passender Ausrüstung."
        case "6": "Bleib am Bildschirm. Am und im Wasser brauchst du eine fachkundige Aufsicht. Lege das Gerät nicht ans Wasser."
        default: "Plane am Bildschirm. Für die Bewegung im Unterricht fragst du deine Lehrperson."
        }
    }
}
