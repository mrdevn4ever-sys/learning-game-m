import Foundation

// Künstliche Bildprofile. Base64 ist hier ausschliesslich ein reproduzierbarer
// Platzhalter für die von der App eingesetzte Prüfsummenfunktion.
private struct Heft {
    let basis: URL
    let profil: String
    var stand = Lernreise()
    var schritte = 0

    func ort() throws -> Reisespeicher {
        try Reisespeicher(basis: basis, profileID: profil) { $0.base64EncodedString() }
    }

    mutating func gehe(_ aktion: Lernreise.Aktion) async throws {
        let vorher = stand
        precondition(stand.anwenden(aktion, zeit: 1_798_000_000 + Int64(schritte)))
        try await Reiseablage.gemeinsam.sichern(ort(), neu: stand, nach: vorher)
        schritte += 1
    }

    mutating func erneutLaden() async throws {
        let frisch = try await Reiseablage.gemeinsam.laden(ort())
        precondition(frisch == stand)
        stand = frisch
    }

    mutating func runde(_ fach: Reisefach, extra: Bool) async throws {
        let anzahl = stand.verlauf.count
        try await gehe(extra ? .zusatzrunde(fach) : fach == .mathematik ? .klassenmathe : .starten(fach))
        guard let runde = stand.runde else { fatalError("Rundenstart fehlt") }
        let karten = runde.karten
        precondition(karten.count == 3 && runde.vertiefung == extra)
        precondition(karten.allSatisfy { $0.fach == fach && $0.stufe == stand.stufe })
        for (i, karte) in karten.enumerated() {
            let falsch = (karte.richtig + 1) % 3
            try await gehe(.wählen(falsch))
            if i == 0 {
                try await gehe(.tipp)
                if fach != .englisch && fach != .franzoesisch { try await gehe(.vorlesen) }
                try await gehe(.beenden)
                try await erneutLaden()
                precondition(stand.verlauf.count == anzahl && stand.runde == nil)
                let pause = stand.pause(fach: fach, vertiefung: extra)
                precondition(pause?.nummer == runde.nummer && pause?.wahl == falsch)
                try await gehe(.fortsetzen(runde.nummer))
                precondition(stand.runde?.tipp == true)
            }
            if i != 1 { try await gehe(.wählen(karte.richtig)) }
            try await gehe(.prüfen)
            precondition(stand.runde?.abgabe?.passt == (i != 1))
            precondition(stand.verlauf.count == anzahl + i + 1)
            precondition(!stand.anwenden(.prüfen))
            try await gehe(.weiter)
        }
        precondition(stand.runde?.fertig == true)
        try await gehe(.beenden)
        try await erneutLaden()
        precondition(stand.merkliste.map(\.id) == karten.prefix(2).map(\.id))
        try await gehe(.wiederholen)
        for original in karten.prefix(2) {
            guard let k = stand.runde?.karte else { fatalError("Wiederholung fehlt") }
            precondition(k.id == original.id && k.antworten[k.richtig] == original.antworten[original.richtig])
            try await gehe(.wählen(k.richtig))
            try await gehe(.prüfen)
            try await gehe(.weiter)
        }
        precondition(stand.runde?.fertig == true)
        try await gehe(.beenden)
        try await erneutLaden()
        precondition(stand.merkliste.isEmpty && stand.pausen.isEmpty)
        precondition(stand.verlauf.count == anzahl + 5)
        let text = try await Reiseablage.gemeinsam.bericht(ort(), erwartet: stand)
        let zeilen = text.components(separatedBy: "\n")
        precondition(zeilen.filter { $0.hasPrefix("Gewählt wurde «") }.count == anzahl + 5)
        precondition(zeilen.filter { $0 == "Tipp geöffnet." }.count == (anzahl + 5) / 5)
        precondition(zeilen.filter { $0.hasPrefix("Hier passt «") }.count == (anzahl + 5) / 5)
    }
}

@main private struct Probe {
    static func main() async throws {
        let basis = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: basis, withIntermediateDirectories: false)
        defer { try? FileManager.default.removeItem(at: basis) }
        var routen = 0, schritte = 0, wahlen = 0
        let profile = ["original", "hase", "vogel"]
        let grund: [Reisefach] = [.mathematik, .deutsch, .nmg, .informatik, .musik,
                                  .gestalten, .technik, .sport, .bne]
        let plus: [Reisefach] = [.nmg, .informatik, .musik, .gestalten, .technik, .sport]
        for kanton in [Reisekanton.luzern, .bern] {
            for klasse in 1...6 {
                var alle = grund
                if klasse >= 3 { alle.append(kanton == .luzern ? .englisch : .franzoesisch) }
                if klasse >= 5 { alle.append(kanton == .luzern ? .franzoesisch : .englisch) }
                var hefte = profile.map { Heft(basis: basis, profil: $0) }
                for i in hefte.indices {
                    try await hefte[i].erneutLaden()
                    if kanton != .luzern || klasse != 1 { try await hefte[i].gehe(.profil(kanton, klasse)) }
                    precondition(Set(hefte[i].stand.fächer) == Set(alle))
                    precondition(Set(hefte[i].stand.vertiefungsfächer) == Set(plus))
                }
                for (i, fach) in (alle + plus).enumerated() {
                    try await hefte[i % hefte.count].runde(fach, extra: i >= alle.count)
                    routen += 1
                }
                for i in hefte.indices {
                    let ablage = Reiseablage.gemeinsam
                    let fach = try hefte[i].ort()
                    let vor = hefte[i].stand
                    schritte += hefte[i].schritte
                    wahlen += vor.verlauf.count
                    try await ablage.löschen(fach, erwartet: vor)
                    let leer = try await ablage.laden(fach)
                    precondition(leer == Lernreise())
                    do {
                        _ = try await ablage.bericht(fach, erwartet: vor)
                        fatalError("Veralteter Export")
                    } catch Reisespeicher.Fehler.geändert {}
                    for j in hefte.indices where j > i { try await hefte[j].erneutLaden() }
                }
                print(kanton.rawValue, klasse, "Klasse", alle.count, "Fächer", plus.count, "Zusatzrunden")
            }
        }
        precondition(routen == 192 && wahlen == 960)
        print(routen, "Fachrunden, ebenso viele Wiederholungen,", wahlen, "Abgaben,", schritte, "gespeicherte Schritte")
    }
}
