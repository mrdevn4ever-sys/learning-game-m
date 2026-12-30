import Foundation

public struct Stationsjournal: Equatable, Sendable {
    public struct Kennung: Codable, Hashable, Sendable {
        public let code: String
        public let kanton: Reisekanton
        public let nummer: Int
        public init(_ code: String, _ kanton: Reisekanton, _ nummer: Int) {
            self.code = code
            self.kanton = kanton
            self.nummer = nummer
        }
    }

    public enum Schritt: Codable, Equatable, Sendable {
        case öffnen, hilfe(Int), zurFrage, zurück, auswahl, vorlesen, material
        // Die alten Ereignisse bleiben für gespeicherte Reisen unverändert.
        case zurFrageV2, auswahlV2(vertauscht: Bool)
        case zurFrageV3, zurFrageV4
        case selbstSchreibenV1, auswahlWiederZeigenV1
        case lesefassung, worthilfe
        case forschen(UUID)
        case planen(Bewegungsfolge.Schritt)
        case musik(Klangraster.Schritt)
        case werk(Werkspur.Zug)
        case aufdecken(Forscherstart), einschätzen(Forschervergleich)
        case anfragen(Stationsstimme.Ziel)
        case rückmeldung(Int, Stationsstimme.Status)
        case abgeben(Lernstation.Eingabe)
        case zweiteÖffnen, zweiteAngabe(Anwendung)
        case eigenwegV1(Abruf, Eigenzug)
    }

    public struct Blatt: Equatable, Identifiable, Sendable {
        public let id: Kennung
        public let station: Lernstation
        public let start: Int64
        /// Beim Öffnen aus dem Vorgänger abgeleitet. Kein weiteres Speicherfeld.
        fileprivate var frühererTermin: Int64?
        public fileprivate(set) var tipps = 0
        public fileprivate(set) var prüft = false
        public fileprivate(set) var auswahl = false
        public fileprivate(set) var ton = false
        public fileprivate(set) var lesefassung = false
        public fileprivate(set) var worthilfe = false
        public fileprivate(set) var forschungsID: UUID?
        public fileprivate(set) var plan: Bewegungsfolge?
        public fileprivate(set) var musik: Klangraster?
        public fileprivate(set) var werk: Werkspur?
        public fileprivate(set) var ersteIdee: Forscherstart?
        public fileprivate(set) var vergleich: Forschervergleich?
        public fileprivate(set) var hilfenBeimVergleich: Int?
        public fileprivate(set) var stimme = Stationsstimme()
        public fileprivate(set) var material = false
        fileprivate enum Fassung: Equatable, Sendable { case erste, zweite, dritte, vierte }
        fileprivate var fassung: Fassung?
        fileprivate var umgekehrt: Bool?
        public fileprivate(set) var nachAuswahl = false

        /// Eine Rückkehr schreibt nur die tatsächlich gezeigte Fassung.
        /// Damit bleibt ein begonnenes altes Heft für den bisherigen Leser lesbar.
        public var frageAufruf: Schritt {
            switch fassung {
            case .erste: .zurFrage
            case .zweite: .zurFrageV2
            case .dritte: .zurFrageV3
            case .vierte: .zurFrageV4
            case nil: station.anlauthilfe == nil ? .zurFrageV3 : .zurFrageV4
            }
        }

        public var fragestellung: String {
            switch fassung {
            case .vierte: station.kontrollfrage
            case .dritte: station.frageV3
            case .zweite: station.frageV2
            default: station.frage
            }
        }

        var fragtAktuell: Bool { fassung == .zweite || abDritterFassung }
        var abDritterFassung: Bool { fassung == .dritte || fassung == .vierte }

        private var vertauscht: Bool {
            umgekehrt ?? id.nummer.isMultiple(of: 2)
        }

        public var antworten: [String] {
            vertauscht ? Array(station.antworten.reversed()) : station.antworten
        }

        /// Der Identifikator folgt der Antwort, der Vorleseknopf ihrem Platz.
        public func antwortkennung(_ platz: Int) -> String {
            guard station.antworten.indices.contains(platz) else { return "station-wahl-unbekannt" }
            let index = vertauscht ? station.antworten.count - 1 - platz : platz
            return "station-wahl-" + String(index)
        }
        fileprivate func passt(_ eingabe: Lernstation.Eingabe) -> Bool? {
            switch eingabe {
            case .wahl(let index):
                guard auswahl, antworten.indices.contains(index) else { return nil }
                return antworten[index] == station.antworten[station.richtig]
            case .umschreibung:
                guard !auswahl, station.varianten?.isEmpty == false else { return nil }
                return true
            case .wort(let index):
                guard !station.zahlenfrage, !auswahl, station.antworten.indices.contains(index) else { return nil }
                return index == station.richtig
            case .zahl(let wert):
                guard station.zahlenfrage, !auswahl else { return nil }
                return wert == .passend
            }
        }
    }

    public struct Beleg: Equatable, Sendable, Identifiable {
        public let blatt: Blatt
        public let eingabe: Lernstation.Eingabe
        public fileprivate(set) var zweite: ZweiteAufgabe = .verdeckt
        public fileprivate(set) var vergleichszeit: Int64?
        public fileprivate(set) var ersterWeg: Eigenweg?
        public fileprivate(set) var erneuterWeg: Eigenweg?
        public let passt: Bool
        public let zeit: Int64
        var beibehaltenerTermin: Int64?
        public var id: Kennung { blatt.id }
        public var art: String {
            switch eingabe {
            case .wahl: "Gewählte Antwort"
            case .umschreibung: "Andere passende Formulierung"
            case .wort: blatt.station.bruchfrage ? "Eingegebener Bruchwert" : (blatt.station.hatKurzformen ? "Eingegebene Antwort" : "Eingegebener Wortlaut")
            case .zahl: "Eingegebener Zahlenwert"
            }
        }
        public var ergebnis: String {
            switch eingabe {
            case .wahl: passt ? "Deine Wahl passt." : "Vergleiche die beiden Antworten."
            case .umschreibung: "Auch deine Formulierung passt."
            case .wort: passt ? "Deine Eingabe passt." : "Schau dir den Unterschied an."
            case .zahl: passt ? "Deine Zahl passt." : "Deine Zahl hat einen anderen Wert."
            }
        }
        var grund: String {
            switch blatt.fassung {
            case .dritte, .vierte: blatt.station.antwortgrund
            case .zweite: blatt.station.antwortgrundV2
            default: blatt.station.warum
            }
        }

        var vergleichstipp: String? {
            guard !passt else { return nil }
            if blatt.fragtAktuell {
                return "Zeige in der Frage, woran du die passende Antwort erkennst."
            }
            if eingabe == .zahl(.anderer) {
                return "Lies noch einmal, welche Zahl gesucht ist. Prüfe auch die Eingabe und die Einheit."
            }
            return "Erkläre, was an der anderen Antwort nicht zur Frage passt. Vergleiche mit dem Beispiel."
        }

        public var erklärung: String { erklärungMit { $0 } }

        public var erklärungZumHören: String { erklärungMit { blatt.mitSchreibweise($0) } }

        public var andererVorschlagZumHören: String? {
            andererVorschlag.map { blatt.mitSchreibweise($0) }
        }

        private func erklärungMit(_ text: (String) -> String) -> String {
            let s = blatt.station
            var zeilen = [String]()
            if case .wahl(let i) = eingabe { zeilen.append("Gewählt wurde «\(text(blatt.antworten[i]))».") }
            zeilen.append("Hier passt «\(text(s.antworten[s.richtig]))». " + grund)
            if let weitere = s.varianten, !weitere.isEmpty {
                zeilen.append("Auch möglich · " + weitere.joined(separator: " · "))
            }
            if blatt.nachAuswahl { zeilen.append("Die Antwortmöglichkeiten waren schon sichtbar.") }
            if let vergleichstipp { zeilen.append(vergleichstipp) }
            return zeilen.joined(separator: " ")
        }
        public var hilfen: String {
            var teile = ["Geöffnete Hilfen zum Auftrag · \(blatt.tipps) von 3."]
            if blatt.nachAuswahl {
                teile.append(blatt.auswahl ? "Nach dem Wechsel zum Eingabefeld wieder zur Auswahl gewechselt." :
                    "Eigene Eingabe nach geöffneter Auswahl.")
            }
            if blatt.material { teile.append("Werkzeug geöffnet.") }
            if blatt.ton { teile.append("Vorlesen angefordert.") }
            if blatt.worthilfe { teile.append("Wortkarte im Auftrag geöffnet.") }
            if let plan = blatt.plan { teile.append(plan.bericht) }
            if let musik = blatt.musik { teile.append(musik.bericht) }
            if let werk = blatt.werk { teile.append(werk.bericht) }
            if blatt.station.forschen {
                teile.append(blatt.ersteIdee?.bericht ?? "Keine erste Idee vermerkt.")
                if let v = blatt.vergleich, let anzahl = blatt.hilfenBeimVergleich {
                    teile.append("Eigene Einschätzung · " + v.titel + ". Zuvor geöffnete Hilfen · " + String(anzahl) + ".")
                } else { teile.append("Keine eigene Einschätzung gewählt.") }
                teile.append("Die App prüft weder den Inhalt der Notizen noch eine eigene Beobachtung.")
            }
            if blatt.station.fach != .mathematik {
                if blatt.station.hörtext {
                    teile.append(blatt.lesefassung ? "Lesefassung des Hörtexts geöffnet." : "Lesefassung im Blatt nicht geöffnet.")
                }
                teile.append(blatt.stimme.bericht(antworten: blatt.antworten))
                teile.append("Ob das Kind selbst gelesen, zugehört, gesprochen oder geschrieben hat, bleibt offen.")
            }
            teile.append("Weitere Hilfen sind unbekannt.")
            return teile.joined(separator: " ")
        }
        public var bericht: String {
            let s = blatt.station
            let zeilen = ["\(id.kanton.rawValue) · \(s.klasse). Klasse · \(s.code) · \(s.titel) · Versuch \(id.nummer)",
                          blatt.fragestellung, art + (passt ? " passt." : " weicht ab."), erklärung, hilfen, s.grenze, zweite.beschreibung]
            return (zeilen + [ersterWeg, erneuterWeg].compactMap { $0?.bericht }).joined(separator: "\n")
        }
    }

    private struct Schlüssel: Hashable, Sendable {
        let kanton: Reisekanton
        let code: String
        init(_ k: Reisekanton, _ c: String) { kanton = k; code = c }
    }
    private var offen = [Schlüssel: Blatt]()
    private var letzte = [Schlüssel: Int]()
    // Wie bei «Weiterlernen» zählt nur die Reihenfolge angenommener Schritte.
    // Beim Laden entsteht dieser Index erneut aus den Stationsereignissen.
    private var stationsschritte = 0
    private var letzterSchritt = [Schlüssel: Int]()
    public private(set) var belege = [Beleg]()
    private var letzteZeit: Int64 = 0
    private var veraltetBis = 0

    public func blatt(_ k: Reisekanton, _ code: String) -> Blatt? { offen[Schlüssel(k, code)] }
    public func letzter(_ k: Reisekanton, _ code: String) -> Beleg? {
        letzte[Schlüssel(k, code)].map { belege[$0] }
    }
    public func nächste(_ k: Reisekanton, _ code: String) -> Kennung {
        Kennung(code, k, (letzter(k, code)?.id.nummer ?? 0) + 1)
    }

    mutating func gerätezeit(_ zeit: Int64) {
        if zeit < letzteZeit { veraltetBis = belege.count }
        letzteZeit = zeit
    }

    mutating func anwenden(_ id: Kennung, _ schritt: Schritt, kanton: Reisekanton, klasse: Int, zeit: Int64) -> Bool {
        guard id.kanton == kanton, id.code.utf8.count <= 64, let s = Lernstation.finden(id.code),
              s.klasse == klasse, s.passt(in: kanton), kanton.fächer(stufe: klasse).contains(s.fach) else { return false }
        let key = Schlüssel(kanton, id.code)
        guard ausführen(id, schritt, station: s, schlüssel: key, zeit: zeit) else { return false }
        stationsschritte += 1
        letzterSchritt[key] = stationsschritte
        return true
    }

    private mutating func ausführen(_ id: Kennung, _ schritt: Schritt, station s: Lernstation,
                                    schlüssel key: Schlüssel, zeit: Int64) -> Bool {
        let kanton = id.kanton
        switch schritt {
        case .eigenwegV1(let abruf, let zug):
            guard istAktuell(id), let i = letzte[key] else { return false }
            let alt = belege[i]
            if zug == .beginnen {
                switch abruf {
                case .zuerst:
                    guard alt.eigenerWeg == nil, alt.zweite == .verdeckt else { return false }
                    belege[i].ersterWeg = Eigenweg(abruf: abruf)
                case .nachPause:
                    guard abrufBereit(id, jetzt: zeit) else { return false }
                    belege[i].erneuterWeg = Eigenweg(abruf: abruf)
                }
                return true
            }
            guard var weg = alt.eigenerWeg, weg.abruf == abruf, weg.anwenden(zug) else { return false }
            if abruf == .zuerst {
                belege[i].ersterWeg = weg
                belege[i].zweite = weg.vergleich
                if zug == .vergleichen { belege[i].vergleichszeit = zeit }
            } else {
                belege[i].erneuterWeg = weg
            }
            return true
        case .zweiteÖffnen:
            guard istAktuell(id), let i = letzte[key], belege[i].eigenerWeg == nil,
                  belege[i].zweite == .verdeckt else { return false }
            belege[i].vergleichszeit = zeit
            belege[i].zweite = .verglichen
            return true
        case .zweiteAngabe(let wert):
            guard istAktuell(id), let i = letzte[key], belege[i].eigenerWeg == nil,
                  belege[i].zweite == .verglichen else { return false }
            belege[i].zweite = .eigeneAngabe(wert)
            return true
        default: break
        }
        guard id == nächste(kanton, id.code) else { return false }
        if case .forschen(let token) = schritt {
            guard s.forschen, offen[key] == nil else { return false }
            var neu = Blatt(id: id, station: s, start: zeit)
            neu.frühererTermin = termin(kanton, id.code, jetzt: zeit)
            neu.forschungsID = token
            offen[key] = neu
            return true
        }
        if schritt == .öffnen {
            guard !s.forschen, offen[key] == nil else { return false }
            var neu = Blatt(id: id, station: s, start: zeit)
            neu.frühererTermin = termin(kanton, id.code, jetzt: zeit)
            if s.werkstation {
                guard let werk = Werkspur(s) else { return false }
                neu.werk = werk
            }
            if s.musikstation {
                guard let motiv = s.motiv, let musik = Klangraster(motiv: motiv, versuch: id.nummer, code: s.code) else { return false }
                neu.musik = musik
            }
            if s.sportplanung {
                guard let plan = Bewegungsfolge(s, versuch: id.nummer) else { return false }
                neu.plan = plan
            }
            offen[key] = neu
            return true
        }
        guard var b = offen[key], b.id == id else { return false }
        switch schritt {
        case .werk(let zug) where s.werkstation && !b.prüft:
            guard var werk = b.werk, werk.anwenden(zug, hilfen: b.tipps) else { return false }
            b.werk = werk
        case .musik(let aktion) where s.musikstation && !b.prüft:
            guard var musik = b.musik, musik.anwenden(aktion, hilfen: b.tipps) else { return false }
            b.musik = musik
        case .planen(let aktion) where s.sportplanung && !b.prüft:
            guard var plan = b.plan, plan.anwenden(aktion, hilfen: b.tipps) else { return false }
            b.plan = plan
        case .aufdecken(let wert) where s.forschen && !b.prüft && b.ersteIdee == nil:
            b.ersteIdee = wert
        case .einschätzen(let wert) where s.forschen && !b.prüft && b.ersteIdee != nil && b.vergleich == nil:
            guard b.ersteIdee != .ausgelassen || wert == .offen else { return false }
            b.vergleich = wert
            b.hilfenBeimVergleich = b.tipps
        case .hilfe(let stufe) where !b.prüft && (!s.forschen || b.ersteIdee != nil) && (1...3).contains(stufe) && stufe == b.tipps + 1:
            b.tipps = stufe
        case .zurFrage, .zurFrageV2, .zurFrageV3, .zurFrageV4:
            guard schritt != .zurFrageV4 || b.frageAufruf == .zurFrageV4 else { return false }
            guard !b.prüft, !s.forschen || b.ersteIdee != nil,
                  !s.sportplanung || b.plan?.fertig == true,
                  !s.musikstation || b.musik?.fertig == true,
                  !s.werkstation || b.werk?.fertig == true else { return false }
            // Auch nach «Zurück zum Auftrag» bleibt die erste Fassung bestehen.
            if b.fassung == nil {
                switch schritt {
                case .zurFrageV4: b.fassung = .vierte
                case .zurFrageV3: b.fassung = .dritte
                case .zurFrageV2: b.fassung = .zweite
                default: b.fassung = .erste
                }
            }
            b.prüft = true
        case .zurück where b.prüft: b.prüft = false
        case .selbstSchreibenV1 where b.prüft && b.auswahl:
            b.nachAuswahl = true
            b.auswahl = false
        case .auswahlWiederZeigenV1 where b.prüft && b.nachAuswahl && !b.auswahl:
            b.auswahl = true
        case .auswahl where b.prüft && !b.auswahl && !b.nachAuswahl: b.auswahl = true
        case .auswahlV2(let umkehren) where b.prüft && !b.auswahl && !b.nachAuswahl:
            b.umgekehrt = umkehren
            b.auswahl = true
        case .vorlesen where s.fach == .mathematik && !b.ton: b.ton = true
        case .material where s.fach == .mathematik && !b.material: b.material = true
        case .worthilfe where s.fremdsprache && !b.prüft && !b.worthilfe: b.worthilfe = true
        case .lesefassung where s.hörtext && !b.lesefassung && !b.prüft: b.lesefassung = true
        case .anfragen(let ziel):
            guard b.vorlesetext(ziel) != nil else { return false }
            b.stimme.beginnen(ziel)
        case .rückmeldung(let nr, let status):
            guard s.fach != .mathematik, b.stimme.melden(nr, status) else { return false }
        case .abgeben(let e):
            guard b.prüft, let passt = b.passt(e) else { return false }
            var beleg = Beleg(blatt: b, eingabe: e, passt: passt, zeit: zeit)
            // Eine schon vor der Frist begonnene Aufgabe gilt als freies Üben.
            // Eine Uhrkorrektur während der Arbeit löst die alte Verknüpfung.
            if let ab = b.frühererTermin, b.start < ab,
               zeitGültig(kanton, id.code, jetzt: zeit) {
                beleg.beibehaltenerTermin = ab
            }
            letzte[key] = belege.count
            belege.append(beleg)
            offen.removeValue(forKey: key)
            return true
        default: return false
        }
        // Beim Wechsel bleibt ein noch nicht bestätigter Start ungeklärt.
        switch schritt {
        case .anfragen, .rückmeldung: break
        default: b.stimme.abbrechen()
        }
        offen[key] = b
        return true
    }

    public enum Stand: Equatable, Sendable {
        case neu, offen, nochmals, zeitUnklar, warten(Int64), fällig
        public var titel: String {
            switch self {
            case .neu: "Entdecken"
            case .offen: "Fortsetzen"
            case .nochmals: "Noch einmal anschauen"
            case .zeitUnklar: "Zeitpunkt offen"
            case .warten: "Schon ausprobiert"
            case .fällig: "Wiederholen"
            }
        }
        fileprivate var rang: Int {
            switch self {
            case .offen: 0
            case .fällig: 1
            case .neu: 2
            case .nochmals: 3
            case .zeitUnklar: 4
            case .warten: 5
            }
        }
    }

    func zeitGültig(_ k: Reisekanton, _ code: String, jetzt: Int64) -> Bool {
        guard let i = letzte[Schlüssel(k, code)] else { return false }
        return (1...253_402_300_799).contains(jetzt) &&
            i >= veraltetBis && belege[i].zeit > 0 && jetzt >= letzteZeit
    }

    public func stand(_ k: Reisekanton, _ code: String, jetzt: Int64) -> Stand {
        if blatt(k, code) != nil { return .offen }
        guard let b = letzter(k, code) else { return .neu }
        if b.eigenerWeg?.fertig == false { return .offen }
        guard let ab = termin(k, code, jetzt: jetzt) else { return .zeitUnklar }
        if jetzt >= ab { return .fällig }
        return b.frühWiederholen ? .nochmals : .warten(ab)
    }

    public func werkarchiv(_ kanton: Reisekanton, klasse: Int, fach: Reisefach) -> [Beleg] {
        belege.reversed().filter { beleg in
            guard beleg.id.kanton == kanton, beleg.blatt.station.klasse == klasse, beleg.blatt.station.fach == fach,
                  let werk = beleg.blatt.werk else { return false }
            return !werk.schritte.isEmpty || werk.bild?.begonnen == true || werk.falten?.reihe.isEmpty == false
        }
    }

    /// Auch nach einem neuen Versuch auffindbar, nur im selben Reiseheft.
    public func klangarchiv(_ kanton: Reisekanton, klasse: Int) -> [Beleg] {
        belege.reversed().filter {
            $0.id.kanton == kanton && $0.blatt.station.klasse == klasse && $0.blatt.musik?.variante != nil
        }
    }

    /// Der Vergleich kann noch offen sein, obwohl der Kontrolltermin schon
    /// erreicht ist. Das Angebot zum Fortsetzen verschiebt keine Wiederholung.
    public func fortsetzungsziel(_ k: Reisekanton, _ code: String) -> Kennung? {
        if let b = blatt(k, code) { return b.id }
        guard let b = letzter(k, code), b.fortsetzungZweitauftrag != nil else { return nil }
        return b.id
    }

    public func vorschlag(_ auswahl: [Lernstation], _ k: Reisekanton, jetzt: Int64) -> Lernstation? {
        auswahl.min {
            let links: Stand = fortsetzungsziel(k, $0.code) == nil ? stand(k, $0.code, jetzt: jetzt) : .offen
            let rechts: Stand = fortsetzungsziel(k, $1.code) == nil ? stand(k, $1.code, jetzt: jetzt) : .offen
            if links.rang != rechts.rang { return links.rang < rechts.rang }
            switch links {
            case .offen:
                let a = letzterSchritt[Schlüssel(k, $0.code)] ?? 0
                let b = letzterSchritt[Schlüssel(k, $1.code)] ?? 0
                return a != b ? a > b : $0.code < $1.code
            case .fällig:
                let a = termin(k, $0.code, jetzt: jetzt) ?? Int64.max
                let b = termin(k, $1.code, jetzt: jetzt) ?? Int64.max
                return (a, $0.code) < (b, $1.code)
            case .neu:
                // Beim ersten Entdecken bleibt die Reihenfolge des Angebots erhalten.
                return false
            case .nochmals, .zeitUnklar, .warten:
                return (letzter(k, $0.code)?.zeit ?? 0, $0.code) < (letzter(k, $1.code)?.zeit ?? 0, $1.code)
            }
        }
    }

    /// Zweite Aufgabe zum selben Aufbau, falls in der Klasse vorhanden.
    /// Keine automatische Zuschreibung einer Fehlerursache.
    public func nachbar(_ beleg: Beleg) -> Lernstation? {
        let s = beleg.blatt.station
        let ähnlich = Lernstation.angebot(beleg.id.kanton, s.klasse, fach: s.fach).filter {
            $0.strang == s.strang && $0.code != s.code
        }
        let richtung = ähnlich.filter { beleg.passt ? $0.code > s.code : $0.code < s.code }
        let gruppe = richtung.isEmpty ? ähnlich : richtung
        let geordnet = gruppe.sorted { beleg.passt ? $0.code < $1.code : $0.code > $1.code }
        return geordnet.first { letzter(beleg.id.kanton, $0.code) == nil } ?? geordnet.first
    }
}
