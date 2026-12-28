// Dieselbe Eingabereihe am Quellstand des Fehlers und am neuen Produkt.
// Keine SwiftUI-Ereignisse, kein Nachweis für die Bedienung am iPad.
@main struct Rappenprobe {
    static func main() {
        var anzahl = 0
        for chf in 0...9 {
            for zehner in 0...9 {
                for einer in 0...9 {
                    for korrektur in 0...9 {
                        var b = Stellenblatt(.geld)
                        b.choose(String(chf))
                        precondition(!b.canSplit && b.confirmedText == nil)
                        b.confirm()
                        precondition(b.canSplit && b.confirmedText == String(chf))
                        b.split()
                        precondition(!b.canSplit && b.confirmedText == nil)
                        b.choose(String(zehner))
                        b.confirm()
                        precondition(b.canAdd && b.confirmedText == nil)
                        b.add()
                        b.choose(String(einer))
                        b.confirm()
                        precondition(!b.canAdd && b.confirmedText == "\(chf).\(zehner)\(einer)")
                        b.drawingChanged(at: 2)
                        precondition(b.confirmedText == nil && b.current.choice == nil)
                        b.choose(String(korrektur))
                        precondition(b.confirmedText == nil)
                        b.confirm()
                        precondition(b.confirmedText == "\(chf).\(zehner)\(korrektur)")
                        if chf == 6 && zehner == 2 && einer == 6 && korrektur == 5 {
                            print("MESSBLATT-V1", b.confirmedText ?? "offen")
                        }
                        anzahl += 1
                    }
                }
            }
        }
        print("KORREKTUREN-V1", anzahl)
    }
}
