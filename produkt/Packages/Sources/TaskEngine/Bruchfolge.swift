public extension Bruchwerkstatt {
    /// Eine verwandte Aufgabe ohne Zufall, gespeicherte Eingabe oder Verlauf.
    /// Ganze Zahlen bleiben auf ihrer Seite. Bei verschiedenen Vorzeichen
    /// muss für ein anderes Vergleichszeichen das Minus die Seite wechseln.
    var folge: Bruchwerkstatt {
        let paar = Nennerpaar(links: links.nenner, rechts: rechts.nenner)
        let nächste = Nennerpaar.nachfolger[paar] ?? paar
        let wechsel = art == .vergleichen && (links.zähler < 0) != (rechts.zähler < 0)
        let vorzeichenA = (wechsel ? rechts : links).zähler < 0 ? -1 : 1
        let vorzeichenB = (wechsel ? links : rechts).zähler < 0 ? -1 : 1
        let m = nächste.links
        let n = nächste.rechts

        // Zuerst im bisherigen Grössenbereich bleiben. Beispielsweise
        // brauchen zwei verschiedene Hälften oder ein Gleichstand bei
        // teilerfremden Nennern auch ganze Vielfache der Nenner.
        for erweitert in [false, true] {
            let obenA = links.nächsteZähler(m, erweitert: erweitert)
            let obenB = rechts.nächsteZähler(n, erweitert: erweitert)
            for a in obenA {
                for b in obenB {
                    let x = vorzeichenA * a
                    let y = vorzeichenB * b
                    guard passt(x, m, y, n) else { continue }
                    // Die normale Werkstatt erzeugt und prüft sämtliche
                    // Schritte. Auch bei zwei ganzen Zahlen steht ein /1.
                    if let neu = try? Self("\(x)/\(m) \(art.rawValue) \(y)/\(n)") { return neu }
                }
            }
        }
        // Im erweiterten Bereich stehen auf beiden Seiten unter anderem
        // 1, 2, 3 und 4 als Werte bereit. Für jede Rechenart gibt es damit
        // mehrere Lösungen je möglichem Vorzeichen und alle Vergleichsfälle.
        assertionFailure("Keine passende Bruchaufgabe im gültigen Zahlenbereich.")
        return self
    }

    private func passt(_ a: Int, _ m: Int, _ b: Int, _ n: Int) -> Bool {
        let z: Int
        let d: Int
        switch art {
        case .vergleichen:
            let alt = (links.zähler * rechts.nenner - rechts.zähler * links.nenner).signum()
            let neu = (a * n - b * m).signum()
            if a.signum() != b.signum() { return neu != alt }
            // Bei gleichen Vorzeichen kommen alle drei Zeichen zum Zug.
            return neu == (alt == 1 ? -1 : alt + 1)
        case .plus: (z, d) = (a * n + b * m, m * n)
        case .minus: (z, d) = (a * n - b * m, m * n)
        case .mal: (z, d) = (a * b, m * n)
        case .geteilt: (z, d) = (a * n, m * b)
        }
        guard let alt = ergebnis, z * alt.nenner != alt.zähler * d else { return false }
        if art == .plus || art == .minus {
            return alt.zähler < 0 ? z < 0 : z > 0
        }
        return true
    }
}

private extension Bruchwerkstatt.Bruch {
    func nächsteZähler(_ n: Int, erweitert: Bool) -> [Int] {
        // Bis 3 ganze Streifen und ein Rest ergeben höchstens 95 Stücke.
        let basis = n == 1 ? 0 : min(3, abs(zähler) / nenner) * n
        let anzahl = n == 1 ? 9 : n - 1
        let start = abs(zähler) % anzahl
        let werte = (0..<anzahl).map { basis + (start + $0) % anzahl + 1 }
        return erweitert ? werte + [n, 2 * n, 3 * n, 4 * n] : werte
    }
}

/// Nenner rotieren nur innerhalb derselben Erweiterungsart und eines
/// ähnlichen Zahlenraums. Bis 36 können die Streifen alle Teilstriche zeigen.
private struct Nennerpaar: Hashable {
    let links: Int
    let rechts: Int

    private struct Gruppe: Hashable {
        let ganzLinks: Bool
        let ganzRechts: Bool
        let erweiternLinks: Bool
        let erweiternRechts: Bool
        let teilerfremd: Bool
        let grenze: Int
    }

    private var gruppe: Gruppe {
        var a = links
        var b = rechts
        while b != 0 { (a, b) = (b, a % b) }
        let kgv = links / a * rechts
        // Bei zwei zu erweiternden, nicht teilerfremden Brüchen gäbe
        // es bis 12 nur 4 und 6 bzw. 6 und 4. Daher bis 24 zusammenfassen.
        let beide = kgv > links && kgv > rechts
        let klein = beide && a > 1 ? 24 : 12
        let grenze = [klein, 24, 36, 96].first { kgv <= $0 } ?? 552
        return Gruppe(ganzLinks: links == 1, ganzRechts: rechts == 1,
                      erweiternLinks: kgv > links, erweiternRechts: kgv > rechts,
                      teilerfremd: a == 1, grenze: grenze)
    }

    static let nachfolger: [Self: Self] = {
        let paare = (1...24).flatMap { m in (1...24).map { Self(links: m, rechts: $0) } }
        var tabelle = [Self: Self]()
        for ring in Dictionary(grouping: paare, by: \.gruppe).values {
            for i in ring.indices {
                tabelle[ring[i]] = ring[(i + 1) % ring.count]
            }
        }
        return tabelle
    }()
}
