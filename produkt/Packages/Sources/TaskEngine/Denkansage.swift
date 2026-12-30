public extension Denkgebiet {
    var fach: Reisefach {
        switch self {
        case .menge, .stelle, .gleich, .bruch: .mathematik
        case .laut: .deutsch
        case .wasser: .nmg
        case .schleife: .informatik
        }
    }
}

/// Die Ansage ist eine flüchtige Lesefassung des aktuellen Blattes.
/// Beim Vorlesen wird weder eine Wahl noch ein erfolgreicher Hörversuch gebucht.
public struct Denkansage: Sendable {
    public static let vermutung = "Vermute zuerst, was mit einem schweren Holzklotz und einer leichten Glasmurmel im Wasser passiert."
    public let auftrag: String
    public let frageAmBildschirm: String
    public let antworten: [String]
    public let hilfen: [String]
    public let rückmeldung: String?
    public let wort: String?

    public var angebote: String? {
        guard !antworten.isEmpty else { return nil }
        let teile = antworten.enumerated().map { "Wahl \($0.offset + 1). \($0.element)." }
        return teile.joined(separator: " ") + " Du darfst die Wahl auch offen lassen."
    }

    public var buchstaben: String? { wort.map(Self.buchstabenfolge) }

    private static func buchstabenfolge(_ text: String) -> String {
        "Buchstaben der Reihe nach. " + buchstabieren(text)
    }

    private static func buchstabieren(_ text: String) -> String {
        text.uppercased().map { String($0) }.joined(separator: ", ")
    }

    fileprivate init(id: Denkkennung, verlauf: [Denkbeleg], beobachtet: Bool) {
        let a = id.aufgabe
        let vorher = id.schritt > 0 ? verlauf[id.schritt - 1].anschluss + " " : ""
        let laut = id.gebiet == .laut
        let warten = id.gebiet == .wasser && id.schritt == 0 && !beobachtet && !id.abgegeben
        let fach = id.gebiet.fach

        func fassung(_ text: String) -> String {
            if id.gebiet == .schleife {
                return text.replacingOccurrences(of: "[", with: "Klammer auf. ")
                    .replacingOccurrences(of: "]", with: ". Klammer zu")
            }
            let s = Reisekarte.sprechtext(text.replacingOccurrences(of: "□", with: "Kästchen"), fach: fach)
            if id.gebiet == .bruch {
                return s.replacingOccurrences(of: #"\bvon (\d+) Zentimeter\b"#, with: "von $1 Zentimetern",
                                              options: .regularExpression)
            }
            return s
        }

        let frage: String
        if warten {
            frage = Self.vermutung
        } else if laut && !id.abgegeben {
            frage = id.schritt == 2
                ? "Lies das Wort. Suche die Buchstaben für den letzten Laut."
                : "Lies das Wort. Suche die Buchstaben für den ersten Laut."
        } else if id.gebiet == .menge && id.schritt == 0 {
            frage = "Wie viele Plättchen siehst du? Zähle von links nach rechts."
        } else {
            frage = fassung(a.frage)
        }
        frageAmBildschirm = frage
        // Die Vorlesetaste nennt wie VoiceOver vor der Abgabe die
        // einzelnen Buchstaben, ohne das ganze Wort vorzusprechen.
        let zielwort = laut && !id.abgegeben ? ["Schal", "Schumo", "Fisch"][id.schritt] : nil
        wort = zielwort
        let buchstabiert = zielwort.map { text in
            let hinweis = id.schritt == 1 ? "Das Wort ist erfunden. " : ""
            return hinweis + Self.buchstabenfolge(text) + ". "
        } ?? ""
        auftrag = (id.abgegeben ? "" : vorher) + buchstabiert + frage
        func wahltext(_ text: String) -> String {
            if laut { return Self.buchstabieren(text) }
            if id.gebiet == .bruch {
                return fassung(text.replacingOccurrences(of: "1/3", with: "ein Drittel")
                    .replacingOccurrences(of: "1/5", with: "ein Fünftel"))
            }
            return fassung(text)
        }
        if id.abgegeben, let beleg = verlauf.last {
            let wahl = beleg.wahl.map { "Deine Wahl. " + wahltext(a.antworten[$0]) + ". " } ?? ""
            rückmeldung = wahl + fassung(beleg.text + " " + a.auftrag)
            antworten = []
            hilfen = []
        } else {
            rückmeldung = nil
            antworten = warten ? [] : a.antworten.map(wahltext)
            var teile = [a.tipp, a.teilschritt, a.weg]
            if laut && id.schritt == 2 {
                teile[0] = "Sprich das Wort langsam. Was hörst du nach dem i?"
                teile[2] = "Am Wortende steht die Gruppe S, C, H. Die drei kleinen Buchstaben stehen für einen Laut."
            }
            hilfen = warten ? [] : teile.prefix(id.hilfen).map(fassung)
        }
    }
}

public extension Denkbuch {
    /// Eine ältere oder bereits abgelöste Kennung darf keine Hilfe oder
    /// spätere Auflösung für die noch sichtbare Frage liefern.
    func ansage(_ id: Denkkennung, beobachtet: Bool) -> Denkansage? {
        guard id == kennung(id.gebiet, ort: id.ort, klasse: id.klasse) else { return nil }
        let bisher = runde(id)
        guard bisher.count == id.schritt + (id.abgegeben ? 1 : 0) else { return nil }
        return Denkansage(id: id, verlauf: bisher, beobachtet: beobachtet)
    }
}

public struct Denkvergleich: Identifiable, Sendable {
    public let id: Denkkennung
    public let wahl, text, ansage: String
}

public extension Denkbuch {
    /// Nur die beiden abgeschlossenen Aufgaben vor der letzten. Der aktuelle
    /// Versuch hat seine eigene Ergebnisansicht. Kein Zugriff aus einer
    /// laufenden oder abgelösten Runde auf frühere Lösungen.
    func rückblick(_ id: Denkkennung) -> [Denkvergleich] {
        guard id == kennung(id.gebiet, ort: id.ort, klasse: id.klasse),
              fertig(id) else { return [] }
        let alle = runde(id)
        return alle.dropLast().enumerated().map { n, b in
            let k = Denkkennung(gebiet: id.gebiet, ort: id.ort, klasse: id.klasse,
                                 lauf: id.lauf, schritt: n, hilfen: b.id.hilfen, abgegeben: true)
            let sprechtext = Denkansage(id: k, verlauf: Array(alle.prefix(n + 1)), beobachtet: true)
            let wahl = b.wahl.map { "Deine Wahl · " + k.aufgabe.antworten[$0] } ?? "Wahl offengelassen"
            return Denkvergleich(id: k, wahl: wahl, text: b.text,
                                 ansage: sprechtext.auftrag + " " + (sprechtext.rückmeldung ?? ""))
        }
    }
}
