import Foundation

/// Unabhängig vom Profilverlauf. Ein Stufentreffer ist ein Verweis auf eine
/// Teilhandlung und niemals eine Beurteilung oder eine absolvierte Aufgabe.
public struct Primarstufen: Decodable, Sendable {
    public struct Aufbau: Decodable, Identifiable, Sendable {
        public let code, thema, url, ausgabe: String
        public let strang: String?
        public let stufen1, stufen2: [String]
        public let grund1, grund2, orientierung: String
        public let seiten: [Int]
        public var id: String { code + "/" + (strang ?? "") }
        public var fach: String { String(code.prefix { $0 != "." }) }
        public var stufen: [String] { stufen1 + stufen2.filter { !stufen1.contains($0) } }
        public func verweis(_ stufe: String) -> String { code + "." + (strang ?? "") + stufe }
        public func marke(_ stufe: String) -> String {
            switch stufe {
            case "fachlich_nicht_vorgesehen": "keine Stufe markiert"
            case "quelle_fehlt": "Quelle offen"
            default: verweis(stufe)
            }
        }
    }

    public struct Thema: Decodable, Identifiable, Sendable {
        public let thema, grenze, url, ausgabe: String
        public let ids: [String]
        public let geschichte: Entscheidungsgeschichte.Thema?
        public var id: String { thema }
    }

    public struct Anwendung: Decodable, Identifiable, Sendable {
        public let thema, bereich, url, ausgabe: String
        public let zyklen, seiten: [Int]
        public let verweise: [String]
        public var id: String { thema }
    }

    public let zeilen: [Aufbau]
    public let bne: [Thema]
    public let anwendungen: [Anwendung]
    public struct Teilhandlung: Decodable, Identifiable, Sendable {
        public let id, taetigkeit, grenze: String
    }
    private let funde: [String: [String]]
    private let beispiele: [String: [Teilhandlung]]

    /// Zusätzliche redaktionelle Vorschläge bleiben von den ursprünglichen
    /// Registerverweisen auch bei gleichem Stufencode unterscheidbar.
    public func vorschläge(_ code: String) -> [Teilhandlung] { beispiele[code] ?? [] }

    public func ohneZuordnung(_ code: String) -> Bool {
        kennungen(code).isEmpty && vorschläge(code).isEmpty
    }
    private static let bestand = try? JSONDecoder().decode(
        [String: Self].self, from: Data(register.utf8)
    )
    public static func für(_ kanton: Reisekanton) -> Self? {
        bestand?[kanton == .luzern ? "LU" : "BE"]
    }

    public func kennungen(_ code: String) -> [String] { funde[code] ?? [] }

    public struct Verweisgruppe: Identifiable, Sendable {
        public let id, titel: String
        public let kennungen: [String]
    }

    /// Bereich, ganze Kompetenz und Vorgriff erscheinen einmal, ausserhalb
    /// der einzelnen Aufbauten. Der Filter betrifft die Klassenempfehlung.
    public func allgemein(fach: Reisefach, zyklus: Int?, suche: String = "") -> [Verweisgruppe] {
        let text = suche.trimmingCharacters(in: .whitespacesAndNewlines)
        let codes = Set(zeilen.filter { passt($0.fach, zu: fach) }.map(\.code))
        var gruppen: [Verweisgruppe] = []
        for (key, ids) in funde {
            let titel: String
            if key == "vorgriff" && fach == .mathematik {
                titel = "Vorgriff · MA.3.A.3.h · Massstab im dritten Zyklus"
            } else if codes.contains(key) {
                titel = "Kompetenz · " + key
            } else if codes.contains(where: { $0.hasPrefix(key + ".") }) {
                titel = "Bereich · " + key
            } else if fach == .bne && key == "thematisch" {
                titel = "Ohne eindeutigen Bezug zu einem der sieben Themen"
            } else {
                continue
            }
            let ziele = ids.filter { id in
                if fach == .bne && bne.contains(where: { $0.ids.contains(id) }) { return false }
                guard let feld = id.split(separator: "-").dropFirst().first, let klasse = Int(feld),
                      zyklus == nil || zyklus == (klasse <= 2 ? 1 : 2) else { return false }
                if text.isEmpty || codePasst(key, text) { return true }
                if text.contains(".") && text.first?.isLetter == true {
                    return key == "vorgriff" && codePasst("MA.3.A.3.h", text)
                }
                return titel.localizedStandardContains(text) || id.localizedStandardContains(text)
            }
            if !ziele.isEmpty { gruppen.append(.init(id: key, titel: titel, kennungen: ziele)) }
        }
        return gruppen.sorted { $0.id.localizedStandardCompare($1.id) == .orderedAscending }
    }

    private func codePasst(_ code: String, _ suche: String) -> Bool {
        let teil = suche.uppercased()
        if teil.contains(".") && teil.first?.isLetter == true {
            let c = code.uppercased()
            return c == teil || c.hasPrefix(teil.hasSuffix(".") ? teil : teil + ".")
        }
        return code.localizedCaseInsensitiveContains(suche)
    }

    public func aufbauten(fach: Reisefach, zyklus: Int?, nurLücken: Bool, suche: String = "") -> [Aufbau] {
        let suchtext = suche.trimmingCharacters(in: .whitespacesAndNewlines)
        return zeilen.filter { z in
            guard passt(z.fach, zu: fach) else { return false }
            let auswahl = stufen(z, zyklus: zyklus)
            guard !auswahl.isEmpty else { return false }
            let themaPasst = suchtext.isEmpty || z.thema.localizedStandardContains(suchtext)
                || codePasst(z.code, suchtext)
            return auswahl.contains { b in
                let key = z.verweis(b)
                return (!nurLücken || ohneZuordnung(key))
                    && (themaPasst || codePasst(key, suchtext))
            }
        }
    }

    public func stufen(_ zeile: Aufbau, zyklus: Int?) -> [String] {
        switch zyklus {
        case 1: zeile.stufen1
        case 2: zeile.stufen2
        case nil: zeile.stufen
        default: []
        }
    }

    private func passt(_ präfix: String, zu fach: Reisefach) -> Bool {
        switch fach {
        case .mathematik: präfix == "MA"
        case .deutsch: präfix == "D"
        case .englisch: präfix == "FS1E" || präfix == "FS2E"
        case .franzoesisch: präfix == "FS1F" || präfix == "FS2F"
        case .nmg: präfix == "NMG"
        case .informatik: präfix == "MI"
        case .musik: präfix == "MU"
        case .gestalten: präfix == "BG"
        case .technik: präfix == "TTG"
        case .sport: präfix == "BS"
        case .bne: false
        }
    }
}
