import Foundation

/// Die Richtung gehört zur Karte. Dieselbe Wendung auf Deutsch zu erklären
/// und sie selbst zu schreiben sind zwei getrennte Beobachtungen.
public struct Sprachjournal: Equatable, Sendable {
    public enum Richtung: String, Codable, CaseIterable, Sendable {
        case verstehen, schreiben

        public var titel: String { self == .verstehen ? "Verstehen" : "Selbst schreiben" }
        public func aufgabe(_ s: Lernstation) -> String { (self == .verstehen ? s.wort : s.sinn) ?? "" }
        public func erwartung(_ s: Lernstation) -> String { (self == .verstehen ? s.sinn : s.wort) ?? "" }
        public func vergleich(_ eingabe: String, mit s: Lernstation) -> Abgleich? {
            guard s.fremdsprache, eingabe.utf8.count <= 600 else { return nil }
            let ziel = Lernstation.schreibform(erwartung(s))
            let text = Lernstation.schreibform(eingabe)
            guard text.contains(where: { $0.isLetter || $0.isNumber }) else { return nil }
            if text == ziel { return .gleich }
            if text.lowercased() == ziel.lowercased() { return .schreibung }
            if text.folding(options: .diacriticInsensitive, locale: nil) ==
                ziel.folding(options: .diacriticInsensitive, locale: nil) { return .zeichen }
            return .offen
        }
    }

    public enum Abgleich: String, Codable, Sendable {
        case gleich, schreibung, zeichen, offen, aufgedeckt

        public var text: String {
            switch self {
            case .gleich: "Der Wortlaut stimmt mit der Karte überein."
            case .schreibung: "Prüfe die grossen und kleinen Buchstaben."
            case .zeichen: "Schau auf die Zeichen an den Buchstaben."
            case .offen: "Anderer Wortlaut. Eine andere Formulierung kann auch passen. Vergleiche die Bedeutung im Satz."
            case .aufgedeckt: "Karte zum Nachschauen geöffnet."
            }
        }
    }

    public enum Inhalt: Equatable, Codable, Sendable {
        case karte(String, Richtung, Abgleich)
        case nachricht(String, Int, Nachrichtenrunde.Versuch)
        case satzV1(String, Int, Satzrunde.Versuch)
    }

    public struct Eintrag: Equatable, Sendable {
        public let kanton: Reisekanton
        public let klasse: Int
        public let zeit: Int64
        public let inhalt: Inhalt
        public let bericht: String
    }

    public private(set) var einträge = [Eintrag]()

    /// Nur die ersten Vergleiche der laufenden Runde müssen in dieser
    /// Reihenfolge am Journalende stehen. Ein Beispiel belegt keine Position.
    public func bestätigt(_ runde: Nachrichtenrunde, ab anfang: Int?, ort: Reisekanton, klasse: Int) -> Bool {
        guard klasse == runde.serie.stufe, runde.serie.code(ort) != nil else { return false }
        guard let anfang else { return runde.vorher == nil && runde.erste == nil }
        let versuche = runde.nummer == 0 ? [runde.erste] : [runde.vorher, runde.erste]
        var position = anfang
        for (nummer, versuch) in versuche.enumerated() {
            guard let versuch else { continue }
            guard einträge.indices.contains(position) else { return false }
            let eintrag = einträge[position]
            guard eintrag.kanton == ort, eintrag.klasse == klasse,
                  eintrag.inhalt == .nachricht(runde.serie.id, nummer, versuch) else { return false }
            position += 1
        }
        return position > anfang && position == einträge.count
    }

    private struct Schlüssel: Hashable, Sendable {
        let code: String
        let richtung: Richtung
    }
    /// Nur aus dem Ereignisverlauf abgeleitet. Ein Zusatzversuch füllt
    /// das Journal, darf aber einen bestehenden Termin nicht hinausschieben.
    public struct Termin: Equatable, Sendable {
        public enum Anlass: Sendable { case erster, wiederholt, beibehalten, vorgezogen }
        public let ab: Int64
        public let bald: Bool
        public let anlass: Anlass
        fileprivate let anfang, index: Int

        public func ansage(jetzt: Int64) -> String {
            jetzt >= ab ? "Die Wiederholung ist jetzt fällig." : hinweis
        }

        /// Die Frist bleibt dieselbe. Bei der Rückkehr kann der Kalendertag
        /// aber bereits gewechselt haben, auch während einer Zeitumstellung.
        public func ansage(jetzt: Int64, kalender: Calendar) -> String {
            guard jetzt < ab, anlass != .beibehalten else { return ansage(jetzt: jetzt) }
            let heute = kalender.startOfDay(for: Date(timeIntervalSince1970: TimeInterval(jetzt)))
            let ziel = kalender.startOfDay(for: Date(timeIntervalSince1970: TimeInterval(ab)))
            let tage = kalender.dateComponents([.day], from: heute, to: ziel).day
            if tage == (bald ? 1 : 3) { return hinweis }
            switch tage {
            case 0: return "Du kannst heute nochmals üben."
            case 1: return "Versuch es morgen wieder."
            case 2: return "Wiederhole in zwei Tagen."
            default: return "Deine Wiederholung ist geplant."
            }
        }

        public var hinweis: String {
            switch anlass {
            case .beibehalten:
                "Du hast vor dem Termin geübt. Die geplante Wiederholung bleibt."
            case .vorgezogen:
                "Die Wiederholung rückt vor. Versuch es morgen wieder."
            case .erster, .wiederholt:
                bald ? "Versuch es morgen wieder." : "Wiederhole nach drei Tagen."
            }
        }
    }

    /// Nur ein noch ausstehender, gültiger Termin gehört in die Liste.
    /// Auch kurze Fristen nach Hilfe oder Aufdecken haben eine genaue Uhrzeit.
    public func wiederAb(_ s: Lernstation, richtung: Richtung?, jetzt: Int64) -> Int64? {
        let termin: Termin?
        if let richtung { termin = worttermin(s, richtung, jetzt: jetzt) }
        else { termin = satztermin(s, jetzt: jetzt) }
        guard let ab = termin?.ab, ab > jetzt else { return nil }
        return ab
    }

    /// Vor dem Fälligkeitsfilter auswerten. Auch eine gerade leere Liste
    /// kann in der nächsten Sekunde eine neue Wiederholung bekommen.
    public func nächsterWechsel(_ auswahl: [Lernstation], richtung: Richtung?, jetzt: Int64) -> Int64? {
        auswahl.compactMap { wiederAb($0, richtung: richtung, jetzt: jetzt) }.min()
    }

    /// Die Textsuche findet vor der zeitlichen Einschränkung statt.
    /// Nur die bereits ausgewählte Sprache und Richtung berücksichtigen.
    public func leereAuswahl(_ auswahl: [Lernstation], richtung: Richtung?, jetzt: Int64) -> String {
        guard !auswahl.isEmpty else { return "Kein Treffer. Versuche einen Teil des Wortes." }
        let unklar = auswahl.contains { s in
            if let richtung { return stand(s, richtung, jetzt: jetzt) == .zeitUnklar }
            return satzstand(s, jetzt: jetzt) == .zeitUnklar
        }
        if unklar { return "Bei einigen Aufgaben ist die Zeit unklar. Schalte den Filter aus, um sie zu üben." }
        return richtung == nil ? "In dieser Auswahl ist gerade kein Satz offen oder fällig."
            : "In dieser Auswahl ist gerade keine Karte fällig."
    }

    private var karte = [Schlüssel: Termin]()

    // In beiden Kantonen kann dieselbe Serie vorkommen. Ein früherer
    // Vergleich der ersten Nachricht sagt nichts über die zweite aus.
    private struct Poststelle: Hashable, Sendable {
        let ort: Reisekanton
        let id: String
        let nummer: Int
    }
    private var post = [Poststelle: Termin]()

    public func nachrichtentermin(_ id: String, nummer: Int, ort: Reisekanton, jetzt: Int64) -> Termin? {
        gültig(post[Poststelle(ort: ort, id: id, nummer: nummer)], jetzt: jetzt)
    }

    func poststand(_ id: String, nummer: Int, ort: Reisekanton, jetzt: Int64)
        -> (stand: Stationsjournal.Stand, index: Int)? {
        guard let t = post[Poststelle(ort: ort, id: id, nummer: nummer)] else { return nil }
        return (einordnen(t, jetzt: jetzt), t.index)
    }

    func letzterIndex(_ s: Lernstation, richtung: Richtung? = nil) -> Int {
        if let richtung { return karte[Schlüssel(code: s.code, richtung: richtung)]?.index ?? -1 }
        return sätze[s.code]?.index ?? -1
    }

    private func planen(_ alt: Termin?, start: Int, zeit: Int64, bald: Bool) -> Termin {
        let i = einträge.count
        let ab = zeit + (bald ? 86_400 : 259_200)
        let beginn = start == i ? zeit : einträge[start].zeit
        guard let alt, alt.anfang >= zeitgrenze, alt.ab <= 253_402_300_799,
              einträge[alt.anfang].zeit > 0, beginn >= einträge[alt.index].zeit,
              zeit >= zuletzt, beginn > 0 else {
            return Termin(ab: ab, bald: bald, anlass: .erster, anfang: start, index: i)
        }
        if beginn >= alt.ab {
            return Termin(ab: ab, bald: bald, anlass: .wiederholt, anfang: start, index: i)
        }
        return Termin(ab: min(ab, alt.ab), bald: bald || alt.bald,
                      anlass: ab < alt.ab ? .vorgezogen : .beibehalten, anfang: start, index: i)
    }

    private func gültig(_ t: Termin?, jetzt: Int64) -> Termin? {
        guard let t, (1...253_402_300_799).contains(jetzt), jetzt >= zuletzt,
              t.anfang >= zeitgrenze, einträge[t.anfang].zeit > 0,
              jetzt >= einträge[t.index].zeit, t.ab <= 253_402_300_799 else { return nil }
        return t
    }

    private func einordnen(_ t: Termin, jetzt: Int64) -> Stationsjournal.Stand {
        guard let t = gültig(t, jetzt: jetzt) else { return .zeitUnklar }
        if jetzt >= t.ab { return .fällig }
        return t.bald ? .nochmals : .warten(t.ab)
    }

    private struct Satzspur: Equatable, Sendable {
        let nummer, index, anfang: Int
        let letzter: Satzrunde.Versuch
        let bald: Bool
        let termin: Termin?
    }
    private var sätze = [String: Satzspur]()
    private var zeitgrenze = 0
    private var zuletzt: Int64 = 0

    mutating func gerätezeit(_ zeit: Int64) {
        if zeit < zuletzt { zeitgrenze = einträge.count }
        zuletzt = zeit
    }

    mutating func eintragen(_ inhalt: Inhalt, ort: Reisekanton, klasse: Int, nummer: Int, zeit: Int64) -> Bool {
        guard nummer == einträge.count + 1 else { return false }
        var text = "\(ort.rawValue) · \(klasse). Klasse · "
        switch inhalt {
        case .karte(let code, let richtung, let stand):
            guard let s = Lernstation.finden(code), s.kanton == ort, s.klasse <= klasse,
                  ort.fächer(stufe: klasse).contains(s.fach) else { return false }
            text += "\(s.fach.titel) · \(code) · Wortkarte aus Klasse \(s.klasse)\n"
            text += richtung.titel + " · " + richtung.aufgabe(s) + " → " + richtung.erwartung(s) + "\n" + stand.text
            let k = Schlüssel(code: code, richtung: richtung)
            karte[k] = planen(karte[k], start: einträge.count, zeit: zeit, bald: stand != .gleich)
        case .satzV1(let code, let nr, let v):
            guard let s = Lernstation.finden(code), s.fremdsprache, s.kanton == ort, s.klasse <= klasse,
                  ort.fächer(stufe: klasse).contains(s.fach), let b = Satzbau.finden(code),
                  nr == (sätze[code]?.nummer ?? 0) + 1, v.plausibel,
                  nr.isMultiple(of: 2) || v.teileGesehen else { return false }
            let zweiter = nr.isMultiple(of: 2)
            let i = einträge.count
            let start = zweiter ? (sätze[code]?.index ?? i) : i
            let bald = v.kurzerAbstand || (zweiter && (v.teileGesehen || sätze[code]?.bald == true))
            // Während Satz 2 offen ist, bleibt der vorherige Termin intern
            // verfügbar. Erst ein vollständig beendetes Paar setzt einen neuen.
            let vorher = sätze[code]?.termin
            let frist = zweiter ? planen(vorher, start: start, zeit: zeit, bald: bald) : vorher
            sätze[code] = Satzspur(nummer: nr, index: i, anfang: start, letzter: v, bald: bald, termin: frist)
            text += "\(s.fach.titel) · \(code) · Satzbau aus Klasse \(s.klasse) · Runde \((nr + 1) / 2)\n"
            text += "Satz \(zweiter ? 2 : 1) · " + b.teile(zweiter: zweiter).joined(separator: " ") + "\n"
            text += v.bericht + " Der Vergleich betrifft nur das gezeigte Beispiel. Andere Formulierungen bleiben offen."
        case .nachricht(let id, let nr, let v):
            guard let serie = Sprachmittlung.alle.first(where: { $0.id == id }), serie.stufe == klasse,
                  let fach = Reisefach(rawValue: serie.fach), ort.fächer(stufe: klasse).contains(fach),
                  let code = serie.code(ort), serie.meldungen.indices.contains(nr),
                  v.zugang != .ohneTon, !v.nachRückmeldung, (0...(nr == 0 ? 3 : 2)).contains(v.hilfen) else { return false }
            let aufgabe = serie.meldungen[nr]
            switch v.stand {
            case .leer, .zuLang: return false
            case .teilweise(let fehlt):
                guard !fehlt.isEmpty, fehlt.count < aufgabe.teile.count,
                      fehlt == Array(Set(fehlt)).sorted(), fehlt.allSatisfy(aufgabe.teile.indices.contains)
                else { return false }
            case .vergleichen(let i):
                guard aufgabe.teile.indices.contains(i), !aufgabe.teile[i].verwechselt.isEmpty else { return false }
            case .reihenfolge:
                guard aufgabe.reihenfolge else { return false }
            case .passend, .offen: break
            }
            text += "\(fach.titel) · \(code) · \(serie.titel) · Nachricht \(nr + 1)\n"
            text += "Erster Vergleich dieser Runde · \(v.zugang.rawValue) · Geöffnete Hilfen \(v.hilfen). "
            if v.nachBeispiel { text += "Beispiel geöffnet. " }
            text += aufgabe.erkläre(v.stand)
            let ziel = Poststelle(ort: ort, id: id, nummer: nr)
            let bald = v.stand != .passend || v.hilfen > 0 || v.nachBeispiel
            post[ziel] = planen(post[ziel], start: einträge.count, zeit: zeit, bald: bald)
        }
        einträge.append(Eintrag(kanton: ort, klasse: klasse, zeit: zeit, inhalt: inhalt, bericht: text))
        return true
    }

    public func satzbeginn(_ s: Lernstation) -> Satzrunde? {
        guard s.fremdsprache, let b = Satzbau.finden(s.code) else { return nil }
        let spur = sätze[s.code]
        let nr = (spur?.nummer ?? 0) + 1
        return Satzrunde(b, nummer: nr, vorher: nr.isMultiple(of: 2) ? spur?.letzter : nil)
    }

    public func satzstand(_ s: Lernstation, jetzt: Int64) -> Stationsjournal.Stand {
        guard let spur = sätze[s.code] else { return .neu }
        if !spur.nummer.isMultiple(of: 2) { return .offen }
        guard let t = spur.termin else { return .zeitUnklar }
        return einordnen(t, jetzt: jetzt)
    }

    public func satztermin(_ s: Lernstation, jetzt: Int64) -> Termin? {
        guard let spur = sätze[s.code], spur.nummer.isMultiple(of: 2) else { return nil }
        return gültig(spur.termin, jetzt: jetzt)
    }

    public func satzfolge(_ liste: [Lernstation], jetzt: Int64) -> [Lernstation] {
        func schlüssel(_ s: Lernstation) -> (Int, Int, Int, String) {
            let rang: Int
            switch satzstand(s, jetzt: jetzt) {
            case .offen: rang = 0
            case .fällig: rang = 1
            case .neu: rang = 2
            case .nochmals: rang = 3
            case .zeitUnklar: rang = 4
            case .warten: rang = 5
            }
            return (rang, sätze[s.code]?.index ?? -1, s.klasse, s.code)
        }
        return liste.sorted { schlüssel($0) < schlüssel($1) }
    }

    public static func vorrat(_ ort: Reisekanton, _ klasse: Int, _ fach: Reisefach) -> [Lernstation] {
        guard ort.fächer(stufe: klasse).contains(fach) else { return [] }
        return Lernstation.wortschatz.filter { $0.kanton == ort && $0.fach == fach && $0.klasse <= klasse }
    }

    public func stand(_ s: Lernstation, _ richtung: Richtung, jetzt: Int64) -> Stationsjournal.Stand {
        guard let t = karte[Schlüssel(code: s.code, richtung: richtung)] else { return .neu }
        return einordnen(t, jetzt: jetzt)
    }

    public func worttermin(_ s: Lernstation, _ richtung: Richtung, jetzt: Int64) -> Termin? {
        gültig(karte[Schlüssel(code: s.code, richtung: richtung)], jetzt: jetzt)
    }

    public func sortieren(_ liste: [Lernstation], _ richtung: Richtung, jetzt: Int64) -> [Lernstation] {
        func rang(_ s: Lernstation) -> Int {
            switch stand(s, richtung, jetzt: jetzt) {
            case .fällig: 0
            case .neu: 1
            case .nochmals: 2
            case .zeitUnklar: 3
            default: 4
            }
        }
        func platz(_ s: Lernstation) -> Int { karte[Schlüssel(code: s.code, richtung: richtung)]?.index ?? -1 }
        return liste.sorted {
            (rang($0), platz($0), $0.klasse, $0.code) < (rang($1), platz($1), $1.klasse, $1.code)
        }
    }
}
