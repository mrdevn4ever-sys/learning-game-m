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
        public let abweichungenInFolge: Int
        public let gleicheAbweichung: Bool
        /// Sekunden von der vorigen Abgabe bis zur ersten Anzeige dieser Karte.
        /// nil bei unklarer Zeit, überlappenden Versuchen oder ohne Vorgänger.
        public let abstand: Int64?
        public let intervallInTagen: Int?
        /// Ein frühes Üben lässt den schon geplanten Termin bestehen.
        public let fälligAb: Int64?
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
    static func zeitbeginn(_ heft: Lernreise, jetzt: Int64, unsicher: Bool) -> Int {
        zeitabschnitt(heft, jetzt: jetzt, unsicher: unsicher).abgabe
    }

    static func zeitabschnitt(_ heft: Lernreise, jetzt: Int64, unsicher: Bool)
        -> (abgabe: Int, schritt: Int) {
        let unbekannt = (heft.verlauf.count, heft.schritte.count)
        guard !unsicher, (1...253_402_300_799).contains(jetzt) else { return unbekannt }
        var abgaben = 0, beginn = (0, 0)
        var vorher: Int64 = 0
        for (index, schritt) in heft.schritte.enumerated() {
            if schritt.zeit < vorher { beginn = (abgaben, index) }
            if schritt.aktion == .prüfen { abgaben += 1 }
            if schritt.zeit == 0 { beginn = (abgaben, index + 1) }
            vorher = schritt.zeit
        }
        return vorher > jetzt || abgaben != heft.verlauf.count ? unbekannt : beginn
    }

    private struct Folge {
        var fragen = Set<String>()
        var abweichungen = 0
        var gleicheWahl = false
        var letzte: Lernreise.Antwort?
        var ohneTipp: Lernreise.Antwort?
        var abgaben = 0, passend = 0, tipps = 0, ton = 0
        var begegnung = Begegnung.ersteFrage
        var zeit: Int64?
        var abstand: Int64?
        var intervall = 0
        var termin: Int64?
        var position = 0
        var hilferunden = 0

        mutating func ergänzen(_ a: Lernreise.Antwort, index: Int, zeitAb: Int, anzeige: Int64?) {
            // Ein vertauschter Platz ist keine andere Antwort. Nur bei
            // derselben Frage und demselben Wortlaut von Wiederholung reden.
            gleicheWahl = false
            if let vor = letzte, !vor.passt, !a.passt, vor.karte.frage == a.karte.frage {
                gleicheWahl = vor.karte.antworten[vor.wahl] == a.karte.antworten[a.wahl]
            }
            abweichungen = a.passt ? 0 : abweichungen + 1
            let neu = fragen.insert(a.karte.frage).inserted
            begegnung = abgaben == 0 ? .ersteFrage : (neu ? .andereFrage : .gleicheFrage)
            abgaben += 1
            if a.passt { passend += 1 }
            if a.mitTipp { tipps += 1 }
            else { ohneTipp = a }
            if a.tonAngefordert { ton += 1 }
            if let zeit, let anzeige, anzeige >= zeit { abstand = anzeige - zeit }
            else { abstand = nil }
            zeit = index >= zeitAb && anzeige != nil ? a.zeit : nil
            let üben = !a.passt || a.mitTipp
            // Der Termin hängt von der ersten Anzeige ab. Weder frühes Üben
            // noch spätes Bestätigen einer offenen Karte verschiebt ihn.
            let nachPause = termin.map { (anzeige ?? 0) >= $0 } ?? false
            if index < zeitAb {
                intervall = 0
                termin = nil
            } else if anzeige != nil && (üben || termin == nil || nachPause) {
                // Eine alte, pausierte Karte ohne belegte Anzeige darf
                // einen inzwischen gültigen Termin weder setzen noch ersetzen.
                if üben || termin == nil || hilferunden > 0 {
                    intervall = 0
                } else if neu, let abstand, abstand >= Int64(Lernkompass.abstände[intervall]) * Lernkompass.tag {
                    // Eine fällige Frage erledigt den Termin. Direkt nach
                    // freiem Üben fehlt aber der Abstand für die nächste Stufe.
                    intervall = min(intervall + 1, Lernkompass.abstände.count - 1)
                }
                let nächster = a.zeit + Int64(Lernkompass.abstände[intervall]) * Lernkompass.tag
                // Eine Hilfe kann einen langen Abstand verkürzen. War die
                // Karte schon früher sichtbar, bleibt die kürzere Frist.
                let ab = nachPause ? nächster : min(termin ?? nächster, nächster)
                termin = ab <= 253_402_300_799 ? ab : nil
            }
            hilferunden = üben ? hilferunden + 1 : 0
            letzte = a
            position = index
        }

        func stand(_ lektion: Lernlektion, jetzt: Int64) -> Thema? {
            guard let letzte else { return nil }
            let tage = termin == nil ? nil : Lernkompass.abstände[intervall]
            let fällig = termin.map { jetzt >= $0 } ?? false
            return Thema(lektion: lektion, letzte: letzte, letzteOhneKartentipp: ohneTipp, abgaben: abgaben,
                         verschiedeneFragen: fragen.count, passendeWahlen: passend,
                         mitTipp: tipps, mitVorlesewunsch: ton, begegnung: begegnung,
                         abweichungenInFolge: abweichungen, gleicheAbweichung: gleicheWahl,
                         abstand: abstand, intervallInTagen: tage, fälligAb: termin, fällig: fällig)
        }
    }

    public init(heft: Lernreise, jetzt: Int64 = Int64(Date().timeIntervalSince1970), uhrUnsicher: Bool = false) {
        let beginn = Self.zeitabschnitt(heft, jetzt: jetzt, unsicher: uhrUnsicher)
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
            let anzeige = heft.ersteAnzeige(a, ab: beginn.schritt)
            folgen[id, default: Folge()].ergänzen(a, index: index, zeitAb: beginn.abgabe, anzeige: anzeige)
        }

        let lektionen = fächer.flatMap {
            Lernmaterial.fachthemen(fach: $0, stufe: heft.stufe, kanton: heft.kanton)
        }
        let stand = lektionen.compactMap { folgen[$0.id]?.stand($0, jetzt: jetzt) }
        themen = stand
        zeitUnklar = stand.contains { $0.intervallInTagen == nil }
        guard heft.runde == nil, heft.legeweg == nil else { vorschlag = nil; return }

        // Eine offene Seite darf nie durch eine Empfehlung verdrängt werden.
        if let pause = heft.pausen.last(where: { $0.kanton == heft.kanton && $0.stufe == heft.stufe }),
           let k = pause.karte {
            vorschlag = Vorschlag(grund: .pause, fach: k.fach, aktion: .fortsetzen(pause.nummer),
                                  thema: nil, weitereFrage: false)
            return
        }

        // Zuerst die älteste offene Frage. Nach einem zweiten schwierigen
        // Versuch Abwechslung anbieten, statt die gleiche Karte aufzudrängen.
        let letztePosition = folgen.values.map(\.position).max()
        var offen: (Thema, Int)?
        var fällig: (Thema, Int64)?
        for thema in stand {
            guard let folge = folgen[thema.id] else { continue }
            let fach = thema.lektion.fach
            zuletzt[fach] = max(zuletzt[fach] ?? -1, folge.position)
            if folge.hilferunden == 1 && folge.position < (offen?.1 ?? Int.max) {
                offen = (thema, folge.position)
            }
            if thema.fällig, let termin = thema.fälligAb {
                // Eine früh geöffnete Karte kann während des zweiten schwierigen
                // Versuchs fällig werden. Die Frist bleibt im Wiederblick stehen.
                // Hier zuerst ein anderes Thema anbieten, höchstens einen Tag lang.
                if folge.hilferunden >= 2, folge.position == letztePosition,
                   termin <= thema.letzte.zeit, jetzt - thema.letzte.zeit < Self.tag { continue }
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

extension Lernreise {
    /// Die Abgabe kann kurz vor dem Prüfen aus einer Pause zurückgeholt
    /// worden sein. Massgeblich ist der Beginn dieser Karte im Journal.
    func ersteAnzeige(_ a: Antwort, ab beginn: Int) -> Int64? {
        guard a.anzeigeSchritt >= beginn, schritte.indices.contains(a.anzeigeSchritt) else { return nil }
        let zeit = schritte[a.anzeigeSchritt].zeit
        return zeit > 0 && zeit <= a.zeit ? zeit : nil
    }
}

/// Ein Verweis aus einer konkreten Spielkarte. Die Fachrunde bleibt
/// unverändert. Die drei anderen Aufgaben benutzen ihr eigenes Journal.
public struct Kartenanschluss: Identifiable, Equatable, Sendable {
    public let id: String
    public let start: Denkkennung
    public let grund: String
    public let auftrag: String
    public let taste: String
    fileprivate let quelle: Lernreise.Antwort
}

extension Lernkompass.Thema {
    /// Nur tatsächlich verwandte, aktuelle Karten. Ein ähnlicher Titel
    /// oder die gemeinsame Fachzugehörigkeit reicht hier nicht aus.
    public func anschluss(im buch: Denkbuch) -> Kartenanschluss? {
        let k = letzte.karte
        guard !letzte.passt || letzte.mitTipp, Lernkompass.aktiv(k),
              let l = Lernmaterial.zurKarte(k), l.id == id, l.stufe == k.stufe, l.fach == k.fach else { return nil }
        let gebiet: Denkgebiet
        let auftrag: String
        switch id {
        case "informatik-1-muster-v2":
            gebiet = .schleife
            auftrag = "Nach zwei Formen beginnt das Paar von vorn. Wie geht das mit zwei Bewegungen?"
        case "informatik-3-schleife-v1":
            gebiet = .schleife
            auftrag = "Was kommt nach der ersten Drehung, wenn das ganze Paar nochmals beginnt?"
        case "informatik-6-schleifen-v1":
            gebiet = .schleife
            auftrag = "Übe zuerst ein einziges Befehlspaar. Wo beginnt die nächste Runde?"
        case "nmg-5-versuch-v1":
            gebiet = .wasser
            auftrag = "Wie kannst du mit einer Beobachtung prüfen, ob alles Schwere sinkt?"
        case "ma-5-ausgleich", "ma-6-ausgleich":
            gebiet = .gleich
            auftrag = "Beide Seiten sollen gleich viel ergeben. Finde die Lücke auch auf einer Waage."
        case "ma-5-anteil", "ma-6-anteil":
            gebiet = .bruch
            auftrag = "Übe zuerst mit einem Stück. Vergleiche dafür zwei Streifen."
        case "ma-3-summe":
            gebiet = .stelle
            auftrag = "Zerlege zuerst eine Zahl. Was kommt an die Zehnerstelle, wenn du nur Hunderter und Einer legst?"
        default: return nil
        }
        guard gebiet.fach == k.fach else { return nil }
        let start = buch.kennung(gebiet, ort: letzte.kanton.rawValue, klasse: k.stufe)
        let titel: String
        if buch.fertig(start) { titel = "Runde ansehen" }
        else if start.abgegeben || start.schritt > 0 || start.hilfen > 0 || start.lauf > 1 { titel = "Weiterüben" }
        else { titel = "Ausprobieren" }
        let grund = letzte.passt ? "Die bestätigte Antwort passte. Beim Prüfen war der Tipp offen." :
            (letzte.mitTipp ? "Die bestätigte Antwort passte noch nicht. Beim Prüfen war der Tipp offen." : "Die Wahl passte noch nicht.")
        return Kartenanschluss(id: id, start: start, grund: grund, auftrag: auftrag,
                               taste: titel + " · " + gebiet.titel, quelle: letzte)
    }
}

extension Lernreise {
    /// Erneut vor dem Öffnen und bei jedem Schritt prüfen. Ein Rechenweg,
    /// ein Profilwechsel oder eine neuere Kartenwahl kann dazwischenliegen.
    public func nimmtAn(_ angebot: Kartenanschluss, _ frage: Denkkennung) -> Bool {
        guard runde == nil, legeweg == nil,
              angebot.start.gebiet == frage.gebiet, angebot.start.ort == kanton.rawValue,
              angebot.start.klasse == stufe, frage == denkbuch.kennung(frage.gebiet, ort: kanton.rawValue, klasse: stufe),
              let aktuell = Lernkompass(heft: self).themen.first(where: { $0.id == angebot.id }),
              aktuell.letzte == angebot.quelle else { return false }
        return aktuell.anschluss(im: denkbuch)?.start == frage
    }
}

/// Begründeter Einstieg in eine konkrete Lernseite. Ein Übungsweg gehört
/// dagegen zum ganzen Abschnitt und kann ein anderes Teilthema behandeln.
public struct Lektionsweg: Equatable, Sendable {
    public let lektion: Lernlektion
    public let kanton: Reisekanton
    public let einstieg: Lernseite.Teil
    public let abschnitt: Zielweg
    public let grund: String
    private let wechsel: Werkstattwechsel?
    public var hatWerkfrage: Bool { wechsel != nil }

    /// Die Rückfrage gehört zum empfohlenen Einstieg. Die Anzeige einer
    /// anderen Seite darf auch im Lesefenster keine alte Hilfe mitführen.
    public func einblendbar(auf teil: Lernseite.Teil, zeitwechsel: Bool) -> Bool {
        if hatWerkfrage { return teil == .selbst && !zeitwechsel }
        return werkRückfrage == nil || teil == einstieg
    }
    public let werkRückfrage: String?

    /// Eine neue Angabe oder das Öffnen in einem anderen Profil beendet
    /// den Vorschlag. Der zusätzliche Vergleich hat keinen Einfluss aufs Heft.
    public func werkfrage(im heft: Lektionsheft, kanton ort: Reisekanton, klasse: Int) -> Werkstattwechsel? {
        guard let wechsel, einstieg == .selbst, ort == kanton, klasse == lektion.stufe,
              heft.letzter(ort, lektion.id)?.id == angabe, heft.aktiv(lektion, kanton: ort, klasse: klasse)
        else { return nil }
        return wechsel
    }
    fileprivate let angabe: Int?
    fileprivate let quelle: Lernreise.Antwort?

    private init?(_ seite: Lernlektion, kanton: Reisekanton, heft: Lektionsheft,
                  thema: Lernkompass.Thema?, modul: Lernreise.Antwort? = nil) {
        guard heft.aktiv(seite, kanton: kanton, klasse: seite.stufe),
              let kurs = Grundkurs.für(seite), let ziel = Zielweg.finden(kurs.id),
              ziel.fach == seite.fach, ziel.klasse == seite.stufe else { return nil }
        self.kanton = kanton
        lektion = seite
        abschnitt = ziel
        quelle = thema?.letzte ?? modul
        let check = heft.wiedereinstieg(seite, kanton: kanton, klasse: seite.stufe)
        // Die laufende Nummer der ersten Angabe nach einer Abgabe ist genau
        // deren Lektionsstand. Die Kennung auch bei älteren Angaben behalten,
        // damit eine inzwischen ersetzte Empfehlung nicht geöffnet werden kann.
        angabe = check?.id
        if let e = check, e.id >= (quelle?.lektionsstand ?? 0) {
            wechsel = nil
            werkRückfrage = nil
            einstieg = e.angabe.einstieg
            grund = "Deine letzte Angabe zu dieser Seite war «" + e.angabe.text + "»"
        } else if let thema {
            let angebot = Werkstattpraxis.anstoss(thema)
            wechsel = angebot?.wechsel
            werkRückfrage = thema.letzte.passt ? nil : angebot?.frage
            let impuls = angebot?.frage
            if thema.gleicheAbweichung {
                einstieg = .verstehen
                grund = "Zuletzt hast du bei derselben Frage zweimal dieselbe Antwort bestätigt. Sie passte noch nicht. "
                    + (impuls ?? "Schau dir ein Beispiel an.")
            } else if thema.abweichungenInFolge >= 2 {
                einstieg = .verstehen
                grund = "Die letzten beiden Antworten zum Thema passten noch nicht. "
                    + (impuls ?? "Schau dir zuerst ein Beispiel an.")
            } else if !thema.letzte.passt {
                einstieg = .mitmachen
                grund = "Deine Wahl passte noch nicht. "
                    + (impuls ?? "Probiere die Aufgabe mit einzelnen Schritten.")
            } else {
                einstieg = .selbst
                grund = thema.letzte.mitTipp
                    ? "Deine Wahl passte. Beim Prüfen war der Tipp zur Karte offen. Probiere eine Aufgabe mit verdeckter Lösung."
                    : "Deine Wahl passte. " + (impuls ?? "Zeig nun deinen eigenen Weg.")
            }
        } else if let modul {
            wechsel = nil
            werkRückfrage = nil
            einstieg = modul.passt ? .selbst : .mitmachen
            grund = modul.passt
                ? "Deine Antwort auf die Modulfrage passte. Beim Prüfen war der Tipp offen. Probiere den Auftrag."
                : "Diese Wahl in der Modulfrage passte noch nicht. Probiere die Aufgabe mit einzelnen Schritten."
        } else { return nil }
    }

    init?(modul: Lernreise.Antwort, heft: Lektionsheft) {
        guard !modul.passt || modul.mitTipp,
              let frage = Modulfrage.finden(modul.karte.id),
              let l = frage.hilfe?.seite, l.stufe == modul.karte.stufe, l.fach == modul.karte.fach else { return nil }
        self.init(l, kanton: modul.kanton, heft: heft, thema: nil, modul: modul)
    }

    public init?(thema: Lernkompass.Thema, heft: Lektionsheft) {
        let k = thema.letzte.karte
        guard Lernkompass.aktiv(k), Lernmaterial.zurKarte(k) == thema.lektion else { return nil }
        self.init(thema.lektion, kanton: thema.letzte.kanton, heft: heft, thema: thema)
    }

    public init?(eintrag: Lektionsheft.Eintrag, heft: Lektionsheft) {
        guard eintrag == heft.letzter(eintrag.kanton, eintrag.lektion.id) else { return nil }
        self.init(eintrag.lektion, kanton: eintrag.kanton, heft: heft, thema: nil)
    }

    /// Auch die Zusatzfrage darf eine frühere Selbsteinschätzung nicht
    /// über die jüngere Kartenantwort stellen. Neue Angaben bleiben gültig.
    public func berücksichtigt(_ eintrag: Lektionsheft.Eintrag) -> Bool {
        eintrag.kanton == kanton && eintrag.lektion == lektion &&
            eintrag.id >= (quelle?.lektionsstand ?? 0)
    }

    public var ansage: String {
        lektion.fach.titel + ". " + lektion.titel + ". " + grund + " Öffne «" + einstieg.titel + "»."
    }
}

extension Lernreise {
    /// Pro konkreter Hilfeseite zählt die jüngste bestätigte Modulwahl.
    /// Die erste Seite des Abschnitts ist nicht immer die Hilfe der Variante.
    public var modulLernwege: [Lektionsweg] {
        var gesehen = Set<String>(), liste = [Lektionsweg]()
        for a in verlauf.reversed() where a.kanton == kanton && a.karte.stufe == stufe {
            guard let l = Modulfrage.finden(a.karte.id)?.hilfe?.seite,
                  gesehen.insert(l.id).inserted, let weg = Lektionsweg(modul: a, heft: lektionen) else { continue }
            liste.append(weg)
        }
        return liste
    }

    /// Nur beim Öffnen prüfen. Beim Blättern wird noch kein Versuch begonnen.
    public func verfügbar(_ weg: Lektionsweg) -> Bool {
        verfügbar(weg, jetzt: Int64(Date().timeIntervalSince1970))
    }

    /// Auch beim erneuten Anzeigen im offenen Blatt die gebundene Karte,
    /// den letzten Eintrag und die zeitabhängige Zusatzfrage neu prüfen.
    public func verfügbar(_ weg: Lektionsweg, jetzt: Int64, uhrUnsicher: Bool = false) -> Bool {
        guard runde == nil, legeweg == nil, weg.kanton == kanton, weg.lektion.stufe == stufe,
              lektionen.letzter(kanton, weg.lektion.id)?.id == weg.angabe,
              Zielweg.angebot(kanton, stufe).contains(weg.abschnitt) else { return false }
        if let quelle = weg.quelle {
            if Modulfrage.finden(quelle.karte.id) != nil { return modulLernwege.contains(weg) }
            let aktuell = Lernkompass(heft: self, jetzt: jetzt, uhrUnsicher: uhrUnsicher)
            guard let thema = aktuell.themen.first(where: { $0.id == weg.lektion.id }),
                  thema.letzte == quelle else { return false }
            return Lektionsweg(thema: thema, heft: lektionen) == weg
        }
        guard let e = lektionen.letzter(kanton, weg.lektion.id) else { return false }
        return Lektionsweg(eintrag: e, heft: lektionen) == weg
    }
}
