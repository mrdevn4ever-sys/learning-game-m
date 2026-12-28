import Foundation

extension ReiseMathe {
    /// Nur nach der bestätigten Wahl zeigen. Eine Abweichung ist beobachtbar,
    /// die Ursache der Abweichung lässt sich daraus nicht ableiten.
    public static func rückfrage(_ karte: Reisekarte, wahl: Int) -> String? {
        let prefix = "ma-v1-\(karte.stufe)-"
        guard karte.fach == .mathematik, karte.id.hasPrefix(prefix),
              let seed = UInt64(karte.id.dropFirst(prefix.count)),
              ReiseMathe.karte(stufe: karte.stufe, seed: seed) == karte,
              karte.antworten.indices.contains(wahl), wahl != karte.richtig else { return nil }
        let art = lernthema(stufe: karte.stufe, seed: seed)
        // Die Kennung allein genügt nicht. Nach dem vollständigen Vergleich
        // liegen hier ausschliesslich die festen Schreibweisen des Generators vor.
        func wert(_ text: String) -> Int? {
            switch art {
            case "uhr": return Matheatelier.Format.uhrzeit.lesen(text)
            case "geld": return Matheatelier.Format.hundertstel("Franken").lesen(text)
            case "preise", "rabatt": return Int(text.dropFirst(4))
            default:
                guard let zahl = text.split(separator: " ").first else { return nil }
                return Int(zahl.filter { $0 != "'" })
            }
        }
        guard let ist = wert(karte.antworten[wahl]), let soll = wert(karte.antworten[karte.richtig]) else { return nil }
        let abstand = ist - soll
        let n = abs(abstand)
        let einheit: String
        switch art {
        case "uhr", "mittelwert": einheit = n == 1 ? " Minute" : " Minuten"
        case "geld": einheit = " Rappen"
        case "umfang": einheit = " Meter"
        case "fläche": einheit = " Quadratmeter"
        case "anteil": einheit = " Kilometer"
        case "preise", "rabatt": einheit = " Franken"
        default: einheit = ""
        }
        let blick: String
        switch art {
        case "summe":
            if karte.stufe <= 2 {
                blick = n == 1 ? "Beginne bei der ersten Zahl. Der erste Schritt landet auf der nächsten Zahl." :
                    "Lege beide Mengen mit Plättchen. Bilde immer zuerst einen vollen Zehner, wenn das geht."
            } else {
                blick = "Lege Einer unter Einer und Zehner unter Zehner. Wo entsteht ein neuer Zehner?"
            }
        case "differenz": blick = "Gehe von der kleineren Zahl zur grösseren. Wie viele Schritte machst du?"
        case "enten": blick = "Streiche für jede weggeflogene Ente einen Punkt durch. Zähle nur die übrigen Punkte."
        case "ergänzen": blick = "Setze deine Zahl in die Lücke. Landest du vor oder nach der Zielzahl?"
        case "doppelt": blick = "Teile deine Wahl in zwei gleich grosse Gruppen. Hat jede so viele wie am Anfang?"
        case "reihen": blick = "Zeichne für jeden Wagen einen Strich. Gehe je Strich um die Plätze eines Wagens weiter."
        case "teilen": blick = "Stelle dir vor, jede Gruppe bekommt so viele Karten wie in deiner Wahl. Reichen alle Karten genau?"
        case "uhr": blick = "Gehe von deiner Ankunftszeit um die Fahrtdauer zurück. Wo müsstest du starten?"
        case "geld": blick = "Lege Preis und gewähltes Rückgeld zusammen. Vergleiche die Summe mit dem bezahlten Betrag."
        case "umfang": blick = "Fahre einmal um das Rechteck. Wie oft kommst du an einer langen und an einer kurzen Seite vorbei?"
        case "fläche": blick = "Zähle die Quadrate einer Reihe. Wie oft kommt diese Reihe vor?"
        case "anteil": blick = "Teile die ganze Strecke zuerst durch den Nenner. Wie viele solcher Teile brauchst du?"
        case "ausgleich": blick = "Setze deine Wahl ein. Vergleiche die beiden Summen links und rechts vom Gleichheitszeichen."
        case "preise": blick = "Bestimme zuerst den Preis eines einzigen Heftes. Wie viele Hefte brauchst du?"
        case "mittelwert": blick = "Nimm deine Zeit dreimal. Vergleiche das mit der Summe der drei Fahrzeiten."
        case "rabatt": blick = "Ergänze deinen Preis um den Rabattbetrag. Ergibt das den ursprünglichen Preis?"
        default: return nil
        }
        let ort = abstand > 0 ? "zu hoch" : "zu tief"
        return "Deine Wahl liegt um \(n)\(einheit) \(ort). " + blick
    }
}
