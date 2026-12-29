/// Durchlauf über das echte Eingabeblatt bis zur Wahl auf der Karte.
/// Die Nachbarn sind absichtlich ebenfalls gültige Antworten. Jede der
/// drei Positionen muss erreichbar sein. Das Blatt kennt keine Musterlösung.
@main
enum Stellenprobe {
    private static func lesen(_ text: String, _ art: Stellenblatt.Art) -> String? {
        var blatt = Stellenblatt(art)
        var erste = true
        var trennung = false
        for zeichen in text {
            if zeichen == ":" || zeichen == "." {
                precondition(blatt.canSplit)
                blatt.split()
                precondition(blatt.confirmedText == nil)
                trennung = true
                continue
            }
            if !erste && !trennung {
                precondition(blatt.canAdd)
                blatt.add()
            }
            blatt.preview(String(zeichen))
            precondition(blatt.confirmedText == nil)
            blatt.confirm()
            erste = false
            trennung = false
        }
        return blatt.confirmedText
    }

    private static func zwei(_ n: Int) -> String {
        String(n / 10) + String(n % 10)
    }

    private static func uhr(_ n: Int) -> String {
        zwei(n / 60) + ":" + zwei(n % 60)
    }

    private static func geld(_ n: Int) -> String {
        String(n / 100) + "." + zwei(n % 100)
    }

    private static func prüfen(_ n: Int, als art: Rechenwahl.Stellen) {
        let zeit = art == .uhr
        let umfang = zeit ? 1440 : 10000
        let werte = [n, (n + 1) % umfang, (n + umfang - 1) % umfang]
        let karten = werte.map { zeit ? uhr($0) + " Uhr" : "Fr. " + geld($0) }
        precondition(Rechenwahl.stellen(unter: karten) == art)
        for (i, wert) in werte.enumerated() {
            let eingabe = zeit ? String(wert / 60) + ":" + zwei(wert % 60) : geld(wert)
            let gelesen = lesen(eingabe, zeit ? .uhr : .geld)
            precondition(gelesen == eingabe)
            precondition(Rechenwahl.index(für: gelesen, als: art, unter: karten) == i)
            precondition(Rechenwahl.index(für: gelesen, unter: karten) == nil)
            if !zeit && wert % 100 == 0 {
                let ganz = lesen(String(wert / 100), .geld)
                precondition(Rechenwahl.index(für: ganz, als: .geld, unter: karten) == i)
            }
        }
        let fremd = (n + 2) % umfang
        let daneben = lesen(zeit ? uhr(fremd) : geld(fremd), zeit ? .uhr : .geld)
        precondition(daneben != nil)
        precondition(Rechenwahl.index(für: daneben, als: art, unter: karten) == nil)
    }

    static func main() {
        for n in 0..<1440 { prüfen(n, als: .uhr) }
        for n in 0..<10000 { prüfen(n, als: .geld) }
        for n in 0..<100 {
            precondition(lesen(String(n) + ".3", .geld) == nil)
            precondition(lesen(String(n) + ":4", .uhr) == nil)
            precondition(lesen(String(n) + ":60", .uhr) == nil)
            if n >= 24 { precondition(lesen(String(n) + ":00", .uhr) == nil) }
        }
        print("STELLENPROBE-V1", 1440, 10000, 3 * 11440, 300, 11440, 376)
    }
}
