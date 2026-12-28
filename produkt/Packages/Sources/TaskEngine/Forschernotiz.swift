import Foundation

public enum Forscherstart: String, Codable, Sendable {
    case notiz, ohneText, ausgelassen

    public var bericht: String {
        switch self {
        case .notiz: "Beim Aufdecken war das Vermutungsfeld ausgefüllt."
        case .ohneText: "Beim Aufdecken wurde eine erste Idee ohne Notiz angegeben."
        case .ausgelassen: "Der Schritt mit der ersten Idee wurde übersprungen."
        }
    }
}

public enum Forschervergleich: String, CaseIterable, Codable, Sendable {
    case passt, ändern, offen

    public var titel: String {
        switch self {
        case .passt: "Meine Idee passt zur Spur"
        case .ändern: "Ich ändere meine Idee"
        case .offen: "Ich bin noch unsicher"
        }
    }

    public var frage: String {
        switch self {
        case .passt: "Woran erkennst du, dass deine Idee passt? Was könnte noch dazu passen?"
        case .ändern: "Welche Stelle hat dich umdenken lassen? Wie erklärst du es jetzt?"
        case .offen: "Was weisst du bereits? Welche weitere Beobachtung würde dir helfen?"
        }
    }
}

/// Der Text ist unabhängig vom Lernreisejournal und bleibt im lokalen
/// Forscherheft. Die erste Idee ist nach dem Aufdecken schreibgeschützt.
public struct Forschernotiz: Codable, Equatable, Sendable, Identifiable {
    public let id: Stationsjournal.Kennung
    public let versuch: UUID?
    public let start: Int64
    public let klasse: Int
    public private(set) var vermutung = ""
    public private(set) var beobachtung = ""
    public private(set) var erklärung = ""

    public init(_ b: Stationsjournal.Blatt) {
        versuch = b.forschungsID
        id = b.id
        start = b.start
        klasse = b.station.klasse
    }

    public func gehört(zu b: Stationsjournal.Blatt) -> Bool {
        b.station.forschen && b.forschungsID == versuch && versuch != nil && b.id == id && b.start == start && b.station.klasse == klasse
    }

    public enum Feld: Int, Sendable {
        case vermutung, beobachtung, erklärung
        public var titel: String {
            switch self {
            case .vermutung: "Meine Vermutung"
            case .beobachtung: "Was ich beobachte"
            case .erklärung: "Meine Erklärung jetzt"
            }
        }
    }

    public subscript(_ feld: Feld) -> String {
        switch feld {
        case .vermutung: vermutung
        case .beobachtung: beobachtung
        case .erklärung: erklärung
        }
    }

    @discardableResult
    public mutating func notieren(_ feld: Feld, _ text: String, bei b: Stationsjournal.Blatt) -> Bool {
        guard gehört(zu: b), !b.prüft, text.utf8.count <= 1_600, text.count <= 400,
              (feld == .vermutung) == (b.ersteIdee == nil) else { return false }
        switch feld {
        case .vermutung: vermutung = text
        case .beobachtung: beobachtung = text
        case .erklärung: erklärung = text
        }
        return true
    }

    public var hatIdee: Bool { !vermutung.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }

    /// Leere Felder dürfen übersprungen werden. Eine beanstandete Eingabe
    /// muss vor dem Wechsel noch korrigiert oder entfernt werden können.
    public var brauchtKorrektur: Bool {
        Lernsuche.schreibschutz([vermutung, beobachtung, erklärung]) != nil
    }

    public var hinweis: String? {
        let texte = [vermutung, beobachtung, erklärung]
        if texte.allSatisfy({ $0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }) {
            return "Schreibe zuerst etwas in dein Forscherheft."
        }
        if texte.contains(where: { $0.utf8.count > 1_600 || $0.count > 400 }) {
            return "Jedes Feld hat Platz für 400 Zeichen."
        }
        return Lernsuche.schreibschutz(texte)?.text
    }

    public var denkfrage: String? {
        let spur = Lernstation.schreibform(beobachtung)
        let jetzt = Lernstation.schreibform(erklärung)
        if spur.isEmpty { return "Was genau steht in der aufgedeckten Spur? Halte zuerst diese Beobachtung fest." }
        if jetzt.isEmpty { return "Was schliesst du daraus? Du darfst auch bei deiner ersten Idee bleiben." }
        if spur == jetzt { return "Deine beiden letzten Texte sind gleich. Welche Erklärung passt zur Beobachtung?" }
        if jetzt == Lernstation.schreibform(vermutung) {
            return "Dein erster und letzter Text sind gleich. Welches Detail stützt deine Idee?"
        }
        return nil
    }

    fileprivate var gültig: Bool {
        guard versuch != nil, (1...6).contains(klasse), (0...253_402_300_799).contains(start), id.nummer > 0,
              id.code.utf8.count <= 64, let s = Lernstation.finden(id.code), s.forschen, s.klasse == klasse
        else { return false }
        return hinweis == nil
    }
}

public struct Forschermappe: Sendable {
    public struct Stand: Sendable {
        public let blätter: [Forschernotiz]
        public let beschädigt: Bool
        fileprivate let generation: UUID
        fileprivate let ziel: URL
        fileprivate let vorher: Data?

        public func eintrag(_ id: Stationsjournal.Kennung) -> Forschernotiz? {
            blätter.first { $0.id.code == id.code && $0.id.kanton == id.kanton }
        }
    }

    fileprivate let datei: Profilblattdatei
    fileprivate let summe: @Sendable (Data) -> String

    static func ziel(in basis: URL, profil: Bildprofil) -> URL {
        basis.standardizedFileURL.appendingPathComponent("Forscherheft", isDirectory: true)
            .appendingPathComponent(profil.rawValue + ".json")
    }

    public init(basis: URL, profil: Bildprofil, summe: @escaping @Sendable (Data) -> String) {
        self.summe = summe
        datei = Profilblattdatei(basis: basis.standardizedFileURL, profil: profil,
                                 ziel: Self.ziel(in: basis, profil: profil), grenze: 6_500_000)
    }

    private struct Archiv: Codable {
        let version: Int
        let profil: Bildprofil
        let blätter: [Forschernotiz]
    }
    private struct Umschlag: Codable {
        let inhalt: Data
        let summe: String
    }

    fileprivate func einlesen(_ daten: Data?, generation: UUID) -> Stand {
        func stand(_ blätter: [Forschernotiz], defekt: Bool = false) -> Stand {
            Stand(blätter: blätter, beschädigt: defekt, generation: generation, ziel: datei.ziel, vorher: daten)
        }
        guard let daten else { return stand([]) }
        let decoder = JSONDecoder()
        guard let a = try? decoder.decode(Umschlag.self, from: daten), summe(a.inhalt) == a.summe,
              let buch = try? decoder.decode(Archiv.self, from: a.inhalt),
              buch.version == 1, buch.profil == datei.profil, (1...608).contains(buch.blätter.count),
              buch.blätter.allSatisfy(\.gültig),
              Set(buch.blätter.map { $0.id.kanton.rawValue + "/" + $0.id.code }).count == buch.blätter.count
        else { return stand([], defekt: true) }
        return stand(buch.blätter)
    }

    fileprivate func kodieren(_ liste: [Forschernotiz]) throws -> Data {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys, .withoutEscapingSlashes]
        let daten = try encoder.encode(Archiv(version: 1, profil: datei.profil, blätter: liste))
        let bytes = try encoder.encode(Umschlag(inhalt: daten, summe: summe(daten)))
        guard bytes.count <= datei.grenze else { throw Hausablage.Fehler.inhalt }
        return bytes
    }
}

public extension Reiseablage {
    func forscherheft(_ ort: Forschermappe) throws -> Forschermappe.Stand {
        let ziel = ort.datei.ziel
        let generation = hausgenerationen[ziel] ?? UUID()
        hausgenerationen[ziel] = generation
        return ort.einlesen(try ort.datei.lesen(), generation: generation)
    }

    /// Je Kanton und Station eine selbst gesicherte Notiz. Bei Konflikten
    /// bleibt der alte Stand lesbar. Ein Defekt lässt sich nur explizit löschen.
    func forscherheft(_ ort: Forschermappe, notiz: Forschernotiz?, entfernen: Stationsjournal.Kennung? = nil,
                      nach alt: Forschermappe.Stand) throws -> Forschermappe.Stand {
        let ziel = ort.datei.ziel
        guard ziel == alt.ziel, hausgenerationen[ziel] == alt.generation,
              try ort.datei.lesen() == alt.vorher else { throw Hausablage.Fehler.konflikt }
        var liste = alt.blätter
        if let notiz {
            guard entfernen == nil, !alt.beschädigt, notiz.gültig else { throw Hausablage.Fehler.inhalt }
            if let eintrag = alt.eintrag(notiz.id) {
                liste.removeAll { $0.id == eintrag.id }
            }
            liste.insert(notiz, at: 0)
        } else if let entfernen {
            guard !alt.beschädigt, liste.contains(where: { $0.id == entfernen }) else { throw Hausablage.Fehler.inhalt }
            liste.removeAll { $0.id == entfernen }
        } else if !alt.beschädigt {
            throw Hausablage.Fehler.inhalt
        }
        let daten = try liste.isEmpty ? nil : ort.kodieren(liste)
        try ort.datei.ersetzen(durch: daten, nach: alt.vorher)
        hausgenerationen[ziel] = UUID()
        let neu = try forscherheft(ort)
        guard !neu.beschädigt, neu.blätter == liste else { throw Hausablage.Fehler.konflikt }
        return neu
    }
}
