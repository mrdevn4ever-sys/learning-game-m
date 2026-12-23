// Öffentliche Entwicklungsprobe. Die Rechnung entsteht ausschliesslich aus
// dem Aufgabentext. Erst zum Schluss wird die markierte Lösung verglichen.
import Foundation

@main
struct MatheProbe {
    struct Fehler: Error { let stufe: Int; let seed: UInt64; let meldung: String }

    static func zahlen(_ text: String) -> [Int] {
        var werte: [Int] = []
        var wert: Int?
        for byte in text.utf8 {
            if (48...57).contains(byte) {
                wert = (wert ?? 0) * 10 + Int(byte - 48)
            } else if byte != 39, let zahl = wert { // Tausendertrennzeichen
                werte.append(zahl)
                wert = nil
            }
        }
        if let wert { werte.append(wert) }
        return werte
    }

    enum Einheit {
        case zahl, minuten, meter, quadratmeter, kilometer, franken, rappen, uhrzeit

        func wert(_ text: String) -> Int? {
            let z = MatheProbe.zahlen(text)
            guard let a = z.first else { return nil }
            switch self {
            case .rappen:
                guard z.count == 2, z[1] < 100, z[1] % 5 == 0,
                      text == "Fr. \(a)." + (z[1] < 10 ? "0" : "") + String(z[1]) else { return nil }
                return a * 100 + z[1]
            case .uhrzeit:
                guard z.count == 2, a < 24, z[1] < 60, text == String(format: "%02d:%02d Uhr", a, z[1]) else { return nil }
                return a * 60 + z[1]
            case .zahl:
                let s = String(a)
                return text == (a < 1000 ? s : s.dropLast(3) + "'" + s.suffix(3)) ? a : nil
            case .minuten: return text == "\(a) min" ? a : nil
            case .meter: return text == "\(a) m" ? a : nil
            case .quadratmeter: return text == "\(a) m²" ? a : nil
            case .kilometer: return text == "\(a) km" ? a : nil
            case .franken: return text == "Fr. \(a)" ? a : nil
            }
        }
    }

    // Der Löser kennt weder den Seed noch die Reihenfolge der Familien.
    // Eine unbekannte Frage oder nicht ganzzahlige Lösung bricht die Probe ab.
    static func löse(_ frage: String, maximum: Int) -> (Int, Einheit, Int)? {
        let z = zahlen(frage)
        guard let a = z.first, frage.last == "?" else { return nil }
        if frage.hasPrefix("Wie viel ist das Doppelte"), z.count == 1 { return (a + a, .zahl, maximum) }
        guard z.count >= 2 else { return nil }
        let b = z[1]
        if frage.hasPrefix("Das Schiff "), z.count == 3, a < 24, b < 60 {
            return (a * 60 + b + z[2], .uhrzeit, 1_439)
        }
        if frage.hasPrefix("Dein Billett "), z.count == 4, b < 100, z[3] < 100 {
            let bezahlt = 100 * z[2] + z[3]
            return (bezahlt - 100 * a - b, .rappen, bezahlt - 1)
        }
        guard z.allSatisfy({ (1...maximum).contains($0) }) else { return nil }
        if z.count == 3 {
            let c = z[2]
            if frage.hasPrefix("Die Velotour "), b < c, a * b % c == 0 { return (a * b / c, .kilometer, a - 1) }
            if frage.hasPrefix("In Bern "), (a + b + c) % 3 == 0 { return ((a + b + c) / 3, .minuten, maximum) }
            if frage.contains("gleiche Hefte"), b * c % a == 0 { return (b * c / a, .franken, maximum) }
            if frage.contains("= □ +"), a + b <= maximum { return (a + b - c, .zahl, maximum) }
            return nil
        }
        guard z.count == 2 else { return nil }
        if frage.hasPrefix("Ein Rucksack "), b < 100, a * (100 - b) % 100 == 0 {
            return (a * (100 - b) / 100, .franken, a - 1)
        }
        if frage.hasPrefix("Der rechteckige Garten ") { return (a + b + a + b, .meter, maximum) }
        if frage.hasPrefix("Ein rechteckiges Beet ") { return (a * b, .quadratmeter, maximum) }
        if frage.hasPrefix("Im Zug ") { return (a * b, .zahl, maximum) }
        if frage.contains("Karten werden"), a % b == 0 { return (a / b, .zahl, maximum) }
        if frage.contains("+ □ =") { return (b - a, .zahl, maximum) }
        if frage.contains(" + ") { return (a + b, .zahl, maximum) }
        if frage.contains(" − ") || frage.hasPrefix("Am See ") { return (a - b, .zahl, maximum) }
        return nil
    }

    static func prüfe(_ stufe: Int) throws {
        let maximum = [20, 100, 1_000, 10_000, 100_000, 100_000][stufe - 1]
        var verteilung = [0, 0, 0]
        for seed in UInt64(0)..<1_000_000 {
            guard let k = ReiseMathe.karte(stufe: stufe, seed: seed),
                  k.id == "ma-v1-\(stufe)-\(seed)", k.stufe == stufe, k.fach == .mathematik,
                  k.antworten.count == 3, !k.tipp.isEmpty, !k.grund.isEmpty, k.tipp != k.grund,
                  let (ziel, einheit, grenze) = löse(k.frage, maximum: maximum) else {
                throw Fehler(stufe: stufe, seed: seed, meldung: "Ungültige oder unbekannte Frage")
            }
            // In den offenen Tipps steht nur bei den Uhrzeiten eine Zahl,
            // dort allein der Umrechnungsfaktor. Alle Optionen teilen die Einheit.
            guard zahlen(k.tipp) == (einheit == .uhrzeit ? [60] : []) else {
                throw Fehler(stufe: stufe, seed: seed, meldung: "Unerwartete Zahl im Tipp")
            }
            let werte = k.antworten.compactMap(einheit.wert)
            guard werte.count == 3, Set(werte).count == 3, werte.allSatisfy({ $0 >= 0 && $0 <= grenze }),
                  werte.firstIndex(of: ziel) == k.richtig else {
                throw Fehler(stufe: stufe, seed: seed, meldung: "\(k.frage) → \(k.antworten), erwartet \(ziel)")
            }
            verteilung[k.richtig] += 1
        }
        guard verteilung.allSatisfy({ (320_000...345_000).contains($0) }) else {
            throw Fehler(stufe: stufe, seed: 0, meldung: "Unausgewogene Positionen \(verteilung)")
        }
        print("Klasse \(stufe) bestanden. 1'000'000 Startwerte, Lösungspositionen \(verteilung)")
    }

    static func main() async throws {
        try await withThrowingTaskGroup(of: Void.self) { gruppe in
            for stufe in 1...6 {
                gruppe.addTask { try prüfe(stufe) }
            }
            try await gruppe.waitForAll()
        }
    }
}
