import InputKit

/// Weitere Sicht auf dichte, offene Striche. Es wird kein Punkt auf dem
/// Blatt ergänzt, keine Verbindung gezeichnet und kein Feld übersprungen.
enum Schreibformen {
    typealias Punkt = StrokePoint
    typealias Linie = [Punkt]

    static func lesarten(_ input: StrokeInput) -> Set<String> {
        let linien = input.strokes
        guard (1...3).contains(linien.count) else { return [] }
        let alle = linien.flatMap { $0 }
        guard alle.count >= 24, let links = alle.map(\.x).min(), let rechts = alle.map(\.x).max(),
              let oben = alle.map(\.y).min(), let unten = alle.map(\.y).max() else { return [] }
        let breite = rechts - links, höhe = unten - oben
        let länge = max(breite, höhe)
        guard (18...2048).contains(länge) else { return [] }
        var lesarten = Set<String>()
        if let ziffer = DigitReader.druckschrift(input) { lesarten.insert(ziffer) }
        if let form = lage(input) { lesarten.insert(form) }
        if linien.count <= 2, linien.allSatisfy({ $0.count >= 12 }), alle.count >= 32,
           höhe >= 30, breite < 1.15 * höhe {
            // Zweite Ansicht für mässig geneigte und breit geschriebene
            // Zeichen. Jede Ansicht behält alle Punkte und ihre Zeiten.
            // Eine gerade Diagonale wird nicht zu einer Eins aufgerichtet.
            let anfang = alle[0], ende = alle[alle.count-1]
            let eng = linien.count == 1 && breite < 0.25 * höhe
            let neigung = (ende.x - anfang.x) / höhe
            let dicht = alle.count <= 512
            if dicht && (!eng || (abs(neigung) <= 0.20 && abs(ende.y - anfang.y) > 0.92 * höhe)) {
                for (faktor, schub) in [(1.0,0.12),(1.0,-0.12),(0.90,0.0),(1.12,0.0)] {
                    let sicht = StrokeInput(strokes: linien.map { linie in
                        linie.map { p in
                            Punkt(x: (p.x - links) * faktor + (p.y - oben) * schub,
                                  y: p.y - oben, elapsed: p.elapsed)
                        }
                    })
                    if let ziffer = DigitReader.druckschrift(sicht) { lesarten.insert(ziffer) }
                    if let ziffer = DigitReader().suggest(sicht), [0,1,3,4,5,7,8].contains(ziffer) {
                        lesarten.insert(String(ziffer))
                    }
                    if linien.count == 2 {
                        let xs = sicht.strokes.flatMap { $0 }.map(\.x)
                        if let minX = xs.min(), let maxX = xs.max(),
                           zweiteiligeNeun(sicht.strokes, minX, 0, maxX - minX, höhe) {
                            lesarten.insert("9")
                        }
                    }
                }
            }
        }
        if zweiteiligeNeun(linien, links, oben, breite, höhe) { lesarten.insert("9") }
        if linien.count == 1, schleifenZwei(alle, links, oben, breite, höhe) { lesarten.insert("2") }

        // Für mehrere mögliche Nähte jede einzeln prüfen. Bei verschiedenen
        // Lesarten gibt es weder Abstimmung noch einen häufigsten Vorschlag.
        for i in linien.indices.dropFirst() {
            guard let folge = weiter(linien[i - 1], linien[i], länge: länge) else { continue }
            var verbunden = linien
            verbunden.replaceSubrange((i - 1)...i, with: [folge])
            let neu = StrokeInput(strokes: verbunden)
            if let wert = SymbolReader().suggest(neu, expected: .digitsAndOperators) {
                lesarten.insert(wert)
            }
            if let ziffer = DigitReader.druckschrift(neu) { lesarten.insert(ziffer) }
            if let form = lage(neu) { lesarten.insert(form) }
            if zweiteiligeNeun(verbunden, links, oben, breite, höhe) { lesarten.insert("9") }
            if verbunden.count == 1, schleifenZwei(folge, links, oben, breite, höhe) {
                lesarten.insert("2")
            }
        }
        return lesarten
    }

    // Nur in der zweiten Ansicht. Eine geneigte Zeile kippt alle Zeichen
    // gemeinsam. Eine schmale Null behält nach dem Ausgleich dieselbe Naht.
    private static func lage(_ eingabe: StrokeInput) -> String? {
        let linien = eingabe.strokes
        guard let weg = linien.first, let a = weg.first, let b = weg.last else { return nil }
        if linien.count == 1 {
            guard weg.count >= 24, let oben = weg.map(\.y).min(), let unten = weg.map(\.y).max(),
                  let links = weg.map(\.x).min(), let rechts = weg.map(\.x).max() else { return nil }
            let h = unten - oben, w = rechts - links
            guard h >= 24 else { return nil }
            if (0.36...0.91).contains(w / h), abstand(a,b) <= 0.10 * h {
                for neigung in [0.0, 0.15, -0.15, 0.30, -0.30] {
                    let xs = weg.map { $0.x - links + neigung * ($0.y - oben) }
                    guard let l = xs.min(), let r = xs.max(), r - l > 0.30 * h else { continue }
                    let oval = zip(xs, weg).map { x, p in
                        Punkt(x: 66 * (x - l) / (r - l), y: 100 * (p.y - oben) / h, elapsed: p.elapsed)
                    }
                    if DigitReader().suggest(StrokeInput(strokes: [oval])) == 0 { return "0" }
                }
            }
            let dy = b.y - a.y, dx = b.x - a.x
            guard abs(dy) >= 0.98 * h, abs(dx) <= 0.26 * h,
                  weg.allSatisfy({ abs(($0.x - a.x) - dx * ($0.y - a.y) / dy) <= 0.042 * h })
            else { return nil }
            let gerade = weg.map { p in
                Punkt(x: p.x - dx * (p.y - a.y) / dy, y: p.y, elapsed: p.elapsed)
            }
            return DigitReader().suggest(StrokeInput(strokes: [gerade])) == 1 ? "1" : nil
        }
        guard (2...3).contains(linien.count), linien.contains(where: { $0.count >= 18 }) else { return nil }
        var gefunden = Set<String>()
        for faktor in [-0.14,0.14] {
            let norm = (1 + faktor * faktor).squareRoot()
            let gedreht = linien.map { linie in
                linie.map { p in
                    let x = p.x - a.x, y = p.y - a.y
                    return Punkt(x: (x - faktor * y) / norm, y: (y + faktor * x) / norm, elapsed: p.elapsed)
                }
            }
            let bild = StrokeInput(strokes: gedreht)
            if let wert = SymbolReader().suggest(bild, expected: .digitsAndOperators),
               ["+", "÷", "8"].contains(wert) { gefunden.insert(wert) }
        }
        return gefunden.count == 1 ? gefunden.first : nil
    }

    private static func abstand(_ a: Punkt, _ b: Punkt) -> Double {
        let x = a.x - b.x, y = a.y - b.y
        return (x * x + y * y).squareRoot()
    }

    // Kurze Aussetzer bei zügigem Schreiben. Die letzten und ersten
    // Messfenster müssen aufeinander zulaufen. Dieselbe geometrische Lücke
    // bei langsamen oder seitlich versetzten Strichen reicht nicht.
    private static func weiter(_ a: Linie, _ b: Linie, länge: Double) -> Linie? {
        guard a.count >= 10, b.count >= 10, let p = a.last, let q = b.first else { return nil }
        let d = abstand(p, q)
        guard d > 0, d <= 0.24 * länge else { return nil }
        let x = q.x - p.x, y = q.y - p.y
        let r = a[a.count - 5], s = b[4]
        let u = abstand(p, r), v = abstand(q, s)
        let t = p.elapsed - r.elapsed, w = s.elapsed - q.elapsed
        guard (0.005...0.24).contains(t), (0.005...0.24).contains(w),
              min(u, v) > 0.01 * länge, d <= 1.6 * (u + v),
              max(u / t, v / w) <= 6 * min(u / t, v / w),
              d / (u / t + v / w) <= 0.075 else { return nil }
        let an = (p.x - r.x) * x + (p.y - r.y) * y
        let ab = (s.x - q.x) * x + (s.y - q.y) * y
        guard an > 0.68 * u * d, ab > 0.68 * v * d else { return nil }
        // Kein zusätzliches Gewicht für die Pause und keine Scheinzeit.
        return a + b.map { Punkt(x: $0.x, y: $0.y, elapsed: p.elapsed + ($0.elapsed - q.elapsed)) }
    }

    /// Ein geschlossenes oberes Oval und ein nahezu gerader Abstrich
    /// an seiner rechten Seite. Das Oval wird ohne den Abstrich nochmals
    /// als vollständige Rundung geprüft. Ein Strich quer durch den Kreis
    /// oder ein Luftspalt liefert keine Lesart.
    private static func zweiteiligeNeun(_ linien: [Linie], _ x: Double, _ y: Double,
                                       _ breite: Double, _ höhe: Double) -> Bool {
        guard linien.count == 2, höhe >= 30, (0.32...0.9).contains(breite / höhe) else { return false }
        for i in 0...1 {
            let oval = linien[i], stab = linien[1-i]
            guard oval.count >= 18, stab.count >= 8,
                  let l = oval.map(\.x).min(), let r = oval.map(\.x).max(),
                  let o = oval.map(\.y).min(), let u = oval.map(\.y).max(),
                  o == y, l == x, (0.39...0.68).contains((u - o) / höhe),
                  r - l > 0.77 * breite, abstand(oval[0], oval[oval.count-1]) < 0.11 * höhe else { continue }
            let norm = oval.map { Punkt(x: 66 * ($0.x - l) / (r - l), y: 100 * ($0.y - o) / (u - o), elapsed: $0.elapsed) }
            // Die Neigung eines Ovals aus der seitlichen Verschiebung
            // der oberen und unteren Hälfte abschätzen. Die Rundungs-
            // prüfung selbst bleibt unverändert.
            let quer = norm.reduce(0.0) { $0 + ($1.x - 33) * ($1.y - 50) }
            let streuung = norm.reduce(0.0) { $0 + ($1.y - 50) * ($1.y - 50) }
            let schub = max(-0.25, min(0.25, quer / max(1, streuung)))
            let gerade = norm.map { Punkt(x: $0.x - schub * ($0.y - 50), y: $0.y, elapsed: $0.elapsed) }
            guard [norm, gerade].contains(where: { DigitReader().suggest(StrokeInput(strokes: [$0])) == 0 })
            else { continue }
            let a = stab[0], b = stab[stab.count-1]
            let start = a.y < b.y ? a : b, ende = a.y < b.y ? b : a
            let dy = ende.y - start.y, dx = ende.x - start.x
            guard dy >= 0.60 * höhe, start.y <= y + 0.35 * höhe, abs(dx) <= 0.32 * dy,
                  ende.x > x + 0.40 * breite,
                  stab.allSatisfy({ abs($0.x - start.x - dx * ($0.y - start.y) / dy) <= 0.05 * höhe }),
                  stab.filter({ $0.y < u }).allSatisfy({ $0.x > l + 0.64 * (r - l) }),
                  oval.contains(where: { p in stab.contains(where: { abstand($0,p) <= 0.055 * höhe }) })
            else { continue }
            return true
        }
        return false
    }

    /// Schreibschrift-Zwei. Die Kurve beginnt links oben, führt im Bogen
    /// nach rechts und diagonal zurück, kreuzt sich in einer kleinen
    /// Schleife unten links und endet rechts unten.
    private static func schleifenZwei(_ weg: Linie, _ x: Double, _ y: Double,
                                    _ breite: Double, _ höhe: Double) -> Bool {
        guard weg.count >= 32, höhe >= 30, (0.35...0.95).contains(breite / höhe),
              let a = weg.first, let b = weg.last, a.x < x + 0.32 * breite,
              (0.06...0.36).contains((a.y - y) / höhe),
              b.x > x + 0.78 * breite, b.y > y + 0.82 * höhe else { return false }
        let linie = weg.map { Punkt(x: ($0.x - x) / breite, y: ($0.y - y) / höhe, elapsed: $0.elapsed) }
        guard let oben = linie.firstIndex(where: { $0.y < 0.04 }),
              let rechts = linie[oben...].firstIndex(where: { $0.x > 0.78 && $0.y < 0.4 }),
              let mitte = linie[rechts...].firstIndex(where: { $0.y > 0.55 }),
              (0.20...0.88).contains(linie[mitte].x),
              let links = linie[mitte...].firstIndex(where: { $0.x < 0.24 && $0.y > 0.83 }),
              linie[links...].allSatisfy({ $0.y >= 0.69 }) else { return false }
        // Eine echte Kreuzung zwischen nicht benachbarten Segmenten,
        // keine zufällige Berührung an einem einzelnen Messpunkt.
        func seite(_ a: Punkt, _ b: Punkt, _ p: Punkt) -> Double {
            (b.x-a.x) * (p.y-a.y) - (b.y-a.y) * (p.x-a.x)
        }
        for i in links..<(linie.count-1) where linie[i].x < 0.48 && linie[i].y > 0.75 {
            let p = linie[i], q = linie[i+1]
            for j in linie.indices.dropFirst(i+5).dropLast() {
                let u = linie[j], v = linie[j+1]
                if seite(p,q,u) * seite(p,q,v) < 0 && seite(u,v,p) * seite(u,v,q) < 0 &&
                    linie[i...j].contains(where: { abstand($0,p) > 0.10 }) { return true }
            }
        }
        return false
    }
}
