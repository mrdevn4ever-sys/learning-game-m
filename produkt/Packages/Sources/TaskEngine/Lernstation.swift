import Foundation

/// Ein eigener Auftrag mit einer getrennten Kontrollfrage. Ein passender
/// Vergleich ist kein Nachweis über die freie oder praktische Ausführung.
public struct Lernstation: Decodable, Sendable, Identifiable, Equatable {
    public let code, titel, ziel, wissen, auftrag, tipp, schritt, beispiel: String
    public let frage, warum, wechsel, pruefen, grenze: String
    public let impuls, motiv, merkmal: String?
    public let ideen: [String]?
    public let vorwissen, befund, begriff: String?
    public let wort, sinn: String?
    public let varianten, folge: [String]?
    public let zielsprache: Bool?
    public let antworten: [String]
    public let klasse, richtig: Int
    public var id: String { "station-" + code + "-v1" }
    public var fach: Reisefach {
        switch code.prefix(4) {
        case "NMG.": .nmg
        case _ where code.hasPrefix("MI."): .informatik
        case _ where code.hasPrefix("BG."): .gestalten
        case "TTG.": .technik
        case _ where code.hasPrefix("MU."): .musik
        case _ where code.hasPrefix("BS."): .sport
        case "FS1E", "FS2E": .englisch
        case "FS1F", "FS2F": .franzoesisch
        default: code.hasPrefix("D.") ? .deutsch : .mathematik
        }
    }
    public var kanton: Reisekanton? {
        switch code.prefix(4) {
        case "FS1E", "FS2F": .luzern
        case "FS2E", "FS1F": .bern
        default: nil
        }
    }
    public var fremdsprache: Bool { kanton != nil }
    public func passt(in ort: Reisekanton) -> Bool { kanton == nil || kanton == ort }
    public var hörtext: Bool { code.hasPrefix("D.1.") || (fremdsprache && code.dropFirst(4).hasPrefix(".1.")) }
    public var aufbau: String { String(code.prefix(upTo: code.lastIndex(of: ".") ?? code.endIndex)) }
    public var forschen: Bool { fach == .nmg || fach == .informatik }
    public var strang: String { String(code.dropLast()) }
    public var musikstation: Bool { fach == .musik }
    public var werkstation: Bool { fach == .gestalten || fach == .technik }
    public var werkhinweis: String {
        "Besprich Material und Aufgabe mit einer erwachsenen Person. Benutze Werkzeuge und Geräte nur mit der Lehrperson. Eine Idee auf dem Papier ist auch möglich."
    }
    public var bereich: String {
        if werkstation {
            switch code.split(separator: ".").dropFirst().first {
            case "1": return "Wahrnehmung und Kommunikation"
            case "2": return "Prozesse und Produkte"
            default: return "Kontexte und Orientierung"
            }
        }
        if musikstation {
            switch code.dropFirst(3).first {
            case "1": return "Singen und Sprechen"
            case "2": return "Hören und sich orientieren"
            case "3": return "Bewegen und Tanzen"
            case "4": return "Musizieren"
            case "5": return "Musik gestalten"
            default: return "Musik verstehen"
            }
        }
        if sportplanung {
            switch code.dropFirst(3).first {
            case "1": return "Laufen, Springen, Werfen"
            case "2": return "Bewegen an Geräten"
            case "3": return "Darstellen und Tanzen"
            case "4": return "Spielen"
            case "5": return "Gleiten, Rollen, Fahren"
            default: return "Bewegen im Wasser"
            }
        }
        if fach == .informatik {
            if code.hasPrefix("MI.1.") { return "Medien verstehen" }
            return code.hasPrefix("MI.2.1.") ? "Daten ordnen" : "Lösungswege vergleichen"
        }
        if forschen {
            switch code.dropFirst(4).prefix(while: { $0 != "." }) {
            case "1": return "Körper und Identität"
            case "2": return "Tiere, Pflanzen und Lebensräume"
            case "3": return "Stoffe, Energie und Bewegung"
            case "4": return "Sinne und Naturphänomene"
            case "5": return "Technik im Alltag"
            case "6": return "Arbeit, Handel und Konsum"
            case "7": return "Lebensweisen und Begegnungen"
            case "8": return "Orte und Orientierung"
            case "9": return "Zeit und Geschichte"
            case "10": return "Gemeinschaft und Mitbestimmung"
            case "11": return "Werte und offene Fragen"
            default: return "Religionen und Weltanschauungen"
            }
        }
        if fremdsprache {
            switch code.dropFirst(5).first {
            case "1": return "Hören"
            case "2": return "Lesen"
            case "3": return "Sprechen"
            case "4": return "Schreiben"
            case "5": return "Sprache untersuchen"
            default: return "Kulturen im Fokus"
            }
        }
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
    public static let fremd: [Self] = {
        let decoder = JSONDecoder()
        guard let en = try? decoder.decode([Self].self, from: Data(englischV1.utf8)),
              let fr = try? decoder.decode([Self].self, from: Data(franzoesischV1.utf8))
        else { return [] }
        let daten = en + fr
        guard daten.count == 201, Set(daten.map(\.code)).count == daten.count,
              daten.allSatisfy({ s in
                  s.kanton?.fächer(stufe: s.klasse).contains(s.fach) == true &&
                  s.impuls?.isEmpty == false && s.wort?.isEmpty == false && s.sinn?.isEmpty == false &&
                  s.antworten.count == 2 && s.antworten.indices.contains(s.richtig) && !s.zahlenfrage &&
                  s.zielsprache != nil && s.varianten != nil
              }) else { return [] }
        return daten
    }()
    public static let natur: [Self] = {
        var daten = [Self]()
        for text in [natur1, natur2, natur3, natur4] {
            guard let teil = try? JSONDecoder().decode([Self].self, from: Data(text.utf8)) else { return [] }
            daten += teil
        }
        guard daten.count == 304, Set(daten.map(\.code)).count == daten.count,
              daten.allSatisfy({ s in
                  s.forschen && (1...6).contains(s.klasse) && s.impuls?.isEmpty == false &&
                  s.vorwissen?.isEmpty == false && s.befund?.isEmpty == false && s.begriff?.isEmpty == false &&
                  s.antworten.count == 2 && s.antworten.indices.contains(s.richtig) && !s.zahlenfrage &&
                  s.eindeutigeSachantworten
              }) else { return [] }
        return daten
    }()

    public static let bewegung: [Self] = {
        var daten = [Self]()
        for text in [sport1, sport2, sport3] {
            guard let teil = try? JSONDecoder().decode([Self].self, from: Data(text.utf8)) else { return [] }
            daten += teil
        }
        guard daten.count == 150, Set(daten.map(\.code)).count == daten.count,
              daten.allSatisfy({ s in
                  guard let folge = s.folge, folge.count == 3, Set(folge).count == 3 else { return false }
                  return s.sportplanung && (1...6).contains(s.klasse) && s.begriff?.isEmpty == false &&
                      folge.allSatisfy { !$0.isEmpty && $0.count <= 64 } && s.antworten.count == 2 &&
                      s.antworten.indices.contains(s.richtig) && !s.zahlenfrage && s.eindeutigeSachantworten
              }) else { return [] }
        return daten
    }()

    public static let musik: [Self] = {
        var daten = [Self]()
        for text in [musik1, musik2, musik3] {
            guard let teil = try? JSONDecoder().decode([Self].self, from: Data(text.utf8)) else { return [] }
            daten += teil
        }
        guard daten.count == 110, Set(daten.map(\.code)).count == daten.count,
              Set(daten.compactMap(\.motiv)).count == daten.count,
              daten.allSatisfy({ s in
                  guard let motiv = s.motiv, Klangraster(motiv: motiv, versuch: 1) != nil else { return false }
                  return s.musikstation && (1...6).contains(s.klasse) && s.begriff?.isEmpty == false &&
                      s.antworten.count == 2 && s.antworten.indices.contains(s.richtig) &&
                      !s.zahlenfrage && s.eindeutigeSachantworten
              }) else { return [] }
        return daten
    }()

    public static let gestaltung: [Self] = {
        var daten = [Self]()
        for text in [gestalten1, gestalten2, gestalten3] {
            guard let teil = try? JSONDecoder().decode([Self].self, from: Data(text.utf8)) else { return [] }
            daten += teil
        }
        guard daten.count == 95, daten.filter({ $0.fach == .gestalten }).count == 54,
              Set(daten.map(\.code)).count == daten.count,
              daten.allSatisfy({ s in
                  guard let ideen = s.ideen, ideen.count == 2, Set(ideen).count == 2,
                        ideen.allSatisfy({ !$0.isEmpty && $0.count <= 112 }),
                        s.merkmal?.hasSuffix("?") == true else { return false }
                  return s.werkstation && (1...6).contains(s.klasse) && s.begriff?.isEmpty == false &&
                      s.antworten.count == 2 && s.antworten.indices.contains(s.richtig) &&
                      !s.zahlenfrage && s.eindeutigeSachantworten
              }) else { return [] }
        return daten
    }()

    /// Eigene Aufgaben zu früheren redaktionellen Verweisen und drei
    /// zusätzliche Medienaufträge. Die ursprünglichen IDs bleiben erhalten.
    public static let zusatz: [Self] = {
        var daten = [Self]()
        for text in [ergänzung1, ergänzung2, ergänzung3, ergänzung4] {
            guard let teil = try? JSONDecoder().decode([Self].self, from: Data(text.utf8)) else { return [] }
            daten += teil
        }
        guard daten.count == 88, Set(daten.map(\.code)).count == daten.count,
              daten.allSatisfy({ $0.gültigerZusatz }) else { return [] }
        return daten
    }()

    private var gültigerZusatz: Bool {
        guard (1...6).contains(klasse), antworten.count == 2, antworten.indices.contains(richtig),
              antworten[0] != antworten[1], Self.bisher(code) == nil else { return false }
        if fach == .mathematik {
            guard code.hasPrefix("MA.") else { return false }
            let zahlen = antworten.compactMap(Self.zahl)
            return zahlen.isEmpty || (zahlen.count == 2 && zahlen[0] != zahlen[1])
        }
        guard !zahlenfrage else { return false }
        if fach == .deutsch { return impuls?.isEmpty == false }
        if fremdsprache {
            return kanton?.fächer(stufe: klasse).contains(fach) == true && impuls?.isEmpty == false &&
                   wort?.isEmpty == false && sinn?.isEmpty == false && varianten != nil && zielsprache != nil
        }
        guard eindeutigeSachantworten, begriff?.isEmpty == false else { return false }
        if forschen {
            return impuls?.isEmpty == false && vorwissen?.isEmpty == false && befund?.isEmpty == false
        }
        if sportplanung {
            guard let folge else { return false }
            return folge.count == 3 && Set(folge).count == 3 && folge.allSatisfy { !$0.isEmpty && $0.count <= 64 }
        }
        if musikstation, let motiv { return Klangraster(motiv: motiv, versuch: 1) != nil }
        if werkstation, let ideen {
            return ideen.count == 2 && Set(ideen).count == 2 && merkmal?.hasSuffix("?") == true &&
                   ideen.allSatisfy { !$0.isEmpty && $0.count <= 112 }
        }
        return false
    }
    /// Stufen mit einer weiteren Lernform im Register. Die Reihenfolge
    /// aller bisherigen Stationen bleibt auch bei offenen Versuchen erhalten.
    public static let parallelangebote: [Self] = {
        var daten = [Self]()
        let quellen = [parallel1, parallel2, parallel3, parallel4, parallel5, parallel6, parallel7]
        let anzahl = [37, 24, 24, 26, 34, 26, 28]
        for (text, soll) in zip(quellen, anzahl) {
            guard let teil = try? JSONDecoder().decode([Self].self, from: Data(text.utf8)),
                  teil.count == soll else { return [] }
            daten += teil
        }
        let codes = Set(daten.map(\.code))
        guard codes.count == 199, codes.isDisjoint(with: zusatz.map(\.code)),
              daten.allSatisfy({ $0.gültigerZusatz }) else { return [] }
        return daten
    }()
    static let weitere = zusatz + parallelangebote
    public static let wortschatz = fremd + weitere.filter(\.fremdsprache)
    static let sachwissen = natur + bewegung + musik + gestaltung + weitere.filter { $0.begriff != nil }
    private static let neu = Dictionary(uniqueKeysWithValues: weitere.map { ($0.code, $0) })
    private static let ergänzungen = Dictionary(grouping: weitere, by: \.fach)
    private static let parallelcodes = Set(parallelangebote.map(\.code))
    public var ergänzt: Bool { Self.neu[code] != nil && !parallel }
    public var parallel: Bool { Self.parallelcodes.contains(code) }
    public static func liste(_ fach: Reisefach) -> [Self] {
        grundliste(fach) + (ergänzungen[fach] ?? [])
    }
    static func grundliste(_ fach: Reisefach) -> [Self] {
        switch fach {
        case .nmg: natur
        case .sport: bewegung
        case .gestalten, .technik: gestaltung.filter { $0.fach == fach }
        case .musik: musik
        case .mathematik: alle
        case .deutsch: deutsch
        case .englisch, .franzoesisch: fremd.filter { $0.fach == fach }
        default: []
        }
    }
    private static let index = Dictionary(uniqueKeysWithValues: (alle + deutsch + fremd).map { ($0.code, $0) })
    private static let nmgIndex = Dictionary(uniqueKeysWithValues: natur.map { ($0.code, $0) })
    private static let sportIndex = Dictionary(uniqueKeysWithValues: bewegung.map { ($0.code, $0) })
    private static let musikIndex = Dictionary(uniqueKeysWithValues: musik.map { ($0.code, $0) })
    private static let werkIndex = Dictionary(uniqueKeysWithValues: gestaltung.map { ($0.code, $0) })
    public static func finden(_ code: String) -> Self? {
        bisher(code) ?? neu[code]
    }
    private static func bisher(_ code: String) -> Self? {
        if code.hasPrefix("BG.") || code.hasPrefix("TTG.") { return werkIndex[code] }
        if code.hasPrefix("MU.") { return musikIndex[code] }
        if code.hasPrefix("BS.") { return sportIndex[code] }
        return code.hasPrefix("NMG.") ? nmgIndex[code] : index[code]
    }
    public static func angebot(_ ort: Reisekanton, _ klasse: Int, fach: Reisefach = .mathematik) -> [Self] {
        guard ort.fächer(stufe: klasse).contains(fach) else { return [] }
        return liste(fach).filter { $0.klasse == klasse && $0.passt(in: ort) }
    }

    public func enthält(_ suche: String) -> Bool {
        let s = suche.trimmingCharacters(in: .whitespacesAndNewlines)
        return s.isEmpty || [titel, bereich, ziel, wissen, auftrag, code, wort ?? "", sinn ?? "", begriff ?? "", vorwissen ?? ""].contains { $0.localizedStandardContains(s) }
    }

    public enum Eingabe: Codable, Equatable, Sendable {
        case wahl(Int)
        case wort(Int), umschreibung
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
    /// Apostroph und typografische Abstände vereinheitlichen. Bei Formfragen
    /// können Satzzeichen, Grossschreibung oder Akzente entscheidend sein.
    public static func schreibform(_ text: String) -> String {
        text.replacingOccurrences(of: "’", with: "'").split(whereSeparator: \.isWhitespace)
            .joined(separator: " ").replacingOccurrences(of: " ?", with: "?")
            .replacingOccurrences(of: " !", with: "!")
    }

    /// Nur bei diesen Sachfragen sind Grossschreibung, Zwischenräume
    /// und der einfache Schlusspunkt kein Lernziel. Einheiten, Akzente,
    /// Verneinungen und die Wortfolge werden nicht entfernt.
    private static func sachform(_ s: String) -> String {
        var text = schreibform(s).lowercased()
        if text.last == "." { text.removeLast() }
        return text
    }

    private var eindeutigeSachantworten: Bool {
        guard let varianten, (1...3).contains(varianten.count) else { return false }
        let formen = (antworten + varianten).map(Self.sachform)
        return Set(formen).count == formen.count && !formen.contains("") &&
            (antworten + varianten).allSatisfy { $0.utf8.count <= 600 }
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
        if forschen || sportplanung || musikstation || werkstation {
            let gesucht = Self.sachform(s)
            if let i = antworten.firstIndex(where: { Self.sachform($0) == gesucht }) { return .wort(i) }
            return varianten?.contains(where: { Self.sachform($0) == gesucht }) == true ? .umschreibung : nil
        }
        if fremdsprache {
            let gesucht = Self.schreibform(s)
            if let i = antworten.firstIndex(where: { Self.schreibform($0) == gesucht }) { return .wort(i) }
            if varianten?.contains(where: { Self.schreibform($0) == gesucht }) == true { return .umschreibung }
            return sprachform(gesucht)
        }
        guard let i = antworten.firstIndex(of: s) else { return kurzeAntwort(s) }
        return .wort(i)
    }
}

public extension Werkstattregister {
    func station(_ code: String) -> Lernstation? {
        code.hasPrefix("MA.") ? lernangebot(code) : nil
    }
    func lernangebot(_ code: String) -> Lernstation? {
        code.hasPrefix("FS") ? nil : mitSprachstation(code)
    }
    func ohneSprachbezug(_ code: String) -> Bool { ohneLaborbezug(code) && mitSprachstation(code) == nil }
    func mitSprachstation(_ code: String) -> Lernstation? {
        code.hasPrefix("NMG.") ? nil : mitForschung(code)
    }
    func ohneForschungsbezug(_ code: String) -> Bool { ohneLaborbezug(code) && mitForschung(code) == nil }
    func mitForschung(_ code: String) -> Lernstation? {
        code.hasPrefix("BS.") ? nil : mitSport(code)
    }
    func ohneSportbezug(_ code: String) -> Bool { ohneLaborbezug(code) && mitSport(code) == nil }
    func mitSport(_ code: String) -> Lernstation? {
        code.hasPrefix("MU.") ? nil : mitMusik(code)
    }
    func ohneMusikbezug(_ code: String) -> Bool { ohneLaborbezug(code) && mitMusik(code) == nil }
    func mitMusik(_ code: String) -> Lernstation? {
        code.hasPrefix("BG.") || code.hasPrefix("TTG.") ? nil : mitGestaltung(code)
    }
    func mitGestaltung(_ code: String) -> Lernstation? {
        guard let s = zuordnung(code), !s.ergänzt && !s.parallel else { return nil }
        return s
    }
    func ohneZuordnung(_ code: String) -> Bool { ohneLaborbezug(code) && zuordnung(code) == nil }
    func zuordnung(_ code: String) -> Lernstation? {
        guard let auftrag = Lernstation.finden(code), auftrag.passt(in: kanton),
              let zeile = plan.zeilen.first(where: { z in z.code == auftrag.aufbau && z.stufen.contains { z.verweis($0) == code } }),
              plan.passt(zeile.fach, zu: auftrag.fach),
              plan.stufen(zeile, zyklus: auftrag.klasse <= 2 ? 1 : 2).contains(where: { zeile.verweis($0) == code }),
              kanton.fächer(stufe: auftrag.klasse).contains(auftrag.fach) else { return nil }
        return auftrag
    }
    func ohneLernangebot(_ code: String) -> Bool { ohneLaborbezug(code) && lernangebot(code) == nil }
    func ohneStationsbezug(_ code: String) -> Bool { ohneLaborbezug(code) && station(code) == nil }
}
