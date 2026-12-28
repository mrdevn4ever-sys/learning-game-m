/// Es werden nur die Vergleiche der ausdrücklich gemerkten Zahlenfelder
/// gespeichert. Keine Zahlen, Zeichenfolgen, Zeichnungen oder Entwürfe.
public struct Ateliervergleich: Codable, Equatable, Sendable {
    public enum Feld: String, Codable, Sendable { case frage, zwischen, zusatz }
    public enum Hilfe: String, Codable, Sendable { case tipp, weg, zwischenschritt, zusatzweg }
    public struct Spur: Codable, Equatable, Sendable {
        public private(set) var erste: Bool?
        public private(set) var letzte: Bool?
        public private(set) var abweichung = false
        mutating func merken(_ passt: Bool) {
            if erste == nil { erste = passt }
            letzte = passt
            if !passt { abweichung = true }
        }
        var gültig: Bool {
            guard let erste, let letzte else { return erste == nil && letzte == nil && !abweichung }
            return abweichung || (erste && letzte)
        }
        public var wort: String {
            guard let letzte else { return "kein Zahlenvergleich" }
            if letzte { return abweichung ? "nach Änderung passend" : "passend" }
            return erste == true ? "zuerst passend, zuletzt abweichend" : "zuletzt abweichend"
        }
    }
    public let aufgabe: String
    public private(set) var frage = Spur()
    public private(set) var zwischen = Spur()
    public private(set) var zusatz = Spur()
    public private(set) var tipp = false
    public private(set) var weg = false
    public private(set) var schritt = false
    public private(set) var erklärung = false

    public init(_ fall: Matheatelier) { aufgabe = fall.id }

    @discardableResult
    public mutating func vergleichen(_ feld: Feld, _ ergebnis: Matheatelier.Abgleich) -> Bool {
        guard ergebnis == .passt || ergebnis == .prüfen else { return false }
        switch feld {
        case .frage:
            frage.merken(ergebnis == .passt)
            // Ein Zusatz gehört immer zur letzten passenden Hauptantwort.
            if ergebnis == .prüfen { zusatz = Spur(); erklärung = false }
        case .zwischen:
            guard frage.letzte == false, schritt else { return false }
            zwischen.merken(ergebnis == .passt)
        case .zusatz:
            guard frage.letzte == true else { return false }
            zusatz.merken(ergebnis == .passt)
        }
        return true
    }

    public mutating func öffnen(_ hilfe: Hilfe) {
        switch hilfe {
        case .tipp: tipp = true
        case .weg: weg = true
        case .zwischenschritt: if frage.letzte == false { schritt = true }
        case .zusatzweg: if zusatz.letzte != nil { erklärung = true }
        }
    }

    var gültig: Bool {
        frage.gültig && frage.letzte != nil && zwischen.gültig && zusatz.gültig
            && (!schritt || frage.abweichung) && (zwischen.letzte == nil || schritt)
            && (zusatz.letzte == nil || frage.letzte == true) && (!erklärung || zusatz.letzte != nil)
    }

    public var text: String {
        var teile = ["Frage · " + frage.wort]
        if tipp { teile.append("Tipp geöffnet") }
        if weg { teile.append("Rechenweg geöffnet") }
        if schritt { teile.append("Zwischenschritt · " + zwischen.wort) }
        teile.append("Zusatz · " + zusatz.wort)
        if erklärung { teile.append("Erklärung zum Zusatz geöffnet") }
        return teile.joined(separator: ". ") + "."
    }

    /// Übungsabstände, keine Aussage über das Verstehen oder weitere Hilfe.
    public var tage: Int {
        if frage.abweichung || zusatz.abweichung || tipp || weg || erklärung { return 1 }
        return zusatz.letzte == true ? 7 : 3
    }

    public var anstoss: String {
        if frage.letzte == false {
            if zwischen.letzte == true { return "Der Zwischenschritt passte. Schau, welche Zahl die ganze Frage sucht." }
            return "Gehe die Geschichte Schritt für Schritt durch. Beim nächsten Versuch kannst du mit dem Tipp beginnen."
        }
        if zusatz.letzte == false { return "Vergleiche die beiden Fragen. Was ändert sich im Zusatz?" }
        if tage == 1 { return "Probiere eine ähnliche Frage mit anderen Zahlen. Decke den Rechenweg erst zum Vergleichen auf." }
        if tage == 3 { return "Probiere bei der nächsten Frage auch die Zusatzaufgabe." }
        return "Erkläre bei der nächsten Frage, wie du die Zahl überprüfen kannst."
    }
}

public struct Atelierplan: Equatable, Sendable {
    public struct Ziel: Hashable, Codable, Sendable {
        public let ort: Reisekanton
        public let klasse: Int
        public let reihe: Int
        public let stand: Int
        public let stelle: Int

        public var fall: Matheatelier? {
            guard (0..<3).contains(reihe), (0..<6).contains(stelle), (1...6).contains(klasse) else { return nil }
            return Atelierplan.reihen[klasse - 1][reihe][stelle]
        }
    }

    public enum Zug: Codable, Equatable, Sendable {
        case merken(Ateliervergleich, beginn: Int64)
        case entfernen
    }

    public struct Blatt: Sendable, Equatable {
        public let ziel: Ziel
        public let spur: Ateliervergleich
        public let zeit: Int64
        public let nachPause: Bool
        public var ab: Int64 { zeit + Int64(spur.tage) * 86_400 }
        public var nächstes: Ziel {
            Ziel(ort: ziel.ort, klasse: ziel.klasse, reihe: ziel.reihe,
                 stand: ziel.stand + 1, stelle: (ziel.stelle + 1) % 6)
        }
        public var bericht: String {
            let titel = ziel.fall?.titel ?? "Sachaufgabe"
            let ort = "\(ziel.ort.rawValue) · Klasse \(ziel.klasse) · \(titel) · Aufgabe \(ziel.stelle + 1)"
            let art = nachPause ? "nach Übungspause laut Gerätezeit" : "Beginn einer Reihe"
            return ort + " · " + art + ". " + spur.text
        }
    }

    private static let reihen = (1...6).map(Matheatelier.serien)
    private struct Reihe: Hashable, Sendable {
        let ort: Reisekanton
        let klasse: Int
        let thema: Int
    }

    private var geplant = [Reihe: Blatt]()
    private var version = [Reihe: Int]()
    public private(set) var blätter = [Blatt]()
    private var zuletzt: Int64 = 0
    private var unsicher = Set<Reihe>()
    public init() {}

    mutating func gerätezeit(_ jetzt: Int64) {
        guard !geplant.isEmpty else { zuletzt = 0; return }
        if jetzt < zuletzt { unsicher.formUnion(geplant.keys) }
        zuletzt = jetzt
    }
    public func uhrStimmt(_ jetzt: Int64) -> Bool {
        (1...253_402_300_799).contains(jetzt) && jetzt >= zuletzt
    }
    public func uhrStimmt(_ z: Ziel, jetzt: Int64) -> Bool {
        uhrStimmt(jetzt) && !unsicher.contains(Reihe(ort: z.ort, klasse: z.klasse, thema: z.reihe))
    }

    public func blatt(_ ort: Reisekanton, _ klasse: Int, _ thema: Int) -> Blatt? {
        geplant[Reihe(ort: ort, klasse: klasse, thema: thema)]
    }

    public func ziel(_ ort: Reisekanton, _ klasse: Int, _ thema: Int, _ stelle: Int) -> Ziel? {
        let reihe = Reihe(ort: ort, klasse: klasse, thema: thema)
        let ziel = Ziel(ort: ort, klasse: klasse, reihe: thema, stand: version[reihe] ?? 0, stelle: stelle)
        guard ziel.fall != nil else { return nil }
        return ziel
    }

    public func fällig(_ ort: Reisekanton, _ klasse: Int, jetzt: Int64) -> [Blatt] {
        guard uhrStimmt(jetzt) else { return [] }
        return (0..<3).compactMap { blatt(ort, klasse, $0) }.filter { $0.ab <= jetzt && uhrStimmt($0.ziel, jetzt: jetzt) }
    }

    public func möglich(_ z: Ziel, _ spur: Ateliervergleich, beginn: Int64, jetzt: Int64) -> Bool {
        guard uhrStimmt(z, jetzt: jetzt), beginn > 0, beginn <= jetzt,
              jetzt <= 253_402_300_799 - Int64(spur.tage) * 86_400,
              spur.gültig, z.fall?.id == spur.aufgabe,
              z == ziel(z.ort, z.klasse, z.reihe, z.stelle) else { return false }
        guard let b = blatt(z.ort, z.klasse, z.reihe) else { return true }
        return z == b.nächstes && beginn >= b.ab
    }

    mutating func anwenden(_ z: Ziel, _ zug: Zug, zeit: Int64) -> Bool {
        let reihe = Reihe(ort: z.ort, klasse: z.klasse, thema: z.reihe)
        switch zug {
        case .entfernen:
            guard zeit > 0, geplant[reihe]?.nächstes == z else { return false }
            geplant[reihe] = nil
            unsicher.remove(reihe)
        case .merken(let spur, let beginn):
            guard möglich(z, spur, beginn: beginn, jetzt: zeit) else { return false }
            let b = Blatt(ziel: z, spur: spur, zeit: zeit, nachPause: geplant[reihe] != nil)
            blätter.append(b)
            geplant[reihe] = b
        }
        version[reihe] = z.stand + 1
        gerätezeit(zeit)
        return true
    }
}
