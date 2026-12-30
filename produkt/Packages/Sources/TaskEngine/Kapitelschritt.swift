import Foundation

/// Die zweite Frage bleibt an genau den Wortlaut der ursprünglichen
/// Kapitelaufgabe gebunden. Jede der drei Hilfen ist freiwillig.
public struct Kapitelschritt: Sendable, Equatable {
    public let id, frage, tipp, schritt, beispiel, prüfpunkt: String

    static func lesen(_ text: String) -> [String: Self]? {
        var liste = [String: Self]()
        for zeile in text.split(whereSeparator: \.isNewline) {
            let f = zeile.split(separator: "|", omittingEmptySubsequences: false).map(String.init)
            guard f.count == 6, liste[f[0]] == nil, !f[0].isEmpty,
                  Set(f.dropFirst()).count == 5,
                  f.dropFirst().allSatisfy({ (15...400).contains($0.count) &&
                      $0 == $0.trimmingCharacters(in: .whitespacesAndNewlines) }) else { return nil }
            liste[f[0]] = Self(id: f[0], frage: f[1], tipp: f[2], schritt: f[3], beispiel: f[4], prüfpunkt: f[5])
        }
        return liste.count == 64 ? liste : nil
    }

    private static let katalog = lesen(inhalt)

    public static func für(_ a: Transferaufgabe) -> Self? {
        guard let s = katalog?[a.id], s.frage == a.weiter else { return nil }
        return s
    }
}

public enum Kapitelhilfe: Int, Sendable, Equatable, Codable, CaseIterable {
    case tipp = 1, schritt, beispiel

    public var text: String {
        switch self {
        case .tipp: "Tipp"
        case .schritt: "Tipp und erster Schritt"
        case .beispiel: "Tipp, erster Schritt und Beispiel"
        }
    }
}

/// Der Entwurf bleibt beim Wechsel der ersten Selbstauskunft erreichbar.
/// Eine zugeklappte Hilfe bleibt eine bereits geöffnete Hilfe.
public struct Kapitelversuch: Sendable, Equatable {
    public private(set) var begonnen = false
    public private(set) var sichtbar: Kapitelhilfe?
    public private(set) var genutzt: Kapitelhilfe?
    public init() {}

    public var nächste: Kapitelhilfe? {
        guard begonnen else { return nil }
        return Kapitelhilfe(rawValue: (sichtbar?.rawValue ?? 0) + 1)
    }

    public mutating func beginnen() { begonnen = true }

    public mutating func weiter() {
        guard let stufe = nächste else { return }
        sichtbar = stufe
        if (genutzt?.rawValue ?? 0) < stufe.rawValue { genutzt = stufe }
    }

    public mutating func zudecken() { sichtbar = nil }

    public func zeigt(_ hilfe: Kapitelhilfe) -> Bool {
        (sichtbar?.rawValue ?? 0) >= hilfe.rawValue
    }
}

public extension Transfervergleich {
    /// Bei der nächsten Handlung zählt, was das Kind noch sieht.
    /// Die zuvor geöffneten Hilfen bleiben für den Eintrag vermerkt.
    func vorschlag(zu aufgabe: Transferaufgabe, tippOffen: Bool, beispielOffen: Bool) -> String? {
        switch einschätzung {
        case .gestützt:
            let zudecken = switch (tippOffen, beispielOffen) {
            case (true, true): "Decke den Tipp und das Beispiel zu. "
            case (true, false): "Decke den Tipp zu. "
            case (false, true): "Decke das Beispiel zu. "
            case (false, false): ""
            }
            return zudecken + "Zeig den entscheidenden Schritt noch einmal. " + aufgabe.prüfpunkt
        case .offen:
            switch (tippOffen, beispielOffen) {
            case (true, true): return "Decke das Beispiel zu. Probiere den ersten Schritt mit dem Tipp."
            case (true, false): return "Lies den Tipp noch einmal. Was kannst du als Erstes tun?"
            case (false, true): return "Suche im Beispiel den ersten Schritt. Decke das Beispiel zu und probiere es selbst."
            case (false, false): return "Lies noch einmal die Frage. Öffne den Tipp oder lass dir beim ersten Schritt helfen."
            }
        default: return vorschlag(zu: aufgabe)
        }
    }
}
