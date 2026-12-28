/// Karten zu den offenen NMG-Aufträgen. Die Angaben stammen aus dem
/// Aufgabentext. Eine fehlende Messung erhält keinen erfundenen Wert.
public enum Jahresplan: String, Sendable, CaseIterable {
    case morgen, nachmittag, buschZuerst, buschSpäter
    case bahnhof2010, bahnhof2025, dorfA, dorfB

    public enum Richtung: Equatable, Sendable { case westen, osten }

    public enum Inhalt: Equatable, Sendable {
        /// Die Zahl ist der Abstand der Spitze vom Fuss in ganzen Feldern.
        case korb(felder: Int, richtung: Richtung)
        case busch(felder: Int)
        case richtungswechsel
        case bahnhof(nord: String, süd: String)
        case bibliothek(spalten: Int, reihen: Int)
    }

    public static func folge(_ bezug: String, bei phase: Jahresmappe.Phase) -> [Self] {
        switch (bezug, phase) {
        case ("nmg-3-praxis-v1", .arbeiten), ("nmg-3-praxis-v1", .abgleichen):
            [.morgen, .nachmittag]
        case ("nmg-3-praxis-v1", .wählen):
            [.buschZuerst, .buschSpäter]
        case ("nmg-5-praxis-v1", .arbeiten), ("nmg-5-praxis-v1", .abgleichen):
            [.bahnhof2010, .bahnhof2025]
        case ("nmg-5-praxis-v1", .wählen):
            [.dorfA, .dorfB]
        default: []
        }
    }

    public var inhalt: Inhalt {
        switch self {
        case .morgen: .korb(felder: 4, richtung: .westen)
        case .nachmittag: .korb(felder: 2, richtung: .osten)
        case .buschZuerst: .busch(felder: 3)
        case .buschSpäter: .richtungswechsel
        case .bahnhof2010: .bahnhof(nord: "Garten", süd: "Kiosk")
        case .bahnhof2025: .bahnhof(nord: "Veloplatz", süd: "Café")
        case .dorfA, .dorfB: .bibliothek(spalten: 4, reihen: 2)
        }
    }

    public var name: String {
        switch self {
        case .morgen: "Morgens"
        case .nachmittag: "Am Nachmittag"
        case .buschZuerst: "Busch · zuerst"
        case .buschSpäter: "Busch · später"
        case .bahnhof2010: "Bahnhof 2010"
        case .bahnhof2025: "Bahnhof 2025"
        case .dorfA: "Dorfplan A"
        case .dorfB: "Dorfplan B"
        }
    }

    public var beschreibung: String {
        switch inhalt {
        case .korb(let felder, let richtung):
            let ziel = richtung == .westen ? "Westen" : "Osten"
            return "Norden liegt oben. Vom Fuss des Basketballkorbs reicht der Schatten \(felder) Felder nach \(ziel)."
        case .busch(let felder):
            return "Der Schatten des Buschs reicht über \(felder) Felder."
        case .richtungswechsel:
            return "Der Schatten des Buschs zeigt jetzt in eine andere Richtung."
        case .bahnhof(let nord, let süd):
            return "Norden liegt oben. Von Norden nach Süden folgen \(nord), Gleise und \(süd)."
        case .bibliothek(let spalten, let reihen):
            return "Die Bibliothek bedeckt \(reihen) Reihen mit je \(spalten) Kästchen."
        }
    }

    public var vorlesetext: String { name + ". " + beschreibung }
}
