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
