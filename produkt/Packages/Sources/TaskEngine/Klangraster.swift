import Foundation

/// Eine Wiedergabe und eine gelegte Folge sind zwei verschiedene Ereignisse.
/// Der Vergleich kennt weder Mikrofon noch Lautstärke oder Verhalten des Kindes.
public struct Klangraster: Equatable, Sendable {
    public static let frage = "Höre die Vorlage und dann A und B. Wo beginnen die Töne an den gleichen Stellen, obwohl es schneller geht?"
    public static let zeichenhilfe = "Du kannst die Folgen als Zeichen öffnen. Von tief nach hoch hörst du C, D, E, F, G. Ein Strich steht für eine Pause."
    public static let anleitung = "Wähle A oder B. Baue dann die Vorlage mit acht Schlägen nach. Setze an jedem Platz einen Ton oder einen Strich. Vergleiche deine Folge und erfinde eine eigene Variante."

    public enum Ton: String, Codable, CaseIterable, Sendable {
        case c = "C", d = "D", e = "E", f = "F", g = "G", pause = "-"
        public var name: String { self == .pause ? "Pause" : rawValue }
        var hertz: Double {
            switch self {
            case .c: 261.6256
            case .d: 293.6648
            case .e: 329.6276
            case .f: 349.2282
            case .g: 391.9954
            case .pause: 0
            }
        }
    }

    public enum Spur: String, Codable, CaseIterable, Sendable {
        case vorlage = "Vorlage", a = "A", b = "B"
        public var tempo: Int { self == .vorlage ? 80 : 120 }
    }

    public enum Schritt: Equatable, Codable, Sendable {
        case gestartet(Spur), zeichen, wählen(Spur)
        case legen(Int, Ton), leeren, prüfen, verbessern
        case abwandeln, behalten, verwerfen, auslassen
    }

    public struct Vergleich: Equatable, Sendable {
        public let felder: [Ton]
        public let abstände: Bool
        public let gleich: Bool
        public let hilfen: Int
        public let mitZeichen: Bool
        public let hinweis: String

        fileprivate var stand: String {
            let muster = abstände ? "Einsätze passen" : "Einsätze verschieden"
            let höhe = gleich ? "Tonhöhen passen" : abstände ? "andere Tonhöhen" : "Tonhöhen offen"
            return muster + ", " + höhe + ". Hilfen · \(hilfen). " + (mitZeichen ? "Mit Zeichen." : "Ohne Zeichen.")
        }
    }

    public struct Wahl: Equatable, Sendable {
        public let spur: Spur
        public let passt: Bool
        public let mitZeichen: Bool
        public let hilfen: Int
        public let starts: Set<Spur>
    }

    private let ziel, anders: [Ton]
    public let lesart: Zählweise?
    /// Erst in der bewusst geöffneten Ansicht der ursprünglichen Aufgabe.
    public var zeichenNachVergleich: String? {
        guard wahl != nil || ausgelassen else { return nil }
        return ziel.enumerated().map { i, t in
            String(i + 1) + " " + bezeichnung(t)
        }.joined(separator: " · ")
    }

    public func bezeichnung(_ t: Ton) -> String {
        t == .pause ? (lesart?.strich ?? t.name) : t.name
    }
    let gleich: Spur
    public private(set) var starts = Set<Spur>()
    public private(set) var sichtbar = false
    public private(set) var wahl: Wahl?
    public private(set) var raster = [Ton?](repeating: nil, count: 8)
    public private(set) var erster, letzter: Vergleich?
    public private(set) var prüfungen = 0
    public private(set) var gestaltet = false
    public private(set) var variante: [Ton]?
    public private(set) var ausgelassen = false
    public private(set) var bearbeitet = true
    public var wählbar: Bool { sichtbar || starts.count == Spur.allCases.count }
    public var fertig: Bool { ausgelassen || (!bearbeitet && letzter != nil) }
    public var wiederholen: Bool {
        ausgelassen || wahl?.passt != true || erster?.gleich != true || letzter?.gleich != true
    }
    public var folge: [Ton]? {
        let werte = raster.compactMap { $0 }
        return werte.count == 8 && werte.contains(where: { $0 != .pause }) ? werte : nil
    }
    public var verändert: Bool { folge != nil && folge != letzter?.felder }
    /// Auch ein zuvor ungenauer Nachbau kann die gewünschte freie Fassung sein.
    public var alsVariante: Bool {
        guard gestaltet, let folge else { return false }
        return folge != ziel && folge != variante
    }
    public enum Lesestelle: Hashable, Sendable { case wahl, eingabe, vergleich, variante }

    /// Ein anderer Ton innerhalb der Bearbeitung soll die Auswahl nicht verschieben.
    /// Beim Wiedereinstieg ist kein voriger Bildschirminhalt bekannt.
    public func lesestelle(nach vorher: Self?) -> Lesestelle? {
        guard wahl != nil, !ausgelassen else { return nil }
        if let vorher, vorher.wahl == nil { return .wahl }
        if let vorher, vorher.bearbeitet == bearbeitet { return nil }
        if bearbeitet { return .eingabe }
        if variante != nil && (vorher == nil || vorher?.variante != variante) { return .variante }
        return hinweis != nil ? .vergleich : nil
    }

    public var hinweis: String? {
        guard !bearbeitet, let letzter else { return nil }
        return letzter.hinweis
    }

    init?(motiv: String, versuch: Int, code: String? = nil) {
        guard versuch > 0, motiv.utf8.count == 8 else { return nil }
        let töne = motiv.compactMap { Ton(rawValue: String($0)) }
        guard töne.count == 8, töne[0] != .pause, Set(töne).count >= 3,
              (1...4).contains(töne.filter({ $0 == .pause }).count) else { return nil }
        // Nur eine Pause und ihren Nachbarton vertauschen. Tonreihe, Länge,
        // Zahl der Anschläge und Tempo sind bei A und B identisch.
        let grenzen = (1..<7).filter { (töne[$0] == .pause) != (töne[$0 + 1] == .pause) }
        guard !grenzen.isEmpty else { return nil }
        let seed = motiv.utf8.enumerated().reduce(0) { $0 + ($1.offset + 1) * Int($1.element) }
        let i = grenzen[(seed + versuch % grenzen.count) % grenzen.count]
        var andere = töne
        andere.swapAt(i, i + 1)
        lesart = code.flatMap { Self.zählweise($0, motiv) }
        ziel = töne
        anders = andere
        gleich = seed.isMultiple(of: 2) == versuch.isMultiple(of: 2) ? .a : .b
    }

    func spur(_ s: Spur) -> [Ton] { s == .vorlage || s == gleich ? ziel : anders }
    public func bild(_ s: Spur) -> [Ton]? { sichtbar ? spur(s) : nil }
    public func klang(_ s: Spur) -> Data { Self.wav(spur(s), schnell: s != .vorlage) }
    public func eigenklang(schnell: Bool) -> Data? { folge.map { Self.wav($0, schnell: schnell) } }

    public func variantenklang(schnell: Bool) -> Data? { variante.map { Self.wav($0, schnell: schnell) } }

    public var vergleichstext: String? {
        guard let wahl else { return nil }
        let korrekt = wahl.passt ? "Das passt." : "Hör oder schau nochmals hin."
        if lesart != nil {
            return "\(korrekt) Bei \(gleich.rawValue) beginnen die Töne auf denselben Plätzen wie in der Vorlage. Beide Folgen sind schneller."
        }
        return "\(korrekt) Bei \(gleich.rawValue) bleiben die Pausen auf den gleichen Plätzen wie in der Vorlage. Beide Folgen sind schneller."
    }

    mutating func anwenden(_ schritt: Schritt, hilfen: Int) -> Bool {
        guard !ausgelassen, (0...3).contains(hilfen) else { return false }
        switch schritt {
        case .gestartet(let s) where !starts.contains(s):
            starts.insert(s)
        case .zeichen where !sichtbar:
            sichtbar = true
        case .wählen(let s) where wahl == nil && wählbar && s != .vorlage:
            wahl = Wahl(spur: s, passt: s == gleich, mitZeichen: sichtbar, hilfen: hilfen, starts: starts)
        case .legen(let i, let ton) where wahl != nil && bearbeitet && raster.indices.contains(i) && raster[i] != ton:
            raster[i] = ton
        case .leeren where bearbeitet && raster.contains(where: { $0 != nil }):
            raster = [Ton?](repeating: nil, count: 8)
        case .prüfen where wahl != nil && !gestaltet && bearbeitet && prüfungen < Int.max:
            guard let felder = folge else { return false }
            let v = prüfen(felder, hilfen: hilfen)
            prüfungen += 1
            if erster == nil { erster = v }
            letzter = v
            bearbeitet = false
        case .verbessern where !bearbeitet && letzter != nil:
            bearbeitet = true
        case .abwandeln where !bearbeitet && letzter != nil:
            bearbeitet = true
            gestaltet = true
        // Bisher gültige Journalfolgen bleiben auch dann lesbar, wenn die
        // alte Oberfläche eine Änderung zurück zur Vorlage gespeichert hat.
        case .behalten where gestaltet && (verändert || alsVariante):
            variante = folge
            zurück()
        case .verwerfen where bearbeitet && letzter != nil:
            zurück()
        case .auslassen where letzter == nil:
            ausgelassen = true
        default: return false
        }
        return true
    }

    private mutating func zurück() {
        if let letzter { raster = letzter.felder.map(Optional.some) }
        gestaltet = false
        bearbeitet = false
    }

    private func prüfen(_ f: [Ton], hilfen: Int) -> Vergleich {
        let stelle = ziel.indices.first { (ziel[$0] == .pause) != (f[$0] == .pause) }
        let tipp: String
        if let i = stelle, let lesart {
            tipp = "Schlag \(i + 1) · " + (ziel[i] == .pause ? lesart.hinweis :
                    "Hier beginnt ein neuer Ton. Wähle einen Buchstaben.")
        } else if let i = stelle {
            tipp = "Schlag \(i + 1) · " + (ziel[i] == .pause ? "Hier ist eine Pause. Lass Platz für die Stille." :
                    "Hier klingt etwas. Setze einen Ton und zähle die Schläge weiter.")
        } else if let i = ziel.indices.first(where: { ziel[$0] != f[$0] }) {
            let richtung = ziel[i].hertz > f[i].hertz ? "höher" : "tiefer"
            tipp = "Dein Rhythmus passt. Auf Schlag \(i + 1) klingt der Ton in der Vorlage \(richtung)."
        } else {
            tipp = "Rhythmus und Töne passen im Raster. Lies den Auftrag für deine eigene Variante nochmals. Was soll sich ändern?"
        }
        return Vergleich(felder: f, abstände: stelle == nil, gleich: ziel == f, hilfen: hilfen,
                         mitZeichen: sichtbar, hinweis: tipp)
    }

    public var bericht: String {
        var teile = ["Tempo der Vorlage · 80 Schläge pro Minute. A und B · 120. Eigenes Tempo nicht gemessen."]
        if let wahl {
            let art = wahl.mitZeichen ? "Mit Zeichen" : "Ohne Zeichen"
            let wert = wahl.passt ? "passt" : "weicht ab"
            teile.append("\(art) · \(wahl.starts.count) von 3 Spuren vor der Wahl gestartet. Hilfen · \(wahl.hilfen). Rhythmuswahl \(wahl.spur.rawValue) \(wert).")
        } else { teile.append("Keine Rhythmuswahl.") }
        if ausgelassen { teile.append("Raster ausgelassen.") }
        if let erster { teile.append("Erstes Raster · " + erster.stand) }
        if prüfungen > 1, let letzter { teile.append("Letztes Raster · " + letzter.stand) }
        if variante != nil { teile.append("Eigene Variante im Raster gespeichert, frei gestaltet.") }
        teile.append("Hören, Singen und eigene Ausführung sind nicht beobachtet.")
        return teile.joined(separator: " ")
    }
}

extension Klangraster {
    /// Acht gleich lange Schläge, lokale PCM-Synthese. Stille belegt einen
    /// ganzen Schlag. Jeder Anschlag hat eine kurze Ein- und Ausblendung.
    static func wav(_ töne: [Ton], schnell: Bool) -> Data {
        let rate = 16_000
        let schlag = rate * 60 / (schnell ? Spur.a.tempo : Spur.vorlage.tempo)
        let dauer = schlag * 3 / 4
        var pcm = [Int16](repeating: 0, count: töne.count * schlag)
        for (index, ton) in töne.enumerated() where ton != .pause {
            for j in 0..<dauer {
                let t = Double(j) / Double(rate)
                let phase = 2 * Double.pi * ton.hertz * t
                let kurve = min(1, Double(min(j, dauer - 1 - j)) / 180) * exp(-2 * t)
                let wert = 0.82 * sin(phase) + 0.18 * sin(2 * phase)
                pcm[index * schlag + j] = Int16(wert * kurve * 11_000).littleEndian
            }
        }
        var out = Data()
        func zahl(_ x: Int, _ länge: Int = 4) {
            for i in 0..<länge { out.append(UInt8(truncatingIfNeeded: x >> (8 * i))) }
        }
        let bytes = pcm.count * 2
        out.append(contentsOf: "RIFF".utf8)
        zahl(36 + bytes)
        out.append(contentsOf: "WAVEfmt ".utf8)
        zahl(16)
        zahl(1, 2)
        zahl(1, 2)
        zahl(rate)
        zahl(2 * rate)
        zahl(2, 2)
        zahl(16, 2)
        out.append(contentsOf: "data".utf8)
        zahl(bytes)
        pcm.withUnsafeBytes { out.append(contentsOf: $0) }
        return out
    }
}
