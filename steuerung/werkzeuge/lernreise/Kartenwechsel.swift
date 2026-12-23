import Foundation

/// Offene Migration mit einer pausierten Runde pro Kanton, Fach und Stufe.
/// Die erste Antwort wurde abgegeben, auf der zweiten Seite ist die Wahl offen.
@main
struct Kartenwechsel {
    enum Fehler: Error { case aktion, journal, karte, profil }

    static func main() throws {
        let basis = URL(fileURLWithPath: CommandLine.arguments[1], isDirectory: true)
        let ort = try Reisespeicher(basis: basis, profileID: "hase") { $0.base64EncodedString() }
        var heft = try ort.laden()
        let datei = basis.appendingPathComponent("zusatzkarten.txt")

        func schritt(_ aktion: Lernreise.Aktion) throws {
            guard heft.anwenden(aktion, zeit: 1_750_000_000 + Int64(heft.schritte.count)) else {
                throw Fehler.aktion
            }
        }

        #if VORHER
        guard heft == Lernreise() else { throw Fehler.journal }
        for kanton in Reisekanton.allCases {
            for stufe in 1...6 {
                if kanton != heft.kanton || stufe != heft.stufe { try schritt(.profil(kanton, stufe)) }
                for fach in heft.vertiefungsfächer {
                    try schritt(.vertiefen(fach))
                    try schritt(.wählen(1))
                    try schritt(.prüfen)
                    try schritt(.weiter)
                    try schritt(.tipp)
                    try schritt(.wählen(2))
                    try schritt(.beenden)
                }
            }
        }
        var leer = Lernreise()
        for eingabe in heft.schritte {
            let alt = leer
            guard leer.anwenden(eingabe.aktion, zeit: eingabe.zeit) else { throw Fehler.aktion }
            try ort.speichern(leer, nach: alt)
        }
        #endif
        guard heft.verlauf.count == 72, heft.pausen.count == 72,
              try ort.laden() == heft else { throw Fehler.journal }
        var zeilen = [heft.bericht()]
        for runde in heft.pausen {
            guard runde.vertiefung, runde.index == 1, runde.wahl == 2,
                  runde.abgabe == nil, runde.tipp, runde.antworten.first?.wahl == 1 else { throw Fehler.aktion }
            for karte in runde.karten {
                guard karte.id.hasSuffix("-v1") else { throw Fehler.karte }
                zeilen.append(([karte.id, karte.frage] + karte.antworten +
                               [String(karte.richtig), karte.tipp, karte.grund]).joined(separator: "\t"))
            }
        }
        let daten = Data(zeilen.joined(separator: "\n").utf8)
        #if VORHER
        try daten.write(to: datei, options: .withoutOverwriting)
        #else
        guard try Data(contentsOf: datei) == daten else { throw Fehler.karte }
        guard let pause = heft.pausen.first(where: { $0.karten[1].id == "informatik-3-vertiefung-regel-v1" })
        else { throw Fehler.karte }
        let schritte: [Lernreise.Aktion] = [.fortsetzen(pause.nummer), .prüfen, .weiter, .wählen(0),
                                             .prüfen, .weiter, .beenden, .zusatzrunde(.informatik)]
        for aktion in schritte {
            let alt = heft
            try schritt(aktion)
            try ort.speichern(heft, nach: alt)
        }
        guard let runde = heft.runde, runde.karten[1].id == "informatik-3-vertiefung-regel-v2",
              runde.karten[1].frage.contains("Vierteldrehung"), heft.verlauf.count == 74,
              try ort.laden() == heft else { throw Fehler.karte }
        try ort.löschen(heft)
        for profil in ["hase", "original", "vogel"] {
            let speicher = try Reisespeicher(basis: basis, profileID: profil) { $0.base64EncodedString() }
            guard try speicher.laden() == Lernreise() else { throw Fehler.profil }
        }
        #endif
        print("72 Pausen, 216 Karten, \(daten.count) Vergleichsbytes")
    }
}
