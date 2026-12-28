/// Ausschliesslich flüchtige Merkmale dieses Schrittes. Weder die Zahl
/// selbst noch ein freier Entwurf gehen in die Zusammenfassung ein.
public struct Bruchspur: Sendable, Equatable {
    public private(set) var tipp = false
    public private(set) var gezeigt = false
    public private(set) var anders = false
    public private(set) var kürzen = false
    public private(set) var eingabeUnklar = false
    public private(set) var einteilung = false
    public private(set) var passend = false
    public var fertig: Bool { gezeigt || passend }

    public init() {}

    public mutating func tippGesehen() {
        if !fertig { tipp = true }
    }

    public mutating func aufdecken() {
        if !fertig { gezeigt = true }
    }

    /// Weder die Eingabe selbst noch eine vermutete Fehlerursache wird behalten.
    public mutating func prüfen(_ wert: String, bei schritt: Bruchwerkstatt.Schritt)
        -> Bruchwerkstatt.Schritt.Rückmeldung? {
        guard !fertig else { return nil }
        let befund = schritt.prüfe(wert)
        switch befund {
        case .leer, .ungültig: eingabeUnklar = true
        case .anders: anders = true
        case .kürzen: kürzen = true
        case .passt: passend = true
        }
        return befund
    }

    public func abgeschlossen(eingeteilt: Bool) -> Self? {
        guard fertig else { return nil }
        var ende = self
        ende.einteilung = eingeteilt
        return ende
    }

    public var text: String {
        guard fertig else { return "Schritt noch offen." }
        var teile = [gezeigt ? "Lösung aufgedeckt." : "Passend eingegeben."]
        if tipp { teile.append("Tipp geöffnet.") }
        if einteilung { teile.append("Feinere Einteilung verwendet.") }
        if anders { teile.append("Ein Wert oder Zeichen wich ab.") }
        if kürzen { teile.append("Der Wert stimmte schon vor dem Kürzen.") }
        if eingabeUnklar { teile.append("Leeres Feld oder unklare Schreibweise blieb ohne Wertung.") }
        return teile.joined(separator: " ")
    }

    public static func zusammenfassung(_ alle: [Self]) -> String {
        let spuren = alle.filter(\.fertig)
        let hilfe = spuren.contains(where: \.einteilung) ? "ja" : "nein"
        var zeilen = [
            "Passend eingegeben · \(spuren.filter(\.passend).count)",
            "Lösung aufgedeckt · \(spuren.filter(\.gezeigt).count)",
            "Tipp geöffnet · \(spuren.filter(\.tipp).count)",
            "Anderer Wert oder anderes Zeichen · \(spuren.filter(\.anders).count)",
            "Gleicher Wert, noch zu kürzen · \(spuren.filter(\.kürzen).count)",
            "Streifen feiner eingeteilt · " + hilfe
        ]
        if spuren.contains(where: \.eingabeUnklar) {
            zeilen.append("Leere oder unklare Eingaben zählen nicht als falscher Wert.")
        }
        return zeilen.joined(separator: "\n")
    }
}

public extension Bruchspur {
    enum Weiter: Sendable, Equatable {
        case einteilung
        case schritt(Int)
        case ergebnis
    }

    /// Erst nach dem Aufdecken des gemeinsamen Nenners steht die optionale
    /// Streifenhilfe im Vordergrund. Die Einteilung bleibt eine eigene Wahl.
    func weiter(nach index: Int, in rechnung: Bruchwerkstatt) -> Weiter? {
        guard fertig, rechnung.schritte.indices.contains(index) else { return nil }
        if index + 1 == rechnung.schritte.count { return .ergebnis }
        if index == 0 && gezeigt && rechnung.gleichnamig != nil { return .einteilung }
        return .schritt(index + 1)
    }
}
