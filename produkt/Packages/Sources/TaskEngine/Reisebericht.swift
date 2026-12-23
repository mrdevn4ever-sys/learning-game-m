import Foundation

/// Exportiert nur die bewusst bestätigten Wahlen der Lernreise ohne
/// Profilnamen, Handschrift, Stimmdaten, offene Entwürfe oder Ranglisten.
public extension Lernreise {
    func bericht() -> String {
        var zeilen = [
            "Chnobel · Lernreise",
            "Auswahlaufgaben · Version 1",
            "Die Daten stammen von der Geräteuhr. Die Auswahl belegt weder eine freie Antwort noch eine praktische Ausführung.",
            "Tipp und Vorlesewunsch beziehen sich auf diese einzelne Abgabe."
        ]
        if verlauf.isEmpty { zeilen.append("Noch keine bestätigten Antworten.") }
        let format = ISO8601DateFormatter()
        for a in verlauf {
            let k = a.karte
            let zeit = format.string(from: Date(timeIntervalSince1970: TimeInterval(a.zeit)))
            zeilen.append("")
            zeilen.append("\(zeit) · \(a.kanton.rawValue) · \(k.stufe). Klasse · \(k.fach.titel) · \(k.id)")
            zeilen.append(k.frage)
            zeilen.append("Gewählt wurde «" + k.antworten[a.wahl] + "».")
            zeilen.append(a.passt ? "Die Wahl passt." : "Hier passt «" + k.antworten[k.richtig] + "».")
            zeilen.append(k.grund)
            if a.mitTipp { zeilen.append("Tipp geöffnet.") }
            if a.tonAngefordert { zeilen.append("Vorlesen angefordert.") }
        }
        return zeilen.joined(separator: "\n")
    }
}

public extension Reisekarte {
    /// Rechenzeichen sind bei Systemstimmen und VoiceOver abhängig von der
    /// Einstellung für Satzzeichen. Auch die Leerstelle muss hörbar bleiben.
    func sprechtext(_ text: String) -> String {
        Self.sprechtext(text, fach: fach)
    }

    static func sprechtext(_ text: String, fach: Reisefach) -> String {
        guard fach == .mathematik else { return text }
        var satz = text.replacingOccurrences(of: "'", with: "")
        for (zeichen, wort) in [("= ?", "gleich wie viel?"), ("□", "Lücke"), ("+", "plus"), ("−", "minus"), ("=", "gleich"),
                                ("÷", "geteilt durch"), ("×", "mal"), ("m²", "Quadratmeter"),
                                (" %", " Prozent")] {
            satz = satz.replacingOccurrences(of: zeichen, with: wort)
        }
        satz = satz.replacingOccurrences(of: #"(\d+)/(\d+)"#, with: "$1 von $2 Teilen",
                                         options: .regularExpression)
        satz = satz.replacingOccurrences(of: #"Fr\. (\d+)\.(\d\d)"#, with: "$1 Franken und $2 Rappen",
                                         options: .regularExpression)
        satz = satz.replacingOccurrences(of: #"Fr\. (\d+)"#, with: "$1 Franken", options: .regularExpression)
        satz = satz.replacingOccurrences(of: #"(\d+):(\d+) Uhr"#, with: "$1 Uhr $2", options: .regularExpression)
        satz = satz.replacingOccurrences(of: #"(\d+) m\b"#, with: "$1 Meter", options: .regularExpression)
        satz = satz.replacingOccurrences(of: #"(\d+) km\b"#, with: "$1 Kilometer", options: .regularExpression)
        return satz.replacingOccurrences(of: #"(\d+) min\b"#, with: "$1 Minuten", options: .regularExpression)
    }

    var vorlesetext: String {
        let optionen = antworten.enumerated().map { "Antwort \($0.offset + 1). " + $0.element + "." }
        return sprechtext(([frage] + optionen).joined(separator: " "))
    }
}
