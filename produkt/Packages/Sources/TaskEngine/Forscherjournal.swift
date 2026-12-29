import Foundation

public extension Forscherfall {
    /// Der ursprüngliche Katalog bleibt auch für vorgemerkte Werkstätten
    /// verfügbar. Die neuen Fälle sind an ihre jeweilige Hauptstation gebunden.
    static let spuren: [Forscherfall] = {
        let quellen = [umweltV1, alltagV1, miteinanderV1]
        var ergebnis: [Forscherfall] = []
        var ids = Set(alle.map(\.id))
        var codes = Set<String>()
        for (abschnitt, block) in quellen.enumerated() {
            guard let gruppe = try? JSONDecoder().decode([Forscherfall].self, from: Data(block.utf8)),
                  gruppe.count == 24 else { return [] }
            for f in gruppe {
                let teil = f.code.split(separator: ".")
                guard teil.count == 4, teil.first == "NMG", let bereich = Int(teil[1]),
                      (1...12).contains(bereich), (bereich - 1) / 4 == abschnitt,
                      (1...6).contains(f.klasse), f.id == "spur-\(bereich)-\(f.klasse)-v1",
                      ids.insert(f.id).inserted, codes.insert(f.code).inserted,
                      let s = Lernstation.finden(f.code), s.fach == .nmg, s.klasse == f.klasse,
                      !s.parallel, !s.ergänzt, f.vermutungen.indices.contains(f.passend),
                      f.gruende.indices.contains(f.grund), f.folgeideen.indices.contains(f.folgeindex),
                      [f.vermutungen, f.gruende, f.folgeideen].allSatisfy({ $0.count == 3 && Set($0).count == 3 })
                else { return [] }
                ergebnis.append(f)
            }
        }
        return ergebnis
    }()

    static func forschungsfälle(klasse: Int, kanton: Reisekanton) -> [Forscherfall] {
        let fächer = kanton.fächer(stufe: klasse)
        return (spuren + alle).filter { $0.klasse == klasse && fächer.contains($0.fach) }
    }

    static func forschungsfall(_ id: String) -> Forscherfall? {
        spuren.first { $0.id == id } ?? alle.first { $0.id == id }
    }

    var rubrik: String {
        guard fach == .nmg, let nr = code.split(separator: ".").dropFirst().first else { return fach.titel }
        return "NMG " + String(nr)
    }
}

/// Im Journal stehen feste Auswahlpositionen. Es gibt keine Eingabefelder
/// für Namen, private Erlebnisse, Tonaufnahmen oder eigene Forschertexte.
public struct Forscherjournal: Sendable, Equatable {
    public struct Kennung: Codable, Hashable, Sendable {
        public let ort: Reisekanton
        public let fallID: String
        public let nummer: Int

        public init(_ ort: Reisekanton, _ id: String, _ nummer: Int) {
            self.ort = ort
            fallID = id
            self.nummer = nummer
        }
    }

    public enum Zug: Equatable, Codable, Sendable {
        case aufdecken(Int?)
        case hilfe(Int)
        case erklärung
        case vergleichen(Int, Int)
        case überdenken
        case weiter
        case folgehilfe
        case übertragen(Int)
    }

    /// Eine Arbeitsweise für den nächsten Versuch. Es werden weder
    /// frühere Antworten noch die richtige Auswahl vorweggenommen.
    public enum Auftrag: Equatable, Sendable, CaseIterable {
        case begründen, idee, beobachten, übertragen, selbstVersuchen, verändern

        public var text: String {
            switch self {
            case .begründen: "Suche einen Grund für deine Idee. Sage «Ich denke das, weil …» und zeige die Stelle in der Spur."
            case .idee: "Beginne beim Grund. Welche Idee erklärt er? Prüfe jede der drei Ideen einzeln."
            case .beobachten: "Was steht schon am Anfang da? Was kommt beim Aufdecken neu dazu? Sage nur das Neue."
            case .übertragen: "Achte beim zweiten Fall auf die Änderung. Sage erst, was gleich bleibt und was sich ändert."
            case .selbstVersuchen: "Sag zuerst mit eigenen Worten, was du denkst. Danach kannst du dir einen Tipp holen."
            case .verändern: "Denk dir nach dem Aufdecken eine andere Spur aus. Welche Idee würde dann passen?"
            }
        }
    }

    public struct Termin: Equatable, Sendable {
        public enum Anlass: Sendable { case erster, früher, verkürzt, wiederholt }
        public let ab: Int64
        public let bald: Bool
        public let anlass: Anlass

        public func hinweis(jetzt: Int64) -> String {
            if jetzt >= ab {
                return anlass == .früher
                    ? "Du hast vor dem Termin angefangen. Die geplante Wiederholung ist jetzt dran."
                    : "Die Wiederholung ist jetzt dran."
            }
            switch anlass {
            case .früher: return "Du hast vor dem Termin geübt. Die geplante Wiederholung bleibt."
            case .verkürzt: return "Schau die Spur schon nach einem Tag wieder an."
            case .erster, .wiederholt:
                return bald ? "Vorschlag · nach einem Tag wiederholen" : "Vorschlag · nach drei Tagen wiederholen"
            }
        }
    }

    public struct Blatt: Equatable, Sendable {
        public let id: Kennung
        public fileprivate(set) var runde: Forscherrunde
        public fileprivate(set) var schritte = 0
        public fileprivate(set) var vergleiche = 0
        public fileprivate(set) var start: Int64
        public fileprivate(set) var zeit: Int64
        fileprivate let reihenfolge: Int
        public fileprivate(set) var auftrag: Auftrag?
        fileprivate var bisher: Termin?
        fileprivate var plan: Termin?

        fileprivate var nächsterAuftrag: Auftrag {
            guard let v = runde.erster else { return .beobachten }
            switch v.abgleich {
            case .nurIdee: return .begründen
            case .nurGrund: return .idee
            case .offen: return .beobachten
            case .beides:
                if runde.folgeErklärt || runde.folge != runde.fall.folgeindex { return .übertragen }
                if v.spur == .nachErklärung || v.hilfen > 0 { return .selbstVersuchen }
                if plan?.anlass == .früher, plan?.bald == true, let auftrag { return auftrag }
                return .verändern
            }
        }

        fileprivate mutating func planen() {
            let neu = zeit + (kurzePause ? 86_400 : 259_200)
            guard let alt = bisher else {
                plan = Termin(ab: neu, bald: kurzePause, anlass: .erster)
                return
            }
            if start >= alt.ab {
                plan = Termin(ab: neu, bald: kurzePause, anlass: .wiederholt)
            } else {
                plan = Termin(ab: min(neu, alt.ab), bald: kurzePause || alt.bald,
                              anlass: neu < alt.ab ? .verkürzt : .früher)
            }
        }
        public var fertig: Bool { runde.schritt == .rückblick }

        public var hinweis: String {
            switch runde.schritt {
            case .vermuten: "Was denkst du zuerst?"
            case .beobachten: "Lies die neue Spur und wähle eine Idee mit einem Grund."
            case .vergleichen: "Dein Vergleich ist da. Prüfe die Erklärung oder probiere den neuen Fall."
            case .übertragen: "Die neue Situation wartet auf deine Wahl."
            case .rückblick: "Dein Rückblick liegt bereit."
            }
        }

        /// Nur der erste Vergleich zählt. Eine Korrektur nach der Rückmeldung
        /// bleibt erkennbar, auch wenn zuletzt beide Wahlen passen.
        public var kurzePause: Bool {
            guard fertig, let v = runde.erster else { return true }
            return v.abgleich != .beides || v.hilfen != 0 || v.spur == .nachErklärung ||
                runde.folgeErklärt || runde.folge != runde.fall.folgeindex
        }

        public var vertiefung: String {
            guard fertig, let v = runde.erster else { return hinweis }
            if v.spur == .nachErklärung {
                return "Verdecke die Erklärung. Welche Beobachtung spricht für deine Wahl?"
            }
            switch v.abgleich {
            case .nurIdee: return "Suche den Hinweis, der gerade diese Idee stützt. Was spricht gegen die beiden anderen Ideen?"
            case .nurGrund: return "Du hast eine wichtige Spur gefunden. Welche Idee passt dazu? Erkläre die Verbindung."
            case .offen: return runde.fall.darstellung
            case .beides:
                if runde.folgeErklärt || runde.folge != runde.fall.folgeindex {
                    return "Vergleiche die beiden Situationen. Welche Angabe hat sich geändert? Was bedeutet das für deine Wahl?"
                }
                if v.hilfen > 0 { return "Versuche es ohne Tipp. Welche Stelle würdest du jemandem zeigen?" }
                return "Erfinde eine andere Spur. Wann müsste sich deine Antwort ändern?"
            }
        }

        public var bericht: String {
            guard fertig, let erster = runde.erster, let letzter = runde.letzter, let folge = runde.folge else { return "" }
            let f = runde.fall
            var zeilen = ["\(id.ort.rawValue) · \(f.klasse). Klasse · \(f.fach.titel) · \(f.code) · \(f.titel) · Runde \(id.nummer)"]
            if f.vorgriff { zeilen.append("Vorgriff auf eine spätere Stufe.") }
            if let i = runde.vermutung { zeilen.append("Erste Vermutung · " + f.vermutungen[i]) }
            else { zeilen.append("Keine Vermutung gewählt.") }
            zeilen.append("Vorgegebene Beobachtung · " + f.beobachtung)
            zeilen.append("Erster Vergleich · \(f.vermutungen[erster.idee]) · \(f.gruende[erster.grund])")
            zeilen.append(erster.spur.text + " " + erster.abgleich.text + " Hilfen vor dem ersten Vergleich · \(erster.hilfen).")
            if vergleiche > 1 {
                zeilen.append("Vergleiche insgesamt · \(vergleiche). Letzte Wahl nach Rückmeldung · \(f.vermutungen[letzter.idee]) · \(f.gruende[letzter.grund])")
                zeilen.append(letzter.abgleich.text)
            }
            if runde.erklärt && erster.spur != .nachErklärung {
                zeilen.append("Die Lösung wurde nach dem ersten Vergleich angefordert.")
            }
            let vorher = runde.folgeErklärt ? "Erklärung vorher geöffnet." : "Erklärung bei der Wahl noch zu."
            let passend = folge == f.folgeindex ? "Passt zur Situation." : "Weicht vom Beispiel ab."
            zeilen.append("Neuer Fall · \(f.folgefrage) · \(f.folgeideen[folge]) · \(vorher) \(passend)")
            zeilen.append("Zum Weiterdenken · " + vertiefung)
            zeilen.append(f.grenze)
            return zeilen.joined(separator: "\n")
        }
    }

    private struct Ort: Hashable, Sendable {
        let kanton: Reisekanton
        let id: String
    }
    private var zuletzt: [Ort: Blatt] = [:]
    public private(set) var abschlüsse: [Blatt] = []
    private var uhr: Int64 = 0
    private var grenze = 0
    private var zähler = 0

    mutating func gerätezeit(_ jetzt: Int64) {
        if jetzt < uhr { grenze = zähler }
        uhr = jetzt
    }

    public func letzter(_ ort: Reisekanton, _ id: String) -> Blatt? {
        zuletzt[Ort(kanton: ort, id: id)]
    }

    public func einstieg(_ ort: Reisekanton, _ id: String) -> Kennung {
        guard let b = letzter(ort, id) else { return Kennung(ort, id, 1) }
        return b.fertig ? Kennung(ort, id, b.id.nummer + 1) : b.id
    }

    public func blatt(_ id: Kennung) -> Blatt? {
        if let b = letzter(id.ort, id.fallID), b.id == id { return b }
        guard id == einstieg(id.ort, id.fallID), let f = Forscherfall.forschungsfall(id.fallID) else { return nil }
        return Blatt(id: id, runde: Forscherrunde(f), start: 0, zeit: 0, reihenfolge: zähler + 1,
                     auftrag: letzter(id.ort, id.fallID)?.nächsterAuftrag)
    }

    public func termin(_ ort: Reisekanton, _ id: String, jetzt: Int64) -> Termin? {
        guard let b = letzter(ort, id), b.fertig, let t = b.plan, b.start > 0,
              b.reihenfolge > grenze, jetzt >= uhr, jetzt >= b.zeit,
              (1...253_402_300_799).contains(jetzt), t.ab <= 253_402_300_799 else { return nil }
        return t
    }

    public func stand(_ ort: Reisekanton, _ id: String, jetzt: Int64) -> Stationsjournal.Stand {
        guard let b = letzter(ort, id) else { return .neu }
        if !b.fertig { return .offen }
        guard let t = termin(ort, id, jetzt: jetzt) else { return .zeitUnklar }
        if jetzt >= t.ab { return .fällig }
        return t.bald ? .nochmals : .warten(t.ab)
    }

    /// Die Treffer werden zuerst nach Suchbegriff und Fach begrenzt.
    /// Ein fehlender Termin ist nur innerhalb dieser Auswahl relevant.
    public func auswahl(_ treffer: [Forscherfall], _ ort: Reisekanton, jetzt: Int64,
                        nurFällige: Bool) -> (fälle: [Forscherfall], hinweis: String?) {
        if treffer.isEmpty { return ([], "Probiere einen kürzeren Suchbegriff oder ein anderes Fach.") }
        guard nurFällige else { return (treffer, nil) }
        var unklar = false
        let sichtbar = treffer.filter { fall in
            switch stand(ort, fall.id, jetzt: jetzt) {
            case .offen, .fällig: return true
            case .zeitUnklar: unklar = true; return false
            default: return false
            }
        }
        if unklar {
            return (sichtbar, "In dieser Auswahl sind Termine unklar. Schalte den Filter aus, um auch diese Fälle zu sehen.")
        }
        return (sichtbar, sichtbar.isEmpty ? "In dieser Auswahl ist nichts offen oder fällig." : nil)
    }

    public func sortieren(_ liste: [Forscherfall], _ ort: Reisekanton, jetzt: Int64) -> [Forscherfall] {
        func schlüssel(_ f: Forscherfall) -> (Int, Int64, Int, String) {
            let rang: Int
            switch stand(ort, f.id, jetzt: jetzt) {
            case .offen: rang = 0
            case .fällig: rang = 1
            case .neu: rang = 2
            case .nochmals: rang = 3
            case .zeitUnklar: rang = 4
            case .warten: rang = 5
            }
            let nr = Int(f.code.split(separator: ".")[1]) ?? 99
            let zeit = letzter(ort, f.id)?.zeit ?? 0
            return (rang, rang == 0 ? -zeit : zeit, f.fach == .nmg ? nr : 100, f.id)
        }
        return liste.sorted { schlüssel($0) < schlüssel($1) }
    }

    mutating func anwenden(_ id: Kennung, _ nummer: Int, _ zug: Zug,
                            kanton: Reisekanton, klasse: Int, zeit: Int64) -> Bool {
        guard id.ort == kanton, let f = Forscherfall.forschungsfall(id.fallID),
              (1...6).contains(klasse), f.klasse == klasse, kanton.fächer(stufe: klasse).contains(f.fach),
              id == einstieg(kanton, f.id), var b = blatt(id), nummer == b.schritte + 1,
              (0...253_402_300_799).contains(zeit) else { return false }
        var r = b.runde
        switch zug {
        case .aufdecken(let wahl):
            guard r.schritt == .vermuten else { return false }
            if let wahl, !f.vermutungen.indices.contains(wahl) { return false }
            r.vermuten(wahl)
            r.aufdecken()
            // Das Aufdecken ist der erste bestätigte Schritt der Runde.
            b.bisher = termin(kanton, f.id, jetzt: zeit)
            b.start = zeit
        case .hilfe(let stufe):
            guard r.schritt == .beobachten, stufe == r.hilfen + 1, stufe <= 2 else { return false }
            r.helfen()
        case .erklärung:
            guard r.schritt == .beobachten || r.schritt == .vergleichen,
                  !r.erklärt, r.letzter?.abgleich != .beides else { return false }
            r.erklären()
        case .vergleichen(let idee, let grund):
            guard r.schritt == .beobachten, f.vermutungen.indices.contains(idee),
                  f.gruende.indices.contains(grund) else { return false }
            r.deuten(idee)
            r.begründen(grund)
            r.vergleichen()
            b.vergleiche += 1
        case .überdenken:
            guard r.schritt == .vergleichen, r.letzter?.abgleich != .beides else { return false }
            r.überdenken()
        case .weiter:
            guard r.schritt == .vergleichen else { return false }
            r.weiter()
        case .folgehilfe:
            guard r.schritt == .übertragen, !r.folgeErklärt else { return false }
            r.erklären()
        case .übertragen(let wahl):
            guard r.schritt == .übertragen, f.folgeideen.indices.contains(wahl) else { return false }
            r.übertragen(wahl)
        }
        b.runde = r
        b.schritte = nummer
        b.zeit = zeit
        if b.fertig { b.planen() }
        zähler += 1
        zuletzt[Ort(kanton: kanton, id: f.id)] = b
        if b.fertig { abschlüsse.append(b) }
        return true
    }
}
