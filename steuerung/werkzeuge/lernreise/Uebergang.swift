import Foundation

/// Offener Datentest mit künstlichen Profilen. Der Test ersetzt auf Linux
/// nur die injizierbare Prüfsumme. Niemals mit echten Profilen ausführen.
@main
struct Uebergang {
    enum Fehler: Error { case falscherStand, unerwarteteAntwort, ungueltigeAktion, profil }

    static func main() throws {
        let basis = URL(fileURLWithPath: CommandLine.arguments[1], isDirectory: true)
        let ort = try Reisespeicher(basis: basis, profileID: "original") { $0.base64EncodedString() }
        let hase = try Reisespeicher(basis: basis, profileID: "hase") { $0.base64EncodedString() }
        let vogel = try Reisespeicher(basis: basis, profileID: "vogel") { $0.base64EncodedString() }
        var heft = try ort.laden()

        func schritt(_ aktion: Lernreise.Aktion) throws {
            let alt = heft
            guard heft.anwenden(aktion, zeit: 100_000 + Int64(heft.schritte.count)) else { throw Fehler.ungueltigeAktion }
            try ort.speichern(heft, nach: alt)
        }

        #if VORHER
        guard heft == Lernreise() else { throw Fehler.falscherStand }
        for kanton in Reisekanton.allCases {
            for stufe in 1...6 {
                if heft.kanton != kanton || heft.stufe != stufe { try schritt(.profil(kanton, stufe)) }
                for fach in heft.fächer {
                    try schritt(.starten(fach))
                    for i in 0...2 {
                        guard let k = heft.runde?.karte else { throw Fehler.falscherStand }
                        if i == 0 { try schritt(.tipp) }
                        if i == 1 { try schritt(.vorlesen) }
                        try schritt(.wählen((k.richtig + i) % 3))
                        try schritt(.prüfen)
                        try schritt(.weiter)
                    }
                    try schritt(.beenden)
                }
                guard try ort.laden() == heft else { throw Fehler.falscherStand }
            }
        }
        try schritt(.starten(.mathematik))
        try schritt(.wählen(1))
        try schritt(.tipp)
        try schritt(.beenden)
        try schritt(.profil(.luzern, 3))
        try schritt(.starten(.englisch))
        try schritt(.wählen(2))
        try schritt(.vorlesen)
        #endif

        guard heft.verlauf.count == 360, heft.rundenZahl == 122,
              heft.pausen.count == 1, heft.pausen.first?.kanton == .bern,
              heft.pausen.first?.wahl == 1, heft.pausen.first?.tipp == true,
              heft.runde?.wahl == 2, heft.runde?.ton == true,
              heft.runde?.abgabe == nil, heft.runde?.karte?.fach == .englisch,
              heft.kanton == .luzern, heft.stufe == 3,
              try ort.laden() == heft else { throw Fehler.falscherStand }

        for (n, antwort) in heft.verlauf.enumerated() {
            guard antwort.passt == (n % 3 == 0), antwort.mitTipp == (n % 3 == 0),
                  antwort.tonAngefordert == (n % 3 == 1),
                  antwort.kanton == (n < 180 ? .luzern : .bern) else { throw Fehler.unerwarteteAntwort }
        }
        var zeilen = [heft.bericht()]
        for k in heft.verlauf.map(\.karte) + (heft.pausen + [heft.runde!]).flatMap(\.karten) {
            zeilen.append(([k.id, k.frage] + k.antworten + [String(k.richtig), k.tipp, k.grund]).joined(separator: "\t"))
        }
        let ziel = basis.appendingPathComponent("antworten.txt")
        let daten = Data(zeilen.joined(separator: "\n").utf8)
        #if VORHER
        try daten.write(to: ziel, options: .withoutOverwriting)
        #else
        guard try Data(contentsOf: ziel) == daten else { throw Fehler.unerwarteteAntwort }
        try schritt(.prüfen)
        try schritt(.beenden)
        try schritt(.fortsetzen(121))
        guard heft.runde?.wahl == 1, heft.runde?.tipp == true, heft.kanton == .bern,
              heft.stufe == 6 else { throw Fehler.falscherStand }
        try schritt(.prüfen)
        guard heft.verlauf.count == 362, try ort.laden() == heft else { throw Fehler.falscherStand }
        try ort.löschen(heft)
        guard try ort.laden() == Lernreise() else { throw Fehler.profil }
        #endif
        guard try hase.laden() == Lernreise(), try vogel.laden() == Lernreise() else { throw Fehler.profil }
        print("\(heft.schritte.count) Schritte, \(heft.verlauf.count) bestätigte Antworten, \(daten.count) Vergleichsbytes")
    }
}
