/// Flüchtiger Entwurf. Das Journal kennt nur die letzte ausdrücklich
/// bestätigte Eingabeart und den Vergleich, nie den Text oder die Zeichnung.
public struct Zielentwurf: Sendable, Equatable {
    private var inhalt = ""
    private var übernommen = false

    public init() {}

    public var text: String {
        get { inhalt }
        set {
            // Das Schliessen der Tastatur kann denselben Text erneut melden.
            guard newValue != inhalt else { return }
            inhalt = newValue
            übernommen = false
        }
    }

    public var blatt: String {
        get { inhalt }
        set {
            inhalt = newValue
            übernommen = true
        }
    }

    public func vergleichen(_ frage: Zielweg.Fall) -> Zielweg.Eingabe? {
        ergebnis(frage.vergleichen(inhalt), zahlen: frage.ganzeZahlen)
    }

    public func vergleichen(_ frage: Zielprobe.Aufgabe) -> Zielweg.Eingabe? {
        ergebnis(frage.vergleichen(inhalt), zahlen: frage.ganzeZahlen)
    }

    private func ergebnis(_ wert: Zielweg.Fall.Vergleich?, zahlen: Bool) -> Zielweg.Eingabe? {
        guard let wert else { return nil }
        guard übernommen else { return .tastatur(wert) }
        guard zahlen else { return nil }
        let ziffern = inhalt.utf8
        let folge = ziffern.dropFirst(inhalt.hasPrefix("−") ? "−".utf8.count : 0)
        guard (1...15).contains(folge.count), folge.allSatisfy({ (48...57).contains($0) }) else { return nil }
        return .schreibblattV1(wert)
    }
}
