import Foundation

/// Die Unterscheidung bezieht sich auf das Gesuchte in einer Geschichte.
/// Zwei verschiedene Situationen können dieselbe Rechnung haben.
public enum Sachmodell: String, CaseIterable, Sendable, Codable {
    case zusammen, weg, unterschied, fehlen, gruppen, verteilen, packen

    public var titel: String {
        switch self {
        case .zusammen: "Zwei Mengen zusammenzählen"
        case .weg: "Etwas wegnehmen"
        case .unterschied: "Den Unterschied finden"
        case .fehlen: "Bis zum Ziel ergänzen"
        case .gruppen: "Gleich grosse Gruppen zusammenzählen"
        case .verteilen: "Gleichmässig verteilen"
        case .packen: "Gleich grosse Gruppen bilden"
        }
    }
    public var symbol: String {
        switch self {
        case .zusammen: "square.stack.3d.up"
        case .weg: "tray.and.arrow.up"
        case .unterschied: "chart.bar"
        case .fehlen: "scope"
        case .gruppen: "square.grid.3x3"
        case .verteilen: "person.3"
        case .packen: "shippingbox"
        }
    }
    public var zuerst: String {
        switch self {
        case .zusammen: "Eine Menge"
        case .weg: "Am Anfang"
        case .unterschied: "Grössere Menge"
        case .fehlen: "Ziel"
        case .gruppen: "Wie viele Gruppen?"
        case .verteilen, .packen: "Insgesamt"
        }
    }
    public var dann: String {
        switch self {
        case .zusammen: "Die andere Menge"
        case .weg: "So viel geht weg"
        case .unterschied: "Kleinere Menge"
        case .fehlen: "Schon vorhanden"
        case .gruppen, .packen: "Wie viele in jeder Gruppe?"
        case .verteilen: "Auf wie viele Gruppen?"
        }
    }
    public var gesucht: String {
        switch self {
        case .zusammen, .gruppen: "Wie viele sind es zusammen?"
        case .weg: "Wie viele bleiben übrig?"
        case .unterschied: "Wie gross ist der Unterschied?"
        case .fehlen: "Wie viele fehlen?"
        case .verteilen: "Wie viele bekommt jede Gruppe?"
        case .packen: "Wie viele Gruppen entstehen?"
        }
    }
    public var idee: String {
        switch self {
        case .zusammen: "Lege beide Mengen nebeneinander und zähle alle Dinge einmal."
        case .weg: "Zeichne die Menge vom Anfang. Streiche durch, was weggeht."
        case .unterschied: "Lege zwei Reihen untereinander. Welche Dinge haben keinen Partner?"
        case .fehlen: "Zeichne für jeden Platz am Ziel einen Kreis. Male aus, was schon da ist. Welche Kreise sind noch leer?"
        case .gruppen: "Zeichne für jede Gruppe eine Reihe. Gib jeder Reihe gleich viele Punkte."
        case .verteilen: "Zeichne für jede Gruppe einen Teller. Verteile der Reihe nach immer ein Stück, bis alles verteilt ist."
        case .packen: "Zeichne alle Dinge. Kreise immer so viele ein, wie in eine Gruppe gehören. Zähle die Kreise."
        }
    }
    public var art: Zahlenhilfe.Art {
        switch self {
        case .zusammen: .plus
        case .weg, .unterschied, .fehlen: .minus
        case .gruppen: .mal
        case .verteilen, .packen: .teilen
        }
    }
}

/// Aufgaben aus der eingebetteten Sammlung haben geprüfte Zahlenrollen.
/// Ein fremder Auftrag wird niemals anhand eines einzelnen Signalwortes gelöst.
public struct Sachfrage: Decodable, Sendable, Identifiable, Equatable {
    public let id: String
    public let klasse: Int
    public let frage, einheit, hinweis, probe: String
    let modell: Sachmodell
    let a, b: Int
    public var zahlen: [Int] {
        frage.split { !$0.isNumber }.compactMap { Int($0) }
    }

    private static let liste: [Self] = {
        guard let werte = try? JSONDecoder().decode([Self].self, from: Data(inhalt.utf8)),
              werte.count == 48, Set(werte.map(\.id)).count == 48 else { return [] }
        for k in 1...6 {
            for i in 1...4 {
                let id = "k\(k)-\(i)"
                guard let x = werte.first(where: { $0.id == id + "a" }),
                      let y = werte.first(where: { $0.id == id + "b" }),
                      x.klasse == k, y.klasse == k, x.modell == y.modell,
                      x.a != y.a || x.b != y.b else { return [] }
            }
        }
        for q in werte {
            guard !q.einheit.isEmpty, !q.hinweis.isEmpty, !q.probe.isEmpty,
                  q.zahlen.sorted() == [q.a, q.b].sorted(),
                  Sachweg.möglich(q.modell, q.a, q.b) else { return [] }
        }
        return werte
    }()

    public static func finden(_ id: String) -> Self? { liste.first { $0.id == id } }
    public static func angebot(_ klasse: Int) -> [Self] { liste.filter { $0.klasse == klasse } }

    public var andere: Self? {
        Self.finden(String(id.dropLast()) + (id.hasSuffix("a") ? "b" : "a"))
    }

    /// Bei einer eigenen Aufgabe zuerst im selben Schuljahr suchen.
    /// Wenn dieses Modell dort fehlt, wird die andere Klasse ausgewiesen.
    static func ähnlich(_ modell: Sachmodell, klasse: Int, a: Int, b: Int) -> Self? {
        let möglich = liste.filter {
            $0.modell == modell && [$0.a, $0.b].sorted() != [a, b].sorted()
        }
        return möglich.min { x, y in
            let links = abs(x.klasse - klasse), rechts = abs(y.klasse - klasse)
            if links == rechts { return x.id < y.id }
            return links < rechts
        }
    }
}
