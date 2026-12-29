import InputKit

extension Schriftleser {
    /// Neue Sicht nur für bislang offene Felder. Keine Verbindung zwischen
    /// Antwortfeldern. Auf dem Blatt bleiben beide Originalspuren unverändert.
    public static func lesen(_ input: StrokeInput, expected: ExpectedSymbols) -> String? {
        if let text = SymbolReader().suggest(input, expected: expected) {
            return bestätigen(text, input, expected)
        }
        // Eine schon erkannte Operation darf beim Wechsel des Alphabets
        // nicht als Ziffer umgedeutet werden.
        guard expected == .digitsAndOperators ||
                SymbolReader().suggest(input, expected: .digitsAndOperators) == nil,
              let spur = Schriftraster.spur(input) else { return nil }
        let raster = entscheid(spur, eindeutig)
        var möglich = Schreibformen.lesarten(input)
        if let ziel = raster, let text = geprüft(input, ziel, expected) {
            möglich.insert(text)
        }
        if möglich.isEmpty && raster == nil {
            return gespiegelt(input)
        }
        guard möglich.count == 1, let wahl = möglich.first,
              expected == .digitsAndOperators || Int(wahl) != nil,
              raster == nil || raster == wahl else { return nil }
        // Auch ein geometrisch geschlossener Bogen braucht Unterstützung
        // in der ursprünglichen Form mit der noch vorhandenen Lücke.
        let belegt = entscheid(spur) { werte in
            let eigene = zip(Schriftraster.vorlagen, werte)
                .filter { $0.0.0 == wahl }.map { $0.1 }.max() ?? -1
            return eigene >= 0.66 && eigene >= (werte.max() ?? 1) - 0.07
        }
        return belegt ? wahl : nil
    }

    /// Bei der Eingabe einer Zahl ist die Orientierung kein Lernziel.
    /// Nur die virtuelle Ansicht spiegeln, nie die gespeicherte Zeichnung.
    /// Die direkte Ansicht muss ergebnislos sein. In der Spiegelansicht
    /// müssen Form und Raster dieselbe asymmetrische Ziffer erkennen.
    private static func gespiegelt(_ input: StrokeInput) -> String? {
        guard input.strokes.allSatisfy({ $0.count >= 2 }) else { return nil }
        let bild = StrokeInput(strokes: input.strokes.map { linie in
            linie.map { p in StrokePoint(x: -p.x, y: p.y, elapsed: p.elapsed) }
        })
        guard let wert = SymbolReader().suggest(bild, expected: .digitsAndOperators),
              ["2","3","4","5","6","7","9"].contains(wert),
              let spur = Schriftraster.spur(bild), entscheid(spur, eindeutig) == wert else { return nil }
        return wert
    }

    /// Nur eine klare, bereits in der unveränderten Tinte sichtbare
    /// Form zulassen. Mehrere Stile einer Ziffer teilen sich einen Platz.
    private static func eindeutig(_ werte: [Float]) -> String? {
        var beste = [String: Float]()
        for (vorlage, wert) in zip(Schriftraster.vorlagen, werte) {
            beste[vorlage.0] = max(beste[vorlage.0] ?? -1, wert)
        }
        let rang = beste.sorted { $0.value > $1.value }
        guard rang.count >= 2, rang[0].value >= 0.79, rang[0].value - rang[1].value >= 0.065 else { return nil }
        return rang[0].key
    }

    private static func geprüft(_ input: StrokeInput, _ ziel: String, _ art: ExpectedSymbols) -> String? {
        let linien = input.strokes
        let alle = linien.flatMap { $0 }
        guard alle.count >= 24, let minX = alle.map(\.x).min(), let maxX = alle.map(\.x).max(),
              let minY = alle.map(\.y).min(), let maxY = alle.map(\.y).max() else { return nil }
        let länge = max(maxX - minX, maxY - minY)
        guard (18...2048).contains(länge) else { return nil }

        var varianten: [StrokeInput] = []
        for i in linien.indices.dropFirst() {
            if let paar = fortsetzung(linien[i - 1], linien[i], länge) {
                var neu = linien
                neu.replaceSubrange((i - 1)...i, with: [paar])
                varianten.append(StrokeInput(strokes: neu))
            }
        }
        // Dichte einteilige Ziffern können breiter oder schräger geschrieben
        // sein. Keine Scherung für ein einzelnes gerades Zeichen und keine
        // Wiederaufnahme einer schon mehrdeutigen Ziffer.
        if linien.count == 1, ziel != "1", Int(ziel) != nil,
           maxX - minX > 0.25 * länge, maxY - minY > 0.60 * länge,
           DigitReader().read(input).canDenoise {
            let mitte = (maxX + minX) / 2
            for (breite, schräg) in [(0.85,0.0),(1.15,0.0),(1.0,-0.15),(1.0,0.15)] {
                let weg = alle.map { p in
                    StrokePoint(x: mitte + (p.x - mitte) * breite + (p.y - minY) * schräg,
                                y: p.y, elapsed: p.elapsed)
                }
                varianten.append(StrokeInput(strokes: [weg]))
            }
        }
        var gefunden = false
        for eingabe in varianten {
            guard let text = SymbolReader().suggest(eingabe, expected: .digitsAndOperators) else { continue }
            guard text == ziel else { return nil }
            if art == .digits && SymbolReader().suggest(eingabe, expected: .digits) != ziel { return nil }
            gefunden = true
        }
        if gefunden { return ziel }
        return geteilteSpitze(linien, ziel, oben: minY, höhe: maxY - minY) ? ziel : nil
    }

    // An der Spitze der Eins und am Knick der Sieben ändert sich die
    // Richtung absichtlich. Nur bei eindeutigem Raster die einzelnen
    // Geraden prüfen. Die Striche bleiben getrennt, auch an der Ecke.
    private static func geteilteSpitze(_ linien: [[StrokePoint]], _ ziel: String,
                                       oben: Double, höhe: Double) -> Bool {
        guard ziel == "1" || ziel == "7", (2...3).contains(linien.count), höhe >= 30 else { return false }
        var kopf: (links: StrokePoint, rechts: StrokePoint)?
        var stab: (oben: StrokePoint, unten: StrokePoint)?
        var balken: (links: StrokePoint, rechts: StrokePoint)?
        let nähe = min(5, 0.05 * höhe)
        for linie in linien {
            guard linie.count >= 10, let a = linie.first, let b = linie.last,
                  b.elapsed > a.elapsed else { return false }
            let dx = b.x - a.x, dy = b.y - a.y
            let länge = (dx * dx + dy * dy).squareRoot()
            guard länge >= 0.20 * höhe else { return false }
            var weit = 0.0
            for p in linie {
                let x = p.x - a.x, y = p.y - a.y
                let ort = (x * dx + y * dy) / länge
                guard abs(x * dy - y * dx) <= 0.04 * höhe * länge,
                      ort >= weit - 0.04 * höhe, ort <= weit + 0.32 * länge else { return false }
                weit = max(weit, ort)
            }
            if abs(dy) >= 0.90 * höhe {
                guard stab == nil else { return false }
                stab = dy > 0 ? (a, b) : (b, a)
            } else {
                let (l, r) = dx > 0 ? (a, b) : (b, a)
                if r.y <= oben + nähe {
                    guard kopf == nil else { return false }
                    kopf = (l, r)
                } else {
                    guard balken == nil, abs(dy) <= 0.08 * höhe else { return false }
                    balken = (l, r)
                }
            }
        }
        guard let kopf, let stab, stab.oben.y <= oben + nähe else { return false }
        let x = kopf.rechts.x - stab.oben.x, y = kopf.rechts.y - stab.oben.y
        guard x * x + y * y <= nähe * nähe else { return false }
        let breite = (kopf.rechts.x - kopf.links.x) / höhe
        let anstieg = (kopf.links.y - kopf.rechts.y) / höhe
        let versatz = (stab.oben.x - stab.unten.x) / höhe
        if ziel == "1" {
            guard (0.20...0.55).contains(breite), (0.18...0.48).contains(anstieg),
                  abs(versatz) <= 0.15 else { return false }
        } else {
            guard (0.45...0.90).contains(breite), abs(anstieg) <= 0.10,
                  (0.30...0.70).contains(versatz) else { return false }
        }
        guard let balken else { return true }

        // Ein dritter Strich muss den Abstrich am Fuss der Eins oder
        // in der Mitte der Sieben von beiden Seiten erreichen.
        let lage = ziel == "1" ? 0.90...1.0 : 0.37...0.63
        let dy = stab.unten.y - stab.oben.y
        func abstand(_ p: StrokePoint) -> Double {
            let anteil = (p.y - stab.oben.y) / dy
            return p.x - (stab.oben.x + anteil * (stab.unten.x - stab.oben.x))
        }
        guard lage.contains((balken.links.y - oben) / höhe),
              lage.contains((balken.rechts.y - oben) / höhe),
              abstand(balken.links) <= -0.08 * höhe, abstand(balken.rechts) >= 0.08 * höhe else { return false }
        if ziel == "1" {
            let anteil = (stab.unten.x - balken.links.x) / (balken.rechts.x - balken.links.x)
            let fuss = balken.links.y + anteil * (balken.rechts.y - balken.links.y)
            return abs(fuss - stab.unten.y) <= nähe
        }
        return true
    }

    // Ausschliesslich aufeinanderfolgende Linien in Schreibrichtung.
    // Abstand und Richtung an der Naht werden in Originalpunkten geprüft.
    private static func fortsetzung(_ links: [StrokePoint], _ rechts: [StrokePoint],
                                    _ länge: Double) -> [StrokePoint]? {
        guard links.count >= 8, rechts.count >= 8, let a = links.last, let b = rechts.first,
              a.elapsed > links[0].elapsed, rechts[rechts.count - 1].elapsed > b.elapsed else { return nil }
        let dx = b.x - a.x, dy = b.y - a.y
        let spalt = (dx * dx + dy * dy).squareRoot()
        guard spalt <= min(14, 0.075 * länge) else { return nil }
        let r = links[links.count - 6], s = rechts[5]
        let ux = a.x - r.x, uy = a.y - r.y, vx = s.x - b.x, vy = s.y - b.y
        let u = (ux * ux + uy * uy).squareRoot(), v = (vx * vx + vy * vy).squareRoot()
        guard min(u,v) >= 0.008 * länge, ux * vx + uy * vy >= 0.55 * u * v else { return nil }
        if spalt > 0.012 * länge {
            guard ux * dx + uy * dy > 0.35 * u * spalt,
                  vx * dx + vy * dy > 0.35 * v * spalt else { return nil }
        }
        // Die Zeit läuft pro PencilKit-Strich. Die Lücke erhält keine
        // zusätzlichen Messpunkte und keine erfundene Dauer.
        return links + rechts.map { p in
            StrokePoint(x: p.x, y: p.y, elapsed: a.elapsed + (p.elapsed - b.elapsed))
        }
    }
}
