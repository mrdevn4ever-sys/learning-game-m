/// Geschlossenes Bedienmodell. Kein Zugriff auf Konten, Apps oder Dateien.
/// Die angezeigten Spielzeichen werden nur im geöffneten Blatt gehalten.
public struct Probegerät: Equatable, Sendable {
    public enum Taste: String, CaseIterable, Sendable {
        case ein = "Einschalten", aus = "Ausschalten", stempel = "Stempel", ende = "Beenden"
        case stern = "Stern", kreis = "Kreis", zähler = "Zähler", plus = "Plus", fenster = "Fenster"
        case fuchs = "Fuchs", hase = "Hase", mond = "Mond", baum = "Baum"
        case anmelden = "Anmelden", abmelden = "Abmelden"
        case wasser = "Wasser", land = "Land", alle = "Alle", hilfe = "Hilfe", neu = "Neu"
    }
    public let code: String
    public private(set) var an: Bool
    public private(set) var programm: Taste?
    public private(set) var offen = Set<Taste>()
    public private(set) var stempel = [Taste]()
    public private(set) var zahl = 0
    public private(set) var menü = false
    public private(set) var figur: Taste?
    public private(set) var bilder = [Taste]()
    public private(set) var angemeldet = false
    public private(set) var filter = Taste.wasser
    public private(set) var hilfe = false
    public private(set) var hinweis = ""

    public init?(_ code: String) {
        guard ["MI.2.3.a", "MI.2.3.b", "MI.2.3.d", "MI.2.3.g"].contains(code) else { return nil }
        self.code = code
        an = code != "MI.2.3.a"
    }

    public var karten: [String] {
        guard code == "MI.2.3.g" else { return [] }
        return (filter == .land ? [] : ["Steg"]) + (filter == .wasser ? [] : ["Zelt", "Höhle"])
    }

    public var tasten: [Taste] {
        var liste = [Taste]()
        switch code {
        case "MI.2.3.a":
            if !an { liste = [.ein] }
            else if programm == nil { liste = [.stempel, .aus] }
            else { liste = [.stern, .kreis, .ende] }
        case "MI.2.3.b":
            if angemeldet { liste = [.abmelden] }
            else {
                liste = [.fuchs, .hase]
                if figur != nil { liste += bilder.count == 2 ? [.anmelden] : [.mond, .baum] }
            }
        case "MI.2.3.d":
            if programm == nil || menü { liste = [.stempel, .zähler] }
            else { liste = programm == .zähler ? [.plus, .fenster] : [.stern, .kreis, .fenster] }
        case "MI.2.3.g": liste = [.wasser, .land, .alle, .hilfe]
        default: break
        }
        return liste + [.neu]
    }

    public var anzeige: String {
        switch code {
        case "MI.2.3.b":
            guard let figur else { return "Wähle ein Tier auf dem Übungsausweis." }
            if angemeldet { return "Willkommen, " + figur.rawValue }
            return ([figur.rawValue] + bilder.map(\.rawValue) + (hinweis.isEmpty ? [] : [hinweis])).joined(separator: " · ")
        case "MI.2.3.g":
            return filter.rawValue + " · " + karten.joined(separator: ", ")
        default:
            if !an { return "Gerät aus" }
            if menü { return "Wähle ein Fenster. Geöffnet sind " + offen.map(\.rawValue).sorted().joined(separator: ", ") + "." }
            if programm == .zähler { return "Zähler · \(zahl)" }
            if programm == .stempel {
                let blatt = stempel.isEmpty ? "leeres Blatt" : stempel.map(\.rawValue).joined(separator: ", ")
                return "Stempel · " + blatt + hinweis
            }
            return "Gerät an · Wähle ein Programm."
        }
    }

    @discardableResult
    public mutating func tippe(_ taste: Taste) -> Bool {
        guard tasten.contains(taste) else { return false }
        switch taste {
        case .neu, .aus, .abmelden:
            guard let start = Self(code) else { return false }
            self = start
        case .ein: an = true
        case .stempel, .zähler:
            programm = taste
            offen.insert(taste)
            menü = false
        case .ende:
            programm = nil
            offen.removeAll()
        case .fenster: menü = true
        case .plus: zahl = min(99, zahl + 1)
        case .stern, .kreis:
            if stempel.count < 12 { stempel.append(taste) }
            if stempel.count == 12 { hinweis = " · Blatt voll. Mit «Neu» beginnst du wieder von vorne." }
        case .fuchs, .hase:
            figur = taste
            bilder = []
            hinweis = ""
        case .mond, .baum:
            hinweis = ""
            bilder.append(taste)
        case .anmelden:
            angemeldet = bilder == (figur == .fuchs ? [.mond, .baum] : [.baum, .mond])
            bilder = []
            if !angemeldet { hinweis = "Das passt noch nicht. Vergleiche die Reihenfolge mit dem Ausweis." }
        case .wasser, .land, .alle: filter = taste
        case .hilfe: hilfe.toggle()
        }
        return true
    }
}
