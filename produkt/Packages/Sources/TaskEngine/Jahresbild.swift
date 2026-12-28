/// Sichtbares Merkmal und mögliche Erklärung bleiben getrennt.
public enum Jahresbild: String, Sendable, CaseIterable {
    case falter, schnecke, amsel, käfer, roterFisch, roterKäfer, blauerFisch
    case schnee, beides, wasser, butter

    public static func folge(_ bezug: String, bei phase: Jahresmappe.Phase) -> [Self] {
        switch (bezug, phase) {
        case ("nmg-1-praxis-v1", .arbeiten): [.falter, .schnecke, .amsel]
        case ("nmg-1-praxis-v1", .wählen): [.roterFisch, .roterKäfer, .blauerFisch]
        case ("nmg-1-praxis-v1", .übertragen): [.falter, .schnecke, .amsel, .käfer]
        case ("nmg-2-praxis-v1", .arbeiten): [.schnee, .beides]
        case ("nmg-2-praxis-v1", .wählen): [.butter]
        case ("nmg-2-praxis-v1", .übertragen): [.schnee, .beides, .wasser]
        default: []
        }
    }

    public var name: String {
        switch self {
        case .falter: "Gelber Falter"
        case .schnecke: "Gelbe Schnecke"
        case .amsel: "Braune Amsel"
        case .käfer: "Brauner Käfer"
        case .roterFisch: "Roter Fisch"
        case .roterKäfer: "Roter Käfer"
        case .blauerFisch: "Blauer Fisch"
        case .schnee: "Bild 1"
        case .beides: "Bild 2"
        case .wasser: "Bild 3"
        case .butter: "Die Butter"
        }
    }

    public var beschreibung: String {
        switch self {
        case .falter: "Die Flügel sind ausgebreitet."
        case .schnecke: "Sie trägt ein Schneckenhaus und hat keine Flügel."
        case .amsel: "Der Vogel hat Flügel und einen Schnabel."
        case .käfer: "Der Käfer hat Flügel und sechs Beine."
        case .roterFisch, .blauerFisch: "Der Fisch hat Flossen."
        case .roterKäfer: "Der Käfer hat sechs Beine."
        case .schnee: "Im Schälchen liegt weisser Schnee."
        case .beides: "Im Schälchen ist weniger Schnee zu sehen. Daneben ist etwas Wasser."
        case .wasser: "Im Schälchen ist nur noch Wasser."
        case .butter: "Neben einem Stück Butter ist eine gelbe Pfütze."
        }
    }
}
