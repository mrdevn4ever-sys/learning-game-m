import Foundation

/// Die redaktionellen Fragen zum Üben gehören nicht zum Modultest.
/// Alle Verweise beziehen sich auf einen Abschnitt des Jahreswegs.
public struct Zielweg: Identifiable, Equatable, Sendable {
    public enum Teil: String, CaseIterable, Codable, Sendable {
        case einstieg, üben, anwenden, wiederholen
        public var titel: String {
            switch self {
            case .einstieg: "Vorwissen ausprobieren"
            case .üben: "Schritt für Schritt"
            case .anwenden: "In einer neuen Situation"
            case .wiederholen: "Noch einmal anders"
            }
        }
        public var symbol: String {
            switch self {
            case .einstieg: "figure.walk"
            case .üben: "pencil"
            case .anwenden: "point.topleft.down.to.point.bottomright.curvepath"
            case .wiederholen: "clock.arrow.circlepath"
            }
        }
        fileprivate var stelle: Int {
            switch self {
            case .einstieg: 0
            case .üben: 1
            case .anwenden: 2
            case .wiederholen: 3
            }
        }
    }

    public struct Fall: Sendable, Equatable {
        public let frage, tipp, schritt, grund: String
        fileprivate let lösung, abweichung: String

        private let fach: Reisefach

        fileprivate init(_ f: [String], fach: Reisefach) {
            self.fach = fach
            frage = f[0]
            lösung = f[1]
            abweichung = f[2]
            tipp = f[3]
            schritt = f[4]
            grund = f[5]
        }

        public var auflösung: String { "Hier passt «" + lösung + "». " + grund }

        // Nur ganze Zahlen ohne vorgeschriebene Schreibweise. Kommas,
        // Brüche und Einheiten werden nie durch Entfernen von Zeichen geraten.
        private static func ganz(_ text: String) -> Int? {
            var s = text
            let negativ = s.hasPrefix("−") || s.hasPrefix("-")
            if negativ || s.hasPrefix("+") { s.removeFirst() }
            let gruppen = s.split(omittingEmptySubsequences: false) { "'’ \u{202f}\u{00a0}\u{2009}".contains($0) }
            guard let erste = gruppen.first, !erste.isEmpty,
                  gruppen.count == 1 || (erste.count <= 3 && gruppen.dropFirst().allSatisfy({ $0.count == 3 })),
                  gruppen.allSatisfy({ $0.utf8.allSatisfy { (48...57).contains($0) } }),
                  let n = Int(gruppen.joined()) else { return nil }
            return negativ ? -n : n
        }

        public var ganzeZahlen: Bool { Self.zahlenpaar(lösung, abweichung) }

        /// Gemeinsam für Übungsweg und Zusatzfrage. Erst nach einem offenen
        /// Vergleich die Form ansehen. Nur feste Texte, ohne Antwortschlüssel.
        public static func schreibhilfe(ganzeZahlen: Bool, nachOffenerEingabe text: String? = nil) -> String {
            guard let text else {
                return ganzeZahlen
                    ? "Benutze Ziffern für eine ganze Zahl. Lass Rechnung und Einheit weg."
                    : "Achte auf grosse und kleine Buchstaben und auf die Satzzeichen."
            }
            guard text.utf8.count <= 960 else {
                return "Dieser Eintrag ist zu lang. Kürze ihn auf die Antwort zur Frage."
            }
            guard ganzeZahlen else {
                return "Das zählt nicht als Fehler. Mit «Schreiben oder zeichnen» kannst du deine Idee zeigen. Ich bewerte die Skizze nicht."
            }
            if text.contains(where: { ",./".contains($0) }) {
                return "Prüfe die Rechnung und die Einheit. Runde nicht einfach und lass keine Ziffern weg."
            }
            if text.split(whereSeparator: { !$0.isNumber }).count > 1 {
                return "Probiere deine Ideen in einer Skizze aus. Trage dann nur ein Ergebnis ein."
            }
            if text.contains(where: { $0.isLetter }) {
                return "Schreib die Zahl mit Ziffern und lass Wörter weg."
            }
            return "Probiere «Mit Stift, Finger oder Tasten». Dort kannst du jede Stelle einzeln eintragen."
        }

        static func zahlenpaar(_ lösung: String, _ abweichung: String) -> Bool {
            guard let a = ganz(lösung), let b = ganz(abweichung) else { return false }
            return a != b
        }

        public enum Vergleich: String, Codable, Sendable {
            case ziel, alternative, andererWert
        }

        /// Bei unbekanntem Wortlaut ist eine eigene Formulierung möglich.
        /// Eine solche Eingabe wird weder gespeichert noch als Fehler gezählt.
        public func vergleichen(_ roh: String) -> Vergleich? {
            Self.vergleichen(roh, lösung: lösung, abweichung: abweichung, fach: fach)
        }

        /// Varianten nur aus den redaktionellen Vorgaben bilden. Im Wort
        /// kann die Tastatur den Apostroph gerade setzen. Vor dem letzten
        /// französischen ? oder ! darf der Abstand fehlen.
        private static func tastenformen(_ vorgabe: String, fach: Reisefach) -> Set<String> {
            var formen: Set<String> = [vorgabe]
            if vorgabe.contains("’") {
                let teile = vorgabe.components(separatedBy: "’")
                if teile.count == 2, teile[0].last?.isLetter == true, teile[1].first?.isLetter == true {
                    formen.insert(teile.joined(separator: "'"))
                }
            }
            if fach == .franzoesisch, vorgabe.hasSuffix(" ?") || vorgabe.hasSuffix(" !") {
                let kompakt = formen.map { String($0.dropLast(2)) + String($0.suffix(1)) }
                formen.formUnion(kompakt)
            }
            return formen
        }

        static func vergleichen(_ roh: String, lösung: String, abweichung: String,
                                fach: Reisefach? = nil) -> Vergleich? {
            guard roh.utf8.count <= 960,
                  let start = roh.firstIndex(where: { !$0.isWhitespace }),
                  let ende = roh.lastIndex(where: { !$0.isWhitespace }) else { return nil }
            let sauber = String(roh[start...ende])
            if zahlenpaar(lösung, abweichung) {
                guard let n = ganz(sauber) else { return nil }
                if n == ganz(lösung) { return .ziel }
                if n == ganz(abweichung) { return .alternative }
                return .andererWert
            }
            let text = sauber.split(whereSeparator: \.isWhitespace).joined(separator: " ")
            if let fach, fach == .englisch || fach == .franzoesisch {
                let passend = tastenformen(lösung, fach: fach)
                let anders = tastenformen(abweichung, fach: fach)
                guard passend.isDisjoint(with: anders) else { return nil }
                if passend.contains(text) { return .ziel }
                if anders.contains(text) { return .alternative }
                return nil
            }
            if text == lösung { return .ziel }
            if text == abweichung { return .alternative }
            return nil
        }
    }

    private struct Zeile: Decodable, Sendable {
        let id, vorwissen, darstellung: String
        let fragen: [[String]]
    }

    public let id: String
    public let titel: String
    public let fach: Reisefach
    public let klasse: Int
    public let vorwissen, darstellung: String
    private let fragen: [Fall]

    public func fall(_ teil: Teil) -> Fall { fragen[teil.stelle] }

    /// Eine andere Aufgabe und ein anderer Lösungswortlaut sind
    /// gesichert. Über die selbstständige Übertragung ist damit nichts gesagt.
    func anwendung(nach frage: Freifrage, zuerst: Teil) -> Teil? {
        anwendungen(nach: frage, zuerst: zuerst).first
    }

    func anwendungen(nach frage: Freifrage, zuerst: Teil) -> [Teil] {
        guard id == frage.id, fach == frage.fach, klasse == frage.klasse else { return [] }
        let teile: [Teil] = zuerst == .wiederholen ? [.wiederholen, .anwenden] : [.anwenden, .wiederholen]
        return teile.filter { teil in
            let aufgabe = self.fall(teil)
            guard aufgabe.frage != frage.frage, aufgabe.frage != frage.zeigen else { return false }
            return !frage.gleicheAntwort(aufgabe.lösung, bei: aufgabe)
        }
    }

    public static func finden(_ id: String) -> Self? { katalog[id] }

    public static func angebot(_ kanton: Reisekanton, _ klasse: Int) -> [Self] {
        kanton.fächer(stufe: klasse).flatMap { fach in
            (Lernpfad(fach: fach, stufe: klasse, kanton: kanton)?.abschnitte ?? []).compactMap { finden($0.id) }
        }
    }

    private static let katalog: [String: Self] = {
        guard let zeilen = try? JSONDecoder().decode([Zeile].self, from: Data(inhalt.utf8)),
              zeilen.count == 147 else { return [:] }
        var liste = [String: Self]()
        for z in zeilen {
            guard liste[z.id] == nil, let modul = Modulfrage.paar(z.id).first,
                  z.fragen.count == Teil.allCases.count,
                  z.fragen.allSatisfy({ $0.count == 6 && !$0.contains("") && $0[1] != $0[2] })
            else { return [:] }
            liste[z.id] = Self(id: z.id, titel: modul.titel, fach: modul.karte.fach, klasse: modul.karte.stufe,
                vorwissen: z.vorwissen, darstellung: z.darstellung, fragen: z.fragen.map { Fall($0, fach: modul.karte.fach) })
        }
        return liste
    }()

    public enum Eingabe: Codable, Equatable, Sendable {
        case auswahl(Int)
        case tastatur(Fall.Vergleich)
        case schreibblattV1(Fall.Vergleich)
    }

    public enum Schritt: Codable, Equatable, Sendable {
        case beginnen, auswahl, darstellung, tipp, vorlesen, abgeben(Eingabe)
        case probeV1(Zielprobe.Schritt)
        case tastaturV1
        case grundlageV1(Grundversuch.Schritt)
    }

    /// Ein angefangener Versuch bleibt auf diesem Blatt geparkt. Beim
    /// Wiederöffnen gelten dieselbe Reihenfolge und alle schon geöffneten Hilfen.
    public struct Versuch: Sendable, Equatable, Identifiable {
        public struct Kennung: Codable, Hashable, Sendable {
            public let ziel: String
            public let teil: Teil
            public let nummer: Int
        }
        public let id: Kennung
        public let kanton: Reisekanton
        public let start: Int64
        fileprivate let abschnitt: Int
        // Nur ein vollständig mit der alten Kennung geführter Versuch darf
        // einen früher erlaubten Kantonswechsel im Verlauf enthalten.
        fileprivate var bisherNurV1: Bool
        public fileprivate(set) var auswahl = false
        public fileprivate(set) var zurückZurEingabe = false
        public fileprivate(set) var darstellung = false
        public fileprivate(set) var tipps = 0
        public fileprivate(set) var vorlesen = false

        public fileprivate(set) var vorübung: Grundversuch?
        public var hilfe: Bool { tipps > 0 || darstellung || vorlesen || zurückZurEingabe || vorübung != nil }

        fileprivate func zeitBelegt(bis ende: Int64, in epoche: Int) -> Bool {
            abschnitt == epoche && start > 0 && start <= ende
        }

        fileprivate var rechts: Bool {
            var mix = UInt64(id.teil.stelle + 1)
            for zeichen in id.ziel.utf8 { mix = mix &* 131 &+ UInt64(zeichen) }
            return ((mix >> 3) ^ mix ^ UInt64(id.nummer)) & 1 == 1
        }

        public var möglichkeiten: [String] {
            guard auswahl, let frage = Zielweg.finden(id.ziel)?.fall(id.teil) else { return [] }
            return rechts ? [frage.abweichung, frage.lösung] : [frage.lösung, frage.abweichung]
        }

        fileprivate func vergleich(_ eingabe: Eingabe, _ fall: Fall) -> Fall.Vergleich? {
            switch eingabe {
            case .auswahl(let index):
                guard auswahl, index == 0 || index == 1 else { return nil }
                return (index == 1) == rechts ? .ziel : .alternative
            case .schreibblattV1(let art):
                guard !auswahl, fall.ganzeZahlen else { return nil }
                return art
            case .tastatur(let art):
                guard !auswahl, art != .andererWert || fall.ganzeZahlen else { return nil }
                return art
            }
        }
    }

    public struct Beobachtung: Sendable, Equatable, Identifiable {
        public var id: Versuch.Kennung { versuch.id }
        public let versuch: Versuch
        public let kanton: Reisekanton
        public let eingabe: Eingabe
        public let vergleich: Fall.Vergleich
        public let zeit: Int64
        fileprivate let abschnitt: Int
        public let pause: Int64?
        public let tage: Int
        public let früherBearbeitet: Bool
        public var passt: Bool { vergleich == .ziel }
        fileprivate var zeitBelegt: Bool { versuch.zeitBelegt(bis: zeit, in: abschnitt) }

        public var ergebnis: String {
            switch (eingabe, vergleich) {
            case (.auswahl, .ziel): "Die gewählte Antwort passt."
            case (.auswahl, _): "Die gewählte Antwort passt hier noch nicht."
            case (.tastatur, .ziel), (.schreibblattV1, .ziel): "Die Eingabe passt zur hinterlegten Lösung."
            case (.tastatur, .andererWert), (.schreibblattV1, .andererWert): "Die eingegebene Zahl hat einen anderen Wert."
            case (.tastatur, .alternative), (.schreibblattV1, .alternative): "Diese Eingabe passt hier noch nicht."
            }
        }

        public var hilfetext: String {
            var teile = [String]()
            if versuch.zurückZurEingabe { teile.append("Antworten vor der Rückkehr zur Eingabe gesehen") }
            if let grund = versuch.vorübung { teile.append(grund.einordnung) }
            if versuch.darstellung { teile.append("Andere Erklärung geöffnet") }
            if versuch.tipps > 0 {
                let inhalt = versuch.tipps == 3 ? "Lösung mit Begründung vor der Abgabe geöffnet" :
                    versuch.tipps == 2 ? "Ersten Schritt vor der Abgabe geöffnet" : "Tipp vor der Abgabe geöffnet"
                teile.append("Hilfe \(versuch.tipps) von 3 geöffnet · " + inhalt)
            }
            if versuch.vorlesen { teile.append("Vorlesen angefordert") }
            if teile.isEmpty { teile.append("Keine Hilfe auf diesem Blatt geöffnet") }
            if case .schreibblattV1 = eingabe { teile.append("Zahl vom Schreibblatt übernommen") }
            if früherBearbeitet { teile.append("Aufgabe schon einmal beantwortet") }
            return teile.joined(separator: " · ")
        }
    }
}

public typealias Zielkennung = Zielweg.Versuch.Kennung

/// Getrennte Zustände je Abschnitt, je Teil genau ein offener Versuch.
/// Freie Texte, Zeichnungen und nicht zuordenbare Antworten gelangen nie
/// in das Ereignisjournal. Geschrieben wird nur ein enger Vergleichsbefund.
public struct Zieljournal: Equatable, Sendable {
    public struct Empfehlung: Equatable, Sendable {
        public let teil: Zielweg.Teil
        public let grund: String
        public let fällig: Bool
        public let zeitOffen: Bool
        public let ab: Int64?
    }

    public struct Spur: Equatable, Sendable {
        public fileprivate(set) var offen = [Zielweg.Teil: Zielweg.Versuch]()
        public fileprivate(set) var zuletzt = [Zielweg.Teil: Zielweg.Beobachtung]()
        public fileprivate(set) var letzte: Zielweg.Beobachtung?
        // Der Abstand bezieht sich auf die letzte Übungsantwort. Eine
        // früh begonnene Übung kann den bisherigen Termin offen lassen.
        fileprivate var anker: Zielweg.Beobachtung?
        fileprivate var offenerTermin: Int64?
        fileprivate var jeKanton = [Reisekanton: [Zielweg.Teil: Zielweg.Beobachtung]]()

        public func letzteAntwort(_ teil: Zielweg.Teil, kanton: Reisekanton) -> Zielweg.Beobachtung? {
            jeKanton[kanton]?[teil]
        }

        fileprivate func nächste(_ id: String, teil: Zielweg.Teil) -> Zielkennung {
            offen[teil]?.id ?? Zielkennung(ziel: id, teil: teil, nummer: (zuletzt[teil]?.id.nummer ?? 0) + 1)
        }
    }

    private var spuren = [String: Spur]()
    public private(set) var belege = [Zielweg.Beobachtung]()
    private var proben = [Zielkennung: Zielprobe]()
    private var begegnungen = [String: [Zielprobe.Art: Int]]()
    private var abschnitt = 0
    private var zeit: Int64?
    private static let tag: Int64 = 86_400

    public func spur(_ id: String) -> Spur { spuren[id] ?? Spur() }
    public func nächste(_ id: String, _ teil: Zielweg.Teil) -> Zielkennung { spur(id).nächste(id, teil: teil) }

    public func versuch(_ id: Zielkennung) -> Zielweg.Versuch? {
        guard let v = spuren[id.ziel]?.offen[id.teil], v.id == id else { return nil }
        return v
    }

    public func beobachtung(_ id: Zielkennung) -> Zielweg.Beobachtung? {
        guard let b = spuren[id.ziel]?.zuletzt[id.teil], b.id == id else { return nil }
        return b
    }

    public func probe(_ id: Zielkennung) -> Zielprobe? { proben[id] }

    public func beobachtung(_ id: Zielkennung, kanton: Reisekanton) -> Zielweg.Beobachtung? {
        guard let b = spur(id.ziel).letzteAntwort(id.teil, kanton: kanton), b.id == id else { return nil }
        return b
    }

    /// Eine offene Rückfrage bleibt auch erreichbar, wenn im anderen
    /// Kanton eine Aufgabe desselben Teils bearbeitet wird.
    public func rückfrage(_ id: Zielkennung, kanton: Reisekanton) -> Zielprobe? {
        guard let b = beobachtung(id, kanton: kanton),
              spur(id.ziel).offen[id.teil] == nil || proben[id]?.offen != nil,
              Zielprobe.aufgabe(id.ziel, .auftrag) != nil else { return nil }
        return proben[id] ?? Zielprobe(b)
    }

    public func offeneFrage(_ ziel: String, _ teil: Zielweg.Teil, kanton: Reisekanton) -> Zielkennung? {
        guard let b = spur(ziel).letzteAntwort(teil, kanton: kanton),
              rückfrage(b.id, kanton: kanton)?.offen != nil else { return nil }
        return b.id
    }

    public func fortsetzen(_ ziel: String, kanton: Reisekanton) -> Zielkennung? {
        for teil in Zielweg.Teil.allCases {
            if let b = spur(ziel).letzteAntwort(teil, kanton: kanton),
               proben[b.id]?.offen != nil { return b.id }
        }
        return nil
    }

    private mutating func ergänzen(_ id: Zielkennung, _ aktion: Zielprobe.Schritt, kanton: Reisekanton) -> Bool {
        guard var p = rückfrage(id, kanton: kanton) else { return false }
        let nummer: Int
        if case .öffnen(let art) = aktion { nummer = (begegnungen[id.ziel]?[art] ?? 0) + 1 }
        else { nummer = 0 }
        guard p.anwenden(aktion, begegnung: nummer) else { return false }
        if case .öffnen(let art) = aktion { begegnungen[id.ziel, default: [:]][art] = nummer }
        proben[id] = p
        return true
    }

    /// Zwei Zeitstempel vor einem Rücksprung können später erneut erreicht
    /// werden. Deshalb müssen Beginn und Abgabe zur aktuellen Uhrfolge gehören.
    func imAktuellenAbschnitt(_ b: Zielweg.Beobachtung) -> Bool {
        b.abschnitt == abschnitt && b.zeitBelegt
    }

    /// Eine zurückgestellte Uhr trennt alle Zeitreihen, auch wenn der
    /// Wechsel etwa beim Öffnen einer anderen Klasse protokolliert wurde.
    mutating func gerätezeit(_ neu: Int64) {
        if neu == 0 || neu < (zeit ?? 0) { abschnitt += 1 }
        zeit = neu
    }

    /// Eine Rückfrage kann die Frist ab der zugehörigen Abgabe verkürzen.
    /// Auch dann gilt ein noch früherer, nicht erledigter Termin weiter.
    private func übungsfrist(_ spur: Spur, im abschnitt: Int) -> Int64? {
        guard let b = spur.anker, b.abschnitt == abschnitt else { return nil }
        // Eine Abgabe aus einem vor der Uhrenkorrektur geöffneten Blatt
        // darf nur eine bereits gültige, noch offene Frist weiterführen.
        guard b.zeitBelegt else { return spur.offenerTermin }
        let tage = proben[b.id]?.früherÜben == true ? 1 : b.tage
        let neu = b.zeit + Int64(tage) * Self.tag
        let ab = min(spur.offenerTermin ?? neu, neu)
        return ab <= 253_402_300_799 ? ab : nil
    }

    mutating func anwenden(_ id: Zielkennung, _ schritt: Zielweg.Schritt, kanton: Reisekanton,
                           klasse: Int, jetzt: Int64, übernahmeV1: Bool = false) -> Bool {
        guard let weg = Zielweg.finden(id.ziel), weg.klasse == klasse,
              kanton.fächer(stufe: klasse).contains(weg.fach) else { return false }
        if case .probeV1(let aktion) = schritt { return ergänzen(id, aktion, kanton: kanton) }
        var spur = spur(id.ziel)
        // Geprüft wird vor dem Übernehmen der Uhr. Ein abgelehnter Schritt
        // darf auch die zeitliche Einordnung nicht ändern.
        let epoche = abschnitt + (jetzt == 0 || jetzt < (zeit ?? 0) ? 1 : 0)
        if let b = spur.letzteAntwort(id.teil, kanton: kanton), proben[b.id]?.offen != nil { return false }
        if schritt == .beginnen {
            guard spur.offen[id.teil] == nil, spur.nächste(id.ziel, teil: id.teil) == id else { return false }
            spur.offen[id.teil] = Zielweg.Versuch(id: id, kanton: kanton, start: jetzt, abschnitt: epoche,
                                                    bisherNurV1: übernahmeV1)
            spuren[id.ziel] = spur
            return true
        }
        guard var v = spur.offen[id.teil], v.id == id,
              v.kanton == kanton || (übernahmeV1 && v.bisherNurV1) else { return false }
        // Ein fehlgeschlagener Schritt verwirft die lokale Kopie unverändert.
        if !übernahmeV1 { v.bisherNurV1 = false }
        switch schritt {
        case .beginnen, .probeV1: return false
        case .grundlageV1(let zug):
            guard v.kanton == kanton, let kurs = Grundkurs.finden(id.ziel) else { return false }
            var grund = v.vorübung ?? Grundversuch(kurs, nummer: id.nummer)
            guard grund.anwenden(zug) else { return false }
            v.vorübung = grund
        case .auswahl:
            guard !v.auswahl else { return false }
            v.auswahl = true
        case .tastaturV1:
            guard v.auswahl else { return false }
            v.auswahl = false
            v.zurückZurEingabe = true
        case .darstellung:
            guard !v.darstellung else { return false }
            v.darstellung = true
        case .tipp:
            guard v.tipps < 3 else { return false }
            v.tipps += 1
        case .vorlesen:
            guard !v.vorlesen else { return false }
            v.vorlesen = true
        case .abgeben(let antwort):
            guard let befund = v.vergleich(antwort, weg.fall(id.teil)) else { return false }
            var abstand: Int64?
            var tage = 1
            let zeitBelegt = v.zeitBelegt(bis: jetzt, in: epoche)
            if id.teil != .einstieg, let vorher = spur.anker, zeitBelegt,
               epoche == vorher.abschnitt, vorher.zeitBelegt {
                if v.start >= vorher.zeit {
                    abstand = v.start - vorher.zeit
                }
                // Erst eine andere Aufgabe nach der vorgesehenen Pause darf
                // den Übungsabstand erhöhen. Eine am Vortag geöffnete Aufgabe
                // wird durch späteres Absenden nicht zu einer neuen Begegnung.
                if befund == .ziel && !v.hilfe && vorher.passt && !vorher.versuch.hilfe &&
                    proben[vorher.id]?.früherÜben != true {
                    tage = vorher.tage
                    if let abstand, id.teil != vorher.id.teil, id.teil != .üben,
                       abstand >= Int64(tage) * Self.tag {
                        tage = [1: 3, 3: 7, 7: 14, 14: 28][tage] ?? 28
                    }
                }
            }
            let eintrag = Zielweg.Beobachtung(versuch: v, kanton: kanton, eingabe: antwort,
                vergleich: befund, zeit: jetzt, abschnitt: epoche, pause: abstand, tage: tage,
                früherBearbeitet: spur.zuletzt[id.teil] != nil)
            spur.zuletzt[id.teil] = eintrag
            spur.jeKanton[kanton, default: [:]][id.teil] = eintrag
            spur.letzte = eintrag
            if id.teil != .einstieg {
                // Nur ein ab dem Termin geöffnetes Blatt erledigt ihn.
                // Die neue Antwort zählt trotzdem für den nächsten Abstand.
                spur.offenerTermin = übungsfrist(spur, im: epoche).flatMap { ab in
                    zeitBelegt && v.start >= ab ? nil : ab
                }
                spur.anker = eintrag
            }
            spur.offen[id.teil] = nil
            spuren[id.ziel] = spur
            belege.append(eintrag)
            return true
        }
        spur.offen[id.teil] = v
        spuren[id.ziel] = spur
        return true
    }

    public func empfehlung(_ id: String, jetzt: Int64, uhrUnsicher: Bool = false,
                           fortsetzen: Bool = true, kanton: Reisekanton? = nil) -> Empfehlung {
        let spur = spur(id)
        let anker = spur.anker
        let zuverlässig = !uhrUnsicher && (1...253_402_300_799).contains(jetzt) && (zeit ?? 0) <= jetzt
        let kurz = anker.map { proben[$0.id]?.früherÜben == true } ?? false
        let termin = zuverlässig ? übungsfrist(spur, im: abschnitt) : nil
        let fällig = termin.map { $0 <= jetzt } ?? false
        func vorschlag(_ teil: Zielweg.Teil, _ text: String) -> Empfehlung {
            Empfehlung(teil: teil, grund: text, fällig: fällig,
                       zeitOffen: anker != nil && termin == nil, ab: termin)
        }
        // Der Übungstermin gehört weiter zum Ziel. Fortsetzen lässt sich
        // im gewählten Kanton nur ein dort begonnenes Blatt.
        if fortsetzen, let teil = Zielweg.Teil.allCases.first(where: { teil in
            guard let versuch = spur.offen[teil] else { return false }
            return kanton == nil || versuch.kanton == kanton
        }) {
            return vorschlag(teil, "Hier hast du schon angefangen. Deine geöffneten Hilfen bleiben erhalten.")
        }
        guard let letzte = spur.letzte else {
            return vorschlag(.einstieg, "Mit einer kleinen Frage kannst du prüfen, was du schon kennst. Du darfst sie überspringen.")
        }
        if let g = letzte.versuch.vorübung, g.passt == false {
            let teil: Zielweg.Teil = letzte.id.teil == .einstieg ? .üben : .einstieg
            let stand = letzte.passt ? "Deine eigentliche Antwort passt." : "Probier einen kleineren Schritt."
            return vorschlag(teil, stand + " Bei der Vorübung war deine Wahl anders. Schau dir das Beispiel zum Nachmachen an und probiere dann diese Aufgabe.")
        }
        if letzte.id.teil == .einstieg {
            if !letzte.passt || letzte.versuch.hilfe {
                return vorschlag(.üben, "Schau dir zuerst die andere Erklärung an. Probiere dann einen Schritt. Du kannst jederzeit einen Tipp holen.")
            }
            return vorschlag(.üben, "Die erste Antwort passt. Probiere das jetzt an einem anderen Beispiel.")
        }
        if !letzte.passt {
            if letzte.vergleich == .andererWert {
                return vorschlag(.einstieg, "Deine Zahl hat einen anderen Wert. Prüfe die Eingabe und versuche die kurze Frage zum Einstieg.")
            }
            return vorschlag(.einstieg, "Die Antwort passte noch nicht. Mit der kleinen Frage kannst du prüfen, ob der erste Schritt klar ist.")
        }
        if kurz && anker?.id == letzte.id {
            return vorschlag(.üben, "Bei den Zusatzfragen gab es eine eigene Angabe, eine Hilfe oder eine abweichende Antwort. Probiere den Übungsschritt erneut.")
        }
        if letzte.versuch.hilfe {
            let teil: Zielweg.Teil = letzte.id.teil == .anwenden ? .wiederholen : .anwenden
            return vorschlag(teil, "Auf dem letzten Blatt war eine Hilfe oder das Vorlesen geöffnet. Versuche einen anderen Fall. Die Tipps bleiben zunächst zu.")
        }
        if letzte.id.teil == .üben {
            return vorschlag(.anwenden, "Der Schritt passt. Finde heraus, ob du ihn in einer anderen Situation wiedererkennst.")
        }
        let nächster: Zielweg.Teil = letzte.id.teil == .anwenden ? .wiederholen : .anwenden
        if termin == nil {
            return vorschlag(nächster, "Die Zeit ist unklar. Du kannst üben. Wir wissen nicht, wie lang die Pause war.")
        }
        return vorschlag(nächster, fällig
            ? "Nach der Geräteuhr ist wieder Zeit zum Üben. Probiere die andere Aufgabe."
            : "Eine Pause passt jetzt gut. Du kannst auch gleich eine andere Aufgabe wählen.")
    }
}

public extension Zieljournal {
    struct Vorschlag: Identifiable, Sendable, Equatable {
        public var id: String { weg.id }
        public let weg: Zielweg
        public let wahl: Empfehlung
        public let hinweis: String
    }

    /// Bei unterschiedlichen Fächern konkurrieren weder die geschätzte
    /// Schwierigkeit noch Punkte. Zuerst offene Versuche, dann fällige
    /// Begegnungen und konkrete Fragen, zu denen ein Tipp geöffnet wurde.
    func tagesziel(_ angebot: [Zielweg], jetzt: Int64,
                   modul: [Lernreise.Antwort] = [], uhrUnsicher: Bool = false,
                   kanton: Reisekanton? = nil) -> Vorschlag? {
        var vorschläge = [Vorschlag]()
        for weg in angebot {
            let wahl = empfehlung(weg.id, jetzt: jetzt, uhrUnsicher: uhrUnsicher, kanton: kanton)
            // Die eigene Rückfrage bleibt auch neben einem neuen Versuch
            // desselben Teils im anderen Kanton erreichbar.
            if let kanton, let frage = fortsetzen(weg.id, kanton: kanton) {
                let direkt = Empfehlung(teil: frage.teil, grund: "Zu diesem Ziel hast du noch eine Zusatzfrage offen.",
                                        fällig: wahl.fällig, zeitOffen: wahl.zeitOffen, ab: wahl.ab)
                return Vorschlag(weg: weg, wahl: direkt, hinweis: direkt.grund)
            }
            if let kanton, let ort = spur(weg.id).offen[wahl.teil]?.kanton, ort != kanton { continue }
            vorschläge.append(Vorschlag(weg: weg, wahl: wahl, hinweis: wahl.grund))
        }
        if let offen = vorschläge.first(where: { spur($0.id).offen[$0.wahl.teil] != nil }) { return offen }
        if let fällig = vorschläge.filter({ $0.wahl.fällig }).min(by: { ($0.wahl.ab ?? 0) < ($1.wahl.ab ?? 0) }) {
            return fällig
        }
        if let versucht = vorschläge.first(where: {
            guard let b = spur($0.id).letzte else { return false }
            return !b.passt || b.versuch.hilfe ||
                (b.id == spur($0.id).anker?.id && probe(b.id)?.früherÜben == true)
        }) { return versucht }
        var gesehen = Set<String>()
        for abgabe in modul.reversed() {
            // Erst das angeforderte Profil wählen. Ein neuerer Treffer im
            // anderen Kanton darf die eigene Modulantwort nicht verdecken.
            if let kanton, abgabe.kanton != kanton { continue }
            guard let frage = Modulfrage.finden(abgabe.karte.id), gesehen.insert(frage.abschnitt).inserted,
                  (!abgabe.passt || abgabe.mitTipp),
                  let einstieg = vorschläge.first(where: { $0.id == frage.abschnitt }),
                  spur(einstieg.id).letzte == nil else { continue }
            let text = abgabe.passt ? "Bei der Modulfrage hast du einen Tipp geöffnet." :
                "Deine letzte Wahl in diesem Abschnitt des Modultests passte noch nicht."
            return Vorschlag(weg: einstieg.weg, wahl: einstieg.wahl,
                hinweis: text + " Hier kannst du an einem anderen Beispiel üben.")
        }
        return vorschläge.first(where: {
            guard let b = spur($0.id).letzte else { return false }
            return b.id.teil == .einstieg || b.id.teil == .üben
        }) ?? vorschläge.first(where: { spur($0.id).letzte == nil }) ?? vorschläge.first
    }

    /// Getrennte Berichtszeilen. Derselbe Abschnitt kann nach einem Wechsel
    /// im anderen Kanton weiter geübt werden. Beide Ortsangaben bleiben lesbar.
    func bericht(_ b: Zielweg.Beobachtung) -> String {
        guard let ziel = Zielweg.finden(b.id.ziel) else { return "Das frühere Ziel ist nicht mehr im Katalog." }
        let fall = ziel.fall(b.id.teil)
        var teile = [
            "\(b.kanton.rawValue) · \(ziel.klasse). Klasse · \(ziel.fach.titel) · \(ziel.titel)",
            "\(ziel.id) · \(b.id.teil.titel) · Versuch \(b.id.nummer)",
            fall.frage
        ]
        if b.versuch.kanton != b.kanton {
            teile.append("Begonnen in " + b.versuch.kanton.rawValue + ".")
        }
        if case .auswahl(let i) = b.eingabe, b.versuch.möglichkeiten.indices.contains(i) {
            teile.append("Auswahl · " + b.versuch.möglichkeiten[i])
        } else if case .schreibblattV1 = b.eingabe {
            teile.append("Schreibblatt · Das Vergleichsergebnis bleibt gespeichert. Ob Stift, Finger oder Tasten verwendet wurden, ist offen.")
        } else {
            teile.append("Tastatureingabe · Nur das Vergleichsergebnis wurde gespeichert.")
        }
        teile += [b.ergebnis, b.hilfetext, fall.auflösung]
        if let grund = b.versuch.vorübung {
            teile.append("Getrennte Vorübung · " + grund.kurs.frage)
            if let i = grund.wahl, grund.geprüft {
                teile.append("Bestätigte Wahl in der Vorübung · " + grund.möglichkeiten[i])
            }
            teile.append("Diese Hilfe ist keine weitere Zielantwort. Andere Hilfen bleiben unbekannt.")
        }
        if let pause = b.pause {
            teile.append("Gerätezeit seit der vorherigen Übungsantwort bis zum Öffnen · \(pause) Sekunden.")
        } else {
            teile.append("Kein zeitlicher Vergleich.")
        }
        if let zusatz = proben[b.id] { teile += ["", zusatz.bericht] }
        return teile.joined(separator: "\n")
    }
}
