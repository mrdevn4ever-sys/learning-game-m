/// Ein freies Blatt mit höchstens zwei Zeichen. Keine Auswertung und kein Zahlenformat.
public struct DigitSheet: Equatable, Sendable {
    public struct Field: Equatable, Sendable {
        public fileprivate(set) var choice: Int?
        public fileprivate(set) var previewed = false
        public fileprivate(set) var confirmed = false
    }

    public private(set) var fields = [Field()]
    public private(set) var active = 0

    public init() {}

    public var current: Field { fields[active] }

    /// Eine führende Null und die Reihenfolge gehören zur Eingabe.
    public var confirmedText: String? {
        guard fields.allSatisfy({ $0.confirmed && $0.choice != nil }) else { return nil }
        return fields.compactMap(\.choice).map(String.init).joined()
    }

    public mutating func addSecond() {
        guard fields.count == 1, current.confirmed else { return }
        fields.append(Field())
        active = 1
    }

    /// Am ersten Feld bleibt auch eine noch offene Korrektur unverändert.
    public mutating func removeSecond() {
        guard fields.count == 2 else { return }
        fields.removeLast()
        active = 0
    }

    public mutating func select(_ index: Int) {
        guard fields.indices.contains(index) else { return }
        active = index
    }

    public mutating func drawingChanged(at index: Int) {
        guard fields.indices.contains(index) else { return }
        fields[index] = Field()
        active = index
    }

    public mutating func preview(_ digit: Int?) {
        fields[active] = Field(choice: digit.flatMap { (0...9).contains($0) ? $0 : nil },
                               previewed: true)
    }

    public mutating func choose(_ digit: Int) {
        guard (0...9).contains(digit) else { return }
        fields[active] = Field(choice: digit)
    }

    public mutating func confirm() {
        guard current.choice != nil else { return }
        fields[active].confirmed = true
    }
}
