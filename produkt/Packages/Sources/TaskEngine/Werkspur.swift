import Foundation

/// Ein protokollierter Entwurf ist keine Beobachtung der Ausführung.
/// Im Journal stehen Auswahlwerte, keine Schülertexte oder Fotos.
public struct Werkspur: Equatable, Sendable {
    public enum Blick: String, CaseIterable, Codable, Sendable {
        case ja = "Ja", nein = "Noch nicht", offen = "Kann ich nicht sagen"
    }
    public enum Grund: String, CaseIterable, Codable, Sendable {
        case merkmal = "Ich möchte das Merkmal deutlicher zeigen."
        case material = "Ich möchte anderes Material ausprobieren."
        case einfacher = "Ich suche einen einfacheren Weg."
        case vergleichen = "Ich will die Wirkung vergleichen."
        case eigener = "Ich habe einen anderen Grund."
        case offen = "Ich lasse den Grund offen."
    }
    public enum Zug: Codable, Equatable, Sendable {
        case beginnen(Int), einschätzen(Blick), ändern(Int, Grund), beenden, auslassen
        case bild(Kontrasttafel.Zug), falten(Faltprobe.Zug)
    }
    public struct Schritt: Equatable, Sendable {
        public let idee: Int
        public let grund: Grund?
        public let hilfen: Int
        public fileprivate(set) var ersterBlick: Blick?
        public fileprivate(set) var hilfenBeimBlick: Int?
        public fileprivate(set) var blick: Blick?
    }
    public let ideen: [String]
    public let merkmal: String
    public private(set) var schritte = [Schritt]()
    public private(set) var beendet = false
    public private(set) var bild: Kontrasttafel?
    public private(set) var falten: Faltprobe?
    public var aktuell: Schritt? { schritte.last }
    public var fertig: Bool { beendet }
    public var wiederholen: Bool { schritte.isEmpty || schritte.last?.blick == .nein }

    init?(_ s: Lernstation) {
        guard s.werkstation, let ideen = s.ideen, ideen.count == 2, Set(ideen).count == 2,
              let merkmal = s.merkmal, merkmal.hasSuffix("?") else { return nil }
        self.ideen = ideen + ["Ich probiere meine eigene Idee."]
        self.merkmal = merkmal
        if s.fach == .gestalten { bild = Kontrasttafel() }
        else { falten = Faltprobe() }
    }

    mutating func anwenden(_ zug: Zug, hilfen: Int) -> Bool {
        guard (0...3).contains(hilfen) else { return false }
        switch zug {
        case .beginnen(let i) where !beendet && schritte.isEmpty && ideen.indices.contains(i):
            schritte.append(Schritt(idee: i, grund: nil, hilfen: hilfen))
        case .einschätzen(let b) where !beendet && !schritte.isEmpty && aktuell?.blick != b:
            let i = schritte.count - 1
            if schritte[i].ersterBlick == nil {
                schritte[i].ersterBlick = b
                schritte[i].hilfenBeimBlick = hilfen
            }
            schritte[i].blick = b
        case .ändern(let i, let grund) where !beendet && aktuell?.blick != nil && ideen.indices.contains(i):
            schritte.append(Schritt(idee: i, grund: grund, hilfen: hilfen))
        case .beenden where !beendet && aktuell?.blick != nil:
            beendet = true
        case .auslassen where !beendet && schritte.isEmpty:
            beendet = true
        case .bild(let z):
            guard var b = bild, b.anwenden(z) else { return false }
            bild = b
        case .falten(let z):
            guard var f = falten, f.anwenden(z) else { return false }
            falten = f
        default: return false
        }
        return true
    }

    public var hinweis: String {
        guard let erster = schritte.first, let b = aktuell?.blick else { return "Vergleiche deine Idee mit der Frage zum Werk." }
        if b == .offen { return "Zeige jemandem, wo du unsicher bist. Woran könntet ihr das Merkmal erkennen?" }
        if b == .nein { return "Ändere eine Sache und vergleiche dieselbe Stelle nochmals." }
        if erster.blick == .nein { return "Du siehst jetzt einen Unterschied. Welche Änderung hat dabei geholfen?" }
        return "Zeige, woran du das erkennst. Wie würdest du dasselbe Ziel anders erreichen?"
    }

    public func text(_ s: Schritt) -> String {
        var teile = [ideen[s.idee]]
        if let g = s.grund { teile.append(g.rawValue) }
        teile.append("Hilfen beim Planen · \(s.hilfen).")
        if let a = s.ersterBlick, let zahl = s.hilfenBeimBlick {
            teile.append("Erste Einschätzung · " + a.rawValue + ". Hilfen bis dahin · " + String(zahl) + ".")
            if let b = s.blick, b != a { teile.append("Geänderte Einschätzung · " + b.rawValue + ".") }
        }
        return teile.joined(separator: " ")
    }

    public var bericht: String {
        var teile = [String]()
        if let erster = schritte.first, let letzter = schritte.last {
            teile += ["Frage zum Werk · " + merkmal, "Erste Idee · " + text(erster)]
            if schritte.count > 1 { teile += ["Überarbeitungen · \(schritte.count - 1). Letzter Plan · " + text(letzter)] }
        } else { teile.append("Keine Werkidee eingetragen.") }
        if let bild, bild.begonnen { teile.append(bild.bericht) }
        if let falten, !falten.reihe.isEmpty { teile.append(falten.bericht) }
        teile.append("Eine Wahl und eigene Angaben belegen weder selbständige Herstellung noch sicheren Werkzeuggebrauch.")
        return teile.joined(separator: " ")
    }
}
