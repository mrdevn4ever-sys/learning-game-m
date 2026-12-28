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
        return gefunden ? ziel : nil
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
