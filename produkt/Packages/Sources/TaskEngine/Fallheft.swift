import Foundation

/// Beide Fassungen liegen mit je sechs festen Spalten im App-Paket.
/// Das Heft speichert nur vordefinierte Schritte und Zeiten.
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

    public enum Form: String, Codable, Sendable {
        case ausgang, wechsel
    }

    static let wechsel: [String: Fallprobe] = {
        guard let f = katalog(Fallwechsel.v2), Set(f.keys) == Set(alle.keys),
              Set(f.values.map(\.frage)).isDisjoint(with: alle.values.map(\.frage))
        else { return [:] }
        return f
    }()

    public static func finden(_ code: String, form: Form = .ausgang) -> Self? {
        form == .ausgang ? alle[code] : wechsel[code]
    }
}

public struct Fallheft: Equatable, Sendable {
    public typealias ID = Stationsjournal.Kennung
    public enum Zug: Codable, Equatable, Sendable {
        // Der ursprüngliche Zug bleibt unabhängig von den neu hinzugekommenen Fällen.
        case beginnen(vertauscht: Bool)
        case öffnenV2(Fallprobe.Form, vertauscht: Bool)
        case vergleichenV2
        case unsicherV2
        case hilfe(Int)
        case prüfen(Int)
    }

    public struct Blatt: Equatable, Sendable {
        public let id: ID
        public let aufgabe: Fallprobe
        public let vertauscht: Bool
        public let beginn: Int64
        public let form: Fallprobe.Form
        public let wechselweg: Bool
        public let vergleichGesehen: Bool
        public let direkt: Bool
        public let zeitFraglich: Bool
        public let vorher: Ergebnis?

        public var hilfezahl: Int { wechselweg ? 3 : 2 }

        public var orientierung: String? {
            guard wechselweg else { return nil }
            switch vorher {
            case .unsicher: return "Du warst unsicher. Überlege zuerst, was du schon weisst. Der Tipp hilft beim Einstieg."
            case .abweichend: return "Ein anderer Fall zum selben Thema. Suche den Unterschied, bevor du dich entscheidest."
            case .mitHilfe: return "Versuche es mit dem neuen Beispiel. Du kannst dir wieder Hilfe holen."
            case .geübt, .passend: return "Kannst du die Idee auf dieses Beispiel übertragen?"
            case nil: return nil
            }
        }
        public fileprivate(set) var hilfen = 0

        public var antworten: [String] {
            vertauscht ? [aufgabe.gegenbeispiel, aufgabe.passend] : [aufgabe.passend, aufgabe.gegenbeispiel]
        }

        public var hinweise: [String] {
            guard hilfen > 0 else { return [] }
            guard hilfen >= 2, let s = Lernstation.finden(id.code) else { return [aufgabe.tipp] }
            return Array([aufgabe.tipp, s.wissen, s.beispiel].prefix(hilfen))
        }

        public var vorlesen: String {
            var teile = [aufgabe.frage, "A. " + antworten[0], "B. " + antworten[1]]
            if let orientierung { teile.insert(orientierung, at: 0) }
            if wechselweg { teile.append("Du darfst auch sagen, dass du unsicher bist.") }
            return (teile + hinweise).joined(separator: "\n")
        }
    }

    public enum Ergebnis: Equatable, Sendable {
        case unsicher, abweichend, mitHilfe, geübt, passend
    }

    public struct Beleg: Equatable, Sendable {
        public let blatt: Blatt
        public let wahl: Int?
        public let zeit: Int64
        public let ab: Int64?
        public let serie: Int
        public var passt: Bool { wahl == (blatt.vertauscht ? 1 : 0) }
        public let zeitUnklar: Bool
        public var ergebnis: Ergebnis {
            guard wahl != nil else { return .unsicher }
            guard passt else { return .abweichend }
            if blatt.hilfen > 0 || blatt.vergleichGesehen { return .mitHilfe }
            if blatt.wechselweg && (blatt.direkt || zeitUnklar) { return .geübt }
            return .passend
        }
        public var selbständig: Bool { ergebnis == .passend }
        public var antwort: String? { wahl.map { blatt.antworten[$0] } }
        public var titel: String {
            switch ergebnis {
            case .unsicher: "Du warst unsicher"
            case .abweichend: "Schau auf den Unterschied"
            case .mitHilfe: "Mit Hilfe gefunden"
            case .geübt: "Das passt beim Üben"
            case .passend: "Das passt"
            }
        }
        public var einordnung: String? {
            if wahl == nil { return "Du hast keine Antwort gewählt. Schau dir die Erklärung in Ruhe an." }
            if !passt { return "Vergleiche deine Idee mit dem Beispiel und versuche danach einen anderen Fall." }
            if blatt.vergleichGesehen { return "Der letzte Vergleich war noch frisch. Probiere es nach einer Pause noch einmal." }
            if ergebnis == .geübt && !zeitUnklar { return "Du hast schon vor deinem Termin geübt. Die Pause wird dadurch nicht länger." }
            return nil
        }
        public var vergleich: String {
            var text = [titel]
            if let antwort { text += ["Deine Wahl", antwort] }
            if !passt { text += [wahl == nil ? "Das passt zur Frage" : "Passender ist", blatt.aufgabe.passend] }
            text.append(blatt.aufgabe.erklärung)
            if let einordnung { text.append(einordnung) }
            return text.joined(separator: "\n")
        }
    }

    public enum Stand: Equatable, Sendable {
        case neu, offen, zeitUnklar, warten(Int64), fällig
    }

    private var arbeiten = [Reisekanton: [String: Blatt]]()
    private var letzte = [Reisekanton: [String: Int]]()
    public private(set) var belege = [Beleg]()
    private var letzteZeit: Int64 = 0
    private var rückblicke = [ID: Int64]()
    public private(set) var vergleichsnummer = 0

    public func nachgelesen(_ id: ID) -> Int64? { rückblicke[id] }

    public func nächsteForm(_ k: Reisekanton, _ code: String) -> Fallprobe.Form {
        if let b = blatt(k, code) { return b.form }
        return letzter(k, code)?.blatt.form == .ausgang ? .wechsel : .ausgang
    }

    public func vorschau(_ k: Reisekanton, _ code: String) -> Fallprobe? {
        Fallprobe.finden(code, form: nächsteForm(k, code))
    }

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
            return öffnen(id, .ausgang, tausch, zeit, wechselweg: false)
        case .öffnenV2(let form, let tausch):
            guard nächsteForm(k, c) == form else { return false }
            return öffnen(id, form, tausch, zeit, wechselweg: true)
        case .vergleichenV2:
            guard blatt(k, c) == nil, letzter(k, c)?.blatt.id == id else { return false }
            rückblicke[id] = max(zeit, rückblicke[id] ?? 0)
            vergleichsnummer += 1
        case .hilfe(let n):
            guard var b = blatt(k, c), b.id == id, n == b.hilfen + 1, n <= b.hilfezahl else { return false }
            b.hilfen = n
            arbeiten[k, default: [:]][c] = b
        case .prüfen(let n):
            guard let b = blatt(k, c), b.id == id, b.antworten.indices.contains(n) else { return false }
            abschliessen(b, n, zeit)
        case .unsicherV2:
            guard let b = blatt(k, c), b.id == id, b.wechselweg else { return false }
            abschliessen(b, nil, zeit)
        }
        return true
    }

    private mutating func öffnen(_ id: ID, _ form: Fallprobe.Form, _ tausch: Bool, _ zeit: Int64, wechselweg: Bool) -> Bool {
        let k = id.kanton, c = id.code
        guard blatt(k, c) == nil, nächste(k, c) == id, let f = Fallprobe.finden(c, form: form) else { return false }
        let alt = letzter(k, c)
        // Alte Startschritte müssen beim erneuten Abspielen genau ihre damalige Aufgabe öffnen.
        if !wechselweg, alt?.blatt.wechselweg == true { return false }
        let gelesen = alt.flatMap { rückblicke[$0.blatt.id] }
        let frisch = gelesen.map { zeit < $0 + 86_400 } ?? false
        let früh = (alt?.ab ?? 0) > zeit
        let unklar = zeit == 0 || zeit < letzteZeit
        arbeiten[k, default: [:]][c] = Blatt(id: id, aufgabe: f, vertauscht: tausch, beginn: zeit,
            form: form, wechselweg: wechselweg, vergleichGesehen: wechselweg && frisch,
            direkt: früh, zeitFraglich: wechselweg && unklar, vorher: alt?.ergebnis)
        if let alt { rückblicke[alt.blatt.id] = nil }
        return true
    }

    private mutating func abschliessen(_ b: Blatt, _ n: Int?, _ zeit: Int64) {
        let k = b.id.kanton, c = b.id.code
        let alt = letzter(k, c)
        let sicher = zeit > 0 && zeit >= letzteZeit && b.beginn > 0 && zeit >= b.beginn && !b.zeitFraglich
        let ohne = n == (b.vertauscht ? 1 : 0) && b.hilfen == 0 && !b.vergleichGesehen
        let folge = sicher && ohne ? min(3, (alt?.serie ?? 0) + (b.direkt ? 0 : 1)) : 0
        let tage: [Int64] = [1, 3, 7, 14]
        let geplant = zeit + tage[folge] * 86_400
        let ab = b.direkt ? min(alt?.ab ?? geplant, geplant) : geplant
        let termin: Int64? = sicher && ab <= 253_402_300_799 ? ab : nil
        letzte[k, default: [:]][c] = belege.count
        belege.append(Beleg(blatt: b, wahl: n, zeit: zeit, ab: termin, serie: folge, zeitUnklar: termin == nil))
        arbeiten[k]?[c] = nil
    }
}

enum Fallwechsel {
    static let v2 = [musik, natur, kunst, sport].joined(separator: "\n")
}

enum Falltexte {
    static let v1 = [musik, natur, kunst, sport].joined(separator: "\n")
}
