import Foundation

/// Ausschliesslich eine Auswertung der bestätigten Auswahl im lokalen Reiseheft.
/// Eine neue Zahlenfolge ist kein Nachweis für einen neuen Lösungsweg. Die Uhr
/// beeinflusst nur Übungsvorschläge, nie die Bewertung einer Antwort.
public struct Lernkompass: Equatable, Sendable {
    public enum Begegnung: Equatable, Sendable {
        case ersteFrage, gleicheFrage, andereFrage
    }

    public enum Grund: Equatable, Sendable {
        case pause, nochEinmal, mitTipp, nachAbstand, entdecken, vertiefen, abwechseln
    }

    public struct Thema: Equatable, Identifiable, Sendable {
        public var id: String { lektion.id }
        public let lektion: Lernlektion
        public let letzte: Lernreise.Antwort
        /// Offen bleibt, ob beim Beantworten andere Hilfen zur Verfügung standen.
        public let letzteOhneKartentipp: Lernreise.Antwort?
        public let abgaben: Int
        public let verschiedeneFragen: Int
        public let passendeWahlen: Int
        public let mitTipp: Int
        public let mitVorlesewunsch: Int
        public let begegnung: Begegnung
        /// Gerätezeit in Sekunden. nil bei unklarer Zeit oder ohne Vorgänger.
        public let abstand: Int64?
        public let intervallInTagen: Int?
        public let fällig: Bool
    }

    public struct Vorschlag: Equatable, Sendable {
        public let grund: Grund
        public let fach: Reisefach
        public let aktion: Lernreise.Aktion
        public let thema: Thema?
        public let weitereFrage: Bool
    }

    public let themen: [Thema]
    public let vorschlag: Vorschlag?
    public let zeitUnklar: Bool

    // Inhalt und Erzeugung dieser Version sind für .kompass im bisherigen
    // Journal fest. Eine Änderung der Ziehung braucht eine neue Aktion.
    private static let vertiefungsIDs = Set(ReiseVertiefung.aktuell.map(\.id))
    private static let festeIDs = vertiefungsIDs.union(ReiseKarten.aktuell.map(\.id))
    private static let abstände = [1, 3, 7, 14, 28]
    private static let tag: Int64 = 86_400

    private static func rechenart(_ karte: Reisekarte) -> String? {
        guard karte.fach == .mathematik, (1...6).contains(karte.stufe) else { return nil }
        let prefix = "ma-v1-\(karte.stufe)-"
        guard karte.id.hasPrefix(prefix), let seed = UInt64(karte.id.dropFirst(prefix.count)) else { return nil }
        return ReiseMathe.lernthema(stufe: karte.stufe, seed: seed)
    }

    static func aktiv(_ karte: Reisekarte) -> Bool {
        if karte.fach != .mathematik { return festeIDs.contains(karte.id) }
        guard let art = rechenart(karte) else { return false }
        return ReiseMathe.aktiveLernthemen(stufe: karte.stufe).contains(art)
    }

    /// Ein eigener Bereich der v1-Folge lässt den regulären Mathezähler in Ruhe.
    /// Bei ausgeschöpften Zahlenräumen darf die bekannte Frage erneut vorkommen.
    static func übung(zu karte: Reisekarte, verlauf: [Lernreise.Antwort]) -> Reisekarte {
        guard let art = rechenart(karte) else { return karte }
        let gesehen = Set(verlauf.lazy.filter {
            $0.karte.fach == .mathematik && $0.karte.stufe == karte.stufe
        }.map { $0.karte.frage })
        let start: UInt64 = (1 << 62) &+ UInt64(verlauf.count) &* 257
        for offset in 0..<256 {
            let seed = start &+ UInt64(offset)
            guard ReiseMathe.lernthema(stufe: karte.stufe, seed: seed) == art,
                  let neu = ReiseMathe.karte(stufe: karte.stufe, seed: seed),
                  !gesehen.contains(neu.frage) else { continue }
            return neu
        }
        return karte
    }

    /// Bei einem Uhrenrücksprung beginnt ein neuer Zeitabschnitt. Alte
    /// Antworten bleiben sichtbar, liefern aber keinen zeitlichen Vergleich.
    private static func zeitbeginn(_ heft: Lernreise, jetzt: Int64, unsicher: Bool) -> Int {
        guard !unsicher, (1...253_402_300_799).contains(jetzt) else { return heft.verlauf.count }
        var abgaben = 0, beginn = 0
        var vorher: Int64 = 0
        for schritt in heft.schritte {
            if schritt.zeit < vorher { beginn = abgaben }
            if schritt.aktion == .prüfen { abgaben += 1 }
            if schritt.zeit == 0 { beginn = abgaben }
            vorher = schritt.zeit
        }
        return vorher > jetzt || abgaben != heft.verlauf.count ? heft.verlauf.count : beginn
    }

    private struct Folge {
        var fragen = Set<String>()
        var letzte: Lernreise.Antwort?
        var ohneTipp: Lernreise.Antwort?
        var abgaben = 0, passend = 0, tipps = 0, ton = 0
        var begegnung = Begegnung.ersteFrage
        var zeit: Int64?
        var abstand: Int64?
        var intervall = 0
        var position = 0
        var hilferunden = 0

        mutating func ergänzen(_ a: Lernreise.Antwort, index: Int, zeitAb: Int) {
            let neu = fragen.insert(a.karte.frage).inserted
            begegnung = abgaben == 0 ? .ersteFrage : (neu ? .andereFrage : .gleicheFrage)
            abgaben += 1
            if a.passt { passend += 1 }
            if a.mitTipp { tipps += 1 }
            else { ohneTipp = a }
            if a.tonAngefordert { ton += 1 }
            abstand = index >= zeitAb ? zeit.map { a.zeit - $0 } : nil
            zeit = index >= zeitAb ? a.zeit : nil
            let üben = !a.passt || a.mitTipp
            if üben || abstand == nil || hilferunden > 0 {
                intervall = 0
            } else if neu, let abstand, abstand >= Int64(Lernkompass.abstände[intervall]) * Lernkompass.tag {
                // Eine vertraute Frage verlängert die Frist auch dann nicht,
                // wenn die Antwortpositionen neu gemischt wurden.
                intervall = min(intervall + 1, Lernkompass.abstände.count - 1)
            }
            hilferunden = üben ? hilferunden + 1 : 0
            letzte = a
            position = index
        }

        func stand(_ lektion: Lernlektion, jetzt: Int64) -> Thema? {
            guard let letzte else { return nil }
            let tage = zeit == nil ? nil : Lernkompass.abstände[intervall]
            let fällig = zeit.map { jetzt - $0 >= Int64(Lernkompass.abstände[intervall]) * Lernkompass.tag } ?? false
            return Thema(lektion: lektion, letzte: letzte, letzteOhneKartentipp: ohneTipp, abgaben: abgaben,
                         verschiedeneFragen: fragen.count, passendeWahlen: passend,
                         mitTipp: tipps, mitVorlesewunsch: ton, begegnung: begegnung,
                         abstand: abstand, intervallInTagen: tage, fällig: fällig)
        }
    }

    public init(heft: Lernreise, jetzt: Int64 = Int64(Date().timeIntervalSince1970), uhrUnsicher: Bool = false) {
        let beginn = Self.zeitbeginn(heft, jetzt: jetzt, unsicher: uhrUnsicher)
        let fächer = heft.fächer
        var folgen = [String: Folge]()
        var zuletzt = [Reisefach: Int]()
        for (index, a) in heft.verlauf.enumerated() {
            let k = a.karte
            guard a.kanton == heft.kanton, k.stufe == heft.stufe, fächer.contains(k.fach) else { continue }
            let id: String
            if let art = Self.rechenart(k) {
                id = "ma-\(k.stufe)-\(art)"
            } else {
                guard Self.festeIDs.contains(k.id) else { continue }
                id = k.id
            }
            folgen[id, default: Folge()].ergänzen(a, index: index, zeitAb: beginn)
        }

        let lektionen = fächer.flatMap {
            Lernmaterial.fachthemen(fach: $0, stufe: heft.stufe, kanton: heft.kanton)
        }
        let stand = lektionen.compactMap { folgen[$0.id]?.stand($0, jetzt: jetzt) }
        themen = stand
        zeitUnklar = stand.contains { $0.intervallInTagen == nil }
        guard heft.runde == nil else { vorschlag = nil; return }

        // Eine offene Seite darf nie durch eine Empfehlung verdrängt werden.
        if let pause = heft.pausen.last(where: { $0.kanton == heft.kanton && $0.stufe == heft.stufe }),
           let k = pause.karte {
            vorschlag = Vorschlag(grund: .pause, fach: k.fach, aktion: .fortsetzen(pause.nummer),
                                  thema: nil, weitereFrage: false)
            return
        }

        // Zuerst die älteste offene Frage. Nach einem zweiten schwierigen
        // Versuch Abwechslung anbieten, statt die gleiche Karte aufzudrängen.
        var offen: (Thema, Int)?
        var fällig: (Thema, Int64)?
        for thema in stand {
            guard let folge = folgen[thema.id] else { continue }
            let fach = thema.lektion.fach
            zuletzt[fach] = max(zuletzt[fach] ?? -1, folge.position)
            if folge.hilferunden == 1 && folge.position < (offen?.1 ?? Int.max) {
                offen = (thema, folge.position)
            }
            if thema.fällig, let tage = thema.intervallInTagen {
                let termin = thema.letzte.zeit + Int64(tage) * Self.tag
                if termin < (fällig?.1 ?? Int64.max) { fällig = (thema, termin) }
            }
        }
        if let ziel = offen?.0 ?? fällig?.0 {
            let k = ziel.letzte.karte
            let grund: Grund = offen == nil ? .nachAbstand : (ziel.letzte.passt ? .mitTipp : .nochEinmal)
            let frage = Self.übung(zu: k, verlauf: heft.verlauf)
            vorschlag = Vorschlag(grund: grund, fach: k.fach, aktion: .kompass(k.id),
                                  thema: ziel, weitereFrage: frage.frage != k.frage)
            return
        }

        if let fach = fächer.first(where: { zuletzt[$0] == nil }) {
            vorschlag = Vorschlag(grund: .entdecken, fach: fach,
                                  aktion: fach == .mathematik ? .klassenmathe : .fachrunde(fach),
                                  thema: nil, weitereFrage: false)
            return
        }
        if let fach = heft.vertiefungsfächer.first(where: { fach in
            !stand.contains { $0.lektion.fach == fach && Self.vertiefungsIDs.contains($0.id) }
        }) {
            vorschlag = Vorschlag(grund: .vertiefen, fach: fach, aktion: .zusatzrunde(fach),
                                  thema: nil, weitereFrage: false)
            return
        }
        let fach = fächer.min { (zuletzt[$0] ?? -1) < (zuletzt[$1] ?? -1) } ?? .mathematik
        vorschlag = Vorschlag(grund: .abwechseln, fach: fach,
                              aktion: fach == .mathematik ? .klassenmathe : .fachrunde(fach),
                              thema: nil, weitereFrage: false)
    }
}
