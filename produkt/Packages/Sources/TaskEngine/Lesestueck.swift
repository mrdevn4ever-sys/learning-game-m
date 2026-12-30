/// Sprachwechsel der redaktionellen Lernseiten und Modultexte. Für unmarkierte
/// Antwortoptionen gilt die Sprache der Kartenstimme, für freie Eingaben keine
/// automatische Zuordnung. Die Aufteilung fügt weder Hilfen noch Lösungen ein.
public struct Lesestück: Sendable, Equatable {
    public let text: String
    public let fach: Reisefach

    // Auch Übersetzungen und der Ortsname in der Wetterfrage stehen in «…».
    // Ganze Zitate vergleichen, damit etwa «It’s cloudy in Zug.» Englisch bleibt.
    private static let deutsch: Set<String> = [
        "halb drei", "Das Velo", "Das Velo ist kleiner als das Auto.",
        "Nimm ein Handtuch mit und lass dein Handy daheim.",
        "Das Handy bleibt zu Hause, das Badetuch kommt mit", "Bevor wir losgingen, …",
        "eine grüne Tasche", "hinter", "bitte", "Wir treffen uns am Mittwoch um 14 Uhr.",
        "Mittwoch um zwei Uhr nachmittags", "zwanzig Taschen",
        "Der Kurs findet neu am Freitag um neun Uhr statt.", "Freitag, 9 Uhr",
        "Wie heisst du?", "Klatsche einmal!", "Ich mag", "Es ist", "Zug", "kann nicht",
        "Ich habe", "Ich brauche", "Kannst du das bitte noch einmal sagen?", "Setz dich",
        "am", "Ich schwimme", "Ich spiele Schach", "Ich spiele Tennis", "Sie spielt Tennis",
        "er", "Er spielt Fussball", "Wir spielen Tennis", "Kann ich mir … ausleihen?",
        "dein", "deine", "Klar!", "Tut mir leid, ich brauche es.", "weil", "Ich bin müde",
        "Ich habe schlecht geschlafen", "Ich trage einen Mantel", "es ist kalt",
        "Ich sehe", "Ich sehe einen Vogel", "Ich mag Äpfel", "Öffne", "Schliesse",
        "Ich tanze", "mein", "meine", "mein Etui", "das", "mein Velo", "Ich verstehe nicht",
        "Kannst du das bitte wiederholen?", "Wo wohnst du?", "Es ist heiss", "Es ist kalt",
        "Ich trinke", "Ich habe Durst", "Ich esse", "Ich habe Hunger",
        // Beispiele, Erklärungen, Anschlussfragen und Rückmeldungen zu Modulfragen.
        "Spring dreimal!", "Auf dem Sitz", "neben", "Ich kann schwimmen", "nur",
        "nur Dienstag", "bevor", "Mein Vater", "Ich sehe eine schwarze Katze",
        "In der Tasche", "es bleiben", "vor der Brücke", "Weit weg vom See", "sehr",
        "heiss", "nachdem wir die Suppe gekocht hatten", "nachdem", "deine Hände",
        "Ich hätte gern", "dorthin", "nicht"
    ]

    public static func aufteilen(_ text: String, fach: Reisefach) -> [Lesestück] {
        guard text.contains(where: { $0.isLetter || $0.isNumber }) else { return [] }
        let anweisung = [Self(text: text, fach: .deutsch)]
        guard fach == .englisch || fach == .franzoesisch else { return anweisung }

        var teile = [Self]()
        func anhängen(_ teil: Substring, _ sprache: Reisefach) {
            guard !teil.isEmpty else { return }
            // Zwischen zwei Sätzen soll ein Gedankenstrich keine eigene Stimme starten.
            let hatWort = teil.contains { $0.isLetter || $0.isNumber }
            let stimme = hatWort ? sprache : (teile.last?.fach ?? fach)
            if let zuletzt = teile.last, zuletzt.fach == stimme {
                teile[teile.count - 1] = Self(text: zuletzt.text + teil, fach: stimme)
            } else {
                teile.append(Self(text: String(teil), fach: stimme))
            }
        }

        var anfang = text.startIndex
        var offen: String.Index?
        for i in text.indices {
            switch text[i] {
            case "«":
                guard offen == nil else { return anweisung }
                offen = i
            case "»":
                guard let links = offen else { return anweisung }
                offen = nil
                let inhalt = text[text.index(after: links)..<i]
                guard inhalt.contains(where: \.isLetter), !deutsch.contains(String(inhalt)) else { continue }
                anhängen(text[anfang..<links], .deutsch)
                anfang = text.index(after: i)
                anhängen(text[links..<anfang], fach)
            default: break
            }
        }
        guard offen == nil else { return anweisung }
        anhängen(text[anfang...], .deutsch)
        return teile
    }
}

extension Lektionswahl {
    /// Nur die gerade sichtbare Frage. Beim ersten Lesen kann das Kind die
    /// Frage hören und den davor stehenden Lesetext selbst entziffern.
    public var lesefrage: (lesetext: String?, frage: String) {
        let text = neueFrage ?? frage
        // In den deutschen Wahlaufgaben steht die Lesestelle am Anfang.
        // Ein einzelnes Zitat im Auftrag («Wir», «steil») gehört zur Frage.
        guard id.hasPrefix("deutsch-"), text.first == "«",
              let ende = text.firstIndex(of: "»") else {
            return (nil, text)
        }
        let zitat = text[...ende]
        let rest = text[text.index(after: ende)...]
        guard zitat.contains(where: { $0.isLetter }), !zitat.dropFirst().contains("«"),
              rest.first == " ", rest.dropFirst().first?.isLetter == true else { return (nil, text) }
        var imZitat = false
        for zeichen in rest where zeichen == "«" || zeichen == "»" {
            guard (zeichen == "«") != imZitat else { return (nil, text) }
            imZitat.toggle()
        }
        guard !imZitat else { return (nil, text) }
        return (String(zitat), String(rest.dropFirst()))
    }
}
