import Foundation

/// Ein eigener Auftrag mit einer getrennten Kontrollfrage. Ein passender
/// Vergleich ist kein Nachweis über die freie oder praktische Ausführung.
public struct Lernstation: Decodable, Sendable, Identifiable, Equatable {
    public let code, titel, ziel, wissen, auftrag, tipp, schritt, beispiel: String
    public let frage, warum, wechsel, pruefen, grenze: String
    public let impuls: String?
    public let antworten: [String]
    public let klasse, richtig: Int
    public var id: String { "station-" + code + "-v1" }
    public var fach: Reisefach { code.hasPrefix("D.") ? .deutsch : .mathematik }
    public var hörtext: Bool { code.hasPrefix("D.1.") }
    public var aufbau: String { String(code.dropLast(2)) }
    public var bereich: String {
        if fach == .deutsch {
            switch code.prefix(3) {
            case "D.1": return "Hören"
            case "D.2": return "Lesen"
            case "D.3": return "Sprechen"
            case "D.4": return "Schreiben"
            case "D.5": return "Sprache untersuchen"
            default: return "Literatur"
            }
        }
        return switch code.prefix(4) {
        case "MA.1": "Zahlen und Variablen"
        case "MA.2": "Form und Raum"
        default: "Grössen, Daten und Zufall"
        }
    }

    public static let alle: [Self] = {
        guard let daten = try? JSONDecoder().decode([Self].self, from: Data(mathematikV1.utf8)),
              daten.count == 144, Set(daten.map(\.code)).count == daten.count,
              daten.allSatisfy({ a in
                  a.code.hasPrefix("MA.") && (1...6).contains(a.klasse)
                    && a.antworten.count == 2 && Set(a.antworten).count == 2
                    && a.antworten.indices.contains(a.richtig)
              }) else { return [] }
        return daten
    }()
    public static let deutsch: [Self] = {
        guard let daten = try? JSONDecoder().decode([Self].self, from: Data(deutschV1.utf8)),
              daten.count == 114, Set(daten.map(\.code)).count == daten.count,
              daten.allSatisfy({ a in
                  a.fach == .deutsch && (1...6).contains(a.klasse)
                    && a.impuls?.isEmpty == false && a.antworten.count == 2 && Set(a.antworten).count == 2
                    && a.antworten.indices.contains(a.richtig) && !a.zahlenfrage
              }) else { return [] }
        return daten
    }()
    private static let index = Dictionary(uniqueKeysWithValues: (alle + deutsch).map { ($0.code, $0) })
    public static func finden(_ code: String) -> Self? { index[code] }
    public static func angebot(_ ort: Reisekanton, _ klasse: Int, fach: Reisefach = .mathematik) -> [Self] {
        guard ort.fächer(stufe: klasse).contains(fach) else { return [] }
        let liste = fach == .deutsch ? deutsch : alle
        return liste.filter { $0.klasse == klasse && $0.fach == fach }
    }

    public func enthält(_ suche: String) -> Bool {
        let s = suche.trimmingCharacters(in: .whitespacesAndNewlines)
        return s.isEmpty || [titel, bereich, ziel, wissen, auftrag, code].contains { $0.localizedStandardContains(s) }
    }

    public enum Eingabe: Codable, Equatable, Sendable {
        case wahl(Int)
        case wort(Int)
        case zahl(Treffer)
        public enum Treffer: String, Equatable, Codable, Sendable { case passend, gegenwert, anderer }
    }

    /// Vollständig gelesene, begrenzte Festkommazahlen. Zum Vergleich auf
    /// Millionstel skalieren. Kein Entfernen von Einheiten oder Resten.
    static func zahl(_ eingabe: String) -> Int64? {
        guard eingabe.utf8.count <= 72 else { return nil }
        var s = eingabe.trimmingCharacters(in: .whitespaces)
        let negativ = s.hasPrefix("-") || s.hasPrefix("−")
        if negativ || s.hasPrefix("+") { s.removeFirst() }
        let teile = s.split(omittingEmptySubsequences: false) { $0 == "." || $0 == "," }
        guard (1...2).contains(teile.count) else { return nil }
        let trennung = "'’ \u{00a0}\u{202f}\u{2009}"
        let ganz = teile[0].split(omittingEmptySubsequences: false) { trennung.contains($0) }
        guard let erste = ganz.first, !erste.isEmpty,
              ganz.count == 1 || (erste.utf8.count <= 3 && ganz.dropFirst().allSatisfy({ $0.utf8.count == 3 })),
              Set(teile[0].filter { trennung.contains($0) }).count <= 1 else { return nil }
        let ziffern = ganz.joined()
        let rest = teile.count == 2 ? String(teile[1]) : ""
        guard ziffern.utf8.count <= 12, ziffern.utf8.allSatisfy({ (48...57).contains($0) }),
              teile.count == 1 || (1...6).contains(rest.utf8.count),
              rest.utf8.allSatisfy({ (48...57).contains($0) }),
              let n = Int64(ziffern + rest + String(repeating: "0", count: 6 - rest.utf8.count)) else { return nil }
        return negativ ? -n : n
    }
    public var zahlenfrage: Bool {
        guard let a = Self.zahl(antworten[0]), let b = Self.zahl(antworten[1]) else { return false }
        return a != b
    }
    public func lesen(_ text: String) -> Eingabe? {
        guard text.utf8.count <= 600 else { return nil }
        if zahlenfrage {
            guard let zahl = Self.zahl(text) else { return nil }
            if zahl == Self.zahl(antworten[richtig]) { return .zahl(.passend) }
            if zahl == Self.zahl(antworten[1 - richtig]) { return .zahl(.gegenwert) }
            return .zahl(.anderer)
        }
        let s = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let i = antworten.firstIndex(of: s) else { return nil }
        return .wort(i)
    }
}

public extension Werkstattregister {
    func station(_ code: String) -> Lernstation? {
        code.hasPrefix("MA.") ? lernangebot(code) : nil
    }
    func lernangebot(_ code: String) -> Lernstation? {
        guard let auftrag = Lernstation.finden(code),
              let zeile = plan.zeilen.first(where: { $0.code == auftrag.aufbau }),
              plan.passt(zeile.fach, zu: auftrag.fach),
              plan.stufen(zeile, zyklus: auftrag.klasse <= 2 ? 1 : 2).contains(where: { zeile.verweis($0) == code }),
              kanton.fächer(stufe: auftrag.klasse).contains(auftrag.fach) else { return nil }
        return auftrag
    }
    func ohneLernangebot(_ code: String) -> Bool { ohneLaborbezug(code) && lernangebot(code) == nil }
    func ohneStationsbezug(_ code: String) -> Bool { ohneLaborbezug(code) && station(code) == nil }
}
