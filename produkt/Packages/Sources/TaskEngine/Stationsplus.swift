/// Eine eigene Aufgabe aus dem Katalog. Kein Umdeuten der Stationsantwort
/// als Ergebnis der Zusatzaufgabe. Jeder Weg nutzt sein eigenes Journal.
public struct Stationsplus: Identifiable, Sendable, Equatable {
    public enum Weg: Equatable, Sendable {
        case fallprobe, paar, wort(Sprachjournal.Richtung), satz, spur(String), kurz(String)
    }
    public let von: Stationsjournal.Kennung
    public let weg: Weg
    public let titel, hinweis: String
    public let begonnen: Bool

    public var kennung: String {
        switch weg {
        case .fallprobe: "fallprobe"
        case .paar: "paar"
        case .wort(let r): "wort-" + r.rawValue
        case .satz: "satz"
        case .spur(let id): "spur-" + id
        case .kurz(let id): "kurz-" + id
        }
    }

    public var id: String { "\(von.kanton.rawValue)-\(von.code)-\(von.nummer)-" + kennung }
    public var taste: String { (begonnen ? "Fortsetzen · " : "") + titel }
}

extension Tagesweg {
    private static let nachStation: [Reisekanton: [String: [Tagesweg]]] =
        Dictionary(uniqueKeysWithValues: Reisekanton.allCases.map { ort in
            let wege = (1...6).flatMap { angebot(ort, klasse: $0) }
            return (ort, Dictionary(grouping: wege, by: { $0.station.code }))
        })

    static func zurStation(_ code: String, ort: Reisekanton) -> [Tagesweg] {
        nachStation[ort]?[code] ?? []
    }
}

extension Lernreise {
    /// Offene Arbeiten stehen vorn. Bei einer unsicheren Antwort folgt
    /// die geführte Aufgabe zuerst, sonst die Frage ohne Auswahl.
    public func zusatzwege(_ nr: Stationsjournal.Kennung) -> [Stationsplus] {
        guard runde == nil, legeweg == nil, kanton == nr.kanton, stationen.istAktuell(nr),
              let b = stationen.letzter(kanton, nr.code), b.arbeitsblatt == nil,
              b.blatt.station.klasse == stufe else { return [] }
        let s = b.blatt.station
        let angabe = (b.erneuterWeg?.vergleich ?? b.zweite).angabe
        let führen = !b.passt || b.hilfeGenutzt || b.praxisErneut || b.eigenerWeg?.form == .offen ||
            (b.eigenerWeg?.hilfen ?? 0) > 0 || (angabe != nil && angabe != .passt)
        return übungen(s, von: nr, führen: führen)
    }

    func übungen(_ s: Lernstation, von nr: Stationsjournal.Kennung, führen: Bool) -> [Stationsplus] {
        guard nr.code == s.code, nr.kanton == kanton, s.klasse == stufe, s.passt(in: kanton),
              fächer.contains(s.fach), Lernstation.finden(nr.code) == s else { return [] }
        var geführt = [Stationsplus](), frei = [Stationsplus]()
        func ziel(_ weg: Stationsplus.Weg, _ titel: String, _ hinweis: String, _ offen: Bool = false) -> Stationsplus {
            Stationsplus(von: nr, weg: weg, titel: titel, hinweis: hinweis, begonnen: offen)
        }
        if (s.fach == .mathematik || s.fach == .deutsch), let paar = s.aufgabenpaar {
            let journal = s.fach == .mathematik ? mathejournal : deutschjournal
            let offen = journal.blatt(kanton, s.code)
            geführt.append(ziel(.paar, "Zwei Aufgaben vergleichen", paar.ziel, offen != nil))
        }
        if s.fremdsprache && Sprachjournal.vorrat(kanton, stufe, s.fach).contains(s) {
            let verstehen = ziel(.wort(.verstehen), "Wortkarte · Verstehen", "Höre den Ausdruck und erkläre ihn auf Deutsch.")
            let schreiben = ziel(.wort(.schreiben), "Wortkarte · Selbst schreiben", "Schreibe den Ausdruck in der anderen Sprache.")
            geführt.append(verstehen)
            frei.append(schreiben)
            if let satz = sprache.satzbeginn(s) {
                frei.append(ziel(.satz, "Sätze bauen", "Verwende den Ausdruck in einem Satz.",
                                  satz.nummer.isMultiple(of: 2)))
            }
        }
        if s.forschen || s.fach == .deutsch {
            for fallbeispiel in Forscherfall.forschungsfälle(klasse: stufe, kanton: kanton)
                where fallbeispiel.code == s.code && fallbeispiel.fach == s.fach {
                let offen = forschen.letzter(kanton, fallbeispiel.id)?.fertig == false
                geführt.append(ziel(.spur(fallbeispiel.id), "Forscherfall · " + fallbeispiel.titel, fallbeispiel.ziel, offen))
            }
        }
        for w in Tagesweg.zurStation(s.code, ort: kanton) where w.station == s && w.frage.klasse == stufe {
            let offen = freiheft.letztes(w.id, ort: kanton)?.fertig == false
            frei.append(ziel(.kurz(w.id), "Kurzaufgabe · " + w.frage.titel, w.verbindung, offen))
        }
        if Fallprobe.finden(s.code) != nil {
            let offen = fallheft.blatt(kanton, s.code) != nil
            geführt.append(ziel(.fallprobe, "Neuer Fall · " + (s.begriff ?? s.titel),
                                 "Entscheide in einer anderen Situation und vergleiche deine Wahl.", offen))
        }
        let alle = führen ? geführt + frei : frei + geführt
        return alle.filter(\.begonnen) + alle.filter { !$0.begonnen }
    }

    /// Die Ansicht kann während des Speicherns noch einen früheren
    /// Hilfestand zeigen. Nur die feste Zielkennung darf gleich bleiben.
    public func erreichbar(_ angebot: Stationsplus) -> Bool {
        zusatzwege(angebot.von).contains { $0.weg == angebot.weg }
    }
}
