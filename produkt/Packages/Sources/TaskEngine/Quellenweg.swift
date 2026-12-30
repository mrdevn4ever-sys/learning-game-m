import Foundation

/// Gegenstand ist der kurze Text auf der Karte. Eine fehlende Angabe
/// erlaubt kein Urteil über die Welt. Diese Runde bleibt in der Ansicht.
public struct Quellenweg: Equatable, Sendable, Identifiable {
    public var id: String { karte.id }
    public enum Urteil: Int, CaseIterable, Sendable {
        case belegt, widerspricht, offen

        public var titel: String {
            switch self {
            case .belegt: "Das steht so im Text"
            case .widerspricht: "Der Text sagt etwas anderes"
            case .offen: "Dazu fehlt eine Angabe"
            }
        }
    }

    struct Satz: Equatable, Sendable {
        let stelle: String
        let aussagen: [String]
        let lücke: String
        let gegenbeleg: String
    }

    static func lesen(_ text: String) -> [String: Satz]? {
        let karten = Wissensbibliothek.nachID
        guard karten.count == 120 else { return nil }
        var liste = [String: Satz]()
        var texte = Set<String>()
        for zeile in text.split(whereSeparator: \.isNewline) {
            let f = zeile.split(separator: "|", omittingEmptySubsequences: false).map(String.init)
            guard f.count == 6, let k = karten[f[0]], liste[k.id] == nil,
                  f[1].count >= 8, k.beleg.contains(f[1]) else { return nil }
            for s in f.dropFirst(2) {
                guard (15...115).contains(s.count), s == s.trimmingCharacters(in: .whitespaces),
                      !s.contains("://"), !s.contains("@"), texte.insert(s).inserted else { return nil }
            }
            // Die passende Aussage kann einen anderen Teil der Karte erklären.
            // Etwa beantwortet das zweite Abstimmungsjahr keine Frage nach dem
            // ersten. Der vollständige Beleg bleibt in der Karte nachlesbar.
            let gegenbeleg: String
            switch k.id {
            case "natur-fuchs":
                gegenbeleg = "Die Raupen des Kleinen Fuchses fressen nur Brennnesseln."
            case "natur-licht":
                gegenbeleg = "Die Seite unterscheidet direkte und indirekte Lichtquellen."
            case "technik-rampe":
                gegenbeleg = "Ziehst du gleichmässig längs der idealen Rampe, bleibt Zugkraft mal Weg gleich."
            case "erde-vulkan":
                gegenbeleg = "Der Text beschreibt auch, wie die Schmelze austritt und danach erstarrt."
            case "geschichte-frauenstimmrecht":
                gegenbeleg = "Nach der Petition von 1929 kam 1959 die erste Abstimmung auf Bundesebene."
            case "kunst-hochdruck":
                gegenbeleg = "Die erhöhten Stellen tragen die Farbe und die Vertiefungen bleiben frei."
            case "daten-anteil":
                gegenbeleg = "Bei mindestens einem Versuch teilst du die Trefferzahl durch die Zahl aller Versuche."
            case "daten-mittel":
                gegenbeleg = "Zähle alle Werte zusammen und teile die Summe durch die Anzahl der Werte."
            case "alpen-grimsel":
                gegenbeleg = "Pferde und Maultiere trugen Waren über den Grimselpass."
            case "alpen-rigi":
                gegenbeleg = "Die Stange bleibt fest zwischen den Schienen, während die Zahnräder des Zuges in sie greifen."
            case "seen-bodensee":
                gegenbeleg = "Am deutschen Ufer liegen Bayern und Baden-Württemberg."
            case "schlag-xylophon":
                gegenbeleg = "Beim Wirbel schlägst du mit beiden Schlägeln schnell abwechselnd auf denselben Stab."
            case "natur-tag":
                gegenbeleg = "Die Erde dreht sich jeden Tag um ihre Achse und braucht ein Jahr für den Weg um die Sonne."
            case "technik-hebel":
                gegenbeleg = "Für das Gleichgewicht vergleichst du auf beiden Seiten Kraft mal Länge des Hebelarms."
            case "weltall-mars":
                gegenbeleg = "Der Mars erscheint rötlich, weil sich Eisen in Mineralen im Boden mit Sauerstoff verbindet."
            case "karte-legende":
                gegenbeleg = "Die Legende erklärt neben den Farben auch Kartenzeichen und Abkürzungen."
            case "zahlreihe-primzahl":
                gegenbeleg = "Die Eins hat nur einen positiven Teiler, doch eine Primzahl hat zwei verschiedene."
            case "flaeche-rechteck":
                gegenbeleg = "Für die Fläche multiplizierst du Länge und Breite in derselben Einheit miteinander."
            case "flaeche-dreieck":
                gegenbeleg = "Die Diagonale teilt das Rechteck in zwei Dreiecke mit je der Hälfte der Fläche."
            case "rund-radius":
                gegenbeleg = "Ein Ende des Radius liegt im Mittelpunkt, nur das andere liegt auf der Kreislinie."
            case "daten-anzahl":
                gegenbeleg = "Für die absolute Häufigkeit der Treffer zählst du jeden Treffer genau einmal."
            case "wortart-verb":
                gegenbeleg = "Die Form des Verbs richtet sich danach, ob das Subjekt in der Einzahl oder Mehrzahl steht."
            case "wortart-adjektiv":
                gegenbeleg = "Im Beispiel «Der Drache ist müde» steht das Adjektiv «müde» nach «ist» ganz am Ende."
            case "wortbau-grundwort":
                gegenbeleg = "Der rechte Teil gibt die Grundbedeutung vor, der linke Teil grenzt sie näher ein."
            case "sinn-synonym":
                gegenbeleg = "Zwei Wörter können im Satz füreinander stehen, wenn ihre Bedeutungen dort ähnlich genug sind."
            case "sinn-doppelt":
                gegenbeleg = "Homonyme haben die gleiche Form und verschiedene Bedeutungen."
            case "luzern-spreuerbruecke":
                gegenbeleg = "Die Brücke hat ihren Namen von der Spreu aus den Mühlen."
            case "seen-genfersee":
                gegenbeleg = "Die Rhone beginnt am Rhonegletscher und fliesst bei Genf weiter in Richtung Mittelmeer."
            default: gegenbeleg = f[2]
            }
            liste[k.id] = Satz(stelle: f[1], aussagen: Array(f[2...4]), lücke: f[5], gegenbeleg: gegenbeleg)
        }
        return liste.count == karten.count ? liste : nil
    }

    private static let register = lesen(inhalt)

    /// Eine vollständige Frage zu einem Satz des Lesetexts. Die Reihenfolge
    /// im Quiz bleibt unabhängig. Kein Antwortverlauf und kein Suchtext.
    public struct Nachfrage: Sendable, Equatable, Identifiable {
        public let id, thema, frage: String
        public let urteil: Urteil
        let stelle, belegt, lücke, nachsehen: String

        public var antwort: String { frage + "\n\n" + auskunftstext }

        fileprivate var auskunftstext: String {
            let erklärung: String
            switch urteil {
            case .belegt:
                erklärung = "Das passt zum Lesetext. " + belegt
            case .widerspricht:
                erklärung = "Der Lesetext sagt etwas anderes. " + belegt
            case .offen:
                erklärung = "Das lässt sich mit diesem Text nicht entscheiden. " + lücke + "\n\n" + nachsehen
            }
            return erklärung
        }

        func begründung(_ karte: Wissenskarte) -> String {
            let spur = urteil == .offen
                ? "Hier fehlt etwas. " + lücke
                : "Achte auf diese Stelle. «" + stelle + "»"
            return frage + "\n\n" + spur + "\n\n" + karte.beleg
        }
    }

    private struct Fragenbuch: Sendable {
        let themen: [String: [Nachfrage]]
        let wortlaut: [String: Nachfrage]
    }

    // Bindestriche, Vorzeichen, Zahlen, Wortfolge und Akzente tragen
    // Bedeutung. Ein unbekannter Zusatz darf keine Antwort auslösen.
    private static func wortlaut(_ text: String) -> String {
        var satz = text.lowercased().split(whereSeparator: \.isWhitespace).joined(separator: " ")
        if satz.hasSuffix("?") || satz.hasSuffix(".") {
            satz.removeLast()
            satz = satz.trimmingCharacters(in: .whitespaces)
        }
        return satz
    }

    private static func buch(_ text: String) -> Fragenbuch? {
        guard let register else { return nil }
        var themen = [String: [Nachfrage]](), index = [String: Nachfrage]()
        for zeile in text.split(whereSeparator: \.isNewline) {
            let f = zeile.split(separator: "|", omittingEmptySubsequences: false).map(String.init)
            guard f.count == 5, let satz = register[f[0]], themen[f[0]] == nil,
                  f[4].count >= 20, (f[4].hasSuffix(".") || f[4].hasSuffix("?")),
                  f.dropFirst().allSatisfy({ $0 == $0.trimmingCharacters(in: .whitespaces)
                      && $0.count <= 160 && !$0.contains("://") && !$0.contains("@") }) else { return nil }
            let lücke: String
            switch f[0] {
            case "wetter-wind": lücke = "Für diesen Tag fehlt eine Windbeobachtung aus Luzern."
            case "luzern-nadelwehr": lücke = "Die Zahl der Menschen am Wehr steht nicht im Lesetext."
            case "seen-brienzersee": lücke = "Für die Farbe am Ufer fehlt eine Beobachtung zu diesem Zeitpunkt."
            case "seen-genfersee": lücke = "Der Flusslauf verrät keine Wassertemperatur für den Vortag."
            default: lücke = satz.lücke
            }
            for u in Urteil.allCases {
                let frage = f[1 + u.rawValue]
                guard frage.count >= 10, frage.last == "?", !frage.dropLast().contains("?") else { return nil }
                let n = Nachfrage(id: f[0] + "-" + String(u.rawValue), thema: f[0], frage: frage,
                                  urteil: u, stelle: satz.stelle,
                                  belegt: u == .widerspricht ? satz.gegenbeleg : satz.aussagen[0],
                                  lücke: lücke, nachsehen: f[4])
                let aussage = wortlaut(satz.aussagen[u.rawValue])
                for key in [wortlaut(frage), "stimmt das: " + aussage, "stimmt das? " + aussage,
                            aussage + ". stimmt das"] {
                    guard index.updateValue(n, forKey: key) == nil else { return nil }
                }
                themen[f[0], default: []].append(n)
            }
        }
        guard themen.count == register.count, index.count == 12 * register.count else { return nil }
        return Fragenbuch(themen: themen, wortlaut: index)
    }

    static func vollständigeFragen(_ text: String) -> Bool { buch(text) != nil }
    private static let fragenbuch = buch(fragentext)

    public static func nachfragen(_ karte: Wissenskarte) -> [Nachfrage] {
        guard Wissensbibliothek.nachID[karte.id] == karte else { return [] }
        return (fragenbuch?.themen[karte.id] ?? []).sorted { $0.frage < $1.frage }
    }

    // Der ganze Satz bis auf ein einziges Nomen ist der Schlüssel.
    // Im Index liegen ausschliesslich Fragen aus dem geprüften Lesebuch.
    private struct Fragenindex: Sendable {
        var muster = [[String]: [(wort: String, frage: String)]]()
        var bekannt: Set<String> = [
            "kein", "keine", "keiner", "keinen", "keinem", "keines", "niemals", "nicht", "nichts",
            "ohne", "weder", "noch", "sondern", "mehr", "weniger", "alle", "immer", "nie", "heute",
            "gestern", "morgen", "jetzt", "null", "eins", "zwei", "drei", "vier", "fünf", "sechs",
            "sieben", "acht", "neun", "zehn", "elf", "zwölf", "hundert", "tausend"
        ]
    }

    private static let fragenindex: Fragenindex = {
        var buch = Fragenindex()
        guard let fragenbuch else { return buch }
        for gruppe in fragenbuch.themen.values {
            for n in gruppe {
                let wörter = n.frage.dropLast().split(separator: " ")
                var maske = wörter.map { $0.lowercased() }
                buch.bekannt.formUnion(n.frage.lowercased().split { !$0.isLetter }.map(String.init))
                for i in wörter.indices.dropFirst() {
                    let wort = wörter[i]
                    guard wort.first?.isUppercase == true, wort.count >= 4,
                          wort.allSatisfy(\.isLetter) else { continue }
                    let soll = maske[i]
                    maske[i] = ""
                    buch.muster[maske, default: []].append((soll, n.frage))
                    maske[i] = soll
                }
            }
        }
        return buch
    }()

    static func fragevorschläge(_ eingabe: String) -> [String] {
        guard eingabe.utf8.count <= 600, eingabe.count <= 160 else { return [] }
        var satz = wortlaut(eingabe)
        if satz.hasPrefix("bitte ") { satz.removeFirst(6) }
        var maske = satz.split(separator: " ").map(String.init)
        guard maske.count >= 3, fragenbuch?.wortlaut[satz] == nil else { return [] }
        var wahl = Set<String>()
        for i in maske.indices.dropFirst() {
            let wort = maske[i]
            guard wort.count >= 4, wort.allSatisfy(\.isLetter), !fragenindex.bekannt.contains(wort) else { continue }
            maske[i] = ""
            for eintrag in fragenindex.muster[maske] ?? [] where Lernsuche.ähnlich(wort, eintrag.wort) {
                wahl.insert(eintrag.frage)
            }
            maske[i] = wort
        }
        return wahl.sorted()
    }

    static func finden(_ eingabe: String) -> Nachfrage? {
        guard eingabe.utf8.count <= 600, eingabe.count <= 160 else { return nil }
        let schlüssel = wortlaut(eingabe)
        if let n = fragenbuch?.wortlaut[schlüssel] { return n }
        if schlüssel.hasPrefix("bitte ") {
            return fragenbuch?.wortlaut[String(schlüssel.dropFirst(6))]
        }
        return nil
    }

    private static let folgen: [[Urteil]] = [
        [.belegt, .widerspricht, .offen], [.belegt, .offen, .widerspricht],
        [.widerspricht, .belegt, .offen], [.widerspricht, .offen, .belegt],
        [.offen, .belegt, .widerspricht], [.offen, .widerspricht, .belegt]
    ]

    public let karte: Wissenskarte
    private let satz: Satz
    private let folge: [Urteil]
    public private(set) var nummer = 1
    public private(set) var wahl: Urteil?
    public private(set) var hilfen = 0
    public private(set) var vorher: Urteil?
    public var versucht: Bool { vorher != nil }
    public private(set) var aufgedeckt = false
    public private(set) var fertig = false

    public init?(_ karte: Wissenskarte, reihenfolge: Int = Int.random(in: 0..<6)) {
        guard Wissensbibliothek.nachID[karte.id] == karte,
              let satz = Self.register?[karte.id], Self.folgen.indices.contains(reihenfolge) else { return nil }
        self.karte = karte
        self.satz = satz
        folge = Self.folgen[reihenfolge]
    }

    // Nur in der offenen Ansicht. Bereits entschiedene Stellen kehren als
    // Fragen zurück, ohne die alte Antwort oder einen Hinweis vorzugeben.
    private var üben = [Urteil]()
    private var fragen = [Nachfrage]()
    public var zweiteRunde: Bool { !fragen.isEmpty }
    private var aktuell: Nachfrage? { zweiteRunde ? fragen[nummer - 1] : nil }
    private var lösung: Urteil { aktuell?.urteil ?? folge[nummer - 1] }
    public var aussage: String { aktuell?.frage ?? satz.aussagen[lösung.rawValue] }
    public var titel: String {
        zweiteRunde ? "Frage \(nummer) von \(fragen.count)" : "Aussage \(nummer) von \(folge.count)"
    }
    public var weitere: Bool { fertig && nummer < (zweiteRunde ? fragen.count : folge.count) }
    public var anzahlZumÜben: Int { fertig && !weitere && !zweiteRunde ? üben.count : 0 }

    public var auftrag: String {
        zweiteRunde
            ? "Prüfe die Vermutung in jeder Frage mit dem Lesetext. Manche Fragen lassen sich damit nicht entscheiden."
            : Self.anleitung
    }

    public func beschriftung(_ u: Urteil) -> String {
        guard zweiteRunde else { return u.titel }
        switch u {
        case .belegt: return "Der Text bestätigt die Vermutung"
        case .widerspricht: return "Der Text widerspricht der Vermutung"
        case .offen: return "Dazu fehlt eine Angabe"
        }
    }

    public var einladung: String? {
        guard anzahlZumÜben > 0 else { return nil }
        let wie = "Du hast eine Hilfe genutzt, deine Wahl geändert oder eine Lösung geöffnet."
        return wie + (anzahlZumÜben == 1
            ? " Prüfe denselben Gedanken jetzt als Frage."
            : " Prüfe diese Gedanken jetzt in \(anzahlZumÜben) Fragen.")
    }

    /// Ein zweiter Durchgang darf nur auf die zuvor abgeschlossenen
    /// Aussagen dieser Karte zugreifen. Keine dritte Runde in der Schleife.
    public mutating func alsFragenÜben() {
        guard anzahlZumÜben > 0 else { return }
        let angebote = Self.nachfragen(karte)
        let passend = üben.compactMap { u in angebote.first { $0.urteil == u } }
        guard passend.count == üben.count else { return }
        fragen = passend.shuffled()
        üben.removeAll()
        nummer = 1
        zurücksetzen()
    }

    private mutating func abschliessen() {
        if !zweiteRunde && (versucht || hilfen > 0 || aufgedeckt) { üben.append(lösung) }
        fertig = true
    }

    public var spur: String? {
        guard hilfen >= 1, !fertig else { return nil }
        return "Schau auf diese Stelle im Text. «" + satz.stelle + "»"
    }
    public var schritt: String? {
        guard hilfen >= 2, !fertig else { return nil }
        // Für alle drei Urteile derselbe Hinweis. Er darf die Lösung nicht
        // schon durch seine Länge verraten.
        let spur = satz.gegenbeleg == satz.aussagen[0]
            ? "" : " Lies im Text auch die Stelle «" + satz.stelle + "»."
        let thema = zweiteRunde ? "Vermutung in der Frage" : "Aussage"
        return "Vergleiche die " + thema + " mit diesem Satz. «" + satz.aussagen[0] + "»" + spur +
            " Sagen beide dasselbe? Widersprechen sie sich? Oder brauchst du noch eine Angabe?"
    }
    public var rückfrage: String? {
        guard let vorher, !fertig else { return nil }
        switch vorher {
        case .belegt:
            return "Du meinst, das steht da. Finde die Stelle, die genau diese Aussage stützt. Fehlt etwas oder steht dort etwas anderes?"
        case .widerspricht:
            return "Du vermutest einen Widerspruch. Sagt der Text wirklich das Gegenteil? Eine fehlende Angabe allein ist kein Widerspruch."
        case .offen:
            return "Du vermisst eine Angabe. Vergleiche die Wörter noch einmal. Manchmal ist dasselbe anders gesagt oder ein Unterschied lässt sich direkt zeigen."
        }
    }
    public var ergebnis: String? {
        guard fertig else { return nil }
        let art = aufgedeckt ? "Zum Vergleichen aufgedeckt." :
            versucht ? "Beim neuen Versuch passt es." : "Deine Wahl passt."
        let hilfe = hilfen == 0 ? "" : hilfen == 1 ? " Die Textstelle war offen." : " Der Vergleichssatz war offen."
        return art + hilfe + " " + beschriftung(lösung) + "."
    }
    public var grund: String? {
        guard fertig else { return nil }
        if let aktuell { return aktuell.auskunftstext }
        switch lösung {
        case .belegt:
            return "Im Lesetext findest du «" + satz.stelle + "». Die Aussage gibt das mit eigenen Worten wieder."
        case .widerspricht:
            return "Vergleiche «" + satz.stelle + "» mit der Aussage. " + satz.gegenbeleg
        case .offen:
            return satz.lücke + " Der Text reicht für diese Entscheidung nicht aus."
        }
    }

    public static let anleitung = "Lies zuerst den kurzen Text. Prüfe jede Aussage nur mit dem, was hier steht. Manche Aussagen sind absichtlich falsch."

    public var schlussfrage: String? {
        guard fertig, !weitere else { return nil }
        let ende = "Erfinde selbst eine Frage, die der Lesetext offenlässt. Wo könntest du die fehlende Angabe finden?"
        if let einladung { return ende + "\n\n" + einladung }
        return ende
    }

    public var lesetext: String {
        var teile = [auftrag, "Lesetext von Chnobel.", karte.beleg, titel + ".", aussage]
        if let ergebnis, let grund {
            teile += [ergebnis, grund]
            if let schlussfrage { teile.append(schlussfrage) }
        } else {
            if let rückfrage { teile.append(rückfrage) }
            if let spur { teile.append(spur) }
            if let schritt { teile.append(schritt) }
            teile += Urteil.allCases.map { beschriftung($0) + "." }
        }
        return teile.joined(separator: "\n")
    }

    public mutating func wählen(_ meinung: Urteil) {
        if !fertig { wahl = meinung }
    }

    public mutating func prüfen() {
        guard !fertig, let wahl else { return }
        if wahl == lösung { abschliessen() }
        else { vorher = wahl; self.wahl = nil }
    }

    public mutating func helfen() {
        guard !fertig else { return }
        if hilfen < 2 { hilfen += 1 }
        else { aufgedeckt = true; wahl = nil; abschliessen() }
    }

    public mutating func weiter() {
        guard weitere else { return }
        nummer += 1
        zurücksetzen()
    }

    private mutating func zurücksetzen() {
        wahl = nil
        hilfen = 0
        vorher = nil
        fertig = false
        aufgedeckt = false
    }
}
