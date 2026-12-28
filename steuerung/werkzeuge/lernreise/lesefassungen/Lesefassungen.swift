import Foundation

/// Offene Textprüfung. Die Systemstimme wird hier weder gestartet noch bewertet.
@main
struct Lesefassungen {
    static func main() {
        var fehler = 0
        var geändert = 0
        func prüfe(_ bedingung: Bool, _ art: String, _ nummer: Int) {
            if !bedingung {
                if fehler < 16 { print("ABWEICHUNG", art, nummer) }
                fehler += 1
            }
        }
        func zwei(_ n: Int) -> String { n < 10 ? "0\(n)" : String(n) }

        let lernen = [LerntexteMathe.zeilen, LerntexteZusatzMathe.zeilen].flatMap { $0.components(separatedBy: "\n") }
        let modul = modulfragenSpracheZahl.components(separatedBy: "\n").filter { $0.hasPrefix("mathematik-") }
        prüfe(lernen.count == 64 && modul.count == 14, "Zeilenzahl", 0)
        var anzahl = 0
        for (n, zeile) in (lernen + modul).enumerated() {
            let teile = zeile.components(separatedBy: "|")
            prüfe(teile.count == (n < lernen.count ? 11 : 9), "Tabellenspalten", n)
            for s in teile.dropFirst(2).flatMap({ $0.components(separatedBy: "~") }) {
                anzahl += 1
                let ton = Lernansage.rechnung(s)
                if ton != s { geändert += 1 }
                prüfe(!ton.isEmpty, "Leer", anzahl)
                prüfe(ton == Lernansage.rechnung(ton), "Zweimal", anzahl)
                prüfe(!ton.contains(where: { "□+−÷×=%²³/<>≠≤≥".contains($0) }), "Zeichen", anzahl)
                prüfe(!ton.contains("Fr. ") && !ton.contains(" Rp."), "Währung", anzahl)
            }
        }
        prüfe(anzahl == 688, "Teiltexte", anzahl)
        for minute in 0..<1440 {
            let h = minute / 60, m = minute % 60
            let zeit = zwei(h) + ":" + zwei(m)
            let soll = String(h) + " Uhr" + (m == 0 ? "" : " " + String(m))
            prüfe(Lernansage.fahrplan(zeit) == soll, "Fahrplan", minute)
            prüfe(Lernansage.rechnung(zeit + " Uhr") == soll, "Uhrzeit", minute)
        }
        for betrag in 0..<10_000 {
            let franken = betrag / 100, rappen = betrag % 100
            let zahl = "\(franken)." + zwei(rappen)
            let soll = "\(franken) Franken und \(rappen) Rappen"
            prüfe(Lernansage.rechnung("Fr. " + zahl) == soll, "Betrag", betrag)
            prüfe(Lernansage.rechnung(zahl + " CHF") == soll, "Betrag hinten", betrag)
        }
        for x in 0..<100 {
            for y in 0..<20 {
                let nummer = x * 20 + y
                let soll = "\(x) plus \(y) gleich Lücke"
                prüfe(Lernansage.rechnung("\(x)+\(y)=□") == soll, "Kompakt", nummer)
                prüfe(Lernansage.rechnung("\(x) + \(y) = □") == soll, "Abstand", nummer)
            }
        }
        print("LESEFASSUNG-V1", anzahl, geändert, 1440, 10000, 2000, fehler)
        if fehler > 0 { exit(1) }
    }
}
