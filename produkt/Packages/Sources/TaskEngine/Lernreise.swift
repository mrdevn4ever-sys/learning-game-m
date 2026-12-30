import Foundation

/// Die inhaltliche und technische Version steht zusätzlich in den Karten-IDs.
/// Änderungen am Zeichnen von Karten oder an der Permutation brauchen eine Migration.
public struct Lernreise: Equatable, Sendable {
    public struct Antwort: Equatable, Sendable {
        public let karte: Reisekarte
        public let kanton: Reisekanton
        public let wahl: Int
        public let mitTipp: Bool
        public let tonAngefordert: Bool
        public let kartenstimme: Kartenstimme
        public let zeit: Int64
        // Beim Abspielen abgeleitet. Im Journal steht weiterhin nur der Schritt.
        fileprivate(set) var anzeigeSchritt = 0
        // Anzahl der bis zur Abgabe bestätigten Lektionschecks. Auch nach einer
        // Pause zählt die Reihenfolge im Heft, nicht die Uhrzeit der Anzeige.
        fileprivate(set) var lektionsstand = 0
        public var passt: Bool { wahl == karte.richtig }
    }

    public struct Runde: Equatable, Sendable {
        public let kanton: Reisekanton
        public let stufe: Int
        public let karten: [Reisekarte]
        public let wiederholung: Bool
        public let nummer: Int
        // Die erste Anzeige der aktuellen Karte überdauert eine Pause.
        fileprivate(set) var anzeigeSchritt = 0
        public fileprivate(set) var index = 0
        public fileprivate(set) var wahl: Int?
        public fileprivate(set) var tipp = false
        public fileprivate(set) var ton = false
        public fileprivate(set) var kartenstimme = Kartenstimme()
        public fileprivate(set) var antworten = [Antwort]()

        public var karte: Reisekarte? { karten.indices.contains(index) ? karten[index] : nil }
        public fileprivate(set) var ausgelassen = 0
        public var abgabe: Antwort? {
            let platz = index - ausgelassen
            return antworten.indices.contains(platz) ? antworten[platz] : nil
        }
        public var fertig: Bool { index == karten.count }
        public var istModultest: Bool { karten.first?.id.hasPrefix("modul-v1-") == true }
        public var vertiefung: Bool {
            guard !wiederholung, let erste = karten.first else { return false }
            return Lernreise.zusatzIDs.contains(erste.id)
        }
    }

    public enum Aktion: Codable, Equatable, Sendable {
        case profil(Reisekanton, Int)
        case starten(Reisefach)
        // Eigene Ereignisse erhalten die v1-Ziehung samt Antworten in alten Journalen.
        case fachrunde(Reisefach)
        case modultestV1(Reisefach, [String])
        case modulwechselV1(von: Int, vorher: String, nächste: String)
        case kapitelfrageV1(Kapitelnotiz.Angabe)
        case tageszielV1(Tagesheft.Kennung, Tagesheft.Schritt)
        case freiversuchV1(Freiheft.Kennung, Freiheft.Schritt)
        case jahresauftragV1(Jahresmappe.Kennung, Jahresmappe.Schritt)
        case werkstattV1(String, Werkstattabstand)
        case werkstattzeitNeuV1
        case zielwegV1(Zielkennung, Zielweg.Schritt)
        // V1 durfte eine offene Eingabe in einem anderen Kanton fortführen.
        // Aktuelle Eingaben gehören zum Kanton des begonnenen Blattes.
        case zielwegV2(Zielkennung, Zielweg.Schritt)
        case bildwegV1(Reisekanton, Int, Int, Bildheft.Zug)
        case medienlaborV1(String, Int, Laborjournal.Schritt)
        case forschenV1(Forscherjournal.Kennung, Int, Forscherjournal.Zug)
        case spracheV1(Reisekanton, Int, Int, Sprachjournal.Inhalt)
        case deutschpaarV1(Paarjournal.Kennung, Paarjournal.Schritt)
        case mathepaarV1(Mathejournal.Kennung, Mathejournal.Schritt)
        case zahlenaufgabeV1(Zahlenheft.Kennung, Zahlenheft.Zug)
        case klassenratV1(Ratsbuch.Kennung, Ratsbuch.Zug)
        case medienfolgeV1(Medienmappe.Kennung, Medienmappe.Zug)
        case atelierV1(Atelierplan.Ziel, Atelierplan.Zug)
        case denkV1(Denkkennung, Denkaktion)
        case fallprobeV1(Fallheft.ID, Fallheft.Zug)
        case stationV1(Stationsjournal.Kennung, Stationsjournal.Schritt)
        case legewegV1(Legeweg.Aktion)
        case ausflugV1(Reisekanton, Int, Int, Ausflug.Schritt)
        case lektionscheckV1(Reisekanton, Int, Int, String, Lektionsheft.Angabe, Int)
        case kompass(String)
        // Eigene Aktionskennung, damit alte v1-Runden dieselben Karten behalten.
        case klassenmathe
        case vertiefen(Reisefach)
        case zusatzrunde(Reisefach)
        case wiederholen
        case fachwiederholen
        case fachwiederholenV2
        case wählen(Int)
        case tipp
        case vorlesen
        case kartentonV1(Kartenstimme.Bezug, Kartenstimme.Schritt)
        case prüfen
        case weiter
        case modulAuslassenV1
        case beenden
        case fortsetzen(Int)
        case pausenwechselV1(von: Int, zu: Int)
    }

    struct Schritt: Codable, Equatable, Sendable {
        let aktion: Aktion
        let zeit: Int64
        let karte: String?
    }

    public private(set) var kanton = Reisekanton.luzern
    public private(set) var stufe = 1
    public private(set) var runde: Runde?
    public private(set) var verlauf = [Antwort]()
    public private(set) var kapitelnotizen = [Kapitelnotiz]()
    public private(set) var lektionen = Lektionsheft()
    public private(set) var album = Reisealbum()
    public private(set) var bildheft = Bildheft()
    public private(set) var tagesheft = Tagesheft()
    public private(set) var freiheft = Freiheft()
    public private(set) var jahresmappe = Jahresmappe()
    public private(set) var zieljournal = Zieljournal()
    public private(set) var laborjournal = Laborjournal()
    public private(set) var forschen = Forscherjournal()
    public private(set) var sprache = Sprachjournal()
    public private(set) var deutschjournal = Paarjournal(fach: .deutsch)
    public private(set) var mathejournal = Mathejournal()
    public private(set) var zahlenheft = Zahlenheft()
    public private(set) var ratsbuch = Ratsbuch()
    public private(set) var medienmappe = Medienmappe()
    public private(set) var atelier = Atelierplan()
    public private(set) var denkbuch = Denkbuch()
    public private(set) var fallheft = Fallheft()
    public private(set) var stationen = Stationsjournal()
    public private(set) var pausen = [Runde]()
    public private(set) var legeweg: Legeweg?
    public private(set) var legeeinträge = [Legeweg.Eintrag]()
    private(set) var vormerkungen = [Werkstatttermin]()
    private(set) var spätesteGerätezeit: Int64 = 0
    private var geöffneteHilfen = Set<Legeweg.Aufgabe>()
    public private(set) var rundenZahl = 0
    private var matheSeeds = [Int: UInt64]()
    private(set) var schritte = [Schritt]()
    private(set) var modulspuren = [Modulspur]()
    var unterbrüche = [Unterbruch: Weiterstelle]()

    public init() {}

    public var fächer: [Reisefach] { kanton.fächer(stufe: stufe) }

    private static let zusatzIDs = Set((ReiseVertiefung.alle + ReiseVertiefung.aktuell).map(\.id))

    public var vertiefungsfächer: [Reisefach] {
        let verfügbar = Set(ReiseVertiefung.alle.filter { $0.stufe == stufe }.map(\.fach))
        return fächer.filter { verfügbar.contains($0) }
    }

    public func pause(fach: Reisefach?, vertiefung: Bool = false) -> Runde? {
        pausen.first { r in
            !r.istModultest && r.kanton == kanton && r.stufe == stufe && r.vertiefung == vertiefung &&
            (fach == nil ? r.wiederholung : !r.wiederholung && r.karten.first?.fach == fach)
        }
    }

    /// Eine angefangene Fachrunde hat Vorrang. Andernfalls darf auch
    /// die erste Karte einer neuen Runde keinen offenen Versuch ersetzen.
    public func passendePause(fach: Reisefach?, vertiefung: Bool = false) -> Runde? {
        if let alt = pause(fach: fach, vertiefung: vertiefung) { return alt }
        guard let fach, let r = pause(fach: nil), r.abgabe == nil,
              let offen = r.karte, offen.fach == fach else { return nil }
        let erste: Reisekarte?
        if vertiefung {
            erste = ReiseVertiefung.aktuell.first { $0.fach == fach && $0.stufe == stufe }
        } else if fach == .mathematik {
            erste = ReiseMathe.klassenfolge(stufe: stufe, ab: matheSeeds[stufe, default: 0])?.karten.first
        } else {
            erste = karten(fach: fach, grundkarten: ReiseKarten.aktuell).first
        }
        return erste?.id == offen.id ? r : nil
    }

    /// Nach dem Bestätigen kann die folgende Karte in einer anderen
    /// Runde bereits offen sein. Bis dahin bleiben beide Runden spielbar.
    public var pauseVorNächsterKarte: Runde? {
        guard let r = runde, !r.istModultest, r.abgabe != nil,
              r.karten.indices.contains(r.index + 1) else { return nil }
        let id = r.karten[r.index + 1].id
        return pausen.first {
            $0.kanton == r.kanton && $0.stufe == r.stufe && !$0.istModultest &&
            $0.abgabe == nil && $0.karte?.id == id
        }
    }

    public func modulpause(_ fach: Reisefach) -> Runde? {
        pausen.first { r in
            r.istModultest && r.kanton == kanton && r.stufe == stufe && r.karten.first?.fach == fach
        }
    }

    /// Die ursprüngliche Liste bleibt für die Wiedergabe alter Journale erhalten.
    public var merkliste: [Reisekarte] { wiedervorlage(aktuell: false) }

    /// Für neue Wiederholungen gilt nur die letzte Beobachtung im aktuellen
    /// Kanton und nur eine Kennung aus dem aktiven Themenbestand.
    public var fachmerkliste: [Reisekarte] {
        let offen = pausierteSpielkarten
        return wiedervorlage(aktuell: true).filter { !offen.contains($0.id) }
    }

    // Nur die schon angezeigte, noch nicht bestätigte Karte ist in Arbeit.
    // Die nächste Karte eines Stapels wurde noch gar nicht geöffnet.
    var pausierteSpielkarten: Set<String> {
        Set(pausen.compactMap { r -> String? in
            guard r.kanton == kanton, r.stufe == stufe, !r.istModultest,
                  r.abgabe == nil else { return nil }
            return r.karte?.id
        })
    }

    private func wiedervorlage(aktuell: Bool) -> [Reisekarte] {
        let erlaubt = Set(fächer)
        var gesehen = Set<String>()
        var erneut = [Reisekarte]()
        for eintrag in verlauf.reversed() {
            let karte = eintrag.karte
            guard !karte.id.hasPrefix("modul-v1-"), karte.stufe == stufe, erlaubt.contains(karte.fach),
                  !aktuell || (eintrag.kanton == kanton && Lernkompass.aktiv(karte)),
                  gesehen.insert(karte.id).inserted else { continue }
            if !eintrag.passt || eintrag.mitTipp { erneut.append(karte) }
        }
        return erneut.reversed()
    }

    private func karten(fach: Reisefach, grundkarten: [Reisekarte]) -> [Reisekarte] {
        if fach == .mathematik {
            let seed = matheSeeds[stufe, default: 0]
            return (0..<3).compactMap { ReiseMathe.karte(stufe: stufe, seed: seed + UInt64($0)) }
        }
        let auswahl = grundkarten.filter { $0.fach == fach && $0.stufe == stufe }
        guard auswahl.count >= 3 else { return [] }
        let start = rundenZahl % auswahl.count
        return (0..<3).map { auswahl[(start + $0) % auswahl.count] }
    }

    /// Aus einer Option wird an allen Stellen dieselbe sichtbare und
    /// gesprochene Wahl. Die gespeicherte Auswahl ist der sichtbare Index.
    private func mischen(_ karte: Reisekarte, platz: Int) -> Reisekarte {
        let folgen = [[0,2,1], [1,0,2], [2,1,0], [2,0,1], [1,2,0], [0,1,2]]
        var n = UInt64(platz) &+ UInt64(rundenZahl) &* 17
        for byte in karte.id.utf8 { n = n &* 31 &+ UInt64(byte) }
        let folge = folgen[Int(n % 6)]
        return Reisekarte(id: karte.id, fach: karte.fach, stufe: karte.stufe, frage: karte.frage,
                          antworten: folge.map { karte.antworten[$0] },
                          richtig: folge.firstIndex(of: karte.richtig) ?? -1,
                          tipp: karte.tipp, grund: karte.grund)
    }

    private mutating func fachstart(_ karten: [Reisekarte], wiedergabe: Bool) -> Bool {
        guard let erste = karten.first, wiedergabe || !pausierteSpielkarten.contains(erste.id) else { return false }
        return starten(karten, wiederholung: false)
    }

    private mutating func starten(_ karten: [Reisekarte], wiederholung: Bool) -> Bool {
        let maxAnzahl = karten.allSatisfy { $0.id.hasPrefix("modul-v1-") } ? 4 : 3
        guard (1...maxAnzahl).contains(karten.count), Set(karten.map(\.id)).count == karten.count,
              karten.allSatisfy({ $0.antworten.count == 3 && Set($0.antworten).count == 3
                  && $0.antworten.indices.contains($0.richtig) }) else { return false }
        let sortiert = karten.enumerated().map { mischen($0.element, platz: $0.offset) }
        rundenZahl += 1
        runde = Runde(kanton: kanton, stufe: stufe, karten: sortiert, wiederholung: wiederholung,
                      nummer: rundenZahl, anzeigeSchritt: schritte.count)
        return true
    }

    /// Ohne ausdrückliche Abgabe entsteht kein Eintrag. Die Uhr wird für
    /// den Verlauf gespeichert, nie als Beleg für Behalten verwendet.
    @discardableResult
    public mutating func anwenden(_ aktion: Aktion, zeit: Int64 = Int64(Date().timeIntervalSince1970)) -> Bool {
        übernehmen(aktion, zeit: zeit, wiedergabe: false)
    }

    /// Eine alte Runde darf beim Laden nicht nachträglich andere Karten
    /// ziehen. Die aufgezeichnete Kartenkennung muss weiterhin stimmen.
    mutating func wiedergeben(_ schritt: Schritt) -> Bool {
        guard runde?.karte?.id == schritt.karte else { return false }
        return übernehmen(schritt.aktion, zeit: schritt.zeit, wiedergabe: true)
    }

    private mutating func übernehmen(_ aktion: Aktion, zeit: Int64, wiedergabe: Bool) -> Bool {
        let vor = runde?.karte?.id
        guard (0...253402300799).contains(zeit) else { return false }
        if legeweg != nil {
            guard case .legewegV1 = aktion else { return false }
        }
        switch aktion {
        case .forschenV1(let id, let nr, let zug):
            guard runde == nil, forschen.anwenden(id, nr, zug, kanton: kanton, klasse: stufe, zeit: zeit)
                else { return false }
        case .spracheV1(let ort, let klasse, let nummer, let inhalt):
            guard runde == nil, ort == kanton, klasse == stufe,
                  sprache.eintragen(inhalt, ort: ort, klasse: klasse, nummer: nummer, zeit: zeit) else { return false }
        case .deutschpaarV1(let id, let schritt):
            guard runde == nil, deutschjournal.anwenden(id, schritt, kanton: kanton, klasse: stufe, zeit: zeit)
                else { return false }
        case .medienfolgeV1(let id, let zug):
            guard runde == nil, medienmappe.anwenden(id, zug, ort: kanton, klasse: stufe, zeit: zeit)
                else { return false }
        case .klassenratV1(let id, let zug):
            guard runde == nil, fächer.contains(.bne),
                  ratsbuch.anwenden(id, zug, ort: kanton, klasse: stufe, zeit: zeit) else { return false }
        case .zahlenaufgabeV1(let id, let zug):
            guard runde == nil, zahlenheft.anwenden(id, zug, ort: kanton, klasse: stufe, zeit: zeit)
                else { return false }
        case .mathepaarV1(let id, let schritt):
            guard runde == nil, mathejournal.anwenden(id, schritt, kanton: kanton, klasse: stufe, zeit: zeit)
                else { return false }
        case .atelierV1(let z, let zug):
            guard runde == nil, kanton == z.ort, stufe == z.klasse,
                  atelier.anwenden(z, zug, zeit: zeit) else { return false }
        case .denkV1(let id, let aktion):
            guard runde == nil, kanton.rawValue == id.ort, stufe == id.klasse,
                  denkbuch.anwenden(id, aktion, zeit: zeit) else { return false }
        case .fallprobeV1(let id, let zug):
            guard runde == nil, kanton == id.kanton, let s = Lernstation.finden(id.code),
                  s.klasse == stufe, s.passt(in: kanton), fächer.contains(s.fach),
                  stationen.letzter(kanton, id.code) != nil,
                  fallheft.anwenden(id, zug, zeit: zeit) else { return false }
        case .stationV1(let id, let schritt):
            guard runde == nil, stationen.anwenden(id, schritt, kanton: kanton, klasse: stufe, zeit: zeit)
                else { return false }
        case .medienlaborV1(let id, let nr, let schritt):
            guard runde == nil, laborjournal.anwenden(id, ort: kanton, klasse: stufe, nummer: nr,
                                                      schritt: schritt, zeit: zeit) else { return false }
        case .lektionscheckV1(let ort, let klasse, let stand, let id, let angabe, let hilfen):
            guard runde == nil, ort == kanton, klasse == stufe,
                  lektionen.übernehmen(angabe, id, hilfen, ort: ort, klasse: klasse, stand: stand, zeit: zeit)
                else { return false }
        case .ausflugV1(let ort, let klasse, let revision, let schritt):
            guard runde == nil, ort == kanton, klasse == stufe,
                  album.anwenden(schritt, kanton: kanton, klasse: stufe, stand: revision, zeit: zeit)
                else { return false }
        case .bildwegV1(let ort, let klasse, let revision, let zug):
            guard runde == nil, ort == kanton, klasse == stufe,
                  bildheft.anwenden(zug, revision: revision, ort: .init(ort, klasse), zeit: zeit)
                else { return false }
        case .zielwegV1(let id, let schritt):
            guard runde == nil, zieljournal.anwenden(id, schritt, kanton: kanton, klasse: stufe,
                                                      jetzt: zeit, übernahmeV1: true)
                else { return false }
        case .zielwegV2(let id, let schritt):
            guard runde == nil, zieljournal.anwenden(id, schritt, kanton: kanton, klasse: stufe, jetzt: zeit)
                else { return false }
        case .werkstattzeitNeuV1:
            // Nur für den Terminplan. Die bisherige Zeitleiste, das
            // Tageslimit und der Lernkompass werden nicht zurückgesetzt.
            guard runde == nil, zeit > 0, zeit < spätesteGerätezeit else { return false }
            vormerkungen = vormerkungen.map { $0.ohneFrist() }
            spätesteGerätezeit = zeit
        case .werkstattV1(let id, let abstand):
            guard runde == nil, zeit > 0, zeit >= spätesteGerätezeit,
                  Werkstatttermin.erlaubt(id, kanton, stufe),
                  zeit <= 253_402_300_799 - abstand.sekunden else { return false }
            if let i = vormerkungen.firstIndex(where: { $0.kanton == kanton && $0.klasse == stufe && $0.id == id }) {
                vormerkungen.remove(at: i)
            } else if abstand == .entfernen {
                return false
            }
            if abstand != .entfernen {
                vormerkungen.append(Werkstatttermin(id: id, kanton: kanton, klasse: stufe, zeit: zeit, abstand: abstand))
            }
        case .legewegV1(let schritt):
            guard runde == nil, stufe == 1 else { return false }
            switch schritt {
            case .öffnen(let aufgabe):
                guard legeweg == nil else { return false }
                legeweg = Legeweg(aufgabe: aufgabe, hilfeZuvor: geöffneteHilfen.contains(aufgabe))
            case .nochmals:
                guard let alt = legeweg, alt.abgabe != nil else { return false }
                legeweg = Legeweg(aufgabe: alt.aufgabe, hilfeZuvor: geöffneteHilfen.contains(alt.aufgabe))
            case .schliessen:
                guard legeweg != nil else { return false }
                legeweg = nil
            default:
                guard var blatt = legeweg, blatt.ändern(schritt, kanton: kanton, zeit: zeit) else { return false }
                if blatt.tipp || blatt.vorgezeigt || blatt.bereitgestellt || !blatt.hilfen.isEmpty { geöffneteHilfen.insert(blatt.aufgabe) }
                if let abgabe = blatt.abgabe { legeeinträge.append(abgabe) }
                legeweg = blatt
            }
        case .profil(let ort, let klasse):
            guard runde == nil, (1...6).contains(klasse), ort != kanton || klasse != stufe else { return false }
            kanton = ort
            stufe = klasse
        case .modulwechselV1(_, let vorher, let nächste):
            // Ein Schritt ersetzt ausschliesslich die fertige Runde. Bei einem
            // ungültigen Wechsel bleibt die ganze Schlussansicht erhalten.
            guard let angebot = modulwechselV1(vorher), angebot.aktion == aktion,
                  let fach = runde?.karten.first?.fach,
                  let karten = Modulfrage.kartenV1([nächste], fach: fach, stufe: stufe, kanton: kanton),
                  starten(karten, wiederholung: false) else { return false }
        case .modultestV1(let fach, let ids):
            guard runde == nil, modulpause(fach) == nil,
                  let karten = Modulfrage.kartenV1(ids, fach: fach, stufe: stufe, kanton: kanton),
                  starten(karten, wiederholung: false) else { return false }
        case .tageszielV1(let id, let schritt):
            guard runde == nil, tagesheft.anwenden(id, schritt, ort: kanton, klasse: stufe, zeit: zeit)
                else { return false }
        case .freiversuchV1(let id, let schritt):
            guard runde == nil, freiheft.anwenden(id, schritt, ort: kanton, klasse: stufe, zeit: zeit)
                else { return false }
        case .jahresauftragV1(let kennung, let schritt):
            guard runde == nil, jahresmappe.anwenden(kennung, schritt, ort: kanton, klasse: stufe, zeit: zeit)
                else { return false }
        case .kapitelfrageV1(let angabe):
            guard runde == nil, let notiz = Kapitelnotiz(angabe, heft: self, zeit: zeit) else { return false }
            kapitelnotizen.append(notiz)
        case .klassenmathe:
            guard runde == nil, pause(fach: .mathematik) == nil,
                  let folge = ReiseMathe.klassenfolge(stufe: stufe, ab: matheSeeds[stufe, default: 0]),
                  fachstart(folge.karten, wiedergabe: wiedergabe) else { return false }
            matheSeeds[stufe] = folge.danach
        case .vertiefen(let fach), .zusatzrunde(let fach):
            guard runde == nil, vertiefungsfächer.contains(fach),
                  pause(fach: fach, vertiefung: true) == nil else { return false }
            let quelle = aktion == .zusatzrunde(fach) ? ReiseVertiefung.aktuell : ReiseVertiefung.alle
            let neu = quelle.filter { $0.stufe == stufe && $0.fach == fach }
            guard neu.count == 3, fachstart(neu, wiedergabe: wiedergabe) else { return false }
        case .starten(let fach), .fachrunde(let fach):
            let aktuell = aktion == .fachrunde(fach)
            guard runde == nil, fächer.contains(fach), pause(fach: fach) == nil,
                  !aktuell || fach != .mathematik else { return false }
            let neu = karten(fach: fach, grundkarten: aktuell ? ReiseKarten.aktuell : ReiseKarten.alle)
            guard neu.count == 3, fachstart(neu, wiedergabe: wiedergabe) else { return false }
            if fach == .mathematik { matheSeeds[stufe, default: 0] += 3 }
        case .kompass(let id):
            guard runde == nil, pause(fach: nil) == nil,
                  wiedergabe || !pausierteSpielkarten.contains(id),
                  let karte = verlauf.last(where: {
                      $0.kanton == kanton && $0.karte.stufe == stufe &&
                      $0.karte.id == id && fächer.contains($0.karte.fach)
                  })?.karte,
                  Lernkompass.aktiv(karte),
                  starten([Lernkompass.übung(zu: karte, verlauf: verlauf)], wiederholung: true) else { return false }
        case .wiederholen, .fachwiederholen:
            // Die beiden älteren Ziehungen müssen beim Laden unverändert bleiben.
            guard runde == nil, pause(fach: nil) == nil else { return false }
            let karten = Array(wiedervorlage(aktuell: aktion == .fachwiederholen).prefix(3))
            guard wiedergabe || pausierteSpielkarten.isDisjoint(with: karten.map(\.id)),
                  starten(karten, wiederholung: true) else { return false }
        case .fachwiederholenV2:
            guard runde == nil, pause(fach: nil) == nil,
                  starten(Array(fachmerkliste.prefix(3)), wiederholung: true) else { return false }
        case .pausenwechselV1(let von, let zu):
            // Ein einziger Journalschritt. Die bestätigte Seite bleibt erhalten,
            // die angefangene Karte behält ihre erste Anzeige, Wahl und Hilfe.
            guard var alt = runde, alt.nummer == von, pauseVorNächsterKarte?.nummer == zu,
                  let i = pausen.firstIndex(where: { $0.nummer == zu }) else { return false }
            alt.kartenstimme.unterbrechen()
            runde = pausen.remove(at: i)
            pausen.append(alt)
        case .fortsetzen(let nummer):
            // Auch in älteren Heften mit gleichzeitig begonnenen Karten
            // bleiben beide Versuche unter ihrer eigenen Nummer erreichbar.
            guard runde == nil, let i = pausen.firstIndex(where: { $0.nummer == nummer }) else { return false }
            let alt = pausen.remove(at: i)
            kanton = alt.kanton
            stufe = alt.stufe
            runde = alt
        case .beenden:
            guard var alt = runde else { return false }
            alt.kartenstimme.unterbrechen()
            if !alt.fertig { pausen.append(alt) }
            runde = nil
        case .kartentonV1(let bezug, let schritt):
            guard var aktuell = runde, let karte = aktuell.karte, aktuell.abgabe == nil,
                  aktuell.kartenstimme.anwenden(schritt, bezug: bezug, runde: aktuell.nummer,
                                                karte: karte, tipp: aktuell.tipp) else { return false }
            aktuell.ton = true
            runde = aktuell
        case .wählen, .tipp, .vorlesen, .prüfen, .weiter, .modulAuslassenV1:
            guard var aktuell = runde, let karte = aktuell.karte else { return false }
            if aktion == .weiter || aktion == .modulAuslassenV1 {
                if aktion == .modulAuslassenV1 {
                    guard aktuell.istModultest, aktuell.abgabe == nil else { return false }
                    aktuell.ausgelassen += 1
                } else {
                    guard aktuell.abgabe != nil, wiedergabe || pauseVorNächsterKarte == nil else { return false }
                }
                aktuell.index += 1
                aktuell.anzeigeSchritt = schritte.count
                aktuell.wahl = nil
                aktuell.tipp = false
                aktuell.ton = false
                aktuell.kartenstimme = Kartenstimme()
            } else {
                guard aktuell.abgabe == nil else { return false }
                aktuell.kartenstimme.unterbrechen()
                switch aktion {
                case .wählen(let position):
                    guard karte.antworten.indices.contains(position), aktuell.wahl != position else { return false }
                    aktuell.wahl = position
                case .tipp:
                    guard !aktuell.tipp else { return false }
                    aktuell.tipp = true
                case .vorlesen:
                    guard !aktuell.ton else { return false }
                    aktuell.ton = true
                    aktuell.kartenstimme.frühereAnfrage = true
                case .prüfen:
                    guard let wahl = aktuell.wahl else { return false }
                    let antwort = Antwort(karte: karte, kanton: kanton, wahl: wahl, mitTipp: aktuell.tipp,
                                          tonAngefordert: aktuell.ton, kartenstimme: aktuell.kartenstimme,
                                          zeit: zeit, anzeigeSchritt: aktuell.anzeigeSchritt,
                                          lektionsstand: lektionen.revision)
                    aktuell.antworten.append(antwort)
                    verlauf.append(antwort)
                default: return false
                }
            }
            runde = aktuell
        }
        if let runde, runde.istModultest {
            if let vor {
                if aktion == .prüfen {
                    modulspuren.append(Modulspur(id: vor, kanton: kanton, art: .bestätigt(verlauf.count - 1), zeit: zeit))
                } else if aktion == .modulAuslassenV1 {
                    modulspuren.append(Modulspur(id: vor, kanton: kanton, art: .übersprungen, zeit: zeit))
                }
            }
            switch aktion {
            case .modultestV1, .modulwechselV1, .modulAuslassenV1, .weiter:
                if let karte = runde.karte {
                    modulspuren.append(Modulspur(id: karte.id, kanton: kanton, art: .gezeigt, zeit: zeit))
                }
            default: break
            }
        }
        // Freiheft erfasst bei eigenen Einträgen auch im flüchtigen Betrieb die Gerätezeit.
        if case .freiversuchV1 = aktion { } else { freiheft.gerätezeit(zeit) }
        if case .denkV1 = aktion { } else { denkbuch.gerätezeit(zeit) }
        if case .atelierV1 = aktion { } else { atelier.gerätezeit(zeit) }
        lektionen.gerätezeit(zeit)
        tagesheft.gerätezeit(zeit)
        jahresmappe.gerätezeit(zeit)
        zieljournal.gerätezeit(zeit)
        deutschjournal.gerätezeit(zeit)
        mathejournal.gerätezeit(zeit)
        if case .medienfolgeV1 = aktion { } else { medienmappe.gerätezeit(zeit) }
        if case .klassenratV1 = aktion { } else { ratsbuch.gerätezeit(zeit) }
        if case .zahlenaufgabeV1 = aktion { } else { zahlenheft.gerätezeit(zeit) }
        fallheft.gerätezeit(zeit)
        stationen.gerätezeit(zeit)
        forschen.gerätezeit(zeit)
        sprache.gerätezeit(zeit)
        spätesteGerätezeit = max(spätesteGerätezeit, zeit)
        schritte.append(Schritt(aktion: aktion, zeit: zeit, karte: vor))
        merke(aktion, karteOffen: vor != nil)
        return true
    }
}
