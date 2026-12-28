/// Ein Zeichen pro Feld. Das Blatt kennt nur die Schreibweise.
/// Ein Trennzeichen setzt das Kind selbst über eine eigene Taste.
public struct Stellenblatt: Sendable, Equatable {
    public enum Art: Sendable, Hashable {
        case uhr, geld, mass, ganz, rechnung, vorzeichen, zwischenwert, bruchaufgabe, bruchwert

        fileprivate var ganzeStellen: Int {
            switch self {
            case .uhr: 2
            case .geld: 6
            case .mass, .ganz, .vorzeichen: 15
            case .zwischenwert: 12
            case .rechnung: 160
            case .bruchaufgabe: 27
            case .bruchwert: 12
            }
        }

        fileprivate var weitereStellen: Int {
            switch self {
            case .uhr, .geld: 2
            case .mass: 9
            case .zwischenwert: 6
            case .ganz, .vorzeichen, .rechnung, .bruchaufgabe, .bruchwert: 0
            }
        }

        fileprivate var mitVorzeichen: Bool { self == .vorzeichen || self == .zwischenwert }
    }

    public struct Field: Sendable, Equatable {
        public fileprivate(set) var choice: String?
        public fileprivate(set) var previewed = false
        public fileprivate(set) var confirmed = false
    }

    public let art: Art
    public private(set) var fields = [Field()]
    public private(set) var active = 0
    /// Index der ersten Ziffer rechts vom Trennzeichen.
    public private(set) var trennung: Int?

    public init(_ art: Art) {
        self.art = art
    }

    public var current: Field { fields[active] }

    /// Beim Ändern der ersten Stelle kann das Vorzeichen dazukommen oder wegfallen.
    private var stellenLinks: Int {
        let minus = art.mitVorzeichen && fields[0].choice == "−"
        return (trennung ?? fields.count) - (minus ? 1 : 0)
    }

    public var canAdd: Bool {
        guard fields.allSatisfy(\.confirmed) else { return false }
        guard let trennung else { return stellenLinks < art.ganzeStellen }
        return (1...art.ganzeStellen).contains(stellenLinks) && fields.count - trennung < art.weitereStellen
    }

    public var canSplit: Bool {
        trennung == nil && art.weitereStellen > 0 && (1...art.ganzeStellen).contains(stellenLinks)
            && fields.allSatisfy(\.confirmed)
    }

    /// Offene Lesarten und unvollständige Stellen bleiben ohne Zahlenwert.
    /// Eine einzelne Rappenziffer könnte z. B. 5 oder 50 Rappen bedeuten.
    public var hinweis: String? {
        if let i = fields.firstIndex(where: { !$0.confirmed }) {
            let zeichen = art == .rechnung || art == .bruchaufgabe || art == .bruchwert || (i == 0 && art.mitVorzeichen)
            if fields[i].choice == nil {
                let was = zeichen ? "ein Zeichen" : "eine Ziffer"
                return fields[i].previewed
                    ? "Ich bin bei Feld \(i + 1) unsicher. Wähle \(was) oder schreibe noch einmal."
                    : "Schreibe oder wähle \(was) in Feld \(i + 1)."
            }
            let was = zeichen ? "das Zeichen" : "die Ziffer"
            return "Bestätige oder ändere \(was) in Feld \(i + 1)."
        }
        switch art {
        case .uhr:
            let stunden = fields.prefix(trennung ?? fields.count).compactMap(\.choice).joined()
            guard let h = Int(stunden), h < 24 else { return "Die Stunden gehen von 0 bis 23." }
            guard let trennung else { return "Setze den Doppelpunkt und gib die Minuten ein." }
            let minuten = fields[trennung...].compactMap(\.choice).joined()
            guard minuten.count == 2 else { return "Für die Minuten brauchst du zwei Ziffern." }
            guard let m = Int(minuten), m < 60 else { return "Die Minuten gehen von 00 bis 59." }
        case .geld:
            if let trennung, fields.count - trennung != 2 {
                return "Für die Rappen brauchst du zwei Ziffern."
            }
        case .vorzeichen, .zwischenwert:
            guard stellenLinks > 0 else { return "Nach dem Minus braucht es zuerst eine Ziffer." }
            guard stellenLinks <= art.ganzeStellen else {
                let ort = art == .zwischenwert ? " vor dem Komma" : ""
                return "Prüfe das erste Feld. Hier kannst du höchstens \(art.ganzeStellen) Ziffern\(ort) schreiben."
            }
        case .bruchaufgabe, .bruchwert:
            return Bruchschrift.hinweis(fields.compactMap(\.choice), aufgabe: art == .bruchaufgabe)
        case .mass, .ganz, .rechnung:
            break
        }
        return nil
    }

    /// Führende und nachgestellte Nullen bleiben wie bestätigt erhalten.
    public var confirmedText: String? {
        guard hinweis == nil else { return nil }
        var text = ""
        for (i, field) in fields.enumerated() {
            guard field.confirmed, let choice = field.choice else { return nil }
            if i == trennung {
                switch art {
                case .uhr: text += ":"
                case .geld: text += "."
                case .mass, .zwischenwert: text += ","
                case .ganz, .rechnung, .vorzeichen, .bruchaufgabe, .bruchwert: return nil
                }
            }
            text += choice
        }
        return text
    }

    public mutating func select(_ index: Int) {
        guard fields.indices.contains(index) else { return }
        active = index
    }

    public mutating func drawingChanged(at index: Int) {
        guard fields.indices.contains(index) else { return }
        active = index
        fields[index] = Field()
    }

    private func erlaubt(_ text: String, vorschlag: Bool) -> Bool {
        if text.utf8.count == 1, let byte = text.utf8.first, (48...57).contains(byte) { return true }
        if art == .bruchwert {
            return (active == 0 && text == "−") || (!vorschlag && text == "/")
        }
        if art == .bruchaufgabe {
            if ["+", "−", "×", "÷"].contains(text) { return true }
            return !vorschlag && ["/", "?", "(", ")"].contains(text)
        }
        if art == .rechnung {
            if ["+", "−", "×", "÷"].contains(text) { return true }
            return !vorschlag && [",", "(", ")"].contains(text)
        }
        return art.mitVorzeichen && active == 0 && text == "−"
    }

    public mutating func preview(_ text: String?) {
        let vorschlag = text.flatMap { erlaubt($0, vorschlag: true) ? $0 : nil }
        fields[active] = Field(choice: vorschlag, previewed: true)
    }

    public mutating func choose(_ text: String) {
        guard erlaubt(text, vorschlag: false) else { return }
        fields[active] = Field(choice: text)
    }

    public mutating func confirm() {
        guard current.choice != nil else { return }
        fields[active].confirmed = true
    }

    public mutating func add() {
        guard canAdd else { return }
        active = fields.count
        fields.append(Field())
    }

    public mutating func split() {
        guard canSplit else { return }
        trennung = fields.count
        active = fields.count
        fields.append(Field())
    }

    public mutating func removeLast() {
        guard fields.count > 1 else { return }
        fields.removeLast()
        if trennung == fields.count { trennung = nil }
        active = fields.count - 1
    }

    public mutating func disablePreview() {
        for i in fields.indices where fields[i].previewed {
            fields[i] = Field()
        }
    }
}

/// Erste Meldungen einer leeren Fläche sind keine Korrektur an einer
/// getippten Zahl. Das Wegwischen echter Striche muss dagegen ankommen.
/// Es wird kein Bild gespeichert.
public struct Strichwechsel: Sendable, Equatable {
    private var leer: Bool

    public init(leer: Bool) { self.leer = leer }

    public mutating func übernehmen(leer neu: Bool) -> Bool {
        defer { leer = neu }
        return !leer || !neu
    }
}
