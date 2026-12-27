/// Nur die bestätigte Zeichenfolge und zwei Beobachtungen verlassen das Blatt.
/// Die lokale Einzelvorschau wird weder im Ergebnis gespeichert noch bewertet.
public struct Blattzahl: Equatable, Sendable {
    public let text: String
    public let vorschlagBestätigt: Bool
    public let vorschlagKorrigiert: Bool

    /// Für jeden Platz nur die letzte bestätigte Eingabe und die Vorschau
    /// seiner noch sichtbaren Zeichnung vergleichen. Eine Taste mit derselben
    /// Ziffer ist weder eine direkte Vorschau-Bestätigung noch eine Korrektur.
    public init?(bestätigt: String?, ausVorschau: [Bool], gezeigteLesart: (Int) -> String?) {
        guard let bestätigt, (1...2).contains(bestätigt.utf8.count),
              bestätigt.utf8.count == ausVorschau.count,
              bestätigt.utf8.allSatisfy({ (48...57).contains($0) }) else { return nil }

        var angenommen = false
        var korrigiert = false
        for (i, ziffer) in bestätigt.enumerated() {
            guard let vorschlag = gezeigteLesart(i) else {
                if ausVorschau[i] { return nil }
                continue
            }
            guard vorschlag.utf8.count == 1, let ascii = vorschlag.utf8.first,
                  (48...57).contains(ascii) else { return nil }
            if ausVorschau[i] {
                guard vorschlag == String(ziffer) else { return nil }
                angenommen = true
            } else if vorschlag != String(ziffer) {
                korrigiert = true
            }
        }
        text = bestätigt
        vorschlagBestätigt = angenommen
        vorschlagKorrigiert = korrigiert
    }
}
