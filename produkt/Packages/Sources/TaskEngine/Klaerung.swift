import Foundation

/// Zwei freiwillige Rückfragen zwischen einer abweichenden Kurzantwort und
/// deren Korrektur. Nur die Bestätigung einer sichtbaren Option zählt hier.
public struct Klärung: Sendable, Equatable {
    public enum Art: String, Codable, Sendable, CaseIterable {
        case auftrag, grundlage
        public var titel: String {
            switch self {
            case .auftrag: "Was soll ich herausfinden?"
            case .grundlage: "Einen kleinen Schritt üben"
            }
        }
    }

    public enum EigeneAngabe: String, Codable, Sendable, CaseIterable {
        case eingabe, auftrag, schritt, offen
        public var text: String {
            switch self {
            case .eingabe: "Ich wollte etwas anderes eingeben."
            case .auftrag: "Ich habe die Frage anders verstanden."
            case .schritt: "Ich möchte einen Schritt üben."
            case .offen: "Ich weiss es noch nicht."
            }
        }
    }

    public enum Schritt: Codable, Sendable, Equatable {
        case angeben(EigeneAngabe)
        case öffnen(Art)
        case vorlesen(Art)
        case bestätigen(Art, Int)
        case auslassen(Art)
    }

    private struct Inhalt: Decodable {
        let ziel: String
        let fragen: [[String]]
    }

    private struct Frage: Equatable, Sendable {
        let text, richtig, anders, erklärung: String
    }
    private struct Paar: Equatable, Sendable {
        let auftrag, grundlage: Frage
    }
    private static func lesen(_ quelle: Data) -> [String: Paar] {
        guard let daten = try? JSONDecoder().decode([Inhalt].self, from: quelle), daten.count == 147 else { return [:] }
        var einmal = Set<String>()
        var register = [String: Paar]()
        for z in daten {
            guard z.fragen.count == 2, register[z.ziel] == nil,
                  let f = Freifrage.finden(z.ziel) else { return [:] }
            var teile = [Frage]()
            for a in z.fragen {
                guard a.count == 4, (15...160).contains(a[0].count), (15...170).contains(a[3].count),
                      (1...62).contains(a[1].count), (1...62).contains(a[2].count),
                      a[1].lowercased() != a[2].lowercased(),
                      a.allSatisfy({ !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }),
                      a[0] != f.frage, einmal.insert(a[0]).inserted else { return [:] }
                teile.append(Frage(text: a[0], richtig: a[1], anders: a[2], erklärung: a[3]))
            }
            register[z.ziel] = Paar(auftrag: teile[0], grundlage: teile[1])
        }
        return register
    }

    static func vollständig(_ daten: Data) -> Bool { lesen(daten).count == 147 }
    private static let katalog = lesen(Data(inhalt.utf8))

    public struct Blatt: Equatable, Sendable, Identifiable {
        public let art: Art
        public var id: Art { art }
        public let frage: String
        public let optionen: [String]
        fileprivate let passend: Int
        fileprivate let grund: String
        public fileprivate(set) var wahl: Int?
        public fileprivate(set) var vorlesen = false
        public fileprivate(set) var ausgelassen = false

        public var passt: Bool? { wahl.map { $0 == passend } }
        public var gelöst: Bool { wahl != nil || ausgelassen }
        public var sprechtext: String {
            "Frage. " + frage + " … Erste Möglichkeit. " + optionen[0] + " … Zweite Möglichkeit. " + optionen[1]
        }
        public var auflösung: String? {
            guard let passt else { return nil }
            let anfang = passt ? "Diese Wahl passt. " : "Vergleiche noch einmal. "
            return anfang + "Passend ist «" + optionen[passend] + "». " + grund
        }
        public var bericht: String {
            let ergebnis: String
            if let wahl, let passt {
                ergebnis = "Gewählt wurde «" + optionen[wahl] + "». " + (passt ? "Die Wahl passt." : "Die Wahl weicht ab.")
            } else {
                ergebnis = ausgelassen ? "Ohne Wertung ausgelassen." : "Noch offen."
            }
            return [art.titel, frage, ergebnis + (vorlesen ? " Vorlesen angefragt." : "")].joined(separator: " ")
        }
    }

    public private(set) var angabe: EigeneAngabe?
    public private(set) var blätter = [Blatt]()
    public var benutzt: Bool { angabe != nil || !blätter.isEmpty }
    public var offen: Blatt? { blätter.last.flatMap { $0.gelöst ? nil : $0 } }
    public var verbleibend: [Art] {
        Art.allCases.filter { art in !blätter.contains { $0.art == art } }
    }
    public var vorschlag: Art? {
        guard offen == nil else { return nil }
        if angabe == .eingabe && blätter.isEmpty { return nil }
        if angabe == .schritt && blätter.isEmpty { return .grundlage }
        return verbleibend.first
    }

    /// Keine einzelne Wahl belegt, warum der Eintrag abwich.
    public var rückblick: String {
        let a = blätter.first { $0.art == .auftrag }?.passt
        let b = blätter.first { $0.art == .grundlage }?.passt
        if a == false && b == false {
            return "Beide Wahlen weichen ab. Sag zuerst, was du suchst. Schau dir dann das Beispiel an und zeige den ersten Schritt."
        }
        if a == false {
            return "Deine Wahl zum Auftrag weicht ab. Lies die letzte Frage noch einmal und sag mit eigenen Worten, was du suchst."
        }
        if b == false {
            return "Beim kleinen Schritt wich deine Wahl ab. Vergleiche den Weg bei der Rückfrage und mache diesen Schritt noch einmal mit eigenen Worten."
        }
        if a == true && b == true {
            return "Beide Wahlen passen. Prüfe deinen eigenen Weg und die Schreibweise. Was möchtest du jetzt eingeben?"
        }
        if a == nil, b == nil, blätter.first?.ausgelassen == true, let nächste = vorschlag {
            return "Du hast eine Frage ausgelassen. Du kannst die Kurzaufgabe erneut versuchen oder hier weitermachen · " + nächste.titel
        }
        if verbleibend.isEmpty && a == nil && b == nil { return "Du hast beide Fragen ausgelassen. Dein erster Versuch bleibt erhalten. Du kannst jetzt selbst weiterarbeiten." }
        if a == true && verbleibend.isEmpty { return "Deine Wahl zum Auftrag passt. Prüfe den ersten Schritt deines Weges." }
        if a == true { return "Deine Wahl zum Auftrag passt. Prüfe jetzt einen Schritt oder versuche die Kurzaufgabe noch einmal." }
        if b == true { return "Der kleine Schritt passt. Erkläre dir die Frage noch einmal und prüfe deinen Eintrag." }
        if angabe == .eingabe { return "Du wolltest etwas anderes eingeben. Prüfe bei deinem neuen Eintrag auch die Schreibweise." }
        if angabe == .schritt { return "Probiere den kleinen Schritt zuerst. Du kannst auch direkt zur Eingabe gehen." }
        return "Sag zuerst, was du suchst. Du kannst die Frage zum Auftrag ausprobieren."
    }

    public var bericht: String {
        var zeilen = [String]()
        if let angabe { zeilen.append("Eigene Angabe zum ersten Versuch · " + angabe.text) }
        if !blätter.isEmpty {
            zeilen.append("Rückfragen nach der ersten Abgabe. Der Prüfhinweis zur ersten Abgabe kann bei der Wahl helfen.")
            zeilen += blätter.map(\.bericht)
        }
        if benutzt { zeilen.append("Die Ursache der ersten Abweichung bleibt offen.") }
        return zeilen.joined(separator: "\n")
    }

    mutating func anwenden(_ schritt: Schritt, id: Freiheft.Kennung, frage: Freifrage) -> Bool {
        guard id.ziel == frage.id, let paar = Self.katalog[id.ziel] else { return false }
        switch schritt {
        case .angeben(let wert):
            guard !benutzt else { return false }
            angabe = wert
        case .öffnen(let art):
            guard offen == nil && verbleibend.contains(art) else { return false }
            let f = art == .auftrag ? paar.auftrag : paar.grundlage
            var position: UInt64 = 17
            for c in (id.ziel + "." + art.rawValue).utf8 {
                position = position &* 131 &+ UInt64(c)
            }
            // Die Reihenfolge bleibt beim erneuten Laden erhalten. Der
            // nächste Versuch vertauscht die Positionen für dieselbe Frage.
            let i = Int((position ^ (position >> 9) ^ UInt64(truncatingIfNeeded: id.nummer)) & 1)
            blätter.append(Blatt(art: art, frage: f.text, optionen: i == 0 ? [f.richtig, f.anders] : [f.anders, f.richtig],
                                 passend: i, grund: f.erklärung))
        case .vorlesen(let art):
            guard let b = offen, b.art == art, !b.vorlesen, frage.fach != .englisch,
                  frage.fach != .franzoesisch else { return false }
            blätter[blätter.count - 1].vorlesen = true
        case .auslassen(let art):
            guard offen?.art == art else { return false }
            blätter[blätter.count - 1].ausgelassen = true
        case .bestätigen(let art, let i):
            guard let b = offen, b.art == art, b.optionen.indices.contains(i) else { return false }
            blätter[blätter.count - 1].wahl = i
        }
        return true
    }
}
