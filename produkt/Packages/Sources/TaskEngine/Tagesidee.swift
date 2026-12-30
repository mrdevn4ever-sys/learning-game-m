import Foundation

/// Der Rückblick und die Themenwahl beziehen sich auf dieselbe Einschätzung.
/// Ein ohne Angabe abgelegtes Blatt lässt eine frühere Einschätzung bestehen.
public struct Tagesfrist: Sendable, Equatable {
    public let ab: Int64?
    public let zeitOffen: Bool
    public let fällig: Bool
    public var nächsterWechsel: Int64? { fällig ? nil : ab }

    public init(_ heft: Tagesheft, ort: Reisekanton, ziel: String, jetzt: Int64) {
        let blatt = heft.letzterEintrag(ort, ziel: ziel)
        let termin = blatt.flatMap { heft.termin($0, jetzt: jetzt) }
        ab = termin
        zeitOffen = blatt != nil && termin == nil
        fällig = termin.map { $0 <= jetzt } ?? false
    }
}

public struct Tagesidee: Sendable, Identifiable, Equatable {
    public enum Anlass: Sendable, Equatable {
        case start, kurz, modul, station, übung, eigeneAngabe, abgelegt
    }
    public let weg: Tagesweg
    public let art: Tagesweg.Art
    public let anlass: Anlass
    public let grund: String
    /// Aus der bestätigten Wahl abgeleitet. Das Aufklappen ist kein neuer Versuch.
    public struct Modulblick: Sendable, Hashable {
        public let frage: String
        public let wahl: String
        public let schritt: String
        fileprivate let folge: Int
    }
    public let modulblick: Modulblick?
    public struct Wiederaufnahme: Sendable, Equatable {
        public let teil: Zielweg.Teil
        public let belegtIn: Reisekanton?
        public let eigeneFormfrist: Bool
        /// Die Frist kann von einem früheren Versuch stammen. Eine erste
        /// Abgabe und ein späterer Selbstvergleich haben verschiedene Zeiten.
        public var hinweisZurFormfrist: String? {
            guard eigeneFormfrist, ab != nil else { return nil }
            return "Du hast vor einer Antwort um eine Eingabeübung gebeten. Einen Tag nach dem Ende dieses Versuchs ist die andere Aufgabe dran. Die Kurzaufgabe hat einen eigenen Termin."
        }
        public let ab: Int64?
        public let fällig: Bool
        public let grund: String
    }
    public let wiederaufnahme: Wiederaufnahme?
    public let frist: Tagesfrist
    public var tagesfrist: Int64? { frist.ab }
    public var tagesfristOffen: Bool { frist.zeitOffen }
    public var tageszielFällig: Bool { frist.fällig }
    public var fällig: Bool { tageszielFällig || wiederaufnahme?.fällig == true }
    public var ab: Int64? { [tagesfrist, wiederaufnahme?.ab].compactMap { $0 }.min() }
    public var zeitOffen: Bool {
        tagesfristOffen || (wiederaufnahme != nil && wiederaufnahme?.ab == nil)
    }
    public var id: String { weg.id }
    fileprivate let folge: Int
    fileprivate var rang: Int {
        if fällig { return 0 }
        switch anlass {
        case .kurz, .modul, .station, .übung: return art == .einstieg ? 1 : 2
        case .start: return 3
        case .eigeneAngabe: return 4
        case .abgelegt: return 5
        }
    }
}

/// Auswahl aus dem aktuellen Profil. Die Vorschläge und der Filter
/// verwenden denselben Zeitpunkt. Die Rangfolge bleibt beim Filtern erhalten.
public struct Tagesauswahl: Sendable, Equatable {
    public let passend: [Tagesidee]
    public let freiesÜbenMöglich: Bool
    public let gewählt: Tagesidee?
    public let hinweis: String?
    public let ausserhalb: Int
    public let nächste: Int64?
    /// Auch ausserhalb des gewählten Fachs kann sich der Zähler ändern.
    public let nächsterWechsel: Int64?

    public init(_ alle: [Tagesidee], fach: Reisefach?, wiederholen: Bool, auswahl: String?, jetzt: Int64) {
        let imFach = alle.filter { fach == nil || $0.weg.frage.fach == fach }
        let treffer = wiederholen ? imFach.filter { $0.fällig } : imFach
        passend = treffer
        freiesÜbenMöglich = !imFach.isEmpty
        gewählt = treffer.first { $0.id == auswahl } ?? treffer.first

        // Ein Thema kann zwei fällige Termine haben. Es zählt nur einmal.
        ausserhalb = alle.filter { fach != nil && $0.weg.frage.fach != fach && $0.fällig }.count
        // Das frühere Ereignis kann schon fällig sein, während das zweite
        // erst bevorsteht. Daher beide Fristen vor der Minimumsuche prüfen.
        func nächsterTermin(_ ideen: [Tagesidee]) -> Int64? {
            ideen.flatMap { [$0.tagesfrist, $0.wiederaufnahme?.ab] }
                .compactMap { $0 }.filter { $0 > jetzt }.min()
        }
        nächste = nächsterTermin(imFach)
        nächsterWechsel = jetzt > 0 ? nächsterTermin(alle) : nil

        if !treffer.isEmpty {
            hinweis = nil
        } else if alle.isEmpty {
            hinweis = "Die Tagesziele konnten nicht geladen werden. Die übrigen Bereiche bleiben verfügbar."
        } else if imFach.isEmpty {
            hinweis = "Für dieses Fach gibt es hier noch kein Tagesziel. Wähle ein anderes Fach."
        } else {
            let offen = imFach.contains { $0.zeitOffen }
            hinweis = "Für diese Auswahl gibt es gerade keine fälligen Wiederholungen. " +
                (offen ? "Bei mindestens einer Aufgabe ist die Zeit unklar. " : "") + "Du kannst auch frei üben."
        }
    }
}

public extension Lernreise {
    /// Die Reihenfolge der bestätigten Schritte bleibt auch bei verstellter
    /// Uhr eindeutig. Erklärungen beziehen sich auf den genannten Versuch.
    func tagesideen(_ wege: [Tagesweg], jetzt: Int64) -> [Tagesidee] {
        typealias Beobachtung = (Tagesidee.Anlass, Tagesweg.Art, String, Int)
        var infos = [String: Beobachtung]()
        var modulwahlen = [String: Antwort]()
        // Die freiwillige Einschätzung entscheidet über den Termin. Sie
        // liefert keine neue Antwort auf eine frühere Kontrollfrage.
        var angaben = [String: (wert: Tagesheft.Angabe, folge: Int)]()
        var nachCode = [String: [String]]()
        var wahl = verlauf.makeIterator()
        var gesehen = Set<String>()
        let hier = wege.filter {
            $0.ort == kanton && $0.frage.klasse == stufe && gesehen.insert($0.id).inserted
        }
        for w in hier { nachCode[w.station.code, default: []].append(w.id) }
        // Eine neu geöffnete Wiederholung hat noch keinen eigenen Befund.
        // Wie bei stationen.letzter zählt bis dahin der vorige Versuch.
        var kurzbelege = [String: Freiheft.Blatt]()
        var abschlüsse = [String: Freiheft.Blatt]()
        for b in freiheft.blätter where b.id.ort == kanton && gesehen.contains(b.id.ziel) &&
            (!b.abgaben.isEmpty || b.selbstVerglichen) {
            kurzbelege[b.id.ziel] = b
            if b.fertig { abschlüsse[b.id.ziel] = b }
        }
        var beginn = [String: [Zielweg.Teil: Int64]]()
        for b in zieljournal.belege where b.kanton == kanton && gesehen.contains(b.id.ziel) {
            // Alte Hefte konnten einen andernorts begonnenen Versuch hier
            // abgeben. Er bleibt im Rückblick, verdrängt aber keinen
            // beidseitig passenden Versuch bei der Fristberechnung.
            if b.versuch.kanton == kanton, zieljournal.imAktuellenAbschnitt(b),
               b.versuch.start > 0, b.versuch.start <= b.zeit, b.zeit <= jetzt {
                beginn[b.id.ziel, default: [:]][b.id.teil] = b.versuch.start
            }
        }
        for (nr, schritt) in schritte.enumerated() {
            switch schritt.aktion {
            case .prüfen:
                guard let a = wahl.next(), a.kanton == kanton,
                      let m = Modulfrage.finden(a.karte.id), gesehen.contains(m.abschnitt) else { continue }
                modulwahlen[m.abschnitt] = a
                var text = a.passt ? "Deine Wahl im Modultest passte." : "Im Modultest wich deine Wahl ab."
                if a.mitTipp { text += " Du hattest den Tipp geöffnet." }
                if a.tonAngefordert { text += " Du hast Vorlesen angefragt." }
                if !a.passt {
                    text += " Schau dir die Idee an einem kleineren Beispiel an."
                } else if a.mitTipp {
                    text += " Probiere den ersten Schritt in einer anderen Aufgabe selbst."
                } else {
                    text += " Jetzt kannst du selbst einen Weg finden und erklären."
                }
                infos[m.abschnitt] = (.modul, a.passt && !a.mitTipp ? .knacknuss : .einstieg, text, nr)
            case .zielwegV1(let id, let aktion), .zielwegV2(let id, let aktion):
                switch aktion {
                case .abgeben, .probeV1(.einschätzen), .probeV1(.antwort):
                    // Eine Rückfrage zu «Schritt für Schritt» lässt sich auch
                    // nach der Anwendung beantworten. Es zählt die bestätigte
                    // Rückmeldung zum jeweiligen Teil im aktuellen Kanton.
                    guard gesehen.contains(id.ziel),
                          let b = zieljournal.beobachtung(id, kanton: kanton) else { continue }
                    let rat = Tagesidee.rat(b, zieljournal.probe(id))
                    infos[id.ziel] = (.übung, rat.art, rat.grund, nr)
                default: continue
                }
            case .freiversuchV1(let id, let s):
                guard let b = kurzbelege[id.ziel], b.id == id else { continue }
                switch s {
                case .abgeben, .vergleichen, .einschätzen, .rückfrageV1(.angeben), .rückfrageV1(.bestätigen):
                    if b.üben {
                        let grund: String
                        let aktuell = b.fertig ? "" : "Die Korrektur ist noch offen. "
                        if b.selbstVerglichen { grund = "Die Lösung der Kurzaufgabe war offen. Ob du selbst verglichen hast, bleibt offen." }
                        else if b.eindruck == .unsicher { grund = "Du möchtest die Kurzaufgabe noch einmal üben." }
                        else if b.klärung.blätter.contains(where: { $0.art == .auftrag && $0.passt == false }) {
                            grund = "In der Kurzaufgabe wich deine Wahl zum Auftrag ab. Sag zuerst, was du suchst."
                        } else if b.klärung.blätter.contains(where: { $0.art == .grundlage && $0.passt == false }) {
                            grund = "Beim kleinen Schritt der Kurzaufgabe wich deine Wahl ab. Zeige diesen Schritt noch einmal."
                        } else if b.klärung.angabe == .eingabe {
                            infos[id.ziel] = (.kurz, .einstieg, aktuell + Tagesidee.eingaberat, nr)
                            continue
                        } else if b.klärung.angabe == .auftrag {
                            grund = "Du hast angegeben, dass du die Frage anders verstanden hast. Sag zuerst, was gesucht ist."
                        } else if b.klärung.angabe == .schritt {
                            grund = "Du möchtest einen Schritt üben. Zeige diesen Schritt in einem Beispiel."
                        } else if b.klärung.angabe == .offen {
                            grund = "Du hast angegeben, dass du noch unsicher bist."
                        } else if b.abgaben.first?.befund.passt == false { grund = "In der Kurzaufgabe wich dein erster Eintrag mit Wertung ab." }
                        else if b.formhilfe { grund = "Die Antwort passte. Du hattest die Übung zur Antwortform angefragt." }
                        else if b.formhinweis { grund = "Die Antwort passte. Du hattest einen Hinweis zur Antwortform angefragt." }
                        else if b.hilfen == 0 && b.vorlesen { grund = "Die Antwort passte. Du hattest Vorlesen angefragt." }
                        else { grund = "Bei der Kurzaufgabe war ein Tipp oder Beispiel offen." }
                        infos[id.ziel] = (.kurz, .einstieg, aktuell + grund + " Probiere die Idee in kleinen Schritten.", nr)
                    } else {
                        infos[id.ziel] = (.kurz, .knacknuss, "Deine erste gewertete Antwort in der Kurzaufgabe passte. Versuche eine andere Anwendung.", nr)
                    }
                default: continue
                }
            case .mathepaarV1(let id, .abschliessen):
                guard id.kanton == kanton, let bezug = Mathevertiefung.finden(id.code)?.anschluss,
                      nachCode[id.code]?.contains(bezug.ziel) == true,
                      let b = mathejournal.letzter(kanton, id.code)?.blatt, b.id == id,
                      let erste = b.erste.blick, let zweite = b.zweite?.blick else { continue }
                let sicher = erste == .passend && zweite == .passend
                let frei = b.erste.hilfen == 0 && b.zweite?.hilfen == 0
                let weiter = sicher && frei
                let text: String
                if !sicher {
                    text = "Bei «Mathe vertiefen» warst du nach eigener Angabe noch unsicher. "
                        + (zweite == .passend ? erste : zweite).impuls
                } else if !frei {
                    text = "Bei «Mathe vertiefen» passten für dich beide Wege. Du hast eine Hilfe geöffnet. Versuche ein kleines Beispiel ohne Tipp."
                } else {
                    text = "Bei «Mathe vertiefen» passten für dich beide Wege ohne geöffnete Hilfen. Probiere eine Knacknuss."
                }
                // Eine Selbstauskunft überschreibt keinen fachlichen Befund.
                if let alt = infos[bezug.ziel], alt.0 != .eigeneAngabe && alt.0 != .abgelegt { continue }
                infos[bezug.ziel] = (.eigeneAngabe, weiter ? .knacknuss : .einstieg, text + " " + bezug.grund, nr)
            case .stationV1(let id, let s):
                guard id.kanton == kanton, let ziele = nachCode[id.code],
                      let b = stationen.letzter(kanton, id.code), b.id == id,
                      let rat = Tagesidee.rat(b, s) else { continue }
                for ziel in ziele { infos[ziel] = (.station, rat.art, rat.grund, nr) }
            case .tageszielV1(let id, let s):
                guard id.ort == kanton, gesehen.contains(id.ziel) else { continue }
                switch s {
                case .einschätzen(let wert):
                    angaben[id.ziel] = (wert, nr)
                case .ablegen:
                    // «Beenden» ohne Einschätzung ist keine Entscheidung
                    // über die Schwierigkeit der nächsten Aufgabe.
                    if infos[id.ziel] == nil || infos[id.ziel]?.0 == .abgelegt {
                        infos[id.ziel] = (.abgelegt, .einstieg, "Du hast das Tagesziel ohne Einschätzung beendet. Du kannst es noch einmal versuchen.", nr)
                    }
                default: continue
                }
            default: continue
            }
        }
        let ergebnis = hier.map { w -> Tagesidee in
            var info = infos[w.id] ?? (.start, .einstieg, "Hier kannst du mit einer kurzen Aufgabe anfangen.", 0)
            if let angabe = angaben[w.id],
               info.0 == .start || info.0 == .abgelegt || angabe.folge > info.3 {
                let weiter = angabe.wert == .erklärt
                let grund: String
                switch angabe.wert {
                case .erklärt: grund = "Beim Tagesziel hast du angegeben, dass du deinen Weg erklären konntest."
                case .üben: grund = "Beim Tagesziel hast du angegeben, dass du weiter üben möchtest."
                case .unsicher: grund = "Beim Tagesziel hast du angegeben, dass du noch unsicher bist."
                }
                switch info.0 {
                case .kurz, .modul, .übung, .station:
                    // Ein passendes eigenes Urteil kann einen kleinen
                    // Schritt nicht ersetzen. Ein Übungswunsch zählt sofort.
                    if info.1 == .einstieg {
                        info.2 = grund + " " + info.2
                    } else if !weiter {
                        info = (.eigeneAngabe, .einstieg, grund + " Versuche zuerst ein kleines Beispiel.", angabe.folge)
                    }
                case .start, .abgelegt, .eigeneAngabe:
                    let rat = weiter ? " Du kannst die Knacknuss ausprobieren." : " Versuche zuerst ein kleines Beispiel."
                    info = (.eigeneAngabe, weiter ? .knacknuss : .einstieg, grund + rat, angabe.folge)
                }
            }
            let frist = Tagesfrist(tagesheft, ort: kanton, ziel: w.id, jetzt: jetzt)
            let kurz = abschlüsse[w.id].flatMap {
                nachKurzaufgabe($0, beginn: beginn[w.id] ?? [:], jetzt: jetzt)
            }
            // Keine frühere Karte neben einer laufenden oder pausierten Prüfung
            // im selben Fach zeigen. Der Prüfschritt validiert auch die gemischte Wahl.
            var blick: Tagesidee.Modulblick?
            if info.0 == .modul, let a = modulwahlen[w.id], !a.passt,
               runde?.istModultest != true, modulpause(a.karte.fach) == nil,
               let m = Modulfrage.finden(a.karte.id), let schritt = m.prüfschritt(für: a) {
                blick = .init(frage: a.karte.frage, wahl: a.karte.antworten[a.wahl],
                              schritt: schritt, folge: info.3)
            }
            return Tagesidee(weg: w, art: info.1, anlass: info.0, grund: info.2, modulblick: blick,
                             wiederaufnahme: kurz, frist: frist, folge: info.3)
        }
        return ergebnis.sorted { a, b in
            if a.rang != b.rang { return a.rang < b.rang }
            if a.fällig && a.ab != b.ab { return (a.ab ?? 0) < (b.ab ?? 0) }
            return a.folge < b.folge
        }
    }

    /// Ein Vergleich im Tagesheft ist keine neue Abgabe. Für die andere
    /// Aufgabe zählt erst ein nach der Pause begonnener, bestätigter Versuch
    /// im selben Kanton. Auch eine abweichende Antwort ist ein Versuch.
    private func nachKurzaufgabe(_ b: Freiheft.Blatt, beginn: [Zielweg.Teil: Int64],
                                 jetzt: Int64) -> Tagesidee.Wiederaufnahme? {
        guard let weg = Zielweg.finden(b.id.ziel) else { return nil }
        let teile = weg.anwendungen(nach: b.frage, zuerst: b.id.nummer.isMultiple(of: 2) ? .wiederholen : .anwenden)
        guard let erster = teile.first else { return nil }
        let ab = freiheft.anwendungAb(b, jetzt: jetzt)
        let eigeneFormfrist = ab != nil && ab != freiheft.nächsterTag(b, jetzt: jetzt)
        // Der andere passende Teil zählt auch dann noch, wenn ein im
        // zweiten Kanton offener Versuch inzwischen abgeschlossen wurde.
        if let ab, teile.contains(where: { (beginn[$0] ?? 0) >= ab }) { return nil }
        let offen = zieljournal.spur(b.id.ziel).offen
        // Ein nach dem Termin angefangener eigener Versuch geht vor.
        // Vor der Frist begonnene Blätter und alte Rückfragen bleiben über
        // «Hier weitermachen» offen, zählen aber nicht als neuer Versuch.
        let hier = teile.filter { (offen[$0]?.kanton ?? kanton) == kanton }
        let fällig = ab.map { $0 <= jetzt } ?? false
        let neu = hier.first { teil in
            guard let ab, fällig, let v = offen[teil] else { return false }
            return v.start >= ab && zieljournal.offeneFrage(b.id.ziel, teil, kanton: kanton) == nil
        }
        let verfügbar = hier.first { teil in
            offen[teil] == nil && zieljournal.offeneFrage(b.id.ziel, teil, kanton: kanton) == nil
        }
        let frei = fällig ? (neu ?? verfügbar ?? hier.first) : hier.first
        let teil = frei ?? erster
        let belegtIn = frei == nil ? offen[erster]?.kanton : nil
        let grund: String
        if b.klärung.blätter.contains(where: { $0.art == .auftrag && $0.passt == false }) {
            grund = "Bei der Rückfrage zum Auftrag wich deine Wahl ab. Beschreibe zuerst, was du suchst."
        } else if b.klärung.blätter.contains(where: { $0.art == .grundlage && $0.passt == false }) {
            grund = "Bei der Rückfrage zum kleinen Schritt wich deine Wahl ab. Zeige den ersten Schritt."
        } else if b.eindruck == .unsicher {
            grund = "Du möchtest noch einmal üben. Probiere es an einer anderen Aufgabe."
        } else if b.selbstVerglichen {
            grund = "Du hast die Lösung zum Vergleich geöffnet. Probiere die andere Aufgabe zuerst selbst."
        } else if b.klärung.angabe == .eingabe {
            grund = Tagesidee.eingaberat
        } else if b.abgaben.first?.befund.passt == false {
            grund = "Deine erste Kurzantwort wich ab. Lies die andere Aufgabe und sage, was gesucht ist."
        } else if b.formhilfe {
            grund = "Du hast die Übung zur Antwortform angefragt. Sag zuerst, was in das neue Feld gehört."
        } else if b.formhinweis {
            grund = "Du hast einen Hinweis zur Antwortform angefragt. Prüfe vor dem Schreiben, welche Form gefragt ist."
        } else if b.hilfen > 0 {
            grund = "Bei der Kurzaufgabe war eine Hilfe offen. Wähle bei Bedarf wieder einen Tipp."
        } else if b.vorlesen {
            grund = "Du hast Vorlesen angefragt. Schau dir die andere Aufgabe in Ruhe an."
        } else {
            grund = "Deine erste Kurzantwort passte. Wie gehst du bei einer anderen Aufgabe vor?"
        }
        return .init(teil: teil, belegtIn: belegtIn, eigeneFormfrist: eigeneFormfrist,
                     ab: ab, fällig: ab.map { $0 <= jetzt } ?? false, grund: grund)
    }
}

private extension Tagesidee {
    static let eingaberat = "Du hast angegeben, dass du bei der Kurzaufgabe etwas anderes eingeben wolltest. Lies deine nächste Antwort vor dem Abschicken noch einmal. Steht dort, was du meinst?"

    /// Der Beleg enthält auch spätere Hilfen. Für die Kontrollfrage zählt
    /// nur ihr eigenes Blatt. Erst eine bestätigte Angabe zum zweiten Auftrag
    /// erhält ihren eigenen Platz in der Folge der Rückmeldungen.
    static func rat(_ b: Stationsjournal.Beleg, _ schritt: Stationsjournal.Schritt)
        -> (art: Tagesweg.Art, grund: String)? {
        let angabe: Stationsjournal.Anwendung?
        let arbeit: Stationsjournal.Eigenweg?
        switch schritt {
        case .abgeben:
            angabe = nil
            arbeit = nil
        case .zweiteAngabe(let wert):
            angabe = wert
            arbeit = nil
        case .eigenwegV1(let abruf, .einschätzen(let wert)):
            angabe = wert
            arbeit = abruf == .zuerst ? b.ersterWeg : b.erneuterWeg
        default: return nil
        }
        var klein = b.hilfeGenutzt || b.praxisErneut
        var text = ""
        if let angabe {
            klein = klein || angabe != .passt || (arbeit?.hilfen ?? 0) > 0
            let wann = arbeit?.abruf == .nachPause ? " nach der Pause" : ""
            text = "Deine Angabe zur zweiten Aufgabe\(wann) · «\(angabe.titel)» "
        }
        if !b.passt {
            return (.einstieg, text + "Die Kontrollfrage der Station führte zu einer anderen Antwort.")
        }
        if klein {
            return (.einstieg, text + "Die Antwort auf die Kontrollfrage der Station passte. Probiere die Idee an einem kleinen Beispiel aus.")
        }
        return (.knacknuss, text + "Die Antwort auf die Kontrollfrage der Station passte. Versuche jetzt eine andere Aufgabe und erkläre deinen Weg.")
    }

    /// Eine geöffnete Zusatzfrage allein ändert die Tagesempfehlung nicht.
    /// Der ursprüngliche Vergleich bleibt auch bei einer später passenden
    /// Zusatzantwort erhalten.
    static func rat(_ b: Zielweg.Beobachtung, _ probe: Zielprobe?) -> (art: Tagesweg.Art, grund: String) {
        let teil = "Im Übungsweg bei «" + b.id.teil.titel + "» "
        if let anders = probe?.blätter.last(where: { $0.vergleich != nil && $0.vergleich != .ziel }) {
            let text: String
            switch anders.art {
            case .auftrag: text = "Sag zuerst in deinen Worten, was gesucht ist."
            case .schritt: text = "Zeige nur den ersten Schritt und erkläre ihn."
            case .wechsel: text = "Vergleiche beide Situationen. Was hat sich geändert?"
            }
            return (.einstieg, teil + "wich eine Zusatzantwort ab. " + text)
        }
        if let eigene = probe?.angabe {
            let text: String
            switch eigene {
            case .eingabe: text = "du etwas anderes eingeben wolltest. Prüfe deine Eingabe in Ruhe."
            case .auftrag: text = "du den Auftrag anders verstanden hast. Erkläre zuerst, was gesucht ist."
            case .schritt: text = "du einen Schritt üben möchtest. Nimm dir diesen Schritt einzeln vor."
            case .unsicher: text = "du noch unsicher bist. Beginne mit einem kleinen Beispiel."
            }
            return (.einstieg, teil + "hast du angegeben, dass " + text)
        }
        if !b.passt {
            return (.einstieg, teil + "passte die Antwort noch nicht. Probiere den ersten Schritt an einem anderen Beispiel.")
        }
        if b.versuch.hilfe || probe?.blätter.contains(where: { $0.vergleich != nil && $0.hilfe }) == true {
            return (.einstieg, teil + "passte die Antwort. Du hast dort oder bei einer Zusatzfrage eine Hilfe geöffnet oder Vorlesen angefragt. Versuche es an einem anderen Beispiel.")
        }
        if case .auswahl = b.eingabe {
            return (.knacknuss, teil + "passte deine Wahl. Versuche jetzt eine Aufgabe mit einem eigenen Weg.")
        }
        return (.knacknuss, teil + "passte deine Eingabe. Kannst du die Idee in einer anderen Aufgabe erklären?")
    }
}
