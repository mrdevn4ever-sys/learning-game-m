import Foundation

/// Beim Abspielen aus denselben Aktionen abgeleitet. Im gespeicherten Journal
/// steht weiterhin die ursprüngliche Ziehung. Eine noch nicht erreichte Karte
/// zählt auch in einer pausierten Runde nicht als gezeigt.
struct Modulspur: Equatable, Sendable {
    enum Art: Equatable, Sendable {
        case gezeigt, übersprungen, bestätigt(Int)
    }
    let id: String
    let kanton: Reisekanton
    let art: Art
    let zeit: Int64
}

public struct Modulplan: Sendable {
    public let frage: Modulfrage
    public let wiederholung: Bool
    public let übersprungen: Int
    public let zuletztÜbersprungen: Bool
    public let tage: Int?
    public let fälligAb: Int64?
    public let fällig: Bool
    private let gleicheFehlwahl: Bool
    public var wechsel: String {
        wiederholung
            ? "Alle drei Fragen waren in deinem Profil schon an der Reihe. Jetzt kommt eine Wiederholung."
            : "Diese Frage war in deinem Profil noch nicht an der Reihe."
    }
    public var zeittext: String? {
        if zuletztÜbersprungen { return "Zuletzt übersprungen. Du kannst gleich einen anderen Fall probieren." }
        if gleicheFehlwahl {
            return "Öffne «Letzte bestätigte Wahl anschauen». Bei dieser Frage hast du die letzten beiden Male dieselbe Antwort gewählt. " +
                "Sie passte beide Male noch nicht. Vergleiche die beiden Antworten. Welcher Teil der Frage macht den Unterschied?"
        }
        guard let tage else { return nil }
        guard fälligAb != nil else { return "Der Zeitabstand ist unklar. Du kannst frei üben." }
        if fällig {
            let jetzt = wiederholung
                ? "Überlege vor der Wahl, wie du deine Antwort erklären kannst."
                : "Du kannst eine neue Frage öffnen."
            return "Der geplante Termin ist laut Geräteuhr erreicht. " + jetzt
        }
        let dauer = tage == 1 ? "ein Tag" : "\(tage) Tage"
        return "Geplanter Abstand · " + dauer + ". Du kannst auch jetzt üben."
    }

    // Auch beim direkten Wechsel und beim Laden gilt dieselbe Reihenfolge.
    static func nächsteV1(_ familie: [Modulfrage], zuletzt: [String: Int]) -> Modulfrage? {
        familie.min(by: { (zuletzt[$0.id] ?? -1) < (zuletzt[$1.id] ?? -1) })
    }

    init?(ziel: String, spuren: [Modulspur], heft: Lernreise, beginn: Int, schrittAb: Int, jetzt: Int64) {
        let familie = Modulfrage.familie(ziel)
        guard familie.count == 3 else { return nil }
        var zuletzt = [String: Int]()
        var vorigeAbgabe: Int64?
        var fehlwahlen = [String: String]()
        var gleich = false
        var erstmals = Set<String>()
        var ausgelassen = 0
        var offen = false
        var intervall: Int?
        var termin: Int64?
        for (nr, spur) in spuren.enumerated() {
            // Auch bei einem Umzug bekannte Fragen zurückstellen. Die
            // Leistungsangaben und Fristen bleiben dagegen beim Kanton.
            if spur.art == .gezeigt {
                if zuletzt[spur.id] == nil { erstmals.insert(spur.id) }
                else { erstmals.remove(spur.id) }
            }
            zuletzt[spur.id] = nr
            guard spur.kanton == heft.kanton else { continue }
            switch spur.art {
            case .gezeigt: continue
            case .übersprungen:
                ausgelassen += 1
                offen = true
                gleich = false
                intervall = nil
                termin = nil
            case .bestätigt(let index):
                offen = false
                guard heft.verlauf.indices.contains(index), heft.verlauf[index].karte.id == spur.id else { return nil }
                let a = heft.verlauf[index]
                // Nur die letzten beiden bestätigten Wahlen derselben Frage
                // im aktuellen Kanton vergleichen. Der Knopf kann wechseln.
                guard a.kanton == heft.kanton, a.karte.antworten.indices.contains(a.wahl) else { return nil }
                let wahl = a.karte.antworten[a.wahl]
                gleich = !a.passt && fehlwahlen[spur.id] == wahl
                fehlwahlen[spur.id] = a.passt ? nil : wahl
                let vorher = vorigeAbgabe
                // Eine Abgabe nach einer Uhrenkorrektur kann noch zu einer
                // vorher geöffneten Frage gehören. In diesem Fall fehlt der Anfang.
                let anzeige = index >= beginn ? heft.ersteAnzeige(a, ab: schrittAb) : nil
                vorigeAbgabe = anzeige == nil ? nil : a.zeit
                guard a.passt, !a.mitTipp else {
                    intervall = nil
                    termin = nil
                    continue
                }
                guard let start = anzeige else {
                    intervall = 1
                    termin = nil
                    continue
                }
                // Eine frühe Wiederholung darf den fälligen Termin nicht
                // immer weiter verschieben. Nur eine neue, passende Frage
                // nach der Pause verlängert den Abstand.
                if let bis = termin {
                    // Eine lange offen liegende Frage ist kein neuer Versuch nach der Pause.
                    guard start >= bis else { continue }
                    // Die Frist bleibt beim frühen Üben bestehen. Der kurze
                    // Abstand zur letzten Wahl darf sie nicht vergrössern.
                    if erstmals.contains(spur.id), let vorher, let tage = intervall,
                       start - vorher >= Int64(tage) * 86_400 {
                        intervall = intervall == 1 ? 3 : 7
                    }
                } else { intervall = 1 }
                let nächster = a.zeit + Int64(intervall ?? 1) * 86_400
                termin = nächster <= 253_402_300_799 ? nächster : nil
            }
        }
        guard let nächste = Self.nächsteV1(familie, zuletzt: zuletzt) else { return nil }
        frage = nächste
        wiederholung = zuletzt[nächste.id] != nil
        übersprungen = ausgelassen
        zuletztÜbersprungen = offen
        gleicheFehlwahl = gleich
        tage = intervall
        fälligAb = termin
        fällig = termin.map { jetzt >= $0 } ?? false
    }
}
