/// Zwei offene Aufträge. Im Journal landen nur feste Entscheidungen.
/// Jede Aktion muss zur Ausgabe, zum Versuch und zum aktuellen Schritt passen.
public struct Paarjournal: Equatable, Sendable {
    public let fach: Reisefach
    init(fach: Reisefach = .mathematik) { self.fach = fach }

    public struct Kennung: Equatable, Codable, Sendable {
        public let kanton: Reisekanton
        public let code: String
        public let nummer, stand: Int
    }

    public enum Versuch: String, Equatable, Codable, Sendable {
        case aufgeschrieben, erklärt, offen
        public var titel: String {
            switch self {
            case .aufgeschrieben: "Ich habe geschrieben, gelegt oder gezeichnet."
            case .erklärt: "Ich habe meinen Weg erzählt."
            case .offen: "Ich komme noch nicht weiter."
            }
        }
    }

    public enum Blick: String, Equatable, Codable, Sendable {
        case passend, verstehen, ausführen, begründen, gelesen
        public var titel: String {
            switch self {
            case .passend: "Mein Weg passt für mich."
            case .verstehen: "Was gesucht ist, war mir unklar."
            case .ausführen: "Bei einem Schritt bin ich unsicher."
            case .begründen: "Ich weiss noch nicht, warum das geht."
            case .gelesen: "Ich habe mir den Weg angesehen."
            }
        }
        public func anregung(_ fach: Reisefach) -> String {
            guard fach == .deutsch else { return impuls }
            switch self {
            case .passend: return "Erkläre deine Idee noch einmal mit anderen Worten."
            case .verstehen: return "Was sollst du tun? Sage es in einem kurzen Satz."
            case .ausführen: return "Zeige die schwierige Stelle. Probiere dort einen anderen Anfang."
            case .begründen: return "Nenne eine Stelle oder ein Beispiel, das zu deiner Idee passt. Beginne mit «Ich denke das, weil …»."
            case .gelesen: return "Wähle ein wichtiges Wort aus. Was fällt dir dazu ein?"
            }
        }
        public var impuls: String {
            switch self {
            case .passend: "Zeige denselben Gedanken noch auf eine andere Art."
            case .verstehen: "Sage mit eigenen Worten, was du herausfinden willst. Welche Angaben brauchst du dafür?"
            case .ausführen: "Gehe in kleinen Schritten vor. Vergleiche nach jedem Schritt deine Skizze oder Rechnung mit der Aufgabe."
            case .begründen: "Erkläre jemandem deinen ersten Schritt. Beginne mit «Das geht, weil …»."
            case .gelesen: "Lege oder zeichne zuerst, was du weisst. Bitte jemanden, mit dir den ersten Schritt zu machen."
            }
        }
    }

    public enum Schritt: Codable, Equatable, Sendable {
        case hörtextAnfragen, lesefassung
        case beginnen, hilfe, versuch(Versuch), ändern, vergleichen, einschätzen(Blick), wechseln, abschliessen
    }

    public struct Teil: Equatable, Sendable {
        public fileprivate(set) var hörwunsch = false
        public fileprivate(set) var lesefassung = false
        public fileprivate(set) var hilfen = 0
        public fileprivate(set) var versuch: Versuch?
        public fileprivate(set) var verglichen = false
        public fileprivate(set) var blick: Blick?

        public var möglich: [Blick] {
            guard verglichen, blick == nil else { return [] }
            return versuch == .offen ? [.gelesen, .verstehen, .ausführen, .begründen] :
                                      [.passend, .verstehen, .ausführen, .begründen]
        }

        fileprivate mutating func anwenden(_ zug: Schritt, hörstück: Bool) -> Bool {
            if zug == .hörtextAnfragen {
                guard hörstück, !hörwunsch else { return false }
                hörwunsch = true
                return true
            }
            if zug == .lesefassung {
                guard hörstück, !lesefassung else { return false }
                lesefassung = true
                return true
            }
            guard blick == nil, !hörstück || hörwunsch || lesefassung else { return false }
            switch zug {
            case .hilfe where hilfen < 2 && versuch == nil: hilfen += 1
            case .versuch(let w) where versuch == nil: versuch = w
            case .ändern where versuch != nil && !verglichen: versuch = nil
            case .vergleichen where versuch != nil && !verglichen: verglichen = true
            case .einschätzen(let b) where möglich.contains(b): blick = b
            default: return false
            }
            return true
        }

        fileprivate var selbständig: Bool { hilfen == 0 && blick == .passend }
        fileprivate var text: String {
            let ton = hörwunsch ? "Ton angefragt · " : ""
            let lesen = lesefassung ? "Lesefassung geöffnet · " : ""
            return ton + lesen + "Hilfen \(hilfen) · \(versuch?.titel ?? "") \(blick?.titel ?? "")"
        }
    }

    public struct Blatt: Equatable, Sendable {
        public fileprivate(set) var id: Kennung
        public fileprivate(set) var erste = Teil()
        public fileprivate(set) var zweite: Teil?
        public let nachPause: Bool
        // Nur aus den Ereignissen abgeleitet. Eine fehlende Startzeit bleibt unklar.
        fileprivate let startEpoche: Int?
        public var aktuell: Teil { zweite ?? erste }
        public var hinweis: String {
            let teil = zweite == nil ? "Erste Aufgabe" : "Neue Aufgabe"
            if aktuell.blick != nil { return teil + " · Rückblick" }
            if aktuell.verglichen { return teil + " · Wege vergleichen" }
            if aktuell.versuch != nil { return teil + " · Dein Versuch" }
            return teil + " · Hilfen \(aktuell.hilfen) von 2"
        }

        public func vorlage(_ b: Deutschvertiefung) -> String? {
            guard id.code == b.code, !b.hörstück || aktuell.lesefassung else { return nil }
            return b.vorlage(zweite: zweite != nil)
        }

        /// Der verdeckte Hörtext ist nur für die ausdrückliche Vorleseaktion bestimmt.
        public func ton(_ b: any Aufgabenpaar) -> String {
            guard id.code == b.code else { return "" }
            var teile = texte(b)
            if let d = b as? Deutschvertiefung {
                teile.insert(d.vorlage(zweite: zweite != nil), at: 1)
                return Deutschvertiefung.sprechfassung(teile.joined(separator: "\n"))
            }
            return teile.joined(separator: "\n")
        }

        /// Die Vorlage hat bei Hörstücken eine eigene, ausdrückliche Freigabe.
        public func texte(_ b: any Aufgabenpaar) -> [String] {
            guard id.code == b.code else { return [] }
            let sprache = b as? Deutschvertiefung
            let fach = sprache == nil ? Reisefach.mathematik : .deutsch
            var t = [zweite == nil ? b.auftrag : b.wechsel]
            if aktuell.hilfen >= 1 {
                t.append(zweite == nil ? b.tipp : (erste.blick?.anregung(fach) ?? "") + "\n" + b.bruecke)
            }
            if aktuell.hilfen >= 2 {
                var beispiel = ["Suche einen ähnlichen Schritt im ersten Beispiel. Was ist jetzt anders?"]
                if let d = sprache, !d.hörstück || erste.lesefassung { beispiel.append(d.stoff) }
                beispiel += [b.auftrag, b.schritt, b.weg]
                t.append(zweite == nil ? b.schritt : beispiel.joined(separator: "\n"))
            }
            if aktuell.verglichen {
                let weg = aktuell.hilfen == 2 ? b.weg : b.schritt + "\n" + b.weg
                t.append(zweite == nil ? weg : b.vergleich)
            }
            if zweite?.blick != nil { t.append(b.rueckfrage) }
            return t
        }
    }

    public struct Eintrag: Equatable, Sendable {
        public let blatt: Blatt
        public let zeit: Int64
        fileprivate let termin: Int64?
        fileprivate let zeitUnklar: Bool
        public var rückblick: String {
            let k = blatt.id
            let art = zeitUnklar ? "Aufgabenpaar" : (blatt.nachPause ? "Erneut nach Pause begonnen" : "Übung")
            let hinweis = zeitUnklar ? "\nZeitspanne unklar. Für dieses Paar gibt es keinen Wiederholungstermin." : ""
            return "\(k.kanton.rawValue) · \(k.code) · \(art) \(k.nummer)\(hinweis)\n1. \(blatt.erste.text)\n2. \(blatt.zweite?.text ?? "")"
        }
    }

    private struct Ort: Hashable, Sendable {
        let k: Reisekanton
        let code: String
        init(_ k: Reisekanton, _ c: String) { self.k = k; code = c }
    }
    private var offen = [Ort: Blatt]()
    private var index = [Ort: Int]()
    public private(set) var einträge = [Eintrag]()
    private var letzteZeit: Int64 = 0
    private var veraltetBis = 0
    private var epoche = 0

    // Lernreise meldet die Gerätezeit erst nach dem akzeptierten Schritt.
    // Ein neu begonnenes Blatt gehört bereits zum neuen Zeitabschnitt.
    private func abschnitt(bei zeit: Int64) -> Int {
        zeit == 0 || zeit < letzteZeit ? epoche + 1 : epoche
    }

    mutating func gerätezeit(_ zeit: Int64) {
        let neu = abschnitt(bei: zeit)
        if neu != epoche { veraltetBis = einträge.count }
        epoche = neu
        letzteZeit = zeit
    }

    public func blatt(_ k: Reisekanton, _ code: String) -> Blatt? { offen[Ort(k, code)] }
    public func letzter(_ k: Reisekanton, _ code: String) -> Eintrag? {
        index[Ort(k, code)].map { einträge[$0] }
    }
    public func nächste(_ k: Reisekanton, _ code: String) -> Kennung {
        blatt(k, code)?.id ?? Kennung(kanton: k, code: code,
                                      nummer: (letzter(k, code)?.blatt.id.nummer ?? 0) + 1, stand: 0)
    }
    public func termin(_ k: Reisekanton, _ code: String, jetzt: Int64) -> Int64? {
        guard jetzt > 0, jetzt >= letzteZeit, jetzt <= 253402300799,
              let i = index[Ort(k, code)], i >= veraltetBis else { return nil }
        return einträge[i].termin
    }
    public func fällig(_ k: Reisekanton, _ code: String, jetzt: Int64) -> Bool {
        guard blatt(k, code) == nil, let t = termin(k, code, jetzt: jetzt) else { return false }
        return jetzt >= t
    }

    mutating func anwenden(_ id: Kennung, _ zug: Schritt, kanton: Reisekanton, klasse: Int, zeit: Int64) -> Bool {
        let c = id.code
        guard id.kanton == kanton, c.utf8.count <= 64,
              let s = Lernstation.finden(c), s.fach == fach, s.klasse == klasse, s.aufgabenpaar != nil,
              s.passt(in: kanton), kanton.fächer(stufe: klasse).contains(fach),
              id == nächste(kanton, c) else { return false }
        let ort = Ort(kanton, c)
        let neu = Kennung(kanton: kanton, code: c, nummer: id.nummer, stand: id.stand + 1)
        if zug == .beginnen {
            guard offen[ort] == nil else { return false }
            let pause = fällig(kanton, c, jetzt: zeit)
            offen[ort] = Blatt(id: neu, nachPause: pause, startEpoche: zeit > 0 ? abschnitt(bei: zeit) : nil)
            return true
        }
        guard var b = offen[ort] else { return false }
        switch zug {
        case .wechseln:
            guard b.erste.blick != nil, b.zweite == nil else { return false }
            b.zweite = Teil()
        case .abschliessen:
            guard b.zweite?.blick != nil else { return false }
            let tage: Int64 = b.erste.selbständig && b.zweite?.selbständig == true ? 3 : 1
            let zeitUnklar = zeit <= 0 || zeit < letzteZeit || b.startEpoche != epoche
            var neu: Int64?
            if !zeitUnklar, zeit + tage * 86400 <= 253402300799 {
                let vorschlag = zeit + tage * 86400
                // Ein früherer Start soll einen bestehenden Termin nicht verdrängen.
                if !b.nachPause, let alt = termin(kanton, c, jetzt: zeit) { neu = min(alt, vorschlag) }
                else { neu = vorschlag }
            }
            index[ort] = einträge.count
            einträge.append(Eintrag(blatt: b, zeit: zeit, termin: neu, zeitUnklar: zeitUnklar))
            offen[ort] = nil
            return true
        default:
            if var zweite = b.zweite {
                guard zweite.anwenden(zug, hörstück: s.hörtext) else { return false }
                b.zweite = zweite
            } else {
                guard b.erste.anwenden(zug, hörstück: s.hörtext) else { return false }
            }
        }
        b.id = neu
        offen[ort] = b
        return true
    }
}

// Vorhandene Aufrufer und die gespeicherten Fälle von mathepaarV1 behalten ihre Namen.
public typealias Mathejournal = Paarjournal
