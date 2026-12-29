/// Freies Schreibblatt. Nur eine ausdrückliche Bestätigung übernimmt ein Zeichen.
public struct SymbolSheet: Equatable, Sendable {
    public static let maximumFields = 8
    public static let symbols = ["0", "1", "2", "3", "4", "5", "6", "7", "8", "9", "+", "−", "×", "=", "÷"]

    public struct Field: Equatable, Sendable {
        public fileprivate(set) var choice: String?
        public fileprivate(set) var previewed = false
        public fileprivate(set) var confirmed = false
        /// Nur die angezeigte Lesart dieser Zeichnung. Eine spätere Taste
        /// ändert die Wahl, aber nie rückwirkend die gezeigte Lesart.
        public fileprivate(set) var shownProposal: String?
    }

    public private(set) var fields = [Field()]
    public private(set) var active = 0

    public init() {}

    public var current: Field { fields[active] }

    /// Bewahrt die Reihenfolge und führende Nullen. Keine Auswertung des Texts.
    public var confirmedText: String? {
        var text = ""
        for field in fields {
            guard field.confirmed, let symbol = field.choice else { return nil }
            text += symbol
        }
        return text
    }

    public mutating func select(_ index: Int) {
        guard fields.indices.contains(index) else { return }
        active = index
    }

    public mutating func add() {
        guard fields.count < Self.maximumFields, confirmedText != nil else { return }
        fields.append(Field())
        active = fields.count - 1
    }

    public mutating func removeLast() {
        guard fields.count > 1 else { return }
        fields.removeLast()
        active = fields.count - 1
    }

    public mutating func drawingChanged(at index: Int) {
        guard fields.indices.contains(index) else { return }
        fields[index] = Field()
        active = index
    }

    public mutating func preview(_ text: String?) {
        let proposal = text.flatMap { Self.symbols.contains($0) ? $0 : nil }
        fields[active] = Field(choice: proposal, previewed: true, shownProposal: proposal)
    }

    public mutating func choose(_ text: String) {
        guard Self.symbols.contains(text) else { return }
        fields[active] = Field(choice: text, shownProposal: current.shownProposal)
    }

    /// Beim Abschalten bleiben manuelle Eingaben erhalten. Das ausgewählte
    /// Feld bleibt auch dann aktiv, wenn seine Lesart verschwindet.
    public mutating func discardPreviews() {
        for i in fields.indices {
            if fields[i].previewed { fields[i] = Field() }
            else { fields[i].shownProposal = nil }
        }
    }

    public mutating func confirm() {
        guard current.choice != nil else { return }
        fields[active].confirmed = true
    }
}
