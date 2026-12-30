import Foundation

/// Ein Kontrast gehört zu genau einer Stationskarte. Beide Seiten
/// müssen weiter zu den geprüften Ausdrücken dieser Station passen.
public struct Wortvergleich: Sendable, Equatable, Decodable {
    public let code, wort, sinn, anderes, bedeutung, unterschied: String

    static func lesen(_ quelle: String) -> [String: Self] {
        guard let liste = try? JSONDecoder().decode([Self].self, from: Data(quelle.utf8)),
              liste.count == 248 else { return [:] }
        var register = [String: Self]()
        func form(_ s: String) -> String { Lernstation.schreibform(s).lowercased() }
        for p in liste {
            guard let station = Lernstation.finden(p.code), station.fremdsprache,
                  station.wort == p.wort, station.sinn == p.sinn,
                  register[p.code] == nil,
                  p.anderes.contains(where: \.isLetter), p.bedeutung.contains(where: \.isLetter),
                  form(p.anderes) != form(p.wort), form(p.bedeutung) != form(p.sinn),
                  (20...200).contains(p.unterschied.count) else { return [:] }
            register[p.code] = p
        }
        return register
    }

    private static let register = lesen(daten)

    public static func für(_ s: Lernstation, ort: Reisekanton, klasse: Int) -> Self? {
        guard s.kanton == ort, s.klasse <= klasse, ort.fächer(stufe: klasse).contains(s.fach),
              s == Lernstation.finden(s.code) else { return nil }
        return register[s.code]
    }

    /// Zusatz zum wörtlichen Abgleich. Weder die erste Beobachtung
    /// noch ihr Termin werden nachträglich umgedeutet.
    public func bedeutungshinweis(_ eingabe: String, richtung: Sprachjournal.Richtung) -> String? {
        guard eingabe.utf8.count <= 600 else { return nil }
        let text = Lernstation.schreibform(eingabe).lowercased()
        guard !text.isEmpty else { return nil }
        let kontrast = richtung == .verstehen ? bedeutung : anderes
        if text == Lernstation.schreibform(kontrast).lowercased() { return unterschied }
        if richtung == .schreiben {
            if code == "FS1E.2.C.1.a" && text == "by the door" ||
                code == "FS1E.5.D.1.b" && text == "at the door" {
                return "Beide Wendungen passen zu «bei der Tür». «At the door» nennt den Ort. «By the door» betont die Nähe zur Tür. Vergleiche den Wortlaut der Karte."
            }
            // Der Apostroph kann im Englischen eine Kurzform anzeigen.
            // Vor «ai» und «est» fällt hier im Französischen das e weg.
            switch (code, text) {
            case ("FS1E.3.A.1.c", "i am looking for"):
                return "«I am looking for» und «I’m looking for» heissen beide «ich suche». Schreibe das I gross. In der Kurzform ersetzt der Apostroph das a von «am»."
            case ("FS1E.3.A.1.c", "im looking for"):
                return "Sprich «I am» langsam. Lass das a weg und setze dafür einen Apostroph zwischen das grosse I und das m. So entsteht «I’m»."
            case ("FS2E.5.E.2.b", "we are ready"):
                return "«We are ready» und «We’re ready» bedeuten beide «wir sind bereit». In der Kurzform ersetzt der Apostroph das a von «are»."
            case ("FS2E.5.E.2.b", "were ready"):
                return "Mit «We were ready» sagst du «Wir waren bereit». Für jetzt brauchst du «We are ready». Setze beim Kürzen den Apostroph vor das r von «We’re»."
            case ("FS1F.4.A.1.b", "je ai trouvé"), ("FS1F.4.A.1.b", "jai trouvé"):
                return "Vor «ai» fällt das e von «je» weg. Setze an seine Stelle einen Apostroph und schreibe «J’ai» zusammen. Lies nun «J’ai trouvé» laut."
            case ("FS2F.5.C.2.b", "ce est toi?"), ("FS2F.5.C.2.b", "cest toi?"):
                return "Vor «est» fällt das e von «ce» weg. Setze dafür einen Apostroph direkt nach dem C. Lies die Frage laut und hebe am Schluss die Stimme."
            case ("FS2F.5.C.2.b", "est-ce que c'est toi?"):
                return "«Est-ce que c’est toi ?» und «C’est toi ?» fragen beide «Bist du es?». Sprich die kurze Frage mit steigender Stimme. Der Apostroph bleibt in beiden Formen."
            default: return nil
            }
        }
        switch (code, text) {
        case ("FS1E.3.A.1.c", "ich bin auf der suche nach"):
            return "«Ich bin auf der Suche nach» und «Ich suche» passen beide. Vergleiche «Ich suche einen Zug» mit «Ich bin auf der Suche nach einem Zug»."
        case ("FS2E.5.E.2.b", "wir waren bereit"):
            return "«We’re» steht für «we are». Jetzt sind wir bereit. Für «wir waren bereit» brauchst du «we were». Welche Form passt zu gestern?"
        case ("FS1F.4.A.1.b", "ich habe etwas gefunden"):
            return "Mit «etwas» lässt du offen, was du gefunden hast. Setze dafür die Tasche ein. «J’ai trouvé un sac» heisst «Ich habe eine Tasche gefunden»."
        case ("FS2F.5.C.2.b", "bist du das?"):
            return "An der Tür passen «Bist du das?» und «Bist du es?». Mit «toi» fragst du nach der Person auf der anderen Seite."
        case ("FS1E.1.A.1.a", "berühre"), ("FS1E.1.A.1.a", "berühr"):
            return "Als Auftrag passt «berühre». Die Karte nennt mit «berühren» die Grundform des Verbs."
        case ("FS1E.3.C.1.a", "noch einmal"), ("FS1E.3.C.1.a", "noch mal"):
            return "«Noch einmal» und «nochmals» drücken hier dieselbe Wiederholung aus."
        case ("FS2F.5.A.1.a", "um zwölf uhr mittags"), ("FS2F.5.A.1.a", "um zwölf mittags"),
             ("FS2F.5.A.1.a", "um zwölf uhr am mittag"):
            return "«À midi» meint den Mittag. Mit zwölf Uhr mittags nennst du die genaue Zeit."
        case ("FS2F.5.C.2.c", "das schiff"):
            return "«Le bateau» kann ein Boot oder ein Schiff sein. Achte im Satz auf Hinweise zur Grösse."
        case ("FS2F.5.F.1.a", "ein fahrrad"):
            return "«Ein Fahrrad» und «ein Velo» meinen hier dasselbe Fahrzeug."
        default: return nil
        }
    }

    /// Nur die zwei fremdsprachigen Druckformen dieser Karte. Die Ansage
    /// verrät weder die Bedeutung noch die richtige Seite der Aufgabe.
    public func buchstabieren(_ ausdruck: String) -> String? {
        guard ausdruck == wort || ausdruck == anderes else { return nil }
        var teile = [String]()
        for zeichen in ausdruck {
            let name: String
            switch zeichen {
            case " ": name = "Leerzeichen"
            case "’", "'": name = "Apostroph"
            case "-": name = "Bindestrich"
            case "?": name = "Fragezeichen"
            case "À", "à": name = "A mit Accent grave"
            case "ç": name = "C mit Cedille"
            case "è": name = "E mit Accent grave"
            case "é": name = "E mit Accent aigu"
            case "î": name = "I mit Zirkumflex"
            case "ù": name = "U mit Accent grave"
            case "û": name = "U mit Zirkumflex"
            case "u" where code == "FS2F.5.D.1.a": name = "U ohne Akzent"
            default:
                guard zeichen.isASCII, zeichen.isLetter else { return nil }
                name = zeichen.uppercased()
            }
            teile.append(zeichen.isUppercase ? "grosses " + name : name)
        }
        return teile.joined(separator: ", ") + "."
    }

    public var anlass: String? {
        switch code {
        case "FS1E.2.C.1.a": "Auf dem Schild steht, wo die Schuhe bleiben sollen. Mehrere Wendungen passen."
        case "FS1E.5.D.1.b": "Die Zwillinge warten draussen. Mehrere Wendungen passen zu diesem Ort."
        default: nil
        }
    }
}

/// Zwei kurze Fragen in umgekehrter Richtung. Der zweite Durchgang
/// verwendet den anderen Ausdruck. Keine Übermittlung ans Sprachjournal.
public struct Bedeutungsrunde: Equatable, Sendable {
    public let paar: Wortvergleich
    public let start: Sprachjournal.Richtung
    private let folge: Int
    public private(set) var nummer = 1
    public private(set) var wahl: Int?

    public init(_ paar: Wortvergleich, start: Sprachjournal.Richtung, folge: Int) {
        self.paar = paar
        self.start = start
        self.folge = folge & 7
    }

    public var verstehen: Bool { (start == .verstehen) == (nummer == 1) }
    private var original: Bool { (folge & 1 == 0) == (nummer == 1) }
    private var platz: Int { (folge >> nummer) & 1 }
    public var frage: String {
        if verstehen { return original ? paar.wort : paar.anderes }
        return original ? paar.sinn : paar.bedeutung
    }

    public var optionen: [String] {
        let a = verstehen ? paar.sinn : paar.wort
        let b = verstehen ? paar.bedeutung : paar.anderes
        return original == (platz == 0) ? [a, b] : [b, a]
    }

    public var rückmeldung: String? {
        guard let wahl else { return nil }
        if wahl == platz { return "Das passt zum Ausdruck." }
        return "Deine Wahl gehört zum anderen Ausdruck. Vergleiche beide."
    }

    public mutating func wählen(_ index: Int, bei schritt: Int) {
        guard nummer == schritt, wahl == nil, (0...1).contains(index) else { return }
        wahl = index
    }

    public mutating func wechseln() {
        guard wahl != nil, nummer == 1 else { return }
        nummer = 2
        wahl = nil
    }
}
