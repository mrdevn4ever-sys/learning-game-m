/// Erlaubt nur die Schreibweise des gewählten Felds. Das Blatt sieht weder
/// die Rechenaufgabe des aktuellen Schritts noch die erwartete Antwort.
enum Bruchschrift {
    static func hinweis(_ eingabe: [String], aufgabe: Bool) -> String? {
        var rest = eingabe[...]
        var brüche = 0
        func nimm(_ zeichen: String) -> Bool {
            guard rest.first == zeichen else { return false }
            rest.removeFirst()
            return true
        }
        func ziffern() -> Int? {
            let gruppe = rest.prefix { $0.count == 1 && $0.first?.isNumber == true }
            guard (1...5).contains(gruppe.count), let zahl = Int(gruppe.joined()) else { return nil }
            rest = rest.dropFirst(gruppe.count)
            return zahl
        }
        func wert() -> String? {
            _ = nimm("−")
            guard let z = ziffern() else { return "Schreibe zuerst eine Zahl mit bis zu fünf Ziffern." }
            if aufgabe && z > 99 { return "Die Ausgangszahl über dem Bruchstrich oder die ganze Zahl darf höchstens 99 sein." }
            guard nimm("/") else { return nil }
            brüche += 1
            guard let n = ziffern(), n > 0 else {
                return "Nach dem Bruchstrich fehlt eine Zahl von 1 bis " + (aufgabe ? "24." : "99’999.")
            }
            if aufgabe && n > 24 { return "Als Nenner der Aufgabe kannst du 1 bis 24 wählen." }
            return nil
        }
        if let fehler = wert() { return fehler }
        if aufgabe {
            guard let zeichen = rest.first, ["+", "−", "×", "÷", "?"].contains(zeichen) else {
                return "Setze zwischen die Zahlen +, −, ×, ÷ oder zum Vergleichen ein Fragezeichen. / ist der Bruchstrich."
            }
            rest.removeFirst()
            let klammer = nimm("(")
            if let fehler = wert() { return fehler }
            if klammer && !nimm(")") { return "Schliesse die Klammer nach der zweiten Zahl." }
            if brüche == 0 { return "Schreibe mindestens eine der beiden Zahlen als Bruch, zum Beispiel 1/2." }
        }
        guard rest.isEmpty else {
            return aufgabe ? "Verwende zwei Zahlen und nur ein Rechenzeichen. Wähle ÷ zum Teilen." :
                "Gib hier eine ganze Zahl oder einen Bruch ein. Ein Bruch hat nur einen Bruchstrich."
        }
        return nil
    }
}
