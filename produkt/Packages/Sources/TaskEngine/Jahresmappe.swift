import Foundation

/// Eigene Aufgaben für die Jahresbilanz. Der Verweis verbindet eine
/// Tätigkeit mit dem Kapitel. Texte und Antworten stammen aus diesem Satz.
public struct Jahresauftrag: Decodable, Sendable, Equatable, Identifiable {
    public let bezug, titel, auftrag, tipp, schritt, kriterium, beispiel: String
    public let frage, grund, wechsel, probe: String
    public let antworten: [String]
    public let richtig, stufe: Int
    public let fach: Reisefach
    public var id: String { "jahr-v1-" + bezug }
    public var kapitel: Transferaufgabe? {
        Transferaufgabe.angebote(fach, stufe: stufe).first { $0.id == bezug }
    }
    public var sprache: Bool { fach == .englisch || fach == .franzoesisch }
    public var hörtext: String? {
        guard sprache, auftrag.first == "«", let ende = auftrag.firstIndex(of: "»") else { return nil }
        return String(auftrag[..<ende].dropFirst())
    }
    public var anleitung: String {
        guard hörtext != nil, let ende = auftrag.firstIndex(of: "»") else { return auftrag }
        return auftrag[auftrag.index(after: ende)...].trimmingCharacters(in: .whitespacesAndNewlines)
    }

    // Nur die festen Zahlenantworten der zwei Hörfragen sind deutsch.
    public var antwortsprache: Reisefach {
        switch bezug {
        case "englisch-4-praxis-v1", "franzoesisch-5-praxis-v1": .deutsch
        default: sprache ? fach : .deutsch
        }
    }
    public func sprechstücke(_ text: String) -> [Transferaufgabe.Sprechstück]? {
        if bezug == "englisch-5-praxis-v1" && text == frage {
            return [.init(text: text, sprache: .englisch)]
        }
        return kapitel?.sprechstücke(text)
    }

    public static let alle: [Self] = {
        guard let daten = try? JSONDecoder().decode([Self].self, from: Data(inhalt.utf8)),
              daten.count == 64, Set(daten.map(\.bezug)).count == 64,
              daten.allSatisfy({ a in
                  guard let kapitel = a.kapitel, a.auftrag != kapitel.frage, a.frage != kapitel.frage,
                        !a.anleitung.isEmpty, a.antworten.count == 2, a.antworten[0] != a.antworten[1],
                        a.antworten.indices.contains(a.richtig) else { return false }
                  return !a.sprache || a.hörtext?.isEmpty == false
              }) else { return [] }
        return daten
    }()
    public static func finden(_ id: String) -> Self? { alle.first { $0.id == id } }
    public static func angebote(_ pfad: Lernpfad) -> [Self] {
        pfad.anwendungen.compactMap { kapitel in alle.first { $0.bezug == kapitel.id } }
    }
    public func einordnung(_ ort: Reisekanton) -> String? {
        guard ort.fächer(stufe: stufe).contains(fach) else { return nil }
        return nachweis(ort)?.einordnung
    }
}

/// Nur feste Eingabewerte werden protokolliert. Vorgehen und Einschätzungen
/// sind Angaben des Kindes. Die einzige fachlich geprüfte Antwort ist die Wahl.
public struct Jahresmappe: Equatable, Sendable {
    public enum Vorgehen: String, CaseIterable, Codable, Sendable {
        case erzählen, schreiben, zeichnen, legen, ausprobieren, planen, offen
        public var text: String {
            switch self {
            case .erzählen: "Ich habe etwas erzählt oder vorgemacht."
            case .schreiben: "Ich habe etwas aufgeschrieben."
            case .zeichnen: "Ich habe etwas gezeichnet."
            case .legen: "Ich habe etwas gelegt oder gebaut."
            case .ausprobieren: "Ich habe etwas ausprobiert."
            case .planen: "Ich habe einen Plan gemacht."
            case .offen: "Ich lasse das offen."
            }
        }
    }

    public enum Eindruck: String, CaseIterable, Codable, Sendable {
        case passt, unsicher, üben, offen
        public var text: String {
            switch self {
            case .passt: "Für mich passt mein Weg."
            case .unsicher: "Ich bin noch unsicher."
            case .üben: "Das möchte ich nochmals üben."
            case .offen: "Ich mache dazu keine Angabe."
            }
        }
    }

    public struct Kennung: Identifiable, Codable, Hashable, Sendable {
        public let ort: Reisekanton
        public let aufgabe: String
        public let nummer: Int
        public var id: String { "\(ort.rawValue)-\(aufgabe)-\(nummer)" }
        public init(_ ort: Reisekanton, _ aufgabe: String, _ nummer: Int) {
            self.ort = ort
            self.aufgabe = aufgabe
            self.nummer = nummer
        }
    }

    public enum Schritt: Codable, Equatable, Sendable {
        case öffnen
        case hilfe(Int)
        case mitlesen
        case vorgehen(Vorgehen, Kapitelton.Beleg?)
        case wählen(Int)
        case bestätigen
        case einschätzen(Eindruck)
        case übertragen
        case wechselhilfe(Int)
        case vergleichen
        case rückblick(Eindruck)
    }

    public enum Phase: Equatable, Sendable {
        case arbeiten, wählen, abgleichen, pause, übertragen, vergleichen, fertig
    }

    public struct Blatt: Identifiable, Equatable, Sendable {
        public let id: Kennung
        public let aufgabe: Jahresauftrag
        public let beginn: Int64
        public fileprivate(set) var phase = Phase.arbeiten
        public fileprivate(set) var hilfe = 0
        public fileprivate(set) var wechselhilfe = 0
        public fileprivate(set) var mitgelesen = false
        public fileprivate(set) var ton: Kapitelton.Beleg?
        public fileprivate(set) var weg: Vorgehen?
        public fileprivate(set) var wahl: Int?
        public fileprivate(set) var abgabe: Int64?
        public fileprivate(set) var angabe: Eindruck?
        public fileprivate(set) var pauseAb: Int64?
        fileprivate var zeitabschnitt: Int?
        fileprivate var offeneFrist: Int64?
        fileprivate var vorherigerAbschnitt: Int?
        fileprivate var ab: Int64? {
            guard let start = pauseAb, start > 0 else { return nil }
            let neu = start + Int64(tage) * 86_400
            let frist = min(neu, offeneFrist ?? neu)
            return frist <= 253_402_300_799 ? frist : nil
        }
        /// Früh öffnen belegt keine Bearbeitung.
        public var frühGeöffnet: Bool {
            guard let ab, let neuerStart, abstand != nil else { return false }
            return neuerStart < ab
        }
        public var frühGeübt: Bool { frühGeöffnet }
        fileprivate var terminOffen: Bool {
            phase == .pause || (phase == .fertig && (frühGeöffnet || abstand == nil || ab == nil))
        }
        public fileprivate(set) var neuerStart: Int64?
        public fileprivate(set) var abstand: Int64?
        public fileprivate(set) var rückblick: Eindruck?

        /// Die Auswahl lässt sich bis zur Bestätigung ändern. Der Bericht
        /// zeigt weder bei einer offenen Wahl noch bei einem Tipp ein Urteil.
        public var passt: Bool? {
            guard abgabe != nil, let wahl else { return nil }
            return wahl == aufgabe.richtig
        }

        public var hilfetext: String {
            switch hilfe {
            case 1: "Hinweis geöffnet."
            case 2: "Hinweis und Teilschritt geöffnet."
            case 3: "Hinweis, Teilschritt und Beispiel vor der Kontrollfrage geöffnet."
            default: "Keine der drei Hilfen vor der Kontrollfrage geöffnet."
            }
        }

        public var vorschlag: String {
            if passt == false { return "Deine Wahl wich ab. Prüfe zuerst die Erklärung und probiere die kleine Frage zum selben Thema." }
            if angabe == .üben { return "Du möchtest nochmals üben. Wähle eine Stelle am Prüfpunkt und probiere sie noch einmal." }
            if angabe == .unsicher { return "Schau nochmals auf den Prüfpunkt. Besprich eine Stelle, bei der du unsicher bist." }
            if hilfe > 0 { return "Du hast eine Hilfe geöffnet. Probiere die nächste Aufgabe zuerst mit einer eigenen Idee." }
            if angabe == .offen || weg == .offen { return "Probiere die neue Aufgabe. Du kannst deinen Weg zeigen oder erzählen." }
            return "Probiere nach einer Pause eine veränderte Aufgabe und begründe deinen Weg."
        }

        public var tage: Int {
            guard passt == true, angabe == .passt, weg != .offen, hilfe == 0 else { return 1 }
            return 3
        }

        /// Eine bestätigte Wahl mit unbekannter Uhrzeit behält den Zeitbezug
        /// der Abgabe, auch wenn der Beginn des Versuchs bekannt ist.
        public func zeitangabe(_ format: (Date) -> String) -> String {
            let zeit = abgabe ?? beginn
            guard zeit > 0 else { return "Zeit offen" }
            return format(Date(timeIntervalSince1970: TimeInterval(zeit)))
        }

        /// Die Anführungszeichen im Bericht markieren die Wahl. Bei zwei
        /// Hörfragen ist die Antwort trotz fremdsprachigem Auftrag deutsch.
        public var bestätigteAntwort: (text: String, sprache: Reisefach, urteil: String)? {
            guard let passt, let wahl else { return nil }
            let urteil = passt ? "Die Wahl passt." : "Die Wahl passt noch nicht."
            return (aufgabe.antworten[wahl], aufgabe.antwortsprache, urteil)
        }

        public var ergebnis: String {
            guard let antwort = bestätigteAntwort else { return "Noch keine bestätigte Wahl zur Kontrollfrage." }
            return "Kontrollfrage · «\(antwort.text)» \(antwort.urteil)"
        }

        /// «Ich mache dazu keine Angabe» schliesst den Vergleich ebenfalls ab.
        public var offeneErsteEinschätzung: String? {
            phase == .abgleichen ? "Deine Einschätzung zum ersten Auftrag ist noch offen." : nil
        }

        /// Erst nach dem Rückblick erneut lesbar. Beide Texte stammen aus
        /// dem zweiten Auftrag und sind keine Angaben des Kindes.
        public var vergleichImRückblick: (beispiel: String, prüfung: String)? {
            guard phase == .fertig, rückblick != nil,
                  let hilfe = Jahreshilfe.karten[aufgabe.bezug] else { return nil }
            return (aufgabe.probe, hilfe.vergleich)
        }

        public var zweiterSchritt: String? {
            switch phase {
            case .pause: "Zweiter Auftrag noch nicht geöffnet."
            case .übertragen: "Zweiter Auftrag geöffnet. Der Vergleich dazu ist noch zu."
            case .vergleichen: "Zweiten Vergleich geöffnet. Der Rückblick ist noch offen."
            case .arbeiten, .wählen, .abgleichen, .fertig: nil
            }
        }

        public var bericht: String {
            var s = ["\(id.ort.rawValue) · \(aufgabe.stufe). Klasse · \(aufgabe.fach.titel) · \(aufgabe.titel) · Versuch \(id.nummer)",
                     "Prüfpunkt · " + aufgabe.kriterium, hilfetext]
            if aufgabe.sprache {
                s.append(mitgelesen ? "Lesefassung vor der Kontrollfrage geöffnet." : "Lesefassung vor der Kontrollfrage nicht geöffnet.")
                if weg != nil {
                    s.append(ton?.text ?? "Hörbeispiel · Kein Tonbeleg bei Übergabe zur Kontrollfrage.")
                }
            }
            if phase == .fertig {
                s.append("Erster Auftrag · " + aufgabe.auftrag)
                if let rahmen = aufgabe.ersterRahmen { s.append(rahmen) }
            }
            if let weg { s.append("Eigene Angabe zum Vorgehen · " + weg.text) }
            if abgabe != nil {
                s.append(aufgabe.frage)
                if let zusatz = aufgabe.kontrollrahmen {
                    s.append("Angabe im aktuellen Heft · " + zusatz)
                }
            }
            s.append(ergebnis)
            if let offeneErsteEinschätzung { s.append(offeneErsteEinschätzung) }
            if let angabe { s.append("Eigener Vergleich · " + angabe.text) }
            if let zweiterSchritt { s.append(zweiterSchritt) }
            if neuerStart != nil {
                s.append("Zweiter Auftrag · " + aufgabe.wechsel)
                if let rahmen = aufgabe.zweiterRahmen { s.append(rahmen) }
                if let abstand {
                    let anzahl = abstand / 86_400
                    let dauer = anzahl == 1 ? "1 voller Tag" : "\(anzahl) volle Tage"
                    s.append("Von der ersten Einschätzung bis zum Öffnen des zweiten Auftrags · " + dauer + " laut Gerätezeit.")
                } else { s.append("Von der ersten Einschätzung bis zum Öffnen des zweiten Auftrags · Abstand unklar.") }
            }
            if frühGeöffnet { s.append("Die zweite Aufgabe wurde vor dem geplanten Termin geöffnet.") }
            if wechselhilfe == 1 { s.append("Zum zweiten Auftrag wurde ein Tipp geöffnet.") }
            if wechselhilfe == 2 { s.append("Zum zweiten Auftrag wurden Tipp und Teilschritt geöffnet.") }
            if phase == .fertig { s.append("Zweiten Vergleich geöffnet.") }
            if let vergleich = vergleichImRückblick {
                s.append("Beispiel zum zweiten Auftrag · " + vergleich.beispiel)
                s.append("Prüfe deinen Weg · " + vergleich.prüfung)
            }
            if let rückblick { s.append("Eigene Angabe zur zweiten Aufgabe · " + rückblick.text) }
            s.append("Die praktische Arbeit und ihre Ausführung bleiben ungeprüft. Weitere Hilfen sind unbekannt.")
            return s.joined(separator: "\n")
        }
    }

    public private(set) var blätter = [Blatt]()
    private var zeitabschnitt = 0
    private var letzteZeit: Int64 = 0

    public func letzter(_ a: Jahresauftrag, in ort: Reisekanton) -> Blatt? {
        blätter.last { $0.id.ort == ort && $0.aufgabe.id == a.id }
    }

    public func nächsteKennung(_ a: Jahresauftrag, in ort: Reisekanton) -> Kennung {
        let alt = letzter(a, in: ort)
        if let alt, alt.phase != .fertig { return alt.id }
        return Kennung(ort, a.id, (alt?.id.nummer ?? 0) + 1)
    }

    public enum Empfehlung: Equatable, Sendable {
        case zeitOffen, fällig, inTagen(Int)
    }

    /// Während der Bearbeitung führt «Hier weiter» zum offenen Schritt.
    /// Erst nach dem Rückblick erscheint ein zu früh geöffneter Auftrag
    /// erneut. Bei unklarer Uhr bleibt die Unsicherheit sichtbar.
    private func geplant(_ id: Kennung) -> Blatt? {
        guard let b = blätter.last(where: { $0.id.ort == id.ort && $0.id.aufgabe == id.aufgabe }),
              b.id == id, b.terminOffen else { return nil }
        return b
    }

    private func frist(_ b: Blatt, jetzt: Int64) -> Int64? {
        guard b.zeitabschnitt == zeitabschnitt, jetzt >= letzteZeit,
              (1...253_402_300_799).contains(jetzt) else { return nil }
        return b.ab
    }

    public func termin(_ id: Kennung, jetzt: Int64) -> Int64? {
        guard let b = geplant(id) else { return nil }
        return frist(b, jetzt: jetzt)
    }

    public func empfehlung(_ id: Kennung, jetzt: Int64 = Int64(Date().timeIntervalSince1970),
                           uhrUnsicher: Bool = false) -> Empfehlung? {
        guard let b = geplant(id) else { return nil }
        guard !uhrUnsicher, let ab = frist(b, jetzt: jetzt) else { return .zeitOffen }
        let rest = ab - jetzt
        return rest <= 0 ? .fällig : .inTagen(Int((rest + 86_399) / 86_400))
    }

    public struct Terminhinweis: Sendable, Equatable {
        public let text: String
        public let zeit: Int64?
    }

    public func terminhinweis(_ id: Kennung, jetzt: Int64, uhrUnsicher: Bool = false) -> Terminhinweis? {
        guard let b = geplant(id) else { return nil }
        guard !uhrUnsicher, let ab = frist(b, jetzt: jetzt) else {
            return Terminhinweis(text: "Die Gerätezeit ist unklar. Du kannst selbst entscheiden, wann du weitermachst.", zeit: nil)
        }
        if ab <= jetzt {
            let text = b.phase == .fertig
                ? "Die Wiederholung ist jetzt dran. Du kannst den Jahresauftrag erneut beginnen."
                : "Der Termin ist laut Geräteuhr erreicht. Du kannst den zweiten Auftrag öffnen."
            return Terminhinweis(text: text, zeit: nil)
        }
        let text: String
        if b.frühGeöffnet {
            text = "Du hast die zweite Aufgabe vor dem Termin geöffnet. Die geplante Wiederholung bleibt."
        } else if ab == (b.pauseAb ?? 0) + Int64(b.tage) * 86_400 {
            text = b.tage == 1 ? "Vorschlag · Pause von einem Tag." : "Vorschlag · Pause von 3 Tagen."
        } else {
            text = "Der frühere Termin gilt weiter."
        }
        return Terminhinweis(text: text, zeit: ab)
    }

    mutating func gerätezeit(_ zeit: Int64) {
        if zeit < letzteZeit || zeit == 0 { zeitabschnitt += 1 }
        letzteZeit = zeit
    }

    mutating func anwenden(_ id: Kennung, _ schritt: Schritt, ort: Reisekanton, klasse: Int, zeit: Int64) -> Bool {
        guard id.ort == ort, let a = Jahresauftrag.finden(id.aufgabe), a.stufe == klasse,
              ort.fächer(stufe: klasse).contains(a.fach), nächsteKennung(a, in: ort) == id else { return false }
        if schritt == .öffnen {
            guard letzter(a, in: ort)?.id != id else { return false }
            var neu = Blatt(id: id, aufgabe: a, beginn: zeit)
            if let alt = letzter(a, in: ort), let ab = termin(alt.id, jetzt: zeit), zeit < ab {
                neu.offeneFrist = ab
                neu.vorherigerAbschnitt = zeitabschnitt
            }
            blätter.append(neu)
            return true
        }
        guard let index = blätter.lastIndex(where: { $0.id == id }) else { return false }
        var b = blätter[index]
        switch (b.phase, schritt) {
        case (.arbeiten, .hilfe(let n)):
            guard (1...3).contains(n), n == b.hilfe + 1 else { return false }
            b.hilfe = n
        case (.arbeiten, .mitlesen):
            guard a.sprache, !b.mitgelesen else { return false }
            b.mitgelesen = true
        case (.arbeiten, .vorgehen(let weg, let ton)):
            if let ton { guard a.sprache && ton.gültig else { return false } }
            b.weg = weg
            b.ton = ton
            b.phase = .wählen
        case (.wählen, .wählen(let wahl)):
            guard a.antworten.indices.contains(wahl), b.wahl != wahl else { return false }
            b.wahl = wahl
        case (.wählen, .bestätigen):
            guard b.wahl != nil else { return false }
            b.abgabe = zeit
            b.phase = .abgleichen
        case (.abgleichen, .einschätzen(let angabe)):
            b.angabe = angabe
            b.pauseAb = zeit
            b.zeitabschnitt = zeit > 0 ? zeitabschnitt + (zeit < letzteZeit ? 1 : 0) : nil
            if b.vorherigerAbschnitt != b.zeitabschnitt { b.offeneFrist = nil }
            b.phase = .pause
        case (.pause, .übertragen):
            guard let start = b.pauseAb else { return false }
            if b.zeitabschnitt == zeitabschnitt && zeit >= letzteZeit && start > 0 {
                b.abstand = zeit - start
            }
            b.neuerStart = zeit
            b.phase = .übertragen
        case (.übertragen, .wechselhilfe(let n)):
            guard b.nächsterTipp == n else { return false }
            b.wechselhilfe = n
        case (.übertragen, .vergleichen):
            b.phase = .vergleichen
        case (.vergleichen, .rückblick(let art)):
            b.rückblick = art
            b.phase = .fertig
        default: return false
        }
        blätter[index] = b
        return true
    }
}
