import Foundation

/// Gegenstand ist der kurze Text auf der Karte. Eine fehlende Angabe
/// erlaubt kein Urteil über die Welt. Diese Runde bleibt in der Ansicht.
public struct Quellenweg: Equatable, Sendable, Identifiable {
    public var id: String { karte.id }
    public enum Urteil: Int, CaseIterable, Sendable {
        case belegt, widerspricht, offen

        public var titel: String {
            switch self {
            case .belegt: "Das steht so im Text"
            case .widerspricht: "Der Text sagt etwas anderes"
            case .offen: "Dazu fehlt eine Angabe"
            }
        }
    }

    struct Satz: Equatable, Sendable {
        let stelle: String
        let aussagen: [String]
        let lücke: String
    }

    static func lesen(_ text: String) -> [String: Satz]? {
        let karten = Wissensbibliothek.nachID
        guard karten.count == 120 else { return nil }
        var liste = [String: Satz]()
        var texte = Set<String>()
        for zeile in text.split(whereSeparator: \.isNewline) {
            let f = zeile.split(separator: "|", omittingEmptySubsequences: false).map(String.init)
            guard f.count == 6, let k = karten[f[0]], liste[k.id] == nil,
                  f[1].count >= 8, k.beleg.contains(f[1]) else { return nil }
            for s in f.dropFirst(2) {
                guard (15...115).contains(s.count), s == s.trimmingCharacters(in: .whitespaces),
                      !s.contains("://"), !s.contains("@"), texte.insert(s).inserted else { return nil }
            }
            liste[k.id] = Satz(stelle: f[1], aussagen: Array(f[2...4]), lücke: f[5])
        }
        return liste.count == karten.count ? liste : nil
    }

    private static let register = lesen(inhalt)
    private static let folgen: [[Urteil]] = [
        [.belegt, .widerspricht, .offen], [.belegt, .offen, .widerspricht],
        [.widerspricht, .belegt, .offen], [.widerspricht, .offen, .belegt],
        [.offen, .belegt, .widerspricht], [.offen, .widerspricht, .belegt]
    ]

    public let karte: Wissenskarte
    private let satz: Satz
    private let folge: [Urteil]
    public private(set) var nummer = 1
    public private(set) var wahl: Urteil?
    public private(set) var hilfen = 0
    public private(set) var vorher: Urteil?
    public var versucht: Bool { vorher != nil }
    public private(set) var aufgedeckt = false
    public private(set) var fertig = false

    public init?(_ karte: Wissenskarte, reihenfolge: Int = Int.random(in: 0..<6)) {
        guard Wissensbibliothek.nachID[karte.id] == karte,
              let satz = Self.register?[karte.id], Self.folgen.indices.contains(reihenfolge) else { return nil }
        self.karte = karte
        self.satz = satz
        folge = Self.folgen[reihenfolge]
    }

    private var lösung: Urteil { folge[nummer - 1] }
    public var aussage: String { satz.aussagen[lösung.rawValue] }
    public var titel: String { "Aussage \(nummer) von \(folge.count)" }
    public var weitere: Bool { fertig && nummer < folge.count }
    public var spur: String? {
        guard hilfen >= 1, !fertig else { return nil }
        return "Schau auf diese Stelle im Text. «" + satz.stelle + "»"
    }
    public var schritt: String? {
        guard hilfen >= 2, !fertig else { return nil }
        return "Vergleiche die Aussage mit diesem Satz. «" + satz.aussagen[0] +
            "» Sagen beide dasselbe? Widersprechen sie sich? Oder brauchst du noch eine Angabe?"
    }
    public var rückfrage: String? {
        guard let vorher, !fertig else { return nil }
        switch vorher {
        case .belegt:
            return "Du meinst, das steht da. Finde die Stelle, die genau diese Aussage stützt. Fehlt etwas oder steht dort etwas anderes?"
        case .widerspricht:
            return "Du vermutest einen Widerspruch. Sagt der Text wirklich das Gegenteil? Eine fehlende Angabe allein ist kein Widerspruch."
        case .offen:
            return "Du vermisst eine Angabe. Vergleiche die Wörter noch einmal. Manchmal ist dasselbe anders gesagt oder ein Unterschied lässt sich direkt zeigen."
        }
    }
    public var ergebnis: String? {
        guard fertig else { return nil }
        let art = aufgedeckt ? "Zum Vergleichen aufgedeckt." :
            versucht ? "Beim neuen Versuch passt es." : "Deine Wahl passt."
        let hilfe = hilfen == 0 ? "" : hilfen == 1 ? " Die Textstelle war offen." : " Der Vergleichssatz war offen."
        return art + hilfe + " " + lösung.titel + "."
    }
    public var grund: String? {
        guard fertig else { return nil }
        switch lösung {
        case .belegt:
            return "Im Lesetext findest du «" + satz.stelle + "». Die Aussage gibt das mit eigenen Worten wieder."
        case .widerspricht:
            return "Vergleiche «" + satz.stelle + "» mit der Aussage. Zum Text passt dagegen dieser Satz. «" +
                satz.aussagen[0] + "»"
        case .offen:
            return satz.lücke + " Der Text reicht für diese Entscheidung nicht aus."
        }
    }

    public var lesetext: String {
        var teile = ["Lesetext von Chnobel.", karte.beleg, titel + ".", aussage]
        if let ergebnis, let grund { teile += [ergebnis, grund] }
        else {
            if let rückfrage { teile.append(rückfrage) }
            if let spur { teile.append(spur) }
            if let schritt { teile.append(schritt) }
            teile += Urteil.allCases.map { $0.titel + "." }
        }
        return teile.joined(separator: "\n")
    }

    public mutating func wählen(_ meinung: Urteil) {
        if !fertig { wahl = meinung }
    }

    public mutating func prüfen() {
        guard !fertig, let wahl else { return }
        if wahl == lösung { fertig = true }
        else { vorher = wahl; self.wahl = nil }
    }

    public mutating func helfen() {
        guard !fertig else { return }
        if hilfen < 2 { hilfen += 1 }
        else { aufgedeckt = true; fertig = true; wahl = nil }
    }

    public mutating func weiter() {
        guard weitere else { return }
        nummer += 1
        wahl = nil
        hilfen = 0
        vorher = nil
        fertig = false
        aufgedeckt = false
    }
}
