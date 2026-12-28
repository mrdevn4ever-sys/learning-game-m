// Modell der Zeichensignale. Zwei nichtleere Ereignisse bedeuten hier
// zwei verschiedene Linienbilder. Das Gerät wird dabei nicht angesprochen.
@main struct Schreibprobe {
    static func main() {
        var anzahl = 0, beibehalten = 0, geleert = 0
        for start in [false, true] {
            for muster in 0..<1024 {
                for ziffer in 0...9 {
                    var signal = Strichwechsel(leer: !start)
                    var voriges = start
                    var blatt = Stellenblatt(.geld)
                    for i in 0..<10 {
                        blatt.choose(String(ziffer))
                        blatt.confirm()
                        precondition(blatt.canSplit && blatt.confirmedText == String(ziffer))
                        let mitStrichen = (muster & (1 << i)) != 0
                        if signal.übernehmen(leer: !mitStrichen) { blatt.drawingChanged(at: 0) }
                        switch (voriges, mitStrichen) {
                        case (false, false):
                            precondition(blatt.canSplit && blatt.confirmedText == String(ziffer))
                            beibehalten += 1
                        case (true, false), (true, true), (false, true):
                            precondition(!blatt.canSplit && blatt.confirmedText == nil && blatt.current.choice == nil)
                            geleert += 1
                        }
                        voriges = mitStrichen
                    }
                    anzahl += 1
                }
            }
        }
        print("STRICHWECHSEL-V1 \(anzahl) \(beibehalten) \(geleert)")
    }
}
