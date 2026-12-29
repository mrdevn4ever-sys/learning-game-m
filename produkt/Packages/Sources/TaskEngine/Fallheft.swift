import Foundation

/// Beide Fassungen liegen mit je sechs festen Spalten im App-Paket.
/// Das Heft speichert nur vordefinierte Schritte und Zeiten.
public struct Fallprobe: Equatable, Sendable {
    public let code, frage, passend, gegenbeispiel, tipp, erklärung: String

    /// Letzter vollständiger Fragesatz, ohne die Satzzeichen in einer
    /// zitierten Aussage mit dem Ende der Situation zu verwechseln.
    public var abschnitte: [String] {
        var anfang = frage.startIndex
        var zitat = false
        var ende = false
        for i in frage.indices {
            let c = frage[i]
            if c == "«" { zitat = true }
            if c == "»" { zitat = false; continue }
            if c == " ", ende, !zitat { anfang = frage.index(after: i) }
            ende = c == "." || c == "!" || c == "?"
        }
        guard anfang != frage.startIndex else { return [frage] }
        return [String(frage[..<frage.index(before: anfang)]), String(frage[anfang...])]
    }

    public var aufgeteilt: String {
        let teile = abschnitte
        if teile.count == 1 { return "Darauf kommt es an\n" + frage }
        return "Das weisst du schon\n" + teile[0] + "\nDas ist gefragt\n" + teile[1]
    }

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
        // Die neue Frage wird erst nach bestätigtem Start angezeigt.
        case frageV3(Fallprobe.Form, vertauscht: Bool)
        case ideenV3
        case gliedernV3
        case rückblickV3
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
        public fileprivate(set) var vergleichGesehen: Bool
        public fileprivate(set) var lesezeitOffen = false
        public fileprivate(set) var verdeckt = false
        public fileprivate(set) var gegliedert = false
        public fileprivate(set) var fallbezogen = false
        fileprivate var abschnitt = 0
        public fileprivate(set) var letztePauseOffen = false
        public fileprivate(set) var kurzePause = false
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
            if fallbezogen {
                let vergleichen = "Prüfe beide Ideen mit der Frage.\n" + (aufgabe.abschnitte.last ?? aufgabe.frage) +
                    "\nA. " + antworten[0] + "\nB. " + antworten[1] +
                    "\nWelche Idee passt zu den Angaben? Begründe deine Wahl."
                let weg = "Lösung mit Erklärung\n" + aufgabe.passend + "\n" + aufgabe.erklärung
                return Array([aufgabe.tipp, vergleichen, weg].prefix(hilfen))
            }
            guard hilfen >= 2, let s = Lernstation.finden(id.code) else { return [aufgabe.tipp] }
            return Array([aufgabe.tipp, s.wissen, s.beispiel].prefix(hilfen))
        }

        public var hilfetext: String {
            guard !hinweise.isEmpty else { return "" }
            return ([aufgabe.aufgeteilt] + hinweise).joined(separator: "\n")
        }

        public var vorlesen: String {
            let frage = gegliedert ? aufgabe.aufgeteilt : aufgabe.frage
            if verdeckt {
                return [orientierung, frage, "Überlege selbst. Mit Ideen zeigen siehst du zwei Antworten."]
                    .compactMap { $0 }.joined(separator: "\n")
            }
            var teile = [frage, "A. " + antworten[0], "B. " + antworten[1]]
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
            if blatt.hilfen > 0 || blatt.gegliedert || blatt.vergleichGesehen { return .mitHilfe }
            if blatt.wechselweg && (blatt.direkt || zeitUnklar || blatt.letztePauseOffen ||
                                    blatt.lesezeitOffen || blatt.kurzePause) { return .geübt }
            return .passend
        }
        public var selbständig: Bool { ergebnis == .passend }
        public var antwort: String? { wahl.map { blatt.antworten[$0] } }
        public var titel: String {
            switch ergebnis {
            case .unsicher: "Du warst unsicher"
            case .abweichend: "Schau auf den Unterschied"
            case .mitHilfe: blatt.fallbezogen && blatt.hilfen == 3 ? "Mit Lösung verglichen" : "Mit Hilfe gefunden"
            case .geübt: "Das passt beim Üben"
            case .passend: "Das passt"
            }
        }
        public var einordnung: String? {
            if wahl == nil { return "Du hast keine Antwort gewählt. Schau dir die Erklärung in Ruhe an." }
            if !passt { return "Vergleiche deine Idee mit dem Beispiel und versuche danach einen anderen Fall." }
            if blatt.lesezeitOffen || (zeitUnklar && blatt.vergleichGesehen) { return "Du hast die letzte Erklärung gelesen. Der Abstand dazu ist unklar." }
            if blatt.fallbezogen && blatt.hilfen == 3 { return "Du hast die Lösung vorher gesehen. Versuche die nächste Frage ohne die Lösung." }
            if blatt.gegliedert && blatt.hilfen == 0 { return "Du hast die Frage in kleinen Schritten angeschaut." }
            if blatt.fallbezogen && blatt.vergleichGesehen { return "Du hast beim Überlegen die letzte Erklärung gelesen." }
            if blatt.vergleichGesehen { return "Der letzte Vergleich war noch frisch. Probiere es nach einer Pause noch einmal." }
            if blatt.hilfen > 0 { return "Du hast einen Hinweis verwendet. Beim nächsten Fall kannst du es zuerst allein versuchen." }
            if zeitUnklar || blatt.letztePauseOffen { return "Deine Wahl passt. Wie lang die Pause war, ist offen." }
            if blatt.kurzePause && !blatt.direkt { return "Du hast gerade erst geübt. Versuche es nach einem Tag wieder." }
            if ergebnis == .geübt && !zeitUnklar { return "Du hast schon vor deinem Termin geübt. Die Pause wird dadurch nicht länger." }
            return nil
        }
        public var lesetext: String { blatt.aufgabe.frage + "\n" + vergleich }

        /// Die Übung braucht weder ein Bild noch Material von einer anderen Seite.
        public var denkauftrag: String {
            let aufgabe = blatt.aufgabe
            let anfang: String
            if wahl == nil { anfang = "Was weisst du schon? Erkläre die Frage in eigenen Worten." }
            else if !passt { anfang = "Was spricht gegen deine erste Idee? Suche die Stelle in der Frage." }
            else { anfang = "Begründe deine Wahl. Was müsste sich ändern, damit die andere Idee passt?" }
            let ideen: [String]
            if let antwort {
                let andere = passt ? aufgabe.gegenbeispiel : aufgabe.passend
                ideen = ["Deine Wahl", antwort, "Die andere Idee", andere]
            } else {
                ideen = ["Idee A", blatt.antworten[0], "Idee B", blatt.antworten[1]]
            }
            return ([anfang, aufgabe.aufgeteilt] + ideen + ["Denke an den Tipp", aufgabe.tipp,
                    "Du kannst deine Idee sagen oder auf Papier zeigen. Das bleibt für dich."]).joined(separator: "\n")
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
    private struct Rückblick: Equatable, Sendable {
        let zeit: Int64
        let abschnitt: Int
    }
    private var abschnitt = 0
    private var veraltetBis = 0
    private var rückblicke = [ID: Rückblick]()
    public private(set) var vergleichsnummer = 0

    public func nachgelesen(_ id: ID) -> Int64? { rückblicke[id]?.zeit }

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
        return terminstand(k, code, jetzt: jetzt)
    }

    public func terminstand(_ k: Reisekanton, _ code: String, jetzt: Int64) -> Stand {
        guard let i = letzte[k]?[code] else { return .neu }
        guard i >= veraltetBis else { return .zeitUnklar }
        let b = belege[i]
        guard (1...253_402_300_799).contains(jetzt), jetzt >= letzteZeit, let ab = b.ab else { return .zeitUnklar }
        return jetzt >= ab ? .fällig : .warten(ab)
    }

    // Lernreise meldet die Zeit nach jedem angenommenen Schritt, auch in einem
    // anderen Fach. Ein Rücksprung trennt Zeitabschnitte, ohne die neue Uhr
    // bis zum Erreichen eines möglicherweise fernen Datums zu sperren.
    mutating func gerätezeit(_ zeit: Int64) {
        if zeit == 0 || zeit < letzteZeit {
            veraltetBis = belege.count
            abschnitt += 1
        }
        letzteZeit = zeit
    }

    mutating func anwenden(_ id: ID, _ zug: Zug, zeit: Int64) -> Bool {
        guard (0...253_402_300_799).contains(zeit) else { return false }
        let k = id.kanton, c = id.code
        switch zug {
        case .frageV3(let form, let tausch):
            guard nächsteForm(k, c) == form else { return false }
            return öffnen(id, form, tausch, zeit, wechselweg: true, fallbezogen: true)
        case .ideenV3:
            guard var b = blatt(k, c), b.id == id, b.verdeckt else { return false }
            b.verdeckt = false
            arbeiten[k, default: [:]][c] = b
        case .gliedernV3:
            guard var b = blatt(k, c), b.id == id, b.verdeckt, !b.gegliedert,
                  b.aufgabe.abschnitte.count == 2 else { return false }
            b.gegliedert = true
            arbeiten[k, default: [:]][c] = b
        case .rückblickV3:
            guard var b = blatt(k, c), b.id == id, b.verdeckt, letzter(k, c) != nil else { return false }
            let offen = zeit == 0 || zeit < letzteZeit || b.abschnitt != abschnitt || b.zeitFraglich
            b.lesezeitOffen = b.lesezeitOffen || offen
            b.vergleichGesehen = true
            arbeiten[k, default: [:]][c] = b
            vergleichsnummer += 1
        case .beginnen(let tausch):
            return öffnen(id, .ausgang, tausch, zeit, wechselweg: false)
        case .öffnenV2(let form, let tausch):
            guard nächsteForm(k, c) == form else { return false }
            return öffnen(id, form, tausch, zeit, wechselweg: true)
        case .vergleichenV2:
            guard blatt(k, c) == nil, letzter(k, c)?.blatt.id == id else { return false }
            rückblicke[id] = Rückblick(zeit: zeit, abschnitt: abschnitt)
            vergleichsnummer += 1
        case .hilfe(let n):
            guard var b = blatt(k, c), b.id == id, !b.verdeckt, n == b.hilfen + 1, n <= b.hilfezahl else { return false }
            b.hilfen = n
            arbeiten[k, default: [:]][c] = b
        case .prüfen(let n):
            guard let b = blatt(k, c), b.id == id, !b.verdeckt, b.antworten.indices.contains(n) else { return false }
            abschliessen(b, n, zeit)
        case .unsicherV2:
            guard let b = blatt(k, c), b.id == id, !b.verdeckt, b.wechselweg else { return false }
            abschliessen(b, nil, zeit)
        }
        return true
    }

    private mutating func öffnen(_ id: ID, _ form: Fallprobe.Form, _ tausch: Bool, _ zeit: Int64, wechselweg: Bool, fallbezogen: Bool = false) -> Bool {
        let k = id.kanton, c = id.code
        guard blatt(k, c) == nil, nächste(k, c) == id, let f = Fallprobe.finden(c, form: form) else { return false }
        let alt = letzter(k, c)
        // Alte Startschritte müssen beim erneuten Abspielen genau ihre damalige Aufgabe öffnen.
        if !wechselweg, alt?.blatt.wechselweg == true { return false }
        let gelesen = alt.flatMap { rückblicke[$0.blatt.id] }
        let unklar = zeit == 0 || zeit < letzteZeit
        let lesedauerOffen = gelesen.map { unklar || $0.zeit == 0 || $0.zeit > zeit || $0.abschnitt != abschnitt } ?? false
        let frisch = gelesen.map { !lesedauerOffen && zeit - $0.zeit < 86_400 } ?? false
        let altOffen = alt != nil && terminstand(k, c, jetzt: zeit) == .zeitUnklar
        let früh = !altOffen && (alt?.ab ?? 0) > zeit
        var b = Blatt(id: id, aufgabe: f, vertauscht: tausch, beginn: zeit,
                      form: form, wechselweg: wechselweg, vergleichGesehen: wechselweg && frisch,
                      direkt: früh, zeitFraglich: wechselweg && unklar, vorher: alt?.ergebnis)
        b.abschnitt = abschnitt
        b.verdeckt = fallbezogen
        b.fallbezogen = fallbezogen
        b.letztePauseOffen = wechselweg && altOffen
        b.lesezeitOffen = wechselweg && lesedauerOffen
        b.kurzePause = wechselweg && !altOffen && (alt.map { zeit - $0.zeit < 86_400 } ?? false)
        arbeiten[k, default: [:]][c] = b
        if let alt { rückblicke[alt.blatt.id] = nil }
        return true
    }

    private mutating func abschliessen(_ b: Blatt, _ n: Int?, _ zeit: Int64) {
        let k = b.id.kanton, c = b.id.code
        let alt = letzter(k, c)
        let sicher = zeit > 0 && zeit >= letzteZeit && b.beginn > 0 && zeit >= b.beginn && !b.zeitFraglich && b.abschnitt == abschnitt
        let ohne = n == (b.vertauscht ? 1 : 0) && b.hilfen == 0 && !b.gegliedert && !b.vergleichGesehen && !b.lesezeitOffen && !b.letztePauseOffen && (!b.kurzePause || b.direkt)
        let folge = sicher && ohne ? min(3, (alt?.serie ?? 0) + (b.direkt ? 0 : 1)) : 0
        let tage: [Int64] = [1, 3, 7, 14]
        let geplant = zeit + tage[folge] * 86_400
        let ab = b.direkt ? min(alt?.ab ?? geplant, geplant) : geplant
        let termin: Int64? = sicher && ab <= 253_402_300_799 ? ab : nil
        letzte[k, default: [:]][c] = belege.count
        belege.append(Beleg(blatt: b, wahl: n, zeit: zeit, ab: termin, serie: termin == nil ? 0 : folge, zeitUnklar: termin == nil))
        arbeiten[k]?[c] = nil
    }
}

enum Fallwechsel {
    static let v2 = [musik, natur, kunst, sport].joined(separator: "\n")
}

enum Falltexte {
    static let v1 = [musik, natur, kunst, sport].joined(separator: "\n")
}
